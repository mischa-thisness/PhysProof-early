import PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareSpinLift
import PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionSpinLift
import PhysProof.Algebra.LieGroup.EuclideanSpinBlockInclusion
import PhysProof.Physics.GUT.PatiSalamHyperchargeCandidate
import Mathlib.Topology.Algebra.Group.Quotient

/-!
# The actual Pati-Salam quotient inside Spin(10)

Compose the earned SU(4) and SU(2) product lifts with the actual orthogonal Spin
block map. Its exact kernel is the simultaneous native matrix sign. The explicit
quotient by that two-element subgroup therefore embeds continuously and as a
closed subgroup in the genuine Clifford Spin(10). The existing opaque GUT
interfaces and original Standard Model maps remain unchanged.
-/

noncomputable section
namespace PhysProof.PatiSalamSpin10Construction

open EuclideanSpin SpecialUnitaryExteriorSquareSpinLift SpecialUnitaryQuaternionSpinLift
open PatiSalamHyperchargeCandidate Matrix
open WithLp (toLp ofLp)

/-- The existing product carrier receives its native matrix product topology. -/
instance productTopology : TopologicalSpace PatiSalamGroup :=
  inferInstanceAs (TopologicalSpace
    (SU4 × Matrix.specialUnitaryGroup (Fin 2) ℂ × SU2R))

instance productTopologicalGroup : IsTopologicalGroup PatiSalamGroup :=
  inferInstanceAs (IsTopologicalGroup
    (SU4 × Matrix.specialUnitaryGroup (Fin 2) ℂ × SU2R))

instance productCompact : CompactSpace PatiSalamGroup := by
  letI : CompactSpace SU4 := (SpecialUnitaryGroup.nativeHomeomorph 4).compactSpace
  letI : CompactSpace (Matrix.specialUnitaryGroup (Fin 2) ℂ) :=
    (SpecialUnitaryGroup.nativeHomeomorph 2).compactSpace
  exact inferInstanceAs (CompactSpace
    (SU4 × Matrix.specialUnitaryGroup (Fin 2) ℂ × SU2R))

/-- The public diagonal sign supplies its actual native matrix components. -/
abbrev negativeFour : SU4 := diagonalSign.1
abbrev negativeTwo : Matrix.specialUnitaryGroup (Fin 2) ℂ := diagonalSign.2.1

@[simp] theorem negativeFour_val : negativeFour.val = -1 := rfl
@[simp] theorem negativeTwo_val : negativeTwo.val = -1 := rfl

/-- Identify the earned exterior-square sign with the existing native matrix sign. -/
theorem su4_negativeIdentity :
    SpecialUnitaryExteriorSquareAction.negativeIdentity = negativeFour := by
  apply Subtype.ext
  change Matrix.diagonal ![-1, -1, -1, -1] = (-1 : Matrix (Fin 4) (Fin 4) ℂ)
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [Matrix.diagonal_apply, Matrix.one_apply]

/-- Identify the quaternion sign with the same existing native matrix convention. -/
theorem su2_negativeIdentity :
    SpecialUnitaryQuaternionAction.negativeIdentity = negativeTwo := by
  apply Subtype.ext
  ext i j
  fin_cases i <;> fin_cases j <;> rfl

@[simp] theorem exteriorSpinLift_negativeFour :
    exteriorSpinLift (negativeFour) = minusOne (0 : Fin 6) := by
  rw [← su4_negativeIdentity, exteriorSpinLift_negativeIdentity]

@[simp] theorem quaternionSpinLift_negativePair :
    quaternionSpinLift (negativeTwo, negativeTwo) = minusOne (0 : Fin 4) := by
  rw [← su2_negativeIdentity, quaternionSpinLift_diagonal_negative]

/-- The actual product homomorphism on the existing unquotiented Pati-Salam carrier. -/
def productSpin10 : PatiSalamGroup →* Spin 10 :=
  (blockSpin 6 4).comp (exteriorSpinLift.prodMap quaternionSpinLift)

#check productSpin10

@[simp] theorem productSpin10_apply (p : PatiSalamGroup) :
    productSpin10 p = blockSpin 6 4 (exteriorSpinLift p.1, quaternionSpinLift p.2) := rfl

theorem continuous_productSpin10 : Continuous productSpin10 :=
  (continuous_blockSpin 6 4).comp
    ((continuous_exteriorSpinLift.comp continuous_fst).prodMk
      (continuous_quaternionSpinLift.comp continuous_snd))

/-- Exact action on both real coordinate blocks, for every source point and vector. -/
theorem productSpin10_vectorAction (p : PatiSalamGroup)
    (z : SpecialUnitaryExteriorSquareAction.MixedSpace) (w : Fin 4 → ℝ) :
    vectorAction 10 (productSpin10 p)
        (Fin.append (ofLp (SpecialUnitaryRealification.realCoordinates 3 z)) w) =
      Fin.append
        (ofLp (SpecialUnitaryRealification.realCoordinates 3
          (SpecialUnitaryExteriorSquareAction.mixedAction p.1 z)))
        ((SpecialUnitaryQuaternionAction.quaternionAction p.2).val *ᵥ w) := by
  rw [productSpin10_apply, blockSpin_action (m := 6) (n := 4), exteriorSpinLift_vectorAction,
    ← toSpecialOrthogonal_mulVec, quaternionSpinLift_projection]

/-- The actual product map kills precisely identity and the simultaneous three-factor sign. -/
theorem productSpin10_eq_one_iff (p : PatiSalamGroup) :
    productSpin10 p = 1 ↔ p = 1 ∨ p = diagonalSign := by
  rw [productSpin10_apply, blockSpin_eq_one_iff]
  constructor
  · rintro (⟨h4, h2⟩ | ⟨h4, h2⟩)
    · exact Or.inl (Prod.ext
        (exteriorSpinLift_injective (h4.trans exteriorSpinLift.map_one.symm))
        (quaternionSpinLift_injective (h2.trans quaternionSpinLift.map_one.symm)))
    · right
      apply Prod.ext
      · apply exteriorSpinLift_injective
        rw [show diagonalSign.1 = negativeFour from rfl, exteriorSpinLift_negativeFour]
        exact Subtype.ext h4
      · apply quaternionSpinLift_injective
        rw [show diagonalSign.2 = (negativeTwo, negativeTwo) from rfl,
          quaternionSpinLift_negativePair]
        exact Subtype.ext h2
  · rintro (rfl | rfl)
    · left
      exact ⟨exteriorSpinLift.map_one, quaternionSpinLift.map_one⟩
    · right
      change (exteriorSpinLift (negativeFour)).val = -1 ∧
        (quaternionSpinLift (negativeTwo, negativeTwo)).val = -1
      rw [exteriorSpinLift_negativeFour, quaternionSpinLift_negativePair]
      exact ⟨rfl, rfl⟩

/-- An explicit subgroup generated by the already proved order-two diagonal sign. -/
def signSubgroup : Subgroup PatiSalamGroup := Subgroup.zpowers diagonalSign

theorem kernel_eq_signSubgroup : productSpin10.ker = signSubgroup := by
  ext p
  exact (productSpin10_eq_one_iff p).trans (mem_sign_iff p).symm

instance signSubgroup_normal : signSubgroup.Normal := by
  rw [← kernel_eq_signSubgroup]
  infer_instance

/-- The quotient domain is explicit, rather than an unspecified future PS group. -/
abbrev PatiSalamQuotient := PatiSalamGroup ⧸ signSubgroup

/-- The induced homomorphism to the genuine Clifford Spin group. -/
def quotientSpin10 : PatiSalamQuotient →* Spin 10 :=
  QuotientGroup.lift signSubgroup productSpin10 kernel_eq_signSubgroup.symm.le

@[simp] theorem quotientSpin10_mk (p : PatiSalamGroup) :
    quotientSpin10 (QuotientGroup.mk p) = productSpin10 p := rfl

theorem quotientSpin10_injective : Function.Injective quotientSpin10 := by
  rw [← MonoidHom.ker_eq_bot_iff]
  change (QuotientGroup.lift signSubgroup productSpin10 _).ker = ⊥
  rw [QuotientGroup.ker_lift, kernel_eq_signSubgroup, QuotientGroup.map_mk'_self]

theorem continuous_quotientSpin10 : Continuous quotientSpin10 := by
  apply (QuotientGroup.isQuotientMap_mk signSubgroup).continuous_iff.mpr
  exact continuous_productSpin10

/-- Compact native factors and the Hausdorff Clifford target give a closed embedding. -/
theorem quotientSpin10_isClosedEmbedding : Topology.IsClosedEmbedding quotientSpin10 :=
  continuous_quotientSpin10.isClosedEmbedding quotientSpin10_injective

set_option backward.isDefEq.respectTransparency false in
/-- The matching block signs cancel, while each block sign is a genuine Clifford minus-one. -/
theorem block_sign_controls :
    productSpin10 diagonalSign = 1 ∧
      productSpin10 (negativeFour, 1, 1) = minusOne (0 : Fin 10) ∧
      productSpin10 (1, negativeTwo, negativeTwo) = minusOne (0 : Fin 10) := by
  refine ⟨(productSpin10_eq_one_iff _).mpr (Or.inr rfl), ?_, ?_⟩
  · rw [productSpin10_apply, exteriorSpinLift_negativeFour,
      show quaternionSpinLift (1, 1) = 1 from quaternionSpinLift.map_one,
      blockSpin_apply, map_one, mul_one]
    exact gut_block_minusOne_control.1
  · rw [productSpin10_apply, map_one, quaternionSpinLift_negativePair,
      blockSpin_apply, map_one, one_mul]
    exact gut_block_minusOne_control.2.1

/-- Neither single weak-factor sign disappears in the Spin(10) product map. -/
theorem individual_weak_sign_controls :
    productSpin10 (1, negativeTwo, 1) ≠ 1 ∧
      productSpin10 (1, 1, negativeTwo) ≠ 1 := by
  have hn : negativeTwo ≠ 1 := by
    rw [← su2_negativeIdentity]
    exact SpecialUnitaryQuaternionAction.negativeIdentity_ne_one
  constructor
  · intro h
    rcases (productSpin10_eq_one_iff _).mp h with h | h
    · exact hn (congrArg (fun p : PatiSalamGroup => p.2.1) h)
    · exact hn (congrArg (fun p : PatiSalamGroup => p.2.2) h).symm
  · intro h
    rcases (productSpin10_eq_one_iff _).mp h with h | h
    · exact hn (congrArg (fun p : PatiSalamGroup => p.2.2) h)
    · exact hn (congrArg (fun p : PatiSalamGroup => p.2.1) h).symm

set_option backward.isDefEq.respectTransparency false in
/-- The central quarter-turn reverses the six-block and fixes the four-block. -/
theorem quarterIdentity_vector_control (v : Fin 6 → ℝ) (w : Fin 4 → ℝ) :
    vectorAction 10 (productSpin10 (SpecialUnitaryExteriorSquareAction.quarterIdentity, 1, 1))
      (Fin.append v w) = Fin.append (-v) w := by
  rw [productSpin10_apply, show quaternionSpinLift (1, 1) = 1 from quaternionSpinLift.map_one,
    blockSpin_action (m := 6) (n := 4), map_one]
  rw [← toSpecialOrthogonal_mulVec, exteriorSpinLift_projection,
    SpecialUnitaryExteriorSquareAction.central_action_controls.2.1]
  simp [Matrix.neg_mulVec, Matrix.one_mulVec]

set_option backward.isDefEq.respectTransparency false in
/-- This visible quarter-turn represents a nonidentity quotient class. -/
theorem quarterIdentity_quotient_ne_one :
    (QuotientGroup.mk (SpecialUnitaryExteriorSquareAction.quarterIdentity, 1, 1) :
      PatiSalamQuotient) ≠ 1 := by
  intro h
  have he := congrArg quotientSpin10 h
  simp only [quotientSpin10_mk, map_one] at he
  have hv := quarterIdentity_vector_control (axis 0) 0
  rw [he, map_one] at hv
  change Fin.append (axis (0 : Fin 6)) (0 : Fin 4 → ℝ) =
    Fin.append (-axis (0 : Fin 6)) (0 : Fin 4 → ℝ) at hv
  have hc := congrFun hv (Fin.castAdd 4 (0 : Fin 6))
  rw [Fin.append_left, Fin.append_left] at hc
  norm_num [axis] at hc

/-- The precisely specified sign subgroup, rather than an opaque proposition, is quotiented out. -/
theorem diagonalSign_quotient_eq_one :
    (QuotientGroup.mk diagonalSign : PatiSalamQuotient) = 1 := by
  apply quotientSpin10_injective
  rw [quotientSpin10_mk, map_one, block_sign_controls.1]

/-- The proved hypercharge candidate has exactly the existing SU(5) map's kernel after this map. -/
theorem candidate_composite_kernel : (productSpin10.comp betaPlus).ker = inclSM.ker := by
  rw [← MonoidHom.comap_ker, kernel_eq_signSubgroup]
  exact sign_preimage_eq_SU5_kernel

example : productSpin10 diagonalSign = 1 := block_sign_controls.1
example : productSpin10 (negativeFour, 1, 1) ≠ 1 := by
  rw [block_sign_controls.2.1]
  exact minusOne_ne_one 0
example : Function.Injective quotientSpin10 := quotientSpin10_injective

assert_pure_kernel productTopology
assert_pure_kernel productTopologicalGroup
assert_pure_kernel productCompact
assert_pure_kernel su4_negativeIdentity
assert_pure_kernel su2_negativeIdentity
assert_pure_kernel exteriorSpinLift_negativeFour
assert_pure_kernel quaternionSpinLift_negativePair
assert_pure_kernel productSpin10
assert_pure_kernel continuous_productSpin10
assert_pure_kernel productSpin10_vectorAction
assert_pure_kernel productSpin10_eq_one_iff
assert_pure_kernel kernel_eq_signSubgroup
assert_pure_kernel signSubgroup_normal
assert_pure_kernel quotientSpin10
assert_pure_kernel quotientSpin10_injective
assert_pure_kernel continuous_quotientSpin10
assert_pure_kernel quotientSpin10_isClosedEmbedding
assert_pure_kernel block_sign_controls
assert_pure_kernel individual_weak_sign_controls
assert_pure_kernel quarterIdentity_vector_control
assert_pure_kernel quarterIdentity_quotient_ne_one
assert_pure_kernel diagonalSign_quotient_eq_one
assert_pure_kernel candidate_composite_kernel

#print axioms productSpin10
#print axioms productSpin10_eq_one_iff
#print axioms quotientSpin10_injective
#print axioms quotientSpin10_isClosedEmbedding
#print axioms block_sign_controls
#print axioms candidate_composite_kernel

end PhysProof.PatiSalamSpin10Construction
