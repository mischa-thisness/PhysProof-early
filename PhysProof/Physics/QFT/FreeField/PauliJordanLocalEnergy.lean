import PhysProof.Physics.QFT.FreeField.PauliJordanClassicalSolution
import Mathlib.Analysis.Calculus.FDeriv.Symmetric

/-!
# Local energy for the actual real Pauli–Jordan solution

The tests are explicitly real-valued `SpatialSchwartz`, and the constructed
classical field is real. Energy is one half the sum of the squared time
velocity, spatial gradient norm, and mass-weighted field value. The flux is
minus velocity times gradient. No complex test is treated as real here.
No finite propagation, causal support, or localized integral inequality is
assumed or asserted.
-/

noncomputable section

open MeasureTheory
open scoped Topology ContDiff Laplacian

namespace PhysProof.PauliJordan

/-- The actual real solution as a function of the joint parameter. -/
def energyField (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (z : ClassicalParameter) : ℝ :=
  classicalSolution m hm h z.1 z.2

@[fun_prop] theorem contDiff_energyField (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) :
    ContDiff ℝ ∞ (energyField m hm h) := contDiff_classicalSolution m hm h

/-- Unit time direction in the joint parameter space. -/
def timeDirection : ClassicalParameter := (1, 0)

/-- Unit spatial coordinate direction in the joint parameter space. -/
def spaceDirection (i : Fin 3) : ClassicalParameter := (0, EuclideanSpace.single i (1 : ℝ))

/-- Actual first directional derivative of the earned smooth solution. -/
def fieldJet (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (v : ClassicalParameter) (z : ClassicalParameter) : ℝ :=
  fderiv ℝ (energyField m hm h) z v

/-- Actual second derivative, retaining both directions for mixed-derivative symmetry. -/
def fieldHessian (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z v w : ClassicalParameter) : ℝ :=
  fderiv ℝ (fderiv ℝ (energyField m hm h)) z v w

@[fun_prop] theorem contDiff_fieldJet (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (v : ClassicalParameter) : ContDiff ℝ ∞ (fieldJet m hm h v) :=
  (ContinuousLinearMap.apply ℝ ℝ v).contDiff.comp
    (contDiff_infty_iff_fderiv.mp (contDiff_energyField m hm h)).2

theorem fderiv_fieldJet (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z v w : ClassicalParameter) :
    fderiv ℝ (fieldJet m hm h v) z w = fieldHessian m hm h z w v := by
  have hd := ((contDiff_infty_iff_fderiv.mp (contDiff_energyField m hm h)).2.differentiable
    (by simp) z).hasFDerivAt.clm_apply (hasFDerivAt_const v z)
  unfold fieldJet fieldHessian
  simpa only [ContinuousLinearMap.add_apply,
    ContinuousLinearMap.comp_apply, ContinuousLinearMap.zero_apply, map_zero, zero_add,
    ContinuousLinearMap.flip_apply] using
    congrArg (fun L : ClassicalParameter →L[ℝ] ℝ => L w) hd.fderiv

theorem fieldHessian_symm (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z v w : ClassicalParameter) :
    fieldHessian m hm h z v w = fieldHessian m hm h z w v := by
  apply (contDiff_energyField m hm h).contDiffAt.isSymmSndFDerivAt
  simpa only [minSmoothness_of_isRCLikeNormedField, Nat.cast_ofNat] using
    ENat.natCast_le_of_coe_top_le_withTop (N := (∞ : WithTop ℕ∞)) le_rfl 2

/-- Restriction of the actual Hessian to any affine time or spatial slice. -/
theorem fieldHessian_affine {D : Type*} [NormedAddCommGroup D] [NormedSpace ℝ D]
    (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (A : D →L[ℝ] ClassicalParameter)
    (b : ClassicalParameter) (x v w : D) :
    fderiv ℝ (fderiv ℝ (fun y => energyField m hm h (b + A y))) x v w =
      fieldHessian m hm h (b + A x) (A v) (A w) := by
  let F : ClassicalParameter → ℝ := fun z => energyField m hm h (b + z)
  have hF : ContDiff ℝ ∞ F :=
    (contDiff_energyField m hm h).comp (contDiff_const.add contDiff_id)
  have hd := congrArg (fun B : ContinuousMultilinearMap ℝ (fun _ : Fin 2 => D) ℝ => B ![v, w])
    (A.iteratedFDeriv_comp_right hF x (ENat.natCast_le_of_coe_top_le_withTop le_rfl 2))
  simp only [Function.comp_def, ContinuousMultilinearMap.compContinuousLinearMap_apply, F] at hd
  have hv : (fun j : Fin 2 => A (![v, w] j)) = ![A v, A w] := by
    funext j
    fin_cases j <;> rfl
  rw [hv, iteratedFDeriv_comp_add_left] at hd
  simpa only [iteratedFDeriv_two_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
    fieldHessian] using hd

/-- The joint time Hessian is the ordinary second time derivative. -/
theorem fieldHessian_time (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    fieldHessian m hm h (t, x) timeDirection timeDirection =
      deriv (deriv (fun s => classicalSolution m hm h s x)) t := by
  have ht := fieldHessian_affine m hm h (ContinuousLinearMap.inl ℝ ℝ Momentum)
    (0, x) t 1 1
  simp only [ContinuousLinearMap.inl_apply, Prod.mk_add_mk, zero_add, add_zero,
    energyField] at ht
  change fieldHessian m hm h (t, x) (1, 0) (1, 0) = _
  calc
    _ = iteratedFDeriv ℝ 2 (fun s => classicalSolution m hm h s x) t ![1, 1] := by
      rw [iteratedFDeriv_two_apply]
      exact ht.symm
    _ = iteratedDeriv 2 (fun s => classicalSolution m hm h s x) t := by
      rw [iteratedDeriv_eq_iteratedFDeriv]
      congr 1
      funext j
      fin_cases j <;> rfl
    _ = _ := by rw [iteratedDeriv_succ', iteratedDeriv_one]

set_option backward.isDefEq.respectTransparency false in
/-- The spatial Hessian trace is the ordinary spatial Laplacian. -/
theorem fieldHessian_spatial_sum (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    (∑ i : Fin 3, fieldHessian m hm h (t, x) (spaceDirection i) (spaceDirection i)) =
      Δ (fun y => classicalSolution m hm h t y) x := by
  have hl := congrFun (InnerProductSpace.laplacian_eq_iteratedFDeriv_orthonormalBasis
    (fun y : Momentum => classicalSolution m hm h t y)
    (EuclideanSpace.basisFun (Fin 3) ℝ)) x
  rw [hl]
  apply Finset.sum_congr rfl
  intro i _
  have hs := fieldHessian_affine m hm h (ContinuousLinearMap.inr ℝ ℝ Momentum)
    (t, 0) x (EuclideanSpace.single i (1 : ℝ)) (EuclideanSpace.single i (1 : ℝ))
  simpa only [ContinuousLinearMap.inr_apply, Prod.mk_add_mk, zero_add, add_zero,
    energyField, spaceDirection, EuclideanSpace.basisFun_apply, iteratedFDeriv_two_apply,
    Matrix.cons_val_zero, Matrix.cons_val_one] using hs.symm

/-- The already earned Klein–Gordon equation expressed in the actual joint Hessian. -/
theorem fieldHessian_kleinGordon (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) :
    fieldHessian m hm h z timeDirection timeDirection -
      (∑ i : Fin 3, fieldHessian m hm h z (spaceDirection i) (spaceDirection i)) +
      (2 * Real.pi * m) ^ 2 * energyField m hm h z = 0 := by
  rcases z with ⟨t, x⟩
  rw [fieldHessian_time, fieldHessian_spatial_sum]
  exact classicalSolution_kleinGordon m hm h t x

/-- The actual Euclidean spatial gradient. -/
def localGradient (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) : Momentum :=
  WithLp.toLp 2 (fun i => fieldJet m hm h (spaceDirection i) z)

/-- Nonnegative local energy with the inherited mass normalization. -/
def localEnergy (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) : ℝ :=
  (fieldJet m hm h timeDirection z ^ 2 +
    ∑ i : Fin 3, fieldJet m hm h (spaceDirection i) z ^ 2 +
      (2 * Real.pi * m) ^ 2 * energyField m hm h z ^ 2) / 2

/-- Physical energy flux, with the sign for `∂t energy + div flux = 0`. -/
def localFlux (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) : Momentum :=
  -fieldJet m hm h timeDirection z • localGradient m hm h z

@[simp] theorem localFlux_apply (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) (i : Fin 3) :
    localFlux m hm h z i =
      -fieldJet m hm h timeDirection z * fieldJet m hm h (spaceDirection i) z := rfl

theorem localGradient_norm_sq (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) :
    ‖localGradient m hm h z‖ ^ 2 = ∑ i : Fin 3, fieldJet m hm h (spaceDirection i) z ^ 2 := by
  rw [PiLp.norm_sq_eq_of_L2]
  change (∑ i : Fin 3, ‖fieldJet m hm h (spaceDirection i) z‖ ^ 2) = _
  simp only [Real.norm_eq_abs, sq_abs]

theorem localEnergy_eq_norm (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) :
    localEnergy m hm h z = (fieldJet m hm h timeDirection z ^ 2 +
      ‖localGradient m hm h z‖ ^ 2 + (2 * Real.pi * m) ^ 2 * energyField m hm h z ^ 2) / 2 := by
  rw [localGradient_norm_sq]
  rfl

theorem localEnergy_nonneg (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) : 0 ≤ localEnergy m hm h z := by
  rw [localEnergy_eq_norm]
  positivity

/-- The actual flux travels at most at unit speed in the energy estimate. -/
theorem norm_localFlux_le_energy (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) : ‖localFlux m hm h z‖ ≤ localEnergy m hm h z := by
  rw [localFlux, norm_smul, Real.norm_eq_abs, abs_neg, localEnergy_eq_norm]
  have hsq := sq_nonneg (|fieldJet m hm h timeDirection z| - ‖localGradient m hm h z‖)
  have ha := sq_abs (fieldJet m hm h timeDirection z)
  have hp := mul_nonneg (sq_nonneg (2 * Real.pi * m)) (sq_nonneg (energyField m hm h z))
  nlinarith

/-- The physical energy is itself a smooth scalar field. -/
@[fun_prop] theorem contDiff_localEnergy (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) :
    ContDiff ℝ ∞ (localEnergy m hm h) := by
  unfold localEnergy
  fun_prop

/-- Every physical flux coordinate is smooth. -/
@[fun_prop] theorem contDiff_localFlux_apply (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (i : Fin 3) : ContDiff ℝ ∞ (fun z => localFlux m hm h z i) := by
  simp_rw [localFlux_apply]
  fun_prop

/-- Differentiating the actual local energy, before using the field equation. -/
theorem fderiv_localEnergy (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z v : ClassicalParameter) :
    fderiv ℝ (localEnergy m hm h) z v =
      fieldJet m hm h timeDirection z * fieldHessian m hm h z v timeDirection +
      (∑ i : Fin 3, fieldJet m hm h (spaceDirection i) z *
        fieldHessian m hm h z v (spaceDirection i)) +
      (2 * Real.pi * m) ^ 2 * energyField m hm h z * fieldJet m hm h v z := by
  have hj (w : ClassicalParameter) :=
    ((contDiff_fieldJet m hm h w).differentiable (by simp) z).hasFDerivAt
  have hu := ((contDiff_energyField m hm h).differentiable (by simp) z).hasFDerivAt
  have he := ((((hj timeDirection).pow 2).add
    ((((hj (spaceDirection 0)).pow 2).add ((hj (spaceDirection 1)).pow 2)).add
      ((hj (spaceDirection 2)).pow 2))).add
    ((hu.pow 2).const_mul ((2 * Real.pi * m) ^ 2))).const_mul (1 / 2 : ℝ)
  have hf : (fun y : ClassicalParameter => (1 / 2 : ℝ) *
      (fieldJet m hm h timeDirection y ^ 2 +
        (fieldJet m hm h (spaceDirection 0) y ^ 2 +
          fieldJet m hm h (spaceDirection 1) y ^ 2 +
          fieldJet m hm h (spaceDirection 2) y ^ 2) +
        (2 * Real.pi * m) ^ 2 * energyField m hm h y ^ 2)) = localEnergy m hm h := by
    funext y
    simp only [localEnergy, Fin.sum_univ_three]
    ring
  simp only [Pi.add_apply] at he
  rw [hf] at he
  have hx := congrArg (fun L : ClassicalParameter →L[ℝ] ℝ => L v) he.fderiv
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply, smul_eq_mul,
    nsmul_eq_mul, Nat.cast_ofNat, fderiv_fieldJet] at hx
  rw [hx]
  simp only [Fin.sum_univ_three, fieldJet]
  ring

/-- Differentiating an actual flux coordinate. -/
theorem fderiv_localFlux_apply (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z v : ClassicalParameter) (i : Fin 3) :
    fderiv ℝ (fun y => localFlux m hm h y i) z v =
      -fieldHessian m hm h z v timeDirection * fieldJet m hm h (spaceDirection i) z -
      fieldJet m hm h timeDirection z * fieldHessian m hm h z v (spaceDirection i) := by
  simp_rw [localFlux_apply]
  have ht := ((contDiff_fieldJet m hm h timeDirection).differentiable (by simp) z).hasFDerivAt
  have hx := ((contDiff_fieldJet m hm h (spaceDirection i)).differentiable
    (by simp) z).hasFDerivAt
  have hd := ht.neg.mul hx
  change HasFDerivAt (fun y => -fieldJet m hm h timeDirection y *
    fieldJet m hm h (spaceDirection i) y) _ z at hd
  rw [hd.fderiv]
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply,
    ContinuousLinearMap.neg_apply, smul_eq_mul, fderiv_fieldJet, Pi.neg_apply]
  ring

/-- Actual local energy conservation in joint time/spatial coordinate directions.
The proof uses earned Klein–Gordon dynamics and earned mixed-derivative symmetry. -/
theorem localEnergy_conservation (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (z : ClassicalParameter) :
    fderiv ℝ (localEnergy m hm h) z timeDirection +
      (∑ i : Fin 3, fderiv ℝ (fun y => localFlux m hm h y i) z (spaceDirection i)) = 0 := by
  rw [fderiv_localEnergy]
  simp_rw [fderiv_localFlux_apply]
  have hs (i : Fin 3) := fieldHessian_symm m hm h z (spaceDirection i) timeDirection
  simp_rw [hs]
  calc
    _ = fieldJet m hm h timeDirection z *
      (fieldHessian m hm h z timeDirection timeDirection -
        (∑ i : Fin 3, fieldHessian m hm h z (spaceDirection i) (spaceDirection i)) +
        (2 * Real.pi * m) ^ 2 * energyField m hm h z) := by
      simp only [Fin.sum_univ_three]
      ring
    _ = 0 := by rw [fieldHessian_kleinGordon, mul_zero]

/-- The actual time jet is the ordinary time derivative at fixed position. -/
theorem hasDerivAt_energyField_time (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    HasDerivAt (fun s => classicalSolution m hm h s x)
      (fieldJet m hm h timeDirection (t, x)) t := by
  have hu := ((contDiff_energyField m hm h).differentiable (by simp) (t, x)).hasFDerivAt
  have ht := hu.comp_hasDerivAt t ((hasDerivAt_id t).prodMk (hasDerivAt_const t x))
  simpa only [Function.comp_def, id_eq, energyField, fieldJet, timeDirection] using ht

/-- Local conservation in ordinary time and spatial derivatives. -/
theorem localEnergy_conservation_spacetime (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz)
    (t : ℝ) (x : Momentum) :
    deriv (fun s => localEnergy m hm h (s, x)) t +
      (∑ i : Fin 3, fderiv ℝ (fun y => localFlux m hm h (t, y) i) x
        (EuclideanSpace.single i (1 : ℝ))) = 0 := by
  have he := ((contDiff_localEnergy m hm h).differentiable (by simp) (t, x)).hasFDerivAt
  have ht := he.comp_hasDerivAt t ((hasDerivAt_id t).prodMk (hasDerivAt_const t x))
  have ht' : deriv (fun s => localEnergy m hm h (s, x)) t =
      fderiv ℝ (localEnergy m hm h) (t, x) timeDirection := by
    simpa only [Function.comp_def, id_eq, timeDirection] using ht.deriv
  have hx (i : Fin 3) :
      fderiv ℝ (fun y => localFlux m hm h (t, y) i) x (EuclideanSpace.single i (1 : ℝ)) =
      fderiv ℝ (fun z => localFlux m hm h z i) (t, x) (spaceDirection i) := by
    have hj := ((contDiff_localFlux_apply m hm h i).differentiable (by simp) (t, x)).hasFDerivAt
    have hs := hj.comp x ((hasFDerivAt_const t x).prodMk (hasFDerivAt_id x))
    simpa only [Function.comp_def, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.prod_apply, ContinuousLinearMap.zero_apply,
      ContinuousLinearMap.id_apply, spaceDirection] using
      congrArg (fun L : Momentum →L[ℝ] ℝ => L (EuclideanSpace.single i (1 : ℝ))) hs.fderiv
  rw [ht']
  simp_rw [hx]
  exact localEnergy_conservation m hm h (t, x)

/-- A compact smooth bump has strictly positive actual initial energy. -/
theorem localEnergy_compact_positive (m : ℝ) (hm : 0 < m) :
    ∃ h : SpatialSchwartz, HasCompactSupport (h : Momentum → ℝ) ∧
      0 < localEnergy m hm h (0, 0) := by
  obtain ⟨h, hc, hv⟩ := classicalSolution_compact_nonzero m hm
  refine ⟨h, hc, ?_⟩
  have hj : fieldJet m hm h timeDirection (0, 0) = 2 * Real.pi :=
    (hasDerivAt_energyField_time m hm h 0 0).deriv.symm.trans hv
  rw [localEnergy_eq_norm, hj]
  positivity

#check localEnergy_conservation_spacetime
#check norm_localFlux_le_energy

example (h : SpatialSchwartz) (z : ClassicalParameter) :
    ‖localFlux 1 one_pos h z‖ ≤ localEnergy 1 one_pos h z :=
  norm_localFlux_le_energy 1 one_pos h z

assert_pure_kernel fieldHessian_kleinGordon
assert_pure_kernel localEnergy_nonneg
assert_pure_kernel norm_localFlux_le_energy

assert_pure_kernel fderiv_localEnergy
assert_pure_kernel fderiv_localFlux_apply
assert_pure_kernel localEnergy_conservation
assert_pure_kernel localEnergy_conservation_spacetime
assert_pure_kernel localEnergy_compact_positive

#print axioms localEnergy_conservation_spacetime
#print axioms norm_localFlux_le_energy
#print axioms localEnergy_compact_positive

end PhysProof.PauliJordan
