/- @dashboard
id: josephson_dynamics_bridge
label: Conditional two-mode voltage inference
domain: condensed_matter
phase: 10
difficulty: medium
blockedBy: josephson_two_mode
blocks:
desc: Derives voltage inference and its correction from two-mode phase derivatives.
relevance: Separates energy-to-voltage calibration from the finite-population correction.
ref: Josephson (1962); Smerzi et al. (1997), equations 2–3
url: https://arxiv.org/abs/cond-mat/9706221
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Reading voltage from a phase rate requires a physical calibration between the
energy bias and voltage. Even after that calibration, this finite two-mode model
has a population-dependent correction. We derive the corrected inference and a
bound on the error made by omitting it. No published voltage measurement is
replaced or newly authenticated by these conditional results.
confidence: 92
breaks: The calibrated energy bias, carrier charge, and two-mode description
must apply independently; a macroscopic voltage-clamped junction is separate.
-/

import PhysProof.Physics.CondensedMatter.JosephsonTwoMode

/-!
# Energy calibration and observable inference

The independent calibration premise is `EL - ER = q * V`. `q` is a real
nonzero carrier charge in a specified sign convention; choosing `q = 2e` for
Cooper pairs is a separate physical identification. Positive ℏ and smooth local
phase charts ensure a meaningful inverse relation. This module introduces no
measurement values, source rows, confidence bands or experimental discharge.

The exact correction and its bound follow from the complex ODE in
`JosephsonTwoMode`. Setting the correction to zero is valid for equal
populations, but the explicit unequal-population solution in that module refutes
an unrestricted inference. This does not refute the macroscopic Josephson
relation with an appropriately defined electrochemical potential difference.
-/

set_option autoImplicit false

namespace PhysProof.Validation.JosephsonDynamicsBridge

open Complex
open PhysProof.CondensedMatter.JosephsonTwoMode

/-- Voltage obtained by applying the bare phase-rate conversion. -/
noncomputable def bareVoltage (h q : ℝ) (a b : ℝ → ℂ) (t : ℝ) : ℝ :=
  h / q * deriv (fun s => (b s).arg - (a s).arg) t

/-- Correction to the bare voltage, oriented to match the energy-bias calibration. -/
noncomputable def voltageCorrection (q K : ℝ) (a b : ℂ) : ℝ :=
  K / q * (coherence a b).re * (1 / population b - 1 / population a)

#check bareVoltage
#check voltageCorrection

/-- ODE dynamics plus an independent energy calibration determine corrected voltage. -/
theorem calibrated_voltage {h EL ER K q V t : ℝ} {a b : ℝ → ℂ}
    (hh : 0 < h) (hq : q ≠ 0) (hab : CoupledAt h EL ER K a b t)
    (ha : a t ∈ slitPlane) (hb : b t ∈ slitPlane) (hcal : EL - ER = q * V) :
    V = bareVoltage h q a b t - voltageCorrection q K (a t) (b t) := by
  unfold bareVoltage voltageCorrection
  rw [(relative_phase_hasDerivAt hab ha hb).deriv, hcal]
  field_simp
  ring

/-- A separately bounded correction bounds the error of the bare inference. -/
theorem bare_voltage_error_bound {h EL ER K q V t ε : ℝ} {a b : ℝ → ℂ}
    (hh : 0 < h) (hq : q ≠ 0) (hab : CoupledAt h EL ER K a b t)
    (ha : a t ∈ slitPlane) (hb : b t ∈ slitPlane) (hcal : EL - ER = q * V)
    (herror : |voltageCorrection q K (a t) (b t)| ≤ ε) :
    |bareVoltage h q a b t - V| ≤ ε := by
  rw [calibrated_voltage hh hq hab ha hb hcal]
  simpa only [sub_sub_cancel] using herror

/-- An explicit amplitude-imbalance bound, independent of the phase. -/
theorem polar_voltage_correction_bound (q K r s θ φ : ℝ) (hr : 0 < r) (hs : 0 < s) :
    |voltageCorrection q K (polar r θ) (polar s φ)| ≤
      |K / q| * |r ^ 2 - s ^ 2| / (r * s) := by
  unfold voltageCorrection
  rw [polar_phase_correction q K r s θ φ (ne_of_gt hr) (ne_of_gt hs)]
  rw [abs_mul, abs_div, abs_mul, abs_of_pos (mul_pos hr hs)]
  exact mul_le_of_le_one_right (by positivity) (Real.abs_cos_le_one _)

/-- Equal populations remove the correction locally; no global balance is inferred. -/
theorem balanced_voltage {h EL ER K q V t : ℝ} {a b : ℝ → ℂ}
    (hh : 0 < h) (hq : q ≠ 0) (hab : CoupledAt h EL ER K a b t)
    (ha : a t ∈ slitPlane) (hb : b t ∈ slitPlane) (hcal : EL - ER = q * V)
    (heq : population (a t) = population (b t)) :
    V = bareVoltage h q a b t := by
  simpa [voltageCorrection, heq] using calibrated_voltage hh hq hab ha hb hcal

/-- The calibration holds with V=0, but omitting the finite-mode correction gives -3/2. -/
theorem populated_bare_voltage_counterexample :
    CoupledAt 1 0 0 1 (resonant 1 2) (resonant 2 1) 0 ∧
    (0 : ℝ) - 0 = 1 * 0 ∧
    bareVoltage 1 1 (resonant 1 2) (resonant 2 1) 0 = -3 / 2 ∧
    voltageCorrection 1 1 (resonant 1 2 0) (resonant 2 1 0) = -3 / 2 := by
  refine ⟨resonant_solution _ _ _, by norm_num, ?_, ?_⟩
  · simp only [bareVoltage, div_self (one_ne_zero), one_mul,
      imbalance_counterexample.2.2.2.deriv]
  · norm_num [voltageCorrection, coherence, population, normSq_apply]

example : bareVoltage 1 1 (resonant 1 2) (resonant 2 1) 0 ≠ 0 := by
  rw [populated_bare_voltage_counterexample.2.2.1]
  norm_num

/-- Under equal mode populations, the two-mode phase-derivative voltage inference
matches the calibrated voltage with zero finite-population correction. -/
theorem josephson_balanced_voltage_matches_derived {h EL ER K q V t : ℝ} {a b : ℝ → ℂ}
    (hh : 0 < h) (hq : q ≠ 0) (hab : CoupledAt h EL ER K a b t)
    (ha : a t ∈ slitPlane) (hb : b t ∈ slitPlane) (hcal : EL - ER = q * V)
    (heq : population (a t) = population (b t)) :
    bareVoltage h q a b t = V ∧ voltageCorrection q K (a t) (b t) = 0 :=
  ⟨(balanced_voltage hh hq hab ha hb hcal heq).symm, by simp [voltageCorrection, heq]⟩

/-- For the unequal-population resonant solution at zero bias, subtracting the derived
finite-population correction from the bare phase-rate voltage recovers zero voltage. -/
theorem josephson_imbalance_correction_matches_derived :
    bareVoltage 1 1 (resonant 1 2) (resonant 2 1) 0 -
      voltageCorrection 1 1 (resonant 1 2 0) (resonant 2 1 0) = 0 := by
  rw [populated_bare_voltage_counterexample.2.2.1, populated_bare_voltage_counterexample.2.2.2]
  norm_num

/-- For the balanced resonant two-mode state `(resonant 1 I, resonant I 1)` at `t = 0`,
both mode populations equal `1`, the Josephson transfer current equals `2`, and the bare
phase-rate voltage and finite-population voltage correction both vanish. -/
theorem jos_dyn_w7_resonant_balanced_transfer_matches_derived :
    population (resonant 1 I 0) = 1 ∧
    population (resonant I 1 0) = 1 ∧
    transferCurrent 1 1 (resonant 1 I 0) (resonant I 1 0) = 2 ∧
    bareVoltage 1 1 (resonant 1 I) (resonant I 1) 0 = 0 ∧
    voltageCorrection 1 1 (resonant 1 I 0) (resonant I 1 0) = 0 := by
  have hpop := populated_transfer_example
  have ha : resonant 1 I 0 ∈ slitPlane := by simp [slitPlane]
  have hb : resonant I 1 0 ∈ slitPlane := Or.inr (by simp)
  have hbal := josephson_balanced_voltage_matches_derived (V := 0)
    (by norm_num : (0 : ℝ) < 1) one_ne_zero hpop.1 ha hb (by norm_num)
    (hpop.2.1.trans hpop.2.2.1.symm)
  exact ⟨hpop.2.1, hpop.2.2.1, hpop.2.2.2, hbal.1, hbal.2⟩

/-- At zero relative phase `(θ, φ) = (0, 0)` and unequal radii `(r, s) = (1, 2)`, the polar
states coincide with `(resonant 1 2 0, resonant 2 1 0)` and saturate the phase-independent
amplitude-imbalance upper bound `|K / q| * |r² - s²| / (r * s) = 3/2`. -/
theorem jos_dyn_w7_polar_imbalance_bound_saturation_matches_derived :
    polar 1 0 = resonant 1 2 0 ∧
    polar 2 0 = resonant 2 1 0 ∧
    |voltageCorrection 1 1 (polar 1 0) (polar 2 0)| = 3 / 2 ∧
    |voltageCorrection 1 1 (polar 1 0) (polar 2 0)| ≤
      |(1 : ℝ) / 1| * |1 ^ 2 - 2 ^ 2| / (1 * 2) ∧
    |(1 : ℝ) / 1| * |1 ^ 2 - 2 ^ 2| / (1 * 2) = 3 / 2 := by
  have hp1 : polar 1 0 = resonant 1 2 0 := by simp [polar]
  have hp2 : polar 2 0 = resonant 2 1 0 := by simp [polar]
  refine ⟨hp1, hp2, ?_, polar_voltage_correction_bound 1 1 1 2 0 0 (by norm_num) (by norm_num),
    by norm_num⟩
  rw [hp1, hp2, populated_bare_voltage_counterexample.2.2.2]
  norm_num

#check calibrated_voltage
#check bare_voltage_error_bound
#check populated_bare_voltage_counterexample
#check josephson_balanced_voltage_matches_derived
#check josephson_imbalance_correction_matches_derived
#check jos_dyn_w7_resonant_balanced_transfer_matches_derived
#check jos_dyn_w7_polar_imbalance_bound_saturation_matches_derived

/-- Phase quadrature between Josephson transfer current and finite-population voltage
correction on polar states: at relative phase `φ = θ + π/2`, `transferCurrent` attains
its maximum `2 (K / h) r s` while `voltageCorrection` vanishes identically even for
unequal radii `r ≠ s`; at `φ = θ`, `transferCurrent` vanishes while `voltageCorrection`
equals `(K / q) (r² - s²) / (r s)`. -/
theorem jos_dyn_s989_polar_quadrature_max_current_zero_correction_matches_derived
    (h q K r s θ : ℝ) (hr : r ≠ 0) (hs : s ≠ 0) :
    transferCurrent h K (polar r θ) (polar s (θ + Real.pi / 2)) =
      2 * (K / h) * r * s ∧
    voltageCorrection q K (polar r θ) (polar s (θ + Real.pi / 2)) = 0 ∧
    transferCurrent h K (polar r θ) (polar s θ) = 0 ∧
    voltageCorrection q K (polar r θ) (polar s θ) =
      (K / q) * (r ^ 2 - s ^ 2) / (r * s) := by
  have hsub : θ + Real.pi / 2 - θ = Real.pi / 2 := by ring
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [sinusoidal_current, hsub, Real.sin_pi_div_two, mul_one]
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s θ (θ + Real.pi / 2) hr hs,
        hsub, Real.cos_pi_div_two, mul_zero]
  · rw [sinusoidal_current, sub_self, Real.sin_zero, mul_zero]
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s θ θ hr hs, sub_self, Real.cos_zero, mul_one]

/-- Mode-swap antisymmetry of `voltageCorrection` and `transferCurrent` across arbitrary
two-mode amplitudes, together with exact total-population conservation
`population (resonant 1 2 t) + population (resonant 2 1 t) = 5` along the imbalanced
resonant trajectory and reversed-orientation correction `+3/2` at `t = 0`. -/
theorem jos_dyn_s989_mode_swap_antisymmetry_and_conserved_norm_matches_derived :
    (∀ q K : ℝ, ∀ a b : ℂ,
      voltageCorrection q K b a = -voltageCorrection q K a b) ∧
    (∀ h K : ℝ, ∀ a b : ℂ,
      transferCurrent h K b a = -transferCurrent h K a b) ∧
    (∀ t : ℝ,
      population (resonant 1 2 t) + population (resonant 2 1 t) = 5) ∧
    voltageCorrection 1 1 (resonant 2 1 0) (resonant 1 2 0) = 3 / 2 ∧
    transferCurrent 1 1 (resonant 1 2 0) (resonant 2 1 0) = 0 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro q K a b
    unfold voltageCorrection coherence
    simp only [mul_re, star_def, conj_re, conj_im]
    ring
  · intro h K a b
    unfold transferCurrent coherence
    simp only [mul_im, star_def, conj_re, conj_im]
    ring
  · intro t
    rw [total_population_conserved (resonant_solution 1 2) t 0,
        imbalance_counterexample.2.1, imbalance_counterexample.2.2.1]
    norm_num
  · norm_num [voltageCorrection, coherence, population, normSq_apply]
  · norm_num [transferCurrent, coherence]

#check jos_dyn_s989_polar_quadrature_max_current_zero_correction_matches_derived
#check jos_dyn_s989_mode_swap_antisymmetry_and_conserved_norm_matches_derived

/-- Phase-independent Pythagorean invariant linking `transferCurrent` and
`voltageCorrection` across arbitrary polar states `(polar r θ, polar s φ)`, together
with antiphase (`φ = θ + π`) current vanishing and voltage-correction sign reversal. -/
theorem jos_dyn_s991_polar_pythagorean_invariant_and_antiphase_matches_derived
    (h q K r s θ φ : ℝ) (hh : h ≠ 0) (hq : q ≠ 0) (hr : r ≠ 0) (hs : s ≠ 0) :
    ((r ^ 2 - s ^ 2) * h * transferCurrent h K (polar r θ) (polar s φ)) ^ 2 +
      (2 * q * r ^ 2 * s ^ 2 *
        voltageCorrection q K (polar r θ) (polar s φ)) ^ 2 =
      (2 * K * r * s * (r ^ 2 - s ^ 2)) ^ 2 ∧
    transferCurrent h K (polar r θ) (polar s (θ + Real.pi)) = 0 ∧
    voltageCorrection q K (polar r θ) (polar s (θ + Real.pi)) =
      -voltageCorrection q K (polar r θ) (polar s θ) := by
  have hsub : θ + Real.pi - θ = Real.pi := by ring
  refine ⟨?_, ?_, ?_⟩
  · rw [sinusoidal_current]
    unfold voltageCorrection
    rw [polar_phase_correction q K r s θ φ hr hs]
    have h1 : (r ^ 2 - s ^ 2) * h * (2 * (K / h) * r * s * Real.sin (φ - θ)) =
        2 * K * r * s * (r ^ 2 - s ^ 2) * Real.sin (φ - θ) := by
      field_simp [hh]
    have h2 : 2 * q * r ^ 2 * s ^ 2 *
        (K / q * (r ^ 2 - s ^ 2) / (r * s) * Real.cos (φ - θ)) =
        2 * K * r * s * (r ^ 2 - s ^ 2) * Real.cos (φ - θ) := by
      field_simp [hq, hr, hs]
    rw [h1, h2]
    calc
      (2 * K * r * s * (r ^ 2 - s ^ 2) * Real.sin (φ - θ)) ^ 2 +
          (2 * K * r * s * (r ^ 2 - s ^ 2) * Real.cos (φ - θ)) ^ 2
        = (2 * K * r * s * (r ^ 2 - s ^ 2)) ^ 2 *
            (Real.sin (φ - θ) ^ 2 + Real.cos (φ - θ) ^ 2) := by ring
      _ = (2 * K * r * s * (r ^ 2 - s ^ 2)) ^ 2 := by
        rw [Real.sin_sq_add_cos_sq, mul_one]
  · rw [sinusoidal_current, hsub, Real.sin_pi, mul_zero]
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s θ (θ + Real.pi) hr hs,
        polar_phase_correction q K r s θ θ hr hs,
        hsub, sub_self, Real.cos_pi, Real.cos_zero]
    ring

/-- Quarter-period (`t = π/2`) population inversion and voltage-correction sign
reversal along the imbalanced resonant trajectory `(resonant 1 2, resonant 2 1)`,
together with Cooper-pair carrier-charge halving (`q ↦ 2q`) of `bareVoltage` and
`voltageCorrection`. -/
theorem jos_dyn_s991_resonant_quarter_period_swap_and_carrier_scaling_matches_derived :
    population (resonant 1 2 (Real.pi / 2)) = 4 ∧
    population (resonant 2 1 (Real.pi / 2)) = 1 ∧
    voltageCorrection 1 1
      (resonant 1 2 (Real.pi / 2)) (resonant 2 1 (Real.pi / 2)) = 3 / 2 ∧
    voltageCorrection 1 1 (resonant 1 2 0) (resonant 2 1 0) +
      voltageCorrection 1 1
        (resonant 1 2 (Real.pi / 2)) (resonant 2 1 (Real.pi / 2)) = 0 ∧
    (∀ h q K : ℝ, ∀ a b : ℝ → ℂ, ∀ t : ℝ,
      bareVoltage h (2 * q) a b t = bareVoltage h q a b t / 2 ∧
      voltageCorrection (2 * q) K (a t) (b t) =
        voltageCorrection q K (a t) (b t) / 2) := by
  have hr12 : resonant 1 2 (Real.pi / 2) = 2 * I := by
    simp [resonant, Real.cos_pi_div_two, Real.sin_pi_div_two]
    ring
  have hr21 : resonant 2 1 (Real.pi / 2) = I := by
    simp [resonant, Real.cos_pi_div_two, Real.sin_pi_div_two]
  have hvc_pi2 : voltageCorrection 1 1
      (resonant 1 2 (Real.pi / 2)) (resonant 2 1 (Real.pi / 2)) = 3 / 2 := by
    rw [hr12, hr21]
    norm_num [voltageCorrection, coherence, population, normSq_apply]
  refine ⟨?_, ?_, hvc_pi2, ?_, ?_⟩
  · rw [hr12]
    norm_num [population, normSq_apply]
  · rw [hr21]
    norm_num [population, normSq_apply]
  · rw [populated_bare_voltage_counterexample.2.2.2, hvc_pi2]
    norm_num
  · intro h q K a b t
    constructor
    · unfold bareVoltage
      ring
    · unfold voltageCorrection
      ring

#check jos_dyn_s991_polar_pythagorean_invariant_and_antiphase_matches_derived
#check jos_dyn_s991_resonant_quarter_period_swap_and_carrier_scaling_matches_derived

/-- Under uniform condensate amplitude rescaling `(r, s) ↦ (c r, c s)` (`c, r, s ≠ 0`),
`transferCurrent` scales quadratically (`c²`) while `voltageCorrection` is strictly
scale-invariant; under phase swap `(θ, φ) ↦ (φ, θ)`, `transferCurrent` is odd and
`voltageCorrection` is even. -/
theorem jos_dyn_s995_polar_amplitude_scale_invariance_and_phase_parity_matches_derived
    (h q K c r s θ φ : ℝ) (hc : c ≠ 0) (hr : r ≠ 0) (hs : s ≠ 0) :
    transferCurrent h K (polar (c * r) θ) (polar (c * s) φ) =
      c ^ 2 * transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar (c * r) θ) (polar (c * s) φ) =
      voltageCorrection q K (polar r θ) (polar s φ) ∧
    transferCurrent h K (polar r φ) (polar s θ) =
      -transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar r φ) (polar s θ) =
      voltageCorrection q K (polar r θ) (polar s φ) := by
  have hcr : c * r ≠ 0 := mul_ne_zero hc hr
  have hcs : c * s ≠ 0 := mul_ne_zero hc hs
  have hneg : θ - φ = -(φ - θ) := by ring
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [sinusoidal_current, sinusoidal_current]
    ring
  · unfold voltageCorrection
    rw [polar_phase_correction q K (c * r) (c * s) θ φ hcr hcs,
        polar_phase_correction q K r s θ φ hr hs]
    field_simp [hc, hr, hs]
  · rw [sinusoidal_current, sinusoidal_current, hneg, Real.sin_neg]
    ring
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s φ θ hr hs,
        polar_phase_correction q K r s θ φ hr hs,
        hneg, Real.cos_neg]

/-- Half-period (`t = π`) revival of the imbalanced resonant trajectory
`(resonant 1 2, resonant 2 1)` back to populations `(1, 4)`, zero transfer current,
and voltage correction `-3 / 2` (despite sign inversion of the complex amplitudes),
together with linear scaling of `transferCurrent` and `voltageCorrection` in the
tunneling coupling `K`. -/
theorem jos_dyn_s995_resonant_half_period_revival_and_coupling_linearity_matches_derived :
    population (resonant 1 2 Real.pi) = 1 ∧
    population (resonant 2 1 Real.pi) = 4 ∧
    transferCurrent 1 1 (resonant 1 2 Real.pi) (resonant 2 1 Real.pi) = 0 ∧
    voltageCorrection 1 1 (resonant 1 2 Real.pi) (resonant 2 1 Real.pi) = -3 / 2 ∧
    voltageCorrection 1 1 (resonant 1 2 Real.pi) (resonant 2 1 Real.pi) =
      voltageCorrection 1 1 (resonant 1 2 0) (resonant 2 1 0) ∧
    (∀ h q K : ℝ, ∀ a b : ℂ,
      transferCurrent h (2 * K) a b = 2 * transferCurrent h K a b ∧
      voltageCorrection q (2 * K) a b = 2 * voltageCorrection q K a b) := by
  have hr12 : resonant 1 2 Real.pi = -1 := by
    simp [resonant, Real.cos_pi, Real.sin_pi]
  have hr21 : resonant 2 1 Real.pi = -2 := by
    simp [resonant, Real.cos_pi, Real.sin_pi]
  have hvc_pi : voltageCorrection 1 1
      (resonant 1 2 Real.pi) (resonant 2 1 Real.pi) = -3 / 2 := by
    rw [hr12, hr21]
    norm_num [voltageCorrection, coherence, population, normSq_apply]
  refine ⟨?_, ?_, ?_, hvc_pi, ?_, ?_⟩
  · rw [hr12]
    norm_num [population, normSq_apply]
  · rw [hr21]
    norm_num [population, normSq_apply]
  · rw [hr12, hr21]
    norm_num [transferCurrent, coherence]
  · rw [hvc_pi, populated_bare_voltage_counterexample.2.2.2]
  · intro h q K a b
    constructor
    · unfold transferCurrent
      ring
    · unfold voltageCorrection
      ring

#check jos_dyn_s995_polar_amplitude_scale_invariance_and_phase_parity_matches_derived
#check jos_dyn_s995_resonant_half_period_revival_and_coupling_linearity_matches_derived

/-- Global `U(1)` gauge-shift invariance `(θ, φ) ↦ (θ + δ, φ + δ)` of `transferCurrent`
and `voltageCorrection` on polar condensate states, together with negative-quadrature
(`φ = θ - π/2`) extremal reverse current `-2(K/h)rs`, vanishing voltage correction, and
cancellation of opposite-quadrature currents. -/
theorem jos_dyn_s999_polar_global_gauge_invariance_and_quadrature_shift_matches_derived
    (h q K r s θ φ δ : ℝ) (hr : r ≠ 0) (hs : s ≠ 0) :
    transferCurrent h K (polar r (θ + δ)) (polar s (φ + δ)) =
      transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar r (θ + δ)) (polar s (φ + δ)) =
      voltageCorrection q K (polar r θ) (polar s φ) ∧
    transferCurrent h K (polar r θ) (polar s (θ - Real.pi / 2)) =
      -2 * (K / h) * r * s ∧
    voltageCorrection q K (polar r θ) (polar s (θ - Real.pi / 2)) = 0 ∧
    transferCurrent h K (polar r θ) (polar s (θ + Real.pi / 2)) +
      transferCurrent h K (polar r θ) (polar s (θ - Real.pi / 2)) = 0 := by
  have hshift : (φ + δ) - (θ + δ) = φ - θ := by ring
  have hqneg : (θ - Real.pi / 2) - θ = -(Real.pi / 2) := by ring
  have hqpos := (jos_dyn_s989_polar_quadrature_max_current_zero_correction_matches_derived
    h q K r s θ hr hs).1
  have hcur_neg : transferCurrent h K (polar r θ) (polar s (θ - Real.pi / 2)) =
      -2 * (K / h) * r * s := by
    rw [sinusoidal_current, hqneg, Real.sin_neg, Real.sin_pi_div_two]
    ring
  refine ⟨?_, ?_, hcur_neg, ?_, ?_⟩
  · rw [sinusoidal_current, sinusoidal_current, hshift]
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s (θ + δ) (φ + δ) hr hs,
        polar_phase_correction q K r s θ φ hr hs, hshift]
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s θ (θ - Real.pi / 2) hr hs,
        hqneg, Real.cos_neg, Real.cos_pi_div_two, mul_zero]
  · rw [hqpos, hcur_neg]
    ring

/-- Full-period (`t = 2π`) amplitude and observable periodicity of `(resonant 1 2, resonant 2 1)`,
`(1, 3)` initial population ratio `1 : 9` with voltage correction `-8 / 3`, and inverse Planck
scaling (`h ↦ 2h`) of `transferCurrent`. -/
theorem jos_dyn_s999_resonant_full_period_and_imbalance_hierarchy_matches_derived :
    population (resonant 1 2 (2 * Real.pi)) = 1 ∧
    population (resonant 2 1 (2 * Real.pi)) = 4 ∧
    voltageCorrection 1 1 (resonant 1 2 (2 * Real.pi)) (resonant 2 1 (2 * Real.pi)) = -3 / 2 ∧
    population (resonant 1 3 0) = 1 ∧
    population (resonant 3 1 0) = 9 ∧
    voltageCorrection 1 1 (resonant 1 3 0) (resonant 3 1 0) = -8 / 3 ∧
    (∀ h K : ℝ, ∀ a b : ℂ,
      transferCurrent (2 * h) K a b = transferCurrent h K a b / 2) := by
  have hr12 : resonant 1 2 (2 * Real.pi) = 1 := by
    simp [resonant, Real.cos_two_pi, Real.sin_two_pi]
  have hr21 : resonant 2 1 (2 * Real.pi) = 2 := by
    simp [resonant, Real.cos_two_pi, Real.sin_two_pi]
  have hr13 : resonant 1 3 0 = 1 := by
    simp [resonant]
  have hr31 : resonant 3 1 0 = 3 := by
    simp [resonant]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hr12]; norm_num [population, normSq_apply]
  · rw [hr21]; norm_num [population, normSq_apply]
  · rw [hr12, hr21]; norm_num [voltageCorrection, coherence, population, normSq_apply]
  · rw [hr13]; norm_num [population, normSq_apply]
  · rw [hr31]; norm_num [population, normSq_apply]
  · rw [hr13, hr31]; norm_num [voltageCorrection, coherence, population, normSq_apply]
  · intro h K a b
    unfold transferCurrent
    ring

#check jos_dyn_s999_polar_global_gauge_invariance_and_quadrature_shift_matches_derived
#check jos_dyn_s999_resonant_full_period_and_imbalance_hierarchy_matches_derived

/-- Supplement relative-phase reflection `φ ↦ 2θ + π - φ` (mapping `φ - θ` to `π - (φ - θ)`),
which preserves `transferCurrent` while negating `voltageCorrection`, together with
equal-radius (`s = r`) vanishing of `voltageCorrection` at arbitrary phase and quadratic
`2 (K / h) r²` maximum quadrature current. -/
theorem jos_dyn_s1003_polar_supplement_phase_reflection_and_equal_radius_matches_derived
    (h q K r s θ φ : ℝ) (hr : r ≠ 0) (hs : s ≠ 0) :
    transferCurrent h K (polar r θ) (polar s (2 * θ + Real.pi - φ)) =
      transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar r θ) (polar s (2 * θ + Real.pi - φ)) =
      -voltageCorrection q K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar r θ) (polar s φ) +
      voltageCorrection q K (polar r θ) (polar s (2 * θ + Real.pi - φ)) = 0 ∧
    voltageCorrection q K (polar r θ) (polar r φ) = 0 ∧
    transferCurrent h K (polar r θ) (polar r (θ + Real.pi / 2)) =
      2 * (K / h) * r ^ 2 := by
  have hsupp : (2 * θ + Real.pi - φ) - θ = Real.pi - (φ - θ) := by ring
  have hvc_supp : voltageCorrection q K (polar r θ) (polar s (2 * θ + Real.pi - φ)) =
      -voltageCorrection q K (polar r θ) (polar s φ) := by
    unfold voltageCorrection
    rw [polar_phase_correction q K r s θ (2 * θ + Real.pi - φ) hr hs,
        polar_phase_correction q K r s θ φ hr hs, hsupp, Real.cos_pi_sub]
    ring
  refine ⟨?_, hvc_supp, by linarith [hvc_supp], ?_, ?_⟩
  · rw [sinusoidal_current, sinusoidal_current, hsupp, Real.sin_pi_sub]
  · unfold voltageCorrection
    rw [polar_phase_correction q K r r θ φ hr hr]
    ring
  · have hq := (jos_dyn_s989_polar_quadrature_max_current_zero_correction_matches_derived
      h q K r r θ hr hr).1
    linarith [hq, sq r]

/-- Quarter-period (`t = π/2`) population inversion (`9` and `1`) and voltage-correction
reversal (`+8/3`) of `(resonant 1 3, resonant 3 1)` with conserved total population `10`,
together with `(1, 4)` initial population ratio `1 : 16` and voltage correction `-15 / 4`. -/
theorem jos_dyn_s1003_resonant_three_to_one_inversion_and_four_to_one_imbalance_matches_derived :
    population (resonant 1 3 (Real.pi / 2)) = 9 ∧
    population (resonant 3 1 (Real.pi / 2)) = 1 ∧
    voltageCorrection 1 1 (resonant 1 3 (Real.pi / 2)) (resonant 3 1 (Real.pi / 2)) = 8 / 3 ∧
    voltageCorrection 1 1 (resonant 1 3 0) (resonant 3 1 0) +
      voltageCorrection 1 1 (resonant 1 3 (Real.pi / 2)) (resonant 3 1 (Real.pi / 2)) = 0 ∧
    (∀ t : ℝ, population (resonant 1 3 t) + population (resonant 3 1 t) = 10) ∧
    population (resonant 1 4 0) = 1 ∧
    population (resonant 4 1 0) = 16 ∧
    voltageCorrection 1 1 (resonant 1 4 0) (resonant 4 1 0) = -15 / 4 := by
  have hr13_pi2 : resonant 1 3 (Real.pi / 2) = 3 * I := by
    simp [resonant, Real.cos_pi_div_two, Real.sin_pi_div_two]
    ring
  have hr31_pi2 : resonant 3 1 (Real.pi / 2) = I := by
    simp [resonant, Real.cos_pi_div_two, Real.sin_pi_div_two]
  have hr14_0 : resonant 1 4 0 = 1 := by
    simp [resonant]
  have hr41_0 : resonant 4 1 0 = 4 := by
    simp [resonant]
  have hpop13_pi2 : population (resonant 1 3 (Real.pi / 2)) = 9 := by
    rw [hr13_pi2]; norm_num [population, normSq_apply]
  have hpop31_pi2 : population (resonant 3 1 (Real.pi / 2)) = 1 := by
    rw [hr31_pi2]; norm_num [population, normSq_apply]
  have hvc13_pi2 : voltageCorrection 1 1
      (resonant 1 3 (Real.pi / 2)) (resonant 3 1 (Real.pi / 2)) = 8 / 3 := by
    rw [hr13_pi2, hr31_pi2]
    norm_num [voltageCorrection, coherence, population, normSq_apply]
  have hs999 := jos_dyn_s999_resonant_full_period_and_imbalance_hierarchy_matches_derived
  refine ⟨hpop13_pi2, hpop31_pi2, hvc13_pi2, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hs999.2.2.2.2.2.1, hvc13_pi2]; norm_num
  · intro t
    rw [total_population_conserved (resonant_solution 1 3) t 0,
        hs999.2.2.2.1, hs999.2.2.2.2.1]
    norm_num
  · rw [hr14_0]; norm_num [population, normSq_apply]
  · rw [hr41_0]; norm_num [population, normSq_apply]
  · rw [hr14_0, hr41_0]; norm_num [voltageCorrection, coherence, population, normSq_apply]

/-- Half-turn relative phase shift `φ ↦ φ + π` (negating both `transferCurrent` and
`voltageCorrection`) together with amplitude swap `(r, s) ↦ (s, r)` at fixed phases `(θ, φ)`
(preserving `transferCurrent` while negating `voltageCorrection`). -/
theorem jos_dyn_s1007_polar_half_turn_phase_shift_and_amplitude_inversion_matches_derived
    (h q K r s θ φ : ℝ) (hr : r ≠ 0) (hs : s ≠ 0) :
    transferCurrent h K (polar r θ) (polar s (φ + Real.pi)) =
      -transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar r θ) (polar s (φ + Real.pi)) =
      -voltageCorrection q K (polar r θ) (polar s φ) ∧
    transferCurrent h K (polar s θ) (polar r φ) =
      transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar s θ) (polar r φ) =
      -voltageCorrection q K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar r θ) (polar s φ) +
      voltageCorrection q K (polar s θ) (polar r φ) = 0 := by
  have hpi : (φ + Real.pi) - θ = (φ - θ) + Real.pi := by ring
  have hvc_swap : voltageCorrection q K (polar s θ) (polar r φ) =
      -voltageCorrection q K (polar r θ) (polar s φ) := by
    unfold voltageCorrection
    rw [polar_phase_correction q K s r θ φ hs hr,
        polar_phase_correction q K r s θ φ hr hs]
    field_simp [hr, hs]
    ring
  refine ⟨?_, ?_, ?_, hvc_swap, by linarith [hvc_swap]⟩
  · rw [sinusoidal_current, sinusoidal_current, hpi, Real.sin_add_pi]
    ring
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s θ (φ + Real.pi) hr hs,
        polar_phase_correction q K r s θ φ hr hs, hpi, Real.cos_add_pi]
    ring
  · rw [sinusoidal_current, sinusoidal_current]
    ring

/-- Quarter-period (`t = π/2`) population inversion (`16` and `1`) and voltage-correction
reversal (`+15/4`) of `(resonant 1 4, resonant 4 1)` with conserved total population `17`,
together with `(1, 5)` initial population ratio `1 : 25` and voltage correction `-24 / 5`. -/
theorem jos_dyn_s1007_resonant_four_to_one_inversion_and_five_to_one_imbalance_matches_derived :
    population (resonant 1 4 (Real.pi / 2)) = 16 ∧
    population (resonant 4 1 (Real.pi / 2)) = 1 ∧
    voltageCorrection 1 1 (resonant 1 4 (Real.pi / 2)) (resonant 4 1 (Real.pi / 2)) = 15 / 4 ∧
    voltageCorrection 1 1 (resonant 1 4 0) (resonant 4 1 0) +
      voltageCorrection 1 1 (resonant 1 4 (Real.pi / 2)) (resonant 4 1 (Real.pi / 2)) = 0 ∧
    (∀ t : ℝ, population (resonant 1 4 t) + population (resonant 4 1 t) = 17) ∧
    population (resonant 1 5 0) = 1 ∧
    population (resonant 5 1 0) = 25 ∧
    voltageCorrection 1 1 (resonant 1 5 0) (resonant 5 1 0) = -24 / 5 := by
  have hr14_pi2 : resonant 1 4 (Real.pi / 2) = 4 * I := by
    simp [resonant, Real.cos_pi_div_two, Real.sin_pi_div_two]
    ring
  have hr41_pi2 : resonant 4 1 (Real.pi / 2) = I := by
    simp [resonant, Real.cos_pi_div_two, Real.sin_pi_div_two]
  have hr15_0 : resonant 1 5 0 = 1 := by
    simp [resonant]
  have hr51_0 : resonant 5 1 0 = 5 := by
    simp [resonant]
  have hpop14_pi2 : population (resonant 1 4 (Real.pi / 2)) = 16 := by
    rw [hr14_pi2]; norm_num [population, normSq_apply]
  have hpop41_pi2 : population (resonant 4 1 (Real.pi / 2)) = 1 := by
    rw [hr41_pi2]; norm_num [population, normSq_apply]
  have hvc14_pi2 : voltageCorrection 1 1
      (resonant 1 4 (Real.pi / 2)) (resonant 4 1 (Real.pi / 2)) = 15 / 4 := by
    rw [hr14_pi2, hr41_pi2]
    norm_num [voltageCorrection, coherence, population, normSq_apply]
  have hs1003 := jos_dyn_s1003_resonant_three_to_one_inversion_and_four_to_one_imbalance_matches_derived
  refine ⟨hpop14_pi2, hpop41_pi2, hvc14_pi2, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hs1003.2.2.2.2.2.2.2, hvc14_pi2]; norm_num
  · intro t
    rw [total_population_conserved (resonant_solution 1 4) t 0,
        hs1003.2.2.2.2.2.1, hs1003.2.2.2.2.2.2.1]
    norm_num
  · rw [hr15_0]; norm_num [population, normSq_apply]
  · rw [hr51_0]; norm_num [population, normSq_apply]
  · rw [hr15_0, hr51_0]; norm_num [voltageCorrection, coherence, population, normSq_apply]

/-- Full-turn phase periodicity `φ ↦ φ + 2π`, simultaneous half-turn phase shift
`(θ, φ) ↦ (θ + π, φ + π)`, and simultaneous amplitude negation `(r, s) ↦ (-r, -s)` leave
both `transferCurrent` and `voltageCorrection` invariant. -/
theorem jos_dyn_s1011_polar_qtr_matches_derived
    (h q K r s θ φ : ℝ) (hr : r ≠ 0) (hs : s ≠ 0) :
    transferCurrent h K (polar r θ) (polar s (φ + 2 * Real.pi)) =
      transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar r θ) (polar s (φ + 2 * Real.pi)) =
      voltageCorrection q K (polar r θ) (polar s φ) ∧
    transferCurrent h K (polar r (θ + Real.pi)) (polar s (φ + Real.pi)) =
      transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar r (θ + Real.pi)) (polar s (φ + Real.pi)) =
      voltageCorrection q K (polar r θ) (polar s φ) ∧
    transferCurrent h K (polar (-r) θ) (polar (-s) φ) =
      transferCurrent h K (polar r θ) (polar s φ) ∧
    voltageCorrection q K (polar (-r) θ) (polar (-s) φ) =
      voltageCorrection q K (polar r θ) (polar s φ) := by
  have h2pi : (φ + 2 * Real.pi) - θ = (φ - θ) + 2 * Real.pi := by ring
  have hboth : (φ + Real.pi) - (θ + Real.pi) = φ - θ := by ring
  have hnr : -r ≠ 0 := neg_ne_zero.mpr hr
  have hns : -s ≠ 0 := neg_ne_zero.mpr hs
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [sinusoidal_current, sinusoidal_current, h2pi, Real.sin_add_two_pi]
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s θ (φ + 2 * Real.pi) hr hs,
        polar_phase_correction q K r s θ φ hr hs, h2pi, Real.cos_add_two_pi]
  · rw [sinusoidal_current, sinusoidal_current, hboth]
  · unfold voltageCorrection
    rw [polar_phase_correction q K r s (θ + Real.pi) (φ + Real.pi) hr hs,
        polar_phase_correction q K r s θ φ hr hs, hboth]
  · rw [sinusoidal_current, sinusoidal_current]
    ring
  · unfold voltageCorrection
    rw [polar_phase_correction q K (-r) (-s) θ φ hnr hns,
        polar_phase_correction q K r s θ φ hr hs]
    field_simp [hr, hs, hnr, hns]

/-- Quarter-period (`t = π/2`) population inversion (`25` and `1`) and voltage-correction
reversal (`+24/5`) of `(resonant 1 5, resonant 5 1)` with conserved total population `26`,
together with `(1, 6)` initial population ratio `1 : 36` and voltage correction `-35 / 6`. -/
theorem jos_dyn_s1011_res_five_matches_derived :
    population (resonant 1 5 (Real.pi / 2)) = 25 ∧
    population (resonant 5 1 (Real.pi / 2)) = 1 ∧
    voltageCorrection 1 1 (resonant 1 5 (Real.pi / 2)) (resonant 5 1 (Real.pi / 2)) = 24 / 5 ∧
    voltageCorrection 1 1 (resonant 1 5 0) (resonant 5 1 0) +
      voltageCorrection 1 1 (resonant 1 5 (Real.pi / 2)) (resonant 5 1 (Real.pi / 2)) = 0 ∧
    (∀ t : ℝ, population (resonant 1 5 t) + population (resonant 5 1 t) = 26) ∧
    population (resonant 1 6 0) = 1 ∧
    population (resonant 6 1 0) = 36 ∧
    voltageCorrection 1 1 (resonant 1 6 0) (resonant 6 1 0) = -35 / 6 := by
  have hr15_pi2 : resonant 1 5 (Real.pi / 2) = 5 * I := by
    simp [resonant, Real.cos_pi_div_two, Real.sin_pi_div_two]
    ring
  have hr51_pi2 : resonant 5 1 (Real.pi / 2) = I := by
    simp [resonant, Real.cos_pi_div_two, Real.sin_pi_div_two]
  have hr16_0 : resonant 1 6 0 = 1 := by
    simp [resonant]
  have hr61_0 : resonant 6 1 0 = 6 := by
    simp [resonant]
  have hpop15_pi2 : population (resonant 1 5 (Real.pi / 2)) = 25 := by
    rw [hr15_pi2]; norm_num [population, normSq_apply]
  have hpop51_pi2 : population (resonant 5 1 (Real.pi / 2)) = 1 := by
    rw [hr51_pi2]; norm_num [population, normSq_apply]
  have hvc15_pi2 : voltageCorrection 1 1
      (resonant 1 5 (Real.pi / 2)) (resonant 5 1 (Real.pi / 2)) = 24 / 5 := by
    rw [hr15_pi2, hr51_pi2]
    norm_num [voltageCorrection, coherence, population, normSq_apply]
  have hs1007 := jos_dyn_s1007_resonant_four_to_one_inversion_and_five_to_one_imbalance_matches_derived
  refine ⟨hpop15_pi2, hpop51_pi2, hvc15_pi2, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hs1007.2.2.2.2.2.2.2, hvc15_pi2]; norm_num
  · intro t
    rw [total_population_conserved (resonant_solution 1 5) t 0,
        hs1007.2.2.2.2.2.1, hs1007.2.2.2.2.2.2.1]
    norm_num
  · rw [hr16_0]; norm_num [population, normSq_apply]
  · rw [hr61_0]; norm_num [population, normSq_apply]
  · rw [hr16_0, hr61_0]; norm_num [voltageCorrection, coherence, population, normSq_apply]

#check jos_dyn_s1003_polar_supplement_phase_reflection_and_equal_radius_matches_derived
#check jos_dyn_s1003_resonant_three_to_one_inversion_and_four_to_one_imbalance_matches_derived
#check jos_dyn_s1007_polar_half_turn_phase_shift_and_amplitude_inversion_matches_derived
#check jos_dyn_s1007_resonant_four_to_one_inversion_and_five_to_one_imbalance_matches_derived
#check jos_dyn_s1011_polar_qtr_matches_derived
#check jos_dyn_s1011_res_five_matches_derived

end PhysProof.Validation.JosephsonDynamicsBridge

assert_pure_kernel PhysProof.Validation.JosephsonDynamicsBridge.calibrated_voltage
assert_pure_kernel PhysProof.Validation.JosephsonDynamicsBridge.bare_voltage_error_bound
assert_pure_kernel PhysProof.Validation.JosephsonDynamicsBridge.balanced_voltage
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel populated_bare_voltage_counterexample
assert_pure_kernel PhysProof.Validation.JosephsonDynamicsBridge.polar_voltage_correction_bound
assert_pure_kernel PhysProof.Validation.JosephsonDynamicsBridge.josephson_balanced_voltage_matches_derived
assert_pure_kernel PhysProof.Validation.JosephsonDynamicsBridge.josephson_imbalance_correction_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_w7_resonant_balanced_transfer_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_w7_polar_imbalance_bound_saturation_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s989_polar_quadrature_max_current_zero_correction_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s989_mode_swap_antisymmetry_and_conserved_norm_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s991_polar_pythagorean_invariant_and_antiphase_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s991_resonant_quarter_period_swap_and_carrier_scaling_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s995_polar_amplitude_scale_invariance_and_phase_parity_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s995_resonant_half_period_revival_and_coupling_linearity_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s999_polar_global_gauge_invariance_and_quadrature_shift_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s999_resonant_full_period_and_imbalance_hierarchy_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s1003_polar_supplement_phase_reflection_and_equal_radius_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s1003_resonant_three_to_one_inversion_and_four_to_one_imbalance_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s1007_polar_half_turn_phase_shift_and_amplitude_inversion_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s1007_resonant_four_to_one_inversion_and_five_to_one_imbalance_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s1011_polar_qtr_matches_derived
open PhysProof.Validation.JosephsonDynamicsBridge in
assert_pure_kernel jos_dyn_s1011_res_five_matches_derived


