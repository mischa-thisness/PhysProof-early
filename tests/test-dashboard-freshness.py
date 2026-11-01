#!/usr/bin/env python3
"""Strict dashboard census controls using actual content-binding logic.

Compiler artifacts and discovery are explicitly synthetic, borrowed from the
honesty suite; no Lean build or source-to-artifact correspondence is claimed.
No production evaluator is stubbed to return current.
"""
import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile
import types
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))


def load_file(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


cdf = load_file("consumer_freshness", ROOT / "scripts/check-dashboard-freshness.py")
fixtures = load_file("consumer_binding_fixtures", ROOT / "tests/test-honesty-evidence.py")


def content_fixture(test):
    """Reuse the measured byte/Git fixture, without inheriting its test methods."""
    fixture = fixtures.ContentEvidenceTests("test_valid_data_is_current_but_not_a_source_rebuild_or_kernel_certificate")
    test.addCleanup(fixture.doCleanups)
    fixture.setUp()
    # Match the actual authored theorem spelling in the fixture's source.
    fixture.p["pure_names"] = ["good"]
    fixture.p["pure_modules"] = {"good": "PhysProof.A"}
    fixture.resign()
    write_pair(fixture)
    return fixture


def write_pair(fixture):
    for filename, value in ((".axiom-closure-census.json", fixture.c),
                            (".axiom-closure-pure.json", fixture.p)):
        (fixture.root / filename).write_text(json.dumps(value))


def derive(root):
    ck = types.SimpleNamespace(root=root, notes=[], _derive_cache={}, _glob_cache={})
    ck.glob_mtimes = lambda pattern: cdf.Checker.glob_mtimes(ck, pattern)
    value = cdf.Checker.derive_census_contract(ck)
    return value, ck._derive_cache["_census_detail"]


class DashboardCensusTests(unittest.TestCase):
    def setUp(self):
        self.fixture = content_fixture(self)
        self.root = self.fixture.root

    def assert_unknown(self):
        ok, detail = derive(self.root)
        self.assertFalse(ok, detail)
        self.assertFalse(detail["strict_ok"])
        self.assertEqual(detail["strict_status"], "unverified")
        self.assertTrue(detail["strict_reasons"])

    def test_current_complete_binding_passes_without_mtime_gate(self):
        ok, detail = derive(self.root)
        self.assertTrue(ok, detail)
        self.assertTrue(detail["strict_ok"])
        # Pair timestamps are deliberately old; byte binding is authoritative.
        self.assertFalse(detail["lean_ok"])

    def test_byte_identical_mtime_change_is_diagnostic_only(self):
        path = self.root / "PhysProof.lean"
        stat = path.stat()
        os.utime(path, ns=(stat.st_atime_ns, stat.st_mtime_ns - 10_000_000_000))
        self.assertTrue(derive(self.root)[0])

    def test_legacy_timestamp_pair_cannot_be_current(self):
        f = self.fixture
        f.c["query_scope"] = f.p["query_scope"] = "declaring-module-v1"
        f.c["lean_max_mtime"] = max(p.stat().st_mtime for p in self.root.rglob("*.lean"))
        for row in (f.c, f.p):
            row.pop("binding", None)
            row.pop("binding_sha256", None)
        write_pair(f)
        self.assert_unknown()

    def test_missing_or_malformed_census_cannot_pass(self):
        path = self.root / ".axiom-closure-census.json"
        for value in (None, "{", "null", "[]", '"scalar"', "{}"):
            with self.subTest(value=value):
                if value is None:
                    path.unlink(missing_ok=True)
                else:
                    path.write_text(value)
                self.assert_unknown()

    def test_missing_or_malformed_sibling_cannot_pass(self):
        path = self.root / ".axiom-closure-pure.json"
        for value in (None, "{", "null", "[]", '"scalar"', "{}"):
            with self.subTest(value=value):
                if value is None:
                    path.unlink(missing_ok=True)
                else:
                    path.write_text(value)
                self.assert_unknown()

    def test_corrupt_binding_cannot_pass(self):
        self.fixture.c["binding_sha256"] = "0" * 64
        write_pair(self.fixture)
        self.assert_unknown()

    def test_evaluator_without_status_api_cannot_pass(self):
        (self.root / "scripts/axiom-closure-census.py").write_text("legacy = True\n")
        self.assert_unknown()

    def test_absent_evaluator_cannot_pass(self):
        (self.root / "scripts/axiom-closure-census.py").unlink()
        with tempfile.TemporaryDirectory() as empty, patch.object(cdf, "HERE", Path(empty)):
            self.assert_unknown()

    def test_failed_evaluator_cannot_pass(self):
        (self.root / "scripts/axiom-closure-census.py").write_text("raise RuntimeError('fixture failure')\n")
        self.assert_unknown()


if __name__ == "__main__":
    unittest.main(verbosity=2)
