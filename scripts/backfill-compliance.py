#!/usr/bin/env python3
"""
backfill-compliance.py — Backfill .emission-compliance.json for missing sessions.

emission-compliance.py records the current session on every `make end`, but
if a session crashed or skipped `make end`, the compliance DB is left with a
gap. This tool replays the compute against archived activity-log events for
any session number not yet in the DB.

Usage:
  python3 scripts/backfill-compliance.py                # dry run (print summary)
  python3 scripts/backfill-compliance.py --apply        # write to .emission-compliance.json
  python3 scripts/backfill-compliance.py --sessions 212 216 --apply

Low-event sessions (< MIN_EVENTS) are flagged with an explicit
`backfilled_partial` field so downstream trend analysis can filter them.
"""
from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
COMPLIANCE_DB = PROJECT_ROOT / ".emission-compliance.json"

# Local imports
sys.path.insert(0, str(PROJECT_ROOT / "scripts"))
from activity_log import iter_events  # type: ignore

# Reuse canonical classifications from emission-compliance.py
import importlib.util
_spec = importlib.util.spec_from_file_location(
    "emcompl", str(PROJECT_ROOT / "scripts" / "emission-compliance.py"))
_emcompl = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_emcompl)  # type: ignore[union-attr]
compute_compliance = _emcompl.compute_compliance

MIN_EVENTS_FOR_FULL_BACKFILL = 30


def build_session_event_index() -> dict:
    """Gather events per session from the activity-log corpus.

    Returns a dict mapping session_id → list of event dicts shaped like
    emission-compliance.py expects (time, type, has_svg).
    """
    per_session: dict = {}
    for e in iter_events(include_archive=True):
        sid = e.get("session_id")
        if sid is None or not isinstance(sid, int) or sid < 0 or sid >= 10000:
            continue
        per_session.setdefault(sid, []).append({
            "time": e.get("time", ""),
            "type": e.get("type", ""),
            "has_svg": "<svg" in e.get("message", "").lower(),
        })
    return per_session


def backfill(target_sessions: list[int] | None, apply: bool) -> list[dict]:
    """Compute and optionally write backfill entries."""
    if COMPLIANCE_DB.is_file():
        db = json.loads(COMPLIANCE_DB.read_text())
    else:
        db = {"sessions": [], "updated": None}
    known = {s.get("session") for s in db.get("sessions", []) if s.get("session") is not None}

    per_session = build_session_event_index()
    known_in_log = sorted(per_session.keys())
    if not known_in_log:
        print("  No session data in activity log corpus.", file=sys.stderr)
        return []

    # Determine which sessions to backfill.
    if target_sessions:
        candidates = target_sessions
    else:
        # Find gaps in the compliance DB within the logged range.
        if not db.get("sessions"):
            candidates = known_in_log
        else:
            # 'NNNm' ids (Mac-line sessions re-keyed at the 2026-09-18 merge)
            # are outside the integer activity-log range.
            recorded = sorted(k for k in known if isinstance(k, int))
            lo, hi = min(recorded), max(recorded)
            candidates = [s for s in range(lo, hi + 1) if s not in known and s in per_session]

    entries = []
    for sid in candidates:
        events = per_session.get(sid, [])
        if not events:
            entries.append({
                "session": sid,
                "skipped": True,
                "reason": "no events in archive",
            })
            continue
        compliance = compute_compliance(events)
        partial = len(events) < MIN_EVENTS_FOR_FULL_BACKFILL
        entry = {
            "session": sid,
            "timestamp": datetime.now().isoformat(),
            "score": compliance["activity_score"],
            "grade": compliance["grade"],
            "manual_activity": compliance["manual_activity"],
            "thinking_events": compliance["thinking_events"],
            "svg_count": compliance["svg_count"],
            "signal_to_noise": compliance["signal_to_noise"],
            # Session 310: persist cognitive metrics so analytics can chart them
            "cognitive_ratio": compliance.get("cognitive_ratio", 0),
            "cognitive_events": compliance.get("cognitive_events", 0),
            "retro_events": compliance.get("retro_events", 0),
            "backfilled_partial": partial,
            "backfilled_event_count": len(events),
        }
        entries.append(entry)

    if apply:
        # Insert backfilled entries preserving chronological order by session.
        writable = [e for e in entries if not e.get("skipped")]
        # Fuse: existing DB overrides any pre-existing same-id entry.
        combined = {s.get("session"): s for s in db.get("sessions", [])}
        for e in writable:
            # Tag with origin so we can distinguish live vs replayed.
            e["source"] = "backfill"
            combined[e["session"]] = e
        # Sort by session id, keep last 80 to avoid unbounded growth.
        db["sessions"] = sorted(
            [v for k, v in combined.items() if k is not None],
            key=lambda s: (int(str(s["session"]).rstrip("m")), str(s["session"])),
        )[-80:]
        db["updated"] = datetime.now().isoformat()
        COMPLIANCE_DB.write_text(json.dumps(db, indent=2))

    return entries


def main():
    ap = argparse.ArgumentParser(description="Backfill compliance DB from archive")
    ap.add_argument("--apply", action="store_true", help="Write entries to .emission-compliance.json")
    ap.add_argument("--sessions", type=int, nargs="*", help="Specific session ids to backfill")
    args = ap.parse_args()

    entries = backfill(args.sessions or None, apply=args.apply)
    if not entries:
        print("No gaps to backfill.")
        return 0
    print(f"Backfill report ({len(entries)} candidate sessions):")
    for e in entries:
        if e.get("skipped"):
            print(f"  S{e['session']:>3}: SKIP — {e['reason']}")
        else:
            partial = " (PARTIAL — only {} events)".format(e["backfilled_event_count"]) \
                if e.get("backfilled_partial") else ""
            print(f"  S{e['session']:>3}: score={e['score']:>3}/100 {e['grade']:>9} "
                  f"act={e['manual_activity']:>2}  think={e['thinking_events']:>2}  "
                  f"svg={e['svg_count']:>2}{partial}")
    if args.apply:
        print(f"\n  Applied to {COMPLIANCE_DB.name}.")
    else:
        print(f"\n  Dry run. Use --apply to persist.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
