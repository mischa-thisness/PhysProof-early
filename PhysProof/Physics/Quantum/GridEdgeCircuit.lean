import PhysProof.Physics.Quantum.GridCircuitEntropy

/-!
# Counting cut crossings in an edge circuit

For gates on nearest-neighbor edges, the exact support-based entropy allowance
is zero off the cut and two log q on the cut. The entropy of a circuit-prepared
product state is therefore bounded by its number of crossing gates. Relating
that number to boundary size and bounded depth is a separate combinatorial
step; no bounded-depth preparation of an arbitrary gapped state is asserted.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridQuantumState

structure EdgeGate (L q : ℕ) where
  edge : Edge L
  unitary : Matrix.unitaryGroup (RegionConfiguration q (EdgeSites edge)) ℂ

variable {L q : ℕ}

def EdgeGate.toLocalGate (g : EdgeGate L q) : LocalGate L q :=
  ⟨EdgeSites g.edge, g.unitary⟩

def EdgeGate.Crosses (g : EdgeGate L q) (A : Finset (Vertex L)) : Prop :=
  (g.edge.val.1 ∈ A ∧ g.edge.val.2 ∉ A) ∨
  (g.edge.val.1 ∉ A ∧ g.edge.val.2 ∈ A)

instance (g : EdgeGate L q) (A : Finset (Vertex L)) : Decidable (g.Crosses A) := by
  unfold EdgeGate.Crosses
  infer_instance

/-- An edge contributes precisely when its endpoints lie on opposite sides. -/
theorem EdgeGate.entropyCost (g : EdgeGate L q) (A : Finset (Vertex L)) :
    g.toLocalGate.entropyCost A = if g.Crosses A then 2 * Real.log q else 0 := by
  classical
  by_cases h₁ : g.edge.val.1 ∈ A <;> by_cases h₂ : g.edge.val.2 ∈ A
  · have hs : g.toLocalGate.support ⊆ A := by
      simp [EdgeGate.toLocalGate, EdgeSites, Finset.insert_subset_iff,
        Finset.singleton_subset_iff, h₁, h₂]
    rw [LocalGate.entropyCost_eq_zero_of_subset _ _ hs]
    simp [EdgeGate.Crosses, h₁, h₂]
  · have hi : A ∩ EdgeSites g.edge = {g.edge.val.1} := by
      ext v
      simp only [Finset.mem_inter, EdgeSites, Finset.mem_insert, Finset.mem_singleton]
      aesop
    have ho : Aᶜ ∩ EdgeSites g.edge = {g.edge.val.2} := by
      ext v
      simp only [Finset.mem_inter, Finset.mem_compl, EdgeSites,
        Finset.mem_insert, Finset.mem_singleton]
      aesop
    simp [EdgeGate.toLocalGate, LocalGate.entropyCost, hi, ho, EdgeGate.Crosses, h₁, h₂]
  · have hi : A ∩ EdgeSites g.edge = {g.edge.val.2} := by
      ext v
      simp only [Finset.mem_inter, EdgeSites, Finset.mem_insert, Finset.mem_singleton]
      aesop
    have ho : Aᶜ ∩ EdgeSites g.edge = {g.edge.val.1} := by
      ext v
      simp only [Finset.mem_inter, Finset.mem_compl, EdgeSites,
        Finset.mem_insert, Finset.mem_singleton]
      aesop
    simp [EdgeGate.toLocalGate, LocalGate.entropyCost, hi, ho, EdgeGate.Crosses, h₁, h₂]
  · have hd : Disjoint A g.toLocalGate.support := by
      apply Finset.disjoint_left.mpr
      intro v hv hg
      simp only [EdgeGate.toLocalGate, EdgeSites, Finset.mem_insert,
        Finset.mem_singleton] at hg
      rcases hg with rfl | rfl <;> contradiction
    rw [LocalGate.entropyCost_eq_zero_of_disjoint _ _ hd]
    simp [EdgeGate.Crosses, h₁, h₂]

def edgeCrossingCount (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) : ℕ :=
  (gs.filter (fun g => g.Crosses A)).length

theorem edgeCircuit_cost_sum (gs : List (EdgeGate L q)) (A : Finset (Vertex L)) :
    (gs.map (fun g => g.toLocalGate.entropyCost A)).sum =
      2 * Real.log q * edgeCrossingCount gs A := by
  induction gs with
  | nil => simp [edgeCrossingCount]
  | cons g gs ih =>
    by_cases h : g.Crosses A <;>
      simp [List.map_cons, List.sum_cons, EdgeGate.entropyCost, h,
        edgeCrossingCount, Nat.cast_add, mul_add] at *
    <;> linarith

/-- Every crossing gate contributes at most two log q to the final entropy. -/
theorem entropy_edge_circuit_product_le (gs : List (EdgeGate L q))
    (A : Finset (Vertex L)) (c : Configuration L q) :
    vonNeumannEntropy (runLocalGates (gs.map EdgeGate.toLocalGate) (productGround c)) A ≤
      2 * Real.log q * edgeCrossingCount gs A := by
  have h := entropy_circuit_product_le (gs.map EdgeGate.toLocalGate) A c
  simpa only [List.map_map, Function.comp_def, edgeCircuit_cost_sum] using h

example (c : Configuration 2 2) :
    vonNeumannEntropy
      (runLocalGates [bellLocalGate] (productGround c)) {(0, 1)} ≤ 2 * Real.log 2 := by
  let g : EdgeGate 2 2 := ⟨bellGridEdge, bellEdgeGate⟩
  have h := entropy_edge_circuit_product_le [g] {(0, 1)} c
  simpa [g, EdgeGate.toLocalGate, bellLocalGate, edgeCrossingCount,
    EdgeGate.Crosses, EdgeSites, bellGridEdge, bellEdge] using h

#check EdgeGate
#check edgeCrossingCount
assert_pure_kernel EdgeGate.entropyCost
assert_pure_kernel edgeCircuit_cost_sum
assert_pure_kernel entropy_edge_circuit_product_le
end PhysProof.GridQuantumState
