#!/usr/bin/env python3
"""scripts/seats.py reports every checkout's state and changes nothing.

Builds a throwaway repository with a primary checkout and two linked
worktrees, starts stand-in lifecycle and agent processes, and checks the JSON
report: branch, distance from origin/main, uncommitted count, session claims,
newest journal and its author, agents found through process ancestry (the
Codex app server runs in $HOME; only its children run in the checkout),
running scripts, missing-folder states, fetch failures, and that every
checkout's index is byte-identical afterwards.
"""
import hashlib
import importlib.util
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
        (self.repo / ".session-number").write_text("4\n")
        (self.repo / "tracked.txt").write_text("t\n")
        (self.repo / "scripts").mkdir()
        shutil.copy(SEATS, self.repo / "scripts/seats.py")
        git(self.repo, "add", ".")
        git(self.repo, "commit", "-q", "-m", "base")
        git(self.repo, "remote", "add", "origin", str(origin))
        git(self.repo, "push", "-q", "origin", "main")
        git(self.repo, "fetch", "-q", "origin")
        self.codex = base / "codex-wt"
        self.claude = self.repo / ".claude/worktrees/thread"
        self.gone = self.repo / ".claude/worktrees/gone"
        git(self.repo, "worktree", "add", "-q", "-b", "codex/task", str(self.codex), "main")
        git(self.repo, "worktree", "add", "-q", "-b", "claude/thread", str(self.claude), "main")
        git(self.repo, "worktree", "add", "-q", "-b", "gone", str(self.gone), "main")
        git(self.repo, "worktree", "lock", "--reason", "agent", str(self.gone))
        shutil.rmtree(self.gone)
        (self.codex / "JOURNAL/session-005.md").write_text(
            "# Session 5\n\nAuthor: Codex · investigation `x`.\n")
        (self.codex / "notes.md").write_text("uncommitted\n")
        (self.claude / "f.txt").write_text("x\n")
        git(self.claude, "add", "f.txt")
        git(self.claude, "commit", "-q", "-m", "thread work")
        (self.repo / "dirty.txt").write_text("someone else's file\n")
        # Two checkouts claim session 5; the thread keeps the committed 4.
        for path in (self.repo, self.codex):
            (path / ".session-number").write_text("5\n")
        # Stand-ins: a lifecycle script in two checkouts, and a "codex" agent
        # whose shell child works in the Codex worktree while it does not.
        bin_dir = base / "bin"
        bin_dir.mkdir()
        (bin_dir / "codex").write_text('#!/bin/bash\ncd "$1" && sleep 30\n')
        (bin_dir / "codex").chmod(0o755)
        self.procs = []
        for path in (self.repo, self.claude):
            (path / "lake-build.sh").write_text("sleep 30\n")
            self.procs.append(subprocess.Popen(["bash", "lake-build.sh"], cwd=path))
        self.procs.append(subprocess.Popen([str(bin_dir / "codex"), str(self.codex)], cwd=base))
        # A process that only mentions .lake in its arguments is not a build.
        self.procs.append(subprocess.Popen(["sleep", "30", ".lake"], cwd=self.claude))
        # Make the indexes stat-dirty: a plain `git status` would rewrite them.
        time.sleep(1.1)
        for path in (self.repo, self.claude):
            os.utime(path / "tracked.txt")
        time.sleep(0.3)

    def tearDown(self):
        for p in self.procs:
            p.kill()
            p.wait()
        self.tmp.cleanup()

    def index_state(self):
        out = {}
        for path in (self.repo, self.codex, self.claude):
            index = Path(git(path, "rev-parse", "--path-format=absolute", "--git-path", "index"))
            out[str(path)] = (hashlib.sha256(index.read_bytes()).hexdigest(), index.stat().st_mtime_ns)
        return out

    def run_seats(self, *args, cwd=None):
        return subprocess.run([sys.executable, "scripts/seats.py", *args], cwd=cwd or self.repo,
                              capture_output=True, text=True, timeout=120)

    def test_report(self):
        before = self.index_state()
        result = self.run_seats("--json")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(before, self.index_state(), "seats.py must not rewrite any index")
        report = json.loads(result.stdout)
        rows = {Path(r["path"]).resolve(): r for r in report["checkouts"]}
        primary, codex, claude = (rows[p.resolve()] for p in (self.repo, self.codex, self.claude))
        gone = rows[self.gone.resolve()] if self.gone.resolve() in rows else rows[self.gone]
        self.assertTrue(primary["primary"])
        self.assertFalse(codex["primary"])
        self.assertEqual(codex["branch"], "codex/task")
        self.assertEqual((claude["behind"], claude["ahead"]), (0, 1))
        self.assertEqual(codex["newest_journal"], 5)
        self.assertEqual(codex["journal_author"], "Codex")
        self.assertEqual(primary["journal_author"], "Claude Fable")
        self.assertGreaterEqual(codex["uncommitted"], 2)
        self.assertTrue(codex["session_claimed"])
        self.assertFalse(claude["session_claimed"])
        self.assertEqual(codex["agents"], ["Codex"])
        self.assertTrue(any("lake-build.sh" in p["cmd"] for p in primary["processes"]))
        self.assertTrue(any("lake-build.sh" in p["cmd"] for p in claude["processes"]))
        self.assertFalse(any(".lake" in p["cmd"] and "lake-build" not in p["cmd"]
                             for p in claude["processes"]), "an argument naming .lake is not a build")
        self.assertTrue(gone["missing"] and gone["locked"])
        warnings = " | ".join(report["warnings"])
        self.assertIn("primary checkout has", warnings)
        self.assertIn("session 5 is claimed in 2 checkouts", warnings)
        self.assertNotIn("session 4", warnings)

    def test_failed_fetch_is_reported_not_raised(self):
        git(self.repo, "remote", "set-url", "origin", str(Path(self.tmp.name) / "no-such-remote.git"))
        result = self.run_seats("--fetch", "--json")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("origin", json.loads(result.stdout).get("fetch_errors", {}))

    def test_unknown_live_revision_is_not_called_off_main(self):
        spec = importlib.util.spec_from_file_location("seats", SEATS)
        seats = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(seats)
        self.assertIsNone(seats.on_origin_main(str(self.repo), "0123456789abcdef0123456789abcdef01234567"))
        self.assertIsNone(seats.on_origin_main(str(self.repo), "unknown"))
        self.assertTrue(seats.on_origin_main(str(self.repo), git(self.repo, "rev-parse", "HEAD")))
        self.assertFalse(seats.on_origin_main(str(self.repo), git(self.claude, "rev-parse", "HEAD")))

    def test_text_output_runs(self):
        result = self.run_seats("--all", cwd=self.claude)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("[primary]", result.stdout)
        self.assertIn("codex/task", result.stdout)
        self.assertIn("folder missing (locked", result.stdout)


if __name__ == "__main__":
    unittest.main()
