#!/usr/bin/env python3
"""
regime-detect.py — Classify the session's working regime.

PhysProof's briefing was designed for PROOF regime (attackable sorrys exist,
ready pool populated). At session 307 the project exited that regime and
the autonomous loop kept iterating because no signal told it "loop mode
no longer fits the remaining work." (The session-307 incident is sometimes
described as "under-scoping at 6 % budget" — but the budget figure is
incidental; the under-scoping was about *content*, not capacity.)

The 5h rate-limit window's "remaining minutes" is a reset countdown, not
a measure of work capacity, and never enters the LAND classifier — only
content signals (attackable pool, housekeeping signals, zero-commit
streak) do.

This detector classifies each new session into one of three regimes and
emits a single-line capsule plus a JSON artefact that the briefing composer,
session-loop, and dashboard can consume:

  PROOF        — ≥ 1 attackable sorry (from _sorry_classify). Normal
                 autonomous-loop mode. Effort Protocol applies.

  HOUSEKEEPING — 0 attackable sorrys AND ≥ 1 pending non-proof signal:
                 benchmark domain gap (< 20 experiments), doc drift,
                 SVG validator warnings, open-question items in
                 Claude.Nature.md carry-forward. Smaller arc shape
                 (housekeeping commits, not proof progress).

  LAND         — 0 attackable sorrys AND no HOUSEKEEPING signals AND
                 either (a) every remaining sorry is permanent-by-design
                 or fatigued-Mathlib-blocker, or (b) three consecutive
                 iterations of the current loop have closed with
                 0 commits.

                 SESSION-397 CHARTER POLICY: LAND is now informational.
                 The autonomous loop continues regardless — PhysProof
                 commits to building all Yang-Mills mathematics in-house
                 (docs/YANG-MILLS-CONSTRUCTION.md), and the charter's
                 32-axiom L2 build queue + 15 construction layers are
                 always non-empty. When LAND fires, the iteration's
                 task is to pick from `make build-queue` rather than
                 halt. The only programmatic loop-stops are now:
                 regime_error (fail-closed), SVG smoke gate, rate-limit
                 retry exhaustion, and explicit `make loop-end`.
                 Window time never figures in this verdict.

Outputs (stdout, when run without flags):
  A single-line summary suitable for the briefing's BRIEF tier.

With --json:
  A machine-readable `.regime.json` payload plus exit code:
    0 = PROOF, 1 = HOUSEKEEPING, 2 = LAND, 3 = regime_error
  On regime_error (a .sorry-db that EXISTS but cannot be parsed — e.g. a
  truncated concurrent write) the payload goes to stderr and stdout stays
  EMPTY, so session-loop.sh's check_regime trips its existing empty-output
  fail-closed stop instead of reading a confident-looking PROOF verdict.
  A missing .sorry-db still defaults to PROOF (fresh-clone tolerance).

With --loop-gate:
  Exits 0 in all classified regimes (PROOF, HOUSEKEEPING, LAND).
  Exits 1 only on regime_error (fail-closed). The s397 charter policy
  removed the LAND-halts-loop semantics; LAND now redirects the
  iteration to charter build-queue work rather than halting. The flag
  is preserved for tooling continuity.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional

PROJECT_DIR = Path(__file__).resolve().parent.parent
ACTIVE_PILLAR_PATH = PROJECT_DIR / ".active-pillar"

sys.path.insert(0, str(PROJECT_DIR / "scripts"))
from _sorry_classify import classify, is_fatigued_blocker, is_permanent  # noqa: E402

BENCHMARK_DOMAIN_FLOOR = 20  # experiments per non-`other` domain for domain balance


def _read_active_pillar() -> Optional[str]:
    """Return the active pillar name from `.active-pillar`, if present.

    Session 340 introduced `--pillar-active` mode for the all-pillars-shaped
    campaign. When `.active-pillar` exists and the named pillar has open
    blockers per release-audit.py, regime is forced to PROOF (campaign work
    overrides the default LAND verdict that the empty attackable-sorry
    pool would otherwise produce). Without `.active-pillar`, behaviour is
    unchanged from session 308.
    """
    if not ACTIVE_PILLAR_PATH.exists():
        return None
    try:
        name = ACTIVE_PILLAR_PATH.read_text(encoding="utf-8").strip()
    except Exception:
        return None
    return name or None


def _pillar_blocker_count(pillar: str) -> Optional[int]:
    """Count remaining blockers for a pillar via release-audit.py.

    Returns None if the audit script can't be invoked (treat as no override).
    """
    script = PROJECT_DIR / "scripts" / "release-audit.py"
    if not script.exists():
        return None
    import subprocess
    try:
        r = subprocess.run(
            ["python3", str(script), "--what-blocks", pillar, "--json"],
            cwd=str(PROJECT_DIR), capture_output=True, text=True,
            timeout=30, check=False,
        )
        if r.returncode not in (0, 1):  # 0 = shaped, 1 = blocked, 2+ = error
            return None
        payload = json.loads(r.stdout or "{}")
        if not isinstance(payload, dict) or payload.get("pillar") != pillar or not isinstance(payload.get("blockers"), list):
            return None
        blockers = payload["blockers"]
        if bool(blockers) != (r.returncode == 1):
            return None
        return len(blockers)
    except Exception:
        return None


class CorruptSorryDB(Exception):
    """`.sorry-db` exists but cannot be parsed (e.g. truncated by a
    concurrent writer). Distinct from the file simply being absent: a
    corrupt db must produce the fail-closed `regime_error` verdict, not a
    confident-looking default-PROOF classification."""


def _load_sorry_db() -> Optional[dict]:
    p = PROJECT_DIR / ".sorry-db"
    if not p.exists():
        return None
    try:
        data = json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception as exc:
        raise CorruptSorryDB(f".sorry-db unparseable: {exc}") from exc
    if not isinstance(data, dict):
        raise CorruptSorryDB(".sorry-db parsed but is not a JSON object")
    entries = data.get("sorrys")
    if not isinstance(entries, list):
        raise CorruptSorryDB(".sorry-db must contain a sorrys array")
    for index, entry in enumerate(entries):
        if not isinstance(entry, dict):
            raise CorruptSorryDB(f".sorry-db sorrys[{index}] must be an object")
        if not isinstance(entry.get("status"), str):
            raise CorruptSorryDB(f".sorry-db sorrys[{index}] has no valid status")
        tags = entry.get("tags")
        if tags is not None and (not isinstance(tags, list) or
                                 any(not isinstance(tag, str) for tag in tags)):
            raise CorruptSorryDB(f".sorry-db sorrys[{index}] tags must be a string array")
    return data


def _classify_sorrys(db: dict) -> Dict[str, List[dict]]:
    # Buckets must mirror _sorry_classify.classify() return values.
    # statement_finding added s348 iter 6; orphaned added s888 (it existed in
    # the classifier since s887, and the fall-through below was silently
    # counting the orphan record as attackable — the exact routing the s887
    # reform removed).
    out = {"attackable": [], "fatigued_blocker": [], "permanent": [],
           "statement_finding": [], "orphaned": []}
    for s in db.get("sorrys", []):
        if s.get("status") == "done":
            continue
        cls = classify(s)
        if cls in out:
            out[cls].append(s)
        else:
            # Future classifier additions: put in attackable as a safe default.
            out["attackable"].append(s)
    return out


def _domain_gaps() -> List[str]:
    """Return domain names below the experiment-per-domain floor."""
    p = PROJECT_DIR / "data" / "experiment-benchmark.json"
    if not p.exists():
        return []
    try:
        data = json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return []
    entries = data.get("experiments") if isinstance(data, dict) else data
    if not isinstance(entries, list):
        return []
    counts: Dict[str, int] = {}
    for e in entries:
        if not isinstance(e, dict):
            continue
        d = e.get("domain") or e.get("category")
        if d and d != "other":
            counts[d] = counts.get(d, 0) + 1
    return sorted(d for d, c in counts.items() if c < BENCHMARK_DOMAIN_FLOOR)


def _doc_freshness_has_issues() -> bool:
    """Run check-doc-freshness.py --summary; treat non-zero exit OR 'drift'
    mentions in stdout as housekeeping signal. Best-effort — missing script
    returns False rather than raising."""
    script = PROJECT_DIR / "scripts" / "check-doc-freshness.py"
    if not script.exists():
        return False
    import subprocess
    try:
        r = subprocess.run(
            ["python3", str(script), "--summary"],
            cwd=str(PROJECT_DIR), capture_output=True, text=True,
            timeout=30, check=False,
        )
        if r.returncode != 0:
            return True
        out = (r.stdout or "").lower()
        return "drift" in out or "stale" in out or "mismatch" in out
    except Exception:
        return False


def _glossary_coverage_signal() -> Optional[str]:
    """Run check-glossary-coverage.py --summary; return the summary line when
    it reports structural/concept coverage findings or a pending source-review,
    new-module/manual or changelog advisory, else None.
    Best-effort — a missing script returns None rather than raising."""
    script = PROJECT_DIR / "scripts" / "check-glossary-coverage.py"
    if not script.exists():
        return None
    import subprocess
    try:
        r = subprocess.run(
            ["python3", str(script), "--summary"],
            cwd=str(PROJECT_DIR), capture_output=True, text=True,
            timeout=30, check=False,
        )
        out = (r.stdout or "").strip()
        low = out.lower()
        if "gap" in low or "drift" in low:
            return out
        return None
    except Exception:
        return None


def _loop_consecutive_zero_commits() -> int:
    """Parse `.session-loop-state.json` + recent activity.log for the count of
    consecutive iterations that produced zero commits. Heuristic; may return
    0 if state is unavailable."""
    state = PROJECT_DIR / ".session-loop-state.json"
    if not state.exists():
        return 0
    try:
        js = json.loads(state.read_text(encoding="utf-8"))
    except Exception:
        return 0
    value = js.get("consecutive_zero_commit_iters") if isinstance(js, dict) else None
    return value if type(value) is int and value >= 0 else 0


def detect() -> dict:
    try:
        db = _load_sorry_db()
    except CorruptSorryDB as exc:
        # Fail CLOSED: the documented regime_error loop-stop. A truncated
        # .sorry-db must stop the autonomous loop, not silently classify
        # PROOF with full confidence in garbage data.
        return {
            "regime": "regime_error",
            "confidence": "high",
            "reason": f"{exc} — fail-closed; rerun `make scan` and re-check",
            "attackable": None,
            "fatigued": None,
            "permanent": None,
            "housekeeping_signals": [],
        }
    if db is None:
        return {
            "regime": "PROOF",
            "confidence": "low",
            "reason": ".sorry-db missing — defaulting to PROOF",
            "attackable": None,
            "fatigued": None,
            "permanent": None,
            "housekeeping_signals": [],
        }

    buckets = _classify_sorrys(db)
    attackable = len(buckets["attackable"])
    fatigued = len(buckets["fatigued_blocker"])
    permanent = len(buckets["permanent"])

    housekeeping_signals: List[str] = []

    domain_gaps = _domain_gaps()
    if domain_gaps:
        housekeeping_signals.append(
            f"benchmark domain gap: {', '.join(domain_gaps)} < {BENCHMARK_DOMAIN_FLOOR} experiments"
        )

    if _doc_freshness_has_issues():
        housekeeping_signals.append(
            "doc freshness: check-doc-freshness.py reports drift / stale references"
        )

    glossary_signal = _glossary_coverage_signal()
    if glossary_signal:
        housekeeping_signals.append(glossary_signal)

    zero_commit_streak = _loop_consecutive_zero_commits()

    # Pillar-active campaign override (session 340).
    # When `.active-pillar` exists and the active pillar has open blockers,
    # regime is forced to PROOF — the campaign work overrides the default
    # LAND verdict that an empty attackable-sorry pool would produce.
    active_pillar = _read_active_pillar()
    pillar_blockers = _pillar_blocker_count(active_pillar) if active_pillar else None

    # Regime decision tree
    if active_pillar and pillar_blockers and pillar_blockers > 0:
        regime = "PROOF"
        reason = (f"all-pillars-shaped campaign: pillar={active_pillar} "
                  f"has {pillar_blockers} blocker(s); see release-audit.py "
                  f"--what-blocks {active_pillar}")
        confidence = "high"
    elif attackable > 0:
        regime = "PROOF"
        reason = f"{attackable} attackable sorry(s) available"
        confidence = "high" if attackable >= 3 else "medium"
    elif housekeeping_signals:
        regime = "HOUSEKEEPING"
        reason = "; ".join(housekeeping_signals)
        confidence = "medium"
    else:
        regime = "LAND"
        confidence = "high"
        if zero_commit_streak >= 3:
            reason = (f"{zero_commit_streak} consecutive zero-commit iterations — "
                      "loop is padding on classic targets; per s397 charter, "
                      "iteration redirects to charter build queue (`make build-queue`)")
        elif fatigued + permanent > 0 and attackable == 0:
            reason = (f"no attackable sorrys; {permanent} permanent, {fatigued} fatigued; "
                      "no housekeeping signals — per s397 charter, iteration redirects "
                      "to charter build queue (`make build-queue`)")
        else:
            reason = ("no attackable sorrys, no housekeeping signals, no new proof pool — "
                      "per s397 charter, iteration redirects to charter build queue "
                      "(`make build-queue`)")

    statement_finding = len(buckets.get("statement_finding", []))
    return {
        "regime": regime,
        "confidence": confidence,
        "reason": reason,
        "attackable": attackable,
        "fatigued": fatigued,
        "permanent": permanent,
        "statement_finding": statement_finding,
        "housekeeping_signals": housekeeping_signals,
        "zero_commit_streak": zero_commit_streak,
        "active_pillar": active_pillar,
        "pillar_blockers": pillar_blockers,
    }


REGIME_EXIT_CODE = {"PROOF": 0, "HOUSEKEEPING": 1, "LAND": 2, "regime_error": 3}


def format_capsule(data: dict) -> str:
    r = data["regime"]
    # s711: the class metric was labeled 'fatigued=' while the statement-triage
    # table uses 'FATIGUED' for a DIFFERENT measure (2+ failed attempts) — one
    # briefing showed fatigued=0 and FATIGUED 11 for the same pool. Label the
    # class by what it is (tagged mathlib-blocker + stuck) and say so.
    counts_parts = [
        f"attackable={data.get('attackable','?')}",
        f"fatigued_blocker={data.get('fatigued','?')} (class: tagged mathlib-blocker + stuck — distinct from the triage FATIGUED attempt-count verdict)",
        f"permanent={data.get('permanent','?')}",
    ]
    sf = data.get("statement_finding")
    if sf is not None and sf > 0:
        counts_parts.insert(1, f"statement_finding={sf}")
    counts = " · ".join(counts_parts)
    hk = data.get("housekeeping_signals") or []

    lines = [
        f"**Regime: {r}**  —  {data.get('reason','')}",
        "",
        f"Sorry classes — {counts}",
    ]
    active_pillar = data.get("active_pillar")
    pillar_blockers = data.get("pillar_blockers")
    if active_pillar:
        lines.append("")
        if pillar_blockers and pillar_blockers > 0:
            lines.append(
                f"All-pillars-shaped campaign — active pillar: **{active_pillar}** "
                f"({pillar_blockers} blocker(s); run `python3 scripts/release-audit.py "
                f"--what-blocks {active_pillar}` for the list)"
            )
        elif pillar_blockers == 0:
            lines.append(
                f"All-pillars-shaped campaign — active pillar: **{active_pillar}** "
                f"is SHAPED. Phase transition: edit `.active-pillar` to next pillar."
            )
        else:
            lines.append(
                f"All-pillars-shaped campaign — active pillar: **{active_pillar}** "
                f"(audit unavailable; falling back to default regime detection)"
            )
    if hk:
        lines.append("")
        lines.append("Housekeeping signals detected:")
        for h in hk:
            lines.append(f"- {h}")

    lines.append("")
    if r == "regime_error":
        lines.append(
            "**Action.** Fail-closed: the regime could not be classified "
            "(.sorry-db is corrupt/unparseable). Rerun `make scan` and re-check "
            "before trusting any regime verdict; do NOT continue the loop on "
            "this iteration."
        )
    elif r == "PROOF":
        action = (
            "**Action.** Normal autonomous-loop behaviour: pick an attackable target, "
            "apply the Effort Protocol. Token spend on a target is governed by per-target "
            "quotas (TRIVIAL/EASY/MEDIUM/HARD/CLAY), not by the 5h reset countdown. "
            "Landing before exhausting the attackable pool is under-scoping."
        )
        # Name the most-neglected target so PROOF mode is a concrete pickup, not
        # a vague "pick something" (audit 2026-06-18, R2). Never-give-up: the
        # target frozen longest since a REAL attempt is the default next move.
        try:
            import json as _json, subprocess as _sp
            rot = _sp.run(["python3", str(PROJECT_DIR / "scripts" / "effort-rot.py"), "--json"],
                          cwd=str(PROJECT_DIR), capture_output=True, text=True,
                          timeout=15, check=False).stdout
            tgts = (_json.loads(rot) or {}).get("targets", []) if rot.strip() else []
            if tgts:
                t = tgts[0]
                stale = ("NEVER genuinely attempted" if t["sessions_since_real"] is None
                         else f"{t['sessions_since_real']} sessions since a real attempt")
                action += (f" **Default pickup (most neglected): `{t['name']}`** "
                           f"({t['file']}:{t['line']} — {stale}, {t['real_attempts']} real "
                           f"attempts vs floor {t['under_floor'] + t['real_attempts']}). "
                           f"Try a GENUINE proof attempt (brute sweep / AXLE / decomposition), "
                           f"not another `verification:` reclassification.")
        except Exception:
            pass
        lines.append(action)
    elif r == "HOUSEKEEPING":
        lines.append(
            "**Action.** No attackable proofs, but there is structural non-proof work "
            "available. Expected arc shape is smaller than PROOF mode (a few "
            "commits, not dozens). Landing at a natural seam is honest — don't pad "
            "past the signal. Consult `docs/LAND-CRITERIA.md` for the size-floor rule."
        )
    else:  # LAND
        lines.append(
            "**Action.** Per s397 charter, LAND is informational. The autonomous "
            "loop continues; the iteration's task is to pick from `make build-queue` "
            "(charter §3 priority order; live counts via `make build-queue`). "
            "Real loop-stop signals are content-agnostic (rate-limit hit, fail-closed "
            "regime_error, SVG smoke gate failure) or user-driven (`make loop-end`). "
            "Consult `docs/YANG-MILLS-CONSTRUCTION.md` and `docs/LAND-CRITERIA.md`."
        )
    return "\n".join(lines)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--json", action="store_true",
                    help="Emit JSON to stdout instead of markdown capsule")
    ap.add_argument("--loop-gate", action="store_true",
                    help="Exit 0 in all classified regimes (PROOF / HOUSEKEEPING / "
                         "LAND); 1 only on regime_error (fail-closed). Per s397 "
                         "charter, LAND no longer halts the loop.")
    ap.add_argument("--write-json", metavar="PATH", default=None,
                    help="Write JSON payload to PATH (e.g. .regime.json)")
    ap.add_argument("--capsule", action="store_true",
                    help="Force markdown capsule output (default behaviour)")
    args = ap.parse_args()

    data = detect()

    if args.write_json:
        try:
            from _atomic_json import write_json
            write_json(args.write_json, data, trailing_newline=True)
        except Exception as exc:
            print(f"_(write-json failed: {exc})_", file=sys.stderr)
            return 1 if args.loop_gate else 3

    if args.loop_gate:
        # s397 charter: LAND no longer halts the loop. All three classified
        # regimes return 0; only regime_error returns 1 (fail-closed) — a
        # corrupt .sorry-db now genuinely reaches this branch instead of
        # being silently classified PROOF.
        if data["regime"] not in ("PROOF", "HOUSEKEEPING", "LAND"):
            print(f"regime-detect: regime_error — {data.get('reason', '')}",
                  file=sys.stderr)
            return 1
        return 0

    if args.json:
        if data["regime"] == "regime_error":
            # Empty stdout ON PURPOSE: session-loop.sh's check_regime treats
            # empty --json output as the fail-closed regime_error stop. A
            # payload on stdout would read as a classified verdict and let
            # the loop continue on garbage data.
            print(f"regime-detect: regime_error — {data.get('reason', '')}",
                  file=sys.stderr)
            print(json.dumps(data, indent=2), file=sys.stderr)
            return REGIME_EXIT_CODE["regime_error"]
        print(json.dumps(data, indent=2))
    else:
        print(format_capsule(data))

    return REGIME_EXIT_CODE.get(data["regime"], 3)


if __name__ == "__main__":
    sys.exit(main())
