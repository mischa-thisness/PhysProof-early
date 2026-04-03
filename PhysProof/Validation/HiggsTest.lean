/- @dashboard
id: higgs_test
label: Higgs Boson Mass Validation
phase: 4
difficulty: easy
blocks: grand_unification
blockedBy: measurement, consistency, testable_prediction
desc: ATLAS+CMS combined Higgs boson mass measurement from CERN LHC
relevance: The Higgs boson mass m_H = 125.25 ± 0.17 GeV (ATLAS+CMS combined, Nature 607,
  2022) validates the spontaneous symmetry breaking mechanism formalized in
  SymmetryBreaking.lean. The Higgs field acquiring a vacuum expectation value
  v = 246 GeV breaks electroweak symmetry SU(2)×U(1) → U(1)_EM, giving mass
  to W and Z bosons while keeping the photon massless.
ref: ATLAS & CMS Collaborations, Nature 607, 52-59 (2022)
url: https://doi.org/10.1038/s41586-022-04893-w
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: higgs_mass_combined
  display_name: "Higgs boson mass (ATLAS+CMS combined)"
  lean_def: higgs_mass_combined
  value: 125.25
  uncertainty: 0.17
  unit: "GeV"
  theory_bound: "[100, 200]"
  theory_bound_name: "SM perturbative + LEP exclusion"
  pass: true
  reference: "ATLAS & CMS Collaborations, Nature 607, 52-59 (2022)"
  doi: "10.1038/s41586-022-04893-w"
  year: 2022
  lab: "CERN"
- name: higgs_vev
  display_name: "Higgs vacuum expectation value"
  lean_def: higgs_vev
  value: 246.22
  uncertainty: 0.01
  unit: "GeV"
  theory_bound: "[200, 300]"
  theory_bound_name: "Electroweak scale"
  pass: true
  reference: "PDG 2024, derived from G_F"
  doi: "10.1093/ptep/ptac097"
  year: 2024
  lab: "PDG"
-/
# Higgs Boson Mass Validation

CERN LHC measurement of the Higgs boson mass, validating the spontaneous
symmetry breaking mechanism in our GUT formalization.

## Main definitions

- `higgs_mass_combined` : m_H = 125.25 ± 0.17 GeV (ATLAS+CMS combined)
- `higgs_vev`           : v = 246.22 ± 0.01 GeV (Higgs vacuum expectation value)

## References

- ATLAS & CMS Collaborations, Nature 607, 52-59 (2022)
- doi: 10.1038/s41586-022-04893-w
-/

import PhysProof.Validation.TestablePrediction

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- Higgs boson mass (ATLAS+CMS combined).
    Reference: ATLAS & CMS Collaborations, Nature 607, 52-59 (2022). -/
def higgs_mass_combined : Measurement where
  experimentName := "Higgs boson mass (ATLAS+CMS combined)"
  source := "ATLAS & CMS Collaborations, Nature 607, 52-59 (2022)"
  doi := "10.1038/s41586-022-04893-w"
  year := 2022
  value := 12525 / 100 -- 125.25 GeV
  uncertainty := 17 / 100 -- ± 0.17 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Higgs vacuum expectation value (VEV).
    v = (√2 G_F)^(-1/2) = 246.22 GeV. Sets the electroweak scale.
    Reference: PDG 2024. -/
def higgs_vev : Measurement where
  experimentName := "Higgs vacuum expectation value"
  source := "PDG 2024, derived from G_F"
  doi := "10.1093/ptep/ptac097"
  year := 2024
  value := 24622 / 100 -- 246.22 GeV
  uncertainty := 1 / 100 -- ± 0.01 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- The Higgs mass is positive and well-measured. -/
theorem higgs_mass_positive :
    (0 : ℝ) < (higgs_mass_combined.value : ℝ) - higgs_mass_combined.uncertainty := by
  simp [higgs_mass_combined]; norm_num

/-- The Higgs mass is well below the VEV, as expected from the relation
    m_H = √(2λ) · v where the quartic coupling λ ≈ 0.13. -/
theorem higgs_mass_lt_vev :
    (higgs_mass_combined.value : ℝ) < higgs_vev.value := by
  simp [higgs_mass_combined, higgs_vev]; norm_num

/-! ## TestablePrediction instance -/

/-- Phantom type for the Higgs mass test. -/
inductive HiggsMassTest : Type

/-- The Higgs mass test: SM predicts m_H in a perturbative range.
    The theoretical bound [100, 200] GeV encompasses the viable SM region
    (below ~200 GeV for vacuum stability, above ~100 GeV from LEP exclusion). -/
noncomputable instance : TestablePrediction HiggsMassTest where
  theoreticalBound := Set.Icc 100 200
  measurement := higgs_mass_combined

/-- The Higgs mass is consistent with the SM prediction window. -/
theorem higgsMassTest_consistent :
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  change higgs_mass_combined.consistentWith (Set.Icc 100 200)
  apply Measurement.consistentWith_Icc
  · simp [higgs_mass_combined]; norm_num
  · simp [higgs_mass_combined]; norm_num

#check higgs_mass_combined
#check higgs_vev
#check higgs_mass_positive
#check higgs_mass_lt_vev
#check HiggsMassTest
#check higgsMassTest_consistent

end PhysProof
