#!/usr/bin/env python3
"""Regression: the freshness checker's census contract keys on the root module.

axiom-closure-census.py keys the census on PhysProof.lean as well as
PhysProof/**/*.lean (and on PhysProof.olean as well as PhysProof/**/*.olean).
check-dashboard-freshness.py's independent `census_contract` derivation used
only the PhysProof/** globs, so a deploy whose newest source was the root module
(an added import) reported a current census as STALE: hydrogen (2026-10-10)
and Compassionate Decision (2026-10-11) both hit it.

Each case is checked in both directions: a current census passes, and the same
tree with the root module (or its olean) newer than the census fails. Mutation
check (2026-10-11): the pre-fix checker (root ignored), a checker that ignores
only the root olean, and one that uses the root instead of combining it with
the submodules by max each fail at least one case.
"""

import importlib.util
import json
import os
import tempfile
import types
import unittest
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location(
    "check_dashboard_freshness", ROOT / "scripts" / "check-dashboard-freshness.py")
cdf = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cdf)


def iso(t):
    return datetime.fromtimestamp(t, timezone.utc).isoformat()


def stamp(path: Path, t: float):
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists():
        path.write_text("-- fixture\n")
    os.utime(path, (t, t))


class CensusContractRootModule(unittest.TestCase):
    T0 = 1_790_000_000.0

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.lib = self.root / ".lake" / "build" / "lib" / "lean"
        stamp(self.root / "PhysProof" / "A.lean", self.T0)
        stamp(self.lib / "PhysProof" / "A.olean", self.T0 + 10)

    def tearDown(self):
        self.tmp.cleanup()

    def census(self, lean_max, generated):
        (self.root / ".axiom-closure-census.json").write_text(json.dumps(
            {"lean_max_mtime": lean_max, "generated": iso(generated)}))

    def derive(self):
        ck = types.SimpleNamespace(root=self.root, notes=[], _derive_cache={}, _glob_cache={})
        ck.glob_mtimes = lambda pattern: cdf.Checker.glob_mtimes(ck, pattern)
        return cdf.Checker.derive_census_contract(ck), ck._derive_cache["_census_detail"]

    def test_control_submodules_only(self):
        self.census(self.T0, self.T0 + 20)
        ok, _ = self.derive()
        self.assertTrue(ok)

    def test_root_module_newest_and_census_current(self):
        stamp(self.root / "PhysProof.lean", self.T0 + 5)
        stamp(self.lib / "PhysProof.olean", self.T0 + 15)
        self.census(self.T0 + 5, self.T0 + 20)
        ok, detail = self.derive()
        self.assertTrue(ok, detail)

    def test_root_module_edited_after_census(self):
        self.census(self.T0, self.T0 + 20)
        stamp(self.root / "PhysProof.lean", self.T0 + 30)
        ok, detail = self.derive()
        self.assertFalse(ok, detail)
        self.assertFalse(detail["lean_ok"])

    def test_root_older_than_submodules_is_combined_not_substituted(self):
        # A checker that used the root alone when present would key on T0-10.
        stamp(self.root / "PhysProof.lean", self.T0 - 10)
        self.census(self.T0, self.T0 + 20)
        ok, detail = self.derive()
        self.assertTrue(ok, detail)
        self.assertEqual(detail["newest_lean_mtime"], self.T0)

    def test_submodule_olean_rebuilt_after_census_with_root_present(self):
        stamp(self.root / "PhysProof.lean", self.T0 + 5)
        stamp(self.lib / "PhysProof.olean", self.T0 + 15)
        self.census(self.T0 + 5, self.T0 + 20)
        stamp(self.lib / "PhysProof" / "A.olean", self.T0 + 40)
        ok, detail = self.derive()
        self.assertFalse(ok, detail)
        self.assertTrue(detail["lean_ok"])
        self.assertFalse(detail["olean_ok"])

    def test_root_olean_rebuilt_after_census(self):
        stamp(self.root / "PhysProof.lean", self.T0 + 5)
        self.census(self.T0 + 5, self.T0 + 20)
        stamp(self.lib / "PhysProof.olean", self.T0 + 40)
        ok, detail = self.derive()
        self.assertFalse(ok, detail)
        self.assertFalse(detail["olean_ok"])

    def test_legacy_dashboard_mtime_success_is_not_a_strict_census_certificate(self):
        # The dashboard owner still has to adopt census_status. Its legacy
        # visual freshness predicate must never be mistaken for release evidence.
        self.census(self.T0, self.T0 + 20)
        self.assertTrue(self.derive()[0])
        spec = importlib.util.spec_from_file_location(
            "strict_census_contract", ROOT / "scripts/axiom-closure-census.py")
        strict = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(strict)
        status = strict.census_status(root=self.root)
        self.assertFalse(status["current"])
        self.assertEqual(status["status"], "unverified")



if __name__ == "__main__":
    unittest.main(verbosity=2)
