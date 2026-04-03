/- @dashboard
id: digital_test
label: Digital Physics & Spacetime Noise
phase: 10
difficulty: medium
blocks: pregeometry_target
blockedBy: measurement, consistency, testable_prediction
desc: Validates digital spacetime models against Holometer null result and Planck length data.
relevance: If spacetime is emergent from bits (Wheeler's "It from Bit"), it might exhibit
  noise at the Planck scale. The Fermilab Holometer measured no such noise, constraining
  models where digital spacetime has observable holographic fluctuations.
---
/- @experiment
- name: planck_length_codata
  display_name: "Planck length l_P (CODATA 2018)"
  lean_def: planck_length_codata
  value: 1616255
  uncertainty: 18
  unit: "1e-40 m"
  theory_bound: "[1600000, 1700000]"
  theory_bound_name: "Planck scale"
  pass: true
  reference: "CODATA 2018, Tiesinga et al."
  doi: "10.1103/RevModPhys.93.025010"
  year: 2018
  lab: "CODATA"
- name: holometer_null_result
  display_name: "Fermilab Holometer null result (2016)"
  lean_def: holometer_null_result
  value: 0
  uncertainty: 1
  unit: "dimensionless"
  theory_bound: "[-1, 1]"
  theory_bound_name: "Holographic noise sensitivity"
  pass: true
  reference: "Chou et al., Phys. Rev. Lett. 117, 111102 (2016)"
  doi: "10.1103/PhysRevLett.117.111102"
  year: 2016
  lab: "Fermilab"
-/
# Digital Physics & Spacetime Noise Validation

## Main definitions

- `planck_length_codata` : l_P = 1.616255 × 10⁻³⁵ m (CODATA 2018)
- `holometer_null_result` : null result for holographic noise (Chou et al. 2016)

## Physics context

Wheeler's "It from Bit" suggests spacetime emerges from information processing.
Some models (e.g., holographic noise models) predict measurable fluctuations
at the Planck scale. The Fermilab Holometer, a pair of 40-meter interferometers,
searched for such correlations and found none — the null result constrains the
"graininess" of spacetime and bounds the digital clock rate.

## References

- CODATA 2018: Tiesinga et al., Rev. Mod. Phys. 93, 025010 (2021)
- Holometer: Chou et al., Phys. Rev. Lett. 117, 111102 (2016)
-/

import PhysProof.Validation.TestablePrediction

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- Planck length.
    Reference: CODATA 2018. Value: 1.616255 × 10⁻³⁵ m.
    We store this in units of 10⁻⁴⁰ m to keep rational arithmetic clean. -/
def planck_length_codata : Measurement where
  experimentName := "Planck length l_p"
  source := "CODATA 2018, Tiesinga et al."
  doi := "10.1103/RevModPhys.93.025010"
  year := 2018
  value := 1616255 -- in units of 10⁻⁴⁰ m
  uncertainty := 18 -- in units of 10⁻⁴⁰ m
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Holographic noise bound from the Fermilab Holometer.
    Reference: Chou et al., Phys. Rev. Lett. 117, 111102 (2016).
    The result was null: no holographic noise observed at the Planck scale.
    Value = 0, uncertainty represents the experimental sensitivity. -/
def holometer_null_result : Measurement where
  experimentName := "Fermilab Holometer Null Result"
  source := "Chou et al., Phys. Rev. Lett. 117, 111102 (2016)"
  doi := "10.1103/PhysRevLett.117.111102"
  year := 2016
  value := 0
  uncertainty := 1 -- normalized sensitivity
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The Planck length is positive.
    Sanity check on the CODATA value. -/
theorem planck_length_positive :
    (0 : ℝ) < (planck_length_codata.value : ℝ) := by
  simp [planck_length_codata]

/-- TestablePrediction: a digital spacetime model must predict noise consistent
    with the Holometer null result (noise ≈ 0 within experimental sensitivity). -/
inductive HolographicNoiseTest : Type

noncomputable instance : TestablePrediction HolographicNoiseTest where
  theoreticalBound := Set.Icc (-1 : ℝ) 1 -- noise bounded by sensitivity
  measurement := holometer_null_result

/-- Consistency: the Holometer null result (value 0, uncertainty 1) is consistent
    with the theoretical bound [-1, 1]. The interval [-1, 1] ⊆ [-1, 1]. -/
theorem holometer_consistency :
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) := by
  change holometer_null_result.consistentWith (Set.Icc (-1 : ℝ) 1)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> simp [holometer_null_result]

end PhysProof
