/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: lcqft_causal_locality
label: Haag-Kastler locality at full grade, over a monoid-valued LCQFT
phase: 6
difficulty: medium
blocks: lcqft
blockedBy: causal_mixin, causal_complement_bridge
desc: A new locally covariant structure, LocCovMonoidQFT, whose spacetimes carry their causal order as data and whose algebras are monoids, so that Einstein causality is stated as commutation of pushed-forward observables over causally separated images. Over it, haagKastler_is_lcqft_on_minkowski_local proves isotony as law, Haag-Kastler locality at full grade (commuting embedded observables) and covariance over causal symmetries, all sorry-free. The class is shown non-degenerate by the spacelike trace monoid, a model whose global Minkowski algebra is non-commutative, which refutes the old range-keyed causality field, and whose local algebras do not exhaust the global one.
relevance: The old wall haagKastler_is_lcqft_on_minkowski_unconditional (LCQFT.lean) is degenerate as stated, and its structure LocCovQFTTheory has a placeholder causality field, a range-disjointness notion of spacelike separation, and a time-slice field that collapses every model to a constant net (audit U46-009). The s920 restatement sketch (B) was refuted twice by kernel-checked probes. This module is the repaired restatement as a new declaration beside the old one; the old sorry, its record and the public count are untouched.
ref: PhysProof/Physics/QFT/Axioms/LCQFT.lean, PhysProof/Physics/QFT/Axioms/CausalMixin.lean, PhysProof/Physics/QFT/Axioms/CausalComplementBridge.lean
links:
  - Brunetti, Fredenhagen & Verch, The generally covariant locality principle, CMP 237 (2003) | https://doi.org/10.1007/s00220-003-0815-7 | paper
  - Haag, Local Quantum Physics, Ch. III | https://doi.org/10.1007/978-3-642-61458-3 | textbook
  - Cartier & Foata, Problemes combinatoires de commutation et rearrangements, LNM 85 (1969) | https://doi.org/10.1007/BFb0079468 | book
integrity: 100
findings: 0
contagion: 0
---
# LCQFT causal locality

The corrected Haag-Kastler recovery wall over a monoid-valued, causally ordered LCQFT,
with a non-commutative model and a mutant control.
-/

/- NARRATIVE
Three defects kept `haagKastler_is_lcqft_on_minkowski_unconditional` from saying anything.
Its algebras carry no multiplication, so the Einstein-causality field of
`LocCovQFTTheory` is the placeholder `push f₁ a₁ = push f₁ a₁`. Its notion of spacelike
separation is range disjointness, which a timelike pair of points satisfies. And its
time-slice field, keyed on an `IsCauchyMorphism` that reduces under the skeleton's
placeholders to "the image is nonempty", forces every nonempty region's algebra to exhaust
the global algebra (audit U46-009), so every model is a constant net. The s920 sketch (B)
tried to repair the second defect with a universally bound `[CausalOrderOn N]`; one
skeptic fired that binder at the discrete order and recovered range disjointness, the
other used the degenerate time-slice to prove every model commutative.

This module answers all three. The causal order becomes data of the spacetime object
(`CausalGlobHyp`), so a different order is a different object with a different algebra
and no binder can be fired at a degenerate order. Morphisms (`CausalEmbedding`) preserve
and reflect the order, which is what makes them carry spacelike pairs to spacelike pairs.
The algebras are monoids and the pushes are monoid homomorphisms, so causality can say
`Commute`. And the structure has no time-slice field: Brunetti, Fredenhagen and Verch treat
causality and time-slice as separate properties of the functor, and Haag-Kastler recovery
needs only isotony and causality.

The wall itself is then short. Isotony and covariance are functoriality applied to region
inclusions and causal symmetries; locality is the causality field applied to two region
embeddings, whose images are the regions themselves. That is what BFV mean by recovering
the Haag-Kastler net from a locally covariant theory: the content sits in the class, not in
a deep proof. So the module's weight is on showing the class is not degenerate. The model
is the spacelike trace monoid: the free monoid on spacetime points, modulo commutation of
spacelike-separated generators (a Cartier-Foata partially commutative monoid). In it the
generators of two timelike-related points do not commute, so the global Minkowski algebra is
non-commutative, the old range-keyed causality field is false, and the algebra of a
one-point region is not all of the global algebra although the old `IsCauchyMorphism` holds
for its embedding. A mutant, the free-monoid functor with every field except causality,
fails the locality conclusion.
-/

/- PLAIN
A local quantum field theory assigns to each region of spacetime a collection of
measurements that can be made there, and the central physical rule is that measurements in
two regions that cannot signal each other do not disturb each other: done in either order,
they give the same result. The project's general framework had a slot for that rule but
filled it with a statement that says nothing, because its measurements could not be
combined at all. This file builds a version of the framework in which measurements can be
combined one after another, writes the rule properly, and proves that the textbook rule for
flat spacetime follows from it. To check the framework is not secretly empty or trivial, it
exhibits a toy theory in which measurements at the same place at two different times do
NOT commute, while measurements at spacelike separation do; and a broken toy theory without
the rule, in which the textbook rule fails.
confidence: 82
breaks: "Measurements" here are elements of a monoid, not operators on a Hilbert space: no
probabilities, no states, no dynamics. The toy theory is a combinatorial word model, not a
physical field. "Proves the textbook rule follows" is a projection of the framework's own
axiom, and the regions keep the causal order of the ambient spacetime, which matches a
region's own order only for causally convex regions.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="60" x2="26" y2="40" stroke="var(--text2)"/>
  <line x1="46" y1="60" x2="26" y2="40" stroke="var(--text2)"/>
  <line x1="6" y1="20" x2="26" y2="40" stroke="var(--text2)"/>
  <line x1="46" y1="20" x2="26" y2="40" stroke="var(--text2)"/>
  <circle cx="26" cy="40" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="64" cy="40" r="3" fill="var(--green)" stroke="var(--green)"/>
  <path d="M30 37 q17 -10 31 0" stroke="var(--green)"/>
  <path d="M61 43 q-17 10 -31 0" stroke="var(--green)"/>
  <circle cx="26" cy="14" r="3" fill="var(--red)" stroke="var(--red)"/>
  <path d="M23 18 v18" stroke="var(--red)" stroke-dasharray="2 3"/>
</svg>
-/

/- REFERENCES
PAPER: Brunetti, R., Fredenhagen, K. & Verch, R., "The generally covariant locality principle", CMP 237 (2003) 31-68
  doi: 10.1007/s00220-003-0815-7
  "Def 2.1 spacelike separation, Axiom 3 Einstein causality, Axiom 4 time-slice (kept out here), and the recovery of the Haag-Kastler net"

TEXTBOOK: Haag, R., "Local Quantum Physics: Fields, Particles, Algebras", 2nd ed. (Springer, 1996)
  url: https://doi.org/10.1007/978-3-642-61458-3
  "Ch. III.1 — isotony, locality and covariance of the net"

BOOK: Cartier, P. & Foata, D., "Problemes combinatoires de commutation et rearrangements", Lecture Notes in Mathematics 85 (Springer, 1969)
  doi: 10.1007/BFb0079468
  "Partially commutative (trace) monoids: the free monoid modulo commutation of a symmetric independence relation"

REFERENCE: PhysProof/Physics/QFT/Axioms/LCQFT.lean
  "LocCovQFTTheory, LocMorphism, GlobHypSpacetime and the old wall at :587 (untouched)"

REFERENCE: PhysProof/Physics/QFT/Axioms/CausalMixin.lean
  "minkowskiGlobHyp, minkowskiRegion, the region morphisms, IsCausalSymmetry (s799)"
-/

import PhysProof.Physics.QFT.Axioms.CausalComplementBridge
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Haag-Kastler locality at full grade over a monoid-valued LCQFT

One-line answer: for every `LocCovMonoidQFT`, the canonical Minkowski region net satisfies
isotony as a law, Haag-Kastler locality as commutation of embedded observables, and
covariance over causal symmetries; and the class has a non-commutative model.

## Main definitions

* `CausalGlobHyp` — a `GlobHypSpacetime` together with a causal order on its points, as data.
* `CausalEmbedding` — a `LocMorphism` that preserves and reflects the causal order.
* `LocCovMonoidFunctor` — monoid-valued functor on causal embeddings, pushing by monoid homs.
* `LocCovMonoidQFT` — adds Einstein causality: observables pushed along embeddings with
  causally separated images commute. No time-slice field.
* `traceQFT` — the spacelike trace monoid model.

## Main results

* `haagKastler_is_lcqft_on_minkowski_local` — the corrected wall (five clauses).
* `haagKastler_is_lcqft_on_minkowski_local_hkLocality` — its locality clause in the exact
  hypothesis shape of `HKTheory.locality`, `O₂ ⊆ causalComplement O₁`.
* `trace_mink_timelike_noncomm` — in `traceQFT` the global Minkowski algebra is not
  commutative.
* `trace_refutes_range_keyed`, `trace_refutes_range_keyed_field` — range-disjoint regions
  whose observables do not commute; the range-keyed causality field is false in `traceQFT`.
* `freeFunctor_fails_locality` — mutant control: without the causality field, locality fails.
* `trace_local_not_surjective` — the old `IsCauchyMorphism` holds for a one-point region, yet
  its algebra does not exhaust the global one: no U46-009 collapse.
* `mink_eq_ofMixin` — the Minkowski object is the one derived from the s799 mixin, by `rfl`.

## Why this matters

It is the first sorry-free statement of the honest Haag-Kastler recovery from a locally
covariant theory: commuting observables in spacelike-separated regions, not merely disjoint
images (the separation grade of `haagKastler_is_lcqft_on_minkowski_causal`).

## Where it breaks

* NOT pure kernel. Every declaration that touches a `GlobHypSpacetime` or `LocMorphism`
  inherits the skeleton's placeholder axioms through their default fields:
  `IsGloballyHyperbolicP.placeholder`, `HasCauchySurfaceP.placeholder`,
  `CausallyConvexM.placeholder`, `PreservesOrientationM.placeholder` (LCQFT.lean's
  pre-existing debt). Their guards are `assert_no_sorry`, and the axiom sets are recorded
  in the build receipt. Pure kernel: the trace-monoid combinatorics (including
  `trace_causality`, the causality field of the model), `CausalEmbedding.sep_map`
  and the dilation guards.
* The locality clause is a projection of the `einsteinCausality` field; isotony and
  covariance hold for every `LocCovMonoidFunctor` (`locCovMonoidFunctor_isotony_covariance`).
  The content is that the class is non-degenerate, shown by `traceQFT`.
* `traceQFT` is a universal combinatorial model, not a physical QFT: no C*-structure, no
  state, no dynamics. The degenerate one-element model also inhabits the class.
* A region object carries the ambient causal order restricted to the region; that equals the
  region's own causal order only for causally convex regions.
* The domain category is causal, not isometric: causal symmetries include dilations
  (`isCausalSymmetry_dilation`), so the covariance clause includes scale transport. Whether
  massive theories are natural models of this class is not addressed.
* Universe 0 only. No time-slice axiom (U46-009 decides whether one can ever be added).
* The old wall `haagKastler_is_lcqft_on_minkowski_unconditional` (LCQFT.lean:587) is not
  touched, not closed and not re-pointed; whether to retire or re-point it is Mischa's
  decision. Nothing here states or bears on `hasMassGap`. The main wall's dependency
  closure, proof bodies included, contains no HaagKastler.lean constant; only the
  `_hkLocality` corollary reaches HaagKastler.lean (`causalComplement`, and
  `lorentzInner_sub_self_comm` through the bridge).

Provenance: task claude-hk-causal-locality-2026-11-07 (2026-11-07); s920 verdict and both
skeptic refutations; audit U46-009; probes check_hk_monoid_restatement.lean and
check_unit_review.lean.
-/

set_option autoImplicit false

namespace PhysProof.LCQFT

/-! ### Causally ordered spacetimes and causal embeddings -/

/-- **A spacetime skeleton whose causal order is part of the object** (shape (c) of
prop-2026-08-05-005: a new bundling structure). Because the order is data of the object,
an LCQFT indexed by `CausalGlobHyp` assigns a possibly different algebra to the same
carrier with a different order. This is what blocks the s920 skeptic-1 collapse, where a
universally bound `[CausalOrderOn N]` binder was instantiated at the discrete order to
recover range disjointness.

Universe 0 only. What this does not provide: a metric, a volume element or a Cauchy
surface; the `GlobHypSpacetime` fields are still placeholder-discharged. -/
structure CausalGlobHyp extends GlobHypSpacetime.{0} where
  /-- The causal order carried by the spacetime's points. -/
  order : HasCausalOrder carrier

/-- `M.Prec x y`: in `M`'s own causal order, a signal at `x` can reach `y`. -/
def CausalGlobHyp.Prec (M : CausalGlobHyp) (x y : M.carrier) : Prop :=
  @causallyPrecedes M.carrier M.order x y

/-- `M.Sep x y`: spacelike separation in `M`'s own causal order (neither precedes). -/
def CausalGlobHyp.Sep (M : CausalGlobHyp) (x y : M.carrier) : Prop :=
  @PhysProof.SpacelikeSeparated M.carrier M.order x y

/-- `M.SepRegions O₁ O₂`: every point of `O₁` is spacelike from every point of `O₂` in
`M`'s own causal order. -/
def CausalGlobHyp.SepRegions (M : CausalGlobHyp) (O₁ O₂ : Set M.carrier) : Prop :=
  @PhysProof.SpacelikeSeparatedRegions M.carrier M.order O₁ O₂

/-- **A causal embedding**: a `LocMorphism` that preserves and reflects the causal order.
Reflection is the order-theoretic shadow of causal convexity (BFV's morphisms have causally
convex images), and it is what carries spacelike pairs to spacelike pairs
(`CausalEmbedding.sep_map`). -/
structure CausalEmbedding (M N : CausalGlobHyp) extends
    LocMorphism M.toGlobHypSpacetime N.toGlobHypSpacetime where
  /-- Causal pairs map to causal pairs. -/
  map_prec : ∀ x y, M.Prec x y → N.Prec (map x) (map y)
  /-- Causal pairs in the image come from causal pairs. -/
  reflect_prec : ∀ x y, N.Prec (map x) (map y) → M.Prec x y

/-- The identity causal embedding. -/
def CausalEmbedding.id (M : CausalGlobHyp) : CausalEmbedding M M where
  toLocMorphism := LocMorphism.id M.toGlobHypSpacetime
  map_prec := fun _ _ h => h
  reflect_prec := fun _ _ h => h

/-- Composition of causal embeddings. -/
def CausalEmbedding.comp {M N P : CausalGlobHyp}
    (f : CausalEmbedding N P) (g : CausalEmbedding M N) : CausalEmbedding M P where
  toLocMorphism := LocMorphism.comp f.toLocMorphism g.toLocMorphism
  map_prec := fun x y h => f.map_prec _ _ (g.map_prec x y h)
  reflect_prec := fun x y h => g.reflect_prec x y (f.reflect_prec _ _ h)

/-- **Causal embeddings carry spacelike pairs to spacelike pairs** — by reflection: if the
images could signal each other, so could the originals. -/
theorem CausalEmbedding.sep_map {M N : CausalGlobHyp} (f : CausalEmbedding M N)
    {x y : M.carrier} (h : M.Sep x y) : N.Sep (f.map x) (f.map y) :=
  ⟨fun hc => h.1 (f.reflect_prec _ _ hc), fun hc => h.2 (f.reflect_prec _ _ hc)⟩

/-! ### The monoid-valued locally covariant theory -/

/-- **The functor layer**: each causally ordered spacetime gets a monoid of observables,
and each causal embedding a monoid homomorphism, functorially. The monoid structure is the
minimum needed to state commutation; there is no linear, `*`- or C*-structure. -/
structure LocCovMonoidFunctor where
  /-- The observables of each spacetime. -/
  algebra : CausalGlobHyp → Type
  /-- Observables can be composed. -/
  [inst : ∀ M, Monoid (algebra M)]
  /-- Pushforward of observables along a causal embedding, as a monoid homomorphism. -/
  push : ∀ {M N : CausalGlobHyp}, CausalEmbedding M N → (algebra M →* algebra N)
  /-- Functoriality: identity. -/
  push_id : ∀ (M : CausalGlobHyp) (a : algebra M), push (CausalEmbedding.id M) a = a
  /-- Functoriality: composition. -/
  push_comp : ∀ {M N P : CausalGlobHyp} (f : CausalEmbedding N P) (g : CausalEmbedding M N)
    (a : algebra M), push (CausalEmbedding.comp f g) a = push f (push g a)

attribute [instance] LocCovMonoidFunctor.inst

/-- **A monoid-valued locally covariant QFT**: a `LocCovMonoidFunctor` satisfying Einstein
causality keyed on CAUSAL separation in the target object's own order (BFV Axiom 3):
observables pushed along two embeddings whose images are spacelike separated commute.

There is deliberately NO time-slice field. Under the current skeleton the existing
`IsCauchyMorphism` reduces to "the image is nonempty" (audit U46-009), so the existing
`timeSlice` would make every nonempty region's algebra exhaust the global one;
`trace_local_not_surjective` shows it would exclude `traceQFT`. A time-slice axiom can be
added only once it is keyed on a contentful Cauchy predicate. -/
structure LocCovMonoidQFT extends LocCovMonoidFunctor where
  /-- **Einstein causality**: pushed observables over causally separated images commute. -/
  einsteinCausality : ∀ (M₁ M₂ N : CausalGlobHyp) (f₁ : CausalEmbedding M₁ N)
    (f₂ : CausalEmbedding M₂ N),
    N.SepRegions (Set.range f₁.map) (Set.range f₂.map) →
    ∀ (a₁ : algebra M₁) (a₂ : algebra M₂), Commute (push f₁ a₁) (push f₂ a₂)

/-! ### Minkowski space and its regions as causal objects -/

/-- Minkowski spacetime as a causal object, with the s793 order `MinkowskiPrecedes`. -/
def CausalGlobHyp.mink : CausalGlobHyp where
  toGlobHypSpacetime := minkowskiGlobHyp
  order := inferInstanceAs (HasCausalOrder MinkowskiSpace)

/-- A region of Minkowski space as a causal object, with the ambient order restricted to
it. This is the region's own causal order only when the region is causally convex. -/
def CausalGlobHyp.region (O : Set MinkowskiSpace) : CausalGlobHyp where
  toGlobHypSpacetime := minkowskiRegion O
  order := inferInstanceAs (HasCausalOrder ↥O)

/-- The inclusion of a region into Minkowski space, as a causal embedding. -/
def CausalEmbedding.regionEmbed (O : Set MinkowskiSpace) :
    CausalEmbedding (CausalGlobHyp.region O) CausalGlobHyp.mink where
  toLocMorphism := minkowskiRegionEmbed O
  map_prec := fun _ _ h => h
  reflect_prec := fun _ _ h => h

/-- The inclusion of a smaller region into a larger one, as a causal embedding. -/
def CausalEmbedding.regionIncl {O₁ O₂ : Set MinkowskiSpace} (h : O₁ ⊆ O₂) :
    CausalEmbedding (CausalGlobHyp.region O₁) (CausalGlobHyp.region O₂) where
  toLocMorphism := minkowskiRegionIncl h
  map_prec := fun _ _ h => h
  reflect_prec := fun _ _ h => h

/-- A causal symmetry of Minkowski space as a causal embedding of `mink` into itself. -/
def CausalEmbedding.symMorph {g : MinkowskiSpace → MinkowskiSpace} (hg : IsCausalSymmetry g) :
    CausalEmbedding CausalGlobHyp.mink CausalGlobHyp.mink where
  toLocMorphism := causalSymmetryMorphism hg
  map_prec := fun x y h => hg.map_precedes x y h
  reflect_prec := fun _ _ h => hg.reflect h

/-- A causal symmetry restricted to a region, landing in the image region. -/
def CausalEmbedding.symOnRegion {g : MinkowskiSpace → MinkowskiSpace} (hg : IsCausalSymmetry g)
    (O : Set MinkowskiSpace) :
    CausalEmbedding (CausalGlobHyp.region O) (CausalGlobHyp.region (g '' O)) where
  toLocMorphism := causalSymmetryOnRegion hg O
  map_prec := fun x y h => hg.map_precedes x.val y.val h
  reflect_prec := fun _ _ h => hg.reflect h

open CausalGlobHyp (mink region)
open CausalEmbedding (regionEmbed regionIncl symMorph symOnRegion)

/-- On the Minkowski object, region separation is `SpacelikeSeparatedRegions` — by `rfl`. -/
theorem CausalGlobHyp.mink_sepRegions_iff (O₁ O₂ : Set MinkowskiSpace) :
    mink.SepRegions O₁ O₂ ↔ PhysProof.SpacelikeSeparatedRegions O₁ O₂ :=
  Iff.rfl

/-! ### The corrected wall -/

/-- **Haag-Kastler recovery from a monoid-valued LCQFT — the corrected wall, at full grade.**

For every `LocCovMonoidQFT` `A`, the canonical net `O ↦ A.algebra (region O)` on Minkowski
space satisfies:

* **(i) isotony as a law**: region inclusion along `O ⊆ O` is the identity, inclusions
  compose, and embedding after inclusion is the direct embedding;
* **(ii) Haag-Kastler locality at full grade**: if `O₁` and `O₂` are spacelike separated
  (every point of one is causally unrelated to every point of the other, in
  `MinkowskiPrecedes`), then every observable of `O₁` commutes with every observable of
  `O₂` once both are embedded in `A.algebra mink`;
* **(iii) covariance over causal symmetries**: acting on a region and embedding equals
  embedding and acting globally.

This is the corrected form of `haagKastler_is_lcqft_on_minkowski_unconditional`
(LCQFT.lean:587), stated as a NEW declaration beside it; the old sorry is untouched. Clause
(ii) is what `haagKastler_is_lcqft_on_minkowski_causal` (CausalMixin.lean) could state
only at separation grade, because `LocCovQFTTheory`'s algebras carry no multiplication.

**What this does not prove.** Clause (ii) is the causality field applied to the two region
embeddings, whose images are `O₁` and `O₂`; (i) and (iii) are functoriality and hold for
every `LocCovMonoidFunctor` (`locCovMonoidFunctor_isotony_covariance`). This is BFV's sense
of recovering the Haag-Kastler net: the content sits in the class, which is shown
non-degenerate by `traceQFT`, `trace_refutes_range_keyed` and `freeFunctor_fails_locality`,
not in a deep proof. There is no C*-structure, no vacuum, no Poincare representation, and
no time-slice axiom. Causal symmetries include dilations (`isCausalSymmetry_dilation`), so
(iii) is transport over the causal category, not the isometric one. The hypothesis of (ii)
is `SpacelikeSeparatedRegions`, which keeps the dependency closure free of HaagKastler.lean
constants; the `HKTheory.locality`-shaped form is the corollary
`haagKastler_is_lcqft_on_minkowski_local_hkLocality`.

Not pure kernel: it inherits the four LCQFT placeholder axioms through the
`GlobHypSpacetime` and `LocMorphism` default fields (`IsGloballyHyperbolicP.placeholder`,
`HasCauchySurfaceP.placeholder`, `CausallyConvexM.placeholder`,
`PreservesOrientationM.placeholder`). -/
theorem haagKastler_is_lcqft_on_minkowski_local (A : LocCovMonoidQFT) :
    -- (i) isotony as law (identity, composition, embedding compatibility)
    (∀ (O : Set MinkowskiSpace) (x : A.algebra (region O)),
        A.push (regionIncl (Set.Subset.refl O)) x = x)
    ∧ (∀ (O₁ O₂ O₃ : Set MinkowskiSpace) (h₁ : O₁ ⊆ O₂) (h₂ : O₂ ⊆ O₃)
        (x : A.algebra (region O₁)),
        A.push (regionIncl (h₁.trans h₂)) x = A.push (regionIncl h₂) (A.push (regionIncl h₁) x))
    ∧ (∀ (O₁ O₂ : Set MinkowskiSpace) (h : O₁ ⊆ O₂) (x : A.algebra (region O₁)),
        A.push (regionEmbed O₂) (A.push (regionIncl h) x) = A.push (regionEmbed O₁) x)
    -- (ii) Haag-Kastler locality at FULL grade: commuting embedded observables
    ∧ (∀ (O₁ O₂ : Set MinkowskiSpace), PhysProof.SpacelikeSeparatedRegions O₁ O₂ →
        ∀ (x₁ : A.algebra (region O₁)) (x₂ : A.algebra (region O₂)),
          Commute (A.push (regionEmbed O₁) x₁) (A.push (regionEmbed O₂) x₂))
    -- (iii) covariance over causal symmetries
    ∧ (∀ (g : MinkowskiSpace → MinkowskiSpace) (hg : IsCausalSymmetry g)
        (O : Set MinkowskiSpace) (x : A.algebra (region O)),
        A.push (regionEmbed (g '' O)) (A.push (symOnRegion hg O) x)
          = A.push (symMorph hg) (A.push (regionEmbed O) x)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro O x
    exact A.push_id (region O) x
  · intro O₁ O₂ O₃ h₁ h₂ x
    exact A.push_comp (regionIncl h₂) (regionIncl h₁) x
  · intro O₁ O₂ h x
    exact (A.push_comp (regionEmbed O₂) (regionIncl h) x).symm
  · intro O₁ O₂ h x₁ x₂
    apply A.einsteinCausality
    have h₁ : Set.range (regionEmbed O₁).map = O₁ := Subtype.range_val
    have h₂ : Set.range (regionEmbed O₂).map = O₂ := Subtype.range_val
    rw [h₁, h₂]
    exact h
  · intro g hg O x
    exact (A.push_comp (regionEmbed (g '' O)) (symOnRegion hg O) x).symm.trans
      (A.push_comp (symMorph hg) (regionEmbed O) x)

/-- **The locality clause in Haag-Kastler's own shape.** The hypothesis of
`HKTheory.locality` is `O₂ ⊆ causalComplement O₁` (a positive Lorentz interval from every
point of `O₁`); through `subset_causalComplement_iff` it is the `SpacelikeSeparatedRegions`
hypothesis of clause (ii) of the wall.

What this does not prove: that `A` induces an `HKTheory`. That needs C*-algebras, a vacuum
state and a `PoincareCover` action that an LCQFT does not supply, and it waits on the
HaagKastler.lean thread. Unlike the wall, this corollary depends on two HaagKastler.lean
constants, read only: `causalComplement` and, through the bridge, `lorentzInner_sub_self_comm`.
It inherits the same four placeholder axioms. -/
theorem haagKastler_is_lcqft_on_minkowski_local_hkLocality (A : LocCovMonoidQFT)
    (O₁ O₂ : Set MinkowskiSpace) (h : O₂ ⊆ causalComplement O₁)
    (x₁ : A.algebra (region O₁)) (x₂ : A.algebra (region O₂)) :
    Commute (A.push (regionEmbed O₁) x₁) (A.push (regionEmbed O₂) x₂) :=
  (haagKastler_is_lcqft_on_minkowski_local A).2.2.2.1 O₁ O₂
    ((subset_causalComplement_iff O₁ O₂).1 h) x₁ x₂

/-- **Honest accounting: four of the five clauses are functoriality.** Isotony (three
clauses) and covariance hold for every `LocCovMonoidFunctor`, with no causality field at
all, including the mutant `freeFunctor`. Only clause (ii) of the wall uses
`einsteinCausality`, and `freeFunctor_fails_locality` shows it cannot be dropped. -/
theorem locCovMonoidFunctor_isotony_covariance (F : LocCovMonoidFunctor) :
    (∀ (O : Set MinkowskiSpace) (x : F.algebra (region O)),
        F.push (regionIncl (Set.Subset.refl O)) x = x)
    ∧ (∀ (O₁ O₂ O₃ : Set MinkowskiSpace) (h₁ : O₁ ⊆ O₂) (h₂ : O₂ ⊆ O₃)
        (x : F.algebra (region O₁)),
        F.push (regionIncl (h₁.trans h₂)) x = F.push (regionIncl h₂) (F.push (regionIncl h₁) x))
    ∧ (∀ (O₁ O₂ : Set MinkowskiSpace) (h : O₁ ⊆ O₂) (x : F.algebra (region O₁)),
        F.push (regionEmbed O₂) (F.push (regionIncl h) x) = F.push (regionEmbed O₁) x)
    ∧ (∀ (g : MinkowskiSpace → MinkowskiSpace) (hg : IsCausalSymmetry g)
        (O : Set MinkowskiSpace) (x : F.algebra (region O)),
        F.push (regionEmbed (g '' O)) (F.push (symOnRegion hg O) x)
          = F.push (symMorph hg) (F.push (regionEmbed O) x)) :=
  ⟨fun O x => F.push_id (region O) x,
   fun _ _ _ h₁ h₂ x => F.push_comp (regionIncl h₂) (regionIncl h₁) x,
   fun _ O₂ h x => (F.push_comp (regionEmbed O₂) (regionIncl h) x).symm,
   fun g hg O x => (F.push_comp (regionEmbed (g '' O)) (symOnRegion hg O) x).symm.trans
      (F.push_comp (symMorph hg) (regionEmbed O) x)⟩

/-! ### Free-monoid helper lemmas -/

namespace TraceModel

/-- `FreeMonoid.map` along the identity function is the identity, pointwise. -/
theorem map_id_apply {α : Type} (w : FreeMonoid α) : FreeMonoid.map (fun x : α => x) w = w := by
  refine FreeMonoid.inductionOn' w ?_ ?_
  · simp
  · intro b a ih
    rw [map_mul, FreeMonoid.map_of, ih]

/-- `FreeMonoid.map` along a composite is the composite of the maps, pointwise. -/
theorem map_comp_apply {α β γ : Type} (f : β → γ) (g : α → β) (w : FreeMonoid α) :
    FreeMonoid.map (fun x => f (g x)) w = FreeMonoid.map f (FreeMonoid.map g w) := by
  refine FreeMonoid.inductionOn' w ?_ ?_
  · simp
  · intro b a ih
    rw [map_mul, map_mul, map_mul, FreeMonoid.map_of, FreeMonoid.map_of, FreeMonoid.map_of, ih]

/-- In a quotient of a free monoid, if every pair of generators coming from `f` and from
`g` commutes, then every pair of words mapped along `f` and `g` commutes. -/
theorem commute_map_words {α β γ : Type} (c : Con (FreeMonoid α)) (f : β → α) (g : γ → α)
    (h : ∀ b e, Commute (c.mk' (FreeMonoid.of (f b))) (c.mk' (FreeMonoid.of (g e))))
    (u : FreeMonoid β) (v : FreeMonoid γ) :
    Commute (c.mk' (FreeMonoid.map f u)) (c.mk' (FreeMonoid.map g v)) := by
  refine FreeMonoid.inductionOn' u ?_ ?_
  · simp
  · intro b u ihu
    rw [map_mul, map_mul, FreeMonoid.map_of]
    refine Commute.mul_left ?_ ihu
    clear ihu
    refine FreeMonoid.inductionOn' v ?_ ?_
    · simp
    · intro e v ihv
      rw [map_mul, map_mul, FreeMonoid.map_of]
      exact Commute.mul_right (h b e) ihv

end TraceModel

/-! ### The non-commutative model: the spacelike trace monoid -/

/-- The defining relation of the spacelike trace monoid: `xy ~ yx` for spacelike `x`, `y`. -/
def traceRel (M : CausalGlobHyp) (u v : FreeMonoid M.carrier) : Prop :=
  ∃ x y, M.Sep x y ∧ u = FreeMonoid.of x * FreeMonoid.of y ∧ v = FreeMonoid.of y * FreeMonoid.of x

/-- The monoid congruence generated by `traceRel`. -/
def traceCon (M : CausalGlobHyp) : Con (FreeMonoid M.carrier) := conGen (traceRel M)

/-- **The spacelike trace monoid of `M`**: words in the points of `M`, modulo commuting
adjacent spacelike-separated letters (a Cartier-Foata partially commutative monoid). -/
abbrev TraceAlg (M : CausalGlobHyp) : Type := (traceCon M).Quotient

theorem traceCon_of_rel (M : CausalGlobHyp) {u v : FreeMonoid M.carrier}
    (h : traceRel M u v) : traceCon M u v :=
  Con.conGen_le.1 le_rfl u v h

/-- Generators at spacelike-separated points commute in the trace monoid. -/
theorem trace_gen_commute (M : CausalGlobHyp) {x y : M.carrier} (h : M.Sep x y) :
    Commute ((traceCon M).mk' (FreeMonoid.of x)) ((traceCon M).mk' (FreeMonoid.of y)) := by
  change (traceCon M).mk' (FreeMonoid.of x) * (traceCon M).mk' (FreeMonoid.of y)
      = (traceCon M).mk' (FreeMonoid.of y) * (traceCon M).mk' (FreeMonoid.of x)
  rw [← map_mul, ← map_mul]
  exact (Con.eq _).2 (traceCon_of_rel M ⟨x, y, h, rfl, rfl⟩)

theorem traceCon_le_ker {M N : CausalGlobHyp} (f : CausalEmbedding M N) :
    traceCon M ≤ Con.ker ((traceCon N).mk'.comp (FreeMonoid.map f.map)) := by
  refine Con.conGen_le.2 ?_
  rintro u v ⟨x, y, h, rfl, rfl⟩
  refine (Con.ker_rel _).2 ?_
  simp only [MonoidHom.comp_apply, map_mul, FreeMonoid.map_of]
  exact (trace_gen_commute N (f.sep_map h)).eq

/-- Pushforward of traces along a causal embedding: relabel letters by the embedding. Well
defined because causal embeddings carry spacelike pairs to spacelike pairs. -/
def tracePush {M N : CausalGlobHyp} (f : CausalEmbedding M N) : TraceAlg M →* TraceAlg N :=
  (traceCon M).lift ((traceCon N).mk'.comp (FreeMonoid.map f.map)) (traceCon_le_ker f)

theorem tracePush_coe {M N : CausalGlobHyp} (f : CausalEmbedding M N)
    (w : FreeMonoid M.carrier) :
    tracePush f (w : TraceAlg M) = (traceCon N).mk' (FreeMonoid.map f.map w) :=
  Con.lift_coe _ w

theorem tracePush_mk' {M N : CausalGlobHyp} (f : CausalEmbedding M N)
    (w : FreeMonoid M.carrier) :
    tracePush f ((traceCon M).mk' w) = (traceCon N).mk' (FreeMonoid.map f.map w) :=
  Con.lift_coe _ w

theorem tracePush_id (M : CausalGlobHyp) (a : TraceAlg M) :
    tracePush (CausalEmbedding.id M) a = a := by
  refine Con.induction_on a (fun w => ?_)
  rw [tracePush_coe]
  exact congrArg (traceCon M).mk' (TraceModel.map_id_apply w)

theorem tracePush_comp {M N P : CausalGlobHyp} (f : CausalEmbedding N P)
    (g : CausalEmbedding M N) (a : TraceAlg M) :
    tracePush (CausalEmbedding.comp f g) a = tracePush f (tracePush g a) := by
  refine Con.induction_on a (fun w => ?_)
  rw [tracePush_coe, tracePush_coe]
  change _ = tracePush f ((FreeMonoid.map g.map w : FreeMonoid N.carrier) : TraceAlg N)
  rw [tracePush_coe]
  exact congrArg (traceCon P).mk' (TraceModel.map_comp_apply f.map g.map w)

/-- **Einstein causality holds in the trace model**: words pushed along embeddings with
causally separated images commute letter by letter. -/
theorem trace_causality (M₁ M₂ N : CausalGlobHyp) (f₁ : CausalEmbedding M₁ N)
    (f₂ : CausalEmbedding M₂ N) (h : N.SepRegions (Set.range f₁.map) (Set.range f₂.map))
    (a₁ : TraceAlg M₁) (a₂ : TraceAlg M₂) : Commute (tracePush f₁ a₁) (tracePush f₂ a₂) := by
  refine Con.induction_on a₁ (fun w₁ => Con.induction_on a₂ (fun w₂ => ?_))
  rw [tracePush_coe, tracePush_coe]
  exact TraceModel.commute_map_words (traceCon N) f₁.map f₂.map
    (fun b e => trace_gen_commute N (h _ ⟨b, rfl⟩ _ ⟨e, rfl⟩)) w₁ w₂

/-- **The spacelike trace monoid model of `LocCovMonoidQFT`.** Each causally ordered
spacetime gets the free monoid on its points modulo commutation of spacelike-separated
letters; causal embeddings act by relabelling. It is the universal monoid-valued model in
which exactly the commutations Einstein causality demands are imposed, and no others.

What this is not: a physical QFT. It has no linear or C*-structure, no state, no field
equation. It inherits two placeholder axioms (`CausallyConvexM.placeholder`,
`PreservesOrientationM.placeholder`) through the `LocMorphism` default fields. -/
def traceQFT : LocCovMonoidQFT where
  algebra := TraceAlg
  push := fun f => tracePush f
  push_id := tracePush_id
  push_comp := tracePush_comp
  einsteinCausality := trace_causality

/-- The class `LocCovMonoidQFT` is inhabited by the non-degenerate `traceQFT`. -/
theorem locCovMonoidQFT_nonempty : Nonempty LocCovMonoidQFT :=
  ⟨traceQFT⟩

/-! ### Witnesses for the separating checks -/

namespace TraceModel

/-- The origin. -/
def ptA : MinkowskiSpace := 0

/-- The event one time unit after the origin, at the same place. -/
def ptB : MinkowskiSpace := ![1, 0, 0, 0]

theorem ptA_precedes_ptB : MinkowskiPrecedes ptA ptB := by
  refine ⟨by simp [ptA, ptB], ?_⟩
  rw [lorentzInner_apply]
  norm_num [ptA, ptB, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]

theorem ptB_ne_ptA : ptB ≠ ptA := by
  intro h
  have := congrFun h 0
  simp [ptA, ptB] at this

open Classical in
/-- Detector letters: `ptA ↦ true`, `ptB ↦ false`, every other point erased. -/
noncomputable def detGen (z : MinkowskiSpace) : FreeMonoid Bool :=
  if z = ptA then FreeMonoid.of true else if z = ptB then FreeMonoid.of false else 1

theorem detGen_commute {x y : MinkowskiSpace} (h : mink.Sep x y) :
    Commute (detGen x) (detGen y) := by
  have hAB : ¬ mink.Sep ptA ptB := fun hs => hs.1 ptA_precedes_ptB
  have hBA : ¬ mink.Sep ptB ptA := fun hs => hs.2 ptA_precedes_ptB
  by_cases hx : x = ptA
  · subst hx
    by_cases hy : y = ptA
    · subst hy; exact Commute.refl _
    · by_cases hy' : y = ptB
      · subst hy'; exact absurd h hAB
      · simp [detGen, hy, hy']
  · by_cases hx' : x = ptB
    · subst hx'
      by_cases hy : y = ptA
      · subst hy; exact absurd h hBA
      · by_cases hy' : y = ptB
        · subst hy'; exact Commute.refl _
        · simp [detGen, hy, hy']
    · simp [detGen, hx, hx']

/-- The detector on words. -/
noncomputable def detect : FreeMonoid MinkowskiSpace →* FreeMonoid Bool :=
  FreeMonoid.lift detGen

theorem traceCon_mink_le_ker : traceCon mink ≤ Con.ker detect := by
  refine Con.conGen_le.2 ?_
  rintro u v ⟨x, y, h, rfl, rfl⟩
  refine (Con.ker_rel _).2 ?_
  simp only [detect]
  exact (detGen_commute h).eq

/-- The detector descends to the trace monoid of Minkowski space, because the only pair it
can tell apart, `ptA` and `ptB`, is timelike. -/
noncomputable def detectQ : TraceAlg mink →* FreeMonoid Bool :=
  (traceCon mink).lift detect traceCon_mink_le_ker

/-- The old `IsCauchyMorphism` holds for the embedding of the one-point region `{ptA}`: under
the skeleton's placeholders it reduces to a nonempty image. -/
theorem old_cauchy_holds_for_point :
    IsCauchyMorphism (minkowskiRegion {ptA}) minkowskiGlobHyp (minkowskiRegionEmbed {ptA}) :=
  ⟨HasCauchySurfaceP.placeholder _ _, HasCauchySurfaceP.placeholder _ _,
    CausallyConvexM.placeholder _, ⟨ptA, ⟨ptA, Set.mem_singleton ptA⟩, rfl⟩⟩

open Classical in
/-- Counter letters: `ptB ↦ true`, every other point erased. -/
noncomputable def countGen (z : MinkowskiSpace) : FreeMonoid Bool :=
  if z = ptB then FreeMonoid.of true else 1

/-- The `ptB`-counter on words. -/
noncomputable def countB : FreeMonoid MinkowskiSpace →* FreeMonoid Bool :=
  FreeMonoid.lift countGen

theorem countGen_commute (x y : MinkowskiSpace) : Commute (countGen x) (countGen y) := by
  by_cases hx : x = ptB
  · by_cases hy : y = ptB
    · rw [hx, hy]
    · simp [countGen, hy]
  · simp [countGen, hx]

theorem traceCon_mink_le_ker_countB : traceCon mink ≤ Con.ker countB := by
  refine Con.conGen_le.2 ?_
  rintro u v ⟨x, y, -, rfl, rfl⟩
  refine (Con.ker_rel _).2 ?_
  simp only [countB]
  exact (countGen_commute x y).eq

/-- The `ptB`-counter on the trace monoid of Minkowski space. -/
noncomputable def countBQ : TraceAlg mink →* FreeMonoid Bool :=
  (traceCon mink).lift countB traceCon_mink_le_ker_countB

theorem countB_map_val (u : FreeMonoid ↥({ptA} : Set MinkowskiSpace)) :
    countB (FreeMonoid.map Subtype.val u) = 1 := by
  refine FreeMonoid.inductionOn' u ?_ ?_
  · simp
  · rintro ⟨b, hb⟩ u ih
    rw [map_mul, map_mul, ih, FreeMonoid.map_of]
    rw [Set.mem_singleton_iff] at hb
    subst hb
    simp [countB, countGen, ptB_ne_ptA.symm]

/-- Everything pushed in from the region `{ptA}` has `ptB`-count zero. -/
theorem countBQ_push_ptA (w : TraceAlg (region {ptA})) :
    countBQ (tracePush (regionEmbed {ptA}) w) = 1 := by
  refine Con.induction_on w (fun u => ?_)
  rw [tracePush_coe]
  exact countB_map_val u

end TraceModel

open TraceModel (ptA ptB)

/-! ### Separating checks in the trace model -/

/-- **Non-vacuity: the global Minkowski algebra of `traceQFT` is not commutative.** The
generators of the timelike-related events `ptA = 0` and `ptB = (1,0,0,0)` do not commute.
This is what the s920 skeptic-2 probe showed impossible under the old degenerate time-slice
(every model had a commutative `A(Minkowski)`): the classical collapse does not happen here. -/
theorem trace_mink_timelike_noncomm :
    ¬ Commute ((traceCon mink).mk' (FreeMonoid.of ptA))
      ((traceCon mink).mk' (FreeMonoid.of ptB)) := by
  intro hc
  have h := congrArg TraceModel.detectQ hc.eq
  simp only [map_mul] at h
  have e1 : TraceModel.detectQ ((traceCon mink).mk' (FreeMonoid.of ptA))
      = FreeMonoid.of true := by
    have : TraceModel.detectQ ((traceCon mink).mk' (FreeMonoid.of ptA))
        = TraceModel.detect (FreeMonoid.of ptA) :=
      Con.lift_coe _ _
    rw [this]
    simp [TraceModel.detect, TraceModel.detGen]
  have e2 : TraceModel.detectQ ((traceCon mink).mk' (FreeMonoid.of ptB))
      = FreeMonoid.of false := by
    have : TraceModel.detectQ ((traceCon mink).mk' (FreeMonoid.of ptB))
        = TraceModel.detect (FreeMonoid.of ptB) :=
      Con.lift_coe _ _
    rw [this]
    simp [TraceModel.detect, TraceModel.detGen, TraceModel.ptB_ne_ptA]
  rw [e1, e2] at h
  exact absurd (congrArg FreeMonoid.toList h) (by decide)

/-- **The corrected causality axiom is strictly weaker than the range-keyed one.** The
one-point regions `{ptA}` and `{ptB}` have disjoint embedded ranges, which is exactly the
old `LCQFT.SpacelikeSeparated` hypothesis (and the range-keyed field the LCQFT.lean TODO
proposes), yet their embedded generators do not commute in `traceQFT`. -/
theorem trace_refutes_range_keyed :
    Disjoint (Set.range (regionEmbed {ptA}).map) (Set.range (regionEmbed {ptB}).map) ∧
    ¬ Commute (traceQFT.push (regionEmbed {ptA})
                ((traceCon (region {ptA})).mk' (FreeMonoid.of ⟨ptA, Set.mem_singleton ptA⟩)))
              (traceQFT.push (regionEmbed {ptB})
                ((traceCon (region {ptB})).mk' (FreeMonoid.of ⟨ptB, Set.mem_singleton ptB⟩))) := by
  refine ⟨?_, ?_⟩
  · rw [Set.disjoint_left]
    rintro _ ⟨⟨a, ha⟩, rfl⟩ ⟨⟨b, hb⟩, hab⟩
    have hba : b = a := hab
    rw [Set.mem_singleton_iff] at ha hb
    exact TraceModel.ptB_ne_ptA (hb.symm.trans (hba.trans ha))
  · change ¬ Commute (tracePush (regionEmbed {ptA}) _) (tracePush (regionEmbed {ptB}) _)
    rw [tracePush_mk', tracePush_mk']
    exact trace_mink_timelike_noncomm

/-- **The range-keyed causality field is false in `traceQFT`.** Stated as the field itself:
"observables pushed along embeddings with disjoint ranges commute" fails in a model of
`LocCovMonoidQFT`. So keying causality on range disjointness (the TODO in
`LocCovQFTTheory.einsteinCausality`) would exclude this model; the corrected field keys on
causal separation instead. -/
theorem trace_refutes_range_keyed_field :
    ¬ (∀ (M₁ M₂ N : CausalGlobHyp) (f₁ : CausalEmbedding M₁ N) (f₂ : CausalEmbedding M₂ N),
        Disjoint (Set.range f₁.map) (Set.range f₂.map) →
        ∀ (a₁ : traceQFT.algebra M₁) (a₂ : traceQFT.algebra M₂),
          Commute (traceQFT.push f₁ a₁) (traceQFT.push f₂ a₂)) := fun hall =>
  trace_refutes_range_keyed.2 (hall _ _ _ _ _ trace_refutes_range_keyed.1 _ _)

/-! ### Mutant control: the free-monoid functor -/

/-- **The mutant**: free monoids on points, pushed by relabelling. It satisfies every field
of `LocCovMonoidFunctor` and has no causality field. -/
def freeFunctor : LocCovMonoidFunctor where
  algebra := fun M => FreeMonoid M.carrier
  push := fun f => FreeMonoid.map f.map
  push_id := fun _ a => TraceModel.map_id_apply a
  push_comp := fun f g a => TraceModel.map_comp_apply f.map g.map a

/-- **Mutant control: without Einstein causality the locality clause fails.** In
`freeFunctor` the generators of the spacelike-separated one-point regions `{0}` and
`{(0,1,0,0)}` do not commute. So clause (ii) of the wall is carried by the
`einsteinCausality` field, not by functoriality. -/
theorem freeFunctor_fails_locality :
    ¬ (∀ (O₁ O₂ : Set MinkowskiSpace), PhysProof.SpacelikeSeparatedRegions O₁ O₂ →
        ∀ (x₁ : freeFunctor.algebra (region O₁)) (x₂ : freeFunctor.algebra (region O₂)),
          Commute (freeFunctor.push (regionEmbed O₁) x₁)
            (freeFunctor.push (regionEmbed O₂) x₂)) := by
  intro hall
  have hsep : PhysProof.SpacelikeSeparatedRegions ({0} : Set MinkowskiSpace) {![0, 1, 0, 0]} := by
    intro x hx y hy
    rw [Set.mem_singleton_iff] at hx hy
    subst hx; subst hy
    exact spacelikeSeparated_spatial_displacement
  have := (hall _ _ hsep (FreeMonoid.of ⟨0, rfl⟩) (FreeMonoid.of ⟨![0, 1, 0, 0], rfl⟩)).eq
  change FreeMonoid.of (0 : MinkowskiSpace) * FreeMonoid.of (![0, 1, 0, 0] : MinkowskiSpace)
    = FreeMonoid.of (![0, 1, 0, 0] : MinkowskiSpace) * FreeMonoid.of (0 : MinkowskiSpace) at this
  have h2 := congrArg FreeMonoid.toList this
  simp only [FreeMonoid.toList_mul, FreeMonoid.toList_of, List.singleton_append,
    List.cons.injEq] at h2
  have h3 := congrFun h2.1 1
  simp at h3

/-! ### No U46-009 collapse -/

/-- **Local algebras do not exhaust the global one.** The old `IsCauchyMorphism` holds for
the embedding of the one-point region `{ptA}`, yet in `traceQFT` its push is not surjective:
the generator of `ptB` is not in its image (it has `ptB`-count one, everything from `{ptA}`
has count zero). So there is no U46-009 collapse to a constant net, and adding the existing
`timeSlice` field to `LocCovMonoidQFT` would exclude `traceQFT`. -/
theorem trace_local_not_surjective :
    IsCauchyMorphism (minkowskiRegion {ptA}) minkowskiGlobHyp (minkowskiRegionEmbed {ptA}) ∧
    ¬ Function.Surjective (traceQFT.push (regionEmbed {ptA})) := by
  refine ⟨TraceModel.old_cauchy_holds_for_point, ?_⟩
  intro hs
  obtain ⟨w, hw⟩ := hs ((traceCon mink).mk' (FreeMonoid.of ptB))
  have h := congrArg TraceModel.countBQ hw
  have h1 : TraceModel.countBQ (traceQFT.push (regionEmbed {ptA}) w) = 1 :=
    TraceModel.countBQ_push_ptA w
  have e : TraceModel.countBQ ((traceCon mink).mk' (FreeMonoid.of ptB)) = FreeMonoid.of true := by
    have : TraceModel.countBQ ((traceCon mink).mk' (FreeMonoid.of ptB))
        = TraceModel.countB (FreeMonoid.of ptB) :=
      Con.lift_coe _ _
    rw [this]
    simp [TraceModel.countB, TraceModel.countGen]
  rw [h1, e] at h
  exact absurd (congrArg FreeMonoid.toList h) (by decide)

/-! ### Shape (c) consumes shape (a) -/

/-- Any spacetime carrying the s799 optional mixin `CausalOrderOn` is a causal object. -/
def CausalGlobHyp.ofMixin (M : GlobHypSpacetime.{0}) [c : CausalOrderOn M] : CausalGlobHyp :=
  ⟨M, c.order⟩

/-- **The Minkowski object is the mixin-derived one, by `rfl`.** The new bundling structure
(shape (c)) consumes Mischa's approved optional mixin (shape (a), prop-2026-08-05-005)
without a bridging lemma; no consumer of the mixin is affected. -/
theorem mink_eq_ofMixin : mink = CausalGlobHyp.ofMixin minkowskiGlobHyp :=
  rfl

/-- Every Minkowski region object is the mixin-derived one, by `rfl`. -/
theorem region_eq_ofMixin (O : Set MinkowskiSpace) :
    region O = CausalGlobHyp.ofMixin (minkowskiRegion O) :=
  rfl

/-! ### Boundary guard: the domain category is causal, not isometric -/

/-- **Dilations are causal symmetries.** `x ↦ 2 • x` preserves and reflects
`MinkowskiPrecedes` (with inverse `x ↦ (1/2) • x`). So the covariance clause of the wall
quantifies over a group that contains dilations as well as Poincare transformations: it is
transport over the causal category, not over BFV's category of isometric embeddings. -/
theorem isCausalSymmetry_dilation :
    IsCausalSymmetry (fun x : MinkowskiSpace => (2 : ℝ) • x) := by
  refine ⟨fun x y h => ?_, ⟨fun x => (1 / 2 : ℝ) • x, fun x y h => ?_, ?_, ?_⟩⟩
  · obtain ⟨h0, h1⟩ := h
    refine ⟨?_, ?_⟩
    · simp only [Pi.smul_apply, smul_eq_mul]; linarith
    · rw [lorentzInner_apply] at h1 ⊢
      simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at h1 ⊢
      nlinarith [h1]
  · obtain ⟨h0, h1⟩ := h
    refine ⟨?_, ?_⟩
    · simp only [Pi.smul_apply, smul_eq_mul]; linarith
    · rw [lorentzInner_apply] at h1 ⊢
      simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at h1 ⊢
      nlinarith [h1]
  · intro x; simp [smul_smul]
  · intro x; simp [smul_smul]

/-- ... and the dilation is not an isometry: it scales the interval of `ptA`, `ptB` by 4. -/
theorem dilation_not_isometric :
    lorentzInner ((2 : ℝ) • ptB - (2 : ℝ) • ptA) ((2 : ℝ) • ptB - (2 : ℝ) • ptA)
      ≠ lorentzInner (ptB - ptA) (ptB - ptA) := by
  rw [lorentzInner_apply, lorentzInner_apply]
  norm_num [ptA, ptB]

-- Inline sanity checks (Core Principle 6).
#check @haagKastler_is_lcqft_on_minkowski_local
#check @haagKastler_is_lcqft_on_minkowski_local_hkLocality
#check (traceQFT : LocCovMonoidQFT)
#check (LocCovMonoidQFT : Type 1)

/-- The wall instantiated on `traceQFT` and the spatially displaced pair `{0}`,
`{(0,1,0,0)}`: the generators of the two regions commute in the global trace monoid. -/
example : Commute
    (traceQFT.push (regionEmbed {0})
      ((traceCon (region {0})).mk' (FreeMonoid.of ⟨0, rfl⟩)))
    (traceQFT.push (regionEmbed {![0, 1, 0, 0]})
      ((traceCon (region {![0, 1, 0, 0]})).mk' (FreeMonoid.of ⟨![0, 1, 0, 0], rfl⟩))) := by
  refine (haagKastler_is_lcqft_on_minkowski_local traceQFT).2.2.2.1 _ _ ?_ _ _
  intro x hx y hy
  rw [Set.mem_singleton_iff] at hx hy
  subst hx; subst hy
  exact spacelikeSeparated_spatial_displacement

/-- The Haag-Kastler-shaped corollary on the standard double cones (`a = 1`). -/
example (x₁ : traceQFT.algebra (region (rightDoubleCone 1)))
    (x₂ : traceQFT.algebra (region (leftDoubleCone 1))) :
    Commute (traceQFT.push (regionEmbed (rightDoubleCone 1)) x₁)
      (traceQFT.push (regionEmbed (leftDoubleCone 1)) x₂) :=
  (haagKastler_is_lcqft_on_minkowski_local traceQFT).2.2.2.1 _ _
    (rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions one_pos).2.2 x₁ x₂

/-- The covariance clause includes dilation transport, instantiated. -/
example (A : LocCovMonoidQFT) (O : Set MinkowskiSpace) (x : A.algebra (region O)) :
    A.push (regionEmbed ((fun x : MinkowskiSpace => (2 : ℝ) • x) '' O))
        (A.push (symOnRegion isCausalSymmetry_dilation O) x)
      = A.push (symMorph isCausalSymmetry_dilation) (A.push (regionEmbed O) x) :=
  (haagKastler_is_lcqft_on_minkowski_local A).2.2.2.2 _ isCausalSymmetry_dilation O x

/-- The degenerate one-element model also inhabits the class. Inhabitation alone is
therefore no evidence of content; the evidence is `trace_mink_timelike_noncomm` and
`freeFunctor_fails_locality`. -/
example : LocCovMonoidQFT where
  algebra := fun _ => Unit
  push := fun _ => 1
  push_id := fun _ _ => rfl
  push_comp := fun _ _ _ => rfl
  einsteinCausality := fun _ _ _ _ _ _ _ _ => Commute.all _ _

end PhysProof.LCQFT

-- ============================================================
-- Mechanical-honesty guards. Grades measured by `collectAxioms` (build receipt).
--
-- * Pure kernel (Lean's three standard axioms only): the order-reflection lemma, the
--   trace-monoid combinatorics, Einstein causality of the trace model, and the dilation
--   boundary guards.
assert_pure_kernel PhysProof.LCQFT.CausalEmbedding.sep_map
assert_pure_kernel PhysProof.LCQFT.TraceModel.map_id_apply
assert_pure_kernel PhysProof.LCQFT.TraceModel.map_comp_apply
assert_pure_kernel PhysProof.LCQFT.TraceModel.commute_map_words
assert_pure_kernel PhysProof.LCQFT.traceCon_of_rel
assert_pure_kernel PhysProof.LCQFT.trace_gen_commute
assert_pure_kernel PhysProof.LCQFT.traceCon_le_ker
assert_pure_kernel PhysProof.LCQFT.tracePush_coe
assert_pure_kernel PhysProof.LCQFT.tracePush_mk'
assert_pure_kernel PhysProof.LCQFT.trace_causality
assert_pure_kernel PhysProof.LCQFT.TraceModel.ptA_precedes_ptB
assert_pure_kernel PhysProof.LCQFT.TraceModel.ptB_ne_ptA
assert_pure_kernel PhysProof.LCQFT.TraceModel.countGen_commute
assert_pure_kernel PhysProof.LCQFT.TraceModel.countB_map_val
assert_pure_kernel PhysProof.LCQFT.isCausalSymmetry_dilation
assert_pure_kernel PhysProof.LCQFT.dilation_not_isometric
--
-- * NOT pure kernel, and honestly so: these inherit the LCQFT skeleton's placeholder axioms
--   (IsGloballyHyperbolicP, HasCauchySurfaceP, CausallyConvexM, PreservesOrientationM —
--   LCQFT.lean's pre-existing debt, some subset per declaration) through the
--   GlobHypSpacetime / LocMorphism default fields. None contains an admitted gap.
assert_no_sorry PhysProof.LCQFT.CausalGlobHyp.mink_sepRegions_iff
assert_no_sorry PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local
assert_no_sorry PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local_hkLocality
assert_no_sorry PhysProof.LCQFT.locCovMonoidFunctor_isotony_covariance
assert_no_sorry PhysProof.LCQFT.tracePush_id
assert_no_sorry PhysProof.LCQFT.tracePush_comp
assert_no_sorry PhysProof.LCQFT.traceQFT
assert_no_sorry PhysProof.LCQFT.locCovMonoidQFT_nonempty
assert_no_sorry PhysProof.LCQFT.TraceModel.detGen_commute
assert_no_sorry PhysProof.LCQFT.TraceModel.traceCon_mink_le_ker
assert_no_sorry PhysProof.LCQFT.TraceModel.old_cauchy_holds_for_point
assert_no_sorry PhysProof.LCQFT.TraceModel.traceCon_mink_le_ker_countB
assert_no_sorry PhysProof.LCQFT.TraceModel.countBQ_push_ptA
assert_no_sorry PhysProof.LCQFT.trace_mink_timelike_noncomm
assert_no_sorry PhysProof.LCQFT.trace_refutes_range_keyed
assert_no_sorry PhysProof.LCQFT.trace_refutes_range_keyed_field
assert_no_sorry PhysProof.LCQFT.freeFunctor
assert_no_sorry PhysProof.LCQFT.freeFunctor_fails_locality
assert_no_sorry PhysProof.LCQFT.trace_local_not_surjective
assert_no_sorry PhysProof.LCQFT.mink_eq_ofMixin
assert_no_sorry PhysProof.LCQFT.region_eq_ofMixin
-- ============================================================
