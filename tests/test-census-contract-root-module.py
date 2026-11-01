#!/usr/bin/env python3
"""Root module coverage and timestamp diagnostics under the strict census API.

The old fixture accepted matching timestamps with no binding. That historical
predicate is retained only as lean_ok/olean_ok diagnostics. Current acceptance
uses the actual byte-bound fixture and rejects root/submodule edits even when
mtime is preserved. Artifacts are synthetic; no compiler execution is claimed.
"""
import importlib.util
import os
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("root_census_fixtures", ROOT / "tests/test-dashboard-freshness.py")
helpers = importlib.util.module_from_spec(spec)
spec.loader.exec_module(helpers)


class CensusContractRootModule(unittest.TestCase):
    def setUp(self):
        self.fixture = helpers.content_fixture(self)
        self.root = self.fixture.root

    def test_current_complete_root_and_submodule_inventory(self):
        ok, detail = helpers.derive(self.root)
        self.assertTrue(ok, detail)
        self.assertTrue(detail["strict_ok"])

    def test_root_module_edit_with_preserved_mtime_is_unknown(self):
        self.fixture.same_mtime_edit(self.root / "PhysProof.lean")
        self.assertFalse(helpers.derive(self.root)[0])

    def test_submodule_edit_with_preserved_mtime_is_unknown(self):
        self.fixture.same_mtime_edit(self.root / "PhysProof/A.lean")
        self.assertFalse(helpers.derive(self.root)[0])

    def test_root_olean_edit_with_preserved_mtime_is_unknown(self):
        self.fixture.same_mtime_edit(self.root / ".lake/build/lib/lean/PhysProof.olean")
        self.assertFalse(helpers.derive(self.root)[0])

    def test_submodule_olean_edit_with_preserved_mtime_is_unknown(self):
        self.fixture.same_mtime_edit(self.root / ".lake/build/lib/lean/PhysProof/A.olean")
        self.assertFalse(helpers.derive(self.root)[0])

    def test_missing_root_module_is_unknown(self):
        (self.root / "PhysProof.lean").unlink()
        self.assertFalse(helpers.derive(self.root)[0])

    def test_omitted_root_coverage_is_unknown(self):
        self.fixture.c["coverage"]["modules"].remove("PhysProof")
        self.fixture.resign()
        helpers.write_pair(self.fixture)
        self.assertFalse(helpers.derive(self.root)[0])

    def test_timestamp_diagnostics_combine_root_and_submodules(self):
        # Move only source times backwards to keep artifacts newer. Byte-bound
        # current status does not depend on these timestamp-only changes.
        times = [("PhysProof.lean", 100), ("PhysProof/A.lean", 200), ("PhysProof/Empty.lean", 50)]
        for rel, stamp in times:
            os.utime(self.root / rel, (stamp, stamp))
        ok, detail = helpers.derive(self.root)
        self.assertTrue(ok, detail)
        self.assertEqual(detail["newest_lean_mtime"], 200)
        os.utime(self.root / "PhysProof.lean", (300, 300))
        ok, detail = helpers.derive(self.root)
        self.assertTrue(ok, detail)
        self.assertEqual(detail["newest_lean_mtime"], 300)

    def test_legacy_mtime_success_is_no_longer_current(self):
        sources = [self.root / "PhysProof.lean", *self.root.glob("PhysProof/**/*.lean")]
        self.fixture.c = {"lean_max_mtime": max(p.stat().st_mtime for p in sources),
                          "generated": "2099-01-01T00:00:00Z"}
        self.fixture.p = {}
        helpers.write_pair(self.fixture)
        ok, detail = helpers.derive(self.root)
        self.assertTrue(detail["lean_ok"])
        self.assertTrue(detail["olean_ok"])
        self.assertFalse(ok, detail)
        self.assertEqual(detail["strict_status"], "unverified")


def load_tests(loader, tests, pattern):
    # This entrypoint is already run by make test-proof-evidence. Keep the
    # shared strict-dashboard cases here without copying their implementation.
    tests.addTests(loader.loadTestsFromTestCase(helpers.DashboardCensusTests))
    return tests


if __name__ == "__main__":
    unittest.main(verbosity=2)
