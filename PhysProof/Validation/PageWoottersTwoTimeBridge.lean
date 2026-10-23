/- @dashboard
id: page_wootters_two_time_bridge
label: Two-time clock probability bounds and protocol controls
domain: quantum_info
phase: 10
difficulty: medium
blocks: unified_validation
blockedBy: page_wootters_two_time_instrument
desc: Bounds the source-matched ideal two-time law without changing experimental observations.
relevance: Sequential projection and population weighting are substantive model choices.
ref: Moreva et al., Time from quantum entanglement: an experimental illustration (2014)
url: https://arxiv.org/html/1310.4691v1
-/

/- PLAIN
A fraction depends on which group was counted. This bridge keeps the first
selection and the final clock event visible, proves both have positive mass,
and checks that the derived fringe reaches one quarter and three quarters.
confidence: 88
breaks: These exact model values do not certify historical measurement uncertainties.
-/

import PhysProof.Physics.Quantum.PageWoottersTwoTimeInstrument

/-! # Model bounds, not new measurements
The ideal uniform-phase two-time protocol is distinct from the predecessor's
single-time response POVM. All old values, observer labels, uncertainty and
tomography admissions remain untouched. No new empirical interval is invented.
-/

namespace PhysProof.Validation.PageWoottersTwoTimeBridge
noncomputable section
open PhysProof.Quantum.PageWoottersTwoTimeInstrument

/-- The source-matched ideal readout is bounded away from zero and one. -/
theorem conditional_HV_bounds (δ : ℝ) :
    1/4 ≤ conditional δ 0 1 ∧ conditional δ 0 1 ≤ 3/4 := by
  rw [conditional_HV]
  constructor
  · nlinarith [sq_nonneg (Real.cos δ)]
  · nlinarith [sq_nonneg (Real.sin δ), Real.sin_sq_add_cos_sq δ]

/-- Both extremal model values are attained with positive conditioning mass. -/
theorem attained_extrema :
    conditional 0 0 1 = 3/4 ∧ conditional (Real.pi/2) 0 1 = 1/4 ∧
    averagedClock 0 0 = 1/4 ∧ averagedClock (Real.pi/2) 0 = 1/4 := by
  norm_num [conditional_HV, averagedClock_eq]

/-- Initial selection is populated and the final clock condition is always defined. -/
theorem positive_selection (δ : ℝ) (b : Fin 2) :
    (∑ x, Complex.normSq (selected x)) = 1/2 ∧ 0 < averagedClock δ b := by
  rw [selection_success, averagedClock_eq]
  norm_num

/-- Derived two-time conditional HV readout lies inside the interval [1/4, 3/4]. -/
theorem pw_two_time_envelope_matches_derived (δ : ℝ) :
    conditional δ 0 1 ∈ Set.Icc (1 / 4 : ℝ) (3 / 4) :=
  conditional_HV_bounds δ

/-- Derived two-time conditional HV readout attains its 3/4 and 1/4 extrema at 0 and π/2. -/
theorem pw_two_time_extrema_matches_derived :
    conditional 0 0 1 = 3 / 4 ∧ conditional (Real.pi / 2) 0 1 = 1 / 4 :=
  ⟨attained_extrema.1, attained_extrema.2.1⟩

/-- Derived initial selection success, uniform clock marginal, and conditional sum. -/
theorem pw_two_w6_positive_selection_and_distribution_matches_derived (δ : ℝ) (b : Fin 2) :
    (∑ x, Complex.normSq (selected x)) = 1 / 2 ∧
      averagedClock δ b = 1 / 4 ∧
      (∑ j, conditional δ b j) = 1 :=
  ⟨(positive_selection δ b).1, averagedClock_eq δ b, (conditional_distribution δ b).2⟩

/-- Derived non-commutativity between phase-averaged conditioning and averaged conditionals. -/
theorem pw_two_w6_averaging_order_control_matches_derived :
    twoPhaseConditional = 17 / 20 ∧
      averageConditionals = 5 / 8 ∧
      twoPhaseConditional ≠ averageConditionals := by
  refine ⟨averaging_order_control.2.2.1, averaging_order_control.2.2.2, ?_⟩
  rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]
  norm_num

/-- Derived two-time VV-branch envelope [1/4, 3/4], extrema, and HV/VV cross-branch sum identity. -/
theorem pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived (δ : ℝ) :
    (1 / 4 ≤ conditional δ 1 1 ∧ conditional δ 1 1 ≤ 3 / 4) ∧
    conditional 0 1 1 = 1 / 4 ∧
    conditional (Real.pi / 2) 1 1 = 3 / 4 ∧
    conditional δ 0 1 + conditional δ 1 1 = 1 := by
  refine ⟨?_, by norm_num [conditional_VV], by norm_num [conditional_VV], ?_⟩
  · rw [conditional_VV]
    constructor
    · nlinarith [sq_nonneg (Real.sin δ)]
    · nlinarith [sq_nonneg (Real.cos δ), Real.sin_sq_add_cos_sq δ]
  · rw [conditional_HV, conditional_VV]
    nlinarith [Real.sin_sq_add_cos_sq δ]

/-- Derived single-time vs two-time protocol distinction, Moreva v1 Eq. 11 zero-delay audit,
    and raw joint masses. -/
theorem pw_two_s987_protocol_distinction_and_moreva_eq11_matches_derived (φ : ℝ) :
    (PhysProof.Quantum.PageWoottersConditioning.conditionalProb
      (PhysProof.Quantum.PageWoottersConditioning.evolve
        (PhysProof.Quantum.PageWoottersConditioning.rotation φ)
        (PhysProof.Quantum.PageWoottersConditioning.rotation φ)
        PhysProof.Quantum.PageWoottersConditioning.singlet)
      (PhysProof.Quantum.PageWoottersConditioning.clockKet 0) 1 = 1 ∧
    conditional 0 0 1 = 3 / 4) ∧
    (phaseAverage (fun θ => Real.sin (θ + 0) ^ 2 * Real.cos θ ^ 2) = 1 / 8 ∧
      phaseAverage (fun θ => Real.sin (θ + 0) ^ 2 * Real.cos θ ^ 2) ≠
        (1 + 2 * Real.cos (0 : ℝ) ^ 2) / 8) ∧
    averagedJoint 0 (0, 1) = 3 / 16 ∧
    averagedJoint 0 (1, 1) = 1 / 16 :=
  ⟨initial_measurement_changes_protocol φ,
   moreva_v1_eq11_disagrees_at_zero,
   by norm_num [averagedJoint_HV],
   by norm_num [averagedJoint_VV]⟩

/-- Michelson fringe visibility `(pMax - pMin) / (pMax + pMin)` for a two-time readout. -/
def pw_two_w14_fringeVisibility (pMax pMin : ℝ) : ℝ := (pMax - pMin) / (pMax + pMin)

/-- **Derived joint Bayes factorization, cross-branch sum invariance, and
    `[1/16, 3/16]` joint envelope.**
    Proves that the phase-averaged joint probabilities factorize as
    `averagedJoint δ (b, 1) = averagedClock δ b * conditional δ b 1`,
    sum to `1/4` across the `b = 0` (HV) and `b = 1` (VV) branches for every delay `δ`,
    and remain enclosed in `[1/16, 3/16]`. -/
theorem pw_two_w14_joint_bayes_factorization_and_envelope_matches_derived (δ : ℝ) :
    averagedJoint δ (0, 1) = averagedClock δ 0 * conditional δ 0 1 ∧
    averagedJoint δ (1, 1) = averagedClock δ 1 * conditional δ 1 1 ∧
    averagedJoint δ (0, 1) + averagedJoint δ (1, 1) = 1 / 4 ∧
    averagedJoint δ (0, 1) ∈ Set.Icc (1 / 16 : ℝ) (3 / 16) ∧
    averagedJoint δ (1, 1) ∈ Set.Icc (1 / 16 : ℝ) (3 / 16) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [averagedJoint_HV, averagedClock_eq, conditional_HV]; ring
  · rw [averagedJoint_VV, averagedClock_eq, conditional_VV]; ring
  · rw [averagedJoint_HV, averagedJoint_VV]
    nlinarith [Real.sin_sq_add_cos_sq δ]
  · rw [Set.mem_Icc, averagedJoint_HV]
    constructor
    · nlinarith [sq_nonneg (Real.cos δ)]
    · nlinarith [sq_nonneg (Real.sin δ), Real.sin_sq_add_cos_sq δ]
  · rw [Set.mem_Icc, averagedJoint_VV]
    constructor
    · nlinarith [sq_nonneg (Real.sin δ)]
    · nlinarith [sq_nonneg (Real.cos δ), Real.sin_sq_add_cos_sq δ]

/-- **Derived two-time Michelson fringe visibility `1/2`, branch contrast envelope
    `[-1/2, 1/2]`, and conditioning-order Jensen gap `9/40`.**
    Proves that the intermediate measurement reduces the HV fringe visibility to `1/2`,
    that the HV-minus-VV conditional contrast equals `(cos² δ - sin² δ) / 2 ∈ [-1/2, 1/2]`,
    and that the discrepancy between `twoPhaseConditional` and `averageConditionals`
    is `9/40 ∈ [22/100, 23/100]`. -/
theorem pw_two_w14_fringe_visibility_and_jensen_gap_matches_derived (δ : ℝ) :
    pw_two_w14_fringeVisibility (conditional 0 0 1) (conditional (Real.pi / 2) 0 1) = 1 / 2 ∧
    conditional δ 0 1 - conditional δ 1 1 = (Real.cos δ ^ 2 - Real.sin δ ^ 2) / 2 ∧
    conditional δ 0 1 - conditional δ 1 1 ∈ Set.Icc (-1 / 2 : ℝ) (1 / 2) ∧
    twoPhaseConditional - averageConditionals = 9 / 40 ∧
    twoPhaseConditional - averageConditionals ∈ Set.Icc (22 / 100 : ℝ) (23 / 100) := by
  have h01 := conditional_HV_bounds δ
  have h11 := (pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived δ).1
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold pw_two_w14_fringeVisibility
    rw [attained_extrema.1, attained_extrema.2.1]
    norm_num
  · rw [conditional_HV, conditional_VV]; ring
  · rw [Set.mem_Icc]
    constructor <;> linarith [h01.1, h01.2, h11.1, h11.2]
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    norm_num
  · rw [Set.mem_Icc, averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    constructor <;> norm_num

/-- **Derived complementary detector-0 outcome laws and HV/VV cross-branch exchange duality.**
    Proves from `(conditional_distribution δ b).2` and `conditional δ 0 1 + conditional δ 1 1 = 1`
    that the `j = 0` conditional probabilities satisfy the exact cross-branch exchange symmetry
    `conditional δ 0 0 = conditional δ 1 1 = (1 + 2 sin² δ) / 4` and
    `conditional δ 1 0 = conditional δ 0 1 = (1 + 2 cos² δ) / 4`, with both enclosed in
    `[1/4, 3/4]` for every delay `δ`. -/
theorem pw_two_w19_complementary_outcomes_and_cross_branch_duality_matches_derived (δ : ℝ) :
    conditional δ 0 0 + conditional δ 0 1 = 1 ∧
    conditional δ 1 0 + conditional δ 1 1 = 1 ∧
    conditional δ 0 0 = conditional δ 1 1 ∧
    conditional δ 1 0 = conditional δ 0 1 ∧
    conditional δ 0 0 ∈ Set.Icc (1 / 4 : ℝ) (3 / 4) ∧
    conditional δ 1 0 ∈ Set.Icc (1 / 4 : ℝ) (3 / 4) := by
  have hsum0 : conditional δ 0 0 + conditional δ 0 1 = 1 := by
    simpa [Fin.sum_univ_two] using (conditional_distribution δ 0).2
  have hsum1 : conditional δ 1 0 + conditional δ 1 1 = 1 := by
    simpa [Fin.sum_univ_two] using (conditional_distribution δ 1).2
  have hcomp := (pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived δ).2.2.2
  have h01 := conditional_HV_bounds δ
  have h11 := (pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived δ).1
  refine ⟨hsum0, hsum1, by linarith, by linarith, ?_, ?_⟩
  · rw [Set.mem_Icc]; constructor <;> linarith [h11.1, h11.2]
  · rw [Set.mem_Icc]; constructor <;> linarith [h01.1, h01.2]

/-- **Derived Bayesian subpopulation weights (`4/5` and `1/5`), conditioning-order ratio `34/25`,
    and two-branch quadratic collision purity envelope `[1/2, 5/8]`.**
    Proves that the two-phase clock masses `clockMassAt 0 0 0 = 1/2` and
    `clockMassAt (π/3) 0 0 = 1/8` sum to `5/8` with Bayesian relative weights `4/5` and `1/5`,
    yielding `twoPhaseConditional / averageConditionals = 34/25 ∈ [1.35, 1.37]`, and proves
    that the two-branch conditional collision purity `conditional δ 0 1 ^ 2 + conditional δ 1 1 ^ 2`
    equals `1/2 + 2 (conditional δ 0 1 - 1/2)²` and lies in `[1/2, 5/8]`. -/
theorem pw_two_w19_subpopulation_bayes_weights_and_collision_purity_matches_derived (δ : ℝ) :
    clockMassAt 0 0 0 + clockMassAt (Real.pi / 3) 0 0 = 5 / 8 ∧
    clockMassAt 0 0 0 / (clockMassAt 0 0 0 + clockMassAt (Real.pi / 3) 0 0) = 4 / 5 ∧
    clockMassAt (Real.pi / 3) 0 0 / (clockMassAt 0 0 0 + clockMassAt (Real.pi / 3) 0 0) = 1 / 5 ∧
    twoPhaseConditional / averageConditionals = 34 / 25 ∧
    twoPhaseConditional / averageConditionals ∈ Set.Icc (135 / 100 : ℝ) (137 / 100) ∧
    conditional δ 0 1 ^ 2 + conditional δ 1 1 ^ 2 =
      1 / 2 + 2 * (conditional δ 0 1 - 1 / 2) ^ 2 ∧
    conditional δ 0 1 ^ 2 + conditional δ 1 1 ^ 2 ∈ Set.Icc (1 / 2 : ℝ) (5 / 8) := by
  have hcomp := (pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived δ).2.2.2
  have h01 := conditional_HV_bounds δ
  have hid :
      conditional δ 0 1 ^ 2 + conditional δ 1 1 ^ 2 =
        1 / 2 + 2 * (conditional δ 0 1 - 1 / 2) ^ 2 := by
    have h11 : conditional δ 1 1 = 1 - conditional δ 0 1 := by linarith [hcomp]
    rw [h11]
    ring
  refine ⟨?_, ?_, ?_, ?_, ?_, hid, ?_⟩
  · rw [averaging_order_control.1, averaging_order_control.2.1]; norm_num
  · rw [averaging_order_control.1, averaging_order_control.2.1]; norm_num
  · rw [averaging_order_control.1, averaging_order_control.2.1]; norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]; norm_num
  · rw [Set.mem_Icc, averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    constructor <;> norm_num
  · rw [Set.mem_Icc, hid]
    constructor
    · nlinarith [sq_nonneg (conditional δ 0 1 - 1 / 2)]
    · have hprod : 0 ≤ (conditional δ 0 1 - 1 / 4) * (3 / 4 - conditional δ 0 1) :=
        mul_nonneg (by linarith [h01.1]) (by linarith [h01.2])
      nlinarith [hprod]

/-- Bernoulli readout variance `p (1 - p)` of a binary detector outcome. -/
def pw_two_w23_bernoulliVariance (p : ℝ) : ℝ := p * (1 - p)

/-- **Derived two-time Bernoulli readout variance envelope `[3/16, 1/4]` and four-outcome
    phase-averaged joint probability partition.**
    Proves that the conditional detector-1 variance `pw_two_w23_bernoulliVariance (conditional δ 0 1)`
    equals the cross-branch product `conditional δ 0 1 * conditional δ 1 1` and the centered
    parabola `1/4 - (conditional δ 0 1 - 1/2)²`, remains bounded in `[3/16, 1/4]` for every delay `δ`,
    and proves that the four phase-averaged joint outcomes `(b, j) ∈ Fin 2 × Fin 2` satisfy
    `averagedJoint δ (0, 0) = averagedJoint δ (1, 1)`, `averagedJoint δ (1, 0) = averagedJoint δ (0, 1)`,
    and sum to the initial selection success `1/2`. -/
theorem pw_two_w23_bernoulli_variance_and_four_outcome_partition_matches_derived (δ : ℝ) :
    pw_two_w23_bernoulliVariance (conditional δ 0 1) =
      conditional δ 0 1 * conditional δ 1 1 ∧
    pw_two_w23_bernoulliVariance (conditional δ 0 1) =
      1 / 4 - (conditional δ 0 1 - 1 / 2) ^ 2 ∧
    pw_two_w23_bernoulliVariance (conditional δ 0 1) ∈ Set.Icc (3 / 16 : ℝ) (1 / 4) ∧
    averagedJoint δ (0, 0) = averagedJoint δ (1, 1) ∧
    averagedJoint δ (1, 0) = averagedJoint δ (0, 1) ∧
    averagedJoint δ (0, 0) + averagedJoint δ (0, 1) +
      averagedJoint δ (1, 0) + averagedJoint δ (1, 1) = 1 / 2 := by
  have hcomp := (pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived δ).2.2.2
  have h01 := conditional_HV_bounds δ
  have hvar_eq :
      pw_two_w23_bernoulliVariance (conditional δ 0 1) =
        1 / 4 - (conditional δ 0 1 - 1 / 2) ^ 2 := by
    unfold pw_two_w23_bernoulliVariance; ring
  have hclock0 : averagedJoint δ (0, 0) + averagedJoint δ (0, 1) = 1 / 4 := by
    simpa [averagedClock, Fin.sum_univ_two] using averagedClock_eq δ 0
  have hclock1 : averagedJoint δ (1, 0) + averagedJoint δ (1, 1) = 1 / 4 := by
    simpa [averagedClock, Fin.sum_univ_two] using averagedClock_eq δ 1
  have hjoint1 : averagedJoint δ (0, 1) + averagedJoint δ (1, 1) = 1 / 4 :=
    (pw_two_w14_joint_bayes_factorization_and_envelope_matches_derived δ).2.2.1
  refine ⟨?_, hvar_eq, ?_, by linarith, by linarith, by linarith⟩
  · unfold pw_two_w23_bernoulliVariance
    have h11 : conditional δ 1 1 = 1 - conditional δ 0 1 := by linarith [hcomp]
    rw [h11]
  · rw [Set.mem_Icc]
    constructor
    · unfold pw_two_w23_bernoulliVariance
      have hprod : 0 ≤ (conditional δ 0 1 - 1 / 4) * (3 / 4 - conditional δ 0 1) :=
        mul_nonneg (by linarith [h01.1]) (by linarith [h01.2])
      nlinarith [hprod]
    · rw [hvar_eq]
      nlinarith [sq_nonneg (conditional δ 0 1 - 1 / 2)]

/-- **Derived `δ = π/3` two-time readout fractions (`3/8` and `5/8`) and conditioning-order
    harmonic-vs-arithmetic mean bounds.**
    Proves that at delay `δ = π/3`, the HV and VV conditional readouts equal `3/8` and `5/8`
    with raw joint masses `3/32` and `5/32` (so `conditional (π/3) 1 1 = averageConditionals`),
    and proves that the harmonic mean of `twoPhaseConditional` (`17/20`) and `averageConditionals`
    (`5/8`) is `85/118 ∈ [0.72, 0.73]`, strictly below their arithmetic mean `59/80 ∈ [0.73, 0.74]`. -/
theorem pw_two_w23_pi_div_three_readout_and_conditioning_means_matches_derived :
    conditional (Real.pi / 3) 0 1 = 3 / 8 ∧
    conditional (Real.pi / 3) 1 1 = 5 / 8 ∧
    averagedJoint (Real.pi / 3) (0, 1) = 3 / 32 ∧
    averagedJoint (Real.pi / 3) (1, 1) = 5 / 32 ∧
    2 * twoPhaseConditional * averageConditionals /
      (twoPhaseConditional + averageConditionals) = 85 / 118 ∧
    2 * twoPhaseConditional * averageConditionals /
      (twoPhaseConditional + averageConditionals) ∈ Set.Icc (72 / 100 : ℝ) (73 / 100) ∧
    (twoPhaseConditional + averageConditionals) / 2 = 59 / 80 ∧
    (twoPhaseConditional + averageConditionals) / 2 ∈ Set.Icc (73 / 100 : ℝ) (74 / 100) := by
  have hs : Real.sin (Real.pi / 3) ^ 2 = 3 / 4 := by
    have h := Real.sin_sq_add_cos_sq (Real.pi / 3)
    rw [Real.cos_pi_div_three] at h
    nlinarith
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [conditional_HV, Real.cos_pi_div_three]; norm_num
  · rw [conditional_VV, hs]; norm_num
  · rw [averagedJoint_HV, Real.cos_pi_div_three]; norm_num
  · rw [averagedJoint_VV, hs]; norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]; norm_num
  · rw [Set.mem_Icc, averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    constructor <;> norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]; norm_num
  · rw [Set.mem_Icc, averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    constructor <;> norm_num

/-- Two-branch collision purity (quadratic Rényi / Simpson index) `p_+² + p_-²`. -/
def pw_two_w27_collisionPurity (p_plus p_minus : ℝ) : ℝ :=
  p_plus ^ 2 + p_minus ^ 2

/-- Probability-weighted two-branch expectation `w_0 p_0 + (1 - w_0) p_1`. -/
def pw_two_w27_weightedBranchAverage (w0 p0 p1 : ℝ) : ℝ :=
  w0 * p0 + (1 - w0) * p1

/-- **Derived two-branch collision purity, Bernoulli variance complement, and conditioning-order
    collision purity gap.**
    Proves the exact identities `p_+² + p_-² + 2 p_+ (1 - p_+) = 1` and
    `2 (p_+² + p_-²) = 1 + (p_+ - p_-)²` for any delay `δ`, evaluates the collision purities of
    `twoPhaseConditional` (`149/200 ∈ [0.74, 0.75]`) and `averageConditionals`
    (`17/32 ∈ [0.53, 0.54]`), and brackets their difference `171/800 ∈ [0.21, 0.22]`. -/
theorem pw_two_w27_collision_purity_and_variance_duality_matches_derived :
    (∀ δ : ℝ,
      pw_two_w27_collisionPurity (conditional δ 0 1) (conditional δ 1 1) +
        2 * pw_two_w23_bernoulliVariance (conditional δ 0 1) = 1) ∧
    (∀ δ : ℝ,
      2 * pw_two_w27_collisionPurity (conditional δ 0 1) (conditional δ 1 1) =
        1 + (conditional δ 0 1 - conditional δ 1 1) ^ 2) ∧
    pw_two_w27_collisionPurity twoPhaseConditional (1 - twoPhaseConditional) = 149 / 200 ∧
    pw_two_w27_collisionPurity twoPhaseConditional (1 - twoPhaseConditional) ∈
      Set.Icc (74 / 100 : ℝ) (75 / 100) ∧
    pw_two_w27_collisionPurity averageConditionals (1 - averageConditionals) = 17 / 32 ∧
    pw_two_w27_collisionPurity averageConditionals (1 - averageConditionals) ∈
      Set.Icc (53 / 100 : ℝ) (54 / 100) ∧
    pw_two_w27_collisionPurity twoPhaseConditional (1 - twoPhaseConditional) -
      pw_two_w27_collisionPurity averageConditionals (1 - averageConditionals) ∈
      Set.Icc (21 / 100 : ℝ) (22 / 100) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro δ
    have hcomp := (pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived δ).2.2.2
    have h11 : conditional δ 1 1 = 1 - conditional δ 0 1 := by linarith [hcomp]
    rw [h11]
    unfold pw_two_w27_collisionPurity pw_two_w23_bernoulliVariance
    ring
  · intro δ
    have hcomp := (pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived δ).2.2.2
    have h11 : conditional δ 1 1 = 1 - conditional δ 0 1 := by linarith [hcomp]
    rw [h11]
    unfold pw_two_w27_collisionPurity
    ring
  · rw [averaging_order_control.2.2.1]
    unfold pw_two_w27_collisionPurity
    norm_num
  · rw [averaging_order_control.2.2.1, Set.mem_Icc]
    unfold pw_two_w27_collisionPurity
    constructor <;> norm_num
  · rw [averaging_order_control.2.2.2]
    unfold pw_two_w27_collisionPurity
    norm_num
  · rw [averaging_order_control.2.2.2, Set.mem_Icc]
    unfold pw_two_w27_collisionPurity
    constructor <;> norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2, Set.mem_Icc]
    unfold pw_two_w27_collisionPurity
    constructor <;> norm_num

/-- **Derived Bayesian posterior-weight covariance decomposition of the conditioning-order gap.**
    Proves that the difference between a posterior-weighted branch expectation
    `w_0 p_0 + (1 - w_0) p_1` and the unweighted average `(p_0 + p_1) / 2` factors identically
    as `(w_0 - 1/2) (p_0 - p_1)`, verifies that `twoPhaseConditional = 17/20` is the `(4/5, 1/5)`
    clock-mass weighted average of the phase-`0` (`1`) and phase-`π/3` (`1/4`) conditionals
    while `averageConditionals = 5/8` is their `(1/2, 1/2)` unweighted mean, and encloses their
    ratio `34/25` in `[1.35, 1.37]` and difference `9/40` in `[0.22, 0.23]`. -/
theorem pw_two_w27_bayesian_weight_covariance_and_conditioning_ratio_matches_derived :
    (∀ w0 p0 p1 : ℝ,
      pw_two_w27_weightedBranchAverage w0 p0 p1 -
        pw_two_w27_weightedBranchAverage (1 / 2) p0 p1 =
        (w0 - 1 / 2) * (p0 - p1)) ∧
    pw_two_w27_weightedBranchAverage (4 / 5) 1 (1 / 4) = twoPhaseConditional ∧
    pw_two_w27_weightedBranchAverage (1 / 2) 1 (1 / 4) = averageConditionals ∧
    (4 / 5 - 1 / 2 : ℝ) * (1 - 1 / 4) = twoPhaseConditional - averageConditionals ∧
    twoPhaseConditional - averageConditionals ∈ Set.Icc (22 / 100 : ℝ) (23 / 100) ∧
    twoPhaseConditional / averageConditionals = 34 / 25 ∧
    twoPhaseConditional / averageConditionals ∈ Set.Icc (135 / 100 : ℝ) (137 / 100) := by
  refine ⟨fun w0 p0 p1 => by unfold pw_two_w27_weightedBranchAverage; ring,
    ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [averaging_order_control.2.2.1]
    unfold pw_two_w27_weightedBranchAverage
    norm_num
  · rw [averaging_order_control.2.2.2]
    unfold pw_two_w27_weightedBranchAverage
    norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2, Set.mem_Icc]
    constructor <;> norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2, Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived binary Gini impurity `1 - (p² + (1-p)²) = 2 p (1-p)`, branch-exchange variance
    symmetry, and two-phase vs phase-averaged Bernoulli variance gap.**
    Proves the exact Gini-variance identity `1 - pw_two_w27_collisionPurity p (1 - p) = 2 * pw_two_w23_bernoulliVariance p`
    and squared-bias decomposition `4 * pw_two_w23_bernoulliVariance p + (2 * p - 1) ^ 2 = 1`,
    proves branch-exchange symmetry `pw_two_w23_bernoulliVariance (conditional δ 0 1) = pw_two_w23_bernoulliVariance (conditional δ 1 1)`,
    evaluates the Bernoulli variances of `twoPhaseConditional` (`51/400 ∈ [0.127, 0.128]`) and
    `averageConditionals` (`15/64 ∈ [0.234, 0.235]`), and brackets their difference
    `171/1600 ∈ [0.106, 0.107]`. -/
theorem pw_two_w31_gini_impurity_matches_derived :
    (∀ p : ℝ,
      1 - pw_two_w27_collisionPurity p (1 - p) = 2 * pw_two_w23_bernoulliVariance p ∧
      4 * pw_two_w23_bernoulliVariance p + (2 * p - 1) ^ 2 = 1) ∧
    (∀ δ : ℝ,
      pw_two_w23_bernoulliVariance (conditional δ 0 1) =
        pw_two_w23_bernoulliVariance (conditional δ 1 1)) ∧
    pw_two_w23_bernoulliVariance twoPhaseConditional = 51 / 400 ∧
    pw_two_w23_bernoulliVariance twoPhaseConditional ∈
      Set.Icc (127 / 1000 : ℝ) (128 / 1000) ∧
    pw_two_w23_bernoulliVariance averageConditionals = 15 / 64 ∧
    pw_two_w23_bernoulliVariance averageConditionals ∈
      Set.Icc (234 / 1000 : ℝ) (235 / 1000) ∧
    pw_two_w23_bernoulliVariance averageConditionals -
      pw_two_w23_bernoulliVariance twoPhaseConditional = 171 / 1600 ∧
    pw_two_w23_bernoulliVariance averageConditionals -
      pw_two_w23_bernoulliVariance twoPhaseConditional ∈
      Set.Icc (106 / 1000 : ℝ) (107 / 1000) := by
  refine ⟨fun p => ⟨by unfold pw_two_w27_collisionPurity pw_two_w23_bernoulliVariance; ring,
                    by unfold pw_two_w23_bernoulliVariance; ring⟩,
          ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro δ
    have hcomp := (pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived δ).2.2.2
    have h11 : conditional δ 1 1 = 1 - conditional δ 0 1 := by linarith [hcomp]
    rw [h11]
    unfold pw_two_w23_bernoulliVariance
    ring
  · rw [averaging_order_control.2.2.1]
    unfold pw_two_w23_bernoulliVariance
    norm_num
  · rw [averaging_order_control.2.2.1, Set.mem_Icc]
    unfold pw_two_w23_bernoulliVariance
    constructor <;> norm_num
  · rw [averaging_order_control.2.2.2]
    unfold pw_two_w23_bernoulliVariance
    norm_num
  · rw [averaging_order_control.2.2.2, Set.mem_Icc]
    unfold pw_two_w23_bernoulliVariance
    constructor <;> norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    unfold pw_two_w23_bernoulliVariance
    norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2, Set.mem_Icc]
    unfold pw_two_w23_bernoulliVariance
    constructor <;> norm_num

/-- **Derived Bayesian posterior-weight shift linearity, complementary branch averaging, and
    conditioning-order visibility contrast `9 / 59`.**
    Proves that `pw_two_w27_weightedBranchAverage w₁ p₀ p₁ - pw_two_w27_weightedBranchAverage w₂ p₀ p₁ = (w₁ - w₂)(p₀ - p₁)`
    and `1 - pw_two_w27_weightedBranchAverage w₀ p₀ p₁ = pw_two_w27_weightedBranchAverage w₀ (1 - p₀) (1 - p₁)`,
    verifies the complementary VV branch expectations `1 - twoPhaseConditional = 3/20` and
    `1 - averageConditionals = 3/8`, and evaluates the conditioning-order contrast
    `pw_two_w14_fringeVisibility twoPhaseConditional averageConditionals = 9 / 59 ∈ [0.152, 0.153]`
    together with the branch polarization contrasts `7 / 10` and `1 / 4`. -/
theorem pw_two_w31_bayes_convex_gap_matches_derived :
    (∀ w1 w2 p0 p1 : ℝ,
      pw_two_w27_weightedBranchAverage w1 p0 p1 -
        pw_two_w27_weightedBranchAverage w2 p0 p1 = (w1 - w2) * (p0 - p1)) ∧
    (∀ w0 p0 p1 : ℝ,
      1 - pw_two_w27_weightedBranchAverage w0 p0 p1 =
        pw_two_w27_weightedBranchAverage w0 (1 - p0) (1 - p1)) ∧
    pw_two_w27_weightedBranchAverage (4 / 5) 0 (3 / 4) = 1 - twoPhaseConditional ∧
    pw_two_w27_weightedBranchAverage (1 / 2) 0 (3 / 4) = 1 - averageConditionals ∧
    pw_two_w14_fringeVisibility twoPhaseConditional averageConditionals = 9 / 59 ∧
    pw_two_w14_fringeVisibility twoPhaseConditional averageConditionals ∈
      Set.Icc (152 / 1000 : ℝ) (153 / 1000) ∧
    pw_two_w14_fringeVisibility twoPhaseConditional (1 - twoPhaseConditional) = 7 / 10 ∧
    pw_two_w14_fringeVisibility averageConditionals (1 - averageConditionals) = 1 / 4 := by
  refine ⟨fun w1 w2 p0 p1 => by unfold pw_two_w27_weightedBranchAverage; ring,
          fun w0 p0 p1 => by unfold pw_two_w27_weightedBranchAverage; ring,
          ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [averaging_order_control.2.2.1]
    unfold pw_two_w27_weightedBranchAverage
    norm_num
  · rw [averaging_order_control.2.2.2]
    unfold pw_two_w27_weightedBranchAverage
    norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2]
    unfold pw_two_w14_fringeVisibility
    norm_num
  · rw [averaging_order_control.2.2.1, averaging_order_control.2.2.2, Set.mem_Icc]
    unfold pw_two_w14_fringeVisibility
    constructor <;> norm_num
  · rw [averaging_order_control.2.2.1]
    unfold pw_two_w14_fringeVisibility
    norm_num
  · rw [averaging_order_control.2.2.2]
    unfold pw_two_w14_fringeVisibility
    norm_num

#check pw_two_time_envelope_matches_derived
#check pw_two_time_extrema_matches_derived
#check pw_two_w6_positive_selection_and_distribution_matches_derived
#check pw_two_w6_averaging_order_control_matches_derived
#check pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived
#check pw_two_s987_protocol_distinction_and_moreva_eq11_matches_derived
#check pw_two_w14_joint_bayes_factorization_and_envelope_matches_derived
#check pw_two_w14_fringe_visibility_and_jensen_gap_matches_derived
#check pw_two_w19_complementary_outcomes_and_cross_branch_duality_matches_derived
#check pw_two_w19_subpopulation_bayes_weights_and_collision_purity_matches_derived
#check pw_two_w23_bernoulliVariance
#check pw_two_w23_bernoulli_variance_and_four_outcome_partition_matches_derived
#check pw_two_w23_pi_div_three_readout_and_conditioning_means_matches_derived
#check pw_two_w27_collisionPurity
#check pw_two_w27_weightedBranchAverage
#check pw_two_w27_collision_purity_and_variance_duality_matches_derived
#check pw_two_w27_bayesian_weight_covariance_and_conditioning_ratio_matches_derived
#check pw_two_w31_gini_impurity_matches_derived
#check pw_two_w31_bayes_convex_gap_matches_derived

assert_pure_kernel conditional_HV_bounds
assert_pure_kernel attained_extrema
assert_pure_kernel positive_selection
assert_pure_kernel pw_two_time_envelope_matches_derived
assert_pure_kernel pw_two_time_extrema_matches_derived
assert_pure_kernel pw_two_w6_positive_selection_and_distribution_matches_derived
assert_pure_kernel pw_two_w6_averaging_order_control_matches_derived
assert_pure_kernel pw_two_s987_vv_branch_envelope_and_complementarity_matches_derived
assert_pure_kernel pw_two_s987_protocol_distinction_and_moreva_eq11_matches_derived
assert_pure_kernel pw_two_w14_joint_bayes_factorization_and_envelope_matches_derived
assert_pure_kernel pw_two_w14_fringe_visibility_and_jensen_gap_matches_derived
assert_pure_kernel pw_two_w19_complementary_outcomes_and_cross_branch_duality_matches_derived
assert_pure_kernel pw_two_w19_subpopulation_bayes_weights_and_collision_purity_matches_derived
assert_pure_kernel pw_two_w23_bernoulli_variance_and_four_outcome_partition_matches_derived
assert_pure_kernel pw_two_w23_pi_div_three_readout_and_conditioning_means_matches_derived
assert_pure_kernel pw_two_w27_collision_purity_and_variance_duality_matches_derived
assert_pure_kernel pw_two_w27_bayesian_weight_covariance_and_conditioning_ratio_matches_derived
assert_pure_kernel pw_two_w31_gini_impurity_matches_derived
assert_pure_kernel pw_two_w31_bayes_convex_gap_matches_derived

end
end PhysProof.Validation.PageWoottersTwoTimeBridge


