/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridUnitaryGround

/-!
# Tracking support under local conjugation

Support can be enlarged by extending a local matrix with identity on the
additional sites. Disjoint supported operators commute. Consequently a
local unitary changes only terms whose support meets its region, preserves
each term's norm, and enlarges support at most to the union of the two regions.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ} {S T : Finset (Vertex L)}

/-- Restriction between nested regions. -/
def restrictRegion (hST : S ⊆ T) (x : RegionConfiguration q T) :
    RegionConfiguration q S := fun v => x ⟨v.val, hST v.property⟩

/-- Extend a matrix to a larger region by identity on the added sites. -/
def liftWithin (hST : S ⊆ T)
    (a : Matrix (RegionConfiguration q S) (RegionConfiguration q S) ℂ) :
    Matrix (RegionConfiguration q T) (RegionConfiguration q T) ℂ := fun x y =>
  if ∀ v : {v // v ∈ T}, v.val ∉ S → x v = y v then
    a (restrictRegion hST x) (restrictRegion hST y)
  else 0

/-- Extending first within a region and then to the grid gives the original extension. -/
theorem liftLocal_liftWithin (hST : S ⊆ T)
    (a : Matrix (RegionConfiguration q S) (RegionConfiguration q S) ℂ) :
    liftLocal T (liftWithin hST a) = liftLocal S a := by
  classical
  ext x y
  have hsplit : (∀ v, v ∉ S → x v = y v) ↔
      (∀ v, v ∉ T → x v = y v) ∧
      (∀ v : {v // v ∈ T}, v.val ∉ S → x v.val = y v.val) := by
    constructor
    · intro h
      exact ⟨fun v hv => h v (fun hs => hv (hST hs)), fun v hv => h v.val hv⟩
    · rintro ⟨hT, hwithin⟩ v hvS
      by_cases hvT : v ∈ T
      · exact hwithin ⟨v, hvT⟩ hvS
      · exact hT v hvT
  simp only [liftLocal, liftWithin, hsplit]
  split_ifs <;> simp_all
  rfl

/-- A containing region is also a support. No nonempty-exterior assumption is needed. -/
theorem SupportedOn.mono {H : Operator L q} (hH : SupportedOn H S) (hST : S ⊆ T) :
    SupportedOn H T := by
  obtain ⟨a, rfl⟩ := hH
  exact ⟨liftWithin hST a, (liftLocal_liftWithin hST a).symm⟩

/-- Operators supported on disjoint regions commute. -/
theorem SupportedOn.commute_of_disjoint {H K : Operator L q}
    (hH : SupportedOn H S) (hK : SupportedOn K T) (hST : Disjoint S T) :
    Commute H K := by
  classical
  apply hH.commute_compl (hK.mono _)
  intro v hv
  exact Finset.mem_compl.mpr (fun hs => Finset.disjoint_left.mp hST hs hv)

/-- Zero has every region as a support. -/
theorem SupportedOn.zero (A : Finset (Vertex L)) : SupportedOn (0 : Operator L q) A :=
  ⟨0, (liftLocal_zero A).symm⟩

/-- Addition retains a common support. -/
theorem SupportedOn.add {H K : Operator L q}
    (hH : SupportedOn H S) (hK : SupportedOn K S) : SupportedOn (H + K) S := by
  obtain ⟨a, rfl⟩ := hH
  obtain ⟨b, rfl⟩ := hK
  exact ⟨a + b, (liftLocal_add S a b).symm⟩

/-- Multiplication enlarges support at most to the union. -/
theorem SupportedOn.mul_union {H K : Operator L q}
    (hH : SupportedOn H S) (hK : SupportedOn K T) : SupportedOn (H * K) (S ∪ T) := by
  classical
  exact (hH.mono Finset.subset_union_left).mul (hK.mono Finset.subset_union_right)

/-- Conjugation by a supported unitary enlarges support at most to the union. -/
theorem SupportedOn.conjugateHamiltonian_union
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q)
    (hH : SupportedOn H S) (hU : SupportedOn U.val T) :
    SupportedOn (GridQuantumState.conjugateHamiltonian U H) (S ∪ T) := by
  classical
  exact SupportedOn.conjugateHamiltonian U H (hU.mono Finset.subset_union_right)
    (hH.mono Finset.subset_union_left)

/-- A unitary supported away from a term leaves the term exactly unchanged. -/
theorem conjugateHamiltonian_eq_of_disjoint
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q)
    (hH : SupportedOn H S) (hU : SupportedOn U.val T) (hST : Disjoint S T) :
    conjugateHamiltonian U H = H := by
  have hc := hU.commute_of_disjoint hH hST.symm
  change U.val * H * star U.val = H
  rw [hc.eq, mul_assoc, U.property.2, mul_one]

open scoped Matrix.Norms.L2Operator in
/-- Unitary conjugation preserves the actual operator norm of a grid matrix. -/
theorem opNorm_conjugateHamiltonian
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q) :
    opNorm (conjugateHamiltonian U H) = opNorm H := by
  change ‖U.val * H * star U.val‖ = ‖H‖
  rw [CStarRing.norm_mul_mem_unitary _ (Unitary.star_mem U.property),
    CStarRing.norm_mem_unitary_mul _ U.property]

example (H K : Operator 2 2)
    (hH : SupportedOn H {(0, 0)}) (hK : SupportedOn K {(1, 1)}) : Commute H K := by
  apply hH.commute_of_disjoint hK
  decide

#check restrictRegion
#check liftWithin
#check SupportedOn.conjugateHamiltonian_union
assert_pure_kernel liftLocal_liftWithin
assert_pure_kernel SupportedOn.mono
assert_pure_kernel SupportedOn.commute_of_disjoint
assert_pure_kernel SupportedOn.zero
assert_pure_kernel SupportedOn.add
assert_pure_kernel SupportedOn.mul_union
assert_pure_kernel SupportedOn.conjugateHamiltonian_union
assert_pure_kernel conjugateHamiltonian_eq_of_disjoint
assert_pure_kernel opNorm_conjugateHamiltonian
end PhysProof.GridQuantumState
