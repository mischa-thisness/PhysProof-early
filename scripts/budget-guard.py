#!/usr/bin/env python3
"""budget-guard.py — 5h + 7d Anthropic rate-limit budget reader for OTS autopilot.

Reads the most recent `limits` event from `JOURNAL/activity.log`. The
emit-sysmetrics.py daemon writes these events with the format:

    [HH:MM:SS] limits |  | 5h:U/T/R,7d:U/T/R

where U=used_pct (0-100), T=100, R=seconds-until-reset.

Outputs a decision recommendation per OTS plan thresholds:
  - ok        : >20% 5h AND >30% 7d remaining
  - warn      : 5-20% 5h remaining (slow parallel dispatch 6→3)
  - cost-aware: 10-30% 7d remaining (defer Opus dispatches, prefer Haiku)
  - proof-only: 2-10% 7d remaining (Stream A only, no infra/external)
  - window_wait: <5% 5h remaining (pause until reset)
  - critical  : <2% 7d remaining (pause until 7d reset)

Usage:
  budget-guard.py                  # human-readable terminal output
  budget-guard.py --json           # machine-readable JSON for autopilot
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

# Plan thresholds (from .operation-tranquil-stallman.json budgets)
THRESH_5H_WARN = 20      # % remaining below which → warn-mode
THRESH_5H_PAUSE = 5      # % remaining below which → WINDOW_WAIT
THRESH_7D_COST_AWARE = 30  # % remaining below which → cost-aware mode
THRESH_7D_PROOF_ONLY = 10  # % remaining below which → proof-only mode
THRESH_7D_CRITICAL = 2   # % remaining below which → full pause


_LIMITS_RE = re.compile(
    r"5h:(\d+)/(\d+)/(\d+),7d:(\d+)/(\d+)/(\d+)"
)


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
                              f"math work only, no infra/external/Opus dispatches",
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
    return (
        f"budget · 5h: {L['5h_remaining_pct']}% remaining "
        f"(reset in {L['5h_reset_seconds']//60}m{L['5h_reset_seconds']%60}s) · "
        f"7d: {L['7d_remaining_pct']}% remaining "
        f"(reset in {L['7d_reset_seconds']//3600}h) · "
        f"state: {report['state']} · "
        f"{report['recommendation']}"
    )


def main(argv: list[str]) -> int:
    limits = find_latest_limits()
    classification = classify_state(limits)
    report = {"limits": limits, **classification, "timestamp": int(time.time())}

    if "--state-only" in argv:
        print(report["state"])
        return 0

    if "--check-pause" in argv:
        # exit 0 if work allowed; 1 if pause needed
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
