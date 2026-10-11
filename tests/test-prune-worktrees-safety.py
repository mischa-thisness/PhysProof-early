#!/usr/bin/env python3
"""SessionStart inventory retains all worktrees, branches, and Git metadata.

Exercise both shipped hook copies and the old --worker invocation against real
Git worktrees. Clean, old, merged, and prunable states are preservation cases too:
cleanup requires explicit owner review after handoff, never a lifecycle hook.
"""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]
HOOK_PATHS = (".claude/hooks/prune-worktrees.sh", ".codex/hooks/prune-worktrees.sh")
OLD_AGE = 200 * 24 * 3600


def clean_env():
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_OPTIONAL_LOCKS="0", GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL="/dev/null")
    env.pop("BASH_ENV", None)
    env.pop("ENV", None)
    return env


def git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), "-c", "commit.gpgsign=false",
                           "-c", "core.hooksPath=/dev/null", *args], env=clean_env(),
                          check=True, capture_output=True, text=True).stdout.strip()


def snapshot_tree(root):
    """Include common Git/admin files and mtimes; ignore read-only access times."""
    snapshot = {}
    for path in [root, *sorted(root.rglob("*"))]:
        st = path.lstat()
        key = str(path.relative_to(root))
        if path.is_symlink():
            content = os.readlink(path)
        elif path.is_file():
            content = hashlib.sha256(path.read_bytes()).hexdigest()
        else:
            content = None
        snapshot[key] = (st.st_mode, st.st_mtime_ns, content)
    return snapshot


class PruneSafety(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="physproof-prune-")
        self.addCleanup(self.tmp.cleanup)
        self.base = Path(self.tmp.name)
        self.origin = self.base / "origin.git"
        self.repo = self.base / "repo"
        subprocess.run(["git", "init", "-q", "--bare", str(self.origin)],
                       env=clean_env(), check=True)
        subprocess.run(["git", "init", "-q", "-b", "main", str(self.repo)],
                       env=clean_env(), check=True)
        git(self.repo, "config", "user.email", "test@example.invalid")
        git(self.repo, "config", "user.name", "test")
        (self.repo / ".gitignore").write_text(".claude/\n.codex/\n.lake/\n.work/\n")
        (self.repo / "f").write_text("base\n")
        git(self.repo, "add", ".gitignore", "f")
        git(self.repo, "commit", "-q", "-m", "base")
        git(self.repo, "remote", "add", "origin", str(self.origin))
        git(self.repo, "push", "-q", "origin", "main")
        self.copy_hooks(self.repo)
        for name in ("last", "log", "lock", "last.claimed"):
            (self.repo / f".claude/worktree-prune.{name}").write_text("legacy state retained\n")

        self.wt = {}
        names = ("agent-clean", "wf_pushed-1", "brave-thread-abc123", "agent-dirty",
                 "agent-untracked", "agent-unpushed", "agent-locked", "agent-ignored-src",
                 "wf_outer-1", "agent-recent")
        for name in names:
            path = self.repo / ".claude/worktrees" / name
            git(self.repo, "worktree", "add", "-q", "-b", f"b/{name}", str(path), "main")
            self.wt[name] = path
        (self.wt["agent-clean"] / ".lake").mkdir()
        (self.wt["agent-clean"] / ".lake/x.olean").write_text("build artifact")
        (self.wt["agent-dirty"] / "f").write_text("edited, not committed\n")
        (self.wt["agent-untracked"] / "notes.md").write_text("new, not added\n")
        (self.wt["agent-ignored-src"] / ".work").mkdir()
        (self.wt["agent-ignored-src"] / ".work/Probe.lean").write_text("#check Nat\n")
        for name in ("agent-unpushed", "wf_pushed-1"):
            (self.wt[name] / "f").write_text(f"{name} commit\n")
            git(self.wt[name], "commit", "-q", "-am", name)
        git(self.wt["wf_pushed-1"], "push", "-q", "origin", "b/wf_pushed-1")
        git(self.repo, "worktree", "lock", "--reason", "owner still working",
            str(self.wt["agent-locked"]))
        nested = self.wt["wf_outer-1"] / ".claude/worktrees/inner"
        git(self.repo, "worktree", "add", "-q", "-b", "b/inner", str(nested), "main")
        (nested / "f").write_text("nested work\n")
        self.wt["nested"] = nested
        desktop = self.base / ".codex/worktrees/desktop/PhysProof"
        git(self.repo, "worktree", "add", "-q", "-b", "codex/desktop", str(desktop), "main")
        self.wt["codex-desktop"] = desktop

        # Retain merged and unmerged branches even without a worktree.
        orphan = self.base / "orphan-wt"
        git(self.repo, "worktree", "add", "-q", "-b", "worktree-agent-orphan", str(orphan), "main")
        (orphan / "f").write_text("orphan branch unique work\n")
        git(orphan, "commit", "-q", "-am", "orphan")
        git(self.repo, "worktree", "remove", str(orphan))
        git(self.repo, "branch", "worktree-agent-merged", "main")
        live = self.base / "live-agent-wt"
        git(self.repo, "worktree", "add", "-q", "-b", "worktree-agent-live", str(live), "main")
        self.wt["live"] = live

        # A genuinely prunable admin entry makes even `git worktree prune`
        # observable. The missing directory is fixture setup, not hook behavior.
        missing = self.base / "missing-worktree"
        git(self.repo, "worktree", "add", "-q", "-b", "worktree-agent-missing", str(missing), "main")
        missing_admin = Path(git(missing, "rev-parse", "--absolute-git-dir"))
        shutil.rmtree(missing)
        self.missing_admin = missing_admin
        self.copy_hooks(self.wt["agent-clean"])
        old = time.time() - OLD_AGE
        for path in self.wt.values():
            admin = Path(git(path, "rev-parse", "--absolute-git-dir"))
            for entry in (path, admin / "index", admin / "HEAD", admin / "logs/HEAD"):
                if entry.exists():
                    os.utime(entry, (old, old))
        for entry in missing_admin.rglob("*"):
            os.utime(entry, (old, old))
        os.utime(self.wt["agent-recent"], None)

        # Reject and record historical detached launch paths without letting
        # a failing regression spawn an uncontrolled destructive child.
        self.bin = self.base / "bin"
        self.bin.mkdir()
        self.launch_log = self.base / "unexpected-launches"
        for name in ("setsid", "nohup", "bash", "sh", "timeout", "disown"):
            shim = self.bin / name
            shim.write_text('#!/bin/sh\nprintf "%s\\n" "$0" >> "$HOOK_LAUNCH_LOG"\nexit 97\n')
            shim.chmod(0o755)

    def copy_hooks(self, checkout):
        for relative in HOOK_PATHS:
            target = checkout / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(ROOT / relative, target)

    def run_hook(self, relative, arguments, cwd):
        env = clean_env()
        env["PATH"] = f"{self.bin}:{env.get('PATH', '/usr/bin:/bin')}"
        env["HOOK_LAUNCH_LOG"] = str(self.launch_log)
        result = subprocess.run(["/bin/bash", str(cwd / relative), *arguments],
                                cwd=cwd, env=env, capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual(result.stderr, "")
        self.assertFalse(self.launch_log.exists(), "the hook attempted to launch a background worker")
        return json.loads(result.stdout)

    def assert_inventory_only(self, cwd):
        before_porcelain = git(self.repo, "worktree", "list", "--porcelain")
        before_refs = git(self.repo, "show-ref")
        registered = sum(line.startswith("worktree ") for line in before_porcelain.splitlines())
        before = snapshot_tree(self.base)
        for relative in HOOK_PATHS:
            for arguments in ((), ("--worker",)):
                with self.subTest(hook=relative, arguments=arguments, cwd=str(cwd)):
                    notice = self.run_hook(relative, arguments, cwd)["systemMessage"]
                    self.assertIn(f"{registered} registered checkouts retained", notice)
                    self.assertIn("Automatic worktree and branch cleanup is disabled", notice)
                    self.assertIn("explicit owner review after preservation and handoff", notice)
                    self.assertEqual(git(self.repo, "worktree", "list", "--porcelain"), before_porcelain)
                    self.assertEqual(git(self.repo, "show-ref"), before_refs)
                    self.assertEqual(snapshot_tree(self.base), before,
                                     "hook mutated a checkout, old prune state, or Git metadata")
                    for name, path in self.wt.items():
                        self.assertTrue(path.is_dir(), f"{name} worktree was removed")
                    self.assertTrue(self.missing_admin.is_dir(), "prunable admin entry was removed")

    def test_all_worktrees_branches_and_metadata_survive_both_hook_forms(self):
        self.assert_inventory_only(self.repo)
        self.assertEqual((self.wt["agent-dirty"] / "f").read_text(), "edited, not committed\n")
        self.assertEqual((self.wt["nested"] / "f").read_text(), "nested work\n")
        self.assertEqual((self.wt["agent-unpushed"] / "f").read_text(), "agent-unpushed commit\n")
        for name in ("orphan", "merged", "live", "missing"):
            self.assertIn(f"refs/heads/worktree-agent-{name}", git(self.repo, "show-ref"))

    def test_invocation_from_an_old_clean_worker_is_read_only(self):
        self.assert_inventory_only(self.wt["agent-clean"])

    def test_hook_copies_stay_identical(self):
        self.assertEqual((ROOT / HOOK_PATHS[0]).read_bytes(), (ROOT / HOOK_PATHS[1]).read_bytes())

    def test_non_repository_invocations_exit_without_state(self):
        outside = self.base / "outside"
        outside.mkdir()
        before = snapshot_tree(self.base)
        for relative in HOOK_PATHS:
            for arguments in ((), ("--worker",)):
                with self.subTest(hook=relative, arguments=arguments):
                    result = subprocess.run(["/bin/bash", str(ROOT / relative), *arguments],
                                            cwd=outside, env=clean_env(), capture_output=True,
                                            text=True, timeout=10)
                    self.assertEqual((result.returncode, result.stdout, result.stderr), (0, "", ""))
        self.assertEqual(snapshot_tree(self.base), before)


if __name__ == "__main__":
    unittest.main()
