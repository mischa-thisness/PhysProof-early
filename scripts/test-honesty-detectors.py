#!/usr/bin/env python3
"""
test-honesty-detectors.py — Adversarial self-test of the honesty machinery.

Runs each of the five honesty detectors against the planted-fraud corpus
in `tests/honesty-fraud-corpus/` and asserts that each detector flags
the fraud it is supposed to catch — and only that.

This is the gate that protects every other honesty claim. If a detector
silently regresses tomorrow (e.g. a regex stops matching `by exfalso`),
this test fails today, before the regression can let new fraud through
the silent-findings count.

Usage:
    python3 scripts/test-honesty-detectors.py            # human-readable
    python3 scripts/test-honesty-detectors.py --json     # machine-readable
    python3 scripts/test-honesty-detectors.py --quiet    # exit code only

Output: writes `.honesty-self-test.json` with pass/fail per detector,
last-run timestamp, and per-fixture detection counts. The dashboard
reads this file and renders a "honesty machinery health" panel.

Exit code 0 if every fixture is correctly classified, 1 otherwise.
"""

import argparse
import json
import os
import subprocess
import sys
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORPUS_DIR = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus")
REPORT_PATH = os.path.join(PROJECT_DIR, ".honesty-self-test.json")


# -----------------------------------------------------------------------------
# Manifest: per-detector expected fraud + clean controls.
#
# `expected_positive` — names that MUST appear in the report.
# `expected_negative` — names that MUST NOT appear (negative controls).
# `extract_names`     — given the detector's JSON output, return the set of
#                        flagged declaration names.
# -----------------------------------------------------------------------------

def names_from_conditional_form(report):
    cf = {e["name"] for e in report.get("conditional_form", [])}
    cf |= {e["name"] for e in report.get("tautological", [])}
    return cf


def names_from_axiom_discharge(report):
    return {e["theorem"] for e in report.get("findings", [])}


def names_from_exfalso_vacuous(report):
    return {e["name"] for e in report.get("findings", [])}


def severities_from_exfalso_vacuous(report):
    """{name: severity} — classify-proof-kind's `vacuous` bucket is built from
    ONLY exfalso findings with severity=='high', so a high->low regression must
    fail this test even though the name is still flagged. (audit 2026-06-16, #5)"""
    return {e["name"]: e.get("severity") for e in report.get("findings", [])}


def names_from_vacuous(report):
    return {f["decl_name"] for f in report.get("findings", [])}


def names_from_unused_hypothesis(report):
    return {e["name"] for e in report.get("findings", [])}


def names_from_totalised_axiom(report):
    return {e["axiom"] for e in report.get("findings", [])}


def names_from_tautology(report):
    return {f["decl_name"] for f in report.get("findings", [])}


CORPUS_MANIFEST = [
    {
        "detector": "conditional-form",
        "script": "detect-conditional-form.py",
        "extract_names": names_from_conditional_form,
        "expected_positive": [
            "fraud_qft_existence",
            "fraud_four_tuple_existence",
            "fraud_private_conditional",
            "fraud_lemma_conditional",
        ],
        "expected_negative": [
            "clean_constant_witness",
            "clean_tactic_proof",
        ],
    },
    {
        "detector": "axiom-discharge",
        "script": "detect-axiom-discharge.py",
        "extract_names": names_from_axiom_discharge,
        "expected_positive": [
            "fraud_term_mode",
            "fraud_term_with_args",
            "fraud_tactic_exact",
            "fraud_tactic_apply",
            "fraud_private_discharge",
            "fraud_axiom_projection",
            "fraud_axiom_eta",
        ],
        "expected_negative": [
            "clean_decide",
            "clean_mathlib_lemma",
            "clean_hyp_projection",
            "clean_eta_lemma",
        ],
    },
    {
        "detector": "exfalso-vacuous",
        "script": "detect-exfalso-vacuous.py",
        "extract_names": names_from_exfalso_vacuous,
        "extract_severities": severities_from_exfalso_vacuous,
        "expected_positive": [
            "fraud_exfalso_high",
            "fraud_exfalso_low",
            "fraud_absurd_entry",
            "fraud_private_exfalso",
        ],
        # The live `vacuous` headline keys on severity=='high'; pin it so a
        # silent downgrade of the high case is caught. (audit 2026-06-16, #5)
        "expected_severity": {
            "fraud_exfalso_high": "high",
            "fraud_exfalso_low": "low",
            "fraud_absurd_entry": "low",
            "fraud_private_exfalso": "low",
        },
        "expected_negative": [
            "clean_direct_proof",
            "clean_late_exfalso",
        ],
    },
    {
        "detector": "vacuous",
        "script": "detect-vacuous.py",
        "extract_names": names_from_vacuous,
        "expected_positive": [
            "fraud_conclusion_true",
            "fraud_exists_true",
            "fraud_exists_unique_true",
            "vacuous_field",
            "fraud_private_conclusion_true",
            "fraud_attr_exists_true",
        ],
        "expected_negative": [
            "clean_real_exists",
            "clean_real_conclusion",
        ],
    },
    {
        "detector": "unused-hypothesis",
        "script": "detect-unused-hypothesis.py",
        "extract_names": names_from_unused_hypothesis,
        "expected_positive": [
            "fraud_unused_binders",
            "fraud_one_unused",
        ],
        "expected_negative": [
            "clean_all_used",
            "clean_trivial_proof",
        ],
    },
    {
        "detector": "totalised-operator-axiom",
        "script": "detect-totalised-operator-axiom.py",
        "extract_names": names_from_totalised_axiom,
        "expected_positive": [
            "fraud_totalised_identity",
            "fraud_private_totalised_identity",
        ],
        "expected_negative": [
            "clean_combinatorial_identity",
            "clean_totalised_boundedness",
        ],
    },
    {
        "detector": "tautology",
        "script": "tautology-audit.py",
        "extract_names": names_from_tautology,
        "expected_positive": [
            "fraud_def_rfl",
            "fraud_tautology_restates",
            "fraud_trivial_existence",
            "fraud_placeholder_dep",
        ],
        "expected_negative": [
            "clean_real_arith",
            "clean_modus_ponens",
        ],
    },
]


def run_detector(script):
    """Run a detector against the corpus and return its JSON report."""
    result = subprocess.run(
        ["python3", os.path.join(PROJECT_DIR, "scripts", script),
         "--root", CORPUS_DIR, "--json"],
        cwd=PROJECT_DIR,
        capture_output=True,
        text=True,
        check=False,
    )
    if result.returncode not in (0, 1):
        # Detectors may exit 1 on findings (per legacy convention) — that's fine.
        # Anything else is a real failure.
        return {
            "_error": (
                f"detector {script} exited {result.returncode}\n"
                f"stderr: {result.stderr[:500]}"
            )
        }
    try:
        return json.loads(result.stdout)
    except json.JSONDecodeError as e:
        return {
            "_error": (
                f"detector {script} did not produce valid JSON: {e}\n"
                f"stdout (first 300 chars): {result.stdout[:300]}"
            )
        }


def evaluate_case(case):
    """Run one detector and compare its findings to the manifest."""
    report = run_detector(case["script"])
    case_result = {
        "detector": case["detector"],
        "script": case["script"],
        "expected_positive": case["expected_positive"],
        "expected_negative": case["expected_negative"],
        "missing_positive": [],
        "false_positive": [],
        "passed": False,
    }
    if "_error" in report:
        case_result["error"] = report["_error"]
        return case_result

    flagged = case["extract_names"](report)
    expected_pos = set(case["expected_positive"])
    expected_neg = set(case["expected_negative"])

    case_result["missing_positive"] = sorted(expected_pos - flagged)
    case_result["false_positive"] = sorted(flagged & expected_neg)
    case_result["flagged_count"] = len(flagged)

    # Severity assertion (audit 2026-06-16, #5): a finding can stay flagged but
    # have its severity silently downgraded, which drops it from a severity-keyed
    # live headline (the `vacuous` bucket uses exfalso severity=='high'). Pin the
    # severity of each named fixture so that regression fails here.
    severity_mismatch = []
    if case.get("expected_severity") and case.get("extract_severities"):
        observed = case["extract_severities"](report)
        for name, want in case["expected_severity"].items():
            got = observed.get(name)
            if got is not None and got != want:
                severity_mismatch.append(f"{name}: expected {want}, got {got}")
    case_result["severity_mismatch"] = severity_mismatch

    case_result["passed"] = (
        not case_result["missing_positive"]
        and not case_result["false_positive"]
        and not severity_mismatch
    )
    return case_result


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", action="store_true",
                    help="Print the report JSON to stdout (and write the file).")
    ap.add_argument("--quiet", action="store_true",
                    help="Suppress text output; exit code only.")
    args = ap.parse_args()

    if not os.path.isdir(CORPUS_DIR):
        print(f"ERROR: corpus directory not found: {CORPUS_DIR}", file=sys.stderr)
        return 2

    case_results = [evaluate_case(c) for c in CORPUS_MANIFEST]

    total = len(case_results)
    passed = sum(1 for r in case_results if r["passed"])
    all_pass = passed == total

    summary = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "corpus_dir": os.path.relpath(CORPUS_DIR, PROJECT_DIR),
        "detectors_total": total,
        "detectors_passed": passed,
        "detectors_failed": total - passed,
        "all_pass": all_pass,
        "cases": case_results,
        "methodology": (
            "Each detector is run with --root tests/honesty-fraud-corpus and "
            "its JSON output is matched against a manifest of expected "
            "positive (must-flag) and negative (must-not-flag) declaration "
            "names. The corpus is hand-curated planted fraud — if a detector "
            "no longer catches its assigned class, the regression surfaces "
            "here at session-end before letting new fraud through."
        ),
    }

    with open(REPORT_PATH, "w") as fh:
        json.dump(summary, fh, indent=2)

    if args.json:
        print(json.dumps(summary, indent=2))
    elif not args.quiet:
        print("=" * 64)
        print(f"HONESTY MACHINERY SELF-TEST — {passed}/{total} detectors pass")
        print("=" * 64)
        for r in case_results:
            mark = "PASS" if r["passed"] else "FAIL"
            print(f"  [{mark}] {r['detector']:<22} flagged={r.get('flagged_count', '?')}")
            if "error" in r:
                print(f"          error: {r['error']}")
            for n in r["missing_positive"]:
                print(f"          MISSING: {n}")
            for n in r["false_positive"]:
                print(f"          FALSE+ : {n}")
            for n in r.get("severity_mismatch", []):
                print(f"          SEVERITY: {n}")
        print("=" * 64)
        print(f"Report: {os.path.relpath(REPORT_PATH, PROJECT_DIR)}")

    return 0 if all_pass else 1


if __name__ == "__main__":
    sys.exit(main())
