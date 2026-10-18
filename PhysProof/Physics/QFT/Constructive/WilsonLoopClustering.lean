/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: wilson_loop_clustering
label: Rectangular Wilson loops as a certified M2 observable class
phase: 4
difficulty: medium
blocks:
blockedBy: rectangle_expectation, wilson_plaquette_graph, rectangle_haar_point, loop_observable_nondegenerate
desc: Brick 2 of the finite-volume M2 programme. The rectangular I×J Wilson loop observable of RectangleExpectation is certified as a member of the observable class the strong-coupling clustering engine (WilsonStrongCouplingDecay.abs_covariance_four_exponential) consumes, with every hypothesis of the engine discharged from the published geometry — a Finset link support of cardinality at most 2(I+J), Mathlib DependsOn locality on that support, closed-walk gauge invariance under every site gauge, Borel measurability and the two-sided bound |W| ≤ 1 — and the two loop–loop covariance bounds instantiated with K = 2(I+J). The exponent variable is the plaquette-graph separation cutoff SeparatedAt, supplied as a HYPOTHESIS. NOT claimed — nonzero covariance, any lower bound, area law, perimeter law, string tension, Creutz-ratio behaviour, positivity of W(I,J), lattice-distance decay (SeparatedAt is a hypothesis; conversion from siteDistSup belongs to claude-wilson-lattice-separation-2026-10-16), infinite-volume or continuum limit, mass gap, d ≠ 4 (general d belongs to claude-wilson-decay-general-2026-10-16), gauge invariance of open paths (false: WilsonOpenPathSelection.loopObservable_siteCenterGauge).
relevance: The engine of WilsonStrongCouplingDecay was exercised only on single full plaquettes (four-link supports). This module shows the same engine accepts rectangles of any extent with no new mathematics, and records the vacuity boundary explicitly — at μ = ν, I = 0 or J = 0 the rectangle holonomy is identically 1 so every covariance bound holds trivially (covariance 0), and at N = 0 the observable is identically 0 — so that the bound can only be read as evidence of decay on the nonconstant control, a 2×1 SU(2) pair on the side-four four-dimensional torus with positive individual variances and |cov| ≤ 3/10 at β = 1/320.
diffRationale: Medium. Every ingredient is a verified in-house theorem applied in the engine's vocabulary; the care is in not overclaiming (the M1 lesson: all-rectangle positivity was false at W(5,5)), in the honest support bound (the Finset can be strictly smaller than the list length), and in the kernel cost of the finite touching-set disjointness decide on 1536 plaquettes.
ref: WilsonStrongCouplingDecay.lean; WilsonStrongCouplingExample.lean; WilsonTorusNondegenerate.lean; WilsonOpenPathSelection.lean; WilsonReflectedRectangle.lean; WilsonRectangleAudit.lean; RectangleHaarPoint.lean; RectangleExpectation.lean; LatticeRectangle.lean
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-16
---
# Rectangular Wilson loops as a certified M2 observable class

The strong-coupling clustering engine `abs_covariance_four_exponential`
accepts any pair of bounded measurable observables that depend only on
disjoint, graph-separated finite link supports. This module certifies the
rectangular Wilson loop observable `loopObservable (rectangleLoop x μ ν I J)`
as such an observable and instantiates the engine with `K = 2(I+J)`.

**Support.** `walkEdges l` is the `Finset` of links an oriented edge list
reads (orientation and multiplicity forgotten); `rectangleEdges` is this
for the rectangle. Its cardinality is at most `2(I+J)` — at most, because
at `μ = ν` the two legs coincide and for `I ≥ L` or `J ≥ L` the torus wraps
the loop onto itself.

**Locality.** `loopHolonomy_eq_of_eqOn` re-typed as Mathlib's `DependsOn`.

**Gauge invariance.** For a closed walk `loopHolonomy_siteGauge` conjugates
the holonomy by `g a`, and the genuine matrix trace is conjugation invariant.
The closedness hypothesis is load-bearing: the open-path statement is FALSE
(`WilsonOpenPathSelection.loopObservable_siteCenterGauge`).

**Clustering.** `abs_covariance_rectangles_exponential` and `_uniform` are
the engine with `K = 2(I+J)` and `MF = MG = 1`. The exponent variable `m` is
the plaquette-graph cutoff `SeparatedAt`, supplied as a hypothesis.

**Vacuity boundary.** At `μ = ν` (and at `I = 0`, `J = 0`) the holonomy is
identically `1`, so the observable is the constant `1` (for `N > 0`) and
every covariance is `0`; at `N = 0` the observable is identically `0`.
The bound is evidence of decay only on nonconstant observables, which the
2×1 SU(2) control on the side-four four-dimensional torus supplies.

**Not claimed.** Nonzero covariance, any lower bound, area law, perimeter
law, string tension, Creutz-ratio behaviour, positivity of `W(I,J)`,
lattice-distance decay (the conversion from `siteDistSup` to `SeparatedAt`
is the separate brick `claude-wilson-lattice-separation-2026-10-16`, on
branch `claude/wilson-lattice-separation` (commit 2a60bf4f9), not in main;
cited by name, not imported), infinite-volume or continuum limit, mass gap,
`d ≠ 4` (general `d` belongs to `claude-wilson-decay-general-2026-10-16`),
and gauge invariance of open paths.
-/

import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecay
import PhysProof.Physics.QFT.Constructive.WilsonOpenPathSelection
import PhysProof.Physics.QFT.Constructive.WilsonReflectedRectangle
import PhysProof.Physics.QFT.Constructive.RectangleHaarPoint
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Rectangular Wilson loops as a certified M2 observable class

The rectangular Wilson loop observable of any extent `I × J` is a bounded,
Borel-measurable, closed-walk gauge-invariant observable that depends only
on a finite link support of cardinality at most `2(I+J)`. The existing
four-dimensional strong-coupling clustering engine therefore bounds the
covariance of two such loops with disjoint, graph-separated supports by an
explicit prefactor times an exponential in the plaquette-graph separation
cutoff `m`, which is a hypothesis of the theorem.

The bound is an upper bound on `|covariance|` only. At `μ = ν`, `I = 0` or
`J = 0` the rectangle holonomy is identically one, so the covariance is zero
and the bound holds trivially; at gauge rank `N = 0` the observable is
identically zero. The explicit control is a `2 × 1` SU(2) pair on the
side-four four-dimensional torus with positive individual variances.

Not claimed: nonzero covariance, any lower bound, area law, perimeter law,
string tension, Creutz-ratio behaviour, positivity of `W(I,J)`,
lattice-distance decay (`SeparatedAt` is a hypothesis; the conversion from
`siteDistSup` belongs to `claude-wilson-lattice-separation-2026-10-16`),
infinite-volume or continuum limit, mass gap, `d ≠ 4` (general `d` belongs
to `claude-wilson-decay-general-2026-10-16`), gauge invariance of open paths
(false: `WilsonOpenPathSelection.loopObservable_siteCenterGauge`).
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonLoopClustering

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs ActivatedPlaquette
open LatticeRectangle WilsonPlaquetteGraph WilsonActivatedConnectivity
open WilsonActivatedConnectionBound WilsonCovarianceComparison WilsonTorusGauge
open WilsonStrongCouplingDecay WilsonOpenPathSelection WilsonReflectedRectangle
open WilsonRectangleAudit WilsonTorusNondegenerate

variable {N d L : ℕ}

/-! ## Step 1 — the finite link support of a walk -/

/-- The finite set of links an oriented edge list reads, with orientation and
multiplicity forgotten. This is the support vocabulary the clustering engine
consumes (`Finset (Edge d L)`, coerced to a `Set` for `DependsOn`). -/
def walkEdges (l : List (Edge d L × Bool)) : Finset (Edge d L) :=
  (l.map Prod.fst).toFinset

/-- Membership in the support: a link is read by the walk iff it is the
underlying link of some listed entry, in either orientation. -/
theorem mem_walkEdges {l : List (Edge d L × Bool)} {e : Edge d L} :
    e ∈ walkEdges l ↔ ∃ eb ∈ l, eb.1 = e := by
  simp [walkEdges, List.mem_map]

/-- Every listed link lies in the support. -/
theorem fst_mem_walkEdges {l : List (Edge d L × Bool)} {eb : Edge d L × Bool}
    (h : eb ∈ l) : eb.1 ∈ walkEdges l :=
  mem_walkEdges.mpr ⟨eb, h, rfl⟩

/-- The support has at most as many links as the list has entries. -/
theorem card_walkEdges_le (l : List (Edge d L × Bool)) :
    (walkEdges l).card ≤ l.length := by
  unfold walkEdges
  exact (List.toFinset_card_le (l.map Prod.fst)).trans (by simp)

/-- The finite link support of the `I × J` rectangle based at `x` in the
`(μ, ν)` plane. -/
def rectangleEdges (x : Site d L) (μ ν : Fin d) (I J : ℕ) : Finset (Edge d L) :=
  walkEdges (rectangleLoop x μ ν I J)

/-- Membership in the rectangle support, `mem_walkEdges` specialised to
`rectangleLoop`: a link lies in `rectangleEdges x μ ν I J` iff some entry of
the rectangle walk traverses it, in either orientation. -/
theorem mem_rectangleEdges {x : Site d L} {μ ν : Fin d} {I J : ℕ} {e : Edge d L} :
    e ∈ rectangleEdges x μ ν I J ↔ ∃ eb ∈ rectangleLoop x μ ν I J, eb.1 = e :=
  mem_walkEdges

/-- **Support bound `≤ 2(I+J)`**, and only `≤`: the list has exactly `2(I+J)`
entries (`rectangleLoop_length`), but the `Finset` support can be strictly
smaller. At `μ = ν` the two forward legs together and the two reversed legs
together each traverse exactly the links `{(shiftBy x μ k, μ) : k < I + J}`,
so the support is that set and has at most `I + J` links; and for `I ≥ L` or
`J ≥ L` the periodic torus wraps the loop onto itself. The engine only needs
the upper bound. -/
theorem card_rectangleEdges_le (x : Site d L) (μ ν : Fin d) (I J : ℕ) :
    (rectangleEdges x μ ν I J).card ≤ 2 * (I + J) :=
  (card_walkEdges_le _).trans (by rw [rectangleLoop_length])

/-! ## Step 2 — locality in the engine's vocabulary -/

/-- The holonomy of a walk depends only on the configuration at its links
(Mathlib `DependsOn` on the `Finset` support). -/
theorem loopHolonomy_dependsOn_walkEdges (l : List (Edge d L × Bool)) :
    DependsOn (fun U : ConfigSpace N (Edge d L) => loopHolonomy U l)
      (walkEdges l : Set (Edge d L)) := by
  intro U V h
  exact loopHolonomy_eq_of_eqOn (walkEdges l : Set (Edge d L)) U V (fun e he => h e he) l
    (fun eb heb => Finset.mem_coe.mpr (fst_mem_walkEdges heb))

/-- The normalized real trace of a walk depends only on its link support. -/
theorem loopObservable_dependsOn_walkEdges (l : List (Edge d L × Bool)) :
    DependsOn (loopObservable (N := N) l) (walkEdges l : Set (Edge d L)) := by
  intro U V h
  have hh : loopHolonomy U l = loopHolonomy V l := loopHolonomy_dependsOn_walkEdges l h
  unfold loopObservable
  rw [hh]

/-- The rectangle observable depends only on the rectangle's link support. -/
theorem rectangleObservable_dependsOn (x : Site d L) (μ ν : Fin d) (I J : ℕ) :
    DependsOn (loopObservable (N := N) (rectangleLoop x μ ν I J))
      (rectangleEdges x μ ν I J : Set (Edge d L)) :=
  loopObservable_dependsOn_walkEdges _

/-! ## Step 3 — closed-walk gauge invariance -/

/-- **Gauge invariance of a closed walk.** The holonomy of a walk from `a` to
`a` is conjugated by `g a` (`loopHolonomy_siteGauge`), and the genuine matrix
trace is conjugation invariant.

The closedness hypothesis `IsWalk l a a` is load-bearing. For an open walk
with distinct endpoints the statement is FALSE: a centre gauge at one endpoint
negates the SU(2) observable
(`WilsonOpenPathSelection.loopObservable_siteCenterGauge`), and even the
affine `1 + W` fails (`WilsonOpenPathSelection.affine_openPath_not_gaugeInvariant`).
Those refutations are cited, not restated. -/
theorem loopObservable_siteGauge_of_closed (g : Site d L → GaugeGroup N)
    (U : ConfigSpace N (Edge d L)) (l : List (Edge d L × Bool))
    {a : Site d L} (hwalk : IsWalk l a a) :
    loopObservable (N := N) l (siteGauge g U) = loopObservable (N := N) l U := by
  unfold loopObservable
  rw [loopHolonomy_siteGauge g U l hwalk, trace_gauge_conjugate]

/-- Every rectangle is a closed walk, hence gauge invariant under every site gauge. -/
theorem rectangleObservable_siteGauge (g : Site d L → GaugeGroup N)
    (U : ConfigSpace N (Edge d L)) (x : Site d L) (μ ν : Fin d) (I J : ℕ) :
    loopObservable (N := N) (rectangleLoop x μ ν I J) (siteGauge g U) =
      loopObservable (N := N) (rectangleLoop x μ ν I J) U :=
  loopObservable_siteGauge_of_closed g U _ (rectangleLoop_isClosed x μ ν I J)

/-! ## Step 4 — measurability and bounds, restated for the engine -/

/-- The rectangle observable is Borel measurable (it is continuous). The
`[NeZero L]` is what makes `Edge d L` finite, hence the Borel instance exists. -/
theorem measurable_rectangleObservable [NeZero L] (x : Site d L) (μ ν : Fin d) (I J : ℕ) :
    Measurable (loopObservable (N := N) (rectangleLoop x μ ν I J)) :=
  (continuous_loopObservable _).measurable

/-- The rectangle observable is bounded by one in absolute value, pointwise. -/
theorem abs_rectangleObservable_le_one (x : Site d L) (μ ν : Fin d) (I J : ℕ)
    (U : ConfigSpace N (Edge d L)) :
    |loopObservable (N := N) (rectangleLoop x μ ν I J) U| ≤ 1 :=
  abs_loopObservable_le_one _ U

/-- The mean entering the covariance is literally the published `wilsonW`. -/
theorem integral_rectangleObservable_eq_wilsonW [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) (I J : ℕ) :
    (∫ U, loopObservable (N := N) (rectangleLoop x μ ν I J) U ∂wilsonGibbs P β) =
      wilsonW (N := N) P β x μ ν I J := rfl

/-! ## Step 5 — loop–loop covariance clustering in four dimensions

`SeparatedAt S T m` (`WilsonActivatedConnectionBound`) is the plaquette-graph
separation cutoff: every plaquette touching `S` is at extended graph distance
at least `m` from every plaquette touching `T`. It is a HYPOTHESIS here, not
a quantity derived from lattice distance. The lattice-distance supplier
(`separatedAt_of_siteDist`) is the separate brick
`claude-wilson-lattice-separation-2026-10-16`, on branch
`claude/wilson-lattice-separation` (commit 2a60bf4f9), not in main; it is
cited by name, not imported. At `m = 0` the hypothesis is trivially true and
the bound degrades to the prefactor. -/

/-- **Exponential clustering of two rectangular loops**, positive coupling
`0 < β < 1/80`, with the engine's constants and `K = 2(I+J)`.

NOT claimed: nonzero covariance, any lower bound, area law, perimeter law,
string tension, Creutz-ratio behaviour, positivity of `W(I,J)`,
lattice-distance decay (`SeparatedAt` is a hypothesis), infinite-volume or
continuum limit, mass gap, `d ≠ 4`. At `μ = ν`, `I = 0` or `J = 0` the
left-hand side is `0` (`covariance_rectangle_self_eq_zero`); at `N = 0` the
observables vanish identically. -/
theorem abs_covariance_rectangles_exponential [NeZero L]
    (x y : Site 4 L) (μ ν μ' ν' : Fin 4) (I J I' J' : ℕ)
    (hST : Disjoint (rectangleEdges x μ ν I J) (rectangleEdges y μ' ν' I' J'))
    (m : ℕ) (hsep : SeparatedAt (rectangleEdges x μ ν I J) (rectangleEdges y μ' ν' I' J') m)
    {β : ℝ} (hβ : 0 < β) (hβsmall : β < 1 / 80) :
    |covariance (loopObservable (N := N) (rectangleLoop x μ ν I J))
        (loopObservable (N := N) (rectangleLoop y μ' ν' I' J'))
        (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      (12 * ((2 * (I + J) : ℕ) : ℝ) * activationBound (2 * β) /
        (1 - 20 * activationBound (2 * β))) * Real.exp (-decayRate β * (m : ℝ)) := by
  have h := abs_covariance_four_exponential (N := N) _ _ hST m hsep (K := 2 * (I + J))
    (card_rectangleEdges_le x μ ν I J) hβ hβsmall
    (measurable_rectangleObservable _ _ _ _ _) (measurable_rectangleObservable _ _ _ _ _)
    (rectangleObservable_dependsOn _ _ _ _ _) (rectangleObservable_dependsOn _ _ _ _ _)
    zero_le_one zero_le_one (abs_rectangleObservable_le_one _ _ _ _ _)
    (abs_rectangleObservable_le_one _ _ _ _ _)
  simpa only [one_mul] using h

/-- **Uniform clustering on `[0, 1/160]`**, zero coupling included, with the
engine's uniform constants `3K/5`, rate `log 2`, and `K = 2(I+J)`.

The same non-claims as `abs_covariance_rectangles_exponential` apply. -/
theorem abs_covariance_rectangles_uniform [NeZero L]
    (x y : Site 4 L) (μ ν μ' ν' : Fin 4) (I J I' J' : ℕ)
    (hST : Disjoint (rectangleEdges x μ ν I J) (rectangleEdges y μ' ν' I' J'))
    (m : ℕ) (hsep : SeparatedAt (rectangleEdges x μ ν I J) (rectangleEdges y μ' ν' I' J') m)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160) :
    |covariance (loopObservable (N := N) (rectangleLoop x μ ν I J))
        (loopObservable (N := N) (rectangleLoop y μ' ν' I' J'))
        (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      (3 * ((2 * (I + J) : ℕ) : ℝ) / 5) * Real.exp (-Real.log 2 * (m : ℝ)) := by
  have h := abs_covariance_four_uniform (N := N) _ _ hST m hsep (K := 2 * (I + J))
    (card_rectangleEdges_le x μ ν I J) hβ hβsmall
    (measurable_rectangleObservable _ _ _ _ _) (measurable_rectangleObservable _ _ _ _ _)
    (rectangleObservable_dependsOn _ _ _ _ _) (rectangleObservable_dependsOn _ _ _ _ _)
    zero_le_one zero_le_one (abs_rectangleObservable_le_one _ _ _ _ _)
    (abs_rectangleObservable_le_one _ _ _ _ _)
  simpa only [one_mul] using h

/-! ## Step 6a — the vacuity boundary, stated at the observable level

`WilsonRectangleAudit.wilsonW_self` records at the measure level that the
`μ = ν` "rectangle" has expectation exactly one. Here the same fact is lifted
to the holonomy and the observable, so that the resulting covariance zero is
explicit: every Step 5 bound at `μ = ν` is satisfied trivially, not as
evidence of decay. The same holds at `I = 0` and `J = 0`
(`loopHolonomy_rectangle_I_zero`, `loopHolonomy_rectangle_zero_J`). This is
the M1 lesson: all-rectangle positivity was false at `W(5,5)`, and the
`μ = ν` clause there was vacuous. -/

/-- **μ = ν: the rectangle holonomy is the identity**, for every configuration,
base site, extents and gauge rank. The two legs backtrack along the same line. -/
theorem loopHolonomy_rectangle_self (U : ConfigSpace N (Edge d L)) (x : Site d L)
    (μ : Fin d) (I J : ℕ) : loopHolonomy U (rectangleLoop x μ μ I J) = 1 := by
  have key : forwardLeg x μ I ++ forwardLeg (shiftBy x μ I) μ J =
      forwardLeg x μ J ++ forwardLeg (shiftBy x μ J) μ I := by
    rw [← forwardLeg_add, ← forwardLeg_add, Nat.add_comm]
  have hk := congrArg (loopHolonomy U) key
  simp only [loopHolonomy_append] at hk
  simp only [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk]
  rw [hk]
  simp

/-- **Zero width: the holonomy is the identity.** -/
theorem loopHolonomy_rectangle_I_zero (U : ConfigSpace N (Edge d L)) (x : Site d L)
    (μ ν : Fin d) (I : ℕ) : loopHolonomy U (rectangleLoop x μ ν I 0) = 1 := by
  simp [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk, forwardLeg_zero]

/-- **Zero length: the holonomy is the identity.** -/
theorem loopHolonomy_rectangle_zero_J (U : ConfigSpace N (Edge d L)) (x : Site d L)
    (μ ν : Fin d) (J : ℕ) : loopHolonomy U (rectangleLoop x μ ν 0 J) = 1 := by
  simp [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk, forwardLeg_zero]

/-- A loop with identity holonomy at `U` has observable `1` there, for `N > 0`.
At `N = 0` the normalisation `1/N` makes every observable identically `0`. -/
theorem loopObservable_eq_one_of_holonomy_one (hN : 0 < N) (l : List (Edge d L × Bool))
    (U : ConfigSpace N (Edge d L)) (h : loopHolonomy U l = 1) :
    loopObservable (N := N) l U = 1 := by
  have : loopObservable (N := N) l U =
      loopObservable (N := N) ([] : List (Edge d L × Bool)) U := by
    simp only [loopObservable, h, loopHolonomy_nil]
  rw [this, loopObservable_nil hN]

/-- **μ = ν: the observable is the constant `1`** (gauge rank `N > 0`). -/
theorem loopObservable_rectangle_self (hN : 0 < N) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ : Fin d) (I J : ℕ) :
    loopObservable (N := N) (rectangleLoop x μ μ I J) U = 1 :=
  loopObservable_eq_one_of_holonomy_one hN _ U (loopHolonomy_rectangle_self U x μ I J)

/-- **μ = ν: the covariance with anything is zero.** The Step 5 bounds at
`μ = ν` are therefore satisfied trivially — the observable is constant, not
decorrelated. -/
theorem covariance_rectangle_self_eq_zero [NeZero L] (hN : 0 < N) (β : ℝ)
    (x : Site d L) (μ : Fin d) (I J : ℕ) (G : ConfigSpace N (Edge d L) → ℝ) :
    covariance (loopObservable (N := N) (rectangleLoop x μ μ I J)) G
      (wilsonGibbs (torusPlaquettes d L) β) = 0 := by
  haveI := wilsonGibbs_isProbability (N := N) (E := Edge d L) (torusPlaquettes d L) β
  have h : loopObservable (N := N) (rectangleLoop x μ μ I J) = fun _ => (1 : ℝ) :=
    funext fun U => loopObservable_rectangle_self hN U x μ I J
  rw [h]
  exact covariance_const_left 1

/-! ## Step 6b — a nonconstant `2 × 1` SU(2) control on the side-four
four-dimensional torus

Two `2 × 1` rectangles in the `(0, 1)` plane, displaced by two lattice units
in direction `2`. Neither is a single plaquette (six links each, `I = 2`),
`μ ≠ ν`, and both observables take the values `1` and `-1`, so the Step 5
bound is not vacuous on this pair. Changing the displacement to one unit
makes the touching sets overlap and `SeparatedAt … 1` false; the decides
below are the only evidence for the chosen witness. -/

/-- The `2 × 1` rectangle at the origin in the `(0, 1)` plane. -/
def fourRectangleA : List (Edge 4 4 × Bool) :=
  rectangleLoop (![0, 0, 0, 0] : Site 4 4) 0 1 2 1

/-- The same rectangle displaced by two units in direction `2`. -/
def fourRectangleB : List (Edge 4 4 × Bool) :=
  rectangleLoop (![0, 0, 2, 0] : Site 4 4) 0 1 2 1

/-- Each `2 × 1` rectangle has six distinct links: the list length `2(2+1) = 6`
is attained, so this instance of `card_rectangleEdges_le` is sharp. -/
theorem four_rectangle_supports_card :
    (walkEdges fourRectangleA).card = 6 ∧ (walkEdges fourRectangleB).card = 6 := by
  decide

/-- The two six-link supports share no link: every link of rectangle A has
third coordinate `0` and every link of rectangle B has third coordinate `2`.
This is the `Disjoint` hypothesis that `abs_covariance_four_geometric` and
`covariance_zero_coupling` take on the pair. Closed by kernel `decide`. -/
theorem four_rectangle_supports_disjoint :
    Disjoint (walkEdges fourRectangleA) (walkEdges fourRectangleB) := by
  decide

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
-- The side-four four-dimensional torus has 1536 plaquettes; kernel reduction
-- of the two six-link touching sets needs these local limits, as the
-- four-link `four_square_touching_disjoint` already did.
/-- No plaquette touches both rectangle supports. -/
theorem four_rectangle_touching_disjoint :
    Disjoint (touching (walkEdges fourRectangleA)) (touching (walkEdges fourRectangleB)) := by
  decide

set_option maxRecDepth 16384 in
/-- Disjoint touching sets give the positive graph separation cutoff `1`. -/
theorem four_rectangles_separated_one :
    SeparatedAt (walkEdges fourRectangleA) (walkEdges fourRectangleB) 1 := by
  intro p hp r hr
  have hpr : p ≠ r := by
    intro h
    subst r
    exact Finset.disjoint_left.mp four_rectangle_touching_disjoint hp hr
  exact Order.one_le_iff_pos.mpr ((plaqGraph 4 4).edist_pos_of_ne hpr)

/-- The link `(x + e₀, 0)` is traversed exactly once by rectangle A. -/
theorem fourRectangleA_hits :
    hits fourRectangleA ((![1, 0, 0, 0] : Site 4 4), 0) = 1 := by
  decide

/-- The link `(x + e₀, 0)` is traversed exactly once by rectangle B. -/
theorem fourRectangleB_hits :
    hits fourRectangleB ((![1, 0, 2, 0] : Site 4 4), 0) = 1 := by
  decide

/-- Both `2 × 1` observables take the values `1` (at the identity) and `-1`
(after a centre flip on a link each traverses once). This, not the Step 5
bound, is the evidence that the pair is nonconstant. -/
theorem four_rectangle_observables_nonconstant :
    (∃ U V, loopObservable (N := 2) fourRectangleA U ≠
      loopObservable (N := 2) fourRectangleA V) ∧
    (∃ U V, loopObservable (N := 2) fourRectangleB U ≠
      loopObservable (N := 2) fourRectangleB V) := by
  constructor
  · refine ⟨1, centerFlip ((![1, 0, 0, 0] : Site 4 4), 0) * 1, ?_⟩
    rw [loopObservable_centerFlip_mul _ _ (by rw [fourRectangleA_hits]; exact odd_one),
      loopObservable_one (by decide)]
    norm_num
  · refine ⟨1, centerFlip ((![1, 0, 2, 0] : Site 4 4), 0) * 1, ?_⟩
    rw [loopObservable_centerFlip_mul _ _ (by rw [fourRectangleB_hits]; exact odd_one),
      loopObservable_one (by decide)]
    norm_num

/-- Positive individual variances at every real coupling. -/
theorem four_rectangle_variance_pos (β : ℝ) :
    0 < variance (loopObservable (N := 2) fourRectangleA) (wilsonGibbs (torusPlaquettes 4 4) β) ∧
    0 < variance (loopObservable (N := 2) fourRectangleB) (wilsonGibbs (torusPlaquettes 4 4) β) :=
  ⟨variance_wilsonGibbs_pos_of_nonconstant _ β _ (continuous_loopObservable _)
      four_rectangle_observables_nonconstant.1,
    variance_wilsonGibbs_pos_of_nonconstant _ β _ (continuous_loopObservable _)
      four_rectangle_observables_nonconstant.2⟩

/-- **|cov| ≤ 3/10 at β = 1/320** for the `2 × 1` pair, from the geometric
engine with `K = 6`, `m = 1`. The bound `1440 q² / (1 − 20 q) ≤ 3/10` is
exactly tight at `q = 1/80`, which is where `activationBound_le_two_mul`
places `q`; only the proved six-plaquettes-per-link incidence bound is used,
no exact touching cardinality. -/
theorem four_rectangle_covariance_le_three_tenths :
    |covariance (loopObservable (N := 2) fourRectangleA) (loopObservable (N := 2) fourRectangleB)
      (wilsonGibbs (torusPlaquettes 4 4) (1 / 320))| ≤ 3 / 10 := by
  let q := activationBound (2 * (1 / 320 : ℝ))
  have hq0 : 0 ≤ q := activationBound_nonneg (by norm_num)
  have hq : q ≤ 1 / 80 := by
    dsimp [q]
    exact (activationBound_le_two_mul _).trans (by norm_num)
  have hden : 0 < 1 - 20 * q := by linarith
  have h := abs_covariance_four_geometric (N := 2)
    (walkEdges fourRectangleA) (walkEdges fourRectangleB)
    four_rectangle_supports_disjoint 1 four_rectangles_separated_one (K := 6)
    four_rectangle_supports_card.1.le (by norm_num : (0 : ℝ) ≤ 1 / 320) (by norm_num)
    (continuous_loopObservable _).measurable (continuous_loopObservable _).measurable
    (loopObservable_dependsOn_walkEdges _) (loopObservable_dependsOn_walkEdges _)
    (by norm_num : (0 : ℝ) ≤ 1) (by norm_num : (0 : ℝ) ≤ 1)
    (abs_loopObservable_le_one _) (abs_loopObservable_le_one _)
  apply h.trans
  change 1 * 1 * (12 * (6 : ℝ) * q / (1 - 20 * q)) * (20 * q) ^ 1 ≤ 3 / 10
  rw [pow_one]
  have he : 1 * 1 * (12 * (6 : ℝ) * q / (1 - 20 * q)) * (20 * q) =
      1440 * (q * q) / (1 - 20 * q) := by ring
  rw [he, div_le_iff₀ hden]
  have hq2 : q * q ≤ (1 / 80 : ℝ) * (1 / 80) := mul_self_le_mul_self hq0 hq
  nlinarith

/-- **A concrete M2 witness in the rectangle class**: two separated, local,
gauge-invariant, bounded, continuous, individually fluctuating `2 × 1` SU(2)
loops with a nontrivial covariance bound at positive coupling. No positivity
of `W` and no nonzero covariance is part of the conjunction. -/
theorem four_rectangle_m2_witness :
    (0 : ℝ) < 1 / 320 ∧
    (walkEdges fourRectangleA).card = 6 ∧
    (walkEdges fourRectangleB).card = 6 ∧
    Disjoint (walkEdges fourRectangleA) (walkEdges fourRectangleB) ∧
    SeparatedAt (walkEdges fourRectangleA) (walkEdges fourRectangleB) 1 ∧
    Continuous (loopObservable (N := 2) fourRectangleA) ∧
    Continuous (loopObservable (N := 2) fourRectangleB) ∧
    DependsOn (loopObservable (N := 2) fourRectangleA) (walkEdges fourRectangleA : Set (Edge 4 4)) ∧
    DependsOn (loopObservable (N := 2) fourRectangleB) (walkEdges fourRectangleB : Set (Edge 4 4)) ∧
    (∀ U, |loopObservable (N := 2) fourRectangleA U| ≤ 1) ∧
    (∀ U, |loopObservable (N := 2) fourRectangleB U| ≤ 1) ∧
    (∀ g U, loopObservable (N := 2) fourRectangleA (siteGauge g U) =
      loopObservable (N := 2) fourRectangleA U) ∧
    (∀ g U, loopObservable (N := 2) fourRectangleB (siteGauge g U) =
      loopObservable (N := 2) fourRectangleB U) ∧
    0 < variance (loopObservable (N := 2) fourRectangleA)
      (wilsonGibbs (torusPlaquettes 4 4) (1 / 320)) ∧
    0 < variance (loopObservable (N := 2) fourRectangleB)
      (wilsonGibbs (torusPlaquettes 4 4) (1 / 320)) ∧
    |covariance (loopObservable (N := 2) fourRectangleA) (loopObservable (N := 2) fourRectangleB)
      (wilsonGibbs (torusPlaquettes 4 4) (1 / 320))| ≤ 3 / 10 :=
  ⟨by norm_num, four_rectangle_supports_card.1, four_rectangle_supports_card.2,
    four_rectangle_supports_disjoint, four_rectangles_separated_one,
    continuous_loopObservable _, continuous_loopObservable _,
    loopObservable_dependsOn_walkEdges _, loopObservable_dependsOn_walkEdges _,
    abs_loopObservable_le_one _, abs_loopObservable_le_one _,
    fun g U => loopObservable_siteGauge_of_closed g U _ (rectangleLoop_isClosed _ 0 1 2 1),
    fun g U => loopObservable_siteGauge_of_closed g U _ (rectangleLoop_isClosed _ 0 1 2 1),
    (four_rectangle_variance_pos _).1, (four_rectangle_variance_pos _).2,
    four_rectangle_covariance_le_three_tenths⟩

/-! ## Step 6c — zero-coupling control -/

/-- At zero coupling both rectangle observables still fluctuate, but their
covariance is exactly zero: positive variance is not nonzero cross covariance. -/
theorem four_rectangle_zero_coupling_control :
    0 < variance (loopObservable (N := 2) fourRectangleA) (wilsonGibbs (torusPlaquettes 4 4) 0) ∧
    0 < variance (loopObservable (N := 2) fourRectangleB) (wilsonGibbs (torusPlaquettes 4 4) 0) ∧
    covariance (loopObservable (N := 2) fourRectangleA) (loopObservable (N := 2) fourRectangleB)
      (wilsonGibbs (torusPlaquettes 4 4) 0) = 0 := by
  refine ⟨(four_rectangle_variance_pos 0).1, (four_rectangle_variance_pos 0).2, ?_⟩
  exact covariance_zero_coupling _ _ four_rectangle_supports_disjoint
    (continuous_loopObservable _).measurable (continuous_loopObservable _).measurable
    (loopObservable_dependsOn_walkEdges _) (loopObservable_dependsOn_walkEdges _)
    (by norm_num : (0 : ℝ) ≤ 1) (by norm_num : (0 : ℝ) ≤ 1)
    (abs_loopObservable_le_one _) (abs_loopObservable_le_one _)

/-! ## Controls -/

#check @walkEdges
#check @rectangleEdges
#check @card_rectangleEdges_le
#check @rectangleObservable_dependsOn
#check @rectangleObservable_siteGauge
#check @abs_covariance_rectangles_exponential
#check @abs_covariance_rectangles_uniform
#check @covariance_rectangle_self_eq_zero
#check @four_rectangle_m2_witness

/-- The support bound is the list length, as a sanity check of the arithmetic. -/
example (x : Site 4 4) : (rectangleEdges x 0 1 2 1).card ≤ 6 :=
  card_rectangleEdges_le x 0 1 2 1

/-- The `1 × 1` rectangle support has at most four links. -/
example (x : Site 4 4) (μ ν : Fin 4) : (rectangleEdges x μ ν 1 1).card ≤ 4 :=
  card_rectangleEdges_le x μ ν 1 1

/-- The engine's `SeparatedAt … 0` is trivially true: the exponent collapses. -/
example (S T : Finset (Edge 4 4)) : SeparatedAt S T 0 := fun _ _ _ _ => zero_le _

/-- The `2 × 1` support is `rectangleEdges` by definition. -/
example : walkEdges fourRectangleA = rectangleEdges (![0, 0, 0, 0] : Site 4 4) 0 1 2 1 := rfl

/-- The `μ = ν` observable at `N = 2` is the constant one at the identity. -/
example (x : Site 4 4) : loopObservable (N := 2) (rectangleLoop x 1 1 3 2) 1 = 1 :=
  loopObservable_rectangle_self (by decide) 1 x 1 3 2

/-- The two coupling windows of Step 5 are nested as advertised. -/
example : (0 : ℝ) < 1 / 320 ∧ (1 / 320 : ℝ) ≤ 1 / 160 ∧ (1 / 160 : ℝ) < 1 / 80 := by norm_num

assert_no_sorry mem_walkEdges
assert_no_sorry card_walkEdges_le
assert_no_sorry mem_rectangleEdges
assert_no_sorry card_rectangleEdges_le
assert_no_sorry loopHolonomy_dependsOn_walkEdges
assert_no_sorry loopObservable_dependsOn_walkEdges
assert_no_sorry rectangleObservable_dependsOn
assert_no_sorry loopObservable_siteGauge_of_closed
assert_no_sorry rectangleObservable_siteGauge
assert_no_sorry measurable_rectangleObservable
assert_no_sorry abs_rectangleObservable_le_one
assert_no_sorry integral_rectangleObservable_eq_wilsonW
assert_no_sorry abs_covariance_rectangles_exponential
assert_no_sorry abs_covariance_rectangles_uniform
assert_no_sorry loopHolonomy_rectangle_self
assert_no_sorry loopHolonomy_rectangle_I_zero
assert_no_sorry loopHolonomy_rectangle_zero_J
assert_no_sorry loopObservable_eq_one_of_holonomy_one
assert_no_sorry loopObservable_rectangle_self
assert_no_sorry covariance_rectangle_self_eq_zero
assert_no_sorry four_rectangle_supports_card
assert_no_sorry four_rectangle_supports_disjoint
assert_no_sorry four_rectangle_touching_disjoint
assert_no_sorry four_rectangles_separated_one
assert_no_sorry fourRectangleA_hits
assert_no_sorry fourRectangleB_hits
assert_no_sorry four_rectangle_observables_nonconstant
assert_no_sorry four_rectangle_variance_pos
assert_no_sorry four_rectangle_covariance_le_three_tenths
assert_no_sorry four_rectangle_m2_witness
assert_no_sorry four_rectangle_zero_coupling_control

assert_pure_kernel mem_walkEdges
assert_pure_kernel fst_mem_walkEdges
assert_pure_kernel card_walkEdges_le
assert_pure_kernel mem_rectangleEdges
assert_pure_kernel card_rectangleEdges_le
assert_pure_kernel loopHolonomy_dependsOn_walkEdges
assert_pure_kernel loopObservable_dependsOn_walkEdges
assert_pure_kernel rectangleObservable_dependsOn
assert_pure_kernel loopObservable_siteGauge_of_closed
assert_pure_kernel rectangleObservable_siteGauge
assert_pure_kernel measurable_rectangleObservable
assert_pure_kernel abs_rectangleObservable_le_one
assert_pure_kernel integral_rectangleObservable_eq_wilsonW
assert_pure_kernel abs_covariance_rectangles_exponential
assert_pure_kernel abs_covariance_rectangles_uniform
assert_pure_kernel loopHolonomy_rectangle_self
assert_pure_kernel loopHolonomy_rectangle_I_zero
assert_pure_kernel loopHolonomy_rectangle_zero_J
assert_pure_kernel loopObservable_eq_one_of_holonomy_one
assert_pure_kernel loopObservable_rectangle_self
assert_pure_kernel covariance_rectangle_self_eq_zero
assert_pure_kernel four_rectangle_supports_card
assert_pure_kernel four_rectangle_supports_disjoint
assert_pure_kernel four_rectangle_touching_disjoint
assert_pure_kernel four_rectangles_separated_one
assert_pure_kernel fourRectangleA_hits
assert_pure_kernel fourRectangleB_hits
assert_pure_kernel four_rectangle_observables_nonconstant
assert_pure_kernel four_rectangle_variance_pos
assert_pure_kernel four_rectangle_covariance_le_three_tenths
assert_pure_kernel four_rectangle_m2_witness
assert_pure_kernel four_rectangle_zero_coupling_control

#print axioms mem_walkEdges
#print axioms fst_mem_walkEdges
#print axioms card_walkEdges_le
#print axioms mem_rectangleEdges
#print axioms card_rectangleEdges_le
#print axioms loopHolonomy_dependsOn_walkEdges
#print axioms loopObservable_dependsOn_walkEdges
#print axioms rectangleObservable_dependsOn
#print axioms loopObservable_siteGauge_of_closed
#print axioms rectangleObservable_siteGauge
#print axioms measurable_rectangleObservable
#print axioms abs_rectangleObservable_le_one
#print axioms integral_rectangleObservable_eq_wilsonW
#print axioms abs_covariance_rectangles_exponential
#print axioms abs_covariance_rectangles_uniform
#print axioms loopHolonomy_rectangle_self
#print axioms loopHolonomy_rectangle_I_zero
#print axioms loopHolonomy_rectangle_zero_J
#print axioms loopObservable_eq_one_of_holonomy_one
#print axioms loopObservable_rectangle_self
#print axioms covariance_rectangle_self_eq_zero
#print axioms four_rectangle_supports_card
#print axioms four_rectangle_supports_disjoint
#print axioms four_rectangle_touching_disjoint
#print axioms four_rectangles_separated_one
#print axioms fourRectangleA_hits
#print axioms fourRectangleB_hits
#print axioms four_rectangle_observables_nonconstant
#print axioms four_rectangle_variance_pos
#print axioms four_rectangle_covariance_le_three_tenths
#print axioms four_rectangle_m2_witness
#print axioms four_rectangle_zero_coupling_control

end PhysProof.WilsonLoopClustering
