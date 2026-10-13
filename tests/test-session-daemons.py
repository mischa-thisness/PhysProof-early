#!/usr/bin/env python3
"""Checkout identity controls; only harmless fixture processes are spawned."""
import importlib.util
import ast
import contextlib
import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from _daemon_identity import matches_daemon

spec = importlib.util.spec_from_file_location("supervisor", ROOT / "scripts/daemon-supervisor.py")
supervisor = importlib.util.module_from_spec(spec)
spec.loader.exec_module(supervisor)


class DaemonTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.base = Path(self.tmp.name)
        self.root = self.base / "checkout with spaces"
        self.foreign = self.base / "other checkout"
        for root in (self.root, self.foreign):
            (root / "scripts").mkdir(parents=True)
            (root / "scripts/emit-sysmetrics.py").write_text("import time\ntime.sleep(60)\n")
            (root / "scripts/push-inverter.sh").write_text("sleep 60\n")
        self.proc = self.base / "proc"
        (self.proc / "123").mkdir(parents=True)
        (self.proc / "123/cwd").symlink_to(self.root, target_is_directory=True)

    def fake_argv(self, *args):
        (self.proc / "123/cmdline").write_bytes(b"\0".join(str(a).encode() for a in args) + b"\0")

    def test_absolute_and_relative_script_identity(self):
        for script in (self.root / "scripts/emit-sysmetrics.py", "scripts/emit-sysmetrics.py"):
            self.fake_argv("/usr/bin/python3.14", "-u", script, "--interval", "30")
            self.assertTrue(matches_daemon(123, "sysmetrics", self.root, self.proc))
            self.assertFalse(matches_daemon(123, "sysmetrics", self.foreign, self.proc))

    def test_foreign_checkout_with_same_basename_is_rejected(self):
        self.fake_argv("python3", self.foreign / "scripts/emit-sysmetrics.py")
        self.assertFalse(matches_daemon(123, "sysmetrics", self.root, self.proc))

    def test_script_mentioned_in_arguments_does_not_establish_identity(self):
        for args in [("python3", "-c", "pass", self.root / "scripts/emit-sysmetrics.py"),
                     ("vim", self.root / "scripts/emit-sysmetrics.py"),
                     ("bash", "-c", "echo push-inverter.sh"),
                     ("python-helper", self.root / "scripts/emit-sysmetrics.py")]:
            self.fake_argv(*args)
            self.assertFalse(matches_daemon(123, "sysmetrics", self.root, self.proc))
            self.assertFalse(matches_daemon(123, "inverter", self.root, self.proc))

    def test_inverter_is_scoped_and_missing_process_is_unknown(self):
        self.fake_argv("bash", self.root / "scripts/push-inverter.sh", "--loop", "60")
        self.assertTrue(matches_daemon(123, "inverter", self.root, self.proc))
        self.assertFalse(matches_daemon(999, "inverter", self.root, self.proc))
        self.assertFalse(matches_daemon(-1, "inverter", self.root, self.proc))

    def fixture_process(self, root):
        p = subprocess.Popen([sys.executable, str(root / "scripts/emit-sysmetrics.py")], cwd=root)
        def cleanup():
            if p.poll() is None:
                p.terminate()
            p.wait(timeout=5)
        self.addCleanup(cleanup)
        return p

    def test_supervisor_never_signals_foreign_daemon(self):
        p = self.fixture_process(self.foreign)
        with patch.object(supervisor, "PROJECT_DIR", self.root), \
             patch.object(supervisor, "resolve_pid", return_value=(p.pid, "fixture")), \
             patch.object(supervisor, "_clear_sentinels"), \
             patch.object(supervisor, "pid_alive", return_value=True), \
             patch.object(supervisor.os, "kill") as kill:
            ok, message = supervisor.stop_daemon("sysmetrics", signal_grace_s=0)
        self.assertTrue(ok)
        self.assertIn("nothing killed", message)
        kill.assert_not_called()
        self.assertIsNone(p.poll())

    def test_shell_matcher_uses_same_checkout_identity(self):
        source = (ROOT / "scripts/start-daemons.sh").read_text()
        functions = source[source.index("pid_matches() {"):source.index("interval_for()")]
        p = self.fixture_process(self.foreign)
        command = 'PROJECT_DIR="$1"; SCRIPT_DIR="$2";\n' + functions + '\npid_matches "$3" sysmetrics'
        r = subprocess.run(["bash", "-c", command, "fixture", str(self.root), str(ROOT / "scripts"), str(p.pid)])
        self.assertNotEqual(r.returncode, 0)

    def test_inverter_legacy_pid_matches_the_launcher(self):
        (self.root / ".inverter.pid").write_text("123\n")
        with patch.object(supervisor, "PROJECT_DIR", self.root), \
             patch.object(supervisor, "REGISTRY_PATH", self.root / "missing.json"):
            self.assertEqual(supervisor.resolve_pid("inverter"), (123, "legacy"))

    def test_start_failure_is_not_masked_by_second_daemon_success(self):
        source = (ROOT / "scripts/start-daemons.sh").read_text()
        tail = source[source.index("# ── Ensure both daemons"):]
        r = subprocess.run(["bash", "-c", 'ensure_daemon() { [ "$1" != sysmetrics ]; };\n' + tail])
        self.assertEqual(r.returncode, 1)

    def test_resync_registry_failure_propagates(self):
        source = (ROOT / "scripts/start-daemons.sh").read_text()
        body = source[source.index("ensure_daemon() {"):source.index("# ── Daemon launchers")]
        stubs = '''live_pids() { echo 123; }
heartbeat_fresh() { return 0; }
registry_pid() { echo 99; }
interval_for() { echo 30; }
update_registry() { return 17; }
'''
        r = subprocess.run(["bash", "-c", 'PROJECT_DIR="$1";\n' + stubs + body +
                            '\nensure_daemon sysmetrics unused', "fixture", str(self.root)],
                           capture_output=True, text=True)
        self.assertNotEqual(r.returncode, 0)
        self.assertNotIn("re-synced", r.stdout)

    def test_failed_kill_preserves_records_and_reports_failure(self):
        import signal
        def fail_kill(pid, sig):
            if sig == signal.SIGKILL:
                raise PermissionError("fixture refusal")
        with patch.object(supervisor, "resolve_pid", return_value=(123, "fixture")), \
             patch.object(supervisor, "pid_alive", return_value=True), \
             patch.object(supervisor, "pid_matches_daemon", return_value=True), \
             patch.object(supervisor, "_clear_sentinels") as clear, \
             patch.object(supervisor.os, "kill", side_effect=fail_kill):
            ok, message = supervisor.stop_daemon("sysmetrics", signal_grace_s=0)
        self.assertFalse(ok)
        self.assertIn("SIGKILL failed", message)
        clear.assert_not_called()

    def test_unknown_daemon_cannot_pass_status(self):
        with contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as exc:
            supervisor.main(["status", "not-a-daemon", "--json"])
        self.assertEqual(exc.exception.code, 2)

    def test_producer_also_rejects_foreign_sysmetrics_process(self):
        source = ast.parse((ROOT / "scripts/emit-sysmetrics.py").read_text())
        fn = next(n for n in source.body if isinstance(n, ast.FunctionDef) and n.name == "pid_is_our_daemon")
        namespace = dict(matches_daemon=matches_daemon, PROJECT_DIR=str(self.root), Path=Path)
        exec(compile(ast.Module(body=[fn], type_ignores=[]), "producer_identity", "exec"), namespace)
        process = self.fixture_process(self.foreign)
        self.assertFalse(namespace["pid_is_our_daemon"](process.pid))

    def test_missing_daemon_can_restart_and_waits_for_launcher(self):
        with patch.object(supervisor, "resolve_pid", return_value=(None, "none")), \
             patch.object(supervisor, "stop_daemon") as stop, \
             patch.object(supervisor.subprocess, "run", return_value=subprocess.CompletedProcess([], 0, "", "")) as run, \
             patch.object(supervisor, "daemon_status", return_value={"status": "alive"}):
            self.assertTrue(supervisor.restart_daemon("inverter")[0])
        stop.assert_not_called()
        self.assertEqual(run.call_args.kwargs["timeout"], 45)

    def test_restart_hook_failure_and_stale_status_remain_failures(self):
        for rc, status in ((17, "alive"), (0, "stale")):
            with patch.object(supervisor, "resolve_pid", return_value=(None, "none")), \
                 patch.object(supervisor.subprocess, "run", return_value=subprocess.CompletedProcess([], rc, "", "fixture")), \
                 patch.object(supervisor, "daemon_status", return_value={"status": status}):
                self.assertFalse(supervisor.restart_daemon("inverter")[0])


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
