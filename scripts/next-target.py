#!/usr/bin/env python3
"""
next-target.py — Compute the highest-impact next proof target.

Reads .sorry-db and ranks "ready" sorrys by impact score:
  score = (blocks_count * 10) - (difficulty * 3) - (attempts * 2)

Usage:
  python3 scripts/next-target.py            # top 5 targets
  python3 scripts/next-target.py --top 10   # top 10
  python3 scripts/next-target.py --json     # machine-readable
  python3 scripts/next-target.py --all      # include stuck/blocked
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
    has_strategy = 2 if s.get('strategy') else 0  # bonus for having a strategy
    # Definition/structure/instance sorrys cascade worse than theorem sorrys
    # because downstream code depends on their *values*, not just their types
    is_def = s.get('kind', '') in ('def', 'structure', 'class', 'instance')
    def_bonus = 5 if is_def else 0
    return blocks * 10 - diff * 3 - attempts * 2 - stuck + has_strategy + def_bonus

def check_unblocked(sorry, all_sorrys, node_status=None):
    """Check if all blockers are resolved.

    blocked_by may contain sorry names OR dashboard node IDs.
    We check both: sorry-db entries by name, and nodes by ID.
    """
    blocked_by = sorry.get('blocked_by', [])
    if not blocked_by:
        return True
    for blocker in blocked_by:
        # Check as sorry name first
        blocker_entries = [s for s in all_sorrys if s['name'] == blocker]
        if blocker_entries:
            if blocker_entries[0].get('status') != 'done':
                return False
            continue
        # Check as dashboard node ID
        if node_status and blocker in node_status:
            if node_status[blocker] != 'done':
                return False
            continue
        # Unknown blocker — treat as unresolved (conservative)
        return False
    return True

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--json', action='store_true')
    parser.add_argument('--top', type=int, default=5)
    parser.add_argument('--all', action='store_true', help='Include stuck/blocked')
    args = parser.parse_args()

    db = load_db()
    all_sorrys = db.get('sorrys', [])

    # Build node status map for resolving dashboard node ID blockers
    node_status = {}
    for n in db.get('nodes', []):
        nid = n.get('id', '')
        if nid:
            node_status[nid] = n.get('status', 'open')

    valid_statuses = {'ready', 'open'}
    if args.all:
        valid_statuses.update({'stuck', 'blocked', 'in-progress'})

    targets = []
    for s in all_sorrys:
        status = s.get('status', 'open')
        if status == 'done':
            continue
        if status not in valid_statuses:
            continue
        if not check_unblocked(s, all_sorrys, node_status):
            continue

        targets.append({
            'name': s['name'],
            'file': s['file'],
            'line': s['line'],
            'score': score_sorry(s),
            'blocks': len(s.get('blocks', [])),
            'difficulty': s.get('difficulty', 'unknown'),
            'strategy': s.get('strategy', ''),
            'attempts': s.get('attempts', 0),
            'notes': s.get('last_attempt_notes', ''),
            'reference': s.get('reference', ''),
            'status': s.get('status', 'open'),
        })

    targets.sort(key=lambda t: t['score'], reverse=True)
    targets = targets[:args.top]

    if args.json:
        json.dump(targets, sys.stdout, indent=2)
        return

    if not targets:
        print("No ready targets. Everything is either blocked or done.")
        blocked = [s for s in all_sorrys if s.get('status') == 'blocked']
        if blocked:
            print(f"\n{len(blocked)} blocked sorrys waiting on upstream:")
            for s in blocked[:5]:
                print(f"  {s['name']} ← blocked by: {', '.join(s.get('blocked_by', []))}")
        return

    stats = db.get('stats', {})
    print(f"{'='*60}")
    print(f"  Top {len(targets)} proof targets")
    print(f"  Total: {stats.get('total',0)} open | {stats.get('done',0)} done | {stats.get('stuck',0)} stuck")
    print(f"{'='*60}\n")

    for i, t in enumerate(targets):
        marker = "→" if i == 0 else " "
        print(f" {marker} {i+1}. {t['name']}")
        print(f"      {t['file']}:{t['line']}")
        print(f"      Difficulty: {t['difficulty']}  |  Unblocks: {t['blocks']}  |  Attempts: {t['attempts']}")
        if t['strategy']:
            s = t['strategy'][:90] + ('...' if len(t['strategy']) > 90 else '')
            print(f"      Strategy: {s}")
        if t['reference']:
            print(f"      Ref: {t['reference']}")
        if t['notes']:
            n = t['notes'][:90] + ('...' if len(t['notes']) > 90 else '')
            print(f"      Last attempt: {n}")
        print()

if __name__ == '__main__':
    main()
