/- @dashboard
id: gaussian
label: Gaussian Measures
phase: 1
difficulty: hard
blocks: refl_pos
blockedBy:
desc: Probability measures on infinite-dimensional spaces; basis for path integrals
relevance: The Euclidean path integral for Yang-Mills is formally a Gaussian measure perturbed by the interaction. Constructive QFT builds the Yang-Mills measure as a limit of Gaussians on finite-dimensional approximations.
diffRationale: Degenne's Brownian motion project has formalized Gaussian measures on Banach/Hilbert spaces in Lean4 but this is not yet in Mathlib.
ref: Glimm & Jaffe, Ch. 3
url: https://en.wikipedia.org/wiki/Gaussian_measure
links:
  - Gaussian measure (Wikipedia) | https://en.wikipedia.org/wiki/Gaussian_measure | wiki
-/

import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Probability.ProbabilityMassFunction.Basic

/-!
# Gaussian Measures on Hilbert Spaces

This file defines Gaussian measures on finite and infinite-dimensional
Hilbert spaces, which form the mathematical foundation for Euclidean
quantum field theory and the path integral formulation.

## Main definitions

* `PhysProof.GaussianMeasure` — Gaussian measure on a Hilbert space
* `PhysProof.GaussianMeasure.covariance` — covariance operator
* `PhysProof.CameronMartinSpace` — Cameron-Martin space
* `PhysProof.cameron_martin` — Cameron-Martin theorem

## Physics context

The Euclidean path integral ∫ e^{-S[φ]} Dφ is formally a Gaussian measure
(for the free part e^{-S₀}) perturbed by the interaction. Making this
rigorous requires Gaussian measures on infinite-dimensional function spaces.

## References

* Glimm & Jaffe, *Quantum Physics: A Functional Integral Point of View*, Ch. 3
* Bogachev, *Gaussian Measures*, AMS
-/

noncomputable section

namespace PhysProof

open MeasureTheory

/-- A Gaussian measure on a real Hilbert space H with mean m and
    covariance operator C.

    The covariance C must be a positive trace-class operator. In finite
    dimensions, this reduces to the multivariate normal distribution. -/
structure GaussianMeasure (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H] where
  /-- The mean vector -/
  mean : H
  /-- The covariance operator (positive, self-adjoint, trace-class) -/
  covariance : H →L[ℝ] H
  /-- Covariance is positive: ⟨x, Cx⟩ ≥ 0 for all x -/
  covariance_pos : ∀ x : H, 0 ≤ @inner ℝ H _ x (covariance x)
  /-- Covariance is self-adjoint -/
  covariance_symm : ∀ x y : H,
    @inner ℝ H _ x (covariance y) = @inner ℝ H _ (covariance x) y
  /-- The measure on H -/
  measure : Measure H
  /-- The measure is a probability measure -/
  isProbability : IsProbabilityMeasure measure
  /-- Characteristic function: E[e^{i⟨ξ,·⟩}] = e^{i⟨ξ,m⟩ - ½⟨ξ,Cξ⟩} -/
  charFunction : ∀ ξ : H,
    sorry -- ∫ e^{i⟨ξ,x⟩} dμ(x) = e^{i⟨ξ,m⟩ - ½⟨ξ,Cξ⟩}
    -- SORRY STATUS: Characteristic function of Gaussian measure
    -- DIFFICULTY: Hard
    -- STRATEGY: Define via finite-dimensional approximations and
    --   Kolmogorov extension theorem.
    -- REFERENCE: Bogachev, Gaussian Measures, Ch. 2

/-- The Cameron-Martin space of a Gaussian measure:
    the set of translations that preserve absolute continuity. -/
def CameronMartinSpace {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    (μ : GaussianMeasure H) : Set H :=
  Set.range μ.covariance

/-- Cameron-Martin theorem: translation by h ∈ H_CM gives an
    absolutely continuous measure with explicit Radon-Nikodym derivative.

    The translated measure μ(· + h) is absolutely continuous with respect
    to μ when h lies in the Cameron-Martin space. -/
theorem cameron_martin {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H]
    (μ : GaussianMeasure H) (h : H) (hh : h ∈ CameronMartinSpace μ) :
    μ.measure.map (· + h) ≪ μ.measure := by
  sorry
  -- SORRY STATUS: Cameron-Martin theorem
  -- DIFFICULTY: Very hard
  -- STRATEGY: Use Feldman-Hajek theorem for equivalence/singularity
  --   of translated Gaussian measures.
  -- REFERENCE: Bogachev, Gaussian Measures, Thm 2.6.1

end PhysProof
