#!/usr/bin/env python3
"""The actual lifecycle blocks must retain other authors' trees and branches."""
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class Cleanup(unittest.TestCase):
    def test_both_lifecycle_blocks_preserve_dirty_locked_and_unpushed(self):
        for script in ("end-session.sh", "superend-session.sh"):
            with self.subTest(script=script), tempfile.TemporaryDirectory() as d:
                root = Path(d)
                def git(*args):
                    return subprocess.run(["git", "-C", d, *args], check=True, capture_output=True)
                git("init", "-b", "main")
                git("config", "user.name", "Fixture")
                git("config", "user.email", "fixture@example.invalid")
                git("-c", "commit.gpgsign=false", "commit", "--allow-empty", "-m", "seed")
                for name in ("dirty", "locked", "unpushed"):
                    path = root / ".claude/worktrees" / name
                    git("worktree", "add", "-b", f"worktree-agent-{name}", str(path))
                    if name == "dirty":
                        (path / "keep.txt").write_text("uncommitted work")
                    elif name == "locked":
                        git("worktree", "lock", str(path))
                    else:
                        subprocess.run(["git", "-C", str(path), "-c", "commit.gpgsign=false",
                                        "commit", "--allow-empty", "-m", "unique"], check=True, capture_output=True)
                before = git("show-ref").stdout
                source = (ROOT / "scripts" / script).read_text()
                block = source.split("# BEGIN coordination-preserve-worktrees\n", 1)[1].split("# END coordination-preserve-worktrees", 1)[0]
                subprocess.run(["bash", "-eu", "-c", block], cwd=d, check=True, capture_output=True)
                self.assertEqual(before, git("show-ref").stdout)
                self.assertEqual((root / ".claude/worktrees/dirty/keep.txt").read_text(), "uncommitted work")
                self.assertTrue((root / ".claude/worktrees/locked").is_dir())
                self.assertTrue((root / ".claude/worktrees/unpushed").is_dir())


if __name__ == "__main__":
    unittest.main()
