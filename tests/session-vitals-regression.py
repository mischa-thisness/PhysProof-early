"""The live 'open' pill counts source-backed work, not orphan DB records."""
import importlib.util
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from datetime import datetime, timedelta, timezone
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('session_vitals', ROOT / 'scripts/session-vitals.py')
VITALS = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(VITALS)
from _session_clock import read_clock


class SessionIdentity(unittest.TestCase):
    """Synthetic dated archive controls; never actual session records."""
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='session-clock-control-')
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / '.session-number').write_text('955')
        self.start = datetime(2026, 10, 13, 12, tzinfo=timezone.utc)
        self.now = self.start + timedelta(minutes=20)
        self.env = patch.dict(os.environ, {}, clear=True)
        self.env.start()
        self.addCleanup(self.env.stop)

    def event(self, name, kind, minutes=0, sid='955', **overrides):
        directory = self.root / 'JOURNAL/events' / sid
        directory.mkdir(parents=True, exist_ok=True)
        event = {'event_id': name, 'type': kind, 'session_id': sid,
                 'timestamp': (self.start + timedelta(minutes=minutes)).isoformat(),
                 'target': 'session_' + sid if kind.startswith('session_') else 'synthetic_target',
                 'message': 'Synthetic event control only', **overrides}
        path = directory / (name + '.json')
        path.write_text(json.dumps(event))
        return path

    def clock(self, **kwargs):
        return read_clock(self.root, now=self.now, **kwargs)

    def test_allocated_identity_does_not_follow_latest_journal(self):
        (self.root / 'JOURNAL').mkdir()
        (self.root / 'JOURNAL/session-954.md').write_text('Synthetic completed journal')
        self.event('start', 'session_start')
        result = self.clock()
        self.assertEqual((result['session_id'], result['session_elapsed_min']), ('955', 20))
        self.assertEqual(result['session_state'], 'active')

    def test_invalid_explicit_identity_cannot_fall_back_to_disk(self):
        self.event('start', 'session_start')
        for value in ['', '0', '-1', '955x', '0955']:
            with self.subTest(value=value), patch.dict(os.environ, {'PHYSPROOF_SESSION_ID': value}):
                result = self.clock()
                self.assertIsNone(result['session_id'])
                self.assertIsNone(result['session_elapsed_min'])
        self.assertIsNone(self.clock(selected='invalid')['session_id'])

    def test_duplicate_starts_do_not_reset_clock_or_proof_count(self):
        self.event('start', 'session_start')
        self.event('proof', 'proved', 5)
        self.event('ingestion', 'session_start', 10)
        self.event('peer-proof', 'proved', 15, sid='954')
        (self.root / 'JOURNAL/activity.log').write_text('[12:19:00] proved | duplicate | same event\n')
        result = self.clock()
        self.assertEqual((result['session_elapsed_min'], result['session_proofs']), (20, 1))

    def test_first_end_stops_clock_despite_later_ingestion_start(self):
        self.event('start', 'session_start')
        self.event('end', 'session_end', 8, target='955')
        self.event('later-start', 'session_start', 10)
        self.event('later-proof', 'proved', 12)
        self.event('later-end', 'session_end', 15)
        for now in [self.now, self.now + timedelta(days=1)]:
            result = read_clock(self.root, now=now)
            self.assertEqual((result['session_state'], result['session_elapsed_min'], result['session_proofs']),
                             ('completed', 8, 0))

    def test_missing_window_is_unknown_and_valid_zero_is_zero(self):
        result = self.clock()
        self.assertIsNone(result['session_proofs'])
        self.assertIsNone(result['session_elapsed_min'])
        self.event('start', 'session_start')
        self.assertEqual(self.clock()['session_proofs'], 0)

    def test_invalid_or_ambiguous_archive_is_unknown(self):
        controls = [({'timestamp': '2026-10-13T12:00:00'}, 'start'),
                    ({'timestamp': '2026-10-14T12:00:00Z'}, 'start'),
                    ({'session_id': '954'}, 'start'),
                    ({'event_id': 'different'}, 'start'),
                    ({'target': 'session_954'}, 'start'),
                    ({'timestamp': 'nonsense'}, 'start')]
        for fields, name in controls:
            with self.subTest(fields=fields):
                self.event(name, 'session_start', **fields)
                result = self.clock()
                self.assertEqual(result['session_state'], 'unknown')
                self.assertIsNone(result['session_elapsed_min'])
        self.event('start', 'session_start')
        self.event('early-end', 'session_end', -1)
        self.assertEqual(self.clock()['session_state'], 'unknown')

    def test_unreadable_records_and_missing_start_are_unknown(self):
        path = self.event('only-end', 'session_end', 5)
        self.assertIsNone(self.clock()['session_elapsed_min'])
        for raw in ['[]', '{broken', 'null']:
            path.write_text(raw)
            self.assertEqual(self.clock()['session_state'], 'unknown')

    def test_archive_parent_symlinks_cannot_supply_evidence(self):
        self.event('start', 'session_start')
        original = self.root / 'JOURNAL/events'
        moved = self.root / 'external-events'
        original.rename(moved)
        original.symlink_to(moved, target_is_directory=True)
        self.assertEqual(self.clock()['session_state'], 'unknown')

    def test_order_and_outside_window_events_do_not_change_counts(self):
        self.event('z-start', 'session_start')
        self.event('b-before', 'proved', -1)
        self.event('c-proof', 'proved', 5)
        self.event('a-end', 'session_end', 10)
        self.event('d-after', 'proved', 15)
        self.assertEqual(self.clock()['session_proofs'], 1)

    def test_cli_ignores_day_old_peer_harness_and_preserves_project_counts(self):
        # Exercise the real command with an isolated HOME and project tree.
        for name in ['session-vitals.py', '_session_clock.py', '_session_continuity.py', '_build_status.py',
                     '_lean_sources.py']:
            dest = self.root / 'scripts' / name
            dest.parent.mkdir(exist_ok=True)
            shutil.copyfile(ROOT / 'scripts' / name, dest)
        now = datetime.now(timezone.utc)
        self.start = now - timedelta(minutes=5)
        self.event('actual-shape-start', 'session_start')
        (self.root / '.sorry-db').write_text(json.dumps({'stats': {'total': 9, 'orphaned': 1, 'done': 650}}))
        home = self.root / 'home'
        peer = home / '.claude/projects' / ('-' + str(self.root).replace('/', '-').lstrip('-'))
        peer.mkdir(parents=True)
        (peer / 'peer.jsonl').write_text(json.dumps({'timestamp': (now - timedelta(days=1)).isoformat(),
            'type': 'assistant', 'message': {'usage': {'output_tokens': 999999}}}) + '\n')
        env = {**os.environ, 'PATH': os.defpath, 'HOME': str(home), 'PYTHONDONTWRITEBYTECODE': '1'}
        process = subprocess.run(['python3', str(self.root / 'scripts/session-vitals.py')],
                                 env=env, capture_output=True, text=True, check=True)
        result = json.loads(process.stdout)
        self.assertEqual((result['schema_version'], result['session_id'], result['session_elapsed_min']), (2, '955', 5))
        self.assertEqual((result['sorrys_open'], result['sorrys_done']), (8, 650))
        self.assertEqual(result['build_status'], 'unknown')
        for field in ['active_agents', 'total_agents', 'tokens_per_proof', 'max_agent_ctx_pct', 'max_agent_name', 'compressions']:
            self.assertIsNone(result[field])
        self.assertEqual(result['harness_metrics_status'], 'unverified')


class SessionVitalsCounts(unittest.TestCase):
    def count(self, stats):
        with tempfile.TemporaryDirectory() as tmp:
            database = Path(tmp) / 'sorry-db.json'
            database.write_text(json.dumps({'stats': stats}))
            with patch.object(VITALS, 'SORRY_DB', database):
                return VITALS.get_sorry_counts()

    def test_orphan_excluded_and_permanent_admissions_already_separate(self):
        self.assertEqual(self.count({'total': 8, 'open': 7, 'orphaned': 1,
                                     'permanent': 32, 'done': 649}), (7, 649))

    def test_zero_open_with_orphan_and_permanent_admissions(self):
        self.assertEqual(self.count({'total': 1, 'open': 0, 'orphaned': 1,
                                     'permanent': 32, 'done': 649}), (0, 649))

    def test_other_live_work_statuses_and_legacy_counts_are_preserved(self):
        # 'open' alone omits ready/blocked/in-progress work included in total.
        self.assertEqual(self.count({'total': 5, 'open': 2, 'ready': 2,
                                     'orphaned': 1, 'permanent': 32, 'done': 649}), (4, 649))
        self.assertEqual(self.count({'total': 7, 'done': 649}), (7, 649))


class BuildEvidence(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.root.joinpath('PhysProof').mkdir()
        for name, value in [('PROJECT_ROOT', self.root),
                            ('BUILD_TRACE', self.root / 'old.trace'),
                            ('BUILD_STATUS_FILE', self.root / '.build-status')]:
            patcher = patch.object(VITALS, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        clock = patch.object(VITALS.time, 'time', return_value=1000)
        clock.start()
        self.addCleanup(clock.stop)
        self.write('PhysProof/Main.lean', '', 50)
        for name in ('PhysProof.lean', 'lakefile.lean', 'lake-manifest.json', 'lean-toolchain'):
            self.write(name, '', 50)

    def write(self, name, content='', stamp=100):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)
        os.utime(path, (stamp, stamp))

    def full_build(self):
        self.write('.last-build-output.target', '', 80)
        self.write('.last-build-output', 'Build completed successfully', 90)
        self.write('.last-build-output.exit', '0', 90)
        self.write('.build-clean-stamp', '', 100)

    def test_trace_or_legacy_success_is_not_whole_project_evidence(self):
        self.write('old.trace')
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')
        self.write('.build-status', 'unsuccessful')
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')

    def test_full_build_reports_stamp_age_not_older_trace_age(self):
        self.full_build()
        self.write('old.trace', '', 10)
        self.assertEqual(VITALS.get_build_status(), ('clean', 900))

    def test_new_failure_overrides_previous_clean(self):
        self.full_build()
        self.write('.build-status', 'clean', 90)
        self.write('.last-build-output.target', 'PhysProof.Main', 110)
        self.write('.last-build-output.exit', '1', 120)
        self.assertEqual(VITALS.get_build_status(), ('broken', 880))

    def test_missing_or_invalid_completion_cannot_report_clean(self):
        for result in [None, '', 'junk', '-1', '256']:
            with self.subTest(result=result):
                self.full_build()
                self.write('.last-build-output.target', '', 110)
                (self.root / '.last-build-output.exit').unlink()
                if result is not None:
                    self.write('.last-build-output.exit', result, 120)
                self.assertEqual(VITALS.get_build_status()[0], 'unknown')

    def test_targeted_success_does_not_certify_or_refresh_full_build(self):
        self.write('.last-build-output.target', 'PhysProof.Main', 110)
        self.write('.last-build-output.exit', '0', 120)
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')
        self.write('.build-clean-stamp', '', 100)
        self.assertEqual(VITALS.get_build_status(), ('clean', 900))

    def test_source_or_build_configuration_changed_after_full_build(self):
        for name in ['PhysProof/Main.lean', 'PhysProof.lean', 'lakefile.lean',
                     'lakefile.toml', 'lake-manifest.json', 'lean-toolchain']:
            with self.subTest(name=name):
                self.full_build()
                self.write(name, '', 110)
                self.assertEqual(VITALS.get_build_status()[0], 'unknown')
                self.write(name, '', 50)

    def test_new_full_stamp_supersedes_an_old_failed_log(self):
        self.full_build()
        self.write('.last-build-output.exit', '1', 90)
        self.assertEqual(VITALS.get_build_status(), ('clean', 900))

    def test_incomplete_attempt_cannot_be_hidden_by_late_stamp(self):
        self.full_build()
        (self.root / '.last-build-output.exit').unlink()
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')

    def test_exit_from_prior_attempt_cannot_certify_new_target(self):
        self.full_build()
        self.write('.last-build-output.target', 'PhysProof.Main', 110)
        self.assertEqual(VITALS.get_build_status()[0], 'unknown')

    def test_missing_required_build_input_is_not_clean(self):
        for name in ('PhysProof.lean', 'lakefile.lean', 'lake-manifest.json', 'lean-toolchain'):
            with self.subTest(name=name):
                self.full_build()
                (self.root / name).unlink()
                self.assertEqual(VITALS.get_build_status()[0], 'unknown')
                self.write(name, '', 50)


if __name__ == '__main__':
    unittest.main()
