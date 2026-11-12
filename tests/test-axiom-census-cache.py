#!/usr/bin/env python3
"""Cache-pair regressions; all writes are temporary and the Lean query is faked.

s920 (R1 of META/s920-header-freshness/DESIGN.md) adds the build to the
cache key, the refusals (stale/missing .ilean, held build lock, a tree that
moves mid-query) and `--publish-mode` (exit 4 on every refusal or failure).
Every filesystem probe the census makes is patched here, so no case reads
the real .lake tree or takes the real build lock.
"""
import contextlib
import copy
from datetime import datetime
import fcntl
import importlib.util
import io
import json
import os
from pathlib import Path
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "scripts/axiom-closure-census.py"
SPEC = importlib.util.spec_from_file_location("axiom_closure_census", SCRIPT)
census_tool = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(census_tool)

MTIME = 1000.0
# Newest olean when the fixture census was measured: before its `generated`.
OLEAN = datetime.fromisoformat("2026-09-21T00:00:00+00:00").timestamp()
CENSUS = {
    "query_scope": census_tool.QUERY_SCOPE,
    "generated": "2026-09-22T00:00:00+00:00",
    "lean_max_mtime": MTIME,
    "scanned": 3,
    "pure": 2,
    "impure_count": 1,
    "impure": {
        "PhysProof.assumed": {
            "module": "PhysProof.M", "axioms": ["PhysProof.assumption"]
        }
    },
    "carriers": {"PhysProof.assumption": ["PhysProof.assumed"]},
    "module_totals": {"PhysProof.M": {"pure": 2, "impure": 1}},
}
BINDING = {"complete": True, "errors": [], "source": {"files": {
    "PhysProof.lean": "root", "PhysProof/M.lean": "module"}}}
CENSUS.update({"olean_max_mtime": OLEAN, "binding": BINDING,
               "binding_sha256": census_tool.binding_digest(BINDING),
               "coverage": {"complete": True, "query_scope": census_tool.QUERY_SCOPE,
                            "modules": ["PhysProof", "PhysProof.M"], "declarations": 3}})
PURE = {"query_scope": census_tool.QUERY_SCOPE, "lean_max_mtime": MTIME,
        "pure_names": ["PhysProof.a", "PhysProof.b"],
        "pure_modules": {"PhysProof.a": "PhysProof.M", "PhysProof.b": "PhysProof.M"},
        "binding_sha256": CENSUS["binding_sha256"]}
CENSUS["census_id"] = PURE["census_id"] = census_tool.pair_id(CENSUS, PURE)


class CachePairTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.census_path = Path(self.temp.name) / "census.json"
        self.pure_path = Path(self.temp.name) / "pure.json"
        self.stack = contextlib.ExitStack()
        self.addCleanup(self.stack.close)
        self.stack.enter_context(patch.object(census_tool, "CENSUS_PATH", self.census_path))
        self.stack.enter_context(patch.object(census_tool, "PURE_PATH", self.pure_path))
        self.stack.enter_context(patch.object(census_tool, "lean_max_mtime", return_value=MTIME))
        self.olean = self.stack.enter_context(
            patch.object(census_tool, "olean_max_mtime", return_value=OLEAN))
        self.ileans = self.stack.enter_context(
            patch.object(census_tool, "ilean_freshness", return_value=([], [])))
        self.lock = self.stack.enter_context(
            patch.object(census_tool, "build_lock_held", return_value=False))
        self.binding = self.stack.enter_context(
            patch.object(census_tool, "capture_binding", return_value=copy.deepcopy(BINDING)))
        self.argv = self.stack.enter_context(patch("sys.argv", [str(SCRIPT)]))
        self.write_pair()

    def publish_mode(self):
        self.stack.enter_context(patch("sys.argv", [str(SCRIPT), "--publish-mode"]))

    def write_pair(self, census=None, pure=None):
        self.census_path.write_text(json.dumps(CENSUS if census is None else census))
        self.pure_path.write_text(json.dumps(PURE if pure is None else pure))

    def run_main(self, query_ok=True):
        fresh = copy.deepcopy(CENSUS)
        fresh["generated"] = "2026-09-22T01:00:00+00:00"
        fresh["_pure_names"] = list(PURE["pure_names"])
        fresh["_pure_modules"] = dict(PURE["pure_modules"])
        stdout, stderr = io.StringIO(), io.StringIO()
        with patch.object(census_tool, "run_query",
                          return_value=fresh if query_ok else None) as query, \
                contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
            result = census_tool.main()
        self.query_calls = query.call_count
        return result, stdout.getvalue(), stderr.getvalue()

    def snapshot(self):
        return (self.census_path.read_bytes(), self.pure_path.read_bytes())

    def assert_refused(self, code, stale_cache=True):
        """The run refuses with `code`, never queries Lean, writes nothing."""
        if stale_cache:
            self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
        before = self.snapshot()
        result, _, stderr = self.run_main()
        self.assertEqual(result, code, stderr)
        self.assertEqual(self.query_calls, 0)
        self.assertIn("REFUSED", stderr)
        self.assertEqual(self.snapshot(), before)

    def assert_rebuilt(self):
        result, stdout, _ = self.run_main()
        self.assertEqual(result, 0)
        self.assertIn("(fresh)", stdout)
        written = json.loads(self.pure_path.read_text())
        self.assertEqual(written["pure_names"], PURE["pure_names"])
        self.assertEqual(written["pure_modules"], PURE["pure_modules"])
        self.assertTrue(census_tool.census_status()["current"])
        self.assertEqual(json.loads(self.census_path.read_text())["generated"],
                         "2026-09-22T01:00:00+00:00")

    def test_missing_pure_file_rebuilds_instead_of_reusing_census(self):
        self.pure_path.unlink()
        self.assert_rebuilt()

    def test_current_consistent_pair_is_reused_without_writes(self):
        before = (self.census_path.read_bytes(), self.pure_path.read_bytes())
        result, stdout, _ = self.run_main(query_ok=False)
        self.assertEqual(result, 0)
        self.assertIn("(cached)", stdout)
        self.assertEqual((self.census_path.read_bytes(), self.pure_path.read_bytes()), before)

    def test_stale_pure_file_rebuilds(self):
        self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
        self.assert_rebuilt()

    def test_namespace_scoped_cache_rebuilds(self):
        for stale_part in ("census", "pure"):
            with self.subTest(stale_part=stale_part):
                census, pure = copy.deepcopy(CENSUS), copy.deepcopy(PURE)
                (census if stale_part == "census" else pure).pop("query_scope")
                self.write_pair(census=census, pure=pure)
                self.assert_rebuilt()

    def test_short_pure_file_rebuilds(self):
        self.write_pair(pure=dict(PURE, pure_names=["PhysProof.a"]))
        self.assert_rebuilt()

    def test_malformed_json_rebuilds(self):
        self.pure_path.write_text("{broken")
        self.assert_rebuilt()

    def test_duplicate_or_impure_names_rebuild(self):
        for names in (["PhysProof.a", "PhysProof.a"],
                      ["PhysProof.a", "PhysProof.assumed"], ["PhysProof.a", None],
                      ["PhysProof.a", ""], ["PhysProof.a", "   "]):
            with self.subTest(names=names):
                self.write_pair(pure=dict(PURE, pure_names=names))
                self.assert_rebuilt()

    def test_invalid_pure_schema_rebuilds(self):
        for pure in ([], "broken", {}, dict(PURE, pure_names="PhysProof.a"),
                     dict(PURE, lean_max_mtime="1000"),
                     dict(PURE, lean_max_mtime=float("nan"))):
            with self.subTest(pure=pure):
                self.write_pair(pure=pure)
                self.assert_rebuilt()

    def test_corrupt_census_schema_or_counts_rebuild(self):
        bad = [[], {}, dict(CENSUS, lean_max_mtime="1000"),
               dict(CENSUS, scanned=4), dict(CENSUS, pure=3),
               dict(CENSUS, impure_count=2), dict(CENSUS, impure_count=True),
               dict(CENSUS, impure=[]), dict(CENSUS, module_totals=[]),
               dict(CENSUS, module_totals={"PhysProof.M": {"pure": "2", "impure": 1}}),
               dict(CENSUS, module_totals={"PhysProof.M": {"pure": 2, "impure": 0}}),
               dict(CENSUS, carriers={})]
        for census in bad:
            with self.subTest(census=census):
                self.write_pair(census=census)
                self.assert_rebuilt()

    def test_failed_query_preserves_prior_cache_files(self):
        self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
        before = (self.census_path.read_bytes(), self.pure_path.read_bytes())
        result, _, _ = self.run_main(query_ok=False)
        self.assertEqual(result, 2)
        self.assertEqual((self.census_path.read_bytes(), self.pure_path.read_bytes()), before)

    # ---- s920 R1: the build is part of the key ---------------------------

    def test_mtime_only_artifact_change_does_not_invalidate_content_pair(self):
        self.olean.return_value = OLEAN + 100
        result, stdout, _ = self.run_main(query_ok=False)
        self.assertEqual(result, 0)
        self.assertIn("(cached)", stdout)

    def test_written_census_records_the_olean_key(self):
        self.pure_path.unlink()
        self.assert_rebuilt()
        self.assertEqual(json.loads(self.census_path.read_text())["olean_max_mtime"], OLEAN)

    def test_older_olean_mtime_alone_keeps_identical_content_pair(self):
        self.write_pair(census=dict(CENSUS, olean_max_mtime=OLEAN))
        before = self.snapshot()
        result, stdout, _ = self.run_main(query_ok=False)
        self.assertEqual((result, self.query_calls), (0, 0))
        self.assertIn("(cached)", stdout)
        self.assertEqual(self.snapshot(), before)
        # Mtime restoration alone changes no bytes. Content identity, not
        # the diagnostic olean timestamp, determines reuse.
        self.olean.return_value = OLEAN - 60
        result, stdout, _ = self.run_main(query_ok=False)
        self.assertEqual(result, 0)
        self.assertIn("(cached)", stdout)

    def test_fresh_query_omitting_bound_module_refuses_and_preserves_files(self):
        self.publish_mode()
        self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
        self.binding.return_value["source"]["files"]["PhysProof/Omitted.lean"] = "omitted"
        before = self.snapshot()
        result, _, stderr = self.run_main()
        self.assertEqual((result, self.query_calls), (4, 1))
        self.assertIn("incomplete compiled declaration/module coverage", stderr)
        self.assertEqual(self.snapshot(), before)

    def test_cache_hit_content_change_refuses_without_writes(self):
        before = self.snapshot()
        self.binding.side_effect = [copy.deepcopy(BINDING), dict(BINDING, mutated=True)]
        result, _, stderr = self.run_main(query_ok=False)
        self.assertEqual((result, self.query_calls), (2, 0))
        self.assertIn("inputs changed", stderr)
        self.assertEqual(self.snapshot(), before)

    def test_query_content_change_refuses_without_writes(self):
        self.publish_mode()
        self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
        before = self.snapshot()
        self.binding.side_effect = [copy.deepcopy(BINDING), dict(BINDING, mutated=True)]
        result, _, stderr = self.run_main()
        self.assertEqual((result, self.query_calls), (4, 1))
        self.assertIn("content-bound inputs changed", stderr)
        self.assertEqual(self.snapshot(), before)

    def test_fresh_pair_keeps_inventory_only_in_untracked_sibling(self):
        self.pure_path.unlink()
        self.assert_rebuilt()
        c = json.loads(self.census_path.read_text())
        p = json.loads(self.pure_path.read_text())
        self.assertNotIn("binding", c)
        self.assertEqual(c["binding_storage"], "pure-sibling-v1")
        self.assertEqual(p["binding"], census_tool.binding_content(BINDING))
        self.assertEqual(c["binding_sha256"], census_tool.binding_digest(BINDING))

    def test_stale_or_missing_ilean_refuses_without_query(self):
        for ileans in ((["PhysProof/A.lean"], []), ([], ["PhysProof/B.lean"])):
            with self.subTest(ileans=ileans):
                self.ileans.return_value = ileans
                self.assert_refused(2)

    def test_publish_mode_refusals_exit_4(self):
        self.publish_mode()
        self.ileans.return_value = (["PhysProof/A.lean"], [])
        self.assert_refused(4)
        self.ileans.return_value = ([], [])
        self.lock.return_value = True
        self.assert_refused(4)

    def test_held_build_lock_refuses_both_a_miss_and_a_hit(self):
        self.lock.return_value = True
        self.assert_refused(2)
        self.write_pair()
        result, stdout, _ = self.run_main(query_ok=False)
        self.assertEqual((result, self.query_calls), (2, 0))

    def test_publish_mode_query_failure_exits_4_and_keeps_cache(self):
        self.publish_mode()
        self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
        before = self.snapshot()
        result, _, stderr = self.run_main(query_ok=False)
        self.assertEqual((result, self.query_calls), (4, 1))
        self.assertIn("REFUSED", stderr)
        self.assertEqual(self.snapshot(), before)

    def test_publish_mode_current_cache_exits_0_without_writes(self):
        self.publish_mode()
        before = self.snapshot()
        result, stdout, _ = self.run_main(query_ok=False)
        self.assertEqual((result, self.query_calls), (0, 0))
        self.assertIn("(cached)", stdout)
        self.assertEqual(self.snapshot(), before)

    def test_publish_mode_cached_census_of_an_unbuilt_tree_is_not_current(self):
        # The pair is "usable" by key, but a .lean is newer than its .ilean,
        # so the census does not describe this source: exit 4, no query.
        self.publish_mode()
        self.ileans.return_value = (["PhysProof/A.lean"], [])
        self.assert_refused(4, stale_cache=False)

    def test_tree_moving_during_the_query_is_refused(self):
        for moved in ("lean", "olean", "ilean"):
            with self.subTest(moved=moved):
                self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
                before = self.snapshot()
                if moved == "lean":
                    ctx = patch.object(census_tool, "lean_max_mtime",
                                       side_effect=[MTIME, MTIME + 5])
                elif moved == "olean":
                    ctx = patch.object(census_tool, "olean_max_mtime",
                                       side_effect=[OLEAN, OLEAN + 5])
                else:
                    ctx = patch.object(census_tool, "ilean_freshness",
                                       side_effect=[([], []), (["PhysProof/A.lean"], [])])
                with ctx:
                    result, _, stderr = self.run_main()
                self.assertEqual((result, self.query_calls), (2, 1), stderr)
                self.assertIn("tree moved", stderr)
                self.assertEqual(self.snapshot(), before)

    def test_census_status_is_the_publish_predicate(self):
        status = census_tool.census_status()
        self.assertEqual((status["current"], status["generated"]),
                         (True, CENSUS["generated"]))
        self.ileans.return_value = (["PhysProof/A.lean"], [])
        status = census_tool.census_status()
        self.assertFalse(status["current"])
        self.assertIn("newer than its .ilean", status["reasons"][0])
        self.ileans.return_value = ([], [])
        self.binding.return_value = dict(BINDING, transplanted_artifact="changed")
        self.assertFalse(census_tool.census_status()["current"])

    def test_query_timeout_is_a_failure_not_a_crash(self):
        def timeout(*args, **kwargs):
            raise census_tool.subprocess.TimeoutExpired(args[0], 1)
        with patch.object(census_tool.subprocess, "run", side_effect=timeout), \
                contextlib.redirect_stderr(io.StringIO()):
            self.assertIsNone(census_tool.run_query(1))

    def test_hermetic_fixtures_pass(self):
        self.assertEqual(census_tool._hermetic_checks(), [])

    def test_emitted_lean_query_selects_declaring_modules(self):
        # This checks the query sent across the Lean subprocess boundary. The
        # live --self-test additionally verifies an actual global-name anchor.
        emitted = {}

        def lean_output(args, **kwargs):
            emitted["query"] = Path(args[-1]).read_text()
            return SimpleNamespace(returncode=0, stderr="", stdout=(
                "CENSUS_START\nSCANNED\t2\nPURE\t1\n"
                "PURE_NAME\tbells_theorem\tPhysProof.Foundations.Bell\n"
                "ExistingNamespace.extension\tPhysProof.Extensions\tsorryAx\n"
                "TABLE_CHECK\t5\t1\t2\t\t\t\t0\t0\t0\t0\t0\t0\t\nCENSUS_END\n"))

        with patch.object(census_tool.subprocess, "run", side_effect=lean_output):
            result = census_tool.run_query(30)
        self.assertIn("unless modName.getRoot == `PhysProof do return", emitted["query"])
        self.assertNotIn("unless userName.getRoot", emitted["query"])
        self.assertIn("(level := .private)", emitted["query"])
        self.assertNotIn("if userName.isInternal then return", emitted["query"])
        self.assertIn("MODULE\\t", emitted["query"])
        self.assertEqual(result["query_scope"], census_tool.QUERY_SCOPE)
        self.assertEqual(result["_pure_names"], ["bells_theorem"])
        self.assertEqual(result["impure"]["ExistingNamespace.extension"]["module"],
                         "PhysProof.Extensions")


    # ---- s920 review D5: the pair is replaced whole ----------------------

    def test_fresh_write_replaces_each_file_whole_and_keeps_its_mode(self):
        os.chmod(self.census_path, 0o640)
        os.chmod(self.pure_path, 0o600)
        self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
        with patch.object(census_tool.os, "replace", wraps=os.replace) as replace:
            self.assert_rebuilt()
        # One os.replace per file, the census last.
        self.assertEqual([Path(c.args[1]) for c in replace.call_args_list],
                         [self.pure_path, self.census_path])
        self.assertEqual(self.census_path.stat().st_mode & 0o777, 0o640)
        self.assertEqual(self.pure_path.stat().st_mode & 0o777, 0o600)
        self.assertEqual(sorted(p.name for p in Path(self.temp.name).iterdir()),
                         ["census.json", "pure.json"], "no temporary file may be left behind")

    def test_failed_census_write_keeps_the_old_census_and_leaves_no_temp(self):
        self.write_pair(pure=dict(PURE, lean_max_mtime=MTIME - 1))
        old_census = self.census_path.read_bytes()
        real_dump = json.dump

        def dump(obj, fh, **kw):
            if "carriers" in obj:          # the census, not the pure file
                fh.write('{"half": ')
                raise OSError("disk full")
            return real_dump(obj, fh, **kw)

        with patch.object(census_tool.json, "dump", side_effect=dump), \
                self.assertRaises(OSError):
            self.run_main()
        self.assertEqual(self.census_path.read_bytes(), old_census)
        json.loads(self.census_path.read_text())       # still whole JSON
        self.assertEqual(sorted(p.name for p in Path(self.temp.name).iterdir()),
                         ["census.json", "pure.json"])

class FilesystemProbeTests(unittest.TestCase):
    """The probes themselves, against a temporary tree (no real .lake)."""

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.stack = contextlib.ExitStack()
        self.addCleanup(self.stack.close)
        lib = self.root / ".lake/build/lib/lean"
        for name, value in (("PROJECT_DIR", self.root), ("LEAN_DIR", self.root / "PhysProof"),
                            ("ILEAN_ROOT", lib), ("ROOT_MODULE", self.root / "PhysProof.lean"),
                            ("BUILD_LOCK", self.root / ".lake-build.lock")):
            self.stack.enter_context(patch.object(census_tool, name, str(value)))
        (self.root / "PhysProof").mkdir()
        (lib / "PhysProof").mkdir(parents=True)

    def touch(self, rel, t):
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("x")
        os.utime(path, (t, t))

    def test_ilean_freshness_finds_stale_and_missing(self):
        self.touch("PhysProof.lean", 10)
        self.touch(".lake/build/lib/lean/PhysProof.ilean", 11)
        self.touch("PhysProof/A.lean", 10)
        self.touch(".lake/build/lib/lean/PhysProof/A.ilean", 11)
        self.touch("PhysProof/B.lean", 12)
        self.touch(".lake/build/lib/lean/PhysProof/B.ilean", 11)
        self.touch("PhysProof/C.lean", 10)
        self.assertEqual(census_tool.ilean_freshness(),
                         (["PhysProof/B.lean"], ["PhysProof/C.lean"]))
        self.touch("PhysProof.lean", 20)
        self.assertIn("PhysProof.lean", census_tool.ilean_freshness()[0])

    def test_root_only_source_edit_invalidates_census_key(self):
        self.assertEqual(census_tool.lean_max_mtime(), 0.0)
        self.touch("PhysProof/A.lean", 10)
        self.touch("PhysProof.lean", 5)
        self.assertEqual(census_tool.lean_max_mtime(), 10)
        cached = {"lean_max_mtime": 10, "impure": {},
                  "module_totals": {}, "olean_max_mtime": 30}
        self.assertTrue(census_tool.cache_usable(cached, census_tool.lean_max_mtime(),
                                                olean_mtime=30))
        self.touch("PhysProof.lean", 20)
        self.assertEqual(census_tool.lean_max_mtime(), 20)
        self.assertFalse(census_tool.cache_usable(cached, census_tool.lean_max_mtime(),
                                                 olean_mtime=30))

    def test_olean_max_mtime_covers_root_and_tree(self):
        self.assertEqual(census_tool.olean_max_mtime(), 0.0)
        self.touch(".lake/build/lib/lean/PhysProof/A.olean", 30)
        self.touch(".lake/build/lib/lean/PhysProof/A.ilean", 99)
        self.assertEqual(census_tool.olean_max_mtime(), 30)
        self.touch(".lake/build/lib/lean/PhysProof.olean", 40)
        self.assertEqual(census_tool.olean_max_mtime(), 40)

    def test_build_lock_probe(self):
        lock = self.root / ".lake-build.lock"
        self.assertFalse(census_tool.build_lock_held())
        self.assertFalse(lock.exists(), "the probe must not create the lock file")
        lock.write_text("")
        self.assertFalse(census_tool.build_lock_held())
        with open(lock) as held:
            fcntl.flock(held, fcntl.LOCK_EX)
            self.assertTrue(census_tool.build_lock_held())
        self.assertFalse(census_tool.build_lock_held())


SCRIPTS = Path(__file__).resolve().parents[1] / "scripts"


def _load(name, filename):
    spec = importlib.util.spec_from_file_location(name, SCRIPTS / filename)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


class CensusCurrentLabelTests(unittest.TestCase):
    """s920 R2: the census_current label in classify-proof-kind.py and
    compute-trust-weighted.py. A label that cannot be established is never
    shown as current."""

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "scripts").mkdir()
        self.census = self.root / ".axiom-closure-census.json"
        self.census.write_text(json.dumps({"generated": "2026-10-01T00:00:00+00:00"}))
        self.classify = _load("classify_proof_kind_r2", "classify-proof-kind.py")
        self.stack = contextlib.ExitStack()
        self.addCleanup(self.stack.close)
        self.stack.enter_context(patch.object(self.classify, "PROJECT_DIR", str(self.root)))
        self.stack.enter_context(patch.object(self.classify, "AXIOM_CENSUS_PATH", str(self.census)))

    def fake_census_status(self, body):
        (self.root / "scripts/axiom-closure-census.py").write_text(
            "def census_status(*args, **kwargs):\n" + "".join("    " + line + "\n" for line in body.splitlines()))

    def test_disclosure_is_the_census_scripts_own_predicate(self):
        self.fake_census_status('return {"current": True, "generated": "G", "reasons": []}')
        self.assertEqual(self.classify._census_disclosure(), (True, "G", []))
        self.fake_census_status('return {"current": False, "generated": "G", "reasons": ["r"]}')
        self.assertEqual(self.classify._census_disclosure(), (False, "G", ["r"]))

    def test_disclosure_is_never_optimistic(self):
        for body in ('return {"current": "yes"}', 'return {"current": 1}', 'return {}',
                     'return None', 'raise RuntimeError("probe failed")'):
            with self.subTest(body=body):
                self.fake_census_status(body)
                current, generated, reasons = self.classify._census_disclosure()
                self.assertIs(current, False)
                self.assertEqual(generated, "2026-10-01T00:00:00+00:00")
        (self.root / "scripts/axiom-closure-census.py").unlink()
        current, _, reasons = self.classify._census_disclosure()
        self.assertIs(current, False)
        self.assertIn("could not be evaluated", reasons[0])

    def test_trust_weighted_carries_only_an_explicit_true(self):
        trust = _load("compute_trust_weighted_r2", "compute-trust-weighted.py")
        paths = {name: self.root / name for name in (
            "PROOF_KIND_SUMMARY", "AXIOM_DISCHARGE_REPORT", "CONCLUSION_DEFEQ_REPORT",
            "AXIOM_STRATIFICATION", "SORRY_DB", "REPORT_PATH")}
        for name, path in paths.items():
            self.stack.enter_context(patch.object(trust, name, str(path)))
        paths["SORRY_DB"].write_text(json.dumps({"sorrys": []}))
        for upstream, expected in ((True, True), (False, False), ("true", False),
                                   (1, False), (None, False), ("absent", False)):
            with self.subTest(upstream=upstream):
                pk = {"counts": {"genuine": 1}, "headline_done": 1,
                      "census_generated": "G"}
                if upstream != "absent":
                    pk["census_current"] = upstream
                paths["PROOF_KIND_SUMMARY"].write_text(json.dumps(pk))
                with patch("sys.argv", ["compute-trust-weighted.py", "--summary"]), \
                        contextlib.redirect_stdout(io.StringIO()):
                    self.assertEqual(trust.main(), 0)
                out = json.loads(paths["REPORT_PATH"].read_text())
                self.assertIs(out["census_current"], expected)
                self.assertEqual(out["census_generated"], "G")


if __name__ == "__main__":
    unittest.main()
