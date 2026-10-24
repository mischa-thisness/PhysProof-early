#!/usr/bin/env python3
"""Regression controls for source detection of Lean 4.36 native evaluation.

The separately built META fixture establishes the actual generated axiom names;
these tests check the source scanner and deliberately do not infer proof closure.
"""

import importlib.util
from pathlib import Path
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location(
    "trust_scanner", ROOT / "scripts/detect-kernel-trust-extension.py")
SCANNER = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(SCANNER)


def sites(source):
    code, prose = SCANNER.split_code_and_prose(source)
    return SCANNER.scan_file("/fixture/Fixture.lean", "/fixture", source, code, prose)[2]


class NativeTrustTests(unittest.TestCase):
    def test_native_spellings_and_multiline_config(self):
        source = """theorem direct : 1 = 1 := by native_decide
theorem alias : 1 = 1 := by decide +native
theorem flags : 1 = 1 := by decide +revert +native
theorem configured : 1 = 1 := by decide (config := {
  native := true })
theorem bits (x : BitVec 8) : x + 0 = x := by bv_decide
theorem certificate (x : BitVec 8) : x + 0 = x := by bv_check "proof.lrat"
"""
        actual = [(s["decl"], s["kind"], s["line"]) for s in sites(source)]
        self.assertEqual(actual, [
            ("direct", "native_decide", 1), ("alias", "native_decide", 2),
            ("flags", "native_decide", 3), ("configured", "native_decide", 4),
            ("bits", "bv_decide", 6), ("certificate", "bv_decide", 7)])

    def test_generated_axiom_is_not_a_tactic_call(self):
        source = """theorem ref1 : True := Fixture.foo._native.native_decide.ax_1_1
theorem ref2 : True := _private.Fixture.0.foo._native.decide.ax
theorem ref3 : True := Fixture.foo._native.bv_decide.ax_2
"""
        self.assertEqual([s["kind"] for s in sites(source)], ["native_axiom"] * 3)

    def test_mixed_and_direct_literal_configuration_items(self):
        forms = [
            "decide (native := true)",
            "decide +revert (config := { native := true })",
            "decide (config := { revert := true }) +native",
            "decide (revert := (true)) (native := true)",
            "decide (native := (true))",
            "decide (config := { native := (true) })",
            "decide (config := ({ native := true }))",
            "decide\n  (revert := true)\n  (config := { native := true })",
        ]
        for form in forms:
            with self.subTest(form=form):
                actual = sites("theorem configured : 1 = 1 := by " + form + "\n")
                self.assertEqual([(s["decl"], s["kind"], s["line"]) for s in actual],
                                 [("configured", "native_decide", 1)])

    def test_false_and_unrelated_items_do_not_request_native(self):
        for form in ["decide (native := false)", "decide (native := ((false)))", "decide -native +kernel",
                     "decide (config := { native := false }) +revert",
                     "decide (revert := true)"]:
            with self.subTest(form=form):
                self.assertEqual(sites("theorem pure : 1 = 1 := by " + form), [])
        self.assertEqual(sites("theorem pure : 1 = 1 := by decide\ndef later := true + native"), [])

    def test_plain_decide_prose_and_strings_are_negative_controls(self):
        source = '''/- Outer /- nested -/ `native_decide` and `bv_decide` -/
theorem pure : 1 = 1 := by decide
theorem kernel : 1 = 1 := by decide +kernel
theorem default : 1 = 1 := by decide (config := { native := false })
def prose := "native_decide decide +native bv_decide X._native.decide.ax"
-- Lean.ofReduceBool and X._native.decide.ax
'''
        self.assertEqual(sites(source), [])

    def test_generated_axiom_disclosure_and_no_exact_closure_claim(self):
        source = """/-- This proof uses a generated per-use axiom. -/
theorem explained : 1 = 1 := by native_decide
theorem unexplained : 1 = 1 := by native_decide
"""
        parsed = sites(source)
        self.assertEqual(SCANNER.classify_disclosure(parsed[0])[0], "explicit")
        self.assertEqual(SCANNER.classify_disclosure(parsed[1])[0], "none")
        with tempfile.TemporaryDirectory() as directory:
            Path(directory, "Fixture.lean").write_text(source)
            report = SCANNER.run_scan(directory)
        finding = next(f for f in report["findings"] if f["decl"] == "unexplained")
        self.assertIn("generated per-use", finding["adds"])
        self.assertIn("source site", finding["detail"])
        self.assertNotIn("adds Lean.ofReduceBool", finding["detail"])

    def test_legacy_direct_axioms_remain_visible(self):
        source = """theorem a : True := Lean.ofReduceBool
theorem b : True := Lean.ofReduceNat
theorem c : True := Lean.trustCompiler
"""
        self.assertEqual([s["kind"] for s in sites(source)],
                         ["ofReduceBool", "ofReduceNat", "trustCompiler"])


if __name__ == "__main__":
    unittest.main()
