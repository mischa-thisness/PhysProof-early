#!/usr/bin/env python3
"""
triage-statements.py — Automated statement triage for open sorrys.

Performs deep analysis beyond validate-statements.py:
  1. Vacuity check: Can hypotheses be instantiated at all?
  2. Circularity check: Does the sorry graph have cycles?
  3. Contagion check: Is this sorry poisoned by upstream sorry'd definitions?
  4. Type constraint analysis: Hidden constraints (N vs Q, bounded vs unbounded)
  5. Counterexample patterns: Known false patterns from session history
  6. Attempt fatigue: Sorrys with 2+ failed attempts flagged for review

Outputs a triage report: LIKELY_TRUE / LIKELY_FALSE / VACUOUS / POISONED / FATIGUED / UNKNOWN

Usage:
  python3 scripts/triage-statements.py               # full triage report
  python3 scripts/triage-statements.py --summary      # one-line per sorry
  python3 scripts/triage-statements.py --json          # machine-readable
  python3 scripts/triage-statements.py --target NAME   # single target
"""

import json
import os
import re
import sys
import argparse
import glob
from collections import defaultdict
from pathlib import Path

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CONTAGION_DB = os.path.join(PROJECT_DIR, ".contagion-db")
OUTPUT_PATH = os.path.join(PROJECT_DIR, ".triage-report.json")

sys.path.insert(0, os.path.join(PROJECT_DIR, "scripts"))
from _atomic_json import write_json  # noqa: E402

# Known false patterns from PhysProof sessions 148-153
FALSE_PATTERNS = [
    # Vacuous quantifiers over empty types
    (r'∀\s+\w+\s+∈\s+\[\]', "LIKELY_FALSE", "Universal quantifier over empty list is vacuously true"),
    # Equality assumed in hypothesis then derived as conclusion
    (r'(mass|gap|energy)\s*=.*→.*\1\s*=', "SUSPICIOUS",
     "Possible circularity: conclusion echoes hypothesis pattern"),
    # Missing operator domain conditions
    (r'UnboundedOperator.*→.*=.*without.*Domain|IsSelfAdjoint', "SUSPICIOUS",
     "Unbounded operator theorem may need domain condition"),
]

# Patterns indicating a statement is likely well-formed
GOOD_PATTERNS = [
    (r'IsSelfAdjoint|isSelfAdjoint', "has self-adjoint condition"),
    (r'Measurable|measurable', "has measurability condition"),
    (r'hf_bdd|bounded|‖.*‖\s*≤', "has boundedness condition"),
    (r'CompleteSpace|complete', "has completeness condition"),
]


def load_sorry_db():
    if not os.path.exists(SORRY_DB):
        print("No .sorry-db found. Run: make scan", file=sys.stderr)
        sys.exit(1)
    with open(SORRY_DB) as f:
        return json.load(f)


def load_contagion_db():
    if not os.path.exists(CONTAGION_DB):
        return {"chains": []}
    with open(CONTAGION_DB) as f:
        return json.load(f)


_FILE_LINES_CACHE = {}
_DECL_PREFIX_RE = re.compile(
    r'^(?:noncomputable\s+)?(?:theorem|lemma|def|instance|abbrev|structure|class|axiom|opaque)\s+'
)


def _bare_decl_name(raw_name):
    """Strip declaration keyword prefix (e.g. 'theorem foo' -> 'foo')."""
    if not raw_name:
        return ""
    return _DECL_PREFIX_RE.sub("", str(raw_name).strip())


def read_declaration_context(filepath, line_num, context_lines=30):
    """Read the declaration and surrounding context from a Lean file."""
    if not filepath:
        return ""
    lines = _FILE_LINES_CACHE.get(filepath)
    if lines is None:
        full_path = os.path.join(PROJECT_DIR, filepath)
        if not os.path.exists(full_path):
            _FILE_LINES_CACHE[filepath] = []
            return ""
        try:
            with open(full_path, encoding='utf-8', errors='replace') as f:
                lines = f.readlines()
        except OSError:
            lines = []
        _FILE_LINES_CACHE[filepath] = lines
    if not lines:
        return ""
    start = max(0, line_num - 3)
    end = min(len(lines), line_num + context_lines)
    return ''.join(lines[start:end])


def check_vacuity(sorry_entry, context):
    """Check if hypotheses can be instantiated."""
    name = sorry_entry.get('decl_name', sorry_entry.get('name', ''))

    # Empty hypothesis list with universal quantifier
    if re.search(r'∀.*∈\s*\[\]|∀.*∈\s*∅|∀.*∈\s*Finset\.empty', context):
        return ("VACUOUS", "Universal quantifier over empty collection")

    # Proposition fields that are True
    if re.search(r':\s*Prop\s*:=\s*True', context):
        return ("VACUOUS", "Prop field assigned True (placeholder)")

    # Hypothesis requires instance that doesn't exist
    if re.search(r'\[InnerProductSpace.*SymmetricPower\]', context):
        return ("POISONED", "Requires InnerProductSpace for SymmetricPower (charter Layer 8 build target: Mathlib/HilbertTensorProduct.lean)")

    return None


def check_circularity(sorry_entry, all_sorrys):
    """Check if the sorry's blocked_by chain is circular."""
    name = sorry_entry.get('decl_name', sorry_entry.get('name', ''))
    bare = _bare_decl_name(name)
    blocked_by = sorry_entry.get('blocked_by') or []
    blocked_bares = {_bare_decl_name(b) for b in blocked_by if b}

    # Direct self-reference
    if name in blocked_by or (bare and bare in blocked_bares):
        return ("LIKELY_FALSE", f"Self-referential: {name} blocks itself")

    # Check for A blocks B, B blocks A
    for b in blocked_bares:
        for s in all_sorrys:
            s_bare = _bare_decl_name(s.get('decl_name', s.get('name', '')))
            if s_bare == b:
                s_blocked = {_bare_decl_name(x) for x in (s.get('blocked_by') or []) if x}
                if bare in s_blocked or name in (s.get('blocked_by') or []):
                    return ("SUSPICIOUS", f"Circular dependency: {name} <-> {b}")

    return None


def check_contagion(sorry_entry, contagion_chains):
    """Check if this sorry is poisoned by upstream sorry'd definitions."""
    name = sorry_entry.get('decl_name', sorry_entry.get('name', ''))
    bare = _bare_decl_name(name)

    for chain in contagion_chains:
        user_names = chain.get('direct_user_names') or []
        user_bares = {_bare_decl_name(u) for u in user_names if u}
        if name in user_names or (bare and bare in user_bares):
            source = chain.get('name', 'unknown')
            severity = chain.get('severity', 'unknown')
            return ("POISONED",
                    f"Transitively poisoned by sorry'd def '{source}' ({severity} severity)")

    return None


def check_attempt_fatigue(sorry_entry):
    """Flag sorrys with multiple failed attempts."""
    attempts = sorry_entry.get('attempts', 0)
    history = sorry_entry.get('attempt_history', [])
    fails = sum(1 for h in history if h.get('result') == 'fail')

    if fails >= 3:
        reasons = [h.get('reason', '?') for h in history if h.get('result') == 'fail']
        return ("FATIGUED", f"{fails} failed attempts. Reasons: {'; '.join(reasons[:3])}")
    if attempts >= 2 and sorry_entry.get('status') == 'stuck':
        return ("FATIGUED", f"{attempts} attempts, marked stuck")

    return None


def check_false_patterns(context):
    """Check against known false patterns from session history."""
    # Check for explicit @audit false-statement annotations
    if re.search(r'@audit.*false-statement|FALSE STATEMENT|DO NOT ATTEMPT', context, re.IGNORECASE):
        return ("LIKELY_FALSE", "Explicitly tagged as false statement (see @audit annotation)")

    # Check for documented counterexamples
    if re.search(r'[Cc]ounterexample:', context):
        return ("LIKELY_FALSE", "Has documented counterexample in comments")

    for pattern, verdict, reason in FALSE_PATTERNS:
        if re.search(pattern, context):
            return (verdict, reason)
    return None


def check_type_constraints(sorry_entry, context):
    """Check for hidden type constraints."""
    issues = []

    # N vs Q/R for approximation theorems
    if 'approx' in sorry_entry.get('decl_name', '').lower():
        if re.search(r':\s*ℕ\s*→', context) and 'convergence' in context.lower():
            issues.append("Approximation over N but convergence needs R/Q topology")

    # Missing topological conditions
    if re.search(r'Filter\.Tendsto|nhds|atTop', context):
        if not re.search(r'TopologicalSpace|MetricSpace|NormedAddCommGroup', context):
            issues.append("Limit statement but no explicit topology condition visible")

    # Unbounded operator without domain
    if re.search(r'UnboundedOperator|LinearMap.*→.*LinearMap', context):
        if not re.search(r'Domain|domain|Dense|dense', context):
            issues.append("Unbounded operator theorem without explicit domain condition")

    if issues:
        return ("SUSPICIOUS", "; ".join(issues))
    return None


def count_good_patterns(context):
    """Count how many 'good' patterns (well-formedness indicators) are present."""
    count = 0
    found = []
    for pattern, desc in GOOD_PATTERNS:
        if re.search(pattern, context):
            count += 1
            found.append(desc)
    return count, found


def triage_sorry(sorry_entry, all_sorrys, contagion_chains):
    """Run all triage checks on a single sorry entry."""
    context = read_declaration_context(
        sorry_entry.get('file', ''),
        sorry_entry.get('line', 0)
    )

    checks = [
        ("vacuity", check_vacuity(sorry_entry, context)),
        ("circularity", check_circularity(sorry_entry, all_sorrys)),
        ("contagion", check_contagion(sorry_entry, contagion_chains)),
        ("fatigue", check_attempt_fatigue(sorry_entry)),
        ("false_pattern", check_false_patterns(context)),
        ("type_constraint", check_type_constraints(sorry_entry, context)),
    ]

    findings = []
    worst_verdict = "UNKNOWN"
    verdict_order = ["UNKNOWN", "LIKELY_TRUE", "SUSPICIOUS", "FATIGUED",
                     "POISONED", "VACUOUS", "LIKELY_FALSE"]

    for check_name, result in checks:
        if result:
            verdict, reason = result
            findings.append({
                "check": check_name,
                "verdict": verdict,
                "reason": reason
            })
            if verdict_order.index(verdict) > verdict_order.index(worst_verdict):
                worst_verdict = verdict

    # If no red flags and good patterns present, mark as likely true
    good_count, good_found = count_good_patterns(context)
    if worst_verdict == "UNKNOWN" and good_count >= 2:
        worst_verdict = "LIKELY_TRUE"

    return {
        "name": sorry_entry.get('decl_name', sorry_entry.get('name', '')),
        "file": sorry_entry.get('file', ''),
        "line": sorry_entry.get('line', 0),
        "status": sorry_entry.get('status', ''),
        "difficulty": sorry_entry.get('difficulty', 'unknown'),
        "attempts": sorry_entry.get('attempts', 0),
        "verdict": worst_verdict,
        "findings": findings,
        "good_patterns": good_found,
        "blocks_count": len(sorry_entry.get('blocks', [])),
    }


def main():
    parser = argparse.ArgumentParser(description="Triage open sorry statements")
    parser.add_argument('--summary', action='store_true', help="One-line summary per sorry")
    parser.add_argument('--json', action='store_true', help="Machine-readable JSON output")
    parser.add_argument('--target', type=str, help="Triage single target by name")
    parser.add_argument('--verdict', type=str, help="Filter by verdict (LIKELY_FALSE, POISONED, etc.)")
    args = parser.parse_args()

    db = load_sorry_db()
    contagion = load_contagion_db()
    contagion_chains = contagion.get('chains', [])

    sorrys = db.get('sorrys', [])
    open_sorrys = [s for s in sorrys if s.get('status') in ('open', 'ready', 'stuck', 'blocked', 'in_progress')]

    if args.target:
        open_sorrys = [s for s in open_sorrys
                       if args.target.lower() in s.get('decl_name', '').lower()
                       or args.target.lower() in s.get('name', '').lower()]

    results = []
    for sorry in open_sorrys:
        result = triage_sorry(sorry, sorrys, contagion_chains)
        results.append(result)

    if args.verdict:
        results = [r for r in results if r['verdict'] == args.verdict.upper()]

    # Sort: worst verdicts first, then by blocks count (highest impact)
    verdict_priority = {"LIKELY_FALSE": 0, "VACUOUS": 1, "POISONED": 2,
                        "FATIGUED": 3, "SUSPICIOUS": 4, "UNKNOWN": 5, "LIKELY_TRUE": 6}
    results.sort(key=lambda r: (verdict_priority.get(r['verdict'], 99), -r['blocks_count']))

    # Save full report
    report = {
        "generated": __import__('datetime').datetime.now().isoformat(),
        "total_triaged": len(results),
        "verdicts": defaultdict(int),
        "results": results
    }
    for r in results:
        report["verdicts"][r["verdict"]] += 1
    report["verdicts"] = dict(report["verdicts"])

    write_json(OUTPUT_PATH, report, indent=2)

    if args.json:
        print(json.dumps(report, indent=2))
        return

    # Print report
    print(f"\n{'='*60}")
    print(f"  STATEMENT TRIAGE REPORT")
    print(f"  {len(results)} open sorrys analyzed")
    print(f"{'='*60}\n")

    # Verdict summary
    for verdict, count in sorted(report["verdicts"].items(),
                                  key=lambda x: verdict_priority.get(x[0], 99)):
        icon = {"LIKELY_FALSE": "X", "VACUOUS": "0", "POISONED": "!",
                "FATIGUED": "~", "SUSPICIOUS": "?", "UNKNOWN": "-",
                "LIKELY_TRUE": "+"}
        print(f"  [{icon.get(verdict, '?')}] {verdict:15s} {count:3d}")

    print()

    if args.summary:
        for r in results:
            icon = {"LIKELY_FALSE": "X", "VACUOUS": "0", "POISONED": "!",
                    "FATIGUED": "~", "SUSPICIOUS": "?", "UNKNOWN": "-",
                    "LIKELY_TRUE": "+"}
            findings_str = ""
            if r['findings']:
                findings_str = f" -- {r['findings'][0]['reason']}"
            print(f"  [{icon.get(r['verdict'], '?')}] {r['name']:50s} {r['verdict']:15s}{findings_str}")
        return

    # Detailed report for non-LIKELY_TRUE
    for r in results:
        if r['verdict'] == 'LIKELY_TRUE' and not args.target:
            continue

        print(f"  {r['name']}")
        print(f"    File: {r['file']}:{r['line']}")
        print(f"    Verdict: {r['verdict']}")
        print(f"    Difficulty: {r['difficulty']}  Attempts: {r['attempts']}  Blocks: {r['blocks_count']}")
        if r['findings']:
            for f in r['findings']:
                print(f"    [{f['check']}] {f['reason']}")
        if r['good_patterns']:
            print(f"    Good: {', '.join(r['good_patterns'])}")
        print()

    print(f"  Report saved to {OUTPUT_PATH}")


if __name__ == '__main__':
    main()
