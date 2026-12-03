#!/usr/bin/env python3
"""Exercise backup path selection using real git and rclone's local backend.

No real home directory, credentials, cloud remote, or project memory is read.
Run: python3 tests/test-backup-offsite.py
"""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "scripts/backup-offsite.sh"


class BackupOffsiteTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="physproof backup ")
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name).resolve()
        self.home = self.base / "home"
        self.repo = self.base / "PhysProof-alpha"
        self.remote = self.base / "remote"
        (self.repo / "scripts").mkdir(parents=True)
        self.home.mkdir()
        # The pre-fix script hardcodes gdrive:; route that to local storage too,
        # so RED reproduces its source-path bug without reaching Google Drive.
        (self.base / "rclone.conf").write_text("[gdrive]\ntype = local\n")
        shutil.copy2(SCRIPT, self.repo / "scripts/backup-offsite.sh")
        self.env = {
            **os.environ,
            "HOME": str(self.home),
            "GIT_CONFIG_GLOBAL": str(self.base / "gitconfig"),
            "GIT_CONFIG_NOSYSTEM": "1",
            "RCLONE_CONFIG": str(self.base / "rclone.conf"),
            "PHYSPROOF_BACKUP_REMOTE": str(self.remote),
        }
        for key in list(self.env):
            if key.startswith("PHYSPROOF_BACKUP_") and key != "PHYSPROOF_BACKUP_REMOTE":
                del self.env[key]
        self.env.pop("CLAUDE_CONFIG_DIR", None)
        self.git("init", "-q", "-b", "main")
        self.git("config", "user.name", "backup-test")
        self.git("config", "user.email", "backup-test@invalid")
        self.git("add", "scripts/backup-offsite.sh")
        self.git("commit", "-qm", "fixture")
        # Claude's observed project key maps each punctuation character to '-'.
        self.key = "".join(c if c.isascii() and c.isalnum() else "-" for c in str(self.repo))
        self.project_config = self.home / ".claude/projects" / self.key
        self.memory = self.project_config / "memory"
        self.plans = self.home / ".claude/plans"
        self.memory.mkdir(parents=True)
        self.plans.mkdir(parents=True)
        (self.memory / "MEMORY.md").write_text("project memory\n")
        (self.plans / "project plan.md").write_text("project plan\n")
        (self.plans / "unrelated.md").write_text("private unrelated project\n")
        self.manifest = self.project_config / "backup-plans.list"
        self.manifest.write_text("project plan.md\n")
        (self.repo / "docs").mkdir()
        (self.repo / "docs/recovery.md").write_text("recovery instructions\n")
        self.remote.mkdir()
        (self.remote / "memory").mkdir()
        (self.remote / "memory/MEMORY.md").write_text("legacy Linux memory\n")
        (self.remote / "memory" / self.key).mkdir()
        (self.remote / "memory" / self.key / "remote-only.md").write_text("keep me\n")
        (self.remote / "project-docs").mkdir()
        (self.remote / "project-docs/remote-only.md").write_text("keep docs\n")

    def git(self, *args):
        return subprocess.run(
            ["git", "-C", str(self.repo), *args], env=self.env,
            check=True, text=True, capture_output=True,
        ).stdout

    def run_backup(self, mode="--light", repo=None, timeout=30, **env):
        return subprocess.run(
            ["/bin/bash", str((repo or self.repo) / "scripts/backup-offsite.sh"), mode],
            env={**self.env, **env}, cwd=self.base, text=True, capture_output=True, timeout=timeout,
        )

    def assert_success(self, result):
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def snapshot(self):
        return {str(p.relative_to(self.remote)): p.read_bytes()
                for p in self.remote.rglob("*") if p.is_file()}

    def test_portable_paths_scoped_plans_and_remote_preservation(self):
        before = self.snapshot()
        self.assert_success(self.run_backup())
        self.assertEqual((self.remote / "memory" / self.key / "MEMORY.md").read_text(), "project memory\n")
        self.assertEqual((self.remote / "plans" / self.key / "project plan.md").read_text(), "project plan\n")
        self.assertFalse((self.remote / "plans" / self.key / "unrelated.md").exists())
        self.assertEqual((self.remote / "project-docs/docs/recovery.md").read_text(), "recovery instructions\n")
        for name, content in before.items():
            self.assertEqual((self.remote / name).read_bytes(), content)

    def test_missing_memory_fails_before_any_transfer(self):
        shutil.rmtree(self.memory)
        before = self.snapshot()
        result = self.run_backup()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn(str(self.memory), result.stderr)
        self.assertEqual(self.snapshot(), before)

    def test_missing_plan_manifest_fails_before_any_transfer(self):
        self.manifest.unlink()
        before = self.snapshot()
        result = self.run_backup()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("manifest", result.stderr.lower())
        self.assertEqual(self.snapshot(), before)

    def test_missing_selected_plan_fails_before_any_transfer(self):
        self.manifest.write_text("gone plan.md\n")
        before = self.snapshot()
        result = self.run_backup()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("gone plan.md", result.stderr)
        self.assertEqual(self.snapshot(), before)

    def test_explicit_sources_with_spaces(self):
        memory = self.base / "selected memory"
        plans = self.base / "selected plans"
        memory.mkdir()
        plans.mkdir()
        (memory / "selected.md").write_text("selected memory\n")
        (plans / "selected.md").write_text("selected plan\n")
        self.assert_success(self.run_backup(
            PHYSPROOF_BACKUP_MEMORY_DIR=str(memory),
            PHYSPROOF_BACKUP_PLANS_DIR=str(plans) + "/",
        ))
        self.assertEqual((self.remote / "memory" / self.key / "selected.md").read_text(), "selected memory\n")
        self.assertEqual((self.remote / "plans" / self.key / "selected.md").read_text(), "selected plan\n")
        self.assertFalse((self.remote / "memory" / self.key / "MEMORY.md").exists())

    def test_project_local_plans_take_precedence_over_global_plans(self):
        plans = self.repo / ".claude/plans"
        plans.mkdir(parents=True)
        (plans / "local.md").write_text("local project plan\n")
        self.manifest.unlink()
        self.assert_success(self.run_backup())
        self.assertEqual((self.remote / "plans" / self.key / "local.md").read_text(), "local project plan\n")
        self.assertFalse((self.remote / "plans" / self.key / "unrelated.md").exists())

    def test_config_directory_override(self):
        custom = self.base / "custom claude config"
        shutil.move(self.home / ".claude", custom)
        self.assert_success(self.run_backup(CLAUDE_CONFIG_DIR=str(custom)))
        self.assertEqual((self.remote / "memory" / self.key / "MEMORY.md").read_text(), "project memory\n")

    def test_invalid_or_empty_manifest_fails_before_any_transfer(self):
        for entry in ("", "../outside.md\n", "/absolute.md\n", ".env\n"):
            with self.subTest(entry=entry):
                self.manifest.write_text(entry)
                before = self.snapshot()
                result = self.run_backup()
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual(self.snapshot(), before)

    def test_remote_error_does_not_report_success(self):
        destination = self.base / "not a directory"
        destination.write_text("cannot copy here\n")
        result = self.run_backup(PHYSPROOF_BACKUP_REMOTE=str(destination))
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("light backup done", result.stdout)

    def test_symlinked_plan_directory_fails_before_any_transfer(self):
        outside = self.base / "unrelated project"
        outside.mkdir()
        (outside / "private.md").write_text("unrelated private data\n")
        (self.plans / "linked").symlink_to(outside, target_is_directory=True)
        self.manifest.write_text("linked/private.md\n")
        before = self.snapshot()
        result = self.run_backup()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("symlink", result.stderr.lower())
        self.assertEqual(self.snapshot(), before)

    def test_manifest_with_trailing_slash_source_directory(self):
        self.assert_success(self.run_backup(
            timeout=2,
            PHYSPROOF_BACKUP_PLANS_DIR=str(self.plans) + "/",
            PHYSPROOF_BACKUP_PLANS_FILES=str(self.manifest),
        ))

    def test_worktree_uses_main_checkout_memory(self):
        worktree = self.base / "managed worktree"
        self.git("worktree", "add", "--detach", str(worktree), "HEAD")
        self.assert_success(self.run_backup(repo=worktree))
        self.assertEqual((self.remote / "memory" / self.key / "MEMORY.md").read_text(), "project memory\n")

    def test_backup_does_not_commit_or_modify_source_repo(self):
        subprocess.run(["git", "init", "-q", str(self.memory)], env=self.env, check=True)
        before = subprocess.run(["git", "-C", str(self.memory), "status", "--porcelain"],
                                env=self.env, check=True, capture_output=True).stdout
        self.assert_success(self.run_backup())
        after = subprocess.run(["git", "-C", str(self.memory), "status", "--porcelain"],
                               env=self.env, check=True, capture_output=True).stdout
        self.assertEqual(after, before)

    def test_plain_private_remote_warns(self):
        result = self.run_backup()
        self.assert_success(result)
        self.assertIn("UNENCRYPTED", result.stderr)

    def test_require_crypt_refuses_a_plain_remote_before_any_transfer(self):
        before = self.snapshot()
        result = self.run_backup(PHYSPROOF_BACKUP_REQUIRE_CRYPT="1")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("not an rclone crypt remote", result.stderr)
        self.assertEqual(self.snapshot(), before)

    def test_crypt_private_remote_stores_ciphertext_and_plain_docs(self):
        cipher_root = self.base / "cipher"
        cipher_root.mkdir()
        obscured = subprocess.run(["rclone", "obscure", "placeholder-test-passphrase"],
                                  env=self.env, check=True, capture_output=True, text=True).stdout.strip()
        with open(self.base / "rclone.conf", "a") as conf:
            conf.write("[testcrypt]\ntype = crypt\nremote = %s\npassword = %s\n" % (cipher_root, obscured))
        result = self.run_backup(PHYSPROOF_BACKUP_PRIVATE_REMOTE="testcrypt:",
                                 PHYSPROOF_BACKUP_REQUIRE_CRYPT="1")
        self.assert_success(result)
        self.assertNotIn("UNENCRYPTED", result.stderr)
        stored = [p for p in cipher_root.rglob("*") if p.is_file()]
        self.assertTrue(stored, "nothing reached the crypt remote")
        for path in stored:
            self.assertNotIn(b"project memory", path.read_bytes())
            self.assertNotIn("MEMORY", str(path))
        # Docs stay readable on the main remote for the claude.ai Project.
        self.assertEqual((self.remote / "project-docs/docs/recovery.md").read_text(), "recovery instructions\n")
        self.assertFalse((self.remote / "memory" / self.key / "MEMORY.md").exists())

    def test_docs_only_does_not_require_memory_or_plans(self):
        shutil.rmtree(self.project_config)
        self.assert_success(self.run_backup("--docs"))
        self.assertEqual((self.remote / "project-docs/docs/recovery.md").read_text(), "recovery instructions\n")


if __name__ == "__main__":
    unittest.main(verbosity=2)
