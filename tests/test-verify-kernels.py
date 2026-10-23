#!/usr/bin/env python3
"""Fail-closed controls for selected kernel receipts; no Lean download or replay."""
import contextlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("verify_kernels", ROOT / "scripts/verify-kernels.py")
verify = importlib.util.module_from_spec(spec)
spec.loader.exec_module(verify)
sys.path.insert(0, str(ROOT / "scripts"))
checkout_spec = importlib.util.spec_from_file_location("verify_checkout", ROOT / "scripts/verify-checkout.py")
checkout = importlib.util.module_from_spec(checkout_spec)
checkout_spec.loader.exec_module(checkout)


def write_export(path, name="result", kind="thm"):
    records = [{"meta": {"lean": {"version": "4.36.0-rc1", "githash": "fixture"}}},
               {"in": 1, "str": {"pre": 0, "str": "Fixture"}},
               {"in": 2, "str": {"pre": 1, "str": name}},
               {kind: {"name": 2, "type": 1, "value": 2, "levelParams": []}}]
    path.write_text("\n".join(json.dumps(r) for r in records) + "\n")


class ManifestTests(unittest.TestCase):
    def test_empty_invalid_duplicate_and_unknown_keys_rejected(self):
        baseline = {"schema_version": 1, "modules": ["Fixture"], "theorems": ["Fixture.result"]}
        with tempfile.TemporaryDirectory() as td:
            path = Path(td) / "manifest.json"
            for change in ({"theorems": []}, {"modules": []}, {"theorems": ["--ignore-missing"]},
                           {"theorems": ["A", "A"]}, {"theorems": ["A; touch file"]},
                           {"modules": "Fixture"}, {"schema_version": 2}, {"schema_version": True},
                           {"skip_checkers": []}):
                path.write_text(json.dumps(baseline | change))
                with self.subTest(change=change), self.assertRaises(ValueError):
                    verify.manifest_data(path)
            path.write_text(json.dumps(baseline))
            self.assertEqual(verify.manifest_data(path), baseline)

    def test_requested_name_must_be_an_exported_theorem(self):
        with tempfile.TemporaryDirectory() as td:
            path = Path(td) / "export"
            for name, kind in [("wrong", "thm"), ("result", "axiom"), ("result", "def")]:
                write_export(path, name, kind)
                with self.subTest(name=name, kind=kind), self.assertRaises(ValueError):
                    verify.export_identity(path, ["Fixture.result"])
            write_export(path)
            row = verify.export_identity(path, ["Fixture.result"])
            self.assertEqual(row["sha256"], verify.sha(path))
            self.assertEqual(row["selected_theorems"][0]["declaration"]["type"], 1)

    def test_import_scope_and_environment_cannot_disable_sandbox(self):
        prefix, root = Path("/tools"), Path("/source")
        with patch.dict(os.environ, {"LAKE_CHECK_EXPORT": "1", "LD_PRELOAD": "evil", "LEAN_PATH": "evil"}):
            env = verify.clean_env(prefix, Path("/usr/bin/bwrap"))
        self.assertNotIn("LAKE_CHECK_EXPORT", env)
        self.assertNotIn("LD_PRELOAD", env)
        self.assertNotIn("LEAN_PATH", env)
        command = verify.sandbox(root, prefix, Path("/usr/bin/bwrap"), ["leanexport", "Fixture"])
        self.assertIn("--unshare-all", command)
        self.assertIn("--clearenv", command)
        self.assertNotIn("--share-net", command)
        self.assertNotIn("--bind", command)


class ReceiptTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.base = Path(self.tmp.name)
        self.root = self.base / "repo"
        (self.root / ".lake").mkdir(parents=True)
        self.manifest = self.base / "manifest.json"
        self.manifest.write_text(json.dumps({"schema_version": 1, "modules": ["Fixture"],
                                              "theorems": ["Fixture.result"]}))
        self.binary = self.base / "executable"
        self.binary.write_text("fixture executable")
        self.bins = {name: self.binary for name in ["lake", "leanexport", "bwrap", *verify.CHECKERS.values()]}
        self.source_file = self.root / "Fixture.lean"
        self.source_file.write_text("theorem result : True := True.intro\n")
        self.source = {"commit": "a" * 40, "tree": "b" * 40, "files": {"Fixture.lean": verify.sha(self.source_file)}}
        self.patches = [
            patch.object(verify, "git", return_value=""),
            patch.object(verify, "source_snapshot", return_value=self.source),
            patch.object(verify, "dependencies", return_value=[{"name": "dep", "revision": "d" * 40}]),
            patch.object(verify, "artifact_snapshot", return_value={"Fixture.olean": "e" * 64}),
            patch.object(verify, "trusted_toolchain", return_value={"lib/runtime": "fixture hash"}),
            patch.object(verify, "private_sources", side_effect=self.private),
            patch.object(verify, "toolchain", return_value=(self.base, self.bins, {
                "pin": "leanprover/lean4:v4.36.0-rc1",
                "lean": {"version": "4.36.0-rc1", "githash": "fixture"}, "binaries": {
                    n: {"path": str(p), "sha256": verify.sha(p)} for n, p in self.bins.items()}})),
        ]
        self.mocks = [p.start() for p in self.patches]
        self.mode = "ok"
        self.threads = 2

    def tearDown(self):
        for p in reversed(self.patches):
            p.stop()
        self.tmp.cleanup()

    @contextlib.contextmanager
    def private(self, root, output, snapshot, dependencies, receipt):
        receipt["dependency_sources"] = {}
        receipt["omitted_compiled_inputs"] = {".": {}}
        overrides = root / ".kernel-packages.json"
        overrides.write_text("{}")
        receipt["package_overrides"] = {"sha256": verify.sha(overrides)}
        yield root

    def stage(self, name, command, root, output, env, timeout, export=False):
        log = output / f"{name}.log"
        code = 0
        self.assertEqual(env["LEAN_NUM_THREADS"], str(self.threads))
        if name == "rebuild":
            self.assertEqual(command[command.index("LEAN_NUM_THREADS") + 1], str(self.threads))
            self.assertNotIn("--no-build", command)
            self.assertIn("--no-cache", command)
            self.assertIn("LAKE_ARTIFACT_CACHE", command)
            self.assertIn("false", command)
            self.assertIn("--offline", command)
            self.assertIn("scripts/lake-build.sh", command)
        if name == "export":
            write_export(output / "selected.ndjson", "wrong" if self.mode == "missing" else "result")
            if self.mode == "metadata":
                path = output / "selected.ndjson"
                path.write_text(path.read_text().replace("4.36.0-rc1", "4.35.0"))
        if name == "paranoid":
            self.assertIn("--paranoid", command)
            self.assertTrue(any(arg.startswith("--from-export=") for arg in command))
            log.write_text("\n".join(f"{n} kernel accepts the solution" for n in verify.CHECKERS
                                     if self.mode != "excluded" or n != "con-ron") + "\nUses no axioms\n")
            if self.mode == "reject":
                code = 1
            if self.mode == "mutated-export":
                with (output / "selected.ndjson").open("a") as f:
                    f.write("{}\n")
            if self.mode == "mutated-binary":
                self.binary.write_text("changed")
            if self.mode == "mutated-private-source":
                self.source_file.write_text("different theorem")
            if self.mode == "mutated-manifest":
                self.manifest.write_text("{}")
        else:
            log.write_text("fixture stage\n")
        return {"name": name, "command": command, "exit_code": code, "log": log.name,
                "log_sha256": verify.sha(log)}

    def run_case(self, mode="ok", **kwargs):
        self.mode = mode
        self.threads = kwargs.get("threads", 2)
        with patch.object(verify, "run_stage", side_effect=self.stage):
            receipt = verify.verify(self.root, self.manifest, self.base / "receipt", **kwargs)
        stored = json.loads((self.base / "receipt/receipt.json").read_text())
        self.assertEqual(stored, receipt)
        self.assertEqual((self.base / "receipt/receipt.sha256").read_text().split()[0],
                         verify.sha(self.base / "receipt/receipt.json"))
        return receipt

    def test_success_is_bound_to_names_source_export_and_every_checker(self):
        row = self.run_case()
        self.assertTrue(row["passed"])
        self.assertTrue(row["commit_bound"])
        self.assertEqual(row["source_before"], self.source)
        self.assertEqual(row["manifest"]["theorems"], ["Fixture.result"])
        self.assertEqual(set(row["checker_acceptance"]), set(verify.CHECKERS))
        self.assertIn("not the entire project", row["scope"])

    def test_positive_threads_are_explicit_and_recorded(self):
        row = self.run_case(threads=6)
        self.assertTrue(row["passed"])
        self.assertEqual(row["resources"]["lean_num_threads"], 6)

    def test_nonpositive_threads_fail_before_running(self):
        self.assertFalse(self.run_case(threads=0)["passed"])

    def test_private_source_mutation_fails(self):
        self.assertFalse(self.run_case("mutated-private-source")["passed"])

    def test_runtime_mutation_fails(self):
        self.mocks[4].side_effect = [{"runtime": "old"}, {"runtime": "new"}]
        self.assertFalse(self.run_case()["passed"])

    def test_no_success_with_checker_failure(self):
        self.assertFalse(self.run_case("reject")["passed"])

    def test_no_success_with_one_excluded_checker(self):
        self.assertFalse(self.run_case("excluded")["passed"])

    def test_no_success_with_missing_name(self):
        self.assertFalse(self.run_case("missing")["passed"])

    def test_export_toolchain_metadata_must_match(self):
        self.assertFalse(self.run_case("metadata")["passed"])

    def test_manifest_mutation_fails(self):
        self.assertFalse(self.run_case("mutated-manifest")["passed"])

    def test_export_mutation_fails(self):
        self.assertFalse(self.run_case("mutated-export")["passed"])

    def test_binary_mutation_fails(self):
        self.assertFalse(self.run_case("mutated-binary")["passed"])

    def test_source_mutation_fails(self):
        self.mocks[1].side_effect = [self.source, self.source | {"commit": "f" * 40}]
        self.assertFalse(self.run_case()["passed"])

    def test_artifact_mutation_fails(self):
        self.mocks[3].side_effect = [{"Fixture.olean": "old"}, {"Fixture.olean": "new"}]
        self.assertFalse(self.run_case()["passed"])

    def test_dependency_mutation_fails(self):
        self.mocks[2].side_effect = [[{"revision": "old"}], [{"revision": "new"}]]
        self.assertFalse(self.run_case()["passed"])

    def test_dirty_checkout_requires_explicit_working_tree_mode(self):
        self.mocks[0].return_value = " M Fixture.lean"
        self.assertFalse(self.run_case()["passed"])

    def test_working_tree_mode_does_not_claim_commit_binding(self):
        self.mocks[0].return_value = " M Fixture.lean"
        row = self.run_case(allow_dirty=True)
        self.assertTrue(row["passed"])
        self.assertFalse(row["commit_bound"])


class PrivateRebuildTests(unittest.TestCase):
    def test_copy_only_recorded_source_never_artifacts_or_traces(self):
        with tempfile.TemporaryDirectory() as td:
            root, output = Path(td) / "source", Path(td) / "receipt"
            (root / ".lake/build").mkdir(parents=True)
            output.mkdir()
            (root / "lake-manifest.json").write_text('{"packages": []}')
            (root / "Fixture.lean").write_text("theorem result : 2 + 2 = 4 := rfl")
            for name in ("Fixture.olean", "Fixture.olean.hash", "Fixture.trace"):
                (root / ".lake/build" / name).write_text("forged artifact and sidecars")
            snapshot = {"files": {"Fixture.lean": verify.sha(root / "Fixture.lean")}}
            receipt = {}
            with verify.private_sources(root, output, snapshot, [], receipt) as private:
                self.assertEqual((private / "Fixture.lean").read_bytes(), (root / "Fixture.lean").read_bytes())
                self.assertEqual(list((private / ".lake").rglob("*.olean*")), [])
                self.assertEqual(list((private / ".lake").rglob("*.trace")), [])
            self.assertTrue((output / "rebuild/Fixture.lean").is_file())

    def test_copy_rejects_changed_source(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            (root / "Fixture.lean").write_text("changed")
            with self.assertRaisesRegex(ValueError, "Source changed"):
                verify.copy_sources(root, root / "copy", {"files": {"Fixture.lean": "wrong hash"}})

    def test_tracked_historical_compiled_artifacts_are_recorded_but_not_copied(self):
        with tempfile.TemporaryDirectory() as td:
            root, output = Path(td) / "source", Path(td) / "receipt"
            (root / "META").mkdir(parents=True)
            (root / "widget/js").mkdir(parents=True)
            output.mkdir()
            (root / "lake-manifest.json").write_text('{"packages": []}')
            names = ["META/old.olean", "META/old.olean.hash", "META/old.ilean", "META/old.o"]
            retained = ["widget/js/lake.trace", "widget/js/index.js"]
            for name in names + retained:
                (root / name).write_text("preserved historical bytes")
            snapshot = {"files": {name: verify.sha(root / name) for name in names + retained}}
            receipt = {}
            with verify.private_sources(root, output, snapshot, [], receipt) as private:
                self.assertEqual(receipt["omitted_compiled_inputs"],
                                 {".": {name: snapshot["files"][name] for name in names}})
                for name in names:
                    self.assertFalse((private / name).exists())
                    self.assertEqual(verify.sha(root / name), snapshot["files"][name])
                for name in retained:
                    self.assertEqual(verify.sha(private / name), snapshot["files"][name])


class ProcessTests(unittest.TestCase):
    def test_missing_executable_is_a_recorded_failure(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            row = verify.run_stage("absent", [str(root / "missing-command")],
                                   root, root, os.environ.copy(), 1)
            self.assertEqual(row["exit_code"], 127)
            self.assertTrue((root / "absent.log").read_text())

    def test_timeout_is_recorded_and_process_stops(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            row = verify.run_stage("timeout", [sys.executable, "-c", "import time; time.sleep(10)"],
                                   root, root, os.environ.copy(), 0.05)
            self.assertEqual(row["exit_code"], 124)
            self.assertTrue(row["timed_out"])

    def test_lock_wait_is_bounded(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            with verify.build_lock(root, 0):
                with self.assertRaises(TimeoutError):
                    with verify.build_lock(root, 0):
                        self.fail("Should not acquire held lock")


class CheckoutIntegrationTests(unittest.TestCase):
    def test_selected_replay_runs_before_report_mutation(self):
        steps = checkout.planned_steps(False, Path("/manifest.json"), Path("/receipt"))
        self.assertEqual([name for name, _ in steps[:3]], ["build", "selected-kernels", "statement-regressions"])
        self.assertEqual(steps[1][1][-4:], ["--manifest", "/manifest.json", "--output", "/receipt"])

    def test_bundle_identity_has_hash_and_no_legacy_requirement(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            (root / "lean-toolchain").write_text("leanprover/lean4:v4.36.0-rc1\n")
            checker = root / "leanchecker"
            checker.write_text("checker fixture")
            checker.chmod(0o755)
            with patch.object(checkout.subprocess, "check_output", return_value=str(root / "lean")):
                row = checkout.checker_identity(root)
                self.assertTrue(row["available"])
                self.assertEqual(row["source"], "toolchain-bundle")
                self.assertEqual(row["sha256"], checkout.sha(checker))
                checker.chmod(0o644)
                self.assertFalse(checkout.checker_identity(root)["available"])


if __name__ == "__main__":
    unittest.main()
