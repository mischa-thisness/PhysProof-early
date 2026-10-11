#!/usr/bin/env python3
"""The SessionStart prune keeps any worktree that still holds unique work.

.claude/hooks/prune-worktrees.sh runs at every Claude session start and,
through .codex/hooks.json, at every Codex session start. Before 2026-10-11 it
removed every .claude/worktrees/* entry whose folder mtime was over 24 hours
old with `git worktree remove --force`, falling back to `rm -rf`. Remote
Control threads now live in those folders and can wait that long for an
answer with their work uncommitted. These tests build throwaway worktrees of
each kind, age them, run the worker pass and check what survives.
"""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]
HOOK = ROOT / ".claude/hooks/prune-worktrees.sh"
TWO_DAYS = 2 * 24 * 3600


def git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), "-c", "commit.gpgsign=false",
                           "-c", "core.hooksPath=/dev/null", *args],
                          check=True, capture_output=True, text=True).stdout.strip()


class PruneSafety(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="physproof-prune-")
        base = Path(self.tmp.name)
        self.origin = base / "origin.git"
        self.repo = base / "repo"
        subprocess.run(["git", "init", "-q", "--bare", str(self.origin)], check=True)
        subprocess.run(["git", "init", "-q", "-b", "main", str(self.repo)], check=True)
        git(self.repo, "config", "user.email", "test@example.invalid")
        git(self.repo, "config", "user.name", "test")
        (self.repo / ".gitignore").write_text(".claude/\n.lake/\n")
        (self.repo / "f").write_text("base\n")
        git(self.repo, "add", ".gitignore", "f")
        git(self.repo, "commit", "-q", "-m", "base")
        git(self.repo, "remote", "add", "origin", str(self.origin))
        git(self.repo, "push", "-q", "origin", "main")
        hooks = self.repo / ".claude/hooks"
        hooks.mkdir(parents=True)
        shutil.copy(HOOK, hooks / "prune-worktrees.sh")

        self.wt = {}
        for name in ("clean", "dirty", "untracked", "unpushed", "pushed", "locked"):
            path = self.repo / ".claude/worktrees" / name
            git(self.repo, "worktree", "add", "-q", "-b", f"claude/{name}", str(path), "main")
            self.wt[name] = path
        (self.wt["clean"] / ".lake").mkdir()            # ignored build output
        (self.wt["clean"] / ".lake/x.olean").write_text("o")
        (self.wt["dirty"] / "f").write_text("edited, not committed\n")
        (self.wt["untracked"] / "notes.md").write_text("new, not added\n")
        for name in ("unpushed", "pushed"):
            (self.wt[name] / "f").write_text(f"{name} commit\n")
            git(self.wt[name], "commit", "-q", "-am", name)
        git(self.wt["pushed"], "push", "-q", "origin", "claude/pushed")
        git(self.repo, "worktree", "lock", "--reason", "agent", str(self.wt["locked"]))

        # An agent branch with unmerged commits and no worktree any more.
        git(self.repo, "branch", "worktree-agent-orphan", "main")
        orphan_wt = self.repo.parent / "orphan-wt"
        git(self.repo, "worktree", "add", "-q", str(orphan_wt), "worktree-agent-orphan")
        (orphan_wt / "f").write_text("agent work\n")
        git(orphan_wt, "commit", "-q", "-am", "agent")
        git(self.repo, "worktree", "remove", str(orphan_wt))
        # And one that was merged.
        git(self.repo, "branch", "worktree-agent-merged", "main")

        old = time.time() - TWO_DAYS
        for path in self.wt.values():
            os.utime(path, (old, old))

    def tearDown(self):
        self.tmp.cleanup()

    def run_worker(self):
        env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        result = subprocess.run(["bash", str(self.repo / ".claude/hooks/prune-worktrees.sh"),
                                 "--worker"], cwd=self.repo, env=env,
                                capture_output=True, text=True, timeout=120)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        return (self.repo / ".claude/worktree-prune.log").read_text()

    def test_only_clean_pushed_worktrees_are_removed(self):
        log = self.run_worker()
        self.assertFalse(self.wt["clean"].exists(), log)
        self.assertFalse(self.wt["pushed"].exists(), log)
        for name in ("dirty", "untracked", "unpushed", "locked"):
            with self.subTest(kept=name):
                self.assertTrue(self.wt[name].is_dir(), log)
                self.assertIn(f"keeping worktree", log)
        self.assertEqual((self.wt["dirty"] / "f").read_text(), "edited, not committed\n")
        self.assertTrue((self.wt["untracked"] / "notes.md").exists())
        self.assertIn("unpushed commit", (self.wt["unpushed"] / "f").read_text())

    def test_unmerged_agent_branch_survives(self):
        log = self.run_worker()
        branches = git(self.repo, "branch", "--list", "worktree-agent-*")
        self.assertIn("worktree-agent-orphan", branches, log)
        self.assertNotIn("worktree-agent-merged", branches, log)

    def test_fresh_worktrees_are_not_touched(self):
        now = time.time()
        os.utime(self.wt["clean"], (now, now))
        self.run_worker()
        self.assertTrue(self.wt["clean"].is_dir())


if __name__ == "__main__":
    unittest.main()
