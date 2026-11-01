import PhysProof.Algebra.LieGroup.E8GeckCompactTangent
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv

/-!
# The actual compact E8 Cartan subalgebra

The imaginary split Cartan is embedded in the actual compact block algebra.
Its dimension and self-centralizer are proved from the earned split Cartan.
The simple-root planes carry actual exponential rotations. No torus, integral
period lattice, maximal group torus or replacement of an old E8 carrier is assumed.
-/

noncomputable section
namespace PhysProof.E8GeckCompactCartan
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckRealStructure
open E8GeckRootIdentification E8GeckCompactDual E8GeckCompactAutomorphism
open E8GeckCompactDerivation E8GeckCompactExponential
open scoped Topology

/-- Elements of the proved split Cartan commute in the actual split algebra. -/
theorem cartan_commutes (h k : Cartan) : ⁅(h : Algebra), (k : Algebra)⁆ = 0 := by
  exact congrArg Subtype.val (trivial_lie_zero Cartan Cartan h k)

/-- Multiplication by the imaginary unit is a Lie map on this abelian subalgebra. -/
def embedding : Cartan →ₗ⁅ℝ⁆ Compact where
  toFun h := element 0 h skewAlgebra.zero_mem (cartan_dagger_fixed h.property)
  map_add' h k := by
    apply Subtype.ext
    exact (block_add 0 h 0 k).trans (by simp)
  map_smul' t h := by
    apply Subtype.ext
    simpa only [smul_zero] using block_smul t 0 h
  map_lie' {h k} := by
    have hz : ⁅h,k⁆ = 0 := trivial_lie_zero Cartan Cartan h k
    apply Subtype.ext
    change block 0 (↑⁅h,k⁆) = ⁅block 0 h,block 0 k⁆
    rw [hz, LieSubalgebra.coe_zero, block_lie, cartan_commutes]
    simp only [lie_zero, zero_lie, sub_zero, add_zero, block_zero]

theorem embedding_injective : Function.Injective embedding := by
  intro h k he
  exact Subtype.ext (block_injective (congrArg Subtype.val he)).2

/-- This is a subalgebra of the actual compact E8 matrices. -/
def compactCartan : LieSubalgebra ℝ Compact := embedding.range

def rangeEquiv : Cartan ≃ₗ⁅ℝ⁆ compactCartan :=
  LieEquiv.ofInjective embedding embedding_injective

theorem compactCartan_dimension : Module.finrank ℝ compactCartan = 8 :=
  rangeEquiv.toLinearEquiv.finrank_eq.symm.trans cartan_dimension

theorem compactCartan_commutes (x y : compactCartan) : ⁅(x : Compact),(y : Compact)⁆ = 0 := by
  obtain ⟨h,rfl⟩ := x.property
  obtain ⟨k,rfl⟩ := y.property
  rw [← embedding.map_lie]
  exact (congrArg embedding (trivial_lie_zero Cartan Cartan h k)).trans embedding.map_zero

/-- Centralizing the actual split Cartan implies membership, by self-normalization. -/
theorem mem_cartan_of_commutes (x : Algebra) (hx : ∀ h : Cartan, ⁅x,(h : Algebra)⁆ = 0) :
    x ∈ Cartan := by
  rw [← LieSubalgebra.IsCartanSubalgebra.self_normalizing (H := Cartan)]
  apply (Cartan.mem_normalizer_iff' x).mpr
  intro h hh
  rw [← lie_skew, hx ⟨h,hh⟩, neg_zero]
  exact Cartan.zero_mem

/-- The compact Cartan is its own centralizer, inside the actual compact algebra. -/
theorem self_centralizer (x : Compact) :
    (∀ h : Cartan, ⁅x,embedding h⁆ = 0) ↔ x ∈ compactCartan := by
  constructor
  · intro hx
    obtain ⟨k,hk,p,hp,he⟩ := x.property
    have hb (h : Cartan) : block (-⁅p,(h : Algebra)⁆) ⁅k,(h : Algebra)⁆ = 0 := by
      have hh := congrArg Subtype.val (hx h)
      change ⁅x.val,block 0 h⁆ = 0 at hh
      rw [he, block_lie] at hh
      simpa only [lie_zero, zero_sub, add_zero] using hh
    have hkC : k ∈ Cartan := mem_cartan_of_commutes k fun h => (block_eq_zero.mp (hb h)).2
    have hpC : p ∈ Cartan := mem_cartan_of_commutes p fun h =>
      neg_eq_zero.mp (block_eq_zero.mp (hb h)).1
    have hk0 : k = 0 := by
      have hfixed := cartan_dagger_fixed hkC
      have hskew : dagger k = -k := hk
      have htwo : (2 : ℝ) • k = 0 := by rw [hfixed] at hskew; module
      exact (smul_eq_zero.mp htwo).resolve_left (by norm_num)
    refine ⟨⟨p,hpC⟩, ?_⟩
    apply Subtype.ext
    change block 0 p = x.val
    rw [he, hk0]
  · rintro ⟨h,rfl⟩ k
    rw [← embedding.map_lie]
    exact (congrArg embedding (trivial_lie_zero Cartan Cartan h k)).trans embedding.map_zero

/-- The same subalgebra inside the genuine canonical tangent Lie algebra. -/
def tangentEmbedding : Cartan →ₗ⁅ℝ⁆ E8GeckCompactTangent.Tangent :=
  E8GeckCompactTangent.compactEquiv.symm.toLieHom.comp embedding

theorem tangentEmbedding_injective : Function.Injective tangentEmbedding :=
  E8GeckCompactTangent.compactEquiv.symm.injective.comp embedding_injective

/-- The actual simple coroot generator agrees with the block construction. -/
theorem embedding_generator (i : base.support) :
    embedding (generators.h' i) = compactCartanGenerator i := rfl

/-- The other axis of a compact simple-root plane. -/
def compactSymmetricGenerator (i : base.support) : Compact :=
  element 0 (generators.e i + generators.f i) skewAlgebra.zero_mem (generator_controls i).2.1

/-- The first axis rotates toward the imaginary symmetric axis, with the Cartan sign. -/
theorem bracket_skew (i j : base.support) :
    ⁅compactCartanGenerator i,compactSkewGenerator j⁆ =
      (generators.A j i : ℝ) • compactSymmetricGenerator j := by
  apply Subtype.ext
  change ⁅block 0 (generators.h i),block (generators.e j-generators.f j) 0⁆ =
    (generators.A j i : ℝ) • block 0 (generators.e j+generators.f j)
  rw [block_lie, ← block_smul]
  simp only [zero_lie, lie_zero, sub_zero, zero_add, smul_zero, lie_sub,
    generators.lie_h_e, generators.lie_h_f]
  congr 1
  simp only [Int.cast_smul_eq_zsmul, neg_smul, sub_neg_eq_add, smul_add]

/-- The second axis rotates with the opposite sign; this is an actual compact bracket. -/
theorem bracket_symmetric (i j : base.support) :
    ⁅compactCartanGenerator i,compactSymmetricGenerator j⁆ =
      -(generators.A j i : ℝ) • compactSkewGenerator j := by
  apply Subtype.ext
  change ⁅block 0 (generators.h i),block 0 (generators.e j+generators.f j)⁆ =
    -(generators.A j i : ℝ) • block (generators.e j-generators.f j) 0
  rw [block_lie, ← block_smul]
  simp only [zero_lie, lie_zero, zero_sub, add_zero, smul_zero, lie_add,
    generators.lie_h_e, generators.lie_h_f]
  congr 1
  simp only [Int.cast_smul_eq_zsmul, neg_smul, smul_sub]
  abel

#check embedding
#check compactCartan
assert_pure_kernel embedding
assert_pure_kernel compactCartan_dimension
assert_pure_kernel self_centralizer
assert_pure_kernel bracket_skew
assert_pure_kernel bracket_symmetric
#print axioms self_centralizer
#print axioms compactCartan_dimension
#print axioms bracket_symmetric
end PhysProof.E8GeckCompactCartan
