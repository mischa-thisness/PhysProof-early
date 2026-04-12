#!/usr/bin/env python3
"""
reclassify-unblocked.py — Auto-reclassify blocked sorrys when blockers resolve.

Two kinds of blockers in .sorry-db:
  1. Sorry names (e.g., "adjoint") — resolvable when the sorry is done
  2. Category labels (e.g., "matrix_lie", "wightman") — milestone/topic tags
     that don't map to individual sorrys

This script:
  - Identifies sorrys blocked by sorry names that are now done
  - Removes resolved blockers from blocked_by lists
  - Reports which category labels are closest to "complete" (all sorrys
    in that category are done)
  - Optionally computes impact: "proving X would unblock Y, Z, W"

Usage:
  python3 scripts/reclassify-unblocked.py                # apply changes
  python3 scripts/reclassify-unblocked.py --dry-run      # preview only
  python3 scripts/reclassify-unblocked.py --summary      # one-line summary
  python3 scripts/reclassify-unblocked.py --impact <name> # show unblock cascade
"""

import argparse
import json
import os
import re
import sys
import tempfile
from collections import defaultdict


def load_db(path='.sorry-db'):
    with open(path) as f:
        return json.load(f)


def save_db(db, path='.sorry-db'):
    with tempfile.NamedTemporaryFile('w', dir='.', suffix='.sorry-db.tmp', delete=False) as tmp:
        json.dump(db, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, path)


def build_name_index(sorrys):
    """Map name/decl_name to sorry entry for resolution."""
    index = {}
    for sorry in sorrys:
        for field in ('name', 'decl_name'):
            name = sorry.get(field, '')
            if name:
                index[name] = sorry
                # Also index without kind prefix
                cleaned = re.sub(r'^(?:theorem|def|instance|lemma|noncomputable (?:def|instance))\s+', '', name)
                if cleaned != name:
                    index[cleaned] = sorry
    return index


def classify_blocker(blocker, name_index):
    """Classify a blocker as sorry-name or category-label."""
    if blocker in name_index:
        sorry = name_index[blocker]
        return ('sorry', sorry.get('status', 'open'))
    return ('category', None)


def compute_category_progress(sorrys):
    """For each category label used in blocked_by, compute how many sorrys
    in that category are done vs. open."""
    # Collect all category labels
    all_blockers = set()
    for s in sorrys:
        all_blockers.update(s.get('blocked_by', []))

    name_index = build_name_index(sorrys)
    categories = {b for b in all_blockers if b not in name_index}

    # For each category, find sorrys that list it in their tags or
    # whose file/module matches the category pattern
    progress = {}
    for cat in sorted(categories):
        # Count sorrys blocked by this category
        blocked_count = sum(1 for s in sorrys if cat in s.get('blocked_by', []) and s.get('status') != 'done')
        done_count = sum(1 for s in sorrys if cat in s.get('blocked_by', []) and s.get('status') == 'done')
        if blocked_count + done_count > 0:
            progress[cat] = {
                'done': done_count,
                'open': blocked_count,
                'total': done_count + blocked_count,
                'pct': round(100 * done_count / (done_count + blocked_count)),
            }

    return progress


def reclassify(db, dry_run=False):
    """Find and resolve sorry-name blockers that are now done."""
    sorrys = db.get('sorrys', [])
    name_index = build_name_index(sorrys)

    stats = {
        'blockers_resolved': 0,
        'sorrys_unblocked': 0,
        'changes': [],
    }

    for sorry in sorrys:
        if sorry.get('status') == 'done':
            continue

        blocked_by = sorry.get('blocked_by', [])
        if not blocked_by:
            continue

        resolved = []
        remaining = []

        for blocker in blocked_by:
            kind, status = classify_blocker(blocker, name_index)
            if kind == 'sorry' and status == 'done':
                resolved.append(blocker)
                stats['blockers_resolved'] += 1
            else:
                remaining.append(blocker)

        if resolved:
            name = sorry.get('decl_name', sorry.get('name', '?'))
            stats['changes'].append(
                f"  {name}: resolved blockers {resolved}"
                + (f" ({len(remaining)} remaining)" if remaining else " (fully unblocked)")
            )

            if not dry_run:
                sorry['blocked_by'] = remaining

            if not remaining:
                stats['sorrys_unblocked'] += 1

    return stats


def compute_impact(db, target_name):
    """Show what would be unblocked if target_name were proved."""
    sorrys = db.get('sorrys', [])
    name_index = build_name_index(sorrys)

    if target_name not in name_index:
        print(f"Sorry '{target_name}' not found in .sorry-db", file=sys.stderr)
        return

    target = name_index[target_name]
    print(f"Impact of proving {target_name}:")
    print(f"  Current status: {target.get('status', '?')}")
    print()

    # Find sorrys that list this target in blocked_by
    direct = []
    for sorry in sorrys:
        if sorry.get('status') == 'done':
            continue
        if target_name in sorry.get('blocked_by', []):
            remaining = [b for b in sorry.get('blocked_by', []) if b != target_name]
            direct.append((sorry, remaining))

    if not direct:
        print("  No sorrys are blocked by this target.")
        return

    immediately_unblocked = [(s, r) for s, r in direct if not r]
    still_blocked = [(s, r) for s, r in direct if r]

    if immediately_unblocked:
        print(f"  Immediately unblocked ({len(immediately_unblocked)}):")
        for sorry, _ in immediately_unblocked:
            print(f"    {sorry.get('decl_name', sorry.get('name'))}")

    if still_blocked:
        print(f"  Still blocked ({len(still_blocked)}, other blockers remain):")
        for sorry, remaining in still_blocked:
            print(f"    {sorry.get('decl_name', sorry.get('name'))} — also needs: {remaining}")


def main():
    parser = argparse.ArgumentParser(
        description='Reclassify blocked sorrys when blockers are resolved'
    )
    parser.add_argument('--dry-run', action='store_true',
                        help='Show what would change without writing')
    parser.add_argument('--summary', action='store_true',
                        help='Print a one-line summary only')
    parser.add_argument('--impact', metavar='NAME',
                        help='Show unblock cascade for a specific sorry')
    parser.add_argument('--categories', action='store_true',
                        help='Show category label progress (milestone completion)')
    parser.add_argument('--sorry-db', default='.sorry-db',
                        help='Path to sorry-db file (default: .sorry-db)')
    args = parser.parse_args()

    if not os.path.exists(args.sorry_db):
        print(f"Error: {args.sorry_db} not found", file=sys.stderr)
        sys.exit(1)

    db = load_db(args.sorry_db)

    # Impact mode
    if args.impact:
        compute_impact(db, args.impact)
        return

    # Category progress mode
    if args.categories:
        progress = compute_category_progress(db.get('sorrys', []))
        print(f"Category blocker progress ({len(progress)} categories):\n")
        for cat, p in sorted(progress.items(), key=lambda x: -x[1]['pct']):
            bar = '#' * (p['pct'] // 5) + '.' * (20 - p['pct'] // 5)
            print(f"  {cat:30s} [{bar}] {p['pct']:3d}% ({p['done']}/{p['total']})")
        return

    # Reclassify mode
    stats = reclassify(db, dry_run=args.dry_run)

    if args.summary:
        if stats['blockers_resolved'] == 0:
            print("Reclassify: no blockers resolved")
        else:
            print(
                f"Reclassify: {stats['blockers_resolved']} blockers resolved, "
                f"{stats['sorrys_unblocked']} sorrys fully unblocked"
            )
        return

    if args.dry_run:
        print("=== DRY RUN (no changes written) ===\n")

    if stats['changes']:
        print("Changes:")
        for change in stats['changes']:
            print(change)
        print()

    print(
        f"Resolved {stats['blockers_resolved']} blockers, "
        f"{stats['sorrys_unblocked']} sorrys fully unblocked"
    )

    if not args.dry_run and stats['blockers_resolved'] > 0:
        save_db(db, args.sorry_db)
        print(f"Wrote updated {args.sorry_db}")
    elif not args.dry_run:
        print("No changes needed")


if __name__ == '__main__':
    main()
