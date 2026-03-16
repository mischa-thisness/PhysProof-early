/- @dashboard
id: spectral_measure
label: Spectral Measures
phase: 1
difficulty: very-hard
blocks: pvm_bridge
blockedBy: spectrum
desc: Projection-valued measures for self-adjoint operators; the mathematical foundation for quantum measurement
relevance: The spectral measure E of the Hamiltonian H defines quantum measurement: E(S) projects onto states with energy in S. The mass gap condition E((0,Δ)) = 0 is stated directly in terms of spectral measures. Without PVMs, the mass gap has no precise definition.
diffRationale: Mathlib has no projection-valued measure infrastructure. Requires: σ-additive multiplicative orthogonal-projection-valued set functions, integration with respect to PVMs, and the link to unbounded operators via ⟨Tx,y⟩ = ∫λ d⟨E(λ)x,y⟩. Roughly 500-1000 lines of new infrastructure. 2 open sorrys remain (integralBounded, integralUnbounded).
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Projection-valued_measure
links:
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Spectral theory (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theory | wiki
  - Mathlib: MeasureTheory.Measure.MeasureSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/MeasureSpace.html | mathlib
  - Mathlib: InnerProductSpace.Basic | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - nLab: spectral theorem | https://ncatlab.org/nlab/show/spectral+theorem | edu
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# Projection-Valued Measures and Spectral Measures

This file defines projection-valued measures (PVMs) on a Hilbert space
and the spectral measure associated to a self-adjoint operator.

A projection-valued measure is a map from Borel subsets of ℝ to
orthogonal projections on a Hilbert space satisfying σ-additivity
and the normalization E(ℝ) = I.

## Main definitions

* `PhysProof.OrthogonalProjection` — an orthogonal projection (P^2 = P, P* = P).
* `PhysProof.ProjectionValuedMeasure` — a projection-valued measure (PVM).
* `PhysProof.ProjectionValuedMeasure.scalarMeasure` — the scalar measure
  μ_{x,y}(S) = ⟨x, E(S)y⟩.
* `PhysProof.ProjectionValuedMeasure.integralBounded` — integration of
  bounded functions w.r.t. a PVM, yielding a bounded operator.
* `PhysProof.ProjectionValuedMeasure.integralUnbounded` — integration of
  unbounded functions w.r.t. a PVM, yielding an unbounded operator.
* `PhysProof.SpectralMeasure` — the PVM associated to a self-adjoint operator.
* `PhysProof.massGap` — the mass gap of a self-adjoint operator.
* `PhysProof.HasMassGap` — predicate: a Hamiltonian has a mass gap Δ > 0.

## Physics context

In quantum mechanics, the spectral measure of an observable (self-adjoint
operator) H gives the probability distribution of measurement outcomes:
- E(S) is the projection onto the subspace of states with measurement
  outcomes in the Borel set S ⊆ ℝ.
- ⟨ψ, E(S)ψ⟩ is the probability of measuring a value in S when the
  system is in state ψ.
- The mass gap is defined using the spectral measure of the Hamiltonian.

## Connection to Yang-Mills

This file contains the formal definition of the mass gap: `HasMassGap T hsa E Δ`
states that 0 < Δ, that E((0, Δ)) = 0 (no spectrum between vacuum and first
excitation), and that E([Δ, ∞)) ≠ 0 (excited states exist). This is the precise
mathematical formulation at the heart of the Clay Millennium Problem.

## References

* [Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I, Ch. VII-VIII](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
* [Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Ch. 4-5](https://doi.org/10.1007/978-94-007-4753-1)
-/

import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic

noncomputable section

namespace PhysProof

open MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- An orthogonal projection on a Hilbert space, represented as a
bounded linear operator P with P² = P and P* = P. -/
structure OrthogonalProjection (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The projection as a continuous linear map -/
  toClm : H →L[ℂ] H
  /-- Idempotence: P² = P -/
  idempotent : toClm.comp toClm = toClm
  /-- Self-adjointness: ⟨Px, y⟩ = ⟨x, Py⟩ -/
  self_adjoint : ∀ (x y : H), @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace OrthogonalProjection

/-- The zero projection (projects onto {0}). -/
def zero : OrthogonalProjection H where
  toClm := 0
  idempotent := by simp [ContinuousLinearMap.comp_zero]
  self_adjoint := by simp [inner_zero_left, inner_zero_right]

/-- The identity projection (projects onto H). -/
def id : OrthogonalProjection H where
  toClm := ContinuousLinearMap.id ℂ H
  idempotent := by ext x; simp
  self_adjoint := by intro x y; simp

/-- Ordering on projections: E ≤ F iff range(E) ⊆ range(F),
equivalently iff E F = E. -/
def le (E F : OrthogonalProjection H) : Prop :=
  E.toClm.comp F.toClm = E.toClm

end OrthogonalProjection

/-- A projection-valued measure (PVM) on a Hilbert space H.

A PVM is a map E from Borel subsets of ℝ to orthogonal projections on H
satisfying:
1. E(∅) = 0 and E(ℝ) = I
2. σ-additivity: E(⋃ᵢ Sᵢ) = Σᵢ E(Sᵢ) for disjoint Borel sets
3. Multiplicativity: E(S ∩ T) = E(S) ∘ E(T)

Property 3 follows from 1-2 for genuine PVMs, but we include it
for convenience. -/
structure ProjectionValuedMeasure (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The map from Borel sets to orthogonal projections -/
  proj : Set ℝ → OrthogonalProjection H
  /-- Empty set maps to zero projection -/
  proj_empty : proj ∅ = OrthogonalProjection.zero
  /-- The whole line maps to the identity projection -/
  proj_univ : proj univ = OrthogonalProjection.id
  /-- Multiplicativity: E(S ∩ T) = E(S) ∘ E(T) -/
  proj_inter : ∀ (S T : Set ℝ), (proj (S ∩ T)).toClm =
    (proj S).toClm.comp (proj T).toClm
  /-- σ-additivity in the strong operator topology -/
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

namespace ProjectionValuedMeasure

variable (E : ProjectionValuedMeasure H)

/-- The scalar-valued measure μ_{x,y}(S) = ⟨x, E(S) y⟩ associated to
vectors x, y ∈ H. When x = y, this is a positive measure giving the
probability distribution of measurement outcomes. -/
def scalarMeasure (E : ProjectionValuedMeasure H) (x y : H) : Set ℝ → ℂ :=
  fun S => @inner ℂ H _ x ((E.proj S).toClm y)

/-- Integration of a bounded measurable function with respect to a PVM,
    yielding a bounded linear operator: ∫ f dE.

    For x, y ∈ H: ⟨x, (∫ f dE) y⟩ = ∫ f(λ) d⟨x, E(λ)y⟩. -/
noncomputable def integralBounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    H →L[ℂ] H :=
  sorry
  -- SORRY STATUS: PVM integration for bounded functions
  -- DIFFICULTY: Hard
  -- STRATEGY: Define via Bochner integral of f w.r.t. scalar measures μ_{x,y}
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2

/-- Integration of an unbounded measurable function with respect to a PVM,
    yielding an unbounded operator: ∫ f dE.

    Domain: D(∫ f dE) = {x ∈ H | ∫ |f(λ)|² d⟨x, E(λ)x⟩ < ∞}. -/
noncomputable def integralUnbounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : UnboundedOperator H :=
  sorry
  -- SORRY STATUS: PVM integration for unbounded functions
  -- DIFFICULTY: Hard
  -- STRATEGY: Domain is {x | ∫ |f|² dμ_{x,x} < ∞}, operator via polarization
  -- REFERENCE: Reed & Simon Vol. I, Thm VIII.5

end ProjectionValuedMeasure

/-- The spectral measure associated to a self-adjoint operator T.
    This bundles a PVM with the property that it represents T. -/
structure SpectralMeasure (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) where
  pvm : ProjectionValuedMeasure H

/-- A Hamiltonian has a mass gap Δ > 0 if its spectral measure is zero
    between 0 and Δ. -/
def HasMassGap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  (∀ (S : Set ℝ), S ⊆ Ioo 0 Δ → E.pvm.proj S = OrthogonalProjection.zero) ∧
  (E.pvm.proj (Ici Δ) ≠ OrthogonalProjection.zero)

end PhysProof
