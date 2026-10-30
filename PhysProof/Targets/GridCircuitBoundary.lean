import PhysProof.Targets.GridAreaLaw
import PhysProof.Physics.Quantum.GridEdgeCircuit

/-!
# Edge crossings and the grid's existing boundary

The forward-oriented lattice edges crossing a region are in bijection with
its ordered inside-to-outside adjacent pairs. Thus their count is exactly the
existing graph-cut boundary. Bounding the number of uses of each edge gives a
boundary entropy bound for the actual circuit-prepared product state. The open
gapped area-law target remains unchanged: no such bounded-use preparation is
proved from its gap assumptions.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators
namespace PhysProof.GridAreaLaw
open GridQuantumState
variable {L : ℕ}

def Crosses (e : Edge L) (A : Finset (Vertex L)) : Prop :=
  (e.val.1 ∈ A ∧ e.val.2 ∉ A) ∨ (e.val.1 ∉ A ∧ e.val.2 ∈ A)

abbrev CrossingEdge (A : Finset (Vertex L)) := {e : Edge L // Crosses e A}
abbrev CutPair (A : Finset (Vertex L)) :=
  {p : Vertex L × Vertex L // p.1 ∈ A ∧ p.2 ∈ Aᶜ ∧ (grid L).Adj p.1 p.2}

instance (A : Finset (Vertex L)) : Fintype (CrossingEdge A) := Fintype.ofFinite _
instance (A : Finset (Vertex L)) : Fintype (CutPair A) := Fintype.ofFinite _

theorem forwardAdjacent_asymm {v w : Vertex L} (h : ForwardAdjacent v w) :
    ¬ ForwardAdjacent w v := by
  simp only [ForwardAdjacent] at *
  omega

def orientCrossingEdge (A : Finset (Vertex L)) (e : CrossingEdge A) : CutPair A :=
  if h : e.val.val.1 ∈ A then
    ⟨e.val.val, h,
      Finset.mem_compl.mpr (e.property.resolve_right (not_and.mpr (fun hn _ => hn h))).2,
      Or.inl e.val.property⟩
  else
    ⟨(e.val.val.2, e.val.val.1),
      (e.property.resolve_left (not_and.mpr (fun hp _ => h hp))).2,
      Finset.mem_compl.mpr h, Or.inr e.val.property⟩

theorem orientCrossingEdge_injective (A : Finset (Vertex L)) :
    Function.Injective (orientCrossingEdge A) := by
  intro e f hef
  have hp := congrArg Subtype.val hef
  by_cases he : e.val.val.1 ∈ A <;> by_cases hf : f.val.val.1 ∈ A
  · simp only [orientCrossingEdge, he, hf, dif_pos] at hp
    exact Subtype.ext (Subtype.ext hp)
  · simp only [orientCrossingEdge, he, hf, dif_pos] at hp
    have hrev : ForwardAdjacent e.val.val.2 e.val.val.1 := by
      rw [congrArg Prod.snd hp, congrArg Prod.fst hp]
      exact f.val.property
    exact (forwardAdjacent_asymm e.val.property hrev).elim
  · simp only [orientCrossingEdge, he, hf, dif_pos] at hp
    have hrev : ForwardAdjacent f.val.val.2 f.val.val.1 := by
      rw [← congrArg Prod.snd hp, ← congrArg Prod.fst hp]
      exact e.val.property
    exact (forwardAdjacent_asymm f.val.property hrev).elim
  · simp only [orientCrossingEdge, he, hf] at hp
    apply Subtype.ext
    apply Subtype.ext
    simpa using congrArg Prod.swap hp

theorem orientCrossingEdge_surjective (A : Finset (Vertex L)) :
    Function.Surjective (orientCrossingEdge A) := by
  rintro ⟨⟨v, w⟩, hv, hw, hadj⟩
  have hwa : w ∉ A := Finset.mem_compl.mp hw
  rcases hadj with h | h
  · refine ⟨⟨⟨(v, w), h⟩, Or.inl ⟨hv, hwa⟩⟩, ?_⟩
    apply Subtype.ext
    simp [orientCrossingEdge, hv]
  · refine ⟨⟨⟨(w, v), h⟩, Or.inr ⟨hwa, hv⟩⟩, ?_⟩
    apply Subtype.ext
    simp [orientCrossingEdge, hwa]

def crossingEdgeEquiv (A : Finset (Vertex L)) : CrossingEdge A ≃ CutPair A :=
  Equiv.ofBijective (orientCrossingEdge A)
    ⟨orientCrossingEdge_injective A, orientCrossingEdge_surjective A⟩

theorem card_cutPair (A : Finset (Vertex L)) :
    (Fintype.card (CutPair A) : ℝ) = boundary A := by
  classical
  have hc : (Fintype.card (CutPair A) : ℝ) =
      ∑ p : Vertex L × Vertex L,
        if p.1 ∈ A ∧ p.2 ∈ Aᶜ ∧ (grid L).Adj p.1 p.2 then (1 : ℝ) else 0 := by
    simp only [CutPair, Fintype.card_subtype, Finset.card_filter, Nat.cast_sum,
      Nat.cast_ite, Nat.cast_one, Nat.cast_zero]
  rw [hc, Fintype.sum_prod_type]
  change (∑ u : Vertex L, ∑ v : Vertex L,
    if u ∈ A ∧ v ∈ Aᶜ ∧ (grid L).Adj u v then (1 : ℝ) else 0) =
      ∑ u ∈ A, ∑ v ∈ Aᶜ, if (grid L).Adj u v then (1 : ℝ) else 0
  simp_rw [ite_and, Finset.sum_ite_irrel, Finset.sum_const_zero]
  simp only [← Finset.sum_filter, Finset.filter_mem_eq_inter, Finset.univ_inter]

/-- The forward-edge crossing count is the exact existing graph-cut boundary. -/
theorem card_crossingEdge (A : Finset (Vertex L)) :
    (Fintype.card (CrossingEdge A) : ℝ) = boundary A := by
  rw [Fintype.card_congr (crossingEdgeEquiv A)]
  exact card_cutPair A

example : Fintype.card (CrossingEdge ({(0, 0)} : Finset (Vertex 2))) = 2 := by
  have h := card_crossingEdge ({(0, 0)} : Finset (Vertex 2))
  rw [corner_boundary] at h
  exact_mod_cast h

/-- A list's crossing count is bounded by edge multiplicity times the number of cut edges. -/
theorem crossingCount_le_edge_uses {q : ℕ} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    edgeCrossingCount gs A ≤ Fintype.card (CrossingEdge A) * D := by
  classical
  let es := gs.map EdgeGate.edge
  have hc : edgeCrossingCount gs A = es.countP (fun e => Crosses e A) := by
    simp [es, edgeCrossingCount, List.countP_eq_length_filter, List.filter_map,
      Crosses, EdgeGate.Crosses, Function.comp_def]
    apply congrArg List.length
    apply List.filter_congr
    intro g hg
    by_cases h₁ : g.edge.val.1 ∈ A <;> by_cases h₂ : g.edge.val.2 ∈ A <;>
      simp [h₁, h₂]
  have hn : (es.toFinset.filter (fun e => Crosses e A)).card ≤
      Fintype.card (CrossingEdge A) := by
    rw [Fintype.card_subtype]
    exact Finset.card_le_card (Finset.filter_subset_filter _ (Finset.subset_univ _))
  rw [hc, ← Finset.sum_filter_count_eq_countP]
  calc
    _ ≤ ∑ e ∈ es.toFinset.filter (fun e => Crosses e A), D :=
      Finset.sum_le_sum (fun e _ => by
        have he : @List.count (Edge L) (instBEqOfDecidableEq) e es =
            (gs.map EdgeGate.edge).count e := by
          apply List.countP_congr
          intro x hx
          simp [Subtype.ext_iff]
        rw [he]
        exact hD e)
    _ = (es.toFinset.filter (fun e => Crosses e A)).card * D := by simp
    _ ≤ _ := Nat.mul_le_mul_right D hn

/-- A bounded-use edge circuit has a boundary entropy bound on its actual prepared state. -/
theorem entropy_edge_circuit_le_boundary {q : ℕ} (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (c : Configuration L q) (D : ℕ)
    (hD : ∀ e : Edge L, (gs.map EdgeGate.edge).count e ≤ D) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A ≤
      (2 * D * Real.log q) * boundary A := by
  have hc : (edgeCrossingCount gs A : ℝ) ≤
      (Fintype.card (CrossingEdge A) : ℝ) * D := by
    exact_mod_cast crossingCount_le_edge_uses gs A D hD
  rw [card_crossingEdge] at hc
  calc
    _ ≤ 2 * Real.log q * edgeCrossingCount gs A := entropy_edge_circuit_product_le gs A c
    _ ≤ 2 * Real.log q * (boundary A * D) :=
      mul_le_mul_of_nonneg_left hc (by positivity)
    _ = _ := by ring

example (c : Configuration 2 2) :
    let g : EdgeGate 2 2 := ⟨bellGridEdge, bellEdgeGate⟩
    vonNeumannEntropy (runLocalGates [g.toLocalGate] (productGround c)) {(0, 1)} ≤
      (2 * Real.log 2) * boundary ({(0, 1)} : Finset (Vertex 2)) := by
  dsimp only
  let g : EdgeGate 2 2 := ⟨bellGridEdge, bellEdgeGate⟩
  have h := entropy_edge_circuit_le_boundary [g] {(0, 1)} c 1 (by
    intro e
    simp [List.count_singleton]
    split_ifs <;> omega)
  simpa using h

assert_pure_kernel crossingCount_le_edge_uses
assert_pure_kernel entropy_edge_circuit_le_boundary
#check crossingEdgeEquiv
assert_pure_kernel forwardAdjacent_asymm
assert_pure_kernel orientCrossingEdge_injective
assert_pure_kernel orientCrossingEdge_surjective
assert_pure_kernel card_cutPair
assert_pure_kernel card_crossingEdge
end PhysProof.GridAreaLaw
