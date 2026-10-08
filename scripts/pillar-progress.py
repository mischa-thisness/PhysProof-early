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
- Exit 0 when the store was written.

Fail-closed (s920, R3 of META/s920-header-freshness/DESIGN.md). The
dashboard refresh helper runs this on every publish, and the header's
`pillars` pill reads the store, so a degenerate run must not overwrite it:
- exit 2, store untouched, when `.sorry-db` is missing, unparseable or has
  no rows: release-audit.py reads an untracked headline theorem as
  "assumed proved", so an empty db would read every pillar as cleared;
- exit 1, store untouched, when any `release-audit.py` report has no
  SHAPED/BLOCKED `verdict` (crash, timeout, unparseable JSON, unknown
  pillar): a crashed audit used to become `blocker_count` 0, i.e. 100 %.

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
SORRY_DB_PATH = PROJECT_DIR / ".sorry-db"
VERDICTS = ("SHAPED", "BLOCKED")


class RefusedInput(Exception):
    """An input release-audit.py depends on is unusable; nothing is written."""


class AuditFailed(Exception):
    """A release-audit.py report carried no usable verdict."""


def _check_sorry_db() -> None:
    try:
        db = json.loads(SORRY_DB_PATH.read_text(encoding="utf-8"))
    except FileNotFoundError:
        raise RefusedInput(f"{SORRY_DB_PATH.name} is missing")
    except (OSError, ValueError) as exc:
        raise RefusedInput(f"{SORRY_DB_PATH.name} is unreadable or not JSON: {exc}")
    rows = db.get("sorrys") if isinstance(db, dict) else None
    if not isinstance(rows, list) or not rows:
        raise RefusedInput(f"{SORRY_DB_PATH.name} has no rows (empty `sorrys`)")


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
    _check_sorry_db()
    criteria = _load_criteria()
    prev = _load_prev()
    prev_pillars = (prev.get("pillars") or {})
    pillars = criteria.get("pillars", {})
    out_pillars: Dict[str, Any] = {}

    failed: List[str] = []
    for key, p in pillars.items():
        rep = _audit_pillar(key)
        if (not isinstance(rep, dict) or rep.get("error")
                or rep.get("verdict") not in VERDICTS
                or type(rep.get("blocker_count")) is not int):
            failed.append(f"{key}: {(rep or {}).get('error') or 'no verdict'}"
                          if isinstance(rep, dict) else f"{key}: not a report")
            continue
        current = rep["blocker_count"]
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

    if failed:
        raise AuditFailed("; ".join(failed))
    return {
        "generated": _now(),
        "pillars": out_pillars,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--json", action="store_true", help="Emit JSON to stdout (also writes .pillar-progress.json)")
    args = ap.parse_args()

    try:
        payload = compute()
    except RefusedInput as exc:
        print(f"pillar-progress: REFUSED — {exc}; {PROGRESS_PATH.name} left "
              f"untouched", file=sys.stderr)
        return 2
    except AuditFailed as exc:
        print(f"pillar-progress: release-audit gave no verdict ({exc}); "
              f"{PROGRESS_PATH.name} left untouched", file=sys.stderr)
        return 1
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
