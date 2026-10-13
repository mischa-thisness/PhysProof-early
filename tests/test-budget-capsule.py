"""Isolated budget/clock controls; fixtures never become session evidence."""
from datetime import datetime, timedelta, timezone
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
SPEC = importlib.util.spec_from_file_location('budget_capsule', ROOT / 'scripts/budget-capsule.py')
BUDGET = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(BUDGET)


class BudgetCapsule(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='budget-capsule-control-')
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.journal = self.root / 'JOURNAL'
        self.journal.mkdir()
        (self.root / '.session-number').write_text('955')
        (self.journal / 'session-954.md').write_text('Synthetic previous journal')
        self.now = datetime(2026, 10, 13, 12, 20, tzinfo=timezone.utc)
        self.directory = self.journal / 'events/955'
        self.directory.mkdir(parents=True)
        self.start = self.now - timedelta(minutes=20)
        (self.directory / 'start.json').write_text(json.dumps({
            'event_id': 'start', 'session_id': '955', 'type': 'session_start',
            'timestamp': self.start.isoformat(), 'target': 'session_955', 'message': 'Synthetic start'}))
        env = patch.dict(os.environ, {}, clear=True)
        env.start()
        self.addCleanup(env.stop)

    def render(self, lines=(), selected=None):
        return BUDGET.render_capsule(list(lines), self.journal, selected=selected, now=self.now)

    def vitals(self, **values):
        return '[12:19:00] vitals |  | ' + json.dumps({
            'schema_version': 2, 'session_id': '955', 'session_state': 'active',
            'session_started_at': self.start.isoformat().replace('+00:00', 'Z'), 'session_ended_at': None,
            'session_clock_source': 'dated-session-events',
            'ts': (self.now - timedelta(seconds=10)).isoformat(),
            'sorrys_open': 8, 'sorrys_done': 650, 'proof_velocity_h': 3.0, **values})

    def test_allocated_session_not_last_journal_and_unscoped_vitals_unknown(self):
        text = self.render(['[12:01:00] vitals |  | {"session_elapsed_min":1382,"sorrys_open":999}'])
        self.assertTrue(text.startswith('session 955 ·'))
        self.assertIn('session elapsed 20m (active; dated session events)', text)
        self.assertNotIn('1382', text)
        self.assertNotIn('999', text)
        self.assertIn('vitals unverified', text)

    def test_fresh_matching_vitals_only(self):
        self.assertIn('open/done 8/650', self.render([self.vitals()]))
        for values in [{'session_id': '954'}, {'session_id': None}, {'schema_version': 1},
                       {'ts': (self.now - timedelta(hours=1)).isoformat()},
                       {'ts': (self.now + timedelta(seconds=1)).isoformat()}, {'ts': '2026-10-13T12:19:00'}]:
            with self.subTest(values=values):
                text = self.render([self.vitals(**values)])
                self.assertIn('vitals unverified', text)
                self.assertNotIn('open/done', text)

    def test_unknown_proof_attribution_never_uses_latest_journal(self):
        text = self.render(['[12:05:00] proved | synthetic_target | fixture'])
        self.assertIn('session attribution unknown', text)
        self.assertNotIn('this session', text)
        attributed_looking = self.render(['[12:00:00] session_start | session_955 | start',
                                          '[12:05:00] proved | peer_target | fixture'])
        self.assertIn('session attribution unknown', attributed_looking)
        self.assertNotIn('this session', attributed_looking)

    def test_snapshot_before_start_or_completion_is_unverified_even_when_fresh(self):
        self.start = self.now - timedelta(minutes=5)
        path = self.directory / 'start.json'
        event = json.loads(path.read_text())
        event['timestamp'] = self.start.isoformat()
        path.write_text(json.dumps(event))
        text = self.render([self.vitals(ts=(self.now - timedelta(seconds=599)).isoformat())])
        self.assertIn('vitals unverified', text)
        end = self.now - timedelta(minutes=2)
        event.update(event_id='end', type='session_end', timestamp=end.isoformat())
        (self.directory / 'end.json').write_text(json.dumps(event))
        text = self.render([self.vitals(session_state='completed', session_ended_at=end.isoformat().replace('+00:00', 'Z'),
                                        ts=(end - timedelta(seconds=1)).isoformat())])
        self.assertIn('vitals unverified', text)

    def test_invalid_velocity_is_unknown_but_numeric_zero_is_preserved(self):
        for velocity in [float('nan'), float('inf'), -1, '3', True, 10**500]:
            with self.subTest(velocity=velocity):
                text = self.render([self.vitals(proof_velocity_h=velocity)])
                self.assertIn('vitals unverified', text)
                self.assertNotIn('recorded proof velocity', text)
        self.assertIn('recorded proof velocity 0/h', self.render([self.vitals(proof_velocity_h=0)]))

    def test_limits_emitter_spacing_denominator_and_aged_reset(self):
        epoch = int(self.now.timestamp()) - 120
        text = self.render([f'[12:18:00] limits |  | 5h:25/50/600,7d:10/200/2400,ts:{epoch}'])
        self.assertIn('5h utilization 50%, reset in 8m (sample 120s old)', text)
        self.assertIn('7d utilization 5%, reset in 38m', text)
        self.assertNotIn('window elapsed', text)

    def test_limits_stale_unknown_future_and_expired_samples(self):
        for epoch, expected in [(int(self.now.timestamp())-900, 'recorded reset deadline passed; current countdown unknown (stale sample 900s old)'),
                                (int(self.now.timestamp())+1, 'reset countdown unknown (sample age unknown)'),
                                (None, 'reset countdown unknown (sample age unknown)')]:
            with self.subTest(epoch=epoch):
                suffix = f',ts:{epoch}' if epoch else ''
                self.assertIn(expected, self.render(['[12:00:00] limits | | 5h:4/100/600,7d:0/0/0'+suffix]))

    def test_latest_malformed_limits_cannot_resurrect_prior_sample(self):
        lines = [f'[12:19:00] limits |  | 5h:4/100/600,7d:4/100/900,ts:{int(self.now.timestamp())}',
                 '[12:20:00] limits |  | malformed']
        self.assertIn('limits unavailable', self.render(lines))

    def test_latest_malformed_vitals_cannot_resurrect_earlier_snapshot(self):
        self.assertIn('vitals unverified', self.render([self.vitals(), '[12:20:00] vitals |  | malformed']))

    def test_missing_clock_cannot_use_legacy_elapsed(self):
        (self.directory / 'start.json').unlink()
        text = self.render([self.vitals(session_elapsed_min=1382)])
        self.assertIn('session elapsed unknown', text)
        self.assertNotIn('1382', text)

    def test_cli_explicit_session_and_composer_selection(self):
        scripts = self.root / 'scripts'
        scripts.mkdir()
        for name in ['budget-capsule.py', '_session_clock.py', '_session_continuity.py']:
            shutil.copyfile(ROOT / 'scripts' / name, scripts / name)
        (self.root / '.session-number').write_text('954')
        env = {'PATH': os.defpath, 'PYTHONDONTWRITEBYTECODE': '1'}
        proc = subprocess.run(['python3', str(scripts / 'budget-capsule.py'), '--session', '955'],
                              cwd=self.root, env=env, capture_output=True, text=True, check=True)
        self.assertTrue(proc.stdout.startswith('session 955 ·'))
        spec = importlib.util.spec_from_file_location('budget_composer', ROOT / 'scripts/compose-briefing.py')
        composer = importlib.util.module_from_spec(spec)
        with patch.dict(os.environ, {'PROJECT_DIR': str(self.root), 'PHYSPROOF_SESSION_ID': '955'}, clear=True):
            spec.loader.exec_module(composer)
            text = composer.s_budget()  # real helper subprocess, no lifecycle or emitter
        self.assertTrue(text.startswith('session 955 ·'), text)


if __name__ == '__main__':
    unittest.main()
