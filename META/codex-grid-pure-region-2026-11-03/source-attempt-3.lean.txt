/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridBellControl
import PhysProof.Physics.Quantum.GridComplementEntropy
import PhysProof.Physics.Quantum.PureMarginal
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastInformationLoss

/-!
# A pure grid region decouples across every cut

If the actual marginal on `E` of a normalized grid vector is pure, the marginal
on an arbitrary cut `A` factors across `A ∩ E` and `A \ E`. The finite coordinate
maps below identify all four intersections with the original grid coordinates;
the product marginal and entropy identity are conclusions, not hypotheses.

Entropy additivity reuses the existing `entropy_product` theorem from
`SpectrumBroadcastInformationLoss`. This leaf proves the grid reduction bridge.
It does not assert a Bell-pair counting formula or a ground-state area law.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

/-- Glue configurations on two disjoint regions whose union is the specified region. -/
def regionPartitionEquiv (S T U : Finset (Vertex L))
    (hST : Disjoint S T) (hU : S ∪ T = U) :
    RegionConfiguration q S × RegionConfiguration q T ≃ RegionConfiguration q U where
  toFun p v := if h : v.val ∈ S then p.1 ⟨v.val, h⟩ else
    p.2 ⟨v.val, by
      have hu : v.val ∈ S ∪ T := hU.symm ▸ v.property
      exact (Finset.mem_union.mp hu).resolve_left h⟩
  invFun x := (fun v => x ⟨v.val, hU ▸ Finset.mem_union_left T v.property⟩,
    fun v => x ⟨v.val, hU ▸ Finset.mem_union_right S v.property⟩)
  left_inv p := by
    apply Prod.ext <;> funext v
    · simp [v.property]
    · have hn : v.val ∉ S := fun hs => Finset.disjoint_left.mp hST hs v.property
      simp [hn]
  right_inv x := by
    funext v
    by_cases h : v.val ∈ S <;> simp [h]

private theorem partition_exterior_disjoint (S T U : Finset (Vertex L))
    (hU : S ∪ T = U) : Disjoint T Uᶜ := by
  apply Finset.disjoint_left.mpr
  intro v ht hc
  exact Finset.mem_compl.mp hc (hU ▸ Finset.mem_union_right S ht)

private theorem partition_exterior_union (S T U : Finset (Vertex L))
    (hST : Disjoint S T) (hU : S ∪ T = U) : T ∪ Uᶜ = Sᶜ := by
  ext v
  have hu : v ∈ U ↔ v ∈ S ∨ v ∈ T := by rw [← hU, Finset.mem_union]
  have hd : ¬ (v ∈ S ∧ v ∈ T) := fun h => Finset.disjoint_left.mp hST h.1 h.2
  simp only [Finset.mem_union, Finset.mem_compl]
  tauto

private theorem joinConfigurations_partition (S T U : Finset (Vertex L))
    (hST : Disjoint S T) (hU : S ∪ T = U)
    (x : RegionConfiguration q S) (y : RegionConfiguration q T)
    (z : RegionConfiguration q Uᶜ) :
    joinConfigurations U (regionPartitionEquiv S T U hST hU (x, y)) z =
      joinConfigurations S x (regionPartitionEquiv T Uᶜ Sᶜ
        (partition_exterior_disjoint S T U hU)
        (partition_exterior_union S T U hST hU) (y, z)) := by
  funext v
  have hu : v ∈ U ↔ v ∈ S ∨ v ∈ T := by rw [← hU, Finset.mem_union]
  by_cases hs : v ∈ S
  · have ht : v ∉ T := fun ht => Finset.disjoint_left.mp hST hs ht
    have hv := hu.mpr (Or.inl hs)
    simp [joinConfigurations, regionPartitionEquiv, hs, hv]
  · by_cases ht : v ∈ T <;>
      simp [joinConfigurations, regionPartitionEquiv, hs, ht, hu]

/-- Tracing out one part of a partition recovers the actual reduction on the other. -/
theorem reducedMState_partition_traceRight (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (S T U : Finset (Vertex L)) (hST : Disjoint S T) (hU : S ∪ T = U) :
    ((reducedMState Ω hΩ U).relabel (regionPartitionEquiv S T U hST hU)).traceRight =
      reducedMState Ω hΩ S := by
  apply MState.ext_m
  ext x y
  change (∑ t : RegionConfiguration q T, ∑ z : RegionConfiguration q Uᶜ,
    Ω (joinConfigurations U (regionPartitionEquiv S T U hST hU (x, t)) z) *
      star (Ω (joinConfigurations U (regionPartitionEquiv S T U hST hU (y, t)) z))) =
    ∑ z : RegionConfiguration q Sᶜ,
      Ω (joinConfigurations S x z) * star (Ω (joinConfigurations S y z))
  simp only [joinConfigurations_partition]
  simpa only [Fintype.sum_prod_type] using
    (regionPartitionEquiv (q := q) T Uᶜ Sᶜ
      (partition_exterior_disjoint S T U hU)
      (partition_exterior_union S T U hST hU)).sum_comp
      (fun z => Ω (joinConfigurations S x z) * star (Ω (joinConfigurations S y z)))

private theorem regionPartitionEquiv_swap (S T U : Finset (Vertex L))
    (hST : Disjoint S T) (hU : S ∪ T = U)
    (x : RegionConfiguration q S) (y : RegionConfiguration q T) :
    regionPartitionEquiv S T U hST hU (x, y) =
      regionPartitionEquiv T S U hST.symm (by simpa [Finset.union_comm] using hU) (y, x) := by
  funext v
  have hu : v.val ∈ S ∨ v.val ∈ T := Finset.mem_union.mp (hU.symm ▸ v.property)
  by_cases hs : v.val ∈ S
  · have ht : v.val ∉ T := fun ht => Finset.disjoint_left.mp hST hs ht
    simp [regionPartitionEquiv, hs, ht]
  · have ht := hu.resolve_left hs
    simp [regionPartitionEquiv, hs, ht]

/-- The other partial trace recovers the second actual region reduction. -/
theorem reducedMState_partition_traceLeft (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (S T U : Finset (Vertex L)) (hST : Disjoint S T) (hU : S ∪ T = U) :
    ((reducedMState Ω hΩ U).relabel (regionPartitionEquiv S T U hST hU)).traceLeft =
      reducedMState Ω hΩ T := by
  rw [← reducedMState_partition_traceRight Ω hΩ T S U hST.symm
    (by simpa [Finset.union_comm] using hU)]
  apply MState.ext_m
  ext x y
  change (∑ s : RegionConfiguration q S,
    (reducedMState Ω hΩ U).m (regionPartitionEquiv S T U hST hU (s, x))
      (regionPartitionEquiv S T U hST hU (s, y))) = _
  simp only [regionPartitionEquiv_swap S T U hST hU]
  rfl

private theorem inter_sdiff_disjoint (A E : Finset (Vertex L)) :
    Disjoint (A ∩ E) (A \ E) := by
  apply Finset.disjoint_left.mpr
  intro v hi hd
  exact (Finset.mem_sdiff.mp hd).2 (Finset.mem_inter.mp hi).2

private theorem inter_sdiff_union (A E : Finset (Vertex L)) :
    (A ∩ E) ∪ (A \ E) = A := by ext v; simp only [Finset.mem_union,
      Finset.mem_inter, Finset.mem_sdiff]; tauto

/-- The coordinates in a cut that lie inside and outside a second region. -/
def cutRegionEquiv (A E : Finset (Vertex L)) :
    RegionConfiguration q (A ∩ E) × RegionConfiguration q (A \ E) ≃
      RegionConfiguration q A :=
  regionPartitionEquiv _ _ _ (inter_sdiff_disjoint A E) (inter_sdiff_union A E)

private def regionCutEquiv (A E : Finset (Vertex L)) :
    RegionConfiguration q (A ∩ E) × RegionConfiguration q (E \ A) ≃
      RegionConfiguration q E :=
  regionPartitionEquiv _ _ _ (by
    apply Finset.disjoint_left.mpr
    intro v hi hd
    exact (Finset.mem_sdiff.mp hd).2 (Finset.mem_inter.mp hi).1) (by
    ext v; simp only [Finset.mem_union, Finset.mem_inter, Finset.mem_sdiff]; tauto)

private def exteriorCutEquiv (A E : Finset (Vertex L)) :
    RegionConfiguration q (A \ E) × RegionConfiguration q (A ∪ E)ᶜ ≃
      RegionConfiguration q Eᶜ :=
  regionPartitionEquiv _ _ _ (by
    apply Finset.disjoint_left.mpr
    intro v hd hc
    exact Finset.mem_compl.mp hc (Finset.mem_union_left E (Finset.mem_sdiff.mp hd).1)) (by
    ext v; simp only [Finset.mem_union, Finset.mem_sdiff, Finset.mem_compl]; tauto)

private def cutExteriorEquiv (A E : Finset (Vertex L)) :
    RegionConfiguration q (E \ A) × RegionConfiguration q (A ∪ E)ᶜ ≃
      RegionConfiguration q Aᶜ :=
  regionPartitionEquiv _ _ _ (by
    apply Finset.disjoint_left.mpr
    intro v hd hc
    exact Finset.mem_compl.mp hc (Finset.mem_union_right A (Finset.mem_sdiff.mp hd).1)) (by
    ext v; simp only [Finset.mem_union, Finset.mem_sdiff, Finset.mem_compl]; tauto)

/-- The two orders of splitting into four regions give the same original configuration. -/
private theorem joinConfigurations_four_regions (A E : Finset (Vertex L))
    (x : RegionConfiguration q (A ∩ E)) (y : RegionConfiguration q (E \ A))
    (z : RegionConfiguration q (A \ E)) (w : RegionConfiguration q (A ∪ E)ᶜ) :
    joinConfigurations E (regionCutEquiv A E (x, y)) (exteriorCutEquiv A E (z, w)) =
      joinConfigurations A (cutRegionEquiv A E (x, z)) (cutExteriorEquiv A E (y, w)) := by
  funext v
  by_cases ha : v ∈ A <;> by_cases he : v ∈ E <;>
    simp [joinConfigurations, regionCutEquiv, exteriorCutEquiv, cutRegionEquiv,
      cutExteriorEquiv, regionPartitionEquiv, ha, he]

private theorem traceRight_relabel_factors {a b c d : Type*}
    [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]
    [Fintype c] [DecidableEq c] [Fintype d] [DecidableEq d]
    (ρ : MState (c × d)) (e : a ≃ c) (f : b ≃ d) :
    (ρ.relabel (e.prodCongr f)).traceRight = ρ.traceRight.relabel e := by
  apply MState.ext_m
  ext x y
  change (∑ z : b, ρ.m (e x, f z) (e y, f z)) = ∑ z : d, ρ.m (e x, z) (e y, z)
  exact f.sum_comp (fun z => ρ.m (e x, z) (e y, z))

/-- A pure marginal on `E` forces the actual `A` marginal to factor across that region. -/
theorem reducedMState_eq_prod_of_pure_region (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A E : Finset (Vertex L)) (ψ : Ket (RegionConfiguration q E))
    (hE : reducedMState Ω hΩ E = MState.pure ψ) :
    (reducedMState Ω hΩ A).relabel (cutRegionEquiv A E) =
      (reducedMState Ω hΩ (A ∩ E)).prod (reducedMState Ω hΩ (A \ E)) := by
  have hf : MState.pure (splitKet Ω hΩ E) =
      (reducedMState Ω hΩ E).prod (reducedMState Ω hΩ Eᶜ) := by
    rw [hE, reducedMState_compl_eq_traceLeft]
    exact PureMarginal.pure_eq_prod_of_traceRight_pure _ ψ
      ((reducedMState_eq_traceRight Ω hΩ E).symm.trans hE)
  let ρ := (reducedMState Ω hΩ E).relabel (regionCutEquiv A E)
  let σ := (reducedMState Ω hΩ Eᶜ).relabel (exteriorCutEquiv A E)
  have hfour : (MState.pure (splitKet Ω hΩ A)).relabel
      ((cutRegionEquiv A E).prodCongr (cutExteriorEquiv A E)) =
      (ρ.prod σ).relabel (Equiv.prodProdProdComm
        (RegionConfiguration q (A ∩ E)) (RegionConfiguration q (E \ A))
        (RegionConfiguration q (A \ E)) (RegionConfiguration q (A ∪ E)ᶜ)).symm := by
    apply MState.ext_m
    ext i j
    have he := congrArg (fun τ => (τ : MState
      (RegionConfiguration q E × RegionConfiguration q Eᶜ)).m
        (regionCutEquiv A E (i.1.1, i.2.1), exteriorCutEquiv A E (i.1.2, i.2.2))
        (regionCutEquiv A E (j.1.1, j.2.1), exteriorCutEquiv A E (j.1.2, j.2.2))) hf
    change Ω (joinConfigurations E (regionCutEquiv A E (i.1.1, i.2.1))
        (exteriorCutEquiv A E (i.1.2, i.2.2))) *
      star (Ω (joinConfigurations E (regionCutEquiv A E (j.1.1, j.2.1))
        (exteriorCutEquiv A E (j.1.2, j.2.2)))) = _ at he
    change Ω (joinConfigurations A (cutRegionEquiv A E i.1) (cutExteriorEquiv A E i.2)) *
      star (Ω (joinConfigurations A (cutRegionEquiv A E j.1) (cutExteriorEquiv A E j.2))) =
      (reducedMState Ω hΩ E).m
        (regionCutEquiv A E (i.1.1, i.2.1)) (regionCutEquiv A E (j.1.1, j.2.1)) *
      (reducedMState Ω hΩ Eᶜ).m
        (exteriorCutEquiv A E (i.1.2, i.2.2)) (exteriorCutEquiv A E (j.1.2, j.2.2))
    simpa only [joinConfigurations_four_regions,
      QuantumDarwinism.SpectrumBroadcastIndependenceBoundary.prod_apply, Prod.mk.eta] using he
  have ht := congrArg MState.traceRight hfour
  rw [traceRight_relabel_factors, ← reducedMState_eq_traceRight,
    PureMarginal.traceRight_crossed_prod] at ht
  simpa only [ρ, σ, regionCutEquiv, exteriorCutEquiv,
    reducedMState_partition_traceRight] using ht

/-- Cut entropy splits additively when the actual region marginal is pure. -/
theorem vonNeumannEntropy_eq_add_of_pure_region (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A E : Finset (Vertex L)) (ψ : Ket (RegionConfiguration q E))
    (hE : reducedMState Ω hΩ E = MState.pure ψ) :
    vonNeumannEntropy Ω A =
      vonNeumannEntropy Ω (A ∩ E) + vonNeumannEntropy Ω (A \ E) := by
  rw [vonNeumannEntropy_eq_library Ω hΩ A,
    ← Sᵥₙ_relabel _ (cutRegionEquiv A E),
    reducedMState_eq_prod_of_pure_region Ω hΩ A E ψ hE,
    QuantumDarwinism.SpectrumBroadcastInformationLoss.entropy_product]
  rfl

-- Arbitrary pure factors give actual normalized grid inputs for every region and cut.
example (A E : Finset (Vertex 2)) (ψ : Ket (RegionConfiguration 2 E))
    (ξ : Ket (RegionConfiguration 2 Eᶜ)) :
    vonNeumannEntropy (regionProductState E ψ ξ) A =
      vonNeumannEntropy (regionProductState E ψ ξ) (A ∩ E) +
      vonNeumannEntropy (regionProductState E ψ ξ) (A \ E) := by
  exact vonNeumannEntropy_eq_add_of_pure_region _ (regionProductState_norm E ψ ξ)
    A E ψ (reducedMState_regionProductState E ψ ξ)

-- Empty and full partition parts remain valid configuration bijections.
example (U : Finset (Vertex 2)) :
    RegionConfiguration 2 (∅ : Finset (Vertex 2)) × RegionConfiguration 2 U ≃
      RegionConfiguration 2 U :=
  regionPartitionEquiv _ _ _ (by simp) (by simp)
example (U : Finset (Vertex 2)) :
    RegionConfiguration 2 U × RegionConfiguration 2 (∅ : Finset (Vertex 2)) ≃
      RegionConfiguration 2 U :=
  regionPartitionEquiv _ _ _ (by simp) (by simp)

-- A genuine Bell endpoint is split off from a spectator on the second row.
example : vonNeumannEntropy bellGridState {(0, 1), (1, 1)} = Real.log 2 := by
  have hE : reducedMState bellGridState bellGridState_norm bellEdge =
      MState.pure (reindexKet (regionSplitEquiv bellFirst_subset).symm bellNestedKet) :=
    reducedMState_regionProductState _ _ _
  have h := vonNeumannEntropy_eq_add_of_pure_region bellGridState bellGridState_norm
    {(0, 1), (1, 1)} bellEdge _ hE
  have hi : ({(0, 1), (1, 1)} : Finset (Vertex 2)) ∩ bellEdge = {(0, 1)} := by decide
  have hd : ({(0, 1), (1, 1)} : Finset (Vertex 2)) \ bellEdge = {(1, 1)} := by decide
  rw [hi, hd, bellGridState_entropy] at h
  have hz : vonNeumannEntropy bellGridState {(1, 1)} = 0 := by
    have hc : {(1, 1)} ⊆ bellEdgeᶜ := by decide
    have hp : reducedMState bellGridState bellGridState_norm bellEdgeᶜ =
        MState.pure (Ket.basis (fun _ => (0 : Fin 2))) := by
      rw [reducedMState_compl_eq_traceLeft]
      change (MState.pure (splitKet (regionProductState _ _ _) _ _)).traceLeft = _
      rw [splitKet_regionProductState, MState.pure_prod_pure, MState.traceLeft_prod_eq]
    let c : Configuration 2 2 := fun _ => 0
    have hp' : reducedMState bellGridState bellGridState_norm bellEdgeᶜ =
        reducedMState (productGround c) (productGround_norm c) bellEdgeᶜ := by
      rw [hp, reducedMState_productGround]
    have he : reducedMState bellGridState bellGridState_norm {(1, 1)} =
        reducedMState (productGround c) (productGround_norm c) {(1, 1)} := by
      rw [← reducedMState_partition_traceRight bellGridState bellGridState_norm
        {(1, 1)} (bellEdgeᶜ \ {(1, 1)}) bellEdgeᶜ Finset.disjoint_sdiff
        (Finset.union_sdiff_of_subset hc), hp', reducedMState_partition_traceRight]
    rw [vonNeumannEntropy_eq_library _ bellGridState_norm, he,
      reducedMState_productGround, Sᵥₙ_of_pure_zero]
  simpa [hz] using h

-- The purity premise cannot be supplied for a single entangled Bell endpoint.
example : ¬ ∃ ψ : Ket (RegionConfiguration 2 ({(0, 1)} : Finset (Vertex 2))),
    reducedMState bellGridState bellGridState_norm {(0, 1)} = MState.pure ψ := by
  rintro ⟨ψ, hψ⟩
  have h := congrArg Sᵥₙ hψ
  rw [Sᵥₙ_of_pure_zero] at h
  have he := bellGridState_entropy
  rw [vonNeumannEntropy_eq_library _ bellGridState_norm, h] at he
  have hp : 0 < Real.log 2 := Real.log_pos (by norm_num)
  linarith

#check regionPartitionEquiv
#check cutRegionEquiv
#check reducedMState_eq_prod_of_pure_region
#check vonNeumannEntropy_eq_add_of_pure_region
assert_pure_kernel regionPartitionEquiv
assert_pure_kernel reducedMState_partition_traceRight
assert_pure_kernel reducedMState_partition_traceLeft
assert_pure_kernel cutRegionEquiv
assert_pure_kernel reducedMState_eq_prod_of_pure_region
assert_pure_kernel vonNeumannEntropy_eq_add_of_pure_region
#print axioms reducedMState_partition_traceRight
#print axioms reducedMState_eq_prod_of_pure_region
#print axioms vonNeumannEntropy_eq_add_of_pure_region
end PhysProof.GridQuantumState
