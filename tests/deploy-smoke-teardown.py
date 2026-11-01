#!/usr/bin/env python3
"""Run the shipped pre-deploy Worker startup test with a stub wrangler and curl.

The deploy runs under `set -euo pipefail`. The startup test once aborted with
curl's exit code and no FAIL line when /argon.js did not answer, its teardown
aborted when wrangler had already exited or died on SIGTERM, and nothing
stopped wrangler dev when the script died mid-test (audit 2026-10-31,
deploy-02). Once teardown no longer aborted, a server already on the smoke port
passed the test in place of a wrangler that could not bind (review 2026-10-31).
The block is cut from deploy-dashboard.sh and run under bash. The stub wrangler
is a process that serves while it is alive; the stub curl answers only while it
is, unless FOREIGN puts another server on the port. No server, network, build
or credentials are involved.
"""
import os
import re
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "scripts/deploy-dashboard.sh").read_text()
BLOCK = SOURCE[SOURCE.index('echo "-> Pre-deploy Worker startup test..."'):
               SOURCE.index("# ── Resolve Cloudflare credentials ──")]

# The wrangler stub notes that it was launched, records its PID, then idles
# until signalled. "term" dies of the default SIGTERM (wait reports 143),
# "graceful" exits 0 on it, "early" exits before it ever serves, as wrangler dev
# does when the port is taken. It lets go of the inherited output pipe, so an
# orphan fails the test instead of holding it open until the timeout.
WRANGLER = """#!%s
import os, signal, sys, time
from pathlib import Path
null = os.open(os.devnull, os.O_WRONLY)
os.dup2(null, 1)
os.dup2(null, 2)
Path(os.environ["WORK"], "launched").write_text("")
mode = os.environ["WRANGLER_MODE"]
if mode == "early":
    sys.exit(1)
if mode == "graceful":
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
Path(os.environ["WORK"], "wrangler.pid").write_text(str(os.getpid()))
time.sleep(60)
""" % sys.executable

# Answers like the Worker while the stub wrangler is alive, refuses (exit 7,
# connection refused) otherwise. FOREIGN puts another server on the port:
# "serving" answers like the Worker from the start, "silent" accepts and never
# answers (exit 28), "after_launch" takes the port once wrangler has been
# launched. DIE_ON_READY kills the deploy shell itself from inside the
# readiness loop.
CURL = r"""#!/bin/bash
url="${@: -1}"
case "${FOREIGN:-}" in
  serving) ;;
  silent) exit 28 ;;
  after_launch) [ -e "$WORK/launched" ] || exit 7 ;;
  *) pid=$(cat "$WORK/wrangler.pid" 2>/dev/null || true)
     if [ -z "$pid" ] || ! kill -0 "$pid" 2>/dev/null; then exit 7; fi ;;
esac
if [ "${DIE_ON_READY:-0}" = 1 ]; then kill -TERM "$PPID"; exit 7; fi
case "$url" in
  */argon.js) [ "${ARGON_JS:-ok}" = ok ] || exit 22; head -c 200000 /dev/zero | tr '\0' x ;;
  */argon) printf '<!DOCTYPE html><title>Argon</title><script src="/argon.js"></script>' ;;
  */atlas) printf '<!DOCTYPE html><title>Atlas</title><script src="/atlas/atlas.0123456789ab.js"></script>' ;;
  *) printf '<!DOCTYPE html><title>PhysProof</title>'; head -c 2000 /dev/zero | tr '\0' x ;;
esac
"""


def alive(pid):
    # ps, not kill -0: a killed child that its new parent has not reaped yet
    # still answers kill -0 as a zombie.
    stat = subprocess.run(["ps", "-o", "stat=", "-p", str(pid)],
                          capture_output=True, text=True).stdout.strip()
    return bool(stat) and not stat.startswith("Z")


class StartupTestTeardown(unittest.TestCase):
    def run_block(self, wrangler="term", **env):
        with tempfile.TemporaryDirectory(prefix="physproof-smoke-teardown-") as tmp:
            work = Path(tmp)
            (work / "project/dashboard").mkdir(parents=True)
            bin_dir = work / "bin"
            bin_dir.mkdir()
            # The readiness loop's half-second polls, shortened to keep the
            # never-started case quick.
            nap = "#!/bin/bash\nexec %s 0.05\n" % shutil.which("sleep")
            for name, body in (("npx", WRANGLER), ("curl", CURL), ("sleep", nap)):
                (bin_dir / name).write_text(body)
                (bin_dir / name).chmod(0o755)
            script = "set -euo pipefail\n" + BLOCK + '\necho "CONTINUED wrangler-pid=[$SMOKE_WRANGLER_PID]"\n'
            result = subprocess.run(
                ["bash", "-c", script],
                env={**os.environ, "PATH": f"{bin_dir}{os.pathsep}{os.environ['PATH']}",
                     "PROJECT_DIR": str(work / "project"), "WORK": str(work),
                     "WRANGLER_MODE": wrangler, "PHYSPROOF_SMOKE_PORT": "18999", **env},
                capture_output=True, text=True, timeout=60)
            self.launched = (work / "launched").exists()
            pid_file = work / "wrangler.pid"
            pid = int(pid_file.read_text()) if pid_file.exists() else None
            orphaned = pid is not None and alive(pid)
            if orphaned:
                os.kill(pid, 15)
        return result, orphaned

    def assert_run(self, result, orphaned, rc, *lines):
        out = result.stdout + result.stderr
        self.assertEqual(result.returncode, rc, out)
        self.assertFalse(orphaned, "wrangler dev was left running\n" + out)
        for line in lines:
            self.assertIn(line, out)
        self.assertEqual("CONTINUED" in result.stdout, rc == 0, out)
        if rc == 0:
            # Reaped and forgotten, so the EXIT trap cannot signal a reused PID.
            self.assertIn("CONTINUED wrangler-pid=[]", result.stdout)

    def test_clean_run_passes_when_wrangler_dies_of_sigterm(self):
        self.assert_run(*self.run_block("term"), 0, "✅ Pre-deploy checks passed")

    def test_clean_run_passes_when_wrangler_exits_zero_on_sigterm(self):
        self.assert_run(*self.run_block("graceful"), 0, "✅ Pre-deploy checks passed")

    def test_failed_argon_bundle_fetch_fails_closed_with_a_fail_line(self):
        self.assert_run(*self.run_block(ARGON_JS="fail"), 1,
                        "❌ FAIL: /argon.js returned 0 bytes",
                        "❌ Pre-deploy smoke test FAILED — aborting deploy")

    def test_failed_argon_bundle_fetch_honours_the_bypass(self):
        self.assert_run(*self.run_block(ARGON_JS="fail", SKIP_PREDEPLOY_SMOKE="1"), 0,
                        "❌ FAIL: /argon.js returned 0 bytes", "SKIP_PREDEPLOY_SMOKE=1 — continuing")

    def test_wrangler_that_never_starts_reaches_the_verdict(self):
        result, orphaned = self.run_block("early")
        self.assert_run(result, orphaned, 1, "❌ FAIL: Worker did not start within 30s",
                        "❌ Pre-deploy smoke test FAILED — aborting deploy")
        # Nothing answered, so the teardown has nothing to blame on another server.
        self.assertNotIn("wrangler dev exited during the test", result.stdout)
        self.assert_run(*self.run_block("early", SKIP_PREDEPLOY_SMOKE="1"), 0,
                        "❌ FAIL: Worker did not start within 30s", "SKIP_PREDEPLOY_SMOKE=1 — continuing")

    def test_a_server_already_on_the_port_fails_before_wrangler_starts(self):
        # Another PhysProof wrangler dev serves the same shell, so every content
        # check would pass against it.
        for foreign, code in (("serving", 0), ("silent", 28)):
            with self.subTest(foreign=foreign):
                self.assert_run(*self.run_block(FOREIGN=foreign), 1,
                                "❌ FAIL: port 18999 is already in use (curl exit %d)" % code,
                                "❌ Pre-deploy smoke test FAILED — aborting deploy")
                self.assertFalse(self.launched, "wrangler dev was started on a port in use")
        self.assert_run(*self.run_block(FOREIGN="serving", SKIP_PREDEPLOY_SMOKE="1"), 0,
                        "❌ FAIL: port 18999 is already in use", "SKIP_PREDEPLOY_SMOKE=1 — continuing")
        self.assertFalse(self.launched)

    def test_a_wrangler_gone_before_teardown_fails_although_something_answered(self):
        # The port was free at the probe; another server took it before wrangler
        # could bind, and answered every check in its place.
        self.assert_run(*self.run_block("early", FOREIGN="after_launch"), 1,
                        "❌ FAIL: wrangler dev exited during the test, so what answered on port 18999"
                        " may not have been this build",
                        "❌ Pre-deploy smoke test FAILED — aborting deploy")
        self.assert_run(*self.run_block("early", FOREIGN="after_launch", SKIP_PREDEPLOY_SMOKE="1"), 0,
                        "❌ FAIL: wrangler dev exited during the test", "SKIP_PREDEPLOY_SMOKE=1 — continuing")

    def test_one_exit_trap_covers_wrangler_and_the_later_temp_files(self):
        # A second `trap ... EXIT` further down would silently drop wrangler.
        traps = [m.start() for m in re.finditer(r"(?m)^\s*trap\s.*\bEXIT\b", SOURCE)]
        self.assertEqual(len(traps), 1, "deploy-dashboard.sh must install exactly one EXIT trap")
        self.assertLess(traps[0], SOURCE.index("npx wrangler dev"))
        with tempfile.TemporaryDirectory(prefix="physproof-smoke-cleanup-") as tmp:
            files = [Path(tmp) / name for name in ("cf-headers", "probe-body")]
            for f in files:
                f.write_text("x")
            cleanup = BLOCK[BLOCK.index("SMOKE_WRANGLER_PID=\"\""):BLOCK.index("trap deploy_cleanup EXIT")]
            result = subprocess.run(
                ["bash", "-c", "set -euo pipefail\n" + cleanup + "trap deploy_cleanup EXIT\n"
                 'CF_HEADERS_FILE="$1"; PROBE_BODY="$2"\n', "_", *map(str, files)],
                capture_output=True, text=True, timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual([f.exists() for f in files], [False, False])

    def test_a_deploy_killed_mid_test_stops_wrangler(self):
        result, orphaned = self.run_block(DIE_ON_READY="1")
        self.assertFalse(orphaned, "wrangler dev outlived the deploy that started it")
        # Killed by the signal (bash re-raises it after the EXIT trap).
        self.assertIn(result.returncode, (-15, 143), result.stdout + result.stderr)
        self.assertNotIn("CONTINUED", result.stdout)


if __name__ == "__main__":
    unittest.main()
