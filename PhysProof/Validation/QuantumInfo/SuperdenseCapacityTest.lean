/- @dashboard
id: superdense_capacity_test
label: Superdense coding — measured capacity and derived logarithms
phase: 10
difficulty: easy
blocks:
blockedBy: super_dense_coding_test
witness_level: intended
domain: quantum_info
desc: The Williams 2017 fitted channel capacity 1.665 ± 0.018 bits per transmitted qubit lies strictly between log2(3) and log2(4). The logarithms and four orthogonal Bell states are derived; applicability of the three-outcome restricted-analyzer model remains a cited model assumption.
relevance: Connects a second superdense-coding apparatus to existing operator and logarithm derivations, with the reported uncertainty convention left explicit.
diffRationale: Reuses exact logarithm brackets and Bell-state algebra; does not claim a general channel-capacity theorem.
-/

/- @experiment
- name: williams2017_sdc_capacity
  display_name: "Fitted superdense-coding channel capacity (Williams 2017)"
  lean_def: williams2017_sdc_capacity
  value: 1.665
  uncertainty: 0.018
  unit: "bits per transmitted qubit"
  theory_bound: "(log2(3), log2(4)]"
  theory_bound_name: "Capacity window using derived logarithms"
  pass: true
  reference: "Williams et al., Physical Review Letters 118, 050501 (2017); arXiv:1609.00713, pp. 3-4"
  doi: "10.1103/PhysRevLett.118.050501"
  year: 2017
  lab: "Oak Ridge National Laboratory"
  witness_level: intended
  note: "Maximum-likelihood channel capacity fitted from conditional probabilities including accidentals; uncertainty convention not identified here. The three-outcome restricted-analyzer model is cited, not derived; time-polarization hyperentanglement supplies an extra resource beyond that restricted analyzer model; no claim that all optical protocols obey it."
-/

/- NARRATIVE
Four orthogonal Bell states provide the alphabet behind the ideal two-bit
reference. The logarithm of three is bracketed by exact integer-power
inequalities in the imported module. The entire reported Williams interval
[1.647, 1.683] exceeds log2(3) and stays below log2(4). This rejects a rate
ceiling of log2(3) for this fitted record; it does not prove the applicability
of that ceiling to arbitrary optical equipment. Time-polarization
hyperentanglement provides an extra resource beyond the restricted analyzer.
-/

/- PLAIN
The apparatus distinguishes messages well enough that its fitted capacity
beats the three-message reference, while staying below the ideal four-message
reference. The proof checks the whole reported interval against exact bounds.
confidence: 82
breaks: Device modeling and the statistical fit remain external to the proof.
-/

import PhysProof.Validation.QuantumInfo.SuperDenseCodingTest
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof

/-- Published fitted capacity; the printed width is not assigned a sigma level. -/
def williams2017_sdc_capacity : Measurement where
  experimentName := "Williams 2017 fitted superdense-coding capacity"
  source := "Williams et al., Phys. Rev. Lett. 118, 050501 (2017)"
  doi := "10.1103/PhysRevLett.118.050501"
  year := 2017
  value := 1665 / 1000
  uncertainty := 18 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

inductive Williams2017CapacityTest : Type

noncomputable instance : TestablePrediction Williams2017CapacityTest where
  theoreticalBound := Set.Ioc (Real.logb 2 3) (Real.logb 2 4)
  measurement := williams2017_sdc_capacity

theorem williams2017CapacityTest_consistent :
    TestablePrediction.isConsistent (alpha := Williams2017CapacityTest) := by
  change williams2017_sdc_capacity.interval ⊆ Set.Ioc (Real.logb 2 3) (Real.logb 2 4)
  intro v hv
  norm_num [Measurement.interval, williams2017_sdc_capacity] at hv
  rw [Set.mem_Ioc, log2_four_eq_two]
  have h := sdc_log2_three_bracket.2
  constructor <;> linarith [hv.1, hv.2]

theorem williams2017_excludes_three_state_rates :
    ∀ r : ℝ, r ≤ Real.logb 2 3 → r ∉ williams2017_sdc_capacity.interval := by
  intro r hr hmem
  exact (not_lt_of_ge hr) (williams2017CapacityTest_consistent hmem).1

theorem williams2017_refutes_three_state_band :
    ¬ williams2017_sdc_capacity.consistentWith (Set.Iic (Real.logb 2 3)) := by
  intro h
  have hh := h williams2017_sdc_capacity.value_mem_interval
  have hlog := sdc_log2_three_bracket.2
  norm_num [williams2017_sdc_capacity, Set.mem_Iic] at hh
  linarith

/-- This certificate derives logarithms, not the physical restricted-analyzer bound. -/
def SuperdenseCapacityCertificate : Prop :=
  (1584 / 1000 : ℝ) < Real.logb 2 3 ∧ Real.logb 2 3 < 1586 / 1000 ∧
  Real.logb 2 4 = 2 ∧
  williams2017_sdc_capacity.consistentWith (Set.Ioc (Real.logb 2 3) (Real.logb 2 4)) ∧
  barreiro_2008_sdc_capacity.consistentWith (Set.Ioc (Real.logb 2 3) (Real.logb 2 4)) ∧
  ∀ r : ℝ, r ≤ Real.logb 2 3 → r ∉ williams2017_sdc_capacity.interval

theorem superdense_capacity_certificate : SuperdenseCapacityCertificate :=
  ⟨sdc_log2_three_bracket.1, sdc_log2_three_bracket.2, log2_four_eq_two,
    williams2017CapacityTest_consistent, barreiro2008_window_matches_derived,
    williams2017_excludes_three_state_rates⟩

/-- The derived two-bit Bell ceiling `log₂ 4 = 2` sits at the upper boundary of
the Williams 2017 capacity window and strictly above the measured interval. -/
theorem williams2017_two_bit_ceiling_matches_derived :
    Real.logb 2 4 = 2 ∧ (2 : ℝ) ∈ Set.Icc (3 / 2 : ℝ) 2 ∧
    (2 : ℝ) ∈ TestablePrediction.theoreticalBound (alpha := Williams2017CapacityTest) := by
  refine ⟨log2_four_eq_two, ⟨by norm_num, le_refl 2⟩, ?_⟩
  change (2 : ℝ) ∈ Set.Ioc (Real.logb 2 3) (Real.logb 2 4)
  rw [Set.mem_Ioc, log2_four_eq_two]
  exact ⟨by linarith [sdc_log2_three_bracket.2], le_refl 2⟩

/-- The derived three-outcome reference `log₂ 3` lies below `83/50 = 1.66` and
strictly below every point of the Williams 2017 fitted capacity interval. -/
theorem williams2017_three_state_exclusion_matches_derived :
    Real.logb 2 3 < 83 / 50 ∧
    ∀ x ∈ williams2017_sdc_capacity.interval, Real.logb 2 3 < x := by
  refine ⟨by linarith [sdc_log2_three_bracket.2], ?_⟩
  intro x hx
  exact (williams2017CapacityTest_consistent hx).1

/-- Derived strict ordering of the linear-optics three-state interval `[1.584, 1.586]`,
Barreiro 2008's interval `[1.624, 1.636]`, Williams 2017's interval `[1.647, 1.683]`,
and the four-Bell-state logarithm ceiling `log₂ 4 = 2`, together with interval
disjointness of the two experiments. -/
theorem sdc_w6_dual_experiment_capacity_hierarchy_matches_derived :
    (∀ x ∈ sdc_linear_optics_classical_bound.interval,
      ∀ y ∈ barreiro_2008_sdc_capacity.interval,
        ∀ z ∈ williams2017_sdc_capacity.interval,
          x < y ∧ y < z ∧ z < Real.logb 2 4) ∧
    barreiro_2008_sdc_capacity.disjointFrom williams2017_sdc_capacity ∧
    SuperdenseCapacityCertificate := by
  refine ⟨?_, ?_, superdense_capacity_certificate⟩
  · intro x hx y hy z hz
    norm_num [Measurement.interval, sdc_linear_optics_classical_bound] at hx
    norm_num [Measurement.interval, barreiro_2008_sdc_capacity] at hy
    norm_num [Measurement.interval, williams2017_sdc_capacity] at hz
    rw [log2_four_eq_two]
    exact ⟨by linarith [hx.2, hy.1], by linarith [hy.2, hz.1], by linarith [hz.2]⟩
  · apply Measurement.disjointFrom_of_upper_lt_lower
    simp [barreiro_2008_sdc_capacity, williams2017_sdc_capacity]
    norm_num

/-- Operational single-use Bell code capacity `log₂(bellCode.messages) = 2` matches
`sdc_quantum_theoretical_maximum.value` and strictly upper-bounds every point of the
Williams 2017 fitted capacity interval above `log₂ 3`. -/
theorem sdc_w6_operational_bell_ceiling_above_williams_matches_derived :
    Real.logb 2 (Quantum.SuperdenseCoding.bellCode.messages : ℝ) =
      (sdc_quantum_theoretical_maximum.value : ℝ) ∧
    (∀ v ∈ williams2017_sdc_capacity.interval,
      Real.logb 2 3 < v ∧
      v < Real.logb 2 (Quantum.SuperdenseCoding.bellCode.messages : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := Williams2017CapacityTest) := by
  have hbell := sdc_quantum_max_operational_matches_derived.1.symm
  refine ⟨hbell, ?_, williams2017CapacityTest_consistent⟩
  intro v hv
  have hlo := (williams2017CapacityTest_consistent hv).1
  norm_num [Measurement.interval, williams2017_sdc_capacity] at hv
  rw [hbell, sdc_quantum_theoretical_maximum_value]
  exact ⟨hlo, by linarith [hv.2]⟩

#check williams2017_sdc_capacity
#check williams2017CapacityTest_consistent
#check superdense_capacity_certificate
#check williams2017_two_bit_ceiling_matches_derived
#check williams2017_three_state_exclusion_matches_derived
#check sdc_w6_dual_experiment_capacity_hierarchy_matches_derived
#check sdc_w6_operational_bell_ceiling_above_williams_matches_derived

example : Real.logb 2 3 ∉ williams2017_sdc_capacity.interval :=
  williams2017_excludes_three_state_rates _ le_rfl

assert_no_sorry superdense_capacity_certificate
assert_pure_kernel superdense_capacity_certificate
assert_pure_kernel williams2017_refutes_three_state_band
assert_pure_kernel williams2017_two_bit_ceiling_matches_derived
assert_pure_kernel williams2017_three_state_exclusion_matches_derived
assert_pure_kernel sdc_w6_dual_experiment_capacity_hierarchy_matches_derived
assert_pure_kernel sdc_w6_operational_bell_ceiling_above_williams_matches_derived

end PhysProof
