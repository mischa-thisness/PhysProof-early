#!/usr/bin/env python3
"""Exercise competing real processes/worktrees, recovery and source handoffs."""
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts/coordination.py"
spec = importlib.util.spec_from_file_location("coordination", SCRIPT)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)


class Ownership(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="physproof-coordination-unit-")
        self.root = Path(self.temp.name) / "repo"
        self.root.mkdir()
        self.run_git("init", "-b", "main")
        self.run_git("config", "user.name", "Fixture")
        self.run_git("config", "user.email", "fixture@example.invalid")
        self.run_git("config", "commit.gpgsign", "false")
        (self.root / "seed").write_text("seed\n")
        self.run_git("add", "seed")
        self.run_git("commit", "-qm", "seed")
        self.other = Path(self.temp.name) / "other"
        self.run_git("worktree", "add", "-b", "handoff/fixture/other", str(self.other))
        self.a, self.b = c.Registry(self.root), c.Registry(self.other)

    def tearDown(self):
        self.temp.cleanup()

    def run_git(self, *args):
        return c.git(self.root, *args)

    def claim(self, registry=None, task="one", path="proof/A.lean", ttl=1800):
        return (registry or self.a).claim(task, "Codex", [path], ttl=ttl)

    def test_shared_scope_and_directory_collision(self):
        self.claim(path="proof")
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, "two", "proof/B.lean")
        self.claim(self.b, "three", "proofs/B.lean")
        self.assertEqual(len(self.a.status()["tasks"]), 2)

    def test_eight_processes_have_one_winner(self):
        ps = [subprocess.Popen([sys.executable, str(SCRIPT), "--root", str(self.root if i % 2 else self.other),
                                "claim", "--task", f"race-{i}", "--owner", f"worker-{i}",
                                "--scope", "same.lean"], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
              for i in range(8)]
        results = [p.communicate(timeout=15) for p in ps]
        self.assertEqual(sum(p.returncode == 0 for p in ps), 1, results)
        self.assertEqual(len(self.a.status()["tasks"]), 1)

    def test_expiry_does_not_reassign_or_destroy(self):
        r = self.claim(ttl=1)
        with self.a.transaction() as db:
            db["tasks"]["one"]["expires_at"] = time.time() - 1
        with self.assertRaises(c.CoordinationError):
            self.a.operation("check", "one", r["token"])
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, "takeover")
        self.a.operation("renew", "one", r["token"])
        self.assertTrue(self.a.operation("check", "one", r["token"])["valid"])
        self.assertTrue(self.root.is_dir())

    def test_handoff_fences_previous_owner_and_requires_pushed_tip(self):
        r = self.claim()
        with self.assertRaises(c.CoordinationError):
            self.a.operation("handoff", "one", r["token"], owner="Claude", worktree=self.other)
        # Local bare origin supplies real remote reachability without network.
        remote = Path(self.temp.name) / "remote.git"
        subprocess.run(["git", "init", "--bare", str(remote)], check=True, capture_output=True)
        self.run_git("remote", "add", "origin", str(remote))
        self.run_git("push", "origin", "main")
        h = self.a.operation("handoff", "one", r["token"], owner="Claude", worktree=self.other)
        self.assertNotEqual(r["token"], h["token"])
        with self.assertRaises(c.CoordinationError):
            self.a.operation("renew", "one", r["token"])
        self.assertTrue(self.b.operation("check", "one", h["token"])["valid"])

    def test_wrong_worktree_cannot_release(self):
        r = self.claim()
        with self.assertRaises(c.CoordinationError):
            self.b.operation("release", "one", r["token"])

    def test_release_retains_history_and_allows_next_owner(self):
        r = self.claim()
        self.a.operation("release", "one", r["token"])
        self.claim(self.b, "two")
        rows = self.a.status()["tasks"]
        self.assertEqual(len(rows), 2)
        self.assertEqual(rows[0]["history"][-1]["action"], "release")
        self.assertNotIn("token", rows[0])

    def test_corruption_fails_closed(self):
        self.claim()
        p = self.a.directory / "registry.json"
        p.write_text("broken\n")
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, "two", "different.lean")
        self.assertEqual(p.read_text(), "broken\n")

    def test_path_escape_alias_and_integrator_paths_refused(self):
        (self.root / "alias").symlink_to(self.other, target_is_directory=True)
        for path in ("../escape", "/absolute", ".", ".git/config", "*.lean", "alias/a", "PhysProof.lean", ".sorry-db"):
            with self.subTest(path=path), self.assertRaises(c.CoordinationError):
                self.claim(path=path)

    def test_dirty_submission_refused_and_evidence_hashed(self):
        r = self.claim(path="new.lean")
        (self.root / "new.lean").write_text("theorem checked : 1 = 1 := rfl\n")
        (self.root / "receipt.txt").write_text("local validation\n")
        with self.assertRaises(c.CoordinationError):
            self.a.operation("submit", "one", r["token"], evidence=["receipt.txt"])
        self.run_git("add", "new.lean")
        self.run_git("commit", "-qm", "proof")
        out = self.a.operation("submit", "one", r["token"], evidence=["receipt.txt"])
        self.assertEqual(out["head"], self.run_git("rev-parse", "HEAD"))
        self.assertEqual(out["state"], "submitted")
        self.assertEqual(len(out["evidence"][0]["sha256"]), 64)
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, "two", "new.lean")

    def test_dependency_and_base_validation(self):
        with self.assertRaises(c.CoordinationError):
            self.a.claim("one", "Codex", ["a"], dependencies=["unknown"])
        self.claim()
        self.b.claim("two", "Claude", ["b"], dependencies=["one"])
        self.run_git("commit", "--allow-empty", "-qm", "advance")
        with self.assertRaises(c.CoordinationError):
            self.a.claim("three", "Codex", ["c"], base="HEAD~1")


if __name__ == "__main__":
    unittest.main()
