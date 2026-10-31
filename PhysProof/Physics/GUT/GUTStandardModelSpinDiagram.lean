import PhysProof.Physics.GUT.PatiSalamSpin10Construction
import PhysProof.Algebra.LieGroup.SpecialUnitarySpinLift

/-!
# The corrected Standard Model square in the actual Spin group

The separate positive-color hypercharge candidate is compared with the existing
SU(5) block map through explicit real coordinates. Quaternion coordinates for a
weak complex vector `(v₀,v₁)` are `(re v₁,-im v₁,re v₀,im v₀)`. The corresponding
quadratic isometry induces a genuine Clifford Spin homomorphism. The original
opaque inclusions and the incompatible original Pati-Salam map are unchanged.
-/

noncomputable section
namespace PhysProof.GUTStandardModelSpinDiagram

open Matrix EuclideanSpin SpecialUnitaryRealification
open PatiSalamHyperchargeCandidate PatiSalamSpin10Construction
open WithLp (toLp ofLp)

/-- The native realification coordinates are changed only in the weak block. -/
def coordinateChange : quadraticForm 10 →qᵢ quadraticForm 10 where
  toFun v := ![v 0, v 1, v 2, v 3, v 4, v 5, v 8, -v 9, v 6, v 7]
  map_add' v w := by ext i; fin_cases i <;> simp [add_comm]
  map_smul' r v := by ext i; fin_cases i <;> simp
  map_app' v := by simp [quadraticForm_apply, Fin.sum_univ_succ]; ring

/-- The inverse coordinate change is explicit, including its conjugate sign. -/
def inverseCoordinateChange : quadraticForm 10 →qᵢ quadraticForm 10 where
  toFun v := ![v 0, v 1, v 2, v 3, v 4, v 5, v 8, v 9, v 6, -v 7]
  map_add' v w := by ext i; fin_cases i <;> simp [add_comm]
  map_smul' r v := by ext i; fin_cases i <;> simp
  map_app' v := by simp [quadraticForm_apply, Fin.sum_univ_succ]; ring

@[simp] theorem coordinateChange_apply (v : Fin 10 → ℝ) :
    coordinateChange v = ![v 0, v 1, v 2, v 3, v 4, v 5, v 8, -v 9, v 6, v 7] := rfl

@[simp] theorem inverseCoordinateChange_apply (v : Fin 10 → ℝ) :
    inverseCoordinateChange v =
      ![v 0, v 1, v 2, v 3, v 4, v 5, v 8, v 9, v 6, -v 7] := rfl

@[simp] theorem inverse_coordinateChange (v : Fin 10 → ℝ) :
    inverseCoordinateChange (coordinateChange v) = v := by
  ext i; fin_cases i <;> simp [coordinateChange_apply, inverseCoordinateChange_apply]

@[simp] theorem coordinateChange_inverse (v : Fin 10 → ℝ) :
    coordinateChange (inverseCoordinateChange v) = v := by
  ext i; fin_cases i <;> simp [coordinateChange_apply, inverseCoordinateChange_apply]

/-- The weak complex coordinates expressed in the actual quaternion convention. -/
def weakCoordinates (z : CVec 2) : Fin 4 → ℝ :=
  ![(z 1).re, -(z 1).im, (z 0).re, (z 0).im]

/-- Explicit four-by-four entries of the already defined corrected hypercharge map. -/
theorem color_matrix (x : StandardModelGroup) : (betaPlus x).1.val =
    !![(x.2.2 : ℂ) * x.1.val 0 0, (x.2.2 : ℂ) * x.1.val 0 1,
        (x.2.2 : ℂ) * x.1.val 0 2, 0;
      (x.2.2 : ℂ) * x.1.val 1 0, (x.2.2 : ℂ) * x.1.val 1 1,
        (x.2.2 : ℂ) * x.1.val 1 2, 0;
      (x.2.2 : ℂ) * x.1.val 2 0, (x.2.2 : ℂ) * x.1.val 2 1,
        (x.2.2 : ℂ) * x.1.val 2 2, 0;
      0, 0, 0, (x.2.2 : ℂ) ^ (-3 : ℤ)] := by
  rw [betaPlus_SU4]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.reindex_apply, Matrix.submatrix,
    finSumFinEquiv, Matrix.fromBlocks, Fin.addCases] <;> rfl

/-- The color part of the corrected exterior-square action has hypercharge -2. -/
theorem color_action (x : StandardModelGroup)
    (z : SpecialUnitaryExteriorSquareAction.MixedSpace) :
    SpecialUnitaryExteriorSquareAction.mixedAction (betaPlus x).1 z =
      (((x.2.2 : ℂ) ^ (-2 : ℤ)) • x.1.val).toEuclideanLin z := by
  have hp : (x.2.2 : ℂ) * (x.2.2 : ℂ) ^ (-3 : ℤ) =
      (x.2.2 : ℂ) ^ (-2 : ℤ) := by
    calc
      _ = (x.2.2 : ℂ) ^ (1 : ℤ) * (x.2.2 : ℂ) ^ (-3 : ℤ) := by rw [zpow_one]
      _ = _ := zpow_add₀ (Circle.coe_ne_zero x.2.2) 1 (-3) |>.symm
  rw [← hp]
  ext i
  fin_cases i <;>
    simp [SpecialUnitaryExteriorSquareAction.mixedAction,
      SpecialUnitaryExteriorSquareAction.extract,
      SpecialUnitaryExteriorSquareAction.compoundRealLinear,
      SpecialUnitaryExteriorSquareAction.compound,
      SpecialUnitaryExteriorSquareAction.embed,
      SpecialUnitaryExteriorSquareAction.lowerIndex,
      SpecialUnitaryExteriorSquareAction.upperIndex,
      color_matrix, Matrix.toEuclideanLin, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ,
      ] <;> ring

/-- The weak quaternion action becomes the SU(2) fundamental action with charge 3. -/
theorem weak_action (x : StandardModelGroup) (z : CVec 2) :
    (SpecialUnitaryQuaternionAction.quaternionAction (betaPlus x).2).val *ᵥ
      weakCoordinates z =
        weakCoordinates ((((x.2.2 : ℂ) ^ (3 : ℤ)) • x.2.1.val).toEuclideanLin z) := by
  have he := SpecialUnitaryGroup.SU2.entries_of_mem
    ((SpecialUnitaryGroup.nativeHomeomorph 2).symm x.2.1)
  change x.2.1.val 1 1 = starRingEnd ℂ (x.2.1.val 0 0) ∧
    x.2.1.val 1 0 = -(starRingEnd ℂ (x.2.1.val 0 1)) at he
  change (SpecialUnitaryQuaternionAction.quaternionAction
    (x.2.1, (betaPlus x).2.2)).val *ᵥ weakCoordinates z = _
  rw [SpecialUnitaryQuaternionAction.quaternionAction_mulVec x.2.1
    (betaPlus x).2.2 (toLp 2 (weakCoordinates z))]
  rw [SpecialUnitaryQuaternionAction.quaternionEquiv_coordinates,
    SpecialUnitaryQuaternionAction.quaternionEquiv_coordinates, betaPlus_SU2R]
  ext i
  fin_cases i <;>
    simp [weakCoordinates, SpecialUnitaryGroup.SU2.quatMul,
      SpecialUnitaryGroup.SU2.quatConj, Matrix.toEuclideanLin,
      Matrix.toLpLin_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_succ,
      Matrix.diagonal, he.1, he.2, Complex.mul_re, Complex.mul_im] <;> ring

/-- Color and weak components keep the existing SU(5) block order. -/
def colorPart (z : CVec 5) : CVec 3 := toLp 2 (fun i => z (Fin.castAdd 2 i))

def weakPart (z : CVec 5) : CVec 2 := toLp 2 (fun i => z (Fin.natAdd 3 i))

theorem realCoordinates_three (z : CVec 3) :
    ofLp (realCoordinates 3 z) =
      ![(z 0).re, (z 0).im, (z 1).re, (z 1).im, (z 2).re, (z 2).im] := by
  ext i
  fin_cases i
  · exact realCoordinates_apply 3 z 0 0
  · exact realCoordinates_apply 3 z 0 1
  · exact realCoordinates_apply 3 z 1 0
  · exact realCoordinates_apply 3 z 1 1
  · exact realCoordinates_apply 3 z 2 0
  · exact realCoordinates_apply 3 z 2 1

theorem realCoordinates_five (z : CVec 5) :
    ofLp (realCoordinates 5 z) =
      ![(z 0).re, (z 0).im, (z 1).re, (z 1).im, (z 2).re, (z 2).im,
        (z 3).re, (z 3).im, (z 4).re, (z 4).im] := by
  ext i
  fin_cases i
  · exact realCoordinates_apply 5 z 0 0
  · exact realCoordinates_apply 5 z 0 1
  · exact realCoordinates_apply 5 z 1 0
  · exact realCoordinates_apply 5 z 1 1
  · exact realCoordinates_apply 5 z 2 0
  · exact realCoordinates_apply 5 z 2 1
  · exact realCoordinates_apply 5 z 3 0
  · exact realCoordinates_apply 5 z 3 1
  · exact realCoordinates_apply 5 z 4 0
  · exact realCoordinates_apply 5 z 4 1

/-- This equality fixes every real coordinate, including the weak conjugation. -/
theorem coordinateChange_split (z : CVec 5) :
    coordinateChange (ofLp (realCoordinates 5 z)) =
      Fin.append (ofLp (realCoordinates 3 (colorPart z))) (weakCoordinates (weakPart z)) := by
  rw [realCoordinates_five, realCoordinates_three, coordinateChange_apply]
  ext i
  fin_cases i <;> simp [colorPart, weakPart, weakCoordinates, Fin.append, Fin.addCases]

/-- The already defined SU(5) map acts on the color block with charge -2. -/
theorem su5_color_action (x : StandardModelGroup) (z : CVec 5) :
    colorPart ((inclSM x).val.toEuclideanLin z) =
      (((x.2.2 : ℂ) ^ (-2 : ℤ)) • x.1.val).toEuclideanLin (colorPart z) := by
  rcases x with ⟨h, g, a⟩
  ext i
  fin_cases i <;>
    simp [colorPart, inclSM, inclSM_SU5, Matrix.toEuclideanLin, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Matrix.reindex_apply,
      Matrix.submatrix, finSumFinEquiv, Matrix.fromBlocks, Fin.addCases] <;> ring

/-- The already defined SU(5) map acts on the weak block with charge 3. -/
theorem su5_weak_action (x : StandardModelGroup) (z : CVec 5) :
    weakPart ((inclSM x).val.toEuclideanLin z) =
      (((x.2.2 : ℂ) ^ (3 : ℤ)) • x.2.1.val).toEuclideanLin (weakPart z) := by
  rcases x with ⟨h, g, a⟩
  ext i
  fin_cases i <;>
    simp [weakPart, inclSM, inclSM_SU5, Matrix.toEuclideanLin, Matrix.toLpLin_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_succ, Matrix.reindex_apply,
      Matrix.submatrix, finSumFinEquiv, Matrix.fromBlocks, Fin.addCases] <;> ring

/-- Both actual Spin routes have the same action in the specified coordinates. -/
theorem corrected_vector_action (x : StandardModelGroup) (z : CVec 5) :
    vectorAction 10 (productSpin10 (betaPlus x))
        (coordinateChange (ofLp (realCoordinates 5 z))) =
      coordinateChange (ofLp (realCoordinates 5 ((inclSM x).val.toEuclideanLin z))) := by
  rw [coordinateChange_split, productSpin10_vectorAction, color_action, weak_action,
    coordinateChange_split, su5_color_action, su5_weak_action]

/-- Compare the genuine Spin images after projection to the actual orthogonal group. -/
theorem corrected_projection (x : StandardModelGroup) :
    toSpecialOrthogonal 10 (productSpin10 (betaPlus x)) =
      toSpecialOrthogonal 10
        (mapSpin coordinateChange (SpecialUnitarySpinLift.spinLift 5 (inclSM x))) := by
  apply Subtype.ext
  apply Matrix.ext_iff_mulVec.mpr
  intro v
  let z : CVec 5 := (realCoordinates 5).symm (toLp 2 (inverseCoordinateChange v))
  have hz : coordinateChange (ofLp (realCoordinates 5 z)) = v := by
    simp only [z, LinearIsometryEquiv.apply_symm_apply, WithLp.ofLp_toLp]
    exact coordinateChange_inverse v
  rw [toSpecialOrthogonal_mulVec, toSpecialOrthogonal_mulVec, ← hz]
  rw [mapSpin_vectorAction, SpecialUnitarySpinLift.spinLift_vectorAction 5 (inclSM x) z]
  exact corrected_vector_action x z

theorem continuous_hypercharge_power (k : ℤ) :
    Continuous (fun x : StandardModelGroup => (x.2.2 : ℂ) ^ k) := by
  have h : Continuous (fun x : StandardModelGroup => x.2.2) :=
    continuous_snd.comp continuous_snd
  exact continuous_subtype_val.comp (h.zpow k)

/-- Continuity is proved for the existing matrix-valued SU(5) homomorphism. -/
theorem continuous_inclSM : Continuous inclSM := by
  have hv : Continuous (fun x : StandardModelGroup => (inclSM x).val) := by
    have he : (fun x : StandardModelGroup => (inclSM x).val) =
        fun x => inclSM_SU5 x.1 x.2.1 x.2.2 := by
      funext x; rcases x with ⟨h,g,a⟩; rfl
    rw [he]
    exact (((continuous_hypercharge_power (-2)).smul
      (continuous_subtype_val.comp continuous_fst)).matrix_fromBlocks
      continuous_const continuous_const ((continuous_hypercharge_power 3).smul
        (continuous_subtype_val.comp (continuous_fst.comp continuous_snd)))).matrix_reindex
      finSumFinEquiv finSumFinEquiv
  exact hv.subtype_mk _

/-- Continuity is earned separately for every explicit corrected product factor. -/
theorem continuous_betaPlus : Continuous betaPlus := by
  have h4 : Continuous (fun x : StandardModelGroup => (betaPlus x).1) := by
    have hv : Continuous (fun x : StandardModelGroup => (betaPlus x).1.val) := by
      simp_rw [betaPlus_SU4]
      exact (((continuous_subtype_val.comp (continuous_snd.comp continuous_snd)).smul
        (continuous_subtype_val.comp continuous_fst)).matrix_fromBlocks
        continuous_const continuous_const ((continuous_hypercharge_power (-3)).smul
          continuous_const)).matrix_reindex finSumFinEquiv finSumFinEquiv
    exact hv.subtype_mk _
  have hL : Continuous (fun x : StandardModelGroup => (betaPlus x).2.1) := by
    change Continuous (fun x : StandardModelGroup => x.2.1)
    exact continuous_fst.comp continuous_snd
  have hR : Continuous (fun x : StandardModelGroup => (betaPlus x).2.2) := by
    have hv : Continuous (fun x : StandardModelGroup => (betaPlus x).2.2.val) := by
      simp_rw [betaPlus_SU2R]
      apply Continuous.matrix_diagonal
      apply continuous_pi
      intro i
      fin_cases i
      · exact continuous_hypercharge_power 3
      · exact continuous_hypercharge_power (-3)
    exact hv.subtype_mk _
  change Continuous (fun x : StandardModelGroup => ((betaPlus x).1, (betaPlus x).2.1, (betaPlus x).2.2))
  exact h4.prodMk (hL.prodMk hR)

/-- Connectedness suffices for covering uniqueness; the hypercharge circle remains present. -/
theorem standardModel_connected : ConnectedSpace StandardModelGroup := by
  letI : SimplyConnectedSpace (SU 3) := SpecialUnitarySpinLift.native_simplyConnected 3
  letI : SimplyConnectedSpace (SU 2) := SpecialUnitarySpinLift.native_simplyConnected 2
  have hc : Function.Surjective Circle.exp :=
    fun z => ⟨Complex.arg (z : ℂ), Circle.exp_arg z⟩
  letI : ConnectedSpace Circle := hc.connectedSpace Circle.exp.continuous
  change ConnectedSpace (Matrix.specialUnitaryGroup (Fin 3) ℂ ×
    Matrix.specialUnitaryGroup (Fin 2) ℂ × Circle)
  infer_instance

/-- The actual faithful SU(5) lift expressed in Pati-Salam real coordinates. -/
def su5Spin10 : SU5 →* Spin 10 :=
  (mapSpin coordinateChange).comp (SpecialUnitarySpinLift.spinLift 5)

theorem continuous_su5Spin10 : Continuous su5Spin10 :=
  (continuous_mapSpin coordinateChange).comp (SpecialUnitarySpinLift.continuous_spinLift 5)

theorem su5Spin10_injective : Function.Injective su5Spin10 :=
  (mapSpin_injective coordinateChange).comp (SpecialUnitarySpinLift.spinLift_injective 5)

/-- Pointed covering uniqueness earns equality inside the actual Clifford Spin group. -/
theorem corrected_spin_square : productSpin10.comp betaPlus = su5Spin10.comp inclSM := by
  letI : ConnectedSpace StandardModelGroup := standardModel_connected
  have he : (fun x => productSpin10 (betaPlus x)) = (fun x => su5Spin10 (inclSM x)) :=
    (toSpecialOrthogonal_isCoveringMap 10).eq_of_comp_eq
      (continuous_productSpin10.comp continuous_betaPlus)
      (continuous_su5Spin10.comp continuous_inclSM)
      (by funext x; exact corrected_projection x)
      1 (by simp only [map_one])
  exact MonoidHom.ext (congrFun he)

/-- The quotient product embedding gives the same square on every Standard Model element. -/
theorem corrected_quotient_square (x : StandardModelGroup) :
    quotientSpin10 (QuotientGroup.mk (betaPlus x)) = su5Spin10 (inclSM x) :=
  DFunLike.congr_fun corrected_spin_square x

/-- The original kernel-mismatch witness survives in both corrected Spin routes. -/
theorem old_mismatch_survives :
    su5Spin10 (inclSM GUTEmbeddingKernelBoundary.kernelMismatch) ≠ 1 ∧
      productSpin10 (betaPlus GUTEmbeddingKernelBoundary.kernelMismatch) ≠ 1 := by
  have h : su5Spin10 (inclSM GUTEmbeddingKernelBoundary.kernelMismatch) ≠ 1 := by
    intro he
    exact GUTEmbeddingKernelBoundary.mismatch_not_one_SU5
      (su5Spin10_injective (he.trans su5Spin10.map_one.symm))
  refine ⟨h, ?_⟩
  rw [show productSpin10 (betaPlus GUTEmbeddingKernelBoundary.kernelMismatch) =
      su5Spin10 (inclSM GUTEmbeddingKernelBoundary.kernelMismatch) from
    DFunLike.congr_fun corrected_spin_square _]
  exact h

/-- The known sixfold Standard Model kernel is killed on both sides. -/
theorem standard_kernel_control :
    su5Spin10 (inclSM smKernelGenerator) = 1 ∧
      productSpin10 (betaPlus smKernelGenerator) = 1 := by
  constructor
  · rw [inclSM_smKernelGenerator_eq_one, map_one]
  · rw [show productSpin10 (betaPlus smKernelGenerator) = su5Spin10 (inclSM smKernelGenerator)
      from DFunLike.congr_fun corrected_spin_square _]
    rw [inclSM_smKernelGenerator_eq_one, map_one]

/-- The coordinate change conjugates one weak coordinate and preserves the actual spin sign. -/
theorem coordinate_sign_control :
    coordinateChange (axis (9 : Fin 10)) = -axis 7 ∧
      mapSpin coordinateChange (minusOne (0 : Fin 10)) = minusOne 0 ∧
      minusOne (0 : Fin 10) ≠ 1 := by
  refine ⟨?_, mapSpin_minusOne _ _ _, minusOne_ne_one _⟩
  ext i
  fin_cases i <;> norm_num [coordinateChange_apply, axis, Pi.single_apply, Fin.ext_iff]

/-- A genuine covering-kernel sign is not in the faithful SU(5) image. -/
theorem su5_sign_not_in_range : minusOne (0 : Fin 10) ∉ su5Spin10.range := by
  rintro ⟨U,hU⟩
  apply SpecialUnitarySpinLift.minusOne_not_mem_range 5 (0 : Fin 10)
  refine ⟨U, ?_⟩
  apply mapSpin_injective coordinateChange
  exact hU.trans (mapSpin_minusOne coordinateChange (0 : Fin 10) 0).symm

#check coordinateChange
#check color_action
#check weak_action

assert_pure_kernel coordinateChange
assert_pure_kernel inverseCoordinateChange
assert_pure_kernel coordinateChange_apply
assert_pure_kernel inverseCoordinateChange_apply
assert_pure_kernel inverse_coordinateChange
assert_pure_kernel coordinateChange_inverse
assert_pure_kernel weakCoordinates
assert_pure_kernel color_matrix
assert_pure_kernel color_action
assert_pure_kernel weak_action
assert_pure_kernel colorPart
assert_pure_kernel weakPart
assert_pure_kernel realCoordinates_three
assert_pure_kernel realCoordinates_five
assert_pure_kernel coordinateChange_split
assert_pure_kernel su5_color_action
assert_pure_kernel su5_weak_action
assert_pure_kernel corrected_vector_action
assert_pure_kernel corrected_projection
assert_pure_kernel continuous_hypercharge_power
assert_pure_kernel continuous_inclSM
assert_pure_kernel continuous_betaPlus
assert_pure_kernel standardModel_connected
assert_pure_kernel su5Spin10
assert_pure_kernel continuous_su5Spin10
assert_pure_kernel su5Spin10_injective
assert_pure_kernel corrected_spin_square
assert_pure_kernel corrected_quotient_square
assert_pure_kernel old_mismatch_survives
assert_pure_kernel standard_kernel_control
assert_pure_kernel coordinate_sign_control
assert_pure_kernel su5_sign_not_in_range
#print axioms color_action
#print axioms weak_action
#print axioms corrected_projection
#print axioms continuous_betaPlus
#print axioms standardModel_connected
#print axioms su5Spin10_injective
#print axioms corrected_spin_square
#print axioms old_mismatch_survives
#print axioms standard_kernel_control
#print axioms su5_sign_not_in_range

end PhysProof.GUTStandardModelSpinDiagram
