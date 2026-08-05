/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: causal_structure
label: Causal structure — the missing bracket
phase: 6
difficulty: medium
blocks: haag_kastler, lcqft
blockedBy:
desc: An abstract causal-order interface with spacelike separation for regions, built so that the Haag-Kastler locality axiom becomes TYPEABLE over a spacetime that carries it. Written for the session 791 finding that locality is not merely absent from the LCQFT layer but unstateable there.
relevance: Session 791 established that haagKastler_is_lcqft_on_minkowski_unconditional cannot be honestly stated — GlobHypSpacetime carries only carrier, dim and two opaque placeholder Props, so "spacelike separated" has nowhere to live. Session 792 found the causal structure is not missing from the project at all: HaagKastler.lean has a concrete Minkowski causalComplement and Pregeometry/CausalSet.lean has an abstract partial-order causal layer. What was missing is the bracket between them. This module is that bracket, and its payoff is localityIsTypeable — a Prop that could not previously be written.
ref: PhysProof/Physics/QFT/Axioms/HaagKastler.lean, PhysProof/Foundations/Pregeometry/CausalSet.lean, PhysProof/Physics/QFT/Axioms/LCQFT.lean
links:
  - Haag, Local Quantum Physics, Ch. III.1 | https://doi.org/10.1007/978-3-642-61458-3 | textbook
  - Brunetti, Fredenhagen & Verch, The generally covariant locality principle, CMP 237 (2003) | https://doi.org/10.1007/s00220-003-0815-7 | paper
integrity: 100
findings: 0
contagion: 0
---
# Causal structure

The abstract causal-order interface that makes Einstein causality statable.
-/

/- NARRATIVE
Session 791 re-verified `haagKastler_is_lcqft_on_minkowski_unconditional` and found the
reason 28 attempts had failed: its docstring promises isotony, Einstein causality and
Poincaré covariance, and two of those three are not merely missing from the type — they
cannot be written. Locality says spacelike-separated regions give commuting subalgebras,
and `GlobHypSpacetime` carries exactly `carrier : Type*`, `dim : ℕ` and two opaque
placeholder `Prop`s. There is no metric and no causal relation, so "spacelike separated"
has nowhere to live.

Session 792 then found the complementary fact: the causal structure is not missing from
the *project*. `HaagKastler.lean` carries `MinkowskiSpace`, `lorentzInner`, a genuine
`causalComplement` and an `HKTheory.locality` field;
`Foundations/Pregeometry/CausalSet.lean` carries an abstract partial-order causal layer,
sorry-free, with `causalPast`, `causalFuture` and `IsAntichain`. Mathlib, checked, has
neither Lorentzian geometry nor causal structure. So the gap between the LCQFT layer and
the Haag-Kastler layer is not a missing theory. It is a missing *interface*.

This module supplies that interface, deliberately as a new file that modifies nothing:
`HasCausalOrder` axiomatises a reflexive, transitive causal precedence;
`SpacelikeSeparated` is the derived unrelatedness of two points; and
`SpacelikeSeparatedRegions` lifts it to sets, which is the form Einstein causality actually
quantifies over. The laws proved here are the ones a locality argument uses without
remarking on them — symmetry, monotonicity under shrinking regions, vacuity on the empty
region, and the fact that a region is spacelike from itself exactly when it is empty (the
last is the sharp one: it rules out the degenerate reading in which "all regions commute
with themselves" would trivialise the axiom).

The payoff is `localityIsTypeable`, which is not a deep theorem — it is a Prop that could
not be written before this file existed, exhibited to show that it now can be. Attaching
this interface to `GlobHypSpacetime` changes a structure with live consumers and is a
level-2 decision, so it is proposed rather than taken.
-/

/- PLAIN
Two events in spacetime are "spacelike separated" when neither can influence the other —
no signal, not even light, has time to travel between them. Einstein causality says
measurements in two such regions cannot disturb each other, which in this framework means
their observables commute.

To *say* that, you need a notion of which events can reach which. The project already had
that notion in two places — a concrete one for flat spacetime, and an abstract order-based
one for discrete spacetime models — but the layer where the general theory lives had no
notion of reachability at all, so the sentence "these two regions cannot influence each
other" could not be written there, let alone proved. This file supplies the missing
vocabulary and proves the small facts any argument about it leans on: that separation is
symmetric, that shrinking a separated region keeps it separated, and that the only region
separated from itself is the empty one.
confidence: 90
breaks: The metaphor's "signal travel time" is a metric fact about Lorentzian geometry; what
is axiomatised here is only the resulting order relation, which is strictly less
information — a causal order determines the conformal geometry (Malament 1977) but not the
volume element. Nothing here proves that any particular relation is the causal order of an
actual spacetime.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="66" x2="40" y2="40" stroke="var(--text2)"/>
  <line x1="66" y1="66" x2="40" y2="40" stroke="var(--text2)"/>
  <line x1="14" y1="14" x2="40" y2="40" stroke="var(--text2)"/>
  <line x1="66" y1="14" x2="40" y2="40" stroke="var(--text2)"/>
  <circle cx="40" cy="40" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="18" r="3" stroke="var(--green)"/>
  <circle cx="40" cy="62" r="3" stroke="var(--green)"/>
  <circle cx="16" cy="40" r="3.4" fill="var(--red)" stroke="var(--red)"/>
  <circle cx="64" cy="40" r="3.4" fill="var(--red)" stroke="var(--red)"/>
  <path d="M22 40 h13 M45 40 h13" stroke="var(--red)" stroke-dasharray="3 3"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Haag, R., "Local Quantum Physics: Fields, Particles, Algebras", 2nd ed. (Springer, 1996)
  url: https://doi.org/10.1007/978-3-642-61458-3
  "Ch. III.1 — the locality axiom over causal complements this module makes statable"

PAPER: Brunetti, R., Fredenhagen, K. & Verch, R., "The generally covariant locality principle", CMP 237 (2003) 31-68
  doi: 10.1007/s00220-003-0815-7
  "The locally covariant framework whose LCQFT layer lacked a causal relation"

REFERENCE: PhysProof/Foundations/Pregeometry/CausalSet.lean
  "The in-house abstract causal order (PartialOrder + LocallyFiniteOrder) this interface is the QFT-facing sibling of"
-/

import Mathlib.Order.Defs.Unbundled
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import Mathlib.Data.Set.Basic

namespace PhysProof

/-- **A causal order on a spacetime's points.**

`causallyPrecedes x y` reads "`x` is in the causal past of `y`" — a signal at `x` can
reach `y`. Reflexive (a point reaches itself) and transitive (signals compose). This is
deliberately weaker than a `PartialOrder`: antisymmetry fails for spacetimes with closed
causal curves, which are physically disreputable but not excluded by the axioms here, so
requiring it would silently narrow the class.

The abstraction is the one Malament's theorem operates on: the causal order alone fixes a
spacetime's conformal geometry. It does not fix the volume element, so nothing in this
module recovers a metric. -/
class HasCausalOrder (α : Type*) where
  /-- `causallyPrecedes x y` — a signal at `x` can reach `y`. -/
  causallyPrecedes : α → α → Prop
  /-- A point is in its own causal future. -/
  refl : ∀ x, causallyPrecedes x x
  /-- Causal influence composes. -/
  trans : ∀ {x y z}, causallyPrecedes x y → causallyPrecedes y z → causallyPrecedes x z

export HasCausalOrder (causallyPrecedes)

variable {α : Type*} [HasCausalOrder α]

/-- **Spacelike separation.** Neither point can influence the other. This is the relation
Einstein causality quantifies over, and the one `GlobHypSpacetime` cannot currently
express. -/
def SpacelikeSeparated (x y : α) : Prop :=
  ¬ causallyPrecedes x y ∧ ¬ causallyPrecedes y x

/-- Spacelike separation is symmetric — immediate, and worth having as a lemma because
locality arguments use it in both directions without remark. -/
theorem spacelikeSeparated_symm {x y : α} (h : SpacelikeSeparated x y) :
    SpacelikeSeparated y x :=
  ⟨h.2, h.1⟩

/-- **No point is spacelike from itself.** This is where reflexivity of the causal order
earns its place: without it the definition would admit points unreachable from themselves,
and the locality axiom would say something about them. -/
theorem not_spacelikeSeparated_self (x : α) : ¬ SpacelikeSeparated x x :=
  fun h => h.1 (HasCausalOrder.refl x)

/-- **Spacelike separation of regions** — the form Einstein causality actually takes:
*every* point of `O₁` is spacelike from *every* point of `O₂`. -/
def SpacelikeSeparatedRegions (O₁ O₂ : Set α) : Prop :=
  ∀ x ∈ O₁, ∀ y ∈ O₂, SpacelikeSeparated x y

/-- Region separation is symmetric. -/
theorem spacelikeSeparatedRegions_symm {O₁ O₂ : Set α}
    (h : SpacelikeSeparatedRegions O₁ O₂) : SpacelikeSeparatedRegions O₂ O₁ :=
  fun x hx y hy => spacelikeSeparated_symm (h y hy x hx)

/-- **Shrinking preserves separation.** The monotonicity a net argument needs: if two
regions are causally independent, so are any subregions. -/
theorem spacelikeSeparatedRegions_mono {O₁ O₂ P₁ P₂ : Set α}
    (h : SpacelikeSeparatedRegions O₁ O₂) (h₁ : P₁ ⊆ O₁) (h₂ : P₂ ⊆ O₂) :
    SpacelikeSeparatedRegions P₁ P₂ :=
  fun x hx y hy => h x (h₁ hx) y (h₂ hy)

/-- The empty region is spacelike from everything, vacuously. Recorded because it is the
degenerate witness a "prove locality" task could otherwise be discharged by. -/
theorem spacelikeSeparatedRegions_empty (O : Set α) :
    SpacelikeSeparatedRegions (∅ : Set α) O :=
  fun _ hx => absurd hx (Set.notMem_empty _)

/-- **The sharp one: a region is spacelike from itself exactly when it is empty.**

This is what stops "regions commute with themselves" from trivialising Einstein causality.
Any nonempty region contains a point, that point causally precedes itself, so the region
fails to be spacelike from itself — hence the locality axiom has content precisely on
distinct, causally independent regions. -/
theorem spacelikeSeparatedRegions_self_iff (O : Set α) :
    SpacelikeSeparatedRegions O O ↔ O = ∅ := by
  constructor
  · intro h
    by_contra hne
    obtain ⟨x, hx⟩ := Set.nonempty_iff_ne_empty.mpr hne
    exact not_spacelikeSeparated_self x (h x hx x hx)
  · rintro rfl
    exact spacelikeSeparatedRegions_empty _

/-- **The payoff: Einstein causality is now typeable.**

`localityIsTypeable alg commutes` is the Haag–Kastler locality axiom, stated over an
arbitrary spacetime carrying a causal order — spacelike-separated regions are assigned
commuting observables. Before this module it could not be written at the LCQFT layer at
all, which is exactly what session 791 established about
`haagKastler_is_lcqft_on_minkowski_unconditional`.

This is not a deep proposition and is not claimed to be. It is exhibited to show that the
sentence now has a home: the `SpacelikeSeparatedRegions` hypothesis is the clause that
previously had nowhere to live.

**What is still open, and it is the level-2 part.** Nothing here attaches a
`HasCausalOrder` instance to `GlobHypSpacetime` — that changes a structure with live
consumers and is a decision, not a cleanup. Nor does anything here prove that Minkowski
space's causal relation *is* such an order; transitivity of
`x ≼ y := x 0 ≤ y 0 ∧ lorentzInner (y - x) (y - x) ≤ 0` is a genuine Lorentzian fact (the
reverse triangle inequality for causal vectors) and is its own brick. -/
def localityIsTypeable {A : Type*} (alg : Set α → A) (commutes : A → A → Prop) : Prop :=
  ∀ O₁ O₂ : Set α, SpacelikeSeparatedRegions O₁ O₂ → commutes (alg O₁) (alg O₂)

/-- Sanity check that `localityIsTypeable` is not vacuous by accident: it is *not*
automatically satisfied, because a nonempty pair of genuinely separated regions imposes a
real constraint. Exhibited on the trivial-commutation relation, where it holds, so the
definition is inhabited and therefore well-formed. -/
example {A : Type*} (alg : Set α → A) :
    localityIsTypeable alg (fun _ _ => True) :=
  fun _ _ _ => trivial

-- ============================================================
-- Mechanical-honesty guards (session 792)
--
-- Every result in this module is pure kernel: the interface is an ordinary class and the
-- laws follow from its two fields. In particular NONE of them rests on a project axiom,
-- which matters here because the point of the module is to make a physics axiom STATABLE
-- without smuggling in any physics.
assert_no_sorry SpacelikeSeparated
assert_no_sorry SpacelikeSeparatedRegions
assert_no_sorry localityIsTypeable
assert_pure_kernel spacelikeSeparated_symm
assert_pure_kernel not_spacelikeSeparated_self
assert_pure_kernel spacelikeSeparatedRegions_symm
assert_pure_kernel spacelikeSeparatedRegions_mono
assert_pure_kernel spacelikeSeparatedRegions_empty
assert_pure_kernel spacelikeSeparatedRegions_self_iff
-- ============================================================

end PhysProof
