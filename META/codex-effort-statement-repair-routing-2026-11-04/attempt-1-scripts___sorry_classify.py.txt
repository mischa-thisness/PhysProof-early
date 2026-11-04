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

- `statement_finding` — an exact declaration/file match belongs to an active
  project in `docs/statement-repairs.json`, or the most recent failed attempt's `reason` begins
  with `STATEMENT`, `ARCHITECTURE-BLOCKED`, or `VACUOUS` (case-insensitive,
  whitespace-trimmed). The proof-pool RED/KEEP-TRYING framing is wrong
  here — the issue is that the theorem statement is malformed (false
  hypothesis, vacuous existential, opaque-type wrapper, etc.). These
  need REFORMULATION (PR-grade work, not autonomous-loop proof effort).
  Heuristic added session 348 iter 6 to address heartbeat 136's gap:
  "the regime classifier doesn't distinguish 'tractable proof' from
  'open sorry awaiting reformulation'."

- `orphaned` — the DB record has no live declaration (`status == 'orphaned'`,
  or an `--allow-orphan` stub with an empty `file`). There is nothing to
  attack; scheduling one is an instrument error (the s605/s646 masked-orphan
  phantom, and the s887 `spectral_general_case_stage0` RED mis-fire). The
  record is PRESERVED — orphaned-never-done is the deletion-driven
  done-inflation guard (audit 2026-06-10) and orphan stubs can carry real
  attempt/pricing data — it is simply routed out of the effort pool.
  Added s887 (process-reform R7/A5).

- `attackable` — everything else. Full existing treatment (effort ladder,
  attempt logging, RED verdict carries its usual meaning).

Session 887 (process-reform, D2) / session 888 (APPROVED — default ON): a
sorry whose `decl_name`/`name` appears in `.refused-escapes.json`
(kernel-verified degenerate-witness registry) classifies as
`statement_finding` regardless of its latest attempt reason — the registry
IS the corroborating evidence, stronger than any tag. This is the scheduler
half of reform R1 ("roads"); it shipped default-OFF at s887 pending Mischa's
D2 approval (AUTONOMY L3: loop-scheduling redesign) and was flipped default-ON
at s888 when Mischa approved prop-2026-08-26-001 (D2: YES). Measured effect,
re-derived at flip time: attackable 7 → 2 (the two honest horizontalLift
type-gaps), statement_finding 0 → 5. Opt out with
`PHYSPROOF_ROADS_RECLASSIFY=0`.

The s920 statement-repair registry is a separate routing authority, already
used by ordinary proof dispatch. Active exact matches remain reformulation
work even if a later attempt records an unrelated precision correction. This
does not close the target, credit a proof attempt, or alter historical audits.

Why this module exists. Before session 308 the four tools above were
independently deciding what to do with each sorry. Effort audit was
flagging 3 permanent-by-design admissions as RED with footer
"RED verdict means KEEP TRYING", which contradicts project policy.
Centralising the classifier closes that gap and makes future policy
shifts a one-file edit.
"""
from __future__ import annotations

import json as _json
import os as _os
from pathlib import Path as _Path
from typing import Any, Dict, Iterable, List, Optional, Set

from _statement_repairs import active_repairs as _active_repairs, repair_for as _repair_for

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


def is_orphaned(sorry: Dict[str, Any]) -> bool:
    """True if the record has no live declaration to attack (s887).

    Covers both the scanner's vanished-file records (`status == 'orphaned'` —
    preserved by design, never flipped to done) and `attempt-log.py
    --allow-orphan` stubs (`kind == 'orphan'` with an empty `file`)."""
    status = str(sorry.get("status", "")).strip().lower()
    if status == "orphaned":
        return True
    kind = str(sorry.get("kind", "")).strip().lower()
    return kind == "orphan" and not str(sorry.get("file", "") or "").strip()


# ── D2-gated refused-escapes routing (s887, default OFF) ────────────────────
_REFUSED_ESCAPES_PATH = _Path(__file__).resolve().parent.parent / ".refused-escapes.json"
_refused_names_cache: Optional[Set[str]] = None


def _refused_escape_names() -> Set[str]:
    """decl_names in the kernel-verified degenerate-witness registry."""
    global _refused_names_cache
    if _refused_names_cache is None:
        names: Set[str] = set()
        try:
            data = _json.loads(_REFUSED_ESCAPES_PATH.read_text(encoding="utf-8"))
            for entry in data if isinstance(data, list) else []:
                if isinstance(entry, dict):
                    n = str(entry.get("decl_name", "") or "").strip()
                    if n:
                        names.add(n)
        except Exception:
            pass  # absent/unreadable registry = empty set, never a crash
        _refused_names_cache = names
    return _refused_names_cache


def _roads_reclassify_enabled() -> bool:
    """The D2 switch. ON by default since s888 (prop-2026-08-26-001 approved
    by Mischa, D2: YES). Set PHYSPROOF_ROADS_RECLASSIFY=0 to opt out."""
    return _os.environ.get("PHYSPROOF_ROADS_RECLASSIFY", "1") == "1"


def is_refused_escape(sorry: Dict[str, Any]) -> bool:
    """True if this sorry's declaration is in `.refused-escapes.json`."""
    names = _refused_escape_names()
    if not names:
        return False
    for key in ("decl_name", "name"):
        if str(sorry.get(key, "") or "").strip() in names:
            return True
    return False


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
    """True for an active exact statement-repair match, a refused escape, or a
    corroborated latest failed attempt with a statement-level reason prefix
    (`STATEMENT`, `ARCHITECTURE-BLOCKED`, `VACUOUS`).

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
    # Use the same exact name/file and active-status rules as proof dispatch.
    # Read each time: closing/migrating a repair must not leave a stale exemption.
    if _repair_for(sorry, _active_repairs()) is not None:
        return True
    # D2-gated (s887): registry membership is corroborating evidence par
    # excellence — the gameability is kernel-proved. Only under the flag,
    # because it changes what the loop schedules (AUTONOMY L3 pending).
    if _roads_reclassify_enabled() and is_refused_escape(sorry):
        return True
    reason = _latest_fail_reason(sorry).lower()
    if not reason:
        return False
    if not any(reason.startswith(p) for p in STATEMENT_FINDING_PREFIXES):
        return False
    return _has_statement_evidence(sorry)


def classify(sorry: Dict[str, Any]) -> str:
    """Return one of: 'permanent', 'orphaned', 'fatigued_blocker',
    'statement_finding', 'attackable'."""
    if is_permanent(sorry):
        return "permanent"
    if is_orphaned(sorry):
        return "orphaned"
    if is_fatigued_blocker(sorry):
        return "fatigued_blocker"
    if is_statement_finding(sorry):
        return "statement_finding"
    return "attackable"


def partition(sorrys: Iterable[Dict[str, Any]]) -> Dict[str, List[Dict[str, Any]]]:
    """Bucket an iterable of sorry-db entries by class."""
    buckets: Dict[str, List[Dict[str, Any]]] = {
        "permanent": [],
        "orphaned": [],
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
    "is_orphaned",
    "is_refused_escape",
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
