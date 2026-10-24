/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: causal_mixin
label: Causal order attached — the optional mixin
phase: 6
difficulty: medium
blocks: lcqft
blockedBy: causal_structure, minkowski_causal
desc: The attachment decision of prop-2026-08-05-005, executed in the optional-mixin shape. A GlobHypSpacetime MAY carry a causal order (CausalOrderOn); no existing consumer sees it unless it opts in. Minkowski space is wired through so its causal order IS MinkowskiPrecedes by rfl, and the honest Haag-Kastler recovery clauses — isotony as law, locality at separation grade, covariance over causal symmetries — become stated AND proved over the canonical region net.
relevance: Sessions 791-794 built the whole road — the s791 finding that Haag-Kastler locality was unstateable at the LCQFT layer, the HasCausalOrder interface (s792), the Minkowski instance (s793), Poincare covariance of the causal order (s794) — and stopped at the one level-2 decision: attaching the interface to GlobHypSpacetime, a structure with live consumers. This module is that attachment, in the one shape that cannot break a consumer. The payoff is haagKastler_is_lcqft_on_minkowski_causal, the restated companion of a sorry that had survived 28 attempts because its honest form could not previously be written.
ref: PhysProof/Physics/QFT/Axioms/CausalStructure.lean, PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean, PhysProof/Physics/QFT/Axioms/LCQFT.lean
links:
  - Brunetti, Fredenhagen & Verch, The generally covariant locality principle, CMP 237 (2003) | https://doi.org/10.1007/s00220-003-0815-7 | paper
  - Haag, Local Quantum Physics, Ch. III | https://doi.org/10.1007/978-3-642-61458-3 | textbook
integrity: 100
findings: 0
contagion: 0
---
# Causal mixin

The optional causal-order attachment on `GlobHypSpacetime`, and the
Haag-Kastler recovery clauses it makes stateable.
-/

/- NARRATIVE
prop-2026-08-05-005 costed three shapes for attaching `HasCausalOrder` to
`GlobHypSpacetime`: (a) an optional mixin, (b) a required field, (c) a new bundling
structure. This module executes (a), the recorded lean of sessions 792-794, because it is
the only shape that cannot break a live consumer: `CausalOrderOn M` is a typeclass a
spacetime may carry, and every existing construction site compiles unchanged because none
of them mentions it.

The wiring is the point. `minkowskiGlobHyp` packages flat spacetime as a
`GlobHypSpacetime`, and its mixin instance is the session-793 `HasCausalOrder` instance,
so on the Minkowski-typed spacetime the causal order IS `MinkowskiPrecedes` — by `rfl`,
not by a bridging lemma. Every region `O` of Minkowski space then becomes its own
spacetime skeleton with the restricted order (a causal order restricts to any subtype),
and the canonical net `O ↦ A.algebra (minkowskiRegion O)` is the local-algebra assignment
the Haag-Kastler recovery was always supposed to be about.

Over that canonical net, the three clauses session 791 found missing become theorems:
isotony holds as a LAW (identity and composition, from functoriality pushed along
region inclusions — not the arbitrary family of maps the old Σ-type admitted); locality
holds at separation grade (causally spacelike-separated regions — the REAL relation, via
the mixin — have disjoint embedded ranges, which is the hypothesis `einsteinCausality`
keys on); and covariance holds over `IsCausalSymmetry`, the two-sided form whose one-sided
halves are exactly the session-794 invariance theorems. What this module does NOT claim:
the commuting-subalgebras conclusion of HK locality, which needs a multiplication that
`A.algebra` does not carry. That is the one statement-blocker left on
`haagKastler_is_lcqft_on_minkowski_unconditional`, whose sorry stays open and now says so.
-/

/- PLAIN
The project had built a perfectly good notion of "which events can influence which" —
proved its laws, proved that flat spacetime satisfies them — but the general-relativity
layer that needed it had no socket to plug it into. This module adds the socket, as an
*optional* one: a spacetime may declare "I carry a causal order", and every piece of code
written before the socket existed keeps working because nothing forces the declaration.

Flat spacetime makes the declaration, and the plug fits exactly: asking "can this event
reach that one?" on the declared spacetime is literally the flat-space light-cone answer,
with no translation layer in between. With the socket filled, three sentences that could
not previously be written — smaller regions embed consistently into larger ones, regions
that cannot signal each other stay disjoint, and symmetries of the causal order carry the
whole assignment along — are now written and proved. The one sentence still missing is
"observables in independent regions commute", because the observables do not yet know how
to multiply.
confidence: 88
breaks: The socket metaphor suggests the causal order is extra hardware; formally it is a
typeclass instance, and "the plug fits exactly" is a definitional equality, not a checked
adapter. The proved "covariance" is transport of the assignment along causal symmetries —
strictly less than the Poincare-group representation theory the full HK axiom asks for,
and the commutation clause is absent, not merely weak.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <ellipse cx="30" cy="26" rx="20" ry="12" stroke="var(--text2)"/>
  <rect x="44" y="22" width="8" height="8" rx="1.5" stroke="var(--text2)"/>
  <circle cx="66" cy="26" r="7" stroke="var(--green)"/>
  <line x1="62" y1="26" x2="70" y2="26" stroke="var(--green)"/>
  <polyline points="67,23 70,26 67,29" stroke="var(--green)"/>
  <line x1="53" y1="26" x2="58" y2="26" stroke="var(--green)" stroke-dasharray="2 2"/>
  <line x1="14" y1="66" x2="30" y2="48" stroke="var(--text2)"/>
  <line x1="46" y1="66" x2="30" y2="48" stroke="var(--text2)"/>
  <circle cx="30" cy="48" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="14" cy="66" r="3" stroke="var(--green)"/>
  <circle cx="46" cy="66" r="3" stroke="var(--green)"/>
  <circle cx="64" cy="60" r="3.2" fill="var(--red)" stroke="var(--red)"/>
  <path d="M52 60 h6" stroke="var(--red)" stroke-dasharray="3 3"/>
</svg>
-/

/- REFERENCES
PAPER: Brunetti, R., Fredenhagen, K. & Verch, R., "The generally covariant locality principle", CMP 237 (2003) 31-68
  doi: 10.1007/s00220-003-0815-7
  "Def 2.1 spacelike separation and Axiom 3 Einstein causality — the clauses this attachment makes stateable"

TEXTBOOK: Haag, R., "Local Quantum Physics: Fields, Particles, Algebras", 2nd ed. (Springer, 1996)
  url: https://doi.org/10.1007/978-3-642-61458-3
  "Ch. III — the Haag-Kastler net whose recovery clauses the canonical region net states"

REFERENCE: PhysProof/Physics/QFT/Axioms/CausalStructure.lean
  "The HasCausalOrder interface (s792) this module attaches"

REFERENCE: PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean
  "The Minkowski instance (s793) and causal-order covariance (s794) wired through the mixin"
-/

import PhysProof.Physics.QFT.Axioms.LCQFT
import PhysProof.Physics.QFT.Axioms.MinkowskiCausal
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

/-! ### A causal order restricts to any sub-region

Needed so that a region of a causally ordered spacetime is itself a causally
ordered spacetime — the shape the canonical Haag-Kastler net quantifies over. -/

/-- A causal order restricts to any subtype: signals between points of a sub-region
are in particular signals in the ambient spacetime, and the laws are inherited. -/
instance HasCausalOrder.instSubtype {α : Type*} [HasCausalOrder α] (p : α → Prop) :
    HasCausalOrder (Subtype p) where
  causallyPrecedes x y := causallyPrecedes x.val y.val
  refl x := HasCausalOrder.refl x.val
  trans := fun hxy hyz => HasCausalOrder.trans hxy hyz

/-- The restricted order is the ambient order on values — definitional, recorded so
arguments can move between the two levels without unfolding instances by hand. -/
@[simp] theorem causallyPrecedes_subtype_iff {α : Type*} [HasCausalOrder α]
    {p : α → Prop} (x y : Subtype p) :
    causallyPrecedes x y ↔ causallyPrecedes x.val y.val :=
  Iff.rfl

/-! ### Causal symmetries of Minkowski space

The two-sided form covariance needs. Session 794 proved the one-sided halves —
orthochronous Lorentz maps and translations preserve `MinkowskiPrecedes` — and the sharp
counterexample (time reversal) showing preservation of the *form* is not enough. A
covariance statement about *separation* needs reflection as well as preservation, which
is exactly "the inverse is also a causal map". -/

/-- **A causal symmetry of Minkowski space**: a map that preserves the causal relation
and has a two-sided inverse that preserves it too. Orthochronous Lorentz maps with
orthochronous Lorentz inverses, and all translations, are causal symmetries (theorems
below); time reversal is not (s794's counterexample kills `map_precedes`). -/
structure IsCausalSymmetry (g : MinkowskiSpace → MinkowskiSpace) : Prop where
  /-- `g` carries causal pairs to causal pairs. -/
  map_precedes : ∀ x y, MinkowskiPrecedes x y → MinkowskiPrecedes (g x) (g y)
  /-- `g` has a two-sided inverse that also carries causal pairs to causal pairs. -/
  exists_inverse : ∃ g' : MinkowskiSpace → MinkowskiSpace,
    (∀ x y, MinkowskiPrecedes x y → MinkowskiPrecedes (g' x) (g' y)) ∧
    Function.LeftInverse g' g ∧ Function.RightInverse g' g

/-- A causal symmetry is injective — from the left inverse. This is what lets one act
on regions as a `LocMorphism`, whose embeddings must be injective. -/
theorem IsCausalSymmetry.injective {g : MinkowskiSpace → MinkowskiSpace}
    (hg : IsCausalSymmetry g) : Function.Injective g := by
  obtain ⟨g', -, hli, -⟩ := hg.exists_inverse
  exact hli.injective

/-- **Causal symmetries reflect the causal order.** If `g x` can signal `g y`, then `x`
can signal `y` — via the causal inverse. This is the direction preservation alone cannot
give, and the one spacelike-separation transport actually uses. -/
theorem IsCausalSymmetry.reflect {g : MinkowskiSpace → MinkowskiSpace}
    (hg : IsCausalSymmetry g) {x y : MinkowskiSpace}
    (h : MinkowskiPrecedes (g x) (g y)) : MinkowskiPrecedes x y := by
  obtain ⟨g', hg', hli, -⟩ := hg.exists_inverse
  have hxy := hg' _ _ h
  rwa [hli x, hli y] at hxy

/-- The identity is a causal symmetry — the non-vacuity witness for the class. -/
theorem isCausalSymmetry_id : IsCausalSymmetry (id : MinkowskiSpace → MinkowskiSpace) :=
  ⟨fun _ _ h => h, ⟨id, fun _ _ h => h, fun _ => rfl, fun _ => rfl⟩⟩

/-- **Orthochronous Lorentz maps with orthochronous Lorentz inverses are causal
symmetries.** Both directions are session 794's `minkowskiPrecedes_lorentz_invariant`;
this packages them into the two-sided form covariance quantifies over. -/
theorem IsLorentzMap.isCausalSymmetry {L L' : MinkowskiSpace → MinkowskiSpace}
    (hL : IsLorentzMap L) (hO : IsOrthochronous L)
    (hL' : IsLorentzMap L') (hO' : IsOrthochronous L')
    (hli : Function.LeftInverse L' L) (hri : Function.RightInverse L' L) :
    IsCausalSymmetry L :=
  ⟨fun _ _ h => minkowskiPrecedes_lorentz_invariant hL hO h,
   ⟨L', fun _ _ h => minkowskiPrecedes_lorentz_invariant hL' hO' h, hli, hri⟩⟩

/-- **Translations are causal symmetries.** Both directions are session 794's
`minkowskiPrecedes_translation_invariant`, with the inverse translation by `-a`. -/
theorem isCausalSymmetry_translation (a : MinkowskiSpace) :
    IsCausalSymmetry (fun x => x + a) := by
  refine ⟨fun _ _ h => minkowskiPrecedes_translation_invariant a h,
    ⟨fun x => x + (-a), fun _ _ h => minkowskiPrecedes_translation_invariant (-a) h,
     ?_, ?_⟩⟩
  · intro x
    simp
  · intro x
    simp

/-- **Causal symmetries preserve spacelike separation of points.** Pure reflection:
if the images could signal each other, so could the originals. -/
theorem SpacelikeSeparated.image {g : MinkowskiSpace → MinkowskiSpace}
    (hg : IsCausalSymmetry g) {x y : MinkowskiSpace}
    (h : SpacelikeSeparated x y) : SpacelikeSeparated (g x) (g y) :=
  ⟨fun hc => h.1 (hg.reflect hc), fun hc => h.2 (hg.reflect hc)⟩

/-- **Causal symmetries preserve spacelike separation of regions** — the form the
covariance clause of the Haag-Kastler recovery consumes. -/
theorem SpacelikeSeparatedRegions.image {g : MinkowskiSpace → MinkowskiSpace}
    (hg : IsCausalSymmetry g) {O₁ O₂ : Set MinkowskiSpace}
    (h : SpacelikeSeparatedRegions O₁ O₂) :
    SpacelikeSeparatedRegions (g '' O₁) (g '' O₂) := by
  rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩
  exact (h x hx y hy).image hg

/-- **Spacelike-separated region pairs genuinely exist** — with both regions nonempty,
so the locality clause below has content beyond the empty-region degeneracy that
`spacelikeSeparatedRegions_empty` records. Witnessed by s793's spatial displacement. -/
theorem spacelikeSeparatedRegions_nonvacuous :
    ∃ O₁ O₂ : Set MinkowskiSpace, O₁.Nonempty ∧ O₂.Nonempty ∧
      SpacelikeSeparatedRegions O₁ O₂ := by
  refine ⟨{0}, {![0, 1, 0, 0]}, ⟨0, rfl⟩, ⟨![0, 1, 0, 0], rfl⟩, ?_⟩
  intro x hx y hy
  rw [Set.mem_singleton_iff] at hx hy
  subst hx
  subst hy
  exact spacelikeSeparated_spatial_displacement

namespace LCQFT

/-! ### The optional mixin — prop-2026-08-05-005, shape (a)

The attachment decision, executed. Shape (b) (a required field) would force every
construction site to supply an order; shape (c) (a new bundling structure) would fork the
type. Shape (a) is the only one that cannot break a live consumer: `CausalOrderOn M` is
a typeclass a `GlobHypSpacetime` MAY carry, and no existing consumer mentions it. -/

/-- **The optional causal-order mixin.** A `GlobHypSpacetime` may carry a causal order on
its points; consumers opt in with a `[CausalOrderOn M]` binder and existing consumers
never see it. The order lives on `M.carrier`, so everything proved over the abstract
`HasCausalOrder` interface (s792) applies verbatim to an opted-in spacetime. -/
class CausalOrderOn (M : GlobHypSpacetime) where
  /-- The causal order carried by the spacetime's points. -/
  order : HasCausalOrder M.carrier

/-- An opted-in spacetime's carrier is a `HasCausalOrder` type — the bridge that lets
`SpacelikeSeparated`, `SpacelikeSeparatedRegions` and `localityIsTypeable` (s792) be
used on `M.carrier` directly. -/
instance CausalOrderOn.toHasCausalOrder (M : GlobHypSpacetime) [c : CausalOrderOn M] :
    HasCausalOrder M.carrier :=
  c.order

/-- **The s792 payoff, now at the LCQFT layer.** For any spacetime that opts into the
mixin, the Haag-Kastler locality axiom over its regions is TYPEABLE — this is
`localityIsTypeable` transported through `CausalOrderOn`, i.e. the Prop session 791
found could not be written at this layer. Stating it requires nothing further; proving
any instance of it is physics, not typing. -/
def einsteinCausalityOn (M : GlobHypSpacetime) [CausalOrderOn M]
    {A : Type*} (alg : Set M.carrier → A) (commutes : A → A → Prop) : Prop :=
  localityIsTypeable alg commutes

/-! ### Minkowski space, wired through the mixin -/

/-- **Minkowski spacetime as a `GlobHypSpacetime`.** Flat spacetime is globally
hyperbolic (the two placeholder Props are discharged by the skeleton's own defaults,
which is the layer's existing debt, not new debt). Reducible so that the carrier is
`MinkowskiSpace` on the nose for instance resolution. -/
@[reducible] def minkowskiGlobHyp : GlobHypSpacetime where
  carrier := MinkowskiSpace
  dim := 4

/-- Minkowski spacetime opts into the mixin with the session-793 causal order. -/
instance : CausalOrderOn minkowskiGlobHyp :=
  ⟨inferInstanceAs (HasCausalOrder MinkowskiSpace)⟩

/-- **On the Minkowski-typed spacetime, the causal order IS `MinkowskiPrecedes`** — by
`rfl`: the mixin instance is the s793 instance, with no translation layer in between.
This is the wiring prop-2026-08-05-005 asked for. -/
theorem minkowskiGlobHyp_causal_order_is_minkowskiPrecedes :
    (causallyPrecedes (α := minkowskiGlobHyp.carrier)) = MinkowskiPrecedes :=
  rfl

/-- Pointwise form of the wiring, for rewriting. -/
theorem minkowskiGlobHyp_causallyPrecedes_iff (x y : minkowskiGlobHyp.carrier) :
    causallyPrecedes x y ↔ MinkowskiPrecedes x y :=
  Iff.rfl

/-! ### Regions of Minkowski space as spacetimes

The canonical Haag-Kastler net indexes algebras by regions `O ⊆ MinkowskiSpace`. Under
LCQFT each region must itself be a spacetime, embedded by a `LocMorphism`; the mixin
makes each region carry the restricted causal order. -/

/-- A region of Minkowski space as its own spacetime skeleton (carrier = the subtype). -/
@[reducible] def minkowskiRegion (O : Set MinkowskiSpace) : GlobHypSpacetime where
  carrier := ↥O
  dim := 4

/-- Every Minkowski region opts into the mixin with the restricted causal order. -/
instance (O : Set MinkowskiSpace) : CausalOrderOn (minkowskiRegion O) :=
  ⟨inferInstanceAs (HasCausalOrder ↥O)⟩

/-- The inclusion of a region into Minkowski spacetime, as a `LocMorphism`. -/
def minkowskiRegionEmbed (O : Set MinkowskiSpace) :
    LocMorphism (minkowskiRegion O) minkowskiGlobHyp where
  map := Subtype.val
  injective := Subtype.val_injective

/-- The inclusion of a smaller region into a larger one, as a `LocMorphism`. -/
def minkowskiRegionIncl {O₁ O₂ : Set MinkowskiSpace} (h : O₁ ⊆ O₂) :
    LocMorphism (minkowskiRegion O₁) (minkowskiRegion O₂) where
  map := Set.inclusion h
  injective := Set.inclusion_injective h

/-- Region inclusion along `O ⊆ O` is the identity morphism — definitional. -/
theorem minkowskiRegionIncl_refl (O : Set MinkowskiSpace) :
    minkowskiRegionIncl (Set.Subset.refl O) = LocMorphism.id (minkowskiRegion O) :=
  rfl

/-- Region inclusions compose — definitional. -/
theorem minkowskiRegionIncl_trans {O₁ O₂ O₃ : Set MinkowskiSpace}
    (h₁ : O₁ ⊆ O₂) (h₂ : O₂ ⊆ O₃) :
    minkowskiRegionIncl (h₁.trans h₂)
      = LocMorphism.comp (minkowskiRegionIncl h₂) (minkowskiRegionIncl h₁) :=
  rfl

/-- Embedding after inclusion is the direct embedding — definitional. -/
theorem minkowskiRegionEmbed_incl {O₁ O₂ : Set MinkowskiSpace} (h : O₁ ⊆ O₂) :
    LocMorphism.comp (minkowskiRegionEmbed O₂) (minkowskiRegionIncl h)
      = minkowskiRegionEmbed O₁ :=
  rfl

/-! ### The canonical net and the three recovery clauses

`canonicalNet A O := A.algebra (minkowskiRegion O)` is the local-algebra assignment the
Haag-Kastler recovery is about: not an existentially conjured family (the shape whose
degenerate `PEmpty` witness s649 flagged on the original sorry), but THE net an LCQFT
theory induces on Minkowski regions. The three s791 clauses are theorems about it. -/

/-- **The canonical local net** an LCQFT theory induces on Minkowski regions: each region,
viewed as a spacetime, gets the algebra the functor assigns to it. -/
def canonicalNet (A : LocCovQFTTheory) (O : Set MinkowskiSpace) : Type _ :=
  A.algebra (minkowskiRegion O)

/-- Isotony data of the canonical net: the functorial pushforward along region inclusion. -/
def canonicalIncl (A : LocCovQFTTheory) {O₁ O₂ : Set MinkowskiSpace} (h : O₁ ⊆ O₂) :
    canonicalNet A O₁ → canonicalNet A O₂ :=
  A.push (minkowskiRegionIncl h)

/-- Embedding of a region's algebra into the Minkowski algebra, along the region's
`LocMorphism`. -/
def canonicalEmbed (A : LocCovQFTTheory) (O : Set MinkowskiSpace) :
    canonicalNet A O → A.algebra minkowskiGlobHyp :=
  A.push (minkowskiRegionEmbed O)

/-- **Isotony law, identity**: including a region into itself does nothing. This is the
law whose absence made the original Σ-type's isotony "DATA only" (s791): an arbitrary
family of maps satisfies data, only the canonical net satisfies laws. -/
theorem canonicalIncl_refl (A : LocCovQFTTheory) (O : Set MinkowskiSpace)
    (x : canonicalNet A O) : canonicalIncl A (Set.Subset.refl O) x = x := by
  show A.push (minkowskiRegionIncl (Set.Subset.refl O)) x = x
  rw [minkowskiRegionIncl_refl]
  exact A.push_id _ x

/-- **Isotony law, composition**: including in two steps equals including in one. -/
theorem canonicalIncl_trans (A : LocCovQFTTheory) {O₁ O₂ O₃ : Set MinkowskiSpace}
    (h₁ : O₁ ⊆ O₂) (h₂ : O₂ ⊆ O₃) (x : canonicalNet A O₁) :
    canonicalIncl A (h₁.trans h₂) x = canonicalIncl A h₂ (canonicalIncl A h₁ x) := by
  show A.push (minkowskiRegionIncl (h₁.trans h₂)) x
      = A.push (minkowskiRegionIncl h₂) (A.push (minkowskiRegionIncl h₁) x)
  rw [minkowskiRegionIncl_trans h₁ h₂]
  exact A.push_comp _ _ x

/-- **Isotony law, embedding compatibility**: embedding after inclusion is the direct
embedding — the `embed_compatible` clause of `LocalAlgebraNet`, recovered. -/
theorem canonicalEmbed_incl (A : LocCovQFTTheory) {O₁ O₂ : Set MinkowskiSpace}
    (h : O₁ ⊆ O₂) (x : canonicalNet A O₁) :
    canonicalEmbed A O₂ (canonicalIncl A h x) = canonicalEmbed A O₁ x := by
  show A.push (minkowskiRegionEmbed O₂) (A.push (minkowskiRegionIncl h) x)
      = A.push (minkowskiRegionEmbed O₁) x
  rw [← minkowskiRegionEmbed_incl h]
  exact (A.push_comp _ _ x).symm

/-- **Locality at separation grade**: causally spacelike-separated regions — the REAL
relation, definable only through the mixin — have disjoint embedded images, which is
exactly the `SpacelikeSeparated` hypothesis the `einsteinCausality` field of
`LocCovQFTTheory` keys on. The mathematical content is reflexivity of the causal order:
a shared point would have to be spacelike from itself.

What this does NOT say: that the embedded algebras COMMUTE. That conclusion needs a
multiplication on `A.algebra`, which the skeleton does not carry — the one remaining
statement-blocker on `haagKastler_is_lcqft_on_minkowski_unconditional`. -/
theorem spacelikeSeparatedRegions_locMorphism_separated {O₁ O₂ : Set MinkowskiSpace}
    (h : SpacelikeSeparatedRegions O₁ O₂) :
    SpacelikeSeparated (minkowskiRegion O₁) (minkowskiRegion O₂) minkowskiGlobHyp
      (minkowskiRegionEmbed O₁) (minkowskiRegionEmbed O₂) := by
  change Disjoint (Set.range (minkowskiRegionEmbed O₁).map)
      (Set.range (minkowskiRegionEmbed O₂).map)
  have h₁ : Set.range (minkowskiRegionEmbed O₁).map = O₁ := Subtype.range_val
  have h₂ : Set.range (minkowskiRegionEmbed O₂).map = O₂ := Subtype.range_val
  rw [h₁, h₂, Set.disjoint_left]
  intro x hx₁ hx₂
  exact not_spacelikeSeparated_self x (h x hx₁ x hx₂)

/-- A causal symmetry of Minkowski space as a `LocMorphism` of the Minkowski spacetime —
the LCQFT face of session 794's covariance layer. -/
def causalSymmetryMorphism {g : MinkowskiSpace → MinkowskiSpace}
    (hg : IsCausalSymmetry g) : LocMorphism minkowskiGlobHyp minkowskiGlobHyp where
  map := g
  injective := hg.injective

/-- A causal symmetry restricted to a region, landing in the image region. -/
def causalSymmetryOnRegion {g : MinkowskiSpace → MinkowskiSpace}
    (hg : IsCausalSymmetry g) (O : Set MinkowskiSpace) :
    LocMorphism (minkowskiRegion O) (minkowskiRegion (g '' O)) where
  map := fun x => ⟨g x.val, ⟨x.val, x.property, rfl⟩⟩
  injective := fun _ _ hxy => Subtype.ext (hg.injective (congrArg Subtype.val hxy))

/-- Acting on a region then embedding equals embedding then acting globally —
definitional at the morphism level. -/
theorem causalSymmetry_embed_comm {g : MinkowskiSpace → MinkowskiSpace}
    (hg : IsCausalSymmetry g) (O : Set MinkowskiSpace) :
    LocMorphism.comp (minkowskiRegionEmbed (g '' O)) (causalSymmetryOnRegion hg O)
      = LocMorphism.comp (causalSymmetryMorphism hg) (minkowskiRegionEmbed O) :=
  rfl

/-- **Covariance of the canonical net**: a causal symmetry of Minkowski space carries
each region's algebra along, compatibly with the embeddings — the square
`embed ∘ act-on-region = act-globally ∘ embed` commutes in `A.algebra minkowskiGlobHyp`.
Covariance is AUTOMATIC from functoriality, which is the BFV slogan, but it now
quantifies over genuine causal symmetries (s794's layer) rather than arbitrary
self-morphisms. -/
theorem canonical_covariance (A : LocCovQFTTheory) {g : MinkowskiSpace → MinkowskiSpace}
    (hg : IsCausalSymmetry g) (O : Set MinkowskiSpace) (x : canonicalNet A O) :
    canonicalEmbed A (g '' O) (A.push (causalSymmetryOnRegion hg O) x)
      = A.push (causalSymmetryMorphism hg) (canonicalEmbed A O x) := by
  change A.push (minkowskiRegionEmbed (g '' O)) (A.push (causalSymmetryOnRegion hg O) x)
      = A.push (causalSymmetryMorphism hg) (A.push (minkowskiRegionEmbed O) x)
  exact (A.push_comp (minkowskiRegionEmbed (g '' O))
    (causalSymmetryOnRegion hg O) x).symm.trans
      (A.push_comp (causalSymmetryMorphism hg) (minkowskiRegionEmbed O) x)

/-- **The restated Haag-Kastler recovery — the honest companion, now stateable and
proved at its declared grade.**

Session 791 found `haagKastler_is_lcqft_on_minkowski_unconditional` UNSTATEABLE in its
honest form: of the three promised properties, isotony was present as data only, and
locality and covariance could not be written because `GlobHypSpacetime` carried no causal
relation. With the mixin attached (prop-2026-08-05-005), the three clauses are stated
over the CANONICAL net `O ↦ A.algebra (minkowskiRegion O)` — not an existential the
`PEmpty` witness could game (the s649 finding on the original) — and proved:

* **(i) isotony as LAW**: identity, composition, and embedding-compatibility, from
  functoriality along region inclusions;
* **(ii) locality at separation grade**: causally spacelike-separated regions (the real
  relation, via the mixin) have disjoint embedded images — the hypothesis
  `einsteinCausality` keys on;
* **(iii) covariance**: causal symmetries (s794's layer, two-sided) transport the net
  compatibly with the embeddings.

**Witness-depth declaration.** Clause (ii) is the HYPOTHESIS side of Einstein causality;
the commuting-subalgebras CONCLUSION of HK locality is still unstateable because
`A.algebra` carries no multiplication. That is the one statement-blocker left on the
original sorry, which stays open (with its record continuity) and cross-references this
companion. Clauses (i) and (iii) are functoriality made to bite on the canonical net —
the BFV "isotony and covariance are automatic" slogan, now a theorem here rather than a
docstring promise. -/
theorem haagKastler_is_lcqft_on_minkowski_causal (A : LocCovQFTTheory) :
    -- (i) isotony as law
    (∀ (O : Set MinkowskiSpace) (x : canonicalNet A O),
        canonicalIncl A (Set.Subset.refl O) x = x)
    ∧ (∀ (O₁ O₂ O₃ : Set MinkowskiSpace) (h₁ : O₁ ⊆ O₂) (h₂ : O₂ ⊆ O₃)
        (x : canonicalNet A O₁),
        canonicalIncl A (h₁.trans h₂) x = canonicalIncl A h₂ (canonicalIncl A h₁ x))
    ∧ (∀ (O₁ O₂ : Set MinkowskiSpace) (h : O₁ ⊆ O₂) (x : canonicalNet A O₁),
        canonicalEmbed A O₂ (canonicalIncl A h x) = canonicalEmbed A O₁ x)
    -- (ii) locality, separation grade
    ∧ (∀ (O₁ O₂ : Set MinkowskiSpace), SpacelikeSeparatedRegions O₁ O₂ →
        SpacelikeSeparated (minkowskiRegion O₁) (minkowskiRegion O₂) minkowskiGlobHyp
          (minkowskiRegionEmbed O₁) (minkowskiRegionEmbed O₂))
    -- (iii) covariance over causal symmetries
    ∧ (∀ (g : MinkowskiSpace → MinkowskiSpace) (hg : IsCausalSymmetry g)
        (O : Set MinkowskiSpace) (x : canonicalNet A O),
        canonicalEmbed A (g '' O) (A.push (causalSymmetryOnRegion hg O) x)
          = A.push (causalSymmetryMorphism hg) (canonicalEmbed A O x)) :=
  ⟨canonicalIncl_refl A,
   fun _ _ _ h₁ h₂ x => canonicalIncl_trans A h₁ h₂ x,
   fun _ _ h x => canonicalEmbed_incl A h x,
   fun _ _ h => spacelikeSeparatedRegions_locMorphism_separated h,
   fun _ hg O x => canonical_covariance A hg O x⟩

-- Inline sanity checks (Core Principle 6).
#check @CausalOrderOn
#check @einsteinCausalityOn
#check minkowskiGlobHyp_causal_order_is_minkowskiPrecedes

/-- The mixin is genuinely optional: a bare spacetime with no causal order still
typechecks everywhere it did before — this example never mentions `CausalOrderOn`. -/
example (carrier : Type) : GlobHypSpacetime := { carrier := carrier, dim := 4 }

/-- The identity symmetry transports the net trivially — concrete instantiation of the
covariance clause. -/
example (A : LocCovQFTTheory) (O : Set MinkowskiSpace) (x : canonicalNet A O) :
    canonicalEmbed A (id '' O) (A.push (causalSymmetryOnRegion isCausalSymmetry_id O) x)
      = A.push (causalSymmetryMorphism isCausalSymmetry_id) (canonicalEmbed A O x) :=
  canonical_covariance A isCausalSymmetry_id O x

end LCQFT

-- ============================================================
-- Mechanical-honesty guards (session 799)
--
-- Two grades, deliberately distinguished:
--
-- * The causal-symmetry layer is PURE KERNEL: it rests on s793/s794's proved theorems
--   and classical logic alone — no project axiom.
assert_pure_kernel IsCausalSymmetry.injective
assert_pure_kernel IsCausalSymmetry.reflect
assert_pure_kernel isCausalSymmetry_id
assert_pure_kernel IsLorentzMap.isCausalSymmetry
assert_pure_kernel isCausalSymmetry_translation
assert_pure_kernel SpacelikeSeparated.image
assert_pure_kernel SpacelikeSeparatedRegions.image
assert_pure_kernel spacelikeSeparatedRegions_nonvacuous
--
-- * The net layer is NOT pure kernel, and honestly so: `GlobHypSpacetime` and
--   `LocMorphism` discharge their placeholder Props via the skeleton's own
--   `.placeholder` axioms (IsGloballyHyperbolicP, HasCauchySurfaceP, CausallyConvexM,
--   PreservesOrientationM — the layer's PRE-EXISTING debt, unchanged by this module),
--   so every canonical-net theorem inherits them. assert_no_sorry still applies: none
--   of these results contains an admitted gap.
assert_no_sorry PhysProof.LCQFT.CausalOrderOn
assert_no_sorry PhysProof.LCQFT.einsteinCausalityOn
assert_no_sorry PhysProof.LCQFT.minkowskiGlobHyp_causal_order_is_minkowskiPrecedes
assert_no_sorry PhysProof.LCQFT.canonicalIncl_refl
assert_no_sorry PhysProof.LCQFT.canonicalIncl_trans
assert_no_sorry PhysProof.LCQFT.canonicalEmbed_incl
assert_no_sorry PhysProof.LCQFT.spacelikeSeparatedRegions_locMorphism_separated
assert_no_sorry PhysProof.LCQFT.canonical_covariance
assert_no_sorry PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_causal
-- ============================================================

end PhysProof
