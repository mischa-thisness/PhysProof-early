import PhysProof.Analysis.ComplexAnalysis.Residues.ArgumentPrinciple
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.Analysis.Complex.RealDeriv
import PhysProof.Util.AssertPureKernel

/-!
# Rouché's theorem on axis-parallel rectangles

Let `R = Rectangle z w` be a closed axis-parallel rectangle with `z.re ≤ w.re`, `z.im ≤ w.im`, and
let `f`, `g` be analytic at every point of `R` (`AnalyticOnNhd ℂ _ R`). If `‖g p‖ < ‖f p‖` at
every point `p` of the border `RectangleBorder z w`, then `f + g` and `f` have the same number of
zeros in `R`, each counted with multiplicity:

  `∑ᶠ p ∈ R, analyticOrderNatAt (f + g) p = ∑ᶠ p ∈ R, analyticOrderNatAt f p`.

## The mechanism

On the border, `f ≠ 0`, so near each border point `f + g = f · q` with `q = 1 + g / f`. The strict
inequality gives `‖q p - 1‖ < 1`, so `q` maps the border into the disc of radius `1` about `1`,
inside the slit plane `ℂ \ (-∞, 0]`. There `Complex.log ∘ q` is differentiable along each edge
with derivative `logDeriv q` (times `I` on the vertical edges), so each edge integral of
`logDeriv q` is a difference of two corner values of `log ∘ q` (the fundamental theorem of
calculus on that edge), and the four differences cancel. Hence the integral of
`logDeriv (f + g) = logDeriv f + logDeriv q` round the border equals that of `logDeriv f`, and
the analytic form of the argument principle (`ArgumentPrinciple.lean`) turns the two equal
integrals into the two zero counts. No homotopy is used.

## What is proved

* `rectangleIntegral_logDeriv_eq_zero_of_mem_slitPlane`: if `h` is analytic at every point of
  `RectangleBorder z w` and maps it into `slitPlane`, then `RectangleIntegral (logDeriv h) z w = 0`.
  No ordering of the corners and no non-degeneracy of the rectangle is assumed.
* `continuousOn_logDeriv_rectangleBorder`: `logDeriv h` is continuous on the border where `h` is
  analytic and nonzero (so its edge integrals are honest integrals, not Lean's junk `0`).
* `rouche_rectangle`: Rouché's theorem as displayed above, with the corner ordering hypotheses of
  the argument principle.
* `rouche_rectangle'`: the same without the corner ordering hypotheses, by normalising the corners
  to `(min, min)` and `(max, max)`, which changes neither the rectangle nor its border.

Under the hypotheses, `f` and `f + g` are nonzero on the border, so no zero lies on the border.
`analyticOrderNatAt` reads an infinite order as `0`. Under the hypotheses neither `f` nor `f + g`
is locally zero at any point of `R`, so this reading hides no zero: `R` is connected and both
functions are nonzero at the corner `z`. That fact is
`ArgumentPrinciple.meromorphicOrderAt_ne_top_of_rectangleBorder`, stated there for the meromorphic
order (finite exactly when the analytic order of an analytic function is finite); it is not
restated as a theorem here. Degenerate rectangles (`z.re = w.re` or `z.im = w.im`) are allowed:
then `R` lies in its own border, neither function vanishes on `R`, and both counts are `0`.

## Instance and controls

1. `finsum_analyticOrderNatAt_sq_add_half_square`: by Rouché, `s² + 1/2` has `2` zeros, counted
   with multiplicity, in the square with corners `-1 - i`, `1 + i` (on its border `‖s‖ ≥ 1`, so
   `‖s²‖ ≥ 1 > 1/2`, and `s²` has its double zero at `0`: `finsum_analyticOrderNatAt_sq_square`).
2. `finsum_analyticOrderNatAt_sq_add_half_square_direct`: the same count by a route that uses
   neither Rouché nor the argument principle: `s² + 1/2 = (s - a)(s + a)` with `a = i √2 / 2`, two
   simple zeros, both in the square.
3. `analyticOrderNatAt_sq_add_half_zero_ne`: the zeros move. `s² + 1/2` has order `0` at `0`,
   where `s²` has order `2`. Rouché preserves the count, not the positions.
4. `not_rouche_rectangle_of_le` (negative): with `‖g‖ ≤ ‖f‖` on the border in place of `<`, the
   statement is false: `f = s`, `g = -s` on the square give `f + g = 0`, whose order `⊤` at every
   point `analyticOrderNatAt` reads as `0`, while `f` has one zero.
5. `not_rectangleIntegral_logDeriv_eq_zero_of_ne_zero` (negative): in the edge lemma the
   slit-plane hypothesis cannot be weakened to `h p ≠ 0`: `h = s` on the square is analytic and
   nonzero on the border, which meets the negative real axis at `-1`, and its normalised integral
   is `1` (`rectangleIntegral'_logDeriv_id_square`), not `0`.

## Scope: what is not proved here

* Only axis-parallel rectangles; no general cycles, winding numbers or homotopy invariance.
* Only analytic `f`, `g` (no poles); the symmetric form `‖f + g‖ < ‖f‖ + ‖g‖` is not proved.
* Nothing about specific functions beyond the instance and the controls: no zero counts of zeta or
  of any L-function. In particular this does not clear the riemann pillar blocker.
* The ported files under `Residues/` are unchanged; this module only imports them.

Every public declaration is guarded by `assert_pure_kernel` at the end of the file.
-/

noncomputable section

namespace PhysProof.RoucheRectangle

open _root_.Complex Filter Topology
open _root_.Set
open PhysProof.ComplexAnalysis.RectangleResidues

open scoped Interval

variable {h : ℂ → ℂ}

/-! ## The integral of `logDeriv h` vanishes when `h` maps the border into the slit plane -/

/-- `logDeriv h` is continuous on the border of a rectangle if `h` is analytic and nonzero at
every border point. -/
theorem continuousOn_logDeriv_rectangleBorder {z w : ℂ}
    (hh : ∀ p ∈ RectangleBorder z w, AnalyticAt ℂ h p)
    (hne : ∀ p ∈ RectangleBorder z w, h p ≠ 0) :
    ContinuousOn (logDeriv h) (RectangleBorder z w) := fun p hp =>
  ((hh p hp).deriv.continuousAt.div (hh p hp).continuousAt (hne p hp)).continuousWithinAt

/-- A horizontal edge: the integral of `logDeriv h` along `x ↦ x + y i` is the increment of
`log ∘ h` between the ends. -/
private lemma hIntegral_logDeriv_eq {x₁ x₂ y : ℝ}
    (hh : ∀ x ∈ [[x₁, x₂]], AnalyticAt ℂ h (x + y * I))
    (hslit : ∀ x ∈ [[x₁, x₂]], h (x + y * I) ∈ slitPlane)
    (hint : IntervalIntegrable (fun x : ℝ => logDeriv h (x + y * I)) MeasureTheory.volume x₁ x₂) :
    HIntegral (logDeriv h) x₁ x₂ y = log (h (x₂ + y * I)) - log (h (x₁ + y * I)) := by
  unfold HIntegral
  refine intervalIntegral.integral_eq_sub_of_hasDerivAt
    (f := fun x : ℝ => log (h (x + y * I))) (fun x hx => ?_) hint
  have h1 : HasDerivAt (fun s : ℂ => h (s + y * I)) (deriv h (x + y * I)) (x : ℂ) :=
    (hh x hx).differentiableAt.hasDerivAt.comp_add_const _ _
  exact h1.comp_ofReal.clog_real (hslit x hx)

/-- A vertical edge: `I` times the integral of `logDeriv h` along `y ↦ x + y i` is the increment
of `log ∘ h` between the ends. -/
private lemma vIntegral_logDeriv_eq {x y₁ y₂ : ℝ}
    (hh : ∀ y ∈ [[y₁, y₂]], AnalyticAt ℂ h (x + y * I))
    (hslit : ∀ y ∈ [[y₁, y₂]], h (x + y * I) ∈ slitPlane)
    (hint : IntervalIntegrable (fun y : ℝ => logDeriv h (x + y * I)) MeasureTheory.volume y₁ y₂) :
    VIntegral (logDeriv h) x y₁ y₂ = log (h (x + y₂ * I)) - log (h (x + y₁ * I)) := by
  unfold VIntegral
  rw [smul_eq_mul, ← intervalIntegral.integral_const_mul]
  refine intervalIntegral.integral_eq_sub_of_hasDerivAt
    (f := fun y : ℝ => log (h (x + y * I))) (fun y hy => ?_) (hint.const_mul I)
  have h0 : HasDerivAt (fun s : ℂ => (x : ℂ) + s * I) I (y : ℂ) := by
    simpa using ((hasDerivAt_id (y : ℂ)).mul_const I).const_add (x : ℂ)
  have h1 : HasDerivAt (fun s : ℂ => h (x + s * I)) (deriv h (x + y * I) * I) (y : ℂ) :=
    (hh y hy).differentiableAt.hasDerivAt.comp (y : ℂ) h0
  have h2 := h1.comp_ofReal.clog_real (hslit y hy)
  convert h2 using 1
  rw [logDeriv_apply]
  ring

/-- **The border integral of `logDeriv h` vanishes** when `h` is analytic at every point of the
border of the rectangle and maps the border into the slit plane `ℂ \ (-∞, 0]`. Each edge is the
fundamental theorem of calculus for `Complex.log ∘ h` along the edge, and the four corner values
cancel. No ordering of the corners is assumed. The slit-plane hypothesis cannot be weakened to
`h p ≠ 0` (`not_rectangleIntegral_logDeriv_eq_zero_of_ne_zero`). -/
theorem rectangleIntegral_logDeriv_eq_zero_of_mem_slitPlane {z w : ℂ}
    (hh : ∀ p ∈ RectangleBorder z w, AnalyticAt ℂ h p)
    (hslit : ∀ p ∈ RectangleBorder z w, h p ∈ slitPlane) :
    RectangleIntegral (logDeriv h) z w = 0 := by
  obtain ⟨i1, i2, i3, i4⟩ := (continuousOn_logDeriv_rectangleBorder hh
    (fun p hp => slitPlane_ne_zero (hslit p hp))).rectangleBorder_integrable
  rw [RectangleIntegral,
    hIntegral_logDeriv_eq (fun x hx => hh _ (mapsTo_rectangleBorder_left_im z w hx))
      (fun x hx => hslit _ (mapsTo_rectangleBorder_left_im z w hx)) i1,
    hIntegral_logDeriv_eq (fun x hx => hh _ (mapsTo_rectangleBorder_right_im z w hx))
      (fun x hx => hslit _ (mapsTo_rectangleBorder_right_im z w hx)) i2,
    vIntegral_logDeriv_eq (fun y hy => hh _ (mapsTo_rectangleBorder_right_re z w hy))
      (fun y hy => hslit _ (mapsTo_rectangleBorder_right_re z w hy)) i3,
    vIntegral_logDeriv_eq (fun y hy => hh _ (mapsTo_rectangleBorder_left_re z w hy))
      (fun y hy => hslit _ (mapsTo_rectangleBorder_left_re z w hy)) i4]
  ring

/-! ## Rouché's theorem -/

/-- The cast `ℕ → ℂ` commutes with `finsum` over any set: if the support is finite this is
`map_finsum_mem'`; if it is infinite, both sides are `0`. -/
private lemma natCast_finsum_mem (s : Set ℂ) (a : ℂ → ℕ) :
    ((∑ᶠ p ∈ s, a p : ℕ) : ℂ) = ∑ᶠ p ∈ s, (a p : ℂ) := by
  by_cases hfin : (s ∩ Function.support a).Finite
  · exact (Nat.castAddMonoidHom ℂ).map_finsum_mem' hfin
  · have hsupp : Function.support (fun p => (a p : ℂ)) = Function.support a := by
      ext p; simp [Function.mem_support]
    rw [finsum_mem_eq_zero_of_infinite hfin, finsum_mem_eq_zero_of_infinite (by rwa [hsupp]),
      Nat.cast_zero]

/-- **Rouché's theorem on a rectangle.** Let `f`, `g` be analytic at every point of the closed
rectangle `Rectangle z w` (`z.re ≤ w.re`, `z.im ≤ w.im`), with `‖g p‖ < ‖f p‖` at every point of
its border. Then `f + g` and `f` have the same number of zeros in the rectangle, each counted with
multiplicity (`analyticOrderNatAt`). Neither function vanishes on the border. The strict
inequality cannot be weakened to `≤` (`not_rouche_rectangle_of_le`). -/
theorem rouche_rectangle {f g : ℂ → ℂ} {z w : ℂ} (hzw_re : z.re ≤ w.re) (hzw_im : z.im ≤ w.im)
    (hf : AnalyticOnNhd ℂ f (Rectangle z w)) (hg : AnalyticOnNhd ℂ g (Rectangle z w))
    (hlt : ∀ p ∈ RectangleBorder z w, ‖g p‖ < ‖f p‖) :
    ∑ᶠ p ∈ Rectangle z w, analyticOrderNatAt (f + g) p =
      ∑ᶠ p ∈ Rectangle z w, analyticOrderNatAt f p := by
  have hsub := rectangleBorder_subset_rectangle z w
  have hf0 : ∀ p ∈ RectangleBorder z w, f p ≠ 0 := fun p hp h0 => by
    have := hlt p hp
    rw [h0, norm_zero] at this
    exact absurd this (not_lt.2 (norm_nonneg _))
  have hfg0 : ∀ p ∈ RectangleBorder z w, (f + g) p ≠ 0 := fun p hp h0 => by
    have := hlt p hp
    rw [Pi.add_apply, add_eq_zero_iff_eq_neg] at h0
    rw [h0, norm_neg] at this
    exact lt_irrefl _ this
  set q : ℂ → ℂ := fun s => 1 + g s / f s with hq_def
  have hq_an : ∀ p ∈ RectangleBorder z w, AnalyticAt ℂ q p := fun p hp =>
    analyticAt_const.add ((hg p (hsub hp)).div (hf p (hsub hp)) (hf0 p hp))
  have hq_slit : ∀ p ∈ RectangleBorder z w, q p ∈ slitPlane := fun p hp =>
    mem_slitPlane_of_norm_lt_one (by
      rw [norm_div, div_lt_one (norm_pos_iff.2 (hf0 p hp))]
      exact hlt p hp)
  have hq0 : ∀ p ∈ RectangleBorder z w, q p ≠ 0 := fun p hp => slitPlane_ne_zero (hq_slit p hp)
  have hsplit : EqOn (logDeriv (f + g)) (logDeriv f + logDeriv q) (RectangleBorder z w) := by
    intro p hp
    have hev : f + g =ᶠ[𝓝 p] f * q := by
      filter_upwards [(hf p (hsub hp)).continuousAt.eventually_ne (hf0 p hp)] with s hs
      simp only [Pi.add_apply, Pi.mul_apply, hq_def]
      field_simp
    have hmul : logDeriv (f + g) p = logDeriv (f * q) p := by
      rw [logDeriv_apply, logDeriv_apply, hev.deriv_eq, hev.eq_of_nhds]
    rw [hmul, logDeriv_mul p (hf0 p hp) (hq0 p hp) (hf p (hsub hp)).differentiableAt
      (hq_an p hp).differentiableAt, Pi.add_apply]
  have hint_f : RectangleBorderIntegrable (logDeriv f) z w :=
    (continuousOn_logDeriv_rectangleBorder (fun p hp => hf p (hsub hp))
      hf0).rectangleBorder_integrable
  have hint_q : RectangleBorderIntegrable (logDeriv q) z w :=
    (continuousOn_logDeriv_rectangleBorder hq_an hq0).rectangleBorder_integrable
  have hrect : RectangleIntegral' (logDeriv (f + g)) z w = RectangleIntegral' (logDeriv f) z w := by
    rw [RectangleIntegral', RectangleIntegral', RectangleIntegral_congr hsplit, hint_f.add hint_q,
      rectangleIntegral_logDeriv_eq_zero_of_mem_slitPlane hq_an hq_slit, add_zero]
  rw [rectangleIntegral'_logDeriv_eq_finsum_analyticOrderNatAt hzw_re hzw_im (hf.add hg) hfg0,
    rectangleIntegral'_logDeriv_eq_finsum_analyticOrderNatAt hzw_re hzw_im hf hf0,
    ← natCast_finsum_mem, ← natCast_finsum_mem] at hrect
  exact_mod_cast hrect

private lemma uIcc_min_max (a b : ℝ) : [[min a b, max a b]] = [[a, b]] :=
  uIcc_of_le min_le_max

/-- Normalising the corners to `(min, min)` and `(max, max)` does not change the border. -/
private lemma rectangleBorder_minMax (z w : ℂ) :
    RectangleBorder ⟨min z.re w.re, min z.im w.im⟩ ⟨max z.re w.re, max z.im w.im⟩ =
      RectangleBorder z w := by
  ext p
  simp only [RectangleBorder, mem_union, mem_reProdIm, mem_singleton_iff, uIcc_min_max]
  rcases le_total z.re w.re with h1 | h1 <;> rcases le_total z.im w.im with h2 | h2 <;>
    simp only [min_eq_left h1, max_eq_right h1, min_eq_right h1, max_eq_left h1,
      min_eq_left h2, max_eq_right h2, min_eq_right h2, max_eq_left h2] <;> tauto

/-- **Rouché's theorem on a rectangle, any corners.** `rouche_rectangle` without the ordering
hypotheses on the corners: the rectangle and its border depend only on the unordered pairs
`{z.re, w.re}` and `{z.im, w.im}`. -/
theorem rouche_rectangle' {f g : ℂ → ℂ} {z w : ℂ}
    (hf : AnalyticOnNhd ℂ f (Rectangle z w)) (hg : AnalyticOnNhd ℂ g (Rectangle z w))
    (hlt : ∀ p ∈ RectangleBorder z w, ‖g p‖ < ‖f p‖) :
    ∑ᶠ p ∈ Rectangle z w, analyticOrderNatAt (f + g) p =
      ∑ᶠ p ∈ Rectangle z w, analyticOrderNatAt f p := by
  have hR : Rectangle ⟨min z.re w.re, min z.im w.im⟩ ⟨max z.re w.re, max z.im w.im⟩ =
      Rectangle z w := by
    simp only [Rectangle, uIcc_min_max]
  have hB := rectangleBorder_minMax z w
  have h := rouche_rectangle (z := ⟨min z.re w.re, min z.im w.im⟩)
    (w := ⟨max z.re w.re, max z.im w.im⟩) min_le_max min_le_max (hR ▸ hf) (hR ▸ hg) (hB ▸ hlt)
  rwa [hR] at h

#check @rectangleIntegral_logDeriv_eq_zero_of_mem_slitPlane
#check @rouche_rectangle
#check @rouche_rectangle'

/-! ## Instance and controls -/

section Controls

private lemma analyticOrderNatAt_eq_zero_of_ne {f : ℂ → ℂ} {p : ℂ} (hp : f p ≠ 0) :
    analyticOrderNatAt f p = 0 := by
  simp [analyticOrderNatAt, analyticOrderAt_eq_zero.2 (Or.inr hp)]

private lemma finsum_mem_eq_of_eq_zero_off {s : Set ℂ} {a : ℂ → ℕ} {c : ℂ} (hc : c ∈ s)
    (h : ∀ p ∈ s, p ≠ c → a p = 0) : ∑ᶠ p ∈ s, a p = a c := by
  rw [finsum_mem_eq_sum_of_inter_support_eq a (t := {c}), Finset.sum_singleton]
  ext p
  simp only [mem_inter_iff, Finset.coe_singleton, mem_singleton_iff, Function.mem_support]
  constructor
  · rintro ⟨hp, hne⟩
    exact ⟨by_contra fun hpc => hne (h p hp hpc), hne⟩
  · rintro ⟨rfl, hne⟩
    exact ⟨hc, hne⟩

/-- A point on the imaginary axis with `|im| ≤ 1` lies in the square with corners `-1 - i`,
`1 + i`. -/
private lemma mem_square_of_re_im {p : ℂ} (hre : p.re = 0) (him : |p.im| ≤ 1) :
    p ∈ Rectangle (-1 - I) (1 + I) := by
  rw [Rectangle, mem_reProdIm]
  simp only [sub_re, neg_re, one_re, I_re, add_re, sub_im, neg_im, one_im, I_im, add_im, hre]
  rw [uIcc_of_le (by norm_num), uIcc_of_le (by norm_num)]
  refine ⟨⟨by norm_num, by norm_num⟩, ?_⟩
  rw [abs_le] at him
  exact ⟨by linarith, by linarith⟩

private lemma zero_mem_square : (0 : ℂ) ∈ Rectangle (-1 - I) (1 + I) :=
  mem_square_of_re_im rfl (by simp)

/-- Every point of the border of the square with corners `-1 - i`, `1 + i` has norm `≥ 1`. -/
private lemma one_le_norm_of_mem_squareBorder {p : ℂ}
    (hp : p ∈ RectangleBorder (-1 - I) (1 + I)) : 1 ≤ ‖p‖ := by
  simp only [RectangleBorder, mem_union, mem_reProdIm, mem_singleton_iff, sub_re, neg_re, one_re,
    I_re, add_re, sub_im, neg_im, one_im, I_im, add_im] at hp
  rcases hp with ((⟨-, h⟩ | ⟨h, -⟩) | ⟨-, h⟩) | ⟨h, -⟩
  · have := abs_im_le_norm p; rw [h] at this; norm_num at this; exact this
  · have := abs_re_le_norm p; rw [h] at this; norm_num at this; exact this
  · have := abs_im_le_norm p; rw [h] at this; norm_num at this; exact this
  · have := abs_re_le_norm p; rw [h] at this; norm_num at this; exact this

private lemma ne_zero_of_mem_squareBorder {p : ℂ} (hp : p ∈ RectangleBorder (-1 - I) (1 + I)) :
    p ≠ 0 := fun h0 => by
  have := one_le_norm_of_mem_squareBorder hp
  rw [h0, norm_zero] at this
  norm_num at this

/-- `s²` has analytic order `2` at `0`. -/
private lemma analyticOrderNatAt_sq_zero : analyticOrderNatAt (fun s : ℂ => s ^ 2) 0 = 2 := by
  have hpow := analyticOrderNatAt_pow (f := (id : ℂ → ℂ)) (z₀ := 0) analyticAt_id 2
  have hid : analyticOrderNatAt (id : ℂ → ℂ) 0 = 1 := by simp [analyticOrderNatAt]
  rw [show (fun s : ℂ => s ^ 2) = id ^ 2 from rfl, hpow, hid]
  rfl

/-- The double zero of `s²` at `0` is its only zero in the square, counted twice. -/
theorem finsum_analyticOrderNatAt_sq_square :
    ∑ᶠ p ∈ Rectangle (-1 - I) (1 + I), analyticOrderNatAt (fun s : ℂ => s ^ 2) p = 2 := by
  rw [finsum_mem_eq_of_eq_zero_off zero_mem_square (fun p _ hp =>
    analyticOrderNatAt_eq_zero_of_ne (f := fun s : ℂ => s ^ 2) (pow_ne_zero 2 hp)),
    analyticOrderNatAt_sq_zero]

/-- The simple zero of `s` at `0` is its only zero in the square. -/
theorem finsum_analyticOrderNatAt_id_square :
    ∑ᶠ p ∈ Rectangle (-1 - I) (1 + I), analyticOrderNatAt (fun s : ℂ => s) p = 1 := by
  rw [finsum_mem_eq_of_eq_zero_off zero_mem_square (fun p _ hp =>
    analyticOrderNatAt_eq_zero_of_ne (f := fun s : ℂ => s) hp)]
  change analyticOrderNatAt (id : ℂ → ℂ) 0 = 1
  simp [analyticOrderNatAt]

/-- **Instance 1.** `s² + 1/2` has two zeros, counted with multiplicity, in the square with corners
`-1 - i`, `1 + i`. Rouché with `f = s²`, `g = 1/2`: on the border `‖s²‖ ≥ 1 > 1/2`. -/
theorem finsum_analyticOrderNatAt_sq_add_half_square :
    ∑ᶠ p ∈ Rectangle (-1 - I) (1 + I), analyticOrderNatAt (fun s : ℂ => s ^ 2 + 1 / 2) p = 2 := by
  have h := rouche_rectangle (f := fun s : ℂ => s ^ 2) (g := fun _ => (1 / 2 : ℂ))
    (z := -1 - I) (w := 1 + I)
    (by simp) (by simp) (fun p _ => by fun_prop) (fun p _ => analyticAt_const)
    (fun p hp => by
      have h1 := one_le_norm_of_mem_squareBorder hp
      rw [norm_pow]
      norm_num
      nlinarith)
  exact h.trans finsum_analyticOrderNatAt_sq_square

private lemma analyticOrderNatAt_mul_sub_sub {c d : ℂ} (hcd : c ≠ d) :
    analyticOrderNatAt ((· - c) * (· - d)) c = 1 := by
  rw [analyticOrderNatAt_mul (by fun_prop) (by fun_prop) (by simp) (by simp [hcd])]
  simp [analyticOrderNatAt, hcd]

/-- `i √2 / 2`, a square root of `-1/2`. -/
private def halfRoot : ℂ := ((Real.sqrt 2 / 2 : ℝ) : ℂ) * I

private lemma halfRoot_im : halfRoot.im = Real.sqrt 2 / 2 := by simp [halfRoot]

private lemma halfRoot_ne_neg : halfRoot ≠ -halfRoot := fun h => by
  have := congrArg Complex.im h
  rw [neg_im, halfRoot_im] at this
  have : 0 < Real.sqrt 2 := Real.sqrt_pos.2 (by norm_num)
  linarith

private lemma sq_add_half_eq :
    (fun s : ℂ => s ^ 2 + 1 / 2) = (· - halfRoot) * (· - -halfRoot) := by
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hsq : halfRoot ^ 2 = -1 / 2 := by
    simp only [halfRoot, mul_pow, I_sq, ← ofReal_pow, div_pow, h2]
    push_cast
    ring
  funext s
  simp only [Pi.mul_apply]
  linear_combination hsq

private lemma abs_halfRoot_im_le : |halfRoot.im| ≤ 1 := by
  rw [halfRoot_im, abs_le]
  have h2 : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h0 := Real.sqrt_nonneg 2
  constructor <;> nlinarith

/-- **Instance 2, by a route that uses neither Rouché nor the argument principle.** The zeros of
`s² + 1/2` are `± i √2 / 2`; both are simple and both lie in the square, so the count is
`1 + 1 = 2`, agreeing with `finsum_analyticOrderNatAt_sq_add_half_square`. -/
theorem finsum_analyticOrderNatAt_sq_add_half_square_direct :
    ∑ᶠ p ∈ Rectangle (-1 - I) (1 + I), analyticOrderNatAt (fun s : ℂ => s ^ 2 + 1 / 2) p = 2 := by
  rw [sq_add_half_eq]
  have ha : analyticOrderNatAt ((· - halfRoot) * (· - -halfRoot)) halfRoot = 1 :=
    analyticOrderNatAt_mul_sub_sub halfRoot_ne_neg
  have hb : analyticOrderNatAt ((· - halfRoot) * (· - -halfRoot)) (-halfRoot) = 1 := by
    rw [mul_comm]
    exact analyticOrderNatAt_mul_sub_sub (Ne.symm halfRoot_ne_neg)
  rw [finsum_mem_eq_sum_of_inter_support_eq _ (t := {halfRoot, -halfRoot}),
    Finset.sum_pair halfRoot_ne_neg, ha, hb]
  ext p
  simp only [mem_inter_iff, Function.mem_support, Finset.coe_insert, Finset.coe_singleton,
    mem_insert_iff, mem_singleton_iff]
  have hre : halfRoot.re = 0 := by simp [halfRoot]
  have him' : |(-halfRoot).im| ≤ 1 := by
    rw [neg_im, abs_neg]
    exact abs_halfRoot_im_le
  constructor
  · rintro ⟨-, hne⟩
    refine ⟨?_, hne⟩
    rcases eq_or_ne p halfRoot with h1 | h1
    · exact Or.inl h1
    rcases eq_or_ne p (-halfRoot) with h2 | h2
    · exact Or.inr h2
    exact absurd (analyticOrderNatAt_eq_zero_of_ne (f := (· - halfRoot) * (· - -halfRoot))
      (mul_ne_zero (sub_ne_zero.2 h1) (sub_ne_zero.2 h2))) hne
  · rintro ⟨rfl | rfl, hne⟩
    · exact ⟨mem_square_of_re_im hre abs_halfRoot_im_le, hne⟩
    · exact ⟨mem_square_of_re_im (by rw [neg_re, hre, neg_zero]) him', hne⟩

/-- Control 3 (the zeros move): `s² + 1/2` does not vanish at `0`, where `s²` has its double
zero. Rouché preserves the count, not the positions of the zeros. -/
theorem analyticOrderNatAt_sq_add_half_zero_ne :
    analyticOrderNatAt (fun s : ℂ => s ^ 2 + 1 / 2) 0 = 0 ∧
      analyticOrderNatAt (fun s : ℂ => s ^ 2) 0 = 2 :=
  ⟨analyticOrderNatAt_eq_zero_of_ne (f := fun s : ℂ => s ^ 2 + 1 / 2) (by norm_num),
    analyticOrderNatAt_sq_zero⟩

/-- Control 4 (negative: strictness is load-bearing). With `‖g p‖ ≤ ‖f p‖` on the border in place
of `<`, the conclusion of `rouche_rectangle` fails: `f = s`, `g = -s` on the square with corners
`-1 - i`, `1 + i` satisfy every other hypothesis, `f + g = 0` has order `⊤` at every point (read
as `0` by `analyticOrderNatAt`), and `f` has one zero. -/
theorem not_rouche_rectangle_of_le :
    ¬ ∀ (f g : ℂ → ℂ) (z w : ℂ), z.re ≤ w.re → z.im ≤ w.im →
      AnalyticOnNhd ℂ f (Rectangle z w) → AnalyticOnNhd ℂ g (Rectangle z w) →
      (∀ p ∈ RectangleBorder z w, ‖g p‖ ≤ ‖f p‖) →
      ∑ᶠ p ∈ Rectangle z w, analyticOrderNatAt (f + g) p =
        ∑ᶠ p ∈ Rectangle z w, analyticOrderNatAt f p := by
  intro H
  have h := H (fun s => s) (fun s => -s) (-1 - I) (1 + I) (by simp) (by simp)
    (fun p _ => analyticAt_id) (fun p _ => analyticAt_id.neg) (fun p _ => by simp)
  have h0 : ((fun s : ℂ => s) + fun s => -s) = 0 := by funext s; simp
  rw [h0, finsum_analyticOrderNatAt_id_square] at h
  simp [analyticOrderNatAt, analyticOrderAt_zero] at h

/-- The normalised integral of `logDeriv s` round the square with corners `-1 - i`, `1 + i` is
`1`: the simple zero of `s` at `0`. -/
theorem rectangleIntegral'_logDeriv_id_square :
    RectangleIntegral' (logDeriv (fun s : ℂ => s)) (-1 - I) (1 + I) = 1 := by
  rw [rectangleIntegral'_logDeriv_eq_finsum_analyticOrderNatAt (f := fun s : ℂ => s) (by simp)
    (by simp) (fun p _ => analyticAt_id) (fun p hp => ne_zero_of_mem_squareBorder hp),
    ← natCast_finsum_mem, finsum_analyticOrderNatAt_id_square, Nat.cast_one]

/-- Control 5 (negative: the slit-plane hypothesis is load-bearing). With only `h p ≠ 0` on the
border in place of `h p ∈ slitPlane`, the border integral of `logDeriv h` need not vanish: `h = s`
on the square with corners `-1 - i`, `1 + i` is analytic and nonzero on the border (which meets
the negative real axis at `-1`), and its normalised integral is `1`. -/
theorem not_rectangleIntegral_logDeriv_eq_zero_of_ne_zero :
    ¬ ∀ (h : ℂ → ℂ) (z w : ℂ), (∀ p ∈ RectangleBorder z w, AnalyticAt ℂ h p) →
      (∀ p ∈ RectangleBorder z w, h p ≠ 0) → RectangleIntegral (logDeriv h) z w = 0 := by
  intro H
  have h0 := H (fun s => s) (-1 - I) (1 + I) (fun p _ => analyticAt_id)
    (fun p hp => ne_zero_of_mem_squareBorder hp)
  have h1 := rectangleIntegral'_logDeriv_id_square
  rw [RectangleIntegral', h0, smul_zero] at h1
  exact zero_ne_one h1

/-- The edge lemma on a concrete function: `s + 3` maps the border of the square into the right
half-plane, so the border integral of its logarithmic derivative is `0`. -/
example : RectangleIntegral (logDeriv (fun s : ℂ => s + 3)) (-1 - I) (1 + I) = 0 := by
  refine rectangleIntegral_logDeriv_eq_zero_of_mem_slitPlane (fun p _ => by fun_prop)
    (fun p hp => Or.inl ?_)
  have hre := abs_re_le_norm p
  have hp' : p ∈ Rectangle (-1 - I) (1 + I) := rectangleBorder_subset_rectangle _ _ hp
  rw [Rectangle, mem_reProdIm] at hp'
  simp only [sub_re, neg_re, one_re, I_re, add_re] at hp'
  rw [uIcc_of_le (by norm_num)] at hp'
  simp only [add_re, re_ofNat]
  linarith [hp'.1.1]

end Controls

/-! ## Kernel guards -/

assert_pure_kernel continuousOn_logDeriv_rectangleBorder
assert_pure_kernel rectangleIntegral_logDeriv_eq_zero_of_mem_slitPlane
assert_pure_kernel rouche_rectangle
assert_pure_kernel rouche_rectangle'
assert_pure_kernel finsum_analyticOrderNatAt_sq_square
assert_pure_kernel finsum_analyticOrderNatAt_id_square
assert_pure_kernel finsum_analyticOrderNatAt_sq_add_half_square
assert_pure_kernel finsum_analyticOrderNatAt_sq_add_half_square_direct
assert_pure_kernel analyticOrderNatAt_sq_add_half_zero_ne
assert_pure_kernel not_rouche_rectangle_of_le
assert_pure_kernel rectangleIntegral'_logDeriv_id_square
assert_pure_kernel not_rectangleIntegral_logDeriv_eq_zero_of_ne_zero

#print axioms continuousOn_logDeriv_rectangleBorder
#print axioms rectangleIntegral_logDeriv_eq_zero_of_mem_slitPlane
#print axioms rouche_rectangle
#print axioms rouche_rectangle'
#print axioms finsum_analyticOrderNatAt_sq_square
#print axioms finsum_analyticOrderNatAt_id_square
#print axioms finsum_analyticOrderNatAt_sq_add_half_square
#print axioms finsum_analyticOrderNatAt_sq_add_half_square_direct
#print axioms analyticOrderNatAt_sq_add_half_zero_ne
#print axioms not_rouche_rectangle_of_le
#print axioms rectangleIntegral'_logDeriv_id_square
#print axioms not_rectangleIntegral_logDeriv_eq_zero_of_ne_zero

end PhysProof.RoucheRectangle
