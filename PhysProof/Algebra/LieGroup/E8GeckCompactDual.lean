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
-- RC2: `LieRing.ofAssociativeRing` is an `@[instance_reducible] def`, no longer a global
-- instance (Mathlib/Algebra/Lie/OfAssociative.lean:45-63); restore the 4.30 instance locally,
-- at the priority 4.30 gave it, exactly as Mathlib's own consumers do.
attribute [local instance 100] LieRing.ofAssociativeRing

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
  congr 1 <;> first | noncomm_ring | abel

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

/-- Centrality is tested against both actual summands, then reduced to the proved split center. -/
theorem compact_central_eq_zero (x : Compact) (hx : x ∈ LieAlgebra.center ℝ Compact) :
    x = 0 := by
  obtain ⟨k, hk, p, hp, he⟩ := x.property
  have hc (l q : Algebra) (hl : l ∈ skewAlgebra) (hq : q ∈ symmetricSpace) :
      block (⁅k,l⁆ - ⁅p,q⁆) (⁅k,q⁆ + ⁅p,l⁆) = 0 := by
    have h := (LieModule.mem_maxTrivSubmodule ℝ Compact Compact x).mp hx
      (element l q hl hq)
    have h' : ⁅x, element l q hl hq⁆ = 0 := by rw [← lie_skew, h, neg_zero]
    have hh := congrArg Subtype.val h'
    change ⁅x.val, block l q⁆ = 0 at hh
    rw [he, block_lie] at hh
    exact hh
  have hkk (l : Algebra) (hl : l ∈ skewAlgebra) : ⁅k,l⁆ = 0 := by
    simpa using (block_eq_zero.mp (hc l 0 hl symmetricSpace.zero_mem)).1
  have hpk (l : Algebra) (hl : l ∈ skewAlgebra) : ⁅p,l⁆ = 0 := by
    simpa using (block_eq_zero.mp (hc l 0 hl symmetricSpace.zero_mem)).2
  have hks (q : Algebra) (hq : q ∈ symmetricSpace) : ⁅k,q⁆ = 0 := by
    simpa using (block_eq_zero.mp (hc 0 q skewAlgebra.zero_mem hq)).2
  have hps (q : Algebra) (hq : q ∈ symmetricSpace) : ⁅p,q⁆ = 0 := by
    simpa only [lie_zero, zero_sub, neg_eq_zero] using
      (block_eq_zero.mp (hc 0 q skewAlgebra.zero_mem hq)).1
  have hkall (y : Algebra) : ⁅k,y⁆ = 0 := by
    rw [← decomposition y, lie_add, hks _ (dagger_symmetricPart y),
      hkk _ (dagger_skewPart y), add_zero]
  have hpall (y : Algebra) : ⁅p,y⁆ = 0 := by
    rw [← decomposition y, lie_add, hps _ (dagger_symmetricPart y),
      hpk _ (dagger_skewPart y), add_zero]
  have hk0 : k = 0 := by
    apply central_eq_zero k
    apply (LieModule.mem_maxTrivSubmodule ℝ Algebra Algebra k).mpr
    intro y
    rw [← lie_skew, hkall, neg_zero]
  have hp0 : p = 0 := by
    apply central_eq_zero p
    apply (LieModule.mem_maxTrivSubmodule ℝ Algebra Algebra p).mpr
    intro y
    rw [← lie_skew, hpall, neg_zero]
  apply Subtype.ext
  change x.val = 0
  rw [he, hk0, hp0, block_zero]

theorem compact_center_eq_bot : LieAlgebra.center ℝ Compact = ⊥ := by
  rw [LieSubmodule.eq_bot_iff]
  exact compact_central_eq_zero

/-- The positive Gram form on the doubled actual representation. -/
def doubleGram : Matrix Doubled Doubled ℝ := fromBlocks gram 0 0 gram

theorem doubleGram_quadratic (x : Doubled → ℝ) :
    x ⬝ᵥ (doubleGram *ᵥ x) =
      (fun i => x (Sum.inl i)) ⬝ᵥ (gram *ᵥ (fun i => x (Sum.inl i))) +
      (fun i => x (Sum.inr i)) ⬝ᵥ (gram *ᵥ (fun i => x (Sum.inr i))) := by
  simp [dotProduct, mulVec, doubleGram, Fintype.sum_sum_type]

theorem doubleGram_positive : doubleGram.PosDef := by
  apply Matrix.PosDef.of_dotProduct_mulVec_pos
  · exact Matrix.IsHermitian.fromBlocks gram_positive.isHermitian (by simp)
      gram_positive.isHermitian
  · intro x hx
    simp only [star_trivial]
    rw [doubleGram_quadratic]
    have hl := gram_positive.posSemidef.dotProduct_mulVec_nonneg (fun i => x (Sum.inl i))
    have hr := gram_positive.posSemidef.dotProduct_mulVec_nonneg (fun i => x (Sum.inr i))
    simp only [star_trivial] at hl hr
    by_cases hz : (fun i => x (Sum.inl i)) = 0
    · have hn : (fun i => x (Sum.inr i)) ≠ 0 := by
        intro h
        apply hx
        ext i
        cases i with
        | inl i => exact congrFun hz i
        | inr i => exact congrFun h i
      have h := gram_positive.dotProduct_mulVec_pos hn
      simp only [star_trivial] at h
      linarith
    · have h := gram_positive.dotProduct_mulVec_pos hz
      simp only [star_trivial] at h
      linarith

/-- Every compact-dual matrix is skew-adjoint for the actual positive doubled Gram form. -/
theorem block_adjoint (k p : Algebra) (hk : k ∈ skewAlgebra) (hp : p ∈ symmetricSpace) :
    PositiveAdjointMatrixLieAlgebra.adjoint doubleGram (block k p) = -block k p := by
  have hkd := congrArg Subtype.val hk
  have hpd := congrArg Subtype.val hp
  change PositiveAdjointMatrixLieAlgebra.adjoint gram k.val = -k.val at hkd
  change PositiveAdjointMatrixLieAlgebra.adjoint gram p.val = p.val at hpd
  have hk' := (PositiveAdjointMatrixLieAlgebra.adjoint_eq_iff gram_positive _ _).mp hkd
  have hp' := (PositiveAdjointMatrixLieAlgebra.adjoint_eq_iff gram_positive _ _).mp hpd
  apply (PositiveAdjointMatrixLieAlgebra.adjoint_eq_iff doubleGram_positive _ _).mpr
  simp only [block, doubleGram, fromBlocks_transpose, transpose_neg, fromBlocks_neg,
    fromBlocks_multiply, mul_zero, zero_mul, add_zero, zero_add,
    neg_mul, hk', hp', mul_neg]
  simp only [neg_zero, add_zero, zero_add, fromBlocks_inj, and_self, and_true, true_and]
  exact (neg_neg (gram * p.val)).symm

theorem compact_adjoint (A : Compact) :
    PositiveAdjointMatrixLieAlgebra.adjoint doubleGram A.val = -A.val := by
  obtain ⟨k, hk, p, hp, he⟩ := A.property
  rw [he]
  exact block_adjoint k p hk hp

private theorem compact_adjoint_stable : ∀ A ∈ compactAlgebra,
    PositiveAdjointMatrixLieAlgebra.adjoint doubleGram A ∈ compactAlgebra := by
  intro A hA
  rw [compact_adjoint ⟨A,hA⟩]
  exact compactAlgebra.neg_mem hA

theorem compact_isKilling : LieAlgebra.IsKilling ℝ Compact :=
  PositiveAdjointMatrixLieAlgebra.isKilling_of_center_eq_bot doubleGram_positive
    compactAlgebra compact_adjoint_stable compact_center_eq_bot

theorem compact_isSemisimple : LieAlgebra.IsSemisimple ℝ Compact :=
  PositiveAdjointMatrixLieAlgebra.isSemisimple_of_center_eq_bot doubleGram_positive
    compactAlgebra compact_adjoint_stable compact_center_eq_bot

/-- Strict negativity is earned from squared bracket lengths and the actual zero center. -/
theorem killing_negative {x : Compact} (hx : x ≠ 0) : killingForm ℝ Compact x x < 0 := by
  classical
  letI : InnerProductSpace.Core ℝ Compact :=
    PositiveAdjointMatrixLieAlgebra.traceCore doubleGram_positive compactAlgebra
  letI : NormedAddCommGroup Compact :=
    InnerProductSpace.Core.toNormedAddCommGroup (𝕜 := ℝ)
  letI : InnerProductSpace ℝ Compact :=
    InnerProductSpace.ofCore (inferInstance : PreInnerProductSpace.Core ℝ Compact)
  let b := stdOrthonormalBasis ℝ Compact
  have hJ : ∀ (A X Y : Compact), inner ℝ ⁅A,X⁆ Y = inner ℝ X ⁅-A,Y⁆ := by
    intro A X Y
    have h := PositiveAdjointMatrixLieAlgebra.tracePair_lie doubleGram_positive A X Y
    rw [compact_adjoint A] at h
    exact h
  have hsum := PositiveAdjointMatrixLieAlgebra.killing_adjoint_sum b Neg.neg hJ x
  have hn : 0 ≤ killingForm ℝ Compact (-x) x := by
    rw [hsum]
    exact Finset.sum_nonneg (fun _ _ => real_inner_self_nonneg)
  by_contra h
  have hz : killingForm ℝ Compact (-x) x = 0 := by
    have hp := le_of_not_gt h
    simp only [map_neg, LinearMap.neg_apply] at hn ⊢
    linarith
  rw [hsum] at hz
  have hb : ∀ i, ⁅x, b i⁆ = 0 := by
    intro i
    exact inner_self_eq_zero.mp
      ((Finset.sum_eq_zero_iff_of_nonneg (fun j _ => real_inner_self_nonneg)).mp hz i
        (Finset.mem_univ i))
  have ha : LieAlgebra.ad ℝ Compact x = 0 := by
    apply b.toBasis.ext
    intro i
    exact hb i
  apply hx
  apply compact_central_eq_zero x
  rw [← LieAlgebra.self_module_ker_eq_center, ← LieAlgebra.ad_ker_eq_self_module_ker]
  exact ha

theorem killing_nonpositive (x : Compact) : killingForm ℝ Compact x x ≤ 0 := by
  by_cases h : x = 0
  · subst x; simp
  · exact (killing_negative h).le

theorem killing_eq_zero_iff (x : Compact) : killingForm ℝ Compact x x = 0 ↔ x = 0 := by
  constructor
  · intro h
    by_contra hn
    exact (ne_of_lt (killing_negative hn)) h
  · rintro rfl; simp

/-- A genuine nonzero symmetric Cartan generator inside the compact dual. -/
def compactCartanGenerator (i : base.support) : Compact :=
  element 0 (generators.h i) skewAlgebra.zero_mem (dagger_h i)

theorem compactCartanGenerator_ne_zero (i : base.support) : compactCartanGenerator i ≠ 0 := by
  intro h
  have hh := congrArg Subtype.val h
  change block 0 (generators.h i) = 0 at hh
  exact (generators.sl2 i).h_ne_zero (block_eq_zero.mp hh).2

theorem compact_generator_negative (i : base.support) :
    killingForm ℝ Compact (compactCartanGenerator i) (compactCartanGenerator i) < 0 :=
  killing_negative (compactCartanGenerator_ne_zero i)

/-- The actual split Cartan generator has positive Killing square, while its
compact-dual counterpart has negative square. -/
theorem opposite_sign_control (i : base.support) :
    0 < killingForm ℝ Algebra (generators.h i) (generators.h i) ∧
      killingForm ℝ Compact (compactCartanGenerator i) (compactCartanGenerator i) < 0 :=
  ⟨(E8GeckKillingForm.generator_signs i).1, compact_generator_negative i⟩

/-- A concrete skew Chevalley generator inside the compact dual. -/
def compactSkewGenerator (i : base.support) : Compact :=
  element (generators.e i - generators.f i) 0 (generator_controls i).1 symmetricSpace.zero_mem

theorem compact_nonzero_bracket (i : base.support) :
    ⁅compactSkewGenerator i, compactCartanGenerator i⁆ ≠ 0 := by
  intro h
  have hh := congrArg Subtype.val h
  change ⁅block (generators.e i - generators.f i) 0, block 0 (generators.h i)⁆ = 0 at hh
  rw [block_lie] at hh
  have hb : ⁅generators.e i - generators.f i, generators.h i⁆ = 0 := by
    simpa using (block_eq_zero.mp hh).2
  have hc : ⁅generators.h i, generators.e i - generators.f i⁆ = 0 := by
    rw [← lie_skew, hb, neg_zero]
  rw [lie_sub, (generators.sl2 i).lie_h_e_smul ℝ,
    (generators.sl2 i).lie_lie_smul_f ℝ] at hc
  have hz : (2 : ℝ) • (generators.e i + generators.f i) = 0 := by
    convert hc using 1
    module
  have hef := (smul_eq_zero.mp hz).resolve_left (by norm_num : (2 : ℝ) ≠ 0)
  have he : generators.e i = -generators.f i := eq_neg_of_add_eq_zero_left hef
  have hrel := (generators.sl2 i).lie_e_f
  rw [he, neg_lie, lie_self, neg_zero] at hrel
  exact (generators.sl2 i).h_ne_zero hrel.symm

example : killingForm ℝ Compact (compactCartanGenerator (baseIndex 0))
    (compactCartanGenerator (baseIndex 0)) < 0 := compact_generator_negative _

example : ⁅compactSkewGenerator (baseIndex 0), compactCartanGenerator (baseIndex 0)⁆ ≠ 0 :=
  compact_nonzero_bracket _

#check compactAlgebra
#check realEquivalence
assert_pure_kernel block
assert_pure_kernel block_zero
assert_pure_kernel block_add
assert_pure_kernel block_smul
assert_pure_kernel block_injective
assert_pure_kernel block_eq_zero
assert_pure_kernel block_lie
assert_pure_kernel compactAlgebra
assert_pure_kernel element
assert_pure_kernel parts_add
assert_pure_kernel parts_smul
assert_pure_kernel realMap
assert_pure_kernel realMap_bijective
assert_pure_kernel realEquivalence
assert_pure_kernel finrank_eq
assert_pure_kernel compact_central_eq_zero
assert_pure_kernel compact_center_eq_bot
assert_pure_kernel doubleGram
assert_pure_kernel doubleGram_quadratic
assert_pure_kernel doubleGram_positive
assert_pure_kernel block_adjoint
assert_pure_kernel compact_adjoint
assert_pure_kernel compact_isKilling
assert_pure_kernel compact_isSemisimple
assert_pure_kernel killing_negative
assert_pure_kernel killing_nonpositive
assert_pure_kernel killing_eq_zero_iff
assert_pure_kernel compactCartanGenerator
assert_pure_kernel compactCartanGenerator_ne_zero
assert_pure_kernel compact_generator_negative
assert_pure_kernel opposite_sign_control
assert_pure_kernel compactSkewGenerator
assert_pure_kernel compact_nonzero_bracket
#print axioms block_lie
#print axioms realEquivalence
#print axioms compact_center_eq_bot
#print axioms compact_isSemisimple
#print axioms killing_negative
#print axioms opposite_sign_control
#print axioms compact_nonzero_bracket

end PhysProof.E8GeckCompactDual
