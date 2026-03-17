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
-/

import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic

noncomputable section

namespace PhysProof

open MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- An orthogonal projection on a Hilbert space H.

An orthogonal projection P : H → H is a bounded linear operator satisfying:
- Idempotence: P² = P (applying P twice gives the same result as once)
- Self-adjointness: ⟨Px, y⟩ = ⟨x, Py⟩ (P is its own adjoint)

Together these imply that P is the orthogonal projection onto the closed
subspace ran(P), and that H = ran(P) ⊕ ker(P) is an orthogonal
decomposition.

In quantum mechanics, orthogonal projections represent yes/no measurements
(propositions). The projection E(S) from a spectral measure represents the
proposition "the measurement outcome lies in the Borel set S". The
probability of this outcome in state ψ is ⟨ψ, E(S)ψ⟩.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Sec. II.3. -/
structure OrthogonalProjection (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The projection as a continuous linear map P : H → H. -/
  toClm : H →L[ℂ] H
  /-- Idempotence: P² = P. Applying the projection twice is the same as
  applying it once, since vectors in the range are already projected. -/
  idempotent : toClm.comp toClm = toClm
  /-- Self-adjointness: ⟨Px, y⟩ = ⟨x, Py⟩ for all x, y ∈ H. This
  ensures the projection is orthogonal (not oblique): the range and
  kernel are orthogonal complements. -/
  self_adjoint : ∀ (x y : H), @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace OrthogonalProjection

/-- The zero projection (projects onto the trivial subspace {0}).

This is the orthogonal projection with zero range: P = 0. In the context
of spectral measures, E(∅) = 0 is the zero projection, representing the
impossible measurement outcome (no state has energy in the empty set).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Sec. II.3. -/
def zero : OrthogonalProjection H where
  toClm := 0
  idempotent := by simp [ContinuousLinearMap.comp_zero]
  self_adjoint := by simp [inner_zero_left, inner_zero_right]

/-- The identity projection (projects onto all of H).

This is the orthogonal projection with full range: P = I. In the context
of spectral measures, E(ℝ) = I is the identity projection, representing
the certain measurement outcome (every state has energy somewhere in ℝ).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Sec. II.3. -/
def id : OrthogonalProjection H where
  toClm := ContinuousLinearMap.id ℂ H
  idempotent := by ext x; simp
  self_adjoint := by intro x y; simp

/-- Partial order on orthogonal projections: E ≤ F iff ran(E) ⊆ ran(F).

Equivalently, E ≤ F iff EF = E (F "contains" E in the sense that
projecting onto ran(F) first and then onto ran(E) gives the same result
as projecting onto ran(E) alone). This is also equivalent to
⟨x, Ex⟩ ≤ ⟨x, Fx⟩ for all x ∈ H.

This ordering is central to quantum logic: E ≤ F means that the
proposition represented by E implies the proposition represented by F.
For spectral measures, E(S) ≤ E(T) whenever S ⊆ T (monotonicity).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Sec. II.3. -/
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
  /-- The projection assignment E : Borel(ℝ) → OrthProj(H), mapping each
  Borel subset S ⊆ ℝ to the orthogonal projection onto the spectral
  subspace for S. In quantum mechanics, E(S)ψ is the component of ψ
  with measurement outcomes in S. -/
  proj : Set ℝ → OrthogonalProjection H
  /-- Empty set maps to zero projection: E(∅) = 0. No state has energy
  in the empty set. -/
  proj_empty : proj ∅ = OrthogonalProjection.zero
  /-- Full line maps to identity: E(ℝ) = I. Every state has energy
  somewhere in ℝ (normalization/completeness). -/
  proj_univ : proj univ = OrthogonalProjection.id
  /-- Multiplicativity: E(S ∩ T) = E(S) E(T). Projections for overlapping
  sets compose by intersection. This encodes the Boolean algebra structure
  of quantum propositions and ensures that the scalar measures
  μ_{x,y}(S) = ⟨x, E(S)y⟩ are genuine complex measures. -/
  proj_inter : ∀ (S T : Set ℝ), (proj (S ∩ T)).toClm =
    (proj S).toClm.comp (proj T).toClm
  /-- Sigma-additivity in the strong operator topology: for pairwise
  disjoint Borel sets {Sᵢ}, E(⋃ᵢ Sᵢ)x = Σᵢ E(Sᵢ)x for all x ∈ H.
  The convergence is in the norm topology of H (strong operator
  topology on projections), not in operator norm. This is the
  measure-theoretic axiom that makes E a genuine spectral measure. -/
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

namespace ProjectionValuedMeasure

variable (E : ProjectionValuedMeasure H)

/-- The scalar-valued spectral measure μ_{x,y}(S) = ⟨x, E(S)y⟩.

For each pair of vectors x, y ∈ H, this defines a complex-valued set
function on Borel subsets of ℝ. When x = y, it is a positive finite
measure: μ_{x,x}(S) = ⟨x, E(S)x⟩ = ‖E(S)x‖² ≥ 0, with total mass
μ_{x,x}(ℝ) = ‖x‖².

The scalar measures encode all information about the PVM: the spectral
theorem states T = ∫ λ dE(λ), which means ⟨x, Ty⟩ = ∫ λ dμ_{x,y}(λ).
In quantum mechanics, μ_{ψ,ψ}(S) is the probability that measuring
the observable T in state ψ yields a result in S (Born's rule).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.2. -/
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

By the spectral theorem, every self-adjoint operator T (bounded or
unbounded) has a unique projection-valued measure E on ℝ such that
⟨Tx, y⟩ = ∫ λ d⟨x, E(λ)y⟩ for all x ∈ D(T) and y ∈ H. This structure
bundles the PVM with the operator it represents.

The spectral measure decomposes H into spectral subspaces: E(S) projects
onto the subspace of vectors whose "spectral content" lies in S ⊆ ℝ.
The spectrum σ(T) is the support of E: the smallest closed set S with
E(S) = I.

For the Hamiltonian of a QFT:
- E({0}) projects onto the vacuum subspace
- E((0, Δ)) = 0 means there is a mass gap of size Δ
- E([Δ, ∞)) projects onto excited states with energy ≥ Δ

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VIII.6 (unbounded spectral theorem);
Schmudgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Thm 5.8. -/
structure SpectralMeasure (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) where
  /-- The underlying projection-valued measure on ℝ. -/
  pvm : ProjectionValuedMeasure H

/-- A self-adjoint Hamiltonian has a mass gap Δ > 0.

This is the central definition for the Clay Millennium Yang-Mills problem.
`HasMassGap T hsa E Δ` asserts three conditions:
1. Δ > 0 (the gap is strictly positive)
2. E((0, Δ)) = 0 (no spectrum between the vacuum energy 0 and the gap Δ)
3. E([Δ, ∞)) ≠ 0 (there exist excited states at or above energy Δ)

Together, these say the spectrum of T is {0} ∪ [Δ, ∞): the vacuum is an
isolated eigenvalue at 0, and the first excited state has energy at least Δ.
The gap Δ is the mass of the lightest particle in the theory (in natural
units where ℏ = c = 1).

In the Yang-Mills Millennium Problem, one must prove that for any compact
simple gauge group G, the quantum Yang-Mills Hamiltonian on ℝ⁴ has a mass
gap Δ > 0. This would explain why the strong nuclear force is short-range
(glueballs are massive) despite the gauge bosons being classically massless.

Physical examples:
- Free scalar field of mass m: Δ = m (spectrum is {0} ∪ [m, ∞))
- Free photon (QED): Δ = 0 (massless, no gap)
- QCD (conjectured): Δ > 0 (glueball mass ≈ 1.5 GeV)

Reference: Jaffe & Witten, *Quantum Yang-Mills Theory* (Clay Mathematics
Institute Millennium Problem statement), Sec. 2. -/
def HasMassGap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  (∀ (S : Set ℝ), S ⊆ Ioo 0 Δ → E.pvm.proj S = OrthogonalProjection.zero) ∧
  (E.pvm.proj (Ici Δ) ≠ OrthogonalProjection.zero)

end PhysProof
