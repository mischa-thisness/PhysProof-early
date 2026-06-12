/- @dashboard
id: digital_test
label: Digital Physics & Spacetime Noise
domain: information_theory
phase: 10
difficulty: medium
blocks: pregeometry_target
blockedBy: measurement, consistency, testable_prediction
desc: Validates digital spacetime models against Holometer null result and Planck length data.
relevance: If spacetime is emergent from bits (Wheeler's "It from Bit"), it might exhibit
  noise at the Planck scale. The Fermilab Holometer measured no such noise, constraining
  models where digital spacetime has observable holographic fluctuations.
links:
  - Hogan 2009: Holographic Noise in Interferometers | https://arxiv.org/abs/0905.4803 | paper
  - Chou et al. 2016: The Holometer — An Instrument to Probe Planckian Quantum Geometry | https://arxiv.org/abs/1611.08265 | paper
  - Chou et al. 2017: Interferometric Constraints on Quantum Geometrical Shear Noise Correlations | https://arxiv.org/abs/1703.08503 | paper
---
/- @experiment
- name: planck_length_codata
  display_name: "Planck length l_P (CODATA 2018)"
  lean_def: planck_length_codata
  value: 1616255
  uncertainty: 18
  unit: "1e-41 m"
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
  theory_bound_name: "Holographic noise sensitivity (bound equals the normalized measurement interval by construction)"
  witness_level: definitional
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

/- NARRATIVE
This file tests whether spacetime exhibits digital granularity at the Planck scale, as
predicted by some interpretations of Wheeler's "It from Bit" thesis. The CODATA 2018
Planck length l_P = 1.616255 x 10^{-35} m sets the fundamental length scale, while the
Fermilab Holometer (a pair of co-located 40-meter Michelson interferometers) searched for
correlated holographic noise at this scale. The null result -- no excess noise detected
above shot noise -- constrains models where digital spacetime produces observable
fluctuations. The file encodes both measurements and proves the Holometer result is
consistent with the theoretical sensitivity bound, establishing that if spacetime is
discrete, its grain size is below current experimental sensitivity. This connects to
the pregeometry target and the digital physics bootstrap in the broader PhysProof
architecture.
-/

/- REFERENCES
PAPER: Chou et al., "Interferometric Constraints on Quantum Geometrical Shear Noise Correlations", Phys. Rev. Lett. 117, 111102 (2016)
  url: https://doi.org/10.1103/PhysRevLett.117.111102
  doi: 10.1103/PhysRevLett.117.111102
  cited_by: 58
  "Holometer null result: no holographic noise at Planck scale sensitivity"

PAPER: Tiesinga et al., "CODATA recommended values of the fundamental physical constants: 2018", Rev. Mod. Phys. 93, 025010 (2021)
  url: https://doi.org/10.1103/RevModPhys.93.025010
  doi: 10.1103/RevModPhys.93.025010
  cited_by: 2100
  "Planck length l_P = 1.616255(18) x 10^{-35} m"
-/

import PhysProof.Validation.TestablePrediction

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-- Planck length.
    Reference: CODATA 2018. Value: 1.616255(18) × 10⁻³⁵ m.
    We store this in units of 10⁻⁴¹ m to keep rational arithmetic clean:
    1.616255 × 10⁻³⁵ m = 1616255 × 10⁻⁴¹ m. (Session 647 audit: the unit
    was previously annotated 10⁻⁴⁰ m, a factor-of-10 label error — the
    stored digits were always the CODATA value in 10⁻⁴¹ m units.) -/
def planck_length_codata : Measurement where
  experimentName := "Planck length l_p"
  source := "CODATA 2018, Tiesinga et al."
  doi := "10.1103/RevModPhys.93.025010"
  year := 2018
  value := 1616255 -- in units of 10⁻⁴¹ m
  uncertainty := 18 -- in units of 10⁻⁴¹ m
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

/-- TestablePrediction: the CODATA Planck length must land in the
    Planck-scale window [1600000, 1700000] (in 10⁻⁴¹ m units), i.e.
    [1.6, 1.7] × 10⁻³⁵ m — the YAML `theory_bound`, independent of the
    measurement's own interval. -/
inductive PlanckLengthTest : Type

noncomputable instance : TestablePrediction PlanckLengthTest where
  theoreticalBound := Set.Icc (1600000 : ℝ) 1700000
  measurement := planck_length_codata

/-- Consistency: l_P = 1616255 ± 18 (in 10⁻⁴¹ m) lies inside
    [1600000, 1700000]. Backs the `pass: true` in the `@experiment`
    YAML, which previously had no kernel-checked counterpart. -/
theorem planckLengthTest_consistent :
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  change planck_length_codata.consistentWith (Set.Icc (1600000 : ℝ) 1700000)
  apply Measurement.consistentWith_Icc
  · norm_num [planck_length_codata]
  · norm_num [planck_length_codata]

/-- TestablePrediction: a digital spacetime model must predict noise consistent
    with the Holometer null result (noise ≈ 0 within experimental sensitivity).

    **Definitional-identity caveat** (session 647): the bound [-1, 1] equals
    the normalized measurement interval by construction (the sensitivity is
    the normalization), so `holometer_consistency` is true by construction
    and is a calibration witness, not an independent theory-vs-experiment
    test. The `@experiment` row is flagged `witness_level: definitional`. -/
inductive HolographicNoiseTest : Type

noncomputable instance : TestablePrediction HolographicNoiseTest where
  theoreticalBound := Set.Icc (-1 : ℝ) 1 -- noise bounded by sensitivity
  measurement := holometer_null_result

/-- Consistency: the Holometer null result (value 0, uncertainty 1) is consistent
    with the theoretical bound [-1, 1]. The interval [-1, 1] ⊆ [-1, 1] —
    an identity by construction; see the caveat on `HolographicNoiseTest`. -/
theorem holometer_consistency :
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) := by
  change holometer_null_result.consistentWith (Set.Icc (-1 : ℝ) 1)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> simp [holometer_null_result]

#check planck_length_codata
#check holometer_null_result
#check planck_length_positive
#check PlanckLengthTest
#check planckLengthTest_consistent
#check HolographicNoiseTest
#check holometer_consistency

end PhysProof
