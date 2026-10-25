import PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionAction
import Mathlib.GroupTheory.QuotientGroup.Basic
import Mathlib.Topology.Algebra.Group.Quotient

/-!
# SO(4) as the quotient of the actual quaternion action

A hyperplane reflection with unit normal `u` is `x ↦ -u*conj(x)*u`.
Thus two reflections with normalized normals `u,v` are the action of
`(u*v⁻¹,u⁻¹*v)`. Even reflection factorization proves surjectivity of the
existing native SU(2) × SU(2) action. Its earned diagonal-sign kernel gives
both a group equivalence and a homeomorphism of the actual quotient with SO(4).
This is a vector-action quotient, without a Clifford lift or a Spin sign claim.
-/

noncomputable section
namespace PhysProof.SpecialUnitaryQuaternionSurjective

open SpecialUnitaryQuaternionAction SpecialUnitaryGroup.SU2
open SpecialOrthogonalReflections
open WithLp (toLp ofLp)

/-- Hamilton multiplication gives the Euclidean line-reflection numerator. -/
theorem quatMul_conj_mul (u x : QuaternionSpace) :
    quatMul (quatMul u (quatConj x)) u =
      (2 * inner ℝ u x) • u - (‖u‖ ^ 2) • x := by
  rw [norm_sq_eq_sum_sq]
  have hi : inner ℝ u x = x 0 * u 0 + x 1 * u 1 + x 2 * u 2 + x 3 * u 3 := by
    change (∑ i : Fin 4, x i * u i) = _
    rw [Fin.sum_univ_four]
  rw [hi]
  ext i
  fin_cases i <;> simp [quatMul, quatConj] <;> ring

/-- A genuine nonzero normal gives a genuine unit quaternion. -/
def unitNormal (v : QuaternionSpace) (hv : v ≠ 0) : S3 :=
  ⟨‖v‖⁻¹ • v, mem_sphere_zero_iff_norm.mpr (norm_smul_inv_norm hv)⟩

@[simp] theorem unitNormal_norm (v : QuaternionSpace) (hv : v ≠ 0) :
    ‖(unitNormal v hv).val‖ = 1 := mem_sphere_zero_iff_norm.mp (unitNormal v hv).property

theorem unitNormal_span (v : QuaternionSpace) (hv : v ≠ 0) :
    ℝ ∙ (unitNormal v hv).val = ℝ ∙ v :=
  Submodule.span_singleton_smul_eq
    (isUnit_iff_ne_zero.mpr (inv_ne_zero (norm_ne_zero_iff.mpr hv))) v

/-- The sign is the hyperplane sign, in the fixed ordered basis `(1,i,j,k)`. -/
theorem hyperplane_reflection (v : QuaternionSpace) (hv : v ≠ 0)
    (x : QuaternionSpace) :
    (ℝ ∙ v)ᗮ.reflection x =
      -quatMul (quatMul (unitNormal v hv).val (quatConj x)) (unitNormal v hv).val := by
  rw [Submodule.reflection_orthogonal_apply, quatMul_conj_mul,
    unitNormal_norm, one_pow, one_smul]
  congr 1
  have h := Submodule.reflection_singleton_apply (𝕜 := ℝ) (unitNormal v hv).val x
  simp only [unitNormal_span, unitNormal_norm, RCLike.ofReal_one, one_pow, div_one] at h
  rw [h]
  ext i
  simp only [PiLp.sub_apply, PiLp.smul_apply, smul_eq_mul, nsmul_eq_mul,
    Nat.cast_ofNat]
  ring

/-- Matrix evaluation is exactly the hyperplane reflection used in its definition. -/
theorem reflectionMatrix_mulVec (v x : QuaternionSpace) :
    (reflectionMatrix v).mulVec (ofLp x) = ofLp ((ℝ ∙ v)ᗮ.reflection x) := by
  exact congrArg (fun T : QuaternionSpace →ₗ[ℝ] QuaternionSpace => ofLp (T x))
    (Matrix.toEuclideanLin.apply_symm_apply ((ℝ ∙ v)ᗮ.reflection.toLinearMap))

/-- Explicit native SU(2) parameters for the two specified reflections. -/
def reflectionParameters (v w : QuaternionSpace) (hv : v ≠ 0) (hw : w ≠ 0) :
    SU2 × SU2 :=
  (quaternionEquiv.symm (unitNormal v hv * (unitNormal w hw)⁻¹),
   quaternionEquiv.symm ((unitNormal v hv)⁻¹ * unitNormal w hw))

#check reflectionParameters

/-- The two reflection signs cancel and fix the left/right multiplication order. -/
theorem reflectionParameters_action (v w : QuaternionSpace)
    (hv : v ≠ 0) (hw : w ≠ 0) (x : QuaternionSpace) :
    (quaternionAction (reflectionParameters v w hv hw)).val.mulVec (ofLp x) =
      (reflectionPair v w hv hw).val.mulVec (ofLp x) := by
  rw [reflectionParameters, quaternionAction_mulVec]
  simp only [MulEquiv.apply_symm_apply]
  change ofLp (quatMul
    (quatMul (quatMul (unitNormal v hv).val (quatConj (unitNormal w hw).val)) x)
    (quatConj (quatMul (quatConj (unitNormal v hv).val) (unitNormal w hw).val))) =
    (reflectionMatrix v * reflectionMatrix w).mulVec (ofLp x)
  rw [← Matrix.mulVec_mulVec, reflectionMatrix_mulVec, reflectionMatrix_mulVec,
    hyperplane_reflection w hw, hyperplane_reflection v hv]
  simp only [WithLp.toLp_ofLp, quatConj_neg, quatConj_quatMul, quatConj_quatConj,
    quatMul_neg_right, quatMul_neg_left, neg_neg, quatMul_assoc]

/-- Every actual reflection pair has the explicit preimage just constructed. -/
theorem quaternionAction_reflectionParameters (v w : QuaternionSpace)
    (hv : v ≠ 0) (hw : w ≠ 0) :
    quaternionAction (reflectionParameters v w hv hw) = reflectionPair v w hv hw := by
  apply Subtype.ext
  apply Matrix.ext_iff_mulVec.mpr
  intro x
  exact reflectionParameters_action v w hv hw (toLp 2 x)

/-- Actual SO(4) surjectivity, earned from its even reflection factorization. -/
theorem quaternionAction_surjective : Function.Surjective quaternionAction := by
  apply MonoidHom.range_eq_top.mp
  apply eq_top_of_reflectionPair_mem
  intro v w hv hw
  exact ⟨reflectionParameters v w hv hw, quaternionAction_reflectionParameters v w hv hw⟩

/-- The quotient subgroup consists of exactly the two diagonal signs. -/
theorem mem_kernel_iff (p : SU2 × SU2) :
    p ∈ quaternionAction.ker ↔
      p = (1, 1) ∨ p = (negativeIdentity, negativeIdentity) := by
  rw [MonoidHom.mem_ker, quaternionAction_eq_one_iff]
  simp only [Prod.ext_iff]

/-- The group equivalence is induced by the existing action, without a new action convention. -/
def quotientEquiv : (SU2 × SU2) ⧸ quaternionAction.ker ≃* SpecialOrthogonalGroup 4 :=
  QuotientGroup.quotientKerEquivOfSurjective quaternionAction quaternionAction_surjective

@[simp] theorem quotientEquiv_mk (p : SU2 × SU2) :
    quotientEquiv (QuotientGroup.mk p) = quaternionAction p := rfl

/-- Continuity descends through the genuine quotient topology. -/
theorem continuous_quotientEquiv : Continuous quotientEquiv := by
  apply (QuotientGroup.isQuotientMap_mk quaternionAction.ker).continuous_iff.mpr
  exact continuous_quaternionAction

/-- Compactness of the actual SU(2) factors upgrades the quotient equivalence to a homeomorphism. -/
def quotientHomeomorph :
    (SU2 × SU2) ⧸ quaternionAction.ker ≃ₜ SpecialOrthogonalGroup 4 := by
  letI : CompactSpace SU2 := (SpecialUnitaryGroup.nativeHomeomorph 2).compactSpace
  letI : T2Space (SpecialOrthogonalGroup 4) :=
    inferInstanceAs (T2Space { A : Matrix (Fin 4) (Fin 4) ℝ //
      A * A.transpose = 1 ∧ A.det = 1 })
  exact Continuous.homeoOfEquivCompactToT2 (f := quotientEquiv.toEquiv)
    continuous_quotientEquiv

@[simp] theorem quotientHomeomorph_apply (q : (SU2 × SU2) ⧸ quaternionAction.ker) :
    quotientHomeomorph q = quotientEquiv q := rfl

/-- The same homeomorphism respects the quotient group operation. -/
theorem quotientHomeomorph_mul (q r : (SU2 × SU2) ⧸ quaternionAction.ker) :
    quotientHomeomorph (q * r) = quotientHomeomorph q * quotientHomeomorph r :=
  quotientEquiv.map_mul q r

/-- A single nonzero reflection cannot be an SO(4) target. -/
theorem single_reflection_excluded (v : QuaternionSpace) (hv : v ≠ 0) :
    ¬ ∃ A : SpecialOrthogonalGroup 4, A.val = reflectionMatrix v :=
  reflectionMatrix_not_specialOrthogonal hv

private theorem quatOne_ne_zero : quatOne ≠ 0 := by
  intro h
  have := congrArg (fun x : QuaternionSpace => x 0) h
  norm_num [quatOne] at this

private theorem pauliI_ne_zero : toR4 pauliI ≠ 0 := by
  intro h
  have := congrArg (fun x : QuaternionSpace => x 1) h
  norm_num [toR4_pauliI] at this

/-- The actual target flips the real and `i` axes and fixes the other two. -/
def coordinateHalfTurn : SpecialOrthogonalGroup 4 :=
  reflectionPair quatOne (toR4 pauliI) quatOne_ne_zero pauliI_ne_zero

theorem coordinateHalfTurn_action (x : QuaternionSpace) :
    coordinateHalfTurn.val.mulVec (ofLp x) = ![-x 0, -x 1, x 2, x 3] := by
  change (reflectionMatrix quatOne * reflectionMatrix (toR4 pauliI)).mulVec (ofLp x) = _
  rw [← Matrix.mulVec_mulVec, reflectionMatrix_mulVec, reflectionMatrix_mulVec,
    hyperplane_reflection _ pauliI_ne_zero, hyperplane_reflection _ quatOne_ne_zero]
  have h1 : (unitNormal quatOne quatOne_ne_zero).val = quatOne := by
    simp [unitNormal, norm_quatOne]
  have hi : (unitNormal (toR4 pauliI) pauliI_ne_zero).val = toR4 pauliI := by
    simp [unitNormal, norm_toR4]
  rw [h1, hi, toR4_pauliI]
  ext i
  fin_cases i <;> simp [quatMul, quatConj, quatOne]

theorem coordinateHalfTurn_ne_one : coordinateHalfTurn ≠ 1 := by
  intro h
  have hx := coordinateHalfTurn_action quatOne
  rw [h] at hx
  change (1 : Matrix (Fin 4) (Fin 4) ℝ).mulVec (ofLp quatOne) = _ at hx
  rw [Matrix.one_mulVec] at hx
  have := congrArg (fun x : Fin 4 → ℝ => x 0) hx
  norm_num [quatOne] at this

/-- A specified nonidentity target has the explicit reflection-pair preimage. -/
theorem coordinateHalfTurn_preimage :
    quaternionAction (reflectionParameters quatOne (toR4 pauliI)
      quatOne_ne_zero pauliI_ne_zero) = coordinateHalfTurn :=
  quaternionAction_reflectionParameters _ _ _ _

/-- The diagonal sign collapses in the quotient; either individual sign does not. -/
theorem quotient_sign_controls :
    (QuotientGroup.mk (negativeIdentity, negativeIdentity) :
      (SU2 × SU2) ⧸ quaternionAction.ker) = 1 ∧
    (QuotientGroup.mk (negativeIdentity, 1) :
      (SU2 × SU2) ⧸ quaternionAction.ker) ≠ 1 ∧
    (QuotientGroup.mk (1, negativeIdentity) :
      (SU2 × SU2) ⧸ quaternionAction.ker) ≠ 1 := by
  constructor
  · apply quotientEquiv.injective
    simpa using individual_sign_controls.1
  constructor
  · intro h
    apply individual_sign_controls.2.1
    simpa using congrArg quotientEquiv h
  · intro h
    apply individual_sign_controls.2.2
    simpa using congrArg quotientEquiv h

example : Function.Surjective quaternionAction := quaternionAction_surjective
example : coordinateHalfTurn ≠ 1 := coordinateHalfTurn_ne_one

assert_pure_kernel quatMul_conj_mul
assert_pure_kernel unitNormal
assert_pure_kernel unitNormal_span
assert_pure_kernel hyperplane_reflection
assert_pure_kernel reflectionMatrix_mulVec
assert_pure_kernel reflectionParameters
assert_pure_kernel reflectionParameters_action
assert_pure_kernel quaternionAction_reflectionParameters
assert_pure_kernel quaternionAction_surjective
assert_pure_kernel mem_kernel_iff
assert_pure_kernel quotientEquiv
assert_pure_kernel continuous_quotientEquiv
assert_pure_kernel quotientHomeomorph
assert_pure_kernel quotientHomeomorph_mul
assert_pure_kernel single_reflection_excluded
assert_pure_kernel coordinateHalfTurn_action
assert_pure_kernel coordinateHalfTurn_ne_one
assert_pure_kernel coordinateHalfTurn_preimage
assert_pure_kernel quotient_sign_controls

#print axioms quaternionAction_surjective
#print axioms quotientHomeomorph
#print axioms coordinateHalfTurn_preimage
#print axioms quotient_sign_controls

end PhysProof.SpecialUnitaryQuaternionSurjective
