#!/usr/bin/env python3
"""Regression tests for CLAUDE.md's Next Priority block (scripts/next_priority.py).

On 2026-10-12 the generated section read "(check latest journal)" because the
generator knew three journal headings and Codex's loop journals used others.
These tests pin the shared vocabulary (journal_utils.NEXT_STEP_HEADINGS), the
choice of section, the honest absence line and the decision listing.
"""
from __future__ import annotations

import importlib.util
import shutil
import subprocess
import sys
import tempfile
import types
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))

import journal_utils  # noqa: E402
from journal_utils import (NEXT_STEP_HEADINGS, extract_next_steps,  # noqa: E402
                           journal_sort_key, next_step_heading)


def load(name: str):
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), ROOT / 'scripts' / f'{name}.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


next_priority = load('next_priority')
carry = load('extract-carryforward')
history = load('synthesize-history')


class Continuity:
    """Swap _session_continuity.build_report for the duration of a test."""

    def __init__(self, build_report):
        self.build_report = build_report

    def __enter__(self):
        self.saved = sys.modules.get('_session_continuity')
        fake = types.ModuleType('_session_continuity')
        fake.build_report = self.build_report
        sys.modules['_session_continuity'] = fake
        return self

    def __exit__(self, *exc):
        if self.saved is None:
            sys.modules.pop('_session_continuity', None)
        else:
            sys.modules['_session_continuity'] = self.saved


def report(decisions=(), warnings=()):
    return lambda root: {'decisions': list(decisions), 'warnings': list(warnings)}


class TempRepo(unittest.TestCase):
    def repo(self, journals: dict[str, str], parent: str = '') -> Path:
        base = Path(tempfile.mkdtemp(prefix='next-priority-'))
        self.addCleanup(shutil.rmtree, base, True)
        root = base / parent if parent else base
        (root / 'JOURNAL').mkdir(parents=True)
        for name, text in journals.items():
            (root / 'JOURNAL' / name).write_text(text, encoding='utf-8')
        return root

    def render(self, journals, decisions=(), warnings=(), parent=''):
        root = self.repo(journals, parent)
        with Continuity(report(decisions, warnings)):
            return next_priority.render(root)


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
                      'Carry-forward - revised', 'What’s next', 'Next steps [draft]',
                      'Carry-forward to next session (or to manual session)'):
            self.assertIsNotNone(next_step_heading(title), title)

    def test_longer_titles_are_not_shortened(self):
        self.assertEqual(next_step_heading('Next session should'), 'Next session should')
        for title in ('Next session should continue', 'Next-generation lattices',
                      'Nextcloud sync', 'What remains unclear about the proof',
                      'Evidence and the next join', 'Reproducible handoff',
                      'Literature and next decision', 'Open questions', 'Previous predictions'):
            self.assertIsNone(next_step_heading(title), title)

    def test_sort_key_reads_the_file_name_only(self):
        self.assertEqual(journal_sort_key('/x/session-7/repo/JOURNAL/session-953.md'), (953, 1))
        self.assertEqual(journal_sort_key('JOURNAL/session-905m.md'), (905, 0))
        self.assertEqual(journal_sort_key('session-1000.md'), (1000, 1))


class Sections(unittest.TestCase):
    def test_last_section_wins_and_retrospective_is_dropped(self):
        text = ('# Session 9\n\n## Goal\nx\n\n## What should happen next\nfirst\n\n'
                '### Previous predictions\nold guess\n\n#### Detail\nold detail\n\n'
                '### Next decisions\nkeep me\n\n'
                '## Session audit\nok\n\n## Carry-forward — Claude followup\nsecond\n')
        title, body = extract_next_steps(text)
        self.assertEqual(title, 'Carry-forward — Claude followup')
        self.assertEqual(body, 'second')
        first = journal_utils.next_step_sections(text)[0][1]
        self.assertIn('keep me', first)
        self.assertNotIn('old guess', first)
        self.assertNotIn('old detail', first)

    def test_level_one_heading_ends_a_section(self):
        text = '## What should happen next\nkeep\n\n# Part 2\nnot this\n'
        self.assertEqual(extract_next_steps(text)[1], 'keep')

    def test_headings_inside_code_fences_do_not_open_sections(self):
        text = '## Goal\n```\n## What should happen next\nnot a heading\n```\n'
        self.assertIsNone(extract_next_steps(text))
        text = '## Goal\n~~~\n```\n~~~\n## What remains\nreal\n'
        self.assertEqual(extract_next_steps(text)[1], 'real')
        text = '## Goal\n````\n```\n## What remains\n```\n````\n'
        self.assertIsNone(extract_next_steps(text))

    def test_inline_backticks_do_not_open_a_fence(self):
        text = '## Goal\n```inline``` code\n\n## What remains\nreal\n'
        self.assertEqual(extract_next_steps(text)[1], 'real')

    def test_fenced_lines_stay_in_the_body(self):
        text = '## What remains\nrun:\n```sh\n# not a heading\nmake test\n```\nthen check\n'
        body = extract_next_steps(text)[1]
        self.assertIn('# not a heading\nmake test\n```', body)
        self.assertIn('then check', body)

    def test_fenced_level_two_line_ends_the_body_and_closes_the_fence(self):
        text = '## What remains\nbefore\n```md\n## quoted\ninside\n```\nafter\n'
        body = extract_next_steps(text)[1]
        self.assertEqual(body, 'before\n```md\n```')
        self.assertNotIn('## quoted', body)

    def test_indented_hash_line_is_not_a_heading(self):
        text = '## What remains\n    # indented comment\nstill here\n'
        self.assertIn('still here', extract_next_steps(text)[1])

    def test_html_comments_neither_open_sections_nor_leak(self):
        text = ('## What should happen next\nreal\n<!--\nretired note\n-->\nmore\n\n'
                '<!--\n## Carry-forward\nretired\n-->\n')
        title, body = extract_next_steps(text)
        self.assertEqual(title, 'What should happen next')
        self.assertNotIn('retired', body)
        self.assertIn('more', body)

    def test_single_line_comment_is_dropped(self):
        text = '## What remains\nkeep\n<!-- retired one-liner -->\nalso keep <!-- inline --> text\n'
        body = extract_next_steps(text)[1]
        self.assertNotIn('retired one-liner', body)
        self.assertIn('also keep <!-- inline --> text', body)

    def test_closer_keeps_a_list_item_fence_indented(self):
        text = '## What remains\n- run:\n  ```sh\n  echo one\n## quoted\n  ```\n'
        body = extract_next_steps(text)[1]
        self.assertTrue(body.endswith('\n  ```'), body)
        self.assertEqual(journal_utils.close_open_fence('- x\n  ~~~~\n  y'), '- x\n  ~~~~\n  y\n  ~~~~')

    def test_crlf_and_trailing_hashes(self):
        text = '## What remains ##\r\nreal\r\n## Audit\r\nno\r\n'
        title, body = extract_next_steps(text)
        self.assertEqual((title, body), ('What remains', 'real'))

    def test_empty_section_does_not_count(self):
        text = '## What remains\n\n## What should happen next\n\n## Audit\n'
        self.assertIsNone(extract_next_steps(text))


class Render(TempRepo):
    def test_newest_journal_by_number_not_name(self):
        out = self.render({'session-999.md': '## What should happen next\nold\n',
                           'session-1000.md': '## What remains\nnew\n',
                           'session-1000-topic.md': '## What remains\nsuffixed\n'})
        self.assertIn('From `JOURNAL/session-1000.md` § What remains (journal prose', out)
        self.assertIn('new', out)
        self.assertNotIn('old', out)
        self.assertNotIn('suffixed', out)

    def test_repository_path_containing_session_number(self):
        # Files created out of order; the root's own name must not key them.
        journals = {f'session-{n}.md': f'## What remains\n- from {n}\n' for n in (952, 951, 953)}
        out = self.render(journals, parent='session-7/repo')
        self.assertIn('From `JOURNAL/session-953.md`', out)
        self.assertIn('- from 953', out)

    def test_absence_is_stated_and_older_journal_is_not_used(self):
        out = self.render({'session-951.md': '## What remains\nsettled by 952\n',
                           'session-953.md': '# Session 953\n\n## Reproducible handoff\n- source\n'})
        self.assertIn('`JOURNAL/session-953.md`, the newest journal, has no next-step section', out)
        self.assertNotIn('settled by 952', out)
        self.assertIn('No open decision is recorded for session 953', out)

    def test_decisions_for_the_newest_session_and_a_count_of_the_rest(self):
        decisions = [
            {'decision_id': 'd-953', 'session_id': '953', 'status': 'open', 'author': 'Codex',
             'text': 'Will the checkpoint publish?'},
            {'decision_id': 'd-952', 'session_id': '952', 'status': 'open', 'effective_status': 'revised',
             'author': 'Codex', 'text': 'Older question.'},
            {'decision_id': 'd-917', 'session_id': '917', 'status': 'open', 'conflict': True,
             'author': 'Claude', 'text': 'Disputed elsewhere.'},
            {'decision_id': 'd-done', 'session_id': '953', 'status': 'open',
             'effective_status': 'answered', 'author': 'Codex', 'text': 'Answered question.'},
            {'decision_id': 'd-rev', 'session_id': '953', 'status': 'open',
             'effective_status': 'revised', 'author': 'Codex', 'text': 'Revised question.'},
            {'decision_id': 'd-conflict', 'session_id': '953', 'status': 'open', 'conflict': True,
             'author': 'Claude', 'text': 'Disputed question.'},
        ]
        out = self.render({'session-953.md': '## What should happen next\n- publish\n'}, decisions)
        self.assertIn('Open decisions recorded for session 953', out)
        self.assertIn('`d-953` (open, Codex): Will the checkpoint publish?', out)
        self.assertIn('`d-rev` (revised, Codex)', out)
        self.assertIn('`d-conflict` (conflict, recheck the evidence, Claude)', out)
        self.assertNotIn('d-done', out)
        self.assertNotIn('Older question', out)
        self.assertIn('2 decisions from other sessions are still pending, 1 of them in conflict', out)

    def test_decision_list_is_capped(self):
        decisions = [{'decision_id': f'd{i}', 'session_id': '9', 'status': 'open', 'author': 'A',
                      'text': f'question {i}'} for i in range(8)]
        out = self.render({'session-9.md': '## What remains\ngo\n'}, decisions)
        self.assertIn('`d4`', out)
        self.assertNotIn('`d5`', out)
        self.assertIn('…and 3 more for session 9.', out)

    def test_suffixed_newest_journal_matches_numeric_records(self):
        decisions = [{'decision_id': 'd-954', 'session_id': '954', 'status': 'open', 'author': 'Codex',
                      'text': 'Recorded under the bare number.'},
                     {'decision_id': 'd-954m', 'session_id': '954m', 'status': 'open', 'author': 'Claude',
                      'text': 'Recorded on the merged line.'}]
        out = self.render({'session-953.md': '## What remains\nold\n',
                           'session-954-wilson.md': '## What remains\nnew\n'}, decisions)
        self.assertIn('Open decisions recorded for session 954', out)
        self.assertIn('`d-954` (open, Codex)', out)
        self.assertIn('`d-954m` (open, Claude, session 954m)', out)
        self.assertIn('auxiliary journal; no plain `session-954.md` exists yet', out)

    def test_unread_records_qualify_the_absence(self):
        out = self.render({'session-5.md': '## What remains\ngo\n'},
                          warnings=[{'code': 'invalid_record', 'message': 'x.json: bad'},
                                    {'code': 'session_conflict', 'message': 'ok'}])
        self.assertIn('No readable open decision is recorded for session 5', out)
        self.assertIn('Continuity warning: 1 record problem(s) (invalid_record)', out)

    def test_long_text_is_cut_at_whole_lines(self):
        body = '\n'.join(f'- item {i} ' + 'x' * 90 for i in range(12))
        out = self.render({'session-5.md': f'## What should happen next\n{body}\n'})
        self.assertIn('- item 0 ', out)
        self.assertIn('…(truncated — see the journal)', out)
        self.assertNotIn('- item 11 ', out)
        for line in out.splitlines():
            self.assertFalse(line.startswith('- item') and not line.endswith('x'), line)

    def test_single_long_line_is_kept_whole(self):
        line = 'word ' * 200
        out = self.render({'session-5.md': f'## What remains\n{line}\n'})
        self.assertIn(line.strip(), out)

    def test_clip_inside_a_list_item_fence_closes_at_its_indent(self):
        body = '- run:\n  ```sh\n' + '\n'.join('  echo ' + 'z' * 90 for _ in range(10)) + '\n  ```\n'
        out = self.render({'session-5.md': f'## What remains\n{body}'})
        head = out.split('- …(truncated', 1)[0].rstrip('\n')
        self.assertTrue(head.endswith('\n  ```'), head[-200:])

    def test_cut_inside_a_fence_is_closed_before_the_decisions(self):
        body = 'intro\n```\n' + '\n'.join('code line ' + 'y' * 80 for _ in range(10)) + '\n```\n'
        decisions = [{'decision_id': 'd', 'session_id': '5', 'status': 'open', 'author': 'A', 'text': 'q'}]
        out = self.render({'session-5.md': f'## What remains\n{body}'}, decisions)
        head = out.split('…(truncated', 1)[0]
        self.assertEqual(head.count('```') % 2, 0, head)

    def test_continuity_failure_is_reported_not_raised(self):
        def boom(root):
            raise ValueError('broken record')
        root = self.repo({'session-7.md': '## What should happen next\ngo\n'})
        with Continuity(boom):
            out = next_priority.render(root)
        self.assertIn('Continuity records unavailable (ValueError: broken record)', out)
        self.assertIn('go', out)

    def test_no_journals(self):
        root = Path(tempfile.mkdtemp(prefix='next-priority-empty-'))
        self.addCleanup(shutil.rmtree, root, True)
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


class Generator(TempRepo):
    """update-claude-context.sh writes the block under ### Next Priority."""

    def test_claude_md_section_carries_the_journal_text(self):
        root = self.repo({'session-12.md': '# Session 12\n\n## What remains\n- prove the bound\n'})
        (root / 'scripts').symlink_to(ROOT / 'scripts', target_is_directory=True)
        marker = '<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->'
        (root / 'CLAUDE.md').write_text(f'# Fixture\n\n{marker}\nstale\n', encoding='utf-8')
        env = {'PATH': '/usr/bin:/bin', 'BUILD_STATUS': 'clean', 'HOME': str(root)}
        run = subprocess.run(['bash', 'scripts/update-claude-context.sh'], cwd=root, env=env,
                             capture_output=True, text=True, timeout=120)
        self.assertEqual(run.returncode, 0, run.stderr)
        text = (root / 'CLAUDE.md').read_text(encoding='utf-8')
        section = text.split('### Next Priority\n', 1)[1]
        self.assertTrue(section.startswith('From `JOURNAL/session-12.md` § What remains'), section)
        self.assertIn('- prove the bound', section)
        self.assertNotIn('(check latest journal)', text)
        self.assertNotIn('stale', text)


class RealCorpus(unittest.TestCase):
    """The Codex loop journals that motivated the fix, read from the tree."""

    def test_codex_loop_journals_yield_their_next_steps(self):
        expected = {940: 'Carry-forward', 949: 'The next question',
                    950: 'What this leaves open', 951: 'What remains',
                    1027: 'Next Priorities', 1029: 'Next session priorities'}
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
