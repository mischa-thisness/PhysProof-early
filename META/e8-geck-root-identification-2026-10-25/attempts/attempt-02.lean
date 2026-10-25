import PhysProof.Algebra.LieGroup.E8GeckKillingForm
import Mathlib.Algebra.DirectSum.Module
import Mathlib.LinearAlgebra.Dimension.Constructions

/-!
# The actual split E8 root system and dimension

The real Cartan action is self-adjoint for the earned weighted inner product.
Its real eigenspaces span, so the Cartan splits over the real field. The actual
root system is identified with the constructed 240-root E8 system by their
proved Cartan matrices. No algebraic closure or dimension is assumed.
-/

noncomputable section
namespace PhysProof.E8GeckRootIdentification
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckContravariantForm
open E8GeckRealStructure LieModule LieAlgebra
open scoped DirectSum
local instance : DecidableEq Root := Classical.decEq _
local instance : LieAlgebra.IsKilling ℝ Algebra := E8GeckKillingForm.isKilling

/-- Every element of the actual Cartan is fixed by the weighted adjoint. -/
theorem cartan_dagger_fixed {x : Algebra} (hx : x ∈ Cartan) : dagger x = x := by
  change x ∈ Cartan.toSubmodule at hx
  rw [generators.coe_cartan_eq_span] at hx
  induction hx using Submodule.span_induction with
  | mem y hy =>
    obtain ⟨i, rfl⟩ := hy
    exact dagger_h i
  | zero => exact dagger_zero
  | add y z _ _ hy hz => rw [dagger_add, hy, hz]
  | smul t y _ hy => rw [dagger_smul, hy]

/-- The actual Cartan adjoint action is self-adjoint for the weighted trace pairing. -/
theorem cartan_ad_selfAdjoint (h : Cartan) (x y : Algebra) :
    PositiveAdjointMatrixLieAlgebra.tracePair gram (⁅(h : Algebra), x⁆ : Algebra) y =
      PositiveAdjointMatrixLieAlgebra.tracePair gram x (⁅(h : Algebra), y⁆ : Algebra) := by
  have hd := congrArg Subtype.val (cartan_dagger_fixed h.property)
  have hh := PositiveAdjointMatrixLieAlgebra.tracePair_lie gram_positive (h : Algebra) x y
  change PositiveAdjointMatrixLieAlgebra.adjoint gram (h : Algebra) =
    ((h : Algebra) : Matrix Coordinate Coordinate ℝ) at hd
  rw [hd] at hh
  exact hh

/-- The actual Cartan splits over ℝ, earned from real self-adjoint spectral theory. -/
theorem cartan_triangularizable : IsTriangularizable ℝ Cartan Algebra := by
  letI : InnerProductSpace.Core ℝ Algebra :=
    PositiveAdjointMatrixLieAlgebra.traceCore gram_positive matrixAlgebra
  letI : NormedAddCommGroup Algebra :=
    InnerProductSpace.Core.toNormedAddCommGroup (𝕜 := ℝ)
  letI : InnerProductSpace ℝ Algebra :=
    InnerProductSpace.ofCore (inferInstance : PreInnerProductSpace.Core ℝ Algebra)
  refine ⟨fun h => ?_⟩
  let T := LieModule.toEnd ℝ Cartan Algebra h
  have hT : T.IsSymmetric := fun x y => cartan_ad_selfAdjoint h x y
  have he : (⨆ μ : ℝ, T.eigenspace μ) = ⊤ :=
    Submodule.orthogonal_eq_bot_iff.mp hT.orthogonalComplement_iSup_eigenspaces_eq_bot
  apply top_unique
  rw [← he]
  exact iSup_mono (fun _ => Module.End.eigenspace_le_maxGenEigenspace)

local instance : IsTriangularizable ℝ Cartan Algebra := cartan_triangularizable

/-- The proved concrete E8 roots are exactly the roots of the actual real Cartan action. -/
def rootEquivalence : pairing.Equiv (LieAlgebra.IsKilling.rootSystem Cartan) :=
  base.equivOfCartanMatrixEq _ generators.baseSupportEquiv <| by
    intro i j
    rw [generators.cartanMatrix_base_eq]
    simp only [Matrix.reindex_apply, Matrix.submatrix_apply, Equiv.symm_apply_apply]
    rfl

theorem actual_root_card : Fintype.card Cartan.root = 240 := by
  rw [← Fintype.card_congr rootEquivalence.toHom.indexEquiv]
  exact root_type_card

theorem actual_rootSpace_dimension (α : Cartan.root) :
    Module.finrank ℝ (rootSpace Cartan α.val) = 1 :=
  LieAlgebra.IsKilling.finrank_rootSpace_eq_one α.val (by simpa using α.property)

/-- Actual simple-root characters have the certified E8 Cartan pairings. -/
theorem simple_root_pairing (i j : Fin 8) :
    generators.baseSupp (baseIndex i) (generators.h' (baseIndex j)) =
      (CartanMatrix.E₈ i j : ℝ) := by
  rw [generators.baseSupp_apply_h', actual_cartan_matrix]

theorem pairing_controls :
    generators.baseSupp (baseIndex 0) (generators.h' (baseIndex 0)) = 2 ∧
      generators.baseSupp (baseIndex 0) (generators.h' (baseIndex 2)) = -1 ∧
      generators.baseSupp (baseIndex 0) (generators.h' (baseIndex 1)) = 0 := by
  rw [simple_root_pairing, simple_root_pairing, simple_root_pairing]
  norm_num [CartanMatrix.E₈]

assert_pure_kernel cartan_dagger_fixed
assert_pure_kernel cartan_ad_selfAdjoint
assert_pure_kernel cartan_triangularizable
assert_pure_kernel rootEquivalence
assert_pure_kernel actual_root_card
assert_pure_kernel actual_rootSpace_dimension
assert_pure_kernel simple_root_pairing
assert_pure_kernel pairing_controls
#print axioms cartan_triangularizable
#print axioms rootEquivalence
#print axioms actual_root_card
#print axioms pairing_controls
end PhysProof.E8GeckRootIdentification
