/- @dashboard
id: matrix_lie
label: Matrix Lie Groups
phase: 2
difficulty: medium
blocks: compact_simple, representations
blockedBy:
desc: SU(n), SO(n), Sp(n) as matrix Lie groups with smooth manifold structure
relevance: The gauge group of Yang-Mills theory is a compact simple Lie group. SU(3) for QCD, SU(2) x U(1) for electroweak. Matrix Lie groups provide the concrete representations needed for the Yang-Mills action.
diffRationale: Mathlib has LieGroup and LieAlgebra abstractly, plus some matrix group basics. Need to prove SU(n), SO(n) are Lie groups with correct Lie algebras. Moderate -- mostly connecting existing pieces.
ref: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 1-3
url: https://en.wikipedia.org/wiki/Matrix_group
links:
  - Wikipedia: Matrix group | https://en.wikipedia.org/wiki/Matrix_group | wikipedia
  - Wikipedia: Special unitary group | https://en.wikipedia.org/wiki/Special_unitary_group | wikipedia
  - Wikipedia: Special orthogonal group | https://en.wikipedia.org/wiki/Special_orthogonal_group | wikipedia
  - Wikipedia: Unitary group | https://en.wikipedia.org/wiki/Unitary_group | wikipedia
  - Wikipedia: Lie group | https://en.wikipedia.org/wiki/Lie_group | wikipedia
  - nLab: Unitary group | https://ncatlab.org/nlab/show/unitary+group | nlab
  - Mathlib: LieGroup | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Geometry/Manifold/Instances/UnitsOfNormedAlgebra.html | mathlib
  - Mathlib: Matrix.unitaryGroup | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/UnitaryGroup.html | mathlib
  - Hall, Lie Groups, Lie Algebras, and Representations | https://doi.org/10.1007/978-3-319-13467-3 | textbook
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Matrix Lie Groups: SU(n) and SO(n)

This file defines the classical matrix Lie groups that appear in gauge theories
and studies their basic properties as Lie groups, including the Lie algebra,
exponential map, and key structural results.

## Connection to Yang-Mills

The gauge group G of any Yang-Mills theory is a compact simple Lie group,
and the physically relevant cases are all matrix Lie groups. SU(3) is the
gauge group of quantum chromodynamics (QCD) -- its 8-dimensional Lie algebra
su(3) gives rise to 8 gluon fields. SU(2) is the weak isospin group.
U(1) is the electromagnetic gauge group. The Killing form on the Lie algebra
(proved negative definite here for su(n)) defines the inner product
Tr(F wedge *F) in the Yang-Mills action.

## Groups defined

* `SpecialUnitaryGroup` -- SU(n) = {A in GL(n,C) | A^dag A = 1, det(A) = 1}
  - Physics: SU(2) = weak force, SU(3) = strong force (QCD)
* `SpecialOrthogonalGroup` -- SO(n) = {A in GL(n,R) | A^T A = 1, det(A) = 1}
  - Physics: SO(3) = SU(2)/Z_2 = spatial rotations

## Relations to Mathlib

Mathlib has:
- `Matrix.SpecialLinearGroup` -- SL(n, R)
- `Matrix.unitaryGroup` -- U(n, C) = {A | A^dag A = 1}
- `Matrix.specialOrthogonalGroup` (or similar)

We build on these and add Lie group structure where Mathlib is incomplete.
-/

import Mathlib
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

/-! ### Helper lemmas for Lie algebra dimension proofs -/
section LieAlgDimHelpers
open Matrix Complex

private lemma card_strictUpperTri (n : ℕ) :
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

private def soLinearEquiv' (n : ℕ) (soN : Submodule ℝ (Matrix (Fin n) (Fin n) ℝ))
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
            simp [transpose_apply, neg_apply] at this; linarith
          have hYe : Y i j = -Y j i := by
            have := congr_fun (congr_fun hY j) i
            simp [transpose_apply, neg_apply] at this; linarith
          linarith
        · have : i = j := le_antisymm (not_lt.mp hji) (not_lt.mp hij); subst this
          have hXd : X i i = 0 := by
            have := congr_fun (congr_fun hX i) i
            simp [transpose_apply, neg_apply] at this; linarith
          have hYd : Y i i = 0 := by
            have := congr_fun (congr_fun hY i) i
            simp [transpose_apply, neg_apply] at this; linarith
          linarith
    , by
      intro f
      refine ⟨⟨fun i j => if h : i < j then f ⟨(i, j), h⟩
        else if h' : j < i then -f ⟨(j, i), h'⟩ else 0, (hsoN _).mpr ?_⟩, ?_⟩
      · ext i j; simp only [transpose_apply, neg_apply]
        by_cases hij : i < j
        · simp only [dif_pos hij, dif_neg (not_lt.mpr (le_of_lt hij))]
        · by_cases hji : j < i
          · simp only [dif_neg hij, dif_pos hji]; ring
          · simp only [dif_neg hij, dif_neg hji]; ring
      · ext ⟨⟨i, j⟩, hij⟩; simp [dif_pos hij] ⟩

private abbrev SUBasisIndex (n : ℕ) : Type :=
  ({p : Fin n × Fin n // p.1 < p.2} ⊕ {p : Fin n × Fin n // p.1 < p.2}) ⊕ Fin (n - 1)

private lemma skewHerm_entry_conj {n : ℕ} {X : Matrix (Fin n) (Fin n) ℂ}
    (hX : conjTranspose X = -X) (i j : Fin n) :
    starRingEnd ℂ (X i j) = -X j i := by
  have := congr_fun (congr_fun hX j) i
  simp [conjTranspose_apply, neg_apply] at this; exact this

private lemma skewHerm_diag_re {n : ℕ} {X : Matrix (Fin n) (Fin n) ℂ}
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
      let X : Matrix (Fin (m + 1)) (Fin (m + 1)) ℂ := fun i j =>
        if h : i < j then ⟨f (Sum.inl (Sum.inl ⟨(i, j), h⟩)),
                           f (Sum.inl (Sum.inr ⟨(i, j), h⟩))⟩
        else if h' : j < i then
          -(starRingEnd ℂ ⟨f (Sum.inl (Sum.inl ⟨(j, i), h'⟩)),
                           f (Sum.inl (Sum.inr ⟨(j, i), h'⟩))⟩)
        else ⟨0, diagIm i⟩
      refine ⟨⟨X, (hsuN X).mpr ⟨?_, ?_⟩⟩, ?_⟩
      · ext i j; simp only [conjTranspose_apply, neg_apply, X]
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
        simp only [X, dif_neg (lt_irrefl _)]
        apply Complex.ext
        · change (∑ k : Fin (m + 1), (⟨0, diagIm k⟩ : ℂ)).re = 0; rw [re_sum]; simp
        · change (∑ k : Fin (m + 1), (⟨0, diagIm k⟩ : ℂ)).im = 0; rw [im_sum]
          change ∑ k : Fin (m + 1), diagIm k = 0
          simp only [diagIm]
          rw [Fin.sum_univ_castSucc]
          simp only [Fin.val_castSucc, Fin.val_last, dif_neg (lt_irrefl m)]
          have : ∀ k : Fin m, k.val < m := fun k => k.isLt
          simp_rw [dif_pos (this _)]; simp
      · ext idx; simp only [LinearMap.coe_mk, AddHom.coe_mk, suExtract, X]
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

/-- SU(n) is connected for n ≥ 1.

    The proof proceeds by induction on n.

    **Base case (n = 1):** SU(1) = {I} is a singleton (since det of a 1×1 matrix
    is the single entry, which must equal 1). A singleton space is connected.

    **Inductive step (n ≥ 2):** The action of SU(n) on S^{2n-1} ⊂ ℂⁿ by matrix
    multiplication is transitive, with stabilizer of e₁ isomorphic to SU(n-1).
    Since S^{2n-1} is path-connected (for n ≥ 1, the sphere in ℂⁿ has real
    dimension 2n - 1 ≥ 1) and SU(n-1) is connected by induction, SU(n) is
    connected.

    The inductive step requires either:
    - Jacobi's formula det(exp A) = exp(tr A), which is a Mathlib TODO
      (see Analysis.Normed.Algebra.MatrixExponential, line 57), or
    - The spectral theorem for normal (unitary) matrices, not yet in Mathlib
      (Mathlib has it only for Hermitian matrices).
    Both would allow constructing explicit continuous paths from any element to I
    via the matrix exponential. -/
theorem connected (n : ℕ) (_hn : 1 ≤ n) : ConnectedSpace (SpecialUnitaryGroup n) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : n ≠ 0)
  induction m with
  | zero =>
    -- SU(1) is Unique (singleton), hence ConnectedSpace
    infer_instance
  | succ m ih =>
    sorry
    -- SORRY STATUS: SU(m+2) is connected
    -- DIFFICULTY: Hard (estimated 300-500 lines)
    -- STRATEGY: Use the exponential map exp : su(n) → SU(n).
    --   The path t ↦ exp(tX) for X ∈ su(n) is continuous and stays in SU(n)
    --   (unitarity follows from Mathlib's exp_mem_unitary_of_mem_skewAdjoint;
    --   det = 1 follows from Jacobi's formula + tracelessness of X).
    --   Surjectivity of exp then gives path-connectivity.
    -- BLOCKER: Jacobi's formula det(exp A) = exp(tr A) is explicitly listed as
    --   a TODO in Mathlib.Analysis.Normed.Algebra.MatrixExponential (line 57).
    --   We proved HasDerivAt (fun t => det(I + tM)) (trace M) 0 using
    --   Polynomial.hasDerivAt + Matrix.derivative_det_one_add_X_smul,
    --   but connecting this to det(exp(tX)) requires additional analysis
    --   (specifically, that exp(tX) = I + tX + O(t²) and the chain rule).
    --   Alternative: The spectral theorem for normal matrices would allow
    --   direct eigenvalue-based path construction, but Mathlib only has
    --   the spectral theorem for Hermitian matrices.
    -- REFERENCE: Bröcker & tom Dieck, Representations of Compact Lie Groups,
    --   Theorem I.3.11 (https://doi.org/10.1007/978-3-662-12918-0)
    -- REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations,
    --   Proposition 2.9 (https://doi.org/10.1007/978-3-319-13467-3)

/-- SU(n) is simply connected for n ≥ 2 (π₁ = 0).
    Contrasted with SO(n) which has π₁ = ℤ/2ℤ.

    The correct statement is: π₁(SU(n)) = 0, i.e., SU(n) is simply connected.
    In Lean terms, SimplyConnectedSpace (SpecialUnitaryGroup n).
    Since Mathlib doesn't have SimplyConnectedSpace for matrix groups,
    we state it as: every loop in SU(n) is contractible. -/
theorem simply_connected (n : ℕ) (_hn : 2 ≤ n) :
    SimplyConnectedSpace (SpecialUnitaryGroup n) := by
  sorry
  -- SORRY STATUS: π₁(SU(n)) = 0 for n ≥ 2 — requires homotopy theory beyond current Mathlib
  -- DIFFICULTY: Very Hard
  -- STRATEGY: Induction on n using the fibration SU(n) → SU(n+1) → S^{2n+1}.
  --   Base case: SU(2) ≅ S³ is simply connected. Long exact sequence of
  --   homotopy groups gives π₁(SU(n+1)) ≅ π₁(SU(n)) for n ≥ 2 since
  --   π₁(S^{2n+1}) = 0 and π₀(SU(n)) = 0.
  -- REFERENCE: Bröcker & tom Dieck, Representations of Compact Lie Groups, III.8.13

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
  have hX_eq : X.val = -X.val.conjTranspose := by rw [hskew, neg_neg]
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
### Special orthogonal group SO(n)
-/

/-- The special orthogonal group SO(n).

    SO(n) = {A ∈ Mₙ(ℝ) | AᵀA = 1, det A = 1}

    As a smooth manifold, SO(n) has dimension n(n-1)/2.
    Special cases:
    - SO(2) ≅ S¹ = U(1) (circle group, rotations in a plane)
    - SO(3) ≅ SU(2)/ℤ₂ ≅ ℝP³ (rotations in 3D space)
    - SO(4) ≅ (SU(2) × SU(2)) / ℤ₂

    Note: Mathlib has `Matrix.specialOrthogonalGroup` -/
def SpecialOrthogonalGroup (n : ℕ) : Type :=
  { A : Matrix (Fin n) (Fin n) ℝ //
    A * Matrix.transpose A = 1 ∧ A.det = 1 }

-- SORRY STATUS: Check if Mathlib has this; if so, use an alias.
-- Mathlib has Matrix.SpecialOrthogonalGroup or similar.
-- DIFFICULTY: Easy.

namespace SpecialOrthogonalGroup

/-- SO(n) is a group under matrix multiplication -/
instance instGroup (n : ℕ) : Group (SpecialOrthogonalGroup n) where
  mul A B := ⟨A.val * B.val, by
    constructor
    · rw [Matrix.transpose_mul, Matrix.mul_assoc,
        ← Matrix.mul_assoc B.val, B.prop.1, Matrix.one_mul, A.prop.1]
    · simp [Matrix.det_mul, A.prop.2, B.prop.2]
    ⟩
  one := ⟨1, by
    constructor
    · simp [Matrix.transpose_one]
    · simp
    ⟩
  inv A := ⟨Matrix.transpose A.val, by
    constructor
    · rw [Matrix.transpose_transpose]; exact mul_eq_one_comm.mp A.prop.1
    · rw [Matrix.det_transpose]; exact A.prop.2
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
    change A.transpose * A = 1
    exact mul_eq_one_comm.mp hA.1

/-- SO(n) has a topology as a subspace of Mₙ(ℝ) -/
instance (n : ℕ) : TopologicalSpace (SpecialOrthogonalGroup n) :=
  instTopologicalSpaceSubtype

/-- SO(n) is compact (closed and bounded subset of Mₙ(ℝ)).
    Same strategy as SU(n): orthogonal matrices have entries bounded by 1,
    so SO(n) ⊆ (closedBall 0 1).matrix which is compact. SO(n) is closed
    as a preimage of {(1,1)} under continuous maps. -/
instance (n : ℕ) : CompactSpace (SpecialOrthogonalGroup n) := by
  -- The underlying set in the matrix space
  let S : Set (Matrix (Fin n) (Fin n) ℝ) :=
    {A | A * Matrix.transpose A = 1 ∧ A.det = 1}
  -- Step 1: S is closed
  have hS_closed : IsClosed S := by
    have h1 : IsClosed {A : Matrix (Fin n) (Fin n) ℝ | A * Matrix.transpose A = 1} := by
      have : (fun A : Matrix (Fin n) (Fin n) ℝ => A * A.transpose) =
             (fun A => A * Matrix.conjTranspose A) := by
        ext A; rw [Matrix.conjTranspose_eq_transpose_of_trivial]
      rw [show {A : Matrix (Fin n) (Fin n) ℝ | A * Matrix.transpose A = 1} =
              {A : Matrix (Fin n) (Fin n) ℝ | A * Matrix.conjTranspose A = 1} from by
        ext A; simp [Matrix.conjTranspose_eq_transpose_of_trivial]]
      apply isClosed_singleton.preimage
      exact continuous_id.matrix_mul continuous_id.matrix_conjTranspose
    have h2 : IsClosed {A : Matrix (Fin n) (Fin n) ℝ | A.det = 1} :=
      isClosed_singleton.preimage continuous_id.matrix_det
    exact h1.inter h2
  -- Step 2: S ⊆ (closedBall 0 1).matrix (every entry of an orthogonal matrix has norm ≤ 1)
  have hS_sub : S ⊆ (Metric.closedBall (0 : ℝ) 1).matrix := by
    intro A ⟨hO, _⟩ i j
    simp only [Metric.mem_closedBall, dist_zero_right]
    have hA_unitary : A ∈ Matrix.unitaryGroup (Fin n) ℝ := by
      rw [Matrix.mem_unitaryGroup_iff]
      rwa [show star A = A.conjTranspose from rfl,
           Matrix.conjTranspose_eq_transpose_of_trivial]
    exact entry_norm_bound_of_unitary hA_unitary i j
  -- Step 3: (closedBall 0 1).matrix is compact (compact entries → compact matrices)
  have hball_compact : IsCompact (Metric.closedBall (0 : ℝ) 1) := isCompact_closedBall 0 1
  have hmatrix_compact : IsCompact ((Metric.closedBall (0 : ℝ) 1).matrix :
      Set (Matrix (Fin n) (Fin n) ℝ)) := hball_compact.matrix
  -- Step 4: closed subset of compact is compact
  have hS_compact : IsCompact S :=
    hmatrix_compact.of_isClosed_subset hS_closed hS_sub
  -- Step 5: convert IsCompact to CompactSpace on the subtype
  exact isCompact_iff_compactSpace.mp hS_compact

/-- The Lie algebra of SO(n): skew-symmetric matrices
    𝔰𝔬(n) = {X ∈ Mₙ(ℝ) | Xᵀ = -X}
    This has dimension n(n-1)/2. -/
def LieAlg (n : ℕ) : Type :=
  { X : Matrix (Fin n) (Fin n) ℝ // Matrix.transpose X = -X }

/-- The Lie algebra 𝔰𝔬(n) has real dimension n(n-1)/2.

    The space of n×n real skew-symmetric matrices has dimension n(n-1)/2:
    the upper-triangular entries are free and the lower-triangular entries
    are determined by Xᵀ = -X, with zeros on the diagonal. -/
theorem liealgebra_dim' (n : ℕ) :
    -- 𝔰𝔬(n) as an ℝ-submodule of Mₙ(ℝ) has dimension n(n-1)/2.
    let soN : Submodule ℝ (Matrix (Fin n) (Fin n) ℝ) :=
      { carrier := { X | Matrix.transpose X = -X }
        zero_mem' := by simp [Matrix.transpose_zero]
        add_mem' := by
          intro a b ha hb
          show (a + b).transpose = -(a + b)
          rw [Matrix.transpose_add, ha, hb, neg_add]
        smul_mem' := by
          intro r X hX
          show (r • X).transpose = -(r • X)
          rw [Matrix.transpose_smul, hX, smul_neg] }
    Module.finrank ℝ soN = n * (n - 1) / 2 := by
  intro soN
  have hsoN : ∀ X : Matrix (Fin n) (Fin n) ℝ, X ∈ soN ↔ Matrix.transpose X = -X :=
    fun X => Iff.rfl
  rw [LinearEquiv.finrank_eq (soLinearEquiv' n soN hsoN), Module.finrank_pi_fintype]
  simp only [Module.finrank_self, Finset.sum_const, smul_eq_mul, mul_one, Finset.card_univ]
  exact card_strictUpperTri n

/-- There exists a surjective group homomorphism SU(2) → SO(3) whose kernel
    has exactly two elements ({±I}). This is the double cover of SO(3) by SU(2).

    In physics: spinors (SU(2) representations) vs vectors (SO(3) representations).
    The map is defined by the adjoint action: for A ∈ SU(2), the map
    X ↦ AXA† on 𝔰𝔲(2) ≅ ℝ³ preserves the Killing form, hence acts as
    a rotation in SO(3). -/
theorem SU2_double_covers_SO3 :
    ∃ (ρ : SpecialUnitaryGroup 2 →* SpecialOrthogonalGroup 3),
      Function.Surjective ρ ∧ Set.ncard (ρ.ker : Set (SpecialUnitaryGroup 2)) = 2 := by
  sorry
  -- SORRY STATUS: Classical double cover SU(2) → SO(3) with |ker| = 2
  -- DIFFICULTY: Hard
  -- STRATEGY: Define ρ : SU(2) → SO(3) by conjugation action on 𝔰𝔲(2) ≅ ℝ³.
  --   Show ker(ρ) = {+I, -I} and image = SO(3). Use that SU(2) ≅ S³ is
  --   simply connected and SO(3) ≅ ℝP³.
  -- REFERENCE: Hall, Lie Groups, Lie Algebras, and Representations, Theorem 1.17

end SpecialOrthogonalGroup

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

/-- The inclusion SO(n) ↪ O(n) -/
def SO_into_O (n : ℕ) (A : SpecialOrthogonalGroup n) :
    { B : Matrix (Fin n) (Fin n) ℝ // B * Matrix.transpose B = 1 } :=
  ⟨A.val, A.prop.1⟩

/-- The complexification: SU(n) → SL(n,ℂ) is the inclusion of SU(n)
    into its complexification SL(n,ℂ). -/
def SU_into_SL (n : ℕ) (A : SpecialUnitaryGroup n) :
    Matrix.SpecialLinearGroup (Fin n) ℂ :=
  ⟨A.val, A.prop.2⟩

-- NOTE: IsTopologicalGroup instances for SU(n) are now proved for all n in
-- CompactSimple.lean (instIsTopologicalGroupSU). The sorry'd instances that
-- were here for SU(2) and SU(3) have been removed to avoid a typeclass diamond
-- where the sorry'd specific instances would shadow the proved general instance.
-- See session 046 audit.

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
end PhysProof
-- ============================================================
