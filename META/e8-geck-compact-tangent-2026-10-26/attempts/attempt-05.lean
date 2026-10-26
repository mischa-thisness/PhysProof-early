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
local instance : MetricSpace Model :=
  (inferInstance : NormedAddCommGroup Model).toMetricSpace
local instance : UniformSpace Model :=
  (inferInstance : NormedAddCommGroup Model).toUniformSpace
local instance : TopologicalSpace Model :=
  (inferInstance : NormedAddCommGroup Model).toUniformSpace.toTopologicalSpace

local instance : CompleteSpace Model := FiniteDimensional.complete ℝ Model

abbrev Tangent := GroupLieAlgebra 𝓘(ℝ, Model) Carrier

/-- The actual inclusion derivative, with its ambient tangent model made explicit. -/
def differential : Tangent →L[ℝ] Operator := kernel.subtypeL

theorem differential_eq_mfderiv : differential =
    (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator) 1 :
      Tangent →L[ℝ] Operator) := inclusion_mfderiv.symm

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
    have hc := mfderivWithin_range_extChartAt_symm (I := 𝓘(ℝ, Model)) (x := (1 : Carrier))
    change mfderivWithin 𝓘(ℝ, Model) 𝓘(ℝ, Model)
      (extChartAt 𝓘(ℝ, Model) (1 : Carrier)).symm (Set.range 𝓘(ℝ, Model))
      (extChartAt 𝓘(ℝ, Model) (1 : Carrier) 1) = ContinuousLinearMap.id ℝ Model at hc
    rw [identity_chart_center] at hc
    exact hc
  unfold chartField
  rw [VectorField.mpullbackWithin_apply, hc]
  change (ContinuousLinearMap.id ℝ Model).inverse
    (mulInvariantVectorField v ((extChartAt 𝓘(ℝ, Model) (1 : Carrier)).symm 0)) = v
  rw [ContinuousLinearMap.inverse_id]
  have hi : (extChartAt 𝓘(ℝ, Model) (1 : Carrier)).symm 0 = 1 := by
    rw [← identity_chart_center]
    exact extChartAt_to_inv (1 : Carrier)
  rw [hi]
  change ((mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Model) (fun g : Carrier => (1 : Carrier) * g) 1) v) = v
  have he : (fun g : Carrier => (1 : Carrier) * g) = id := funext one_mul
  rw [he, mfderiv_id]
  rfl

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
  simp only [chartField, modelWithCornersSelf_coe, Set.range_id, ContinuousLinearMap.id_apply]

/-- Smoothness of actual invariant fields gives differentiability of their chart expression. -/
theorem chartField_differentiable (v : Tangent) : DifferentiableAt ℝ (chartField v) 0 := by
  have h := (mdifferentiableAt_mulInvariantVectorField v (g := (1 : Carrier))).mdifferentiableWithinAt (s := Set.univ)
    |>.differentiableWithinAt_mpullbackWithin_vectorField
  simpa only [chartField, Set.preimage_univ, Set.univ_inter, modelWithCornersSelf_coe, Set.range_id,
    identity_chart_center, differentiableWithinAt_univ] using h

/-- The actual manifold inclusion carries left-invariant fields to left multiplication. -/
theorem inclusion_left_field (g : Carrier) (v : Tangent) :
    (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator) g)
      (mulInvariantVectorField v g) = (fun A : Operator => operator g * A) (differential v) := by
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

/-- The actual faithful inclusion expressed in the identity chart. -/
def inclusionChart (X : Model) : Operator :=
  operator ((extChartAt 𝓘(ℝ, Model) (1 : Carrier)).symm X)

@[simp] theorem inclusionChart_eq (X : Model) :
    inclusionChart X = operator (exponential X) := by
  change operator ((chart 1).symm X) = operator (exponential X)
  have h : (chart (1 : Carrier)).symm X = exponential X := by
    simpa only [one_mul] using chart_symm_apply (1 : Carrier) X
  exact congrArg operator h

theorem inclusionChart_contDiff : ContDiff ℝ ω inclusionChart := by
  simpa only [inclusionChart_eq] using exponential_contDiff

theorem inclusionChart_derivative : fderiv ℝ inclusionChart 0 = kernel.subtypeL := by
  have h : HasFDerivAt inclusionChart kernel.subtypeL 0 := by
    have he : inclusionChart = fun X : Model => NormedSpace.exp (X : Operator) :=
      funext fun X => (inclusionChart_eq X).trans (operator_exponential X)
    rw [he]
    simpa only [Submodule.coe_zero, ContinuousLinearMap.id_comp] using
      (hasFDerivAt_exp_zero (𝕂 := ℝ) (𝔸 := Operator)).comp
        (0 : Model) kernel.subtypeL.hasFDerivAt
  exact h.fderiv

/-- The chart pullback is transported by the derivative of the actual inclusion. -/
theorem inclusionChart_field (v : Tangent) {X : Model}
    (hX : X ∈ (extChartAt 𝓘(ℝ, Model) (1 : Carrier)).target) :
    fderiv ℝ inclusionChart X (chartField v X) =
      inclusionChart X * (differential v : Operator) := by
  let φ := extChartAt 𝓘(ℝ, Model) (1 : Carrier)
  have hs : MDifferentiableAt 𝓘(ℝ, Model) 𝓘(ℝ, Model) φ.symm X := by
    simpa only [modelWithCornersSelf_coe, Set.range_id, mdifferentiableWithinAt_univ]
      using (mdifferentiableWithinAt_extChartAt_symm hX)
  have hi : (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Model) φ.symm X).IsInvertible := by
    simpa only [modelWithCornersSelf_coe, Set.range_id, mfderivWithin_univ]
      using (isInvertible_mfderivWithin_extChartAt_symm hX)
  have hv : (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Model) φ.symm X) (chartField v X) =
      mulInvariantVectorField v (φ.symm X) := by
    have hh := (hi.inverse_apply_eq.mp
      (rfl : (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Model) φ.symm X).inverse
        (mulInvariantVectorField v (φ.symm X)) =
        (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Model) φ.symm X).inverse
        (mulInvariantVectorField v (φ.symm X)))).symm
    simpa only [chartField, modelWithCornersSelf_coe, Set.range_id, mfderivWithin_univ]
      using hh
  have hc := mfderiv_comp (I' := 𝓘(ℝ, Model)) X
    (operator_contMDiff.mdifferentiable (by simp : (ω : WithTop ℕ∞) ≠ 0) (φ.symm X)) hs
  rw [mfderiv_eq_fderiv] at hc
  change fderiv ℝ ((operator : Carrier → Operator) ∘ φ.symm) X (chartField v X) = _
  rw [hc, ContinuousLinearMap.comp_apply, hv]
  exact inclusion_left_field (φ.symm X) v

/-- The derivative of the faithful inclusion sends the canonical tangent bracket to a commutator. -/
theorem inclusion_bracket (v w : Tangent) :
    (differential ⁅v,w⁆ : Operator) =
      (differential v : Operator) * (differential w : Operator) -
        (differential w : Operator) * (differential v : Operator) := by
  have ht : ∀ᶠ X in 𝓝 (0 : Model),
      X ∈ (extChartAt 𝓘(ℝ, Model) (1 : Carrier)).target := by
    simpa only [identity_chart_center, modelWithCornersSelf_coe, Set.range_id,
      nhdsWithin_univ] using (extChartAt_target_mem_nhdsWithin (I := 𝓘(ℝ, Model)) (1 : Carrier))
  have he (u : Tangent) :
      (fun X => fderiv ℝ inclusionChart X (chartField u X)) =ᶠ[𝓝 (0 : Model)]
      (fun X => inclusionChart X * (differential u : Operator)) := by
    filter_upwards [ht] with X hX
    exact inclusionChart_field u hX
  have hp (u : Tangent) :
      fderiv ℝ (fun X => inclusionChart X * (differential u : Operator)) 0 =
        (ContinuousLinearMap.mul ℝ Operator).flip (differential u) ∘L kernel.subtypeL := by
    have h := inclusionChart_contDiff.differentiable (by simp : (ω : WithTop ℕ∞) ≠ 0) 0
    simpa only [inclusionChart_derivative] using (h.hasFDerivAt.mul_const
      (differential u : Operator)).fderiv
  have hb := VectorField.fderiv_apply_lieBracket
    inclusionChart_contDiff.contDiffAt (by simp : minSmoothness ℝ 2 ≤ (ω : WithTop ℕ∞))
    (chartField_differentiable w) (chartField_differentiable v)
  rw [inclusionChart_derivative, (he w).fderiv_eq, (he v).fderiv_eq, hp, hp,
    chartField_zero, chartField_zero] at hb
  change kernel.subtypeL ⁅v,w⁆ = _
  rw [canonical_bracket_coordinates]
  exact hb

assert_pure_kernel canonical_bracket_coordinates
assert_pure_kernel chartField_differentiable
assert_pure_kernel inclusion_left_field
assert_pure_kernel inclusion_bracket
#print axioms PhysProof.E8GeckCompactTangent.inclusion_bracket
#print axioms PhysProof.E8GeckCompactTangent.inclusion_left_field
end PhysProof.E8GeckCompactTangent
