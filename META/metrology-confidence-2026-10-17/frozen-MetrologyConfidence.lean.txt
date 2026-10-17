/- @dashboard
id: metrology_confidence
label: Finite-trial confidence sets with calibration tolerance
domain: information_theory
phase: 10
difficulty: medium
blocks: metrology_confidence_bridge
blockedBy: finite_metrology_estimator
desc: Derives a finite-sample coverage bound from normalized independent trial weights and count moments, allowing a stated calibration tolerance.
relevance: A local variance or sensitivity is not a finite-sample confidence guarantee.
ref: Okamoto et al. (2008), equations 1-5; finite-sample extension derived here
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
Counts from independent trials give a confidence set for the phase. A declared
calibration tolerance widens the set. The coverage bound is conservative and
finite, and needs no Gaussian approximation. Repeating the same random bit does
not satisfy the independent-trial guarantee.
confidence: 94
breaks: Independence, the event law and a calibration-error bound are supplied model assumptions; they are not measured apparatus guarantees.
-/

import PhysProof.Physics.Quantum.FiniteMetrologyEstimator

/-!
The finite product law is the predecessor's actual recursive trial distribution.
The confidence procedure (nominal curve, domain, radius and tolerance) is fixed
before the data. Its coverage is derived from the count's second moment, not
assumed. It may be empty for some outcomes and may contain multiple phases.
The paper gives local error propagation; it does not state this coverage result.
-/
set_option autoImplicit false
set_option linter.style.longLine false
noncomputable section
namespace PhysProof.MetrologyConfidence
open PhysProof.MetrologySensitivity PhysProof.FiniteMetrologyEstimator
open scoped BigOperators

def frequency (n : ℕ) (s : Sample n) : ℝ := count n s / n

def eventMass (p : ℝ) (n : ℕ) (E : Sample n → Prop) : ℝ := by
  classical
  exact ∑ s : Sample n, weight p n s * (if E s then 1 else 0)

theorem eventMass_nonneg (p : ℝ) (n : ℕ) (E : Sample n → Prop)
    (hp : 0 ≤ p) (hp1 : p ≤ 1) : 0 ≤ eventMass p n E := by
  classical
  apply Finset.sum_nonneg
  intro s _
  exact mul_nonneg (weight_nonneg p hp hp1 n s) (by split_ifs <;> norm_num)

theorem eventMass_mono (p : ℝ) (n : ℕ) (E F : Sample n → Prop)
    (hp : 0 ≤ p) (hp1 : p ≤ 1) (h : ∀ s, E s → F s) :
    eventMass p n E ≤ eventMass p n F := by
  classical
  apply Finset.sum_le_sum
  intro s _
  apply mul_le_mul_of_nonneg_left _ (weight_nonneg p hp hp1 n s)
  by_cases he : E s
  · simp [he, h s he]
  · simp only [if_neg he]
    split_ifs <;> norm_num

theorem eventMass_complement (p : ℝ) (n : ℕ) (E : Sample n → Prop) :
    eventMass p n E + eventMass p n (fun s => ¬ E s) = 1 := by
  classical
  unfold eventMass
  rw [← Finset.sum_add_distrib]
  calc
    _ = ∑ s : Sample n, weight p n s := by
      apply Finset.sum_congr rfl
      intro s _
      by_cases h : E s <;> simp [h]
    _ = 1 := weight_sum p n

theorem frequency_mse (p : ℝ) (n : ℕ) (hn : 0 < n) :
    meanSquareError p n (frequency n) p = p*(1-p)/n := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast Nat.ne_of_gt hn
  have h : frequency n = (fun s => (1/(n : ℝ))*count n s + 0) := by
    funext s
    simp [frequency, div_eq_mul_inv, mul_comm]
  rw [h, affine_count_mse]
  field_simp
  ring

/-- A finite Chebyshev bound proved directly from the finite trial sum. -/
theorem finite_tail_bound (p eps : ℝ) (n : ℕ) (hn : 0 < n)
    (hp : 0 ≤ p) (hp1 : p ≤ 1) (heps : 0 < eps) :
    eventMass p n (fun s => eps < |frequency n s-p|) ≤ 1/(4*n*eps^2) := by
  classical
  have heps2 : 0 < eps^2 := sq_pos_of_pos heps
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  have hpoint (s : Sample n) :
      eps^2 * (if eps < |frequency n s-p| then (1 : ℝ) else 0) ≤
        (frequency n s-p)^2 := by
    by_cases h : eps < |frequency n s-p|
    · simp only [if_pos h, mul_one]
      have hprod := mul_nonneg (sub_nonneg.mpr h.le)
        (add_nonneg (abs_nonneg (frequency n s-p)) heps.le)
      nlinarith [sq_abs (frequency n s-p)]
    · simp only [if_neg h, mul_zero]
      exact sq_nonneg _
  have hsum : eps^2 * eventMass p n (fun s => eps < |frequency n s-p|) ≤
      meanSquareError p n (frequency n) p := by
    unfold eventMass meanSquareError average
    rw [Finset.mul_sum]
    apply Finset.sum_le_sum
    intro s _
    calc
      _ = weight p n s * (eps^2 * (if eps < |frequency n s-p| then 1 else 0)) := by ring
      _ ≤ weight p n s * (frequency n s-p)^2 :=
        mul_le_mul_of_nonneg_left (hpoint s) (weight_nonneg p hp hp1 n s)
  rw [frequency_mse p n hn] at hsum
  have hvar : p*(1-p) ≤ (1/4 : ℝ) := by nlinarith [sq_nonneg (p-1/2)]
  apply (le_div_iff₀ (show 0 < 4*(n : ℝ)*eps^2 by positivity)).2
  have hv := (le_div_iff₀ hn').1 hsum
  nlinarith

def confidenceSet (q : ℝ → ℝ) (domain : Set ℝ) (n : ℕ)
    (eps delta : ℝ) (s : Sample n) : Set ℝ :=
  {theta | theta ∈ domain ∧ |q theta-frequency n s| ≤ eps+delta}

/-- Coverage for a fixed nominal calibration and an explicit absolute probability error. -/
theorem calibrated_coverage (p truth eps delta : ℝ) (q : ℝ → ℝ)
    (domain : Set ℝ) (n : ℕ) (hn : 0 < n) (hp : 0 ≤ p) (hp1 : p ≤ 1)
    (heps : 0 < eps) (htruth : truth ∈ domain) (hcal : |p - q truth| ≤ delta) :
    1-1/(4*n*eps^2) ≤ eventMass p n
      (fun s => truth ∈ confidenceSet q domain n eps delta s) := by
  have hsub (s : Sample n) (hs : ¬ eps < |frequency n s-p|) :
      truth ∈ confidenceSet q domain n eps delta s := by
    refine ⟨htruth, ?_⟩
    have hf : |frequency n s-p| ≤ eps := le_of_not_gt hs
    have ht := abs_sub_le (q truth) p (frequency n s)
    have hc : |q truth-p| ≤ delta := by simpa only [abs_sub_comm] using hcal
    have hf' : |p-frequency n s| ≤ eps := by simpa only [abs_sub_comm] using hf
    linarith
  have hm := eventMass_mono p n (fun s => ¬ eps < |frequency n s-p|)
    (fun s => truth ∈ confidenceSet q domain n eps delta s) hp hp1 hsub
  have hc := eventMass_complement p n (fun s => eps < |frequency n s-p|)
  have hb := finite_tail_bound p eps n hn hp hp1 heps
  linarith

theorem aliases_share_membership (q : ℝ → ℝ) (a b : ℝ) (n : ℕ)
    (eps delta : ℝ) (s : Sample n) (h : q a = q b) :
    a ∈ confidenceSet q Set.univ n eps delta s ↔
      b ∈ confidenceSet q Set.univ n eps delta s := by
  simp [confidenceSet, h]

theorem weight_pos (p : ℝ) (hp : 0 < p) (hp1 : p < 1) :
    ∀ (n : ℕ) (s : Sample n), 0 < weight p n s := by
  intro n
  induction n with
  | zero => intro s; norm_num [weight]
  | succ n ih =>
    intro s
    apply mul_pos _ (ih s.2)
    cases s.1 <;> simp [bitWeight] <;> linarith

/-- An explicit non-independent law: one fair bit copied 500 times always misses radius 0.1. -/
theorem copied_bit_confidence_failure :
    (∑ b : Bool, bitWeight (1/2) b *
      (if |frequency 500 (constantSample 500 b)-(1/2 : ℝ)| ≤ 1/10 then (1 : ℝ) else 0)) = 0 := by
  norm_num [frequency, count_constant, bitWeight]

/-- Omitting a real calibration discrepancy can exclude the truth on an attained outcome. -/
theorem wrong_calibration_control :
    (0 : ℝ) ∉ confidenceSet (fun _ => 0) Set.univ 10 (1/10) 0 (constantSample 10 true) ∧
      weight 1 10 (constantSample 10 true) = 1 := by
  constructor
  · norm_num [confidenceSet, frequency, count_constant]
  · norm_num [weight, constantSample, bitWeight]

#check calibrated_coverage
#check copied_bit_confidence_failure
assert_pure_kernel eventMass_nonneg
assert_pure_kernel eventMass_mono
assert_pure_kernel eventMass_complement
assert_pure_kernel frequency_mse
assert_pure_kernel finite_tail_bound
assert_pure_kernel calibrated_coverage
assert_pure_kernel aliases_share_membership
assert_pure_kernel weight_pos
assert_pure_kernel copied_bit_confidence_failure
assert_pure_kernel wrong_calibration_control
end PhysProof.MetrologyConfidence
