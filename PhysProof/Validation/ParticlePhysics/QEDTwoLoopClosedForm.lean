/- @dashboard
id: qed_two_loop_closed_form
label: Electron g-2 two-loop coefficient from its closed form
phase: 10
difficulty: medium
blocks:
blockedBy: electron_gminus2_test
desc: Evaluates the Petermann–Sommerfield closed form 197/144 + π²/12 − (π²/2)·ln 2 + (3/4)·ζ(3) for the two-loop QED coefficient of the electron anomalous magnetic moment, with ζ(3) taken as Mathlib's riemannZeta 3 and bracketed by ten explicit terms plus a two-sided telescoping tail. The kernel shows the closed form lies in (−0.32847900, −0.32847895), within 10⁻⁷ of the 12-digit literal used by the g-2 test, and that the two-loop QED residual against the 2023 measurement stays below 2×10⁻⁸ when the closed form replaces the literal. That this closed form is the coefficient of the two-loop Feynman diagrams is cited, not derived.
relevance: The theory side of the most precise test in physics no longer rests on a copied 12-digit decimal at two loops; the decimal is now checked against its exact formula to 10⁻⁷.
ref: Petermann, Helv. Phys. Acta 30, 407 (1957); Sommerfield, Phys. Rev. 107, 328 (1957)
-/

/- NARRATIVE
The two-loop coefficient of the electron anomalous magnetic moment is the number
−0.328478965579… multiplying (α/π)². Petermann and Sommerfield found it in closed
form in 1957: 197/144 + π²/12 − (π²/2)·ln 2 + (3/4)·ζ(3). The g-2 test file carries
it as a 12-digit decimal literal. This module evaluates the closed form inside the
kernel. Mathlib supplies interval bounds for π and ln 2. ζ(3), Apéry's constant,
has none, so the module brackets it: ten explicit terms of Σ 1/n³ plus a tail
pinned between two telescoping sums, 1/221 below and 1/(221 − 1/484) above, a
window 4×10⁻⁸ wide. The closed form then lands within 10⁻⁷ of the decimal
literal, and the two-loop residual against the 2023 measurement is re-proved
with the closed form in place of the literal.
-/

/- PLAIN
The number that sets the second correction to the electron's magnetism is now
computed from its exact recipe — a fraction, π, the logarithm of 2 and the sum
1 + 1/8 + 1/27 + … — rather than copied as a decimal. The infinite sum is
handled by adding ten terms exactly and trapping everything after them between
two quantities whose values are known exactly.
confidence: 85
breaks: The recipe itself comes from evaluating Feynman diagrams in 1957; that step is cited, and the kernel only checks the arithmetic of the recipe.
-/

import PhysProof.Validation.ParticlePhysics.ElectronGMinus2Test
import PhysProof.Util.AssertPureKernel
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Analysis.PSeries
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Topology.Algebra.InfiniteSum.Real

/-! # Petermann–Sommerfield two-loop g−2 coefficient from its closed form

One-line answer: the closed form `197/144 + π²/12 − (π²/2)·ln 2 + (3/4)·ζ(3)`, with
`ζ(3)` Mathlib's `riemannZeta 3`, lies in `(−0.32847900, −0.32847895)`, within
`10⁻⁷` of the 12-digit literal `qedTwoLoopCoeff`, and the two-loop residual against
the Fan et al. 2023 measurement stays in `(1.44, 1.50)×10⁻⁸` when the closed form
replaces that literal.

## Main definitions

* `aperyConstant` — `ζ(3)` as the real series `Σ_{n≥0} 1/(n+1)³`.
* `petermannSommerfield` — the closed form `197/144 + π²/12 − (π²/2)·log 2 + (3/4)·ζ(3)`.

## Main results

* `riemannZeta_three_eq_aperyConstant` — `riemannZeta 3 = aperyConstant` (as complex
  numbers), so the `ζ(3)` here is Mathlib's Riemann zeta function at `3`.
* `aperyConstant_bracket_exact` — `S₁₀ + 1/221 ≤ ζ(3) ≤ S₁₀ + 484/106963`, where `S₁₀`
  is the exact rational `Σ_{n=1}^{10} 1/n³`; width `≈ 4.2×10⁻⁸`.
* `aperyConstant_bracket` — `1.20205687 < ζ(3) < 1.20205692`.
* `petermannSommerfield_bracket` — `−0.32847900 < closed form < −0.32847895`.
* `qedTwoLoopCoeff_matches_closed_form_sharp` — `|closed form − qedTwoLoopCoeff| < 10⁻⁷`.
* `qedTwoLoopCoeff_matches_closed_form` — the same with the work item's `10⁻⁵`.
* `two_loop_qed_residual_from_closed_form` — `|a_e^{Fan 2023} − (α/(2π) + A·(α/π)²)| < 2×10⁻⁸`
  with `A` the closed form.
* `two_loop_qed_residual_from_closed_form_bracket` — the same residual lies in
  `(1.44×10⁻⁸, 1.50×10⁻⁸)`, strictly positive.

Two general lemmas carry the tail estimate: `tsum_le_sum_range_add_of_telescoping`
and `sum_range_add_le_tsum_of_telescoping` bound a nonnegative series by a finite
partial sum plus a telescoping majorant or minorant.

## Why this matters

`qedTwoLoopCoeff` in `ElectronGMinus2Test` was a decimal literal whose docstring says the
closed form is "cited, NOT formalized". The decimal now has a kernel-checked
relation to its exact formula: moving the literal by more than `1.1×10⁻⁷` in either
direction would make `qedTwoLoopCoeff_matches_closed_form_sharp` false.

## Where it breaks

* That `petermannSommerfield` is the two-loop QED coefficient — the sum of the
  seven fourth-order Feynman diagrams — is cited physics (Petermann 1957,
  Sommerfield 1957). The kernel checks the arithmetic of the
  closed form, not its derivation from QED.
* The match is to `10⁻⁷`, not to the literal's 12 digits; the bracket width is set by
  the `ζ(3)` tail (`≈ 4.2×10⁻⁸`) and the `ln 2` bounds.
* The residual theorems use the encoded CODATA-2022 `α` and the Fan 2023 `a_e`
  literals from `ElectronGMinus2Test`. The residual's size matches the cited
  three-loop term `≈ +1.48×10⁻⁸`; that term is not formalized here.
* `ElectronGMinus2Test` is unchanged; its literal and its docstring are untouched.

Provenance: session 1061, task `claude-qed-two-loop-closed-form-2026-11-15`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.QEDTwoLoop

open Filter Topology

/-! ## Telescoping tail bounds for nonnegative series -/

/-- **Telescoping majorant.** If `f ≥ 0`, `u ≥ 0` and `f n ≤ u n − u (n+1)` for every
`n ≥ M`, then `Σ' f ≤ Σ_{n<M} f n + u M`. Summability of `f` is a consequence (through
`Real.tsum_le_of_sum_range_le`), not a hypothesis. -/
theorem tsum_le_sum_range_add_of_telescoping {f u : ℕ → ℝ} (hf : ∀ n, 0 ≤ f n)
    (hu : ∀ n, 0 ≤ u n) (M : ℕ) (hstep : ∀ n, M ≤ n → f n ≤ u n - u (n + 1)) :
    ∑' n, f n ≤ ∑ n ∈ Finset.range M, f n + u M := by
  have key : ∀ K, M ≤ K →
      ∑ n ∈ Finset.range K, f n ≤ ∑ n ∈ Finset.range M, f n + u M - u K := by
    intro K hK
    induction K, hK using Nat.le_induction with
    | base => simp
    | succ K hMK ih =>
      rw [Finset.sum_range_succ]
      have := hstep K hMK
      linarith
  refine Real.tsum_le_of_sum_range_le hf (fun K => ?_)
  rcases le_total M K with hMK | hKM
  · have := key K hMK
    have := hu K
    linarith
  · have h1 : ∑ n ∈ Finset.range K, f n ≤ ∑ n ∈ Finset.range M, f n :=
      Finset.sum_le_sum_of_subset_of_nonneg (Finset.range_mono hKM) (fun i _ _ => hf i)
    have := hu M
    linarith

/-- **Telescoping minorant.** If `f ≥ 0` is summable, `l n − l (n+1) ≤ f n` for every
`n ≥ M`, and `l n → 0`, then `Σ_{n<M} f n + l M ≤ Σ' f`. -/
theorem sum_range_add_le_tsum_of_telescoping {f l : ℕ → ℝ} (hf : ∀ n, 0 ≤ f n)
    (hs : Summable f) (M : ℕ) (hstep : ∀ n, M ≤ n → l n - l (n + 1) ≤ f n)
    (hl : Tendsto l atTop (𝓝 0)) :
    ∑ n ∈ Finset.range M, f n + l M ≤ ∑' n, f n := by
  have key : ∀ K, M ≤ K →
      ∑ n ∈ Finset.range M, f n + l M - l K ≤ ∑ n ∈ Finset.range K, f n := by
    intro K hK
    induction K, hK using Nat.le_induction with
    | base => simp
    | succ K hMK ih =>
      rw [Finset.sum_range_succ]
      have := hstep K hMK
      linarith
  have hlim : Tendsto (fun K => ∑ n ∈ Finset.range M, f n + l M - l K) atTop
      (𝓝 (∑ n ∈ Finset.range M, f n + l M - 0)) := tendsto_const_nhds.sub hl
  rw [sub_zero] at hlim
  refine le_of_tendsto hlim ?_
  filter_upwards [eventually_ge_atTop M] with K hK
  exact (key K hK).trans (hs.sum_le_tsum _ (fun i _ => hf i))

/-! ## Apéry's constant `ζ(3)` -/

/-- **Apéry's constant** `ζ(3) = Σ_{n≥1} 1/n³`, written with the index shifted to
start at `0`. `riemannZeta_three_eq_aperyConstant` identifies it with Mathlib's
`riemannZeta 3`. -/
noncomputable def aperyConstant : ℝ := ∑' n : ℕ, 1 / ((n : ℝ) + 1) ^ 3

/-- The series defining `aperyConstant` converges (the `p = 3` series). -/
theorem aperyConstant_summable : Summable (fun n : ℕ => 1 / ((n : ℝ) + 1) ^ 3) := by
  have h := (summable_nat_add_iff 1).mpr
    (Real.summable_one_div_nat_pow.mpr (by norm_num : 1 < 3))
  refine h.congr (fun n => ?_)
  push_cast
  ring

/-- **The `ζ(3)` here is Mathlib's Riemann zeta at `3`:** `riemannZeta 3 = aperyConstant`.
The proof goes through `zeta_nat_eq_tsum_of_gt_one` and drops the `n = 0` term,
which is `1/0³ = 0` in Lean. -/
theorem riemannZeta_three_eq_aperyConstant : riemannZeta 3 = (aperyConstant : ℂ) := by
  have h := zeta_nat_eq_tsum_of_gt_one (k := 3) (by norm_num)
  have hs : Summable (fun n : ℕ => 1 / ((n + 1 : ℕ) : ℂ) ^ 3) := by
    refine (Complex.summable_ofReal.mpr aperyConstant_summable).congr (fun n => ?_)
    push_cast
    ring
  rw [show ((3 : ℕ) : ℂ) = 3 by norm_num] at h
  rw [h, tsum_eq_zero_add' hs, aperyConstant, Complex.ofReal_tsum]
  simp only [CharP.cast_eq_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow,
    div_zero, zero_add]
  congr 1
  funext n
  push_cast
  ring

/-- Lower telescoping step, for every `n`: with `l n = 1/(2n² + 2n + 1)`,
`l n − l (n+1) ≤ 1/(n+1)³`. Exact difference: `1/((n+1)³·(2n²+2n+1)·(2n²+6n+5))`. -/
theorem apery_lower_step (n : ℕ) :
    1 / (2 * (n : ℝ) ^ 2 + 2 * n + 1) -
        1 / (2 * ((n + 1 : ℕ) : ℝ) ^ 2 + 2 * ((n + 1 : ℕ) : ℝ) + 1)
      ≤ 1 / ((n : ℝ) + 1) ^ 3 := by
  have hx : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  push_cast
  have h1 : (0 : ℝ) < 2 * (n : ℝ) ^ 2 + 2 * n + 1 := by positivity
  have h2 : (0 : ℝ) < 2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 1 := by positivity
  have h3 : (0 : ℝ) < ((n : ℝ) + 1) ^ 3 := by positivity
  have key : 1 / ((n : ℝ) + 1) ^ 3 - (1 / (2 * (n : ℝ) ^ 2 + 2 * n + 1) -
      1 / (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 1)) =
      1 / (((n : ℝ) + 1) ^ 3 * (2 * (n : ℝ) ^ 2 + 2 * n + 1) *
        (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 1)) := by
    field_simp
    ring
  have : 0 ≤ 1 / (((n : ℝ) + 1) ^ 3 * (2 * (n : ℝ) ^ 2 + 2 * n + 1) *
        (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 1)) := by positivity
  linarith

/-- Upper telescoping step, for `n ≥ 10`: with `u n = 1/(2n² + 2n + 483/484)`,
`1/(n+1)³ ≤ u n − u (n+1)`. Exact difference: `((n+1)²/121 − (483/484)²)` over a
positive denominator, nonnegative exactly when `n + 1 ≥ 11·483/484 ≈ 10.98`, so the
step needs the hypothesis `10 ≤ n`: it fails for every `n ≤ 9`. -/
theorem apery_upper_step (n : ℕ) (hn : 10 ≤ n) :
    1 / ((n : ℝ) + 1) ^ 3 ≤
      1 / (2 * (n : ℝ) ^ 2 + 2 * n + 483 / 484) -
        1 / (2 * ((n + 1 : ℕ) : ℝ) ^ 2 + 2 * ((n + 1 : ℕ) : ℝ) + 483 / 484) := by
  have hx : (10 : ℝ) ≤ n := by exact_mod_cast hn
  push_cast
  have h1 : (0 : ℝ) < 2 * (n : ℝ) ^ 2 + 2 * n + 483 / 484 := by positivity
  have h2 : (0 : ℝ) < 2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 483 / 484 := by positivity
  have h3 : (0 : ℝ) < ((n : ℝ) + 1) ^ 3 := by positivity
  have key : 1 / (2 * (n : ℝ) ^ 2 + 2 * n + 483 / 484) -
        1 / (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 483 / 484) - 1 / ((n : ℝ) + 1) ^ 3 =
      (((n : ℝ) + 1) ^ 2 / 121 - (483 / 484) ^ 2) /
        (((n : ℝ) + 1) ^ 3 * (2 * (n : ℝ) ^ 2 + 2 * n + 483 / 484) *
          (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 483 / 484)) := by
    field_simp
    ring
  have hnum : 0 ≤ ((n : ℝ) + 1) ^ 2 / 121 - (483 / 484) ^ 2 := by nlinarith
  have : 0 ≤ (((n : ℝ) + 1) ^ 2 / 121 - (483 / 484) ^ 2) /
        (((n : ℝ) + 1) ^ 3 * (2 * (n : ℝ) ^ 2 + 2 * n + 483 / 484) *
          (2 * ((n : ℝ) + 1) ^ 2 + 2 * ((n : ℝ) + 1) + 483 / 484)) := by
    apply div_nonneg hnum
    positivity
  linarith

/-- The lower telescoping function `1/(2n² + 2n + 1)` tends to `0`. -/
theorem apery_lower_tendsto :
    Tendsto (fun n : ℕ => 1 / (2 * (n : ℝ) ^ 2 + 2 * n + 1)) atTop (𝓝 0) := by
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds
    tendsto_one_div_add_atTop_nhds_zero_nat (fun n => ?_) (fun n => ?_)
  · positivity
  · have hx : (0 : ℝ) ≤ n := Nat.cast_nonneg n
    apply one_div_le_one_div_of_le (by positivity)
    nlinarith

/-- The first ten terms: `Σ_{n=1}^{10} 1/n³ = 19164113947/16003008000` exactly. -/
theorem apery_partial_ten :
    ∑ n ∈ Finset.range 10, 1 / ((n : ℝ) + 1) ^ 3 = 19164113947 / 16003008000 := by
  simp only [Finset.sum_range_succ, Finset.sum_range_zero]
  norm_num

/-- **Exact rational bracket for `ζ(3)`:** ten explicit terms plus the telescoping tail,
`S₁₀ + 1/221 ≤ ζ(3) ≤ S₁₀ + 484/106963` with `S₁₀ = 19164113947/16003008000`.
The window is exactly `484/106963 − 1/221 = 1/23638823 ≈ 4.23×10⁻⁸`. -/
theorem aperyConstant_bracket_exact :
    (19164113947 / 16003008000 : ℝ) + 1 / 221 ≤ aperyConstant ∧
      aperyConstant ≤ 19164113947 / 16003008000 + 484 / 106963 := by
  have hf : ∀ n : ℕ, 0 ≤ 1 / ((n : ℝ) + 1) ^ 3 := fun n => by positivity
  constructor
  · have h := sum_range_add_le_tsum_of_telescoping hf aperyConstant_summable 10
      (l := fun n : ℕ => 1 / (2 * (n : ℝ) ^ 2 + 2 * n + 1))
      (fun n _ => apery_lower_step n) apery_lower_tendsto
    rw [apery_partial_ten] at h
    unfold aperyConstant
    norm_num at h ⊢
    linarith
  · have h := tsum_le_sum_range_add_of_telescoping hf
      (u := fun n : ℕ => 1 / (2 * (n : ℝ) ^ 2 + 2 * n + 483 / 484))
      (fun n => by positivity) 10 (fun n hn => apery_upper_step n hn)
    rw [apery_partial_ten] at h
    unfold aperyConstant
    norm_num at h ⊢
    linarith

/-- **Decimal bracket for `ζ(3)`:** `1.20205687 < ζ(3) < 1.20205692` (width `5×10⁻⁸`;
the true value is `1.2020569031…`). -/
theorem aperyConstant_bracket :
    (120205687 / 10 ^ 8 : ℝ) < aperyConstant ∧ aperyConstant < 120205692 / 10 ^ 8 := by
  obtain ⟨h1, h2⟩ := aperyConstant_bracket_exact
  constructor <;> norm_num at h1 h2 ⊢ <;> linarith

/-! ## The Petermann–Sommerfield closed form -/

/-- **The Petermann–Sommerfield closed form** of the two-loop QED coefficient of the
electron anomalous magnetic moment (Petermann, Helv. Phys. Acta 30, 407 (1957);
Sommerfield, Phys. Rev. 107, 328 (1957)):
`A₁⁽⁴⁾ = 197/144 + π²/12 − (π²/2)·ln 2 + (3/4)·ζ(3)`.
This definition is the formula. That the formula equals the sum of the two-loop
Feynman diagrams is cited physics, not proved here. -/
noncomputable def petermannSommerfield : ℝ :=
  197 / 144 + Real.pi ^ 2 / 12 - Real.pi ^ 2 / 2 * Real.log 2 + 3 / 4 * aperyConstant

/-- The closed form with `ζ(3)` written as Mathlib's `riemannZeta 3` (its real part;
`riemannZeta_three_eq_aperyConstant` shows the imaginary part is `0`). -/
theorem petermannSommerfield_eq_riemannZeta_form :
    petermannSommerfield =
      197 / 144 + Real.pi ^ 2 / 12 - Real.pi ^ 2 / 2 * Real.log 2 +
        3 / 4 * (riemannZeta 3).re := by
  rw [riemannZeta_three_eq_aperyConstant, Complex.ofReal_re]
  rfl

/-- **Kernel bracket of the closed form:** `−0.32847900 < A₁⁽⁴⁾ < −0.32847895`.
Inputs: Mathlib's 20-digit π bounds (`Real.pi_gt_d20`, `Real.pi_lt_d20`), its 9-digit
`ln 2` bounds (`Real.log_two_gt_d9`, `Real.log_two_lt_d9`) and `aperyConstant_bracket`.
The `π²·(1/12 − (ln 2)/2)` term has a negative coefficient, so its lower end pairs the
upper π² bound with the upper `ln 2` bound, and vice versa. -/
theorem petermannSommerfield_bracket :
    (-32847900 / 10 ^ 8 : ℝ) < petermannSommerfield ∧
      petermannSommerfield < -32847895 / 10 ^ 8 := by
  have hπlo : (314159265358979323846 / 10 ^ 20 : ℝ) < Real.pi := by
    have := Real.pi_gt_d20
    norm_num at this ⊢
    linarith
  have hπhi : Real.pi < 314159265358979323847 / 10 ^ 20 := by
    have := Real.pi_lt_d20
    norm_num at this ⊢
    linarith
  have hLlo : (6931471803 / 10 ^ 10 : ℝ) < Real.log 2 := by
    have := Real.log_two_gt_d9
    norm_num at this ⊢
    linarith
  have hLhi : Real.log 2 < 6931471808 / 10 ^ 10 := by
    have := Real.log_two_lt_d9
    norm_num at this ⊢
    linarith
  obtain ⟨hzlo, hzhi⟩ := aperyConstant_bracket
  have hP0 : (0 : ℝ) < Real.pi ^ 2 := by positivity
  have hPlo : (314159265358979323846 / 10 ^ 20 : ℝ) ^ 2 < Real.pi ^ 2 :=
    pow_lt_pow_left₀ hπlo (by norm_num) (by norm_num)
  have hPhi : Real.pi ^ 2 < (314159265358979323847 / 10 ^ 20 : ℝ) ^ 2 :=
    pow_lt_pow_left₀ hπhi Real.pi_pos.le (by norm_num)
  -- `k = 1/12 − (ln 2)/2 ∈ (klo, khi)`, both endpoints negative.
  have hk1 : 0 < (1 / 12 - Real.log 2 / 2) - (1 / 12 - 6931471808 / 10 ^ 10 / 2 : ℝ) := by
    linarith
  have hk2 : 0 < (1 / 12 - 6931471803 / 10 ^ 10 / 2 : ℝ) - (1 / 12 - Real.log 2 / 2) := by
    linarith
  have hlow := mul_pos hP0 hk1
  have hlow' := mul_pos (by norm_num : (0 : ℝ) < -(1 / 12 - 6931471808 / 10 ^ 10 / 2))
    (sub_pos.mpr hPhi)
  have hup := mul_pos hP0 hk2
  have hup' := mul_pos (by norm_num : (0 : ℝ) < -(1 / 12 - 6931471803 / 10 ^ 10 / 2))
    (sub_pos.mpr hPlo)
  unfold petermannSommerfield
  constructor
  · nlinarith
  · nlinarith

/-- **The 12-digit literal agrees with its closed form to `10⁻⁷`:**
`|A₁⁽⁴⁾ − qedTwoLoopCoeff| < 10⁻⁷`. The bound is set by the `ζ(3)` tail and the `ln 2`
bounds, not by the literal; the true gap, about `1.9×10⁻¹³` by external high-precision
evaluation, is not proved here. -/
theorem qedTwoLoopCoeff_matches_closed_form_sharp :
    |petermannSommerfield - (qedTwoLoopCoeff : ℝ)| < 1 / 10 ^ 7 := by
  obtain ⟨h1, h2⟩ := petermannSommerfield_bracket
  have hq : (qedTwoLoopCoeff : ℝ) = -328478965579 / 10 ^ 12 := by
    simp only [qedTwoLoopCoeff]
    push_cast
    ring
  rw [hq, abs_lt]
  constructor <;> linarith

/-- **The two-loop coefficient computed from its closed form** (work-item target, at
the `10⁻⁵` tolerance it names): `|A₁⁽⁴⁾ − qedTwoLoopCoeff| < 10⁻⁵`. A corollary of
`qedTwoLoopCoeff_matches_closed_form_sharp`. -/
theorem qedTwoLoopCoeff_matches_closed_form :
    |petermannSommerfield - (qedTwoLoopCoeff : ℝ)| < 1 / 10 ^ 5 := by
  have := qedTwoLoopCoeff_matches_closed_form_sharp
  have h : (1 / 10 ^ 7 : ℝ) < 1 / 10 ^ 5 := by norm_num
  linarith

/-! ## The two-loop residual with the closed form in place of the literal -/

/-- `0 < (α/π)² < 6×10⁻⁶` at the encoded CODATA-2022 `α`. -/
theorem alpha_over_pi_sq_lt :
    0 < (alphaCODATA2022 / Real.pi) ^ 2 ∧ (alphaCODATA2022 / Real.pi) ^ 2 < 6 / 10 ^ 6 := by
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hπ : (314 / 100 : ℝ) < Real.pi := by
    have := Real.pi_gt_d2
    norm_num at this ⊢
    linarith
  have hq0 : 0 < alphaCODATA2022 / Real.pi := by
    rw [hα]
    positivity
  have hq1 : alphaCODATA2022 / Real.pi < 1 / 420 := by
    rw [hα, div_lt_iff₀ Real.pi_pos]
    nlinarith
  refine ⟨by positivity, ?_⟩
  have hsq : (alphaCODATA2022 / Real.pi) ^ 2 < (1 / 420) ^ 2 :=
    pow_lt_pow_left₀ hq1 hq0.le (by norm_num)
  have : ((1 : ℝ) / 420) ^ 2 < 6 / 10 ^ 6 := by norm_num
  linarith

/-- **Two-loop residual, closed form in place of the literal, bracketed:**
`1.44×10⁻⁸ < a_e^{Fan 2023} − (α/(2π) + A₁⁽⁴⁾·(α/π)²) < 1.50×10⁻⁸`.
The residual is strictly positive; its size matches the cited three-loop term
`1.181241456·(α/π)³ ≈ +1.48×10⁻⁸` (Laporta–Remiddi), which is not formalized here.
Inputs: `two_loop_sum_in_band` (literal), `qedTwoLoopCoeff_matches_closed_form_sharp`
and `alpha_over_pi_sq_lt`; replacing the literal by the closed form moves the sum by
less than `6×10⁻¹³`. -/
theorem two_loop_qed_residual_from_closed_form_bracket :
    (144 / 10 ^ 10 : ℝ) <
        (electron_ae_measured.value : ℝ) -
          (alphaCODATA2022 / (2 * Real.pi)
            + petermannSommerfield * (alphaCODATA2022 / Real.pi) ^ 2) ∧
    (electron_ae_measured.value : ℝ) -
          (alphaCODATA2022 / (2 * Real.pi)
            + petermannSommerfield * (alphaCODATA2022 / Real.pi) ^ 2)
        < 150 / 10 ^ 10 := by
  have h := two_loop_sum_in_band
  have hval : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  obtain ⟨hx0, hx1⟩ := alpha_over_pi_sq_lt
  have hA := qedTwoLoopCoeff_matches_closed_form_sharp
  rw [abs_lt] at hA
  obtain ⟨hA1, hA2⟩ := hA
  set x := (alphaCODATA2022 / Real.pi) ^ 2 with hx
  have hd1 : (petermannSommerfield - (qedTwoLoopCoeff : ℝ)) * x < 1 / 10 ^ 7 * (6 / 10 ^ 6) := by
    nlinarith
  have hd2 : -(1 / 10 ^ 7) * (6 / 10 ^ 6) < (petermannSommerfield - (qedTwoLoopCoeff : ℝ)) * x := by
    nlinarith
  rw [hval]
  constructor <;> nlinarith [h.1, h.2]

/-- **Two loops of QED, with the coefficient computed from its closed form, reproduce the
Fan 2023 measurement to `2×10⁻⁸`** (work-item target):
`|a_e^{Fan 2023} − (α/(2π) + A₁⁽⁴⁾·(α/π)²)| < 2×10⁻⁸`. The statement of
`two_loop_qed_residual_derived` (in `ElectronGMinus2Test`) with `petermannSommerfield` in place
of the asserted literal `qedTwoLoopCoeff`. -/
theorem two_loop_qed_residual_from_closed_form :
    |(electron_ae_measured.value : ℝ) -
        (alphaCODATA2022 / (2 * Real.pi)
          + petermannSommerfield * (alphaCODATA2022 / Real.pi) ^ 2)| < 2 / 10 ^ 8 := by
  obtain ⟨h1, h2⟩ := two_loop_qed_residual_from_closed_form_bracket
  rw [abs_lt]
  constructor <;> linarith

/-! ## Controls: what fails without the tail and without `ζ(3)` -/

/-- **Control: the ten-term partial sum alone is not `ζ(3)`.** The tail beyond ten terms
exceeds `4×10⁻³`, so a closed form evaluated with the truncated sum misses the
literal by more than `3×10⁻³`, 300 times the work item's `10⁻⁵` tolerance. The tail
estimate is load-bearing. -/
theorem closed_form_with_partial_sum_misses :
    (4 / 10 ^ 3 : ℝ) < aperyConstant - ∑ n ∈ Finset.range 10, 1 / ((n : ℝ) + 1) ^ 3 ∧
    (3 / 10 ^ 3 : ℝ) < |(197 / 144 + Real.pi ^ 2 / 12 - Real.pi ^ 2 / 2 * Real.log 2 +
        3 / 4 * ∑ n ∈ Finset.range 10, 1 / ((n : ℝ) + 1) ^ 3) - (qedTwoLoopCoeff : ℝ)| := by
  obtain ⟨hz, -⟩ := aperyConstant_bracket_exact
  have hA := qedTwoLoopCoeff_matches_closed_form_sharp
  rw [abs_lt] at hA
  rw [apery_partial_ten]
  refine ⟨by linarith, ?_⟩
  have hdef : petermannSommerfield =
      197 / 144 + Real.pi ^ 2 / 12 - Real.pi ^ 2 / 2 * Real.log 2 + 3 / 4 * aperyConstant :=
    rfl
  rw [lt_abs]
  right
  linarith [hA.1, hA.2]

/-- **Control: the hypothesis `10 ≤ n` of `apery_upper_step` does work.** At `n = 9` the
upper telescoping step is false: `1/10³` exceeds `u 9 − u 10`. -/
theorem apery_upper_step_fails_at_nine :
    ¬ (1 / ((9 : ℝ) + 1) ^ 3 ≤
      1 / (2 * (9 : ℝ) ^ 2 + 2 * 9 + 483 / 484) -
        1 / (2 * (10 : ℝ) ^ 2 + 2 * 10 + 483 / 484)) := by
  norm_num

/-- **Control: the `ζ(3)` term is needed.** Without `(3/4)·ζ(3)` the formula gives
`≈ −1.230`, more than `0.9` from the literal. -/
theorem closed_form_without_zeta_misses :
    (9 / 10 : ℝ) < |(197 / 144 + Real.pi ^ 2 / 12 - Real.pi ^ 2 / 2 * Real.log 2) -
        (qedTwoLoopCoeff : ℝ)| := by
  obtain ⟨hz, -⟩ := aperyConstant_bracket
  have hA := qedTwoLoopCoeff_matches_closed_form_sharp
  rw [abs_lt] at hA
  have hdef : petermannSommerfield =
      197 / 144 + Real.pi ^ 2 / 12 - Real.pi ^ 2 / 2 * Real.log 2 + 3 / 4 * aperyConstant :=
    rfl
  rw [lt_abs]
  right
  linarith [hA.1, hA.2]

/-! ## Inline checks -/

#check @tsum_le_sum_range_add_of_telescoping
#check @sum_range_add_le_tsum_of_telescoping
#check riemannZeta_three_eq_aperyConstant
#check aperyConstant_bracket
#check petermannSommerfield_bracket
#check qedTwoLoopCoeff_matches_closed_form
#check two_loop_qed_residual_from_closed_form

/-- `ζ(3)` lies strictly between `1.2` and `1.21`. -/
example : (6 / 5 : ℝ) < aperyConstant ∧ aperyConstant < 121 / 100 := by
  obtain ⟨h1, h2⟩ := aperyConstant_bracket
  constructor <;> linarith

/-- The real part of Mathlib's `riemannZeta 3` is in the same bracket. -/
example : (120205687 / 10 ^ 8 : ℝ) < (riemannZeta 3).re := by
  rw [riemannZeta_three_eq_aperyConstant, Complex.ofReal_re]
  exact aperyConstant_bracket.1

/-- The closed form is negative: the two-loop correction lowers `a_e`. -/
example : petermannSommerfield < 0 := by
  have := petermannSommerfield_bracket.2
  linarith

/-- The telescoping majorant on a concrete geometric case: `Σ 2^{-(n+1)} ≤ 0 + 1`. -/
example : ∑' n : ℕ, (1 / 2 : ℝ) ^ (n + 1) ≤ ∑ n ∈ Finset.range 0, (1 / 2 : ℝ) ^ (n + 1) + 1 := by
  refine tsum_le_sum_range_add_of_telescoping (u := fun n => (1 / 2 : ℝ) ^ n)
    (fun n => by positivity) (fun n => by positivity) 0 (fun n _ => ?_)
  rw [pow_succ]
  linarith [pow_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2) n]

assert_pure_kernel tsum_le_sum_range_add_of_telescoping
assert_pure_kernel sum_range_add_le_tsum_of_telescoping
assert_pure_kernel aperyConstant_summable
assert_pure_kernel riemannZeta_three_eq_aperyConstant
assert_pure_kernel apery_lower_step
assert_pure_kernel apery_upper_step
assert_pure_kernel apery_lower_tendsto
assert_pure_kernel apery_partial_ten
assert_pure_kernel aperyConstant_bracket_exact
assert_pure_kernel aperyConstant_bracket
assert_pure_kernel petermannSommerfield_eq_riemannZeta_form
assert_pure_kernel petermannSommerfield_bracket
assert_pure_kernel qedTwoLoopCoeff_matches_closed_form_sharp
assert_pure_kernel qedTwoLoopCoeff_matches_closed_form
assert_pure_kernel alpha_over_pi_sq_lt
assert_pure_kernel two_loop_qed_residual_from_closed_form_bracket
assert_pure_kernel two_loop_qed_residual_from_closed_form
assert_pure_kernel closed_form_with_partial_sum_misses
assert_pure_kernel closed_form_without_zeta_misses
assert_pure_kernel apery_upper_step_fails_at_nine

end PhysProof.QEDTwoLoop
