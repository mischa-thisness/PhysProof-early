/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under the license described in the file LICENSE.
-/
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Data.Multiset.Sort
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Positive scaling of ordered Hermitian eigenvalues

Multiplication by a positive real scalar preserves the ordering and multiplicity
of every eigenvalue. In particular it preserves the strict lowest spectral gap.
This is the analytic bridge for denominator clearing of exact finite matrices.
-/

open Matrix
open scoped Polynomial

namespace PhysProof.HermitianPositiveScaling

variable {ι : Type*}

/-- Real scalar multiplication preserves Hermiticity, without a sign restriction. -/
theorem isHermitian_real_smul {A : Matrix ι ι ℂ} (hA : A.IsHermitian) (c : ℝ) :
    (c • A).IsHermitian := hA.smul (by simp [IsSelfAdjoint])

/-- A nonzero real scaling neither creates nor destroys Hermiticity. -/
theorem isHermitian_real_smul_iff (A : Matrix ι ι ℂ) {c : ℝ} (hc : c ≠ 0) :
    (c • A).IsHermitian ↔ A.IsHermitian := by
  letI : Invertible c := invertibleOfNonzero hc
  exact Matrix.isHermitian_smul_iff (by simp [IsSelfAdjoint])

variable [Fintype ι] [DecidableEq ι]

/-- Diagonalization gives the entire scaled characteristic polynomial, including
repeated factors. No simplicity assumption is used. -/
theorem charpoly_real_smul_eq {A : Matrix ι ι ℂ} (hA : A.IsHermitian) (c : ℝ) :
    (c • A).charpoly = ∏ i, (Polynomial.X - Polynomial.C ((c * hA.eigenvalues i : ℝ) : ℂ)) := by
  have heq : c • A = (hA.eigenvectorUnitary : Matrix ι ι ℂ) *
      (c • diagonal (fun i => (hA.eigenvalues i : ℂ))) *
      star (hA.eigenvectorUnitary : Matrix ι ι ℂ) := by
    conv_lhs => rw [hA.spectral_theorem, Unitary.conjStarAlgAut_apply]
    simp only [smul_mul_assoc, mul_smul_comm]
    rfl
  have hd : c • diagonal (fun i => (hA.eigenvalues i : ℂ)) =
      diagonal (fun i => ((c * hA.eigenvalues i : ℝ) : ℂ)) := by
    ext i j
    by_cases h : i = j <;> simp [h, Complex.real_smul]
  rw [heq, hd, Matrix.charpoly_mul_comm, ← mul_assoc]
  simp [Matrix.charpoly_diagonal]

/-- The full root multiset scales, so multiplicities are preserved. -/
theorem roots_charpoly_real_smul {A : Matrix ι ι ℂ} (hA : A.IsHermitian) (c : ℝ) :
    (c • A).charpoly.roots = A.charpoly.roots.map (fun z => (c : ℂ) * z) := by
  rw [charpoly_real_smul_eq hA c, hA.roots_charpoly_eq_eigenvalues,
    Polynomial.roots_prod]
  · simp only [Polynomial.roots_X_sub_C, Multiset.bind_singleton, Multiset.map_map]
    congr 1
    funext i
    simp only [Function.comp_apply, Complex.ofReal_mul]
    rfl
  · exact Finset.prod_ne_zero_iff.mpr (fun i _ => Polynomial.X_sub_C_ne_zero _)

/-- Real parts of the root multiset scale by the same real factor. -/
theorem real_roots_charpoly_real_smul {A : Matrix ι ι ℂ} (hA : A.IsHermitian) (c : ℝ) :
    (c • A).charpoly.roots.map (RCLike.re : ℂ → ℝ) =
      (A.charpoly.roots.map (RCLike.re : ℂ → ℝ)).map (fun x => c * x) := by
  rw [roots_charpoly_real_smul hA c]
  simp [Multiset.map_map]

/-- Every descending ordered eigenvalue scales by a positive real factor. -/
theorem eigenvalues₀_real_smul {A : Matrix ι ι ℂ} (hA : A.IsHermitian)
    {c : ℝ} (hc : 0 < c) (i : Fin (Fintype.card ι)) :
    (isHermitian_real_smul hA c).eigenvalues₀ i = c * hA.eigenvalues₀ i := by
  have heq : List.ofFn (isHermitian_real_smul hA c).eigenvalues₀ =
      List.ofFn (fun i => c * hA.eigenvalues₀ i) := by
    calc
      _ = (((A.charpoly.roots.map (RCLike.re : ℂ → ℝ)).map (fun x => c * x)).sort (· ≥ ·)) := by
        rw [← (isHermitian_real_smul hA c).sort_roots_charpoly_eq_eigenvalues₀,
          real_roots_charpoly_real_smul hA c]
      _ = ((A.charpoly.roots.map (RCLike.re : ℂ → ℝ)).sort (· ≥ ·)).map (fun x => c * x) := by
        symm
        apply Multiset.map_sort
        intro a _ b _
        exact (mul_le_mul_iff_right₀ hc).symm
      _ = _ := by
        rw [hA.sort_roots_charpoly_eq_eigenvalues₀, List.map_ofFn]
        rfl
  exact congrFun (List.ofFn_inj.mp heq) i

/-- A separately named positively scaled matrix has the same scaled ordered spectrum. -/
theorem eigenvalues₀_of_eq_real_smul {A B : Matrix ι ι ℂ}
    (hA : A.IsHermitian) (hB : B.IsHermitian) {c : ℝ} (hc : 0 < c)
    (hBA : B = c • A) (i : Fin (Fintype.card ι)) :
    hB.eigenvalues₀ i = c * hA.eigenvalues₀ i := by
  subst B
  exact eigenvalues₀_real_smul hA hc i

/-- Every ordered eigenvalue difference scales, including a zero difference. -/
theorem eigenvalues₀_sub_of_eq_real_smul {A B : Matrix ι ι ℂ}
    (hA : A.IsHermitian) (hB : B.IsHermitian) {c : ℝ} (hc : 0 < c)
    (hBA : B = c • A) (i j : Fin (Fintype.card ι)) :
    hB.eigenvalues₀ i - hB.eigenvalues₀ j = c * (hA.eigenvalues₀ i - hA.eigenvalues₀ j) := by
  rw [eigenvalues₀_of_eq_real_smul hA hB hc hBA i,
    eigenvalues₀_of_eq_real_smul hA hB hc hBA j, mul_sub]

/-- Positive scaling preserves each strict ordered gap. In particular this applies
at indices N-2 and N-1 in the finite-volume Hamiltonian definition. -/
theorem gap_pos_iff_of_eq_real_smul {A B : Matrix ι ι ℂ}
    (hA : A.IsHermitian) (hB : B.IsHermitian) {c : ℝ} (hc : 0 < c)
    (hBA : B = c • A) (i j : Fin (Fintype.card ι)) :
    0 < hB.eigenvalues₀ i - hB.eigenvalues₀ j ↔
      0 < hA.eigenvalues₀ i - hA.eigenvalues₀ j := by
  rw [eigenvalues₀_sub_of_eq_real_smul hA hB hc hBA i j]
  exact mul_pos_iff_of_pos_left hc

omit [Fintype ι] [DecidableEq ι] in
/-- Real and complex-cast scalar spellings agree entry by entry. -/
theorem complex_smul_eq_real_smul (A : Matrix ι ι ℂ) (c : ℝ) :
    (c : ℂ) • A = c • A := by
  ext i j
  simp [Complex.real_smul]

/-- The same ordered-spectrum bridge for a complex-cast real scalar. -/
theorem eigenvalues₀_of_eq_complex_smul {A B : Matrix ι ι ℂ}
    (hA : A.IsHermitian) (hB : B.IsHermitian) {c : ℝ} (hc : 0 < c)
    (hBA : B = (c : ℂ) • A) (i : Fin (Fintype.card ι)) :
    hB.eigenvalues₀ i = c * hA.eigenvalues₀ i := by
  apply eigenvalues₀_of_eq_real_smul hA hB hc
  simpa only [complex_smul_eq_real_smul] using hBA

omit [Fintype ι] [DecidableEq ι] in
/-- A nonzero complex-cast real scaling preserves the exact Hermiticity condition. -/
theorem isHermitian_complex_smul_iff (A : Matrix ι ι ℂ) {c : ℝ} (hc : c ≠ 0) :
    ((c : ℂ) • A).IsHermitian ↔ A.IsHermitian := by
  rw [complex_smul_eq_real_smul]
  exact isHermitian_real_smul_iff A hc

/-- Positive-gap transport with the complex scalar spelling used by some matrix APIs. -/
theorem gap_pos_iff_of_eq_complex_smul {A B : Matrix ι ι ℂ}
    (hA : A.IsHermitian) (hB : B.IsHermitian) {c : ℝ} (hc : 0 < c)
    (hBA : B = (c : ℂ) • A) (i j : Fin (Fintype.card ι)) :
    0 < hB.eigenvalues₀ i - hB.eigenvalues₀ j ↔
      0 < hA.eigenvalues₀ i - hA.eigenvalues₀ j := by
  apply gap_pos_iff_of_eq_real_smul hA hB hc
  simpa only [complex_smul_eq_real_smul] using hBA

#check eigenvalues₀_of_eq_real_smul
#check gap_pos_iff_of_eq_real_smul
#check isHermitian_complex_smul_iff

/-- The repeated-root control keeps both zero eigenvalues in the scaled polynomial. -/
def repeatedDiagonal : Matrix (Fin 3) (Fin 3) ℂ := diagonal ![2, 0, 0]

theorem repeatedDiagonal_isHermitian : repeatedDiagonal.IsHermitian := by
  apply Matrix.isHermitian_diagonal_iff.mpr
  intro i
  fin_cases i <;> norm_num [IsSelfAdjoint]

theorem repeated_root_scaling_control :
    ((3 : ℝ) • repeatedDiagonal).charpoly =
      Polynomial.X ^ 2 * (Polynomial.X - Polynomial.C (6 : ℂ)) := by
  have h : (3 : ℝ) • repeatedDiagonal = diagonal ![(6 : ℂ), 0, 0] := by
    ext i j
    fin_cases i <;> fin_cases j <;> norm_num [repeatedDiagonal, Matrix.smul_apply]
  rw [h, Matrix.charpoly_diagonal]
  simp only [Fin.prod_univ_succ, Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_succ,
    Matrix.cons_val_fin_one, Fin.prod_univ_zero, mul_one, Polynomial.C_0, sub_zero]
  ring

/-- Every ordered index, including both repeated zero slots, obeys the scaling law. -/
example (i : Fin 3) :
    (isHermitian_real_smul repeatedDiagonal_isHermitian 3).eigenvalues₀ i =
      3 * repeatedDiagonal_isHermitian.eigenvalues₀ i :=
  eigenvalues₀_real_smul repeatedDiagonal_isHermitian (by norm_num) i

/-- Zero scaling destroys information, so nonzero/positive premises are substantive. -/
theorem zero_scaling_control : (0 : ℝ) • repeatedDiagonal = 0 ∧ repeatedDiagonal ≠ 0 := by
  refine ⟨zero_smul _ _, ?_⟩
  intro h
  have hh := congrArg (fun M : Matrix (Fin 3) (Fin 3) ℂ => M 0 0) h
  norm_num [repeatedDiagonal] at hh

/-- Negative scaling need not keep a descending sequence descending. -/
theorem negative_scaling_order_control :
    Antitone (![2, 0, 0] : Fin 3 → ℝ) ∧
      ¬ Antitone (fun i : Fin 3 => (-1 : ℝ) * (![2, 0, 0] : Fin 3 → ℝ) i) := by
  constructor
  · intro i j hij
    fin_cases i <;> fin_cases j <;> simp_all
  · intro h
    have hh := h (show (0 : Fin 3) ≤ 1 by decide)
    norm_num at hh

assert_pure_kernel gap_pos_iff_of_eq_complex_smul
assert_pure_kernel negative_scaling_order_control
assert_pure_kernel repeatedDiagonal_isHermitian
assert_pure_kernel repeated_root_scaling_control
assert_pure_kernel zero_scaling_control
assert_pure_kernel eigenvalues₀_of_eq_real_smul
assert_pure_kernel eigenvalues₀_sub_of_eq_real_smul
assert_pure_kernel gap_pos_iff_of_eq_real_smul
assert_pure_kernel complex_smul_eq_real_smul
assert_pure_kernel eigenvalues₀_of_eq_complex_smul
assert_pure_kernel isHermitian_complex_smul_iff
assert_pure_kernel isHermitian_real_smul
assert_pure_kernel isHermitian_real_smul_iff
assert_pure_kernel charpoly_real_smul_eq
assert_pure_kernel roots_charpoly_real_smul
assert_pure_kernel real_roots_charpoly_real_smul
assert_pure_kernel eigenvalues₀_real_smul

end PhysProof.HermitianPositiveScaling
