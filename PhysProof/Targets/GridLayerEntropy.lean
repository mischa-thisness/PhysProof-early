/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Targets.GridBellLayerEntropy

/-!
# A sharp entropy coefficient for one disjoint layer on a product input

Arbitrary unitary gates on pairwise-disjoint actual edges, executed on the
basis product vector `productGround c`, contribute at most `log q` for each
selected edge crossing a cut. The actual whole-edge output is the normalized
unitary column at the input configuration. Pure-region factorization and
unchanged remainder reductions give the bound at a fixed cut.

The same actual output has the explicit local-term bound two, unique ground
energy zero and full-system gap lower bound one from `GridLayerGround`.
This treats product inputs and one disjoint layer only. It does not extend
the coefficient to initially entangled cut-product states or multiple layers,
and does not prove a general gapped ground-state area law.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState
variable {L q : ℕ}

/-- The actual normalized output column of an edge gate on a product input. -/
def gateProductKet (g : EdgeGate L q) (c : Configuration L q) :
    Ket (RegionConfiguration q (EdgeSites g.edge)) :=
  ⟨fun x => g.unitary.val x (fun v => c v.val),
    Matrix.unitaryGroup_row_norm g.unitary (fun v => c v.val)⟩

/-- The actual lifted gate prepares its column ket with unchanged basis spectators. -/
theorem gateProductKet_prepares (g : EdgeGate L q) (c : Configuration L q) :
    asMap (liftLocal (EdgeSites g.edge) g.unitary.val) (productGround c) =
      regionProductState (EdgeSites g.edge) (gateProductKet g c)
        (Ket.basis (fun v => c v.val)) :=
  liftLocal_productGround_of_column _ _ c _ (fun _ => rfl)

/-- Execute one actual disjoint edge layer on the specified basis product vector. -/
def layerProductState (layer : EdgeLayer L q) (c : Configuration L q) : State L q :=
  runEdgeLayers [layer] (productGround c)

theorem layerProductState_norm (layer : EdgeLayer L q) (c : Configuration L q) :
    ‖layerProductState layer c‖ = 1 := by
  unfold layerProductState runEdgeLayers
  rw [runLocalGates_norm, productGround_norm]

private theorem run_reducedDensity_disjoint (gs : List (LocalGate L q))
    (B : Finset (Vertex L)) (hd : ∀ g ∈ gs, Disjoint B g.support) (Ω : State L q) :
    reducedDensity (runLocalGates gs Ω) B = reducedDensity Ω B := by
  induction gs generalizing Ω with
  | nil => rfl
  | cons g gs ih =>
    rw [runLocalGates, ih (fun k hk => hd k (by simp [hk]))]
    exact reducedDensity_liftLocal_disjoint B g.support (hd g (by simp)) g.unitary Ω

private theorem layerProductState_reduction_subset (layer : EdgeLayer L q)
    (c : Configuration L q) (g : EdgeGate L q) (hg : g ∈ layer.gates)
    (B : Finset (Vertex L)) (hB : B ⊆ EdgeSites g.edge) :
    reducedDensity (layerProductState layer c) B =
      reducedDensity (regionProductState (EdgeSites g.edge) (gateProductKet g c)
        (Ket.basis (fun v => c v.val))) B := by
  classical
  have hp := List.perm_cons_erase hg
  have hn := hp.pairwise layer.disjoint (fun h => h.symm)
  have hr := layer.run_eq_of_perm ⟨g :: layer.gates.erase g, hn⟩ hp (productGround c)
  unfold layerProductState
  rw [hr]
  simp only [runEdgeLayers, List.map_cons, List.map_nil, List.flatten_cons,
    List.flatten_nil, List.append_nil]
  change reducedDensity (runLocalGates ((layer.gates.erase g).map EdgeGate.toLocalGate)
    (asMap (liftLocal (EdgeSites g.edge) g.unitary.val) (productGround c))) B = _
  rw [gateProductKet_prepares]
  apply run_reducedDensity_disjoint
  intro k hk
  obtain ⟨f, hf, rfl⟩ := List.mem_map.mp hk
  exact ((List.pairwise_cons.mp hn).1 f hf).mono_left hB

/-- Every selected whole-edge marginal is the actual pure unitary-column output. -/
theorem layerProductState_reduction (layer : EdgeLayer L q) (c : Configuration L q)
    (g : EdgeGate L q) (hg : g ∈ layer.gates) :
    reducedMState (layerProductState layer c) (layerProductState_norm layer c)
      (EdgeSites g.edge) = MState.pure (gateProductKet g c) := by
  rw [← reducedMState_regionProductState (EdgeSites g.edge) (gateProductKet g c)
    (Ket.basis (fun v => c v.val))]
  apply MState.ext_m
  exact layerProductState_reduction_subset layer c g hg _ (Finset.Subset.refl _)

private theorem layerProductState_reduced_of_disjoint (layer : EdgeLayer L q)
    (c : Configuration L q) (B : Finset (Vertex L))
    (hB : ∀ g ∈ layer.gates, Disjoint B (EdgeSites g.edge)) :
    reducedMState (layerProductState layer c) (layerProductState_norm layer c) B =
      MState.pure (Ket.basis (fun v => c v.val)) := by
  rw [← reducedMState_productGround c B]
  apply MState.ext_m
  unfold layerProductState
  simp only [runEdgeLayers, List.map_cons, List.map_nil,
    List.flatten_cons, List.flatten_nil, List.append_nil]
  apply run_reducedDensity_disjoint
  intro g hg
  obtain ⟨e, he, rfl⟩ := List.mem_map.mp hg
  exact hB e he

private theorem layerProductState_entropy_of_disjoint (layer : EdgeLayer L q)
    (c : Configuration L q) (B : Finset (Vertex L))
    (hB : ∀ g ∈ layer.gates, Disjoint B (EdgeSites g.edge)) :
    vonNeumannEntropy (layerProductState layer c) B = 0 := by
  rw [vonNeumannEntropy_eq_library _ (layerProductState_norm layer c),
    layerProductState_reduced_of_disjoint layer c B hB, Sᵥₙ_of_pure_zero]

private theorem layerProductState_cons_eq_apply_tail (g : EdgeGate L q)
    (gs : List (EdgeGate L q))
    (hd : (g :: gs).Pairwise (fun g k => Disjoint (EdgeSites g.edge) (EdgeSites k.edge)))
    (c : Configuration L q) :
    layerProductState (⟨g :: gs, hd⟩ : EdgeLayer L q) c =
      g.toLocalGate.apply (layerProductState (⟨gs, hd.of_cons⟩ : EdgeLayer L q) c) := by
  have hp : (g :: gs).Perm (gs ++ [g]) := by
    simpa using (List.perm_append_comm (l₁ := [g]) (l₂ := gs))
  have hn := hp.pairwise hd (fun h => h.symm)
  have hr := (EdgeLayer.run_eq_of_perm (⟨g :: gs, hd⟩ : EdgeLayer L q)
    ⟨gs ++ [g], hn⟩ hp (productGround c))
  simpa [layerProductState, runEdgeLayers, runLocalGates_append,
    runLocalGates, EdgeGate.toLocalGate, LocalGate.apply] using hr

private theorem layerProductState_inter_edge_entropy_le (layer : EdgeLayer L q)
    (c : Configuration L q) (g : EdgeGate L q) (hg : g ∈ layer.gates)
    (A : Finset (Vertex L)) :
    vonNeumannEntropy (layerProductState layer c) (A ∩ EdgeSites g.edge) ≤
      if g.Crosses A then Real.log q else 0 := by
  classical
  by_cases h₁ : g.edge.val.1 ∈ A <;> by_cases h₂ : g.edge.val.2 ∈ A
  · have hi : A ∩ EdgeSites g.edge = EdgeSites g.edge := by
      apply Finset.inter_eq_right.mpr
      simp only [EdgeSites, Finset.insert_subset_iff, Finset.singleton_subset_iff]
      exact ⟨h₁, h₂⟩
    rw [hi, vonNeumannEntropy_eq_library _ (layerProductState_norm layer c),
      layerProductState_reduction layer c g hg, Sᵥₙ_of_pure_zero]
    simp [EdgeGate.Crosses, h₁, h₂]
  · have hi : A ∩ EdgeSites g.edge = {g.edge.val.1} := by
      ext v
      simp only [Finset.mem_inter, EdgeSites, Finset.mem_insert, Finset.mem_singleton]
      aesop
    rw [hi]
    simpa [EdgeGate.Crosses, h₁, h₂] using
      vonNeumannEntropy_le_volume _ (layerProductState_norm layer c) {g.edge.val.1}
  · have hi : A ∩ EdgeSites g.edge = {g.edge.val.2} := by
      ext v
      simp only [Finset.mem_inter, EdgeSites, Finset.mem_insert, Finset.mem_singleton]
      aesop
    rw [hi]
    simpa [EdgeGate.Crosses, h₁, h₂] using
      vonNeumannEntropy_le_volume _ (layerProductState_norm layer c) {g.edge.val.2}
  · have hi : A ∩ EdgeSites g.edge = ∅ := by
      ext v
      simp only [Finset.mem_inter, EdgeSites, Finset.mem_insert, Finset.mem_singleton]
      aesop
    rw [hi, vonNeumannEntropy_empty _ (layerProductState_norm layer c)]
    simp [EdgeGate.Crosses, h₁, h₂]

private theorem layerProductState_entropy_cons_le (g : EdgeGate L q)
    (gs : List (EdgeGate L q))
    (hd : (g :: gs).Pairwise (fun g k => Disjoint (EdgeSites g.edge) (EdgeSites k.edge)))
    (c : Configuration L q) (A : Finset (Vertex L)) :
    vonNeumannEntropy (layerProductState (⟨g :: gs, hd⟩ : EdgeLayer L q) c) A ≤
      vonNeumannEntropy (layerProductState (⟨gs, hd.of_cons⟩ : EdgeLayer L q) c) A +
        if g.Crosses A then Real.log q else 0 := by
  classical
  let full : EdgeLayer L q := ⟨g :: gs, hd⟩
  let tail : EdgeLayer L q := ⟨gs, hd.of_cons⟩
  have hdisj : ∀ f ∈ tail.gates, Disjoint (EdgeSites g.edge) (EdgeSites f.edge) :=
    (List.pairwise_cons.mp hd).1
  have hfull := vonNeumannEntropy_eq_add_of_pure_region
    (layerProductState full c) (layerProductState_norm _ _) A (EdgeSites g.edge)
    (gateProductKet g c) (layerProductState_reduction full c g (by simp [full]))
  have htail := vonNeumannEntropy_eq_add_of_pure_region
    (layerProductState tail c) (layerProductState_norm _ _) A (EdgeSites g.edge)
    (Ket.basis (fun v => c v.val))
    (layerProductState_reduced_of_disjoint tail c (EdgeSites g.edge) hdisj)
  have hz : vonNeumannEntropy (layerProductState tail c) (A ∩ EdgeSites g.edge) = 0 :=
    layerProductState_entropy_of_disjoint tail c _
      (fun f hf => (hdisj f hf).mono_left Finset.inter_subset_right)
  have hr : reducedMState (layerProductState full c) (layerProductState_norm _ _)
      (A \ EdgeSites g.edge) =
      reducedMState (layerProductState tail c) (layerProductState_norm _ _)
        (A \ EdgeSites g.edge) := by
    apply MState.ext_m
    change reducedDensity (layerProductState (⟨g :: gs, hd⟩ : EdgeLayer L q) c) _ = _
    rw [layerProductState_cons_eq_apply_tail]
    exact reducedDensity_liftLocal_disjoint _ _ Finset.sdiff_disjoint _ _
  have hre : vonNeumannEntropy (layerProductState full c) (A \ EdgeSites g.edge) =
      vonNeumannEntropy (layerProductState tail c) (A \ EdgeSites g.edge) := by
    rw [vonNeumannEntropy_eq_library _ (layerProductState_norm full c),
      vonNeumannEntropy_eq_library _ (layerProductState_norm tail c), hr]
  change vonNeumannEntropy (layerProductState full c) A ≤ _
  rw [hz, zero_add] at htail
  rw [hfull, hre, ← htail, add_comm]
  exact add_le_add le_rfl
    (layerProductState_inter_edge_entropy_le full c g (by simp [full]) A)

/-- Each crossing selected edge contributes at most log q on an actual product input. -/
theorem layerProductState_entropy_le_crossingCount (layer : EdgeLayer L q)
    (c : Configuration L q) (A : Finset (Vertex L)) :
    vonNeumannEntropy (layerProductState layer c) A ≤
      Real.log q * edgeCrossingCount layer.gates A := by
  classical
  rcases layer with ⟨gs, hd⟩
  induction gs with
  | nil => simp [layerProductState, runEdgeLayers, runLocalGates, edgeCrossingCount]
  | cons g gs ih =>
    apply (layerProductState_entropy_cons_le g gs hd c A).trans
    have h := add_le_add (ih hd.of_cons)
      (le_refl (if g.Crosses A then Real.log q else 0))
    convert h using 1
    by_cases h₁ : g.edge.val.1 ∈ A <;> by_cases h₂ : g.edge.val.2 ∈ A <;>
      simp [edgeCrossingCount, EdgeGate.Crosses, h₁, h₂, Nat.cast_add, mul_add, add_comm]

/-- One disjoint layer on a product basis state obeys the coefficient log q boundary bound. -/
theorem layerProductState_entropy_le_boundary (layer : EdgeLayer L q)
    (c : Configuration L q) (A : Finset (Vertex L)) :
    vonNeumannEntropy (layerProductState layer c) A ≤ Real.log q * boundary A := by
  classical
  have hc : edgeCrossingCount layer.gates A ≤ Fintype.card (CrossingEdge A) := by
    simpa using crossingCount_le_edge_uses layer.gates A 1
      (fun e => List.nodup_iff_count.mp layer.edges_nodup e)
  have hr : (edgeCrossingCount layer.gates A : ℝ) ≤ boundary A := by
    rw [← card_crossingEdge]
    exact_mod_cast hc
  exact (layerProductState_entropy_le_crossingCount layer c A).trans
    (mul_le_mul_of_nonneg_left hr (Real.log_natCast_nonneg q))

/-- The sharper entropy estimate holds for the same explicit local gapped ground vector. -/
theorem layerProductState_local_ground_entropy (layer : EdgeLayer L q)
    (c : Configuration L q) :
    IsGridHamiltonian 2 (layerDressedOnsite layer c) (layerDressedInteraction layer c) ∧
    UniqueGround (Hamiltonian (layerDressedOnsite layer c) (layerDressedInteraction layer c))
      (layerProductState layer c) 0 ∧
    FullSystemGap (Hamiltonian (layerDressedOnsite layer c) (layerDressedInteraction layer c))
      (layerProductState layer c) 0 1 ∧
    ∀ A : Finset (Vertex L),
      vonNeumannEntropy (layerProductState layer c) A ≤
        Real.log q * edgeCrossingCount layer.gates A ∧
      vonNeumannEntropy (layerProductState layer c) A ≤ Real.log q * boundary A :=
  ⟨layerDressed_isGrid layer c, (layerDressed_ground_gap layer c).1,
    (layerDressed_ground_gap layer c).2, fun A =>
      ⟨layerProductState_entropy_le_crossingCount layer c A,
        layerProductState_entropy_le_boundary layer c A⟩⟩

-- Empty layers preserve any basis product vector and have zero entropy.
example (c : Configuration L q) (A : Finset (Vertex L)) :
    layerProductState ⟨[], by simp⟩ c = productGround c ∧
    vonNeumannEntropy (layerProductState ⟨[], by simp⟩ c) A = 0 :=
  ⟨rfl, vonNeumannEntropy_productGround c A⟩

-- One-dimensional sites have zero entropy even when arbitrary gates are selected.
example (layer : EdgeLayer L 1) (c : Configuration L 1) (A : Finset (Vertex L)) :
    vonNeumannEntropy (layerProductState layer c) A = 0 := by
  apply le_antisymm
  · simpa using layerProductState_entropy_le_crossingCount layer c A
  · exact vonNeumannEntropy_nonneg _ (layerProductState_norm _ _) A

-- q=0 is inhabited on the empty grid, with its unique empty input and cut.
example : ∃ c : Configuration 0 0,
    vonNeumannEntropy (layerProductState ⟨[], by simp⟩ c) ∅ = 0 :=
  ⟨fun v => Fin.elim0 v.1, vonNeumannEntropy_productGround _ _⟩

-- Identity gates on a nonempty edge leave the actual product state unchanged.
example (e : Edge L) (c : Configuration L q) (A : Finset (Vertex L)) :
    let layer : EdgeLayer L q := ⟨[⟨e, 1⟩], by simp⟩
    layerProductState layer c = productGround c ∧
    vonNeumannEntropy (layerProductState layer c) A = 0 := by
  dsimp only
  have he : layerProductState (⟨[⟨e, 1⟩], by simp⟩ : EdgeLayer L q) c =
      productGround c := by
    simp [layerProductState, runEdgeLayers, runLocalGates, EdgeGate.toLocalGate,
      LocalGate.apply, liftLocal_one, asMap]
  exact ⟨he, by rw [he]; exact vonNeumannEntropy_productGround c A⟩

-- Two nontrivial Bell gates attain the sharper coefficient on a boundary of size two.
example : ∃ (layer : EdgeLayer 2 2) (c : Configuration 2 2),
    layer.gates.length = 2 ∧
    boundary ({(0, 0), (1, 0)} : Finset (Vertex 2)) = 2 ∧
    vonNeumannEntropy (layerProductState layer c) {(0, 0), (1, 0)} =
      Real.log 2 * boundary ({(0, 0), (1, 0)} : Finset (Vertex 2)) := by
  let e : Edge 2 := ⟨((0, 0), (0, 1)), Or.inr ⟨rfl, rfl⟩⟩
  let f : Edge 2 := ⟨((1, 0), (1, 1)), Or.inr ⟨rfl, rfl⟩⟩
  have hd : [e, f].Pairwise (fun a b => Disjoint (EdgeSites a) (EdgeSites b)) := by
    simp [EdgeSites, e, f]
  have hb : boundary ({(0, 0), (1, 0)} : Finset (Vertex 2)) = 2 := by
    norm_num [boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent,
      Fintype.sum_prod_type, Fin.sum_univ_two]
    norm_cast
  refine ⟨bellEdgeLayer [e, f] hd, fun _ => 0, rfl, hb, ?_⟩
  change vonNeumannEntropy (bellLayerState [e, f] hd) _ = _
  rw [bellLayerState_entropy_eq_crossingCount, hb]
  norm_num [bellEdgeLayer, edgeCrossingCount, EdgeGate.Crosses, e, f]

#check gateProductKet
#check layerProductState_reduction
#check layerProductState_entropy_le_crossingCount
#check layerProductState_local_ground_entropy
assert_pure_kernel gateProductKet
assert_pure_kernel gateProductKet_prepares
assert_pure_kernel layerProductState
assert_pure_kernel layerProductState_norm
assert_pure_kernel layerProductState_reduction
assert_pure_kernel layerProductState_entropy_le_crossingCount
assert_pure_kernel layerProductState_entropy_le_boundary
assert_pure_kernel layerProductState_local_ground_entropy
#print axioms layerProductState_reduction
#print axioms layerProductState_entropy_le_crossingCount
#print axioms layerProductState_local_ground_entropy
end PhysProof.GridAreaLaw
