#!/usr/bin/env python3
"""
signal-health.py — One-pane signal-health snapshot for briefing v3 §35.

Reports:
  - manual-vs-auto event ratio from JOURNAL/activity.log (last N events)
  - daemon heartbeat status (.daemon-registry.json)
  - emit queue depth (.emit-queue)
  - last-seen timestamps for critical signals (proved, pivot, insight)

One-line summary + 3-5 bullets. Replaces the verbose "Emission health" section.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import List, Optional


MANUAL_EVENT_KINDS = {
    "proved", "attempt", "pivot", "strategy", "insight", "thinking",
    "stuck", "calibration", "discovery", "session_start",
}


def parse_activity_log(path: Path, tail: int = 500) -> dict:
    """Return summary dict from the last `tail` events in activity.log."""
    out = {
        "total": 0,
        "manual": 0,
        "auto": 0,
        "signal_ratio": 0.0,
        "last_proved": None,
        "last_pivot": None,
        "last_insight": None,
        "kinds": {},
    }
    if not path.exists():
        return out
    try:
        lines = subprocess.run(
            ["tail", "-n", str(tail), str(path)],
            capture_output=True, text=True, timeout=5, check=False,
        ).stdout.splitlines()
    except Exception:
        return out
    kinds: dict[str, int] = {}
    for ln in lines:
        m = re.match(r"^\[([^\]]+)\]\s+(\w+)", ln)
        if not m:
            continue
        ts, kind = m.group(1), m.group(2).lower()
        out["total"] += 1
        kinds[kind] = kinds.get(kind, 0) + 1
        if kind in MANUAL_EVENT_KINDS:
            out["manual"] += 1
        else:
            out["auto"] += 1
        if kind == "proved" and not out["last_proved"]:
            out["last_proved"] = ts
        if kind == "pivot" and not out["last_pivot"]:
            out["last_pivot"] = ts
        if kind == "insight" and not out["last_insight"]:
            out["last_insight"] = ts
    # NB: iteration was oldest-first; to get "most-recent last_*", we should
    # iterate in reverse. Fix by re-scanning.
    for ln in reversed(lines):
        m = re.match(r"^\[([^\]]+)\]\s+(\w+)", ln)
        if not m:
            continue
        ts, kind = m.group(1), m.group(2).lower()
        if kind == "proved" and out["last_proved"] != ts:
            out["last_proved"] = ts
        if kind == "pivot" and out["last_pivot"] != ts:
            out["last_pivot"] = ts
        if kind == "insight" and out["last_insight"] != ts:
            out["last_insight"] = ts
        if out["last_proved"] or out["last_pivot"] or out["last_insight"]:
            if lines.index(ln) < 5:  # already have recent enough
                break
    if out["total"]:
        out["signal_ratio"] = round(out["manual"] / out["total"], 3)
    out["kinds"] = dict(sorted(kinds.items(), key=lambda kv: -kv[1])[:10])
    return out


def daemon_status(project: Path) -> List[str]:
    out: List[str] = []
    reg = project / ".daemon-registry.json"
    if reg.exists():
        try:
            data = json.loads(reg.read_text(encoding="utf-8", errors="replace"))
            daemons = data.get("daemons") or data
            if isinstance(daemons, dict):
                daemons_list = [{"name": k, **v} if isinstance(v, dict) else {"name": k, "pid": v}
                                for k, v in daemons.items()]
            elif isinstance(daemons, list):
                daemons_list = daemons
            else:
                daemons_list = []
            for d in daemons_list:
                name = d.get("name", "?")
                pid = d.get("pid")
                alive = False
                if pid:
                    try:
                        os.kill(int(pid), 0)
                        alive = True
                    except (OSError, ValueError, TypeError):
                        alive = False
                icon = "✓" if alive else "✗"
                out.append(f"  - {icon} `{name}` (pid {pid}{'' if alive else ' — DEAD'})")
            return out
        except Exception:
            pass
    # Fallback: check known pid files
    for key, label in [(".sysmetrics.pid", "sysmetrics"), (".inverter.pid", "inverter")]:
        p = project / key
        if p.exists():
            try:
                pid = int(p.read_text().strip())
                os.kill(pid, 0)
                out.append(f"  - ✓ `{label}` (pid {pid})")
            except (OSError, ValueError):
                out.append(f"  - ✗ `{label}` DEAD (stale pid file)")
        else:
            out.append(f"  - — `{label}` not running")
    return out


def queue_depth(project: Path) -> int:
    q = project / ".emit-queue"
    if not q.exists():
        return 0
    try:
        return sum(1 for _ in q.open())
    except Exception:
        return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--activity-log", default="JOURNAL/activity.log")
    ap.add_argument("--project-dir", default=".")
    ap.add_argument("--tail", type=int, default=500)
    args = ap.parse_args()

    project = Path(args.project_dir).resolve()
    activity = parse_activity_log(project / args.activity_log, tail=args.tail)
    daemons = daemon_status(project)
    qd = queue_depth(project)

    ratio = activity["signal_ratio"]
    ratio_pct = int(round(ratio * 100))

    # One-line headline
    if activity["total"] == 0:
        head = "_(activity.log empty or missing)_"
    elif ratio < 0.05:
        head = (f"**⚠ Signal ratio: {ratio_pct}%** ({activity['manual']}/{activity['total']} manual events in tail of "
                f"{args.tail}) — telemetry-heavy; watch for false confidence. Emit more `proved`/`insight`/`thinking` events.")
    elif ratio < 0.15:
        head = (f"Signal ratio: {ratio_pct}% ({activity['manual']}/{activity['total']} manual/last-{args.tail}) — "
                "moderate; protocol target is 10-30%.")
    else:
        head = (f"Signal ratio: {ratio_pct}% ({activity['manual']}/{activity['total']} manual/last-{args.tail}) — "
                "healthy.")
    print(head)
    print()

    if activity.get("last_proved"):
        print(f"- Last `proved` event: {activity['last_proved']}")
    if activity.get("last_pivot"):
        print(f"- Last `pivot` event: {activity['last_pivot']}")
    if activity.get("last_insight"):
        print(f"- Last `insight` event: {activity['last_insight']}")
    if qd:
        print(f"- Emit queue depth: **{qd}** events pending")
    else:
        print("- Emit queue: empty (all delivered)")
    print()
    print("**Daemons:**")
    if daemons:
        for line in daemons:
            print(line)
    else:
        print("  _(no daemon info)_")

    # Top kinds (compact)
    kinds = activity.get("kinds") or {}
    if kinds:
        print()
        print("**Event-kind distribution** (last " + str(args.tail) + "): " +
              ", ".join(f"`{k}` ×{v}" for k, v in kinds.items()))

    return 0


if __name__ == "__main__":
    sys.exit(main())
