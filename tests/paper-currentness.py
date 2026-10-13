#!/usr/bin/env python3
"""Meaningful cache invalidation controls; no generation, publication or LLM calls."""
import copy
import hashlib
import importlib.util
import json
import runpy
import shutil
import tempfile
import unittest
from unittest.mock import patch
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
helper = runpy.run_path(str(ROOT / "scripts/paper-currentness.py"))
generator = runpy.run_path(str(ROOT / "scripts/generate-papers.py"))
PATH = "PhysProof/Test.lean"


class PaperCurrentnessTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / "PhysProof").mkdir()
        (self.root / PATH).write_text("theorem answer : 2 + 2 = 4 := by decide\n")
        self.write(".sorry-db", {"sorrys": [{"file": PATH, "name": "answer", "status": "done"}]})
        self.write(".references-db", {"files": {PATH: {"references": [{"citation": "Fixture"}]}}})
        self.write(".narratives-db", {"files": {PATH: {"narrative": "A checked integer identity."}}})
        self.cache()

    def read(self, name):
        return json.loads((self.root / name).read_text())

    def write(self, name, data):
        (self.root / name).write_text(json.dumps(data))

    def cache(self, *, full_hash=False):
        source = generator["load_lean_source"](str(self.root / PATH))
        key = generator["compute_input_hash"](
            source, generator["get_sorrys_for_file"](self.read(".sorry-db"), PATH),
            generator["get_references_for_file"](self.read(".references-db"), PATH),
            generator["get_narrative_for_file"](self.read(".narratives-db"), PATH))
        row = {"paper": "<p>A retained generated fixture with enough text for search indexing.</p>",
               "input_hash": key, "generated_at": "2026-10-13T20:00:00Z", "label": "Fixture"}
        if full_hash:
            row["source_sha256"] = hashlib.sha256((self.root / PATH).read_bytes()).hexdigest()
        self.write(".papers-db", {"files": {PATH: row}})

    def row(self, **kwargs):
        before = (self.root / ".papers-db").read_bytes()
        manifest = helper["build_manifest"](self.root, "a" * 32, **kwargs)
        self.assertEqual(manifest["publish_nonce"], "a" * 32)
        self.assertEqual(before, (self.root / ".papers-db").read_bytes(), "history is immutable")
        return manifest["files"][PATH]

    def test_current_and_each_real_input_invalidates(self):
        self.assertEqual(self.row()["status"], "current")
        original = {p: (self.root / p).read_bytes() for p in
                    [PATH, ".sorry-db", ".references-db", ".narratives-db"]}
        changes = {PATH: b"theorem answer : 3 + 3 = 6 := by decide\n",
                   ".sorry-db": json.dumps({"sorrys": [{"file": PATH, "name": "answer", "status": "open"}]}).encode(),
                   ".references-db": json.dumps({"files": {PATH: {"references": []}}}).encode(),
                   ".narratives-db": json.dumps({"files": {PATH: {"narrative": "Changed explanation."}}}).encode()}
        for path, changed in changes.items():
            with self.subTest(path=path):
                (self.root / path).write_bytes(changed)
                self.assertIn("inputs-changed", self.row()["reasons"])
                (self.root / path).write_bytes(original[path])

    def test_sync_inputs_override_disk_and_missing_source_is_stale(self):
        supplied = copy.deepcopy(self.read(".narratives-db"))
        supplied["files"][PATH]["narrative"] = "Exact sync snapshot changed."
        self.assertEqual(self.row(narratives=supplied)["status"], "stale")
        (self.root / PATH).unlink()
        self.assertIn("source-missing", self.row()["reasons"])

    def test_truncation_never_silently_certifies_changed_tail(self):
        (self.root / PATH).write_text("-" * 80001 + "original tail")
        self.cache()
        self.assertEqual(self.row()["status"], "unverified")
        self.cache(full_hash=True)
        self.assertEqual(self.row()["status"], "current")
        (self.root / PATH).write_text("-" * 80001 + "changed tail")
        self.assertEqual(self.row()["cached_input_hash"], self.row()["current_input_hash"])
        self.assertIn("full-source-changed", self.row()["reasons"])

    def test_universal_newlines_match_generator_and_missing_inputs_fail(self):
        (self.root / PATH).write_bytes(b"-- windows\r\ntheorem t : True := trivial\r\n")
        self.cache()
        self.assertEqual(self.row()["status"], "current")
        (self.root / ".references-db").unlink()
        with self.assertRaises(FileNotFoundError):
            self.row()

    def test_search_indexes_current_content_with_hash_and_omits_stale(self):
        scripts = self.root / "scripts"
        scripts.mkdir()
        for name in ["paper-currentness.py", "generate-papers.py"]:
            shutil.copyfile(ROOT / "scripts" / name, scripts / name)
        spec = importlib.util.spec_from_file_location("search_fixture", ROOT / "scripts/build-search-index.py")
        search = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(search)
        search.PROJECT_ROOT = self.root
        search.PAPERS_DB = self.root / ".papers-db"
        chunks = search.chunk_papers()
        self.assertTrue(chunks)
        self.assertTrue(all(c["paper_sha256"] == self.row()["paper_sha256"] for c in chunks))
        raced_manifest = helper["build_manifest"](self.root)
        raced_manifest["files"][PATH]["paper_sha256"] = "0" * 64
        with patch.object(search.runpy, "run_path", return_value={"build_manifest": lambda root: raced_manifest}):
            self.assertEqual(search.chunk_papers(), [], "cache bytes cannot borrow a later draft's hash")
        (self.root / PATH).write_text("-- changed source\n")
        self.assertEqual(search.chunk_papers(), [])


if __name__ == "__main__":
    unittest.main()
