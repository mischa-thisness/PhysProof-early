#!/usr/bin/env python3
"""
pillar-progress.py — Per-pillar progress percentages for the campaign.

Reads `docs/pillar-criteria.json` and `release-audit.py` results, computes
progress as `1 - (current_blockers / max_observed_blockers)`. The
"max_observed_blockers" field is sticky: once a pillar hits N blockers in a
session, that's the denominator forever (so progress can only go up as
blockers retire). On first run, max=current.

Output:
- Writes `.pillar-progress.json` with the per-pillar payload.
- Prints a summary table to stdout.
- Exit 0 always (informational).

Used by:
- compose-briefing.py (campaign progress capsule).
- Dashboard pillars-tab (if/when added).
- The session-end auto-emit ("milestone" events on phase transitions).
"""
from __future__ import annotations

import argparse
import datetime
import json
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List

PROJECT_DIR = Path(__file__).resolve().parent.parent
PROGRESS_PATH = PROJECT_DIR / ".pillar-progress.json"
CRITERIA_PATH = PROJECT_DIR / "docs" / "pillar-criteria.json"
AUDIT_SCRIPT = PROJECT_DIR / "scripts" / "release-audit.py"


def _now() -> str:
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")


def _load_criteria() -> dict:
    return json.loads(CRITERIA_PATH.read_text(encoding="utf-8"))


def _load_prev() -> dict:
    if not PROGRESS_PATH.exists():
        return {}
    try:
        return json.loads(PROGRESS_PATH.read_text(encoding="utf-8"))
    except Exception:
        return {}


def _audit_pillar(pillar: str) -> Dict[str, Any]:
    """Run release-audit.py --pillar X --json."""
    try:
        r = subprocess.run(
            ["python3", str(AUDIT_SCRIPT), "--pillar", pillar, "--json"],
            cwd=str(PROJECT_DIR), capture_output=True, text=True,
            timeout=30, check=False,
        )
        return json.loads(r.stdout or "{}")
    except Exception as exc:
        return {"pillar": pillar, "error": str(exc), "blockers": []}


def compute() -> Dict[str, Any]:
    criteria = _load_criteria()
    prev = _load_prev()
    prev_pillars = (prev.get("pillars") or {})
    pillars = criteria.get("pillars", {})
    out_pillars: Dict[str, Any] = {}

    for key, p in pillars.items():
        rep = _audit_pillar(key)
        current = rep.get("blocker_count", 0)
        prior_max = (prev_pillars.get(key) or {}).get("max_blockers", 0)
        max_blockers = max(prior_max, current)
        progress_pct = (1.0 - (current / max_blockers)) * 100.0 if max_blockers > 0 else 100.0
        out_pillars[key] = {
            "name": p.get("name"),
            "verdict": rep.get("verdict"),
            "current_blockers": current,
            "max_blockers": max_blockers,
            "progress_pct": round(progress_pct, 1),
        }

    return {
        "generated": _now(),
        "pillars": out_pillars,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--json", action="store_true", help="Emit JSON to stdout (also writes .pillar-progress.json)")
    args = ap.parse_args()

    payload = compute()
    PROGRESS_PATH.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    if args.json:
        print(json.dumps(payload, indent=2))
    else:
        print(f"=== Pillar progress (as of {payload['generated']}) ===")
        for key, p in payload["pillars"].items():
            bar_len = 30
            filled = int((p["progress_pct"] / 100) * bar_len)
            bar = "#" * filled + "-" * (bar_len - filled)
            sym = "OK" if p["verdict"] == "SHAPED" else "  "
            print(f"  [{sym}] {key:12s} [{bar}] {p['progress_pct']:5.1f}% "
                  f"({p['current_blockers']}/{p['max_blockers']} blockers)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
