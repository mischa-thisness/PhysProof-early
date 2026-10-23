/- @dashboard
id: metrology_optimal_phase_bridge
label: Optimized metrology prediction and recorded interval
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: metrology_optimal_phase
desc: Bounds the optimized model gain for recorded central visibility and exhibits its strict improvement over quadrature.
relevance: Optimizing the declared event model does not authenticate experimental attribution, uncertainty or detector calibration.
ref: Okamoto et al. (2008), equations 6-8
url: https://arxiv.org/abs/0804.0087
-/

/- PLAIN
With the stated intrinsic efficiency and central visibility, the best model
phase gives a gain between 1.30 and 1.31 relative to the declared shot-noise
benchmark. This interval is a bound on the model prediction, not an uncertainty.
confidence: 91
breaks: The old stored values retain unresolved attribution and uncertainty; final detection is idealized and no estimator performance is established.
-/

import PhysProof.Physics.Quantum.MetrologyOptimalPhase
import PhysProof.Validation.MetrologySensitivityBridge

/-!
All previous records and theorem types are unchanged. Okamoto et al. 2008
give intrinsic eta=3/4 and V=0.82; their optimized prospective sensitivity
assumes no further detector loss. The repository's old labels cite 2007 and
the stored ±0.1 uncertainty remains unsupported. Numerical membership below
neither repairs those labels nor certifies the historical experiment.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.MetrologyOptimalPhaseBridge
open PhysProof.MetrologySensitivity PhysProof.MetrologyOptimalPhase
open PhysProof.MetrologySensitivityBridge

theorem optimized_central_information_bounds :
    (169/100 : ℝ) ≤ maximumInformation 4 (3/4) (41/50) ∧
      maximumInformation 4 (3/4) (41/50) ≤ 17161/10000 := by
  let r := Real.sqrt ((excessA (3/4) (41/50))^2-(excessB (3/4) (41/50))^2)
  have hrlo : (62/100 : ℝ) ≤ r := by
    apply Real.le_sqrt_of_sq_le
    norm_num [excessA, excessB]
  have hrhi : r ≤ (63/100 : ℝ) := by
    apply Real.sqrt_le_iff.mpr
    constructor <;> norm_num [excessA, excessB]
  have hd : 0 < (3/4 : ℝ)*(41/50)^2+(excessA (3/4) (41/50)+r)/2 := by
    norm_num [excessA] at *
    linarith
  change 169/100 ≤ 4*(3/4)*(41/50)^2/((3/4)*(41/50)^2+(excessA (3/4) (41/50)+r)/2) ∧
    4*(3/4)*(41/50)^2/((3/4)*(41/50)^2+(excessA (3/4) (41/50)+r)/2) ≤ 17161/10000
  constructor
  · apply (le_div_iff₀ hd).2
    norm_num [excessA] at *
    linarith
  · apply (div_le_iff₀ hd).2
    norm_num [excessA] at *
    linarith

/-- The prediction is attained at the constructed physical bias, not merely
an upper bound on an independently entered measurement. -/
theorem optimized_gain_bounds :
    Real.sqrt (informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ))) ∈
      Set.Icc (130/100 : ℝ) (131/100) := by
  have hv : (nagata_four_photon_visibility.value : ℝ) = 41/50 := by
    norm_num [nagata_four_photon_visibility]
  rw [hv, information_at_optimal_phase 4 (3/4) (41/50)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)]
  obtain ⟨hlo,hhi⟩ := optimized_central_information_bounds
  constructor
  · apply Real.le_sqrt_of_sq_le
    nlinarith
  · exact Real.sqrt_le_iff.mpr ⟨by norm_num, by nlinarith⟩

theorem optimized_gain_in_stored_interval :
    Real.sqrt (informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ))) ∈
      nagata_phase_sensitivity_multiple.interval := by
  have h := optimized_gain_bounds
  constructor
  · norm_num [Measurement.interval, nagata_phase_sensitivity_multiple] at ⊢
    linarith [h.1]
  · norm_num [Measurement.interval, nagata_phase_sensitivity_multiple] at ⊢
    linarith [h.2]

theorem optimized_central_strictly_improves_quadrature :
    informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 0 <
      informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
        (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) := by
  rw [recorded_visibility_model_quadrature]
  have hv : (nagata_four_photon_visibility.value : ℝ) = 41/50 := by
    norm_num [nagata_four_photon_visibility]
  rw [hv, information_at_optimal_phase 4 (3/4) (41/50)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)]
  linarith [optimized_central_information_bounds.1]

/-- Derived optimal-phase sensitivity gain bracketed within [1.30, 1.31]. -/
theorem metrology_optimal_gain_matches_derived :
    Real.sqrt (informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ))) ∈
      Set.Icc (130/100 : ℝ) (131/100) :=
  optimized_gain_bounds

/-- Derived optimal-phase sensitivity gain inside the stored Nagata interval. -/
theorem metrology_optimal_stored_interval_matches_derived :
    Real.sqrt (informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ))) ∈
      nagata_phase_sensitivity_multiple.interval :=
  optimized_gain_in_stored_interval

/-- Derived exact rational enclosure for maximum Fisher information at central parameters. -/
theorem met_opt_w6_central_information_bounds_matches_derived :
    (169/100 : ℝ) ≤ maximumInformation 4 (3/4) (41/50) ∧
      maximumInformation 4 (3/4) (41/50) ≤ 17161/10000 :=
  optimized_central_information_bounds

/-- Derived strict Fisher information gain of optimal phase over quadrature at stored visibility. -/
theorem met_opt_w6_strict_quadrature_improvement_matches_derived :
    informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 0 <
      informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
        (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) :=
  optimized_central_strictly_improves_quadrature

/-- Derived excess-noise coefficients, interior negative optimal sine bias, and phase attainment at stored visibility. -/
theorem met_opt_s987_excess_coefficients_and_negative_bias_matches_derived :
    excessA (3/4) (nagata_four_photon_visibility.value : ℝ) = 7457 / 10000 ∧
    excessB (3/4) (nagata_four_photon_visibility.value : ℝ) = 41 / 100 ∧
    -1 < optimalSine (3/4) (nagata_four_photon_visibility.value : ℝ) ∧
    optimalSine (3/4) (nagata_four_photon_visibility.value : ℝ) < 0 ∧
    Real.sin (4 * optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) =
      optimalSine (3/4) (nagata_four_photon_visibility.value : ℝ) := by
  refine ⟨by norm_num [excessA, nagata_four_photon_visibility],
    by norm_num [excessB, nagata_four_photon_visibility],
    (optimal_sine_interior (3/4) (nagata_four_photon_visibility.value : ℝ)
      (by norm_num) (by norm_num) (by norm_num [nagata_four_photon_visibility])
      (by norm_num [nagata_four_photon_visibility])).1,
    inefficient_positive_visibility_shifts_bias (3/4) (nagata_four_photon_visibility.value : ℝ)
      (by norm_num) (by norm_num) (by norm_num [nagata_four_photon_visibility])
      (by norm_num [nagata_four_photon_visibility]),
    optimal_phase_attains_sine 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [nagata_four_photon_visibility]) (by norm_num [nagata_four_photon_visibility])⟩

/-- Derived all-phase rational upper bound, unit-efficiency limit, and dark-fringe totalized information at stored visibility. -/
theorem met_opt_s987_global_phase_dominance_and_unit_efficiency_matches_derived (phi : ℝ) :
    informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) phi ≤ 17161 / 10000 ∧
    optimalPhase 4 1 (nagata_four_photon_visibility.value : ℝ) = 0 ∧
    maximumInformation 4 1 (nagata_four_photon_visibility.value : ℝ) = 1681 / 625 ∧
    informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) ((-Real.pi/2)/(4 : ℝ)) = 0 := by
  have hv : (nagata_four_photon_visibility.value : ℝ) = 41/50 := by
    norm_num [nagata_four_photon_visibility]
  have hunit := unit_efficiency_control 4 (41/50) (by norm_num) (by norm_num) (by norm_num)
  refine ⟨?_, ?_, ?_,
    exact_dark_totalized_information 4 (3/4) (nagata_four_photon_visibility.value : ℝ) (by norm_num)⟩
  · rw [hv]
    exact (information_le_maximum 4 (3/4) (41/50) phi
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)).trans
      optimized_central_information_bounds.2
  · rw [hv, hunit.1]
  · rw [hv, hunit.2]
    norm_num

/-- Derived rational enclosure of the excess-noise root scale at stored visibility and exact shifted-optimum benchmark at (η = 50/77, V = 4/5). -/
theorem met_opt_s991_root_scale_enclosure_and_shifted_control_matches_derived :
    (13657 / 20000 : ℝ) ≤ rootScale (excessA (3/4) (41/50)) (excessB (3/4) (41/50)) ∧
    rootScale (excessA (3/4) (41/50)) (excessB (3/4) (41/50)) ≤ 13757 / 20000 ∧
    optimalSine (50/77) (4/5) = -1 / 3 ∧
    informationPerPhoton 4 (50/77) (4/5) (optimalPhase 4 (50/77) (4/5)) = 160 / 121 ∧
    informationPerPhoton 4 (50/77) (4/5) 0 <
      informationPerPhoton 4 (50/77) (4/5) (optimalPhase 4 (50/77) (4/5)) := by
  set a : ℝ := excessA (3/4) (41/50)
  set b : ℝ := excessB (3/4) (41/50)
  set r : ℝ := Real.sqrt (a^2 - b^2)
  have ha : a = 7457 / 10000 := by norm_num [a, excessA]
  have hb : b = 41 / 100 := by norm_num [b, excessB]
  have hr_lo : (62 / 100 : ℝ) ≤ r := by
    rw [show (62 / 100 : ℝ) = Real.sqrt ((62 / 100 : ℝ)^2) by
      symm; exact Real.sqrt_sq (by norm_num)]
    apply Real.sqrt_le_sqrt
    rw [ha, hb]
    norm_num
  have hr_hi : r ≤ 63 / 100 := by
    rw [show (63 / 100 : ℝ) = Real.sqrt ((63 / 100 : ℝ)^2) by
      symm; exact Real.sqrt_sq (by norm_num)]
    apply Real.sqrt_le_sqrt
    rw [ha, hb]
    norm_num
  refine ⟨?_, ?_, shifted_optimum_control.1, shifted_optimum_control.2.1, shifted_optimum_control.2.2⟩
  · change (13657 / 20000 : ℝ) ≤ (a + r) / 2
    linarith
  · change (a + r) / 2 ≤ 13757 / 20000
    linarith

/-- Derived tight rational enclosure of the optimal sine bias at stored visibility and joint Nagata visibility/sensitivity benchmark consistency. -/
theorem met_opt_s991_optimal_sine_enclosure_and_visibility_consistency_matches_derived :
    -(4100 / 13657 : ℝ) ≤ optimalSine (3/4) (nagata_four_photon_visibility.value : ℝ) ∧
    optimalSine (3/4) (nagata_four_photon_visibility.value : ℝ) ≤ -(4100 / 13757 : ℝ) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hv : (nagata_four_photon_visibility.value : ℝ) = 41 / 50 := by
    norm_num [nagata_four_photon_visibility]
  have hroot := met_opt_s991_root_scale_enclosure_and_shifted_control_matches_derived
  set a : ℝ := excessA (3/4) (41/50)
  set b : ℝ := excessB (3/4) (41/50)
  set r : ℝ := Real.sqrt (a^2 - b^2)
  have hb : b = 41 / 100 := by norm_num [b, excessB]
  have hden_lo : (13657 / 10000 : ℝ) ≤ a + r := by
    have h1 : (13657 / 20000 : ℝ) ≤ (a + r) / 2 := hroot.1
    linarith
  have hden_hi : a + r ≤ 13757 / 10000 := by
    have h2 : (a + r) / 2 ≤ 13757 / 20000 := hroot.2.1
    linarith
  have hden_pos : 0 < a + r := by linarith
  refine ⟨?_, ?_, nagataVisibilityTest_consistent, nagataSensitivityTest_consistent⟩
  · rw [hv]
    change -(4100 / 13657 : ℝ) ≤ -b / (a + r)
    rw [hb, neg_div, neg_le_neg_iff, div_le_iff₀ hden_pos]
    linarith
  · rw [hv]
    change -b / (a + r) ≤ -(4100 / 13757 : ℝ)
    rw [hb, neg_div, neg_le_neg_iff, le_div_iff₀ hden_pos]
    linarith

/-- Derived excess-noise discriminant (`38796849/100000000`), strict excess ordering `0 ≤ B < A`, global square certificate identity at stored parameters `(η=3/4, V=41/50)`, and Nagata sensitivity interval inclusion. -/
theorem met_opt_s995_square_certificate_and_discriminant_identity_matches_derived :
    (0 ≤ excessB (3/4) (41/50) ∧ excessB (3/4) (41/50) < excessA (3/4) (41/50)) ∧
    (excessA (3/4) (41/50)) ^ 2 - (excessB (3/4) (41/50)) ^ 2 = 38796849 / 100000000 ∧
    (∀ s : ℝ,
      excessA (3/4) (41/50) + excessB (3/4) (41/50) * s -
        rootScale (excessA (3/4) (41/50)) (excessB (3/4) (41/50)) * (1 - s ^ 2) =
      rootScale (excessA (3/4) (41/50)) (excessB (3/4) (41/50)) *
        (s - optimalSine (3/4) (41/50)) ^ 2) ∧
    Real.sqrt (informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
      (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ))) ∈
      nagata_phase_sensitivity_multiple.interval := by
  have hex := excess_domain (3/4) (41/50) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  refine ⟨hex, by norm_num [excessA, excessB], ?_, optimized_gain_in_stored_interval⟩
  intro s
  exact (square_certificate (excessA (3/4) (41/50)) (excessB (3/4) (41/50)) hex.1 hex.2).2.2.2 s

/-- Derived unit-visibility regular Fisher information (`12/5` at `s=0`, `36/13` at `s=-1/2`), dark-fringe regular-to-actual gap at `η=3/4`, and zero-visibility null control. -/
theorem met_opt_s995_perfect_visibility_regular_and_dark_gap_matches_derived :
    informationPerPhoton 4 (3/4) 1 (phaseOfSine 4 0) = 12 / 5 ∧
    informationPerPhoton 4 (3/4) 1 (phaseOfSine 4 (-1/2)) = 36 / 13 ∧
    informationPerPhoton 4 (3/4) 1 ((-Real.pi / 2) / (4 : ℝ)) < 4 * (3/4) ∧
    informationPerPhoton 4 (3/4) 0 0 = 0 ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hs0 := perfect_visibility_regular 4 (3/4) 0 (by norm_num) (by norm_num) (by norm_num)
    ⟨by norm_num, by norm_num⟩
  have hshalf := perfect_visibility_regular 4 (3/4) (-1/2) (by norm_num) (by norm_num) (by norm_num)
    ⟨by norm_num, by norm_num⟩
  have hdark := dark_limit_differs_from_value 4 (3/4) (by norm_num) (by norm_num)
  refine ⟨?_, ?_, ?_,
          zero_visibility_control 4 (3/4) 0,
          nagataSensitivityTest_consistent⟩
  · rw [hs0]; norm_num
  · rw [hshalf]; norm_num
  · simpa using hdark

/-- Derived algebraic invariants of the excess-noise optimizer at `(η=3/4, V=41/50)`: exact product `rootScale * optimalSine = -41/200`, excess-A decomposition `A = rootScale * (1 + optimalSine²)`, characteristic quadratic equation, and Nagata visibility consistency. -/
theorem met_opt_s999_root_scale_characteristic_quadratic_and_product_matches_derived :
    rootScale (excessA (3/4) (41/50)) (excessB (3/4) (41/50)) *
      optimalSine (3/4) (41/50) = -41 / 200 ∧
    excessA (3/4) (41/50) =
      rootScale (excessA (3/4) (41/50)) (excessB (3/4) (41/50)) *
        (1 + (optimalSine (3/4) (41/50)) ^ 2) ∧
    (rootScale (excessA (3/4) (41/50)) (excessB (3/4) (41/50))) ^ 2 -
      (7457 / 10000) * rootScale (excessA (3/4) (41/50)) (excessB (3/4) (41/50)) +
      1681 / 40000 = 0 ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hcert0 :=
    met_opt_s995_square_certificate_and_discriminant_identity_matches_derived.2.2.1 0
  have ha : excessA (3/4) (41/50) = 7457 / 10000 := by norm_num [excessA]
  have hb : excessB (3/4) (41/50) = 41 / 100 := by norm_num [excessB]
  have hdisc : 0 ≤ (excessA (3/4) (41/50)) ^ 2 - (excessB (3/4) (41/50)) ^ 2 := by
    norm_num [excessA, excessB]
  have hrsq := Real.sq_sqrt hdisc
  have hden_pos :
      0 < excessA (3/4) (41/50) +
        Real.sqrt ((excessA (3/4) (41/50)) ^ 2 - (excessB (3/4) (41/50)) ^ 2) := by
    have hr_nonneg := Real.sqrt_nonneg ((excessA (3/4) (41/50)) ^ 2 - (excessB (3/4) (41/50)) ^ 2)
    linarith
  refine ⟨?_, by linarith [hcert0], ?_, nagataVisibilityTest_consistent⟩
  · unfold rootScale optimalSine biasSine
    have hden_ne :
        excessA (3/4) (41/50) +
          Real.sqrt ((excessA (3/4) (41/50)) ^ 2 - (excessB (3/4) (41/50)) ^ 2) ≠ 0 :=
      ne_of_gt hden_pos
    rw [hb]
    field_simp
    ring
  · unfold rootScale
    nlinarith [hrsq, ha, hb]

/-- Derived N-photon linear scaling of `maximumInformation`, tight rational enclosure `[30885/109256, 31185/110056]` of the optimal-phase four-photon event probability, strict dark-shift probability reduction below quadrature (`< 3/8`), and Nagata sensitivity consistency. -/
theorem met_opt_s999_optimal_phase_event_probability_enclosure_and_photon_scaling_matches_derived :
    (∀ N : ℕ,
      maximumInformation N (3/4) (41/50) =
        ((N : ℝ) / 4) * maximumInformation 4 (3/4) (41/50)) ∧
    (30885 / 109256 : ℝ) ≤
      eventProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
        (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) ∧
    eventProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
        (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) ≤
      31185 / 110056 ∧
    eventProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
        (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) <
      eventProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 0 ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hsine_eq :=
    (met_opt_s987_excess_coefficients_and_negative_bias_matches_derived).2.2.2.2
  have hsine_bds :=
    met_opt_s991_optimal_sine_enclosure_and_visibility_consistency_matches_derived
  have hprob_eq :
      eventProbability 4 (3/4) (nagata_four_photon_visibility.value : ℝ)
        (optimalPhase 4 (3/4) (nagata_four_photon_visibility.value : ℝ)) =
      (3 / 8 : ℝ) * (1 + (41 / 50) *
        optimalSine (3/4) (nagata_four_photon_visibility.value : ℝ)) := by
    unfold eventProbability
    push_cast
    rw [hsine_eq]
    norm_num [nagata_four_photon_visibility]
  have hquad_prob := (met_sens_s987_quadrature_event_prob_and_slope_matches_derived 0).1
  refine ⟨?_, ?_, ?_, ?_, nagataSensitivityTest_consistent⟩
  · intro N
    unfold maximumInformation
    ring
  · rw [hprob_eq]
    linarith [hsine_bds.1]
  · rw [hprob_eq]
    linarith [hsine_bds.2.1]
  · rw [hprob_eq, hquad_prob]
    linarith [hsine_bds.2.1]

/-- Derived bilateral rational enclosure `[238/3125, 5117/50000]` of the optimal-over-quadrature Fisher information increment `maximumInformation 4 (3/4) (41/50) - informationPerPhoton 4 (3/4) V 0`, null-visibility zero-information control, and Nagata sensitivity consistency. -/
theorem met_opt_s1003_optimal_improvement_over_quadrature_enclosure_matches_derived :
    maximumInformation 4 (3/4) (41/50) -
      informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 0 ∈
        Set.Icc (238 / 3125 : ℝ) (5117 / 50000) ∧
    (∀ N : ℕ, informationPerPhoton N (3/4) 0 0 = 0) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hbds := optimized_central_information_bounds
  have hquad := recorded_visibility_model_quadrature
  refine ⟨?_, ?_, nagataSensitivityTest_consistent⟩
  · rw [Set.mem_Icc, hquad]
    constructor <;> linarith [hbds.1, hbds.2]
  · intro N
    unfold informationPerPhoton information eventSlope score
    simp

/-- Derived sum (`11557/10000`) and difference (`3357/10000`) of `excessA` and `excessB` at `(η, V) = (3/4, 41/50)`, squared optimal sine enclosure `[(4100/13757)^2, (4100/13657)^2]`, and Nagata visibility consistency. -/
theorem met_opt_s1003_excess_sum_diff_and_optimal_sine_square_enclosure_matches_derived :
    excessA (3/4) (41/50) + excessB (3/4) (41/50) = 11557 / 10000 ∧
    excessA (3/4) (41/50) - excessB (3/4) (41/50) = 3357 / 10000 ∧
    (optimalSine (3/4) (nagata_four_photon_visibility.value : ℝ)) ^ 2 ∈
      Set.Icc ((4100 / 13757 : ℝ) ^ 2) ((4100 / 13657 : ℝ) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hsine := met_opt_s991_optimal_sine_enclosure_and_visibility_consistency_matches_derived
  refine ⟨by norm_num [excessA, excessB],
          by norm_num [excessA, excessB],
          ?_,
          nagataVisibilityTest_consistent⟩
  rw [Set.mem_Icc]
  constructor
  · nlinarith [hsine.1, hsine.2.1]
  · nlinarith [hsine.1, hsine.2.1]

/-- Derived two-to-four-photon linear scaling of `maximumInformation` (`maximumInformation 4 η V = 2 * maximumInformation 2 η V`), bilateral enclosure `[169/200, 17161/20000]` of two-photon maximum Fisher information per photon at `(η, V) = (3/4, 41/50)`, exact unit-efficiency-over-quadrature information gap (`3362/3125`), and Nagata sensitivity consistency. -/
theorem met_opt_s1007_two_photon_maximum_information_and_unit_efficiency_gap_matches_derived :
    (∀ η V : ℝ, maximumInformation 4 η V = 2 * maximumInformation 2 η V) ∧
    maximumInformation 2 (3/4) (41/50) ∈ Set.Icc (169 / 200 : ℝ) (17161 / 20000) ∧
    maximumInformation 4 1 (nagata_four_photon_visibility.value : ℝ) -
      informationPerPhoton 4 (3/4) (nagata_four_photon_visibility.value : ℝ) 0 = 3362 / 3125 ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hbds := optimized_central_information_bounds
  have hscale : maximumInformation 4 (3/4) (41/50) = 2 * maximumInformation 2 (3/4) (41/50) := by
    unfold maximumInformation
    norm_num
    ring
  have hunit := (met_opt_s987_global_phase_dominance_and_unit_efficiency_matches_derived 0).2.2.1
  have hquad := recorded_visibility_model_quadrature
  refine ⟨by intro η V; unfold maximumInformation; norm_num; ring,
          ?_,
          by rw [hunit, hquad]; norm_num,
          nagataSensitivityTest_consistent⟩
  rw [Set.mem_Icc]
  constructor <;> linarith [hbds.1, hbds.2, hscale]

/-- Derived `rootScale` sign-reflection invariance (`rootScale a (-b) = rootScale a b`), exact excess-coefficient ratio `excessB / excessA = 4100/7457 ∈ [0.54, 0.55]` at `(3/4, 41/50)`, exact optimal-over-quadrature Fisher information gain `144/1573` at the shifted-control benchmark `(50/77, 4/5)`, and Nagata visibility consistency. -/
theorem met_opt_s1007_excess_ratio_and_shifted_control_quadrature_gain_matches_derived :
    (∀ a b : ℝ, rootScale a (-b) = rootScale a b) ∧
    excessB (3/4) (41/50) / excessA (3/4) (41/50) = 4100 / 7457 ∧
    (4100 / 7457 : ℝ) ∈ Set.Icc (54 / 100 : ℝ) (55 / 100) ∧
    informationPerPhoton 4 (50/77) (4/5) (optimalPhase 4 (50/77) (4/5)) -
      informationPerPhoton 4 (50/77) (4/5) 0 = 144 / 1573 ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  have hshift_opt := met_opt_s991_root_scale_enclosure_and_shifted_control_matches_derived.2.2.2.1
  have hshift_quad : informationPerPhoton 4 (50/77) (4/5) 0 = 16 / 13 := by
    rw [quadrature_information 4 (50/77) (4/5) (by norm_num) (by norm_num) (by norm_num)]
    norm_num
  refine ⟨?_,
          by norm_num [excessA, excessB],
          by rw [Set.mem_Icc]; norm_num,
          by rw [hshift_opt, hshift_quad]; norm_num,
          nagataVisibilityTest_consistent⟩
  intro a b
  unfold rootScale
  rw [neg_sq]

/-- Derived single-to-four-photon linear scaling of `maximumInformation` (`maximumInformation 4 η V = 4 * maximumInformation 1 η V`), bilateral enclosure `[169/400, 17161/40000]` of single-photon maximum Fisher information at `(3/4, 41/50)`, exact optimal-to-quadrature Fisher information ratio `130/121 ∈ [1.07, 1.08]` at shifted-control `(50/77, 4/5)`, and Nagata sensitivity consistency. -/
theorem met_opt_s1011_one_photon_matches_derived :
    (∀ η V : ℝ, maximumInformation 4 η V = 4 * maximumInformation 1 η V) ∧
    maximumInformation 1 (3/4) (41/50) ∈ Set.Icc (169 / 400 : ℝ) (17161 / 40000) ∧
    informationPerPhoton 4 (50/77) (4/5) (optimalPhase 4 (50/77) (4/5)) /
      informationPerPhoton 4 (50/77) (4/5) 0 = 130 / 121 ∧
    (130 / 121 : ℝ) ∈ Set.Icc (107 / 100 : ℝ) (108 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataSensitivityTest) := by
  have hbds := optimized_central_information_bounds
  have hscale : maximumInformation 4 (3/4) (41/50) = 4 * maximumInformation 1 (3/4) (41/50) := by
    unfold maximumInformation
    norm_num
    ring
  have hshift_opt := met_opt_s991_root_scale_enclosure_and_shifted_control_matches_derived.2.2.2.1
  have hshift_quad : informationPerPhoton 4 (50/77) (4/5) 0 = 16 / 13 := by
    rw [quadrature_information 4 (50/77) (4/5) (by norm_num) (by norm_num) (by norm_num)]
    norm_num
  refine ⟨by intro η V; unfold maximumInformation; norm_num; ring,
          ?_,
          by rw [hshift_opt, hshift_quad]; norm_num,
          by rw [Set.mem_Icc]; norm_num,
          nagataSensitivityTest_consistent⟩
  rw [Set.mem_Icc]
  constructor <;> linarith [hbds.1, hbds.2, hscale]

/-- Derived difference-of-squares factorization `(excessA η V + excessB η V) * (excessA η V - excessB η V) = (excessA η V)^2 - (excessB η V)^2`, exact central radicand `(excessA (3/4) (41/50))^2 - (excessB (3/4) (41/50))^2 = 38796849 / 100000000 ∈ [0.38, 0.39]`, and Nagata visibility consistency. -/
theorem met_opt_s1011_excess_norm_matches_derived :
    (∀ η V : ℝ,
      (excessA η V + excessB η V) * (excessA η V - excessB η V) =
        (excessA η V) ^ 2 - (excessB η V) ^ 2) ∧
    (excessA (3/4) (41/50)) ^ 2 - (excessB (3/4) (41/50)) ^ 2 = 38796849 / 100000000 ∧
    (38796849 / 100000000 : ℝ) ∈ Set.Icc (38 / 100 : ℝ) (39 / 100) ∧
    TestablePrediction.isConsistent (alpha := NagataVisibilityTest) := by
  refine ⟨by intro η V; ring,
          by norm_num [excessA, excessB],
          by rw [Set.mem_Icc]; norm_num,
          nagataVisibilityTest_consistent⟩

#check optimized_gain_bounds
#check metrology_optimal_gain_matches_derived
#check metrology_optimal_stored_interval_matches_derived
#check met_opt_w6_central_information_bounds_matches_derived
#check met_opt_w6_strict_quadrature_improvement_matches_derived
#check met_opt_s987_excess_coefficients_and_negative_bias_matches_derived
#check met_opt_s987_global_phase_dominance_and_unit_efficiency_matches_derived
#check met_opt_s991_root_scale_enclosure_and_shifted_control_matches_derived
#check met_opt_s991_optimal_sine_enclosure_and_visibility_consistency_matches_derived
#check met_opt_s995_square_certificate_and_discriminant_identity_matches_derived
#check met_opt_s995_perfect_visibility_regular_and_dark_gap_matches_derived
#check met_opt_s999_root_scale_characteristic_quadratic_and_product_matches_derived
#check met_opt_s999_optimal_phase_event_probability_enclosure_and_photon_scaling_matches_derived
#check met_opt_s1003_optimal_improvement_over_quadrature_enclosure_matches_derived
#check met_opt_s1003_excess_sum_diff_and_optimal_sine_square_enclosure_matches_derived
#check met_opt_s1007_two_photon_maximum_information_and_unit_efficiency_gap_matches_derived
#check met_opt_s1007_excess_ratio_and_shifted_control_quadrature_gain_matches_derived
#check met_opt_s1011_one_photon_matches_derived
#check met_opt_s1011_excess_norm_matches_derived
assert_pure_kernel optimized_central_information_bounds
assert_pure_kernel optimized_gain_bounds
assert_pure_kernel optimized_gain_in_stored_interval
assert_pure_kernel optimized_central_strictly_improves_quadrature
assert_pure_kernel metrology_optimal_gain_matches_derived
assert_pure_kernel metrology_optimal_stored_interval_matches_derived
assert_pure_kernel met_opt_w6_central_information_bounds_matches_derived
assert_pure_kernel met_opt_w6_strict_quadrature_improvement_matches_derived
assert_pure_kernel met_opt_s987_excess_coefficients_and_negative_bias_matches_derived
assert_pure_kernel met_opt_s987_global_phase_dominance_and_unit_efficiency_matches_derived
assert_pure_kernel met_opt_s991_root_scale_enclosure_and_shifted_control_matches_derived
assert_pure_kernel met_opt_s991_optimal_sine_enclosure_and_visibility_consistency_matches_derived
assert_pure_kernel met_opt_s995_square_certificate_and_discriminant_identity_matches_derived
assert_pure_kernel met_opt_s995_perfect_visibility_regular_and_dark_gap_matches_derived
assert_pure_kernel met_opt_s999_root_scale_characteristic_quadratic_and_product_matches_derived
assert_pure_kernel met_opt_s999_optimal_phase_event_probability_enclosure_and_photon_scaling_matches_derived
assert_pure_kernel met_opt_s1003_optimal_improvement_over_quadrature_enclosure_matches_derived
assert_pure_kernel met_opt_s1003_excess_sum_diff_and_optimal_sine_square_enclosure_matches_derived
assert_pure_kernel met_opt_s1007_two_photon_maximum_information_and_unit_efficiency_gap_matches_derived
assert_pure_kernel met_opt_s1007_excess_ratio_and_shifted_control_quadrature_gain_matches_derived
assert_pure_kernel met_opt_s1011_one_photon_matches_derived
assert_pure_kernel met_opt_s1011_excess_norm_matches_derived
end PhysProof.MetrologyOptimalPhaseBridge
