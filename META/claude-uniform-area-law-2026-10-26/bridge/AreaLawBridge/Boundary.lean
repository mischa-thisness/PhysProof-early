/-
Boundary conventions: PhysProof's ordered-crossing cut on the open grid counts
the same edges as TNLean's crossing lexicographic edges.
-/
import PhysProofMirror.GridAreaLaw
import TNLean.PEPS.RegionBlock.Basic
import TNLean.PEPS.SquareLatticeGraph

namespace AreaLawBridge

open PhysProof.GridQuantumState

/-- PhysProof's open-grid adjacency (a forward pair in either direction) is
TNLean's square-lattice adjacency (horizontal or vertical nearest neighbours). -/
theorem grid_adj_iff_squareLatticeGraph_adj {L : ℕ} (u v : Vertex L) :
    (PhysProof.GridAreaLaw.grid L).Adj u v ↔
      (TNLean.PEPS.squareLatticeGraph L L).Adj u v := by
  obtain ⟨⟨a, ha⟩, ⟨b, hb⟩⟩ := u
  obtain ⟨⟨c, hc⟩, ⟨d, hd⟩⟩ := v
  change (ForwardAdjacent _ _ ∨ ForwardAdjacent _ _) ↔
    (TNLean.PEPS.squareLatticeHorizontalNeighbor _ _ ∨
      TNLean.PEPS.squareLatticeVerticalNeighbor _ _)
  simp only [ForwardAdjacent, TNLean.PEPS.squareLatticeHorizontalNeighbor,
    TNLean.PEPS.squareLatticeVerticalNeighbor, Fin.mk.injEq]
  omega

/-- PhysProof's cut, written as the number of adjacent ordered pairs leaving `A`. -/
theorem boundary_eq_card_crossingPairs {L : ℕ} (A : Finset (Vertex L)) :
    PhysProof.GridAreaLaw.boundary A =
      (((A ×ˢ Aᶜ).filter
        (fun p : Vertex L × Vertex L => (PhysProof.GridAreaLaw.grid L).Adj p.1 p.2)).card : ℝ) := by
  unfold PhysProof.GridAreaLaw.boundary PhysProof.Targets.HolographicEntropyCone.cut
  rw [Finset.sum_product' (f := fun u v =>
    if (PhysProof.GridAreaLaw.grid L).Adj u v then (1 : ℝ) else 0) A Aᶜ |>.symm]
  rw [Finset.sum_boole]

/-- PhysProof's grid boundary is the number of crossing edges of TNLean's square
lattice graph. -/
theorem boundary_eq_card {L : ℕ} (A : Finset (Vertex L)) :
    PhysProof.GridAreaLaw.boundary A =
      (Fintype.card {e : TNLean.PEPS.Edge (TNLean.PEPS.squareLatticeGraph L L) //
        TNLean.PEPS.IsRegionBoundaryEdge A e} : ℝ) := by
  rw [boundary_eq_card_crossingPairs, Fintype.card_subtype]
  norm_cast
  symm
  refine Finset.card_bij
    (fun e _ => if e.1.1 ∈ A then e.1 else e.1.swap) ?_ ?_ ?_
  · intro e he
    rw [Finset.mem_filter] at he
    have hadj := e.2.2
    rw [Finset.mem_filter, Finset.mem_product, Finset.mem_compl]
    rcases he.2 with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · rw [ite_eq_left h1]
      exact ⟨⟨h1, h2⟩, (grid_adj_iff_squareLatticeGraph_adj _ _).mpr hadj⟩
    · rw [ite_eq_right h1]
      exact ⟨⟨h2, h1⟩, (grid_adj_iff_squareLatticeGraph_adj _ _).mpr hadj.symm⟩
  · intro e he f hf hef
    rw [Finset.mem_filter] at he hf
    have hlte := e.2.1
    have hltf := f.2.1
    by_cases he1 : e.1.1 ∈ A <;> by_cases hf1 : f.1.1 ∈ A <;>
      simp only [he1, hf1, ↓reduceIte] at hef
    · exact Subtype.ext hef
    · exfalso
      have h1 : e.1.1 = f.1.2 := congrArg Prod.fst hef
      have h2 : e.1.2 = f.1.1 := congrArg Prod.snd hef
      rw [h1, h2] at hlte
      exact (@lt_asymm (TNLean.PEPS.SquareLatticeVertex L L)
        instDistribLatticeOfLinearOrder.toSemilatticeInf.toPartialOrder.toPreorder _ _
        hlte hltf).elim
    · exfalso
      have h1 : e.1.2 = f.1.1 := congrArg Prod.fst hef
      have h2 : e.1.1 = f.1.2 := congrArg Prod.snd hef
      rw [h1, h2] at hlte
      exact (@lt_asymm (TNLean.PEPS.SquareLatticeVertex L L)
        instDistribLatticeOfLinearOrder.toSemilatticeInf.toPartialOrder.toPreorder _ _
        hlte hltf).elim
    · exact Subtype.ext (Prod.swap_injective hef)
  · intro p hp
    rw [Finset.mem_filter, Finset.mem_product, Finset.mem_compl] at hp
    obtain ⟨⟨hpA, hpB⟩, hadj⟩ := hp
    have hadj' := (grid_adj_iff_squareLatticeGraph_adj _ _).mp hadj
    refine ⟨TNLean.PEPS.Edge.ofAdj hadj', ?_, ?_⟩
    · rw [Finset.mem_filter]
      refine ⟨Finset.mem_univ _, ?_⟩
      rcases TNLean.PEPS.Edge.ofAdj_endpoints hadj' with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · unfold TNLean.PEPS.IsRegionBoundaryEdge
        rw [h1, h2]
        exact Or.inl ⟨hpA, hpB⟩
      · unfold TNLean.PEPS.IsRegionBoundaryEdge
        rw [h1, h2]
        exact Or.inr ⟨hpB, hpA⟩
    · rcases TNLean.PEPS.Edge.ofAdj_endpoints hadj' with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · simp only [h1, hpA, ↓reduceIte]
        exact Prod.ext h1 h2
      · simp only [h1, hpB, ↓reduceIte]
        exact Prod.ext h2 h1

end AreaLawBridge
