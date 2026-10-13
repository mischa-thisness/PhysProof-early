/- @dashboard
id: bcs_gap_ratio
label: BCS Gap Ratio Enclosure
domain: condensed_matter
phase: 10
difficulty: easy
blockedBy:
blocks:
desc: Kernel-checked enclosure [3.52, 3.54] of the specified weak-coupling BCS formula 2*pi*e^{-gamma_E}; deriving that formula from the microscopic gap equation remains separate.
relevance: The exact closed form bcsGapRatio := 2*pi*exp(-gamma_E) is enclosed using harmonic-sum/logarithm sandwiches at 255 and 256, certified bounds on log 2 and pi, and finite exponential series with a proved remainder. This proves numerical bounds on the mathematical constant used by weak-coupling BCS theory. It does not construct the superconducting model or derive its gap equation.
ref: Bardeen-Cooper-Schrieffer (Phys. Rev. 108, 1175, 1957); Tinkham, Introduction to Superconductivity
url: https://en.wikipedia.org/wiki/BCS_theory
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
The weak-coupling BCS model assigns the same gap-to-temperature ratio to materials in its domain. This file checks the numerical value of its exact formula, 2 pi e^(−gamma_E), like tightening the brackets around a point on a ruler. The point is proved to lie between 3.52 and 3.54. Deriving why the physical model gives this formula is a separate task.
confidence: 78
breaks: The ruler shows certified arithmetic on a specified formula; it does not show a microscopic superconducting model or establish the physical applicability of weak coupling.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="20" y1="41" x2="42" y2="41" stroke="var(--text2)"/>
  <line x1="27" y1="40" x2="27" y2="12" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="37" y1="40" x2="37" y2="32" stroke="var(--text2)" stroke-width="2.6"/>
  <line x1="8" y1="60" x2="72" y2="60" stroke="var(--text2)"/>
  <polyline points="21 55 18 55 18 65 21 65" stroke="var(--amber)" stroke-width="2"/>
  <polyline points="61 55 64 55 64 65 61 65" stroke="var(--amber)" stroke-width="2"/>
  <line x1="50" y1="64" x2="58" y2="64" stroke="var(--green)"/>
  <circle cx="54" cy="60" r="3" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
/-
# The BCS universal gap ratio: a closed-form enclosure

Weak-coupling BCS theory predicts a *parameter-free* universal ratio between the
zero-temperature energy gap `Δ(0)` and the critical temperature `T_c`:

    2 · Δ(0) / (k_B · T_c)  =  2π · e^{−γ_E}  ≈  3.52775

where `γ_E` is the Euler-Mascheroni constant. This file pins the closed form
`bcsGapRatio := 2π · e^{−γ_E}` as a Lean definition and *derives* a rational
enclosure of it, rather than asserting the number `3.528`.

## Numerical result and physical scope

The harmonic/log sandwiches at n = 255 and 256, together with
`log 256 = 8 log 2`, give `γ_E ∈ [0.5752, 0.5792]`. Finite exponential
Taylor sums and their analytic remainder give `exp γ_E ∈ [1.7774, 1.7847]`.
Combining this with certified π bounds proves `bcsGapRatio ∈ [3.52, 3.54]`.
The earlier `[3, 252/65]` theorem is retained with its original signature.

This is a numerical derivation from the specified closed-form formula. It does
not derive the BCS gap equation, its weak-coupling limit, or the applicability of
that model to a material. `SuperconductorTest` uses the tighter enclosure to prove
that the actual formula value lies in the recorded measurement interval; source
verification of that record remains an independent obligation.

## References
* J. Bardeen, L. N. Cooper, J. R. Schrieffer, *Theory of Superconductivity*,
  Phys. Rev. 108, 1175 (1957).
* M. Tinkham, *Introduction to Superconductivity*, 2nd ed. (2004).
-/

import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.Complex.ExponentialBounds
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof

/-- The BCS universal gap-to-`T_c` ratio in closed form:
    `2Δ(0)/(k_B T_c) = 2π · e^{−γ_E}`, where `γ_E` is the Euler-Mascheroni
    constant. Numerically ≈ 3.52775. This defines the specified formula; the
    enclosure is proved below, while the microscopic physical derivation remains separate. -/
noncomputable def bcsGapRatio : ℝ :=
  2 * Real.pi * Real.exp (-Real.eulerMascheroniConstant)

/-- `bcsGapRatio · e^{γ} = 2π`: the defining algebraic relation, used to convert
    bounds on `e^{γ}` into bounds on the ratio. -/
theorem bcsGapRatio_mul_exp_eulerMascheroni :
    bcsGapRatio * Real.exp Real.eulerMascheroniConstant = 2 * Real.pi := by
  unfold bcsGapRatio
  rw [mul_assoc, ← Real.exp_add, neg_add_cancel, Real.exp_zero, mul_one]

/-- Lower bound `13/8 ≤ e^{γ}`: from `γ > 1/2` and the quadratic lower bound
    `e^{1/2} ≥ 1 + 1/2 + (1/2)²/2 = 13/8`. -/
theorem exp_eulerMascheroni_lower :
    (13 : ℝ) / 8 ≤ Real.exp Real.eulerMascheroniConstant := by
  have h1 : Real.exp (1 / 2) < Real.exp Real.eulerMascheroniConstant :=
    Real.exp_lt_exp.mpr Real.one_half_lt_eulerMascheroniConstant
  have h2 : (13 : ℝ) / 8 ≤ Real.exp (1 / 2) := by
    have hq := Real.quadratic_le_exp_of_nonneg (x := (1 / 2 : ℝ)) (by norm_num)
    nlinarith [hq]
  linarith

/-- Upper bound `e^{γ} < 2.7182818286`: from `γ < 2/3 < 1` and `e^1 < 2.7182818286`. -/
theorem exp_eulerMascheroni_upper :
    Real.exp Real.eulerMascheroniConstant < 2.7182818286 := by
  have h1 : Real.exp Real.eulerMascheroniConstant < Real.exp 1 :=
    Real.exp_lt_exp.mpr (by linarith [Real.eulerMascheroniConstant_lt_two_thirds])
  linarith [h1, Real.exp_one_lt_d9]

/-- **`e^{2/3} < 2`** — the sharpening the module docstring deferred (pass 21).
    Cube route: `(e^{2/3})³ = e² = (e¹)² < 2.7182818286² < 8 = 2³`, and the
    cube is strictly monotone on positives, so `e^{2/3} < 2`. -/
theorem exp_two_thirds_lt_two : Real.exp ((2 : ℝ) / 3) < 2 := by
  have hcube : Real.exp ((2 : ℝ) / 3) ^ 3 = Real.exp 2 := by
    rw [← Real.exp_nat_mul]; norm_num
  have hsq : Real.exp (2 : ℝ) = Real.exp 1 ^ 2 := by
    rw [← Real.exp_nat_mul]; norm_num
  have he2 : Real.exp (2 : ℝ) < 8 := by
    rw [hsq]
    nlinarith [Real.exp_one_lt_d9, Real.exp_pos 1]
  by_contra h
  push Not at h
  have ha : (0 : ℝ) < Real.exp ((2 : ℝ) / 3) := Real.exp_pos _
  have hsq' : (4 : ℝ) ≤ Real.exp ((2 : ℝ) / 3) ^ 2 := by nlinarith [h]
  have hcube' : (8 : ℝ) ≤ Real.exp ((2 : ℝ) / 3) ^ 3 := by nlinarith [h, hsq']
  rw [hcube] at hcube'
  linarith

/-- **Sharp upper bound `e^{γ} < 2`** (pass 21): from `γ < 2/3` and
    `exp_two_thirds_lt_two`. Tightens the band lower edge from `11/5` to `3`. -/
theorem exp_eulerMascheroni_upper_sharp :
    Real.exp Real.eulerMascheroniConstant < 2 := by
  have h1 : Real.exp Real.eulerMascheroniConstant < Real.exp ((2 : ℝ) / 3) :=
    Real.exp_lt_exp.mpr Real.eulerMascheroniConstant_lt_two_thirds
  linarith [exp_two_thirds_lt_two]

/-- The derived ratio is positive. -/
theorem bcsGapRatio_pos : 0 < bcsGapRatio := by
  unfold bcsGapRatio; positivity

/-- **The BCS universal ratio lies in the kernel-checked band
    `[3, 252/65] ≈ [3.00, 3.88]`.** This band contains the true value
    `2π·e^{−γ} ≈ 3.52775` and the experimental window `[3.50, 3.56]`. The
    lower edge was tightened from `11/5` to `3` in pass 21 via
    `exp_eulerMascheroni_upper_sharp` (`e^{γ} < 2`, so `b = 2π/e^{γ} > π > 3`)
    — tightening only, ratchet-legal. This original
    coarse theorem is retained for compatibility. The tighter theorem
    `bcsGapRatio_mem_precise_band` below uses higher harmonic truncations. -/
theorem bcsGapRatio_mem_band :
    bcsGapRatio ∈ Set.Icc ((3 : ℝ)) ((252 : ℝ) / 65) := by
  have key := bcsGapRatio_mul_exp_eulerMascheroni
  have hElb := exp_eulerMascheroni_lower
  have hEub := exp_eulerMascheroni_upper_sharp
  have hEpos : 0 < Real.exp Real.eulerMascheroniConstant := Real.exp_pos _
  have hbpos := bcsGapRatio_pos
  have hπlb : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hπub : Real.pi < 3.15 := Real.pi_lt_d2
  constructor
  · -- lower edge: e^{γ} < 2 and b·e^{γ} = 2π > 6 ⟹ b > 3
    nlinarith [key, mul_lt_mul_of_pos_left hEub hbpos, hπlb]
  · -- upper edge: e^{γ} ≥ 13/8 and b·e^{γ} = 2π < 6.3 ⟹ b < 252/65
    nlinarith [key, mul_le_mul_of_nonneg_left hElb hbpos.le, hπub]

/-! ### A numerical enclosure at experimental precision -/

set_option maxRecDepth 4096 in
/-- The harmonic sum at 255, bounded by rational arithmetic. The local recursion
    allowance lets `norm_num` expand the 255 finite reciprocal terms. -/
theorem bcs_harmonic_255_lower : (612043 : ℝ) / 100000 < (harmonic 255 : ℝ) := by
  norm_num [harmonic, Finset.sum_range_succ]

set_option maxRecDepth 4096 in
/-- The harmonic sum at 256, bounded by rational arithmetic. The local recursion
    allowance lets `norm_num` expand the 256 finite reciprocal terms. -/
theorem bcs_harmonic_256_upper : (harmonic 256 : ℝ) < (612435 : ℝ) / 100000 := by
  norm_num [harmonic, Finset.sum_range_succ]

/-- A higher-precision Euler-Mascheroni enclosure. The harmonic/log sandwiches at
    255 and 256 share `log 256 = 8 log 2`, with a certified decimal bound for log 2. -/
theorem bcs_eulerMascheroni_mem_interval :
    Real.eulerMascheroniConstant ∈ Set.Icc (5752 / 10000 : ℝ) (5792 / 10000) := by
  have hlo := Real.eulerMascheroniSeq_lt_eulerMascheroniConstant 255
  have hhi := Real.eulerMascheroniConstant_lt_eulerMascheroniSeq' 256
  have hlog : Real.log 256 = 8 * Real.log 2 := by
    have h := Real.log_pow (2 : ℝ) 8
    norm_num at h
    exact h
  norm_num only [Real.eulerMascheroniSeq, Real.eulerMascheroniSeq', Nat.cast_ofNat,
    OfNat.ofNat_ne_zero, if_false] at hlo hhi
  rw [hlog] at hlo hhi
  constructor
  · linarith [bcs_harmonic_255_lower, Real.log_two_lt_d9]
  · linarith [bcs_harmonic_256_upper, Real.log_two_gt_d9]

/-- Exponentiating the certified gamma enclosure using a finite Taylor sum and
    its analytic remainder gives bounds precise enough for the BCS measurement. -/
theorem bcs_exp_eulerMascheroni_mem_interval :
    Real.exp Real.eulerMascheroniConstant ∈ Set.Icc (17774 / 10000 : ℝ) (17847 / 10000) := by
  have hlo := Real.sum_le_exp_of_nonneg (x := (5752 / 10000 : ℝ)) (by norm_num) 7
  have hhi := Real.exp_bound' (x := (5792 / 10000 : ℝ)) (by norm_num) (by norm_num)
    (n := 8) (by norm_num)
  norm_num [Finset.sum_range_succ, Nat.factorial_succ] at hlo hhi
  have hg := bcs_eulerMascheroni_mem_interval
  have hmonoLo := Real.exp_le_exp.mpr hg.1
  have hmonoHi := Real.exp_le_exp.mpr hg.2
  constructor <;> linarith

/-- The closed-form weak-coupling BCS ratio lies in [3.52, 3.54]. This is an
    analytic enclosure of the specified formula; the microscopic gap equation
    and its weak-coupling limit are not derived in this module. -/
theorem bcsGapRatio_mem_precise_band :
    bcsGapRatio ∈ Set.Icc (352 / 100 : ℝ) (354 / 100) := by
  have hmul := bcsGapRatio_mul_exp_eulerMascheroni
  have he := bcs_exp_eulerMascheroni_mem_interval
  have hp := bcsGapRatio_pos
  constructor
  · nlinarith [Real.pi_gt_d6, mul_le_mul_of_nonneg_left he.2 hp.le]
  · nlinarith [Real.pi_lt_d6, mul_le_mul_of_nonneg_left he.1 hp.le]

assert_pure_kernel bcs_eulerMascheroni_mem_interval
assert_pure_kernel bcs_exp_eulerMascheroni_mem_interval
assert_pure_kernel bcsGapRatio_mem_precise_band

/-! ### Type checks -/

#check bcsGapRatio
#check bcsGapRatio_mul_exp_eulerMascheroni
#check bcsGapRatio_mem_band
#check bcsGapRatio_mem_precise_band

example : (352 / 100 : ℝ) ≤ 2 * Real.pi * Real.exp (-Real.eulerMascheroniConstant) :=
  bcsGapRatio_mem_precise_band.1

end PhysProof
