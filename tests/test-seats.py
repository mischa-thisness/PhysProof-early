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
from contextlib import closing
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import sqlite3
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SEATS = ROOT / "scripts/seats.py"
SPEC = importlib.util.spec_from_file_location("seats", SEATS)
seats = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(seats)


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
        self.argument_process = subprocess.Popen(
            [sys.executable, "-c", "import time; time.sleep(30)", ".lake"], cwd=self.claude)
        self.procs.append(self.argument_process)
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
        self.assertIsNone(self.argument_process.poll(), "argument-mention control must be alive")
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


class GeminiVisibility(unittest.TestCase):
    def test_real_executable_patterns_and_argument_false_positives(self):
        self.assertEqual(seats.agent_of("/opt/Antigravity/antigravity"), "Antigravity")
        self.assertEqual(seats.agent_of("/opt/Antigravity/antigravity --type=zygote"), "Antigravity")
        self.assertEqual(seats.agent_of("/usr/bin/node /home/u/.local/lib/node_modules/"
                                       "@google/gemini-cli/bundle/gemini.js"), "Gemini CLI")
        self.assertEqual(seats.agent_of("/home/u/.local/bin/gemini"), "Gemini CLI")
        for cmd in ("", "rg antigravity", "bash -c gemini", "python3 arbitrary/gemini.js",
                    "node arbitrary/gemini.js", "echo /opt/Antigravity/antigravity"):
            self.assertIsNone(seats.agent_of(cmd), cmd)

    def test_app_ancestry_maps_only_observed_child_cwd_and_redacts_arguments(self):
        table = {
            1: (0, "/opt/Antigravity/antigravity --token APP_SECRET", "/home/user"),
            2: (1, "/opt/Antigravity/resources/bin/language_server --csrf-token SECRET", "/home/user"),
            3: (2, "bash scripts/lake-build.sh --token BUILD_SECRET", "/project/worker"),
            4: (2, "bash -c echo token=ARG_SECRET", "/project/main"),
        }
        report = seats.processes(["/project/main", "/project/worker", "/project/other"], table)
        self.assertEqual(report["/project/worker"]["agents"], ["Antigravity"])
        self.assertEqual(report["/project/main"]["agents"], ["Antigravity"])
        self.assertEqual(report["/project/other"]["agents"], [])
        self.assertEqual(report["/project/worker"]["processes"],
                         [{"pid": 3, "cmd": "bash lake-build.sh"}])
        self.assertNotIn("SECRET", json.dumps(report))
        only_app = seats.processes(["/project/main"], {1: table[1], 2: table[2]})
        self.assertEqual(only_app["/project/main"]["agents"], [])

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="physproof-antigravity-")
        self.base = Path(self.tmp.name)
        self.repo = self.base / "project with space"
        self.worker = self.repo / ".gemini/worktrees/worker"
        self.worker.mkdir(parents=True)
        self.db = self.base / "conversation_summaries.db"
        with closing(sqlite3.connect(self.db)) as conn, conn:
            conn.execute("""CREATE TABLE conversation_summaries (
                conversation_id TEXT, title TEXT, last_modified_time TEXT, workspace_uris TEXT,
                status TEXT, not_fully_idle NUMERIC, killed NUMERIC, parent_conversation_id TEXT,
                preview TEXT, raw_summary BLOB)""")

    def tearDown(self):
        self.tmp.cleanup()

    def add(self, cid, paths=None, **overrides):
        data = dict(conversation_id=cid, title="Synthetic research", last_modified_time="2020-01-01",
                    workspace_uris=json.dumps(paths or [self.repo.as_uri()]),
                    status="CASCADE_RUN_STATUS_RUNNING", not_fully_idle=1, killed=0,
                    parent_conversation_id="", preview="PRIVATE_PREVIEW", raw_summary=b"PRIVATE_BLOB")
        data.update(overrides)
        with closing(sqlite3.connect(self.db)) as conn, conn:
            conn.execute("INSERT INTO conversation_summaries VALUES (?,?,?,?,?,?,?,?,?,?)", list(data.values()))

    def test_exact_workspace_metadata_is_separate_stale_bounded_and_read_only(self):
        self.add("root", title="Research\n\x1b[31m" + "x" * 300, killed=1)
        self.add("child", [self.worker.as_uri() + "/"], parent_conversation_id="root", status="UNKNOWN")
        self.add("other", [(self.base / "unrelated").as_uri()], title="UNRELATED_TITLE")
        self.add("prefix", [(self.base / "project with space-other").as_uri()], title="PREFIX_TITLE")
        self.add("remote", ["file://other-host" + str(self.repo)], title="REMOTE_TITLE")
        self.add("bad", workspace_uris="broken JSON", title="MALFORMED_TITLE")
        before = (self.db.read_bytes(), self.db.stat().st_mtime_ns, sorted(self.base.iterdir()))
        result = seats.antigravity_metadata([self.repo, self.worker], self.db)
        self.assertEqual(result["availability"], "available")
        self.assertFalse(result["status_is_live"])
        self.assertFalse(result["establishes_ownership"])
        rows = {r["conversation_id"]: r for r in result["sessions"]}
        self.assertEqual(set(rows), {"root", "child"})
        self.assertEqual(rows["root"]["workspace_paths"], [str(self.repo)])
        self.assertEqual(rows["child"]["workspace_paths"], [str(self.worker)])
        self.assertEqual(rows["root"]["last_modified_time"], "2020-01-01")
        self.assertTrue(rows["root"]["stored_killed"])
        self.assertEqual(rows["child"]["stored_status"], "UNKNOWN")
        self.assertEqual(len(rows["root"]["title"]), 160)
        self.assertNotIn("\x1b", rows["root"]["title"])
        self.assertNotIn("\n", rows["root"]["title"])
        for marker in ("PRIVATE", "UNRELATED", "PREFIX", "REMOTE", "MALFORMED"):
            self.assertNotIn(marker, json.dumps(result))
        self.assertEqual(before, (self.db.read_bytes(), self.db.stat().st_mtime_ns,
                                  sorted(self.base.iterdir())))

    def test_missing_corrupt_or_new_schema_is_unavailable_not_empty_success(self):
        missing = self.base / "missing.db"
        result = seats.antigravity_metadata([self.repo], missing)
        self.assertEqual(result["reason"], "summary_database_missing")
        self.assertFalse(missing.exists())
        self.db.write_bytes(b"not a database")
        result = seats.antigravity_metadata([self.repo], self.db)
        self.assertEqual(result["availability"], "unavailable")
        self.assertEqual(result["reason"], "DatabaseError")
        self.db.unlink()
        with closing(sqlite3.connect(self.db)) as conn, conn:
            conn.execute("CREATE TABLE new_schema (id TEXT)")
        self.assertEqual(seats.antigravity_metadata([self.repo], self.db)["reason"], "OperationalError")

    def test_active_wal_is_unavailable_and_checkpointed_wal_mode_creates_no_sidecars(self):
        self.add("root")
        conn = sqlite3.connect(self.db)
        try:
            conn.execute("PRAGMA journal_mode=WAL")
            conn.execute("UPDATE conversation_summaries SET title='uncheckpointed'")
            conn.commit()
            wal = Path(str(self.db) + "-wal")
            before = (self.db.read_bytes(), wal.read_bytes())
            result = seats.antigravity_metadata([self.repo], self.db)
            self.assertEqual(result["reason"], "uncheckpointed_wal_present")
            self.assertEqual(before, (self.db.read_bytes(), wal.read_bytes()))
        finally:
            conn.close()
        before = sorted(self.base.iterdir())
        result = seats.antigravity_metadata([self.repo], self.db)
        self.assertEqual(result["availability"], "available")
        self.assertEqual(result["sessions"][0]["title"], "uncheckpointed")
        self.assertEqual(before, sorted(self.base.iterdir()))

    def test_cli_cache_access_is_opt_in_and_metadata_does_not_mark_process_busy(self):
        self.add("root")
        table = {1: (0, "/opt/Antigravity/antigravity", "/home/user")}
        self.assertEqual(seats.processes([str(self.repo)], table)[str(self.repo)]["agents"], [])
        self.assertTrue(seats.antigravity_metadata([self.repo], self.db)["sessions"])
        # The default report must not open any application database.
        with patch.object(seats, "antigravity_metadata", side_effect=AssertionError("not opted in")), \
             patch.object(sys, "argv", ["seats.py", "--json"]), \
             patch.object(seats, "git", return_value=str(self.repo)), \
             patch.object(seats, "worktrees", return_value=[]), \
             patch.object(seats, "process_table", return_value={}), \
             patch("sys.stdout"):
            seats.main()

    def test_cli_opt_in_renders_cache_and_observed_app_without_checkout_activity(self):
        self.add("root", title="Synthetic session")
        fixture_home = self.base / "home"
        app_db = fixture_home / ".gemini/antigravity/conversation_summaries.db"
        app_db.parent.mkdir(parents=True)
        shutil.copyfile(self.db, app_db)
        out = io.StringIO()
        row = {"path": str(self.repo), "branch": "main", "agents": [], "processes": [],
               "session_number": "4", "newest_journal": 4, "uncommitted": 0}
        with patch.object(sys, "argv", ["seats.py", "--antigravity"]), \
             patch.object(seats, "git", return_value=str(self.repo)), \
             patch.object(seats, "worktrees", return_value=[{"path": str(self.repo)}]), \
             patch.object(seats, "describe", return_value=row), \
             patch.object(seats, "process_table", return_value={
                 1: (0, "/opt/Antigravity/antigravity", str(fixture_home))}), \
             patch.object(Path, "home", return_value=fixture_home), \
             patch("sys.stdout", out):
            seats.main()
        text = out.getvalue()
        self.assertIn("Synthetic session [root]", text)
        self.assertIn("checkpoint only; not live activity or ownership", text)
        self.assertIn("app process observed: True", text)
        self.assertIn("2020-01-01", text)
        self.assertNotIn("agent process ancestry observed here", text)
        self.assertNotIn("PRIVATE", text)

    def test_database_change_during_read_invalidates_snapshot(self):
        self.add("root")
        real_connect = sqlite3.connect
        db = self.db

        class ChangingConnection(sqlite3.Connection):
            def execute(self, sql, *args, **kwargs):
                result = super().execute(sql, *args, **kwargs)
                if sql.startswith("SELECT"):
                    stat = db.stat()
                    os.utime(db, ns=(stat.st_atime_ns, stat.st_mtime_ns + 1))
                return result

        def changing_connect(*args, **kwargs):
            return real_connect(*args, **kwargs, factory=ChangingConnection)

        with patch.object(sqlite3, "connect", side_effect=changing_connect):
            result = seats.antigravity_metadata([self.repo], self.db)
        self.assertEqual(result["availability"], "unavailable")
        self.assertEqual(result["reason"], "summary_database_changed_during_read")
        self.assertEqual(result["sessions"], [])


class SeatsParallelAndCache(unittest.TestCase):
    def test_parallel_describe_preserves_order_and_caches_clean_journal_scans(self):
        with tempfile.TemporaryDirectory(prefix="physproof-seats-cache-") as td:
            base = Path(td)
            repo = base / "main"
            subprocess.run(["git", "init", "-q", "-b", "main", str(repo)], check=True)
            git(repo, "config", "user.email", "test@example.invalid")
            git(repo, "config", "user.name", "test")
            (repo / "JOURNAL").mkdir()
            (repo / "JOURNAL/session-010.md").write_text("# Session 10\n\nAuthor: Claude Fable\n")
            git(repo, "add", ".")
            git(repo, "commit", "-q", "-m", "init")

            wt_paths = []
            for idx in range(5):
                wt = base / f"wt-{idx}"
                git(repo, "worktree", "add", "-q", "-b", f"gemini/wt-{idx}", str(wt), "main")
                wt_paths.append(wt)
            # Dirty JOURNAL in wt-2 must bypass the clean HEAD:JOURNAL tree cache.
            (wt_paths[2] / "JOURNAL/session-011.md").write_text("# Session 11\n\nAuthor: Gemini 4 Argon\n")

            seats._JOURNAL_CACHE.clear()
            raw = subprocess.run(
                [sys.executable, str(SEATS), "--json"],
                cwd=repo, capture_output=True, text=True, check=True,
            ).stdout
            report = json.loads(raw)
            expected_order = [w["path"] for w in seats.worktrees(repo)]
            actual_order = [row["path"] for row in report["checkouts"]]
            self.assertEqual(actual_order, expected_order)
            by_path = {row["path"]: row for row in report["checkouts"]}
            self.assertEqual(by_path[str(wt_paths[0].resolve())]["newest_journal"], 10)
            self.assertEqual(by_path[str(wt_paths[2].resolve())]["newest_journal"], 11)
            self.assertIn("Gemini 4 Argon", by_path[str(wt_paths[2].resolve())]["journal_author"])

            # Verify in-process cache populates once for clean checkouts sharing HEAD:JOURNAL.
            seats._JOURNAL_CACHE.clear()
            self.assertEqual(seats.newest_journal(wt_paths[0], status=""), (10, "Claude Fable"))
            self.assertEqual(len(seats._JOURNAL_CACHE), 1)
            with patch.object(os, "scandir", side_effect=AssertionError("clean checkout must hit tree cache")):
                self.assertEqual(seats.newest_journal(wt_paths[1], status=""), (10, "Claude Fable"))


if __name__ == "__main__":
    unittest.main()
