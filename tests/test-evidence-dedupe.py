#!/usr/bin/env python3
"""scripts/evidence-dedupe.py removes only unreferenced byte-identical copies
and Lean build binaries from META/, and its manifest keeps them verifiable.

Offline. Runs in a throwaway git repository.
"""
import hashlib
import importlib.util
import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts" / "evidence-dedupe.py"

spec = importlib.util.spec_from_file_location("evidence_dedupe", SCRIPT)
dedupe = importlib.util.module_from_spec(spec)
spec.loader.exec_module(dedupe)


def git(repo, *args):
    return subprocess.run(["git", *args], cwd=repo, check=True,
                          capture_output=True).stdout


class Dedupe(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.repo = Path(self.tmp.name)
        git(self.repo, "init", "-q")
        git(self.repo, "config", "core.autocrlf", "false")
        files = {
            # Identical pair, neither named anywhere: one copy goes.
            "META/rec-a/fresh-build.log": b"build ok\n",
            "META/rec-a/fresh-build-console.log": b"build ok\n",
            # Identical pair, one named by full path elsewhere: that one stays.
            "META/rec-b/x/run.log": b"same run\n",
            "META/rec-c/y/run.log": b"same run\n",
            "docs/notes.md": b"See META/rec-c/y/run.log for the run.\n",
            # Identical pair, one named by bare file name inside its record.
            "META/rec-d/before.json": b"{}\n{}\n",
            "META/rec-d/after.json": b"{}\n{}\n",
            "META/rec-d/README.md": b"after.json is the final state.\n",
            # Glob-read path is protected even when unreferenced.
            "META/rec-e/publication-receipt.json": b"{\"ok\": 1}\n",
            "META/rec-f/publication-receipt.json": b"{\"ok\": 1}\n",
            # Duplicates outside META are left alone.
            "JOURNAL/session-1.svg": b"<svg/>\n",
            "JOURNAL/session-1.mobile.svg": b"<svg/>\n",
            # Lean build binary.
            "META/rec-g/oleans/A.olean": b"\0olean\0",
        }
        for path, body in files.items():
            (self.repo / path).parent.mkdir(parents=True, exist_ok=True)
            (self.repo / path).write_bytes(body)
        git(self.repo, "add", "-A")
        git(self.repo, "-c", "user.name=t", "-c", "user.email=t@example.invalid",
            "commit", "-q", "-m", "init")
        self.old_root = dedupe.ROOT
        dedupe.ROOT = str(self.repo)

    def tearDown(self):
        dedupe.ROOT = self.old_root
        self.tmp.cleanup()

    def test_plan(self):
        removal = dedupe.plan(dedupe.tracked_blobs())
        self.assertEqual(removal, {
            "META/rec-a/fresh-build-console.log": "META/rec-a/fresh-build.log",
            "META/rec-b/x/run.log": "META/rec-c/y/run.log",
            "META/rec-d/before.json": "META/rec-d/after.json",
            "META/rec-g/oleans/A.olean": None,
        })

    def test_apply_writes_verifiable_manifest(self):
        self.assertEqual(dedupe.main(["--apply"]), 0)
        manifest = json.loads((self.repo / dedupe.MANIFEST).read_text())
        self.assertEqual(manifest["count"], 4)
        rows = {r["path"]: r for r in manifest["removed"]}
        row = rows["META/rec-a/fresh-build-console.log"]
        self.assertEqual(row["sha256"], hashlib.sha256(b"build ok\n").hexdigest())
        self.assertEqual(row["size"], 9)
        self.assertEqual(rows["META/rec-g/oleans/A.olean"]["reason"], "lean-build-binary")
        self.assertFalse((self.repo / "META/rec-a/fresh-build-console.log").exists())
        restored = git(self.repo, "cat-file", "blob", row["git_blob"])
        self.assertEqual(restored, b"build ok\n")
        self.assertEqual(dedupe.main(["--verify"]), 0)
        # Re-running finds nothing new and keeps one row per path.
        self.assertEqual(dedupe.main(["--apply"]), 0)
        manifest = json.loads((self.repo / dedupe.MANIFEST).read_text())
        self.assertEqual(manifest["count"], 4)

    def test_verify_catches_changed_kept_copy(self):
        dedupe.main(["--apply"])
        (self.repo / "META/rec-a/fresh-build.log").write_bytes(b"edited\n")
        git(self.repo, "add", "META/rec-a/fresh-build.log")
        self.assertEqual(dedupe.main(["--verify"]), 1)


if __name__ == "__main__":
    unittest.main()
