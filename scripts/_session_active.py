#!/usr/bin/env python3
"""_session_active.py — Session-active detection helper (session 310).

The activity log is a **union of two streams**: a cognitive stream bracketed
by `session_start`/`session_end` events, and a continuous telemetry stream
(context, limits, vitals, sysmetrics, inverter) pumped by daemons at ~65 s
cadence regardless of whether a session is "active."

Prior to session 310, every event landed in `JOURNAL/activity.log` and was
counted as if it belonged to whatever session bracket was most recently
opened, producing phantom compliance numbers when daemons kept running
between sessions. Session 310's emission-analytics.py fix filters telemetry
out of the cognitive-ratio denominator (the real SNR signal). This helper
makes the same distinction available to daemons and to emit.sh so callers
can make session-aware decisions.

The marker chain used to detect an active session (most authoritative first):

  1. `.session-active`  — explicit marker written by start-session.sh and
     removed by end-session.sh. Presence = definitive "session open."
     If no such file exists, fall through to heuristics.
  2. `.briefing-ingested` + mtime within last 24 h — session began within
     budget window.
  3. `.session-number` file exists + nonempty — a session number is set.

Exit codes (CLI mode):
  0 — a session is active (daemon should emit normally)
  1 — no session is active (daemon may choose to skip or mark distinctly)

Library API:
  is_session_active() -> bool
  current_session_number() -> int | None
"""
from __future__ import annotations

import sys
import time
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
SESSION_ACTIVE = PROJECT_ROOT / ".session-active"
# QW-5 (s469): probe new .state/stamps/ location first, fall back to legacy.
# mark-briefing-ingested.sh writes the new path when .state/ exists.
BRIEFING_FLAG_NEW = PROJECT_ROOT / ".state" / "stamps" / "briefing-ingested"
BRIEFING_FLAG_LEGACY = PROJECT_ROOT / ".briefing-ingested"
BRIEFING_FLAG = BRIEFING_FLAG_NEW if BRIEFING_FLAG_NEW.is_file() else BRIEFING_FLAG_LEGACY
SESSION_NUMBER = PROJECT_ROOT / ".session-number"

BRIEFING_MAX_AGE_S = 24 * 3600  # briefings older than a day = stale marker


def is_session_active() -> bool:
    """Return True iff a session window is currently open.

    Precedence:
      1. Explicit `.session-active` marker
      2. Recent `.briefing-ingested` (mtime within BRIEFING_MAX_AGE_S)
    Fallback: False.
    """
    if SESSION_ACTIVE.is_file():
        return True
    if BRIEFING_FLAG.is_file():
        try:
            age = time.time() - BRIEFING_FLAG.stat().st_mtime
            if age < BRIEFING_MAX_AGE_S:
                return True
        except OSError:
            pass
    return False


def current_session_number() -> int | None:
    """Read the current session number, or None if unset/unparseable."""
    if not SESSION_NUMBER.is_file():
        return None
    try:
        raw = SESSION_NUMBER.read_text().strip()
        return int(raw) if raw else None
    except (OSError, ValueError):
        return None


def main() -> int:
    if '--help' in sys.argv or '-h' in sys.argv:
        print(__doc__)
        return 0
    if '--session-number' in sys.argv:
        sid = current_session_number()
        print(sid if sid is not None else '')
        return 0
    if is_session_active():
        if '--verbose' in sys.argv or '-v' in sys.argv:
            sid = current_session_number()
            label = f"session {sid}" if sid else "session"
            print(f"{label} active")
        return 0
    if '--verbose' in sys.argv or '-v' in sys.argv:
        print("no active session")
    return 1


if __name__ == '__main__':
    raise SystemExit(main())
