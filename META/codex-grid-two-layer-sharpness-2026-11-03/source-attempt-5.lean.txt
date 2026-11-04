import PhysProof.Targets.GridSwapBoundary
import PhysProof.Targets.GridBellLayer

/-!
# Two layers from a basis product saturate the edge-use boundary bound

Eight disjoint internal Bell gates prepare exactly `swapBoundaryInput`, including
its positive phase. The four middle SWAPs then produce the specified maximal
cut state. The actual circuit has two layers and twelve distinct edges, so every
edge is used at most once. Its entropy `8 * log 2` attains the factor-two boundary
bound with edge-use multiplicity one. The depth-two upper bound is larger and
is not asserted to be sharp. No Hamiltonian or spectral-gap claim is made.

The preparation proof uses a local zero-column identity and an induction over
disjoint pairs. It never enumerates the global qubit configuration space.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators
namespace PhysProof.GridAreaLaw
open GridQuantumState

private def clearEdge {L : ℕ} (e : Edge L) (x : Configuration L 2) : Configuration L 2 :=
  fun v => if v ∈ EdgeSites e then 0 else x v

private def bellCondition {L : ℕ} (es : List (Edge L)) (x : Configuration L 2) : Prop :=
  (∀ e ∈ es, x e.val.1 = x e.val.2) ∧
    ∀ v, (∀ e ∈ es, v ∉ EdgeSites e) → x v = 0

private instance {L : ℕ} (es : List (Edge L)) (x : Configuration L 2) :
    Decidable (bellCondition es x) := Classical.propDecidable _

private theorem clearEdge_eq {L : ℕ} (e : Edge L) (x : Configuration L 2)
    (h : ∀ v ∈ EdgeSites e, x v = 0) : clearEdge e x = x := by
  funext v
  by_cases hv : v ∈ EdgeSites e <;> simp [clearEdge, hv, h]

private theorem bellCondition_tail {L : ℕ} (e : Edge L) (es : List (Edge L))
    (hd : ∀ f ∈ es, Disjoint (EdgeSites e) (EdgeSites f)) (x : Configuration L 2) :
    bellCondition es x ↔
      (∀ v ∈ EdgeSites e, x v = 0) ∧ bellCondition es (clearEdge e x) := by
  constructor
  · intro h
    have hz : ∀ v ∈ EdgeSites e, x v = 0 := by
      intro v hv
      exact h.2 v (fun f hf => fun hvf => Finset.disjoint_left.mp (hd f hf) hv hvf)
    exact ⟨hz, by rwa [clearEdge_eq e x hz]⟩
  · rintro ⟨hz, h⟩
    rwa [clearEdge_eq e x hz] at h

private theorem bellCondition_cons {L : ℕ} (e : Edge L) (es : List (Edge L))
    (hd : ∀ f ∈ es, Disjoint (EdgeSites e) (EdgeSites f)) (x : Configuration L 2) :
    bellCondition (e :: es) x ↔
      x e.val.1 = x e.val.2 ∧ bellCondition es (clearEdge e x) := by
  have hf (f : Edge L) (hf : f ∈ es) (v : Vertex L) (hv : v ∈ EdgeSites f) :
      v ∉ EdgeSites e := fun he => Finset.disjoint_left.mp (hd f hf) he hv
  constructor
  · rintro ⟨hm, hz⟩
    refine ⟨hm e (by simp), ⟨?_, ?_⟩⟩
    · intro f hfe
      simpa [clearEdge, hf f hfe f.val.1 (by simp [EdgeSites]),
        hf f hfe f.val.2 (by simp [EdgeSites])] using hm f (by simp [hfe])
    · intro v hv
      by_cases he : v ∈ EdgeSites e
      · simp [clearEdge, he]
      · exact (by simpa [clearEdge, he] using hz v (by simpa using And.intro he hv))
  · rintro ⟨he, hm, hz⟩
    constructor
    · intro f hfe
      rcases List.mem_cons.mp hfe with rfl | hfe
      · exact he
      · simpa [clearEdge, hf f hfe f.val.1 (by simp [EdgeSites]),
          hf f hfe f.val.2 (by simp [EdgeSites])] using hm f hfe
    · intro v hv
      have hn : v ∉ EdgeSites e := hv e (by simp)
      simpa [clearEdge, hn] using hz v (fun f hf => hv f (by simp [hf]))

private theorem clearEdge_join {L : ℕ} (e : Edge L)
    (u : RegionConfiguration 2 (EdgeSites e)) (z : RegionConfiguration 2 (EdgeSites e)ᶜ) :
    clearEdge e (joinConfigurations (EdgeSites e) u z) =
      joinConfigurations (EdgeSites e) (fun _ => 0) z := by
  funext v
  by_cases hv : v ∈ EdgeSites e <;> simp [clearEdge, joinConfigurations, hv]

private theorem bellCondition_join {L : ℕ} (e : Edge L) (es : List (Edge L))
    (hd : ∀ f ∈ es, Disjoint (EdgeSites e) (EdgeSites f))
    (u : RegionConfiguration 2 (EdgeSites e)) (z : RegionConfiguration 2 (EdgeSites e)ᶜ) :
    bellCondition es (joinConfigurations (EdgeSites e) u z) ↔
      u = (fun _ => 0) ∧ bellCondition es (joinConfigurations (EdgeSites e) (fun _ => 0) z) := by
  rw [bellCondition_tail e es hd, clearEdge_join]
  constructor
  · rintro ⟨h, hb⟩
    refine ⟨?_, hb⟩
    funext v
    simpa [joinConfigurations, v.property] using h v.val v.property
  · rintro ⟨h, hb⟩
    refine ⟨?_, hb⟩
    intro v hv
    simp [joinConfigurations, hv, h]

private def reverseBellRun {L : ℕ} (es : List (Edge L)) : State L 2 :=
  runLocalGates (es.reverse.map (fun e => (⟨EdgeSites e, edgeBellGate e⟩ : LocalGate L 2)))
    (productGround (fun _ => 0))

private theorem reverseBellRun_cons {L : ℕ} (e : Edge L) (es : List (Edge L)) :
    reverseBellRun (e :: es) =
      asMap (liftLocal (EdgeSites e) (edgeBellGate e).val) (reverseBellRun es) := by
  simp [reverseBellRun, List.reverse_cons, List.map_append, runLocalGates_append,
    runLocalGates, LocalGate.apply]

private abbrev bellScalar : ℂ := 1 / (Real.sqrt 2 : ℂ)

private theorem reverseBellRun_apply {L : ℕ} (es : List (Edge L))
    (hd : es.Pairwise (fun e f => Disjoint (EdgeSites e) (EdgeSites f)))
    (x : Configuration L 2) :
    reverseBellRun es x = if bellCondition es x then bellScalar ^ es.length else 0 := by
  induction es generalizing x with
  | nil =>
    have he : bellCondition [] x ↔ x = (fun _ => 0) := by
      simp [bellCondition, funext_iff]
    simp [reverseBellRun, runLocalGates, productGround, PiLp.single_apply, he]
  | cons e es ih =>
    have hdis := (List.pairwise_cons.mp hd).1
    have hind := ih (List.pairwise_cons.mp hd).2
    let u : RegionConfiguration 2 (EdgeSites e) := fun v => x v.val
    let z : RegionConfiguration 2 (EdgeSites e)ᶜ := fun v => x v.val
    have hj : joinConfigurations (EdgeSites e) u z = x :=
      (configurationEquiv (EdgeSites e)).apply_symm_apply x
    have ha := coefficientMatrix_liftLocal (EdgeSites e) (edgeBellGate e).val
      (reverseBellRun es)
    have hentry := congrFun (congrFun ha u) z
    change asMap (liftLocal (EdgeSites e) (edgeBellGate e).val) (reverseBellRun es)
        (joinConfigurations (EdgeSites e) u z) =
      ∑ v, (edgeBellGate e).val u v *
        reverseBellRun es (joinConfigurations (EdgeSites e) v z) at hentry
    have hfactor (v : RegionConfiguration 2 (EdgeSites e)) :
        reverseBellRun es (joinConfigurations (EdgeSites e) v z) =
          if v = (fun _ => 0) then
            (if bellCondition es (joinConfigurations (EdgeSites e) (fun _ => 0) z)
              then bellScalar ^ es.length else 0) else 0 := by
      rw [hind]
      by_cases hv : v = (fun _ => 0)
      · subst v
        simp
      · have hn : ¬ bellCondition es (joinConfigurations (EdgeSites e) v z) :=
          fun h => hv ((bellCondition_join e es hdis v z).mp h).1
        simp [hv, hn]
    simp only [hfactor, mul_ite, mul_zero, Finset.sum_ite_eq', Finset.mem_univ,
      ite_true] at hentry
    have hcol : (edgeBellGate e).val u (fun _ => 0) =
        if x e.val.1 = x e.val.2 then bellScalar else 0 := by
      change bellPairGate.val (edgeBellCoordinates e u) (0, 0) = _
      rw [bellPairGate_zero_column]
      have hu : edgeBellCoordinates e u = (x e.val.1, x e.val.2) := rfl
      rw [hu]
      norm_num [Ket.MES, bellScalar]
    rw [hj] at hentry
    rw [reverseBellRun_cons, hentry, hcol]
    simp only [bellCondition_cons e es hdis]
    have hc : joinConfigurations (EdgeSites e) (fun _ => 0) z = clearEdge e x := by
      simpa only [hj] using (clearEdge_join e u z).symm
    rw [hc]
    by_cases hm : x e.val.1 = x e.val.2 <;>
      by_cases hz : bellCondition es (clearEdge e x) <;>
      simp [hm, hz, pow_succ, mul_comm]

private def leftInternalEdge (r : Fin 4) : Edge 4 :=
  ⟨((r, 0), (r, 1)), Or.inr ⟨rfl, rfl⟩⟩

private def rightInternalEdge (r : Fin 4) : Edge 4 :=
  ⟨((r, 2), (r, 3)), Or.inr ⟨rfl, rfl⟩⟩

private def internalEdges : List (Edge 4) :=
  [leftInternalEdge 0, rightInternalEdge 0, leftInternalEdge 1, rightInternalEdge 1,
    leftInternalEdge 2, rightInternalEdge 2, leftInternalEdge 3, rightInternalEdge 3]

/-- Eight disjoint internal Bell gates, in the executor order used below. -/
def internalBellLayer : EdgeLayer 4 2 :=
  bellEdgeLayer internalEdges.reverse (by decide)

private theorem internalBellLayer_apply (x : Configuration 4 2) :
    runEdgeLayers [internalBellLayer] (productGround (fun _ => 0)) x =
      if (fun r => x (r, 0)) = (fun r => x (r, 1)) ∧
          (fun r => x (r, 2)) = (fun r => x (r, 3)) then (1 / 16 : ℂ) else 0 := by
  change reverseBellRun internalEdges x = _
  rw [reverseBellRun_apply internalEdges (by decide)]
  have he : bellCondition internalEdges x ↔
      (fun r => x (r, 0)) = (fun r => x (r, 1)) ∧
        (fun r => x (r, 2)) = (fun r => x (r, 3)) := by
    simp [bellCondition, internalEdges, leftInternalEdge, rightInternalEdge,
      EdgeSites, funext_iff, Prod.forall, Fin.forall_fin_succ]
    tauto
  have hc : bellScalar ^ 2 = (1 / 2 : ℂ) := by
    norm_num [bellScalar, div_pow, ← Complex.ofReal_pow, Real.sq_sqrt]
  simp only [he]
  change (if _ then bellScalar ^ (2 * 4) else _) = _
  rw [pow_mul, hc]
  norm_num

/-- The first layer prepares the exact positive-phase cut-product vector. -/
theorem internalBellLayer_prepares :
    runEdgeLayers [internalBellLayer] (productGround (fun _ => 0)) = swapBoundaryInput := by
  ext x
  rw [internalBellLayer_apply]
  change _ =
    (Ket.MES (Fin 4 → Fin 2)).vec ((fun r => x (r, 0)), (fun r => x (r, 1))) *
    (Ket.MES (Fin 4 → Fin 2)).vec ((fun r => x (r, 2)), (fun r => x (r, 3)))
  by_cases h₁ : (fun r => x (r, 0)) = (fun r => x (r, 1)) <;>
    by_cases h₂ : (fun r => x (r, 2)) = (fun r => x (r, 3)) <;>
    norm_num [Ket.MES, h₁, h₂]

/-- One internal Bell layer followed by the four middle SWAPs. -/
def twoLayerCircuit : List (EdgeLayer 4 2) := [internalBellLayer, swapBoundaryLayer]

/-- Actual preparation from the all-zero basis vector, with exact phase. -/
theorem twoLayerCircuit_prepares :
    runEdgeLayers twoLayerCircuit (productGround (fun _ => 0)) =
      maximalCutState swapBoundaryCut swapBoundaryPairing := by
  change runEdgeLayers ([internalBellLayer] ++ [swapBoundaryLayer]) _ = _
  rw [runEdgeLayers_append, internalBellLayer_prepares, swapBoundaryLayer_prepares_maximalCut]

theorem twoLayerCircuit_entropy :
    vonNeumannEntropy (runEdgeLayers twoLayerCircuit (productGround (fun _ => 0)))
      swapBoundaryCut = 8 * Real.log 2 := by
  rw [twoLayerCircuit_prepares, vonNeumannEntropy_maximalCutState,
    swapBoundary_geometry.2.1]
  norm_num

/-- Two actual layers contain twelve distinct geometric edges and four crossings. -/
theorem twoLayerCircuit_geometry :
    twoLayerCircuit.length = 2 ∧
    ((twoLayerCircuit.map EdgeLayer.gates).flatten).length = 12 ∧
    (((twoLayerCircuit.map EdgeLayer.gates).flatten).map EdgeGate.edge).Nodup ∧
    edgeCrossingCount ((twoLayerCircuit.map EdgeLayer.gates).flatten) swapBoundaryCut = 4 ∧
    boundary swapBoundaryCut = 4 := by
  refine ⟨rfl, rfl, by decide, ?_, swapBoundary_geometry.2.2.1⟩
  change edgeCrossingCount (internalBellLayer.gates ++ swapBoundaryLayer.gates) swapBoundaryCut = 4
  have hi : edgeCrossingCount internalBellLayer.gates swapBoundaryCut = 0 := by
    norm_num [internalBellLayer, bellEdgeLayer, internalEdges, leftInternalEdge,
      rightInternalEdge, edgeCrossingCount, EdgeGate.Crosses, swapBoundaryCut]
  have ha : edgeCrossingCount (internalBellLayer.gates ++ swapBoundaryLayer.gates) swapBoundaryCut =
      edgeCrossingCount internalBellLayer.gates swapBoundaryCut +
        edgeCrossingCount swapBoundaryLayer.gates swapBoundaryCut := by
    simp only [edgeCrossingCount, List.filter_append, List.length_append]
  rw [ha, hi, swapBoundary_geometry.2.2.2, zero_add]

/-- Edge-use multiplicity is one, although the circuit has two layers. -/
theorem twoLayerCircuit_edge_use (e : Edge 4) :
    (((twoLayerCircuit.map EdgeLayer.gates).flatten).map EdgeGate.edge).count e ≤ 1 :=
  List.nodup_iff_count_le_one.mp twoLayerCircuit_geometry.2.2.1 e

/-- The basis-product circuit attains the edge-use-one factor-two boundary bound. -/
theorem twoLayerCircuit_sharp :
    ‖runEdgeLayers twoLayerCircuit (productGround (fun _ => 0))‖ = 1 ∧
    vonNeumannEntropy (runEdgeLayers twoLayerCircuit (productGround (fun _ => 0)))
        swapBoundaryCut = (2 * (1 : ℕ) * Real.log 2) * boundary swapBoundaryCut ∧
    Real.log 2 * boundary swapBoundaryCut <
      vonNeumannEntropy (runEdgeLayers twoLayerCircuit (productGround (fun _ => 0)))
        swapBoundaryCut := by
  refine ⟨?_, ?_, ?_⟩
  · rw [twoLayerCircuit_prepares]
    exact maximalCutState_norm _ _
  · rw [twoLayerCircuit_entropy, twoLayerCircuit_geometry.2.2.2.2]
    ring
  · rw [twoLayerCircuit_entropy, twoLayerCircuit_geometry.2.2.2.2]
    have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
    linarith

-- The first layer is genuinely normalized, and leaves the chosen cut entropy zero.
example : ‖runEdgeLayers [internalBellLayer] (productGround (fun _ => 0))‖ = 1 ∧
    vonNeumannEntropy (runEdgeLayers [internalBellLayer] (productGround (fun _ => 0)))
      swapBoundaryCut = 0 := by
  rw [internalBellLayer_prepares]
  exact ⟨swapBoundaryInput_norm, swapBoundaryInput_entropy⟩

-- The existing edge-use theorem applies to these actual gates at D=1.
example : vonNeumannEntropy (runEdgeLayers twoLayerCircuit (productGround (fun _ => 0)))
    swapBoundaryCut ≤ (2 * (1 : ℕ) * Real.log 2) * boundary swapBoundaryCut :=
  entropy_edge_circuit_le_boundary ((twoLayerCircuit.map EdgeLayer.gates).flatten)
    swapBoundaryCut (fun _ => 0) 1 twoLayerCircuit_edge_use

-- Layer count two gives a strictly larger bound; this is not depth-bound saturation.
example : vonNeumannEntropy (runEdgeLayers twoLayerCircuit (productGround (fun _ => 0)))
    swapBoundaryCut < (2 * twoLayerCircuit.length * Real.log 2) * boundary swapBoundaryCut := by
  rw [twoLayerCircuit_entropy, twoLayerCircuit_geometry.1, twoLayerCircuit_geometry.2.2.2.2]
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  norm_num
  linarith

#check internalBellLayer_prepares
#check twoLayerCircuit_sharp
assert_pure_kernel internalBellLayer
assert_pure_kernel internalBellLayer_prepares
assert_pure_kernel twoLayerCircuit
assert_pure_kernel twoLayerCircuit_prepares
assert_pure_kernel twoLayerCircuit_entropy
assert_pure_kernel twoLayerCircuit_geometry
assert_pure_kernel twoLayerCircuit_edge_use
assert_pure_kernel twoLayerCircuit_sharp
#print axioms internalBellLayer_prepares
#print axioms twoLayerCircuit_geometry
#print axioms twoLayerCircuit_sharp
end PhysProof.GridAreaLaw
