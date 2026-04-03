/- @dashboard
id: wboson_test
label: W Boson Mass Validation
phase: 4
difficulty: easy
blocks: grand_unification
blockedBy: measurement, consistency, testable_prediction
desc: CMS W boson mass measurement — electroweak precision test
relevance: The W boson mass m_W = 80.3602 ± 0.0099 GeV (CMS 2024) is a precision
  test of the electroweak sector formalized in StandardModelGroup.lean. Combined
  with the Weinberg angle sin²θ_W = 0.23121, it validates the SU(2)×U(1) → U(1)_EM
  breaking pattern. The relation m_W = m_Z cos θ_W is a key prediction of the SM.
ref: CMS Collaboration, arXiv:2412.13872 (2024), submitted to Nature
url: https://arxiv.org/abs/2412.13872
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: w_boson_mass_cms
  display_name: "W boson mass (CMS 2024)"
  lean_def: w_boson_mass_cms
  value: 80.3602
  uncertainty: 0.0099
  unit: "GeV"
  theory_bound: "[80.2, 80.5]"
  theory_bound_name: "SM prediction"
  pass: true
  reference: "CMS Collaboration, arXiv:2412.13872 (2024), submitted to Nature"
  doi: "10.48550/arXiv.2412.13872"
  year: 2024
  lab: "CERN CMS"
- name: z_boson_mass_pdg
  display_name: "Z boson mass (PDG 2024)"
  lean_def: z_boson_mass_pdg
  value: 91.1876
  uncertainty: 0.0021
  unit: "GeV"
  theory_bound: "[91.0, 91.3]"
  theory_bound_name: "LEP precision"
  pass: true
  reference: "PDG 2024, Workman et al. (PTEP 2022, 083C01)"
  doi: "10.1093/ptep/ptac097"
  year: 2024
  lab: "LEP/PDG"
-/
# W Boson Mass Validation

CMS precision measurement of the W boson mass, validating the electroweak sector.

## Main definitions

- `w_boson_mass_cms` : m_W = 80.3602 ± 0.0099 GeV (CMS 2024)
- `z_boson_mass_pdg` : m_Z = 91.1876 ± 0.0021 GeV (PDG 2024)

## References

- CMS Collaboration, arXiv:2412.13872 (2024)
- PDG 2024: Workman et al., PTEP 2022, 083C01
-/

import PhysProof.Validation.TestablePrediction

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- W boson mass from CMS (2024).
    Reference: CMS Collaboration (2024). -/
def w_boson_mass_cms : Measurement where
  experimentName := "W boson mass (CMS 2024)"
  source := "CMS Collaboration, arXiv:2412.13872 (2024), submitted to Nature"
  doi := "10.48550/arXiv.2412.13872"
  year := 2024
  value := 803602 / 10000 -- 80.3602 GeV
  uncertainty := 99 / 10000 -- ± 0.0099 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Z boson mass (PDG 2024 world average).
    The most precisely measured heavy particle.
    Reference: PDG 2024. -/
def z_boson_mass_pdg : Measurement where
  experimentName := "Z boson mass (PDG 2024)"
  source := "PDG 2024, Workman et al. (PTEP 2022, 083C01)"
  doi := "10.1093/ptep/ptac097"
  year := 2024
  value := 911876 / 10000 -- 91.1876 GeV
  uncertainty := 21 / 10000 -- ± 0.0021 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- The W boson mass is well-determined and positive. -/
theorem w_boson_mass_positive :
    (0 : ℝ) < (w_boson_mass_cms.value : ℝ) - w_boson_mass_cms.uncertainty := by
  simp [w_boson_mass_cms]; norm_num

/-- The W boson is lighter than the Z boson, as predicted by the SM:
    m_W = m_Z cos θ_W with cos θ_W < 1. -/
theorem w_lighter_than_z :
    (w_boson_mass_cms.value : ℝ) < z_boson_mass_pdg.value := by
  simp [w_boson_mass_cms, z_boson_mass_pdg]; norm_num

/-- The ratio m_W/m_Z is consistent with cos θ_W ≈ 0.8815.
    SM predicts m_W/m_Z = cos θ_W. With sin²θ_W = 0.23121,
    cos θ_W = √(1 - 0.23121) ≈ 0.8768. The measured ratio should
    be in [0.87, 0.89]. -/
theorem w_z_ratio_consistent :
    (w_boson_mass_cms.value : ℝ) / z_boson_mass_pdg.value ∈ Set.Icc (87/100 : ℝ) (89/100) := by
  simp [w_boson_mass_cms, z_boson_mass_pdg]
  constructor <;> norm_num

/-! ## TestablePrediction instance -/

inductive WBosonMassTest : Type

/-- W mass test: SM predicts m_W from other parameters.
    The SM prediction is m_W = 80.357 ± 0.006 GeV. Bound: [80.2, 80.5] GeV. -/
noncomputable instance : TestablePrediction WBosonMassTest where
  theoreticalBound := Set.Icc (802/10) (805/10)
  measurement := w_boson_mass_cms

theorem wBosonMassTest_consistent :
    TestablePrediction.isConsistent (alpha := WBosonMassTest) := by
  change w_boson_mass_cms.consistentWith (Set.Icc (802/10) (805/10))
  apply Measurement.consistentWith_Icc
  · simp [w_boson_mass_cms]; norm_num
  · simp [w_boson_mass_cms]; norm_num

#check w_boson_mass_cms
#check z_boson_mass_pdg
#check w_boson_mass_positive
#check w_lighter_than_z
#check w_z_ratio_consistent
#check WBosonMassTest
#check wBosonMassTest_consistent

end PhysProof
