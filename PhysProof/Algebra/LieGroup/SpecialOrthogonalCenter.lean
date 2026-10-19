/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.

The center of SO(n) for n at least three, and connected central subgroups.
-/
import PhysProof.Algebra.LieGroup.SpecialOrthogonalCentralizer
import Mathlib.Topology.Separation.Connected
import PhysProof.Util.AssertPureKernel

noncomputable section

namespace PhysProof.SpecialOrthogonalCenter

open Matrix

/-- In dimension at least three, a special orthogonal matrix is central exactly
when it is scalar. This characterizes the actual group center. -/
theorem mem_center_iff_scalar {n : ℕ} (hn : 3 ≤ n) (A : SpecialOrthogonalGroup n) :
    A ∈ Subgroup.center (SpecialOrthogonalGroup n) ↔
      ∃ μ : ℝ, A.val = μ • (1 : Matrix (Fin n) (Fin n) ℝ) := by
  constructor
  · intro hA
    apply SpecialOrthogonalCentralizer.eq_scalar_of_commute hn
    intro B
    exact congrArg Subtype.val ((Subgroup.mem_center_iff.mp hA B).symm)
  · rintro ⟨μ, hA⟩
    apply Subgroup.mem_center_iff.mpr
    intro B
    apply Subtype.ext
    change B.val * A.val = A.val * B.val
    rw [hA, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_one, Matrix.one_mul]

/-- Only the two scalar orthogonal matrices can belong to the center. -/
theorem eq_one_or_neg_one_of_mem_center {n : ℕ} (hn : 3 ≤ n)
    (A : SpecialOrthogonalGroup n) (hA : A ∈ Subgroup.center (SpecialOrthogonalGroup n)) :
    A.val = 1 ∨ A.val = -1 := by
  apply SpecialOrthogonalCentralizer.eq_one_or_neg_one_of_orthogonal_of_commute hn
    A.val A.property.1
  intro B
  exact congrArg Subtype.val ((Subgroup.mem_center_iff.mp hA B).symm)

/-- The center is finite, whether or not negative identity has determinant one. -/
theorem center_finite {n : ℕ} (hn : 3 ≤ n) :
    (Subgroup.center (SpecialOrthogonalGroup n) : Set (SpecialOrthogonalGroup n)).Finite := by
  have hfin : ({1, -1} : Set (Matrix (Fin n) (Fin n) ℝ)).Finite := Set.toFinite _
  have hpre := Set.Finite.preimage (f := fun A : SpecialOrthogonalGroup n => A.val)
    Subtype.val_injective.injOn hfin
  apply hpre.subset
  intro A hA
  simpa only [Set.mem_preimage, Set.mem_insert_iff, Set.mem_singleton_iff] using
    eq_one_or_neg_one_of_mem_center hn A hA

/-- A connected subgroup contained in the center is trivial. Closedness is not
needed: a finite T1 subspace is discrete, and a connected discrete group is singleton. -/
theorem connected_eq_bot_of_le_center {n : ℕ} (hn : 3 ≤ n)
    (N : Subgroup (SpecialOrthogonalGroup n)) [ConnectedSpace N]
    (hN : N ≤ Subgroup.center (SpecialOrthogonalGroup n)) : N = ⊥ := by
  letI : T1Space (SpecialOrthogonalGroup n) := by
    change T1Space {A : Matrix (Fin n) (Fin n) ℝ // A * A.transpose = 1 ∧ A.det = 1}
    infer_instance
  have hfinite : (N : Set (SpecialOrthogonalGroup n)).Finite := (center_finite hn).subset hN
  letI : Finite N := hfinite.to_subtype
  letI : Subsingleton N := PreconnectedSpace.trivial_of_discrete
  apply le_antisymm _ bot_le
  intro A hA
  have h : (⟨A, hA⟩ : N) = 1 := Subsingleton.elim _ _
  exact congrArg Subtype.val h

/-- Negative identity is a genuine nonidentity element of the center of SO(4). -/
theorem four_dimensional_center_nontrivial :
    ∃ A : SpecialOrthogonalGroup 4,
      A ∈ Subgroup.center (SpecialOrthogonalGroup 4) ∧ A ≠ 1 := by
  let A : SpecialOrthogonalGroup 4 := ⟨-1, by
    constructor
    · rw [Matrix.transpose_neg, Matrix.transpose_one, neg_mul_neg, one_mul]
    · norm_num [Matrix.det_neg]⟩
  refine ⟨A, (mem_center_iff_scalar (by norm_num) A).mpr ⟨-1, by simp [A]⟩, ?_⟩
  intro h
  have h00 := congrArg (fun B : SpecialOrthogonalGroup 4 => B.val 0 0) h
  change (-1 : Matrix (Fin 4) (Fin 4) ℝ) 0 0 = (1 : Matrix (Fin 4) (Fin 4) ℝ) 0 0 at h00
  norm_num at h00

/-- The connectedness premise cannot be dropped, even for the actual finite center. -/
theorem four_dimensional_center_not_connected :
    ¬ ConnectedSpace (Subgroup.center (SpecialOrthogonalGroup 4)) := by
  intro h
  letI := h
  have hbot := connected_eq_bot_of_le_center (by norm_num : 3 ≤ 4)
    (Subgroup.center (SpecialOrthogonalGroup 4)) le_rfl
  obtain ⟨A, hA, hne⟩ := four_dimensional_center_nontrivial
  rw [hbot] at hA
  exact hne hA

/-- In even ambient dimension, a special orthogonal matrix that is scalar on
an odd-dimensional hyperplane cannot act by a different scalar on the remaining line. -/
theorem eq_scalar_of_orthogonal_line_block {a b : ℕ} (ha : a = 1) (hb : Odd b)
    (B : Matrix (Fin a ⊕ Fin b) (Fin a ⊕ Fin b) ℝ) (C : Matrix (Fin a) (Fin a) ℝ)
    (μ : ℝ) (hB : B = Matrix.fromBlocks C 0 0 (μ • (1 : Matrix (Fin b) (Fin b) ℝ)))
    (horth : B * B.transpose = 1) (hdet : B.det = 1) :
    ∃ ν : ℝ, B = ν • (1 : Matrix (Fin a ⊕ Fin b) (Fin a ⊕ Fin b) ℝ) := by
  rcases ha with rfl
  let c : ℝ := C 0 0
  have hC : C = c • (1 : Matrix (Fin 1) (Fin 1) ℝ) := by
    ext i j
    fin_cases i
    fin_cases j
    simp [c]
  let j : Fin b := ⟨0, hb.pos⟩
  have hμsq : μ ^ 2 = 1 := by
    have h := congrArg (fun M => M (Sum.inr j) (Sum.inr j)) horth
    simpa [hB, Matrix.fromBlocks_transpose, Matrix.fromBlocks_multiply,
      Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul, pow_two] using h
  have hdet' : c * μ ^ b = 1 := by
    simpa [hB, hC, Matrix.det_smul] using hdet
  have hpow : μ ^ b = μ := by
    rcases sq_eq_one_iff.mp hμsq with hμ | hμ
    · simp [hμ]
    · simpa only [hμ] using hb.neg_one_pow (α := ℝ)
  rw [hpow] at hdet'
  have hc : c = μ := by
    calc
      c = c * (μ * μ) := by rw [← pow_two, hμsq, mul_one]
      _ = (c * μ) * μ := (mul_assoc _ _ _).symm
      _ = μ := by rw [hdet', one_mul]
  refine ⟨μ, ?_⟩
  rw [hB, hC, hc]
  simpa only [Matrix.fromBlocks_one, smul_zero] using
    (Matrix.fromBlocks_smul μ (1 : Matrix (Fin 1) (Fin 1) ℝ)
      (0 : Matrix (Fin 1) (Fin b) ℝ) (0 : Matrix (Fin b) (Fin 1) ℝ)
      (1 : Matrix (Fin b) (Fin b) ℝ)).symm

/-- The odd-dimensional hyperplane condition is essential: the half-turn
`diag(1,-1,-1)` is special orthogonal and scalar on its even-dimensional
hyperplane, but the whole matrix is not scalar. -/
theorem even_hyperplane_block_counterexample :
    ∃ B : Matrix (Fin 1 ⊕ Fin 2) (Fin 1 ⊕ Fin 2) ℝ,
      B = Matrix.fromBlocks 1 0 0 (-1) ∧ B * B.transpose = 1 ∧ B.det = 1 ∧
      ¬ ∃ ν : ℝ, B = ν • (1 : Matrix (Fin 1 ⊕ Fin 2) (Fin 1 ⊕ Fin 2) ℝ) := by
  let B : Matrix (Fin 1 ⊕ Fin 2) (Fin 1 ⊕ Fin 2) ℝ := Matrix.fromBlocks 1 0 0 (-1)
  refine ⟨B, rfl, ?_, ?_, ?_⟩
  · simp only [B, Matrix.fromBlocks_transpose, Matrix.transpose_neg, Matrix.transpose_one,
      Matrix.transpose_zero, Matrix.fromBlocks_multiply, Matrix.zero_mul, Matrix.mul_zero, add_zero,
      zero_add, neg_mul_neg, one_mul, Matrix.fromBlocks_one]
  · norm_num [B, Matrix.det_neg]
  · rintro ⟨ν, hν⟩
    have h0 := congrArg (fun M : Matrix (Fin 1 ⊕ Fin 2) (Fin 1 ⊕ Fin 2) ℝ =>
      M (Sum.inl 0) (Sum.inl 0)) hν
    have h1 := congrArg (fun M : Matrix (Fin 1 ⊕ Fin 2) (Fin 1 ⊕ Fin 2) ℝ =>
      M (Sum.inr 0) (Sum.inr 0)) hν
    norm_num [B, Matrix.fromBlocks] at h0 h1
    linarith

#check mem_center_iff_scalar
#check connected_eq_bot_of_le_center
assert_pure_kernel mem_center_iff_scalar
assert_pure_kernel eq_one_or_neg_one_of_mem_center
assert_pure_kernel center_finite
assert_pure_kernel connected_eq_bot_of_le_center
assert_pure_kernel four_dimensional_center_nontrivial
assert_pure_kernel four_dimensional_center_not_connected
assert_pure_kernel eq_scalar_of_orthogonal_line_block
assert_pure_kernel even_hyperplane_block_counterexample

end PhysProof.SpecialOrthogonalCenter
