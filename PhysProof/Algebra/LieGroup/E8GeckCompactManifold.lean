import PhysProof.Algebra.LieGroup.E8GeckCompactSimple
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff
import Mathlib.Geometry.Manifold.Algebra.LieGroup

/-!
# A smooth manifold on the constructed compact E8 group

The charts below restrict the proved ambient complement slice to the actual
bracket-preserving group. Their inverse is the actual exponential of derivations.
The actual inclusion has injective derivative at the identity, with image exactly
the previously proved derivation kernel and tangent dimension 248.
The original opaque interfaces and placeholder Lie algebra remain unchanged.
No identification with a canonical tangent Lie bracket is asserted here.
-/

noncomputable section
namespace PhysProof.E8GeckCompactManifold
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactExponential
open E8GeckCompactLocalSlice E8GeckCompactGroupSimplicity
open scoped Topology Manifold ContDiff

abbrev Carrier := E8GeckCompactSimple.Carrier
abbrev Model : Type := kernel

local instance : _root_.Group Carrier := inferInstanceAs (_root_.Group IdentityAut)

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
    simpa only [one_smul] using!
      (hc.comp continuous_subtype_val)
  · change Continuous (fun X : Model => NormedSpace.exp ((-1 : ℝ) • (X : Operator)))
    exact hc.comp (continuous_const.fun_smul continuous_subtype_val)

/-- The ambient slice is real analytic, hence smooth. -/
theorem slice_contDiff : ContDiff ℝ ω slice := by
  have he : ContDiff ℝ ω (NormedSpace.exp : Operator → Operator) :=
    contDiff_iff_contDiffAt.mpr fun X => (NormedSpace.exp_analytic (𝕂 := ℝ) X).contDiffAt
  exact (he.comp projectKernel.contDiff).mul (contDiff_const.add projectComplement.contDiff)

/-- The earned inverse-function inverse is analytic near the identity. -/
theorem sliceInverse_contDiffAt : ContDiffAt ℝ ω sliceInverse (1 : Operator) := by
  have h := slice_contDiff.contDiffAt.to_localInverse
    slice_strict_derivative.hasFDerivAt (by simp : (ω : WithTop ℕ∞) ≠ 0)
  simpa only [slice_zero] using! h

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

/-- The chart model is continuously linearly equivalent to the actual compact algebra. -/
def modelEquiv : Model ≃L[ℝ] Space :=
  (({
    toFun := kernelDerivation
    invFun D := ⟨continuousOperator D, continuousOperator_mem_kernel D⟩
    left_inv X := by apply Subtype.ext; rfl
    right_inv D := by ext x; rfl
    map_add' X Y := by ext x; rfl
    map_smul' c X := by ext x; rfl
  } : Model ≃ₗ[ℝ] Derivation).trans innerEquiv.symm.toLinearEquiv).toContinuousLinearEquiv

theorem model_dimension : Module.finrank ℝ Model = 248 :=
  modelEquiv.toLinearEquiv.finrank_eq.trans space_dimension

/-- Left translation moves the earned identity chart to every actual group element. -/
def chart (g : Carrier) : OpenPartialHomeomorph Carrier Model :=
  (Homeomorph.mulLeft g⁻¹).toOpenPartialHomeomorph.trans identityChart

@[simp] theorem chart_apply (g h : Carrier) :
    chart g h = localGenerator (operator (g⁻¹ * h)) := rfl

@[simp] theorem chart_symm_apply (g : Carrier) (X : Model) :
    (chart g).symm X = g * exponential X := by
  change g⁻¹⁻¹ * exponential X = _
  exact congrArg (fun z : Carrier => z * exponential X)
    (inv_inv (g : IdentityAut))

@[simp] theorem chart_center (g : Carrier) : chart g g = 0 := by simp

theorem mem_chart_source (g : Carrier) : g ∈ (chart g).source := by
  change g ∈ Set.univ ∧ g⁻¹ * g ∈ identityChart.source
  exact ⟨Set.mem_univ _, by simpa using one_mem_identityChart_source⟩

theorem chart_source_iff (g h : Carrier) :
    h ∈ (chart g).source ↔ operator (g⁻¹ * h) ∈ neighborhood := by
  change (h ∈ Set.univ ∧ operator (g⁻¹ * h) ∈ neighborhood) ↔ _
  simp only [Set.mem_univ, true_and]

/-- The atlas uses the existing topology on the actual identity component. -/
instance chartedSpace : @ChartedSpace Model
    (inferInstance : NormedAddCommGroup Model).toUniformSpace.toTopologicalSpace Carrier _ where
  atlas := Set.range chart
  chartAt := chart
  mem_chart_source := mem_chart_source
  chart_mem_atlas g := ⟨g,rfl⟩

/-- The ambient operator of the inverse chart is analytic in all model directions. -/
theorem exponential_contDiff : ContDiff ℝ ω (fun X : Model => operator (exponential X)) := by
  have he : ContDiff ℝ ω (NormedSpace.exp : Operator → Operator) :=
    contDiff_iff_contDiffAt.mpr fun X => (NormedSpace.exp_analytic (𝕂 := ℝ) X).contDiffAt
  simpa only [operator_exponential] using! he.comp kernel.subtypeL.contDiff

theorem coordinate_contDiffAt {A : Operator} (hA : A ∈ neighborhood) :
    ContDiffAt ℝ ω localGenerator A :=
  kernelProjection.contDiff.contDiffAt.comp A (neighborhood_spec.2.2 _ hA).2.1

/-- Each actual chart transition is analytic on its actual overlap. -/
theorem transition_contDiffOn (g h : Carrier) :
    ContDiffOn ℝ ω ((chart g).symm.trans (chart h))
      ((chart g).symm.trans (chart h)).source := by
  intro X hX
  have hm : operator (h⁻¹ * (g * exponential X)) ∈ neighborhood :=
    (chart_source_iff _ _).mp hX.2
  have hf : ContDiff ℝ ω (fun X : Model =>
      operator (h⁻¹ * g) * operator (exponential X)) :=
    contDiff_const.mul exponential_contDiff
  have hc := (coordinate_contDiffAt (by simpa only [map_mul, mul_assoc] using hm)).comp X
    hf.contDiffAt
  convert! hc.contDiffWithinAt using 1

/-- The constructed group is an analytic manifold in the actual exponential charts. -/
instance analyticManifold :
    @IsManifold ℝ _ Model _ _ Model _ 𝓘(ℝ, Model) ω Carrier _ chartedSpace := by
  letI : ChartedSpace Model Carrier := chartedSpace
  apply @isManifold_of_contDiffOn ℝ _ Model _ _ Model _ 𝓘(ℝ, Model) ω Carrier _ chartedSpace
  rintro _ _ ⟨g,rfl⟩ ⟨h,rfl⟩
  simpa only [mfld_simps] using transition_contDiffOn g h

-- Use the norm-induced presentation of the subtype topology in every model API.
local instance : TopologicalSpace Model :=
  (inferInstance : NormedAddCommGroup Model).toUniformSpace.toTopologicalSpace

/-- This is a tautology of construction: `chartedSpace` selects `chart g`.
The substantive inverse and overlap properties were proved above. -/
@[simp] theorem chartAt_eq (g : Carrier) : chartAt Model g = chart g := rfl

@[simp] theorem extChart_apply (g h : Carrier) :
    extChartAt 𝓘(ℝ, Model) g h = chart g h := rfl

@[simp] theorem extChart_symm_apply (g : Carrier) (X : Model) :
    (extChartAt 𝓘(ℝ, Model) g).symm X = g * exponential X := chart_symm_apply g X

/-- Smoothness of multiplication is checked in the actual translated exponential charts. -/
theorem multiplication_contMDiff :
    ContMDiff (𝓘(ℝ, Model).prod 𝓘(ℝ, Model)) 𝓘(ℝ, Model) ω
      (fun p : Carrier × Carrier => p.1 * p.2) := by
  intro p
  rcases p with ⟨a,b⟩
  apply contMDiffAt_iff.mpr
  refine ⟨continuous_mul.continuousAt, ?_⟩
  have hf : ContDiff ℝ ω (fun p : Model × Model =>
      operator ((a*b)⁻¹) * ((operator a * operator (exponential p.1)) *
        (operator b * operator (exponential p.2)))) :=
    contDiff_const.mul ((contDiff_const.mul (exponential_contDiff.comp contDiff_fst)).mul
      (contDiff_const.mul (exponential_contDiff.comp contDiff_snd)))
  have h0 : operator ((a*b)⁻¹) * ((operator a * operator (exponential (0 : Model))) *
      (operator b * operator (exponential (0 : Model)))) ∈ neighborhood := by
    simpa only [exponential_zero, map_one, mul_one, ← map_mul, inv_mul_cancel] using
      neighborhood_spec.2.1
  have h := (coordinate_contDiffAt h0).comp (0,0) hf.contDiffAt
  convert! h.contDiffWithinAt using 1
  simp only [mfld_simps, chartAt_eq]
  exact Prod.ext (chart_center a) (chart_center b)

@[simp] theorem operator_exponential_inv (X : Model) :
    operator (exponential X)⁻¹ = NormedSpace.exp (-(X : Operator)) := by
  change NormedSpace.exp ((-1 : ℝ) • (X : Operator)) = _
  rw [neg_one_smul]

/-- Inversion is analytic because the inverse of the actual exponential is exp(-X). -/
theorem inversion_contMDiff :
    ContMDiff 𝓘(ℝ, Model) 𝓘(ℝ, Model) ω (fun g : Carrier => g⁻¹) := by
  intro a
  apply contMDiffAt_iff.mpr
  refine ⟨continuous_inv.continuousAt, ?_⟩
  have he : ContDiff ℝ ω (fun X : Model => operator (exponential X)⁻¹) := by
    have hx := exponential_contDiff.comp contDiff_neg
    simpa only [operator_exponential_inv, operator_exponential, Submodule.coe_neg] using! hx
  have hf : ContDiff ℝ ω (fun X : Model =>
      operator a * (operator (exponential X)⁻¹ * operator a⁻¹)) :=
    contDiff_const.mul (he.mul contDiff_const)
  have h0 : operator a * (operator (exponential (0 : Model))⁻¹ * operator a⁻¹)
      ∈ neighborhood := by
    rw [operator_exponential_inv]
    simp only [Submodule.coe_zero, neg_zero, NormedSpace.exp_zero, one_mul,
      ← map_mul, mul_inv_cancel, map_one]
    exact neighborhood_spec.2.1
  have h := (coordinate_contDiffAt h0).comp 0 hf.contDiffAt
  convert! h.contDiffWithinAt using 1
  simp only [mfld_simps, chartAt_eq]
  exact chart_center a

/-- The existing concrete group operations make the actual carrier an analytic Lie group. -/
instance analyticLieGroup : LieGroup 𝓘(ℝ, Model) ω Carrier where
  contMDiff_mul := multiplication_contMDiff
  contMDiff_inv := inversion_contMDiff

/-- In particular, this is a genuine smooth Lie group on the original constructed topology. -/
instance smoothLieGroup : LieGroup 𝓘(ℝ, Model) ∞ Carrier := inferInstance

/-- The faithful operator inclusion is analytic for the constructed manifold. -/
theorem operator_contMDiff :
    ContMDiff 𝓘(ℝ, Model) 𝓘(ℝ, Operator) ω (operator : Carrier → Operator) := by
  intro g
  apply contMDiffAt_iff.mpr
  refine ⟨continuous_operator.continuousAt, ?_⟩
  have h : ContDiff ℝ ω (fun X : Model => operator g * operator (exponential X)) :=
    contDiff_const.mul exponential_contDiff
  convert! h.contDiffAt.contDiffWithinAt using 1

/-- The derivative has the actual source and target tangent models. -/
def inclusionTangent : TangentSpace 𝓘(ℝ, Model) (1 : Carrier) →L[ℝ]
    TangentSpace 𝓘(ℝ, Operator) (operator (1 : Carrier)) := kernel.subtypeL

/-- Differentiating the actual inclusion at the identity gives the derivation inclusion. -/
theorem inclusion_hasMFDerivAt :
    HasMFDerivAt 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator)
      1 inclusionTangent := by
  have hd : HasFDerivAt (fun X : Model => operator (exponential X)) kernel.subtypeL 0 := by
    simpa only [operator_exponential, Submodule.coe_zero, ContinuousLinearMap.id_comp] using!
      (hasFDerivAt_exp_zero (𝕂 := ℝ) (𝔸 := Operator)).comp
        (0 : Model) kernel.subtypeL.hasFDerivAt
  refine ⟨continuous_operator.continuousAt, ?_⟩
  simp only [writtenInExtChartAt, mfld_simps, chartAt_eq]
  change HasFDerivWithinAt (fun X : Model => operator ((chart 1).symm X))
    kernel.subtypeL Set.univ (chart 1 1)
  rw [chart_center]
  convert! hd.hasFDerivWithinAt (s := Set.univ) using 1

theorem inclusion_mfderiv :
    mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator) 1 =
      inclusionTangent := inclusion_hasMFDerivAt.mfderiv

/-- The actual tangent image is exactly the proved derivation kernel. -/
theorem inclusion_derivative_range :
    LinearMap.range
      (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator) 1).toLinearMap =
      kernel := by
  rw [inclusion_mfderiv]
  exact kernel.range_subtype

/-- Faithfulness of the subtype inclusion makes the actual derivative injective. -/
theorem inclusion_derivative_injective : Function.Injective
    (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator) 1) := by
  rw [inclusion_mfderiv]
  exact Subtype.val_injective

/-- The genuine manifold tangent model has dimension 248. -/
theorem tangent_dimension :
    Module.finrank ℝ (TangentSpace 𝓘(ℝ, Model) (1 : Carrier)) = 248 := model_dimension

/-- The model equivalence identifies its faithful operator with the actual adjoint action. -/
theorem model_adjoint (X : Model) : adjointOperator (modelEquiv X) = (X : Operator) := by
  rw [← continuousOperator_inner]
  change continuousOperator (innerEquiv (innerEquiv.symm (kernelDerivation X))) = _
  rw [innerEquiv.apply_symm_apply]
  rfl

/-- The computed manifold derivative recovers each actual infinitesimal adjoint operator. -/
theorem tangent_adjoint (x : Space) :
    inclusionTangent (modelEquiv.symm x) = adjointOperator x := by
  simpa only [modelEquiv.apply_symm_apply] using! (model_adjoint (modelEquiv.symm x)).symm

/-- A concrete tangent direction acts nontrivially on a concrete compact-algebra vector. -/
theorem nonzero_tangent_control :
    (fun A : Operator => A cartanVector)
      (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator) 1
        (modelEquiv.symm skewVector)) ≠ 0 := by
  rw [inclusion_mfderiv, tangent_adjoint]
  exact bracket_control

/-- The ambient identity operator is excluded from the actual manifold tangent image. -/
theorem identity_excluded_control :
    (1 : Operator) ∉ LinearMap.range
      (mfderiv 𝓘(ℝ, Model) 𝓘(ℝ, Operator) (operator : Carrier → Operator) 1).toLinearMap := by
  rw [inclusion_derivative_range]
  exact identity_not_kernel_control

/-- The restricted chart really inverts the actual exponential on its open target. -/
theorem exponential_coordinate_control (X : Model) (hX : X ∈ identityChart.target) :
    identityChart (exponential X) = X := identityChart.right_inv hX

#check identityChart
#check analyticLieGroup
#check inclusion_hasMFDerivAt
#check inclusion_derivative_range
#check tangent_dimension

assert_pure_kernel Carrier
assert_pure_kernel Model
assert_pure_kernel exponential
assert_pure_kernel operator_exponential
assert_pure_kernel exponential_zero
assert_pure_kernel continuous_exponential
assert_pure_kernel slice_contDiff
assert_pure_kernel sliceInverse_contDiffAt
assert_pure_kernel neighborhood_exists
assert_pure_kernel neighborhood
assert_pure_kernel neighborhood_spec
assert_pure_kernel coordinate_coe
assert_pure_kernel identityChart
assert_pure_kernel identityChart_one
assert_pure_kernel one_mem_identityChart_source
assert_pure_kernel zero_mem_identityChart_target
assert_pure_kernel modelEquiv
assert_pure_kernel model_dimension
assert_pure_kernel chart
assert_pure_kernel chart_apply
assert_pure_kernel chart_symm_apply
assert_pure_kernel chart_center
assert_pure_kernel mem_chart_source
assert_pure_kernel chart_source_iff
assert_pure_kernel chartedSpace
assert_pure_kernel exponential_contDiff
assert_pure_kernel coordinate_contDiffAt
assert_pure_kernel transition_contDiffOn
assert_pure_kernel analyticManifold
assert_pure_kernel chartAt_eq
assert_pure_kernel extChart_apply
assert_pure_kernel extChart_symm_apply
assert_pure_kernel multiplication_contMDiff
assert_pure_kernel operator_exponential_inv
assert_pure_kernel inversion_contMDiff
assert_pure_kernel analyticLieGroup
assert_pure_kernel smoothLieGroup
assert_pure_kernel operator_contMDiff
assert_pure_kernel inclusionTangent
assert_pure_kernel inclusion_hasMFDerivAt
assert_pure_kernel inclusion_mfderiv
assert_pure_kernel inclusion_derivative_range
assert_pure_kernel inclusion_derivative_injective
assert_pure_kernel tangent_dimension
assert_pure_kernel model_adjoint
assert_pure_kernel tangent_adjoint
assert_pure_kernel nonzero_tangent_control
assert_pure_kernel identity_excluded_control
assert_pure_kernel exponential_coordinate_control

#print axioms identityChart
#print axioms sliceInverse_contDiffAt
#print axioms analyticManifold
#print axioms analyticLieGroup
#print axioms operator_contMDiff
#print axioms inclusion_hasMFDerivAt
#print axioms inclusion_derivative_range
#print axioms tangent_dimension
#print axioms nonzero_tangent_control
#print axioms identity_excluded_control

end PhysProof.E8GeckCompactManifold

-- Downstream synthesis uses only the exported instances.
open scoped Manifold ContDiff in
#synth LieGroup 𝓘(ℝ, PhysProof.E8GeckCompactManifold.Model) ∞
  PhysProof.E8GeckCompactManifold.Carrier
