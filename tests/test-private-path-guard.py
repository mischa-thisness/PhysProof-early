#!/usr/bin/env python3
"""The public tree carries no personal/operational archives, and the
pre-commit guard (scripts/check-private-paths.py) rejects their return.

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
SCRIPT = ROOT / "scripts" / "check-private-paths.py"

spec = importlib.util.spec_from_file_location("check_private_paths", SCRIPT)
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)

# Built from parts so this file never contains a private address itself.
LAN = ".".join(["192", "168", "7", "42"])
TEN = ".".join(["10", "0", "0", "5"])
MID = ".".join(["172", "20", "1", "9"])
TAIL = ".".join(["100", "101", "3", "7"])


class DenyList(unittest.TestCase):
    def test_denied(self):
        for p in ("META/migrated-context/README.md",
                  "META/migrated-context/a/b/c.md",
                  "JOURNAL/activity-archive/activity-2026-04.log",
                  ".claude/sessions/2026-03-13-1156.md",
                  "./.claude/sessions/x.md",
                  "report.html",
                  "META\\migrated-context\\x.md"):
            self.assertTrue(guard.is_denied_path(p), p)

    def test_allowed(self):
        for p in ("META/migrated-context.md",
                  "META/audit-2026-09-03/DIGEST-critical-major.md",
                  "JOURNAL/activity.log",
                  "JOURNAL/session-198.md",
                  ".claude/settings.json",
                  ".claude/hooks/sorry-db-guard.sh",
                  "docs/report.html",
                  "reports/report.html.md"):
            self.assertFalse(guard.is_denied_path(p), p)


class Addresses(unittest.TestCase):
    def test_private_ranges(self):
        for a in (LAN, TEN, MID, TAIL):
            self.assertEqual(guard.find_private_addresses(f"host ({a}), x"), [a])
            self.assertEqual(guard.find_private_addresses(f"http://{a}:8123/"), [a])

    def test_not_addresses(self):
        for s in ("127.0.0.1", "100.100.100.100", "8.8.8.8", "172.32.0.1",
                  "100.63.0.1", "100.128.0.1",
                  "v" + TEN, "1." + TEN, TEN + ".7", "192.168.300.1",
                  "<lan-ip>", "Lean 4.36.0", "Windows 10.0.26200",
                  "doi:10.1103/PhysRevD.10.1234"):
            self.assertEqual(guard.find_private_addresses(s), [], s)

    def test_scan_reports_only_added_lines(self):
        diff = "\n".join([
            "diff --git a/docs/a.md b/docs/a.md",
            "--- a/docs/a.md",
            "+++ b/docs/a.md",
            "@@ -3,2 +3,3 @@",
            f"-old {LAN}",
            "+fine line",
            f"+router at {LAN}",
            f"+gateway {TEN}",
            "diff --git a/x b/x",
            "--- a/x",
            "+++ /dev/null",
            "@@ -1 +0,0 @@",
            f"-{LAN}",
        ])
        self.assertEqual(guard.scan_added_lines(diff),
                         [("docs/a.md", 4), ("docs/a.md", 5)])

    def test_scan_keeps_file_when_content_looks_like_a_header(self):
        # Added "++ ..." and removed "-- ..." lines render as "+++ ..." and
        # "--- ..." in a diff; a form feed sits inside one added line.
        diff = "\n".join([
            "diff --git a/PhysProof/A.lean b/PhysProof/A.lean",
            "--- a/PhysProof/A.lean",
            "+++ b/PhysProof/A.lean",
            "@@ -7,2 +7,4 @@",
            "--- old comment",
            "-@@ -1 +1 @@",
            "+++ /dev/null",
            f"+  host {LAN}",
            f"+page\x0cbreak {TEN}",
            "+@@ -1 +1 @@",
            "@@ -20 +22 @@",
            "-x",
            f"+y {MID}",
        ])
        self.assertEqual(guard.scan_added_lines(diff),
                         [("PhysProof/A.lean", 8), ("PhysProof/A.lean", 9),
                          ("PhysProof/A.lean", 22)])


def git(cwd, *args, env=None):
    return subprocess.run(["git", *args], cwd=cwd, capture_output=True,
                          text=True, env=env)


class StagedRepo(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.repo = Path(self.tmp.name)
        self.assertEqual(git(self.repo, "init", "-q").returncode, 0)
        self.env = {k: v for k, v in os.environ.items()
                    if not k.startswith("SKIP_PRIVATE_")}

    def tearDown(self):
        self.tmp.cleanup()

    def stage(self, rel, text):
        p = self.repo / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text, encoding="utf-8")
        self.assertEqual(git(self.repo, "add", "-f", rel).returncode, 0)

    def run_guard(self, *args, **extra):
        return subprocess.run([sys.executable, str(SCRIPT), *args],
                              cwd=self.repo, capture_output=True, text=True,
                              env={**self.env, **extra})

    def test_clean_change_passes(self):
        self.stage("docs/ok.md", "host <lan-ip> was down\n")
        r = self.run_guard()
        self.assertEqual(r.returncode, 0, r.stderr)

    def test_denied_paths_block(self):
        for rel in ("META/migrated-context/note.md",
                    "JOURNAL/activity-archive/activity-2099-01.log",
                    ".claude/sessions/s.md", "report.html"):
            self.stage(rel, "x\n")
        r = self.run_guard()
        self.assertEqual(r.returncode, 1)
        for rel in ("META/migrated-context/note.md", "report.html",
                    ".claude/sessions/s.md",
                    "JOURNAL/activity-archive/activity-2099-01.log"):
            self.assertIn(rel, r.stderr)
        self.assertEqual(self.run_guard("--tree").returncode, 1)
        self.assertEqual(self.run_guard(SKIP_PRIVATE_PATH_CHECK="1").returncode, 0)

    def test_private_address_blocks_without_echoing_it(self):
        self.stage("JOURNAL/session-001.md", f"line one\nssh to {LAN} failed\n")
        r = self.run_guard()
        self.assertEqual(r.returncode, 1)
        self.assertIn("JOURNAL/session-001.md:2", r.stderr)
        self.assertNotIn(LAN, r.stdout + r.stderr)
        self.assertEqual(
            self.run_guard(SKIP_PRIVATE_ADDRESS_CHECK="1").returncode, 0)

    def test_deleting_a_denied_path_is_allowed(self):
        self.stage("report.html", "x\n")
        self.assertEqual(
            git(self.repo, "-c", "user.name=t", "-c", "user.email=t@example.invalid",
                "-c", "commit.gpgsign=false", "commit", "-q", "-m", "seed").returncode, 0)
        self.assertEqual(git(self.repo, "rm", "-q", "report.html").returncode, 0)
        self.assertEqual(self.run_guard().returncode, 0)


class TrackedTree(unittest.TestCase):
    def test_no_denied_path_is_tracked(self):
        r = git(ROOT, "ls-files", "-z", "--", "META/migrated-context",
                "JOURNAL/activity-archive", ".claude/sessions", "report.html")
        if r.returncode != 0:
            self.skipTest("not a git checkout")
        self.assertEqual(guard.denied_paths(r.stdout.split("\0")), [])

    def test_gitignore_lists_the_deny_list(self):
        lines = (ROOT / ".gitignore").read_text(encoding="utf-8").splitlines()
        for entry in ("/META/migrated-context/", "/JOURNAL/activity-archive/",
                      "/.claude/sessions/", "/report.html"):
            self.assertIn(entry, lines)

    def test_pre_commit_hook_runs_the_guard(self):
        hook = (ROOT / ".githooks" / "pre-commit").read_text(encoding="utf-8")
        self.assertIn("scripts/check-private-paths.py", hook)


if __name__ == "__main__":
    unittest.main()
