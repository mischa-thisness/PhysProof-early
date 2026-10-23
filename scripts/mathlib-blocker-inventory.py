#!/usr/bin/env python3
"""
mathlib-blocker-inventory.py — Dedupe named in-house build-queue items across open sorrys.

The script name and the `mathlib-blocker` tag string are preserved for tooling continuity
(other consumers grep for them), but the **semantics** are charter-aligned: each entry is
something PhysProof commits to building in-house per the Yang-Mills construction charter
(`docs/YANG-MILLS-CONSTRUCTION.md`). Mathlib upstreaming is a happy side effect; not a
precondition.

Reads .sorry-db, finds open sorrys with `mathlib-blocker`-class tags or named-referent
reasons, and groups them by shared referent so Claude can see "build-queue item X
affects N sorrys" at a glance.

Output: one block per shared referent, with affected sorrys, last-checked date, in-house
target file if recorded.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Dict, List
from collections import defaultdict

MATHLIB_TAG_HINTS = (
    "mathlib-blocker",
    "mathlib_blocker",
    "mathlib-gap",
    "completion",
    "tensor",
    "infinite-dim",
    "innerproduct",
    "symmetricpower",
    "exteriorpower",
    "schwartz",
    "fibre",
    "fiber",
    "borel",
    "spectral",
)

NAMED_REFERENT = re.compile(
    r"(CompleteSpace[^,]*|InnerProductSpace[^,]*|SymmetricPower[^,]*|ExteriorPower[^,]*|"
    r"BorelFunctionalCalculus[^,]*|HilbertTensorProduct[^,]*|SimplyConnectedSpace[^,]*|"
    r"Fibration[^,]*|MeasureTheory\.[A-Za-z]+[^,]*)"
)


def load_json(p: Path) -> Any:
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def blocker_keys(s: dict) -> List[str]:
    out: List[str] = []
    tags = s.get("tags") or []
    for t in tags:
        tl = str(t).lower()
        if any(h in tl for h in MATHLIB_TAG_HINTS):
            out.append(str(t))
    for field in ("blocked_reason", "reason", "description", "note"):
        v = s.get(field) or ""
        if isinstance(v, str):
            for m in NAMED_REFERENT.finditer(v):
                out.append(m.group(1).strip())
    # Normalize (collapse whitespace)
    return [re.sub(r"\s+", " ", x).strip() for x in out]


ACTIVE_STATUSES = {"open", "stuck", "blocked", "ready", "in_progress"}


def group(sorrys: List[dict]) -> Dict[str, List[str]]:
    groups: Dict[str, List[str]] = defaultdict(list)
    for s in sorrys:
        if s.get("status") not in ACTIVE_STATUSES:
            continue
        keys = blocker_keys(s)
        if not keys:
            continue
        key = keys[0]
        groups[key].append(s.get("name", "<unknown>"))
    return groups


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sorry-db", default=".sorry-db")
    ap.add_argument("--mathlib-gaps", default=".mathlib-gaps.json")
    args = ap.parse_args()

    db = load_json(Path(args.sorry_db))
    if not db:
        print("_(sorry-db unavailable)_")
        return 0
    gaps = load_json(Path(args.mathlib_gaps)) or {}

    groups = group(db.get("sorrys", []))
    if not groups:
        print("_(no open sorrys currently tagged with a named build-queue referent)_")
        return 0

    print(f"*Shared in-house build-queue referents across open sorrys ({len(groups)} distinct):*")
    print()
    # Sort by: most-affected first, then alphabetical
    for key, sorrys in sorted(groups.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        print(f"- **`{key}`** — affects {len(sorrys)} open sorry(s):")
        for nm in sorrys:
            print(f"  - `{nm}`")
        # Cross-reference mathlib-gaps if present
        if isinstance(gaps, dict):
            raw_gaps = gaps.get("gaps") or []
            gap_items = raw_gaps.values() if isinstance(raw_gaps, dict) else raw_gaps
            matches = [g for g in gap_items if isinstance(g, dict) and key.split()[0].lower() in json.dumps(g).lower()]
            if matches:
                for g in matches[:2]:
                    pr = g.get("upstream_pr") or g.get("mathlib_issue") or "none visible"
                    last = g.get("last_checked") or g.get("checked") or ""
                    desc = g.get("description") or g.get("summary") or ""
                    bits = [f"upstream: {pr}"]
                    if last:
                        bits.append(f"last checked: {last}")
                    if desc:
                        bits.append(desc[:140])
                    print(f"    _{' · '.join(bits)}_")
        print()
    return 0


if __name__ == "__main__":
    sys.exit(main())
