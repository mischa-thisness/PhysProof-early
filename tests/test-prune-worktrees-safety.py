#!/usr/bin/env python3
"""The SessionStart prune removes only idle isolation worktrees with no unique work.

.claude/hooks/prune-worktrees.sh runs at every Claude session start and is
wired into .codex/hooks.json. Before 2026-10-11 it removed every
.claude/worktrees/* entry whose folder mtime was over 24 hours old with
`git worktree remove --force`, falling back to `rm -rf`. Remote Control
threads now live in those folders and can wait that long for an answer with
their work uncommitted. These tests build throwaway worktrees of each kind,
age them, run the worker pass and check what survives and why.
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
    KEPT = {
        "agent-dirty": "uncommitted entries",
        "agent-untracked": "uncommitted entries",
        "agent-unpushed": "commits on no remote branch",
        "agent-locked": "locked",
        "agent-ignored-src": "ignored source files",
        "wf_outer-1": "another worktree is nested inside it",
    }

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="physproof-prune-")
        base = Path(self.tmp.name)
        self.origin = base / "origin.git"
        self.repo = base / "repo"
        subprocess.run(["git", "init", "-q", "--bare", str(self.origin)], check=True)
        subprocess.run(["git", "init", "-q", "-b", "main", str(self.repo)], check=True)
        git(self.repo, "config", "user.email", "test@example.invalid")
        git(self.repo, "config", "user.name", "test")
        (self.repo / ".gitignore").write_text(".claude/\n.lake/\n.work/\n")
        (self.repo / "f").write_text("base\n")
        git(self.repo, "add", ".gitignore", "f")
        git(self.repo, "commit", "-q", "-m", "base")
        git(self.repo, "remote", "add", "origin", str(self.origin))
        git(self.repo, "push", "-q", "origin", "main")
        hooks = self.repo / ".claude/hooks"
        hooks.mkdir(parents=True)
        shutil.copy(HOOK, hooks / "prune-worktrees.sh")

        self.wt = {}
        names = ["agent-clean", "wf_pushed-1", "brave-thread-abc123", *self.KEPT]
        for name in names:
            path = self.repo / ".claude/worktrees" / name
            git(self.repo, "worktree", "add", "-q", "-b", f"b/{name}", str(path), "main")
            self.wt[name] = path
        (self.wt["agent-clean"] / ".lake").mkdir()            # ignored build output
        (self.wt["agent-clean"] / ".lake/x.olean").write_text("o")
        (self.wt["agent-dirty"] / "f").write_text("edited, not committed\n")
        (self.wt["agent-untracked"] / "notes.md").write_text("new, not added\n")
        (self.wt["agent-ignored-src"] / ".work").mkdir()
        (self.wt["agent-ignored-src"] / ".work/Probe.lean").write_text("theorem t : True := trivial\n")
        for name in ("agent-unpushed", "wf_pushed-1"):
            (self.wt[name] / "f").write_text(f"{name} commit\n")
            git(self.wt[name], "commit", "-q", "-am", name)
        git(self.wt["wf_pushed-1"], "push", "-q", "origin", "b/wf_pushed-1")
        git(self.repo, "worktree", "lock", "--reason", "agent", str(self.wt["agent-locked"]))
        # A dirty worktree nested inside an old, clean one.
        nested = self.wt["wf_outer-1"] / ".claude/worktrees/inner"
        git(self.repo, "worktree", "add", "-q", "-b", "b/inner", str(nested), "main")
        (nested / "f").write_text("nested work\n")
        self.nested = nested

        # An agent branch with unmerged commits and no worktree any more, one
        # that was merged, and one still checked out in a worktree.
        git(self.repo, "branch", "worktree-agent-orphan", "main")
        orphan_wt = self.repo.parent / "orphan-wt"
        git(self.repo, "worktree", "add", "-q", str(orphan_wt), "worktree-agent-orphan")
        (orphan_wt / "f").write_text("agent work\n")
        git(orphan_wt, "commit", "-q", "-am", "agent")
        git(self.repo, "worktree", "remove", str(orphan_wt))
        git(self.repo, "branch", "worktree-agent-merged", "main")
        self.live_branch_wt = self.repo.parent / "live-agent-wt"
        git(self.repo, "worktree", "add", "-q", "-b", "worktree-agent-live",
            str(self.live_branch_wt), "main")
        self.age_all()

    def age_all(self):
        old = time.time() - TWO_DAYS
        for path in [*self.wt.values(), self.nested]:
            os.utime(path, (old, old))
            gd = Path(git(path, "rev-parse", "--absolute-git-dir"))
            for f in (gd / "index", gd / "HEAD", gd / "logs/HEAD"):
                if f.exists():
                    os.utime(f, (old, old))

    def tearDown(self):
        self.tmp.cleanup()

    def run_worker(self, cwd=None):
        env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        cwd = cwd or self.repo
        result = subprocess.run(["bash", str(cwd / ".claude/hooks/prune-worktrees.sh"), "--worker"],
                                cwd=cwd, env=env, capture_output=True, text=True, timeout=120)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        log = cwd / ".claude/worktree-prune.log"
        return log.read_text() if log.exists() else ""

    def test_only_idle_clean_pushed_isolation_worktrees_are_removed(self):
        log = self.run_worker()
        self.assertFalse(self.wt["agent-clean"].exists(), log)
        self.assertFalse(self.wt["wf_pushed-1"].exists(), log)
        for name, reason in self.KEPT.items():
            with self.subTest(kept=name):
                self.assertTrue(self.wt[name].is_dir(), log)
                line = next((l for l in log.splitlines()
                             if l.endswith(str(self.wt[name])) and "keeping worktree" in l), "")
                self.assertIn(reason, line, log)
        self.assertEqual((self.wt["agent-dirty"] / "f").read_text(), "edited, not committed\n")
        self.assertTrue((self.wt["agent-untracked"] / "notes.md").exists())
        self.assertTrue((self.wt["agent-ignored-src"] / ".work/Probe.lean").exists())
        self.assertEqual((self.nested / "f").read_text(), "nested work\n")
        self.assertIn("unpushed commit", (self.wt["agent-unpushed"] / "f").read_text())

    def test_remote_control_thread_worktrees_are_never_touched(self):
        log = self.run_worker()
        self.assertTrue(self.wt["brave-thread-abc123"].is_dir())
        self.assertNotIn("brave-thread-abc123", log)

    def test_the_sessions_own_checkout_is_kept(self):
        own = self.wt["agent-clean"]
        hooks = own / ".claude/hooks"
        hooks.mkdir(parents=True)
        shutil.copy(HOOK, hooks / "prune-worktrees.sh")
        self.age_all()
        log = self.run_worker(cwd=own)
        self.assertTrue(own.is_dir(), log)
        self.assertIn("this session's own checkout", log)

    def test_recent_git_activity_counts_as_activity(self):
        (self.wt["agent-clean"] / "g").write_text("x\n")
        git(self.wt["agent-clean"], "add", "g")
        git(self.wt["agent-clean"], "reset", "-q", "g")      # touches index and reflog
        (self.wt["agent-clean"] / "g").unlink()
        os.utime(self.wt["agent-clean"], (time.time() - TWO_DAYS,) * 2)
        self.run_worker()
        self.assertTrue(self.wt["agent-clean"].is_dir())

    def test_agent_branches(self):
        log = self.run_worker()
        branches = git(self.repo, "branch", "--list", "worktree-agent-*")
        self.assertIn("worktree-agent-orphan", branches, log)
        self.assertNotIn("worktree-agent-merged", branches, log)
        self.assertIn("worktree-agent-live", branches, log)
        self.assertNotIn("worktree-agent-live", log, "a checked-out branch is not an orphan")

    def test_fresh_worktrees_are_not_touched(self):
        now = time.time()
        os.utime(self.wt["agent-clean"], (now, now))
        self.run_worker()
        self.assertTrue(self.wt["agent-clean"].is_dir())


if __name__ == "__main__":
    unittest.main()
