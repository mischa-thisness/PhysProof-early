#!/usr/bin/env python3
"""Behavioral checks for session continuity; never run the real lifecycle."""
import contextlib
import importlib.util
import io
import os
import subprocess
import sys
import tempfile
import shutil
import unittest
from unittest import mock
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))


def load(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / 'scripts' / (name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


carry = load('extract-carryforward')
quality = load('journal-quality')
helpers = load('session_helpers')
generator = load('generate-auto-journal')
continuity = load('_session_continuity')
composer = load('compose-briefing')
retro = load('retrospective')


class CarryForwardTests(unittest.TestCase):
    def test_real_914_excludes_completed_predictions(self):
        items = carry.extract_block((ROOT / 'JOURNAL/session-914m.md').read_text())
        self.assertTrue(any('Inspect downstream' in x for x in items))
        self.assertFalse(any('now compiles' in x or 'Their local fixes pass' in x for x in items))

    def test_real_915_includes_prose(self):
        items = carry.extract_block((ROOT / 'JOURNAL/session-915m.md').read_text())
        self.assertTrue(any('source fingerprint' in x for x in items))
        self.assertTrue(any('compiled full name' in x for x in items))
        self.assertFalse(any('That is what happened' in x for x in items))

    def test_heading_boundaries_and_fences(self):
        text = '''## What should happen next
Try the scalar identity.
### Previous predictions
- Already finished.
#### Evidence
Not next work.
### Predictions for next session
- Check the domain.
```text
## Next steps
Ignore code examples.
```
## Open questions
- Not a directive.
'''
        self.assertEqual(carry.extract_block(text), ['Try the scalar identity.', 'Check the domain.'])

    def test_short_real_decision_survives(self):
        self.assertEqual(carry.extract_block('## Next steps\nProve X.\n'), ['Prove X.'])

    def test_decision_outcomes_keep_conflicts_open(self):
        report = {'decisions': [
            {'decision_id': 'done', 'text': 'Finished', 'effective_status': 'resolved'},
            {'decision_id': 'pending', 'text': 'Try the domain', 'effective_status': 'open'},
            {'decision_id': 'disputed', 'text': 'Check again', 'effective_status': 'conflict', 'conflict': True},
        ], 'warnings': []}
        items = carry.pending_decisions(report)
        self.assertEqual([x['decision_id'] for x in items], ['pending', 'disputed'])

    def test_missing_evidence_and_revised_decisions_stay_visible_truthfully(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / 'docs').mkdir()
            evidence = root / 'docs/check.md'
            evidence.write_text('Observed evidence')
            continuity.add_record(root, dict(kind='decision', author='Codex', session_id='916',
                decision_id='missing-proof', text='Recheck missing source', status='open',
                evidence=[{'label':'check','path':'docs/check.md'}]))
            continuity.add_record(root, dict(kind='decision', author='Claude Fable', session_id='916',
                decision_id='revised-route', text='Try another route', status='open', evidence=[]))
            continuity.add_record(root, dict(kind='followup', author='Codex', session_id='917',
                subject={'kind':'decision','id':'revised-route'}, status='revised', summary='Premise changed', evidence=[]))
            evidence.unlink()
            context = carry.continuity_context(root)
            self.assertIn('[missing-proof] unverified:', context)
            self.assertIn('[revised-route] revised:', context)

    def test_only_positive_dispositions_leave_pending_queue(self):
        states = ['open', 'revised', 'unverified', 'unknown', 'answered', 'resolved', 'verified']
        items = carry.pending_decisions({'decisions': [{'effective_status': s} for s in states]})
        self.assertEqual([x['effective_status'] for x in items], states[:4])


class JournalDiagnosticsTests(unittest.TestCase):
    def journal(self, text):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        path = Path(tmp.name) / 'session-916.md'
        path.write_text(text)
        return path

    def test_one_target_does_not_need_four_calibrations_or_five_bullets(self):
        text = (ROOT / 'JOURNAL/session-913m.md').read_text()
        path = self.journal(text)
        before = quality.diagnose(quality.score_journal(path))
        path.write_text(text.replace('## Difficulty calibration', '## Difficulty calibration\n\n- Extra: rated HARD, actually EASY.\n- Extra two: rated EASY, actually HARD.\n- Extra three: rated HARD, actually MEDIUM.'))
        after = quality.diagnose(quality.score_journal(path))
        self.assertEqual(before, after)
        self.assertFalse(any('need 5' in x or 'expand thin' in x or 'genuine entries' in x for x in before))

    def test_real_placeholder_fails_content_gate(self):
        path = self.journal((ROOT / 'JOURNAL/session-913m.md').read_text() + '\n(Edit with actual evidence)\n')
        result = subprocess.run([sys.executable, str(ROOT / 'scripts/journal-quality.py'), '--content-gate', str(path)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn('placeholder', result.stdout.lower())

    def test_invalid_gloss_fails_content_gate(self):
        path = self.journal((ROOT / 'JOURNAL/session-913m.md').read_text().replace('Analogy confidence: 87/100', 'Analogy confidence: 101/100'))
        result = subprocess.run([sys.executable, str(ROOT / 'scripts/journal-quality.py'), '--content-gate', str(path)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 1)
        self.assertIn('gloss', result.stdout.lower())

    def test_honest_not_applicable_is_not_placeholder(self):
        path = self.journal((ROOT / 'JOURNAL/session-913m.md').read_text() + '\nNo new patterns this session; the existing argument sufficed.\n')
        self.assertFalse(any('placeholder' in x.lower() for x in quality.diagnose(quality.score_journal(path))))

    def test_validator_does_not_require_proved_and_advanced(self):
        text = (ROOT / 'JOURNAL/session-913m.md').read_text()
        text = text.replace("## What we advanced but didn't complete", '## Remaining construction')
        path = self.journal(text)
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            helpers.validate_journal(path)
        self.assertNotIn('MISSING: What we advanced', out.getvalue())


class WorkflowLifecycleTests(unittest.TestCase):
    def test_failed_closeout_uses_assigned_session_not_latest_touched_journal(self):
        source = (ROOT / 'scripts/end-session.sh').read_text()
        body = source.split('cleanup_on_exit() {', 1)[1].split('\n}\ntrap cleanup_on_exit', 1)[0]
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / 'scripts').mkdir()
            (root / 'JOURNAL').mkdir()
            (root / 'JOURNAL/session-999.md').write_text('Other author\n')
            (root / 'scripts/emit.sh').write_text('printf "%s\\n" "$*" >> events.log\n')
            harness = 'CURRENT_SID=916\nMSG=test\ncleanup_on_exit() {' + body + '\n}\nfalse\ncleanup_on_exit\n'
            subprocess.run(['bash', '-c', harness], cwd=root, capture_output=True, text=True, check=True)
            event = (root / 'events.log').read_text()
            self.assertIn('pipeline_step session_916_closeout', event)
            self.assertNotIn('session_end', event)

    def test_real_closeout_shell_gate_blocks_completion_on_editorial_failure(self):
        source = (ROOT / 'scripts/end-session.sh').read_text()
        block = source.split('# BEGIN continuity-closeout gate', 1)[1].split('# END continuity-closeout gate', 1)[0]
        for code in (0, 1):
            with self.subTest(check_exit=code), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                (root / 'scripts').mkdir()
                (root / 'scripts/session_helpers.py').write_text('import os,sys\nsys.exit(int(os.environ["CHECK_EXIT"]))\n')
                (root / 'scripts/emit.sh').write_text('printf "%s\\n" "$*" >> events.log\n')
                harness = 'set -eu\nCURRENT_SID=916\n' + block + '\nprintf completed > completion-marker\n'
                result = subprocess.run(['bash', '-c', harness], cwd=root,
                    env={**os.environ, 'CHECK_EXIT': str(code)}, capture_output=True, text=True)
                self.assertEqual(result.returncode, code, result.stdout + result.stderr)
                self.assertEqual((root / 'completion-marker').exists(), code == 0)
                if code:
                    event = (root / 'events.log').read_text()
                    self.assertTrue(event.startswith('pipeline_step '))
                    self.assertNotIn('stuck journal_quality', event)

    def test_real_records_drive_briefing_dispositions_and_closeout(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / 'scripts').mkdir()
            (root / 'JOURNAL').mkdir()
            for name in ('session-record.py', '_session_continuity.py', 'extract-carryforward.py'):
                shutil.copyfile(ROOT / 'scripts' / name, root / 'scripts' / name)
            journal = root / 'JOURNAL/session-916.md'
            journal.write_text((ROOT / 'JOURNAL/session-913m.md').read_text())
            decision = dict(kind='decision', author='Claude Fable', session_id='916',
                            decision_id='domain', text='Check the whole domain', status='open', evidence=[])
            continuity.add_record(root, decision)
            with mock.patch.object(composer, 'PROJECT_DIR', root), mock.patch.dict(composer._HELPER_CACHE, {}, clear=True):
                self.assertIn('Check the whole domain', composer.s_carryforward())
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(helpers.continuity_check(916, 'close', root), 1)
            evidence = [{'label': 'journal', 'path': 'JOURNAL/session-916.md'}]
            continuity.add_record(root, dict(kind='session', author='Codex', session_id='916',
                title='Checked domain', outcome='The local check passed.', changes=['A local check.'],
                uncertainty='No publication receipt.', next_decision='Inspect consumers.', evidence=evidence))
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(helpers.continuity_check(916, 'close', root), 0)
            continuity.add_record(root, dict(kind='followup', author='Codex', session_id='917',
                subject={'kind':'decision', 'id':'domain'}, status='answered', summary='Domain checked.', evidence=evidence))
            self.assertNotIn('Check the whole domain', carry.continuity_context(root))
            continuity.add_record(root, dict(kind='followup', author='Claude Fable', session_id='917',
                subject={'kind':'decision', 'id':'domain'}, status='open', summary='A premise needs review.', evidence=[]))
            self.assertIn('CONFLICT', carry.continuity_context(root))
            journal.unlink()
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(helpers.continuity_check(916, 'close', root), 1)

    def test_new_retro_records_are_not_zero_quality_samples(self):
        report = retro.compute_trends({'sessions': [
            {'session': 915, 'journal_score': 95},
            {'session': 916, 'journal_diagnostics': []},
            {'session': 917, 'journal_diagnostics': []},
        ]})
        self.assertEqual(report['journal_quality_avg'], 95)
        self.assertEqual(report['journal_quality_sample_count'], 1)

    def test_missing_journal_is_visible_in_new_retrospective(self):
        with tempfile.TemporaryDirectory() as tmp, mock.patch.object(retro, 'PROJECT_ROOT', Path(tmp)), \
                mock.patch.object(retro, 'load_retro_db', return_value={'sessions': []}), \
                mock.patch.object(retro, 'extract_briefing_targets', return_value=[]), \
                mock.patch.object(retro, 'extract_proved_this_session', return_value=[]), \
                mock.patch.object(retro, 'load_json', return_value={}), \
                mock.patch.object(retro, 'save_retro_db'):
            entry, _ = retro.record_session(916)
            self.assertNotIn('journal_score', entry)
            self.assertTrue(any('missing' in issue for issue in entry['journal_diagnostics']))

    def test_future_auto_draft_is_not_an_authored_verdict(self):
        draft = generator.render_unreviewed_draft(916, '2026-10-04', {'proved': [{'context': 'target', 'payload': 'a claimed proof'}]})
        self.assertIn('Unreviewed automatic draft', draft)
        self.assertIn('reported', draft)
        self.assertNotIn('**Outcome:**', draft)
        self.assertNotIn('actually easier', draft)
        self.assertIn('session-record.py', draft)

    def test_existing_journal_is_immutable_to_generator(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp) / 'JOURNAL'
            folder.mkdir()
            path = folder / 'session-916.md'
            path.write_text('Authored original')
            import os
            old = os.getcwd()
            try:
                os.chdir(tmp)
                with contextlib.redirect_stdout(io.StringIO()):
                    generator.generate_journal(916)
                self.assertEqual(path.read_text(), 'Authored original')
            finally:
                os.chdir(old)

    def test_open_checks_previous_session_without_claiming_success(self):
        calls = []
        def run(command, **kwargs):
            calls.append(command)
            return subprocess.CompletedProcess(command, 1, 'missing authored capsule', '')
        with mock.patch.object(helpers.subprocess, 'run', side_effect=run):
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                result = helpers.continuity_check(917, 'open', ROOT)
        self.assertEqual(result, 0)
        self.assertIn('916', calls[0])
        self.assertIn('missing authored capsule', out.getvalue())
        self.assertNotIn('verified', out.getvalue().lower())

    def test_close_missing_capsule_stops_completion(self):
        with mock.patch.object(helpers, 'validate_journal', return_value=True), mock.patch.object(
                helpers.subprocess, 'run', return_value=subprocess.CompletedProcess([], 1, 'missing authored capsule', '')):
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(helpers.continuity_check(916, 'close', ROOT), 1)

    def test_close_invalid_content_stops_before_receipt_check(self):
        with mock.patch.object(helpers, 'validate_journal', return_value=False), mock.patch.object(helpers.subprocess, 'run') as run:
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(helpers.continuity_check(916, 'close', ROOT), 1)
            run.assert_not_called()

    def test_close_pass_does_not_claim_deployment_or_generate_records(self):
        with mock.patch.object(helpers, 'validate_journal', return_value=True), mock.patch.object(
                helpers.subprocess, 'run', return_value=subprocess.CompletedProcess([], 0, 'capsule valid', '')) as run:
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                self.assertEqual(helpers.continuity_check(916, 'close', ROOT), 0)
            self.assertEqual(run.call_count, 1)
            self.assertIn('check', run.call_args.args[0])
            self.assertNotIn('deployment verified', out.getvalue().lower())


if __name__ == '__main__':
    unittest.main()
