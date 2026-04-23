#!/usr/bin/env python3
"""
calibration-delta.py — Diff current .sorry-db against previous snapshot.

Writes: .calibration-delta.json (consumed by compose-briefing.py section §11
        and plausible-plays.py for "newly-tractable" play prepending).

Snapshot lifecycle:
  - compose-briefing.py copies .sorry-db → .sorry-db.prev-briefing at start
    of each run (AFTER reading any existing snapshot).
  - This script reads both and emits the delta.

Classification:
  - `easier`:    hard|very-hard|millennium|critical → medium|easy|trivial
  - `harder`:    easy|trivial|medium → hard|very-hard|false|critical
  - `clarified`: unknown → anything, OR anything → unknown (rare)
  - `status`:    status change (e.g., open → done, or stuck → ready)

Also tracks new targets (added to .sorry-db since last snapshot) and
dropped targets (proved + removed). Ranked by priority_score when available.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import sys
from pathlib import Path
from typing import Dict, List, Optional


DIFFICULTY_RANK = {
    "trivial": 0,
    "easy": 1,
    "medium": 2,
    "unknown": 2,     # treat as medium for delta comparison
    "hard": 3,
    "very-hard": 4,
    "critical": 5,
    "millennium": 6,
    "false": 99,
}


def load_json(p: Path) -> Optional[dict]:
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def classify(was: str, now: str) -> str:
    was_low = (was or "unknown").lower()
    now_low = (now or "unknown").lower()
    if was_low == now_low:
        return "unchanged"
    if was_low == "unknown" and now_low != "unknown":
        return "clarified"
    if now_low == "unknown" and was_low != "unknown":
        return "clarified"
    was_r = DIFFICULTY_RANK.get(was_low, 99)
    now_r = DIFFICULTY_RANK.get(now_low, 99)
    if now_r < was_r:
        return "easier"
    if now_r > was_r:
        return "harder"
    return "unchanged"


def index_by_name(db: Optional[dict]) -> Dict[str, dict]:
    if not db:
        return {}
    out = {}
    for s in db.get("sorrys", []):
        name = s.get("name", "").strip()
        if name:
            out[name] = s
    return out


def index_priority(pri: Optional[dict]) -> Dict[str, int]:
    if not pri:
        return {}
    out: Dict[str, int] = {}
    for t in pri.get("targets", []) or []:
        name = (t.get("name") or t.get("target") or "").strip()
        if name:
            out[name] = int(t.get("score", 0))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--current", default=".sorry-db")
    ap.add_argument("--previous", default=".sorry-db.prev-briefing")
    ap.add_argument("--priority", default=".priority-ranking.json")
    ap.add_argument("--output", default=".calibration-delta.json")
    ap.add_argument("--project-dir", default=".")
    args = ap.parse_args()

    project = Path(args.project_dir).resolve()
    cur = load_json(project / args.current)
    prev = load_json(project / args.previous)
    pri_scores = index_priority(load_json(project / args.priority))

    if not cur:
        print(f"no current sorry-db at {args.current}", file=sys.stderr)
        return 1

    cur_idx = index_by_name(cur)

    # First-run case: no prev snapshot. Emit empty delta but don't fail.
    if not prev:
        empty = {
            "generated": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "first_run": True,
            "summary": {"easier": 0, "harder": 0, "clarified": 0, "status": 0, "added": 0, "dropped": 0},
            "deltas": [],
            "added": [],
            "dropped": [],
            "note": f"No previous snapshot at {args.previous}. Snapshot will be taken this run.",
        }
        (project / args.output).write_text(json.dumps(empty, indent=2, sort_keys=True), encoding="utf-8")
        print(f"Wrote {args.output} (first-run, empty delta)", file=sys.stderr)
        return 0

    prev_idx = index_by_name(prev)

    deltas: List[dict] = []
    added: List[dict] = []
    dropped: List[dict] = []
    summary = {"easier": 0, "harder": 0, "clarified": 0, "status": 0, "added": 0, "dropped": 0}

    # Delta + status-change + added
    for name, cur_entry in cur_idx.items():
        prev_entry = prev_idx.get(name)
        if not prev_entry:
            # New target since last briefing
            added.append({
                "name": name,
                "difficulty": cur_entry.get("difficulty", "unknown"),
                "status": cur_entry.get("status", "open"),
                "file": cur_entry.get("file"),
                "priority_score": pri_scores.get(name, 0),
            })
            summary["added"] += 1
            continue

        was_diff = prev_entry.get("difficulty") or "unknown"
        now_diff = cur_entry.get("difficulty") or "unknown"
        was_status = prev_entry.get("status") or "open"
        now_status = cur_entry.get("status") or "open"

        kind = classify(was_diff, now_diff)
        status_changed = (was_status != now_status)

        if kind != "unchanged" or status_changed:
            deltas.append({
                "name": name,
                "kind": kind if kind != "unchanged" else "status",
                "difficulty_was": was_diff,
                "difficulty_now": now_diff,
                "status_was": was_status,
                "status_now": now_status,
                "difficulty_changed": kind != "unchanged",
                "status_changed": status_changed,
                "priority_score": pri_scores.get(name, 0),
                "source": (cur_entry.get("calibration_source") or "unknown"),
                "file": cur_entry.get("file"),
            })
            if kind == "easier":
                summary["easier"] += 1
            elif kind == "harder":
                summary["harder"] += 1
            elif kind == "clarified":
                summary["clarified"] += 1
            if status_changed and kind == "unchanged":
                summary["status"] += 1

    # Dropped targets (in prev, absent in current — typically proved + compacted)
    for name, prev_entry in prev_idx.items():
        if name not in cur_idx:
            dropped.append({
                "name": name,
                "difficulty": prev_entry.get("difficulty", "unknown"),
                "status": prev_entry.get("status", "open"),
                "file": prev_entry.get("file"),
            })
            summary["dropped"] += 1

    # Sort deltas: easier (newly-tractable) first, ranked by priority_score
    kind_order = {"easier": 0, "harder": 1, "clarified": 2, "status": 3}
    deltas.sort(key=lambda d: (kind_order.get(d["kind"], 9), -d["priority_score"], d["name"]))

    payload = {
        "generated": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "first_run": False,
        "summary": summary,
        "deltas": deltas,
        "added": added,
        "dropped": dropped,
    }

    (project / args.output).write_text(json.dumps(payload, indent=2, sort_keys=True), encoding="utf-8")
    print(
        f"Wrote {args.output} · easier={summary['easier']} · harder={summary['harder']} · "
        f"clarified={summary['clarified']} · status-only={summary['status']} · "
        f"added={summary['added']} · dropped={summary['dropped']}",
        file=sys.stderr,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
