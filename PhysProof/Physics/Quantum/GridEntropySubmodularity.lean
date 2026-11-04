import PhysProof.Physics.Quantum.GridPureRegion

/-!
# Entropy submodularity for arbitrary grid regions

Split A ∪ B into the disjoint regions A \ B, A ∩ B, and B \ A. The actual union
reduction is relabeled by their configuration spaces. Compatibility of the two
grouping orders identifies its actual marginals, so finite-state strong
subadditivity gives S(A ∪ B) + S(A ∩ B) ≤ S(A) + S(B). Entropy nonnegativity then
gives union subadditivity without a disjointness assumption.

Only normalization is assumed. No marginal identity, entropy inequality,
purity, product, Hamiltonian or gap conclusion is supplied as a premise.
Arbitrary-overlap conditional mutual information is not claimed nonnegative:
the Bell control below makes the usual four-entropy expression negative when
the two named regions overlap outside the conditioner.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

private theorem traceRight_relabel_factors {a b c d : Type*}
    [Fintype a] [Fintype b] [Fintype c] [Fintype d]
    [DecidableEq a] [DecidableEq b] [DecidableEq c] [DecidableEq d]
    (ρ : MState (c × d)) (e : a ≃ c) (f : b ≃ d) :
    (ρ.relabel (e.prodCongr f)).traceRight = ρ.traceRight.relabel e := by
  apply MState.ext_m
  ext x y
  change (∑ z : b, ρ.m (e x, f z) (e y, f z)) = ∑ z : d, ρ.m (e x, z) (e y, z)
  exact f.sum_comp (fun z => ρ.m (e x, z) (e y, z))

private theorem traceLeft_relabel_factors {a b c d : Type*}
    [Fintype a] [Fintype b] [Fintype c] [Fintype d]
    [DecidableEq a] [DecidableEq b] [DecidableEq c] [DecidableEq d]
    (ρ : MState (c × d)) (e : a ≃ c) (f : b ≃ d) :
    (ρ.relabel (e.prodCongr f)).traceLeft = ρ.traceLeft.relabel f := by
  apply MState.ext_m
  ext x y
  change (∑ z : a, ρ.m (e z, f x) (e z, f y)) = ∑ z : c, ρ.m (z, f x) (z, f y)
  exact e.sum_comp (fun z => ρ.m (z, f x) (z, f y))

private def partitionA (A B : Finset (Vertex L)) :
    RegionConfiguration q (A \ B) × RegionConfiguration q (A ∩ B) ≃
      RegionConfiguration q A :=
  regionPartitionEquiv _ _ _ (by
    apply Finset.disjoint_left.mpr
    intro v hp hq
    exact (Finset.mem_sdiff.mp hp).2 (Finset.mem_inter.mp hq).2) (by
    ext v
    simp only [Finset.mem_union, Finset.mem_sdiff, Finset.mem_inter]
    tauto)

private def partitionB (A B : Finset (Vertex L)) :
    RegionConfiguration q (A ∩ B) × RegionConfiguration q (B \ A) ≃
      RegionConfiguration q B :=
  regionPartitionEquiv _ _ _ (by
    apply Finset.disjoint_left.mpr
    intro v hq hr
    exact (Finset.mem_sdiff.mp hr).2 (Finset.mem_inter.mp hq).1) (by
    ext v
    simp only [Finset.mem_union, Finset.mem_sdiff, Finset.mem_inter]
    tauto)

private def unionLeftPartition (A B : Finset (Vertex L)) :
    RegionConfiguration q A × RegionConfiguration q (B \ A) ≃
      RegionConfiguration q (A ∪ B) :=
  regionPartitionEquiv _ _ _ Finset.disjoint_sdiff (by
    ext v
    simp only [Finset.mem_union, Finset.mem_sdiff]
    tauto)

private def unionRightPartition (A B : Finset (Vertex L)) :
    RegionConfiguration q (A \ B) × RegionConfiguration q B ≃
      RegionConfiguration q (A ∪ B) :=
  regionPartitionEquiv _ _ _ (by
    apply Finset.disjoint_left.mpr
    intro v hp hb
    exact (Finset.mem_sdiff.mp hp).2 hb) (by
    ext v
    simp only [Finset.mem_union, Finset.mem_sdiff]
    tauto)

private theorem triple_gluing (A B : Finset (Vertex L))
    (p : RegionConfiguration q (A \ B)) (t : RegionConfiguration q (A ∩ B))
    (r : RegionConfiguration q (B \ A)) :
    unionRightPartition A B (p, partitionB A B (t, r)) =
      unionLeftPartition A B (partitionA A B (p, t), r) := by
  funext v
  by_cases ha : v.val ∈ A <;> by_cases hb : v.val ∈ B <;>
    simp [unionRightPartition, unionLeftPartition, partitionA, partitionB,
      regionPartitionEquiv, ha, hb]

/-- Strong subadditivity of the actual reduced states gives grid entropy
submodularity for arbitrary, possibly overlapping, regions. -/
theorem vonNeumannEntropy_submodular (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω (A ∪ B) + vonNeumannEntropy Ω (A ∩ B) ≤
      vonNeumannEntropy Ω A + vonNeumannEntropy Ω B := by
  let ρ := (reducedMState Ω hΩ (A ∪ B)).relabel
    (((Equiv.refl (RegionConfiguration q (A \ B))).prodCongr (partitionB A B)).trans
      (unionRightPartition A B))
  have hB : ρ.traceLeft = (reducedMState Ω hΩ B).relabel (partitionB A B) := by
    change (((reducedMState Ω hΩ (A ∪ B)).relabel (unionRightPartition A B)).relabel
      ((Equiv.refl _).prodCongr (partitionB A B))).traceLeft = _
    rw [traceLeft_relabel_factors]
    simp only [unionRightPartition, reducedMState_partition_traceLeft]
  have hQ : ρ.traceLeft.traceRight = reducedMState Ω hΩ (A ∩ B) := by
    rw [hB, partitionB, reducedMState_partition_traceRight]
  have hgroup : ρ.assoc' =
      ((reducedMState Ω hΩ (A ∪ B)).relabel (unionLeftPartition A B)).relabel
        ((partitionA A B).prodCongr (Equiv.refl (RegionConfiguration q (B \ A)))) := by
    apply MState.ext_m
    ext x y
    change (reducedMState Ω hΩ (A ∪ B)).m
      (unionRightPartition A B (x.1.1, partitionB A B (x.1.2, x.2)))
      (unionRightPartition A B (y.1.1, partitionB A B (y.1.2, y.2))) =
      (reducedMState Ω hΩ (A ∪ B)).m
        (unionLeftPartition A B (partitionA A B (x.1.1, x.1.2), x.2))
        (unionLeftPartition A B (partitionA A B (y.1.1, y.1.2), y.2))
    rw [triple_gluing, triple_gluing]
  have hA : ρ.assoc'.traceRight = (reducedMState Ω hΩ A).relabel (partitionA A B) := by
    rw [hgroup, traceRight_relabel_factors]
    simp only [unionLeftPartition, reducedMState_partition_traceRight]
  have hU : Sᵥₙ ρ = Sᵥₙ (reducedMState Ω hΩ (A ∪ B)) := Sᵥₙ_relabel _ _
  have h := Sᵥₙ_strong_subadditivity ρ
  change Sᵥₙ ρ + Sᵥₙ ρ.traceLeft.traceRight ≤
    Sᵥₙ ρ.assoc'.traceRight + Sᵥₙ ρ.traceLeft at h
  rw [hQ, hA, hB, hU] at h
  simpa only [Sᵥₙ_relabel, ← vonNeumannEntropy_eq_library Ω hΩ] using h

/-- Union entropy is subadditive even when the regions overlap. -/
theorem vonNeumannEntropy_union_le_add_general (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A B : Finset (Vertex L)) :
    vonNeumannEntropy Ω (A ∪ B) ≤ vonNeumannEntropy Ω A + vonNeumannEntropy Ω B := by
  linarith [vonNeumannEntropy_submodular Ω hΩ A B,
    vonNeumannEntropy_nonneg Ω hΩ (A ∩ B)]

-- Actual basis product states attain equality in the stronger inequality.
example (c : Configuration L q) (A B : Finset (Vertex L)) :
    vonNeumannEntropy (productGround c) (A ∪ B) +
        vonNeumannEntropy (productGround c) (A ∩ B) =
      vonNeumannEntropy (productGround c) A + vonNeumannEntropy (productGround c) B := by
  simp

-- Identical overlapping regions attain equality for every actual state.
example (Ω : State L q) (A : Finset (Vertex L)) :
    vonNeumannEntropy Ω (A ∪ A) + vonNeumannEntropy Ω (A ∩ A) =
      vonNeumannEntropy Ω A + vonNeumannEntropy Ω A := by simp

-- The empty-region endpoint directly instantiates the new general union bound.
example (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    vonNeumannEntropy Ω A ≤ vonNeumannEntropy Ω ∅ + vonNeumannEntropy Ω A := by
  simpa only [Finset.empty_union] using vonNeumannEntropy_union_le_add_general Ω hΩ ∅ A

-- Disjoint subadditivity is recovered without importing the separate disjoint leaf.
example (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A B : Finset (Vertex L))
    (hAB : Disjoint A B) :
    vonNeumannEntropy Ω (A ∪ B) ≤ vonNeumannEntropy Ω A + vonNeumannEntropy Ω B := by
  have hi : A ∩ B = ∅ := Finset.disjoint_iff_inter_eq_empty.mp hAB
  simpa [hi, vonNeumannEntropy_empty Ω hΩ] using vonNeumannEntropy_submodular Ω hΩ A B

-- The four-entropy CMI expression can be negative for arbitrary overlaps:
-- take F=G equal to one Bell endpoint and H=Fᶜ. No CMI-nonnegativity claim follows.
example :
    let F : Finset (Vertex 2) := {(0, 1)}
    let H := Fᶜ
    let t := vonNeumannEntropy bellGridState (F ∪ H) +
      vonNeumannEntropy bellGridState (F ∪ H) - vonNeumannEntropy bellGridState H -
      vonNeumannEntropy bellGridState (F ∪ F ∪ H)
    t = -Real.log 2 ∧ t < 0 := by
  dsimp only
  rw [Finset.union_self, Finset.union_compl, vonNeumannEntropy_univ _ bellGridState_norm,
    vonNeumannEntropy_compl _ bellGridState_norm, bellGridState_entropy]
  constructor
  · ring
  · have hp : 0 < Real.log 2 := Real.log_pos (by norm_num)
    linarith

#check vonNeumannEntropy_submodular
#check vonNeumannEntropy_union_le_add_general
assert_pure_kernel vonNeumannEntropy_submodular
assert_pure_kernel vonNeumannEntropy_union_le_add_general
#print axioms vonNeumannEntropy_submodular
#print axioms vonNeumannEntropy_union_le_add_general
end PhysProof.GridQuantumState
