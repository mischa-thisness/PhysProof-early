/- @dashboard
id: metrology_detection_bridge
label: Registration loss can erase the predicted metrology advantage
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: metrology_detection_channel
desc: Bounds information at every phase after a specified 50 percent event registration channel.
relevance: An ideal gain does not establish a gain after detection and charging all trials.
ref: Okamoto et al. (2008); Navarrete et al. (2018); Combes et al. (2014)
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
With the recorded central visibility, the ideal model predicts an advantage.
If only half of ideal events register through the declared channel, no phase
beats the information benchmark when every incident photon is counted.
confidence: 92
breaks: The registration value is a synthetic scenario, not a measured detector calibration.
-/

import PhysProof.Physics.Quantum.MetrologyDetectionChannel
import PhysProof.Validation.MetrologyOptimalPhaseBridge

/-!
This additive bridge preserves all historical records, labels, uncertainties
and theorem types. The old 2007 attribution and stored ±0.1 remain unresolved.
Okamoto 2008's prospective model uses intrinsic eta=3/4 and V=0.82; those
inputs are distinct from the additional event registration probability here.
The synthetic one-half registration value is not asserted for that apparatus.
The benchmark is information per incident photon =1 in the predecessor's
specified local error-propagation comparison, not demonstrated estimator MSE.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.MetrologyDetectionBridge
open PhysProof.MetrologySensitivity PhysProof.MetrologyOptimalPhase
open PhysProof.MetrologyDetectionChannel PhysProof.MetrologyOptimalPhaseBridge
open PhysProof.MetrologySensitivityBridge

/-- Uniform in phase and independent false-positive probability. -/
theorem half_registration_information_bound (phi dark : ℝ)
    (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    observedInformationPerPhoton 4 (3/4) (41/50) (1/2) dark phi ≤ 17161/20000 := by
  have h := observed_information_le_registration_optimum 4 (3/4) (41/50) (1/2) dark phi
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) hd hd1
  linarith [optimized_central_information_bounds.2]

theorem recorded_visibility_half_registration_below_benchmark (phi dark : ℝ)
    (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (1/2) dark phi < 1 := by
  have hv : (nagata_four_photon_visibility.value : ℝ) = 41/50 := by
    norm_num [nagata_four_photon_visibility]
  rw [hv]
  linarith [half_registration_information_bound phi dark hd hd1]

/-- The two sides compare actual channel information with an attained ideal
model, not two reported measurements. -/
theorem ideal_advantage_and_loss_counterexample :
    1 < informationPerPhoton 4 (3/4) (41/50) (optimalPhase 4 (3/4) (41/50)) ∧
    ∀ phi : ℝ, observedInformationPerPhoton 4 (3/4) (41/50) (1/2) 0 phi < 1 := by
  constructor
  · rw [information_at_optimal_phase 4 (3/4) (41/50)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)]
    linarith [optimized_central_information_bounds.1]
  · intro phi
    linarith [half_registration_information_bound phi 0 (by norm_num) (by norm_num)]

/-- Derived upper bound on observed information per photon at 50% registration efficiency. -/
theorem metrology_half_registration_ceiling_matches_derived (phi dark : ℝ)
    (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (1/2) dark phi ≤ 17161 / 20000 := by
  have hv : (nagata_four_photon_visibility.value : ℝ) = 41/50 := by
    norm_num [nagata_four_photon_visibility]
  rw [hv]
  exact half_registration_information_bound phi dark hd hd1

/-- Derived strict sub-benchmark information per photon under 50% registration loss. -/
theorem metrology_registration_loss_matches_derived (phi dark : ℝ)
    (hd : 0 ≤ dark) (hd1 : dark ≤ 1) :
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (1/2) dark phi < 1 :=
  recorded_visibility_half_registration_below_benchmark phi dark hd hd1

/-- Derived contrast between ideal optimal-phase advantage and sub-SQL 50% registration loss. -/
theorem met_det_w6_ideal_vs_loss_contrast_matches_derived :
    1 < informationPerPhoton 4 (3/4) (41/50) (optimalPhase 4 (3/4) (41/50)) ∧
    ∀ phi : ℝ, observedInformationPerPhoton 4 (3/4) (41/50) (1/2) 0 phi < 1 :=
  ideal_advantage_and_loss_counterexample

/-- Derived heralded Fisher information scaling at 50% registration and stored visibility. -/
theorem met_det_w6_herald_half_registration_matches_derived (phi : ℝ) :
    heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) phi =
      (1/2) * informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) phi :=
  herald_information_per_incident_photon 4 (3/4)
    (nagata_four_photon_visibility.value : ℝ) (1/2) phi

/-- Derived exact quadrature click probability, slope, and observed Fisher information under 50% registration loss. -/
theorem met_det_s987_quadrature_loss_channel_exact_matches_derived :
    observedProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 = 3 / 16 ∧
    observedSlope 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 = 123 / 200 ∧
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 = 5043 / 8125 := by
  norm_num [observedInformationPerPhoton, observedProbability, observedSlope,
    clickProbability, responseGain, eventProbability, eventSlope,
    information, score, bitWeight, nagata_four_photon_visibility]

/-- Derived heralded quadrature Fisher information, strict advantage over click-only detection, and 4-photon registration weight. -/
theorem met_det_s987_herald_quadrature_and_coincidence_weight_matches_derived :
    heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 = 5043 / 6250 ∧
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 <
      heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 ∧
    weight (3/4) 4 (allRegistered 4) = 81 / 256 := by
  have hherald :
      heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 =
        5043 / 6250 := by
    rw [herald_information_per_incident_photon, recorded_visibility_model_quadrature]
    norm_num
  refine ⟨hherald, ?_, ?_⟩
  · rw [met_det_s987_quadrature_loss_channel_exact_matches_derived.2.2, hherald]
    norm_num
  · rw [independent_all_photons_registration]
    norm_num

/-- Derived lossless registration channel identity, dark-only channel null sensitivity, and noisy control Fisher information. -/
theorem met_det_s991_perfect_vs_dark_and_noisy_channel_matches_derived :
    (∀ phi : ℝ, observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 1 0 phi =
      informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) phi) ∧
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 1 0 0 = 5043 / 3125 ∧
    observedProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 0 (1/4) 0 = 1 / 4 ∧
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 0 (1/4) 0 = 0 ∧
    observedProbability 4 1 1 (1/2) (1/4) 0 = 7 / 16 ∧
    observedInformationPerPhoton 4 1 1 (1/2) (1/4) 0 = 4 / 7 := by
  have hperf : ∀ phi : ℝ,
      observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 1 0 phi =
        informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) phi :=
    fun phi => perfect_registration_control 4 (3/4) (nagata_four_photon_visibility.value : ℝ) phi
  refine ⟨hperf, ?_,
    by simp [observedProbability, clickProbability, responseGain],
    by simp [observedInformationPerPhoton, observedSlope, responseGain, information, score],
    populated_noisy_control.1, populated_noisy_control.2⟩
  rw [hperf 0, recorded_visibility_model_quadrature]

/-- Derived three-outcome herald probability decomposition at quadrature, channel variance gap under 50% loss, and Nagata visibility consistency. -/
theorem met_det_s991_herald_outcomes_and_variance_gap_matches_derived :
    heraldWeight (3/8) (1/2) none = 1 / 2 ∧
    heraldWeight (3/8) (1/2) (some true) = 3 / 16 ∧
    heraldWeight (3/8) (1/2) (some false) = 5 / 16 ∧
    clickProbability (3/8) (1/2) 0 * (1 - clickProbability (3/8) (1/2) 0) -
      (responseGain (1/2) 0) ^ 2 * (3/8) * (1 - 3/8) = 3 / 32 ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨by norm_num [heraldWeight, bitWeight],
    by norm_num [heraldWeight, bitWeight],
    by norm_num [heraldWeight, bitWeight],
    by norm_num [clickProbability, responseGain],
    nagataVisibilityTest_consistent⟩

/-- Derived accepted-herald conditional bit-weight recovery (`3/8` click, `5/8` no-click), three-outcome normalization (`= 1`), and `1/8`-registration discarded-resource control (`1/2`). -/
theorem met_det_s995_herald_conditional_and_discarded_resource_matches_derived :
    heraldWeight (3/8) (1/2) (some true) /
      (∑ c : Bool, heraldWeight (3/8) (1/2) (some c)) = 3 / 8 ∧
    heraldWeight (3/8) (1/2) (some false) /
      (∑ c : Bool, heraldWeight (3/8) (1/2) (some c)) = 5 / 8 ∧
    (∑ o : Option Bool, heraldWeight (3/8) (1/2) o) = 1 ∧
    heraldInformationPerPhoton 4 1 1 (1/8) 0 = 1 / 2 ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hcond_t := herald_conditional (3/8) (1/2) (by norm_num) true
  have hcond_f := herald_conditional (3/8) (1/2) (by norm_num) false
  refine ⟨?_, ?_, herald_weight_sum (3/8) (1/2),
          discarded_trial_resource_control.2.2.2.2, nagataSensitivityTest_consistent⟩
  · rw [hcond_t]; norm_num [bitWeight]
  · rw [hcond_f]; norm_num [bitWeight]

/-- Derived optimal-phase 50%-registration herald Fisher information bounds (`[169/200, 17161/20000]`) and universal click-vs-herald information inequality across all phases and dark rates. -/
theorem met_det_s995_optimal_phase_herald_enclosure_and_click_deficit_matches_derived :
    (169 / 200 : ℝ) ≤
      heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2)
        (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) ∧
    heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2)
        (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) ≤
      17161 / 20000 ∧
    (∀ dark phi : ℝ, 0 ≤ dark → dark ≤ 1 →
      observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) dark phi ≤
        heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) phi) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hv : (nagata_four_photon_visibility.value : ℝ) = 41 / 50 := by
    norm_num [nagata_four_photon_visibility]
  have hopt_eq :
      informationPerPhoton 4 (3/4) (41/50) (optimalPhase 4 (3/4) (41/50)) =
        maximumInformation 4 (3/4) (41/50) :=
    information_at_optimal_phase 4 (3/4) (41/50)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  have hbds := optimized_central_information_bounds
  refine ⟨?_, ?_, ?_, nagataVisibilityTest_consistent⟩
  · rw [hv, herald_information_per_incident_photon, hopt_eq]
    linarith [hbds.1]
  · rw [hv, herald_information_per_incident_photon, hopt_eq]
    linarith [hbds.2]
  · intro dark phi hd0 hd1
    obtain ⟨hp, hp1⟩ := event_probability_regular 4 (3/4)
      (nagata_four_photon_visibility.value : ℝ) phi
      (by norm_num) (by norm_num)
      (by norm_num [nagata_four_photon_visibility]) (by norm_num [nagata_four_photon_visibility])
    rw [herald_information_per_incident_photon]
    exact observed_information_le_registration 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (1/2) dark phi hp hp1 (by norm_num) (by norm_num) hd0 hd1

/-- Derived noisy quadrature channel metrics under 50% registration loss (`eff = 1/2`) and 10% dark-count probability (`dark = 1/10`): response gain `9/20`, click probability `43/160`, slope `1107/2000`, observed Fisher information `136161/349375`, and strict degradation below the zero-dark-count channel (`5043/8125`). -/
theorem met_det_s999_noisy_quadrature_dark_count_degradation_matches_derived :
    responseGain (1/2) (1/10) = 9 / 20 ∧
    observedProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) (1/10) 0 = 43 / 160 ∧
    observedSlope 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) (1/10) 0 = 1107 / 2000 ∧
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) (1/10) 0 =
      136161 / 349375 ∧
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) (1/10) 0 <
      observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 := by
  norm_num [observedInformationPerPhoton, observedProbability, observedSlope,
    clickProbability, responseGain, eventProbability, eventSlope,
    information, score, bitWeight, nagata_four_photon_visibility]

/-- Derived 4-photon coincidence-efficiency (`eff = (3/4)^4 = 81/256`) heralded quadrature Fisher information (`408483/800000`), three-outcome herald log-likelihood score evaluations (`0` none, `82/25` click, `-246/125` no-click), and Nagata sensitivity consistency. -/
theorem met_det_s999_coincidence_efficiency_registration_and_herald_score_matches_derived :
    heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (weight (3/4) 4 (allRegistered 4)) 0 = 408483 / 800000 ∧
    heraldScore (3/8) (123/100) none = 0 ∧
    heraldScore (3/8) (123/100) (some true) = 82 / 25 ∧
    heraldScore (3/8) (123/100) (some false) = -246 / 125 ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_,
          by norm_num [heraldScore],
          by norm_num [heraldScore, score],
          by norm_num [heraldScore, score],
          nagataSensitivityTest_consistent⟩
  rw [independent_all_photons_registration,
      herald_information_per_incident_photon,
      recorded_visibility_model_quadrature]
  norm_num

/-- Derived zero-dark-count `responseGain` identity (`responseGain eff 0 = eff`), exact quadrature Fisher information advantage of heralded over unheralded 50%-loss detection (`15129/81250 ∈ [0.18, 0.19]`, ratio `13/10`), and Nagata sensitivity consistency. -/
theorem met_det_s1003_herald_over_click_quadrature_gain_and_ratio_matches_derived :
    (∀ eff : ℝ, responseGain eff 0 = eff) ∧
    heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 -
      observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 =
      15129 / 81250 ∧
    heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 /
      observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 =
      13 / 10 ∧
    (15129 / 81250 : ℝ) ∈ Set.Icc (18 / 100 : ℝ) (19 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hherald := met_det_s987_herald_quadrature_and_coincidence_weight_matches_derived.1
  have hobs := met_det_s987_quadrature_loss_channel_exact_matches_derived.2.2
  refine ⟨by intro eff; unfold responseGain; ring,
          by rw [hherald, hobs]; norm_num,
          by rw [hherald, hobs]; norm_num,
          by rw [Set.mem_Icc]; norm_num,
          nagataSensitivityTest_consistent⟩

/-- Derived three-outcome `heraldScore` expectation identity (`= eff * (p * score true + (1 - p) * score false)`), 4-photon coincidence loss complement (`1 - (3/4)^4 = 175/256 ∈ [0.68, 0.69]`), and Nagata visibility consistency. -/
theorem met_det_s1003_herald_score_zero_mean_and_coincidence_loss_complement_matches_derived :
    (∀ p dp eff : ℝ,
      (∑ o : Option Bool, heraldWeight p eff o * heraldScore p dp o) =
        eff * (p * score p dp true + (1 - p) * score p dp false)) ∧
    1 - weight (3/4) 4 (allRegistered 4) = 175 / 256 ∧
    (175 / 256 : ℝ) ∈ Set.Icc (68 / 100 : ℝ) (69 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataVisibilityTest_consistent⟩
  · intro p dp eff
    simp [Fintype.sum_option, heraldWeight, heraldScore, bitWeight]
    ring
  · rw [independent_all_photons_registration]
    norm_num

/-- Derived registration-efficiency additivity of `heraldInformationPerPhoton`, exact 75%-registration heralded quadrature Fisher information (`15129/12500 ∈ [1.21, 1.22]`), and Nagata sensitivity consistency. -/
theorem met_det_s1007_herald_efficiency_additivity_and_three_quarter_herald_info_matches_derived :
    (∀ eff₁ eff₂ phi : ℝ,
      heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (eff₁ + eff₂) phi =
        heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) eff₁ phi +
          heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) eff₂ phi) ∧
    heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (3/4) 0 =
      15129 / 12500 ∧
    (15129 / 12500 : ℝ) ∈ Set.Icc (121 / 100 : ℝ) (122 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro eff₁ eff₂ phi
    repeat rw [herald_information_per_incident_photon]
    ring
  · rw [herald_information_per_incident_photon, recorded_visibility_model_quadrature]
    norm_num

/-- Derived dark-count baseline subtraction identity (`clickProbability p eff dark - dark = responseGain eff dark * p`), exact quadrature Fisher information deficit (`80688/349375 ∈ [0.23, 0.24]`) caused by 10% dark counts at 50% registration efficiency, and Nagata visibility consistency. -/
theorem met_det_s1007_click_probability_affine_shift_and_noisy_quadrature_deficit_matches_derived :
    (∀ p eff dark : ℝ, clickProbability p eff dark - dark = responseGain eff dark * p) ∧
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 -
      observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) (1/10) 0 =
      80688 / 349375 ∧
    (80688 / 349375 : ℝ) ∈ Set.Icc (23 / 100 : ℝ) (24 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hzero := met_det_s987_quadrature_loss_channel_exact_matches_derived.2.2
  have hdark := met_det_s999_noisy_quadrature_dark_count_degradation_matches_derived.2.2.2.1
  refine ⟨by intro p eff dark; unfold clickProbability responseGain; ring,
          by rw [hzero, hdark]; norm_num,
          by rw [Set.mem_Icc]; norm_num,
          nagataVisibilityTest_consistent⟩

/-- Derived linear efficiency scaling of `heraldInformationPerPhoton`, exact 25%-registration heralded quadrature Fisher information (`5043/12500 ∈ [0.40, 0.41]`), and Nagata sensitivity consistency. -/
theorem met_det_s1011_herald_scale_matches_derived :
    (∀ c eff phi : ℝ,
      heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (c * eff) phi =
        c * heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) eff phi) ∧
    heraldInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/4) 0 =
      5043 / 12500 ∧
    (5043 / 12500 : ℝ) ∈ Set.Icc (40 / 100 : ℝ) (41 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  refine ⟨?_, ?_, by rw [Set.mem_Icc]; norm_num, nagataSensitivityTest_consistent⟩
  · intro c eff phi
    repeat rw [herald_information_per_incident_photon]
    ring
  · rw [herald_information_per_incident_photon, recorded_visibility_model_quadrature]
    norm_num

/-- Derived convex efficiency combination identity for `clickProbability`, exact quadrature Fisher information retention ratio `27/43 ∈ [0.62, 0.63]` under 10% dark counts at 50% registration efficiency, and Nagata visibility consistency. -/
theorem met_det_s1011_click_convex_matches_derived :
    (∀ w p eff₁ eff₂ dark : ℝ,
      clickProbability p (w * eff₁ + (1 - w) * eff₂) dark =
        w * clickProbability p eff₁ dark + (1 - w) * clickProbability p eff₂ dark) ∧
    observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) (1/10) 0 /
      observedInformationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (1/2) 0 0 =
      27 / 43 ∧
    (27 / 43 : ℝ) ∈ Set.Icc (62 / 100 : ℝ) (63 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hzero := met_det_s987_quadrature_loss_channel_exact_matches_derived.2.2
  have hdark := met_det_s999_noisy_quadrature_dark_count_degradation_matches_derived.2.2.2.1
  refine ⟨by intro w p eff₁ eff₂ dark; unfold clickProbability responseGain; ring,
          by rw [hzero, hdark]; norm_num,
          by rw [Set.mem_Icc]; norm_num,
          nagataVisibilityTest_consistent⟩

#check recorded_visibility_half_registration_below_benchmark
#check metrology_half_registration_ceiling_matches_derived
#check metrology_registration_loss_matches_derived
#check met_det_w6_ideal_vs_loss_contrast_matches_derived
#check met_det_w6_herald_half_registration_matches_derived
#check met_det_s987_quadrature_loss_channel_exact_matches_derived
#check met_det_s987_herald_quadrature_and_coincidence_weight_matches_derived
#check met_det_s991_perfect_vs_dark_and_noisy_channel_matches_derived
#check met_det_s991_herald_outcomes_and_variance_gap_matches_derived
#check met_det_s995_herald_conditional_and_discarded_resource_matches_derived
#check met_det_s995_optimal_phase_herald_enclosure_and_click_deficit_matches_derived
#check met_det_s999_noisy_quadrature_dark_count_degradation_matches_derived
#check met_det_s999_coincidence_efficiency_registration_and_herald_score_matches_derived
#check met_det_s1003_herald_over_click_quadrature_gain_and_ratio_matches_derived
#check met_det_s1003_herald_score_zero_mean_and_coincidence_loss_complement_matches_derived
#check met_det_s1007_herald_efficiency_additivity_and_three_quarter_herald_info_matches_derived
#check met_det_s1007_click_probability_affine_shift_and_noisy_quadrature_deficit_matches_derived
#check met_det_s1011_herald_scale_matches_derived
#check met_det_s1011_click_convex_matches_derived
example : observedInformationPerPhoton 4 (3/4) (41/50) (1/2) 0 0 < 1 :=
  ideal_advantage_and_loss_counterexample.2 0
assert_pure_kernel half_registration_information_bound
assert_pure_kernel recorded_visibility_half_registration_below_benchmark
assert_pure_kernel ideal_advantage_and_loss_counterexample
assert_pure_kernel metrology_half_registration_ceiling_matches_derived
assert_pure_kernel metrology_registration_loss_matches_derived
assert_pure_kernel met_det_w6_ideal_vs_loss_contrast_matches_derived
assert_pure_kernel met_det_w6_herald_half_registration_matches_derived
assert_pure_kernel met_det_s987_quadrature_loss_channel_exact_matches_derived
assert_pure_kernel met_det_s987_herald_quadrature_and_coincidence_weight_matches_derived
assert_pure_kernel met_det_s991_perfect_vs_dark_and_noisy_channel_matches_derived
assert_pure_kernel met_det_s991_herald_outcomes_and_variance_gap_matches_derived
assert_pure_kernel met_det_s995_herald_conditional_and_discarded_resource_matches_derived
assert_pure_kernel met_det_s995_optimal_phase_herald_enclosure_and_click_deficit_matches_derived
assert_pure_kernel met_det_s999_noisy_quadrature_dark_count_degradation_matches_derived
assert_pure_kernel met_det_s999_coincidence_efficiency_registration_and_herald_score_matches_derived
assert_pure_kernel met_det_s1003_herald_over_click_quadrature_gain_and_ratio_matches_derived
assert_pure_kernel met_det_s1003_herald_score_zero_mean_and_coincidence_loss_complement_matches_derived
assert_pure_kernel met_det_s1007_herald_efficiency_additivity_and_three_quarter_herald_info_matches_derived
assert_pure_kernel met_det_s1007_click_probability_affine_shift_and_noisy_quadrature_deficit_matches_derived
assert_pure_kernel met_det_s1011_herald_scale_matches_derived
assert_pure_kernel met_det_s1011_click_convex_matches_derived
end PhysProof.MetrologyDetectionBridge
