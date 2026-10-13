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


if __name__ == "__main__":
    unittest.main()
