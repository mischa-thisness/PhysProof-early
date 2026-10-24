import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import PhysProof.Util.AssertPureKernel

/-!
# The Margolus–Levitin inequality for spectral probability measures

The scalar estimate is the one used in Margolus and Levitin,
*The maximum speed of dynamical evolution*, §2.1, equation (8).
The measure formulation covers continuous as well as discrete spectra.
No orthogonalization bound is included among its premises.
-/

noncomputable section
open MeasureTheory Set
open scoped Topology

namespace PhysProof.Analysis

/-- The area under decreasing cosine exceeds its endpoint rectangle. -/
theorem mul_cos_le_sin_of_nonneg {x : ℝ} (hx : 0 ≤ x) (hxpi : x ≤ Real.pi) :
    x * Real.cos x ≤ Real.sin x := by
  have hmono : MonotoneOn (fun y : ℝ => Real.sin y - y * Real.cos y)
      (Icc 0 Real.pi) := by
    apply monotoneOn_of_hasDerivWithinAt_nonneg (f' := fun y => y * Real.sin y)
      (convex_Icc 0 Real.pi)
    · fun_prop
    · intro y hy
      convert ((Real.hasDerivAt_sin y).sub
        ((hasDerivAt_id y).mul (Real.hasDerivAt_cos y))).hasDerivWithinAt using 1 <;>
        first | rfl | (simp only [id_eq]; ring)
    · intro y hy
      have hy' := interior_subset hy
      have hs := Real.sin_nonneg_of_mem_Icc hy'
      exact mul_nonneg hy'.1 hs
  have h := hmono ⟨le_rfl, Real.pi_pos.le⟩ ⟨hx, hxpi⟩ hx
  simpa using h

/-- The global trigonometric estimate behind the mean-energy speed limit. -/
theorem margolus_levitin_cos_lower_bound {x : ℝ} (hx : 0 ≤ x) :
    1 - 2 / Real.pi * (x + Real.sin x) ≤ Real.cos x := by
  have hp : 0 < Real.pi := Real.pi_pos
  by_cases hhalf : x ≤ Real.pi / 2
  · have hc := Real.one_sub_mul_le_cos hx hhalf
    have hs := Real.sin_nonneg_of_mem_Icc ⟨hx, by linarith⟩
    have hcoef : 0 ≤ 2 / Real.pi := by positivity
    nlinarith [mul_nonneg hcoef hs]
  by_cases hpi : x ≤ Real.pi
  · have hy : 0 ≤ Real.pi - x := by linarith
    have hypi : Real.pi - x ≤ Real.pi := by linarith
    have hrect := mul_cos_le_sin_of_nonneg hy hypi
    have hc := Real.cos_le_one (Real.pi - x)
    have hprod : 0 ≤ (Real.pi / 2 - (Real.pi - x)) *
        (1 - Real.cos (Real.pi - x)) := mul_nonneg (by linarith) (by linarith)
    simp only [Real.cos_pi_sub, Real.sin_pi_sub] at hrect hprod hc
    have hmul : Real.pi * (1 - Real.cos x) ≤ 2 * (x + Real.sin x) := by
      nlinarith
    have hdiv : 1 - Real.cos x ≤ 2 * (x + Real.sin x) / Real.pi :=
      (le_div_iff₀ hp).2 (by nlinarith only [hmul])
    have heq : 2 * (x + Real.sin x) / Real.pi = 2 / Real.pi * (x + Real.sin x) := by ring
    rw [heq] at hdiv
    linarith only [hdiv]
  · have hy : 0 ≤ x - Real.pi := by linarith
    have hs := Real.sin_le hy
    have hc := Real.cos_le_one (x - Real.pi)
    simp only [Real.sin_sub_pi, Real.cos_sub_pi] at hs hc
    have hcoef : 0 ≤ 2 / Real.pi := by positivity
    have h := mul_nonneg hcoef (show 0 ≤ x + Real.sin x - Real.pi by linarith)
    have hcancel : (2 / Real.pi) * Real.pi = 2 := div_mul_cancel₀ 2 hp.ne'
    nlinarith

#check margolus_levitin_cos_lower_bound

assert_pure_kernel mul_cos_le_sin_of_nonneg
assert_pure_kernel margolus_levitin_cos_lower_bound

/-- Sine of an integrable real function is integrable over a finite measure. -/
theorem integrable_sin_of_integrable {α : Type*} [MeasurableSpace α]
    {μ : Measure α} [IsFiniteMeasure μ] {f : α → ℝ} (hf : Integrable f μ) :
    Integrable (fun x => Real.sin (f x)) μ :=
  (integrable_const (1 : ℝ)).mono'
    (Real.continuous_sin.comp_aestronglyMeasurable hf.aestronglyMeasurable)
    (Filter.Eventually.of_forall (fun x => by simpa using Real.abs_sin_le_one (f x)))

/-- Cosine of an integrable real function is integrable over a finite measure. -/
theorem integrable_cos_of_integrable {α : Type*} [MeasurableSpace α]
    {μ : Measure α} [IsFiniteMeasure μ] {f : α → ℝ} (hf : Integrable f μ) :
    Integrable (fun x => Real.cos (f x)) μ :=
  (integrable_const (1 : ℝ)).mono'
    (Real.continuous_cos.comp_aestronglyMeasurable hf.aestronglyMeasurable)
    (Filter.Eventually.of_forall (fun x => by simpa using Real.abs_cos_le_one (f x)))

/-- Integrating the scalar estimate gives the survival-amplitude bound. -/
theorem margolus_levitin_integral_lower_bound {α : Type*} [MeasurableSpace α]
    {μ : Measure α} [IsProbabilityMeasure μ] {f : α → ℝ}
    (hf : Integrable f μ) (hpos : ∀ᵐ x ∂μ, 0 ≤ f x) :
    1 - 2 / Real.pi * ((∫ x, f x ∂μ) + ∫ x, Real.sin (f x) ∂μ) ≤
      ∫ x, Real.cos (f x) ∂μ := by
  have hs := integrable_sin_of_integrable hf
  have hc := integrable_cos_of_integrable hf
  have h := integral_mono_ae
    ((integrable_const (1 : ℝ)).sub ((hf.add hs).const_mul (2 / Real.pi))) hc
    (hpos.mono fun x hx => margolus_levitin_cos_lower_bound hx)
  change (∫ x, 1 - 2 / Real.pi * (f x + Real.sin (f x)) ∂μ) ≤
    ∫ x, Real.cos (f x) ∂μ at h
  rw [integral_sub, integral_const_mul, integral_add hf hs] at h
  · simpa using h
  · exact integrable_const (1 : ℝ)
  · exact (hf.add hs).const_mul (2 / Real.pi)

/-- Orthogonality forces a mean phase of at least `π/2`. -/
theorem margolus_levitin_mean_phase_bound {α : Type*} [MeasurableSpace α]
    {μ : Measure α} [IsProbabilityMeasure μ] {f : α → ℝ}
    (hf : Integrable f μ) (hpos : ∀ᵐ x ∂μ, 0 ≤ f x)
    (hcos : (∫ x, Real.cos (f x) ∂μ) = 0)
    (hsin : (∫ x, Real.sin (f x) ∂μ) = 0) :
    Real.pi / 2 ≤ ∫ x, f x ∂μ := by
  have h := margolus_levitin_integral_lower_bound hf hpos
  rw [hcos, hsin, add_zero] at h
  have hone : 1 ≤ 2 / Real.pi * ∫ x, f x ∂μ := by linarith only [h]
  rw [div_mul_eq_mul_div] at hone
  have hmul := (le_div_iff₀ Real.pi_pos).1 hone
  linarith only [hmul]

assert_pure_kernel margolus_levitin_integral_lower_bound
assert_pure_kernel margolus_levitin_mean_phase_bound

/-- The energy-time bound for an arbitrary nonnegative spectral distribution.
The cosine and sine equations are the real and imaginary parts of genuine
orthogonality, not assumptions about the desired energy-time inequality. -/
theorem margolus_levitin_spectral_action_bound (μ : Measure ℝ) [IsProbabilityMeasure μ]
    (hbar E τ : ℝ) (hhbar : 0 < hbar) (hτ : 0 ≤ τ)
    (hpos : ∀ᵐ ε ∂μ, 0 ≤ ε) (hint : Integrable (fun ε : ℝ => ε) μ)
    (hmean : (∫ ε, ε ∂μ) = E)
    (hcos : (∫ ε, Real.cos (τ * ε / hbar) ∂μ) = 0)
    (hsin : (∫ ε, Real.sin (τ * ε / hbar) ∂μ) = 0) :
    Real.pi * hbar / 2 ≤ E * τ := by
  have hint' : Integrable (fun ε : ℝ => τ * ε / hbar) μ :=
    (hint.const_mul τ).div_const hbar
  have hphase := margolus_levitin_mean_phase_bound hint'
    (hpos.mono fun ε hε => div_nonneg (mul_nonneg hτ hε) hhbar.le) hcos hsin
  rw [integral_div, integral_const_mul, hmean] at hphase
  have hmul := (le_div_iff₀ hhbar).1 hphase
  nlinarith only [hmul]

/-- The nonnegative-energy condition is necessary for the scalar estimate. -/
theorem margolus_levitin_scalar_negative_control :
    ¬ (1 - 2 / Real.pi * (-Real.pi + Real.sin (-Real.pi)) ≤ Real.cos (-Real.pi)) := by
  simp only [Real.sin_neg, Real.sin_pi, neg_zero, add_zero, Real.cos_neg, Real.cos_pi]
  rw [mul_neg, div_mul_cancel₀ _ Real.pi_ne_zero]
  norm_num

example : 1 - 2 / Real.pi * (Real.pi + Real.sin Real.pi) = Real.cos Real.pi := by
  norm_num [Real.pi_ne_zero]

assert_pure_kernel margolus_levitin_spectral_action_bound
assert_pure_kernel margolus_levitin_scalar_negative_control

end PhysProof.Analysis
