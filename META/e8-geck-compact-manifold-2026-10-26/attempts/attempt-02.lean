import PhysProof.Algebra.LieGroup.E8GeckCompactSimple
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff
import Mathlib.Geometry.Manifold.Algebra.LieGroup

/-!
# A smooth manifold on the constructed compact E8 group

The charts below restrict the proved ambient complement slice to the actual
bracket-preserving group. Their inverse is the actual exponential of derivations.
The original opaque interfaces and placeholder Lie algebra remain unchanged.
-/

noncomputable section
namespace PhysProof.E8GeckCompactManifold
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactExponential
open E8GeckCompactLocalSlice E8GeckCompactGroupSimplicity
open scoped Topology Manifold ContDiff

abbrev Carrier := E8GeckCompactSimple.Carrier
abbrev Model := kernel

local instance : NormedAlgebra ℚ Operator := NormedAlgebra.restrictScalars ℚ ℝ _

/-- The actual exponential of a derivation, in the actual identity component. -/
def exponential (X : Model) : Carrier :=
  ⟨expAut (kernelDerivation X) 1, expAut_mem_identityComponent _ _⟩

@[simp] theorem operator_exponential (X : Model) :
    operator (exponential X) = NormedSpace.exp (X : Operator) := by
  change NormedSpace.exp (1 • (X : Operator)) = NormedSpace.exp (X : Operator)
  rw [one_smul]

@[simp] theorem exponential_zero : exponential 0 = 1 := by
  apply operator_injective
  simp

/-- Exponentiation varies continuously in every actual infinitesimal direction. -/
theorem continuous_exponential : Continuous exponential := by
  have hc : Continuous (NormedSpace.exp : Operator → Operator) :=
    continuous_iff_continuousAt.mpr fun X => (NormedSpace.exp_analytic (𝕂 := ℝ) X).continuousAt
  apply Continuous.subtype_mk
  apply Continuous.subtype_mk
  apply Units.continuous_iff.mpr
  constructor
  · change Continuous (fun X : Model => NormedSpace.exp (1 • (X : Operator)))
    simpa only [one_smul] using
      (hc.comp continuous_subtype_val)
  · change Continuous (fun X : Model => NormedSpace.exp ((-1 : ℝ) • (X : Operator)))
    exact hc.comp (continuous_const.smul continuous_subtype_val)

/-- The ambient slice is real analytic, hence smooth. -/
theorem slice_contDiff : ContDiff ℝ ω slice := by
  have he : ContDiff ℝ ω (NormedSpace.exp : Operator → Operator) :=
    contDiff_iff_contDiffAt.mpr fun X => (NormedSpace.exp_analytic (𝕂 := ℝ) X).contDiffAt
  exact (he.comp projectKernel.contDiff).mul (contDiff_const.add projectComplement.contDiff)

/-- The earned inverse-function inverse is analytic near the identity. -/
theorem sliceInverse_contDiffAt : ContDiffAt ℝ ω sliceInverse (1 : Operator) := by
  have h := slice_contDiff.contDiffAt.to_localInverse
    slice_strict_derivative.hasFDerivAt (by simp : (ω : WithTop ℕ∞) ≠ 0)
  simpa only [slice_zero] using h

/-- Restrict to one open neighborhood where the inverse is smooth and the
actual bracket-preserving equation kills the complementary coordinate. -/
theorem neighborhood_exists : ∃ V : Set Operator, IsOpen V ∧ (1 : Operator) ∈ V ∧
    ∀ A ∈ V, A ∈ sliceChart.target ∧ ContDiffAt ℝ ω sliceInverse A ∧
      ((∀ x y, A ⁅x, y⁆ = ⁅A x, A y⁆) → projectComplement (sliceInverse A) = 0) := by
  have ht : ∀ᶠ A in 𝓝 (1 : Operator), A ∈ sliceChart.target :=
    sliceChart.open_target.mem_nhds one_mem_sliceChart_target
  have hs := sliceInverse_contDiffAt.eventually (by simp : (ω : WithTop ℕ∞) ≠ ∞)
  have hh : ∀ᶠ A in 𝓝 (1 : Operator), A ∈ sliceChart.target ∧
      ContDiffAt ℝ ω sliceInverse A ∧
      ((∀ x y, A ⁅x, y⁆ = ⁅A x, A y⁆) → projectComplement (sliceInverse A) = 0) := by
    filter_upwards [ht, hs, local_complement_vanishes] with A hA hS hQ
    exact ⟨hA,hS,hQ⟩
  obtain ⟨V,hV,hVo,hV1⟩ := mem_nhds_iff.mp hh
  exact ⟨V,hVo,hV1,hV⟩

/-- A fixed open ambient neighborhood satisfying the proved inverse estimates. -/
def neighborhood : Set Operator := Classical.choose neighborhood_exists

theorem neighborhood_spec : IsOpen neighborhood ∧ (1 : Operator) ∈ neighborhood ∧
    ∀ A ∈ neighborhood, A ∈ sliceChart.target ∧ ContDiffAt ℝ ω sliceInverse A ∧
      ((∀ x y, A ⁅x, y⁆ = ⁅A x, A y⁆) → projectComplement (sliceInverse A) = 0) :=
  Classical.choose_spec neighborhood_exists

/-- The inverse coordinate of an actual automorphism has no discarded component. -/
theorem coordinate_coe (g : Carrier) (hg : operator g ∈ neighborhood) :
    (localGenerator (operator g) : Operator) = sliceInverse (operator g) := by
  have hQ := (neighborhood_spec.2.2 _ hg).2.2 (operator_lie g)
  simpa only [localGenerator, kernelProjection_coe, hQ, add_zero] using
    projection_sum (sliceInverse (operator g))

/-- The identity chart is a genuine open partial homeomorphism of the actual group. -/
def identityChart : OpenPartialHomeomorph Carrier Model where
  toFun g := localGenerator (operator g)
  invFun := exponential
  source := operator ⁻¹' neighborhood
  target := {X | (X : Operator) ∈ sliceChart.source ∧
    operator (exponential X) ∈ neighborhood}
  map_source' g hg := by
    have h := neighborhood_spec.2.2 _ hg
    have hi : sliceInverse (operator g) ∈ sliceChart.source := sliceChart.map_target h.1
    refine ⟨?_, ?_⟩
    · simpa only [coordinate_coe g hg] using hi
    · have hr : slice (sliceInverse (operator g)) = operator g := sliceChart.right_inv h.1
      have hP : projectKernel (sliceInverse (operator g)) = sliceInverse (operator g) :=
        coordinate_coe g hg
      have he : NormedSpace.exp (sliceInverse (operator g)) = operator g := by
        simpa only [slice, h.2.2 (operator_lie g), hP, add_zero, mul_one] using hr
      rw [operator_exponential, coordinate_coe g hg, he]
      exact hg
  map_target' X hX := hX.2
  left_inv' g hg := by
    apply operator_injective
    have h := neighborhood_spec.2.2 _ hg
    have hr : slice (sliceInverse (operator g)) = operator g := sliceChart.right_inv h.1
    rw [operator_exponential, coordinate_coe g hg]
    have hP : projectKernel (sliceInverse (operator g)) = sliceInverse (operator g) :=
      coordinate_coe g hg
    simpa only [slice, h.2.2 (operator_lie g), hP, add_zero, mul_one] using hr
  right_inv' X hX := by
    have hi : sliceInverse (slice (X : Operator)) = X := sliceChart.left_inv hX.1
    change kernelProjection (sliceInverse (operator (exponential X))) = X
    have he : operator (exponential X) = slice (X : Operator) := by
      rw [slice_kernel]
      rfl
    rw [he, hi, kernelProjection_left]
  open_source := neighborhood_spec.1.preimage continuous_operator
  open_target := (sliceChart.open_source.preimage continuous_subtype_val).inter
    (neighborhood_spec.1.preimage (continuous_operator.comp continuous_exponential))
  continuousOn_toFun := by
    intro g hg
    exact (kernelProjection.continuous.continuousAt.comp
      ((neighborhood_spec.2.2 _ hg).2.1.continuousAt.comp
        continuous_operator.continuousAt)).continuousWithinAt
  continuousOn_invFun := continuous_exponential.continuousOn

@[simp] theorem identityChart_one : identityChart 1 = 0 := by
  change localGenerator (operator 1) = 0
  simp

theorem one_mem_identityChart_source : (1 : Carrier) ∈ identityChart.source := by
  exact neighborhood_spec.2.1

theorem zero_mem_identityChart_target : (0 : Model) ∈ identityChart.target := by
  simpa only [identityChart_one] using identityChart.map_source one_mem_identityChart_source

#check identityChart
assert_pure_kernel identityChart
assert_pure_kernel sliceInverse_contDiffAt
#print axioms identityChart

end PhysProof.E8GeckCompactManifold
