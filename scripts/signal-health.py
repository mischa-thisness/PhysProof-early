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


# Session 310: kinds aligned with emission-compliance.py canonical set.
MANUAL_EVENT_KINDS = {
    # primary cognitive (session-310 protocol)
    "proved", "strategy", "discovery", "pivot", "stuck", "counterexample",
    "calibration", "connection", "insight", "pattern", "explain", "milestone",
    # deprecated-but-accepted
    "wrong", "question", "translation", "difficulty_revision",
    "axiom_alarm", "struggle", "attempt", "code", "dependency",
    "hypothesis", "eureka", "note",
}

AUTO_TELEMETRY_KINDS = {
    "context", "limits", "sysmetrics", "vitals", "inverter",
    "pipeline_step", "lakebuild",
}

LIFECYCLE_KINDS = {
    "session_start", "session_end", "briefing", "build", "error",
    "queue_flush", "emit_queued", "queue_rotate",
}

RETRO_TARGET_PREFIX = "retro:"


def parse_activity_log(path: Path, tail: int = 500) -> dict:
    """Return summary dict from the last `tail` events in activity.log."""
    out = {
        "total": 0,
        "manual": 0,
        "auto": 0,
        "lifecycle": 0,
        "retro": 0,
        "cognitive_events": 0,
        "signal_ratio": 0.0,
        "cognitive_ratio": 0.0,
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
        m = re.match(r"^\[([^\]]+)\]\s+(\w+)\s*\|\s*([^|]*)\s*\|", ln)
        if not m:
            # fallback for one-pipe format
            legacy = re.match(r"^\[([^\]]+)\]\s+(\w+)", ln)
            if not legacy:
                continue
            ts, kind = legacy.group(1), legacy.group(2).lower()
            target = ""
        else:
            ts, kind, target = m.group(1), m.group(2).lower(), m.group(3).strip()
        out["total"] += 1
        kinds[kind] = kinds.get(kind, 0) + 1
        is_retro = target.startswith(RETRO_TARGET_PREFIX)
        if is_retro:
            out["retro"] += 1
        if kind in AUTO_TELEMETRY_KINDS:
            out["auto"] += 1
        elif kind in LIFECYCLE_KINDS:
            out["lifecycle"] += 1
        elif kind in MANUAL_EVENT_KINDS and not is_retro:
            out["manual"] += 1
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
    cog = max(0, out["total"] - out["auto"] - out["lifecycle"])
    out["cognitive_events"] = cog
    if cog:
        out["cognitive_ratio"] = round(out["manual"] / cog, 3)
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

    # Session 310: primary signal is cognitive_ratio (manual / non-infrastructure),
    # not raw SNR (manual / total) — the latter is telemetry-dominated and
    # unreachable at protocol targets. Still report both for continuity.
    cog_ratio = activity.get("cognitive_ratio", 0.0)
    cog_pct = int(round(cog_ratio * 100))
    legacy_ratio = activity["signal_ratio"]
    legacy_pct = int(round(legacy_ratio * 100))
    cog_events = activity.get("cognitive_events", 0)

    # One-line headline
    if activity["total"] == 0:
        head = "_(activity.log empty or missing)_"
    elif cog_ratio < 0.15:
        head = (f"**⚠ Cognitive ratio: {cog_pct}%** ({activity['manual']}/{cog_events} live manual / cognitive events"
                f" in tail of {args.tail}, legacy SNR {legacy_pct}%) — telemetry-heavy; emit more "
                "`strategy`/`insight`/`discovery`/`pivot` events.")
    elif cog_ratio < 0.40:
        head = (f"Cognitive ratio: {cog_pct}% ({activity['manual']}/{cog_events} live manual/cognitive in last-{args.tail}, "
                f"legacy SNR {legacy_pct}%) — moderate; session-310 target ≥ 40%.")
    else:
        head = (f"Cognitive ratio: {cog_pct}% ({activity['manual']}/{cog_events} live manual/cognitive in last-{args.tail}, "
                f"legacy SNR {legacy_pct}%) — healthy.")
    if activity.get("retro", 0) > 0:
        head += f" (+{activity['retro']} retro events auto-emitted)"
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
