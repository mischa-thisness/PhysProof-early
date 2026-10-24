#!/usr/bin/env python3
"""Immutable atlas addresses must cover detail metadata as well as the binary."""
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


ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("atlas_bundle", ROOT / "scripts/build-proof-atlas.py")
atlas = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(atlas)


class BundleIdentity(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)

    def publish(self, directory, statement="theorem fixture : 1 = 1",
                doc="A fixture theorem.", provenance=None, late_plain=None):
        out = self.root / directory
        a = atlas.Atlas(SimpleNamespace(out=str(out), no_numpy=True))
        module = atlas.Module("PhysProof.Fixture", "PhysProof/Fixture.lean")
        module.region = module.cluster = 0
        module.prov = copy.deepcopy(provenance or {"first": [1700000000, 0, "Initial proof"]})
        decl = atlas.Decl("PhysProof.fixture", module.name, module.file, 0)
        decl.idx = decl.region = decl.cluster = 0
        decl.kind = "t"
        decl.sig, decl.doc = statement, doc
        module.decls = [decl]
        a.modules = {module.name: module}
        a.decls = [decl]
        a.regions = [{"id": "fixture", "name": "Fixture"}]
        a.cluster_ids, a.cluster_region = ["fixture"], [0]
        a.cluster_ang = a.region_ang = [(0.0, 1.0)]
        a.rings, a.max_depth = [100.0, 200.0], 0
        a.decl_stars, a.decl_plates, a.census_carriers = {}, {}, {}
        a.emp_present, a.emp_summary, a.sorry_db = False, None, None
        a.inputs_sha = "fixture-inputs"
        a.report.update({
            "stage1": {"ileanMaxMtime": 1000},
            "stage3": {"joinRateLine": 1, "kindHistogram": {"t": 1}},
            "stage6": {"statusHistogram": {"OTHER": 1}, "trustHistogram": {"UNCENSUSED": 1}},
            "stage7": {"docstringCoverage": 1, "signatureCoverage": 1, "modulePlainCoverage": 0},
            "stage8": {"birthUnknown": 1, "birthInterpolated": 0},
        })
        with patch.object(atlas, "ROOT", str(self.root)), contextlib.redirect_stderr(io.StringIO()):
            if late_plain is not None:
                a.sorry_db = {}
                a.sources[module.file] = ["theorem fixture : 1 = 1 := rfl"] + [""] * 800
                if late_plain:
                    a.sources[module.file] += ["/- PLAIN", late_plain, "confidence: 93", "-/"]
                atlas.stage7_text(a)
            manifest = atlas.stage10_write(a, {})
        binary = (out / ("atlas-" + manifest["hash"] + ".bin")).read_bytes()
        shard = json.loads((out / ("detail-" + manifest["hash"] + "-d0.json")).read_text())
        return manifest, binary, shard, out

    def test_detail_edits_get_new_addresses_even_when_binary_is_identical(self):
        original, binary, _, _ = self.publish("original")
        changes = {
            "statement": {"statement": "theorem fixture : 2 = 2"},
            "docstring": {"doc": "An updated explanation."},
            "provenance": {"provenance": {"first": [1700000001, 0, "Initial proof"]}},
        }
        for label, kwargs in changes.items():
            with self.subTest(change=label):
                revised, revised_binary, shard, _ = self.publish(label, **kwargs)
                self.assertEqual(revised_binary, binary, "fixture must isolate a detail-only edit")
                self.assertNotEqual(revised["hash"], original["hash"])
                self.assertNotEqual(revised["detail"][0]["url"], original["detail"][0]["url"])
                self.assertEqual(shard["hash"], revised["hash"])

    def test_identical_publications_keep_addresses_and_valid_binary(self):
        first, binary, shard, out = self.publish("first")
        second, rebuilt_binary, _, _ = self.publish("second")
        self.assertEqual(first["hash"], second["hash"])
        self.assertEqual(binary, rebuilt_binary)
        atlas.read_atlas_bin(str(out / ("atlas-" + first["hash"] + ".bin")))
        self.assertEqual(shard["hash"], first["hash"])
        lines = (out / "kv-manifest.txt").read_text().splitlines()
        self.assertEqual(first['version'], 2)
        self.assertEqual(lines[-1], "atlas:manifest:v2\tmanifest.json")
        for line in lines:
            _, filename = line.split("\t")
            self.assertTrue((out / filename).is_file())

    def test_bundle_hash_is_canonical_and_ignores_only_shard_identity(self):
        bundle_hash = getattr(atlas, "atlas_bundle_hash", None)
        self.assertTrue(callable(bundle_hash), "bundle identity helper is required")
        shards = [{"region": 0, "hash": "old", "nodes": {"0": {"sig": "x", "doc": "y"}}},
                  {"region": 1, "nodes": {}}]
        reordered = [{"nodes": {}, "region": 1},
                     {"nodes": {"0": {"doc": "y", "sig": "x"}}, "hash": "new", "region": 0}]
        before = copy.deepcopy(shards)
        self.assertEqual(bundle_hash(b"binary", shards), bundle_hash(b"binary", reordered))
        self.assertNotEqual(bundle_hash(b"binary", shards), bundle_hash(b"changed binary", shards))
        self.assertEqual(shards, before, "computing identity must not mutate shard content")

    def test_plain_gloss_after_line_800_reaches_a_new_detail_address(self):
        original, binary, _, _ = self.publish("no-plain", late_plain="")
        revised, revised_binary, shard, _ = self.publish(
            "late-plain", late_plain="A filter combines the gains of its channels.")
        self.assertEqual(shard["modules"]["0"]["plain"],
                         "A filter combines the gains of its channels.")
        self.assertEqual(shard["modules"]["0"]["plainConf"], 93)
        self.assertEqual(revised_binary, binary)
        self.assertNotEqual(revised["detail"][0]["url"], original["detail"][0]["url"])


if __name__ == "__main__":
    unittest.main()
