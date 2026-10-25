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

theorem dagger_zero : dagger (0 : Algebra) = 0 := by
  apply Subtype.ext
  simp [dagger, adjoint]

theorem dagger_sub (x y : Algebra) : dagger (x - y) = dagger x - dagger y := by
  simp only [sub_eq_add_neg, dagger_add, dagger_neg]

/-- The self-adjoint and skew-adjoint parts are elements of the actual algebra. -/
def symmetricPart (x : Algebra) : Algebra := (1 / 2 : ℝ) • (x + dagger x)

def skewPart (x : Algebra) : Algebra := (1 / 2 : ℝ) • (x - dagger x)

theorem dagger_symmetricPart (x : Algebra) : dagger (symmetricPart x) = symmetricPart x := by
  simp only [symmetricPart, dagger_smul, dagger_add, dagger_involutive, add_comm]

theorem dagger_skewPart (x : Algebra) : dagger (skewPart x) = -skewPart x := by
  simp only [skewPart, dagger_smul, dagger_sub, dagger_involutive, ← smul_neg, neg_sub]

theorem decomposition (x : Algebra) : symmetricPart x + skewPart x = x := by
  dsimp [symmetricPart, skewPart]
  module

theorem symmetric_skew_intersection {x : Algebra} (hs : dagger x = x)
    (hk : dagger x = -x) : x = 0 := by
  have h : x = -x := hs.symm.trans hk
  have h2 : (2 : ℝ) • x = 0 := by
    calc
      (2 : ℝ) • x = x + x := two_smul ℝ x
      _ = 0 := by nth_rw 1 [h]; exact neg_add_cancel x
  exact (smul_eq_zero.mp h2).resolve_left (by norm_num)

/-- The fixed space of the negative-adjoint involution is a genuine Lie subalgebra. -/
def skewAlgebra : LieSubalgebra ℝ Algebra where
  carrier := {x | dagger x = -x}
  zero_mem' := by simp [dagger_zero]
  add_mem' {x y} hx hy := by
    change dagger x = -x at hx
    change dagger y = -y at hy
    change dagger (x + y) = -(x + y)
    rw [dagger_add, hx, hy, neg_add]
  smul_mem' t x hx := by
    change dagger x = -x at hx
    change dagger (t • x) = -(t • x)
    rw [dagger_smul, hx, smul_neg]
  lie_mem' {x y} hx hy := by
    change dagger ⁅x, y⁆ = -⁅x, y⁆
    rw [dagger_lie, hx, hy, lie_neg, neg_lie, neg_neg]
    exact (lie_skew y x).symm

def symmetricSpace : Submodule ℝ Algebra where
  carrier := {x | dagger x = x}
  zero_mem' := dagger_zero
  add_mem' {x y} hx hy := by
    change dagger x = x at hx
    change dagger y = y at hy
    change dagger (x + y) = x + y
    rw [dagger_add, hx, hy]
  smul_mem' t x hx := by
    change dagger x = x at hx
    change dagger (t • x) = t • x
    rw [dagger_smul, hx]

theorem mixed_bracket {x y : Algebra} (hx : x ∈ skewAlgebra) (hy : y ∈ symmetricSpace) :
    ⁅x, y⁆ ∈ symmetricSpace := by
  change dagger x = -x at hx
  change dagger y = y at hy
  change dagger ⁅x, y⁆ = ⁅x, y⁆
  rw [dagger_lie, hx, hy, lie_neg, lie_skew]

theorem symmetric_bracket {x y : Algebra} (hx : x ∈ symmetricSpace)
    (hy : y ∈ symmetricSpace) : ⁅x, y⁆ ∈ skewAlgebra := by
  change dagger x = x at hx
  change dagger y = y at hy
  change dagger ⁅x, y⁆ = -⁅x, y⁆
  rw [dagger_lie, hx, hy]
  exact (lie_skew y x).symm

theorem decomposition_unique (x s k : Algebra) (hs : s ∈ symmetricSpace)
    (hk : k ∈ skewAlgebra) (hx : x = s + k) :
    s = symmetricPart x ∧ k = skewPart x := by
  change dagger s = s at hs
  change dagger k = -k at hk
  subst x
  constructor
  · dsimp [symmetricPart]
    rw [dagger_add, hs, hk]
    module
  · dsimp [skewPart]
    rw [dagger_add, hs, hk]
    module

theorem dagger_e (i : base.support) : dagger (generators.e i) = generators.f i := by
  apply Subtype.ext
  exact adjoint_raising i

theorem dagger_f (i : base.support) : dagger (generators.f i) = generators.e i := by
  apply Subtype.ext
  exact adjoint_lowering i

theorem dagger_h (i : base.support) : dagger (generators.h i) = generators.h i := by
  apply Subtype.ext
  exact adjoint_weight i

/-- A nonzero actual skew generator, with its opposite-sign partner in the other part. -/
theorem generator_controls (i : base.support) :
    generators.e i - generators.f i ∈ skewAlgebra ∧
      generators.e i + generators.f i ∈ symmetricSpace ∧
      generators.h i ∈ symmetricSpace ∧
      generators.e i - generators.f i ≠ 0 ∧ generators.h i ≠ 0 := by
  refine ⟨?_, ?_, dagger_h i, ?_, (generators.sl2 i).h_ne_zero⟩
  · change dagger (generators.e i - generators.f i) = -(generators.e i - generators.f i)
    rw [dagger_sub, dagger_e, dagger_f, neg_sub]
  · change dagger (generators.e i + generators.f i) = generators.e i + generators.f i
    rw [dagger_add, dagger_e, dagger_f, add_comm]
  · intro h
    have hef := sub_eq_zero.mp h
    have heq := (generators.sl2 i).lie_e_f
    rw [hef, lie_self] at heq
    exact (generators.sl2 i).h_ne_zero heq.symm

example : generators.e (baseIndex 0) - generators.f (baseIndex 0) ∈ skewAlgebra :=
  (generator_controls (baseIndex 0)).1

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
assert_pure_kernel dagger_add
assert_pure_kernel dagger_smul
assert_pure_kernel dagger_neg
assert_pure_kernel dagger_lie
assert_pure_kernel dagger_zero
assert_pure_kernel dagger_sub
assert_pure_kernel symmetricPart
assert_pure_kernel skewPart
assert_pure_kernel dagger_symmetricPart
assert_pure_kernel dagger_skewPart
assert_pure_kernel decomposition
assert_pure_kernel symmetric_skew_intersection
assert_pure_kernel skewAlgebra
assert_pure_kernel symmetricSpace
assert_pure_kernel mixed_bracket
assert_pure_kernel symmetric_bracket
assert_pure_kernel decomposition_unique
assert_pure_kernel dagger_e
assert_pure_kernel dagger_f
assert_pure_kernel dagger_h
assert_pure_kernel generator_controls
#print axioms involution
#print axioms center_eq_bot
#print axioms decomposition_unique
#print axioms mixed_bracket
#print axioms symmetric_bracket
#print axioms generator_controls
end PhysProof.E8GeckRealStructure
