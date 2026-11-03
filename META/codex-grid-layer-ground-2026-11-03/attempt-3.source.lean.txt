import PhysProof.Targets.GridLayerOrder
import PhysProof.Physics.Quantum.GridEdgeGround

/-!
# Local gapped ground states prepared by one disjoint edge layer

Conjugating the product Hamiltonian by one pairwise-disjoint edge layer gives
an explicit onsite/edge decomposition. Untouched sites retain their original
onsite term; each selected edge receives the conjugated sum of its two original
onsite terms. Disjointness prevents either endpoint being counted twice.

Every local term has operator norm at most two. The actual executed vector is
the unique ground state at energy zero, with full-system gap lower bound one,
and obeys the existing entropy bound `2 log(q) * boundary` for every cut.
The number two bounds each term, not the norm of the total Hamiltonian.

Only one disjoint layer is treated. Multiple layers may spread supports beyond
edges. No exact extensive Bell-pair entropy formula or general gapped area law
is asserted; the original `UniformAreaLaw` target is unchanged.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridAreaLaw
open GridQuantumState

variable {L q : ℕ}

private def edgeGlobalUnitary (g : EdgeGate L q) :
    Matrix.unitaryGroup (Configuration L q) ℂ :=
  liftLocalUnitary (EdgeSites g.edge) g.unitary

private def gateListUnitary : List (EdgeGate L q) →
    Matrix.unitaryGroup (Configuration L q) ℂ
  | [] => 1
  | g :: gs => gateListUnitary gs * edgeGlobalUnitary g

private theorem conjugate_mul
    (U V : Matrix.unitaryGroup (Configuration L q) ℂ) (H : Operator L q) :
    conjugateHamiltonian (U * V) H =
      conjugateHamiltonian U (conjugateHamiltonian V H) := by
  simp [conjugateHamiltonian, Matrix.conjTranspose_mul, mul_assoc]

private theorem gateListUnitary_run (gs : List (EdgeGate L q)) (Ω : State L q) :
    unitaryStateEquiv (gateListUnitary gs) Ω =
      runLocalGates (gs.map EdgeGate.toLocalGate) Ω := by
  induction gs generalizing Ω with
  | nil => simp [gateListUnitary, unitaryStateEquiv_apply, asMap, runLocalGates]
  | cons g gs ih =>
    simpa [gateListUnitary, unitaryStateEquiv_apply, asMap, map_mul,
      mul_apply_eq_comp, runLocalGates, EdgeGate.toLocalGate,
      LocalGate.apply, edgeGlobalUnitary, liftLocalUnitary] using
        ih (g.toLocalGate.apply Ω)

private theorem conjugate_gateList_eq_of_disjoint
    (gs : List (EdgeGate L q)) (H : Operator L q) (S : Finset (Vertex L))
    (hH : SupportedOn H S)
    (hd : ∀ g ∈ gs, Disjoint S (EdgeSites g.edge)) :
    conjugateHamiltonian (gateListUnitary gs) H = H := by
  induction gs with
  | nil => simp [gateListUnitary, conjugateHamiltonian]
  | cons g gs ih =>
    rw [gateListUnitary, conjugate_mul,
      conjugateHamiltonian_eq_of_disjoint (edgeGlobalUnitary g) H hH
        (show SupportedOn (edgeGlobalUnitary g).val (EdgeSites g.edge) from ⟨g.unitary.val, rfl⟩)
        (hd g (by simp))]
    exact ih (fun k hk => hd k (by simp [hk]))

private theorem conjugate_gateList_supported
    (gs : List (EdgeGate L q)) (H : Operator L q) (S : Finset (Vertex L))
    (hH : SupportedOn H S)
    (hd : ∀ g ∈ gs, EdgeSites g.edge ⊆ S ∨ Disjoint S (EdgeSites g.edge)) :
    SupportedOn (conjugateHamiltonian (gateListUnitary gs) H) S := by
  induction gs generalizing H with
  | nil => simpa [gateListUnitary, conjugateHamiltonian] using hH
  | cons g gs ih =>
    rw [gateListUnitary, conjugate_mul]
    apply ih
    · have hU : SupportedOn (edgeGlobalUnitary g).val (EdgeSites g.edge) := ⟨g.unitary.val, rfl⟩
      rcases hd g (by simp) with hs | hs
      · exact SupportedOn.conjugateHamiltonian _ H (hU.mono hs) hH
      · rwa [conjugateHamiltonian_eq_of_disjoint _ H hH hU hs]
    · intro k hk
      exact hd k (by simp [hk])

/-- The actual unitary in executor order: the last gate multiplies on the left. -/
def layerUnitary (layer : EdgeLayer L q) :
    Matrix.unitaryGroup (Configuration L q) ℂ := gateListUnitary layer.gates

/-- The selected edges; disjointness excludes repeated occurrences. -/
def layerEdges (layer : EdgeLayer L q) : Finset (Edge L) :=
  (layer.gates.map EdgeGate.edge).toFinset

/-- Exactly the vertices whose original onsite terms will be grouped into edges. -/
def layerSites (layer : EdgeLayer L q) : Finset (Vertex L) :=
  (layerEdges layer).biUnion EdgeSites

/-- The unitary acts as the existing one-layer executor on every actual vector. -/
theorem layerUnitary_run (layer : EdgeLayer L q) (Ω : State L q) :
    unitaryStateEquiv (layerUnitary layer) Ω = runEdgeLayers [layer] Ω := by
  simpa [layerUnitary, runEdgeLayers] using gateListUnitary_run layer.gates Ω

/-- The selected edge supports form a genuine disjoint family of vertex sets. -/
theorem layerEdges_pairwiseDisjoint (layer : EdgeLayer L q) :
    Set.PairwiseDisjoint (layerEdges layer : Set (Edge L)) EdgeSites := by
  apply (List.pairwiseDisjoint_iff_coe_toFinset_pairwise_disjoint layer.edges_nodup).2
  change (layer.gates.map EdgeGate.edge).Pairwise
    (fun e f => Disjoint (EdgeSites e) (EdgeSites f))
  rw [List.pairwise_map]
  exact layer.disjoint

private theorem edge_mem_layerEdges (layer : EdgeLayer L q) (g : EdgeGate L q)
    (hg : g ∈ layer.gates) : g.edge ∈ layerEdges layer := by
  simp only [layerEdges, List.mem_toFinset]
  exact List.mem_map.mpr ⟨g, hg, rfl⟩

private theorem layer_conjugate_outside (layer : EdgeLayer L q) (c : Configuration L q)
    (v : Vertex L) (hv : v ∉ layerSites layer) :
    conjugateHamiltonian (layerUnitary layer) (productOnsite c v) = productOnsite c v := by
  apply conjugate_gateList_eq_of_disjoint layer.gates _ {v} (productOnsite_supported c v)
  intro g hg
  have hn : v ∉ EdgeSites g.edge := fun h =>
    hv (Finset.mem_biUnion.mpr ⟨g.edge, edge_mem_layerEdges layer g hg, h⟩)
  simpa using hn

/-- Retain original onsite terms at vertices not touched by the layer. -/
def layerDressedOnsite (layer : EdgeLayer L q) (c : Configuration L q)
    (v : Vertex L) : Operator L q :=
  if v ∈ layerSites layer then 0 else productOnsite c v

/-- A selected edge receives the dressed sum of its two original onsite terms.
Although written using the full layer unitary, the result stays on this edge. -/
def layerDressedInteraction (layer : EdgeLayer L q) (c : Configuration L q)
    (e : Edge L) : Operator L q :=
  if e ∈ layerEdges layer then
    conjugateHamiltonian (layerUnitary layer) (∑ v ∈ EdgeSites e, productOnsite c v)
  else 0

/-- The explicit local terms sum to conjugation of the entire product Hamiltonian. -/
theorem layerDressed_total (layer : EdgeLayer L q) (c : Configuration L q) :
    Hamiltonian (layerDressedOnsite layer c) (layerDressedInteraction layer c) =
      conjugateHamiltonian (layerUnitary layer) (productHamiltonian c) := by
  classical
  have he : (∑ e, layerDressedInteraction layer c e) =
      ∑ v ∈ layerSites layer, conjugateHamiltonian (layerUnitary layer) (productOnsite c v) := by
    simp only [layerDressedInteraction, ← Finset.sum_filter,
      Finset.filter_mem_eq_inter, Finset.univ_inter, conjugateHamiltonian_sum]
    exact (Finset.sum_biUnion (layerEdges_pairwiseDisjoint layer)).symm
  have ho : (∑ v, layerDressedOnsite layer c v) =
      ∑ v ∈ Finset.univ.filter (fun v => v ∉ layerSites layer),
        conjugateHamiltonian (layerUnitary layer) (productOnsite c v) := by
    rw [Finset.sum_filter]
    apply Finset.sum_congr rfl
    intro v _
    by_cases hv : v ∈ layerSites layer <;>
      simp [layerDressedOnsite, hv, layer_conjugate_outside layer c v]
  rw [Hamiltonian, he, ho]
  have hp := Finset.sum_filter_not_add_sum_filter Finset.univ
    (fun v => v ∈ layerSites layer)
    (fun v => conjugateHamiltonian (layerUnitary layer) (productOnsite c v))
  simp only [Finset.filter_mem_eq_inter, Finset.univ_inter] at hp
  rw [hp]
  simp [productHamiltonian, Hamiltonian, conjugateHamiltonian_sum]

/-- All explicit terms are onsite/nearest-neighbor supported and bounded by two. -/
theorem layerDressed_isGrid (layer : EdgeLayer L q) (c : Configuration L q) :
    IsGridHamiltonian 2 (layerDressedOnsite layer c) (layerDressedInteraction layer c) := by
  classical
  refine ⟨?_, ?_, ?_⟩
  · intro v
    by_cases hv : v ∈ layerSites layer
    · simp only [layerDressedOnsite, hv, ite_true]
      exact ⟨SupportedOn.zero _, by simp [opNorm, asMap]⟩
    · simp only [layerDressedOnsite, hv, ite_false]
      exact ⟨productOnsite_supported c v, (productOnsite_norm_le c v).trans (by norm_num)⟩
  · intro e
    by_cases he : e ∈ layerEdges layer
    · simp only [layerDressedInteraction, he, ite_true]
      constructor
      · apply conjugate_gateList_supported layer.gates _ (EdgeSites e)
        · apply SupportedOn.sum
          intro v hv
          exact (productOnsite_supported c v).mono (Finset.singleton_subset_iff.mpr hv)
        · intro g hg
          by_cases hge : g.edge = e
          · exact Or.inl (by rw [hge])
          · exact Or.inr (layerEdges_pairwiseDisjoint layer he
              (edge_mem_layerEdges layer g hg) (Ne.symm hge))
      · rw [opNorm_conjugateHamiltonian]
        calc
          _ ≤ ∑ v ∈ EdgeSites e, opNorm (productOnsite c v) := opNorm_sum_le _ _
          _ ≤ ∑ _v ∈ EdgeSites e, (1 : ℝ) :=
            Finset.sum_le_sum (fun v _ => productOnsite_norm_le c v)
          _ = ((EdgeSites e).card : ℝ) := by simp
          _ ≤ 2 := by exact_mod_cast (Finset.card_le_two (a := e.val.1) (b := e.val.2))
    · simp only [layerDressedInteraction, he, ite_false]
      exact ⟨SupportedOn.zero _, by simp [opNorm, asMap]⟩
  · rw [layerDressed_total]
    exact conjugateHamiltonian_isHermitian _ _ (productHamiltonian_isGrid c).2.2

/-- The actual layer output is the unique ground ray, with a full-system unit
lower gap bound, of the explicit local Hamiltonian. -/
theorem layerDressed_ground_gap (layer : EdgeLayer L q) (c : Configuration L q) :
    UniqueGround (Hamiltonian (layerDressedOnsite layer c) (layerDressedInteraction layer c))
      (runEdgeLayers [layer] (productGround c)) 0 ∧
    FullSystemGap (Hamiltonian (layerDressedOnsite layer c) (layerDressedInteraction layer c))
      (runEdgeLayers [layer] (productGround c)) 0 1 := by
  rw [layerDressed_total, ← layerUnitary_run]
  exact ⟨UniqueGround.conjugate _ _ _ _ (productHamiltonian_uniqueGround c),
    FullSystemGap.conjugate _ _ _ _ _ (productHamiltonian_gap c)⟩

/-- The same actual ground state obeys a size-independent boundary entropy
estimate for this constructed one-layer family. -/
theorem layerDressed_entropy_le (layer : EdgeLayer L q) (c : Configuration L q)
    (A : Finset (Vertex L)) :
    vonNeumannEntropy (runEdgeLayers [layer] (productGround c)) A ≤
      (2 * Real.log q) * boundary A := by
  have h := entropy_edge_circuit_le_boundary layer.gates A c 1
    (fun e => List.nodup_iff_count.mp layer.edges_nodup e)
  simpa [runEdgeLayers] using h

-- The empty layer keeps the actual product model and executes no gate.
example (c : Configuration L q) :
    let layer : EdgeLayer L q := ⟨[], by simp⟩
    layerDressedOnsite layer c = productOnsite c ∧
    layerDressedInteraction layer c = 0 ∧
    runEdgeLayers [layer] (productGround c) = productGround c := by
  classical
  dsimp only
  refine ⟨?_, ?_, rfl⟩
  · funext v
    simp [layerDressedOnsite, layerSites, layerEdges]
  · funext e
    simp [layerDressedInteraction, layerEdges]

-- A genuine adjacent Bell preparation belongs to this local gapped family.
example : ∃ (hv : Vertex 2 → Operator 2 2) (he : Edge 2 → Operator 2 2),
    IsGridHamiltonian 2 hv he ∧ UniqueGround (Hamiltonian hv he) bellGridState 0 ∧
    FullSystemGap (Hamiltonian hv he) bellGridState 0 1 ∧
    0 < vonNeumannEntropy bellGridState {(0, 1)} := by
  let layer : EdgeLayer 2 2 := ⟨[⟨bellGridEdge, bellEdgeGate⟩], by simp⟩
  have hp : runEdgeLayers [layer] (productGround (fun _ => 0)) = bellGridState := by
    change asMap (liftLocal bellEdge bellEdgeGate.val) (productGround (fun _ => 0)) = _
    exact bellEdgeGate_prepares
  have hg := layerDressed_ground_gap layer (fun _ => 0)
  rw [hp] at hg
  refine ⟨layerDressedOnsite layer (fun _ => 0), layerDressedInteraction layer (fun _ => 0),
    layerDressed_isGrid layer _, hg.1, hg.2, ?_⟩
  rw [bellGridState_entropy]
  exact Real.log_pos (by norm_num)

-- An identity gate on a second disjoint edge is still a selected edge; it
-- cannot cause its onsite terms to be counted twice. The actual Bell output survives.
example : ∃ layer : EdgeLayer 2 2, layer.gates.length = 2 ∧
    IsGridHamiltonian 2 (layerDressedOnsite layer (fun _ => 0))
      (layerDressedInteraction layer (fun _ => 0)) ∧
    runEdgeLayers [layer] (productGround (fun _ => 0)) = bellGridState := by
  let idle : Edge 2 := ⟨((1, 0), (1, 1)), Or.inr ⟨rfl, rfl⟩⟩
  let layer : EdgeLayer 2 2 :=
    ⟨[⟨bellGridEdge, bellEdgeGate⟩, ⟨idle, 1⟩], by
      simp [EdgeSites, bellGridEdge, idle]⟩
  refine ⟨layer, rfl, layerDressed_isGrid layer _, ?_⟩
  change (LocalGate.mk (EdgeSites idle) 1).apply
    (asMap (liftLocal bellEdge bellEdgeGate.val) (productGround (fun _ => 0))) = _
  rw [LocalGate.apply_identity, bellEdgeGate_prepares]

#check layerUnitary
#check layerDressed_total
#check layerDressed_ground_gap
assert_pure_kernel layerUnitary
assert_pure_kernel layerEdges
assert_pure_kernel layerSites
assert_pure_kernel layerUnitary_run
assert_pure_kernel layerEdges_pairwiseDisjoint
assert_pure_kernel layerDressedOnsite
assert_pure_kernel layerDressedInteraction
assert_pure_kernel layerDressed_total
assert_pure_kernel layerDressed_isGrid
assert_pure_kernel layerDressed_ground_gap
assert_pure_kernel layerDressed_entropy_le
#print axioms layerDressed_total
#print axioms layerDressed_isGrid
#print axioms layerDressed_ground_gap
#print axioms layerDressed_entropy_le
end PhysProof.GridAreaLaw
