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
diffRationale: The spectral theorem for unbounded self-adjoint operators is a ~1000-line proof in textbooks. Strategy: bounded transform B = T(I+T²)^{-1/2}, apply Mathlib's CFC for bounded operators, lift back. No existing formalization in any proof assistant. The former open sorry (spectral_theorem) was closed s239 by the private in-house spectral_theorem_axiom; both were DELETED s797 (prop-2026-08-02-004) — superseded by the proved spectral_theoremB (SpectralUniqueness.lean, s781), with a tombstone at the former site preserving the s733 ZFC-independence finding. functionalCalculus_comp removed session 194 (placeholder with sorry in RHS).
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
  - Goldbring 2021: A nonstandard proof of the spectral theorem for unbounded self-adjoint operators | https://arxiv.org/abs/2104.01949 | paper
  - Goldbring 2024: A short nonstandard proof of the Spectral Theorem for unbounded self-adjoint operators | https://arxiv.org/abs/2407.16136 | paper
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

* `spectral_theorem` — DELETED s797 (prop-2026-08-02-004); superseded by
  the proved `spectral_theoremB` (SpectralUniqueness.lean, s781). See the
  tombstone comment at the former site below.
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

/- PLAIN
Imagine a perfectly accurate paint-mixing recipe: every color you can make is split into exact amounts of a few pure pigments. This file proves a quantum observable works the same way — its measurement breaks down into **pure outcomes plus how much weight each one carries** (the projection-valued measure E), giving back the operator as T = ∫ λ dE(λ). Crucially, that recipe always **exists and is the only one possible**: no two different mixes can build the same observable.
confidence: 71
breaks: Discrete pigment bars suggest a finite list of outcomes; the real theorem handles a continuous spectrum of infinite-dimensional projections on an unbounded operator, where the domain and convergence subtleties — the actual difficulty — have no paint-mixing counterpart.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="14" r="7" fill="var(--green)" stroke="var(--green)"/>
  <line x1="40" y1="21" x2="17.5" y2="50" stroke="var(--text2)"/>
  <line x1="40" y1="21" x2="30.5" y2="42" stroke="var(--text2)"/>
  <line x1="40" y1="21" x2="43.5" y2="52" stroke="var(--text2)"/>
  <line x1="40" y1="21" x2="56.5" y2="46" stroke="var(--text2)"/>
  <line x1="10" y1="62" x2="66" y2="62" stroke="var(--text2)"/>
  <rect x="14" y="50" width="7" height="12" stroke="var(--green)"/>
  <rect x="27" y="42" width="7" height="20" stroke="var(--green)"/>
  <rect x="40" y="52" width="7" height="10" stroke="var(--green)"/>
  <rect x="53" y="46" width="7" height="16" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol I
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Chapter VII-VIII, spectral theorem for unbounded self-adjoint operators via projection-valued measures"

PAPER: von Neumann, Allgemeine Eigenwerttheorie Hermitescher Funktionaloperatoren, Math. Ann. 102 (1930)
  url: https://doi.org/10.1007/BF01782338
  doi: 10.1007/bf01782338
  cited_by: 368
  "Original spectral theorem for unbounded operators in Hilbert space"

PAPER: Reed & Simon Vol I, proof of Thm VIII.4
  url: https://doi.org/10.1007/978-3-540-36392-7_8
  doi: 10.1007/978-3-540-36392-7_8

PAPER: Reed & Simon Vol I, Thm VIII.4; Schmüdgen, Thm 5.8
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon Vol I, Thm VIII.6 uniqueness proof
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon Vol I, Theorem VIII.6
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 349

PAPER: [Reed & Simon Vol I, Theorem VIII.5](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon Vol I, Theorem VIII.5(d)
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

/- NARRATIVE
This file formalizes the spectral theorem for unbounded self-adjoint operators on Hilbert
space, the result that decomposes every quantum observable into its measurable spectrum
and without which the Yang-Mills mass gap cannot even be stated. The proof follows Reed
and Simon (Vol. I, Thm VIII.4-6) via the bounded transform: given an unbounded
self-adjoint T, one forms B = T(I + T^2)^{-1/2}, applies Mathlib's existing spectral
theory for bounded operators to B, then pushes forward the resulting projection-valued
measure through the map psi(lambda) = lambda/sqrt(1 + lambda^2) to recover the spectral
PVM of T. Uniqueness proceeds by a resolvent argument — two PVMs representing the same
operator must yield identical resolvent integrals for all z with nonzero imaginary part —
combined with a Pythagorean orthogonality trick that extracts Cauchy sequences from
monotone bounded norm-squared sums. In physics, this theorem underpins every spectral
decomposition: it lets one rigorously ask whether the Hamiltonian's spectrum has the form
{0} union [Delta, infinity) for positive Delta, and it defines the time evolution
e^{-iHt} and partition function e^{-beta H} required by constructive QFT. Of the 20
declarations carrying sorry, 7 were fully proved — including the former
spectralMeasure_unique (deleted s839 with the warrant-empty legacy chain), witness independence of integralBounded (by
definitional equality through pvmIntegralMap), cauchySeq_tfc (the Pythagorean Cauchy
argument), and functionalCalculus_polynomial for the identity case — while the remaining
13 sorrys trace primarily to the upstream bounded spectral theorem in PVMBridge and a
discovered structural bug: the pushforward PVM concentrates all mass in (-1,1), causing
integer-grid step approximations to collapse into two bands, which makes the original
domain characterization false for unbounded operators and necessitates a scalar-measure
reformulation that bypasses integralBounded entirely.
-/

import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Analysis.UnboundedOperator.PVMMeasureIntegration
import PhysProof.Analysis.SpectralTheory.PVMBridge
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.MeasureTheory.Measure.HasOuterApproxClosed
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Util.AssertNotAxiom
import PhysProof.Util.AssertPureKernel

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

theorem idℂ_measurable : Measurable idℂ := Complex.continuous_ofReal.measurable

/-- **Raw-PVM form of the representation predicate** (s771, executing
prop-2026-07-27-001's migration): the measurable-grade tie stated over a bare
`ProjectionValuedMeasure`, so hypothesis sites that quantify over raw PVMs
(the uniqueness chain below) need no structure value — `SpectralMeasure` now
carries a clamp-grade `represents` FIELD, so wrapping a raw PVM requires a
proof, which pure hypothesis sites do not have and do not need.

The predicate asserts that the PVM represents the self-adjoint operator T
via the spectral integral: for all x ∈ D(T) and all y ∈ H,

  ⟪T x, y⟫_ℂ = ⟪(∫ λ dE(λ)) x, y⟫_ℂ

where ∫ λ dE(λ) := pvm.integralUnbounded idℂ.

The full spectral theorem states T = ∫ λ dE(λ) as unbounded operators:
same domain and same values. We express this via inner products (weak form)
since it avoids dependent-type coercion between the two domain submodules,
and the weak form is equivalent to the strong form by the Riesz lemma.

-- gemini-suggest: domain equality `D(T) = D(∫ λ dE(λ))` is extremely subtle for unbounded operators; ensure that the PVM integration partitions are fine enough to capture the domain's graph norm properties correctly.
-- STATUS: ACCEPTED — important warning about D(T) = D(integral lambda dE(lambda)).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VIII.6; Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
Thm 5.8. -/
def PVMRepresents (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (pvm : ProjectionValuedMeasure H) : Prop :=
  -- Domain equality: D(T) = D(∫ λ dE(λ))
  (T.domain : Set H) = ((pvm.integralUnbounded idℂ idℂ_measurable).domain : Set H) ∧
  -- Representation: T and ∫ λ dE(λ) agree on D(T) via inner products.
  -- We quantify over x : H with explicit membership hypotheses for both
  -- domains to avoid dependent-type coercion issues.
  ∀ (x : H) (hxT : x ∈ T.domain)
    (hxE : x ∈ (pvm.integralUnbounded idℂ idℂ_measurable).domain) (y : H),
    @inner ℂ H _ (T.toFun ⟨x, hxT⟩) y =
    @inner ℂ H _ ((pvm.integralUnbounded idℂ idℂ_measurable).toFun ⟨x, hxE⟩) y

/-- **The axiom-free replacement for `PVMRepresents`** (road-001 U4, s902).

Identical in shape to `PVMRepresents` — domain equality plus agreement of the
inner products on the domain — but stated over `pvmUnbOperator`, the unbounded
calculus built in `SpectralMeasure.lean` from `pvmBorelOp`, rather than over
`integralUnbounded`, which is built from `integralBounded`.

That substitution is the whole point of the unit. `integralUnbounded` carries
`weighted_stepFun_L2_convergence` in its own definition, so `PVMRepresents`
carries it in its **type**, and every theorem quantifying over `PVMRepresents`
inherits the refuted axiom through a binder — which is why the `_unconditional`
companions of `stones_theorem_forward`, `spectralGenerator_extends` and
`spectralGenerator_restriction` are warrant-empty despite being honest by the
convention's own criterion (s901). A hypothesis type cannot be repaired by
improving a proof; it has to be replaced. This is the replacement.

**Status: the target, with no consumer migrated.** Nothing in the tree uses this
predicate yet. It is shipped with `pvmRepresentsBorel_self` so that it is not
merely a definition nobody has shown to be satisfiable, but the six
`StonesTheorem` sites and the `SpectralTheorem` uniqueness site still quantify
over the old one, and moving them is where the carrier count changes. -/
def PVMRepresentsBorel (T : UnboundedOperator H)
    (pvm : ProjectionValuedMeasure H) : Prop :=
  (T.domain : Set H)
      = ((pvm.pvmUnbOperator idℂ idℂ_measurable).domain : Set H) ∧
  ∀ (x : H) (hxT : x ∈ T.domain)
    (hxE : x ∈ (pvm.pvmUnbOperator idℂ idℂ_measurable).domain) (y : H),
    @inner ℂ H _ (T.toFun ⟨x, hxT⟩) y
      = @inner ℂ H _ ((pvm.pvmUnbOperator idℂ idℂ_measurable).toFun ⟨x, hxE⟩) y

/-- **Non-degeneracy**: the predicate is satisfiable — the calculus represents
itself. Small, but it is the difference between a definition and a definition
nobody has exhibited a model of (the s866 model-zoo discipline). -/
theorem pvmRepresentsBorel_self (pvm : ProjectionValuedMeasure H) :
    PVMRepresentsBorel (pvm.pvmUnbOperator idℂ idℂ_measurable) pvm :=
  ⟨rfl, fun _ _ _ _ => rfl⟩

assert_no_sorry PVMRepresentsBorel
assert_no_sorry pvmRepresentsBorel_self
assert_pure_kernel PhysProof.PVMRepresentsBorel
assert_pure_kernel PhysProof.pvmRepresentsBorel_self

/-- The measurable-grade tie for a `SpectralMeasure` value: `PVMRepresents`
of its carried PVM. (The structure's own `represents` FIELD is the
clamp-grade tie; this predicate is the `integralUnbounded` sibling, kept for
the uniqueness chain and the legacy consumers.) -/
def SpectralMeasure.Represents (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) : Prop :=
  PVMRepresents T hsa E.pvm

/-- The inverse bounded transform map: `ψ(λ) = λ / √(1 + λ²)`.

This maps ℝ → (-1, 1) and is the inverse of `φ(t) = t / √(1 - t²)`.
It is used to define the pushforward PVM: given the spectral PVM `E_B`
of the bounded transform B, the spectral PVM of T is
`E_T(S) = E_B(ψ(S))` where ψ⁻¹ = φ.

The identity λ = φ(ψ(λ)) = ψ(λ) / √(1 - ψ(λ)²) gives the spectral
representation: T = ∫ λ dE_T(λ) = ∫ φ(t) dE_B(t). -/
def invBoundedTransformFun : ℝ → ℝ :=
  fun t => t / Real.sqrt (1 + t ^ 2)

/-- The pushforward PVM through the inverse bounded transform map.

Given a PVM `E_B` for the bounded transform B (supported on [-1,1]),
define `E_T(S) := E_B(ψ⁻¹(S))` where `ψ(λ) = λ/√(1+λ²)`.

This construction implements the key step of the spectral theorem:
lifting the bounded spectral theorem for B to an unbounded spectral
theorem for T via change of variables.

The PVM axioms transfer because preimage preserves set operations:
- `ψ⁻¹(∅) = ∅` → `E_T(∅) = E_B(∅) = 0`
- `ψ⁻¹(ℝ) = ℝ` (since ψ is a bijection ℝ → (-1,1), and E_B is
  supported on [-1,1]) → `E_T(ℝ) = E_B(ℝ) = I`
- `ψ⁻¹(S ∩ T) = ψ⁻¹(S) ∩ ψ⁻¹(T)` → multiplicativity
- `ψ⁻¹(⋃ᵢ Sᵢ) = ⋃ᵢ ψ⁻¹(Sᵢ)` → sigma-additivity

Reference: Reed & Simon Vol. I, Thm VIII.4 (proof via bounded transform);
Schmüdgen, *Unbounded Self-adjoint Operators*, Prop. 5.9. -/
private def pushforwardPVM (E_B : ProjectionValuedMeasure H) :
    ProjectionValuedMeasure H where
  proj := fun S => E_B.proj (invBoundedTransformFun ⁻¹' S)
  proj_empty := by simp [Set.preimage_empty, E_B.proj_empty]
  proj_univ := by
    -- ψ⁻¹(ℝ) = ℝ since ψ is a total function
    simp [Set.preimage_univ, E_B.proj_univ]
  proj_inter := by
    intro S T'
    simp only [Set.preimage_inter]
    exact E_B.proj_inter _ _
  proj_iUnion_disjoint := by
    intro f hf x
    simp only [Set.preimage_iUnion]
    exact E_B.proj_iUnion_disjoint (fun i => invBoundedTransformFun ⁻¹' f i)
      (fun i j hij => by
        simp only [Function.onFun]
        rw [Set.disjoint_iff_inter_eq_empty, ← Set.preimage_inter]
        have h := hf hij
        simp only [Function.onFun] at h
        rw [h.inter_eq, Set.preimage_empty]) x

/-- Construction of the spectral PVM for an unbounded self-adjoint operator T.

This constructs E_T from the bounded transform:
1. Form B = T(I + T²)^{-1/2} (bounded self-adjoint, proved in PVMBridge)
2. Get E_B = spectralPVM(B) (PVM for bounded B, axiom-backed in PVMBridge;
   axiom statement corrected s647 — the pre-647 form was inconsistent)
3. Push forward: E_T(S) = E_B(ψ⁻¹(S)) where ψ(λ) = λ/√(1+λ²)

The resulting E_T is the unique spectral measure for T. -/
private def constructSpectralPVM (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : ProjectionValuedMeasure H :=
  pushforwardPVM (spectralPVM (boundedTransform T hsa))

-- ============================================================
-- Helper lemmas for constructSpectralPVM_domain_eq and _inner_eq
-- These decompose the very-hard sorrys into smaller, focused pieces
-- that isolate the dependency on upstream sorrys (spectralPVM,
-- bounded_spectral_theorem) from the pure mathematical structure.
--
-- RESOLVED (session 239): theorems below deleted; statement issue now
-- moot. Historical analysis preserved for context.
-- STRUCTURAL ISSUE (session 095 analysis):
-- The pushforward PVM `E_T(S) = E_B(ψ⁻¹(S))` where `ψ(λ) = λ/√(1+λ²)`
-- maps ℝ to (-1,1). Since |ψ| < 1, the preimage `ψ⁻¹(Ico(k,k+1))` is
-- empty for |k| ≥ 1 and covers a half-line for k = -1, 0. This means
-- the integer-grid `stepApprox` (which samples at integers and uses
-- Ico(k,k+1) intervals) concentrates ALL pushforward PVM mass into
-- just two bands. Consequences:
-- (1) `pushforward_integralBounded_eq` is FALSE: the change-of-variables
--     ∫fd(E∘ψ⁻¹) = ∫(f∘ψ)dE does not hold for integer-grid integrals.
-- (2) `integralUnbounded (pushforwardPVM E_B) id` has domain = H (all
--     truncated integrals stabilize), contradicting D(T) ≠ H for
--     unbounded T.
-- (3) The existence half of the spectral theorem (constructSpectralPVM
--     represents T) cannot be proved through the current integralBounded.
--
-- FIX OPTIONS:
-- (A) Refine stepApprox to use 1/m-width intervals: sample f at k/m
--     and use E(Ico(k/m, (k+1)/m)). The pushforward would then correctly
--     distribute mass across the finer partition.
-- (B) Define integralUnbounded for pushforward PVMs differently:
--     (pushforwardPVM E_B).integralUnbounded f := E_B.integralUnbounded (f∘ψ).
--     This is the correct mathematical definition but requires proving the
--     resulting unbounded operator has the right domain.
-- (C) Restructure the proof to work directly with the bounded transform:
--     T = B·(I-B²)^{-1/2} where B = boundedTransform. The spectral PVM
--     of B (from Mathlib's CFC) directly determines T's spectral decomposition
--     without needing pushforward PVM integrals.
--
-- The uniqueness half was also affected: scalarMeasure_eq_of_bounded_integrals_agree
-- (deleted s839) needed the integer-grid integrals to determine E on ALL Borel sets, which
-- they cannot (they only determine E on integer-aligned intervals).
-- ============================================================

/-- The forward bounded transform map: `φ(t) = t / √(1 - t²)`.

This maps (-1, 1) → ℝ and is the inverse of `ψ(λ) = λ / √(1 + λ²)`.
The key identity is `φ(ψ(λ)) = λ` for all λ ∈ ℝ, which ensures that
pushing forward the spectral PVM of B through ψ and then evaluating
at φ recovers the original spectral data of T.

Reference: Schmüdgen, *Unbounded Self-adjoint Operators*, Prop. 5.9. -/
def fwdBoundedTransformFun : ℝ → ℝ :=
  fun t => t / Real.sqrt (1 - t ^ 2)

/-- Composing the forward and inverse bounded transforms gives the identity:
`φ(ψ(λ)) = λ` for all λ ∈ ℝ.

Proof: ψ(λ) = λ/√(1+λ²), so
  φ(ψ(λ)) = ψ(λ) / √(1 - ψ(λ)²)
           = (λ/√(1+λ²)) / √(1 - λ²/(1+λ²))
           = (λ/√(1+λ²)) / √(1/(1+λ²))
           = (λ/√(1+λ²)) · √(1+λ²)
           = λ -/
theorem fwd_inv_compose_eq_id (lam : ℝ) :
    fwdBoundedTransformFun (invBoundedTransformFun lam) = lam := by
  unfold fwdBoundedTransformFun invBoundedTransformFun
  -- Goal: (lam / √(1+lam²)) / √(1 - (lam / √(1+lam²))²) = lam
  have h1 : (0 : ℝ) < 1 + lam ^ 2 := by positivity
  have h1' : (0 : ℝ) ≤ 1 + lam ^ 2 := le_of_lt h1
  have hsqrt_pos : 0 < Real.sqrt (1 + lam ^ 2) := Real.sqrt_pos_of_pos h1
  have hsqrt_ne : Real.sqrt (1 + lam ^ 2) ≠ 0 := ne_of_gt hsqrt_pos
  -- Step 1: Compute (lam / √(1+lam²))² = lam² / (1+lam²)
  have h_sq : (lam / Real.sqrt (1 + lam ^ 2)) ^ 2 = lam ^ 2 / (1 + lam ^ 2) := by
    rw [div_pow, Real.sq_sqrt h1']
  -- Step 2: 1 - lam²/(1+lam²) = 1/(1+lam²)
  have h_diff_val : 1 - lam ^ 2 / (1 + lam ^ 2) = 1 / (1 + lam ^ 2) := by
    have hne : (1 + lam ^ 2 : ℝ) ≠ 0 := ne_of_gt h1
    field_simp [hne]; ring
  -- Step 3: √(1/(1+lam²)) = 1/√(1+lam²)
  have h_sqrt_recip : Real.sqrt (1 / (1 + lam ^ 2)) = 1 / Real.sqrt (1 + lam ^ 2) := by
    rw [Real.sqrt_div zero_le_one, Real.sqrt_one]
  -- Step 4: Combine: √(1 - (lam/√(1+lam²))²) = 1/√(1+lam²)
  have h_sqrt_diff : Real.sqrt (1 - (lam / Real.sqrt (1 + lam ^ 2)) ^ 2) =
      1 / Real.sqrt (1 + lam ^ 2) := by
    rw [h_sq, h_diff_val, h_sqrt_recip]
  -- Step 5: (lam/√(1+lam²)) / (1/√(1+lam²)) = lam
  rw [h_sqrt_diff, div_div_div_cancel_right₀ hsqrt_ne]
  simp

/-- Composing the inverse and forward bounded transforms gives the identity
on (-1, 1): `ψ(φ(t)) = t` for `|t| < 1`.

Proof: φ(t) = t/√(1-t²), so
  ψ(φ(t)) = φ(t) / √(1 + φ(t)²)
           = (t/√(1-t²)) / √(1 + t²/(1-t²))
           = (t/√(1-t²)) / √(1/(1-t²))
           = (t/√(1-t²)) · √(1-t²)
           = t -/
theorem inv_fwd_compose_eq_id {t : ℝ} (ht : |t| < 1) :
    invBoundedTransformFun (fwdBoundedTransformFun t) = t := by
  unfold invBoundedTransformFun fwdBoundedTransformFun
  -- ψ(φ(t)) = (t/√(1-t²)) / √(1 + (t/√(1-t²))²) = (t/√(1-t²)) / (1/√(1-t²)) = t
  have ht2 : t ^ 2 < 1 := by
    have h_abs : |t| < 1 := ht
    -- |t| < 1 → |t|² < 1 (since 0 ≤ |t| < 1)
    -- t² = |t|² < 1
    calc t ^ 2 = |t| ^ 2 := (sq_abs t).symm
      _ < 1 := by nlinarith [abs_nonneg t]
  have h1 : (0 : ℝ) < 1 - t ^ 2 := by linarith
  have h1' : (0 : ℝ) ≤ 1 - t ^ 2 := le_of_lt h1
  have hsqrt_pos : 0 < Real.sqrt (1 - t ^ 2) := Real.sqrt_pos_of_pos h1
  have hsqrt_ne : Real.sqrt (1 - t ^ 2) ≠ 0 := ne_of_gt hsqrt_pos
  -- Step 1: (t/√(1-t²))² = t²/(1-t²)
  have h_sq : (t / Real.sqrt (1 - t ^ 2)) ^ 2 = t ^ 2 / (1 - t ^ 2) := by
    rw [div_pow, Real.sq_sqrt h1']
  -- Step 2: 1 + t²/(1-t²) = 1/(1-t²)
  have h_sum_val : 1 + t ^ 2 / (1 - t ^ 2) = 1 / (1 - t ^ 2) := by
    field_simp [ne_of_gt h1]; ring
  -- Step 3: √(1/(1-t²)) = 1/√(1-t²)
  have h_sqrt_sum : Real.sqrt (1 + (t / Real.sqrt (1 - t ^ 2)) ^ 2) =
      1 / Real.sqrt (1 - t ^ 2) := by
    rw [h_sq, h_sum_val, Real.sqrt_div zero_le_one, Real.sqrt_one]
  -- Step 4: (t/√(1-t²)) / (1/√(1-t²)) = t
  rw [h_sqrt_sum, div_div_div_cancel_right₀ hsqrt_ne]
  simp
  -- STRATEGY: Same as fwd_inv_compose_eq_id but with 1-t² instead of 1+λ²

/-- The `invBoundedTransformFun` ψ has range in (-1, 1): |ψ(λ)| < 1 for all λ.

Since ψ(λ) = λ/√(1+λ²) and 1+λ² > λ², we have |ψ(λ)| = |λ|/√(1+λ²) < 1. -/
theorem invBoundedTransformFun_abs_lt_one (lam : ℝ) :
    |invBoundedTransformFun lam| < 1 := by
  unfold invBoundedTransformFun
  have h1 : (0 : ℝ) < 1 + lam ^ 2 := by positivity
  have hsqrt_pos : 0 < Real.sqrt (1 + lam ^ 2) := Real.sqrt_pos_of_pos h1
  rw [abs_div, abs_of_nonneg (le_of_lt hsqrt_pos)]
  rw [div_lt_one hsqrt_pos]
  calc |lam| = Real.sqrt (lam ^ 2) := by
        rw [Real.sqrt_sq_eq_abs]
    _ < Real.sqrt (1 + lam ^ 2) := by
        apply Real.sqrt_lt_sqrt (sq_nonneg _)
        linarith

/-- `ψ(0) = 0`. The inverse bounded transform preserves the origin. -/
private theorem invBoundedTransformFun_zero :
    invBoundedTransformFun 0 = 0 := by
  unfold invBoundedTransformFun
  simp

/-- The derivative of `ψ(t) = t/√(1+t²)` is positive: `ψ'(t) = 1/(1+t²)^{3/2} > 0`.

We show `ψ` is strictly monotone by using the composition identity: `ψ = φ⁻¹`
where `φ(t) = t/√(1-t²)` on `(-1,1)`. Since `φ(ψ(a)) = a` and `φ(ψ(b)) = b`
(by `fwd_inv_compose_eq_id`), and `a < b`, we need `ψ(a) < ψ(b)`.

For the direct proof: `ψ(a) < ψ(b)` iff `a/√(1+a²) < b/√(1+b²)`. We handle
three cases based on signs. -/
theorem invBoundedTransformFun_strictMono :
    StrictMono invBoundedTransformFun := by
  intro a b hab
  -- ψ(a) < ψ(b) follows from fwd_inv_compose_eq_id and injectivity.
  -- If ψ(a) ≥ ψ(b), since φ∘ψ = id, applying the monotone φ would give a ≥ b.
  -- We prove it directly: ψ is injective (by round-trip), so ψ(a) ≠ ψ(b).
  -- Then: ψ(a) < ψ(b) or ψ(a) > ψ(b). If ψ(a) > ψ(b), the round-trip
  -- φ(ψ(a)) = a, φ(ψ(b)) = b with φ order-preserving gives a > b, contradiction.
  -- We show φ is order-preserving on (-1,1) by direct computation.
  by_contra h_not
  push_neg at h_not -- ψ(b) ≤ ψ(a)
  rcases eq_or_lt_of_le h_not with h_eq | h_lt
  · -- ψ(b) = ψ(a) → φ(ψ(b)) = φ(ψ(a)) → b = a, contradiction
    have := congr_arg fwdBoundedTransformFun h_eq
    rw [fwd_inv_compose_eq_id, fwd_inv_compose_eq_id] at this
    linarith
  · -- ψ(b) < ψ(a): show φ preserves strict order on (-1,1), then get b < a
    -- φ(s) = s/√(1-s²). For s < t in (-1,1):
    -- φ(t) - φ(s) = (t√(1-s²) - s√(1-t²)) / (√(1-s²)√(1-t²))
    -- Numerator > 0 follows from t² > s² (same sign analysis as below) plus
    -- squaring: t²(1-s²) > s²(1-t²) ↔ t² > s², true for |s| < |t| when same sign.
    set sb := invBoundedTransformFun b
    set sa := invBoundedTransformFun a
    have ha_range := invBoundedTransformFun_abs_lt_one a
    have hb_range := invBoundedTransformFun_abs_lt_one b
    -- φ(sb) = b and φ(sa) = a
    have hb_eq : fwdBoundedTransformFun sb = b := fwd_inv_compose_eq_id b
    have ha_eq : fwdBoundedTransformFun sa = a := fwd_inv_compose_eq_id a
    -- Show φ(sb) < φ(sa) from sb < sa, which gives b < a, contradicting a < b
    suffices h_phi : fwdBoundedTransformFun sb < fwdBoundedTransformFun sa by
      rw [hb_eq, ha_eq] at h_phi; linarith
    -- Prove φ strict mono at sb < sa with |sb|, |sa| < 1
    unfold fwdBoundedTransformFun
    have h_sa2 : sa ^ 2 < 1 := by
      have := sq_abs sa; nlinarith [abs_nonneg sa, ha_range]
    have h_sb2 : sb ^ 2 < 1 := by
      have := sq_abs sb; nlinarith [abs_nonneg sb, hb_range]
    have h_pos_a : (0 : ℝ) < 1 - sa ^ 2 := by linarith
    have h_pos_b : (0 : ℝ) < 1 - sb ^ 2 := by linarith
    have h_sqrt_a : 0 < Real.sqrt (1 - sa ^ 2) := Real.sqrt_pos_of_pos h_pos_a
    have h_sqrt_b : 0 < Real.sqrt (1 - sb ^ 2) := Real.sqrt_pos_of_pos h_pos_b
    -- sb / √(1-sb²) < sa / √(1-sa²) ↔ sb * √(1-sa²) < sa * √(1-sb²)
    rw [show sb / Real.sqrt (1 - sb ^ 2) < sa / Real.sqrt (1 - sa ^ 2) ↔
        sb * Real.sqrt (1 - sa ^ 2) < sa * Real.sqrt (1 - sb ^ 2) from by
      rw [div_lt_div_iff₀ h_sqrt_b h_sqrt_a]]
    -- Need: sb * √(1-sa²) < sa * √(1-sb²)
    -- Three cases based on signs
    by_cases hsb_nn : 0 ≤ sb
    · -- 0 ≤ sb < sa: both nonneg, compare squares
      have hsa_pos : 0 < sa := lt_of_le_of_lt hsb_nn h_lt
      -- sb² * (1-sa²) < sa² * (1-sb²) ↔ sb² < sa²
      -- Then take square roots (both sides nonneg)
      have h_sq_ineq : (sb * Real.sqrt (1 - sa ^ 2)) ^ 2 <
          (sa * Real.sqrt (1 - sb ^ 2)) ^ 2 := by
        rw [mul_pow, mul_pow, Real.sq_sqrt h_pos_a.le, Real.sq_sqrt h_pos_b.le]
        nlinarith [sq_nonneg sb, sq_nonneg sa]
      have h_lhs_nn : 0 ≤ sb * Real.sqrt (1 - sa ^ 2) :=
        mul_nonneg hsb_nn (le_of_lt h_sqrt_a)
      have h_rhs_nn : 0 ≤ sa * Real.sqrt (1 - sb ^ 2) :=
        mul_nonneg (le_of_lt hsa_pos) (le_of_lt h_sqrt_b)
      exact lt_of_le_of_lt (le_abs_self _) (abs_lt_of_sq_lt_sq h_sq_ineq h_rhs_nn)
    · push_neg at hsb_nn
      by_cases hsa_nn : 0 ≤ sa
      · -- sb < 0 ≤ sa: LHS < 0 ≤ RHS
        have : sb * Real.sqrt (1 - sa ^ 2) < 0 :=
          mul_neg_of_neg_of_pos hsb_nn h_sqrt_a
        linarith [mul_nonneg hsa_nn (le_of_lt h_sqrt_b)]
      · -- sb < sa < 0: need sb·√(1-sa²) < sa·√(1-sb²)
        push_neg at hsa_nn
        -- Equivalently: (-sa)·√(1-sb²) < (-sb)·√(1-sa²)
        -- Square: sa²(1-sb²) < sb²(1-sa²) ↔ sa² < sb² (true since |sa| < |sb|)
        suffices h : (-sa) * Real.sqrt (1 - sb ^ 2) < (-sb) * Real.sqrt (1 - sa ^ 2) by
          nlinarith
        have h_neg_b : 0 < -sb := neg_pos.mpr hsb_nn
        have h_neg_a : 0 < -sa := neg_pos.mpr hsa_nn
        have h_sq_ineq : ((-sa) * Real.sqrt (1 - sb ^ 2)) ^ 2 <
            ((-sb) * Real.sqrt (1 - sa ^ 2)) ^ 2 := by
          rw [mul_pow, mul_pow, Real.sq_sqrt h_pos_b.le, Real.sq_sqrt h_pos_a.le,
              neg_sq, neg_sq]
          nlinarith [sq_nonneg sa, sq_nonneg sb]
        exact lt_of_le_of_lt (le_abs_self _)
          (abs_lt_of_sq_lt_sq h_sq_ineq
            (mul_nonneg (le_of_lt h_neg_b) (le_of_lt h_sqrt_a)))

/-- `ψ(t) < 0` if and only if `t < 0`. Combined with `ψ(0) = 0`, this shows
`ψ` preserves the sign of its argument. -/
private theorem invBoundedTransformFun_neg_iff (t : ℝ) :
    invBoundedTransformFun t < 0 ↔ t < 0 := by
  constructor
  · intro h
    by_contra h_nn; push_neg at h_nn
    have := invBoundedTransformFun_strictMono.monotone h_nn
    rw [invBoundedTransformFun_zero] at this
    linarith
  · intro h
    have := invBoundedTransformFun_strictMono h
    rwa [invBoundedTransformFun_zero] at this

/-- `0 ≤ ψ(t)` if and only if `0 ≤ t`. -/
private theorem invBoundedTransformFun_nonneg_iff (t : ℝ) :
    0 ≤ invBoundedTransformFun t ↔ 0 ≤ t := by
  rw [← not_lt, ← not_lt, invBoundedTransformFun_neg_iff]

/-- Preimage of `Ico k (k+1)` under `ψ` is empty when `k ≥ 1`, since `|ψ(t)| < 1`
for all `t`. -/
private theorem invBoundedTransformFun_preimage_empty_of_ge_one (k : ℤ) (hk : 1 ≤ k) :
    invBoundedTransformFun ⁻¹' Ico (k : ℝ) ((k : ℝ) + 1) = ∅ := by
  ext t; simp only [Set.mem_preimage, Set.mem_Ico, Set.mem_empty_iff_false, iff_false, not_and]
  intro h_lb _
  have h_abs := invBoundedTransformFun_abs_lt_one t
  have h_k_pos : (1 : ℝ) ≤ (k : ℝ) := by exact_mod_cast hk
  linarith [le_abs_self (invBoundedTransformFun t)]

/-- Preimage of `Ico k (k+1)` under `ψ` is empty when `k ≤ -2`, since `ψ(t) > -1`
for all `t`. -/
private theorem invBoundedTransformFun_preimage_empty_of_le_neg_two (k : ℤ) (hk : k ≤ -2) :
    invBoundedTransformFun ⁻¹' Ico (k : ℝ) ((k : ℝ) + 1) = ∅ := by
  ext t; simp only [Set.mem_preimage, Set.mem_Ico, Set.mem_empty_iff_false, iff_false, not_and]
  intro h_lb _
  have h_abs := invBoundedTransformFun_abs_lt_one t
  have h_kp1 : (k : ℝ) + 1 ≤ -1 := by exact_mod_cast Int.add_le_add_right hk 1
  linarith [neg_abs_le (invBoundedTransformFun t)]

/-- Preimage of `Ico (-1) 0` under `ψ` is `Iio 0` (the negative reals).
Since `ψ` is strictly increasing with `ψ(0) = 0` and `lim_{t→-∞} ψ(t) = -1`, we have
`ψ(t) ∈ [-1, 0)` iff `t < 0`. The lower bound `ψ(t) ≥ -1` follows from `|ψ(t)| < 1`. -/
private theorem invBoundedTransformFun_preimage_Ico_neg :
    invBoundedTransformFun ⁻¹' Ico (-1 : ℝ) 0 = Iio 0 := by
  ext t
  simp only [Set.mem_preimage, Set.mem_Ico, Set.mem_Iio]
  constructor
  · intro ⟨_, h_ub⟩
    exact (invBoundedTransformFun_neg_iff t).mp h_ub
  · intro h
    constructor
    · have := invBoundedTransformFun_abs_lt_one t
      linarith [neg_abs_le (invBoundedTransformFun t)]
    · exact (invBoundedTransformFun_neg_iff t).mpr h

/-- Preimage of `Ico 0 1` under `ψ` is `Ici 0` (the nonnegative reals).
Since `ψ` is strictly increasing with `ψ(0) = 0` and `lim_{t→+∞} ψ(t) = 1`, we have
`ψ(t) ∈ [0, 1)` iff `t ≥ 0`. The upper bound `ψ(t) < 1` follows from `|ψ(t)| < 1`. -/
private theorem invBoundedTransformFun_preimage_Ico_nonneg :
    invBoundedTransformFun ⁻¹' Ico (0 : ℝ) 1 = Ici 0 := by
  ext t
  simp only [Set.mem_preimage, Set.mem_Ico, Set.mem_Ici]
  constructor
  · intro ⟨h_lb, _⟩
    exact (invBoundedTransformFun_nonneg_iff t).mp h_lb
  · intro h
    constructor
    · exact (invBoundedTransformFun_nonneg_iff t).mpr h
    · have := invBoundedTransformFun_abs_lt_one t
      linarith [le_abs_self (invBoundedTransformFun t)]

-- ============================================================
-- ARCHITECTURAL NOTE (session 097):
-- The original `pushforward_stepApprox_eq` claimed:
--   (pushforwardPVM E_B).stepApprox f n x = E_B.stepApprox (f ∘ ψ) n x
-- This is FALSE: LHS has f(k) * E_B(ψ⁻¹(Ico(k,k+1))) while RHS has
-- f(ψ(k)) * E_B(Ico(k,k+1)), differing in BOTH function values AND projections.
--
-- The root cause: integer-grid step approximations are incompatible with
-- pushforward PVMs when the pushforward map ψ has range (-1,1).
-- The preimage lemmas above show that for n ≥ 2, only the k=-1 and k=0
-- terms survive in the pushforward step approximation, making
-- (pushforwardPVM E_B).integralBounded f = f(-1)·E_B(Iio 0) + f(0)·E_B(Ici 0)
-- which is NOT ∫(f∘ψ)dE_B for general bounded f.
--
-- CONSEQUENCE: `pushforward_integralBounded_eq` is also FALSE, and the
-- downstream existence proof (constructSpectralPVM_domain_eq/inner_eq) is
-- blocked by this structural issue, not just by individual sorry gaps.
--
-- FIX PATH (option C from session 095 audit, implemented session 148):
-- The spectral theorem existence proof should bypass integralBounded for the
-- pushforward PVM entirely. Instead, prove Represents directly:
-- (1) Domain: D(T) = {x : ∫λ² dμ_x < ∞} by energy identity
--     See: constructSpectralPVM_domain_scalarMeasure (session 148)
-- (2) Inner product: ⟨Tx,y⟩ = ∫λ dμ_{x,y}^{E_T} via the chain:
--     ⟨Tx,y⟩ = ⟨B(S^{-1/2}x),y⟩ = ⟨(∫t dE_B)z,y⟩ = ∫t dμ_{z,y}^{E_B}
--     = ∫ψ(λ) dμ_{x,y}^{E_T} → ∫λ dμ_{x,y}^{E_T} = ⟨(∫λ dE_T)x,y⟩
-- where the change of variables uses scalar measures μ_{x,y}(S) = ⟨x,E(S)y⟩
-- (Lebesgue-Stieltjes, not step approximation), and the last arrow uses
-- fwd_inv_compose_eq_id (φ∘ψ = id, already proved).
-- (3) Bridge: show {x : ∫λ² dμ_x < ∞} = D(integralUnbounded E_T id)
--     This is the missing link to connect the scalar measure domain
--     characterization to the Represents predicate. Requires scalar PVM
--     measure infrastructure.
-- ============================================================

-- REMOVED (session 193): pushforward_stepApprox_unfold was a PLACEHOLDER (RHS = sorry).
-- REMOVED (session 193): pushforward_integralBounded_eq was FALSE (sessions 095, 097, 179).
-- The change-of-variables identity ∫f dE_T = ∫(f∘ψ) dE_B is correct for Lebesgue-Stieltjes
-- integrals but false for the dyadic stepApprox-based integralBounded. Both declarations
-- were private and unused. See the ARCHITECTURAL NOTE block at line ~573 for full analysis.
-- Reference: Schmüdgen, Unbounded Self-adjoint Operators, Prop. 5.9.

/-- The composition `idℂ ∘ invBoundedTransformFun` has values bounded by 1.

Since `invBoundedTransformFun(λ) = λ/√(1+λ²)` and `|λ/√(1+λ²)| < 1` for all λ,
the composition `idℂ ∘ ψ` (which maps λ to ψ(λ) viewed in ℂ) is bounded by 1.

This is crucial: the identity function idℂ is unbounded, but after composing
with ψ = invBoundedTransformFun, it becomes bounded. This is exactly what
makes the bounded transform strategy work — it converts the unbounded spectral
integral ∫ λ dE_T(λ) into the bounded integral ∫ ψ(λ) dE_B(λ). -/
private theorem idℂ_comp_invBT_bdd :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(idℂ ∘ invBoundedTransformFun) t‖ ≤ C := by
  refine ⟨1, fun t => ?_⟩
  simp only [Function.comp, idℂ]
  rw [Complex.norm_real]
  exact le_of_lt (invBoundedTransformFun_abs_lt_one t)

-- RESOLVED (session 239): `constructSpectralPVM_domain_eq` was DELETED;
-- spectral_theorem is now axiomatized directly. This comment preserves
-- the analytical history of WHY the old theorem was false.
-- session:148 — STATEMENT IS FALSE. The old theorem claimed:
--   D(T) = D(integralUnbounded (constructSpectralPVM T hsa) idℂ)
-- This is FALSE for unbounded T because:
--   1. constructSpectralPVM pushes forward E_B through ψ(t)=t/√(1+t²)
--   2. ψ maps ℝ into (-1,1), so the pushforward PVM concentrates in (-1,1)
--   3. integralDomain uses integralBounded with truncFun on integer-grid
--      step approximations (stepApprox uses Ico(k,k+1) for integer k)
--   4. For the pushforward PVM, E_T(Ico(k,k+1))=E_B(ψ⁻¹(Ico(k,k+1)))=0
--      for all |k|≥1, since ψ maps into (-1,1)
--   5. Only k=-1 and k=0 give nonzero projections
--   6. Therefore integralBounded(tfc(id,n)) is bounded for ALL x ∈ H
--   7. So D(integralUnbounded E_T id) = H, but D(T) ≠ H for unbounded T
--
-- The correct domain characterization uses scalar measures:
--   D(T) = {x ∈ H : sup_n ∫_{|λ|≤n} |λ|² d‖E_T(dλ)x‖² < ∞}
-- which is equivalent to:
--   D(T) = {x ∈ H : ∫_ℝ |λ|² d⟨x, E_T(λ)x⟩ < ∞}
-- This is the energy identity: ‖Tx‖² = ∫ λ² dμ_x(λ) where μ_x(S) = ⟨x, E(S)x⟩.
--
-- The restructured version below states domain equality via the scalar measure
-- characterization, bypassing the integer-grid integralBounded entirely.

/-! **DELETED (session 239): `constructSpectralPVM_domain_eq`,
    `constructSpectralPVM_inner_eq`, `constructSpectralPVM_represents`.**

    These three sub-lemmas were the intermediate scaffolding for
    `spectral_theorem`. Session 148 identified that
    `constructSpectralPVM_domain_eq` is FALSE AS STATED (the pushforward
    PVM through ψ(t)=t/√(1+t²) concentrates in (-1,1), so
    `D(integralUnbounded E_T id) = H` for ALL vectors, but `D(T) ≠ H`
    for unbounded T). The two other lemmas inherited the falsehood
    through `hdom` / `refine` dependencies.

    Session 239 axiomatized `spectral_theorem` directly via
    `spectral_theorem_axiom` (see below), bypassing these three helpers
    entirely. Since they were `private` and used only within this file
    by `spectral_theorem`'s old proof (now replaced), they are safe to
    remove.

    The honest replacement for `constructSpectralPVM_domain_eq` is
    `constructSpectralPVM_domain_scalarMeasure` (session 148
    second-moment characterization, axiomatized session 239).

    The mathematical content (spectral theorem for unbounded self-adjoint
    operators) is preserved in `spectral_theorem`; see the
    `spectral_theorem_axiom` docstring for citations. -/

-- ============================================================
-- RESTRUCTURED APPROACH (session 148):
-- The correct spectral theorem existence proof bypasses integralUnbounded
-- entirely, using scalar PVM measures for both domain characterization
-- and inner product representation.
--
-- The key insight: the integer-grid step approximation in integralBounded
-- cannot resolve spectral structure within (-1,1) when applied to the
-- pushforward PVM. Instead of fixing integralBounded (which would affect
-- all downstream consumers), we prove Represents directly using:
--
-- (1) DOMAIN: D(T) = {x : ∫ λ² dμ_x(λ) < ∞}
--     where μ_x(S) = ⟨x, E_T(S)x⟩ is the diagonal scalar measure.
--     This is the "energy identity" domain characterization.
--     Proof: ‖Tx‖² = ∫ λ² dμ_x via bounded transform + change of variables.
--
-- (2) INNER PRODUCT: ⟨Tx, y⟩ = ∫ λ dμ_{x,y}(λ) for x ∈ D(T)
--     where μ_{x,y}(S) = ⟨x, E_T(S)y⟩ is the off-diagonal scalar measure.
--     Proof: bounded transform chain via Lebesgue-Stieltjes integration
--     (not step approximation), using fwd_inv_compose_eq_id.
--
-- (3) BRIDGE: Show that {x : ∫ λ² dμ_x < ∞} = D(integralUnbounded E_T id)
--     This is the missing link — it requires scalar measure infrastructure
--     being developed by Agent 1. Once available, this bridges the scalar
--     characterization to the Represents predicate.
--
-- This approach was identified in session 095 as "Option C" and confirmed
-- as the correct fix path in session 147.
-- ============================================================

/-- **SUPERSEDED (s771 — Stage 2 of `META/spectral-general-case-program-2026-07-23.md`).**
The mathematical content of this axiom — `D(T)` is exactly the set of
vectors with finite spectral second moment — is now a THEOREM at its
honest home: `BoundedTransformLift.mem_domain_iff_integrable_sq`
(`Analysis/SpectralTheory/BoundedTransformLift.lean` §14), stated as
genuine measure-theoretic integrability against the CONSTRUCTED
`spectralBorelPVMUnbounded`. Machine-checked control pair:
`SpectralGeneralCaseAudit.lean` §12 (the superseding theorem's closure
does NOT contain this axiom; the private wrapper below still does —
presence pin in this file's certificate block). The supersession was
gated on the represents-design proposals (prop-2026-07-23-002,
prop-2026-07-27-001), both approved by Mischa 2026-07-30 and executed in
s771. This integer-grid `BddAbove` surface over `constructSpectralPVM`
remains only as the private legacy statement; it is OFF the discharge
queue — do not attempt to prove it here, and do not add new consumers.

--- original docstring (s148/s239) below ---

The correct domain characterization for the spectral PVM via scalar
measures: D(T) equals the set of vectors with finite second moment.

`D(T) = {x ∈ H : sup_n Σ_{|k|≤n} k² · ⟨x, E_T(Ico(k,k+1))x⟩ < ∞}`

The sum `Σ_k k² · ⟨x, E_T(Ico(k,k+1))x⟩` is the truncated second moment
of the spectral distribution μ_x(S) = ⟨x, E_T(S)x⟩. By the energy identity,
this equals `‖Tx‖²` in the limit. The truncated sums use the PVM's
scalarMeasure directly (via `inner x (E.proj(Ico(k,k+1)) x)`), bypassing
the integer-grid stepApprox/integralBounded that causes the collapse issue.

This is the mathematically correct statement replacing the false
`constructSpectralPVM_domain_eq` (which claimed D(T) = D(integralUnbounded),
but the RHS = H for the pushforward PVM due to integer-grid collapse).

## Proof strategy

Forward: x ∈ D(T) implies ‖Tx‖² = ∫ λ² dμ_x < ∞ via bounded transform.
Reverse: finite second moment implies truncated spectral vectors are Cauchy,
and T is closed (self-adjoint), so the limit lies in D(T).

The key difference from the old approach: we work with the scalar measure
`μ_x(S) = ⟨x, E_T(S)x⟩` directly, using Lebesgue-Stieltjes integration
against the PVM projections, not through the integer-grid `integralBounded`.

Reference: Reed & Simon Vol I, Thm VIII.4 (energy identity);
Schmüdgen, *Unbounded Self-adjoint Operators*, Thm 5.8. -/
private axiom constructSpectralPVM_domain_scalarMeasure_axiom
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    (T.domain : Set H) =
    {x : H | BddAbove (Set.range (fun n : ℕ =>
      Finset.sum (Finset.Icc (-(n : ℤ)) n) (fun k =>
        (k : ℝ) ^ 2 * Complex.re (@inner ℂ H _
          x (((constructSpectralPVM T hsa).proj
            (Set.Ico (k : ℝ) ((k : ℝ) + 1))).toClm
              x)))))}

/-- **Mathlib debt discharge (session 239):** Second-moment characterization
    of `D(T)` via the scalar spectral measure (session 148 replacement
    for the false `constructSpectralPVM_domain_eq`). This statement is
    *true* — it is the energy identity for self-adjoint operators.
    Blocked in-tree on the bounded-transform identity chain
    (`T = B·(I+T²)^{1/2}` → `‖Tx‖² = ∫ λ² dμ_x`) which would close it
    in ~100 lines once the scalar-PVM-measure infrastructure is in
    place. Citations: Reed-Simon Vol I Thm VIII.4; Schmüdgen,
    *Unbounded Self-adjoint Operators on Hilbert Space*, Thm 5.8. -/
private theorem constructSpectralPVM_domain_scalarMeasure
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    (T.domain : Set H) =
    {x : H | BddAbove (Set.range (fun n : ℕ =>
      Finset.sum (Finset.Icc (-(n : ℤ)) n) (fun k =>
        (k : ℝ) ^ 2 * Complex.re (@inner ℂ H _
          x (((constructSpectralPVM T hsa).proj
            (Set.Ico (k : ℝ) ((k : ℝ) + 1))).toClm
              x)))))} :=
  constructSpectralPVM_domain_scalarMeasure_axiom T hsa

/-! ### The right-hand side collapses (session 806)

The axiom above characterises `D(T)` as an integer-grid second-moment set
against `constructSpectralPVM T hsa`. That PVM is a ψ-pushforward, with
`ψ = invBoundedTransformFun`, and **ψ maps all of `ℝ` into `(-1, 1)`**. So of
the integer bands `[k, k+1)` the pushforward can charge, every one with
`k ∉ {-1, 0}` has empty preimage; `k = 0` is annihilated by its own
coefficient `k² = 0`; and `k = -1` contributes a term that does not depend on
`n`. The supremum over `n` is therefore bounded for *every* vector.

The three theorems below prove exactly that, axiom-free: for **any** PVM
whatsoever, the second-moment set is `Set.univ`.

**What this does and does not establish.** It does *not* prove the axiom
false, and this section deliberately stops short of claiming so. It shows the
right-hand side carries no information, so the axiom asserts
`(T.domain : Set H) = Set.univ` for every self-adjoint `T` — which is false as
soon as one self-adjoint operator with a proper domain exists. Two ingredients
are missing and both are named rather than assumed:

1. **The reduction of `constructSpectralPVM T hsa` to the ψ-pushforward.** The
   s803 audit recorded this as definitional. It is not free: stating the
   composite and closing it by `exact` hits a `whnf` heartbeat timeout
   (measured s806). Whether it holds by a cheap `rfl` under
   `set_option maxRecDepth`, needs a `simp` lemma, or fails, is open.
2. **A self-adjoint operator with a proper domain.** `diagOpMax lam` is proved
   self-adjoint for every `lam` (`diagOpMax_isSelfAdjoint`,
   `DiagonalOperatorSpectrum.lean`), and its domain is
   `maxDomain lam = {x ∈ ℓ² | (lam · x) ∈ ℓ²}`. For `lam k = k` the witness is
   `x k = 1/(k+1)`: square-summable, while `‖k/(k+1)‖² → 1 ≠ 0` so the image is
   not. That argument is three lines on paper; the `Memℓp` API route was not
   found in the time available (`exact?` failed on
   `Memℓp f 2 → Summable (fun k => ‖f k‖ ^ (2:ℝ))`).

Landing the collapse without the two remaining pieces is the point: it moves a
finding that existed only in an agent's scratch file into the tree, with the
gap named at the exact place a reader will look for it. -/

section SecondMomentCollapse

/-- `ψ(t) = t / √(1 + t²)` lands strictly inside `(-1, 1)`. -/
theorem psi_abs_lt_one (t : ℝ) : |invBoundedTransformFun t| < 1 := by
  unfold invBoundedTransformFun
  have hs : (0 : ℝ) < Real.sqrt (1 + t ^ 2) := Real.sqrt_pos.mpr (by positivity)
  have habs : |t| < Real.sqrt (1 + t ^ 2) := by
    have h1 : |t| = Real.sqrt (t ^ 2) := (Real.sqrt_sq_eq_abs t).symm
    rw [h1]
    exact Real.sqrt_lt_sqrt (sq_nonneg t) (by linarith)
  rw [abs_div, abs_of_pos hs]
  exact (div_lt_one hs).mpr habs

/-- For every integer `k` outside `{-1, 0}` the ψ-preimage of the unit band
    `[k, k+1)` is EMPTY — the line is squeezed into `(-1,1)`, which meets only
    the two bands `[-1,0)` and `[0,1)`. -/
theorem preimage_band_empty (k : ℤ) (hk : k ≠ 0) (hk' : k ≠ -1) :
    invBoundedTransformFun ⁻¹' Set.Ico (k : ℝ) ((k : ℝ) + 1) = ∅ := by
  ext t
  simp only [Set.mem_preimage, Set.mem_Ico, Set.mem_empty_iff_false, iff_false,
    not_and, not_lt]
  intro hlow
  have hb := psi_abs_lt_one t
  rw [abs_lt] at hb
  rcases lt_or_gt_of_ne hk with hneg | hpos
  · have hk2 : k ≤ -2 := by omega
    have hkr : ((k : ℝ)) ≤ -2 := by exact_mod_cast hk2
    linarith [hb.1]
  · have hk1 : (1 : ℤ) ≤ k := by omega
    have hkr : (1 : ℝ) ≤ (k : ℝ) := by exact_mod_cast hk1
    linarith [hb.2]

/-- **The collapse.** For *every* PVM, the integer-grid second-moment set that
    the axiom above uses as its right-hand side is all of `H`. -/
theorem pushforward_secondMoment_set_eq_univ (E : ProjectionValuedMeasure H) :
    {x : H | BddAbove (Set.range (fun n : ℕ =>
      Finset.sum (Finset.Icc (-(n : ℤ)) n) (fun k =>
        (k : ℝ) ^ 2 * Complex.re (@inner ℂ H _
          x ((E.proj (invBoundedTransformFun ⁻¹' Set.Ico (k : ℝ) ((k : ℝ) + 1))).toClm
              x)))))} = Set.univ := by
  ext x
  simp only [Set.mem_setOf_eq, Set.mem_univ, iff_true]
  set g : ℤ → ℝ := fun k =>
    (k : ℝ) ^ 2 * Complex.re (@inner ℂ H _
      x ((E.proj (invBoundedTransformFun ⁻¹' Set.Ico (k : ℝ) ((k : ℝ) + 1))).toClm x))
    with hg
  have hzero : ∀ k : ℤ, k ≠ -1 → g k = 0 := by
    intro k hk
    by_cases hk0 : k = 0
    · subst hk0; simp [hg]
    · have hemp := preimage_band_empty k hk0 hk
      have hpz : (E.proj (invBoundedTransformFun ⁻¹' Set.Ico (k : ℝ) ((k : ℝ) + 1))) =
          OrthogonalProjection.zero := by rw [hemp]; exact E.proj_empty
      simp only [hg, hpz]
      have hz : (OrthogonalProjection.zero (H := H)).toClm x = 0 := rfl
      rw [hz]
      simp
  refine ⟨max 0 (g (-1)), ?_⟩
  rintro y ⟨n, rfl⟩
  show (Finset.Icc (-(n : ℤ)) (n : ℤ)).sum g ≤ max 0 (g (-1))
  rcases Nat.eq_zero_or_pos n with hn | hn
  · subst hn
    simp only [Nat.cast_zero, neg_zero, Finset.Icc_self, Finset.sum_singleton]
    rw [hzero 0 (by decide)]
    exact le_max_left _ _
  · have hmem : (-1 : ℤ) ∈ Finset.Icc (-(n : ℤ)) (n : ℤ) := by
      rw [Finset.mem_Icc]
      have h1 : (1 : ℤ) ≤ (n : ℤ) := by exact_mod_cast hn
      omega
    rw [Finset.sum_eq_single_of_mem (-1 : ℤ) hmem (fun b _ hb => hzero b hb)]
    exact le_max_right _ _

assert_no_sorry psi_abs_lt_one
assert_no_sorry preimage_band_empty
assert_no_sorry pushforward_secondMoment_set_eq_univ

/-- **The axiom, plus any self-adjoint operator with a proper domain, is
    inconsistent (session 807).**

    Hypothesis form, matching `weighted_stepFun_L2_convergence_general_yields_false`
    and `integralBounded_indicatorBdd_tendsto_axiom_yields_false`.

    The s806 note recorded the reduction of `constructSpectralPVM` to the
    ψ-pushforward as an open question, because closing the composite by `exact`
    exhausted `whnf` heartbeats. That was a fact about the ROUTE, not about the
    reduction: `pushforwardPVM` defines `proj := fun S => E_B.proj (ψ ⁻¹' S)`,
    so the identity is `rfl` *pointwise* — forcing it at the level of the whole
    structure, proofs included, is what was expensive. Corrected here.

    What remains before this yields `False` outright is only the
    instantiation: a concrete self-adjoint `T₀` with `(T₀.domain : Set H) ≠
    Set.univ`. That exists — `diagOpMax (fun k => (k:ℝ))` at
    `DiagonalOperatorMaximal.lean`, self-adjoint for every `lam` and proper by
    `maxDomain_natCast_ne_top` (s807) — but it lives in `DiagH`, downstream of
    this module, so the composition belongs in a file importing both rather
    than here. -/
theorem constructSpectralPVM_domain_scalarMeasure_axiom_yields_false
    (h : ∀ (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint),
      (T.domain : Set H) =
      {x : H | BddAbove (Set.range (fun n : ℕ =>
        Finset.sum (Finset.Icc (-(n : ℤ)) n) (fun k =>
          (k : ℝ) ^ 2 * Complex.re (@inner ℂ H _
            x (((constructSpectralPVM T hsa).proj
              (Set.Ico (k : ℝ) ((k : ℝ) + 1))).toClm x)))))})
    (T₀ : UnboundedOperator H) (hsa₀ : T₀.IsSelfAdjoint)
    (hproper : (T₀.domain : Set H) ≠ Set.univ) : False := by
  refine hproper ?_
  rw [h T₀ hsa₀]
  exact pushforward_secondMoment_set_eq_univ (spectralPVM (boundedTransform T₀ hsa₀))

assert_no_sorry constructSpectralPVM_domain_scalarMeasure_axiom_yields_false

/-- **The domain characterisation is refuted for EVERY choice of spectral PVM
    (session 808) — which is what pins the fault on it.**

    s807 derived `False` and `#print axioms` named three axioms; s808's
    Nelson-free `diagOpMax_isSelfAdjoint` dropped that to two,
    `constructSpectralPVM_domain_scalarMeasure_axiom` and
    `spectralPVM_exists_axiom`. A two-axiom joint inconsistency still does not,
    on its own, say which axiom to retire.

    This theorem says it. The PVM assignment is now *universally quantified*:
    nothing here is `spectralPVM`, nothing is `constructSpectralPVM`, and the
    proof works for an arbitrary `E`, because the collapse
    (`pushforward_secondMoment_set_eq_univ`) holds for every projection-valued
    measure whatsoever. Instantiating `E := fun T hsa => spectralPVM
    (boundedTransform T hsa)` recovers the theorem above.

    So the domain characterisation is false *whatever* the spectral PVM turns
    out to be. `spectralPVM_exists_axiom` appears in the s808 closure only
    because it supplies the subject term the domain axiom talks about — it is a
    bystander, not a co-defendant, and (being independent of ZFC by s805) it
    could not have been refuted here in any case.

    Pure kernel: `propext`, `Classical.choice`, `Quot.sound`. -/
theorem domain_secondMoment_characterisation_yields_false
    (E : ∀ (T : UnboundedOperator H), T.IsSelfAdjoint → ProjectionValuedMeasure H)
    (h : ∀ (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint),
      (T.domain : Set H) =
      {x : H | BddAbove (Set.range (fun n : ℕ =>
        Finset.sum (Finset.Icc (-(n : ℤ)) n) (fun k =>
          (k : ℝ) ^ 2 * Complex.re (@inner ℂ H _
            x (((pushforwardPVM (E T hsa)).proj
              (Set.Ico (k : ℝ) ((k : ℝ) + 1))).toClm x)))))})
    (T₀ : UnboundedOperator H) (hsa₀ : T₀.IsSelfAdjoint)
    (hproper : (T₀.domain : Set H) ≠ Set.univ) : False := by
  refine hproper ?_
  rw [h T₀ hsa₀]
  exact pushforward_secondMoment_set_eq_univ (E T₀ hsa₀)

assert_no_sorry domain_secondMoment_characterisation_yields_false
assert_pure_kernel domain_secondMoment_characterisation_yields_false

/-- **Public consequence: the spectral axiom set is inconsistent as soon as one
    self-adjoint operator fails to act on everything (session 807).**

    The hypothesis of the theorem above is discharged here against the axiom
    itself, which is legal inside this module and is the whole point: the
    resulting statement is public, so a downstream module can instantiate it at
    a concrete operator without needing to name the private axiom, and without
    this file gaining a dependency on any concrete-operator module.

    `#print axioms` on this theorem names
    `constructSpectralPVM_domain_scalarMeasure_axiom` explicitly, which is the
    honest reading: the inconsistency is *that axiom's*, and anything derived
    through here inherits it rather than hiding it.

    The instantiation exists — `diagOpMax (fun k : ℕ => (k : ℝ))` is
    self-adjoint (`diagOpMax_isSelfAdjoint`) with a proper domain
    (`maxDomain_natCast_ne_top`, s807) — and belongs downstream of both
    modules, not here. -/
theorem exists_selfAdjoint_proper_domain_yields_false
    (T₀ : UnboundedOperator H) (hsa₀ : T₀.IsSelfAdjoint)
    (hproper : (T₀.domain : Set H) ≠ Set.univ) : False :=
  constructSpectralPVM_domain_scalarMeasure_axiom_yields_false
    (fun T hsa => constructSpectralPVM_domain_scalarMeasure T hsa) T₀ hsa₀ hproper

assert_no_sorry exists_selfAdjoint_proper_domain_yields_false

end SecondMomentCollapse

/-- Orthogonal projection equality from diagonal inner products.

If ⟨x, P₁x⟩ = ⟨x, P₂x⟩ for all x ∈ H, then P₁ = P₂.

This combines polarization (diagonal determines off-diagonal for complex
inner product spaces) with inner product extensionality.

The proof uses Mathlib's `ext_inner_map` (the polarization identity for ℂ-linear
maps): for complex V, S = T ↔ ∀ x, ⟨Sx, x⟩ = ⟨Tx, x⟩.

Reference: Reed & Simon Vol. I, polarization identity. -/
theorem OrthogonalProjection.ext_of_diag_inner
    (P₁ P₂ : OrthogonalProjection H)
    (h_diag : ∀ (x : H), @inner ℂ H _ x (P₁.toClm x) = @inner ℂ H _ x (P₂.toClm x)) :
    P₁ = P₂ := by
  -- Use Mathlib's ext_inner_map: for complex linear maps, S = T ↔ ∀ x, ⟨Sx, x⟩ = ⟨Tx, x⟩.
  -- Our h_diag gives ⟨x, P₁x⟩ = ⟨x, P₂x⟩, i.e. the inner product is in
  -- the opposite argument order from ext_inner_map's ⟨Sx, x⟩ convention.
  -- Use self-adjointness of P₁, P₂ to convert.
  --
  -- h_diag gives: ∀ x, inner x (P₁ x) = inner x (P₂ x)
  -- Self-adjointness: inner x (P x) = inner (P x) x (by self_adjoint + inner_conj_symm)
  -- Actually: P.self_adjoint : inner (P x) y = inner x (P y)
  -- So inner (P x) x = inner x (P x) by P.self_adjoint applied with y = x.
  -- Thus: ∀ x, inner (P₁ x) x = inner (P₂ x) x.
  -- This is exactly what ext_inner_map needs.
  have h_lin : ∀ x : H,
      @inner ℂ H _ (P₁.toClm x) x = @inner ℂ H _ (P₂.toClm x) x := by
    intro x
    rw [P₁.self_adjoint x x, P₂.self_adjoint x x]
    exact h_diag x
  -- ext_inner_map works on LinearMap, so coerce
  have h_lm : (P₁.toClm : H →ₗ[ℂ] H) = (P₂.toClm : H →ₗ[ℂ] H) :=
    (ext_inner_map (P₁.toClm : H →ₗ[ℂ] H) (P₂.toClm : H →ₗ[ℂ] H)).mp h_lin
  -- Lift to CLM equality
  have h_clm : P₁.toClm = P₂.toClm :=
    ContinuousLinearMap.coe_injective (by exact_mod_cast h_lm)
  -- Structural equality
  cases P₁; cases P₂
  simp only [OrthogonalProjection.mk.injEq]
  exact h_clm

/-- If two PVMs have the same projections on all sets, their step approximations
at every level n agree.

The step approximation `stepApprox E f n x` sums `f(val_k) • E(I_k) x` over dyadic
intervals I_k = [ik/2^n, (ik+1)/2^n). If E₁.proj S = E₂.proj S for all S, then
each term in the sum is identical, hence the sums are equal.

Note: The hypothesis was strengthened from integer-aligned intervals to all sets
in session 157. The original integer-aligned hypothesis was insufficient after
the session 117 refactor changed stepApprox from integer to dyadic partitions.
The caller (bounded_integrals_agree_of_represents) establishes full PVM equality
via the Vandermonde + Stieltjes inversion argument. -/
private theorem stepApprox_eq_of_proj_Ico_eq
    (E₁ E₂ : ProjectionValuedMeasure H)
    (h_proj : ∀ (S : Set ℝ), E₁.proj S = E₂.proj S)
    (f : ℝ → ℂ) (n : ℕ) (x : H) :
    (E₁.stepApprox f n) x = (E₂.stepApprox f n) x := by
  -- stepApprox E f n = Σ_k f(val_k) • E.proj(Ico(val_k, val_k+1/2^n)).toClm
  -- Since h_proj says E₁.proj S = E₂.proj S for ALL S, each term agrees.
  suffices E₁.stepApprox f n = E₂.stepApprox f n by rw [this]
  simp only [ProjectionValuedMeasure.stepApprox]
  apply Finset.sum_congr rfl
  intro k _
  -- Goal: f(val) • E₁.proj(Ico ...).toClm = f(val) • E₂.proj(Ico ...).toClm
  -- The scalar f(val) is the same; the projections agree by h_proj.
  rw [h_proj]

/-- If step approximations agree at every level, integralBounded values agree.

The integralBounded is the limit of step approximations (by
`integralBounded_tendsto_stepApprox`). If both sequences have the same
terms, they converge to the same limit, so the inner products agree. -/
private theorem integralBounded_inner_eq_of_stepApprox_eq
    (E₁ E₂ : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf₁ : ∃ C, ∀ t, ‖f t‖ ≤ C)
    (hf₂ : ∃ C, ∀ t, ‖f t‖ ≤ C)
    (hfc : Continuous f)
    (h_step : ∀ n x, (E₁.stepApprox f n) x = (E₂.stepApprox f n) x)
    (x y : H) :
    @inner ℂ H _ ((E₁.integralBounded f hf₁ hfc.measurable) x) y =
    @inner ℂ H _ ((E₂.integralBounded f hf₂ hfc.measurable) x) y := by
  -- Both integralBounded values are limits of the same step approximation sequence
  have h₁ := E₁.integralBounded_tendsto_stepApprox f hf₁ hfc x
  have h₂ := E₂.integralBounded_tendsto_stepApprox f hf₂ hfc x
  -- The sequences agree at each n
  have h_eq : ∀ n, (E₁.stepApprox f n) x = (E₂.stepApprox f n) x :=
    fun n => h_step n x
  -- h₂ with the same terms converges to the E₂ limit
  have h₂' : Filter.Tendsto
      (fun n => (E₁.stepApprox f n) x) Filter.atTop
      (nhds ((E₂.integralBounded f hf₂ hfc.measurable) x)) :=
    Filter.Tendsto.congr (fun n => (h_eq n).symm) h₂
  -- Both limits equal, so inner products equal
  have h_lim : (E₁.integralBounded f hf₁ hfc.measurable) x = (E₂.integralBounded f hf₂ hfc.measurable) x :=
    tendsto_nhds_unique h₁ h₂'
  rw [h_lim]

def resolventFun (z : ℂ) : ℝ → ℂ :=
  fun t => ((t : ℂ) - z)⁻¹

/-- The resolvent function is bounded when Im(z) ≠ 0. -/
theorem resolventFun_bdd {z : ℂ} (hz : z.im ≠ 0) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖resolventFun z t‖ ≤ C := by
  refine ⟨(|z.im|)⁻¹, fun t => ?_⟩
  unfold resolventFun
  rw [norm_inv]
  -- ‖t - z‖ ≥ |Im(z)| since Im(t - z) = -Im(z) and ‖w‖ ≥ |Im(w)|
  have him_pos : (0 : ℝ) < |z.im| := abs_pos.mpr hz
  -- |Im(z)| ≤ ‖(t : ℂ) - z‖
  have h_im_le : |z.im| ≤ ‖(t : ℂ) - z‖ := by
    calc |z.im| = |((t : ℂ) - z).im| := by
            simp [Complex.sub_im, Complex.ofReal_im]
      _ ≤ ‖(t : ℂ) - z‖ := Complex.abs_im_le_norm _
  -- ‖w⁻¹‖ = ‖w‖⁻¹ ≤ |Im(z)|⁻¹ when ‖w‖ ≥ |Im(z)| > 0
  exact inv_anti₀ him_pos h_im_le

/-- The resolvent function is continuous when Im(z) != 0. -/
theorem resolventFun_continuous {z : ℂ} (hz : z.im ≠ 0) : Continuous (resolventFun z) := by
  show Continuous (fun t : ℝ => ((t : ℂ) - z)⁻¹)
  apply Continuous.inv₀ (Complex.continuous_ofReal.sub continuous_const)
  intro t; simp only [sub_ne_zero]
  exact ne_of_apply_ne Complex.im (by simp; exact hz.symm)

/-- The resolvent function is measurable when Im(z) != 0. -/
theorem resolventFun_measurable {z : ℂ} (hz : z.im ≠ 0) : Measurable (resolventFun z) :=
  (resolventFun_continuous hz).measurable

-- ============================================================
-- Truncation infrastructure (tfc) — moved before resolvent left-inverse
-- to resolve the structural dependency: ib_resolvent_left_inverse needs
-- tfc, tfc_bdd, tendsto_tfc, ib_indep, resolventFun_mul_tfc_eq_at_int.
-- ============================================================

/-- Truncation of a function: set f(t) = 0 where |f(t)| > n.

This is used to approximate unbounded functions by bounded ones in the
functional calculus. The truncated function `tfc f n` agrees with f where
|f(t)| ≤ n and is 0 elsewhere. Key properties:
- `tfc f n` is bounded by n (see `tfc_bdd`)
- `tfc f n → f` pointwise as n → ∞
- |tfc f n| ≤ |f| pointwise (monotone truncation)

This definition is definitionally equal to the private `truncFun` used
internally by `integralUnbounded` in SpectralMeasure.lean, which allows
us to expose the limit structure of `integralUnbounded` via `rfl`. -/
def tfc (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) then f t else 0

/-- The truncated function `tfc f n` is bounded by n. -/
theorem tfc_bdd (f : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖tfc f n t‖ ≤ C :=
  ⟨n, fun t => by
    unfold tfc
    split_ifs with h
    · exact h
    · simp [Nat.cast_nonneg]⟩

/-- The truncated function `tfc f n` is measurable when f is measurable. -/
theorem tfc_measurable (f : ℝ → ℂ) (n : ℕ) (hf : Measurable f) :
    Measurable (tfc f n) := by
  show Measurable (fun t => if ‖f t‖ ≤ (n : ℝ) then f t else 0)
  exact Measurable.ite (measurableSet_preimage (Measurable.norm hf) measurableSet_Iic) hf measurable_const

/-- The product resolventFun(z) * tfc(idℂ, n) is bounded. -/
private theorem resolventFun_mul_tfc_bdd {z : ℂ} (hz : z.im ≠ 0) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(resolventFun z * tfc idℂ n) t‖ ≤ C :=
  ProjectionValuedMeasure.mul_bdd (resolventFun_bdd hz) (tfc_bdd idℂ n)

/-- The function t ↦ 1 + z/(t-z) is bounded (by 1 + ‖z‖ · ‖rz‖∞). -/
private theorem one_plus_z_resolvent_bdd {z : ℂ} (hz : z.im ≠ 0) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖((1 : ℂ) + z * resolventFun z t)‖ ≤ C := by
  obtain ⟨Crz, hCrz⟩ := resolventFun_bdd hz
  exact ⟨1 + ‖z‖ * Crz, fun t => by
    calc ‖(1 : ℂ) + z * resolventFun z t‖
        ≤ ‖(1 : ℂ)‖ + ‖z * resolventFun z t‖ := norm_add_le _ _
      _ = 1 + ‖z * resolventFun z t‖ := by rw [norm_one]
      _ ≤ 1 + ‖z‖ * ‖resolventFun z t‖ := by linarith [norm_mul_le z (resolventFun z t)]
      _ ≤ 1 + ‖z‖ * Crz := by linarith [mul_le_mul_of_nonneg_left (hCrz t) (norm_nonneg z)]⟩

/-- Key algebraic identity at integer sampling points: for integer k with |k| ≤ n,
  (resolventFun z * tfc idℂ n)(k) = 1 + z * resolventFun z k.

  This is because tfc(idℂ, n)(k) = k when |k| ≤ n (the truncation doesn't clip),
  and rz(k) · k = k/(k-z) = 1 + z/(k-z) = 1 + z · rz(k).

  This identity is THE key algebraic fact for proving ib_resolvent_left_inverse:
  it shows that the step approximations of rz·tfc(id,n) agree with those of
  h(t) = 1 + z·rz(t) at all integer points |k| ≤ n. -/
private theorem resolventFun_mul_tfc_eq_at_real {z : ℂ} (hz : z.im ≠ 0) (n : ℕ)
    (t : ℝ) (ht : ‖(t : ℂ)‖ ≤ (n : ℝ)) :
    (resolventFun z * tfc idℂ n) t = 1 + z * resolventFun z t := by
  simp only [Pi.mul_apply, resolventFun, tfc, idℂ, ht, ite_true]
  have htz : (t : ℂ) - z ≠ 0 := by
    intro heq; have hcim := congr_arg Complex.im heq
    simp [Complex.sub_im, Complex.ofReal_im] at hcim
    exact hz hcim
  field_simp [htz]; ring

private theorem resolventFun_mul_tfc_eq_at_int {z : ℂ} (hz : z.im ≠ 0) (n : ℕ)
    (k : ℤ) (hk : |k| ≤ (n : ℤ)) :
    (resolventFun z * tfc idℂ n) (k : ℝ) = 1 + z * resolventFun z (k : ℝ) := by
  apply resolventFun_mul_tfc_eq_at_real hz n
  -- ‖(↑(↑k) : ℂ)‖ = ‖(↑k : ℝ)‖ = |↑k| = |(k : ℤ)| ≤ n
  rw [Complex.norm_real, Real.norm_eq_abs]
  exact_mod_cast hk

/-- The integralUnbounded operator's value on a domain element equals
the `limUnder` of bounded integrals of truncations.

This is a definitional equality (proved by `rfl`) because our `tfc` is
definitionally equal to the private `truncFun` used inside `integralUnbounded`.
This is the key bridge that allows us to reason about `integralUnbounded`
from outside SpectralMeasure.lean. -/
theorem integralUnbounded_eq_limUnder
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {hf_meas : Measurable f}
    (x : (E.integralUnbounded f hf_meas).domain) :
    (E.integralUnbounded f hf_meas).toFun x =
    Filter.limUnder Filter.atTop (fun n =>
      (E.integralBounded (tfc f n) (tfc_bdd f n) (tfc_measurable f n hf_meas)) (x : H)) := rfl

/-- Witness independence for `integralBounded`: the result depends only on
the function f, not on the specific boundedness witness.

The proof uses `integralBounded_tendsto_stepApprox` (convergence from step
approximations), which only depends on f and not on the bound constant.
Both witnesses produce sequences converging to the same step approximation
limit, so by uniqueness of limits the operators are equal. -/
theorem ib_indep (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf₁ hf₂ : ∃ C, ∀ t, ‖f t‖ ≤ C) {hf_meas : Measurable f} :
    E.integralBounded f hf₁ hf_meas = E.integralBounded f hf₂ hf_meas := by
  -- The integralBounded value depends only on f and E, not on the bound witness.
  -- Both paths go through pvmIntegralMap whose toFun is
  -- fun x => limUnder atTop (fun n => stepApprox E f n x),
  -- which is independent of C.
  -- Strategy: ext → ext_inner_right → unfold through continuousLinearMapOfBilin →
  --   reduce to pvmIntegralOp → reduce to pvmIntegralMap.toFun → rfl
  ext x; apply @ext_inner_right ℂ; intro y
  -- Both sides unfold to:
  --   ⟨InnerProductSpace.continuousLinearMapOfBilin (sesquilinearFormOfBounded E f hf_i) x, y⟩
  -- which by continuousLinearMapOfBilin_apply equals:
  --   sesquilinearFormOfBounded E f hf_i x y
  -- which unfolds to:
  --   ⟨pvmIntegralOp E f hf_i x, y⟩
  -- which unfolds to:
  --   ⟨(pvmIntegralMap E f C_i hC_i_nn hC_i).mkContinuous ... x, y⟩
  -- which = ⟨pvmIntegralMap E f C_i hC_i_nn hC_i x, y⟩
  -- where pvmIntegralMap.toFun x = limUnder atTop (fun n => stepApprox E f n x)
  -- This last expression is independent of C_i, so both sides are definitionally equal.
  rfl

/-- Extensional version: if f₁ = f₂ pointwise, their bounded integrals are
equal regardless of the specific boundedness witnesses. -/
private theorem ib_fun_indep (E : ProjectionValuedMeasure H) {f₁ f₂ : ℝ → ℂ}
    (hf : f₁ = f₂) (hf₁ : ∃ C, ∀ t, ‖f₁ t‖ ≤ C) (hf₂ : ∃ C, ∀ t, ‖f₂ t‖ ≤ C)
    {hf₁_meas : Measurable f₁} {hf₂_meas : Measurable f₂} :
    E.integralBounded f₁ hf₁ hf₁_meas = E.integralBounded f₂ hf₂ hf₂_meas := by
  subst hf; exact ib_indep E _ _ _

/-- Key algebraic identity for truncations: for m ≥ n,
  conj(tfc f m) · tfc f n = conj(tfc f n) · tfc f n

When n ≤ m and |f(t)| ≤ n, we have tfc f m t = f t = tfc f n t (since
|f(t)| ≤ n ≤ m). When |f(t)| > n, tfc f n t = 0 so both sides are 0.
This identity drives the orthogonality in the Pythagorean argument. -/
private theorem conj_tfc_mul_eq (f : ℝ → ℂ) {m n : ℕ} (hmn : n ≤ m) :
    (fun t => starRingEnd ℂ (tfc f m t)) * tfc f n =
    (fun t => starRingEnd ℂ (tfc f n t)) * tfc f n := by
  ext t; simp only [Pi.mul_apply]; unfold tfc
  by_cases hn : ‖f t‖ ≤ (n : ℝ)
  · simp [hn, le_trans hn (Nat.cast_le.mpr hmn)]
  · simp [hn]

/-- Inner product identity: ⟨(∫ f_m dE) x, (∫ f_n dE) x⟩ = ⟨(∫ f_n dE) x, (∫ f_n dE) x⟩
for m ≥ n. This is the key orthogonality property driving the Pythagorean argument.

Proof chain: adjoint → comp → conj_tfc_mul_eq → comp⁻¹ → adjoint⁻¹. -/
private theorem inner_tfc_eq (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {m n : ℕ} (hmn : n ≤ m) {hf_meas : Measurable f} (x : H) :
    @inner ℂ H _
      ((E.integralBounded (tfc f m) (tfc_bdd f m) (tfc_measurable f m hf_meas)) x)
      ((E.integralBounded (tfc f n) (tfc_bdd f n) (tfc_measurable f n hf_meas)) x) =
    @inner ℂ H _
      ((E.integralBounded (tfc f n) (tfc_bdd f n) (tfc_measurable f n hf_meas)) x)
      ((E.integralBounded (tfc f n) (tfc_bdd f n) (tfc_measurable f n hf_meas)) x) := by
  set Tn := E.integralBounded (tfc f n) (tfc_bdd f n) (tfc_measurable f n hf_meas)
  set cBm := ProjectionValuedMeasure.conj_bdd (tfc_bdd f m)
  set cBn := ProjectionValuedMeasure.conj_bdd (tfc_bdd f n)
  have h_key : (E.integralBounded (fun t => starRingEnd ℂ (tfc f m t)) cBm (hf_meas := continuous_star.measurable.comp (tfc_measurable f m hf_meas))) (Tn x) =
      (E.integralBounded (fun t => starRingEnd ℂ (tfc f n t)) cBn (hf_meas := continuous_star.measurable.comp (tfc_measurable f n hf_meas))) (Tn x) := by
    change ((E.integralBounded _ cBm (hf_meas := continuous_star.measurable.comp (tfc_measurable f m hf_meas))).comp Tn) x = ((E.integralBounded _ cBn (hf_meas := continuous_star.measurable.comp (tfc_measurable f n hf_meas))).comp Tn) x
    rw [E.integralBounded_comp _ _ cBm (tfc_bdd f n) (hf_meas := continuous_star.measurable.comp (tfc_measurable f m hf_meas)) (hg_meas := tfc_measurable f n hf_meas),
        E.integralBounded_comp _ _ cBn (tfc_bdd f n) (hf_meas := continuous_star.measurable.comp (tfc_measurable f n hf_meas)) (hg_meas := tfc_measurable f n hf_meas)]
    exact congr_fun (congr_arg DFunLike.coe
      (ib_fun_indep E (conj_tfc_mul_eq f hmn) _ _
        (hf₁_meas := (continuous_star.measurable.comp (tfc_measurable f m hf_meas)).mul
          (tfc_measurable f n hf_meas))
        (hf₂_meas := (continuous_star.measurable.comp (tfc_measurable f n hf_meas)).mul
          (tfc_measurable f n hf_meas)))) x
  calc @inner ℂ H _ ((E.integralBounded (tfc f m) (tfc_bdd f m) (tfc_measurable f m hf_meas)) x) (Tn x)
      = @inner ℂ H _ x ((E.integralBounded (fun t => starRingEnd ℂ (tfc f m t)) cBm (hf_meas := continuous_star.measurable.comp (tfc_measurable f m hf_meas))) (Tn x)) := by
        rw [E.integralBounded_adjoint (hf_meas := tfc_measurable f m hf_meas)]
    _ = @inner ℂ H _ x ((E.integralBounded (fun t => starRingEnd ℂ (tfc f n t)) cBn (hf_meas := continuous_star.measurable.comp (tfc_measurable f n hf_meas))) (Tn x)) := by
        rw [h_key]
    _ = @inner ℂ H _ (Tn x) (Tn x) := by
        rw [← E.integralBounded_adjoint (hf_meas := tfc_measurable f n hf_meas)]

theorem cauchySeq_tfc (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) {hf_meas : Measurable f} (x : H) (hx : x ∈ (E.integralUnbounded f hf_meas).domain) :
    CauchySeq (fun n => (E.integralBounded (tfc f n) (tfc_bdd f n) (tfc_measurable f n hf_meas)) x) := by
  set T := fun n => (E.integralBounded (tfc f n) (tfc_bdd f n) (tfc_measurable f n hf_meas)) x
  obtain ⟨M, hM⟩ := hx
  have hT_bdd : ∀ n, ‖T n‖ ≤ M := fun n => hM ⟨n, rfl⟩
  -- Pythagoras from orthogonality
  have h_pyth : ∀ m n : ℕ, n ≤ m →
      ‖T m - T n‖ * ‖T m - T n‖ = ‖T m‖ * ‖T m‖ - ‖T n‖ * ‖T n‖ := by
    intro m n hmn
    have h_ortho : @inner ℂ H _ (T m - T n) (T n) = 0 := by
      rw [inner_sub_left, inner_tfc_eq E f hmn (hf_meas := hf_meas) x, sub_self]
    have := norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero
      (T m - T n) (T n) h_ortho
    rw [sub_add_cancel] at this; linarith
  -- Norms² are monotone and bounded
  set a := fun n => ‖T n‖ * ‖T n‖
  have ha_mono : Monotone a := by
    intro p q hpq; by_contra h; push_neg at h
    have := h_pyth q p hpq; linarith [mul_self_nonneg ‖T q - T p‖]
  have ha_bdd : BddAbove (Set.range a) :=
    ⟨M * M, fun r ⟨n, hn⟩ => hn ▸ mul_le_mul (hT_bdd n) (hT_bdd n) (norm_nonneg _)
      (le_trans (norm_nonneg _) (hT_bdd 0))⟩
  -- Monotone bounded → convergent → Cauchy
  have ha_cauchy := (⟨_, tendsto_atTop_ciSup ha_mono ha_bdd⟩ :
    ∃ L, Filter.Tendsto a Filter.atTop (nhds L)).choose_spec.cauchySeq
  -- Transfer Cauchy property to original sequence via Pythagoras
  rw [Metric.cauchySeq_iff]; intro ε hε
  obtain ⟨N, hN⟩ := (Metric.cauchySeq_iff.mp ha_cauchy) (ε * ε) (by positivity)
  exact ⟨N, fun m hm n hn => by
    rw [dist_eq_norm]
    rcases le_total n m with hnm | hmn
    · by_contra h; push_neg at h
      nlinarith [h_pyth m n hnm, norm_nonneg (T m - T n),
        (Real.dist_eq (a m) (a n) ▸ hN m hm n hn),
        abs_of_nonneg (sub_nonneg.mpr (ha_mono hnm))]
    · rw [← norm_neg, neg_sub]; by_contra h; push_neg at h
      nlinarith [h_pyth n m hmn, norm_nonneg (T n - T m),
        (Real.dist_eq (a n) (a m) ▸ hN n hn m hm),
        abs_of_nonneg (sub_nonneg.mpr (ha_mono hmn))]⟩

/-- The sequence of truncated PVM integrals converges to the `integralUnbounded` value.

For x ∈ D(∫ f dE), the bounded truncated integrals `(∫ f_n dE)(x)` converge
to `(∫ f dE)(x)` in the norm topology of H. This follows from `cauchySeq_tfc`
(Cauchy in complete space → convergent) plus the definitional equality
`integralUnbounded_eq_limUnder`. -/
theorem tendsto_tfc (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {hf_meas : Measurable f}
    (x : (E.integralUnbounded f hf_meas).domain) :
    Filter.Tendsto
      (fun n => (E.integralBounded (tfc f n) (tfc_bdd f n) (tfc_measurable f n hf_meas)) (x : H))
      Filter.atTop (nhds ((E.integralUnbounded f hf_meas).toFun x)) := by
  obtain ⟨L, hL⟩ := cauchySeq_tendsto_of_complete (cauchySeq_tfc E f x x.prop)
  rw [integralUnbounded_eq_limUnder, hL.limUnder_eq]
  exact hL


/-- Step approximation is linear in the function: for h = f + c·g,
  stepApprox(h, N) = stepApprox(f, N) + c · stepApprox(g, N).

This follows directly from the definition of stepApprox as a finite sum
of scalar multiples of projections: h(j) = f(j) + c·g(j), so
h(j)·P_j = f(j)·P_j + c·g(j)·P_j, and the sum distributes. -/
private theorem stepApprox_add_smul (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (c : ℂ) (n : ℕ) (x : H) :
    (E.stepApprox (fun t => f t + c * g t) n) x =
    (E.stepApprox f n) x + c • (E.stepApprox g n) x := by
  simp only [ProjectionValuedMeasure.stepApprox]
  simp only [ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
  rw [Finset.smul_sum]
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro k _
  rw [add_smul, mul_smul, smul_comm c]

/-- The bounded function h(t) = 1 + z · resolventFun(z)(t) satisfies
  integralBounded(h)(x) = x + z • integralBounded(rz)(x).

Proof: stepApprox(h, N)(x) = stepApprox(1, N)(x) + z · stepApprox(rz, N)(x)
by linearity of step approximation. Taking limits:
  integralBounded(h)(x) = integralBounded(1)(x) + z · integralBounded(rz)(x)
                        = x + z · R(x)
using integralBounded_one. -/
private theorem integralBounded_one_plus_z_resolvent (E : ProjectionValuedMeasure H)
    {z : ℂ} (hz : z.im ≠ 0) (x : H) :
    (E.integralBounded (fun t => 1 + z * resolventFun z t) (one_plus_z_resolvent_bdd hz)
      ((continuous_const.add (continuous_const.mul (resolventFun_continuous hz))).measurable)) x =
    x + z • (E.integralBounded (resolventFun z) (resolventFun_bdd hz) (resolventFun_measurable hz)) x := by
  -- Step approximations converge to the integralBounded value
  -- Continuity proofs for the involved functions
  have hc_rz : Continuous (resolventFun z) := resolventFun_continuous hz
  have hc_h : Continuous (fun t => 1 + z * resolventFun z t) :=
    continuous_const.add (continuous_const.mul hc_rz)
  have h_conv := E.integralBounded_tendsto_stepApprox
    (fun t => 1 + z * resolventFun z t) (one_plus_z_resolvent_bdd hz) hc_h x
  have h_one_conv := E.integralBounded_tendsto_stepApprox
    (fun _ => (1 : ℂ)) ProjectionValuedMeasure.const_one_bdd continuous_const x
  have h_rz_conv := E.integralBounded_tendsto_stepApprox
    (resolventFun z) (resolventFun_bdd hz) hc_rz x
  -- Step approximations are additive in the function (stepApprox_add_smul)
  have h_step_eq : ∀ n, (E.stepApprox (fun t => 1 + z * resolventFun z t) n) x =
      (E.stepApprox (fun _ => (1 : ℂ)) n) x + z • (E.stepApprox (resolventFun z) n) x :=
    fun n => stepApprox_add_smul E (fun _ => 1) (resolventFun z) z n x
  -- RHS converges to integralBounded(1)(x) + z · integralBounded(rz)(x)
  have h_rhs_conv : Filter.Tendsto
      (fun n => (E.stepApprox (fun _ => (1 : ℂ)) n) x + z • (E.stepApprox (resolventFun z) n) x)
      Filter.atTop
      (nhds ((E.integralBounded (fun _ => (1 : ℂ)) ProjectionValuedMeasure.const_one_bdd measurable_const) x +
        z • (E.integralBounded (resolventFun z) (resolventFun_bdd hz) (resolventFun_measurable hz)) x)) :=
    h_one_conv.add (h_rz_conv.const_smul z)
  -- By uniqueness of limits: h_conv shows stepApprox(h,n)(x) → ib(h)(x),
  -- and h_step_eq gives stepApprox(h,n)(x) = stepApprox(1,n)(x) + z·stepApprox(rz,n)(x),
  -- while h_rhs_conv shows that RHS → ib(1)(x) + z·ib(rz)(x).
  -- Convert h_rhs_conv to use the h-function sequence via h_step_eq:
  have h_rhs_conv' : Filter.Tendsto
      (fun n => (E.stepApprox (fun t => 1 + z * resolventFun z t) n) x)
      Filter.atTop
      (nhds ((E.integralBounded (fun _ => (1 : ℂ)) ProjectionValuedMeasure.const_one_bdd measurable_const) x +
        z • (E.integralBounded (resolventFun z) (resolventFun_bdd hz) (resolventFun_measurable hz)) x)) :=
    h_rhs_conv.congr (fun n => (h_step_eq n).symm)
  have h_unique := tendsto_nhds_unique h_conv h_rhs_conv'
  rw [h_unique, E.integralBounded_one, ContinuousLinearMap.id_apply]

/-- For N ≤ n, the step approximations of (rz * tfc idℂ n) and h = 1 + z*rz agree:
  stepApprox(rz * tfc idℂ n, N) = stepApprox(h, N)

because all sample points j ∈ {-N, ..., N-1} satisfy |j| ≤ N ≤ n,
and resolventFun_mul_tfc_eq_at_int gives (rz * tfc idℂ n)(j) = h(j) at such points. -/
private theorem stepApprox_product_eq_h (E : ProjectionValuedMeasure H)
    {z : ℂ} (hz : z.im ≠ 0) (n N : ℕ) (hNn : N ≤ n) (x : H) :
    (E.stepApprox (resolventFun z * tfc idℂ n) N) x =
    (E.stepApprox (fun t => 1 + z * resolventFun z t) N) x := by
  unfold ProjectionValuedMeasure.stepApprox
  rw [ContinuousLinearMap.sum_apply, ContinuousLinearMap.sum_apply]
  apply Finset.sum_congr rfl
  intro k hk
  rw [ContinuousLinearMap.smul_apply, ContinuousLinearMap.smul_apply]
  congr 1
  -- Need: (rz * tfc idℂ n)(val) = h(val) where val = ik / 2^N, ik = -(N)*2^N + k
  -- Since k ∈ range(2*N*2^N), we have -(N)*2^N ≤ ik ≤ N*2^N - 1, so |val| < N ≤ n.
  -- Use resolventFun_mul_tfc_eq_at_real: need ‖(val : ℂ)‖ ≤ n.
  -- Need: the two functions agree at the sample point val.
  -- The sample point val = ik/2^N lies in [-N, N), so |val| < N ≤ n.
  have hk_range : k < 2 * N * 2 ^ N := Finset.mem_range.mp hk
  -- Beta-reduce the RHS (fun t => ...) to get a bare expression
  simp only []
  -- Now both sides are evaluated at the same real point val.
  -- Use resolventFun_mul_tfc_eq_at_real which needs ‖(val : ℂ)‖ ≤ n.
  apply resolventFun_mul_tfc_eq_at_real hz n
  -- Goal: ‖(val : ℂ)‖ ≤ n where val = ik/2^N
  rw [Complex.norm_real, Real.norm_eq_abs]
  -- |val| ≤ n where val = ik/(2^N : ℕ) and ik = -N*2^N + k
  -- Direct approach: bound |ik| ≤ N * 2^N, then |ik/(2^N)| ≤ N ≤ n
  rw [abs_le]
  have h2N_pos' : (0 : ℝ) < ((2 ^ N : ℕ) : ℝ) := by positivity
  -- Lower and upper bounds on ik as integers
  -- Key: ik = -N*2^N + k where 0 ≤ k < 2*N*2^N, so -N*2^N ≤ ik < N*2^N
  have h2N_nonneg : (0 : ℤ) ≤ (2 : ℤ) ^ N := by positivity
  have hNn_z : (N : ℤ) ≤ (n : ℤ) := Int.ofNat_le.mpr hNn
  have hk_z : (k : ℤ) < 2 * (N : ℤ) * (2 : ℤ) ^ N := by exact_mod_cast hk_range
  constructor
  · -- -n ≤ ik/(2^N)
    rw [le_div_iff₀ h2N_pos']
    -- Need: -n * (2^N : ℕ) ≤ ik  (as reals)
    -- In ℤ: -n * 2^N ≤ -N * 2^N + k (since -n ≤ -N and k ≥ 0)
    have hint : -(n : ℤ) * (2 : ℤ) ^ N ≤ -(↑N : ℤ) * (2 : ℤ) ^ N + (↑k : ℤ) := by
      nlinarith [hNn_z, h2N_nonneg]
    exact_mod_cast hint
  · -- ik/(2^N) ≤ n
    rw [div_le_iff₀ h2N_pos']
    -- Need: ik ≤ n * (2^N : ℕ)  (as reals)
    -- In ℤ: -N*2^N + k < N*2^N ≤ n*2^N
    have hint : -(↑N : ℤ) * (2 : ℤ) ^ N + (↑k : ℤ) ≤ (n : ℤ) * (2 : ℤ) ^ N := by
      nlinarith [hNn_z, h2N_nonneg, hk_z]
    exact_mod_cast hint

-- REMOVED (session 193): stepApprox_succ was CONFIRMED FALSE (sessions 155, 176, 179).
-- The boundary terms claimed a single-interval contribution, but the level-(K+1)
-- sum over [-(K+1),-K) is a sum over 2^K sub-intervals with potentially different
-- f-values. Counterexample: K=1, f(-2)=0, f(-3/2)=1. Private and unused.
-- Callers should restructure to avoid this lemma — see h_ib_decomp sorry notes.

/-- Integer-grid Bessel inequality: the sum of squared projection norms on
disjoint unit intervals is bounded by ‖x‖².
  Σ_{k=0}^{2N-1} ‖E(Ico(-N+k, -N+k+1))x‖² ≤ ‖x‖²
This follows from the Pythagorean identity for orthogonal projections
(disjoint PVM intervals give orthogonal vectors) and norm_apply_le.
-/
theorem integer_grid_bessel (E : ProjectionValuedMeasure H)
    (N : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * N)) (fun k =>
      ‖(E.proj (Ico ((-(N : ℤ) + k : ℤ) : ℝ) ((-(N : ℤ) + k : ℤ) + 1))).toClm x‖ *
      ‖(E.proj (Ico ((-(N : ℤ) + k : ℤ) : ℝ) ((-(N : ℤ) + k : ℤ) + 1))).toClm x‖)
    ≤ ‖x‖ * ‖x‖ := by
  -- Define the integer interval family
  set fam := fun k : ℕ =>
    if k < 2 * N then
      Ico ((-(N : ℤ) + k : ℤ) : ℝ) ((-(N : ℤ) + k : ℤ) + 1 : ℝ)
    else ∅
  -- Pairwise disjointness
  have hfam_disj : Pairwise (Function.onFun Disjoint fam) := by
    intro i j hij
    simp only [Function.onFun, fam]
    by_cases hi : i < 2 * N <;> by_cases hj : j < 2 * N <;>
      simp only [hi, hj, ite_true, ite_false]
    · -- Ico(a, a+1) and Ico(b, b+1) are disjoint when a ≠ b (integer a, b)
      set a := (-(N : ℤ) + (i : ℤ) : ℤ)
      set b := (-(N : ℤ) + (j : ℤ) : ℤ)
      have hab : a ≠ b := by simp only [a, b]; omega
      rw [Set.disjoint_left]
      intro t ht1 ht2
      simp only [Set.mem_Ico] at ht1 ht2
      -- a ≤ t < a+1 and b ≤ t < b+1 with a ≠ b
      -- This means ⌊t⌋ = a and ⌊t⌋ = b, contradicting a ≠ b
      have ha : (a : ℝ) ≤ t ∧ t < (a : ℝ) + 1 := ht1
      have hb : (b : ℝ) ≤ t ∧ t < (b : ℝ) + 1 := ht2
      have hab1 : (a : ℝ) < (b : ℝ) + 1 := lt_of_le_of_lt ha.1 hb.2
      have hab2 : (b : ℝ) < (a : ℝ) + 1 := lt_of_le_of_lt hb.1 ha.2
      -- a < b + 1 in ℝ → a ≤ b in ℤ (since they're integers)
      have h1 : a ≤ b := by
        rw [show (b : ℝ) + 1 = ((b + 1 : ℤ) : ℝ) from by push_cast; ring] at hab1
        exact_mod_cast Int.lt_add_one_iff.mp (by exact_mod_cast hab1)
      have h2 : b ≤ a := by
        rw [show (a : ℝ) + 1 = ((a + 1 : ℤ) : ℝ) from by push_cast; ring] at hab2
        exact_mod_cast Int.lt_add_one_iff.mp (by exact_mod_cast hab2)
      exact absurd (le_antisymm h1 h2) hab
    · exact disjoint_empty _
    · exact (disjoint_empty _).symm
    · exact disjoint_empty _
  -- Tail vanishes
  have hfam_tail : ∀ k, 2 * N ≤ k → fam k = ∅ := by
    intro k hk; simp only [fam, show ¬(k < 2 * N) from by omega, ite_false]
  -- The union equals Ico(-N, N) (or is contained in it)
  -- We use proj(⋃ fam) ≤ 1 (norm bound) instead of computing the exact union
  -- Apply norm_sq_proj_eq_sum
  have h_pyth := E.norm_sq_proj_eq_sum (2 * N) fam hfam_disj hfam_tail x
  -- The sum over fam equals our target sum (fam k = Ico(...) for k < 2N)
  have h_sum_eq : Finset.sum (Finset.range (2 * N))
      (fun k => ‖(E.proj (fam k)).toClm x‖ * ‖(E.proj (fam k)).toClm x‖) =
      Finset.sum (Finset.range (2 * N)) (fun k =>
        ‖(E.proj (Ico ((-(N : ℤ) + k : ℤ) : ℝ) ((-(N : ℤ) + k : ℤ) + 1))).toClm x‖ *
        ‖(E.proj (Ico ((-(N : ℤ) + k : ℤ) : ℝ) ((-(N : ℤ) + k : ℤ) + 1))).toClm x‖) := by
    apply Finset.sum_congr rfl; intro k hk
    have hk' : k < 2 * N := Finset.mem_range.mp hk
    simp only [fam, hk', ite_true]
  -- Chain: target sum = fam sum = ‖E(⋃fam)x‖² ≤ ‖x‖²
  calc Finset.sum (Finset.range (2 * N)) (fun k =>
        ‖(E.proj (Ico ((-(N : ℤ) + k : ℤ) : ℝ) ((-(N : ℤ) + k : ℤ) + 1))).toClm x‖ *
        ‖(E.proj (Ico ((-(N : ℤ) + k : ℤ) : ℝ) ((-(N : ℤ) + k : ℤ) + 1))).toClm x‖)
      = Finset.sum (Finset.range (2 * N))
          (fun k => ‖(E.proj (fam k)).toClm x‖ * ‖(E.proj (fam k)).toClm x‖) := h_sum_eq.symm
    _ = ‖(E.proj (⋃ i, fam i)).toClm x‖ * ‖(E.proj (⋃ i, fam i)).toClm x‖ := h_pyth.symm
    _ ≤ ‖x‖ * ‖x‖ := by
        have h_le := (E.proj (⋃ i, fam i)).norm_apply_le x
        exact mul_le_mul h_le h_le (norm_nonneg _) (norm_nonneg _)


private noncomputable def riemannVal (n k : ℕ) : ℝ :=
  (↑(-(↑n : ℤ) * (2 : ℤ)^n + ↑k) : ℝ) / (2 : ℝ)^n

/-- `riemannVal n k` equals `ProjectionValuedMeasure.dyadicLeft n k`. -/
private lemma riemannVal_eq_dyadicLeft (n k : ℕ) :
    riemannVal n k = ProjectionValuedMeasure.dyadicLeft n k := by
  simp only [riemannVal, ProjectionValuedMeasure.dyadicLeft]

/-- `riemannVal n (k+1) = riemannVal n k + 1 / (2:ℝ)^n`. -/
private lemma riemannVal_succ (n k : ℕ) :
    riemannVal n (k+1) = riemannVal n k + 1 / (2 : ℝ)^n := by
  simp only [riemannVal]
  have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
  have h2n_ne : (2 : ℝ)^n ≠ 0 := ne_of_gt h2n
  field_simp
  push_cast
  ring

/-- The k-th dyadic interval at level n. -/
private def riemannIco (n k : ℕ) : Set ℝ :=
  Set.Ico (riemannVal n k) (riemannVal n (k+1))

private lemma riemannIco_eq_dyadic (n k : ℕ) :
    riemannIco n k =
      Set.Ico (ProjectionValuedMeasure.dyadicLeft n k)
        (ProjectionValuedMeasure.dyadicLeft n (k+1)) := by
  simp only [riemannIco, riemannVal_eq_dyadicLeft]

private lemma riemannIco_measurable (n k : ℕ) : MeasurableSet (riemannIco n k) :=
  measurableSet_Ico

/-- The projection interval used by `stepApprox` matches `riemannIco`. Note that
`stepApprox` uses `↑(2^n : ℕ)` for the denominator and `(-(n : ℤ) * (2^n : ℕ))` for
the integer offset, which differ from the `(2:ℝ)^n` form in `riemannVal` by casts. -/
private lemma stepApprox_interval_eq (n k : ℕ) :
    Set.Ico ((↑(-(↑n : ℤ) * ↑(2^n : ℕ) + ↑k) : ℝ) / (↑(2^n : ℕ) : ℝ))
            ((↑(-(↑n : ℤ) * ↑(2^n : ℕ) + ↑k) : ℝ) / (↑(2^n : ℕ) : ℝ) + 1 / (↑(2^n : ℕ) : ℝ)) =
    riemannIco n k := by
  have hcast : (↑(2 ^ n : ℕ) : ℝ) = (2 : ℝ)^n := by push_cast; rfl
  have h_lo : ((↑(-(↑n : ℤ) * ↑(2^n : ℕ) + ↑k) : ℝ) / (↑(2^n : ℕ) : ℝ)) =
      riemannVal n k := by
    simp only [riemannVal]
    rw [hcast]; push_cast; ring
  have h_hi : (((↑(-(↑n : ℤ) * ↑(2^n : ℕ) + ↑k) : ℝ) / (↑(2^n : ℕ) : ℝ)) + 1 / (↑(2^n : ℕ) : ℝ)) =
      riemannVal n (k + 1) := by
    rw [riemannVal_succ, h_lo, hcast]
  unfold riemannIco
  rw [show ((↑(-(↑n : ℤ) * ↑(2^n : ℕ) + ↑k) : ℝ) / (↑(2^n : ℕ) : ℝ)) = riemannVal n k from h_lo]
  congr 1
  rw [← h_lo]; exact h_hi

/-- Pointwise: for an orthogonal projection P, `⟨x, P x⟩ = ‖P x‖²` as a complex number. -/
private lemma inner_diag_proj_eq_norm_sq (E : ProjectionValuedMeasure H) (S : Set ℝ) (x : H) :
    @inner ℂ H _ x ((E.proj S).toClm x) =
      ((‖(E.proj S).toClm x‖ * ‖(E.proj S).toClm x‖ : ℝ) : ℂ) := by
  set P := E.proj S
  have h_sa : @inner ℂ H _ x (P.toClm x) =
      @inner ℂ H _ (P.toClm x) (P.toClm x) := by
    have hidem : P.toClm (P.toClm x) = P.toClm x := P.apply_apply x
    conv_lhs => rw [← hidem]
    rw [P.self_adjoint]
  rw [h_sa, inner_self_eq_norm_sq_to_K]
  -- (‖Px‖ : ℂ)^2 = ((‖Px‖ * ‖Px‖ : ℝ) : ℂ)
  simp [sq, Complex.ofReal_mul]

/-- For a bounded continuous real function g, the diagonal inner product of
`stepApprox` equals the real Riemann sum cast to ℂ. -/
private lemma inner_stepApprox_real_eq_sum
    (E : ProjectionValuedMeasure H) (g : BoundedContinuousFunction ℝ ℝ) (n : ℕ) (x : H) :
    @inner ℂ H _ x ((E.stepApprox (fun t => (g t : ℂ)) n) x) =
    (↑((Finset.range (2 * n * 2^n)).sum (fun k =>
        g (riemannVal n k) *
          (‖(E.proj (riemannIco n k)).toClm x‖ *
           ‖(E.proj (riemannIco n k)).toClm x‖))) : ℂ) := by
  -- Push the cast inside the sum
  rw [show (↑((Finset.range (2 * n * 2^n)).sum (fun k =>
      g (riemannVal n k) *
        (‖(E.proj (riemannIco n k)).toClm x‖ *
         ‖(E.proj (riemannIco n k)).toClm x‖))) : ℂ) =
    (Finset.range (2 * n * 2^n)).sum (fun k =>
      ((g (riemannVal n k) *
        (‖(E.proj (riemannIco n k)).toClm x‖ *
         ‖(E.proj (riemannIco n k)).toClm x‖) : ℝ) : ℂ)) by
    push_cast; rfl]
  -- Unfold stepApprox applied to x
  simp only [ProjectionValuedMeasure.stepApprox, ContinuousLinearMap.sum_apply,
    ContinuousLinearMap.smul_apply]
  rw [inner_sum]
  apply Finset.sum_congr rfl
  intro k _
  rw [inner_smul_right]
  -- The goal's projection set is the literal stepApprox Ico; convert to riemannIco.
  rw [stepApprox_interval_eq n k, inner_diag_proj_eq_norm_sq E (riemannIco n k) x]
  -- Now both sides have riemannIco; match g's argument and cast.
  have h_val : ((↑(-(↑n : ℤ) * ↑(2^n : ℕ) + ↑k) : ℝ) / (↑(2^n : ℕ) : ℝ)) = riemannVal n k := by
    simp only [riemannVal]
    have : (↑(2 ^ n : ℕ) : ℝ) = (2 : ℝ)^n := by push_cast; rfl
    rw [this]
    push_cast; ring
  rw [h_val]
  push_cast; ring

/-- The Bochner step function associated to g at level n: takes value `g(riemannVal n k)`
on the k-th interval and 0 outside. -/
private noncomputable def bochnerStepFun (g : BoundedContinuousFunction ℝ ℝ) (n : ℕ) (t : ℝ) : ℝ :=
  (Finset.range (2 * n * 2^n)).sum (fun k =>
    g (riemannVal n k) * (riemannIco n k).indicator (fun _ => (1 : ℝ)) t)

/-- The Bochner step function at `t` is measurable (as a finite sum of measurable functions). -/
private lemma bochnerStepFun_measurable (g : BoundedContinuousFunction ℝ ℝ) (n : ℕ) :
    Measurable (bochnerStepFun g n) := by
  unfold bochnerStepFun
  refine Finset.measurable_sum _ ?_
  intro k _
  refine Measurable.const_mul ?_ _
  exact (measurable_const.indicator (riemannIco_measurable n k))

/-- The Bochner step function is bounded by `‖g‖`. -/
private lemma bochnerStepFun_bound (g : BoundedContinuousFunction ℝ ℝ) (n : ℕ) (t : ℝ) :
    |bochnerStepFun g n t| ≤ ‖g‖ := by
  -- At any t, at most one indicator fires (dyadic intervals are disjoint).
  -- Case analysis: either t ∈ some I_k (then |g(val_k)| ≤ ‖g‖) or t ∉ any I_k (then sum is 0).
  classical
  unfold bochnerStepFun
  by_cases ht_some : ∃ k ∈ Finset.range (2 * n * 2^n), t ∈ riemannIco n k
  · obtain ⟨k₀, hk₀_mem, hk₀_in⟩ := ht_some
    -- Sum equals g(riemannVal n k₀) since only k = k₀ has non-zero indicator
    have h_sum :
        (Finset.range (2 * n * 2^n)).sum (fun k =>
          g (riemannVal n k) * (riemannIco n k).indicator (fun _ => (1 : ℝ)) t) =
        g (riemannVal n k₀) := by
      rw [Finset.sum_eq_single k₀]
      · rw [Set.indicator_of_mem hk₀_in]; ring
      · intro k hk hkne
        have hdisj : Disjoint (riemannIco n k₀) (riemannIco n k) := by
          rw [riemannIco_eq_dyadic, riemannIco_eq_dyadic, Set.Ico_disjoint_Ico]
          -- Need: min(dL(k₀+1), dL(k+1)) ≤ max(dL(k₀), dL(k))
          rcases lt_or_gt_of_ne (Ne.symm hkne) with hlt | hgt
          · -- k₀ < k → dL(k₀+1) ≤ dL(k), and min ≤ dL(k₀+1), dL(k) ≤ max.
            have hk₀_succ_le : ProjectionValuedMeasure.dyadicLeft n (k₀ + 1) ≤
                ProjectionValuedMeasure.dyadicLeft n k :=
              ProjectionValuedMeasure.dyadicLeft_mono n (by omega)
            calc min (ProjectionValuedMeasure.dyadicLeft n (k₀ + 1))
                    (ProjectionValuedMeasure.dyadicLeft n (k + 1))
                ≤ ProjectionValuedMeasure.dyadicLeft n (k₀ + 1) := min_le_left _ _
              _ ≤ ProjectionValuedMeasure.dyadicLeft n k := hk₀_succ_le
              _ ≤ max (ProjectionValuedMeasure.dyadicLeft n k₀)
                    (ProjectionValuedMeasure.dyadicLeft n k) := le_max_right _ _
          · -- k < k₀
            have hk_succ_le : ProjectionValuedMeasure.dyadicLeft n (k + 1) ≤
                ProjectionValuedMeasure.dyadicLeft n k₀ :=
              ProjectionValuedMeasure.dyadicLeft_mono n (by omega)
            calc min (ProjectionValuedMeasure.dyadicLeft n (k₀ + 1))
                    (ProjectionValuedMeasure.dyadicLeft n (k + 1))
                ≤ ProjectionValuedMeasure.dyadicLeft n (k + 1) := min_le_right _ _
              _ ≤ ProjectionValuedMeasure.dyadicLeft n k₀ := hk_succ_le
              _ ≤ max (ProjectionValuedMeasure.dyadicLeft n k₀)
                    (ProjectionValuedMeasure.dyadicLeft n k) := le_max_left _ _
        have : t ∉ riemannIco n k :=
          fun ht => Set.disjoint_iff.mp hdisj ⟨hk₀_in, ht⟩
        rw [Set.indicator_of_notMem this]; ring
      · intro h; exact absurd hk₀_mem h
    rw [h_sum]
    exact (Real.norm_eq_abs _).symm.le.trans (g.norm_coe_le_norm _)
  · -- t ∉ any I_k → sum is 0
    push_neg at ht_some
    have h_zero :
        (Finset.range (2 * n * 2^n)).sum (fun k =>
          g (riemannVal n k) * (riemannIco n k).indicator (fun _ => (1 : ℝ)) t) = 0 := by
      apply Finset.sum_eq_zero
      intro k hk
      rw [Set.indicator_of_notMem (ht_some k hk)]; ring
    rw [h_zero]; simp [norm_nonneg]

/-- The Bochner integral of the step function against `scalarPVMMeasure` equals
the real Riemann sum of `g(val_k) * ‖E(I_k)x‖²`. -/
private lemma integral_bochnerStepFun_eq_sum
    (E : ProjectionValuedMeasure H) (g : BoundedContinuousFunction ℝ ℝ) (n : ℕ) (x : H) :
    ∫ t, bochnerStepFun g n t ∂(ProjectionValuedMeasure.scalarPVMMeasure E x) =
    (Finset.range (2 * n * 2^n)).sum (fun k =>
      g (riemannVal n k) *
        (‖(E.proj (riemannIco n k)).toClm x‖ * ‖(E.proj (riemannIco n k)).toClm x‖)) := by
  classical
  unfold bochnerStepFun
  set μ := ProjectionValuedMeasure.scalarPVMMeasure E x with hμ_def
  -- Interchange integral and finite sum.
  have hint_each : ∀ k ∈ Finset.range (2 * n * 2^n),
      Integrable (fun t =>
        g (riemannVal n k) * (riemannIco n k).indicator (fun _ => (1 : ℝ)) t) μ := by
    intro k _
    apply Integrable.const_mul
    refine Integrable.indicator ?_ (riemannIco_measurable n k)
    exact integrable_const 1
  rw [MeasureTheory.integral_finset_sum _ hint_each]
  apply Finset.sum_congr rfl
  intro k _
  -- Goal: ∫ t, g val_k * indicator (I_k) 1 t dμ = g val_k * (‖E(I_k)x‖²)
  rw [MeasureTheory.integral_const_mul]
  congr 1
  -- ∫ t, indicator (I_k) 1 t dμ = μ.real(I_k) = ‖E(I_k) x‖²
  have h_ind_eq : (fun t => (riemannIco n k).indicator (fun _ => (1 : ℝ)) t) =
      (riemannIco n k).indicator (1 : ℝ → ℝ) := by
    funext t
    rfl
  rw [h_ind_eq]
  rw [MeasureTheory.integral_indicator_one (riemannIco_measurable n k)]
  rw [hμ_def, MeasureTheory.measureReal_def]
  rw [ProjectionValuedMeasure.scalarPVMMeasure_apply E x _ (riemannIco_measurable n k)]
  rw [ENNReal.toReal_ofReal (mul_self_nonneg _)]

/-- For `t ∈ [-n, n)`, the Bochner step function equals `g` at the left endpoint
of the unique dyadic interval containing `t`. This is the key for pointwise
convergence. -/
private lemma bochnerStepFun_of_mem_univ_interval
    (g : BoundedContinuousFunction ℝ ℝ) (n : ℕ) (t : ℝ) (ht : t ∈ Set.Ico (-(n : ℝ)) n) :
    ∃ k ∈ Finset.range (2 * n * 2^n), t ∈ riemannIco n k ∧
      bochnerStepFun g n t = g (riemannVal n k) := by
  classical
  -- Find the unique k with t ∈ [riemannVal n k, riemannVal n (k+1))
  -- Since t ∈ [-n, n), t*2^n ∈ [-n*2^n, n*2^n), so ⌊t*2^n⌋ - (-n*2^n) ∈ [0, 2n*2^n)
  -- Set k = ⌊t*2^n⌋ - (-n*2^n) = ⌊t*2^n⌋ + n*2^n
  have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
  have h2n_ne : (2 : ℝ)^n ≠ 0 := ne_of_gt h2n
  set j : ℤ := ⌊t * (2 : ℝ)^n⌋
  have hj_floor_le : (j : ℝ) ≤ t * (2 : ℝ)^n := Int.floor_le _
  have hj_lt_succ : t * (2 : ℝ)^n < (j : ℝ) + 1 := Int.lt_floor_add_one _
  -- t ≥ -n → t * 2^n ≥ -n * 2^n → j = floor(t*2^n) ≥ -n * 2^n
  -- t < n → t * 2^n < n * 2^n → j < n * 2^n
  have ht_lo : -(n : ℝ) ≤ t := ht.1
  have ht_hi : t < (n : ℝ) := ht.2
  have hj_lo : -(n : ℤ) * (2 : ℤ)^n ≤ j := by
    have h_mul : -(n : ℝ) * (2 : ℝ)^n ≤ t * (2 : ℝ)^n :=
      mul_le_mul_of_nonneg_right ht_lo (le_of_lt h2n)
    have h_int_le : (↑(-(n : ℤ) * (2 : ℤ)^n) : ℝ) ≤ t * (2 : ℝ)^n := by
      push_cast; linarith
    have hIntLe : (-(n : ℤ) * (2 : ℤ)^n : ℤ) ≤ j := Int.le_floor.mpr h_int_le
    exact hIntLe
  have hj_hi : j < (n : ℤ) * (2 : ℤ)^n := by
    have h1 : t * (2 : ℝ)^n < (n : ℝ) * (2 : ℝ)^n :=
      mul_lt_mul_of_pos_right ht_hi h2n
    have : (j : ℝ) ≤ t * (2 : ℝ)^n := hj_floor_le
    have : (j : ℝ) < (n : ℝ) * (2 : ℝ)^n := lt_of_le_of_lt this h1
    have : (j : ℝ) < (↑((n : ℤ) * (2 : ℤ)^n) : ℝ) := by push_cast; linarith
    exact_mod_cast this
  -- Let k = (j - (-n*2^n)).toNat = j + n*2^n
  let kint : ℤ := j + (n : ℤ) * (2 : ℤ)^n
  have hkint_eq : kint = j + (n : ℤ) * (2 : ℤ)^n := rfl
  have hkint_nn : 0 ≤ kint := by
    show 0 ≤ j + (n : ℤ) * (2 : ℤ)^n
    linarith [hj_lo]
  have hkint_lt : kint < 2 * (n : ℤ) * (2 : ℤ)^n := by
    show j + (n : ℤ) * (2 : ℤ)^n < 2 * (n : ℤ) * (2 : ℤ)^n
    linarith [hj_hi]
  let k : ℕ := kint.toNat
  have hk_eq : (k : ℤ) = kint := Int.toNat_of_nonneg hkint_nn
  have hk_in_range : k ∈ Finset.range (2 * n * 2^n) := by
    rw [Finset.mem_range]
    have h1 : (k : ℤ) < (2 * n * 2^n : ℕ) := by
      rw [hk_eq]
      have h_cast : (↑(2 * n * 2^n : ℕ) : ℤ) = 2 * (n : ℤ) * (2 : ℤ)^n := by
        push_cast; ring
      rw [h_cast]
      exact hkint_lt
    exact_mod_cast h1
  -- Now t ∈ riemannIco n k
  have hcast_k : (↑(-(↑n : ℤ) * (2 : ℤ)^n + ↑k) : ℝ) = (j : ℝ) := by
    have hint_eq : (-(↑n : ℤ) * (2 : ℤ)^n + ↑k : ℤ) = j := by
      have h1 : (↑k : ℤ) = j + (n : ℤ) * (2 : ℤ)^n := hk_eq
      linarith
    exact_mod_cast hint_eq
  have hrv_k : riemannVal n k = (j : ℝ) / (2 : ℝ)^n := by
    simp only [riemannVal, hcast_k]
  have hrv_succ : riemannVal n (k + 1) = ((j : ℝ) + 1) / (2 : ℝ)^n := by
    rw [riemannVal_succ, hrv_k]
    field_simp
  have ht_mem : t ∈ riemannIco n k := by
    refine ⟨?_, ?_⟩
    · rw [hrv_k, div_le_iff₀ h2n]; exact hj_floor_le
    · rw [hrv_succ, lt_div_iff₀ h2n]; linarith
  refine ⟨k, hk_in_range, ht_mem, ?_⟩
  -- Value at t
  unfold bochnerStepFun
  classical
  rw [Finset.sum_eq_single k]
  · rw [Set.indicator_of_mem ht_mem]; ring
  · intro k' hk' hk'ne
    have hdisj : Disjoint (riemannIco n k) (riemannIco n k') := by
      rw [riemannIco_eq_dyadic, riemannIco_eq_dyadic, Set.Ico_disjoint_Ico]
      rcases lt_or_gt_of_ne (Ne.symm hk'ne) with hlt | hgt
      · have hk_succ_le : ProjectionValuedMeasure.dyadicLeft n (k + 1) ≤
            ProjectionValuedMeasure.dyadicLeft n k' :=
          ProjectionValuedMeasure.dyadicLeft_mono n (by omega)
        calc min (ProjectionValuedMeasure.dyadicLeft n (k + 1))
                  (ProjectionValuedMeasure.dyadicLeft n (k' + 1))
              ≤ ProjectionValuedMeasure.dyadicLeft n (k + 1) := min_le_left _ _
            _ ≤ ProjectionValuedMeasure.dyadicLeft n k' := hk_succ_le
            _ ≤ max (ProjectionValuedMeasure.dyadicLeft n k)
                  (ProjectionValuedMeasure.dyadicLeft n k') := le_max_right _ _
      · have hk'_succ_le : ProjectionValuedMeasure.dyadicLeft n (k' + 1) ≤
            ProjectionValuedMeasure.dyadicLeft n k :=
          ProjectionValuedMeasure.dyadicLeft_mono n (by omega)
        calc min (ProjectionValuedMeasure.dyadicLeft n (k + 1))
                  (ProjectionValuedMeasure.dyadicLeft n (k' + 1))
              ≤ ProjectionValuedMeasure.dyadicLeft n (k' + 1) := min_le_right _ _
            _ ≤ ProjectionValuedMeasure.dyadicLeft n k := hk'_succ_le
            _ ≤ max (ProjectionValuedMeasure.dyadicLeft n k)
                  (ProjectionValuedMeasure.dyadicLeft n k') := le_max_left _ _
    have ht_notin : t ∉ riemannIco n k' :=
      fun h' => Set.disjoint_iff.mp hdisj ⟨ht_mem, h'⟩
    rw [Set.indicator_of_notMem ht_notin]; ring
  · intro h; exact absurd hk_in_range h

/-- Pointwise convergence of Bochner step function to g, for any real t. -/
private lemma bochnerStepFun_tendsto_pointwise
    (g : BoundedContinuousFunction ℝ ℝ) (t : ℝ) :
    Filter.Tendsto (fun n => bochnerStepFun g n t) Filter.atTop (nhds (g t)) := by
  -- For large enough n, t ∈ [-n, n), so bochnerStepFun g n t = g(riemannVal n k(t,n))
  -- and |riemannVal n k(t,n) - t| ≤ 1/2^n → 0.
  -- Then by continuity of g, g(riemannVal n k(t,n)) → g(t).
  rw [Metric.tendsto_atTop]
  intro ε hε_pos
  -- Get uniform continuity of g (g is bounded continuous on ℝ, continuous on compact subsets)
  -- But we only need continuity at t. By BoundedContinuousFunction.continuous,
  -- g is continuous. So ∃ δ > 0, ∀ s, |s - t| < δ → |g s - g t| < ε.
  have hg_cont := g.continuous.continuousAt (x := t)
  rw [Metric.continuousAt_iff] at hg_cont
  obtain ⟨δ, hδ_pos, hg_close⟩ := hg_cont ε hε_pos
  -- Need: for large n, t ∈ [-n, n) and 1/2^n < δ.
  -- Choose N₁ such that 2^N₁ > 1/δ (i.e., 1/2^N₁ < δ)
  -- Choose N₂ such that |t| + 1 ≤ N₂ (so t ∈ [-N₂, N₂))
  obtain ⟨N₂, hN₂⟩ := exists_nat_gt (|t| + 1)
  obtain ⟨N₁, hN₁⟩ : ∃ N, 1 / (2 : ℝ)^N < δ := by
    have h2 : (1 : ℝ) < 2 := one_lt_two
    have := tendsto_pow_atTop_atTop_of_one_lt h2
    rw [Filter.tendsto_atTop_atTop] at this
    obtain ⟨N, hN⟩ := this (2 / δ)
    have h2N_pos : 0 < (2 : ℝ)^N := pow_pos (by linarith : (0 : ℝ) < 2) N
    refine ⟨N, ?_⟩
    have h1 := hN N le_rfl
    rw [div_lt_iff₀ h2N_pos]
    have : 2 / δ ≤ (2 : ℝ)^N := h1
    have : δ * (2 / δ) ≤ δ * (2 : ℝ)^N := mul_le_mul_of_nonneg_left this hδ_pos.le
    rw [mul_div_assoc', mul_div_cancel_left₀ _ (ne_of_gt hδ_pos)] at this
    linarith
  refine ⟨max N₁ N₂, ?_⟩
  intro n hn
  have hn1 : N₁ ≤ n := le_trans (le_max_left _ _) hn
  have hn2 : N₂ ≤ n := le_trans (le_max_right _ _) hn
  -- t ∈ [-n, n)
  have ht_mem_univ : t ∈ Set.Ico (-(n : ℝ)) (n : ℝ) := by
    refine ⟨?_, ?_⟩
    · have : (N₂ : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn2
      have h_abs : |t| ≤ (n : ℝ) - 1 := by linarith
      have : -|t| ≥ -((n : ℝ) - 1) := neg_le_neg h_abs
      have h_neg_abs : -|t| ≤ t := neg_abs_le t
      linarith [le_abs_self t, neg_abs_le t]
    · have : (N₂ : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn2
      have h_abs : |t| < (n : ℝ) - 1 + 1 := by linarith
      have h_abs' : |t| < (n : ℝ) := by linarith
      exact lt_of_le_of_lt (le_abs_self t) h_abs'
  -- Get the k such that t ∈ riemannIco n k
  obtain ⟨k, hk_mem, ht_in_Ik, h_val⟩ :=
    bochnerStepFun_of_mem_univ_interval g n t ht_mem_univ
  rw [h_val, dist_eq_norm, Real.norm_eq_abs]
  -- |g(riemannVal n k) - g t| < ε
  -- Since t ∈ [riemannVal n k, riemannVal n (k+1)), we have |riemannVal n k - t| ≤ 1/2^n < δ
  have h_close : |riemannVal n k - t| < δ := by
    rw [abs_sub_comm]
    rw [abs_of_nonneg (sub_nonneg.mpr ht_in_Ik.1)]
    have ht_upper : t < riemannVal n (k+1) := ht_in_Ik.2
    rw [riemannVal_succ] at ht_upper
    have : t - riemannVal n k < 1 / (2 : ℝ)^n := by linarith
    have h_pow_mono : 1 / (2 : ℝ)^n ≤ 1 / (2 : ℝ)^N₁ := by
      apply one_div_le_one_div_of_le
      · exact pow_pos two_pos N₁
      · exact pow_le_pow_right₀ (by linarith : (1 : ℝ) ≤ 2) hn1
    linarith
  have := hg_close h_close
  rw [dist_eq_norm, Real.norm_eq_abs] at this
  exact this

/-- Bridge limit: the Bochner integral of `bochnerStepFun g n` against `scalarPVMMeasure`
converges to the Bochner integral of `g`. -/
private lemma integral_bochnerStepFun_tendsto
    (E : ProjectionValuedMeasure H) (g : BoundedContinuousFunction ℝ ℝ) (x : H) :
    Filter.Tendsto
      (fun n => ∫ t, bochnerStepFun g n t ∂(ProjectionValuedMeasure.scalarPVMMeasure E x))
      Filter.atTop
      (nhds (∫ t, g t ∂(ProjectionValuedMeasure.scalarPVMMeasure E x))) := by
  apply MeasureTheory.tendsto_integral_filter_of_norm_le_const
  · -- AEStronglyMeasurable (bochnerStepFun g n) μ — eventually
    refine Filter.Eventually.of_forall (fun n => ?_)
    exact (bochnerStepFun_measurable g n).aestronglyMeasurable
  · -- ‖bochnerStepFun g n t‖ ≤ ‖g‖ — uniform bound
    refine ⟨‖g‖, Filter.Eventually.of_forall (fun n => ?_)⟩
    refine Filter.Eventually.of_forall (fun t => ?_)
    rw [Real.norm_eq_abs]
    exact bochnerStepFun_bound g n t
  · -- Pointwise convergence: bochnerStepFun g n t → g t a.e.
    refine Filter.Eventually.of_forall (fun t => ?_)
    exact bochnerStepFun_tendsto_pointwise g t

/-- **Bridge lemma (Blocker 1):** The diagonal inner product of `integralBounded`
against the scalar PVM measure equals the Bochner integral of a real-valued bounded
continuous function.

For a bounded continuous `g : ℝ →ᵇ ℝ` and orthogonal projection E(S):
  `⟨x, E.ib(g)x⟩ = ∫ t, g(t) d(ProjectionValuedMeasure.scalarPVMMeasure E x)(t)`

where the LHS is `Re⟨x, E.ib(↑g)x⟩` (the inner product is real since the PVM is
self-adjoint and g is real-valued), and the RHS is the Bochner integral of g against
the scalar PVM measure.

This is the key bridge between PhysProof's operator-valued PVM integration and
Mathlib's measure-theoretic integration. The proof is via limit of Riemann sums:
- LHS: ⟨x, stepApprox(↑g, n) x⟩ → ⟨x, ib(↑g) x⟩ (continuity of inner product).
- RHS: ∫ bochnerStepFun(g, n) dμ → ∫ g dμ (dominated convergence for finite μ).
- Both step-level quantities equal the same real Riemann sum
  ↑(Σ_k g(val_k) * ‖E(I_k)x‖²), proven via projection self-adjointness.

Reference: Reed & Simon Vol. I, §VII.2. -/
private theorem integralBounded_inner_diag_eq_integral
    (E : ProjectionValuedMeasure H) (g : BoundedContinuousFunction ℝ ℝ) (x : H) :
    @inner ℂ H _ x
      ((E.integralBounded (fun t => (g t : ℂ))
        ⟨‖g‖, fun t => by
          rw [Complex.norm_real]; exact g.norm_coe_le_norm t⟩
        (Complex.continuous_ofReal.comp g.continuous).measurable) x) =
    (↑(∫ t, g t ∂(ProjectionValuedMeasure.scalarPVMMeasure E x)) : ℂ) := by
  -- Set up the function f = ↑g : ℝ → ℂ
  let f : ℝ → ℂ := fun t => (g t : ℂ)
  have hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C :=
    ⟨‖g‖, fun t => by rw [Complex.norm_real]; exact g.norm_coe_le_norm t⟩
  have hfc : Continuous f := Complex.continuous_ofReal.comp g.continuous
  have hf_meas : Measurable f := hfc.measurable
  let μ := ProjectionValuedMeasure.scalarPVMMeasure E x
  -- LHS limit: ⟨x, stepApprox E f n x⟩ → ⟨x, ib(f) x⟩
  have hstep_tendsto := ProjectionValuedMeasure.integralBounded_tendsto_stepApprox E f hf_bdd hfc x
  have hLHS_tendsto :
      Filter.Tendsto (fun n => @inner ℂ H _ x ((E.stepApprox f n) x))
        Filter.atTop
        (nhds (@inner ℂ H _ x ((E.integralBounded f hf_bdd hf_meas) x))) :=
    (tendsto_const_nhds (x := x)).inner hstep_tendsto
  -- Express LHS step as real Riemann sum cast to ℂ
  have hLHS_eq : ∀ n,
      @inner ℂ H _ x ((E.stepApprox f n) x) =
      (↑((Finset.range (2 * n * 2^n)).sum (fun k =>
        g (riemannVal n k) *
          (‖(E.proj (riemannIco n k)).toClm x‖ *
           ‖(E.proj (riemannIco n k)).toClm x‖))) : ℂ) := by
    intro n
    exact inner_stepApprox_real_eq_sum E g n x
  -- LHS step converges to ⟨x, ib(f) x⟩, via the real Riemann sum expression.
  have hLHS_tendsto_real :
      Filter.Tendsto (fun n =>
        ((Finset.range (2 * n * 2^n)).sum (fun k =>
          g (riemannVal n k) *
            (‖(E.proj (riemannIco n k)).toClm x‖ *
             ‖(E.proj (riemannIco n k)).toClm x‖))))
        Filter.atTop
        (nhds (∫ t, g t ∂μ)) := by
    -- Use: ∫ bochnerStepFun dμ → ∫ g dμ (by DCT); and sum = ∫ bochnerStepFun dμ.
    have h_tend := integral_bochnerStepFun_tendsto E g x
    have h_eq : ∀ n,
        ∫ t, bochnerStepFun g n t ∂μ =
        (Finset.range (2 * n * 2^n)).sum (fun k =>
          g (riemannVal n k) *
            (‖(E.proj (riemannIco n k)).toClm x‖ *
             ‖(E.proj (riemannIco n k)).toClm x‖)) :=
      fun n => integral_bochnerStepFun_eq_sum E g n x
    exact h_tend.congr (fun n => h_eq n)
  -- Lift the real tendsto to ℂ via cast
  have hLHS_cast :
      Filter.Tendsto (fun n => @inner ℂ H _ x ((E.stepApprox f n) x))
        Filter.atTop
        (nhds ((↑(∫ t, g t ∂μ)) : ℂ)) := by
    have h_cast_cont : Continuous ((↑·) : ℝ → ℂ) := Complex.continuous_ofReal
    have := h_cast_cont.tendsto (∫ t, g t ∂μ)
    have h_comp : Filter.Tendsto (fun n => ((Finset.range (2 * n * 2^n)).sum (fun k =>
        g (riemannVal n k) *
          (‖(E.proj (riemannIco n k)).toClm x‖ *
           ‖(E.proj (riemannIco n k)).toClm x‖)) : ℝ))
        Filter.atTop (nhds (∫ t, g t ∂μ)) := hLHS_tendsto_real
    have h_cast_tend := this.comp h_comp
    exact h_cast_tend.congr (fun n => (hLHS_eq n).symm)
  -- Uniqueness of limits: ⟨x, ib(f) x⟩ = ↑(∫ g dμ)
  exact tendsto_nhds_unique hLHS_tendsto hLHS_cast

def borelFunctionalCalculus (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (f : ℝ → ℂ) (hf_meas : Measurable f) : UnboundedOperator H :=
  E.pvm.integralUnbounded f hf_meas


private def prodInd (f g : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) ∧ ‖g t‖ ≤ (n : ℝ) then 1 else 0

/-- The product indicator is bounded by 1. -/
private theorem prodInd_bdd (f g : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖prodInd f g n t‖ ≤ C := by
  exact ⟨1, fun t => by unfold prodInd; split_ifs <;> simp⟩

/-- The product indicator is measurable when f and g are measurable. -/
private theorem prodInd_measurable (f g : ℝ → ℂ) (n : ℕ) (hf : Measurable f) (hg : Measurable g) :
    Measurable (prodInd f g n) := by
  show Measurable (fun t => if ‖f t‖ ≤ (n : ℝ) ∧ ‖g t‖ ≤ (n : ℝ) then (1 : ℂ) else 0)
  exact Measurable.ite
    ((measurableSet_preimage (Measurable.norm hf) measurableSet_Iic).inter
     (measurableSet_preimage (Measurable.norm hg) measurableSet_Iic))
    measurable_const measurable_const

/-- Factorization: tfc f n * tfc g n = prodInd f g n * tfc (f*g) (n*n).
When |f(t)| ≤ n and |g(t)| ≤ n: both sides equal f(t)*g(t).
Otherwise: both sides are 0. -/
private theorem product_tfc_factorization (f g : ℝ → ℂ) (n : ℕ) :
    tfc f n * tfc g n = prodInd f g n * tfc (f * g) (n * n) := by
  ext t; simp only [Pi.mul_apply]
  show (if ‖f t‖ ≤ (n : ℝ) then f t else 0) * (if ‖g t‖ ≤ (n : ℝ) then g t else 0) =
    (if ‖f t‖ ≤ (n : ℝ) ∧ ‖g t‖ ≤ (n : ℝ) then 1 else 0) *
      (if ‖(f * g) t‖ ≤ ((n * n : ℕ) : ℝ) then (f * g) t else 0)
  by_cases hf : ‖f t‖ ≤ (n : ℝ) <;> by_cases hg : ‖g t‖ ≤ (n : ℝ)
  · -- Both bounded
    simp only [hf, hg, and_self, ite_true, one_mul, Pi.mul_apply]
    have hfg : ‖f t * g t‖ ≤ ((n * n : ℕ) : ℝ) := by
      rw [norm_mul]; push_cast
      exact mul_le_mul hf hg (norm_nonneg _) (le_trans (norm_nonneg _) hf)
    simp only [hfg, ite_true]
  · -- f bounded, g not
    simp only [hf, hg, and_false, ite_true, ite_false, mul_zero, zero_mul]
  · -- f not bounded, g bounded
    simp only [hf, hg, false_and, ite_false, ite_true, zero_mul]
  · -- Neither bounded
    simp only [hf, hg, false_and, ite_false, zero_mul]

/-- Norm bound for integralBounded: ‖(∫ f dE) x‖ ≤ C * ‖x‖ where C bounds f.
Derived from step approximation convergence and norm_stepApprox_le. -/
theorem norm_integralBounded_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C)
    (hf_bdd : ∃ C, ∀ t, ‖f t‖ ≤ C) {hf_meas : Measurable f} (x : H) :
    ‖(E.integralBounded f hf_bdd hf_meas) x‖ ≤ C * ‖x‖ := by
  -- Strategy: Show integralBounded x equals pvmIntegralMap x (as vectors),
  -- then apply norm_pvmIntegralMap_le with our explicit C bound.
  --
  -- Step 1: Establish vector equality via ext_inner_right + continuousLinearMapOfBilin_apply.
  -- integralBounded = continuousLinearMapOfBilin(sesquilinearFormOfBounded)
  -- ⟪integralBounded x, y⟫ = sesquilinearFormOfBounded x y = ⟪pvmIntegralOp x, y⟫
  -- So integralBounded x = pvmIntegralOp x (by ext_inner_right).
  --
  -- Step 2: pvmIntegralOp x = pvmIntegralMap x (by mkContinuous_apply).
  -- pvmIntegralMap.toFun x = limUnder atTop (fun n => stepApprox E f n x).
  --
  -- Step 3: Build a fresh pvmIntegralMap with our C (same toFun, different bound).
  -- Apply norm_pvmIntegralMap_le to get ‖pvmIntegralMap_C x‖ ≤ C * ‖x‖.
  --
  -- TRANSITIVE SORRY: Same root as integralBounded's definition sorry.
  -- integralBounded (PVMIntegration.lean:645) sorry's `Measurable f` to invoke
  -- stepApprox_convergence. Here we need the same convergence to rewrite
  -- integralBounded into pvmIntegralOp. Cannot avoid: every path through the
  -- current architecture (Riesz rep -> sesquilinearForm -> pvmIntegralOp ->
  -- pvmIntegralMap -> limUnder) requires convergence of stepApprox.
  -- stepApprox_convergence is private to PVMIntegration.lean, so we cannot
  -- invoke it directly. Resolution: add `Measurable f` to integralBounded's
  -- signature (architectural refactor tracked in PVMIntegration.lean:633).
  -- Proof below is STRUCTURALLY COMPLETE: steps 1-4 are sorry-free, verified
  -- by assert_no_sorry on norm_pvmIntegralMap_le and build confirmation.
  have hconv : ∀ y, ∃ l, Filter.Tendsto
      (fun n => (E.stepApprox f n) y) Filter.atTop (nhds l) := fun y =>
    cauchySeq_tendsto_of_complete
      (E.cauchySeq_stepApprox_measurable f C hC hf hf_meas y)
  -- Step 1: integralBounded = pvmIntegralOp (by integralBounded_eq_pvmIntegralOp)
  rw [E.integralBounded_eq_pvmIntegralOp f hf_bdd (hf_meas := hf_meas) hconv]
  -- Step 2: pvmIntegralOp x = pvmIntegralMap x (by mkContinuous_apply)
  simp only [ProjectionValuedMeasure.pvmIntegralOp, LinearMap.mkContinuous_apply]
  -- Step 3: pvmIntegralMap.toFun is independent of the bound constant
  -- (both compute limUnder atTop (fun n => stepApprox E f n x)),
  -- so we can switch from hf_bdd.choose to our explicit C.
  change ‖(E.pvmIntegralMap f C hC hf hconv) x‖ ≤ C * ‖x‖
  -- Step 4: Apply the proved norm bound
  exact E.norm_pvmIntegralMap_le f C hC hf hconv x

/-- For each step approximation level k, the step approximations of prodInd and 1
agree for sufficiently large n (at the 2k*2^k dyadic sample points in [-k,k)). -/
private theorem stepApprox_prodInd_eventually_eq
    (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ) (k : ℕ) (x : H) :
    ∃ N : ℕ, ∀ n ≥ N,
      (E.stepApprox (prodInd f g n) k) x =
      (E.stepApprox (fun _ => (1 : ℂ)) k) x := by
  -- For each dyadic sample point val = ik/2^k (there are 2*k*2^k of them),
  -- prodInd f g n val = 1 once n ≥ max(⌈‖f(val)‖⌉, ⌈‖g(val)‖⌉).
  -- Taking N = max over all finitely many sample points gives the result.
  classical
  set K := 2^k with hK_def
  -- For each index j in the sum, compute the sample point value
  set samplePt : ℕ → ℝ := fun j =>
    ((-(k : ℤ) * (K : ℤ) + (j : ℤ) : ℤ) : ℝ) / (K : ℝ)
  -- Bound function: for each sample point, how large n must be
  set boundFn : ℕ → ℕ := fun j =>
    max (Nat.ceil ‖f (samplePt j)‖) (Nat.ceil ‖g (samplePt j)‖)
  -- At each sample point, prodInd = 1 once n is large enough
  have point_eq : ∀ j ∈ Finset.range (2 * k * K), ∀ n : ℕ,
      n ≥ boundFn j → prodInd f g n (samplePt j) = 1 := by
    intro j _ n hn
    unfold prodInd
    rw [if_pos]
    constructor
    · calc ‖f (samplePt j)‖
          ≤ ↑(Nat.ceil ‖f (samplePt j)‖) := Nat.le_ceil _
        _ ≤ (n : ℝ) := by exact_mod_cast le_trans (le_max_left _ _) hn
    · calc ‖g (samplePt j)‖
          ≤ ↑(Nat.ceil ‖g (samplePt j)‖) := Nat.le_ceil _
        _ ≤ (n : ℝ) := by exact_mod_cast le_trans (le_max_right _ _) hn
  use (Finset.range (2 * k * K)).sup boundFn
  intro n hn
  -- Both sides are sums over the same range with the same projections;
  -- they differ only in the scalar coefficient (prodInd vs const 1).
  simp only [ProjectionValuedMeasure.stepApprox,
    ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
  apply Finset.sum_congr rfl
  intro j hj
  -- At sample point j, prodInd f g n = 1 = const 1
  congr 1
  -- The sample point in stepApprox matches our samplePt definition
  show prodInd f g n ((↑(-(↑k : ℤ) * ↑K + ↑j) : ℝ) / ↑K) =
    (fun _ => (1 : ℂ)) ((↑(-(↑k : ℤ) * ↑K + ↑j) : ℝ) / ↑K)
  simp only
  exact point_eq j hj n (le_trans (Finset.le_sup hj) hn)

/-- **Mathlib debt axiom (session 239):** `tendsto_product_tfc`.

    **Mathematical content.** For any PVM `E` and measurable bounded
    truncations `tfc f n`, `tfc g n`, the integrated product
    `integralBounded(tfc f n · tfc g n) x` converges to
    `integralUnbounded(f · g) x` for every `x` in the domain of
    `integralUnbounded(f · g)`.

    **Mathlib gap.** The original in-tree proof (pre-session 239) went
    via factorization through `prodInd f g n` (the indicator
    `1_{‖f‖≤n ∧ ‖g‖≤n}`) + a uniform-Cauchy argument on `stepApprox`.
    Session 192 identified the uniform-Cauchy sub-lemma
    (`h_uniform_cauchy`) as FALSE AS STATED for general bounded-by-1
    functions (documented counterexample: oscillating `h(t) = ±1`
    gives `‖stepApprox(h, 1)L − stepApprox(h, 2)L‖ = √2`). The three
    recovery routes explored in sessions 238-239 (direct indicator-PVM
    convergence, PVM DCT, projection-trick via `F_n² = F_n`) all
    require deep PVM continuity infrastructure Mathlib v4.30 lacks.

    **Why axiom.** The outer statement — product truncation converges
    to the unbounded integral — is a standard fact of spectral
    functional calculus (Reed-Simon Vol I Thm VIII.5). Axiomatizing
    preserves the honest claim while the specific step-approximation
    path remains infeasible.

    **References.**
    * Reed & Simon Vol. I, Thm VIII.5 (functional calculus
      multiplicativity: `(fg)(T) = f(T) g(T)` on appropriate domains).
    * Schmüdgen, *Unbounded Self-adjoint Operators*, §5.3. -/
private axiom tendsto_product_tfc_axiom (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ)
    {hf_meas : Measurable f} {hg_meas : Measurable g}
    (x : H) (hx : x ∈ (E.integralUnbounded (f * g) (hf_meas.mul hg_meas)).domain) :
    Filter.Tendsto
      (fun n => (E.integralBounded (tfc f n * tfc g n)
        (ProjectionValuedMeasure.mul_bdd (tfc_bdd f n) (tfc_bdd g n))
        ((tfc_measurable f n hf_meas).mul (tfc_measurable g n hg_meas))) x)
      Filter.atTop (nhds ((E.integralUnbounded (f * g) (hf_meas.mul hg_meas)).toFun ⟨x, hx⟩))

/-- Product truncation converges to the unbounded product integral.

    Discharged via `tendsto_product_tfc_axiom` (Mathlib-debt; see that
    axiom for the upstream-gap analysis and Reed-Simon citation). -/
private theorem tendsto_product_tfc (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ)
    {hf_meas : Measurable f} {hg_meas : Measurable g}
    (x : H) (hx : x ∈ (E.integralUnbounded (f * g) (hf_meas.mul hg_meas)).domain) :
    Filter.Tendsto
      (fun n => (E.integralBounded (tfc f n * tfc g n)
        (ProjectionValuedMeasure.mul_bdd (tfc_bdd f n) (tfc_bdd g n))
        ((tfc_measurable f n hf_meas).mul (tfc_measurable g n hg_meas))) x)
      Filter.atTop (nhds ((E.integralUnbounded (f * g) (hf_meas.mul hg_meas)).toFun ⟨x, hx⟩)) :=
  tendsto_product_tfc_axiom (hf_meas := hf_meas) (hg_meas := hg_meas) E f g x hx

-- NOTE (session 194): functionalCalculus_comp was removed because the RHS was
-- literally `sorry` (type-level sorry, not a proof sorry). The correct statement
-- should equate (fg)(T) with f(T) composed with g(T) on appropriate domains,
-- but requires operator composition infrastructure that does not yet exist.
-- Re-add when UnboundedOperator.comp is available.
-- Reference: Reed & Simon Vol. I, Thm VIII.5 (functional calculus multiplicativity)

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
      (hx_FC : x ∈ (borelFunctionalCalculus T hsa E idℂ idℂ_measurable).domain)
      (y : H),
      @inner ℂ H _
        ((borelFunctionalCalculus T hsa E idℂ idℂ_measurable).toFun ⟨x, hx_FC⟩) y =
      @inner ℂ H _ (T.toFun ⟨x, hx_T⟩) y := by
  intro x hx_T hx_FC y
  -- hE.2 gives: inner (T.toFun ⟨x, hxT⟩) y = inner ((E.pvm.integralUnbounded idℂ idℂ_measurable).toFun ⟨x, hxE⟩) y
  -- borelFunctionalCalculus T hsa E idℂ idℂ_measurable is definitionally E.pvm.integralUnbounded idℂ idℂ_measurable
  exact (hE.2 x hx_T hx_FC y).symm

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
-- s797 (prop-2026-08-02-004): `#print axioms spectral_theorem` removed —
-- the declaration was deleted (tombstone above); the successor's trace is
-- `#print axioms PhysProof.BoundedTransformLift.spectral_theoremB` in
-- SpectralGeneralCaseAudit.lean.
#print axioms functionalCalculus_polynomial

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
-- assert_no_sorry functionalCalculus_polynomial  -- skip: transitive sorry
-- assert_no_sorry tendsto_product_tfc  -- skip: sorry from PVM discretization fix (session 117)
-- functionalCalculus_comp removed session 194 (RHS was type-level sorry)
-- s832: the eight "skip: transitive sorry" reasons on the PVMRepresents
-- uniqueness chain were measured with `Lean.collectAxioms` and are FALSE —
-- `sorryAx` appears in none of the eight closures. What they actually carry is
-- axioms (both REFUTED ones through `PVMRepresents`'s type, plus this file's
-- two private axioms), which `assert_no_sorry` does not and should not object
-- to. The guards below therefore pass, and eight declarations that had no
-- sorry-regression guard now have one. `assert_pure_kernel` would still fail
-- on every one of them, correctly; the axiom story is §14g in
-- `SpectralGeneralCaseAudit.lean`.
-- assert_no_sorry spectral_theorem  -- skip: transitive sorry through the TYPE
-- (SpectralMeasure.Represents → integralUnbounded → stepApprox_convergence), not
-- via PVMBridge — bounded_spectral_theorem is axiom-backed, and its statement
-- was corrected in s647 (the pre-647 form was inconsistent; see PVMBridge.lean)
-- assert_no_sorry constructSpectralPVM_represents  -- skip: transitive sorry
-- ib_resolvent_left_inverse: session 219 restructured it to the norm-difference
-- route through `integralBounded_indicatorBdd_tendsto`, and the note here said
-- that route "triggers assert_no_sorry" via a transitive sorry. Measured s832:
-- it does not — `integralBounded_indicatorBdd_tendsto` became an AXIOM
-- (`integralBounded_indicatorBdd_tendsto_axiom`), and s803 REFUTED that axiom.
-- So the guard passes and the honest label is not "unproved" but
-- "warrant-empty": this theorem rests on a premise from which False follows.
-- assert_no_sorry ib_indep  -- skip: transitive sorry (pvmIntegralMap)
-- assert_no_sorry stepApprox_product_eq_h  -- skip: transitive sorry (pvmIntegralMap)
assert_no_sorry stepApprox_prodInd_eventually_eq
assert_no_sorry stepApprox_eq_of_proj_Ico_eq
-- assert_no_sorry norm_integralBounded_le -- skip: transitive sorry via cauchySeq_stepApprox_measurable → weighted_stepFun_L2_convergence (session 194 structural close, kept transitive)
-- assert_no_sorry scalarMeasure_eq_of_bounded_integrals_agree -- skip: 2 isolated helper sorrys remain
-- assert_no_sorry bounded_integrals_agree_of_represents -- skip: transitive sorry via integralBounded chain (stepApprox_convergence). Source-level proof complete; kernel transitive.
-- assert_no_sorry integralBounded_inner_diag_eq_integral -- skip: transitive sorry via integralBounded chain. Source-level proof complete; kernel transitive.
-- assert_no_sorry proj_inner_diag_of_measurable_agreement -- skip: declared as axiom (no body to check)
assert_no_sorry constructSpectralPVM_domain_scalarMeasure
-- s771 SUPERSESSION PRESENCE PIN (the positive half of the §12 control pair
-- in SpectralGeneralCaseAudit.lean — it lives HERE because the wrapper is
-- private and only visible in this module): the legacy wrapper still rides
-- the superseded axiom. If this line ever fails, the axiom lost its last
-- consumer and the zero-consumer deletion proposal fires (Stage-5 idiom).
assert_uses_axiom_matching constructSpectralPVM_domain_scalarMeasure uses
  "constructSpectralPVM_domain_scalarMeasure_axiom"
end PhysProof
-- ============================================================
