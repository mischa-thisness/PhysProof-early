#!/usr/bin/env python3
"""Regression tests for scripts/heavy-job-guard.sh."""

import json
import os
from pathlib import Path
import subprocess
import tempfile
import time
import unittest

REPO = Path(__file__).resolve().parents[1]
SCRIPT = REPO / "scripts/heavy-job-guard.sh"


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
                "--", "python3", "-c", "import os; assert os.environ['ENVCHECK_WORKERS'] == '4'"
            ],
            env=self.env, text=True, capture_output=True
        )
        self.assertEqual(res.returncode, 0, res.stderr)
        receipt = json.loads(receipt_path.read_text())
        self.assertEqual(receipt["status"], "ok")
        self.assertEqual(receipt["seat"], "gemini")
        self.assertEqual(receipt["task"], "test-task-1")
        self.assertEqual(receipt["workers"], 4)
        self.assertEqual(receipt["timeout_seconds"], 30)
        self.assertFalse(receipt["contended_at_entry"])
        self.assertEqual(receipt["exit_code"], 0)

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

    def test_queue_timeout_and_job_timeout_and_invalid_workers(self):
        r_timeout = Path(self.temp.name) / "job_timeout.json"
        res_to = subprocess.run(
            [
                "bash", str(SCRIPT),
                "--task", "timeout-task",
                "--workers", "1",
                "--timeout", "1",
                "--receipt", str(r_timeout),
                "--", "sleep", "5"
            ],
            env=self.env, text=True, capture_output=True
        )
        self.assertEqual(res_to.returncode, 124)
        rec_to = json.loads(r_timeout.read_text())
        self.assertEqual(rec_to["status"], "timeout")
        self.assertTrue(rec_to["timed_out"])

        for bad_w in ["0", "-1", "65", "abc"]:
            bad = subprocess.run(
                ["bash", str(SCRIPT), "--task", "t", "--workers", bad_w, "--", "true"],
                env=self.env, text=True, capture_output=True
            )
            self.assertEqual(bad.returncode, 2)


if __name__ == "__main__":
    unittest.main()
