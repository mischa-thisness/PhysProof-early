#!/usr/bin/env python3
"""
rigor-summary.py — aggregate the nine rigor detectors into one artefact.

Reads each detector's own report dotfile, extracts a uniform
{critical, high, medium, low, informational, total, scope} row, and writes
`.rigor-suite.json`. `push-dashboard.sh` folds that into
`intelligence['rigor_suite']`, which the header's `rigor` pill and its
metric-report modal render.

WHY A SEPARATE AGGREGATOR, AND NOT A ROW IN THE HONESTY SELF-TEST

`scripts/test-honesty-detectors.py` answers "do the fraud detectors still
catch their planted frauds?" — a pass/fail regression gate on the FIVE
original honest-count detectors. This suite answers a different question:
"how much unaddressed rigor debt is currently visible?" Those are different
numbers with different good directions. Honesty self-test wants 5/5 forever;
the rigor suite wants its findings to go DOWN, and a rising denominator
(more detectors) is the good direction there too. Folding them together
would average a gate with a backlog.

The one number they share is fixture health: every rigor detector ships a
planted-fraud fixture with positives AND negative controls, and
`make rigor-selftest` runs all nine. `--check-selftests` re-runs them here so
the dashboard can show "9/9 fixtures pass" beside the finding counts —
a detector whose fixture fails is not evidence of anything.

HONESTY NOTE ON THE HEADLINE NUMBER

The total is a sum over heterogeneous detectors and is NOT a quality score.
`construction-tautology` reports 190 findings of which roughly half are
DISCLOSED (the project's honest idiom working as intended), while
`measurement-hygiene`'s 2 criticals are real data defects. Summing them
produces a number that moves for the wrong reasons. `--summary` therefore
leads with the severity split and the per-detector table, and the JSON keeps
`total_findings` next to `actionable` (critical + high only) so a consumer
cannot accidentally quote the inflated figure. The dashboard modal shows
actionable, not total.

Usage:
    python3 scripts/rigor-summary.py                 # human table
    python3 scripts/rigor-summary.py --summary       # one line
    python3 scripts/rigor-summary.py --json
    python3 scripts/rigor-summary.py --check-selftests
"""

import argparse
import json
import os
import subprocess
import sys
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPORT_PATH = os.path.join(PROJECT_DIR, ".rigor-suite.json")

# (key, label, script, report dotfile, family, what it asks)
DETECTORS = [
    ("dimensional-homogeneity", "Dimensional homogeneity",
     "detect-dimensional-inconsistency.py", ".dimensional-consistency-report.json",
     "physics", "Are units homogeneous, and do Measurement tags match reality?"),
    ("measurement-hygiene", "Measurement hygiene",
     "detect-measurement-hygiene.py", ".measurement-hygiene-report.json",
     "physics", "Is the experimental data metrologically coherent?"),
    ("empirical-slack", "Empirical discrimination",
     "detect-empirical-slack.py", ".empirical-slack-report.json",
     "physics", "How many decades of room did this test have before it failed?"),
    ("unfalsifiable-prediction", "Unfalsifiable prediction",
     "detect-unfalsifiable-prediction.py", ".unfalsifiable-prediction-report.json",
     "physics", "Could any experimental outcome trigger this falsifier?"),
    ("construction-tautology", "Construction tautology",
     "detect-construction-tautology.py", ".construction-tautology-report.json",
     "honesty", "Was the correspondence proved, or stipulated and read back?"),
    ("kernel-trust", "Kernel trust",
     "detect-kernel-trust-extension.py", ".kernel-trust-report.json",
     "honesty", "Machine-checked, or kernel-checked?"),
    ("conjunct-independence", "Conjunct independence",
     "detect-conjunct-dependence.py", ".conjunct-independence-report.json",
     "honesty", "Has an n-condition predicate earned its advertised arity?"),
    ("orphan-premise", "Orphan premise",
     "detect-orphan-premise.py", ".orphan-premise-report.json",
     "honesty", "Can anything in the corpus supply this hypothesis?"),
    ("phantom-enforcement", "Phantom enforcement",
     "detect-phantom-enforcement.py", ".phantom-enforcement-report.json",
     "honesty", 'Does "the type system enforces this" have a mechanism behind it?'),
]

SEVERITIES = ("critical", "high", "medium", "low", "informational")


def _iter_findings(obj, depth=0):
    """Yield every dict that looks like a finding, wherever it is nested.

    Detectors were written independently and put their findings under
    different keys (`findings`, `undisclosed`, `measurement_findings`, …).
    Rather than hardcode nine shapes — which would silently read zero the
    day one of them is renamed — walk the structure and take any dict
    carrying a `severity`.
    """
    if depth > 4:
        return
    if isinstance(obj, dict):
        if "severity" in obj and isinstance(obj.get("severity"), str):
            yield obj
            return
        for v in obj.values():
            yield from _iter_findings(v, depth + 1)
    elif isinstance(obj, list):
        for v in obj:
            yield from _iter_findings(v, depth + 1)


# Two detectors deliberately do NOT grade on the critical/high/… scale, and
# forcing them onto it would misrepresent their design:
#
#   empirical-slack        grades DISCRIMINATING / WEAK / NON_DISCRIMINATING /
#                          UNFALSIFIABLE_BY_WIDTH — a spectrum, not a defect
#                          severity. A WEAK claim is not a bug.
#   conjunct-independence  emits `evidence_strength` in {weak, moderate} and
#                          refuses on principle to assert dependence, so it has
#                          no "high" to report.
#
# Reading them through the severity walker returns 0, which would display as
# "this detector found nothing" — the exact silent-zero failure this file's
# docstring warns about. Each therefore gets an explicit adapter that reports
# its own vocabulary, and the row is tagged `scale: "native"` so the renderer
# shows a dash in the severity columns instead of a fabricated zero.

def _native_empirical_slack(data):
    prof = data.get("profile") or {}
    return {
        "count": len(data.get("findings") or []),
        "terms": dict(prof.get("counts") or {}),
        "median_approach_margin_decades": prof.get("median_approach_margin_decades"),
        "scored_claims": prof.get("scored_claims"),
        "note": "findings = claims flagged on the discrimination spectrum; "
                "see `profile` for the DISCRIMINATING/WEAK/NON_DISCRIMINATING split",
    }


def _native_conjunct_independence(data):
    preds = data.get("predicates") or []
    st = data.get("stats") or {}
    susp = [p for p in preds if p.get("suspicious_pairs")]
    return {
        "count": len(susp) + len(data.get("theorem_conjunctions") or [])
                 + len(data.get("instance_duplicates") or []),
        "terms": {
            "predicates_audited": st.get("predicates_with_arity_ge_3", len(preds)),
            "arity_earned": st.get("arity_earned", 0),
            "arity_partially_earned": st.get("arity_partially_earned", 0),
            "arity_unaudited": st.get("arity_unaudited", 0),
            "predicates_with_suspicious_pairs": len(susp),
            "theorem_conjunctions_flagged": len(data.get("theorem_conjunctions") or []),
            "instance_duplicates": len(data.get("instance_duplicates") or []),
        },
        "note": "evidence_strength is weak/moderate by design; this detector "
                "never asserts dependence, so it has no critical/high tier",
    }


NATIVE_ADAPTERS = {
    "empirical-slack": _native_empirical_slack,
    "conjunct-independence": _native_conjunct_independence,
}


def read_detector(key, label, script, report, family, asks):
    path = os.path.join(PROJECT_DIR, report)
    row = {
        "key": key, "label": label, "script": "scripts/" + script,
        "report": report, "family": family, "asks": asks,
        "present": False, "generated": None,
        "counts": {s: 0 for s in SEVERITIES},
        "total": 0, "actionable": 0, "scope": None,
        "scale": "native" if key in NATIVE_ADAPTERS else "severity",
        "native": None,
    }
    if not os.path.isfile(path):
        return row
    try:
        with open(path, "r", encoding="utf-8") as fh:
            data = json.load(fh)
    except (OSError, json.JSONDecodeError):
        return row
    row["present"] = True
    row["generated"] = data.get("generated")
    for f in _iter_findings(data):
        sev = f.get("severity")
        if sev in row["counts"]:
            row["counts"][sev] += 1
    if row["scale"] == "native":
        row["native"] = NATIVE_ADAPTERS[key](data)
        row["total"] = row["native"]["count"]
        row["actionable"] = 0        # no severity tier by design; never summed
    else:
        row["total"] = sum(row["counts"].values())
        row["actionable"] = row["counts"]["critical"] + row["counts"]["high"]
    stats = data.get("stats") or {}
    for k in ("files_scanned", "measurements_parsed", "proof_decls_scanned",
              "type_formers_found", "escape_sites", "theorems_scanned"):
        if k in stats:
            row["scope"] = {"metric": k, "value": stats[k]}
            break
    return row


def _input_freshness(rows):
    """Summarise how old this aggregate's INPUTS are.

    The aggregate re-reads nine detector dotfiles; it never re-runs the
    detectors. So `generated` on this file says only when the addition was
    performed, and a freshly-stamped aggregate can be a sum of months-old
    reports — the exact freshness illusion the 2026-09-07 dashboard audit was
    chasing elsewhere. Each row already carries its own `generated` and its
    `scope.files_scanned`; this rolls them up so a consumer can see the age
    without walking the rows, and so a stale input is visible on the pill's own
    payload rather than only to someone who goes looking.

    `files_scanned_min` against the live tree is the second tell: a detector
    that last ran over 342 files has never seen the 79 added since.
    """
    stamps = [r.get("generated") for r in rows if r.get("generated")]
    scanned = [
        r["scope"]["value"]
        for r in rows
        if isinstance(r.get("scope"), dict)
        and r["scope"].get("metric") == "files_scanned"
        and isinstance(r["scope"].get("value"), int)
    ]
    live_files = 0
    lean_root = os.path.join(PROJECT_DIR, "PhysProof")
    for _dirpath, _dirnames, filenames in os.walk(lean_root):
        live_files += sum(1 for f in filenames if f.endswith(".lean"))
    return {
        "oldest_generated": min(stamps) if stamps else None,
        "newest_generated": max(stamps) if stamps else None,
        "files_scanned_min": min(scanned) if scanned else None,
        "files_scanned_max": max(scanned) if scanned else None,
        "live_lean_files": live_files,
        "stale_detectors": sorted(
            r["key"]
            for r in rows
            if isinstance(r.get("scope"), dict)
            and r["scope"].get("metric") == "files_scanned"
            and isinstance(r["scope"].get("value"), int)
            and r["scope"]["value"] < live_files
        ),
        "note": ("`generated` on this file is when the nine reports were "
                 "ADDED UP, not when they were produced. Read "
                 "`oldest_generated` and `stale_detectors` before quoting the "
                 "headline: nothing in the session lifecycle re-runs the "
                 "detectors themselves (`make rigor` does)."),
    }


def run_selftests():
    results = {}
    for key, _lbl, script, _rep, _fam, _asks in DETECTORS:
        try:
            rc = subprocess.run(
                [sys.executable, os.path.join(PROJECT_DIR, "scripts", script),
                 "--self-test"],
                cwd=PROJECT_DIR, capture_output=True, timeout=300).returncode
        except (subprocess.TimeoutExpired, OSError):
            rc = 1
        results[key] = (rc == 0)
    return results


def main():
    ap = argparse.ArgumentParser(
        description="Aggregate the nine rigor detectors into .rigor-suite.json")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--check-selftests", action="store_true",
                    help="Re-run every detector's planted-fraud fixture")
    args = ap.parse_args()

    rows = [read_detector(*d) for d in DETECTORS]
    selftests = run_selftests() if args.check_selftests else {}

    totals = {s: sum(r["counts"][s] for r in rows) for s in SEVERITIES}

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "detectors": rows,
        "detector_count": len(rows),
        "reports_present": sum(1 for r in rows if r["present"]),
        "by_severity": totals,
        "total_findings": sum(totals.values()),
        "actionable": totals["critical"] + totals["high"],
        "families": {
            "physics": sum(r["actionable"] for r in rows if r["family"] == "physics"),
            "honesty": sum(r["actionable"] for r in rows if r["family"] == "honesty"),
        },
        "selftests": selftests,
        "selftests_passed": sum(1 for v in selftests.values() if v) if selftests else None,
        "selftests_total": len(selftests) if selftests else None,
        "native_scale_detectors": [r["key"] for r in rows if r["scale"] == "native"],
        "inputs": _input_freshness(rows),
        "caveat": ("total_findings sums heterogeneous detectors and is not a "
                   "quality score; `actionable` (critical + high) is the "
                   "number to read. See docs/RIGOR-DETECTORS.md."),
    }

    with open(REPORT_PATH, "w", encoding="utf-8") as fh:
        json.dump(report, fh, indent=2)

    if args.json:
        print(json.dumps(report, indent=2))
    elif args.summary:
        st = ""
        if selftests:
            st = f" · fixtures {report['selftests_passed']}/{report['selftests_total']}"
        print(f"Rigor suite: {report['actionable']} actionable "
              f"({totals['critical']} critical / {totals['high']} high) over "
              f"{report['detector_count']} detectors"
              f" · {report['total_findings']} findings total{st}")
    else:
        print("=" * 88)
        print("RIGOR SUITE")
        print("=" * 88)
        print(f"{'detector':26} {'fam':8} {'crit':>5} {'high':>5} {'med':>5} "
              f"{'low':>5} {'info':>5} {'total':>6}")
        print("-" * 88)
        for r in rows:
            c = r["counts"]
            miss = "" if r["present"] else "  (report missing — run its make target)"
            if r["scale"] == "native":
                print(f"{r['key']:26} {r['family']:8} "
                      f"{'—':>5} {'—':>5} {'—':>5} {'—':>5} {'—':>5} "
                      f"{r['total']:6}{miss}   [own scale]")
            else:
                print(f"{r['key']:26} {r['family']:8} {c['critical']:5} {c['high']:5} "
                      f"{c['medium']:5} {c['low']:5} {c['informational']:5} "
                      f"{r['total']:6}{miss}")
        print("-" * 88)
        print(f"{'TOTAL':26} {'':8} {totals['critical']:5} {totals['high']:5} "
              f"{totals['medium']:5} {totals['low']:5} "
              f"{totals['informational']:5} {report['total_findings']:6}")
        print(f"\nactionable (critical + high): {report['actionable']}"
              f"   physics {report['families']['physics']}"
              f" · honesty {report['families']['honesty']}")
        if selftests:
            bad = [k for k, v in selftests.items() if not v]
            print(f"fixtures: {report['selftests_passed']}/"
                  f"{report['selftests_total']} pass"
                  + (f"  FAILING: {', '.join(bad)}" if bad else ""))
        for r in rows:
            if r["scale"] == "native" and r["native"]:
                terms = " · ".join(f"{k} {v}" for k, v in r["native"]["terms"].items())
                print(f"\n  {r['key']} grades on its own scale — {terms}")
                print(f"      {r['native']['note']}")
        print(f"\n{report['caveat']}")
        print(f"report: .rigor-suite.json")
    return 0


if __name__ == "__main__":
    sys.exit(main())
