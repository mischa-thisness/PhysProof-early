#!/usr/bin/env python3
"""
vacuous-axiom-audit.py — Detect vacuous axiomatizations (18th integrity dimension).

Scans Lean structures and classes for bare `Prop` fields that carry no mathematical
content. Unlike True-placeholder fields (caught by structure-field-audit.py), bare
Props are unrestricted — they can be instantiated with `True` without any constraint,
making any theorem depending on the structure trivially satisfiable.

Discovery: Session 133. JacobsonAxioms had 4 bare Prop fields with no mathematical
content. The theorem was existentially quantified, making it trivially satisfiable.
No sorry, no True, no vacuous declaration — invisible to all 17 existing checks.

Detection patterns:
  1. BARE_PROP: structure field typed as `Prop` with no constraints
     e.g., `axiom1 : Prop`
  2. FORALL_PROP: field typed as `∀ x, Prop` (universally quantified bare Prop)
     e.g., `holds : ∀ (x : X), Prop`
  3. TRIVIALLY_SATISFIABLE: structure where ALL non-defaulted fields are Prop/True
     (entire structure can be instantiated with True for every field)

Severity:
  - critical: structure where ALL fields are bare Props (fully vacuous)
  - high: structure with 2+ bare Prop fields
  - medium: structure with 1 bare Prop field
  - low: structure with ∀-Prop fields (may be intentional as predicate parameters)

Excludes:
  - Fields explicitly typed as specific Props (e.g., `h : x = y`, `h : 0 < n`)
  - Prop-valued function fields (e.g., `decide : X → Prop` — this is a predicate)
  - Extends clauses
  - Known predicate parameters documented with @[nolint vacuousAxiom]

Usage:
  python3 scripts/vacuous-axiom-audit.py               # full report
  python3 scripts/vacuous-axiom-audit.py --summary      # counts only
  python3 scripts/vacuous-axiom-audit.py --json         # machine-readable
"""

import json
import os
import re
import sys
import argparse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import decl_re  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB_PATH = os.path.join(PROJECT_DIR, ".sorry-db")

# Files the scanner could not read — surfaced in every output mode so an
# unreadable file is never indistinguishable from a clean one.
FILES_SKIPPED = []

# ============================================================
# Detection patterns
# ============================================================

# Structure/class declaration — canonical regex from _lean_decl_re
# (handles private/… modifiers and same-line @[…] attributes).
STRUCT_RE = decl_re("structure", "class")

# Field that is just `Prop` — the primary target
# Matches: `  fieldname : Prop`
#          `  fieldname : Prop := something`
BARE_PROP_RE = re.compile(
    r"^\s+(\w+)\s*:\s*Prop\s*(?::=.*)?$"
)

# Field that is `∀ ..., Prop` — universally quantified bare Prop
FORALL_PROP_RE = re.compile(
    r"^\s+(\w+)\s*:\s*∀\s.*,\s*Prop\s*(?::=.*)?$"
)

# Field with a specific Prop (has operators, applications, etc.) — NOT vacuous
# e.g., `h : x = y`, `h : 0 < n`, `h : P ∧ Q`
SPECIFIC_PROP_RE = re.compile(
    r":\s*(?:∀\s*\([^)]*\)\s*,\s*)?"
    r"(?:\w+\s*[=<>≤≥∈∉⊆⊂∧∨↔→]|¬)"
)

# `where` keyword starting field block
WHERE_RE = re.compile(r"^\s+where\s*$")

# End of structure (next top-level decl or blank line after fields).
# Word-boundary alternatives — the old embedded-space variants ("def ",
# "open ") followed by \s required a DOUBLE space, so the field scan ran
# past top-level defs/opens and miscounted their indented lines as fields.
END_STRUCT_RE = re.compile(
    r"^(?:section|namespace|end|theorem|lemma|def|abbrev|noncomputable|"
    r"instance|structure|class|variable|open)\b"
)

# Nolint annotation for this check
NOLINT_RE = re.compile(r"@\[.*nolint.*vacuousAxiom.*\]")


# ============================================================
# Scanner
# ============================================================

def scan_file(filepath):
    """Scan a single Lean file for vacuous axiomatizations.

    Returns list of findings: {file, struct_name, struct_line, fields, severity, pattern}.
    """
    try:
        # errors="replace" so a stray non-UTF8 byte cannot drop a whole
        # file from the audit; OSError is warned, not silently swallowed.
        with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
            content = f.read()
    except OSError as e:
        rel = os.path.relpath(filepath, PROJECT_DIR)
        FILES_SKIPPED.append(rel)
        print(f"WARNING: skipped unreadable file {rel}: {e}", file=sys.stderr)
        return []

    lines = content.split('\n')
    results = []
    rel_path = os.path.relpath(filepath, PROJECT_DIR)

    i = 0
    while i < len(lines):
        line = lines[i]

        # Check for nolint on preceding line
        if i > 0 and NOLINT_RE.search(lines[i - 1]):
            i += 1
            continue

        m = STRUCT_RE.match(line)
        if not m:
            i += 1
            continue

        struct_kind = m.group("kind")  # structure or class
        struct_name = m.group("name")
        struct_line = i + 1  # 1-indexed

        # Scan fields until end of structure
        bare_props = []
        forall_props = []
        total_fields = 0
        j = i + 1
        in_where = False

        while j < len(lines):
            fline = lines[j]
            stripped = fline.strip()

            # Skip empty lines, comments, extends
            if not stripped or stripped.startswith('--') or stripped.startswith('/-'):
                j += 1
                continue

            if stripped == 'where':
                in_where = True
                j += 1
                continue

            # End of structure
            if END_STRUCT_RE.match(fline) and not fline.startswith(' '):
                break

            # Detect fields (indented lines with : that aren't tactics)
            if re.match(r'^\s+\w+\s*:', fline) and not stripped.startswith('|'):
                total_fields += 1

                # Skip fields with specific Prop content (not bare)
                if SPECIFIC_PROP_RE.search(fline):
                    j += 1
                    continue

                # Check bare Prop
                bp = BARE_PROP_RE.match(fline)
                if bp:
                    bare_props.append({
                        'name': bp.group(1),
                        'line': j + 1,
                        'text': stripped,
                        'pattern': 'bare_prop'
                    })

                # Check ∀ Prop
                fp = FORALL_PROP_RE.match(fline)
                if fp:
                    forall_props.append({
                        'name': fp.group(1),
                        'line': j + 1,
                        'text': stripped,
                        'pattern': 'forall_prop'
                    })

            j += 1

        all_vacuous = bare_props + forall_props

        if all_vacuous:
            # Determine severity
            if len(bare_props) >= total_fields and total_fields > 0 and len(bare_props) > 1:
                severity = 'critical'  # ALL fields are bare Props
            elif len(bare_props) >= 2:
                severity = 'high'
            elif len(bare_props) == 1:
                severity = 'medium'
            else:
                severity = 'low'  # only forall_props

            results.append({
                'file': rel_path,
                'struct_name': struct_name,
                'struct_kind': struct_kind,
                'struct_line': struct_line,
                'total_fields': total_fields,
                'bare_prop_count': len(bare_props),
                'forall_prop_count': len(forall_props),
                'fields': all_vacuous,
                'severity': severity,
            })

        i = j  # skip past the structure

    return results


def count_downstream_theorems(findings, sorry_db_path):
    """Count how many 'done' theorems exist in files with vacuous structures."""
    if not os.path.exists(sorry_db_path):
        return 0

    try:
        with open(sorry_db_path, 'r') as f:
            db = json.load(f)
    except (json.JSONDecodeError, FileNotFoundError):
        return 0

    affected_files = {f['file'] for f in findings}
    tainted = 0
    for entry in db.get('sorrys', []):
        if entry.get('status') == 'done':
            entry_file = entry.get('file', '')
            if entry_file in affected_files:
                tainted += 1

    return tainted


def main():
    parser = argparse.ArgumentParser(description="Detect vacuous axiomatizations in structures")
    parser.add_argument('--summary', action='store_true', help='Print summary only')
    parser.add_argument('--json', action='store_true', help='Output JSON')
    args = parser.parse_args()

    # Scan all .lean files
    all_findings = []
    for root, dirs, files in os.walk(LEAN_DIR):
        # Skip .lake
        dirs[:] = [d for d in dirs if d != '.lake']
        for fname in sorted(files):
            if fname.endswith('.lean'):
                filepath = os.path.join(root, fname)
                findings = scan_file(filepath)
                all_findings.extend(findings)

    # Count downstream impact
    tainted_done = count_downstream_theorems(all_findings, SORRY_DB_PATH)

    # Counts by severity
    by_severity = {}
    for f in all_findings:
        sev = f['severity']
        by_severity[sev] = by_severity.get(sev, 0) + 1

    total_bare = sum(f['bare_prop_count'] for f in all_findings)
    total_forall = sum(f['forall_prop_count'] for f in all_findings)

    if args.json:
        output = {
            'findings': all_findings,
            'summary': {
                'total_structures': len(all_findings),
                'bare_prop_fields': total_bare,
                'forall_prop_fields': total_forall,
                'by_severity': by_severity,
                'tainted_done': tainted_done,
                'files_skipped': FILES_SKIPPED,
            }
        }
        print(json.dumps(output, indent=2))
        # Same severity gate as --summary and the full report: a harness
        # consuming the machine-readable mode must not see exit 0 on
        # critical/high findings.
        if by_severity.get('critical', 0) > 0 or by_severity.get('high', 0) > 0:
            sys.exit(1)
        return

    if args.summary:
        sev_str = ", ".join(f"{v} {k}" for k, v in sorted(by_severity.items(),
                            key=lambda x: ['critical','high','medium','low'].index(x[0])
                            if x[0] in ['critical','high','medium','low'] else 99))
        print(f"Vacuous axioms: {len(all_findings)} structures with {total_bare} bare Prop fields "
              f"({sev_str}), {tainted_done} tainted done"
              + (f", {len(FILES_SKIPPED)} files skipped" if FILES_SKIPPED else ""))
        # Exit with error if critical or high
        if by_severity.get('critical', 0) > 0 or by_severity.get('high', 0) > 0:
            sys.exit(1)
        return

    # Full report
    print("=" * 60)
    print("  Vacuous Axiom Audit (18th integrity dimension)")
    print("=" * 60)
    print()

    if not all_findings:
        print("  No vacuous axiomatizations found.")
        print()
        return

    for f in sorted(all_findings, key=lambda x: ['critical','high','medium','low'].index(x['severity'])
                    if x['severity'] in ['critical','high','medium','low'] else 99):
        sev_tag = f"[{f['severity'].upper()}]"
        print(f"  {sev_tag} {f['struct_kind']} {f['struct_name']} ({f['file']}:{f['struct_line']})")
        print(f"    {f['bare_prop_count']} bare Prop fields / {f['total_fields']} total fields")
        for field in f['fields']:
            print(f"      L{field['line']}: {field['text']}")
        print()

    print("-" * 60)
    print(f"  Total: {len(all_findings)} structures, {total_bare} bare Prop + {total_forall} forall Prop fields")
    print(f"  Severity: {', '.join(f'{v} {k}' for k, v in sorted(by_severity.items()))}")
    print(f"  Tainted done: {tainted_done} proofs in affected files")
    if FILES_SKIPPED:
        print(f"  WARNING: {len(FILES_SKIPPED)} unreadable files skipped "
              f"(unscanned territory)")
    print("=" * 60)

    if by_severity.get('critical', 0) > 0 or by_severity.get('high', 0) > 0:
        sys.exit(1)


if __name__ == '__main__':
    main()
