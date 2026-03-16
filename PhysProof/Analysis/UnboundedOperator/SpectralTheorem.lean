/- @dashboard
id: spectral_thm
label: Spectral Theorem
phase: 1
difficulty: very-hard
blocks: stones_thm, mass_gap_def
blockedBy: spectral_measure
milestone: true
desc: T = ∫ λ dE(λ) — the spectral theorem for unbounded self-adjoint operators
relevance: THE central theorem. Without it, the mass gap of the Yang-Mills Hamiltonian cannot be rigorously defined. Every physical observable's measurement theory rests on this theorem.
diffRationale: The spectral theorem for unbounded self-adjoint operators is a ~1000-line proof in textbooks. Strategy: bounded transform B = T(I+T²)^{-1/2}, apply Mathlib's CFC for bounded operators, lift back. No existing formalization in any proof assistant. 2 open sorrys remain (spectral_theorem, functionalCalculus_comp).
ref: Reed & Simon Vol. I, Thm VIII.4
url: https://en.wikipedia.org/wiki/Spectral_theorem
links:
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
  - Mathlib: ContinuousFunctionalCalculus | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/ContinuousFunction/FunctionalCalculus.html | mathlib
  - Mathlib: Analysis.InnerProductSpace.Spectrum | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html | mathlib
  - nLab: spectral theorem | https://ncatlab.org/nlab/show/spectral+theorem | edu
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# The Spectral Theorem for Unbounded Self-Adjoint Operators

This file states the spectral theorem for unbounded self-adjoint operators
on a Hilbert space: every self-adjoint operator is unitarily equivalent
to a multiplication operator, or equivalently, admits a unique
projection-valued measure giving its spectral decomposition T = ∫ λ dE(λ).

## Main results

* `spectral_theorem` — existence and uniqueness of the spectral measure.
* `borelFunctionalCalculus` — the Borel functional calculus
  f(T) = ∫ f(λ) dE(λ) for measurable functions f.
* `functionalCalculus_comp` — the functional calculus preserves
  multiplication: (fg)(T) = f(T)g(T) on appropriate domains.
* `functionalCalculus_polynomial` — polynomial functional calculus
  agrees with algebraic composition (placeholder).

## Strategy

The proof strategy is via the **bounded transform**: given an unbounded
self-adjoint operator T, the operator B = T(I + T^2)^{-1/2} is a bounded
self-adjoint operator with ‖B‖ ≤ 1. One applies Mathlib's existing
spectral theory for bounded self-adjoint operators to B, then lifts
the spectral measure back to T via the inverse of the bounded transform.

1. Define B = T(I + T^2)^{-1/2}, show B is bounded self-adjoint with ‖B‖ ≤ 1
2. Apply Mathlib's spectral theory for bounded self-adjoint operators to B
3. The spectral measure of B is supported on [-1, 1]
4. The map t ↦ t/sqrt(1-t^2) maps [-1,1]\{±1} -> ℝ bijectively
5. Push forward E_B through this map to get E_T
6. Verify T = ∫ λ dE_T(λ)
7. Prove uniqueness via Stone-Weierstrass

## Connection to Yang-Mills

The spectral theorem is the mathematical foundation for defining the mass gap.
It lets us decompose the Hamiltonian's spectrum and ask whether
σ(H) = {0} ∪ [Δ, ∞) for some Δ > 0. Without it, the Yang-Mills mass gap
problem statement is not even well-defined. The Borel functional calculus
further enables defining e^{-iHt} (time evolution) and e^{-βH} (partition
function), both essential for constructive QFT approaches.

## References

* [Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Thm VIII.4](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
* [Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Thm 5.9](https://doi.org/10.1007/978-94-007-4753-1)
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Analysis.SpectralTheory.PVMBridge

noncomputable section

namespace PhysProof

open MeasureTheory Set

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **The Spectral Theorem for Unbounded Self-Adjoint Operators.**

For every self-adjoint operator T on a Hilbert space H, there exists a
unique projection-valued measure E on (ℝ, Borel(ℝ)) such that:

  T = ∫ λ dE(λ)

Specifically:
- D(T) = {x ∈ H | ∫ λ² d⟨x, E(λ)x⟩ < ∞}
- ⟨Tx, y⟩ = ∫ λ d⟨x, E(λ)y⟩ for all x ∈ D(T), y ∈ H
- The support of E is the spectrum of T
- E is unique: if E' is another PVM with T = ∫ λ dE'(λ), then E = E'

This is one of the foundational theorems of functional analysis and
quantum mechanics. In quantum mechanics, E gives the probability
distribution of measurement outcomes for the observable T. -/
theorem spectral_theorem (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    ∃! (E : SpectralMeasure T hsa), True := by
  sorry
  -- SORRY STATUS: The spectral theorem -- hardest proof in Phase 1
  -- DIFFICULTY: very-hard (estimated 1000-2000 lines when fully formalized)
  -- STRATEGY: Bounded transform approach:
  --   1. Define B = T(I + T^2)^{-1/2}, show B is bounded self-adjoint with ‖B‖ ≤ 1
  --   2. Apply Mathlib's spectral theory for bounded self-adjoint operators to B
  --   3. The spectral measure of B is supported on [-1, 1]
  --   4. The map t ↦ t/sqrt(1-t^2) maps [-1,1]\{±1} -> ℝ bijectively
  --   5. Push forward E_B through this map to get E_T
  --   6. Verify T = ∫ λ dE_T(λ)
  --   7. Prove uniqueness via Stone-Weierstrass
  -- REFERENCE: Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Theorem 5.9
  --   (https://doi.org/10.1007/978-94-007-4753-1)
  -- DEPENDENCIES: Mathlib bounded spectral theory (CFC), SpectralMeasure.lean, PVMBridge.lean
  -- ESTIMATED EFFORT: 4-8 weeks for experienced Lean4 developer

/-- **Borel Functional Calculus for Unbounded Self-Adjoint Operators.**

Given a self-adjoint operator T with spectral measure E, and a Borel
measurable function f : ℝ → ℂ, define f(T) = ∫ f(λ) dE(λ).

- If f is bounded, f(T) is a bounded operator.
- If f is unbounded, f(T) is an unbounded operator with domain
  D(f(T)) = {x | ∫ |f(λ)|² d⟨x, E(λ)x⟩ < ∞}. -/
def borelFunctionalCalculus (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (f : ℝ → ℂ) : UnboundedOperator H :=
  E.pvm.integralUnbounded f

/-- The functional calculus preserves multiplication: (fg)(T) and f(T)g(T)
agree on the intersection of their domains.

More precisely, if x lies in the domain of g(T), and g(T)x lies in
the domain of f(T), and x lies in the domain of (fg)(T), then
(fg)(T)x = f(T)(g(T)x).

This is the statement that the Borel functional calculus is a
*-homomorphism on appropriate domains. -/
theorem functionalCalculus_comp (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (f g : ℝ → ℂ) :
    ∀ (x : H)
      (hxg : x ∈ (borelFunctionalCalculus T hsa E g).domain)
      (hgxf : (borelFunctionalCalculus T hsa E g).toFun
        ⟨x, hxg⟩ ∈ (borelFunctionalCalculus T hsa E f).domain)
      (hxfg : x ∈ (borelFunctionalCalculus T hsa E (f * g)).domain),
      (borelFunctionalCalculus T hsa E (f * g)).toFun ⟨x, hxfg⟩ =
      (borelFunctionalCalculus T hsa E f).toFun
        ⟨(borelFunctionalCalculus T hsa E g).toFun ⟨x, hxg⟩, hgxf⟩ := by
  sorry
  -- SORRY STATUS: Multiplicativity of functional calculus
  -- DIFFICULTY: hard
  -- STRATEGY: Use the multiplicativity of the PVM: E(S ∩ T) = E(S)E(T)
  --   to show ∫ fg dE = (∫ f dE)(∫ g dE) on the common domain.
  --   Reduce to simple functions, where multiplicativity is immediate from
  --   E(S)E(T) = E(S ∩ T), then pass to limits.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.5 (https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)

/-- For polynomial p, p(T) defined via functional calculus agrees with
the algebraic definition on D(Tⁿ) where n = deg(p). -/
theorem functionalCalculus_polynomial (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) : True := by
  trivial
  -- TODO: State properly: for polynomial p, p(T) via functional calculus agrees
  -- with the algebraic definition on D(T^n) where n = deg(p).
  -- Currently True placeholder; needs a real statement with Polynomial ℝ.
  -- DIFFICULTY: Medium
  -- STRATEGY: By induction on degree, using T = ∫ λ dE(λ) and multiplicativity.

end PhysProof
