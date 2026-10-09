import PhysProof.Physics.Quantum.FreeKineticCore
import PhysProof.Physics.Quantum.CoulombRelativeBound

/-!
# Extending the Coulomb potential to the full kinetic graph

The proved Schwartz core makes the test graph dense in the maximal free
kinetic graph. The relative estimate bounds the test potential by the graph
norm, so it extends uniquely as a continuous linear map on that graph.
Density also preserves every epsilon version of the original relative bound.

PLAIN: Approximating a state together with its kinetic output controls the
potential output too. The control makes its limit independent of which
Schwartz approximations were chosen.
PLG confidence: 92 — this constructs a graph-continuous potential action, not yet dynamics.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom LineDeriv
open scoped LineDeriv InnerProductSpace
set_option backward.isDefEq.respectTransparency false

/-- The differential kinetic action as a linear map on Schwartz functions. -/
def kineticTestLinear : SchwartzMap Space ℂ →ₗ[ℂ] SchwartzMap Space ℂ where
  toFun := kineticTest
  map_add' f g := by
    simp only [kineticTest, lineDerivOp_add, Finset.sum_add_distrib, smul_add]
  map_smul' c f := by
    simp only [RingHom.id_apply, kineticTest, lineDerivOp_smul, ← Finset.smul_sum]
    exact smul_comm _ _ _

/-- Embed each Schwartz function as its full free kinetic graph point. -/
def freeTestGraphMap : SchwartzMap Space ℂ →ₗ[ℂ] freeKinetic.graph :=
  (schwartzEmbedding.prod (schwartzEmbedding.comp kineticTestLinear)).codRestrict
    freeKinetic.graph (fun f =>
      ⟨⟨schwartzEmbedding f, schwartz_mem_freeKinetic_domain f⟩,
        Prod.ext rfl (freeKinetic_apply_schwartz f)⟩)

/-- The core theorem gives density in the graph's inherited norm topology. -/
theorem freeTestGraphMap_dense : DenseRange freeTestGraphMap := by
  change Dense (Set.range (freeTestGraphMap : SchwartzMap Space ℂ → freeKinetic.graph))
  apply Topology.IsInducing.subtypeVal.dense_iff.mpr
  intro x
  have he : (Subtype.val : freeKinetic.graph → CoulombHilbert × CoulombHilbert) ''
      Set.range freeTestGraphMap = freeKineticTestGraph := by
    rw [← Set.range_comp]
    rfl
  have hx : (x : CoulombHilbert × CoulombHilbert) ∈ closure freeKineticTestGraph := by
    rw [freeKineticTestGraph_closure]
    exact x.property
  exact (congrArg (fun s : Set (CoulombHilbert × CoulombHilbert) =>
    (x : CoulombHilbert × CoulombHilbert) ∈ closure s) he).mpr hx

/-- The already constructed potential action as a linear map on tests. -/
def potentialTestLinear (Z : ℝ) : SchwartzMap Space ℂ →ₗ[ℂ] CoulombHilbert :=
  schwartzEmbedding.comp kineticTestLinear - coulombTestAction Z

theorem potentialTestLinear_apply (Z : ℝ) (f : SchwartzMap Space ℂ) :
    potentialTestLinear Z f = potentialTest Z f := by
  change schwartzEmbedding (kineticTest f) - coulombTestAction Z f = _
  rw [coulombTestAction_decompose]
  abel

/-- A fixed graph-norm bound permits continuous extension. -/
theorem potentialTest_graph_bound (Z : ℝ) (f : SchwartzMap Space ℂ) :
    ‖potentialTestLinear Z f‖ ≤ (1 + 2 * Z ^ 2) * ‖freeTestGraphMap f‖ := by
  rw [potentialTestLinear_apply]
  have hb := potentialTest_relative_bound Z f 1 (by norm_num)
  simp only [one_mul, div_one] at hb
  have hx := norm_fst_le (schwartzEmbedding f, schwartzEmbedding (kineticTest f))
  have hy := norm_snd_le (schwartzEmbedding f, schwartzEmbedding (kineticTest f))
  change ‖potentialTest Z f‖ ≤ (1 + 2 * Z ^ 2) *
    ‖(schwartzEmbedding f, schwartzEmbedding (kineticTest f))‖
  nlinarith [mul_le_mul_of_nonneg_left hx (show 0 ≤ 2 * Z ^ 2 by positivity)]

/-- The continuous extension of the concrete potential to the full kinetic graph. -/
def coulombPotentialGraph (Z : ℝ) : freeKinetic.graph →L[ℂ] CoulombHilbert :=
  (potentialTestLinear Z).extendOfNorm freeTestGraphMap

theorem coulombPotentialGraph_test (Z : ℝ) (f : SchwartzMap Space ℂ) :
    coulombPotentialGraph Z (freeTestGraphMap f) = potentialTest Z f := by
  exact (LinearMap.extendOfNorm_eq freeTestGraphMap_dense
    ⟨1 + 2 * Z ^ 2, potentialTest_graph_bound Z⟩ f).trans (potentialTestLinear_apply Z f)

/-- Every original epsilon estimate holds on the full kinetic graph. -/
theorem coulombPotentialGraph_relative_bound (Z : ℝ) (ε : ℝ) (hε : 0 < ε)
    (x : freeKinetic.graph) :
    ‖coulombPotentialGraph Z x‖ ≤ ε * ‖x.val.2‖ + (2 * Z ^ 2 / ε) * ‖x.val.1‖ := by
  refine isClosed_property (p := fun q : freeKinetic.graph =>
    ‖coulombPotentialGraph Z q‖ ≤ ε * ‖q.val.2‖ + (2 * Z ^ 2 / ε) * ‖q.val.1‖)
    freeTestGraphMap_dense ?_ ?_ x
  · exact isClosed_le (by fun_prop) (by fun_prop)
  · intro f
    rw [coulombPotentialGraph_test]
    exact potentialTest_relative_bound Z f ε hε

/-- Symmetry of the potential extends continuously in both graph arguments. -/
theorem coulombPotentialGraph_symmetric (Z : ℝ) (x y : freeKinetic.graph) :
    ⟪coulombPotentialGraph Z x, y.val.1⟫_ℂ =
      ⟪x.val.1, coulombPotentialGraph Z y⟫_ℂ := by
  refine isClosed_property2 (p := fun q r : freeKinetic.graph =>
    ⟪coulombPotentialGraph Z q, r.val.1⟫_ℂ =
      ⟪q.val.1, coulombPotentialGraph Z r⟫_ℂ) freeTestGraphMap_dense ?_ ?_ x y
  · exact isClosed_eq (by fun_prop) (by fun_prop)
  · intro f g
    simp only [coulombPotentialGraph_test]
    exact potentialTest_symmetric Z f g

/-- The free domain mapped linearly into its graph. -/
def freeDomainGraph : freeKinetic.domain →ₗ[ℂ] freeKinetic.graph :=
  (freeKinetic.domain.subtype.prod freeKinetic.toFun).codRestrict freeKinetic.graph
    (fun x => ⟨x, rfl⟩)

theorem freeDomainGraph_test (f : SchwartzMap Space ℂ) :
    freeDomainGraph ⟨schwartzEmbedding f, schwartz_mem_freeKinetic_domain f⟩ =
      freeTestGraphMap f := by
  apply Subtype.ext
  exact Prod.ext rfl (freeKinetic_apply_schwartz f)

/-- The Coulomb perturbation defined on the maximal free kinetic domain. -/
def coulombOperator (Z : ℝ) : UnboundedOperator CoulombHilbert where
  domain := freeKinetic.domain
  domain_dense := freeKinetic.domain_dense
  toFun := freeKinetic.toFun - (coulombPotentialGraph Z).toLinearMap.comp freeDomainGraph

/-- The extended operator has the exact pre-existing test action. -/
theorem coulombOperator_apply_test (Z : ℝ) (f : SchwartzMap Space ℂ) :
    (coulombOperator Z).toFun
      ⟨schwartzEmbedding f, schwartz_mem_freeKinetic_domain f⟩ = coulombTestAction Z f := by
  change freeKinetic.toFun ⟨schwartzEmbedding f, schwartz_mem_freeKinetic_domain f⟩ -
    coulombPotentialGraph Z
      (freeDomainGraph ⟨schwartzEmbedding f, schwartz_mem_freeKinetic_domain f⟩) = _
  rw [freeKinetic_apply_schwartz, freeDomainGraph_test, coulombPotentialGraph_test,
    coulombTestAction_decompose]

theorem coulombOperator_realizes (Z : ℝ) : RealizesCoulomb Z (coulombOperator Z) := by
  intro f
  refine ⟨schwartz_mem_freeKinetic_domain f, ?_⟩
  change ((coulombOperator Z).toFun
    ⟨schwartzEmbedding f, schwartz_mem_freeKinetic_domain f⟩ : Space → ℂ) =ᵐ[volume] _
  rw [coulombOperator_apply_test]
  exact coulombTestAction_ae Z f

/-- Symmetry now holds on the full maximal kinetic domain. -/
theorem coulombOperator_isSymmetric (Z : ℝ) : (coulombOperator Z).IsSymmetric := by
  intro x y
  have hfree := freeKinetic_isSelfAdjoint.isSymmetric
    (x : freeKinetic.domain) (y : freeKinetic.domain)
  have hpot := coulombPotentialGraph_symmetric Z (freeDomainGraph x) (freeDomainGraph y)
  change ⟪coulombPotentialGraph Z (freeDomainGraph x), (y : CoulombHilbert)⟫_ℂ =
    ⟪(x : CoulombHilbert), coulombPotentialGraph Z (freeDomainGraph y)⟫_ℂ at hpot
  change ⟪freeKinetic.toFun x - coulombPotentialGraph Z (freeDomainGraph x),
    (y : CoulombHilbert)⟫_ℂ = ⟪(x : CoulombHilbert),
      freeKinetic.toFun y - coulombPotentialGraph Z (freeDomainGraph y)⟫_ℂ
  simpa only [inner_sub_left, inner_sub_right] using
    congrArg₂ (fun a b : ℂ => a - b) hfree hpot

#check coulombPotentialGraph_relative_bound
#check coulombPotentialGraph_symmetric
#check coulombOperator
example : (coulombOperator 1).IsSymmetric := coulombOperator_isSymmetric 1
assert_pure_kernel freeTestGraphMap_dense
assert_pure_kernel potentialTestLinear_apply
assert_pure_kernel potentialTest_graph_bound
assert_pure_kernel coulombPotentialGraph_test
assert_pure_kernel coulombPotentialGraph_relative_bound
assert_pure_kernel coulombPotentialGraph_symmetric
assert_pure_kernel freeDomainGraph_test
assert_pure_kernel coulombOperator_apply_test
assert_pure_kernel coulombOperator_realizes
assert_pure_kernel coulombOperator_isSymmetric
end PhysProof.HydrogenForm
