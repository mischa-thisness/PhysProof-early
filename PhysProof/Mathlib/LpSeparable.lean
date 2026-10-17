/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: lp_separable
label: Separability of lp over a countable index
phase: 1
difficulty: easy
blocks: fock, free_field
blockedBy:
desc: Upstream-candidate shim (claude-lp-separable-2026-10-16, free-field separability stage 1): Mathlib at our pin has no SeparableSpace instance for lp E p. Proves that lp E p is separable (and second countable) whenever the index type is countable, every fibre E i is separable and 1 ≤ p < ∞. Two theorems (separable, second countable), two instance forms under [Fact (p ≠ ∞)], four build-time self-tests (ℓ²(ℕ, ℂ) three ways and a dependent family).
relevance: The bosonic Fock space F₊(h) = lp (BosonNParticleSpace h) 2 is an lp over ℕ; its separability (needed to retire freeScalarField_separable_axiom) reduces through this theorem to separability of each n-particle sector. The theorem is generic in p with hp : p ≠ ∞ so FockSpace.lean can consume it unchanged.
ref: Reed & Simon Vol. I, Thm II.7 (ℓ² is separable); Mathlib lp.hasSum_single
url: https://en.wikipedia.org/wiki/Sequence_space
links:
  - Sequence space (Wikipedia) | https://en.wikipedia.org/wiki/Sequence_space | wiki
  - Separable space (Wikipedia) | https://en.wikipedia.org/wiki/Separable_space | wiki
  - lp spaces (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Normed/Lp/lpSpace.html | mathlib
  - TopologicalSpace.IsSeparable (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Bases.html | mathlib
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-16
---
# Separability of `lp E p` over a countable index

Mathlib at our pin gives `lp E p` its normed-group structure and the
finite-support approximation `lp.hasSum_single`, but no `SeparableSpace`
instance. This file proves the standard fact: for a countable index type,
separable fibres and `1 ≤ p < ∞`, the space `lp E p` is separable. The
proof is the textbook one — the images of the coordinate embeddings
`lp.single p i` form a countable union of separable sets, their ℤ-span is
separable, and the finitely supported truncations of any element converge
to it. Upstream candidate; if Mathlib grows its own instance at a future
pin, this file retires in the bump.
-/

import Mathlib.Analysis.Normed.Lp.lpSpace
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-! # Separability of `lp E p` over a countable index
One-line answer: `lp E p` is a separable (hence second-countable) space whenever
the index type is countable, every fibre `E i` is separable and `1 ≤ p < ∞`.
## Main results
`lp.separableSpace_of_countable` — the theorem, generic in `p` with the
hypothesis `p ≠ ∞` explicit (the `p = ∞` case is genuinely false: `ℓ^∞(ℕ)` is
not separable);
`lp.secondCountableTopology_of_countable` — the same conclusion upgraded to
`SecondCountableTopology` through the metric structure;
`lp.instSeparableSpace`, `lp.instSecondCountableTopology` — instance forms
under `[Fact (p ≠ ∞)]`.
## Why this matters
The bosonic Fock space over a one-particle Hilbert space `h` is
`lp (BosonNParticleSpace h) 2`, an `lp` over `ℕ`. Separability of the free
scalar field's Hilbert space (the Wightman "separable Hilbert space" clause,
formerly the axiom `freeScalarField_separable_axiom`, since stage 2 a private
theorem of the same name in `ScalarField.lean`) reduces through this file to
separability of each `n`-particle sector. The statement is kept
generic in `p` so `FockSpace.lean` can consume it unchanged (stage 2).
## Where it breaks
Nothing here is admitted: zero sorrys, no project axioms (`#print axioms`
shows only `propext`, `Classical.choice`, `Quot.sound`), both theorems pinned
`assert_no_sorry` and `assert_pure_kernel`; the two instance forms are one-line
wrappers of those theorems and carry no pins of their own. What is NOT
claimed: separability of any particular Fock sector (that is stage 2),
anything about `p = ∞`, and anything about an uncountable index type
(`lp (fun _ : ℝ => ℂ) 2` is not separable).
Provenance: claude-lp-separable-2026-10-16, free-field separability stage 1. -/

set_option autoImplicit false

open TopologicalSpace

namespace PhysProof

/-- **Separability of `lp E p` over a countable index.**

For a countable index type `ι`, a family of normed groups `E i` each of which
is separable, and an exponent `1 ≤ p < ∞`, the space `lp E p` is separable.

Proof: let `s := ⋃ i, range (lp.single p i)`. Each `lp.single p i` is an
isometry (`lp.isometry_single`), hence continuous, so each range is separable
(`isSeparable_range`) and the countable union is separable
(`IsSeparable.iUnion`). The ℤ-span of a separable set is separable
(`IsSeparable.span`, with `ℤ` countable hence separable, and scalar
multiplication by `ℤ` continuous on any topological additive group). Finally
the span is dense: by `lp.hasSum_single` the finite partial sums
`∑ i ∈ t, lp.single p i (f i)` converge to `f`, and each partial sum lies in
the span (`Submodule.sum_mem`). A dense separable set makes the whole space
separable (`Dense.isSeparable_iff`).

Only `NormedAddCommGroup` structure on the fibres is used — no scalar field
is needed, because the span is taken over `ℤ`. The hypothesis `p ≠ ∞` is
essential: `ℓ^∞(ℕ, ℂ)` is not separable. -/
theorem lp.separableSpace_of_countable {ι : Type*} [Countable ι] {E : ι → Type*}
    [∀ i, NormedAddCommGroup (E i)] [∀ i, SeparableSpace (E i)]
    {p : ENNReal} [Fact (1 ≤ p)] (hp : p ≠ ⊤) : SeparableSpace (lp E p) := by
  classical
  let s : Set (lp E p) := ⋃ i, Set.range (lp.single p i)
  have hsep : IsSeparable s :=
    IsSeparable.iUnion fun i => isSeparable_range (lp.isometry_single i).continuous
  have hspan : IsSeparable (Submodule.span ℤ s : Set (lp E p)) := hsep.span
  have hdense : Dense (Submodule.span ℤ s : Set (lp E p)) := by
    intro f
    have hsum := lp.hasSum_single hp f
    refine mem_closure_of_tendsto hsum (Filter.Eventually.of_forall fun t => ?_)
    exact Submodule.sum_mem _ fun i _ =>
      Submodule.subset_span (Set.mem_iUnion.2 ⟨i, Set.mem_range_self _⟩)
  exact hdense.isSeparable_iff.1 hspan

/-- `lp E p` over a countable index with separable fibres is second countable
for `1 ≤ p < ∞`: a separable metric space is second countable
(`UniformSpace.secondCountable_of_separable`). -/
theorem lp.secondCountableTopology_of_countable {ι : Type*} [Countable ι]
    {E : ι → Type*} [∀ i, NormedAddCommGroup (E i)] [∀ i, SeparableSpace (E i)]
    {p : ENNReal} [Fact (1 ≤ p)] (hp : p ≠ ⊤) : SecondCountableTopology (lp E p) := by
  haveI := lp.separableSpace_of_countable (E := E) hp
  exact UniformSpace.secondCountable_of_separable (lp E p)

/-- Instance form of `lp.separableSpace_of_countable` under `[Fact (p ≠ ∞)]`.
There is no global `Fact ((2 : ℝ≥0∞) ≠ ∞)` instance at this Mathlib pin, so a
consumer at `p = 2` supplies it locally (`⟨ENNReal.ofNat_ne_top⟩`) or calls the
theorem with the explicit hypothesis. -/
instance lp.instSeparableSpace {ι : Type*} [Countable ι] {E : ι → Type*}
    [∀ i, NormedAddCommGroup (E i)] [∀ i, SeparableSpace (E i)]
    {p : ENNReal} [Fact (1 ≤ p)] [hp : Fact (p ≠ ⊤)] : SeparableSpace (lp E p) :=
  lp.separableSpace_of_countable hp.out

/-- Instance form of `lp.secondCountableTopology_of_countable` under
`[Fact (p ≠ ∞)]`. -/
instance lp.instSecondCountableTopology {ι : Type*} [Countable ι] {E : ι → Type*}
    [∀ i, NormedAddCommGroup (E i)] [∀ i, SeparableSpace (E i)]
    {p : ENNReal} [Fact (1 ≤ p)] [hp : Fact (p ≠ ⊤)] : SecondCountableTopology (lp E p) :=
  lp.secondCountableTopology_of_countable hp.out

/-! ## Controls

Self-tests: the classical `ℓ²(ℕ, ℂ)` through the theorem (explicit `p ≠ ∞`),
through the instance (local `Fact`), and the general statements as `#check`s
so a signature drift at a Mathlib bump is caught at build time. -/

example : SeparableSpace (lp (fun _ : ℕ => ℂ) 2) :=
  lp.separableSpace_of_countable (by norm_num)

example : SeparableSpace (lp (fun _ : ℕ => ℂ) 2) :=
  haveI : Fact ((2 : ENNReal) ≠ ⊤) := ⟨ENNReal.ofNat_ne_top⟩
  inferInstance

example : SecondCountableTopology (lp (fun _ : ℕ => ℂ) 2) :=
  lp.secondCountableTopology_of_countable (by norm_num)

-- A genuinely dependent family (the shape FockSpace.lean builds over: one
-- separable fibre per particle number `n`, here `Fin n → ℂ`).
example : SeparableSpace (lp (fun n : ℕ => Fin n → ℂ) 2) :=
  lp.separableSpace_of_countable (by norm_num)

#check @lp.separableSpace_of_countable
#check @lp.secondCountableTopology_of_countable
#check @lp.instSeparableSpace
#check @lp.instSecondCountableTopology

#print axioms lp.separableSpace_of_countable
#print axioms lp.secondCountableTopology_of_countable

assert_no_sorry lp.separableSpace_of_countable
assert_no_sorry lp.secondCountableTopology_of_countable
assert_pure_kernel lp.separableSpace_of_countable
assert_pure_kernel lp.secondCountableTopology_of_countable

end PhysProof
