import PhysProof.Physics.QFT.FreeField.FreeScalarLocalRealKleinGordon
import PhysProof.Physics.QFT.FreeField.PauliJordanClassicalSolution
import PhysProof.Physics.QFT.FreeField.FockAntiunitaryTranslations

/-!
# Smooth regularization of the actual real Klein–Gordon functional

An arbitrary one-particle Hilbert vector is paired with translated real Schwartz
smearings. All polynomial shell moments follow from the Schwartz factor, without
energy-moment hypotheses on the vector. The Fourier phase and the shell measure
are those of the public mass-shell restriction. Unique continuation beyond the
earned vanishing cylinder is a separate, unproved obligation.
-/

noncomputable section
open Set Filter MeasureTheory FourierTransform
open scoped Topology Laplacian ContDiff

namespace PhysProof.FreeScalarKleinGordonRegularization
open PauliJordan FreeScalarLocalRealKleinGordon

/-- The actual spacetime translation associated to the classical parameter. -/
def spacetime (z : ClassicalParameter) : MinkowskiSpace := Fin.cons z.1 (WithLp.ofLp z.2)

/-- The original real functional, evaluated on actual translated real tests. -/
def regularizedCoefficient (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm)
    (f : SchwartzSpace4) (z : ClassicalParameter) : ℝ :=
  realFunctional m hm v (poincareActTestFn (spacetime z, (1 : SL2C)) f)

/-- The existing L² representative, with its coercion made explicit through the public alias. -/
def representative (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm) : Momentum → ℂ :=
  @CoeFun.coe (Lp ℂ 2 (massShellMeasure m hm)) (fun _ => Momentum → ℂ) Lp.instCoeFun v

/-- Its Fourier amplitude uses the measurable representative of the arbitrary L² vector. -/
def amplitude (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm)
    (f : SchwartzSpace4) (q : ClassicalParameter) : ℂ :=
  inner ℂ ((representative m hm v) q.2) (massShellRestrictionSchwartz m hm f q.2)

theorem stronglyMeasurable_amplitude (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) :
    StronglyMeasurable (amplitude m hm v f) :=
  ((Lp.stronglyMeasurable v).comp_measurable measurable_snd).inner (𝕜 := ℂ)
    ((massShellRestrictionSchwartz m hm f).continuous.stronglyMeasurable.comp_measurable
      measurable_snd)

/-- The Schwartz factor supplies every energy moment in L². -/
def weightedRestriction (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (n : ℕ) :
    SchwartzMap Momentum ℂ :=
  SchwartzMap.smulLeftCLM ℂ (fun p => (onShellEnergy m hm p : ℂ) ^ n)
    (massShellRestrictionSchwartz m hm f)

theorem weightedRestriction_apply (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    (n : ℕ) (p : Momentum) :
    weightedRestriction m hm f n p =
      (onShellEnergy m hm p : ℂ) ^ n * massShellRestrictionSchwartz m hm f p := by
  exact SchwartzMap.smulLeftCLM_apply_apply
    ((Complex.ofRealCLM.hasTemperateGrowth.comp
      (onShellEnergy_hasTemperateGrowth m hm)).pow n) _ p

/-- Cauchy–Schwarz against the arbitrary L² vector earns the weighted L¹ bound. -/
theorem shell_moment_integrable (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (n : ℕ) :
    Integrable (fun p => onShellEnergy m hm p ^ n *
      ‖inner ℂ ((representative m hm v) p) (massShellRestrictionSchwartz m hm f p)‖)
      (massShellMeasure m hm) := by
  let g := weightedRestriction m hm f n
  have hi := (L2.integrable_inner (𝕜 := ℂ) v (g.toLp 2 (massShellMeasure m hm))).norm
  apply hi.congr
  filter_upwards [g.coeFn_toLp 2 (massShellMeasure m hm)] with p hp
  rw [hp]
  change ‖inner ℂ ((representative m hm v) p) (weightedRestriction m hm f n p)‖ = _
  rw [weightedRestriction_apply]
  change ‖inner ℂ (representative m hm v p)
    ((onShellEnergy m hm p : ℂ) ^ n • massShellRestrictionSchwartz m hm f p)‖ = _
  rw [inner_smul_right, norm_mul, norm_pow, Complex.norm_real,
    Real.norm_eq_abs, abs_of_pos (onShellEnergy_pos m hm p)]

/-- All moments for the actual pushforward measure; no off-shell regularity is assumed. -/
theorem amplitude_moment_integrable (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (n : ℕ) :
    Integrable (fun q => ‖q‖ ^ n * ‖amplitude m hm v f q‖)
      (classicalShellMeasure m hm) := by
  apply (integrable_map_measure
    ((continuous_norm.pow n).stronglyMeasurable.mul
      (stronglyMeasurable_amplitude m hm v f).norm).aestronglyMeasurable
    (continuous_classicalShell m hm).aemeasurable).2
  simpa only [Function.comp_def, Pi.mul_apply, norm_classicalShell, amplitude, classicalShell] using
    shell_moment_integrable m hm v f n

/-- A joint Fourier integral over the actual shell pushforward. -/
def coefficientFourier (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm)
    (f : SchwartzSpace4) : ClassicalParameter → ℂ :=
  VectorFourier.fourierIntegral Real.fourierChar (classicalShellMeasure m hm)
    classicalPairing.toLinearMap₁₂ (amplitude m hm v f)

theorem contDiff_coefficientFourier (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) :
    ContDiff ℝ ∞ (coefficientFourier m hm v f) :=
  VectorFourier.contDiff_fourierIntegral classicalPairing
    (fun n _ => amplitude_moment_integrable m hm v f n)

/-- The positive Fourier phase after undoing the shell pushforward. -/
theorem coefficientFourier_apply (m : ℝ) (hm : 0 < m)
    (v : OneParticleSpace m hm) (f : SchwartzSpace4) (z : ClassicalParameter) :
    coefficientFourier m hm v f z =
      ∫ p, Complex.exp (((2 * Real.pi *
        (onShellEnergy m hm p * z.1 + inner ℝ p z.2) : ℝ) : ℂ) * Complex.I) *
          inner ℂ ((representative m hm v) p) (massShellRestrictionSchwartz m hm f p) ∂massShellMeasure m hm := by
  unfold coefficientFourier VectorFourier.fourierIntegral classicalShellMeasure
  rw [integral_map (continuous_classicalShell m hm).aemeasurable]
  · apply integral_congr_ae
    filter_upwards with p
    simp only [ContinuousLinearMap.toLinearMap₁₂_apply, classicalPairing_apply,
      classicalShell, neg_neg, amplitude, Circle.smul_def, smul_eq_mul,
      Real.fourierChar_apply]
  · exact (((Real.continuous_fourierChar.comp
      ((classicalPairing.flip z).continuous.neg))).stronglyMeasurable.smul
        (stronglyMeasurable_amplitude m hm v f)).aestronglyMeasurable

assert_pure_kernel spacetime
assert_pure_kernel regularizedCoefficient
assert_pure_kernel representative
assert_pure_kernel amplitude
assert_pure_kernel stronglyMeasurable_amplitude
assert_pure_kernel weightedRestriction
assert_pure_kernel weightedRestriction_apply
assert_pure_kernel shell_moment_integrable
assert_pure_kernel amplitude_moment_integrable
assert_pure_kernel coefficientFourier
assert_pure_kernel contDiff_coefficientFourier
assert_pure_kernel coefficientFourier_apply
#print axioms shell_moment_integrable
#print axioms contDiff_coefficientFourier
end PhysProof.FreeScalarKleinGordonRegularization
