import PhysProof.Physics.Quantum.GridEdgeBell
import PhysProof.Targets.GridLayerGround

/-!
# A local gapped grid model with a Bell pair on every selected edge

Any list of pairwise-disjoint actual edges defines a layer of the canonical
Bell gates. On each selected edge, the final whole-edge density matrix is
exactly the pure Bell reduction of its single-edge preparation. Both endpoint
entropies are `log 2`. Reordering places the chosen gate first, and all other
gates preserve its reduction by acting on disjoint sites.

The same actual output is the unique ground state of the explicit onsite/edge
model from `GridLayerGround`, with each term bounded by two and full-system
gap lower bound one. This constructs arbitrarily large finite local models;
no additive entropy formula for a cut meeting several pairs is asserted.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState
variable {L : ℕ}

/-- The canonical Bell gate on each of a list of disjoint actual edges. -/
def bellEdgeLayer (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f))) : EdgeLayer L 2 :=
  ⟨es.map (fun e => ⟨e, edgeBellGate e⟩), by simpa only [List.pairwise_map] using hd⟩

/-- Execute the Bell layer on the actual all-zero product vector. -/
def bellLayerState (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f))) : State L 2 :=
  runEdgeLayers [bellEdgeLayer es hd] (productGround (fun _ => 0))

theorem bellLayerState_norm (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f))) :
    ‖bellLayerState es hd‖ = 1 := by
  unfold bellLayerState runEdgeLayers
  rw [runLocalGates_norm, productGround_norm]

private theorem reducedDensity_run_disjoint (gs : List (LocalGate L 2))
    (B : Finset (Vertex L)) (hd : ∀ g ∈ gs, Disjoint B g.support) (Ω : State L 2) :
    reducedDensity (runLocalGates gs Ω) B = reducedDensity Ω B := by
  induction gs generalizing Ω with
  | nil => rfl
  | cons g gs ih =>
    rw [runLocalGates, ih (fun k hk => hd k (by simp [hk]))]
    exact reducedDensity_liftLocal_disjoint B g.support (hd g (by simp)) g.unitary Ω

private theorem bellLayer_reduction_subset (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (e : Edge L) (he : e ∈ es) (B : Finset (Vertex L)) (hB : B ⊆ EdgeSites e) :
    reducedDensity (bellLayerState es hd) B = reducedDensity (edgeBellState e) B := by
  classical
  have hp := List.perm_cons_erase he
  have hn := hp.pairwise hd (fun h => h.symm)
  have hr := (bellEdgeLayer es hd).run_eq_of_perm (bellEdgeLayer (e :: es.erase e) hn)
    (hp.map (fun f => (⟨f, edgeBellGate f⟩ : EdgeGate L 2)))
    (productGround (fun _ => 0))
  unfold bellLayerState
  rw [hr]
  simp only [runEdgeLayers, bellEdgeLayer, List.map_cons, List.map_nil,
    List.flatten_cons, List.flatten_nil, List.append_nil, List.map_map]
  change reducedDensity
    (runLocalGates ((es.erase e).map (fun f => (⟨EdgeSites f, edgeBellGate f⟩ : LocalGate L 2)))
      (asMap (liftLocal (EdgeSites e) (edgeBellGate e).val) (productGround (fun _ => 0)))) B = _
  rw [edgeBellGate_prepares]
  apply reducedDensity_run_disjoint
  intro g hg
  obtain ⟨f, hf, rfl⟩ := List.mem_map.mp hg
  exact ((List.pairwise_cons.mp hn).1 f hf).mono_left hB

/-- Every selected whole-edge marginal agrees with its actual single-edge preparation. -/
theorem bellLayerState_reducedDensity (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (e : Edge L) (he : e ∈ es) :
    reducedDensity (bellLayerState es hd) (EdgeSites e) =
      reducedDensity (edgeBellState e) (EdgeSites e) :=
  bellLayer_reduction_subset es hd e he _ (Finset.Subset.refl _)

/-- The whole selected pair is a pure Bell state, not merely two mixed endpoints. -/
theorem bellLayerState_reduction (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (e : Edge L) (he : e ∈ es) :
    reducedMState (bellLayerState es hd) (bellLayerState_norm es hd) (EdgeSites e) =
      MState.pure (edgeBellKet e) := by
  rw [← edgeBellState_reduction e]
  apply MState.ext_m
  exact bellLayerState_reducedDensity es hd e he

private theorem bellLayer_endpoint_entropy (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (e : Edge L) (he : e ∈ es) (v : Vertex L) (hv : v ∈ EdgeSites e) :
    vonNeumannEntropy (bellLayerState es hd) {v} =
      vonNeumannEntropy (edgeBellState e) {v} := by
  rw [vonNeumannEntropy_eq_library _ (bellLayerState_norm es hd),
    vonNeumannEntropy_eq_library _ (edgeBellState_norm e)]
  congr 1
  apply MState.ext_m
  exact bellLayer_reduction_subset es hd e he _ (Finset.singleton_subset_iff.mpr hv)

/-- Both endpoint entropies remain exactly log two in the full Bell layer output. -/
theorem bellLayerState_endpoint_entropies (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (e : Edge L) (he : e ∈ es) :
    vonNeumannEntropy (bellLayerState es hd) {e.val.1} = Real.log 2 ∧
      vonNeumannEntropy (bellLayerState es hd) {e.val.2} = Real.log 2 := by
  constructor
  · rw [bellLayer_endpoint_entropy es hd e he e.val.1 (by simp [EdgeSites]),
      edgeBellState_entropy_left]
  · rw [bellLayer_endpoint_entropy es hd e he e.val.2 (by simp [EdgeSites]),
      edgeBellState_entropy_right]

/-- The explicit local terms from the layer construction have this same Bell output
as their unique ground state, with a full-system gap lower bound of one. -/
theorem bellLayerState_local_ground (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f))) :
    IsGridHamiltonian 2 (layerDressedOnsite (bellEdgeLayer es hd) (fun _ => 0))
      (layerDressedInteraction (bellEdgeLayer es hd) (fun _ => 0)) ∧
    UniqueGround (Hamiltonian (layerDressedOnsite (bellEdgeLayer es hd) (fun _ => 0))
      (layerDressedInteraction (bellEdgeLayer es hd) (fun _ => 0))) (bellLayerState es hd) 0 ∧
    FullSystemGap (Hamiltonian (layerDressedOnsite (bellEdgeLayer es hd) (fun _ => 0))
      (layerDressedInteraction (bellEdgeLayer es hd) (fun _ => 0))) (bellLayerState es hd) 0 1 :=
  ⟨layerDressed_isGrid _ _, layerDressed_ground_gap _ _⟩

-- The empty list prepares the product vector; the model remains well defined.
example : bellLayerState ([] : List (Edge L)) (by simp) = productGround (fun _ => 0) := rfl

-- Two nontrivial Bell gates simultaneously give two distinct pure Bell pair marginals.
example : ∃ (es : List (Edge 2))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f))),
    es.length = 2 ∧ ∀ e ∈ es,
      reducedMState (bellLayerState es hd) (bellLayerState_norm es hd) (EdgeSites e) =
        MState.pure (edgeBellKet e) ∧
      vonNeumannEntropy (bellLayerState es hd) {e.val.1} = Real.log 2 ∧
      vonNeumannEntropy (bellLayerState es hd) {e.val.2} = Real.log 2 := by
  let e : Edge 2 := ⟨((0, 0), (0, 1)), Or.inr ⟨rfl, rfl⟩⟩
  let f : Edge 2 := ⟨((1, 0), (1, 1)), Or.inr ⟨rfl, rfl⟩⟩
  have hd : [e, f].Pairwise (fun a b => Disjoint (EdgeSites a) (EdgeSites b)) := by
    simp [EdgeSites, e, f]
  refine ⟨[e, f], hd, rfl, ?_⟩
  intro g hg
  exact ⟨bellLayerState_reduction _ hd g hg, bellLayerState_endpoint_entropies _ hd g hg⟩

-- A repeated edge cannot be used as two disjoint Bell gates.
example (e : Edge L) : ¬ [e, e].Pairwise
    (fun a b => Disjoint (EdgeSites a) (EdgeSites b)) := by
  intro h
  have hd := (List.pairwise_cons.mp h).1 e (by simp)
  exact Finset.disjoint_left.mp hd (by simp [EdgeSites] : e.val.1 ∈ EdgeSites e)
    (by simp [EdgeSites])

#check bellLayerState_reduction
#check bellLayerState_local_ground
assert_pure_kernel bellEdgeLayer
assert_pure_kernel bellLayerState
assert_pure_kernel bellLayerState_norm
assert_pure_kernel bellLayerState_reducedDensity
assert_pure_kernel bellLayerState_reduction
assert_pure_kernel bellLayerState_endpoint_entropies
assert_pure_kernel bellLayerState_local_ground
#print axioms bellLayerState_reduction
#print axioms bellLayerState_endpoint_entropies
#print axioms bellLayerState_local_ground
end PhysProof.GridAreaLaw
