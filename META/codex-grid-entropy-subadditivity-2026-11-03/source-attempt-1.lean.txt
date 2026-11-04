import PhysProof.Physics.Quantum.GridPureRegion

/-!
# Entropy subadditivity for disjoint grid regions

The actual reduced state on a disjoint union can be split into the two region
configuration spaces. Its two partial traces are the original region reductions,
so the proved finite-state entropy inequality gives `S(A ∪ B) ≤ S(A) + S(B)`.

Only normalization and disjointness are assumed. No pure-marginal, product-state,
Hamiltonian or gap premise is required. This leaf does not assert an overlapping-
region extension or an area-law bound.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

/-- Actual grid entropy is subadditive on two disjoint regions of a normalized state. -/
theorem vonNeumannEntropy_union_le_add (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) (hAB : Disjoint A B) :
    vonNeumannEntropy Ω (A ∪ B) ≤
      vonNeumannEntropy Ω A + vonNeumannEntropy Ω B := by
  have h := Sᵥₙ_subadditivity
    ((reducedMState Ω hΩ (A ∪ B)).relabel
      (regionPartitionEquiv A B (A ∪ B) hAB rfl))
  rw [Sᵥₙ_relabel, reducedMState_partition_traceRight,
    reducedMState_partition_traceLeft] at h
  exact h

-- Actual basis product states attain equality, including empty regions.
example (c : Configuration L q) (A B : Finset (Vertex L)) :
    vonNeumannEntropy (productGround c) (A ∪ B) =
      vonNeumannEntropy (productGround c) A +
        vonNeumannEntropy (productGround c) B := by
  simp

-- The empty-region endpoint genuinely instantiates the new inequality.
example (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    vonNeumannEntropy Ω A ≤
      vonNeumannEntropy Ω ∅ + vonNeumannEntropy Ω A := by
  simpa only [Finset.empty_union] using
    vonNeumannEntropy_union_le_add Ω hΩ ∅ A (by simp)

-- The actual Bell endpoint and its complement give strict inequality.
example :
    Disjoint ({(0, 1)} : Finset (Vertex 2)) ({(0, 1)} : Finset (Vertex 2))ᶜ ∧
    vonNeumannEntropy bellGridState
        (({(0, 1)} : Finset (Vertex 2)) ∪ ({(0, 1)} : Finset (Vertex 2))ᶜ) <
      vonNeumannEntropy bellGridState {(0, 1)} +
        vonNeumannEntropy bellGridState ({(0, 1)} : Finset (Vertex 2))ᶜ := by
  refine ⟨disjoint_compl_right, ?_⟩
  rw [Finset.union_compl, vonNeumannEntropy_univ _ bellGridState_norm,
    vonNeumannEntropy_compl _ bellGridState_norm, bellGridState_entropy]
  exact add_pos (Real.log_pos (by norm_num)) (Real.log_pos (by norm_num))

#check vonNeumannEntropy_union_le_add
assert_pure_kernel vonNeumannEntropy_union_le_add
#print axioms vonNeumannEntropy_union_le_add
end PhysProof.GridQuantumState
