import PhysProof.Algebra.LieGroup.SU2Sphere
import PhysProof.Algebra.LieGroup.SpecialOrthogonalReflections
import PhysProof.Topology.TwoChartSimplyConnected

/-!
# The quaternion action of native SU(2) × SU(2)

The actual action on real quaternion coordinates is `(a,b) • x = a*x*conj(b)`.
It gives a continuous homomorphism to the existing SO(4) matrix group, with
kernel exactly the two diagonal signs. Explicit Pauli and circle controls fix
the coordinate and rotation conventions. No Spin lift or its central signs
are inferred from this vector-action kernel.
-/

noncomputable section
namespace PhysProof.SpecialUnitaryQuaternionAction

open SpecialUnitaryGroup.SU2
open WithLp (toLp ofLp)
open Matrix

abbrev SU2 := Matrix.specialUnitaryGroup (Fin 2) ℂ
abbrev QuaternionSpace := EuclideanSpace ℝ (Fin 4)

/-- The native matrix group has the already constructed quaternion coordinates. -/
def quaternionEquiv : SU2 ≃* S3 :=
  { (SpecialUnitaryGroup.nativeHomeomorph 2).symm.toEquiv.trans equivSphere with
    map_mul' A B := by
      change toSphere ((SpecialUnitaryGroup.nativeHomeomorph 2).symm (A * B)) = _
      have h : (SpecialUnitaryGroup.nativeHomeomorph 2).symm (A * B) =
          (SpecialUnitaryGroup.nativeHomeomorph 2).symm A *
            (SpecialUnitaryGroup.nativeHomeomorph 2).symm B := Subtype.ext rfl
      rw [h, toSphere_mul]
      rfl }

#check quaternionEquiv

theorem continuous_quaternionEquiv : Continuous quaternionEquiv :=
  continuous_toSphere.comp (SpecialUnitaryGroup.nativeHomeomorph 2).symm.continuous

theorem quaternionEquiv_coordinates (A : SU2) :
    (quaternionEquiv A).val = toLp 2
      ![(A.val 0 0).re, (A.val 0 0).im, (A.val 0 1).re, (A.val 0 1).im] := rfl

@[simp] theorem quaternionEquiv_historical (A : SpecialUnitaryGroup 2) :
    quaternionEquiv (SpecialUnitaryGroup.nativeHomeomorph 2 A) = toSphere A := by
  change toSphere ((SpecialUnitaryGroup.nativeHomeomorph 2).symm
    (SpecialUnitaryGroup.nativeHomeomorph 2 A)) = toSphere A
  rw [Homeomorph.symm_apply_apply]

/-- Two unit quaternions act by left multiplication and inverse right multiplication. -/
def sphereAction (p : S3 × S3) (x : QuaternionSpace) : QuaternionSpace :=
  quatMul (quatMul p.1.val x) (quatConj p.2.val)

theorem sphereAction_one (x : QuaternionSpace) : sphereAction 1 x = x := by
  change quatMul (quatMul quatOne x) (quatConj quatOne) = x
  rw [quatConj_quatOne, quatOne_quatMul, quatMul_quatOne]

theorem sphereAction_mul (p q : S3 × S3) (x : QuaternionSpace) :
    sphereAction (p * q) x = sphereAction p (sphereAction q x) := by
  change quatMul (quatMul (quatMul p.1.val q.1.val) x)
    (quatConj (quatMul p.2.val q.2.val)) = _
  simp only [sphereAction, quatConj_quatMul, quatMul_assoc]

theorem sphereAction_norm (p : S3 × S3) (x : QuaternionSpace) :
    ‖sphereAction p x‖ = ‖x‖ := by
  rw [sphereAction, norm_quatMul, norm_quatMul, norm_quatConj,
    mem_sphere_zero_iff_norm.mp p.1.property,
    mem_sphere_zero_iff_norm.mp p.2.property, one_mul, mul_one]

/-- The action is linear in the quaternion being moved. -/
def sphereActionLinear (p : S3 × S3) : QuaternionSpace →ₗ[ℝ] QuaternionSpace where
  toFun := sphereAction p
  map_add' x y := by
    ext i
    fin_cases i <;> simp [sphereAction, quatMul] <;> ring
  map_smul' c x := by
    ext i
    fin_cases i <;> simp [sphereAction, quatMul] <;> ring

/-- Its inverse and norm preservation make this an actual Euclidean isometry. -/
def sphereActionIsometry (p : S3 × S3) : QuaternionSpace ≃ₗᵢ[ℝ] QuaternionSpace where
  toLinearEquiv := {
    sphereActionLinear p with
    invFun := sphereAction p⁻¹
    left_inv x := by
      change sphereAction p⁻¹ (sphereAction p x) = x
      rw [← sphereAction_mul, inv_mul_cancel, sphereAction_one]
    right_inv x := by
      change sphereAction p (sphereAction p⁻¹ x) = x
      rw [← sphereAction_mul, mul_inv_cancel, sphereAction_one] }
  norm_map' := sphereAction_norm p

theorem continuous_sphereAction :
    Continuous (fun z : (S3 × S3) × QuaternionSpace => sphereAction z.1 z.2) := by
  exact continuous_quatMul.comp
    ((continuous_quatMul.comp
      ((continuous_subtype_val.comp (continuous_fst.comp continuous_fst)).prodMk
        continuous_snd)).prodMk
      (continuous_quatConj.comp
        (continuous_subtype_val.comp (continuous_snd.comp continuous_fst))))

/-- Matrix of the actual quaternion action in the ordered basis `(1,i,j,k)`. -/
def sphereMatrix (p : S3 × S3) : Matrix (Fin 4) (Fin 4) ℝ :=
  LinearMap.toMatrix (EuclideanSpace.basisFun (Fin 4) ℝ).toBasis
    (EuclideanSpace.basisFun (Fin 4) ℝ).toBasis (sphereActionLinear p)

theorem sphereMatrix_apply (p : S3 × S3) (i j : Fin 4) :
    sphereMatrix p i j = sphereAction p (EuclideanSpace.basisFun (Fin 4) ℝ j) i := by
  rw [sphereMatrix, LinearMap.toMatrix_apply]
  rfl

theorem sphereMatrix_mulVec (p : S3 × S3) (x : QuaternionSpace) :
    (sphereMatrix p).mulVec (ofLp x) = ofLp (sphereAction p x) :=
  (sphereActionLinear p).toMatrix_mulVec_repr
    (EuclideanSpace.basisFun (Fin 4) ℝ).toBasis
    (EuclideanSpace.basisFun (Fin 4) ℝ).toBasis x

@[simp] theorem sphereMatrix_one : sphereMatrix 1 = 1 := by
  have h : sphereActionLinear 1 = LinearMap.id := LinearMap.ext sphereAction_one
  rw [sphereMatrix, h, LinearMap.toMatrix_id]

theorem sphereMatrix_mul (p q : S3 × S3) :
    sphereMatrix (p * q) = sphereMatrix p * sphereMatrix q := by
  have h : sphereActionLinear (p * q) = (sphereActionLinear p).comp
      (sphereActionLinear q) := LinearMap.ext (sphereAction_mul p q)
  unfold sphereMatrix
  rw [h]
  exact LinearMap.toMatrix_comp
    (EuclideanSpace.basisFun (Fin 4) ℝ).toBasis
    (EuclideanSpace.basisFun (Fin 4) ℝ).toBasis
    (EuclideanSpace.basisFun (Fin 4) ℝ).toBasis _ _

theorem sphereMatrix_orthogonal (p : S3 × S3) :
    sphereMatrix p * (sphereMatrix p).transpose = 1 :=
  (Matrix.mem_orthogonalGroup_iff (Fin 4) ℝ).mp
    ((sphereActionIsometry p).toMatrix_mem_unitaryGroup
      (EuclideanSpace.basisFun (Fin 4) ℝ) (EuclideanSpace.basisFun (Fin 4) ℝ))

theorem continuous_sphereMatrix : Continuous sphereMatrix := by
  apply continuous_pi
  intro i
  apply continuous_pi
  intro j
  simp only [sphereMatrix_apply]
  have hc : Continuous (fun p : S3 × S3 =>
      sphereAction p (EuclideanSpace.basisFun (Fin 4) ℝ j)) :=
    continuous_sphereAction.comp
      (f := fun p : S3 × S3 => (p, EuclideanSpace.basisFun (Fin 4) ℝ j))
      (continuous_id.prodMk continuous_const)
  exact (PiLp.continuous_apply 2 (fun _ : Fin 4 => ℝ) i).comp hc

/-- Connectedness of the genuine unit spheres rules out orientation reversal. -/
theorem sphereMatrix_det (p : S3 × S3) : (sphereMatrix p).det = 1 := by
  letI : SimplyConnectedSpace S3 := SphereCover.sphere_three_simplyConnected
  letI : SimplyConnectedSpace (S3 × S3) := TwoChartSimplyConnected.simplyConnected_prod
  have hs (q : S3 × S3) : (sphereMatrix q).det = 1 ∨ (sphereMatrix q).det = -1 := by
    have h := congrArg Matrix.det (sphereMatrix_orthogonal q)
    rw [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at h
    exact sq_eq_one_iff.mp (by nlinarith)
  have hd : IsDiscrete ({1, -1} : Set ℝ) := ((Set.finite_singleton (-1 : ℝ)).insert 1).isDiscrete
  have h := isPreconnected_univ.constant_of_mapsTo hd
    continuous_sphereMatrix.matrix_det.continuousOn (fun q _ => by simpa using hs q)
    (x := p) (y := (1 : S3 × S3)) (Set.mem_univ _) (Set.mem_univ _)
  simpa using h

/-- The native pair is represented by its two genuine unit quaternions. -/
def quaternionPair : SU2 × SU2 →* S3 × S3 where
  toFun p := (quaternionEquiv p.1, quaternionEquiv p.2)
  map_one' := by simp
  map_mul' p q := by simp

/-- The continuous four-dimensional special orthogonal action. -/
def quaternionAction : SU2 × SU2 →* SpecialOrthogonalGroup 4 where
  toFun p := ⟨sphereMatrix (quaternionPair p), sphereMatrix_orthogonal _, sphereMatrix_det _⟩
  map_one' := Subtype.ext (by
    change sphereMatrix (quaternionPair 1) = (1 : Matrix (Fin 4) (Fin 4) ℝ)
    rw [map_one, sphereMatrix_one])
  map_mul' p q := Subtype.ext (by simp only [map_mul, sphereMatrix_mul]; rfl)

#check quaternionAction

theorem continuous_quaternionAction : Continuous quaternionAction := by
  exact (continuous_sphereMatrix.comp
    ((continuous_quaternionEquiv.comp continuous_fst).prodMk
      (continuous_quaternionEquiv.comp continuous_snd))).subtype_mk _

theorem quaternionAction_mulVec (A B : SU2) (x : QuaternionSpace) :
    (quaternionAction (A, B)).val.mulVec (ofLp x) =
      ofLp (quatMul (quatMul (quaternionEquiv A).val x)
        (quatConj (quaternionEquiv B).val)) := sphereMatrix_mulVec _ x

theorem sphereMatrix_eq_one_iff (p : S3 × S3) :
    sphereMatrix p = 1 ↔ ∀ x, sphereAction p x = x := by
  constructor
  · intro h x
    apply (WithLp.ofLp_injective (p := 2))
    rw [← sphereMatrix_mulVec, h, Matrix.one_mulVec]
  · intro h
    have hl : sphereActionLinear p = LinearMap.id := LinearMap.ext h
    rw [sphereMatrix, hl, LinearMap.toMatrix_id]

/-- The exact vector-action kernel on the genuine quaternion spheres. -/
theorem sphereAction_kernel (p : S3 × S3) :
    (∀ x, sphereAction p x = x) ↔
      (p.1 = 1 ∧ p.2 = 1) ∨ (p.1.val = -quatOne ∧ p.2.val = -quatOne) := by
  constructor
  · intro h
    have hp : p.1 * p.2⁻¹ = 1 := by
      apply Subtype.ext
      change quatMul p.1.val (quatConj p.2.val) = quatOne
      simpa only [sphereAction, quatMul_quatOne] using h quatOne
    have he : p.1 = p.2 := mul_inv_eq_one.mp hp
    have hq : ∀ v, quatAdjointR3 p.1.val v = v := by
      intro v
      apply pureImagQuat_injective
      rw [← quatMul_pureImagQuat_quatConj]
      simpa only [sphereAction, ← he] using h (pureImagQuat v)
    rcases (quatAdjointR3_eq_id_iff p.1.val).mp hq with hpos | hneg
    · have hp1 : p.1 = 1 := Subtype.ext hpos
      exact Or.inl ⟨hp1, he.symm.trans hp1⟩
    · exact Or.inr ⟨hneg, he ▸ hneg⟩
  · rintro (⟨h1, h2⟩ | ⟨h1, h2⟩) x
    · have hp : p = 1 := Prod.ext h1 h2
      rw [hp, sphereAction_one]
    · simp only [sphereAction, h1, h2, quatConj_neg, quatConj_quatOne,
        quatMul_neg_left, quatMul_neg_right, quatOne_quatMul, quatMul_quatOne, neg_neg]

/-- The native negative identity, preserving the existing matrix convention. -/
def negativeIdentity : SU2 := SpecialUnitaryGroup.nativeHomeomorph 2 negOne

@[simp] theorem quaternionEquiv_negativeIdentity :
    (quaternionEquiv negativeIdentity).val = -quatOne := by
  rw [negativeIdentity, quaternionEquiv_historical]
  change toR4 negOne = -quatOne
  rw [toR4_negOne]
  ext i
  fin_cases i <;> simp [quatOne]

theorem negativeIdentity_ne_one : negativeIdentity ≠ 1 := by
  intro h
  have he : SpecialUnitaryGroup.nativeHomeomorph 2 negOne =
      SpecialUnitaryGroup.nativeHomeomorph 2 1 := h
  exact negOne_ne_one ((SpecialUnitaryGroup.nativeHomeomorph 2).injective he)

/-- Exactly the simultaneous signs disappear in the four-dimensional action. -/
theorem quaternionAction_eq_one_iff (A B : SU2) :
    quaternionAction (A, B) = 1 ↔
      (A = 1 ∧ B = 1) ∨ (A = negativeIdentity ∧ B = negativeIdentity) := by
  have he : quaternionAction (A, B) = 1 ↔ sphereMatrix (quaternionPair (A, B)) = 1 := by
    constructor
    · exact congrArg Subtype.val
    · intro h
      apply Subtype.ext
      exact h
  rw [he, sphereMatrix_eq_one_iff, sphereAction_kernel]
  have hpos (U : SU2) : quaternionEquiv U = 1 ↔ U = 1 := by
    rw [← quaternionEquiv.map_one, quaternionEquiv.injective.eq_iff]
  have hneg (U : SU2) : (quaternionEquiv U).val = -quatOne ↔ U = negativeIdentity := by
    rw [← quaternionEquiv_negativeIdentity, Subtype.val_inj, quaternionEquiv.injective.eq_iff]
  exact or_congr (and_congr (hpos A) (hpos B)) (and_congr (hneg A) (hneg B))

/-- Each left factor is individually faithful; only the simultaneous sign is lost. -/
theorem left_factor_injective : Function.Injective (fun A : SU2 => quaternionAction (A, 1)) := by
  intro A B h
  change quaternionAction (A, 1) = quaternionAction (B, 1) at h
  have hp : (A * B⁻¹, (1 : SU2)) = (A, 1) * (B, 1)⁻¹ := by simp
  have hk : quaternionAction (A * B⁻¹, 1) = 1 := by
    rw [hp, map_mul, map_inv, h, mul_inv_cancel]
  rcases (quaternionAction_eq_one_iff _ _).mp hk with hpos | hneg
  · exact mul_inv_eq_one.mp hpos.1
  · exact (negativeIdentity_ne_one hneg.2.symm).elim

/-- The two Pauli rotations in the left factor do not commute in the actual SO(4) action. -/
theorem left_pauli_noncommute :
    quaternionAction (SpecialUnitaryGroup.nativeHomeomorph 2 pauliI, 1) *
        quaternionAction (SpecialUnitaryGroup.nativeHomeomorph 2 pauliJ, 1) ≠
      quaternionAction (SpecialUnitaryGroup.nativeHomeomorph 2 pauliJ, 1) *
        quaternionAction (SpecialUnitaryGroup.nativeHomeomorph 2 pauliI, 1) := by
  intro h
  rw [← map_mul, ← map_mul] at h
  have he := left_factor_injective (by simpa only [Prod.mk_mul_mk, one_mul] using h)
  apply pauliI_mul_pauliJ_ne_pauliJ_mul_pauliI
  apply Subtype.ext
  exact congrArg (fun U : SU2 => U.val) he

/-- A single negative factor remains visible, despite the diagonal kernel. -/
theorem individual_sign_controls :
    quaternionAction (negativeIdentity, negativeIdentity) = 1 ∧
      quaternionAction (negativeIdentity, 1) ≠ 1 ∧
      quaternionAction (1, negativeIdentity) ≠ 1 := by
  simp [quaternionAction_eq_one_iff, negativeIdentity_ne_one, Ne.symm negativeIdentity_ne_one]

/-- Pauli units supply explicit nonidentity tests in both factors. -/
theorem pauli_controls :
    (quaternionAction (SpecialUnitaryGroup.nativeHomeomorph 2 pauliI, 1)).val.mulVec
        (ofLp quatOne) = ![0, 1, 0, 0] ∧
    (quaternionAction (1, SpecialUnitaryGroup.nativeHomeomorph 2 pauliI)).val.mulVec
        (ofLp quatOne) = ![0, -1, 0, 0] := by
  constructor <;>
    rw [quaternionAction_mulVec] <;>
    simp only [quaternionEquiv_historical, map_one]
  · change ofLp (quatMul (quatMul (toR4 pauliI) quatOne) (quatConj quatOne)) = _
    rw [quatConj_quatOne, quatMul_quatOne, quatMul_quatOne, toR4_pauliI]
  · change ofLp (quatMul (quatMul quatOne quatOne) (quatConj (toR4 pauliI))) = _
    rw [quatOne_quatMul, quatOne_quatMul, toR4_pauliI]
    simp [quatConj]

/-- The diagonal circle fixes `1,i` and rotates the `j,k` plane through twice its angle. -/
theorem diagonal_circle_action (t : ℝ) (x : QuaternionSpace) :
    (quaternionAction (SpecialUnitaryGroup.nativeHomeomorph 2 (u1Subgroup t),
      SpecialUnitaryGroup.nativeHomeomorph 2 (u1Subgroup t))).val.mulVec (ofLp x) =
      ![x 0, x 1, Real.cos (2*t) * x 2 - Real.sin (2*t) * x 3,
        Real.sin (2*t) * x 2 + Real.cos (2*t) * x 3] := by
  rw [quaternionAction_mulVec]
  simp only [quaternionEquiv_historical]
  change ofLp (quatMul (quatMul (toR4 (u1Subgroup t)) x)
    (quatConj (toR4 (u1Subgroup t)))) = _
  rw [toR4_u1Subgroup]
  ext i
  fin_cases i <;> simp [quatMul, quatConj, Real.cos_two_mul, Real.sin_two_mul]
  · linear_combination x 0 * Real.cos_sq_add_sin_sq t
  · linear_combination x 1 * Real.cos_sq_add_sin_sq t
  · linear_combination -x 2 * Real.cos_sq_add_sin_sq t
  · linear_combination -x 3 * Real.cos_sq_add_sin_sq t

example : quaternionAction (negativeIdentity, negativeIdentity) = 1 :=
  individual_sign_controls.1

assert_pure_kernel quaternionEquiv
assert_pure_kernel continuous_quaternionEquiv
assert_pure_kernel quaternionEquiv_coordinates
assert_pure_kernel sphereAction_mul
assert_pure_kernel sphereAction_norm
assert_pure_kernel sphereActionIsometry
assert_pure_kernel continuous_sphereAction
assert_pure_kernel sphereMatrix_mul
assert_pure_kernel sphereMatrix_orthogonal
assert_pure_kernel continuous_sphereMatrix
assert_pure_kernel sphereMatrix_det
assert_pure_kernel quaternionAction
assert_pure_kernel continuous_quaternionAction
assert_pure_kernel quaternionAction_mulVec
assert_pure_kernel sphereAction_kernel
assert_pure_kernel quaternionAction_eq_one_iff
assert_pure_kernel left_factor_injective
assert_pure_kernel left_pauli_noncommute
assert_pure_kernel negativeIdentity_ne_one
assert_pure_kernel individual_sign_controls
assert_pure_kernel pauli_controls
assert_pure_kernel diagonal_circle_action

#print axioms quaternionAction
#print axioms continuous_quaternionAction
#print axioms quaternionAction_eq_one_iff
#print axioms diagonal_circle_action

end PhysProof.SpecialUnitaryQuaternionAction
