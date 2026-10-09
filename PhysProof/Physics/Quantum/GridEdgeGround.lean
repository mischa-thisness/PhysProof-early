/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridLocalSupport

/-!
# A gapped grid Hamiltonian after a gate on one edge

Apply an arbitrary unitary supported on one edge to the product Hamiltonian.
The two affected onsite terms become a single edge term, with norm at most two.
All other onsite terms are unchanged. The unique ground state and unit gap
transport exactly. No claim that every such gate creates entanglement is made.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

theorem SupportedOn.sum {ι : Type*} (s : Finset ι) (f : ι → Operator L q)
    (A : Finset (Vertex L)) (h : ∀ i ∈ s, SupportedOn (f i) A) :
    SupportedOn (∑ i ∈ s, f i) A := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using SupportedOn.zero (q := q) A
  | @insert i s hi ih =>
    rw [Finset.sum_insert hi]
    exact (h i (Finset.mem_insert_self i s)).add
      (ih (fun j hj => h j (Finset.mem_insert_of_mem hj)))

theorem opNorm_sum_le {ι : Type*} (s : Finset ι) (f : ι → Operator L q) :
    opNorm (∑ i ∈ s, f i) ≤ ∑ i ∈ s, opNorm (f i) := by
  simp only [opNorm, asMap, map_sum]
  exact norm_sum_le _ _

theorem conjugateHamiltonian_sum {ι : Type*} (s : Finset ι) (f : ι → Operator L q)
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) :
    conjugateHamiltonian U (∑ i ∈ s, f i) = ∑ i ∈ s, conjugateHamiltonian U (f i) := by
  simp only [conjugateHamiltonian, Finset.mul_sum, Finset.sum_mul]

/-- Retain the original onsite terms away from the chosen edge. -/
def edgeDressedOnsite (c : Configuration L q) (e : Edge L) (v : Vertex L) :
    Operator L q := if v ∈ EdgeSites e then 0 else productOnsite c v

/-- Combine the affected onsite terms into one conjugated edge term. -/
def edgeDressedInteraction (c : Configuration L q) (e : Edge L)
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (f : Edge L) : Operator L q :=
  if f = e then conjugateHamiltonian U (∑ v ∈ EdgeSites e, productOnsite c v) else 0

theorem edgeDressed_total (c : Configuration L q) (e : Edge L)
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (hU : SupportedOn U.val (EdgeSites e)) :
    Hamiltonian (edgeDressedOnsite c e) (edgeDressedInteraction c e U) =
      conjugateHamiltonian U (productHamiltonian c) := by
  classical
  simp only [Hamiltonian, edgeDressedInteraction, Finset.sum_ite_eq', Finset.mem_univ,
    if_true, productHamiltonian, Finset.sum_const_zero, add_zero, conjugateHamiltonian_sum]
  have houtside : ∀ v, v ∉ EdgeSites e →
      conjugateHamiltonian U (productOnsite c v) = productOnsite c v := by
    intro v hv
    apply conjugateHamiltonian_eq_of_disjoint U _ (productOnsite_supported c v) hU
    simpa using hv
  have hp := Finset.sum_filter_not_add_sum_filter Finset.univ
    (fun v => v ∈ EdgeSites e) (fun v => conjugateHamiltonian U (productOnsite c v))
  simp only [Finset.filter_mem_eq_inter, Finset.univ_inter] at hp
  rw [← hp]
  congr 1
  simp only [edgeDressedOnsite, Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro v _
  by_cases hv : v ∈ EdgeSites e <;> simp [hv, houtside v]

theorem edgeDressed_isGrid (c : Configuration L q) (e : Edge L)
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (hU : SupportedOn U.val (EdgeSites e)) :
    IsGridHamiltonian 2 (edgeDressedOnsite c e) (edgeDressedInteraction c e U) := by
  classical
  refine ⟨?_, ?_, ?_⟩
  · intro v
    by_cases hv : v ∈ EdgeSites e
    · simp only [edgeDressedOnsite, hv, if_true]
      exact ⟨SupportedOn.zero _, by simp only [opNorm, asMap, map_zero, norm_zero]; norm_num⟩
    · simp only [edgeDressedOnsite, hv, if_false]
      exact ⟨productOnsite_supported c v, (productOnsite_norm_le c v).trans (by norm_num)⟩
  · intro f
    by_cases hf : f = e
    · subst f
      simp only [edgeDressedInteraction, if_true]
      constructor
      · apply SupportedOn.conjugateHamiltonian U _ hU
        apply SupportedOn.sum
        intro v hv
        exact (productOnsite_supported c v).mono (Finset.singleton_subset_iff.mpr hv)
      · rw [opNorm_conjugateHamiltonian]
        calc
          _ ≤ ∑ v ∈ EdgeSites e, opNorm (productOnsite c v) := opNorm_sum_le _ _
          _ ≤ ∑ _v ∈ EdgeSites e, (1 : ℝ) :=
            Finset.sum_le_sum (fun v _ => productOnsite_norm_le c v)
          _ = ((EdgeSites e).card : ℝ) := by simp
          _ ≤ 2 := by exact_mod_cast (Finset.card_le_two (a := e.val.1) (b := e.val.2))
    · simp only [edgeDressedInteraction, hf, if_false]
      exact ⟨SupportedOn.zero _, by simp only [opNorm, asMap, map_zero, norm_zero]; norm_num⟩
  · rw [edgeDressed_total c e U hU]
    exact conjugateHamiltonian_isHermitian U _ (productHamiltonian_isGrid c).2.2

/-- The dressed model has a unique normalized ground state and a unit full-system gap. -/
theorem edgeDressed_ground_gap (c : Configuration L q) (e : Edge L)
    (U : Matrix.unitaryGroup (Configuration L q) ℂ) (hU : SupportedOn U.val (EdgeSites e)) :
    UniqueGround (Hamiltonian (edgeDressedOnsite c e) (edgeDressedInteraction c e U))
      (unitaryStateEquiv U (productGround c)) 0 ∧
    FullSystemGap (Hamiltonian (edgeDressedOnsite c e) (edgeDressedInteraction c e U))
      (unitaryStateEquiv U (productGround c)) 0 1 := by
  rw [edgeDressed_total c e U hU]
  exact ⟨UniqueGround.conjugate U _ _ _ (productHamiltonian_uniqueGround c),
    FullSystemGap.conjugate U _ _ _ _ (productHamiltonian_gap c)⟩

example : Nonempty (Edge 2) := ⟨⟨((0, 0), (1, 0)), Or.inl ⟨rfl, rfl⟩⟩⟩

example (c : Configuration 2 2) (e : Edge 2)
    (u : Matrix.unitaryGroup (RegionConfiguration 2 (EdgeSites e)) ℂ) :
    let U := liftLocalUnitary (EdgeSites e) u
    IsGridHamiltonian 2 (edgeDressedOnsite c e) (edgeDressedInteraction c e U) ∧
    UniqueGround (Hamiltonian (edgeDressedOnsite c e) (edgeDressedInteraction c e U))
      (unitaryStateEquiv U (productGround c)) 0 ∧
    FullSystemGap (Hamiltonian (edgeDressedOnsite c e) (edgeDressedInteraction c e U))
      (unitaryStateEquiv U (productGround c)) 0 1 := by
  dsimp only
  have hs : SupportedOn (liftLocalUnitary (EdgeSites e) u).val (EdgeSites e) := ⟨u.val, rfl⟩
  exact ⟨edgeDressed_isGrid c e _ hs, edgeDressed_ground_gap c e _ hs⟩

#check edgeDressedOnsite
#check edgeDressedInteraction
#check edgeDressed_ground_gap
assert_pure_kernel SupportedOn.sum
assert_pure_kernel opNorm_sum_le
assert_pure_kernel conjugateHamiltonian_sum
assert_pure_kernel edgeDressed_total
assert_pure_kernel edgeDressed_isGrid
assert_pure_kernel edgeDressed_ground_gap
end PhysProof.GridQuantumState
