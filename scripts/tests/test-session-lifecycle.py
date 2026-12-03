#!/usr/bin/env python3
"""Run lifecycle entrypoints in disposable repositories with external work stubbed.

No production startup, daemon, network, publisher, LLM, or Lean build is run.
"""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[2]
ENTRYPOINTS = ('start-session.sh', 'end-session.sh', 'superend-session.sh', 'session-loop.sh', 'start-parallel-session.sh')


class LifecycleTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='physproof-lifecycle-fixture-')
        self.addCleanup(self.tmp.cleanup)
        self.repo = Path(self.tmp.name) / 'repo'
        self.repo.mkdir()
        self.env = {k: v for k, v in os.environ.items()
                    if not k.startswith(('GIT_', 'PHYSPROOF_', 'LOOP_', 'ALLOW_'))}
        self.env.update(GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL=os.devnull,
                        GIT_AUTHOR_NAME='Fixture', GIT_AUTHOR_EMAIL='fixture@example.invalid',
                        GIT_COMMITTER_NAME='Fixture', GIT_COMMITTER_EMAIL='fixture@example.invalid')
        self.git('init', '-q', '-b', 'main')
        (self.repo / 'scripts').mkdir()
        (self.repo / 'JOURNAL').mkdir()
        (self.repo / 'PhysProof').mkdir()
        # Every script reachable through a literal call becomes a local stub.
        # Selected scripts below are replaced with the real implementations.
        names = set()
        for entry in ENTRYPOINTS:
            names.update(re.findall(r'scripts/([\w-]+\.(?:sh|py))', (ROOT / 'scripts' / entry).read_text()))
        shell_stub = '''#!/bin/bash
name=$(basename "$0")
printf '%s %s\\n' "$name" "$*" >> calls
if [ "${STUB_FAIL:-}" = "$name" ]; then exit 7; fi
if [ "$name" = lake-build.sh ]; then echo '0 errors, 1 declarations' > "$LAKE_BUILD_LOG"; fi
exit 0
'''
        py_stub = '''import json, os, pathlib, sys
name = pathlib.Path(__file__).name
with open('calls', 'a') as f: f.write(name + ' ' + ' '.join(sys.argv[1:]) + '\\n')
if os.environ.get('STUB_FAIL') == name: sys.exit(7)
if name == 'detect-vacuous.py': print('{"total": 0}')
if name == 'regime-detect.py': print('{"regime":"PROOF"}')
'''
        for name in names:
            (self.repo / 'scripts' / name).write_text(py_stub if name.endswith('.py') else shell_stub)
        for name in (*ENTRYPOINTS, '_session-lib.sh', 'proof-delta.sh', '_build_status.py', '_lean_sources.py'):
            shutil.copy2(ROOT / 'scripts' / name, self.repo / 'scripts' / name)
        (self.repo / '.session-number').write_text('916\n')
        (self.repo / '.sorry-db').write_text('{"sorrys":[],"stats":{"total":0,"done":0,"ready":0}}')
        (self.repo / '.references-db').write_text('{"stats":{}}')
        (self.repo / 'JOURNAL/session-916.md').write_text('Authored fixture journal.\n')
        (self.repo / 'PhysProof.lean').write_text('-- fixture root\n')
        self.git('add', '.')
        self.git('commit', '-qm', 'fixture')
        self.initial_head = self.git('rev-parse', 'HEAD').stdout.strip()

    def git(self, *args):
        return subprocess.run(['git', *args], cwd=self.repo, env=self.env,
                              text=True, capture_output=True, check=True)

    def run_script(self, name, *args, **env):
        return subprocess.run(['bash', str(self.repo / 'scripts' / name), *args],
                              cwd=self.repo, env={**self.env, **env}, text=True,
                              capture_output=True, timeout=20)

    def calls(self):
        path = self.repo / 'calls'
        return path.read_text() if path.exists() else ''

    def assert_no_publish(self):
        self.assertEqual(self.git('rev-parse', 'HEAD').stdout.strip(), self.initial_head)
        self.assertNotIn('push-dashboard.sh', self.calls())
        self.assertNotIn('deploy-dashboard.sh', self.calls())
        self.assertNotIn('session_end ', self.calls())

    def test_worker_entrypoints_fail_before_mutation(self):
        self.git('switch', '-qc', 'codex/fixture')
        for entry in ENTRYPOINTS:
            with self.subTest(entry=entry):
                before = self.git('status', '--porcelain', '--untracked-files=all').stdout
                result = self.run_script(entry)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('assigned integrator', result.stderr)
                self.assertEqual(self.git('status', '--porcelain', '--untracked-files=all').stdout, before)
                self.assertEqual(self.calls(), '')

    def test_linked_main_checkout_is_not_canonical(self):
        self.git('switch', '-qc', 'codex/fixture')
        linked = Path(self.tmp.name) / 'linked'
        self.git('worktree', 'add', '-q', str(linked), 'main')
        result = subprocess.run(['bash', str(linked / 'scripts/start-session.sh')],
                                cwd=linked, env=self.env, text=True, capture_output=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('assigned integrator', result.stderr)
        self.assertFalse((linked / '.session-start-incomplete').exists())

    def test_hostile_git_environment_cannot_disguise_worker_checkout(self):
        linked = Path(self.tmp.name) / 'linked-worker'
        self.git('worktree', 'add', '-q', '-b', 'codex/hostile', str(linked))
        hostile = {**self.env, 'GIT_DIR': str(self.repo / '.git'),
                   'GIT_COMMON_DIR': str(self.repo / '.git'), 'GIT_WORK_TREE': str(self.repo)}
        for entry in ENTRYPOINTS:
            with self.subTest(entry=entry):
                result = subprocess.run(['bash', str(linked / 'scripts' / entry)], cwd=linked,
                                        env=hostile, text=True, capture_output=True)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('assigned integrator', result.stderr)
                self.assertFalse((linked / '.session-start-incomplete').exists())
                self.assertEqual(self.calls(), '')

    def test_explicit_worker_role_cannot_mutate_canonical_checkout(self):
        result = self.run_script('start-session.sh', PHYSPROOF_COORDINATION_ROLE='worker')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.calls(), '')

    def stub_start(self, text):
        (self.repo / 'scripts/start-session.sh').write_text(text)

    def test_cold_loop_start_propagates_startup_failure(self):
        self.stub_start('exit 23\n')
        result = self.run_script('session-loop.sh', 'start')
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn('start_session_failed', (self.repo / '.session-loop-stops.log').read_text())
        for name in ('.loop-start-ok', '.session-loop-yield', '.session-loop-state.json', '.session-loop-protocol.md'):
            self.assertFalse((self.repo / name).exists(), name)
        self.assertNotIn('start-daemons.sh', self.calls())
        self.assert_no_publish()

    def test_cold_loop_start_refuses_degraded_briefing(self):
        self.stub_start('touch .briefing-degraded\n')
        result = self.run_script('session-loop.sh', 'start')
        self.assertEqual(result.returncode, 1)
        self.assertIn('briefing_degraded', (self.repo / '.session-loop-stops.log').read_text())
        self.assertFalse((self.repo / '.loop-start-ok').exists())
        self.assertFalse((self.repo / '.session-loop-state.json').exists())

    def test_valid_cold_loop_start_yields(self):
        self.stub_start('printf "917\\n" > .session-number\n')
        result = self.run_script('session-loop.sh', 'start')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertTrue((self.repo / '.loop-start-ok').exists())
        self.assertTrue((self.repo / '.session-loop-yield').exists())
        state = json.loads((self.repo / '.session-loop-state.json').read_text())
        self.assertEqual(str(state['last_session_id']), '917')
        self.assertIn('bash scripts/lake-build.sh PhysProof.Module.Name',
                      (self.repo / '.session-loop-protocol.md').read_text())

    def test_end_core_failure_stops_before_commit_and_completion(self):
        for failed in ('sorry-scan.sh', 'scan-references.py', 'signature-registry.py'):
            with self.subTest(failed=failed):
                result = self.run_script('end-session.sh', STUB_FAIL=failed)
                self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                self.assertIn('core integrity step(s) failed', result.stderr)
                self.assert_no_publish()

    def test_warm_end_still_checks_changed_signatures(self):
        (self.repo / '.session-scan-stamp').touch()
        time.sleep(0.02)
        (self.repo / 'PhysProof.lean').write_text('-- changed input\n')
        result = self.run_script('end-session.sh', '--warm', STUB_FAIL='signature-registry.py')
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn('signature-registry.py --summary', self.calls())
        self.assert_no_publish()

    def test_superend_requires_authored_continuity_before_build(self):
        result = self.run_script('superend-session.sh', STUB_FAIL='session_helpers.py')
        self.assertEqual(result.returncode, 1)
        self.assertNotIn('lake-build.sh', self.calls())
        self.assert_no_publish()

    def test_superend_core_and_replay_failure_stop_publication(self):
        for failed in ('sorry-scan.sh', 'signature-registry.py', 'envcheck.sh'):
            with self.subTest(failed=failed):
                result = self.run_script('superend-session.sh', STUB_FAIL=failed)
                self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                self.assertIn('core integrity/replay check(s) failed', result.stderr)
                self.assert_no_publish()

    def stop_daemons(self, mode, pidfiles=('.sysmetrics.pid',), tail='sysmetrics_stop'):
        # No real signals or sleeps: all PIDs are synthetic and Bash functions
        # intercept every kill operation, including the existence probes.
        pid = '2147483000'
        for name in pidfiles:
            (self.repo / name).write_text(pid)
        prelude = r'''set -uo pipefail
. scripts/_session-lib.sh
alive=1
identity=matching
reuse_pending=0
kill() {
    if [ "$1" = -0 ]; then
        if [ "$reuse_pending" = 1 ]; then
            reuse_pending=0; alive=1; identity=replaced
            return 1  # Observe original exit once, then the PID is reused.
        fi
        test "$alive" = 1; return
    fi
    printf '%s %s\n' "$1" "$2" >> signals
    case "$MODE:$1" in
        term-refused:-TERM) return 7 ;;
        kill-refused:-KILL) return 8 ;;
        term-exit:-TERM|kill-exit:-KILL) alive=0 ;;
        identity-change:-TERM) identity=replaced ;;
        alias-replaced:-TERM)
            printf '2147483001' > .push-inverter.pid
            alive=0 ;;
        pid-reused:-TERM) alive=0; reuse_pending=1 ;;
        self-cleanup:-TERM) alive=0; rm -f .inverter.pid .push-inverter.pid ;;
    esac
    return 0
}
sleep() { :; }
session_daemon_matches() {
    printf '%s %s\n' "$1" "$2" >> identity-calls
    test "$identity" = matching
}
if [ "$MODE" = mismatch ]; then identity=other; fi
if [ "$MODE" = already-dead ]; then alive=0; fi
'''
        return subprocess.run(['bash', '-c', prelude + '\n' + tail], cwd=self.repo,
                              env={**self.env, 'MODE': mode}, text=True,
                              capture_output=True, timeout=10)

    def test_stop_preserves_both_aliases_for_unrelated_process_without_signals(self):
        result = self.stop_daemons('mismatch', ('.inverter.pid', '.push-inverter.pid'))
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertFalse((self.repo / 'signals').exists())
        self.assertEqual((self.repo / 'identity-calls').read_text().count('push-inverter.sh'), 1)
        for name in ('.inverter.pid', '.push-inverter.pid'):
            self.assertEqual((self.repo / name).read_text(), '2147483000')

    def test_refused_term_preserves_record_and_returns_failure(self):
        result = self.stop_daemons('term-refused')
        self.assertEqual(result.returncode, 1)
        self.assertIn('TERM failed', result.stderr)
        self.assertEqual((self.repo / 'signals').read_text(), '-TERM 2147483000\n')
        self.assertTrue((self.repo / '.sysmetrics.pid').exists())
        self.assertNotIn('Daemons: stopped', result.stdout)

    def test_refused_kill_and_survivor_are_not_success(self):
        for mode, diagnostic in [('kill-refused', 'KILL failed'), ('survivor', 'survived KILL')]:
            with self.subTest(mode=mode):
                result = self.stop_daemons(mode)
                self.assertEqual(result.returncode, 1)
                self.assertIn(diagnostic, result.stderr)
                self.assertTrue((self.repo / '.sysmetrics.pid').exists())
                self.assertNotIn('Daemons: stopped', result.stdout)

    def test_identity_change_during_wait_does_not_receive_kill(self):
        result = self.stop_daemons('identity-change')
        self.assertEqual(result.returncode, 1)
        self.assertIn('identity changed', result.stderr)
        self.assertEqual((self.repo / 'signals').read_text(), '-TERM 2147483000\n')
        self.assertTrue((self.repo / '.sysmetrics.pid').exists())

    def test_confirmed_term_and_kill_exits_remove_aliases_once(self):
        for mode, expected in [('term-exit', '-TERM 2147483000\n'),
                               ('kill-exit', '-TERM 2147483000\n-KILL 2147483000\n')]:
            with self.subTest(mode=mode):
                (self.repo / 'signals').unlink(missing_ok=True)
                result = self.stop_daemons(mode, ('.inverter.pid', '.push-inverter.pid'))
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertEqual((self.repo / 'signals').read_text(), expected)
                self.assertIn('stopped (1 termination(s) observed)', result.stdout)
                self.assertFalse((self.repo / '.inverter.pid').exists())
                self.assertFalse((self.repo / '.push-inverter.pid').exists())

    def test_replacement_pid_in_later_alias_is_not_signalled_or_deleted(self):
        result = self.stop_daemons('alias-replaced', ('.inverter.pid', '.push-inverter.pid'))
        self.assertEqual(result.returncode, 1)
        self.assertEqual((self.repo / 'signals').read_text(), '-TERM 2147483000\n')
        self.assertEqual((self.repo / '.push-inverter.pid').read_text(), '2147483001')
        self.assertFalse((self.repo / '.inverter.pid').exists())

    def test_confirmed_stale_pid_can_be_removed_without_signal(self):
        result = self.stop_daemons('already-dead')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertFalse((self.repo / 'signals').exists())
        self.assertFalse((self.repo / '.sysmetrics.pid').exists())
        self.assertIn('none running in recorded PIDs', result.stdout)

    def test_reused_pid_after_observed_exit_is_not_signalled_via_alias(self):
        result = self.stop_daemons('pid-reused', ('.inverter.pid', '.push-inverter.pid'))
        self.assertEqual(result.returncode, 1)
        self.assertEqual((self.repo / 'signals').read_text(), '-TERM 2147483000\n')
        for name in ('.inverter.pid', '.push-inverter.pid'):
            self.assertTrue((self.repo / name).exists())

    def test_daemon_removing_its_own_receipts_is_success(self):
        result = self.stop_daemons('self-cleanup', ('.inverter.pid', '.push-inverter.pid'))
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual((self.repo / 'signals').read_text(), '-TERM 2147483000\n')

    def test_failed_probe_does_not_hide_visible_process(self):
        # Probe our shell's /proc directory; the kill builtin is fully stubbed.
        result = subprocess.run(['bash', '-c', '. scripts/_session-lib.sh; '
                                 'kill() { return 7; }; session_pid_exists "$$"'],
                                cwd=self.repo, env=self.env, text=True, capture_output=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_startup_lock_refusal_preserves_pid_without_signals(self):
        result = self.stop_daemons('term-exit', tail='flock() { return 7; }; sysmetrics_stop')
        self.assertEqual(result.returncode, 1)
        self.assertIn('startup lock unavailable', result.stderr)
        self.assertFalse((self.repo / 'signals').exists())
        self.assertTrue((self.repo / '.sysmetrics.pid').exists())

    def test_teardown_lock_is_released_without_clobbering_caller_fd9(self):
        result = self.stop_daemons('term-exit', tail='exec 9>caller-fd9; sysmetrics_stop; rc=$?; '
                                  'echo preserved >&9; flock -n .start-daemons.lock true || exit 19; exit "$rc"')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual((self.repo / 'caller-fd9').read_text(), 'preserved\n')

    def test_cooperating_launcher_cannot_replace_receipt_before_unlink(self):
        tail = r'''cat() {
    command cat "$@"
    if [ "$1" = "$PROJECT_DIR/.sysmetrics.pid" ]; then
        count=$(command cat read-count 2>/dev/null || echo 0)
        count=$((count + 1)); printf '%s' "$count" > read-count
        if [ "$count" = 3 ]; then
            if flock -n "$PROJECT_DIR/.start-daemons.lock" bash -c \
                'printf 2147483001 > "$1/.sysmetrics.pid"' fixture "$PROJECT_DIR"; then
                echo replaced > launcher-during-cleanup
            else
                echo blocked > launcher-during-cleanup
            fi
        fi
    fi
}
sysmetrics_stop || exit $?
flock -n .start-daemons.lock bash -c 'printf 2147483001 > .sysmetrics.pid'
'''
        result = self.stop_daemons('already-dead', tail=tail)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual((self.repo / 'launcher-during-cleanup').read_text(), 'blocked\n')
        self.assertEqual((self.repo / '.sysmetrics.pid').read_text(), '2147483001')
        self.assertFalse((self.repo / 'signals').exists())

    def test_end_explicitly_propagates_teardown_failure(self):
        source = (ROOT / 'scripts/end-session.sh').read_text()
        start = source.index('if ! sysmetrics_stop; then')
        block = source[start:source.index('\nfi', start) + 3]
        cleanup_start = source.index('# A failed closeout is a lifecycle diagnostic')
        cleanup = source[cleanup_start:source.index('\necho "+', cleanup_start)]
        tail = ('MSG=fixture; CURRENT_SID=916\n' + cleanup
                + '\nprintf "%s" "$TMPDIR_END" > cleanup-path\n' + block + '\necho INCORRECT_COMPLETION')
        result = self.stop_daemons('term-refused', tail=tail)
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn('daemon shutdown incomplete after earlier closeout phases', result.stderr)
        self.assertNotIn('INCORRECT_COMPLETION', result.stdout)
        self.assertIn('closeout remains incomplete', result.stdout)
        self.assertIn('emit.sh pipeline_step session_916_closeout closeout incomplete (exit 1)', self.calls())
        self.assertFalse(Path((self.repo / 'cleanup-path').read_text()).exists())

    def test_superend_teardown_failure_marks_phase_fail_and_exits_nonzero(self):
        source = (ROOT / 'scripts/superend-session.sh').read_text()
        tracking = source[source.index('declare -A CHECKLIST_STATUS'):source.index('# ── Retry helper')]
        block = source[source.index('if sysmetrics_stop; then'):]
        setup = ('START_TIME=$(date +%s); SKIP_REMAINING=false; PROOF_DELTA_STR=0; '
                 'TOTAL=0; DONE=0; SID=916\n')
        result = self.stop_daemons('survivor', tail=setup + tracking + '\nif true; then\n' + block)
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertRegex(result.stdout, r'\[FAIL\].*Emit session recap')
        self.assertNotRegex(result.stdout, r'\[PASS\].*Emit session recap')
        self.assertIn('earlier phases are not rolled back', result.stderr)

    def test_startup_scan_failure_cannot_feed_stale_briefing_counts(self):
        source = (ROOT / 'scripts/start-session.sh').read_text()
        start = source.index('SORRY_SCAN_ERR=""')
        end = source.index('# STEP 3: STATS', start)
        block = source[start:end]
        result = subprocess.run(['bash', '-c', 'set -euo pipefail\n' + block], cwd=self.repo,
                                env={**self.env, 'STUB_FAIL': 'sorry-scan.sh'}, text=True, capture_output=True)
        self.assertEqual(result.returncode, 1)
        self.assertIn('stale counts', result.stderr)

    def prepare_warm_start(self):
        (self.repo / '.session-loop-state.json').write_text(json.dumps({
            'last_end_time': int(time.time()), 'last_session_id': '916',
            'last_build_clean': True, 'loop_iteration': 1,
        }))
        for name in ('.build-clean-stamp', '.session-scan-stamp', '.last-build-output'):
            (self.repo / name).touch()
        for name in ('briefing-self-audit.py', '_heartbeat_re.py'):
            shutil.copy2(ROOT / 'scripts' / name, self.repo / 'scripts' / name)
        (self.repo / 'scripts/compose-briefing.py').write_text(
            'from pathlib import Path\nimport os, subprocess, sys\n'
            'marker = Path(".session-start-incomplete")\n'
            'Path("marker-at-compose").write_text(marker.read_text() if marker.exists() else "ABSENT")\n'
            'audit = subprocess.run([sys.executable, "scripts/briefing-self-audit.py"], '
            'check=True, capture_output=True, text=True)\n'
            'Path("self-audit-at-compose").write_text(audit.stdout)\n'
            'Path(".session-briefing.md").write_text("# Fixture briefing\\n")\n'
            'Path("temp-at-compose").write_text(os.environ["TMPDIR_SESSION"])\n')

    def test_fresh_start_does_not_report_itself_as_previous_failure(self):
        self.prepare_warm_start()
        result = self.run_script('start-session.sh', '--warm')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual((self.repo / 'marker-at-compose').read_text(), 'ABSENT')
        self.assertNotIn('SESSION START INCOMPLETE', (self.repo / 'self-audit-at-compose').read_text())
        self.assertFalse((self.repo / '.session-start-incomplete').exists())
        self.assertFalse(Path((self.repo / 'temp-at-compose').read_text()).exists())

    def test_success_keeps_previous_failure_visible_until_completion(self):
        self.prepare_warm_start()
        prior = 'session=916 exit=7 line=100 time=previous\n'
        (self.repo / '.session-start-incomplete').write_text(prior)
        result = self.run_script('start-session.sh', '--warm')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual((self.repo / 'marker-at-compose').read_text(), prior)
        self.assertIn('SESSION START INCOMPLETE', (self.repo / 'self-audit-at-compose').read_text())
        self.assertFalse((self.repo / '.session-start-incomplete').exists())

    def test_explicit_scanner_failure_records_exit_and_preserves_prior_evidence(self):
        self.prepare_warm_start()
        prior = 'session=916 exit=7 line=100 time=previous\n'
        (self.repo / '.session-start-incomplete').write_text(prior)
        result = self.run_script('start-session.sh', '--warm', STUB_FAIL='sorry-scan.sh')
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        marker = (self.repo / '.session-start-incomplete').read_text()
        self.assertTrue(marker.startswith(prior))
        self.assertRegex(marker, r'session=917 exit=1 line=\d+ time=')
        self.assertFalse((self.repo / 'marker-at-compose').exists())
        self.assertIn('stale counts', result.stderr)

    def test_errexit_failure_records_original_status(self):
        # This real entrypoint fails before a temporary directory is allocated.
        # An inherited path must never be accepted as owned cleanup state.
        unrelated = Path(self.tmp.name) / 'unrelated'
        unrelated.mkdir()
        bin_dir = self.repo / 'bin'
        bin_dir.mkdir()
        (bin_dir / 'mkdir').write_text('#!/bin/bash\nexit 29\n')
        (bin_dir / 'mkdir').chmod(0o755)
        result = self.run_script('start-session.sh', PATH=f'{bin_dir}:{os.environ["PATH"]}',
                                 TMPDIR_SESSION=str(unrelated))
        self.assertEqual(result.returncode, 29, result.stdout + result.stderr)
        self.assertIn('exit=29', (self.repo / '.session-start-incomplete').read_text())
        self.assertTrue(unrelated.exists())

    def test_parallel_wrapper_preserves_full_briefing_and_uses_canonical_session(self):
        self.stub_start('printf "917\\n" > .session-number\n'
                        'printf "complete governance briefing\\n" > .session-briefing.md\n')
        (self.repo / 'scripts/_build_status.py').write_text('print("clean")\n')
        targets = [{'file': 'PhysProof/Example.lean', 'module': 'PhysProof.Example',
                    'targets': [{'name': "quoted'lemma", 'line': 3, 'difficulty': 'easy'}]}]
        (self.repo / 'scripts/assign-targets.py').write_text('print(' + repr(json.dumps(targets)) + ')\n')
        result = self.run_script('start-parallel-session.sh', '2')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual((self.repo / '.session-briefing.md').read_text(), 'complete governance briefing\n')
        supplement = (self.repo / '.parallel-session-assignments.md').read_text()
        self.assertIn('session 917', supplement)
        self.assertIn("quoted'lemma", supplement)
        self.assertIn('atomic exact-path claim', supplement)
        self.assertIn('bash scripts/lake-build.sh', supplement)

    def test_parallel_wrapper_refuses_failed_or_unverified_startup(self):
        self.stub_start('exit 7\n')
        self.assertNotEqual(self.run_script('start-parallel-session.sh').returncode, 0)
        self.stub_start('true\n')
        (self.repo / 'scripts/_build_status.py').write_text('print("unknown")\n')
        self.assertNotEqual(self.run_script('start-parallel-session.sh').returncode, 0)
        self.assertFalse((self.repo / '.parallel-session-assignments.md').exists())

    def governance_block(self, phase, failed=None):
        entry = 'start-session.sh' if phase == 'open' else 'end-session.sh'
        source = (ROOT / 'scripts' / entry).read_text()
        if phase == 'open':
            block = source[source.index('GOV_OPEN_FAILURES=0'):source.index('# ── Step 0c+:')]
        else:
            block = source[source.index('GOV_FAILURES=0'):source.index('# Count genuine directive violations')]
        logs = self.repo / 'logs'
        logs.mkdir(exist_ok=True)
        return subprocess.run(['bash', '-c', 'set -euo pipefail\nTMPDIR_SESSION=logs\nTMPDIR_END=logs\n' + block],
                              cwd=self.repo, env={**self.env, 'STUB_FAIL': failed or ''},
                              text=True, capture_output=True)

    def test_governance_close_orders_dependencies(self):
        result = self.governance_block('close')
        self.assertEqual(result.returncode, 0, result.stderr)
        calls = self.calls()
        names = ['temporal-check.sh', 'directive-audit.py', 'meta-review.py', 'governance-state.py']
        self.assertEqual(sorted(names, key=calls.index), names)

    def test_governance_close_failure_blocks_readers(self):
        result = self.governance_block('close', 'directive-audit.py')
        self.assertEqual(result.returncode, 1)
        self.assertNotIn('meta-review.py', self.calls())
        self.assertNotIn('governance-state.py', self.calls())
        self.assertTrue((self.repo / '.state/cache/directive-audit-close.log').exists())

    def test_governance_open_failure_is_explicit_and_does_not_refresh_stale_reader(self):
        result = self.governance_block('open', 'temporal-check.sh')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue((self.repo / '.governance-open-incomplete').exists())
        self.assertIn('unavailable', result.stdout)
        self.assertNotIn('governance-state.py', self.calls())
        self.assertTrue((self.repo / '.state/cache/temporal-open.log').exists())
        result = self.governance_block('open')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse((self.repo / '.governance-open-incomplete').exists())

    def test_journal_cli_reports_invalid_content(self):
        result = subprocess.run([sys.executable, str(ROOT / 'scripts/session_helpers.py'),
                                 'validate-journal', str(self.repo / 'missing.md')],
                                cwd=self.repo, env=self.env, text=True, capture_output=True)
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)

    def test_failed_cold_restart_clears_old_readiness_sentinels(self):
        for name in ('.loop-start-ok', '.session-loop-yield'):
            (self.repo / name).touch()
        self.stub_start('exit 23\n')
        result = self.run_script('session-loop.sh', 'start')
        self.assertEqual(result.returncode, 1)
        self.assertFalse((self.repo / '.loop-start-ok').exists())
        self.assertFalse((self.repo / '.session-loop-yield').exists())

    def read_state(self, value):
        path = self.repo / '.session-loop-state.json'
        path.write_text(value)
        return subprocess.run(['bash', '-c', '. scripts/_session-lib.sh; read_loop_state; rc=$?; '
                               'printf "rc=%s clean=%s session=%s age=%s\\n" "$rc" "$LOOP_BUILD_CLEAN" "$LOOP_SESSION_ID" "$LOOP_AGE_S"; exit "$rc"'],
                              cwd=self.repo, env=self.env, text=True, capture_output=True)

    def test_corrupt_state_returns_nonzero_and_retains_evidence(self):
        result = self.read_state('{not json')
        self.assertEqual(result.returncode, 2)
        self.assertIn('clean=false', result.stdout)
        self.assertEqual((self.repo / '.session-loop-state.corrupt').read_text(), '{not json')

    def test_incomplete_or_future_state_is_not_warm_start_evidence(self):
        for state in ({}, {'last_session_id': '916', 'last_build_clean': True,
                          'last_end_time': int(time.time()) + 1000, 'loop_iteration': 1}):
            with self.subTest(state=state):
                self.assertEqual(self.read_state(json.dumps(state)).returncode, 2)

    def test_state_data_cannot_execute_shell(self):
        for key, val in [('last_session_id', '$(touch compromised)'), ('loop_iteration', '1; touch compromised'),
                         ('last_tick_head_sha', '`touch compromised`'), ('last_build_clean', 'false')]:
            with self.subTest(key=key):
                state = {'last_session_id': '916', 'last_build_clean': False,
                         'last_end_time': int(time.time()), 'loop_iteration': 1}
                state[key] = val
                result = self.read_state(json.dumps(state))
                self.assertEqual(result.returncode, 2, result.stdout + result.stderr)
                self.assertFalse((self.repo / 'compromised').exists())

    def test_valid_state_round_trip(self):
        result = self.read_state(json.dumps({'last_session_id': '0916', 'last_build_clean': False,
                                             'last_end_time': int(time.time()), 'loop_iteration': 3}))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('clean=false session=0916', result.stdout)


if __name__ == '__main__':
    unittest.main()
