#!/usr/bin/env python3
"""
_sorry_classify.py — Shared classifier for sorry-db entries.

Four target classes, used across effort-check.py, strategy-card.py,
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

- `statement_finding` — the most recent failed attempt's `reason` begins
  with `STATEMENT`, `ARCHITECTURE-BLOCKED`, or `VACUOUS` (case-insensitive,
  whitespace-trimmed). The proof-pool RED/KEEP-TRYING framing is wrong
  here — the issue is that the theorem statement is malformed (false
  hypothesis, vacuous existential, opaque-type wrapper, etc.). These
  need REFORMULATION (PR-grade work, not autonomous-loop proof effort).
  Heuristic added session 348 iter 6 to address heartbeat 136's gap:
  "the regime classifier doesn't distinguish 'tractable proof' from
  'open sorry awaiting reformulation'."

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

# Reason-prefixes that mark a sorry as a statement-level finding (s348 iter 6).
# When the most recent failed attempt's `reason` begins with any of these
# (case-insensitive, whitespace-trimmed), the issue is the theorem STATEMENT,
# not the proof effort. Treat as `statement_finding` and route to
# reformulation (PR-grade work) rather than RED/KEEP-TRYING proof retries.
STATEMENT_FINDING_PREFIXES: tuple = (
    "statement",
    "architecture-blocked",
    "vacuous",
)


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


def _latest_fail_reason(sorry: Dict[str, Any]) -> str:
    """Return the `reason` of the most recent attempt with result='fail',
    or empty string if no such attempt is recorded.

    Iterates from newest to oldest in `attempt_history`. Falls back to
    looking at `last_attempt` if `attempt_history` isn't present (older
    sorry-db schema).
    """
    history = sorry.get("attempt_history") or []
    for entry in reversed(history):
        if not isinstance(entry, dict):
            continue
        result = str(entry.get("result", "")).strip().lower()
        if result == "fail":
            return str(entry.get("reason", "") or "").strip()
    last = sorry.get("last_attempt")
    if isinstance(last, dict):
        if str(last.get("result", "")).strip().lower() == "fail":
            return str(last.get("reason", "") or "").strip()
    return ""


def _has_statement_evidence(sorry: Dict[str, Any]) -> bool:
    """Corroborating evidence that a target's STATEMENT is genuinely malformed —
    something beyond a self-authored reason string (audit 2026-06-18, R7). Any of:
      - a tag from {false-statement, counterexample, vacuous, likely-bug},
      - statement_typechecks == False,
      - an attempt logged with a counterexample (result/strategy mentions it).
    Without this, a `STATEMENT:`/`VACUOUS:` reason does NOT exempt the target —
    it stays attackable (keep trying), closing the self-service exit."""
    tags = _normalize_tags(sorry)
    if tags & {"false-statement", "counterexample", "vacuous", "likely-bug"}:
        return True
    if sorry.get("statement_typechecks") is False:
        return True
    for a in (sorry.get("attempt_history") or []):
        if not isinstance(a, dict):
            continue
        blob = (str(a.get("result", "")) + " " + str(a.get("strategy", ""))).lower()
        if "counterexample" in blob or "disprov" in blob:
            return True
    return False


def is_statement_finding(sorry: Dict[str, Any]) -> bool:
    """True if the latest failed attempt's reason begins with a statement-level
    prefix (`STATEMENT`, `ARCHITECTURE-BLOCKED`, `VACUOUS`) AND there is
    corroborating evidence the statement is genuinely malformed.

    The evidence requirement (R7) closes the self-service exit the 2026-06-18
    audit found: a bare `--reason "STATEMENT: ..."` used to remove a target from
    the RED/keep-trying pool with zero verification. Now a reformulation claim
    must be backed by a counterexample / false-statement tag / failed
    elaboration — otherwise the target stays attackable.

    Permanent + fatigued classes win over this — they're stronger handles.
    """
    if is_permanent(sorry):
        return False  # permanent wins
    if is_fatigued_blocker(sorry):
        return False  # fatigued wins (named referent already)
    reason = _latest_fail_reason(sorry).lower()
    if not reason:
        return False
    if not any(reason.startswith(p) for p in STATEMENT_FINDING_PREFIXES):
        return False
    return _has_statement_evidence(sorry)


def classify(sorry: Dict[str, Any]) -> str:
    """Return one of: 'permanent', 'fatigued_blocker', 'statement_finding', 'attackable'."""
    if is_permanent(sorry):
        return "permanent"
    if is_fatigued_blocker(sorry):
        return "fatigued_blocker"
    if is_statement_finding(sorry):
        return "statement_finding"
    return "attackable"


def partition(sorrys: Iterable[Dict[str, Any]]) -> Dict[str, List[Dict[str, Any]]]:
    """Bucket an iterable of sorry-db entries by class."""
    buckets: Dict[str, List[Dict[str, Any]]] = {
        "permanent": [],
        "fatigued_blocker": [],
        "statement_finding": [],
        "attackable": [],
    }
    for s in sorrys:
        buckets[classify(s)].append(s)
    return buckets


__all__ = [
    "PERMANENT_TAGS",
    "MATHLIB_BLOCKER_TAGS",
    "STUCK_STATUSES",
    "STATEMENT_FINDING_PREFIXES",
    "is_permanent",
    "is_fatigued_blocker",
    "is_statement_finding",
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
