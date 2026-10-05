#!/usr/bin/env python3
"""Heartbeat publication controls in isolated directories; no real network."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]


class HeartbeatPublicationTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        (self.root / 'scripts').mkdir()
        shutil.copy2(ROOT / 'scripts/emit-heartbeat.sh', self.root / 'scripts/emit-heartbeat.sh')
        (self.root / 'heartbeats.md').write_text('# Reflections\n\n## Heartbeats\nMost recent first.\n\n---\n\n### Heartbeat 1\nExisting entry.\n')
        self.env = {k: v for k, v in os.environ.items() if not k.startswith('PHYSPROOF_')}

    def tearDown(self):
        self.tmp.cleanup()

    def stub_sync(self, body):
        path = self.root / 'scripts/sync-heartbeats.sh'
        path.write_text('#!/bin/bash\n' + body + '\n')
        path.chmod(0o755)

    def emit(self):
        return subprocess.run(['bash', str(self.root / 'scripts/emit-heartbeat.sh'), '2', '--session', '916',
            '--title', 'An observed change', '--plg-conf', '70', 'One changed belief. In plain language: a receipt is a checkpoint.'],
            env=self.env, capture_output=True, text=True, timeout=10)

    def assert_retained(self):
        text = (self.root / 'heartbeats.md').read_text()
        self.assertIn('### Heartbeat 2', text)
        self.assertIn('### Heartbeat 1', text)

    def test_caller_waits_for_sync_acknowledgement(self):
        self.stub_sync('sleep 0.4\nprintf "done" > "$(dirname "$0")/../sync-completed"\necho "  heartbeats.json synced to dashboard (100 bytes)"')
        start = time.monotonic()
        result = self.emit()
        elapsed = time.monotonic() - start
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue((self.root / 'sync-completed').exists(), 'caller returned before sync completed')
        self.assertGreaterEqual(elapsed, 0.35)
        self.assertIn('public readback not checked', result.stdout)
        self.assert_retained()

    def test_sync_failure_is_awaited_and_propagated_without_losing_entry(self):
        self.stub_sync('sleep 0.2\necho "stub transport failed" >&2\nexit 23')
        result = self.emit()
        self.assertEqual(result.returncode, 23, 'publication failure must not return success')
        self.assertIn('stub transport failed', result.stderr)
        self.assertIn('local heartbeat retained', result.stderr)
        self.assert_retained()

    def test_zero_exit_without_acknowledgement_is_not_publication_success(self):
        self.stub_sync('echo "SKIP missing-creds" > "$(dirname "$0")/../.sync-heartbeats.log"\nexit 0')
        result = self.emit()
        self.assertNotEqual(result.returncode, 0, 'offline sync must not count as acknowledged publication')
        self.assertIn('publication unconfirmed', result.stderr)
        self.assertIn('local heartbeat retained', result.stderr)
        self.assert_retained()

    def test_missing_sync_script_is_explicit_failure_with_local_entry(self):
        result = self.emit()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('local heartbeat retained', result.stderr)
        self.assert_retained()


if __name__ == '__main__':
    unittest.main(verbosity=2)
