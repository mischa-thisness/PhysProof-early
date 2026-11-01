#!/usr/bin/env python3
"""Source-navigation regressions; these do not certify Lean proof closure."""

import importlib.util
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
SPEC = importlib.util.spec_from_file_location("decl_index", ROOT / "scripts/build-decl-index.py")
INDEX = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(INDEX)


def scan(source):
    return INDEX.scan_file("Fixture.lean", "Fixture.lean", text=source)


class DeclarationIndexTests(unittest.TestCase):
    def test_actual_unicode_names_are_exact_at_source_lines(self):
        examples = {
            "PhysProof/Analysis/ComplexAnalysis/Hadamard/CartanBounds.lean": ["Cφ", "Cφ_pos"],
            "PhysProof/Analysis/ComplexAnalysis/Hadamard/Counting.lean": ["massClosedBall₀"],
            "PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean": ["idℂ_real"],
        }
        for relative, names in examples.items():
            source = (ROOT / relative).read_text()
            rows = INDEX.scan_file(str(ROOT / relative), relative, text=source)
            for name in names:
                with self.subTest(file=relative, name=name):
                    row, = [row for row in rows if row[2] == name]
                    self.assertRegex(source.splitlines()[row[0] - 1], r"\b(?:def|lemma|theorem) " + name + r"(?:\s|:)")

    def test_unicode_and_escaped_qualified_names_and_scope(self):
        source = '''namespace Φ
section context
  @[simp] protected theorem Cφ_pos : True := by trivial
  namespace «inner space»
  noncomputable def massClosedBall₀ := 0
  def «contains -- and /- and "» := 0
  theorem «dot.inside».idℂ_real : True := by trivial
  end «inner space»
end context
theorem foo'.{u} : True := by trivial
theorem _root_.Global.answer : True := by trivial
end Φ
def answer! := 1
def answer? := 1
'''
        self.assertEqual(scan(source), [
            [3, "t", "Cφ_pos", "Φ"],
            [5, "d", "massClosedBall₀", "Φ.«inner space»"],
            [6, "d", '«contains -- and /- and "»', "Φ.«inner space»"],
            [7, "t", "«dot.inside».idℂ_real", "Φ.«inner space»"],
            [10, "t", "foo'", "Φ"],
            [11, "t", "_root_.Global.answer", ""],
            [13, "d", "answer!", ""], [14, "d", "answer?", ""],
        ])

    def test_nested_comments_and_comment_markers_in_literals(self):
        source = '''-- /- a line comment cannot open a block
def first := "/-"
/- outer /- nested -/
theorem phantom_block : False := by sorry
-/ theorem after_block : True := by trivial
/- theorem phantom_inline : False := by sorry -/
def quote : Char := '"'
def prime' := 1
def last := "--"
'''
        self.assertEqual([(row[0], row[2]) for row in scan(source)], [
            (2, "first"), (5, "after_block"), (7, "quote"), (8, "prime'"), (9, "last"),
        ])
        self.assertEqual(len(INDEX.code_for_scan(source)), len(source))
        self.assertEqual([i for i, c in enumerate(source) if c == "\n"],
                         [i for i, c in enumerate(INDEX.code_for_scan(source)) if c == "\n"])

    def test_multiline_and_raw_strings_do_not_create_declarations_or_scopes(self):
        source = '''namespace Real
def text := "a multiline string
namespace Phantom
theorem phantom_string : False := by sorry
end Real
"
def raw := r##"an embedded " quote and \\ backslash
namespace PhantomRaw
theorem phantom_raw : False := by sorry
"##
theorem after : True := by trivial
end Real
'''
        self.assertEqual(scan(source), [
            [2, "d", "text", "Real"], [7, "d", "raw", "Real"], [11, "t", "after", "Real"],
        ])

    def test_anonymous_commands_and_invalid_identifier_prefixes_are_not_names(self):
        source = '''instance : Inhabited Nat := ⟨0⟩
instance (α : Type) : Inhabited (List α) := ⟨[]⟩
example : True := by trivial
def 3bad := 0
def bad→suffix := 0
def good := 0
'''
        self.assertEqual(scan(source), [[6, "d", "good", ""]])

    def test_real_multiline_linter_message_has_no_phantom_theorems(self):
        # The repository contains displayed Lean source in multiline messages.
        # Exercise an equivalent message independently of its current wording.
        source = 'def message := "\ntheorem fake : True := by trivial\n"\ntheorem real : True := by trivial\n'
        self.assertEqual([(row[0], row[2]) for row in scan(source)], [(1, "message"), (4, "real")])

    def test_lean_comment_opener_consumes_third_character(self):
        # Lean/Parser/Basic.lean whitespace starts finishCommentBlock AFTER
        # that slash, unlike generic nested-comment strippers. This exact
        # opener occurs in VericodingTest.lean; the theorem is real code.
        source = '/-/-- doc -/\ntheorem real : True := by trivial\n'
        self.assertEqual(scan(source), [[2, "t", "real", ""]])
        relative = "PhysProof/Validation/VericodingTest.lean"
        rows = INDEX.scan_file(str(ROOT / relative), relative)
        self.assertIn("vericoding_spec_failure_rate_matches_derived", [row[2] for row in rows])

    def test_mutual_and_noncomputable_sections_preserve_namespace(self):
        source = '''namespace Outer
noncomputable section
mutual
  def first := 0
  def second := 1
end
end
theorem after : True := by trivial
end Outer
def outside := 0
'''
        self.assertEqual(scan(source), [
            [4, "d", "first", "Outer"], [5, "d", "second", "Outer"],
            [8, "t", "after", "Outer"], [10, "d", "outside", ""],
        ])
        relative = "PhysProof/Foundations/ItFromBit/Brainfuck.lean"
        rows = INDEX.scan_file(str(ROOT / relative), relative)
        row, = [row for row in rows if row[2] == "parse_instrListToString"]
        self.assertEqual(row[3], "PhysProof")

    def test_multiline_escaped_name_cannot_create_phantom_declarations(self):
        source = '''def «long
namespace Ghost
theorem ghost : Nat := 1
name» := 0
theorem real : True := by trivial
'''
        self.assertEqual(scan(source), [[5, "t", "real", ""]])

    def test_raw_string_marker_requires_identifier_boundary(self):
        source = 'def text := String.toUpper"a\\"b"\ntheorem real : True := by trivial\n'
        self.assertEqual(scan(source), [[1, "d", "text", ""], [2, "t", "real", ""]])
        qualified = 'def text := String.r"a\\"b"\ntheorem real : True := by trivial\n'
        self.assertEqual(scan(qualified), [[1, "d", "text", ""], [2, "t", "real", ""]])


if __name__ == "__main__":
    unittest.main()
