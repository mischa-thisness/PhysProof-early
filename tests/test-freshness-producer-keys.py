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

    def receipt_tree(self, root):
        from _input_fingerprint import validation_build_reader
        reader = validation_build_reader()
        for rel, content in {'PhysProof.lean': 'import PhysProof.A', 'PhysProof/A.lean': '-- source',
                             'lakefile.toml': 'name = "PhysProof"', 'lake-manifest.json': '{}',
                             'lean-toolchain': 'leanprover/lean4:v4.30.0-rc1',
                             'META/custom/build.log': 'Build completed successfully'}.items():
            p = root / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(content)
        receipt = dict(exit_code=0, source_fingerprint=reader.fingerprint(root),
                       command='bash scripts/lake-build.sh',
                       log='META/custom/build.log', log_sha256=reader.sha(root / 'META/custom/build.log'))
        (root / 'META/custom/build.json').write_text(json.dumps(receipt))
        (root / 'data').mkdir(exist_ok=True)
        (root / reader.RECEIPT_INDEX).write_text(json.dumps(['META/custom/build.json']))
        return reader, receipt

    def test_ship_fingerprint_tracks_indexed_receipts_logs_reader_and_build_config(self):
        from _input_fingerprint import tree_fingerprint, validation_build_inputs
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.receipt_tree(root)
            required = ['data/validation-build-receipts.json', 'META/custom/build.json',
                        'META/custom/build.log', 'scripts/build-unified-validation.py',
                        'scripts/_input_fingerprint.py', 'PhysProof.lean', 'lake-manifest.json',
                        'lakefile.toml', 'lean-toolchain']
            self.assertLessEqual(set(required), set(validation_build_inputs(root)))
            for rel in required:
                with self.subTest(path=rel):
                    before = tree_fingerprint(root)
                    p = root / rel
                    p.parent.mkdir(parents=True, exist_ok=True)
                    if p.exists():
                        old = p.stat().st_mtime_ns
                        os.utime(p, ns=(old + 1000, old + 1000))
                    else:
                        p.write_text('# new reader')
                    self.assertNotEqual(before, tree_fingerprint(root))

    def test_indexed_input_collector_rejects_escaping_and_symlink_paths(self):
        from _input_fingerprint import validation_build_receipt_inputs
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp) / 'tree'
            root.mkdir()
            reader, receipt = self.receipt_tree(root)
            outside = Path(tmp) / 'outside.json'
            outside.write_text(json.dumps(receipt))
            (root / 'linked.json').symlink_to(outside)
            (root / 'linked-dir').symlink_to(root / 'META/custom', target_is_directory=True)
            (root / reader.RECEIPT_INDEX).write_text(json.dumps([
                'META/custom/build.json', str(outside), '../outside.json',
                'linked.json', 'linked-dir/build.json', None]))
            self.assertEqual(set(validation_build_receipt_inputs(root)), {
                str(reader.RECEIPT_INDEX), 'META/custom/build.json', 'META/custom/build.log'})
            self.assertTrue(reader.build_receipt(root, reader.fingerprint(root))[2])
            for log in ('../outside.json', str(outside), 'linked.json', 'linked-dir/build.log'):
                with self.subTest(log=log):
                    receipt['log'] = log
                    (root / 'META/custom/build.json').write_text(json.dumps(receipt))
                    self.assertNotIn(log, validation_build_receipt_inputs(root))
                    self.assertFalse(reader.build_receipt(root, reader.fingerprint(root))[2])
            (root / reader.RECEIPT_INDEX).unlink()
            (root / reader.RECEIPT_INDEX).symlink_to(outside)
            self.assertEqual(validation_build_receipt_inputs(root), [])
            self.assertFalse(reader.build_receipt(root, reader.fingerprint(root))[2])

    def test_indexed_collector_never_copies_environment_or_git_credentials(self):
        from _input_fingerprint import validation_build_receipt_inputs
        cdf = load('_private_receipt_sandbox', 'check-dashboard-freshness.py')
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            reader, receipt = self.receipt_tree(root)
            private = ['.env', '.env.local', '.git/config', 'META/custom/.env.secret',
                       'META/custom/.git/config']
            for rel in private:
                p = root / rel
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_text('{"fixture": "synthetic private data"}')
            (root / reader.RECEIPT_INDEX).write_text(json.dumps(['META/custom/build.json', *private]))
            for rel in private:
                with self.subTest(path=rel):
                    receipt['log'] = rel
                    receipt['log_sha256'] = reader.sha(root / rel)
                    (root / 'META/custom/build.json').write_text(json.dumps(receipt))
                    self.assertTrue(set(private).isdisjoint(validation_build_receipt_inputs(root)))
                    self.assertTrue(set(private).isdisjoint(cdf.sbx._validation_build_receipts(root)))
                    self.assertFalse(reader.build_receipt(root, reader.fingerprint(root))[2])

    def test_progress_row_tracks_changed_indexed_log(self):
        cdf = load('_build_freshness_checker', 'check-dashboard-freshness.py')
        manifest = json.loads((SCRIPTS / 'dashboard-freshness/manifest.json').read_text())
        row = next(r for r in manifest['rows'] if r.get('stat') == 'Progress line')
        self.assertTrue(row['inputs']['validation_build_receipts'])
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.receipt_tree(root)
            for p in root.rglob('*'):
                if p.is_file():
                    os.utime(p, (T0, T0))
            ck = SimpleNamespace(root=root, shipped=None, live={}, hostname='fixture', head=None,
                                 manifest={'_writers': {}}, _glob_cache={})
            ck.publish_block = lambda *args: {}
            ck.ship_window = lambda: (STAMP_T, STAMP_T, 'fixture')
            ck.live_revision = lambda: None
            ck.glob_mtimes = lambda p: cdf.Checker.glob_mtimes(ck, p)
            self.assertEqual(cdf.Checker.row_moved(ck, row), [])
            os.utime(root / 'META/custom/build.log', (NEWER_T, NEWER_T))
            ck._glob_cache = {}
            self.assertIn('META/custom/build.log', ' '.join(cdf.Checker.row_moved(ck, row)))

    def test_freshness_sandbox_copies_receipts_and_logs_for_same_build_verdict(self):
        cdf = load('_build_sandbox_checker', 'check-dashboard-freshness.py')
        obs = load('_build_sandbox_progress', 'build-progress-observatory.py')
        manifest = json.loads((SCRIPTS / 'dashboard-freshness/manifest.json').read_text())
        self.assertIn('validation_build_receipts', manifest['sandbox']['collectors'])
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp) / 'tree'
            root.mkdir()
            self.receipt_tree(root)
            spec = dict(dirs=['PhysProof', 'data'], collectors=['validation_build_receipts'])
            sandbox = cdf.sbx.Sandbox(root, spec, parent=Path(tmp) / 'sandboxes', confine='none')
            self.addCleanup(sandbox.cleanup)
            sandbox.build()
            self.assertEqual(obs.local_build_evidence(root), obs.local_build_evidence(sandbox.dir))
            self.assertEqual(obs.local_build_evidence(sandbox.dir)['status'], 'available')
            for rel in ('META/custom/build.json', 'META/custom/build.log'):
                self.assertEqual((root / rel).read_bytes(), (sandbox.dir / rel).read_bytes())
                self.assertNotEqual((root / rel).stat().st_ino, (sandbox.dir / rel).stat().st_ino)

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
