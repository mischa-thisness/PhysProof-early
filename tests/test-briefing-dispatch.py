#!/usr/bin/env python3
"""Calling-transcript dispatch checks with a fixture verifier; no live events."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
HOOK = ROOT / '.claude/hooks/enforce-briefing-ingestion.js'


class DispatchTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='briefing-dispatch-')
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / 'scripts').mkdir()
        (self.root / '.emit-stats-done').write_text('fixture')
        self.transcript = str(self.root / 'caller.jsonl')
        Path(self.transcript).write_text('fixture')

    def verifier(self, status='ok', rc=0, raw=None):
        result = {'status': status, 'read': 4, 'mandated': 4, 'unread_count': 0,
                  'partial_count': 0, 'partial': [], 'unread': []}
        text = json.dumps(result) if raw is None else raw
        (self.root / 'scripts/verify-docs-read.py').write_text(
            'import pathlib,sys\npathlib.Path("args.json").write_text(repr(sys.argv))\n'
            + 'print(' + repr(text) + ')\nsys.exit(' + str(rc) + ')\n')

    def dispatch(self, data=None):
        payload = {'tool_name': 'Task', 'transcript_path': self.transcript} if data is None else data
        result = subprocess.run(['node', str(HOOK)], input=json.dumps(payload), text=True,
                                capture_output=True, cwd=self.root,
                                env={**os.environ, 'CLAUDE_PROJECT_DIR': str(self.root)}, timeout=15)
        self.assertEqual(result.returncode, 0, result.stderr)
        return json.loads(result.stdout)

    def assert_unverified(self, result):
        self.assertEqual(result['decision'], 'approve')
        self.assertIn('UNVERIFIED', result['systemMessage'])

    def test_missing_caller_transcript_never_samples_peer(self):
        self.verifier()
        self.assert_unverified(self.dispatch({'tool_name': 'Task'}))
        self.assertFalse((self.root / 'args.json').exists())

    def test_missing_verifier_is_explicitly_unverified(self):
        self.assert_unverified(self.dispatch())

    def test_exit_status_must_match_success(self):
        self.verifier(rc=1)
        self.assert_unverified(self.dispatch())

    def test_bad_output_is_explicitly_unverified(self):
        self.verifier(raw='not json')
        self.assert_unverified(self.dispatch())

    def test_success_requires_coverage_shape(self):
        self.verifier(raw='{"status": "ok"}')
        self.assert_unverified(self.dispatch())

    def test_supported_success_passes_calling_path(self):
        self.verifier()
        self.assertEqual(self.dispatch(), {'decision': 'approve'})
        self.assertIn(self.transcript, (self.root / 'args.json').read_text())
        self.assertIn('--transcript', (self.root / 'args.json').read_text())

    def test_incomplete_blocks(self):
        self.verifier(status='incomplete', rc=1)
        result = self.dispatch()
        self.assertEqual(result['decision'], 'block')
        self.assertIn('contract is not met', result['reason'])

    def test_undetermined_retains_advisory_policy(self):
        self.verifier(status='undetermined', rc=2)
        self.assert_unverified(self.dispatch())

    def test_confirmed_docs_still_requires_stats_flag(self):
        self.verifier()
        (self.root / '.emit-stats-done').unlink()
        self.assertEqual(self.dispatch()['decision'], 'block')

    def test_non_dispatch_is_unaffected(self):
        self.assertEqual(self.dispatch({'tool_name': 'Read'}), {'decision': 'approve'})
        self.assertFalse((self.root / 'args.json').exists())


if __name__ == '__main__':
    unittest.main()
