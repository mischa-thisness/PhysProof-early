import PhysProof.Physics.QFT.FreeField.PauliJordanTimeEvolution

/-!
# The actual Pauli–Jordan classical solution

Reflected translation `h_x(y)=h(x-y)` turns the spatial distribution into a
classical field. Its joint regularity follows from the actual pushforward
mass-shell measure and integrable polynomial moments of a Schwartz amplitude.
The Fourier phase remains positive `2π`; initial velocity is `2π h(x)`.
No finite propagation or causal support is assumed or asserted.
-/

noncomputable section

open MeasureTheory FourierTransform
open scoped Topology Laplacian ContDiff

namespace PhysProof.PauliJordan

/-- Reflection followed by translation, with the convention needed for initial data. -/
def reflectedTranslation (x : Momentum) : SpatialSchwartz →L[ℝ] SpatialSchwartz :=
  (SchwartzMap.compSubConstCLM ℝ x).comp
    (SchwartzMap.compCLMOfContinuousLinearEquiv ℝ
      (LinearIsometryEquiv.neg ℝ).toContinuousLinearEquiv)

@[simp] theorem reflectedTranslation_apply (x : Momentum) (h : SpatialSchwartz) (y : Momentum) :
    reflectedTranslation x h y = h (x - y) := by
  change h (-(y - x)) = _
  rw [neg_sub]

/-- The inverse Fourier transform of the actual reflected translate. -/
theorem spatialInverseFourier_reflectedTranslation (x : Momentum) (h : SpatialSchwartz)
    (p : Momentum) :
    spatialInverseFourier (reflectedTranslation x h) p =
      (Real.fourierChar (inner ℝ x p) : ℂ) * spatialInverseFourier h (-p) := by
  let f : Momentum → ℂ := fun y => (h (-y) : ℂ)
  have ht := congrFun (VectorFourier.fourierIntegral_comp_add_right
    Real.fourierChar volume (-innerₗ Momentum) f (-x)) p
  change fourierInv (fun y => f (y + -x)) p =
    Real.fourierChar ((-innerₗ Momentum) (-x) p) • fourierInv f p at ht
  have hr := Real.fourierInv_comp_linearIsometry
    (LinearIsometryEquiv.neg ℝ (E := Momentum)) (fun y => (h y : ℂ)) p
  change fourierInv f p = fourierInv (fun y => (h y : ℂ)) (-p) at hr
  simp only [LinearMap.neg_apply, innerₗ_apply_apply, inner_neg_left, neg_neg,
    Circle.smul_def, smul_eq_mul] at ht
  rw [hr] at ht
  change fourierInv (SchwartzMap.postcompCLM Complex.ofRealCLM
    (reflectedTranslation x h)) p =
      (Real.fourierChar (inner ℝ x p) : ℂ) *
        fourierInv (SchwartzMap.postcompCLM Complex.ofRealCLM h) (-p)
  simp only [SchwartzMap.fourierInv_coe]
  have hf : (fun y => ((reflectedTranslation x h) y : ℂ)) =
      (fun y => f (y + -x)) := by
    ext y
    simp [f, reflectedTranslation_apply, sub_eq_add_neg]
  change fourierInv (fun y => ((reflectedTranslation x h) y : ℂ)) p = _
  rw [hf]
  exact ht

/-- Time and spatial parameters, with the ordinary product norm. -/
abbrev ClassicalParameter := ℝ × Momentum

/-- The actual positive energy shell, as a map into Fourier frequency space. -/
def classicalShell (m : ℝ) (hm : 0 < m) (p : Momentum) : ClassicalParameter :=
  (onShellEnergy m hm p, p)

theorem continuous_classicalShell (m : ℝ) (hm : 0 < m) :
    Continuous (classicalShell m hm) :=
  (onShellEnergy_contDiff m hm).continuous.prodMk continuous_id

/-- The pushforward of the existing density `d³p/(2ωp)`. -/
def classicalShellMeasure (m : ℝ) (hm : 0 < m) : Measure ClassicalParameter :=
  Measure.map (classicalShell m hm) (massShellMeasure m hm)

/-- Negative bilinear pairing, so Mathlib's Fourier integral has positive phase. -/
def classicalPairing : ClassicalParameter →L[ℝ] ClassicalParameter →L[ℝ] ℝ :=
  -((ContinuousLinearMap.mul ℝ ℝ).bilinearComp
      (ContinuousLinearMap.fst ℝ ℝ Momentum) (ContinuousLinearMap.fst ℝ ℝ Momentum) +
    (show ClassicalParameter →L[ℝ] ClassicalParameter →L[ℝ] ℝ from
      (innerSL ℝ).bilinearComp
        (ContinuousLinearMap.snd ℝ ℝ Momentum) (ContinuousLinearMap.snd ℝ ℝ Momentum)))

@[simp] theorem classicalPairing_apply (q z : ClassicalParameter) :
    classicalPairing q z = -(q.1 * z.1 + inner ℝ q.2 z.2) := rfl

/-- Reflected Fourier amplitude on the shell; it is not assumed Schwartz in four dimensions. -/
def classicalAmplitude (h : SpatialSchwartz) (q : ClassicalParameter) : ℂ :=
  spatialInverseFourier h (-q.2)

theorem continuous_classicalAmplitude (h : SpatialSchwartz) :
    Continuous (classicalAmplitude h) :=
  (spatialInverseFourier h).continuous.comp continuous_snd.neg

/-- On the shell the product norm is exactly the positive energy. -/
theorem norm_classicalShell (m : ℝ) (hm : 0 < m) (p : Momentum) :
    ‖classicalShell m hm p‖ = onShellEnergy m hm p := by
  have hp : ‖p‖ ≤ onShellEnergy m hm p := by
    have hd := onShellEnergy_sq m hm p
    have he := onShellEnergy_pos m hm p
    nlinarith [sq_nonneg m, norm_nonneg p]
  simp only [classicalShell, Prod.norm_mk, Real.norm_eq_abs,
    abs_of_pos (onShellEnergy_pos m hm p), max_eq_left hp]

/-- All shell moments are integrable, from actual Schwartz energy multipliers. -/
theorem classicalAmplitude_moment_integrable (m : ℝ) (hm : 0 < m)
    (h : SpatialSchwartz) (n : ℕ) :
    Integrable (fun q => ‖q‖ ^ n * ‖classicalAmplitude h q‖)
      (classicalShellMeasure m hm) := by
  let g : SchwartzMap Momentum ℂ :=
    SchwartzMap.compCLMOfContinuousLinearEquiv ℂ (LinearIsometryEquiv.neg ℝ).toContinuousLinearEquiv
      (spatialInverseFourier h)
  have hg : Function.HasTemperateGrowth (fun p => (onShellEnergy m hm p : ℂ) ^ n) :=
    (Complex.ofRealCLM.hasTemperateGrowth.comp (onShellEnergy_hasTemperateGrowth m hm)).pow n
  have hi := ((SchwartzMap.smulLeftCLM ℂ (fun p => (onShellEnergy m hm p : ℂ) ^ n) g).integrable
    (μ := massShellMeasure m hm)).norm
  apply (integrable_map_measure
    ((continuous_norm.pow n).mul (continuous_classicalAmplitude h).norm).aestronglyMeasurable
    (continuous_classicalShell m hm).aemeasurable).2
  change Integrable (fun p => ‖classicalShell m hm p‖ ^ n * ‖g p‖) _
  simpa only [norm_classicalShell,
    SchwartzMap.smulLeftCLM_apply_apply hg, norm_smul, norm_pow, Complex.norm_real,
    Real.norm_eq_abs, abs_of_pos (onShellEnergy_pos m hm _)] using hi

/-- The zero moment proves actual integrability of the amplitude. -/
theorem classicalAmplitude_integrable (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) :
    Integrable (classicalAmplitude h) (classicalShellMeasure m hm) := by
  apply (integrable_norm_iff (continuous_classicalAmplitude h).aestronglyMeasurable).mp
  simpa only [pow_zero, one_mul] using classicalAmplitude_moment_integrable m hm h 0

/-- Complex Fourier representation with the original shell measure transported explicitly. -/
def classicalFourier (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) : ClassicalParameter → ℂ :=
  VectorFourier.fourierIntegral Real.fourierChar (classicalShellMeasure m hm)
    classicalPairing.toLinearMap₁₂ (classicalAmplitude h)

/-- Joint smoothness follows from all the proved shell moments. -/
theorem contDiff_classicalFourier (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) :
    ContDiff ℝ ∞ (classicalFourier m hm h) :=
  VectorFourier.contDiff_fourierIntegral classicalPairing
    (fun n _ => classicalAmplitude_moment_integrable m hm h n)

/-- The actual complex integral after undoing the pushforward. -/
theorem classicalFourier_apply (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    classicalFourier m hm h (t, x) =
      ∫ p, timePhase m hm t p *
        ((Real.fourierChar (inner ℝ x p) : ℂ) * spatialInverseFourier h (-p))
          ∂massShellMeasure m hm := by
  unfold classicalFourier VectorFourier.fourierIntegral classicalShellMeasure
  rw [integral_map (continuous_classicalShell m hm).aemeasurable]
  · apply integral_congr_ae
    filter_upwards with p
    simp only [ContinuousLinearMap.toLinearMap₁₂_apply, classicalPairing_apply,
      classicalShell, neg_neg, classicalAmplitude, Circle.smul_def, smul_eq_mul,
      Real.fourierChar_apply, timePhase]
    rw [← mul_assoc, ← Complex.exp_add]
    congr 2
    change (↑(2 * Real.pi * - -(onShellEnergy m hm p * t + inner ℝ p x)) : ℂ) * Complex.I = _
    rw [neg_neg, real_inner_comm x p]
    push_cast
    ring
  · apply Continuous.aestronglyMeasurable
    exact ((Real.continuous_fourierChar.comp
      ((classicalPairing.flip (t, x)).continuous.neg))).smul
        (continuous_classicalAmplitude h)

/-- The classical field built from the actual Pauli–Jordan distribution. -/
def classicalSolution (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) : ℝ :=
  2 * (classicalFourier m hm h (t, x)).im

/-- Identification with the distribution applied to the reflected translated test. -/
theorem classicalSolution_eq_timeKernel (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    classicalSolution m hm h t x = timeKernel m hm t (reflectedTranslation x h) := by
  rw [classicalSolution, classicalFourier_apply, timeKernel_apply]
  simp_rw [spatialInverseFourier_reflectedTranslation]

/-- Joint smoothness of the actual real solution, not a regularity premise. -/
theorem contDiff_classicalSolution (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) :
    ContDiff ℝ ∞ (fun z : ClassicalParameter => classicalSolution m hm h z.1 z.2) :=
  ((2 : ℝ) • Complex.imCLM).contDiff.comp (contDiff_classicalFourier m hm h)

@[simp] theorem classicalSolution_zero (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (x : Momentum) : classicalSolution m hm h 0 x = 0 := by
  rw [classicalSolution_eq_timeKernel, timeKernel_zero, ContinuousLinearMap.zero_apply]

/-- Correct reflected initial velocity at every spatial point. -/
theorem hasDerivAt_classicalSolution_zero (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (x : Momentum) : HasDerivAt (fun t => classicalSolution m hm h t x)
      (2 * Real.pi * h x) 0 := by
  simp_rw [classicalSolution_eq_timeKernel]
  simpa only [reflectedTranslation_apply, sub_zero] using
    hasDerivAt_timeKernel_zero m hm (reflectedTranslation x h)

/-- Spatial test differentiation changes sign under reflected translation. -/
theorem spatialCoordinateDeriv_reflectedTranslation (i : Fin 3) (x : Momentum)
    (h : SpatialSchwartz) :
    spatialCoordinateDeriv i (reflectedTranslation x h) =
      -reflectedTranslation x (spatialCoordinateDeriv i h) := by
  ext y
  have hd := (h.hasFDerivAt (x - y)).comp y
    ((hasFDerivAt_const x y).sub (hasFDerivAt_id y))
  have he : (fun z => h (x - z)) = (reflectedTranslation x h : Momentum → ℝ) := by
    ext z
    rw [reflectedTranslation_apply]
  simp only [SchwartzMap.neg_apply, reflectedTranslation_apply, spatialCoordinateDeriv,
    LineDeriv.lineDerivOpCLM_apply, SchwartzMap.lineDerivOp_apply_eq_fderiv]
  rw [← he]
  simpa only [Function.comp_def, ContinuousLinearMap.comp_apply,
    ContinuousLinearMap.sub_apply, ContinuousLinearMap.zero_apply,
    ContinuousLinearMap.id_apply, zero_sub, ContinuousLinearMap.neg_apply, map_neg] using
    congrArg (fun L : Momentum →L[ℝ] ℝ => L (EuclideanSpace.single i (1 : ℝ))) hd.fderiv

/-- The two reflection signs cancel for the actual spatial Laplacian. -/
theorem spatialLaplacian_reflectedTranslation (x : Momentum) (h : SpatialSchwartz) :
    spatialLaplacian (reflectedTranslation x h) =
      reflectedTranslation x (spatialLaplacian h) := by
  simp only [spatialLaplacian_eq_sum, spatialCoordinateDeriv_reflectedTranslation,
    map_neg, neg_neg, map_sum]

/-- The actual generator commutes with reflected translation. -/
theorem spatialGenerator_reflectedTranslation (m : ℝ) (x : Momentum) (h : SpatialSchwartz) :
    spatialGenerator m (reflectedTranslation x h) =
      reflectedTranslation x (spatialGenerator m h) := by
  simp only [spatialGenerator, ContinuousLinearMap.sub_apply, ContinuousLinearMap.smul_apply,
    ContinuousLinearMap.id_apply, spatialLaplacian_reflectedTranslation, map_sub, map_smul]

/-- Time evolution becomes an ordinary second time derivative of the constructed field. -/
theorem deriv_deriv_classicalSolution (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    deriv (deriv (fun s => classicalSolution m hm h s x)) t =
      classicalSolution m hm (spatialGenerator m h) t x := by
  simp_rw [classicalSolution_eq_timeKernel]
  rw [deriv_deriv_timeKernel, spatialGenerator_reflectedTranslation]

set_option backward.isDefEq.respectTransparency false in
/-- A coordinate second derivative in the joint parameter space equals the field
with the corresponding twice differentiated spatial test. Convergence of the
multilinear Fourier integral is supplied by the proved second shell moment. -/
theorem classicalFourier_spatial_second (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) (i : Fin 3) :
    iteratedFDeriv ℝ 2 (classicalFourier m hm h) z
      ![(0, EuclideanSpace.single i (1 : ℝ)), (0, EuclideanSpace.single i (1 : ℝ))] =
      classicalFourier m hm (spatialCoordinateDeriv i (spatialCoordinateDeriv i h)) z := by
  unfold classicalFourier
  rw [VectorFourier.iteratedFDeriv_fourierIntegral classicalPairing
    (N := ⊤) (fun n _ => classicalAmplitude_moment_integrable m hm h n)
    (continuous_classicalAmplitude h).aestronglyMeasurable (by simp)]
  rw [Real.fourierIntegral_continuousMultilinearMap_apply'
    (VectorFourier.integrable_fourierPowSMulRight classicalPairing
      (classicalAmplitude_moment_integrable m hm h 2)
      (continuous_classicalAmplitude h).aestronglyMeasurable)]
  apply integral_congr_ae
  filter_upwards with q
  congr 1
  have hi : inner ℝ q.2 (EuclideanSpace.single i (1 : ℝ)) = q.2 i := by
    simpa only [one_mul, conj_trivial] using
      EuclideanSpace.inner_single_right i (1 : ℝ) q.2
  simp only [VectorFourier.fourierPowSMulRight_apply, Fin.prod_univ_two,
    Matrix.cons_val_zero, Matrix.cons_val_one, classicalPairing_apply, mul_zero, zero_add,
    hi, classicalAmplitude, spatialInverseFourier_coordinateDeriv, PiLp.neg_apply,
    Complex.ofReal_neg, smul_eq_mul, Complex.real_smul]
  push_cast
  ring

/-- Restricting joint derivatives to a fixed time gives the ordinary spatial derivatives. -/
theorem classicalFourier_slice_second (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) (i : Fin 3) :
    iteratedFDeriv ℝ 2 (fun y => classicalFourier m hm h (t, y)) x
      ![EuclideanSpace.single i (1 : ℝ), EuclideanSpace.single i (1 : ℝ)] =
      classicalFourier m hm (spatialCoordinateDeriv i (spatialCoordinateDeriv i h)) (t, x) := by
  let S : Momentum →L[ℝ] ClassicalParameter := ContinuousLinearMap.inr ℝ ℝ Momentum
  let F : ClassicalParameter → ℂ := fun z => classicalFourier m hm h ((t, 0) + z)
  have hF : ContDiff ℝ ∞ F :=
    (contDiff_classicalFourier m hm h).comp (contDiff_const.add contDiff_id)
  have hd := congrArg (fun A : ContinuousMultilinearMap ℝ (fun _ : Fin 2 => Momentum) ℂ =>
    A ![EuclideanSpace.single i (1 : ℝ), EuclideanSpace.single i (1 : ℝ)])
      (S.iteratedFDeriv_comp_right hF x (ENat.natCast_le_of_coe_top_le_withTop le_rfl 2))
  simp only [ContinuousMultilinearMap.compContinuousLinearMap_apply, Function.comp_def,
    S, F, ContinuousLinearMap.inr_apply, Prod.mk_add_mk, add_zero, zero_add] at hd
  rw [hd]
  rw [iteratedFDeriv_comp_add_left]
  simp only [Prod.mk_add_mk, add_zero, zero_add]
  have hv : (fun j : Fin 2 =>
      ((0 : ℝ), ![EuclideanSpace.single i (1 : ℝ), EuclideanSpace.single i (1 : ℝ)] j)) =
      ![((0 : ℝ), EuclideanSpace.single i (1 : ℝ)),
        ((0 : ℝ), EuclideanSpace.single i (1 : ℝ))] := by
    funext j
    fin_cases j <;> rfl
  rw [hv]
  exact classicalFourier_spatial_second m hm h (t, x) i

set_option backward.isDefEq.respectTransparency false in
/-- Ordinary spatial Laplacian of the real constructed field. -/
theorem laplacian_classicalSolution (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    Δ (fun y => classicalSolution m hm h t y) x =
      classicalSolution m hm (spatialLaplacian h) t x := by
  have hl := congrFun (InnerProductSpace.laplacian_eq_iteratedFDeriv_orthonormalBasis
    (fun y : Momentum => classicalSolution m hm h t y)
    (EuclideanSpace.basisFun (Fin 3) ℝ)) x
  rw [hl]
  have hs : ContDiff ℝ ∞ (fun y => classicalFourier m hm h (t, y)) :=
    (contDiff_classicalFourier m hm h).comp (contDiff_const.prodMk contDiff_id)
  have hd (i : Fin 3) :
      iteratedFDeriv ℝ 2 (fun y => classicalSolution m hm h t y) x
        ![EuclideanSpace.single i (1 : ℝ), EuclideanSpace.single i (1 : ℝ)] =
      classicalSolution m hm (spatialCoordinateDeriv i (spatialCoordinateDeriv i h)) t x := by
    change iteratedFDeriv ℝ 2 (((2 : ℝ) • Complex.imCLM) ∘
      (fun y => classicalFourier m hm h (t, y))) x _ = _
    rw [ContinuousLinearMap.iteratedFDeriv_comp_left _ hs.contDiffAt
      (ENat.natCast_le_of_coe_top_le_withTop le_rfl 2)]
    change 2 * (iteratedFDeriv ℝ 2 (fun y => classicalFourier m hm h (t, y)) x _).im = _
    rw [classicalFourier_slice_second]
    rfl
  simp only [EuclideanSpace.basisFun_apply]
  simp_rw [hd]
  simp only [spatialLaplacian_eq_sum, classicalSolution_eq_timeKernel, map_sum]

/-- The pointwise classical Klein–Gordon equation with speed one and mass `2πm`.
It is derived for the constructed smooth field; it is not a premise. -/
theorem classicalSolution_kleinGordon (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    deriv (deriv (fun s => classicalSolution m hm h s x)) t -
      Δ (fun y => classicalSolution m hm h t y) x +
      (2 * Real.pi * m) ^ 2 * classicalSolution m hm h t x = 0 := by
  rw [deriv_deriv_classicalSolution, laplacian_classicalSolution]
  simp only [classicalSolution_eq_timeKernel, spatialGenerator, ContinuousLinearMap.sub_apply,
    ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply, map_sub, map_smul,
    smul_eq_mul]
  ring

/-- A compact smooth real bump witnesses a nonzero initial velocity at the origin. -/
theorem classicalSolution_compact_nonzero (m : ℝ) (hm : 0 < m) :
    ∃ h : SpatialSchwartz, HasCompactSupport (h : Momentum → ℝ) ∧
      deriv (fun t => classicalSolution m hm h t 0) 0 = 2 * Real.pi := by
  let b : ContDiffBump (0 : Momentum) := ⟨1, 2, by norm_num, by norm_num⟩
  let h : SpatialSchwartz := b.hasCompactSupport.toSchwartzMap b.contDiff
  have h0 : h 0 = 1 := b.one_of_mem_closedBall (by simp [b, Metric.mem_closedBall])
  refine ⟨h, b.hasCompactSupport, ?_⟩
  rw [(hasDerivAt_classicalSolution_zero m hm h 0).deriv, h0, mul_one]

#check contDiff_classicalSolution
#check classicalSolution_kleinGordon

example (h : SpatialSchwartz) (x : Momentum) :
    HasDerivAt (fun t => classicalSolution 1 one_pos h t x) (2 * Real.pi * h x) 0 :=
  hasDerivAt_classicalSolution_zero 1 one_pos h x

assert_pure_kernel classicalAmplitude_moment_integrable
assert_pure_kernel classicalAmplitude_integrable
assert_pure_kernel contDiff_classicalFourier
assert_pure_kernel classicalSolution_eq_timeKernel
assert_pure_kernel contDiff_classicalSolution
assert_pure_kernel hasDerivAt_classicalSolution_zero

assert_pure_kernel spatialGenerator_reflectedTranslation
assert_pure_kernel deriv_deriv_classicalSolution
assert_pure_kernel classicalFourier_spatial_second
assert_pure_kernel laplacian_classicalSolution
assert_pure_kernel classicalSolution_kleinGordon
assert_pure_kernel classicalSolution_compact_nonzero

#print axioms contDiff_classicalSolution
#print axioms classicalSolution_kleinGordon
#print axioms classicalSolution_compact_nonzero

end PhysProof.PauliJordan
