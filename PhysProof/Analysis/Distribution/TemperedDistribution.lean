/- @dashboard
id: tempered_dist
label: Tempered Distributions
phase: 1
difficulty: hard
blocks: ovd
blockedBy: schwartz
desc: Continuous linear functionals on Schwartz space; includes Dirac delta
relevance: Quantum fields in the Wightman framework are operator-valued tempered distributions: maps from S(R^n) to operators on Hilbert space. The Wightman axioms require fields to be tempered so their Fourier transforms exist.
diffRationale: 4 sorrys (delta, ofFunction, deriv, fourierTransform). Doll's formalization provides Schwartz functions and tempered distributions in Lean4. However, the nuclear topology on S and completeness of S' needed for Wightman go beyond what has been formalized.
ref: Reed & Simon Vol. I, Ch. V
url: https://en.wikipedia.org/wiki/Distribution_(mathematics)
links:
  - Tempered distribution (Wikipedia) | https://en.wikipedia.org/wiki/Distribution_(mathematics)#Tempered_distributions | wiki
  - Distribution (Wikipedia) | https://en.wikipedia.org/wiki/Distribution_(mathematics) | wiki
  - Distribution (nLab) | https://ncatlab.org/nlab/show/distribution | nlab
  - Mathlib: SchwartzMap | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace/Basic.html | mathlib
  - Mathlib: NormedSpace.Dual | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Normed/Module/Dual.html | mathlib
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | book
  - Rudin, Functional Analysis | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Hormander, Analysis of Linear PDOs | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Fourier transform (Wikipedia) | https://en.wikipedia.org/wiki/Fourier_transform | wiki
---
# Tempered Distributions

A tempered distribution is a continuous linear functional on the Schwartz
space S(ℝⁿ). The space of tempered distributions S'(ℝⁿ) is the
topological dual of S(ℝⁿ).

## Main definitions

* `PhysProof.TemperedDistribution` -- S'(ℝⁿ), continuous linear functionals on S(ℝⁿ)
* `PhysProof.TemperedDistributionC` -- S'(ℝⁿ, ℂ), complex-valued tempered distributions
* `PhysProof.TemperedDistribution.delta` -- the Dirac delta distribution
* `PhysProof.TemperedDistribution.ofFunction` -- regular distributions from
  polynomially bounded functions
* `PhysProof.TemperedDistribution.deriv` -- distributional derivative
* `PhysProof.TemperedDistribution.fourierTransform` -- Fourier transform on S'

## Connection to Yang-Mills

Temperedness is essential for the spectral condition (Wightman axiom W4):
the Fourier transform of the Wightman functions must have support in the
forward light cone. This support condition constrains the energy-momentum
spectrum, and the mass gap is precisely the infimum of the support above
the vacuum energy.

## Physics context

Quantum fields in the Wightman axioms are operator-valued tempered
distributions: for each test function f in S(ℝ⁴), the quantum field
phi(f) is an (unbounded) operator on Hilbert space. The temperedness
ensures that Fourier transforms exist, which is needed for the
spectral condition (positive energy).

## References

* [Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Ch. V](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
* [Rudin, *Functional Analysis*, Ch. 6-7](https://doi.org/10.1007/978-3-642-61497-2)
* [Hormander, *The Analysis of Linear Partial Differential Operators I*](https://doi.org/10.1007/978-3-642-61497-2)
-/

import PhysProof.Analysis.Distribution.SchwartzSpace
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Analysis.Normed.Module.Dual

noncomputable section

namespace PhysProof

/-- A tempered distribution on ℝⁿ is a continuous linear functional
    on the Schwartz space S(ℝⁿ).

    S'(ℝⁿ) = { T : S(ℝⁿ) → ℝ | T is continuous and linear } -/
abbrev TemperedDistribution (n : ℕ) : Type :=
  SchwartzSpace n →L[ℝ] ℝ

/-- Complex-valued tempered distributions. -/
abbrev TemperedDistributionC (n : ℕ) : Type :=
  SchwartzSpace n →L[ℝ] ℂ

namespace TemperedDistribution

variable {n : ℕ}

/-- The Dirac delta distribution at x₀: δ_{x₀}(f) = f(x₀). -/
def delta (x₀ : EuclideanSpace ℝ (Fin n)) : TemperedDistribution n := by
  sorry
  -- SORRY STATUS: Dirac delta as continuous linear functional on S(ℝⁿ)
  -- DIFFICULTY: Medium
  -- STRATEGY: Point evaluation is continuous on Schwartz space because
  --   Schwartz seminorms control pointwise values.
  -- REFERENCE: Rudin, Functional Analysis, Ch. 7
  --   https://doi.org/10.1007/978-3-642-61497-2

/-- Every locally integrable function f defines a tempered distribution
    T_f(φ) = ∫ f(x) φ(x) dx, provided f has at most polynomial growth. -/
def ofFunction (f : EuclideanSpace ℝ (Fin n) → ℝ)
    (hgrowth : ∃ (C : ℝ) (N : ℕ), ∀ x, ‖f x‖ ≤ C * (1 + ‖x‖) ^ N) :
    TemperedDistribution n := by
  sorry
  -- SORRY STATUS: Regular tempered distribution from a function
  -- DIFFICULTY: Medium
  -- STRATEGY: The integral ∫ f·φ converges because φ decreases faster than
  --   any polynomial while f grows at most polynomially.
  -- REFERENCE: Reed & Simon Vol. I, Thm V.10
  --   https://doi.org/10.1016/B978-0-12-585001-8.X5001-6

/-- The derivative of a tempered distribution: (∂T/∂xᵢ)(φ) = -T(∂φ/∂xᵢ). -/
def deriv (T : TemperedDistribution n) (i : Fin n) : TemperedDistribution n := by
  sorry
  -- SORRY STATUS: Distributional derivative
  -- DIFFICULTY: Medium
  -- STRATEGY: Differentiation is continuous on Schwartz space, so the
  --   transpose map is well-defined on S'.
  -- REFERENCE: Rudin, Functional Analysis, Thm 6.27
  --   https://doi.org/10.1007/978-3-642-61497-2

/-- The Fourier transform of a tempered distribution.
    Defined by duality: (FT)(φ) = T(Fφ). -/
def fourierTransform (T : TemperedDistribution n) : TemperedDistribution n := by
  sorry
  -- SORRY STATUS: Fourier transform on S'
  -- DIFFICULTY: Hard
  -- STRATEGY: Fourier transform is an automorphism of S(ℝⁿ), so its
  --   transpose is an automorphism of S'(ℝⁿ).
  -- REFERENCE: Reed & Simon Vol. I, Thm IX.2
  --   https://doi.org/10.1016/B978-0-12-585001-8.X5001-6

end TemperedDistribution

end PhysProof
