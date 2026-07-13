#!/usr/bin/env python3
"""
attempt-log.py — Structured failed attempt history per sorry

Records what strategies were tried, why they failed, and by which session.
Prevents re-trying dead-end approaches across sessions.

Usage:
  python3 scripts/attempt-log.py <name> --session 97 --strategy "bounded transform" --result fail --reason "T not densely defined"
  python3 scripts/attempt-log.py <name> --session 97 --strategy "Cayley transform" --result partial --reason "needs Mathlib PR"
  python3 scripts/attempt-log.py <name> --show          # show attempt history for a sorry
  python3 scripts/attempt-log.py --deadends             # list all sorrys with 2+ failed attempts
  python3 scripts/attempt-log.py --suggest <name>       # suggest what NOT to try based on history
"""

import fcntl
import json
import os
import sys


def _resolve_session(explicit):
    """s711: an explicit --session wins; otherwise read .session-number, then
    $SESSION, then 0. (95 historical brute attempts were logged session 0
    because callers omitted --session and the default was a bare 0.)"""
    if explicit:
        return explicit
    try:
        from pathlib import Path as _P
        return int((_P(__file__).resolve().parents[1] / ".session-number").read_text().strip())
    except Exception:
        import os as _os
        try:
            return int(_os.environ.get("SESSION", 0) or 0)
        except Exception:
            return 0
import argparse
from datetime import datetime
from pathlib import Path

# Resolve paths relative to the repo root, not the cwd — invoked from any
# other directory the old relative '.sorry-db' crashed (or worse, save_db
# wrote a stray .sorry-db into an unrelated directory).
PROJECT_DIR = Path(__file__).resolve().parents[1]
SORRY_DB = PROJECT_DIR / '.sorry-db'
SORRY_DB_LOCK = PROJECT_DIR / '.sorry-db.lock'


# Strategy prefixes that represent a GENUINE proof attempt (one that tries to
# advance the proof), vs bail/meta steps that do NOT — re-verifying the
# statement, writing a post-mortem, reclassifying/reopening. The STALENESS clock
# (effort-rot.py) only resets on a real attempt: the 2026-06-18 audit found the
# RED-12 were kept looking "fresh" by `verification:`/POSTMORTEM bail entries
# ("surrender dressed as diligence"). We err toward calling an attempt a bail —
# a target wrongly judged stale just keeps getting offered, which is the goal.
REAL_ATTEMPT_PREFIXES = ('mathlib-lookup', 'direct', 'decomposition',
                         'alt', 'alternative', 'parallel', 'brute', 'axle')
BAIL_ATTEMPT_MARKERS = ('postmortem', 'verification', 'restate', 'reclassif',
                        'reopen', 'classify')


def is_real_proof_attempt(strategy, result=None):
    """True iff this logged attempt is a genuine proof attempt (resets the
    staleness clock). A `verification:`/POSTMORTEM/reclassify entry is diligence,
    not an attack, and must NOT make a neglected target look freshly-worked."""
    s = (strategy or '').strip().lower()
    if any(m in s for m in BAIL_ATTEMPT_MARKERS):
        return False
    head = s.split(':', 1)[0]
    return head in REAL_ATTEMPT_PREFIXES


def load_db():
    with open(SORRY_DB) as f:
        return json.load(f)


def save_db(db):
    import tempfile
    with tempfile.NamedTemporaryFile('w', dir=PROJECT_DIR, suffix='.sorry-db.tmp',
                                     delete=False) as tmp:
        json.dump(db, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, SORRY_DB)


def find_sorry(db, name, allow_orphan=False):
    """Find sorry by name (exact or substring match).

    If allow_orphan=True and no entry matches, append a stub entry to the
    db (kind='orphan', no file/line) so logging works for sorrys added
    mid-session before the next `make scan`.  Carry-forward §10 from
    session 314.
    """
    sorrys = db.get('sorrys', [])
    for i, s in enumerate(sorrys):
        if s['name'] == name:
            return i, s
    matches = [(i, s) for i, s in enumerate(sorrys) if name.lower() in s['name'].lower()]
    if len(matches) == 1:
        return matches[0]
    if len(matches) > 1:
        print(f"Ambiguous name '{name}'. Matches:")
        for i, s in matches:
            print(f"  [{i}] {s['name']} ({s['file']}:{s['line']})")
        sys.exit(1)
    if allow_orphan:
        stub = {
            'name': name,
            'file': '',
            'line': 0,
            'status': 'orphan-logged',
            'difficulty': 'unknown',
            'kind': 'orphan',
            'attempt_history': [],
            'note': 'Stub created by attempt-log --allow-orphan; replace on next `make scan`.',
        }
        sorrys.append(stub)
        db['sorrys'] = sorrys
        return len(sorrys) - 1, stub
    print(f"No sorry found matching '{name}'")
    print("  (re-run `make scan` if this is a new mid-session sorry,")
    print("   or pass --allow-orphan to append a stub entry to .sorry-db)")
    sys.exit(1)


def show_attempts(sorry):
    """Display attempt history for a sorry."""
    attempts = sorry.get('attempt_history', [])
    name = sorry['name']
    if not attempts:
        print(f"  {name}: no recorded attempts")
        if sorry.get('last_attempt_notes'):
            print(f"    (legacy notes: {sorry['last_attempt_notes']})")
        return

    print(f"  {name} — {len(attempts)} attempt(s):")
    for i, a in enumerate(attempts):
        result_icon = {'fail': '✗', 'partial': '◐', 'success': '✓'}.get(a['result'], '?')
        print(f"    [{i+1}] {result_icon} session {a.get('session', '?'):>3}  {a['strategy']}")
        print(f"        → {a['result']}: {a.get('reason', 'no reason recorded')}")
        if a.get('lines_written'):
            print(f"        ({a['lines_written']} lines written)")
        if a.get('key_error'):
            print(f"        key error: {a['key_error']}")


def main():
    parser = argparse.ArgumentParser(description='Structured attempt history for sorry entries')
    parser.add_argument('name', nargs='?', help='Sorry name (exact or substring)')
    parser.add_argument('--session', type=int, help='Session number')
    parser.add_argument('--strategy', help='Strategy attempted')
    parser.add_argument('--result', choices=['fail', 'partial', 'success'], help='Outcome')
    parser.add_argument('--reason', help='Why it failed/succeeded')
    parser.add_argument('--lines-written', type=int, help='Lines of proof written (even if reverted)')
    parser.add_argument('--key-error', help='Key Lean error message encountered')
    parser.add_argument('--show', action='store_true', help='Show attempt history for a sorry')
    parser.add_argument('--deadends', action='store_true', help='List sorrys with 2+ failed attempts')
    parser.add_argument('--suggest', action='store_true', help='Show what NOT to try for a sorry')
    parser.add_argument('--summary', action='store_true', help='One-line summary for session briefing')
    parser.add_argument('--allow-orphan', action='store_true',
                        help='If sorry not in DB, append a stub entry (mid-session sorrys before next scan)')
    args = parser.parse_args()

    db = load_db()

    if args.deadends:
        sorrys = db.get('sorrys', [])
        deadends = []
        for s in sorrys:
            if s.get('status') == 'done':
                continue
            attempts = s.get('attempt_history', [])
            fails = [a for a in attempts if a['result'] == 'fail']
            if len(fails) >= 2:
                deadends.append((s, fails))

        if not deadends:
            print("  No sorrys with 2+ failed attempts.")
            return

        print(f"  {len(deadends)} sorrys with repeated failures:")
        # s713 RSI fix: brute-prove.py logs one fail PER TACTIC (19/sweep), so
        # the raw listing repeated 19 near-identical lines per target per sweep
        # (~12KB of briefing noise). Collapse each same-session brute run into
        # one summary line, and cap the per-target listing (head 3 + tail 4)
        # so the diagnoses (POSTMORTEMs, verifications) stay visible. Full
        # history remains available via `attempt-log.py <name> --show`.
        for s, fails in sorted(deadends, key=lambda x: -len(x[1])):
            print(f"    {s['name']} — {len(fails)} failures:")
            rendered = []
            brute_run = None  # (session, count) for the current consecutive brute run
            for f in fails:
                sess = f.get('session', '?')
                strat = f.get('strategy', '')
                if strat.startswith('brute:'):
                    if brute_run and brute_run[0] == sess:
                        brute_run = (sess, brute_run[1] + 1)
                    else:
                        if brute_run:
                            rendered.append(f"      session {brute_run[0]}: brute sweep ×{brute_run[1]} tactics → all failed (collapsed)")
                        brute_run = (sess, 1)
                    continue
                if brute_run:
                    rendered.append(f"      session {brute_run[0]}: brute sweep ×{brute_run[1]} tactics → all failed (collapsed)")
                    brute_run = None
                rendered.append(f"      session {sess}: {strat} → {f.get('reason', '?')}")
            if brute_run:
                rendered.append(f"      session {brute_run[0]}: brute sweep ×{brute_run[1]} tactics → all failed (collapsed)")
            if len(rendered) > 8:
                omitted = len(rendered) - 7
                rendered = (rendered[:3]
                            + [f"      … {omitted} more entries collapsed — python3 scripts/attempt-log.py '{s['name']}' --show"]
                            + rendered[-4:])
            for line in rendered:
                print(line)
        return

    if args.summary:
        sorrys = db.get('sorrys', [])
        total_with_history = 0
        total_attempts = 0
        total_fails = 0
        for s in sorrys:
            history = s.get('attempt_history', [])
            if history:
                total_with_history += 1
                total_attempts += len(history)
                total_fails += sum(1 for a in history if a['result'] == 'fail')
        print(f"Attempt history: {total_with_history} sorrys tracked, {total_attempts} attempts ({total_fails} failed)")
        return

    if not args.name:
        parser.print_help()
        return

    if args.show or args.suggest:
        idx, sorry = find_sorry(db, args.name, allow_orphan=args.allow_orphan)
        show_attempts(sorry)
        if args.suggest:
            attempts = sorry.get('attempt_history', [])
            failed_strategies = [a['strategy'] for a in attempts if a['result'] == 'fail']
            if failed_strategies:
                print(f"\n  ⚠ Avoid these strategies (previously failed):")
                for s in failed_strategies:
                    matching = [a for a in attempts if a['strategy'] == s and a['result'] == 'fail']
                    reasons = [a.get('reason', '?') for a in matching]
                    print(f"    ✗ {s}")
                    for r in reasons:
                        print(f"      reason: {r}")
        return

    # Record a new attempt
    if not args.strategy or not args.result:
        print("Error: --strategy and --result are required to log an attempt")
        sys.exit(1)

    attempt = {
        'session': _resolve_session(args.session),
        'strategy': args.strategy,
        'result': args.result,
        'reason': args.reason or '',
        'timestamp': datetime.now().isoformat(),
    }
    if args.lines_written is not None:
        attempt['lines_written'] = args.lines_written
    if args.key_error:
        attempt['key_error'] = args.key_error

    # Read-modify-write under flock: .sorry-db is concurrently written by
    # scanners/daemons and parallel sessions, so re-load + mutate + save
    # inside the lock — otherwise a concurrent writer's update landing
    # between our load and os.replace is silently lost. Same shape as
    # daemon-supervisor.py's locked_registry_update.
    with open(SORRY_DB_LOCK, 'w') as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        db = load_db()
        idx, sorry = find_sorry(db, args.name, allow_orphan=args.allow_orphan)

        # Handle three states: missing key, key with None value, key with list.
        # The bug was: `if 'attempt_history' not in sorry` only catches missing;
        # when value is None (common on legacy records), `.append` crashes AND
        # effort-session-audit.py reads None as 'no attempts this session'.
        # See session 311 journal for full diagnosis.
        if sorry.get('attempt_history') is None:
            sorry['attempt_history'] = []
        sorry['attempt_history'].append(attempt)

        # Also update legacy fields for backward compat
        sorry['attempts'] = len(sorry['attempt_history'])
        sorry['last_attempt'] = attempt['timestamp']
        sorry['last_attempt_notes'] = f"[{args.result}] {args.strategy}: {args.reason or 'no reason'}"

        # ── Session provenance for the rot detector (audit 2026-06-18, R2) ──
        # last_attempt_session: any attempt. last_real_attempt_session: only a
        # genuine proof attempt — so a `verification:`/POSTMORTEM bail can never
        # silently reset the staleness clock on a neglected target.
        sess = attempt['session']
        if isinstance(sess, int) and sess > 0:
            sorry['last_attempt_session'] = max(sess, sorry.get('last_attempt_session') or 0)
            if is_real_proof_attempt(args.strategy, args.result):
                sorry['last_real_attempt_session'] = max(
                    sess, sorry.get('last_real_attempt_session') or 0)

        db['sorrys'][idx] = sorry
        save_db(db)

    icon = {'fail': '✗', 'partial': '◐', 'success': '✓'}[args.result]
    print(f"  {icon} Logged attempt #{len(sorry['attempt_history'])} for {sorry['name']}")
    print(f"    strategy: {args.strategy}")
    print(f"    result: {args.result}")
    if args.reason:
        print(f"    reason: {args.reason}")


if __name__ == '__main__':
    main()
