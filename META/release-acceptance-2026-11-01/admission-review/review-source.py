#!/usr/bin/env python3
"""Read exact Git objects and a parent-owned offline receipt; write JSON to stdout.

No builds, tests, caches, source changes, network requests or admission are run.
"""
import argparse
import ast
import hashlib
import json
from pathlib import Path
import re
import subprocess

RELEASE = "4f5c5ada31397ffb2759011d7d7f790deed67be8"
WORKER = "b13db2168dae2fd1f9dfebac738ba91e87a58b8d"
PROPOSAL = "META/honesty-evidence-2026-10-31/six-lens-followup/wiring/proposal/"
ROOT = Path(__file__).resolve().parents[3]


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def blob(ref, path):
    return git("show", ref + ":" + path)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def main():
    controls = Path(__file__).resolve().parent.parent / "offline-controls-attempt-1"
    receipt_raw = (controls / "receipt.json").read_bytes()
    receipt = json.loads(receipt_raw)
    log = (controls / "output.log").read_bytes()
    assert receipt["source_commit"] == RELEASE and receipt["exit_code"] == 0
    assert receipt["command"] == ["make", "test-proof-evidence"]
    assert sha(log) == receipt["output_sha256"]
    assert receipt["source_hashes_before"] == receipt["source_hashes_after"]
    for path, digest in receipt["source_hashes_before"].items():
        assert sha(blob(RELEASE, path)) == digest, path
    counts = [int(n) for n in re.findall(rb"^Ran (\d+) tests?", log, re.M)]
    assert counts == [52, 37, 7, 23, 9, 62, 20]
    assert len(re.findall(rb"^OK$", log, re.M)) == 7
    assert not re.search(rb"^(FAILED|ERROR:)", log, re.M)

    identities = {}
    for path in ("scripts/validate-proof-release.py", "tests/test-validate-proof-release.py",
                 "scripts/_honesty_binding.py", "scripts/axiom-closure-census.py",
                 "scripts/proof-declaration-audit.py"):
        data = blob(RELEASE, path)
        identities[path] = {"sha256": sha(data), "same_worker_bytes": data == blob(WORKER, path)}
        assert identities[path]["same_worker_bytes"]
    adoption = {}
    for path in ("scripts/verify-checkout.py", ".build.yml", "scripts/repo_state.py",
                 "tests/test-proof-evidence-wiring.py", "docs/REPRODUCIBILITY.md"):
        data = blob(RELEASE, path)
        adoption[path] = {"sha256": sha(data), "same_owner_proposal_bytes": data == blob(WORKER, PROPOSAL + path)}
        assert adoption[path]["same_owner_proposal_bytes"]
    # Other Makefile differences belong to the separately integrated dashboard work.
    def proof_recipe(data):
        lines = data.decode().splitlines()
        start = lines.index("test-proof-evidence:")
        finish = next(i for i in range(start, len(lines)) if "--kernel-manifest verification/selected-theorems.json --proof-evidence" in lines[i])
        return lines[start:finish + 1]
    make = blob(RELEASE, "Makefile")
    assert proof_recipe(make) == proof_recipe(blob(WORKER, PROPOSAL + "Makefile"))
    adoption["Makefile"] = {"sha256": sha(make), "proof_evidence_recipes_match": True,
                            "whole_file_equal_not_claimed": True}

    test_counts = {}
    for filename in ("test-honesty-evidence.py", "test-axiom-census-cache.py",
                     "test-census-contract-root-module.py", "test-proof-declaration-audit.py",
                     "test-compiled-honesty.py", "test-validate-proof-release.py",
                     "test-proof-evidence-wiring.py"):
        syntax = ast.parse(blob(RELEASE, "tests/" + filename))
        test_counts[filename] = sum(isinstance(n, ast.FunctionDef) and n.name.startswith("test_") for n in ast.walk(syntax))
    assert list(test_counts.values()) == counts

    consumer = blob(RELEASE, "scripts/validate-proof-release.py").decode()
    syntax = ast.parse(consumer)
    parser_node = next(n for n in syntax.body if isinstance(n, ast.FunctionDef) and n.name == "parser")
    # Execute only the argparse-construction function, not the module or validator.
    parser_scope = {"argparse": argparse, "Path": Path, "__doc__": "CLI shape validation only"}
    exec(compile(ast.fix_missing_locations(ast.Module(body=[parser_node], type_ignores=[])), "parser-only", "exec"), parser_scope)
    argv = ["--root", "/RELEASE_ROOT", "--bundle", "/EVIDENCE_ROOT", "--toolchain-root", "/LEAN_PREFIX",
            "--bubblewrap", "/usr/bin/bwrap", "--manifest", "verification/selected-theorems.json",
            "--kernel-receipt", "selected-kernels/receipt.json", "--census", "census/.axiom-closure-census.json",
            "--pure-census", "census/.axiom-closure-pure.json", "--contracts", "declarations/report.json",
            "--review", "review.json", "--claim", "release", "--checkout-receipt", "receipt.json",
            "--envcheck-receipt", "envcheck/coverage.json", "--envcheck-result", "envcheck/result.txt",
            "--envcheck-log", "ordinary-envcheck.log", "--public-provenance", "public-clone-provenance.json",
            "--public-url", "https://git.sr.ht/~thisness-us/PhysProof-alpha", "--output", "/ADMISSION_JSON"]
    parsed = parser_scope["parser"]().parse_args(argv)
    assert parsed.claim == "release"
    manifest = json.loads(blob(RELEASE, "verification/selected-theorems.json"))
    contracts = json.loads(blob(RELEASE, "verification/proof-contracts.json"))
    assert manifest["theorems"] == [c["name"] for c in contracts["contracts"]]

    result = {
        "schema_version": 1, "kind": "landed-release-adoption-review", "passed_source_checks": True,
        "source_commit": RELEASE, "source_tree": git("rev-parse", RELEASE + "^{tree}").decode().strip(),
        "worker_commit": WORKER, "worker_identities": identities, "owner_adoption": adoption,
        "test_counts": test_counts, "test_total": sum(counts),
        "parent_execution": {"receipt": "../offline-controls-attempt-1/receipt.json", "receipt_sha256": sha(receipt_raw),
                             "log": "../offline-controls-attempt-1/output.log", "log_sha256": sha(log),
                             "command": receipt["command"], "exit_code": 0, "source_hashes_verified_against_release": True,
                             "scope": receipt["scope"]},
        "selected_portfolio": {"names": len(manifest["theorems"]), "contracts_match_in_order": True,
                               "manifest_sha256": sha(blob(RELEASE, "verification/selected-theorems.json")),
                               "contracts_sha256": sha(blob(RELEASE, "verification/proof-contracts.json"))},
        "future_cli": {"argv": argv, "argparse_shape_checked": True, "validator_executed": False},
        "findings": [
            {"id": "receipt-test-count", "status": "confirmed-record-discrepancy", "path": "META/gemini-integrate-2026-11-01/receipt.json", "line": 53,
             "reported": "42 validator tests; 190 total", "observed_source_and_parent_run": "62 validator tests; 210 total",
             "action": "Append a correction referencing the parent execution receipt; preserve the old receipt."},
            {"id": "publication-consumer", "status": "integration-condition-outstanding",
             "observation": "Production wiring prepares review_required evidence; no production invocation of validate-proof-release.py is present in reviewed scripts/Makefile/.build.yml.",
             "action": "Require a separate accepted exact-candidate admission result before publication; do not infer this from CI transport success."},
            {"id": "dirty-report-handoff", "status": "confirmed-interface-precondition",
             "observation": "Preparation refreshes tracked reports, but admission snapshot requires a clean exact HEAD.",
             "action": "Preserve external evidence, then perform owner-reviewed report-only restoration in the original disposable checkout before admission."},
            {"id": "archive-not-self-sufficient", "status": "confirmed-interface-precondition",
             "observation": "CI archive omits .lake; census needs live artifacts and ordinary replay checks exact absolute module-part paths.",
             "action": "Retain the original checkout/artifacts for admission, or implement a separately tested relocation protocol without altering old receipts."}
        ],
        "limits": {"reviewer_ran_tests": False, "parent_offline_tests_verified": True, "lean_build_executed": False,
                   "kernel_replay_executed": False, "production_release_admitted": False,
                   "remote_main_verified_by_this_review": False, "semantic_or_provenance_approval_created": False}
    }
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
