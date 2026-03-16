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

For a bounded measurable f : ℝ → ℂ, the integral ∫ f dE is defined
as the unique bounded operator satisfying
  ⟨x, (∫ f dE) y⟩ = ∫ f dμ_{x,y}
for all x, y ∈ H, where μ_{x,y} is the scalar measure. -/
def integralBounded (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) : H →L[ℂ] H := by
  sorry
  -- SORRY STATUS: Bounded functional calculus via PVM
  -- DIFFICULTY: hard
  -- STRATEGY: Approximate f by simple functions, use the PVM to define
  --   the integral of simple functions, then take the limit in operator norm.
  --   The bound ‖∫ f dE‖ ≤ sup|f| follows from the orthogonality of the PVM.
  -- REFERENCE: Reed & Simon Vol I, Theorem VII.2 (https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)

/-- Integration of an unbounded measurable function with respect to a PVM,
yielding an unbounded operator: ∫ f dE.

The domain of ∫ f dE is {x ∈ H | ∫ |f|² dμ_{x,x} < ∞}. -/
def integralUnbounded (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) :
    UnboundedOperator H where
  domain := by
    refine { carrier := { x : H | sorry }
             add_mem' := sorry
             zero_mem' := sorry
             smul_mem' := sorry }
    -- SORRY STATUS: Domain is {x | ∫ |f|² d⟨x, E(·)x⟩ < ∞}
    -- DIFFICULTY: hard
    -- STRATEGY: Show this set is a linear subspace using properties of the
    --   scalar measure and Cauchy-Schwarz. For add_mem', use the polarization
    --   identity and the parallelogram law.
    -- REFERENCE: Schmüdgen, Unbounded Self-adjoint Operators, Prop. 4.10 (https://doi.org/10.1007/978-94-007-4753-1)
  domain_dense := by
    sorry
    -- SORRY STATUS: Domain of ∫ f dE is dense in H
    -- DIFFICULTY: medium
    -- STRATEGY: For any x ∈ H, the truncations E([-n,n])x lie in the domain
    --   (since f is bounded on [-n,n]) and converge to x by E(ℝ) = I.
    -- REFERENCE: Reed & Simon Vol I, Theorem VIII.4 (https://doi.org/10.1016/B978-0-12-585001-8.X5001-6)
  toFun := by
    sorry
    -- SORRY STATUS: Define (∫ f dE)x as limit of ∫ f·1_{[-n,n]} dE · x
    -- DIFFICULTY: hard
    -- STRATEGY: Use monotone convergence for the scalar measures to show
    --   the limit exists for x in the domain. Linearity follows from linearity
    --   of the bounded integrals and convergence of the truncations.
    -- REFERENCE: Schmüdgen, Unbounded Self-adjoint Operators, Theorem 4.16 (https://doi.org/10.1007/978-94-007-4753-1)

end ProjectionValuedMeasure

/-- The spectral measure of a self-adjoint operator T.

The spectral theorem guarantees that for every self-adjoint operator T,
there exists a unique projection-valued measure E on ℝ such that
  T = ∫ λ dE(λ)
in the sense that D(T) = {x | ∫ λ² d⟨x, E(λ)x⟩ < ∞} and
  ⟨Tx, y⟩ = ∫ λ d⟨x, E(λ)y⟩ for all x ∈ D(T), y ∈ H.

This structure bundles the PVM together with the proof that it
corresponds to the given self-adjoint operator. -/
structure SpectralMeasure {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) where
  /-- The projection-valued measure -/
  pvm : ProjectionValuedMeasure H
  /-- The PVM is supported on the spectrum of T -/
  support_spectrum : ∀ (S : Set ℝ), S ⊆ { t : ℝ | (t : ℂ) ∉ T.spectrum } →
    pvm.proj S = OrthogonalProjection.zero
    -- E(S) = 0 for S disjoint from the spectrum
  /-- The graph of T equals the graph of ∫ t dE(t).
  This is the strong form of T = ∫ t dE(t), expressing equality of
  unbounded operators as equality of their graphs. -/
  is_integral : (T.graph : Set (H × H)) =
    ((pvm.integralUnbounded (fun t => (t : ℂ))).graph : Set (H × H))
    -- SORRY STATUS: T = ∫ t dE(t) as unbounded operators (graph equality)
    -- DIFFICULTY: Hard — requires relating the PVM integral to the operator

/-- The mass gap of a self-adjoint operator (the Hamiltonian) defined
using its spectral measure.

The mass gap Δ is the infimum of the positive spectrum, i.e., the
smallest positive value in the support of the spectral measure.
In physics, if the operator is a Hamiltonian H with E₀ = 0 as the
ground state energy, then Δ is the energy of the first excited state. -/
def massGap {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) : ℝ :=
  sInf { r : ℝ | 0 < r ∧ E.pvm.proj (Ioo 0 r) ≠ OrthogonalProjection.zero }

/-- A Hamiltonian has a mass gap Δ > 0 if the spectrum of the Hamiltonian
consists of {0} (vacuum energy) and [Δ, ∞) with nothing in between.

More precisely: there is a gap (0, Δ) in the spectrum, and there are
states with energy ≥ Δ. -/
def HasMassGap {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  E.pvm.proj (Ioo 0 Δ) = OrthogonalProjection.zero ∧
  E.pvm.proj (Ici Δ) ≠ OrthogonalProjection.zero

end PhysProof
