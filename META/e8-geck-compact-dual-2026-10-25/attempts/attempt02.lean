import PhysProof.Algebra.LieGroup.E8GeckKillingForm

/-!
# A real matrix compact dual of the actual E8 algebra

The block matrix [[k,-p],[p,k]] realizes the skew/symmetric compact dual.
Its underlying real vector space is equivalent to the split algebra; the
bracket on the symmetric part changes sign, so this is not a Lie equivalence.
No compact group or replacement of an original E8 interface is asserted.
-/

noncomputable section
namespace PhysProof.E8GeckCompactDual
open Matrix E8RootSystem E8SimpleBase E8GeckConstruction E8GeckContravariantForm
open E8GeckRealStructure
local instance : DecidableEq Root := Classical.decEq _

abbrev Doubled := Coordinate ⊕ Coordinate

/-- The actual real block matrix for a skew part and an imaginary symmetric part. -/
def block (k p : Algebra) : Matrix Doubled Doubled ℝ :=
  fromBlocks k.val (-p.val) p.val k.val

theorem block_zero : block 0 0 = 0 := by simp [block]

theorem block_add (k p l q : Algebra) : block (k + l) (p + q) = block k p + block l q := by
  change fromBlocks (k.val+l.val) (-(p.val+q.val)) (p.val+q.val) (k.val+l.val) = _
  simp only [block, neg_add, fromBlocks_add]

theorem block_smul (t : ℝ) (k p : Algebra) : block (t • k) (t • p) = t • block k p := by
  change fromBlocks (t • k.val) (-(t • p.val)) (t • p.val) (t • k.val) = _
  simp only [block, fromBlocks_smul, smul_neg]

theorem block_injective {k p l q : Algebra} (h : block k p = block l q) : k = l ∧ p = q := by
  constructor
  · apply Subtype.ext
    ext i j
    exact congrFun (congrFun h (Sum.inl i)) (Sum.inl j)
  · apply Subtype.ext
    ext i j
    exact congrFun (congrFun h (Sum.inr i)) (Sum.inl j)

theorem block_eq_zero {k p : Algebra} : block k p = 0 ↔ k = 0 ∧ p = 0 := by
  constructor
  · intro h
    exact block_injective (h.trans block_zero.symm)
  · rintro ⟨rfl, rfl⟩
    exact block_zero

/-- This sign change is the compact-dual bracket, derived by actual matrix multiplication. -/
theorem block_lie (k p l q : Algebra) :
    ⁅block k p, block l q⁆ = block (⁅k,l⁆ - ⁅p,q⁆) (⁅k,q⁆ + ⁅p,l⁆) := by
  change ⁅fromBlocks k.val (-p.val) p.val k.val,
    fromBlocks l.val (-q.val) q.val l.val⁆ =
    fromBlocks (⁅k.val,l.val⁆ - ⁅p.val,q.val⁆) (-(⁅k.val,q.val⁆ + ⁅p.val,l.val⁆))
      (⁅k.val,q.val⁆ + ⁅p.val,l.val⁆) (⁅k.val,l.val⁆ - ⁅p.val,q.val⁆)
  simp only [Ring.lie_def, fromBlocks_multiply, sub_eq_add_neg, fromBlocks_neg, fromBlocks_add]
  congr 1 <;> noncomm_ring

/-- A concrete Lie subalgebra of 496 by 496 real matrices. -/
def compactAlgebra : LieSubalgebra ℝ (Matrix Doubled Doubled ℝ) where
  carrier := {A | ∃ k ∈ skewAlgebra, ∃ p ∈ symmetricSpace, A = block k p}
  zero_mem' := ⟨0, skewAlgebra.zero_mem, 0, symmetricSpace.zero_mem, block_zero.symm⟩
  add_mem' := by
    rintro A B ⟨k, hk, p, hp, rfl⟩ ⟨l, hl, q, hq, rfl⟩
    exact ⟨k+l, skewAlgebra.add_mem hk hl, p+q, symmetricSpace.add_mem hp hq,
      (block_add k p l q).symm⟩
  smul_mem' := by
    rintro t A ⟨k, hk, p, hp, rfl⟩
    exact ⟨t • k, skewAlgebra.smul_mem t hk, t • p, symmetricSpace.smul_mem t hp,
      (block_smul t k p).symm⟩
  lie_mem' := by
    rintro A B ⟨k, hk, p, hp, rfl⟩ ⟨l, hl, q, hq, rfl⟩
    refine ⟨⁅k,l⁆ - ⁅p,q⁆, skewAlgebra.sub_mem (skewAlgebra.lie_mem hk hl)
      (symmetric_bracket hp hq), ⁅k,q⁆ + ⁅p,l⁆, ?_, block_lie k p l q⟩
    apply symmetricSpace.add_mem (mixed_bracket hk hq)
    rw [← lie_skew]
    exact symmetricSpace.neg_mem (mixed_bracket hl hp)

abbrev Compact := ↥compactAlgebra

/-- The compact-dual element supplied by actual skew and symmetric parts. -/
def element (k p : Algebra) (hk : k ∈ skewAlgebra) (hp : p ∈ symmetricSpace) : Compact :=
  ⟨block k p, k, hk, p, hp, rfl⟩

theorem parts_add (x y : Algebra) :
    skewPart (x+y) = skewPart x + skewPart y ∧
      symmetricPart (x+y) = symmetricPart x + symmetricPart y := by
  simp only [skewPart, symmetricPart, dagger_add]
  constructor <;> module

theorem parts_smul (t : ℝ) (x : Algebra) :
    skewPart (t • x) = t • skewPart x ∧
      symmetricPart (t • x) = t • symmetricPart x := by
  simp only [skewPart, symmetricPart, dagger_smul]
  constructor <;> module

/-- Real linear transport only: no bracket preservation is claimed. -/
def realMap : Algebra →ₗ[ℝ] Compact where
  toFun x := element (skewPart x) (symmetricPart x)
    (dagger_skewPart x) (dagger_symmetricPart x)
  map_add' x y := by
    apply Subtype.ext
    change block (skewPart (x+y)) (symmetricPart (x+y)) = _
    rw [(parts_add x y).1, (parts_add x y).2, block_add]
    rfl
  map_smul' t x := by
    apply Subtype.ext
    change block (skewPart (t • x)) (symmetricPart (t • x)) = _
    rw [(parts_smul t x).1, (parts_smul t x).2, block_smul]
    rfl

theorem realMap_bijective : Function.Bijective realMap := by
  constructor
  · intro x y h
    obtain ⟨hk, hp⟩ := block_injective (congrArg Subtype.val h)
    rw [← decomposition x, ← decomposition y, hk, hp]
  · rintro ⟨A, k, hk, p, hp, rfl⟩
    refine ⟨p+k, ?_⟩
    obtain ⟨hs, ht⟩ := decomposition_unique (p+k) p k hp hk rfl
    apply Subtype.ext
    change block (skewPart (p+k)) (symmetricPart (p+k)) = block k p
    rw [← hs, ← ht]

def realEquivalence : Algebra ≃ₗ[ℝ] Compact := LinearEquiv.ofBijective realMap realMap_bijective

theorem finrank_eq : Module.finrank ℝ Compact = Module.finrank ℝ Algebra :=
  realEquivalence.finrank_eq.symm

#check compactAlgebra
#check realEquivalence
assert_pure_kernel block
assert_pure_kernel block_lie
assert_pure_kernel compactAlgebra
assert_pure_kernel realMap_bijective
assert_pure_kernel realEquivalence
assert_pure_kernel finrank_eq
#print axioms block_lie
#print axioms realEquivalence

end PhysProof.E8GeckCompactDual
