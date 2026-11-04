import PhysProof.Targets.GridCircuitDepthLowerBound
import PhysProof.Physics.Quantum.GridEdgeBell

/-!
# Four actual SWAPs saturate the factor-two geometric boundary bound

The left two columns of a four-by-four qubit grid have boundary four. Inside
each half, a maximally entangled ket pairs the two columns row by row. This
is a normalized product across the cut, with zero initial cut entropy.
Four disjoint nearest-neighbor SWAPs on the middle edges produce a specified
`maximalCutState` on the eight-qubit cut. Its entropy is `8 * log 2`, equal
to `2 * log 2 * boundary` and strictly larger than `log 2 * boundary`.

The input is internally entangled, not a basis product vector. This result
concerns one layer acting on that actual cut-product input. No Hamiltonian,
spectral gap, general gapped area law, or two-layer preparation is asserted.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The left two columns, containing eight vertices. -/
def swapBoundaryCut : Finset (Vertex 4) :=
  Finset.univ.filter (fun v => v.2.val < 2)

private abbrev RowBits := Fin 4 → Fin 2

private def leftColumns : RegionConfiguration 2 swapBoundaryCut ≃ RowBits × RowBits where
  toFun x := (fun r => x ⟨(r, 0), by simp [swapBoundaryCut]⟩,
    fun r => x ⟨(r, 1), by simp [swapBoundaryCut]⟩)
  invFun p v := if v.val.2 = 0 then p.1 v.val.1 else p.2 v.val.1
  left_inv x := by
    funext ⟨⟨r, j⟩, hv⟩
    have hj : j.val < 2 := by simpa [swapBoundaryCut] using hv
    fin_cases j <;> simp_all
  right_inv p := by simp

private def rightColumns : RegionConfiguration 2 swapBoundaryCutᶜ ≃ RowBits × RowBits where
  toFun x := (fun r => x ⟨(r, 2), by simp [swapBoundaryCut]⟩,
    fun r => x ⟨(r, 3), by simp [swapBoundaryCut]⟩)
  invFun p v := if v.val.2 = 2 then p.1 v.val.1 else p.2 v.val.1
  left_inv x := by
    funext ⟨⟨r, j⟩, hv⟩
    have hj : ¬ j.val < 2 := by simpa [swapBoundaryCut] using hv
    fin_cases j <;> simp_all
  right_inv p := by simp

/-- The actual input: one dimension-sixteen MES inside each side of the cut. -/
def swapBoundaryInput : State 4 2 :=
  regionProductState swapBoundaryCut (reindexKet leftColumns (Ket.MES RowBits))
    (reindexKet rightColumns (Ket.MES RowBits))

theorem swapBoundaryInput_is_regionProduct :
    ∃ (ψ : Ket (RegionConfiguration 2 swapBoundaryCut))
      (ξ : Ket (RegionConfiguration 2 swapBoundaryCutᶜ)),
      swapBoundaryInput = regionProductState swapBoundaryCut ψ ξ := ⟨_, _, rfl⟩

theorem swapBoundaryInput_norm : ‖swapBoundaryInput‖ = 1 := regionProductState_norm _ _ _

theorem swapBoundaryInput_entropy : vonNeumannEntropy swapBoundaryInput swapBoundaryCut = 0 :=
  vonNeumannEntropy_regionProductState _ _ _

private def middleEdge (r : Fin 4) : Edge 4 :=
  ⟨((r, 1), (r, 2)), Or.inr ⟨rfl, rfl⟩⟩

private def middlePermutation (r : Fin 4) :
    Equiv.Perm (RegionConfiguration 2 (EdgeSites (middleEdge r))) :=
  (edgeBellCoordinates (middleEdge r)).trans
    ((Equiv.prodComm (Fin 2) (Fin 2)).trans (edgeBellCoordinates (middleEdge r)).symm)

/-- A genuine unitary SWAP on the middle edge of the specified row. -/
def swapBoundaryGate (r : Fin 4) : EdgeGate 4 2 :=
  ⟨middleEdge r, ⟨(middlePermutation r).permMatrix ℂ,
    (middlePermutation r).permMatrix_mem_unitaryGroup⟩⟩

/-- Four supported SWAPs with pairwise-disjoint endpoints, in listed executor order. -/
def swapBoundaryLayer : EdgeLayer 4 2 :=
  ⟨[swapBoundaryGate 0, swapBoundaryGate 1, swapBoundaryGate 2, swapBoundaryGate 3], by
    simp [swapBoundaryGate, EdgeSites, middleEdge]⟩

private def rowSwap (r : Fin 4) : Equiv.Perm (Vertex 4) := Equiv.swap (r, 1) (r, 2)

private def columnSwap : Equiv.Perm (Vertex 4) :=
  (Equiv.refl (Fin 4)).prodCongr (Equiv.swap (1 : Fin 4) 2)

private theorem middlePermutation_join (r : Fin 4)
    (u : RegionConfiguration 2 (EdgeSites (middleEdge r)))
    (z : RegionConfiguration 2 (EdgeSites (middleEdge r))ᶜ) :
    joinConfigurations (EdgeSites (middleEdge r)) (middlePermutation r u) z =
      (joinConfigurations (EdgeSites (middleEdge r)) u z) ∘ rowSwap r := by
  have hc : edgeBellCoordinates (middleEdge r) (middlePermutation r u) =
      (edgeBellCoordinates (middleEdge r) u).swap := by
    simp [middlePermutation]
  have h₁ : middlePermutation r u ⟨(r, 1), by simp [EdgeSites, middleEdge]⟩ =
      u ⟨(r, 2), by simp [EdgeSites, middleEdge]⟩ := congrArg Prod.fst hc
  have h₂ : middlePermutation r u ⟨(r, 2), by simp [EdgeSites, middleEdge]⟩ =
      u ⟨(r, 1), by simp [EdgeSites, middleEdge]⟩ := congrArg Prod.snd hc
  funext v
  by_cases hleft : v = (r, 1)
  · subst v
    simpa [rowSwap, joinConfigurations, EdgeSites, middleEdge] using h₁
  by_cases hright : v = (r, 2)
  · subst v
    simpa [rowSwap, joinConfigurations, EdgeSites, middleEdge] using h₂
  · simp [rowSwap, Equiv.swap_apply_of_ne_of_ne hleft hright,
      joinConfigurations, EdgeSites, middleEdge, hleft, hright]

private theorem swapBoundaryGate_apply (r : Fin 4) (Ω : State 4 2)
    (x : Configuration 4 2) :
    (swapBoundaryGate r).toLocalGate.apply Ω x = Ω (x ∘ rowSwap r) := by
  let u : RegionConfiguration 2 (EdgeSites (middleEdge r)) := fun v => x v.val
  let z : RegionConfiguration 2 (EdgeSites (middleEdge r))ᶜ := fun v => x v.val
  have h := coefficientMatrix_liftLocal (EdgeSites (middleEdge r))
    ((middlePermutation r).permMatrix ℂ) Ω
  rw [PEquiv.toMatrix_toPEquiv_mul] at h
  have he := congrFun (congrFun h u) z
  change (swapBoundaryGate r).toLocalGate.apply Ω
      (joinConfigurations (EdgeSites (middleEdge r)) u z) =
    Ω (joinConfigurations (EdgeSites (middleEdge r)) (middlePermutation r u) z) at he
  have hj : joinConfigurations (EdgeSites (middleEdge r)) u z = x :=
    (configurationEquiv (EdgeSites (middleEdge r))).apply_symm_apply x
  rw [middlePermutation_join, hj] at he
  exact he

private theorem swapBoundaryLayer_apply (Ω : State 4 2) (x : Configuration 4 2) :
    runEdgeLayers [swapBoundaryLayer] Ω x = Ω (x ∘ columnSwap) := by
  change (swapBoundaryGate 3).toLocalGate.apply
    ((swapBoundaryGate 2).toLocalGate.apply
      ((swapBoundaryGate 1).toLocalGate.apply ((swapBoundaryGate 0).toLocalGate.apply Ω))) x = _
  rw [swapBoundaryGate_apply, swapBoundaryGate_apply,
    swapBoundaryGate_apply, swapBoundaryGate_apply]
  apply congrArg (fun y : Configuration 4 2 => Ω y)
  funext v
  rcases v with ⟨r, j⟩
  fin_cases r <;> fin_cases j <;> rfl

/-- Pair each right-column configuration with the same row bits two columns to its left. -/
def swapBoundaryPairing :
    RegionConfiguration 2 swapBoundaryCutᶜ ≃ RegionConfiguration 2 swapBoundaryCut :=
  rightColumns.trans leftColumns.symm

private theorem swapBoundaryInput_apply (x : Configuration 4 2) :
    swapBoundaryInput x =
      if (fun r => x (r, 0)) = (fun r => x (r, 1)) ∧
          (fun r => x (r, 2)) = (fun r => x (r, 3)) then (1 / 16 : ℂ) else 0 := by
  change (Ket.MES RowBits).vec ((fun r => x (r, 0)), (fun r => x (r, 1))) *
    (Ket.MES RowBits).vec ((fun r => x (r, 2)), (fun r => x (r, 3))) = _
  have hc : Fintype.card RowBits = 16 := by norm_num [RowBits]
  by_cases h₁ : (fun r => x (r, 0)) = (fun r => x (r, 1)) <;>
    by_cases h₂ : (fun r => x (r, 2)) = (fun r => x (r, 3)) <;>
    norm_num [Ket.MES, hc, h₁, h₂]

private theorem swapBoundaryMaximal_apply (x : Configuration 4 2) :
    maximalCutState swapBoundaryCut swapBoundaryPairing x =
      if (fun r => x (r, 0)) = (fun r => x (r, 2)) ∧
          (fun r => x (r, 1)) = (fun r => x (r, 3)) then (1 / 16 : ℂ) else 0 := by
  have he : (fun v : {v // v ∈ swapBoundaryCut} => x v.val) =
      swapBoundaryPairing (fun v => x v.val) ↔
      (fun r => x (r, 0)) = (fun r => x (r, 2)) ∧
        (fun r => x (r, 1)) = (fun r => x (r, 3)) := by
    rw [← leftColumns.injective.eq_iff]
    simp only [swapBoundaryPairing, Equiv.trans_apply, Equiv.apply_symm_apply]
    change ((fun r => x (r, 0)), (fun r => x (r, 1))) =
      ((fun r => x (r, 2)), (fun r => x (r, 3))) ↔ _
    simp only [Prod.mk.injEq]
  have hc : Fintype.card (RegionConfiguration 2 swapBoundaryCut) = 256 := by
    simp only [RegionConfiguration, Fintype.card_fun, Fintype.card_fin, Fintype.card_coe]
    have hA : swapBoundaryCut.card = 8 := by decide
    rw [hA]
    norm_num
  change (Ket.MES (RegionConfiguration 2 swapBoundaryCut)).vec
    ((fun v => x v.val), swapBoundaryPairing (fun v => x v.val)) = _
  simp only [Ket.MES, hc, he]
  norm_num

/-- Exact equality of the executed vector with the specified maximal cut state. -/
theorem swapBoundaryLayer_prepares_maximalCut :
    runEdgeLayers [swapBoundaryLayer] swapBoundaryInput =
      maximalCutState swapBoundaryCut swapBoundaryPairing := by
  ext x
  rw [swapBoundaryLayer_apply, swapBoundaryInput_apply, swapBoundaryMaximal_apply]
  rfl

/-- The actual output has eight qubit entropy units across the four-edge boundary. -/
theorem swapBoundaryLayer_entropy :
    vonNeumannEntropy (runEdgeLayers [swapBoundaryLayer] swapBoundaryInput)
      swapBoundaryCut = 8 * Real.log 2 := by
  rw [swapBoundaryLayer_prepares_maximalCut, vonNeumannEntropy_maximalCutState]
  have hA : swapBoundaryCut.card = 8 := by decide
  rw [hA]
  norm_num

/-- All four selected edges cross, and they are exactly the size of the geometric boundary. -/
theorem swapBoundary_geometry :
    swapBoundaryLayer.gates.length = 4 ∧
    swapBoundaryCut.card = 8 ∧ boundary swapBoundaryCut = 4 ∧
    edgeCrossingCount swapBoundaryLayer.gates swapBoundaryCut = 4 := by
  have hb : boundary swapBoundaryCut = 4 := by
    norm_num [swapBoundaryCut, boundary, Targets.HolographicEntropyCone.cut, grid,
      ForwardAdjacent, Fintype.sum_prod_type, Fin.sum_univ_four]
    norm_cast
  refine ⟨rfl, by decide, hb, ?_⟩
  norm_num [edgeCrossingCount, EdgeGate.Crosses, swapBoundaryLayer,
    swapBoundaryGate, middleEdge, swapBoundaryCut]

/-- Both factor-two bounds are attained; coefficient one fails for this cut-product input. -/
theorem swapBoundary_sharp :
    ‖runEdgeLayers [swapBoundaryLayer] swapBoundaryInput‖ = 1 ∧
    vonNeumannEntropy (runEdgeLayers [swapBoundaryLayer] swapBoundaryInput) swapBoundaryCut =
      2 * Real.log 2 * edgeCrossingCount swapBoundaryLayer.gates swapBoundaryCut ∧
    vonNeumannEntropy (runEdgeLayers [swapBoundaryLayer] swapBoundaryInput) swapBoundaryCut =
      2 * Real.log 2 * boundary swapBoundaryCut ∧
    Real.log 2 * boundary swapBoundaryCut <
      vonNeumannEntropy (runEdgeLayers [swapBoundaryLayer] swapBoundaryInput) swapBoundaryCut := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [swapBoundaryLayer_prepares_maximalCut]
    exact maximalCutState_norm _ _
  · rw [swapBoundaryLayer_entropy, swapBoundary_geometry.2.2.2]
    norm_num
    ring
  · rw [swapBoundaryLayer_entropy, swapBoundary_geometry.2.2.1]
    ring
  · rw [swapBoundaryLayer_entropy, swapBoundary_geometry.2.2.1]
    have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
    linarith

-- Executing the actual four SWAPs twice returns every input vector.
example (Ω : State 4 2) :
    runEdgeLayers [swapBoundaryLayer] (runEdgeLayers [swapBoundaryLayer] Ω) = Ω := by
  ext x
  rw [swapBoundaryLayer_apply, swapBoundaryLayer_apply]
  apply congrArg (fun y : Configuration 4 2 => Ω y)
  funext v
  rcases v with ⟨r, j⟩
  change x (r, Equiv.swap (1 : Fin 4) 2 (Equiv.swap (1 : Fin 4) 2 j)) = x (r, j)
  rw [Equiv.swap_apply_self]

-- The all-zero basis input is fixed, unlike the internally entangled cut-product input.
example : runEdgeLayers [swapBoundaryLayer] (productGround (fun _ => 0)) =
    productGround (fun _ => 0) := by
  ext x
  rw [swapBoundaryLayer_apply]
  have hz : x ∘ columnSwap = (fun _ => 0) ↔ x = (fun _ => 0) := by
    constructor
    · intro h
      funext v
      obtain ⟨w, rfl⟩ := columnSwap.surjective v
      exact congrFun h w
    · intro h
      subst x
      rfl
  simp only [productGround, PiLp.single_apply, hz]

-- An empty layer leaves the actual cut-product input with zero cut entropy.
example : vonNeumannEntropy
    (runEdgeLayers [⟨[], by simp⟩] swapBoundaryInput) swapBoundaryCut = 0 :=
  swapBoundaryInput_entropy

#check swapBoundaryInput_is_regionProduct
#check swapBoundaryLayer_prepares_maximalCut
#check swapBoundary_sharp
assert_pure_kernel swapBoundaryCut
assert_pure_kernel swapBoundaryInput
assert_pure_kernel swapBoundaryInput_is_regionProduct
assert_pure_kernel swapBoundaryInput_norm
assert_pure_kernel swapBoundaryInput_entropy
assert_pure_kernel swapBoundaryGate
assert_pure_kernel swapBoundaryLayer
assert_pure_kernel swapBoundaryPairing
assert_pure_kernel swapBoundaryLayer_prepares_maximalCut
assert_pure_kernel swapBoundaryLayer_entropy
assert_pure_kernel swapBoundary_geometry
assert_pure_kernel swapBoundary_sharp
#print axioms swapBoundaryLayer_prepares_maximalCut
#print axioms swapBoundary_geometry
#print axioms swapBoundary_sharp
end PhysProof.GridAreaLaw
