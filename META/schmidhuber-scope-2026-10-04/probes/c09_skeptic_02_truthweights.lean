import PhysProof.Foundations.InformationTheory.JointDistribution
/-! Skeptic file 2 for c09 (2026-10-05). NOT library code.
    (T1) the "under truth" expectation in `noise_expected_surprise_pos_under_truth` is positive
         for EVERY weighting once the terms are pointwise positive, so "truth = fair coin"
         plays no role in that theorem;
    (T3) the wrong-direction `klDivD` value is exactly -(log 2)/2 (junk, not +infinity). -/
namespace SchmidhuberScope.C09Skeptic2
open PhysProof.InformationTheory
open Real Finset
open scoped BigOperators

/-- T1. -/
theorem expected_pos_any_weights (q : FinDist Bool) (f : Bool → ℝ) (hf : ∀ o, 0 < f o) :
    0 < ∑ o : Bool, q.prob o * f o := by
  have hs := q.sum_one
  rw [Fintype.sum_bool] at hs ⊢
  have h2 := q.nonneg false
  rcases (q.nonneg true).eq_or_lt with h | h
  · have h1 : q.prob false = 1 := by linarith
    rw [← h, h1]
    have := hf false
    linarith
  · have a : 0 < q.prob true * f true := mul_pos h (hf true)
    have b : 0 ≤ q.prob false * f false := mul_nonneg h2 (hf false).le
    linarith

/-- T3: exact junk value of the wrong direction. -/
theorem kl_wrong_direction_value :
    klDivD (uniformDist Bool) (dirac false) = - Real.log 2 / 2 := by
  unfold klDivD
  rw [Fintype.sum_bool]
  simp only [uniformDist, dirac_prob, Fintype.card_bool]
  norm_num
  have h3 : Real.log (2⁻¹ : ℝ) = - Real.log 2 := Real.log_inv 2
  have h2 : Real.log (1 / 2 : ℝ) = - Real.log 2 := by rw [one_div, Real.log_inv]
  first | (rw [h3]; ring) | (rw [h2]; ring) | (simp [h3]; ring) | linarith
end SchmidhuberScope.C09Skeptic2
#print axioms SchmidhuberScope.C09Skeptic2.expected_pos_any_weights
#print axioms SchmidhuberScope.C09Skeptic2.kl_wrong_direction_value
