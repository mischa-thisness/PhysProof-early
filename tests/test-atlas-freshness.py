#!/usr/bin/env python3
"""Atlas publication must refresh the complete census before using its cache."""
import importlib.util
from pathlib import Path
import subprocess
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('atlas_freshness', ROOT / 'scripts/build-proof-atlas.py')
atlas = importlib.util.module_from_spec(spec)
spec.loader.exec_module(atlas)


class CensusFreshness(unittest.TestCase):
    def run_stage(self, valid=False, refresh_ok=True, repaired=True, stale=False, cached=False):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            source = root / 'PhysProof/A.lean'
            source.parent.mkdir()
            source.write_text('theorem a : True := True.intro\n')
            ilean = root / 'PhysProof/A.ilean'
            ilean.write_text('{}')
            import os
            os.utime(source, (10, 10))
            os.utime(ilean, (9 if stale else 11, 9 if stale else 11))
            di = root / '.decl-index.json'
            di.write_text('{}')
            os.utime(di, (12, 12))
            out = root / 'out'
            out.mkdir()
            if cached:
                (out / 'inputs.sha').write_text('same')
                (out / 'manifest.json').write_text('{"hash":"old"}')
                (out / 'atlas-old.bin.gz').write_bytes(b'old')
            state = {'valid': valid, 'queries': 0}
            census = SimpleNamespace(
                lean_max_mtime=lambda: 10,
                load_cache=lambda: {}, load_pure=lambda: {},
                cache_pair_usable=lambda *args: state['valid'],
            )
            def run(cmd, **kwargs):
                if any('axiom-closure-census.py' in str(arg) for arg in cmd):
                    state['queries'] += 1
                    if refresh_ok:
                        state['valid'] = repaired
                    return SimpleNamespace(returncode=0 if refresh_ok else 2,
                                           stdout='census refreshed', stderr='query failed')
                return SimpleNamespace(returncode=0, stdout='head', stderr='')
            a = SimpleNamespace(args=SimpleNamespace(modules_prefix=[], allow_stale=True,
                out=str(out), force=False, stars=2), report={}, timer=SimpleNamespace(stage=lambda x: None))
            with patch.object(atlas, 'ROOT', str(root)), patch.object(atlas, 'ILEAN_ROOT', str(root)), \
                 patch.object(atlas, 'lean_files', return_value=['PhysProof/A.lean']), \
                 patch.object(atlas, 'import_script', return_value=census), \
                 patch.object(atlas, 'compute_inputs_sha', return_value='same'), \
                 patch.object(atlas.subprocess, 'run', side_effect=run):
                code = 0
                try:
                    atlas.stage1_freshness(a)
                except SystemExit as e:
                    code = e.code
            return state, code, a.report

    def test_current_pair_avoids_query(self):
        state, code, _ = self.run_stage(valid=True)
        self.assertEqual((state['queries'], code), (0, 0))

    def test_missing_pair_is_refreshed(self):
        state, code, report = self.run_stage()
        self.assertEqual((state['queries'], code), (1, 0))
        self.assertTrue(report['stage1']['censusRebuilt'])

    def test_existing_atlas_cache_cannot_hide_missing_census(self):
        state, code, _ = self.run_stage(cached=True)
        self.assertEqual((state['queries'], code), (1, 0))

    def test_failed_query_blocks_publication(self):
        state, code, _ = self.run_stage(refresh_ok=False)
        self.assertEqual(state['queries'], 1)
        self.assertNotEqual(code, 0)

    def test_query_success_requires_valid_output(self):
        state, code, _ = self.run_stage(repaired=False)
        self.assertEqual(state['queries'], 1)
        self.assertNotEqual(code, 0)

    def test_stale_compiler_data_never_certifies_a_new_census(self):
        state, code, _ = self.run_stage(stale=True)
        self.assertEqual(state['queries'], 0)
        self.assertNotEqual(code, 0)

    def test_strict_census_status_gates_stage1_when_present(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            source = root / 'PhysProof/A.lean'
            source.parent.mkdir()
            source.write_text('theorem a : True := True.intro\n')
            ilean = root / 'PhysProof/A.ilean'
            ilean.write_text('{}')
            import os
            os.utime(source, (10, 10))
            os.utime(ilean, (11, 11))
            di = root / '.decl-index.json'
            di.write_text('{}')
            os.utime(di, (12, 12))
            out = root / 'out'
            out.mkdir()
            state = {'strict_current': False, 'queries': 0}
            census = SimpleNamespace(
                lean_max_mtime=lambda: 10,
                load_cache=lambda: {}, load_pure=lambda: {},
                cache_pair_usable=lambda *args: True,
                census_status=lambda *args, **kwargs: {
                    'current': state['strict_current'],
                    'status': 'current' if state['strict_current'] else 'unverified',
                    'reasons': [] if state['strict_current'] else ['binding mismatch'],
                },
            )
            def run(cmd, **kwargs):
                if any('axiom-closure-census.py' in str(arg) for arg in cmd):
                    state['queries'] += 1
                    state['strict_current'] = True
                    return SimpleNamespace(returncode=0, stdout='census refreshed', stderr='')
                return SimpleNamespace(returncode=0, stdout='head', stderr='')
            a = SimpleNamespace(args=SimpleNamespace(modules_prefix=[], allow_stale=True,
                out=str(out), force=False, stars=2), report={}, timer=SimpleNamespace(stage=lambda x: None))
            with patch.object(atlas, 'ROOT', str(root)), patch.object(atlas, 'ILEAN_ROOT', str(root)), \
                 patch.object(atlas, 'lean_files', return_value=['PhysProof/A.lean']), \
                 patch.object(atlas, 'import_script', return_value=census), \
                 patch.object(atlas, 'compute_inputs_sha', return_value='same'), \
                 patch.object(atlas.subprocess, 'run', side_effect=run):
                atlas.stage1_freshness(a)
            self.assertEqual(state['queries'], 1)
            self.assertTrue(a.report['stage1']['censusRebuilt'])
            self.assertEqual(a.report['stage1']['censusStatus'], 'current')


class FileProvenance(unittest.TestCase):
    def test_commit_display_uses_timestamp_and_only_explicit_session(self):
        script = """
import assert from 'node:assert/strict';
import * as inspect from './dashboard/src/atlas/ui/inspect.js';
assert.equal(typeof inspect.formatFileCommit, 'function', 'commit formatter is required');
const format = inspect.formatFileCommit;
assert.equal(format([1700000000, 0, 'Prove helper']), '2023-11-14 22:13:20 UTC · Prove helper');
assert.equal(format([1700000000, 911, 's911: Prove helper']), '2023-11-14 22:13:20 UTC · session 911 · s911: Prove helper');
assert.equal(format(null), 'commit provenance not recorded');
assert.equal(format([0, 0, 'Imported history']), 'date not recorded · Imported history');
"""
        result = subprocess.run(['node', '--input-type=module', '--no-warnings', '-e', script],
                                cwd=ROOT, text=True, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == '__main__':
    unittest.main()
