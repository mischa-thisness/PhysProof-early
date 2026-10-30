#!/usr/bin/env python3
"""Exercise exact-file transfers in disposable real Git worktrees/registries."""
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "scripts/coordination-split.py"
spec = importlib.util.spec_from_file_location("coordination_split", SCRIPT)
s = importlib.util.module_from_spec(spec)
spec.loader.exec_module(s)
c = s.c


class SingleFileSplit(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="physproof-coordination-split-test-")
        self.addCleanup(self.temp.cleanup)
        folder = Path(self.temp.name)
        env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        env.update(HOME=str(folder / "home"), XDG_CONFIG_HOME=str(folder / "config"),
                   PHYSPROOF_AGENT="Fixture source owner", GIT_TERMINAL_PROMPT="0")
        Path(env["HOME"]).mkdir()
        Path(env["XDG_CONFIG_HOME"]).mkdir()
        env_patch = patch.dict(os.environ, env, clear=True)
        env_patch.start()
        self.addCleanup(env_patch.stop)
        self.root = folder / "source"
        self.root.mkdir()
        self.git("init", "-b", "source")
        self.git("config", "user.name", "Fixture")
        self.git("config", "user.email", "fixture@example.invalid")
        self.git("config", "commit.gpgsign", "false")
        self.git("config", "core.hooksPath", str(folder / "no-hooks"))
        self.file = "proof/Neural.lean"
        self.others = [f"proof/Other{i:02}.lean" for i in range(26)]
        (self.root / "proof").mkdir()
        for path in [self.file, *self.others]:
            (self.root / path).write_text("theorem fixture : True := trivial\n")
        self.git("add", "proof")
        self.git("commit", "-qm", "fixture seed")
        self.base = self.git("rev-parse", "HEAD")
        self.dest = folder / "destination"
        self.git("worktree", "add", "-b", "codex/fixture-recipient", str(self.dest))
        self.registry = c.Registry(self.root)
        self.claim = self.registry.claim("source-task", "Original owner", [self.file, *self.others])
        (self.root / self.file).write_text("-- Preserved owner docstring\ntheorem fixture : True := trivial\n")
        self.sha = hashlib.sha256((self.root / self.file).read_bytes()).hexdigest()
        self.git("add", self.file)
        self.git("commit", "-qm", "fixture preserved source")
        self.preserved = self.git("rev-parse", "HEAD")
        self.git("branch", "preserved-neural")
        # Fixture only: leave a dirty source backed by a separate retained ref,
        # matching the real handoff without committing unrelated work.
        self.git("reset", "--mixed", self.base)
        for path in self.others:
            (self.root / path).write_text("-- Unrelated unfinished docstring\n" +
                                          (self.root / path).read_text())
        previous = Path.cwd()
        os.chdir(self.root)
        self.addCleanup(os.chdir, previous)
        self.args = dict(task="source-task", token=self.claim["token"], file=self.file,
                         new_task="recipient-task", owner="Recipient owner", worktree=self.dest,
                         branch="codex/fixture-recipient", base=self.base, source_sha256=self.sha,
                         preserved_commit=self.preserved, preservation_ref="refs/heads/preserved-neural",
                         acknowledgment="Owner froze this exact file and retained its source commit.", ttl=3600)

    def git(self, *args, root=None):
        return c.git(root or self.root, *args)

    def raw(self):
        return (self.registry.directory / "registry.json").read_bytes()

    def rows(self):
        return json.loads(self.raw())["tasks"]

    def split(self, **overrides):
        return s.split_file(self.registry, **(self.args | overrides))

    def rejected_without_save(self, **overrides):
        before = self.raw()
        with self.assertRaises(c.CoordinationError):
            self.split(**overrides)
        self.assertEqual(self.raw(), before)

    def test_preserves_26_reservations_token_evidence_and_dirty_files(self):
        with self.registry.transaction() as db:
            db["tasks"]["source-task"]["evidence"] = [dict(path=self.file, sha256=self.sha)]
        before = copy.deepcopy(self.rows()["source-task"])
        files_before = {p: (self.root / p).read_bytes() for p in [self.file, *self.others]}
        dest_before = (self.dest / self.file).read_bytes()
        with patch.object(c.os, "replace", wraps=c.os.replace) as save:
            result = self.split()
        self.assertEqual(save.call_count, 1)
        after = self.rows()["source-task"]
        expected = copy.deepcopy(before)
        expected["scopes"] = [p for p in before["scopes"] if p != self.file]
        expected["history"].append(after["history"][-1])
        self.assertEqual(after, expected)
        self.assertEqual(len(after["scopes"]), 26)
        self.assertNotIn("operation", after["history"][-1])
        self.assertEqual(after["history"][-1]["action"], "handoff")
        self.assertNotIn("token", result["source"])
        child = result["destination"]
        self.assertEqual(child["scopes"], [self.file])
        self.assertNotEqual(child["token"], before["token"])
        self.assertEqual(child["base"], self.base)
        self.assertTrue(c.Registry(self.dest).operation("check", child["task"], child["token"])["valid"])
        self.assertTrue(self.registry.operation("check", "source-task", before["token"])["valid"])
        c.validate(json.loads(self.raw()))  # Existing schema-1 reader accepts both rows.
        self.assertEqual({p: (self.root / p).read_bytes() for p in files_before}, files_before)
        self.assertEqual((self.dest / self.file).read_bytes(), dest_before)
        with self.assertRaises(c.CoordinationError):
            c.Registry(self.dest).claim("racer", "Other worker", [self.file])
        with self.assertRaises(c.CoordinationError):
            c.Registry(self.dest).claim("racer-other", "Other worker", [self.others[0]])

    def test_stale_owner_can_split_without_changing_original_expiry(self):
        with self.registry.transaction() as db:
            db["tasks"]["source-task"]["expires_at"] = 1
        self.split()
        self.assertEqual(self.rows()["source-task"]["expires_at"], 1)

    def test_submitted_source_is_rejected_without_changing_evidence(self):
        with self.registry.transaction() as db:
            row = db["tasks"]["source-task"]
            row.update(state="submitted", head=self.base,
                       tree=self.git("rev-parse", self.base + "^{tree}"),
                       evidence=[dict(path=self.file, sha256=self.sha)])
        self.rejected_without_save()

    def test_requires_current_token_acknowledgment_and_explicit_actor(self):
        self.rejected_without_save(token="not-the-owner-token")
        self.rejected_without_save(acknowledgment=" ")
        with patch.dict(os.environ, {"PHYSPROOF_AGENT": ""}):
            self.rejected_without_save()

    def test_caller_must_be_in_source_worktree(self):
        os.chdir(self.dest)
        self.rejected_without_save()

    def test_source_named_branch_is_enforced(self):
        self.git("switch", "-c", "wrong-owner-branch")
        self.rejected_without_save()

    def test_exact_file_only_and_one_scope_must_remain(self):
        for file in ["proof", "proof/../proof/Neural.lean", "proof//Neural.lean", "./" + self.file]:
            with self.subTest(file=file):
                self.rejected_without_save(file=file)
        with self.registry.transaction() as db:
            db["tasks"]["source-task"]["scopes"] = [self.file]
        self.rejected_without_save()

    def test_remaining_directory_scope_cannot_overlap_transferred_file(self):
        with self.registry.transaction() as db:
            db["tasks"]["source-task"]["scopes"].append("proof")
        self.rejected_without_save()

    def test_destination_task_collision_rolls_back(self):
        self.registry.claim("recipient-task", "Existing worker", ["elsewhere.lean"])
        self.rejected_without_save()

    def test_destination_identity_and_clean_target_are_enforced(self):
        self.rejected_without_save(worktree=self.root)
        self.rejected_without_save(branch="wrong-branch")
        self.rejected_without_save(base=self.preserved)
        (self.dest / self.file).write_text("recipient unfinished work\n")
        self.rejected_without_save()

    def test_unrelated_destination_changes_are_preserved(self):
        path = self.dest / self.others[0]
        path.write_text("-- Other recipient work\n" + path.read_text())
        before = path.read_bytes()
        self.split()
        self.assertEqual(path.read_bytes(), before)

    def test_detached_destination_is_rejected(self):
        self.git("switch", "--detach", root=self.dest)
        self.rejected_without_save()

    def test_different_repository_is_rejected(self):
        foreign = Path(self.temp.name) / "foreign"
        subprocess.run(["git", "clone", "--shared", str(self.root), str(foreign)],
                       check=True, capture_output=True)
        self.rejected_without_save(worktree=foreign)

    def test_source_and_preserved_blob_must_match_expected_hash(self):
        self.rejected_without_save(source_sha256="0" * 64)
        self.rejected_without_save(preserved_commit=self.base)
        self.git("branch", "wrong-snapshot", self.base)
        self.rejected_without_save(preserved_commit=self.base, preservation_ref="refs/heads/wrong-snapshot")
        self.rejected_without_save(preservation_ref=self.preserved)
        (self.root / self.file).write_text("owner changed source\n")
        self.rejected_without_save()

    def test_missing_directory_and_symlink_sources_are_rejected(self):
        path = self.root / self.file
        path.unlink()
        self.rejected_without_save()
        path.mkdir()
        self.rejected_without_save()
        path.rmdir()
        path.symlink_to(self.root / self.others[0])
        self.rejected_without_save()

    def test_destination_symlink_is_rejected(self):
        path = self.dest / self.file
        path.unlink()
        path.symlink_to(self.dest / self.others[0])
        self.rejected_without_save()

    def test_source_change_during_checks_rolls_back(self):
        actual = c.evidence_blob
        calls = 0

        def changing_source(root, head, raw):
            nonlocal calls
            result = actual(root, head, raw)
            if root == self.root and head == self.preserved:
                calls += 1
                if calls == 2:
                    (self.root / self.file).write_text("changed during final check\n")
            return result

        with patch.object(c, "evidence_blob", side_effect=changing_source):
            self.rejected_without_save()

    def test_failed_final_validation_leaves_both_claims_unchanged(self):
        original = self.raw()
        actual = c.validate

        def reject_child(db):
            actual(db)
            if "recipient-task" in db["tasks"]:
                raise c.CoordinationError("Injected failure before atomic save")

        with patch.object(c, "validate", side_effect=reject_child):
            with self.assertRaises(c.CoordinationError):
                self.split()
        self.assertEqual(self.raw(), original)

    def test_failed_atomic_replace_leaves_original_registry(self):
        original = self.raw()
        with patch.object(c.os, "replace", side_effect=OSError("Injected save failure")):
            with self.assertRaises(OSError):
                self.split()
        self.assertEqual(self.raw(), original)

    def test_existing_registry_lock_blocks_split_without_partial_save(self):
        before = self.raw()
        registry = c.Registry(self.root, lock_timeout=0.05)
        with (self.registry.directory / "registry.lock").open("a+") as lock:
            c.fcntl.flock(lock, c.fcntl.LOCK_EX | c.fcntl.LOCK_NB)
            with self.assertRaisesRegex(c.CoordinationError, "Timed out.*coordination lock"):
                s.split_file(registry, **self.args)
        self.assertEqual(self.raw(), before)

    def test_cli_emits_only_destination_token(self):
        args = []
        for key, value in self.args.items():
            args.extend(["--" + key.replace("_", "-"), str(value)])
        result = subprocess.run([sys.executable, str(SCRIPT), *args], cwd=self.root,
                                capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 0, result.stderr)
        output = json.loads(result.stdout)
        self.assertNotIn(self.claim["token"], result.stdout)
        self.assertEqual(output["destination"]["task"], "recipient-task")


if __name__ == "__main__":
    unittest.main()
