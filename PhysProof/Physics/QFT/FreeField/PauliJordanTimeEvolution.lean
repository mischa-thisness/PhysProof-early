import PhysProof.Physics.QFT.FreeField.PauliJordanTimeSlicing

/-!
# All-time testwise evolution of the actual Pauli–Jordan kernel

The energy multiplier preserves spatial Schwartz space. Differentiation under
the actual mass-shell integral gives first and second time derivatives at
every time, as continuous real-linear functionals of the real test.
The second derivative is the kernel applied to the actual spatial Laplacian
minus `(2πm)²`. No differential equation is assumed.

These are testwise derivatives. No strong derivative in a distribution-space
topology, joint classical regularity, finite propagation, or causal support is
asserted here. Those remain separate steps toward free-field locality.
-/

noncomputable section

open MeasureTheory FourierTransform LineDeriv
open scoped Topology Laplacian

namespace PhysProof.PauliJordan

/-- Multiplication by the actual positive shell energy, as a Schwartz-space CLM. -/
def energyMultiplier (m : ℝ) (hm : 0 < m) :
    SchwartzMap Momentum ℂ →L[ℂ] SchwartzMap Momentum ℂ :=
  SchwartzMap.smulLeftCLM ℂ (fun p => (onShellEnergy m hm p : ℂ))

@[simp] theorem energyMultiplier_apply (m : ℝ) (hm : 0 < m)
    (g : SchwartzMap Momentum ℂ) (p : Momentum) :
    energyMultiplier m hm g p = (onShellEnergy m hm p : ℂ) * g p := by
  have hg : Function.HasTemperateGrowth (fun p => (onShellEnergy m hm p : ℂ)) :=
    Complex.ofRealCLM.hasTemperateGrowth.comp (onShellEnergy_hasTemperateGrowth m hm)
  rw [energyMultiplier, SchwartzMap.smulLeftCLM_apply_apply hg]
  rfl

/-- The time derivative multiplier for the positive `2π` phase. -/
def timeMultiplier (m : ℝ) (hm : 0 < m) :
    SchwartzMap Momentum ℂ →L[ℂ] SchwartzMap Momentum ℂ :=
  (2 * (Real.pi : ℂ) * Complex.I) • energyMultiplier m hm

@[simp] theorem timeMultiplier_apply (m : ℝ) (hm : 0 < m)
    (g : SchwartzMap Momentum ℂ) (p : Momentum) :
    timeMultiplier m hm g p =
      (2 * (Real.pi : ℂ) * Complex.I) * (onShellEnergy m hm p : ℂ) * g p := by
  simp only [timeMultiplier, ContinuousLinearMap.smul_apply, SchwartzMap.smul_apply,
    energyMultiplier_apply, smul_eq_mul, mul_assoc]

/-- The derivative majorant is integrable for the original mass-shell measure. -/
theorem energy_norm_mul_integrable (m : ℝ) (hm : 0 < m)
    (g : SchwartzMap Momentum ℂ) :
    Integrable (fun p => onShellEnergy m hm p * ‖g p‖) (massShellMeasure m hm) := by
  have h := ((energyMultiplier m hm g).integrable (μ := massShellMeasure m hm)).norm
  simpa only [energyMultiplier_apply, norm_mul, Complex.norm_real,
    Real.norm_eq_abs, abs_of_pos (onShellEnergy_pos m hm _)] using h

/-- Differentiation of the actual time phase, with its positive sign. -/
theorem hasDerivAt_timePhase (m : ℝ) (hm : 0 < m) (t : ℝ) (p : Momentum) :
    HasDerivAt (fun s => timePhase m hm s p)
      ((2 * (Real.pi : ℂ) * Complex.I) * (onShellEnergy m hm p : ℂ) *
        timePhase m hm t p) t := by
  have hd := ((((hasDerivAt_id t).const_mul (2 * Real.pi)).mul_const
    (onShellEnergy m hm p)).ofReal_comp.mul_const Complex.I).cexp
  refine hd.congr_deriv ?_
  simp only [timePhase, id_eq, mul_one]
  push_cast
  ring

/-- All-time differentiation after pairing with any complex spatial Schwartz test.
The majorant `2π ω(p) ‖g(p)‖` is integrable independently of time. -/
theorem hasDerivAt_timePhaseIntegral (m : ℝ) (hm : 0 < m)
    (g : SchwartzMap Momentum ℂ) (t : ℝ) :
    HasDerivAt (fun s : ℝ => timePhaseIntegral m hm s g)
      (timePhaseIntegral m hm t (timeMultiplier m hm g)) t := by
  let F' : ℝ → Momentum → ℂ := fun s p =>
    timePhase m hm s p * timeMultiplier m hm g p
  have hderiv := hasDerivAt_integral_of_dominated_loc_of_deriv_le
    (μ := massShellMeasure m hm)
    (F := fun s p => timePhase m hm s p * g p) (F' := F')
    (x₀ := t) (s := Set.univ)
    (bound := fun p => (2 * Real.pi) * (onShellEnergy m hm p * ‖g p‖))
    (Filter.univ_mem)
    (Filter.Eventually.of_forall fun s => (timePhase_mul_integrable m hm s g).1)
    (timePhase_mul_integrable m hm t g)
    (timePhase_mul_integrable m hm t (timeMultiplier m hm g)).1
    (Filter.Eventually.of_forall fun p s _ => by
      simp [F', timeMultiplier_apply, norm_timePhase,
        abs_of_pos Real.pi_pos, abs_of_pos (onShellEnergy_pos m hm p), mul_assoc])
    ((energy_norm_mul_integrable m hm g).const_mul (2 * Real.pi))
    (Filter.Eventually.of_forall fun p s _ => by
      convert (hasDerivAt_timePhase m hm s p).mul_const (g p) using 1
      simp only [F', timeMultiplier_apply]
      ring)
  exact hderiv.2

/-- The actual first time derivative, as a real CLM on real spatial tests. -/
def timeVelocity (m : ℝ) (hm : 0 < m) (t : ℝ) : SpatialSchwartz →L[ℝ] ℝ :=
  (2 : ℝ) • Complex.imCLM.comp
    ((((timePhaseIntegral m hm t).comp (timeMultiplier m hm)).restrictScalars ℝ).comp
      spatialInverseFourier)

/-- The actual second time derivative, before identifying the spatial operator. -/
def timeAcceleration (m : ℝ) (hm : 0 < m) (t : ℝ) : SpatialSchwartz →L[ℝ] ℝ :=
  (2 : ℝ) • Complex.imCLM.comp
    ((((timePhaseIntegral m hm t).comp
      ((timeMultiplier m hm).comp (timeMultiplier m hm))).restrictScalars ℝ).comp
        spatialInverseFourier)

/-- First derivative at every time; no equation or support condition is assumed. -/
theorem hasDerivAt_timeKernel (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (t : ℝ) :
    HasDerivAt (fun s : ℝ => timeKernel m hm s h) (timeVelocity m hm t h) t := by
  exact (Complex.imCLM.hasFDerivAt.comp_hasDerivAt t
    (hasDerivAt_timePhaseIntegral m hm (spatialInverseFourier h) t)).const_mul 2

/-- Second derivative at every time, obtained by differentiating the first multiplier again. -/
theorem hasDerivAt_timeVelocity (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (t : ℝ) :
    HasDerivAt (fun s : ℝ => timeVelocity m hm s h) (timeAcceleration m hm t h) t := by
  exact (Complex.imCLM.hasFDerivAt.comp_hasDerivAt t
    (hasDerivAt_timePhaseIntegral m hm
      (timeMultiplier m hm (spatialInverseFourier h)) t)).const_mul 2

/-- Spatial coordinate differentiation on the same real Schwartz space. -/
def spatialCoordinateDeriv (i : Fin 3) : SpatialSchwartz →L[ℝ] SpatialSchwartz :=
  lineDerivOpCLM ℝ SpatialSchwartz (EuclideanSpace.single i (1 : ℝ))

/-- The standard spatial Schwartz Laplacian, bundled as a continuous linear map. -/
def spatialLaplacian : SpatialSchwartz →L[ℝ] SpatialSchwartz :=
  laplacianCLM ℝ Momentum SpatialSchwartz

/-- This is the ordinary pointwise Laplacian, not an independently chosen operator. -/
@[simp] theorem spatialLaplacian_apply (h : SpatialSchwartz) (x : Momentum) :
    spatialLaplacian h x = Δ (h : Momentum → ℝ) x :=
  SchwartzMap.laplacian_apply h x

/-- The finite coordinate expression for the actual spatial Laplacian. -/
theorem spatialLaplacian_eq_sum (h : SpatialSchwartz) :
    spatialLaplacian h = ∑ i : Fin 3, spatialCoordinateDeriv i (spatialCoordinateDeriv i h) := by
  have hl := SchwartzMap.laplacian_eq_sum (EuclideanSpace.basisFun (Fin 3) ℝ) h
  simp only [EuclideanSpace.basisFun_apply] at hl
  exact hl

/-- Complexification commutes with spatial directional differentiation. -/
theorem spatialComplex_lineDeriv (v : Momentum) (h : SpatialSchwartz) :
    SchwartzMap.postcompCLM Complex.ofRealCLM (∂_{v} h) =
      ∂_{v} (SchwartzMap.postcompCLM Complex.ofRealCLM h) := by
  ext x
  change Complex.ofRealCLM (fderiv ℝ h x v) =
    fderiv ℝ (Complex.ofRealCLM ∘ (h : Momentum → ℝ)) x v
  rw [(Complex.ofRealCLM.hasFDerivAt.comp x (h.hasFDerivAt x)).fderiv]
  rfl

/-- Spatial inverse Fourier differentiation has the existing negative `2π i pᵢ` factor. -/
theorem spatialInverseFourier_coordinateDeriv (i : Fin 3) (h : SpatialSchwartz)
    (p : Momentum) :
    spatialInverseFourier (spatialCoordinateDeriv i h) p =
      -(2 * (Real.pi : ℂ) * Complex.I) * (p i : ℂ) * spatialInverseFourier h p := by
  have hg : (fun x : Momentum => inner ℝ x (EuclideanSpace.single i (1 : ℝ))).HasTemperateGrowth :=
    ((innerSL ℝ).flip (EuclideanSpace.single i (1 : ℝ))).hasTemperateGrowth
  change (fourierInv (SchwartzMap.postcompCLM Complex.ofRealCLM
    (∂_{EuclideanSpace.single i (1 : ℝ)} h)) : SchwartzMap Momentum ℂ) p = _
  rw [spatialComplex_lineDeriv, SchwartzMap.fourierInv_lineDerivOp_eq]
  simp only [SchwartzMap.smul_apply, SchwartzMap.smulLeftCLM_apply_apply hg]
  have hi : inner ℝ p (EuclideanSpace.single i (1 : ℝ)) = p i := by
    simpa only [one_mul, conj_trivial] using EuclideanSpace.inner_single_right i (1 : ℝ) p
  rw [hi]
  simp only [smul_eq_mul, mul_assoc]
  rfl

/-- The spatial generator with the mass normalization fixed by the Fourier convention. -/
def spatialGenerator (m : ℝ) : SpatialSchwartz →L[ℝ] SpatialSchwartz :=
  spatialLaplacian - (2 * Real.pi * m) ^ 2 • ContinuousLinearMap.id ℝ SpatialSchwartz

set_option backward.isDefEq.respectTransparency false in
/-- The actual shell dispersion identifies the double time multiplier with
the spatial Laplacian minus `(2πm)²`. -/
theorem timeMultiplier_twice_spatialInverseFourier (m : ℝ) (hm : 0 < m)
    (h : SpatialSchwartz) :
    timeMultiplier m hm (timeMultiplier m hm (spatialInverseFourier h)) =
      spatialInverseFourier (spatialGenerator m h) := by
  ext p
  have hnorm : ‖p‖ ^ 2 = ∑ i : Fin 3, (p i) ^ 2 := by
    rw [PiLp.norm_sq_eq_of_L2]
    simp only [Real.norm_eq_abs, sq_abs]
  have hdisp := onShellEnergy_sq m hm p
  rw [hnorm, Fin.sum_univ_three] at hdisp
  simp only [timeMultiplier_apply, spatialGenerator, ContinuousLinearMap.sub_apply,
    ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply, map_sub, map_smul,
    spatialLaplacian_eq_sum, Fin.sum_univ_three, map_add, SchwartzMap.sub_apply,
    SchwartzMap.add_apply, SchwartzMap.smul_apply, spatialInverseFourier_coordinateDeriv,
    Complex.real_smul]
  have hdispC := congrArg (fun x : ℝ => (x : ℂ)) hdisp
  push_cast at hdispC ⊢
  calc
    _ = -((2 * (Real.pi : ℂ)) ^ 2 * (onShellEnergy m hm p : ℂ) ^ 2) *
        spatialInverseFourier h p := by ring_nf; simp [Complex.I_sq]
    _ = _ := by
      rw [hdispC]
      ring_nf
      simp [Complex.I_sq]
      ring

/-- Equality of the actual second-derivative functional with the spatial generator. -/
theorem timeAcceleration_eq (m : ℝ) (hm : 0 < m) (t : ℝ) :
    timeAcceleration m hm t = (timeKernel m hm t).comp (spatialGenerator m) := by
  ext h
  change 2 * (timePhaseIntegral m hm t
    (timeMultiplier m hm (timeMultiplier m hm (spatialInverseFourier h)))).im =
      2 * (timePhaseIntegral m hm t (spatialInverseFourier (spatialGenerator m h))).im
  rw [timeMultiplier_twice_spatialInverseFourier]

/-- Testwise second-order evolution at every time, with no PDE premise. -/
theorem hasDerivAt_timeVelocity_spatialGenerator (m : ℝ) (hm : 0 < m)
    (h : SpatialSchwartz) (t : ℝ) :
    HasDerivAt (fun s : ℝ => timeVelocity m hm s h)
      (timeKernel m hm t (spatialGenerator m h)) t := by
  simpa only [timeAcceleration_eq, ContinuousLinearMap.comp_apply] using
    hasDerivAt_timeVelocity m hm h t

/-- The second ordinary scalar derivative is the actual spatial generator pairing. -/
theorem deriv_deriv_timeKernel (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (t : ℝ) :
    deriv (deriv (fun s : ℝ => timeKernel m hm s h)) t =
      timeKernel m hm t (spatialGenerator m h) := by
  have hv : deriv (fun s : ℝ => timeKernel m hm s h) =
      fun s => timeVelocity m hm s h :=
    funext fun s => (hasDerivAt_timeKernel m hm h s).deriv
  rw [hv]
  exact (hasDerivAt_timeVelocity_spatialGenerator m hm h t).deriv

/-- The new velocity functional agrees with the independently established initial data. -/
@[simp] theorem timeVelocity_zero_apply (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) :
    timeVelocity m hm 0 h = 2 * Real.pi * h 0 :=
  (hasDerivAt_timeKernel m hm h 0).unique (hasDerivAt_timeKernel_zero m hm h)

/-- A compact smooth real test detects a nonzero actual velocity functional. -/
theorem timeVelocity_zero_nonzero (m : ℝ) (hm : 0 < m) :
    ∃ h : SpatialSchwartz, HasCompactSupport (h : Momentum → ℝ) ∧
      timeVelocity m hm 0 h = 2 * Real.pi := by
  let b : ContDiffBump (0 : Momentum) := ⟨1, 2, by norm_num, by norm_num⟩
  let h : SpatialSchwartz := b.hasCompactSupport.toSchwartzMap b.contDiff
  have h0 : h 0 = 1 := b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])
  refine ⟨h, b.hasCompactSupport, ?_⟩
  rw [timeVelocity_zero_apply, h0, mul_one]

/-- The initial velocity CLM is not the zero functional. -/
theorem timeVelocity_zero_ne_zero (m : ℝ) (hm : 0 < m) : timeVelocity m hm 0 ≠ 0 := by
  intro hz
  obtain ⟨h, -, hh⟩ := timeVelocity_zero_nonzero m hm
  have hx := congrArg (fun L : SpatialSchwartz →L[ℝ] ℝ => L h) hz
  change timeVelocity m hm 0 h = 0 at hx
  rw [hh] at hx
  exact mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) Real.pi_ne_zero hx

#check hasDerivAt_timeKernel
#check hasDerivAt_timeVelocity_spatialGenerator

example (h : SpatialSchwartz) (t : ℝ) :
    HasDerivAt (fun s : ℝ => timeVelocity 1 one_pos s h)
      (timeKernel 1 one_pos t (spatialGenerator 1 h)) t :=
  hasDerivAt_timeVelocity_spatialGenerator 1 one_pos h t

assert_pure_kernel energyMultiplier
assert_pure_kernel energy_norm_mul_integrable
assert_pure_kernel hasDerivAt_timePhaseIntegral
assert_pure_kernel hasDerivAt_timeKernel
assert_pure_kernel hasDerivAt_timeVelocity
assert_pure_kernel spatialLaplacian_apply
assert_pure_kernel timeMultiplier_twice_spatialInverseFourier
assert_pure_kernel timeAcceleration_eq
assert_pure_kernel hasDerivAt_timeVelocity_spatialGenerator
assert_pure_kernel deriv_deriv_timeKernel
assert_pure_kernel timeVelocity_zero_apply
assert_pure_kernel timeVelocity_zero_nonzero
assert_pure_kernel timeVelocity_zero_ne_zero

#print axioms hasDerivAt_timeKernel
#print axioms hasDerivAt_timeVelocity_spatialGenerator
#print axioms timeVelocity_zero_ne_zero

end PhysProof.PauliJordan
