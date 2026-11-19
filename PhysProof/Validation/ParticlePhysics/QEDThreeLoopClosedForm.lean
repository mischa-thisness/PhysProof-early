/- @dashboard
id: qed_three_loop_closed_form
label: Electron g-2 three-loop coefficient from its closed form
phase: 10
difficulty: medium
blocks:
blockedBy: qed_two_loop_closed_form, electron_gminus2_test
desc: Evaluates the Laporta–Remiddi closed form of the three-loop QED coefficient of the electron anomalous magnetic moment, 28259/5184 + (17101/810)π² − (298/9)π² ln 2 + (139/18)ζ(3) − (239/2160)π⁴ + (83/72)π²ζ(3) − (215/24)ζ(5) + (100/3)(Li₄(1/2) + ln⁴2/24 − π² ln²2/24). ζ(3) and ζ(5) are Mathlib's riemannZeta 3 and riemannZeta 5, each bracketed by explicit terms plus a two-sided telescoping tail; Li₄(1/2) is its defining series, bracketed by sixteen terms plus a geometric tail. Terms as large as 226 cancel to 1.18; the kernel shows the closed form lies in (1.18124140, 1.18124150), within 6×10⁻⁸ of the 10-digit literal used by the g-2 test, and that, at the encoded CODATA-2022 α, the residual of the Fan 2023 measurement against the three-loop sum with both closed forms lies in (−5.2, −4.9)×10⁻¹¹. That this closed form is the coefficient of the 72 three-loop Feynman diagrams is cited, not derived.
relevance: The theory side of the electron g-2 comparison no longer rests on a copied 10-digit decimal at three loops; the decimal is checked against its exact formula to 6×10⁻⁸, and the remaining residual has the sign and order of magnitude of the cited four-loop term.
ref: Laporta and Remiddi, Phys. Lett. B 379, 283 (1996)
-/

/- NARRATIVE
The three-loop coefficient of the electron anomalous magnetic moment is the number
1.181241456587… multiplying (α/π)³. Laporta and Remiddi found it in closed form in
1996, as a combination of a rational, π², π² ln 2, ζ(3), π⁴, π²ζ(3), ζ(5) and
Li₄(1/2) with ln⁴2 and π² ln²2. The g-2 test file carries it as a 10-digit decimal
literal. This module evaluates the closed form inside the kernel. The individual
terms are as large as 226 and cancel to 1.18, so every constant needs a tight
trap. Mathlib supplies π to 20 digits and ln 2 to 10⁻¹⁰. ζ(3) is trapped by twenty
explicit terms and a telescoping tail (window 8×10⁻¹⁰). ζ(5) is trapped by ten
explicit terms and a new quartic telescoper 9/(36m² + 48m + d), m = n(n+1), whose
step remainder is an exact rational function of fixed sign (window 1.4×10⁻¹⁰).
Li₄(1/2) = Σ 1/(2ᵏk⁴) is trapped by sixteen terms and a geometric tail. Exact
rational interval arithmetic then puts the closed form in (1.18124140, 1.18124150).
-/

/- PLAIN
The number that sets the third correction to the electron's magnetism is now
computed from its exact recipe rather than copied as a decimal. The recipe adds
and subtracts eight pieces, some as large as 226, that nearly cancel down to 1.18,
so each piece has to be pinned down to about a billionth. Three infinite sums in
the recipe are handled by adding their first terms exactly and trapping the rest
between two quantities whose values are known exactly.
confidence: 85
breaks: The recipe itself comes from evaluating 72 Feynman diagrams in 1996; that step is cited, and the kernel only checks the arithmetic of the recipe.
-/

import PhysProof.Validation.ParticlePhysics.QEDTwoLoopClosedForm
import PhysProof.Util.AssertPureKernel
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Analysis.PSeries
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Topology.Algebra.InfiniteSum.Real

/-! # Laporta–Remiddi three-loop g−2 coefficient from its closed form

One-line answer: the closed form
`28259/5184 + (17101/810)π² − (298/9)π² ln 2 + (139/18)ζ(3) − (239/2160)π⁴
 + (83/72)π²ζ(3) − (215/24)ζ(5) + (100/3)(Li₄(1/2) + ln⁴2/24 − π² ln²2/24)`,
with `ζ(3)`, `ζ(5)` Mathlib's `riemannZeta 3`, `riemannZeta 5` and `Li₄(1/2)` its defining
series, lies in `(1.18124140, 1.18124150)`, within `6×10⁻⁸` of the 10-digit literal
`eg2_w6_qedThreeLoopCoeff`; at the encoded CODATA-2022 `α`, the Fan 2023 residual against
the three-loop sum with both closed forms lies in `(−5.2×10⁻¹¹, −4.9×10⁻¹¹)`.

## Main definitions

* `zetaFive` — `ζ(5)` as the real series `Σ_{n≥0} 1/(n+1)⁵`.
* `polylogFourHalf` — `Li₄(1/2)` as its defining series `Σ_{n≥0} (1/2)^{n+1}/(n+1)⁴`.
* `laportaRemiddi` — the Laporta–Remiddi closed form (with `aperyConstant` for `ζ(3)`).

## Main results

* `riemannZeta_five_eq_zetaFive` — `riemannZeta 5 = zetaFive`, so the `ζ(5)` here is
  Mathlib's Riemann zeta at `5`.
* `laportaRemiddi_eq_riemannZeta_form` — the closed form with `(riemannZeta 3).re` and
  `(riemannZeta 5).re` in place of the series.
* `aperyConstant_bracket_twenty` / `aperyConstant_bracket_tight` — `ζ(3)` to `8×10⁻¹⁰`
  (twenty terms; the two-loop module's ten-term window `4.2×10⁻⁸` is too wide here,
  since `ζ(3)` enters with weight `≈ 19`).
* `zetaFive_bracket_exact` / `zetaFive_bracket` — `ζ(5)` to `1.4×10⁻¹⁰`.
* `polylogFourHalf_bracket_exact` / `polylogFourHalf_bracket` — `Li₄(1/2)` to `9.1×10⁻¹¹`.
* `laportaRemiddi_bracket` — `1.18124140 < A₁⁽⁶⁾ < 1.18124150`.
* `qedThreeLoopCoeff_matches_closed_form_sharp` — `|A₁⁽⁶⁾ − eg2_w6_qedThreeLoopCoeff| < 6×10⁻⁸`.
* `three_loop_qed_residual_from_closed_form_bracket` — with `A₁⁽⁴⁾ = petermannSommerfield`
  and `A₁⁽⁶⁾ = laportaRemiddi`,
  `−5.2×10⁻¹¹ < a_e^{Fan 2023} − (α/(2π) + A₁⁽⁴⁾(α/π)² + A₁⁽⁶⁾(α/π)³) < −4.9×10⁻¹¹`.
* `threeLoopSum_closed_form_near_literal_sum` — the g-2 test's literal three-loop sum
  `eg2_w6_threeLoopSum` is within `6×10⁻¹³` of the same sum with both closed forms.
* Controls: `closed_form_without_zetaFive_misses`, `closed_form_without_polylog_misses`,
  `closed_form_with_partial_zetaFive_misses`, and three step lemmas refuted just below
  their hypotheses.

The general lemma `tsum_le_sum_range_add_of_telescoping_from` is the two-loop module's
telescoping majorant with the majorant's nonnegativity required only from the cut on;
the `ζ(5)` majorant is negative at `n = 0`.

## Why this matters

`eg2_w6_qedThreeLoopCoeff` in `ElectronGMinus2Test` is a decimal literal; its docstring
cites Laporta–Remiddi but nothing in the tree evaluated the formula. The decimal now
has a kernel-checked relation to its exact formula: with `laportaRemiddi_bracket`, a
literal moved by more than `1.2×10⁻⁷` in either direction would make the `6×10⁻⁸`
statement `qedThreeLoopCoeff_matches_closed_form_sharp` refutable.

## Where it breaks

* That `laportaRemiddi` is the three-loop QED coefficient — the sum of the 72
  sixth-order vertex diagrams — is cited physics (Laporta and Remiddi, Phys. Lett.
  B 379, 283 (1996)). The kernel checks the arithmetic of the closed form, not its
  derivation from QED.
* The match is to `6×10⁻⁸`, not to the literal's 10 digits: the bracket width
  `≈ 8.9×10⁻⁸` is set mostly by Mathlib's `ln 2` bound (`±10⁻¹⁰`, weight `≈ 344`)
  and the `ζ(3)` window.
* `Li₄(1/2)` is the series `Σ 1/(2ᵏk⁴)`; Mathlib has no polylogarithm to identify it
  with.
* The residual theorem uses the encoded CODATA-2022 `α` and the Fan 2023 `a_e` literals
  from `ElectronGMinus2Test`. Its sign and order of magnitude match the cited four-loop
  term `≈ −1.912·(α/π)⁴ ≈ −5.57×10⁻¹¹`, offset by smaller cited five-loop, mass-dependent,
  hadronic and electroweak contributions of a few `10⁻¹²` of the opposite sign; none of
  these is formalized here, and the residual theorem does not identify them.
* `ElectronGMinus2Test` is unchanged; its literal and its docstring are untouched.

Provenance: session 1062, task `claude-qed-three-loop-laporta-remiddi-2026-11-16`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.QEDThreeLoop

open Filter Topology
open PhysProof.QEDTwoLoop

/-! ## A telescoping majorant that needs nonnegativity only from the cut on -/

/-- **Telescoping majorant, nonnegativity from `M` on.** If `f ≥ 0`, `u n ≥ 0` for every
`n ≥ M`, and `f n ≤ u n − u (n+1)` for every `n ≥ M`, then `Σ' f ≤ Σ_{n<M} f n + u M`.
The two-loop module's `tsum_le_sum_range_add_of_telescoping` asks `u ≥ 0` everywhere; this
version applies it to `n ↦ u (max n M)`. -/
theorem tsum_le_sum_range_add_of_telescoping_from {f u : ℕ → ℝ} (hf : ∀ n, 0 ≤ f n)
    (M : ℕ) (hu : ∀ n, M ≤ n → 0 ≤ u n) (hstep : ∀ n, M ≤ n → f n ≤ u n - u (n + 1)) :
    ∑' n, f n ≤ ∑ n ∈ Finset.range M, f n + u M := by
  have h := tsum_le_sum_range_add_of_telescoping (u := fun n => u (max n M)) hf
    (fun n => hu _ (le_max_right n M)) M (fun n hn => ?_)
  · simpa using h
  · have h1 : max n M = n := max_eq_left hn
    have h2 : max (n + 1) M = n + 1 := max_eq_left (Nat.le_succ_of_le hn)
    simp only [h1, h2]
    exact hstep n hn

/-! ## `ζ(3)` to `8×10⁻¹⁰`: twenty terms and the telescoping tail -/

/-- Upper telescoping step for `ζ(3)` from `n = 20` on: with `u n = 1/(2n² + 2n + 1763/1764)`,
`1/(n+1)³ ≤ u n − u (n+1)`. Exact difference: `((n+1)²/441 − (1763/1764)²)` over a
positive denominator, nonnegative exactly when `n + 1 ≥ 21·1763/1764 ≈ 20.99`, so the step
needs `20 ≤ n` (`apery_upper_step_twenty_fails_at_nineteen`). -/
theorem apery_upper_step_twenty (n : ℕ) (hn : 20 ≤ n) :
    1 / ((n : ℝ) + 1) ^ 3 ≤
      1 / (2 * (n : ℝ) ^ 2 + 2 * n + 1763 / 1764) -
        1 / (2 * ((n + 1 : ℕ) : ℝ) ^ 2 + 2 * ((n + 1 : ℕ) : ℝ) + 1763 / 1764) := by
  have hx : (20 : ℝ) ≤ n := by exact_mod_cast hn
  push_cast
  have h1 : (0 : ℝ) < 2 * (n : ℝ) ^ 2 + 2 * n + 1763 / 1764 := by positivity
  have h2 : (0 : ℝ) < 2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 1763 / 1764 := by positivity
  have h3 : (0 : ℝ) < ((n : ℝ) + 1) ^ 3 := by positivity
  have key : 1 / (2 * (n : ℝ) ^ 2 + 2 * n + 1763 / 1764) -
        1 / (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 1763 / 1764) - 1 / ((n : ℝ) + 1) ^ 3 =
      (((n : ℝ) + 1) ^ 2 / 441 - (1763 / 1764) ^ 2) /
        (((n : ℝ) + 1) ^ 3 * (2 * (n : ℝ) ^ 2 + 2 * n + 1763 / 1764) *
          (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 1763 / 1764)) := by
    field_simp
    ring
  have hnum : 0 ≤ ((n : ℝ) + 1) ^ 2 / 441 - (1763 / 1764) ^ 2 := by nlinarith
  have : 0 ≤ (((n : ℝ) + 1) ^ 2 / 441 - (1763 / 1764) ^ 2) /
        (((n : ℝ) + 1) ^ 3 * (2 * (n : ℝ) ^ 2 + 2 * n + 1763 / 1764) *
          (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 1763 / 1764)) := by
    apply div_nonneg hnum
    positivity
  linarith

/-- The first twenty terms: `Σ_{n=1}^{20} 1/n³ = 336658814638864376538323/280346265322438720204800`
exactly. -/
theorem apery_partial_twenty :
    ∑ n ∈ Finset.range 20, 1 / ((n : ℝ) + 1) ^ 3 =
      336658814638864376538323 / 280346265322438720204800 := by
  simp only [Finset.sum_range_succ, Finset.sum_range_zero]
  norm_num

/-- **Exact rational bracket for `ζ(3)` with twenty terms:** `S₂₀ + 1/841 ≤ ζ(3) ≤
S₂₀ + 1764/1483523`, `S₂₀ = Σ_{n=1}^{20} 1/n³`. The window is exactly
`1764/1483523 − 1/841 = 1/1247642843 ≈ 8.0×10⁻¹⁰`. The lower tail reuses the two-loop
module's `apery_lower_step`, which holds for every `n`. -/
theorem aperyConstant_bracket_twenty :
    (336658814638864376538323 / 280346265322438720204800 : ℝ) + 1 / 841 ≤ aperyConstant ∧
      aperyConstant ≤ 336658814638864376538323 / 280346265322438720204800 + 1764 / 1483523 := by
  have hf : ∀ n : ℕ, 0 ≤ 1 / ((n : ℝ) + 1) ^ 3 := fun n => by positivity
  constructor
  · have h := sum_range_add_le_tsum_of_telescoping hf aperyConstant_summable 20
      (l := fun n : ℕ => 1 / (2 * (n : ℝ) ^ 2 + 2 * n + 1))
      (fun n _ => apery_lower_step n) apery_lower_tendsto
    rw [apery_partial_twenty] at h
    unfold aperyConstant
    norm_num at h ⊢
    linarith
  · have h := tsum_le_sum_range_add_of_telescoping hf
      (u := fun n : ℕ => 1 / (2 * (n : ℝ) ^ 2 + 2 * n + 1763 / 1764))
      (fun n => by positivity) 20 (fun n hn => apery_upper_step_twenty n hn)
    rw [apery_partial_twenty] at h
    unfold aperyConstant
    norm_num at h ⊢
    linarith

/-- **Decimal bracket for `ζ(3)`:** `1.2020569026005 ≤ ζ(3) ≤ 1.2020569034021`
(the true value is `1.2020569031596…`). -/
theorem aperyConstant_bracket_tight :
    (12020569026005 / 10 ^ 13 : ℝ) ≤ aperyConstant ∧ aperyConstant ≤ 12020569034021 / 10 ^ 13 := by
  obtain ⟨h1, h2⟩ := aperyConstant_bracket_twenty
  constructor <;> norm_num at h1 h2 ⊢ <;> linarith

/-! ## `ζ(5)`: ten terms and a quartic telescoper -/

/-- **`ζ(5)`** `= Σ_{n≥1} 1/n⁵`, written with the index shifted to start at `0`.
`riemannZeta_five_eq_zetaFive` identifies it with Mathlib's `riemannZeta 5`. -/
noncomputable def zetaFive : ℝ := ∑' n : ℕ, 1 / ((n : ℝ) + 1) ^ 5

/-- The series defining `zetaFive` converges (the `p = 5` series). -/
theorem zetaFive_summable : Summable (fun n : ℕ => 1 / ((n : ℝ) + 1) ^ 5) := by
  have h := (summable_nat_add_iff 1).mpr
    (Real.summable_one_div_nat_pow.mpr (by norm_num : 1 < 5))
  refine h.congr (fun n => ?_)
  push_cast
  ring

/-- **The `ζ(5)` here is Mathlib's Riemann zeta at `5`:** `riemannZeta 5 = zetaFive`. The
proof goes through `zeta_nat_eq_tsum_of_gt_one` and drops the `n = 0` term, which is
`1/0⁵ = 0` in Lean. -/
theorem riemannZeta_five_eq_zetaFive : riemannZeta 5 = (zetaFive : ℂ) := by
  have h := zeta_nat_eq_tsum_of_gt_one (k := 5) (by norm_num)
  have hs : Summable (fun n : ℕ => 1 / ((n + 1 : ℕ) : ℂ) ^ 5) := by
    refine (Complex.summable_ofReal.mpr zetaFive_summable).congr (fun n => ?_)
    push_cast
    ring
  rw [show ((5 : ℕ) : ℂ) = 5 by norm_num] at h
  rw [h, tsum_eq_zero_add' hs, zetaFive, Complex.ofReal_tsum]
  simp only [CharP.cast_eq_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow,
    div_zero, zero_add]
  congr 1
  funext n
  push_cast
  ring

/-- **Upper telescoping step for `ζ(5)`**, for `n ≥ 1`: with `m = n² + n` and
`u n = 9/(36m² + 48m − 2)`, `1/(n+1)⁵ ≤ u n − u (n+1)`. Exact difference, with `k = n + 1`:
`(2640k² − 4)/(k⁵·D(n)·D(n+1))`, `D(n) = 36m² + 48m − 2`, which is `O(k⁻¹¹)`, so the
tail error of the majorant is `O(k⁻¹⁰)`. At `n = 0`, `D(0) = −2`
and the step fails (`zetaFive_upper_step_fails_at_zero`). -/
theorem zetaFive_upper_step (n : ℕ) (hn : 1 ≤ n) :
    1 / ((n : ℝ) + 1) ^ 5 ≤
      9 / (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) - 2) -
        9 / (36 * (((n + 1 : ℕ) : ℝ) ^ 2 + ((n + 1 : ℕ) : ℝ)) ^ 2 +
          48 * (((n + 1 : ℕ) : ℝ) ^ 2 + ((n + 1 : ℕ) : ℝ)) - 2) := by
  have hx : (1 : ℝ) ≤ n := by exact_mod_cast hn
  push_cast
  have h1 : (0 : ℝ) < 36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) - 2 := by
    have : (2 : ℝ) ≤ (n : ℝ) ^ 2 + n := by nlinarith
    nlinarith
  have h2 : (0 : ℝ) < 36 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) ^ 2 +
      48 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) - 2 := by
    have : (2 : ℝ) ≤ ((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1) := by nlinarith
    nlinarith
  have h3 : (0 : ℝ) < ((n : ℝ) + 1) ^ 5 := by positivity
  have h1' := h1.ne'
  have h2' := h2.ne'
  have h3' := h3.ne'
  have key : 9 / (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) - 2) -
        9 / (36 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) ^ 2 +
          48 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) - 2) - 1 / ((n : ℝ) + 1) ^ 5 =
      (2640 * ((n : ℝ) + 1) ^ 2 - 4) /
        (((n : ℝ) + 1) ^ 5 * (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) - 2) *
          (36 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) ^ 2 +
            48 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) - 2)) := by
    rw [div_sub_div _ _ h1' h2', div_sub_div _ _ (mul_ne_zero h1' h2') h3',
      div_eq_div_iff (mul_ne_zero (mul_ne_zero h1' h2') h3')
        (mul_ne_zero (mul_ne_zero h3' h1') h2')]
    ring
  have hnum : 0 ≤ 2640 * ((n : ℝ) + 1) ^ 2 - 4 := by nlinarith
  have : 0 ≤ (2640 * ((n : ℝ) + 1) ^ 2 - 4) /
        (((n : ℝ) + 1) ^ 5 * (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) - 2) *
          (36 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) ^ 2 +
            48 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) - 2)) := by
    apply div_nonneg hnum
    positivity
  linarith

/-- **Lower telescoping step for `ζ(5)`**, for `n ≥ 3`: with `m = n² + n` and
`l n = 9/(36m² + 48m + 1)`, `l n − l (n+1) ≤ 1/(n+1)⁵`. Exact difference, with `k = n + 1`:
`(216k⁴ − 2136k² + 1)/(k⁵·E(n)·E(n+1))`, `E(n) = 36m² + 48m + 1`; the numerator is
nonnegative exactly when `k² ≥ 9.89`, so the step fails at `n = 2`
(`zetaFive_lower_step_fails_at_two`). -/
theorem zetaFive_lower_step (n : ℕ) (hn : 3 ≤ n) :
    9 / (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) + 1) -
        9 / (36 * (((n + 1 : ℕ) : ℝ) ^ 2 + ((n + 1 : ℕ) : ℝ)) ^ 2 +
          48 * (((n + 1 : ℕ) : ℝ) ^ 2 + ((n + 1 : ℕ) : ℝ)) + 1)
      ≤ 1 / ((n : ℝ) + 1) ^ 5 := by
  have hx : (3 : ℝ) ≤ n := by exact_mod_cast hn
  push_cast
  have h1 : (0 : ℝ) < 36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) + 1 := by positivity
  have h2 : (0 : ℝ) < 36 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) ^ 2 +
      48 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) + 1 := by positivity
  have h3 : (0 : ℝ) < ((n : ℝ) + 1) ^ 5 := by positivity
  have key : 1 / ((n : ℝ) + 1) ^ 5 -
        (9 / (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) + 1) -
          9 / (36 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) ^ 2 +
            48 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) + 1)) =
      (216 * ((n : ℝ) + 1) ^ 4 - 2136 * ((n : ℝ) + 1) ^ 2 + 1) /
        (((n : ℝ) + 1) ^ 5 * (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) + 1) *
          (36 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) ^ 2 +
            48 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) + 1)) := by
    field_simp
    ring
  have hk : (16 : ℝ) ≤ ((n : ℝ) + 1) ^ 2 := by nlinarith
  have hnum : 0 ≤ 216 * ((n : ℝ) + 1) ^ 4 - 2136 * ((n : ℝ) + 1) ^ 2 + 1 := by
    have : 216 * ((n : ℝ) + 1) ^ 4 - 2136 * ((n : ℝ) + 1) ^ 2 + 1 =
        ((n : ℝ) + 1) ^ 2 * (216 * ((n : ℝ) + 1) ^ 2 - 2136) + 1 := by ring
    rw [this]
    have : 0 ≤ 216 * ((n : ℝ) + 1) ^ 2 - 2136 := by linarith
    positivity
  have : 0 ≤ (216 * ((n : ℝ) + 1) ^ 4 - 2136 * ((n : ℝ) + 1) ^ 2 + 1) /
        (((n : ℝ) + 1) ^ 5 * (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) + 1) *
          (36 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) ^ 2 +
            48 * (((n : ℝ) + 1) ^ 2 + ((n : ℝ) + 1)) + 1)) := by
    apply div_nonneg hnum
    positivity
  linarith

/-- The lower telescoping function `9/(36m² + 48m + 1)` tends to `0`. -/
theorem zetaFive_lower_tendsto :
    Tendsto (fun n : ℕ => 9 / (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) + 1))
      atTop (𝓝 0) := by
  have h9 : Tendsto (fun n : ℕ => 9 * (1 / ((n : ℝ) + 1))) atTop (𝓝 (9 * 0)) :=
    tendsto_one_div_add_atTop_nhds_zero_nat.const_mul 9
  rw [mul_zero] at h9
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds h9 (fun n => ?_) (fun n => ?_)
  · positivity
  · have hx : (0 : ℝ) ≤ n := Nat.cast_nonneg n
    rw [mul_one_div]
    apply div_le_div_of_nonneg_left (by norm_num) (by positivity)
    nlinarith

/-- The first ten terms: `Σ_{n=1}^{10} 1/n⁵ = 105376229094957931/101625502003200000` exactly. -/
theorem zetaFive_partial_ten :
    ∑ n ∈ Finset.range 10, 1 / ((n : ℝ) + 1) ^ 5 = 105376229094957931 / 101625502003200000 := by
  simp only [Finset.sum_range_succ, Finset.sum_range_zero]
  norm_num

/-- **Exact rational bracket for `ζ(5)`:** `S₁₀ + 9/440881 ≤ ζ(5) ≤ S₁₀ + 9/440878`, with
`S₁₀ = Σ_{n=1}^{10} 1/n⁵`; `440880 = 36·110² + 48·110` is the telescoper's quartic at the cut
`n = 10`. The window is exactly `27/(440881·440878) ≈ 1.39×10⁻¹⁰`. -/
theorem zetaFive_bracket_exact :
    (105376229094957931 / 101625502003200000 : ℝ) + 9 / 440881 ≤ zetaFive ∧
      zetaFive ≤ 105376229094957931 / 101625502003200000 + 9 / 440878 := by
  have hf : ∀ n : ℕ, 0 ≤ 1 / ((n : ℝ) + 1) ^ 5 := fun n => by positivity
  constructor
  · have h := sum_range_add_le_tsum_of_telescoping hf zetaFive_summable 10
      (l := fun n : ℕ => 9 / (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) + 1))
      (fun n hn => zetaFive_lower_step n (by omega)) zetaFive_lower_tendsto
    rw [zetaFive_partial_ten] at h
    unfold zetaFive
    norm_num at h ⊢
    linarith
  · have h := tsum_le_sum_range_add_of_telescoping_from hf
      (u := fun n : ℕ => 9 / (36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) - 2)) 10
      (fun n hn => by
        have hx : (10 : ℝ) ≤ n := by exact_mod_cast hn
        have : (0 : ℝ) < 36 * ((n : ℝ) ^ 2 + n) ^ 2 + 48 * ((n : ℝ) ^ 2 + n) - 2 := by
          nlinarith
        positivity)
      (fun n hn => zetaFive_upper_step n (by omega))
    rw [zetaFive_partial_ten] at h
    unfold zetaFive
    norm_num at h ⊢
    linarith

/-- **Decimal bracket for `ζ(5)`:** `1.0369277550164 ≤ ζ(5) ≤ 1.0369277551554`
(the true value is `1.0369277551433…`). -/
theorem zetaFive_bracket :
    (10369277550164 / 10 ^ 13 : ℝ) ≤ zetaFive ∧ zetaFive ≤ 10369277551554 / 10 ^ 13 := by
  obtain ⟨h1, h2⟩ := zetaFive_bracket_exact
  constructor <;> norm_num at h1 h2 ⊢ <;> linarith

/-! ## `Li₄(1/2)`: sixteen terms and a geometric tail -/

/-- **`Li₄(1/2)`** `= Σ_{k≥1} 1/(2ᵏ·k⁴)`: the defining power series `Li₄(z) = Σ zᵏ/k⁴` of the
tetralogarithm at `z = 1/2`, written with the index shifted to start at `0`. Mathlib has no
polylogarithm, so this series is the definition. -/
noncomputable def polylogFourHalf : ℝ := ∑' n : ℕ, (1 / 2 : ℝ) ^ (n + 1) / ((n : ℝ) + 1) ^ 4

/-- The `Li₄(1/2)` series converges: it is dominated termwise by `(1/2)^{n+1}`. -/
theorem polylogFourHalf_summable :
    Summable (fun n : ℕ => (1 / 2 : ℝ) ^ (n + 1) / ((n : ℝ) + 1) ^ 4) := by
  have hg : Summable (fun n : ℕ => (1 / 2 : ℝ) ^ (n + 1)) :=
    (summable_geometric_two.mul_left (1 / 2)).congr (fun n => by ring)
  refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_) hg
  apply div_le_self (by positivity)
  have : (1 : ℝ) ≤ (n : ℝ) + 1 := by linarith [(Nat.cast_nonneg n : (0 : ℝ) ≤ n)]
  exact one_le_pow₀ this

/-- Upper telescoping step for `Li₄(1/2)`, for every `n`: with `u n = (1/2)ⁿ/(n+1)⁴`,
`(1/2)^{n+1}/(n+1)⁴ ≤ u n − u (n+1)`, because `(n+2)⁴ ≥ (n+1)⁴`. -/
theorem polylogFourHalf_upper_step (n : ℕ) :
    (1 / 2 : ℝ) ^ (n + 1) / ((n : ℝ) + 1) ^ 4 ≤
      (1 / 2 : ℝ) ^ n / ((n : ℝ) + 1) ^ 4 -
        (1 / 2 : ℝ) ^ (n + 1) / (((n + 1 : ℕ) : ℝ) + 1) ^ 4 := by
  have h0 : (0 : ℝ) < ((n : ℝ) + 1) ^ 4 := by positivity
  have hle : ((n : ℝ) + 1) ^ 4 ≤ (((n + 1 : ℕ) : ℝ) + 1) ^ 4 := by
    apply pow_le_pow_left₀ (by positivity)
    push_cast
    linarith
  have h1 : (1 / 2 : ℝ) ^ (n + 1) / (((n + 1 : ℕ) : ℝ) + 1) ^ 4 ≤
      (1 / 2 : ℝ) ^ (n + 1) / ((n : ℝ) + 1) ^ 4 :=
    div_le_div_of_nonneg_left (by positivity) h0 hle
  have h2 : (1 / 2 : ℝ) ^ n / ((n : ℝ) + 1) ^ 4 =
      2 * ((1 / 2 : ℝ) ^ (n + 1) / ((n : ℝ) + 1) ^ 4) := by
    rw [pow_succ]
    ring
  linarith

/-- The first sixteen terms: `Σ_{k=1}^{16} 1/(2ᵏk⁴)` as an exact rational. -/
theorem polylogFourHalf_partial_sixteen :
    ∑ n ∈ Finset.range 16, (1 / 2 : ℝ) ^ (n + 1) / ((n : ℝ) + 1) ^ 4 =
      9150377432880296242199353649 / 17682604212000062082908160000 := by
  simp only [Finset.sum_range_succ, Finset.sum_range_zero]
  norm_num

/-- **Exact rational bracket for `Li₄(1/2)`:** `S₁₆ + 1/10947264512 ≤ Li₄(1/2) ≤
S₁₆ + 1/5473632256`, where `10947264512 = 2¹⁷·17⁴` (the seventeenth term, a lower bound for
the tail) and `5473632256 = 2¹⁶·17⁴` (the geometric majorant of the tail). Window
`≈ 9.1×10⁻¹¹`. -/
theorem polylogFourHalf_bracket_exact :
    (9150377432880296242199353649 / 17682604212000062082908160000 : ℝ) + 1 / 10947264512 ≤
        polylogFourHalf ∧
      polylogFourHalf ≤
        9150377432880296242199353649 / 17682604212000062082908160000 + 1 / 5473632256 := by
  have hf : ∀ n : ℕ, 0 ≤ (1 / 2 : ℝ) ^ (n + 1) / ((n : ℝ) + 1) ^ 4 := fun n => by positivity
  constructor
  · have h := sum_range_add_le_tsum_of_telescoping hf polylogFourHalf_summable 16
      (l := fun n : ℕ => (1 / 2 : ℝ) ^ (n + 1) / ((n : ℝ) + 1) ^ 4)
      (fun n _ => sub_le_self _ (hf (n + 1))) polylogFourHalf_summable.tendsto_atTop_zero
    rw [polylogFourHalf_partial_sixteen] at h
    unfold polylogFourHalf
    norm_num at h ⊢
    linarith
  · have h := tsum_le_sum_range_add_of_telescoping hf
      (u := fun n : ℕ => (1 / 2 : ℝ) ^ n / ((n : ℝ) + 1) ^ 4)
      (fun n => by positivity) 16 (fun n _ => polylogFourHalf_upper_step n)
    rw [polylogFourHalf_partial_sixteen] at h
    unfold polylogFourHalf
    norm_num at h ⊢
    linarith

/-- **Decimal bracket for `Li₄(1/2)`:** `0.5174790616127 ≤ Li₄(1/2) ≤ 0.5174790617042`
(the true value is `0.5174790616738…`). -/
theorem polylogFourHalf_bracket :
    (5174790616127 / 10 ^ 13 : ℝ) ≤ polylogFourHalf ∧
      polylogFourHalf ≤ 5174790617042 / 10 ^ 13 := by
  obtain ⟨h1, h2⟩ := polylogFourHalf_bracket_exact
  constructor <;> norm_num at h1 h2 ⊢ <;> linarith

/-! ## The Laporta–Remiddi closed form -/

/-- **The Laporta–Remiddi closed form** of the three-loop QED coefficient of the electron
anomalous magnetic moment (Laporta and Remiddi, Phys. Lett. B 379, 283 (1996)):
`A₁⁽⁶⁾ = 28259/5184 + (17101/810)π² − (298/9)π² ln 2 + (139/18)ζ(3) − (239/2160)π⁴
 + (83/72)π²ζ(3) − (215/24)ζ(5) + (100/3)(Li₄(1/2) + ln⁴2/24 − π² ln²2/24)`.
This definition is the formula. That the formula equals the sum of the three-loop
Feynman diagrams is cited physics, not proved here. -/
noncomputable def laportaRemiddi : ℝ :=
  28259 / 5184 + 17101 / 810 * Real.pi ^ 2 - 298 / 9 * Real.pi ^ 2 * Real.log 2
    + 139 / 18 * aperyConstant - 239 / 2160 * Real.pi ^ 4
    + 83 / 72 * Real.pi ^ 2 * aperyConstant - 215 / 24 * zetaFive
    + 100 / 3 * (polylogFourHalf + Real.log 2 ^ 4 / 24 - Real.pi ^ 2 * Real.log 2 ^ 2 / 24)

/-- The closed form with `ζ(3)` and `ζ(5)` written as Mathlib's `riemannZeta 3` and
`riemannZeta 5` (their real parts; `riemannZeta_three_eq_aperyConstant` and
`riemannZeta_five_eq_zetaFive` show the imaginary parts are `0`). -/
theorem laportaRemiddi_eq_riemannZeta_form :
    laportaRemiddi =
      28259 / 5184 + 17101 / 810 * Real.pi ^ 2 - 298 / 9 * Real.pi ^ 2 * Real.log 2
        + 139 / 18 * (riemannZeta 3).re - 239 / 2160 * Real.pi ^ 4
        + 83 / 72 * Real.pi ^ 2 * (riemannZeta 3).re - 215 / 24 * (riemannZeta 5).re
        + 100 / 3 * (polylogFourHalf + Real.log 2 ^ 4 / 24 - Real.pi ^ 2 * Real.log 2 ^ 2 / 24) := by
  rw [riemannZeta_three_eq_aperyConstant, riemannZeta_five_eq_zetaFive, Complex.ofReal_re,
    Complex.ofReal_re]
  rfl

/-- **Kernel bracket of the closed form:** `1.18124140 < A₁⁽⁶⁾ < 1.18124150`.
Inputs: Mathlib's 20-digit π bounds, its `ln 2` bound `|ln 2 − 287209/414355| ≤ 10⁻¹⁰`
(`Real.log_two_near_10`), and the brackets `aperyConstant_bracket_tight`, `zetaFive_bracket`,
`polylogFourHalf_bracket`. Each product (`π²ln 2`, `π⁴`, `ln⁴2`, `π²ln²2`, `π²ζ(3)`) is
bracketed by monotonicity of products of nonnegative reals and rounded outward to
`10⁻¹⁵`; the sum is then exact rational arithmetic. The terms are as large as `226` and
cancel to `1.18`; the rational lower and upper ends are `1.1812414097…` and `1.1812414989…`. -/
theorem laportaRemiddi_bracket :
    (118124140 / 10 ^ 8 : ℝ) < laportaRemiddi ∧ laportaRemiddi < 118124150 / 10 ^ 8 := by
  have hπlo : (3141592653589793 / 10 ^ 15 : ℝ) < Real.pi := by
    have := Real.pi_gt_d20
    norm_num at this ⊢
    linarith
  have hπhi : Real.pi < 3141592653589794 / 10 ^ 15 := by
    have := Real.pi_lt_d20
    norm_num at this ⊢
    linarith
  have hL := Real.log_two_near_10
  rw [abs_le] at hL
  have hLlo : (693147180457734 / 10 ^ 15 : ℝ) ≤ Real.log 2 := by
    have := hL.1
    norm_num at this ⊢
    linarith
  have hLhi : Real.log 2 ≤ 693147180657735 / 10 ^ 15 := by
    have := hL.2
    norm_num at this ⊢
    linarith
  have hL0 : (0 : ℝ) ≤ Real.log 2 := by linarith
  have hP0 : (0 : ℝ) ≤ Real.pi ^ 2 := by positivity
  have hPlo : (9869604401089357 / 10 ^ 15 : ℝ) ≤ Real.pi ^ 2 :=
    le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) hπlo.le 2)
  have hPhi : Real.pi ^ 2 ≤ 9869604401089364 / 10 ^ 15 :=
    le_trans (pow_le_pow_left₀ Real.pi_pos.le hπhi.le 2) (by norm_num)
  -- `π² ln 2`
  have hPLlo : (6841088462848330 / 10 ^ 15 : ℝ) ≤ Real.pi ^ 2 * Real.log 2 :=
    le_trans (by norm_num) (mul_le_mul hPlo hLlo (by norm_num) hP0)
  have hPLhi : Real.pi ^ 2 * Real.log 2 ≤ 6841088464822266 / 10 ^ 15 :=
    le_trans (mul_le_mul hPhi hLhi hL0 (by norm_num)) (by norm_num)
  -- `π⁴`
  have hP2lo : (97409091034002405 / 10 ^ 15 : ℝ) ≤ Real.pi ^ 2 * Real.pi ^ 2 :=
    le_trans (by norm_num) (mul_le_mul hPlo hPlo (by norm_num) hP0)
  have hP2hi : Real.pi ^ 2 * Real.pi ^ 2 ≤ 97409091034002544 / 10 ^ 15 :=
    le_trans (mul_le_mul hPhi hPhi hP0 (by norm_num)) (by norm_num)
  -- `ln²2`, `ln⁴2`, `π² ln²2`
  have hL20 : (0 : ℝ) ≤ Real.log 2 * Real.log 2 := by positivity
  have hL2lo : (480453013776506 / 10 ^ 15 : ℝ) ≤ Real.log 2 * Real.log 2 :=
    le_trans (by norm_num) (mul_le_mul hLlo hLlo (by norm_num) hL0)
  have hL2hi : Real.log 2 * Real.log 2 ≤ 480453014053767 / 10 ^ 15 :=
    le_trans (mul_le_mul hLhi hLhi hL0 (by norm_num)) (by norm_num)
  have hL4lo : (230835098446927 / 10 ^ 15 : ℝ) ≤
      (Real.log 2 * Real.log 2) * (Real.log 2 * Real.log 2) :=
    le_trans (by norm_num) (mul_le_mul hL2lo hL2lo (by norm_num) hL20)
  have hL4hi : (Real.log 2 * Real.log 2) * (Real.log 2 * Real.log 2) ≤
      230835098713350 / 10 ^ 15 :=
    le_trans (mul_le_mul hL2hi hL2hi hL20 (by norm_num)) (by norm_num)
  have hPL2lo : (4741881179285249 / 10 ^ 15 : ℝ) ≤ Real.pi ^ 2 * (Real.log 2 * Real.log 2) :=
    le_trans (by norm_num) (mul_le_mul hPlo hL2lo (by norm_num) hP0)
  have hPL2hi : Real.pi ^ 2 * (Real.log 2 * Real.log 2) ≤ 4741881182021709 / 10 ^ 15 :=
    le_trans (mul_le_mul hPhi hL2hi hL20 (by norm_num)) (by norm_num)
  -- `ζ(3)`, `π² ζ(3)`, `ζ(5)`, `Li₄(1/2)`
  obtain ⟨hZ3lo, hZ3hi⟩ := aperyConstant_bracket_tight
  have hZ30 : (0 : ℝ) ≤ aperyConstant := le_trans (by norm_num) hZ3lo
  have hPZ3lo : (11863826096265735 / 10 ^ 15 : ℝ) ≤ Real.pi ^ 2 * aperyConstant :=
    le_trans (by norm_num) (mul_le_mul hPlo hZ3lo (by norm_num) hP0)
  have hPZ3hi : Real.pi ^ 2 * aperyConstant ≤ 11863826104177219 / 10 ^ 15 :=
    le_trans (mul_le_mul hPhi hZ3hi hZ30 (by norm_num)) (by norm_num)
  obtain ⟨hZ5lo, hZ5hi⟩ := zetaFive_bracket
  obtain ⟨hA4lo, hA4hi⟩ := polylogFourHalf_bracket
  unfold laportaRemiddi
  constructor
  · linarith
  · linarith

/-- **The 10-digit literal agrees with its closed form to `6×10⁻⁸`:**
`|A₁⁽⁶⁾ − eg2_w6_qedThreeLoopCoeff| < 6×10⁻⁸`. The bound is set by the bracket width
(mostly the `ln 2` input), not by the literal; the true gap, `≈ 5.9×10⁻¹⁰` by external
high-precision evaluation (`A₁⁽⁶⁾ = 1.181241456587…`), is not proved here. -/
theorem qedThreeLoopCoeff_matches_closed_form_sharp :
    |laportaRemiddi - (eg2_w6_qedThreeLoopCoeff : ℝ)| < 6 / 10 ^ 8 := by
  obtain ⟨h1, h2⟩ := laportaRemiddi_bracket
  have hq : (eg2_w6_qedThreeLoopCoeff : ℝ) = 1181241456 / 10 ^ 9 := by
    simp only [eg2_w6_qedThreeLoopCoeff]
    push_cast
    ring
  rw [hq, abs_lt]
  constructor <;> linarith

/-- **The three-loop coefficient computed from its closed form** (work-item target, at the
`3×10⁻⁷` tolerance it names): `|A₁⁽⁶⁾ − eg2_w6_qedThreeLoopCoeff| < 3×10⁻⁷`. A corollary of
`qedThreeLoopCoeff_matches_closed_form_sharp`. -/
theorem qedThreeLoopCoeff_matches_closed_form :
    |laportaRemiddi - (eg2_w6_qedThreeLoopCoeff : ℝ)| < 3 / 10 ^ 7 := by
  have := qedThreeLoopCoeff_matches_closed_form_sharp
  have h : (6 / 10 ^ 8 : ℝ) < 3 / 10 ^ 7 := by norm_num
  linarith

/-! ## The three-loop residual with both closed forms in place of the literals -/

/-- `α/π` at the encoded CODATA-2022 `α` (`α = 1/137.035999177`) lies in
`(2.322819464195320, 2.322819464195340)×10⁻³`, from the 20-digit π bounds. -/
theorem alpha_over_pi_bracket :
    (2322819464195320 / 10 ^ 18 : ℝ) < alphaCODATA2022 / Real.pi ∧
      alphaCODATA2022 / Real.pi < 2322819464195340 / 10 ^ 18 := by
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hπlo : (3141592653589793 / 10 ^ 15 : ℝ) < Real.pi := by
    have := Real.pi_gt_d20
    norm_num at this ⊢
    linarith
  have hπhi : Real.pi < 3141592653589794 / 10 ^ 15 := by
    have := Real.pi_lt_d20
    norm_num at this ⊢
    linarith
  rw [hα]
  constructor
  · rw [lt_div_iff₀ Real.pi_pos]
    linarith
  · rw [div_lt_iff₀ Real.pi_pos]
    linarith

/-- **Three-loop residual, closed forms in place of both literals, bracketed:**
`−5.2×10⁻¹¹ < a_e^{Fan 2023} − (α/(2π) + A₁⁽⁴⁾·(α/π)² + A₁⁽⁶⁾·(α/π)³) < −4.9×10⁻¹¹`, with
`A₁⁽⁴⁾ = petermannSommerfield` and `A₁⁽⁶⁾ = laportaRemiddi`, at the encoded CODATA-2022 `α`.
The residual is strictly negative: three loops of the universal QED series overshoot the
measurement by between `4.9` and `5.2×10⁻¹¹` (`≈ 5.07×10⁻¹¹` by external evaluation, not
proved). Its sign and order of magnitude match the cited four-loop term
`≈ −1.912·(α/π)⁴ ≈ −5.57×10⁻¹¹` (Laporta 2017; Aoyama et al.), offset by smaller cited
contributions of a few `10⁻¹²` of the opposite sign (five-loop, mass-dependent, hadronic,
electroweak); none of these is formalized here and the theorem does not identify them.
The window moves with `α`: another determination of `α` shifts `α/(2π)` and the residual.
Inputs: `alpha_over_pi_bracket`, `petermannSommerfield_bracket` (two-loop module) and
`laportaRemiddi_bracket`. -/
theorem three_loop_qed_residual_from_closed_form_bracket :
    (-52 / 10 ^ 12 : ℝ) <
        (electron_ae_measured.value : ℝ) -
          (alphaCODATA2022 / (2 * Real.pi)
            + petermannSommerfield * (alphaCODATA2022 / Real.pi) ^ 2
            + laportaRemiddi * (alphaCODATA2022 / Real.pi) ^ 3) ∧
    (electron_ae_measured.value : ℝ) -
          (alphaCODATA2022 / (2 * Real.pi)
            + petermannSommerfield * (alphaCODATA2022 / Real.pi) ^ 2
            + laportaRemiddi * (alphaCODATA2022 / Real.pi) ^ 3)
        < -49 / 10 ^ 12 := by
  have hval : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  have ha1 : alphaCODATA2022 / (2 * Real.pi) = alphaCODATA2022 / Real.pi / 2 := by ring
  obtain ⟨hxlo, hxhi⟩ := alpha_over_pi_bracket
  obtain ⟨hAlo, hAhi⟩ := petermannSommerfield_bracket
  obtain ⟨hBlo, hBhi⟩ := laportaRemiddi_bracket
  rw [ha1, hval]
  set x := alphaCODATA2022 / Real.pi with hx
  have hx0 : 0 < x := lt_trans (by norm_num) hxlo
  have hx2pos : 0 < x ^ 2 := by positivity
  have hx3pos : 0 < x ^ 3 := by positivity
  have hx2lo : (2322819464195320 / 10 ^ 18 : ℝ) ^ 2 < x ^ 2 :=
    pow_lt_pow_left₀ hxlo (by norm_num) (by norm_num)
  have hx2hi : x ^ 2 < (2322819464195340 / 10 ^ 18 : ℝ) ^ 2 :=
    pow_lt_pow_left₀ hxhi hx0.le (by norm_num)
  have hx3lo : (2322819464195320 / 10 ^ 18 : ℝ) ^ 3 < x ^ 3 :=
    pow_lt_pow_left₀ hxlo (by norm_num) (by norm_num)
  have hx3hi : x ^ 3 < (2322819464195340 / 10 ^ 18 : ℝ) ^ 3 :=
    pow_lt_pow_left₀ hxhi hx0.le (by norm_num)
  -- `A₁⁽⁴⁾ < 0`, so its product with `x² > 0` pairs opposite ends.
  have hA2lo : (-32847900 / 10 ^ 8 : ℝ) * (2322819464195340 / 10 ^ 18) ^ 2 <
      petermannSommerfield * x ^ 2 := by
    nlinarith [mul_pos (sub_pos.mpr hAlo) hx2pos,
      mul_pos (by norm_num : (0 : ℝ) < 32847900 / 10 ^ 8) (sub_pos.mpr hx2hi)]
  have hA2hi : petermannSommerfield * x ^ 2 <
      (-32847895 / 10 ^ 8 : ℝ) * (2322819464195320 / 10 ^ 18) ^ 2 := by
    nlinarith [mul_pos (sub_pos.mpr hAhi) hx2pos,
      mul_pos (by norm_num : (0 : ℝ) < 32847895 / 10 ^ 8) (sub_pos.mpr hx2lo)]
  have hB3lo : (118124140 / 10 ^ 8 : ℝ) * (2322819464195320 / 10 ^ 18) ^ 3 <
      laportaRemiddi * x ^ 3 :=
    mul_lt_mul'' hBlo hx3lo (by norm_num) (by positivity)
  have hB3hi : laportaRemiddi * x ^ 3 <
      (118124150 / 10 ^ 8 : ℝ) * (2322819464195340 / 10 ^ 18) ^ 3 :=
    mul_lt_mul'' hBhi hx3hi (by linarith) hx3pos.le
  constructor <;> linarith

/-- **The g-2 test's three-loop sum moves by less than `6×10⁻¹³` when both literals are
replaced by their closed forms:** `|(α/(2π) + A₁⁽⁴⁾(α/π)² + A₁⁽⁶⁾(α/π)³) −
eg2_w6_threeLoopSum| < 6×10⁻¹³`, where `eg2_w6_threeLoopSum` (in `ElectronGMinus2Test`) uses
the literals `qedTwoLoopCoeff` and `eg2_w6_qedThreeLoopCoeff`. Inputs:
`qedTwoLoopCoeff_matches_closed_form_sharp` (`10⁻⁷`, weight `(α/π)² < 6×10⁻⁶`) and
`qedThreeLoopCoeff_matches_closed_form_sharp` (`6×10⁻⁸`, weight `(α/π)³ < 1.3×10⁻⁸`). -/
theorem threeLoopSum_closed_form_near_literal_sum :
    |(alphaCODATA2022 / (2 * Real.pi)
        + petermannSommerfield * (alphaCODATA2022 / Real.pi) ^ 2
        + laportaRemiddi * (alphaCODATA2022 / Real.pi) ^ 3) - eg2_w6_threeLoopSum| <
      6 / 10 ^ 13 := by
  obtain ⟨hxlo, hxhi⟩ := alpha_over_pi_bracket
  have h2 := qedTwoLoopCoeff_matches_closed_form_sharp
  have h3 := qedThreeLoopCoeff_matches_closed_form_sharp
  rw [abs_lt] at h2 h3
  unfold eg2_w6_threeLoopSum
  set x := alphaCODATA2022 / Real.pi with hx
  have hx0 : 0 < x := lt_trans (by norm_num) hxlo
  have hx2pos : 0 < x ^ 2 := by positivity
  have hx3pos : 0 < x ^ 3 := by positivity
  have hx2hi : x ^ 2 < 6 / 10 ^ 6 :=
    lt_trans (pow_lt_pow_left₀ hxhi hx0.le (by norm_num)) (by norm_num)
  have hx3hi : x ^ 3 < 13 / 10 ^ 9 :=
    lt_trans (pow_lt_pow_left₀ hxhi hx0.le (by norm_num)) (by norm_num)
  have hd : alphaCODATA2022 / (2 * Real.pi) + petermannSommerfield * x ^ 2
        + laportaRemiddi * x ^ 3 -
      (alphaCODATA2022 / (2 * Real.pi) + (qedTwoLoopCoeff : ℝ) * x ^ 2
        + (eg2_w6_qedThreeLoopCoeff : ℝ) * x ^ 3) =
      (petermannSommerfield - (qedTwoLoopCoeff : ℝ)) * x ^ 2 +
        (laportaRemiddi - (eg2_w6_qedThreeLoopCoeff : ℝ)) * x ^ 3 := by ring
  rw [hd, abs_lt]
  have e2hi : (petermannSommerfield - (qedTwoLoopCoeff : ℝ)) * x ^ 2 < 1 / 10 ^ 7 * (6 / 10 ^ 6) := by
    nlinarith
  have e2lo : -(1 / 10 ^ 7) * (6 / 10 ^ 6) < (petermannSommerfield - (qedTwoLoopCoeff : ℝ)) * x ^ 2 := by
    nlinarith
  have e3hi : (laportaRemiddi - (eg2_w6_qedThreeLoopCoeff : ℝ)) * x ^ 3 < 6 / 10 ^ 8 * (13 / 10 ^ 9) := by
    nlinarith
  have e3lo : -(6 / 10 ^ 8) * (13 / 10 ^ 9) < (laportaRemiddi - (eg2_w6_qedThreeLoopCoeff : ℝ)) * x ^ 3 := by
    nlinarith
  constructor <;> nlinarith

/-! ## Controls: what fails without `ζ(5)`, without `Li₄(1/2)`, without the tail -/

/-- **Control: the `ζ(5)` term is needed.** The formula with `−(215/24)·ζ(5)` dropped is
`≈ 10.47`, more than `9` from the literal (`(215/24)·ζ(5) ≈ 9.289`). -/
theorem closed_form_without_zetaFive_misses :
    (9 : ℝ) < |(28259 / 5184 + 17101 / 810 * Real.pi ^ 2 - 298 / 9 * Real.pi ^ 2 * Real.log 2
        + 139 / 18 * aperyConstant - 239 / 2160 * Real.pi ^ 4
        + 83 / 72 * Real.pi ^ 2 * aperyConstant
        + 100 / 3 * (polylogFourHalf + Real.log 2 ^ 4 / 24 - Real.pi ^ 2 * Real.log 2 ^ 2 / 24)) -
        (eg2_w6_qedThreeLoopCoeff : ℝ)| := by
  have hdef : (28259 / 5184 + 17101 / 810 * Real.pi ^ 2 - 298 / 9 * Real.pi ^ 2 * Real.log 2
        + 139 / 18 * aperyConstant - 239 / 2160 * Real.pi ^ 4
        + 83 / 72 * Real.pi ^ 2 * aperyConstant
        + 100 / 3 * (polylogFourHalf + Real.log 2 ^ 4 / 24 - Real.pi ^ 2 * Real.log 2 ^ 2 / 24)) =
      laportaRemiddi + 215 / 24 * zetaFive := by
    unfold laportaRemiddi
    ring
  have hA := qedThreeLoopCoeff_matches_closed_form_sharp
  rw [abs_lt] at hA
  obtain ⟨hz, -⟩ := zetaFive_bracket
  rw [hdef, lt_abs]
  left
  linarith [hA.1, hA.2]

/-- **Control: the `Li₄(1/2)` term is needed.** The formula with `(100/3)·Li₄(1/2)` dropped
(keeping `(100/3)(ln⁴2/24 − π² ln²2/24)`) is `≈ −16.07`, more than `17` from the literal
(`(100/3)·Li₄(1/2) ≈ 17.249`). -/
theorem closed_form_without_polylog_misses :
    (17 : ℝ) < |(28259 / 5184 + 17101 / 810 * Real.pi ^ 2 - 298 / 9 * Real.pi ^ 2 * Real.log 2
        + 139 / 18 * aperyConstant - 239 / 2160 * Real.pi ^ 4
        + 83 / 72 * Real.pi ^ 2 * aperyConstant - 215 / 24 * zetaFive
        + 100 / 3 * (Real.log 2 ^ 4 / 24 - Real.pi ^ 2 * Real.log 2 ^ 2 / 24)) -
        (eg2_w6_qedThreeLoopCoeff : ℝ)| := by
  have hdef : (28259 / 5184 + 17101 / 810 * Real.pi ^ 2 - 298 / 9 * Real.pi ^ 2 * Real.log 2
        + 139 / 18 * aperyConstant - 239 / 2160 * Real.pi ^ 4
        + 83 / 72 * Real.pi ^ 2 * aperyConstant - 215 / 24 * zetaFive
        + 100 / 3 * (Real.log 2 ^ 4 / 24 - Real.pi ^ 2 * Real.log 2 ^ 2 / 24)) =
      laportaRemiddi - 100 / 3 * polylogFourHalf := by
    unfold laportaRemiddi
    ring
  have hA := qedThreeLoopCoeff_matches_closed_form_sharp
  rw [abs_lt] at hA
  obtain ⟨ha, -⟩ := polylogFourHalf_bracket
  rw [hdef, lt_abs]
  right
  linarith [hA.1, hA.2]

/-- **Control: the `ζ(5)` tail is load-bearing.** With the ten-term partial sum
`Σ_{n=1}^{10} 1/n⁵` in place of `ζ(5)`, the formula misses the literal by more than
`10⁻⁴`, more than 300 times the `3×10⁻⁷` tolerance: the tail beyond ten terms exceeds
`9/440881 ≈ 2.04×10⁻⁵` and carries weight `215/24 ≈ 8.96`. -/
theorem closed_form_with_partial_zetaFive_misses :
    (1 / 10 ^ 4 : ℝ) < |(28259 / 5184 + 17101 / 810 * Real.pi ^ 2 - 298 / 9 * Real.pi ^ 2 * Real.log 2
        + 139 / 18 * aperyConstant - 239 / 2160 * Real.pi ^ 4
        + 83 / 72 * Real.pi ^ 2 * aperyConstant
        - 215 / 24 * ∑ n ∈ Finset.range 10, 1 / ((n : ℝ) + 1) ^ 5
        + 100 / 3 * (polylogFourHalf + Real.log 2 ^ 4 / 24 - Real.pi ^ 2 * Real.log 2 ^ 2 / 24)) -
        (eg2_w6_qedThreeLoopCoeff : ℝ)| := by
  have hdef : (28259 / 5184 + 17101 / 810 * Real.pi ^ 2 - 298 / 9 * Real.pi ^ 2 * Real.log 2
        + 139 / 18 * aperyConstant - 239 / 2160 * Real.pi ^ 4
        + 83 / 72 * Real.pi ^ 2 * aperyConstant
        - 215 / 24 * ∑ n ∈ Finset.range 10, 1 / ((n : ℝ) + 1) ^ 5
        + 100 / 3 * (polylogFourHalf + Real.log 2 ^ 4 / 24 - Real.pi ^ 2 * Real.log 2 ^ 2 / 24)) =
      laportaRemiddi + 215 / 24 * (zetaFive - ∑ n ∈ Finset.range 10, 1 / ((n : ℝ) + 1) ^ 5) := by
    unfold laportaRemiddi
    ring
  have hA := qedThreeLoopCoeff_matches_closed_form_sharp
  rw [abs_lt] at hA
  obtain ⟨hz, -⟩ := zetaFive_bracket_exact
  rw [hdef, zetaFive_partial_ten, lt_abs]
  left
  linarith [hA.1, hA.2]

/-- **Control: the hypothesis `20 ≤ n` of `apery_upper_step_twenty` does work.** At `n = 19`
the upper telescoping step is false: `1/20³` exceeds `u 19 − u 20`. -/
theorem apery_upper_step_twenty_fails_at_nineteen :
    ¬ (1 / ((19 : ℝ) + 1) ^ 3 ≤
      1 / (2 * (19 : ℝ) ^ 2 + 2 * 19 + 1763 / 1764) -
        1 / (2 * (20 : ℝ) ^ 2 + 2 * 20 + 1763 / 1764)) := by
  norm_num

/-- **Control: the hypothesis `1 ≤ n` of `zetaFive_upper_step` does work.** At `n = 0` the
quartic is `D(0) = −2`, `u 0 = −9/2`, and the step `1 ≤ u 0 − u 1` is false. -/
theorem zetaFive_upper_step_fails_at_zero :
    ¬ (1 / ((0 : ℝ) + 1) ^ 5 ≤
      9 / (36 * ((0 : ℝ) ^ 2 + 0) ^ 2 + 48 * ((0 : ℝ) ^ 2 + 0) - 2) -
        9 / (36 * ((1 : ℝ) ^ 2 + 1) ^ 2 + 48 * ((1 : ℝ) ^ 2 + 1) - 2)) := by
  norm_num

/-- **Control: the hypothesis `3 ≤ n` of `zetaFive_lower_step` does work.** At `n = 2`
(`k = 3`, numerator `216·81 − 2136·9 + 1 = −1727`) the lower step is false:
`l 2 − l 3 = 9/1585 − 9/5761` exceeds `1/3⁵`. -/
theorem zetaFive_lower_step_fails_at_two :
    ¬ (9 / (36 * ((2 : ℝ) ^ 2 + 2) ^ 2 + 48 * ((2 : ℝ) ^ 2 + 2) + 1) -
        9 / (36 * ((3 : ℝ) ^ 2 + 3) ^ 2 + 48 * ((3 : ℝ) ^ 2 + 3) + 1) ≤
      1 / ((2 : ℝ) + 1) ^ 5) := by
  norm_num

/-! ## Inline checks -/

#check @tsum_le_sum_range_add_of_telescoping_from
#check riemannZeta_five_eq_zetaFive
#check aperyConstant_bracket_tight
#check zetaFive_bracket
#check polylogFourHalf_bracket
#check laportaRemiddi_bracket
#check qedThreeLoopCoeff_matches_closed_form
#check three_loop_qed_residual_from_closed_form_bracket

/-- `ζ(5)` lies strictly between `1.0369` and `1.037`, and below `ζ(3)`. -/
example : (10369 / 10000 : ℝ) < zetaFive ∧ zetaFive < 1037 / 1000 ∧ zetaFive < aperyConstant := by
  obtain ⟨h1, h2⟩ := zetaFive_bracket
  obtain ⟨h3, -⟩ := aperyConstant_bracket_tight
  refine ⟨by linarith, by linarith, by linarith⟩

/-- The real part of Mathlib's `riemannZeta 5` is in the same bracket. -/
example : (10369277550164 / 10 ^ 13 : ℝ) ≤ (riemannZeta 5).re := by
  rw [riemannZeta_five_eq_zetaFive, Complex.ofReal_re]
  exact zetaFive_bracket.1

/-- `Li₄(1/2)` exceeds its first term `1/2` and is below `1/2 + 1/16·(1 + 1/2 + …) < 0.52`. -/
example : (1 / 2 : ℝ) < polylogFourHalf ∧ polylogFourHalf < 52 / 100 := by
  obtain ⟨h1, h2⟩ := polylogFourHalf_bracket
  constructor <;> linarith

/-- The closed form is positive and between `1` and `6/5`: the three-loop correction
raises `a_e`. -/
example : 1 < laportaRemiddi ∧ laportaRemiddi < 6 / 5 := by
  obtain ⟨h1, h2⟩ := laportaRemiddi_bracket
  constructor <;> linarith

/-- The telescoping majorant with a majorant that is negative before the cut:
`u n = (1/2)ⁿ − 5·[n = 0]`, `u 0 = −4`; from `M = 1` on, `Σ 2^{-(n+1)} ≤ 1/2 + 1/2`. -/
example : ∑' n : ℕ, (1 / 2 : ℝ) ^ (n + 1) ≤
    ∑ n ∈ Finset.range 1, (1 / 2 : ℝ) ^ (n + 1) + ((1 / 2 : ℝ) ^ 1 - if 1 = 0 then 5 else 0) := by
  refine tsum_le_sum_range_add_of_telescoping_from
    (u := fun n : ℕ => (1 / 2 : ℝ) ^ n - if n = 0 then 5 else 0)
    (fun n => by positivity) 1 (fun n hn => ?_) (fun n hn => ?_)
  · have hn0 : n ≠ 0 := by omega
    simp only [hn0, ↓reduceIte, sub_zero]
    positivity
  · have hn0 : n ≠ 0 := by omega
    simp only [hn0, Nat.add_one_ne_zero n, ↓reduceIte, sub_zero]
    rw [pow_succ]
    linarith [pow_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) n]

assert_pure_kernel tsum_le_sum_range_add_of_telescoping_from
assert_pure_kernel apery_upper_step_twenty
assert_pure_kernel apery_partial_twenty
assert_pure_kernel aperyConstant_bracket_twenty
assert_pure_kernel aperyConstant_bracket_tight
assert_pure_kernel zetaFive_summable
assert_pure_kernel riemannZeta_five_eq_zetaFive
assert_pure_kernel zetaFive_upper_step
assert_pure_kernel zetaFive_lower_step
assert_pure_kernel zetaFive_lower_tendsto
assert_pure_kernel zetaFive_partial_ten
assert_pure_kernel zetaFive_bracket_exact
assert_pure_kernel zetaFive_bracket
assert_pure_kernel polylogFourHalf_summable
assert_pure_kernel polylogFourHalf_upper_step
assert_pure_kernel polylogFourHalf_partial_sixteen
assert_pure_kernel polylogFourHalf_bracket_exact
assert_pure_kernel polylogFourHalf_bracket
assert_pure_kernel laportaRemiddi_eq_riemannZeta_form
assert_pure_kernel laportaRemiddi_bracket
assert_pure_kernel qedThreeLoopCoeff_matches_closed_form_sharp
assert_pure_kernel qedThreeLoopCoeff_matches_closed_form
assert_pure_kernel alpha_over_pi_bracket
assert_pure_kernel three_loop_qed_residual_from_closed_form_bracket
assert_pure_kernel threeLoopSum_closed_form_near_literal_sum
assert_pure_kernel closed_form_without_zetaFive_misses
assert_pure_kernel closed_form_without_polylog_misses
assert_pure_kernel closed_form_with_partial_zetaFive_misses
assert_pure_kernel apery_upper_step_twenty_fails_at_nineteen
assert_pure_kernel zetaFive_upper_step_fails_at_zero
assert_pure_kernel zetaFive_lower_step_fails_at_two

end PhysProof.QEDThreeLoop
