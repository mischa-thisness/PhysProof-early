/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Analysis.Polynomial.CauchyBound
import Mathlib.Algebra.Polynomial.Reverse
import Mathlib.Algebra.Polynomial.BigOperators
import Mathlib.Analysis.Complex.Norm
import Mathlib.NumberTheory.Zsqrtd.GaussianInt
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Explicit bounds for complex polynomial roots

Cauchy's theorem and polynomial reversal give both an upper bound for roots and
an explicit positive lower bound for nonzero roots. Reversal automatically removes
any power of `X`, so repeated zero roots need no squarefree decomposition. A uniform
coefficient bound for products of bounded linear factors lets finite spectral
algorithms use dimension and entry bounds without computing a characteristic
polynomial. Gaussian-integer coefficients have a nonzero trailing coefficient of
norm at least one, yielding a purely rational separation bound.

These are analytic correctness lemmas, not a claim that arbitrary complex
coefficients or their roots are computable.
-/

open Polynomial

namespace PhysProof.RationalComplexRootBounds

/-- An explicit majorant for Cauchy's root radius. -/
theorem cauchyBound_le {p : ℂ[X]} {M l : ℝ} (hM : 0 ≤ M) (hl : 0 < l)
    (hc : ∀ k, ‖p.coeff k‖ ≤ M) (hlead : l ≤ ‖p.leadingCoeff‖) :
    (p.cauchyBound : ℝ) ≤ M / l + 1 := by
  let M' : NNReal := ⟨M, hM⟩
  let l' : NNReal := ⟨l, hl.le⟩
  have hs : (Finset.range p.natDegree).sup (fun k => ‖p.coeff k‖₊) ≤ M' := by
    apply Finset.sup_le
    intro k _
    exact hc k
  have hl' : 0 < l' := hl
  have hd : l' ≤ ‖p.leadingCoeff‖₊ := hlead
  have h := add_le_add_right
    ((div_le_div_of_nonneg_right hs (by positivity : 0 ≤ ‖p.leadingCoeff‖₊)).trans
      (div_le_div_of_nonneg_left M'.coe_nonneg hl' hd)) 1
  have hnn : p.cauchyBound ≤ M' / l' + 1 := by
    simpa only [Polynomial.cauchyBound, add_comm] using h
  have h' : (p.cauchyBound : ℝ) ≤ ((M' / l' + 1 : NNReal) : ℝ) := hnn
  simpa [M', l'] using h'

/-- A coefficient bound and a lower bound for the leading coefficient bound all roots. -/
theorem norm_root_lt {p : ℂ[X]} {z : ℂ} {M l : ℝ}
    (hp : p ≠ 0) (hz : p.IsRoot z) (hM : 0 ≤ M) (hl : 0 < l)
    (hc : ∀ k, ‖p.coeff k‖ ≤ M) (hlead : l ≤ ‖p.leadingCoeff‖) :
    ‖z‖ < M / l + 1 := by
  have hz' : ‖z‖ < (p.cauchyBound : ℝ) := hz.norm_lt_cauchyBound hp
  exact hz'.trans_le (cauchyBound_le hM hl hc hlead)

/-- Reversing a polynomial sends a nonzero root to its reciprocal. This remains true
when zero is itself a root, of any multiplicity. -/
theorem isRoot_reverse_inv {p : ℂ[X]} {z : ℂ} (hz : p.IsRoot z) (hne : z ≠ 0) :
    p.reverse.IsRoot z⁻¹ := by
  letI : Invertible z := invertibleOfNonzero hne
  simpa only [Polynomial.IsRoot.def, Polynomial.eval₂_id, invOf_eq_inv] using
    (Polynomial.eval₂_reverse_eq_zero_iff (RingHom.id ℂ) z p).2 hz

/-- An explicit positive separation from zero for every nonzero polynomial root.
The trailing coefficient, rather than the constant coefficient, handles zero roots. -/
theorem nonzero_root_lower_bound {p : ℂ[X]} {z : ℂ} {M l : ℝ}
    (hp : p ≠ 0) (hz : p.IsRoot z) (hne : z ≠ 0)
    (hM : 0 ≤ M) (hl : 0 < l) (hc : ∀ k, ‖p.coeff k‖ ≤ M)
    (htrail : l ≤ ‖p.trailingCoeff‖) :
    1 / (M / l + 1) < ‖z‖ := by
  have hr := norm_root_lt (Polynomial.reverse_eq_zero.not.mpr hp)
    (isRoot_reverse_inv hz hne) hM hl
    (fun k => by simpa only [Polynomial.coeff_reverse] using hc (revAt p.natDegree k))
    (by simpa only [Polynomial.reverse_leadingCoeff] using htrail)
  rw [norm_inv, ← one_div] at hr
  exact (one_div_lt (by positivity : 0 < M / l + 1) (norm_pos_iff.mpr hne)).2 hr

/-- Multiplying by a bounded linear factor scales a uniform coefficient bound by
`1 + R`. The constant coefficient is treated separately to avoid a fictitious `-1` index. -/
theorem coeff_mul_X_sub_C_le {p : ℂ[X]} {z : ℂ} {M R : ℝ}
    (hM : 0 ≤ M) (hp : ∀ k, ‖p.coeff k‖ ≤ M) (hz : ‖z‖ ≤ R)
    (k : ℕ) : ‖(p * (X - C z)).coeff k‖ ≤ M * (1 + R) := by
  cases k with
  | zero =>
    simp only [mul_sub, coeff_sub, coeff_mul_X_zero, coeff_mul_C, zero_sub, norm_neg,
      norm_mul]
    calc
      ‖p.coeff 0‖ * ‖z‖ ≤ M * R := mul_le_mul (hp 0) hz (norm_nonneg _) hM
      _ ≤ M * (1 + R) := by nlinarith
  | succ k =>
    simp only [mul_sub, coeff_sub, coeff_mul_X, coeff_mul_C]
    calc
      ‖p.coeff k - p.coeff (k + 1) * z‖
        ≤ ‖p.coeff k‖ + ‖p.coeff (k + 1) * z‖ := norm_sub_le _ _
      _ ≤ M + M * R := by
        rw [norm_mul]
        exact add_le_add (hp k) (mul_le_mul (hp _) hz (norm_nonneg _) hM)
      _ = M * (1 + R) := by ring

/-- Every coefficient of a product of linear factors with roots in the radius-`R`
disk is bounded by `(1 + R)^degree`. This requires no root isolation or polynomial codec. -/
theorem coeff_prod_X_sub_C_le {ι : Type*} (s : Finset ι) (r : ι → ℂ) {R : ℝ}
    (hR : 0 ≤ R) (hr : ∀ i ∈ s, ‖r i‖ ≤ R) (k : ℕ) :
    ‖(∏ i ∈ s, (X - C (r i))).coeff k‖ ≤ (1 + R) ^ s.card := by
  classical
  induction s using Finset.induction_on generalizing k with
  | empty =>
    by_cases hk : k = 0
    · simp [hk]
    · simp [Polynomial.coeff_one, hk]
  | @insert a s ha ih =>
    rw [Finset.prod_insert ha, Finset.card_insert_of_notMem ha, mul_comm]
    have h := coeff_mul_X_sub_C_le (by positivity : 0 ≤ (1 + R) ^ s.card)
      (fun j => ih (fun i hi => hr i (Finset.mem_insert_of_mem hi)) j)
      (hr a (Finset.mem_insert_self _ _)) k
    simpa only [pow_succ] using h

/-- A nonzero Gaussian integer is at complex distance at least one from zero. -/
theorem one_le_norm_gaussianInt {z : GaussianInt} (hz : z ≠ 0) : 1 ≤ ‖(z : ℂ)‖ := by
  have hn : (1 : ℤ) ≤ Zsqrtd.norm z := (GaussianInt.norm_pos.mpr hz)
  have hn' : (1 : ℝ) ≤ (Zsqrtd.norm z : ℝ) := by exact_mod_cast hn
  rw [GaussianInt.intCast_real_norm, Complex.normSq_eq_norm_sq] at hn'
  nlinarith [norm_nonneg (z : ℂ)]

/-- Gaussian-integer polynomials have an integer-sized nonzero trailing coefficient. -/
theorem one_le_norm_trailingCoeff_map {p : Polynomial GaussianInt} (hp : p ≠ 0) :
    1 ≤ ‖(p.map GaussianInt.toComplex).trailingCoeff‖ := by
  have hm : p.map GaussianInt.toComplex ≠ 0 :=
    (Polynomial.map_ne_zero_iff GaussianInt.toComplex_injective).mpr hp
  have ht := Polynomial.trailingCoeff_nonzero_iff_nonzero.mpr hm
  rw [Polynomial.trailingCoeff, Polynomial.coeff_map] at ht ⊢
  exact one_le_norm_gaussianInt (fun h => ht (by rw [h, map_zero]))

/-- A rational separation bound for nonzero roots of a Gaussian-integer polynomial,
from any nonnegative real upper bound on its complex coefficient norms. -/
theorem gaussianInt_nonzero_root_lower_bound {p : Polynomial GaussianInt} {z : ℂ} {M : ℝ}
    (hp : p ≠ 0) (hz : (p.map GaussianInt.toComplex).IsRoot z) (hne : z ≠ 0)
    (hM : 0 ≤ M) (hc : ∀ k, ‖(p.map GaussianInt.toComplex).coeff k‖ ≤ M) :
    1 / (M + 1) < ‖z‖ := by
  simpa using nonzero_root_lower_bound
    ((Polynomial.map_ne_zero_iff GaussianInt.toComplex_injective).mpr hp) hz hne hM
    (by norm_num : (0 : ℝ) < 1) hc
    (one_le_norm_trailingCoeff_map hp)

#check norm_root_lt
#check nonzero_root_lower_bound
#check coeff_prod_X_sub_C_le
#check gaussianInt_nonzero_root_lower_bound

-- A genuine nonzero root may coexist with an arbitrarily high-multiplicity zero root.
example (m : ℕ) : ((X : ℂ[X]) ^ m * (X - C 2)).IsRoot 2 := by simp
example : ¬ (1 : ℂ) = 0 := by norm_num
example : ‖((⟨3, 4⟩ : GaussianInt) : ℂ)‖ ≤ 7 := by
  exact (Complex.norm_le_abs_re_add_abs_im _).trans (by norm_num)

/-- A zero root really invalidates a positive lower bound unless excluded. -/
theorem zero_root_control : (X : ℂ[X]).IsRoot 0 ∧ ¬ (1 / 2 : ℝ) < ‖(0 : ℂ)‖ := by
  norm_num

/-- The product bound applies to repeated zero roots together with a nonzero root. -/
theorem repeated_zero_coefficient_control (k : ℕ) :
    ‖(∏ i : Fin 3, (X - C (![0, 0, 2] i : ℂ))).coeff k‖ ≤ 27 := by
  have h := coeff_prod_X_sub_C_le Finset.univ (![0, 0, 2] : Fin 3 → ℂ)
    (by norm_num : (0 : ℝ) ≤ 2) (by intro i _; fin_cases i <;> norm_num) k
  norm_num at h ⊢
  exact h

assert_pure_kernel zero_root_control
assert_pure_kernel repeated_zero_coefficient_control
assert_pure_kernel norm_root_lt
assert_pure_kernel isRoot_reverse_inv
assert_pure_kernel nonzero_root_lower_bound
assert_pure_kernel coeff_prod_X_sub_C_le
assert_pure_kernel one_le_norm_gaussianInt
assert_pure_kernel one_le_norm_trailingCoeff_map
assert_pure_kernel gaussianInt_nonzero_root_lower_bound

end PhysProof.RationalComplexRootBounds
