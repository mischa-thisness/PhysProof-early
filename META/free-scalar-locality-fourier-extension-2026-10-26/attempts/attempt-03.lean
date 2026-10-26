import Mathlib.Analysis.Fourier.AddCircleMulti
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Calculus.SmoothSeries
import Mathlib.Analysis.Analytic.IsolatedZeros
import PhysProof.Util.AssertPureKernel

/-!
# Joint Fourier extension from uniformly bounded periodic strips

The one-variable strip data are earned independently of the joint Fourier sum.
Contour shifting fixes both the Fourier normalization and the sign of the decay.
-/

noncomputable section
open Complex Set MeasureTheory Topology
open scoped Interval

namespace PhysProof.UniformStripFourierExtension

/-- Closed horizontal strip used for the one-variable contour shift. -/
def closedStrip (σ : ℝ) : Set ℂ := {z | |z.im| ≤ σ}

/-- The entire character extending the normalized unit-circle character. -/
def character (k : ℤ) (z : ℂ) : ℂ :=
  Complex.exp (2 * Real.pi * I * k * z)

theorem character_real (k : ℤ) (t : ℝ) :
    character k t = fourier k (t : UnitAddCircle) := by
  rw [fourier_coe_apply]
  simp [character]

theorem character_periodic (k : ℤ) : Function.Periodic (character k) 1 := by
  intro z
  rw [character, show 2 * (Real.pi : ℂ) * I * k * (z + 1) =
    2 * (Real.pi : ℂ) * I * k * z + k * (2 * (Real.pi : ℂ) * I) by ring,
    Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]
  rfl

theorem differentiable_character (k : ℤ) : Differentiable ℂ (character k) := by
  unfold character
  fun_prop

theorem norm_character (k : ℤ) (z : ℂ) :
    ‖character k z‖ = Real.exp (-(2 * Real.pi) * k * z.im) := by
  rw [character, Complex.norm_exp]
  congr 1
  simp [Complex.mul_re, Complex.mul_im]

/-- The normalization is integration over a unit interval, with no extra factor. -/
def coefficient (F : ℂ → ℂ) (k : ℤ) : ℂ :=
  ∫ t : ℝ in 0..1, character (-k) t * F t

/-- The two vertical sides cancel because the integrand has period one. -/
theorem horizontal_integral_eq (F : ℂ → ℂ) (hper : Function.Periodic F 1)
    {σ y : ℝ} (hσ : 0 ≤ σ) (hy : |y| ≤ σ)
    (hF : DifferentiableOn ℂ F (closedStrip σ)) :
    (∫ t : ℝ in 0..1, F t) = ∫ t : ℝ in 0..1, F (t + y * I) := by
  have hr : [[(0 : ℂ).re, (1 + (y : ℂ) * I).re]] ×ℂ
      [[(0 : ℂ).im, (1 + (y : ℂ) * I).im]] ⊆ closedStrip σ := by
    intro z hz
    have hz' : z.im ∈ [[0, y]] := by simpa using hz.2
    have hyy := abs_le.mp hy
    change |z.im| ≤ σ
    rcases Set.mem_uIcc.mp hz' with hz' | hz'
    · exact abs_le.mpr ⟨(neg_nonpos.mpr hσ).trans hz'.1, hz'.2.trans hyy.2⟩
    · exact abs_le.mpr ⟨hyy.1.trans hz'.1, hz'.2.trans hσ⟩
  have h := Complex.integral_boundary_rect_eq_zero_of_differentiableOn F 0
    (1 + (y : ℂ) * I) (hF.mono hr)
  have hv : (fun t : ℝ => F (1 + (t : ℂ) * I)) =
      (fun t : ℝ => F ((t : ℂ) * I)) := by
    funext t
    simpa [add_comm] using hper ((t : ℂ) * I)
  simp only [zero_re, zero_im, add_re, one_re, mul_re, ofReal_re, I_re,
    ofReal_im, I_im, ofReal_one, ofReal_zero, mul_zero, sub_zero, add_zero, add_im, one_im,
    mul_im, mul_one, zero_add] at h
  rw [hv] at h
  simpa only [zero_mul, add_zero, add_sub_cancel_right, sub_eq_zero] using h

/-- The shifted integral is the same Fourier coefficient, including its complex phase. -/
theorem coefficient_eq_shift (F : ℂ → ℂ) (hper : Function.Periodic F 1)
    {σ y : ℝ} (hσ : 0 ≤ σ) (hy : |y| ≤ σ)
    (hF : DifferentiableOn ℂ F (closedStrip σ)) (k : ℤ) :
    coefficient F k = ∫ t : ℝ in 0..1,
      character (-k) (t + y * I) * F (t + y * I) := by
  exact horizontal_integral_eq (fun z => character (-k) z * F z)
    ((character_periodic (-k)).mul hper) hσ hy
    ((differentiable_character (-k)).differentiableOn.mul hF)

/-- Moving opposite to the frequency gives exponential Fourier decay. -/
theorem norm_coefficient_le (F : ℂ → ℂ) (hper : Function.Periodic F 1)
    {σ C : ℝ} (hσ : 0 ≤ σ)
    (hF : DifferentiableOn ℂ F (closedStrip σ))
    (hb : ∀ z ∈ closedStrip σ, ‖F z‖ ≤ C) (k : ℤ) :
    ‖coefficient F k‖ ≤ C * Real.exp (-(2 * Real.pi) * σ * |(k : ℝ)|) := by
  have hs (y : ℝ) (hy : |y| ≤ σ) :
      ‖coefficient F k‖ ≤ C * Real.exp ((2 * Real.pi) * k * y) := by
    rw [coefficient_eq_shift F hper hσ hy hF k]
    have h := intervalIntegral.norm_integral_le_of_norm_le_const
      (a := (0 : ℝ)) (b := 1) (C := C * Real.exp ((2 * Real.pi) * k * y))
      (f := fun t : ℝ => character (-k) (t + y * I) * F (t + y * I))
      (fun t _ => by
        rw [norm_mul, norm_character]
        have hz : (t : ℂ) + y * I ∈ closedStrip σ := by
          simpa [closedStrip] using hy
        have he : -(2 * Real.pi) * ((-k : ℤ) : ℝ) *
            ((t : ℂ) + y * I).im = (2 * Real.pi) * k * y := by simp
        rw [he]
        simpa [mul_comm] using mul_le_mul_of_nonneg_left (hb _ hz)
          (Real.exp_nonneg ((2 * Real.pi) * k * y)))
    simpa using h
  by_cases hk : 0 ≤ (k : ℝ)
  · have h := hs (-σ) (by simp [abs_of_nonneg hσ])
    simpa [abs_of_nonneg hk, mul_comm, mul_left_comm, mul_assoc] using h
  · have h := hs σ (by simp [abs_of_nonneg hσ])
    simpa [abs_of_neg (lt_of_not_ge hk), mul_comm, mul_left_comm, mul_assoc] using h

#check norm_coefficient_le
example : character 0 0 = 1 := by simp [character]

assert_pure_kernel closedStrip
assert_pure_kernel character
assert_pure_kernel character_real
assert_pure_kernel character_periodic
assert_pure_kernel differentiable_character
assert_pure_kernel norm_character
assert_pure_kernel coefficient
assert_pure_kernel horizontal_integral_eq
assert_pure_kernel coefficient_eq_shift
assert_pure_kernel norm_coefficient_le
#print axioms horizontal_integral_eq
#print axioms norm_coefficient_le

end PhysProof.UniformStripFourierExtension
