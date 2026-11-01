import PhysProof.Algebra.LieGroup.E8GeckCompactManifold
import Mathlib.Geometry.Manifold.GroupLieAlgebra

/-!
# The canonical tangent Lie algebra of the constructed compact E8 group

The bracket used here is Mathlib's bracket of actual left-invariant vector fields.
The faithful manifold inclusion is differentiated before the operator commutator
is compared with the compact E8 bracket.
-/

noncomputable section
namespace PhysProof.E8GeckCompactTangent
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactLocalSlice
open E8GeckCompactExponential E8GeckCompactGroupSimplicity E8GeckCompactManifold
open scoped Topology Manifold ContDiff

local instance : _root_.Group Carrier := inferInstanceAs (_root_.Group IdentityAut)
local instance : TopologicalSpace Model :=
  (inferInstance : NormedAddCommGroup Model).toUniformSpace.toTopologicalSpace

local instance : CompleteSpace Model := FiniteDimensional.complete ℝ Model

abbrev Tangent := GroupLieAlgebra 𝓘(ℝ, Model) Carrier

/-- Pull the genuine invariant field into the identity chart. -/
def chartField (v : Tangent) : Model → Model :=
  VectorField.mpullbackWithin 𝓘(ℝ, Model) 𝓘(ℝ, Model)
    (extChartAt 𝓘(ℝ, Model) (1 : Carrier)).symm (mulInvariantVectorField v)
    (Set.range 𝓘(ℝ, Model))

@[simp] theorem identity_chart_center :
    extChartAt 𝓘(ℝ, Model) (1 : Carrier) 1 = 0 := by
  simpa only [extChart_apply] using chart_center (1 : Carrier)

@[simp] theorem chartField_zero (v : Tangent) : chartField v 0 = v := by
  have hc : mfderivWithin 𝓘(ℝ, Model) 𝓘(ℝ, Model)
      (extChartAt 𝓘(ℝ, Model) (1 : Carrier)).symm
      (Set.range 𝓘(ℝ, Model)) 0 = ContinuousLinearMap.id ℝ Model := by
    simpa only [identity_chart_center] using
      (mfderivWithin_range_extChartAt_symm (I := 𝓘(ℝ, Model)) (x := (1 : Carrier)))
  unfold chartField
  rw [VectorField.mpullbackWithin_apply, hc]
  change (ContinuousLinearMap.id ℝ Model).inverse
    (mulInvariantVectorField v ((extChartAt 𝓘(ℝ, Model) (1 : Carrier)).symm 0)) = v
  rw [ContinuousLinearMap.inverse_id]
  have hi : (extChartAt 𝓘(ℝ, Model) (1 : Carrier)).symm 0 = 1 := by
    rw [← identity_chart_center]
    exact extChartAt_to_inv (1 : Carrier)
  rw [hi]
  simp [mulInvariantVectorField]

/-- The chart derivative at its center is the identity, so this is the canonical bracket. -/
theorem canonical_bracket_coordinates (v w : Tangent) :
    ⁅v,w⁆ = VectorField.lieBracket ℝ (chartField v) (chartField w) 0 := by
  rw [GroupLieAlgebra.bracket_def]
  simp only [VectorField.mlieBracket, VectorField.mlieBracketWithin_apply,
    mfderiv_extChartAt_self, ContinuousLinearMap.inverse_id,
    ContinuousLinearMap.id_apply, Set.preimage_univ, Set.univ_inter,
    modelWithCornersSelf_coe, Set.range_id, VectorField.lieBracketWithin_univ,
    identity_chart_center]
  change (ContinuousLinearMap.id ℝ Model).inverse _ = _
  rw [ContinuousLinearMap.inverse_id]
  rfl

/-- Smoothness of actual invariant fields gives differentiability of their chart expression. -/
theorem chartField_differentiable (v : Tangent) : DifferentiableAt ℝ (chartField v) 0 := by
  have h := (mdifferentiableAt_mulInvariantVectorField v (g := (1 : Carrier))).mdifferentiableWithinAt
    |>.differentiableWithinAt_mpullbackWithin_vectorField
  simpa only [chartField, Set.preimage_univ, Set.univ_inter, modelWithCornersSelf_coe, Set.range_id,
    identity_chart_center, differentiableWithinAt_univ] using h

/-- The actual manifold inclusion carries left-invariant fields to left multiplication. -/
theorem inclusion_left_field (g : Carrier) (v : Tangent) :
    (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator) g)
      (mulInvariantVectorField v g) = (fun A : Operator => operator g * A) (inclusionTangent v) := by
  have hf := operator_contMDiff.mdifferentiable (by simp : (ω : WithTop ℕ∞) ≠ 0)
  have hl := (contMDiff_mul_left (I := 𝓘(ℝ, Model)) (n := (ω : WithTop ℕ∞))
    (a := g)).mdifferentiable (by simp : (ω : WithTop ℕ∞) ≠ 0)
  have hc := mfderiv_comp (I' := 𝓘(ℝ, Model)) (1 : Carrier) (hf g) (hl 1)
  have heq : (operator : Carrier → Operator) ∘ (g * ·) =
      (ContinuousLinearMap.mul ℝ Operator (operator g)) ∘ operator := by
    funext h
    exact map_mul operator g h
  rw [heq, mfderiv_comp (I' := 𝓘(ℝ, Operator))] at hc
  · simpa only [mul_one, inclusion_mfderiv, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.mfderiv_eq, ContinuousLinearMap.mul_apply', mulInvariantVectorField]
      using congrArg (fun L => L v) hc.symm
  · exact (ContinuousLinearMap.mul ℝ Operator (operator g)).contMDiff.mdifferentiableAt
      (by simp : (ω : WithTop ℕ∞) ≠ 0)
  · exact hf 1

assert_pure_kernel canonical_bracket_coordinates
assert_pure_kernel chartField_differentiable
assert_pure_kernel inclusion_left_field
#print axioms PhysProof.E8GeckCompactTangent.inclusion_left_field
end PhysProof.E8GeckCompactTangent
