import PhysProof.Targets.GridThreeBoxClusterControls

/-!
# Exact nearest-neighbor preparation of the negative-I₃ cluster control

Two disjoint canonical Bell edge blocks on G–F and K–H, followed by controlled-Z
on H–G, prepare the actual signed four-branch cluster vector from the zero basis
state. The proof keeps the positive Bell phase and earns equality of vectors
before reusing the existing entropy calculation.

The circuit has two layers of arbitrary two-site unitary blocks and three
pairwise distinct geometric edges, hence edge-use multiplicity at most one.
Each Bell block is itself Hadamard followed by CNOT in forward-edge coordinates.
This is not a two-round elementary H/CNOT/CZ schedule, an optimal-depth result,
an entropy-bound saturation, or a Hamiltonian/gap construction.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState

-- Adapted from the private zero-column method in GridTwoLayerSharpness.
-- All sums below range over one local edge, never all grid configurations.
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

private def gfEdge : Edge 3 := ⟨((1, 1), (1, 2)), Or.inr ⟨rfl, rfl⟩⟩
private def khEdge : Edge 3 := ⟨((0, 0), (0, 1)), Or.inr ⟨rfl, rfl⟩⟩
private def hgEdge : Edge 3 := ⟨((0, 1), (1, 1)), Or.inl ⟨rfl, rfl⟩⟩

private def pairEdges : List (Edge 3) := [gfEdge, khEdge]
private theorem pairEdges_disjoint : pairEdges.Pairwise
    (fun e f => Disjoint (EdgeSites e) (EdgeSites f)) := by decide

private def initialBellLayer : EdgeLayer 3 2 :=
  bellEdgeLayer pairEdges.reverse (by decide)

private def czPhase (p : Fin 2 × Fin 2) : ℂ :=
  if p.1 = 1 ∧ p.2 = 1 then -1 else 1

private theorem controlledZ_diagonal :
    (Qubit.controllize Qubit.Z).val = Matrix.diagonal czPhase := by
  ext ⟨a, b⟩ ⟨c, d⟩
  fin_cases a <;> fin_cases b <;> fin_cases c <;> fin_cases d <;>
    norm_num [Qubit.controllize, Qubit.Z, czPhase, Matrix.diagonal_apply]

/-- Controlled-Z on the actual nearest-neighbor H–G edge. -/
def threeBoxClusterCZ : EdgeGate 3 2 :=
  ⟨hgEdge, reindexUnitary (edgeBellCoordinates hgEdge) (Qubit.controllize Qubit.Z)⟩

/-- The named gate multiplies each actual amplitude by its two-site phase. -/
theorem threeBoxClusterCZ_apply (Ω : State 3 2) (x : Configuration 3 2) :
    threeBoxClusterCZ.toLocalGate.apply Ω x =
      (if x (0, 1) = 1 ∧ x (1, 1) = 1 then (-1 : ℂ) else 1) * Ω x := by
  change asMap (liftLocal (EdgeSites hgEdge)
    ((Qubit.controllize Qubit.Z).val.submatrix (edgeBellCoordinates hgEdge)
      (edgeBellCoordinates hgEdge))) Ω x = _
  rw [controlledZ_diagonal, Matrix.submatrix_diagonal_equiv, liftLocal_diagonal]
  have hc : edgeBellCoordinates hgEdge (fun v => x v.val) = (x (0, 1), x (1, 1)) := rfl
  exact congrFun (Matrix.ofLp_toEuclideanCLM _ Ω) x |>.trans
    (by simp [Matrix.mulVec_diagonal, hc, czPhase])

/-- Two Bell blocks in one disjoint layer, then the single connecting phase gate. -/
def threeBoxClusterCircuit : List (EdgeLayer 3 2) :=
  [initialBellLayer, ⟨[threeBoxClusterCZ], by simp⟩]

private def branchIndex (x : Configuration 3 2) : Fin 4 :=
  (finProdFinEquiv (m := 2) (n := 2)) (x (1, 2), x (0, 1))

private theorem clusterConfiguration_injective :
    Function.Injective threeBoxClusterConfiguration := by
  intro i j h
  apply (finProdFinEquiv (m := 2) (n := 2)).symm.injective
  apply Prod.ext
  · have ha := congrFun h (1, 2)
    change ((finProdFinEquiv (m := 2) (n := 2)).symm i).1 =
      ((finProdFinEquiv (m := 2) (n := 2)).symm j).1 at ha
    exact ha
  · have hb := congrFun h (0, 1)
    change ((finProdFinEquiv (m := 2) (n := 2)).symm i).2 =
      ((finProdFinEquiv (m := 2) (n := 2)).symm j).2 at hb
    exact hb

private theorem branch_condition (i : Fin 4) :
    bellCondition pairEdges (threeBoxClusterConfiguration i) := by
  constructor
  · intro e he
    simp only [pairEdges, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> rfl
  · intro ⟨a, b⟩ hv
    have hgf := hv gfEdge (by simp [pairEdges])
    have hkh := hv khEdge (by simp [pairEdges])
    fin_cases a <;> fin_cases b <;>
      simp_all [EdgeSites, gfEdge, khEdge, threeBoxClusterConfiguration]

private theorem condition_eq_branch (x : Configuration 3 2)
    (h : bellCondition pairEdges x) : x = threeBoxClusterConfiguration (branchIndex x) := by
  have hgf := h.1 gfEdge (by simp [pairEdges])
  have hkh := h.1 khEdge (by simp [pairEdges])
  change x (1, 1) = x (1, 2) at hgf
  change x (0, 0) = x (0, 1) at hkh
  funext v
  change x v = if v = (1, 2) ∨ v = (1, 1) then
    ((finProdFinEquiv (m := 2) (n := 2)).symm
      ((finProdFinEquiv (m := 2) (n := 2)) (x (1, 2), x (0, 1)))).1
    else if v = (0, 1) ∨ v = (0, 0) then
      ((finProdFinEquiv (m := 2) (n := 2)).symm
        ((finProdFinEquiv (m := 2) (n := 2)) (x (1, 2), x (0, 1)))).2 else 0
  simp only [Equiv.symm_apply_apply]
  by_cases ha : v = (1, 2) ∨ v = (1, 1)
  · rcases ha with rfl | rfl <;> simp [hgf]
  · by_cases hb : v = (0, 1) ∨ v = (0, 0)
    · rcases hb with rfl | rfl <;> simp [hkh]
    · have hz : x v = 0 := h.2 v (by
        intro e he
        simp only [pairEdges, List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with rfl | rfl <;> simp_all [EdgeSites, gfEdge, khEdge])
      simp [ha, hb, hz]

private theorem bell_layer_amplitude (x : Configuration 3 2) :
    runEdgeLayers [initialBellLayer] (productGround (fun _ => 0)) x =
      if bellCondition pairEdges x then (1 / 2 : ℂ) else 0 := by
  change reverseBellRun pairEdges x = _
  rw [reverseBellRun_apply pairEdges pairEdges_disjoint]
  have hs : bellScalar ^ 2 = (1 / 2 : ℂ) := by
    have hr : (Real.sqrt 2 : ℂ) ^ 2 = 2 := by
      norm_cast
      exact Real.sq_sqrt (by norm_num)
    dsimp [bellScalar]
    rw [div_pow, hr]
    norm_num
  change (if bellCondition pairEdges x then bellScalar ^ 2 else 0) = _
  rw [hs]

private theorem cluster_amplitude (x : Configuration 3 2) :
    threeBoxClusterState x =
      (if x (0, 1) = 1 ∧ x (1, 1) = 1 then (-1 : ℂ) else 1) *
        (if bellCondition pairEdges x then (1 / 2 : ℂ) else 0) := by
  change (∑ i : Fin 4, (if x = threeBoxClusterConfiguration i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp only [ite_mul, one_mul, zero_mul]
  by_cases hx : bellCondition pairEdges x
  · have he := condition_eq_branch x hx
    rw [ite_eq_left hx]
    have hxi (i : Fin 4) : x = threeBoxClusterConfiguration i ↔ branchIndex x = i := by
      constructor
      · intro h
        exact clusterConfiguration_injective (he.symm.trans h)
      · intro h
        exact he.trans (congrArg threeBoxClusterConfiguration h)
    simp only [hxi, Finset.sum_ite_eq, Finset.mem_univ, ite_true]
    have hgf := hx.1 gfEdge (by simp [pairEdges])
    change x (1, 1) = x (1, 2) at hgf
    rw [hgf]
    generalize ha : x (1, 2) = a
    generalize hb : x (0, 1) = b
    fin_cases a <;> fin_cases b <;> norm_num [branchIndex, ha, hb, finProdFinEquiv]
  · have hn (i : Fin 4) : x ≠ threeBoxClusterConfiguration i := by
      intro he
      exact hx (he ▸ branch_condition i)
    simp [hx, hn]

/-- The actual nearest-neighbor executor prepares exactly the signed cluster vector. -/
theorem threeBoxClusterCircuit_prepares :
    runEdgeLayers threeBoxClusterCircuit (productGround (fun _ => 0)) =
      threeBoxClusterState := by
  change runEdgeLayers ([initialBellLayer] ++ [⟨[threeBoxClusterCZ], by simp⟩]) _ = _
  rw [runEdgeLayers_append]
  ext x
  change threeBoxClusterCZ.toLocalGate.apply
    (runEdgeLayers [initialBellLayer] (productGround (fun _ => 0))) x = _
  rw [threeBoxClusterCZ_apply, bell_layer_amplitude, cluster_amplitude]

/-- Two composite edge layers use three distinct geometric edges, each at most once. -/
theorem threeBoxClusterCircuit_resources :
    threeBoxClusterCircuit.length = 2 ∧
    ((threeBoxClusterCircuit.map EdgeLayer.gates).flatten).length = 3 ∧
    (((threeBoxClusterCircuit.map EdgeLayer.gates).flatten).map EdgeGate.edge).Nodup ∧
    ∀ e : Edge 3,
      (((threeBoxClusterCircuit.map EdgeLayer.gates).flatten).map EdgeGate.edge).count e ≤ 1 := by
  have hn : (((threeBoxClusterCircuit.map EdgeLayer.gates).flatten).map EdgeGate.edge).Nodup :=
    by decide
  exact ⟨rfl, rfl, hn, fun e => List.nodup_iff_count.mp hn e⟩

/-- Negative tripartite information belongs to the actually executed circuit output. -/
theorem threeBoxClusterCircuit_information :
    tripartiteInformation (runEdgeLayers threeBoxClusterCircuit (productGround (fun _ => 0)))
        threeBoxBellF threeBoxBellG threeBoxBellH = -Real.log 2 ∧
    tripartiteInformation (runEdgeLayers threeBoxClusterCircuit (productGround (fun _ => 0)))
        threeBoxBellF threeBoxBellG threeBoxBellH < 0 := by
  rw [threeBoxClusterCircuit_prepares]
  exact ⟨threeBoxCluster_tripartiteInformation, threeBoxCluster_tripartiteInformation_neg⟩

-- Controlled-Z is an actual involution on every grid vector, not just this input.
example (Ω : State 3 2) : threeBoxClusterCZ.toLocalGate.apply
    (threeBoxClusterCZ.toLocalGate.apply Ω) = Ω := by
  ext x
  rw [threeBoxClusterCZ_apply, threeBoxClusterCZ_apply]
  split_ifs <;> ring

-- The phase gate by itself fixes the actual all-zero basis vector.
example : threeBoxClusterCZ.toLocalGate.apply (productGround (fun _ => 0)) =
    productGround (fun _ => 0) := by
  ext x
  rw [threeBoxClusterCZ_apply]
  by_cases hx : x = (fun _ => 0)
  · subst x
    simp
  · simp [productGround, hx]

-- Actual preparation preserves normalization.
example : ‖runEdgeLayers threeBoxClusterCircuit (productGround (fun _ => 0))‖ = 1 := by
  rw [threeBoxClusterCircuit_prepares]
  exact threeBoxClusterState_norm

-- Without the connecting phase, the two independent Bell pairs have I₃ zero.
example : tripartiteInformation
    (runEdgeLayers [initialBellLayer] (productGround (fun _ => 0)))
      threeBoxBellF threeBoxBellG threeBoxBellH = 0 := by
  change tripartiteInformation (bellLayerState pairEdges.reverse (by decide)) _ _ _ = 0
  rw [tripartiteInformation_eq_vonNeumannEntropy]
  simp only [bellLayerState_entropy_eq_crossingCount]
  norm_num [initialBellLayer, bellEdgeLayer, pairEdges, gfEdge, khEdge, edgeCrossingCount,
    EdgeGate.Crosses, threeBoxBellF, threeBoxBellG, threeBoxBellH,
    threeBoxBellBox1, threeBoxBellBox2, threeBoxBellBox3]
  ring

#check threeBoxClusterCZ_apply
#check threeBoxClusterCircuit_prepares
#check threeBoxClusterCircuit_resources
assert_pure_kernel threeBoxClusterCZ
assert_pure_kernel threeBoxClusterCZ_apply
assert_pure_kernel threeBoxClusterCircuit
assert_pure_kernel threeBoxClusterCircuit_prepares
assert_pure_kernel threeBoxClusterCircuit_resources
assert_pure_kernel threeBoxClusterCircuit_information
#print axioms threeBoxClusterCircuit_prepares
#print axioms threeBoxClusterCircuit_resources
#print axioms threeBoxClusterCircuit_information
end PhysProof.GridAreaLaw
