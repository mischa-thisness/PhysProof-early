/- @dashboard
id: casimir_finite_motion_bridge
label: Finite-motion gradient enclosure
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: torsional_finite_motion
desc: Bounds a torque-derived gradient using excursion amplitude and force curvature.
relevance: The secant estimate differs from tangent resonance and nonlinear frequency inference.
ref: Decca et al. (2003), geometry and equation 2
url: https://arxiv.org/html/quant-ph/0306136v2
-/

/- PLAIN
A larger excursion samples more of the force curve. The gradient inferred
from torque can therefore differ from the slope at the balance point. A bound
on curvature and motion gives an explicit interval for that slope.
confidence: 95
breaks: Needs curvature, calibrated torque and lever; not a resonance estimator or error bar.
-/

import PhysProof.Physics.CondensedMatter.TorsionalFiniteMotion

/-!
This bridge adds a deterministic finite-displacement observable. It does not
replace the predecessor's tangent oscillator or attach a finite-amplitude
correction to its frequency. Decca et al., quant-ph/0306136v2, Eq.2 and the
following paragraph use a high-Q, small-amplitude frequency approximation;
connecting a nonlinear periodic orbit or fitted resonance to the present
secant would require another derivation. The linear separation geometry is
also retained as a model assumption. There are no new experimental numbers,
measurement rows, confidence levels, material laws or PFA assertions.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.CasimirFiniteMotionBridge
open TorsionalFiniteMotion TorsionalResonance

/-- A supplied amplitude ceiling bounds the pointwise secant error. -/
theorem amplitude_gradient_bound (F : ℝ → ℝ) (k b z x A C : ℝ)
    (hF : ContDiff ℝ 2 F) (hC : CurvatureBound F z (-b * x) C)
    (hb : 0 < b) (hx : x ≠ 0) (hA : |x| ≤ A) :
    |secantGradient F k b z x-deriv F z| ≤ C * b * A / 2 := by
  calc
    _ ≤ C*|b*x|/2 := secant_gradient_error_bound F k b z x C hF hC (ne_of_gt hb) hx
    _ = C*b*|x|/2 := by rw [abs_mul, abs_of_pos hb]; ring
    _ ≤ _ := div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hA (mul_nonneg hC.1 hb.le)) (by norm_num)

/-- The enclosure is centered on the actual torque-derived observable. -/
theorem tangent_gradient_interval (F : ℝ → ℝ) (k b z x A C : ℝ)
    (hF : ContDiff ℝ 2 F) (hC : CurvatureBound F z (-b * x) C)
    (hb : 0 < b) (hx : x ≠ 0) (hA : |x| ≤ A) :
    deriv F z ∈ Set.Icc (secantGradient F k b z x-C * b * A / 2)
      (secantGradient F k b z x+C * b * A / 2) := by
  have he := abs_le.mp (amplitude_gradient_bound F k b z x A C hF hC hb hx hA)
  constructor <;> linarith

/-- A positive lower endpoint certifies a positive tangent force gradient. -/
theorem positive_gradient_of_margin (F : ℝ → ℝ) (k b z x A C : ℝ)
    (hF : ContDiff ℝ 2 F) (hC : CurvatureBound F z (-b * x) C)
    (hb : 0 < b) (hx : x ≠ 0) (hA : |x| ≤ A)
    (hm : C * b * A / 2 < secantGradient F k b z x) : 0 < deriv F z := by
  have he := (tangent_gradient_interval F k b z x A C hF hC hb hx hA).1
  linarith

/-- Nonzero curvature and motion inhabit the bound and attain its error. Synthetic units. -/
theorem finite_motion_populated :
    ContDiff ℝ 2 (quadraticForce 0 1 2 0) ∧
    CurvatureBound (quadraticForce 0 1 2 0) 0 (-1/10) 2 ∧
    stiffness 4 1 1 = 3 ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) (1/10) = -31/100 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1/10) = 9/10 ∧
    |secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1/10)-1| = 1/10 := by
  refine ⟨quadratic_regularity _ _ _ _, ?_, ?_, ?_, ?_, ?_⟩
  · simpa using quadratic_curvature_bound 0 1 2 0 (-1/10)
  · norm_num [stiffness]
  · norm_num [torque, quadraticForce]
  · norm_num [secantGradient, torque, quadraticForce]
  · norm_num [secantGradient, torque, quadraticForce]

/-- Opposite excursions have opposite gradient bias for this nonlinear force. -/
theorem opposite_excursion_control :
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1/10) = 9/10 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1/10) = 11/10 ∧
    symmetricGradient (quadraticForce 0 1 2 0) 0 (1/10) = 1 := by
  norm_num [secantGradient, torque, symmetricGradient, quadraticForce]

/-- Lean's total division returns zero at zero amplitude: it is not a slope measurement. -/
theorem zero_amplitude_control :
    torque 4 1 0 (quadraticForce 0 1 2 0) 0 = 0 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 0 = 0 ∧
    deriv (quadraticForce 0 1 2 0) 0 = 1 := by
  refine ⟨by norm_num [torque], by norm_num [secantGradient, torque], ?_⟩
  simpa using (quadratic_force_derivative 0 1 2 0 0).deriv

/-- A zero lever erases the force contribution even with nonzero displacement. -/
theorem zero_lever_control :
    torque 4 0 0 (quadraticForce 0 1 2 0) 1 = -4 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 0 0 1 = 0 := by
  norm_num [torque, secantGradient]

/-- The Taylor-remainder secant enclosure from TorsionalFiniteMotion bounds the
equilibrium force gradient within the amplitude-curvature interval. -/
theorem casimir_secant_enclosure_matches_derived (F : ℝ → ℝ) (k b z x A C : ℝ)
    (hF : ContDiff ℝ 2 F) (hC : CurvatureBound F z (-b * x) C)
    (hb : 0 < b) (hx : x ≠ 0) (hA : |x| ≤ A) :
    deriv F z ∈ Set.Icc (secantGradient F k b z x - C * b * A / 2)
      (secantGradient F k b z x + C * b * A / 2) :=
  tangent_gradient_interval F k b z x A C hF hC hb hx hA

/-- The symmetric two-sided gradient cancels the quadratic force curvature error,
while the one-sided secant attains its derived bound. -/
theorem casimir_symmetric_gradient_matches_derived :
    symmetricGradient (quadraticForce 0 1 2 0) 0 (1/10) = deriv (quadraticForce 0 1 2 0) 0 ∧
    |secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1/10) -
      deriv (quadraticForce 0 1 2 0) 0| = 1 / 10 := by
  rw [zero_amplitude_control.2.2]
  exact ⟨opposite_excursion_control.2.2, finite_motion_populated.2.2.2.2.2⟩

/-- For any quadratic force `quadraticForce F0 g q z`, nonzero lever `b ≠ 0`,
and nonzero angular excursion `x ≠ 0`, averaging the opposite one-sided secant
gradients cancels the linear curvature bias `-q b x / 2` and matches both the
equilibrium derivative `deriv (quadraticForce F0 g q z) z = g` and
`symmetricGradient (quadraticForce F0 g q z) z (b * x)`. -/
theorem cas_fin_w6_quadratic_secant_midpoint_matches_derived
    (F0 g q z k b x : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    (secantGradient (quadraticForce F0 g q z) k b z x +
      secantGradient (quadraticForce F0 g q z) k b z (-x)) / 2 =
      deriv (quadraticForce F0 g q z) z ∧
    symmetricGradient (quadraticForce F0 g q z) z (b * x) =
      deriv (quadraticForce F0 g q z) z ∧
    secantGradient (quadraticForce F0 g q z) k b z x -
      deriv (quadraticForce F0 g q z) z = -q * b * x / 2 := by
  have hd : deriv (quadraticForce F0 g q z) z = g := by
    simpa using (quadratic_force_derivative F0 g q z z).deriv
  have hs1 := quadratic_secant F0 g q z k b x hb hx
  have hs2 := quadratic_secant F0 g q z k b (-x) hb (neg_ne_zero.mpr hx)
  have hsym := quadratic_symmetric F0 g q z (b * x) (mul_ne_zero hb hx)
  rw [hd, hs1, hs2, hsym]
  refine ⟨by ring, rfl, by ring⟩

/-- On the populated quadratic control `(F, k, b, z, x, A, C) =
(quadraticForce 0 1 2 0, 4, 1, 0, 1/10, 1/10, 2)`, the secant gradient `9/10`
exceeds the half-width error budget `2 * 1 * (1/10) / 2 = 1/10`, certifying
`0 < deriv (quadraticForce 0 1 2 0) 0` and enclosing `deriv (quadraticForce 0 1 2 0) 0 = 1`
at the upper edge of `[4/5, 1]`. -/
theorem cas_fin_w6_populated_margin_enclosure_matches_derived :
    deriv (quadraticForce 0 1 2 0) 0 ∈
      Set.Icc (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) - 2 * 1 * (1 / 10) / 2)
        (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) + 2 * 1 * (1 / 10) / 2) ∧
    (2 : ℝ) * 1 * (1 / 10) / 2 < secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) ∧
    0 < deriv (quadraticForce 0 1 2 0) 0 := by
  have hcurv : CurvatureBound (quadraticForce 0 1 2 0) 0 (-1 * (1 / 10)) 2 := by
    simpa using quadratic_curvature_bound 0 1 2 0 (-1 * (1 / 10))
  have hint := tangent_gradient_interval (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) (1 / 10) 2
    finite_motion_populated.1 hcurv
    (by norm_num) (by norm_num) (by norm_num)
  have hmarg : (2 : ℝ) * 1 * (1 / 10) / 2 <
      secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) := by
    rw [finite_motion_populated.2.2.2.2.1]; norm_num
  have hpos := positive_gradient_of_margin (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) (1 / 10) 2
    finite_motion_populated.1 hcurv
    (by norm_num) (by norm_num) (by norm_num) hmarg
  exact ⟨hint, hmarg, hpos⟩

/-- For `quadraticForce 0 1 2 0`, the force remainder at `-x` is `x²`, the
balanced torque remainder relative to the tangent spring is `-x²` (attaining
magnitude `1/100` at `x = 1/10`), and the opposite one-sided secant gradients at
`±1/10` differ by `1/5`. -/
theorem cas_fin_w1_torque_and_force_remainder_sharpness_matches_derived (x : ℝ) :
    forceRemainder (quadraticForce 0 1 2 0) 0 (-x) = x ^ 2 ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) x +
      stiffness 4 1 (deriv (quadraticForce 0 1 2 0) 0) * x = -x ^ 2 ∧
    |torque 4 1 0 (quadraticForce 0 1 2 0) (1 / 10) +
      stiffness 4 1 (deriv (quadraticForce 0 1 2 0) 0) * (1 / 10)| = 1 / 100 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1 / 10) -
      secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) = 1 / 5 := by
  rw [zero_amplitude_control.2.2]
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [quadratic_remainder]; ring
  · unfold torque stiffness quadraticForce; ring
  · norm_num [torque, stiffness, quadraticForce]
  · norm_num [secantGradient, torque, quadraticForce]

/-- At the negative excursion `x = -1/10`, the secant gradient `11/10` encloses
`deriv (quadraticForce 0 1 2 0) 0 = 1` at the lower endpoint of `[1, 6/5]`, dual
to the positive-excursion upper endpoint of `[4/5, 1]`. -/
theorem cas_fin_w1_negative_excursion_enclosure_matches_derived :
    deriv (quadraticForce 0 1 2 0) 0 ∈
      Set.Icc (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1 / 10) - 2 * 1 * (1 / 10) / 2)
        (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1 / 10) + 2 * 1 * (1 / 10) / 2) ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1 / 10) - 2 * 1 * (1 / 10) / 2 =
      deriv (quadraticForce 0 1 2 0) 0 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) + 2 * 1 * (1 / 10) / 2 =
      deriv (quadraticForce 0 1 2 0) 0 := by
  rw [zero_amplitude_control.2.2, opposite_excursion_control.1, opposite_excursion_control.2.1]
  norm_num [Set.mem_Icc]

/-- For any quadratic force `quadraticForce F0 g q z`, nonzero lever `b ≠ 0`,
and nonzero angular excursion `x ≠ 0`, the normalized difference between the
opposite one-sided secant gradients `(secant(-x) - secant(x)) / (b x)` recovers
the exact second derivative `deriv (deriv (quadraticForce F0 g q z)) z = q`,
evaluating to `2` on the populated control with `secantGradient = 9/10 ∈ [4/5, 1]`. -/
theorem cas_fin_s991_secant_difference_recovers_curvature_matches_derived
    (F0 g q z k b x : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    (secantGradient (quadraticForce F0 g q z) k b z (-x) -
      secantGradient (quadraticForce F0 g q z) k b z x) / (b * x) =
      deriv (deriv (quadraticForce F0 g q z)) z ∧
    deriv (deriv (quadraticForce 0 1 2 0)) 0 = 2 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) ∈
      Set.Icc (4 / 5 : ℝ) 1 := by
  have hs1 := quadratic_secant F0 g q z k b x hb hx
  have hs2 := quadratic_secant F0 g q z k b (-x) hb (neg_ne_zero.mpr hx)
  have hcurv := quadratic_curvature F0 g q z z
  have hbx : b * x ≠ 0 := mul_ne_zero hb hx
  refine ⟨?_, quadratic_curvature 0 1 2 0 0, ?_⟩
  · rw [hs1, hs2, hcurv]
    field_simp [hbx]
    ring
  · rw [finite_motion_populated.2.2.2.2.1]
    norm_num [Set.mem_Icc]

/-- For any quadratic force `quadraticForce F0 g q z`, the sum of balanced torques
at opposite excursions `±x` isolates the cubic-lever curvature bias `-q b³ x²`
while their antisymmetric half-difference recovers the exact tangent restoring
torque `stiffness k b g * x`, taking values `-1/50` and `3/10` at `x = 1/10`
with `torque 4 1 0 (quadraticForce 0 1 2 0) (1/10) = -31/100 ∈ [-1/3, -3/10]`. -/
theorem cas_fin_s991_lever_scaling_and_symmetric_torque_cancellation_matches_derived
    (F0 g q z k b x : ℝ) :
    torque k b z (quadraticForce F0 g q z) x +
      torque k b z (quadraticForce F0 g q z) (-x) = -q * b ^ 3 * x ^ 2 ∧
    (torque k b z (quadraticForce F0 g q z) (-x) -
      torque k b z (quadraticForce F0 g q z) x) / 2 =
      stiffness k b g * x ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) (1 / 10) +
      torque 4 1 0 (quadraticForce 0 1 2 0) (-1 / 10) = -1 / 50 ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) (1 / 10) ∈
      Set.Icc (-1 / 3 : ℝ) (-3 / 10) := by
  refine ⟨?_, ?_,
    by norm_num [torque, quadraticForce],
    by norm_num [torque, quadraticForce, Set.mem_Icc]⟩
  · unfold torque quadraticForce
    ring
  · unfold torque stiffness quadraticForce
    ring

/-- **Session 995 derived witness (Richardson two-excursion secant extrapolation):**
    Because the finite-motion secant gradient of `quadraticForce F0 g q z` has a bias linear
    in the excursion `x` (`secantGradient = g - q * b * x / 2`), the Richardson combination
    `2 * secantGradient ... x - secantGradient ... (2 * x)` eliminates the curvature bias
    `q` for any single-sign excursion pair `(x, 2 * x)` and recovers the exact local derivative
    `deriv (quadraticForce F0 g q z) z = g`. At `(F0, g, q, z, k, b) = (0, 1, 2, 0, 4, 1)`
    with `x = 1/10`, the doubled-excursion secant `secantGradient ... (1/5) = 4/5 ∈ [3/4, 9/10]`
    combines with `secantGradient ... (1/10) = 9/10` to recover `g = 1`. -/
theorem cas_fin_s995_richardson_secant_extrapolation_matches_derived
    (F0 g q z k b x : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    2 * secantGradient (quadraticForce F0 g q z) k b z x -
      secantGradient (quadraticForce F0 g q z) k b z (2 * x) =
      deriv (quadraticForce F0 g q z) z ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 5) = 4 / 5 ∧
    2 * secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) -
      secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 5) = 1 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 5) ∈
      Set.Icc (3 / 4 : ℝ) (9 / 10) := by
  have hd : deriv (quadraticForce F0 g q z) z = g := by
    simpa using (quadratic_force_derivative F0 g q z z).deriv
  have hs1 := quadratic_secant F0 g q z k b x hb hx
  have hs2 := quadratic_secant F0 g q z k b (2 * x) hb (mul_ne_zero two_ne_zero hx)
  refine ⟨?_, by norm_num [secantGradient, torque, quadraticForce],
    by norm_num [secantGradient, torque, quadraticForce],
    by norm_num [secantGradient, torque, quadraticForce, Set.mem_Icc]⟩
  rw [hd, hs1, hs2]
  ring

/-- **Session 995 derived witness (quadratic force remainder scaling and secant stiffness shift):**
    Doubling the gap displacement `h ↦ 2 * h` quadruples the quadratic Taylor force remainder
    `forceRemainder (quadraticForce F0 g q z) z (2 * h) = 4 * forceRemainder ... h`, while
    evaluating the effective stiffness `stiffness k b` at the finite-motion secant gradient
    shifts the true tangent stiffness `stiffness k b g` by `q * b^3 * x / 2`. At the
    canonical parameters `(F0, g, q, z, k, b, x) = (0, 1, 2, 0, 4, 1, 1/10)`, the secant
    stiffness equals `31/10 ∈ [3, 16/5]`. -/
theorem cas_fin_s995_quadratic_force_remainder_and_stiffness_shift_matches_derived
    (F0 g q z k b x h : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    forceRemainder (quadraticForce F0 g q z) z (2 * h) =
      4 * forceRemainder (quadraticForce F0 g q z) z h ∧
    stiffness k b (secantGradient (quadraticForce F0 g q z) k b z x) -
      stiffness k b g = q * b ^ 3 * x / 2 ∧
    stiffness 4 1 (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10)) = 31 / 10 ∧
    stiffness 4 1 (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10)) ∈
      Set.Icc (3 : ℝ) (16 / 5) := by
  have hs := quadratic_secant F0 g q z k b x hb hx
  refine ⟨?_, ?_,
    by norm_num [stiffness, secantGradient, torque, quadraticForce],
    by norm_num [stiffness, secantGradient, torque, quadraticForce, Set.mem_Icc]⟩
  · rw [quadratic_remainder, quadratic_remainder]; ring
  · rw [hs]; unfold stiffness; ring

/-- **Session 999 derived witness (opposite-excursion secant stiffness midpoint and spread):**
    Evaluating `stiffness k b` at opposite finite-motion secant gradients `±x` (`b ≠ 0, x ≠ 0`)
    averages to the exact tangent stiffness `stiffness k b g` and differs by `q * b^3 * x`. At
    `(F0, g, q, z, k, b, x) = (0, 1, 2, 0, 4, 1, 1/10)`, the negative-excursion secant stiffness
    is `29/10 ∈ [14/5, 3]` with positive-to-negative stiffness ratio `31/29 ∈ [1, 11/10]`. -/
theorem cas_fin_s999_secant_stiffness_average_and_asymmetry_matches_derived
    (F0 g q z k b x : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    (stiffness k b (secantGradient (quadraticForce F0 g q z) k b z x) +
      stiffness k b (secantGradient (quadraticForce F0 g q z) k b z (-x))) / 2 =
      stiffness k b g ∧
    stiffness k b (secantGradient (quadraticForce F0 g q z) k b z x) -
      stiffness k b (secantGradient (quadraticForce F0 g q z) k b z (-x)) =
      q * b ^ 3 * x ∧
    stiffness 4 1 (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1 / 10)) = 29 / 10 ∧
    stiffness 4 1 (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10)) /
      stiffness 4 1 (secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1 / 10)) ∈
      Set.Icc (1 : ℝ) (11 / 10) := by
  have hs_pos := quadratic_secant F0 g q z k b x hb hx
  have hs_neg := quadratic_secant F0 g q z k b (-x) hb (neg_ne_zero.mpr hx)
  refine ⟨?_, ?_,
    by norm_num [stiffness, secantGradient, torque, quadraticForce],
    by norm_num [stiffness, secantGradient, torque, quadraticForce, Set.mem_Icc]⟩
  · rw [hs_pos, hs_neg]; unfold stiffness; ring
  · rw [hs_pos, hs_neg]; unfold stiffness; ring

/-- **Session 999 derived witness (triadic secant extrapolation and three-point collinearity):**
    Across the excursion triad `(x, 2x, 3x)` (`b ≠ 0, x ≠ 0`), the secant gradient at `2x` is the
    exact arithmetic mean of the secant gradients at `x` and `3x`, while
    `(3 * secant(x) - secant(3x)) / 2` eliminates `q` and recovers `g`. At
    `(F0, g, q, z, k, b, x) = (0, 1, 2, 0, 4, 1, 1/10)`, `secant(3/10) = 7/10 ∈ [3/5, 4/5]`. -/
theorem cas_fin_s999_triadic_secant_interpolation_and_torque_ratio_matches_derived
    (F0 g q z k b x : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    (3 * secantGradient (quadraticForce F0 g q z) k b z x -
      secantGradient (quadraticForce F0 g q z) k b z (3 * x)) / 2 = g ∧
    (secantGradient (quadraticForce F0 g q z) k b z x +
      secantGradient (quadraticForce F0 g q z) k b z (3 * x)) / 2 =
      secantGradient (quadraticForce F0 g q z) k b z (2 * x) ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (3 / 10) = 7 / 10 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (3 / 10) ∈
      Set.Icc (3 / 5 : ℝ) (4 / 5) := by
  have hs1 := quadratic_secant F0 g q z k b x hb hx
  have hs2 := quadratic_secant F0 g q z k b (2 * x) hb (mul_ne_zero two_ne_zero hx)
  have hs3 := quadratic_secant F0 g q z k b (3 * x) hb (mul_ne_zero (by norm_num) hx)
  refine ⟨?_, ?_,
    by norm_num [secantGradient, torque, quadraticForce],
    by norm_num [secantGradient, torque, quadraticForce, Set.mem_Icc]⟩
  · rw [hs1, hs3]; ring
  · rw [hs1, hs2, hs3]; ring

/-- **Session 1003 derived witness (quartic secant extrapolation and triadic force remainder):**
    Across the excursion pair `(x, 4x)` (`b ≠ 0, x ≠ 0`), `(4 * secant(x) - secant(4x)) / 3`
    eliminates the quadratic curvature `q` and recovers `g`, while the Taylor remainder scales
    quadratically as `forceRemainder(3h) = 9 * forceRemainder(h)`. At
    `(F0, g, q, z, k, b, x) = (0, 1, 2, 0, 4, 1, 1/10)`, `secant(4/10) = 3/5 ∈ [1/2, 7/10]`. -/
theorem cas_fin_s1003_quartic_secant_extrapolation_and_remainder_matches_derived
    (F0 g q z k b x h : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    (4 * secantGradient (quadraticForce F0 g q z) k b z x -
      secantGradient (quadraticForce F0 g q z) k b z (4 * x)) / 3 = g ∧
    forceRemainder (quadraticForce F0 g q z) z (3 * h) =
      9 * forceRemainder (quadraticForce F0 g q z) z h ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (2 / 5) = 3 / 5 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (2 / 5) ∈
      Set.Icc (1 / 2 : ℝ) (7 / 10) := by
  have hs1 := quadratic_secant F0 g q z k b x hb hx
  have hs4 := quadratic_secant F0 g q z k b (4 * x) hb (mul_ne_zero (by norm_num) hx)
  refine ⟨?_, ?_,
    by norm_num [secantGradient, torque, quadraticForce],
    by norm_num [secantGradient, torque, quadraticForce, Set.mem_Icc]⟩
  · rw [hs1, hs4]; ring
  · rw [quadratic_remainder F0 g q z (3 * h), quadratic_remainder F0 g q z h]; ring

/-- **Session 1003 derived witness (dyadic torque elimination and opposite-excursion secant ratio):**
    Under `quadraticForce 0 g q z`, the linear combination `4 * τ(x) - τ(2x)` cancels the
    quadratic force contribution and equals `-2 * stiffness k b g * x`, while at
    `(F0, g, q, z, k, b, x) = (0, 1, 2, 0, 4, 1, 1/10)` the opposite-excursion secant ratio
    `secant(-1/10) / secant(1/10)` equals `11 / 9 ∈ [6/5, 5/4]`. -/
theorem cas_fin_s1003_dyadic_torque_combination_and_secant_ratio_matches_derived
    (g q z k b x : ℝ) :
    4 * torque k b z (quadraticForce 0 g q z) x -
      torque k b z (quadraticForce 0 g q z) (2 * x) =
      -2 * stiffness k b g * x ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) (1 / 5) = -16 / 25 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1 / 10) /
      secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) = 11 / 9 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (-1 / 10) /
      secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 10) ∈
      Set.Icc (6 / 5 : ℝ) (5 / 4) := by
  refine ⟨?_,
    by norm_num [torque, quadraticForce],
    by norm_num [secantGradient, torque, quadraticForce],
    by norm_num [secantGradient, torque, quadraticForce, Set.mem_Icc]⟩
  unfold torque quadraticForce stiffness
  ring

/-- **Session 1007 derived witness (quintic secant extrapolation and quartic force remainder):**
    Across the excursion pair `(x, 5x)` (`b ≠ 0, x ≠ 0`), `(5 * secant(x) - secant(5x)) / 4`
    eliminates the quadratic curvature `q` and recovers `g`, while the Taylor remainder scales
    quadratically as `forceRemainder(4h) = 16 * forceRemainder(h)`. At
    `(F0, g, q, z, k, b, x) = (0, 1, 2, 0, 4, 1, 1/2)`, `secant(1/2) = 1/2 ∈ [2/5, 3/5]`. -/
theorem cas_fin_s1007_quintic_secant_extrapolation_and_quartic_remainder_matches_derived
    (F0 g q z k b x h : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    (5 * secantGradient (quadraticForce F0 g q z) k b z x -
      secantGradient (quadraticForce F0 g q z) k b z (5 * x)) / 4 = g ∧
    forceRemainder (quadraticForce F0 g q z) z (4 * h) =
      16 * forceRemainder (quadraticForce F0 g q z) z h ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 2) = 1 / 2 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (1 / 2) ∈
      Set.Icc (2 / 5 : ℝ) (3 / 5) := by
  have hs1 := quadratic_secant F0 g q z k b x hb hx
  have hs5 := quadratic_secant F0 g q z k b (5 * x) hb (mul_ne_zero (by norm_num) hx)
  refine ⟨?_, ?_,
    by norm_num [secantGradient, torque, quadraticForce],
    by norm_num [secantGradient, torque, quadraticForce, Set.mem_Icc]⟩
  · rw [hs1, hs5]; ring
  · rw [quadratic_remainder F0 g q z (4 * h), quadratic_remainder F0 g q z h]; ring

/-- **Session 1007 derived witness (triadic torque elimination and symmetric torque sum):**
    Under `quadraticForce 0 g q z`, the linear combination `9 * τ(x) - τ(3x)` cancels the
    quadratic force contribution and equals `-6 * stiffness k b g * x` while the symmetric sum
    `τ(x) + τ(-x)` isolates `-q * b^3 * x^2`. At `(g, q, z, k, b, x) = (1, 2, 0, 4, 1, 3/10)`,
    `τ(3/10) = -99 / 100 ∈ [-1, -24/25]`. -/
theorem cas_fin_s1007_triadic_torque_combination_and_symmetric_sum_matches_derived
    (g q z k b x : ℝ) :
    9 * torque k b z (quadraticForce 0 g q z) x -
      torque k b z (quadraticForce 0 g q z) (3 * x) =
      -6 * stiffness k b g * x ∧
    torque k b z (quadraticForce 0 g q z) x +
      torque k b z (quadraticForce 0 g q z) (-x) = -q * b ^ 3 * x ^ 2 ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) (3 / 10) = -99 / 100 ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) (3 / 10) ∈
      Set.Icc (-1 : ℝ) (-24 / 25) := by
  refine ⟨?_, ?_,
    by norm_num [torque, quadraticForce],
    by norm_num [torque, quadraticForce, Set.mem_Icc]⟩
  · unfold torque quadraticForce stiffness; ring
  · unfold torque quadraticForce; ring

/-- **Session 1011 derived witness (sextic secant extrapolation and quintic force remainder):**
    Across the excursion pair `(x, 6x)` (`b ≠ 0, x ≠ 0`), `(6 * secant(x) - secant(6x)) / 5`
    eliminates the quadratic curvature `q` and recovers `g`, while the Taylor remainder scales
    quadratically as `forceRemainder(5h) = 25 * forceRemainder(h)`. At
    `(F0, g, q, z, k, b, x) = (0, 1, 2, 0, 4, 1, 3/5)`, `secant(3/5) = 2/5 ∈ [1/3, 1/2]`. -/
theorem cas_fin_s1011_sextic_sec_matches_derived
    (F0 g q z k b x h : ℝ) (hb : b ≠ 0) (hx : x ≠ 0) :
    (6 * secantGradient (quadraticForce F0 g q z) k b z x -
      secantGradient (quadraticForce F0 g q z) k b z (6 * x)) / 5 = g ∧
    forceRemainder (quadraticForce F0 g q z) z (5 * h) =
      25 * forceRemainder (quadraticForce F0 g q z) z h ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (3 / 5) = 2 / 5 ∧
    secantGradient (quadraticForce 0 1 2 0) 4 1 0 (3 / 5) ∈
      Set.Icc (1 / 3 : ℝ) (1 / 2) := by
  have hs1 := quadratic_secant F0 g q z k b x hb hx
  have hs6 := quadratic_secant F0 g q z k b (6 * x) hb (mul_ne_zero (by norm_num) hx)
  refine ⟨?_, ?_,
    by norm_num [secantGradient, torque, quadraticForce],
    by norm_num [secantGradient, torque, quadraticForce, Set.mem_Icc]⟩
  · rw [hs1, hs6]; ring
  · rw [quadratic_remainder F0 g q z (5 * h), quadratic_remainder F0 g q z h]; ring

/-- **Session 1011 derived witness (quartic torque elimination and antisymmetric torque difference):**
    Under `quadraticForce 0 g q z`, the linear combination `16 * τ(x) - τ(4x)` cancels the
    quadratic force contribution and equals `-12 * stiffness k b g * x` while the antisymmetric
    difference `τ(x) - τ(-x)` isolates `-2 * stiffness k b g * x`. At
    `(g, q, z, k, b, x) = (1, 2, 0, 4, 1, 2/5)`, `τ(2/5) = -34 / 25 ∈ [-7/5, -13/10]`. -/
theorem cas_fin_s1011_quartic_tor_matches_derived
    (g q z k b x : ℝ) :
    16 * torque k b z (quadraticForce 0 g q z) x -
      torque k b z (quadraticForce 0 g q z) (4 * x) =
      -12 * stiffness k b g * x ∧
    torque k b z (quadraticForce 0 g q z) x -
      torque k b z (quadraticForce 0 g q z) (-x) =
      -2 * stiffness k b g * x ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) (2 / 5) = -34 / 25 ∧
    torque 4 1 0 (quadraticForce 0 1 2 0) (2 / 5) ∈
      Set.Icc (-7 / 5 : ℝ) (-13 / 10) := by
  refine ⟨?_, ?_,
    by norm_num [torque, quadraticForce],
    by norm_num [torque, quadraticForce, Set.mem_Icc]⟩
  · unfold torque quadraticForce stiffness; ring
  · unfold torque quadraticForce stiffness; ring

#check tangent_gradient_interval
#check casimir_secant_enclosure_matches_derived
#check casimir_symmetric_gradient_matches_derived
#check cas_fin_w6_quadratic_secant_midpoint_matches_derived
#check cas_fin_w6_populated_margin_enclosure_matches_derived
#check cas_fin_w1_torque_and_force_remainder_sharpness_matches_derived
#check cas_fin_w1_negative_excursion_enclosure_matches_derived
#check cas_fin_s991_secant_difference_recovers_curvature_matches_derived
#check cas_fin_s991_lever_scaling_and_symmetric_torque_cancellation_matches_derived
#check cas_fin_s995_richardson_secant_extrapolation_matches_derived
#check cas_fin_s995_quadratic_force_remainder_and_stiffness_shift_matches_derived
#check cas_fin_s999_secant_stiffness_average_and_asymmetry_matches_derived
#check cas_fin_s999_triadic_secant_interpolation_and_torque_ratio_matches_derived
#check cas_fin_s1003_quartic_secant_extrapolation_and_remainder_matches_derived
#check cas_fin_s1003_dyadic_torque_combination_and_secant_ratio_matches_derived
#check cas_fin_s1007_quintic_secant_extrapolation_and_quartic_remainder_matches_derived
#check cas_fin_s1007_triadic_torque_combination_and_symmetric_sum_matches_derived
#check cas_fin_s1011_sextic_sec_matches_derived
#check cas_fin_s1011_quartic_tor_matches_derived
example : (0 : ℝ) < 1/10 := by norm_num
assert_pure_kernel amplitude_gradient_bound
assert_pure_kernel tangent_gradient_interval
assert_pure_kernel positive_gradient_of_margin
assert_pure_kernel finite_motion_populated
assert_pure_kernel opposite_excursion_control
assert_pure_kernel zero_amplitude_control
assert_pure_kernel zero_lever_control
assert_pure_kernel casimir_secant_enclosure_matches_derived
assert_pure_kernel casimir_symmetric_gradient_matches_derived
assert_pure_kernel cas_fin_w6_quadratic_secant_midpoint_matches_derived
assert_pure_kernel cas_fin_w6_populated_margin_enclosure_matches_derived
assert_pure_kernel cas_fin_w1_torque_and_force_remainder_sharpness_matches_derived
assert_pure_kernel cas_fin_w1_negative_excursion_enclosure_matches_derived
assert_pure_kernel cas_fin_s991_secant_difference_recovers_curvature_matches_derived
assert_pure_kernel cas_fin_s991_lever_scaling_and_symmetric_torque_cancellation_matches_derived
assert_pure_kernel cas_fin_s995_richardson_secant_extrapolation_matches_derived
assert_pure_kernel cas_fin_s995_quadratic_force_remainder_and_stiffness_shift_matches_derived
assert_pure_kernel cas_fin_s999_secant_stiffness_average_and_asymmetry_matches_derived
assert_pure_kernel cas_fin_s999_triadic_secant_interpolation_and_torque_ratio_matches_derived
assert_pure_kernel cas_fin_s1003_quartic_secant_extrapolation_and_remainder_matches_derived
assert_pure_kernel cas_fin_s1003_dyadic_torque_combination_and_secant_ratio_matches_derived
assert_pure_kernel cas_fin_s1007_quintic_secant_extrapolation_and_quartic_remainder_matches_derived
assert_pure_kernel cas_fin_s1007_triadic_torque_combination_and_symmetric_sum_matches_derived
assert_pure_kernel cas_fin_s1011_sextic_sec_matches_derived
assert_pure_kernel cas_fin_s1011_quartic_tor_matches_derived

end PhysProof.CasimirFiniteMotionBridge
