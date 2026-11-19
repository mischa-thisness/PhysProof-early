import PhysProof.Analysis.ComplexAnalysis.Residues.ArgumentPrinciple
import Mathlib.NumberTheory.Harmonic.ZetaAsymp
import Mathlib.NumberTheory.LSeries.ZetaZeros
import PhysProof.Util.AssertPureKernel

/-!
# Counting the zeros of `ζ` in a rectangle by the argument principle

For a closed axis-parallel rectangle `R = Rectangle z w` (`z.re ≤ w.re`, `z.im ≤ w.im`) whose
border `RectangleBorder z w` contains neither a zero of Mathlib's `riemannZeta` nor the pole
`s = 1`, the normalized contour integral of `ζ'/ζ` counts the zeros of `ζ` in `R` with
multiplicity and counts the pole at `1` as `-1`:

  `(1 / 2πi) ∮_∂R ζ'/ζ = ∑_{ρ ∈ R, ζ ρ = 0} ord_ρ ζ  -  [1 ∈ R]`.

The proof instantiates the in-tree rectangle argument principle
`rectangleIntegral'_logDeriv_eq_finsum_order` (`ArgumentPrinciple.lean`). What `ζ` must supply is
meromorphy on all of `ℂ` and its order at every point; Mathlib has neither as a lemma (a grep of
the pinned Mathlib for `MeromorphicOn riemannZeta`, `MeromorphicAt riemannZeta` and
`meromorphicAt_riemannZeta` finds nothing), so they are proved here.

## What is proved

* `meromorphicOn_riemannZeta`: `ζ` is meromorphic on `univ`. Off `1` it is analytic (Mathlib's
  `analyticOn_riemannZeta`); near `1` it agrees off `1` with `(s - 1)⁻¹ * riemannZeta₁ s`
  (Mathlib's `riemannZeta_eq_inv_sub_mul`), with `riemannZeta₁` entire.
* `meromorphicOrderAt_riemannZeta_one`: the order of `ζ` at `1` is `-1` (a simple pole), because
  `riemannZeta₁ 1 = 1 ≠ 0`. `not_analyticAt_riemannZeta_one` follows.
* `meromorphicOrderAt_riemannZeta_of_ne_one`: at every `p ≠ 1` the order of `ζ` is the finite
  natural number `analyticOrderNatAt riemannZeta p`, its order of vanishing (the multiplicity of
  `p` as a zero, `0` where `ζ p ≠ 0`). Finiteness, i.e. `ζ` is not locally zero anywhere, comes
  from the connectedness of `ℂ` and the finite order at `1`.
* `rectangleIntegral'_logDeriv_riemannZeta` (main theorem): under the orientation hypotheses,
  `hone : 1 ∉ RectangleBorder z w` and `hzero : ∀ p ∈ RectangleBorder z w, ζ p ≠ 0`,
  `RectangleIntegral' (logDeriv riemannZeta) z w` equals the sum of `analyticOrderNatAt ζ p` over
  the finite set `R ∩ riemannZetaZeros` (finite by Mathlib's
  `IsCompact.inter_riemannZetaZeros_finite`), minus `1` if `1 ∈ R` and minus `0` otherwise.
* `rectangleIntegral'_logDeriv_riemannZeta_eq_intCast`: the same value written as the cast of an
  explicit integer.
* `rectangleIntegral'_logDeriv_riemannZeta_of_one_notMem`: if `1 ∉ R`, the integral is the cast of
  a natural number, the number of zeros of `ζ` in `R` counted with multiplicity. This is the
  form a zero-counting function `N(T)` starts from.

## The border hypothesis has two clauses

`hzero` alone does not keep the pole off the border. Mathlib's junk value at the pole is
`ζ 1 = (γ - log (4π)) / 2` (`riemannZeta_one`), which is nonzero (`riemannZeta_one_ne_zero`). The
generic theorem needs order `0` on the border, and the order at `1` is `-1`. So `hone` is a
separate hypothesis; control 4 exhibits a rectangle where `hzero` holds and `hone` fails. That
shows only that `hzero` does not imply `hone`. It does not show that the identity fails without
`hone`: the value of the integral when `1` lies on the border is not examined here.

## Controls (end of file)

1. `rectangleIntegral'_logDeriv_riemannZeta_of_one_lt_re`: if `1 < z.re` and `1 < w.re`, both
   sides of the main identity are `0`, each computed without the argument principle: the
   integral by Cauchy's theorem for rectangles (`HolomorphicOn.vanishesOnRectangle`, with
   `ζ'/ζ` holomorphic on `{1 < re s}`), the count by Mathlib's
   `riemannZeta_ne_zero_of_one_lt_re` (no zeros) and `1 ∉ R`. No orientation hypothesis is
   needed there. A concrete instance (corners `2` and `3 + i`) is the `example` after it.
2. `rectangleIntegral'_logDeriv_riemannZeta_square_one`: for every sufficiently small `δ > 0`
   (the eventually-filter `𝓝[>] 0`; no explicit `δ` is given), the square of half-side `δ`
   centred at `1` (`Square 1 δ` in `Rectangle.lean`) contains no zero of `ζ`, and the integral
   over it is `-1`: the pole alone. The zero-free square comes from Mathlib's non-quantitative
   `riemannZeta_eventually_ne_zero_nhds_one`. The value `-1` is an instance of the main theorem
   (the proof applies `rectangleIntegral'_logDeriv_riemannZeta`), not an independent computation,
   so it is not separate evidence for the sign of the pole term.
3. `not_forall_rectangleIntegral'_logDeriv_riemannZeta_eq_zeros` (negative): the variant of the
   main theorem without the `- [1 ∈ R]` term is false as a universal statement. On a square of
   control 2 every hypothesis holds, the integral is `-1` (via control 2, hence via the main
   theorem), and the zero sum is `0`. The mutant fails on its value (`-1 = 0`), not on a type.
4. `riemannZeta_ne_zero_on_border_with_pole` (negative): on the rectangle with corners `1` and
   `2 + i` every border point has `ζ p ≠ 0` (all have `re p ≥ 1`; Mathlib's
   `riemannZeta_ne_zero_of_one_le_re` covers the junk value at `1`), while `1` lies on that border
   and `ζ` has order `-1 ≠ 0` there. So `hzero` does not imply `hone`, and the border hypothesis
   of the generic argument principle fails at `1`. This control does not compute the integral
   over that rectangle and claims nothing about its value.

## Scope: what is not proved here

* No statement about where any zero of `ζ` lies, and no numerics: the sum over zeros is whatever
  `ζ` makes it. Controls 1 and 2 only use zero-free regions already in Mathlib.
* No asymptotics for `N(T)` (Riemann–von Mangoldt), no argument of `ζ` along the critical line,
  no growth estimates. This module is the starting identity only and does not clear the Riemann
  pillar blocker.
* Only axis-parallel rectangles, and the integral is the ported `RectangleIntegral'` (four
  interval integrals of boundary values, normalized by `1 / 2πi`), as in `ArgumentPrinciple.lean`.

Every public declaration is guarded by `assert_pure_kernel` at the end of the file.
-/

noncomputable section

namespace PhysProof.ZetaZeroCounting

open _root_.Complex Filter Topology
open _root_.Set
open PhysProof.ComplexAnalysis.RectangleResidues

/-! ## Meromorphy and order of `ζ` -/

/-- **`ζ` is meromorphic on `ℂ`.** Off `1` it is analytic; near `1` it agrees, off `1`, with
`(s - 1)⁻¹ * riemannZeta₁ s` for the entire function `riemannZeta₁`. -/
theorem meromorphicOn_riemannZeta : MeromorphicOn riemannZeta univ := by
  intro s _
  rcases eq_or_ne s 1 with rfl | hs
  · have hm : MeromorphicAt (fun s : ℂ => (s - 1)⁻¹ * riemannZeta₁ s) 1 :=
      ((MeromorphicAt.id 1).sub (MeromorphicAt.const 1 1)).inv.mul
        (differentiable_riemannZeta₁.analyticAt 1).meromorphicAt
    refine hm.congr ?_
    filter_upwards [self_mem_nhdsWithin] with s hs
    exact (riemannZeta_eq_inv_sub_mul hs).symm
  · exact (analyticOn_riemannZeta s hs).meromorphicAt

/-- **The pole of `ζ` at `1` is simple:** the order of `ζ` at `1` is `-1`. Off `1`,
`ζ s = (s - 1)^(-1) • riemannZeta₁ s` with `riemannZeta₁` analytic and `riemannZeta₁ 1 = 1`. -/
theorem meromorphicOrderAt_riemannZeta_one :
    meromorphicOrderAt riemannZeta 1 = ((-1 : ℤ) : WithTop ℤ) := by
  rw [meromorphicOrderAt_eq_int_iff (meromorphicOn_riemannZeta 1 trivial)]
  refine ⟨riemannZeta₁, differentiable_riemannZeta₁.analyticAt 1, by simp, ?_⟩
  filter_upwards [self_mem_nhdsWithin] with s hs
  rw [riemannZeta_eq_inv_sub_mul hs, zpow_neg_one, smul_eq_mul]

/-- At every `p ≠ 1` the meromorphic order of `ζ` is the finite natural number
`analyticOrderNatAt riemannZeta p`, the order of vanishing of `ζ` at `p` (`0` where `ζ p ≠ 0`).
In particular `ζ` is not locally zero anywhere: its order at `1` is finite and `ℂ` is
connected. -/
theorem meromorphicOrderAt_riemannZeta_of_ne_one {p : ℂ} (hp : p ≠ 1) :
    meromorphicOrderAt riemannZeta p = ((analyticOrderNatAt riemannZeta p : ℤ) : WithTop ℤ) := by
  have han : AnalyticAt ℂ riemannZeta p := analyticOn_riemannZeta p hp
  have hne : meromorphicOrderAt riemannZeta p ≠ ⊤ :=
    meromorphicOn_riemannZeta.meromorphicOrderAt_ne_top_of_isPreconnected isPreconnected_univ
      (mem_univ 1) (mem_univ p)
      (by rw [meromorphicOrderAt_riemannZeta_one]; exact WithTop.coe_ne_top)
  rw [han.meromorphicOrderAt_eq] at hne ⊢
  have htop : analyticOrderAt riemannZeta p ≠ ⊤ := by
    intro h; rw [h] at hne; exact hne rfl
  rw [← Nat.cast_analyticOrderNatAt htop]
  simp

/-- `ζ` is not analytic at `1`: an analytic function has order `≥ 0`, and the order at `1` is
`-1`. So Mathlib's `analyticOrderNatAt riemannZeta 1` is its junk value `0`. -/
theorem not_analyticAt_riemannZeta_one : ¬ AnalyticAt ℂ riemannZeta 1 := by
  intro h
  have h1 := meromorphicOrderAt_riemannZeta_one
  rw [h.meromorphicOrderAt_eq] at h1
  cases hn : analyticOrderAt riemannZeta 1 with
  | top => rw [hn] at h1; exact WithTop.top_ne_coe h1
  | coe n =>
    rw [hn, ENat.map_natCast] at h1
    have := WithTop.coe_injective h1
    omega

/-! ## The argument principle for `ζ` -/

open scoped Classical in
/-- **Zeros of `ζ` in a rectangle, by the argument principle.** Let `z.re ≤ w.re`,
`z.im ≤ w.im`, and suppose the border of `R = Rectangle z w` avoids the pole (`hone`) and the
zeros of `ζ` (`hzero`). Then `(1 / 2πi) ∮_∂R ζ'/ζ` is the number of zeros of `ζ` in `R` counted
with multiplicity (`analyticOrderNatAt`), summed over the finite set `R ∩ riemannZetaZeros`,
minus `1` if the pole `1` lies in `R`.

The proof uses both border clauses, and `hzero` does not imply `hone`
(`riemannZeta_ne_zero_on_border_with_pole`). Whether the identity itself fails when the pole
sits on the border is not examined here. -/
theorem rectangleIntegral'_logDeriv_riemannZeta {z w : ℂ}
    (hzw_re : z.re ≤ w.re) (hzw_im : z.im ≤ w.im)
    (hone : (1 : ℂ) ∉ RectangleBorder z w)
    (hzero : ∀ p ∈ RectangleBorder z w, riemannZeta p ≠ 0) :
    RectangleIntegral' (logDeriv riemannZeta) z w =
      (∑ p ∈ ((isCompact_rectangle z w).inter_riemannZetaZeros_finite).toFinset,
          (analyticOrderNatAt riemannZeta p : ℂ)) -
        if (1 : ℂ) ∈ Rectangle z w then 1 else 0 := by
  set R := Rectangle z w
  have hZ := (isCompact_rectangle z w).inter_riemannZetaZeros_finite
  have hborder : ∀ p ∈ RectangleBorder z w, meromorphicOrderAt riemannZeta p = 0 := by
    intro p hp
    have hp1 : p ≠ 1 := by rintro rfl; exact hone hp
    exact (analyticOn_riemannZeta p hp1).meromorphicNFAt.meromorphicOrderAt_eq_zero_iff.2
      (hzero p hp)
  rw [rectangleIntegral'_logDeriv_eq_finsum_order hzw_re hzw_im
    (fun p _ => meromorphicOn_riemannZeta p trivial) hborder]
  -- pointwise: the order is the order of vanishing, minus one at the pole
  have hpt : ∀ p : ℂ, ((meromorphicOrderAt riemannZeta p).untop₀ : ℂ) =
      (analyticOrderNatAt riemannZeta p : ℂ) + -(if p = 1 then 1 else 0) := by
    intro p
    rcases eq_or_ne p 1 with rfl | hp
    · rw [meromorphicOrderAt_riemannZeta_one, WithTop.untop₀_coe,
        analyticOrderNatAt_of_not_analyticAt not_analyticAt_riemannZeta_one]
      simp
    · rw [meromorphicOrderAt_riemannZeta_of_ne_one hp, WithTop.untop₀_coe]
      simp [hp]
  have hsupp : ∀ p, (analyticOrderNatAt riemannZeta p : ℂ) ≠ 0 → riemannZeta p = 0 := by
    intro p hp
    have h1 : analyticOrderNatAt riemannZeta p ≠ 0 := by exact_mod_cast hp
    have h2 : analyticOrderAt riemannZeta p ≠ 0 := fun h => h1 (by simp [analyticOrderNatAt, h])
    exact (analyticOrderAt_ne_zero.1 h2).2
  have hA : (R ∩ Function.support fun p => (analyticOrderNatAt riemannZeta p : ℂ)).Finite :=
    hZ.subset fun p hp => ⟨hp.1, hsupp p hp.2⟩
  have hB : (R ∩ Function.support fun p : ℂ => -(if p = 1 then (1 : ℂ) else 0)).Finite :=
    (Set.finite_singleton (1 : ℂ)).subset fun p hp => by
      by_contra h
      exact hp.2 (by simp [show p ≠ 1 from h])
  rw [finsum_mem_congr rfl (fun p _ => hpt p), finsum_mem_add_distrib' hA hB, sub_eq_add_neg]
  congr 1
  · refine finsum_mem_eq_sum_of_subset _ ?_ ?_
    · rintro p ⟨hp, hne⟩
      exact hZ.mem_toFinset.2 ⟨hp, hsupp p hne⟩
    · intro p hp
      exact (hZ.mem_toFinset.1 hp).1
  · by_cases h1 : (1 : ℂ) ∈ R
    · rw [ite_eq_left h1]
      rw [finsum_mem_eq_sum_of_subset (t := {1}) _ ?_ (by simpa using h1)]
      · simp
      · rintro p ⟨_, hne⟩
        by_contra h
        exact hne (by simp [show p ≠ 1 by simpa using h])
    · rw [ite_eq_right h1, neg_zero]
      refine finsum_mem_eq_zero_of_forall_eq_zero fun p hp => ?_
      have : p ≠ 1 := by rintro rfl; exact h1 hp
      simp [this]

open scoped Classical in
/-- **Integer-valued.** Under the hypotheses of `rectangleIntegral'_logDeriv_riemannZeta`, the
normalized integral of `ζ'/ζ` over the rectangle is the cast of the integer
`(number of zeros in R with multiplicity) - [1 ∈ R]`. -/
theorem rectangleIntegral'_logDeriv_riemannZeta_eq_intCast {z w : ℂ}
    (hzw_re : z.re ≤ w.re) (hzw_im : z.im ≤ w.im)
    (hone : (1 : ℂ) ∉ RectangleBorder z w)
    (hzero : ∀ p ∈ RectangleBorder z w, riemannZeta p ≠ 0) :
    RectangleIntegral' (logDeriv riemannZeta) z w =
      ((((∑ p ∈ ((isCompact_rectangle z w).inter_riemannZetaZeros_finite).toFinset,
          analyticOrderNatAt riemannZeta p : ℕ) : ℤ) -
        if (1 : ℂ) ∈ Rectangle z w then 1 else 0 : ℤ) : ℂ) := by
  rw [rectangleIntegral'_logDeriv_riemannZeta hzw_re hzw_im hone hzero]
  split_ifs <;> push_cast <;> rfl

/-- **Zero count away from the pole.** If `1 ∉ Rectangle z w` (so `hone` is automatic) and the
border avoids the zeros of `ζ`, the normalized integral of `ζ'/ζ` is the cast of a natural number:
the number of zeros of `ζ` in the rectangle counted with multiplicity. -/
theorem rectangleIntegral'_logDeriv_riemannZeta_of_one_notMem {z w : ℂ}
    (hzw_re : z.re ≤ w.re) (hzw_im : z.im ≤ w.im)
    (h1 : (1 : ℂ) ∉ Rectangle z w)
    (hzero : ∀ p ∈ RectangleBorder z w, riemannZeta p ≠ 0) :
    RectangleIntegral' (logDeriv riemannZeta) z w =
      ((∑ p ∈ ((isCompact_rectangle z w).inter_riemannZetaZeros_finite).toFinset,
          analyticOrderNatAt riemannZeta p : ℕ) : ℂ) := by
  classical
  rw [rectangleIntegral'_logDeriv_riemannZeta hzw_re hzw_im
    (fun h => h1 (rectangleBorder_subset_rectangle z w h)) hzero]
  simp [h1]

#check @meromorphicOn_riemannZeta
#check @rectangleIntegral'_logDeriv_riemannZeta
#check @rectangleIntegral'_logDeriv_riemannZeta_of_one_notMem

/-! ## Controls -/

section Controls

open scoped Classical in
/-- Control 1: in the half-plane `re s > 1` both sides of the main identity vanish, each by a
route that does not use the argument principle. The integral is `0` by Cauchy's theorem for
rectangles (`ζ'/ζ` is holomorphic on `{1 < re s}`, where `ζ` is analytic and, by Mathlib's
`riemannZeta_ne_zero_of_one_lt_re`, nonzero). The count side is `0 - 0`: no zeros and no pole in
the rectangle. Only `1 < z.re` and `1 < w.re` are assumed, with no orientation hypothesis. -/
theorem rectangleIntegral'_logDeriv_riemannZeta_of_one_lt_re {z w : ℂ}
    (hz : 1 < z.re) (hw : 1 < w.re) :
    RectangleIntegral' (logDeriv riemannZeta) z w = 0 ∧
      ((∑ p ∈ ((isCompact_rectangle z w).inter_riemannZetaZeros_finite).toFinset,
          (analyticOrderNatAt riemannZeta p : ℂ)) -
        if (1 : ℂ) ∈ Rectangle z w then 1 else 0) = 0 := by
  have hR : ∀ p ∈ Rectangle z w, 1 < p.re := by
    intro p hp
    have := hp.1
    rw [Set.mem_preimage, Set.mem_uIcc] at this
    rcases this with h | h <;> linarith [h.1]
  have hU : Rectangle z w ⊆ {s : ℂ | 1 < s.re} := hR
  refine ⟨?_, ?_⟩
  · -- Cauchy's theorem: `logDeriv ζ` is holomorphic on `{1 < re s}`
    have hholo : HolomorphicOn (logDeriv riemannZeta) {s : ℂ | 1 < s.re} := by
      intro s hs
      have hs1 : s ≠ 1 := by rintro rfl; simp at hs
      have han : AnalyticAt ℂ riemannZeta s := analyticOn_riemannZeta s hs1
      have hd : DifferentiableAt ℂ (fun t => deriv riemannZeta t / riemannZeta t) s :=
        han.deriv.differentiableAt.div han.differentiableAt
          (riemannZeta_ne_zero_of_one_lt_re hs)
      exact hd.differentiableWithinAt
    rw [RectangleIntegral', hholo.vanishesOnRectangle hU, smul_zero]
  · have h1 : (1 : ℂ) ∉ Rectangle z w := fun h => by simpa using hR 1 h
    have hZ := (isCompact_rectangle z w).inter_riemannZetaZeros_finite
    rw [Finset.sum_eq_zero fun p hp => absurd (hZ.mem_toFinset.1 hp).2
      (riemannZeta_ne_zero_of_one_lt_re (hR p (hZ.mem_toFinset.1 hp).1))]
    simp [h1]

/-- Control 1, concrete instance: the rectangle with corners `2` and `3 + i`. -/
example : RectangleIntegral' (logDeriv riemannZeta) 2 (3 + I) = 0 :=
  (rectangleIntegral'_logDeriv_riemannZeta_of_one_lt_re (by norm_num) (by norm_num)).1

/-- Control 2: for every sufficiently small `δ > 0` (an eventually statement; no explicit `δ`),
the square of half-side `δ` centred at `1` (`Square 1 δ`) contains no zero of `ζ`, and the
normalized integral of `ζ'/ζ` over it is `-1`: the simple pole at `1`, counted negatively. The
zero-free square comes from Mathlib's `riemannZeta_eventually_ne_zero_nhds_one`, which gives no
size. The `-1` is an instance of the main theorem `rectangleIntegral'_logDeriv_riemannZeta`, not an
independent computation. -/
theorem rectangleIntegral'_logDeriv_riemannZeta_square_one :
    ∀ᶠ δ : ℝ in 𝓝[>] 0,
      (∀ p ∈ Rectangle (-(δ : ℂ) - δ * I + 1) ((δ : ℂ) + δ * I + 1), riemannZeta p ≠ 0) ∧
      RectangleIntegral' (logDeriv riemannZeta) (-(δ : ℂ) - δ * I + 1) ((δ : ℂ) + δ * I + 1) =
        -1 := by
  classical
  obtain ⟨c, hc, hsq⟩ :=
    (Complex.nhds_hasBasis_square 1).eventually_iff.1 riemannZeta_eventually_ne_zero_nhds_one
  filter_upwards [Ioc_mem_nhdsGT hc] with δ ⟨hδ, hδc⟩
  have hsub : Square 1 δ ⊆ Square 1 c := square_subset_square hδ hδc
  have hnz : ∀ p ∈ Rectangle (-(δ : ℂ) - δ * I + 1) ((δ : ℂ) + δ * I + 1), riemannZeta p ≠ 0 :=
    fun p hp => hsq (hsub hp)
  refine ⟨hnz, ?_⟩
  have hnhds : Rectangle (-(δ : ℂ) - δ * I + 1) ((δ : ℂ) + δ * I + 1) ∈ 𝓝 (1 : ℂ) :=
    square_mem_nhds 1 hδ.ne'
  rw [rectangleIntegral'_logDeriv_riemannZeta (by simp; linarith) (by simp; linarith)
    (not_mem_rectangleBorder_of_rectangle_mem_nhds hnhds)
    (fun p hp => hnz p (rectangleBorder_subset_rectangle _ _ hp))]
  have hZ := (isCompact_rectangle (-(δ : ℂ) - δ * I + 1)
    ((δ : ℂ) + δ * I + 1)).inter_riemannZetaZeros_finite
  rw [Finset.sum_eq_zero fun p hp => absurd (hZ.mem_toFinset.1 hp).2
    (hnz p (hZ.mem_toFinset.1 hp).1)]
  simp [mem_of_mem_nhds hnhds]

/-- Control 3 (negative): the variant of `rectangleIntegral'_logDeriv_riemannZeta` without the
pole term `- [1 ∈ R]` is false as a statement about all rectangles. On a small square of
control 2 every hypothesis holds, the integral is `-1` (from control 2, hence from the main
theorem) and the zero sum is `0`. -/
theorem not_forall_rectangleIntegral'_logDeriv_riemannZeta_eq_zeros :
    ¬ ∀ z w : ℂ, z.re ≤ w.re → z.im ≤ w.im → (1 : ℂ) ∉ RectangleBorder z w →
      (∀ p ∈ RectangleBorder z w, riemannZeta p ≠ 0) →
      RectangleIntegral' (logDeriv riemannZeta) z w =
        ∑ p ∈ ((isCompact_rectangle z w).inter_riemannZetaZeros_finite).toFinset,
          (analyticOrderNatAt riemannZeta p : ℂ) := by
  intro h
  obtain ⟨δ, ⟨hnz, hint⟩, hδ⟩ :=
    (rectangleIntegral'_logDeriv_riemannZeta_square_one.and self_mem_nhdsWithin).exists
  have hδ : (0 : ℝ) < δ := hδ
  have hnhds : Rectangle (-(δ : ℂ) - δ * I + 1) ((δ : ℂ) + δ * I + 1) ∈ 𝓝 (1 : ℂ) :=
    square_mem_nhds 1 hδ.ne'
  have := h _ _ (by simp; linarith) (by simp; linarith)
    (not_mem_rectangleBorder_of_rectangle_mem_nhds hnhds)
    (fun p hp => hnz p (rectangleBorder_subset_rectangle _ _ hp))
  have hZ := (isCompact_rectangle (-(δ : ℂ) - δ * I + 1)
    ((δ : ℂ) + δ * I + 1)).inter_riemannZetaZeros_finite
  rw [hint, Finset.sum_eq_zero fun p hp => absurd (hZ.mem_toFinset.1 hp).2
    (hnz p (hZ.mem_toFinset.1 hp).1)] at this
  norm_num at this

/-- Control 4 (negative): avoiding the zeros of `ζ` on the border does not keep the pole off
it. On the rectangle with corners `1` and `2 + i`, `ζ p ≠ 0` at every border point (all have
`re p ≥ 1`; Mathlib's `riemannZeta_ne_zero_of_one_le_re` includes the nonzero junk value at `1`),
yet `1` is a corner of that rectangle, and the order of `ζ` there is `-1 ≠ 0`, so the border
hypothesis of the generic argument principle fails. Nothing is claimed about the value of the
integral over this rectangle. -/
theorem riemannZeta_ne_zero_on_border_with_pole :
    (∀ p ∈ RectangleBorder 1 (2 + I), riemannZeta p ≠ 0) ∧
      (1 : ℂ) ∈ RectangleBorder 1 (2 + I) ∧ meromorphicOrderAt riemannZeta 1 ≠ 0 := by
  refine ⟨fun p hp => ?_, left_mem_rectangleBorder 1 (2 + I), ?_⟩
  · have h := (rectangleBorder_subset_rectangle _ _ hp).1
    rw [Set.mem_preimage, Set.mem_uIcc] at h
    apply riemannZeta_ne_zero_of_one_le_re
    rcases h with h | h
    · simpa using h.1
    · norm_num at h; linarith [h.1, h.2]
  · rw [meromorphicOrderAt_riemannZeta_one]
    exact_mod_cast (by norm_num : (-1 : ℤ) ≠ 0)

end Controls

/-! ## Kernel guards -/

assert_pure_kernel meromorphicOn_riemannZeta
assert_pure_kernel meromorphicOrderAt_riemannZeta_one
assert_pure_kernel meromorphicOrderAt_riemannZeta_of_ne_one
assert_pure_kernel not_analyticAt_riemannZeta_one
assert_pure_kernel rectangleIntegral'_logDeriv_riemannZeta
assert_pure_kernel rectangleIntegral'_logDeriv_riemannZeta_eq_intCast
assert_pure_kernel rectangleIntegral'_logDeriv_riemannZeta_of_one_notMem
assert_pure_kernel rectangleIntegral'_logDeriv_riemannZeta_of_one_lt_re
assert_pure_kernel rectangleIntegral'_logDeriv_riemannZeta_square_one
assert_pure_kernel not_forall_rectangleIntegral'_logDeriv_riemannZeta_eq_zeros
assert_pure_kernel riemannZeta_ne_zero_on_border_with_pole

#print axioms meromorphicOn_riemannZeta
#print axioms meromorphicOrderAt_riemannZeta_one
#print axioms meromorphicOrderAt_riemannZeta_of_ne_one
#print axioms not_analyticAt_riemannZeta_one
#print axioms rectangleIntegral'_logDeriv_riemannZeta
#print axioms rectangleIntegral'_logDeriv_riemannZeta_eq_intCast
#print axioms rectangleIntegral'_logDeriv_riemannZeta_of_one_notMem
#print axioms rectangleIntegral'_logDeriv_riemannZeta_of_one_lt_re
#print axioms rectangleIntegral'_logDeriv_riemannZeta_square_one
#print axioms not_forall_rectangleIntegral'_logDeriv_riemannZeta_eq_zeros
#print axioms riemannZeta_ne_zero_on_border_with_pole

end PhysProof.ZetaZeroCounting
