/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: rectangle_expectation
label: The rectangular Wilson loop expectation W(I,J), constructed
phase: 4
difficulty: medium
blocks:
blockedBy: lattice_rectangle
desc: road-003 U4b sub-unit (i-b) — the rectangular Wilson loop expectation as a genuine Bochner integral against the constructed Wilson-Gibbs measure, supplying the FIRST fully-constructed W : ℕ → ℕ → ℝ in the tree. loopObservable generalizes plaqObservable from a Fin-4 tuple to any oriented edge list; |W(I,J)| ≤ 1 is proved through the s888 unitarity entry bound; W(1,1) is PROVED equal to the plaquette expectation PlaquetteExpectation.lean already computes; and W(0,0) = 1 exactly (the empty loop's holonomy is the identity, its normalized trace is one, and the measure has mass one), which is the normalization the WilsonLoopExpectation docstring asserts and never proves.
relevance: LatticeGaugeTheory's creutzRatio and stringTension both take W : ℕ → ℕ → ℝ as ASSUMED data — every use of them so far has been against a hypothetical or an exponential toy. This module makes creutzRatio (wilsonW ...) a real number built from the constructed Gibbs measure with no assumed field anywhere in its closure. Still NOT a WilsonLoopExpectation instance: that structure's expectation_pos is false at β = 0 (HaarPointExpectation.lean), so sub-units (ii) β > 0 positivity and (iii) surfacing the restriction remain open.
diffRationale: Medium — the bound chain is the PlaquetteExpectation one re-run over a list, and it is short for the same reason; the content is the two agreement theorems (W(1,1) = the plaquette expectation, W(0,0) = 1), which are what stop this from being a second parallel definition of the same quantity.
ref: road-2026-08-26-003 U4b; LatticeRectangle.lean; PlaquetteExpectation.lean; LatticeGaugeTheory.lean creutzRatio
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# `W(I,J)`, built rather than assumed

`LatticeGaugeTheory.lean` defines

```
creutzRatio (W : ℕ → ℕ → ℝ) (I J : ℕ) : ℝ
stringTension (W : ℕ → ℕ → ℝ) : ℝ
```

and every theorem about them so far has been instantiated at a
*hypothetical* `W` — `fun i j => Real.exp (-σ * i * j)` in
`creutzRatio_areaLaw`, or the `expectation` field of a
`WilsonLoopExpectation` structure whose positivity axiom s888 showed to
be false at `β = 0`. Nothing in the tree ever handed those definitions a
`W` that came from a measure.

This module does. `wilsonW P β x μ ν : ℕ → ℕ → ℝ` is

```
W(I,J) = ∫ (1/N)·Re tr( holonomy of the I×J rectangle at x ) dμ_β
```

against the Wilson–Gibbs measure constructed in `WilsonGibbsMeasure.lean`,
over the rectangular geometry constructed in `LatticeRectangle.lean`.

**Three proved facts, in increasing order of content.**

* `abs_wilsonW_le_one` — `|W(I,J)| ≤ 1`, for every `I`, `J`, `β`, base
  point and plane. What unitarity gives is `[−1,1]`; the `[0,1]` of the
  `WilsonLoopExpectation` docstring is a stronger claim that needs
  `β > 0`.
* `wilsonW_one_one` — `W(1,1)` **is** the plaquette expectation
  `PlaquetteExpectation.lean` already computes, on the nose. The two
  layers compute one quantity, not two.
* `wilsonW_zero_zero` — `W(0,0) = 1` exactly, for `N > 0`. The empty
  rectangle has empty holonomy, `tr 1 = N`, the observable is the
  constant `1`, and the measure has mass one. This is the normalization
  that `WilsonLoopExpectation` states in prose and never establishes,
  and it is also the only value of `W` currently known *exactly* — so it
  is the anchor against which any future positivity argument can be
  checked.

**What is still not here.** No `WilsonLoopExpectation` instance, and no
claim that `W > 0`. `HaarPointExpectation.lean` refutes the naive route:
at `β = 0` the expectation of a nontrivial loop is exactly `0`. Sub-unit
(ii) — positivity at `β > 0` — is untouched, and it is why road-003 U4b
stays open.
-/

import PhysProof.Physics.QFT.Constructive.LatticeRectangle
import PhysProof.Physics.QFT.Constructive.PlaquetteExpectation
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace LatticeRectangle

open MeasureTheory Matrix WilsonConfiguration WilsonGibbs

variable {N : ℕ} {E : Type*} [Fintype E]

/-! ## The observable of a loop of any perimeter -/

/-- **The Wilson observable of an oriented edge list**:
`W_l(U) = (1/N)·Re tr( holonomy of l )`.

`WilsonGibbs.plaqObservable` is this specialized to a `Fin 4` tuple. The
trace is the genuine `Matrix.trace` of the coerced `SU(N)` element, not
an assumed trace function. -/
noncomputable def loopObservable (l : List (E × Bool))
    (U : ConfigSpace N E) : ℝ :=
  (1 / (N : ℝ)) * ((loopHolonomy U l : Matrix (Fin N) (Fin N) ℂ).trace).re

omit [Fintype E] in
theorem continuous_loopObservable (l : List (E × Bool)) :
    Continuous (loopObservable (N := N) (E := E) l) := by
  unfold loopObservable
  exact continuous_const.mul (Complex.continuous_re.comp
    ((continuous_subtype_val.comp (continuous_loopHolonomy l)).matrix_trace))

omit [Fintype E] in
/-- **The observable is bounded by one** — pointwise and two-sided, for a
loop of *any* perimeter. The bound comes from unitarity alone (each
diagonal entry of an `SU(N)` matrix has norm at most one), so it does not
care how many edges the loop has. -/
theorem abs_loopObservable_le_one (l : List (E × Bool))
    (U : ConfigSpace N E) : |loopObservable (N := N) l U| ≤ 1 := by
  unfold loopObservable
  rcases Nat.eq_zero_or_pos N with hN | hN
  · subst hN; simp
  · have hN' : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hN
    rw [abs_mul, abs_of_pos (show (0 : ℝ) < 1 / (N : ℝ) by positivity)]
    calc 1 / (N : ℝ) * |((loopHolonomy U l :
            Matrix (Fin N) (Fin N) ℂ).trace).re|
        ≤ 1 / (N : ℝ) * (N : ℝ) := by
          have := abs_re_trace_le (loopHolonomy U l)
          gcongr
      _ = 1 := by field_simp

omit [Fintype E] in
/-- **The empty loop's observable is the constant one** (for `N > 0`):
its holonomy is the identity and `tr 1 = N`. -/
theorem loopObservable_nil (hN : 0 < N) (U : ConfigSpace N E) :
    loopObservable (N := N) ([] : List (E × Bool)) U = 1 := by
  have hN' : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hN.ne'
  simp [loopObservable, Matrix.trace_one]
  field_simp

omit [Fintype E] in
/-- Agreement with the four-edge case: the observable of a `Fin 4`
plaquette tuple, read as a list, is `plaqObservable`. -/
theorem loopObservable_rectangle_one_one {d L : ℕ} [NeZero L]
    (U : ConfigSpace N (Edge d L)) (x : Site d L) (μ ν : Fin d) :
    loopObservable (N := N) (rectangleLoop x μ ν 1 1) U =
      plaqObservable (N := N)
        ![((x, μ), true), ((shift x μ, ν), true),
          ((shift x ν, μ), false), ((x, ν), false)] U := by
  simp [loopObservable, plaqObservable, loopHolonomy_eq_plaqHolonomy]

/-! ## The expectation -/

/-- The observable is integrable against the Wilson–Gibbs measure —
continuous and bounded, against a probability measure. -/
theorem integrable_loopObservable (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (l : List (E × Bool)) :
    Integrable (loopObservable (N := N) l)
      (wilsonGibbs (N := N) (E := E) P β) := by
  haveI := wilsonGibbs_isProbability (N := N) (E := E) P β
  refine Integrable.mono' (integrable_const 1)
    (continuous_loopObservable l).aestronglyMeasurable
    (Filter.Eventually.of_forall fun U => ?_)
  rw [Real.norm_eq_abs]
  exact abs_loopObservable_le_one l U

/-- **The loop expectation** `⟨W_l⟩_β` — a genuine Bochner integral
against the constructed Wilson–Gibbs measure. -/
noncomputable def loopExpectation (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (l : List (E × Bool)) : ℝ :=
  ∫ U, loopObservable l U ∂(wilsonGibbs (N := N) (E := E) P β)

theorem abs_loopExpectation_le_one (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (l : List (E × Bool)) :
    |loopExpectation (N := N) (E := E) P β l| ≤ 1 := by
  haveI := wilsonGibbs_isProbability (N := N) (E := E) P β
  have h := norm_integral_le_of_norm_le_const
    (μ := wilsonGibbs (N := N) (E := E) P β)
    (f := loopObservable (N := N) l) (C := 1)
    (Filter.Eventually.of_forall fun U => by
      rw [Real.norm_eq_abs]; exact abs_loopObservable_le_one l U)
  rw [Real.norm_eq_abs] at h
  simpa [loopExpectation, probReal_univ] using h

/-! ## `W : ℕ → ℕ → ℝ`, the shape `creutzRatio` consumes -/

/-- **The rectangular Wilson loop expectation**, as the function of two
natural numbers that `LatticeGaugeTheory.creutzRatio` and
`LatticeGaugeTheory.stringTension` take as data.

Every ingredient is constructed: the measure (`wilsonGibbs`), the
geometry (`rectangleLoop`), the observable (the genuine matrix trace).
Nothing here is an assumed field. -/
noncomputable def wilsonW {d L : ℕ} [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) : ℕ → ℕ → ℝ :=
  fun I J => loopExpectation (N := N) P β (rectangleLoop x μ ν I J)

/-- `|W(I,J)| ≤ 1` for every rectangle — the honest form of the
`normalized to [0,1]` phrase in `WilsonLoopExpectation`. -/
theorem abs_wilsonW_le_one {d L : ℕ} [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) (I J : ℕ) :
    |wilsonW (N := N) P β x μ ν I J| ≤ 1 :=
  abs_loopExpectation_le_one _ _ _

/-- **`W(1,1)` is the plaquette expectation.** Not "agrees up to
convention" — the same real number, because the `1 × 1` rectangle is the
same ordered list of oriented edges that `plaqHolonomy` consumes
(`loopHolonomy_eq_plaqHolonomy`). This is what makes the rectangular
layer an extension of `PlaquetteExpectation.lean` rather than a second
parallel definition of the same quantity. -/
theorem wilsonW_one_one {d L : ℕ} [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) :
    wilsonW (N := N) P β x μ ν 1 1 =
      plaqExpectation (N := N) P β
        ![((x, μ), true), ((shift x μ, ν), true),
          ((shift x ν, μ), false), ((x, ν), false)] := by
  unfold wilsonW loopExpectation plaqExpectation
  exact integral_congr_ae (Filter.Eventually.of_forall fun U =>
    loopObservable_rectangle_one_one U x μ ν)

/-- **`W(0,0) = 1` exactly** (for `N > 0`). The degenerate rectangle is
the empty path, its holonomy is the identity, the observable is the
constant `1`, and the Wilson–Gibbs measure has mass one.

This is the normalization `WilsonLoopExpectation` asserts in prose, and
the only value of `W` this module pins exactly — so it is the check any
later positivity argument has to reproduce. -/
theorem wilsonW_zero_zero {d L : ℕ} [NeZero L] (hN : 0 < N)
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) :
    wilsonW (N := N) P β x μ ν 0 0 = 1 := by
  haveI := wilsonGibbs_isProbability (N := N) (E := Edge d L) P β
  have hnil : rectangleLoop x μ ν 0 0 = [] := by
    simp [rectangleLoop, forwardLeg, reverseWalk]
  unfold wilsonW loopExpectation
  rw [hnil]
  simp [loopObservable_nil hN]

/-! ## The Creutz ratio, applied to a constructed `W` -/

/-- The 2-D `SU(2)` side-2 lattice, with its own single-plaquette
Wilson–Gibbs measure — the concrete instantiation carried through from
`WilsonGibbsMeasure.su2_wilsonGibbs_anchor`. -/
noncomputable def anchorW (β : ℝ) : ℕ → ℕ → ℝ :=
  wilsonW (N := 2) (d := 2) (L := 2)
    {![((fun _ => 0, 0), true), ((shift (fun _ => 0) 0, 1), true),
       ((shift (fun _ => 0) 1, 0), false), (((fun _ => 0), 1), false)]}
    β (fun _ => 0) 0 1

/-- **The anchor's `W(0,0)` is one** — a concrete number out of the whole
constructed stack, not a bound. -/
theorem anchorW_zero_zero (β : ℝ) : anchorW β 0 0 = 1 :=
  wilsonW_zero_zero (by norm_num) _ _ _ _ _

theorem abs_anchorW_le_one (β : ℝ) (I J : ℕ) : |anchorW β I J| ≤ 1 :=
  abs_wilsonW_le_one _ _ _ _ _ _ _

/-- The Creutz ratio of a *constructed* `W`. The point is that this
elaborates at all: `Constructive.creutzRatio` has only ever been applied
to hypothetical or exponential-toy `W`s, and here its argument is the
expectation against a measure with no assumed field in its closure. -/
noncomputable def anchorCreutzRatio (β : ℝ) (I J : ℕ) : ℝ :=
  Constructive.creutzRatio (anchorW β) I J

-- Type-check verification (Core Principle 6)
#check @loopObservable
#check @abs_loopObservable_le_one
#check @loopExpectation
#check @wilsonW
#check @wilsonW_one_one
#check @wilsonW_zero_zero
#check @anchorCreutzRatio

example (β : ℝ) : |anchorW β 3 2| ≤ 1 := abs_anchorW_le_one β 3 2

end LatticeRectangle
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.LatticeRectangle
assert_no_sorry abs_loopObservable_le_one
assert_no_sorry loopObservable_nil
assert_no_sorry integrable_loopObservable
assert_no_sorry abs_loopExpectation_le_one
assert_no_sorry wilsonW_one_one
assert_no_sorry wilsonW_zero_zero
assert_no_sorry anchorW_zero_zero
end PhysProof.LatticeRectangle
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.LatticeRectangle
assert_pure_kernel abs_loopObservable_le_one
assert_pure_kernel loopObservable_nil
assert_pure_kernel wilsonW_one_one
assert_pure_kernel wilsonW_zero_zero
assert_pure_kernel anchorW_zero_zero
end PhysProof.LatticeRectangle
-- ============================================================
