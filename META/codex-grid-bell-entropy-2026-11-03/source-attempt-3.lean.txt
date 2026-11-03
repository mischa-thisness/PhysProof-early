/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Targets.GridBellLayer
import PhysProof.Physics.Quantum.GridPureRegion

/-!
# Exact cut entropy of a disjoint Bell layer

Every selected Bell pair crossing a cut contributes exactly `log 2` to the
entropy of the actual executed vector. Pairs entirely on either side contribute
zero. The proof compares a layer with its tail at a fixed cut: the selected
edge is pure Bell in the full state and pure zero in the tail, while their
untouched remainder reductions agree.

The resulting bound `log 2 * boundary` holds for this Bell-layer class, whose
same executed states have the explicit local-term bound two, unique ground
energy zero and full-system gap lower bound one from `GridBellLayer`.
No claim about arbitrary gapped ground states or general circuits is made.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators
namespace PhysProof.GridAreaLaw
open GridQuantumState
variable {L : ℕ}
attribute [local instance] Classical.propDecidable

private theorem run_reducedDensity_disjoint (gs : List (LocalGate L 2))
    (B : Finset (Vertex L)) (hd : ∀ g ∈ gs, Disjoint B g.support) (Ω : State L 2) :
    reducedDensity (runLocalGates gs Ω) B = reducedDensity Ω B := by
  induction gs generalizing Ω with
  | nil => rfl
  | cons g gs ih =>
    rw [runLocalGates, ih (fun k hk => hd k (by simp [hk]))]
    exact reducedDensity_liftLocal_disjoint B g.support (hd g (by simp)) g.unitary Ω

private theorem bellLayer_reduced_of_disjoint (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (B : Finset (Vertex L)) (hB : ∀ e ∈ es, Disjoint B (EdgeSites e)) :
    reducedMState (bellLayerState es hd) (bellLayerState_norm es hd) B =
      MState.pure (Ket.basis (fun _ => (0 : Fin 2))) := by
  rw [← reducedMState_productGround (fun _ : Vertex L => (0 : Fin 2)) B]
  apply MState.ext_m
  unfold bellLayerState
  simp only [runEdgeLayers, bellEdgeLayer, List.map_cons, List.map_nil,
    List.flatten_cons, List.flatten_nil, List.append_nil, List.map_map]
  apply run_reducedDensity_disjoint
  intro g hg
  obtain ⟨e, he, rfl⟩ := List.mem_map.mp hg
  exact hB e he

private theorem bellLayer_entropy_of_disjoint (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (B : Finset (Vertex L)) (hB : ∀ e ∈ es, Disjoint B (EdgeSites e)) :
    vonNeumannEntropy (bellLayerState es hd) B = 0 := by
  rw [vonNeumannEntropy_eq_library _ (bellLayerState_norm es hd),
    bellLayer_reduced_of_disjoint es hd B hB, Sᵥₙ_of_pure_zero]

private theorem bellLayer_cons_eq_apply_tail (e : Edge L) (es : List (Edge L))
    (hd : (e :: es).Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f))) :
    bellLayerState (e :: es) hd =
      asMap (liftLocal (EdgeSites e) (edgeBellGate e).val)
        (bellLayerState es (List.pairwise_cons.mp hd).2) := by
  have hp : (e :: es).Perm (es ++ [e]) := by
    simpa using (List.perm_append_comm (l₁ := [e]) (l₂ := es))
  have hn := hp.pairwise hd (fun h => h.symm)
  have hr := (bellEdgeLayer (e :: es) hd).run_eq_of_perm (bellEdgeLayer (es ++ [e]) hn)
    (hp.map (fun f => (⟨f, edgeBellGate f⟩ : EdgeGate L 2)))
    (productGround (fun _ => 0))
  simpa [bellLayerState, runEdgeLayers, bellEdgeLayer, runLocalGates_append,
    runLocalGates, EdgeGate.toLocalGate, LocalGate.apply] using hr

private theorem bellLayer_inter_edge_entropy (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (e : Edge L) (he : e ∈ es) (A : Finset (Vertex L)) :
    vonNeumannEntropy (bellLayerState es hd) (A ∩ EdgeSites e) =
      if Crosses e A then Real.log 2 else 0 := by
  classical
  by_cases h₁ : e.val.1 ∈ A <;> by_cases h₂ : e.val.2 ∈ A
  · have hi : A ∩ EdgeSites e = EdgeSites e := by
      apply Finset.inter_eq_right.mpr
      simp only [EdgeSites, Finset.insert_subset_iff, Finset.singleton_subset_iff]
      exact ⟨h₁, h₂⟩
    rw [hi, vonNeumannEntropy_eq_library _ (bellLayerState_norm es hd),
      bellLayerState_reduction es hd e he, Sᵥₙ_of_pure_zero]
    simp [Crosses, h₁, h₂]
  · have hi : A ∩ EdgeSites e = {e.val.1} := by
      ext v
      simp only [Finset.mem_inter, EdgeSites, Finset.mem_insert, Finset.mem_singleton]
      aesop
    rw [hi, (bellLayerState_endpoint_entropies es hd e he).1]
    simp [Crosses, h₁, h₂]
  · have hi : A ∩ EdgeSites e = {e.val.2} := by
      ext v
      simp only [Finset.mem_inter, EdgeSites, Finset.mem_insert, Finset.mem_singleton]
      aesop
    rw [hi, (bellLayerState_endpoint_entropies es hd e he).2]
    simp [Crosses, h₁, h₂]
  · have hi : A ∩ EdgeSites e = ∅ := by
      ext v
      simp only [Finset.mem_inter, EdgeSites, Finset.mem_insert, Finset.mem_singleton]
      aesop
    rw [hi, vonNeumannEntropy_empty _ (bellLayerState_norm es hd)]
    simp [Crosses, h₁, h₂]

/-- Adding one disjoint Bell pair changes the fixed-cut entropy by exactly its crossing bit. -/
theorem bellLayerState_entropy_cons (e : Edge L) (es : List (Edge L))
    (hd : (e :: es).Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (A : Finset (Vertex L)) :
    vonNeumannEntropy (bellLayerState (e :: es) hd) A =
      vonNeumannEntropy (bellLayerState es (List.pairwise_cons.mp hd).2) A +
        if Crosses e A then Real.log 2 else 0 := by
  classical
  have hdisj : ∀ f ∈ es, Disjoint (EdgeSites e) (EdgeSites f) :=
    (List.pairwise_cons.mp hd).1
  have hfull := vonNeumannEntropy_eq_add_of_pure_region
    (bellLayerState (e :: es) hd) (bellLayerState_norm _ _) A (EdgeSites e)
    (edgeBellKet e) (bellLayerState_reduction _ hd e (by simp))
  have htail := vonNeumannEntropy_eq_add_of_pure_region
    (bellLayerState es (List.pairwise_cons.mp hd).2) (bellLayerState_norm _ _) A (EdgeSites e)
    (Ket.basis (fun _ => (0 : Fin 2)))
    (bellLayer_reduced_of_disjoint es (List.pairwise_cons.mp hd).2 (EdgeSites e) hdisj)
  have hz : vonNeumannEntropy (bellLayerState es (List.pairwise_cons.mp hd).2)
      (A ∩ EdgeSites e) = 0 :=
    bellLayer_entropy_of_disjoint es (List.pairwise_cons.mp hd).2 _
      (fun f hf => (hdisj f hf).mono_left Finset.inter_subset_right)
  have hr : reducedMState (bellLayerState (e :: es) hd) (bellLayerState_norm _ _)
      (A \ EdgeSites e) =
      reducedMState (bellLayerState es (List.pairwise_cons.mp hd).2) (bellLayerState_norm _ _)
        (A \ EdgeSites e) := by
    apply MState.ext_m
    change reducedDensity (bellLayerState (e :: es) hd) _ = _
    rw [bellLayer_cons_eq_apply_tail]
    exact reducedDensity_liftLocal_disjoint _ _ Finset.sdiff_disjoint _ _
  have hre : vonNeumannEntropy (bellLayerState (e :: es) hd) (A \ EdgeSites e) =
      vonNeumannEntropy (bellLayerState es (List.pairwise_cons.mp hd).2) (A \ EdgeSites e) := by
    rw [vonNeumannEntropy_eq_library _ (bellLayerState_norm _ _),
      vonNeumannEntropy_eq_library _ (bellLayerState_norm _ _), hr]
  rw [bellLayer_inter_edge_entropy _ hd e (by simp) A, hre] at hfull
  rw [hz, zero_add] at htail
  rw [hfull, htail, add_comm]

/-- The actual entropy counts precisely the selected Bell pairs crossing the cut. -/
theorem bellLayerState_entropy_eq_crossingCount (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (A : Finset (Vertex L)) :
    vonNeumannEntropy (bellLayerState es hd) A =
      Real.log 2 * edgeCrossingCount (bellEdgeLayer es hd).gates A := by
  classical
  induction es with
  | nil => simp [bellLayerState, bellEdgeLayer, runEdgeLayers, runLocalGates, edgeCrossingCount]
  | cons e es ih =>
    rw [bellLayerState_entropy_cons]
    rw [ih (List.pairwise_cons.mp hd).2]
    by_cases h₁ : e.val.1 ∈ A <;> by_cases h₂ : e.val.2 ∈ A <;>
      simp [bellEdgeLayer, edgeCrossingCount, EdgeGate.Crosses, Crosses, h₁, h₂,
        Nat.cast_add, mul_add, add_comm]

/-- This Bell-layer class obeys the boundary bound with coefficient log two. -/
theorem bellLayerState_entropy_le_boundary (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (A : Finset (Vertex L)) :
    vonNeumannEntropy (bellLayerState es hd) A ≤ Real.log 2 * boundary A := by
  classical
  have hc : edgeCrossingCount (bellEdgeLayer es hd).gates A ≤
      Fintype.card (CrossingEdge A) := by
    simpa using crossingCount_le_edge_uses (bellEdgeLayer es hd).gates A 1
      (fun e => List.nodup_iff_count.mp (bellEdgeLayer es hd).edges_nodup e)
  have hr : (edgeCrossingCount (bellEdgeLayer es hd).gates A : ℝ) ≤ boundary A := by
    rw [← card_crossingEdge]
    exact_mod_cast hc
  rw [bellLayerState_entropy_eq_crossingCount]
  exact mul_le_mul_of_nonneg_left hr (le_of_lt (Real.log_pos (by norm_num)))

/-- The same counted vector is the unique ground state of the earlier explicit
local model with term bound two and full-system gap lower bound one. -/
theorem bellLayerState_local_ground_exact_entropy (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f))) :
    IsGridHamiltonian 2 (layerDressedOnsite (bellEdgeLayer es hd) (fun _ => 0))
      (layerDressedInteraction (bellEdgeLayer es hd) (fun _ => 0)) ∧
    UniqueGround (Hamiltonian (layerDressedOnsite (bellEdgeLayer es hd) (fun _ => 0))
      (layerDressedInteraction (bellEdgeLayer es hd) (fun _ => 0))) (bellLayerState es hd) 0 ∧
    FullSystemGap (Hamiltonian (layerDressedOnsite (bellEdgeLayer es hd) (fun _ => 0))
      (layerDressedInteraction (bellEdgeLayer es hd) (fun _ => 0))) (bellLayerState es hd) 0 1 ∧
    ∀ A : Finset (Vertex L),
      vonNeumannEntropy (bellLayerState es hd) A =
        Real.log 2 * edgeCrossingCount (bellEdgeLayer es hd).gates A ∧
      vonNeumannEntropy (bellLayerState es hd) A ≤ Real.log 2 * boundary A := by
  obtain ⟨hl, hg, hgap⟩ := bellLayerState_local_ground es hd
  exact ⟨hl, hg, hgap, fun A => ⟨bellLayerState_entropy_eq_crossingCount es hd A,
    bellLayerState_entropy_le_boundary es hd A⟩⟩

-- Two nontrivial Bell pairs cross a column; taking one whole pair has entropy zero.
example : ∃ (es : List (Edge 2))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f))),
    es.length = 2 ∧
    boundary ({(0, 0), (1, 0)} : Finset (Vertex 2)) = 2 ∧
    vonNeumannEntropy (bellLayerState es hd) {(0, 0), (1, 0)} = 2 * Real.log 2 ∧
    vonNeumannEntropy (bellLayerState es hd) {(0, 0), (1, 0)} =
      Real.log 2 * boundary ({(0, 0), (1, 0)} : Finset (Vertex 2)) ∧
    vonNeumannEntropy (bellLayerState es hd) {(0, 0), (0, 1)} = 0 ∧
    vonNeumannEntropy (bellLayerState es hd) ∅ = 0 ∧
    vonNeumannEntropy (bellLayerState es hd) Finset.univ = 0 ∧
    ∃ (hv : Vertex 2 → Operator 2 2) (he : Edge 2 → Operator 2 2),
      IsGridHamiltonian 2 hv he ∧
      UniqueGround (Hamiltonian hv he) (bellLayerState es hd) 0 ∧
      FullSystemGap (Hamiltonian hv he) (bellLayerState es hd) 0 1 := by
  let e : Edge 2 := ⟨((0, 0), (0, 1)), Or.inr ⟨rfl, rfl⟩⟩
  let f : Edge 2 := ⟨((1, 0), (1, 1)), Or.inr ⟨rfl, rfl⟩⟩
  have hd : [e, f].Pairwise (fun a b => Disjoint (EdgeSites a) (EdgeSites b)) := by
    simp [EdgeSites, e, f]
  have hb : boundary ({(0, 0), (1, 0)} : Finset (Vertex 2)) = 2 := by
    norm_num [boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent,
      Fintype.sum_prod_type, Fin.sum_univ_two]
    norm_cast
  have hc : vonNeumannEntropy (bellLayerState [e, f] hd) {(0, 0), (1, 0)} =
      2 * Real.log 2 := by
    rw [bellLayerState_entropy_eq_crossingCount]
    norm_num [bellEdgeLayer, edgeCrossingCount, EdgeGate.Crosses, e, f, mul_comm]
  refine ⟨[e, f], hd, rfl, hb, hc, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hc, hb, mul_comm]
  · rw [bellLayerState_entropy_eq_crossingCount]
    norm_num [bellEdgeLayer, edgeCrossingCount, EdgeGate.Crosses, e, f]
  · exact vonNeumannEntropy_empty _ (bellLayerState_norm _ _)
  · exact vonNeumannEntropy_univ _ (bellLayerState_norm _ _)
  · exact ⟨_, _, bellLayerState_local_ground [e, f] hd⟩

-- Empty layers give zero entropy for every cut, including empty grids.
example (A : Finset (Vertex L)) :
    vonNeumannEntropy (bellLayerState [] (by simp)) A = 0 := by
  rw [bellLayerState_entropy_eq_crossingCount]
  simp [bellEdgeLayer, edgeCrossingCount]

#check bellLayerState_entropy_cons
#check bellLayerState_entropy_eq_crossingCount
#check bellLayerState_entropy_le_boundary
#check bellLayerState_local_ground_exact_entropy
assert_pure_kernel bellLayerState_entropy_cons
assert_pure_kernel bellLayerState_entropy_eq_crossingCount
assert_pure_kernel bellLayerState_entropy_le_boundary
assert_pure_kernel bellLayerState_local_ground_exact_entropy
#print axioms bellLayerState_entropy_eq_crossingCount
#print axioms bellLayerState_entropy_le_boundary
#print axioms bellLayerState_local_ground_exact_entropy
end PhysProof.GridAreaLaw
