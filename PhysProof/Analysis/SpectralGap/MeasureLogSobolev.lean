/-
SPDX-License-Identifier: Apache-2.0
Scalar inequality adapted from OpenAI math, adc7f1241b42e322a6451854ab7e4b4c146bf78a,
lean/OAI/MathematicalPhysics/CriticalSK/EntropyBounds.lean.
Modified by Codex for PhysProof, 2026-10-06: general probability-measure proof,
finite-space constant-shift bridge, and connection to LogSobInequality.
See LICENSES/Apache-2.0.txt. This file retains its Apache-2.0 provenance.
-/
import Mathlib.Probability.Moments.Variance
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import PhysProof.Analysis.SpectralGap.CorrelationDecay
import PhysProof.Util.AssertPureKernel

/-!
# A measure-based log-Sobolev to Poincaré bridge

For nonnegative random variables, variance is bounded by the entropy of the
square. On a finite sample space every real function can be shifted to be
nonnegative. A Dirichlet form invariant under constant shifts therefore gives
the Poincaré-shaped bound from a genuine measure entropy inequality.

The log-Sobolev inequality is a hypothesis; this does not prove it for Haar or
Wilson–Gibbs measures. The resulting constant is `2 / α`, not the sharp constant
that requires linearization of the logarithmic Sobolev inequality.
-/

noncomputable section
open MeasureTheory ProbabilityTheory Filter

namespace PhysProof.MeasureLogSobolev

variable {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]

/-- Entropy of a density relative to the actual probability measure `μ`. -/
def entropy (g : Ω → ℝ) : ℝ :=
  (∫ x, g x * Real.log (g x) ∂μ) - (∫ x, g x ∂μ) * Real.log (∫ x, g x ∂μ)

/-- The scalar logarithmic lower bound used before integrating. -/
theorem scalar_entropy_lower {z b : ℝ} (hz : 0 ≤ z) (hb : 0 < b) :
    2 * z ^ 2 - 2 * z * b ≤ z ^ 2 * (Real.log (z ^ 2) - Real.log (b ^ 2)) := by
  by_cases hz0 : z = 0
  · simp [hz0]
  have hzp : 0 < z := lt_of_le_of_ne hz (Ne.symm hz0)
  have hl := mul_le_mul_of_nonneg_left
    (Real.log_le_sub_one_of_pos (div_pos hb hzp)) hz
  have he : z * (b / z - 1) = b - z := by field_simp
  rw [he, Real.log_div hb.ne' hz0] at hl
  have hh : z - b ≤ z * (Real.log z - Real.log b) := by nlinarith only [hl]
  have hmul := mul_le_mul_of_nonneg_left hh (show 0 ≤ 2 * z by positivity)
  rw [Real.log_pow, Real.log_pow]
  norm_num only [Nat.cast_ofNat]
  nlinarith only [hmul]

/-- The missing analytic bound, with its essential nonnegativity premise.
The integrability assumptions prevent undefined-integral artifacts. -/
theorem variance_le_entropy_square {f : Ω → ℝ} (hf : MemLp f 2 μ)
    (hnonneg : ∀ᵐ x ∂μ, 0 ≤ f x)
    (hlog : Integrable (fun x => f x ^ 2 * Real.log (f x ^ 2)) μ) :
    variance f μ ≤ entropy μ (fun x => f x ^ 2) := by
  have hs := hf.integrable_sq
  have hfi := hf.integrable (by norm_num)
  have hE : 0 ≤ ∫ x, f x ^ 2 ∂μ := integral_nonneg (fun x => sq_nonneg _)
  by_cases hzero : (∫ x, f x ^ 2 ∂μ) = 0
  · have hae : (fun x => f x ^ 2) =ᵐ[μ] 0 :=
      (integral_eq_zero_iff_of_nonneg (fun x => sq_nonneg _) hs).mp hzero
    have helog : (∫ x, f x ^ 2 * Real.log (f x ^ 2) ∂μ) = 0 := by
      calc
        _ = ∫ x, (0 : ℝ) ∂μ := integral_congr_ae (hae.mono (by
          intro x hx
          simp only [Pi.zero_apply] at hx
          simp [hx]))
        _ = 0 := integral_zero Ω ℝ
    rw [entropy, hzero, helog, variance_eq_sub hf]
    simp only [Pi.pow_apply, hzero, zero_mul, sub_zero]
    nlinarith [sq_nonneg (∫ x, f x ∂μ)]
  have hp : 0 < ∫ x, f x ^ 2 ∂μ := lt_of_le_of_ne hE (Ne.symm hzero)
  have hh := integral_mono_ae
    ((hs.const_mul 2).sub ((hfi.const_mul 2).mul_const (Real.sqrt (∫ x, f x ^ 2 ∂μ))))
    (hlog.sub (hs.mul_const (Real.log ((Real.sqrt (∫ x, f x ^ 2 ∂μ)) ^ 2))))
    (hnonneg.mono (fun x hx => by
      simpa only [Pi.sub_apply, mul_sub] using
        scalar_entropy_lower hx (Real.sqrt_pos.mpr hp)))
  simp only [Pi.sub_apply] at hh
  rw [integral_sub (hs.const_mul 2) ((hfi.const_mul 2).mul_const _),
    integral_sub hlog (hs.mul_const _), integral_const_mul, integral_mul_const,
    integral_const_mul, integral_mul_const, Real.sq_sqrt hE] at hh
  rw [variance_eq_sub hf, entropy]
  simp only [Pi.pow_apply]
  nlinarith [sq_nonneg (Real.sqrt (∫ x, f x ^ 2 ∂μ) - ∫ x, f x ∂μ),
    Real.sq_sqrt hE]

section Finite
variable [Fintype Ω] [MeasurableSingletonClass Ω]

/-- A concrete finite shift, chosen independently of the desired variance bound. -/
def positiveShift (f : Ω → ℝ) : ℝ := ∑ x, |f x|

omit [MeasurableSpace Ω] [MeasurableSingletonClass Ω] in
/-- Adding the finite absolute-value sum makes every coordinate nonnegative. -/
theorem shifted_nonneg (f : Ω → ℝ) (x : Ω) : 0 ≤ f x + positiveShift f := by
  have hh : |f x| ≤ positiveShift f :=
    Finset.single_le_sum (fun y _ => abs_nonneg (f y)) (Finset.mem_univ x)
  linarith [neg_abs_le (f x)]

/-- Every finite random variable has its variance controlled by shifted-square entropy. -/
theorem variance_le_shifted_entropy (f : Ω → ℝ) :
    variance f μ ≤ entropy μ (fun x => (f x + positiveShift f) ^ 2) := by
  have h := variance_le_entropy_square μ
    (f := fun x => f x + positiveShift f)
    ((memLp_two_iff_integrable_sq Integrable.of_finite.aestronglyMeasurable).mpr
      Integrable.of_finite)
    (Eventually.of_forall (shifted_nonneg f)) Integrable.of_finite
  rwa [variance_add_const (show AEStronglyMeasurable f μ from
    Integrable.of_finite.aestronglyMeasurable)] at h

/-- A finite probability-measure log-Sobolev inequality, with a shift-invariant
energy form. The entropy is defined by integration, not an unconstrained field. -/
structure FiniteLSI (α : ℝ) where
  constant_pos : 0 < α
  dirichlet : (Ω → ℝ) → ℝ
  dirichlet_nonneg : ∀ f, 0 ≤ dirichlet f
  shift_invariant : ∀ f c, dirichlet (fun x => f x + c) = dirichlet f
  lsi_bound : ∀ f, (∀ x, 0 ≤ f x) →
    entropy μ (fun x => f x ^ 2) ≤ 2 / α * dirichlet f

/-- A measure-backed instance of the existing abstract interface. -/
def FiniteLSI.toLogSobInequality {α : ℝ} (h : FiniteLSI μ α) :
    PhysProof.LogSobInequality (Ω → ℝ) α where
  constant_pos := h.constant_pos
  entropy f := entropy μ (fun x => (f x + positiveShift f) ^ 2)
  dirichlet := h.dirichlet
  dirichlet_nonneg := h.dirichlet_nonneg
  lsi_bound f := by
    simpa only [h.shift_invariant] using
      h.lsi_bound (fun x => f x + positiveShift f) (shifted_nonneg f)

/-- Poincaré-shaped control with the variance/entropy bridge proved from the measure.
No variance domination hypothesis is assumed. -/
theorem FiniteLSI.poincare {α : ℝ} (h : FiniteLSI μ α) (f : Ω → ℝ) :
    variance f μ ≤ 2 / α * h.dirichlet f := by
  exact PhysProof.lsi_implies_poincare α (h.toLogSobInequality)
    (fun g => variance g μ) (variance_le_shifted_entropy μ) f

#check @variance_le_entropy_square
#check @FiniteLSI.poincare
example (f : Bool → ℝ) : 0 ≤ f true + positiveShift f := shifted_nonneg f true

/-- A signed observable on an actual probability space exercises the shift. -/
example :
    variance (fun x : Bool => if x then (-1 : ℝ) else 2) (Measure.dirac true) ≤
      entropy (Measure.dirac true) (fun x : Bool =>
        ((if x then (-1 : ℝ) else 2) +
          positiveShift (fun y : Bool => if y then (-1 : ℝ) else 2)) ^ 2) :=
  variance_le_shifted_entropy (Measure.dirac true) _

assert_pure_kernel variance_le_entropy_square
assert_pure_kernel variance_le_shifted_entropy
assert_pure_kernel FiniteLSI.poincare

end Finite
end PhysProof.MeasureLogSobolev
