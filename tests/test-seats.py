#!/usr/bin/env python3
"""scripts/seats.py reports every checkout's state and changes nothing.

Builds a throwaway repository with a primary checkout and two linked
worktrees, starts a stand-in lifecycle process inside two of them, and checks
the JSON report: branch, distance from origin/main, uncommitted count,
session number, newest journal and its author, running processes, and the
warnings for a dirty primary checkout and a session number held by two busy
checkouts. The repository must be byte-identical afterwards.
"""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]
SEATS = ROOT / "scripts/seats.py"


def git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), "-c", "commit.gpgsign=false",
                           "-c", "core.hooksPath=/dev/null", *args],
                          check=True, capture_output=True, text=True).stdout.strip()


class SeatsReport(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="physproof-seats-")
        base = Path(self.tmp.name)
        origin = base / "origin.git"
        self.repo = base / "main"
        subprocess.run(["git", "init", "-q", "--bare", str(origin)], check=True)
        subprocess.run(["git", "init", "-q", "-b", "main", str(self.repo)], check=True)
        git(self.repo, "config", "user.email", "test@example.invalid")
        git(self.repo, "config", "user.name", "test")
        (self.repo / "JOURNAL").mkdir()
        (self.repo / "JOURNAL/session-004.md").write_text("# Session 4\n\nAuthor: Claude Fable\n")
        (self.repo / "scripts").mkdir()
        shutil.copy(SEATS, self.repo / "scripts/seats.py")
        git(self.repo, "add", ".")
        git(self.repo, "commit", "-q", "-m", "base")
        git(self.repo, "remote", "add", "origin", str(origin))
        git(self.repo, "push", "-q", "origin", "main")
        git(self.repo, "fetch", "-q", "origin")
        self.codex = base / "codex-wt"
        self.claude = self.repo / ".claude/worktrees/thread"
        git(self.repo, "worktree", "add", "-q", "-b", "codex/task", str(self.codex), "main")
        git(self.repo, "worktree", "add", "-q", "-b", "claude/thread", str(self.claude), "main")
        (self.codex / "JOURNAL/session-005.md").write_text(
            "# Session 5\n\nAuthor: Codex · investigation `x`.\n")
        (self.codex / "notes.md").write_text("uncommitted\n")
        (self.claude / "f.txt").write_text("x\n")
        git(self.claude, "add", "f.txt")
        git(self.claude, "commit", "-q", "-m", "thread work")
        (self.repo / "dirty.txt").write_text("someone else's file\n")
        for path in (self.repo, self.codex, self.claude):
            (path / ".session-number").write_text("5\n")
        self.procs = []
        for path in (self.repo, self.claude):
            script = path / "lake-build.sh"
            script.write_text("sleep 30\n")
            self.procs.append(subprocess.Popen(["bash", "lake-build.sh"], cwd=path))
        time.sleep(0.3)

    def tearDown(self):
        for p in self.procs:
            p.kill()
            p.wait()
        self.tmp.cleanup()

    def snapshot(self):
        return {path: git(path, "status", "--porcelain") + git(path, "rev-parse", "HEAD")
                for path in (self.repo, self.codex, self.claude)}

    def test_report(self):
        before = self.snapshot()
        result = subprocess.run([sys.executable, "scripts/seats.py", "--json"], cwd=self.repo,
                                capture_output=True, text=True, timeout=60)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(before, self.snapshot(), "seats.py must not change any checkout")
        report = json.loads(result.stdout)
        rows = {Path(r["path"]).resolve(): r for r in report["checkouts"]}
        primary = rows[self.repo.resolve()]
        codex = rows[self.codex.resolve()]
        claude = rows[self.claude.resolve()]
        self.assertTrue(primary["primary"])
        self.assertFalse(codex["primary"])
        self.assertEqual(codex["branch"], "codex/task")
        self.assertEqual((claude["behind"], claude["ahead"]), (0, 1))
        self.assertEqual(codex["newest_journal"], 5)
        self.assertEqual(codex["journal_author"], "Codex")
        self.assertEqual(primary["journal_author"], "Claude Fable")
        self.assertGreaterEqual(codex["uncommitted"], 2)
        self.assertTrue(any("lake-build.sh" in p["cmd"] for p in primary["processes"]))
        self.assertTrue(any("lake-build.sh" in p["cmd"] for p in claude["processes"]))
        self.assertEqual(codex["processes"], [])
        warnings = " | ".join(report["warnings"])
        self.assertIn("primary checkout has", warnings)
        self.assertIn("session 5 is claimed by 2 busy checkouts", warnings)

    def test_text_output_runs(self):
        result = subprocess.run([sys.executable, "scripts/seats.py", "--all"], cwd=self.claude,
                                capture_output=True, text=True, timeout=60)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("[primary]", result.stdout)
        self.assertIn("codex/task", result.stdout)


if __name__ == "__main__":
    unittest.main()
