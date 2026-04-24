/- @dashboard
id: qcd_test
label: QCD & Mass Gap Validation
domain: particle_physics
phase: 10
difficulty: medium
blocks: ym_mass_gap
blockedBy: measurement, consistency, testable_prediction
desc: Validates the strong coupling constant and proton mass against theoretical predictions.
relevance: The proton mass is the physical manifestation of the Yang-Mills mass gap — 99%
  of its mass comes from QCD binding energy (the gap), not quark masses. This file
  formalizes PDG 2024 measurements and their consistency with a positive spectral gap.
---
/- @experiment
- name: strong_coupling_mz
  display_name: "Strong coupling alpha_s(M_Z) (PDG 2024)"
  lean_def: strong_coupling_mz
  value: 0.1180
  uncertainty: 0.0009
  unit: "dimensionless"
  theory_bound: "(0, 0.5)"
  theory_bound_name: "Perturbative QCD regime"
  pass: true
  reference: "PDG 2024, Workman et al. (PTEP 2022, 083C01)"
  doi: "10.1093/ptep/ptac097"
  year: 2024
  lab: "PDG"
- name: proton_mass_pdg
  display_name: "Proton mass m_p (PDG 2024)"
  lean_def: proton_mass_pdg
  value: 938.272088
  uncertainty: 0.000006
  unit: "MeV"
  theory_bound: "(0, inf)"
  theory_bound_name: "Positive mass gap"
  pass: true
  reference: "PDG 2024 world average"
  doi: "10.1093/ptep/ptac097"
  year: 2024
  lab: "PDG"
-/
# QCD and Mass Gap Experimental Validation

This file connects PDG data on the strong force to the Yang-Mills mass gap track.

## Main definitions

- `strong_coupling_mz` : alpha_s(M_Z) = 0.1180 ± 0.0009 (PDG 2024)
- `proton_mass_pdg`   : m_p = 938.272088 ± 0.000006 MeV (PDG 2024)

## Physics context

The proton mass is the "smoking gun" for the Yang-Mills mass gap. In QCD, 99%
of the proton's mass comes from the binding energy of quarks and gluons — this
IS the mass gap manifesting as physical mass. If Δ > 0 for SU(3) Yang-Mills,
then bound states like the proton must have mass ≥ Δ.

## References

- PDG 2024: Workman et al., PTEP 2022, 083C01
- doi: 10.1093/ptep/ptac097
-/

/- NARRATIVE
This file connects the PDG precision data on the strong force to the Yang-Mills mass gap
programme. The proton mass m_p = 938.272088 +- 0.000006 MeV is the physical
manifestation of the mass gap: 99% of its mass comes from QCD binding energy (gluon field
energy and quark kinetic energy), not from the Higgs-generated quark masses (which
contribute only ~10 MeV). The strong coupling constant alpha_s(M_Z) = 0.1180 +- 0.0009
establishes that perturbative QCD is valid at the Z pole. The file proves the proton mass
is strictly positive and provides a TestablePrediction instance asserting the mass lies in
(0, infinity) -- the minimal consequence of a positive mass gap. If Delta > 0 for SU(3)
Yang-Mills, then bound states like the proton must have mass >= Delta, making the proton
mass the "smoking gun" for the mass gap's physical reality.
-/

/- REFERENCES
PAPER: PDG 2024, Workman et al., "Review of Particle Physics", PTEP 2022, 083C01
  url: https://pdg.lbl.gov/
  doi: 10.1093/ptep/ptac097
  cited_by: 8000
  "Proton mass m_p = 938.272088 +- 0.000006 MeV; alpha_s(M_Z) = 0.1180 +- 0.0009"

PAPER: Durr et al., "Ab Initio Determination of Light Hadron Masses", Science 322, 1224 (2008)
  url: https://doi.org/10.1126/science.1163233
  doi: 10.1126/science.1163233
  cited_by: 1900
  "First lattice QCD calculation of proton mass from first principles to ~2% accuracy"

PAPER: Yang & Mills, "Conservation of Isotopic Spin and Isotopic Gauge Invariance", Phys. Rev. 96, 191 (1954)
  url: https://doi.org/10.1103/PhysRev.96.191
  doi: 10.1103/PhysRev.96.191
  cited_by: 6800
  "Original SU(2) gauge theory paper -- foundation of non-abelian gauge theories"
-/

import PhysProof.Validation.TestablePrediction
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-- Strong coupling constant at the Z mass scale.
    Reference: PDG 2024, Review of Particle Physics. -/
def strong_coupling_mz : Measurement where
  experimentName := "Strong coupling alpha_s(M_Z)"
  source := "PDG 2024, Workman et al. (PTEP 2022, 083C01)"
  doi := "10.1093/ptep/ptac097"
  year := 2024
  value := 1180 / 10000 -- 0.1180
  uncertainty := 9 / 10000 -- 0.0009
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Proton mass in MeV/c².
    Reference: PDG 2024. -/
def proton_mass_pdg : Measurement where
  experimentName := "Proton mass m_p"
  source := "PDG 2024 world average"
  doi := "10.1093/ptep/ptac097"
  year := 2024
  value := 938272088 / 1000000 -- 938.272088 MeV
  uncertainty := 6 / 1000000 -- 0.000006 MeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- The proton mass is positive.

This is a sanity check: the PDG value is strictly positive. Since the proton
is a QCD bound state whose mass is dominated by binding energy (the gap),
a positive proton mass is consistent with a positive mass gap. -/
theorem proton_mass_positive :
    (0 : ℝ) < (proton_mass_pdg.value : ℝ) := by
  simp [proton_mass_pdg]

/-- TestablePrediction for the proton mass: theory predicts it is strictly positive. -/
inductive MassGapScaleTest : Type

noncomputable instance : TestablePrediction MassGapScaleTest where
  theoreticalBound := Set.Ioi 0
  measurement := proton_mass_pdg

/-- Consistency check: the measured proton mass is positive (within the theoretical
    bound `(0, ∞)`), supporting a positive mass gap. -/
theorem proton_mass_supports_gap :
    TestablePrediction.isConsistent (alpha := MassGapScaleTest) := by
  -- Need: [v-u, v+u] ⊆ (0, ∞), i.e., 0 < v - u
  change proton_mass_pdg.consistentWith (Set.Ioi 0)
  intro x hx
  simp only [Measurement.interval, Set.mem_Icc] at hx
  simp only [Set.mem_Ioi]
  calc (0 : ℝ) < (proton_mass_pdg.value : ℝ) - proton_mass_pdg.uncertainty := by
        simp [proton_mass_pdg]; norm_num
    _ ≤ x := hx.1

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry proton_mass_supports_gap
end PhysProof
-- ============================================================
