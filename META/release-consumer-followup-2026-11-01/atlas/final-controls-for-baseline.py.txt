#!/usr/bin/env python3
"""Atlas publication must refresh the complete census before using its cache."""
import importlib.util
import contextlib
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
    def run_stage(self, valid=False, refresh_ok=True, repaired=True, stale=False, cached=False, strict_api=True):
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
                cache_pair_usable=lambda *args: True,  # Never authoritative.
            )
            if strict_api:
                census.census_status = lambda *args, **kwargs: {
                    'current': state['valid'],
                    'status': 'current' if state['valid'] else 'unverified',
                    'reasons': [] if state['valid'] else ['fixture requires refresh'],
                }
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

    def test_absent_strict_api_cannot_use_legacy_cache_fallback(self):
        state, code, report = self.run_stage(valid=True, cached=True, strict_api=False)
        self.assertEqual(state['queries'], 1)
        self.assertEqual(code, 1)
        self.assertEqual(report['stage1']['censusStatus'], 'unverified')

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


class ConsumedPairTransitions(unittest.TestCase):
    """Real stage 1 -> stage 6; actual strict API over synthetic artifact bytes."""
    @classmethod
    def setUpClass(cls):
        spec = importlib.util.spec_from_file_location('atlas_content_fixture', ROOT / 'tests/test-dashboard-freshness.py')
        cls.fixtures = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.fixtures)

    def setUp(self):
        self.fixture = self.fixtures.content_fixture(self)
        self.root = self.fixture.root
        (self.root / '.decl-index.json').write_text('{}')
        self.stack = contextlib.ExitStack()
        self.addCleanup(self.stack.close)
        for name, value in [('ROOT', self.root), ('LEAN_DIR', self.root / 'PhysProof'),
                            ('SCRIPTS_DIR', self.root / 'scripts'),
                            ('ILEAN_ROOT', self.root / '.lake/build/lib/lean')]:
            self.stack.enter_context(patch.object(atlas, name, str(value)))
        real_run = subprocess.run
        self.commands = []
        def run(cmd, **kwargs):
            self.commands.append(list(cmd))
            if any('axiom-closure-census.py' in str(arg) or 'build-decl-index.py' in str(arg) for arg in cmd):
                raise AssertionError('Real-binding controls must not regenerate or invoke Lean')
            return real_run(cmd, **kwargs)
        self.stack.enter_context(patch.object(atlas.subprocess, 'run', side_effect=run))
        args = SimpleNamespace(modules_prefix=[], allow_stale=False, out=str(self.root / 'out'),
                               force=True, stars=2, no_numpy=True)
        self.a = atlas.Atlas(args)
        self.a.decl_index = {'f': ['PhysProof/A.lean']}
        dc = atlas.Decl('good', 'PhysProof.A', 'PhysProof/A.lean', 0)
        dc.kind = 't'
        self.a.decls = [dc]

    def stage1(self):
        atlas.stage1_freshness(self.a)
        self.assertTrue(self.a.census_current)
        self.assertEqual(self.a.report['stage1']['censusStatus'], 'current')

    def assert_stage6_aborts(self):
        with self.assertRaises(SystemExit) as caught:
            atlas.stage6_semantics(self.a)
        self.assertEqual(caught.exception.code, 3)
        self.assertFalse(self.a.census_current)
        self.assertEqual(self.a.report['stage6']['censusStatus'], 'unverified')
        self.assertTrue(self.a.report['stage6']['censusReasons'])
        self.assertNotEqual(self.a.decls[0].status, atlas.STATUS['KERNEL_PURE'])
        self.assertFalse((self.root / 'out/inputs.sha').exists())

    def test_current_complete_pair_passes_both_stages(self):
        self.stage1()
        atlas.stage6_semantics(self.a)
        self.assertTrue(self.a.report['stage6']['censusCurrent'])
        self.assertEqual(self.a.decls[0].status, atlas.STATUS['KERNEL_PURE'])
        self.assertEqual(self.a.report['stage6']['censusPureNames'], 1)
        self.assertEqual(self.a.report['stage6']['censusImpure'], 1)

    def test_unbound_replacement_cannot_borrow_stage1_current(self):
        self.stage1()
        (self.root / '.axiom-closure-census.json').write_text('{"impure":{}}')
        (self.root / '.axiom-closure-pure.json').write_text('{"pure_names":["good"]}')
        self.assert_stage6_aborts()

    def test_valid_different_pair_cannot_use_stage1_inputs_hash(self):
        self.stage1()
        f = self.fixture
        f.c['impure'] = {'good': {'module': 'PhysProof.A', 'axioms': ['sorryAx']}}
        f.c['carriers'] = {'sorryAx': ['good']}
        f.p['pure_names'] = ['Fixture.open']
        f.p['pure_modules'] = {'Fixture.open': 'PhysProof.A'}
        f.resign()
        self.fixtures.write_pair(f)
        self.assertTrue(f.status()['current'])  # Real API accepts this different fixture measurement.
        self.assert_stage6_aborts()

    def test_byte_equivalent_pair_replacement_remains_accepted(self):
        self.stage1()
        self.fixtures.write_pair(self.fixture)
        atlas.stage6_semantics(self.a)
        self.assertTrue(self.a.report['stage6']['censusCurrent'])

    def test_malformed_or_missing_sibling_after_stage1_aborts(self):
        for filename in ['.axiom-closure-census.json', '.axiom-closure-pure.json']:
            for payload in [None, 'null', '[]', '"scalar"', '{']:
                with self.subTest(filename=filename, payload=payload):
                    self.fixtures.write_pair(self.fixture)
                    self.stage1()
                    path = self.root / filename
                    if payload is None:
                        path.unlink()
                    else:
                        path.write_text(payload)
                    self.assert_stage6_aborts()

    def test_same_pair_but_changed_source_after_stage1_aborts(self):
        self.stage1()
        self.fixture.same_mtime_edit(self.root / 'PhysProof/A.lean')
        self.assert_stage6_aborts()

    def test_same_pair_but_changed_artifact_after_stage1_aborts(self):
        self.stage1()
        self.fixture.same_mtime_edit(self.root / '.lake/build/lib/lean/PhysProof/A.olean')
        self.assert_stage6_aborts()

    def test_missing_strict_api_after_stage1_aborts(self):
        self.stage1()
        with patch.object(atlas, 'import_script', return_value=SimpleNamespace(cache_pair_usable=lambda *a: True)):
            self.assert_stage6_aborts()

    def test_failed_strict_evaluator_after_stage1_aborts(self):
        self.stage1()
        def fail(*args, **kwargs):
            raise RuntimeError('fixture strict evaluator failure')
        with patch.object(atlas, 'import_script', return_value=SimpleNamespace(census_status=fail)):
            self.assert_stage6_aborts()

    def test_standalone_stage6_does_not_trust_unbound_current_flag(self):
        self.a.census_current = True
        (self.root / '.axiom-closure-census.json').write_text('{"impure":{}}')
        (self.root / '.axiom-closure-pure.json').write_text('{"pure_names":["good"]}')
        atlas.stage6_semantics(self.a)
        self.assertFalse(self.a.report['stage6']['censusCurrent'])
        self.assertEqual(self.a.decls[0].status, atlas.STATUS['UNCENSUSED'])

    def test_current_pair_preserves_stage1_cache_hit(self):
        self.stage1()
        out = self.root / 'out'
        out.mkdir()
        (out / 'inputs.sha').write_text(self.a.inputs_sha)
        (out / 'manifest.json').write_text('{"hash":"fixture"}')
        (out / 'atlas-fixture.bin.gz').write_bytes(b'fixture cached bytes; not an atlas certificate')
        self.a.args.force = False
        with self.assertRaises(SystemExit) as caught:
            atlas.stage1_freshness(self.a)
        self.assertEqual(caught.exception.code, 0)

    def test_old_pipeline_version_cache_identity_is_invalidated(self):
        fresh = atlas.compute_inputs_sha([], lambda _: '', [])
        with patch.object(atlas, '__version__', '1.2.0'):
            previous = atlas.compute_inputs_sha([], lambda _: '', [])
        self.assertNotEqual(fresh, previous)


if __name__ == '__main__':
    unittest.main()
