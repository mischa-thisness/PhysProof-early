/- @dashboard
id: gut_test
label: GUT & Symmetry Breaking Validation
phase: 10
difficulty: medium
blocks: grand_unification
blockedBy: measurement, consistency, testable_prediction
desc: Validates GUT candidates against proton decay limits and the weak mixing angle.
relevance: Any Grand Unified Theory (SU(5), SO(10), etc.) must explain why the proton
  hasn't decayed yet. This file encodes the Super-Kamiokande lower bound on proton
  lifetime as a formal constraint that any valid GUT must satisfy.
---
/- @experiment
- name: proton_lifetime_limit
  display_name: "Proton lifetime p -> e+ pi0 (Super-K 2020)"
  lean_def: proton_lifetime_limit
  value: 2.4e34
  uncertainty: 0
  unit: "years"
  theory_bound: "[1e34, inf)"
  theory_bound_name: "GUT proton stability"
  pass: true
  reference: "Takenaka et al., Phys. Rev. D 102, 112011 (2020)"
  doi: "10.1103/PhysRevD.102.112011"
  year: 2020
  lab: "Super-Kamiokande"
- name: weak_mixing_angle_pdg
  display_name: "Weak mixing angle sin^2 theta_W(M_Z) (PDG 2024)"
  lean_def: weak_mixing_angle_pdg
  value: 0.23121
  uncertainty: 0.00004
  unit: "dimensionless"
  theory_bound: "[0.22, 0.24]"
  theory_bound_name: "SM electroweak fit"
  pass: true
  reference: "PDG 2024 MS-bar scheme"
  doi: "10.1093/ptep/ptac097"
  year: 2024
  lab: "PDG"
-/
# GUT Experimental Validation

## Main definitions

- `proton_lifetime_limit` : τ(p → e⁺π⁰) > 2.4 × 10³⁴ years (Super-K 2020)
- `weak_mixing_angle_pdg` : sin²θ_W(M_Z) = 0.23121 ± 0.00004 (PDG 2024)

## Physics context

The Super-Kamiokande experiment sets the strongest lower bound on proton
lifetime for the p → e⁺π⁰ channel. Minimal SU(5) (Georgi-Glashow 1974)
predicted τ ~ 10³¹ years, which was ruled out in the 1980s. This file
formalizes both the experimental bound and the falsification of minimal SU(5).

## References

- Super-K: Takenaka et al., Phys. Rev. D 102, 112011 (2020)
- PDG 2024: Workman et al., PTEP 2022, 083C01
-/

import PhysProof.Validation.TestablePrediction
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- Proton lifetime limit (p → e⁺π⁰).
    Reference: Super-Kamiokande, Phys. Rev. D 102, 112011 (2020).
    Lower bound: > 2.4 × 10³⁴ years. -/
def proton_lifetime_limit : Measurement where
  experimentName := "Proton lifetime p -> e+ pi0 (Super-K)"
  source := "Takenaka et al., Phys. Rev. D 102, 112011 (2020)"
  doi := "10.1103/PhysRevD.102.112011"
  year := 2020
  value := 24 * 10^33 -- 2.4 × 10³⁴
  uncertainty := 0 -- This is a lower bound, not a central value
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-- Weak mixing angle (sin²θ_W) at the Z mass.
    Reference: PDG 2024. -/
def weak_mixing_angle_pdg : Measurement where
  experimentName := "Weak mixing angle sin^2 theta_W(M_Z)"
  source := "PDG 2024 MS-bar scheme"
  doi := "10.1093/ptep/ptac097"
  year := 2024
  value := 23121 / 100000 -- 0.23121
  uncertainty := 4 / 100000 -- 0.00004
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Minimal SU(5) is falsified by proton decay experiments.

Minimal SU(5) predicts τ(p → e⁺π⁰) ~ 10³¹ years (Georgi-Glashow 1974).
Super-Kamiokande measures τ > 2.4 × 10³⁴ years. The prediction is
inconsistent with the experimental bound by a factor of ~1000.

This is one of the earliest and most dramatic falsifications in particle
physics — it killed minimal SU(5) but left room for SUSY SU(5) and SO(10). -/
theorem su5_minimal_falsified :
    ¬ ((10 : ℝ)^31 ≥ (proton_lifetime_limit.value : ℝ) - proton_lifetime_limit.uncertainty) := by
  simp [proton_lifetime_limit]
  norm_num

/-- TestablePrediction: any valid GUT must predict τ_p > experimental bound. -/
inductive ProtonStabilityTest : Type

noncomputable instance : TestablePrediction ProtonStabilityTest where
  theoreticalBound := Set.Ici (proton_lifetime_limit.value : ℝ)
  measurement := proton_lifetime_limit

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry su5_minimal_falsified
end PhysProof
-- ============================================================
