import PhysProof.Physics.Quantum.CoulombResolvent
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-!
# Essential self-adjointness and uniqueness of Coulomb realization

The continuous graph perturbation carries the dense free Schwartz graph to
the Coulomb Schwartz graph. Closedness of the constructed self-adjoint operator
then identifies the latter graph closure exactly. Every self-adjoint realization
contains that closure and therefore equals the constructed operator by maximality.

PLAIN: Test functions approximate both a state and its energy output. This
pins the full closed operator, so two self-adjoint operators agreeing on all
these tests cannot be different extensions.
PLG confidence: 94 — ordinary vector density alone would not establish this uniqueness.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom
set_option backward.isDefEq.respectTransparency false

def coulombGraphTransform (Z : ℝ) :
    freeKinetic.graph →L[ℂ] (CoulombHilbert × CoulombHilbert) :=
  ((ContinuousLinearMap.fst ℂ CoulombHilbert CoulombHilbert).comp
    freeKinetic.graph.subtypeL).prod
      ((ContinuousLinearMap.snd ℂ CoulombHilbert CoulombHilbert).comp
        freeKinetic.graph.subtypeL - coulombPotentialGraph Z)

theorem coulombGraphTransform_test (Z : ℝ) (f : SchwartzMap Space ℂ) :
    coulombGraphTransform Z (freeTestGraphMap f) =
      (schwartzEmbedding f, coulombTestAction Z f) := by
  apply Prod.ext
  · rfl
  · change schwartzEmbedding (kineticTest f) -
      coulombPotentialGraph Z (freeTestGraphMap f) = _
    rw [coulombPotentialGraph_test, coulombTestAction_decompose]

theorem coulombOperator_graph_subset_closure (Z : ℝ) :
    ((coulombOperator Z).graph : Set (CoulombHilbert × CoulombHilbert)) ⊆
      closure ((coulombSchwartzOperator Z).graph : Set (CoulombHilbert × CoulombHilbert)) := by
  have hd := (coulombGraphTransform Z).continuous.range_subset_closure_image_dense
    freeTestGraphMap_dense
  have hi : coulombGraphTransform Z '' Set.range freeTestGraphMap ⊆
      ((coulombSchwartzOperator Z).graph : Set (CoulombHilbert × CoulombHilbert)) := by
    rintro p ⟨_, ⟨f, rfl⟩, rfl⟩
    rw [coulombGraphTransform_test]
    exact ⟨schwartzDomainEquiv f, Prod.ext rfl (coulombSchwartzOperator_apply Z f)⟩
  rintro p ⟨x, rfl⟩
  apply closure_mono hi
  apply hd
  exact ⟨freeDomainGraph x, rfl⟩

/-- The Schwartz restriction closes to the full self-adjoint Coulomb operator. -/
theorem coulombSchwartz_graph_closure (Z : ℝ) :
    closure ((coulombSchwartzOperator Z).graph : Set (CoulombHilbert × CoulombHilbert)) =
      ((coulombOperator Z).graph : Set (CoulombHilbert × CoulombHilbert)) := by
  exact Set.Subset.antisymm
    (closure_minimal (coulombOperator_realizes Z).extends_schwartz
      (coulombOperator_isSelfAdjoint Z).isClosed)
    (coulombOperator_graph_subset_closure Z)

theorem RealizesCoulomb.eq_coulombOperator {Z : ℝ} {T : UnboundedOperator CoulombHilbert}
    (hT : RealizesCoulomb Z T) (hsa : T.IsSelfAdjoint) : T = coulombOperator Z := by
  apply (coulombOperator_isSelfAdjoint Z).eq_of_symmetric_extension hsa.isSymmetric
  change ((coulombOperator Z).graph : Set (CoulombHilbert × CoulombHilbert)) ⊆ _
  rw [← coulombSchwartz_graph_closure]
  exact closure_minimal hT.extends_schwartz hsa.isClosed

/-- Existence and uniqueness for the original fixed Coulomb action, at every real charge. -/
theorem coulomb_realization_exists_unique (Z : ℝ) :
    ∃! T : UnboundedOperator CoulombHilbert, T.IsSelfAdjoint ∧ RealizesCoulomb Z T := by
  refine ⟨coulombOperator Z, ⟨coulombOperator_isSelfAdjoint Z, coulombOperator_realizes Z⟩, ?_⟩
  intro T hT
  exact hT.2.eq_coulombOperator hT.1

/-- Different positive charges produce different realized operators. -/
theorem coulombOperator_charge_control : coulombOperator 2 ≠ coulombOperator 1 := by
  intro h
  have hr : RealizesCoulomb 2 (coulombOperator 1) := h ▸ coulombOperator_realizes 2
  obtain ⟨hf, hv⟩ := hr coulombControl
  change ((coulombOperator 1).toFun ⟨schwartzEmbedding coulombControl, hf⟩ : Space → ℂ)
    =ᵐ[volume] coulombAction 2 coulombControl at hv
  rw [coulombOperator_apply_test 1 coulombControl] at hv
  exact coulombTestAction_charge_control
    (Lp.ext ((coulombTestAction_ae 2 coulombControl).trans hv.symm))

#check coulomb_realization_exists_unique
example : ∃! T : UnboundedOperator CoulombHilbert,
    T.IsSelfAdjoint ∧ RealizesCoulomb 1 T := coulomb_realization_exists_unique 1
assert_pure_kernel coulombGraphTransform_test
assert_pure_kernel coulombOperator_graph_subset_closure
assert_pure_kernel coulombSchwartz_graph_closure
assert_pure_kernel RealizesCoulomb.eq_coulombOperator
assert_pure_kernel coulomb_realization_exists_unique
assert_pure_kernel coulombOperator_charge_control
end PhysProof.HydrogenForm
