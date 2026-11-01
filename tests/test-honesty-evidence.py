#!/usr/bin/env python3
"""Content-bound census controls; fake compiler artifacts are explicitly fixtures.

Actual file bytes and temporary Git repositories exercise binding invalidation.
Only toolchain discovery is stubbed. No Lean process, live registry or store is
changed, and these tests do not assert source-to-artifact correspondence.
"""
import contextlib
import copy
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

SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"
sys.path.insert(0, str(SCRIPTS))
import _honesty_binding as binding


def load_script(name):
    spec = importlib.util.spec_from_file_location(name.replace("-", "_"), SCRIPTS / (name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


census = load_script("axiom-closure-census")


def git(root, *args):
    result = subprocess.run(["git", "-c", "commit.gpgsign=false", "-c",
                             "core.hooksPath=/dev/null", *args], cwd=root,
                            capture_output=True, text=True, check=True)
    return result.stdout.strip()


def init_repo(root):
    git(root, "init", "--quiet")
    git(root, "config", "user.name", "Fixture")
    git(root, "config", "user.email", "fixture@example.invalid")


def write(root, name, text):
    path = root / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)
    return path


class ContentEvidenceTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        init_repo(self.root)
        write(self.root, "PhysProof.lean", "import PhysProof.A\nimport PhysProof.Empty\n")
        write(self.root, "PhysProof/A.lean", "theorem good : True := True.intro\n")
        write(self.root, "PhysProof/Empty.lean", "-- no declarations\n")
        write(self.root, "lean-toolchain", "leanprover/lean4:v4.36.0-rc2\n")
        write(self.root, "lakefile.toml", 'name = "PhysProof"\n')
        dep = self.root / ".lake/packages/dependency"
        dep.mkdir(parents=True)
        init_repo(dep)
        write(dep, "Dependency.lean", "theorem lemma : True := True.intro\n")
        git(dep, "add", "Dependency.lean")
        git(dep, "commit", "--quiet", "-m", "fixture dependency")
        rev = git(dep, "rev-parse", "HEAD")
        write(dep, ".lake/build/lib/lean/Dependency.olean", "dependency artifact fixture")
        write(self.root, "lake-manifest.json", json.dumps({"packages": [
            {"type": "git", "name": "dependency", "rev": rev}]}))
        for name in ("axiom-closure-census.py", "_honesty_binding.py"):
            write(self.root, "scripts/" + name, (SCRIPTS / name).read_text())
        git(self.root, "add", "PhysProof.lean", "PhysProof", "lean-toolchain", "lakefile.toml",
            "lake-manifest.json", "scripts")
        git(self.root, "commit", "--quiet", "-m", "fixture sources")
        for name in ("PhysProof", "PhysProof/A", "PhysProof/Empty"):
            for extension in (".olean", ".ilean"):
                write(self.root, ".lake/build/lib/lean/" + name + extension,
                      "fixture only: " + name + extension)
        self.stack = contextlib.ExitStack()
        self.addCleanup(self.stack.close)
        self.toolchain = {"executables": {"lean": {"sha256": "fixture-toolchain"}}}
        self.stack.enter_context(patch.object(binding, "toolchain_inventory", return_value=self.toolchain))
        self.stack.enter_context(patch.dict(os.environ, {"LEAN_PATH": ""}))
        self.before = binding.capture_binding(self.root)
        self.assertTrue(self.before["complete"], self.before["errors"])
        self.c, self.p = self.make_pair(self.before)

    def make_pair(self, inputs):
        c = {"query_scope": census.QUERY_SCOPE, "generated": "2026-10-31T00:00:00Z",
             "lean_max_mtime": 1.0, "olean_max_mtime": 2.0,
             "scanned": 2, "pure": 1, "impure_count": 1,
             "impure": {"Fixture.open": {"module": "PhysProof.A", "axioms": ["sorryAx"]}},
             "carriers": {"sorryAx": ["Fixture.open"]},
             "module_totals": {"PhysProof.A": {"pure": 1, "impure": 1}},
             "binding": copy.deepcopy(inputs), "binding_sha256": binding.digest_json(inputs),
             "coverage": {"complete": True, "query_scope": census.QUERY_SCOPE,
                          "modules": binding.expected_modules(inputs), "declarations": 2}}
        p = {"query_scope": census.QUERY_SCOPE, "lean_max_mtime": 1.0,
             "pure_names": ["Fixture.good"], "pure_modules": {"Fixture.good": "PhysProof.A"},
             "binding_sha256": c["binding_sha256"]}
        self.resign(c, p)
        return c, p

    def resign(self, c=None, p=None):
        c, p = (self.c if c is None else c), (self.p if p is None else p)
        c["census_id"] = p["census_id"] = binding.pair_id(c, p)

    def status(self):
        return census.census_status(self.c, self.p, root=self.root)

    def assert_unknown(self):
        status = self.status()
        self.assertFalse(status["current"], status)
        self.assertEqual(status["status"], "unverified")
        self.assertFalse(status["coverage"]["complete"])
        self.assertTrue(status["reasons"])

    def same_mtime_edit(self, path):
        stat = path.stat()
        path.write_bytes(path.read_bytes() + b"changed")
        os.utime(path, ns=(stat.st_atime_ns, stat.st_mtime_ns))

    def test_valid_data_is_current_but_not_a_source_rebuild_or_kernel_certificate(self):
        status = self.status()
        self.assertTrue(status["current"], status["reasons"])
        self.assertEqual(status["source_to_artifact_correspondence"], "not-established-by-census")
        evidence = binding.declaration_evidence(self.c, self.p, "Fixture.good")
        self.assertEqual(evidence["status"], "pure")
        self.assertEqual(evidence["axiom_policy"], "standard-only")
        self.assertIsNone(evidence["axioms"])
        self.assertEqual(evidence["extra_axioms"], [])
        self.assertEqual(binding.declaration_evidence(self.c, self.p, "absent")["status"], "unknown")

    def test_assume_unchanged_cannot_claim_source_matches_commit(self):
        git(self.root, "update-index", "--assume-unchanged", "PhysProof/A.lean")
        self.same_mtime_edit(self.root / "PhysProof/A.lean")
        self.assertEqual(git(self.root, "status", "--porcelain", "--", "PhysProof/A.lean"), "")
        after = binding.capture_binding(self.root)
        self.assertFalse(after["source"]["worktree_matches_head"])
        self.assert_unknown()

    def test_worktree_symlink_cannot_claim_source_matches_commit(self):
        source = self.root / "PhysProof/A.lean"
        original = source.read_text()
        source.unlink()
        write(self.root, "external-source.lean", original)
        source.symlink_to(self.root / "external-source.lean")
        after = binding.capture_binding(self.root)
        self.assertFalse(after["source"]["worktree_matches_head"])

    def test_source_edit_with_preserved_mtime_is_unknown(self):
        self.same_mtime_edit(self.root / "PhysProof/A.lean")
        self.assert_unknown()

    def test_root_import_edit_with_preserved_mtime_is_unknown(self):
        self.same_mtime_edit(self.root / "PhysProof.lean")
        self.assert_unknown()

    def test_transplanted_project_artifact_with_preserved_mtime_is_unknown(self):
        self.same_mtime_edit(self.root / ".lake/build/lib/lean/PhysProof/A.olean")
        self.assert_unknown()

    def test_transplanted_dependency_artifact_is_unknown(self):
        self.same_mtime_edit(self.root / ".lake/packages/dependency/.lake/build/lib/lean/Dependency.olean")
        self.assert_unknown()

    def test_changed_dependency_source_is_unknown(self):
        self.same_mtime_edit(self.root / ".lake/packages/dependency/Dependency.lean")
        self.assert_unknown()

    def test_changed_dependency_revision_is_unknown_even_with_new_pair(self):
        dep = self.root / ".lake/packages/dependency"
        git(dep, "commit", "--allow-empty", "--quiet", "-m", "another revision")
        now = binding.capture_binding(self.root)
        self.c, self.p = self.make_pair(now)
        self.assert_unknown()
        self.assertIn("dependency revision differs", " ".join(now["errors"]))

    def test_changed_pin_is_unknown(self):
        self.same_mtime_edit(self.root / "lean-toolchain")
        self.assert_unknown()

    def test_changed_toolchain_binary_is_unknown(self):
        self.toolchain["executables"]["lean"]["sha256"] = "different-binary"
        self.assert_unknown()

    def test_new_source_module_is_unknown(self):
        write(self.root, "PhysProof/Added.lean", "theorem added : True := True.intro\n")
        self.assert_unknown()

    def test_omitted_zero_declaration_module_is_unknown_even_with_consistent_counts(self):
        self.c["coverage"]["modules"].remove("PhysProof.Empty")
        self.resign()
        self.assert_unknown()

    def test_missing_or_corrupt_sibling_is_unknown(self):
        for value in (None, {}, [], "bad", {"pure_names": []}):
            with self.subTest(value=value):
                self.p = value
                self.assert_unknown()

    def test_explicit_missing_sibling_cannot_fall_back_to_an_unrelated_root_file(self):
        write(self.root, ".axiom-closure-pure.json", json.dumps(self.p))
        status = census.census_status(self.c, None, root=self.root)
        self.assertFalse(status["current"])

    def test_omitted_root_module_is_unknown(self):
        self.c["coverage"]["modules"].remove("PhysProof")
        self.resign()
        self.assert_unknown()

    def test_changed_pure_module_cannot_borrow_another_modules_pure_decl(self):
        self.p["pure_modules"]["Fixture.good"] = "PhysProof.Empty"
        self.resign()
        self.assert_unknown()

    def test_empty_census_fails_even_when_its_arithmetic_is_consistent(self):
        self.c.update(scanned=0, pure=0, impure_count=0, impure={}, carriers={}, module_totals={})
        self.c["coverage"]["declarations"] = 0
        self.p.update(pure_names=[], pure_modules={})
        self.resign()
        self.assert_unknown()

    def test_old_mtime_only_cache_is_unverified(self):
        self.c.pop("binding")
        self.assert_unknown()

    def test_internal_missing_row_count_mismatch_is_unknown(self):
        self.c["scanned"] += 1
        self.c["coverage"]["declarations"] += 1
        self.resign()
        self.assert_unknown()

    def test_changed_inputs_during_status_guard_fail_closed(self):
        after = dict(self.before, changed=True)
        with patch.object(census, "capture_binding", side_effect=[self.before, after]):
            self.assert_unknown()

    def test_mixed_generation_pair_is_unknown(self):
        self.p["census_id"] = "0" * 64
        self.assert_unknown()

    def test_missing_project_artifact_is_unknown(self):
        (self.root / ".lake/build/lib/lean/PhysProof/A.olean").unlink()
        self.assert_unknown()

    def test_query_parser_rejects_truncation_duplicate_and_bad_rows(self):
        good = ("CENSUS_START\nSCANNED\t1\nPURE\t1\nMODULE\tPhysProof\n"
                "PURE_NAME\tFixture.good\tPhysProof\nCENSUS_END\n")
        self.assertEqual(census.parse_query_output(good)["scanned"], 1)
        for bad in (good.replace("CENSUS_END\n", ""),
                    good.replace("PURE\t1", "PURE\t1\nPURE\t1"),
                    good.replace("CENSUS_END", "PURE_NAME\tFixture.good\tPhysProof\nCENSUS_END"),
                    good.replace("PURE_NAME\tFixture.good\tPhysProof", "PURE_NAME\tFixture.good")):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                census.parse_query_output(bad)


class ConsumerUnknownTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)

    def test_classifier_keeps_raw_form_but_withholds_confirmed_headline(self):
        mod = load_script("classify-proof-kind")
        db = {"sorrys": [{"file": "PhysProof/A.lean", "name": "theorem good", "line": 1,
                         "status": "done"}], "stats": {"done": 1}}
        dbpath = write(self.root, ".sorry-db", json.dumps(db))
        report = self.root / "summary.json"
        sets = {"specified_headline_set": set(), "axiom_discharged_set": set(),
                "vacuous_set": set(), "vacuous_by_source": {}}
        with patch.object(mod, "SORRY_DB", str(dbpath)), patch.object(mod, "SUMMARY_PATH", str(report)), \
                patch.object(mod, "ensure_fresh_reports", return_value=[]), \
                patch.object(mod, "build_classifier", return_value=(lambda entry: "genuine", sets)), \
                patch.object(mod, "_load_census_evidence", return_value=({}, {}, {"current": False, "reasons": ["missing evidence"]})), \
                patch("sys.argv", ["classify-proof-kind.py", "--summary"]), \
                contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(mod.main(), 0)
        summary = json.loads(report.read_text())
        persisted = json.loads(dbpath.read_text())
        self.assertEqual(summary["proof_form_counts"]["genuine"], 1)
        self.assertEqual(summary["honest_genuine_count"], 0)
        self.assertEqual(summary["headline_done"], 0)
        self.assertEqual(summary["unverified_done_count"], 1)
        self.assertIsNone(summary["confirmed_headline_done"])
        self.assertIsNone(summary["confirmed_genuine_count"])
        self.assertFalse(summary["counts_complete"])
        self.assertEqual(persisted["sorrys"][0]["status"], "done")
        self.assertEqual(persisted["sorrys"][0]["proof_form_kind"], "genuine")
        self.assertEqual(persisted["sorrys"][0]["proof_evidence_status"], "unverified")

    def test_unique_module_lookup_keeps_custom_axioms_and_rejects_missing_or_ambiguous_names(self):
        mod = load_script("classify-proof-kind")
        c = {"impure": {"Fixture.assumed": {"module": "PhysProof.A", "axioms": ["Research.postulate"]}}}
        p = {"pure_modules": {"Fixture.good": "PhysProof.A", "Other.good": "PhysProof.B"}}
        entry = {"name": "theorem good", "file": "PhysProof/A.lean"}
        self.assertEqual(mod._entry_closure(entry, c, p, True), ("pure-kernel-census", []))
        self.assertEqual(mod._entry_closure(dict(entry, name="theorem assumed"), c, p, True),
                         ("non-kernel-axioms", ["Research.postulate"]))
        self.assertEqual(mod._entry_closure(dict(entry, name="theorem absent"), c, p, True),
                         ("unverified", None))
        p["pure_modules"]["Another.good"] = "PhysProof.A"
        self.assertEqual(mod._entry_closure(entry, c, p, True), ("unverified", None))

    def test_missing_or_corrupt_census_reports_unknown_never_pure(self):
        mod = load_script("genuine-closure-check")
        write(self.root, ".sorry-db", json.dumps({"sorrys": [
            {"proof_kind": "genuine", "status": "done", "name": "theorem good", "file": "PhysProof/A.lean"}]}))
        for bad in (None, "{broken", "[]", json.dumps({"impure": {}})):
            with self.subTest(bad=bad), contextlib.ExitStack() as stack:
                if bad is not None:
                    write(self.root, ".axiom-closure-census.json", bad)
                for attr, value in (("PROJECT_DIR", str(self.root)), ("SORRY_DB", str(self.root / ".sorry-db")),
                                    ("CENSUS", str(self.root / ".axiom-closure-census.json")),
                                    ("PURE", str(self.root / "missing-pure.json")),
                                    ("REPORT", str(self.root / "report.json"))):
                    stack.enter_context(patch.object(mod, attr, value))
                stack.enter_context(patch("sys.argv", ["genuine-closure-check.py", "--summary"]))
                stack.enter_context(contextlib.redirect_stderr(io.StringIO()))
                self.assertEqual(mod.main(), 0)
                report = json.loads((self.root / "report.json").read_text())
                self.assertEqual((report["pure"], report["impure"], report["unknown"]), (0, 0, 1))
                self.assertEqual(report["evidence_status"], "unverified")


if __name__ == "__main__":
    unittest.main(verbosity=2)
