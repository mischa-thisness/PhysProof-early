/- @dashboard
id: schwartz
label: Schwartz Space
phase: 1
difficulty: medium
blocks: tempered_dist
blockedBy:
desc: Rapidly decreasing smooth functions; natural domain for Fourier transforms
relevance: Schwartz space S(R^n) is the test function space for tempered distributions. Quantum fields in the Wightman axioms are operator-valued tempered distributions taking Schwartz functions as inputs.
diffRationale: 0 sorrys. Mathlib ALREADY HAS SchwartzSpace with seminorms and locally convex topology. This file provides thin type aliases and density results on existing foundations.
ref: Rudin, Functional Analysis Ch. 7
url: https://en.wikipedia.org/wiki/Schwartz_space
links:
  - Schwartz space (Wikipedia) | https://en.wikipedia.org/wiki/Schwartz_space | wiki
  - Schwartz space (nLab) | https://ncatlab.org/nlab/show/Schwartz+space | nlab
  - Mathlib: SchwartzMap | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace/Basic.html | mathlib
  - Mathlib: SchwartzMap.Deriv | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace/Deriv.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | book
  - Hormander, Analysis of Linear PDOs | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Rudin, Functional Analysis | https://doi.org/10.1007/978-3-642-61497-2 | book
  - Distribution (mathematics) (Wikipedia) | https://en.wikipedia.org/wiki/Distribution_(mathematics) | wiki
---
# Schwartz Space Utilities for Physics

This file provides convenience definitions around Mathlib's `SchwartzMap`
for use in quantum field theory. The key definition is `SchwartzSpace n`
for the Schwartz space on ℝⁿ, and `SchwartzSpaceC` for complex-valued
Schwartz functions needed in the Wightman axioms.

## Main definitions

* `PhysProof.SchwartzSpace` -- S(ℝⁿ) as a type alias for `SchwartzMap`
* `PhysProof.SchwartzSpaceC` -- S(ℝⁿ, ℂ), complex-valued Schwartz functions
* `PhysProof.schwartzSpace_denseRange_toLp` -- Schwartz functions are dense in Lp

## Connection to Yang-Mills

The Schwartz space is the first link in the chain:
  S(ℝ⁴) --> tempered distributions S'(ℝ⁴) --> operator-valued distributions
  --> Wightman axioms --> Yang-Mills existence and mass gap.
Every quantum field in the Wightman framework is tested against Schwartz
functions, making S(ℝ⁴) the universal test function space for QFT.

## References

* [Rudin, *Functional Analysis*, Ch. 7](https://doi.org/10.1007/978-3-642-61497-2)
* [Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Ch. V](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
* [Hormander, *The Analysis of Linear Partial Differential Operators I*](https://doi.org/10.1007/978-3-642-61497-2)
-/

import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv
import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Basic

noncomputable section

namespace PhysProof

/-- The Schwartz space S(ℝⁿ) of rapidly decreasing smooth functions.
    This is a type alias for Mathlib's `SchwartzMap`. -/
abbrev SchwartzSpace (n : ℕ) : Type :=
  SchwartzMap (EuclideanSpace ℝ (Fin n)) ℝ

/-- The complex-valued Schwartz space S(ℝⁿ, ℂ). -/
abbrev SchwartzSpaceC (n : ℕ) : Type :=
  SchwartzMap (EuclideanSpace ℝ (Fin n)) ℂ

/-- Schwartz functions on ℝⁿ form a topological space. -/
instance (n : ℕ) : TopologicalSpace (SchwartzSpace n) :=
  inferInstance

/-- Schwartz functions on ℝⁿ form an add comm group. -/
instance (n : ℕ) : AddCommGroup (SchwartzSpace n) :=
  inferInstance

/-- Schwartz functions on ℝⁿ form a module over ℝ. -/
instance (n : ℕ) : Module ℝ (SchwartzSpace n) :=
  inferInstance

/-- Schwartz functions are dense in Lp(ℝⁿ) for 1 ≤ p < ∞.
    In particular, this covers L²(ℝⁿ) (p = 2), which is fundamental
    for defining tempered distributions as the dual of Schwartz space. -/
theorem schwartzSpace_denseRange_toLp (n : ℕ)
    {p : ENNReal} (hp : p ≠ ⊤) [Fact (1 ≤ p)] :
    DenseRange (SchwartzMap.toLpCLM ℝ ℝ p
      (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin n)))) :=
  SchwartzMap.denseRange_toLpCLM hp

end PhysProof
