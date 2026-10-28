import PhysProof.Analysis.Measure.GaussianTimeLocalization
import PhysProof.Physics.QFT.FreeField.FreeScalarKleinGordonRegularization
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-!
# Gaussian smoothing preserves the field equation and leaks through a time boundary

The actual free-field coefficient is smoothed in real time. Its shell multiplier
is derived with the public positive Fourier phase and is realized on the actual
one-particle Hilbert space. Gaussian localization gives an exponentially small
remainder, not exact support preservation or a unique-continuation theorem.
-/

noncomputable section
open Set Filter MeasureTheory
open scoped Topology NNReal ENNReal Laplacian ContDiff ComplexConjugate

namespace PhysProof.FreeScalarGaussianTimeLocalization
open PauliJordan FreeScalarLocalRealKleinGordon FreeScalarKleinGordonRegularization
open GaussianTimeLocalization

/-- The physical angular-frequency multiplier; the width is nonnegative. -/
def damping (m : ℝ) (hm : 0 < m) (ε : ℝ≥0) (p : Momentum) : ℝ :=
  Real.exp (-(ε : ℝ) * (2 * Real.pi * onShellEnergy m hm p) ^ 2)

theorem damping_pos (m : ℝ) (hm : 0 < m) (ε : ℝ≥0) (p : Momentum) :
    0 < damping m hm ε p := Real.exp_pos _

theorem damping_le_one (m : ℝ) (hm : 0 < m) (ε : ℝ≥0) (p : Momentum) :
    damping m hm ε p ≤ 1 := by
  apply Real.exp_le_one_iff.2
  exact mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr (NNReal.coe_nonneg ε)) (sq_nonneg _)

theorem continuous_damping (m : ℝ) (hm : 0 < m) (ε : ℝ≥0) :
    Continuous (damping m hm ε) := by
  have hω := (onShellEnergy_contDiff m hm).continuous
  unfold damping
  fun_prop

@[simp] theorem damping_zero (m : ℝ) (hm : 0 < m) (p : Momentum) :
    damping m hm 0 p = 1 := by simp [damping]

set_option backward.isDefEq.respectTransparency false in
/-- Bounded multiplication preserves L² for every actual Hilbert vector. -/
theorem damped_memLp (m : ℝ) (hm : 0 < m) (ε : ℝ≥0) (v : OneParticleSpace m hm) :
    MemLp (fun p => (damping m hm ε p : ℂ) * representative m hm v p) 2
      (massShellMeasure m hm) := by
  apply (Lp.memLp v).mono
    (((Complex.continuous_ofReal.comp (continuous_damping m hm ε)).stronglyMeasurable.mul
      (Lp.stronglyMeasurable v)).aestronglyMeasurable)
  filter_upwards [] with p
  change ‖(damping m hm ε p : ℂ) * representative m hm v p‖ ≤ ‖representative m hm v p‖
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (damping_pos m hm ε p)]
  exact mul_le_of_le_one_left (norm_nonneg _) (damping_le_one m hm ε p)

/-- The multiplier applied to the actual one-particle L² vector. -/
def dampedVector (m : ℝ) (hm : 0 < m) (ε : ℝ≥0) (v : OneParticleSpace m hm) :
    OneParticleSpace m hm :=
  (damped_memLp m hm ε v).toLp (fun p => (damping m hm ε p : ℂ) * representative m hm v p)

theorem dampedVector_ae (m : ℝ) (hm : 0 < m) (ε : ℝ≥0) (v : OneParticleSpace m hm) :
    representative m hm (dampedVector m hm ε v) =ᵐ[massShellMeasure m hm]
      fun p => (damping m hm ε p : ℂ) * representative m hm v p :=
  (damped_memLp m hm ε v).coeFn_toLp

set_option backward.isDefEq.respectTransparency false in
/-- Gaussian damping is a contraction on the original Hilbert space. -/
theorem dampedVector_norm_le (m : ℝ) (hm : 0 < m) (ε : ℝ≥0) (v : OneParticleSpace m hm) :
    ‖dampedVector m hm ε v‖ ≤ ‖v‖ := by
  apply Lp.norm_le_norm_of_ae_le
  filter_upwards [dampedVector_ae m hm ε v] with p hp
  change ‖representative m hm (dampedVector m hm ε v) p‖ ≤ ‖representative m hm v p‖
  rw [hp, norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (damping_pos m hm ε p)]
  exact mul_le_of_le_one_left (norm_nonneg _) (damping_le_one m hm ε p)

@[simp] theorem dampedVector_zero_width (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm) :
    dampedVector m hm 0 v = v := by
  apply Lp.ext
  filter_upwards [dampedVector_ae m hm 0 v] with p hp
  simpa only [damping_zero, Complex.ofReal_one, one_mul] using hp

/-- The exact positive phase in the existing mass-shell Fourier formula. -/
def shellPhase (m : ℝ) (hm : 0 < m) (z : ClassicalParameter) (p : Momentum) : ℂ :=
  Complex.exp (((2 * Real.pi * (onShellEnergy m hm p * z.1 + inner ℝ p z.2) : ℝ) : ℂ) * Complex.I)

theorem shellPhase_norm (m : ℝ) (hm : 0 < m) (z : ClassicalParameter) (p : Momentum) :
    ‖shellPhase m hm z p‖ = 1 := Complex.norm_exp_ofReal_mul_I _

theorem shellPhase_time_sub (m : ℝ) (hm : 0 < m) (z : ClassicalParameter)
    (p : Momentum) (s : ℝ) :
    shellPhase m hm (z.1 - s, z.2) p = shellPhase m hm z p *
      Complex.exp (((-2 * Real.pi * onShellEnergy m hm p) * s : ℝ) * Complex.I) := by
  rw [shellPhase, shellPhase, ← Complex.exp_add]
  congr 1
  push_cast
  ring

/-- The time integral of the original complex coefficient. -/
def gaussianFourier (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) : ℂ :=
  ∫ s, (kernel ε hε s : ℂ) * coefficientFourier m hm v f (z.1 - s, z.2)

/-- The actual real solution, smoothed in time. -/
def gaussianCoefficient (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) : ℝ :=
  ∫ s, kernel ε hε s * regularizedCoefficient m hm v f (z.1 - s, z.2)

set_option backward.isDefEq.respectTransparency false in
/-- Fubini is earned from the shell L¹ amplitude and Gaussian L¹ weight. -/
theorem gaussianFourier_eq_damped (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    gaussianFourier m hm ε hε v f z =
      coefficientFourier m hm (dampedVector m hm ⟨ε, hε.le⟩ v) f z := by
  let A : Momentum → ℂ := fun p =>
    inner ℂ (representative m hm v p) (massShellRestrictionSchwartz m hm f p)
  have hA : StronglyMeasurable A :=
    (Lp.stronglyMeasurable v).inner (𝕜 := ℂ)
      (massShellRestrictionSchwartz m hm f).continuous.stronglyMeasurable
  have hAi : Integrable (fun p => ‖A p‖) (massShellMeasure m hm) := by
    simpa only [pow_zero, one_mul] using shell_moment_integrable m hm v f 0
  let F : ℝ × Momentum → ℂ := fun q => (kernel ε hε q.1 : ℂ) *
    (shellPhase m hm (z.1 - q.1, z.2) q.2 * A q.2)
  have hF : StronglyMeasurable F := by
    have hp : Continuous (fun q : ℝ × Momentum => shellPhase m hm (z.1 - q.1, z.2) q.2) := by
      have hω := (onShellEnergy_contDiff m hm).continuous
      unfold shellPhase
      fun_prop
    exact ((Complex.continuous_ofReal.comp
      ((continuous_kernel ε hε).comp continuous_fst)).stronglyMeasurable).mul
      (hp.stronglyMeasurable.mul (hA.comp_measurable measurable_snd))
  have hFi : Integrable F (volume.prod (massShellMeasure m hm)) := by
    apply ((integrable_kernel ε hε).mul_prod hAi).mono hF.aestronglyMeasurable
    filter_upwards [] with q
    simp only [F, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_pos (kernel_pos ε hε _), shellPhase_norm, one_mul]
    rw [abs_of_nonneg (norm_nonneg _)]
  calc
    _ = ∫ s, ∫ p, F (s, p) ∂massShellMeasure m hm := by
      unfold gaussianFourier
      congr 1
      ext s
      rw [coefficientFourier_apply, ← integral_const_mul]
      rfl
    _ = ∫ p, (∫ s : ℝ, F (s, p)) ∂massShellMeasure m hm := integral_integral_swap hFi
    _ = ∫ p, shellPhase m hm z p * (damping m hm ⟨ε, hε.le⟩ p : ℂ) * A p
        ∂massShellMeasure m hm := by
      apply integral_congr_ae
      filter_upwards [] with p
      have he : (fun s => F (s, p)) = fun s =>
          ((kernel ε hε s : ℂ) *
            Complex.exp (((-2 * Real.pi * onShellEnergy m hm p) * s : ℝ) * Complex.I)) *
              (shellPhase m hm z p * A p) := by
        ext s
        dsimp [F]
        rw [shellPhase_time_sub]
        ring
      rw [he, integral_mul_const, kernel_fourier]
      have hd : Real.exp (-4 * Real.pi ^ 2 * ε * onShellEnergy m hm p ^ 2) =
          damping m hm ⟨ε, hε.le⟩ p := by
        change Real.exp (-4 * Real.pi ^ 2 * ε * onShellEnergy m hm p ^ 2) =
          Real.exp (-ε * (2 * Real.pi * onShellEnergy m hm p) ^ 2)
        congr 1
        ring
      rw [hd]
      ring
    _ = _ := by
      rw [coefficientFourier_apply]
      apply integral_congr_ae
      filter_upwards [dampedVector_ae m hm ⟨ε, hε.le⟩ v] with p hp
      change shellPhase m hm z p * _ * A p = shellPhase m hm z p * _
      rw [hp]
      simp only [A, RCLike.inner_apply, map_mul, Complex.conj_ofReal]
      ring

/-- The complex coefficient has the same uniform translation-unitary bound. -/
theorem coefficientFourier_bound (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    ‖coefficientFourier m hm v f z‖ ≤ ‖v‖ * ‖massShellRestriction m hm f‖ := by
  rw [coefficientFourier_eq_inner, ← FockAntiunitary.oneParticleTranslation_restriction]
  exact (norm_inner_le_norm _ _).trans_eq
    (congrArg (fun r => ‖v‖ * r)
      ((FockAntiunitary.oneParticleTranslation m hm (spacetime z)).norm_map _))

set_option backward.isDefEq.respectTransparency false in
/-- The actual time convolution is integrable at every spacetime point. -/
theorem gaussianFourier_integrable (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    Integrable (fun s => (kernel ε hε s : ℂ) * coefficientFourier m hm v f (z.1 - s, z.2)) := by
  have hc := (contDiff_coefficientFourier m hm v f).continuous
  apply ((integrable_kernel ε hε).mul_const (‖v‖ * ‖massShellRestriction m hm f‖)).mono
    (((Complex.continuous_ofReal.comp (continuous_kernel ε hε)).mul
      (hc.comp ((continuous_const.sub continuous_id).prodMk
        continuous_const))).aestronglyMeasurable)
  filter_upwards [] with s
  change ‖(kernel ε hε s : ℂ) * coefficientFourier m hm v f (z.1 - s, z.2)‖ ≤
    ‖kernel ε hε s * (‖v‖ * ‖massShellRestriction m hm f‖)‖
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (kernel_pos ε hε s)]
  exact (mul_le_mul_of_nonneg_left (coefficientFourier_bound m hm v f _)
    (kernel_nonneg ε hε s)).trans
    (le_abs_self _)

set_option backward.isDefEq.respectTransparency false in
/-- The real time convolution is the original solution with the earned damped Hilbert vector. -/
theorem gaussianCoefficient_eq_damped (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    gaussianCoefficient m hm ε hε v f z =
      regularizedCoefficient m hm (dampedVector m hm ⟨ε, hε.le⟩ v) f z := by
  rw [regularizedCoefficient_eq_re, ← gaussianFourier_eq_damped m hm ε hε v f z]
  unfold gaussianCoefficient gaussianFourier
  have h := integral_re (gaussianFourier_integrable m hm ε hε v f z)
  simpa only [RCLike.re_eq_complex_re, Complex.mul_re, Complex.ofReal_re,
    Complex.ofReal_im, zero_mul, sub_zero, regularizedCoefficient_eq_re] using h

/-- Joint smoothness follows only after identifying the actual smoothed coefficient. -/
theorem contDiff_gaussianCoefficient (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) :
    ContDiff ℝ ∞ (gaussianCoefficient m hm ε hε v f) := by
  have he := funext (gaussianCoefficient_eq_damped m hm ε hε v f)
  rw [he]
  exact contDiff_regularizedCoefficient _ _ _ _

/-- Gaussian smoothing preserves the actual normalized Klein–Gordon equation. -/
theorem gaussianCoefficient_kleinGordon (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (t : ℝ) (x : Momentum) :
    deriv (deriv (fun s => gaussianCoefficient m hm ε hε v f (s, x))) t -
      Δ (fun y => gaussianCoefficient m hm ε hε v f (t, y)) x +
      (2 * Real.pi * m) ^ 2 * gaussianCoefficient m hm ε hε v f (t, x) = 0 := by
  simp_rw [gaussianCoefficient_eq_damped]
  exact regularizedCoefficient_kleinGordon _ _ _ _ _ _

set_option backward.isDefEq.respectTransparency false in
/-- The norm difference is an integral of the explicit multiplier difference. -/
theorem damped_difference_norm_sq (m : ℝ) (hm : 0 < m) (ε : ℝ≥0)
    (v : OneParticleSpace m hm) :
    ‖dampedVector m hm ε v - v‖ ^ 2 =
      ∫ p, ‖((damping m hm ε p : ℂ) - 1) * representative m hm v p‖ ^ 2
        ∂massShellMeasure m hm := by
  calc
    _ = ∫ p, ‖representative m hm (dampedVector m hm ε v - v) p‖ ^ 2
        ∂massShellMeasure m hm := by
      simpa using norm_toLp_sq (Lp.memLp (dampedVector m hm ε v - v))
    _ = _ := by
      apply integral_congr_ae
      filter_upwards [Lp.coeFn_sub (dampedVector m hm ε v) v,
        dampedVector_ae m hm ε v] with p hs hp
      change representative m hm (dampedVector m hm ε v - v) p =
        representative m hm (dampedVector m hm ε v) p - representative m hm v p at hs
      rw [hs, hp]
      congr 2
      ring

set_option backward.isDefEq.respectTransparency false in
/-- Strong convergence holds for every Hilbert vector; no energy moments are imposed. -/
theorem dampedVector_tendsto (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm) :
    Tendsto (fun ε : ℝ≥0 => dampedVector m hm ε v) (𝓝 0) (𝓝 v) := by
  let F : ℝ≥0 → Momentum → ℝ := fun ε p =>
    ‖((damping m hm ε p : ℂ) - 1) * representative m hm v p‖ ^ 2
  have hmeas (ε : ℝ≥0) : AEStronglyMeasurable (F ε) (massShellMeasure m hm) := by
    exact ((((Complex.continuous_ofReal.comp (continuous_damping m hm ε)).stronglyMeasurable.sub
      stronglyMeasurable_const).mul (Lp.stronglyMeasurable v)).norm.pow 2).aestronglyMeasurable
  have hb (ε : ℝ≥0) (p : Momentum) : ‖F ε p‖ ≤ ‖representative m hm v p‖ ^ 2 := by
    change ‖‖((damping m hm ε p : ℂ) - 1) * representative m hm v p‖ ^ 2‖ ≤ _
    rw [Real.norm_of_nonneg (sq_nonneg _)]
    apply (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).2
    rw [norm_mul, ← Complex.ofReal_one, ← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
    apply mul_le_of_le_one_left (norm_nonneg _)
    apply abs_le.2
    constructor <;> linarith [damping_pos m hm ε p, damping_le_one m hm ε p]
  have hp (p : Momentum) : Tendsto (fun ε : ℝ≥0 => F ε p) (𝓝 0) (𝓝 0) := by
    have hc : Continuous (fun ε : ℝ≥0 => F ε p) := by dsimp [F, damping]; fun_prop
    simpa [F] using hc.tendsto 0
  have ht := tendsto_integral_filter_of_dominated_convergence
    (fun p => ‖representative m hm v p‖ ^ 2)
    (Eventually.of_forall hmeas) (Eventually.of_forall fun ε => Eventually.of_forall (hb ε))
    ((Lp.memLp v).norm.integrable_sq) (Eventually.of_forall hp)
  have hz : Tendsto (fun ε : ℝ≥0 => ∫ p, F ε p ∂massShellMeasure m hm) (𝓝 0) (𝓝 0) := by
    simpa only [integral_zero] using ht
  have hs := (Real.continuous_sqrt.tendsto 0).comp hz
  rw [tendsto_iff_norm_sub_tendsto_zero]
  change Tendsto (fun ε : ℝ≥0 => Real.sqrt (∫ p, F ε p ∂massShellMeasure m hm))
    (𝓝 0) (𝓝 (Real.sqrt 0)) at hs
  have he : (fun ε : ℝ≥0 => Real.sqrt (∫ p, F ε p ∂massShellMeasure m hm)) =
      fun ε => ‖dampedVector m hm ε v - v‖ := by
    ext ε
    change Real.sqrt (∫ p, ‖((damping m hm ε p : ℂ) - 1) * representative m hm v p‖ ^ 2
      ∂massShellMeasure m hm) = _
    rw [← damped_difference_norm_sq, Real.sqrt_sq_eq_abs, abs_of_nonneg (norm_nonneg _)]
  simpa only [he, Real.sqrt_zero] using hs

/-- The actual coefficient is real-linear in its Hilbert vector. -/
theorem regularizedCoefficient_sub (m : ℝ) (hm : 0 < m)
    (v w : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    regularizedCoefficient m hm (v - w) f z =
      regularizedCoefficient m hm v f z - regularizedCoefficient m hm w f z := by
  simp only [regularizedCoefficient, realFunctional_apply, inner_sub_left, Complex.sub_re]

/-- A single Hilbert-space error controls the coefficient error uniformly in real spacetime. -/
theorem gaussianCoefficient_error_bound (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    |gaussianCoefficient m hm ε hε v f z - regularizedCoefficient m hm v f z| ≤
      ‖dampedVector m hm ⟨ε, hε.le⟩ v - v‖ * ‖massShellRestriction m hm f‖ := by
  rw [gaussianCoefficient_eq_damped, ← regularizedCoefficient_sub]
  exact regularizedCoefficient_bound _ _ _ _ _

/-- The geometry-independent error prefactor tends to zero for each actual vector and test. -/
theorem gaussian_error_tendsto_zero (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) :
    Tendsto (fun ε : ℝ≥0 => ‖dampedVector m hm ε v - v‖ * ‖massShellRestriction m hm f‖)
      (𝓝 0) (𝓝 0) := by
  have h := ((dampedVector_tendsto m hm v).sub (tendsto_const_nhds (x := v))).norm.mul_const
    ‖massShellRestriction m hm f‖
  simpa using h

/-- The inherited vanishing cylinder becomes an explicit exponentially small remainder. -/
theorem gaussian_cylinder_leakage (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) {T r δ : ℝ} (hδ : 0 < δ)
    (hvan : ∀ g : SchwartzSpace4,
      Function.support g ⊆ WithLp.ofLp ⁻¹' FreeScalarFiniteTubeGeometry.tube T →
        realFunctional m hm v g = 0)
    (f : SchwartzSpace4) (hf : tsupport f ⊆ Metric.closedBall 0 r)
    (t : ℝ) (x : Momentum) (ht : |t| ≤ T - r - δ)
    (hx : |x 0 - (T + 16)| < 1 / 4 - r ∧ |x 1| < 1 / 4 - r ∧ |x 2| < 1 / 4 - r) :
    |gaussianCoefficient m hm ε hε v f (t, x)| ≤
      (‖v‖ * ‖massShellRestriction m hm f‖) *
        (Real.sqrt 2 * Real.exp (-(δ ^ 2) / (8 * ε))) := by
  have hc := (contDiff_regularizedCoefficient m hm v f).continuous
  apply (tail_leakage_bound ε hε δ hδ
    (fun s => regularizedCoefficient m hm v f (t - s, x))
    ((hc.comp ((continuous_const.sub continuous_id).prodMk continuous_const)).aestronglyMeasurable)
    (‖v‖ * ‖massShellRestriction m hm f‖) (by positivity)
    (fun s => regularizedCoefficient_bound m hm v f _) ?_).2
  intro s hs
  apply regularizedCoefficient_eq_zero_on_cylinder m hm v hvan f hf
  refine ⟨?_, hx⟩
  exact (abs_sub t s).trans_lt (by linarith)

/-- At the Carleman scaling `ε = η/(2τ)`, the earned leakage has an exponential rate in `τ`. -/
theorem gaussian_cylinder_leakage_scaled (m : ℝ) (hm : 0 < m)
    (η τ : ℝ) (hη : 0 < η) (hτ : 0 < τ)
    (v : OneParticleSpace m hm) {T r δ : ℝ} (hδ : 0 < δ)
    (hvan : ∀ g : SchwartzSpace4,
      Function.support g ⊆ WithLp.ofLp ⁻¹' FreeScalarFiniteTubeGeometry.tube T →
        realFunctional m hm v g = 0)
    (f : SchwartzSpace4) (hf : tsupport f ⊆ Metric.closedBall 0 r)
    (t : ℝ) (x : Momentum) (ht : |t| ≤ T - r - δ)
    (hx : |x 0 - (T + 16)| < 1 / 4 - r ∧ |x 1| < 1 / 4 - r ∧ |x 2| < 1 / 4 - r) :
    |gaussianCoefficient m hm (η / (2 * τ)) (by positivity) v f (t, x)| ≤
      (‖v‖ * ‖massShellRestriction m hm f‖) *
        (Real.sqrt 2 * Real.exp (-(δ ^ 2) * τ / (4 * η))) := by
  have he : -(δ ^ 2) / (8 * (η / (2 * τ))) = -(δ ^ 2) * τ / (4 * η) := by
    field_simp
    ring
  simpa only [he] using gaussian_cylinder_leakage m hm (η / (2 * τ)) (by positivity)
    v hδ hvan f hf t x ht hx

set_option backward.isDefEq.respectTransparency false in
/-- Every positive width retains a nonzero actual compact-mode solution.
Strict positivity follows from the positive shell multiplier, not a presumed lower bound. -/
theorem positive_mode_survives (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε) :
    HasCompactSupport (modeTest m hm : Position → ℝ) ∧
      0 < gaussianCoefficient m hm ε hε (modeVector m hm) (modeTest m hm) 0 := by
  refine ⟨(positive_mode_control m hm).1, ?_⟩
  let v := modeVector m hm
  let d := damping m hm ⟨ε, hε.le⟩
  have hn : Integrable (fun p => ‖representative m hm v p‖ ^ 2) (massShellMeasure m hm) :=
    (Lp.memLp v).norm.integrable_sq
  have hd : Integrable (fun p => d p * ‖representative m hm v p‖ ^ 2) (massShellMeasure m hm) := by
    apply hn.bdd_mul (continuous_damping m hm ⟨ε, hε.le⟩).aestronglyMeasurable
    exact Eventually.of_forall fun p => by
      rw [Real.norm_eq_abs, abs_of_pos (damping_pos m hm _ p)]
      exact damping_le_one m hm _ p
  have he : gaussianCoefficient m hm ε hε v (modeTest m hm) 0 =
      ∫ p, d p * ‖representative m hm v p‖ ^ 2 ∂massShellMeasure m hm := by
    rw [gaussianCoefficient_eq_damped, regularizedCoefficient_zero_parameter, realFunctional_apply]
    change (inner ℂ (dampedVector m hm ⟨ε, hε.le⟩ v) v).re = _
    rw [L2.inner_def]
    have hreal := integral_re (L2.integrable_inner (𝕜 := ℂ)
      (dampedVector m hm ⟨ε, hε.le⟩ v) v)
    change (∫ p, (inner ℂ (representative m hm (dampedVector m hm ⟨ε, hε.le⟩ v) p)
      (representative m hm v p)).re ∂massShellMeasure m hm) =
      (∫ p, inner ℂ (representative m hm (dampedVector m hm ⟨ε, hε.le⟩ v) p)
        (representative m hm v p) ∂massShellMeasure m hm).re at hreal
    refine hreal.symm.trans ?_
    apply integral_congr_ae
    filter_upwards [dampedVector_ae m hm ⟨ε, hε.le⟩ v] with p hp
    change (inner ℂ (representative m hm (dampedVector m hm ⟨ε, hε.le⟩ v) p)
      (representative m hm v p)).re = _
    rw [hp]
    change (inner ℂ ((d p : ℂ) • representative m hm v p) (representative m hm v p)).re = _
    rw [inner_smul_left, Complex.conj_ofReal, Complex.mul_re, Complex.ofReal_re,
      Complex.ofReal_im, zero_mul, sub_zero]
    exact congrArg (fun r => d p * r)
      (inner_self_eq_norm_sq (𝕜 := ℂ) (representative m hm v p))
  rw [he]
  apply (integral_pos_iff_support_of_nonneg
    (fun p => mul_nonneg (damping_pos m hm _ p).le (sq_nonneg _)) hd).2
  have hs : Function.support (fun p => d p * ‖representative m hm v p‖ ^ 2) =
      Function.support (fun p => ‖representative m hm v p‖ ^ 2) := by
    ext p
    have hpos : d p ≠ 0 := ne_of_gt (damping_pos m hm ⟨ε, hε.le⟩ p)
    change d p * ‖representative m hm v p‖ ^ 2 ≠ 0 ↔ ‖representative m hm v p‖ ^ 2 ≠ 0
    exact ⟨fun h => (mul_ne_zero_iff.mp h).2, fun h => mul_ne_zero hpos h⟩
  rw [hs, ← integral_pos_iff_support_of_nonneg (fun p => sq_nonneg _) hn]
  have hnorm : ‖v‖ ^ 2 = ∫ p, ‖representative m hm v p‖ ^ 2 ∂massShellMeasure m hm := by
    simpa using norm_toLp_sq (Lp.memLp v)
  rw [← hnorm]
  exact sq_pos_of_pos (norm_pos_iff.2 (modeVector_ne_zero m hm))

/-- The zero-vector control uses the actual convolution. -/
theorem gaussian_zero_vector (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (f : SchwartzSpace4) : gaussianCoefficient m hm ε hε 0 f = 0 := by
  ext z
  simp [gaussianCoefficient, zero_vector_control]

/-- The real-valued convolution also has an actual integrable representative. -/
theorem gaussianCoefficient_integrable (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    Integrable (fun s => kernel ε hε s * regularizedCoefficient m hm v f (z.1 - s, z.2)) := by
  simpa only [RCLike.re_eq_complex_re, Complex.mul_re, Complex.ofReal_re,
    Complex.ofReal_im, zero_mul, sub_zero, regularizedCoefficient_eq_re] using
      (gaussianFourier_integrable m hm ε hε v f z).re

/-- The smoothing keeps the original translation-unitary bound. -/
theorem gaussianCoefficient_bound (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    |gaussianCoefficient m hm ε hε v f z| ≤ ‖v‖ * ‖massShellRestriction m hm f‖ := by
  rw [gaussianCoefficient_eq_damped]
  exact (regularizedCoefficient_bound _ _ _ _ _).trans
    (mul_le_mul_of_nonneg_right (dampedVector_norm_le _ _ _ _) (norm_nonneg _))

#check gaussianFourier_eq_damped
#check gaussianCoefficient_kleinGordon
#check gaussian_cylinder_leakage_scaled
#check positive_mode_survives

assert_pure_kernel damping
assert_pure_kernel damping_pos
assert_pure_kernel damping_le_one
assert_pure_kernel continuous_damping
assert_pure_kernel damping_zero
assert_pure_kernel damped_memLp
assert_pure_kernel dampedVector
assert_pure_kernel dampedVector_ae
assert_pure_kernel dampedVector_norm_le
assert_pure_kernel dampedVector_zero_width
assert_pure_kernel shellPhase
assert_pure_kernel shellPhase_norm
assert_pure_kernel shellPhase_time_sub
assert_pure_kernel gaussianFourier
assert_pure_kernel gaussianCoefficient
assert_pure_kernel gaussianFourier_eq_damped
assert_pure_kernel coefficientFourier_bound
assert_pure_kernel gaussianFourier_integrable
assert_pure_kernel gaussianCoefficient_eq_damped
assert_pure_kernel contDiff_gaussianCoefficient
assert_pure_kernel gaussianCoefficient_kleinGordon
assert_pure_kernel damped_difference_norm_sq
assert_pure_kernel dampedVector_tendsto
assert_pure_kernel regularizedCoefficient_sub
assert_pure_kernel gaussianCoefficient_error_bound
assert_pure_kernel gaussian_error_tendsto_zero
assert_pure_kernel gaussian_cylinder_leakage
assert_pure_kernel gaussian_cylinder_leakage_scaled
assert_pure_kernel positive_mode_survives
assert_pure_kernel gaussian_zero_vector
assert_pure_kernel gaussianCoefficient_integrable
assert_pure_kernel gaussianCoefficient_bound
#print axioms positive_mode_survives
#print axioms gaussian_cylinder_leakage_scaled
#print axioms dampedVector_tendsto
#print axioms gaussianCoefficient_error_bound
#print axioms gaussianCoefficient_kleinGordon
#print axioms gaussianFourier_eq_damped
#print axioms dampedVector_norm_le

end PhysProof.FreeScalarGaussianTimeLocalization
