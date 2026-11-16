import PhysProof.Analysis.Measure.GaussianCylindrical
import PhysProof.Analysis.Measure.RapidDecreaseNuclear
import PhysProof.Util.AssertPureKernel

/-!
# Discrete white noise on the dual of the rapidly decreasing sequences

Two session-1061 modules were written side by side and could not import each other:
`GaussianCylindrical` proves the Gaussian Minlos theorem on any separable countably-Hilbert
nuclear space (`CylindricalMeasure.minlos_gaussian`, uniqueness `minlos_gaussian_unique`), and
`RapidDecreaseNuclear` makes the rapidly decreasing sequence space `s` the tree's first
infinite-dimensional `IsHilbertNuclear` instance and proves the three hypotheses that theorem
needs for the `ℓ²` covariance `ell2Cov f g = ∑ₙ fₙ gₙ`. This module applies one to the other.

## What is proved

There is exactly one probability measure `ν` on `WeakDual ℝ s` (cylinder σ-algebra) whose
finite-dimensional marginals are the centred Gaussians with covariance `ell2Cov`; its
characteristic functional is `∫ exp (i ω(f)) dν(ω) = exp (-(∑ₙ fₙ²)/2)`. In coordinates this is
a sequence of independent standard Gaussians, discrete white noise, realised as a random
continuous linear functional on `s`.

## What is not proved

* Nothing here concerns Schwartz space or a free field: the identification `𝒮(ℝ) ≅ s` through
  Hermite functions is not in the tree, so this is not yet continuum white noise on `𝒮'(ℝ)`.
* The σ-algebra is the cylinder σ-algebra of the weak dual, not a Borel σ-algebra, and the dual
  is not identified with the slowly increasing sequences.
* Uniqueness is among centred Gaussian extensions of the cylindrical measure (see
  `minlos_gaussian_unique` for the exact scope).

Integrator composition, session 1061 (Claude Code loop integrator).
-/

noncomputable section

namespace PhysProof.RapidDecreaseWhiteNoise

open MeasureTheory Complex CylindricalMeasure

/-- **Discrete white noise exists on `s'`.** A probability measure on the weak dual of the
rapidly decreasing sequences with the centred Gaussian marginals of covariance `ell2Cov` and
characteristic functional `exp (-(ell2Cov f f)/2)`. -/
theorem whiteNoise_exists :
    ∃ ν : Measure (WeakDual ℝ RapidDecrease), IsProbabilityMeasure ν ∧
      Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg) ∧
      ∀ f, charFunctional ν f = exp (-((ell2Cov f f : ℝ) : ℂ) / 2) :=
  minlos_gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg continuous_ell2Cov_self

/-- **Discrete white noise on `s'` is unique** among probability measures extending the centred
Gaussian cylindrical measure of covariance `ell2Cov`. -/
theorem whiteNoise_unique :
    ∃! ν : Measure (WeakDual ℝ RapidDecrease), IsProbabilityMeasure ν ∧
      Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg) :=
  minlos_gaussian_unique ell2Cov ell2Cov_symm ell2Cov_nonneg continuous_ell2Cov_self

#check @whiteNoise_exists
#check @whiteNoise_unique

end PhysProof.RapidDecreaseWhiteNoise

namespace PhysProof.RapidDecreaseWhiteNoise
assert_pure_kernel whiteNoise_exists
assert_pure_kernel whiteNoise_unique
end PhysProof.RapidDecreaseWhiteNoise
