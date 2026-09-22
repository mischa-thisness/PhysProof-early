#!/usr/bin/env python3
"""
release-audit.py — Per-pillar and full-release completion verifier.

Reads `docs/pillar-criteria.json` (the source of truth) and evaluates each
pillar's exit criterion against live state (`.sorry-db`,
`.axiom-stratification.json`, `.proof-kind-summary.json`,
`.mathlib-contributions.json`, `.refuted-axioms.json`). Construction and
upstream tasks naming a live or retired kernel-refuted axiom are invalid
criteria, not mathematical work; unavailable refutation data blocks planning.

Modes:
  --pillar <name>            Single pillar verdict. Exits 0 iff criterion met.
  --version <semver>         Full release verdict (currently only 4.0.0).
  --what-blocks <pillar>     List remaining blockers for a pillar. Exit 0 iff none.
  --list                     List pillar names.
  --json                     Emit JSON to stdout.

Used by:
  * Autonomous loop's regime-detect.py --pillar-active mode (calls
    --what-blocks under the hood).
  * Compose-briefing.py per-pillar status capsule.
  * Pillar-progress.py (computes percentages from blocker counts).
  * Release tagging gate.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from _warrant_lib import axiom_matches

PROJECT_DIR = Path(__file__).resolve().parent.parent
CRITERIA_PATH = PROJECT_DIR / "docs" / "pillar-criteria.json"
SORRY_DB_PATH = PROJECT_DIR / ".sorry-db"
AXIOM_STRAT_PATH = PROJECT_DIR / ".axiom-stratification.json"
PROOF_KIND_PATH = PROJECT_DIR / ".proof-kind-summary.json"
MATHLIB_CONTRIB_PATH = PROJECT_DIR / ".mathlib-contributions.json"
REFUTED_AXIOMS_PATH = PROJECT_DIR / ".refuted-axioms.json"


def _load_json(p: Path) -> Optional[dict]:
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def _load_criteria() -> dict:
    data = _load_json(CRITERIA_PATH)
    if not data:
        sys.stderr.write(f"FATAL: cannot read {CRITERIA_PATH}\n")
        sys.exit(2)
    return data


def _refuted_planning_names() -> Optional[Dict[str, str]]:
    """Read both live and retired refutations; None means we cannot check.

    Retired members must not enter the warrant-empty proof census, but they
    still invalidate a task to prove or submit their old statements. Keep
    that distinction local to planning, without changing the proof taxonomy.
    """
    registry = _load_json(REFUTED_AXIOMS_PATH)
    if not isinstance(registry, dict):
        return None
    names: Dict[str, str] = {}
    for key in ("axioms", "retired"):
        entries = registry.get(key)
        if not isinstance(entries, list):
            return None
        for entry in entries:
            if not isinstance(entry, dict):
                return None
            name = entry.get("name")
            if not isinstance(name, str) or not name.strip():
                return None
            names[name.strip()] = "live" if key == "axioms" else "retired"
    return names


def _sorry_by_name(db: dict, name: str) -> Optional[dict]:
    """Find a sorry-db entry by theorem name (handles 'theorem X' prefix)."""
    if not db:
        return None
    for s in db.get("sorrys", []):
        n = (s.get("name") or "").strip()
        # sorry-db stores names like "theorem stones_theorem_unconditional"
        # accept both bare name and prefixed forms
        if n == name or n.endswith(" " + name):
            return s
    return None


def _axioms_in_paths(strat: dict, paths: List[str]) -> List[dict]:
    """Return all axioms whose `file` field starts with any of the scope paths."""
    if not strat:
        return []
    out = []
    for ax in strat.get("axioms", []):
        f = ax.get("file") or ""
        for p in paths:
            if f.startswith(p) or f == p.rstrip("/"):
                out.append(ax)
                break
    return out


DEFAULT_REASON_MARKERS = (
    "unclassified axiom",
    "default level",
    "no reason",
    "needs classification",
)


def _is_default_reason(reason: str) -> bool:
    r = reason.lower().strip()
    if not r:
        return True
    return any(m in r for m in DEFAULT_REASON_MARKERS)


def _eval_axiom_blocker(ax_name: str, strat: dict) -> Tuple[bool, str]:
    """Check a single named axiom. Blocker iff:
    - axiom is present AND (level >= 5 OR reason is empty/default placeholder).
    Not a blocker iff:
    - axiom is absent (retired or never existed), OR
    - level <= 4 AND reason is meaningful (named referent)."""
    if not strat:
        return True, "no .axiom-stratification.json"
    for ax in strat.get("axioms", []):
        if ax.get("name") == ax_name:
            level = ax.get("level")
            reason = (ax.get("reason") or "").strip()
            if level == 5:
                return True, f"L5 placeholder, needs named referent or tag"
            if level is not None and level <= 4:
                if _is_default_reason(reason):
                    return True, f"L{level} but reason is default placeholder ('{reason[:50]}'); needs named referent"
                return False, f"L{level} named: {reason[:80]}"
            return True, f"present but level={level}"
    return False, "retired or not present"


def _eval_theorem_blocker(thm_name: str, db: dict) -> Tuple[bool, str]:
    """Check a single theorem: blocked if status != done."""
    s = _sorry_by_name(db, thm_name)
    if s is None:
        # not in sorry-db = either proved-and-untagged, or doesn't exist yet
        return False, "not tracked in .sorry-db (assumed proved)"
    status = s.get("status", "?")
    if status == "done":
        return False, "status=done"
    tags = s.get("tags") or []
    if "mathlib-blocker" in tags or "permanent-by-design" in tags:
        return False, f"status={status} but named-blocked: {tags}"
    return True, f"status={status}, tags={tags}"


_DECL_KEYWORDS = r"(?:noncomputable\s+)?(?:private\s+)?(?:protected\s+)?(?:theorem|lemma|def|instance|abbrev)"


def _referent_theorem_done(thm: str, db: dict) -> Tuple[bool, str]:
    """Strict referent check (prop-2026-07-11-001): a referent counts as done
    iff it is status=done in .sorry-db, or absent from .sorry-db entirely
    (proved-and-untagged; source presence separately enforced via
    `referent_file`). Deliberately STRICTER than _eval_theorem_blocker:
    a named-blocked / permanent-by-design sorry does NOT count — a referent
    must be kernel-checked, not excused."""
    s = _sorry_by_name(db, thm)
    if s is None:
        return True, "untracked in .sorry-db (assumed proved)"
    if s.get("status") == "done":
        return True, "status=done"
    return False, f"status={s.get('status', '?')}, tags={s.get('tags') or []}"


def _eval_in_house_referent(b: dict, db: dict) -> Tuple[bool, str]:
    """In-house-referent clearing path (prop-2026-07-11-001) for
    infrastructure / mathlib_pr_series blockers.

    Per the s397 Yang-Mills construction charter, Mathlib PRs are never the
    retirement plan for in-house infrastructure. A criteria blocker entry may
    instead carry `referent_theorems: [...]` (+ optional `referent_file`):
    the blocker clears iff EVERY listed theorem is done per
    _referent_theorem_done AND, when `referent_file` is given, the file
    exists AND textually declares each referent (guards against a typo'd or
    deleted referent silently clearing via the untracked-therefore-assumed-
    proved branch). Honesty-preserving by construction: clearing rides
    kernel-checked theorems, never ledger status flips.

    Returns (cleared, reason)."""
    thms = b.get("referent_theorems") or []
    if not thms:
        return False, "no referent_theorems listed"
    ref_file = b.get("referent_file")
    file_text: Optional[str] = None
    if ref_file:
        ref_path = PROJECT_DIR / ref_file
        if not ref_path.exists():
            return False, f"referent_file missing: {ref_file}"
        try:
            file_text = ref_path.read_text(encoding="utf-8", errors="replace")
        except Exception:
            return False, f"referent_file unreadable: {ref_file}"
    unmet: List[str] = []
    for thm in thms:
        if file_text is not None and not re.search(
            rf"^\s*{_DECL_KEYWORDS}\s+{re.escape(thm)}\b", file_text, re.MULTILINE
        ):
            unmet.append(f"{thm} (no declaration found in {ref_file})")
            continue
        done, why = _referent_theorem_done(thm, db)
        if not done:
            unmet.append(f"{thm} ({why})")
    if unmet:
        return False, "in-house referent(s) not done: " + "; ".join(unmet)
    where = f" in {ref_file}" if ref_file else ""
    return True, f"cleared via in-house referent(s){where}: " + ", ".join(thms)


def _eval_pillar(pillar_key: str, criteria: dict) -> Dict[str, Any]:
    """Evaluate one pillar; return structured verdict + blocker list."""
    pillars = criteria.get("pillars", {})
    if pillar_key not in pillars:
        return {"pillar": pillar_key, "verdict": "UNKNOWN", "error": f"no such pillar"}

    p = pillars[pillar_key]
    db = _load_json(SORRY_DB_PATH)
    strat = _load_json(AXIOM_STRAT_PATH)
    refuted_names = _refuted_planning_names()

    blockers: List[Dict[str, Any]] = []

    # 1. Headline theorems must be status=done OR named-blocked
    for thm in p.get("headline_theorems", []):
        is_blocked, reason = _eval_theorem_blocker(thm, db or {})
        if is_blocked:
            blockers.append({"kind": "theorem", "name": thm, "reason": reason})

    # 2. Explicitly listed scope axioms must be retired or named
    for ax in p.get("scope_axioms", []):
        is_blocked, reason = _eval_axiom_blocker(ax, strat or {})
        if is_blocked:
            blockers.append({"kind": "axiom", "name": ax, "reason": reason})

    # 3. Path-inferred axioms: every axiom in scope_paths must be L<=4 with named referent
    if p.get("scope_axioms_inferred_by_path"):
        scope_axioms = _axioms_in_paths(strat or {}, p.get("scope_paths", []))
        for ax in scope_axioms:
            level = ax.get("level")
            reason = (ax.get("reason") or "").strip()
            is_blocker = False
            why = ""
            if level == 5 or (level is not None and level > 4):
                is_blocker = True
                why = f"L{level} placeholder"
            elif _is_default_reason(reason):
                is_blocker = True
                why = f"L{level} but reason='{reason[:50]}' is default"
            if is_blocker:
                blockers.append({
                    "kind": "axiom",
                    "name": ax.get("name"),
                    "reason": f"{why} at {ax.get('file','')}:{ax.get('line','')}",
                })

    # 4. Named blockers from criteria
    for b in p.get("blockers", []):
        kind = b.get("kind")
        name = b.get("name")
        if kind == "axiom":
            is_blocked, reason = _eval_axiom_blocker(name, strat or {})
            if is_blocked:
                blockers.append({
                    "kind": kind,
                    "name": name,
                    "reason": reason,
                    "action": b.get("action"),
                    "estimated_sessions": b.get("estimated_sessions"),
                })
        elif kind in ("verify",):
            # Verify-class blockers are passive: cleared if theorem is status=done
            for thm in p.get("headline_theorems", []):
                pass  # already handled above
        elif kind in ("mathlib_pr", "mathlib_pr_series", "infrastructure"):
            # s908: a deleted, kernel-refuted axiom survived as an upstream
            # instruction. Check BEFORE ledger/referent clearing, otherwise
            # filing a PR can turn a refuted task into a passing criterion.
            # `retired_blocker` records never enter this branch: history stays
            # passive even when its action quotes the former instruction.
            if refuted_names is None:
                blockers.append({
                    "kind": "audit_input",
                    "name": ".refuted-axioms.json",
                    "reason": "refutation registry missing, unreadable or malformed; cannot validate construction tasks",
                    "action": "restore a valid refutation registry before planning construction or upstream work",
                })
                continue
            matched = next((n for n in refuted_names if axiom_matches(name or "", n)), None)
            if matched is not None:
                blockers.append({
                    "kind": "invalid_criterion",
                    "name": name,
                    "original_kind": kind,
                    "reason": f"{refuted_names[matched]} kernel-refuted axiom in .refuted-axioms.json: {matched}",
                    "action": "repair this criterion: retain the old statement as a retired_blocker or name its valid replacement; do not prove or submit the refuted statement",
                })
                continue
            # In-house-referent clearing path (prop-2026-07-11-001): a criteria
            # entry carrying `referent_theorems` opts OUT of the ledger path —
            # per the s397 charter, infrastructure retires against kernel-
            # checked in-house theorems, not Mathlib PR status. Not offered
            # for kind=mathlib_pr (genuine PR campaigns keep the ledger path).
            if kind in ("infrastructure", "mathlib_pr_series") and b.get("referent_theorems"):
                cleared, reason = _eval_in_house_referent(b, db or {})
                if not cleared:
                    blockers.append({
                        "kind": kind,
                        "name": name,
                        "reason": reason,
                        "action": b.get("action"),
                        "estimated_sessions": b.get("estimated_sessions"),
                    })
                continue
            # These are tracked by mathlib-contribution-tracker; treat as named-blocker
            # cleared only if they appear in the ledger AND status is in-flight.
            # Same filter the v4.0.0 release-gate uses at _eval_mathlib_upstream.
            ledger = _load_json(MATHLIB_CONTRIB_PATH) or {}
            entries = ledger.get("entries") or []
            in_flight_statuses = ("filed", "in-review", "merged")
            ledger_match = any(
                (name in (e.get("linked_axioms") or []) or name == e.get("name"))
                and e.get("status") in in_flight_statuses
                for e in entries
            )
            if not ledger_match:
                # Look up the entry's current status (if drafted-but-not-filed) for a clearer message
                drafted = any(
                    (name in (e.get("linked_axioms") or []) or name == e.get("name"))
                    and e.get("status") not in in_flight_statuses
                    for e in entries
                )
                reason = (
                    "drafted in ledger but not yet filed (need status in {filed,in-review,merged})"
                    if drafted else "not in mathlib-contributions ledger"
                )
                blockers.append({
                    "kind": kind,
                    "name": name,
                    "reason": reason,
                    "action": b.get("action"),
                    "estimated_sessions": b.get("estimated_sessions"),
                })

    # Dedupe by (kind, name) — avoid double-counting axioms listed in both
    # scope_axioms and blockers
    seen: set = set()
    deduped: List[Dict[str, Any]] = []
    for b in blockers:
        key = (b.get("kind"), b.get("name"))
        if key in seen:
            # If the second occurrence carries action/estimate metadata, augment the first
            for prev in deduped:
                if (prev.get("kind"), prev.get("name")) == key:
                    if b.get("action") and not prev.get("action"):
                        prev["action"] = b["action"]
                    if b.get("estimated_sessions") and not prev.get("estimated_sessions"):
                        prev["estimated_sessions"] = b["estimated_sessions"]
                    break
            continue
        seen.add(key)
        deduped.append(b)
    blockers = deduped

    verdict = "SHAPED" if not blockers else "BLOCKED"
    return {
        "pillar": pillar_key,
        "name": p.get("name"),
        "verdict": verdict,
        "exit_criterion": p.get("exit_criterion"),
        "blockers": blockers,
        "blocker_count": len(blockers),
        "estimated_sessions": p.get("estimated_sessions"),
    }


def _eval_l5_audit(criteria: dict) -> Dict[str, Any]:
    """L5 placeholder audit: count L5 axioms; target zero unnamed."""
    cc = criteria.get("cross_cutting", {}).get("l5_audit", {})
    strat = _load_json(AXIOM_STRAT_PATH) or {}
    l5_count = sum(1 for a in strat.get("axioms", []) if a.get("level") == 5)
    target = cc.get("target_trust_weighted_average", 2.20)
    stats = strat.get("stats") or {}
    # Stratification stats use 'avg_trust_level' (older field) or 'trust_weighted_average' (newer)
    twa = stats.get("trust_weighted_average")
    if twa is None:
        twa = stats.get("avg_trust_level")
    blockers = []
    if l5_count > 0:
        blockers.append({
            "kind": "l5_count",
            "name": "unnamed_l5_placeholders",
            "count": l5_count,
        })
    if twa is not None and twa > target:
        blockers.append({
            "kind": "trust_score",
            "name": "trust_weighted_average",
            "current": twa,
            "target": target,
        })
    return {
        "verdict": "PASS" if not blockers else "BLOCKED",
        "l5_count": l5_count,
        "trust_weighted_average": twa,
        "target": target,
        "blockers": blockers,
    }


def _eval_mathlib_upstream(criteria: dict) -> Dict[str, Any]:
    cc = criteria.get("cross_cutting", {}).get("mathlib_upstream", {})
    ledger = _load_json(MATHLIB_CONTRIB_PATH) or {"entries": []}
    entries = ledger.get("entries") or []
    filed = [e for e in entries if e.get("status") in ("filed", "in-review", "merged")]
    blockers = []
    if len(filed) < 3:
        blockers.append({
            "kind": "pr_count",
            "name": "filed_pr_count",
            "current": len(filed),
            "target": 3,
        })
    return {
        "verdict": "PASS" if not blockers else "BLOCKED",
        "filed_pr_count": len(filed),
        "blockers": blockers,
    }


def _format_pillar_report(rep: Dict[str, Any]) -> str:
    lines = [f"=== {rep.get('name', rep['pillar'])} ===",
             f"Verdict: {rep['verdict']} ({rep['blocker_count']} blocker(s))",
             f"Exit criterion: {rep.get('exit_criterion','')}",
             ""]
    if rep["blockers"]:
        lines.append("Blockers:")
        for b in rep["blockers"]:
            line = f"  [{b['kind']}] {b['name']} — {b.get('reason', b.get('action', ''))}"
            if b.get("estimated_sessions"):
                line += f" (~{b['estimated_sessions']} sessions)"
            lines.append(line)
    return "\n".join(lines)


def cmd_pillar(name: str, as_json: bool) -> int:
    criteria = _load_criteria()
    rep = _eval_pillar(name, criteria)
    if as_json:
        print(json.dumps(rep, indent=2))
    else:
        print(_format_pillar_report(rep))
    return 0 if rep["verdict"] == "SHAPED" else 1


def cmd_what_blocks(name: str, as_json: bool) -> int:
    criteria = _load_criteria()
    rep = _eval_pillar(name, criteria)
    if as_json:
        print(json.dumps({"pillar": name, "blockers": rep["blockers"]}, indent=2))
    else:
        if not rep["blockers"]:
            print(f"{name}: no blockers — pillar is SHAPED.")
        else:
            print(f"{name}: {len(rep['blockers'])} blocker(s)")
            for b in rep["blockers"]:
                print(f"  [{b['kind']}] {b['name']}")
                if b.get("reason"):
                    print(f"     reason: {b['reason']}")
                if b.get("action"):
                    print(f"     action: {b['action']}")
    return 0 if not rep["blockers"] else 1


def cmd_version(version: str, as_json: bool) -> int:
    criteria = _load_criteria()
    if version != "4.0.0":
        sys.stderr.write(f"only --version 4.0.0 supported (got {version})\n")
        return 2
    pillars = criteria.get("pillars", {})
    pillar_reports = {k: _eval_pillar(k, criteria) for k in pillars}
    l5 = _eval_l5_audit(criteria)
    mathlib = _eval_mathlib_upstream(criteria)
    all_pass = (
        all(r["verdict"] == "SHAPED" for r in pillar_reports.values())
        and l5["verdict"] == "PASS"
        and mathlib["verdict"] == "PASS"
    )
    payload = {
        "version": version,
        "verdict": "RELEASE_READY" if all_pass else "BLOCKED",
        "pillars": pillar_reports,
        "l5_audit": l5,
        "mathlib_upstream": mathlib,
    }
    if as_json:
        print(json.dumps(payload, indent=2))
    else:
        print(f"=== Release v{version} audit ===")
        print(f"Verdict: {payload['verdict']}")
        print()
        for k, r in pillar_reports.items():
            sym = "OK" if r["verdict"] == "SHAPED" else "BLOCK"
            print(f"  [{sym}] {k:12s} — {r['blocker_count']} blocker(s)")
        sym_l5 = "OK" if l5["verdict"] == "PASS" else "BLOCK"
        print(f"  [{sym_l5}] L5 audit       — {l5['l5_count']} L5 axiom(s) / TWA {l5['trust_weighted_average']}")
        sym_ml = "OK" if mathlib["verdict"] == "PASS" else "BLOCK"
        print(f"  [{sym_ml}] mathlib upstream — {mathlib['filed_pr_count']} PR(s) filed")
    return 0 if all_pass else 1


def cmd_list(as_json: bool) -> int:
    criteria = _load_criteria()
    pillars = list(criteria.get("pillars", {}).keys())
    if as_json:
        print(json.dumps(pillars))
    else:
        for p in pillars:
            print(p)
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--pillar", metavar="NAME", help="Audit a single pillar")
    ap.add_argument("--what-blocks", metavar="NAME", help="List remaining blockers for a pillar")
    ap.add_argument("--version", metavar="SEMVER", help="Full release audit (only 4.0.0 supported)")
    ap.add_argument("--list", action="store_true", help="List pillar names")
    ap.add_argument("--json", action="store_true", help="Emit JSON")
    args = ap.parse_args()

    if args.list:
        return cmd_list(args.json)
    if args.pillar:
        return cmd_pillar(args.pillar, args.json)
    if args.what_blocks:
        return cmd_what_blocks(args.what_blocks, args.json)
    if args.version:
        return cmd_version(args.version, args.json)
    ap.print_help()
    return 0


if __name__ == "__main__":
    sys.exit(main())
