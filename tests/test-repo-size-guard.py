#!/usr/bin/env python3
"""scripts/check-repo-size.py rejects new bulk logs, gzip bundles, Lean build
products and >1 MiB files in the evidence archive, and nothing else.

Offline. The staged-change cases run in a throwaway git repository.
"""
import importlib.util
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts" / "check-repo-size.py"

spec = importlib.util.spec_from_file_location("check_repo_size", SCRIPT)
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)

MIB = 1024 * 1024


class Rules(unittest.TestCase):
    def test_rejected(self):
        for path, size in (("PhysProof/X.olean", 10), ("META/a/b/X.ilean", 10),
                           ("META/r/full-build.log", 10), ("JOURNAL/x.console", 10),
                           ("META/r/tree.json.gz", 10), ("META/r/big.json", MIB + 1),
                           ("JOURNAL/big.md", 2 * MIB), ("META/r/BUILD.LOG", 1)):
            self.assertIsNotNone(guard.violation(path, size), path)

    def test_allowed(self):
        for path, size in (("META/r/receipt.json", MIB), ("META/r/notes.md", 100),
                           ("scripts/tool.log.py", 10), ("docs/big.md", 5 * MIB),
                           ("dashboard/x.gz", 10), ("METADATA/a.log", 10)):
            self.assertIsNone(guard.violation(path, size), path)

    def test_allowlist(self):
        patterns = guard.load_allowlist("# c\n\nMETA/keep-*/replay.log  # why\n")
        self.assertEqual(patterns, ["META/keep-*/replay.log"])
        self.assertTrue(guard.allowed("META/keep-2026/replay.log", patterns))
        self.assertTrue(guard.allowed("META/keep-a/b/replay.log", patterns))
        self.assertFalse(guard.allowed("META/other/replay.log", patterns))


class Staged(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.repo = Path(self.tmp.name)
        self.git("init", "-q")
        self.write("META/old/full-build.log", b"old\n")
        self.git("add", "-A")
        self.git("-c", "user.name=t", "-c", "user.email=t@example.invalid",
                 "commit", "-q", "-m", "init")

    def tearDown(self):
        self.tmp.cleanup()

    def git(self, *args):
        subprocess.run(["git", *args], cwd=self.repo, check=True, capture_output=True)

    def write(self, path, body):
        (self.repo / path).parent.mkdir(parents=True, exist_ok=True)
        (self.repo / path).write_bytes(body)

    def run_guard(self, *args, env=None):
        return subprocess.run([sys.executable, str(SCRIPT), *args], cwd=self.repo,
                              capture_output=True, text=True,
                              env={**os.environ, **(env or {})})

    def test_clean_and_existing_files_pass(self):
        self.write("META/old/full-build.log", b"changed\n")
        self.write("META/new/receipt.json", b"{}\n")
        self.git("add", "-A")
        self.assertEqual(self.run_guard().returncode, 0)

    def test_rename_is_not_an_addition(self):
        (self.repo / "META/moved").mkdir(parents=True)
        self.git("mv", "META/old/full-build.log", "META/moved/full-build.log")
        self.assertEqual(self.run_guard().returncode, 0)

    def test_moving_bulk_into_archive_is_an_addition(self):
        self.write("docs/full-build.log", b"x\n" * 40)
        self.git("add", "-A")
        self.git("-c", "user.name=t", "-c", "user.email=t@example.invalid",
                 "commit", "-q", "-m", "outside")
        (self.repo / "META/moved").mkdir(parents=True)
        self.git("mv", "docs/full-build.log", "META/moved/full-build.log")
        result = self.run_guard()
        self.assertEqual(result.returncode, 1)
        self.assertIn("META/moved/full-build.log", result.stderr)

    def test_growth_past_limit_blocked(self):
        self.write("META/old/notes.md", b"small\n")
        self.git("add", "-A")
        self.git("-c", "user.name=t", "-c", "user.email=t@example.invalid",
                 "commit", "-q", "-m", "small")
        self.write("META/old/notes.md", b"0" * (MIB + 1))
        self.git("add", "-A")
        result = self.run_guard()
        self.assertEqual(result.returncode, 1)
        self.assertIn("grew past 1 MiB", result.stderr)

    def test_lowercase_archive_dir_blocked(self):
        self.assertIsNotNone(guard.violation("meta/new/full-build.log", 1))
        self.assertIsNotNone(guard.violation("Journal/big.json", MIB + 1))

    def test_new_log_and_large_file_blocked(self):
        self.write("META/new/full-build.log", b"x\n")
        self.write("JOURNAL/huge.json", b"0" * (MIB + 1))
        self.write("docs/huge.md", b"0" * (MIB + 1))
        self.git("add", "-A")
        result = self.run_guard()
        self.assertEqual(result.returncode, 1)
        self.assertIn("META/new/full-build.log", result.stderr)
        self.assertIn("JOURNAL/huge.json", result.stderr)
        self.assertNotIn("docs/huge.md", result.stderr)
        self.assertEqual(self.run_guard(env={"SKIP_REPO_SIZE_CHECK": "1"}).returncode, 0)

    def test_staged_allowlist_admits(self):
        self.write("META/new/full-build.log", b"x\n")
        self.write("scripts/repo-size-allowlist.txt", b"META/new/full-build.log\n")
        self.git("add", "-A")
        self.assertEqual(self.run_guard().returncode, 0)

    def test_range_mode(self):
        self.write("META/new/A.olean", b"\0")
        self.git("add", "-A")
        self.git("-c", "user.name=t", "-c", "user.email=t@example.invalid",
                 "commit", "-q", "-m", "add")
        result = self.run_guard("--range", "HEAD~1..HEAD")
        self.assertEqual(result.returncode, 1)
        self.assertIn("META/new/A.olean", result.stderr)


if __name__ == "__main__":
    unittest.main()
