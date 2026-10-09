import PhysProof.Physics.Quantum.GridRegionState
import PhysProof.Physics.Quantum.GridProductGround

/-!
# A Bell pair on an actual grid edge

Embed a Bell pair on two neighboring sites of a two-by-two qubit grid, with
all exterior sites in the zero basis state. The reduction on one endpoint
has entropy log 2, while the product reference has entropy zero. The result
checks the actual grid reduction through nested partial trace. A local gate
and a ground-state Hamiltonian for this vector are separate constructions.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState

/-- Evaluation is a bijection on configurations of a singleton region. -/
def singletonConfigurationEquiv {L q : ℕ} (A : Finset (Vertex L))
    (v : Vertex L) (hA : A = {v}) : RegionConfiguration q A ≃ Fin q where
  toFun x := x ⟨v, by simp [hA]⟩
  invFun i := fun _ => i
  left_inv x := by
    funext a
    have hv : a.val = v := by simpa [hA] using a.property
    have he : a = ⟨v, by simp [hA]⟩ := Subtype.ext hv
    rw [he]
  right_inv _ := rfl

/-- Reindexing the two factors commutes with tracing out the first factor. -/
theorem traceLeft_pure_reindexKet {α β γ δ : Type*}
    [Fintype α] [Fintype β] [Fintype γ] [Fintype δ]
    [DecidableEq α] [DecidableEq β] [DecidableEq γ] [DecidableEq δ]
    (e : α ≃ γ) (f : β ≃ δ) (ψ : Ket (γ × δ)) :
    (MState.pure (reindexKet (e.prodCongr f) ψ)).traceLeft =
      (MState.pure ψ).traceLeft.relabel f := by
  apply MState.ext_m
  ext x y
  change (∑ a : α, ψ.vec (e a, f x) * star (ψ.vec (e a, f y))) =
    ∑ c : γ, ψ.vec (c, f x) * star (ψ.vec (c, f y))
  exact e.sum_comp (fun c => ψ.vec (c, f x) * star (ψ.vec (c, f y)))

def bellEdge : Finset (Vertex 2) := {(0, 0), (0, 1)}
def bellFirst : Finset (Vertex 2) := {(0, 0)}
theorem bellFirst_subset : bellFirst ⊆ bellEdge := by decide

def bellNestedKet : Ket
    (RegionConfiguration 2 bellFirst × RegionConfiguration 2 (bellEdge \ bellFirst)) :=
  reindexKet
    ((singletonConfigurationEquiv bellFirst (0, 0) rfl).prodCongr
      (singletonConfigurationEquiv (bellEdge \ bellFirst) (0, 1) (by decide)))
    (Ket.MES (Fin 2))

def bellGridState : State 2 2 :=
  regionProductState bellEdge
    (reindexKet (regionSplitEquiv bellFirst_subset).symm bellNestedKet)
    (Ket.basis (fun _ => 0))

theorem bellGridState_norm : ‖bellGridState‖ = 1 := regionProductState_norm _ _ _

theorem bellGridState_reduction :
    reducedMState bellGridState bellGridState_norm (bellEdge \ bellFirst) =
      (MState.pure bellNestedKet).traceLeft := by
  rw [← nestedReducedMState_traceLeft _ _ bellFirst_subset]
  exact congrArg MState.traceLeft (nestedReducedMState_regionProductState
    bellFirst_subset bellNestedKet (Ket.basis (fun _ => 0)))

/-- One endpoint of the embedded Bell pair has entropy log 2. -/
theorem bellGridState_entropy :
    vonNeumannEntropy bellGridState {(0, 1)} = Real.log 2 := by
  have hs : bellEdge \ bellFirst = {(0, 1)} := by decide
  rw [← hs, vonNeumannEntropy_eq_library _ bellGridState_norm, bellGridState_reduction]
  unfold bellNestedKet
  rw [traceLeft_pure_reindexKet, Sᵥₙ_relabel, Sᵥₙ_of_partial_eq,
    traceRight_pure_MES, MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform,
    Finset.card_univ]
  norm_num

/-- The actual grid entropy distinguishes a Bell pair from the product reference. -/
theorem bellGridState_nonzero_change :
    vonNeumannEntropy bellGridState {(0, 1)} -
      vonNeumannEntropy (productGround (fun _ : Vertex 2 => (0 : Fin 2))) {(0, 1)} =
        Real.log 2 ∧ 0 < Real.log 2 := by
  rw [bellGridState_entropy, vonNeumannEntropy_productGround, sub_zero]
  exact ⟨rfl, Real.log_pos (by norm_num)⟩

example : ‖bellGridState‖ = 1 ∧ 0 < vonNeumannEntropy bellGridState {(0, 1)} := by
  rw [bellGridState_entropy]
  exact ⟨bellGridState_norm, Real.log_pos (by norm_num)⟩

#check singletonConfigurationEquiv
#check bellGridState
assert_pure_kernel traceLeft_pure_reindexKet
assert_pure_kernel bellGridState_norm
assert_pure_kernel bellGridState_reduction
assert_pure_kernel bellGridState_entropy
assert_pure_kernel bellGridState_nonzero_change
end PhysProof.GridQuantumState
