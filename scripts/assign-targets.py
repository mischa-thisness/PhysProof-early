#!/usr/bin/env python3
"""
assign-targets.py — Partition proof targets into file-disjoint batches for parallel agents.

Each batch contains sorrys from the same file so agents never conflict.
Batches are ranked by total impact score (sum of individual sorry scores),
with audit-informed bonuses for contagion chains, True placeholder fields,
and sorry'd instances.

Usage:
  python3 scripts/assign-targets.py                  # default: up to 12 batches
  python3 scripts/assign-targets.py --agents 6       # 6 batches
  python3 scripts/assign-targets.py --json            # machine-readable output
  python3 scripts/assign-targets.py --max-per-agent 5 # cap sorrys per agent
"""

import json
import sys
import argparse
import os

# Import shared scoring from next-target.py
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from importlib import import_module

def _import_next_target():
    """Import scoring functions from next-target.py."""
    import importlib.util
    spec = importlib.util.spec_from_file_location(
        "next_target",
        os.path.join(os.path.dirname(os.path.abspath(__file__)), "next-target.py")
    )
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod

nt = _import_next_target()


def main():
    parser = argparse.ArgumentParser(description='Partition proof targets for parallel agents')
    parser.add_argument('--agents', type=int, default=12, help='Max number of agent batches')
    parser.add_argument('--max-per-agent', type=int, default=8, help='Max sorrys per agent')
    parser.add_argument('--json', action='store_true', help='Machine-readable JSON output')
    parser.add_argument('--difficulty', nargs='+', default=None,
                        help='Filter by difficulty (e.g. --difficulty trivial easy medium)')
    parser.add_argument('--no-audit', action='store_true', help='Skip audit cross-referencing')
    args = parser.parse_args()

    db = nt.load_db()
    all_sorrys = db.get('sorrys', [])

    # Load audit data
    audit = None if args.no_audit else nt.load_audit_data()

    # Build node status map
    node_status = {}
    for n in db.get('nodes', []):
        nid = n.get('id', '')
        if nid:
            node_status[nid] = n.get('status', 'open')

    # Filter to ready/open attackable targets
    from _sorry_classify import is_statement_finding
    repairs = nt.active_repairs()
    cur_session = nt._ps.current_session(db)
    candidates = []
    for s in all_sorrys:
        status = s.get('status', 'open')
        if status == 'done':
            continue
        if status not in {'ready', 'open'}:
            continue
        if nt.is_permanent(s) or is_statement_finding(s) or nt.repair_for(s, repairs) is not None:
            continue
        if not nt.check_unblocked(s, all_sorrys, node_status):
            continue
        if args.difficulty and s.get('difficulty', 'unknown') not in args.difficulty:
            continue
        candidates.append(s)

    # Group by file
    by_file = {}
    for s in candidates:
        f = s.get('file', '')
        by_file.setdefault(f, []).append(s)

    # Score each file-group (compute score_sorry once per sorry)
    batches = []
    for filepath, sorrys in by_file.items():
        scored_pairs = [(s, *nt.score_sorry(s, audit, cur_session)) for s in sorrys]
        scored_pairs.sort(key=lambda item: item[1], reverse=True)
        scored_pairs = scored_pairs[:args.max_per_agent]
        total_score = sum(score for _, score, _ in scored_pairs)
        module = filepath.replace('/', '.').replace('.lean', '')
        batches.append({
            'file': filepath,
            'module': module,
            'total_score': total_score,
            'targets': [{
                'name': s['name'],
                'line': s.get('line', 0),
                'difficulty': s.get('difficulty', 'unknown'),
                'score': score,
                'audit_tags': audit_tags,
                'strategy': s.get('strategy', ''),
                'reference': s.get('reference', ''),
                'kind': s.get('kind', ''),
            } for s, score, audit_tags in scored_pairs],
        })

    # Sort batches by total score
    batches.sort(key=lambda b: b['total_score'], reverse=True)
    batches = batches[:args.agents]

    if args.json:
        json.dump(batches, sys.stdout, indent=2)
        print()
        return

    if not batches:
        print("No ready targets to assign.")
        return

    total_targets = sum(len(b['targets']) for b in batches)
    print(f"{'='*60}")
    print(f"  Parallel session: {len(batches)} agents, {total_targets} targets")
    print(f"{'='*60}\n")

    for i, b in enumerate(batches):
        print(f"  Agent {i+1}: {b['file']}")
        print(f"    Module: {b['module']}")
        print(f"    Targets ({len(b['targets'])}):")
        for t in b['targets']:
            diff = t['difficulty']
            tags = f"  [{', '.join(t['audit_tags'])}]" if t['audit_tags'] else ""
            print(f"      - {t['name']} (L{t['line']}, {diff}, score={t['score']}){tags}")
            if t['strategy']:
                s = t['strategy'][:80] + ('...' if len(t['strategy']) > 80 else '')
                print(f"        Strategy: {s}")
        print()

if __name__ == '__main__':
    main()
