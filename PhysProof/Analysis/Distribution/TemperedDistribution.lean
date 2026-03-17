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
-/

import PhysProof.Analysis.Distribution.SchwartzSpace
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Analysis.Normed.Module.Dual
import Mathlib.Analysis.Distribution.SchwartzSpace.Fourier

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

/-- The Dirac delta distribution at x₀: δ_{x₀}(f) = f(x₀).

Point evaluation is continuous on Schwartz space because Schwartz seminorms
control pointwise values: ‖f(x)‖ ≤ seminorm 0 0 f for all x. -/
def delta (x₀ : EuclideanSpace ℝ (Fin n)) : TemperedDistribution n :=
  (BoundedContinuousFunction.evalCLM ℝ x₀).comp
    (SchwartzMap.toBoundedContinuousFunctionCLM ℝ _ _)

/-- Every locally integrable function f defines a tempered distribution
    T_f(φ) = ∫ f(x) φ(x) dx, provided f has at most polynomial growth.

The integral converges because φ ∈ S(ℝⁿ) decreases faster than any
polynomial while f grows at most polynomially. Continuity follows from
seminorm estimates on S(ℝⁿ). -/
private lemma ofFunction_integrable
    {f : EuclideanSpace ℝ (Fin n) → ℝ}
    (hgrowth : ∃ (C : ℝ) (N : ℕ), ∀ x, ‖f x‖ ≤ C * (1 + ‖x‖) ^ N)
    (φ : SchwartzSpace n) :
    MeasureTheory.Integrable (fun x => f x * φ x) := by
  sorry
  -- The product is integrable because φ ∈ S(ℝⁿ) decays faster than any
  -- polynomial, while ‖f‖ grows at most polynomially. Specifically:
  -- |f(x) φ(x)| ≤ C(1+‖x‖)^N |φ(x)| and ‖x‖^k |φ(x)| is integrable
  -- for all k (SchwartzMap.integrable_pow_mul).

def ofFunction (f : EuclideanSpace ℝ (Fin n) → ℝ)
    (hgrowth : ∃ (C : ℝ) (N : ℕ), ∀ x, ‖f x‖ ≤ C * (1 + ‖x‖) ^ N) :
    TemperedDistribution n :=
  SchwartzMap.mkCLMtoNormedSpace
    (fun φ => ∫ x, f x * φ x)
    (fun φ ψ => by
      simp only [SchwartzMap.add_apply, mul_add]
      exact MeasureTheory.integral_add
        (ofFunction_integrable hgrowth φ) (ofFunction_integrable hgrowth ψ))
    (fun a φ => by
      simp only [SchwartzMap.smul_apply, smul_eq_mul, RingHom.id_apply]
      rw [show (fun x => f x * (a * φ x)) = (fun x => a * (f x * φ x)) from by
        ext x; ring]
      exact MeasureTheory.integral_const_mul a _)
    (sorry)
  -- SORRY STATUS: Regular tempered distribution from polynomially bounded function
  -- DIFFICULTY: Medium — remaining sorry is the continuity bound
  -- STRATEGY: Need ∃ s C, 0 ≤ C ∧ ∀ φ, ‖∫ f φ‖ ≤ C * s.sup seminorm φ.
  --   Uses |∫ f φ| ≤ C₀ * 2^k * seminorm(k,0) φ * ∫(1+‖x‖)^(N-k) dx
  --   with k = N + integrablePower(volume). Follows integralCLM's pattern
  --   (Basic.lean:1110-1124) but with an extra (1+‖x‖)^N factor from f.
  -- REFERENCE: Reed & Simon Vol. I, Thm V.10
  --   https://doi.org/10.1016/B978-0-12-585001-8.X5001-6

/-- The derivative of a tempered distribution: (∂T/∂xᵢ)(φ) = -T(∂φ/∂xᵢ).

Differentiation in the i-th coordinate direction is a continuous linear map
on Schwartz space (Mathlib's `lineDerivOpCLM`), so the distributional derivative
is defined by precomposition with its negation. -/
def deriv (T : TemperedDistribution n) (i : Fin n) : TemperedDistribution n :=
  T.comp (-(LineDeriv.lineDerivOpCLM ℝ (SchwartzSpace n)
    (EuclideanSpace.single i (1 : ℝ))))

/-- The Fourier transform of a tempered distribution.
    Defined by duality: (FT)(φ) = T(Fφ). -/
def fourierTransform (T : TemperedDistribution n) : TemperedDistribution n := by
  sorry
  -- SORRY STATUS: Fourier transform on real-valued S'(ℝⁿ)
  -- DIFFICULTY: Hard
  -- STRATEGY: The standard complex Fourier transform maps 𝓢(ℝⁿ,ℂ) → 𝓢(ℝⁿ,ℂ)
  --   (Mathlib's SchwartzMap.fourierTransformCLM), but does NOT map
  --   𝓢(ℝⁿ,ℝ) → 𝓢(ℝⁿ,ℝ) since e^{-2πi⟨x,ξ⟩} is complex-valued.
  --   The type `TemperedDistribution n = 𝓢(ℝⁿ,ℝ) →L[ℝ] ℝ` should be
  --   upgraded to `TemperedDistributionC n = 𝓢(ℝⁿ,ℂ) →L[ℂ] ℂ` or similar
  --   for a proper Fourier transform. This requires refactoring the type.
  --   Mathlib already has `TemperedDistribution.instFourierTransform` for
  --   the complex case `𝓢'(E, F) = 𝓢(E,ℂ) →Lₚₜ[ℂ] F`.
  -- REFERENCE: Reed & Simon Vol. I, Thm IX.2
  --   https://doi.org/10.1016/B978-0-12-585001-8.X5001-6

end TemperedDistribution

end PhysProof
