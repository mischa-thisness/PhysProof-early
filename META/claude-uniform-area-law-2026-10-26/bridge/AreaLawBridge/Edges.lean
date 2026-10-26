/-
Edge conventions: TNLean orients each square-lattice edge by the lexicographic
order of its endpoints; PhysProof uses forward (right/up) edges. They agree.
-/
import PhysProofMirror.GridState
import TNLean.PEPS.SquareLatticeGraph

namespace AreaLawBridge

open PhysProof.GridQuantumState

/-- TNLean's lexicographically oriented edges of the square lattice are
PhysProof's forward edges, with the same ordered endpoint pair. -/
def forwardEdgeEquiv (L : ℕ) :
    TNLean.PEPS.Edge (TNLean.PEPS.squareLatticeGraph L L) ≃ PhysProof.GridQuantumState.Edge L :=
  sorry

/-- The equivalence keeps the ordered endpoint pair. -/
theorem forwardEdgeEquiv_val {L : ℕ}
    (e : TNLean.PEPS.Edge (TNLean.PEPS.squareLatticeGraph L L)) :
    (forwardEdgeEquiv L e).val = e.val := by
  sorry

end AreaLawBridge
