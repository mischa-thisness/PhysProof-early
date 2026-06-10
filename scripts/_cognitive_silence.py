#!/usr/bin/env python3
"""_cognitive_silence.py — minutes since the last GENUINE cognitive emit.

Shared by the live-nudge hooks (.claude/hooks/cognitive-nudge.sh and
mid-session-checkpoint.sh). The audit (META/emission-audit-2026-06-04.md)
found the feed goes dark for up to 15.9 h while the machine visibly works,
because emission is voluntary and nothing nudges it mid-session. This
helper is the silence signal those nudges fire on.

"Genuine cognitive" = a manual reasoning/progress event that is NOT
telemetry, lifecycle scaffolding, decoration (`figure`), retro backfill
(`retro:` target), or watchdog/auto noise (`[auto]`, session_gap_detector,
loop_iter, ...). Keep this set in sync with emission-compliance.py.

Output (stdout, one line): "<silence_minutes> <last_cog_type>"
  - silence_minutes: int minutes since the last genuine cognitive event
      in the current session; 999 if the session has none yet.
  - exit 3 (and prints "-1 none") if there is no active session at all.

Usage:
  python3 scripts/_cognitive_silence.py            # prints "<min> <type>"
  python3 scripts/_cognitive_silence.py --minutes   # prints just the int
"""

import re
import sys
from datetime import datetime
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
ACTIVITY_LOG = PROJECT_ROOT / "JOURNAL" / "activity.log"

# Manual cognitive types (mirror emission-compliance.MANUAL_ACTIVITY_PRIMARY
# plus the deprecated-but-genuine ones). Telemetry / lifecycle / figure are
# intentionally excluded.
COGNITIVE_TYPES = {
    'strategy', 'discovery', 'pivot', 'stuck', 'counterexample',
    'calibration', 'connection', 'insight', 'pattern', 'explain',
    'milestone', 'proved', 'surprise', 'deadend',
    'wrong', 'question', 'hypothesis', 'eureka',
}

WATCHDOG_TARGETS = {'session_gap_detector', 'journal_quality'}
WATCHDOG_PREFIXES = ('loop_iter', 'autopilot', 'pulse', 'retro:', 'axle:')
WATCHDOG_MARKERS = ('[auto]', 'specific strategy events to follow', 'briefing ingested')

LINE_RE = re.compile(r'^\[(\d{2}):(\d{2}):(\d{2})\]\s+(\S+)\s*\|\s*([^|]*)\s*\|\s*(.*)$')


def _to_min(h, m, s):
    return h * 60 + m + s / 60.0


def is_genuine_cognitive(etype, target, message):
    if etype not in COGNITIVE_TYPES:
        return False
    t = (target or '').lower()
    msg = (message or '').lower()
    if t in WATCHDOG_TARGETS:
        return False
    if any(t.startswith(p) for p in WATCHDOG_PREFIXES):
        return False
    if any(marker in msg for marker in WATCHDOG_MARKERS):
        return False
    return True


def analyze():
    """Return (silence_minutes, last_cog_type, has_session)."""
    if not ACTIVITY_LOG.is_file():
        return (-1, 'none', False)

    lines = ACTIVITY_LOG.read_text(errors='replace').splitlines()

    # Scope to the current session (from the last session_start).
    start = 0
    for i, line in enumerate(lines):
        if 'session_start' in line:
            start = i
    session = lines[start:]
    if not session:
        return (-1, 'none', False)

    last_ts = None          # newest timestamp seen (proxy for "now")
    last_cog_ts = None
    last_cog_type = 'none'
    for line in session:
        m = LINE_RE.match(line.rstrip())
        if not m:
            continue
        h, mm, s = int(m.group(1)), int(m.group(2)), int(m.group(3))
        etype, target, message = m.group(4), m.group(5).strip(), m.group(6).strip()
        ts = _to_min(h, mm, s)
        last_ts = ts
        if is_genuine_cognitive(etype, target, message):
            last_cog_ts = ts
            last_cog_type = etype

    if last_ts is None:
        return (-1, 'none', False)
    if last_cog_ts is None:
        return (999, 'none', True)

    silence = last_ts - last_cog_ts
    if silence < 0:          # crossed midnight
        silence += 24 * 60
    return (int(round(silence)), last_cog_type, True)


def main():
    silence, last_type, has_session = analyze()
    if not has_session:
        print("-1 none")
        sys.exit(3)
    if '--minutes' in sys.argv:
        print(silence)
    else:
        print(f"{silence} {last_type}")
    sys.exit(0)


if __name__ == '__main__':
    main()
