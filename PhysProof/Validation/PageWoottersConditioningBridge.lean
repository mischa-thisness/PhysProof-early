/- @dashboard
id: page_wootters_conditioning_bridge
label: Relational fringe contrast and clock coarsening
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: page_wootters_conditioning
desc: Links derived conditional-probability extrema to contrast and the preserved ideal ceiling.
relevance: Erasing clock outcomes removes the fringe while preserving global stationarity.
ref: Moreva et al., Time from quantum entanglement: an experimental illustration (2014)
url: https://arxiv.org/abs/1310.4691
-/

/- PLAIN
Erasing timestamps from a sequence of pictures can hide its motion when all
the pictures are averaged together. The two clock outcomes here likewise give
a flat probability when their labels are discarded. Keeping the labels reveals
the ideal fringe; inspecting the complete pair instead tests its global fidelity.
confidence: 78
breaks: The analogy omits coherent quantum projections and the laboratory two-time clock estimator.
-/

import PhysProof.Physics.Quantum.PageWoottersConditioning
import PhysProof.Validation.PageWoottersTimeEmergenceTest

/-!
# Conditional probabilities and observable contrast for the finite clock model

The ideal internal-observer fringe is derived from clock projection and Born
normalization in `PageWoottersConditioning`, not postulated as a cosine. This
bridge identifies its extrema and its contrast with the preserved ceiling row.
The external super-observer's ideal pure-state fidelity is a different observable.

The older `PageWoottersTimeEmergenceTest` reverses these observer labels and
calls the fidelity a reduced-state test. Moreva et al., arXiv:1310.4691,
abstract and Fig. 3 describe internal conditional evolution and external GLOBAL
state tomography. We preserve that older file bytewise, including all numerical
measurements. Neither its 0.85 ± 0.10 nor its 0.95 ± 0.05 has been authenticated
by this derivation; their precise source provenance remains an owner decision.

The continuous ideal projections here implement the finite model in equations
(1–2). They do not reproduce the GPPT two-time estimator or the experimental
clock's coarse resolution, losses, tomography, and separately calibrated delays.
The forgotten-clock control proves why a low observed contrast alone cannot
falsify every instance of this model without a response/resolution assumption.
Primary source: https://arxiv.org/html/1310.4691v1 .
-/

set_option autoImplicit false

namespace PhysProof.PageWoottersConditioningBridge

open Quantum.PageWoottersConditioning

noncomputable section

/-- Absolute contrast between two nonnegative readings. A positive sum is required
for an operational reading. These two angles are proved to be the ideal extrema. -/
def readoutContrast (f : ℝ → ℝ) : ℝ :=
  |f (Real.pi / 2) - f 0| / (f (Real.pi / 2) + f 0)

/-- A generic intensity bound, separate from the model-specific saturation result. -/
theorem contrast_range (f : ℝ → ℝ) (h₁ : 0 ≤ f (Real.pi / 2))
    (h₀ : 0 ≤ f 0) (hpos : 0 < f (Real.pi / 2) + f 0) :
    0 ≤ readoutContrast f ∧ readoutContrast f ≤ 1 := by
  refine ⟨div_nonneg (abs_nonneg _) hpos.le, ?_⟩
  apply (div_le_one hpos).2
  exact abs_le.2 ⟨by linarith, by linarith⟩

/-- Probabilities at every clock angle lie between the attained endpoint values. -/
theorem ideal_fringe_extrema (θ : ℝ) :
    conditionalProb singlet (clockKet 0) 0 ≤ conditionalProb singlet (clockKet θ) 0 ∧
    conditionalProb singlet (clockKet θ) 0 ≤
      conditionalProb singlet (clockKet (Real.pi / 2)) 0 := by
  simp only [singlet_prob_H, Real.sin_zero, Real.sin_pi_div_two, zero_pow (by decide : 2 ≠ 0),
    one_pow]
  constructor
  · positivity
  · nlinarith [Real.sin_sq_add_cos_sq θ, sq_nonneg (Real.cos θ)]

/-- The empirical metadata is untouched; this equality links only its theoretical
ceiling to the contrast derived from the ideal singlet's conditional probabilities. -/
theorem ideal_contrast_matches_preserved_ceiling :
    readoutContrast (fun θ => conditionalProb singlet (clockKet θ) 0) =
      (page_wootters_qm_ceiling.value : ℝ) := by
  norm_num [readoutContrast, singlet_prob_H, page_wootters_qm_ceiling]

/-- The ideal external/global observable is fidelity with the initial singlet. -/
theorem external_global_stationarity (θ : ℝ) :
    fidelity singlet (evolve (rotation θ) (rotation θ) singlet) = 1 :=
  stationary_fidelity θ

/-- Coarsening the two clock outcomes removes the contrast while preserving
both a normalized populated state and exact global stationarity. -/
theorem coarse_clock_zero_contrast :
    mass singlet = 1 ∧
    (∀ θ : ℝ, evolve (rotation θ) (rotation θ) singlet = singlet) ∧
    readoutContrast (fun θ => forgottenClockProb singlet θ 0) = 0 := by
  refine ⟨singlet_normalized, singlet_stationary, ?_⟩
  norm_num [readoutContrast, forgotten_clock_flat]

/-- The coarse readout still has positive normalization and a positive contrast
normalizer; its zero contrast is not caused by a zero-count denominator. -/
theorem coarse_clock_nonzero_denominators (θ : ℝ) :
    clockMass singlet (clockKet θ) + clockMass singlet (systemKet θ) = 1 ∧
    forgottenClockProb singlet (Real.pi / 2) 0 + forgottenClockProb singlet 0 0 = 1 := by
  norm_num [singlet_clockMass, second_clockMass, forgotten_clock_flat]

/-- Derived ideal conditional fringe contrast matches the preserved QM ceiling 1. -/
theorem pw_ideal_contrast_ceiling_matches_derived :
    readoutContrast (fun θ => conditionalProb singlet (clockKet θ) 0) =
      (page_wootters_qm_ceiling.value : ℝ) ∧
    readoutContrast (fun θ => conditionalProb singlet (clockKet θ) 0) = 1 :=
  ⟨ideal_contrast_matches_preserved_ceiling,
    by norm_num [readoutContrast, singlet_prob_H]⟩

/-- Derived forgotten-clock coarse readout erases fringe contrast on a normalized singlet. -/
theorem pw_coarse_clock_erasure_matches_derived :
    readoutContrast (fun θ => forgottenClockProb singlet θ 0) = 0 ∧ mass singlet = 1 :=
  ⟨coarse_clock_zero_contrast.2.2, coarse_clock_zero_contrast.1⟩

/-- Derived conditional fringe extrema and unit external global stationarity fidelity. -/
theorem pw_cond_w6_fringe_extrema_and_stationarity_matches_derived (θ : ℝ) :
    (conditionalProb singlet (clockKet 0) 0 ≤ conditionalProb singlet (clockKet θ) 0 ∧
      conditionalProb singlet (clockKet θ) 0 ≤
        conditionalProb singlet (clockKet (Real.pi / 2)) 0) ∧
    fidelity singlet (evolve (rotation θ) (rotation θ) singlet) =
      (page_wootters_qm_ceiling.value : ℝ) := by
  refine ⟨ideal_fringe_extrema θ, ?_⟩
  rw [external_global_stationarity θ]
  norm_num [page_wootters_qm_ceiling_value]

/-- Derived positive clock-basis mass normalization and forgotten-clock readout sum. -/
theorem pw_cond_w6_coarse_clock_normalization_matches_derived (θ : ℝ) :
    clockMass singlet (clockKet θ) + clockMass singlet (systemKet θ) = 1 ∧
      forgottenClockProb singlet (Real.pi / 2) 0 + forgottenClockProb singlet 0 0 = 1 :=
  coarse_clock_nonzero_denominators θ

/-- Derived V-polarization conditional fringe contrast, H/V complementarity, and half clock mass. -/
theorem pw_cond_s987_vertical_branch_contrast_and_complementarity_matches_derived (θ : ℝ) :
    readoutContrast (fun φ => conditionalProb singlet (clockKet φ) 1) =
      (page_wootters_qm_ceiling.value : ℝ) ∧
    conditionalProb singlet (clockKet θ) 0 + conditionalProb singlet (clockKet θ) 1 =
      (page_wootters_qm_ceiling.value : ℝ) ∧
    clockMass singlet (clockKet θ) = 1 / 2 := by
  refine ⟨?_, ?_, singlet_clockMass θ⟩
  · norm_num [readoutContrast, singlet_prob_V, page_wootters_qm_ceiling]
  · rw [(conditional_distribution θ).2.2, page_wootters_qm_ceiling_value]

/-- Derived separable stationary zero-contrast control, unequal-generator fidelity loss,
    and 1σ ceiling bound. -/
theorem pw_cond_s987_separable_stationary_vs_unequal_generator_matches_derived (θ : ℝ) :
    evolve (rotation θ) (rotation θ) productEigen = productEigen ∧
    readoutContrast (fun φ => conditionalProb productEigen (clockKet φ) 0) = 0 ∧
    fidelity singlet (evolve (rotation (Real.pi / 2)) (rotation 0) singlet) = 0 ∧
    (moreva_2014_external_visibility.value : ℝ) +
      (moreva_2014_external_visibility.uncertainty : ℝ) ≤
      readoutContrast (fun φ => conditionalProb singlet (clockKet φ) 0) := by
  refine ⟨productEigen_stationary θ, ?_, unequal_generator_control.2, ?_⟩
  · rw [readoutContrast,
      (stationary_product_control (Real.pi / 2) 0).2.2.2,
      (stationary_product_control 0 0).2.2.2]
    norm_num
  · rw [ideal_contrast_matches_preserved_ceiling]
    exact moreva_dual_observer_long_chain_via_qm_ceiling.1

/-- Derived quadrature (π/4) conditional H/V equipartition for the singlet state and zero-clock-mass control for productHH at π/2. -/
theorem pw_cond_s991_quadrature_equipartition_and_zero_clock_control_matches_derived :
    conditionalProb singlet (clockKet (Real.pi / 4)) 0 = 1 / 2 ∧
    conditionalProb singlet (clockKet (Real.pi / 4)) 1 = 1 / 2 ∧
    clockMass productHH (clockKet (Real.pi / 2)) = 0 ∧
    (∑ j, conditionalProb productHH (clockKet (Real.pi / 2)) j) = 0 ∧
    mass productHH = 1 := by
  refine ⟨?_, ?_, zero_clock_control.1, zero_clock_control.2, product_normalized⟩
  · rw [singlet_prob_H, Real.sin_pi_div_four, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  · rw [singlet_prob_V, Real.cos_pi_div_four, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num

/-- Derived static conditional probabilities for productHH at θ = 0, V-branch forgotten-clock zero contrast, and Moreva dual-observer consistency. -/
theorem pw_cond_s991_product_no_evolution_and_moreva_consistency_matches_derived :
    conditionalProb productHH (clockKet 0) 0 = 1 ∧
    conditionalProb productHH (clockKet 0) 1 = 0 ∧
    readoutContrast (fun θ => forgottenClockProb singlet θ 1) = 0 ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have hprod := product_no_conditional_evolution 0 (by rw [Real.cos_zero]; norm_num)
  refine ⟨hprod.2.1, hprod.2.2, ?_,
    moreva2014ExternalVisibilityTest_consistent,
    moreva2014InternalStationarityTest_consistent⟩
  rw [readoutContrast, forgotten_clock_flat (Real.pi / 2) 1, forgotten_clock_flat 0 1]
  norm_num

/-- Derived exact conditional probabilities at π/6 (1/4, 3/4) and π/3 (3/4, 1/4) for the singlet clock-system state, with 3/4 sitting at the lower 1σ edge of moreva_2014_external_visibility. -/
theorem pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived :
    conditionalProb singlet (clockKet (Real.pi / 6)) 0 = 1 / 4 ∧
    conditionalProb singlet (clockKet (Real.pi / 6)) 1 = 3 / 4 ∧
    conditionalProb singlet (clockKet (Real.pi / 3)) 0 = 3 / 4 ∧
    conditionalProb singlet (clockKet (Real.pi / 3)) 1 = 1 / 4 ∧
    conditionalProb singlet (clockKet (Real.pi / 3)) 0 ∈
      moreva_2014_external_visibility.interval := by
  have h30 : conditionalProb singlet (clockKet (Real.pi / 3)) 0 = 3 / 4 := by
    rw [singlet_prob_H, Real.sin_pi_div_three, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  refine ⟨?_, ?_, h30, ?_, ?_⟩
  · rw [singlet_prob_H, Real.sin_pi_div_six]
    norm_num
  · rw [singlet_prob_V, Real.cos_pi_div_six, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  · rw [singlet_prob_V, Real.cos_pi_div_three]
    norm_num
  · rw [h30]
    unfold Measurement.interval
    rw [Set.mem_Icc]
    simp [moreva_2014_external_visibility]
    norm_num

/-- Derived complementary-angle H↔V duality (π/2 - θ), exact rational 1σ intervals for Moreva visibility and QM ceiling records, and unit stationarity fidelity membership. -/
theorem pw_cond_w18_complementary_angle_duality_and_moreva_intervals_matches_derived :
    (∀ θ : ℝ, conditionalProb singlet (clockKet (Real.pi / 2 - θ)) 0 =
      conditionalProb singlet (clockKet θ) 1) ∧
    (∀ θ : ℝ, conditionalProb singlet (clockKet (Real.pi / 2 - θ)) 1 =
      conditionalProb singlet (clockKet θ) 0) ∧
    moreva_2014_external_visibility.interval = Set.Icc (3 / 4 : ℝ) (19 / 20) ∧
    page_wootters_qm_ceiling.interval = Set.Icc (1 : ℝ) 1 ∧
    fidelity singlet (evolve (rotation 0) (rotation 0) singlet) ∈
      page_wootters_qm_ceiling.interval := by
  refine ⟨fun θ => by rw [singlet_prob_H, singlet_prob_V, Real.sin_pi_div_two_sub],
    fun θ => by rw [singlet_prob_V, singlet_prob_H, Real.cos_pi_div_two_sub],
    by unfold Measurement.interval; simp [moreva_2014_external_visibility]; norm_num,
    by unfold Measurement.interval; simp [page_wootters_qm_ceiling],
    ?_⟩
  rw [external_global_stationarity 0]
  unfold Measurement.interval
  rw [Set.mem_Icc]
  simp [page_wootters_qm_ceiling]

/-- Derived π-periodicity and reflection parity of singlet conditional probabilities,
    exact 1σ interval of moreva_2014_internal_stationarity_fidelity, and unit fidelity membership. -/
theorem pw_cond_w22_pi_periodicity_parity_and_stationarity_interval_matches_derived :
    (∀ θ : ℝ, conditionalProb singlet (clockKet (θ + Real.pi)) 0 =
      conditionalProb singlet (clockKet θ) 0) ∧
    (∀ θ : ℝ, conditionalProb singlet (clockKet (θ + Real.pi)) 1 =
      conditionalProb singlet (clockKet θ) 1) ∧
    (∀ θ : ℝ, conditionalProb singlet (clockKet (-θ)) 0 =
      conditionalProb singlet (clockKet θ) 0) ∧
    moreva_2014_internal_stationarity_fidelity.interval = Set.Icc (9 / 10 : ℝ) 1 ∧
    fidelity singlet (evolve (rotation 0) (rotation 0) singlet) ∈
      moreva_2014_internal_stationarity_fidelity.interval := by
  refine ⟨fun θ => by rw [singlet_prob_H, singlet_prob_H, Real.sin_add_pi]; ring,
    fun θ => by rw [singlet_prob_V, singlet_prob_V, Real.cos_add_pi]; ring,
    fun θ => by rw [singlet_prob_H, singlet_prob_H, Real.sin_neg]; ring,
    by unfold Measurement.interval; simp [moreva_2014_internal_stationarity_fidelity]; norm_num,
    ?_⟩
  rw [external_global_stationarity 0]
  unfold Measurement.interval
  rw [Set.mem_Icc]
  simp [moreva_2014_internal_stationarity_fidelity]
  norm_num

/-- Derived V-minus-H branch bias identity 1 - 2 P(H|θ), exact ±1/2 branch bias at π/6 and π/3,
    V-branch π/6 Moreva interval membership, and internal stationarity consistency. -/
theorem pw_cond_w22_branch_bias_identity_and_sixth_third_turn_bias_matches_derived :
    (∀ θ : ℝ, conditionalProb singlet (clockKet θ) 1 -
      conditionalProb singlet (clockKet θ) 0 =
      1 - 2 * conditionalProb singlet (clockKet θ) 0) ∧
    conditionalProb singlet (clockKet (Real.pi / 6)) 1 -
      conditionalProb singlet (clockKet (Real.pi / 6)) 0 = 1 / 2 ∧
    conditionalProb singlet (clockKet (Real.pi / 3)) 0 -
      conditionalProb singlet (clockKet (Real.pi / 3)) 1 = 1 / 2 ∧
    conditionalProb singlet (clockKet (Real.pi / 6)) 1 ∈
      moreva_2014_external_visibility.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have h18 := pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
  refine ⟨fun θ => by
      rw [singlet_prob_V, singlet_prob_H]
      linarith [Real.sin_sq_add_cos_sq θ],
    by linarith [h18.1, h18.2.1],
    by linarith [h18.2.2.1, h18.2.2.2.1],
    ?_,
    moreva2014InternalStationarityTest_consistent⟩
  rw [h18.2.1, ← h18.2.2.1]
  exact h18.2.2.2.2

/-- Derived V-branch even parity P(V|-θ) = P(V|θ), supplementary-angle symmetry
    P(j|π - θ) = P(j|θ) on both readout branches, exact 2π/3 H-branch probability 3/4,
    and Moreva interval membership. -/
theorem pw_cond_w26_v_branch_parity_and_supplementary_angle_symmetry_matches_derived :
    (∀ θ : ℝ, conditionalProb singlet (clockKet (-θ)) 1 =
      conditionalProb singlet (clockKet θ) 1) ∧
    (∀ θ : ℝ, conditionalProb singlet (clockKet (Real.pi - θ)) 0 =
      conditionalProb singlet (clockKet θ) 0) ∧
    (∀ θ : ℝ, conditionalProb singlet (clockKet (Real.pi - θ)) 1 =
      conditionalProb singlet (clockKet θ) 1) ∧
    conditionalProb singlet (clockKet (2 * Real.pi / 3)) 0 = 3 / 4 ∧
    conditionalProb singlet (clockKet (2 * Real.pi / 3)) 0 ∈
      moreva_2014_external_visibility.interval := by
  have h18 := pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
  have h2pi3 : conditionalProb singlet (clockKet (2 * Real.pi / 3)) 0 = 3 / 4 := by
    rw [show (2 * Real.pi / 3 : ℝ) = Real.pi - Real.pi / 3 by ring,
      singlet_prob_H, Real.sin_pi_sub, ← singlet_prob_H]
    exact h18.2.2.1
  refine ⟨fun θ => by rw [singlet_prob_V, singlet_prob_V, Real.cos_neg],
    fun θ => by rw [singlet_prob_H, singlet_prob_H, Real.sin_pi_sub],
    fun θ => by rw [singlet_prob_V, singlet_prob_V, Real.cos_pi_sub]; ring,
    h2pi3,
    ?_⟩
  rw [h2pi3, ← h18.2.2.1]
  exact h18.2.2.2.2

/-- Derived squared conditional probability normalization
    P(H|θ)² + P(V|θ)² + 2 P(H|θ) P(V|θ) = 1, exact purity sums at π/4 (1/2)
    and π/6 (5/8), stationarity interval membership, and Moreva consistency. -/
theorem pw_cond_w26_squared_probability_sum_and_quadrature_variance_matches_derived :
    (∀ θ : ℝ, conditionalProb singlet (clockKet θ) 0 ^ 2 +
      conditionalProb singlet (clockKet θ) 1 ^ 2 +
      2 * conditionalProb singlet (clockKet θ) 0 *
        conditionalProb singlet (clockKet θ) 1 = 1) ∧
    conditionalProb singlet (clockKet (Real.pi / 4)) 0 ^ 2 +
      conditionalProb singlet (clockKet (Real.pi / 4)) 1 ^ 2 = 1 / 2 ∧
    conditionalProb singlet (clockKet (Real.pi / 6)) 0 ^ 2 +
      conditionalProb singlet (clockKet (Real.pi / 6)) 1 ^ 2 = 5 / 8 ∧
    conditionalProb singlet (clockKet (Real.pi / 4)) 0 +
      conditionalProb singlet (clockKet (Real.pi / 4)) 1 ∈
      moreva_2014_internal_stationarity_fidelity.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) := by
  have h991 := pw_cond_s991_quadrature_equipartition_and_zero_clock_control_matches_derived
  have h18 := pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
  refine ⟨fun θ => by
      have hsum : conditionalProb singlet (clockKet θ) 0 +
          conditionalProb singlet (clockKet θ) 1 = 1 := by
        rw [singlet_prob_H, singlet_prob_V]
        exact Real.sin_sq_add_cos_sq θ
      nlinarith [hsum],
    by rw [h991.1, h991.2.1]; norm_num,
    by rw [h18.1, h18.2.1]; norm_num,
    by
      rw [h991.1, h991.2.1]
      unfold Measurement.interval
      rw [Set.mem_Icc]
      simp [moreva_2014_internal_stationarity_fidelity]
      norm_num,
    moreva2014ExternalVisibilityTest_consistent⟩

/-- **Derived `5π/6` (`1/4`, `3/4`) and `3π/4` (`1/2`, `1/2`) second-quadrant conditional probabilities and Moreva visibility witness.**
    Evaluates the exact conditional system probabilities on the second-quadrant clock settings
    `θ = 5π/6` and `θ = 3π/4` via supplementary-angle reflection from `π/6` and `π/4`,
    and certifies that `conditionalProb singlet (clockKet (5π/6)) 1 = 3/4` lies inside
    `moreva_2014_external_visibility.interval` alongside `Moreva2014ExternalVisibilityTest` consistency. -/
theorem pw_cond_w30_five_sixth_turn_and_three_quarter_turn_conditional_matches_derived :
    conditionalProb singlet (clockKet (5 * Real.pi / 6)) 0 = 1 / 4 ∧
    conditionalProb singlet (clockKet (5 * Real.pi / 6)) 1 = 3 / 4 ∧
    conditionalProb singlet (clockKet (3 * Real.pi / 4)) 0 = 1 / 2 ∧
    conditionalProb singlet (clockKet (3 * Real.pi / 4)) 1 = 1 / 2 ∧
    conditionalProb singlet (clockKet (5 * Real.pi / 6)) 1 ∈
      moreva_2014_external_visibility.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) := by
  have h26 := pw_cond_w26_v_branch_parity_and_supplementary_angle_symmetry_matches_derived
  have h18 := pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
  have h991 := pw_cond_s991_quadrature_equipartition_and_zero_clock_control_matches_derived
  have h56_0 : conditionalProb singlet (clockKet (5 * Real.pi / 6)) 0 = 1 / 4 := by
    rw [show 5 * Real.pi / 6 = Real.pi - Real.pi / 6 by ring, h26.2.1, h18.1]
  have h56_1 : conditionalProb singlet (clockKet (5 * Real.pi / 6)) 1 = 3 / 4 := by
    rw [show 5 * Real.pi / 6 = Real.pi - Real.pi / 6 by ring, h26.2.2.1, h18.2.1]
  have h34_0 : conditionalProb singlet (clockKet (3 * Real.pi / 4)) 0 = 1 / 2 := by
    rw [show 3 * Real.pi / 4 = Real.pi - Real.pi / 4 by ring, h26.2.1, h991.1]
  have h34_1 : conditionalProb singlet (clockKet (3 * Real.pi / 4)) 1 = 1 / 2 := by
    rw [show 3 * Real.pi / 4 = Real.pi - Real.pi / 4 by ring, h26.2.2.1, h991.2.1]
  refine ⟨h56_0, h56_1, h34_0, h34_1, ?_, moreva2014ExternalVisibilityTest_consistent⟩
  rw [h56_1, ← h18.2.2.1]
  exact h18.2.2.2.2

/-- **Derived universal Bernoulli product bound `4 P(0|θ) P(1|θ) ≤ 1`, quadrature saturation at `π/4`, and `3/4` witness at `π/6`.**
    Proves that `4 * conditionalProb singlet (clockKet θ) 0 * conditionalProb singlet (clockKet θ) 1 ≤ 1`
    for all clock angles `θ : ℝ`, with exact saturation `= 1` at `θ = π/4`, value `3/4` at `θ = π/6`,
    and vanishing product `= 0` at `θ = 0`, and certifies that the `π/6` scaled variance `3/4`
    lies in `moreva_2014_external_visibility.interval`. -/
theorem pw_cond_w30_product_variance_bound_and_quadrature_saturation_matches_derived :
    (∀ θ : ℝ,
      4 * conditionalProb singlet (clockKet θ) 0 *
        conditionalProb singlet (clockKet θ) 1 ≤ 1) ∧
    4 * conditionalProb singlet (clockKet (Real.pi / 4)) 0 *
      conditionalProb singlet (clockKet (Real.pi / 4)) 1 = 1 ∧
    4 * conditionalProb singlet (clockKet (Real.pi / 6)) 0 *
      conditionalProb singlet (clockKet (Real.pi / 6)) 1 = 3 / 4 ∧
    4 * conditionalProb singlet (clockKet 0) 0 *
      conditionalProb singlet (clockKet 0) 1 = 0 ∧
    4 * conditionalProb singlet (clockKet (Real.pi / 6)) 0 *
      conditionalProb singlet (clockKet (Real.pi / 6)) 1 ∈
        moreva_2014_external_visibility.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have h991 := pw_cond_s991_quadrature_equipartition_and_zero_clock_control_matches_derived
  have h18 := pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
  have hpi6 :
      4 * conditionalProb singlet (clockKet (Real.pi / 6)) 0 *
        conditionalProb singlet (clockKet (Real.pi / 6)) 1 = 3 / 4 := by
    rw [h18.1, h18.2.1]
    norm_num
  refine ⟨?_, ?_, hpi6, ?_, ?_, moreva2014InternalStationarityTest_consistent⟩
  · intro θ
    have hsum : conditionalProb singlet (clockKet θ) 0 +
        conditionalProb singlet (clockKet θ) 1 = 1 := by
      rw [singlet_prob_H, singlet_prob_V]
      exact Real.sin_sq_add_cos_sq θ
    have hsq : 0 ≤ (conditionalProb singlet (clockKet θ) 0 -
        conditionalProb singlet (clockKet θ) 1) ^ 2 := sq_nonneg _
    nlinarith
  · rw [h991.1, h991.2.1]
    norm_num
  · rw [singlet_prob_H, Real.sin_zero]
    norm_num
  · rw [hpi6, ← h18.2.2.1]
    exact h18.2.2.2.2

example : readoutContrast (fun _ => (1 / 2 : ℝ)) = 0 := by
  norm_num [readoutContrast]

/-- **Derived `7π/6` (`1/4`, `3/4`) and `4π/3` (`3/4`, `1/4`) third-quadrant conditional probabilities via `π`-periodicity and Moreva visibility witness.**
    Evaluates the exact conditional system probabilities on the third-quadrant clock settings
    `θ = 7π/6 = π/6 + π` and `θ = 4π/3 = π/3 + π` via half-turn periodicity, and certifies that
    `conditionalProb singlet (clockKet (4π/3)) 0 = 3/4` lies inside
    `moreva_2014_external_visibility.interval` alongside `Moreva2014ExternalVisibilityTest` consistency. -/
theorem pw_cond_w34_7pi6_prob_matches_derived :
    conditionalProb singlet (clockKet (7 * Real.pi / 6)) 0 = 1 / 4 ∧
    conditionalProb singlet (clockKet (7 * Real.pi / 6)) 1 = 3 / 4 ∧
    conditionalProb singlet (clockKet (4 * Real.pi / 3)) 0 = 3 / 4 ∧
    conditionalProb singlet (clockKet (4 * Real.pi / 3)) 1 = 1 / 4 ∧
    conditionalProb singlet (clockKet (4 * Real.pi / 3)) 0 ∈
      moreva_2014_external_visibility.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) := by
  have h22 := pw_cond_w22_pi_periodicity_parity_and_stationarity_interval_matches_derived
  have h18 := pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
  have h76_0 : conditionalProb singlet (clockKet (7 * Real.pi / 6)) 0 = 1 / 4 := by
    rw [show 7 * Real.pi / 6 = Real.pi / 6 + Real.pi by ring, h22.1, h18.1]
  have h76_1 : conditionalProb singlet (clockKet (7 * Real.pi / 6)) 1 = 3 / 4 := by
    rw [show 7 * Real.pi / 6 = Real.pi / 6 + Real.pi by ring, h22.2.1, h18.2.1]
  have h43_0 : conditionalProb singlet (clockKet (4 * Real.pi / 3)) 0 = 3 / 4 := by
    rw [show 4 * Real.pi / 3 = Real.pi / 3 + Real.pi by ring, h22.1, h18.2.2.1]
  have h43_1 : conditionalProb singlet (clockKet (4 * Real.pi / 3)) 1 = 1 / 4 := by
    rw [show 4 * Real.pi / 3 = Real.pi / 3 + Real.pi by ring, h22.2.1, h18.2.2.2.1]
  refine ⟨h76_0, h76_1, h43_0, h43_1, ?_, moreva2014ExternalVisibilityTest_consistent⟩
  rw [h43_0, ← h18.2.2.1]
  exact h18.2.2.2.2

/-- **Derived squared-probability difference identity `P(0|θ)² - P(1|θ)² = P(0|θ) - P(1|θ)`, exact `1/2` differences at `π/3` and `π/6`, and `7/8` Moreva visibility witness.**
    Proves that `conditionalProb singlet (clockKet θ) 0 ^ 2 - conditionalProb singlet (clockKet θ) 1 ^ 2 = conditionalProb singlet (clockKet θ) 0 - conditionalProb singlet (clockKet θ) 1`
    for all clock angles `θ : ℝ` by unit probability sum `P(0|θ) + P(1|θ) = 1`, evaluates the exact
    `1/2` squared differences at `π/3` and `π/6`, and certifies that the combined purity expression
    `P(0|π/3)² + P(0|π/6)² + P(0|π/6) = 7/8` lies inside `moreva_2014_external_visibility.interval`. -/
theorem pw_cond_w34_quartic_matches_derived :
    (∀ θ : ℝ,
      conditionalProb singlet (clockKet θ) 0 ^ 2 -
        conditionalProb singlet (clockKet θ) 1 ^ 2 =
      conditionalProb singlet (clockKet θ) 0 -
        conditionalProb singlet (clockKet θ) 1) ∧
    conditionalProb singlet (clockKet (Real.pi / 3)) 0 ^ 2 -
      conditionalProb singlet (clockKet (Real.pi / 3)) 1 ^ 2 = 1 / 2 ∧
    conditionalProb singlet (clockKet (Real.pi / 6)) 1 ^ 2 -
      conditionalProb singlet (clockKet (Real.pi / 6)) 0 ^ 2 = 1 / 2 ∧
    conditionalProb singlet (clockKet (Real.pi / 3)) 0 ^ 2 +
      conditionalProb singlet (clockKet (Real.pi / 6)) 0 ^ 2 +
      conditionalProb singlet (clockKet (Real.pi / 6)) 0 = 7 / 8 ∧
    conditionalProb singlet (clockKet (Real.pi / 3)) 0 ^ 2 +
      conditionalProb singlet (clockKet (Real.pi / 6)) 0 ^ 2 +
      conditionalProb singlet (clockKet (Real.pi / 6)) 0 ∈
        moreva_2014_external_visibility.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have h18 := pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
  have hsum78 :
      conditionalProb singlet (clockKet (Real.pi / 3)) 0 ^ 2 +
        conditionalProb singlet (clockKet (Real.pi / 6)) 0 ^ 2 +
        conditionalProb singlet (clockKet (Real.pi / 6)) 0 = 7 / 8 := by
    rw [h18.2.2.1, h18.1]
    norm_num
  refine ⟨?_, ?_, ?_, hsum78, ?_, moreva2014InternalStationarityTest_consistent⟩
  · intro θ
    have hsum : conditionalProb singlet (clockKet θ) 0 +
        conditionalProb singlet (clockKet θ) 1 = 1 := by
      rw [singlet_prob_H, singlet_prob_V]
      exact Real.sin_sq_add_cos_sq θ
    nlinarith [hsum]
  · rw [h18.2.2.1, h18.2.2.2.1]
    norm_num
  · rw [h18.2.1, h18.1]
    norm_num
  · rw [hsum78]
    unfold Measurement.interval
    rw [Set.mem_Icc]
    simp [moreva_2014_external_visibility]
    norm_num

#check ideal_contrast_matches_preserved_ceiling
#check coarse_clock_zero_contrast
#check pw_ideal_contrast_ceiling_matches_derived
#check pw_coarse_clock_erasure_matches_derived
#check pw_cond_w6_fringe_extrema_and_stationarity_matches_derived
#check pw_cond_w6_coarse_clock_normalization_matches_derived
#check pw_cond_s987_vertical_branch_contrast_and_complementarity_matches_derived
#check pw_cond_s987_separable_stationary_vs_unequal_generator_matches_derived
#check pw_cond_s991_quadrature_equipartition_and_zero_clock_control_matches_derived
#check pw_cond_s991_product_no_evolution_and_moreva_consistency_matches_derived
#check pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
#check pw_cond_w18_complementary_angle_duality_and_moreva_intervals_matches_derived
#check pw_cond_w22_pi_periodicity_parity_and_stationarity_interval_matches_derived
#check pw_cond_w22_branch_bias_identity_and_sixth_third_turn_bias_matches_derived
#check pw_cond_w26_v_branch_parity_and_supplementary_angle_symmetry_matches_derived
#check pw_cond_w26_squared_probability_sum_and_quadrature_variance_matches_derived
#check pw_cond_w30_five_sixth_turn_and_three_quarter_turn_conditional_matches_derived
#check pw_cond_w30_product_variance_bound_and_quadrature_saturation_matches_derived
#check pw_cond_w34_7pi6_prob_matches_derived
#check pw_cond_w34_quartic_matches_derived

assert_pure_kernel contrast_range
assert_pure_kernel ideal_fringe_extrema
assert_pure_kernel ideal_contrast_matches_preserved_ceiling
assert_pure_kernel external_global_stationarity
assert_pure_kernel coarse_clock_zero_contrast
assert_pure_kernel coarse_clock_nonzero_denominators
assert_pure_kernel pw_ideal_contrast_ceiling_matches_derived
assert_pure_kernel pw_coarse_clock_erasure_matches_derived
assert_pure_kernel pw_cond_w6_fringe_extrema_and_stationarity_matches_derived
assert_pure_kernel pw_cond_w6_coarse_clock_normalization_matches_derived
assert_pure_kernel pw_cond_s987_vertical_branch_contrast_and_complementarity_matches_derived
assert_pure_kernel pw_cond_s987_separable_stationary_vs_unequal_generator_matches_derived
assert_pure_kernel pw_cond_s991_quadrature_equipartition_and_zero_clock_control_matches_derived
assert_pure_kernel pw_cond_s991_product_no_evolution_and_moreva_consistency_matches_derived
assert_pure_kernel pw_cond_w18_sixth_and_third_turn_conditional_probabilities_matches_derived
assert_pure_kernel pw_cond_w18_complementary_angle_duality_and_moreva_intervals_matches_derived
assert_pure_kernel pw_cond_w22_pi_periodicity_parity_and_stationarity_interval_matches_derived
assert_pure_kernel pw_cond_w22_branch_bias_identity_and_sixth_third_turn_bias_matches_derived
assert_pure_kernel pw_cond_w26_v_branch_parity_and_supplementary_angle_symmetry_matches_derived
assert_pure_kernel pw_cond_w26_squared_probability_sum_and_quadrature_variance_matches_derived
assert_pure_kernel pw_cond_w30_five_sixth_turn_and_three_quarter_turn_conditional_matches_derived
assert_pure_kernel pw_cond_w30_product_variance_bound_and_quadrature_saturation_matches_derived
assert_pure_kernel pw_cond_w34_7pi6_prob_matches_derived
assert_pure_kernel pw_cond_w34_quartic_matches_derived

end

end PhysProof.PageWoottersConditioningBridge

