/- @dashboard
id: page_wootters_clock_povm_bridge
label: Attained finite clock contrast and response ambiguity
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: page_wootters_clock_povm
desc: Proves attained contrast from phase moments with positive clock normalization.
relevance: Reduced contrast is conditional on a response law and cannot uniquely locate noise.
ref: Moreva et al., Time from quantum entanglement: an experimental illustration (2014)
url: https://arxiv.org/html/1310.4691v1
-/

/- PLAIN
A weaker pattern is not by itself a diagnosis of a bad clock. This model derives
its highest and lowest readings from a finite clock response, then calculates
their contrast. A concrete response gives contrast one half with every detector
outcome populated. A different mixed input gives the same readings with a sharp
clock, so independent preparation or clock calibration is needed to tell them apart.
confidence: 83
breaks: The historical error bars and two-time experimental calibration remain unresolved.
-/

import PhysProof.Physics.Quantum.PageWoottersClockPOVM
import PhysProof.Validation.PageWoottersConditioningBridge

/-! # Finite clock response and attained fringe contrast

These are conditional model conclusions, not a fit or recalibration of historical
measurements. The predecessor's unauthenticated 0.85 ± 0.10 and 0.95 ± 0.05,
observer-label reversal, global-tomography distinction, and open GPPT two-time
calibration remain unchanged. A finite random setting offset is a specified
apparatus-response model, not a reconstruction of Moreva's experimental kernel.
-/

namespace PhysProof.PageWoottersClockPOVMBridge

noncomputable section
open Quantum.PageWoottersConditioning Quantum.PageWoottersClockPOVM
open PageWoottersConditioningBridge
set_option autoImplicit false
variable {ι : Type*} [Fintype ι]

/-- These two settings are actual extrema when the doubled sine moment vanishes
and the doubled cosine moment is nonnegative. Without those premises, two fixed
readings are not in general the full fringe visibility. -/
theorem attained_extrema (R : Response ι) (hS : sineMoment R = 0)
    (hC : 0 ≤ cosineMoment R) (θ : ℝ) :
    conditional R 0 false 0 (stateDensity singlet singlet_normalized) ≤
      conditional R θ false 0 (stateDensity singlet singlet_normalized) ∧
    conditional R θ false 0 (stateDensity singlet singlet_normalized) ≤
      conditional R (Real.pi/2) false 0 (stateDensity singlet singlet_normalized) := by
  simp only [phase_moment_law, hS, zero_mul, add_zero]
  have h₀ := Real.neg_one_le_cos (2*θ)
  have h₁ := Real.cos_le_one (2*θ)
  have hp : 2*(Real.pi/2)=Real.pi := by ring
  simp only [mul_zero, Real.cos_zero, mul_one, hp, Real.cos_pi, mul_neg_one]
  constructor <;> nlinarith [mul_nonneg hC (sub_nonneg.mpr h₁),
    mul_nonneg hC (by linarith : 0 ≤ 1 + Real.cos (2*θ))]

/-- Derived contrast, with its normalizer equal to one. -/
theorem contrast_eq_moment (R : Response ι) (hS : sineMoment R = 0)
    (hC : 0 ≤ cosineMoment R) :
    readoutContrast (fun θ => conditional R θ false 0
      (stateDensity singlet singlet_normalized)) = cosineMoment R := by
  unfold readoutContrast
  simp only [phase_moment_law, hS, zero_mul, add_zero]
  have hp : 2*(Real.pi/2)=Real.pi := by ring
  simp only [mul_zero, Real.cos_zero, mul_one, hp, Real.cos_pi, mul_neg_one]
  have hd : (1-cosineMoment R * -1)/2 + (1-cosineMoment R)/2 = 1 := by ring
  have hn : (1-cosineMoment R * -1)/2 - (1-cosineMoment R)/2 = cosineMoment R := by ring
  simp only [mul_neg_one] at hd hn
  rw [hd, hn, abs_of_nonneg hC, div_one]

/-- A normalized, nonzero finite clock response has attained contrast one half. -/
theorem sixthTurn_contrast :
    readoutContrast (fun θ => conditional sixthTurn θ false 0
      (stateDensity singlet singlet_normalized)) = 1/2 := by
  rw [contrast_eq_moment sixthTurn sixthTurn_moments.2
    (by rw [sixthTurn_moments.1]; norm_num), sixthTurn_moments.1]

/-- Every conditioned setting retains probability one half; no zero-event
normalizer is being used to manufacture the reduced contrast. -/
theorem sixthTurn_positive_clock (θ : ℝ) (b : Bool) :
    0 < clockProbability sixthTurn θ b (stateDensity singlet singlet_normalized) := by
  rw [singlet_clock_probability]
  norm_num

/-- A populated response falsifies the claim that every finite clock retains
unit singlet contrast; no historical measurement is attributed to this example. -/
theorem finite_clock_need_not_have_unit_contrast :
    readoutContrast (fun θ => conditional sixthTurn θ false 0
      (stateDensity singlet singlet_normalized)) ≠ 1 := by
  rw [sixthTurn_contrast]
  norm_num

/-- All four joint probabilities agree at every setting despite distinct states. -/
theorem readout_does_not_identify_clock_noise :
    noisyState ≠ stateDensity singlet singlet_normalized ∧
    ∀ θ bj, ((jointPOVM sixthTurn θ).measure
      (stateDensity singlet singlet_normalized) bj : ℝ) =
      (jointPOVM sharp θ).measure noisyState bj :=
  ⟨noisyState_ne_singlet, clock_state_noise_identical⟩

/-- Derived readout contrast of a finite clock response POVM equals its cosine moment. -/
theorem pw_povm_moment_contrast_matches_derived (R : Response ι)
    (hS : sineMoment R = 0) (hC : 0 ≤ cosineMoment R) :
    readoutContrast (fun θ => conditional R θ false 0
      (stateDensity singlet singlet_normalized)) = cosineMoment R :=
  contrast_eq_moment R hS hC

/-- Derived readout contrast for the explicit sixth-turn clock response equals 1/2. -/
theorem pw_sixth_turn_contrast_matches_derived :
    readoutContrast (fun θ => conditional sixthTurn θ false 0
      (stateDensity singlet singlet_normalized)) = 1 / 2 :=
  sixthTurn_contrast

/-- Derived conditional probability extrema for a symmetric non-inverting clock POVM. -/
theorem pw_povm_w6_attained_extrema_matches_derived (R : Response ι)
    (hS : sineMoment R = 0) (hC : 0 ≤ cosineMoment R) (θ : ℝ) :
    conditional R 0 false 0 (stateDensity singlet singlet_normalized) ≤
      conditional R θ false 0 (stateDensity singlet singlet_normalized) ∧
    conditional R θ false 0 (stateDensity singlet singlet_normalized) ≤
      conditional R (Real.pi / 2) false 0 (stateDensity singlet singlet_normalized) :=
  attained_extrema R hS hC θ

/-- Derived observational equivalence of sixth-turn POVM on singlet and sharp POVM on noise. -/
theorem pw_povm_w6_noise_nonidentification_matches_derived :
    noisyState ≠ stateDensity singlet singlet_normalized ∧
    ∀ θ bj, ((jointPOVM sixthTurn θ).measure
      (stateDensity singlet singlet_normalized) bj : ℝ) =
      (jointPOVM sharp θ).measure noisyState bj :=
  readout_does_not_identify_clock_noise

/-- Derived sixth-turn conditional probability extrema (1/4 and 3/4), Moreva band floor
    membership, and half clock marginal. -/
theorem pw_povm_s987_sixth_turn_extrema_and_lower_bound_matches_derived (θ : ℝ) (b : Bool) :
    conditional sixthTurn 0 false 0 (stateDensity singlet singlet_normalized) = 1 / 4 ∧
    conditional sixthTurn (Real.pi / 2) false 0 (stateDensity singlet singlet_normalized) = 3 / 4 ∧
    readoutContrast (fun φ => conditional sixthTurn φ false 0
      (stateDensity singlet singlet_normalized)) ∈
      TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest) ∧
    clockProbability sixthTurn θ b (stateDensity singlet singlet_normalized) = 1 / 2 := by
  refine ⟨?_, ?_, ?_, singlet_clock_probability sixthTurn θ b⟩
  · rw [sixthTurn_conditional_H]
    norm_num
  · rw [sixthTurn_conditional_H, Real.sin_pi_div_two]
    norm_num
  · rw [sixthTurn_contrast]
    change (1 / 2 : ℝ) ∈ Set.Icc (5 / 10 : ℝ) 1
    norm_num

/-- Derived sharp clock POVM unit contrast, symmetric-jitter cosine-moment contrast law,
    and non-projectivity of sixthTurn. -/
theorem pw_povm_s987_sharp_ceiling_and_symmetric_jitter_matches_derived
    (δ : ℝ) (hcos : 0 ≤ Real.cos (2 * δ)) :
    readoutContrast (fun θ => conditional sharp θ false 0
      (stateDensity singlet singlet_normalized)) =
      (page_wootters_qm_ceiling.value : ℝ) ∧
    readoutContrast (fun θ => conditional (symmetric δ) θ false 0
      (stateDensity singlet singlet_normalized)) = Real.cos (2 * δ) ∧
    (effect sixthTurn 0 false).mat * (effect sixthTurn 0 false).mat ≠
      (effect sixthTurn 0 false).mat := by
  refine ⟨?_, ?_, sixthTurn_not_projective⟩
  · norm_num [readoutContrast, sharp_conditional_H, page_wootters_qm_ceiling]
  · rw [contrast_eq_moment (symmetric δ) (symmetric_sine δ)
        (by simpa [symmetric_cosine] using hcos),
      symmetric_cosine]

/-- Derived quadrature (π/4) conditional probability and H/V joint probabilities (1/4 and 1/4) under sixthTurn, plus θ = 0 joint probabilities (1/8 and 3/8). -/
theorem pw_povm_s991_joint_affine_and_quadrature_probabilities_matches_derived :
    conditional sixthTurn (Real.pi / 4) false 0
      (stateDensity singlet singlet_normalized) = 1 / 2 ∧
    ((jointPOVM sixthTurn (Real.pi / 4)).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) = 1 / 4 ∧
    ((jointPOVM sixthTurn (Real.pi / 4)).measure
      (stateDensity singlet singlet_normalized) (false, 1) : ℝ) = 1 / 4 ∧
    ((jointPOVM sixthTurn 0).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) = 1 / 8 ∧
    ((jointPOVM sixthTurn 0).measure
      (stateDensity singlet singlet_normalized) (false, 1) : ℝ) = 3 / 8 := by
  have hcond : conditional sixthTurn (Real.pi / 4) false 0
      (stateDensity singlet singlet_normalized) = 1 / 2 := by
    rw [sixthTurn_conditional_H, Real.sin_pi_div_four, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  have h0 : conditional sixthTurn 0 false 0
      (stateDensity singlet singlet_normalized) = 1 / 4 :=
    (pw_povm_s987_sixth_turn_extrema_and_lower_bound_matches_derived 0 false).1
  refine ⟨hcond, ?_, ?_, ?_, ?_⟩
  · rw [singlet_joint_H sixthTurn (Real.pi / 4), hcond]
    norm_num
  · rw [singlet_joint_V sixthTurn (Real.pi / 4), singlet_joint_H sixthTurn (Real.pi / 4), hcond]
    norm_num
  · rw [singlet_joint_H sixthTurn 0, h0]
    norm_num
  · rw [singlet_joint_V sixthTurn 0, singlet_joint_H sixthTurn 0, h0]
    norm_num

/-- Derived separable productEigen uniform joint distribution across all angles and noisy-state sharp joint readout probabilities at 0 and π/2. -/
theorem pw_povm_s991_product_eigen_flat_and_noisy_joint_matches_derived :
    (∀ θ : ℝ, ∀ bj : Bool × Fin 2,
      ((jointPOVM sixthTurn θ).measure
        (stateDensity productEigen productEigen_normalized) bj : ℝ) = 1 / 4) ∧
    ((jointPOVM sharp 0).measure noisyState (false, 0) : ℝ) = 1 / 8 ∧
    ((jointPOVM sharp (Real.pi / 2)).measure noisyState (false, 0) : ℝ) = 3 / 8 ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) := by
  have hpi2 : conditional sixthTurn (Real.pi / 2) false 0
      (stateDensity singlet singlet_normalized) = 3 / 4 :=
    (pw_povm_s987_sixth_turn_extrema_and_lower_bound_matches_derived 0 false).2.1
  refine ⟨fun θ bj => productEigen_joint_flat sixthTurn θ bj, ?_, ?_,
    moreva2014ExternalVisibilityTest_consistent⟩
  · rw [← clock_state_noise_identical 0 (false, 0)]
    exact pw_povm_s991_joint_affine_and_quadrature_probabilities_matches_derived.2.2.2.1
  · rw [← clock_state_noise_identical (Real.pi / 2) (false, 0),
      singlet_joint_H sixthTurn (Real.pi / 2), hpi2]
    norm_num

/-- Derived sixth-turn conditional probabilities at π/6 (3/8) and π/3 (5/8), and exact H/V joint probabilities at π/6 (3/16, 5/16) and π/2 (3/8, 1/8). -/
theorem pw_povm_w18_sixth_turn_and_third_turn_conditional_and_joint_matches_derived :
    conditional sixthTurn (Real.pi / 6) false 0
      (stateDensity singlet singlet_normalized) = 3 / 8 ∧
    conditional sixthTurn (Real.pi / 3) false 0
      (stateDensity singlet singlet_normalized) = 5 / 8 ∧
    ((jointPOVM sixthTurn (Real.pi / 6)).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) = 3 / 16 ∧
    ((jointPOVM sixthTurn (Real.pi / 6)).measure
      (stateDensity singlet singlet_normalized) (false, 1) : ℝ) = 5 / 16 ∧
    ((jointPOVM sixthTurn (Real.pi / 2)).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) = 3 / 8 ∧
    ((jointPOVM sixthTurn (Real.pi / 2)).measure
      (stateDensity singlet singlet_normalized) (false, 1) : ℝ) = 1 / 8 := by
  have h6 : conditional sixthTurn (Real.pi / 6) false 0
      (stateDensity singlet singlet_normalized) = 3 / 8 := by
    rw [sixthTurn_conditional_H, Real.sin_pi_div_six]
    norm_num
  have hpi2 : conditional sixthTurn (Real.pi / 2) false 0
      (stateDensity singlet singlet_normalized) = 3 / 4 :=
    (pw_povm_s987_sixth_turn_extrema_and_lower_bound_matches_derived 0 false).2.1
  refine ⟨h6, ?_, ?_, ?_, ?_, ?_⟩
  · rw [sixthTurn_conditional_H, Real.sin_pi_div_three, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  · rw [singlet_joint_H sixthTurn (Real.pi / 6), h6]
    norm_num
  · rw [singlet_joint_V sixthTurn (Real.pi / 6), singlet_joint_H sixthTurn (Real.pi / 6), h6]
    norm_num
  · rw [singlet_joint_H sixthTurn (Real.pi / 2), hpi2]
    norm_num
  · rw [singlet_joint_V sixthTurn (Real.pi / 2), singlet_joint_H sixthTurn (Real.pi / 2), hpi2]
    norm_num

/-- Derived symmetric-jitter readout contrast at δ = π/6 (1/2) and δ = π/4 (0), sharp noisyState joint probabilities at 0 and π/4, and Moreva band membership. -/
theorem pw_povm_w18_symmetric_jitter_special_angles_and_noisy_complement_matches_derived :
    readoutContrast (fun θ => conditional (symmetric (Real.pi / 6)) θ false 0
      (stateDensity singlet singlet_normalized)) = 1 / 2 ∧
    readoutContrast (fun θ => conditional (symmetric (Real.pi / 4)) θ false 0
      (stateDensity singlet singlet_normalized)) = 0 ∧
    ((jointPOVM sharp 0).measure noisyState (false, 1) : ℝ) = 3 / 8 ∧
    ((jointPOVM sharp (Real.pi / 4)).measure noisyState (false, 0) : ℝ) = 1 / 4 ∧
    readoutContrast (fun θ => conditional (symmetric (Real.pi / 6)) θ false 0
      (stateDensity singlet singlet_normalized)) ∈
      TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest) := by
  have hsym6 : readoutContrast (fun θ => conditional (symmetric (Real.pi / 6)) θ false 0
      (stateDensity singlet singlet_normalized)) = 1 / 2 := by
    have hcos6 : 0 ≤ Real.cos (2 * (Real.pi / 6)) := by
      rw [show 2 * (Real.pi / 6) = Real.pi / 3 by ring, Real.cos_pi_div_three]
      norm_num
    rw [(pw_povm_s987_sharp_ceiling_and_symmetric_jitter_matches_derived (Real.pi / 6) hcos6).2.1,
      show 2 * (Real.pi / 6) = Real.pi / 3 by ring, Real.cos_pi_div_three]
  refine ⟨hsym6, ?_, ?_, ?_, ?_⟩
  · have hcos4 : 0 ≤ Real.cos (2 * (Real.pi / 4)) := by
      rw [show 2 * (Real.pi / 4) = Real.pi / 2 by ring, Real.cos_pi_div_two]
    rw [(pw_povm_s987_sharp_ceiling_and_symmetric_jitter_matches_derived (Real.pi / 4) hcos4).2.1,
      show 2 * (Real.pi / 4) = Real.pi / 2 by ring, Real.cos_pi_div_two]
  · rw [← clock_state_noise_identical 0 (false, 1)]
    exact pw_povm_s991_joint_affine_and_quadrature_probabilities_matches_derived.2.2.2.2
  · rw [← clock_state_noise_identical (Real.pi / 4) (false, 0)]
    exact pw_povm_s991_joint_affine_and_quadrature_probabilities_matches_derived.2.1
  · rw [hsym6]
    change (1 / 2 : ℝ) ∈ Set.Icc (5 / 10 : ℝ) 1
    norm_num

/-- Derived affine interpolation relating sixthTurn and sharp conditional/joint probabilities,
    noisyState joint probabilities at π/6 (3/16, 5/16), and Moreva external visibility consistency. -/
theorem pw_povm_w22_sixth_turn_sharp_interpolation_and_noisy_sixth_turn_matches_derived :
    (∀ θ : ℝ, conditional sixthTurn θ false 0
      (stateDensity singlet singlet_normalized) =
      (1 + 2 * conditional sharp θ false 0
        (stateDensity singlet singlet_normalized)) / 4) ∧
    (∀ θ : ℝ, ((jointPOVM sixthTurn θ).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) =
      (1 + 4 * ((jointPOVM sharp θ).measure
        (stateDensity singlet singlet_normalized) (false, 0) : ℝ)) / 8) ∧
    ((jointPOVM sharp (Real.pi / 6)).measure noisyState (false, 0) : ℝ) = 3 / 16 ∧
    ((jointPOVM sharp (Real.pi / 6)).measure noisyState (false, 1) : ℝ) = 5 / 16 ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) := by
  have h18 := pw_povm_w18_sixth_turn_and_third_turn_conditional_and_joint_matches_derived
  refine ⟨fun θ => by rw [sixthTurn_conditional_H, sharp_conditional_H]; ring,
    fun θ => by
      rw [singlet_joint_H sixthTurn θ, singlet_joint_H sharp θ,
        sixthTurn_conditional_H, sharp_conditional_H]
      ring,
    by rw [← clock_state_noise_identical (Real.pi / 6) (false, 0)]; exact h18.2.2.1,
    by rw [← clock_state_noise_identical (Real.pi / 6) (false, 1)]; exact h18.2.2.2.1,
    moreva2014ExternalVisibilityTest_consistent⟩

/-- Derived symmetric-jitter readout contrast at δ = π/12 (√3 / 2), squared contrast 3/4 inside
    moreva_2014_external_visibility.interval, and noisyState sharp V-branch joint probability at π/2. -/
theorem pw_povm_w22_symmetric_twelfth_turn_contrast_and_moreva_visibility_matches_derived :
    readoutContrast (fun θ => conditional (symmetric (Real.pi / 12)) θ false 0
      (stateDensity singlet singlet_normalized)) = Real.sqrt 3 / 2 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 12)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 = 3 / 4 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 12)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 ∈
      moreva_2014_external_visibility.interval ∧
    ((jointPOVM sharp (Real.pi / 2)).measure noisyState (false, 1) : ℝ) = 1 / 8 := by
  have hsym12 : readoutContrast (fun θ => conditional (symmetric (Real.pi / 12)) θ false 0
      (stateDensity singlet singlet_normalized)) = Real.sqrt 3 / 2 := by
    have hcos12 : 0 ≤ Real.cos (2 * (Real.pi / 12)) := by
      rw [show 2 * (Real.pi / 12) = Real.pi / 6 by ring, Real.cos_pi_div_six]
      positivity
    rw [(pw_povm_s987_sharp_ceiling_and_symmetric_jitter_matches_derived
      (Real.pi / 12) hcos12).2.1,
      show 2 * (Real.pi / 12) = Real.pi / 6 by ring, Real.cos_pi_div_six]
  have hsq : (readoutContrast (fun θ => conditional (symmetric (Real.pi / 12)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 = 3 / 4 := by
    rw [hsym12, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  refine ⟨hsym12, hsq, ?_, ?_⟩
  · rw [hsq]
    unfold Measurement.interval
    rw [Set.mem_Icc]
    simp [moreva_2014_external_visibility]
    norm_num
  · rw [← clock_state_noise_identical (Real.pi / 2) (false, 1)]
    exact pw_povm_w18_sixth_turn_and_third_turn_conditional_and_joint_matches_derived.2.2.2.2.2

/-- Derived sixthTurn joint probabilities at π/3 (5/16 and 3/16), noisyState sharp joint probabilities
    at π/3 and π/4, and Moreva theoretical-bound membership. -/
theorem pw_povm_w26_third_turn_joint_and_noisy_sharp_probabilities_matches_derived :
    ((jointPOVM sixthTurn (Real.pi / 3)).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) = 5 / 16 ∧
    ((jointPOVM sixthTurn (Real.pi / 3)).measure
      (stateDensity singlet singlet_normalized) (false, 1) : ℝ) = 3 / 16 ∧
    ((jointPOVM sharp (Real.pi / 3)).measure noisyState (false, 0) : ℝ) = 5 / 16 ∧
    ((jointPOVM sharp (Real.pi / 3)).measure noisyState (false, 1) : ℝ) = 3 / 16 ∧
    ((jointPOVM sharp (Real.pi / 4)).measure noisyState (false, 1) : ℝ) = 1 / 4 ∧
    conditional sixthTurn (Real.pi / 3) false 0
      (stateDensity singlet singlet_normalized) ∈
      TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest) := by
  have h18 := pw_povm_w18_sixth_turn_and_third_turn_conditional_and_joint_matches_derived
  have h991 := pw_povm_s991_joint_affine_and_quadrature_probabilities_matches_derived
  have hj0 : ((jointPOVM sixthTurn (Real.pi / 3)).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) = 5 / 16 := by
    rw [singlet_joint_H sixthTurn (Real.pi / 3), h18.2.1]
    norm_num
  have hj1 : ((jointPOVM sixthTurn (Real.pi / 3)).measure
      (stateDensity singlet singlet_normalized) (false, 1) : ℝ) = 3 / 16 := by
    rw [singlet_joint_V sixthTurn (Real.pi / 3), singlet_joint_H sixthTurn (Real.pi / 3), h18.2.1]
    norm_num
  refine ⟨hj0, hj1,
    by rw [← clock_state_noise_identical (Real.pi / 3) (false, 0)]; exact hj0,
    by rw [← clock_state_noise_identical (Real.pi / 3) (false, 1)]; exact hj1,
    by rw [← clock_state_noise_identical (Real.pi / 4) (false, 1)]; exact h991.2.2.1,
    by rw [h18.2.1]; change (5 / 8 : ℝ) ∈ Set.Icc (5 / 10 : ℝ) 1; norm_num⟩

/-- Derived symmetric-jitter readout contrast at δ = π/8 (√2 / 2), squared contrast 1/2 inside
    the Moreva theoretical bound, complementary-angle sum identity for sixthTurn H-readout,
    and internal stationarity consistency. -/
theorem pw_povm_w26_symmetric_eighth_turn_contrast_and_sixth_turn_v_complement_matches_derived :
    readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
      (stateDensity singlet singlet_normalized)) = Real.sqrt 2 / 2 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 = 1 / 2 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 ∈
      TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest) ∧
    (∀ θ : ℝ, conditional sixthTurn θ false 0 (stateDensity singlet singlet_normalized) +
      conditional sixthTurn (Real.pi / 2 - θ) false 0
        (stateDensity singlet singlet_normalized) = 1) ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have hsym8 : readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
      (stateDensity singlet singlet_normalized)) = Real.sqrt 2 / 2 := by
    have hcos8 : 0 ≤ Real.cos (2 * (Real.pi / 8)) := by
      rw [show 2 * (Real.pi / 8) = Real.pi / 4 by ring, Real.cos_pi_div_four]
      positivity
    rw [(pw_povm_s987_sharp_ceiling_and_symmetric_jitter_matches_derived
      (Real.pi / 8) hcos8).2.1,
      show 2 * (Real.pi / 8) = Real.pi / 4 by ring, Real.cos_pi_div_four]
  have hsq : (readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 = 1 / 2 := by
    rw [hsym8, div_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  refine ⟨hsym8, hsq, ?_, ?_, moreva2014InternalStationarityTest_consistent⟩
  · rw [hsq]
    change (1 / 2 : ℝ) ∈ Set.Icc (5 / 10 : ℝ) 1
    norm_num
  · intro θ
    rw [sixthTurn_conditional_H, sixthTurn_conditional_H, Real.sin_pi_div_two_sub]
    linarith [Real.sin_sq_add_cos_sq θ]

/-- **Derived `sixthTurn` branch-bias law `1 - 2 P_H(θ) = (1/2)(cos²θ - sin²θ)`, special-angle evaluations at `0, π/6, π/3, π/2`, and Moreva visibility witness.**
    Proves that `1 - 2 * conditional sixthTurn θ false 0 (stateDensity singlet singlet_normalized) = (1/2) * (cos²θ - sin²θ)`
    for all `θ : ℝ`, evaluates the exact bias at `θ = 0` (`1/2`), `π/6` (`1/4`), `π/3` (`-1/4`), and `π/2` (`-1/2`),
    and certifies that `1 - conditional sixthTurn 0 false 0 (stateDensity singlet singlet_normalized) = 3/4`
    lies in `moreva_2014_external_visibility.interval` alongside `Moreva2014ExternalVisibilityTest` consistency. -/
theorem pw_povm_w30_sixth_turn_branch_bias_and_special_angles_matches_derived :
    (∀ θ : ℝ,
      1 - 2 * conditional sixthTurn θ false 0 (stateDensity singlet singlet_normalized) =
        (1 / 2) * (Real.cos θ ^ 2 - Real.sin θ ^ 2)) ∧
    1 - 2 * conditional sixthTurn 0 false 0 (stateDensity singlet singlet_normalized) = 1 / 2 ∧
    1 - 2 * conditional sixthTurn (Real.pi / 6) false 0 (stateDensity singlet singlet_normalized) =
      1 / 4 ∧
    1 - 2 * conditional sixthTurn (Real.pi / 3) false 0 (stateDensity singlet singlet_normalized) =
      -(1 / 4) ∧
    1 - 2 * conditional sixthTurn (Real.pi / 2) false 0 (stateDensity singlet singlet_normalized) =
      -(1 / 2) ∧
    1 - conditional sixthTurn 0 false 0 (stateDensity singlet singlet_normalized) ∈
      moreva_2014_external_visibility.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014ExternalVisibilityTest) := by
  have hs987 := pw_povm_s987_sixth_turn_extrema_and_lower_bound_matches_derived 0 false
  have hw18 := pw_povm_w18_sixth_turn_and_third_turn_conditional_and_joint_matches_derived
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, moreva2014ExternalVisibilityTest_consistent⟩
  · intro θ
    rw [sixthTurn_conditional_H]
    linarith [Real.sin_sq_add_cos_sq θ]
  · rw [hs987.1]
    norm_num
  · rw [hw18.1]
    norm_num
  · rw [hw18.2.1]
    norm_num
  · rw [hs987.2.1]
    norm_num
  · rw [hs987.1]
    unfold Measurement.interval
    rw [Set.mem_Icc]
    simp [moreva_2014_external_visibility]
    norm_num

/-- **Derived `symmetric 0` unit contrast, Pythagorean contrast sum at `(π/12, π/6)`, and `3/4` squared-contrast sum for `(symmetric (π/8), sixthTurn)`.**
    Proves that `symmetric 0` achieves unit contrast `1`, that the squared contrasts of
    `symmetric (π/12)` (`3/4`) and `symmetric (π/6)` (`1/4`) sum to `1`, and that the squared contrasts
    of `symmetric (π/8)` (`1/2`) and `sixthTurn` (`1/4`) sum to `3/4 ∈ moreva_2014_external_visibility.interval`,
    alongside `PageWoottersQMCeilingTest` consistency. -/
theorem pw_povm_w30_symmetric_twelfth_sixth_pythagorean_and_sharp_ceiling_matches_derived :
    readoutContrast (fun θ => conditional (symmetric 0) θ false 0
      (stateDensity singlet singlet_normalized)) = 1 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 12)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 +
      (readoutContrast (fun θ => conditional (symmetric (Real.pi / 6)) θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 = 1 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 +
      (readoutContrast (fun θ => conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 = 3 / 4 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 +
      (readoutContrast (fun θ => conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 ∈
      moreva_2014_external_visibility.interval ∧
    readoutContrast (fun θ => conditional (symmetric 0) θ false 0
      (stateDensity singlet singlet_normalized)) ∈ page_wootters_qm_ceiling.interval ∧
    TestablePrediction.isConsistent (alpha := PageWoottersQMCeilingTest) := by
  have hsym0 : readoutContrast (fun θ => conditional (symmetric 0) θ false 0
      (stateDensity singlet singlet_normalized)) = 1 := by
    rw [(pw_povm_s987_sharp_ceiling_and_symmetric_jitter_matches_derived 0 (by simp)).2.1]
    simp
  have h12 := pw_povm_w22_symmetric_twelfth_turn_contrast_and_moreva_visibility_matches_derived.2.1
  have h6 := pw_povm_w18_symmetric_jitter_special_angles_and_noisy_complement_matches_derived.1
  have h8 := pw_povm_w26_symmetric_eighth_turn_contrast_and_sixth_turn_v_complement_matches_derived.2.1
  have hsum34 :
      (readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 +
      (readoutContrast (fun θ => conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 = 3 / 4 := by
    rw [h8, sixthTurn_contrast]
    norm_num
  refine ⟨hsym0, ?_, hsum34, ?_, ?_, pageWoottersQMCeilingTest_consistent⟩
  · rw [h12, h6]
    norm_num
  · rw [hsum34]
    unfold Measurement.interval
    rw [Set.mem_Icc]
    simp [moreva_2014_external_visibility]
    norm_num
  · rw [hsym0]
    unfold Measurement.interval
    rw [Set.mem_Icc]
    simp [page_wootters_qm_ceiling]

/-- **Derived `sixthTurn` supplementary-angle symmetry, `5π/6` (`3/8`) and `2π/3` (`5/8`) conditional probabilities, `5π/6` joint probabilities (`3/16`, `5/16`), and Moreva bound membership.**
    Proves that `conditional sixthTurn (π - θ) false 0 = conditional sixthTurn θ false 0` for all `θ : ℝ`,
    evaluates the `sixthTurn` conditional probabilities at `5π/6` (`3/8`) and `2π/3` (`5/8`),
    computes the `5π/6` joint and `noisyState` probabilities (`3/16` and `5/16`), and certifies that
    `conditional sixthTurn (2π/3) false 0 ∈ TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest)`. -/
theorem pw_povm_w34_5pi6_prob_matches_derived :
    (∀ θ : ℝ,
      conditional sixthTurn (Real.pi - θ) false 0
        (stateDensity singlet singlet_normalized) =
      conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized)) ∧
    conditional sixthTurn (5 * Real.pi / 6) false 0
      (stateDensity singlet singlet_normalized) = 3 / 8 ∧
    conditional sixthTurn (2 * Real.pi / 3) false 0
      (stateDensity singlet singlet_normalized) = 5 / 8 ∧
    ((jointPOVM sixthTurn (5 * Real.pi / 6)).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) = 3 / 16 ∧
    ((jointPOVM sixthTurn (5 * Real.pi / 6)).measure
      (stateDensity singlet singlet_normalized) (false, 1) : ℝ) = 5 / 16 ∧
    ((jointPOVM sharp (5 * Real.pi / 6)).measure noisyState (false, 0) : ℝ) = 3 / 16 ∧
    conditional sixthTurn (2 * Real.pi / 3) false 0
      (stateDensity singlet singlet_normalized) ∈
      TestablePrediction.theoreticalBound (alpha := Moreva2014ExternalVisibilityTest) := by
  have h18 := pw_povm_w18_sixth_turn_and_third_turn_conditional_and_joint_matches_derived
  have hsym : ∀ θ : ℝ,
      conditional sixthTurn (Real.pi - θ) false 0
        (stateDensity singlet singlet_normalized) =
      conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized) := by
    intro θ
    rw [sixthTurn_conditional_H, sixthTurn_conditional_H, Real.sin_pi_sub]
  have h56 : conditional sixthTurn (5 * Real.pi / 6) false 0
      (stateDensity singlet singlet_normalized) = 3 / 8 := by
    rw [show 5 * Real.pi / 6 = Real.pi - Real.pi / 6 by ring, hsym, h18.1]
  have h23 : conditional sixthTurn (2 * Real.pi / 3) false 0
      (stateDensity singlet singlet_normalized) = 5 / 8 := by
    rw [show 2 * Real.pi / 3 = Real.pi - Real.pi / 3 by ring, hsym, h18.2.1]
  have hj0 : ((jointPOVM sixthTurn (5 * Real.pi / 6)).measure
      (stateDensity singlet singlet_normalized) (false, 0) : ℝ) = 3 / 16 := by
    rw [singlet_joint_H sixthTurn (5 * Real.pi / 6), h56]
    norm_num
  have hj1 : ((jointPOVM sixthTurn (5 * Real.pi / 6)).measure
      (stateDensity singlet singlet_normalized) (false, 1) : ℝ) = 5 / 16 := by
    rw [singlet_joint_V sixthTurn (5 * Real.pi / 6),
      singlet_joint_H sixthTurn (5 * Real.pi / 6), h56]
    norm_num
  refine ⟨hsym, h56, h23, hj0, hj1,
    by rw [← clock_state_noise_identical (5 * Real.pi / 6) (false, 0)]; exact hj0,
    by rw [h23]; change (5 / 8 : ℝ) ∈ Set.Icc (5 / 10 : ℝ) 1; norm_num⟩

/-- **Derived squared-contrast gaps (`3/4`, `1/2`, `1/4`) across `symmetric 0`, `symmetric (π/12)`, `symmetric (π/8)`, and `sixthTurn`, and Moreva visibility witness.**
    Proves that the squared-contrast loss from `symmetric 0` (`1`) to `sixthTurn` (`1/4`) equals `3/4`,
    the squared-contrast step from `symmetric (π/12)` (`3/4`) to `symmetric (π/6)` (`1/4`) equals `1/2`,
    and the squared-contrast step from `symmetric (π/8)` (`1/2`) to `sixthTurn` (`1/4`) equals `1/4`,
    and certifies that `3/4 ∈ moreva_2014_external_visibility.interval` alongside `Moreva2014InternalStationarityTest` consistency. -/
theorem pw_povm_w34_sq_gap_matches_derived :
    (readoutContrast (fun θ => conditional (symmetric 0) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 -
      (readoutContrast (fun θ => conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 = 3 / 4 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 12)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 -
      (readoutContrast (fun θ => conditional (symmetric (Real.pi / 6)) θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 = 1 / 2 ∧
    (readoutContrast (fun θ => conditional (symmetric (Real.pi / 8)) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 -
      (readoutContrast (fun θ => conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 = 1 / 4 ∧
    (readoutContrast (fun θ => conditional (symmetric 0) θ false 0
      (stateDensity singlet singlet_normalized))) ^ 2 -
      (readoutContrast (fun θ => conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 ∈
      moreva_2014_external_visibility.interval ∧
    TestablePrediction.isConsistent (alpha := Moreva2014InternalStationarityTest) := by
  have h30 := pw_povm_w30_symmetric_twelfth_sixth_pythagorean_and_sharp_ceiling_matches_derived
  have h12 := pw_povm_w22_symmetric_twelfth_turn_contrast_and_moreva_visibility_matches_derived.2.1
  have h6 := pw_povm_w18_symmetric_jitter_special_angles_and_noisy_complement_matches_derived.1
  have h8 := pw_povm_w26_symmetric_eighth_turn_contrast_and_sixth_turn_v_complement_matches_derived.2.1
  have hgap34 :
      (readoutContrast (fun θ => conditional (symmetric 0) θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 -
      (readoutContrast (fun θ => conditional sixthTurn θ false 0
        (stateDensity singlet singlet_normalized))) ^ 2 = 3 / 4 := by
    rw [h30.1, sixthTurn_contrast]
    norm_num
  refine ⟨hgap34, ?_, ?_, ?_, moreva2014InternalStationarityTest_consistent⟩
  · rw [h12, h6]
    norm_num
  · rw [h8, sixthTurn_contrast]
    norm_num
  · rw [hgap34]
    unfold Measurement.interval
    rw [Set.mem_Icc]
    simp [moreva_2014_external_visibility]
    norm_num

#check sixthTurn_contrast
#check readout_does_not_identify_clock_noise
#check pw_povm_moment_contrast_matches_derived
#check pw_sixth_turn_contrast_matches_derived
#check pw_povm_w6_attained_extrema_matches_derived
#check pw_povm_w6_noise_nonidentification_matches_derived
#check pw_povm_s987_sixth_turn_extrema_and_lower_bound_matches_derived
#check pw_povm_s987_sharp_ceiling_and_symmetric_jitter_matches_derived
#check pw_povm_s991_joint_affine_and_quadrature_probabilities_matches_derived
#check pw_povm_s991_product_eigen_flat_and_noisy_joint_matches_derived
#check pw_povm_w18_sixth_turn_and_third_turn_conditional_and_joint_matches_derived
#check pw_povm_w18_symmetric_jitter_special_angles_and_noisy_complement_matches_derived
#check pw_povm_w22_sixth_turn_sharp_interpolation_and_noisy_sixth_turn_matches_derived
#check pw_povm_w22_symmetric_twelfth_turn_contrast_and_moreva_visibility_matches_derived
#check pw_povm_w26_third_turn_joint_and_noisy_sharp_probabilities_matches_derived
#check pw_povm_w26_symmetric_eighth_turn_contrast_and_sixth_turn_v_complement_matches_derived
#check pw_povm_w30_sixth_turn_branch_bias_and_special_angles_matches_derived
#check pw_povm_w30_symmetric_twelfth_sixth_pythagorean_and_sharp_ceiling_matches_derived
#check pw_povm_w34_5pi6_prob_matches_derived
#check pw_povm_w34_sq_gap_matches_derived

assert_pure_kernel attained_extrema
assert_pure_kernel contrast_eq_moment
assert_pure_kernel sixthTurn_contrast
assert_pure_kernel sixthTurn_positive_clock
assert_pure_kernel finite_clock_need_not_have_unit_contrast
assert_pure_kernel readout_does_not_identify_clock_noise
assert_pure_kernel pw_povm_moment_contrast_matches_derived
assert_pure_kernel pw_sixth_turn_contrast_matches_derived
assert_pure_kernel pw_povm_w6_attained_extrema_matches_derived
assert_pure_kernel pw_povm_w6_noise_nonidentification_matches_derived
assert_pure_kernel pw_povm_s987_sixth_turn_extrema_and_lower_bound_matches_derived
assert_pure_kernel pw_povm_s987_sharp_ceiling_and_symmetric_jitter_matches_derived
assert_pure_kernel pw_povm_s991_joint_affine_and_quadrature_probabilities_matches_derived
assert_pure_kernel pw_povm_s991_product_eigen_flat_and_noisy_joint_matches_derived
assert_pure_kernel pw_povm_w18_sixth_turn_and_third_turn_conditional_and_joint_matches_derived
assert_pure_kernel pw_povm_w18_symmetric_jitter_special_angles_and_noisy_complement_matches_derived
assert_pure_kernel pw_povm_w22_sixth_turn_sharp_interpolation_and_noisy_sixth_turn_matches_derived
assert_pure_kernel pw_povm_w22_symmetric_twelfth_turn_contrast_and_moreva_visibility_matches_derived
assert_pure_kernel pw_povm_w26_third_turn_joint_and_noisy_sharp_probabilities_matches_derived
assert_pure_kernel pw_povm_w26_symmetric_eighth_turn_contrast_and_sixth_turn_v_complement_matches_derived
assert_pure_kernel pw_povm_w30_sixth_turn_branch_bias_and_special_angles_matches_derived
assert_pure_kernel pw_povm_w30_symmetric_twelfth_sixth_pythagorean_and_sharp_ceiling_matches_derived
assert_pure_kernel pw_povm_w34_5pi6_prob_matches_derived
assert_pure_kernel pw_povm_w34_sq_gap_matches_derived

end

end PhysProof.PageWoottersClockPOVMBridge

