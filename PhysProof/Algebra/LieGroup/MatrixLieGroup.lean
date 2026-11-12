/- @dashboard
id: matrix_lie
label: Matrix Lie Groups
phase: 2
difficulty: medium
blocks: compact_simple, representations, special_orthogonal
blockedBy:
desc: SU(n) as a matrix Lie group with smooth manifold structure
relevance: The gauge group of Yang-Mills theory is a compact simple Lie group. SU(3) for QCD, SU(2) x U(1) for electroweak. Matrix Lie groups provide the concrete representations needed for the Yang-Mills action.
diffRationale: Mathlib has LieGroup and LieAlgebra abstractly, plus some matrix group basics. Need to prove SU(n) is a Lie group with correct Lie algebra. Moderate -- mostly connecting existing pieces.
ref: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 1-3
url: https://en.wikipedia.org/wiki/Matrix_group
links:
  - Wikipedia: Matrix group | https://en.wikipedia.org/wiki/Matrix_group | wikipedia
  - Wikipedia: Special unitary group | https://en.wikipedia.org/wiki/Special_unitary_group | wikipedia
  - Wikipedia: Unitary group | https://en.wikipedia.org/wiki/Unitary_group | wikipedia
  - Wikipedia: Lie group | https://en.wikipedia.org/wiki/Lie_group | wikipedia
  - nLab: Unitary group | https://ncatlab.org/nlab/show/unitary+group | nlab
  - Mathlib: LieGroup | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Geometry/Manifold/Instances/UnitsOfNormedAlgebra.html | mathlib
  - Mathlib: Matrix.unitaryGroup | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/UnitaryGroup.html | mathlib
  - Hall, Lie Groups, Lie Algebras, and Representations | https://doi.org/10.1007/978-3-319-13467-3 | textbook
  - Yang & Mills 1954: Conservation of Isotopic Spin and Isotopic Gauge Invariance | https://doi.org/10.1103/PhysRev.96.191 | paper
  - Hall 2000: An Elementary Introduction to Groups and Representations | https://arxiv.org/abs/math-ph/0005032 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Matrix Lie Groups: SU(n), U(n), and helpers

-- gemini-suggest: Propose aligning `SpecialUnitaryGroup` and `SpecialOrthogonalGroup` with `Mathlib.LinearAlgebra.UnitaryGroup` and `Mathlib.LinearAlgebra.OrthogonalGroup` while adding the `LieGroup` structure using `Mathlib.Geometry.Manifold.Instances.UnitsOfNormedAlgebra`.
-- STATUS: ACCEPTED -- all Mathlib paths confirmed. Mathlib paths: Mathlib.LinearAlgebra.UnitaryGroup, Mathlib.Geometry.Manifold.Instances.UnitsOfNormedAlgebra

This file defines the special unitary group SU(n) and related structures.
SO(n) theory is in `SpecialOrthogonalGroup.lean`.
-/

/- NARRATIVE
Matrix Lie groups are the concrete incarnations of the abstract gauge symmetries
that govern fundamental interactions. This file constructs SU(n) as a subgroup of
the unitary matrices satisfying det = 1, establishes its smooth manifold and Lie
group structure, and connects it to Mathlib's `Matrix.unitaryGroup`. In Yang-Mills
theory, the gauge group is always a compact matrix Lie group -- SU(3) for the
strong force, SU(2) for the weak force, U(1) for electromagnetism. The matrix
representation is essential for computing the Yang-Mills action S[A] = Tr(F ^ *F),
where the trace is literally the matrix trace in the defining representation.
-/

/- PLAIN
This file builds the **rulebook for a family of rotations** — the matrices that count as legal turns of a quantum system (the group SU(n), with SU(2) the home of quantum spin). The group is a smooth curved surface, and right at the identity sits a flat space of **generators** (its Lie algebra). The file proves that a **'growing' operation, the matrix exponential, always carries a generator back onto the surface**, so every grown rotation stays legal — then measures the family's exact size (dimension n²−1) and shape (the cyclic bracket relations T₁→T₂→T₃ and a negative-definite **Killing** ruler).
confidence: 80
breaks: The picture shows nothing of why the generators must be skew-Hermitian and traceless (so that det e^X = 1), and this file does NOT actually prove the SU(2)-to-SO(3) double cover that the usual spin story invokes.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="44" r="22" stroke="var(--green)"/>
  <line x1="14" y1="22" x2="66" y2="22" stroke="var(--text2)"/>
  <line x1="40" y1="22" x2="58" y2="22" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="40" cy="22" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <path d="M58 22 Q64 28 54 28" stroke="var(--green)"/>
  <polyline points="57,25 54,28 51,26" stroke="var(--green)"/>
  <polygon points="32,46 44,46 38,56" stroke="var(--text2)"/>
  <circle cx="32" cy="46" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="44" cy="46" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="38" cy="56" r="2" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: [Bröcker-tom Dieck, Theorem III.1.1](https://link.springer.com/book/10.1007/978-3-662-12918-0)
  url: https://link.springer.com/book/10.1007/978-3-662-12918-0
  doi: 10.1007/978-3-662-12918-0

PAPER: Brocker & tom Dieck, Representations of Compact Lie Groups, Theorem I.1.1 (https://doi.org/10.1007/978-3-662-12918-0)
  url: https://doi.org/10.1007/978-3-662-12918-0
  doi: 10.1007/978-3-662-12918-0

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Prop. 1.22
  url: https://doi.org/10.1007/978-0-387-21554-9_7
  doi: 10.1007/978-0-387-21554-9_7

PAPER: [Hall, Lie Groups, Lie Algebras, and Representations; Knapp, Lie Groups Beyond an Introduction](https://link.springer.com/book/10.1007/978-3-319-13467-3)
  url: https://link.springer.com/book/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3

PAPER: Horn & Johnson, Matrix Analysis, Thm 2.5.4
  url: https://doi.org/10.1017/CBO9781139020411
  doi: 10.1017/CBO9781139020411

PAPER: Standard complex analysis

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Prop. 2.9
  url: https://doi.org/10.1007/978-0-387-21554-9_7
  doi: 10.1007/978-0-387-21554-9_7

PAPER: Bröcker & tom Dieck, Representations of Compact Lie Groups, III.8.13
  url: https://doi.org/10.1007/978-3-662-12918-0
  doi: 10.1007/978-3-662-12918-0
  cited_by: 502

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Example 3.27
  url: https://doi.org/10.1007/978-0-387-21554-9_2
  doi: 10.1007/978-0-387-21554-9_2
  cited_by: 4

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Prop. 1.3
  url: https://doi.org/10.1007/978-0-387-21554-9_7
  doi: 10.1007/978-0-387-21554-9_7

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, §1.3
  url: https://doi.org/10.1007/978-0-387-21554-9_7
  doi: 10.1007/978-0-387-21554-9_7

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Prop 1.16
  url: https://doi.org/10.1007/978-0-387-21554-9_7
  doi: 10.1007/978-0-387-21554-9_7

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Prop 1.17
  url: https://doi.org/10.1007/978-0-387-21554-9_7
  doi: 10.1007/978-0-387-21554-9_7

PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Theorem 1.17
  url: https://doi.org/10.1007/978-0-387-21554-9_7
  doi: 10.1007/978-0-387-21554-9_7
-/

import Mathlib.Algebra.Module.StablyFree.Basic
import Mathlib.Algebra.Order.Archimedean.Real.Hom
import Mathlib.Algebra.Ring.IsFormallyReal
import Mathlib.Analysis.CStarAlgebra.Module.Constructions
import Mathlib.Analysis.InnerProductSpace.JointEigenspace
import Mathlib.Analysis.LocallyConvex.AbsConvexOpen
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Data.Fin.Tuple.Embedding
import Mathlib.LinearAlgebra.Matrix.Permutation
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.RingTheory.Coalgebra.IsFrobenius
import Mathlib.RingTheory.Etale.Weakly
import Mathlib.RingTheory.Finiteness.ModuleFinitePresentation
import Mathlib.RingTheory.Flat.TorsionFree
import Mathlib.RingTheory.HopfAlgebra.Basic
import Mathlib.RingTheory.SimpleRing.Principal
import Mathlib.RingTheory.TotallySplit
import Mathlib.Topology.Compactness.DeltaGeneratedSpace
import Mathlib.Util.AssertNoSorry
import PhysProof.Algebra.LieGroup.SpecialUnitarySimplyConnected

noncomputable section

namespace PhysProof

/-! ### Helper lemmas for Lie algebra dimension proofs -/
section LieAlgDimHelpers
open Matrix Complex

lemma card_strictUpperTri (n : ℕ) :
    Fintype.card {p : Fin n × Fin n // p.1 < p.2} = n * (n - 1) / 2 := by
  have h1 : Fintype.card {p : Fin n × Fin n // p.1 < p.2} =
    Fintype.card (Σ j : Fin n, Fin j.val) :=
    Fintype.card_congr {
      toFun := fun ⟨⟨i, j⟩, h⟩ => ⟨j, ⟨i.val, h⟩⟩
      invFun := fun ⟨j, i⟩ => ⟨⟨⟨i.val, lt_trans i.isLt j.isLt⟩, j⟩, i.isLt⟩
      left_inv := by intro ⟨⟨i, j⟩, h⟩; simp
      right_inv := by intro ⟨j, i⟩; simp }
  rw [h1, Fintype.card_sigma]; simp only [Fintype.card_fin]
  rw [Fin.sum_univ_eq_sum_range (fun i => i) n]; exact Finset.sum_range_id n

def soLinearEquiv' (n : ℕ) (soN : Submodule ℝ (Matrix (Fin n) (Fin n) ℝ))
    (hsoN : ∀ X : Matrix (Fin n) (Fin n) ℝ, X ∈ soN ↔ Matrix.transpose X = -X) :
    soN ≃ₗ[ℝ] ({p : Fin n × Fin n // p.1 < p.2} → ℝ) :=
  LinearEquiv.ofBijective
    ({ toFun := fun X p => (X : Matrix (Fin n) (Fin n) ℝ) p.val.1 p.val.2
       map_add' := by intros; ext; simp
       map_smul' := by intros; ext; simp } : soN →ₗ[ℝ] _)
    ⟨by
      intro ⟨X, hX⟩ ⟨Y, hY⟩ heq; apply Subtype.ext; ext i j
      rw [hsoN] at hX hY
      have h : ∀ p : {p : Fin n × Fin n // p.1 < p.2},
        X p.val.1 p.val.2 = Y p.val.1 p.val.2 := congr_fun heq
      by_cases hij : i < j
      · exact h ⟨(i, j), hij⟩
      · by_cases hji : j < i
        · have := h ⟨(j, i), hji⟩
          have hXe : X i j = -X j i := by
            have := congr_fun (congr_fun hX j) i
            simp [transpose_apply, Matrix.neg_apply] at this; linarith
          have hYe : Y i j = -Y j i := by
            have := congr_fun (congr_fun hY j) i
            simp [transpose_apply, Matrix.neg_apply] at this; linarith
          linarith
        · have : i = j := le_antisymm (not_lt.mp hji) (not_lt.mp hij); subst this
          have hXd : X i i = 0 := by
            have := congr_fun (congr_fun hX i) i
            simp [transpose_apply, Matrix.neg_apply] at this; linarith
          have hYd : Y i i = 0 := by
            have := congr_fun (congr_fun hY i) i
            simp [transpose_apply, Matrix.neg_apply] at this; linarith
          linarith
    , by
      intro f
      refine ⟨⟨Matrix.of (fun i j => if h : i < j then f ⟨(i, j), h⟩
        else if h' : j < i then -f ⟨(j, i), h'⟩ else 0), (hsoN _).mpr ?_⟩, ?_⟩
      · ext i j
        change (if h : j < i then f ⟨(j, i), h⟩
          else if h' : i < j then -f ⟨(i, j), h'⟩ else 0) =
          -(if h : i < j then f ⟨(i, j), h⟩
            else if h' : j < i then -f ⟨(j, i), h'⟩ else 0)
        by_cases hij : i < j
        · simp only [dif_pos hij, dif_neg (not_lt.mpr (le_of_lt hij))]
        · by_cases hji : j < i
          · simp only [dif_neg hij, dif_pos hji]; ring
          · simp only [dif_neg hij, dif_neg hji]; ring
      · ext ⟨⟨i, j⟩, hij⟩; simp [dif_pos hij] ⟩

private abbrev SUBasisIndex (n : ℕ) : Type :=
  ({p : Fin n × Fin n // p.1 < p.2} ⊕ {p : Fin n × Fin n // p.1 < p.2}) ⊕ Fin (n - 1)

lemma skewHerm_entry_conj {n : ℕ} {X : Matrix (Fin n) (Fin n) ℂ}
    (hX : conjTranspose X = -X) (i j : Fin n) :
    starRingEnd ℂ (X i j) = -X j i := by
  have := congr_fun (congr_fun hX j) i
  simp [conjTranspose_apply, Matrix.neg_apply] at this; exact this

lemma skewHerm_diag_re {n : ℕ} {X : Matrix (Fin n) (Fin n) ℂ}
    (hX : conjTranspose X = -X) (i : Fin n) : (X i i).re = 0 := by
  have h := skewHerm_entry_conj hX i i
  have : (X i i).re = -(X i i).re := by
    have := congr_arg Complex.re h; simp [Complex.conj_re] at this; linarith
  linarith

private lemma skewHerm_traceless_last {m : ℕ}
    {X : Matrix (Fin (m + 1)) (Fin (m + 1)) ℂ} (htr : X.trace = 0) :
    (X (Fin.last m) (Fin.last m)).im =
    -(∑ k : Fin m, (X k.castSucc k.castSucc).im) := by
  have htrace : ∑ k : Fin (m + 1), X k k = 0 := htr
  rw [Fin.sum_univ_castSucc] at htrace
  have h1 : X (Fin.last m) (Fin.last m) = -(∑ k : Fin m, X k.castSucc k.castSucc) := by
    rw [eq_neg_iff_add_eq_zero, add_comm]; exact htrace
  conv_lhs => rw [h1]; rw [Complex.neg_im, im_sum]

private def suExtract (n : ℕ) (X : Matrix (Fin n) (Fin n) ℂ) (idx : SUBasisIndex n) : ℝ :=
  match idx with
  | Sum.inl (Sum.inl p) => (X p.val.1 p.val.2).re
  | Sum.inl (Sum.inr p) => (X p.val.1 p.val.2).im
  | Sum.inr k => (X ⟨k.val, by omega⟩ ⟨k.val, by omega⟩).im

private def suLinearEquiv' (n : ℕ) (hn : 1 ≤ n)
    (suN : Submodule ℝ (Matrix (Fin n) (Fin n) ℂ))
    (hsuN : ∀ X, X ∈ suN ↔ (conjTranspose X = -X ∧ X.trace = 0)) :
    suN ≃ₗ[ℝ] (SUBasisIndex n → ℝ) :=
  LinearEquiv.ofBijective
    ({ toFun := fun X idx => suExtract n (X : Matrix (Fin n) (Fin n) ℂ) idx
       map_add' := by
         intro X Y; ext idx
         simp only [Submodule.coe_add, Pi.add_apply, suExtract]
         rcases idx with (⟨⟨i, j⟩, hij⟩ | ⟨⟨i, j⟩, hij⟩) | ⟨k, hk⟩ <;>
           simp [Complex.add_re, Complex.add_im]
       map_smul' := by
         intro r X; ext idx
         change suExtract n (r • (X : Matrix (Fin n) (Fin n) ℂ)) idx =
           r * suExtract n (X : Matrix (Fin n) (Fin n) ℂ) idx
         unfold suExtract
         rcases idx with (⟨⟨i, j⟩, hij⟩ | ⟨⟨i, j⟩, hij⟩) | ⟨k, hk⟩ <;>
           simp [Pi.smul_apply, Complex.smul_re, Complex.smul_im, smul_eq_mul]
     } : suN →ₗ[ℝ] _)
    ⟨by
      intro ⟨X, hXmem⟩ ⟨Y, hYmem⟩ heq
      rw [hsuN] at hXmem hYmem
      obtain ⟨hXskew, hXtr⟩ := hXmem; obtain ⟨hYskew, hYtr⟩ := hYmem
      apply Subtype.ext; ext i j
      have hcoord : ∀ idx, suExtract n X idx = suExtract n Y idx := congr_fun heq
      by_cases hij : i < j
      · exact Complex.ext (hcoord (Sum.inl (Sum.inl ⟨(i, j), hij⟩)))
          (hcoord (Sum.inl (Sum.inr ⟨(i, j), hij⟩)))
      · by_cases hji : j < i
        · exact neg_injective (by
            rw [← skewHerm_entry_conj hXskew j i, ← skewHerm_entry_conj hYskew j i,
              Complex.ext (hcoord (Sum.inl (Sum.inl ⟨(j, i), hji⟩)))
                (hcoord (Sum.inl (Sum.inr ⟨(j, i), hji⟩)))])
        · have hij_eq : i = j := le_antisymm (not_lt.mp hji) (not_lt.mp hij); subst hij_eq
          have him : (X i i).im = (Y i i).im := by
            by_cases hi : i.val < n - 1
            · exact hcoord (Sum.inr ⟨i.val, hi⟩)
            · obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : n ≠ 0)
              have hi_eq : i = Fin.last m := Fin.ext (by simp [Fin.val_last]; omega)
              subst hi_eq
              rw [skewHerm_traceless_last hXtr, skewHerm_traceless_last hYtr]
              congr 1; apply Finset.sum_congr rfl; intro k _
              rw [show (k.castSucc : Fin (m + 1)) = ⟨k.val, by omega⟩ from Fin.ext (by simp)]
              exact hcoord (Sum.inr ⟨k.val, by omega⟩)
          exact Complex.ext (by linarith [skewHerm_diag_re hXskew i, skewHerm_diag_re hYskew i]) him
    , by
      intro f
      obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : n ≠ 0)
      let diagIm : Fin (m + 1) → ℝ := fun k =>
        if h : k.val < m then f (Sum.inr ⟨k.val, by omega⟩)
        else -(∑ j : Fin m, f (Sum.inr ⟨j.val, by omega⟩))
      let X : Matrix (Fin (m + 1)) (Fin (m + 1)) ℂ := Matrix.of fun i j =>
        if h : i < j then ⟨f (Sum.inl (Sum.inl ⟨(i, j), h⟩)),
                           f (Sum.inl (Sum.inr ⟨(i, j), h⟩))⟩
        else if h' : j < i then
          -(starRingEnd ℂ ⟨f (Sum.inl (Sum.inl ⟨(j, i), h'⟩)),
                           f (Sum.inl (Sum.inr ⟨(j, i), h'⟩))⟩)
        else ⟨0, diagIm i⟩
      refine ⟨⟨X, (hsuN X).mpr ⟨?_, ?_⟩⟩, ?_⟩
      · ext i j
        change star (X j i) = -(X i j)
        simp only [X, Matrix.of_apply]
        by_cases hij : i < j
        · simp only [dif_pos hij, dif_neg (not_lt.mpr hij.le), dif_pos hij]
          simp
        · by_cases hji : j < i
          · simp only [dif_neg hij, dif_pos hji, dif_pos hji, dif_neg (not_lt.mpr hji.le)]
            simp
          · have : i = j := le_antisymm (not_lt.mp hji) (not_lt.mp hij); subst this
            simp only [dif_neg (lt_irrefl i)]
            apply Complex.ext <;> simp [Complex.conj_re, Complex.conj_im]
      · change ∑ k : Fin (m + 1), X k k = 0
        simp only [X, Matrix.of_apply, dif_neg (lt_irrefl _)]
        apply Complex.ext
        · change (∑ k : Fin (m + 1), (⟨0, diagIm k⟩ : ℂ)).re = 0; rw [re_sum]; simp
        · change (∑ k : Fin (m + 1), (⟨0, diagIm k⟩ : ℂ)).im = 0; rw [im_sum]
          change ∑ k : Fin (m + 1), diagIm k = 0
          simp only [diagIm]
          rw [Fin.sum_univ_castSucc]
          simp only [Fin.val_castSucc, Fin.val_last, dif_neg (lt_irrefl m)]
          have : ∀ k : Fin m, k.val < m := fun k => k.isLt
          simp_rw [dif_pos (this _)]; simp
      · ext idx; simp only [LinearMap.coe_mk, AddHom.coe_mk, suExtract, X, Matrix.of_apply]
        rcases idx with (⟨⟨i, j⟩, hij⟩ | ⟨⟨i, j⟩, hij⟩) | ⟨k, hk⟩
        · simp [dif_pos hij]
        · simp [dif_pos hij]
        · simp only [dif_neg (lt_irrefl (⟨k, by omega⟩ : Fin (m + 1))), diagIm]
          rw [dif_pos (by omega : k < m)] ⟩

private lemma card_suBasisIndex (n : ℕ) (hn : 1 ≤ n) :
    Fintype.card (SUBasisIndex n) = n ^ 2 - 1 := by
  simp only [SUBasisIndex, Fintype.card_sum, Fintype.card_fin]
  rw [card_strictUpperTri n]
  have heven : 2 ∣ n * (n - 1) := (Nat.even_mul_pred_self n).two_dvd
  suffices h : n * (n - 1) + (n - 1) + 1 = n ^ 2 by omega
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : n ≠ 0)
  simp only [Nat.succ_sub_one, Nat.succ_eq_add_one]; ring

end LieAlgDimHelpers

/-!
### Special unitary group SU(n)
-/

/-- The special unitary group SU(n).

    SU(n) = {A ∈ Mₙ(ℂ) | A†A = 1, det A = 1}

    As a smooth manifold, SU(n) has dimension n² - 1.
    Special cases:
    - SU(1) = {1} (trivial)
    - SU(2) ≅ S³ (3-sphere, as a manifold)
    - SU(3) has dimension 8 (the 8 gluons of QCD)

    Note: Mathlib's `Matrix.unitaryGroup n ℂ` gives U(n).
    SU(n) is the subgroup with det = 1. -/
def SpecialUnitaryGroup (n : ℕ) : Type :=
  { A : Matrix (Fin n) (Fin n) ℂ //
    A * Matrix.conjTranspose A = 1 ∧ A.det = 1 }

-- SORRY STATUS: Mathlib likely has `Matrix.specialUnitaryGroup` or we can use
-- `Matrix.SpecialLinearGroup (Fin n) ℂ ⊓ Matrix.unitaryGroup (Fin n) ℂ`.
-- DIFFICULTY: Easy — check Mathlib and alias.

namespace SpecialUnitaryGroup

/-- SU(n) is a group under matrix multiplication -/
instance instGroup (n : ℕ) : Group (SpecialUnitaryGroup n) where
  mul A B := ⟨A.val * B.val, by
    constructor
    · rw [Matrix.conjTranspose_mul, Matrix.mul_assoc,
        ← Matrix.mul_assoc B.val, B.prop.1, Matrix.one_mul, A.prop.1]
    · simp [Matrix.det_mul, A.prop.2, B.prop.2]
    ⟩
  one := ⟨1, by
    constructor
    · simp [Matrix.conjTranspose_one]
    · simp
    ⟩
  inv A := ⟨Matrix.conjTranspose A.val, by
    constructor
    · rw [Matrix.conjTranspose_conjTranspose]
      exact mul_eq_one_comm.mp A.prop.1
    · simp [Matrix.det_conjTranspose, A.prop.2]
    ⟩
  mul_assoc := by
    intro ⟨A, _⟩ ⟨B, _⟩ ⟨C, _⟩
    apply Subtype.ext
    change A * B * C = A * (B * C)
    exact Matrix.mul_assoc A B C
  one_mul := by
    intro ⟨A, _⟩
    apply Subtype.ext
    change 1 * A = A
    exact Matrix.one_mul A
  mul_one := by
    intro ⟨A, _⟩
    apply Subtype.ext
    change A * 1 = A
    exact Matrix.mul_one A
  inv_mul_cancel := by
    intro ⟨A, hA⟩
    apply Subtype.ext
    change A.conjTranspose * A = 1
    exact mul_eq_one_comm.mp hA.1

/-- SU(n) has a topology as a subspace of Mₙ(ℂ) ≅ ℂ^{n²} -/
instance (n : ℕ) : TopologicalSpace (SpecialUnitaryGroup n) :=
  instTopologicalSpaceSubtype

/-- The historical matrix subtype is the native special unitary group with the
same subspace topology. This identity homeomorphism preserves every matrix entry. -/
def nativeHomeomorph (n : ℕ) :
    SpecialUnitaryGroup n ≃ₜ Matrix.specialUnitaryGroup (Fin n) ℂ :=
  Homeomorph.setCongr (s := {A : Matrix (Fin n) (Fin n) ℂ |
      A * A.conjTranspose = 1 ∧ A.det = 1})
    (t := (Matrix.specialUnitaryGroup (Fin n) ℂ : Set (Matrix (Fin n) (Fin n) ℂ))) (by
    apply Set.ext
    intro A
    change (A * A.conjTranspose = 1 ∧ A.det = 1) ↔
      A ∈ Matrix.specialUnitaryGroup (Fin n) ℂ
    rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff,
      Matrix.star_eq_conjTranspose])

@[simp] theorem nativeHomeomorph_apply_val (n : ℕ) (U : SpecialUnitaryGroup n) :
    (nativeHomeomorph n U).val = U.val := rfl

/-- SU(n) is compact.
    Proof: SU(n) ⊂ U(n) ⊂ Mₙ(ℂ), and U(n) is a closed bounded subset of Mₙ(ℂ).
    Every entry of a unitary matrix has norm ≤ 1, so SU(n) ⊆ (closedBall 0 1).matrix
    which is compact. SU(n) is closed as a preimage of {(1,1)} under continuous maps.
    A closed subset of a compact set is compact. -/
instance (n : ℕ) : CompactSpace (SpecialUnitaryGroup n) := by
  -- The underlying set in the matrix space
  let S : Set (Matrix (Fin n) (Fin n) ℂ) :=
    {A | A * Matrix.conjTranspose A = 1 ∧ A.det = 1}
  -- Step 1: S is closed
  have hS_closed : IsClosed S := by
    have h1 : IsClosed {A : Matrix (Fin n) (Fin n) ℂ | A * Matrix.conjTranspose A = 1} := by
      apply isClosed_singleton.preimage
      exact continuous_id.matrix_mul continuous_id.matrix_conjTranspose
    have h2 : IsClosed {A : Matrix (Fin n) (Fin n) ℂ | A.det = 1} :=
      isClosed_singleton.preimage continuous_id.matrix_det
    exact h1.inter h2
  -- Step 2: S ⊆ (closedBall 0 1).matrix (every entry of a unitary matrix has norm ≤ 1)
  have hS_sub : S ⊆ (Metric.closedBall (0 : ℂ) 1).matrix := by
    intro A ⟨hU, _⟩ i j
    simp only [Metric.mem_closedBall, dist_zero_right]
    have hA_unitary : A ∈ Matrix.unitaryGroup (Fin n) ℂ := by
      rw [Matrix.mem_unitaryGroup_iff]
      exact hU
    exact entry_norm_bound_of_unitary hA_unitary i j
  -- Step 3: (closedBall 0 1).matrix is compact (compact entries → compact matrices)
  have hball_compact : IsCompact (Metric.closedBall (0 : ℂ) 1) := isCompact_closedBall 0 1
  have hmatrix_compact : IsCompact ((Metric.closedBall (0 : ℂ) 1).matrix :
      Set (Matrix (Fin n) (Fin n) ℂ)) := hball_compact.matrix
  -- Step 4: closed subset of compact is compact
  have hS_compact : IsCompact S :=
    hmatrix_compact.of_isClosed_subset hS_closed hS_sub
  -- Step 5: convert IsCompact to CompactSpace on the subtype
  exact isCompact_iff_compactSpace.mp hS_compact

/-- SU(1) is the trivial group: every element equals the identity.
    For a 1×1 matrix, det(A) = A₀₀, so det(A) = 1 forces A = [[1]]. -/
private instance : Unique (SpecialUnitaryGroup 1) where
  default := ⟨1, by simp [Matrix.conjTranspose_one], by simp⟩
  uniq := fun ⟨A, _, hd⟩ => by
    apply Subtype.ext; ext ⟨i, hi⟩ ⟨j, hj⟩
    have hi0 : i = 0 := by omega
    have hj0 : j = 0 := by omega
    subst hi0; subst hj0
    have h := Matrix.det_fin_one A
    rw [h] at hd; simp [hd]

/-- The Lie algebra of SU(n): the skew-Hermitian traceless matrices
    𝔰𝔲(n) = {X ∈ Mₙ(ℂ) | X† = -X, Tr(X) = 0}

    This has real dimension n² - 1. The Lie bracket is [X, Y] = XY - YX. -/
def LieAlg (n : ℕ) : Type :=
  { X : Matrix (Fin n) (Fin n) ℂ //
    Matrix.conjTranspose X = -X ∧ X.trace = 0 }

/-- The Lie algebra 𝔰𝔲(n) has real dimension n² - 1.

    The space of n×n skew-Hermitian traceless matrices has real dimension n² - 1:
    - An n×n Hermitian matrix has n² real parameters (n real diagonal + n(n-1)/2
      complex off-diagonal = n + n(n-1) = n²)
    - Tracelessness removes 1 real parameter
    - Total: n² - 1

    We state this as the ℝ-module rank of the Lie algebra, using the natural
    real vector space structure on the skew-Hermitian traceless matrices. -/
theorem liealgebra_dim (n : ℕ) (_hn : 1 ≤ n) :
    -- 𝔰𝔲(n) as an ℝ-submodule of Mₙ(ℂ) (viewed as ℝ-module via restriction
    -- of scalars) has dimension n² - 1. We define the submodule inline.
    let suN : Submodule ℝ (Matrix (Fin n) (Fin n) ℂ) :=
      { carrier := { X | Matrix.conjTranspose X = -X ∧ X.trace = 0 }
        zero_mem' := by simp [Matrix.conjTranspose_zero, Matrix.trace_zero]
        add_mem' := by
          intro a b ha hb
          exact ⟨by rw [Matrix.conjTranspose_add, ha.1, hb.1, neg_add], by
            rw [Matrix.trace_add, ha.2, hb.2, add_zero]⟩
        smul_mem' := by
          intro r X hX
          constructor
          · simp [Matrix.conjTranspose_smul, hX.1, smul_neg]
          · rw [Matrix.trace_smul, hX.2, smul_zero] }
    Module.finrank ℝ suN = n ^ 2 - 1 := by
  intro suN
  have hsuN : ∀ X, X ∈ suN ↔ (Matrix.conjTranspose X = -X ∧ X.trace = 0) := fun X => Iff.rfl
  rw [LinearEquiv.finrank_eq (suLinearEquiv' n _hn suN hsuN), Module.finrank_pi_fintype]
  simp only [Module.finrank_self, Finset.sum_const, smul_eq_mul, mul_one, Finset.card_univ]
  exact card_suBasisIndex n _hn

/-! ### Helper lemmas for det(exp X) = 1

These lemmas prove det(exp X) = 1 for skew-Hermitian traceless matrices X,
bypassing the general identity det(exp A) = exp(trace A) (which is a known TODO
in Mathlib's MatrixExponential.lean). Instead, we use the Hermitian spectral theorem
applied to iX: since iX is Hermitian, it decomposes as U * diag(eigenvalues) * U*,
so exp(X) = U * exp(-i * diag(eigenvalues)) * U*, and the determinant reduces to
a product of complex exponentials that equals exp(-i * sum(eigenvalues)) = exp(0) = 1
because trace(iX) = i * trace(X) = 0 implies the eigenvalues sum to zero. -/

set_option backward.isDefEq.respectTransparency false in
/-- det(exp(diagonal v)) = exp(∑ v_i) for v : Fin n → ℂ. -/
private lemma det_exp_diagonal (n : ℕ) (v : Fin n → ℂ) :
    letI : IsTopologicalRing (Matrix (Fin n) (Fin n) ℂ) := Matrix.topologicalRing
    (NormedSpace.exp (Matrix.diagonal v)).det = NormedSpace.exp (∑ i, v i) := by
  letI : IsTopologicalRing (Matrix (Fin n) (Fin n) ℂ) := Matrix.topologicalRing
  rw [Matrix.exp_diagonal, Matrix.det_diagonal, Pi.exp_def]
  simp_rw [← Complex.exp_eq_exp_ℂ]
  exact (Complex.exp_sum _ _).symm

/-- det(U * A * U*) = det(A) for unitary U. -/
private lemma det_unitary_conj (n : ℕ) (U : Matrix.unitaryGroup (Fin n) ℂ)
    (A : Matrix (Fin n) (Fin n) ℂ) :
    (U.val * A * star U.val).det = A.det := by
  rw [Matrix.det_mul, Matrix.det_mul]
  have hdet : U.val.det * (star U.val).det = 1 := by
    rw [← Matrix.det_mul, U.prop.2, Matrix.det_one]
  calc U.val.det * A.det * (star U.val).det
      = A.det * (U.val.det * (star U.val).det) := by ring
    _ = A.det * 1 := by rw [hdet]
    _ = A.det := mul_one _

set_option backward.isDefEq.respectTransparency false in
/-- exp(U * A * U*) = U * exp(A) * U* for unitary U. -/
private lemma exp_unitary_conj (n : ℕ) (U : Matrix.unitaryGroup (Fin n) ℂ)
    (A : Matrix (Fin n) (Fin n) ℂ) :
    letI : IsTopologicalRing (Matrix (Fin n) (Fin n) ℂ) := Matrix.topologicalRing
    NormedSpace.exp (U.val * A * star U.val) =
    U.val * NormedSpace.exp A * star U.val := by
  letI : IsTopologicalRing (Matrix (Fin n) (Fin n) ℂ) := Matrix.topologicalRing
  let Uu := Unitary.toUnits U
  have hstar : star U.val = ↑Uu⁻¹ := by simp [Uu, Unitary.toUnits]
  rw [hstar]; rw [show U.val = ↑Uu from rfl]
  exact Matrix.exp_units_conj Uu A

set_option maxSynthPendingDepth 8 in
set_option backward.isDefEq.respectTransparency false in
/-- The exponential map exp : 𝔰𝔲(n) → SU(n) is defined by the matrix exponential.
    It maps X ↦ e^X = Σ Xᵏ/k!
    For X ∈ 𝔰𝔲(n): (e^X)† = e^{X†} = e^{-X} = (e^X)⁻¹, so e^X ∈ U(n).
    det(e^X) = e^{Tr(X)} = e^0 = 1, so e^X ∈ SU(n). -/
noncomputable def expMap (n : ℕ) (X : LieAlg n) : SpecialUnitaryGroup n :=
  open NormedSpace in
  letI : IsTopologicalRing (Matrix (Fin n) (Fin n) ℂ) := Matrix.topologicalRing
  ⟨exp X.val, by
    refine ⟨?_, ?_⟩
    · -- Unitarity: exp(X) * exp(X)† = 1
      -- Step 1: (exp X)† = exp(X†)  by Matrix.exp_conjTranspose
      -- Step 2: X† = -X (skew-Hermitian), so exp(X†) = exp(-X)
      -- Step 3: exp(X) * exp(-X) = exp(X + (-X)) = exp(0) = 1
      rw [← Matrix.exp_conjTranspose, X.prop.1]
      have hcomm : Commute X.val (-X.val) := (Commute.refl X.val).neg_right
      rw [← Matrix.exp_add_of_commute X.val (-X.val) hcomm, add_neg_cancel, exp_zero]
    · -- det(exp X) = 1 for skew-Hermitian traceless X.
      -- Strategy: apply the Hermitian spectral theorem to iX (which is Hermitian),
      -- then use the eigenvalue decomposition to compute det(exp X) directly.
      classical
      -- iX is Hermitian (since X is skew-Hermitian)
      have hiX : (Complex.I • X.val).IsHermitian := by
        rw [Matrix.IsHermitian, Matrix.conjTranspose_smul]
        simp [X.prop.1, Complex.conj_I]
      -- Spectral theorem: iX = U * diagonal(eigenvalues) * U*
      have hspec := hiX.spectral_theorem
      let U := hiX.eigenvectorUnitary
      let evals := hiX.eigenvalues
      -- Write iX in terms of the spectral decomposition
      have hIX_eq : Complex.I • X.val = U.val *
          Matrix.diagonal ((RCLike.ofReal : ℝ → ℂ) ∘ evals) * star U.val := by
        rw [hspec, Unitary.conjStarAlgAut_apply]
      -- X = U * (-i • diagonal(eigenvalues)) * U*
      have hX_eq : X.val = U.val *
          (-Complex.I • Matrix.diagonal ((RCLike.ofReal : ℝ → ℂ) ∘ evals)) *
          star U.val := by
        have h1 : X.val = -Complex.I • (Complex.I • X.val) := by
          rw [smul_smul]; simp [Complex.I_mul_I]
        rw [h1, hIX_eq]
        simp only [Algebra.mul_smul_comm, Algebra.smul_mul_assoc]
      -- det(exp X) = det(exp(-i • diagonal(eigenvalues)))
      -- because exp commutes with conjugation and det is conjugation-invariant
      suffices h : (exp (-Complex.I • Matrix.diagonal
          ((RCLike.ofReal : ℝ → ℂ) ∘ evals))).det = 1 by
        rw [hX_eq, exp_unitary_conj n U, det_unitary_conj n U]
        exact h
      -- Rewrite -i • diagonal(...) as diagonal(fun j => -i * eigenvalue_j)
      have hsmul_diag : -Complex.I • Matrix.diagonal ((RCLike.ofReal : ℝ → ℂ) ∘ evals) =
          Matrix.diagonal (fun j => -Complex.I * (↑(evals j) : ℂ)) := by
        ext i j
        simp only [Matrix.smul_apply, Matrix.diagonal_apply, Function.comp, smul_eq_mul]
        split <;> simp [neg_mul]
      rw [hsmul_diag, det_exp_diagonal n]
      -- Factor out -i and use that eigenvalues sum to 0
      rw [show (∑ i, -Complex.I * (↑(evals i) : ℂ)) =
          -Complex.I * ∑ i, (↑(evals i) : ℂ) from by rw [Finset.mul_sum]]
      -- The eigenvalues of iX sum to trace(iX) = i * trace(X) = 0
      have hevals_sum : ∑ j, (↑(evals j) : ℂ) = 0 := by
        have := hiX.trace_eq_sum_eigenvalues
        rw [Matrix.trace_smul, X.prop.2, smul_zero] at this
        exact this.symm
      rw [hevals_sum, mul_zero]
      exact NormedSpace.exp_zero
  ⟩

/-! ### Connectivity of SU(n) via the exponential map

The key idea: for any X ∈ su(n), the path t ↦ exp(tX) is a continuous path in SU(n)
from I to exp(X). Since exp : su(n) → SU(n) is surjective (every element of SU(n) is
the exponential of a skew-Hermitian traceless matrix), this shows SU(n) is path-connected.

Surjectivity of exp uses the spectral theorem for Hermitian matrices (applied to
the real and imaginary parts of the unitary matrix) to construct a logarithm. -/

/-- For any X ∈ su(n) and t : ℝ, the scalar multiple t • X is also in su(n).
    Skew-Hermitian and traceless are preserved by real scaling. -/
private lemma smul_mem_lieAlg (n : ℕ) (X : LieAlg n) (t : ℝ) :
    Matrix.conjTranspose ((t : ℂ) • X.val) = -((t : ℂ) • X.val) ∧
    ((t : ℂ) • X.val).trace = 0 := by
  constructor
  · -- (↑t • X)ᴴ = star(↑t) • Xᴴ = ↑t • (-X) = -(↑t • X)
    calc Matrix.conjTranspose ((t : ℂ) • X.val)
        = star (t : ℂ) • Matrix.conjTranspose X.val := Matrix.conjTranspose_smul _ _
      _ = (t : ℂ) • Matrix.conjTranspose X.val := by
          congr 1; exact Complex.conj_ofReal t
      _ = (t : ℂ) • (-X.val) := by rw [X.prop.1]
      _ = -((t : ℂ) • X.val) := smul_neg _ _
  · -- trace(↑t • X) = ↑t • trace(X) = ↑t • 0 = 0
    show Matrix.trace ((t : ℂ) • X.val) = 0
    rw [Matrix.trace_smul, X.prop.2, smul_zero]

/-- The exponential map sends (t : ℂ) • X to an element of SU(n) for any real t and X ∈ su(n).
    This is the key ingredient for constructing continuous paths in SU(n). -/
private noncomputable def expMapScaled (n : ℕ) (X : LieAlg n) (t : ℝ) :
    SpecialUnitaryGroup n :=
  expMap n ⟨(t : ℂ) • X.val, smul_mem_lieAlg n X t⟩

set_option maxHeartbeats 800000 in
/-- The exponential path: for X ∈ su(n), the map t ↦ exp(tX) is a continuous path
    in SU(n) from I to exp(X). -/
noncomputable def expPath (n : ℕ) (X : LieAlg n) :
    Path (1 : SpecialUnitaryGroup n) (expMap n X) := by
  open NormedSpace in
  -- Provide the normed algebra structure on Matrix (needed for exp_continuous)
  letI := Matrix.linftyOpNormedAddCommGroup (α := ℂ) (m := Fin n) (n := Fin n)
  letI := Matrix.linftyOpNormedRing (α := ℂ) (n := Fin n)
  letI := Matrix.linftyOpNormedAlgebra (α := ℂ) (n := Fin n) (R := ℂ)
  letI : NormedAlgebra ℚ (Matrix (Fin n) (Fin n) ℂ) := .restrictScalars ℚ ℂ _
  refine ⟨⟨fun t => expMapScaled n X t, ?_⟩, ?_, ?_⟩
  · -- Continuity: t ↦ ⟨exp((↑t : ℂ) • X), _⟩ : unitInterval → SU(n) is continuous
    apply Continuous.subtype_mk
    show Continuous fun t : unitInterval =>
      exp ((↑(↑t : ℝ) : ℂ) • X.val)
    exact exp_continuous.comp
      ((Complex.continuous_ofReal.comp continuous_subtype_val).smul continuous_const)
  · -- source: exp(0 • X) = exp(0) = I
    apply Subtype.ext
    show (expMapScaled n X 0).val = (1 : SpecialUnitaryGroup n).val
    simp only [expMapScaled, expMap, Complex.ofReal_zero, zero_smul, exp_zero]; rfl
  · -- target: exp(1 • X) = exp(X)
    apply Subtype.ext
    show (expMapScaled n X 1).val = (expMap n X).val
    simp only [expMapScaled, Complex.ofReal_one, one_smul]; rfl

/-- Every unitary matrix over ℂ[Fin n] is unitarily diagonalizable: there exists a
    unitary V and unit-circle values f such that U = V * diagonal(f) * V*.

    This is the **normal matrix spectral theorem** restricted to unitary matrices.
    It follows from the simultaneous diagonalization of the commuting Hermitian
    matrices (U + U*)/2 and i(U* - U)/2, which is available in Mathlib for
    linear maps (LinearMap.IsSymmetric.directSum_isInternal_of_commute) but
    requires bridging to the matrix setting.

    The eigenvalues lie on the unit circle because U is unitary:
    if Uv = λv then ‖v‖ = ‖Uv‖ = |λ| ‖v‖, so |λ| = 1.

    Decomposition: `unitary_diag` is reduced to `simultaneous_diag_commuting_hermitian`
    (the hard part) via the Hermitian decomposition U = A_re + i*A_im. -/
theorem simultaneous_diag_commuting_hermitian (n : ℕ)
    (A B : Matrix (Fin n) (Fin n) ℂ) (hA : A.IsHermitian) (hB : B.IsHermitian)
    (hcomm : A * B = B * A) :
    ∃ (V : Matrix.unitaryGroup (Fin n) ℂ) (a b : Fin n → ℝ),
      A = V.val * Matrix.diagonal (fun j => (a j : ℂ)) * star V.val ∧
      B = V.val * Matrix.diagonal (fun j => (b j : ℂ)) * star V.val := by
  classical
  -- Step 1: Convert to symmetric linear maps
  set T_A := A.toEuclideanLin with hT_A_def
  set T_B := B.toEuclideanLin with hT_B_def
  have hTA : T_A.IsSymmetric := Matrix.isSymmetric_toEuclideanLin_iff.mpr hA
  have hTB : T_B.IsSymmetric := Matrix.isSymmetric_toEuclideanLin_iff.mpr hB
  -- Step 2: Show the linear maps commute
  have hcommLin : Commute T_A T_B := by
    rw [Commute, SemiconjBy]
    ext v : 1
    simp only [T_A, T_B, Module.End.mul_apply, Matrix.toEuclideanLin, Matrix.toLpLin_apply]
    congr 1
    simp only [Matrix.mulVec_mulVec, hcomm]
  -- Step 3: Joint eigenspace decomposition
  -- The joint eigenspaces form an orthogonal family and exhaust the space.
  have horth := LinearMap.IsSymmetric.orthogonalFamily_eigenspace_inf_eigenspace hTA hTB
  -- Step 4: Restrict to non-trivial joint eigenspaces
  -- Key types: the non-trivial joint eigenspaces are indexed by a Fintype.
  let JointEig := { p : ℂ × ℂ //
    (Module.End.eigenspace T_A p.2 ⊓ Module.End.eigenspace T_B p.1) ≠ ⊥ }
  -- JointEig is Fintype: there are finitely many eigenvalue pairs
  letI : Fintype JointEig := by
    change Fintype {p : ℂ × ℂ //
      (Module.End.eigenspace T_A p.2 ⊓ Module.End.eigenspace T_B p.1) ≠ ⊥}
    apply Set.Finite.fintype (s := {p : ℂ × ℂ |
      (Module.End.eigenspace T_A p.2 ⊓ Module.End.eigenspace T_B p.1) ≠ ⊥})
    show Set.Finite {p : ℂ × ℂ |
      (Module.End.eigenspace T_A p.2 ⊓ Module.End.eigenspace T_B p.1) ≠ ⊥}
    apply Set.Finite.subset (s := Set.range (fun (p : Module.End.Eigenvalues T_A ×
        Module.End.Eigenvalues T_B) => (p.2.val, p.1.val)))
    · exact Set.finite_range _
    · intro ⟨α, β⟩ hne
      exact ⟨(⟨β, ne_bot_of_le_ne_bot hne inf_le_left⟩,
              ⟨α, ne_bot_of_le_ne_bot hne inf_le_right⟩), rfl⟩
  -- The decomposition restricted to JointEig
  have hdecomp : DirectSum.IsInternal
      (fun (i : ℂ × ℂ) => Module.End.eigenspace T_A i.2 ⊓ Module.End.eigenspace T_B i.1) :=
    LinearMap.IsSymmetric.directSum_isInternal_of_commute hTA hTB hcommLin
  have hdecomp' : DirectSum.IsInternal
      (fun (p : JointEig) =>
        Module.End.eigenspace T_A p.val.2 ⊓ Module.End.eigenspace T_B p.val.1) :=
    DirectSum.isInternal_ne_bot_iff.mpr hdecomp
  have horth' : OrthogonalFamily ℂ
      (fun (p : JointEig) =>
        (Module.End.eigenspace T_A p.val.2 ⊓ Module.End.eigenspace T_B p.val.1 :
          Submodule ℂ (EuclideanSpace ℂ (Fin n))))
      (fun p =>
        (Module.End.eigenspace T_A p.val.2 ⊓ Module.End.eigenspace T_B p.val.1).subtypeₗᵢ) :=
    horth.comp Subtype.val_injective
  -- Step 5: Extract orthonormal basis of joint eigenvectors
  have hdim : Module.finrank ℂ (EuclideanSpace ℂ (Fin n)) = n := by
    rw [finrank_euclideanSpace, Fintype.card_fin]
  let basis : OrthonormalBasis (Fin n) ℂ (EuclideanSpace ℂ (Fin n)) :=
    hdecomp'.subordinateOrthonormalBasis hdim horth'
  -- Each basis vector belongs to some joint eigenspace
  -- subordinateOrthonormalBasisIndex tells us which joint eigenvalue pair
  let idx : Fin n → JointEig :=
    fun i => hdecomp'.subordinateOrthonormalBasisIndex hdim i horth'
  have hmem : ∀ i, basis i ∈
      Module.End.eigenspace T_A (idx i).val.2 ⊓ Module.End.eigenspace T_B (idx i).val.1 :=
    fun i => hdecomp'.subordinateOrthonormalBasis_subordinate hdim i horth'
  -- Extract eigenvalue functions
  -- Each basis vector is a joint eigenvector: T_A(v_i) = α_i v_i and T_B(v_i) = β_i v_i
  -- The eigenvalues are real (since T_A, T_B are symmetric over ℂ, eigenvalues are real)
  let α : Fin n → ℂ := fun i => (idx i).val.2  -- eigenvalue of A
  let β : Fin n → ℂ := fun i => (idx i).val.1  -- eigenvalue of B
  -- Step 6: Build the unitary matrix from the basis
  let V : Matrix.unitaryGroup (Fin n) ℂ :=
    ⟨(EuclideanSpace.basisFun (Fin n) ℂ).toBasis.toMatrix basis.toBasis,
     (EuclideanSpace.basisFun (Fin n) ℂ).toMatrix_orthonormalBasis_mem_unitary basis⟩
  -- Step 7: Show eigenvalues are real
  have hα_real : ∀ i, ∃ r : ℝ, α i = (r : ℂ) := by
    intro i
    have hev := (Submodule.mem_inf.mp (hmem i)).1
    have hne : basis i ≠ 0 := basis.toBasis.ne_zero i
    exact ⟨Complex.re (α i), (RCLike.conj_eq_iff_re.mp
      (hTA.conj_eigenvalue_eq_self (Module.End.hasEigenvalue_of_hasEigenvector ⟨hev, hne⟩))).symm⟩
  have hβ_real : ∀ i, ∃ r : ℝ, β i = (r : ℂ) := by
    intro i
    have hev := (Submodule.mem_inf.mp (hmem i)).2
    have hne : basis i ≠ 0 := basis.toBasis.ne_zero i
    exact ⟨Complex.re (β i), (RCLike.conj_eq_iff_re.mp
      (hTB.conj_eigenvalue_eq_self (Module.End.hasEigenvalue_of_hasEigenvector ⟨hev, hne⟩))).symm⟩
  choose a_vals ha_vals using hα_real
  choose b_vals hb_vals using hβ_real
  -- Step 8: Prove the decomposition
  -- Helper: extract the eigenvector equation from the eigenspace membership
  -- The key fact: if v ∈ eigenspace T α, then T_A(v) = α • v, i.e., A *ᵥ v = α • v
  -- (after converting from linear map to matrix action)
  have hA_eigenvec : ∀ j, T_A (basis j) = (a_vals j : ℂ) • (basis j) := by
    intro j
    have hev := (Submodule.mem_inf.mp (hmem j)).1
    rw [Module.End.mem_eigenspace_iff] at hev
    rwa [show (idx j).val.2 = α j from rfl, ha_vals j] at hev
  have hB_eigenvec : ∀ j, T_B (basis j) = (b_vals j : ℂ) • (basis j) := by
    intro j
    have hev := (Submodule.mem_inf.mp (hmem j)).2
    rw [Module.End.mem_eigenspace_iff] at hev
    rwa [show (idx j).val.1 = β j from rfl, hb_vals j] at hev
  -- Strategy: show A = V * diag(a) * star V by proving the equivalent
  -- star V * A * V = diag(a), then conjugating back.
  -- We use the injective map to EuclideanLin to check equality.

  -- The unitary V has the property: V * e_j = basis j (column extraction)
  -- and star V * basis j = e_j (by unitarity).
  -- Then (star V * A * V) * e_j = star V * A * basis_j = star V * (a_j • basis_j)
  --   = a_j • (star V * basis_j) = a_j • e_j = diag(a) * e_j

  -- Helper to convert eigenvector eqn into matrix form
  have hdiag_helper : ∀ (M : Matrix (Fin n) (Fin n) ℂ) (T_M : EuclideanSpace ℂ (Fin n) →ₗ[ℂ]
      EuclideanSpace ℂ (Fin n)) (c : Fin n → ℝ),
      T_M = M.toEuclideanLin →
      (∀ j, T_M (basis j) = (c j : ℂ) • basis j) →
      M = V.val * Matrix.diagonal (fun j => (c j : ℂ)) * star V.val := by
    intro M T_M c hTM heigen
    -- It suffices to show star V * M * V = diagonal c
    suffices h : star V.val * M * V.val = Matrix.diagonal (fun j => (c j : ℂ)) by
      have hVV : V.val * star V.val = 1 := Unitary.coe_mul_star_self V
      calc M = 1 * M * 1 := by rw [Matrix.one_mul, Matrix.mul_one]
        _ = (V.val * star V.val) * M * (V.val * star V.val) := by
            rw [hVV]
        _ = V.val * (star V.val * M * V.val) * star V.val := by
            simp only [Matrix.mul_assoc]
        _ = V.val * Matrix.diagonal (fun j => (c j : ℂ)) * star V.val := by
            rw [h]
    -- Show star V * M * V = diagonal c
    -- We follow the pattern of conjStarAlgAut_star_eigenvectorUnitary in Mathlib.
    -- Step 1: establish key mulVec identities for our custom basis
    -- V *ᵥ single j 1 = basis j (column extraction)
    have hV_mulVec : ∀ j, Matrix.mulVec V.val (Pi.single j 1) = ⇑(basis j) := by
      intro j
      simp only [V, Matrix.mulVec_single_one]
      rfl
    -- star V * basis j = single j 1 (inverse)
    have hstarV_mulVec : ∀ j, Matrix.mulVec (star V.val) ⇑(basis j) = Pi.single j 1 := by
      intro j
      rw [← hV_mulVec j, Matrix.mulVec_mulVec, Unitary.coe_star_mul_self, Matrix.one_mulVec]
    -- M * basis j = c_j • basis j (eigenvector equation, from linear map to matrix)
    have hM_mulVec : ∀ j, Matrix.mulVec M ⇑(basis j) = (c j : ℂ) • ⇑(basis j) := by
      intro j
      -- heigen j : T_M (basis j) = (c j : ℂ) • basis j
      -- T_M = M.toEuclideanLin, so T_M v = M *ᵥ v (up to PiLp coercions)
      have h := heigen j
      rw [hTM] at h
      -- M.toEuclideanLin (basis j) = M *ᵥ (basis j)  (as PiLp elements)
      -- Extract the underlying function
      ext k
      have := congr_arg (fun (v : EuclideanSpace ℂ (Fin n)) => (v : Fin n → ℂ) k) h
      simpa [Matrix.toEuclideanLin, Matrix.toLpLin_apply, Pi.smul_apply, smul_eq_mul] using this
    -- Step 2: prove star V * M * V = diagonal c
    -- Proof by checking mulVec on standard basis: two matrices equal iff same mulVec on all vectors
    -- Prove star V * M * V = diagonal c by checking mulVec on standard basis
    have hmv : ∀ j, Matrix.mulVec (star V.val * M * V.val) (Pi.single j 1) =
        Matrix.mulVec (Matrix.diagonal (fun j => (c j : ℂ))) (Pi.single j 1) := by
      intro j
      -- Unfold using mulVec_mulVec (backwards direction)
      -- (A * B) *ᵥ v = A *ᵥ (B *ᵥ v)  [← mulVec_mulVec]
      rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec]
      rw [hV_mulVec j, hM_mulVec j, Matrix.mulVec_smul, hstarV_mulVec j]
      -- RHS: diagonal(c) *ᵥ e_j = c_j • e_j
      rw [Matrix.diagonal_mulVec_single]
      ext k
      simp [Pi.single_apply, Pi.smul_apply, smul_eq_mul, mul_one, mul_comm]
    -- Now extract matrix entries from mulVec
    ext i j
    have hj := congr_fun (hmv j) i
    simp only [Matrix.mulVec_single_one] at hj
    exact hj
  refine ⟨V, a_vals, b_vals, ?_, ?_⟩
  · exact hdiag_helper A T_A a_vals hT_A_def hA_eigenvec
  · exact hdiag_helper B T_B b_vals hT_B_def hB_eigenvec

theorem unitary_diag (n : ℕ) (U : Matrix.unitaryGroup (Fin n) ℂ) :
    ∃ (V : Matrix.unitaryGroup (Fin n) ℂ) (f : Fin n → ℂ),
      (∀ j, ‖f j‖ = 1) ∧
      U.val = V.val * Matrix.diagonal f * star V.val := by
  open Matrix Complex in
  -- Hermitian decomposition: U = A_re + I • A_im where both are Hermitian and commute.
  -- Then apply simultaneous_diag_commuting_hermitian and recover eigenvalues on unit circle.
  set M : Matrix (Fin n) (Fin n) ℂ := U.val with hM_def
  have hUU : star M * M = 1 := Unitary.coe_star_mul_self U
  have hMU : M * star M = 1 := Unitary.coe_mul_star_self U
  -- Step 1: Define Hermitian decomposition
  set A_re := (2 : ℂ)⁻¹ • (M + star M) with hA_re_def
  set A_im := (2 : ℂ)⁻¹ • (Complex.I • (star M - M)) with hA_im_def
  -- Step 2: A_re is Hermitian
  have hA_re_herm : A_re.IsHermitian := by
    rw [IsHermitian, hA_re_def, conjTranspose_smul, conjTranspose_add]
    -- Need: star 2⁻¹ • (Mᴴ + (star M)ᴴ) = 2⁻¹ • (M + star M)
    -- star 2⁻¹ = 2⁻¹ (since 2 is real), Mᴴ = star M, (star M)ᴴ = M
    rw [show (star (2 : ℂ)⁻¹) = (2 : ℂ)⁻¹ from by
      simp [Complex.conj_ofNat]]
    congr 1
    rw [show Mᴴ = star M from (star_eq_conjTranspose M).symm]
    rw [show (star M)ᴴ = M from by
      rw [← star_eq_conjTranspose]; exact star_star M]
    exact add_comm (star M) M
  -- Step 3: A_im is Hermitian
  have hA_im_herm : A_im.IsHermitian := by
    rw [IsHermitian, hA_im_def, conjTranspose_smul, conjTranspose_smul, conjTranspose_sub]
    rw [show (star (2 : ℂ)⁻¹) = (2 : ℂ)⁻¹ from by
      simp [starRingEnd_apply, Complex.conj_ofNat]]
    rw [show star Complex.I = -Complex.I from conj_I]
    rw [show Mᴴ = star M from star_eq_conjTranspose M |>.symm]
    rw [show (star M)ᴴ = M from by
      rw [← star_eq_conjTranspose]; exact star_star M]
    rw [neg_smul, smul_sub, neg_sub]
    -- Goal: 2⁻¹ • I • star M - 2⁻¹ • I • M = 2⁻¹ • I • (star M - M)
    ext i j
    simp only [Matrix.smul_apply, Matrix.sub_apply, Pi.smul_apply, smul_eq_mul]
    ring
  -- Step 4: A_re and A_im commute
  have hcomm : A_re * A_im = A_im * A_re := by
    -- Key: from M * star M = star M * M (= 1), both A_re * A_im and A_im * A_re
    -- reduce to the same scalar multiple of (M + star M) * (star M - M)
    -- Use Algebra.smul_mul_assoc and smul_comm to factor out scalars
    simp only [hA_re_def, hA_im_def]
    -- (c • P) * (d • Q) = c • d • (P * Q) for scalar c, d over ℂ
    -- Both sides become (2⁻¹)² • I • (M + star M) * (star M - M)
    -- Need: (M + star M) * (star M - M) = (star M - M) * (M + star M)
    -- which follows from hMU and hUU
    -- Prove via: both expand to star M * star M - M * M + (1 - 1)
    have hN : M * star M - star M * M = 0 := by
      rw [hMU, hUU, sub_self]
    -- (M + star M)(star M - M) = M*star M - M² + star M*star M - (star M)*M
    -- = (M*star M - star M*M) + star M*star M - M²
    -- = 0 + star M*star M - M² (by hN)
    -- (star M - M)(M + star M) = star M*M - M² + star M*star M - M*star M
    -- = -(M*star M - star M*M) + star M*star M - M²
    -- = 0 + star M*star M - M² (by hN)
    have hprod_comm : (M + star M) * (star M - M) = (star M - M) * (M + star M) := by
      have hcomm_M : M * star M = star M * M := by rw [hMU, hUU]
      -- Both sides expand to star M * star M - M * M + (M*star M - star M*M)
      -- = star M * star M - M * M + 0  (by hcomm_M)
      have lhs : (M + star M) * (star M - M) =
          M * star M - M * M + (star M * star M - star M * M) := by noncomm_ring
      have rhs : (star M - M) * (M + star M) =
          star M * M - M * M + (star M * star M - M * star M) := by noncomm_ring
      rw [lhs, rhs, hcomm_M]
    -- Now the scalar manipulation: pull scalars through matrix multiplication
    simp only [Algebra.smul_mul_assoc, Algebra.mul_smul_comm]
    -- Goal should be about I • 2⁻¹ • LHS = 2⁻¹ • I • RHS
    -- Need smul_comm to swap scalar order, then congr
    rw [show Complex.I • (2 : ℂ)⁻¹ • ((M + star M) * (star M - M)) =
        (2 : ℂ)⁻¹ • Complex.I • ((M + star M) * (star M - M)) from by
      rw [smul_comm]]
    rw [hprod_comm]
  -- Step 5: Apply simultaneous diagonalization
  obtain ⟨V, a, b, hA_re_diag, hA_im_diag⟩ :=
    simultaneous_diag_commuting_hermitian n A_re A_im hA_re_herm hA_im_herm hcomm
  -- Step 6: U = A_re + I • A_im (reconstruction)
  have hU_reconstr : M = A_re + Complex.I • A_im := by
    simp only [hA_re_def, hA_im_def]
    ext i j
    simp only [Matrix.add_apply, Matrix.smul_apply, Pi.smul_apply, smul_eq_mul,
      star_apply, Matrix.sub_apply, starRingEnd_apply]
    -- Goal: M i j = 2⁻¹ * (M i j + star(M j i)) + I * (2⁻¹ * (I * (star(M j i) - M i j)))
    -- The key is I*I = -1. Rearrange to use it.
    have hI2 : Complex.I * Complex.I = -1 := I_mul_I
    -- Manually simplify: I * (c * (I * x)) = c * (I * I) * x = c * (-1) * x = -c * x
    rw [show Complex.I * (2⁻¹ * (Complex.I * (star (M j i) - M i j))) =
      2⁻¹ * (Complex.I * Complex.I * (star (M j i) - M i j)) from by ring]
    rw [hI2]
    ring
  -- Step 7: Define eigenvalue function f
  set f : Fin n → ℂ := fun j => (a j : ℂ) + Complex.I * (b j : ℂ) with hf_def
  -- Step 8: U = V * diagonal(f) * star V
  have hU_diag : M = V.val * diagonal f * star V.val := by
    rw [hU_reconstr, hA_re_diag, hA_im_diag]
    -- Both sides are V * (some diagonal) * V*. Work entirely entry-level.
    ext i j
    simp only [Matrix.mul_apply, Matrix.add_apply, Matrix.smul_apply, diagonal_apply,
      Pi.smul_apply, smul_eq_mul, hf_def, star_apply]
    -- Reduce: combine the two sums via distributivity
    -- LHS: ∑_k (∑_l V_il * δ_lk * a_l) * V*_kj + I * ∑_k (∑_l V_il * δ_lk * b_l) * V*_kj
    -- RHS: ∑_k (∑_l V_il * δ_lk * (a_l + I*b_l)) * V*_kj
    -- Factor: A*c + I*(B*c) = (A + I*B)*c, then sum over inner ite
    simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl; intro k _
    -- Goal: (∑ V*δ*a)*V* + I*((∑ V*δ*b)*V*) = (∑ V*δ*(a+Ib))*V*
    -- Factor out *V* on both sides
    rw [show (∑ x, V.val i x * if x = k then ↑(a x) else 0) * star (V.val j k) +
        Complex.I * ((∑ x, V.val i x * if x = k then ↑(b x) else 0) * star (V.val j k)) =
        ((∑ x, V.val i x * if x = k then ↑(a x) else 0) +
         Complex.I * (∑ x, V.val i x * if x = k then ↑(b x) else 0)) * star (V.val j k) from
        by ring]
    congr 1
    rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl; intro l _
    by_cases hl : l = k <;> simp [hl] <;> ring
  -- Step 9: Show ‖f j‖ = 1 from unitarity
  have hf_norm : ∀ j, ‖f j‖ = 1 := by
    intro j
    -- From star M * M = 1, conjugate both sides by V to get
    -- diag(star f) * diag(f) = 1, so star(f j) * f j = 1
    have hVstarV : star V.val * V.val = 1 := Unitary.coe_star_mul_self V
    have hVVstar : V.val * star V.val = 1 := Unitary.coe_mul_star_self V
    -- star of diagonal form
    have hstarDiag : star (V.val * diagonal f * star V.val) =
        V.val * diagonal (star f) * star V.val := by
      simp only [StarMul.star_mul, star_star, star_eq_conjTranspose,
        conjTranspose_mul, conjTranspose_conjTranspose,
        diagonal_conjTranspose, mul_assoc]
    -- From unitarity: star M * M = 1
    have h1 : V.val * diagonal (star f) * star V.val *
        (V.val * diagonal f * star V.val) = 1 := by
      rw [← hstarDiag, ← hU_diag]; exact hUU
    -- Simplify: V * diag(star f) * (V* V) * diag(f) * V* = V * diag(star f * f) * V*
    have h2 : V.val * (diagonal (star f) * diagonal f) * star V.val = 1 := by
      have : V.val * diagonal (star f) * star V.val *
          (V.val * diagonal f * star V.val) =
          V.val * (diagonal (star f) * (star V.val * V.val) * diagonal f) *
          star V.val := by simp only [mul_assoc]
      rw [this, hVstarV, mul_one] at h1; exact h1
    -- Extract diagonal identity
    have h3 : diagonal (star f) * diagonal f = 1 := by
      calc diagonal (star f) * diagonal f
          = 1 * (diagonal (star f) * diagonal f) * 1 := by
            rw [one_mul, mul_one]
        _ = (star V.val * V.val) * (diagonal (star f) * diagonal f) *
            (star V.val * V.val) := by rw [hVstarV]
        _ = star V.val * (V.val * (diagonal (star f) * diagonal f) *
            star V.val) * V.val := by simp only [mul_assoc]
        _ = star V.val * 1 * V.val := by rw [h2]
        _ = 1 := by rw [mul_one, hVstarV]
    -- Extract pointwise: star(f j) * f j = 1
    have h4 : starRingEnd ℂ (f j) * f j = 1 := by
      have := congr_fun (congr_fun h3 j) j
      simp only [diagonal_mul_diagonal, Pi.mul_apply, diagonal_apply,
        eq_self_iff_true, if_true, Matrix.one_apply] at this
      exact this
    -- ‖f j‖ = 1 from conj(f j) * f j = 1
    -- ‖f j‖² = normSq(f j), and normSq(f j) = (conj(f j) * f j).re = 1
    have h5 : Complex.normSq (f j) = 1 := by
      have : (Complex.normSq (f j) : ℂ) = (1 : ℂ) := by
        rw [Complex.normSq_eq_conj_mul_self, h4]
      exact_mod_cast this
    have h6 : ‖f j‖ ^ 2 = 1 := by
      rw [Complex.normSq_eq_norm_sq] at h5; exact h5
    have hnn : (0 : ℝ) ≤ ‖f j‖ := norm_nonneg _
    nlinarith [sq_nonneg (‖f j‖ - 1)]
  exact ⟨V, f, hf_norm, hU_diag⟩

/-- For complex numbers on the unit circle, the complex logarithm gives a
    purely imaginary number iθ with θ ∈ (-π, π]. -/
private lemma log_unit_circle (z : ℂ) (hz : ‖z‖ = 1) :
    Complex.exp (Complex.log z) = z ∧ (Complex.log z).re = 0 := by
  constructor
  · exact Complex.exp_log (by rw [ne_eq, ← norm_eq_zero]; linarith)
  · simp [Complex.log_re, hz, Real.log_one]

/-- Given unit-circle eigenvalues with product 1, we can adjust their logs so the
    imaginary parts sum to 0 (tracelessness condition).

    If det U = ∏ λ_j = 1, then ∑ arg(λ_j) ∈ 2πℤ, so subtracting 2π·k/n from
    one angle makes the total sum 0 while preserving exp(iθ_j) = λ_j. -/
theorem adjust_angles (n : ℕ) (f : Fin n → ℂ)
    (habs : ∀ j, ‖f j‖ = 1) (hprod : ∏ j, f j = 1) :
    ∃ θ : Fin n → ℝ,
      (∀ j, Complex.exp (↑(θ j) * Complex.I) = f j) ∧
      ∑ j, θ j = 0 := by
  -- Step 1: Extract angles from unit-circle elements via norm_eq_one_iff
  have hexist : ∀ j, ∃ θ : ℝ, Complex.exp (↑θ * Complex.I) = f j :=
    fun j => (Complex.norm_eq_one_iff (f j)).mp (habs j)
  choose θ₀ hθ₀ using hexist
  -- Step 2: The product condition gives exp(i · ∑ θ₀) = 1
  have hprod_exp : Complex.exp (↑(∑ j, θ₀ j) * Complex.I) = 1 := by
    rw [Complex.ofReal_sum, Finset.sum_mul]
    rw [Complex.exp_sum]
    simp_rw [hθ₀]
    exact hprod
  -- Step 3: exp(i·S) = 1 implies S = 2πk for some integer k
  have hsum_eq : ∃ k : ℤ, ↑(∑ j, θ₀ j) * Complex.I = ↑k * (2 * ↑Real.pi * Complex.I) := by
    rwa [Complex.exp_eq_one_iff] at hprod_exp
  obtain ⟨k, hk⟩ := hsum_eq
  -- Extract: ∑ θ₀ j = 2πk
  have hsum_real : ∑ j, θ₀ j = 2 * Real.pi * ↑k := by
    have hI_ne : Complex.I ≠ 0 := Complex.I_ne_zero
    -- From hk: (∑ θ₀ j : ℂ) * I = (k : ℂ) * (2 * π * I)
    -- Rewrite RHS to put I on the right
    have hk' : ↑(∑ j, θ₀ j) * Complex.I = ↑k * (2 * ↑Real.pi) * Complex.I := by
      rw [hk]; ring
    have h : (↑(∑ j, θ₀ j) : ℂ) = ↑k * (2 * ↑Real.pi) :=
      mul_right_cancel₀ hI_ne hk'
    have h2 : (↑(∑ j, θ₀ j) : ℂ) = ↑(2 * Real.pi * ↑k) := by
      rw [h]; push_cast; ring
    exact_mod_cast h2
  -- Step 4: Define adjusted angles: subtract 2πk from θ₀(0) to make sum = 0
  -- For n = 0: vacuously true
  by_cases hn : n = 0
  · subst hn; exact ⟨Fin.elim0, fun j => j.elim0, by simp⟩
  -- For n > 0: adjust the first angle
  · have hn' : 0 < n := Nat.pos_of_ne_zero hn
    refine ⟨fun j => if j = ⟨0, hn'⟩ then θ₀ j - 2 * Real.pi * ↑k else θ₀ j, ?_, ?_⟩
    · -- exp(i·θ_adjusted_j) = f j for all j
      intro j
      by_cases hj : j = ⟨0, hn'⟩
      · -- j = 0: exp(i(θ₀(0) - 2πk)) = exp(iθ₀(0)) · exp(-2πki) = f(0) · 1
        simp only [hj, ↓reduceIte]
        rw [Complex.ofReal_sub, sub_mul, Complex.exp_sub, hθ₀]
        suffices h : Complex.exp (↑(2 * Real.pi * ↑k) * Complex.I) = 1 by
          rw [h, div_one]
        have : ↑(2 * Real.pi * (k : ℝ)) * Complex.I =
               ↑k * (2 * ↑Real.pi * Complex.I) := by push_cast; ring
        rw [this]
        exact Complex.exp_int_mul_two_pi_mul_I k
      · -- j ≠ 0: no change
        simp only [hj, ↓reduceIte]
        exact hθ₀ j
    · -- ∑ adjusted θ = 0
      -- The adjusted sum differs from the original by -2πk at index 0
      have hsplit : ∑ j : Fin n, (if j = ⟨0, hn'⟩ then θ₀ j - 2 * Real.pi * ↑k else θ₀ j) =
             ∑ j, θ₀ j - 2 * Real.pi * ↑k := by
        -- Each adjusted term = original term - (2πk if j=0, else 0)
        have : ∀ j : Fin n, (if j = ⟨0, hn'⟩ then θ₀ j - 2 * Real.pi * ↑k else θ₀ j) =
               θ₀ j - (if j = ⟨0, hn'⟩ then 2 * Real.pi * ↑k else 0) := by
          intro j; split <;> simp [*]
        simp_rw [this, Finset.sum_sub_distrib]
        congr 1
        rw [Finset.sum_ite_eq' Finset.univ, if_pos (Finset.mem_univ _)]
      rw [hsplit, hsum_real, sub_self]

set_option backward.isDefEq.respectTransparency false in
/-- The exponential map exp : su(n) → SU(n) is surjective.

    For every U ∈ SU(n), there exists X ∈ su(n) with exp(X) = U.

    **Proof structure:**
    1. Diagonalize U = V diag(λ_j) V* where |λ_j| = 1 (unitary_diag).
    2. Find angles θ_j with exp(iθ_j) = λ_j and ∑θ_j = 0 (adjust_angles).
    3. Construct X = V · diag(iθ₁,...,iθₙ) · V* ∈ su(n).
       Note: diag(iθ_j) is skew-Hermitian since conj(iθ) = -iθ for real θ.
    4. Verify exp(X) = U using exp_unitary_conj and exp_diagonal. -/
theorem expMap_surjective (n : ℕ) :
    Function.Surjective (expMap n) := by
  open NormedSpace in
  letI : IsTopologicalRing (Matrix (Fin n) (Fin n) ℂ) := Matrix.topologicalRing
  intro ⟨U, hU_unitary, hU_det⟩
  -- Step 1: Diagonalize U = V diag(f) V*
  have hU_mem : U ∈ Matrix.unitaryGroup (Fin n) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff]
    rwa [Matrix.star_eq_conjTranspose]
  obtain ⟨V, f, habs, hU_eq⟩ := unitary_diag n ⟨U, hU_mem⟩
  -- Step 2: det(U) = 1 implies ∏ f j = 1
  have hprod : ∏ j, f j = 1 := by
    have h1 : U.det = (V.val * Matrix.diagonal f * star V.val).det := by rw [← hU_eq]
    rw [hU_det] at h1
    rw [det_unitary_conj n V (Matrix.diagonal f)] at h1
    rw [Matrix.det_diagonal] at h1
    exact h1.symm
  -- Step 3: Find angles θ_j with exp(iθ_j) = f j and ∑θ_j = 0
  obtain ⟨θ, hθ_exp, hθ_sum⟩ := adjust_angles n f habs hprod
  -- Step 4: Construct X ∈ su(n)
  -- X = V * diagonal(fun j => I * θ_j) * V* is skew-Hermitian and traceless
  -- Note: iθ for real θ is skew-Hermitian scalar: conj(iθ) = -iθ
  set Xdiag : Matrix (Fin n) (Fin n) ℂ :=
    Matrix.diagonal (fun j => Complex.I * ↑(θ j)) with hXdiag_def
  set X : Matrix (Fin n) (Fin n) ℂ := V.val * Xdiag * star V.val with hX_def
  -- Step 4a: X is skew-Hermitian
  have hX_skew : Matrix.conjTranspose X = -X := by
    -- conjTranspose of diagonal(i * θ_j) = diagonal(-i * θ_j) = -diagonal(i * θ_j)
    have hXdiag_conj : Matrix.conjTranspose Xdiag = -Xdiag := by
      rw [hXdiag_def]
      ext i j
      simp only [Matrix.conjTranspose_apply, Matrix.diagonal_apply, Matrix.neg_apply]
      -- Split on whether j = i (this is what conjTranspose looks at: M†_{ij} = conj(M_{ji}))
      by_cases hij : i = j
      · -- Diagonal case: star(I * θ_i) = -(I * θ_i)
        subst hij
        simp only [↓reduceIte]
        -- star on ℂ is the same as starRingEnd ℂ = Complex.conj
        change starRingEnd ℂ (Complex.I * ↑(θ i)) = -(Complex.I * ↑(θ i))
        simp only [map_mul, Complex.conj_I, Complex.conj_ofReal]
        ring
      · -- Off-diagonal: both sides are 0
        have hji : j ≠ i := fun h => hij h.symm
        simp [hij, hji]
    -- X = V * Xdiag * V†, so X† = V†† * Xdiag† * V† = V * (-Xdiag) * V† = -X
    rw [hX_def]
    -- Rewrite star V as conjTranspose V
    have hstar_eq : star V.val = Matrix.conjTranspose V.val := (Matrix.star_eq_conjTranspose _).symm
    rw [hstar_eq]
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul,
        Matrix.conjTranspose_conjTranspose, hXdiag_conj]
    simp [Matrix.neg_mul, Matrix.mul_neg, mul_assoc]
  -- Step 4b: X is traceless
  have hX_trace : X.trace = 0 := by
    -- trace(V * Xdiag * V*) = trace(Xdiag) via: trace is invariant under unitary conjugation
    -- We use det_unitary_conj as inspiration, but for trace we use trace_mul_cycle
    -- trace(A * B * C) = trace(C * A * B)
    -- Strategy: show trace(X) = trace(Xdiag) using similarity invariance
    have hVinv : star V.val * V.val = 1 := by
      have := V.prop; rw [Matrix.mem_unitaryGroup_iff'] at this; exact this
    -- trace(V * Xdiag * star V) = trace(Xdiag)
    have htrace_eq : X.trace = Xdiag.trace := by
      rw [hX_def]
      -- trace(V * Xdiag * star V) = trace(star V * V * Xdiag) by cyclic permutation
      -- First, V * Xdiag * star V is already (V * Xdiag) * star V by left-association
      rw [Matrix.trace_mul_comm (V.val * Xdiag) (star V.val)]
      -- Now: trace(star V * (V * Xdiag)) = trace(Xdiag)
      rw [← Matrix.mul_assoc, hVinv, Matrix.one_mul]
    rw [htrace_eq]
    -- trace(Xdiag) = ∑ (i * θ_j) = i * ∑ θ_j = i * 0 = 0
    simp only [hXdiag_def, Matrix.trace_diagonal]
    rw [show ∑ j, Complex.I * ↑(θ j) = Complex.I * ∑ j, ↑(θ j) from by rw [Finset.mul_sum]]
    rw [show (∑ j : Fin n, (↑(θ j) : ℂ)) = ↑(∑ j : Fin n, θ j) from by push_cast; rfl]
    rw [hθ_sum]; simp
  -- Step 4c: Form the LieAlg element
  have hX_mem : Matrix.conjTranspose X = -X ∧ X.trace = 0 := ⟨hX_skew, hX_trace⟩
  refine ⟨⟨X, hX_mem⟩, ?_⟩
  -- Step 5: Show expMap n ⟨X, hX_mem⟩ = U
  apply Subtype.ext
  show (exp X : Matrix (Fin n) (Fin n) ℂ) = U
  -- exp(V * Xdiag * V*) = V * exp(Xdiag) * V*
  rw [hX_def, exp_unitary_conj n V Xdiag]
  -- exp(diagonal(i * θ_j)) = diagonal(exp(i * θ_j)) = diagonal(f)
  suffices h : exp Xdiag = Matrix.diagonal f by
    rw [h, ← hU_eq]
  rw [hXdiag_def, Matrix.exp_diagonal]
  congr 1
  ext j
  simp only [Pi.exp_def, Function.comp]
  -- NormedSpace.exp (I * ↑(θ j)) = Complex.exp (↑(θ j) * I) = f j
  rw [← Complex.exp_eq_exp_ℂ]
  rw [show Complex.I * ↑(θ j) = ↑(θ j) * Complex.I from mul_comm _ _]
  exact hθ_exp j

/-- SU(n) is connected for n ≥ 1.

    The proof uses the exponential map exp : su(n) → SU(n), which is surjective.
    For any X ∈ su(n), the path t ↦ exp(tX) is a continuous path from I to exp(X).
    Since exp is surjective, every element of SU(n) is joined to I by a path.

    This proof is sorry-free: `expMap_surjective`, `expPath`, and the conclusion
    (PathConnectedSpace → ConnectedSpace) are all fully proved. -/
theorem connected (n : ℕ) (_hn : 1 ≤ n) : ConnectedSpace (SpecialUnitaryGroup n) := by
  -- Show path-connected, which implies connected
  haveI : PathConnectedSpace (SpecialUnitaryGroup n) :=
  { nonempty := ⟨1⟩
    joined := fun U V => by
      obtain ⟨X, hX⟩ := expMap_surjective n U
      obtain ⟨Y, hY⟩ := expMap_surjective n V
      have h1 : Joined (1 : SpecialUnitaryGroup n) U := ⟨hX ▸ expPath n X⟩
      have h2 : Joined (1 : SpecialUnitaryGroup n) V := ⟨hY ▸ expPath n Y⟩
      exact h1.symm.trans h2 }
  exact PathConnectedSpace.connectedSpace

-- The session-236 simple-connectivity admission is now discharged by the
-- explicit first-column product charts and two-open-cover induction.

/-- π₁(SU(n)) = 0 for n ≥ 2, with the original declaration type preserved.

The construction starts from the singleton SU(1). The first-column map has
explicit special-unitary sections over the two opposite punctured spheres;
its fiber is the smaller special unitary group by the block equivalence.
Contractibility of the caps and path connectivity of their overlap discharge
the van Kampen induction in `SpecialUnitarySimplyConnected`. -/
private theorem su_n_simply_connected_axiom (n : ℕ) (_hn : 2 ≤ n) :
    SimplyConnectedSpace (SpecialUnitaryGroup n) := by
  letI : SimplyConnectedSpace (Matrix.specialUnitaryGroup (Fin n) ℂ) :=
    SpecialUnitarySimplyConnected.simplyConnected n (by omega)
  exact (nativeHomeomorph n).toHomotopyEquiv.simplyConnectedSpace

/-- SU(n) is simply connected, proved by the explicit sphere-chart induction. -/
theorem simply_connected (n : ℕ) (_hn : 2 ≤ n) :
    SimplyConnectedSpace (SpecialUnitaryGroup n) :=
  su_n_simply_connected_axiom n _hn

example : SimplyConnectedSpace (SpecialUnitaryGroup 2) := simply_connected 2 (by omega)
example : SimplyConnectedSpace (SpecialUnitaryGroup 3) := simply_connected 3 (by omega)

assert_pure_kernel nativeHomeomorph
assert_pure_kernel su_n_simply_connected_axiom
assert_pure_kernel simply_connected
#print axioms simply_connected

-- Standard basis of 𝔰𝔲(2): Pauli matrices divided by i.
-- The Pauli matrices σ₁, σ₂, σ₃ are Hermitian and traceless.
-- The generators of SU(2) are T_a = σ_a / 2 ∈ 𝔰𝔲(2).
namespace SU2

/-- T₁ = σ₁/(2i) = -iσ₁/2 = [[0, -i/2], [-i/2, 0]] (skew-Hermitian, traceless) -/
def T₁ : LieAlg 2 :=
  ⟨!![0, -(Complex.I/2); -(Complex.I/2), 0], by
    constructor
    · -- skew-Hermitian: conjTranspose = -matrix
      ext i j; fin_cases i <;> fin_cases j <;>
        simp [Matrix.conjTranspose_apply, Complex.conj_I] <;> ring
    · -- traceless
      show !![0, -(Complex.I/2); -(Complex.I/2), 0].trace = 0
      simp [Matrix.trace, Matrix.diag, Fin.sum_univ_two, Matrix.of_apply,
            Matrix.cons_val_zero, Matrix.cons_val_one]⟩

/-- T₂ = σ₂/(2i) = -iσ₂/2 = [[0, -1/2], [1/2, 0]] (skew-Hermitian, traceless)
    where σ₂ = [[0, -i], [i, 0]], so σ₂/(2i) = [[0, -1/2], [1/2, 0]]. -/
def T₂ : LieAlg 2 :=
  ⟨!![(0 : ℂ), -1/2; 1/2, 0], by
    constructor
    · -- skew-Hermitian: conjTranspose = -matrix
      ext i j; fin_cases i <;> fin_cases j <;>
        simp [Matrix.conjTranspose_apply] <;> norm_num
    · -- traceless
      show !![(0 : ℂ), -1/2; 1/2, 0].trace = 0
      simp [Matrix.trace, Matrix.diag, Fin.sum_univ_two, Matrix.of_apply,
            Matrix.cons_val_zero, Matrix.cons_val_one]⟩

/-- T₃ = σ₃/(2i) = -iσ₃/2 = [[-i/2, 0], [0, i/2]] (skew-Hermitian, traceless) -/
def T₃ : LieAlg 2 :=
  ⟨!![-(Complex.I/2 : ℂ), 0; 0, (Complex.I/2)], by
    constructor
    · -- skew-Hermitian: conjTranspose = -matrix
      ext i j; fin_cases i <;> fin_cases j <;>
        simp [Matrix.conjTranspose_apply, Complex.conj_I] <;> ring
    · -- traceless
      show !![-(Complex.I/2 : ℂ), 0; 0, (Complex.I/2)].trace = 0
      simp [Matrix.trace, Matrix.diag, Fin.sum_univ_two, Matrix.of_apply,
            Matrix.cons_val_zero, Matrix.cons_val_one]⟩

/-- The SU(2) generators satisfy [T₁, T₂] = T₃ in the Lie bracket on 𝔰𝔲(2).

    The Lie bracket of matrices is [X, Y] = XY - YX. Since we use the
    skew-Hermitian convention (generators are iσ/2, not σ/2), the
    commutation relations are [T_a, T_b] = ε_{abc} T_c (no extra factor of i).

    This is the structure equation of the Lie algebra 𝔰𝔲(2) ≅ 𝔰𝔬(3). -/
theorem pauli_comm_T1_T2 :
    (T₁.val * T₂.val - T₂.val * T₁.val : Matrix (Fin 2) (Fin 2) ℂ) = T₃.val := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [T₁, T₂, T₃] <;> ring

/-- [T₂, T₃] = T₁ — cyclic permutation of the 𝔰𝔲(2) structure constants. -/
theorem pauli_comm_T2_T3 :
    (T₂.val * T₃.val - T₃.val * T₂.val : Matrix (Fin 2) (Fin 2) ℂ) = T₁.val := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [T₁, T₂, T₃] <;> ring

/-- [T₃, T₁] = T₂ — cyclic permutation of the 𝔰𝔲(2) structure constants. -/
theorem pauli_comm_T3_T1 :
    (T₃.val * T₁.val - T₁.val * T₃.val : Matrix (Fin 2) (Fin 2) ℂ) = T₂.val := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [T₁, T₂, T₃] <;> ring_nf <;> simp <;> ring

end SU2

/-- The Killing form on 𝔰𝔲(n): κ(X, Y) = Tr(ad_X ∘ ad_Y) = 2n Tr(XY).
    This is negative definite (as expected for a compact simple Lie algebra),
    so 𝔰𝔲(n) is the Lie algebra of a compact simple Lie group.
    Note: For X ∈ 𝔰𝔲(n), Tr(X²) = -Σ|Xᵢⱼ|² ≤ 0, so κ(X,X) = 2n·Tr(X²) ≤ 0. -/
noncomputable def killingForm (n : ℕ) (X Y : LieAlg n) : ℝ :=
  2 * (n : ℝ) * (Matrix.trace (X.val * Y.val)).re

/-- The Killing form is negative definite on 𝔰𝔲(n) -/
theorem killingForm_negative_definite (n : ℕ) (hn : 2 ≤ n) :
    ∀ X : LieAlg n, X.val ≠ 0 → killingForm n X X < 0 := by
  intro X hX
  unfold killingForm
  -- We need: 2 * n * Re(Tr(X²)) < 0
  -- Key: X† = -X (skew-Hermitian), so X * X = -(X * X†)
  -- and Tr(X * X†) > 0 when X ≠ 0
  have hskew : X.val.conjTranspose = -X.val := X.prop.1
  -- Step 1: Rewrite X * X using skew-Hermitian property
  -- The second factor X = -X† (from X† = -X, so X = -(-X) = X, but -X† = -(-X) = X)
  -- Actually: X† = -X implies X = -(X†) by neg_eq_iff_eq_neg
  have hX_eq : X.val = -X.val.conjTranspose := by rw [hskew]; exact (neg_neg X.val).symm
  have hXX_eq : X.val * X.val = -(X.val * X.val.conjTranspose) := by
    conv_lhs => rw [show (X.val * X.val : Matrix _ _ ℂ) =
      X.val * (-X.val.conjTranspose) from by rw [← hX_eq]]
    rw [mul_neg]
  -- Step 2: Tr(X²) = -Tr(X * X†)
  have htrace_eq : Matrix.trace (X.val * X.val) = -Matrix.trace (X.val * X.val.conjTranspose) := by
    rw [hXX_eq, Matrix.trace_neg]
  -- Step 3: Show Tr(X * X†) ≠ 0 (since X ≠ 0)
  have htrace_ne : (X.val * X.val.conjTranspose).trace ≠ 0 := by
    intro heq
    apply hX
    open scoped ComplexOrder in
    exact (Matrix.trace_mul_conjTranspose_self_eq_zero_iff).mp heq
  -- Step 4: The final inequality
  rw [htrace_eq, Complex.neg_re]
  -- Goal: 2 * ↑n * (-(X.val * X.val†).trace.re) < 0
  have hn_pos : (0 : ℝ) < 2 * (n : ℝ) := by positivity
  -- Suffices: (X.val * X.val†).trace.re > 0
  suffices h : 0 < (X.val * X.val.conjTranspose).trace.re by nlinarith
  -- Tr(X * X†) is nonneg (X·X† is positive semidefinite) and nonzero, hence positive
  open scoped ComplexOrder in
  have hpsd : (X.val * X.val.conjTranspose).PosSemidef :=
    Matrix.posSemidef_self_mul_conjTranspose X.val
  open scoped ComplexOrder in
  have htrace_nonneg : 0 ≤ (X.val * X.val.conjTranspose).trace := hpsd.trace_nonneg
  -- Extract: Re(trace) ≥ 0 and Im(trace) = 0
  open scoped ComplexOrder in
  have hre_nonneg : 0 ≤ (X.val * X.val.conjTranspose).trace.re :=
    (RCLike.nonneg_iff.mp htrace_nonneg).1
  -- Since Im = 0 and trace ≠ 0, we have Re ≠ 0
  open scoped ComplexOrder in
  have him_zero : (X.val * X.val.conjTranspose).trace.im = 0 :=
    (RCLike.nonneg_iff.mp htrace_nonneg).2
  have hre_ne : (X.val * X.val.conjTranspose).trace.re ≠ 0 := by
    intro hre_eq
    apply htrace_ne
    exact Complex.ext hre_eq him_zero
  exact lt_of_le_of_ne hre_nonneg (Ne.symm hre_ne)

end SpecialUnitaryGroup
/-!
### The unitary group U(n)
-/

/-- U(n) = {A ∈ Mₙ(ℂ) | A†A = 1}.
    In gauge theory: U(1) is electromagnetism, U(n) for n > 1 gives U(1) × SU(n)/ℤₙ.
    Note: Mathlib has `Matrix.unitaryGroup` -/
def UnitaryGroup (n : ℕ) : Type :=
  { A : Matrix (Fin n) (Fin n) ℂ // A * Matrix.conjTranspose A = 1 }

-- SORRY STATUS: Use Mathlib's Matrix.unitaryGroup directly.
-- DIFFICULTY: Trivial.

/-- The determinant map det : U(n) → U(1) is a surjective group homomorphism.
    Its kernel is SU(n), giving the short exact sequence:
    1 → SU(n) → U(n) → U(1) → 1
    as Lie groups. -/
theorem det_surjective_onto_U1 (n : ℕ) (hn : 1 ≤ n) :
    ∀ z : ℂ, ‖z‖ = 1 →
    ∃ A : UnitaryGroup n, (A.val).det = z := by
  intro z hz
  have hz_conj : z * starRingEnd ℂ z = 1 := by
    have h := RCLike.mul_conj (K := ℂ) z
    simp only [hz, one_pow, RCLike.ofReal_one] at h; exact h
  set d : Fin n → ℂ := fun i => if i.val = 0 then z else 1
  refine ⟨⟨Matrix.diagonal d, ?_⟩, ?_⟩
  · -- Unitarity: D * D† = 1
    rw [Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
    ext i j
    simp only [Matrix.diagonal_apply, Matrix.one_apply]
    split_ifs with hij
    · subst hij; simp only [Pi.star_apply, d]
      split_ifs
      · exact hz_conj
      · simp [star_one]
    · rfl
  · -- det(D) = z
    rw [Matrix.det_diagonal]
    rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ (⟨0, by omega⟩ : Fin n))]
    rw [show d ⟨0, by omega⟩ = z from if_pos rfl]
    suffices h : ∏ i ∈ Finset.univ.erase ⟨0, by omega⟩, d i = 1 by rw [h, mul_one]
    exact Finset.prod_eq_one fun i hi =>
      if_neg (by intro h; exact Finset.ne_of_mem_erase hi (Fin.ext h))

/-!
### Relationship between the groups
-/

/-- The inclusion SU(n) ↪ U(n) -/
def SU_into_U (n : ℕ) (A : SpecialUnitaryGroup n) : UnitaryGroup n :=
  ⟨A.val, A.prop.1⟩

/-- The complexification: SU(n) → SL(n,ℂ) is the inclusion of SU(n)
    into its complexification SL(n,ℂ). -/
def SU_into_SL (n : ℕ) (A : SpecialUnitaryGroup n) :
    Matrix.SpecialLinearGroup (Fin n) ℂ :=
  ⟨A.val, A.prop.2⟩

end PhysProof

end

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry SU_into_SL
assert_no_sorry SpecialUnitaryGroup.SU2.pauli_comm_T1_T2
assert_no_sorry SpecialUnitaryGroup.SU2.pauli_comm_T2_T3
assert_no_sorry SpecialUnitaryGroup.SU2.pauli_comm_T3_T1
assert_no_sorry SpecialUnitaryGroup.instGroup
assert_no_sorry SpecialUnitaryGroup.killingForm
assert_no_sorry SpecialUnitaryGroup.killingForm_negative_definite
assert_no_sorry det_surjective_onto_U1
assert_no_sorry SpecialUnitaryGroup.expMap
assert_no_sorry SpecialUnitaryGroup.liealgebra_dim
assert_no_sorry SpecialUnitaryGroup.adjust_angles
assert_no_sorry SpecialUnitaryGroup.simultaneous_diag_commuting_hermitian
assert_no_sorry SpecialUnitaryGroup.connected
assert_no_sorry SpecialUnitaryGroup.unitary_diag
assert_no_sorry SpecialUnitaryGroup.expMap_surjective
assert_no_sorry SpecialUnitaryGroup.simply_connected
end PhysProof
-- ============================================================
