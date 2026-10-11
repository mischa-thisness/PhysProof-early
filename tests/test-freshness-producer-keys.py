#!/usr/bin/env python3
"""Regression: freshness consumers key on what their producer reads.

The review of the lifecycle root-module fix (META/claude-sync-2026-10-10/
lifecycle-root-module/README.md) found three neighbouring consumers keyed
differently from the producer they check:

  check-dashboard-freshness.py   the rigor contract had gained PhysProof.lean by
    contract_rigor_inputs_current  analogy with the census (77aee43fd), but
                                   rigor-summary.py and its detectors walk
                                   PhysProof/ as text and never read the root,
                                   so a root-only commit read as STALE and
                                   would fail deploy Layer 5
  manifest.json Progress line    its inputs lacked PhysProof.lean, which
                                   build-progress-observatory.py fingerprints
  graph-audit.py atlas check     its newest .ilean left out PhysProof.ilean,
                                   which build-proof-atlas.py now records

Each case runs the real function against a throwaway tree.

Mutation check (2026-10-11): against the scripts at cd03de8b0, and at the
first version of the lifecycle fix (which left these three files unchanged),
3 of the 4 tests fail; the one that passes is the control (a module edit
still reads STALE).
"""

import importlib.util
import json
import os
import sys
import tempfile
import time
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"
sys.path.insert(0, str(SCRIPTS))

T0 = time.time() - 10_000
STAMP_T = T0 + 10
NEWER_T = T0 + 20


def load(name, filename):
    spec = importlib.util.spec_from_file_location(name, SCRIPTS / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def stamp(path, t, text="-- fixture\n"):
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists():
        path.write_text(text)
    os.utime(path, (t, t))


class Tree:
    def __init__(self, tmp):
        self.root = Path(tmp)
        for rel in ("PhysProof.lean", "PhysProof/A.lean"):
            stamp(self.root / rel, T0)

    def touch(self, rel, t=NEWER_T):
        stamp(self.root / rel, t)


class ConsumersFollowTheirProducers(unittest.TestCase):
    """The review of the first version found three neighbouring consumers keyed
    differently from what they check. The rigor contract had gained the root
    by analogy, though rigor-summary.py and its detectors never read it, so a
    root-only commit read as STALE. The Progress line row and graph-audit's
    atlas freshness check lacked the root, though their producers include it."""

    def rigor_verdicts(self, touched):
        cdf = load("_rml_freshness_checker", "check-dashboard-freshness.py")
        with tempfile.TemporaryDirectory() as tmp:
            tree = Tree(tmp)
            tree.touch(touched)  # newer than the oldest detector report below
            ck = SimpleNamespace(root=tree.root, _glob_cache={}, _derive_cache={}, shipped=None)
            ck.glob_mtimes = lambda pattern: cdf.Checker.glob_mtimes(ck, pattern)
            ck.body_of = lambda responses, key, side: responses[key]
            ck.row_moved = lambda row: []
            added = []
            inputs = {"oldest_generated": cdf._dt.datetime.fromtimestamp(STAMP_T, cdf._dt.timezone.utc).isoformat(),
                      "stale_detectors": []}
            cdf.Checker.contract_rigor_inputs_current(ck, {}, {}, {}, lambda verdict, msg: added.append(verdict),
                                                      "live", {"intelligence": {"rigor_suite": {"inputs": inputs}}})
            return added

    def test_rigor_contract_ignores_the_root_its_detectors_never_read(self):
        self.assertEqual(self.rigor_verdicts("PhysProof.lean"), [])

    def test_rigor_contract_still_fires_on_a_module_edit(self):
        self.assertEqual(self.rigor_verdicts("PhysProof/A.lean"), ["STALE"])

    def test_progress_row_inputs_cover_its_producer_sources(self):
        obs = load("_rml_progress_observatory", "build-progress-observatory.py")
        manifest = json.loads((SCRIPTS / "dashboard-freshness" / "manifest.json").read_text())
        row = next(r for r in manifest["rows"] if r.get("stat") == "Progress line")
        with tempfile.TemporaryDirectory() as tmp:
            tree = Tree(tmp)
            produced = set(obs.source_files(tree.root))
            watched = {q.relative_to(tree.root).as_posix()
                       for pattern in row["inputs"]["sources"] for q in tree.root.glob(pattern)}
        self.assertIn("PhysProof.lean", produced)
        self.assertLessEqual(produced, watched)

    def test_graph_audit_sees_a_rebuilt_root_ilean(self):
        ga = load("_rml_graph_audit", "graph-audit.py")
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            lib = root / ".lake/build/lib/lean"
            stamp(lib / "PhysProof/A.ilean", T0)
            stamp(lib / "PhysProof.ilean", T0)
            atlas = root / "atlas"
            atlas.mkdir()
            (atlas / "report.json").write_text(json.dumps({"joinRate": 0.99}))
            (atlas / "manifest.json").write_text(json.dumps(
                {"counts": {"decls": 1}, "bin": {"gzBytes": 1}, "sources": {"ileanMaxMtime": T0}}))
            regions = root / "regions.json"
            regions.write_text(json.dumps({"regions": [{"id": "a", "clusters": ["other"]}], "extra_rules": []}))

            def stale_warning():
                with patch.object(ga, "ROOT", root):
                    found = ga.check_atlas_report(atlas, regions, "", root / "no-decl-index.json")
                return any("older than the newest .ilean" in msg for _, msg in found)

            self.assertFalse(stale_warning())
            stamp(lib / "PhysProof.ilean", T0 + 3600)  # the root was rebuilt after the atlas
            self.assertTrue(stale_warning())


if __name__ == "__main__":
    unittest.main(verbosity=2)
