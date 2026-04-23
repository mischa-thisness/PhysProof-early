#!/usr/bin/env python3
"""
mathlib-watch.py — Track Mathlib dependencies + named upstream blockers for briefing v3 §12.

Reads:
  - lake-manifest.json to detect current Mathlib revision
  - .mathlib-gaps.json (if present) — explicit watch-list of upstream lemmas we're waiting for
  - .sorry-db — named blockers ("UniformSpace.Completion", "infinite-dim-algebraic-tensor", ...)

Reports:
  - Current Mathlib version
  - Named blockers and how many open/stuck sorrys depend on each
  - Watch-list items (if .mathlib-gaps.json exists) with status

On first run (no gaps file), produces a best-effort inventory from .sorry-db tags.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path
from typing import Dict, List, Optional


def load_json(p: Path):
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def mathlib_rev(manifest) -> Optional[str]:
    if not manifest:
        return None
    for pkg in manifest.get("packages", []):
        name = pkg.get("name") or pkg.get("git", {}).get("name")
        if name == "mathlib":
            return (pkg.get("rev") or pkg.get("git", {}).get("rev") or "?")[:12]
    return None


def named_blockers(db) -> Dict[str, Dict]:
    """Return {blocker-name: {targets: [...], count: N}} from .sorry-db."""
    if not db:
        return {}
    out: Dict[str, Dict] = {}

    GENERIC_TAGS = {"mathlib-blocker", "completeness", "completion", "fatigued"}

    for s in db.get("sorrys", []):
        status = (s.get("status") or "open").lower()
        if status == "done":
            continue
        name = s.get("name", "").strip()
        tags = [str(t) for t in (s.get("tags") or [])]
        specific_tags = [t for t in tags if t.lower() not in GENERIC_TAGS and "mathlib" not in t.lower()
                         and t not in ("easy", "medium", "hard", "very-hard", "trivial", "unknown")]
        # Also scan blocked_reason / reason
        reason = s.get("blocked_reason") or s.get("reason") or ""
        reason_matches = re.findall(
            r"(UniformSpace\.Completion|CompleteSpace\s+\w+|SymmetricPower|ExteriorPower|"
            r"AlgebraicTensorProduct|AdjointExists)", str(reason)
        )

        blockers_for_this = set(specific_tags) | set(reason_matches)
        if not blockers_for_this:
            if "mathlib-blocker" in [t.lower() for t in tags]:
                blockers_for_this = {"mathlib-blocker (unspecified)"}
            else:
                continue

        for blocker in blockers_for_this:
            entry = out.setdefault(blocker, {"targets": [], "count": 0, "statuses": Counter()})
            entry["targets"].append(name)
            entry["count"] += 1
            entry["statuses"][status] += 1

    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", default="lake-manifest.json")
    ap.add_argument("--sorry-db", default=".sorry-db")
    ap.add_argument("--gaps", default=".mathlib-gaps.json")
    args = ap.parse_args()

    manifest = load_json(Path(args.manifest))
    db = load_json(Path(args.sorry_db))
    gaps = load_json(Path(args.gaps))

    rev = mathlib_rev(manifest)
    out: List[str] = []

    if rev:
        out.append(f"**Mathlib revision (lake-manifest):** `{rev}`")
    else:
        out.append("_(mathlib revision undetected — lake-manifest.json missing or malformed)_")
    out.append("")

    blockers = named_blockers(db)
    if blockers:
        out.append(f"**Named blockers blocking open/stuck sorrys** ({len(blockers)} distinct):")
        out.append("")
        for blocker, info in sorted(blockers.items(), key=lambda kv: -kv[1]["count"])[:10]:
            status_mix = ", ".join(f"{k}={v}" for k, v in info["statuses"].items())
            out.append(f"- `{blocker}` — {info['count']} target(s) ({status_mix})")
        out.append("")
    else:
        out.append("_(no named blockers found across open/stuck sorrys)_")
        out.append("")

    if gaps:
        watch = gaps.get("watch_list") or gaps.get("gaps") or {}
        # Accept both list-of-entries and dict-of-{name: info}
        entries: List[tuple] = []
        if isinstance(watch, dict):
            for k, v in watch.items():
                entries.append((k, v))
        elif isinstance(watch, list):
            for item in watch:
                if isinstance(item, dict):
                    entries.append((item.get("name") or item.get("lemma") or "?", item))
                else:
                    entries.append((str(item), {}))

        if entries:
            out.append(f"**Watch-list from .mathlib-gaps.json** ({len(entries)} entries):")
            for name, info in entries[:10]:
                if isinstance(info, dict):
                    status = info.get("status", "waiting")
                    note = info.get("note") or info.get("description") or ""
                    count = info.get("count")
                    count_str = f" · {count} targets" if count else ""
                    note_str = f" · {note[:100]}" if note else ""
                    out.append(f"- `{name}` — {status}{count_str}{note_str}")
                else:
                    out.append(f"- `{name}` — {info}")
    else:
        out.append("_(no `.mathlib-gaps.json` watch-list configured — "
                   "create one to track specific upstream lemmas)_")

    print("\n".join(out).rstrip())
    return 0


if __name__ == "__main__":
    sys.exit(main())
