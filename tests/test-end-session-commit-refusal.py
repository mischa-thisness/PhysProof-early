#!/usr/bin/env python3
"""A refused close-out commit makes end-session.sh fail closed and say why.

When a pre-commit guard (the gitleaks scan, a doc or build guard) refused the
close-out commit, end-session.sh printed "Commit failed" and still exited 0,
so the autonomous loop published and went on, and the next iteration restaged
the same files and was refused again without a trace on the feed. These
tests run the real commit block from scripts/end-session.sh in a throwaway
repository whose pre-commit hook refuses, and check the exit gate.
"""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "scripts/end-session.sh").read_text()
START = SOURCE.index('    COMMIT_OUTPUT=$(git commit -m "$MSG" 2>&1)')
END = SOURCE.index("\n    }\n", START) + len("\n    }\n")
COMMIT_BLOCK = SOURCE[START:END]


class CommitRefusal(unittest.TestCase):
    def run_block(self, hook_exit, stage=True):
        with tempfile.TemporaryDirectory(prefix="physproof-commit-refusal-") as tmp:
            repo = Path(tmp)
            subprocess.run(["git", "init", "-q", str(repo)], check=True)
            for key, value in (("user.email", "t@example.invalid"), ("user.name", "t"),
                               ("commit.gpgsign", "false"), ("core.hooksPath", "hooks")):
                subprocess.run(["git", "-C", str(repo), "config", key, value], check=True)
            (repo / "hooks").mkdir()
            (repo / "hooks/pre-commit").write_text(
                f"#!/bin/bash\necho 'COMMIT BLOCKED: Secrets detected!'\nexit {hook_exit}\n")
            (repo / "hooks/pre-commit").chmod(0o755)
            (repo / "scripts").mkdir()
            (repo / "scripts/emit.sh").write_text('printf "%s|%s|%s\\n" "$1" "$2" "$3" >> emitted\n')
            if stage:
                (repo / "f").write_text("x\n")
                subprocess.run(["git", "-C", str(repo), "add", "f"], check=True)
            script = ("set -euo pipefail\nMSG=test\nCOMMIT_OK=0\n" + COMMIT_BLOCK
                      + '\necho "COMMIT_OK=$COMMIT_OK COMMIT_BLOCK=${COMMIT_BLOCK:-0}"\n')
            result = subprocess.run(["bash", "-c", script], cwd=repo, capture_output=True,
                                    text=True, timeout=30, env={**os.environ, "GIT_CEILING_DIRECTORIES": tmp})
            emitted = (repo / "emitted").read_text() if (repo / "emitted").exists() else ""
            return result, emitted

    def test_refused_commit_blocks_and_is_reported(self):
        result, emitted = self.run_block(hook_exit=1)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("COMMIT_OK=0 COMMIT_BLOCK=1", result.stdout)
        self.assertIn("stuck|commit_refused|", emitted)
        self.assertIn("BLOCKED", emitted)

    def test_successful_commit_does_not_block(self):
        result, emitted = self.run_block(hook_exit=0)
        self.assertIn("COMMIT_OK=1 COMMIT_BLOCK=0", result.stdout)
        self.assertEqual(emitted, "")

    def test_nothing_to_commit_does_not_block(self):
        result, emitted = self.run_block(hook_exit=0, stage=False)
        self.assertIn("COMMIT_OK=1 COMMIT_BLOCK=0", result.stdout)

    def test_exit_gate_includes_the_commit_block(self):
        gate = SOURCE[SOURCE.rindex('if [ "$PHASE_FAILURES" -gt 0 ]'):]
        gate = gate[:gate.index("fi")]
        self.assertIn("COMMIT_BLOCK", gate)
        self.assertIn("exit 1", gate)


if __name__ == "__main__":
    unittest.main()
