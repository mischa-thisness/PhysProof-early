#!/usr/bin/env python3
"""Regression tests for CLAUDE.md's Next Priority block (scripts/next_priority.py).

On 2026-10-12 the generated section read "(check latest journal)" because the
generator knew three journal headings and Codex's loop journals used others.
These tests pin the shared vocabulary (journal_utils.NEXT_STEP_HEADINGS), the
choice of section, the honest absence line and the decision listing.
"""
from __future__ import annotations

import importlib.util
import sys
import tempfile
import types
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))

import journal_utils  # noqa: E402
from journal_utils import NEXT_STEP_HEADINGS, extract_next_steps, next_step_heading  # noqa: E402


def load(name: str):
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), ROOT / 'scripts' / f'{name}.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


next_priority = load('next_priority')
carry = load('extract-carryforward')
history = load('synthesize-history')


class FakeContinuity:
    """Stand-in for _session_continuity so tests need no valid record files."""

    def __init__(self, decisions):
        self.decisions = decisions

    def __enter__(self):
        self.saved = sys.modules.get('_session_continuity')
        fake = types.ModuleType('_session_continuity')
        fake.build_report = lambda root: {'decisions': self.decisions, 'warnings': []}
        sys.modules['_session_continuity'] = fake
        return self

    def __exit__(self, *exc):
        if self.saved is None:
            sys.modules.pop('_session_continuity', None)
        else:
            sys.modules['_session_continuity'] = self.saved


def repo(journals: dict[str, str]) -> Path:
    root = Path(tempfile.mkdtemp(prefix='next-priority-'))
    (root / 'JOURNAL').mkdir()
    for name, text in journals.items():
        (root / 'JOURNAL' / name).write_text(text, encoding='utf-8')
    return root


class Vocabulary(unittest.TestCase):
    def test_every_heading_names_itself(self):
        for heading in NEXT_STEP_HEADINGS:
            self.assertEqual(next_step_heading(heading), heading)
            self.assertEqual(next_step_heading(heading.upper()), heading)

    def test_codex_loop_headings_are_recognised(self):
        # Titles Codex's s930-s951 journals actually used.
        for title in ('What remains', 'What this leaves open', 'The next question',
                      'Remaining decisions', 'Carry-forward'):
            self.assertIsNotNone(next_step_heading(title), title)

    def test_qualifiers_are_accepted(self):
        for title in ('What should happen next (s954)', 'What should happen next:',
                      'What remains — Claude followup, 2026-10-12', 'Carry-forward – revised',
                      'What’s next', 'Next steps [draft]', 'Carry-forward to next session (or to manual session)'):
            self.assertIsNotNone(next_step_heading(title), title)

    def test_longer_titles_are_not_shortened(self):
        self.assertEqual(next_step_heading('Next session should'), 'Next session should')
        for title in ('Next session should continue', 'Next-generation lattices',
                      'Nextcloud sync', 'What remains unclear about the proof',
                      'Evidence and the next join', 'Reproducible handoff',
                      'Literature and next decision', 'Open questions', 'Previous predictions'):
            self.assertIsNone(next_step_heading(title), title)


class Sections(unittest.TestCase):
    def test_last_section_wins_and_retrospective_is_dropped(self):
        text = ('# Session 9\n\n## Goal\nx\n\n## What should happen next\nfirst\n\n'
                '### Previous predictions\nold guess\n\n### Next decisions\nkeep me\n\n'
                '## Session audit\nok\n\n## Carry-forward — Claude followup\nsecond\n')
        title, body = extract_next_steps(text)
        self.assertEqual(title, 'Carry-forward — Claude followup')
        self.assertEqual(body, 'second')
        first = journal_utils.next_step_sections(text)[0]
        self.assertIn('keep me', first[1])
        self.assertNotIn('old guess', first[1])

    def test_headings_inside_code_fences_are_ignored(self):
        text = '## Goal\n```\n## What should happen next\nnot a heading\n```\n'
        self.assertIsNone(extract_next_steps(text))

    def test_empty_section_does_not_count(self):
        text = '## What remains\n\n## What should happen next\n\n## Audit\n'
        self.assertIsNone(extract_next_steps(text))


class Render(unittest.TestCase):
    def render(self, journals, decisions=()):
        root = repo(journals)
        with FakeContinuity(list(decisions)):
            return next_priority.render(root)

    def test_newest_journal_by_number_not_name(self):
        out = self.render({'session-999.md': '## What should happen next\nold\n',
                           'session-1000.md': '## What remains\nnew\n',
                           'session-1000-topic.md': '## What remains\nsuffixed\n'})
        self.assertIn('From `JOURNAL/session-1000.md` § What remains:', out)
        self.assertIn('new', out)
        self.assertNotIn('old', out)
        self.assertNotIn('suffixed', out)

    def test_absence_is_stated_and_older_journal_is_not_used(self):
        out = self.render({'session-951.md': '## What remains\nsettled by 952\n',
                           'session-953.md': '# Session 953\n\n## Reproducible handoff\n- source\n'})
        self.assertIn('`JOURNAL/session-953.md`, the newest journal, has no next-step section', out)
        self.assertNotIn('settled by 952', out)
        self.assertIn('No open decision is recorded for session 953', out)

    def test_decisions_for_the_newest_session_only(self):
        decisions = [
            {'decision_id': 'd-953', 'session_id': '953', 'status': 'open', 'author': 'Codex',
             'text': 'Will the checkpoint publish?'},
            {'decision_id': 'd-952', 'session_id': '952', 'status': 'open', 'author': 'Codex',
             'text': 'Older question.'},
            {'decision_id': 'd-done', 'session_id': '953', 'status': 'open',
             'effective_status': 'answered', 'author': 'Codex', 'text': 'Answered question.'},
            {'decision_id': 'd-conflict', 'session_id': '953', 'status': 'open', 'conflict': True,
             'author': 'Claude', 'text': 'Disputed question.'},
        ]
        out = self.render({'session-953.md': '## What should happen next\n- publish\n'}, decisions)
        self.assertIn('Open decisions recorded for session 953', out)
        self.assertIn('`d-953` (open, Codex): Will the checkpoint publish?', out)
        self.assertIn('`d-conflict` (conflict, recheck the evidence, Claude)', out)
        self.assertNotIn('d-952', out)
        self.assertNotIn('d-done', out)

    def test_long_text_is_cut_at_whole_lines(self):
        body = '\n'.join(f'- item {i} ' + 'x' * 90 for i in range(12))
        out = self.render({'session-5.md': f'## What should happen next\n{body}\n'})
        self.assertIn('- item 0 ', out)
        self.assertIn('…(truncated — see the journal)', out)
        self.assertNotIn('- item 11 ', out)
        for line in out.splitlines():
            self.assertFalse(line.startswith('- item') and not line.endswith('x'), line)

    def test_continuity_failure_is_reported_not_raised(self):
        root = repo({'session-7.md': '## What should happen next\ngo\n'})
        saved = sys.modules.get('_session_continuity')
        fake = types.ModuleType('_session_continuity')

        def boom(root):
            raise ValueError('broken record')
        fake.build_report = boom
        sys.modules['_session_continuity'] = fake
        try:
            out = next_priority.render(root)
        finally:
            if saved is None:
                sys.modules.pop('_session_continuity', None)
            else:
                sys.modules['_session_continuity'] = saved
        self.assertIn('Continuity records unavailable (ValueError: broken record)', out)
        self.assertIn('go', out)

    def test_no_journals(self):
        root = Path(tempfile.mkdtemp(prefix='next-priority-empty-'))
        self.assertEqual(next_priority.render(root), '(no journals yet)')


class SharedConsumers(unittest.TestCase):
    def test_carryforward_list_stays_inside_the_shared_vocabulary(self):
        # extract-carryforward.py reads pre-916 prose with its own list; a
        # title it knows that the shared tuple does not would be drift.
        for header in carry.SECTION_HEADERS:
            self.assertIsNotNone(next_step_heading(header.removeprefix('## ')), header)

    def test_history_synthesis_uses_the_shared_vocabulary(self):
        text = '## Next-generation notes\nnoise\n\n## The next question\nreal\n'
        self.assertEqual(history.extract_section_multi(text, 'What should happen next'), 'real')


class Generator(unittest.TestCase):
    """update-claude-context.sh writes the block under ### Next Priority."""

    def test_claude_md_section_carries_the_journal_text(self):
        import subprocess
        root = repo({'session-12.md': '# Session 12\n\n## What remains\n- prove the bound\n'})
        (root / 'scripts').symlink_to(ROOT / 'scripts', target_is_directory=True)
        marker = '<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->'
        (root / 'CLAUDE.md').write_text(f'# Fixture\n\n{marker}\nstale\n', encoding='utf-8')
        env = {'PATH': '/usr/bin:/bin', 'BUILD_STATUS': 'clean', 'HOME': str(root)}
        run = subprocess.run(['bash', 'scripts/update-claude-context.sh'], cwd=root, env=env,
                             capture_output=True, text=True, timeout=120)
        self.assertEqual(run.returncode, 0, run.stderr)
        text = (root / 'CLAUDE.md').read_text(encoding='utf-8')
        section = text.split('### Next Priority\n', 1)[1]
        self.assertTrue(section.startswith('From `JOURNAL/session-12.md` § What remains:'), section)
        self.assertIn('- prove the bound', section)
        self.assertNotIn('(check latest journal)', text)
        self.assertNotIn('stale', text)


class RealCorpus(unittest.TestCase):
    """The Codex loop journals that motivated the fix, read from the tree."""

    def test_codex_loop_journals_yield_their_next_steps(self):
        expected = {940: 'Carry-forward', 949: 'The next question',
                    950: 'What this leaves open', 951: 'What remains'}
        for session, heading in expected.items():
            path = ROOT / 'JOURNAL' / f'session-{session}.md'
            if not path.exists():
                self.skipTest(f'{path} not in this checkout')
            found = extract_next_steps(path.read_text(encoding='utf-8'))
            self.assertIsNotNone(found, session)
            self.assertEqual(found[0], heading)
            self.assertTrue(found[1].strip())


if __name__ == '__main__':
    unittest.main(verbosity=2)
