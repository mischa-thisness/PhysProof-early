/- @dashboard
id: torsional_calibration
label: Torsional calibration error propagation
domain: condensed_matter
phase: 10
difficulty: medium
blocks: casimir_calibration_bridge
blockedBy: torsional_resonance
desc: Bounds gradient error from four calibrated inputs and a positive lever floor.
relevance: A resonance determines a gradient only with calibrated inertia, stiffness and geometry.
ref: Decca et al. (2003), equation 2 and calibration paragraph
url: https://arxiv.org/html/quant-ph/0306136v2
-/

/- PLAIN
A clock reading does not determine the strength of a spring unless the moving
mass and geometry are known. We track how four bounded calibration errors
change a torsional force-gradient estimate. A small lever arm amplifies errors.
confidence: 95
breaks: Tolerances exclude damping, nonlinear motion, material response and statistical coverage.
-/

import PhysProof.Physics.CondensedMatter.TorsionalResonance

/-!
This is deterministic propagation through the inverse of the predecessor's
undamped tangent oscillator, not a probabilistic uncertainty prescription.
Decca et al., quant-ph/0306136v2 Eq.2 and its following paragraph calibrate
constants electrostatically and use a first-order, high-Q, small-amplitude
readout. Their fitted combinations and experimental errors do not supply the
four independent error bounds assumed here. No independence of random errors
is needed or claimed; joint deterministic bounds suffice. Angular frequency
is used throughout, so a frequency in Hz must first be multiplied by 2π.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.TorsionalCalibration
open TorsionalResonance

structure Readout where
  inertia : ℝ
  spring : ℝ
  lever : ℝ
  omega : ℝ

structure Tolerance where
  inertia : ℝ
  spring : ℝ
  lever : ℝ
  omega : ℝ
  inertia_nonneg : 0 ≤ inertia
  spring_nonneg : 0 ≤ spring
  lever_nonneg : 0 ≤ lever
  omega_nonneg : 0 ≤ omega

def Within (nominal actual : Readout) (e : Tolerance) : Prop :=
  |actual.inertia-nominal.inertia| ≤ e.inertia ∧
  |actual.spring-nominal.spring| ≤ e.spring ∧
  |actual.lever-nominal.lever| ≤ e.lever ∧
  |actual.omega-nominal.omega| ≤ e.omega

def numerator (c : Readout) : ℝ := c.spring-c.inertia*c.omega^2
def gradient (c : Readout) : ℝ := inferredGradient c.inertia c.spring c.lever c.omega

def numeratorError (c : Readout) (e : Tolerance) : ℝ :=
  e.spring+e.inertia*(|c.omega|+e.omega)^2+
    |c.inertia| * e.omega*(2*|c.omega|+e.omega)

def errorBound (c : Readout) (e : Tolerance) (m : ℝ) : ℝ :=
  numeratorError c e/m^2+
    |numerator c| * e.lever*(2*|c.lever|+e.lever)/m^4

#check Readout
#check Within
#check errorBound

lemma abs_perturbed (x y δ : ℝ) (h : |y - x| ≤ δ) : |y| ≤ |x|+δ := by
  calc
    |y| = |x+(y-x)| := by ring_nf
    _ ≤ |x|+|y - x| := abs_add_le _ _
    _ ≤ |x|+δ := by linarith

/-- Finite error, including its quadratic term, not a first-order derivative estimate. -/
theorem square_error (x y δ : ℝ) (hδ : 0 ≤ δ) (h : |y - x| ≤ δ) :
    |y^2-x^2| ≤ δ*(2*|x|+δ) := by
  have hs : |y+x| ≤ 2*|x|+δ := by
    calc
      |y+x| ≤ |y|+|x| := abs_add_le _ _
      _ ≤ 2*|x|+δ := by linarith [abs_perturbed x y δ h]
  calc
    |y^2-x^2| = |y - x| * |y+x| := by rw [← abs_mul]; congr 1; ring
    _ ≤ δ*(2*|x|+δ) := mul_le_mul h hs (abs_nonneg _) hδ

theorem numerator_error (c a : Readout) (e : Tolerance) (h : Within c a e) :
    |numerator a-numerator c| ≤ numeratorError c e := by
  rcases h with ⟨hI,hk,_,hw⟩
  have hwsq : |a.omega^2| ≤ (|c.omega|+e.omega)^2 := by
    rw [abs_of_nonneg (sq_nonneg _)]
    have hh := abs_perturbed c.omega a.omega e.omega hw
    nlinarith [sq_abs a.omega, abs_nonneg a.omega,
      abs_nonneg c.omega, e.omega_nonneg]
  have h1 : |(a.inertia-c.inertia)*a.omega^2| ≤
      e.inertia*(|c.omega|+e.omega)^2 := by
    rw [abs_mul]
    exact mul_le_mul hI hwsq (abs_nonneg _) e.inertia_nonneg
  have h2 : |c.inertia*(a.omega^2-c.omega^2)| ≤
      |c.inertia| * e.omega*(2*|c.omega|+e.omega) := by
    rw [abs_mul, mul_assoc]
    exact mul_le_mul_of_nonneg_left
      (square_error c.omega a.omega e.omega e.omega_nonneg hw) (abs_nonneg _)
  calc
    |numerator a-numerator c| =
        |(a.spring-c.spring)-((a.inertia-c.inertia)*a.omega^2+
          c.inertia*(a.omega^2-c.omega^2))| := by unfold numerator; congr 1; ring
    _ ≤ |a.spring-c.spring|+|(a.inertia-c.inertia)*a.omega^2+
        c.inertia*(a.omega^2-c.omega^2)| := abs_sub _ _
    _ ≤ |a.spring-c.spring|+(|(a.inertia-c.inertia)*a.omega^2|+
        |c.inertia*(a.omega^2-c.omega^2)|) := by gcongr; exact abs_add_le _ _
    _ ≤ numeratorError c e := by unfold numeratorError; linarith

lemma lever_floor (c a : Readout) (e : Tolerance) (h : Within c a e) :
    c.lever-e.lever ≤ c.lever ∧ c.lever-e.lever ≤ a.lever := by
  have hh := (abs_le.mp h.2.2.1).1
  constructor <;> linarith [e.lever_nonneg]

/-- Exact decomposition separating numerator uncertainty from lever denominator uncertainty. -/
theorem gradient_difference (c a : Readout) (hc : c.lever ≠ 0) (ha : a.lever ≠ 0) :
    gradient a-gradient c = (numerator a-numerator c)/a.lever^2+
      numerator c*(c.lever^2-a.lever^2)/(a.lever^2*c.lever^2) := by
  unfold gradient inferredGradient numerator
  field_simp
  ring

/-- All four errors propagate, without independent/Gaussian noise assumptions. -/
theorem calibration_error (c a : Readout) (e : Tolerance) (m : ℝ)
    (h : Within c a e) (hm : 0 < m) (hc : m ≤ c.lever) (ha : m ≤ a.lever) :
    |gradient a-gradient c| ≤ errorBound c e m := by
  have hc0 : 0 < c.lever := lt_of_lt_of_le hm hc
  have ha0 : 0 < a.lever := lt_of_lt_of_le hm ha
  have hms : 0 < m^2 := sq_pos_of_pos hm
  have hcs : m^2 ≤ c.lever^2 := by nlinarith
  have has : m^2 ≤ a.lever^2 := by nlinarith
  have hprod : m^4 ≤ a.lever^2*c.lever^2 := by
    nlinarith [mul_le_mul has hcs (sq_nonneg _) (sq_nonneg a.lever)]
  have hel := e.lever_nonneg
  have hn := numerator_error c a e h
  have hb : |c.lever^2-a.lever^2| ≤ e.lever*(2*|c.lever|+e.lever) := by
    rw [abs_sub_comm]
    exact square_error c.lever a.lever e.lever e.lever_nonneg h.2.2.1
  have hN : 0 ≤ numeratorError c e := le_trans (abs_nonneg _) hn
  rw [gradient_difference c a (ne_of_gt hc0) (ne_of_gt ha0)]
  calc
    _ ≤ |(numerator a-numerator c)/a.lever^2|+
        |numerator c*(c.lever^2-a.lever^2)/(a.lever^2*c.lever^2)| := abs_add_le _ _
    _ = |numerator a-numerator c|/a.lever^2+
        |numerator c| * |c.lever^2-a.lever^2|/(a.lever^2*c.lever^2) := by
      rw [abs_div, abs_div, abs_mul, abs_of_pos (sq_pos_of_pos ha0),
        abs_of_pos (mul_pos (sq_pos_of_pos ha0) (sq_pos_of_pos hc0))]
    _ ≤ numeratorError c e/a.lever^2+
        (|numerator c| * (e.lever*(2*|c.lever|+e.lever)))/(a.lever^2*c.lever^2) := by
      gcongr
    _ ≤ numeratorError c e/m^2+
        (|numerator c| * (e.lever*(2*|c.lever|+e.lever)))/m^4 := by
      apply add_le_add
      · exact div_le_div_of_nonneg_left hN hms has
      · exact div_le_div_of_nonneg_left (by positivity) (by positivity) hprod
    _ = errorBound c e m := by unfold errorBound; ring

/-- A positive floor follows from nominal calibration and its lever tolerance. -/
theorem calibration_error_certified (c a : Readout) (e : Tolerance)
    (h : Within c a e) (hb : e.lever < c.lever) :
    |gradient a-gradient c| ≤ errorBound c e (c.lever-e.lever) :=
  calibration_error c a e _ h (sub_pos.mpr hb) (lever_floor c a e h).1
    (lever_floor c a e h).2

/-- A zero lever carries no gradient information, even with a nonzero actual gradient. -/
theorem zero_lever_control :
    frequency 1 (stiffness 4 0 3) = frequency 1 (stiffness 4 0 7) ∧
    inferredGradient 1 4 0 2 = 0 ∧ (3 : ℝ) ≠ 7 := by
  norm_num [stiffness, inferredGradient]

/-- Arbitrarily small levers can amplify a stiffness error of size b to size 1/b. -/
theorem small_lever_amplification (b : ℝ) (hb : 0 < b) :
    |(2+b)-(2 : ℝ)| = b ∧
    |inferredGradient 1 (2+b) b 1-inferredGradient 1 2 b 1| = 1/b := by
  constructor
  · simp [abs_of_pos hb]
  · have he : inferredGradient 1 (2+b) b 1-inferredGradient 1 2 b 1 = 1/b := by
      unfold inferredGradient
      field_simp
      ring
    rw [he, abs_of_pos (one_div_pos.mpr hb)]

example : |inferredGradient 1 (2+1/100) (1/100) 1-
    inferredGradient 1 2 (1/100) 1| = (100 : ℝ) := by norm_num [inferredGradient]

#check calibration_error_certified
assert_pure_kernel square_error
assert_pure_kernel numerator_error
assert_pure_kernel gradient_difference
assert_pure_kernel calibration_error
assert_pure_kernel calibration_error_certified
assert_pure_kernel zero_lever_control
assert_pure_kernel small_lever_amplification
end PhysProof.TorsionalCalibration
