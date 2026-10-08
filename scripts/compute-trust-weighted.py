#!/usr/bin/env python3
"""
compute-trust-weighted.py — Trust-weighted "done" aggregate.

The headline `768 proved` collapses 683 genuine + 20 specified +
65 axiom-discharged into one number. They're not equally trustworthy.
This script joins `.proof-kind-summary.json` with `.axiom-discharge-report.json`
and `.axiom-stratification.json` to produce a trust-weighted aggregate
the dashboard can render alongside the raw count.

Weight schedule
---------------

| Bucket                               | Weight | Rationale                                      |
|--------------------------------------|--------|------------------------------------------------|
| Genuine                              |  1.00  | Proof does real mathematical work              |
| Vacuous                              |  0.00  | True/exfalso — no content                      |
| Specified (conditional-form)         |  0.30  | Useful reduction lemma; not standalone         |
| Axiom-discharged @ L0 (kernel)       |  1.00  | Lean kernel axiom; trusted                     |
| Axiom-discharged @ L1 (mathlib)      |  1.00  | Mathlib-proven; trusted                        |
| Axiom-discharged @ L2 (mathlib-debt) |  0.85  | Known math, principled gap                     |
| Axiom-discharged @ L3 (phys-stdrd)   |  0.60  | Well-established physics axiom                 |
| Axiom-discharged @ L4 (phys-ext)     |  0.40  | Less-established or construction axiom         |
| Axiom-discharged @ L5 (placeholder)  |  0.15  | Placeholder / vacuous-content axiom            |
| Axiom-discharged @ unknown level     |  0.40  | Default to L4 if level cannot be looked up     |

Output: `.trust-weighted.json` consumed by the dashboard's proof-kind
modal and the briefing composer.

Usage:
    python3 scripts/compute-trust-weighted.py             # human-readable
    python3 scripts/compute-trust-weighted.py --json      # machine-readable
    python3 scripts/compute-trust-weighted.py --summary   # one-line counts
"""

import argparse
import json
import os
import sys
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROOF_KIND_SUMMARY = os.path.join(PROJECT_DIR, ".proof-kind-summary.json")
AXIOM_DISCHARGE_REPORT = os.path.join(PROJECT_DIR, ".axiom-discharge-report.json")
CONCLUSION_DEFEQ_REPORT = os.path.join(PROJECT_DIR, ".conclusion-defeq-report.json")
AXIOM_STRATIFICATION = os.path.join(PROJECT_DIR, ".axiom-stratification.json")
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
REPORT_PATH = os.path.join(PROJECT_DIR, ".trust-weighted.json")


WEIGHTS = {
    "genuine": 1.00,
    "vacuous": 0.00,
    # s888 D3 (prop-2026-08-26-001): both excluded from the headline and
    # trust-weighted at 0 — a void warrant / an inhabitation-only close
    # carries no trust, exactly like vacuous.
    "warrant_empty": 0.00,
    "inhabitation_only": 0.00,
    "specified": 0.30,
    "axiom_discharged_default": 0.40,
    "axiom_discharged_by_level": {
        0: 1.00,
        1: 1.00,
        2: 0.85,
        3: 0.60,
        4: 0.40,
        5: 0.15,
        # Level 7 (Kernel-Refuted, s906): `False` is derivable from the axiom,
        # so a proof that discharges against it carries no warrant at all --
        # the same 0.00 that `warrant_empty` gets, and for the same reason.
        # Deliberately NOT the 0.40 `axiom_discharged_default`: a missing
        # weight would have made a refuted axiom look like an ordinary one.
        7: 0.00,
    },
}


def load_json(path, default=None):
    if not os.path.exists(path):
        return default if default is not None else {}
    with open(path, "r") as fh:
        return json.load(fh)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", action="store_true",
                    help="Print full report JSON to stdout.")
    ap.add_argument("--summary", action="store_true",
                    help="Print one-line counts only.")
    args = ap.parse_args()

    pk = load_json(PROOF_KIND_SUMMARY)
    ad = load_json(AXIOM_DISCHARGE_REPORT, {"findings": []})
    conclusion = load_json(CONCLUSION_DEFEQ_REPORT, {"findings": []})
    db = load_json(SORRY_DB)
    ax = load_json(AXIOM_STRATIFICATION, {"axioms": []})
    if not pk:
        print("ERROR: .proof-kind-summary.json missing — run `make proof-kind` first.",
              file=sys.stderr)
        return 2

    # Build axiom name → level map (include both full and short forms)
    axiom_level = {}
    for a in ax.get("axioms", []):
        axiom_level[a["name"]] = a["level"]
        if "." in a["name"]:
            axiom_level[a["name"].split(".")[-1]] = a["level"]

    # Weight the exact classified cohort, not the independent detector row set.
    # The classifier includes high-severity conclusion-defeq findings, excludes
    # stale/specified members, and preserves distinct same-name declarations.
    cohort = {}
    for entry in db.get("sorrys", []):
        if entry.get("kind") == "orphan" or entry.get("status") != "done":
            continue
        if entry.get("proof_kind") != "axiom_discharged":
            continue
        identity = (entry.get("file", ""), entry.get("decl_name") or entry.get("name", ""), entry.get("line"))
        cohort[identity] = entry
    expected = pk.get("counts", {}).get("axiom_discharged", 0)
    if len(cohort) != expected:
        raise ValueError(f"Trust cohort mismatch: {len(cohort)} classified members vs {expected} in proof-kind summary; refresh classification first")
    findings = {}
    for finding in ad.get("findings", []) + [f for f in conclusion.get("findings", []) if f.get("severity") == "high"]:
        identity = (finding.get("file", ""), finding.get("theorem", ""), finding.get("line"))
        findings.setdefault(identity, finding)

    # Unresolved references keep the existing default weight and are named in
    # the report. Never borrow an unrelated same-name declaration's finding.
    by_level = {}  # level → {count, weight, contribution}
    unknown_axioms = []
    discharged_count = 0
    matched_findings = 0
    for identity, entry in cohort.items():
        f = findings.get(identity, {})
        if f:
            matched_findings += 1
        ax_name = f.get("axiom", "")
        levels = []
        for name in ax_name.split("+"):
            level = axiom_level.get(name)
            if level is None and "." in name:
                level = axiom_level.get(name.split(".")[-1])
            levels.append(level)
        unresolved = None in levels
        # An unresolved part contributes the default as ONE candidate. It must
        # never raise a known refuted/placeholder part's lower trust weight.
        levels = [-1 if lv is None else lv for lv in levels]
        level = min(levels, key=lambda lv: WEIGHTS["axiom_discharged_by_level"].get(lv, WEIGHTS["axiom_discharged_default"]))
        # Look up the WEIGHT for this level — default to L4 if unknown
        if unresolved:
            unknown_axioms.append({"theorem": identity[1], "file": identity[0], "line": identity[2], "axiom": ax_name,
                                  "reason": "unresolved discharge reference" if f else "no exact detector finding"})
        by_level.setdefault(level, {"count": 0, "weight": None, "contribution": 0.0,
                                     "level_name": ""})
        by_level[level]["count"] += 1
        discharged_count += 1

    for level, info in by_level.items():
        if level == -1:
            info["weight"] = WEIGHTS["axiom_discharged_default"]
            info["level_name"] = "Unknown (defaulted to L4)"
        else:
            info["weight"] = WEIGHTS["axiom_discharged_by_level"].get(
                level, WEIGHTS["axiom_discharged_default"]
            )
            info["level_name"] = {
                0: "Lean Kernel",
                1: "Mathlib",
                2: "Mathlib Debt",
                3: "Physics Standard",
                4: "Physics Extended",
                5: "Placeholder",
                6: "Open Sorry",
                7: "Kernel-Refuted",
            }.get(level, f"Level {level}")
        info["contribution"] = round(info["count"] * info["weight"], 2)

    counts = pk.get("counts", {})
    bucket_results = {
        "genuine": {
            "count": counts.get("genuine", 0),
            "weight": WEIGHTS["genuine"],
            "contribution": round(counts.get("genuine", 0) * WEIGHTS["genuine"], 2),
        },
        "specified": {
            "count": counts.get("specified", 0),
            "weight": WEIGHTS["specified"],
            "contribution": round(counts.get("specified", 0) * WEIGHTS["specified"], 2),
        },
        "vacuous": {
            "count": counts.get("vacuous", 0),
            "weight": WEIGHTS["vacuous"],
            "contribution": 0.0,
        },
        "warrant_empty": {
            "count": counts.get("warrant_empty", 0),
            "weight": WEIGHTS["warrant_empty"],
            "contribution": 0.0,
        },
        "inhabitation_only": {
            "count": counts.get("inhabitation_only", 0),
            "weight": WEIGHTS["inhabitation_only"],
            "contribution": 0.0,
        },
        "axiom_discharged": {
            "count": counts.get("axiom_discharged", 0),
            "by_level": {str(k): v for k, v in sorted(by_level.items())},
            "total_contribution": round(
                sum(v["contribution"] for v in by_level.values()), 2
            ),
            "discharge_findings_total": matched_findings,
            "weighted_members": discharged_count,
        },
    }

    raw_done = pk.get("headline_done", 0)
    trust_weighted = round(
        bucket_results["genuine"]["contribution"]
        + bucket_results["specified"]["contribution"]
        + bucket_results["vacuous"]["contribution"]
        + bucket_results["warrant_empty"]["contribution"]
        + bucket_results["inhabitation_only"]["contribution"]
        + bucket_results["axiom_discharged"]["total_contribution"],
        2,
    )
    trust_ratio = round(trust_weighted / raw_done, 4) if raw_done > 0 else 0.0

    summary = {
        "generated": datetime.now(timezone.utc).isoformat(),
        # s920 R2: carried from .proof-kind-summary.json so the header can
        # disclose "(census stale)". Absent upstream ⇒ not current (a label
        # that cannot be established is never shown as current).
        "census_current": pk.get("census_current") is True,
        "census_generated": pk.get("census_generated"),
        "raw_headline_done": raw_done,
        "trust_weighted_done": trust_weighted,
        "trust_ratio": trust_ratio,
        "per_bucket": bucket_results,
        "weights_used": WEIGHTS,
        "unknown_axioms_for_discharge": unknown_axioms[:50],
        "unknown_axioms_count": len(unknown_axioms),
        "methodology": (
            "Weights are applied per-bucket using `.proof-kind-summary.json` "
            "for genuine/specified/vacuous and the exact deduplicated classified "
            "sorry-db cohort for axiom-discharged. Direct and high-severity "
            "conclusion-defeq findings join by file/name/line; unresolved references "
            "receive the existing default weight and are disclosed. Resolved axiom "
            "chains use the least-trusted referenced axiom's existing weight. The total is "
            "the sum of contributions: count × weight per bucket. The trust "
            "ratio is trust_weighted_done / raw_headline_done — a value below "
            "1 indicates the kernel-honest count overstates trust because "
            "some 'done' entries lean on placeholder or extended physics "
            "axioms whose epistemological status is weaker than a Mathlib "
            "lemma."
        ),
    }

    with open(REPORT_PATH, "w") as fh:
        json.dump(summary, fh, indent=2)

    if args.json:
        print(json.dumps(summary, indent=2))
        return 0
    if args.summary:
        print(
            f"raw_done={raw_done}  trust_weighted={trust_weighted}  "
            f"ratio={trust_ratio:.3f}"
        )
        return 0

    print("=" * 70)
    print(f"TRUST-WEIGHTED 'DONE' AGGREGATE")
    print("=" * 70)
    print()
    print(f"  Raw headline done:   {raw_done}")
    print(f"  Trust-weighted:      {trust_weighted}")
    print(f"  Trust ratio:         {trust_ratio:.3f}")
    print()
    print("─" * 70)
    print("PER-BUCKET CONTRIBUTION")
    print("─" * 70)
    for name, info in [
        ("Genuine", bucket_results["genuine"]),
        ("Specified", bucket_results["specified"]),
        ("Vacuous", bucket_results["vacuous"]),
    ]:
        print(f"  {name:<20} count={info['count']:<5} weight={info['weight']:.2f}"
              f"   contribution={info['contribution']}")
    ad_info = bucket_results["axiom_discharged"]
    print(f"  Axiom-discharged     count={ad_info['count']:<5} "
          f"contribution={ad_info['total_contribution']}")
    for level_str, lvinfo in sorted(ad_info["by_level"].items(),
                                     key=lambda kv: int(kv[0])):
        print(f"      L{level_str} {lvinfo['level_name']:<22} "
              f"count={lvinfo['count']:<3} weight={lvinfo['weight']:.2f}"
              f"   contribution={lvinfo['contribution']}")
    print()
    if unknown_axioms:
        print(f"  Unknown axioms (defaulted to L4 weight): {len(unknown_axioms)}")
    print()
    print("=" * 70)
    print(f"Report: {os.path.relpath(REPORT_PATH, PROJECT_DIR)}")

    return 0


if __name__ == "__main__":
    sys.exit(main())
