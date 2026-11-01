import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Analysis.SpecialFunctions.Gaussian.FourierTransform
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Integral.MeanInequalities
import PhysProof.Util.AssertPureKernel

/-!
# The locality lost by Gaussian time smoothing

A normalized Gaussian preserves total weight while spreading every nonzero
positive signal. The useful replacement for exact localization is an explicit
exponentially small tail, and ultimately a separated-cutoff L² estimate. These
are quantitative ingredients for a later unique-continuation estimate; Gaussian
smoothing alone does not prove that estimate.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology NNReal ENNReal InnerProductSpace

namespace PhysProof.GaussianTimeLocalization

/-- The actual normalized heat kernel with variance `2ε`. -/
def kernel (ε : ℝ) (hε : 0 < ε) : ℝ → ℝ :=
  ProbabilityTheory.gaussianPDFReal 0 ⟨2 * ε, by positivity⟩

theorem kernel_apply (ε : ℝ) (hε : 0 < ε) (s : ℝ) :
    kernel ε hε s = (Real.sqrt (4 * Real.pi * ε))⁻¹ * Real.exp (-(s ^ 2) / (4 * ε)) := by
  change (Real.sqrt (2 * Real.pi * (2 * ε)))⁻¹ *
    Real.exp (-(s - 0) ^ 2 / (2 * (2 * ε))) = _
  congr 3 <;> ring

theorem kernel_pos (ε : ℝ) (hε : 0 < ε) (s : ℝ) : 0 < kernel ε hε s :=
  by rw [kernel_apply]; positivity

theorem kernel_nonneg (ε : ℝ) (hε : 0 < ε) (s : ℝ) : 0 ≤ kernel ε hε s :=
  (kernel_pos ε hε s).le

theorem continuous_kernel (ε : ℝ) (hε : 0 < ε) : Continuous (kernel ε hε) := by
  simp_rw [show kernel ε hε = fun s =>
    (Real.sqrt (4 * Real.pi * ε))⁻¹ * Real.exp (-(s ^ 2) / (4 * ε)) from
      funext (kernel_apply ε hε)]
  fun_prop

theorem integrable_kernel (ε : ℝ) (hε : 0 < ε) : Integrable (kernel ε hε) :=
  ProbabilityTheory.integrable_gaussianPDFReal _ _

theorem integral_kernel (ε : ℝ) (hε : 0 < ε) : ∫ s, kernel ε hε s = 1 :=
  ProbabilityTheory.integral_gaussianPDFReal_eq_one _ (by
    intro h
    have he := congrArg (fun v : ℝ≥0 => (v : ℝ)) h
    change 2 * ε = 0 at he
    linarith)

/-- Splitting the exponent doubles the variance, with the exact normalization cost `√2`. -/
theorem kernel_split (ε : ℝ) (hε : 0 < ε) (s : ℝ) :
    kernel ε hε s = Real.sqrt 2 * Real.exp (-(s ^ 2) / (8 * ε)) *
      kernel (2 * ε) (by positivity) s := by
  have hc : (Real.sqrt (4 * Real.pi * ε))⁻¹ =
      Real.sqrt 2 * (Real.sqrt (4 * Real.pi * (2 * ε)))⁻¹ := by
    rw [show 4 * Real.pi * (2 * ε) = 2 * (4 * Real.pi * ε) by ring,
      Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2)]
    field_simp
  rw [kernel_apply, kernel_apply, hc]
  have he : -(s ^ 2) / (4 * ε) = -(s ^ 2) / (8 * ε) + -(s ^ 2) / (8 * ε) := by ring
  rw [he, Real.exp_add]
  rw [show 4 * (2 * ε) = 8 * ε by ring]
  ring

/-- Outside a gap of width `δ`, one half of the Gaussian pays an exponential penalty. -/
theorem kernel_gap_bound (ε : ℝ) (hε : 0 < ε) {δ s : ℝ}
    (hδ : 0 < δ) (hs : δ ≤ |s|) :
    kernel ε hε s ≤ Real.sqrt 2 * Real.exp (-(δ ^ 2) / (8 * ε)) *
      kernel (2 * ε) (by positivity) s := by
  rw [kernel_split]
  have hsq : δ ^ 2 ≤ s ^ 2 := by nlinarith [sq_abs s]
  have hk := kernel_nonneg (2 * ε) (by positivity) s
  gcongr

/-- The Gaussian mass that can cross a gap, with an explicit rate and prefactor. -/
theorem gaussian_tail_bound (ε : ℝ) (hε : 0 < ε) (δ : ℝ) (hδ : 0 < δ) :
    ∫ s in {s : ℝ | δ ≤ |s|}, kernel ε hε s ≤
      Real.sqrt 2 * Real.exp (-(δ ^ 2) / (8 * ε)) := by
  let C := Real.sqrt 2 * Real.exp (-(δ ^ 2) / (8 * ε))
  have hC : 0 ≤ C := by positivity
  have hset : MeasurableSet {s : ℝ | δ ≤ |s|} :=
    (isClosed_le continuous_const continuous_abs).measurableSet
  calc
    _ ≤ ∫ s in {s : ℝ | δ ≤ |s|}, C * kernel (2 * ε) (by positivity) s := by
      apply integral_mono_ae (integrable_kernel ε hε).integrableOn
        ((integrable_kernel (2 * ε) (by positivity)).const_mul C).integrableOn
      filter_upwards [ae_restrict_mem hset] with s hs
      exact kernel_gap_bound ε hε hδ hs
    _ ≤ ∫ s, C * kernel (2 * ε) (by positivity) s :=
      setIntegral_le_integral ((integrable_kernel (2 * ε) (by positivity)).const_mul C)
        (Eventually.of_forall fun s => mul_nonneg hC (kernel_nonneg _ _ s))
    _ = C := by rw [integral_const_mul, integral_kernel, mul_one]

/-- The norm square of an actual `L²` representative is its square integral. -/
theorem norm_toLp_sq {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {f : α → ℂ} (hf : MemLp f 2 μ) :
    ‖hf.toLp f‖ ^ 2 = ∫ x, ‖f x‖ ^ 2 ∂μ := by
  rw [← inner_self_eq_norm_sq (𝕜 := ℝ), L2.inner_def]
  apply integral_congr_ae
  filter_upwards [hf.coeFn_toLp] with x hx
  rw [hx, real_inner_self_eq_norm_sq]

/-- Cauchy–Schwarz for the two real square-integrable factors used below. -/
theorem integral_mul_sq_le {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {f g : α → ℝ} (hf : MemLp f 2 μ) (hg : MemLp g 2 μ) :
    (∫ x, f x * g x ∂μ) ^ 2 ≤ (∫ x, f x ^ 2 ∂μ) * (∫ x, g x ^ 2 ∂μ) := by
  have hi : inner ℝ (hf.toLp f) (hg.toLp g) = ∫ x, f x * g x ∂μ := by
    rw [L2.inner_def]
    apply integral_congr_ae
    filter_upwards [hf.coeFn_toLp, hg.coeFn_toLp] with x hx hy
    simp [hx, hy, real_inner_comm]
  have hn (f : α → ℝ) (hf : MemLp f 2 μ) :
      ‖hf.toLp f‖ ^ 2 = ∫ x, f x ^ 2 ∂μ := by
    rw [← real_inner_self_eq_norm_sq, L2.inner_def]
    apply integral_congr_ae
    filter_upwards [hf.coeFn_toLp] with x hx
    simp [hx, real_inner_self_eq_norm_sq, Real.norm_eq_abs, sq_abs]
  have h := norm_inner_le_norm (hf.toLp f) (hg.toLp g)
  rw [hi, Real.norm_eq_abs] at h
  have hs := sq_le_sq₀ (abs_nonneg (∫ x, f x * g x ∂μ))
    (mul_nonneg (norm_nonneg _) (norm_nonneg _))
  rw [← sq_abs, hs, mul_pow, hn, hn]
  exact h

/-- A weighted Cauchy–Schwarz estimate with all integrability premises explicit. -/
theorem weighted_integral_sq_le {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {k : α → ℝ} {f : α → ℂ} (hk : Integrable k μ) (hk0 : ∀ x, 0 ≤ k x)
    (hf : AEStronglyMeasurable f μ)
    (h2 : Integrable (fun x => k x * ‖f x‖ ^ 2) μ) :
    Integrable (fun x => k x • f x) μ ∧
      ‖∫ x, k x • f x ∂μ‖ ^ 2 ≤ (∫ x, k x ∂μ) * ∫ x, k x * ‖f x‖ ^ 2 ∂μ := by
  have hroot : MemLp (fun x => Real.sqrt (k x)) 2 μ := by
    apply (memLp_two_iff_integrable_sq hk.aestronglyMeasurable.sqrt).2
    simpa only [Real.sq_sqrt (hk0 _)] using hk
  have hrootf : MemLp (fun x => Real.sqrt (k x) * ‖f x‖) 2 μ := by
    apply (memLp_two_iff_integrable_sq (hk.aestronglyMeasurable.sqrt.mul hf.norm)).2
    simpa only [mul_pow, Real.sq_sqrt (hk0 _)] using h2
  have hw : Integrable (fun x => k x * ‖f x‖) μ := by
    convert hroot.integrable_mul hrootf using 1
    ext x
    dsimp
    rw [← mul_assoc, ← sq, Real.sq_sqrt (hk0 x)]
  have hif : Integrable (fun x => k x • f x) μ := by
    apply hw.mono (hk.aestronglyMeasurable.smul hf)
    filter_upwards [] with x
    simp only [norm_smul, Real.norm_of_nonneg (hk0 x)]
    exact le_abs_self _
  refine ⟨hif, ?_⟩
  have hcs := integral_mul_sq_le hroot hrootf
  simp only [mul_pow, Real.sq_sqrt (hk0 _)] at hcs
  have he : (fun x => Real.sqrt (k x) * (Real.sqrt (k x) * ‖f x‖)) =
      fun x => k x * ‖f x‖ := by
    ext x
    rw [← mul_assoc, ← sq, Real.sq_sqrt (hk0 x)]
  rw [he] at hcs
  have hnorm : ‖∫ x, k x • f x ∂μ‖ ≤ ∫ x, k x * ‖f x‖ ∂μ := by
    simpa only [norm_smul, Real.norm_of_nonneg (hk0 _)] using
      norm_integral_le_integral_norm (fun x => k x • f x)
  exact (sq_le_sq₀ (norm_nonneg _) (integral_nonneg fun x =>
    mul_nonneg (hk0 x) (norm_nonneg _))).2 hnorm |>.trans hcs

assert_pure_kernel kernel
assert_pure_kernel kernel_apply
assert_pure_kernel kernel_pos
assert_pure_kernel kernel_nonneg
assert_pure_kernel continuous_kernel
assert_pure_kernel integrable_kernel
assert_pure_kernel integral_kernel
assert_pure_kernel kernel_split
assert_pure_kernel kernel_gap_bound
assert_pure_kernel gaussian_tail_bound
assert_pure_kernel norm_toLp_sq
assert_pure_kernel integral_mul_sq_le
assert_pure_kernel weighted_integral_sq_le
#print axioms gaussian_tail_bound
#print axioms weighted_integral_sq_le

end PhysProof.GaussianTimeLocalization
