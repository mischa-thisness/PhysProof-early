import PhysProof.Targets.GridCircuitDepthLowerBound
import PhysProof.Physics.Quantum.GridLocalSupport

/-!
# A parallel layer has no preferred internal schedule

Disjoint local supports imply commutation of the actual extended operators.
Consequently permuting the gates within any valid `EdgeLayer` preserves the
executed grid vector, for every input vector. This supplies the scheduling
invariance of the layer model used by the circuit-depth bounds.

Layers themselves remain ordered: gates in different layers may overlap and
need not commute. No preparation circuit or ground-state property is asserted.
-/
set_option autoImplicit false
noncomputable section

namespace PhysProof.GridQuantumState
variable {L q : ℕ}

/-- Disjoint local gates commute on the actual state vector, without a
normalization assumption on that vector. -/
theorem LocalGate.apply_comm_of_disjoint (g h : LocalGate L q)
    (hd : Disjoint g.support h.support) (Ω : State L q) :
    g.apply (h.apply Ω) = h.apply (g.apply Ω) := by
  have hc : Commute (liftLocal g.support g.unitary.val)
      (liftLocal h.support h.unitary.val) :=
    SupportedOn.commute_of_disjoint ⟨_, rfl⟩ ⟨_, rfl⟩ hd
  have he := congrArg (fun a : Operator L q => asMap a Ω) hc.eq
  simpa only [LocalGate.apply, asMap, map_mul, mul_apply_eq_comp] using he

/-- An identity gate acts as the identity even when its declared support is nonempty. -/
theorem LocalGate.apply_identity (A : Finset (Vertex L)) (Ω : State L q) :
    (LocalGate.mk A 1).apply Ω = Ω := by
  simp [LocalGate.apply, liftLocal_one, asMap]

/-- Appending gate lists executes the first list and then the second. -/
theorem runLocalGates_append (gs hs : List (LocalGate L q)) (Ω : State L q) :
    runLocalGates (gs ++ hs) Ω = runLocalGates hs (runLocalGates gs Ω) := by
  induction gs generalizing Ω with
  | nil => rfl
  | cons g gs ih => exact ih (g.apply Ω)

/-- A permutation of a pairwise-disjoint list of local gates has exactly the
same execution, including on unnormalized vectors. -/
theorem runLocalGates_eq_of_perm_disjoint {gs hs : List (LocalGate L q)}
    (hp : gs.Perm hs)
    (hd : gs.Pairwise (fun g h => Disjoint g.support h.support))
    (Ω : State L q) : runLocalGates gs Ω = runLocalGates hs Ω := by
  induction hp generalizing Ω with
  | nil => rfl
  | cons g hp ih =>
      exact ih hd.tail (g.apply Ω)
  | swap g h gs =>
      have hgh := (List.pairwise_cons.mp hd).1 g (by simp)
      simpa only [runLocalGates] using
        congrArg (runLocalGates gs) (g.apply_comm_of_disjoint h hgh.symm Ω)
  | trans hp₁ hp₂ ih₁ ih₂ =>
      exact (ih₁ hd Ω).trans (ih₂ (hp₁.pairwise hd (fun h => h.symm)) Ω)

end PhysProof.GridQuantumState

namespace PhysProof.GridAreaLaw
open GridQuantumState
variable {L q : ℕ}

/-- Reorder an existing layer without changing its gates or support condition. -/
def EdgeLayer.reorder (layer : EdgeLayer L q) (gs : List (EdgeGate L q))
    (hp : layer.gates.Perm gs) : EdgeLayer L q :=
  ⟨gs, hp.pairwise layer.disjoint (fun h => h.symm)⟩

/-- A valid layer's execution is independent of its internal gate ordering. -/
theorem EdgeLayer.run_eq_of_perm (a b : EdgeLayer L q) (hp : a.gates.Perm b.gates)
    (Ω : State L q) : runEdgeLayers [a] Ω = runEdgeLayers [b] Ω := by
  have hd : (a.gates.map EdgeGate.toLocalGate).Pairwise
      (fun g h => Disjoint g.support h.support) := by
    simpa only [List.pairwise_map, EdgeGate.toLocalGate] using a.disjoint
  simpa [runEdgeLayers] using
    runLocalGates_eq_of_perm_disjoint (hp.map EdgeGate.toLocalGate) hd Ω

/-- Layer-list execution splits at any boundary between layers. -/
theorem runEdgeLayers_append (as bs : List (EdgeLayer L q)) (Ω : State L q) :
    runEdgeLayers (as ++ bs) Ω = runEdgeLayers bs (runEdgeLayers as Ω) := by
  simp only [runEdgeLayers, List.map_append, List.flatten_append, runLocalGates_append]

/-- Reorder gates independently in each layer while preserving the sequence of
layers: the final state is unchanged. -/
theorem runEdgeLayers_eq_of_layerwise_perm {as bs : List (EdgeLayer L q)}
    (hp : List.Forall₂ (fun a b => a.gates.Perm b.gates) as bs) (Ω : State L q) :
    runEdgeLayers as Ω = runEdgeLayers bs Ω := by
  induction hp generalizing Ω with
  | nil => rfl
  | @cons a b as bs hab htail ih =>
      change runEdgeLayers ([a] ++ as) Ω = runEdgeLayers ([b] ++ bs) Ω
      rw [runEdgeLayers_append, runEdgeLayers_append, a.run_eq_of_perm b hab]
      exact ih _

/-- Reversing a layer is a concrete legal scheduling change. -/
example (layer : EdgeLayer L q) (Ω : State L q) :
    runEdgeLayers [layer] Ω =
      runEdgeLayers [layer.reorder layer.gates.reverse (List.reverse_perm _).symm] Ω := by
  exact layer.run_eq_of_perm _ (List.reverse_perm _).symm Ω

/-- The disjoint-support hypothesis is satisfiable on a nonempty four-site grid. -/
example (g h : LocalGate 2 2)
    (hg : g.support = {(0, 0)}) (hh : h.support = {(1, 1)}) (Ω : State 2 2) :
    runLocalGates [g, h] Ω = runLocalGates [h, g] Ω := by
  apply runLocalGates_eq_of_perm_disjoint (List.Perm.swap _ _ _)
  simp only [List.pairwise_cons, List.mem_singleton, forall_eq, List.not_mem_nil,
    false_implies, implies_true, List.Pairwise.nil, and_true]
  rw [hg, hh]
  decide

/-- A real entangling gate and an identity gate on a disjoint nonempty region
prepare the same Bell vector in either schedule. -/
example :
    let idle : LocalGate 2 2 := ⟨{(1, 1)}, 1⟩
    let Ω := productGround (fun _ : Vertex 2 => (0 : Fin 2))
    runLocalGates [bellLocalGate, idle] Ω = bellGridState ∧
      runLocalGates [idle, bellLocalGate] Ω = bellGridState := by
  dsimp
  have hb : bellLocalGate.apply
      (productGround (fun _ : Vertex 2 => (0 : Fin 2))) = bellGridState :=
    bellEdgeGate_prepares
  simp only [runLocalGates, LocalGate.apply_identity, hb, and_self]

/-- The same nonempty support twice does not satisfy the scheduling hypothesis. -/
example : ¬ Disjoint ({(0, 0)} : Finset (Vertex 2)) {(0, 0)} := by decide

#check EdgeLayer.reorder
#check runEdgeLayers_eq_of_layerwise_perm
assert_pure_kernel LocalGate.apply_comm_of_disjoint
assert_pure_kernel LocalGate.apply_identity
assert_pure_kernel runLocalGates_append
assert_pure_kernel runLocalGates_eq_of_perm_disjoint
assert_pure_kernel EdgeLayer.reorder
assert_pure_kernel EdgeLayer.run_eq_of_perm
assert_pure_kernel runEdgeLayers_append
assert_pure_kernel runEdgeLayers_eq_of_layerwise_perm
#print axioms runEdgeLayers_eq_of_layerwise_perm
end PhysProof.GridAreaLaw
