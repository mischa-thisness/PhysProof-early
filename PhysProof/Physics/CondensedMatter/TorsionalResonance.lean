/- @dashboard
id: torsional_resonance
label: Force gradient to torsional resonance
domain: condensed_matter
phase: 10
difficulty: medium
blocks: casimir_resonance_bridge
blockedBy:
desc: Derives effective stiffness from signed force and displacement, then harmonic frequency and a controlled linear approximation.
relevance: A torsional frequency measures a local force gradient; absolute force and material predictions need separate calibration.
ref: Decca et al. (2003), equation 2
url: https://arxiv.org/abs/quant-ph/0306136
-/

/- PLAIN
An oscillator responds to how the force changes when it moves. A constant
force shifts its balance point but does not change its small-motion frequency.
We compute that frequency from the torque and quantify the error in replacing
the square root by a straight line.
confidence: 94
breaks: This is a balanced, undamped linear model; finite-amplitude force curvature, damping, material response and apparatus calibration are separate.
-/

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
Signed force F acts along increasing separation, so attractive F is negative.
Positive angle reduces separation as z-b*x; its generalized torque is -b*F.
The constant torque at equilibrium is balanced independently. Differentiating
that actual force composition gives tangent stiffness k-b^2*F'(z).

The harmonic law below is exact for affine force and for the tangent linear
model, not for arbitrary finite-amplitude nonlinear motion. Decca et al.,
arXiv quant-ph/0306136v2, Eq.2 uses the first-order frequency relation with
high-Q and small-amplitude assumptions. Their force is sphere-plane; the
force-gradient-to-pressure/PFA step is not asserted here. No empirical number
or uncertainty is introduced, and the QFT force law is not derived.
-/

set_option autoImplicit false
set_option linter.style.longLine false
noncomputable section
namespace PhysProof.TorsionalResonance

def torque (k b z : ℝ) (F : ℝ → ℝ) (x : ℝ) : ℝ :=
  -k*x - b*(F (z-b*x) - F z)

def stiffness (k b g : ℝ) : ℝ := k-b^2*g

theorem torque_derivative (k b z g : ℝ) (F : ℝ → ℝ) (hF : HasDerivAt F g z) :
    HasDerivAt (torque k b z F) (-stiffness k b g) 0 := by
  have hz : HasDerivAt (fun x : ℝ => z-b*x) (-b) 0 := by
    convert (hasDerivAt_const 0 z).sub ((hasDerivAt_id 0).const_mul b) using 1 <;>
      first | rfl | simp
  have hc := (show HasDerivAt F g (z-b*0) by simpa using hF).comp 0 hz
  have h := ((hasDerivAt_id (0 : ℝ)).const_mul (-k)).sub
    ((hc.sub_const (F z)).const_mul b)
  convert h using 1 <;> first | rfl | (simp [torque, stiffness]; ring)

def affineForce (F0 g : ℝ) (z : ℝ) : ℝ := F0+g*z

theorem affine_force_derivative (F0 g z : ℝ) : HasDerivAt (affineForce F0 g) g z := by
  convert ((hasDerivAt_id z).const_mul g).const_add F0 using 1 <;>
    first | rfl | simp [affineForce]

theorem affine_torque (k b z F0 g x : ℝ) :
    torque k b z (affineForce F0 g) x = -stiffness k b g*x := by
  unfold torque affineForce stiffness
  ring

/-- Explicit inertial ODE, with velocity a separate differentiable state variable. -/
def OscillatorAt (I K : ℝ) (x v : ℝ → ℝ) (t : ℝ) : Prop :=
  HasDerivAt x (v t) t ∧ HasDerivAt v (-(K/I)*x t) t

def mode (A w : ℝ) (t : ℝ) : ℝ := A*Real.cos (w*t)
def modeVelocity (A w : ℝ) (t : ℝ) : ℝ := -A*w*Real.sin (w*t)

theorem mode_derivative (A w t : ℝ) : HasDerivAt (mode A w) (modeVelocity A w t) t := by
  have h := (((hasDerivAt_id t).const_mul w).cos).const_mul A
  convert h using 1 <;> first | rfl | (simp [mode, modeVelocity]; ring)

theorem mode_velocity_derivative (A w t : ℝ) :
    HasDerivAt (modeVelocity A w) (-w^2*mode A w t) t := by
  have h := (((hasDerivAt_id t).const_mul w).sin).const_mul (-A*w)
  convert h using 1 <;> first | rfl | (simp [mode, modeVelocity]; ring)

def frequency (I K : ℝ) : ℝ := Real.sqrt (K/I)

theorem frequency_sq (I K : ℝ) (hI : 0 < I) (hK : 0 ≤ K) :
    (frequency I K)^2 = K/I := Real.sq_sqrt (div_nonneg hK (le_of_lt hI))

/-- Actual sinusoidal solutions inhabit the positive-stiffness linear model. -/
theorem harmonic_solution (I K A t : ℝ) (hI : 0 < I) (hK : 0 ≤ K) :
    OscillatorAt I K (mode A (frequency I K)) (modeVelocity A (frequency I K)) t := by
  refine ⟨mode_derivative _ _ _, ?_⟩
  simpa only [frequency_sq I K hI hK] using mode_velocity_derivative A (frequency I K) t

/-- The equation determines a nonzero harmonic mode's frequency, not just its definition. -/
theorem harmonic_frequency_forced (I K A w : ℝ) (hA : A ≠ 0)
    (h : OscillatorAt I K (mode A w) (modeVelocity A w) 0) : w^2 = K/I := by
  have he := (mode_velocity_derivative A w 0).unique h.2
  simp [mode] at he
  exact he.resolve_right hA

theorem no_oscillation_nonpositive (I K A w : ℝ) (hI : 0 < I) (hK : K ≤ 0)
    (hA : A ≠ 0) (hw : 0 < w) :
    ¬ OscillatorAt I K (mode A w) (modeVelocity A w) 0 := by
  intro h
  have he := harmonic_frequency_forced I K A w hA h
  have hn := div_nonpos_of_nonpos_of_nonneg hK (le_of_lt hI)
  nlinarith [sq_pos_of_pos hw]

def perturbation (k b g : ℝ) : ℝ := b^2*g/k

/-- The exact dimensionless frequency ratio of the stable tangent oscillator. -/
theorem frequency_ratio (I k b g : ℝ) (hI : 0 < I) (hk : 0 < k)
    (hK : 0 ≤ stiffness k b g) :
    frequency I (stiffness k b g) / frequency I k = Real.sqrt (1-perturbation k b g) := by
  have h0 : 0 < frequency I k := Real.sqrt_pos.mpr (div_pos hk hI)
  have hsq0 := frequency_sq I k hI (le_of_lt hk)
  have hsq1 := frequency_sq I (stiffness k b g) hI hK
  have hx : 0 ≤ 1-perturbation k b g := by
    have hh := div_nonneg hK (le_of_lt hk)
    convert hh using 1
    unfold stiffness perturbation
    field_simp
    <;> ring
  have hs := Real.sq_sqrt hx
  have he : (frequency I (stiffness k b g) / frequency I k)^2 =
      1-perturbation k b g := by
    rw [div_pow, hsq0, hsq1]
    unfold stiffness perturbation
    field_simp
    <;> ring
  have ha : 0 ≤ frequency I (stiffness k b g) / frequency I k :=
    div_nonneg (Real.sqrt_nonneg _) (le_of_lt h0)
  exact (sq_eq_sq₀ ha (Real.sqrt_nonneg _)).mp (he.trans hs.symm)

/-- Exact signed remainder, making the first-order approximation auditable. -/
theorem sqrt_remainder_identity (x : ℝ) (hx : x ≤ 1) :
    1-x/2-Real.sqrt (1-x) = x^2/(2*(1+Real.sqrt (1-x))^2) := by
  have hs := Real.sq_sqrt (show 0 ≤ 1-x by linarith)
  have hn := Real.sqrt_nonneg (1-x)
  have hd : 1+Real.sqrt (1-x) ≠ 0 := by positivity
  field_simp
  nlinarith [sq_nonneg (Real.sqrt (1-x)-1)]

/-- Uniform error bounds on a stable softening perturbation; zero is included. -/
theorem sqrt_remainder_bounds (x : ℝ) (hx : 0 ≤ x) (hx1 : x ≤ 1) :
    x^2/8 ≤ 1-x/2-Real.sqrt (1-x) ∧
      1-x/2-Real.sqrt (1-x) ≤ x^2/2 := by
  rw [sqrt_remainder_identity x hx1]
  have hs : 0 ≤ Real.sqrt (1-x) := Real.sqrt_nonneg _
  have hu : Real.sqrt (1-x) ≤ 1 := (Real.sqrt_le_iff).mpr ⟨by norm_num, by linarith⟩
  have hd : 0 < 2*(1+Real.sqrt (1-x))^2 := by positivity
  constructor
  · apply (le_div_iff₀ hd).mpr
    nlinarith [mul_nonneg (sq_nonneg x) (show 0 ≤ 4-(1+Real.sqrt (1-x))^2 by nlinarith)]
  · apply (div_le_iff₀ hd).mpr
    nlinarith [mul_nonneg (sq_nonneg x) (show 0 ≤ (1+Real.sqrt (1-x))^2-1 by nlinarith)]

def inferredGradient (I k b w : ℝ) : ℝ := (k-I*w^2)/b^2

theorem gradient_recovered (I k b g : ℝ) (hI : 0 < I) (hb : b ≠ 0)
    (hK : 0 ≤ stiffness k b g) :
    inferredGradient I k b (frequency I (stiffness k b g)) = g := by
  rw [inferredGradient, frequency_sq I (stiffness k b g) hI hK]
  unfold stiffness
  field_simp
  <;> ring

/-- A constant signed force is canceled by equilibrium balance and produces no shift. -/
theorem constant_force_control (k b z F0 x : ℝ) :
    torque k b z (fun _ => F0) x = -k*x ∧ stiffness k b 0 = k := by
  simp [torque, stiffness]

/-- Different absolute forces have exactly the same torque increments and dynamics. -/
theorem force_offset_unidentifiable (k b z F0 C g x : ℝ) :
    torque k b z (affineForce (F0+C) g) x = torque k b z (affineForce F0 g) x := by
  rw [affine_torque, affine_torque]

theorem large_perturbation_control :
    Real.sqrt (1-(3/4 : ℝ)) = 1/2 ∧
    1-(3/4 : ℝ)/2-Real.sqrt (1-(3/4 : ℝ)) = 1/8 ∧
    (1/100 : ℝ) < 1/8 := by norm_num

theorem populated_stable_control :
    stiffness 4 1 3 = 1 ∧ frequency 1 (stiffness 4 1 3) = 1 ∧
    (∀ t, OscillatorAt 1 (stiffness 4 1 3) (mode 1 1) (modeVelocity 1 1) t) := by
  have hf : frequency 1 (stiffness 4 1 3) = 1 := by norm_num [stiffness, frequency]
  refine ⟨by norm_num [stiffness], hf, ?_⟩
  intro t
  convert harmonic_solution 1 (stiffness 4 1 3) 1 t (by norm_num) (by norm_num [stiffness]) using 1 <;> rw [hf]

example : mode 1 1 0 = 1 := by simp [mode]
#check torque_derivative
#check harmonic_frequency_forced
#check sqrt_remainder_bounds
assert_pure_kernel torque_derivative
assert_pure_kernel affine_torque
assert_pure_kernel harmonic_solution
assert_pure_kernel harmonic_frequency_forced
assert_pure_kernel no_oscillation_nonpositive
assert_pure_kernel frequency_ratio
assert_pure_kernel sqrt_remainder_identity
assert_pure_kernel sqrt_remainder_bounds
assert_pure_kernel gradient_recovered
assert_pure_kernel constant_force_control
assert_pure_kernel force_offset_unidentifiable
assert_pure_kernel large_perturbation_control
assert_pure_kernel populated_stable_control

end PhysProof.TorsionalResonance
