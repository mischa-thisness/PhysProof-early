#!/usr/bin/env python3
"""
effort-session-audit.py — Detect targets touched this session but not logged in .sorry-db

Enforces the Effort Protocol: every target Claude worked on during a session
must have at least one corresponding attempt_history entry logged to .sorry-db.
This detects silent-sorry-fallback and "I moved on without writing it down."

Rules:
  1. A target is "touched" this session if activity.log shows any of:
     attempt, code, proved, stuck, pivot, difficulty_revision, error
     events with that target as the subject, timestamped >= SESSION_START.
  2. A target is "logged" if .sorry-db attempt_history has any entry with
     session == SESSION_NUM.
  3. A target is also "logged" if its status was flipped to 'done' this session.
  4. "Touched but unlogged" targets block `make end` unless EFFORT_AUDIT_SKIP=1.
  5. RED-rot gate (never-give-up, audit 2026-06-18): if the session touched ANY
     proof target but advanced ZERO attackable RED targets with a GENUINE proof
     attempt (a `verification:`/POSTMORTEM bail does not count), block `make end`
     unless EFFORT_AUDIT_SKIP=1. Pure non-proof sessions are exempt.

Usage:
  python3 scripts/effort-session-audit.py                 # audit current session
  python3 scripts/effort-session-audit.py --session 248   # audit a specific session
  python3 scripts/effort-session-audit.py --summary       # one-liner for briefing
  python3 scripts/effort-session-audit.py --json          # machine-readable

Exit codes:
  0 = no violations (or EFFORT_AUDIT_SKIP=1 is set)
  1 = one or more touched-but-unlogged targets
  2 = unable to determine session state (no activity.log, no .sorry-db, etc.)
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime
from pathlib import Path

# Import the rot-detector helpers (effort-rot.py has a hyphen -> import by path).
# These power the RED-rot gate (audit 2026-06-18, R1): a session that touched
# proof work but advanced ZERO attackable RED targets with a GENUINE attempt
# (only `verification:`/POSTMORTEM bails) is the never-give-up violation.
try:
    import importlib.util as _ilu
    _rot_path = Path(__file__).resolve().parent / "effort-rot.py"
    _spec = _ilu.spec_from_file_location("_effort_rot", str(_rot_path))
    _rot = _ilu.module_from_spec(_spec)
    _spec.loader.exec_module(_rot)
except Exception:
    _rot = None

# Activity-log event types that indicate Claude actually worked on a target.
# (Not every emission counts — `insight` and `note` can be session-level.)
TOUCH_EVENTS = {
    "attempt", "code", "proved", "stuck", "pivot",
    "difficulty_revision", "error", "strategy",
}

# Events that tell us the session started (in activity.log).
# First session_start with matching SESSION_NUM marks the boundary.
SESSION_BOUNDARY_EVENTS = {"session_start", "pipeline_step"}

# Regex: [HH:MM:SS] EVENT_TYPE | TARGET | MESSAGE
LOG_LINE = re.compile(r"^\[(\d\d:\d\d:\d\d)\]\s+(\w+)\s*\|\s*([^|]*?)\s*\|\s*(.*)$")


def current_session_num(sorry_db_path: str = ".sorry-db") -> int | None:
    """Guess the current session number from the latest journal.

    Sorts numerically: lexicographic sort would pick session-999 over
    session-1000 once 4-digit sessions exist.
    """
    def _key(p: Path) -> tuple[int, str]:
        m = re.match(r"session-0*(\d+)\.md$", p.name)
        return (int(m.group(1)) if m else -1, p.name)

    journals = sorted(Path("JOURNAL").glob("session-*.md"), key=_key)
    for j in reversed(journals):
        m = re.match(r"session-0*(\d+)\.md$", j.name)
        if m:
            return int(m.group(1))
    return None


def load_activity_log(path: str = "JOURNAL/activity.log") -> list[dict]:
    """Parse activity.log into structured events (most-recent last)."""
    if not os.path.exists(path):
        return []
    events = []
    with open(path) as f:
        for line in f:
            m = LOG_LINE.match(line.rstrip())
            if not m:
                continue
            time, event, target, msg = m.groups()
            events.append({
                "time": time,
                "event": event,
                "target": target.strip(),
                "msg": msg.strip(),
            })
    return events


def find_session_boundary(events: list[dict], session_num: int) -> tuple[int, str]:
    """Return (index, how) for the first event that belongs to the session.

    `how` is one of:
      'matched'                  — explicit boundary for this session number
      'fallback-session-start'   — no match; scoped from the LAST
                                   session_start of ANY session number
      'fallback-last-1000'       — no session_start at all; fixed-count guess

    The fallbacks are reported (result['boundary'] + a print_report warning)
    so a guessed boundary can't silently mis-scope the make-end effort gate:
    with telemetry flooding at ~60s cadence, a fixed 1000 events can span
    far more or far less than the actual session.
    """
    sid = f"{session_num:03d}"
    # Match the session number as a whole token, never as a substring
    # (s905): the merged Mac line's log carries its own "session 905m" start
    # a day earlier, and "905" in "905m" scoped this seat's s905 window back
    # into s904. Digits on either side, or a letter suffix, is a different key.
    num = re.compile(rf"(?<![0-9]){re.escape(sid)}(?![0-9A-Za-z])")
    sess = re.compile(rf"session {re.escape(sid)}(?![0-9A-Za-z])")
    # Look for session_start event with matching session id in target or message
    for i, ev in enumerate(events):
        if ev["event"] == "session_start" and (
            num.search(ev["target"]) or num.search(ev["msg"])
            or str(session_num) == ev["target"]
        ):
            return i, "matched"
        if ev["event"] == "pipeline_step" and sess.search(ev["msg"].lower()):
            return i, "matched"
    # Prefer the most recent session boundary of any session number over a
    # fixed count — emit-format drift on the number shouldn't pull in
    # touches from previous sessions.
    for i in range(len(events) - 1, -1, -1):
        if events[i]["event"] == "session_start":
            return i, "fallback-session-start"
    # Last resort: last ~1000 events (roughly one session's worth)
    return max(0, len(events) - 1000), "fallback-last-1000"


def extract_touched_targets(
    events: list[dict], from_index: int
) -> dict[str, list[dict]]:
    """Collect target → event list for all touch-events after from_index."""
    touched: dict[str, list[dict]] = {}
    for ev in events[from_index:]:
        if ev["event"] not in TOUCH_EVENTS:
            continue
        target = ev["target"]
        if not target or target.startswith("session"):
            continue
        # Filter out obviously-non-target values (system_event, pipeline, etc.)
        if target in ("build", "honesty", "auto", "compaction"):
            continue
        touched.setdefault(target, []).append(ev)
    return touched


def load_sorry_db(path: str = ".sorry-db") -> dict | None:
    if not os.path.exists(path):
        return None
    with open(path) as f:
        return json.load(f)


def sorry_name_matches(target: str, sorry_name: str) -> bool:
    """Match activity.log target string against .sorry-db sorry name.
    Activity.log often uses the bare identifier; sorry-db has 'theorem foo' form."""
    if target == sorry_name:
        return True
    # Strip common Lean declaration kinds
    for prefix in ("theorem ", "def ", "instance ", "lemma ", "abbrev ", "structure "):
        if sorry_name.startswith(prefix):
            if target == sorry_name[len(prefix):]:
                return True
    # Substring match as last resort
    if len(target) > 5 and target in sorry_name:
        return True
    return False


def check_logged(sorry: dict, session_num: int) -> bool:
    """Return True if this sorry has a session-N entry in its history."""
    history = sorry.get("attempt_history", []) or []
    for a in history:
        if a.get("session") == session_num:
            return True
    # Also count if status was set to done with a session reference.
    if sorry.get("status") == "done":
        last_proven = sorry.get("last_proven") or sorry.get("last_attempt", "")
        if str(session_num) in str(last_proven):
            return True
    return False


def audit(session_num: int, activity_path: str = "JOURNAL/activity.log",
          db_path: str = ".sorry-db") -> dict:
    """Run the session-level effort audit. Returns a structured result."""
    events = load_activity_log(activity_path)
    db = load_sorry_db(db_path)

    result: dict = {
        "session": session_num,
        "activity_log_exists": bool(events),
        "sorry_db_exists": db is not None,
        "touched_targets": [],
        "unlogged_targets": [],
        "logged_targets": [],
        "touched_but_not_in_db": [],
        "boundary": None,
        "error": None,
    }

    if not events:
        result["error"] = "no activity.log found"
        return result
    if db is None:
        result["error"] = "no .sorry-db found"
        return result

    start_idx, boundary = find_session_boundary(events, session_num)
    result["boundary"] = boundary
    touched = extract_touched_targets(events, start_idx)
    sorrys = db.get("sorrys", [])

    for target, target_events in touched.items():
        # Try to match the activity-log target to a sorry-db entry
        matches = [s for s in sorrys if sorry_name_matches(target, s["name"])]
        if not matches:
            # Target name doesn't match any sorry — may be an untracked module/file name
            result["touched_but_not_in_db"].append({
                "target": target,
                "event_count": len(target_events),
                "events": [e["event"] for e in target_events[:5]],
            })
            continue

        # If multiple match, pick the best (exact match > prefix-stripped > substring)
        match = matches[0]
        for m in matches:
            if m["name"] == target:
                match = m
                break

        logged = check_logged(match, session_num)
        entry = {
            "target": target,
            "sorry_name": match["name"],
            "file": match.get("file"),
            "line": match.get("line"),
            "status": match.get("status"),
            "event_count": len(target_events),
            "event_types": sorted({e["event"] for e in target_events}),
            "logged": logged,
        }
        result["touched_targets"].append(entry)
        (result["logged_targets"] if logged else result["unlogged_targets"]).append(entry)

    # ── RED-rot gate (audit 2026-06-18, R1) ──────────────────────────────────
    # Never give up: if the session engaged with proof targets at all but did
    # NOT advance a single attackable RED target with a genuine proof attempt
    # this session, that is the bail pattern the whole rebuild targets. A pure
    # non-proof session (touched no sorry-db target) is exempt — regime work is
    # legitimate. EFFORT_AUDIT_SKIP=1 (shell) overrides in genuine emergencies.
    red_rot = {
        "red_open": 0, "advanced_red_this_session": True,
        "touched_proof": bool(result["touched_targets"]),
        "violation": False, "most_neglected": None,
    }
    if _rot is not None:
        try:
            red_open = _rot.attackable_open(db)
            advanced = _rot.advanced_a_red_target(db, session_num)
            red_rot["red_open"] = len(red_open)
            red_rot["advanced_red_this_session"] = advanced
            red_rot["violation"] = bool(red_open) and bool(result["touched_targets"]) and not advanced
            if red_rot["violation"]:
                mn = _rot.most_neglected(db)
                red_rot["most_neglected"] = mn.get("name") if mn else None
                red_rot["most_neglected_loc"] = (
                    f"{mn.get('file')}:{mn.get('line')}" if mn else None)
        except Exception as e:
            red_rot["error"] = str(e)
    result["red_rot"] = red_rot

    return result


def print_report(result: dict) -> None:
    sid = result["session"]
    touched = result["touched_targets"]
    unlogged = result["unlogged_targets"]
    logged = result["logged_targets"]
    untracked = result["touched_but_not_in_db"]

    if result.get("error"):
        print(f"Effort audit (session {sid}): {result['error']} — skipping")
        return

    print(f"Effort audit — session {sid}")
    boundary = result.get("boundary")
    if boundary and boundary != "matched":
        print(f"  WARNING: no session-{sid} boundary event found in "
              f"activity.log — session scope GUESSED ({boundary}); "
              f"touched/unlogged lists may be mis-scoped")
    print(f"  Targets touched in .sorry-db: {len(touched)}")
    print(f"    logged: {len(logged)}")
    print(f"    NOT logged: {len(unlogged)}")
    if untracked:
        print(f"  Activity events with non-sorry-db targets: {len(untracked)} "
              f"(likely modules / files — not audited)")

    if unlogged:
        print()
        print(f"  [FAIL] {len(unlogged)} target(s) touched but have NO session-{sid} attempt logged:")
        for t in unlogged:
            events = ", ".join(t["event_types"])
            print(f"    - {t['sorry_name']}")
            print(f"        file: {t['file']}:{t.get('line','?')}")
            print(f"        {t['event_count']} activity event(s): {events}")
            print(f"        log an attempt:")
            bare = t['sorry_name']
            for p in ("theorem ", "def ", "instance ", "lemma ", "abbrev ", "structure "):
                if bare.startswith(p):
                    bare = bare[len(p):]
                    break
            print(f"          python3 scripts/attempt-log.py {bare} --session {sid} \\")
            print(f"              --strategy '<prefix>:<what>' --result <fail|partial|success> --reason '<why>'")
        print()
        print("  See docs/EFFORT-PROTOCOL.md for strategy prefixes + post-mortem format.")
        print("  Override with EFFORT_AUDIT_SKIP=1 (logs a dashboard event; use sparingly).")

    rr = result.get("red_rot", {})
    if rr.get("error"):
        print(f"  [FAIL] RED effort audit unavailable: {rr['error']}")
    if rr.get("violation"):
        print()
        print(f"  [FAIL] never-give-up gate: this session touched proof work but advanced")
        print(f"         ZERO of {rr['red_open']} attackable RED target(s) with a GENUINE attempt")
        print(f"         (a `verification:`/POSTMORTEM reclassification does NOT count).")
        if rr.get("most_neglected"):
            print(f"    Most neglected (attack this): {rr['most_neglected']}")
            if rr.get("most_neglected_loc"):
                print(f"      {rr['most_neglected_loc']}")
        print(f"    Make a real attempt (brute sweep / AXLE / decomposition / direct), then log it:")
        print(f"      python3 scripts/attempt-log.py <target> --session {sid} \\")
        print(f"          --strategy 'direct:<approach>' --result <fail|partial|success> --reason '<what happened>'")
        print(f"    Or run the brute-force sweep: python3 scripts/brute-prove.py <target>")
        print(f"    Override (use sparingly): EFFORT_AUDIT_SKIP=1 make end MSG=\"...\"")


def print_summary(result: dict) -> None:
    if result.get("error"):
        print(f"Effort audit: skipped ({result['error']})")
        return
    unlogged = len(result["unlogged_targets"])
    touched = len(result["touched_targets"])
    rr = result.get("red_rot", {})
    notes = []
    if rr.get("error"):
        notes.append(f"RED effort audit unavailable: {rr['error']}")
    if unlogged:
        notes.append(f"{unlogged}/{touched} touched targets have no logged attempt")
    if rr.get("violation"):
        notes.append(f"never-give-up gate: 0/{rr['red_open']} RED targets advanced with a real attempt")
    if notes:
        print("Effort audit: **" + "; ".join(notes) + "**")
    else:
        print(f"Effort audit: clean ({touched} touched, all logged)")


def main() -> int:
    p = argparse.ArgumentParser(description="Session-level effort audit")
    p.add_argument("--session", type=int, default=None, help="Session number (default: current)")
    p.add_argument("--activity", default="JOURNAL/activity.log")
    p.add_argument("--db", default=".sorry-db")
    p.add_argument("--summary", action="store_true", help="One-liner output")
    p.add_argument("--json", action="store_true", help="Machine-readable output")
    p.add_argument("--strict", action="store_true",
                   help="Exit 1 if any unlogged target found (default: warn only, shell gate decides)")
    args = p.parse_args()

    session_num = args.session or current_session_num(args.db)
    if session_num is None:
        print("Error: cannot determine current session (no journals found)", file=sys.stderr)
        return 2

    result = audit(session_num, args.activity, args.db)

    if args.json:
        print(json.dumps(result, indent=2, default=str))
    elif args.summary:
        print_summary(result)
    else:
        print_report(result)

    if args.strict and (result["unlogged_targets"]
                        or result.get("red_rot", {}).get("error")
                        or result.get("red_rot", {}).get("violation")):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
