/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.

The real centralizer of SO(n), and its block version. These elementary
matrix results are support for the algebraic simplicity construction; no
simplicity theorem is assumed here. The dimension bound n ≥ 3 is essential.
-/

import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Util.AssertPureKernel

noncomputable section

namespace PhysProof.SpecialOrthogonalCentralizer

open Matrix

/-- A half turn changes the signs of precisely its two coordinate axes. -/
theorem givens_pi_eq_diagonal {n : ℕ} (p q : Fin n) :
    givensRotation p q Real.pi =
      Matrix.diagonal (fun k => if k = p ∨ k = q then (-1 : ℝ) else 1) := by
  ext i j
  simp only [givensRotation, Real.cos_pi, Real.sin_pi, neg_zero,
    Matrix.diagonal_apply]
  split_ifs <;> simp_all <;> aesop

/-- Commutation with SO(n) forces all off-diagonal entries to vanish.
A half turn in coordinates `i,k`, with `k` different from `i,j`, separates
the signs of row `i` and column `j`. -/
theorem off_diagonal_eq_zero_of_commute {n : ℕ} (hn : 3 ≤ n)
    (A : Matrix (Fin n) (Fin n) ℝ)
    (hA : ∀ B : SpecialOrthogonalGroup n, A * B.val = B.val * A)
    (i j : Fin n) (hij : i ≠ j) : A i j = 0 := by
  obtain ⟨k, hki, hkj⟩ := Fin.exists_ne_and_ne_of_two_lt i j
    (Nat.lt_of_lt_of_le (by decide : 2 < 3) hn)
  have h := congr_fun (congr_fun (hA (givensRotationSO i k hki.symm Real.pi)) i) j
  change (A * givensRotation i k Real.pi) i j =
    (givensRotation i k Real.pi * A) i j at h
  rw [givens_pi_eq_diagonal i k] at h
  simp [Matrix.mul_diagonal, Matrix.diagonal_mul, hij.symm, hkj.symm] at h
  linarith

/-- Commutation with SO(n) forces equal diagonal entries, using a quarter turn. -/
theorem diagonal_eq_of_commute {n : ℕ} (hn : 3 ≤ n)
    (A : Matrix (Fin n) (Fin n) ℝ)
    (hA : ∀ B : SpecialOrthogonalGroup n, A * B.val = B.val * A)
    (i j : Fin n) : A i i = A j j := by
  by_cases hij : i = j
  · subst j; rfl
  have hoff := off_diagonal_eq_zero_of_commute hn A hA
  have hdiag : A = Matrix.diagonal (fun k => A k k) := by
    ext r s
    by_cases hrs : r = s
    · subst s; simp
    · simp [hrs, hoff r s hrs]
  have h := congr_fun (congr_fun
    (hA (givensRotationSO i j hij (Real.pi / 2))) i) j
  change (A * givensRotation i j (Real.pi / 2)) i j =
    (givensRotation i j (Real.pi / 2) * A) i j at h
  rw [hdiag] at h
  simpa [Matrix.diagonal_mul, Matrix.mul_diagonal, givensRotation,
    hij, Ne.symm hij] using h

/-- The real matrix centralizer of SO(n) consists of scalar matrices for n ≥ 3.
There is no orthogonality or invertibility assumption on `A`. -/
theorem eq_scalar_of_commute {n : ℕ} (hn : 3 ≤ n)
    (A : Matrix (Fin n) (Fin n) ℝ)
    (hA : ∀ B : SpecialOrthogonalGroup n, A * B.val = B.val * A) :
    ∃ μ : ℝ, A = μ • (1 : Matrix (Fin n) (Fin n) ℝ) := by
  let k : Fin n := ⟨0, by omega⟩
  refine ⟨A k k, ?_⟩
  ext i j
  by_cases hij : i = j
  · subst j
    simpa using diagonal_eq_of_commute hn A hA i k
  · simp [Matrix.smul_apply, hij,
      off_diagonal_eq_zero_of_commute hn A hA i j hij]

/-- No nonzero rectangular matrix is fixed by right multiplication by every
SO(n) matrix when n ≥ 2. This kills the upper-right block in the centralizer. -/
theorem eq_zero_of_mul_eq_self {m n : ℕ} (hn : 2 ≤ n)
    (A : Matrix (Fin m) (Fin n) ℝ)
    (hA : ∀ B : SpecialOrthogonalGroup n, A * B.val = A) : A = 0 := by
  have hn1 : 1 < n := Nat.lt_of_lt_of_le (by decide : 1 < 2) hn
  ext i j
  obtain ⟨k, hkj⟩ : ∃ k : Fin n, k ≠ j := by
    by_cases hj : j = ⟨0, by omega⟩
    · refine ⟨⟨1, by omega⟩, ?_⟩; intro h; have := congr_arg Fin.val (h.trans hj); simp at this
    · exact ⟨⟨0, by omega⟩, Ne.symm hj⟩
  have h := congr_fun (congr_fun (hA (givensRotationSO j k hkj.symm Real.pi)) i) j
  change (A * givensRotation j k Real.pi) i j = A i j at h
  rw [givens_pi_eq_diagonal j k] at h
  simp [Matrix.mul_diagonal] at h
  change A i j = 0
  linarith

/-- No nonzero rectangular matrix is fixed by left multiplication by every
SO(n) matrix when n ≥ 2. This kills the lower-left block in the centralizer. -/
theorem eq_zero_of_eq_mul_self {m n : ℕ} (hn : 2 ≤ n)
    (A : Matrix (Fin n) (Fin m) ℝ)
    (hA : ∀ B : SpecialOrthogonalGroup n, B.val * A = A) : A = 0 := by
  have hn1 : 1 < n := Nat.lt_of_lt_of_le (by decide : 1 < 2) hn
  ext i j
  obtain ⟨k, hki⟩ : ∃ k : Fin n, k ≠ i := by
    by_cases hi : i = ⟨0, by omega⟩
    · refine ⟨⟨1, by omega⟩, ?_⟩; intro h; have := congr_arg Fin.val (h.trans hi); simp at this
    · exact ⟨⟨0, by omega⟩, Ne.symm hi⟩
  have h := congr_fun (congr_fun (hA (givensRotationSO i k hki.symm Real.pi)) i) j
  change (givensRotation i k Real.pi * A) i j = A i j at h
  rw [givens_pi_eq_diagonal i k] at h
  simp [Matrix.diagonal_mul] at h
  change A i j = 0
  linarith

/-- The centralizer of rotations on the second summand preserves both summands
and is scalar on that summand. The first block is unrestricted. This is the
coordinate form needed for rotations on an orthogonal complement. -/
theorem eq_fromBlocks_of_commute {a b : ℕ} (hb : 3 ≤ b)
    (A : Matrix (Fin a ⊕ Fin b) (Fin a ⊕ Fin b) ℝ)
    (hA : ∀ B : SpecialOrthogonalGroup b,
      A * Matrix.fromBlocks (1 : Matrix (Fin a) (Fin a) ℝ) 0 0 B.val =
      Matrix.fromBlocks (1 : Matrix (Fin a) (Fin a) ℝ) 0 0 B.val * A) :
    ∃ C : Matrix (Fin a) (Fin a) ℝ, ∃ μ : ℝ,
      A = Matrix.fromBlocks C 0 0 (μ • (1 : Matrix (Fin b) (Fin b) ℝ)) := by
  have hblocks (B : SpecialOrthogonalGroup b) :
      Matrix.fromBlocks A.toBlocks₁₁ (A.toBlocks₁₂ * B.val)
          A.toBlocks₂₁ (A.toBlocks₂₂ * B.val) =
        Matrix.fromBlocks A.toBlocks₁₁ A.toBlocks₁₂
          (B.val * A.toBlocks₂₁) (B.val * A.toBlocks₂₂) := by
    have h := hA B
    conv_lhs at h => rw [← Matrix.fromBlocks_toBlocks A]
    conv_rhs at h => rw [← Matrix.fromBlocks_toBlocks A]
    simpa only [Matrix.fromBlocks_multiply, Matrix.mul_one, Matrix.one_mul,
      Matrix.mul_zero, Matrix.zero_mul, add_zero, zero_add] using h
  have h12 : A.toBlocks₁₂ = 0 := eq_zero_of_mul_eq_self (by omega) _ fun B => by
    simpa using congr_arg Matrix.toBlocks₁₂ (hblocks B)
  have h21 : A.toBlocks₂₁ = 0 := eq_zero_of_eq_mul_self (by omega) _ fun B => by
    simpa using (congr_arg Matrix.toBlocks₂₁ (hblocks B)).symm
  obtain ⟨μ, h22⟩ := eq_scalar_of_commute hb A.toBlocks₂₂ (fun B => by
    simpa using congr_arg Matrix.toBlocks₂₂ (hblocks B))
  refine ⟨A.toBlocks₁₁, μ, ?_⟩
  conv_lhs => rw [← Matrix.fromBlocks_toBlocks A]
  rw [h12, h21, h22]

/-- An orthogonal matrix in the real SO(n) centralizer is identity or negative
identity. For even n both alternatives can occur. -/
theorem eq_one_or_neg_one_of_orthogonal_of_commute {n : ℕ} (hn : 3 ≤ n)
    (A : Matrix (Fin n) (Fin n) ℝ) (horth : A * A.transpose = 1)
    (hA : ∀ B : SpecialOrthogonalGroup n, A * B.val = B.val * A) :
    A = 1 ∨ A = -1 := by
  obtain ⟨μ, rfl⟩ := eq_scalar_of_commute hn A hA
  let k : Fin n := ⟨0, by omega⟩
  have h := congr_fun (congr_fun horth k) k
  have hμ : μ ^ 2 = 1 := by
    simpa [Matrix.transpose_smul, Matrix.smul_mul, Matrix.mul_smul, pow_two] using h
  rcases sq_eq_one_iff.mp hμ with hμ | hμ
  · left; simp [hμ]
  · right; simp [hμ]

/-- A quarter turn commutes with every SO(2) matrix but is not scalar.
This falsifies the centralizer statement without its dimension hypothesis. -/
theorem two_dimensional_counterexample :
    ∃ A : Matrix (Fin 2) (Fin 2) ℝ,
      (∀ B : SpecialOrthogonalGroup 2, A * B.val = B.val * A) ∧
      ¬ ∃ μ : ℝ, A = μ • (1 : Matrix (Fin 2) (Fin 2) ℝ) := by
  refine ⟨!![0, -1; 1, 0], ?_, ?_⟩
  · intro B
    have hinv : B.val.transpose = Matrix.adjugate B.val := by
      calc
        B.val.transpose = B.val.transpose * 1 := (Matrix.mul_one _).symm
        _ = B.val.transpose * (B.val * Matrix.adjugate B.val) := by
          rw [Matrix.mul_adjugate, B.prop.2, one_smul]
        _ = (B.val.transpose * B.val) * Matrix.adjugate B.val :=
          (Matrix.mul_assoc _ _ _).symm
        _ = Matrix.adjugate B.val := by
          rw [mul_eq_one_comm.mp B.prop.1, Matrix.one_mul]
    rw [Matrix.adjugate_fin_two] at hinv
    have h00 : B.val 0 0 = B.val 1 1 := congr_fun (congr_fun hinv 0) 0
    have h01 : B.val 1 0 = -B.val 0 1 := congr_fun (congr_fun hinv 0) 1
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [Matrix.mul_apply, Fin.sum_univ_two] <;> linarith
  · rintro ⟨μ, hμ⟩
    have h := congr_fun (congr_fun hμ 0) 1
    norm_num at h

-- Concrete, inhabited controls for both scalar and orthogonal conclusions.
example : ∃ μ : ℝ, (7 : ℝ) • (1 : Matrix (Fin 3) (Fin 3) ℝ) = μ • 1 := by
  apply eq_scalar_of_commute (by norm_num)
  intro B
  simp

example : (-1 : Matrix (Fin 4) (Fin 4) ℝ) ≠ 1 := by
  intro h
  have := congr_fun (congr_fun h 0) 0
  norm_num at this

example : (-1 : Matrix (Fin 4) (Fin 4) ℝ) = 1 ∨
    (-1 : Matrix (Fin 4) (Fin 4) ℝ) = -1 := by
  apply eq_one_or_neg_one_of_orthogonal_of_commute (by norm_num)
  · simp only [Matrix.transpose_neg, Matrix.transpose_one, neg_mul_neg, one_mul]
  · intro B; simp

-- The block theorem allows genuinely different actions on the two summands.
example : ∃ C : Matrix (Fin 1) (Fin 1) ℝ, ∃ μ : ℝ,
    Matrix.fromBlocks !![7] 0 0 ((2 : ℝ) • (1 : Matrix (Fin 3) (Fin 3) ℝ)) =
      Matrix.fromBlocks C 0 0 (μ • 1) ∧ C 0 0 = 7 ∧ μ = 2 := by
  obtain ⟨C, μ, h⟩ := eq_fromBlocks_of_commute (a := 1) (b := 3) (by norm_num)
    (Matrix.fromBlocks !![7] 0 0 ((2 : ℝ) • (1 : Matrix (Fin 3) (Fin 3) ℝ)))
    (by intro B; simp [Matrix.fromBlocks_multiply])
  refine ⟨C, μ, h, ?_, ?_⟩
  · have hc := congr_fun (congr_fun h (Sum.inl 0)) (Sum.inl 0)
    simpa using hc.symm
  · have hμ := congr_fun (congr_fun h (Sum.inr 0)) (Sum.inr 0)
    simpa using hμ.symm

#check eq_scalar_of_commute
#check eq_fromBlocks_of_commute
assert_pure_kernel givens_pi_eq_diagonal
assert_pure_kernel off_diagonal_eq_zero_of_commute
assert_pure_kernel diagonal_eq_of_commute
assert_pure_kernel eq_scalar_of_commute
assert_pure_kernel eq_zero_of_mul_eq_self
assert_pure_kernel eq_zero_of_eq_mul_self
assert_pure_kernel eq_fromBlocks_of_commute
assert_pure_kernel eq_one_or_neg_one_of_orthogonal_of_commute
assert_pure_kernel two_dimensional_counterexample
#print axioms eq_fromBlocks_of_commute

end PhysProof.SpecialOrthogonalCentralizer
