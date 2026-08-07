#!/usr/bin/env python3
"""context-probe.py — Context-window utilization estimator.

Reads recent `context` events from JOURNAL/activity.log to estimate the
current session's context-buffer utilization. Emit-sysmetrics.py writes
these with the format:

    [HH:MM:SS] context |  | USED/TOTAL

where USED is current token count and TOTAL is the model's context window
(typically 1000000 for Opus 4.7 1M).

Output decision per the utilization thresholds below:
  - normal:     <70% utilization
  - cycle:      70-85% — recommend graceful cycle (warm session-loop resume)
  - hard_cycle: >85% — emergency cycle, skip pending work

Usage:
  context-probe.py                  # terminal one-liner
  context-probe.py --json           # JSON output
  context-probe.py --pct-only       # just the percent
  context-probe.py --check-cycle    # exit 0 if normal, 1 if cycle, 2 if hard

Honest limit: this script reads observable signals — it does not directly
inspect Claude's actual context buffer (the harness owns that). The estimate
is `most_recent_context_event.used / total`, which lags by at most one
daemon poll interval (~65s). For tighter probes, see fallback heuristic.
"""
from __future__ import annotations
import json
import os
import re
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional

ROOT = Path(__file__).resolve().parents[1]
ACTIVITY_LOG = ROOT / "JOURNAL" / "activity.log"
DEFAULT_TOTAL = int(os.environ.get("PHYSPROOF_CONTEXT_TOKENS", "1000000"))  # s711: Opus-era default; set env for Fable 5  # Opus 4.7 1M context

THRESH_CYCLE_PCT = 70
THRESH_HARD_CYCLE_PCT = 85

_CONTEXT_RE = re.compile(r"(\d+)/(\d+)")


def find_recent_context_events(n: int = 5) -> List[Dict[str, Any]]:
    """Tail activity.log for the N most recent `context` events."""
    if not ACTIVITY_LOG.exists():
        return []
    events: List[Dict[str, Any]] = []
    try:
        with ACTIVITY_LOG.open("rb") as f:
            f.seek(0, 2)
            size = f.tell()
            chunk = 65536
            buf = b""
            while size > 0 and len(events) < n:
                read = min(chunk, size)
                size -= read
                f.seek(size)
                buf = f.read(read) + buf
                lines = buf.split(b"\n")
                for line in reversed(lines):
                    s = line.decode("utf-8", errors="replace").strip()
                    if "] context |" not in s:
                        continue
                    m = _CONTEXT_RE.search(s.split("|", 2)[-1])
                    if not m:
                        continue
                    used, total = int(m.group(1)), int(m.group(2))
                    events.append({
                        "raw_line": s,
                        "used_tokens": used,
                        "total_tokens": total,
                        "pct": (used / total * 100.0) if total else 0.0,
                    })
                    if len(events) >= n:
                        break
        return events[:n]
    except Exception:
        return []


def estimate_growth_rate(events: List[Dict[str, Any]]) -> float:
    """Tokens added per event (≈ per minute, since daemon polls ~every 65s)."""
    if len(events) < 2:
        return 0.0
    deltas = []
    # events are newest-first; reverse for chronological
    for i in range(1, len(events)):
        deltas.append(events[i - 1]["used_tokens"] - events[i]["used_tokens"])
    deltas = [d for d in deltas if d > 0]
    if not deltas:
        return 0.0
    return sum(deltas) / len(deltas)


def classify(events: List[Dict[str, Any]]) -> Dict[str, Any]:
    if not events:
        return {
            "state": "unknown",
            "pct": 0,
            "used_tokens": 0,
            "total_tokens": DEFAULT_TOTAL,
            "recommendation": "no recent `context` event — daemon may not be running",
            "should_cycle": False,
            "hard_cycle": False,
            "growth_per_event": 0.0,
            "events_until_cycle": None,
        }

    latest = events[0]
    pct = latest["pct"]
    growth = estimate_growth_rate(events)

    # Project when we'd hit cycle threshold
    headroom = (THRESH_CYCLE_PCT / 100.0 * latest["total_tokens"]) - latest["used_tokens"]
    events_until = (headroom / growth) if growth > 0 else None
    if events_until is not None and events_until < 0:
        events_until = 0

    if pct >= THRESH_HARD_CYCLE_PCT:
        return {
            "state": "hard_cycle",
            "pct": pct,
            "used_tokens": latest["used_tokens"],
            "total_tokens": latest["total_tokens"],
            "recommendation": f"context at {pct:.1f}% — HARD CYCLE NOW (>{THRESH_HARD_CYCLE_PCT}%)",
            "should_cycle": True,
            "hard_cycle": True,
            "growth_per_event": growth,
            "events_until_cycle": 0,
        }
    if pct >= THRESH_CYCLE_PCT:
        return {
            "state": "cycle",
            "pct": pct,
            "used_tokens": latest["used_tokens"],
            "total_tokens": latest["total_tokens"],
            "recommendation": f"context at {pct:.1f}% — graceful cycle recommended (>{THRESH_CYCLE_PCT}%)",
            "should_cycle": True,
            "hard_cycle": False,
            "growth_per_event": growth,
            "events_until_cycle": 0,
        }
    return {
        "state": "normal",
        "pct": pct,
        "used_tokens": latest["used_tokens"],
        "total_tokens": latest["total_tokens"],
        "recommendation": f"context at {pct:.1f}% — work normally" + (
            f" (cycle in ~{events_until:.0f} events if growth steady)"
            if events_until else ""
        ),
        "should_cycle": False,
        "hard_cycle": False,
        "growth_per_event": growth,
        "events_until_cycle": events_until,
    }


def main(argv: list[str]) -> int:
    events = find_recent_context_events(5)
    report = classify(events)
    report["timestamp"] = int(time.time())

    if "--pct-only" in argv:
        print(f"{report['pct']:.1f}")
        return 0

    if "--check-cycle" in argv:
        if report["hard_cycle"]:
            print(f"HARD_CYCLE: {report['recommendation']}", file=sys.stderr)
            return 2
        if report["should_cycle"]:
            print(f"CYCLE: {report['recommendation']}", file=sys.stderr)
            return 1
        return 0

    if "--json" in argv:
        print(json.dumps(report, indent=2))
        return 0

    # terminal one-liner
    print(
        f"context · {report['used_tokens']:,}/{report['total_tokens']:,} tokens "
        f"({report['pct']:.1f}%) · state: {report['state']} · "
        f"{report['recommendation']}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
