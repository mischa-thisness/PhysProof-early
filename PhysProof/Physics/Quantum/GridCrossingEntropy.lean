import PhysProof.Physics.Quantum.GridNestedReduction
import PhysProof.Physics.Quantum.GridComplementEntropy

/-!
# Entropy change from a gate crossing a grid cut

A unitary on G leaves the actual reduction on A minus G unchanged. Splitting
the reduction on A into its touched and untouched sites gives the bound
`2 * card (A ∩ G) * log q` on the absolute entropy change. This is a finite
local-gate bound, independent of the exterior volume; it does not construct
a low-depth circuit for an arbitrary gapped ground state. Purity also gives
the complementary bound with `Aᶜ ∩ G`, so either side of the cut can be used.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
open Kronecker
namespace PhysProof.GridQuantumState
variable {L q : ℕ} {S A : Finset (Vertex L)}

def withinSplitOperator (hSA : S ⊆ A)
    (H : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    Matrix (RegionConfiguration q S × RegionConfiguration q (A \ S))
      (RegionConfiguration q S × RegionConfiguration q (A \ S)) ℂ :=
  H.submatrix (regionSplitEquiv hSA) (regionSplitEquiv hSA)

theorem withinSplitOperator_injective (hSA : S ⊆ A) :
    Function.Injective (withinSplitOperator (q := q) hSA) := by
  intro H K h
  ext x y
  obtain ⟨p, rfl⟩ := (regionSplitEquiv hSA).surjective x
  obtain ⟨r, rfl⟩ := (regionSplitEquiv hSA).surjective y
  exact congrFun (congrFun h p) r

theorem withinSplitOperator_liftWithin (hSA : S ⊆ A)
    (a : Matrix (RegionConfiguration q S) (RegionConfiguration q S) ℂ) :
    withinSplitOperator hSA (liftWithin hSA a) = a ⊗ₖ
      (1 : Matrix (RegionConfiguration q (A \ S)) (RegionConfiguration q (A \ S)) ℂ) := by
  classical
  ext ⟨x, z⟩ ⟨y, w⟩
  have hout : (∀ v : {v // v ∈ A}, v.val ∉ S →
      regionSplitEquiv hSA (x, z) v = regionSplitEquiv hSA (y, w) v) ↔ z = w := by
    constructor
    · intro h
      funext v
      have hv := h ⟨v.val, (Finset.mem_sdiff.mp v.property).1⟩
        (Finset.mem_sdiff.mp v.property).2
      simpa [regionSplitEquiv, (Finset.mem_sdiff.mp v.property).2] using hv
    · rintro rfl v hv
      simp [regionSplitEquiv, hv]
  have hx : restrictRegion hSA (regionSplitEquiv hSA (x, z)) = x := by
    funext v
    simp [restrictRegion, regionSplitEquiv, v.property]
  have hy : restrictRegion hSA (regionSplitEquiv hSA (y, w)) = y := by
    funext v
    simp [restrictRegion, regionSplitEquiv, v.property]
  change (if ∀ v : {v // v ∈ A}, v.val ∉ S →
    regionSplitEquiv hSA (x, z) v = regionSplitEquiv hSA (y, w) v
    then a (restrictRegion hSA (regionSplitEquiv hSA (x, z)))
      (restrictRegion hSA (regionSplitEquiv hSA (y, w))) else 0) = a x y * _
  simp only [hout, hx, hy, Matrix.one_apply]
  split_ifs <;> simp

/-- A local unitary remains unitary when identity is added on extra sites. -/
theorem liftWithin_unitary (hSA : S ⊆ A)
    (U : Matrix.unitaryGroup (RegionConfiguration q S) ℂ) :
    liftWithin hSA U.val ∈ Matrix.unitaryGroup (RegionConfiguration q A) ℂ := by
  classical
  rw [Matrix.mem_unitaryGroup_iff']
  change (liftWithin hSA U.val).conjTranspose * liftWithin hSA U.val = 1
  apply withinSplitOperator_injective hSA
  have hm (H K : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
      withinSplitOperator hSA (H * K) =
        withinSplitOperator hSA H * withinSplitOperator hSA K :=
    (Matrix.submatrix_mul_equiv H K (regionSplitEquiv hSA) (regionSplitEquiv hSA)
      (regionSplitEquiv hSA)).symm
  have ho : withinSplitOperator (q := q) hSA 1 = 1 :=
    Matrix.submatrix_one_equiv (regionSplitEquiv hSA)
  rw [hm, ho]
  change (withinSplitOperator hSA (liftWithin hSA U.val)).conjTranspose *
    withinSplitOperator hSA (liftWithin hSA U.val) = 1
  rw [withinSplitOperator_liftWithin, Matrix.conjTranspose_kronecker,
    Matrix.conjTranspose_one, ← Matrix.mul_kronecker_mul]
  have hu : U.val.conjTranspose * U.val = 1 := U.property.1
  rw [hu, Matrix.one_mul, Matrix.one_kronecker_one]

/-- A unitary supported away from a region leaves its actual reduced matrix unchanged. -/
theorem reducedDensity_liftLocal_disjoint (B G : Finset (Vertex L))
    (hBG : Disjoint B G) (U : Matrix.unitaryGroup (RegionConfiguration q G) ℂ)
    (Ω : State L q) :
    reducedDensity (asMap (liftLocal G U.val) Ω) B = reducedDensity Ω B := by
  classical
  have hGB : G ⊆ Bᶜ := fun v hv => Finset.mem_compl.mpr
    (fun hb => Finset.disjoint_left.mp hBG hb hv)
  have hu : (liftWithin hGB U.val).conjTranspose * liftWithin hGB U.val = 1 :=
    (liftWithin_unitary hGB U).1
  rw [← liftLocal_liftWithin hGB U.val]
  exact reducedDensity_liftLocal_compl_unitary B _ hu Ω

/-- Only sites of the region touched by the gate enter the entropy-change bound. -/
theorem abs_entropy_change_local_gate (A G : Finset (Vertex L))
    (U : Matrix.unitaryGroup (RegionConfiguration q G) ℂ)
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    |vonNeumannEntropy (asMap (liftLocal G U.val) Ω) A - vonNeumannEntropy Ω A| ≤
      2 * ((A ∩ G).card * Real.log q) := by
  classical
  have hn : ‖asMap (liftLocal G U.val) Ω‖ = 1 := (norm_liftLocal_unitary G U Ω).trans hΩ
  have hd : Disjoint (A \ (A ∩ G)) G := by
    apply Finset.disjoint_left.mpr
    intro v hv hg
    exact (Finset.mem_sdiff.mp hv).2 (Finset.mem_inter.mpr
      ⟨(Finset.mem_sdiff.mp hv).1, hg⟩)
  have hm : reducedMState (asMap (liftLocal G U.val) Ω) hn (A \ (A ∩ G)) =
      reducedMState Ω hΩ (A \ (A ∩ G)) := by
    apply MState.ext_m
    exact reducedDensity_liftLocal_disjoint _ G hd U Ω
  exact abs_grid_entropy_sub_le_of_remainder_eq _ Ω hn hΩ Finset.inter_subset_left hm

/-- A pure state's entropy can instead be bounded by the touched sites on the other side. -/
theorem abs_entropy_change_local_gate_compl (A G : Finset (Vertex L))
    (U : Matrix.unitaryGroup (RegionConfiguration q G) ℂ)
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    |vonNeumannEntropy (asMap (liftLocal G U.val) Ω) A - vonNeumannEntropy Ω A| ≤
      2 * ((Aᶜ ∩ G).card * Real.log q) := by
  have hn : ‖asMap (liftLocal G U.val) Ω‖ = 1 := (norm_liftLocal_unitary G U Ω).trans hΩ
  simpa only [vonNeumannEntropy_compl _ hn, vonNeumannEntropy_compl Ω hΩ] using
    abs_entropy_change_local_gate Aᶜ G U Ω hΩ

example (U : Matrix.unitaryGroup
    (RegionConfiguration 2 ({(0, 0), (0, 1)} : Finset (Vertex 2))) ℂ)
    (Ω : State 2 2) (hΩ : ‖Ω‖ = 1) :
    |vonNeumannEntropy (asMap (liftLocal {(0, 0), (0, 1)} U.val) Ω) {(0, 0)} -
      vonNeumannEntropy Ω {(0, 0)}| ≤ 2 * Real.log 2 := by
  simpa using abs_entropy_change_local_gate {(0, 0)} {(0, 0), (0, 1)} U Ω hΩ

#check withinSplitOperator
#check abs_entropy_change_local_gate
assert_pure_kernel withinSplitOperator_injective
assert_pure_kernel withinSplitOperator_liftWithin
assert_pure_kernel liftWithin_unitary
assert_pure_kernel reducedDensity_liftLocal_disjoint
assert_pure_kernel abs_entropy_change_local_gate
assert_pure_kernel abs_entropy_change_local_gate_compl
end PhysProof.GridQuantumState
