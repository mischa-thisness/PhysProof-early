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
  LieAlgebra.IsKilling.finrank_rootSpace_eq_one α.val (Cartan.isNonZero_coe_root α)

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
  -- RC2: `CartanMatrix.E₈` is now a deprecated `abbrev E₈ := E 8` over a generic if-formula
  -- (Mathlib/LinearAlgebra/Matrix/Cartan/Basic.lean:59-65, 95-107); its 4.30 literal body is
  -- the lemma `CartanMatrix.E_eight_eq`, so rewrite with that instead of unfolding `E₈`.
  norm_num [CartanMatrix.E_eight_eq, Matrix.cons_val_two]

/-- Index the zero weight separately from the actual nonzero roots. -/
def rootCharacter : Option Cartan.root → (Cartan → ℝ)
  | none => 0
  | some α => α.val

theorem rootCharacter_injective : Function.Injective rootCharacter := by
  intro a b h
  cases a with
  | none =>
    cases b with
    | none => rfl
    | some β => exact False.elim ((Cartan.isNonZero_coe_root β) h.symm)
  | some α =>
    cases b with
    | none => exact False.elim ((Cartan.isNonZero_coe_root α) h)
    | some β =>
      congr 1
      apply Subtype.ext
      ext z
      exact congrFun h z

/-- The zero-weight and root spaces, as actual subspaces of the algebra. -/
def rootFamily (i : Option Cartan.root) : Submodule ℝ Algebra :=
  (rootSpace Cartan (rootCharacter i)).toSubmodule

theorem rootFamily_independent : iSupIndep rootFamily := by
  exact LieSubmodule.iSupIndep_toSubmodule.mpr
    ((iSupIndep_genWeightSpace ℝ Cartan Algebra).comp rootCharacter_injective)

theorem rootFamily_spans : (⨆ i, rootFamily i) = ⊤ := by
  apply LieSubmodule.iSup_toSubmodule_eq_top.mpr
  apply top_unique
  rw [← iSup_genWeightSpace_eq_top ℝ Cartan Algebra]
  apply iSup_le
  intro χ
  by_cases hz : genWeightSpace Algebra χ = ⊥
  · rw [hz]; exact bot_le
  by_cases hχ : χ = 0
  · subst χ
    exact le_iSup (fun i => rootSpace Cartan (rootCharacter i)) none
  -- RC2: `simpa ... using` now closes at reducible transparency, so the semireducible
  -- `Weight.IsZero` under the goal's `IsNonZero` abbrev no longer unfolds in the final match
  -- against `hχ : ¬χ = 0` (Lean/Elab/Tactic/Simpa.lean:119-121, 165-177;
  -- Init/Tactics.lean:814-817; 4.30 used ambient isDefEq, Simpa.lean:82). `using!` selects
  -- the 4.30 default-transparency close.
  let α : Cartan.root := ⟨⟨χ, hz⟩, by simpa [LieSubalgebra.root, Weight.IsZero] using! hχ⟩
  exact le_iSup (fun i => rootSpace Cartan (rootCharacter i)) (some α)

/-- An internal direct-sum decomposition of the actual algebra, including its Cartan. -/
def rootDecomposition : (⨁ i, rootFamily i) ≃ₗ[ℝ] Algebra := by
  classical
  exact LinearEquiv.ofBijective (DirectSum.coeLinearMap rootFamily)
    (DirectSum.isInternal_submodule_of_iSupIndep_of_iSup_eq_top
      rootFamily_independent rootFamily_spans)

theorem zero_weight_dimension : Module.finrank ℝ (rootFamily none) = 8 := by
  change Module.finrank ℝ (rootSpace Cartan (0 : Cartan → ℝ)) = 8
  rw [rootSpace_zero_eq]
  exact cartan_dimension

theorem nonzero_weight_dimension (α : Cartan.root) :
    Module.finrank ℝ (rootFamily (some α)) = 1 := actual_rootSpace_dimension α

/-- The generated Lie algebra itself, not merely its defining representation, has dimension 248. -/
theorem algebra_dimension : Module.finrank ℝ Algebra = 248 := by
  classical
  calc
    Module.finrank ℝ Algebra = Module.finrank ℝ (⨁ i, rootFamily i) :=
      rootDecomposition.finrank_eq.symm
    _ = ∑ i, Module.finrank ℝ (rootFamily i) := Module.finrank_directSum ℝ _
    _ = 8 + Fintype.card Cartan.root := by
      rw [Fintype.sum_option]
      simp only [zero_weight_dimension, nonzero_weight_dimension, Finset.sum_const,
        Finset.card_univ, smul_eq_mul, mul_one]
    _ = 248 := by rw [actual_root_card]

example : Module.finrank ℝ Algebra = 248 := algebra_dimension
example : Fintype.card Cartan.root = 240 := actual_root_card

assert_pure_kernel cartan_dagger_fixed
assert_pure_kernel cartan_ad_selfAdjoint
assert_pure_kernel cartan_triangularizable
assert_pure_kernel rootEquivalence
assert_pure_kernel actual_root_card
assert_pure_kernel actual_rootSpace_dimension
assert_pure_kernel simple_root_pairing
assert_pure_kernel pairing_controls
assert_pure_kernel rootCharacter
assert_pure_kernel rootCharacter_injective
assert_pure_kernel rootFamily
assert_pure_kernel rootFamily_independent
assert_pure_kernel rootFamily_spans
assert_pure_kernel rootDecomposition
assert_pure_kernel zero_weight_dimension
assert_pure_kernel nonzero_weight_dimension
assert_pure_kernel algebra_dimension
#print axioms cartan_triangularizable
#print axioms rootEquivalence
#print axioms actual_root_card
#print axioms pairing_controls
#print axioms rootDecomposition
#print axioms algebra_dimension
end PhysProof.E8GeckRootIdentification
