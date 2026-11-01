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
    exact ((Complex.continuous_ofReal.comp ((continuous_kernel ε hε).comp continuous_fst)).stronglyMeasurable).mul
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
        unfold damping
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
    (by fun_prop)
  filter_upwards [] with s
  rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos (kernel_pos ε hε s)]
  exact (mul_le_mul_of_nonneg_left (coefficientFourier_bound m hm v f _) (kernel_nonneg ε hε s)).trans
    (le_abs_self _)

set_option backward.isDefEq.respectTransparency false in
/-- The real time convolution is the original solution with the earned damped Hilbert vector. -/
theorem gaussianCoefficient_eq_damped (m : ℝ) (hm : 0 < m) (ε : ℝ) (hε : 0 < ε)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    gaussianCoefficient m hm ε hε v f z =
      regularizedCoefficient m hm (dampedVector m hm ⟨ε, hε.le⟩ v) f z := by
  rw [regularizedCoefficient_eq_re, ← gaussianFourier_eq_damped]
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
#print axioms gaussianCoefficient_kleinGordon
#print axioms gaussianFourier_eq_damped
#print axioms dampedVector_norm_le

end PhysProof.FreeScalarGaussianTimeLocalization
