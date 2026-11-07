/-
Edge conventions: TNLean orients each square-lattice edge by the lexicographic
order of its endpoints; PhysProof uses forward (right/up) edges. They agree.
-/
import PhysProofMirror.GridState
import TNLean.PEPS.SquareLatticeGraph

namespace AreaLawBridge

open PhysProof.GridQuantumState

/-- In the lexicographic order on the open square, an ordered adjacent pair is
exactly a PhysProof forward pair. TNLean's `Edge` order on `SquareLatticeVertex`
is this lexicographic order (`instLinearOrderSquareLatticeVertex`). -/
theorem toLex_lt_and_adj_iff_forwardAdjacent {L : ℕ}
    (u v : TNLean.PEPS.SquareLatticeVertex L L) :
    (toLex u < toLex v ∧ (TNLean.PEPS.squareLatticeGraph L L).Adj u v) ↔
      ForwardAdjacent u v := by
  rw [Prod.Lex.toLex_lt_toLex]
  obtain ⟨⟨a, ha⟩, ⟨b, hb⟩⟩ := u
  obtain ⟨⟨c, hc⟩, ⟨d, hd⟩⟩ := v
  simp only [TNLean.PEPS.squareLatticeGraph, TNLean.PEPS.squareLatticeHorizontalNeighbor,
    TNLean.PEPS.squareLatticeVerticalNeighbor, ForwardAdjacent, Fin.mk.injEq,
    Fin.mk_lt_mk]
  omega

/-- TNLean's lexicographically oriented edges of the square lattice are
PhysProof's forward edges, with the same ordered endpoint pair. -/
def forwardEdgeEquiv (L : ℕ) :
    TNLean.PEPS.Edge (TNLean.PEPS.squareLatticeGraph L L) ≃ PhysProof.GridQuantumState.Edge L where
  toFun e := ⟨e.1, (toLex_lt_and_adj_iff_forwardAdjacent e.1.1 e.1.2).mp e.2⟩
  invFun e := ⟨e.1, (toLex_lt_and_adj_iff_forwardAdjacent e.1.1 e.1.2).mpr e.2⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- The equivalence keeps the ordered endpoint pair. -/
@[simp] theorem forwardEdgeEquiv_val {L : ℕ}
    (e : TNLean.PEPS.Edge (TNLean.PEPS.squareLatticeGraph L L)) :
    (forwardEdgeEquiv L e).val = e.val := rfl

end AreaLawBridge
