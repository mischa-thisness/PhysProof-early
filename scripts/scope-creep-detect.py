#!/usr/bin/env python3
"""scope-creep-detect.py — signal silent scope expansion within a session.

Phase 1.4 of the Autonomous Governance Layer (session 311). Fires as a
daemon from session-loop.sh at iteration boundaries. Compares files
touched (git) since briefing ingestion against files mentioned in
strategy/pivot emissions. If the gap exceeds a threshold, emits a
`scope_creep` event.

Silent enforcement — no blocking. The purpose is to make scope
expansion *visible* before it produces FockSpace-style cascade failures
where a session commits to a refactor at 60% budget, discovers at 80%
it spans three modules, and ships broken.

Usage:
    python3 scripts/scope-creep-detect.py                 # check and emit if drift
    python3 scripts/scope-creep-detect.py --json          # machine-readable only
    python3 scripts/scope-creep-detect.py --threshold 8   # custom file-count threshold
    python3 scripts/scope-creep-detect.py --dry-run       # don't emit, just report

Signal logic:
  - mentioned = union of file paths referenced in strategy/pivot
                emissions since briefing ingestion
  - touched   = files changed in git since briefing ingestion mtime
  - delta     = touched - mentioned
  - If len(touched) > threshold AND len(delta) > margin AND no recent
    'pivot' emission announcing the expansion → scope_creep signal.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, List, Optional, Set

ROOT = Path(__file__).resolve().parent.parent
# QW-5 (s469): stamps moved to .state/stamps/; back-compat fallback to root.
_BI_NEW = ROOT / ".state" / "stamps" / "briefing-ingested"
_BI_LEGACY = ROOT / ".briefing-ingested"
BRIEFING_INGESTED = _BI_NEW if _BI_NEW.is_file() else _BI_LEGACY
ACTIVITY = ROOT / "JOURNAL" / "activity.log"
OUT_JSON = ROOT / ".scope-creep.json"

# Default thresholds. Tunable via --threshold / --margin.
DEFAULT_TOUCHED_THRESHOLD = 8  # files touched before we bother checking
DEFAULT_DELTA_MARGIN = 4        # unmentioned files allowed before flagging

FILE_REF_RE = re.compile(r"(?:scripts|PhysProof|docs|Papers|dashboard|tests)/[A-Za-z0-9_./\-]+\.(?:lean|md|py|sh|json|ts|tsx|js|html|css)")
ROOT_FILE_REF_RE = re.compile(r"\b([A-Z][A-Za-z0-9_\-]*\.md)\b")


def briefing_ingested_ts() -> Optional[int]:
    if not BRIEFING_INGESTED.exists():
        return None
    try:
        return int(BRIEFING_INGESTED.stat().st_mtime)
    except OSError:
        return None


def touched_files_since(ts: int) -> List[str]:
    """Files modified or added in the working tree or committed since `ts`.

    Uses git to list commits since the timestamp, plus current uncommitted
    changes. Deduplicated.
    """
    iso = datetime.fromtimestamp(ts, tz=timezone.utc).strftime("%Y-%m-%d %H:%M:%S +0000")

    files: Set[str] = set()

    # Committed files since timestamp
    try:
        out = subprocess.run(
            ["git", "log", f"--since={iso}", "--name-only", "--pretty=format:"],
            cwd=str(ROOT), capture_output=True, text=True, timeout=30, check=False,
        )
        for ln in out.stdout.splitlines():
            if ln and "/" in ln or ln.endswith(".md"):
                files.add(ln.strip())
    except Exception:
        pass

    # Uncommitted modifications
    try:
        out = subprocess.run(
            ["git", "status", "--porcelain"],
            cwd=str(ROOT), capture_output=True, text=True, timeout=15, check=False,
        )
        for ln in out.stdout.splitlines():
            # Format: "XY path" where XY are status codes
            if len(ln) < 4:
                continue
            path = ln[3:].strip()
            # Handle "original -> new" format for renames
            if " -> " in path:
                path = path.split(" -> ")[1]
            files.add(path.strip())
    except Exception:
        pass

    # Filter to files only (exclude empty / whitespace)
    return sorted(f for f in files if f and not f.startswith("."))


def emissions_since(ts: int) -> List[Dict[str, str]]:
    """Parse activity.log for emissions since ts.

    activity.log has lines like:
        [HH:MM:SS] event_type | target | message
    The timestamp is HH:MM:SS only — to map back to ts we approximate
    by taking the last N lines (since ts is usually recent).
    """
    if not ACTIVITY.exists():
        return []
    try:
        text = ACTIVITY.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return []
    # Use file mtime as the anchor and assume lines are roughly chronological.
    # For our purpose, the last ~3000 lines cover a typical session.
    lines = text.splitlines()
    tail = lines[-3000:] if len(lines) > 3000 else lines
    emissions = []
    for ln in tail:
        # We can't reliably reverse timestamps from HH:MM:SS alone, so we
        # approximate: take the tail and trust it's "recent enough."
        m = re.match(r"^\[([\d:]+)\]\s+(\w+)\s*\|\s*([^|]*)\|\s*(.*)$", ln)
        if m:
            emissions.append({
                "time": m.group(1),
                "type": m.group(2),
                "target": m.group(3).strip(),
                "message": m.group(4).strip(),
            })
    return emissions


def mentioned_files_in_emissions(emissions: List[Dict[str, str]], types: Set[str]) -> Set[str]:
    """Extract file references from emission messages of given types."""
    mentioned: Set[str] = set()
    for e in emissions:
        if e["type"] not in types:
            continue
        msg = e["message"]
        mentioned.update(FILE_REF_RE.findall(msg))
        for m in ROOT_FILE_REF_RE.finditer(msg):
            mentioned.add(m.group(1))
    return mentioned


def emit_scope_creep(touched_count: int, mentioned_count: int, delta_files: List[str]) -> None:
    """Emit via scripts/emit.sh so the dashboard + live feed see the signal."""
    emit_script = ROOT / "scripts" / "emit.sh"
    if not emit_script.exists():
        return
    msg = (
        f"{touched_count} files touched, only {mentioned_count} announced via "
        f"strategy/pivot emissions. Delta: {len(delta_files)} unannounced. "
        f"Consider re-scoping explicitly or checkpoint + revert. "
        f"Unannounced files: {', '.join(delta_files[:5])}"
    )
    try:
        subprocess.run(
            ["bash", str(emit_script), "pipeline_step", "scope_creep", msg],
            cwd=str(ROOT), capture_output=True, timeout=15, check=False,
        )
    except Exception:
        pass


def detect(touched_threshold: int, delta_margin: int) -> Dict[str, Any]:
    ts = briefing_ingested_ts()
    if ts is None:
        return {"status": "no_briefing_anchor", "reason": "no .briefing-ingested sentinel"}

    touched = touched_files_since(ts)
    emissions = emissions_since(ts)
    mentioned = mentioned_files_in_emissions(emissions, {"strategy", "pivot", "discovery", "milestone"})

    # Pivot events announce scope changes — presence of a recent pivot
    # should de-escalate the signal.
    pivot_count = sum(1 for e in emissions if e["type"] == "pivot")

    unannounced = sorted(set(touched) - mentioned)
    report = {
        "version": 1,
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "briefing_anchor_ts": ts,
        "touched_count": len(touched),
        "touched_files": touched[:40],
        "mentioned_count": len(mentioned),
        "mentioned_files": sorted(mentioned)[:40],
        "unannounced_count": len(unannounced),
        "unannounced_files": unannounced[:40],
        "pivot_count": pivot_count,
        "touched_threshold": touched_threshold,
        "delta_margin": delta_margin,
    }

    if len(touched) < touched_threshold:
        report["status"] = "below_threshold"
        report["signal"] = False
    elif len(unannounced) <= delta_margin:
        report["status"] = "within_scope"
        report["signal"] = False
    elif pivot_count > 0:
        # Recent pivot — scope expansion was announced.
        report["status"] = "pivot_acknowledged"
        report["signal"] = False
    else:
        report["status"] = "scope_creep_detected"
        report["signal"] = True

    return report


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--threshold", type=int, default=DEFAULT_TOUCHED_THRESHOLD,
                   help=f"files-touched threshold before checking (default {DEFAULT_TOUCHED_THRESHOLD})")
    p.add_argument("--margin", type=int, default=DEFAULT_DELTA_MARGIN,
                   help=f"unannounced-files margin before flagging (default {DEFAULT_DELTA_MARGIN})")
    p.add_argument("--dry-run", action="store_true", help="don't emit the scope_creep event")
    p.add_argument("--json", action="store_true", help="machine-readable output only")
    args = p.parse_args()

    report = detect(args.threshold, args.margin)

    with OUT_JSON.open("w") as f:
        json.dump(report, f, indent=2, sort_keys=False)
        f.write("\n")

    if args.json:
        print(json.dumps(report, indent=2))
        return 0

    # Human-readable
    status = report.get("status")
    if status == "no_briefing_anchor":
        print(f"⚠ {report['reason']} — cannot check scope creep yet")
        return 0
    print(f"scope-creep status: {status}")
    print(f"  touched: {report['touched_count']} files (threshold {report['touched_threshold']})")
    print(f"  mentioned in strategy/pivot: {report['mentioned_count']}")
    print(f"  unannounced: {report['unannounced_count']} (margin {report['delta_margin']})")
    if report.get("signal"):
        print("  ⚠ SCOPE CREEP — emitting signal")
        if report["unannounced_files"]:
            print("  unannounced files (first 10):")
            for f in report["unannounced_files"][:10]:
                print(f"    - {f}")
        if not args.dry_run:
            emit_scope_creep(report["touched_count"], report["mentioned_count"], report["unannounced_files"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
