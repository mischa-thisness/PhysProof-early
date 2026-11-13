#!/usr/bin/env python3
"""Unit and regression tests for `scripts/lint-name-existence.py --check-records`
scope tracking (`section`/`noncomputable section`/`mutual`/`namespace`/`end`),
`.lean` root/path verification, and cross-file namespace qualification.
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

    def test_section_and_noncomputable_section_preserve_enclosing_namespace(self) -> None:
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
                "noncomputable section\n"
                "def insideUnnamedNoncomp : Nat := 2\n"
                "end\n"
                "mutual\n"
                "  def mutA : Nat := 0\n"
                "  def mutB : Nat := mutA\n"
                "end\n"
                "noncomputable def toMState : Nat := 3\n"
                "public def pubBridge : Nat := 4\n"
                "end PhysProof.QuantumDarwinism\n"
                "def rootOnlyAfterEnd : Nat := 5\n",
                encoding="utf-8",
            )
            rec = proj / "record.md"
            rec.write_text(
                "Verified `PhysProof.QuantumDarwinism`, "
                "`PhysProof.QuantumDarwinism.insideNamedSec`, "
                "`PhysProof.QuantumDarwinism.insideUnnamedNoncomp`, "
                "`PhysProof.QuantumDarwinism.mutB`, "
                "`PhysProof.QuantumDarwinism.toMState`, and "
                "`PhysProof.QuantumDarwinism.pubBridge`, plus def `rootOnlyAfterEnd`.\n"
                "Fabricated: `PhysProof.QuantumDarwinism.nonexistentGhost` and "
                "`PhysProof.QuantumDarwinism.rootOnlyAfterEnd`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            flagged = {f["name"] for f in res["findings"]}
            self.assertEqual(
                flagged,
                {
                    "PhysProof.QuantumDarwinism.nonexistentGhost",
                    "PhysProof.QuantumDarwinism.rootOnlyAfterEnd",
                },
            )

    def test_nested_namespaces_and_dotted_declarations(self) -> None:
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
                "end PhysProof.CookLevin.BoundedExpr\n",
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
            self.assertIn(
                "PhysProof.CookLevin.BoundedExpr.Expr.correct_var",
                univ.qual_decls_and_ns,
            )

            rec = proj / "nested.md"
            rec.write_text(
                "Proved theorem `A.B.C.inside_bc`, theorem `A.d`, "
                "theorem `A.Split.in_split_only`, "
                "`PhysProof.CookLevin.BoundedExpr.Expr.correct_lit`, and "
                "`PhysProof.CookLevin.BoundedExpr.Expr.correct_var`.\n"
                "Bad: theorem `A.B.C.d`, theorem `A.Split.Pair.in_split_only`, "
                "and `PhysProof.CookLevin.BoundedExpr.Expr.ghost_lit`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            flagged = {f["name"] for f in res["findings"]}
            self.assertEqual(
                flagged,
                {
                    "A.B.C.d",
                    "A.Split.Pair.in_split_only",
                    "PhysProof.CookLevin.BoundedExpr.Expr.ghost_lit",
                },
            )

    def test_root_lean_file_and_fabricated_lean_files(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-rootfile-") as td:
            proj = Path(td)
            (proj / "PhysProof" / "Demo").mkdir(parents=True)
            (proj / "PhysProof" / "Demo" / "RealMod.lean").write_text(
                "theorem ok_thm : True := trivial\n", encoding="utf-8"
            )
            rec = proj / "rootcheck.md"
            rec.write_text(
                "Checked `PhysProof.lean`, `RealMod.lean`, `PhysProof/Demo/RealMod.lean`, "
                "`NonexistentRoot.lean`, and `PhysProof.GhostRoot.lean`.\n",
                encoding="utf-8",
            )

            # Before creating PhysProof.lean at root: PhysProof.lean must also be flagged
            res_without_root = self.lne.check_records([str(rec)], root_dir=str(proj))
            self.assertEqual(
                {f["name"] for f in res_without_root["findings"]},
                {"PhysProof.lean", "NonexistentRoot.lean", "PhysProof.GhostRoot.lean"},
            )

            # Once PhysProof.lean exists at root: PhysProof.lean passes, ghosts remain flagged
            (proj / "PhysProof.lean").write_text("import PhysProof.Demo.RealMod\n", encoding="utf-8")
            res_with_root = self.lne.check_records([str(rec)], root_dir=str(proj))
            self.assertEqual(
                {f["name"] for f in res_with_root["findings"]},
                {"NonexistentRoot.lean", "PhysProof.GhostRoot.lean"},
            )

    def test_cross_file_namespace_and_package_directory_vs_ghost_module(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-crossns-") as td:
            proj = Path(td)
            # Deliberately do NOT create PhysProof/Axioms/ directory, so PhysProof.Axioms
            # is resolved strictly via cross-file `namespace PhysProof.Axioms` in Analysis/Foo.lean.
            (proj / "PhysProof" / "Analysis").mkdir(parents=True)
            (proj / "PhysProof" / "Demo").mkdir(parents=True)
            (proj / "PhysProof" / "Analysis" / "Foo.lean").write_text(
                "namespace PhysProof.Axioms\n"
                "structure OrthogonalizingEvolution where\n"
                "  action : Nat\n"
                "theorem margolus_levitin_action_lower_bound_axiom : True := trivial\n"
                "end PhysProof.Axioms\n",
                encoding="utf-8",
            )
            (proj / "PhysProof" / "Demo" / "RealMod.lean").write_text(
                "theorem demo_ok : True := trivial\n", encoding="utf-8"
            )
            rec = proj / "cross.md"
            rec.write_text(
                "Valid: `PhysProof.Axioms`, `PhysProof.Axioms.OrthogonalizingEvolution`, "
                "`PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom`, "
                "`PhysProof.Demo`, `PhysProof.Demo.RealMod`.\n"
                "Invalid: `PhysProof.Axioms.FakeAxiom999` and `PhysProof.Demo.GhostMod`.\n",
                encoding="utf-8",
            )
            res = self.lne.check_records([str(rec)], root_dir=str(proj))
            flagged = {f["name"] for f in res["findings"]}
            self.assertEqual(
                flagged,
                {"PhysProof.Axioms.FakeAxiom999", "PhysProof.Demo.GhostMod"},
            )

    def test_declaration_modifiers_and_cli_exit_codes(self) -> None:
        with tempfile.TemporaryDirectory(prefix="physproof-lne-mods-") as td:
            proj = Path(td)
            (proj / "PhysProof" / "ModTest").mkdir(parents=True)
            (proj / "PhysProof" / "ModTest" / "Kinds.lean").write_text(
                "namespace PhysProof.ModTest\n"
                "@[simp] public def pubDef : Nat := 0\n"
                "private theorem privThm : True := trivial\n"
                "protected lemma protLem : True := trivial\n"
                "noncomputable abbrev ncAbbrev : Nat := 1\n"
                "structure MyStruct where\n"
                "  val : Nat\n"
                "class MyClass (α : Type) where\n"
                "  op : α → α\n"
                "inductive MyInd where\n"
                "  | mk : MyInd\n"
                "opaque myOpaque : Nat\n"
                "axiom myAxiom : True\n"
                "def _root_.PhysProof.RootEscaped.escapedDef : Nat := 7\n"
                "end PhysProof.ModTest\n",
                encoding="utf-8",
            )
            rec_ok = proj / "ok.md"
            rec_ok.write_text(
                "Checked `PhysProof.ModTest.pubDef`, `PhysProof.ModTest.privThm`, "
                "`PhysProof.ModTest.protLem`, `PhysProof.ModTest.ncAbbrev`, "
                "`PhysProof.ModTest.MyStruct`, `PhysProof.ModTest.MyClass`, "
                "`PhysProof.ModTest.MyInd`, `PhysProof.ModTest.myOpaque`, "
                "`PhysProof.ModTest.myAxiom`, and `PhysProof.RootEscaped.escapedDef`.\n",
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
            self.assertEqual(payload["citations_checked"], 10)

    def test_live_repo_and_wave4_receipt_zero_fabricated_citations(self) -> None:
        # 1. Verify against current repository root using real cross-file namespaces
        with tempfile.TemporaryDirectory(prefix="physproof-lne-live-") as td:
            probe_md = Path(td) / "live_probe.md"
            probe_md.write_text(
                "Root `PhysProof.lean`, `PhysProof.QuantumDarwinism.toMState`, "
                "`PhysProof.CookLevin.BoundedExpr.Expr.correct_lit`, "
                "`PhysProof.NativeCount.isGeneratedNativeAxiom`, "
                "`PhysProof.Metatheory.SheafOfSorries.SheafOfSorriesAgenda`, and "
                "`PhysProof.QuantumInfoBridge.densityOperator_equiv_MState`.\n",
                encoding="utf-8",
            )
            live_res = self.lne.check_records([str(probe_md)], root_dir=str(ROOT))
            self.assertEqual(live_res["findings"], [])
            self.assertEqual(live_res["citations_checked"], 6)

        # 2. Verify read-only against Wave 4 receipt in its worktree (or merged META path)
        w4_worktree = Path(
            "/home/mischa/projects/PhysProof/.worktrees/gemini-arch-layers-and-lean-followups-2026-11-12"
        )
        w4_rel = Path("META/gemini-arch-layers-and-lean-followups-2026-11-12/receipt.md")
        if (w4_worktree / w4_rel).is_file():
            w4_res = self.lne.check_records(
                [str(w4_worktree / w4_rel)], root_dir=str(w4_worktree)
            )
            self.assertEqual(w4_res["findings"], [])
            self.assertGreaterEqual(w4_res["citations_checked"], 25)
        elif (ROOT / w4_rel).is_file():
            w4_res = self.lne.check_records([str(ROOT / w4_rel)], root_dir=str(ROOT))
            self.assertEqual(w4_res["findings"], [])
            self.assertGreaterEqual(w4_res["citations_checked"], 25)


if __name__ == "__main__":
    unittest.main()
