#!/usr/bin/env python3
"""Failure injection into real Make recipes; no actual Git pushes or daemons."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class MakeBoundaryTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        shutil.copyfile(ROOT / "Makefile", self.root / "Makefile")
        for directory in ("scripts", "bin", "PhysProof", "JOURNAL"):
            (self.root / directory).mkdir()
        (self.root / "scripts/_session-lib.sh").write_text(
            'require_canonical_lifecycle() { test "${GUARD_FAIL:-0}" = 0; }\n')
        for script in ("lake-build.sh", "sorry-scan.sh"):
            (self.root / "scripts" / script).write_text('echo ran >> lifecycle-ran\n')
        (self.root / ".sorry-db").write_text(json.dumps({"stats": {}}))
        git = self.root / "bin/git"
        git.write_text('''#!/bin/bash
echo "$*" >> git-calls
case "$1" in
  diff) [[ "$*" = *--quiet* ]] && exit "${DIFF_EXIT:-1}"; exit 0 ;;
  commit) exit "${COMMIT_EXIT:-0}" ;;
  push) exit "${PUSH_EXIT:-0}" ;;
esac
''')
        git.chmod(0o755)
        self.env = {**os.environ, "PATH": str(self.root / "bin") + os.pathsep + os.environ["PATH"]}
        self.env.pop("MAKEFLAGS", None)
        self.env.pop("MFLAGS", None)

    def run_make(self, target, **env):
        return subprocess.run(["make", "--no-print-directory", target], cwd=self.root,
                              env={**self.env, **env}, capture_output=True, text=True, timeout=20)

    def test_worker_refused_before_any_target_side_effect(self):
        for target in ("quick", "supersession", "loop-start", "loop-start-bg"):
            with self.subTest(target=target):
                (self.root / ".loop-start-ok").write_text("sentinel")
                (self.root / ".loop-start.log").write_text("sentinel")
                result = self.run_make(target, GUARD_FAIL="1")
                self.assertNotEqual(result.returncode, 0)
                self.assertFalse((self.root / "lifecycle-ran").exists())
                self.assertFalse((self.root / "git-calls").exists())
                self.assertEqual((self.root / ".loop-start-ok").read_text(), "sentinel")
                self.assertEqual((self.root / ".loop-start.log").read_text(), "sentinel")

    def test_quick_commit_refusal_never_pushes(self):
        result = self.run_make("quick", COMMIT_EXIT="23")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("push", (self.root / "git-calls").read_text())

    def test_origin_failure_is_not_reported_as_success_or_mirrored(self):
        result = self.run_make("quick", PUSH_EXIT="24")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("sourcehut", (self.root / "git-calls").read_text())

    def test_index_inspection_failure_never_commits_or_pushes(self):
        result = self.run_make("quick", DIFF_EXIT="128")
        self.assertNotEqual(result.returncode, 0)
        calls = (self.root / "git-calls").read_text().splitlines()
        self.assertFalse(any(line.startswith(("commit ", "push ")) for line in calls))

    def test_git_override_is_refused_before_later_recipe_shells(self):
        for target in ("quick", "supersession", "loop-start", "loop-start-bg"):
            with self.subTest(target=target):
                result = self.run_make(target, GIT_INDEX_FILE=str(self.root / "foreign-index"))
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("GIT_*", result.stderr)
                self.assertFalse((self.root / "git-calls").exists())
                self.assertFalse((self.root / "lifecycle-ran").exists())

    def test_large_environment_cannot_bypass_git_override_guard(self):
        extra = {f"FIXTURE_BLOAT_{i}": "x" * 65000 for i in range(16)}
        extra.update({"GIT_" + key: str(self.root / "foreign") for key in (
            "DIR", "WORK_TREE", "COMMON_DIR", "INDEX_FILE", "OBJECT_DIRECTORY",
            "ALTERNATE_OBJECT_DIRECTORIES", "NAMESPACE", "CONFIG", "REPLACE_REF_BASE")})
        for target in ("quick", "supersession", "loop-start", "loop-start-bg"):
            with self.subTest(target=target):
                result = self.run_make(target, **extra)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("GIT_*", result.stderr)
                self.assertFalse((self.root / "git-calls").exists())
                self.assertFalse((self.root / "lifecycle-ran").exists())


if __name__ == "__main__":
    unittest.main()
