/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: causal_complement_bridge
label: Causal complement = spacelike separation, two vocabularies joined
phase: 6
difficulty: easy
blocks: lcqft
blockedBy: causal_mixin
desc: A pure-kernel bridge between the two notions of "outside the light cone" the tree carries. Haag-Kastler's causalComplement (a positive Lorentz interval to every point of the region) and the causal layer's SpacelikeSeparatedRegions (neither point can signal the other under MinkowskiPrecedes) are the same relation: O₂ ⊆ O₁' iff every point of O₁ is spacelike from every point of O₂. Two controls fix what the bridge is not: a timelike pair is disjoint as sets yet not in the complement, and a lightlike pair is on neither side.
relevance: The corrected LCQFT locality wall states its hypothesis as SpacelikeSeparatedRegions, so that its dependency closure contains no HaagKastler.lean constant. Haag-Kastler's own locality axiom (HKTheory.locality) is keyed on O₂ ⊆ causalComplement O₁. This bridge lets the one be restated in the other's shape as a corollary, and carries the standard bounded double cones of HaagKastler.lean into the causal vocabulary.
ref: PhysProof/Physics/QFT/Axioms/HaagKastler.lean, PhysProof/Physics/QFT/Axioms/CausalStructure.lean, PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean, PhysProof/Physics/QFT/Axioms/CausalMixin.lean
links:
  - Haag, Local Quantum Physics, Ch. III.1 | https://doi.org/10.1007/978-3-642-61458-3 | textbook
  - Brunetti, Fredenhagen & Verch, The generally covariant locality principle, CMP 237 (2003) | https://doi.org/10.1007/s00220-003-0815-7 | paper
integrity: 100
findings: 0
contagion: 0
---
# Causal complement bridge

`O₂ ⊆ causalComplement O₁ ↔ SpacelikeSeparatedRegions O₁ O₂`, pure kernel, with a
timelike and a lightlike control.
-/

/- NARRATIVE
The tree had grown two words for the same physical idea. HaagKastler.lean (the session-era
AQFT layer) defines the causal complement of a region metrically: a point lies in `O'` when
its Lorentz interval to every point of `O` is strictly positive, i.e. spacelike in the
mostly-plus signature `(-,+,+,+)` that `lorentzInner` uses. The causal layer of sessions
792-799 (CausalStructure, MinkowskiCausal, CausalMixin) defines spacelike separation
order-theoretically: neither point is in the other's closed causal future, where the
causal future is `MinkowskiPrecedes` (time-ordered and non-positive interval).

The bridge is the observation that these agree pointwise. If the interval is positive,
neither ordering can satisfy the non-positivity clause of `MinkowskiPrecedes`. If the
interval is non-positive, then whichever of the two points has the smaller time coordinate
precedes the other, so the pair is not spacelike. Totality of the order on the time
coordinate (`le_total`) is the whole argument. The region form follows by symmetry of
the interval (`lorentzInner_sub_self_comm`) and of spacelike separation.

The two controls state the edges of the bridge. A timelike pair of points is disjoint as
sets, which is all the old `LCQFT.SpacelikeSeparated` (range disjointness) checks, yet it
is not in the causal complement; so the bridged relation is not disjointness under another
name. A lightlike pair is on neither side: the strict `> 0` of `causalComplement` and the
closed `≤ 0` of `MinkowskiPrecedes` put the light cone on the same side. The adversarial
review's sign mutant (`≥ 0` in place of `> 0`) breaks the iff on exactly that pair; it is
kept as a probe receipt in META, not in the library.
-/

/- PLAIN
Physicists say two regions are "spacelike separated" when no signal, even one travelling
at light speed, can get from any point of one to any point of the other. The project had
written that sentence twice, in two different notations, in two different parts of the
code. One version measures distances with the spacetime ruler and asks for a positive
answer. The other version asks whether either point can reach the other. This file
proves the two versions say exactly the same thing, so a statement written in one notation
can be read in the other without loss. It also checks two borderline cases: two events
at the same place one second apart (clearly not separated, even though they are different
points) and two events joined by a light ray (also not separated, in both notations).
confidence: 90
breaks: "Exactly the same thing" holds for the flat Minkowski space of this file only; the
LCQFT layer's abstract spacetimes carry no ruler, so there the order-theoretic version is
the only one available. The light-ray boundary case is a convention (closed light cone),
and the review's sign mutant shows the equivalence depends on it.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="70" x2="40" y2="40" stroke="var(--text2)"/>
  <line x1="70" y1="70" x2="40" y2="40" stroke="var(--text2)"/>
  <line x1="10" y1="10" x2="40" y2="40" stroke="var(--text2)"/>
  <line x1="70" y1="10" x2="40" y2="40" stroke="var(--text2)"/>
  <circle cx="40" cy="40" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="72" cy="40" r="3" stroke="var(--green)"/>
  <circle cx="8" cy="40" r="3" stroke="var(--green)"/>
  <circle cx="40" cy="14" r="3" fill="var(--red)" stroke="var(--red)"/>
  <circle cx="58" cy="22" r="3" stroke="var(--red)"/>
  <path d="M44 40 h24" stroke="var(--green)" stroke-dasharray="2 3"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Haag, R., "Local Quantum Physics: Fields, Particles, Algebras", 2nd ed. (Springer, 1996)
  url: https://doi.org/10.1007/978-3-642-61458-3
  "Ch. III.1 — the causal complement O' and the locality axiom keyed on it"

PAPER: Brunetti, R., Fredenhagen, K. & Verch, R., "The generally covariant locality principle", CMP 237 (2003) 31-68
  doi: 10.1007/s00220-003-0815-7
  "Def 2.1 — spacelike separation of subregions, the order-theoretic form"

REFERENCE: PhysProof/Physics/QFT/Axioms/HaagKastler.lean
  "causalComplement, lorentzInner_sub_self_comm, rightDoubleCone, leftDoubleCone, rightDoubleCone_leftDoubleCone_causalCompletion_separated (read only)"

REFERENCE: PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean
  "MinkowskiPrecedes and its HasCausalOrder instance (s793)"
-/

import PhysProof.Physics.QFT.Axioms.CausalMixin
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Causal complement and spacelike separation are the same relation

One-line answer: on Minkowski space, `O₂ ⊆ causalComplement O₁` holds exactly when
`SpacelikeSeparatedRegions O₁ O₂`, and neither relation is set disjointness.

## Main definitions

None. The file only relates existing definitions.

## Main results

* `spacelikeSeparated_iff_lorentz` — two points are spacelike separated in the causal
  order `MinkowskiPrecedes` iff their Lorentz interval is strictly positive.
* `subset_causalComplement_iff` — the region form: `O₂ ⊆ O₁'` iff
  `SpacelikeSeparatedRegions O₁ O₂`.
* `rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions` — for `0 < a`, the two
  specific bounded double cones of HaagKastler.lean are nonempty and spacelike separated in
  the causal vocabulary.
* `timelike_pair_disjoint_not_causalComplement` — control: `{0}` and `{e₀}` are disjoint
  sets, but `{e₀}` is not in the causal complement of `{0}`.
* `null_pair_not_separated` — control: the lightlike pair `0`, `(1,1,0,0)` satisfies
  neither relation.

## Why this matters

Haag-Kastler locality (`HKTheory.locality`) is keyed on `O₂ ⊆ causalComplement O₁`. The
locally covariant layer can only speak order-theoretically, through
`SpacelikeSeparatedRegions`. The corrected LCQFT locality wall
(`haagKastler_is_lcqft_on_minkowski_local`, in LCQFTCausalLocality.lean) keeps
`SpacelikeSeparatedRegions` as its primary hypothesis, so that the wall's dependency closure
contains no HaagKastler.lean constant; its Haag-Kastler-shaped form is a corollary derived
through `subset_causalComplement_iff`.

## Where it breaks

* Read-only dependency on HaagKastler.lean. Used directly: `causalComplement`,
  `lorentzInner_sub_self_comm`, `rightDoubleCone`, `leftDoubleCone` and
  `rightDoubleCone_leftDoubleCone_causalCompletion_separated`; the double-cone result's
  transitive closure, proof bodies included, reaches 28 HaagKastler.lean constants: 15
  wedge and double-cone constants, 11 causal-complement and causal-completion constants
  (`causalComplement`, `causalComplement_antitone`, `causalCompletion` with `.eq_1` and
  `causalCompletion_mono`, and six wedge lemmas about them), and the two Lorentz-form
  lemmas `lorentzInner_self_eq` and `lorentzInner_sub_self_comm`. Nothing here mentions or
  bears on `hasMassGap`. If `causalComplement` is ever redefined, this bridge must be
  re-checked.
* The double-cone result is about the specific pair `rightDoubleCone a`, `leftDoubleCone a`
  with `0 < a`. It is NOT a claim that any two nonempty double cones are separated (false in
  general), and it adds little beyond `spacelikeSeparatedRegions_nonvacuous` (CausalMixin)
  and the causal-complement form already proved in HaagKastler.lean.
* Flat Minkowski space only. The light-cone boundary is a convention: the strict `> 0` and
  the closed `≤ 0` agree, and a `≥ 0` mutant breaks the iff (probe receipt in META).
* This file proves no commutation of any observables and closes no open target.

Provenance: task claude-hk-causal-locality-2026-11-07 (2026-11-07), adversarial review
REVISED unit; probe check_bridge_controls.lean.
-/

set_option autoImplicit false

namespace PhysProof

/-! ### The pointwise bridge -/

/-- **Spacelike separation is a positive Lorentz interval.** In the causal order
`MinkowskiPrecedes` (closed future light cone, time-ordered), two events are spacelike
separated, meaning neither precedes the other, exactly when `(x - y)²` is strictly positive
in the mostly-plus signature of `lorentzInner`.

Proof: if the interval is non-positive, the event with the smaller time coordinate
precedes the other (`le_total`), so the pair is not spacelike; if it is positive, the
non-positivity clause of `MinkowskiPrecedes` fails in both directions.

What this does not prove: anything about curved spacetimes or abstract `HasCausalOrder`
carriers, where no interval exists. -/
theorem spacelikeSeparated_iff_lorentz (x y : MinkowskiSpace) :
    SpacelikeSeparated x y ↔ 0 < lorentzInner (x - y) (x - y) := by
  have hc : lorentzInner (y - x) (y - x) = lorentzInner (x - y) (x - y) :=
    (lorentzInner_sub_self_comm x y).symm
  constructor
  · rintro ⟨h1, h2⟩
    refine lt_of_not_ge fun hle => ?_
    rcases le_total (x 0) (y 0) with h | h
    · exact h1 (show MinkowskiPrecedes x y from ⟨h, hc ▸ hle⟩)
    · exact h2 (show MinkowskiPrecedes y x from ⟨h, hle⟩)
  · intro h
    exact ⟨fun hp => absurd (show MinkowskiPrecedes x y from hp).2 (not_le.2 (hc ▸ h)),
           fun hp => absurd (show MinkowskiPrecedes y x from hp).2 (not_le.2 h)⟩

/-! ### The region bridge -/

/-- **The causal complement is spacelike separation of regions.** `O₂` lies in the
Haag-Kastler causal complement `O₁'` exactly when every point of `O₁` is spacelike
separated, in the causal order, from every point of `O₂`. This is the hypothesis of
`HKTheory.locality` rewritten in the vocabulary of the s792-s799 causal layer.

What this does not prove: any commutation of observables; it relates two hypotheses. -/
theorem subset_causalComplement_iff (O₁ O₂ : Set MinkowskiSpace) :
    O₂ ⊆ causalComplement O₁ ↔ SpacelikeSeparatedRegions O₁ O₂ := by
  constructor
  · intro h y hy x hx
    exact spacelikeSeparated_symm ((spacelikeSeparated_iff_lorentz x y).2 (h hx y hy))
  · intro h x hx y hy
    exact (spacelikeSeparated_iff_lorentz x y).1 (spacelikeSeparated_symm (h y hy x hx))

/-- **The standard bounded double cones, in the causal vocabulary.** For `0 < a`,
`rightDoubleCone a` and `leftDoubleCone a` (HaagKastler.lean: time vertices `t = ±1`,
centred at `x₁ = ±(a + 4)`) are nonempty and spacelike separated as regions. Transported
through `subset_causalComplement_iff` from
`rightDoubleCone_leftDoubleCone_causalCompletion_separated`.

What this does not prove: that two arbitrary nonempty double cones are separated (false in
general); only this specific pair is covered. -/
theorem rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions {a : ℝ} (ha : 0 < a) :
    (rightDoubleCone a).Nonempty ∧ (leftDoubleCone a).Nonempty ∧
      SpacelikeSeparatedRegions (rightDoubleCone a) (leftDoubleCone a) := by
  obtain ⟨h1, h2, h3, -⟩ := rightDoubleCone_leftDoubleCone_causalCompletion_separated ha
  exact ⟨h1, h2, (subset_causalComplement_iff _ _).1 h3⟩

/-! ### Controls: what the bridged relation is not -/

/-- **Control 1, timelike pair: the bridged relation is not set disjointness.** The origin
and the event `e₀ = (1, 0, 0, 0)` one time unit later at the same place form disjoint
singletons, which is all the range-disjointness `LCQFT.SpacelikeSeparated` checks, yet
`{e₀}` is not in the causal complement of `{0}`: the pair is timelike. So the relation the
bridge joins is strictly stronger than disjointness. -/
theorem timelike_pair_disjoint_not_causalComplement :
    Disjoint ({0} : Set MinkowskiSpace) {![1, 0, 0, 0]} ∧
      ¬ ({![1, 0, 0, 0]} : Set MinkowskiSpace) ⊆ causalComplement {0} := by
  refine ⟨?_, ?_⟩
  · rw [Set.disjoint_singleton]
    intro h
    have := congrFun h 0
    simp at this
  · intro h
    have := h (Set.mem_singleton _) 0 (Set.mem_singleton _)
    rw [lorentzInner_apply] at this
    norm_num [Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
      Matrix.head_cons] at this

/-- **Control 2, lightlike pair: the light cone is on the same side in both vocabularies.**
The origin and `(1, 1, 0, 0)` have zero interval. The pair is in neither relation: the
strict `> 0` of `causalComplement` excludes it, and the closed `≤ 0` of `MinkowskiPrecedes`
makes the two events causally related. (The review's `≥ 0` mutant of `causalComplement`
admits this pair and so breaks the iff; that mutant is a META probe receipt only.) -/
theorem null_pair_not_separated :
    ¬ ({![1, 1, 0, 0]} : Set MinkowskiSpace) ⊆ causalComplement {0} ∧
      ¬ SpacelikeSeparatedRegions ({0} : Set MinkowskiSpace) {![1, 1, 0, 0]} := by
  have hq : lorentzInner (![1, 1, 0, 0] - 0 : MinkowskiSpace) (![1, 1, 0, 0] - 0) = 0 := by
    rw [lorentzInner_apply]
    norm_num [Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons, Matrix.head_cons]
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have := h (Set.mem_singleton _) 0 (Set.mem_singleton _)
    rw [hq] at this
    exact lt_irrefl _ this
  · have hs := h 0 (Set.mem_singleton _) ![1, 1, 0, 0] (Set.mem_singleton _)
    have := (spacelikeSeparated_iff_lorentz _ _).1 hs
    rw [lorentzInner_sub_self_comm, hq] at this
    exact lt_irrefl _ this

-- Inline sanity checks (Core Principle 6).
#check @spacelikeSeparated_iff_lorentz
#check @subset_causalComplement_iff
#check @rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions

/-- A spatially displaced pair (s793's witness) is in the causal complement, read through
the bridge: the non-degenerate side of the iff, instantiated. -/
example : ({![0, 1, 0, 0]} : Set MinkowskiSpace) ⊆ causalComplement {0} := by
  refine (subset_causalComplement_iff _ _).2 ?_
  intro x hx y hy
  rw [Set.mem_singleton_iff] at hx hy
  subst hx
  subst hy
  exact spacelikeSeparated_spatial_displacement

/-- The double-cone result at `a = 1`, a concrete instance. -/
example : SpacelikeSeparatedRegions (rightDoubleCone 1) (leftDoubleCone 1) :=
  (rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions one_pos).2.2

-- ============================================================
-- Mechanical-honesty guards: every declaration here rests on Lean's three standard
-- axioms alone (no project axiom, no sorry).
assert_pure_kernel spacelikeSeparated_iff_lorentz
assert_pure_kernel subset_causalComplement_iff
assert_pure_kernel rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions
assert_pure_kernel timelike_pair_disjoint_not_causalComplement
assert_pure_kernel null_pair_not_separated
-- ============================================================

end PhysProof
