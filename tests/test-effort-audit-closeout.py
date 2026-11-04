#!/usr/bin/env python3
"""Exercise the real effort gate in temporary fixtures, never repository closeout.

The audit verdict and emitter are stubbed; human report rendering is extracted
from the unchanged audit module. This separates the shell's interpretation of
one result from the classifier tests in test-session-governance.py.
"""
import ast
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(os.environ.get('PHYSPROOF_TEST_EFFORT_SOURCE',
                             ROOT / 'scripts/end-session.sh')).read_text()
START = SOURCE.index('# ── Effort Protocol gate')
END = SOURCE.index('# ── Autonomous governance closing', START)
GATE = SOURCE[START:END]
AUDIT_SOURCE = (ROOT / 'scripts/effort-session-audit.py').read_text()
RENDERERS = '\n\n'.join(ast.get_source_segment(AUDIT_SOURCE, node)
                        for node in ast.parse(AUDIT_SOURCE).body
                        if isinstance(node, ast.FunctionDef)
                        and node.name in ('print_report', 'print_summary'))


def report(*, unlogged=False, red=False, error=None):
    target = dict(target='ordinary_target', sorry_name='ordinary_target',
                  file='PhysProof/Test.lean', line=1, event_types=['attempt'],
                  event_count=1, logged=not unlogged)
    return dict(session=1055, error=None, boundary='matched',
                touched_targets=[target], logged_targets=[] if unlogged else [target],
                unlogged_targets=[target] if unlogged else [],
                touched_but_not_in_db=[],
                red_rot=dict(red_open=1, advanced_red_this_session=not red,
                             touched_proof=True, violation=red, error=error,
                             most_neglected='ordinary_target'))


class EffortCloseout(unittest.TestCase):
    def run_gate(self, data=None, *, code=1, skip=None, raw=None, stderr='',
                 session='1055', emit_code=0, render_error=False, render_exit=False):
        with tempfile.TemporaryDirectory(prefix='physproof-effort-gate-') as tmp:
            root = Path(tmp)
            (root / 'scripts').mkdir()
            payload = json.dumps(data if data is not None else report(red=True))
            (root / 'audit-output').write_text(payload if raw is None else raw)
            (root / 'scripts/effort-session-audit.py').write_text(
                'import json, os, sys\nfrom pathlib import Path\n' + RENDERERS + '\n' +
                'if os.environ.get("RENDER_ERROR") == "1":\n'
                '    def print_report(result):\n'
                '        print("partial renderer output")\n'
                '        raise ValueError("fixture render failure")\n'
                'if __name__ != "__main__" and os.environ.get("RENDER_EXIT") == "1":\n'
                '    sys.exit(17)\n'
                'if __name__ == "__main__":\n'
                '    with open("calls.jsonl", "a") as f:\n'
                '        f.write(json.dumps(sys.argv[1:]) + "\\n")\n'
                '    if "--summary" in sys.argv:\n'
                '        print("unchanged success summary")\n'
                '        sys.exit(0)\n'
                '    raw = Path("audit-output").read_text()\n'
                '    if "--json" in sys.argv:\n'
                '        print(raw)\n'
                '    else:\n'
                '        try:\n'
                '            print_report(json.loads(raw))\n'
                '        except Exception:\n'
                '            print(raw)\n'
                '    print(os.environ.get("AUDIT_STDERR", ""), end="", file=sys.stderr)\n'
                '    sys.exit(int(os.environ["AUDIT_CODE"]))\n')
            (root / 'scripts/emit.sh').write_text(
                'python3 scripts/emit-record.py "$@"\n')
            (root / 'scripts/emit-record.py').write_text(
                'import json, os, sys\n'
                'with open("events.jsonl", "a") as f:\n'
                '    f.write(json.dumps(sys.argv[1:]) + "\\n")\n'
                'sys.exit(int(os.environ["EMIT_CODE"]))\n')
            env = {k: v for k, v in os.environ.items()
                   if k not in ('EFFORT_AUDIT_SKIP', 'PHYSPROOF_SESSION_ID')}
            env.update(AUDIT_CODE=str(code), AUDIT_STDERR=stderr,
                       EMIT_CODE=str(emit_code), RENDER_ERROR=str(int(render_error)),
                       RENDER_EXIT=str(int(render_exit)),
                       ASSIGNED_SESSION=session, PYTHONDONTWRITEBYTECODE='1')
            if skip is not None:
                env['EFFORT_AUDIT_SKIP'] = skip
            result = subprocess.run(
                ['bash', '-c', 'set -euo pipefail\nCURRENT_SID="$ASSIGNED_SESSION"\n'
                 'MSG=fixture\n' + GATE + '\nprintf complete > completion-marker\n'],
                cwd=root, env=env, capture_output=True, text=True, timeout=15)
            rows = lambda name: ([json.loads(s) for s in (root / name).read_text().splitlines()]
                                 if (root / name).exists() else [])
            return (result, rows('events.jsonl'), rows('calls.jsonl'),
                    (root / 'completion-marker').exists(), (root / 'injected').exists())

    def assert_failure(self, data, cause, *, skip=None, code=1, **kwargs):
        result, events, calls, completed, injected = self.run_gate(
            data, skip=skip, code=code, **kwargs)
        self.assertEqual(result.returncode, 0 if skip == '1' else 1,
                         result.stdout + result.stderr)
        self.assertEqual(completed, skip == '1')
        self.assertFalse(injected)
        self.assertEqual(len(events), 1)
        self.assertEqual(events[0][:2], ['note', 'effort_audit_skip'] if skip == '1'
                         else ['pipeline_step', 'effort_audit_fail'])
        self.assertIn(cause, events[0][2])
        self.assertIn(cause, result.stdout)
        self.assertNotIn('\n', events[0][2])
        self.assertEqual(len(calls), 1, 'Failure cause must use the verdict-producing report')
        self.assertIn('--strict', calls[0])
        self.assertIn('--session', calls[0])
        self.assertEqual(calls[0][calls[0].index('--session') + 1], '1055')
        return result, events

    def test_red_failure_is_not_mislabeled_as_missing_attempts(self):
        for skip in (None, '1'):
            with self.subTest(skip=skip):
                result, events = self.assert_failure(report(red=True), 'RED progression failure', skip=skip)
                self.assertNotIn('touched-but-unlogged', events[0][2])
                self.assertNotIn('log the missing attempts', result.stdout)
                self.assertIn('ZERO of 1 attackable RED target(s)', result.stdout)

    def test_unlogged_failure_keeps_actual_human_details(self):
        for skip in (None, '1'):
            with self.subTest(skip=skip):
                result, _ = self.assert_failure(report(unlogged=True), 'unlogged targets', skip=skip)
                self.assertIn('ordinary_target', result.stdout)
                self.assertIn('PhysProof/Test.lean:1', result.stdout)
                self.assertIn('NO session-1055 attempt logged', result.stdout)

    def test_mixed_causes_all_survive_in_event(self):
        for skip in (None, '1'):
            with self.subTest(skip=skip):
                _, events = self.assert_failure(report(unlogged=True, red=True, error='registry missing'),
                                                'unlogged targets', skip=skip)
                self.assertIn('RED progression failure', events[0][2])
                self.assertIn('RED audit error', events[0][2])

    def test_red_classifier_error_is_not_clean_or_unlogged(self):
        for error in ('missing registry', 'malformed registry: expected object'):
            with self.subTest(error=error):
                result, events = self.assert_failure(report(error=error), 'RED audit error')
                self.assertIn('RED effort audit unavailable: ' + error, result.stdout)
                self.assertNotIn('unlogged targets', events[0][2])
                self.assertNotIn('Effort audit: clean', result.stdout)

    def test_invalid_json_and_stderr_are_report_errors(self):
        for raw in ('', '{', 'null', '[]', '"text"', 'Traceback: audit unavailable'):
            for skip in (None, '1'):
                with self.subTest(raw=raw, skip=skip):
                    result, _ = self.assert_failure(None, 'audit execution/report error', raw=raw,
                                                    code=2, skip=skip, stderr='stderr sentinel\n')
                    self.assertIn('stderr sentinel', result.stdout)

    def test_malformed_report_fields_do_not_invent_a_cause(self):
        malformed = [{}, dict(unlogged_targets='wrong', red_rot={}),
                     dict(unlogged_targets=[], red_rot=[]),
                     dict(unlogged_targets=[], red_rot=dict(violation='false')),
                     dict(unlogged_targets=[], red_rot=dict(violation=False, error=[]))]
        for data in malformed:
            with self.subTest(data=data):
                self.assert_failure(data, 'audit execution/report error')

    def test_unrecognized_nonzero_and_top_level_errors_stay_blocking(self):
        for data in (report(), dict(report(), error='activity log unavailable')):
            for code in (1, 2, 7):
                with self.subTest(data=data, code=code):
                    self.assert_failure(data, 'audit execution/report error', code=code)

    def test_render_failure_retains_raw_diagnostics_and_verdict(self):
        for skip in (None, '1'):
            with self.subTest(skip=skip):
                result, events = self.assert_failure(report(red=True), 'RED progression failure',
                                                    skip=skip, render_error=True)
                self.assertIn('audit report rendering error', result.stdout)
                self.assertIn('audit report rendering error', events[0][2])
                self.assertIn('"red_rot"', result.stdout)

    def test_only_original_exit_controls_success(self):
        # A diagnostic-only change must not add a second verdict from JSON.
        for data in (report(), report(red=True), dict(report(), error='legacy top-level error')):
            for skip in (None, '1'):
                with self.subTest(data=data, skip=skip):
                    result, events, calls, completed, _ = self.run_gate(data, code=0, skip=skip)
                    self.assertEqual(result.returncode, 0, result.stderr)
                    self.assertTrue(completed)
                    self.assertEqual(events, [])
                    self.assertEqual(len(calls), 2)  # Existing success-summary path.
                    self.assertIn('--summary', calls[1])
                    self.assertIn('unchanged success summary', result.stdout)

    def test_formatter_process_failure_cannot_change_gate(self):
        for skip in (None, '1'):
            with self.subTest(skip=skip):
                result, _ = self.assert_failure(report(red=True), 'audit execution/report error',
                                                skip=skip, render_exit=True)
                self.assertIn('"red_rot"', result.stdout)

    def test_empty_session_does_not_audit_or_emit(self):
        result, events, calls, completed, _ = self.run_gate(session='')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(completed)
        self.assertEqual((events, calls), ([], []))

    def test_override_requires_exact_existing_value(self):
        for skip in ('', '0', 'true', '01'):
            with self.subTest(skip=skip):
                self.assert_failure(report(red=True), 'RED progression failure', skip=skip)

    def test_emitter_failure_does_not_change_verdict(self):
        for skip in (None, '1'):
            with self.subTest(skip=skip):
                self.assert_failure(report(red=True), 'RED progression failure', skip=skip, emit_code=9)

    def test_raw_error_text_cannot_become_event_or_shell_code(self):
        text = '$(touch injected) `touch injected`\nforged event\r\x1b[31m'
        result, events = self.assert_failure(report(error=text), 'RED audit error')
        self.assertIn('$(touch injected)', result.stdout)
        self.assertNotIn(text, events[0][2])
        self.assertNotIn('forged event', events[0][2])

    def test_large_override_diagnostics_are_drained_under_pipefail(self):
        data = report(unlogged=True)
        data['unlogged_targets'] *= 3000
        result, events = self.assert_failure(data, 'unlogged targets', skip='1')
        self.assertLess(len(result.stdout.splitlines()), 30)
        self.assertIn('unlogged targets', events[0][2])


if __name__ == '__main__':
    unittest.main()
