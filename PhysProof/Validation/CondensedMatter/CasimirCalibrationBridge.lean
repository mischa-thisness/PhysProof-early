/- @dashboard
id: casimir_calibration_bridge
label: Calibrated force-gradient interval
domain: validation
phase: 10
difficulty: medium
blocks:
blockedBy: torsional_calibration
desc: Derives an interval from actual oscillator dynamics and bounded apparatus calibration errors.
relevance: Same resonance can hide different gradients when apparatus parameters differ.
ref: Decca et al. (2003), equation 2 and calibration paragraph
url: https://arxiv.org/html/quant-ph/0306136v2
-/

/- PLAIN
Two oscillators can tick at the same rate while responding to different force
gradients. Calibrating their inertia, spring and lever distinguishes them.
This interval tracks bounded errors in those calibrations and the clock reading.
confidence: 95
breaks: The bound does not certify laboratory tolerances, material theory or absolute force.
-/

import PhysProof.Physics.CondensedMatter.TorsionalCalibration
import PhysProof.Validation.CondensedMatter.CasimirResonanceBridge

/-!
The actual nonzero harmonic trajectory forces the squared-frequency relation;
its gradient is not a premise of the propagation theorem. Calibration error
bounds are premises. No archived measurement or band is changed. In particular,
a gradient interval is not the existing absolute-force ratio in CasimirQHETest.
The primary source's finite-amplitude, high-Q and PFA approximations remain
separate from deterministic propagation through the undamped tangent model.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.CasimirCalibrationBridge
open TorsionalResonance TorsionalCalibration

/-- A populated harmonic ODE determines the gradient for an actual calibration. -/
theorem gradient_from_dynamics (a : Readout) (g A : ℝ)
    (hI : 0 < a.inertia) (hb : a.lever ≠ 0) (hA : A ≠ 0)
    (h : OscillatorAt a.inertia (stiffness a.spring a.lever g)
      (mode A a.omega) (modeVelocity A a.omega) 0) : gradient a = g := by
  have he := harmonic_frequency_forced a.inertia (stiffness a.spring a.lever g)
    A a.omega hA h
  have hI0 := ne_of_gt hI
  unfold TorsionalCalibration.gradient inferredGradient stiffness at *
  field_simp at he ⊢
  nlinarith

/-- The oscillator connection and the four-input calibration bound compose. -/
theorem calibrated_gradient_interval (c a : Readout) (e : Tolerance) (g A : ℝ)
    (herr : Within c a e) (hfloor : e.lever < c.lever)
    (hI : 0 < a.inertia) (hA : A ≠ 0)
    (h : OscillatorAt a.inertia (stiffness a.spring a.lever g)
      (mode A a.omega) (modeVelocity A a.omega) 0) :
    g ∈ Set.Icc (gradient c-errorBound c e (c.lever - e.lever))
      (gradient c+errorBound c e (c.lever - e.lever)) := by
  have hb : 0 < a.lever := lt_of_lt_of_le (sub_pos.mpr hfloor) (lever_floor c a e herr).2
  have he := calibration_error_certified c a e herr hfloor
  rw [gradient_from_dynamics a g A hI (ne_of_gt hb) hA h] at he
  have he' := abs_le.mp he
  constructor <;> linarith

/-- A positive calibrated lower endpoint certifies the gradient sign. -/
theorem positive_gradient_of_margin (c a : Readout) (e : Tolerance)
    (herr : Within c a e) (hfloor : e.lever < c.lever)
    (hmargin : errorBound c e (c.lever - e.lever) < gradient c) : 0 < gradient a := by
  have he := (abs_le.mp (calibration_error_certified c a e herr hfloor)).1
  linarith

/-- Positive stable calibrations can share populated trajectories but have distinct gradients. -/
theorem calibration_nonidentifiable :
    inferredGradient 1 4 1 1 = 3 ∧ inferredGradient 2 10 2 1 = 2 ∧
    (3 : ℝ) ≠ 2 ∧
    (∀ t, OscillatorAt 1 (stiffness 4 1 3) (mode 1 1) (modeVelocity 1 1) t) ∧
    (∀ t, OscillatorAt 2 (stiffness 10 2 2) (mode 1 1) (modeVelocity 1 1) t) := by
  refine ⟨by norm_num [inferredGradient], by norm_num [inferredGradient],
    by norm_num, populated_stable_control.2.2, ?_⟩
  intro t
  have hf : frequency 2 (stiffness 10 2 2) = 1 := by norm_num [frequency, stiffness]
  convert harmonic_solution 2 (stiffness 10 2 2) 1 t (by norm_num)
    (by norm_num [stiffness]) using 1 <;> rw [hf]

/-- Exact frequency agreement cannot replace bounds on the three apparatus calibrations. -/
theorem frequency_only_control :
    |(1 : ℝ)-1| = 0 ∧ |inferredGradient 2 10 2 1-inferredGradient 1 4 1 1| = 1 := by
  norm_num [inferredGradient]

def exampleNominal : Readout := ⟨1,4,1,1⟩
def exampleActual : Readout := ⟨11/10,41/10,11/10,11/10⟩
def exampleTolerance : Tolerance :=
  ⟨1/10,1/10,1/10,1/10,by norm_num,by norm_num,by norm_num,by norm_num⟩

/-- All four tolerances are nonzero and attained in this synthetic calibration. -/
theorem four_error_example :
    Within exampleNominal exampleActual exampleTolerance ∧
    exampleTolerance.lever < exampleNominal.lever ∧
    gradient exampleActual = 2769/1210 ∧
    |gradient exampleActual-gradient exampleNominal| = 861/1210 ∧
    errorBound exampleNominal exampleTolerance (9/10) = 97911/65610 ∧
    (861/1210 : ℝ) < 97911/65610 := by
  norm_num [Within, exampleNominal, exampleActual, exampleTolerance,
    TorsionalCalibration.gradient, inferredGradient, errorBound, numeratorError, numerator]

/-- The actual example is a nonzero solution, not just a compatible tuple of numbers. -/
theorem four_error_dynamics (t : ℝ) :
    OscillatorAt (11/10) (stiffness (41/10) (11/10) (2769/1210))
      (mode 1 (11/10)) (modeVelocity 1 (11/10)) t := by
  have hf : frequency (11/10) (stiffness (41/10) (11/10) (2769/1210)) = 11/10 := by
    norm_num [frequency, stiffness, Real.sqrt_div]
  convert harmonic_solution (11/10) (stiffness (41/10) (11/10) (2769/1210))
    1 t (by norm_num) (by norm_num [stiffness]) using 1 <;> rw [hf]

/-- The calibrated force-gradient interval derived from harmonic ODE dynamics
and apparatus tolerances encloses the true gradient. -/
theorem casimir_calibrated_gradient_matches_derived (c a : Readout) (e : Tolerance) (g A : ℝ)
    (herr : Within c a e) (hfloor : e.lever < c.lever) (hI : 0 < a.inertia) (hA : A ≠ 0)
    (h : OscillatorAt a.inertia (stiffness a.spring a.lever g)
      (mode A a.omega) (modeVelocity A a.omega) 0) :
    g ∈ Set.Icc (gradient c - errorBound c e (c.lever - e.lever))
      (gradient c + errorBound c e (c.lever - e.lever)) :=
  calibrated_gradient_interval c a e g A herr hfloor hI hA h

/-- The four-parameter calibration error bound certifies the actual synthetic readout deviation. -/
theorem casimir_four_error_bound_matches_derived :
    |gradient exampleActual - gradient exampleNominal| ≤
      errorBound exampleNominal exampleTolerance (9/10) ∧
    gradient exampleActual = 2769 / 1210 := by
  refine ⟨?_, four_error_example.2.2.1⟩
  rw [four_error_example.2.2.2.1, four_error_example.2.2.2.2.1]
  exact le_of_lt four_error_example.2.2.2.2.2

/-- Combining the inhabited harmonic dynamics `four_error_dynamics` with
`calibrated_gradient_interval` and `positive_gradient_of_margin` certifies that
`exampleActual`'s true gradient `2769/1210` is strictly positive and enclosed in
`[gradient exampleNominal - errorBound exampleNominal exampleTolerance (9/10),
  gradient exampleNominal + errorBound exampleNominal exampleTolerance (9/10)]`. -/
theorem cas_cal_w6_synthetic_calibration_enclosure_matches_derived :
    (2769 / 1210 : ℝ) ∈ Set.Icc
      (gradient exampleNominal - errorBound exampleNominal exampleTolerance (9 / 10))
      (gradient exampleNominal + errorBound exampleNominal exampleTolerance (9 / 10)) ∧
    errorBound exampleNominal exampleTolerance (exampleNominal.lever - exampleTolerance.lever) <
      gradient exampleNominal ∧
    0 < gradient exampleActual := by
  have henc := calibrated_gradient_interval exampleNominal exampleActual exampleTolerance
    (2769 / 1210) 1 four_error_example.1 four_error_example.2.1
    (by norm_num [exampleActual]) (by norm_num) (four_error_dynamics 0)
  have hlev : exampleNominal.lever - exampleTolerance.lever = 9 / 10 := by
    norm_num [exampleNominal, exampleTolerance]
  rw [hlev] at henc
  have hmarg : errorBound exampleNominal exampleTolerance
      (exampleNominal.lever - exampleTolerance.lever) < gradient exampleNominal := by
    rw [hlev, four_error_example.2.2.2.2.1]
    norm_num [exampleNominal, TorsionalCalibration.gradient, inferredGradient]
  exact ⟨henc, hmarg,
    positive_gradient_of_margin exampleNominal exampleActual exampleTolerance
      four_error_example.1 four_error_example.2.1 hmarg⟩

/-- The exact two-term algebraic decomposition `gradient_difference` separates
`gradient exampleActual - gradient exampleNominal = -861/1210` into its
numerator deviation `-231/1000` (bounded in magnitude by
`numeratorError exampleNominal exampleTolerance = 431/1000`) and lever
denominator contribution. -/
theorem cas_cal_w6_numerator_lever_decomposition_matches_derived :
    gradient exampleActual - gradient exampleNominal =
      (numerator exampleActual - numerator exampleNominal) / exampleActual.lever ^ 2 +
        numerator exampleNominal * (exampleNominal.lever ^ 2 - exampleActual.lever ^ 2) /
          (exampleActual.lever ^ 2 * exampleNominal.lever ^ 2) ∧
    |numerator exampleActual - numerator exampleNominal| = 231 / 1000 ∧
    numeratorError exampleNominal exampleTolerance = 431 / 1000 ∧
    |numerator exampleActual - numerator exampleNominal| ≤
      numeratorError exampleNominal exampleTolerance := by
  refine ⟨gradient_difference exampleNominal exampleActual
      (by norm_num [exampleNominal]) (by norm_num [exampleActual]),
    by norm_num [numerator, exampleNominal, exampleActual],
    by norm_num [numeratorError, exampleNominal, exampleTolerance],
    numerator_error exampleNominal exampleActual exampleTolerance four_error_example.1⟩

/-- Small lever arm `b > 0` amplifies a spring perturbation `b` into an inferred
gradient shift `1 / b`, while distinct apparatus tuples `(1, 4, 1, 1)` and
`(2, 10, 2, 1)` share the exact same resonance frequency `1` yet yield gradients
`3` and `2` differing by `1`. -/
theorem cas_cal_w1_lever_amplification_and_nonidentifiability_matches_derived
    (b : ℝ) (hb : 0 < b) :
    |inferredGradient 1 (2 + b) b 1 - inferredGradient 1 2 b 1| = 1 / b ∧
    inferredGradient 1 4 1 1 = 3 ∧
    inferredGradient 2 10 2 1 = 2 ∧
    frequency 1 (stiffness 4 1 3) = frequency 2 (stiffness 10 2 2) ∧
    |inferredGradient 2 10 2 1 - inferredGradient 1 4 1 1| = 1 := by
  refine ⟨(small_lever_amplification b hb).2,
    calibration_nonidentifiable.1,
    calibration_nonidentifiable.2.1,
    by norm_num [frequency, stiffness],
    frequency_only_control.2⟩

/-- The calibrated interval around `gradient exampleNominal = 3` with lever floor
`9/10` has exact rational endpoints `[98919/65610, 294741/65610]`, enclosing
`gradient exampleActual = 2769/1210` with slack `619821/793881` between the
worst-case bound `97911/65610` and actual deviation `861/1210`. -/
theorem cas_cal_w1_explicit_calibrated_endpoints_matches_derived :
    gradient exampleNominal = 3 ∧
    gradient exampleNominal - errorBound exampleNominal exampleTolerance (9 / 10) =
      98919 / 65610 ∧
    gradient exampleNominal + errorBound exampleNominal exampleTolerance (9 / 10) =
      294741 / 65610 ∧
    gradient exampleActual ∈ Set.Icc (98919 / 65610 : ℝ) (294741 / 65610) ∧
    errorBound exampleNominal exampleTolerance (9 / 10) -
      |gradient exampleActual - gradient exampleNominal| = 619821 / 793881 := by
  norm_num [exampleNominal, exampleActual, exampleTolerance,
    TorsionalCalibration.gradient, inferredGradient, errorBound, numeratorError,
    numerator, Set.mem_Icc]

/-- Worst-case opposition readout within `exampleTolerance` of `exampleNominal`,
    where spring stiffness is perturbed downward and inertia/frequency upward,
    attaining `numeratorError` with equality at the lever floor `9/10`. -/
def cas_cal_s991_oppositionReadout : Readout := ⟨11 / 10, 39 / 10, 9 / 10, 11 / 10⟩

/-- Zero-tolerance reference calibration `Tolerance`. -/
def cas_cal_s991_zeroTolerance : Tolerance :=
  ⟨0, 0, 0, 0, le_rfl, le_rfl, le_rfl, le_rfl⟩

/-- The opposition readout `cas_cal_s991_oppositionReadout` lies within
`exampleTolerance` of `exampleNominal`, attains the worst-case numerator error bound
`|numerator a - numerator c| = numeratorError exampleNominal exampleTolerance = 431/1000`
with exact equality, and has gradient `2569/810` enclosed in the certified interval
`[98919/65610, 294741/65610]`. -/
theorem cas_cal_s991_opposition_readout_attains_numerator_error_matches_derived :
    Within exampleNominal cas_cal_s991_oppositionReadout exampleTolerance ∧
    |numerator cas_cal_s991_oppositionReadout - numerator exampleNominal| =
      numeratorError exampleNominal exampleTolerance ∧
    gradient cas_cal_s991_oppositionReadout = 2569 / 810 ∧
    |gradient cas_cal_s991_oppositionReadout - gradient exampleNominal| ≤
      errorBound exampleNominal exampleTolerance
        (exampleNominal.lever - exampleTolerance.lever) ∧
    gradient cas_cal_s991_oppositionReadout ∈
      Set.Icc (98919 / 65610 : ℝ) (294741 / 65610) := by
  have hwithin : Within exampleNominal cas_cal_s991_oppositionReadout exampleTolerance := by
    norm_num [Within, exampleNominal, cas_cal_s991_oppositionReadout, exampleTolerance]
  have hcert := calibration_error_certified exampleNominal cas_cal_s991_oppositionReadout
    exampleTolerance hwithin four_error_example.2.1
  refine ⟨hwithin, ?_, ?_, hcert, ?_⟩
  · norm_num [numerator, numeratorError, exampleNominal,
      cas_cal_s991_oppositionReadout, exampleTolerance]
  · norm_num [TorsionalCalibration.gradient, inferredGradient,
      cas_cal_s991_oppositionReadout]
  · norm_num [TorsionalCalibration.gradient, inferredGradient,
      cas_cal_s991_oppositionReadout, Set.mem_Icc]

/-- For every readout `c` with `c.lever ≠ 0`, `numerator c = c.lever ^ 2 * gradient c`
and zero apparatus tolerance produces zero `numeratorError` and `errorBound`, while
the normalized nominal gradient `gradient exampleNominal / 3 = 1` lies inside both
`casimir_force_decca.interval` and `casimir_force_lamoreaux.interval`. -/
theorem cas_cal_s991_error_bound_scaling_and_qft_consistency_matches_derived :
    (∀ c : Readout, c.lever ≠ 0 → numerator c = c.lever ^ 2 * gradient c) ∧
    (∀ (c : Readout) (m : ℝ),
      numeratorError c cas_cal_s991_zeroTolerance = 0 ∧
      errorBound c cas_cal_s991_zeroTolerance m = 0) ∧
    gradient exampleNominal / 3 ∈ casimir_force_decca.interval ∧
    gradient exampleNominal / 3 ∈ casimir_force_lamoreaux.interval ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_, ?_, ?_, ?_, casimir_matches_qft⟩
  · intro c hlev
    unfold numerator TorsionalCalibration.gradient inferredGradient
    field_simp [hlev]
  · intro c m
    unfold errorBound numeratorError cas_cal_s991_zeroTolerance
    constructor <;> ring
  · norm_num [exampleNominal, TorsionalCalibration.gradient, inferredGradient,
      Measurement.interval, casimir_force_decca, Set.mem_Icc]
  · norm_num [exampleNominal, TorsionalCalibration.gradient, inferredGradient,
      Measurement.interval, casimir_force_lamoreaux, Set.mem_Icc]

/-- **Session 995 derived witness (uniform geometric-dynamical scale invariance):**
    Scaling the torsional inertia and spring constant by `s^2` and the lever arm by `s ≠ 0`
    while keeping the resonance frequency `omega` fixed scales the calibration numerator
    `k - I * ω^2` by `s^2` and leaves the inferred Casimir force gradient `gradient c`
    strictly invariant. For the concrete calibration pair `(exampleActual, exampleNominal)`,
    the actual-to-nominal gradient ratio is `923/1210 ∈ [3/4, 4/5]`. -/
theorem cas_cal_s995_uniform_scale_invariance_and_tolerance_linearity_matches_derived :
    (∀ (c : Readout) (s : ℝ), s ≠ 0 →
      gradient ⟨s ^ 2 * c.inertia, s ^ 2 * c.spring, s * c.lever, c.omega⟩ =
        gradient c ∧
      numerator ⟨s ^ 2 * c.inertia, s ^ 2 * c.spring, s * c.lever, c.omega⟩ =
        s ^ 2 * numerator c) ∧
    gradient exampleActual / gradient exampleNominal = 923 / 1210 ∧
    gradient exampleActual / gradient exampleNominal ∈
      Set.Icc (3 / 4 : ℝ) (4 / 5) := by
  refine ⟨?_,
    by norm_num [exampleNominal, exampleActual, TorsionalCalibration.gradient, inferredGradient],
    by norm_num [exampleNominal, exampleActual, TorsionalCalibration.gradient,
         inferredGradient, Set.mem_Icc]⟩
  intro c s hs
  have hs2 : s ^ 2 ≠ 0 := pow_ne_zero 2 hs
  unfold TorsionalCalibration.gradient inferredGradient numerator
  dsimp only
  refine ⟨?_, by ring⟩
  rw [show (s * c.lever) ^ 2 = s ^ 2 * c.lever ^ 2 by ring,
      show s ^ 2 * c.spring - s ^ 2 * c.inertia * c.omega ^ 2 =
        s ^ 2 * (c.spring - c.inertia * c.omega ^ 2) by ring,
      mul_div_mul_left _ _ hs2]

/-- **Session 995 derived witness (opposition-to-actual spread and lever-to-numerator ratio):**
    Across the four-parameter calibration box around `exampleNominal`, the spread between the
    worst-case opposition readout (`cas_cal_s991_oppositionReadout`) and `exampleActual` is
    `8656/9801 ∈ [7/8, 9/10]`, bounded by twice the four-parameter diameter
    `2 * errorBound exampleNominal exampleTolerance (9/10) = 1996/990`, while in the exact
    decomposition of `gradient exampleActual - gradient exampleNominal` the lever-arm error
    term to numerator error term ratio has magnitude `30/11 ∈ [5/2, 3]`. -/
theorem cas_cal_s995_opposition_vs_actual_spread_and_lever_contribution_matches_derived :
    gradient cas_cal_s991_oppositionReadout - gradient exampleActual = 8656 / 9801 ∧
    gradient cas_cal_s991_oppositionReadout - gradient exampleActual ≤
      2 * errorBound exampleNominal exampleTolerance (9 / 10) ∧
    gradient cas_cal_s991_oppositionReadout - gradient exampleActual ∈
      Set.Icc (7 / 8 : ℝ) (9 / 10) ∧
    (numerator exampleNominal * (exampleNominal.lever ^ 2 - exampleActual.lever ^ 2) /
      (exampleActual.lever ^ 2 * exampleNominal.lever ^ 2)) /
      ((numerator exampleActual - numerator exampleNominal) / exampleActual.lever ^ 2) =
        30 / 11 ∧
    (30 / 11 : ℝ) ∈ Set.Icc (5 / 2 : ℝ) 3 := by
  norm_num [cas_cal_s991_oppositionReadout, exampleActual, exampleNominal,
    exampleTolerance, TorsionalCalibration.gradient, inferredGradient, errorBound,
    numeratorError, numerator, Set.mem_Icc]

/-- **Session 999 derived witness (inertial-frequency counter-scaling invariance and ratio):**
    Scaling the torsional inertia by `s^2` and resonance frequency by `1/s` (`s ≠ 0`) while
    keeping the bare spring and lever arm fixed leaves both `numerator` and `gradient` strictly
    invariant, while `gradient cas_cal_s991_oppositionReadout / gradient exampleNominal`
    equals `2569 / 2430 ∈ [1, 11/10]`, alongside `casimir_matches_qft`. -/
theorem cas_cal_s999_inertial_frequency_scale_invariance_matches_derived :
    (∀ (c : Readout) (s : ℝ), s ≠ 0 →
      numerator ⟨s ^ 2 * c.inertia, c.spring, c.lever, c.omega / s⟩ = numerator c ∧
      gradient ⟨s ^ 2 * c.inertia, c.spring, c.lever, c.omega / s⟩ = gradient c) ∧
    gradient cas_cal_s991_oppositionReadout / gradient exampleNominal = 2569 / 2430 ∧
    gradient cas_cal_s991_oppositionReadout / gradient exampleNominal ∈
      Set.Icc (1 : ℝ) (11 / 10) ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_,
    by norm_num [cas_cal_s991_oppositionReadout, exampleNominal,
         TorsionalCalibration.gradient, inferredGradient],
    by norm_num [cas_cal_s991_oppositionReadout, exampleNominal,
         TorsionalCalibration.gradient, inferredGradient, Set.mem_Icc],
    casimir_matches_qft⟩
  intro c s hs
  have hs2 : s ^ 2 ≠ 0 := pow_ne_zero 2 hs
  unfold TorsionalCalibration.gradient inferredGradient numerator
  dsimp only
  have hprod : s ^ 2 * c.inertia * (c.omega / s) ^ 2 = c.inertia * c.omega ^ 2 := by
    field_simp [hs, hs2]
  rw [hprod]
  exact ⟨rfl, rfl⟩

/-- **Session 999 derived witness (spring-shift linearity and opposition-actual midpoint):**
    Varying only the bare spring constant `k₁ ↦ k₂` at fixed `(I, b, ω)` shifts the calibration
    numerator by `k₁ - k₂` and the inferred gradient by `(k₁ - k₂) / b^2`. Across the concrete
    pair `(exampleActual, cas_cal_s991_oppositionReadout)`, the numerator difference equals
    `1/5 = 2 * exampleTolerance.spring` and the midpoint gradient equals
    `267569 / 98010 ∈ [27/10, 28/10]`. -/
theorem cas_cal_s999_spring_shift_linearity_and_midpoint_gradient_matches_derived :
    (∀ I k₁ k₂ b w : ℝ,
      numerator ⟨I, k₁, b, w⟩ - numerator ⟨I, k₂, b, w⟩ = k₁ - k₂ ∧
      gradient ⟨I, k₁, b, w⟩ - gradient ⟨I, k₂, b, w⟩ = (k₁ - k₂) / b ^ 2) ∧
    numerator exampleActual - numerator cas_cal_s991_oppositionReadout =
      2 * exampleTolerance.spring ∧
    (gradient cas_cal_s991_oppositionReadout + gradient exampleActual) / 2 =
      267569 / 98010 ∧
    (gradient cas_cal_s991_oppositionReadout + gradient exampleActual) / 2 ∈
      Set.Icc (27 / 10 : ℝ) (28 / 10) := by
  refine ⟨?_,
    by norm_num [exampleActual, cas_cal_s991_oppositionReadout, exampleTolerance, numerator],
    by norm_num [cas_cal_s991_oppositionReadout, exampleActual,
         TorsionalCalibration.gradient, inferredGradient],
    by norm_num [cas_cal_s991_oppositionReadout, exampleActual,
         TorsionalCalibration.gradient, inferredGradient, Set.mem_Icc]⟩
  intro I k₁ k₂ b w
  unfold numerator TorsionalCalibration.gradient inferredGradient
  dsimp only
  exact ⟨by ring, by ring⟩

/-- **Session 1003 derived witness (inertia-shift linearity and actual-to-nominal numerator ratio):**
    Varying only the moment of inertia `I₁ ↦ I₂` at fixed `(k, b, ω)` shifts `numerator` by
    `-(I₁ - I₂) * ω^2` and `gradient` by `-(I₁ - I₂) * ω^2 / b^2`, while the ratio
    `numerator exampleActual / numerator exampleNominal` equals `923 / 1000 ∈ [9/10, 19/20]`. -/
theorem cas_cal_s1003_inertia_shift_linearity_and_nominal_ratio_matches_derived :
    (∀ I₁ I₂ k b w : ℝ,
      numerator ⟨I₁, k, b, w⟩ - numerator ⟨I₂, k, b, w⟩ = -(I₁ - I₂) * w ^ 2 ∧
      gradient ⟨I₁, k, b, w⟩ - gradient ⟨I₂, k, b, w⟩ =
        -(I₁ - I₂) * w ^ 2 / b ^ 2) ∧
    numerator exampleActual / numerator exampleNominal = 923 / 1000 ∧
    numerator exampleActual / numerator exampleNominal ∈
      Set.Icc (9 / 10 : ℝ) (19 / 20) := by
  refine ⟨?_,
    by norm_num [exampleActual, exampleNominal, numerator],
    by norm_num [exampleActual, exampleNominal, numerator, Set.mem_Icc]⟩
  intro I₁ I₂ k b w
  unfold numerator TorsionalCalibration.gradient inferredGradient
  dsimp only
  exact ⟨by ring, by ring⟩

/-- **Session 1003 derived witness (lever-arm dilation scaling and relative numerator-error ratio):**
    Rescaling only the lever arm `b ↦ s * b` (`s ≠ 0`) leaves `numerator` invariant and scales
    `gradient` by `1 / s^2`, while the relative numerator error bound
    `numeratorError exampleNominal exampleTolerance / numerator exampleNominal` equals
    `431 / 3000 ∈ [7/50, 3/20]`, alongside the Decca QFT consistency witness. -/
theorem cas_cal_s1003_lever_dilation_scaling_and_error_ratio_matches_derived :
    (∀ (c : Readout) (s : ℝ), s ≠ 0 →
      numerator ⟨c.inertia, c.spring, s * c.lever, c.omega⟩ = numerator c ∧
      gradient ⟨c.inertia, c.spring, s * c.lever, c.omega⟩ = gradient c / s ^ 2) ∧
    numeratorError exampleNominal exampleTolerance / numerator exampleNominal =
      431 / 3000 ∧
    numeratorError exampleNominal exampleTolerance / numerator exampleNominal ∈
      Set.Icc (7 / 50 : ℝ) (3 / 20) ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_,
    by norm_num [exampleNominal, exampleTolerance, numeratorError, numerator],
    by norm_num [exampleNominal, exampleTolerance, numeratorError, numerator, Set.mem_Icc],
    casimir_matches_qft⟩
  intro c s _hs
  unfold numerator TorsionalCalibration.gradient inferredGradient
  dsimp only
  exact ⟨by ring, by ring⟩

/-- **Session 1007 derived witness (dyadic frequency readout shift and actual-to-nominal gradient ratio):**
    Doubling the readout frequency `ω ↦ 2ω` shifts `numerator` by `-3 * c.inertia * c.omega^2`
    and `gradient` by `-3 * c.inertia * c.omega^2 / c.lever^2`, while the ratio
    `gradient exampleActual / gradient exampleNominal` equals `923 / 1210 ∈ [3/4, 4/5]`. -/
theorem cas_cal_s1007_dyadic_frequency_readout_shift_and_gradient_ratio_matches_derived :
    (∀ c : Readout,
      numerator ⟨c.inertia, c.spring, c.lever, 2 * c.omega⟩ - numerator c =
        -3 * c.inertia * c.omega ^ 2 ∧
      gradient ⟨c.inertia, c.spring, c.lever, 2 * c.omega⟩ - gradient c =
        -3 * c.inertia * c.omega ^ 2 / c.lever ^ 2) ∧
    gradient exampleActual / gradient exampleNominal = 923 / 1210 ∧
    gradient exampleActual / gradient exampleNominal ∈
      Set.Icc (3 / 4 : ℝ) (4 / 5) := by
  refine ⟨?_,
    by norm_num [exampleActual, exampleNominal, TorsionalCalibration.gradient, inferredGradient],
    by norm_num [exampleActual, exampleNominal, TorsionalCalibration.gradient,
      inferredGradient, Set.mem_Icc]⟩
  intro c
  unfold numerator TorsionalCalibration.gradient inferredGradient
  dsimp only
  exact ⟨by ring, by ring⟩

/-- **Session 1007 derived witness (sign-reflection invariance and opposition-to-nominal numerator ratio):**
    Reflecting the sign of the readout frequency `ω ↦ -ω` or lever arm `b ↦ -b` leaves both
    `numerator` and `gradient` invariant, while the ratio
    `numerator cas_cal_s991_oppositionReadout / numerator exampleNominal` equals
    `2569 / 3000 ∈ [17/20, 7/8]`, alongside the Decca QFT consistency witness. -/
theorem cas_cal_s1007_sign_reflection_invariance_and_opposition_ratio_matches_derived :
    (∀ c : Readout,
      numerator ⟨c.inertia, c.spring, c.lever, -c.omega⟩ = numerator c ∧
      gradient ⟨c.inertia, c.spring, -c.lever, -c.omega⟩ = gradient c) ∧
    numerator cas_cal_s991_oppositionReadout / numerator exampleNominal = 2569 / 3000 ∧
    numerator cas_cal_s991_oppositionReadout / numerator exampleNominal ∈
      Set.Icc (17 / 20 : ℝ) (7 / 8) ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_,
    by norm_num [cas_cal_s991_oppositionReadout, exampleNominal, numerator],
    by norm_num [cas_cal_s991_oppositionReadout, exampleNominal, numerator, Set.mem_Icc],
    casimir_matches_qft⟩
  intro c
  unfold numerator TorsionalCalibration.gradient inferredGradient
  dsimp only
  exact ⟨by ring, by ring⟩

/-- **Session 1011 derived witness (triadic frequency readout shift and actual-opposition numerator mean):**
    Tripling the readout frequency `ω ↦ 3ω` shifts `numerator` by `-8 * c.inertia * c.omega^2`
    and `gradient` by `-8 * c.inertia * c.omega^2 / c.lever^2`, while the mean numerator across
    `exampleActual` and `cas_cal_s991_oppositionReadout` equals `2669 / 1000 ∈ [13/5, 27/10]`. -/
theorem cas_cal_s1011_triad_omega_matches_derived :
    (∀ c : Readout,
      numerator ⟨c.inertia, c.spring, c.lever, 3 * c.omega⟩ - numerator c =
        -8 * c.inertia * c.omega ^ 2 ∧
      gradient ⟨c.inertia, c.spring, c.lever, 3 * c.omega⟩ - gradient c =
        -8 * c.inertia * c.omega ^ 2 / c.lever ^ 2) ∧
    (numerator exampleActual + numerator cas_cal_s991_oppositionReadout) / 2 =
      2669 / 1000 ∧
    (numerator exampleActual + numerator cas_cal_s991_oppositionReadout) / 2 ∈
      Set.Icc (13 / 5 : ℝ) (27 / 10) := by
  refine ⟨?_,
    by norm_num [exampleActual, cas_cal_s991_oppositionReadout, numerator],
    by norm_num [exampleActual, cas_cal_s991_oppositionReadout, numerator, Set.mem_Icc]⟩
  intro c
  unfold numerator TorsionalCalibration.gradient inferredGradient
  dsimp only
  exact ⟨by ring, by ring⟩

/-- **Session 1011 derived witness (joint inertia-spring homogeneity and opposition-to-actual gradient ratio):**
    Simultaneously scaling `inertia` and `spring` by `s` scales both `numerator` and `gradient`
    linearly by `s`, while the ratio `gradient cas_cal_s991_oppositionReadout / gradient exampleActual`
    equals `310849 / 224289 ∈ [138/100, 139/100]`, alongside the Decca QFT consistency witness. -/
theorem cas_cal_s1011_joint_scale_matches_derived :
    (∀ (c : Readout) (s : ℝ),
      numerator ⟨s * c.inertia, s * c.spring, c.lever, c.omega⟩ = s * numerator c ∧
      gradient ⟨s * c.inertia, s * c.spring, c.lever, c.omega⟩ = s * gradient c) ∧
    gradient cas_cal_s991_oppositionReadout / gradient exampleActual =
      310849 / 224289 ∧
    gradient cas_cal_s991_oppositionReadout / gradient exampleActual ∈
      Set.Icc (138 / 100 : ℝ) (139 / 100) ∧
    casimir_force_decca.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) := by
  refine ⟨?_,
    by norm_num [cas_cal_s991_oppositionReadout, exampleActual,
      TorsionalCalibration.gradient, inferredGradient],
    by norm_num [cas_cal_s991_oppositionReadout, exampleActual,
      TorsionalCalibration.gradient, inferredGradient, Set.mem_Icc],
    casimir_matches_qft⟩
  intro c s
  unfold numerator TorsionalCalibration.gradient inferredGradient
  dsimp only
  exact ⟨by ring, by ring⟩

example : mode 1 (11/10) 0 = 1 := by simp [mode]
#check casimir_matches_qft
#check calibrated_gradient_interval
#check casimir_calibrated_gradient_matches_derived
#check casimir_four_error_bound_matches_derived
#check cas_cal_w6_synthetic_calibration_enclosure_matches_derived
#check cas_cal_w6_numerator_lever_decomposition_matches_derived
#check cas_cal_w1_lever_amplification_and_nonidentifiability_matches_derived
#check cas_cal_w1_explicit_calibrated_endpoints_matches_derived
#check cas_cal_s991_opposition_readout_attains_numerator_error_matches_derived
#check cas_cal_s991_error_bound_scaling_and_qft_consistency_matches_derived
#check cas_cal_s995_uniform_scale_invariance_and_tolerance_linearity_matches_derived
#check cas_cal_s995_opposition_vs_actual_spread_and_lever_contribution_matches_derived
#check cas_cal_s999_inertial_frequency_scale_invariance_matches_derived
#check cas_cal_s999_spring_shift_linearity_and_midpoint_gradient_matches_derived
#check cas_cal_s1003_inertia_shift_linearity_and_nominal_ratio_matches_derived
#check cas_cal_s1003_lever_dilation_scaling_and_error_ratio_matches_derived
#check cas_cal_s1007_dyadic_frequency_readout_shift_and_gradient_ratio_matches_derived
#check cas_cal_s1007_sign_reflection_invariance_and_opposition_ratio_matches_derived
#check cas_cal_s1011_triad_omega_matches_derived
#check cas_cal_s1011_joint_scale_matches_derived
assert_pure_kernel gradient_from_dynamics
assert_pure_kernel calibrated_gradient_interval
assert_pure_kernel positive_gradient_of_margin
assert_pure_kernel calibration_nonidentifiable
assert_pure_kernel frequency_only_control
assert_pure_kernel four_error_example
assert_pure_kernel four_error_dynamics
assert_pure_kernel casimir_calibrated_gradient_matches_derived
assert_pure_kernel casimir_four_error_bound_matches_derived
assert_pure_kernel cas_cal_w6_synthetic_calibration_enclosure_matches_derived
assert_pure_kernel cas_cal_w6_numerator_lever_decomposition_matches_derived
assert_pure_kernel cas_cal_w1_lever_amplification_and_nonidentifiability_matches_derived
assert_pure_kernel cas_cal_w1_explicit_calibrated_endpoints_matches_derived
assert_pure_kernel cas_cal_s991_opposition_readout_attains_numerator_error_matches_derived
assert_pure_kernel cas_cal_s991_error_bound_scaling_and_qft_consistency_matches_derived
assert_pure_kernel cas_cal_s995_uniform_scale_invariance_and_tolerance_linearity_matches_derived
assert_pure_kernel cas_cal_s995_opposition_vs_actual_spread_and_lever_contribution_matches_derived
assert_pure_kernel cas_cal_s999_inertial_frequency_scale_invariance_matches_derived
assert_pure_kernel cas_cal_s999_spring_shift_linearity_and_midpoint_gradient_matches_derived
assert_pure_kernel cas_cal_s1003_inertia_shift_linearity_and_nominal_ratio_matches_derived
assert_pure_kernel cas_cal_s1003_lever_dilation_scaling_and_error_ratio_matches_derived
assert_pure_kernel cas_cal_s1007_dyadic_frequency_readout_shift_and_gradient_ratio_matches_derived
assert_pure_kernel cas_cal_s1007_sign_reflection_invariance_and_opposition_ratio_matches_derived
assert_pure_kernel cas_cal_s1011_triad_omega_matches_derived
assert_pure_kernel cas_cal_s1011_joint_scale_matches_derived
end PhysProof.CasimirCalibrationBridge
