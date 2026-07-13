#!/usr/bin/env python3
"""effort-rot.py — the rot detector. "Never give up" enforcement, part R2.

The 2026-06-18 effort-procedure audit found every attackable target frozen
byte-for-byte across 30+ commits: nothing in the loop noticed that a RED
"keep trying" target had not been genuinely attempted in N sessions. RED was
computed and never acted on; the priority ranker buried the hard ones.

This detector closes that gap. For every ATTACKABLE open target it computes
how many sessions have passed since the last GENUINE proof attempt (a
`verification:`/POSTMORTEM bail does NOT count — see attempt-log.is_real_proof_attempt),
and names the single MOST-NEGLECTED target as the mandatory next pickup.

It is consumed by:
  - the session briefing (the "Most neglected" line),
  - regime-detect (PROOF regime should pick up the most-neglected target),
  - effort-session-audit (the hard make-end gate, R1): `advanced_a_red_target`.

Usage:
  python3 scripts/effort-rot.py                 # human report
  python3 scripts/effort-rot.py --json          # machine-readable
  python3 scripts/effort-rot.py --briefing      # one block for the session briefing
  python3 scripts/effort-rot.py --advanced N    # exit 0 iff a RED target got a real
                                                # attempt in session N (gate helper)
"""
from __future__ import annotations

import argparse
import json
import os
import sys
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parents[1]
SORRY_DB = PROJECT_DIR / ".sorry-db"

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import _persistence_score as _ps          # ATTEMPT_FLOOR, current_session
import _sorry_classify as _cls            # classify()
import importlib.util as _ilu

# attempt-log.py has a hyphen → import by path
_spec = _ilu.spec_from_file_location("_attempt_log", str(PROJECT_DIR / "scripts" / "attempt-log.py"))
_al = _ilu.module_from_spec(_spec)
_spec.loader.exec_module(_al)
is_real_proof_attempt = _al.is_real_proof_attempt

ATTEMPT_FLOOR = _ps.ATTEMPT_FLOOR


def load_db() -> dict:
    with open(SORRY_DB) as f:
        return json.load(f)


def _real_attempts(entry: dict) -> list:
    return [a for a in (entry.get("attempt_history") or [])
            if isinstance(a, dict) and is_real_proof_attempt(a.get("strategy"), a.get("result"))]


def last_real_session(entry: dict) -> int | None:
    """Largest session of a genuine proof attempt, recomputed from history so it
    works on a db logged before R2. Falls back to the stored field."""
    sessions = [a.get("session") for a in _real_attempts(entry)
                if isinstance(a.get("session"), int)]
    stored = entry.get("last_real_attempt_session")
    if isinstance(stored, int):
        sessions.append(stored)
    return max(sessions) if sessions else None


def attackable_open(db: dict) -> list:
    """Open targets in the 'attackable' class (excludes done / permanent /
    fatigued_blocker / statement_finding)."""
    out = []
    for s in db.get("sorrys", []):
        if s.get("status") in ("done", "permanent", "vacuous", "orphaned"):
            continue
        if _cls.classify(s) == "attackable":
            out.append(s)
    return out


def neglect_report(db: dict, cur_session: int | None = None) -> list:
    """One row per attackable open target, sorted most-neglected first.

    Neglect key: (sessions since last REAL attempt, then fewest real attempts,
    then most downstream blocks). A never-really-attempted target is maximally
    neglected."""
    if cur_session is None:
        cur_session = _ps.current_session(db)
    rows = []
    for s in attackable_open(db):
        reals = _real_attempts(s)
        last_real = last_real_session(s)
        # None = never genuinely attempted (the most neglected state, honestly
        # labelled rather than collapsed into a session count).
        stale = None if last_real is None else max(0, cur_session - last_real)
        rows.append({
            "name": s.get("name"),
            "file": s.get("file"),
            "line": s.get("line"),
            "total_attempts": len(s.get("attempt_history") or []),
            "real_attempts": len(reals),
            "under_floor": max(0, ATTEMPT_FLOOR - len(reals)),
            "last_real_session": last_real,
            "sessions_since_real": stale,
            "blocks": len(s.get("blocks") or []),
        })

    def key(r):
        # None (never really attempted) sorts as most stale via a big sentinel
        stale = r["sessions_since_real"]
        stale_rank = (10**9) if stale is None else stale
        return (-stale_rank, r["real_attempts"], -r["blocks"])

    rows.sort(key=key)
    return rows


def most_neglected(db: dict, cur_session: int | None = None) -> dict | None:
    rows = neglect_report(db, cur_session)
    return rows[0] if rows else None


def advanced_a_red_target(db: dict, session: int) -> bool:
    """True iff at least one attackable target received a GENUINE proof
    attempt logged in `session`. This is the R1 make-end gate predicate.

    s713 fix: the pool must INCLUDE targets whose status flipped to `done`
    — the old `attackable_open` pool excluded them, so a session that
    PROVED its attackable target (the best possible outcome) was ejected
    from the pool before the gate counted and flunked "never give up"
    (state-vs-transition bug; first tripped by the s713 H2 close, the
    first clean prove-one-target-only session since the gate landed).
    The sibling rule in effort-session-audit.py already embodies the
    principle ("a target is also 'logged' if its status was flipped to
    'done' this session"). Only THIS-session attempts count, so old done
    targets cannot satisfy the gate retroactively."""
    for s in db.get("sorrys", []):
        if s.get("status") in ("permanent", "vacuous", "orphaned"):
            continue
        if _cls.classify(s) != "attackable":
            continue
        for a in (s.get("attempt_history") or []):
            if (isinstance(a, dict) and a.get("session") == session
                    and is_real_proof_attempt(a.get("strategy"), a.get("result"))):
                return True
    return False


def _fmt_stale(r) -> str:
    s = r["sessions_since_real"]
    if s is None:
        return "NEVER really attempted"
    return f"{s} session(s) since a real attempt"


def main() -> int:
    p = argparse.ArgumentParser(description="Rot detector for attackable RED targets")
    p.add_argument("--json", action="store_true")
    p.add_argument("--briefing", action="store_true")
    p.add_argument("--advanced", type=int, metavar="N",
                   help="exit 0 iff a RED target got a real attempt in session N")
    args = p.parse_args()

    db = load_db()
    cur = _ps.current_session(db)

    if args.advanced is not None:
        ok = advanced_a_red_target(db, args.advanced)
        print("yes" if ok else "no")
        return 0 if ok else 1

    rows = neglect_report(db, cur)

    if args.json:
        json.dump({"current_session": cur, "targets": rows}, sys.stdout, indent=2)
        print()
        return 0

    if args.briefing:
        if not rows:
            print("Effort rot: no attackable targets — clean.")
            return 0
        top = rows[0]
        print(f"**Most neglected target** (keep trying — never give up): `{top['name']}`")
        print(f"  {top['file']}:{top['line']} — {_fmt_stale(top)}, "
              f"{top['real_attempts']} real attempt(s) (floor {ATTEMPT_FLOOR}), "
              f"unblocks {top['blocks']}.")
        frozen = [r for r in rows if (r["sessions_since_real"] is None or r["sessions_since_real"] >= 3)]
        if frozen:
            print(f"  {len(frozen)}/{len(rows)} attackable targets are frozen "
                  f"(≥3 sessions or never since a real attempt).")
        return 0

    # human report
    print(f"Effort rot detector — current session ~{cur}, floor {ATTEMPT_FLOOR} real attempts")
    print(f"  {len(rows)} attackable open target(s), most neglected first:\n")
    for i, r in enumerate(rows, 1):
        print(f"  {i:2d}. {r['name']}")
        print(f"      {r['file']}:{r['line']}")
        print(f"      real attempts: {r['real_attempts']} (total logged {r['total_attempts']}) | "
              f"{_fmt_stale(r)} | unblocks {r['blocks']}")
    if rows:
        print(f"\n  → Next pickup (never give up): {rows[0]['name']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
