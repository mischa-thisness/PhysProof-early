import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest

/-!
Session 917 Mercury repair stager: kernel checks of every number the staged
docstrings of `ClassicalAndPTATest.lean` state about the in-file 1PN value.
Not for landing; evidence only. Imports the TRACKED module (its oleans);
every definition used here is unchanged by the staged repair.

Scaling factors are Park et al. 2017 Eq. (1): the gravitoelectric rate is
GR's 1PN rate times `(2 − β + 2γ)/3 = 1 + (−(β−1) + 2(γ−1))/3`.
* fitted `β − 1 = −27/10⁶`, `γ − 1 = 0`:        factor `1 + 9/10⁶`
* fitted `β − 1 = −27/10⁶`, `γ − 1 = 21/10⁶`:   factor `1 + 23/10⁶`
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof

/-- In-file 1PN value is `≈ 42.98069`, margin to the row `≈ 0.00079`. -/
example : (42980686 / 1000000 : ℚ) < mercuryGRPrecession_arcsec_per_century ∧
    mercuryGRPrecession_arcsec_per_century < 42980687 / 1000000 := by
  constructor <;>
  · unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
      speedOfLight_m_s julianCentury_days
    norm_num

example : (78 / 100000 : ℚ) < mercuryGRPrecession_arcsec_per_century - 429799 / 10000 ∧
    mercuryGRPrecession_arcsec_per_century - 429799 / 10000 < 79 / 100000 := by
  constructor <;>
  · unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
      speedOfLight_m_s julianCentury_days
    norm_num

/-- Fitted `β`, `γ = 1`: scaled value `≈ 42.98107`, offset in `(0.00117, 0.00118)`,
    i.e. `> 1.3σ` with `σ = 0.0009` (`1.3 · 0.0009 = 0.00117`). -/
example :
    (117 / 100000 : ℚ) < mercuryGRPrecession_arcsec_per_century * (1 + 9 / 1000000) - 429799 / 10000 ∧
    mercuryGRPrecession_arcsec_per_century * (1 + 9 / 1000000) - 429799 / 10000 < 118 / 100000 := by
  constructor <;>
  · unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
      speedOfLight_m_s julianCentury_days
    norm_num

/-- Fitted `β`, Cassini `γ`: scaled value `≈ 42.98168`, offset in `(0.00177, 0.00178)`,
    i.e. between `1.96σ` and `1.98σ` (`≈ 2.0σ`). -/
example :
    (177 / 100000 : ℚ) < mercuryGRPrecession_arcsec_per_century * (1 + 23 / 1000000) - 429799 / 10000 ∧
    mercuryGRPrecession_arcsec_per_century * (1 + 23 / 1000000) - 429799 / 10000 < 178 / 100000 := by
  constructor <;>
  · unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
      speedOfLight_m_s julianCentury_days
    norm_num

/-- Both scaled values fall OUTSIDE the row's 1σ band (the docstring's
    "does not discriminate" claim, in exact arithmetic). -/
example :
    ¬ (|mercuryGRPrecession_arcsec_per_century * (1 + 9 / 1000000) - 429799 / 10000| < 9 / 10000) ∧
    ¬ (|mercuryGRPrecession_arcsec_per_century * (1 + 23 / 1000000) - 429799 / 10000| < 9 / 10000) := by
  constructor <;>
  · rw [abs_lt]
    unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
      speedOfLight_m_s julianCentury_days
    norm_num

/-- Propagated `σ` of the row from `σβ = 3.9e-5`, `σγ = 2.3e-5` (Section 4 says
    only these enter): `(σ/value)² · 9 = σβ² + 4σγ²`; `σ ∈ (0.00086, 0.00087)`
    rounds to the printed `0.0009`. Checked via squares. -/
example :
    ((86 / 100000 : ℚ) / (429799 / 10000)) ^ 2 * 9 < (39 / 1000000) ^ 2 + 4 * (23 / 1000000) ^ 2 ∧
    (39 / 1000000 : ℚ) ^ 2 + 4 * (23 / 1000000) ^ 2 < ((87 / 100000 : ℚ) / (429799 / 10000)) ^ 2 * 9 := by
  constructor <;> norm_num

/-- DE430 GM (Folkner et al. 2014, Table 8, FETCHED) versus the in-file
    literal: relative difference in `(1.80, 1.81) × 10⁻¹⁰`. -/
example :
    (180 / 10 ^ 12 : ℚ) < (1327124400419394 * 10 ^ 5 - sunGravParam_m3_s2) / sunGravParam_m3_s2 ∧
    (1327124400419394 * 10 ^ 5 - sunGravParam_m3_s2) / sunGravParam_m3_s2 < 181 / 10 ^ 12 := by
  constructor <;> · unfold sunGravParam_m3_s2; norm_num

/-- Table 3 bookkeeping (from the reader's check file): the nineteen rows sum
    to the printed total, and total minus planets + asteroids + solar oblateness
    is GE + LT `= 42.9779`; leaving solar oblateness in gives `43.0065`. -/
example :
    (50 - 53 + 2774176 - 209 - 12 + 908881 - 16 + 24814 + 2 + 1539899
      + 411 + 73227 + 4 + 1425 + 424 + 12 + 286 + 429799 - 20 : ℤ) = 5753100 := by
  norm_num

example :
    (5753100 - (50 - 53 + 2774176 - 209 - 12 + 908881 - 16 + 24814 + 2 + 1539899
      + 411 + 73227 + 4 + 1425 + 424 + 12 + 286) : ℤ) = 429779 ∧
    (5753100 - (50 - 53 + 2774176 - 209 - 12 + 908881 - 16 + 24814 + 2 + 1539899
      + 411 + 73227 + 4 + 1425 + 424 + 12) : ℤ) = 430065 := by
  norm_num

end PhysProof
