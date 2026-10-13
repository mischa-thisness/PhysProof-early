#!/usr/bin/env python3
"""Dispatch controls with fixture and real verifiers, using isolated transcripts.

The real-verifier controls copy its source and manifest into a disposable project
and create fixture documents, transcripts and stats flags there. No live transcript
or user HOME override is used, and no stats are actually emitted.
"""
import importlib.util
import json
import os
from pathlib import Path
import shutil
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

    def dispatch(self, data=None, *, topics='', raw_input=None):
        payload = {'tool_name': 'Task', 'transcript_path': self.transcript} if data is None else data
        result = subprocess.run(['node', str(HOOK)],
                                input=json.dumps(payload) if raw_input is None else raw_input, text=True,
                                capture_output=True, cwd=self.root,
                                env={**os.environ, 'CLAUDE_PROJECT_DIR': str(self.root),
                                     'PHYSPROOF_DOC_TOPICS': topics}, timeout=15)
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

    def test_malformed_input_is_explicitly_unverified(self):
        self.assert_unverified(self.dispatch(raw_input='not json'))

    def real_verifier(self, topics=()):
        for name in ('verify-docs-read.py', 'mandatory_docs.py'):
            shutil.copyfile(ROOT / 'scripts' / name, self.root / 'scripts' / name)
        spec = importlib.util.spec_from_file_location('fixture_mandatory_docs', self.root / 'scripts/mandatory_docs.py')
        manifest = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(manifest)
        documents = manifest.session_tier(topics=topics)
        for rel in documents:
            path = self.root / rel
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text('Synthetic documentation fixture.\n')
        return documents

    def record_reads(self, documents):
        Path(self.transcript).write_text(''.join(json.dumps({
            'type': 'assistant', 'message': {'content': [{
                'type': 'tool_use', 'name': 'Read', 'input': {'file_path': str(self.root / rel)}
            }]}
        }) + '\n' for rel in documents))

    def test_real_verifier_blocks_existing_unmet_calling_transcript(self):
        documents = self.real_verifier()
        self.record_reads(['unmandated-fixture.md'])
        result = self.dispatch()
        self.assertEqual(result['decision'], 'block')
        self.assertIn(f'0/{len(documents)} mandated files fully read', result['reason'])

    def test_real_verifier_confirms_met_contract_with_isolated_stats_flag(self):
        self.record_reads(self.real_verifier())
        self.assertEqual(self.dispatch(), {'decision': 'approve'})

    def test_real_verifier_requires_isolated_stats_flag_after_met_contract(self):
        self.record_reads(self.real_verifier())
        (self.root / '.emit-stats-done').unlink()
        result = self.dispatch()
        self.assertEqual(result['decision'], 'block')
        self.assertIn('emit usage stats', result['reason'])

    def test_real_verifier_preserves_selected_topic_contract(self):
        core = self.real_verifier()
        self.real_verifier(topics=['governance'])
        self.record_reads(core)
        result = self.dispatch(topics='governance')
        self.assertEqual(result['decision'], 'block')
        self.assertIn('docs/AUTONOMOUS-GOVERNANCE.md', result['reason'])


if __name__ == '__main__':
    unittest.main()
