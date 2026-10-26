/-
Hamiltonian conventions: a PhysProof grid Hamiltonian is a TNLean open-square
Hamiltonian with the same total operator.
-/
import AreaLawBridge.Support
import AreaLawBridge.Gap
import AreaLawBridge.Edges
import TNLean.PEPS.Approximation.Basic

open scoped Matrix.Norms.L2Operator

namespace AreaLawBridge

open PhysProof.GridQuantumState

variable {L q : ℕ}

/-- A PhysProof grid Hamiltonian, as a TNLean open-square Hamiltonian with the
same site terms and the edge terms reindexed by `forwardEdgeEquiv`. -/
noncomputable def toSquareHamiltonian {J : ℝ} (hv : Vertex L → Operator L q)
    (he : PhysProof.GridQuantumState.Edge L → Operator L q)
    (hH : IsGridHamiltonian J hv he) :
    TNLean.PEPS.Approximation.SquareHamiltonian L q J :=
  sorry

/-- The transported Hamiltonian has the same total operator. -/
theorem toSquareHamiltonian_operator {J : ℝ} (hv : Vertex L → Operator L q)
    (he : PhysProof.GridQuantumState.Edge L → Operator L q)
    (hH : IsGridHamiltonian J hv he) :
    (toSquareHamiltonian hv he hH).operator = Hamiltonian hv he := by
  sorry

/-- PhysProof's ground-state and gap hypotheses make the transported Hamiltonian
gapped in TNLean's sense. -/
theorem toSquareHamiltonian_isGappedGroundState {J Δ E₀ : ℝ}
    (hv : Vertex L → Operator L q) (he : PhysProof.GridQuantumState.Edge L → Operator L q)
    (hH : IsGridHamiltonian J hv he) {Ω : State L q}
    (hU : UniqueGround (Hamiltonian hv he) Ω E₀)
    (hG : FullSystemGap (Hamiltonian hv he) Ω E₀ Δ) :
    (toSquareHamiltonian hv he hH).IsGappedGroundState E₀ Ω Δ := by
  sorry

end AreaLawBridge
