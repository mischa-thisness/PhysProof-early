import PhysProof.Physics.QFT.FreeField.PauliJordanWaveEquation
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Complex.RealDeriv

/-!
# Equal-time data for the actual massive Pauli–Jordan kernel

For a real spatial Schwartz test `h`, the time kernel is twice the imaginary
part of the integral of `exp (2π i t ωp) * (fourierInv h)(p)` against the existing
mass-shell measure `d³p/(2ωp)`. This leaf proves its value at time zero is zero
and its testwise time derivative is `2π * h 0`. The sign and coefficient follow
from the positive-exponent inverse Fourier convention used by the scalar field.

The derivative is a scalar derivative after pairing with each test; no derivative
in the strong topology of distributions is asserted. Identification of the
four-dimensional `distribution` with the time integral of this family still
requires a Schwartz time-slicing/Fubini theorem. Finite propagation and the
Schwartz causal-boundary approximation remain separate construction tasks.
These equal-time identities alone do not retire free-field locality.

Charter layers 2 and 9. Reference: Streater–Wightman, *PCT, Spin and Statistics*, §3.3.
-/

noncomputable section

open MeasureTheory FourierTransform
open scoped ComplexConjugate Topology

namespace PhysProof.PauliJordan

/-- Real spatial test functions, matching the real spacetime test convention. -/
abbrev SpatialSchwartz := SchwartzMap Momentum ℝ

/-- Spatial inverse Fourier transform of a real test, as a continuous real-linear map. -/
def spatialInverseFourier : SpatialSchwartz →L[ℝ] SchwartzMap Momentum ℂ :=
  ((fourierInvCLM ℂ (SchwartzMap Momentum ℂ)).restrictScalars ℝ).comp
    (SchwartzMap.postcompCLM Complex.ofRealCLM)

/-- The positive-frequency time phase with the existing `2π` convention. -/
def timePhase (m : ℝ) (hm : 0 < m) (t : ℝ) (p : Momentum) : ℂ :=
  Complex.exp ((2 * Real.pi * t * onShellEnergy m hm p : ℝ) * Complex.I)

@[simp] theorem norm_timePhase (m : ℝ) (hm : 0 < m) (t : ℝ) (p : Momentum) :
    ‖timePhase m hm t p‖ = 1 := by
  exact Complex.norm_exp_ofReal_mul_I _

@[simp] theorem timePhase_zero (m : ℝ) (hm : 0 < m) (p : Momentum) :
    timePhase m hm 0 p = 1 := by simp [timePhase]

theorem continuous_timePhase (m : ℝ) (hm : 0 < m) (t : ℝ) :
    Continuous (timePhase m hm t) := by
  unfold timePhase
  exact Complex.continuous_exp.comp
    ((Complex.continuous_ofReal.comp
      (continuous_const.mul (onShellEnergy_contDiff m hm).continuous)).mul continuous_const)

theorem timePhase_mul_integrable (m : ℝ) (hm : 0 < m) (t : ℝ)
    (g : SchwartzMap Momentum ℂ) :
    Integrable (fun p => timePhase m hm t p * g p) (massShellMeasure m hm) :=
  g.integrable.bdd_mul (continuous_timePhase m hm t).aestronglyMeasurable
    (Filter.Eventually.of_forall fun p => le_of_eq (norm_timePhase m hm t p))

/-- Integration against the time phase is continuous on spatial Schwartz space.
The proof uses the actual mass-shell `L¹` bound and does not assume decay of a kernel. -/
def timePhaseIntegral (m : ℝ) (hm : 0 < m) (t : ℝ) :
    SchwartzMap Momentum ℂ →L[ℂ] ℂ :=
  SchwartzMap.mkCLMtoNormedSpace
    (fun g => ∫ p, timePhase m hm t p * g p ∂massShellMeasure m hm)
    (fun f g => by
      simp only [SchwartzMap.add_apply, mul_add]
      exact integral_add (timePhase_mul_integrable m hm t f)
        (timePhase_mul_integrable m hm t g))
    (fun a g => by
      simp only [SchwartzMap.smul_apply, smul_eq_mul, RingHom.id_apply]
      simp_rw [mul_left_comm (timePhase m hm t _) a]
      exact integral_const_mul a _)
    (by
      obtain ⟨k, C, hC, hbound⟩ :=
        SchwartzMap.norm_toLp_le_seminorm ℂ ℂ 1 (massShellMeasure m hm)
      refine ⟨Finset.Iic (k, 0), C, hC, fun g => ?_⟩
      calc
        ‖∫ p, timePhase m hm t p * g p ∂massShellMeasure m hm‖ ≤
            ∫ p, ‖timePhase m hm t p * g p‖ ∂massShellMeasure m hm :=
          norm_integral_le_integral_norm _
        _ = ‖g.toLp 1 (massShellMeasure m hm)‖ := by
          simp only [norm_mul, norm_timePhase, one_mul, SchwartzMap.norm_toLp_one]
        _ ≤ _ := hbound g)

/-- The massive Pauli–Jordan spatial distribution at time `t`, on real tests. -/
def timeKernel (m : ℝ) (hm : 0 < m) (t : ℝ) : SpatialSchwartz →L[ℝ] ℝ :=
  (2 : ℝ) • Complex.imCLM.comp
    (((timePhaseIntegral m hm t).restrictScalars ℝ).comp spatialInverseFourier)

@[simp] theorem timeKernel_apply (m : ℝ) (hm : 0 < m) (t : ℝ) (h : SpatialSchwartz) :
    timeKernel m hm t h =
      2 * (∫ p, timePhase m hm t p * spatialInverseFourier h p
        ∂massShellMeasure m hm).im := rfl

/-- Convert the actual mass-shell integral to its Lebesgue density formula. -/
theorem integral_massShell_eq_density (m : ℝ) (hm : 0 < m) (g : Momentum → ℂ) :
    (∫ p, g p ∂massShellMeasure m hm) =
      ∫ p, (1 / (2 * onShellEnergy m hm p) : ℝ) • g p := by
  unfold massShellMeasure
  have hm_meas : Measurable (fun p => ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))) :=
    Measurable.ennreal_ofReal (measurable_const.div
      (measurable_const.mul (onShellEnergy_contDiff m hm).continuous.measurable))
  rw [integral_withDensity_eq_integral_toReal_smul hm_meas
    (Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)]
  congr 1
  ext p
  rw [ENNReal.toReal_ofReal (massShellDensity_pos m hm p).le]

/-- Reality of spatial tests gives conjugate inverse Fourier values at opposite momenta. -/
theorem spatialInverseFourier_neg (h : SpatialSchwartz) (p : Momentum) :
    spatialInverseFourier h (-p) = conj (spatialInverseFourier h p) := by
  change fourierInv (SchwartzMap.postcompCLM Complex.ofRealCLM h) (-p) =
    conj (fourierInv (SchwartzMap.postcompCLM Complex.ofRealCLM h) p)
  simp only [SchwartzMap.fourierInv_coe, Real.fourierInv_eq']
  refine Eq.trans ?_ (integral_conj (𝕜 := ℂ))
  congr 1 with x
  have hx : SchwartzMap.postcompCLM Complex.ofRealCLM h x = (h x : ℂ) := rfl
  simp only [inner_neg_right, smul_eq_mul, map_mul, ← Complex.exp_conj,
    hx, Complex.conj_ofReal, Complex.conj_I]
  congr 2
  push_cast
  ring

/-- Fourier inversion at the spatial origin fixes the initial-velocity normalization. -/
theorem integral_spatialInverseFourier (h : SpatialSchwartz) :
    (∫ p, spatialInverseFourier h p) = (h 0 : ℂ) := by
  have hi := congrArg (fun g : SchwartzMap Momentum ℂ => g 0)
    (fourier_fourierInv_eq (F := SchwartzMap Momentum ℂ)
      (SchwartzMap.postcompCLM Complex.ofRealCLM h))
  change fourier (fourierInv (SchwartzMap.postcompCLM Complex.ofRealCLM h) :
    SchwartzMap Momentum ℂ) 0 = (h 0 : ℂ) at hi
  rw [SchwartzMap.fourier_coe, Real.fourier_eq] at hi
  simp only [inner_zero_right, neg_zero, AddChar.map_zero_eq_one, one_smul] at hi
  exact hi

/-- Zero displacement at time zero, proved by momentum reflection and real tests. -/
theorem timeKernel_zero (m : ℝ) (hm : 0 < m) : timeKernel m hm 0 = 0 := by
  ext h
  rw [timeKernel_apply]
  simp only [timePhase_zero, one_mul, ContinuousLinearMap.zero_apply]
  rw [integral_massShell_eq_density]
  let G : Momentum → ℂ := fun p =>
    (1 / (2 * onShellEnergy m hm p) : ℝ) • spatialInverseFourier h p
  have hneg (p : Momentum) : G (-p) = conj (G p) := by
    have hw : onShellEnergy m hm (-p) = onShellEnergy m hm p := by
      simp [onShellEnergy]
    change (1 / (2 * onShellEnergy m hm (-p)) : ℝ) • spatialInverseFourier h (-p) = _
    rw [hw, spatialInverseFourier_neg]
    exact (Complex.conjCLE.map_smul (1 / (2 * onShellEnergy m hm p))
      (spatialInverseFourier h p)).symm
  have hc : (∫ p, G p) = conj (∫ p, G p) := by
    calc
      (∫ p, G p) = ∫ p, G (-p) := (integral_neg_eq_self G volume).symm
      _ = ∫ p, conj (G p) := integral_congr_ae (Filter.Eventually.of_forall hneg)
      _ = conj (∫ p, G p) := integral_conj
  have hi := congrArg Complex.im hc
  simp only [Complex.conj_im] at hi
  change 2 * (∫ p, G p).im = 0
  linarith

private def densityTimeIntegrand (m : ℝ) (hm : 0 < m)
    (g : SchwartzMap Momentum ℂ) (t : ℝ) (p : Momentum) : ℂ :=
  ((1 / (2 * onShellEnergy m hm p) : ℝ) : ℂ) * (timePhase m hm t p * g p)

private theorem densityTimeIntegrand_integrable (m : ℝ) (hm : 0 < m)
    (g : SchwartzMap Momentum ℂ) (t : ℝ) :
    Integrable (densityTimeIntegrand m hm g t) := by
  have hphase : Integrable (fun p => timePhase m hm t p * g p) :=
    g.integrable.bdd_mul (continuous_timePhase m hm t).aestronglyMeasurable
      (Filter.Eventually.of_forall fun p => le_of_eq (norm_timePhase m hm t p))
  apply hphase.bdd_mul (c := 1 / (2 * m))
  · exact (Complex.continuous_ofReal.comp
      (continuous_const.div (continuous_const.mul (onShellEnergy_contDiff m hm).continuous)
        (fun p => ne_of_gt (mul_pos two_pos (onShellEnergy_pos m hm p))))).aestronglyMeasurable
  · filter_upwards [] with p
    simpa only [Complex.norm_real, Real.norm_eq_abs,
      abs_of_pos (massShellDensity_pos m hm p)] using
      massShellDensity_le m hm p

private theorem hasDerivAt_densityTimeIntegrand (m : ℝ) (hm : 0 < m)
    (g : SchwartzMap Momentum ℂ) (t : ℝ) (p : Momentum) :
    HasDerivAt (fun s => densityTimeIntegrand m hm g s p)
      ((Real.pi : ℂ) * Complex.I * timePhase m hm t p * g p) t := by
  have hd := ((((hasDerivAt_id t).const_mul (2 * Real.pi)).mul_const
    (onShellEnergy m hm p)).ofReal_comp.mul_const Complex.I).cexp
  have hd' := (hd.mul_const (g p)).const_mul
    ((1 / (2 * onShellEnergy m hm p) : ℝ) : ℂ)
  refine (hd'.congr_of_eventuallyEq (Filter.Eventually.of_forall fun s => rfl)).congr_deriv ?_
  simp only [mul_one, id_eq, timePhase]
  have hw : (onShellEnergy m hm p : ℂ) ≠ 0 :=
    Complex.ofReal_ne_zero.mpr (ne_of_gt (onShellEnergy_pos m hm p))
  push_cast
  field_simp [hw]

/-- The positive-frequency integral has a testwise derivative at zero. The
uniform derivative bound is `π * ‖g(p)‖`: the energy cancels the mass-shell density. -/
theorem hasDerivAt_timePhaseIntegral_zero (m : ℝ) (hm : 0 < m)
    (g : SchwartzMap Momentum ℂ) :
    HasDerivAt (fun t : ℝ => timePhaseIntegral m hm t g)
      ((Real.pi : ℂ) * Complex.I * ∫ p, g p) 0 := by
  let F' : ℝ → Momentum → ℂ := fun t p =>
    (Real.pi : ℂ) * Complex.I * timePhase m hm t p * g p
  have hderiv := hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (μ := (volume : Measure Momentum)) (F := densityTimeIntegrand m hm g)
    (F' := F') (x₀ := (0 : ℝ)) (s := Set.univ)
    (bound := fun p => Real.pi * ‖g p‖) (Filter.univ_mem)
    (Filter.Eventually.of_forall fun t => (densityTimeIntegrand_integrable m hm g t).1)
    (densityTimeIntegrand_integrable m hm g 0)
    (((continuous_const.mul (continuous_timePhase m hm 0)).mul g.continuous).aestronglyMeasurable)
    (Filter.Eventually.of_forall fun p t _ => by
      simp [F', abs_of_pos Real.pi_pos])
    (g.integrable.norm.const_mul Real.pi)
    (Filter.Eventually.of_forall fun p t _ => hasDerivAt_densityTimeIntegrand m hm g t p)
  have heq (t : ℝ) : timePhaseIntegral m hm t g =
      ∫ p, densityTimeIntegrand m hm g t p := by
    change (∫ p, timePhase m hm t p * g p ∂massShellMeasure m hm) = _
    rw [integral_massShell_eq_density]
    simp only [densityTimeIntegrand, Complex.real_smul, Complex.ofReal_div,
      Complex.ofReal_mul, Complex.ofReal_ofNat, Complex.ofReal_one]
  simp only [F', timePhase_zero, mul_one] at hderiv
  exact (hderiv.2.congr_of_eventuallyEq (Filter.Eventually.of_forall heq)).congr_deriv
    (integral_const_mul _ _)

/-- Equal-time initial velocity in the actual positive-exponent `2π` convention.
This is differentiation after pairing with any real spatial Schwartz test. -/
theorem hasDerivAt_timeKernel_zero (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) :
    HasDerivAt (fun t : ℝ => timeKernel m hm t h) (2 * Real.pi * h 0) 0 := by
  have hd := (Complex.imCLM.hasFDerivAt.comp_hasDerivAt 0
    (hasDerivAt_timePhaseIntegral_zero m hm (spatialInverseFourier h))).const_mul 2
  rw [integral_spatialInverseFourier] at hd
  simpa [timeKernel, Complex.mul_im, mul_assoc] using hd

/-- A compactly supported real test shows this family is not identically zero.
Its value at the spatial origin is one, so its initial velocity is `2π ≠ 0`. -/
theorem timeKernel_nonzero (m : ℝ) (hm : 0 < m) :
    ∃ h : SpatialSchwartz, ∃ t : ℝ, timeKernel m hm t h ≠ 0 := by
  let b : ContDiffBump (0 : Momentum) := ⟨1, 2, by norm_num, by norm_num⟩
  let h : SpatialSchwartz := b.hasCompactSupport.toSchwartzMap b.contDiff
  have h0 : h 0 = 1 := b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])
  refine ⟨h, ?_⟩
  by_contra hz
  push Not at hz
  have heq : (fun t : ℝ => timeKernel m hm t h) = fun _ => 0 := funext hz
  have hd := hasDerivAt_timeKernel_zero m hm h
  rw [heq, h0] at hd
  have hpi := hd.unique (hasDerivAt_const (0 : ℝ) (0 : ℝ))
  have : Real.pi = 0 := by linarith
  exact Real.pi_ne_zero this

#check timeKernel
#check hasDerivAt_timeKernel_zero

example (m : ℝ) (hm : 0 < m) : timeKernel m hm 0 (0 : SpatialSchwartz) = 0 := by simp

assert_pure_kernel timePhaseIntegral
assert_pure_kernel timePhase_mul_integrable
assert_pure_kernel integral_massShell_eq_density
assert_pure_kernel spatialInverseFourier_neg
assert_pure_kernel integral_spatialInverseFourier
assert_pure_kernel timeKernel_zero
assert_pure_kernel hasDerivAt_timePhaseIntegral_zero
assert_pure_kernel hasDerivAt_timeKernel_zero
assert_pure_kernel timeKernel_nonzero

#print axioms timeKernel_zero
#print axioms hasDerivAt_timeKernel_zero
#print axioms timeKernel_nonzero

end PhysProof.PauliJordan
