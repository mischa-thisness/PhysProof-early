import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Analysis.SpecialFunctions.Gaussian.FourierTransform
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Integral.MeanInequalities
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension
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

set_option backward.isDefEq.respectTransparency false in
/-- Cauchy–Schwarz for the two real square-integrable factors used below. -/
theorem integral_mul_sq_le {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {f g : α → ℝ} (hf : MemLp f 2 μ) (hg : MemLp g 2 μ) :
    (∫ x, f x * g x ∂μ) ^ 2 ≤ (∫ x, f x ^ 2 ∂μ) * (∫ x, g x ^ 2 ∂μ) := by
  have hi : inner ℝ (hf.toLp f) (hg.toLp g) = ∫ x, f x * g x ∂μ := by
    rw [L2.inner_def]
    apply integral_congr_ae
    filter_upwards [hf.coeFn_toLp, hg.coeFn_toLp] with x hx hy
    simp [hx, hy, RCLike.inner_apply, mul_comm]
  have hn (f : α → ℝ) (hf : MemLp f 2 μ) :
      ‖hf.toLp f‖ ^ 2 = ∫ x, f x ^ 2 ∂μ := by
    rw [← real_inner_self_eq_norm_sq, L2.inner_def]
    apply integral_congr_ae
    filter_upwards [hf.coeFn_toLp] with x hx
    simp [hx, Real.norm_eq_abs, sq_abs]
  have h := norm_inner_le_norm (𝕜 := ℝ) (hf.toLp f) (hg.toLp g)
  rw [hi, Real.norm_eq_abs] at h
  have hs := (sq_le_sq₀ (abs_nonneg (∫ x, f x * g x ∂μ))
    (mul_nonneg (norm_nonneg _) (norm_nonneg _))).2 h
  rw [sq_abs, mul_pow, hn, hn] at hs
  exact hs

set_option backward.isDefEq.respectTransparency false in
/-- A weighted Cauchy–Schwarz estimate with all integrability premises explicit. -/
theorem weighted_integral_sq_le {α : Type*} [MeasurableSpace α] {μ : Measure α}
    {k f : α → ℝ} (hk : Integrable k μ) (hk0 : ∀ x, 0 ≤ k x)
    (hf : AEStronglyMeasurable f μ)
    (h2 : Integrable (fun x => k x * f x ^ 2) μ) :
    Integrable (fun x => k x * f x) μ ∧
      (∫ x, k x * f x ∂μ) ^ 2 ≤ (∫ x, k x ∂μ) * ∫ x, k x * f x ^ 2 ∂μ := by
  have hm := Real.continuous_sqrt.comp_aestronglyMeasurable hk.aestronglyMeasurable
  have hroot : MemLp (fun x => Real.sqrt (k x)) 2 μ := by
    apply (memLp_two_iff_integrable_sq hm).2
    simpa only [Real.sq_sqrt (hk0 _)] using hk
  have hrootf : MemLp (fun x => Real.sqrt (k x) * f x) 2 μ := by
    apply (memLp_two_iff_integrable_sq (hm.mul hf)).2
    change Integrable (fun x => (Real.sqrt (k x) * f x) ^ 2) μ
    simpa only [mul_pow, Real.sq_sqrt (hk0 _)] using h2
  have he : (fun x => Real.sqrt (k x) * (Real.sqrt (k x) * f x)) =
      fun x => k x * f x := by
    ext x
    rw [← mul_assoc, ← sq, Real.sq_sqrt (hk0 x)]
  constructor
  · have h := hroot.integrable_mul hrootf
    change Integrable (fun x => Real.sqrt (k x) * (Real.sqrt (k x) * f x)) μ at h
    rwa [he] at h
  · have hcs := integral_mul_sq_le hroot hrootf
    simpa only [mul_pow, Real.sq_sqrt (hk0 _), he] using hcs

set_option backward.isDefEq.respectTransparency false in
/-- A Gaussian-dominated integral kernel acts on the actual `L²` space.
The proof earns both the almost-everywhere integral and its norm bound. -/
theorem gaussian_dominated_L2 (ε : ℝ) (hε : 0 < ε)
    (K : ℝ × ℝ → ℂ) (hK : StronglyMeasurable K) (C : ℝ) (hC : 0 ≤ C)
    (hbound : ∀ t s, ‖K (t, s)‖ ≤ C * kernel ε hε (t - s))
    (g : Lp ℂ 2 (volume : Measure ℝ)) :
    ∃ h : MemLp (fun t => ∫ s, K (t, s) * g s) 2 volume,
      ‖h.toLp (fun t => ∫ s, K (t, s) * g s)‖ ≤ C * ‖g‖ ∧
      ∀ᵐ t, Integrable (fun s => K (t, s) * g s) := by
  have hg : StronglyMeasurable (fun s => g s) := Lp.stronglyMeasurable g
  have hg2 : Integrable (fun s => ‖g s‖ ^ 2) := (Lp.memLp g).norm.integrable_sq
  have hm : StronglyMeasurable (fun p : ℝ × ℝ =>
      kernel ε hε (p.1 - p.2) * ‖g p.2‖ ^ 2) :=
    ((continuous_kernel ε hε).comp (continuous_fst.sub continuous_snd)).stronglyMeasurable.mul
      ((hg.comp_measurable measurable_snd).norm.pow 2)
  have hp : Integrable (fun p : ℝ × ℝ =>
      kernel ε hε (p.1 - p.2) * ‖g p.2‖ ^ 2) (volume.prod volume) := by
    apply (integrable_prod_iff' hm.aestronglyMeasurable).2
    constructor
    · exact Eventually.of_forall fun s =>
        ((integrable_kernel ε hε).comp_sub_right s).mul_const (‖g s‖ ^ 2)
    · convert hg2 using 1
      ext s
      simp only [norm_mul, Real.norm_of_nonneg (kernel_nonneg ε hε _), norm_pow,
        Real.norm_of_nonneg (norm_nonneg _)]
      rw [integral_mul_const, integral_sub_right_eq_self, integral_kernel, one_mul]
  have hH := hp.integral_prod_left
  have htotal : (∫ t, ∫ s, kernel ε hε (t - s) * ‖g s‖ ^ 2) = ‖g‖ ^ 2 := by
    rw [integral_integral_swap hp]
    simp_rw [integral_mul_const, integral_sub_right_eq_self, integral_kernel, one_mul]
    simpa using (norm_toLp_sq (Lp.memLp g)).symm
  have hsm : StronglyMeasurable (fun t => ∫ s, K (t, s) * g s) :=
    (hK.mul (hg.comp_measurable measurable_snd)).integral_prod_right'
  have he : ∀ᵐ t, Integrable (fun s => K (t, s) * g s) ∧
      ‖∫ s, K (t, s) * g s‖ ^ 2 ≤ C ^ 2 * ∫ s, kernel ε hε (t - s) * ‖g s‖ ^ 2 := by
    filter_upwards [hp.prod_right_ae] with t ht
    obtain ⟨hw, hcs⟩ := weighted_integral_sq_le
      ((integrable_kernel ε hε).comp_sub_left t) (fun s => kernel_nonneg ε hε (t - s))
      hg.aestronglyMeasurable.norm ht
    have hb : ∀ s, ‖K (t, s) * g s‖ ≤ C * (kernel ε hε (t - s) * ‖g s‖) := by
      intro s
      rw [norm_mul, ← mul_assoc]
      exact mul_le_mul_of_nonneg_right (hbound t s) (norm_nonneg _)
    have hint : Integrable (fun s => K (t, s) * g s) := by
      apply (hw.const_mul C).mono
        ((hK.comp_measurable (measurable_const.prodMk measurable_id)).mul hg).aestronglyMeasurable
      exact Eventually.of_forall fun s => (hb s).trans (le_abs_self _)
    refine ⟨hint, ?_⟩
    have hn := norm_integral_le_of_norm_le (hw.const_mul C) (Eventually.of_forall hb)
    rw [integral_const_mul] at hn
    rw [integral_sub_left_eq_self, integral_kernel, one_mul] at hcs
    calc
      _ ≤ (C * ∫ s, kernel ε hε (t - s) * ‖g s‖) ^ 2 :=
        (sq_le_sq₀ (norm_nonneg _) (mul_nonneg hC (integral_nonneg fun s =>
          mul_nonneg (kernel_nonneg ε hε _) (norm_nonneg _)))).2 hn
      _ ≤ _ := by rw [mul_pow]; exact mul_le_mul_of_nonneg_left hcs (sq_nonneg C)
  have hmem : MemLp (fun t => ∫ s, K (t, s) * g s) 2 volume := by
    apply (memLp_two_iff_integrable_sq_norm hsm.aestronglyMeasurable).2
    apply (hH.const_mul (C ^ 2)).mono (hsm.norm.pow 2).aestronglyMeasurable
    filter_upwards [he] with t ht
    change ‖‖∫ s, K (t, s) * g s‖ ^ 2‖ ≤ _
    rw [Real.norm_of_nonneg (sq_nonneg _)]
    exact ht.2.trans (le_abs_self _)
  refine ⟨hmem, ?_, he.mono fun _ h => h.1⟩
  apply (sq_le_sq₀ (norm_nonneg _) (mul_nonneg hC (norm_nonneg _))).1
  rw [norm_toLp_sq, mul_pow]
  calc
    _ ≤ ∫ t, C ^ 2 * ∫ s, kernel ε hε (t - s) * ‖g s‖ ^ 2 :=
      integral_mono_ae ((memLp_two_iff_integrable_sq_norm hsm.aestronglyMeasurable).1 hmem)
        (hH.const_mul _) (he.mono fun _ h => h.2)
    _ = _ := by rw [integral_const_mul, htotal]

/-- The actual cutoff integral, with no abstract operator assumed. -/
def cutoffConvolution (ε : ℝ) (hε : 0 < ε) (a b : ℝ → ℝ)
    (g : Lp ℂ 2 (volume : Measure ℝ)) (t : ℝ) : ℂ :=
  (a t : ℂ) * ∫ s, (kernel ε hε (t - s) : ℂ) * ((b s : ℂ) * g s)

set_option backward.isDefEq.respectTransparency false in
/-- Separated measurable cutoffs give exponential suppression in the actual `L²` norm. -/
theorem separated_cutoff_L2 (ε : ℝ) (hε : 0 < ε) (δ : ℝ) (hδ : 0 < δ)
    (a b : ℝ → ℝ) (ha : Measurable a) (hb : Measurable b)
    (ha1 : ∀ t, |a t| ≤ 1) (hb1 : ∀ s, |b s| ≤ 1)
    (hgap : ∀ t s, a t ≠ 0 → b s ≠ 0 → δ ≤ |t - s|)
    (g : Lp ℂ 2 (volume : Measure ℝ)) :
    ∃ h : MemLp (cutoffConvolution ε hε a b g) 2 volume,
      ‖h.toLp (cutoffConvolution ε hε a b g)‖ ≤
        (Real.sqrt 2 * Real.exp (-(δ ^ 2) / (8 * ε))) * ‖g‖ := by
  let K : ℝ × ℝ → ℂ := fun p =>
    (a p.1 : ℂ) * (kernel ε hε (p.1 - p.2) : ℂ) * (b p.2 : ℂ)
  have hK : StronglyMeasurable K := by
    apply Measurable.stronglyMeasurable
    exact ((Complex.measurable_ofReal.comp (ha.comp measurable_fst)).mul
      (Complex.measurable_ofReal.comp ((continuous_kernel ε hε).measurable.comp
        (measurable_fst.sub measurable_snd)))).mul
      (Complex.measurable_ofReal.comp (hb.comp measurable_snd))
  have hk : ∀ t s, ‖K (t, s)‖ ≤
      (Real.sqrt 2 * Real.exp (-(δ ^ 2) / (8 * ε))) * kernel (2 * ε) (by positivity) (t - s) := by
    intro t s
    by_cases hat : a t = 0
    · simp only [K, hat, Complex.ofReal_zero, zero_mul, norm_zero]
      exact mul_nonneg (by positivity) (kernel_nonneg _ _ _)
    by_cases hbs : b s = 0
    · simp only [K, hbs, Complex.ofReal_zero, mul_zero, norm_zero]
      exact mul_nonneg (by positivity) (kernel_nonneg _ _ _)
    calc
      ‖K (t, s)‖ = |a t| * kernel ε hε (t - s) * |b s| := by
        simp only [K, norm_mul, Complex.norm_real, Real.norm_eq_abs,
          abs_of_nonneg (kernel_nonneg ε hε _)]
      _ ≤ kernel ε hε (t - s) := by
        calc
          _ ≤ 1 * kernel ε hε (t - s) * 1 := by
            exact mul_le_mul
              (mul_le_mul_of_nonneg_right (ha1 t) (kernel_nonneg ε hε _))
              (hb1 s) (abs_nonneg _) (by simpa using kernel_nonneg ε hε (t - s))
          _ = _ := by ring
      _ ≤ _ := kernel_gap_bound ε hε hδ (hgap t s hat hbs)
  obtain ⟨h, hn, _⟩ := gaussian_dominated_L2 (2 * ε) (by positivity) K hK
    (Real.sqrt 2 * Real.exp (-(δ ^ 2) / (8 * ε))) (by positivity) hk g
  have he : (fun t => ∫ s, K (t, s) * g s) = cutoffConvolution ε hε a b g := by
    ext t
    rw [cutoffConvolution, ← integral_const_mul]
    apply integral_congr_ae
    exact Eventually.of_forall fun s => by dsimp [K]; ring
  rw [← he]
  exact ⟨h, hn⟩

set_option backward.isDefEq.respectTransparency false in
/-- The Fourier multiplier, with angular frequency made explicit. -/
theorem kernel_fourier_angular (ε : ℝ) (hε : 0 < ε) (ξ : ℝ) :
    (∫ s, (kernel ε hε s : ℂ) * Complex.exp ((ξ * s : ℝ) * Complex.I)) =
      (Real.exp (-ε * ξ ^ 2) : ℂ) := by
  have hv : (⟨2 * ε, by positivity⟩ : NNReal) ≠ 0 := by
    intro h
    have he := congrArg (fun v : NNReal => (v : ℝ)) h
    change 2 * ε = 0 at he
    linarith
  have h := ProbabilityTheory.charFun_gaussianReal (μ := 0)
    (v := ⟨2 * ε, by positivity⟩) ξ
  rw [MeasureTheory.charFun_apply_real,
    ProbabilityTheory.integral_gaussianReal_eq_integral_smul hv] at h
  simp only [Complex.real_smul] at h
  convert h using 1
  · congr 1
    ext s
    simp only [kernel, Complex.ofReal_mul]
  · rw [Complex.ofReal_exp]
    change Complex.exp ((-ε * ξ ^ 2 : ℝ) : ℂ) =
      Complex.exp ((ξ : ℂ) * ((0 : ℝ) : ℂ) * Complex.I - ((2 * ε : ℝ) : ℂ) * (ξ : ℂ) ^ 2 / 2)
    congr 1
    push_cast
    ring

/-- Mathlib's Fourier frequency is multiplied by `2π`, including the minus sign. -/
theorem kernel_fourier (ε : ℝ) (hε : 0 < ε) (ξ : ℝ) :
    (∫ s, (kernel ε hε s : ℂ) * Complex.exp (((-2 * Real.pi * ξ) * s : ℝ) * Complex.I)) =
      (Real.exp (-4 * Real.pi ^ 2 * ε * ξ ^ 2) : ℂ) := by
  rw [kernel_fourier_angular]
  congr 2
  ring

set_option backward.isDefEq.respectTransparency false in
/-- A bounded signal that vanishes inside a time gap leaks by at most the Gaussian tail. -/
theorem tail_leakage_bound (ε : ℝ) (hε : 0 < ε) (δ : ℝ) (hδ : 0 < δ)
    (f : ℝ → ℝ) (hf : AEStronglyMeasurable f volume) (M : ℝ) (hM : 0 ≤ M)
    (hbound : ∀ s, |f s| ≤ M) (hzero : ∀ s, |s| < δ → f s = 0) :
    Integrable (fun s => kernel ε hε s * f s) ∧
      |∫ s, kernel ε hε s * f s| ≤
        M * (Real.sqrt 2 * Real.exp (-(δ ^ 2) / (8 * ε))) := by
  have hset : MeasurableSet {s : ℝ | δ ≤ |s|} :=
    (isClosed_le continuous_const continuous_abs).measurableSet
  let B := {s : ℝ | δ ≤ |s|}.indicator (fun s => M * kernel ε hε s)
  have hB : Integrable B := ((integrable_kernel ε hε).const_mul M).indicator hset
  have hb : ∀ s, ‖kernel ε hε s * f s‖ ≤ B s := by
    intro s
    by_cases hs : δ ≤ |s|
    · simp only [B, Set.indicator, Set.mem_setOf_eq, hs, if_true, norm_mul,
        Real.norm_of_nonneg (kernel_nonneg ε hε s),
        Real.norm_eq_abs]
      simpa only [mul_comm M] using mul_le_mul_of_nonneg_left (hbound s) (kernel_nonneg ε hε s)
    · simp [B, hs, hzero s (lt_of_not_ge hs)]
  constructor
  · exact hB.mono ((integrable_kernel ε hε).aestronglyMeasurable.mul hf)
      (Eventually.of_forall fun s => (hb s).trans (le_abs_self _))
  · calc
      _ ≤ ∫ s, B s := norm_integral_le_of_norm_le hB (Eventually.of_forall hb)
      _ = M * ∫ s in {s : ℝ | δ ≤ |s|}, kernel ε hε s := by
        change (∫ s, {s : ℝ | δ ≤ |s|}.indicator (fun s => M * kernel ε hε s) s) = _
        rw [integral_indicator hset, integral_const_mul]
      _ ≤ _ := mul_le_mul_of_nonneg_left (gaussian_tail_bound ε hε δ hδ) hM

/-- A smooth compact signal centered away from zero. -/
def leakageBump : ContDiffBump (2 : ℝ) := ⟨1 / 4, 1 / 2, by norm_num, by norm_num⟩

theorem leakageBump_zero_near (s : ℝ) (hs : |s| ≤ 1) : leakageBump s = 0 := by
  apply leakageBump.zero_of_le_dist
  change (1 / 2 : ℝ) ≤ |s - 2|
  have hs' := (abs_le.mp hs).2
  rw [abs_of_nonpos (by linarith)]
  linarith

/-- Exact localization fails: this compact smooth signal vanishes near zero,
but its Gaussian convolution is strictly positive there at every positive width. -/
theorem positive_leakage_control (ε : ℝ) (hε : 0 < ε) :
    leakageBump 0 = 0 ∧ 0 < ∫ s, kernel ε hε (-s) * leakageBump s := by
  refine ⟨leakageBump_zero_near 0 (by norm_num), ?_⟩
  have hc := ((continuous_kernel ε hε).comp continuous_neg).mul leakageBump.continuous
  have hi : Integrable (fun s => kernel ε hε (-s) * leakageBump s) :=
    hc.integrable_of_hasCompactSupport leakageBump.hasCompactSupport.mul_left
  apply integral_pos_of_integrable_nonneg_nonzero hc hi
    (fun s => mul_nonneg (kernel_nonneg ε hε _) leakageBump.nonneg) (x := 2)
  change kernel ε hε (-2) * leakageBump 2 ≠ 0
  rw [leakageBump.one_of_mem_closedBall (by simp [leakageBump, Metric.mem_closedBall]), mul_one]
  exact ne_of_gt (kernel_pos ε hε _)

@[simp] theorem cutoffConvolution_zero (ε : ℝ) (hε : 0 < ε) (b : ℝ → ℝ)
    (g : Lp ℂ 2 (volume : Measure ℝ)) : cutoffConvolution ε hε 0 b g = 0 := by
  ext t
  simp [cutoffConvolution]

#check separated_cutoff_L2
#check kernel_fourier
#check positive_leakage_control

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
assert_pure_kernel tail_leakage_bound
assert_pure_kernel leakageBump
assert_pure_kernel leakageBump_zero_near
assert_pure_kernel positive_leakage_control
assert_pure_kernel cutoffConvolution_zero
assert_pure_kernel cutoffConvolution
assert_pure_kernel separated_cutoff_L2
assert_pure_kernel kernel_fourier_angular
assert_pure_kernel kernel_fourier
assert_pure_kernel gaussian_dominated_L2
#print axioms positive_leakage_control
#print axioms tail_leakage_bound
#print axioms separated_cutoff_L2
#print axioms kernel_fourier
#print axioms gaussian_dominated_L2
#print axioms gaussian_tail_bound
#print axioms weighted_integral_sq_le

end PhysProof.GaussianTimeLocalization
