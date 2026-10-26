/-
Boundary conventions: PhysProof's ordered-crossing cut on the open grid counts
the same edges as TNLean's crossing lexicographic edges.
-/
import PhysProofMirror.GridAreaLaw
import TNLean.PEPS.RegionBlock.Basic
import TNLean.PEPS.SquareLatticeGraph

namespace AreaLawBridge

open PhysProof.GridQuantumState

/-- PhysProof's grid boundary is the number of crossing edges of TNLean's square
lattice graph. -/
theorem boundary_eq_card {L : ℕ} (A : Finset (Vertex L)) :
    PhysProof.GridAreaLaw.boundary A =
      (Fintype.card {e : TNLean.PEPS.Edge (TNLean.PEPS.squareLatticeGraph L L) //
        TNLean.PEPS.IsRegionBoundaryEdge A e} : ℝ) := by
  sorry

end AreaLawBridge
