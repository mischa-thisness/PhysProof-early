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

#check pw_two_time_envelope_matches_derived
#check pw_two_time_extrema_matches_derived
#check pw_two_w6_positive_selection_and_distribution_matches_derived
#check pw_two_w6_averaging_order_control_matches_derived

assert_pure_kernel conditional_HV_bounds
assert_pure_kernel attained_extrema
assert_pure_kernel positive_selection
assert_pure_kernel pw_two_time_envelope_matches_derived
assert_pure_kernel pw_two_time_extrema_matches_derived
assert_pure_kernel pw_two_w6_positive_selection_and_distribution_matches_derived
assert_pure_kernel pw_two_w6_averaging_order_control_matches_derived

end
end PhysProof.Validation.PageWoottersTwoTimeBridge
