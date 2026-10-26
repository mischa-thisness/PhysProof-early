/-
Entropy conventions: PhysProof's coefficient-matrix entropy equals QICLean's
finite-product regional entropy used by TNLean.
-/
import PhysProofMirror.GridState
import QICLean.Entropy.FiniteProduct

namespace AreaLawBridge

open PhysProof.GridQuantumState

variable {L q : ℕ}

/-- PhysProof's reduced-matrix entropy is TNLean's regional entropy. -/
theorem vonNeumannEntropy_eq_finiteProduct (Ω : State L q) (A : Finset (Vertex L)) :
    PhysProof.GridQuantumState.vonNeumannEntropy Ω A =
      FiniteProduct.entropy (fun _ : Vertex L ↦ Fin q) Ω A := by
  sorry

end AreaLawBridge
