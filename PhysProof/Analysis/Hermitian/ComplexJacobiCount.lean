/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Analysis.Hermitian.CauchyInterlacing
import PhysProof.Util.AssertPureKernel
import Mathlib.Tactic

/-!
# Guarded Jacobi count for complex Hermitian matrices

For a Hermitian matrix `A`, if every leading principal minor of `A - t I`
is nonzero, the sign changes of their real determinants count the eigenvalues
strictly below `t`. Complex entries are allowed. In particular this applies to
Gaussian-integer matrices used by finite spectral decision procedures.

The proof uses the existing complex Cauchy interlacing theorem and telescopes
the parity change of neighboring determinant signs. The guard is essential;
no unguarded Sturm count is asserted.
-/

open Matrix Finset

namespace PhysProof.ComplexJacobiCount

/-- A leading principal block, with its actual matrix entries unchanged. -/
def lead {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) (k : ℕ) (hk : k ≤ n) :
    Matrix (Fin k) (Fin k) ℂ := A.submatrix (Fin.castLE hk) (Fin.castLE hk)

/-- Hermiticity passes to every leading principal block. -/
theorem lead_isHermitian {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (k : ℕ) (hk : k ≤ n) : (lead A k hk).IsHermitian :=
  hA.submatrix _

/-- The real part of the shifted leading determinant. For Hermitian input its
imaginary part vanishes, as `shift_det_eq_prod` proves. The empty minor is one. -/
noncomputable def minor {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) (t : ℝ)
    (k : Fin (n + 1)) : ℝ :=
  ((lead A k (by omega) - (t : ℂ) • 1).det).re

/-- Number of eigenvalues below `t` in a leading block, counted with multiplicity. -/
noncomputable def blockCount {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (k : ℕ) (hk : k ≤ n) (t : ℝ) : ℕ :=
  (univ.filter (fun i => (lead_isHermitian hA k hk).eigenvalues i < t)).card

/-- A finite real product has the sign determined by the number of negative factors. -/
theorem prod_sub_sign {ι : Type*} (s : Finset ι) (f : ι → ℝ) (t : ℝ)
    (hne : ∀ i ∈ s, f i ≠ t) :
    0 < (∏ i ∈ s, (f i - t)) * (-1 : ℝ) ^ (s.filter (fun i => f i < t)).card := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih =>
    have ih' := ih (fun i hi => hne i (mem_insert_of_mem hi))
    have hne' := hne a (mem_insert_self _ _)
    rw [prod_insert ha, filter_insert]
    by_cases hlt : f a < t
    · rw [if_pos hlt, card_insert_of_notMem (fun h => ha (mem_filter.mp h).1), pow_succ]
      have hpos : 0 < -(f a - t) := by linarith
      nlinarith [mul_pos hpos ih']
    · rw [if_neg hlt]
      have hpos : 0 < f a - t := sub_pos.mpr (lt_of_le_of_ne (not_lt.mp hlt) hne'.symm)
      simpa only [mul_assoc] using mul_pos hpos ih'

/-- The shifted determinant is the real product of shifted eigenvalues. -/
theorem shift_det_eq_prod {n : Type*} [Fintype n] [DecidableEq n]
    {A : Matrix n n ℂ} (hA : A.IsHermitian) (t : ℝ) :
    (A - (t : ℂ) • 1).det = ((∏ i, (hA.eigenvalues i - t) : ℝ) : ℂ) := by
  have hchar := congrArg (fun p : Polynomial ℂ => p.eval (t : ℂ)) hA.charpoly_eq
  simp only [Matrix.eval_charpoly, Polynomial.eval_prod, Polynomial.eval_sub,
    Polynomial.eval_X, Polynomial.eval_C] at hchar
  have heq : A - (t : ℂ) • 1 = -(Matrix.scalar n (t : ℂ) - A) := by
    simp [Matrix.scalar, Matrix.smul_one_eq_diagonal, neg_sub]
  rw [heq, Matrix.det_neg, hchar]
  push_cast
  change (-1 : ℂ) ^ (Finset.univ : Finset n).card * _ = _
  rw [← Finset.prod_const, ← Finset.prod_mul_distrib]
  apply Finset.prod_congr rfl
  intro i _
  change (-1 : ℂ) * ((t : ℂ) - (hA.eigenvalues i : ℂ)) =
    (hA.eigenvalues i : ℂ) - (t : ℂ)
  ring

/-- Nonvanishing of a shifted determinant excludes equality with every eigenvalue. -/
theorem eigenvalue_ne_of_minor_ne_zero {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ) (k : Fin (n + 1)) (hk : minor A t k ≠ 0) :
    ∀ i, (lead_isHermitian hA k (by omega)).eigenvalues i ≠ t := by
  rw [minor, shift_det_eq_prod (lead_isHermitian hA k (by omega)), Complex.ofReal_re] at hk
  intro i heq
  exact hk (Finset.prod_eq_zero (Finset.mem_univ i) (sub_eq_zero.mpr heq))

/-- For Hermitian input the real-part guard is equivalent to nonvanishing of the
actual complex determinant; imaginary parts cannot hide a zero real part. -/
theorem minor_eq_zero_iff_det_eq_zero {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ) (k : Fin (n + 1)) :
    minor A t k = 0 ↔ (lead A k (by omega) - (t : ℂ) • 1).det = 0 := by
  rw [minor, shift_det_eq_prod (lead_isHermitian hA k (by omega))]
  simp only [Complex.ofReal_re, Complex.ofReal_eq_zero]

/-- Bad Jacobi thresholds are roots of the corresponding leading-block characteristic
polynomial, allowing a finite polynomial degree bound on all bad thresholds. -/
theorem minor_eq_zero_iff_isRoot_charpoly {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ) (k : Fin (n + 1)) :
    minor A t k = 0 ↔ (lead A k (by omega)).charpoly.IsRoot (t : ℂ) := by
  rw [minor_eq_zero_iff_det_eq_zero hA t k, Polynomial.IsRoot.def, Matrix.eval_charpoly]
  have hmat : Matrix.scalar (Fin k.val) (t : ℂ) - lead A k (by omega) =
      -(lead A k (by omega) - (t : ℂ) • 1) := by
    simp [Matrix.scalar, Matrix.smul_one_eq_diagonal, neg_sub]
  rw [hmat, Matrix.det_neg]
  simp

/-- A nonzero leading minor is positive exactly when the corresponding eigenvalue
count is even. -/
theorem minor_pos_iff_even {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ) (k : Fin (n + 1)) (hk : minor A t k ≠ 0) :
    0 < minor A t k ↔ Even (blockCount hA k (by omega) t) := by
  have hsign := prod_sub_sign Finset.univ
    (lead_isHermitian hA k (by omega)).eigenvalues t
    (fun i _ => eigenvalue_ne_of_minor_ne_zero hA t k hk i)
  have hm : minor A t k = ∏ i, ((lead_isHermitian hA k (by omega)).eigenvalues i - t) := by
    rw [minor, shift_det_eq_prod, Complex.ofReal_re]
  change 0 < _ * (-1 : ℝ) ^ blockCount hA k (by omega) t at hsign
  rw [← hm] at hsign
  rcases Nat.even_or_odd (blockCount hA k (by omega) t) with he | ho
  · rw [he.neg_one_pow, mul_one] at hsign
    exact ⟨fun _ => he, fun _ => hsign⟩
  · rw [ho.neg_one_pow] at hsign
    constructor
    · intro hp; nlinarith
    · intro he; exact (Nat.not_even_iff_odd.mpr ho) he |>.elim

/-- Neighboring leading-block counts differ by zero or one, with no minor guard needed. -/
theorem blockCount_interlace {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ) {k : ℕ} (hk : k + 1 ≤ n) :
    blockCount hA k (by omega) t ≤ blockCount hA (k + 1) hk t ∧
    blockCount hA (k + 1) hk t ≤ blockCount hA k (by omega) t + 1 := by
  exact PhysProof.Hermitian.countLt_interlace (lead_isHermitian hA (k + 1) hk) t

/-- For nonzero real numbers, a negative product detects exactly different signs. -/
theorem mul_neg_iff_sign_ne {a b : ℝ} (ha : a ≠ 0) (hb : b ≠ 0) :
    a * b < 0 ↔ ¬ ((0 < a) ↔ (0 < b)) := by
  rcases lt_or_gt_of_ne ha with ha | ha <;>
    rcases lt_or_gt_of_ne hb with hb | hb <;>
      simp_all [mul_neg_iff, not_lt_of_ge (le_of_lt ha), not_lt_of_ge (le_of_lt hb)]

/-- One guarded determinant sign change equals one increment of the eigenvalue count. -/
theorem count_step {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ) {k : ℕ} (hk : k + 1 ≤ n)
    (h0 : minor A t ⟨k, by omega⟩ ≠ 0) (h1 : minor A t ⟨k + 1, by omega⟩ ≠ 0) :
    blockCount hA (k + 1) hk t = blockCount hA k (by omega) t +
      if minor A t ⟨k, by omega⟩ * minor A t ⟨k + 1, by omega⟩ < 0 then 1 else 0 := by
  classical
  have hp0 := minor_pos_iff_even hA t ⟨k, by omega⟩ h0
  have hp1 := minor_pos_iff_even hA t ⟨k + 1, by omega⟩ h1
  obtain ⟨hle, hle'⟩ := blockCount_interlace hA t hk
  split_ifs with hflag
  · have hsig := (mul_neg_iff_sign_ne h0 h1).mp hflag
    have hne : blockCount hA k (by omega) t ≠ blockCount hA (k + 1) hk t := by
      intro he
      have heven : Even (blockCount hA k (by omega) t) ↔
          Even (blockCount hA (k + 1) hk t) := by rw [he]
      exact hsig (hp0.trans (heven.trans hp1.symm))
    omega
  · have hsig := not_not.mp (mt (mul_neg_iff_sign_ne h0 h1).mpr hflag)
    have hpar := hp0.symm.trans (hsig.trans hp1)
    simp only [Nat.even_iff] at hpar
    omega

/-- Count adjacent sign changes among the first `k + 1` entries of a real sequence. -/
noncomputable def prefixChanges {n : ℕ} (f : Fin (n + 1) → ℝ) (k : ℕ) (hk : k ≤ n) : ℕ := by
  classical
  exact ∑ i : Fin k, if f ⟨i.val, by omega⟩ * f ⟨i.val + 1, by omega⟩ < 0 then 1 else 0

/-- The finite sign-change sum gains exactly its final summand. -/
theorem prefixChanges_succ {n : ℕ} (f : Fin (n + 1) → ℝ) {k : ℕ} (hk : k + 1 ≤ n) :
    prefixChanges f (k + 1) hk = prefixChanges f k (by omega) +
      if f ⟨k, by omega⟩ * f ⟨k + 1, by omega⟩ < 0 then 1 else 0 := by
  classical
  unfold prefixChanges
  rw [Fin.sum_univ_castSucc]
  rfl

/-- The empty leading minor is one, including for an empty matrix. -/
@[simp] theorem minor_zero {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) (t : ℝ) :
    minor A t ⟨0, by omega⟩ = 1 := by simp [minor]

/-- The guarded Jacobi count, in a form that also applies to every initial block. -/
theorem prefixChanges_eq_blockCount {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ)
    (hminors : ∀ j : Fin (n + 1), j.val ≠ 0 → minor A t j ≠ 0) :
    ∀ (k : ℕ) (hk : k ≤ n), prefixChanges (minor A t) k hk = blockCount hA k hk t := by
  classical
  intro k
  induction k with
  | zero => intro hk; simp [prefixChanges, blockCount]
  | succ k ih =>
    intro hk
    rw [prefixChanges_succ, ih]
    symm
    apply count_step hA t hk
    · by_cases hzero : k = 0
      · subst k; simp [minor]
      · exact hminors ⟨k, by omega⟩ hzero
    · exact hminors ⟨k + 1, by omega⟩ (Nat.succ_ne_zero k)

/-- For any complex Hermitian matrix, guarded leading-minor sign changes count
its eigenvalues below a real threshold, with their full multiplicities. -/
theorem count_eq_card_eigenvalues_lt {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ)
    (hminors : ∀ j : Fin (n + 1), j.val ≠ 0 → minor A t j ≠ 0) :
    prefixChanges (minor A t) n le_rfl = (univ.filter (fun i => hA.eigenvalues i < t)).card := by
  have h := prefixChanges_eq_blockCount hA t hminors n le_rfl
  exact h

/-- The same count with the descending eigenvalue indexing used by finite-volume gaps. -/
theorem count_eq_card_eigenvalues₀_lt {n : ℕ} {A : Matrix (Fin n) (Fin n) ℂ}
    (hA : A.IsHermitian) (t : ℝ)
    (hminors : ∀ j : Fin (n + 1), j.val ≠ 0 → minor A t j ≠ 0) :
    prefixChanges (minor A t) n le_rfl =
      (univ.filter (fun i => hA.eigenvalues₀ i < t)).card := by
  classical
  rw [count_eq_card_eigenvalues_lt hA t hminors]
  let e : Fin (Fintype.card (Fin n)) ≃ Fin n := Fintype.equivOfCardEq (Fintype.card_fin _)
  have h := Equiv.sum_comp e.symm (fun i => if hA.eigenvalues₀ i < t then (1 : ℕ) else 0)
  simp only [Finset.sum_boole, Nat.cast_id] at h
  convert h using 1
  rfl

/-- A Hermitian matrix whose off-diagonal entries are genuinely non-real. -/
def imaginaryCoupling : Matrix (Fin 2) (Fin 2) ℂ := !![0, Complex.I; -Complex.I, 0]

/-- The complex-coupling control satisfies Hermiticity. -/
theorem imaginaryCoupling_isHermitian : imaginaryCoupling.IsHermitian := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [imaginaryCoupling, Matrix.conjTranspose_apply]

/-- At threshold one-half, all three leading minors of the complex control are nonzero. -/
theorem imaginaryCoupling_minor_values (k : Fin 3) :
    minor imaginaryCoupling (1 / 2) k = ![1, -(1 / 2), -(3 / 4)] k := by
  fin_cases k
  · simp [minor]
  · norm_num [minor, lead, imaginaryCoupling, Matrix.submatrix]
  · change ((imaginaryCoupling - ((1 / 2 : ℝ) : ℂ) • 1).det).re = -(3 / 4)
    rw [Matrix.det_fin_two]
    norm_num [imaginaryCoupling, Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply]

/-- The guarded count sees exactly one eigenvalue below one-half for the complex control. -/
theorem imaginaryCoupling_count_one :
    (univ.filter (fun i =>
      imaginaryCoupling_isHermitian.eigenvalues i < (1 / 2 : ℝ))).card = 1 := by
  have hg : ∀ j : Fin 3, j.val ≠ 0 → minor imaginaryCoupling (1 / 2) j ≠ 0 := by
    intro j _
    rw [imaginaryCoupling_minor_values]
    fin_cases j <;> norm_num
  rw [← count_eq_card_eigenvalues_lt imaginaryCoupling_isHermitian (1 / 2) hg]
  simp only [prefixChanges, Fin.sum_univ_two, imaginaryCoupling_minor_values]
  norm_num

/-- The same matrix fails the leading-minor guard at zero; that threshold must be skipped. -/
theorem imaginaryCoupling_zero_threshold_guard_fails :
    minor imaginaryCoupling 0 ⟨1, by decide⟩ = 0 := by
  simp [minor, lead, imaginaryCoupling, Matrix.submatrix]

/-- A repeated eigenvalue is counted twice, not collapsed to a single distinct root. -/
theorem zero_matrix_count_two :
    (univ.filter (fun i =>
      (show (0 : Matrix (Fin 2) (Fin 2) ℂ).IsHermitian from Matrix.isHermitian_zero).eigenvalues i <
        (1 : ℝ))).card = 2 := by
  have hm : ∀ k : Fin 3, minor (0 : Matrix (Fin 2) (Fin 2) ℂ) 1 k = ![1, -1, 1] k := by
    intro k
    fin_cases k
    · simp [minor]
    · norm_num [minor, lead, Matrix.submatrix]
    · change ((0 - (1 : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ)).det).re = 1
      rw [Matrix.det_fin_two]
      norm_num [Matrix.sub_apply, Matrix.smul_apply, Matrix.one_apply]
  have hg : ∀ j : Fin 3, j.val ≠ 0 → minor (0 : Matrix (Fin 2) (Fin 2) ℂ) 1 j ≠ 0 := by
    intro j _
    rw [hm]
    fin_cases j <;> norm_num
  rw [← count_eq_card_eigenvalues_lt Matrix.isHermitian_zero 1 hg]
  simp only [prefixChanges, Fin.sum_univ_two, hm]
  norm_num

assert_pure_kernel imaginaryCoupling_isHermitian
assert_pure_kernel imaginaryCoupling_minor_values
assert_pure_kernel imaginaryCoupling_count_one
assert_pure_kernel imaginaryCoupling_zero_threshold_guard_fails
assert_pure_kernel zero_matrix_count_two

#check shift_det_eq_prod
#check count_eq_card_eigenvalues_lt
assert_pure_kernel minor_eq_zero_iff_det_eq_zero
assert_pure_kernel minor_eq_zero_iff_isRoot_charpoly
assert_pure_kernel shift_det_eq_prod
assert_pure_kernel minor_pos_iff_even
assert_pure_kernel count_step
assert_pure_kernel count_eq_card_eigenvalues_lt
assert_pure_kernel count_eq_card_eigenvalues₀_lt

end PhysProof.ComplexJacobiCount
