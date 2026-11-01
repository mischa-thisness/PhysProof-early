/- @dashboard
id: qd_causal_records
label: QD Causal Records
phase: 9
difficulty: easy
blocks: digital_physics
blockedBy: qd_objectivity_bound, causal_set
desc: Records respect causal structure — the discrete twin of the objectivity bound. A record of an event can exist only in its causal future, so any set of record-holding sites is bounded by the future's cardinality, and two spacelike (incomparable) record-holders of the same event force a strict common cause in their joint past.
relevance: Completes the relativity thread of the s841 arc over the Pregeometry causal-set stack. Where ObjectivityBound.lean caps observer count by the continuum Bekenstein budget 2πRE, this module caps it by the order-theoretic budget |causalFuture e| — the same objectivity-is-bounded shape in discrete currency. The strict-common-cause theorem is the no-conspiracy statement: causally disconnected witnesses agree only because a genuine common cause precedes both.
diffRationale: Easy. Pure Finset/order reasoning over the existing CausalSet API; the only care is keeping every hypothesis load-bearing (the antichain condition earns its place in the strict-common-cause theorem, not in the counting bound).
ref: Bombelli, Lee, Meyer & Sorkin (1987), Zurek (2009), Reichenbach (1956)
url: https://en.wikipedia.org/wiki/Causal_sets
links:
  - Bombelli, Lee, Meyer & Sorkin, Space-time as a causal set | https://doi.org/10.1103/PhysRevLett.59.521 | paper
  - Zurek, Quantum Darwinism (2009) | https://doi.org/10.1038/nphys1202 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-15
---
# Causal Records: objectivity lives in the causal future

Quantum Darwinism's observers read records from environment fragments;
in a causal-set spacetime, a record of event e can only sit at a site
that e can influence — the causal future. Two consequences, both
genuine:

1. **Counting**: any set of record-holding sites injects into
   `causalFuture e`, so a finite causal future admits finitely many
   record-holders — the discrete twin of the Bekenstein cap in
   `ObjectivityBound.lean`.
2. **Common cause**: two INCOMPARABLE (spacelike) record-holders of
   the same event force the event STRICTLY below both — causally
   disconnected witnesses agree because a common cause precedes them,
   never by conspiracy.

## What this is NOT (non-claims)

1. `HoldsRecordOf` is a modeling DEFINITION — "records require causal
   contact" (no superluminal records) is the physical premise it
   encodes; the module states it openly rather than deriving it.
2. No Lorentzian-manifold claim: this is order theory on the discrete
   `CausalSet` API. The continuum embedding question is the
   Hauptvermutung (`FaithfulEmbedding.lean`), untouched here.
3. This module does NOT touch the opaque axiom
   `bekenstein_constrains_causet_size` (`CausalSet.lean`), whose
   docstring names the same missing region-(R,E) glue the continuum
   bound's `hBek` premise makes explicit. The two bounds meet only at
   the interpretation layer.
-/

/- NARRATIVE
The discrete half of the s841 objectivity arc. Over the Pregeometry causal-set
API (a partial order with locally finite intervals), the module defines
"site s holds a record of event e" as causal precedence e ≤ s and proves the
two theorems that make objectivity a causal-structure phenomenon: any finite
set of record-holding sites has cardinality at most |causalFuture e| (the
order-theoretic twin of the Bekenstein cap on observers), and two spacelike
record-holders of one event force the event strictly into both pasts — the
common-cause theorem, where the incomparability hypotheses do real work
(they upgrade ≤ to <). A four-point probe on Fin 2 × Fin 2 instantiates
every hypothesis by `decide`, keeping the module honest about
non-vacuity.
-/

/- PLAIN
News can only reach places the event itself could reach: a record is a
downstream ripple. So the number of places holding the news is capped by the
size of the downstream region — a small watershed feeds few villages. And if
two villages that have never exchanged a single messenger both tell the same
story, the story's source must sit strictly upstream of both: agreement
without contact means a common cause, not coincidence.
confidence: 85
breaks: "downstream" suggests a flowing metric; a causal set has only the
order relation, no distances — and the record definition deliberately counts
POSSIBLE record sites (causal contact), not sites that actually recorded.
-/

import PhysProof.Foundations.Pregeometry.CausalSet
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

open PhysProof.Pregeometry

/-! ## Part I: Records as causal precedence -/

/-- Site `s` holds a record of event `e`: the event causally precedes
the site. This is the modeling definition of "no superluminal records"
— information about `e` can sit only where `e` could have propagated.
A definition, stated openly as such (see the module non-claims). -/
def HoldsRecordOf {C : Type*} [CausalSet C] (s e : C) : Prop := e ≤ s

/-- Record-holding is decidable whenever the causal order is. -/
instance {C : Type*} [CausalSet C] [DecidableLE C] (s e : C) :
    Decidable (HoldsRecordOf s e) :=
  inferInstanceAs (Decidable (e ≤ s))

/-- Records live in the causal future: a record-holding site is a
member of `causalFuture e`. -/
theorem records_in_causalFuture {C : Type*} [CausalSet C]
    [Fintype C] [DecidableLE C] {e s : C}
    (h : HoldsRecordOf s e) : s ∈ causalFuture e :=
  Finset.mem_filter.mpr ⟨Finset.mem_univ _, h⟩

/-! ## Part II: The counting bound (discrete twin of the Bekenstein cap) -/

/-- **Record-holders are bounded by the causal future's cardinality.**

Any finite set of sites all holding records of `e` injects into
`causalFuture e`. In particular a FINITE causal future admits only
finitely many record-holding sites — the order-theoretic twin of
`objectivity_finite_in_bounded_region`: there the ceiling is the
region's Bekenstein budget 4πRE; here it is |causalFuture e|.

(The mutual-spacelikeness of independent observers is deliberately NOT
a hypothesis: the counting bound holds for ANY record-holder set, and
adding an unused antichain binder would be a cosmetic hypothesis. The
antichain condition does real work in Part III.) -/
theorem recordHolders_card_le_causalFuture_card {C : Type*} [CausalSet C]
    [Fintype C] [DecidableLE C] (e : C) (S : Finset C)
    (hrec : ∀ s ∈ S, HoldsRecordOf s e) :
    S.card ≤ (causalFuture e).card :=
  Finset.card_le_card (fun s hs => records_in_causalFuture (hrec s hs))

/-! ## Part III: The common-cause theorem (spacelike agreement) -/

/-- **Spacelike record-holders force a strict common cause.**

If `s` and `t` are incomparable (neither causally reaches the other —
"spacelike") and both hold records of `e`, then `e` lies STRICTLY
below both. The incomparability hypotheses are load-bearing: they
upgrade `e ≤ s` to `e < s` (were `e = s`, the record `e ≤ t` would
read `s ≤ t`, contradicting spacelikeness — and symmetrically).

This is the causal-set form of Reichenbach's common-cause principle
for quantum-Darwinist objectivity: two witnesses that cannot have
coordinated agree about `e` only because `e` itself precedes both. -/
theorem spacelike_records_strict_common_cause {C : Type*} [CausalSet C]
    {e s t : C}
    (hst : ¬ s ≤ t) (hts : ¬ t ≤ s)
    (hs : HoldsRecordOf s e) (ht : HoldsRecordOf t e) :
    e < s ∧ e < t := by
  constructor
  · exact lt_of_le_of_ne hs (fun h => hst (h ▸ ht))
  · exact lt_of_le_of_ne ht (fun h => hts (h ▸ hs))

/-! ## Part IV: Probe — every hypothesis instantiated by `decide`

The four-point causal set `Fin 2 × Fin 2` under the product order:
`(0,0)` precedes both `(1,0)` and `(0,1)`, which are incomparable
(spacelike). Non-vacuity of Part III's hypothesis set is decidable. -/

/-- The four-point diamond is a causal set (product order on
`Fin 2 × Fin 2`; local finiteness via `Prod.instLocallyFiniteOrder`). -/
instance : CausalSet (Fin 2 × Fin 2) := { countable := inferInstance }

/-- Decidable causal order on the diamond (componentwise). -/
instance : DecidableLE (Fin 2 × Fin 2) :=
  fun a b => decidable_of_iff _ (Prod.le_def).symm

/-- The common-cause theorem fires on the four-point diamond:
(1,0) and (0,1) are spacelike, both hold records of (0,0), and the
conclusion places (0,0) strictly below both. -/
example :
    ((0, 0) : Fin 2 × Fin 2) < (1, 0) ∧ ((0, 0) : Fin 2 × Fin 2) < (0, 1) :=
  spacelike_records_strict_common_cause
    (by decide) (by decide) (by decide) (by decide)

/-- The counting bound fires on the same diamond: the two spacelike
record-holders of (0,0) number no more than |causalFuture (0,0)| = 4. -/
example :
    ({((1, 0) : Fin 2 × Fin 2), ((0, 1) : Fin 2 × Fin 2)} : Finset (Fin 2 × Fin 2)).card ≤
      (causalFuture ((0, 0) : Fin 2 × Fin 2)).card :=
  recordHolders_card_le_causalFuture_card _ _ (by decide)

-- Type-check verification
#check @HoldsRecordOf
#check @records_in_causalFuture
#check @recordHolders_card_le_causalFuture_card
#check @spacelike_records_strict_common_cause

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.records_in_causalFuture
assert_no_sorry QuantumDarwinism.recordHolders_card_le_causalFuture_card
assert_no_sorry QuantumDarwinism.spacelike_records_strict_common_cause
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards (session 842). Order theory only — nothing in
-- this module touches a project axiom, a sorry, or native_decide.
namespace PhysProof.QuantumDarwinism
assert_pure_kernel records_in_causalFuture
assert_pure_kernel recordHolders_card_le_causalFuture_card
assert_pure_kernel spacelike_records_strict_common_cause
end PhysProof.QuantumDarwinism
-- ============================================================
