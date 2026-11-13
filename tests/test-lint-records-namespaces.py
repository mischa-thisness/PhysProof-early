#!/usr/bin/env python3
"""Unit and regression tests for `scripts/lint-name-existence.py --check-records`.

Covers typed scope tracking (`namespace`, `section`, `mutual`, `end`), `PhysProof.lean`
vs fake `.lean` handling without broad path sweeps, rejection of directory-only names,
strict source-only module/namespace declaration universes (ignoring untracked
`.decl-index.json`, local tactic tokens, and cross-file leakage), multi-line string /
char-literal / syntax-quotation stripping, and full-document code-span pre-blanking
for excusal windows.
"""

from __future__ import annotations

import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"
if str(SCRIPTS) not in sys.path:
    sys.path.insert(0, str(SCRIPTS))


def load_lne():
    path = SCRIPTS / "lint-name-existence.py"
    spec = importlib.util.spec_from_file_location("lint_name_existence_under_test", path)
    assert spec and spec.loader
    mod = importlib.util.module_from_spec(spec)
    sys.modules["lint_name_existence_under_test"] = mod
    spec.loader.exec_module(mod)
    return mod


class LintRecordsNamespaceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.lne = load_lne()

    def test_typed_scope_stack_sections_mutual_bare_and_unmatched_end(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-sec-") as td:
            proj = Path(td)
            lean_dir = proj / "PhysProof" / "Foundations" / "QuantumDarwinism"
            lean_dir.mkdir(parents=True)
            (lean_dir / "DensityOperator.lean").write_text(
                "public meta section\n"
                "namespace PhysProof.QuantumDarwinism\n"
                "section SSABridge\n"
                "def insideNamedSec : Nat := 1\n"
                "end SSABridge\n"
                "@[expose] public section\n"
                "def insideAttrPublicSec : Nat := 11\n"
                "end\n"
                "noncomputable section\n"
                "def insideUnnamedNoncomp : Nat := 2\n"
                "end\n"
                "mutual\n"
                "  def mutA : Nat := 0\n"
                "  def mutB : Nat := mutA\n"
                "end\n"
                "public meta def pubMetaHelper : Nat := 3\n"
                "class inductive TriProp : Prop where\n"
                "  | intro : TriProp\n"
                "class abbrev AliasMarker (α : Type) := Nonempty α\n"
                "def _root_.PhysProof.RootEscaped.escapedDef : Nat := 7\n"
                "end PhysProof.QuantumDarwinism\n"
                "def rootOnlyAfterEnd : Nat := 5\n"
                "namespace BareClosed\n"
                "def insideBareClosed : Nat := 8\n"
                "end\n"
                "def afterBareEnd : Nat := 9\n"
                "namespace PhysProof.OuterKeep\n"
                "end UnmatchedBogusFrame\n"
                "def stillInOuter : Nat := 10\n"
                "end PhysProof.OuterKeep\n",
                encoding="utf-8",
            )
            rec = proj / "record.md"
            rec.write_text(
                "Verified `PhysProof.QuantumDarwinism`, "
                "`PhysProof.QuantumDarwinism.insideNamedSec`, "
                "`PhysProof.QuantumDarwinism.insideAttrPublicSec`, "
                "`PhysProof.QuantumDarwinism.insideUnnamedNoncomp`, "
                "`PhysProof.QuantumDarwinism.mutB`, "
                "`PhysProof.QuantumDarwinism.pubMetaHelper`, "
                "`PhysProof.QuantumDarwinism.TriProp`, "
                "`PhysProof.QuantumDarwinism.AliasMarker`, "
                "`PhysProof.RootEscaped.escapedDef`, "
                "def `BareClosed.insideBareClosed`, "
                "`PhysProof.OuterKeep.stillInOuter`, "
                "and def `rootOnlyAfterEnd`.\n"
                "Fabricated: `PhysProof.QuantumDarwinism.nonexistentGhost`, "
                "`PhysProof.QuantumDarwinism.rootOnlyAfterEnd`, "
                "`PhysProof.QuantumDarwinism.inductive`, "
                "def `BareClosed.afterBareEnd`, and "
                "`PhysProof.stillInOuter`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            flagged = {f["name"] for f in res["findings"]}
            self.assertEqual(
                flagged,
                {
                    "PhysProof.QuantumDarwinism.nonexistentGhost",
                    "PhysProof.QuantumDarwinism.rootOnlyAfterEnd",
                    "PhysProof.QuantumDarwinism.inductive",
                    "BareClosed.afterBareEnd",
                    "PhysProof.stillInOuter",
                },
            )

    def test_nested_namespaces_dotted_decls_and_active_namespace_prefixing(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-nested-") as td:
            proj = Path(td)
            cook_dir = proj / "PhysProof" / "Foundations" / "Complexity" / "CookLevin"
            cook_dir.mkdir(parents=True)
            (cook_dir / "ExprCompiler.lean").write_text(
                "namespace A\n"
                "namespace B.C\n"
                "theorem inside_bc : True := trivial\n"
                "end B.C\n"
                "theorem d : True := trivial\n"
                "namespace Split.Pair\n"
                "theorem in_pair : True := trivial\n"
                "end Pair\n"
                "theorem in_split_only : True := trivial\n"
                "end Split\n"
                "end A\n"
                "namespace PhysProof.CookLevin.BoundedExpr\n"
                "theorem Expr.correct_lit : True := trivial\n"
                "namespace Expr\n"
                "theorem correct_var : True := trivial\n"
                "end Expr\n"
                "end PhysProof.CookLevin.BoundedExpr\n"
                "namespace PhysProof.Foo\n"
                "theorem PhysProof.bar : True := trivial\n"
                "end PhysProof.Foo\n",
                encoding="utf-8",
            )
            univ = self.lne._load_record_decl_universe(str(proj))
            self.assertIn("A.B.C.inside_bc", univ.qual_decls_and_ns)
            self.assertIn("A.d", univ.qual_decls_and_ns)
            self.assertNotIn("A.B.C.d", univ.qual_decls_and_ns)
            self.assertNotIn("A.B.C.d", univ)
            self.assertIn("A.Split.Pair.in_pair", univ.qual_decls_and_ns)
            self.assertIn("A.Split.in_split_only", univ.qual_decls_and_ns)
            self.assertNotIn("A.Split.Pair.in_split_only", univ.qual_decls_and_ns)
            self.assertIn(
                "PhysProof.CookLevin.BoundedExpr.Expr.correct_lit",
                univ.qual_decls_and_ns,
            )
            self.assertNotIn("Expr.correct_lit", univ.qual_decls_and_ns)
            self.assertIn("PhysProof.Foo.PhysProof.bar", univ.qual_decls_and_ns)
            self.assertNotIn("PhysProof.bar", univ.qual_decls_and_ns)

            rec = proj / "nested.md"
            rec.write_text(
                "Proved theorem `A.B.C.inside_bc`, theorem `A.d`, "
                "theorem `A.Split.in_split_only`, "
                "`PhysProof.CookLevin.BoundedExpr.Expr.correct_lit`, "
                "`PhysProof.CookLevin.BoundedExpr.Expr.correct_var`, and "
                "`PhysProof.Foo.PhysProof.bar`.\n"
                "Bad: theorem `A.B.C.d`, theorem `A.in_bc`, "
                "theorem `A.Split.Pair.in_split_only`, "
                "`PhysProof.CookLevin.BoundedExpr.Expr.ghost_lit`, and "
                "`PhysProof.bar`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            flagged = {f["name"] for f in res["findings"]}
            self.assertEqual(
                flagged,
                {
                    "A.B.C.d",
                    "A.in_bc",
                    "A.Split.Pair.in_split_only",
                    "PhysProof.CookLevin.BoundedExpr.Expr.ghost_lit",
                    "PhysProof.bar",
                },
            )

    def test_root_lean_file_fake_dotted_lean_and_no_fabricated_path_sweep(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-rootfile-") as td:
            proj = Path(td)
            (proj / "PhysProof" / "Demo").mkdir(parents=True)
            (proj / "PhysProof" / "Demo" / "RealMod.lean").write_text(
                "theorem ok_thm : True := trivial\n", encoding="utf-8"
            )
            rec = proj / "rootcheck.md"
            rec.write_text(
                "Checked `PhysProof.lean`, `.lake/packages/mathlib/Mathlib/LinearAlgebra/Matrix/Permanent.lean`, "
                "`NeuralApproximationPatched.lean`, `probes/check_axioms_fix_round.lean`, "
                "`PhysProof/Demo/RealMod.lean`, `PhysProof.Fake.lean`, and `PhysProof.Demo.RealMod.lean`.\n",
                encoding="utf-8",
            )

            # Without PhysProof.lean at root: PhysProof.lean and dotted Fake.lean are flagged;
            # arbitrary `.lean` file paths in prose are NOT swept as fabricated_path.
            res_without_root = self.lne.check_records([str(rec)], root_dir=str(proj))
            self.assertEqual(
                {f["name"] for f in res_without_root["findings"]},
                {"PhysProof.lean", "PhysProof.Fake.lean", "PhysProof.Demo.RealMod.lean"},
            )
            self.assertTrue(
                all(f["kind"] != "fabricated_path" for f in res_without_root["findings"])
            )

            # With PhysProof.lean at root: PhysProof.lean passes; dotted PhysProof.*.lean stay flagged.
            (proj / "PhysProof.lean").write_text(
                "theorem root_umbrella_thm : True := trivial\n", encoding="utf-8"
            )
            res_with_root = self.lne.check_records([str(rec)], root_dir=str(proj))
            self.assertEqual(
                {f["name"] for f in res_with_root["findings"]},
                {"PhysProof.Fake.lean", "PhysProof.Demo.RealMod.lean"},
            )

        s317 = ROOT / "JOURNAL" / "session-317.md"
        if s317.is_file():
            s317_res = self.lne.check_records([str(s317)], root_dir=str(ROOT))
            self.assertEqual(
                [f for f in s317_res["findings"] if f["kind"] == "fabricated_path"],
                [],
            )

    def test_directory_only_rejected_and_cross_file_namespace_accepted(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-dirrule-") as td:
            proj = Path(td)
            qft_dir = proj / "PhysProof" / "Physics" / "QFT" / "Constructive"
            qft_dir.mkdir(parents=True)
            (qft_dir / "ContinuumLimit.lean").write_text(
                "namespace PhysProof.WilsonOSTransferKernel\n"
                "theorem kernel_pos : True := trivial\n"
                "end PhysProof.WilsonOSTransferKernel\n",
                encoding="utf-8",
            )
            (proj / "PhysProof" / "Analysis").mkdir(parents=True)
            (proj / "PhysProof" / "Analysis" / "Foo.lean").write_text(
                "namespace PhysProof.Axioms\n"
                "structure OrthogonalizingEvolution where\n"
                "  action : Nat\n"
                "end PhysProof.Axioms\n",
                encoding="utf-8",
            )
            rec = proj / "dircheck.md"
            rec.write_text(
                "Valid: `PhysProof.Physics.QFT.Constructive.ContinuumLimit`, "
                "`PhysProof.WilsonOSTransferKernel.kernel_pos`, `PhysProof.Axioms`, "
                "and `PhysProof.Axioms.OrthogonalizingEvolution`.\n"
                "Directory-only (not a module, namespace, or decl): "
                "`PhysProof.Physics.QFT.Constructive` and "
                "theorem `PhysProof.Physics.QFT`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            self.assertEqual(
                {(f["kind"], f["name"]) for f in res["findings"]},
                {
                    ("fabricated_module", "PhysProof.Physics.QFT.Constructive"),
                    ("fabricated_module", "PhysProof.Physics.QFT"),
                    ("fabricated_theorem", "PhysProof.Physics.QFT"),
                },
            )

    def test_strict_module_qualified_decls_reject_local_tokens_and_other_files(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-modqual-") as td:
            proj = Path(td)
            (proj / "PhysProof" / "Analysis").mkdir(parents=True)
            (proj / "PhysProof" / "Targets").mkdir(parents=True)
            (proj / "PhysProof" / "Analysis" / "Stone.lean").write_text(
                "theorem stones_theorem : True := trivial\n"
                "namespace BoseFockSpace\n"
                "theorem ccr : True := trivial\n"
                "end BoseFockSpace\n",
                encoding="utf-8",
            )
            (proj / "PhysProof" / "Targets" / "GridAreaLaw.lean").write_text(
                "theorem top_grid_lemma : True := trivial\n"
                "namespace PhysProof.GridAreaLaw\n"
                "theorem area_law_bound : Nat := by\n"
                "  have hsep : Nat := 0\n"
                "  exact hsep\n"
                "namespace InnerClosed\n"
                "def innerSecret : Nat := 1\n"
                "end InnerClosed\n"
                "end PhysProof.GridAreaLaw\n",
                encoding="utf-8",
            )
            rec = proj / "modqual.md"
            rec.write_text(
                "Valid: `PhysProof.Targets.GridAreaLaw`, "
                "`PhysProof.GridAreaLaw.area_law_bound`, "
                "`PhysProof.Targets.GridAreaLaw.area_law_bound`, "
                "`PhysProof.Targets.GridAreaLaw.top_grid_lemma`, and "
                "`PhysProof.Targets.GridAreaLaw.InnerClosed.innerSecret`.\n"
                "Invalid: `PhysProof.Targets.GridAreaLaw.hsep`, "
                "`PhysProof.Targets.GridAreaLaw.stones_theorem`, "
                "`PhysProof.Targets.GridAreaLaw.BoseFockSpace.ccr`, and "
                "`PhysProof.Targets.GridAreaLaw.innerSecret`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            flagged = {f["name"] for f in res["findings"]}
            self.assertEqual(
                flagged,
                {
                    "PhysProof.Targets.GridAreaLaw.hsep",
                    "PhysProof.Targets.GridAreaLaw.stones_theorem",
                    "PhysProof.Targets.GridAreaLaw.BoseFockSpace.ccr",
                    "PhysProof.Targets.GridAreaLaw.innerSecret",
                },
            )

    def test_untracked_decl_index_json_ignored_by_check_records(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-declidx-") as td:
            proj = Path(td)
            (proj / "PhysProof" / "Real").mkdir(parents=True)
            (proj / "PhysProof" / "Real" / "Mod.lean").write_text(
                "theorem real_source_decl : True := trivial\n", encoding="utf-8"
            )
            (proj / ".decl-index.json").write_text(
                json.dumps(
                    {
                        "ns": ["PhysProof.GhostIndexNamespace"],
                        "o": [[[1, "def", "fake", 0]]],
                        "declarations": [
                            "PhysProof.GhostIndexNamespace.fake",
                            "ghost_only_in_decl_index",
                        ],
                    }
                ),
                encoding="utf-8",
            )
            rec = proj / "idx.md"
            rec.write_text(
                "Source: theorem `real_source_decl` in `PhysProof.Real.Mod`.\n"
                "Index-only ghosts: `PhysProof.GhostIndexNamespace`, "
                "`PhysProof.GhostIndexNamespace.fake`, and "
                "def `ghost_only_in_decl_index`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            self.assertEqual(
                {f["name"] for f in res["findings"]},
                {
                    "PhysProof.GhostIndexNamespace",
                    "PhysProof.GhostIndexNamespace.fake",
                    "ghost_only_in_decl_index",
                },
            )

    def test_multiline_strings_char_literals_comments_and_syntax_quotations(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-str-") as td:
            proj = Path(td)
            (proj / "PhysProof" / "N").mkdir(parents=True)
            (proj / "PhysProof" / "N" / "StrEdge.lean").write_text(
                "namespace PhysProof.N\n"
                'def msg : String := "first line with \\"escaped quote\\"\n'
                "namespace PhysProof.N.Evil\n"
                "def in_multiline_string : Nat := 0\n"
                '"\n'
                'def rawMsg : String := r#"\n'
                "namespace PhysProof.N.RawEvil\n"
                "def in_raw_string : Nat := 0\n"
                '"#\n'
                "def quoteChar : Char := '\"'\n"
                "def realAfterQuoteChar : Nat := 1\n"
                "/- outer /- nested -/\n"
                "namespace PhysProof.N.CommentEvil\n"
                "def in_comment : Nat := 0\n"
                "-/\n"
                "/-/--\n"
                "def in_weird_comment : Nat := 0\n"
                "-/\n"
                "def stxSample := `(command|\n"
                "  namespace Hidden\n"
                "  def inside_stx_quote : Nat := 1\n"
                "  end Hidden)\n"
                "def afterSyntaxQuote : Nat := 2\n"
                "end PhysProof.N\n",
                encoding="utf-8",
            )
            rec = proj / "str.md"
            rec.write_text(
                "Real: `PhysProof.N.realAfterQuoteChar` and `PhysProof.N.afterSyntaxQuote`.\n"
                "Ghosts: `PhysProof.N.Evil`, `PhysProof.N.Evil.in_multiline_string`, "
                "`PhysProof.N.RawEvil.in_raw_string`, `PhysProof.N.CommentEvil.in_comment`, "
                "`PhysProof.N.in_weird_comment`, `PhysProof.N.Hidden.inside_stx_quote`, "
                "and `PhysProof.N.Hidden.afterSyntaxQuote`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            self.assertEqual(
                {f["name"] for f in res["findings"]},
                {
                    "PhysProof.N.Evil",
                    "PhysProof.N.Evil.in_multiline_string",
                    "PhysProof.N.RawEvil.in_raw_string",
                    "PhysProof.N.CommentEvil.in_comment",
                    "PhysProof.N.in_weird_comment",
                    "PhysProof.N.Hidden.inside_stx_quote",
                    "PhysProof.N.Hidden.afterSyntaxQuote",
                },
            )

    def test_preblanked_code_spans_prevent_window_bisection_bugs(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-window-") as td:
            proj = Path(td)
            (proj / "PhysProof" / "Real").mkdir(parents=True)
            (proj / "PhysProof" / "Real" / "Mod.lean").write_text(
                "class LogSobInequality (α : Type) : Prop\n"
                "theorem hvar : True := trivial\n",
                encoding="utf-8",
            )

            # Case A: 260-char before-window starts strictly inside an earlier backtick span
            # containing the word `planned`; must NOT excuse a real fabricated module!
            code_with_planned = "`" + ("x" * 80) + " planned " + ("y" * 80) + "`"
            filler_prose = " and verified in kernel: " + ("z" * 110) + " "
            # Distance from end of `planned` to citation is < 260, while opening tick is > 260 away.
            line_a = code_with_planned + filler_prose + "`PhysProof.FakeBisected.Ghost`\n"
            cite_pos_a = line_a.index("`PhysProof.FakeBisected.Ghost`")
            self.assertGreater(cite_pos_a, 260)
            self.assertLess(cite_pos_a - line_a.index("planned"), 260)

            # Case B: 260-char before-window bisects an earlier benign code span right before
            # real prose `planned` and another code span; must STILL excuse the planned citation!
            early_span = "`" + ("a" * 90) + "`"
            mid_prose_and_span = (
                " planned next step alongside `LogSobInequality` "
                + ("b" * 140)
                + " `PhysProof.FuturePlanned.Target`\n"
            )
            line_b = early_span + mid_prose_and_span
            cite_pos_b = line_b.index("`PhysProof.FuturePlanned.Target`")
            self.assertGreater(cite_pos_b, 260)
            self.assertLess(cite_pos_b - early_span.rindex("`"), 260)

            # Case C: 80-char after-window starting inside a code span before `retires` + `(`:1304`)`.
            line_c = (
                "**Action.** Add a `LogSobInequality` instance tied to a probability measure "
                'and prove `hvar` there. This retires the "abstraction caveat" (`:1304`) '
                "for that instance.\n"
            )

            rec = proj / "windows.md"
            rec.write_text(line_a + "\n" + line_b + "\n" + line_c, encoding="utf-8")
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            self.assertEqual(
                [f["name"] for f in res["findings"]],
                ["PhysProof.FakeBisected.Ghost"],
            )

    def test_cli_and_merged_wave4_receipt_on_repo_root(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-cli-") as td:
            proj = Path(td)
            (proj / "PhysProof.lean").write_text("", encoding="utf-8")
            (proj / "PhysProof" / "ModTest").mkdir(parents=True)
            (proj / "PhysProof" / "ModTest" / "Kinds.lean").write_text(
                "namespace PhysProof.ModTest\n"
                "@[simp] public def pubDef : Nat := 0\n"
                "private theorem privThm : True := trivial\n"
                "protected lemma protLem : True := trivial\n"
                "noncomputable abbrev ncAbbrev : Nat := 1\n"
                "end PhysProof.ModTest\n",
                encoding="utf-8",
            )
            rec_ok = proj / "ok.md"
            rec_ok.write_text(
                "Checked `PhysProof.lean`, `PhysProof.ModTest.pubDef`, "
                "`PhysProof.ModTest.privThm`, `PhysProof.ModTest.protLem`, and "
                "`PhysProof.ModTest.ncAbbrev`.\n",
                encoding="utf-8",
            )
            cli_ok = subprocess.run(
                [
                    sys.executable,
                    str(SCRIPTS / "lint-name-existence.py"),
                    "--root",
                    str(proj),
                    "--json",
                    "--check-records",
                    str(rec_ok),
                ],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(cli_ok.returncode, 0, cli_ok.stdout + cli_ok.stderr)
            payload = json.loads(cli_ok.stdout)
            self.assertEqual(payload["findings"], [])
            self.assertEqual(payload["citations_checked"], 5)
            self.assertFalse((proj / ".name-existence-report.json").exists())

        w4_receipt = ROOT / "META" / "gemini-arch-layers-and-lean-followups-2026-11-12" / "receipt.md"
        if not w4_receipt.is_file():
            self.skipTest(f"{w4_receipt} not present in this checkout")
        w4_res = self.lne.check_records([str(w4_receipt)], root_dir=str(ROOT))
        self.assertEqual(w4_res["findings"], [])
        self.assertEqual(w4_res["citations_checked"], 29)


if __name__ == "__main__":
    unittest.main()
