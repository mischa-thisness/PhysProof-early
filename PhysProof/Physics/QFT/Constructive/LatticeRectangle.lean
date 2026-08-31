/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: lattice_rectangle
label: Rectangular Wilson loops on a finite periodic lattice
phase: 4
difficulty: medium
blocks:
blockedBy: wilson_gibbs_measure
desc: road-003 U4b sub-unit (i) — the rectangular I×J loop geometry that U4b was priced as needing and that no module supplied. A finite PERIODIC site type (Fin d → ZMod L, periodicity by construction rather than by an identification lemma), edges as (site, direction) pairs, the I×J rectangle in the (μ,ν) plane as an explicit ordered list of 2(I+J) oriented edges, and loopHolonomy generalizing plaqHolonomy from a Fin-4 tuple to a list. Carries NO positivity content: sub-units (ii) the β>0 positivity theorem and (iii) surfacing the β>0 restriction remain open, which is why this lands as a construction rather than as U4b.
relevance: LatticeGaugeTheory's own link type is Fin L → Fin d → ℤ — an INFINITE type, as its docstring concedes — so the abstract layer cannot host a finite-lattice Wilson loop, and the s888 Wilson-Gibbs work uses a separate abstract Fintype E with plaquettes written out by hand (anchorPlaquette is four hand-picked labels on Fin 8 with no geometric meaning). This module supplies the missing middle: a concrete geometry whose 1×1 rectangle is PROVED to be the plaquette both layers already use. Charter Layer 12; the Creutz-ratio and string-tension definitions in LatticeGaugeTheory take W : ℕ → ℕ → ℝ as assumed data, and this is the geometry a real W would be built on.
diffRationale: Medium. The content is combinatorial construction plus a continuity induction over List.prod; the care is in the orientation bookkeeping (the return legs are traversed backwards, so their Bool is false) and in proving the 1×1 case agrees with the existing plaquette convention rather than asserting it.
ref: road-2026-08-26-003 U4b; WilsonGibbsMeasure.lean; LatticeGaugeTheory.lean plaquetteVariable
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-30
---
# Rectangular Wilson loops on a finite periodic lattice

road-003 U4b is priced as multi-session and its own note says *"split
further when picked up"*. This is the split: sub-unit **(i)**, the
geometry, which has no dependency on the positivity argument that makes
the rest of U4b hard.

**What was missing.** `LatticeGaugeTheory.lean` types a link as
`(site : Fin L → Fin d → ℤ, direction : Fin d)` — infinite, as its own
docstring concedes ("not necessarily finite without periodic
identification"), so no finite product measure can live over it. The
s888 Wilson–Gibbs construction sidesteps this with an abstract
`[Fintype E]` and writes its one plaquette out by hand:
`anchorPlaquette` is four hand-picked labels on `Fin 8` carrying no
geometric meaning at all. Neither layer can express an `I × J` loop.

**What this supplies.**

* `Site d L := Fin d → ZMod L` — periodic *by construction*. `ZMod L`
  wraps, so no separate identification lemma is needed and `Fintype`
  comes for free (given `NeZero L`).
* `Edge d L := Site d L × Fin d` — the link from `x` in direction `μ`,
  the standard labelling, and a `Fintype` because both factors are.
* `rectangleLoop x μ ν I J` — the `I × J` rectangle based at `x` in the
  `(μ,ν)` plane, as an explicit ordered list of `2(I+J)` oriented edges:
  `I` forward in `μ`, `J` forward in `ν`, `I` backward in `μ`, `J`
  backward in `ν`.
* `loopHolonomy` — `plaqHolonomy` generalized from a `Fin 4` tuple to a
  list, so a loop of any perimeter has a holonomy.

**The load-bearing theorem is the agreement one.** A new geometry that
merely sits beside the old one is worth little; `rectangle_one_one` proves
that the `1 × 1` rectangle *is* the plaquette both existing layers
already use — same four edges, same orientations, same order as
`LatticeGaugeTheory.plaquetteVariable`'s
`U_{x,μ} · U_{x+μ̂,ν} · U_{x+ν̂,μ}⁻¹ · U_{x,ν}⁻¹`.

**What this is not.** No positivity, no expectation, no
`WilsonLoopExpectation` instance. Sub-unit (ii) — a real positivity
theorem at `β > 0` — and (iii) — surfacing that restriction in the
instance's statement — are untouched, and they are the reason U4b stays
open. s888 established that the naive route is *refuted*: at `β = 0` the
expectation of a nontrivial loop is exactly `0`
(`HaarPointExpectation.lean`), so `expectation_pos` cannot hold without
`β > 0` plus an argument.
-/

import PhysProof.Physics.QFT.Constructive.WilsonGibbsMeasure
import Mathlib.Data.ZMod.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace LatticeRectangle

open WilsonConfiguration WilsonGibbs

/-! ## The finite periodic lattice -/

/-- A site of the `d`-dimensional periodic lattice of side `L`.

`ZMod L` is used rather than `Fin L` with an explicit wrap-around lemma:
periodicity is then a property of the *type*, and `x μ + 1` is already
the neighbouring site with no boundary case to discharge. -/
abbrev Site (d L : ℕ) : Type := Fin d → ZMod L

/-- An oriented lattice edge: the link from `site` in direction `dir`.

This is the standard `(x, μ)` link labelling. It is a plain product
rather than a structure so that `Fintype` and `DecidableEq` are inherited
rather than derived — the configuration space needs `Fintype` and the
Wilson–Gibbs product measure needs it to exist definitionally. -/
abbrev Edge (d L : ℕ) : Type := Site d L × Fin d

instance (d L : ℕ) [NeZero L] : Fintype (Site d L) := inferInstance
instance (d L : ℕ) [NeZero L] : Fintype (Edge d L) := inferInstance

/-- Translate a site by `k` steps in direction `μ`. Wraps by construction. -/
def shiftBy {d L : ℕ} (x : Site d L) (μ : Fin d) (k : ℕ) : Site d L :=
  Function.update x μ (x μ + (k : ZMod L))

@[simp] theorem shiftBy_zero {d L : ℕ} (x : Site d L) (μ : Fin d) :
    shiftBy x μ 0 = x := by
  funext ν
  by_cases h : ν = μ
  · subst h; simp [shiftBy]
  · simp [shiftBy, Function.update_of_ne h]

/-- One step: the neighbour of `x` in direction `μ`. -/
abbrev shift {d L : ℕ} (x : Site d L) (μ : Fin d) : Site d L := shiftBy x μ 1

/-! ## The rectangular loop -/

/-- **The `I × J` rectangular Wilson loop** based at `x` in the `(μ, ν)`
plane, as an ordered list of oriented edges.

The four legs, in traversal order:

1. `I` steps forward in `μ`, from `x`;
2. `J` steps forward in `ν`, from `x + I·μ̂`;
3. `I` steps backward in `μ`, along the far `ν` edge — the edges are the
   same links as leg 1 shifted by `J·ν̂`, traversed in reverse, so their
   orientation bit is `false`;
4. `J` steps backward in `ν`, down the near `μ` edge, likewise `false`.

Legs 3 and 4 index their edges in decreasing order (`I - 1 - k`), because
a Wilson loop is a *path*: the holonomy is an ordered product and walking
the return legs forwards would trace a different curve. -/
def rectangleLoop {d L : ℕ} (x : Site d L) (μ ν : Fin d) (I J : ℕ) :
    List (Edge d L × Bool) :=
  ((List.range I).map fun k => ((shiftBy x μ k, μ), true)) ++
  ((List.range J).map fun k => ((shiftBy (shiftBy x μ I) ν k, ν), true)) ++
  ((List.range I).map fun k =>
      ((shiftBy (shiftBy x ν J) μ (I - 1 - k), μ), false)) ++
  ((List.range J).map fun k => ((shiftBy x ν (J - 1 - k), ν), false))

/-- **The perimeter is `2(I + J)`** — the loop visits each of the four
legs once and no edge is dropped or repeated in the listing. -/
@[simp] theorem rectangleLoop_length {d L : ℕ} (x : Site d L) (μ ν : Fin d)
    (I J : ℕ) : (rectangleLoop x μ ν I J).length = 2 * (I + J) := by
  simp [rectangleLoop]
  ring

/-! ## Holonomy of a loop of any perimeter -/

/-- **The holonomy of an oriented edge list**: the ordered product of the
edge factors.

`WilsonGibbs.plaqHolonomy` is this specialized to a `Fin 4` tuple; it is
fixed at four edges and so cannot express a rectangle of perimeter
`2(I+J)`. The order is written left-to-right along the path because
`SU(N)` does not commute. -/
def loopHolonomy {N : ℕ} {E : Type*} (U : ConfigSpace N E)
    (l : List (E × Bool)) : GaugeGroup N :=
  (l.map (edgeFactor U)).prod

@[simp] theorem loopHolonomy_nil {N : ℕ} {E : Type*} (U : ConfigSpace N E) :
    loopHolonomy U ([] : List (E × Bool)) = 1 := rfl

@[simp] theorem loopHolonomy_cons {N : ℕ} {E : Type*} (U : ConfigSpace N E)
    (eb : E × Bool) (l : List (E × Bool)) :
    loopHolonomy U (eb :: l) = edgeFactor U eb * loopHolonomy U l := rfl

theorem loopHolonomy_append {N : ℕ} {E : Type*} (U : ConfigSpace N E)
    (l₁ l₂ : List (E × Bool)) :
    loopHolonomy U (l₁ ++ l₂) = loopHolonomy U l₁ * loopHolonomy U l₂ := by
  simp [loopHolonomy]

/-- Holonomy is continuous in the configuration, for a loop of any length.

Induction on the edge list over the s888 `continuous_edgeFactor`; the
`SU(N)` topological-group instance that makes the product continuous is
the in-house `UnitaryGroupCompact` brick. -/
theorem continuous_loopHolonomy {N : ℕ} {E : Type*} (l : List (E × Bool)) :
    Continuous fun U : ConfigSpace N E => loopHolonomy U l := by
  induction l with
  | nil => simpa using (continuous_const : Continuous fun _ : ConfigSpace N E => (1 : GaugeGroup N))
  | cons eb t ih =>
      simp only [loopHolonomy_cons]
      exact (continuous_edgeFactor eb).mul ih

/-! ## Agreement with the plaquette both existing layers already use -/

/-- The `1 × 1` rectangle, written out. -/
theorem rectangleLoop_one_one {d L : ℕ} (x : Site d L) (μ ν : Fin d) :
    rectangleLoop x μ ν 1 1 =
      [((x, μ), true), ((shift x μ, ν), true),
       ((shift x ν, μ), false), ((x, ν), false)] := by
  simp [rectangleLoop, shift, List.range_succ]

/-- **The `1 × 1` rectangle IS the plaquette.** Its holonomy is
`U_{x,μ} · U_{x+μ̂,ν} · U_{x+ν̂,μ}⁻¹ · U_{x,ν}⁻¹` — edge for edge,
orientation for orientation, in the same order as
`LatticeGaugeTheory.plaquetteVariable` and as the `Fin 4` tuples
`WilsonGibbs.plaqHolonomy` consumes.

This is the theorem that makes the module a *bridge* rather than a second
parallel geometry: everything the s888 Wilson–Gibbs work proved about
plaquettes applies to the `1 × 1` case of this rectangle by rewriting,
not by analogy. -/
theorem loopHolonomy_rectangle_one_one {N d L : ℕ} [NeZero L]
    (U : ConfigSpace N (Edge d L)) (x : Site d L) (μ ν : Fin d) :
    loopHolonomy U (rectangleLoop x μ ν 1 1) =
      U (x, μ) * U (shift x μ, ν) * (U (shift x ν, μ))⁻¹ * (U (x, ν))⁻¹ := by
  rw [rectangleLoop_one_one]
  simp [loopHolonomy, edgeFactor, mul_assoc]

/-- The same statement in the form `plaqHolonomy` consumes: the `1 × 1`
rectangle's holonomy equals the plaquette holonomy of the corresponding
oriented-edge 4-tuple. -/
theorem loopHolonomy_eq_plaqHolonomy {N d L : ℕ} [NeZero L]
    (U : ConfigSpace N (Edge d L)) (x : Site d L) (μ ν : Fin d) :
    loopHolonomy U (rectangleLoop x μ ν 1 1) =
      plaqHolonomy U ![((x, μ), true), ((shift x μ, ν), true),
                       ((shift x ν, μ), false), ((x, ν), false)] := by
  rw [rectangleLoop_one_one]
  simp [loopHolonomy, plaqHolonomy, mul_assoc]

/-! ## A concrete anchor: the 2-D `SU(2)` lattice of side 2 -/

/-- The `1 × 1` loop at the origin of the 2-D side-2 lattice — the same
object `anchorPlaquette` gestured at on `Fin 8`, now with its geometry
actually present. -/
def anchorRectangle : List (Edge 2 2 × Bool) :=
  rectangleLoop (fun _ => 0) 0 1 1 1

theorem anchorRectangle_length : anchorRectangle.length = 4 := by
  simp [anchorRectangle]

/-- A `2 × 1` loop on the same lattice has perimeter six — the smallest
case that no `Fin 4` plaquette tuple can express, which is the concrete
reason this module exists. -/
theorem rectangle_two_one_length :
    (rectangleLoop (d := 2) (L := 2) (fun _ => 0) 0 1 2 1).length = 6 := by
  simp

-- Type-check verification (Core Principle 6)
#check @Site
#check @Edge
#check @rectangleLoop
#check @rectangleLoop_length
#check @loopHolonomy
#check @continuous_loopHolonomy
#check @loopHolonomy_eq_plaqHolonomy

example : (rectangleLoop (d := 2) (L := 3) (fun _ => 0) 0 1 3 2).length = 10 := by simp

end LatticeRectangle
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.LatticeRectangle
assert_no_sorry rectangleLoop_length
assert_no_sorry continuous_loopHolonomy
assert_no_sorry loopHolonomy_rectangle_one_one
assert_no_sorry loopHolonomy_eq_plaqHolonomy
assert_no_sorry rectangle_two_one_length
end PhysProof.LatticeRectangle
