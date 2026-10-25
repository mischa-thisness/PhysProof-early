import PhysProof.Algebra.LieGroup.E8RootSystem
import PhysProof.Algebra.LieGroup.E8SimpleBaseCertificate
import Mathlib.LinearAlgebra.RootSystem.BaseExists
import Mathlib.LinearAlgebra.RootSystem.CartanMatrix

/-!
# The eight concrete E8 simple roots form a base

Every actual root has integral coordinates of one sign in the eight explicit
simple roots. Together with their proved linear independence, this constructs
a root-system base and identifies its Cartan matrix with the concrete E8 matrix.
-/

noncomputable section
namespace PhysProof.E8SimpleBase
open Matrix E8FiniteRoots E8RootOrbitCertificate E8RootSystem E8SimpleBaseCertificate

def simpleIndex (i : Fin 8) : Root :=
  ⟨E8SimpleRootGeometry.roots i, simple_real_mem i⟩

theorem simpleIndex_injective : Function.Injective simpleIndex := by
  intro i j h
  apply E8SimpleRootGeometry.roots_linearIndependent.injective
  exact congrArg Subtype.val h

def simpleSet : Set Root := Set.range simpleIndex

theorem simple_linearIndepOn : LinearIndepOn ℝ pairing.root simpleSet := by
  rw [simpleSet, linearIndepOn_range_iff simpleIndex_injective]
  exact E8SimpleRootGeometry.roots_linearIndependent

theorem real_reconstruction (k : Fin 240) :
    realize (node k) = ∑ i : Fin 8, (coefficient k i : ℝ) • E8SimpleRootGeometry.roots i := by
  funext j
  simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
  simp_rw [← realize_simple, realize]
  rw [reconstruction]
  push_cast
  simp_rw [div_eq_mul_inv]
  rw [Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i _
  ring

theorem simple_mem_closure (i : Fin 8) :
    E8SimpleRootGeometry.roots i ∈ AddSubmonoid.closure (pairing.root '' simpleSet) := by
  apply AddSubmonoid.subset_closure
  exact ⟨simpleIndex i, ⟨i, rfl⟩, rfl⟩

theorem nonnegative_sum_mem (c : Fin 8 → ℤ) (hc : ∀ i, 0 ≤ c i) :
    (∑ i : Fin 8, (c i : ℝ) • E8SimpleRootGeometry.roots i) ∈
      AddSubmonoid.closure (pairing.root '' simpleSet) := by
  apply AddSubmonoid.sum_mem
  intro i _
  have h : ((c i).toNat : ℝ) = (c i : ℝ) := by
    exact_mod_cast Int.toNat_of_nonneg (hc i)
  rw [← h, Nat.cast_smul_eq_nsmul]
  exact AddSubmonoid.nsmul_mem _ (simple_mem_closure i) _

theorem root_mem_or_neg_mem (r : Root) :
    pairing.root r ∈ AddSubmonoid.closure (pairing.root '' simpleSet) ∨
    -pairing.root r ∈ AddSubmonoid.closure (pairing.root '' simpleSet) := by
  obtain ⟨X, hX, hx⟩ := Finset.mem_image.mp r.property
  obtain ⟨k, rfl⟩ := root_has_node hX
  have hr : pairing.root r = realize (node k) := hx.symm
  rw [hr, real_reconstruction]
  rcases same_sign k with hp | hn
  · exact Or.inl (nonnegative_sum_mem _ hp)
  · right
    have h := nonnegative_sum_mem (fun i => -coefficient k i)
      (by intro i; exact neg_nonneg.mpr (hn i))
    simpa only [Int.cast_neg, neg_smul, Finset.sum_neg_distrib] using h

/-- The base consists of the eight actual coordinate simple roots. -/
def base : pairing.Base :=
  RootPairing.Base.mk' pairing simpleSet simple_linearIndepOn root_mem_or_neg_mem

#check base

theorem mem_base_support (r : Root) : r ∈ base.support ↔ r ∈ simpleSet := by
  classical
  simp [base, RootPairing.Base.mk']

def baseIndex (i : Fin 8) : base.support :=
  ⟨simpleIndex i, (mem_base_support _).mpr ⟨i, rfl⟩⟩

theorem baseIndex_bijective : Function.Bijective baseIndex := by
  constructor
  · intro i j h
    exact simpleIndex_injective (congrArg Subtype.val h)
  · intro r
    obtain ⟨i, hi⟩ := (mem_base_support r.val).mp r.property
    exact ⟨i, Subtype.ext hi⟩

def baseEquiv : Fin 8 ≃ base.support := Equiv.ofBijective baseIndex baseIndex_bijective

theorem base_card : Fintype.card base.support = 8 := by
  classical
  exact (Fintype.card_congr baseEquiv).symm.trans (Fintype.card_fin 8)

theorem cartan_matrix (i j : Fin 8) :
    base.cartanMatrix (baseIndex i) (baseIndex j) = CartanMatrix.E₈ i j := by
  suffices h : (base.cartanMatrix (baseIndex i) (baseIndex j) : ℝ) =
      (CartanMatrix.E₈ i j : ℝ) by exact_mod_cast h
  have h := base.algebraMap_cartanMatrixIn_apply ℤ (baseIndex i) (baseIndex j)
  change (base.cartanMatrix (baseIndex i) (baseIndex j) : ℝ) =
    E8SimpleRootGeometry.roots i ⬝ᵥ E8SimpleRootGeometry.roots j at h
  rw [h, E8SimpleRootGeometry.root_dot_root]
  rfl

example : base.cartanMatrix (baseIndex 0) (baseIndex 2) = -1 := by
  rw [cartan_matrix]
  norm_num [CartanMatrix.E₈]

example : base.cartanMatrix (baseIndex 0) (baseIndex 1) = 0 := by
  rw [cartan_matrix]
  norm_num [CartanMatrix.E₈]

assert_pure_kernel simpleIndex
assert_pure_kernel simpleIndex_injective
assert_pure_kernel simple_linearIndepOn
assert_pure_kernel real_reconstruction
assert_pure_kernel simple_mem_closure
assert_pure_kernel nonnegative_sum_mem
assert_pure_kernel root_mem_or_neg_mem
assert_pure_kernel base
assert_pure_kernel mem_base_support
assert_pure_kernel baseIndex_bijective
assert_pure_kernel baseEquiv
assert_pure_kernel base_card
assert_pure_kernel cartan_matrix
#print axioms root_mem_or_neg_mem
#print axioms base
#print axioms cartan_matrix
end PhysProof.E8SimpleBase
