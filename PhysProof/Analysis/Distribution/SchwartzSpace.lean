/- @dashboard
id: schwartz
label: Schwartz Space
phase: 1
difficulty: medium
blocks: tempered_dist
blockedBy:
desc: Rapidly decreasing smooth functions; natural domain for Fourier transforms
relevance: Schwartz space S(R^n) is the test function space for tempered distributions. Quantum fields in the Wightman axioms are operator-valued tempered distributions taking Schwartz functions as inputs.
diffRationale: Mathlib ALREADY HAS SchwartzSpace with seminorms and locally convex topology. Primarily integration work on existing foundations.
ref: Rudin, Functional Analysis Ch. 7
url: https://en.wikipedia.org/wiki/Schwartz_space
links:
  - Mathlib: SchwartzSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace.html | mathlib
-/

import Mathlib.Analysis.Distribution.SchwartzSpace.Deriv
import Mathlib.Analysis.InnerProductSpace.Basic

/-!
# Schwartz Space Utilities for Physics

This file provides convenience definitions around Mathlib's `SchwartzMap`
for use in quantum field theory. The key definition is `SchwartzSpace n`
for the Schwartz space on ℝⁿ, and `SchwartzSpace4` for the physically
relevant 4-dimensional case used in the Wightman axioms.

## Main definitions

* `PhysProof.SchwartzSpace` — S(ℝⁿ) as a type alias
* `PhysProof.SchwartzSpace4` — S(ℝ⁴), the test function space for QFT
* `PhysProof.SchwartzSpaceC` — S(ℝⁿ, ℂ), complex-valued Schwartz functions

## References

* Rudin, *Functional Analysis*, Ch. 7
* Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Ch. V
-/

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

/-- The Schwartz space is dense in L²(ℝⁿ).
    This is fundamental for defining tempered distributions as the dual. -/
theorem schwartzSpace_dense_in_L2 (n : ℕ) :
    Dense (Set.range (fun (f : SchwartzSpace n) => (f : EuclideanSpace ℝ (Fin n) → ℝ))) := by
  sorry
  -- SORRY STATUS: Schwartz functions are dense in L²
  -- DIFFICULTY: Medium
  -- STRATEGY: Use that C_c^∞ ⊂ S(ℝⁿ) ⊂ L² and C_c^∞ is dense in L².
  -- REFERENCE: Reed & Simon Vol. I, Thm V.13

end PhysProof
