#!/usr/bin/env python3
"""Cache-pair regressions; all writes are temporary and the Lean query is faked."""
import contextlib
import copy
import importlib.util
import io
import json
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
CENSUS = {
    "query_scope": "declaring-module-v1",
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
PURE = {"query_scope": "declaring-module-v1", "lean_max_mtime": MTIME,
        "pure_names": ["PhysProof.a", "PhysProof.b"]}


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
        self.stack.enter_context(patch("sys.argv", [str(SCRIPT)]))
        self.write_pair()

    def write_pair(self, census=None, pure=None):
        self.census_path.write_text(json.dumps(CENSUS if census is None else census))
        self.pure_path.write_text(json.dumps(PURE if pure is None else pure))

    def run_main(self, query_ok=True):
        fresh = copy.deepcopy(CENSUS)
        fresh["generated"] = "2026-09-22T01:00:00+00:00"
        fresh["_pure_names"] = list(PURE["pure_names"])
        stdout, stderr = io.StringIO(), io.StringIO()
        with patch.object(census_tool, "run_query", return_value=fresh if query_ok else None), \
                contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
            result = census_tool.main()
        return result, stdout.getvalue(), stderr.getvalue()

    def assert_rebuilt(self):
        result, stdout, _ = self.run_main()
        self.assertEqual(result, 0)
        self.assertIn("(fresh)", stdout)
        self.assertEqual(json.loads(self.pure_path.read_text()), PURE)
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
                "CENSUS_END\n"))

        with patch.object(census_tool.subprocess, "run", side_effect=lean_output):
            result = census_tool.run_query(30)
        self.assertIn("unless modName.getRoot == `PhysProof do return", emitted["query"])
        self.assertNotIn("unless userName.getRoot", emitted["query"])
        self.assertIn("if userName.isInternal then return", emitted["query"])
        self.assertEqual(result["query_scope"], "declaring-module-v1")
        self.assertEqual(result["_pure_names"], ["bells_theorem"])
        self.assertEqual(result["impure"]["ExistingNamespace.extension"]["module"],
                         "PhysProof.Extensions")


if __name__ == "__main__":
    unittest.main()
