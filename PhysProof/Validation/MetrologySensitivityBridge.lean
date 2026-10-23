/- @dashboard
id: metrology_sensitivity_bridge
label: Metrology sensitivity and recorded intervals
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: metrology_sensitivity
desc: Applies the binary-event sensitivity derivation to fixed parameters and separates numerical interval membership from experimental provenance.
relevance: A recorded visibility can clear a literal threshold yet fail to imply a sensitivity gain without an efficiency model.
ref: Okamoto et al. (2008), equations 1-5
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
The new count model derives a local phase sensitivity for four-photon events.
Its numerical prediction can be compared with the unchanged stored interval,
but that comparison does not establish the interval's attribution or uncertainty.
confidence: 91
breaks: The stored 2007 labels require source repair; the effective fringe and ideal final detection remain modeling assumptions.
-/

import PhysProof.Physics.Quantum.MetrologySensitivity
import PhysProof.Validation.HeisenbergMetrologyTest

/-!
This bridge preserves the existing measurement records byte for byte. The source
review finds the 0.82 visibility and intrinsic efficiency 3/4 in Okamoto et al.
2008, an extension of Nagata et al. 2007. The former computes an optimized
prospective sensitivity 1.30 assuming ideal final detection; the existing ±0.1
uncertainty has not been substantiated. Numerical interval membership below is
therefore not an empirical validation certificate. The present prediction uses
quadrature, not the optimized phase, and is not asserted to equal 1.30.
-/

set_option autoImplicit false
set_option linter.style.longLine false
noncomputable section
namespace PhysProof.MetrologySensitivityBridge
open PhysProof.MetrologySensitivity

/-- Exact model result at quadrature: squared local SQL gain, not a measurement. -/
theorem recorded_visibility_model_quadrature :
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 =
      5043 / 3125 := by
  convert okamoto_parameter_quadrature using 1 <;> norm_num [nagata_four_photon_visibility]

/-- Arithmetic membership only; it neither authenticates provenance nor uncertainty. -/
theorem quadrature_gain_in_stored_interval :
    Real.sqrt (informationPerPhoton 4 (3 / 4)
      (nagata_four_photon_visibility.value : ℝ) 0) ∈
      nagata_phase_sensitivity_multiple.interval := by
  rw [recorded_visibility_model_quadrature]
  have hb : Real.sqrt (5043 / 3125 : ℝ) ∈ Set.Icc (6 / 5 : ℝ) (7 / 5) := by
    constructor
    · exact Real.le_sqrt_of_sq_le (by norm_num)
    · exact Real.sqrt_le_iff.mpr ⟨by norm_num, by norm_num⟩
  convert hb using 1 <;> norm_num [Measurement.interval, nagata_phase_sensitivity_multiple]

/-- The same stored central visibility does not guarantee gain at low efficiency,
regardless of phase. All probabilities are proved regular, not assumed. -/
theorem stored_visibility_low_efficiency_control (phi : ℝ) :
    (1 / 2 : ℝ) < (nagata_four_photon_visibility.value : ℝ)^2 ∧
      informationPerPhoton 4 (1 / 4) (nagata_four_photon_visibility.value : ℝ) phi ≤ 1 := by
  have hp := event_probability_regular 4 (1 / 4)
    (nagata_four_photon_visibility.value : ℝ) phi (by norm_num) (by norm_num)
    (by norm_num [nagata_four_photon_visibility]) (by norm_num [nagata_four_photon_visibility])
  constructor
  · norm_num [nagata_four_photon_visibility]
  · simpa using information_efficiency_ceiling 4 (1 / 4)
      (nagata_four_photon_visibility.value : ℝ) phi (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [nagata_four_photon_visibility]) (by norm_num [nagata_four_photon_visibility])
      hp.1 hp.2

example : 1 < informationPerPhoton 4 (3 / 4)
    (nagata_four_photon_visibility.value : ℝ) 0 := by
  rw [recorded_visibility_model_quadrature]
  norm_num

/-- Derived exact quadrature Fisher information per photon at recorded visibility. -/
theorem metrology_quadrature_info_matches_derived :
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 = 5043 / 3125 :=
  recorded_visibility_model_quadrature

/-- Derived quadrature SQL sensitivity gain inside the stored Nagata interval. -/
theorem metrology_quadrature_gain_matches_derived :
    Real.sqrt (informationPerPhoton 4 (3 / 4)
      (nagata_four_photon_visibility.value : ℝ) 0) ∈
      nagata_phase_sensitivity_multiple.interval :=
  quadrature_gain_in_stored_interval

/-- Derived low-efficiency Fisher information ceiling at the stored central visibility. -/
theorem met_sens_w6_low_efficiency_ceiling_matches_derived (phi : ℝ) :
    (1 / 2 : ℝ) < (nagata_four_photon_visibility.value : ℝ) ^ 2 ∧
      informationPerPhoton 4 (1 / 4) (nagata_four_photon_visibility.value : ℝ) phi ≤ 1 :=
  stored_visibility_low_efficiency_control phi

/-- Derived strict super-SQL quadrature Fisher information and Nagata sensitivity consistency. -/
theorem met_sens_w6_quadrature_beats_sql_matches_derived :
    1 < informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 ∧
      TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, nagataSensitivityTest_consistent⟩
  rw [recorded_visibility_model_quadrature]
  norm_num

/-- Derived quadrature event probability, fringe slope, and all-phase efficiency ceiling at stored visibility. -/
theorem met_sens_s987_quadrature_event_prob_and_slope_matches_derived (phi : ℝ) :
    eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 = 3 / 8 ∧
      eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 = 123 / 100 ∧
      informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) phi ≤ 3 := by
  have hp := event_probability_regular 4 (3 / 4)
    (nagata_four_photon_visibility.value : ℝ) phi (by norm_num) (by norm_num)
    (by norm_num [nagata_four_photon_visibility]) (by norm_num [nagata_four_photon_visibility])
  refine ⟨by norm_num [eventProbability, nagata_four_photon_visibility],
    by norm_num [eventSlope, nagata_four_photon_visibility], ?_⟩
  have hceil := information_efficiency_ceiling 4 (3 / 4)
    (nagata_four_photon_visibility.value : ℝ) phi (by norm_num) (by norm_num) (by norm_num)
    (by norm_num [nagata_four_photon_visibility]) (by norm_num [nagata_four_photon_visibility])
    hp.1 hp.2
  linarith

/-- Derived 1-trial local phase variance and 1σ-lower-visibility quadrature SQL advantage. -/
theorem met_sens_s987_local_variance_and_1sigma_visibility_matches_derived :
    localPhaseVariance 1
      (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
      (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) = 3125 / 20172 ∧
    informationPerPhoton 4 (3 / 4)
      ((nagata_four_photon_visibility.value : ℝ) - (nagata_four_photon_visibility.uncertainty : ℝ)) 0 =
      4332 / 3125 ∧
    1 < informationPerPhoton 4 (3 / 4)
      ((nagata_four_photon_visibility.value : ℝ) - (nagata_four_photon_visibility.uncertainty : ℝ)) 0 := by
  have h1sigma :
      informationPerPhoton 4 (3 / 4)
        ((nagata_four_photon_visibility.value : ℝ) - (nagata_four_photon_visibility.uncertainty : ℝ)) 0 =
        4332 / 3125 := by
    rw [quadrature_information 4 (3 / 4) _ (by norm_num) (by norm_num) (by norm_num)]
    norm_num [nagata_four_photon_visibility]
  refine ⟨?_, h1sigma, ?_⟩
  · rw [localPhaseVariance, variance_count]
    norm_num [eventProbability, eventSlope, nagata_four_photon_visibility]
  · rw [h1sigma]
    norm_num

/-- Derived 1σ-upper-visibility quadrature Fisher information, strict gain over central value, algebraic SQL-beating criterion, and Nagata visibility consistency. -/
theorem met_sens_s991_upper_1sigma_visibility_and_sql_criterion_matches_derived :
    informationPerPhoton 4 (3 / 4)
      ((nagata_four_photon_visibility.value : ℝ) + (nagata_four_photon_visibility.uncertainty : ℝ)) 0 =
      5808 / 3125 ∧
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 <
      informationPerPhoton 4 (3 / 4)
        ((nagata_four_photon_visibility.value : ℝ) + (nagata_four_photon_visibility.uncertainty : ℝ)) 0 ∧
    (2 - (3 / 4 : ℝ) < 4 * (3 / 4) * (nagata_four_photon_visibility.value : ℝ) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have h1sigma_up :
      informationPerPhoton 4 (3 / 4)
        ((nagata_four_photon_visibility.value : ℝ) + (nagata_four_photon_visibility.uncertainty : ℝ)) 0 =
        5808 / 3125 := by
    rw [quadrature_information 4 (3 / 4) _ (by norm_num) (by norm_num) (by norm_num)]
    norm_num [nagata_four_photon_visibility]
  refine ⟨h1sigma_up, ?_, ?_, nagataVisibilityTest_consistent⟩
  · rw [recorded_visibility_model_quadrature, h1sigma_up]
    norm_num
  · exact (quadrature_beats_sql_iff 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ)
      (by norm_num) (by norm_num) (by norm_num)).mp
      met_sens_w6_quadrature_beats_sql_matches_derived.1

/-- Derived single-trial inverse local phase variance identity with quadrature gain, resource-omission controls at η = 1/8 and η = 1, and 4-trial central count variance. -/
theorem met_sens_s991_local_sql_gain_and_resource_controls_matches_derived :
    1 / (1 * 4 * localPhaseVariance 1
      (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
      (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)) = 5043 / 3125 ∧
    informationPerPhoton 4 (1 / 8) 1 0 = 4 / 15 ∧
    informationPerPhoton 4 1 1 0 = 4 ∧
    countVariance (3 / 8) 4 = 15 / 16 := by
  refine ⟨?_, resource_omission_control.1, resource_omission_control.2, ?_⟩
  · rw [met_sens_s987_local_variance_and_1sigma_visibility_matches_derived.1]
    norm_num
  · rw [variance_count]
    norm_num

/-- Derived k-trial local SQL gain invariance (`5043/3125` for all `k > 0`), 4-trial local phase variance (`3125/80688`), fair two-trial control (`1/2`), and Nagata sensitivity consistency. -/
theorem met_sens_s995_k_trial_local_sql_gain_and_two_trial_control_matches_derived :
    (∀ k : ℕ, 0 < k →
      1 / ((k : ℝ) * 4 * localPhaseVariance k
        (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
        (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)) = 5043 / 3125) ∧
    localPhaseVariance 4
      (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
      (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) = 3125 / 80688 ∧
    countVariance (1 / 2) 2 = 1 / 2 ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, fair_two_trial_control.2.2, nagataSensitivityTest_consistent⟩
  · intro k hk
    have hk_ne : (k : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (ne_of_gt hk)
    rw [localPhaseVariance, variance_count,
        (met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).1,
        (met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).2.1]
    field_simp
    ring
  · rw [localPhaseVariance, variance_count,
        (met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).1,
        (met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).2.1]
    norm_num

/-- Derived four-photon bright/dark fringe extremum probabilities (`273/400` at `π/8`, `27/400` at `-π/8`), vanishing fringe-peak slope and Fisher information, and Nagata visibility consistency. -/
theorem met_sens_s995_bright_dark_fringe_probabilities_and_boundary_controls_matches_derived :
    eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 8) = 273 / 400 ∧
    eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (-Real.pi / 8) = 27 / 400 ∧
    eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 8) = 0 ∧
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 8) = 0 ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hslope : eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 8) = 0 := by
    dsimp [eventSlope]
    rw [show (4 : ℝ) * (Real.pi / 8) = Real.pi / 2 by ring, Real.cos_pi_div_two]
    ring
  refine ⟨?_, ?_, hslope, ?_, nagataVisibilityTest_consistent⟩
  · dsimp [eventProbability]
    rw [show (4 : ℝ) * (Real.pi / 8) = Real.pi / 2 by ring, Real.sin_pi_div_two]
    norm_num [nagata_four_photon_visibility]
  · dsimp [eventProbability]
    rw [show (4 : ℝ) * (-Real.pi / 8) = -(Real.pi / 2) by ring, Real.sin_neg, Real.sin_pi_div_two]
    norm_num [nagata_four_photon_visibility]
  · simp [informationPerPhoton, information, score, hslope]

/-- Derived positive half-peak (`φ = π/24`) four-photon event probability (`423/800`), super-SQL Fisher information per photon (`20172/17719 > 1`), and exact quadrature binary log-likelihood scores (`82/25` click, `-246/125` no-click). -/
theorem met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived :
    eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 24) = 423 / 800 ∧
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 24) = 20172 / 17719 ∧
    1 < informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 24) ∧
    score (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
      (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) true = 82 / 25 ∧
    score (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
      (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) false = -246 / 125 := by
  have hp_reg := event_probability_regular 4 (3 / 4)
    (nagata_four_photon_visibility.value : ℝ) (Real.pi / 24)
    (by norm_num) (by norm_num)
    (by norm_num [nagata_four_photon_visibility]) (by norm_num [nagata_four_photon_visibility])
  have hinfo :
      informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 24) =
        20172 / 17719 := by
    rw [information_fringe 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 24)
          (by norm_num) (by norm_num) hp_reg.1 hp_reg.2,
        Real.cos_sq']
    push_cast
    rw [show (4 : ℝ) * (Real.pi / 24) = Real.pi / 6 by ring,
        Real.sin_pi_div_six]
    norm_num [nagata_four_photon_visibility]
  refine ⟨?_, hinfo, by rw [hinfo]; norm_num, ?_, ?_⟩
  · dsimp [eventProbability]
    rw [show (4 : ℝ) * (Real.pi / 24) = Real.pi / 6 by ring, Real.sin_pi_div_six]
    norm_num [nagata_four_photon_visibility]
  · rw [(met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).1,
        (met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).2.1]
    norm_num [score]
  · rw [(met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).1,
        (met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).2.1]
    norm_num [score]

/-- Derived negative half-peak (`φ = -π/24`) event probability (`177/800`), Fisher information per photon (`60516/36757`), strict dark-shift hierarchy `I(π/24) < I(0) < I(-π/24)` at sub-unit efficiency `η = 3/4`, and Nagata sensitivity consistency. -/
theorem met_sens_s999_negative_half_peak_fringe_and_dark_shift_gain_matches_derived :
    eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (-Real.pi / 24) = 177 / 800 ∧
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (-Real.pi / 24) = 60516 / 36757 ∧
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (Real.pi / 24) <
      informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 ∧
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 <
      informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (-Real.pi / 24) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hp_reg := event_probability_regular 4 (3 / 4)
    (nagata_four_photon_visibility.value : ℝ) (-Real.pi / 24)
    (by norm_num) (by norm_num)
    (by norm_num [nagata_four_photon_visibility]) (by norm_num [nagata_four_photon_visibility])
  have hinfo_neg :
      informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (-Real.pi / 24) =
        60516 / 36757 := by
    rw [information_fringe 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (-Real.pi / 24)
          (by norm_num) (by norm_num) hp_reg.1 hp_reg.2,
        Real.cos_sq']
    push_cast
    rw [show (4 : ℝ) * (-Real.pi / 24) = -(Real.pi / 6) by ring,
        Real.sin_neg, Real.sin_pi_div_six]
    norm_num [nagata_four_photon_visibility]
  refine ⟨?_, hinfo_neg, ?_, ?_, nagataSensitivityTest_consistent⟩
  · dsimp [eventProbability]
    rw [show (4 : ℝ) * (-Real.pi / 24) = -(Real.pi / 6) by ring, Real.sin_neg, Real.sin_pi_div_six]
    norm_num [nagata_four_photon_visibility]
  · rw [met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived.2.1,
        recorded_visibility_model_quadrature]
    norm_num
  · rw [recorded_visibility_model_quadrature, hinfo_neg]
    norm_num

/-- Derived trial-count additivity of `countVariance`, zero-mean first moment of the quadrature log-likelihood `score` under `(3/8, 5/8)` outcome weights, rational enclosure `[161/100, 162/100]` of quadrature Fisher information, and Nagata sensitivity consistency. -/
theorem met_sens_s1003_count_variance_linearity_and_quadrature_score_moment_matches_derived :
    (∀ p : ℝ, ∀ k₁ k₂ : ℕ, countVariance p (k₁ + k₂) = countVariance p k₁ + countVariance p k₂) ∧
    (3 / 8 : ℝ) *
      score (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
        (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) true +
    (5 / 8 : ℝ) *
      score (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
        (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) false = 0 ∧
    informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 ∈
      Set.Icc (161 / 100 : ℝ) (162 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, ?_, nagataSensitivityTest_consistent⟩
  · intro p k₁ k₂
    repeat rw [variance_count]
    push_cast
    ring
  · rw [met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived.2.2.2.1,
        met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived.2.2.2.2]
    norm_num
  · rw [recorded_visibility_model_quadrature, Set.mem_Icc]
    norm_num

/-- Derived opposite-phase fringe sum invariance (`P(φ) + P(-φ) = 3/4`), exact 1σ visibility-band Fisher information span (`1476/3125 ∈ [0.47, 0.48]`), and Nagata visibility consistency. -/
theorem met_sens_s1003_fringe_sum_invariance_and_1sigma_information_span_matches_derived :
    (∀ phi : ℝ,
      eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) phi +
        eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (-phi) = 3 / 4) ∧
    informationPerPhoton 4 (3 / 4)
      ((nagata_four_photon_visibility.value : ℝ) + (nagata_four_photon_visibility.uncertainty : ℝ)) 0 -
    informationPerPhoton 4 (3 / 4)
      ((nagata_four_photon_visibility.value : ℝ) - (nagata_four_photon_visibility.uncertainty : ℝ)) 0 =
      1476 / 3125 ∧
    (1476 / 3125 : ℝ) ∈ Set.Icc (47 / 100 : ℝ) (48 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataVisibilityTest_consistent⟩
  · intro phi
    unfold eventProbability
    rw [show (4 : ℕ) * -phi = -((4 : ℕ) * phi) by ring, Real.sin_neg]
    ring
  · rw [met_sens_s991_upper_1sigma_visibility_and_sql_criterion_matches_derived.1,
        met_sens_s987_local_variance_and_1sigma_visibility_matches_derived.2.1]
    norm_num

/-- Derived even phase-reflection symmetry of `eventSlope` (`eventSlope (-φ) = eventSlope φ`), exact quadrature binary log-likelihood score spread (`656/125 ∈ [5.24, 5.25]`), and Nagata sensitivity consistency. -/
theorem met_sens_s1007_opposite_phase_slope_invariance_and_quadrature_score_spread_matches_derived :
    (∀ phi : ℝ,
      eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (-phi) =
        eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) phi) ∧
    score (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
        (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) true -
      score (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
        (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) false = 656 / 125 ∧
    (656 / 125 : ℝ) ∈ Set.Icc (524 / 100 : ℝ) (525 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro phi
    unfold eventSlope
    rw [show (4 : ℕ) * -phi = -((4 : ℕ) * phi) by ring, Real.cos_neg]
  · rw [met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived.2.2.2.1,
        met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived.2.2.2.2]
    norm_num

/-- Derived `π/2`-periodicity of four-photon `eventProbability` (`P(φ + π/2) = P(φ)`), exact 1σ visibility-band Fisher information midpoint (`1014/625`) and convexity excess (`27/3125 ∈ [0.008, 0.009]`) over central quadrature Fisher information, and Nagata visibility consistency. -/
theorem met_sens_s1007_half_period_fringe_invariance_and_1sigma_midpoint_excess_matches_derived :
    (∀ phi : ℝ,
      eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (phi + Real.pi / 2) =
        eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) phi) ∧
    (informationPerPhoton 4 (3 / 4)
        ((nagata_four_photon_visibility.value : ℝ) + (nagata_four_photon_visibility.uncertainty : ℝ)) 0 +
      informationPerPhoton 4 (3 / 4)
        ((nagata_four_photon_visibility.value : ℝ) - (nagata_four_photon_visibility.uncertainty : ℝ)) 0) / 2 -
      informationPerPhoton 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0 = 27 / 3125 ∧
    (27 / 3125 : ℝ) ∈ Set.Icc (8 / 1000 : ℝ) (9 / 1000) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataVisibilityTest_consistent⟩
  · intro phi
    unfold eventProbability
    rw [show (4 : ℕ) * (phi + Real.pi / 2) = (4 : ℕ) * phi + 2 * Real.pi by ring,
        Real.sin_add_two_pi]
  · rw [met_sens_s991_upper_1sigma_visibility_and_sql_criterion_matches_derived.1,
        met_sens_s987_local_variance_and_1sigma_visibility_matches_derived.2.1,
        recorded_visibility_model_quadrature]
    norm_num

/-- Derived `π/2`-periodicity of four-photon `eventSlope` (`eventSlope (φ + π/2) = eventSlope φ`), exact upper-to-lower 1σ quadrature Fisher information ratio (`484/361 ∈ [1.34, 1.35]`), and Nagata sensitivity consistency. -/
theorem met_sens_s1011_slope_shift_matches_derived :
    (∀ phi : ℝ,
      eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (phi + Real.pi / 2) =
        eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) phi) ∧
    informationPerPhoton 4 (3 / 4)
      ((nagata_four_photon_visibility.value : ℝ) + (nagata_four_photon_visibility.uncertainty : ℝ)) 0 /
    informationPerPhoton 4 (3 / 4)
      ((nagata_four_photon_visibility.value : ℝ) - (nagata_four_photon_visibility.uncertainty : ℝ)) 0 =
      484 / 361 ∧
    (484 / 361 : ℝ) ∈ Set.Icc (134 / 100 : ℝ) (135 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro phi
    unfold eventSlope
    rw [show (4 : ℕ) * (phi + Real.pi / 2) = (4 : ℕ) * phi + 2 * Real.pi by ring,
        Real.cos_add_two_pi]
  · rw [met_sens_s991_upper_1sigma_visibility_and_sql_criterion_matches_derived.1,
        met_sens_s987_local_variance_and_1sigma_visibility_matches_derived.2.1]
    norm_num

/-- Derived `π/4` half-period anti-periodicity of four-photon `eventProbability` (`P(φ + π/4) + P(φ) = 3/4`), exact quadrature binary log-likelihood score product (`-20172/3125 ∈ [-6.46, -6.45]`), and Nagata visibility consistency. -/
theorem met_sens_s1011_fringe_anti_matches_derived :
    (∀ phi : ℝ,
      eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) (phi + Real.pi / 4) +
        eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) phi = 3 / 4) ∧
    score (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
        (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) true *
      score (eventProbability 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0)
        (eventSlope 4 (3 / 4) (nagata_four_photon_visibility.value : ℝ) 0) false = -20172 / 3125 ∧
    (-20172 / 3125 : ℝ) ∈ Set.Icc (-646 / 100 : ℝ) (-645 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataVisibilityTest_consistent⟩
  · intro phi
    unfold eventProbability
    rw [show (4 : ℕ) * (phi + Real.pi / 4) = (4 : ℕ) * phi + Real.pi by ring,
        Real.sin_add_pi]
    ring
  · rw [met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived.2.2.2.1,
        met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived.2.2.2.2]
    norm_num

#check quadrature_gain_in_stored_interval
#check stored_visibility_low_efficiency_control
#check metrology_quadrature_info_matches_derived
#check metrology_quadrature_gain_matches_derived
#check met_sens_w6_low_efficiency_ceiling_matches_derived
#check met_sens_w6_quadrature_beats_sql_matches_derived
#check met_sens_s987_quadrature_event_prob_and_slope_matches_derived
#check met_sens_s987_local_variance_and_1sigma_visibility_matches_derived
#check met_sens_s991_upper_1sigma_visibility_and_sql_criterion_matches_derived
#check met_sens_s991_local_sql_gain_and_resource_controls_matches_derived
#check met_sens_s995_k_trial_local_sql_gain_and_two_trial_control_matches_derived
#check met_sens_s995_bright_dark_fringe_probabilities_and_boundary_controls_matches_derived
#check met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived
#check met_sens_s999_negative_half_peak_fringe_and_dark_shift_gain_matches_derived
#check met_sens_s1003_count_variance_linearity_and_quadrature_score_moment_matches_derived
#check met_sens_s1003_fringe_sum_invariance_and_1sigma_information_span_matches_derived
#check met_sens_s1007_opposite_phase_slope_invariance_and_quadrature_score_spread_matches_derived
#check met_sens_s1007_half_period_fringe_invariance_and_1sigma_midpoint_excess_matches_derived
#check met_sens_s1011_slope_shift_matches_derived
#check met_sens_s1011_fringe_anti_matches_derived
assert_pure_kernel recorded_visibility_model_quadrature
assert_pure_kernel quadrature_gain_in_stored_interval
assert_pure_kernel stored_visibility_low_efficiency_control
assert_pure_kernel metrology_quadrature_info_matches_derived
assert_pure_kernel metrology_quadrature_gain_matches_derived
assert_pure_kernel met_sens_w6_low_efficiency_ceiling_matches_derived
assert_pure_kernel met_sens_w6_quadrature_beats_sql_matches_derived
assert_pure_kernel met_sens_s987_quadrature_event_prob_and_slope_matches_derived
assert_pure_kernel met_sens_s987_local_variance_and_1sigma_visibility_matches_derived
assert_pure_kernel met_sens_s991_upper_1sigma_visibility_and_sql_criterion_matches_derived
assert_pure_kernel met_sens_s991_local_sql_gain_and_resource_controls_matches_derived
assert_pure_kernel met_sens_s995_k_trial_local_sql_gain_and_two_trial_control_matches_derived
assert_pure_kernel met_sens_s995_bright_dark_fringe_probabilities_and_boundary_controls_matches_derived
assert_pure_kernel met_sens_s999_positive_half_peak_fringe_and_quadrature_score_matches_derived
assert_pure_kernel met_sens_s999_negative_half_peak_fringe_and_dark_shift_gain_matches_derived
assert_pure_kernel met_sens_s1003_count_variance_linearity_and_quadrature_score_moment_matches_derived
assert_pure_kernel met_sens_s1003_fringe_sum_invariance_and_1sigma_information_span_matches_derived
assert_pure_kernel met_sens_s1007_opposite_phase_slope_invariance_and_quadrature_score_spread_matches_derived
assert_pure_kernel met_sens_s1007_half_period_fringe_invariance_and_1sigma_midpoint_excess_matches_derived
assert_pure_kernel met_sens_s1011_slope_shift_matches_derived
assert_pure_kernel met_sens_s1011_fringe_anti_matches_derived

end PhysProof.MetrologySensitivityBridge
