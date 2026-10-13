#!/usr/bin/env python3
"""Isolated launcher regressions. No real process is signalled or emitted.

Set PHYSPROOF_DAEMON_FIXTURE_ROOT to the candidate source root to test it.
The class is also added to tests/test-session-daemons.py by the companion patch.
"""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(os.environ.get("PHYSPROOF_DAEMON_FIXTURE_ROOT", Path(__file__).resolve().parents[4]))


class LauncherReadinessTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.source = (ROOT / "scripts/start-daemons.sh").read_text()

    def run_shell(self, body, stubs, call):
        return subprocess.run(
            ["bash", "-c", 'set -uo pipefail; PROJECT_DIR="$1"; SCRIPT_DIR="$1/scripts";\n'
             + body + "\n" + stubs + "\n" + call, "fixture", str(self.root)],
            capture_output=True, text=True, timeout=5)

    def signal_functions(self):
        return self.source[self.source.index("signal_daemon() {"):self.source.index("interval_for()")]

    def ensure_functions(self):
        return (self.signal_functions() +
                self.source[self.source.index("ensure_daemon() {"):self.source.index("# ── Daemon launchers")])

    def test_matching_signal_failure_is_not_success(self):
        result = self.run_shell(self.signal_functions(),
                               "pid_matches() { return 0; }; kill() { return 17; }",
                               "signal_daemon 123 sysmetrics TERM")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("failed to send SIGTERM", result.stderr)

    def test_exit_between_identity_and_signal_is_benign(self):
        result = self.run_shell(self.signal_functions(), '''
pid_matches() { [ ! -f "$PROJECT_DIR/gone" ]; }
kill() { touch "$PROJECT_DIR/gone"; return 1; }
''', "signal_daemon 123 sysmetrics TERM")
        self.assertEqual(result.returncode, 0)

    def test_nonmatching_pid_is_never_signalled(self):
        result = self.run_shell(self.signal_functions(), '''
pid_matches() { return 1; }
kill() { touch "$PROJECT_DIR/signalled"; return 0; }
''', "signal_daemon 123 sysmetrics KILL")
        self.assertEqual(result.returncode, 0)
        self.assertFalse((self.root / "signalled").exists())

    def ensure_stubs(self, duplicate=True, kill_body="return 0", heartbeat=0):
        return f'''live_pids() {{ printf '123\\n{'124' if duplicate else ''}\\n'; }}
heartbeat_fresh() {{ return {heartbeat}; }}
registry_pid() {{ echo 123; }}
pid_matches() {{ [ ! -f "$PROJECT_DIR/gone-$1" ]; }}
kill() {{ {kill_body}; }}
sleep() {{ return 0; }}
start_fixture() {{ touch "$PROJECT_DIR/started"; }}
'''

    def test_failed_duplicate_signal_preserves_failure(self):
        result = self.run_shell(self.ensure_functions(), self.ensure_stubs(kill_body="return 17"),
                               "ensure_daemon sysmetrics start_fixture")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("already running", result.stdout)
        self.assertFalse((self.root / "started").exists())

    def test_surviving_duplicate_prevents_success(self):
        result = self.run_shell(self.ensure_functions(), self.ensure_stubs(),
                               "ensure_daemon sysmetrics start_fixture")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("survived termination", result.stderr)
        self.assertNotIn("already running", result.stdout)

    def test_removed_duplicate_allows_existing_daemon_success(self):
        result = self.run_shell(self.ensure_functions(),
                               self.ensure_stubs(kill_body='touch "$PROJECT_DIR/gone-$2"'),
                               "ensure_daemon sysmetrics start_fixture")
        self.assertEqual(result.returncode, 0)
        self.assertIn("already running", result.stdout)
        self.assertFalse((self.root / "started").exists())

    def test_surviving_wedged_daemon_is_not_replaced(self):
        pid_file = self.root / ".sysmetrics.pid"
        pid_file.write_text("123\n")
        result = self.run_shell(self.ensure_functions(),
                               self.ensure_stubs(duplicate=False, heartbeat=1),
                               "ensure_daemon sysmetrics start_fixture")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(pid_file.read_text(), "123\n")
        self.assertFalse((self.root / "started").exists())

    def start_functions(self):
        return (self.signal_functions() +
                self.source[self.source.index("start_sysmetrics() {"):self.source.index("start_inverter() {")])

    def readiness_stubs(self, ready_after=0, alive_checks=99):
        # The dummy background command never launches a producer. kill/sleep
        # model lock waiting without signalling a PID or delaying the tests.
        return f'''ticks=0
checks=0
python3() {{ return 0; }}
nohup() {{ return 0; }}
kill() {{
    if [ "$1" = -0 ]; then
        checks=$((checks + 1))
        echo "$2" > "$PROJECT_DIR/launched.pid"
        [ "$checks" -le {alive_checks} ]
    else
        touch "$PROJECT_DIR/gone"
    fi
}}
pid_matches() {{ [ ! -f "$PROJECT_DIR/gone" ]; }}
sleep() {{
    ticks=$((ticks + 1))
    if [ {ready_after} -gt 0 ] && [ "$ticks" -ge {ready_after} ]; then
        cat "$PROJECT_DIR/launched.pid" > "$PROJECT_DIR/.sysmetrics.pid"
    fi
    return 0
}}
update_registry() {{ echo "$2" > "$PROJECT_DIR/registered.pid"; }}
'''

    def test_lock_timeout_cannot_create_registry_receipt(self):
        result = self.run_shell(self.start_functions(), self.readiness_stubs(alive_checks=21),
                               "start_sysmetrics")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("exited before readiness", result.stderr)
        self.assertFalse((self.root / "registered.pid").exists())
        self.assertFalse((self.root / ".sysmetrics.pid").exists())

    def test_delayed_singleton_receipt_is_required_before_registering(self):
        result = self.run_shell(self.start_functions(), self.readiness_stubs(ready_after=3),
                               "start_sysmetrics; status=$?; echo ticks=$ticks; exit $status")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("ticks=3", result.stdout)
        self.assertEqual((self.root / "registered.pid").read_text(),
                         (self.root / ".sysmetrics.pid").read_text())

    def test_missing_readiness_times_out_and_cleans_launched_process(self):
        result = self.run_shell(self.start_functions(), self.readiness_stubs(), "start_sysmetrics")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("no singleton-lock receipt", result.stderr)
        self.assertTrue((self.root / "gone").exists())
        self.assertFalse((self.root / "registered.pid").exists())


if __name__ == "__main__":
    unittest.main()
