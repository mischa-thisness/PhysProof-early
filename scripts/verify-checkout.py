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


def planned_steps(bootstrap=True, kernel_manifest=None, kernel_output=None):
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
        steps += [("selected-kernels", ["python3", "scripts/verify-kernels.py", "--manifest",
                                        str(kernel_manifest), "--output", str(kernel_output)])]
    return steps + [
        ("statement-regressions", ["python3", "scripts/statement-repairs.py", "--build"]),
        ("catalogue-scan", ["bash", "scripts/sorry-scan.sh"]),
        ("catalogue-classification", ["python3", "scripts/classify-proof-kind.py"]),
        ("integrity", ["make", "integrity"]),
        ("tooling-tests", ["python3", "tests/test-repository-maintenance.py"]),
        ("replay-wrapper-tests", ["bash", "tests/envcheck-wrapper-regression.sh"]),
        # These offline process/source controls also run on legacy toolchains.
        ("bundled-replay-wrapper-tests", ["python3", "tests/lean436-envcheck-regression.py"]),
        ("native-trust-scanner-tests", ["python3", "tests/lean436-trust-scan.py"]),
        ("kernel-wrapper-tests", ["python3", "tests/test-verify-kernels.py"]),
        ("docs-verifier", ["python3", "scripts/verify-docs-read.py", "--self-test"]),
        ("state-policy", ["python3", "scripts/repo_state.py", "--check"]),
        ("dashboard-build", ["npm", "run", "build", "--prefix", "dashboard"]),
        ("dashboard-syntax", ["node", "scripts/validate-dashboard-js.js"]),
        ("glossary-readers", ["make", "glossary-test"]),
        ("dashboard-smoke", ["node", "tests/dashboard-smoke.js"]),
    ]


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--output", type=Path, required=True, help="new directory, preferably outside the clone")
    ap.add_argument("--skip-bootstrap", action="store_true", help="local rerun only; receipt records reuse")
    ap.add_argument("--kernel-manifest", type=Path, help="also certify these selected theorem closures with all bundled kernels")
    args = ap.parse_args()
    out = args.output.resolve()
    if out == ROOT or ROOT in out.parents:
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
                                     "PUPPETEER_EXECUTABLE_PATH", "PUPPETEER_SKIP_DOWNLOAD")},
               "state_before": repo_state.inventory(),
               "claim": "Commands and exact source/dependency identity; not independent kernel replay. Integrity includes existing advisory checks."}
    receipt["selected_kernel_verification"] = {"requested": args.kernel_manifest is not None,
        "claim": "Separate optional receipt; acceptance covers only named theorem closures, never the whole project."}
    env = os.environ.copy()
    env.update(LAKE_NO_EMIT="1", LAKE_QUIET="1", GIT_TERMINAL_PROMPT="0",
               GIT_CONFIG_GLOBAL="/dev/null", GIT_CONFIG_NOSYSTEM="1")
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
                                      out / "selected-kernels"):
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
    (out / "receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
    (out / "receipt.sha256").write_text(sha(out / "receipt.json") + "  receipt.json\n")
    print(json.dumps({k: receipt[k] for k in ("commit", "passed", "errors")}, indent=2))
    print(f"Receipt: {out / 'receipt.json'}")
    return 0 if receipt["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
