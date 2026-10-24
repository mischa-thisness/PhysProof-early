/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: wilson_lattice_separation
label: Torus sup-distance lower-bounds plaquette-graph separation; M2 decay in lattice distance
phase: 4
difficulty: medium
blocks:
blockedBy: wilson_plaquette_graph
desc: claude-wilson-lattice-separation-2026-10-16. The cyclic distance on ZMod L and the sup (ℓ∞) site distance on the periodic lattice Site d L, PROVED to be a pseudometric (symmetric, triangle, unit-Lipschitz under a lattice shift). Every link of a plaquette starts within one unit of its base site, so adjacent plaquettes of the actual plaquette graph have base sites at most 2 apart and a walk of length n moves the base site at most 2n: the extended graph distance edist p r is LOWER-bounded by half the sup distance of the base sites. Bridge: two link supports whose sites are at sup distance ≥ 2n+2 are SeparatedAt n, so the finite-volume four-dimensional strong-coupling covariance bounds hold with the exponent in LATTICE separation. Kernel-checked controls at L = 8 (wrap-around, a distance-4 pair) and the L = 1 degeneracy (every site distance is 0, so the bridge hypothesis is unsatisfiable). NOT claimed: no equality or upper bound for the graph distance, no infinite-volume or continuum statement, no mass gap, nothing new about the measure.
ref: WilsonPlaquetteGraph.lean; WilsonActivatedConnectionBound.lean; WilsonStrongCouplingDecay.lean; docs/M2-PERCOLATION-COMPARISON.md
---
# Lattice separation lower-bounds plaquette-graph separation

The strong-coupling covariance bounds of `WilsonStrongCouplingDecay` are
stated in the cutoff `SeparatedAt S T m`: every plaquette touching the
support `S` is at extended plaquette-graph distance at least `m` from every
plaquette touching `T`. That cutoff is a statement about the graph
`plaqGraph d L`, not about where the supports sit on the lattice. This file
translates it into ordinary lattice geometry.

**What is proved.**

* `cyclicDist a b` — the distance on the cycle `ZMod L`, the smaller of the
  two residues `(b - a).val` and `(a - b).val`. It is symmetric, vanishes on
  the diagonal, is at most `L / 2` (`cyclicDist_le_half`), satisfies the
  triangle inequality and moves by at most one under `b ↦ b + 1`.
* `siteDistSup x y` — the sup (ℓ∞) distance of two sites, the `Finset.sup`
  of the coordinate cyclic distances. Symmetric, triangle inequality, and
  `siteDistSup_shiftBy_le`: one lattice shift moves it by at most one.
* `siteDistSup_plaqEdge_le` — every link of a plaquette starts within sup
  distance `1` of the plaquette's base site, read off `mem_plaqEdges`.
* `siteDistSup_adj_le` — adjacent plaquettes of `plaqGraph d L` have base
  sites at sup distance at most `2` (they share a link).
* `siteDistSup_le_walk_length` — a walk of length `n` in the plaquette graph
  moves the base site by at most `2 n`; hence `le_edist_of_siteDist` and
  `edist_ge_siteDistSup`: the extended graph distance `edist p r` is at least
  `siteDistSup p.1 r.1 / 2`. This is a **lower bound only**.
* `separatedAt_of_siteDist` — if every site of `S` is at sup distance at
  least `2 n + 2` from every site of `T`, then `SeparatedAt S T n`. The `+ 2`
  pays for the two touching steps (a touching plaquette's base site is within
  `1` of the support link's site on each side); the factor `2` is the
  per-adjacency step. The constant was checked at `L = 8` before proving.
* `abs_covariance_four_exponential_of_siteDist`,
  `abs_covariance_four_uniform_of_siteDist` — the four-dimensional covariance
  bounds of `WilsonStrongCouplingDecay` restated with the exponent in lattice
  separation, obtained by feeding the bridge into the existing engine.
* Controls at `L = 8`: `cyclicDist (0 : ZMod 8) 5 = 3` (wrap-around), and an
  explicit pair of sites at sup distance exactly `4`, by coordinate
  reasoning rather than a decision over the whole `Edge 4 8`.
* Degeneracy: `siteDistSup_eq_zero_of_L_one` — on the side-one torus every
  sup distance is `0`, so the hypothesis of `separatedAt_of_siteDist` cannot
  be met for any `n`. This is stated, not hidden behind a `[Fact (1 < L)]`.

**What is not proved.** No equality and no upper bound for the plaquette
graph distance in terms of lattice distance (the graph distance can be far
larger than the bound here allows, and is `⊤` across components). Nothing
about the Wilson measure beyond what `WilsonStrongCouplingDecay` already
proves: no new decay constant, no infinite-volume limit, no continuum limit,
no mass gap. At `d = 1` there are no plaquettes and the graph statements are
vacuous; at `L = 1` the bridge hypothesis is unsatisfiable. More generally,
for nonempty `S` and `T`, `cyclicDist_le_half` (so `2 · siteDistSup ≤ L`)
together with the bridge hypothesis `2 n + 2 ≤ siteDistSup` forces
`4 n + 4 ≤ L`: at side `L` the exponent `n` of the two covariance corollaries
is at most `L / 4 - 1`. This finite-volume cap of the torus is stated here,
not proved as a lemma.
-/

import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecay
import Mathlib.Data.ZMod.Basic
import Mathlib.Combinatorics.SimpleGraph.Metric
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonLatticeSeparation

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs ActivatedPlaquette
open LatticeRectangle WilsonPlaquetteGraph WilsonActivatedConnectivity
open WilsonActivatedConnectionBound WilsonStrongCouplingDecay
open scoped ENNReal

/-! ## The cyclic distance on `ZMod L` -/

/-- **Cyclic distance** on `ZMod L`: the smaller of the two residues
`(b - a).val` and `(a - b).val`, i.e. the number of unit steps from `a` to
`b` around the cycle in the shorter direction. On `ZMod 0 = ℤ` both residues
are `|b - a|`. -/
def cyclicDist {L : ℕ} (a b : ZMod L) : ℕ :=
  min (b - a).val (a - b).val

/-- **Symmetry** of the cyclic distance: swapping `a` and `b` swaps the two
residues `(b - a).val` and `(a - b).val`, and `min` is commutative. No
hypothesis on `L`. -/
theorem cyclicDist_comm {L : ℕ} (a b : ZMod L) : cyclicDist a b = cyclicDist b a := by
  unfold cyclicDist
  exact min_comm _ _

/-- The cyclic distance vanishes on the diagonal: both residues of `a - a = 0`
are `0`. No hypothesis on `L`. -/
@[simp] theorem cyclicDist_self {L : ℕ} (a : ZMod L) : cyclicDist a a = 0 := by
  simp [cyclicDist]

/-- The cyclic distance is at most the forward residue. -/
theorem cyclicDist_le_val_sub {L : ℕ} (a b : ZMod L) : cyclicDist a b ≤ (b - a).val :=
  min_le_left _ _

/-- For `L ≠ 0` the cyclic distance is `min r (L - r)` with `r` the forward
residue; this is the form every arithmetic argument below reduces to. -/
theorem cyclicDist_eq_min_sub {L : ℕ} [NeZero L] (a b : ZMod L) :
    cyclicDist a b = min (b - a).val (L - (b - a).val) := by
  unfold cyclicDist
  have h : a - b = -(b - a) := by ring
  rw [h, ZMod.neg_val]
  split_ifs with h0
  · rw [h0, ZMod.val_zero]
    simp
  · rfl

/-- **Half the circumference bounds the cyclic distance**: `2 · cyclicDist a b ≤ L`
for `L ≠ 0`. -/
theorem cyclicDist_le_half {L : ℕ} [NeZero L] (a b : ZMod L) : 2 * cyclicDist a b ≤ L := by
  rw [cyclicDist_eq_min_sub]
  have := ZMod.val_lt (b - a)
  omega

/-- **Triangle inequality** for the cyclic distance. -/
theorem cyclicDist_triangle {L : ℕ} [NeZero L] (a b c : ZMod L) :
    cyclicDist a c ≤ cyclicDist a b + cyclicDist b c := by
  rw [cyclicDist_eq_min_sub, cyclicDist_eq_min_sub, cyclicDist_eq_min_sub]
  have hsum : c - a = (b - a) + (c - b) := by ring
  rw [hsum, ZMod.val_add]
  have hu := ZMod.val_lt (b - a)
  have hv := ZMod.val_lt (c - b)
  rcases Nat.lt_or_ge ((b - a).val + (c - b).val) L with hlt | hge
  · rw [Nat.mod_eq_of_lt hlt]
    omega
  · have hsub : (b - a).val + (c - b).val - L < L := by omega
    rw [Nat.mod_eq_sub_mod hge, Nat.mod_eq_of_lt hsub]
    omega

/-- One unit step along the cycle has cyclic distance at most one. Only the
bound `≤ 1` is proved (it is `(1 : ZMod L).val ≤ 1`), which is all the
Lipschitz step `cyclicDist_succ_le` needs; the exact value is not claimed. -/
theorem cyclicDist_succ_self_le {L : ℕ} (b : ZMod L) : cyclicDist b (b + 1) ≤ 1 := by
  calc cyclicDist b (b + 1) ≤ (b + 1 - b).val := cyclicDist_le_val_sub _ _
    _ = (1 : ZMod L).val := by congr 1; ring
    _ ≤ 1 := by rw [ZMod.val_one_eq_one_mod]; exact Nat.mod_le _ _

/-- **Unit Lipschitz step**: moving the second argument by one changes the
cyclic distance by at most one. -/
theorem cyclicDist_succ_le {L : ℕ} [NeZero L] (a b : ZMod L) :
    cyclicDist a (b + 1) ≤ cyclicDist a b + 1 :=
  (cyclicDist_triangle a b (b + 1)).trans
    (Nat.add_le_add_left (cyclicDist_succ_self_le b) _)

/-! ## The sup distance on sites -/

/-- **Sup (ℓ∞) distance** of two sites of the periodic lattice: the largest
coordinate cyclic distance. This is the natural lattice distance for a
plaquette argument, since one plaquette moves every coordinate by at most
one. -/
def siteDistSup {d L : ℕ} (x y : Site d L) : ℕ :=
  Finset.univ.sup fun i => cyclicDist (x i) (y i)

/-- Each coordinate's cyclic distance is bounded by the sup distance: the
`Finset.sup` dominates every one of its terms. -/
theorem cyclicDist_le_siteDistSup {d L : ℕ} (x y : Site d L) (i : Fin d) :
    cyclicDist (x i) (y i) ≤ siteDistSup x y :=
  Finset.le_sup (f := fun i => cyclicDist (x i) (y i)) (Finset.mem_univ i)

/-- A bound holding in every coordinate bounds the sup distance: the
introduction rule for `siteDistSup x y ≤ n`, used by every estimate below. -/
theorem siteDistSup_le {d L : ℕ} {x y : Site d L} {n : ℕ}
    (h : ∀ i, cyclicDist (x i) (y i) ≤ n) : siteDistSup x y ≤ n :=
  Finset.sup_le fun i _ => h i

/-- **Symmetry** of the sup distance, coordinatewise from `cyclicDist_comm`.
No hypothesis on `L`. -/
theorem siteDistSup_comm {d L : ℕ} (x y : Site d L) : siteDistSup x y = siteDistSup y x := by
  unfold siteDistSup
  simp only [cyclicDist_comm]

/-- The sup distance of a site to itself is `0`: every coordinate cyclic
distance vanishes. No hypothesis on `L`. -/
@[simp] theorem siteDistSup_self {d L : ℕ} (x : Site d L) : siteDistSup x x = 0 :=
  Nat.le_zero.mp (siteDistSup_le fun i => by simp)

/-- **Triangle inequality** for the sup distance. -/
theorem siteDistSup_triangle {d L : ℕ} [NeZero L] (x y z : Site d L) :
    siteDistSup x z ≤ siteDistSup x y + siteDistSup y z :=
  siteDistSup_le fun i =>
    (cyclicDist_triangle (x i) (y i) (z i)).trans
      (Nat.add_le_add (cyclicDist_le_siteDistSup x y i) (cyclicDist_le_siteDistSup y z i))

/-- **One lattice shift moves the sup distance by at most one.** -/
theorem siteDistSup_shiftBy_le {d L : ℕ} [NeZero L] (x y : Site d L) (μ : Fin d) :
    siteDistSup x (shiftBy y μ 1) ≤ siteDistSup x y + 1 :=
  siteDistSup_le fun i => by
    by_cases h : i = μ
    · subst h
      simp only [shiftBy, Function.update_self, Nat.cast_one]
      exact (cyclicDist_succ_le (x i) (y i)).trans
        (Nat.add_le_add_right (cyclicDist_le_siteDistSup x y i) 1)
    · simp only [shiftBy, Function.update_of_ne h]
      exact (cyclicDist_le_siteDistSup x y i).trans (Nat.le_succ _)

/-- The shifted site is within sup distance one of the original. -/
theorem siteDistSup_shift_self_le {d L : ℕ} [NeZero L] (x : Site d L) (μ : Fin d) :
    siteDistSup (shift x μ) x ≤ 1 := by
  rw [siteDistSup_comm]
  simpa using siteDistSup_shiftBy_le x x μ

/-! ## Plaquette links start near the base site -/

/-- **Every link of a plaquette starts within sup distance one of the base
site**: the four links of `plaqEdges p` start at `p.1`, `p.1 + μ̂`, `p.1 + ν̂`
and `p.1`. -/
theorem siteDistSup_plaqEdge_le {d L : ℕ} [NeZero L] {e : Edge d L} {p : TorusPlaq d L}
    (h : e ∈ plaqEdges p) : siteDistSup e.1 p.1 ≤ 1 := by
  rcases mem_plaqEdges.mp h with rfl | rfl | rfl | rfl
  · simp
  · exact siteDistSup_shift_self_le _ _
  · exact siteDistSup_shift_self_le _ _
  · simp

/-- **Adjacent plaquettes have base sites at sup distance at most two**:
they share a link, which starts within one of each base site. -/
theorem siteDistSup_adj_le {d L : ℕ} [NeZero L] {p r : TorusPlaq d L}
    (h : (plaqGraph d L).Adj p r) : siteDistSup p.1 r.1 ≤ 2 := by
  obtain ⟨-, e, hp, hr⟩ := h
  calc siteDistSup p.1 r.1 ≤ siteDistSup p.1 e.1 + siteDistSup e.1 r.1 :=
        siteDistSup_triangle _ _ _
    _ ≤ 1 + 1 := Nat.add_le_add
        (by rw [siteDistSup_comm]; exact siteDistSup_plaqEdge_le hp)
        (siteDistSup_plaqEdge_le hr)

/-! ## Walks move the base site at most two per step -/

/-- **A walk of length `n` in the plaquette graph moves the base site by at
most `2 n`** in sup distance. -/
theorem siteDistSup_le_walk_length {d L : ℕ} [NeZero L] {p r : TorusPlaq d L}
    (w : (plaqGraph d L).Walk p r) : siteDistSup p.1 r.1 ≤ 2 * w.length := by
  induction w with
  | nil => simp
  | cons hadj w ih =>
    rw [SimpleGraph.Walk.length_cons]
    calc siteDistSup _ _ ≤ siteDistSup _ _ + siteDistSup _ _ := siteDistSup_triangle _ _ _
      _ ≤ 2 + 2 * w.length := Nat.add_le_add (siteDistSup_adj_le hadj) ih
      _ = 2 * (w.length + 1) := by ring

/-- **Lower bound on the extended graph distance from lattice separation**:
if `2 m ≤ siteDistSup p.1 r.1` then `m ≤ edist p r`. Every walk from `p` to
`r` has length at least `siteDistSup p.1 r.1 / 2`; a disconnected pair has
`edist = ⊤` and the bound is trivial. This is a lower bound only. -/
theorem le_edist_of_siteDist {d L : ℕ} [NeZero L] (p r : TorusPlaq d L) (m : ℕ)
    (h : 2 * m ≤ siteDistSup p.1 r.1) : (m : ℕ∞) ≤ (plaqGraph d L).edist p r := by
  unfold SimpleGraph.edist
  refine le_iInf fun w => ?_
  have hw := siteDistSup_le_walk_length w
  exact_mod_cast (show m ≤ w.length by omega)

/-- **Half the sup distance of the base sites lower-bounds the graph
distance**: `siteDistSup p.1 r.1 / 2 ≤ edist p r` (natural-number division).
Lower bound only; no upper bound is claimed. -/
theorem edist_ge_siteDistSup {d L : ℕ} [NeZero L] (p r : TorusPlaq d L) :
    ((siteDistSup p.1 r.1 / 2 : ℕ) : ℕ∞) ≤ (plaqGraph d L).edist p r :=
  le_edist_of_siteDist p r _ (Nat.mul_div_le _ _)

/-! ## The bridge to `SeparatedAt` -/

/-- **Lattice separation implies graph separation.** If every site of the
support `S` is at sup distance at least `2 n + 2` from every site of `T`,
then `SeparatedAt S T n`: every plaquette touching `S` is at extended
plaquette-graph distance at least `n` from every plaquette touching `T`.

The constant: a touching plaquette's base site is within `1` of the
support link's site (one step on each side, hence `+ 2`), and each
adjacency moves the base site by at most `2` (hence the factor `2`). -/
theorem separatedAt_of_siteDist {d L : ℕ} [NeZero L] (S T : Finset (Edge d L)) (n : ℕ)
    (h : ∀ e ∈ S, ∀ f ∈ T, 2 * n + 2 ≤ siteDistSup e.1 f.1) : SeparatedAt S T n := by
  intro p hp r hr
  obtain ⟨e, he, hep⟩ := mem_touching.mp hp
  obtain ⟨f, hf, hfr⟩ := mem_touching.mp hr
  apply le_edist_of_siteDist
  have h1 := siteDistSup_plaqEdge_le hep
  have h2 := siteDistSup_plaqEdge_le hfr
  have h3 := siteDistSup_triangle e.1 p.1 f.1
  have h4 := siteDistSup_triangle p.1 r.1 f.1
  rw [siteDistSup_comm r.1 f.1] at h4
  have := h e he f hf
  omega

/-! ## Four-dimensional covariance decay in lattice separation -/

/-- **Strong-coupling covariance decay with the exponent in lattice
separation** (`d = 4`, `0 < β < 1/80`). If every site of `S` is at sup
distance at least `2 n + 2` from every site of `T`, the covariance of bounded
observables supported on `S` and `T` is at most the
`WilsonStrongCouplingDecay` prefactor times `exp (-decayRate β · n)`. This
is `abs_covariance_four_exponential` with `SeparatedAt S T n` discharged by
`separatedAt_of_siteDist`; no new constant is introduced. -/
theorem abs_covariance_four_exponential_of_siteDist {N L : ℕ} [NeZero L]
    (S T : Finset (Edge 4 L)) (hST : Disjoint S T)
    (n : ℕ) (hsep : ∀ e ∈ S, ∀ f ∈ T, 2 * n + 2 ≤ siteDistSup e.1 f.1)
    {K : ℕ} (hK : S.card ≤ K)
    {β : ℝ} (hβ : 0 < β) (hβsmall : β < 1 / 80)
    {F G : ConfigSpace N (Edge 4 L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      MF * MG * (12 * K * activationBound (2 * β) /
        (1 - 20 * activationBound (2 * β))) * Real.exp (-decayRate β * (n : ℝ)) :=
  abs_covariance_four_exponential S T hST n (separatedAt_of_siteDist S T n hsep) hK
    hβ hβsmall hF hG hFS hGT hMF hMG hFb hGb

/-- **Uniform constants on `[0, 1/160]` with the exponent in lattice
separation** (`d = 4`): rate `log 2` per unit of `n`, where every site of
`S` is at sup distance at least `2 n + 2` from every site of `T`. This is
`abs_covariance_four_uniform` through `separatedAt_of_siteDist`. -/
theorem abs_covariance_four_uniform_of_siteDist {N L : ℕ} [NeZero L]
    (S T : Finset (Edge 4 L)) (hST : Disjoint S T)
    (n : ℕ) (hsep : ∀ e ∈ S, ∀ f ∈ T, 2 * n + 2 ≤ siteDistSup e.1 f.1)
    {K : ℕ} (hK : S.card ≤ K)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160)
    {F G : ConfigSpace N (Edge 4 L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      MF * MG * (3 * K / 5) * Real.exp (-Real.log 2 * (n : ℝ)) :=
  abs_covariance_four_uniform S T hST n (separatedAt_of_siteDist S T n hsep) hK
    hβ hβsmall hF hG hFS hGT hMF hMG hFb hGb

/-! ## Degeneracy at side one -/

/-- **On the side-one torus every sup distance is zero**: `ZMod 1` has one
element, so every cyclic distance is `0`. Consequently the hypothesis of
`separatedAt_of_siteDist` (`2 n + 2 ≤ siteDistSup …`) is unsatisfiable at
`L = 1` for every `n`: the bridge says nothing there, and this file does not
hide that behind a `[Fact (1 < L)]`. -/
theorem siteDistSup_eq_zero_of_L_one {d : ℕ} (x y : Site d 1) : siteDistSup x y = 0 :=
  Nat.le_zero.mp (siteDistSup_le fun i => by
    unfold cyclicDist
    have := ZMod.val_lt (y i - x i)
    omega)

/-- The bridge hypothesis cannot be met at `L = 1` for nonempty supports. -/
theorem not_siteDist_hyp_of_L_one {d : ℕ} (S T : Finset (Edge d 1)) (hS : S.Nonempty)
    (hT : T.Nonempty) (n : ℕ) :
    ¬ (∀ e ∈ S, ∀ f ∈ T, 2 * n + 2 ≤ siteDistSup e.1 f.1) := by
  intro h
  obtain ⟨e, he⟩ := hS
  obtain ⟨f, hf⟩ := hT
  have := h e he f hf
  rw [siteDistSup_eq_zero_of_L_one] at this
  omega

/-! ## Kernel-checked controls at `L = 8`, `d = 4` -/

/-- Wrap-around: the cyclic distance from `0` to `5` on `ZMod 8` is `3`, not `5`. -/
example : cyclicDist (0 : ZMod 8) 5 = 3 := by decide

/-- The antipode: `0` to `4` on `ZMod 8` is exactly half the circumference. -/
example : cyclicDist (0 : ZMod 8) 4 = 4 := by decide

example : cyclicDist (3 : ZMod 8) 3 = 0 := by decide

/-- The origin site of the side-eight four-torus. -/
def originSite8 : Site 4 8 := fun _ => 0

/-- The site four steps along direction `0`. -/
def fourSite8 : Site 4 8 := ![4, 0, 0, 0]

/-- The link `(0, μ̂₀)`: the origin site, direction `0`. -/
def originLink8 : Edge 4 8 := (originSite8, 0)

/-- The link `(4 ê₀, μ̂₀)`: the site four steps along direction `0`, again
in direction `0`. The pair `originLink8`, `fourLink8` is the `L = 8` control. -/
def fourLink8 : Edge 4 8 := (fourSite8, 0)

/-- **Sup distance exactly `4`** between the origin and `4 ê₀`, by coordinate
reasoning: coordinate `0` contributes `cyclicDist 0 4 = 4` and the other three
contribute `0`. Not a decision over `Edge 4 8`. -/
theorem siteDistSup_origin_four : siteDistSup originSite8 fourSite8 = 4 := by
  apply le_antisymm
  · apply siteDistSup_le
    intro i
    fin_cases i <;> decide
  · have hdist : cyclicDist (0 : ZMod 8) 4 = 4 := by decide
    simpa [originSite8, fourSite8, hdist] using
      cyclicDist_le_siteDistSup originSite8 fourSite8 0

/-- **The bridge at `n = 1`**: the two links are `SeparatedAt … 1`, i.e. every
plaquette touching the origin link is at graph distance at least `1` from
every plaquette touching the displaced link — they share no plaquette. -/
theorem separated_origin_four : SeparatedAt ({originLink8} : Finset (Edge 4 8)) {fourLink8} 1 :=
  separatedAt_of_siteDist _ _ 1 fun e he f hf => by
    rw [Finset.mem_singleton] at he hf
    subst he; subst hf
    rw [show (2 * 1 + 2 : ℕ) = 4 from rfl]
    exact siteDistSup_origin_four.ge

/-- The shifted site is within one of the origin, and the sup distance is
unit-Lipschitz along a shift. -/
example : siteDistSup originSite8 (shiftBy originSite8 0 1) ≤ 1 := by
  simpa using siteDistSup_shiftBy_le originSite8 originSite8 0

#check @cyclicDist
#check @siteDistSup
#check @cyclicDist_le_half
#check @cyclicDist_triangle
#check @siteDistSup_triangle
#check @siteDistSup_shiftBy_le
#check @siteDistSup_plaqEdge_le
#check @siteDistSup_adj_le
#check @siteDistSup_le_walk_length
#check @le_edist_of_siteDist
#check @edist_ge_siteDistSup
#check @separatedAt_of_siteDist
#check @abs_covariance_four_exponential_of_siteDist
#check @abs_covariance_four_uniform_of_siteDist
#check @siteDistSup_eq_zero_of_L_one

assert_no_sorry cyclicDist_le_half
assert_no_sorry cyclicDist_triangle
assert_no_sorry cyclicDist_succ_le
assert_no_sorry siteDistSup_triangle
assert_no_sorry siteDistSup_shiftBy_le
assert_no_sorry siteDistSup_plaqEdge_le
assert_no_sorry siteDistSup_adj_le
assert_no_sorry siteDistSup_le_walk_length
assert_no_sorry le_edist_of_siteDist
assert_no_sorry edist_ge_siteDistSup
assert_no_sorry separatedAt_of_siteDist
assert_no_sorry abs_covariance_four_exponential_of_siteDist
assert_no_sorry abs_covariance_four_uniform_of_siteDist
assert_no_sorry siteDistSup_eq_zero_of_L_one
assert_no_sorry not_siteDist_hyp_of_L_one
assert_no_sorry siteDistSup_origin_four
assert_no_sorry separated_origin_four

assert_pure_kernel cyclicDist_comm
assert_pure_kernel cyclicDist_self
assert_pure_kernel cyclicDist_eq_min_sub
assert_pure_kernel cyclicDist_le_half
assert_pure_kernel cyclicDist_triangle
assert_pure_kernel cyclicDist_succ_self_le
assert_pure_kernel cyclicDist_succ_le
assert_pure_kernel siteDistSup_comm
assert_pure_kernel siteDistSup_self
assert_pure_kernel siteDistSup_triangle
assert_pure_kernel siteDistSup_shiftBy_le
assert_pure_kernel siteDistSup_shift_self_le
assert_pure_kernel siteDistSup_plaqEdge_le
assert_pure_kernel siteDistSup_adj_le
assert_pure_kernel siteDistSup_le_walk_length
assert_pure_kernel le_edist_of_siteDist
assert_pure_kernel edist_ge_siteDistSup
assert_pure_kernel separatedAt_of_siteDist
assert_pure_kernel abs_covariance_four_exponential_of_siteDist
assert_pure_kernel abs_covariance_four_uniform_of_siteDist
assert_pure_kernel siteDistSup_eq_zero_of_L_one
assert_pure_kernel not_siteDist_hyp_of_L_one
assert_pure_kernel siteDistSup_origin_four
assert_pure_kernel separated_origin_four

#print axioms cyclicDist_le_half
#print axioms cyclicDist_triangle
#print axioms cyclicDist_succ_le
#print axioms siteDistSup_triangle
#print axioms siteDistSup_shiftBy_le
#print axioms siteDistSup_plaqEdge_le
#print axioms siteDistSup_adj_le
#print axioms siteDistSup_le_walk_length
#print axioms le_edist_of_siteDist
#print axioms edist_ge_siteDistSup
#print axioms separatedAt_of_siteDist
#print axioms abs_covariance_four_exponential_of_siteDist
#print axioms abs_covariance_four_uniform_of_siteDist
#print axioms siteDistSup_eq_zero_of_L_one
#print axioms not_siteDist_hyp_of_L_one
#print axioms siteDistSup_origin_four
#print axioms separated_origin_four

end PhysProof.WilsonLatticeSeparation
