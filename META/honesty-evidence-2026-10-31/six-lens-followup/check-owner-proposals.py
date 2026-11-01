#!/usr/bin/env python3
"""Test proposed owner changes in an extracted fixture; never apply them to an owner checkout."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
BASE = "6e341a1436d059a9c86ec545f910422becbad5ae"
TARGETS = ("scripts/verify-checkout.py", "scripts/repo_state.py", "Makefile", ".build.yml",
           "docs/REPRODUCIBILITY.md", ".gitleaks.toml", "tests/test-gitleaks-config.py", ".githooks/pre-commit")


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=False)
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1", TMPDIR=str(output))
    # Test the proposed root policy, not an ambient submitter override.
    env.pop("GITLEAKS_CONFIG", None)
    rows = []
    before = {name: sha(ROOT / name) for name in TARGETS}
    patches = [HERE / "wiring/owner-wiring.patch", HERE / "hygiene/owner-gitleaks.patch"]
    result = {"schema_version": 1, "kind": "owner-proposal-controls", "base_commit": BASE,
              "started_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
              "patch_sha256": {str(p.relative_to(HERE)): sha(p) for p in patches},
              "driver_sha256": sha(Path(__file__)), "steps": rows,
              "scope": "Extracted fixture application, real offline tests and CI-shell routing; no Lean build, kernel replay, integration or publication."}
    def run(label, argv, cwd):
        log = output / (label + ".log")
        with log.open("w") as stream:
            p = subprocess.run(argv, cwd=cwd, env=env, stdout=stream, stderr=subprocess.STDOUT, timeout=120)
        rows.append({"name": label, "command": argv, "cwd_scope": "extracted fixture",
                     "exit_code": p.returncode, "log": log.name, "log_sha256": sha(log)})
        return p.returncode == 0
    with tempfile.TemporaryDirectory(prefix="owner-fixture-", dir=output) as temp:
        fixture = Path(temp)
        for name in TARGETS:
            path = fixture / name; path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(subprocess.check_output(["git", "show", BASE + ":" + name], cwd=ROOT))
        run("git-init", ["git", "init", "-q"], fixture)
        for i, proposal in enumerate(patches):
            if run("apply-check-" + str(i), ["git", "apply", "--check", "--whitespace=error-all", str(proposal)], fixture):
                run("apply-" + str(i), ["git", "apply", "--whitespace=error-all", str(proposal)], fixture)
        result["proposed_source_sha256"] = {name: sha(fixture / name) for name in (*TARGETS, "tests/test-proof-evidence-wiring.py")}
        run("wiring-tests", ["python3", "-B", "tests/test-proof-evidence-wiring.py", "-v"], fixture)
        run("root-secret-policy-tests", ["python3", "-B", "tests/test-gitleaks-config.py", "-v"], fixture)
        run("make-offline-dry-run", ["make", "-n", "test-proof-evidence"], fixture)
        run("make-preparation-dry-run", ["make", "-n", "proof-evidence-prepare", "PROOF_EVIDENCE_OUTPUT=/external/new-evidence"], fixture)
    result["owner_files_unchanged"] = before == {name: sha(ROOT / name) for name in TARGETS}
    result["passed"] = result["owner_files_unchanged"] and all(row["exit_code"] == 0 for row in rows)
    result["finished_at"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    (output / "receipt.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({"passed": result["passed"], "steps": len(rows), "receipt": str(output / "receipt.json")}, indent=2))
    return 0 if result["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
