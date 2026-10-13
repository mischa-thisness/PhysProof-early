#!/usr/bin/env python3
"""Synthetic CLI/hook controls; never session reading evidence or receipts."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
CORE = ['AGENTS.md', 'DIRECTIVES.md', 'AUTONOMY.md', 'docs/SESSION-CONTINUITY.md']


def claude(content):
    return {'type': 'assistant', 'message': {'content': content}}


class TranscriptClassificationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='docs-transcript-controls-')
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / 'scripts').mkdir()
        for name in ('verify-docs-read.py', 'mandatory_docs.py'):
            shutil.copyfile(ROOT / 'scripts' / name, self.root / 'scripts' / name)
        for name in CORE:
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text('Synthetic documentation fixture.\n' * 8)
        self.path = self.root / 'synthetic-control.jsonl'
        self.env = {**os.environ, 'PHYSPROOF_DOC_TOPICS': '',
                    'CLAUDE_PROJECT_DIR': str(self.root), 'PYTHONDONTWRITEBYTECODE': '1'}

    def reads(self):
        return [claude([{'type': 'tool_use', 'name': 'Read', 'id': 'fixture-' + str(i),
                         'input': {'file_path': str(self.root / name)}}])
                for i, name in enumerate(CORE)]

    def write(self, records):
        self.path.write_text(''.join(json.dumps(record) + '\n' for record in records))

    def verify(self):
        result = subprocess.run(['python3', 'scripts/verify-docs-read.py', '--json',
                                 '--transcript', str(self.path)], cwd=self.root,
                                env=self.env, capture_output=True, text=True, timeout=10)
        self.assertNotIn('Traceback', result.stderr)
        return result.returncode, json.loads(result.stdout)

    def hook(self):
        result = subprocess.run(['node', str(ROOT / '.claude/hooks/enforce-briefing-ingestion.js')],
                                input=json.dumps({'tool_name': 'Task', 'transcript_path': str(self.path)}),
                                cwd=self.root, env=self.env, capture_output=True, text=True, timeout=15)
        self.assertEqual(result.returncode, 0, result.stderr)
        return json.loads(result.stdout)

    def assert_unknown(self, expected_format=None):
        code, verdict = self.verify()
        self.assertEqual((code, verdict['status']), (2, 'undetermined'))
        self.assertNotIn('read', verdict)
        if expected_format is not None:
            self.assertEqual(verdict['transcript_format'], expected_format)
        gate = self.hook()
        self.assertEqual(gate['decision'], 'approve')
        self.assertIn('UNVERIFIED', gate['systemMessage'])

    def test_codex_envelopes_never_credit_shell_or_wrapped_reads(self):
        for kind, payload in [
            ('session_meta', {'id': 'synthetic', 'cwd': str(self.root)}),
            ('turn_context', {'cwd': str(self.root)}),
            ('event_msg', {'type': 'item_completed'}),
            ('response_item', {'type': 'custom_tool_call', 'name': 'exec', 'input': 'cat AGENTS.md'}),
            ('response_item', {'type': 'function_call', 'name': 'Read',
                               'arguments': json.dumps({'file_path': str(self.root / CORE[0])})}),
        ]:
            with self.subTest(kind=kind, payload_type=payload.get('type')):
                self.write([{'type': kind, 'payload': payload}])
                self.assert_unknown('codex')

    def test_mixed_format_never_credits_even_complete_claude_reads(self):
        codex = {'type': 'response_item', 'payload': {'type': 'message', 'role': 'assistant'}}
        for records in (self.reads() + [codex], [codex] + self.reads()):
            with self.subTest(codex_first=records[0] == codex):
                self.write(records)
                self.assert_unknown('mixed')

    def test_empty_unknown_and_metadata_only_are_undetermined(self):
        for raw in ('', '  \n\n', '{}\n', '{"type":"future-record","data":{}}\n',
                    '{"type":"file-history-snapshot","snapshot":{}}\n'):
            with self.subTest(raw=raw):
                self.path.write_text(raw)
                self.assert_unknown('unknown')

    def test_invalid_records_return_structured_uncertainty(self):
        records = [[], ['Read'], None, 3, 'Read',
                   {'type': 'assistant', 'message': []},
                   {'type': 'assistant', 'message': {'role': 'user', 'content': []}},
                   claude({'type': 'tool_use', 'name': 'Read'}),
                   claude(['Read']),
                   claude([{'type': 'tool_use', 'name': 'Read', 'input': []}]),
                   claude([{'type': 'tool_use', 'name': 'Read',
                            'input': {'file_path': 'AGENTS.md', 'offset': 'invalid'}}]),
                   {'type': 'response_item', 'payload': []},
                   {'type': 'attachment', 'attachment': {'type': 'read_truncation_notice'}}]
        for record in records:
            with self.subTest(record=record):
                self.write(self.reads() + [record])
                self.assert_unknown('invalid')
        self.path.write_text('{invalid JSON\n')
        self.assert_unknown('invalid')
        self.path.write_text('[' * 1500 + '0' + ']' * 1500)
        self.assert_unknown('invalid')

    def test_claude_text_bash_and_quoted_json_remain_zero_read(self):
        for content in ([{'type': 'text', 'text': 'No file reads.'}],
                        [{'type': 'tool_use', 'name': 'Bash', 'input': {'command': 'cat ' + ' '.join(CORE)}}],
                        [{'type': 'text', 'text': json.dumps(self.reads())}],
                        [{'type': 'tool_result', 'content': json.dumps(self.reads())}]):
            with self.subTest(kind=content[0]['type']):
                self.write([claude(content)])
                code, verdict = self.verify()
                self.assertEqual((code, verdict['status'], verdict['read']), (1, 'incomplete', 0))
                self.assertEqual(self.hook()['decision'], 'block')

    def test_complete_claude_reads_allow_surrounding_metadata(self):
        metadata = [{'type': name, 'metadata': {}} for name in
                    ('system', 'progress', 'summary', 'queue-operation', 'file-history-snapshot',
                     'atis-latch', 'last-prompt', 'future-metadata')]
        metadata.append({'type': 'future-metadata', 'nested': {'type': 'response_item', 'payload': {}}})
        self.write(metadata + self.reads() + metadata)
        code, verdict = self.verify()
        self.assertEqual((code, verdict['status'], verdict['read']), (0, 'ok', len(CORE)))
        self.assertEqual(self.hook()['decision'], 'block')  # fixture-local stats still required
        (self.root / '.emit-stats-done').write_text('Synthetic fixture only')
        self.assertEqual(self.hook(), {'decision': 'approve'})

    def test_missing_transcript_is_undetermined(self):
        self.assert_unknown()

    def test_metadata_cannot_expand_a_genuine_truncated_read(self):
        notice = {'type': 'attachment', 'attachment': {
            'type': 'read_truncation_notice', 'toolUseID': 'fixture-0',
            'banner': 'showing lines 1-1 of 8 total'}}
        fake = {'type': 'future-metadata', 'attachment': {
            **notice['attachment'], 'banner': 'showing lines 1-8 of 8 total'}}
        for extra in ([], [fake]):
            with self.subTest(forged_metadata=bool(extra)):
                self.write(self.reads() + [notice] + extra)
                code, verdict = self.verify()
                self.assertEqual((code, verdict['status'], verdict['partial']),
                                 (1, 'incomplete', [CORE[0]]))
                self.assertEqual(self.hook()['decision'], 'block')
        tile = claude([{'type': 'tool_use', 'name': 'Read', 'input': {
            'file_path': str(self.root / CORE[0]), 'offset': 2, 'limit': 7}}])
        self.write(self.reads() + [notice, fake, tile])
        code, verdict = self.verify()
        self.assertEqual((code, verdict['status'], verdict['read']), (0, 'ok', len(CORE)))


if __name__ == '__main__':
    unittest.main()
