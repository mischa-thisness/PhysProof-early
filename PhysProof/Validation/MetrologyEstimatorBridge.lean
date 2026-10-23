/- @dashboard
id: metrology_estimator_bridge
label: Exact finite-trial detector-loss estimator and phase aliasing
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: finite_metrology_estimator
desc: Calculates actual estimator error under the declared loss channel and proves an all-estimator phase-aliasing risk floor.
relevance: Local sensitivity and global inference have distinct limits even with normalized data laws.
ref: Okamoto et al. (2008), equations 1-5
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
The same synthetic detector-loss model now has an explicit estimate built from
observed counts. Its exact error includes bias, and two distinct phases have
identical data laws, so no estimate can have small error at both phases.
confidence: 94
breaks: This is a calibrated model calculation; detector calibration, independent repetition and historical measurement provenance are not established.
-/

import PhysProof.Physics.Quantum.FiniteMetrologyEstimator
import PhysProof.Validation.MetrologyDetectionBridge

/-!
The intrinsic efficiency 3/4 and visibility 0.82 are the predecessor's source
inputs. Registration 1/2 is a synthetic channel, with zero false positives here.
This file changes no measurement, uncertainty, attribution or older theorem.
The new exact MSE is an extension of the paper's local error propagation, not
a reported measured precision. The benchmark 1/(4n) is its declared local
variance comparison; this is not a global quantum estimation lower bound.

Calibration is fixed at phase zero before sampling. Phase error here is squared
error on a real, unwrapped parameter. The aliasing floor applies to the specified
binary readout; extra readout settings or a restricted prior change that model.
-/

set_option autoImplicit false
set_option linter.style.longLine false
noncomputable section
namespace PhysProof.MetrologyEstimatorBridge
open PhysProof.MetrologySensitivity PhysProof.MetrologyDetectionChannel
open PhysProof.FiniteMetrologyEstimator
open scoped BigOperators

def detectorProbability (phi : ℝ) : ℝ :=
  observedProbability 4 (3/4) (41/50) (1/2) 0 phi

def calibratedEstimator (n : ℕ) : Sample n → ℝ :=
  linearEstimator n 0 (detectorProbability 0) (observedSlope 4 (3/4) (41/50) (1/2) 0 0)

theorem central_calibration : detectorProbability 0 = 3/16 ∧
    observedSlope 4 (3/4) (41/50) (1/2) 0 0 = 123/200 := by
  norm_num [detectorProbability, observedProbability, observedSlope, clickProbability,
    responseGain, eventProbability, eventSlope]

theorem recorded_visibility_law (phi : ℝ) :
    observedProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 phi =
      detectorProbability phi := by
  norm_num [detectorProbability, nagata_four_photon_visibility]

theorem probability_regular (phi : ℝ) :
    0 < detectorProbability phi ∧ detectorProbability phi < 1 := by
  obtain ⟨hp,hp1⟩ := event_probability_regular 4 (3/4) (41/50) phi
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  exact click_probability_regular _ _ _ hp hp1 (by norm_num) (by norm_num)
    (by norm_num) (by norm_num)

theorem actual_data_law (n : ℕ) (phi : ℝ) :
    (∀ s : Sample n, 0 ≤ weight (detectorProbability phi) n s) ∧
      ∑ s : Sample n, weight (detectorProbability phi) n s = 1 := by
  exact ⟨weight_nonneg _ (probability_regular phi).1.le (probability_regular phi).2.le n,
    weight_sum _ n⟩

theorem estimator_locally_calibrated (n : ℕ) (hn : 0 < n) :
    average (detectorProbability 0) n (calibratedEstimator n) = 0 ∧
    HasDerivAt (fun phi => average (detectorProbability phi) n (calibratedEstimator n)) 1 0 := by
  exact locally_calibrated detectorProbability 0 _ n hn
    (by rw [central_calibration.2]; norm_num) (observed_derivative _ _ _ _ _ _)

/-- Exact error at every phase, including the nonlinear fringe bias. -/
theorem exact_error (n : ℕ) (hn : 0 < n) (phi : ℝ) :
    meanSquareError (detectorProbability phi) n (calibratedEstimator n) phi =
      detectorProbability phi*(1-detectorProbability phi)/(n*(123/200 : ℝ)^2) +
      ((detectorProbability phi-3/16)/(123/200)-phi)^2 := by
  unfold calibratedEstimator
  rw [mse_linear _ _ _ _ _ n hn (by rw [central_calibration.2]; norm_num)]
  rw [central_calibration.1, central_calibration.2]
  ring

theorem central_error (n : ℕ) (hn : 0 < n) :
    meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 =
      8125/(20172*n) := by
  rw [exact_error n hn 0, central_calibration.1]
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
  field_simp
  ring

theorem central_error_above_local_benchmark (n : ℕ) (hn : 0 < n) :
    1/(4*(n : ℝ)) < meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 := by
  rw [central_error n hn]
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  apply (div_lt_div_iff₀ (by positivity) (by positivity)).2
  nlinarith

theorem aliased_probability : detectorProbability (Real.pi/2) = detectorProbability 0 := by
  have h : (4 : ℝ)*(Real.pi/2) = 2*Real.pi := by ring
  norm_num [detectorProbability, observedProbability, clickProbability, responseGain,
    eventProbability, h, Real.sin_two_pi]

theorem identical_data_laws (n : ℕ) (s : Sample n) :
    weight (detectorProbability (Real.pi/2)) n s = weight (detectorProbability 0) n s := by
  rw [aliased_probability]

/-- Any real-valued estimate has large risk at at least one of these two phases. -/
theorem every_estimator_alias_floor (n : ℕ) (estimator : Sample n → ℝ) :
    Real.pi^2/16 ≤ meanSquareError (detectorProbability 0) n estimator 0 ∨
    Real.pi^2/16 ≤ meanSquareError (detectorProbability (Real.pi/2)) n estimator (Real.pi/2) := by
  rw [aliased_probability]
  have h := one_alias_risk_large (detectorProbability 0) 0 (Real.pi/2) n estimator
    (probability_regular 0).1.le (probability_regular 0).2.le
  have hd : (0-Real.pi/2)^2/4 = Real.pi^2/16 := by ring
  simpa only [hd] using h

theorem alias_error (n : ℕ) (hn : 0 < n) :
    meanSquareError (detectorProbability (Real.pi/2)) n (calibratedEstimator n) (Real.pi/2) =
      8125/(20172*n) + (Real.pi/2)^2 := by
  rw [exact_error n hn _, aliased_probability, central_calibration.1]
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
  field_simp
  ring

/-- Fully correlated repetitions preserve the same one-trial marginal, with no 1/n gain. -/
theorem correlated_error (n : ℕ) (hn : 0 < n) :
    correlatedMSE (detectorProbability 0) n (calibratedEstimator n) 0 = 8125/20172 := by
  unfold calibratedEstimator
  rw [correlated_mse_reference _ _ _ n hn (by rw [central_calibration.2]; norm_num),
    central_calibration.1, central_calibration.2]
  norm_num

/-- Derived exact central MSE of the calibrated finite-trial estimator and strict excess over 1/(4n). -/
theorem metrology_central_mse_matches_derived (n : ℕ) (hn : 0 < n) :
    meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 = 8125 / (20172 * n) ∧
      1 / (4 * (n : ℝ)) < meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 :=
  ⟨central_error n hn, central_error_above_local_benchmark n hn⟩

/-- Derived all-estimator global risk floor between aliased phases 0 and π/2. -/
theorem metrology_alias_risk_floor_matches_derived (n : ℕ) (estimator : Sample n → ℝ) :
    Real.pi ^ 2 / 16 ≤ meanSquareError (detectorProbability 0) n estimator 0 ∨
      Real.pi ^ 2 / 16 ≤ meanSquareError (detectorProbability (Real.pi / 2)) n estimator (Real.pi / 2) :=
  every_estimator_alias_floor n estimator

/-- Derived exact variance-plus-bias MSE decomposition of the calibrated finite-trial estimator. -/
theorem met_est_w6_exact_phase_mse_matches_derived (n : ℕ) (hn : 0 < n) (phi : ℝ) :
    meanSquareError (detectorProbability phi) n (calibratedEstimator n) phi =
      detectorProbability phi * (1 - detectorProbability phi) / (n * (123/200 : ℝ)^2) +
        ((detectorProbability phi - 3/16) / (123/200) - phi)^2 :=
  exact_error n hn phi

/-- Derived correlated-repetition MSE saturation and exact MSE at the aliased phase π/2. -/
theorem met_est_w6_correlated_vs_alias_mse_matches_derived (n : ℕ) (hn : 0 < n) :
    correlatedMSE (detectorProbability 0) n (calibratedEstimator n) 0 = 8125 / 20172 ∧
      meanSquareError (detectorProbability (Real.pi/2)) n (calibratedEstimator n) (Real.pi/2) =
        8125 / (20172 * n) + (Real.pi/2)^2 :=
  ⟨correlated_error n hn, alias_error n hn⟩

/-- Derived central calibration parameters at stored visibility and local unbiasedness with unit derivative. -/
theorem met_est_s987_calibration_parameters_and_local_unbiasedness_matches_derived
    (n : ℕ) (hn : 0 < n) :
    observedProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 = 3 / 16 ∧
    detectorProbability 0 = 3 / 16 ∧
    observedSlope 4 (3/4) (41/50) (1/2) 0 0 = 123 / 200 ∧
    average (detectorProbability 0) n (calibratedEstimator n) = 0 ∧
    HasDerivAt (fun phi => average (detectorProbability phi) n (calibratedEstimator n)) 1 0 :=
  ⟨by rw [recorded_visibility_law 0, central_calibration.1],
   central_calibration.1,
   central_calibration.2,
   (estimator_locally_calibrated n hn).1,
   (estimator_locally_calibrated n hn).2⟩

/-- Derived alias MSE sum decomposition, two-phase risk sum floor π²/8, and identical sample weights between 0 and π/2. -/
theorem met_est_s987_alias_sum_identity_and_data_law_matches_derived
    (n : ℕ) (estimator : Sample n → ℝ) :
    meanSquareError (detectorProbability 0) n estimator 0 +
      meanSquareError (detectorProbability (Real.pi / 2)) n estimator (Real.pi / 2) =
      2 * meanSquareError (detectorProbability 0) n estimator (Real.pi / 4) + Real.pi ^ 2 / 8 ∧
    Real.pi ^ 2 / 8 ≤
      meanSquareError (detectorProbability 0) n estimator 0 +
        meanSquareError (detectorProbability (Real.pi / 2)) n estimator (Real.pi / 2) ∧
    (∀ s : Sample n, weight (detectorProbability (Real.pi / 2)) n s = weight (detectorProbability 0) n s) := by
  have hid := alias_risk_identity (detectorProbability 0) 0 (Real.pi / 2) n estimator
  have hlb := alias_risk_lower_bound (detectorProbability 0) 0 (Real.pi / 2) n estimator
    (probability_regular 0).1.le (probability_regular 0).2.le
  have hmid : (0 + Real.pi / 2) / 2 = Real.pi / 4 := by ring
  have hgap : (0 - Real.pi / 2) ^ 2 / 2 = Real.pi ^ 2 / 8 := by ring
  refine ⟨?_, ?_, identical_data_laws n⟩
  · rw [aliased_probability, hid, hmid, hgap]
  · rw [aliased_probability]
    linarith [hlb, hgap]

/-- Derived 10-trial calibrated central MSE, correlated repetition error, 10x variance reduction ratio, and inverse central Fisher information identity. -/
theorem met_est_s991_ten_trial_mse_and_information_identity_matches_derived :
    meanSquareError (detectorProbability 0) 10 (calibratedEstimator 10) 0 = 1625 / 40344 ∧
    correlatedMSE (detectorProbability 0) 10 (calibratedEstimator 10) 0 = 8125 / 20172 ∧
    meanSquareError (detectorProbability 0) 10 (calibratedEstimator 10) 0 =
      (1 / 10 : ℝ) * correlatedMSE (detectorProbability 0) 10 (calibratedEstimator 10) 0 ∧
    information (detectorProbability 0) (observedSlope 4 (3/4) (41/50) (1/2) 0 0) = 20172 / 8125 := by
  have hc10 : meanSquareError (detectorProbability 0) 10 (calibratedEstimator 10) 0 = 1625 / 40344 := by
    rw [central_error 10 (by norm_num)]
    norm_num
  have hcorr10 : correlatedMSE (detectorProbability 0) 10 (calibratedEstimator 10) 0 = 8125 / 20172 :=
    correlated_error 10 (by norm_num)
  refine ⟨hc10, hcorr10, ?_, ?_⟩
  · rw [hc10, hcorr10]
    norm_num
  · rw [information_eq (detectorProbability 0) (observedSlope 4 (3/4) (41/50) (1/2) 0 0)
        (ne_of_gt (probability_regular 0).1) (by linarith [(probability_regular 0).2]),
      central_calibration.1, central_calibration.2]
    norm_num

/-- Derived exact single-trial MSE decomposition at quadrature peak π/8, fringe endpoint probabilities, and strict interior regularity of detectorProbability. -/
theorem met_est_s991_quadrature_peak_mse_and_regular_bounds_matches_derived :
    detectorProbability (Real.pi / 8) = 273 / 800 ∧
    detectorProbability (-Real.pi / 8) = 27 / 800 ∧
    meanSquareError (detectorProbability (Real.pi / 8)) 1 (calibratedEstimator 1) (Real.pi / 8) =
      (273 / 800 : ℝ) * (527 / 800) / (123 / 200 : ℝ) ^ 2 + (1 / 4 - Real.pi / 8) ^ 2 ∧
    (∀ phi : ℝ, 0 < detectorProbability phi ∧ detectorProbability phi < 1) := by
  have hp_pos : detectorProbability (Real.pi / 8) = 273 / 800 := by
    dsimp [detectorProbability, observedProbability, clickProbability, responseGain, eventProbability]
    rw [show 4 * (Real.pi / 8) = Real.pi / 2 by ring, Real.sin_pi_div_two]
    norm_num
  have hp_neg : detectorProbability (-Real.pi / 8) = 27 / 800 := by
    dsimp [detectorProbability, observedProbability, clickProbability, responseGain, eventProbability]
    rw [show 4 * (-Real.pi / 8) = -(Real.pi / 2) by ring, Real.sin_neg, Real.sin_pi_div_two]
    norm_num
  refine ⟨hp_pos, hp_neg, ?_, probability_regular⟩
  rw [exact_error 1 (by norm_num) (Real.pi / 8), hp_pos]
  norm_num

/-- Derived exact finite-sample expectation formula of `calibratedEstimator` across all phases `phi`, bright-peak expectation (`1/4` at `π/8`), and 100-trial central MSE (`325/80688 ∈ [0.004, 0.005]`). -/
theorem met_est_s995_sample_mean_bias_and_hundred_trial_mse_matches_derived :
    (∀ (n : ℕ), 0 < n → ∀ phi : ℝ,
      average (detectorProbability phi) n (calibratedEstimator n) =
        (detectorProbability phi - 3 / 16) / (123 / 200)) ∧
    average (detectorProbability (Real.pi / 8)) 1 (calibratedEstimator 1) = 1 / 4 ∧
    meanSquareError (detectorProbability 0) 100 (calibratedEstimator 100) 0 = 325 / 80688 ∧
    (325 / 80688 : ℝ) ∈ Set.Icc (4 / 1000 : ℝ) (5 / 1000) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hmean : ∀ (n : ℕ), 0 < n → ∀ phi : ℝ,
      average (detectorProbability phi) n (calibratedEstimator n) =
        (detectorProbability phi - 3 / 16) / (123 / 200) := by
    intro n hn phi
    dsimp [calibratedEstimator]
    rw [central_calibration.1, central_calibration.2,
        mean_linear (detectorProbability phi) 0 (3 / 16) (123 / 200) n hn (by norm_num)]
    ring
  refine ⟨hmean, ?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · rw [hmean 1 (by norm_num) (Real.pi / 8),
        met_est_s991_quadrature_peak_mse_and_regular_bounds_matches_derived.1]
    norm_num
  · rw [central_error 100 (by norm_num)]
    norm_num

/-- Derived Cramér–Rao reference equality between central MSE and inverse n-trial Fisher information, dark-trough (`-π/8`) single-trial MSE decomposition, and zero-slope null estimator control. -/
theorem met_est_s995_trough_mse_and_reference_information_duality_matches_derived :
    (∀ (n : ℕ), 0 < n →
      meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 =
        1 / ((n : ℝ) * information (detectorProbability 0)
          (observedSlope 4 (3/4) (41/50) (1/2) 0 0))) ∧
    meanSquareError (detectorProbability (-Real.pi / 8)) 1 (calibratedEstimator 1) (-Real.pi / 8) =
      (27 / 800 : ℝ) * (773 / 800) / (123 / 200 : ℝ) ^ 2 + (-1 / 4 + Real.pi / 8) ^ 2 ∧
    (∀ n : ℕ, linearEstimator n 0 (3 / 16) 0 = fun _ => 0) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_, fun n => zero_slope_control n 0 (3 / 16), nagataVisibilityTest_consistent⟩
  · intro n hn
    have href := reference_mse_information 0 (detectorProbability 0)
      (observedSlope 4 (3/4) (41/50) (1/2) 0 0) n hn
      (probability_regular 0).1 (probability_regular 0).2
      (by rw [central_calibration.2]; norm_num)
    simpa only [calibratedEstimator, central_calibration.1, central_calibration.2] using href
  · rw [exact_error 1 (by norm_num) (-Real.pi / 8),
        met_est_s991_quadrature_peak_mse_and_regular_bounds_matches_derived.2.1]
    ring

/-- Derived half-peak (`±π/24`) detector click probabilities (`423/1600`, `177/1600`), exact n-trial estimator expectations (`+1/8` at `π/24`, `-1/8` at `-π/24`), and single-trial variance-plus-bias MSE decomposition at `π/24`. -/
theorem met_est_s999_half_peak_estimator_expectation_and_single_trial_mse_matches_derived :
    detectorProbability (Real.pi / 24) = 423 / 1600 ∧
    detectorProbability (-Real.pi / 24) = 177 / 1600 ∧
    (∀ (n : ℕ), 0 < n →
      average (detectorProbability (Real.pi / 24)) n (calibratedEstimator n) = 1 / 8 ∧
      average (detectorProbability (-Real.pi / 24)) n (calibratedEstimator n) = -1 / 8) ∧
    meanSquareError (detectorProbability (Real.pi / 24)) 1 (calibratedEstimator 1) (Real.pi / 24) =
      (423 / 1600 : ℝ) * (1177 / 1600) / (123 / 200 : ℝ) ^ 2 + (1 / 8 - Real.pi / 24) ^ 2 := by
  have hp_pos : detectorProbability (Real.pi / 24) = 423 / 1600 := by
    dsimp [detectorProbability, observedProbability, clickProbability, responseGain, eventProbability]
    rw [show 4 * (Real.pi / 24) = Real.pi / 6 by ring, Real.sin_pi_div_six]
    norm_num
  have hp_neg : detectorProbability (-Real.pi / 24) = 177 / 1600 := by
    dsimp [detectorProbability, observedProbability, clickProbability, responseGain, eventProbability]
    rw [show 4 * (-Real.pi / 24) = -(Real.pi / 6) by ring, Real.sin_neg, Real.sin_pi_div_six]
    norm_num
  have hmean := met_est_s995_sample_mean_bias_and_hundred_trial_mse_matches_derived.1
  refine ⟨hp_pos, hp_neg, ?_, ?_⟩
  · intro n hn
    refine ⟨?_, ?_⟩
    · rw [hmean n hn (Real.pi / 24), hp_pos]; norm_num
    · rw [hmean n hn (-Real.pi / 24), hp_neg]; norm_num
  · rw [exact_error 1 (by norm_num) (Real.pi / 24), hp_pos]
    ring

/-- Derived 500-trial central MSE (`65/80688 ∈ [0.0008, 0.0009]`), exact `calibratedEstimator` outputs on all-no-click (`-25/82`) and all-click (`325/246`) sample sequences for all `n > 0`, and Nagata sensitivity consistency. -/
theorem met_est_s999_five_hundred_trial_central_mse_and_constant_sample_values_matches_derived :
    meanSquareError (detectorProbability 0) 500 (calibratedEstimator 500) 0 = 65 / 80688 ∧
    (65 / 80688 : ℝ) ∈ Set.Icc (8 / 10000 : ℝ) (9 / 10000) ∧
    (∀ (n : ℕ), 0 < n →
      calibratedEstimator n (constantSample n false) = -25 / 82 ∧
      calibratedEstimator n (constantSample n true) = 325 / 246) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, by rw [Set.mem_Icc]; norm_num, ?_, nagataSensitivityTest_consistent⟩
  · rw [central_error 500 (by norm_num)]
    norm_num
  · intro n hn
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
    refine ⟨?_, ?_⟩
    · unfold calibratedEstimator linearEstimator
      rw [central_calibration.1, central_calibration.2, count_constant]
      simp only [ Bool.false_eq_true, ↓reduceIte]
      field_simp
      ring
    · unfold calibratedEstimator linearEstimator
      rw [central_calibration.1, central_calibration.2, count_constant]
      simp only [↓reduceIte]
      field_simp
      ring

/-- Derived exact excess `1541 / (10086 * n)` of n-trial central MSE over the 4-photon standard quantum limit `1/(4n)`, 25-trial central MSE (`325/20172 ∈ [0.016, 0.017]`), and Nagata sensitivity consistency. -/
theorem met_est_s1003_central_mse_excess_ratio_and_twenty_five_trial_enclosure_matches_derived :
    (∀ (n : ℕ), 0 < n →
      meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 - 1 / (4 * (n : ℝ)) =
        1541 / (10086 * (n : ℝ))) ∧
    meanSquareError (detectorProbability 0) 25 (calibratedEstimator 25) 0 = 325 / 20172 ∧
    (325 / 20172 : ℝ) ∈ Set.Icc (16 / 1000 : ℝ) (17 / 1000) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro n hn
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
    rw [central_error n hn]
    field_simp
    ring
  · rw [central_error 25 (by norm_num)]
    norm_num

/-- Derived opposite-phase detector probability reflection identity (`P(φ) + P(-φ) = 3/8`), constant-sample estimator dynamic range (`200/123 ∈ [1.62, 1.63]` rad for all `n > 0`), and Nagata visibility consistency. -/
theorem met_est_s1003_fringe_reflection_symmetry_and_constant_sample_span_matches_derived :
    (∀ phi : ℝ, detectorProbability phi + detectorProbability (-phi) = 3 / 8) ∧
    (∀ (n : ℕ), 0 < n →
      calibratedEstimator n (constantSample n true) -
        calibratedEstimator n (constantSample n false) = 200 / 123) ∧
    (200 / 123 : ℝ) ∈ Set.Icc (162 / 100 : ℝ) (163 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataVisibilityTest_consistent⟩
  · intro phi
    dsimp [detectorProbability, PhysProof.MetrologyDetectionChannel.observedProbability,
      PhysProof.MetrologyDetectionChannel.clickProbability,
      PhysProof.MetrologyDetectionChannel.responseGain, eventProbability]
    rw [show (4 : ℝ) * -phi = -(4 * phi) by ring, Real.sin_neg]
    ring
  · intro n hn
    have hconst :=
      met_est_s999_five_hundred_trial_central_mse_and_constant_sample_values_matches_derived.2.2.1 n hn
    rw [hconst.1, hconst.2]
    norm_num

/-- Derived inverse-trial-count harmonic conservation law (`n * MSE(n) = MSE(1)` for all `n > 0`), exact 50-trial central MSE (`325/40344 ∈ [0.008, 0.009]` rad²), and Nagata sensitivity consistency. -/
theorem met_est_s1007_central_mse_harmonic_scaling_and_fifty_trial_enclosure_matches_derived :
    (∀ (n : ℕ), 0 < n →
      (n : ℝ) * meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 =
        meanSquareError (detectorProbability 0) 1 (calibratedEstimator 1) 0) ∧
    meanSquareError (detectorProbability 0) 50 (calibratedEstimator 50) 0 = 325 / 40344 ∧
    (325 / 40344 : ℝ) ∈ Set.Icc (8 / 1000 : ℝ) (9 / 1000) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro n hn
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
    rw [central_error n hn, central_error 1 (by norm_num)]
    field_simp
    ring
  · rw [central_error 50 (by norm_num)]
    norm_num

/-- Derived trial-count-independent alias-over-central MSE excess (`MSE(π/2) - MSE(0) = (π/2)^2` for all `n > 0`), constant-sample estimator midpoint (`125/246 ∈ [0.50, 0.51]` rad), and Nagata visibility consistency. -/
theorem met_est_s1007_alias_excess_over_central_and_constant_sample_midpoint_matches_derived :
    (∀ (n : ℕ), 0 < n →
      meanSquareError (detectorProbability (Real.pi / 2)) n (calibratedEstimator n) (Real.pi / 2) -
        meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 =
        (Real.pi / 2) ^ 2) ∧
    (∀ (n : ℕ), 0 < n →
      (calibratedEstimator n (constantSample n true) +
        calibratedEstimator n (constantSample n false)) / 2 = 125 / 246) ∧
    (125 / 246 : ℝ) ∈ Set.Icc (50 / 100 : ℝ) (51 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataVisibilityTest_consistent⟩
  · intro n hn
    rw [alias_error n hn, central_error n hn]
    ring
  · intro n hn
    have hconst :=
      met_est_s999_five_hundred_trial_central_mse_and_constant_sample_values_matches_derived.2.2.1 n hn
    rw [hconst.1, hconst.2]
    norm_num

/-- Derived two-sample central MSE difference law (`MSE(m) - MSE(n) = ((n - m) / (m * n)) * MSE(1)` for `m, n > 0`), exact 25-to-50-trial MSE reduction (`325/40344 ∈ [0.008, 0.009]` rad²), and Nagata sensitivity consistency. -/
theorem met_est_s1011_mse_25_50_matches_derived :
    (∀ (m n : ℕ), 0 < m → 0 < n →
      meanSquareError (detectorProbability 0) m (calibratedEstimator m) 0 -
        meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0 =
        (((n : ℝ) - (m : ℝ)) / ((m : ℝ) * (n : ℝ))) *
          meanSquareError (detectorProbability 0) 1 (calibratedEstimator 1) 0) ∧
    meanSquareError (detectorProbability 0) 25 (calibratedEstimator 25) 0 -
      meanSquareError (detectorProbability 0) 50 (calibratedEstimator 50) 0 = 325 / 40344 ∧
    (325 / 40344 : ℝ) ∈ Set.Icc (8 / 1000 : ℝ) (9 / 1000) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro m n hm hn
    have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hm)
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
    rw [central_error m hm, central_error n hn, central_error 1 (by norm_num)]
    field_simp
    ring
  · rw [central_error 25 (by norm_num), central_error 50 (by norm_num)]
    norm_num

/-- Derived correlated-to-independent central MSE scaling law (`correlatedMSE(n) = n * MSE(n)` for all `n > 0`), exact 40-trial central MSE (`1625/161376 ∈ [0.010, 0.011]` rad²), and Nagata visibility consistency. -/
theorem met_est_s1011_corr_ratio_matches_derived :
    (∀ (n : ℕ), 0 < n →
      correlatedMSE (detectorProbability 0) n (calibratedEstimator n) 0 =
        (n : ℝ) * meanSquareError (detectorProbability 0) n (calibratedEstimator n) 0) ∧
    meanSquareError (detectorProbability 0) 40 (calibratedEstimator 40) 0 = 1625 / 161376 ∧
    (1625 / 161376 : ℝ) ∈ Set.Icc (10 / 1000 : ℝ) (11 / 1000) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataVisibilityTest_consistent⟩
  · intro n hn
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hn)
    rw [correlated_error n hn, central_error n hn]
    field_simp
  · rw [central_error 40 (by norm_num)]
    norm_num

example : meanSquareError (detectorProbability 0) 10 (calibratedEstimator 10) 0 =
    1625/40344 := by rw [central_error 10 (by norm_num)]; norm_num

example : correlatedMSE (detectorProbability 0) 10 (calibratedEstimator 10) 0 = 8125/20172 :=
  correlated_error 10 (by norm_num)

#check exact_error
#check every_estimator_alias_floor
#check metrology_central_mse_matches_derived
#check metrology_alias_risk_floor_matches_derived
#check met_est_w6_exact_phase_mse_matches_derived
#check met_est_w6_correlated_vs_alias_mse_matches_derived
#check met_est_s987_calibration_parameters_and_local_unbiasedness_matches_derived
#check met_est_s987_alias_sum_identity_and_data_law_matches_derived
#check met_est_s991_ten_trial_mse_and_information_identity_matches_derived
#check met_est_s991_quadrature_peak_mse_and_regular_bounds_matches_derived
#check met_est_s995_sample_mean_bias_and_hundred_trial_mse_matches_derived
#check met_est_s995_trough_mse_and_reference_information_duality_matches_derived
#check met_est_s999_half_peak_estimator_expectation_and_single_trial_mse_matches_derived
#check met_est_s999_five_hundred_trial_central_mse_and_constant_sample_values_matches_derived
#check met_est_s1003_central_mse_excess_ratio_and_twenty_five_trial_enclosure_matches_derived
#check met_est_s1003_fringe_reflection_symmetry_and_constant_sample_span_matches_derived
#check met_est_s1007_central_mse_harmonic_scaling_and_fifty_trial_enclosure_matches_derived
#check met_est_s1007_alias_excess_over_central_and_constant_sample_midpoint_matches_derived
#check met_est_s1011_mse_25_50_matches_derived
#check met_est_s1011_corr_ratio_matches_derived
assert_pure_kernel central_calibration
assert_pure_kernel recorded_visibility_law
assert_pure_kernel probability_regular
assert_pure_kernel actual_data_law
assert_pure_kernel estimator_locally_calibrated
assert_pure_kernel exact_error
assert_pure_kernel central_error
assert_pure_kernel central_error_above_local_benchmark
assert_pure_kernel aliased_probability
assert_pure_kernel identical_data_laws
assert_pure_kernel every_estimator_alias_floor
assert_pure_kernel alias_error
assert_pure_kernel correlated_error
assert_pure_kernel metrology_central_mse_matches_derived
assert_pure_kernel metrology_alias_risk_floor_matches_derived
assert_pure_kernel met_est_w6_exact_phase_mse_matches_derived
assert_pure_kernel met_est_w6_correlated_vs_alias_mse_matches_derived
assert_pure_kernel met_est_s987_calibration_parameters_and_local_unbiasedness_matches_derived
assert_pure_kernel met_est_s987_alias_sum_identity_and_data_law_matches_derived
assert_pure_kernel met_est_s991_ten_trial_mse_and_information_identity_matches_derived
assert_pure_kernel met_est_s991_quadrature_peak_mse_and_regular_bounds_matches_derived
assert_pure_kernel met_est_s995_sample_mean_bias_and_hundred_trial_mse_matches_derived
assert_pure_kernel met_est_s995_trough_mse_and_reference_information_duality_matches_derived
assert_pure_kernel met_est_s999_half_peak_estimator_expectation_and_single_trial_mse_matches_derived
assert_pure_kernel met_est_s999_five_hundred_trial_central_mse_and_constant_sample_values_matches_derived
assert_pure_kernel met_est_s1003_central_mse_excess_ratio_and_twenty_five_trial_enclosure_matches_derived
assert_pure_kernel met_est_s1003_fringe_reflection_symmetry_and_constant_sample_span_matches_derived
assert_pure_kernel met_est_s1007_central_mse_harmonic_scaling_and_fifty_trial_enclosure_matches_derived
assert_pure_kernel met_est_s1007_alias_excess_over_central_and_constant_sample_midpoint_matches_derived
assert_pure_kernel met_est_s1011_mse_25_50_matches_derived
assert_pure_kernel met_est_s1011_corr_ratio_matches_derived
end PhysProof.MetrologyEstimatorBridge
