#!/usr/bin/env python3
"""
axiom-debt.py — Track Mathlib axiom debt in PhysProof.

Scans for mathlibDebt_ axioms and reports which are still referenced
by downstream code. When Mathlib adds the missing infrastructure,
axioms should be replaced with real instances.

Usage:
  python3 scripts/axiom-debt.py              # full report
  python3 scripts/axiom-debt.py --summary    # one-line summary
  python3 scripts/axiom-debt.py --json       # machine-readable
"""

import json
import os
import re
import sys
import argparse
import glob

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")


def find_axiom_declarations():
    """Find all mathlibDebt_ axiom declarations."""
    axioms = []
    axiom_re = re.compile(r'^\s*axiom\s+(mathlibDebt_\w+)', re.MULTILINE)

    for filepath in glob.glob(os.path.join(LEAN_DIR, '**/*.lean'), recursive=True):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        with open(filepath, encoding='utf-8', errors='replace') as f:
            content = f.read()
        for m in axiom_re.finditer(content):
            line_num = content[:m.start()].count('\n') + 1
            axioms.append({
                'name': m.group(1),
                'file': rel,
                'line': line_num,
            })

    return axioms


def find_axiom_usages(axiom_names):
    """Find all files that reference mathlibDebt_ axioms."""
    usages = {}  # axiom_name -> list of {file, line}

    for name in axiom_names:
        usages[name] = []

    for filepath in glob.glob(os.path.join(LEAN_DIR, '**/*.lean'), recursive=True):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        # Skip the declaration file itself
        if 'Axioms/MathLibDebt' in rel:
            continue

        with open(filepath, encoding='utf-8', errors='replace') as f:
            for i, line in enumerate(f, 1):
                for name in axiom_names:
                    if name in line:
                        usages[name].append({'file': rel, 'line': i})

    return usages


def main():
    parser = argparse.ArgumentParser(description="Track Mathlib axiom debt")
    parser.add_argument('--summary', action='store_true')
    parser.add_argument('--json', action='store_true')
    args = parser.parse_args()

    axioms = find_axiom_declarations()
    axiom_names = [a['name'] for a in axioms]
    usages = find_axiom_usages(axiom_names)

    report = {
        'total_axioms': len(axioms),
        'used_axioms': sum(1 for n in axiom_names if usages.get(n)),
        'unused_axioms': sum(1 for n in axiom_names if not usages.get(n)),
        'axioms': []
    }

    for a in axioms:
        uses = usages.get(a['name'], [])
        report['axioms'].append({
            'name': a['name'],
            'declared_in': a['file'],
            'declared_line': a['line'],
            'usage_count': len(uses),
            'used_in': uses,
            'status': 'ACTIVE' if uses else 'UNUSED'
        })

    if args.json:
        print(json.dumps(report, indent=2))
        return

    print(f"\nMathlib Axiom Debt Report")
    print(f"{'='*50}")
    print(f"  Total axioms: {report['total_axioms']}")
    print(f"  Used (downstream depends on them): {report['used_axioms']}")
    print(f"  Unused (can be removed): {report['unused_axioms']}")
    print()

    for a in report['axioms']:
        status = "ACTIVE" if a['usage_count'] > 0 else "UNUSED"
        if args.summary:
            print(f"  [{status:6s}] {a['name']} ({a['usage_count']} uses)")
        else:
            print(f"  {a['name']}")
            print(f"    Declared: {a['declared_in']}:{a['declared_line']}")
            print(f"    Status: {status} ({a['usage_count']} downstream uses)")
            for u in a['used_in'][:5]:
                print(f"      {u['file']}:{u['line']}")
            if a['usage_count'] > 5:
                print(f"      ... and {a['usage_count'] - 5} more")
            print()


if __name__ == '__main__':
    main()
