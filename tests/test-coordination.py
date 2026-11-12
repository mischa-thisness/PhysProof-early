#!/usr/bin/env python3
"""Exercise competing real processes/worktrees, recovery and source handoffs."""
import importlib.util
import copy
import fcntl
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import threading
import time
import unittest
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / "scripts/coordination.py"
spec = importlib.util.spec_from_file_location("coordination", SCRIPT)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)


def isolated_environment():
    env = {key: value for key, value in os.environ.items() if not key.startswith("GIT_")}
    env.update(GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull,
               GIT_TERMINAL_PROMPT="0", PHYSPROOF_AGENT="Fixture worker")
    return env


class Ownership(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="physproof-coordination-unit-")
        self.addCleanup(self.temp.cleanup)
        self.env = isolated_environment()
        # The production helper strips inherited GIT_* variables. Empty fixture
        # home/config directories also isolate Git's default config discovery.
        self.env.update(HOME=str(Path(self.temp.name) / "home"),
                        XDG_CONFIG_HOME=str(Path(self.temp.name) / "config"))
        Path(self.env["HOME"]).mkdir()
        Path(self.env["XDG_CONFIG_HOME"]).mkdir()
        env_patch = patch.dict(os.environ, self.env, clear=True)
        env_patch.start()
        self.addCleanup(env_patch.stop)
        self.root = Path(self.temp.name) / "repo"
        self.root.mkdir()
        self.run_git("init", "-b", "main")
        self.run_git("config", "user.name", "Fixture")
        self.run_git("config", "user.email", "fixture@example.invalid")
        self.run_git("config", "commit.gpgsign", "false")
        self.run_git("config", "core.hooksPath", str(Path(self.temp.name) / "no-hooks"))
        (self.root / "seed").write_text("seed\n")
        self.run_git("add", "seed")
        self.run_git("commit", "-qm", "seed")
        self.other = Path(self.temp.name) / "other"
        self.run_git("worktree", "add", "-b", "handoff/fixture/other", str(self.other))
        self.a, self.b = c.Registry(self.root), c.Registry(self.other)
        previous_cwd = Path.cwd()
        os.chdir(self.root)
        self.addCleanup(os.chdir, previous_cwd)

    def run_git(self, *args):
        return c.git(self.root, *args)

    def cli(self, *args, root=None, script=SCRIPT, env=None, timeout=5, cwd=None):
        try:
            return subprocess.run([sys.executable, str(script), "--root", str(root or self.root), *args],
                                  env=env or self.env, cwd=cwd or self.root,
                                  capture_output=True, text=True, timeout=timeout)
        except subprocess.TimeoutExpired:
            # Do not include a token-bearing argv in unittest's failure output.
            self.fail("Fixture CLI exceeded its bounded subprocess timeout")

    def fixture_row(self, task="one"):
        return json.loads((self.a.directory / "registry.json").read_text())["tasks"][task]

    def commit_files(self, *paths):
        self.run_git("--literal-pathspecs", "add", "--", *paths)
        self.run_git("commit", "-qm", "fixture evidence")

    def committed_receipt(self, path="receipt.txt"):
        (self.root / path).write_bytes(b"source-bound validation\n")
        self.commit_files(path)
        return path

    def claim(self, registry=None, task="one", path="proof/A.lean", ttl=1800):
        return (registry or self.a).claim(task, "Codex", [path], ttl=ttl)

    def push_origin(self):
        remote = Path(self.temp.name) / "remote.git"
        subprocess.run(["git", "init", "--bare", str(remote)], env=self.env,
                       check=True, capture_output=True)
        self.run_git("remote", "add", "origin", str(remote))
        self.run_git("push", "origin", "main")

    def test_shared_scope_and_directory_collision(self):
        self.claim(path="proof")
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, "two", "proof/B.lean")
        self.claim(self.b, "three", "proofs/B.lean")
        self.assertEqual(len(self.a.status()["tasks"]), 2)

    def test_eight_processes_have_one_winner(self):
        ps = [subprocess.Popen([sys.executable, str(SCRIPT), "--root", str(self.root if i % 2 else self.other),
                                "claim", "--task", f"race-{i}", "--owner", f"worker-{i}",
                                "--scope", "same.lean"], env=self.env,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE)
              for i in range(8)]
        for p in ps:
            p.communicate(timeout=15)
        self.assertEqual(sum(p.returncode == 0 for p in ps), 1, [p.returncode for p in ps])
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
        self.push_origin()
        h = self.a.operation("handoff", "one", r["token"], owner="Claude", worktree=self.other)
        self.assertTrue(r["token"] != h["token"], "Handoff must rotate the fixture token")
        with self.assertRaises(c.CoordinationError) as caught:
            self.a.operation("renew", "one", r["token"])
        self.assertIn(str(self.other), str(caught.exception))
        self.assertIn("handoff/fixture/other", str(caught.exception))
        self.assertNotIn(h["token"], str(caught.exception))
        self.assertTrue(self.b.operation("check", "one", h["token"])["valid"])

    def test_changed_branch_cannot_use_existing_claim(self):
        r = self.claim()
        self.run_git("switch", "-c", "unrelated")
        (self.root / "receipt").write_text("fixture evidence\n")
        for operation in ("check", "renew", "release", "submit"):
            with self.subTest(operation=operation), self.assertRaises(c.CoordinationError):
                self.a.operation(operation, "one", r["token"], evidence=["receipt"])
        self.run_git("switch", "main")
        self.assertTrue(self.a.operation("check", "one", r["token"])["valid"])

    def test_literal_pathspec_filename_is_checked_for_dirt(self):
        path = ":(literal)new.lean"
        r = self.claim(path=path)
        (self.root / path).write_text("uncommitted claimed source\n")
        (self.root / "receipt").write_text("fixture evidence\n")
        with self.assertRaises(c.CoordinationError):
            self.a.operation("submit", "one", r["token"], evidence=["receipt"])
        self.run_git("--literal-pathspecs", "add", "--", path, "receipt")
        self.run_git("commit", "-qm", "literal source filename")
        out = self.a.operation("submit", "one", r["token"], evidence=["receipt"])
        self.assertEqual(out["state"], "submitted")

    def test_handoff_refuses_dirty_recipient_and_retains_owner(self):
        r = self.claim(path="new.lean")
        self.push_origin()
        (self.other / "new.lean").write_text("recipient's unfinished work\n")
        with self.assertRaises(c.CoordinationError):
            self.a.operation("handoff", "one", r["token"], owner="Claude", worktree=self.other)
        self.assertTrue(self.a.operation("check", "one", r["token"])["valid"])
        self.assertEqual((self.other / "new.lean").read_text(), "recipient's unfinished work\n")

    def test_handoff_refuses_recipient_alias_and_retains_owner(self):
        r = self.claim(path="new.lean")
        self.push_origin()
        (self.other / "new.lean").symlink_to(self.root / "seed")
        with self.assertRaises(c.CoordinationError):
            self.a.operation("handoff", "one", r["token"], owner="Claude", worktree=self.other)
        self.assertTrue(self.a.operation("check", "one", r["token"])["valid"])

    def test_alias_created_after_claim_cannot_validate_or_submit(self):
        r = self.claim(path="new.lean")
        (self.root / "new.lean").symlink_to(self.other / "seed")
        with self.assertRaises(c.CoordinationError):
            self.a.operation("check", "one", r["token"])
        with self.assertRaises(c.CoordinationError):
            self.a.reissue("one")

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
        for operation in ("check", "renew", "release", "submit", "handoff"):
            with self.subTest(operation=operation), self.assertRaises(c.CoordinationError):
                self.a.operation(operation, "one", r["token"])

    def test_corruption_fails_closed(self):
        self.claim()
        p = self.a.directory / "registry.json"
        p.write_text("broken\n")
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, "two", "different.lean")
        self.assertEqual(p.read_text(), "broken\n")

    def test_malformed_fields_fail_closed_without_rewriting(self):
        self.claim()
        path = self.a.directory / "registry.json"
        original = json.loads(path.read_text())
        for field, value in (("expires_at", float("nan")), ("expires_at", True),
                             ("history", {}), ("history", [{}]), ("evidence", ["bad"]),
                             ("branch", None), ("dependencies", ["missing"]),
                             ("scopes", [17]), ("state", "submitted")):
            with self.subTest(field=field, value=value):
                bad = copy.deepcopy(original)
                bad["tasks"]["one"][field] = value
                raw = json.dumps(bad)
                path.write_text(raw)
                with self.assertRaises(c.CoordinationError):
                    self.claim(self.b, "different", "different.lean")
                self.assertEqual(path.read_text(), raw)

    def test_overlapping_corrupt_records_fail_closed(self):
        r = self.claim()
        path = self.a.directory / "registry.json"
        db = json.loads(path.read_text())
        duplicate = copy.deepcopy(db["tasks"]["one"])
        duplicate.update(task="two", owner="Claude", worktree=str(self.other),
                         branch="handoff/fixture/other", token="different-token")
        db["tasks"]["two"] = duplicate
        raw = json.dumps(db)
        path.write_text(raw)
        with self.assertRaises(c.CoordinationError):
            self.a.operation("check", "one", r["token"])
        with self.assertRaises(c.CoordinationError):
            self.b.operation("check", "two", "different-token")
        self.assertEqual(path.read_text(), raw)

    def test_duplicate_json_keys_do_not_silently_drop_claims(self):
        self.claim()
        path = self.a.directory / "registry.json"
        row = json.loads(path.read_text())["tasks"]["one"]
        replacement = copy.deepcopy(row)
        replacement["scopes"] = ["unrelated.lean"]
        raw = '{"schema_version":1,"tasks":{"one":' + json.dumps(row) + ',"one":' + json.dumps(replacement) + '}}'
        path.write_text(raw)
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, "two")
        self.assertEqual(path.read_text(), raw)

    def test_path_escape_alias_and_integrator_paths_refused(self):
        (self.root / "alias").symlink_to(self.other, target_is_directory=True)
        for path in ("../escape", "/absolute", ".", ".git/config", "*.lean", "alias/a", "PhysProof.lean", ".sorry-db"):
            with self.subTest(path=path), self.assertRaises(c.CoordinationError):
                self.claim(path=path)

    def test_comma_joined_scope_refused_but_recorded_rows_still_load(self):
        with self.assertRaisesRegex(c.CoordinationError, "comma"):
            self.claim(path="proof/A.lean,proof/B.lean")
        with self.assertRaisesRegex(c.CoordinationError, "comma"):
            self.a.claim("one", "Codex", ["proof/a.lean", "proof/y.lean,proof/z.lean"])
        self.assertEqual(self.a.status()["tasks"], [])
        # Rows recorded before the rule keep loading, and show its reason:
        # the joined string reserves neither of the files it lists.
        self.claim(path="proof/C.lean")
        path = self.a.directory / "registry.json"
        db = json.loads(path.read_text())
        db["tasks"]["one"]["scopes"] = ["proof/A.lean,proof/B.lean"]
        path.write_text(json.dumps(db))
        self.assertEqual(self.a.status()["tasks"][0]["scopes"], ["proof/A.lean,proof/B.lean"])
        self.claim(self.b, "two", "proof/A.lean")

    def test_seat_conflict_rule_table(self):
        # The seat an owner text names first decides; it must match the
        # branch prefix, or <seat> in a neutral handoff/<seat>/<task> branch.
        allowed = (("Gemini 4 Argon (Antigravity worker)", "gemini/task"),
                   ("Gemini seat (Antigravity, Claude Opus 5.5, worker)", "gemini/task"),
                   ("Claude Code worker for the Gemini seat", "claude/task"),
                   ("worker-3", "claude/task"), ("Gemini 4 Argon", "main"),
                   ("Gemini 4 Argon", "agy/task"), ("Gemini 4 Argon", "handoff/gemini/task"),
                   ("Codex", "handoff/fixture/other"), ("Codex", "codex"))
        refused = (("Antigravity science-audit worker", "claude/task"),
                   ("Gemini 4 Argon (Antigravity worker) continuing Claude's task", "claude/task"),
                   ("Gemini seat (Antigravity, Claude Opus 5.5, worker)", "claude/task"),
                   ("Claude Code recovery recorder for Codex", "codex/task"),
                   ("Gemini 4 Argon", "claude/handoff/task"), ("Codex", "gemini/task"),
                   ("Codex", "handoff/gemini/task"), ("claude-cli", "codex/task"))
        for owner, branch in allowed:
            with self.subTest(owner=owner, branch=branch):
                c.seat_conflict(owner, branch)
        for owner, branch in refused:
            with self.subTest(owner=owner, branch=branch), self.assertRaisesRegex(c.CoordinationError, "belongs to the .* seat"):
                c.seat_conflict(owner, branch)

    def test_claim_refuses_owner_on_another_seats_branch(self):
        registries = {}
        for branch in ("claude/fixture", "gemini/fixture"):
            path = Path(self.temp.name) / branch.replace("/", "-")
            self.run_git("worktree", "add", "-b", branch, str(path))
            registries[branch] = c.Registry(path)
        claude, gemini = registries["claude/fixture"], registries["gemini/fixture"]
        for i, (registry, owner) in enumerate(((claude, "Gemini 4 Argon (Antigravity worker)"),
                                               (claude, "Antigravity science-audit worker"),
                                               (gemini, "Claude Code worker"), (gemini, "Codex"))):
            with self.subTest(owner=owner), self.assertRaisesRegex(c.CoordinationError, "belongs to the .* seat"):
                registry.claim(f"refused-{i}", owner, [f"refused-{i}.lean"])
        self.assertEqual(self.a.status()["tasks"], [])
        gemini.claim("gemini-one", "Gemini 4 Argon (Antigravity worker)", ["g.lean"])
        claude.claim("claude-one", "Claude Code worker for the Gemini seat", ["c.lean"])
        claude.claim("unnamed", "worker-3", ["u.lean"])
        self.assertEqual(len(self.a.status()["tasks"]), 3)

    def test_gemini_handoff_branch_requires_a_gemini_recipient(self):
        r = self.claim(path="new.lean")
        self.push_origin()
        dest = Path(self.temp.name) / "gemini-recipient"
        self.run_git("worktree", "add", "-b", "gemini/handoff/fixture", str(dest))
        with self.assertRaisesRegex(c.CoordinationError, "belongs to the gemini seat.*recipient seat's prefix"):
            self.a.operation("handoff", "one", r["token"], owner="Claude", worktree=dest)
        self.assertTrue(self.a.operation("check", "one", r["token"])["valid"])
        h = self.a.operation("handoff", "one", r["token"],
                             owner="Gemini 4 Argon (Antigravity worker)", worktree=dest)
        self.assertEqual(h["branch"], "gemini/handoff/fixture")
        self.assertTrue(c.Registry(dest).operation("check", "one", h["token"])["valid"])

    def test_dirty_submission_refused_and_evidence_hashed(self):
        r = self.claim(path="new.lean")
        (self.root / "new.lean").write_text("theorem checked : 1 = 1 := rfl\n")
        (self.root / "receipt.txt").write_text("local validation\n")
        with self.assertRaises(c.CoordinationError):
            self.a.operation("submit", "one", r["token"], evidence=["receipt.txt"])
        self.run_git("add", "new.lean", "receipt.txt")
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

    def test_contended_read_and_write_have_bounded_lock_timeout(self):
        row = self.claim()
        registry_path = self.a.directory / "registry.json"
        before = registry_path.read_bytes()
        lock_path = self.a.directory / "registry.lock"
        with lock_path.open("a+") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            commands = (("--lock-timeout", "0.15", "status"),
                        ("renew", "--task", "one", "--token", row["token"],
                         "--lock-timeout", "0.15"))
            for args in commands:
                with self.subTest(command="renew" if "renew" in args else "status"):
                    start = time.monotonic()
                    result = self.cli(*args, timeout=3)
                    self.assertEqual(result.returncode, 1)
                    self.assertLess(time.monotonic() - start, 2)
                    error = json.loads(result.stdout)["error"]
                    self.assertIn(str(lock_path), error)
                    self.assertIn("0.15", error)
                    self.assertIn("Timed out", error)
                    self.assertTrue(registry_path.read_bytes() == before,
                                    "Timed-out operations must preserve the fixture registry")

    def test_contended_read_and_write_succeed_when_holder_releases(self):
        row = self.claim()
        for command in ("status", "renew"):
            with self.subTest(command=command):
                with (self.a.directory / "registry.lock").open("a+") as lock:
                    fcntl.flock(lock, fcntl.LOCK_EX)
                    released = threading.Event()

                    def unlock():
                        fcntl.flock(lock, fcntl.LOCK_UN)
                        released.set()

                    timer = threading.Timer(0.3, unlock)
                    timer.start()
                    try:
                        args = [command, "--lock-timeout", "2"]
                        if command == "renew":
                            args += ["--task", "one", "--token", row["token"]]
                        result = self.cli(*args)
                        self.assertTrue(released.is_set(), "The contender must wait for its lock")
                        self.assertEqual(result.returncode, 0)
                    finally:
                        timer.join(timeout=3)
                self.assertTrue(self.a.operation("check", "one", row["token"])["valid"])

    def test_lock_timeout_rejects_nonpositive_and_nonfinite_values(self):
        for value in (0, -1, float("nan"), float("inf"), True):
            with self.subTest(value=value), self.assertRaises(c.CoordinationError):
                c.Registry(self.root, lock_timeout=value)
        for value in ("0", "-1", "nan", "inf"):
            with self.subTest(cli=value):
                result = self.cli("--lock-timeout", value, "status")
                self.assertEqual(result.returncode, 1)
                self.assertIn("finite and positive", json.loads(result.stdout)["error"])

    def test_reissue_rotates_token_without_extending_lease_or_changing_owner(self):
        row = self.claim()
        result = self.cli("reissue", "--task", "one")
        self.assertEqual(result.returncode, 0)
        replacement = json.loads(result.stdout)
        self.assertTrue(row["token"] != replacement["token"], "Reissue must fence the prior token")
        for key in row.keys() - {"token", "history"}:
            self.assertEqual(replacement[key], row[key], key)
        self.assertEqual(replacement["history"][:-1], row["history"])
        event = replacement["history"][-1]
        self.assertEqual((event["action"], event["operation"], event["branch"]),
                         ("renew", "reissue", "main"))
        self.assertEqual(event["actor"], "Fixture worker")
        self.assertEqual(event["cwd"], str(self.root))
        self.assertNotIn("token", event)
        for operation in ("check", "renew", "release", "submit", "handoff"):
            with self.subTest(operation=operation), self.assertRaisesRegex(c.CoordinationError, "Stale"):
                self.a.operation(operation, "one", row["token"])
        self.assertTrue(self.a.operation("check", "one", replacement["token"])["valid"])
        public = json.dumps(self.a.status())
        self.assertFalse(any(token in public for token in (row["token"], replacement["token"])),
                         "Public status must not reveal either fixture token")

    def test_reissue_expired_submission_preserves_evidence_until_explicit_renewal(self):
        row = self.claim()
        receipt = self.committed_receipt()
        self.a.operation("submit", "one", row["token"], evidence=[receipt])
        with self.a.transaction() as db:
            db["tasks"]["one"]["expires_at"] = time.time() - 100
        before = self.fixture_row()
        result = self.a.reissue("one")
        for key in before.keys() - {"token", "history"}:
            self.assertEqual(result[key], before[key], key)
        self.assertEqual(result["state"], "submitted")
        self.assertTrue(self.a.status()["tasks"][0]["stale"])
        with self.assertRaisesRegex(c.CoordinationError, "stale"):
            self.a.operation("check", "one", result["token"])
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, task="takeover")
        renewed = self.a.operation("renew", "one", result["token"])
        self.assertGreater(renewed["expires_at"], time.time())
        self.assertEqual(renewed["evidence"], before["evidence"])
        self.assertTrue(self.a.operation("check", "one", result["token"])["valid"])

    def test_reissue_expired_active_claim_does_not_authorize_fresh_work(self):
        self.claim()
        with self.a.transaction() as db:
            db["tasks"]["one"]["expires_at"] = time.time() - 100
        before = self.fixture_row()
        result = self.a.reissue("one")
        self.assertEqual(result["state"], "active")
        self.assertEqual(result["expires_at"], before["expires_at"])
        self.assertEqual(result["heartbeat_at"], before["heartbeat_at"])
        with self.assertRaisesRegex(c.CoordinationError, "stale"):
            self.a.operation("check", "one", result["token"])
        with self.assertRaises(c.CoordinationError):
            self.claim(self.b, task="takeover")

    def test_reissue_requires_recorded_worktree_and_named_branch(self):
        self.claim()
        path = self.a.directory / "registry.json"
        before = path.read_bytes()
        with self.assertRaisesRegex(c.CoordinationError, "recorded worktree"):
            self.b.reissue("one")
        self.run_git("switch", "-c", "unrelated")
        with self.assertRaisesRegex(c.CoordinationError, "branch main"):
            self.a.reissue("one")
        self.run_git("switch", "--detach")
        with self.assertRaises(c.CoordinationError):
            self.a.reissue("one")
        self.assertTrue(path.read_bytes() == before, "Rejected reissue must not change the registry")
        self.run_git("switch", "main")
        self.assertEqual(self.a.reissue("one")["state"], "active")

    def test_reissue_refuses_released_claim_and_unknown_task(self):
        row = self.claim()
        self.a.operation("release", "one", row["token"])
        before = (self.a.directory / "registry.json").read_bytes()
        with self.assertRaisesRegex(c.CoordinationError, "released"):
            self.a.reissue("one")
        with self.assertRaisesRegex(c.CoordinationError, "Unknown task"):
            self.a.reissue("missing")
        self.assertTrue((self.a.directory / "registry.json").read_bytes() == before)
        self.assertNotEqual(self.cli("reissue", "--task", "one", "--ttl", "9999").returncode, 0)

    def test_old_schema_reader_accepts_reissue_and_committed_receipt_extensions(self):
        row = self.claim()
        self.a.operation("submit", "one", row["token"], evidence=[self.committed_receipt()])
        self.a.reissue("one")
        source = subprocess.run(["git", "-C", str(SCRIPT.parents[1]), "show",
                                 "861765ddb:scripts/coordination.py"], env=self.env,
                                check=True, capture_output=True, text=True).stdout
        old_script = Path(self.temp.name) / "old-coordination.py"
        old_script.write_text(source)
        result = self.cli("status", script=old_script)
        self.assertEqual(result.returncode, 0)
        row = json.loads(result.stdout)["tasks"][0]
        self.assertEqual(row["state"], "submitted")
        self.assertEqual(row["history"][-1]["operation"], "reissue")
        self.assertNotIn("token", row)
        current = self.fixture_row()
        result = self.cli("renew", "--task", "one", "--token", current["token"], script=old_script)
        self.assertEqual(result.returncode, 0)
        self.assertEqual(self.fixture_row()["evidence"], current["evidence"])
        self.assertTrue(self.a.operation("check", "one", current["token"])["valid"])

    def test_submission_rejects_untracked_dirty_and_index_only_evidence(self):
        row = self.claim()
        tracked = ("unstaged.txt", "staged.txt", "index-only.txt", "deleted.txt")
        for path in tracked:
            (self.root / path).write_text("HEAD receipt\n")
        self.commit_files(*tracked)
        for path in ("untracked.txt", "added.txt"):
            (self.root / path).write_text("not in HEAD\n")
        self.run_git("add", "added.txt")
        (self.root / "unstaged.txt").write_text("working tree differs\n")
        (self.root / "staged.txt").write_text("staged differs\n")
        self.run_git("add", "staged.txt")
        (self.root / "index-only.txt").write_text("index differs\n")
        self.run_git("add", "index-only.txt")
        (self.root / "index-only.txt").write_text("HEAD receipt\n")
        self.run_git("rm", "--cached", "deleted.txt")
        before = (self.a.directory / "registry.json").read_bytes()
        for path in ("untracked.txt", "added.txt", *tracked):
            with self.subTest(evidence=path), self.assertRaisesRegex(c.CoordinationError, "Evidence"):
                self.a.operation("submit", "one", row["token"], evidence=[path])
            self.assertTrue((self.a.directory / "registry.json").read_bytes() == before,
                            "Rejected evidence must leave the task active and unchanged")

    def test_submission_records_exact_committed_bytes_for_literal_colon_paths(self):
        row = self.claim()
        paths = ("receipt.txt", ":(literal)receipt.txt", "report:proof.json", "executable.txt")
        for path in paths:
            (self.root / path).write_bytes(b"kernel receipt\x00binary payload\n")
        (self.root / "executable.txt").chmod(0o755)
        self.commit_files(*paths)
        # An unrelated author's out-of-scope dirty file is not submitted evidence.
        (self.root / "unrelated.txt").write_text("preserve this other work\n")
        result = self.a.operation("submit", "one", row["token"], evidence=paths)
        head = self.run_git("rev-parse", "HEAD")
        self.assertEqual(result["head"], head)
        self.assertEqual(len(result["evidence"]), len(paths))
        for path, receipt in zip(paths, result["evidence"]):
            self.assertEqual(receipt, {"path": path, "head": head,
                                      "blob": self.run_git("hash-object", "--no-filters", "--", path),
                                      "sha256": hashlib.sha256((self.root / path).read_bytes()).hexdigest()})
        self.assertEqual((self.root / "unrelated.txt").read_text(), "preserve this other work\n")

    def test_evidence_paths_are_literal_regular_files_without_aliases(self):
        row = self.claim()
        self.committed_receipt()
        (self.root / "alias.txt").symlink_to("receipt.txt")
        (self.root / "dir-alias").symlink_to(self.root, target_is_directory=True)
        self.commit_files("alias.txt", "dir-alias")
        paths = ("../receipt.txt", str(self.root / "receipt.txt"), ".git/config", "receipt*.txt",
                 "receipt?.txt", "[r]eceipt.txt", "folder/../receipt.txt", "folder\\receipt.txt",
                 "alias.txt", "dir-alias/receipt.txt", ".", "missing.txt")
        before = (self.a.directory / "registry.json").read_bytes()
        for path in paths:
            with self.subTest(path=path), self.assertRaisesRegex(c.CoordinationError, "Evidence"):
                self.a.operation("submit", "one", row["token"], evidence=[path])
            self.assertTrue((self.a.directory / "registry.json").read_bytes() == before)

    def test_committed_receipt_and_reissue_audit_corruption_fail_closed(self):
        row = self.claim()
        self.a.operation("submit", "one", row["token"], evidence=[self.committed_receipt()])
        self.a.reissue("one")
        path = self.a.directory / "registry.json"
        original = json.loads(path.read_text())
        mutations = (("evidence", "head", "f" * 40), ("evidence", "blob", None),
                     ("evidence", "path", "*.txt"), ("history", "operation", "takeover"),
                     ("history", "action", "handoff"), ("history", "branch", ""),
                     ("history", "actor", " \t"), ("history", "cwd", "relative"),
                     ("history", "cwd", None))
        for section, field, value in mutations:
            with self.subTest(section=section, field=field):
                bad = copy.deepcopy(original)
                bad["tasks"]["one"][section][-1][field] = value
                raw = json.dumps(bad)
                path.write_text(raw)
                with self.assertRaises(c.CoordinationError):
                    self.a.status()
                with self.assertRaises(c.CoordinationError):
                    self.claim(self.b, task="unrelated", path="other.lean")
                self.assertTrue(path.read_text() == raw, "Corruption must not be rewritten")

    def test_explicit_root_ignores_poisoned_git_environment(self):
        row = self.claim()
        receipt = self.committed_receipt()
        poison = dict(self.env, GIT_DIR=str(self.other / ".git"), GIT_WORK_TREE=str(self.other),
                      GIT_INDEX_FILE=str(Path(self.temp.name) / "foreign.index"),
                      GIT_COMMON_DIR=str(Path(self.temp.name) / "foreign-common"),
                      GIT_OBJECT_DIRECTORY=str(Path(self.temp.name) / "foreign-objects"),
                      GIT_CONFIG_COUNT="1", GIT_CONFIG_KEY_0="core.bare", GIT_CONFIG_VALUE_0="true")
        with patch.dict(os.environ, poison, clear=True):
            registry = c.Registry(self.root)
            self.assertEqual(registry.root, self.root)
            self.assertTrue(registry.operation("check", "one", row["token"])["valid"])
        result = self.cli("submit", "--task", "one", "--token", row["token"],
                          "--evidence", receipt, env=poison)
        self.assertEqual(result.returncode, 0)
        self.assertEqual(json.loads(result.stdout)["head"], self.run_git("rev-parse", "HEAD"))
        self.assertFalse((Path(self.temp.name) / "foreign.index").exists())
        self.assertFalse((Path(self.temp.name) / "foreign-common").exists())

    def test_reissue_requires_actor_and_actual_caller_inside_recorded_worktree(self):
        self.claim()
        path = self.a.directory / "registry.json"
        before = path.read_bytes()
        for actor in (None, "", " \t"):
            env = dict(self.env)
            if actor is None:
                env.pop("PHYSPROOF_AGENT", None)
            else:
                env["PHYSPROOF_AGENT"] = actor
            result = self.cli("reissue", "--task", "one", env=env)
            self.assertEqual(result.returncode, 1)
            self.assertIn("PHYSPROOF_AGENT", json.loads(result.stdout)["error"])
            self.assertTrue(path.read_bytes() == before)
        prefix_sibling = self.root.with_name(self.root.name + "-sibling")
        prefix_sibling.mkdir()
        alias_outside = self.root / "outside-alias"
        alias_outside.symlink_to(self.other, target_is_directory=True)
        for caller in (self.other, self.root.parent, prefix_sibling, alias_outside):
            with self.subTest(caller=caller):
                result = self.cli("reissue", "--task", "one", root=self.root, cwd=caller)
                self.assertEqual(result.returncode, 1)
                self.assertIn("caller cwd", json.loads(result.stdout)["error"])
                self.assertTrue(path.read_bytes() == before)
        nested = self.root / "nested" / "directory"
        nested.mkdir(parents=True)
        result = self.cli("reissue", "--task", "one", root=self.root, cwd=nested)
        self.assertEqual(result.returncode, 0)
        event = json.loads(result.stdout)["history"][-1]
        self.assertEqual(event["cwd"], str(nested))
        self.assertEqual(event["actor"], "Fixture worker")

    def test_legacy_reissue_audit_without_caller_fields_remains_readable(self):
        self.claim()
        self.a.reissue("one")
        path = self.a.directory / "registry.json"
        db = json.loads(path.read_text())
        event = db["tasks"]["one"]["history"][-1]
        del event["actor"], event["cwd"]
        path.write_text(json.dumps(db))
        self.assertEqual(self.a.status()["tasks"][0]["state"], "active")

    def test_submit_rechecks_head_after_reading_evidence(self):
        row = self.claim()
        receipt = self.committed_receipt()
        path = self.a.directory / "registry.json"
        before = path.read_bytes()
        read_receipt = c.committed_evidence

        def move_head(*args):
            result = read_receipt(*args)
            self.run_git("commit", "--allow-empty", "-qm", "concurrent head advance")
            return result

        with patch.object(c, "committed_evidence", side_effect=move_head):
            with self.assertRaisesRegex(c.CoordinationError, "HEAD changed"):
                self.a.operation("submit", "one", row["token"], evidence=[receipt])
        self.assertTrue(path.read_bytes() == before)

    def test_submit_rechecks_branch_even_when_head_is_unchanged(self):
        row = self.claim()
        receipt = self.committed_receipt()
        path = self.a.directory / "registry.json"
        before = path.read_bytes()
        head = self.run_git("rev-parse", "HEAD")
        read_receipt = c.committed_evidence

        def change_branch(*args):
            result = read_receipt(*args)
            self.run_git("switch", "-c", "concurrent-branch")
            return result

        with patch.object(c, "committed_evidence", side_effect=change_branch):
            with self.assertRaisesRegex(c.CoordinationError, "branch main"):
                self.a.operation("submit", "one", row["token"], evidence=[receipt])
        self.assertEqual(self.run_git("rev-parse", "HEAD"), head)
        self.assertTrue(path.read_bytes() == before)

    def test_production_git_helper_strips_inherited_git_variables(self):
        poison = {"GIT_DIR": str(self.other / ".git"),
                  "GIT_WORK_TREE": str(self.other),
                  "GIT_INDEX_FILE": str(Path(self.temp.name) / "foreign.index"),
                  "GIT_OBJECT_DIRECTORY": str(Path(self.temp.name) / "missing-objects"),
                  "GIT_CONFIG_COUNT": "1", "GIT_CONFIG_KEY_0": "core.bare",
                  "GIT_CONFIG_VALUE_0": "true", "GIT_TRACE": "1",
                  "GIT_OPTIONAL_LOCKS": "1", "GIT_UNKNOWN_FUTURE_VARIABLE": "poison"}
        run = subprocess.run
        calls = []

        def inspect_run(*args, **kwargs):
            calls.append(kwargs["env"])
            return run(*args, **kwargs)

        with patch.dict(os.environ, poison), patch.object(c.subprocess, "run", side_effect=inspect_run):
            self.assertEqual(c.identity(self.root)[0], self.root)
        self.assertTrue(calls)
        for env in calls:
            self.assertEqual({k: v for k, v in env.items() if k.startswith("GIT_")},
                             {"GIT_OPTIONAL_LOCKS": "0"})
            self.assertEqual(env["PHYSPROOF_AGENT"], "Fixture worker")

    def test_replace_ref_cannot_forge_committed_evidence_bytes(self):
        row = self.claim()
        receipt = self.committed_receipt()
        original_blob = self.run_git("rev-parse", f"HEAD:{receipt}")
        (self.root / "forged.txt").write_bytes(b"forged replacement evidence\n")
        forged_blob = self.run_git("hash-object", "-w", "--", "forged.txt")
        self.run_git("replace", original_blob, forged_blob)
        (self.root / receipt).write_bytes((self.root / "forged.txt").read_bytes())
        # Suppress Git's ordinary dirt signal to exercise blob byte verification.
        self.run_git("update-index", "--assume-unchanged", receipt)
        before = (self.a.directory / "registry.json").read_bytes()
        with self.assertRaisesRegex(c.CoordinationError, "Evidence bytes differ"):
            self.a.operation("submit", "one", row["token"], evidence=[receipt])
        self.assertTrue((self.a.directory / "registry.json").read_bytes() == before)

    def test_cli_status_slimming_flags_and_released_history_omission(self):
        closed = self.claim(task="closed-one", path="proof/Closed.lean")
        self.a.operation("release", "closed-one", closed["token"])
        active = self.claim(task="active-one", path="proof/Active.lean")
        self.assertTrue(active["token"])

        def by_task(payload):
            return {row["task"]: row for row in payload["tasks"]}

        # Python API preserves full history on released tasks.
        py_map = by_task(self.a.status())
        self.assertIn("history", py_map["closed-one"])
        self.assertIn("history", py_map["active-one"])

        # Default CLI status omits history on released tasks while keeping all task keys.
        default_map = by_task(json.loads(self.cli("status").stdout))
        self.assertEqual(set(default_map), {"closed-one", "active-one"})
        self.assertNotIn("history", default_map["closed-one"])
        self.assertIn("history", default_map["active-one"])

        # --full restores history on closed tasks.
        full_map = by_task(json.loads(self.cli("status", "--full").stdout))
        self.assertIn("history", full_map["closed-one"])

        # --active filters out closed (released/integrated) tasks.
        active_map = by_task(json.loads(self.cli("status", "--active").stdout))
        self.assertEqual(set(active_map), {"active-one"})

        # --task selects a single task (with full history unless --compact).
        single_map = by_task(json.loads(self.cli("status", "--task", "closed-one").stdout))
        self.assertEqual(set(single_map), {"closed-one"})
        self.assertIn("history", single_map["closed-one"])

        # --compact stays under 5 KB and includes summary counts without history.
        compact_raw = self.cli("status", "--compact").stdout
        self.assertLess(len(compact_raw.encode("utf-8")), 5000)
        compact_out = json.loads(compact_raw)
        self.assertEqual(compact_out["summary"]["released"], 1)
        self.assertEqual(compact_out["summary"]["active"], 1)
        compact_map = by_task(compact_out)
        self.assertEqual(set(compact_map), {"active-one"})
        self.assertNotIn("history", compact_map["active-one"])

    def test_cli_claim_refuses_seat_owner_on_primary_main_checkout(self):
        head = self.run_git("rev-parse", "HEAD")
        refused = self.cli(
            "claim", "--task", "gemini-main-test-2026-11-11",
            "--owner", "Gemini 4 Argon (Antigravity worker)",
            "--base", head, "--scope", "proof/MainRefused.lean",
        )
        self.assertNotEqual(refused.returncode, 0)
        self.assertIn("main", json.loads(refused.stdout)["error"])

        allowed_env = dict(self.env, PHYSPROOF_ALLOW_MAIN_CLAIM="1")
        allowed = self.cli(
            "claim", "--task", "gemini-main-override-2026-11-11",
            "--owner", "Gemini 4 Argon (Antigravity worker)",
            "--base", head, "--scope", "proof/MainOverride.lean",
            env=allowed_env,
        )
        self.assertEqual(allowed.returncode, 0, allowed.stdout + allowed.stderr)

    def test_archive_rotates_old_released_tasks_secret_free_and_blocks_id_reuse(self):
        from datetime import datetime, timedelta, timezone

        old_row = self.claim(task="old-closed", path="proof/OldClosed.lean")
        old_token = old_row["token"]
        self.a.operation("release", "old-closed", old_token)

        recent_row = self.claim(task="recent-closed", path="proof/RecentClosed.lean")
        self.a.operation("release", "recent-closed", recent_row["token"])

        live_row = self.a.claim("live-active", "Codex", ["proof/LiveActive.lean"], dependencies=["old-closed"])
        self.assertTrue(live_row["token"])

        # Backdate `old-closed` released_at to 10 days ago inside the sandbox registry.
        reg_path = self.a.directory / "registry.json"
        db = json.loads(reg_path.read_text())
        ten_days_ago = (datetime.now(timezone.utc) - timedelta(days=10)).isoformat()
        db["tasks"]["old-closed"]["released_at"] = ten_days_ago
        reg_path.write_text(json.dumps(db, indent=2) + "\n")

        # 1) --dry-run reports 1 eligible task and writes nothing.
        dry = json.loads(self.cli("archive", "--older-than-days", "7", "--dry-run").stdout)
        self.assertEqual(dry["mode"], "dry-run")
        self.assertEqual(dry["archived_tasks"], ["old-closed"])
        self.assertFalse((self.a.directory / "archive.jsonl").exists())

        self.assertEqual(dry["live_dependency_tasks"], ["old-closed"])

        # 1b) `live-active` depends on `old-closed`. Applying without the explicit
        # flag is refused and writes nothing: an older coordination.py would then
        # reject the whole registry.
        refused = self.cli("archive", "--older-than-days", "7")
        self.assertNotEqual(refused.returncode, 0)
        self.assertIn("allow-live-dependencies", refused.stdout + refused.stderr)
        self.assertFalse((self.a.directory / "archive.jsonl").exists())
        self.assertIn("old-closed", json.loads(reg_path.read_text())["tasks"])

        # 2) Apply archive rotation: moves `old-closed` to archive.jsonl without token.
        applied = json.loads(
            self.cli("archive", "--older-than-days", "7", "--allow-live-dependencies").stdout)
        self.assertEqual(applied["mode"], "apply")
        self.assertEqual(applied["archived_tasks"], ["old-closed"])
        self.assertEqual(applied["remaining_tasks"], 2)

        arch_path = self.a.directory / "archive.jsonl"
        arch_raw = arch_path.read_text(encoding="utf-8")
        self.assertNotIn(old_token, arch_raw)
        arch_lines = [json.loads(ln) for ln in arch_raw.splitlines() if ln.strip()]
        self.assertEqual(len(arch_lines), 1)
        self.assertNotIn("token", arch_lines[0])
        self.assertEqual(arch_lines[0]["task"], "old-closed")

        # 3) Default status omits archived tasks; --include-archived, --full, and --task include them!
        default_ids = {r["task"] for r in json.loads(self.cli("status").stdout)["tasks"]}
        self.assertEqual(default_ids, {"recent-closed", "live-active"})

        inc_ids = {r["task"] for r in json.loads(self.cli("status", "--include-archived").stdout)["tasks"]}
        self.assertEqual(inc_ids, {"old-closed", "recent-closed", "live-active"})

        full_map = {r["task"]: r for r in json.loads(self.cli("status", "--full").stdout)["tasks"]}
        self.assertEqual(set(full_map), {"old-closed", "recent-closed", "live-active"})
        self.assertIn("history", full_map["old-closed"])

        task_map = {r["task"]: r for r in json.loads(self.cli("status", "--task", "old-closed").stdout)["tasks"]}
        self.assertEqual(set(task_map), {"old-closed"})
        self.assertIn("history", task_map["old-closed"])

        # 4) Reusing an archived task ID in `claim` or `disposition` is refused!
        with self.assertRaisesRegex(c.CoordinationError, "Task ID already exists in archived registry"):
            self.claim(task="old-closed", path="proof/ReuseAttempt.lean")

        receipt = "META/recover-note.md"
        (self.root / "META").mkdir(exist_ok=True)
        (self.root / receipt).write_text("note\n")
        integ_env = dict(self.env, PHYSPROOF_COORDINATION_ROLE="integrator", PHYSPROOF_AGENT="Integrator")
        disp = self.cli(
            "recover", "--task", "old-closed",
            "--authorization", "Mischa test",
            "--reason", "already archived",
            "--evidence", receipt,
            env=integ_env,
        )
        self.assertNotEqual(disp.returncode, 0)
        self.assertIn("Task has already been released", json.loads(disp.stdout)["error"])

        # 5) Claiming a new task depending on an archived task succeeds cleanly.
        dep_child = self.a.claim("child-of-archived", "Codex", ["proof/Child.lean"], dependencies=["old-closed"])
        self.assertEqual(dep_child["dependencies"], ["old-closed"])


if __name__ == "__main__":
    unittest.main()
