import PhysProof.Physics.Quantum.GridNestedReduction

/-!
# Embedding a finite region state in the actual grid

A normalized ket on a region and one on its exterior determine a normalized
grid vector. Its actual reduction is the pure region ket. This lets finite
entanglement examples test the grid reduction without expanding all exterior
configurations.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

/-- Change the finite coordinates of a normalized ket. -/
def reindexKet {α β : Type*} [Fintype α] [Fintype β]
    (e : α ≃ β) (ψ : Ket β) : Ket α where
  vec := fun x => ψ.vec (e x)
  normalized' := by
    rw [e.sum_comp (fun x => ‖ψ.vec x‖ ^ 2)]
    exact ψ.normalized'

/-- A product across a chosen grid cut, with arbitrary states on its two sides. -/
def regionProductState (A : Finset (Vertex L))
    (ψ : Ket (RegionConfiguration q A)) (ξ : Ket (RegionConfiguration q Aᶜ)) :
    State L q := WithLp.toLp 2 (reindexKet (configurationEquiv A).symm (ψ.prod ξ)).vec

@[simp] theorem regionProductState_norm (A : Finset (Vertex L))
    (ψ : Ket (RegionConfiguration q A)) (ξ : Ket (RegionConfiguration q Aᶜ)) :
    ‖regionProductState A ψ ξ‖ = 1 := by
  have h : ‖regionProductState A ψ ξ‖ ^ 2 = 1 := by
    rw [EuclideanSpace.norm_sq_eq]
    exact (reindexKet (configurationEquiv A).symm (ψ.prod ξ)).normalized'
  nlinarith [norm_nonneg (regionProductState A ψ ξ)]

theorem splitKet_regionProductState (A : Finset (Vertex L))
    (ψ : Ket (RegionConfiguration q A)) (ξ : Ket (RegionConfiguration q Aᶜ)) :
    splitKet (regionProductState A ψ ξ) (regionProductState_norm A ψ ξ) A = ψ.prod ξ := by
  apply Ket.ext
  intro p
  change (ψ.prod ξ).vec ((configurationEquiv A).symm (configurationEquiv A p)) = _
  simp [Ket.apply]

theorem reducedMState_regionProductState (A : Finset (Vertex L))
    (ψ : Ket (RegionConfiguration q A)) (ξ : Ket (RegionConfiguration q Aᶜ)) :
    reducedMState (regionProductState A ψ ξ) (regionProductState_norm A ψ ξ) A =
      MState.pure ψ := by
  rw [reducedMState_eq_traceRight, splitKet_regionProductState,
    MState.pure_prod_pure, MState.traceRight_prod_eq]

/-- The finite nested state is the actual reduction of the embedded grid vector. -/
theorem nestedReducedMState_regionProductState {S A : Finset (Vertex L)}
    (hSA : S ⊆ A)
    (ψ : Ket (RegionConfiguration q S × RegionConfiguration q (A \ S)))
    (ξ : Ket (RegionConfiguration q Aᶜ)) :
    nestedReducedMState
      (regionProductState A (reindexKet (regionSplitEquiv hSA).symm ψ) ξ)
      (regionProductState_norm A _ ξ) hSA = MState.pure ψ := by
  unfold nestedReducedMState
  rw [reducedMState_regionProductState]
  apply MState.ext_m
  ext x y
  change ψ.vec ((regionSplitEquiv hSA).symm (regionSplitEquiv hSA x)) *
    star (ψ.vec ((regionSplitEquiv hSA).symm (regionSplitEquiv hSA y))) = _
  simp [Ket.apply]

example (A : Finset (Vertex 2))
    (ψ : Ket (RegionConfiguration 2 A)) (ξ : Ket (RegionConfiguration 2 Aᶜ)) :
    vonNeumannEntropy (regionProductState A ψ ξ) A = 0 := by
  rw [vonNeumannEntropy_eq_library _ (regionProductState_norm A ψ ξ),
    reducedMState_regionProductState, Sᵥₙ_of_pure_zero]

#check reindexKet
#check regionProductState
assert_pure_kernel regionProductState_norm
assert_pure_kernel splitKet_regionProductState
assert_pure_kernel reducedMState_regionProductState
assert_pure_kernel nestedReducedMState_regionProductState
end PhysProof.GridQuantumState
