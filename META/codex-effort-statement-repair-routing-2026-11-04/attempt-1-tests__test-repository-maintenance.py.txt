#!/usr/bin/env python3
"""Regression controls for documentation scope, evidence identity and state retention."""
import contextlib
import importlib.util
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import mandatory_docs as docs
import repo_state
from _statement_repairs import active_repairs, repair_for


def load(name, filename):
    spec = importlib.util.spec_from_file_location(name, ROOT / "scripts" / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


verify = load("verify_checkout", "verify-checkout.py")
reader = load("verify_docs", "verify-docs-read.py")


class DocumentationTests(unittest.TestCase):
    def test_small_core_and_additive_topics(self):
        self.assertEqual(docs.session_tier(topics=[]), docs.CORE)
        proof = docs.agent_tier(topics=[], paths=["PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean"])
        self.assertTrue(set(docs.CORE) <= set(proof))
        self.assertIn("docs/STATEMENT-REPAIRS.md", proof)
        self.assertIn("docs/PARALLEL-SESSIONS.md", proof)
        self.assertNotIn("docs/DASHBOARD-GUIDE.md", proof)
        self.assertEqual(len(proof), len(set(proof)))

    def test_unknown_topic_fails(self):
        with self.assertRaises(ValueError):
            docs.session_tier(topics=["porof"])
        with self.assertRaises(ValueError):
            docs.tier("typo")

    def test_environment_selection_shared_with_verifier(self):
        with patch.dict(os.environ, {"PHYSPROOF_DOC_TOPICS": "dashboard"}):
            scope = docs.session_tier()
            with tempfile.TemporaryDirectory() as td:
                path = reader._fixture(Path(td), "core.jsonl", [(p, False) for p in docs.CORE])
                result = reader.verify(transcript=path)
                self.assertEqual(result["status"], "incomplete")
                self.assertEqual(result["mandated"], len(scope))
                self.assertIn("docs/DASHBOARD-GUIDE.md", result["unread"])

    def test_missing_required_file_not_silently_removed(self):
        with tempfile.TemporaryDirectory() as td, patch.object(docs, "PROJECT_ROOT", Path(td)):
            self.assertEqual(docs.session_tier(topics=[]), docs.CORE)
            self.assertFalse(docs.describe(docs.CORE[0])["exists"])

    def test_audits_still_cover_all_docs(self):
        self.assertTrue({p.relative_to(ROOT).as_posix() for p in (ROOT / "docs").glob("*.md")} <= set(docs.all_docs()))
        for topic in docs.TOPICS:
            for rel in docs.session_tier(topics=[topic]):
                self.assertTrue((ROOT / rel).is_file(), rel)


class EvidenceTests(unittest.TestCase):
    def test_input_hash_records_symlink_not_external_target(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            (root / "outside").write_text("first")
            (root / "link").symlink_to("outside")
            first = verify.sha(root / "link")
            (root / "outside").write_text("changed")
            self.assertEqual(first, verify.sha(root / "link"))
            (root / "link").unlink()
            (root / "link").symlink_to("missing")
            self.assertNotEqual(first, verify.sha(root / "link"))

    def test_command_failure_is_recorded_with_real_exit(self):
        with tempfile.TemporaryDirectory() as td:
            out = Path(td)
            result = verify.run_step("negative-control", [sys.executable, "-c", "print('deliberate failure'); raise SystemExit(7)"], ROOT, out, os.environ.copy())
            self.assertEqual(result["exit_code"], 7)
            self.assertEqual(result["log_sha256"], verify.sha(out / result["log"]))
            self.assertIn("deliberate failure", (out / result["log"]).read_text())

    def test_absent_dependency_cannot_be_parent_repository(self):
        with tempfile.TemporaryDirectory(dir=ROOT) as td:
            root = Path(td)
            (root / "packages" / "missing").mkdir(parents=True)
            (root / "lake-manifest.json").write_text(json.dumps({"packagesDir": "packages", "packages": [{"name": "missing", "type": "git", "rev": verify.git("rev-parse", "HEAD") }]}))
            row = verify.dependencies(root)[0]
            self.assertFalse(row["matches_pin"])
            self.assertIsNone(row["actual_rev"])

    def test_mismatched_and_dirty_dependencies_fail(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            dep = root / "packages" / "example"
            dep.mkdir(parents=True)
            (root / "lake-manifest.json").write_text(json.dumps({"packagesDir": "packages", "packages": [{"name": "example", "type": "git", "rev": "a" * 40}]}))
            for actual, dirty in [("b" * 40, ""), ("a" * 40, " M file")]:
                with patch.object(verify, "git", side_effect=[str(dep), actual, dirty]):
                    self.assertFalse(verify.dependencies(root)[0]["matches_pin"])
            with patch.object(verify, "git", side_effect=[str(dep), "a" * 40, ""]):
                self.assertTrue(verify.dependencies(root)[0]["matches_pin"])

    def test_checks_include_real_build_and_strict_smoke(self):
        commands = dict(verify.planned_steps())
        self.assertEqual(commands["build"], ["bash", "scripts/lake-build.sh"])
        self.assertEqual(commands["dashboard-smoke"], ["node", "tests/dashboard-smoke.js"])
        self.assertIn("integrity", commands)
        self.assertEqual(commands["catalogue-scan"], ["bash", "scripts/sorry-scan.sh"])
        self.assertEqual(commands["catalogue-classification"], ["python3", "scripts/classify-proof-kind.py"])
        self.assertLess(list(commands).index("catalogue-scan"), list(commands).index("catalogue-classification"))
        self.assertLess(list(commands).index("catalogue-classification"), list(commands).index("integrity"))

    def test_offline_trust_regressions_run_in_every_checkout_plan(self):
        expected = {
            "replay-wrapper-tests": ["bash", "tests/envcheck-wrapper-regression.sh"],
            "bundled-replay-wrapper-tests": ["python3", "tests/lean436-envcheck-regression.py"],
            "native-trust-scanner-tests": ["python3", "tests/lean436-trust-scan.py"],
        }
        for bootstrap in (False, True):
            for selected in (False, True):
                with self.subTest(bootstrap=bootstrap, selected=selected):
                    steps = verify.planned_steps(
                        bootstrap,
                        Path("selected.json") if selected else None,
                        Path("receipt") if selected else None,
                    )
                    for name, command in expected.items():
                        self.assertEqual([args for step, args in steps if step == name], [command])
class KernelTimeoutTests(unittest.TestCase):
    def test_default_and_custom_budget_are_explicit_in_kernel_command(self):
        for requested, expected in [(None, 7200), (21600, 21600), (1.25, 1.25)]:
            with self.subTest(requested=requested):
                steps = verify.planned_steps(False, Path("selected.json"), Path("kernels"),
                                             kernel_timeout=requested)
                command = dict(steps)["selected-kernels"]
                self.assertEqual(command[:2], ["python3", "scripts/verify-kernels.py"])
                self.assertEqual(command.count("--timeout"), 1)
                self.assertEqual(float(command[command.index("--timeout") + 1]), expected)
                self.assertEqual(command[-4:], ["--manifest", "selected.json", "--output", "kernels"])
                self.assertEqual([name for name, _ in steps[:3]],
                                 ["build", "selected-kernels", "statement-regressions"])

    def test_plan_rejects_invalid_or_unused_budget(self):
        for value in [0, -1, float("nan"), float("inf"), -float("inf"), True, "21600"]:
            with self.subTest(value=value), self.assertRaisesRegex(ValueError, "positive finite"):
                verify.planned_steps(False, Path("selected.json"), Path("kernels"), kernel_timeout=value)
        with self.assertRaisesRegex(ValueError, "requires --kernel-manifest"):
            verify.planned_steps(kernel_timeout=21600)
        self.assertNotIn("selected-kernels", dict(verify.planned_steps()))

    def test_invalid_cli_exits_before_output_creation(self):
        cases = [(value, True, "--kernel-timeout") for value in
                 ["0", "-1", "-0", "nan", "inf", "-inf", "1e309", "invalid"]]
        cases.append(("21600", False, "--kernel-timeout requires --kernel-manifest"))
        for value, manifest, diagnostic in cases:
            with self.subTest(value=value, manifest=manifest), tempfile.TemporaryDirectory() as td:
                output = Path(td) / "must-not-exist" / "receipt"
                command = [sys.executable, "-B", str(ROOT / "scripts/verify-checkout.py"),
                           "--output", str(output), "--kernel-timeout=" + value]
                if manifest:
                    command += ["--kernel-manifest", str(Path(td) / "absent-manifest.json")]
                result = subprocess.run(command, capture_output=True, text=True, timeout=10)
                self.assertEqual(result.returncode, 2, result.stdout + result.stderr)
                self.assertIn(diagnostic, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertFalse(output.parent.exists())

    def test_invalid_budget_does_not_inspect_checkout_or_launch_steps(self):
        with tempfile.TemporaryDirectory() as td:
            output = Path(td) / "new-receipt"
            argv = ["verify-checkout.py", "--output", str(output),
                    "--kernel-manifest", "unused.json", "--kernel-timeout=nan"]
            with patch.object(sys, "argv", argv), \
                    patch.object(verify, "inputs", side_effect=AssertionError("must not inspect inputs")) as inputs, \
                    patch.object(verify, "git", side_effect=AssertionError("must not inspect Git")) as git, \
                    patch.object(verify, "run_step", side_effect=AssertionError("must not run checks")) as step, \
                    contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as raised:
                verify.main()
            self.assertEqual(raised.exception.code, 2)
            inputs.assert_not_called()
            git.assert_not_called()
            step.assert_not_called()
            self.assertFalse(output.exists())

    def receipt_fixture(self, requested=None, *, selected=True, kernel_exit=0):
        """Exercise main/plan/receipt routing with fake subprocesses; never run Lean."""
        with tempfile.TemporaryDirectory() as td:
            base = Path(td)
            root, output = base / "checkout", base / "evidence"
            root.mkdir()
            (root / "lean-toolchain").write_text("leanprover/lean4:v4.36.0-rc2\n")
            calls = []

            def fake_git(*args, **kwargs):
                return {("rev-parse", "HEAD"): "a" * 40,
                        ("rev-parse", "HEAD^{tree}"): "b" * 40,
                        ("rev-parse", "--is-shallow-repository"): "false"}.get(args, "")

            def fake_step(name, command, cwd, out, env):
                calls.append((name, command))
                if name == "selected-kernels":
                    path = out / "selected-kernels/receipt.json"
                    path.parent.mkdir()
                    path.write_text(json.dumps({"fixture_only": True, "passed": kernel_exit == 0}))
                return {"name": name, "command": command,
                        "exit_code": kernel_exit if name == "selected-kernels" else 0}

            argv = ["verify-checkout.py", "--skip-bootstrap", "--output", str(output)]
            if selected:
                argv += ["--kernel-manifest", str(root / "selected.json")]
            if requested is not None:
                argv += ["--kernel-timeout", str(requested)]
            with patch.object(sys, "argv", argv), patch.object(verify, "ROOT", root), \
                    patch.object(verify, "inputs", return_value={}), \
                    patch.object(verify, "git", side_effect=fake_git), \
                    patch.object(verify, "dependencies", return_value=[]), \
                    patch.object(verify, "checker_identity", return_value={"available": True}), \
                    patch.object(verify.repo_state, "inventory", return_value=[]), \
                    patch.object(verify, "run_step", side_effect=fake_step), \
                    contextlib.redirect_stdout(io.StringIO()):
                code = verify.main()
            return code, json.loads((output / "receipt.json").read_text()), calls

    def test_main_records_requested_and_effective_budget(self):
        for requested in [None, 21600, 1.25]:
            with self.subTest(requested=requested):
                code, receipt, calls = self.receipt_fixture(requested)
                self.assertEqual(code, 0)
                kernel = receipt["selected_kernel_verification"]
                self.assertTrue(kernel["requested"])
                self.assertEqual(kernel["requested_timeout_seconds"], requested)
                expected = 7200 if requested is None else requested
                self.assertEqual(kernel["subprocess_timeout_seconds"], expected)
                command = dict(calls)["selected-kernels"]
                self.assertEqual(float(command[command.index("--timeout") + 1]), expected)
                self.assertFalse(receipt["publication_admitted"])

    def test_no_selected_verification_records_no_effective_budget(self):
        code, receipt, calls = self.receipt_fixture(selected=False)
        self.assertEqual(code, 0)
        kernel = receipt["selected_kernel_verification"]
        self.assertFalse(kernel["requested"])
        self.assertIsNone(kernel["requested_timeout_seconds"])
        self.assertIsNone(kernel["subprocess_timeout_seconds"])
        self.assertNotIn("selected-kernels", dict(calls))

    def test_larger_budget_does_not_hide_kernel_failure(self):
        code, receipt, _ = self.receipt_fixture(21600, kernel_exit=1)
        self.assertEqual(code, 1)
        self.assertFalse(receipt["passed"])
        self.assertEqual(receipt["overall_status"], "failed")
        self.assertFalse(receipt["publication_admitted"])
        self.assertEqual(receipt["selected_kernel_verification"]["subprocess_timeout_seconds"], 21600)
        self.assertEqual(next(row for row in receipt["steps"] if row["name"] == "selected-kernels")["exit_code"], 1)


class RepairRoutingTests(unittest.TestCase):
    def test_exact_target_and_file_match(self):
        projects = active_repairs()
        target = {"name": "theorem horizontalLift_unique", "file": "PhysProof/Geometry/FiberBundle/Connection.lean"}
        self.assertEqual(repair_for(target, projects)["id"], "horizontal-lift")
        self.assertIsNone(repair_for(dict(target, file="Unrelated.lean"), projects))
        self.assertIsNone(repair_for(dict(target, name="another_theorem"), projects))

    def test_dispatch_excludes_defect_but_keeps_ordinary_work(self):
        meta = load("meta_repair_test", "meta-orchestrator.py")
        import _sorry_classify as classifier
        broken = {"name": "horizontalLift_unique", "file": "PhysProof/Geometry/FiberBundle/Connection.lean", "status": "open"}
        ordinary = {"name": "ordinary_target", "file": "PhysProof/Ordinary.lean", "status": "open"}
        projects = [{'id': 'horizontal-lift', 'decision_id': 'fixture-decision',
                     'status': 'specification-review', 'affected_targets': [broken]}]
        with patch.object(meta, "active_repairs", return_value=projects), \
             patch.object(classifier, "_active_repairs", return_value=projects), \
             patch.object(classifier, "_refused_names_cache", set()), \
             patch.object(meta, "load_statement_validation", return_value={}), \
             patch.object(meta, "load_cascade_downstream", return_value={}), \
             patch.object(meta, "consecutive_empty_dispatches", return_value=99):
            self.assertEqual(classifier.classify(broken), 'statement_finding')
            targets, skipped = meta.filter_targetable({"sorrys": [broken, ordinary]}, {})
        self.assertEqual([t["name"] for t in targets], ["ordinary_target"])
        self.assertEqual(skipped[0][1], "statement repair: horizontal-lift (fixture-decision)")

class ImportCheckerTests(unittest.TestCase):
    def test_no_import_file_does_not_hide_duplicate_report(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            (root / "PhysProof").mkdir()
            (root / "PhysProof/Empty.lean").write_text("def x := 1\n")
            (root / "PhysProof/Duplicate.lean").write_text("import Mathlib\nimport Mathlib\n")
            result = subprocess.run(["bash", str(ROOT / "scripts/check-imports.sh"), "--summary"], cwd=root, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertIn("2 files, 2 imports.", result.stdout)
            self.assertIn("Dupes: 1.", result.stdout)


class StateTests(unittest.TestCase):
    def test_generated_catalogue_is_snapshotted_but_its_inputs_remain_source(self):
        report = "dashboard/src/data/openai-math.json"
        self.assertEqual(repo_state.classify(report), "report")
        for path in ("dashboard/src/data/unknown.json", "dashboard/src/html/client-app.js",
                     "META/openai-math-review-2026-10-06/integration.json"):
            self.assertEqual(repo_state.classify(path), "source")
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            (root / report).parent.mkdir(parents=True)
            (root / report).write_text('{"generated": true}')
            with patch.object(repo_state, "tracked", return_value=[report]):
                rows = repo_state.inventory(root)
            self.assertEqual(len(rows), 1)
            self.assertEqual(rows[0]["path"], report)
            self.assertEqual(rows[0]["kind"], "report")
            self.assertEqual(rows[0]["sha256"], verify.sha(root / report))

    def test_research_never_classified_disposable_by_suffix(self):
        for path in [".sorry-db", ".refuted-axioms.json", ".proposals.json", ".new-finding-report.json", ".session-loop-stops.log"]:
            self.assertEqual(repo_state.classify(path), "research-state")
        self.assertEqual(repo_state.classify("JOURNAL/session-920.md"), "source")
        self.assertEqual(repo_state.classify(".sysmetrics.lock"), "local")
        self.assertEqual(repo_state.classify(".proof-kind-summary.json"), "report")
        self.assertEqual(repo_state.classify(".build.yml"), "configuration")

    def test_statement_regressions_stay_wired(self):
        result = subprocess.run([sys.executable, str(ROOT / "scripts/statement-repairs.py"), "--check"], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
