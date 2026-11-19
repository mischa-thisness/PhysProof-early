import Mathlib.NumberTheory.Harmonic.ZetaAsymp
import Mathlib.NumberTheory.LSeries.SumCoeff
import Mathlib.NumberTheory.LSeries.Nonvanishing
import Mathlib.Analysis.MellinTransform
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.Complex.Convex
import Mathlib.Analysis.PSeries
import PhysProof.Util.AssertPureKernel

/-!
# The Riemann zeta function is negative on the real interval `(0, 1)`

One-line answer: for every real `σ` with `0 < σ < 1`, Mathlib's `riemannZeta σ` is a real number
with `riemannZeta σ ≤ σ / (σ - 1) < 0`. Hence `ζ` has no zero on the real segment `[0, 1)`, and
every zero of `ζ` with `0 ≤ re s` (in particular every zero in the critical strip
`0 < re s < 1`) has nonzero imaginary part.

## The mechanism

Write `G(s) = ∫_{t > 1} {t} t^(-s-1) dt`, where `{t} = Int.fract t` is the fractional part
(`termTSumC` below). Then:

1. `G` is the Mellin transform at `-s` of the bounded weight `1_{t > 1} {t}`
   (`termTSumC_eq_mellin`). The weight is `O(t^0)` at infinity and vanishes near `0`, so
   Mathlib's `mellin_differentiableAt_of_isBigO_rpow` makes `G` complex differentiable at every
   `s` with `0 < re s` (`differentiableAt_termTSumC`).
2. For `1 < re s`, Abel summation (`LSeries_eq_mul_integral_of_nonneg` with coefficients `1`)
   gives `ζ s = s ∫_{t > 1} ⌊t⌋ t^(-s-1) dt`; writing `⌊t⌋ = t - {t}` and
   `∫_{t > 1} t^(-s) dt = 1 / (s - 1)` yields `ζ s = 1 / (s - 1) + 1 - s G(s)`
   (`riemannZeta_eq_of_one_lt_re`).
3. Mathlib's `riemannZeta₀ s = ζ s - 1 / (s - 1)` (completed at `s = 1`) is entire. The identity
   theorem on the convex, hence connected, half-plane `{0 < re s}` extends
   `riemannZeta₀ s = 1 - s G(s)` from `{1 < re s}` to `{0 < re s}`
   (`riemannZeta₀_eq_one_sub_mul_termTSumC`), so
   `ζ s = 1 / (s - 1) + 1 - s G(s)` for `0 < re s`, `s ≠ 1`
   (`riemannZeta_eq_inv_sub_add_one_sub_mul_termTSumC`).
4. At real `σ > 0`, `G(σ)` is the real integral `termTSumR σ ≥ 0` (`termTSumC_ofReal`,
   `termTSumR_nonneg`), and it equals Mathlib's `ZetaAsymptotics.termTSum σ`
   (`termTSumR_eq_termTSum`): the unit intervals `[n, n+1]` of the integral are exactly
   Mathlib's `term n σ`. So for `0 < σ < 1`,
   `ζ σ = σ / (σ - 1) - σ G(σ) ≤ σ / (σ - 1) < 0`.

## Main results

* `termTSumC`: `s ↦ ∫_{t > 1} {t} t^(-s-1) dt`, complex differentiable on `{0 < re s}`
  (`differentiableAt_termTSumC`, `analyticOnNhd_termTSumC`). For real `σ > 0` it equals
  Mathlib's real `ZetaAsymptotics.termTSum σ` (`termTSumC_ofReal_eq_termTSum`), so it is a
  complex extension of that function from `(0, ∞)`. For `re s ≤ 0` the integrand is not
  integrable and the Bochner integral takes its junk value; nothing is claimed there.
* `riemannZeta_eq_inv_sub_add_one_sub_mul_termTSumC`: `ζ s = 1/(s-1) + 1 - s · termTSumC s`
  for `0 < re s`, `s ≠ 1`.
* `riemannZeta_ofReal_eq`: for real `0 < σ ≠ 1`,
  `ζ σ = ↑(1/(σ-1) + 1 - σ · ZetaAsymptotics.termTSum σ)`. This is the `riemannZeta` form of
  Mathlib's `ZetaAsymptotics.zeta_limit_aux1`. Mathlib states that lemma with the Dirichlet
  series `∑' n, 1/(n+1)^σ` in place of `ζ σ`, and only for `1 < σ`. For `0 < σ ≤ 1` the series
  diverges, its `tsum` is Lean's junk value `0`, and the series form is FALSE
  (`zeta_limit_aux1_series_form_fails`, kernel-checked below). So what extends past `σ = 1`
  is the identity for `ζ`, not Mathlib's literal series statement.
* `riemannZeta_re_le_of_mem_Ioo`: `(ζ σ).re ≤ σ / (σ - 1)` for `0 < σ < 1`.
* `riemannZeta_neg_of_mem_Ioo`: `(ζ σ).re < 0` and `(ζ σ).im = 0` for `0 < σ < 1`;
  `riemannZeta_ofReal_lt_zero_of_mem_Ioo` states this as `ζ σ < 0` in `ComplexOrder`, the
  convention of Mathlib's `riemannZeta_pos_of_one_lt`. `riemannZeta_neg_of_mem_Ico` adds
  `σ = 0` (from Mathlib's `ζ 0 = -1/2`).
* `riemannZeta_ne_zero_of_real_mem_Ioo`, `riemannZeta_ofReal_ne_zero_of_nonneg`: no zero on
  the real half-line `[0, ∞)` (the part `σ ≥ 1` is Mathlib's
  `riemannZeta_ne_zero_of_one_le_re`).
* `im_ne_zero_of_riemannZeta_eq_zero`: a zero `s` of `ζ` with `0 ≤ re s` has `im s ≠ 0`. In
  particular every nontrivial zero (`0 < re s < 1`) is off the real axis; the upper bound
  `re s < 1` is not needed. Applied to a `z : PhysProof.RiemannHypothesis.NontrivialZetaZero`
  (fields `val`, `re_pos`, `re_lt_one`, `isZero`; defined in the module
  `PhysProof.Targets.RiemannHypothesis`, which this module does not import) the term
  `im_ne_zero_of_riemannZeta_eq_zero z.isZero z.re_pos.le` proves `z.val.im ≠ 0`.

## Controls (kernel-checked)

* `negativity_fails_above_one`: the claim without `σ < 1` is false (`ζ 2 > 0`).
* `negativity_fails_at_neg_two`: the claim with `0 < σ` dropped is false (`ζ (-2) = 0`).
* `identity_fails_at_zero`: the continuation identity fails at `s = 0` (`ζ 0 = -1/2`, the
  right side is `0`), so `0 < re s` cannot be weakened to `0 ≤ re s`.
* `identity_fails_at_one`: the identity fails at `s = 1`, where Mathlib's junk value
  `ζ 1 = (γ - log (4π))/2` differs from the right side, which is `γ` (Lean's `1/0 = 0`);
  so `s ≠ 1` does work.
* `zeta_limit_aux1_series_form_fails`: for every `0 < σ ≤ 1`, the literal statement of Mathlib's
  `ZetaAsymptotics.zeta_limit_aux1` (with the series `∑' n, 1/(n+1)^σ` in place of `ζ σ`) is
  false. `zeta_limit_aux1_series_form_fails_needs_le_one` shows `σ ≤ 1` is needed there (at
  `σ = 2` Mathlib's lemma holds). This fixes the boundary of the comparison with Mathlib: the
  continuation in this module is a statement about `ζ`, not about the divergent series.
* Instance: at `σ = 1/2` the bound gives `(ζ (1/2)).re ≤ -1` (the true value is about
  `-1.4604`; that number is cited, not derived here).

## Scope

* Negativity is known to hold on all of `(-2, 1)`; the part `-2 < σ < 0` is a standard
  consequence of the functional equation and is NOT proved here. This module proves `[0, 1)`
  only. Nothing is proved about zeros off the real axis; in particular nothing toward the
  Riemann hypothesis beyond excluding real zeros with `re s ≥ 0`.
* The bound `ζ σ ≤ σ / (σ - 1)` is proved non-strict. It is strict in truth (`{t} > 0` on a set
  of positive measure makes `termTSumR σ > 0`), but that is not proved here.
-/

noncomputable section
open Complex Set MeasureTheory Filter Asymptotics
open scoped Topology

namespace PhysProof.ZetaRealAxisNegative

/-! ## The fractional-part weight and the integral `termTSumC` -/

/-- The weight `t ↦ 1_{t > 1} · {t}` with `{t} = Int.fract t`, as a complex-valued function. Its
Mellin transform at `-s` is `termTSumC s` (`termTSumC_eq_mellin`). -/
def fractWeight (t : ℝ) : ℂ := (Ioi (1 : ℝ)).indicator (fun t => ((Int.fract t : ℝ) : ℂ)) t

/-- `termTSumC s = ∫_{t > 1} {t} · t^(-(s+1)) dt` (complex power, `{t} = Int.fract t`). The
integrand is integrable on `(1, ∞)` when `0 < re s` (`integrableOn_fract_mul_cpow`); for
`re s ≤ 0` this module proves nothing about the value (if the integrand is not integrable the
Bochner integral is the junk value `0`). On real `σ > 0` it agrees with Mathlib's
`ZetaAsymptotics.termTSum σ` (`termTSumC_ofReal_eq_termTSum`). -/
def termTSumC (s : ℂ) : ℂ :=
  ∫ t in Ioi (1 : ℝ), ((Int.fract t : ℝ) : ℂ) * (t : ℂ) ^ (-(s + 1))

/-- The real integral `∫_{t > 1} {t} · t^(-(σ+1)) dt` (real power). Equal to `termTSumC σ`
(`termTSumC_ofReal`) and, for `σ > 0`, to Mathlib's `ZetaAsymptotics.termTSum σ`
(`termTSumR_eq_termTSum`). -/
def termTSumR (σ : ℝ) : ℝ := ∫ t in Ioi (1 : ℝ), Int.fract t * t ^ (-(σ + 1))

theorem measurable_fractWeight : Measurable fractWeight :=
  (Complex.measurable_ofReal.comp measurable_fract).indicator measurableSet_Ioi

theorem norm_fract_le_one (t : ℝ) : ‖((Int.fract t : ℝ) : ℂ)‖ ≤ 1 := by
  rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (Int.fract_nonneg t)]
  exact (Int.fract_lt_one t).le

theorem norm_fractWeight_le (t : ℝ) : ‖fractWeight t‖ ≤ 1 := by
  unfold fractWeight
  by_cases h : t ∈ Ioi (1 : ℝ)
  · rw [indicator_of_mem h]; exact norm_fract_le_one t
  · rw [indicator_of_notMem h]; simp

/-- `termTSumC s` is the Mellin transform of `fractWeight` at `-s`. Holds for every `s : ℂ`
(both sides are the same Bochner integral, junk or not). -/
theorem termTSumC_eq_mellin (s : ℂ) : termTSumC s = mellin fractWeight (-s) := by
  unfold termTSumC mellin fractWeight
  have h : ∀ t : ℝ, (t : ℂ) ^ (-s - 1) • (Ioi (1 : ℝ)).indicator
      (fun t => ((Int.fract t : ℝ) : ℂ)) t
      = (Ioi (1 : ℝ)).indicator
          (fun t => ((Int.fract t : ℝ) : ℂ) * (t : ℂ) ^ (-(s + 1))) t := by
    intro t
    by_cases ht : t ∈ Ioi (1 : ℝ)
    · rw [indicator_of_mem ht, indicator_of_mem ht, smul_eq_mul, mul_comm]
      congr 2; ring
    · rw [indicator_of_notMem ht, indicator_of_notMem ht, smul_zero]
  simp_rw [h]
  rw [setIntegral_indicator measurableSet_Ioi, Ioi_inter_Ioi]
  congr 2
  simp

theorem locallyIntegrable_fractWeight : LocallyIntegrable fractWeight :=
  (locallyIntegrable_const (1 : ℂ)).mono measurable_fractWeight.aestronglyMeasurable
    (Eventually.of_forall fun t => by simpa using norm_fractWeight_le t)

/-- The weight is bounded, i.e. `O(t ^ (-0))` at infinity. -/
theorem fractWeight_isBigO_atTop : fractWeight =O[atTop] (fun t : ℝ => t ^ (-(0 : ℝ))) :=
  IsBigO.of_bound 1 (Eventually.of_forall fun t => by simpa using norm_fractWeight_le t)

/-- The weight vanishes on `(0, 1]`, so it is `O(t ^ (-b))` at `0⁺` for every real `b`. -/
theorem fractWeight_isBigO_nhdsGT (b : ℝ) :
    fractWeight =O[𝓝[>] 0] (fun t : ℝ => t ^ (-b)) := by
  have h : fractWeight =ᶠ[𝓝[>] 0] (fun _ => (0 : ℂ)) := by
    filter_upwards [nhdsWithin_le_nhds (eventually_lt_nhds (zero_lt_one' ℝ))] with t ht
    exact indicator_of_notMem (fun h' => lt_asymm ht h') _
  exact h.trans_isBigO (isBigO_zero _ _)

/-- **Holomorphy.** `termTSumC` is complex differentiable at every `s` with `0 < re s`. -/
theorem differentiableAt_termTSumC {s : ℂ} (hs : 0 < s.re) :
    DifferentiableAt ℂ termTSumC s := by
  have h : DifferentiableAt ℂ (mellin fractWeight) (-s) :=
    mellin_differentiableAt_of_isBigO_rpow (a := 0) (b := -s.re - 1)
      (locallyIntegrable_fractWeight.locallyIntegrableOn _) fractWeight_isBigO_atTop
      (by simp; linarith) (fractWeight_isBigO_nhdsGT _) (by simp)
  have hfun : termTSumC = mellin fractWeight ∘ (fun z => -z) :=
    funext fun z => termTSumC_eq_mellin z
  rw [hfun]
  exact h.comp s differentiableAt_id.neg

/-- `termTSumC` is analytic on the open half-plane `{0 < re s}`. -/
theorem analyticOnNhd_termTSumC : AnalyticOnNhd ℂ termTSumC {s : ℂ | 0 < s.re} :=
  DifferentiableOn.analyticOnNhd
    (fun _ hz => (differentiableAt_termTSumC hz).differentiableWithinAt)
    (isOpen_lt continuous_const Complex.continuous_re)

/-- The integrand of `termTSumC s` is integrable on `(1, ∞)` when `0 < re s`. -/
theorem integrableOn_fract_mul_cpow {s : ℂ} (hs : 0 < s.re) :
    IntegrableOn (fun t : ℝ => ((Int.fract t : ℝ) : ℂ) * (t : ℂ) ^ (-(s + 1))) (Ioi 1) := by
  refine Integrable.mono' (integrableOn_Ioi_cpow_of_lt (a := -(s + 1))
    (by simp only [neg_re, add_re, one_re]; linarith) zero_lt_one).norm ?_ ?_
  · exact ((Complex.measurable_ofReal.comp measurable_fract).mul
      (Complex.measurable_ofReal.pow_const _)).aestronglyMeasurable
  · filter_upwards with t
    rw [norm_mul]
    calc ‖((Int.fract t : ℝ) : ℂ)‖ * ‖(t : ℂ) ^ (-(s + 1))‖
        ≤ 1 * ‖(t : ℂ) ^ (-(s + 1))‖ := by gcongr; exact norm_fract_le_one t
      _ = ‖(t : ℂ) ^ (-(s + 1))‖ := one_mul _

/-! ## The identity on `1 < re s` by Abel summation -/

theorem natFloor_eq_sub_fract {t : ℝ} (ht : 0 ≤ t) : (⌊t⌋₊ : ℝ) = t - Int.fract t := by
  rw [natCast_floor_eq_intCast_floor ht, ← Int.self_sub_floor]; ring

theorem integral_Ioi_one_cpow_neg {s : ℂ} (hs : 1 < s.re) :
    ∫ t in Ioi (1 : ℝ), (t : ℂ) ^ (-s) = 1 / (s - 1) := by
  rw [integral_Ioi_cpow_of_lt (by simp only [neg_re]; linarith) zero_lt_one]
  have h1 : s - 1 ≠ 0 := by
    intro h; have := congrArg Complex.re h; simp at this; linarith
  have h2 : -s + 1 ≠ 0 := by
    intro h; apply h1; linear_combination -h
  rw [ofReal_one, one_cpow]
  field_simp
  ring

/-- `ζ s = 1/(s-1) + 1 - s · termTSumC s` on the half-plane of absolute convergence
`1 < re s`, from Abel summation of the Dirichlet series with coefficients `1`. -/
theorem riemannZeta_eq_of_one_lt_re {s : ℂ} (hs : 1 < s.re) :
    riemannZeta s = 1 / (s - 1) + 1 - s * termTSumC s := by
  have hO : (fun n : ℕ ↦ ∑ k ∈ Finset.Icc 1 n, (1 : ℝ)) =O[atTop]
      fun n ↦ (n : ℝ) ^ (1 : ℝ) := by
    refine (isBigO_refl (fun n : ℕ => (n : ℝ)) atTop).congr (fun n => ?_) (fun n => ?_)
    · simp
    · simp
  have hL := LSeries_eq_mul_integral_of_nonneg (fun _ => (1 : ℝ)) zero_le_one hs hO
    (fun _ => zero_le_one)
  have hz : LSeries (fun _ : ℕ => ((1 : ℝ) : ℂ)) s = riemannZeta s := by
    have h1 : (fun _ : ℕ => ((1 : ℝ) : ℂ)) = 1 := by ext; simp
    rw [h1]; exact LSeries_one_eq_riemannZeta hs
  rw [hz] at hL
  rw [hL]
  have hint : ∫ t in Ioi (1 : ℝ), (∑ k ∈ Finset.Icc 1 ⌊t⌋₊, ((1 : ℝ) : ℂ)) * (t : ℂ) ^ (-(s + 1))
      = ∫ t in Ioi (1 : ℝ),
          ((t : ℂ) ^ (-s) - ((Int.fract t : ℝ) : ℂ) * (t : ℂ) ^ (-(s + 1))) := by
    refine setIntegral_congr_fun measurableSet_Ioi (fun t ht => ?_)
    have ht0 : (0 : ℝ) ≤ t := le_of_lt (lt_trans zero_lt_one ht)
    have htne : (t : ℂ) ≠ 0 := ofReal_ne_zero.mpr (ne_of_gt (lt_trans zero_lt_one ht))
    simp only [ofReal_one, Finset.sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul,
      mul_one]
    have hfl : ((⌊t⌋₊ : ℕ) : ℂ) = (t : ℂ) - ((Int.fract t : ℝ) : ℂ) := by
      have := natFloor_eq_sub_fract ht0
      exact_mod_cast congrArg (fun x : ℝ => (x : ℂ)) this
    rw [hfl, sub_mul]
    congr 1
    rw [show -s = -(s + 1) + 1 by ring, cpow_add _ _ htne, cpow_one, mul_comm]
  rw [hint, integral_sub (integrableOn_Ioi_cpow_of_lt (by simp only [neg_re]; linarith)
    zero_lt_one) (integrableOn_fract_mul_cpow (by linarith)), integral_Ioi_one_cpow_neg hs]
  have h1 : s - 1 ≠ 0 := by
    intro h; have := congrArg Complex.re h; simp at this; linarith
  unfold termTSumC
  field_simp
  ring

/-! ## Analytic continuation to `0 < re s` -/

/-- Mathlib's entire function `riemannZeta₀ = ζ - 1/(s-1)` (completed at `s = 1`) equals
`1 - s · termTSumC s` on the whole half-plane `0 < re s`, including `s = 1`. Identity theorem on
the convex half-plane, from agreement on `1 < re s`. -/
theorem riemannZeta₀_eq_one_sub_mul_termTSumC {s : ℂ} (hs : 0 < s.re) :
    riemannZeta₀ s = 1 - s * termTSumC s := by
  have hU : IsOpen {z : ℂ | 0 < z.re} := isOpen_lt continuous_const Complex.continuous_re
  have hf : AnalyticOnNhd ℂ riemannZeta₀ {z : ℂ | 0 < z.re} :=
    differentiable_riemannZeta₀.differentiableOn.analyticOnNhd hU
  have hg : AnalyticOnNhd ℂ (fun z => 1 - z * termTSumC z) {z : ℂ | 0 < z.re} :=
    DifferentiableOn.analyticOnNhd (fun z hz => ((differentiableAt_const _).sub
      (differentiableAt_id.mul (differentiableAt_termTSumC hz))).differentiableWithinAt) hU
  have h2 : riemannZeta₀ =ᶠ[𝓝 (2 : ℂ)] (fun z => 1 - z * termTSumC z) := by
    filter_upwards [(isOpen_lt continuous_const Complex.continuous_re).mem_nhds
      (show (1 : ℝ) < (2 : ℂ).re by norm_num)] with z hz
    have hz1 : z ≠ 1 := by rintro rfl; simp at hz
    simp only [riemannZeta₀, hz1, ↓reduceIte]
    rw [riemannZeta_eq_of_one_lt_re hz]
    ring
  exact hf.eqOn_of_preconnected_of_eventuallyEq hg (convex_halfSpace_re_gt 0).isPreconnected
    (show (0 : ℝ) < (2 : ℂ).re by norm_num) h2 hs

/-- **Continuation identity.** `ζ s = 1/(s-1) + 1 - s · termTSumC s` for `0 < re s`, `s ≠ 1`.
Both hypotheses are needed: see `identity_fails_at_zero` and `identity_fails_at_one`. -/
theorem riemannZeta_eq_inv_sub_add_one_sub_mul_termTSumC {s : ℂ} (hs : 0 < s.re)
    (hs1 : s ≠ 1) :
    riemannZeta s = 1 / (s - 1) + 1 - s * termTSumC s := by
  rw [riemannZeta_eq_inv_sub_add hs1, riemannZeta₀_eq_one_sub_mul_termTSumC hs]
  ring

/-! ## The real integral and Mathlib's `termTSum` -/

theorem termTSumR_nonneg (σ : ℝ) : 0 ≤ termTSumR σ :=
  setIntegral_nonneg measurableSet_Ioi fun t ht =>
    mul_nonneg (Int.fract_nonneg t) (Real.rpow_nonneg (le_of_lt (lt_trans zero_lt_one ht)) _)

/-- On the real axis `termTSumC` is the real integral `termTSumR`, cast to `ℂ` (every `σ`). -/
theorem termTSumC_ofReal (σ : ℝ) : termTSumC σ = termTSumR σ := by
  unfold termTSumC termTSumR
  rw [← integral_complex_ofReal]
  refine setIntegral_congr_fun measurableSet_Ioi (fun t ht => ?_)
  have ht0 : (0 : ℝ) ≤ t := le_of_lt (lt_trans zero_lt_one ht)
  rw [ofReal_mul, ofReal_cpow ht0]
  push_cast
  ring_nf

theorem integrableOn_fract_mul_rpow {σ : ℝ} (hσ : 0 < σ) :
    IntegrableOn (fun t : ℝ => Int.fract t * t ^ (-(σ + 1))) (Ioi 1) := by
  refine Integrable.mono' (integrableOn_Ioi_rpow_of_lt (a := -(σ + 1)) (by linarith)
    zero_lt_one) ?_ ?_
  · exact (measurable_fract.mul (measurable_id.pow_const _)).aestronglyMeasurable
  · filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
    have ht0 : (0 : ℝ) ≤ t := le_of_lt (lt_trans zero_lt_one ht)
    rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg (Int.fract_nonneg t),
      abs_of_nonneg (Real.rpow_nonneg ht0 _)]
    calc Int.fract t * t ^ (-(σ + 1)) ≤ 1 * t ^ (-(σ + 1)) := by
          gcongr; exact (Int.fract_lt_one t).le
      _ = t ^ (-(σ + 1)) := one_mul _

/-- On `[k+1, k+2]` the fractional part is `x - (k+1)` off the right endpoint, so the piece of
`termTSumR` there is Mathlib's `ZetaAsymptotics.term (k+1) σ` (every real `σ`). -/
theorem intervalIntegral_fract_eq_term (k : ℕ) (σ : ℝ) :
    ∫ x in ((k : ℝ) + 1)..((k : ℝ) + 1 + 1), Int.fract x * x ^ (-(σ + 1))
      = ZetaAsymptotics.term (k + 1) σ := by
  unfold ZetaAsymptotics.term
  push_cast
  refine intervalIntegral.integral_congr_ae ?_
  filter_upwards [Measure.ae_ne volume ((k : ℝ) + 1 + 1)] with x hx hmem
  rw [uIoc_of_le (by linarith)] at hmem
  have hlt : x < (k : ℝ) + 1 + 1 := lt_of_le_of_ne hmem.2 hx
  have hx0 : 0 < x := by linarith [hmem.1, (Nat.cast_nonneg k : (0 : ℝ) ≤ k)]
  have hfr : Int.fract x = x - ((k : ℝ) + 1) := by
    rw [Int.fract_eq_iff]
    refine ⟨by linarith [hmem.1], by linarith, (k : ℤ) + 1, ?_⟩
    push_cast; ring
  rw [hfr, Real.rpow_neg hx0.le, div_eq_mul_inv]

/-- For `σ > 0` the terms `ZetaAsymptotics.term (n+1) σ` sum to `termTSumR σ`. -/
theorem hasSum_term_termTSumR {σ : ℝ} (hσ : 0 < σ) :
    HasSum (fun n => ZetaAsymptotics.term (n + 1) σ) (termTSumR σ) := by
  rw [hasSum_iff_tendsto_nat_of_nonneg (fun n => ZetaAsymptotics.term_nonneg (n + 1) σ)]
  have hlim := intervalIntegral_tendsto_integral_Ioi (μ := volume) 1
    (integrableOn_fract_mul_rpow hσ)
    (tendsto_atTop_add_const_right _ 1 tendsto_natCast_atTop_atTop)
  refine hlim.congr (fun N => ?_)
  have hsum := intervalIntegral.sum_integral_adjacent_intervals
    (f := fun x : ℝ => Int.fract x * x ^ (-(σ + 1))) (μ := volume)
    (a := fun k : ℕ => (k : ℝ) + 1) (n := N) (fun k _ => ?_)
  · simp only [Nat.cast_zero, zero_add, Nat.cast_add, Nat.cast_one] at hsum
    rw [← hsum]
    refine Finset.sum_congr rfl (fun k _ => ?_)
    exact intervalIntegral_fract_eq_term k σ
  · have hk : (0 : ℝ) ≤ k := Nat.cast_nonneg k
    rw [intervalIntegrable_iff_integrableOn_Ioc_of_le (by push_cast; linarith)]
    refine (integrableOn_fract_mul_rpow hσ).mono_set (fun x hx => ?_)
    simp only [mem_Ioi]
    have := hx.1
    linarith

/-- For real `σ > 0`, the integral `termTSumR σ` is Mathlib's `ZetaAsymptotics.termTSum σ`. -/
theorem termTSumR_eq_termTSum {σ : ℝ} (hσ : 0 < σ) :
    termTSumR σ = ZetaAsymptotics.termTSum σ :=
  (hasSum_term_termTSumR hσ).tsum_eq.symm

/-- `termTSumC` extends Mathlib's real `ZetaAsymptotics.termTSum` from `(0, ∞)`. -/
theorem termTSumC_ofReal_eq_termTSum {σ : ℝ} (hσ : 0 < σ) :
    termTSumC σ = ZetaAsymptotics.termTSum σ := by
  rw [termTSumC_ofReal, termTSumR_eq_termTSum hσ]

/-! ## The real form and the sign on `(0, 1)` -/

/-- **Real form.** For real `σ > 0`, `σ ≠ 1`:
`ζ σ = ↑(1/(σ-1) + 1 - σ · ZetaAsymptotics.termTSum σ)`. This is the `riemannZeta` form of
Mathlib's `ZetaAsymptotics.zeta_limit_aux1`, which Mathlib states with the Dirichlet series
`∑' n, 1/(n+1)^σ` in place of `ζ σ` and only for `1 < σ`. For `0 < σ ≤ 1` that series diverges
and the series form is false (`zeta_limit_aux1_series_form_fails`); the extension past `σ = 1`
is for `ζ`, not for the series. -/
theorem riemannZeta_ofReal_eq {σ : ℝ} (h0 : 0 < σ) (h1 : σ ≠ 1) :
    riemannZeta σ = ((1 / (σ - 1) + 1 - σ * ZetaAsymptotics.termTSum σ : ℝ) : ℂ) := by
  rw [riemannZeta_eq_inv_sub_add_one_sub_mul_termTSumC (by simpa using h0)
    (by exact_mod_cast h1), termTSumC_ofReal_eq_termTSum h0]
  push_cast
  ring

/-- The same real form with the integral `termTSumR σ = ∫_{t>1} {t} t^(-σ-1) dt`. -/
theorem riemannZeta_ofReal_eq_termTSumR {σ : ℝ} (h0 : 0 < σ) (h1 : σ ≠ 1) :
    riemannZeta σ = ((1 / (σ - 1) + 1 - σ * termTSumR σ : ℝ) : ℂ) := by
  rw [termTSumR_eq_termTSum h0]
  exact riemannZeta_ofReal_eq h0 h1

/-- **Upper bound.** For `0 < σ < 1`, `(ζ σ).re ≤ σ / (σ - 1)`. -/
theorem riemannZeta_re_le_of_mem_Ioo {σ : ℝ} (h0 : 0 < σ) (h1 : σ < 1) :
    (riemannZeta σ).re ≤ σ / (σ - 1) := by
  rw [riemannZeta_ofReal_eq_termTSumR h0 h1.ne, ofReal_re]
  have hne : σ - 1 ≠ 0 := by linarith
  have hsplit : 1 / (σ - 1) + 1 = σ / (σ - 1) := by field_simp; ring
  have := mul_nonneg h0.le (termTSumR_nonneg σ)
  linarith

/-- **Negativity on `(0, 1)`.** For `0 < σ < 1`, `ζ σ` is real and negative. -/
theorem riemannZeta_neg_of_mem_Ioo {σ : ℝ} (h0 : 0 < σ) (h1 : σ < 1) :
    (riemannZeta σ).re < 0 ∧ (riemannZeta σ).im = 0 := by
  refine ⟨(riemannZeta_re_le_of_mem_Ioo h0 h1).trans_lt
    (div_neg_of_pos_of_neg h0 (by linarith)), ?_⟩
  rw [riemannZeta_ofReal_eq h0 h1.ne, ofReal_im]

open scoped ComplexOrder in
/-- Negativity on `(0, 1)` in Mathlib's `ComplexOrder` convention (compare
`riemannZeta_pos_of_one_lt`). -/
theorem riemannZeta_ofReal_lt_zero_of_mem_Ioo {σ : ℝ} (h0 : 0 < σ) (h1 : σ < 1) :
    riemannZeta σ < 0 :=
  Complex.lt_def.mpr ⟨(riemannZeta_neg_of_mem_Ioo h0 h1).1, (riemannZeta_neg_of_mem_Ioo h0 h1).2⟩

/-- Negativity on `[0, 1)`: the endpoint `σ = 0` is Mathlib's `ζ 0 = -1/2`. -/
theorem riemannZeta_neg_of_mem_Ico {σ : ℝ} (h0 : 0 ≤ σ) (h1 : σ < 1) :
    (riemannZeta σ).re < 0 ∧ (riemannZeta σ).im = 0 := by
  rcases h0.eq_or_lt with rfl | h0
  · rw [ofReal_zero, riemannZeta_zero]; norm_num
  · exact riemannZeta_neg_of_mem_Ioo h0 h1

/-- No zero of `ζ` on the real interval `(0, 1)`. -/
theorem riemannZeta_ne_zero_of_real_mem_Ioo {σ : ℝ} (h0 : 0 < σ) (h1 : σ < 1) :
    riemannZeta σ ≠ 0 := by
  intro h
  have := (riemannZeta_neg_of_mem_Ioo h0 h1).1
  rw [h, zero_re] at this
  exact lt_irrefl _ this

/-- No zero of `ζ` on the real half-line `[0, ∞)`. The part `σ ≥ 1` is Mathlib's
`riemannZeta_ne_zero_of_one_le_re`; `σ = 0` is `ζ 0 = -1/2`. -/
theorem riemannZeta_ofReal_ne_zero_of_nonneg {σ : ℝ} (h : 0 ≤ σ) : riemannZeta σ ≠ 0 := by
  rcases lt_or_ge σ 1 with h1 | h1
  · intro hz
    have := (riemannZeta_neg_of_mem_Ico h h1).1
    rw [hz, zero_re] at this
    exact lt_irrefl _ this
  · exact riemannZeta_ne_zero_of_one_le_re (by simpa using h1)

/-- **Zeros with `0 ≤ re s` are off the real axis.** Every zero `s` of Mathlib's `riemannZeta`
with `0 ≤ re s` has `im s ≠ 0`. In particular every nontrivial zero (`0 < re s < 1`) is not
real; the bound `re s < 1` is not needed (see the instance below). -/
theorem im_ne_zero_of_riemannZeta_eq_zero {s : ℂ} (hz : riemannZeta s = 0)
    (h0 : 0 ≤ s.re) : s.im ≠ 0 := by
  intro him
  have hs : s = (s.re : ℂ) := Complex.ext (by simp) (by simp [him])
  rw [hs] at hz
  exact riemannZeta_ofReal_ne_zero_of_nonneg h0 hz

/-- Instance in the shape of `PhysProof.RiemannHypothesis.NontrivialZetaZero` (fields `val`,
`re_pos`, `re_lt_one`, `isZero`, here unbundled as `s`, `h0`, `_h1`, `hz`): a zero in the
critical strip has nonzero imaginary part. For a bundled `z` the conclusion is `z.val.im ≠ 0`. -/
example (s : ℂ) (hz : riemannZeta s = 0) (h0 : 0 < s.re) (_h1 : s.re < 1) : s.im ≠ 0 :=
  im_ne_zero_of_riemannZeta_eq_zero hz h0.le

/-! ## Controls -/

/-- Mutant (drop `σ < 1`): false, since `ζ 2 > 0`. -/
theorem negativity_fails_above_one : ¬ ∀ σ : ℝ, 0 < σ → (riemannZeta σ).re < 0 := by
  intro h
  have h2 := h 2 two_pos
  have hp := riemannZeta_re_pos_of_one_lt (x := 2) one_lt_two
  linarith

/-- Mutant (drop `0 < σ`): false, since `ζ (-2) = 0` (a trivial zero). -/
theorem negativity_fails_at_neg_two : ¬ ∀ σ : ℝ, σ < 1 → (riemannZeta σ).re < 0 := by
  intro h
  have h2 := h (-2) (by norm_num)
  have hz : riemannZeta ((-2 : ℝ) : ℂ) = 0 := by
    have := riemannZeta_neg_two_mul_nat_add_one 0
    push_cast at this ⊢
    simpa using this
  rw [hz, zero_re] at h2
  exact lt_irrefl _ h2

/-- Mutant (weaken `0 < re s` to `0 ≤ re s`): the continuation identity fails at `s = 0`, where
`ζ 0 = -1/2` but the right side is `1/(0-1) + 1 - 0 = 0`. -/
theorem identity_fails_at_zero : riemannZeta 0 ≠ 1 / (0 - 1) + 1 - 0 * termTSumC 0 := by
  rw [riemannZeta_zero]
  norm_num

/-- Mutant (drop `s ≠ 1`): the continuation identity fails at `s = 1`. There Mathlib's junk value
is `ζ 1 = (γ - log (4π))/2`, while the right side is `1/0 + 1 - (1 - γ) = γ` (Lean's `1/0 = 0`;
`termTSumC 1 = termTSum 1 = 1 - γ` by Mathlib's `ZetaAsymptotics.term_tsum_one`). They differ
because `γ + log (4π) > 0` (`γ > 1/2`, `4π > 1`). -/
theorem identity_fails_at_one : riemannZeta 1 ≠ 1 / (1 - 1) + 1 - 1 * termTSumC 1 := by
  have hC : termTSumC 1 = ((1 - Real.eulerMascheroniConstant : ℝ) : ℂ) := by
    have h := termTSumC_ofReal_eq_termTSum (σ := 1) one_pos
    rw [ofReal_one] at h
    rw [h, ZetaAsymptotics.termTSum, ZetaAsymptotics.term_tsum_one.tsum_eq]
  have hz : riemannZeta 1 =
      ((Real.eulerMascheroniConstant - Real.log (4 * Real.pi)) / 2 : ℝ) := by
    rw [riemannZeta_one, ofReal_div, ofReal_sub, ofReal_log (by positivity)]
    norm_cast
  rw [hC, hz]
  intro h
  have h' := congrArg Complex.re h
  simp only [ofReal_re, sub_self, div_zero, zero_add, one_mul, sub_re, one_re] at h'
  have hγ := Real.one_half_lt_eulerMascheroniConstant
  have hlog : 0 < Real.log (4 * Real.pi) := Real.log_pos (by linarith [Real.two_le_pi])
  linarith

/-- **Boundary of the comparison with Mathlib.** Mathlib's `ZetaAsymptotics.zeta_limit_aux1`
states `(∑' n, 1/(n+1)^σ) - 1/(σ-1) = 1 - σ · termTSum σ` for `1 < σ`, with the Dirichlet series
where this module has `ζ σ`. For every `0 < σ ≤ 1` that series form is false. The series is not
summable (`Real.summable_one_div_nat_add_rpow`), so its `tsum` is Lean's junk value `0`. For
`σ < 1` the left side is then `1/(1-σ) > 1`, while the right side is `≤ 1` because
`termTSum σ ≥ 0`. At `σ = 1` the left side is `0 - 1/0 = 0` and the right side is
`1 - (1 - γ) = γ > 0` (Mathlib's `term_tsum_one`). So `riemannZeta_ofReal_eq` extends the `ζ`
form of `zeta_limit_aux1` past `σ = 1`, and does not extend its literal series form. -/
theorem zeta_limit_aux1_series_form_fails {σ : ℝ} (h0 : 0 < σ) (h1 : σ ≤ 1) :
    (∑' n : ℕ, 1 / (n + 1 : ℝ) ^ σ) - 1 / (σ - 1) ≠ 1 - σ * ZetaAsymptotics.termTSum σ := by
  intro h
  have hns : ¬ Summable (fun n : ℕ => 1 / (n + 1 : ℝ) ^ σ) := by
    intro hs
    have habs : Summable (fun n : ℕ => 1 / |(n : ℝ) + 1| ^ σ) := by
      refine hs.congr (fun n => ?_)
      rw [abs_of_nonneg (by positivity)]
    have := (Real.summable_one_div_nat_add_rpow 1 σ).mp habs
    linarith
  rw [tsum_eq_zero_of_not_summable hns, zero_sub] at h
  rcases h1.lt_or_eq with h1 | rfl
  · have hT : 0 ≤ ZetaAsymptotics.termTSum σ :=
      tsum_nonneg fun n => ZetaAsymptotics.term_nonneg (n + 1) σ
    have hpos : 0 < 1 - σ := by linarith
    have hflip : -(1 / (σ - 1)) = 1 / (1 - σ) := by
      rw [show (1 : ℝ) - σ = -(σ - 1) by ring, div_neg]
    have hgt : 1 < 1 / (1 - σ) := by
      rw [lt_div_iff₀ hpos]
      linarith
    have := mul_nonneg h0.le hT
    linarith
  · have hT : ZetaAsymptotics.termTSum 1 = 1 - Real.eulerMascheroniConstant :=
      ZetaAsymptotics.term_tsum_one.tsum_eq
    rw [hT] at h
    norm_num at h
    have hγ := Real.one_half_lt_eulerMascheroniConstant
    linarith

/-- The bound `σ ≤ 1` in `zeta_limit_aux1_series_form_fails` is needed: at `σ = 2` the series
form holds (Mathlib's `zeta_limit_aux1`). -/
theorem zeta_limit_aux1_series_form_fails_needs_le_one :
    ¬ ∀ σ : ℝ, 0 < σ →
      (∑' n : ℕ, 1 / (n + 1 : ℝ) ^ σ) - 1 / (σ - 1) ≠ 1 - σ * ZetaAsymptotics.termTSum σ :=
  fun h => h 2 two_pos (ZetaAsymptotics.zeta_limit_aux1 one_lt_two)

/-- Instance at `σ = 1/2`: the series form of `zeta_limit_aux1` is false, while the `ζ` form
(`riemannZeta_ofReal_eq`) holds there. -/
example : ¬ ((∑' n : ℕ, 1 / (n + 1 : ℝ) ^ (1 / 2 : ℝ)) - 1 / ((1 / 2 : ℝ) - 1)
    = 1 - (1 / 2 : ℝ) * ZetaAsymptotics.termTSum (1 / 2)) :=
  zeta_limit_aux1_series_form_fails (by norm_num) (by norm_num)

/-- Instance at `σ = 1`: the series form is false at the pole as well. -/
example : (∑' n : ℕ, 1 / (n + 1 : ℝ) ^ (1 : ℝ)) - 1 / ((1 : ℝ) - 1)
    ≠ 1 - (1 : ℝ) * ZetaAsymptotics.termTSum 1 :=
  zeta_limit_aux1_series_form_fails one_pos le_rfl

/-- Instance at `σ = 1/2`: `(ζ (1/2)).re ≤ -1`. -/
example : (riemannZeta ((1 / 2 : ℝ) : ℂ)).re ≤ -1 := by
  have h := riemannZeta_re_le_of_mem_Ioo (σ := 1 / 2) (by norm_num) (by norm_num)
  norm_num at h ⊢
  linarith

/-- Instance at `σ = 1/2`: `ζ (1/2)` is real and negative. -/
example : (riemannZeta ((1 / 2 : ℝ) : ℂ)).re < 0 ∧ (riemannZeta ((1 / 2 : ℝ) : ℂ)).im = 0 :=
  riemannZeta_neg_of_mem_Ioo (by norm_num) (by norm_num)

/-- Instance: the real form at `σ = 1/2` reads `ζ (1/2) = -1 - termTSum (1/2) / 2`. -/
example : riemannZeta ((1 / 2 : ℝ) : ℂ) =
    ((-1 - ZetaAsymptotics.termTSum (1 / 2) / 2 : ℝ) : ℂ) := by
  rw [riemannZeta_ofReal_eq (by norm_num) (by norm_num)]
  congr 1
  norm_num
  ring

/-- Instance at `σ = 2`, inside the range `1 < σ` of Mathlib's `zeta_limit_aux1`. -/
example : riemannZeta ((2 : ℝ) : ℂ) =
    ((1 / (2 - 1) + 1 - 2 * ZetaAsymptotics.termTSum 2 : ℝ) : ℂ) :=
  riemannZeta_ofReal_eq two_pos (by norm_num)

#check @riemannZeta_eq_inv_sub_add_one_sub_mul_termTSumC
#check @riemannZeta_ofReal_eq
#check @riemannZeta_neg_of_mem_Ioo
#check @riemannZeta_ne_zero_of_real_mem_Ioo
#check @im_ne_zero_of_riemannZeta_eq_zero

assert_pure_kernel fractWeight
assert_pure_kernel termTSumC
assert_pure_kernel termTSumR
assert_pure_kernel measurable_fractWeight
assert_pure_kernel norm_fract_le_one
assert_pure_kernel norm_fractWeight_le
assert_pure_kernel termTSumC_eq_mellin
assert_pure_kernel locallyIntegrable_fractWeight
assert_pure_kernel fractWeight_isBigO_atTop
assert_pure_kernel fractWeight_isBigO_nhdsGT
assert_pure_kernel differentiableAt_termTSumC
assert_pure_kernel analyticOnNhd_termTSumC
assert_pure_kernel integrableOn_fract_mul_cpow
assert_pure_kernel natFloor_eq_sub_fract
assert_pure_kernel integral_Ioi_one_cpow_neg
assert_pure_kernel riemannZeta_eq_of_one_lt_re
assert_pure_kernel riemannZeta₀_eq_one_sub_mul_termTSumC
assert_pure_kernel riemannZeta_eq_inv_sub_add_one_sub_mul_termTSumC
assert_pure_kernel termTSumR_nonneg
assert_pure_kernel termTSumC_ofReal
assert_pure_kernel integrableOn_fract_mul_rpow
assert_pure_kernel intervalIntegral_fract_eq_term
assert_pure_kernel hasSum_term_termTSumR
assert_pure_kernel termTSumR_eq_termTSum
assert_pure_kernel termTSumC_ofReal_eq_termTSum
assert_pure_kernel riemannZeta_ofReal_eq
assert_pure_kernel riemannZeta_ofReal_eq_termTSumR
assert_pure_kernel riemannZeta_re_le_of_mem_Ioo
assert_pure_kernel riemannZeta_neg_of_mem_Ioo
assert_pure_kernel riemannZeta_ofReal_lt_zero_of_mem_Ioo
assert_pure_kernel riemannZeta_neg_of_mem_Ico
assert_pure_kernel riemannZeta_ne_zero_of_real_mem_Ioo
assert_pure_kernel riemannZeta_ofReal_ne_zero_of_nonneg
assert_pure_kernel im_ne_zero_of_riemannZeta_eq_zero
assert_pure_kernel negativity_fails_above_one
assert_pure_kernel negativity_fails_at_neg_two
assert_pure_kernel identity_fails_at_zero
assert_pure_kernel identity_fails_at_one
assert_pure_kernel zeta_limit_aux1_series_form_fails
assert_pure_kernel zeta_limit_aux1_series_form_fails_needs_le_one

#print axioms riemannZeta_eq_inv_sub_add_one_sub_mul_termTSumC
#print axioms termTSumC_ofReal_eq_termTSum
#print axioms riemannZeta_ofReal_eq
#print axioms riemannZeta_neg_of_mem_Ioo
#print axioms riemannZeta_ne_zero_of_real_mem_Ioo
#print axioms riemannZeta_ofReal_ne_zero_of_nonneg
#print axioms im_ne_zero_of_riemannZeta_eq_zero
#print axioms identity_fails_at_one
#print axioms zeta_limit_aux1_series_form_fails
#print axioms zeta_limit_aux1_series_form_fails_needs_le_one

end PhysProof.ZetaRealAxisNegative
