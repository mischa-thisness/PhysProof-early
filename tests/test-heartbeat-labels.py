#!/usr/bin/env python3
"""Named reflections survive publication and stay separate from older entries."""
import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from _heartbeat_re import HB_HEADER_RE, count, labels, max_label


def load(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / 'scripts' / f'{name}.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


extract = load('extract-heartbeats')
digest = load('extract-heartbeat-digest')
signals = load('extract-heartbeat-signals')
lint = load('heartbeat-lint')
plays = load('plausible-plays')

SOURCE = '''### Heartbeat Codex / return journey
**2026-10-09 12:00 · session 928 · Return journey**

A named reflection. In plain language: retracing a route returns home.
<!-- plg: conf=90 -->

### Heartbeat 726, A dated record
**2026-10-09 11:39 · session 928 · A dated record**

The numbered reflection.

### Heartbeat OpenAI math / first landing
**2026-10-08 12:00 · session 927 · Earlier named entry**

- **What I want the next me to know:** This is an older directive.

### Heartbeat (sub-agent geometry) 2
**2026-10-08 11:00 · session 927 · Geometry reflection**

Sub-agent reflection.
'''


class HeartbeatLabelTests(unittest.TestCase):
    def test_publication_preserves_all_labels_and_body_boundaries(self):
        report = extract.build(SOURCE)
        self.assertEqual(report['count'], 4)
        self.assertEqual(report['latest_label'], 'Codex / return journey')
        first, numbered, earlier, sub = report['entries']
        self.assertIsNone(first['n'])
        self.assertEqual(first['session'], '928')
        self.assertEqual(first['title'], 'Return journey')
        self.assertNotIn('numbered reflection', first['body_md'])
        self.assertEqual(numbered['n'], 726)
        self.assertNotIn('older directive', numbered['body_md'])
        self.assertEqual(earlier['label'], 'OpenAI math / first landing')
        self.assertEqual(sub['subagent'], 'geometry')
        self.assertEqual(sub['n'], 2)

    def test_numeric_counter_does_not_consume_named_labels(self):
        self.assertEqual(count(SOURCE), 4)
        self.assertEqual(labels(SOURCE), [726, 2])
        self.assertEqual(max_label(SOURCE), 726)
        # A missing label cannot consume the next line as a header.
        self.assertIsNone(HB_HEADER_RE.search('### Heartbeat\nbody'))
        self.assertEqual(count('###  Heartbeat 3, Inline title\nBody'), 1)

    def test_lint_handles_names_without_comparing_them_to_integers(self):
        report = lint.analyze(SOURCE, 4)
        self.assertEqual(report['total'], 4)
        self.assertEqual(report['max_n'], 726)
        self.assertEqual(report['canonical_count'], report['bash_count'])
        self.assertIn('OpenAI math / first landing', report['plg_missing'])

    def test_digest_signals_and_directives_use_document_order(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'heartbeats.md'
            path.write_text(SOURCE)
            entries = digest.load_heartbeats(path)
            self.assertIn('Codex / return journey', digest.render_heartbeat(entries[0]))
            self.assertNotIn('older directive', entries[1]['body'])
            self.assertIsNone(plays.latest_heartbeat_directive(path))
            with patch.object(signals, 'NATURE', path):
                report = signals.extract_all()
            self.assertEqual(report['total_heartbeats'], 4)
            self.assertEqual(report['heartbeats'][0]['label'], 'Codex / return journey')
            self.assertIsNone(report['most_recent_number'])
            self.assertEqual(report['heartbeats'][1]['number'], 726)
            self.assertIn('Codex / return journey', signals.render_brief(report))


if __name__ == '__main__':
    unittest.main(verbosity=2)
