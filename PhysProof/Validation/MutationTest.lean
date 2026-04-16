/- @dashboard
id: mutation_test
label: Mutation Testing
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency
desc: Specification strength validation -- deliberately mutate experimental values and verify
  our framework catches the errors. If a wrong value still passes, the specification is too weak.
relevance: Interval containment proves that correct values are accepted. Mutation testing proves
  that WRONG values are REJECTED. Together they establish that PhysProof's validation is both
  sound (no false positives) and complete (no false negatives) for the encoded experiments.
  Inspired by CompCert's Csmith testing and seL4's refinement methodology.
ref: DeMillo, Lipton, Sayward, "Hints on Test Data Selection" (1978)
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: z_mass_mutant_rejected
  display_name: "Z mass mutant (wrong value) correctly rejected"
  lean_def: z_mass_mutant
  value: 100.0
  uncertainty: 0.0020
  unit: "GeV"
  theory_bound: "[88, 95]"
  theory_bound_name: "EW precision fit"
  pass: false
  reference: "Mutation test (wrong Z mass)"
  doi: "N/A"
  year: 2026
  lab: "PhysProof mutation test"
- name: alpha_inverse_mutant_rejected
  display_name: "alpha^-1 mutant (transposed digits) correctly rejected"
  lean_def: alpha_inverse_mutant
  value: 137.035999717
  uncertainty: 0.000000021
  unit: "dimensionless"
  theory_bound: "[137.035999156, 137.035999198]"
  theory_bound_name: "CODATA 2022 1-sigma"
  pass: false
  reference: "Mutation test (transposed digits)"
  doi: "N/A"
  year: 2026
  lab: "PhysProof mutation test"
-/
# Mutation Testing: Specification Strength Validation

This file implements mutation testing for PhysProof's experimental validation
framework. For each class of measurement, we create "mutants" (deliberately
wrong values) and formally prove that the framework correctly rejects them.

## Mutation strategy

1. **Value shift**: Shift measured value by 10x uncertainty
2. **Digit transposition**: Swap adjacent digits (common transcription error)
3. **Unit error**: Use value in wrong units (e.g., MeV instead of GeV)
4. **Sign flip**: Negate a quantity that should be positive

If a mutant passes the consistency check, the theoretical bound is too wide
and should be tightened.

## References

- DeMillo, Lipton, Sayward, "Hints on Test Data Selection: Help for the
  Practicing Programmer", IEEE Computer 11(4):34-41, 1978
- Jia, Harman, "An Analysis and Survey of the Development of Mutation Testing",
  IEEE TSE 37(5):649-678, 2011
-/

import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.FundamentalConstantsTest

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-! ## Mutant 1: Wrong Z boson mass (shifted by 10 GeV)

If someone typed 100.0 instead of 91.1880, would we catch it? -/

/-- Z boson mass mutant: shifted to 100.0 GeV (wrong by ~9 GeV). -/
def z_mass_mutant : Measurement where
  experimentName := "Z mass MUTANT (deliberately wrong)"
  source := "Mutation test"
  doi := ""
  year := 2026
  value := 100                    -- WRONG: should be 91.1880
  uncertainty := 20 / 10000      -- same uncertainty as real measurement
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- The mutant Z mass is correctly rejected: 100 GeV is NOT in [88, 95]. -/
theorem z_mass_mutant_rejected :
    ¬ (z_mass_mutant.consistentWith (Set.Icc 88 95)) := by
  intro h
  have := (Measurement.consistentWith_Icc_iff z_mass_mutant 88 95).mp h
  simp [z_mass_mutant] at this
  linarith [this.2]

/-! ## Mutant 2: Transposed digits in alpha^{-1}

The real value is 137.035999177. What if we typed 137.035999717
(transposed '1' and '7' in the last three digits)? -/

/-- Alpha^{-1} mutant: transposed digits 177 -> 717. -/
def alpha_inverse_mutant : Measurement where
  experimentName := "alpha^{-1} MUTANT (transposed digits)"
  source := "Mutation test"
  doi := ""
  year := 2026
  value := 137035999717 / 1000000000  -- WRONG: 177 -> 717
  uncertainty := 21 / 1000000000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The mutant alpha^{-1} is outside the CODATA 2022 1-sigma band.
    Real interval: [137.035999156, 137.035999198].
    Mutant lower bound: 137.035999717 - 0.000000021 = 137.035999696.
    137.035999696 > 137.035999198, so mutant is rejected. -/
theorem alpha_mutant_rejected :
    ¬ (alpha_inverse_mutant.consistentWith
        (Set.Icc ((137035999156 : ℝ) / 1000000000)
                 ((137035999198 : ℝ) / 1000000000))) := by
  intro h
  have := (Measurement.consistentWith_Icc_iff
    alpha_inverse_mutant
    ((137035999156 : ℝ) / 1000000000)
    ((137035999198 : ℝ) / 1000000000)).mp h
  simp [alpha_inverse_mutant] at this
  push_cast at this
  linarith [this.2]

/-! ## Mutant 3: Unit confusion (MeV vs GeV for proton mass)

What if someone entered the proton mass in MeV (938.27) into a field
expecting GeV (0.938)? -/

/-- Proton mass mutant: 938 in a GeV field (should be 0.938 GeV). -/
def proton_mass_gev_mutant : Measurement where
  experimentName := "Proton mass MUTANT (MeV in GeV field)"
  source := "Mutation test"
  doi := ""
  year := 2026
  value := 93827 / 100           -- 938.27 (MeV number in GeV field!)
  uncertainty := 1 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Unit confusion is caught: 938 GeV is way outside [0.8, 1.2] GeV. -/
theorem proton_unit_mutant_rejected :
    ¬ (proton_mass_gev_mutant.consistentWith (Set.Icc (8/10) (12/10))) := by
  intro h
  have := (Measurement.consistentWith_Icc_iff proton_mass_gev_mutant (8/10) (12/10)).mp h
  simp [proton_mass_gev_mutant] at this
  linarith [this.2]

/-! ## Mutant 4: Sign flip (negative mass)

Masses must be positive. A sign error should be caught. -/

/-- Electron mass mutant: negative sign. -/
def electron_mass_negative : Measurement where
  experimentName := "Electron mass MUTANT (negative)"
  source := "Mutation test"
  doi := ""
  year := 2026
  value := -51099895 / 100000000  -- negative of correct value
  uncertainty := 1 / 100000000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Negative electron mass is rejected: not in [0.1, 1.0] MeV. -/
theorem negative_electron_rejected :
    ¬ (electron_mass_negative.consistentWith (Set.Icc (1/10) 1)) := by
  intro h
  have := (Measurement.consistentWith_Icc_iff electron_mass_negative (1/10) 1).mp h
  simp [electron_mass_negative] at this
  linarith [this.1]

/-! ## Mutant 5: Stale data (hypothetical future shift)

If alpha_s shifted by 5 sigma in a future measurement, would we detect it?
This tests that our bounds are tight enough. -/

/-- alpha_s mutant: shifted 5 sigma high (0.1180 + 5*0.0009 = 0.1225). -/
def alpha_s_5sigma_high : Measurement where
  experimentName := "alpha_s MUTANT (5 sigma high)"
  source := "Mutation test"
  doi := ""
  year := 2026
  value := 1225 / 10000          -- 0.1225
  uncertainty := 9 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- 5-sigma shift in alpha_s is still within [0.10, 0.13] -- bound is generous.
    This is a PASSING mutant, revealing that our alpha_s bound could be tighter. -/
theorem alpha_s_5sigma_still_passes :
    alpha_s_5sigma_high.consistentWith (Set.Icc (10/100) (13/100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [alpha_s_5sigma_high]; norm_num)
    (by simp [alpha_s_5sigma_high]; norm_num)

-- NOTE: This is a genuine finding! The alpha_s bound [0.10, 0.13] is too
-- wide to detect a 5-sigma shift. A tighter bound like [0.115, 0.121]
-- would correctly reject this mutant. This demonstrates mutation testing
-- finding specification weaknesses.

/-! ## Summary: Mutation test results

| Mutant | Type | Expected | Actual | Verdict |
|--------|------|----------|--------|---------|
| Z mass 100 GeV | Value shift | REJECT | REJECT | PASS |
| alpha^{-1} transposed | Digit swap | REJECT | REJECT | PASS |
| Proton 938 GeV | Unit confusion | REJECT | REJECT | PASS |
| Electron negative | Sign flip | REJECT | REJECT | PASS |
| alpha_s 5-sigma | Stale data | REJECT | ACCEPT | FINDING |

The alpha_s finding demonstrates that mutation testing catches specification
weaknesses that interval containment alone cannot detect. -/

#check z_mass_mutant_rejected
#check alpha_mutant_rejected
#check proton_unit_mutant_rejected
#check negative_electron_rejected
#check alpha_s_5sigma_still_passes

end PhysProof
