import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest

/-!
OPTIONAL addition R12 (session 917 Mercury repair stager). NOT part of the
minimal repair. If the main session wants it, paste the two declarations and
their `#check` lines into `ClassicalAndPTATest.lean` directly after
`mercuryGRPrecession_matches_measured` (they need nothing beyond that file's
imports). The mutant `example` and `#print axioms` below are evidence only.

Both session-917 readers support adding a β Measurement and a GR-within-1σ
theorem. They differ on two details, resolved here as follows:
* Parametrization. Reader: `β − 1` as the value. Skeptic: the house
  convention of `PrecisionGRTest.ppn_beta` (value = `β`). This file uses the
  house convention, so the two β Measurements in the tree are comparable.
* `@experiment` entry. Both omit it. The reader's stated reason ("cannot hold
  for a point prediction") is refuted by `PrecisionGRTest`'s `ppn_beta`, which
  has an `@experiment` entry with band `[0.999, 1.001]`. The reason used here:
  that house band is about 25σ wide for this σ, so a dashboard pass on it
  would carry almost no information, and choosing a narrower band would be a
  new choice that no source fixes.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- PPN parameter `β` from MESSENGER ranging (Park et al. 2017):
    `β = 1 + (−2.7 ± 3.9) × 10⁻⁵`. Source description (FETCHED session 917,
    IOP publisher PDF): abstract and Section 5, "(β − 1) = (−2.7 ± 3.9) × 10⁻⁵
    and J2 = (2.25 ± 0.09) × 10⁻⁷"; Table 1 (p. 4) prints the same total as
    `(β − 1) × 10⁵ = −2.6 ± 3.9`, and the paper does not explain the
    difference. Estimated jointly with the solar `J₂`, with `γ` constrained to
    the Cassini value `(γ − 1) = (2.1 ± 2.3) × 10⁻⁵` (Bertotti et al. 2003 as
    quoted by Park; Bertotti not fetched) as a consider parameter (Section 3).
    GR predicts `β = 1`. Compare `ppn_beta` (Lunar Laser Ranging, Williams,
    Turyshev, Boggs 2012) in `PrecisionGRTest.lean`, same parametrization. -/
def park2017_ppn_beta : Measurement where
  experimentName := "PPN parameter β (MESSENGER ranging)"
  source := "Park, Folkner, Konopliv, Williams, Smith, Zuber, AJ 153, 121 (2017)"
  doi := "10.3847/1538-3881/aa5be2"
  year := 2017
  value := 999973 / 1000000 -- 1 − 0.000027
  uncertainty := 39 / 1000000 -- ± 0.000039
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **GR's `β = 1` lies within 1σ of the MESSENGER-fitted `β`.** Thin: a
    literal compared with GR's literal `1`. Scope: a test inside the PPN
    framework, with `γ` supplied by Cassini; the fit is joint with the solar
    `J₂`. This is the direct GR test that Park et al. 2017 supports; the
    gravitoelectric row compared in `mercuryGRPrecession_matches_measured` is
    an in-model quantity (see that docstring). -/
theorem gr_ppn_beta_within_1sigma_park2017 :
    |(1 : ℝ) - (park2017_ppn_beta.value : ℝ)| <
      (park2017_ppn_beta.uncertainty : ℝ) := by
  simp only [park2017_ppn_beta]
  rw [abs_lt]
  constructor <;> norm_num

#check park2017_ppn_beta
#check gr_ppn_beta_within_1sigma_park2017

/-- Evidence only (do not land): Table 1's central value `−2.6 × 10⁻⁵` also
    passes. -/
example : |(1 : ℝ) - ((999974 / 1000000 : ℚ) : ℝ)| < ((39 / 1000000 : ℚ) : ℝ) := by
  rw [abs_lt]; push_cast; constructor <;> norm_num

/-- Evidence only (do not land): mutant control. A hypothetical fit
    `β − 1 = (−5.0 ± 3.9) × 10⁻⁵` excludes GR at 1σ, so the comparison form
    can fail on other data. -/
example : ¬ (|(1 : ℝ) - ((999950 / 1000000 : ℚ) : ℝ)| < ((39 / 1000000 : ℚ) : ℝ)) := by
  rw [abs_lt]; push_cast; norm_num

/-- Evidence only: the house band `[0.999, 1.001]` has half-width
    `10⁻³ > 25 σ` for `σ = 3.9 × 10⁻⁵`. -/
example : (25 : ℚ) * (39 / 1000000) < 1 / 1000 := by norm_num

#print axioms gr_ppn_beta_within_1sigma_park2017

end PhysProof
