/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: wilson_plaquette_graph
label: The plaquette graph of the periodic lattice, with a proved degree bound
phase: 4
difficulty: medium
blocks:
blockedBy: lattice_rectangle
desc: road-2026-10-07-001 U2 (graph half; docs/M2-PERCOLATION-COMPARISON.md item 2). The genuine plaquettes of the d-dimensional periodic lattice of side L, as (site, μ<ν) pairs mapped INJECTIVELY to the oriented edge 4-tuples that WilsonGibbs consumes, each PROVED to be the 1×1 rectangle loop; the full plaquette family as a Finset with card L^d · C(d,2) and the Wilson–Gibbs measure on it a probability measure; link–plaquette incidence ≤ 2(d−1) and plaquette-graph degree ≤ 4(2(d−1)−1) ≤ 8d, uniform in L, proved from the definitions with no assumed degree; the degree fed to ActivatedPlaquette.degree_weight_lt_one at β < 1/(16d). The bound is attained: degree exactly 4 at d = 2, L = 3 and exactly 20 at d = 4, L = 3 (kernel decide). NOT a correlation-decay theorem: no joint measure, no domination, no path count.
ref: road-2026-10-07-001 U2; docs/M2-PERCOLATION-COMPARISON.md; LatticeRectangle.lean
---
# The plaquette graph of the periodic lattice

Unit **U2** of road `road-2026-10-07-001` asks for "the actual plaquette
adjacency graph with a degree bound", proved from the lattice definitions
and not assumed. This file is that graph half (plan item 2). The trace
half (plan item 1, the normalized `SU(N)` action in `[0,2]`) is a separate
file.

**What is proved.**

* `TorusPlaq d L := Site d L × DirPair d` — a plaquette is a base site and a
  coordinate plane `μ < ν`. `plaqTuple` sends it to the oriented edge
  4-tuple `((x,μ),+), ((x+μ̂,ν),+), ((x+ν̂,μ),−), ((x,ν),−)`, and
  `plaqTuple_injective` holds for **every** `L` (including `L = 0, 1`).
  `ofFn_plaqTuple` / `loopHolonomy_eq_plaqHolonomy_plaqTuple` prove the tuple
  *is* the `1 × 1` rectangle of `LatticeRectangle` (a closed walk) with the
  same holonomy: these are the genuine lattice plaquettes, not labels.
* `torusPlaquettes d L` — the image of all of them; its card is
  `L^d · C(d,2)` (`card_torusPlaquettes_eq`), the Wilson action over it sums
  each genuine plaquette exactly once (`wilsonGibbsAction_torusPlaquettes`)
  and `wilsonGibbs` over it is a probability measure.
* Incidence: every link lies in at most `2(d−1)` plaquettes
  (`card_plaqsThrough_le`), uniformly in `L`. Proof: a plaquette through
  `(y, α)` is fixed by the other direction `β ≠ α` and a bit (based at `y`
  or at `y − β̂`); wrap-around at small `L` only merges plaquettes.
* `plaqGraph d L` — plaquettes adjacent iff distinct and sharing a link.
  `degree_le` : degree `≤ 4·(2(d−1) − 1)` (`= 20` at `d = 4`), hence
  `degree_le_eight_mul` : `≤ 8d`, for every `L` and every plaquette.
* `degree_weight_lt_one_of_lt` : for `0 < d` and `β < 1/(2·8d)`,
  `degree p · (1 − e^{−2β}) < 1` for every plaquette of every volume.
* Non-degeneracy: at `d = 2, L = 3` there are 9 plaquettes and the origin
  plaquette has degree **exactly** 4; at `d = 4, L = 3` (486 plaquettes) it
  has degree **exactly** 20. The sharp bound is attained in both, so it is
  neither vacuous nor loose, and two plaquettes in different planes are
  adjacent (the graph couples planes).

**What is not proved.** No path distance estimate, no path or animal
count, no joint link/activation measure, no domination or swap comparison,
no correlation decay, no mass gap. The trace bound `s ∈ [0,2]` is not in
this file. The degree here is a *proved* property of this graph; nothing is
assumed about it.
-/

import PhysProof.Physics.QFT.Constructive.LatticeRectangle
import PhysProof.Physics.QFT.Constructive.ActivatedPlaquette
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Order.Interval.Finset.Fin
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Data.ZMod.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace WilsonPlaquetteGraph

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle

/-! ## Plaquettes as (site, plane) pairs -/

/-- A coordinate plane, recorded as its ordered direction pair `μ < ν`. -/
abbrev DirPair (d : ℕ) : Type := {μν : Fin d × Fin d // μν.1 < μν.2}

/-- **A plaquette of the periodic lattice**: a base site `x` and a plane
`μ < ν`. The plaquette is the unit square `x, x+μ̂, x+μ̂+ν̂, x+ν̂`. -/
abbrev TorusPlaq (d L : ℕ) : Type := Site d L × DirPair d

instance (d L : ℕ) [NeZero L] : Fintype (TorusPlaq d L) := inferInstance
instance (d L : ℕ) : DecidableEq (TorusPlaq d L) := inferInstance

/-- **The oriented edge 4-tuple of a plaquette**, in the convention of
`LatticeRectangle.loopHolonomy_eq_plaqHolonomy`:
`((x,μ),+), ((x+μ̂,ν),+), ((x+ν̂,μ),−), ((x,ν),−)`. -/
def plaqTuple {d L : ℕ} (p : TorusPlaq d L) : Fin 4 → Edge d L × Bool :=
  ![((p.1, p.2.1.1), true), ((shift p.1 p.2.1.1, p.2.1.2), true),
    ((shift p.1 p.2.1.2, p.2.1.1), false), ((p.1, p.2.1.2), false)]

/-- `plaqTuple` is, by definition, the tuple of
`LatticeRectangle.loopHolonomy_eq_plaqHolonomy` at `μ := μν.1`, `ν := μν.2`. -/
theorem plaqTuple_mk {d L : ℕ} (x : Site d L) (μ ν : Fin d) (h : μ < ν) :
    plaqTuple (x, ⟨(μ, ν), h⟩) =
      ![((x, μ), true), ((shift x μ, ν), true), ((shift x ν, μ), false), ((x, ν), false)] :=
  rfl

/-- **Distinct plaquettes have distinct tuples**, for every side `L`
(also `L = 0, 1`): entry 0 recovers `(x, μ)` and entry 3 recovers `ν`. -/
theorem plaqTuple_injective (d L : ℕ) :
    Function.Injective (plaqTuple (d := d) (L := L)) := by
  rintro ⟨x, ⟨⟨μ, ν⟩, h⟩⟩ ⟨x', ⟨⟨μ', ν'⟩, h'⟩⟩ heq
  have h0 : ((x, μ) : Edge d L) = (x', μ') := congrArg Prod.fst (congrFun heq 0)
  have h3 : ((x, ν) : Edge d L) = (x', ν') := congrArg Prod.fst (congrFun heq 3)
  obtain ⟨rfl, rfl⟩ := Prod.mk.inj h0
  obtain ⟨-, rfl⟩ := Prod.mk.inj h3
  rfl

/-- **The tuple is the `1 × 1` rectangle**: read in order, the four entries
are exactly `rectangleLoop x μ ν 1 1`. -/
theorem ofFn_plaqTuple {d L : ℕ} (p : TorusPlaq d L) :
    List.ofFn (plaqTuple p) = rectangleLoop p.1 p.2.1.1 p.2.1.2 1 1 := by
  rw [rectangleLoop_one_one]
  simp [plaqTuple, List.ofFn_succ]

/-- **Each plaquette tuple is a closed walk** from its base site to itself. -/
theorem plaqTuple_isClosed {d L : ℕ} (p : TorusPlaq d L) :
    IsWalk (List.ofFn (plaqTuple p)) p.1 p.1 := by
  rw [ofFn_plaqTuple]
  exact rectangleLoop_isClosed _ _ _ 1 1

/-- **The plaquette holonomy of the tuple is the `1 × 1` loop holonomy.** -/
theorem loopHolonomy_eq_plaqHolonomy_plaqTuple {N d L : ℕ}
    (U : ConfigSpace N (Edge d L)) (p : TorusPlaq d L) :
    loopHolonomy U (rectangleLoop p.1 p.2.1.1 p.2.1.2 1 1) =
      plaqHolonomy U (plaqTuple p) := by
  rw [rectangleLoop_one_one]
  simp [loopHolonomy, plaqHolonomy, plaqTuple, mul_assoc]

/-! ## The plaquette family and its count -/

/-- **All plaquettes of the periodic lattice**, as the oriented 4-tuples
`wilsonGibbs` consumes. -/
def torusPlaquettes (d L : ℕ) [NeZero L] : Finset (Fin 4 → Edge d L × Bool) :=
  Finset.univ.image plaqTuple

theorem mem_torusPlaquettes {d L : ℕ} [NeZero L] (t : Fin 4 → Edge d L × Bool) :
    t ∈ torusPlaquettes d L ↔ ∃ p : TorusPlaq d L, plaqTuple p = t := by
  simp [torusPlaquettes]

theorem card_torusPlaquettes (d L : ℕ) [NeZero L] :
    (torusPlaquettes d L).card = Fintype.card (TorusPlaq d L) := by
  rw [torusPlaquettes, Finset.card_image_of_injective _ (plaqTuple_injective d L),
    Finset.card_univ]

theorem card_site (d L : ℕ) [NeZero L] : Fintype.card (Site d L) = L ^ d := by
  simp [Site, ZMod.card]

/-- The number of coordinate planes `μ < ν` is `C(d, 2)`. -/
theorem card_dirPair (d : ℕ) : Fintype.card (DirPair d) = d.choose 2 := by
  rw [Fintype.card_subtype, Nat.choose_two_right, ← Finset.sum_range_id,
    ← Fin.sum_univ_eq_sum_range, Finset.card_filter, Fintype.sum_prod_type,
    Finset.sum_comm]
  refine Finset.sum_congr rfl fun ν _ => ?_
  rw [← Finset.card_filter, Finset.filter_gt_eq_Iio, Fin.card_Iio]

theorem card_torusPlaq (d L : ℕ) [NeZero L] :
    Fintype.card (TorusPlaq d L) = L ^ d * d.choose 2 := by
  rw [Fintype.card_prod, card_site, card_dirPair]

/-- **The plaquette count**: `L^d · C(d,2)` (`6 L⁴` in four dimensions). -/
theorem card_torusPlaquettes_eq (d L : ℕ) [NeZero L] :
    (torusPlaquettes d L).card = L ^ d * d.choose 2 := by
  rw [card_torusPlaquettes, card_torusPlaq]

/-- **The Wilson action over the torus family sums every genuine plaquette
exactly once** (injectivity of `plaqTuple`). -/
theorem wilsonGibbsAction_torusPlaquettes {N d L : ℕ} [NeZero L]
    (U : ConfigSpace N (Edge d L)) :
    wilsonGibbsAction (torusPlaquettes d L) U =
      ∑ p : TorusPlaq d L, (1 - (1 / (N : ℝ))
        * ((plaqHolonomy U (plaqTuple p) : Matrix (Fin N) (Fin N) ℂ).trace).re) := by
  rw [wilsonGibbsAction, torusPlaquettes,
    Finset.sum_image (fun p _ q _ h => plaqTuple_injective d L h)]

/-- **The torus plaquette family is a valid Wilson–Gibbs input**: the
Wilson–Gibbs measure over all plaquettes of the periodic lattice is a
probability measure, for every gauge rank `N` and coupling `β`. -/
theorem torusWilsonGibbs_isProbability (N d L : ℕ) [NeZero L] (β : ℝ) :
    IsProbabilityMeasure
      (wilsonGibbs (N := N) (E := Edge d L) (torusPlaquettes d L) β) :=
  wilsonGibbs_isProbability _ β

/-! ## The four links of a plaquette -/

/-- **The four links of a plaquette**, unoriented. -/
def plaqEdges {d L : ℕ} (p : TorusPlaq d L) : Finset (Edge d L) :=
  {(p.1, p.2.1.1), (shift p.1 p.2.1.1, p.2.1.2), (shift p.1 p.2.1.2, p.2.1.1),
    (p.1, p.2.1.2)}

theorem mem_plaqEdges {d L : ℕ} {e : Edge d L} {p : TorusPlaq d L} :
    e ∈ plaqEdges p ↔ e = (p.1, p.2.1.1) ∨ e = (shift p.1 p.2.1.1, p.2.1.2) ∨
      e = (shift p.1 p.2.1.2, p.2.1.1) ∨ e = (p.1, p.2.1.2) := by
  simp [plaqEdges]

/-- `plaqEdges` is exactly the set of links the Wilson action reads off
`plaqTuple`. -/
theorem plaqEdges_eq_image {d L : ℕ} (p : TorusPlaq d L) :
    plaqEdges p = Finset.univ.image fun i => (plaqTuple p i).1 := by
  ext e
  simp only [mem_plaqEdges, Finset.mem_image, Finset.mem_univ, true_and,
    Fin.exists_fin_succ, Fin.exists_fin_zero]
  simp [plaqTuple]
  tauto

theorem card_plaqEdges_le {d L : ℕ} (p : TorusPlaq d L) : (plaqEdges p).card ≤ 4 :=
  Finset.card_le_four

/-- One step back in direction `μ`. -/
def unshift {d L : ℕ} (x : Site d L) (μ : Fin d) : Site d L :=
  Function.update x μ (x μ - 1)

@[simp] theorem unshift_shift {d L : ℕ} (x : Site d L) (μ : Fin d) :
    unshift (shift x μ) μ = x := by
  funext ν
  by_cases h : ν = μ
  · subst h; simp [unshift, shift, shiftBy]
  · simp [unshift, shift, shiftBy, Function.update_of_ne h]

@[simp] theorem shift_unshift {d L : ℕ} (x : Site d L) (μ : Fin d) :
    shift (unshift x μ) μ = x := by
  funext ν
  by_cases h : ν = μ
  · subst h; simp [unshift, shift, shiftBy]
  · simp [unshift, shift, shiftBy, Function.update_of_ne h]

/-! ## Incidence: each link lies in at most `2(d−1)` plaquettes -/

/-- The plane spanned by two distinct directions. -/
def planeOf {d : ℕ} (α β : Fin d) (h : α ≠ β) : DirPair d :=
  ⟨(min α β, max α β), min_lt_max.mpr h⟩

theorem planeOf_of_lt {d : ℕ} {μ ν : Fin d} (h : μ < ν) :
    planeOf μ ν h.ne = ⟨(μ, ν), h⟩ :=
  Subtype.ext (by simp [planeOf, min_eq_left h.le, max_eq_right h.le])

theorem planeOf_of_gt {d : ℕ} {μ ν : Fin d} (h : μ < ν) :
    planeOf ν μ h.ne' = ⟨(μ, ν), h⟩ :=
  Subtype.ext (by simp [planeOf, min_eq_right h.le, max_eq_left h.le])

/-- The candidate plaquettes through link `e = (y, α)`: the plane of `α` and
`β ≠ α`, based at `y` (`b = true`) or at `y − β̂` (`b = false`). -/
def incidentPlaq {d L : ℕ} (e : Edge d L) (β : {β : Fin d // β ≠ e.2}) (b : Bool) :
    TorusPlaq d L :=
  (if b then e.1 else unshift e.1 β.1, planeOf e.2 β.1 (Ne.symm β.2))

/-- Every plaquette containing `e` is one of the candidates. -/
theorem exists_incidentPlaq {d L : ℕ} (e : Edge d L) (p : TorusPlaq d L)
    (h : e ∈ plaqEdges p) : ∃ β b, incidentPlaq e β b = p := by
  obtain ⟨x, ⟨⟨μ, ν⟩, hμν⟩⟩ := p
  rcases mem_plaqEdges.mp h with rfl | rfl | rfl | rfl
  · exact ⟨⟨ν, hμν.ne'⟩, true, by simp [incidentPlaq, planeOf_of_lt hμν]⟩
  · exact ⟨⟨μ, hμν.ne⟩, false, by simp [incidentPlaq, planeOf_of_gt hμν]⟩
  · exact ⟨⟨ν, hμν.ne'⟩, false, by simp [incidentPlaq, planeOf_of_lt hμν]⟩
  · exact ⟨⟨μ, hμν.ne⟩, true, by simp [incidentPlaq, planeOf_of_gt hμν]⟩

/-- The plaquettes containing link `e`. -/
def plaqsThrough {d L : ℕ} [NeZero L] (e : Edge d L) : Finset (TorusPlaq d L) :=
  Finset.univ.filter fun p => e ∈ plaqEdges p

theorem mem_plaqsThrough {d L : ℕ} [NeZero L] {e : Edge d L} {p : TorusPlaq d L} :
    p ∈ plaqsThrough e ↔ e ∈ plaqEdges p := by
  simp [plaqsThrough]

/-- **Link–plaquette incidence is at most `2(d−1)`**, for every link of
every periodic lattice, uniformly in the side `L`. -/
theorem card_plaqsThrough_le {d L : ℕ} [NeZero L] (e : Edge d L) :
    (plaqsThrough e).card ≤ 2 * (d - 1) := by
  have hsub : plaqsThrough e ⊆ Finset.univ.image
      (fun βb : {β : Fin d // β ≠ e.2} × Bool => incidentPlaq e βb.1 βb.2) := by
    intro p hp
    obtain ⟨β, b, rfl⟩ := exists_incidentPlaq e p (mem_plaqsThrough.mp hp)
    exact Finset.mem_image_of_mem _ (Finset.mem_univ (β, b))
  have hcard : Fintype.card {β : Fin d // β ≠ e.2} = d - 1 := by
    rw [Fintype.card_subtype_compl, Fintype.card_subtype_eq, Fintype.card_fin]
  calc (plaqsThrough e).card ≤ _ := Finset.card_le_card hsub
    _ ≤ (Finset.univ : Finset ({β : Fin d // β ≠ e.2} × Bool)).card :=
        Finset.card_image_le
    _ = 2 * (d - 1) := by
        rw [Finset.card_univ, Fintype.card_prod, hcard, Fintype.card_bool, mul_comm]

/-- The weaker form `≤ 2d`. -/
theorem card_plaqsThrough_le_two_mul {d L : ℕ} [NeZero L] (e : Edge d L) :
    ((Finset.univ : Finset (TorusPlaq d L)).filter
      (fun p => e ∈ plaqEdges p)).card ≤ 2 * d :=
  (card_plaqsThrough_le e).trans (by omega)

/-! ## The plaquette graph and its degree -/

/-- **The plaquette adjacency graph**: two plaquettes are adjacent iff they
are distinct and share a link. -/
def plaqGraph (d L : ℕ) : SimpleGraph (TorusPlaq d L) where
  Adj p q := p ≠ q ∧ ∃ e, e ∈ plaqEdges p ∧ e ∈ plaqEdges q
  symm := ⟨fun _ _ ⟨hne, e, hp, hq⟩ => ⟨hne.symm, e, hq, hp⟩⟩
  loopless := ⟨fun _ ⟨hne, _⟩ => hne rfl⟩

instance (d L : ℕ) : DecidableRel (plaqGraph d L).Adj := fun p q =>
  inferInstanceAs (Decidable (p ≠ q ∧ ∃ e ∈ plaqEdges p, e ∈ plaqEdges q))

theorem neighborFinset_subset {d L : ℕ} [NeZero L] (p : TorusPlaq d L) :
    (plaqGraph d L).neighborFinset p ⊆
      (plaqEdges p).biUnion fun e => (plaqsThrough e).erase p := by
  intro q hq
  rw [SimpleGraph.mem_neighborFinset] at hq
  obtain ⟨hne, e, hp, hq'⟩ := hq
  rw [Finset.mem_biUnion]
  exact ⟨e, hp, Finset.mem_erase.mpr ⟨Ne.symm hne, mem_plaqsThrough.mpr hq'⟩⟩

/-- **The plaquette degree bound**: every plaquette of every periodic
lattice has at most `4·(2(d−1) − 1)` neighbours (`20` at `d = 4`). Each of
its at most four links lies in at most `2(d−1)` plaquettes, one of which is
the plaquette itself. -/
theorem degree_le {d L : ℕ} [NeZero L] (p : TorusPlaq d L) :
    (plaqGraph d L).degree p ≤ 4 * (2 * (d - 1) - 1) := by
  rw [← SimpleGraph.card_neighborFinset_eq_degree]
  calc ((plaqGraph d L).neighborFinset p).card
      ≤ ((plaqEdges p).biUnion fun e => (plaqsThrough e).erase p).card :=
        Finset.card_le_card (neighborFinset_subset p)
    _ ≤ ∑ e ∈ plaqEdges p, ((plaqsThrough e).erase p).card := Finset.card_biUnion_le
    _ ≤ ∑ _e ∈ plaqEdges p, (2 * (d - 1) - 1) := by
        refine Finset.sum_le_sum fun e he => ?_
        rw [Finset.card_erase_of_mem (mem_plaqsThrough.mpr he)]
        exact Nat.sub_le_sub_right (card_plaqsThrough_le e) 1
    _ = (plaqEdges p).card * (2 * (d - 1) - 1) := by rw [Finset.sum_const, smul_eq_mul]
    _ ≤ 4 * (2 * (d - 1) - 1) := Nat.mul_le_mul_right _ (card_plaqEdges_le p)

/-- **The degree is at most `8d`**, for every plaquette and every `L`. -/
theorem degree_le_eight_mul {d L : ℕ} [NeZero L] (p : TorusPlaq d L) :
    (plaqGraph d L).degree p ≤ 8 * d :=
  (degree_le p).trans (by omega)

/-! ## The scalar smallness test at the proved degree -/

/-- **Smallness at the proved degree.** For `0 < d` and `β < 1/(2·8d)`, every
plaquette `p` of every periodic lattice satisfies
`degree p · (1 − e^{−2β}) < 1`. This feeds the *proved* degree bound
`degree_le_eight_mul` into `ActivatedPlaquette.degree_weight_lt_one`; it is
a scalar test, not a decay estimate. -/
theorem degree_weight_lt_one_of_lt {d L : ℕ} [NeZero L] (hd : 0 < d) {β : ℝ}
    (hβ : β < 1 / (2 * (8 * (d : ℝ)))) (p : TorusPlaq d L) :
    ((plaqGraph d L).degree p : ℝ) * (1 - Real.exp (-2 * β)) < 1 := by
  have hD : (0 : ℝ) < 8 * (d : ℝ) := by
    have : (0 : ℝ) < d := by exact_mod_cast hd
    linarith
  have key := ActivatedPlaquette.degree_weight_lt_one hD hβ
  have hdeg : ((plaqGraph d L).degree p : ℝ) ≤ 8 * (d : ℝ) := by
    exact_mod_cast degree_le_eight_mul p
  rcases le_or_gt 0 (1 - Real.exp (-2 * β)) with h | h
  · calc ((plaqGraph d L).degree p : ℝ) * (1 - Real.exp (-2 * β))
        ≤ 8 * (d : ℝ) * (1 - Real.exp (-2 * β)) := mul_le_mul_of_nonneg_right hdeg h
      _ < 1 := key
  · have : ((plaqGraph d L).degree p : ℝ) * (1 - Real.exp (-2 * β)) ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos (Nat.cast_nonneg _) h.le
    linarith

/-- The same test at the sharp constant `4·(2(d−1) − 1)`, for `d ≥ 2`
(`β < 1/40` at `d = 4`). -/
theorem degree_weight_lt_one_sharp {d L : ℕ} [NeZero L] (hd : 2 ≤ d) {β : ℝ}
    (hβ : β < 1 / (2 * ((4 * (2 * (d - 1) - 1) : ℕ) : ℝ))) (p : TorusPlaq d L) :
    ((plaqGraph d L).degree p : ℝ) * (1 - Real.exp (-2 * β)) < 1 := by
  have hD : (0 : ℝ) < ((4 * (2 * (d - 1) - 1) : ℕ) : ℝ) := by
    have : 0 < 4 * (2 * (d - 1) - 1) := by omega
    exact_mod_cast this
  have key := ActivatedPlaquette.degree_weight_lt_one hD hβ
  have hdeg : ((plaqGraph d L).degree p : ℝ) ≤ ((4 * (2 * (d - 1) - 1) : ℕ) : ℝ) := by
    exact_mod_cast degree_le p
  rcases le_or_gt 0 (1 - Real.exp (-2 * β)) with h | h
  · exact lt_of_le_of_lt (mul_le_mul_of_nonneg_right hdeg h) key
  · have : ((plaqGraph d L).degree p : ℝ) * (1 - Real.exp (-2 * β)) ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos (Nat.cast_nonneg _) h.le
    linarith

/-! ## Concrete non-degenerate instances -/

/-- The plane `(0,1)` in two dimensions. -/
def plane01 : DirPair 2 := ⟨(0, 1), by decide⟩

/-- The origin plaquette of the 2-D side-3 lattice. -/
def originPlaq : TorusPlaq 2 3 := (![0, 0], plane01)

/-- Its four neighbours, one across each link. -/
def nbrPlaqs : Finset (TorusPlaq 2 3) :=
  {(![1, 0], plane01), (![0, 1], plane01), (![2, 0], plane01), (![0, 2], plane01)}

/-- Nine plaquettes on the `3 × 3` torus. -/
theorem card_torusPlaquettes_two_three : (torusPlaquettes 2 3).card = 9 := by
  rw [card_torusPlaquettes_eq]; decide

/-- Six planes in four dimensions: `6 L⁴` plaquettes. -/
theorem card_torusPlaquettes_four (L : ℕ) [NeZero L] :
    (torusPlaquettes 4 L).card = L ^ 4 * 6 := by
  rw [card_torusPlaquettes_eq]; rfl

theorem nbrPlaqs_subset : nbrPlaqs ⊆ (plaqGraph 2 3).neighborFinset originPlaq := by
  decide

theorem card_nbrPlaqs : nbrPlaqs.card = 4 := by decide

/-- **The origin plaquette of the `3 × 3` torus has degree exactly 4**: the
sharp bound `4·(2(d−1) − 1) = 4` is attained, so `degree_le` is neither
vacuous nor loose here. -/
theorem degree_originPlaq : (plaqGraph 2 3).degree originPlaq = 4 := by
  apply le_antisymm
  · exact degree_le originPlaq
  · rw [← SimpleGraph.card_neighborFinset_eq_degree, ← card_nbrPlaqs]
    exact Finset.card_le_card nbrPlaqs_subset

theorem degree_originPlaq_pos : 0 < (plaqGraph 2 3).degree originPlaq := by
  rw [degree_originPlaq]; norm_num

/-- In four dimensions plaquettes in *different* planes sharing the link
`(0, 0)` are adjacent: the graph couples planes, it is not a disjoint union
of 2-D graphs. -/
theorem adj_cross_plane :
    (plaqGraph 4 3).Adj ((fun _ => 0), ⟨(0, 1), by decide⟩)
      ((fun _ => 0), ⟨(0, 2), by decide⟩) := by
  refine ⟨?_, ((fun _ => 0), 0), ?_, ?_⟩
  · intro h
    have := congrArg (fun p : TorusPlaq 4 3 => p.2.1.2) h
    simp at this
  · simp [plaqEdges]
  · simp [plaqEdges]

set_option maxRecDepth 200000 in
/-- **The 4-D sharp constant is attained**: on the side-3 torus in four
dimensions the origin plaquette of the `(0,1)` plane has exactly
`20 = 4·(2·3 − 1)` neighbours. Kernel `decide` over all 486 plaquettes (no
`native_decide`); `assert_pure_kernel` below confirms no `ofReduceBool`. -/
theorem degree_four_three :
    (plaqGraph 4 3).degree ((fun _ => 0), ⟨(0, 1), by decide⟩) = 20 := by
  decide

-- Type-check verification (Core Principle 6)
#check @plaqTuple_injective
#check @loopHolonomy_eq_plaqHolonomy_plaqTuple
#check @card_torusPlaquettes_eq
#check @torusWilsonGibbs_isProbability
#check @card_plaqsThrough_le
#check @degree_le
#check @degree_le_eight_mul
#check @degree_weight_lt_one_of_lt

/-- The `SU(2)` Wilson–Gibbs measure on all 486 plaquettes of the 4-D side-3
torus is a probability measure. -/
example : IsProbabilityMeasure
    (wilsonGibbs (N := 2) (E := Edge 4 3) (torusPlaquettes 4 3) (1 / 100)) :=
  torusWilsonGibbs_isProbability 2 4 3 _

example : (torusPlaquettes 4 3).card = 486 := by
  rw [card_torusPlaquettes_four]; norm_num

/-- At `d = 4`, `β = 1/65` is below `1/(2·8·4) = 1/64`: every plaquette of
every side-`L` torus passes the scalar test. -/
example (L : ℕ) [NeZero L] (p : TorusPlaq 4 L) :
    ((plaqGraph 4 L).degree p : ℝ) * (1 - Real.exp (-2 * (1 / 65))) < 1 :=
  degree_weight_lt_one_of_lt (by norm_num) (by norm_num) p

end WilsonPlaquetteGraph
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.WilsonPlaquetteGraph
assert_no_sorry plaqTuple_injective
assert_no_sorry degree_le
assert_no_sorry degree_weight_lt_one_of_lt
assert_no_sorry degree_originPlaq
assert_no_sorry degree_four_three
end PhysProof.WilsonPlaquetteGraph
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.WilsonPlaquetteGraph
assert_pure_kernel plaqTuple_mk
assert_pure_kernel plaqTuple_injective
assert_pure_kernel ofFn_plaqTuple
assert_pure_kernel plaqTuple_isClosed
assert_pure_kernel loopHolonomy_eq_plaqHolonomy_plaqTuple
assert_pure_kernel mem_torusPlaquettes
assert_pure_kernel card_torusPlaquettes
assert_pure_kernel card_site
assert_pure_kernel card_dirPair
assert_pure_kernel card_torusPlaq
assert_pure_kernel card_torusPlaquettes_eq
assert_pure_kernel wilsonGibbsAction_torusPlaquettes
assert_pure_kernel torusWilsonGibbs_isProbability
assert_pure_kernel mem_plaqEdges
assert_pure_kernel plaqEdges_eq_image
assert_pure_kernel card_plaqEdges_le
assert_pure_kernel unshift_shift
assert_pure_kernel shift_unshift
assert_pure_kernel planeOf_of_lt
assert_pure_kernel planeOf_of_gt
assert_pure_kernel exists_incidentPlaq
assert_pure_kernel mem_plaqsThrough
assert_pure_kernel card_plaqsThrough_le
assert_pure_kernel card_plaqsThrough_le_two_mul
assert_pure_kernel neighborFinset_subset
assert_pure_kernel degree_le
assert_pure_kernel degree_le_eight_mul
assert_pure_kernel degree_weight_lt_one_of_lt
assert_pure_kernel degree_weight_lt_one_sharp
assert_pure_kernel card_torusPlaquettes_two_three
assert_pure_kernel card_torusPlaquettes_four
assert_pure_kernel nbrPlaqs_subset
assert_pure_kernel card_nbrPlaqs
assert_pure_kernel degree_originPlaq
assert_pure_kernel degree_originPlaq_pos
assert_pure_kernel adj_cross_plane
assert_pure_kernel degree_four_three
end PhysProof.WilsonPlaquetteGraph
-- ============================================================
