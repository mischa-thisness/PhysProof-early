#!/usr/bin/env python3
"""Offline producer routing controls; these fixtures do not establish proof acceptance."""
import contextlib
import copy
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
spec = importlib.util.spec_from_file_location("checkout_wiring", ROOT / "scripts/verify-checkout.py")
runner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(runner)


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(data if isinstance(data, str) else json.dumps(data))


class WiringTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="proof-wiring-")
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name)
        self.checkout = self.base / "checkout"
        self.checkout.mkdir()
        self.out = self.base / "evidence"
        self.calls = []
        self.root_patch = patch.object(runner, "ROOT", self.checkout)
        self.root_patch.start()
        self.addCleanup(self.root_patch.stop)
        write(self.checkout / "lean-toolchain", "leanprover/lean4:v4.36.0-rc2\n")
        write(self.checkout / ".lake/envcheck-coverage.json", {
            "fingerprint_algorithm": "envcheck-fingerprint-v5-bundled-complete-parts",
            "workers": 2, "timeout_seconds": 1800,
        })
        write(self.checkout / ".envcheck-result", "ROUTING FIXTURE ONLY\n")

    def fake_step(self, name, command, root, output, env):
        self.calls.append((name, command, dict(env)))
        log = output / (name + ".log")
        write(log, "ROUTING FIXTURE ONLY\n")
        if name == "selected-kernels":
            write(output / "selected-kernels/receipt.json", {"fixture_only": True})
        if name == "compiled-honesty-controls":
            write(output / "compiled-honesty/receipt.json", {"fixture_only": True})
        if name == "declaration-audit":
            for file in ("snapshot.json", "source-artifact-binding.json", "build.command.json",
                         "export.command.json", "build.log", "export.log"):
                write(output / "declarations" / file, "FIXTURE ONLY\n")
            if not self.omit_raw:
                write(output / "declarations/declarations.raw.jsonl", "FIXTURE ONLY\n")
            write(output / "declarations/report.json", {
                "status": self.status, "semantic_review_needed": self.status != "pass",
                "coverage": {"complete": self.complete}, "violations": [], "unknown_reasons": [],
            })
        if name == "release-census":
            for file in (".axiom-closure-census.json", ".axiom-closure-pure.json"):
                write(output / "census" / file, {"fixture_only": True})
        code = self.declaration_exit if name == "declaration-audit" else self.overrides.get(name, 0)
        return {"name": name, "command": command, "exit_code": code,
                "log": log.name, "log_sha256": hashlib.sha256(log.read_bytes()).hexdigest()}

    def case(self, *, main=False, status="review_required", declaration_exit=3,
             overrides=None, complete=True, omit_raw=False):
        self.status, self.declaration_exit = status, declaration_exit
        self.overrides, self.complete, self.omit_raw = overrides or {}, complete, omit_raw
        with patch.object(runner, "run_step", side_effect=self.fake_step):
            if not main:
                self.out.mkdir()
                return runner.prepare_proof_evidence(self.out, {})
            def fake_git(*args, **kwargs):
                return {("rev-parse", "HEAD"): "0" * 40,
                        ("rev-parse", "HEAD^{tree}"): "1" * 40,
                        ("rev-parse", "--is-shallow-repository"): "false"}.get(args, "")
            argv = ["verify-checkout.py", "--output", str(self.out), "--kernel-manifest",
                    str(self.checkout / "selected.json"), "--proof-evidence"]
            with patch.object(sys, "argv", argv), patch.object(runner, "git", side_effect=fake_git), \
                    patch.object(runner, "inputs", return_value={}), \
                    patch.object(runner, "dependencies", return_value=[]), \
                    patch.object(runner, "checker_identity", return_value={"available": True}), \
                    patch.object(runner.repo_state, "inventory", return_value=[]), \
                    contextlib.redirect_stdout(io.StringIO()):
                code = runner.main()
            return code, json.loads((self.out / "receipt.json").read_text())

    def test_proof_plan_has_one_preparation_before_consumers(self):
        plan = runner.planned_steps(False, Path("manifest"), Path("kernels"), True)
        names = [name for name, _ in plan]
        self.assertLess(names.index("selected-kernels"), names.index("proof-evidence"))
        self.assertLess(names.index("proof-evidence"), names.index("catalogue-classification"))
        self.assertLess(names.index("proof-evidence"), names.index("integrity"))
        self.assertNotIn("compiled-census", names)
        self.assertEqual(names.count("proof-evidence"), 1)
        commands = dict(plan)
        for name in runner.PROOF_TESTS:
            self.assertEqual(commands["proof-evidence-test-" + name], ["python3", "-B", "tests/" + name])
        self.assertNotIn(["make", "test-proof-evidence"], commands.values())

    def test_default_plan_keeps_census_before_classifier(self):
        names = [name for name, _ in runner.planned_steps(False)]
        self.assertLess(names.index("compiled-census"), names.index("catalogue-classification"))
        self.assertNotIn("proof-evidence", names)

    def test_complete_preparation_still_requires_review(self):
        row = self.case()
        self.assertTrue(row["generation_passed"])
        self.assertFalse(row["release_admitted"])
        self.assertEqual(row["semantic_review_status"], "review_required")
        self.assertEqual(row["declaration_report_exit_code"], 3)
        names = [name for name, _, _ in self.calls]
        self.assertEqual(names.count("release-census"), 1)
        self.assertEqual(names.count("ordinary-envcheck"), 1)
        for name in (".axiom-closure-census.json", ".axiom-closure-pure.json"):
            self.assertEqual((self.checkout / name).read_bytes(), (self.out / "census" / name).read_bytes())

    def test_structural_pass_does_not_mint_review(self):
        row = self.case(status="pass", declaration_exit=0)
        self.assertTrue(row["generation_passed"])
        self.assertFalse(row["release_admitted"])
        self.assertEqual(row["semantic_review_status"], "review_required")

    def test_unknown_declaration_refuses(self):
        self.assertFalse(self.case(status="unknown", declaration_exit=0)["generation_passed"])

    def test_contract_failure_refuses(self):
        self.assertFalse(self.case(status="fail", declaration_exit=1)["generation_passed"])

    def test_inconsistent_declaration_exit_refuses(self):
        self.assertFalse(self.case(status="pass", declaration_exit=3)["generation_passed"])

    def test_incomplete_coverage_refuses(self):
        self.assertFalse(self.case(complete=False)["generation_passed"])

    def test_missing_raw_refuses(self):
        self.assertFalse(self.case(omit_raw=True)["generation_passed"])

    def test_stale_census_refuses(self):
        self.assertFalse(self.case(overrides={"release-census-status": 2})["generation_passed"])

    def test_failed_compiled_control_refuses(self):
        self.assertFalse(self.case(overrides={"compiled-honesty-controls": 1})["generation_passed"])

    def test_failed_replay_refuses(self):
        self.assertFalse(self.case(overrides={"ordinary-envcheck": 1})["generation_passed"])

    def test_missing_envcheck_dependency_api_refuses(self):
        write(self.checkout / ".lake/envcheck-coverage.json", {"completed": True})
        row = self.case()
        self.assertFalse(row["generation_passed"])
        self.assertIn("fingerprint/worker/timeout API", str(row["errors"]))

    def test_cli_review_exit_and_ci_transport_are_distinct(self):
        code, receipt = self.case(main=True)
        self.assertEqual(code, 3)
        self.assertTrue(receipt["passed"])
        self.assertFalse(receipt["publication_admitted"])
        self.assertEqual(receipt["overall_status"], "review_required")
        self.assertEqual(runner.ci_artifact_exit(receipt, code), 0)
        self.assertEqual(receipt["exit_code"], 3)

    def test_ci_never_maps_failure_unknown_or_malformed_to_success(self):
        _, receipt = self.case(main=True)
        for code in (0, 1, 2, 124, 127):
            self.assertNotEqual(runner.ci_artifact_exit(receipt, code), 0)
        changes = [({"passed": False}), ({"overall_status": "pass"}), ({"publication_admitted": True}),
                   ({"errors": ["failure"]}), ({"steps": []}), ({"exit_code": 1})]
        for change in changes:
            altered = copy.deepcopy(receipt); altered.update(change)
            self.assertNotEqual(runner.ci_artifact_exit(altered, 3), 0)
        for key, value in [("generation_passed", False), ("release_admitted", True),
                           ("errors", ["failure"]), ("artifacts", {}), ("steps", [])]:
            altered = copy.deepcopy(receipt); altered["proof_evidence"][key] = value
            self.assertNotEqual(runner.ci_artifact_exit(altered, 3), 0)

    def test_cli_generation_failure_is_failure(self):
        code, receipt = self.case(main=True, overrides={"ordinary-envcheck": 1})
        self.assertEqual(code, 1)
        self.assertFalse(receipt["passed"])
        self.assertEqual(receipt["overall_status"], "failed")

    def test_prior_failure_skips_heavy_preparation(self):
        code, receipt = self.case(main=True, overrides={"build": 1})
        self.assertEqual(code, 1)
        self.assertNotIn("ordinary-envcheck", [name for name, _, _ in self.calls])
        self.assertIn("earlier verification phase failed", str(receipt["errors"]))

    def test_makeflags_cannot_mask_actual_child_failure_or_inject_makefile(self):
        poison = self.base / "injected.mk"; marker = self.base / "injected"
        poison.write_text("$(shell touch " + str(marker) + ")\n")
        makefile = self.base / "Makefile"; makefile.write_text("fail:\n\t@exit 37\n")
        env = dict(os.environ, MAKEFLAGS="i", MFLAGS="-i", GNUMAKEFLAGS="--ignore-errors",
                   MAKELEVEL="3", MAKEFILES=str(poison))
        clean = runner.verification_environment(env)
        self.assertTrue(all(key not in clean for key in runner.MAKE_CONTROLS))
        child = subprocess.run(["make", "-f", str(makefile), "fail"], env=clean,
                               cwd=self.base, capture_output=True)
        self.assertNotEqual(child.returncode, 0)
        self.assertFalse(marker.exists())

    def test_main_records_but_scrubs_make_controls(self):
        with patch.dict(os.environ, {key: "poison" for key in runner.MAKE_CONTROLS}):
            _, receipt = self.case(main=True)
        self.assertTrue(all(receipt["runtime_controls"][key] == "poison" for key in runner.MAKE_CONTROLS))
        self.assertTrue(all(key not in env for _, _, env in self.calls for key in runner.MAKE_CONTROLS))

    def test_actual_ci_shell_retains_review_bundle_and_rejects_failures(self):
        import yaml
        _, receipt = self.case(main=True)
        workflow = yaml.safe_load((ROOT / ".github/workflows/verify-evidence.yml").read_text(encoding="utf-8"))
        runs = [step.get("run", "") for job in workflow["jobs"].values() for step in job["steps"]]
        self.assertTrue(any("bash scripts/ci-proof-evidence.sh" in run for run in runs))
        script = ROOT / "scripts/ci-proof-evidence.sh"
        subprocess.run(["bash", "-n", str(script)], check=True)
        shimdir = self.base / "bin"; shimdir.mkdir()
        shim = shimdir / "python3"
        shim.write_text("#!" + sys.executable + "\n" +
            "import os, pathlib, shutil, sys\n"
            "if len(sys.argv)>1 and sys.argv[1]=='scripts/verify-checkout.py':\n"
            " out=pathlib.Path(sys.argv[sys.argv.index('--output')+1]);out.mkdir(exist_ok=True)\n"
            " shutil.copyfile(os.environ['FIXTURE_RECEIPT'],out/'receipt.json')\n"
            " raise SystemExit(int(os.environ['FIXTURE_EXIT']))\n"
            "os.execv(sys.executable,[sys.executable,*sys.argv[1:]])\n")
        shim.chmod(0o755)
        for i, (raw_exit, altered, wanted) in enumerate([
            (3, receipt, 0), (1, receipt, 1), (2, receipt, 2),
            (3, {**receipt, "passed": False}, 1), (0, receipt, 1),
        ]):
            with self.subTest(raw_exit=raw_exit, passed=altered["passed"]):
                ci = self.base / ("ci-" + str(i)); checkout = ci / "checkout"
                (checkout / "scripts").mkdir(parents=True)
                for name in ("verify-checkout.py", "repo_state.py", "ci-proof-evidence.sh"):
                    shutil.copyfile(ROOT / "scripts" / name, checkout / "scripts" / name)
                fixture = ci / "input-receipt.json"; write(fixture, altered)
                env = dict(os.environ, PATH=str(shimdir) + os.pathsep + os.environ["PATH"],
                           FIXTURE_RECEIPT=str(fixture), FIXTURE_EXIT=str(raw_exit))
                # Run from an unrelated cwd: the wrapper must locate its checkout.
                result = subprocess.run(["bash", str(checkout / "scripts/ci-proof-evidence.sh"), str(ci)],
                                        cwd=self.base, env=env, text=True, capture_output=True)
                self.assertEqual(result.returncode, wanted, result.stderr)
                self.assertTrue((ci / "verification.tar.gz").is_file())
                self.assertEqual((ci / "verification/REVIEW_REQUIRED.txt").exists(), wanted == 0)
                # CI status mapping must not rewrite the evidence producer's exit.
                self.assertEqual(json.loads((ci / "verification/receipt.json").read_text()), altered)


if __name__ == "__main__":
    unittest.main()
