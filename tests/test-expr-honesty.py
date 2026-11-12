#!/usr/bin/env python3
"""Offline tests for scripts/expr-honesty-scan.py: the row reader, the verdict
split and the PLACEHOLDER_TRIVIAL join. No Lean; `--self-test` covers the scanner."""
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("scan", ROOT / "scripts/expr-honesty-scan.py")
scan = importlib.util.module_from_spec(spec)
spec.loader.exec_module(scan)


def rows_file(rows):
    path = Path(tempfile.mkdtemp()) / "out.jsonl"
    path.write_text("".join(json.dumps(r) + "\n" for r in rows))
    return path


SUMMARY = {"kind": "SUMMARY", "candidates": 3, "prop": 3, "cf": 1, "exf": 0, "stmt": 0,
           "errors": 0, "fuel_exhausted": 0, "cf_unknown": 1, "stmt_unknown": 0, "ms": 1}


class RowTests(unittest.TestCase):
    def test_a_timeout_is_unknown_never_clean(self):
        rows = scan.load_rows(rows_file([
            {"kind": "CF", "name": "A.a", "module": "A", "tier": "REPACK", "detail": ""},
            {"kind": "CF_UNKNOWN", "name": "A.b", "module": "A"},
            {"kind": "FUEL", "name": "A.c", "module": "A"}, SUMMARY]))
        v = scan.verdicts(rows)
        self.assertEqual(v["cf_strict"], {"A.a"})
        self.assertEqual(set(v["unknown"]), {"A.b", "A.c"})

    def test_a_cut_or_forged_stream_is_refused(self):
        for rows in ([{"kind": "CF", "name": "A.a", "module": "A", "tier": "REPACK", "detail": ""}],
                     [SUMMARY, {"kind": "CF", "name": "A.a", "module": "A", "tier": "REPACK", "detail": ""}],
                     [SUMMARY, SUMMARY], [{"kind": "SOMETHING"}, SUMMARY]):
            with self.assertRaises(ValueError):
                scan.load_rows(rows_file(rows))

    def test_weak_tiers_are_kept_apart_from_strict(self):
        v = scan.verdicts(scan.load_rows(rows_file([
            {"kind": "CF", "name": "A.p", "module": "A", "tier": "PROJ", "detail": ""}, SUMMARY])))
        self.assertEqual(v["cf_strict"], set())
        self.assertEqual(v["cf_weak"], {"A.p"})


class PlaceholderJoinTests(unittest.TestCase):
    def tree(self, text):
        root = Path(tempfile.mkdtemp())
        (root / "PhysProof").mkdir()
        (root / "PhysProof" / "M.lean").write_text(text)
        return root

    def test_marker_attaches_through_comments_docstrings_and_attributes(self):
        root = self.tree(
            "/-! Module docs mention PLACEHOLDER_TRIVIAL in passing. -/\n"
            "import Mathlib\n\nnamespace X\n\n"
            "-- PLACEHOLDER_TRIVIAL: trivially true here\n"
            "/-- Docstring.\n    **Placeholder status (PLACEHOLDER_TRIVIAL).** -/\n"
            "@[simp]\ntheorem t1 : True := trivial\n\n"
            "def notTagged : Nat := 0\n")
        attached, loose = scan.placeholder_tags(root)
        self.assertEqual([(a["name"], a["kind"]) for a in attached], [("t1", "theorem"), ("t1", "theorem")])
        self.assertEqual([l["line"] for l in loose], [1])

    def test_code_between_marker_and_declaration_detaches_it(self):
        root = self.tree("-- PLACEHOLDER_TRIVIAL\ndef x : Nat := 1\ntheorem t : True := trivial\n")
        attached, _ = scan.placeholder_tags(root)
        self.assertEqual([a["name"] for a in attached], ["x"])


if __name__ == "__main__":
    unittest.main()
