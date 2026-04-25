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
                 0 commits. LAND is the explicit "landing is honest"
                 regime; session-loop.sh terminates rather than cycle
                 another iteration. Window time never figures in this verdict.

Outputs (stdout, when run without flags):
  A single-line summary suitable for the briefing's BRIEF tier.

With --json:
  A machine-readable `.regime.json` payload plus exit code:
    0 = PROOF, 1 = HOUSEKEEPING, 2 = LAND

With --loop-gate:
  Exits 0 if the autonomous loop should continue (PROOF or HOUSEKEEPING),
  exits 1 if it should stop (LAND).
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional

PROJECT_DIR = Path(__file__).resolve().parent.parent

sys.path.insert(0, str(PROJECT_DIR / "scripts"))
from _sorry_classify import classify, is_fatigued_blocker, is_permanent  # noqa: E402

BENCHMARK_DOMAIN_FLOOR = 20  # experiments per non-`other` domain for domain balance


def _load_sorry_db() -> Optional[dict]:
    p = PROJECT_DIR / ".sorry-db"
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def _classify_sorrys(db: dict) -> Dict[str, List[dict]]:
    out = {"attackable": [], "fatigued_blocker": [], "permanent": []}
    for s in db.get("sorrys", []):
        if s.get("status") == "done":
            continue
        out[classify(s)].append(s)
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
    return int(js.get("consecutive_zero_commit_iters") or 0)


def detect() -> dict:
    db = _load_sorry_db()
    if not db:
        return {
            "regime": "PROOF",
            "confidence": "low",
            "reason": ".sorry-db unavailable — defaulting to PROOF",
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

    zero_commit_streak = _loop_consecutive_zero_commits()

    # Regime decision tree
    if attackable > 0:
        regime = "PROOF"
        reason = f"{attackable} attackable sorry(s) available"
        confidence = "high" if attackable >= 3 else "medium"
    elif housekeeping_signals and zero_commit_streak < 3:
        regime = "HOUSEKEEPING"
        reason = "; ".join(housekeeping_signals)
        confidence = "medium"
    else:
        regime = "LAND"
        confidence = "high"
        if zero_commit_streak >= 3:
            reason = (f"{zero_commit_streak} consecutive zero-commit iterations — "
                      "loop is padding, land rather than continue")
        elif fatigued + permanent > 0 and attackable == 0:
            reason = (f"no attackable sorrys; {permanent} permanent, {fatigued} fatigued; "
                      "no housekeeping signals detected")
        else:
            reason = "no attackable sorrys, no housekeeping signals, no new proof pool"

    return {
        "regime": regime,
        "confidence": confidence,
        "reason": reason,
        "attackable": attackable,
        "fatigued": fatigued,
        "permanent": permanent,
        "housekeeping_signals": housekeeping_signals,
        "zero_commit_streak": zero_commit_streak,
    }


REGIME_EXIT_CODE = {"PROOF": 0, "HOUSEKEEPING": 1, "LAND": 2}


def format_capsule(data: dict) -> str:
    r = data["regime"]
    counts = (
        f"attackable={data.get('attackable','?')} · "
        f"fatigued={data.get('fatigued','?')} · "
        f"permanent={data.get('permanent','?')}"
    )
    hk = data.get("housekeeping_signals") or []

    lines = [
        f"**Regime: {r}**  —  {data.get('reason','')}",
        "",
        f"Sorry classes — {counts}",
    ]
    if hk:
        lines.append("")
        lines.append("Housekeeping signals detected:")
        for h in hk:
            lines.append(f"- {h}")

    lines.append("")
    if r == "PROOF":
        lines.append(
            "**Action.** Normal autonomous-loop behaviour: pick an attackable target, "
            "apply the Effort Protocol. Token spend on a target is governed by per-target "
            "quotas (TRIVIAL/EASY/MEDIUM/HARD/CLAY), not by the 5h reset countdown. "
            "Landing before exhausting the attackable pool is under-scoping."
        )
    elif r == "HOUSEKEEPING":
        lines.append(
            "**Action.** No attackable proofs, but there is structural non-proof work "
            "available. Expected arc shape is smaller than PROOF mode (a few "
            "commits, not dozens). Landing at a natural seam is honest — don't pad "
            "past the signal. Consult `docs/LAND-CRITERIA.md` for the size-floor rule."
        )
    else:  # LAND
        lines.append(
            "**Action.** Landing this session is honest, not under-scoping. The "
            "autonomous loop should terminate rather than cycle another iteration: "
            "there is no attackable proof work and no detected housekeeping signal. "
            "Escalate to user context (heartbeat directive, user-provided plan) or "
            "end the session. Consult `docs/LAND-CRITERIA.md` for the full rule."
        )
    return "\n".join(lines)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0].strip())
    ap.add_argument("--json", action="store_true",
                    help="Emit JSON to stdout instead of markdown capsule")
    ap.add_argument("--loop-gate", action="store_true",
                    help="Exit 0 if loop should continue (PROOF / HOUSEKEEPING), "
                         "1 if it should stop (LAND)")
    ap.add_argument("--write-json", metavar="PATH", default=None,
                    help="Write JSON payload to PATH (e.g. .regime.json)")
    ap.add_argument("--capsule", action="store_true",
                    help="Force markdown capsule output (default behaviour)")
    args = ap.parse_args()

    data = detect()

    if args.write_json:
        try:
            Path(args.write_json).write_text(json.dumps(data, indent=2), encoding="utf-8")
        except Exception as exc:
            print(f"_(write-json failed: {exc})_", file=sys.stderr)

    if args.loop_gate:
        return 0 if data["regime"] in ("PROOF", "HOUSEKEEPING") else 1

    if args.json:
        print(json.dumps(data, indent=2))
    else:
        print(format_capsule(data))

    return REGIME_EXIT_CODE.get(data["regime"], 0)


if __name__ == "__main__":
    sys.exit(main())
