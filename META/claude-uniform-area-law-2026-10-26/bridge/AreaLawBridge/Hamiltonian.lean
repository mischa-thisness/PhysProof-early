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

/-- The PhysProof edge sum, reindexed along `forwardEdgeEquiv`, is the sum over
TNLean's lexicographically oriented edges. -/
theorem sum_forwardEdgeEquiv (he : PhysProof.GridQuantumState.Edge L → Operator L q) :
    (∑ e : TNLean.PEPS.Edge (TNLean.PEPS.squareLatticeGraph L L), he (forwardEdgeEquiv L e)) =
      ∑ e : PhysProof.GridQuantumState.Edge L, he e :=
  Equiv.sum_comp (forwardEdgeEquiv L) he

/-- A PhysProof grid Hamiltonian, as a TNLean open-square Hamiltonian with the
same site terms and the edge terms reindexed by `forwardEdgeEquiv`. -/
noncomputable def toSquareHamiltonian {J : ℝ} (hv : Vertex L → Operator L q)
    (he : PhysProof.GridQuantumState.Edge L → Operator L q)
    (hH : IsGridHamiltonian J hv he) :
    TNLean.PEPS.Approximation.SquareHamiltonian L q J where
  siteTerm := hv
  edgeTerm e := he (forwardEdgeEquiv L e)
  site_supported v := by
    have h := supportedOperators_of_supportedOn (hH.1 v).1
    rwa [Finset.coe_singleton] at h
  edge_supported e := by
    have h := supportedOperators_of_supportedOn (hH.2.1 (forwardEdgeEquiv L e)).1
    rwa [EdgeSites, Finset.coe_insert, Finset.coe_singleton, forwardEdgeEquiv_val] at h
  site_norm_le v := by
    rw [← opNorm_eq_norm]
    exact (hH.1 v).2
  edge_norm_le e := by
    rw [← opNorm_eq_norm]
    exact (hH.2.1 (forwardEdgeEquiv L e)).2
  hermitian := by
    rw [sum_forwardEdgeEquiv]
    exact hH.2.2

/-- The transported Hamiltonian has the same total operator. -/
theorem toSquareHamiltonian_operator {J : ℝ} (hv : Vertex L → Operator L q)
    (he : PhysProof.GridQuantumState.Edge L → Operator L q)
    (hH : IsGridHamiltonian J hv he) :
    (toSquareHamiltonian hv he hH).operator = Hamiltonian hv he := by
  unfold TNLean.PEPS.Approximation.SquareHamiltonian.operator Hamiltonian
  show (∑ v, hv v) + ∑ e, he (forwardEdgeEquiv L e) = _
  rw [sum_forwardEdgeEquiv]

/-- PhysProof's ground-state and gap hypotheses make the transported Hamiltonian
gapped in TNLean's sense. -/
theorem toSquareHamiltonian_isGappedGroundState {J Δ E₀ : ℝ}
    (hv : Vertex L → Operator L q) (he : PhysProof.GridQuantumState.Edge L → Operator L q)
    (hH : IsGridHamiltonian J hv he) {Ω : State L q}
    (hU : UniqueGround (Hamiltonian hv he) Ω E₀)
    (hG : FullSystemGap (Hamiltonian hv he) Ω E₀ Δ) :
    (toSquareHamiltonian hv he hH).IsGappedGroundState E₀ Ω Δ := by
  unfold TNLean.PEPS.Approximation.SquareHamiltonian.IsGappedGroundState
  rw [toSquareHamiltonian_operator]
  exact isGappedGroundState_of_uniqueGround hH.2.2 hU hG

end AreaLawBridge
