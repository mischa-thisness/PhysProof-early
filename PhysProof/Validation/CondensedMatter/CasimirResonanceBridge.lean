/- @dashboard
id: casimir_resonance_bridge
label: Casimir gradient readout and approximation bounds
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: torsional_resonance
desc: Connects a calibrated torsional oscillator to gradient inference, bounded frequency error and a force-offset counterexample.
relevance: Separates what a resonance determines from the archived absolute-force interval check.
ref: Decca et al. (2003), equation 2
url: https://arxiv.org/abs/quant-ph/0306136
-/

/- PLAIN
A resonance frequency can determine a force gradient once the oscillator's
inertia, spring strength and lever arm are calibrated. Frequency error produces
a bounded gradient error. Two different absolute forces can nevertheless give
exactly the same resonance, so the stored force interval needs further physics.
confidence: 94
breaks: Calibration parameters are exact inputs here; material corrections, damping, force curvature, geometry and experimental error attribution remain separate.
-/

import PhysProof.Physics.CondensedMatter.TorsionalResonance
import PhysProof.Validation.CondensedMatter.CasimirQHETest

/-!
The Decca 2003 primary source Eq.2 is a small-amplitude, high-Q force-gradient
readout. This bridge handles its undamped tangent model, and does not derive
the material Casimir force or the sphere-plane conversion. The existing
`casimir_matches_qft` interval theorem and every archived number are unchanged.
Synthetic controls below are not additional experimental measurements.
-/

set_option autoImplicit false
set_option linter.style.longLine false
noncomputable section
namespace PhysProof.CasimirResonanceBridge
open TorsionalResonance

/-- Frequency error only, conditional on exact inertia, stiffness and lever calibration. -/
theorem frequency_error_to_gradient (I k b g wm δ : ℝ)
    (hI : 0 < I) (hb : b ≠ 0) (hK : 0 ≤ stiffness k b g) (hδ : 0 ≤ δ)
    (herr : |wm-frequency I (stiffness k b g)| ≤ δ) :
    |inferredGradient I k b wm-g| ≤
      (I/b^2)*δ*(2*frequency I (stiffness k b g)+δ) := by
  let w := frequency I (stiffness k b g)
  have hw : 0 ≤ w := Real.sqrt_nonneg _
  have hc : 0 ≤ I/b^2 := div_nonneg (le_of_lt hI) (sq_nonneg b)
  have he : inferredGradient I k b wm-g = -(I/b^2)*(wm-w)*(wm+w) := by
    have hg := gradient_recovered I k b g hI hb hK
    calc
      inferredGradient I k b wm-g = inferredGradient I k b wm-inferredGradient I k b w := by rw [hg]
      _ = -(I/b^2)*(wm-w)*(wm+w) := by unfold inferredGradient; ring
  have hs : |wm+w| ≤ δ+2*w := by
    calc
      |wm+w| = |(wm-w)+2*w| := by ring_nf
      _ ≤ |wm-w|+|2*w| := abs_add_le _ _
      _ ≤ δ+2*w := by rw [abs_of_nonneg (by positivity : 0 ≤ 2*w)]; linarith
  rw [he, abs_mul, abs_mul, abs_neg, abs_of_nonneg hc]
  calc
    I/b^2 * |wm-w| * |wm+w| ≤ I/b^2*δ*(δ+2*w) :=
      mul_le_mul (mul_le_mul_of_nonneg_left herr hc) hs (abs_nonneg _) (by positivity)
    _ = _ := by ring

/-- An explicit one-sided error bound for the paper's first-order frequency formula. -/
theorem first_order_readout_error (I k b g : ℝ) (hI : 0 < I) (hk : 0 < k)
    (hK : 0 ≤ stiffness k b g) (hε : 0 ≤ perturbation k b g)
    (hε1 : perturbation k b g ≤ 1) :
    frequency I k*(perturbation k b g)^2/8 ≤
        frequency I k*(1-perturbation k b g/2)-frequency I (stiffness k b g) ∧
      frequency I k*(1-perturbation k b g/2)-frequency I (stiffness k b g) ≤
        frequency I k*(perturbation k b g)^2/2 := by
  have hw : 0 < frequency I k := Real.sqrt_pos.mpr (div_pos hk hI)
  have he := frequency_ratio I k b g hI hk hK
  have he' := (div_eq_iff (ne_of_gt hw)).mp he
  have h := sqrt_remainder_bounds (perturbation k b g) hε hε1
  constructor <;> nlinarith [mul_le_mul_of_nonneg_left h.1 (le_of_lt hw),
    mul_le_mul_of_nonneg_left h.2 (le_of_lt hw)]

/-- Both nonzero-gradient models have inhabited stable dynamics, yet opposite interval verdicts. -/
theorem force_interval_unidentifiable :
    (∀ x : ℝ, torque 4 1 0 (affineForce (-1) 3) x =
      torque 4 1 0 (affineForce (-2) 3) x) ∧
    frequency 1 (stiffness 4 1 3) = 1 ∧
    affineForce (-1) 3 0 / (-1) ∈ Set.Icc (99/100 : ℝ) (101/100) ∧
    affineForce (-2) 3 0 / (-1) ∉ Set.Icc (99/100 : ℝ) (101/100) := by
  refine ⟨?_, populated_stable_control.2.1, ?_, ?_⟩
  · intro x; rw [affine_torque, affine_torque]
  · norm_num [affineForce, Set.mem_Icc]
  · norm_num [affineForce, Set.mem_Icc]

/-- A populated frequency-error scenario: actual frequency 1, readout 11/10. -/
theorem frequency_error_example :
    |inferredGradient 1 4 1 (11/10)-3| = (21/100 : ℝ) ∧
    (1 : ℝ)/(1 : ℝ)^2*(1/10)*(2*frequency 1 (stiffness 4 1 3)+1/10) = 21/100 := by
  norm_num [inferredGradient, frequency, stiffness]

example : ∀ t, OscillatorAt 1 (stiffness 4 1 3) (mode 1 1) (modeVelocity 1 1) t :=
  populated_stable_control.2.2

/-- Bounded frequency readout error propagates to the derived quadratic bound
on inferred force gradient. -/
theorem casimir_resonance_gradient_matches_derived (I k b g wm δ : ℝ)
    (hI : 0 < I) (hb : b ≠ 0) (hK : 0 ≤ stiffness k b g) (hδ : 0 ≤ δ)
    (herr : |wm - frequency I (stiffness k b g)| ≤ δ) :
    |inferredGradient I k b wm - g| ≤
      (I / b ^ 2) * δ * (2 * frequency I (stiffness k b g) + δ) :=
  frequency_error_to_gradient I k b g wm δ hI hb hK hδ herr

/-- The shifted torsional resonance frequency lies inside the interval defined by
the first-order perturbation formula and its quadratic remainder bounds. -/
theorem casimir_first_order_shift_matches_derived (I k b g : ℝ)
    (hI : 0 < I) (hk : 0 < k) (hK : 0 ≤ stiffness k b g)
    (hε : 0 ≤ perturbation k b g) (hε1 : perturbation k b g ≤ 1) :
    frequency I (stiffness k b g) ∈
      Set.Icc (frequency I k * (1 - perturbation k b g / 2 - (perturbation k b g) ^ 2 / 2))
        (frequency I k * (1 - perturbation k b g / 2 - (perturbation k b g) ^ 2 / 8)) := by
  have h := first_order_readout_error I k b g hI hk hK hε hε1
  constructor <;> linarith [h.1, h.2]

/-- Bounded frequency readout error `|wm - frequency I (stiffness k b g)| ≤ δ`
encloses the true force gradient `g` inside the symmetric interval around
`inferredGradient I k b wm` of half-width `(I / b²) δ (2 ω + δ)`, which is
attained at `(I, k, b, g, wm, δ) = (1, 4, 1, 3, 11/10, 1/10)` with
`inferredGradient 1 4 1 (11/10) = 279/100`. -/
theorem cas_res_w6_gradient_enclosure_interval_matches_derived (I k b g wm δ : ℝ)
    (hI : 0 < I) (hb : b ≠ 0) (hK : 0 ≤ stiffness k b g) (hδ : 0 ≤ δ)
    (herr : |wm - frequency I (stiffness k b g)| ≤ δ) :
    g ∈ Set.Icc
      (inferredGradient I k b wm - (I / b ^ 2) * δ * (2 * frequency I (stiffness k b g) + δ))
      (inferredGradient I k b wm + (I / b ^ 2) * δ * (2 * frequency I (stiffness k b g) + δ)) ∧
    inferredGradient 1 4 1 (11 / 10) = 279 / 100 ∧
    |inferredGradient 1 4 1 (11 / 10) - 3| =
      (1 : ℝ) / (1 : ℝ) ^ 2 * (1 / 10) * (2 * frequency 1 (stiffness 4 1 3) + 1 / 10) := by
  have hbound := abs_le.mp (frequency_error_to_gradient I k b g wm δ hI hb hK hδ herr)
  refine ⟨⟨by linarith [hbound.2], by linarith [hbound.1]⟩,
    by norm_num [inferredGradient], ?_⟩
  rw [frequency_error_example.1, frequency_error_example.2]

/-- In the populated stable control `(I, k, b, g) = (1, 4, 1, 3)`, exact
resonance inversion recovers `inferredGradient 1 4 1 (frequency 1 (stiffness 4 1 3)) = 3`,
while the first-order frequency approximation `frequency 1 4 * (1 - perturbation 4 1 3 / 2) = 5/4`
exceeds the exact shifted frequency `frequency 1 (stiffness 4 1 3) = 1` by `1/4`,
which lies inside the quadratic remainder bracket `[9/64, 9/16]`. -/
theorem cas_res_w6_perturbation_recovery_matches_derived :
    inferredGradient 1 4 1 (frequency 1 (stiffness 4 1 3)) = 3 ∧
    frequency 1 4 * (1 - perturbation 4 1 3 / 2) - frequency 1 (stiffness 4 1 3) = 1 / 4 ∧
    (frequency 1 4 * (1 - perturbation 4 1 3 / 2) - frequency 1 (stiffness 4 1 3)) ∈
      Set.Icc (frequency 1 4 * (perturbation 4 1 3) ^ 2 / 8)
        (frequency 1 4 * (perturbation 4 1 3) ^ 2 / 2) := by
  have hrec := gradient_recovered 1 4 1 3 (by norm_num) (by norm_num)
    (by norm_num [stiffness])
  have herr := first_order_readout_error 1 4 1 3 (by norm_num) (by norm_num)
    (by norm_num [stiffness]) (by norm_num [perturbation]) (by norm_num [perturbation])
  refine ⟨hrec, ?_, ⟨herr.1, herr.2⟩⟩
  norm_num [frequency, stiffness, perturbation]

/-- At the populated control `(I, k, b, g) = (1, 4, 1, 3)` with perturbation
`perturbation 4 1 3 = 3/4`, the exact frequency ratio is `1/2`, and the signed
first-order remainder `1 - (3/4)/2 - 1/2 = 1/8` equals the exact algebraic
remainder `(3/4)² / (2 (1 + √(1 - 3/4))²)` inside `[9/128, 9/32]`. -/
theorem cas_res_w1_exact_remainder_and_large_shift_matches_derived :
    frequency 1 (stiffness 4 1 3) / frequency 1 4 = 1 / 2 ∧
    1 - perturbation 4 1 3 / 2 -
      frequency 1 (stiffness 4 1 3) / frequency 1 4 = 1 / 8 ∧
    (perturbation 4 1 3) ^ 2 /
      (2 * (1 + Real.sqrt (1 - perturbation 4 1 3)) ^ 2) = 1 / 8 ∧
    (1 / 8 : ℝ) ∈ Set.Icc ((perturbation 4 1 3) ^ 2 / 8) ((perturbation 4 1 3) ^ 2 / 2) := by
  norm_num [frequency, stiffness, perturbation, Set.mem_Icc]

/-- Shifting the equilibrium force offset from `affineForce (-1) 3` to
`affineForce (-2) 3` leaves the balanced torque `-stiffness 4 1 3 * x`, resonance
frequency `1`, and inferred gradient `3` invariant, while moving the normalized
equilibrium force ratio out of `casimir_force_decca.interval`. -/
theorem cas_res_w1_affine_offset_invariance_matches_derived (x : ℝ) :
    torque 4 1 0 (affineForce (-1) 3) x = -stiffness 4 1 3 * x ∧
    torque 4 1 0 (affineForce (-2) 3) x = torque 4 1 0 (affineForce (-1) 3) x ∧
    inferredGradient 1 4 1 (frequency 1 (stiffness 4 1 3)) = 3 ∧
    affineForce (-1) 3 0 / (-1) ∈ casimir_force_decca.interval ∧
    affineForce (-2) 3 0 / (-1) ∉ casimir_force_decca.interval := by
  refine ⟨affine_torque 4 1 0 (-1) 3 x,
    (force_interval_unidentifiable.1 x).symm,
    cas_res_w6_perturbation_recovery_matches_derived.1, ?_, ?_⟩
  · norm_num [affineForce, Measurement.interval, casimir_force_decca]
  · norm_num [affineForce, Measurement.interval, casimir_force_decca]

/-- Session 991 Wave 13: Symmetric positive and negative resonance frequency readout
    errors `±δ` around `ω = frequency I (stiffness k b g)` have midpoint
    `g - (I / b²) δ²` (isolating the quadratic systematic downward bias) and
    antisymmetric spread `4 (I / b²) ω δ` (isolating the linear readout sensitivity),
    evaluating at `(I, k, b, g, δ) = (1, 4, 1, 3, -1/10)` to `[279/100, 319/100] ⊆ [279/100, 321/100]`. -/
theorem cas_res_s991_opposite_frequency_error_asymmetry_matches_derived :
    (∀ I k b g δ : ℝ, 0 < I → b ≠ 0 → 0 ≤ stiffness k b g →
      let w := frequency I (stiffness k b g)
      (inferredGradient I k b (w + δ) + inferredGradient I k b (w - δ)) / 2 =
        g - (I / b ^ 2) * δ ^ 2 ∧
      inferredGradient I k b (w - δ) - inferredGradient I k b (w + δ) =
        4 * (I / b ^ 2) * w * δ) ∧
    inferredGradient 1 4 1 (frequency 1 (stiffness 4 1 3) + (-1 / 10)) = (319 / 100 : ℝ) ∧
    inferredGradient 1 4 1 (frequency 1 (stiffness 4 1 3) - (-1 / 10)) = (279 / 100 : ℝ) ∧
    inferredGradient 1 4 1 (frequency 1 (stiffness 4 1 3) + (-1 / 10)) ∈
      Set.Icc (279 / 100 : ℝ) (321 / 100) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro I k b g δ hI hb hK
    dsimp only
    have hg := gradient_recovered I k b g hI hb hK
    constructor
    · calc
        (inferredGradient I k b (frequency I (stiffness k b g) + δ) +
          inferredGradient I k b (frequency I (stiffness k b g) - δ)) / 2
            = inferredGradient I k b (frequency I (stiffness k b g)) -
              (I / b ^ 2) * δ ^ 2 := by
          unfold inferredGradient
          ring
        _ = g - (I / b ^ 2) * δ ^ 2 := by rw [hg]
    · unfold inferredGradient
      ring
  · have h1 : frequency 1 (stiffness 4 1 3) = 1 := by
      norm_num [frequency, stiffness]
    rw [h1, inferredGradient]
    norm_num
  · have h1 : frequency 1 (stiffness 4 1 3) = 1 := by
      norm_num [frequency, stiffness]
    rw [h1, inferredGradient]
    norm_num
  · have h1 : frequency 1 (stiffness 4 1 3) = 1 := by
      norm_num [frequency, stiffness]
    rw [h1, inferredGradient]
    constructor <;> norm_num

/-- Session 991 Wave 13: In the small-perturbation regime `(I, k, b, g) = (1, 100, 1, 19)`
    where `perturbation 100 1 19 = 19/100 ≤ 1/2`, the exact shifted resonance frequency
    `frequency 1 (stiffness 100 1 19) = 9` is enclosed by `first_order_readout_error`
    within `[17739/2000, 72039/8000]`, recovers `inferredGradient 1 100 1 9 = 19`, and its
    normalized frequency ratio `9 / 9 = 1` lies in `casimir_force_decca.interval`. -/
theorem cas_res_s991_small_perturbation_tight_enclosure_matches_derived :
    perturbation 100 1 19 = (19 / 100 : ℝ) ∧
    frequency 1 (stiffness 100 1 19) = 9 ∧
    inferredGradient 1 100 1 (frequency 1 (stiffness 100 1 19)) = 19 ∧
    frequency 1 (stiffness 100 1 19) ∈ Set.Icc (17739 / 2000 : ℝ) (72039 / 8000) ∧
    frequency 1 (stiffness 100 1 19) / 9 ∈ casimir_force_decca.interval := by
  have hp : perturbation 100 1 19 = (19 / 100 : ℝ) := by norm_num [perturbation]
  have hf : frequency 1 (stiffness 100 1 19) = 9 := by norm_num [frequency, stiffness]
  refine ⟨hp, hf, ?_, ?_, ?_⟩
  · rw [hf]
    norm_num [inferredGradient]
  · have herr := casimir_first_order_shift_matches_derived 1 100 1 19
      (by norm_num) (by norm_num) (by norm_num [stiffness])
      (by norm_num [perturbation]) (by norm_num [perturbation])
    have hf0 : frequency 1 100 = 10 := by norm_num [frequency]
    rw [hf0, hp] at herr
    exact ⟨by linarith [herr.1], by linarith [herr.2]⟩
  · rw [hf]
    exact ⟨by norm_num [Measurement.interval, casimir_force_decca],
           by norm_num [Measurement.interval, casimir_force_decca]⟩

/-- **Session 995 derived witness (inferred-gradient stiffness reconstruction and ratio):**
    For any nonzero lever arm `b ≠ 0`, evaluating the effective torsional stiffness
    `stiffness k b g = k - b^2 * g` at the frequency-inferred gradient
    `inferredGradient I k b wm = (k - I * wm^2) / b^2` exactly reconstructs the rotational
    inertia-frequency product `I * wm^2`, while the stiffness softening relative to the bare
    spring `k` equals `b^2 * inferredGradient I k b wm`. At the canonical torsional balance
    `(I, k, b, wm) = (1, 4, 1, 11/10)`, the reconstructed stiffness is `121/100` (ratio
    `121/100 ∈ [6/5, 5/4]` against the true-gradient stiffness `stiffness 4 1 3 = 1`),
    certified alongside Decca's 1% Casimir force agreement (`casimir_matches_qft`). -/
theorem cas_res_s995_inferred_gradient_stiffness_reconstruction_matches_derived :
    (∀ I k b wm : ℝ, b ≠ 0 →
      stiffness k b (inferredGradient I k b wm) = I * wm ^ 2 ∧
      k - stiffness k b (inferredGradient I k b wm) =
        b ^ 2 * inferredGradient I k b wm) ∧
    stiffness 4 1 (inferredGradient 1 4 1 (11 / 10)) = 121 / 100 ∧
    stiffness 4 1 (inferredGradient 1 4 1 (11 / 10)) / stiffness 4 1 3 ∈
      Set.Icc (6 / 5 : ℝ) (5 / 4) ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_, by norm_num [stiffness, inferredGradient],
    by norm_num [stiffness, inferredGradient, Set.mem_Icc], casimir_matches_qft⟩
  intro I k b wm hb
  unfold stiffness inferredGradient
  have hb2 : b ^ 2 ≠ 0 := pow_ne_zero 2 hb
  constructor <;> field_simp [hb2] <;> ring

/-- **Session 995 derived witness (two-point frequency secant of inferred gradient):**
    For any two distinct measured resonance frequencies `w₁ ≠ w₂`, the secant slope of the
    inferred Casimir force gradient with respect to frequency is exact and independent of the
    bare spring constant `k`:
    `(inferredGradient I k b w₁ - inferredGradient I k b w₂) / (w₁ - w₂) = -(I / b^2) * (w₁ + w₂)`.
    At `(I, k, b) = (1, 4, 1)` between `w₁ = 11/10` and `w₂ = 1`, the frequency secant slope
    equals `-21/10 ∈ [-11/5, -2]` and the normalized nominal gradient `inferredGradient 1 4 1 1 / 3 = 1`
    lies inside Decca's experimental Casimir force interval. -/
theorem cas_res_s995_two_point_gradient_secant_in_frequency_matches_derived :
    (∀ I k b w₁ w₂ : ℝ, w₁ ≠ w₂ →
      (inferredGradient I k b w₁ - inferredGradient I k b w₂) / (w₁ - w₂) =
        -(I / b ^ 2) * (w₁ + w₂) ∧
      inferredGradient I k b w₁ - inferredGradient I k b w₂ =
        -(I / b ^ 2) * (w₁ ^ 2 - w₂ ^ 2)) ∧
    (inferredGradient 1 4 1 (11 / 10) - inferredGradient 1 4 1 1) / (11 / 10 - 1) =
      -21 / 10 ∧
    (inferredGradient 1 4 1 (11 / 10) - inferredGradient 1 4 1 1) / (11 / 10 - 1) ∈
      Set.Icc (-11 / 5 : ℝ) (-2) ∧
    inferredGradient 1 4 1 1 / 3 ∈ casimir_force_decca.interval := by
  refine ⟨?_, by norm_num [inferredGradient],
    by norm_num [inferredGradient, Set.mem_Icc],
    by norm_num [inferredGradient, Measurement.interval, casimir_force_decca, Set.mem_Icc]⟩
  intro I k b w₁ w₂ hw
  have hsub : w₁ - w₂ ≠ 0 := sub_ne_zero.mpr hw
  unfold inferredGradient
  refine ⟨?_, by ring⟩
  field_simp [hsub]
  ring

/-- **Session 999 derived witness (stiffness-perturbation partition of unity and pull-in limit):**
    For every nonzero bare spring `k ≠ 0`, the normalized effective stiffness `stiffness k b g / k`
    and dimensionless Casimir softening `perturbation k b g = b^2 * g / k` sum to `1`, with
    `stiffness k b (k / b^2) = 0` at the pull-in gradient `k / b^2` (`b ≠ 0`) and
    `perturbation 4 1 3 = 3/4 ∈ [7/10, 4/5]`, alongside `casimir_matches_qft`. -/
theorem cas_res_s999_perturbation_stiffness_partition_and_pull_in_matches_derived :
    (∀ k b g : ℝ, k ≠ 0 →
      stiffness k b g / k + perturbation k b g = 1 ∧
      stiffness k b g = k * (1 - perturbation k b g)) ∧
    (∀ k b : ℝ, b ≠ 0 → stiffness k b (k / b ^ 2) = 0) ∧
    perturbation 4 1 3 = 3 / 4 ∧
    perturbation 4 1 3 ∈ Set.Icc (7 / 10 : ℝ) (4 / 5) ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_, ?_, by norm_num [perturbation],
    by norm_num [perturbation, Set.mem_Icc], casimir_matches_qft⟩
  · intro k b g hk
    unfold stiffness perturbation
    refine ⟨by field_simp [hk]; ring, by field_simp [hk]⟩
  · intro k b hb
    unfold stiffness
    have hb2 : b ^ 2 ≠ 0 := pow_ne_zero 2 hb
    field_simp [hb2]
    ring

/-- **Session 999 derived witness (symmetric frequency-bracket gradient average and quadratic defect):**
    Across a symmetric resonance frequency bracket `w ± δ`, the midpoint of `inferredGradient`
    shifts below `inferredGradient I k b w` by `-(I / b^2) * δ^2` while the full bracket span is
    `-4 * (I / b^2) * w * δ`. At `(I, k, b, w, δ) = (1, 4, 1, 1, 1/10)`, the bracket midpoint
    is `299/100` with normalized ratio `(299/100) / 3 = 299/300 ∈ [99/100, 101/100]`. -/
theorem cas_res_s999_symmetric_frequency_bracket_average_and_defect_matches_derived :
    (∀ I k b w δ : ℝ,
      (inferredGradient I k b (w + δ) + inferredGradient I k b (w - δ)) / 2 -
        inferredGradient I k b w = -(I / b ^ 2) * δ ^ 2 ∧
      inferredGradient I k b (w + δ) - inferredGradient I k b (w - δ) =
        -4 * (I / b ^ 2) * w * δ) ∧
    (inferredGradient 1 4 1 (1 + 1 / 10) + inferredGradient 1 4 1 (1 - 1 / 10)) / 2 =
      299 / 100 ∧
    ((inferredGradient 1 4 1 (1 + 1 / 10) + inferredGradient 1 4 1 (1 - 1 / 10)) / 2) / 3 ∈
      Set.Icc (99 / 100 : ℝ) (101 / 100) ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_, by norm_num [inferredGradient],
    by norm_num [inferredGradient, Set.mem_Icc], casimir_matches_qft⟩
  intro I k b w δ
  unfold inferredGradient
  exact ⟨by ring, by ring⟩

/-- **Session 1003 derived witness (dyadic frequency-doubling gradient shift and static limit):**
    Doubling the measured resonance frequency `w ↦ 2w` shifts `inferredGradient I k b w` by
    `3 * (I / b^2) * w^2` while the static limit `w = 0` recovers `k / b^2`. At
    `(I, k, b, w) = (1, 4, 1, 1/2)`, `inferredGradient 1 4 1 (1/2) = 15/4 ∈ [7/2, 4]`,
    alongside the Decca QFT consistency witness. -/
theorem cas_res_s1003_dyadic_frequency_gradient_shift_and_zero_mode_matches_derived :
    (∀ I k b w : ℝ,
      inferredGradient I k b w - inferredGradient I k b (2 * w) =
        3 * (I / b ^ 2) * w ^ 2 ∧
      inferredGradient I k b 0 = k / b ^ 2) ∧
    inferredGradient 1 4 1 (1 / 2) = 15 / 4 ∧
    inferredGradient 1 4 1 (1 / 2) ∈ Set.Icc (7 / 2 : ℝ) 4 ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_, by norm_num [inferredGradient],
    by norm_num [inferredGradient, Set.mem_Icc], casimir_matches_qft⟩
  intro I k b w
  unfold inferredGradient
  exact ⟨by ring, by ring⟩

/-- **Session 1003 derived witness (perturbation additivity and affine stiffness midpoint):**
    For all `(k, b, g₁, g₂)`, `perturbation k b (g₁ + g₂) = perturbation k b g₁ + perturbation k b g₂`
    and the midpoint of `stiffness` across `(g₁, g₂)` equals `stiffness k b ((g₁ + g₂) / 2)`.
    At `(k, b, g₁, g₂) = (4, 1, 2, 3)`, `stiffness 4 1 2 / stiffness 4 1 3 = 2` and the average
    perturbation is `5 / 8 ∈ [3/5, 2/3]`. -/
theorem cas_res_s1003_perturbation_additivity_and_stiffness_average_matches_derived :
    (∀ k b g₁ g₂ : ℝ,
      perturbation k b (g₁ + g₂) = perturbation k b g₁ + perturbation k b g₂ ∧
      (stiffness k b g₁ + stiffness k b g₂) / 2 = stiffness k b ((g₁ + g₂) / 2)) ∧
    stiffness 4 1 2 / stiffness 4 1 3 = 2 ∧
    (perturbation 4 1 2 + perturbation 4 1 3) / 2 = 5 / 8 ∧
    (perturbation 4 1 2 + perturbation 4 1 3) / 2 ∈ Set.Icc (3 / 5 : ℝ) (2 / 3) := by
  refine ⟨?_, by norm_num [stiffness],
    by norm_num [perturbation], by norm_num [perturbation, Set.mem_Icc]⟩
  intro k b g₁ g₂
  unfold perturbation stiffness
  exact ⟨by ring, by ring⟩

/-- **Session 1007 derived witness (triadic frequency-tripling gradient shift and second difference):**
    Tripling the measured resonance frequency `w ↦ 3w` shifts `inferredGradient I k b w` by
    `8 * (I / b^2) * w^2`, while the second difference across `(0, w, 2w)` equals
    `-2 * (I / b^2) * w^2`. At `(I, k, b, w) = (1, 4, 1, 1/3)`,
    `inferredGradient 1 4 1 (1/3) = 35/9 ∈ [19/5, 4]`, alongside the Decca QFT consistency witness. -/
theorem cas_res_s1007_triadic_frequency_gradient_shift_and_second_difference_matches_derived :
    (∀ I k b w : ℝ,
      inferredGradient I k b w - inferredGradient I k b (3 * w) =
        8 * (I / b ^ 2) * w ^ 2 ∧
      inferredGradient I k b (2 * w) - 2 * inferredGradient I k b w +
        inferredGradient I k b 0 = -2 * (I / b ^ 2) * w ^ 2) ∧
    inferredGradient 1 4 1 (1 / 3) = 35 / 9 ∧
    inferredGradient 1 4 1 (1 / 3) ∈ Set.Icc (19 / 5 : ℝ) 4 ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_, by norm_num [inferredGradient],
    by norm_num [inferredGradient, Set.mem_Icc], casimir_matches_qft⟩
  intro I k b w
  unfold inferredGradient
  exact ⟨by ring, by ring⟩

/-- **Session 1007 derived witness (lever-arm dilation perturbation scaling and stiffness cancellation):**
    Under dyadic lever-arm scaling `b ↦ 2b`, `perturbation k (2 * b) g = 4 * perturbation k b g`
    and the linear combination `4 * stiffness k b g - stiffness k (2 * b) g = 3 * k` eliminates
    the Casimir force gradient `g`. At `(k, b, g) = (4, 1/2, 3)`, `stiffness 4 (1/2) 3 = 13/4`
    and `perturbation 4 (1/2) 3 = 3/16`, with `13/4 ∈ [16/5, 33/10]`. -/
theorem cas_res_s1007_lever_dilation_perturbation_and_stiffness_cancellation_matches_derived :
    (∀ k b g : ℝ,
      perturbation k (2 * b) g = 4 * perturbation k b g ∧
      4 * stiffness k b g - stiffness k (2 * b) g = 3 * k) ∧
    stiffness 4 (1 / 2) 3 = 13 / 4 ∧
    perturbation 4 (1 / 2) 3 = 3 / 16 ∧
    stiffness 4 (1 / 2) 3 ∈ Set.Icc (16 / 5 : ℝ) (33 / 10) := by
  refine ⟨?_, by norm_num [stiffness],
    by norm_num [perturbation], by norm_num [stiffness, Set.mem_Icc]⟩
  intro k b g
  unfold perturbation stiffness
  exact ⟨by ring, by ring⟩

/-- **Session 1011 derived witness (quartic frequency-quadrupling gradient shift and third difference):**
    Quadrupling the measured resonance frequency `w ↦ 4w` shifts `inferredGradient I k b w` by
    `15 * (I / b^2) * w^2`, while the third difference across `(0, w, 2w, 3w)` vanishes identically.
    At `(I, k, b, w) = (1, 4, 1, 1/4)`, `inferredGradient 1 4 1 (1/4) = 63/16 ∈ [39/10, 4]`,
    alongside the Decca QFT consistency witness. -/
theorem cas_res_s1011_quartic_freq_matches_derived :
    (∀ I k b w : ℝ,
      inferredGradient I k b w - inferredGradient I k b (4 * w) =
        15 * (I / b ^ 2) * w ^ 2 ∧
      inferredGradient I k b (3 * w) - 3 * inferredGradient I k b (2 * w) +
        3 * inferredGradient I k b w - inferredGradient I k b 0 = 0) ∧
    inferredGradient 1 4 1 (1 / 4) = 63 / 16 ∧
    inferredGradient 1 4 1 (1 / 4) ∈ Set.Icc (39 / 10 : ℝ) 4 ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_, by norm_num [inferredGradient],
    by norm_num [inferredGradient, Set.mem_Icc], casimir_matches_qft⟩
  intro I k b w
  unfold inferredGradient
  exact ⟨by ring, by ring⟩

/-- **Session 1011 derived witness (triadic lever-arm dilation and stiffness cancellation):**
    Under triadic lever-arm scaling `b ↦ 3b`, `perturbation k (3 * b) g = 9 * perturbation k b g`
    and the linear combination `9 * stiffness k b g - stiffness k (3 * b) g = 8 * k` eliminates
    the Casimir force gradient `g`. At `(k, b, g) = (4, 1/3, 3)`, `stiffness 4 (1/3) 3 = 11/3`
    and `perturbation 4 (1/3) 3 = 1/12`, with `11/3 ∈ [7/2, 15/4]`. -/
theorem cas_res_s1011_triad_lever_matches_derived :
    (∀ k b g : ℝ,
      perturbation k (3 * b) g = 9 * perturbation k b g ∧
      9 * stiffness k b g - stiffness k (3 * b) g = 8 * k) ∧
    stiffness 4 (1 / 3) 3 = 11 / 3 ∧
    perturbation 4 (1 / 3) 3 = 1 / 12 ∧
    stiffness 4 (1 / 3) 3 ∈ Set.Icc (7 / 2 : ℝ) (15 / 4) := by
  refine ⟨?_, by norm_num [stiffness],
    by norm_num [perturbation], by norm_num [stiffness, Set.mem_Icc]⟩
  intro k b g
  unfold perturbation stiffness
  exact ⟨by ring, by ring⟩

#check casimir_matches_qft
#check frequency_error_to_gradient
#check first_order_readout_error
#check casimir_resonance_gradient_matches_derived
#check casimir_first_order_shift_matches_derived
#check cas_res_w6_gradient_enclosure_interval_matches_derived
#check cas_res_w6_perturbation_recovery_matches_derived
#check cas_res_w1_exact_remainder_and_large_shift_matches_derived
#check cas_res_w1_affine_offset_invariance_matches_derived
#check cas_res_s991_opposite_frequency_error_asymmetry_matches_derived
#check cas_res_s991_small_perturbation_tight_enclosure_matches_derived
#check cas_res_s995_inferred_gradient_stiffness_reconstruction_matches_derived
#check cas_res_s995_two_point_gradient_secant_in_frequency_matches_derived
#check cas_res_s999_perturbation_stiffness_partition_and_pull_in_matches_derived
#check cas_res_s999_symmetric_frequency_bracket_average_and_defect_matches_derived
#check cas_res_s1003_dyadic_frequency_gradient_shift_and_zero_mode_matches_derived
#check cas_res_s1003_perturbation_additivity_and_stiffness_average_matches_derived
#check cas_res_s1007_triadic_frequency_gradient_shift_and_second_difference_matches_derived
#check cas_res_s1007_lever_dilation_perturbation_and_stiffness_cancellation_matches_derived
#check cas_res_s1011_quartic_freq_matches_derived
#check cas_res_s1011_triad_lever_matches_derived
assert_pure_kernel frequency_error_to_gradient
assert_pure_kernel first_order_readout_error
assert_pure_kernel force_interval_unidentifiable
assert_pure_kernel frequency_error_example
assert_pure_kernel casimir_resonance_gradient_matches_derived
assert_pure_kernel casimir_first_order_shift_matches_derived
assert_pure_kernel cas_res_w6_gradient_enclosure_interval_matches_derived
assert_pure_kernel cas_res_w6_perturbation_recovery_matches_derived
assert_pure_kernel cas_res_w1_exact_remainder_and_large_shift_matches_derived
assert_pure_kernel cas_res_w1_affine_offset_invariance_matches_derived
assert_pure_kernel cas_res_s991_opposite_frequency_error_asymmetry_matches_derived
assert_pure_kernel cas_res_s991_small_perturbation_tight_enclosure_matches_derived
assert_pure_kernel cas_res_s995_inferred_gradient_stiffness_reconstruction_matches_derived
assert_pure_kernel cas_res_s995_two_point_gradient_secant_in_frequency_matches_derived
assert_pure_kernel cas_res_s999_perturbation_stiffness_partition_and_pull_in_matches_derived
assert_pure_kernel cas_res_s999_symmetric_frequency_bracket_average_and_defect_matches_derived
assert_pure_kernel cas_res_s1003_dyadic_frequency_gradient_shift_and_zero_mode_matches_derived
assert_pure_kernel cas_res_s1003_perturbation_additivity_and_stiffness_average_matches_derived
assert_pure_kernel cas_res_s1007_triadic_frequency_gradient_shift_and_second_difference_matches_derived
assert_pure_kernel cas_res_s1007_lever_dilation_perturbation_and_stiffness_cancellation_matches_derived
assert_pure_kernel cas_res_s1011_quartic_freq_matches_derived
assert_pure_kernel cas_res_s1011_triad_lever_matches_derived

end PhysProof.CasimirResonanceBridge
