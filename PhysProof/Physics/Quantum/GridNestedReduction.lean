import PhysProof.Physics.Quantum.GridLocalSupport
import PhysProof.Physics.Quantum.LocalEntropyChange

/-!
# Nested reductions of an actual grid state

Splitting a region into a smaller region and its remainder, then tracing out
the smaller region, gives the grid reduction on that remainder. The proof
reindexes the sum over the true exterior configurations. It supplies the
missing marginal bridge for the finite entropy-change bound; no area law
or gap-dependent entropy estimate is asserted.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ} {S A : Finset (Vertex L)}

/-- Configurations on a region split into configurations on a subset and its remainder. -/
def regionSplitEquiv (hSA : S ⊆ A) :
    RegionConfiguration q S × RegionConfiguration q (A \ S) ≃ RegionConfiguration q A where
  toFun p v := if h : v.val ∈ S then p.1 ⟨v.val, h⟩
    else p.2 ⟨v.val, Finset.mem_sdiff.mpr ⟨v.property, h⟩⟩
  invFun x := (restrictRegion hSA x,
    fun v => x ⟨v.val, (Finset.mem_sdiff.mp v.property).1⟩)
  left_inv p := by
    apply Prod.ext <;> funext v
    · simp [restrictRegion, v.property]
    · simp [(Finset.mem_sdiff.mp v.property).2]
  right_inv x := by
    funext v
    by_cases h : v.val ∈ S <;> simp [h, restrictRegion]

/-- The exterior of the remainder consists of the removed sites and the original exterior. -/
def nestedExteriorEquiv (hSA : S ⊆ A) :
    RegionConfiguration q S × RegionConfiguration q Aᶜ ≃
      RegionConfiguration q (A \ S)ᶜ where
  toFun p v := if h : v.val ∈ S then p.1 ⟨v.val, h⟩
    else p.2 ⟨v.val, Finset.mem_compl.mpr (fun ha =>
      Finset.mem_compl.mp v.property (Finset.mem_sdiff.mpr ⟨ha, h⟩))⟩
  invFun x := (fun v => x ⟨v.val, Finset.mem_compl.mpr (fun h =>
      (Finset.mem_sdiff.mp h).2 v.property)⟩,
    fun v => x ⟨v.val, Finset.mem_compl.mpr (fun h =>
      Finset.mem_compl.mp v.property (Finset.mem_sdiff.mp h).1)⟩)
  left_inv p := by
    apply Prod.ext <;> funext v
    · simp [v.property]
    · have hn : v.val ∉ S := fun hs => Finset.mem_compl.mp v.property (hSA hs)
      simp [hn]
  right_inv x := by
    funext v
    by_cases h : v.val ∈ S <;> simp [h]

theorem joinConfigurations_nested (hSA : S ⊆ A)
    (x : RegionConfiguration q S) (y : RegionConfiguration q (A \ S))
    (z : RegionConfiguration q Aᶜ) :
    joinConfigurations A (regionSplitEquiv hSA (x, y)) z =
      joinConfigurations (A \ S) y (nestedExteriorEquiv hSA (x, z)) := by
  classical
  funext v
  by_cases hs : v ∈ S
  · have ha := hSA hs
    simp [joinConfigurations, regionSplitEquiv, nestedExteriorEquiv, hs, ha]
  · by_cases ha : v ∈ A <;>
      simp [joinConfigurations, regionSplitEquiv, nestedExteriorEquiv, hs, ha]

/-- The actual region density matrix, relabeled by subset and remainder configurations. -/
def nestedReducedMState (Ω : State L q) (hΩ : ‖Ω‖ = 1) (hSA : S ⊆ A) :
    MState (RegionConfiguration q S × RegionConfiguration q (A \ S)) :=
  (reducedMState Ω hΩ A).relabel (regionSplitEquiv hSA)

/-- Partial trace of a nested region reduction is the original reduction on the remainder. -/
theorem nestedReducedMState_traceLeft (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (hSA : S ⊆ A) :
    (nestedReducedMState Ω hΩ hSA).traceLeft = reducedMState Ω hΩ (A \ S) := by
  classical
  apply MState.ext_m
  ext y w
  change (∑ x : RegionConfiguration q S, ∑ z : RegionConfiguration q Aᶜ,
    Ω (joinConfigurations A (regionSplitEquiv hSA (x, y)) z) *
      star (Ω (joinConfigurations A (regionSplitEquiv hSA (x, w)) z))) =
    ∑ t : RegionConfiguration q (A \ S)ᶜ,
      Ω (joinConfigurations (A \ S) y t) * star (Ω (joinConfigurations (A \ S) w t))
  simp only [joinConfigurations_nested]
  simpa only [Fintype.sum_prod_type] using (nestedExteriorEquiv (q := q) hSA).sum_comp
    (fun t => Ω (joinConfigurations (A \ S) y t) * star (Ω (joinConfigurations (A \ S) w t)))

theorem nestedReducedMState_entropy (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (hSA : S ⊆ A) : Sᵥₙ (nestedReducedMState Ω hΩ hSA) = vonNeumannEntropy Ω A :=
  Sᵥₙ_relabel _ _

/-- Equal actual reductions on the untouched remainder bound entropy change on the larger region. -/
theorem abs_grid_entropy_sub_le_of_remainder_eq (Ω Ψ : State L q)
    (hΩ : ‖Ω‖ = 1) (hΨ : ‖Ψ‖ = 1) (hSA : S ⊆ A)
    (h : reducedMState Ω hΩ (A \ S) = reducedMState Ψ hΨ (A \ S)) :
    |vonNeumannEntropy Ω A - vonNeumannEntropy Ψ A| ≤
      2 * (S.card * Real.log q) := by
  have hm : (nestedReducedMState Ω hΩ hSA).traceLeft =
      (nestedReducedMState Ψ hΨ hSA).traceLeft := by
    rw [nestedReducedMState_traceLeft, nestedReducedMState_traceLeft, h]
  have he := LocalEntropyChange.abs_entropy_sub_le_of_marginal_eq
    (nestedReducedMState Ω hΩ hSA) (nestedReducedMState Ψ hΨ hSA) hm
  simpa [nestedReducedMState_entropy, RegionConfiguration, Fintype.card_fun,
    Real.log_pow] using he

example (Ω Ψ : State 2 2) (hΩ : ‖Ω‖ = 1) (hΨ : ‖Ψ‖ = 1)
    (h : reducedMState Ω hΩ ({(0, 0), (0, 1)} \ {(0, 0)}) =
      reducedMState Ψ hΨ ({(0, 0), (0, 1)} \ {(0, 0)})) :
    |vonNeumannEntropy Ω {(0, 0), (0, 1)} -
      vonNeumannEntropy Ψ {(0, 0), (0, 1)}| ≤ 2 * Real.log 2 := by
  simpa using abs_grid_entropy_sub_le_of_remainder_eq Ω Ψ hΩ hΨ
    (by decide : ({(0, 0)} : Finset (Vertex 2)) ⊆ {(0, 0), (0, 1)}) h

#check regionSplitEquiv
#check nestedExteriorEquiv
#check nestedReducedMState
#check nestedReducedMState_traceLeft
#check abs_grid_entropy_sub_le_of_remainder_eq
assert_pure_kernel joinConfigurations_nested
assert_pure_kernel nestedReducedMState_traceLeft
assert_pure_kernel nestedReducedMState_entropy
assert_pure_kernel abs_grid_entropy_sub_le_of_remainder_eq
end PhysProof.GridQuantumState
