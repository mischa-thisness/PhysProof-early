#!/usr/bin/env python3
"""
_sorry_classify.py — Shared classifier for sorry-db entries.

Three target classes, used across effort-check.py, strategy-card.py,
plausible-plays.py, compose-briefing.py:

- `permanent` — tagged as an intentional open gap (paper-§8 admissions,
  `honest-open-gap`, `paper-admission`, `permanent-by-design`,
  `in-verse-elephant-§8`). Project policy (CLAUDE.md, HonestGaps.lean)
  FORBIDS discharging these: the sorry IS the content. Surface in a
  dedicated "Permanent admissions" section; never flag RED / "keep trying".

- `fatigued_blocker` — tagged as a confirmed Mathlib / infrastructure
  blocker where repeated attempts have not moved the needle. Current
  heuristic: tag list contains `mathlib-blocker` AND status is `stuck`.
  These should be surfaced tersely ("attempt unchanged since session X,
  named blocker: Y") rather than with the full RED / KEEP TRYING framing.

- `attackable` — everything else. Full existing treatment (effort ladder,
  attempt logging, RED verdict carries its usual meaning).

Why this module exists. Before session 308 the four tools above were
independently deciding what to do with each sorry. Effort audit was
flagging 3 permanent-by-design admissions as RED with footer
"RED verdict means KEEP TRYING", which contradicts project policy.
Centralising the classifier closes that gap and makes future policy
shifts a one-file edit.
"""
from __future__ import annotations

from typing import Any, Dict, Iterable, List, Set

# Tag sets. Keep these lowercase-normalized when reading; write canonical form.
PERMANENT_TAGS: Set[str] = {
    "permanent-by-design",
    "honest-open-gap",
    "paper-admission",
    "in-verse-elephant-§8",
}

MATHLIB_BLOCKER_TAGS: Set[str] = {
    "mathlib-blocker",
    "mathlib-gap",
}

# Sorry-db statuses treated as "stuck" for fatigued-blocker detection.
STUCK_STATUSES: Set[str] = {"stuck"}


def _normalize_tags(sorry: Dict[str, Any]) -> Set[str]:
    raw = sorry.get("tags") or []
    out: Set[str] = set()
    for t in raw:
        try:
            out.add(str(t).strip().lower())
        except Exception:
            continue
    return out


def is_permanent(sorry: Dict[str, Any]) -> bool:
    """True if any permanent-admission tag is present."""
    return bool(_normalize_tags(sorry) & PERMANENT_TAGS)


def is_fatigued_blocker(sorry: Dict[str, Any]) -> bool:
    """True if tagged as a Mathlib blocker AND status is stuck.
    These are technically open but no finite-effort push will move them."""
    if is_permanent(sorry):
        return False  # permanent wins
    tags = _normalize_tags(sorry)
    status = str(sorry.get("status", "")).strip().lower()
    return bool(tags & MATHLIB_BLOCKER_TAGS) and status in STUCK_STATUSES


def classify(sorry: Dict[str, Any]) -> str:
    """Return one of: 'permanent', 'fatigued_blocker', 'attackable'."""
    if is_permanent(sorry):
        return "permanent"
    if is_fatigued_blocker(sorry):
        return "fatigued_blocker"
    return "attackable"


def partition(sorrys: Iterable[Dict[str, Any]]) -> Dict[str, List[Dict[str, Any]]]:
    """Bucket an iterable of sorry-db entries by class."""
    buckets: Dict[str, List[Dict[str, Any]]] = {
        "permanent": [],
        "fatigued_blocker": [],
        "attackable": [],
    }
    for s in sorrys:
        buckets[classify(s)].append(s)
    return buckets


__all__ = [
    "PERMANENT_TAGS",
    "MATHLIB_BLOCKER_TAGS",
    "STUCK_STATUSES",
    "is_permanent",
    "is_fatigued_blocker",
    "classify",
    "partition",
]


if __name__ == "__main__":
    import json
    import sys

    path = sys.argv[1] if len(sys.argv) > 1 else ".sorry-db"
    try:
        db = json.loads(open(path, encoding="utf-8").read())
    except Exception as exc:
        print(f"load failed: {exc}", file=sys.stderr)
        sys.exit(2)
    sorrys = db.get("sorrys", [])
    buckets = partition(s for s in sorrys if s.get("status") != "done")
    for k, lst in buckets.items():
        print(f"{k}: {len(lst)}")
        for s in lst:
            tags = ", ".join(s.get("tags") or [])
            print(f"  - {s.get('name')} [{s.get('status')}]  tags=[{tags}]")
