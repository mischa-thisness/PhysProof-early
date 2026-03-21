#!/usr/bin/env python3
"""
assign-targets.py — Partition proof targets into file-disjoint batches for parallel agents.

Each batch contains sorrys from the same file so agents never conflict.
Batches are ranked by total impact score (sum of individual sorry scores).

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

DIFFICULTY_SCORES = {
    'trivial': 1, 'easy': 2, 'medium': 3,
    'hard': 5, 'very-hard': 8, 'unknown': 4,
}

def load_db():
    if not os.path.exists('.sorry-db'):
        print("No .sorry-db found. Run: ./scripts/sorry-scan.sh", file=sys.stderr)
        sys.exit(1)
    with open('.sorry-db') as f:
        return json.load(f)

def score_sorry(s):
    blocks = len(s.get('blocks', []))
    diff = DIFFICULTY_SCORES.get(s.get('difficulty', 'unknown'), 4)
    attempts = s.get('attempts', 0)
    stuck = 5 if s.get('status') == 'stuck' else 0
    has_strategy = 2 if s.get('strategy') else 0
    is_def = s.get('kind', '') in ('def', 'structure', 'class', 'instance')
    def_bonus = 5 if is_def else 0
    return blocks * 10 - diff * 3 - attempts * 2 - stuck + has_strategy + def_bonus

def check_unblocked(sorry, all_sorrys, node_status=None):
    """Check if all blockers are resolved.

    blocked_by may contain sorry names OR dashboard node IDs.
    """
    blocked_by = sorry.get('blocked_by', [])
    if not blocked_by:
        return True
    for blocker in blocked_by:
        blocker_entries = [s for s in all_sorrys if s['name'] == blocker]
        if blocker_entries:
            if blocker_entries[0].get('status') != 'done':
                return False
            continue
        if node_status and blocker in node_status:
            if node_status[blocker] != 'done':
                return False
            continue
        return False
    return True

def main():
    parser = argparse.ArgumentParser(description='Partition proof targets for parallel agents')
    parser.add_argument('--agents', type=int, default=12, help='Max number of agent batches')
    parser.add_argument('--max-per-agent', type=int, default=8, help='Max sorrys per agent')
    parser.add_argument('--json', action='store_true', help='Machine-readable JSON output')
    parser.add_argument('--difficulty', nargs='+', default=None,
                        help='Filter by difficulty (e.g. --difficulty trivial easy medium)')
    args = parser.parse_args()

    db = load_db()
    all_sorrys = db.get('sorrys', [])

    # Build node status map for resolving dashboard node ID blockers
    node_status = {}
    for n in db.get('nodes', []):
        nid = n.get('id', '')
        if nid:
            node_status[nid] = n.get('status', 'open')

    # Filter to ready/open targets
    candidates = []
    for s in all_sorrys:
        status = s.get('status', 'open')
        if status == 'done':
            continue
        if status not in {'ready', 'open'}:
            continue
        if not check_unblocked(s, all_sorrys, node_status):
            continue
        if args.difficulty and s.get('difficulty', 'unknown') not in args.difficulty:
            continue
        candidates.append(s)

    # Group by file
    by_file = {}
    for s in candidates:
        f = s.get('file', '')
        by_file.setdefault(f, []).append(s)

    # Score each file-group by sum of sorry scores, sort descending
    batches = []
    for filepath, sorrys in by_file.items():
        scored = sorted(sorrys, key=lambda s: score_sorry(s), reverse=True)
        scored = scored[:args.max_per_agent]  # cap per agent
        total_score = sum(score_sorry(s) for s in scored)
        module = filepath.replace('/', '.').replace('.lean', '')
        batches.append({
            'file': filepath,
            'module': module,
            'total_score': total_score,
            'targets': [{
                'name': s['name'],
                'line': s.get('line', 0),
                'difficulty': s.get('difficulty', 'unknown'),
                'score': score_sorry(s),
                'strategy': s.get('strategy', ''),
                'reference': s.get('reference', ''),
                'kind': s.get('kind', ''),
            } for s in scored],
        })

    # Sort batches by total score, take top N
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
            print(f"      - {t['name']} (L{t['line']}, {diff}, score={t['score']})")
            if t['strategy']:
                s = t['strategy'][:80] + ('...' if len(t['strategy']) > 80 else '')
                print(f"        Strategy: {s}")
        print()

if __name__ == '__main__':
    main()
