#!/usr/bin/env python3
"""Verify a clean checkout; write a create-only receipt with exact inputs and failures.

Run in a disposable clone: integrity checks intentionally regenerate state.
This is build/tooling evidence, not independent Lean kernel replay or a claim
that every integrity target is a blocking scientific acceptance gate.
"""
from __future__ import annotations
import argparse
import datetime as dt
import hashlib
import json
import math
import os
import platform
import shutil
import subprocess
from pathlib import Path

import repo_state

ROOT = Path(__file__).resolve().parent.parent


def utc():
    return dt.datetime.now(dt.timezone.utc).isoformat()


def git(*args, root=ROOT):
    return subprocess.check_output(["git", *args], cwd=root, text=True).strip()


def sha(path):
    payload = os.readlink(path).encode() if path.is_symlink() else path.read_bytes()
    return hashlib.sha256(payload).hexdigest()


def inputs(root=ROOT):
    return {p: sha(root / p) if (root / p).is_file() or (root / p).is_symlink() else None
            for p in repo_state.tracked(root)}


def dependencies(root=ROOT):
    rows = []
    manifest = json.loads((root / "lake-manifest.json").read_text())
    for p in manifest["packages"]:
        row = {k: p.get(k) for k in ("name", "type", "url", "rev", "inputRev")}
        directory = root / manifest["packagesDir"] / p["name"]
        try:
            # rev-parse alone in a missing/non-repo directory can find the PARENT
            # repo. Explicitly reject that before claiming a dependency identity.
            if Path(git("rev-parse", "--show-toplevel", root=directory)).resolve() != directory.resolve():
                raise ValueError("not a package checkout")
            row["actual_rev"] = git("rev-parse", "HEAD", root=directory)
            row["dirty"] = bool(git("status", "--porcelain", root=directory))
        except (OSError, ValueError, subprocess.CalledProcessError):
            row.update(actual_rev=None, dirty=None)
        row["matches_pin"] = (row["type"] == "git" and row["actual_rev"] == row["rev"] and row["dirty"] is False)
        rows.append(row)
    return rows


def run_step(name, command, root, output, env):
    log = output / f"{name}.log"
    started = utc()
    try:
        with log.open("w") as fh:
            result = subprocess.run(command, cwd=root, env=env, stdout=fh, stderr=subprocess.STDOUT)
        code = result.returncode
    except OSError as exc:
        log.write_text(str(exc) + "\n")
        code = 127
    row = {"name": name, "command": command, "started_at": started,
           "finished_at": utc(), "exit_code": code, "log": log.name, "log_sha256": sha(log)}
    print(f"{name}: exit {code} ({log})", flush=True)
    return row


def checker_identity(root=ROOT):
    """Record the bundled checker on new toolchains, or the legacy pinned helper."""
    try:
        lean = Path(subprocess.check_output(["elan", "which", "lean"], cwd=root, text=True).strip()).resolve()
        checker = lean.parent / "leanchecker"
        if checker.is_file():
            return {"source": "toolchain-bundle", "binary": str(checker), "sha256": sha(checker),
                    "toolchain": (root / "lean-toolchain").read_text().strip(),
                    "available": os.access(checker, os.X_OK),
                    "claim": "Bundled checker identity; does not by itself establish replay."}
    except (OSError, subprocess.CalledProcessError):
        pass
    directory = root / ".lake/lean4checker"
    row = {"source": "legacy-helper", "expected_revision": (root / "scripts/lean4checker-revision").read_text().strip()}
    if directory.is_dir():
        row.update(actual_revision=git("rev-parse", "HEAD", root=directory), patch=git("diff", root=directory))
    row["available"] = row.get("actual_revision") == row["expected_revision"]
    return row


def kernel_timeout_seconds(kernel_manifest, requested=None):
    """Resolve the per-subprocess kernel budget without starting verification."""
    if requested is not None:
        if type(requested) not in (int, float) or not math.isfinite(requested) or requested <= 0:
            raise ValueError("--kernel-timeout must be positive finite seconds")
        if kernel_manifest is None:
            raise ValueError("--kernel-timeout requires --kernel-manifest")
    return (7200 if requested is None else requested) if kernel_manifest is not None else None


def planned_steps(bootstrap=True, kernel_manifest=None, kernel_output=None, proof_evidence=False,
                  kernel_timeout=None):
    timeout = kernel_timeout_seconds(kernel_manifest, kernel_timeout)
    steps = []
    if bootstrap:
        steps += [("mathlib-cache", ["lake", "exe", "cache", "get"]),
                  ("dashboard-install", ["npm", "ci", "--prefix", "dashboard"]),
                  ("tests-install", ["npm", "ci", "--prefix", "tests"])]
    steps += [("build", ["bash", "scripts/lake-build.sh"])]
    # Run while the checkout is still clean, before report-generating checks.
    if kernel_manifest is not None:
        if kernel_output is None:
            raise ValueError("Kernel verification requires a receipt output directory")
        steps += [("selected-kernels", ["python3", "scripts/verify-kernels.py", "--timeout", str(timeout), "--manifest",
                                        str(kernel_manifest), "--output", str(kernel_output)])]
    return steps + [
        ("statement-regressions", ["python3", "scripts/statement-repairs.py", "--build"]),
        ("catalogue-scan", ["bash", "scripts/sorry-scan.sh"]),
        # The nested preparation phase owns one census query and one forced
        # ordinary replay. Its declaration exit 3 is retained outside steps.
        (("proof-evidence", None) if proof_evidence else
         ("compiled-census", ["python3", "scripts/axiom-closure-census.py", "--force",
                              "--publish-mode", "--timeout", "1800"])),
        ("catalogue-classification", ["python3", "scripts/classify-proof-kind.py"]),
        ("integrity", ["make", "integrity"]),
        ("tooling-tests", ["python3", "tests/test-repository-maintenance.py"]),
        ("replay-wrapper-tests", ["bash", "tests/envcheck-wrapper-regression.sh"]),
        # These offline process/source controls also run on legacy toolchains.
        ("bundled-replay-wrapper-tests", ["python3", "tests/lean436-envcheck-regression.py"]),
        ("native-trust-scanner-tests", ["python3", "tests/lean436-trust-scan.py"]),
        ("kernel-wrapper-tests", ["python3", "tests/test-verify-kernels.py"]),
        *[("proof-evidence-test-" + name, ["python3", "-B", "tests/" + name]) for name in PROOF_TESTS],
        ("docs-verifier", ["python3", "scripts/verify-docs-read.py", "--self-test"]),
        ("state-policy", ["python3", "scripts/repo_state.py", "--check"]),
        ("dashboard-build", ["npm", "run", "build", "--prefix", "dashboard"]),
        ("dashboard-syntax", ["node", "scripts/validate-dashboard-js.js"]),
        ("glossary-readers", ["make", "glossary-test"]),
        ("dashboard-smoke", ["node", "tests/dashboard-smoke.js"]),
    ]


PROOF_TESTS = (
    "test-honesty-evidence.py", "test-axiom-census-cache.py",
    "test-census-contract-root-module.py", "test-proof-declaration-audit.py",
    "test-compiled-honesty.py", "test-validate-proof-release.py",
    "test-proof-evidence-wiring.py",
)
MAKE_CONTROLS = ("MAKEFLAGS", "MFLAGS", "GNUMAKEFLAGS", "MAKELEVEL", "MAKEFILES")


def verification_environment(environ):
    """Nested make must not inherit caller skip/ignore/injection controls."""
    env = environ.copy()
    for key in MAKE_CONTROLS:
        env.pop(key, None)
    env.update(LAKE_NO_EMIT="1", LAKE_QUIET="1", GIT_TERMINAL_PROMPT="0",
               GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1",
               PYTHONDONTWRITEBYTECODE="1")
    return env


def ci_artifact_exit(receipt, raw_exit):
    """Transport prepared evidence; job success is never release admission."""
    if raw_exit != 3:
        return raw_exit if raw_exit != 0 else 1
    nested = receipt.get("proof_evidence", {})
    steps = receipt.get("steps", [])
    evidence_steps = nested.get("steps", [])
    declaration = [r for r in evidence_steps if r.get("name") == "declaration-audit"]
    ready = (receipt.get("exit_code") == 3 and receipt.get("passed") is True
             and receipt.get("overall_status") == "review_required"
             and receipt.get("publication_admitted") is False
             and receipt.get("errors") == [] and bool(steps)
             and all(r.get("exit_code") == 0 for r in steps)
             and nested.get("generation_passed") is True
             and nested.get("release_admitted") is False
             and nested.get("semantic_review_status") == "review_required"
             and nested.get("errors") == [] and bool(nested.get("artifacts"))
             and len(declaration) == 1
             and declaration[0].get("exit_code") in (0, 3)
             and all(r.get("exit_code") == 0 for r in evidence_steps
                     if r.get("name") != "declaration-audit"))
    return 0 if ready else 1


def prepare_proof_evidence(output, env):
    """Produce external evidence, preserving semantic review as a separate gate.

    Exit 3 from the declaration producer means complete extraction awaiting
    review. Keep that actual exit code in this separate phase; it is neither a
    failed Lean build nor semantic approval. The caller returns 3 while review
    remains pending, even when its legacy build/tooling receipt is green.
    """
    evidence = {"requested": True, "generation_passed": False,
                "semantic_review_status": "review_required", "release_admitted": False,
                "steps": [], "artifacts": {}, "errors": [],
                "claim": "Compiled metadata and test evidence; explicit release admission and trusted review are separate."}
    declarations = output / "declarations"
    census = output / "census"
    commands = [
        ("compiled-honesty-controls", ["python3", "scripts/compiled-honesty-check.py",
                                      "--output", str(output / "compiled-honesty")]),
        ("declaration-audit", ["python3", "scripts/proof-declaration-audit.py", "export",
                               "--root", str(ROOT), "--all-modules",
                               "--contracts", str(ROOT / "verification/proof-contracts.json"),
                               "--output", str(declarations), "--timeout", "7200"]),
        ("release-census", ["python3", "scripts/axiom-closure-census.py", "--force",
                            "--output-dir", str(census), "--timeout", "1800"]),
        ("release-census-status", ["python3", "scripts/axiom-closure-census.py", "--status",
                                   "--output-dir", str(census)]),
        ("ordinary-envcheck", ["bash", "scripts/envcheck.sh", "--force"]),
    ]
    for name, command in commands:
        evidence["steps"].append(run_step(name, command, ROOT, output, env))
    by_name = {row["name"]: row for row in evidence["steps"]}
    try:
        report = json.loads((declarations / "report.json").read_text())
        status = report.get("status")
        evidence["declaration_policy_status"] = status
        evidence["semantic_review_needed"] = report.get("semantic_review_needed")
        evidence["declaration_report_exit_code"] = by_name["declaration-audit"]["exit_code"]
        policy_code = {"pass": 0, "review_required": 3}.get(status)
        extraction_complete = (policy_code is not None and by_name["declaration-audit"]["exit_code"] == policy_code
                               and report.get("coverage", {}).get("complete") is True
                               and report.get("violations") == [] and report.get("unknown_reasons") == [])
        if not extraction_complete:
            evidence["errors"].append("Declaration extraction/policy failed or is incomplete/unknown.")
        if not all(row["exit_code"] == 0 for name, row in by_name.items() if name != "declaration-audit"):
            evidence["errors"].append("A production census, replay or compiled-control phase failed.")
        if not evidence["errors"]:
            replay = output / "envcheck"
            replay.mkdir()
            coverage = json.loads((ROOT / ".lake/envcheck-coverage.json").read_text())
            if (coverage.get("fingerprint_algorithm") != "envcheck-fingerprint-v5-bundled-complete-parts"
                    or type(coverage.get("workers")) is not int or coverage["workers"] < 1
                    or type(coverage.get("timeout_seconds")) is not int or coverage["timeout_seconds"] < 1):
                raise ValueError("Ordinary replay requires the reviewed envcheck fingerprint/worker/timeout API")
            shutil.copyfile(ROOT / ".lake/envcheck-coverage.json", replay / "coverage.json")
            shutil.copyfile(ROOT / ".envcheck-result", replay / "result.txt")
            required = [declarations / "report.json", declarations / "snapshot.json",
                        declarations / "declarations.raw.jsonl", declarations / "source-artifact-binding.json",
                        declarations / "build.command.json", declarations / "export.command.json",
                        declarations / "build.log", declarations / "export.log",
                        census / ".axiom-closure-census.json", census / ".axiom-closure-pure.json",
                        output / "compiled-honesty/receipt.json", replay / "coverage.json", replay / "result.txt"]
            required += [output / row["log"] for row in evidence["steps"]]
            evidence["artifacts"] = {str(path.relative_to(output)): sha(path) for path in required}
            # Local refresh consumers use this same measured pair. This is a
            # report write in the disposable clone, never a second Lean query.
            for name in (".axiom-closure-census.json", ".axiom-closure-pure.json"):
                shutil.copyfile(census / name, ROOT / name)
            evidence["generation_passed"] = True
    except (OSError, ValueError, TypeError, KeyError) as error:
        evidence["errors"].append(f"Incomplete retained proof evidence: {type(error).__name__}: {error}")
    # Never mint an approval or convert an initial review_required report to pass.
    # Even a later unchanged-baseline report needs an external reviewed attestation.
    return evidence


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--output", type=Path, required=True, help="new directory, preferably outside the clone")
    ap.add_argument("--skip-bootstrap", action="store_true", help="local rerun only; receipt records reuse")
    ap.add_argument("--kernel-manifest", type=Path, help="also certify these selected theorem closures with all bundled kernels")
    ap.add_argument("--kernel-timeout", type=float,
                    help="positive finite seconds per selected-kernel subprocess (default: 7200; requires --kernel-manifest)")
    ap.add_argument("--proof-evidence", action="store_true",
                    help="prepare production census, declarations, compiled controls and ordinary replay; exits 3 pending explicit review")
    args = ap.parse_args()
    try:
        kernel_timeout = kernel_timeout_seconds(args.kernel_manifest, args.kernel_timeout)
    except ValueError as exc:
        ap.error(str(exc))
    if args.proof_evidence and args.kernel_manifest is None:
        ap.error("--proof-evidence requires --kernel-manifest; selected certification remains separate")
    out = args.output.resolve()
    if out == ROOT or ROOT in out.parents or out in ROOT.parents:
        ap.error("receipt output must be outside the verified checkout")
    out.mkdir(parents=True, exist_ok=False)
    before = inputs()
    receipt = {"schema_version": 1, "started_at": utc(),
               "commit": git("rev-parse", "HEAD"), "tree": git("rev-parse", "HEAD^{tree}"),
               "initial_status": git("status", "--porcelain"),
               "shallow_repository": git("rev-parse", "--is-shallow-repository") == "true",
               "platform": platform.platform(), "toolchain": (ROOT / "lean-toolchain").read_text().strip(),
               "input_sha256": before, "bootstrap": not args.skip_bootstrap,
               "preexisting_lake": (ROOT / ".lake").exists(), "steps": [], "errors": [],
               "runtime_controls": {k: os.environ.get(k) for k in
                                    ("LEAN_NUM_THREADS", "ENVCHECK_WORKERS", "ENVCHECK_TIMEOUT",
                                     "PUPPETEER_EXECUTABLE_PATH", "PUPPETEER_SKIP_DOWNLOAD", *MAKE_CONTROLS)},
               "state_before": repo_state.inventory(),
               "claim": "Commands and exact source/dependency identity; not independent kernel replay. Integrity includes existing advisory checks."}
    receipt["selected_kernel_verification"] = {"requested": args.kernel_manifest is not None,
        "requested_timeout_seconds": args.kernel_timeout,
        "subprocess_timeout_seconds": kernel_timeout,
        "claim": "Separate optional receipt; acceptance covers only named theorem closures, never the whole project."}
    receipt["proof_evidence"] = {"requested": args.proof_evidence, "generation_passed": False,
                                 "semantic_review_status": "not_established", "release_admitted": False}
    env = verification_environment(os.environ)
    # Bootstrap gets an empty public download cache, not the operator's old cache.
    if not args.skip_bootstrap:
        env.update(MATHLIB_CACHE_DIR=str(out / "mathlib-cache"),
                   npm_config_cache=str(out / "npm-cache"),
                   PUPPETEER_CACHE_DIR=str(out / "browser-cache"))
    if receipt["initial_status"]:
        receipt["errors"].append("Checkout was not clean at start; no checks run.")
    else:
        try:
            for name, command in [("lean-version", ["lean", "--version"]),
                                  ("node-version", ["node", "--version"]),
                                  ("npm-version", ["npm", "--version"]),
                                  ("python-version", ["python3", "--version"])] + planned_steps(
                                      not args.skip_bootstrap,
                                      args.kernel_manifest.resolve() if args.kernel_manifest else None,
                                      out / "selected-kernels", args.proof_evidence,
                                      kernel_timeout=args.kernel_timeout):
                if name == "proof-evidence":
                    if not all(row["exit_code"] == 0 for row in receipt["steps"]):
                        receipt["errors"].append("Proof evidence was not prepared because an earlier verification phase failed.")
                        break
                    receipt["proof_evidence"] = prepare_proof_evidence(out, env)
                    if not receipt["proof_evidence"]["generation_passed"]:
                        receipt["errors"].extend(receipt["proof_evidence"]["errors"])
                        break
                else:
                    receipt["steps"].append(run_step(name, command, ROOT, out, env))
            receipt["dependencies"] = dependencies()
            receipt["checker"] = checker_identity()
            if not receipt["checker"]["available"]:
                receipt["errors"].append("Missing bundled checker or mismatched legacy replay-helper checkout.")
            if args.kernel_manifest:
                kernel_receipt = out / "selected-kernels/receipt.json"
                receipt["selected_kernel_verification"].update(
                    receipt="selected-kernels/receipt.json", sha256=sha(kernel_receipt),
                    result=json.loads(kernel_receipt.read_text()))
            if not all(p["matches_pin"] for p in receipt["dependencies"]):
                receipt["errors"].append("Missing, dirty or mismatched dependency checkout.")
        except Exception as exc:
            receipt["errors"].append(f"Verification interrupted: {type(exc).__name__}: {exc}")
    after = inputs()
    receipt["changed_tracked_inputs"] = {p: {"before": before.get(p), "after": after.get(p), "kind": repo_state.classify(p)}
                                        for p in sorted(before.keys() | after.keys()) if before.get(p) != after.get(p)}
    receipt["untracked_after"] = git("ls-files", "--others", "--exclude-standard").splitlines()
    receipt["source_changed"] = any(repo_state.classify(p) in ("source", "configuration") for p in receipt["untracked_after"]) or any(r["kind"] in ("source", "configuration") for r in receipt["changed_tracked_inputs"].values())
    if receipt["source_changed"] or git("rev-parse", "HEAD") != receipt["commit"]:
        receipt["errors"].append("Source or HEAD changed during verification.")
    receipt["state_after"] = repo_state.inventory()
    snapshots = out / "reports"
    snapshots.mkdir()
    for row in receipt["state_after"]:
        if row["kind"] == "report" and row["sha256"]:
            destination = snapshots / row["path"].lstrip(".")
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / row["path"], destination)
    receipt["snapshot_claim"] = "Observed report bytes after the listed commands; individual cache freshness is not inferred."
    receipt["finished_at"] = utc()
    receipt["passed"] = not receipt["errors"] and bool(receipt["steps"]) and all(s["exit_code"] == 0 for s in receipt["steps"])
    # "passed" retains its existing build/tooling meaning; publication is not admitted here.
    receipt["publication_admitted"] = False
    receipt["overall_status"] = ("failed" if not receipt["passed"] else
                                 "review_required" if args.proof_evidence else "build_tooling_passed")
    receipt["exit_code"] = 1 if not receipt["passed"] else 3 if args.proof_evidence else 0
    (out / "receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
    (out / "receipt.sha256").write_text(sha(out / "receipt.json") + "  receipt.json\n")
    print(json.dumps({k: receipt[k] for k in ("commit", "passed", "errors")}, indent=2))
    print(f"Receipt: {out / 'receipt.json'}")
    return receipt["exit_code"]


if __name__ == "__main__":
    raise SystemExit(main())
