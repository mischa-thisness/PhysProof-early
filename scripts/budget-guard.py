#!/usr/bin/env python3
"""budget-guard.py — 5h + 7d Anthropic rate-limit budget reader.

Reads the most recent `limits` event from `JOURNAL/activity.log`. The
emit-sysmetrics.py daemon writes these events with the format:

    [HH:MM:SS] limits |  | 5h:U/T/R,7d:U/T/R

where U=used_pct (0-100), T=100, R=seconds-until-reset.

Outputs a decision recommendation per the budget thresholds below:
  - ok        : >20% 5h AND >30% 7d remaining
  - warn      : 5-20% 5h remaining (slow parallel dispatch 6→3)
  - cost-aware: 10-30% 7d remaining (defer top-tier (Fable 5) dispatches, prefer Haiku)
  - proof-only: 2-10% 7d remaining (Stream A only, no infra/external)
  - window_wait: <5% 5h remaining (pause until reset)
  - critical  : <2% 7d remaining (pause until 7d reset)

Usage:
  budget-guard.py                  # human-readable terminal output
  budget-guard.py --json           # machine-readable JSON output
  budget-guard.py --state-only     # just the state string (ok/warn/...)
  budget-guard.py --check-pause    # exit 0 if work allowed, 1 if pause needed
"""
from __future__ import annotations
import json
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, Optional

ROOT = Path(__file__).resolve().parents[1]
ACTIVITY_LOG = ROOT / "JOURNAL" / "activity.log"
# Touched by `emit.sh --stats` right after it writes the limits line —
# its mtime cross-checks the wall-clock age heuristic for old-format
# (no ts: field) limits lines.
EMIT_STATS_STAMP = ROOT / ".emit-stats-done"

# Budget thresholds (hardcoded defaults).
THRESH_5H_WARN = 20      # % remaining below which → warn-mode
THRESH_5H_PAUSE = 5      # % remaining below which → WINDOW_WAIT
THRESH_7D_COST_AWARE = 30  # % remaining below which → cost-aware mode
THRESH_7D_PROOF_ONLY = 10  # % remaining below which → proof-only mode
THRESH_7D_CRITICAL = 2   # % remaining below which → full pause


_LIMITS_RE = re.compile(
    r"5h:(\d+)/(\d+)/(\d+),7d:(\d+)/(\d+)/(\d+)"
)
_TS_RE = re.compile(r"^\[(\d{2}):(\d{2}):(\d{2})\]")
# Epoch-seconds field emit.sh appends to limits lines (s615):
#   ... 5h:U/T/R,7d:U/T/R,ts:EPOCH
_TS_EPOCH_RE = re.compile(r",ts:(\d+)\b")

# A limits line older than this is treated as STALE: the emit-sysmetrics
# daemon refreshes every ~60s, so anything beyond a few minutes means the
# daemon has likely died and the budget numbers can no longer be trusted.
STALE_AFTER_SECONDS = 600  # 10 minutes


def _line_age_seconds(line: str) -> Optional[int]:
    """Age in seconds of an activity.log limits line.

    Preferred: the `ts:EPOCH` field emit.sh appends to limits lines
    (s615) — exact and date-aware.

    Fallback for old-format lines: the [HH:MM:SS] prefix. It carries no
    date, so we assume the line is from today and handle midnight wrap
    (a stamp more than a minute in the future is read as yesterday's).
    That heuristic ALIASES at 24h multiples — a day-old line written
    shortly before the current wall time reads as fresh — so it is
    cross-checked against the .emit-stats-done mtime, which the same
    `emit.sh --stats` run touches seconds after writing the limits line.
    """
    m = _TS_EPOCH_RE.search(line)
    if m:
        try:
            return int(max(0, time.time() - int(m.group(1))))
        except Exception:
            pass
    m = _TS_RE.match(line.strip())
    if not m:
        return None
    try:
        hh, mm, ss = (int(x) for x in m.groups())
        now = datetime.now().astimezone()
        stamp = now.replace(hour=hh, minute=mm, second=ss, microsecond=0)
        age = (now - stamp).total_seconds()
        if age < -60:  # stamp is in the "future" → it was yesterday
            age += 86400
        age = int(max(0, age))
    except Exception:
        return None
    # Aliasing cross-check: a limits line cannot be meaningfully fresher
    # than the last stats emit. If the stamp is much older than the
    # wall-clock heuristic claims, the line predates today — trust the
    # stamp's age. (120s slack covers the stats-run write→touch gap.)
    try:
        stamp_age = int(time.time() - EMIT_STATS_STAMP.stat().st_mtime)
        if stamp_age > age + 120:
            age = stamp_age
    except OSError:
        pass
    return age


def find_latest_limits() -> Optional[Dict[str, Any]]:
    """Tail activity.log for the most recent `limits` event."""
    if not ACTIVITY_LOG.exists():
        return None
    try:
        # Reverse-scan; activity.log can be large
        with ACTIVITY_LOG.open("rb") as f:
            f.seek(0, 2)
            size = f.tell()
            chunk = 65536
            buf = b""
            while size > 0:
                read = min(chunk, size)
                size -= read
                f.seek(size)
                buf = f.read(read) + buf
                lines = buf.split(b"\n")
                for line in reversed(lines):
                    s = line.decode("utf-8", errors="replace").strip()
                    if "] limits |" not in s:
                        continue
                    m = _LIMITS_RE.search(s)
                    if not m:
                        continue
                    h5_used, h5_total, h5_reset = (int(x) for x in m.groups()[:3])
                    d7_used, d7_total, d7_reset = (int(x) for x in m.groups()[3:])
                    return {
                        "raw_line": s,
                        "age_seconds": _line_age_seconds(s),
                        "5h_used_pct": h5_used,
                        "5h_total": h5_total,
                        "5h_reset_seconds": h5_reset,
                        "5h_remaining_pct": max(0, h5_total - h5_used),
                        "7d_used_pct": d7_used,
                        "7d_total": d7_total,
                        "7d_reset_seconds": d7_reset,
                        "7d_remaining_pct": max(0, d7_total - d7_used),
                    }
        return None
    except Exception:
        return None


def classify_state(limits: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    if limits is None:
        return {
            "state": "unknown",
            "cost_aware_mode": False,
            "recommendation": "no recent limits event; treat as ok but emit warning",
        }
    h5_rem = limits["5h_remaining_pct"]
    d7_rem = limits["7d_remaining_pct"]

    # 5h checks (more immediate)
    if h5_rem < THRESH_5H_PAUSE:
        return {
            "state": "window_wait",
            "cost_aware_mode": True,
            "recommendation": f"5h budget at {h5_rem}% remaining; pause until reset "
                              f"({limits['5h_reset_seconds']}s)",
            "reset_in_seconds": limits["5h_reset_seconds"],
        }

    # 7d checks (longer-horizon)
    if d7_rem < THRESH_7D_CRITICAL:
        return {
            "state": "critical",
            "cost_aware_mode": True,
            "recommendation": f"7d budget at {d7_rem}% remaining; full pause until "
                              f"7d reset ({limits['7d_reset_seconds']}s)",
            "reset_in_seconds": limits["7d_reset_seconds"],
        }
    if d7_rem < THRESH_7D_PROOF_ONLY:
        return {
            "state": "proof_only",
            "cost_aware_mode": True,
            "recommendation": f"7d budget at {d7_rem}% remaining; restrict to Stream A "
                              f"math work only, no infra/external/top-tier dispatches",
        }
    if d7_rem < THRESH_7D_COST_AWARE:
        return {
            "state": "cost_aware",
            "cost_aware_mode": True,
            "recommendation": f"7d budget at {d7_rem}% remaining; defer Opus dispatches, "
                              f"prefer Haiku, cap parallel agents",
        }

    if h5_rem < THRESH_5H_WARN:
        return {
            "state": "warn",
            "cost_aware_mode": False,
            "recommendation": f"5h budget at {h5_rem}% remaining; slow parallel dispatch",
        }

    return {
        "state": "ok",
        "cost_aware_mode": False,
        "recommendation": "full speed",
    }


def render_terminal(report: Dict[str, Any]) -> str:
    if report.get("limits") is None:
        return f"budget: UNKNOWN (no recent `limits` event in activity.log)"
    L = report["limits"]
    stale_tag = ""
    if report.get("stale"):
        stale_tag = f"⚠ STALE ({report.get('data_age_seconds')}s old) · "
    return (
        f"{stale_tag}budget · 5h: {L['5h_remaining_pct']}% remaining "
        f"(reset in {L['5h_reset_seconds']//60}m{L['5h_reset_seconds']%60}s) · "
        f"7d: {L['7d_remaining_pct']}% remaining "
        f"(reset in {L['7d_reset_seconds']//3600}h) · "
        f"state: {report['state']} · "
        f"{report['recommendation']}"
    )


def main(argv: list[str]) -> int:
    limits = find_latest_limits()
    classification = classify_state(limits)
    age = limits.get("age_seconds") if limits else None
    stale = age is not None and age > STALE_AFTER_SECONDS
    report = {
        "limits": limits,
        **classification,
        "data_age_seconds": age,
        "stale": stale,
        "timestamp": int(time.time()),
    }
    if stale:
        report["recommendation"] = (
            f"STALE budget data ({age}s old > {STALE_AFTER_SECONDS}s) — "
            f"emit-sysmetrics daemon may be dead; refresh with "
            f"`scripts/emit.sh --stats` or restart the daemon. " + report["recommendation"]
        )

    if "--state-only" in argv:
        print(report["state"])
        return 0

    if "--check-pause" in argv:
        # exit 0 if work allowed; 1 if pause needed. Staleness is a warning,
        # not a pause trigger (stale ≠ exhausted) — surface it on stderr.
        if report["state"] == "unknown":
            # No limits data at all (daemon never started / fresh or unreadable
            # log). The gate is running BLIND — classify_state's documented
            # "treat as ok but emit warning" contract requires this to be
            # visible in the loop log, not silent.
            print(
                "WARN: budget gate is BLIND — no `limits` event found in "
                "activity.log (emit-sysmetrics daemon dead or never started?); "
                "allowing work, but refresh with `scripts/emit.sh --stats` or "
                "restart the daemon.",
                file=sys.stderr,
            )
        if stale:
            print(f"WARN: {report['recommendation']}", file=sys.stderr)
        if report["state"] in ("window_wait", "critical"):
            print(f"PAUSE: {report['recommendation']}", file=sys.stderr)
            return 1
        return 0

    if "--json" in argv:
        print(json.dumps(report, indent=2))
        return 0

    print(render_terminal(report))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
