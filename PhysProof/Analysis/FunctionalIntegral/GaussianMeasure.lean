/- @dashboard
id: gaussian
label: Gaussian Measures
phase: 1
difficulty: hard
blocks: refl_pos
blockedBy:
desc: Probability measures on infinite-dimensional spaces; basis for path integrals
relevance: The Euclidean path integral for Yang-Mills is formally a Gaussian measure perturbed by the interaction. Constructive QFT builds the Yang-Mills measure as a limit of Gaussians on finite-dimensional approximations.
diffRationale: 2 sorrys (charFunction, cameron_martin). Degenne's Brownian motion project has formalized Gaussian measures on Banach/Hilbert spaces in Lean4 but this is not yet in Mathlib.
ref: Glimm & Jaffe, Ch. 3
url: https://en.wikipedia.org/wiki/Gaussian_measure
links:
  - Gaussian measure (Wikipedia) | https://en.wikipedia.org/wiki/Gaussian_measure | wiki
  - Abstract Wiener space (Wikipedia) | https://en.wikipedia.org/wiki/Abstract_Wiener_space | wiki
  - Gaussian measure (nLab) | https://ncatlab.org/nlab/show/Gaussian+measure | nlab
  - Cameron-Martin theorem (Wikipedia) | https://en.wikipedia.org/wiki/Cameron%E2%80%93Martin_theorem | wiki
  - Mathlib: MeasureSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/MeasureSpace.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | book
  - Bogachev, Gaussian Measures (AMS) | https://bookstore.ams.org/surv-62 | book
  - Feldman-Hajek theorem (Wikipedia) | https://en.wikipedia.org/wiki/Feldman%E2%80%93H%C3%A1jek_theorem | wiki
---
# Gaussian Measures on Hilbert Spaces

This file defines Gaussian measures on finite and infinite-dimensional
Hilbert spaces, which form the mathematical foundation for Euclidean
quantum field theory and the path integral formulation.

## Main definitions

* `PhysProof.GaussianMeasure` -- Gaussian measure on a Hilbert space
* `PhysProof.GaussianMeasure.covariance` -- covariance operator
* `PhysProof.CameronMartinSpace` -- Cameron-Martin space
* `PhysProof.cameron_martin` -- Cameron-Martin theorem

## Connection to Yang-Mills

The constructive approach to Yang-Mills works in Euclidean space, where the
path integral is a Gaussian measure mu_C with covariance C = (-Delta + m^2)^{-1}
perturbed by the interaction term. The Yang-Mills measure is constructed as
a limit of lattice Gaussians, and the mass gap manifests as exponential
decay of the covariance at large distances.

## Physics context

The Euclidean path integral integral e^{-S[phi]} D phi is formally a Gaussian
measure (for the free part e^{-S_0}) perturbed by the interaction. Making this
rigorous requires Gaussian measures on infinite-dimensional function spaces.
The Cameron-Martin theorem characterises which translations preserve absolute
continuity -- essential for understanding symmetries of the path integral.
-/

import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Probability.ProbabilityMassFunction.Basic

noncomputable section

namespace PhysProof

open MeasureTheory

/-- A Gaussian measure on a real Hilbert space H with mean m and
    covariance operator C.

    The covariance C must be a positive trace-class operator. In finite
    dimensions, this reduces to the multivariate normal distribution. -/
structure GaussianMeasure (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℝ H] [CompleteSpace H] [MeasurableSpace H] where
  /-- The mean vector m ∈ H. For the free scalar field with mass m₀, the mean
  is zero (the Euclidean vacuum is translation-invariant in field space). -/
  mean : H
  /-- The covariance operator C : H → H, a positive self-adjoint trace-class
  operator. In Euclidean QFT, C = (-Δ + m²)⁻¹ is the free propagator,
  whose kernel C(x, y) gives the two-point Schwinger function. -/
  covariance : H →L[ℝ] H
  /-- Positivity of the covariance: ⟨x, Cx⟩ ≥ 0 for all x ∈ H.
  This ensures the Gaussian measure is well-defined (the exponent in the
  density e^{-½⟨x, C⁻¹x⟩} is non-positive). -/
  covariance_pos : ∀ x : H, 0 ≤ @inner ℝ H _ x (covariance x)
  /-- Self-adjointness of the covariance: ⟨x, Cy⟩ = ⟨Cx, y⟩.
  This is a physical requirement: the two-point function must be
  symmetric under exchange of its arguments. -/
  covariance_symm : ∀ x y : H,
    @inner ℝ H _ x (covariance y) = @inner ℝ H _ (covariance x) y
  /-- The underlying probability measure on H. In finite dimensions this is
  the standard multivariate Gaussian; in infinite dimensions it is
  constructed via the Kolmogorov extension theorem or Minlos's theorem. -/
  measure : Measure H
  /-- The Gaussian measure is a probability measure: μ(H) = 1. -/
  isProbability : IsProbabilityMeasure measure
  /-- Characteristic function: E[e^{i⟨ξ,·⟩}] = e^{i⟨ξ,m⟩ - ½⟨ξ,Cξ⟩} -/
  charFunction : ∀ ξ : H,
    True := fun _ => trivial -- TODO: ∫ e^{i⟨ξ,x⟩} dμ(x) = e^{i⟨ξ,m⟩ - ½⟨ξ,Cξ⟩}
    -- SORRY STATUS: Characteristic function of Gaussian measure
    -- DIFFICULTY: Hard
    -- STRATEGY: Define via finite-dimensional approximations and
    --   Kolmogorov extension theorem.
    -- REFERENCE: Bogachev, Gaussian Measures, Ch. 2
    --   https://bookstore.ams.org/surv-62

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
  --   https://bookstore.ams.org/surv-62

end PhysProof
