#!/usr/bin/env python3
"""Checkout identity controls; only harmless fixture processes are spawned."""
import importlib.util
import ast
import contextlib
import io
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time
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


class LauncherLifetimeTests(unittest.TestCase):
    """Run the actual launcher functions against harmless temporary producers."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name) / "checkout with spaces"
        (self.root / "scripts").mkdir(parents=True)
        self.source = (ROOT / "scripts/start-daemons.sh").read_text()

    def test_missing_setsid_fails_before_daemon_state_changes(self):
        (self.root / "scripts/start-daemons.sh").write_text(self.source)
        (self.root / "scripts/_session-lib.sh").write_text(
            'require_canonical_lifecycle() { echo guard-checked >&2; return "${GUARD_STATUS:-0}"; }\n')
        binary = self.root / "bin"
        binary.mkdir()
        (binary / "dirname").symlink_to(shutil.which("dirname"))
        (self.root / ".sysmetrics.pid").write_text("preserve sysmetrics\n")
        (self.root / ".inverter.pid").write_text("preserve inverter\n")
        before = sorted(str(p.relative_to(self.root)) for p in self.root.rglob("*"))
        for guard_status in (0, 1):
            with self.subTest(guard_status=guard_status):
                result = subprocess.run(
                    ["/bin/bash", str(self.root / "scripts/start-daemons.sh")],
                    cwd=self.root, env={**os.environ, "PATH": str(binary),
                                        "GUARD_STATUS": str(guard_status)},
                    capture_output=True, text=True, timeout=5)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("guard-checked", result.stderr)
                if guard_status == 0:
                    self.assertIn("setsid is required", result.stderr)
                else:
                    self.assertNotIn("setsid is required", result.stderr)
                self.assertEqual(before, sorted(str(p.relative_to(self.root))
                                                for p in self.root.rglob("*")))
                self.assertEqual((self.root / ".sysmetrics.pid").read_text(), "preserve sysmetrics\n")
                self.assertEqual((self.root / ".inverter.pid").read_text(), "preserve inverter\n")

    @unittest.skipUnless(shutil.which("setsid") and Path("/proc").is_dir(),
                         "process-session fixture requires Linux /proc and setsid")
    def test_launcher_children_survive_caller_group_cleanup(self):
        # All scripts, receipts, locks and signals in this test belong to this
        # temporary fixture. No production daemon or global entrypoint runs.
        probe = '''import json, os, pathlib, sys, time
root = pathlib.Path(__file__).resolve().parent.parent
name = sys.argv[1] if pathlib.Path(__file__).name == 'probe.py' else 'sysmetrics'
pid = int(sys.argv[2]) if name == 'inverter' else os.getpid()
proc = pathlib.Path('/proc') / str(pid)
stat = proc.joinpath('stat').read_text().split(') ', 1)[1].split()
fds = {str(n): os.readlink(proc / 'fd' / str(n)) if (proc / 'fd' / str(n)).exists() else None
       for n in (0, 1, 2, 9)}
receipt = dict(pid=pid, pgid=os.getpgid(pid), sid=os.getsid(pid), start_ticks=stat[19], fds=fds)
root.joinpath(name + '.identity.json').write_text(json.dumps(receipt))
if name == 'sysmetrics': root.joinpath('.sysmetrics.pid').write_text(str(pid))
for tick in range(200):
    with root.joinpath(name + '.heartbeats').open('a') as f: f.write(str(tick) + '\\n')
    time.sleep(0.05)
'''
        (self.root / "scripts/probe.py").write_text(probe)
        (self.root / "scripts/emit-sysmetrics.py").write_text(probe)
        (self.root / "scripts/push-inverter.sh").write_text(
            'printf "%s\\n" "$$" > "$PROJECT_DIR/.push-inverter.pid"\n'
            'python3 "$PROJECT_DIR/scripts/probe.py" inverter "$$"\n')
        (self.root / ".env").write_text("HA_URL=fixture-no-network\n")
        body = self.source[self.source.index("start_sysmetrics() {"):
                           self.source.index("# ── Ensure both daemons")]
        wrapper = '''set -uo pipefail
export PROJECT_DIR="$1"
SCRIPT_DIR="$1/scripts"
exec 9>"$PROJECT_DIR/fixture.lock"
flock 9
python3() { if [ "${1:-}" = -c ]; then return 0; else command python3 "$@"; fi; }
sleep() { command sleep 0.05; }
update_registry() { printf '%s\\n' "$2" > "$PROJECT_DIR/$1.registered"; }
pid_matches() { command python3 "$2" --root "$PROJECT_DIR" --pid "$1" --name sysmetrics; }
stop_matching_daemon() { return 1; }
'''
        # Use the real identity helper, with the fixture checkout as its root.
        wrapper = wrapper.replace('command python3 "$2" --root',
                                  'command python3 "$IDENTITY_HELPER" --root')
        wrapper += body + '\nstart_sysmetrics && start_inverter\n'
        child_env = {**os.environ, "IDENTITY_HELPER": str(ROOT / "scripts/_daemon_identity.py")}
        process = subprocess.Popen(["bash", "-c", wrapper, "fixture", str(self.root)],
                                   cwd=self.root, env=child_env, start_new_session=True,
                                   stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        identities = {}
        try:
            stdout, stderr = process.communicate(timeout=5)
            self.assertEqual(process.returncode, 0, stdout + stderr)
            for name in ("sysmetrics", "inverter"):
                identity = json.loads((self.root / f"{name}.identity.json").read_text())
                identities[name] = identity
                self.assertEqual(int((self.root / f"{name}.registered").read_text()), identity["pid"])
                self.assertEqual(identity["pgid"], identity["pid"], name)
                self.assertEqual(identity["sid"], identity["pid"], name)
                self.assertNotEqual(identity["pgid"], process.pid, name)
                self.assertEqual(identity["fds"], {"0": "/dev/null", "1": "/dev/null",
                                                   "2": "/dev/null", "9": None}, name)
                self.assertTrue(matches_daemon(identity["pid"], name, self.root), name)
            self.assertEqual(int((self.root / ".push-inverter.pid").read_text()),
                             identities["inverter"]["pid"])
            # The caller's flock is released while both children still run.
            self.assertEqual(subprocess.run(["flock", "-n", str(self.root / "fixture.lock"),
                                              "true"]).returncode, 0)
            before = {name: (self.root / f"{name}.heartbeats").read_text()
                      for name in identities}
            # Model command-runner cleanup of exactly the group we created.
            # setsid children must remain alive and advance their heartbeats.
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            time.sleep(0.15)
            for name, identity in identities.items():
                stat = Path(f'/proc/{identity["pid"]}/stat').read_text().split(') ', 1)[1].split()
                self.assertEqual(stat[19], identity["start_ticks"], name)
                self.assertNotEqual(stat[0], "Z", name)
                self.assertGreater(len((self.root / f"{name}.heartbeats").read_text()), len(before[name]))
        finally:
            if process.poll() is None:
                process.kill()
                process.communicate(timeout=5)
            # Discover receipts even when an earlier assertion failed. Signal
            # only a known fixture generation, including any probe children.
            groups = {process.pid}
            for name in ("sysmetrics", "inverter"):
                file = self.root / f"{name}.identity.json"
                if not file.exists():
                    continue
                identity = json.loads(file.read_text())
                proc = Path(f'/proc/{identity["pid"]}')
                try:
                    stat = proc.joinpath("stat").read_text().split(') ', 1)[1].split()
                    if stat[19] == identity["start_ticks"] and proc.joinpath("cwd").resolve() == self.root:
                        groups.add(identity["pgid"])
                except FileNotFoundError:
                    pass
            for group in groups:
                try:
                    os.killpg(group, signal.SIGKILL)
                except ProcessLookupError:
                    pass


if __name__ == "__main__":
    unittest.main()
