/-
Gap conventions: PhysProof's `UniqueGround` and `FullSystemGap` give TNLean's
`Matrix.IsGappedGroundState` for a Hermitian Hamiltonian.
-/
import PhysProofMirror.GridState
import TNLean.Algebra.GappedGroundState

namespace AreaLawBridge

open PhysProof.GridQuantumState

variable {L q : ℕ}

/-- PhysProof's ground-state and full-system-gap hypotheses imply TNLean's
gapped-ground-state predicate. Only the norm, the eigen-equation and the gap
inequality are used. -/
theorem isGappedGroundState_of_uniqueGround {H : Operator L q} {Ω : State L q}
    {E₀ Δ : ℝ} (hH : H.IsHermitian) (hU : UniqueGround H Ω E₀)
    (hG : FullSystemGap H Ω E₀ Δ) :
    Matrix.IsGappedGroundState H E₀ Ω Δ := by
  sorry

end AreaLawBridge
