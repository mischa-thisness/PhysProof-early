#!/usr/bin/env python3
"""Regression tests for scripts/heavy-job-guard.sh."""

import ast
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import tempfile
import time
import unittest

REPO = Path(__file__).resolve().parents[1]
SCRIPT = REPO / "scripts/heavy-job-guard.sh"


def extract_reap_function():
    text = SCRIPT.read_text()
    body = text.split("\"$@\" <<'PY'\n", 1)[1].rsplit("\nPY", 1)[0]
    tree = ast.parse(body)
    node = next(
        n for n in tree.body
        if isinstance(n, ast.FunctionDef) and n.name == "reap_available_children"
    )
    ns = {"os": os}
    exec(compile(ast.Module(body=[node], type_ignores=[]), str(SCRIPT), "exec"), ns)
    return ns["reap_available_children"]


class HeavyJobGuardTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="physproof-heavy-job-")
        self.lock_dir = Path(self.temp.name) / "coord"
        self.env = {
            **os.environ,
            "PHYSPROOF_HEAVY_LOCK_DIR": str(self.lock_dir),
            "PHYSPROOF_AGENT": "Gemini 4 Argon (Antigravity worker)",
        }

    def tearDown(self):
        self.temp.cleanup()

    def test_status_free_and_receipt_recorded(self):
        status = subprocess.run(
            ["bash", str(SCRIPT), "--status"],
            env=self.env, text=True, capture_output=True, check=True
        )
        self.assertEqual(json.loads(status.stdout)["state"], "free")

        receipt_path = Path(self.temp.name) / "r1.json"
        res = subprocess.run(
            [
                "bash", str(SCRIPT),
                "--task", "test-task-1",
                "--workers", "4",
                "--timeout", "30",
                "--receipt", str(receipt_path),
                "--", sys.executable, "-c", "import os; assert os.environ['ENVCHECK_WORKERS'] == '4'"
            ],
            env=self.env, text=True, capture_output=True
        )
        self.assertEqual(res.returncode, 0, res.stderr)
        receipt = json.loads(receipt_path.read_text())
        self.assertEqual(receipt["status"], "ok")
        self.assertEqual(receipt["seat"], "gemini")
        self.assertEqual(receipt["task"], "test-task-1")
        self.assertEqual(receipt["configured_workers"], 4)
        self.assertEqual(receipt["workers_mode"], "configured_advisory")
        self.assertIsNone(receipt["actual_workers"])
        self.assertEqual(receipt["timeout_seconds"], 30)
        self.assertFalse(receipt["contended_at_entry"])
        self.assertEqual(receipt["exit_code"], 0)
        self.assertIsNone(receipt["signal"])
        self.assertIsNone(receipt["startup_error"])
        self.assertTrue(receipt["subreaper_enabled"])
        self.assertTrue(receipt["cleanup_complete"])
        self.assertEqual(receipt["residual_pids"], [])

    def test_contention_serializes_and_records_prior_holder(self):
        r1 = Path(self.temp.name) / "holder1.json"
        r2 = Path(self.temp.name) / "holder2.json"
        p1 = subprocess.Popen(
            [
                "bash", str(SCRIPT),
                "--task", "holder-task",
                "--seat", "claude",
                "--workers", "2",
                "--timeout", "10",
                "--receipt", str(r1),
                "--", "sleep", "0.6"
            ],
            env=self.env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True
        )
        try:
            deadline = time.monotonic() + 3.0
            while time.monotonic() < deadline:
                st = subprocess.run(
                    ["bash", str(SCRIPT), "--status"],
                    env=self.env, text=True, capture_output=True, check=True
                )
                data = json.loads(st.stdout)
                if data["state"] == "busy":
                    self.assertEqual(data["holder"]["task"], "holder-task")
                    self.assertEqual(data["holder"]["seat"], "claude")
                    self.assertEqual(data["holder"]["configured_workers"], 2)
                    self.assertEqual(data["holder"]["workers_mode"], "configured_advisory")
                    break
                time.sleep(0.05)
            else:
                self.fail("holder-task did not acquire lock in time")

            res2 = subprocess.run(
                [
                    "bash", str(SCRIPT),
                    "--task", "waiter-task",
                    "--seat", "gemini",
                    "--workers", "3",
                    "--timeout", "10",
                    "--wait-timeout", "5",
                    "--receipt", str(r2),
                    "--", "true"
                ],
                env=self.env, text=True, capture_output=True
            )
            self.assertEqual(res2.returncode, 0, res2.stderr)
        finally:
            p1.communicate(timeout=5)

        rec2 = json.loads(r2.read_text())
        self.assertEqual(rec2["status"], "ok")
        self.assertTrue(rec2["contended_at_entry"])
        self.assertEqual(rec2["prior_holder"]["task"], "holder-task")
        self.assertGreater(rec2["queue_wait_seconds"], 0.05)

    def test_timeout_kills_and_reaps_descendant_process_tree(self):
        marker = Path(self.temp.name) / "timeout-descendant-marker.txt"
        r_timeout = Path(self.temp.name) / "job_timeout.json"
        child_code = (
            "import signal, time; "
            "from pathlib import Path; "
            "signal.signal(signal.SIGTERM, signal.SIG_IGN); "
            "time.sleep(1.8); "
            f"Path({str(marker)!r}).write_text('descendant survived wrapper timeout\\n')"
        )
        parent_code = (
            "import subprocess, sys, time; "
            f"subprocess.Popen([sys.executable, '-c', {child_code!r}]); "
            "time.sleep(8)"
        )
        res_to = subprocess.run(
            [
                "bash", str(SCRIPT),
                "--task", "timeout-descendant-task",
                "--workers", "1",
                "--timeout", "1",
                "--wait-timeout", "1",
                "--receipt", str(r_timeout),
                "--", sys.executable, "-c", parent_code,
            ],
            env=self.env, text=True, capture_output=True
        )
        self.assertEqual(res_to.returncode, 124, res_to.stderr)
        st = subprocess.run(
            ["bash", str(SCRIPT), "--status"],
            env=self.env, text=True, capture_output=True, check=True
        )
        self.assertEqual(json.loads(st.stdout)["state"], "free")
        rec_to = json.loads(r_timeout.read_text())
        self.assertEqual(rec_to["status"], "timeout")
        self.assertTrue(rec_to["timed_out"])
        self.assertEqual(rec_to["exit_code"], 124)
        self.assertTrue(rec_to["cleanup_complete"])
        self.assertEqual(rec_to["residual_pids"], [])

        time.sleep(1.5)
        self.assertFalse(marker.exists(), "Descendant process survived after heavy-job-guard timeout and lock release")

    def test_queued_second_job_has_no_overlap_after_first_job_timeout(self):
        trace_file = Path(self.temp.name) / "overlap-trace.jsonl"
        r1 = Path(self.temp.name) / "job1_timeout.json"
        r2 = Path(self.temp.name) / "job2_after_timeout.json"

        child_code = (
            "import json, signal, time\n"
            "from pathlib import Path\n"
            "signal.signal(signal.SIGTERM, signal.SIG_IGN)\n"
            f"p = Path({str(trace_file)!r})\n"
            "t_end = time.monotonic() + 3.0\n"
            "while time.monotonic() < t_end:\n"
            "    with p.open('a') as f:\n"
            "        f.write(json.dumps({'actor': 'job1_child', 'ts': time.monotonic()}) + '\\n')\n"
            "    time.sleep(0.04)\n"
        )
        parent1_code = (
            "import subprocess, sys, time\n"
            f"subprocess.Popen([sys.executable, '-c', {child_code!r}])\n"
            "time.sleep(6)\n"
        )
        job2_code = (
            "import json, time\n"
            "from pathlib import Path\n"
            f"p = Path({str(trace_file)!r})\n"
            "with p.open('a') as f:\n"
            "    f.write(json.dumps({'actor': 'job2_start', 'ts': time.monotonic()}) + '\\n')\n"
            "time.sleep(0.3)\n"
            "with p.open('a') as f:\n"
            "    f.write(json.dumps({'actor': 'job2_end', 'ts': time.monotonic()}) + '\\n')\n"
        )

        p1 = subprocess.Popen(
            [
                "bash", str(SCRIPT),
                "--task", "job1-timeout",
                "--seat", "codex",
                "--workers", "2",
                "--timeout", "1",
                "--receipt", str(r1),
                "--", sys.executable, "-c", parent1_code,
            ],
            env=self.env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True
        )
        try:
            deadline = time.monotonic() + 3.0
            while time.monotonic() < deadline:
                if trace_file.is_file() and trace_file.read_text().strip():
                    break
                time.sleep(0.03)
            else:
                self.fail("job1_child never started writing trace")

            res2 = subprocess.run(
                [
                    "bash", str(SCRIPT),
                    "--task", "job2-queued",
                    "--seat", "gemini",
                    "--workers", "2",
                    "--timeout", "5",
                    "--wait-timeout", "5",
                    "--receipt", str(r2),
                    "--", sys.executable, "-c", job2_code,
                ],
                env=self.env, text=True, capture_output=True
            )
            self.assertEqual(res2.returncode, 0, res2.stderr)
        finally:
            p1.communicate(timeout=5)

        self.assertEqual(p1.returncode, 124)
        events = [json.loads(line) for line in trace_file.read_text().splitlines() if line.strip()]
        actors = [e["actor"] for e in events]
        self.assertIn("job1_child", actors)
        self.assertIn("job2_start", actors)
        job2_start_idx = actors.index("job2_start")
        job2_start_ts = events[job2_start_idx]["ts"]
        self.assertNotIn("job1_child", actors[job2_start_idx + 1 :])
        for e in events:
            if e["actor"] == "job1_child":
                self.assertLessEqual(e["ts"], job2_start_ts)

    def test_reap_available_children_preserves_nonzero_and_signaled_direct_child_status(self):
        reap_fn = extract_reap_function()

        # 1. Exact scheduling interleaving control: child exits 37 into zombie state,
        # then reap_available_children(None) and reap_available_children(proc) are called.
        for pass_proc in (False, True):
            read_fd, write_fd = os.pipe()
            proc = subprocess.Popen(
                [sys.executable, "-c", f"import os; os.read({read_fd}, 1); os._exit(37)"],
                pass_fds=(read_fd,),
            )
            os.close(read_fd)
            self.assertIsNone(proc.poll())
            os.write(write_fd, b"x")
            os.close(write_fd)
            deadline = time.monotonic() + 2.0
            while time.monotonic() < deadline:
                p = Path(f"/proc/{proc.pid}/stat")
                if p.exists() and p.read_text().rsplit(")", 1)[1].split()[0] == "Z":
                    break
                time.sleep(0.001)
            ret = reap_fn(proc if pass_proc else None)
            after = proc.poll()
            if pass_proc:
                self.assertEqual(ret, 37)
            self.assertEqual(after, 37)

        # 2. End-to-end nonzero exit (37) and signal exit (SIGABRT -> 134)
        r_37 = Path(self.temp.name) / "exit37.json"
        res_37 = subprocess.run(
            [
                "bash", str(SCRIPT),
                "--task", "exit37-task",
                "--workers", "1",
                "--timeout", "10",
                "--receipt", str(r_37),
                "--", sys.executable, "-c", "import os; os._exit(37)"
            ],
            env=self.env, text=True, capture_output=True
        )
        self.assertEqual(res_37.returncode, 37)
        rec_37 = json.loads(r_37.read_text())
        self.assertEqual(rec_37["status"], "failed")
        self.assertEqual(rec_37["exit_code"], 37)

        r_abrt = Path(self.temp.name) / "sigabrt.json"
        res_abrt = subprocess.run(
            [
                "bash", str(SCRIPT),
                "--task", "sigabrt-task",
                "--workers", "1",
                "--timeout", "10",
                "--receipt", str(r_abrt),
                "--", sys.executable, "-c", "import os, signal; os.kill(os.getpid(), signal.SIGABRT)"
            ],
            env=self.env, text=True, capture_output=True
        )
        expected_code = 128 + int(signal.SIGABRT)
        self.assertEqual(res_abrt.returncode, expected_code)
        rec_abrt = json.loads(r_abrt.read_text())
        self.assertEqual(rec_abrt["status"], "interrupted")
        self.assertEqual(rec_abrt["signal"], "SIGABRT")
        self.assertEqual(rec_abrt["exit_code"], expected_code)

    def test_residual_descendant_reporting_and_budget_gating(self):
        self.lock_dir.mkdir(parents=True, exist_ok=True)
        holder_file = self.lock_dir / "heavy-job.holder.json"
        sleeper = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(10)"])
        try:
            holder_file.write_text(json.dumps({
                "pid": 999999,
                "job_pgid": sleeper.pid,
                "seat": "codex",
                "task": "prior-residual-task",
                "state": "residual_descendants",
                "residual_pids": [sleeper.pid],
            }) + "\n")

            # --status must report busy_residual, never free, while sleeper is alive
            st = subprocess.run(
                ["bash", str(SCRIPT), "--status"],
                env=self.env, text=True, capture_output=True, check=True
            )
            st_data = json.loads(st.stdout)
            self.assertEqual(st_data["state"], "busy_residual")
            self.assertIn(sleeper.pid, st_data["holder"]["residual_pids"])

            # A queued job with wait-timeout 1 must block and exit 125 rather than reusing budget
            r_blocked = Path(self.temp.name) / "blocked_by_residual.json"
            res_blocked = subprocess.run(
                [
                    "bash", str(SCRIPT),
                    "--task", "blocked-task",
                    "--workers", "1",
                    "--timeout", "5",
                    "--wait-timeout", "1",
                    "--receipt", str(r_blocked),
                    "--", "true"
                ],
                env=self.env, text=True, capture_output=True
            )
            self.assertEqual(res_blocked.returncode, 125)
            rec_blocked = json.loads(r_blocked.read_text())
            self.assertEqual(rec_blocked["status"], "queue_timeout")
            self.assertTrue(rec_blocked["contended_at_entry"])

            # Terminate the residual process and verify --status becomes free
            sleeper.terminate()
            sleeper.wait(timeout=3)
            st_after = subprocess.run(
                ["bash", str(SCRIPT), "--status"],
                env=self.env, text=True, capture_output=True, check=True
            )
            self.assertEqual(json.loads(st_after.stdout)["state"], "free")
        finally:
            if sleeper.poll() is None:
                sleeper.kill()
                sleeper.wait()

    def test_signal_interruption_and_startup_failure_and_invalid_workers(self):
        # 1. Startup failure (ENOENT -> 127, status: startup_failed)
        r_missing = Path(self.temp.name) / "startup_failed.json"
        res_missing = subprocess.run(
            [
                "bash", str(SCRIPT),
                "--task", "missing-cmd-task",
                "--workers", "1",
                "--timeout", "5",
                "--receipt", str(r_missing),
                "--", "/nonexistent/physproof/binary-does-not-exist"
            ],
            env=self.env, text=True, capture_output=True
        )
        self.assertEqual(res_missing.returncode, 127)
        rec_missing = json.loads(r_missing.read_text())
        self.assertEqual(rec_missing["status"], "startup_failed")
        self.assertEqual(rec_missing["exit_code"], 127)
        self.assertIsNotNone(rec_missing["startup_error"])

        # 2. Signal interruption (SIGTERM -> 143, status: interrupted, child tree killed)
        marker_sig = Path(self.temp.name) / "sig-descendant-marker.txt"
        r_sig = Path(self.temp.name) / "interrupted.json"
        child_sig_code = (
            "import signal, time; "
            "from pathlib import Path; "
            "signal.signal(signal.SIGTERM, signal.SIG_IGN); "
            "time.sleep(1.2); "
            f"Path({str(marker_sig)!r}).write_text('survived sigterm\\n')"
        )
        parent_sig_code = (
            "import subprocess, sys, time; "
            f"subprocess.Popen([sys.executable, '-c', {child_sig_code!r}]); "
            "time.sleep(10)"
        )
        p_sig = subprocess.Popen(
            [
                "bash", str(SCRIPT),
                "--task", "sigterm-task",
                "--workers", "1",
                "--timeout", "10",
                "--receipt", str(r_sig),
                "--", sys.executable, "-c", parent_sig_code,
            ],
            env=self.env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True
        )
        try:
            deadline = time.monotonic() + 3.0
            while time.monotonic() < deadline:
                st = subprocess.run(
                    ["bash", str(SCRIPT), "--status"],
                    env=self.env, text=True, capture_output=True, check=True
                )
                if json.loads(st.stdout)["state"] == "busy":
                    break
                time.sleep(0.04)
            else:
                self.fail("sigterm-task did not acquire lock")
            time.sleep(0.1)
            p_sig.send_signal(signal.SIGTERM)
            p_sig.communicate(timeout=5)
        finally:
            if p_sig.poll() is None:
                p_sig.kill()

        self.assertEqual(p_sig.returncode, 143)
        rec_sig = json.loads(r_sig.read_text())
        self.assertEqual(rec_sig["status"], "interrupted")
        self.assertEqual(rec_sig["signal"], "SIGTERM")
        self.assertEqual(rec_sig["exit_code"], 143)
        time.sleep(1.3)
        self.assertFalse(marker_sig.exists(), "Descendant survived wrapper SIGTERM")

        # 3. Invalid workers
        for bad_w in ["0", "-1", "65", "abc"]:
            bad = subprocess.run(
                ["bash", str(SCRIPT), "--task", "t", "--workers", bad_w, "--", "true"],
                env=self.env, text=True, capture_output=True
            )
            self.assertEqual(bad.returncode, 2)


if __name__ == "__main__":
    unittest.main()
