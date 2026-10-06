import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest

/-!
Session 917 close-out check (Mercury source reader). Not for landing as is:
this file only checks that the proposed β Measurement and its GR comparison
typecheck against the current tree. Values from Park et al., AJ 153:121
(2017), abstract and Section 5 (Conclusions): (β − 1) = (−2.7 ± 3.9) × 10⁻⁵;
Table 1 prints the same total as −2.6 ± 3.9 (× 10⁻⁵).
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- PPN parameter β from MESSENGER ranging, as `β − 1`:
    `(−2.7 ± 3.9) × 10⁻⁵` (Park et al. 2017, abstract and Section 5; Table 1
    prints `−2.6 ± 3.9`). Estimated by least squares jointly with the solar
    `J₂`, with γ constrained to the Cassini value `(γ − 1) = (2.1 ± 2.3) × 10⁻⁵`
    (Bertotti et al. 2003) and the solar angular momentum to helioseismology,
    both as consider parameters (Park et al. 2017, Section 3). GR predicts
    `β − 1 = 0`. -/
def park2017_ppn_beta_minus_one : Measurement where
  experimentName := "PPN beta from MESSENGER ranging (beta - 1)"
  source := "Park, Folkner, Konopliv, Williams, Smith, Zuber, AJ 153, 121 (2017)"
  doi := "10.3847/1538-3881/aa5be2"
  year := 2017
  value := -27 / 1000000 -- −2.7 × 10⁻⁵
  uncertainty := 39 / 1000000 -- ± 3.9 × 10⁻⁵
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **GR's `β = 1` lies within 1σ of the MESSENGER-fitted β.** The GR value
    `β − 1 = 0` is within the published one-sigma interval of Park et al.
    2017. Scope: a test inside the PPN framework, with γ supplied by Cassini;
    the fit is joint with the solar `J₂`. -/
theorem gr_ppn_beta_within_1sigma_park2017 :
    |(0 : ℝ) - (park2017_ppn_beta_minus_one.value : ℝ)| <
      (park2017_ppn_beta_minus_one.uncertainty : ℝ) := by
  simp only [park2017_ppn_beta_minus_one]
  rw [abs_lt]
  constructor <;> norm_num

/-- The same holds for the Table 1 central value `−2.6 × 10⁻⁵`. -/
example : |(0 : ℝ) - (-26 / 1000000 : ℚ)| < ((39 / 1000000 : ℚ) : ℝ) := by
  rw [abs_lt]; constructor <;> norm_num

/-- Mutant control: a hypothetical fit `β − 1 = (−5 ± 3.9) × 10⁻⁵` would
    exclude GR at 1σ, so the theorem above can fail on other data. -/
example : ¬ (|(0 : ℝ) - ((-50 / 1000000 : ℚ) : ℝ)| < ((39 / 1000000 : ℚ) : ℝ)) := by
  rw [abs_lt]; push_cast; norm_num

/-- Bookkeeping on Park et al. 2017 Table 3: the nineteen rows sum to the
    printed total `575.3100`. -/
example :
    (50 - 53 + 2774176 - 209 - 12 + 908881 - 16 + 24814 + 2 + 1539899
      + 411 + 73227 + 4 + 1425 + 424 + 12 + 286 + 429799 - 20 : ℤ) = 5753100 := by
  norm_num

/-- Bookkeeping on Table 3: total minus the non-relativistic rows (planets,
    asteroids, solar oblateness) equals GE + LT `= 42.9779`. Park et al. print
    no uncertainty for this difference. -/
example :
    (5753100 - (50 - 53 + 2774176 - 209 - 12 + 908881 - 16 + 24814 + 2 + 1539899
      + 411 + 73227 + 4 + 1425 + 424 + 12 + 286) : ℤ) = 429779 := by
  norm_num

/-- The existing theorems are untouched by docstring-only repairs. -/
example := @mercuryGRPrecession_matches_measured
example := @newtonian_mercury_falsified

#check park2017_ppn_beta_minus_one
#check gr_ppn_beta_within_1sigma_park2017
#print axioms gr_ppn_beta_within_1sigma_park2017

end PhysProof
