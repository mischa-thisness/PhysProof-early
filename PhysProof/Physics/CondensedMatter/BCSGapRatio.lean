/- @dashboard
id: bcs_gap_ratio
label: BCS Universal Gap Ratio (derived)
domain: condensed_matter
phase: 10
difficulty: easy
blockedBy:
blocks:
desc: First-principles derivation of the BCS universal gap-to-Tc ratio 2*Delta(0)/(k_B T_c) = 2*pi*e^{-gamma_E} from the Euler-Mascheroni constant, enclosed in a kernel-checked rational band.
relevance: The weak-coupling BCS ratio 3.528 = 2*pi*e^{-gamma_E} is one of the most successful parameter-free predictions in condensed-matter physics. Previously the validation node SuperconductorTest asserted 3.528 as a hand-entered literal; this module instead DEFINES the closed form bcsGapRatio := 2*pi*exp(-gamma_E) and proves it lies in a rational band derived from Mathlib's bounds on gamma_E, pi and exp. A witness-depth upgrade (docs/WITNESS-DEPTH.md): the theoretical bound is now a theorem, not an assertion. The band is wide because Mathlib only pins gamma_E to (1/2, 2/3); that looseness is honestly documented, not a proof defect.
ref: Bardeen-Cooper-Schrieffer (Phys. Rev. 108, 1175, 1957); Tinkham, Introduction to Superconductivity
url: https://en.wikipedia.org/wiki/BCS_theory
integrity: 100
findings: 0
contagion: 0
-/
/-
# The BCS universal gap ratio, derived

Weak-coupling BCS theory predicts a *parameter-free* universal ratio between the
zero-temperature energy gap `Δ(0)` and the critical temperature `T_c`:

    2 · Δ(0) / (k_B · T_c)  =  2π · e^{−γ_E}  ≈  3.52775

where `γ_E` is the Euler-Mascheroni constant. This file pins the closed form
`bcsGapRatio := 2π · e^{−γ_E}` as a Lean definition and *derives* a rational
enclosure of it, rather than asserting the number `3.528`.

## Precision note (honest)

Mathlib currently proves only the loose bound `1/2 < γ_E < 2/3`
(`Real.one_half_lt_eulerMascheroniConstant`,
`Real.eulerMascheroniConstant_lt_two_thirds`). Because `e^{−γ}` is decreasing in
`γ`, that ~0.167-wide window is the sole bottleneck and forces a wide provable
band, `[11/5, 252/65] ≈ [2.20, 3.88]`. The band genuinely *contains* the true
value `2π·e^{−γ} ≈ 3.52775` and the measured experimental window `[3.50, 3.56]`,
so the wiring into `SuperconductorTest` goes through — but it is not tight to two
decimals. A tighter band would require an in-house higher-precision γ enclosure
(a higher truncation of `harmonic n − log n`), which is deferred. π and e
contribute negligible error here; the loose lower edge comes from upper-bounding
`e^{γ}` by `e^1 < 2.7182818286` (the clean route that uses only confirmed Mathlib
lemmas; sharpening to `e^{2/3} < 2` would tighten the lower edge to 3).

## References
* J. Bardeen, L. N. Cooper, J. R. Schrieffer, *Theory of Superconductivity*,
  Phys. Rev. 108, 1175 (1957).
* M. Tinkham, *Introduction to Superconductivity*, 2nd ed. (2004).
-/

import Mathlib.NumberTheory.Harmonic.EulerMascheroni
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.Complex.ExponentialBounds

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof

/-- The BCS universal gap-to-`T_c` ratio in closed form:
    `2Δ(0)/(k_B T_c) = 2π · e^{−γ_E}`, where `γ_E` is the Euler-Mascheroni
    constant. Numerically ≈ 3.52775. This is a genuine *derivation* (a closed
    form built from `Real.eulerMascheroniConstant`), not a hand-entered number. -/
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

/-- The derived ratio is positive. -/
theorem bcsGapRatio_pos : 0 < bcsGapRatio := by
  unfold bcsGapRatio; positivity

/-- **The BCS universal ratio lies in the kernel-checked band
    `[11/5, 252/65] ≈ [2.20, 3.88]`.** This band contains the true value
    `2π·e^{−γ} ≈ 3.52775` and the experimental window `[3.50, 3.56]`. Its width
    is set by Mathlib's loose `γ ∈ (1/2, 2/3)`; see the module docstring. The
    derivation is genuine: `bcsGapRatio` is the closed form `2π·e^{−γ_E}`, and
    the band is proved from Mathlib's bounds on `γ_E`, `π`, and `exp`. -/
theorem bcsGapRatio_mem_band :
    bcsGapRatio ∈ Set.Icc ((11 : ℝ) / 5) ((252 : ℝ) / 65) := by
  have key := bcsGapRatio_mul_exp_eulerMascheroni
  have hElb := exp_eulerMascheroni_lower
  have hEub := exp_eulerMascheroni_upper
  have hEpos : 0 < Real.exp Real.eulerMascheroniConstant := Real.exp_pos _
  have hbpos := bcsGapRatio_pos
  have hπlb : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hπub : Real.pi < 3.15 := Real.pi_lt_d2
  constructor
  · -- lower edge: e^{γ} < 2.718… and b·e^{γ} = 2π > 6 ⟹ b > 11/5
    nlinarith [key, mul_lt_mul_of_pos_left hEub hbpos, hπlb]
  · -- upper edge: e^{γ} ≥ 13/8 and b·e^{γ} = 2π < 6.3 ⟹ b < 252/65
    nlinarith [key, mul_le_mul_of_nonneg_left hElb hbpos.le, hπub]

/-! ### Type checks -/

#check bcsGapRatio
#check bcsGapRatio_mul_exp_eulerMascheroni
#check bcsGapRatio_mem_band

end PhysProof
