#!/usr/bin/env python3
"""Structural composition smoke in a disposable project, with no live helpers.

Exercises the actual tier assembly, rendering, lazy pointers, fingerprints and
atomic main/sidecar writes. Section body providers are fixture doubles: scanner
behavior and failure propagation are checked in test-briefing-pipeline.py. This
replaces obsolete v3/count/quota assertions and never invokes emit.sh or scans,
rewrites, or publishes the calling checkout's generated state.
"""
from __future__ import annotations

import contextlib
import importlib.util
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))


class CompositionSmoke(unittest.TestCase):
    def test_heartbeat_carry_forward_preserves_authored_modal_markers(self):
        # Preserve the useful synthetic carry-forward coverage from the old
        # smoke test. Current digest keeps these authored markers verbatim.
        with tempfile.TemporaryDirectory(prefix='briefing-heartbeat-') as tmp:
            source = Path(tmp) / 'heartbeats.md'
            source.write_text('### Heartbeat 99\n**Fixture title**\n\n'
                              '- **What I want the next me to know:**\n'
                              '  - [D] A directive.\n  - [O] An observation.\n'
                              '  - [W] A question.\n')
            result = subprocess.run([sys.executable, str(ROOT / 'scripts/extract-heartbeat-digest.py'),
                                     '--path', str(source), '--last', '1'],
                                    capture_output=True, text=True, timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)
            for text in ['Heartbeat 99', '[D] A directive.', '[O] An observation.', '[W] A question.']:
                self.assertIn(text, result.stdout)

    def fixture(self, root, lazy):
        spec = importlib.util.spec_from_file_location('composer_smoke', ROOT / 'scripts/compose-briefing.py')
        module = importlib.util.module_from_spec(spec)
        (root / '.session-number').write_text('17')
        with mock.patch.dict(os.environ, {'PROJECT_DIR': str(root), 'BRIEFING_LAZY': str(int(lazy))}, clear=True):
            spec.loader.exec_module(module)
        return module

    def render(self, root, lazy):
        module = self.fixture(root, lazy)
        with contextlib.ExitStack() as stack:
            # A source change that accidentally starts a process escapes these
            # named helpers and fails rather than silently touching live state.
            stack.enter_context(mock.patch.object(module.subprocess, 'run', side_effect=AssertionError('unexpected live subprocess')))
            stack.enter_context(mock.patch.object(module.subprocess, 'Popen', side_effect=AssertionError('unexpected emitter')))
            stack.enter_context(mock.patch.object(module, 'emit'))
            stack.enter_context(mock.patch.object(module, 'warmup_helpers_parallel'))
            for name in dir(module):
                if name.startswith('s_') and callable(getattr(module, name)):
                    stack.enter_context(mock.patch.object(module, name, return_value=f'Fixture for {name}.'))
            stack.enter_context(contextlib.redirect_stderr(sys.stdout))
            self.assertEqual(module.main(), 0)
        return (root / '.session-briefing.md').read_text()

    def titles(self, text):
        return re.findall(r'^## (.+?)\s+<!-- fp:[0-9a-f]{8} -->$', text, re.M)

    def test_lazy_tiers_and_previous_briefing(self):
        with tempfile.TemporaryDirectory(prefix='briefing-composition-') as tmp:
            root = Path(tmp)
            previous = '# Previous intact briefing\n'
            (root / '.session-briefing.md').write_text(previous)
            text = self.render(root, True)
            reference = (root / '.session-briefing.reference.md').read_text()
            audit = (root / '.session-briefing.self-audit.md').read_text()
            self.assertTrue(text.startswith('# Session 17 Briefing'))
            titles = self.titles(text)
            self.assertEqual(len(titles), len(set(titles)))
            self.assertEqual(titles[0], 'MANDATORY DOCS — read before any action')
            self.assertIn('Governance state (collaboration at a glance)', titles)
            self.assertIn('REFERENCE tier (lazy-loaded)', titles)
            self.assertIn('SELF-AUDIT tier (lazy-loaded)', titles)
            self.assertIn('Known blind spots', audit)
            self.assertIn('Your instructions for session 17', audit)
            self.assertIn('Docs excerpts', reference)
            self.assertNotIn('<!-- SECTION-DIFF -->', text)
            self.assertEqual((root / '.session-briefing.prev.md').read_text(), previous)
            self.assertFalse(list(root.glob('*.tmp')))

    def test_monolithic_mode_includes_reference_and_audit(self):
        with tempfile.TemporaryDirectory(prefix='briefing-composition-') as tmp:
            root = Path(tmp)
            text = self.render(root, False)
            titles = self.titles(text)
            self.assertEqual(len(titles), len(set(titles)))
            self.assertIn('Your instructions for session 17', titles)
            self.assertIn("Known blind spots (what this briefing didn't tell you)", titles)
            self.assertNotIn('REFERENCE tier (lazy-loaded)', titles)
            self.assertFalse((root / '.session-briefing.reference.md').exists())


if __name__ == '__main__':
    unittest.main()
