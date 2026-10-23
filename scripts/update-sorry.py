#!/usr/bin/env python3
"""
update-sorry.py — Update a sorry entry in .sorry-db
Used by Claude Code at end of session to record progress.
Self-cycle and existence checks on --blocked-by/--blocks (prevents circular deps).

Usage:
  python3 scripts/update-sorry.py <name> --status done
  python3 scripts/update-sorry.py <name> --status stuck --notes "Got stuck on coercion"
  python3 scripts/update-sorry.py <name> --status ready --strategy "Use bounded transform"
  python3 scripts/update-sorry.py <name> --attempts 3
  python3 scripts/update-sorry.py <name> --blocks "stones_theorem,spectral_theorem"
  python3 scripts/update-sorry.py <name> --blocked-by "spectrum_real"
  python3 scripts/update-sorry.py <name> --difficulty hard
  python3 scripts/update-sorry.py <name> --tags "phase-1,spectral-theory"

  python3 scripts/update-sorry.py --list                # list all sorrys with index
  python3 scripts/update-sorry.py --list-ready          # list ready sorrys only
"""

import json
import os
import sys
import tempfile
import argparse
from datetime import datetime

def load_db():
    with open('.sorry-db') as f:
        return json.load(f)

def save_db(db):
    import fcntl
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from _atomic_json import write_json
    with open('.sorry-db.lock', 'a') as lf:
        fcntl.flock(lf, fcntl.LOCK_EX)
        try:
            write_json('.sorry-db', db, indent=2)
        finally:
            fcntl.flock(lf, fcntl.LOCK_UN)

def find_sorry(db, name):
    """Find sorry by name (exact or substring match)."""
    sorrys = db.get('sorrys', [])
    # Exact match first
    for i, s in enumerate(sorrys):
        if s['name'] == name:
            return i, s
    # Substring match
    matches = [(i, s) for i, s in enumerate(sorrys) if name.lower() in s['name'].lower()]
    if len(matches) == 1:
        return matches[0]
    if len(matches) > 1:
        print(f"Ambiguous name '{name}'. Matches:")
        for i, s in matches:
            print(f"  [{i}] {s['name']} ({s['file']}:{s['line']})")
        sys.exit(1)
    print(f"No sorry found matching '{name}'")
    sys.exit(1)

def recount_stats(db):
    # s707 fix: this file carried a LEGACY inline recount that ignored the
    # per-entry provenance tags, so any update-sorry.py write silently
    # reverted the honest published done-count (679) to the raw historical
    # count (813) and dropped the done_historical/provenance_census keys —
    # exactly the corruption class _sorry_stats.py's docstring warns about.
    # Delegate to the ONE canonical recount.
    from _sorry_stats import recount_stats as _canonical_recount
    _canonical_recount(db)

def main():
    parser = argparse.ArgumentParser(description='Update .sorry-db entries')
    parser.add_argument('name', nargs='?', help='Sorry name (exact or substring)')
    parser.add_argument('--status', choices=['open', 'ready', 'blocked', 'in-progress', 'stuck', 'permanent', 'done'])
    parser.add_argument('--notes', help='Attempt notes')
    parser.add_argument('--strategy', help='Proof strategy')
    parser.add_argument('--difficulty', choices=['trivial', 'easy', 'medium', 'hard', 'very-hard'])
    parser.add_argument('--attempts', type=int, help='Set attempt count')
    parser.add_argument('--bump', action='store_true', help='Increment attempt count by 1')
    parser.add_argument('--blocks', help='Comma-separated list of sorrys this unblocks')
    parser.add_argument('--blocked-by', help='Comma-separated list of sorrys blocking this')
    parser.add_argument('--tags',
                        help='Comma-separated tags — REPLACES the existing '
                             'set. Use --add-tag to append.')
    parser.add_argument('--add-tag', action='append', default=[],
                        metavar='TAG',
                        help='Append a tag, preserving the existing set. '
                             'Repeatable. Idempotent.')
    parser.add_argument('--reference', help='Reference (textbook, paper)')
    # Architectural state fields
    parser.add_argument('--dummy-model', dest='dummy_model_candidate', help='Dummy model candidate type (e.g. "Unit", "EuclideanSpace")')
    parser.add_argument('--is-axiom-candidate', dest='is_axiom_candidate', choices=['true', 'false'], help='Can this be replaced by an axiom?')
    parser.add_argument('--downgrade-strategy', dest='downgrade_strategy', help='Temporary bypass strategy')
    parser.add_argument('--universe-poly', dest='universe_polymorphism', help='Comma-separated universe levels (e.g. "Type u,Type v")')
    parser.add_argument('--missing-tc', dest='missing_typeclasses', help='Comma-separated missing typeclasses')
    parser.add_argument('--elaborator-errors', dest='known_elaborator_errors', help='Known elaborator error message')
    parser.add_argument('--mathlib-imports', dest='required_mathlib_imports', help='Comma-separated required Mathlib imports')
    parser.add_argument('--tracker-url', dest='external_tracker_url', help='External tracker URL (Zulip, GitHub issue)')
    parser.add_argument('--statement-typechecks', dest='statement_typechecks', choices=['true', 'false'], help='Does the type signature elaborate cleanly?')
    parser.add_argument('--list', action='store_true', help='List all sorrys')
    parser.add_argument('--list-ready', action='store_true', help='List ready sorrys')
    args = parser.parse_args()

    db = load_db()
    sorrys = db.get('sorrys', [])

    if args.list or args.list_ready:
        for i, s in enumerate(sorrys):
            status = s.get('status', 'open')
            if args.list_ready and status not in ('open', 'ready'):
                continue
            diff = s.get('difficulty', '?')
            blocks = len(s.get('blocks', []))
            marker = '✅' if status == 'done' else '🔒' if status == 'permanent' else '❌' if status == 'stuck' else '⏳' if status == 'blocked' else '◯'
            print(f"  {marker} [{i}] {s['name']:40s}  {status:12s}  {diff:10s}  blocks:{blocks}")
        return

    if not args.name:
        parser.print_help()
        return

    idx, sorry = find_sorry(db, args.name)

    if args.status:
        sorry['status'] = args.status
        if args.status == 'done':
            sorry['last_attempt'] = datetime.now().isoformat()
            print(f"🎉 Marked '{sorry['name']}' as DONE!")
        elif args.status == 'stuck':
            print(f"📌 Marked '{sorry['name']}' as stuck")
        elif args.status == 'permanent':
            print(f"🔒 Marked '{sorry['name']}' as permanent-by-design (intentional open gap, not a target)")
        else:
            print(f"Updated '{sorry['name']}' status → {args.status}")

    if args.notes:
        sorry['last_attempt_notes'] = args.notes
        sorry['last_attempt'] = datetime.now().isoformat()

    if args.strategy:
        sorry['strategy'] = args.strategy

    if args.difficulty:
        sorry['difficulty'] = args.difficulty

    if args.attempts is not None:
        sorry['attempts'] = args.attempts

    if args.bump:
        sorry['attempts'] = sorry.get('attempts', 0) + 1
        sorry['last_attempt'] = datetime.now().isoformat()

    if args.blocks:
        blocks_list = [b.strip() for b in args.blocks.split(',')]
        if sorry['name'] in blocks_list:
            print(f"ERROR: Self-cycle detected: '{sorry['name']}' cannot block itself")
            sys.exit(1)
        all_names = {s['name'] for s in sorrys}
        for b in blocks_list:
            if b not in all_names:
                print(f"WARNING: blocks target '{b}' not found in sorry-db")
        sorry['blocks'] = blocks_list

    if args.blocked_by:
        blocked_by_list = [b.strip() for b in args.blocked_by.split(',')]
        if sorry['name'] in blocked_by_list:
            print(f"ERROR: Self-cycle detected: '{sorry['name']}' cannot be blocked by itself")
            sys.exit(1)
        all_names = {s['name'] for s in sorrys}
        for b in blocked_by_list:
            if b not in all_names:
                print(f"WARNING: blocked_by target '{b}' not found in sorry-db")
        sorry['blocked_by'] = blocked_by_list
        if sorry['status'] == 'open':
            sorry['status'] = 'blocked'

    if args.tags:
        # REPLACES. s860: tagging a Clay-road capstone `statement-bug` this
        # way silently dropped `millennium-prize`, `capstone` and
        # `honest-unconditional` from `yang_mills_continuum_limit_unconditional`
        # — caught only because the result was printed back. The warning
        # below and `--add-tag` exist so the next caller does not have to be
        # that lucky.
        new_tags = [t.strip() for t in args.tags.split(',') if t.strip()]
        dropped = [t for t in (sorry.get('tags') or []) if t not in new_tags]
        if dropped:
            print(f"  !! --tags REPLACED the tag set; dropped: "
                  f"{', '.join(dropped)}  (use --add-tag to append)")
        sorry['tags'] = new_tags
    if args.add_tag:
        existing = list(sorry.get('tags') or [])
        for t in args.add_tag:
            t = t.strip()
            if t and t not in existing:
                existing.append(t)
        sorry['tags'] = existing

    if args.reference:
        sorry['reference'] = args.reference

    # Architectural state fields
    if args.dummy_model_candidate is not None:
        sorry['dummy_model_candidate'] = args.dummy_model_candidate or None

    if args.is_axiom_candidate is not None:
        sorry['is_axiom_candidate'] = args.is_axiom_candidate == 'true'

    if args.downgrade_strategy is not None:
        sorry['downgrade_strategy'] = args.downgrade_strategy

    if args.universe_polymorphism is not None:
        sorry['universe_polymorphism'] = [u.strip() for u in args.universe_polymorphism.split(',') if u.strip()]

    if args.missing_typeclasses is not None:
        sorry['missing_typeclasses'] = [t.strip() for t in args.missing_typeclasses.split(',') if t.strip()]

    if args.known_elaborator_errors is not None:
        sorry['known_elaborator_errors'] = args.known_elaborator_errors

    if args.required_mathlib_imports is not None:
        sorry['required_mathlib_imports'] = [m.strip() for m in args.required_mathlib_imports.split(',') if m.strip()]

    if args.external_tracker_url is not None:
        sorry['external_tracker_url'] = args.external_tracker_url

    if args.statement_typechecks is not None:
        sorry['statement_typechecks'] = args.statement_typechecks == 'true'


    sorrys[idx] = sorry
    db['sorrys'] = sorrys
    recount_stats(db)
    save_db(db)

    stats = db['stats']
    print(f"  DB: {stats['total']} open, {stats['done']} done, {stats['ready']} ready")

if __name__ == '__main__':
    main()
