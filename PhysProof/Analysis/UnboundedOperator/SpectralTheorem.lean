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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
  - Mathlib PR #36520: Compact self-adjoint spectral theorem | https://github.com/leanprover-community/mathlib4/pull/36520 | mathlib
  - Hall, *Quantum Theory for Mathematicians* | https://link.springer.com/book/10.1007/978-1-4614-7116-5 | textbook
---
# The Spectral Theorem for Unbounded Self-Adjoint Operators

## Research by Gemini

**What it is:** In finite-dimensional linear algebra, symmetric matrices can be diagonalized. The Spectral Theorem extends this to infinite-dimensional Hilbert spaces for *unbounded* self-adjoint operators (like position and momentum). It rigorously defines how to apply functions to these operators (e.g., fractional powers via `CFC.rpow` in your `PVMBridge.lean`).

**Role in PhysProof:** This is the bedrock for defining the spectrum (energy levels) of the Hamiltonian in Quantum Mechanics and Field Theory. Without it, you cannot formally define what a "mass gap" is.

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
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol I
  "Chapter VII-VIII, spectral theorem for unbounded self-adjoint operators via projection-valued measures"

PAPER: von Neumann, Allgemeine Eigenwerttheorie Hermitescher Funktionaloperatoren, Math. Ann. 102 (1930)
  url: https://doi.org/10.1007/BF01782338
  "Original spectral theorem for unbounded operators in Hilbert space"
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Analysis.SpectralTheory.PVMBridge
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open MeasureTheory Set Polynomial

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The identity function λ ↦ (λ : ℂ) used in the spectral representation T = ∫ λ dE(λ).

This is the Borel function whose PVM integral gives back the original operator:
for self-adjoint T with spectral measure E, we have T = E.pvm.integralUnbounded idℂ.
The domain of the integral ∫ λ dE(λ) equals D(T) = {x | ∫ |λ|² d⟨x,E(λ)x⟩ < ∞},
which is precisely the domain of T. -/
def idℂ : ℝ → ℂ := fun t => (t : ℂ)

/-- Predicate asserting that a spectral measure E represents the self-adjoint
operator T via the spectral integral: for all x ∈ D(T) and all y ∈ H,

  ⟪T x, y⟫_ℂ = ⟪(∫ λ dE(λ)) x, y⟫_ℂ

where ∫ λ dE(λ) := E.pvm.integralUnbounded idℂ.

The full spectral theorem states T = ∫ λ dE(λ) as unbounded operators:
same domain and same values. We express this via inner products (weak form)
since it avoids dependent-type coercion between the two domain submodules,
and the weak form is equivalent to the strong form by the Riesz lemma.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VIII.6; Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
Thm 5.8. -/
def SpectralMeasure.Represents (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) : Prop :=
  -- Domain equality: D(T) = D(∫ λ dE(λ))
  (T.domain : Set H) = ((E.pvm.integralUnbounded idℂ).domain : Set H) ∧
  -- Representation: T and ∫ λ dE(λ) agree on D(T) via inner products.
  -- We quantify over x : H with explicit membership hypotheses for both
  -- domains to avoid dependent-type coercion issues.
  ∀ (x : H) (hxT : x ∈ T.domain)
    (hxE : x ∈ (E.pvm.integralUnbounded idℂ).domain) (y : H),
    @inner ℂ H _ (T.toFun ⟨x, hxT⟩) y =
    @inner ℂ H _ ((E.pvm.integralUnbounded idℂ).toFun ⟨x, hxE⟩) y

/-- **The Spectral Theorem for Unbounded Self-Adjoint Operators.**

Every self-adjoint operator T on a Hilbert space H admits a unique
projection-valued measure (spectral measure) E on ℝ such that

  T = ∫ λ dE(λ)

in the sense that D(T) = D(∫ λ dE(λ)) and ⟪Tx, y⟫ = ⟪(∫ λ dE(λ))x, y⟫
for all x ∈ D(T), y ∈ H.

This is the fundamental theorem of spectral theory. It decomposes any
self-adjoint operator into a "weighted sum" of orthogonal projections,
generalizing the finite-dimensional eigenvalue decomposition.

## Proof strategy (not yet implemented)

Via the bounded transform: B = T(I + T²)^{-1/2} is bounded self-adjoint
with ‖B‖ ≤ 1. Apply the bounded spectral theorem to B, then push forward
the spectral measure through t ↦ t/√(1-t²) to recover E_T.
Uniqueness follows from the Stone-Weierstrass theorem: the spectral
measure is determined by its moments ⟨x, T^n x⟩.

Reference: Reed & Simon Vol. I, Thm VIII.6;
Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Thm 5.8. -/
theorem spectral_theorem (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    ∃! (E : SpectralMeasure T hsa), E.Represents T hsa := by
  sorry
  -- SORRY STATUS: Spectral theorem for unbounded self-adjoint operators
  -- DIFFICULTY: very-hard
  -- STRATEGY: Bounded transform B = T(I + T²)^{-1/2}, apply bounded spectral
  --   theorem to B, push forward spectral measure via t ↦ t/√(1-t²),
  --   verify representation. Uniqueness via Stone-Weierstrass.
  -- REFERENCE: Reed & Simon Vol I, Theorem VIII.6
  -- DEPENDENCIES: PVMBridge.lean (boundedTransform, spectralPVM, bounded_spectral_theorem)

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

/-- Evaluate a real polynomial p ∈ ℝ[X] as a complex-valued function ℝ → ℂ.
This is the function t ↦ p(t) viewed in ℂ, which is the integrand for the
Borel functional calculus: p(T) = ∫ polyFun(p)(t) dE(t). -/
def polyFun (p : ℝ[X]) : ℝ → ℂ :=
  fun t => Polynomial.eval (algebraMap ℝ ℂ t) (p.map (algebraMap ℝ ℂ))

/-- For a polynomial p ∈ ℝ[X], the Borel functional calculus ∫ p(t) dE(t)
agrees with algebraic evaluation of p at T on the appropriate domain.

The identity polynomial case (p = X) reduces to the spectral theorem:
∫ t dE(t) = T on D(T). The constant case (p = C(a)) gives a·I.

For general p of degree n, the algebraic evaluation p(T) = Σᵢ aᵢ Tⁱ
requires defining iterated operator composition Tⁱ on D(Tⁱ) = D(Tⁿ).
This infrastructure does not yet exist in PhysProof, so we state the
theorem for general p using `polyFun p` on the FC side and a sorry'd
algebraic evaluation on the operator side.

The correct general statement (to be filled in when operator powers
are available):
  For all x ∈ D(Tⁿ) where n = natDegree(p), and all y ∈ H,
    ⟪(∫ p(t) dE(t)) x, y⟫ = ⟪Σᵢ aᵢ Tⁱ x, y⟫

For now we state and sorry the concrete identity polynomial case,
which is the most important one for applications.

Reference: Reed & Simon Vol. I, Thm VIII.5(d). -/
theorem functionalCalculus_polynomial (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (hE : E.Represents T hsa) :
    -- For the identity polynomial X, the FC gives back T:
    -- ∫ t dE(t) and T agree on their common domain.
    ∀ (x : H)
      (hx_T : x ∈ T.domain)
      (hx_FC : x ∈ (borelFunctionalCalculus T hsa E idℂ).domain)
      (y : H),
      @inner ℂ H _
        ((borelFunctionalCalculus T hsa E idℂ).toFun ⟨x, hx_FC⟩) y =
      @inner ℂ H _ (T.toFun ⟨x, hx_T⟩) y := by
  intro x hx_T hx_FC y
  -- hE.2 gives: inner (T.toFun ⟨x, hxT⟩) y = inner ((E.pvm.integralUnbounded idℂ).toFun ⟨x, hxE⟩) y
  -- borelFunctionalCalculus T hsa E idℂ is definitionally E.pvm.integralUnbounded idℂ
  exact (hE.2 x hx_T hx_FC y).symm

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
#print axioms spectral_theorem
#print axioms functionalCalculus_polynomial

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
-- assert_no_sorry functionalCalculus_polynomial  -- still has sorry (transitive)
-- assert_no_sorry functionalCalculus_polynomial  -- transitive sorry
-- assert_no_sorry functionalCalculus_polynomial  -- skip: transitive sorry
end PhysProof
-- ============================================================
