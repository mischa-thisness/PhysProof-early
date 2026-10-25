import PhysProof.Algebra.LieGroup.E8GeckContravariantForm

/-!
# Center and real involution of the actual E8 matrix algebra

The center is computed from the actual Cartan subalgebra and defining action.
The negative weighted adjoint gives an involutive Lie automorphism. These are
real algebraic statements; no dimension, Killing positivity or compact group
is assumed.
-/

noncomputable section
namespace PhysProof.E8GeckRealStructure
open Matrix E8RootSystem E8SimpleBase E8GeckConstruction E8GeckContravariantForm
open LieModule LieSubmodule
local instance : DecidableEq Root := Classical.decEq _

/-- The actual positive-form adjoint restricted to the generated algebra. -/
def dagger (x : Algebra) : Algebra := ⟨adjoint x.val, adjoint_mem x.property⟩

theorem dagger_involutive (x : Algebra) : dagger (dagger x) = x := by
  apply Subtype.ext
  exact adjoint_involutive x.val

theorem dagger_add (x y : Algebra) : dagger (x + y) = dagger x + dagger y := by
  apply Subtype.ext
  exact adjoint_add x.val y.val

theorem dagger_smul (t : ℝ) (x : Algebra) : dagger (t • x) = t • dagger x := by
  apply Subtype.ext
  exact adjoint_smul t x.val

theorem dagger_neg (x : Algebra) : dagger (-x) = -dagger x := by
  simpa only [neg_one_smul] using dagger_smul (-1) x

theorem dagger_lie (x y : Algebra) : dagger ⁅x, y⁆ = ⁅dagger y, dagger x⁆ := by
  apply Subtype.ext
  exact adjoint_lie x.val y.val

/-- Negative adjoint preserves the actual bracket and squares to the identity. -/
def involution : Algebra ≃ₗ⁅ℝ⁆ Algebra where
  toFun x := -dagger x
  invFun x := -dagger x
  left_inv x := by simp only [dagger_neg, dagger_involutive, neg_neg]
  right_inv x := by simp only [dagger_neg, dagger_involutive, neg_neg]
  map_add' x y := by rw [dagger_add, neg_add]
  map_smul' t x := by simp only [dagger_smul, smul_neg, RingHom.id_apply]
  map_lie' {x y} := by simp only [dagger_lie, lie_neg, neg_lie, lie_skew]

/-- A central element normalizes the actual Cartan and hence belongs to it. -/
theorem central_mem_cartan (x : Algebra) (hx : x ∈ LieAlgebra.center ℝ Algebra) :
    x ∈ Cartan := by
  rw [← LieSubalgebra.IsCartanSubalgebra.self_normalizing (H := Cartan)]
  apply (Cartan.mem_normalizer_iff' x).mpr
  intro y _
  rw [(mem_maxTrivSubmodule ℝ Algebra Algebra x).mp hx y]
  exact Cartan.zero_mem

/-- Centrality makes the action of an element an endomorphism of Lie modules. -/
def centralAction (x : Algebra) (hx : x ∈ LieAlgebra.center ℝ Algebra) :
    DefiningSpace →ₗ⁅ℝ, Algebra⁆ DefiningSpace where
  __ := LieModule.toEnd ℝ Algebra DefiningSpace x
  map_lie' {y v} := by
    change ⁅x, ⁅y, v⁆⁆ = ⁅y, ⁅x, v⁆⁆
    have hxy : ⁅x, y⁆ = 0 := by
      rw [← lie_skew, (mem_maxTrivSubmodule ℝ Algebra Algebra x).mp hx y, neg_zero]
    rw [leibniz_lie, hxy, zero_lie, zero_add]

/-- All actual Cartan matrices kill this nonzero coordinate vector. -/
theorem cartan_killed_vector (x : Algebra) (hx : x ∈ Cartan) :
    LieModule.toEnd ℝ Algebra DefiningSpace x
      (Pi.single (Sum.inl (baseIndex 0)) 1) = 0 := by
  have hs : x.val ∈ Submodule.span ℝ (Set.range
      (RootPairing.GeckConstruction.h (b := base))) := hx
  change x.val *ᵥ (Pi.single (Sum.inl (baseIndex 0)) 1) = 0
  ext j
  simpa [mulVec_single] using
    RootPairing.GeckConstruction.apply_sum_inl_eq_zero_of_mem_span_h (baseIndex 0) j hs

/-- The actual center is zero, using faithful irreducibility over the real field. -/
theorem central_eq_zero (x : Algebra) (hx : x ∈ LieAlgebra.center ℝ Algebra) : x = 0 := by
  letI : LieModule.IsIrreducible ℝ Algebra DefiningSpace := defining_action_irreducible
  let f := centralAction x hx
  let v : DefiningSpace := Pi.single (Sum.inl (baseIndex 0)) 1
  have hv : v ≠ 0 := by
    intro h
    have := congrFun h (Sum.inl (baseIndex 0))
    simp [v] at this
  have hkv : v ∈ f.ker := cartan_killed_vector x (central_mem_cartan x hx)
  have hkn : f.ker ≠ ⊥ := by
    intro h
    exact hv (by simpa [h] using hkv)
  letI : Nontrivial f.ker := (LieSubmodule.nontrivial_iff_ne_bot ℝ Algebra DefiningSpace).mpr hkn
  have hk : f.ker = ⊤ := f.ker.eq_top_of_isIrreducible ℝ Algebra DefiningSpace
  apply (LieModule.toEnd_eq_zero_iff (R := ℝ) (L := Algebra) (M := DefiningSpace)).mp
  apply LinearMap.ext
  intro w
  have hw : w ∈ f.ker := by rw [hk]; exact LieSubmodule.mem_top w
  exact hw

theorem center_eq_bot : LieAlgebra.center ℝ Algebra = ⊥ := by
  rw [LieSubmodule.eq_bot_iff]
  exact central_eq_zero

#check involution
#check center_eq_bot
assert_pure_kernel dagger
assert_pure_kernel dagger_involutive
assert_pure_kernel involution
assert_pure_kernel central_mem_cartan
assert_pure_kernel centralAction
assert_pure_kernel cartan_killed_vector
assert_pure_kernel central_eq_zero
assert_pure_kernel center_eq_bot
#print axioms involution
#print axioms center_eq_bot
end PhysProof.E8GeckRealStructure
