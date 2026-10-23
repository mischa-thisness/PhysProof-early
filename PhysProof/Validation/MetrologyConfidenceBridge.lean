/- @dashboard
id: metrology_confidence_bridge
label: Calibrated finite-trial phase confidence and branch restriction
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: metrology_confidence
desc: Specializes finite-sample coverage to the loss-channel fringe and proves its inverse on an explicit phase branch, with populated sample and alias controls.
relevance: Confidence coverage, calibration and global identifiability are different claims.
ref: Okamoto et al. (2008), equations 1-5; finite-sample extension derived here
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
For 500 independent trials the conservative confidence procedure covers the
true phase with probability at least 95 percent, if the supplied calibration
error is at most 0.01 in event probability. The curve has an inverse only on a
stated phase branch. This is a model prediction, not a reported measurement.
confidence: 94
breaks: The detector registration and calibration tolerance are synthetic; apparatus errors, independence and the phase branch must be established separately.
-/

import PhysProof.Physics.Quantum.MetrologyConfidence
import PhysProof.Validation.MetrologyEstimatorBridge
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse

/-!
Preserves all earlier data and uncertainties. The nominal fringe uses the
predecessor's intrinsic efficiency 3/4 and visibility 41/50, synthetic detector
registration 1/2 and zero false positives. Calibration tolerance 1/100 is a
synthetic absolute probability tolerance, not the paper's visibility uncertainty.
The result needs an externally justified bound relating the actual event law
to that nominal curve. A confidence set need not be a singleton or nonempty on
every sample. A restricted branch resolves this curve's aliases, not unknown
apparatus phases or other nuisance parameters.
-/
set_option autoImplicit false
set_option linter.style.longLine false
noncomputable section
namespace PhysProof.MetrologyConfidenceBridge
open PhysProof.MetrologySensitivity PhysProof.FiniteMetrologyEstimator
open PhysProof.MetrologyConfidence PhysProof.MetrologyEstimatorBridge

def phaseBranch : Set ℝ := Set.Icc (-Real.pi/8) (Real.pi/8)
def inversePhase (q : ℝ) : ℝ := Real.arcsin ((q-3/16)/(123/800))/4

theorem nominal_fringe (phi : ℝ) :
    detectorProbability phi = 3/16+(123/800)*Real.sin (4*phi) := by
  unfold detectorProbability PhysProof.MetrologyDetectionChannel.observedProbability
    PhysProof.MetrologyDetectionChannel.clickProbability
    PhysProof.MetrologyDetectionChannel.responseGain eventProbability
  ring

theorem branch_angle (phi : ℝ) (h : phi ∈ phaseBranch) :
    -(Real.pi/2) ≤ 4*phi ∧ 4*phi ≤ Real.pi/2 := by
  rcases h with ⟨hl, hu⟩
  constructor <;> linarith

theorem branch_inverse (phi : ℝ) (h : phi ∈ phaseBranch) :
    inversePhase (detectorProbability phi) = phi := by
  unfold inversePhase
  rw [nominal_fringe]
  have hr : ((3/16+(123/800)*Real.sin (4*phi)-3/16)/(123/800)) =
      Real.sin (4*phi) := by ring
  rw [hr, Real.arcsin_sin (branch_angle phi h).1 (branch_angle phi h).2]
  ring

theorem branch_identifiable : Set.InjOn detectorProbability phaseBranch := by
  intro a ha b hb hab
  have h := congrArg inversePhase hab
  simpa only [branch_inverse a ha, branch_inverse b hb] using h

/-- 95 percent lower coverage under the stated, fixed probability calibration tolerance. -/
theorem coverage_500 (p truth : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1)
    (htruth : truth ∈ phaseBranch) (hcal : |p - detectorProbability truth| ≤ 1 / 100) :
    (19/20 : ℝ) ≤ eventMass p 500
      (fun s => truth ∈ confidenceSet detectorProbability phaseBranch 500 (1/10) (1/100) s) := by
  have h := calibrated_coverage p truth (1/10) (1/100) detectorProbability phaseBranch 500
    (by norm_num) hp hp1 (by norm_num) htruth hcal
  norm_num at h ⊢
  exact h

theorem exact_model_coverage_500 (truth : ℝ) (htruth : truth ∈ phaseBranch) :
    (19/20 : ℝ) ≤ eventMass (detectorProbability truth) 500
      (fun s => truth ∈ confidenceSet detectorProbability phaseBranch 500 (1/10) (1/100) s) :=
  coverage_500 _ _ (probability_regular truth).1.le (probability_regular truth).2.le
    htruth (by norm_num)

def sample16 : Sample 16 := (true, (true, (true, constantSample 13 false)))

theorem sample16_frequency : frequency 16 sample16 = 3/16 := by
  change (1+(1+(1+count 13 (constantSample 13 false))))/16 = 3/16
  rw [count_constant]
  norm_num

theorem sample16_positive : 0 < weight (detectorProbability 0) 16 sample16 :=
  weight_pos _ (probability_regular 0).1 (probability_regular 0).2 16 sample16

theorem populated_confidence_set :
    (0 : ℝ) ∈ confidenceSet detectorProbability phaseBranch 16 (1/10) (1/100) sample16 ∧
      Real.pi/8 ∉ confidenceSet detectorProbability phaseBranch 16 (1/10) (1/100) sample16 := by
  constructor
  · refine ⟨⟨by linarith [Real.pi_pos],
      by linarith [Real.pi_pos]⟩, ?_⟩
    rw [central_calibration.1, sample16_frequency]
    norm_num
  · intro h
    have hh := h.2
    rw [nominal_fringe, sample16_frequency] at hh
    have heq : 4*(Real.pi/8) = Real.pi/2 := by ring
    rw [heq, Real.sin_pi_div_two] at hh
    norm_num at hh

/-- Without a branch restriction every sample treats these two phases identically. -/
theorem unrestricted_alias (n : ℕ) (eps delta : ℝ) (s : Sample n) :
    (0 : ℝ) ∈ confidenceSet detectorProbability Set.univ n eps delta s ↔
      Real.pi/2 ∈ confidenceSet detectorProbability Set.univ n eps delta s :=
  aliases_share_membership _ _ _ _ _ _ _ aliased_probability.symm

theorem alias_outside_branch : Real.pi/2 ∉ phaseBranch := by
  intro h
  have hh := h.2
  linarith [Real.pi_pos]

/-- Derived finite-trial branch inversion and nominal loss-channel fringe law. -/
theorem metrology_branch_inversion_matches_derived (phi : ℝ) (h : phi ∈ phaseBranch) :
    inversePhase (detectorProbability phi) = phi ∧
      detectorProbability phi = 3/16 + (123/800) * Real.sin (4 * phi) :=
  ⟨branch_inverse phi h, nominal_fringe phi⟩

/-- Derived 500-trial calibrated confidence coverage lower bound on the identifiable branch. -/
theorem metrology_coverage_500_matches_derived (truth : ℝ) (htruth : truth ∈ phaseBranch) :
    (19/20 : ℝ) ≤ eventMass (detectorProbability truth) 500
      (fun s => truth ∈ confidenceSet detectorProbability phaseBranch 500 (1/10) (1/100) s) :=
  exact_model_coverage_500 truth htruth

/-- Derived 16-trial populated confidence-set discrimination between phase 0 and π/8. -/
theorem met_conf_w6_populated_confidence_discrimination_matches_derived :
    (0 : ℝ) ∈ confidenceSet detectorProbability phaseBranch 16 (1/10) (1/100) sample16 ∧
      Real.pi/8 ∉ confidenceSet detectorProbability phaseBranch 16 (1/10) (1/100) sample16 ∧
      0 < weight (detectorProbability 0) 16 sample16 :=
  ⟨populated_confidence_set.1, populated_confidence_set.2, sample16_positive⟩

/-- Derived unrestricted alias membership equivalence between 0 and π/2 with branch exclusion. -/
theorem met_conf_w6_unrestricted_alias_equivalence_matches_derived
    (n : ℕ) (eps delta : ℝ) (s : Sample n) :
    ((0 : ℝ) ∈ confidenceSet detectorProbability Set.univ n eps delta s ↔
      Real.pi/2 ∈ confidenceSet detectorProbability Set.univ n eps delta s) ∧
      Real.pi/2 ∉ phaseBranch :=
  ⟨unrestricted_alias n eps delta s, alias_outside_branch⟩

/-- Derived branch injectivity, central inverse zero, and exact nominal fringe extrema on [-π/8, π/8]. -/
theorem met_conf_s987_branch_injectivity_and_fringe_endpoints_matches_derived :
    Set.InjOn detectorProbability phaseBranch ∧
    inversePhase (3 / 16) = 0 ∧
    detectorProbability (-Real.pi / 8) = 27 / 800 ∧
    detectorProbability (Real.pi / 8) = 273 / 800 := by
  refine ⟨branch_identifiable, by norm_num [inversePhase], ?_, ?_⟩
  · rw [nominal_fringe, show 4 * (-Real.pi / 8) = -(Real.pi / 2) by ring,
      Real.sin_neg, Real.sin_pi_div_two]
    norm_num
  · rw [nominal_fringe, show 4 * (Real.pi / 8) = Real.pi / 2 by ring,
      Real.sin_pi_div_two]
    norm_num

/-- Derived 500-trial calibrated coverage under 0.01 probability tolerance and 16-trial exact central frequency match. -/
theorem met_conf_s987_calibrated_500_tolerance_and_sample16_matches_derived
    (p truth : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1)
    (htruth : truth ∈ phaseBranch) (hcal : |p - detectorProbability truth| ≤ 1 / 100) :
    (19 / 20 : ℝ) ≤ eventMass p 500
      (fun s => truth ∈ confidenceSet detectorProbability phaseBranch 500 (1 / 10) (1 / 100) s) ∧
    frequency 16 sample16 = 3 / 16 ∧
    frequency 16 sample16 = detectorProbability 0 :=
  ⟨coverage_500 p truth hp hp1 htruth hcal, sample16_frequency,
    sample16_frequency.trans central_calibration.1.symm⟩

/-- Derived branch-endpoint membership, exact phase-branch inversion at fringe extrema, and total fringe probability span on [-π/8, π/8]. -/
theorem met_conf_s991_branch_endpoint_inversion_and_fringe_span_matches_derived :
    (-Real.pi / 8) ∈ phaseBranch ∧
    (Real.pi / 8) ∈ phaseBranch ∧
    inversePhase (27 / 800) = -Real.pi / 8 ∧
    inversePhase (273 / 800) = Real.pi / 8 ∧
    detectorProbability (Real.pi / 8) - detectorProbability (-Real.pi / 8) = 123 / 400 := by
  have hneg : (-Real.pi / 8) ∈ phaseBranch := by
    constructor <;> dsimp [phaseBranch] <;> linarith [Real.pi_pos]
  have hpos : (Real.pi / 8) ∈ phaseBranch := by
    constructor <;> dsimp [phaseBranch] <;> linarith [Real.pi_pos]
  have hend := met_conf_s987_branch_injectivity_and_fringe_endpoints_matches_derived
  refine ⟨hneg, hpos, ?_, ?_, ?_⟩
  · rw [← hend.2.2.1]
    exact branch_inverse (-Real.pi / 8) hneg
  · rw [← hend.2.2.2]
    exact branch_inverse (Real.pi / 8) hpos
  · rw [hend.2.2.2, hend.2.2.1]
    norm_num

/-- Derived central branch membership, 500-trial exact central confidence coverage, empirical frequency tail bound, and 16-trial central frequency MSE. -/
theorem met_conf_s991_central_coverage_500_and_tail_bound_matches_derived :
    (0 : ℝ) ∈ phaseBranch ∧
    (19 / 20 : ℝ) ≤ eventMass (3 / 16) 500
      (fun s => (0 : ℝ) ∈ confidenceSet detectorProbability phaseBranch 500 (1 / 10) (1 / 100) s) ∧
    eventMass (detectorProbability 0) 500
      (fun s => (1 / 10 : ℝ) < |frequency 500 s - detectorProbability 0|) ≤ 1 / 20 ∧
    meanSquareError (detectorProbability 0) 16 (frequency 16) (detectorProbability 0) = 39 / 4096 := by
  have h0 : (0 : ℝ) ∈ phaseBranch := by
    constructor <;> dsimp [phaseBranch] <;> linarith [Real.pi_pos]
  have hp0 : 0 ≤ detectorProbability 0 := by rw [central_calibration.1]; norm_num
  have hp1 : detectorProbability 0 ≤ 1 := by rw [central_calibration.1]; norm_num
  refine ⟨h0, ?_, ?_, ?_⟩
  · simpa only [central_calibration.1] using exact_model_coverage_500 0 h0
  · have htail := finite_tail_bound (detectorProbability 0) (1 / 10) 500 (by norm_num) hp0 hp1 (by norm_num)
    linarith [htail]
  · rw [frequency_mse (detectorProbability 0) 16 (by norm_num), central_calibration.1]
    norm_num

/-- Derived 16-trial all-no-click sample probability (`(13/16)^16`), empirical frequency (`0`), event-mass complement identity at 500 trials, and wrong-calibration exclusion control. -/
theorem met_conf_s995_all_false_sample16_weight_and_complement_matches_derived :
    weight (detectorProbability 0) 16 (constantSample 16 false) = (13 / 16 : ℝ) ^ 16 ∧
    frequency 16 (constantSample 16 false) = 0 ∧
    (∀ E : Sample 500 → Prop,
      eventMass (detectorProbability 0) 500 E +
        eventMass (detectorProbability 0) 500 (fun s => ¬ E s) = 1) ∧
    (0 : ℝ) ∉ confidenceSet (fun _ => 0) Set.univ 10 (1 / 10) 0
      (constantSample 10 true) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_,
          fun E => eventMass_complement (detectorProbability 0) 500 E,
          wrong_calibration_control.1,
          nagataVisibilityTest_consistent⟩
  · rw [central_calibration.1]
    norm_num [weight, constantSample, bitWeight]
  · simp [frequency, count_constant]

/-- Derived 1000-trial 97.5% (`39/40`) finite-sample Chebyshev confidence coverage across `phaseBranch` and exact phase-branch inversion at `φ = π/24` (`detectorProbability (π/24) = 423/1600`). -/
theorem met_conf_s995_thousand_trial_coverage_and_midpoint_fringe_matches_derived :
    (∀ truth ∈ phaseBranch,
      (39 / 40 : ℝ) ≤ eventMass (detectorProbability truth) 1000
        (fun s => truth ∈ confidenceSet detectorProbability phaseBranch 1000 (1 / 10) (1 / 100) s)) ∧
    (Real.pi / 24) ∈ phaseBranch ∧
    detectorProbability (Real.pi / 24) = 423 / 1600 ∧
    inversePhase (423 / 1600) = Real.pi / 24 ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hpi24 : (Real.pi / 24) ∈ phaseBranch := by
    constructor <;> dsimp [phaseBranch] <;> linarith [Real.pi_pos]
  have hp_pi24 : detectorProbability (Real.pi / 24) = 423 / 1600 := by
    rw [nominal_fringe (Real.pi / 24),
        show 4 * (Real.pi / 24) = Real.pi / 6 by ring,
        Real.sin_pi_div_six]
    norm_num
  refine ⟨?_, hpi24, hp_pi24, ?_, nagataSensitivityTest_consistent⟩
  · intro truth htruth
    have hcov := calibrated_coverage (detectorProbability truth) truth
      (1 / 10) (1 / 100) detectorProbability phaseBranch 1000 (by norm_num)
      (probability_regular truth).1.le (probability_regular truth).2.le
      (by norm_num) htruth (by norm_num)
    linarith
  · rw [← hp_pi24]
    exact branch_inverse (Real.pi / 24) hpi24

/-- Derived negative half-peak (`φ = -π/24`) branch inversion (`detectorProbability (-π/24) = 177/1600`, `inversePhase (177/1600) = -π/24`), `sample16` confidence inclusion of `-π/24`, and `sample16` confidence exclusion of the dark trough `-π/8`. -/
theorem met_conf_s999_negative_midpoint_branch_inversion_and_sample16_exclusion_matches_derived :
    (-Real.pi / 24) ∈ phaseBranch ∧
    detectorProbability (-Real.pi / 24) = 177 / 1600 ∧
    inversePhase (177 / 1600) = -Real.pi / 24 ∧
    (-Real.pi / 24) ∈ confidenceSet detectorProbability phaseBranch 16 (1 / 10) (1 / 100) sample16 ∧
    (-Real.pi / 8) ∉ confidenceSet detectorProbability phaseBranch 16 (1 / 10) (1 / 100) sample16 ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hneg24 : (-Real.pi / 24) ∈ phaseBranch := by
    constructor <;> dsimp [phaseBranch] <;> linarith [Real.pi_pos]
  have hp_neg24 : detectorProbability (-Real.pi / 24) = 177 / 1600 := by
    rw [nominal_fringe (-Real.pi / 24),
        show 4 * (-Real.pi / 24) = -(Real.pi / 6) by ring,
        Real.sin_neg, Real.sin_pi_div_six]
    norm_num
  refine ⟨hneg24, hp_neg24, ?_, ?_, ?_, nagataVisibilityTest_consistent⟩
  · rw [← hp_neg24]
    exact branch_inverse (-Real.pi / 24) hneg24
  · refine ⟨hneg24, ?_⟩
    rw [hp_neg24, sample16_frequency]
    norm_num
  · intro h
    have hh := h.2
    rw [met_conf_s987_branch_injectivity_and_fringe_endpoints_matches_derived.2.2.1,
        sample16_frequency] at hh
    norm_num at hh

/-- Derived exact 16-trial binomial weight `(3/16)^3 * (13/16)^13` of `sample16` at central calibration, 500-trial central empirical-frequency MSE (`39/128000`), non-independent copied-bit zero-coverage control, and Nagata sensitivity consistency. -/
theorem met_conf_s999_sample16_exact_weight_and_copied_bit_control_matches_derived :
    weight (detectorProbability 0) 16 sample16 = (3 / 16 : ℝ) ^ 3 * (13 / 16 : ℝ) ^ 13 ∧
    meanSquareError (detectorProbability 0) 500 (frequency 500) (detectorProbability 0) = 39 / 128000 ∧
    (∑ b : Bool, bitWeight (1 / 2) b *
      (if |frequency 500 (constantSample 500 b) - (1 / 2 : ℝ)| ≤ 1 / 10 then (1 : ℝ) else 0)) = 0 ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, copied_bit_confidence_failure, nagataSensitivityTest_consistent⟩
  · rw [central_calibration.1]
    norm_num [sample16, weight, constantSample, bitWeight]
  · rw [frequency_mse (detectorProbability 0) 500 (by norm_num), central_calibration.1]
    norm_num

/-- Derived antisymmetry of `inversePhase` across the quadrature click probability `3/16` (`inversePhase (3/8 - q) = -inversePhase q`), 2000-trial 98.75% (`79/80 ∈ [0.98, 0.99]`) Chebyshev confidence coverage across `phaseBranch`, and Nagata sensitivity consistency. -/
theorem met_conf_s1003_inverse_phase_odd_symmetry_and_two_thousand_trial_coverage_matches_derived :
    (∀ q : ℝ, inversePhase (3 / 8 - q) = -inversePhase q) ∧
    (∀ truth ∈ phaseBranch,
      (79 / 80 : ℝ) ≤ eventMass (detectorProbability truth) 2000
        (fun s => truth ∈ confidenceSet detectorProbability phaseBranch 2000 (1 / 10) (1 / 100) s)) ∧
    (79 / 80 : ℝ) ∈ Set.Icc (98 / 100 : ℝ) (99 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro q
    unfold inversePhase
    rw [show (3 / 8 - q - 3 / 16) / (123 / 800) = -((q - 3 / 16) / (123 / 800)) by ring,
        Real.arcsin_neg]
    ring
  · intro truth htruth
    have hcov := calibrated_coverage (detectorProbability truth) truth
      (1 / 10) (1 / 100) detectorProbability phaseBranch 2000 (by norm_num)
      (probability_regular truth).1.le (probability_regular truth).2.le
      (by norm_num) htruth (by norm_num)
    linarith

/-- Derived 1000-trial central empirical-frequency MSE (`39/256000 ∈ [15/100000, 16/100000]`), all-click 16-trial empirical frequency (`1`), exclusion of `0` from the all-click 16-trial confidence set, and Nagata visibility consistency. -/
theorem met_conf_s1003_sample16_complement_frequency_and_thousand_trial_frequency_mse_matches_derived :
    meanSquareError (detectorProbability 0) 1000 (frequency 1000) (detectorProbability 0) =
      39 / 256000 ∧
    (39 / 256000 : ℝ) ∈ Set.Icc (15 / 100000 : ℝ) (16 / 100000) ∧
    frequency 16 (constantSample 16 true) = 1 ∧
    (0 : ℝ) ∉ confidenceSet detectorProbability phaseBranch 16 (1 / 10) (1 / 100)
      (constantSample 16 true) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hfreq_true : frequency 16 (constantSample 16 true) = 1 := by
    simp [frequency, count_constant]
  refine ⟨?_, by rw [Set.mem_Icc]; norm_num, hfreq_true, ?_, nagataVisibilityTest_consistent⟩
  · rw [frequency_mse (detectorProbability 0) 1000 (by norm_num), central_calibration.1]
    norm_num
  · intro h
    have hh := h.2
    rw [central_calibration.1, hfreq_true] at hh
    norm_num at hh

/-- Derived trial-count scaling identity for empirical-frequency MSE (`n * MSE(frequency n) = p * (1 - p)` for all `n > 0`), exact 2000-trial central empirical-frequency MSE (`39/512000 ∈ [76/1000000, 77/1000000]`), and Nagata sensitivity consistency. -/
theorem met_conf_s1007_frequency_mse_scaling_and_two_thousand_trial_frequency_mse_matches_derived :
    (∀ (p : ℝ) (n : ℕ), 0 < n →
      (n : ℝ) * meanSquareError p n (frequency n) p = p * (1 - p)) ∧
    meanSquareError (detectorProbability 0) 2000 (frequency 2000) (detectorProbability 0) =
      39 / 512000 ∧
    (39 / 512000 : ℝ) ∈ Set.Icc (76 / 1000000 : ℝ) (77 / 1000000) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro p n hn
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
    rw [frequency_mse p n hn]
    field_simp
  · rw [frequency_mse (detectorProbability 0) 2000 (by norm_num), central_calibration.1]
    norm_num

/-- Derived half-peak fringe probability span on `[-π/24, π/24]` (`123/800 ∈ [0.15, 0.16]`, exactly half the full branch span `123/400`), 2500-trial 99% (`99/100`) Chebyshev confidence coverage across `phaseBranch`, and Nagata visibility consistency. -/
theorem met_conf_s1007_half_peak_fringe_span_and_two_five_hundred_trial_coverage_matches_derived :
    detectorProbability (Real.pi / 24) - detectorProbability (-Real.pi / 24) = 123 / 800 ∧
    (detectorProbability (Real.pi / 24) - detectorProbability (-Real.pi / 24)) /
      (detectorProbability (Real.pi / 8) - detectorProbability (-Real.pi / 8)) = 1 / 2 ∧
    (123 / 800 : ℝ) ∈ Set.Icc (15 / 100 : ℝ) (16 / 100) ∧
    (∀ truth ∈ phaseBranch,
      (99 / 100 : ℝ) ≤ eventMass (detectorProbability truth) 2500
        (fun s => truth ∈ confidenceSet detectorProbability phaseBranch 2500 (1 / 10) (1 / 100) s)) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hpos24 := met_conf_s995_thousand_trial_coverage_and_midpoint_fringe_matches_derived.2.2.1
  have hneg24 := met_conf_s999_negative_midpoint_branch_inversion_and_sample16_exclusion_matches_derived.2.1
  have hfull := met_conf_s991_branch_endpoint_inversion_and_fringe_span_matches_derived.2.2.2.2
  refine ⟨by rw [hpos24, hneg24]; norm_num,
          by rw [hpos24, hneg24, hfull]; norm_num,
          by rw [Set.mem_Icc]; norm_num,
          ?_,
          nagataVisibilityTest_consistent⟩
  intro truth htruth
  have hcov := calibrated_coverage (detectorProbability truth) truth
    (1 / 10) (1 / 100) detectorProbability phaseBranch 2500 (by norm_num)
    (probability_regular truth).1.le (probability_regular truth).2.le
    (by norm_num) htruth (by norm_num)
  linarith

/-- Derived two-sample empirical-frequency MSE difference identity (`MSE(m) - MSE(n) = p(1-p)(n-m)/(mn)` for `m, n > 0`), exact 1000-to-2000-trial central empirical-frequency MSE reduction (`39/512000 ∈ [76/1000000, 77/1000000]`), and Nagata sensitivity consistency. -/
theorem met_conf_s1011_freq_diff_matches_derived :
    (∀ (p : ℝ) (m n : ℕ), 0 < m → 0 < n →
      meanSquareError p m (frequency m) p - meanSquareError p n (frequency n) p =
        p * (1 - p) * (((n : ℝ) - (m : ℝ)) / ((m : ℝ) * (n : ℝ)))) ∧
    meanSquareError (detectorProbability 0) 1000 (frequency 1000) (detectorProbability 0) -
      meanSquareError (detectorProbability 0) 2000 (frequency 2000) (detectorProbability 0) =
      39 / 512000 ∧
    (39 / 512000 : ℝ) ∈ Set.Icc (76 / 1000000 : ℝ) (77 / 1000000) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro p m n hm hn
    have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hm)
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
    rw [frequency_mse p m hm, frequency_mse p n hn]
    field_simp
  · rw [frequency_mse (detectorProbability 0) 1000 (by norm_num),
        frequency_mse (detectorProbability 0) 2000 (by norm_num),
        central_calibration.1]
    norm_num

/-- Derived symmetric branch midpoint invariance of `detectorProbability` at `±π/8` and `±π/24`, exact branch-extremum probability ratio `91/9 ∈ [10.1, 10.2]`, 5000-trial 99.5% (`199/200`) Chebyshev confidence coverage across `phaseBranch`, and Nagata visibility consistency. -/
theorem met_conf_s1011_cov_5000_matches_derived :
    (detectorProbability (Real.pi / 8) + detectorProbability (-Real.pi / 8)) / 2 =
      detectorProbability 0 ∧
    (detectorProbability (Real.pi / 24) + detectorProbability (-Real.pi / 24)) / 2 =
      detectorProbability 0 ∧
    detectorProbability (Real.pi / 8) / detectorProbability (-Real.pi / 8) = 91 / 9 ∧
    (91 / 9 : ℝ) ∈ Set.Icc (101 / 10 : ℝ) (102 / 10) ∧
    (∀ truth ∈ phaseBranch,
      (199 / 200 : ℝ) ≤ eventMass (detectorProbability truth) 5000
        (fun s => truth ∈ confidenceSet detectorProbability phaseBranch 5000 (1 / 10) (1 / 100) s)) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hend := met_conf_s987_branch_injectivity_and_fringe_endpoints_matches_derived
  have hpos24 := met_conf_s995_thousand_trial_coverage_and_midpoint_fringe_matches_derived.2.2.1
  have hneg24 := met_conf_s999_negative_midpoint_branch_inversion_and_sample16_exclusion_matches_derived.2.1
  refine ⟨by rw [hend.2.2.2, hend.2.2.1, central_calibration.1]; norm_num,
          by rw [hpos24, hneg24, central_calibration.1]; norm_num,
          by rw [hend.2.2.2, hend.2.2.1]; norm_num,
          by rw [Set.mem_Icc]; norm_num,
          ?_,
          nagataVisibilityTest_consistent⟩
  intro truth htruth
  have hcov := calibrated_coverage (detectorProbability truth) truth
    (1 / 10) (1 / 100) detectorProbability phaseBranch 5000 (by norm_num)
    (probability_regular truth).1.le (probability_regular truth).2.le
    (by norm_num) htruth (by norm_num)
  linarith

example : (19/20 : ℝ) ≤ eventMass (3/16) 500
    (fun s => (0 : ℝ) ∈ confidenceSet detectorProbability phaseBranch 500 (1/10) (1/100) s) := by
  have h0 : (0 : ℝ) ∈ phaseBranch := by
    constructor <;> dsimp [phaseBranch] <;> linarith [Real.pi_pos]
  simpa only [central_calibration.1] using exact_model_coverage_500 0 h0

example : inversePhase (3/16) = 0 := by norm_num [inversePhase]
example : 0 < weight (detectorProbability 0) 16 sample16 := sample16_positive
#check coverage_500
#check populated_confidence_set
#check metrology_branch_inversion_matches_derived
#check metrology_coverage_500_matches_derived
#check met_conf_w6_populated_confidence_discrimination_matches_derived
#check met_conf_w6_unrestricted_alias_equivalence_matches_derived
#check met_conf_s987_branch_injectivity_and_fringe_endpoints_matches_derived
#check met_conf_s987_calibrated_500_tolerance_and_sample16_matches_derived
#check met_conf_s991_branch_endpoint_inversion_and_fringe_span_matches_derived
#check met_conf_s991_central_coverage_500_and_tail_bound_matches_derived
#check met_conf_s995_all_false_sample16_weight_and_complement_matches_derived
#check met_conf_s995_thousand_trial_coverage_and_midpoint_fringe_matches_derived
#check met_conf_s999_negative_midpoint_branch_inversion_and_sample16_exclusion_matches_derived
#check met_conf_s999_sample16_exact_weight_and_copied_bit_control_matches_derived
#check met_conf_s1003_inverse_phase_odd_symmetry_and_two_thousand_trial_coverage_matches_derived
#check met_conf_s1003_sample16_complement_frequency_and_thousand_trial_frequency_mse_matches_derived
#check met_conf_s1007_frequency_mse_scaling_and_two_thousand_trial_frequency_mse_matches_derived
#check met_conf_s1007_half_peak_fringe_span_and_two_five_hundred_trial_coverage_matches_derived
#check met_conf_s1011_freq_diff_matches_derived
#check met_conf_s1011_cov_5000_matches_derived
assert_pure_kernel nominal_fringe
assert_pure_kernel branch_angle
assert_pure_kernel branch_inverse
assert_pure_kernel branch_identifiable
assert_pure_kernel coverage_500
assert_pure_kernel exact_model_coverage_500
assert_pure_kernel sample16_frequency
assert_pure_kernel sample16_positive
assert_pure_kernel populated_confidence_set
assert_pure_kernel unrestricted_alias
assert_pure_kernel alias_outside_branch
assert_pure_kernel metrology_branch_inversion_matches_derived
assert_pure_kernel metrology_coverage_500_matches_derived
assert_pure_kernel met_conf_w6_populated_confidence_discrimination_matches_derived
assert_pure_kernel met_conf_w6_unrestricted_alias_equivalence_matches_derived
assert_pure_kernel met_conf_s987_branch_injectivity_and_fringe_endpoints_matches_derived
assert_pure_kernel met_conf_s987_calibrated_500_tolerance_and_sample16_matches_derived
assert_pure_kernel met_conf_s991_branch_endpoint_inversion_and_fringe_span_matches_derived
assert_pure_kernel met_conf_s991_central_coverage_500_and_tail_bound_matches_derived
assert_pure_kernel met_conf_s995_all_false_sample16_weight_and_complement_matches_derived
assert_pure_kernel met_conf_s995_thousand_trial_coverage_and_midpoint_fringe_matches_derived
assert_pure_kernel met_conf_s999_negative_midpoint_branch_inversion_and_sample16_exclusion_matches_derived
assert_pure_kernel met_conf_s999_sample16_exact_weight_and_copied_bit_control_matches_derived
assert_pure_kernel met_conf_s1003_inverse_phase_odd_symmetry_and_two_thousand_trial_coverage_matches_derived
assert_pure_kernel met_conf_s1003_sample16_complement_frequency_and_thousand_trial_frequency_mse_matches_derived
assert_pure_kernel met_conf_s1007_frequency_mse_scaling_and_two_thousand_trial_frequency_mse_matches_derived
assert_pure_kernel met_conf_s1007_half_peak_fringe_span_and_two_five_hundred_trial_coverage_matches_derived
assert_pure_kernel met_conf_s1011_freq_diff_matches_derived
assert_pure_kernel met_conf_s1011_cov_5000_matches_derived
end PhysProof.MetrologyConfidenceBridge
