#!/usr/bin/env python3
"""
validate-statements.py — Validate Lean theorem statements for plausibility.

Analyzes sorry'd declarations for red flags BEFORE human proof effort:
  - Universally false patterns (equality claims without conditions)
  - Missing hypotheses (spectral theorems without IsSelfAdjoint, etc.)
  - Bound direction errors (‖x‖ ≤ 0, 0 < ‖x - x‖)
  - True/trivial conclusions (vacuous statements)
  - Duplicate statements (same type signature in different files)

This is a static, offline analysis — no Lean compilation required.

Usage:
  python3 scripts/validate-statements.py               # full report
  python3 scripts/validate-statements.py --summary      # counts only
  python3 scripts/validate-statements.py --json          # machine-readable
  python3 scripts/validate-statements.py --status open   # filter by status
"""

import json
import os
import re
import sys
import argparse
from pathlib import Path
from collections import defaultdict

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB_PATH = os.path.join(PROJECT_DIR, ".sorry-db")
OUTPUT_PATH = os.path.join(PROJECT_DIR, ".statement-validation.json")


# ============================================================
# Red flag pattern definitions
# ============================================================

# Each pattern returns (verdict, reason) or None if no match.
# verdict: "VALID", "SUSPICIOUS", "LIKELY_BUG"

def check_true_conclusion(sig, goal_state):
    """Detect conclusions that are literally True or ∃ x, True."""
    if not sig and not goal_state:
        return None

    text = goal_state or sig

    # Direct True conclusion
    if re.search(r':\s*True\s*$', text) or re.search(r'→\s*True\s*$', text):
        return ("LIKELY_BUG", "Conclusion is literally True — no mathematical content")

    # ∃ x, True
    if re.search(r'∃\s+\w+[^,]*,\s*True', text):
        return ("LIKELY_BUG", "Existential with True body — witness is trivial")

    # ∃! x, True
    if re.search(r'∃!\s+\w+[^,]*,\s*True', text):
        return ("LIKELY_BUG", "Unique-existential with True body — uniqueness is vacuous")

    # Partial True in conjunction
    if re.search(r'∧\s*True', text) or re.search(r'True\s*∧', text):
        return ("SUSPICIOUS", "Conjunction contains True as a conjunct — partially vacuous")

    return None


def check_bound_direction(sig, goal_state):
    """Detect obviously wrong bound directions."""
    text = goal_state or sig or ""

    # ‖x‖ ≤ 0 (norm is non-negative, equality only at 0)
    if re.search(r'[‖∥].*[‖∥]\s*≤\s*0', text):
        return ("LIKELY_BUG", "Norm ≤ 0 is only true for zero vector — likely reversed bound")

    # 0 < ‖x - x‖ or ‖0‖ > 0
    if re.search(r'0\s*<\s*[‖∥].*-.*[‖∥]', text):
        # Only flag if no additional hypotheses suggest x ≠ y
        if not re.search(r'[≠]|Ne\b|ne\b', text):
            return ("SUSPICIOUS", "Strict positivity of norm difference — needs x ≠ y hypothesis?")

    # dist x x > 0
    if re.search(r'dist\s+(\w+)\s+\1\s*>', text):
        return ("LIKELY_BUG", "dist x x > 0 is false — dist x x = 0")

    # Negative measure or probability
    if re.search(r'[μν]\w*\s+\w+\s*<\s*0', text) or re.search(r'measure.*<\s*0', text, re.IGNORECASE):
        return ("LIKELY_BUG", "Negative measure/probability — measures are non-negative")

    return None


def check_missing_hypotheses(sig, goal_state, decl_name):
    """Detect common missing hypotheses based on the domain."""
    text = goal_state or sig or ""
    findings = []

    # Spectral theorem without self-adjointness
    if any(kw in decl_name.lower() for kw in ['spectral', 'spectrum', 'eigenvalue']):
        if 'IsSelfAdjoint' not in text and 'selfAdjoint' not in text.lower():
            if 'Hermitian' not in text and 'hermitian' not in text.lower():
                findings.append("Spectral statement without IsSelfAdjoint/Hermitian hypothesis")

    # Unbounded operator composition without domain check
    if 'UnboundedOperator' in text or 'unbounded' in decl_name.lower():
        if 'comp' in decl_name.lower() or '∘' in text:
            if 'domain' not in text.lower() and 'dom' not in text.lower():
                findings.append("Operator composition without domain compatibility condition")

    # Stone's theorem without strong continuity
    if 'stone' in decl_name.lower() or 'unitary_group' in decl_name.lower():
        if 'StronglyContinuous' not in text and 'Continuous' not in text:
            findings.append("Unitary group statement without continuity hypothesis")

    # Compact operator claims on infinite-dim spaces without compactness
    if 'compact' in decl_name.lower():
        if 'IsCompact' not in text and 'Compact' not in text:
            if 'FiniteDimensional' not in text:
                pass  # This is actually common for operator compactness, skip

    # Gauge transformation without group action structure
    if 'gauge' in decl_name.lower() and 'transform' in decl_name.lower():
        if 'MulAction' not in text and 'SMul' not in text and 'gauge_action' not in text.lower():
            findings.append("Gauge transformation without explicit group action structure")

    # Measurability claims without MeasurableSpace
    if 'measurable' in decl_name.lower() or 'Measurable' in text:
        if 'MeasurableSpace' not in text and 'MeasureSpace' not in text:
            if 'measurable' in decl_name.lower():
                pass  # Often inherited from variables, skip

    if findings:
        return ("SUSPICIOUS", "; ".join(findings))
    return None


def check_universally_false(sig, goal_state):
    """Detect statements that are likely universally false."""
    text = goal_state or sig or ""

    # ∀ x, x = constant (without additional constraints)
    if re.search(r'∀\s+\w+[^,]*,\s*\w+\s*=\s*(0|1)\s*$', text):
        return ("SUSPICIOUS", "Claims all elements equal a constant — likely missing hypothesis")

    # ∀ f, f = g for function types
    if re.search(r'∀\s+\w+\s*:\s*\w+\s*→', text):
        if re.search(r'=\s*\w+\s*$', text) and '∀' in text:
            # Could be legitimate if there's a uniqueness condition
            pass

    # Empty set claims: ∀ x ∈ S, False
    if re.search(r'∀.*∈.*False', text):
        return ("SUSPICIOUS", "Universal statement with False conclusion — claims set is empty")

    return None


def check_type_mismatch_hints(sig, goal_state):
    """Detect hints of type-level issues in the statement."""
    text = goal_state or sig or ""

    # Prop where Type expected (or vice versa) — this usually causes Lean errors
    # but can slip through with sorry
    if 'Sort 0' in text and 'Sort 1' in text:
        return ("SUSPICIOUS", "Mix of Prop and Type in statement — possible universe issue")

    return None


# Declaration-header prefix (kind + name) — stripped before comparing extracted
# signatures, so two declarations with DIFFERENT names but the SAME type can
# collide on the dedup key.
_DECL_PREFIX_RE = re.compile(
    r'^\s*(?:@\[[^\]]*\]\s*)*(?:noncomputable\s+)?(?:private\s+)?(?:protected\s+)?'
    r'(?:theorem|lemma|def|instance|abbrev|structure)\s+\S+\s*')


def _dedup_key(s):
    """Dedup key for an entry: goal_state when present, else the type
    signature extracted from the Lean source (the same extract_statement
    output the other checks use). goal_state has been empty in every
    .sorry-db entry since the schema drifted, so the source signature is
    the key that actually fires."""
    gs = (s.get('goal_state') or '').strip()
    if gs:
        return re.sub(r'\s+', ' ', gs)
    name = s.get('decl_name', s.get('name', ''))
    filepath = os.path.join(PROJECT_DIR, s.get('file', ''))
    sig = extract_statement(filepath, s.get('line', 0), name)
    if not sig:
        return ''
    sig = _DECL_PREFIX_RE.sub('', sig)
    sig = re.sub(r'\s+', ' ', sig.strip())
    # Guard against degenerate extractions (e.g. a bare ':' remnant)
    # producing mass collisions of empty-ish keys.
    return sig if len(sig) >= 10 else ''


def check_duplicate_statements(sorrys_data):
    """Find sorrys with identical or near-identical type signatures."""
    sig_map = defaultdict(list)
    for s in sorrys_data:
        key = _dedup_key(s)
        if key:
            sig_map[key].append(s)

    duplicates = {}
    for sig, entries in sig_map.items():
        if len(entries) > 1:
            names = [e.get('decl_name', e.get('name', '')) for e in entries]
            files = [e.get('file', '') for e in entries]
            # Only flag if they're in different files
            if len(set(files)) > 1:
                key = names[0]
                duplicates[key] = {
                    "names": names,
                    "files": files,
                    "signature": sig[:200],
                }
    return duplicates


# ============================================================
# Statement extraction from Lean source
# ============================================================

_FILE_LINES_CACHE = {}


def extract_statement(filepath, line_num, decl_name):
    """Extract the type signature of a declaration from a Lean file."""
    lines = _FILE_LINES_CACHE.get(filepath)
    if lines is None:
        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                lines = f.readlines()
        except OSError:
            lines = []
        _FILE_LINES_CACHE[filepath] = lines
    if not lines:
        return None

    if line_num < 1 or line_num > len(lines):
        return None

    # Start from the declaration line and collect until := or where
    result_lines = []
    # Search a small window around the reported line
    start = max(0, line_num - 3)
    end = min(len(lines), line_num + 30)

    in_decl = False
    brace_depth = 0
    paren_depth = 0

    for i in range(start, end):
        line = lines[i]
        stripped = line.strip()

        # Look for the declaration start
        if not in_decl:
            if re.match(r'\s*(noncomputable\s+)?(theorem|lemma|def|instance|abbrev|structure)\s+', line):
                if decl_name in line or i + 1 == line_num:
                    in_decl = True
                    result_lines.append(stripped)
                    # Track nesting
                    brace_depth += stripped.count('{') - stripped.count('}')
                    brace_depth += stripped.count('⟨') - stripped.count('⟩')
                    paren_depth += stripped.count('(') - stripped.count(')')
                    paren_depth += stripped.count('[') - stripped.count(']')

                    if ':= by' in stripped or ':= sorry' in stripped or ':= {' in stripped:
                        break
                    if 'where' in stripped and brace_depth <= 0 and paren_depth <= 0:
                        break
                    continue

        if in_decl:
            result_lines.append(stripped)
            brace_depth += stripped.count('{') - stripped.count('}')
            brace_depth += stripped.count('⟨') - stripped.count('⟩')
            paren_depth += stripped.count('(') - stripped.count(')')
            paren_depth += stripped.count('[') - stripped.count(']')

            if ':= by' in stripped or ':= sorry' in stripped or ':= {' in stripped:
                break
            if 'where' in stripped and brace_depth <= 0 and paren_depth <= 0:
                break
            if stripped == '' and brace_depth <= 0 and paren_depth <= 0:
                break

    return ' '.join(result_lines) if result_lines else None


# ============================================================
# Main validation logic
# ============================================================

def validate_sorry(sorry, all_sorrys):
    """Run all checks on a single sorry entry. Returns list of findings."""
    findings = []

    name = sorry.get('decl_name', sorry.get('name', ''))
    filepath = os.path.join(PROJECT_DIR, sorry.get('file', ''))
    line = sorry.get('line', 0)
    goal_state = sorry.get('goal_state', '')

    # Extract statement from source
    sig = extract_statement(filepath, line, name)

    # Run each check
    checks = [
        ("true_conclusion", check_true_conclusion(sig, goal_state)),
        ("bound_direction", check_bound_direction(sig, goal_state)),
        ("missing_hypothesis", check_missing_hypotheses(sig, goal_state, name)),
        ("universally_false", check_universally_false(sig, goal_state)),
        ("type_mismatch", check_type_mismatch_hints(sig, goal_state)),
    ]

    for check_name, result in checks:
        if result:
            verdict, reason = result
            findings.append({
                "check": check_name,
                "verdict": verdict,
                "reason": reason,
            })

    return findings, sig


def run_validation(status_filter=None):
    """Run validation on all sorrys in the DB."""
    if not os.path.exists(SORRY_DB_PATH):
        print(f"Error: {SORRY_DB_PATH} not found. Run 'make scan' first.", file=sys.stderr)
        sys.exit(1)

    with open(SORRY_DB_PATH) as f:
        db = json.load(f)

    sorrys = db.get('sorrys', [])

    # Filter by status if requested
    if status_filter:
        sorrys = [s for s in sorrys if s.get('status') == status_filter]

    # Check for duplicates across all entries
    open_sorrys = [s for s in sorrys if s.get('status') == 'open']
    duplicates = check_duplicate_statements(open_sorrys)

    results = []
    for sorry in sorrys:
        name = sorry.get('decl_name', sorry.get('name', ''))
        findings, sig = validate_sorry(sorry, sorrys)

        # Check if this sorry is part of a duplicate set
        if name in duplicates:
            findings.append({
                "check": "duplicate_statement",
                "verdict": "SUSPICIOUS",
                "reason": f"Same type signature as: {', '.join(n for n in duplicates[name]['names'] if n != name)} in {', '.join(set(duplicates[name]['files']))}",
            })

        # Determine overall verdict
        if not findings:
            overall = "VALID"
        elif any(f['verdict'] == 'LIKELY_BUG' for f in findings):
            overall = "LIKELY_BUG"
        else:
            overall = "SUSPICIOUS"

        results.append({
            "name": name,
            "file": sorry.get('file', ''),
            "line": sorry.get('line', 0),
            "status": sorry.get('status', ''),
            "verdict": overall,
            "findings": findings,
            "extracted_signature": sig[:500] if sig else None,
            "goal_state": sorry.get('goal_state', '')[:500] if sorry.get('goal_state') else None,
        })

    return results, duplicates


# ============================================================
# Output formatting
# ============================================================

def print_report(results, duplicates):
    """Print human-readable report."""
    bugs = [r for r in results if r['verdict'] == 'LIKELY_BUG']
    suspicious = [r for r in results if r['verdict'] == 'SUSPICIOUS']
    valid = [r for r in results if r['verdict'] == 'VALID']

    print("Statement Validation Report")
    print("=" * 60)
    print(f"  Analyzed: {len(results)} declarations")
    print(f"  VALID:       {len(valid)}")
    print(f"  SUSPICIOUS:  {len(suspicious)}")
    print(f"  LIKELY_BUG:  {len(bugs)}")
    if duplicates:
        print(f"  Duplicates:  {len(duplicates)} sets")
    print()

    if bugs:
        print("LIKELY BUGS")
        print("-" * 60)
        for r in bugs:
            print(f"  {r['name']}")
            print(f"    {r['file']}:{r['line']}")
            for f in r['findings']:
                if f['verdict'] == 'LIKELY_BUG':
                    print(f"    [{f['check']}] {f['reason']}")
            if r.get('goal_state'):
                gs = r['goal_state'][:120].replace('\n', ' ')
                print(f"    goal: {gs}")
            print()

    if suspicious:
        print("SUSPICIOUS")
        print("-" * 60)
        for r in suspicious:
            print(f"  {r['name']}")
            print(f"    {r['file']}:{r['line']}")
            for f in r['findings']:
                print(f"    [{f['check']}] {f['reason']}")
            print()

    if duplicates:
        print("DUPLICATE STATEMENTS (different files, same type)")
        print("-" * 60)
        for name, info in duplicates.items():
            print(f"  {', '.join(info['names'])}")
            for fp in set(info['files']):
                print(f"    in {fp}")
            print(f"    sig: {info['signature'][:100]}...")
            print()


def print_summary(results, duplicates):
    """Print one-line summary."""
    bugs = sum(1 for r in results if r['verdict'] == 'LIKELY_BUG')
    suspicious = sum(1 for r in results if r['verdict'] == 'SUSPICIOUS')
    valid = sum(1 for r in results if r['verdict'] == 'VALID')
    print(f"Statement validation: {len(results)} analyzed, {bugs} likely bugs, {suspicious} suspicious, {valid} valid, {len(duplicates)} duplicate sets")


def save_json(results, duplicates):
    """Save machine-readable results."""
    output = {
        "generated": __import__('datetime').datetime.now().isoformat(),
        "stats": {
            "total": len(results),
            "likely_bug": sum(1 for r in results if r['verdict'] == 'LIKELY_BUG'),
            "suspicious": sum(1 for r in results if r['verdict'] == 'SUSPICIOUS'),
            "valid": sum(1 for r in results if r['verdict'] == 'VALID'),
            "duplicate_sets": len(duplicates),
        },
        "results": results,
        "duplicates": duplicates,
    }
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from _atomic_json import write_json
    write_json(OUTPUT_PATH, output, indent=2)
    print(f"Saved to {OUTPUT_PATH}", file=sys.stderr)


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Validate Lean theorem statements for plausibility"
    )
    parser.add_argument('--summary', action='store_true',
                        help='Print one-line summary only')
    parser.add_argument('--json', action='store_true',
                        help='Output machine-readable JSON')
    parser.add_argument('--status', default='open',
                        help='Filter by sorry status (default: open, use "all" for all)')
    args = parser.parse_args()

    status_filter = None if args.status == 'all' else args.status
    results, duplicates = run_validation(status_filter)

    if args.json:
        save_json(results, duplicates)
        import json as j
        print(j.dumps({
            "total": len(results),
            "likely_bug": sum(1 for r in results if r['verdict'] == 'LIKELY_BUG'),
            "suspicious": sum(1 for r in results if r['verdict'] == 'SUSPICIOUS'),
            "valid": sum(1 for r in results if r['verdict'] == 'VALID'),
        }))
    elif args.summary:
        print_summary(results, duplicates)
    else:
        print_report(results, duplicates)
        save_json(results, duplicates)


if __name__ == '__main__':
    main()
