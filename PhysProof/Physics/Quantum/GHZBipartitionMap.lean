/- @dashboard
id: ghz_bipartition_map
label: GHZ — explicit maps for every nontrivial cut
phase: 2
difficulty: medium-hard
blocks: ghz_bipartition_bridge
blockedBy: ghz_fidelity_witness
witness_level: declared
desc: Constructs computational-basis cut isometries for finite qubit registers and derives the balanced GHZ Schmidt identity for every nonempty proper subset. The finite product-mixture ceiling then uses these actual maps.
relevance: Discharges the ideal target and bipartition representation obligation left explicit in the generic GHZ fidelity witness. Experimental state reconstruction remains separate.
ref: Bourennane et al., Phys. Rev. Lett. 92, 087902 (2004), Appendix
url: https://doi.org/10.1103/PhysRevLett.92.087902
-/

/- PLAIN
Split the qubits into any two nonempty groups. A basis assignment restricts
to an assignment on each group; joining the assignments reverses the split.
We turn that reversible indexing operation into a norm-preserving map of
quantum states. The all-zero and all-one branches stay distinct on both
sides, so the balanced GHZ state has two equal Schmidt weights at every
such split. Mixtures of products across any of those splits have fidelity
at most one-half with this explicit target.
confidence: 100
breaks: An empty side makes the two restricted branches coincide. The proof
models the ideal finite register, not tomography or statistical confidence.
-/

import PhysProof.Physics.Quantum.GHZFidelityWitness

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

open scoped BigOperators TensorProduct

namespace PhysProof.GHZBipartitionMap

abbrev Register (n : ℕ) := EuclideanSpace ℂ (Fin n → Bool)
abbrev LeftAssignment {n : ℕ} (S : Finset (Fin n)) := ({i // i ∈ S} → Bool)
abbrev RightAssignment {n : ℕ} (S : Finset (Fin n)) := ({i // i ∉ S} → Bool)
abbrev LeftSpace {n : ℕ} (S : Finset (Fin n)) := EuclideanSpace ℂ (LeftAssignment S)
abbrev RightSpace {n : ℕ} (S : Finset (Fin n)) := EuclideanSpace ℂ (RightAssignment S)

/-- All nonempty proper subsets, represented without choosing one preferred cut. -/
def NontrivialCut (n : ℕ) := {S : Finset (Fin n) // S.Nonempty ∧ ∃ i, i ∉ S}

/-- Restrict a global bit assignment to the chosen subset and its complement. -/
def assignmentSplit {n : ℕ} (S : Finset (Fin n)) :
    (Fin n → Bool) ≃ LeftAssignment S × RightAssignment S :=
  Equiv.piEquivPiSubtypeProd (fun i => i ∈ S) (fun _ => Bool)

/-- Basis reindexing followed by the inverse tensor-basis representation.
This is a linear isometric equivalence even at a trivial cut. -/
noncomputable def cutIsometry {n : ℕ} (S : Finset (Fin n)) :
    Register n ≃ₗᵢ[ℂ] LeftSpace S ⊗[ℂ] RightSpace S :=
  (LinearIsometryEquiv.piLpCongrLeft 2 ℂ ℂ (assignmentSplit S)).trans
    ((EuclideanSpace.basisFun (LeftAssignment S) ℂ).tensorProduct
      (EuclideanSpace.basisFun (RightAssignment S) ℂ)).repr.symm

/-- Every computational basis state maps to the product of its restrictions. -/
theorem cutIsometry_basis {n : ℕ} (S : Finset (Fin n)) (z : Fin n → Bool) :
    cutIsometry S (EuclideanSpace.basisFun (Fin n → Bool) ℂ z) =
      EuclideanSpace.basisFun (LeftAssignment S) ℂ (fun i => z i) ⊗ₜ[ℂ]
      EuclideanSpace.basisFun (RightAssignment S) ℂ (fun i => z i) := by
  classical
  rw [cutIsometry, LinearIsometryEquiv.trans_apply, EuclideanSpace.basisFun_apply,
    LinearIsometryEquiv.piLpCongrLeft_single]
  exact (OrthonormalBasis.repr_symm_single _ _).trans
    (OrthonormalBasis.tensorProduct_apply _ _ _ _)

/-- Fin 2 indexes the zero and one branches used by the existing witness. -/
def branchBit (i : Fin 2) : Bool := decide (i = 1)

theorem branchBit_injective : Function.Injective branchBit := by
  intro i j h
  fin_cases i <;> fin_cases j <;> simp_all [branchBit]

/-- Two constant-assignment computational basis vectors. -/
noncomputable def branches (α : Type*) [Fintype α] [DecidableEq α] :
    Fin 2 → EuclideanSpace ℂ (α → Bool) :=
  fun i => EuclideanSpace.basisFun (α → Bool) ℂ (fun _ => branchBit i)

/-- A nonempty register makes the zero and one assignments distinct. -/
theorem branches_orthonormal (α : Type*) [Fintype α] [DecidableEq α] [Nonempty α] :
    Orthonormal ℂ (branches α) := by
  classical
  apply (EuclideanSpace.basisFun (α → Bool) ℂ).orthonormal.comp
  intro i j h
  apply branchBit_injective
  exact congrFun h (Classical.choice (inferInstance : Nonempty α))

/-- The balanced ideal n-qubit GHZ vector in the global computational basis. -/
noncomputable def ghz (n : ℕ) : Register n :=
  ∑ i : Fin 2, GHZFidelityWitness.halfAmplitude • branches (Fin n) i

theorem ghz_norm {n : ℕ} (hn : 0 < n) : ‖ghz n‖ = 1 := by
  haveI : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  have hs : ‖ghz n‖ ^ 2 = 1 := by
    rw [ghz, GHZFidelityWitness.orthonormal_sum_norm_sq _ _ (branches_orthonormal (Fin n))]
    norm_num [GHZFidelityWitness.halfAmplitude_norm_sq]
  nlinarith [norm_nonneg (ghz n)]

/-- The target identity is constructed for every cut, rather than assumed.
Only nontrivial cuts have orthonormal local branch families. -/
theorem cutIsometry_ghz {n : ℕ} (S : Finset (Fin n)) :
    cutIsometry S (ghz n) = GHZFidelityWitness.balancedTarget
      (branches {i // i ∈ S}) (branches {i // i ∉ S}) := by
  simp only [ghz, map_sum, map_smul, branches, cutIsometry_basis,
    GHZFidelityWitness.balancedTarget, GHZFidelityWitness.schmidtState]

theorem left_branches_orthonormal {n : ℕ} (S : NontrivialCut n) :
    Orthonormal ℂ (branches {i // i ∈ S.val}) := by
  obtain ⟨i, hi⟩ := S.property.1
  haveI : Nonempty {i // i ∈ S.val} := ⟨⟨i, hi⟩⟩
  exact branches_orthonormal _

theorem right_branches_orthonormal {n : ℕ} (S : NontrivialCut n) :
    Orthonormal ℂ (branches {i // i ∉ S.val}) := by
  obtain ⟨i, hi⟩ := S.property.2
  haveI : Nonempty {i // i ∉ S.val} := ⟨⟨i, hi⟩⟩
  exact branches_orthonormal _

/-- Embed an actual product across a chosen physical subset into the global register. -/
noncomputable def cutProduct {n : ℕ} (S : Finset (Fin n))
    (x : LeftSpace S) (y : RightSpace S) : Register n :=
  (cutIsometry S).symm (x ⊗ₜ[ℂ] y)

theorem cutProduct_norm {n : ℕ} (S : Finset (Fin n))
    (x : LeftSpace S) (y : RightSpace S) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    ‖cutProduct S x y‖ = 1 := by
  simp [cutProduct, TensorProduct.norm_tmul, hx, hy]

/-- Finite mixtures of normalized products across arbitrary nontrivial subsets
have GHZ fidelity at most one-half. No cut map or target identity is a premise. -/
theorem ghz_product_ensemble_fidelity_le {n : ℕ} {J : Type*} [Fintype J]
    (cuts : J → NontrivialCut n) (weight : J → ℝ)
    (x : ∀ j, LeftSpace (cuts j).val) (y : ∀ j, RightSpace (cuts j).val)
    (hweight : ∀ j, 0 ≤ weight j) (hsum : ∑ j, weight j = 1)
    (hx : ∀ j, ‖x j‖ = 1) (hy : ∀ j, ‖y j‖ = 1) :
    GHZFidelityWitness.ensembleFidelity (ghz n) weight
      (fun j => cutProduct (cuts j).val (x j) (y j)) ≤ 1 / 2 := by
  apply GHZFidelityWitness.finite_biseparable_fidelity_le
    (fun j => LeftSpace (cuts j).val) (fun j => RightSpace (cuts j).val)
    (ghz n) weight _ (fun j => (cutIsometry (cuts j).val).toLinearIsometry)
    (fun _ => fun _ : Fin 2 => GHZFidelityWitness.halfAmplitude)
    (fun j => branches {i // i ∈ (cuts j).val})
    (fun j => branches {i // i ∉ (cuts j).val}) x y hweight hsum
    (fun j => left_branches_orthonormal (cuts j))
    (fun j => right_branches_orthonormal (cuts j)) hx hy
  · intro j
    exact cutIsometry_ghz (cuts j).val
  · intro j
    exact (cutIsometry (cuts j).val).apply_symm_apply _
  · norm_num
  · intro j i
    exact le_of_eq GHZFidelityWitness.halfAmplitude_norm_sq

/-- Every constant-assignment basis vector is normalized, even for an empty side. -/
theorem branches_norm (α : Type*) [Fintype α] [DecidableEq α] (i : Fin 2) :
    ‖branches α i‖ = 1 :=
  (EuclideanSpace.basisFun (α → Bool) ℂ).orthonormal.norm_eq_one _

/-- Recombining the two restricted branch products gives the global branch. -/
theorem cutProduct_branch {n : ℕ} (S : Finset (Fin n)) (i : Fin 2) :
    cutProduct S (branches {j // j ∈ S} i) (branches {j // j ∉ S} i) =
      branches (Fin n) i := by
  apply (cutIsometry S).injective
  rw [cutProduct, LinearIsometryEquiv.apply_symm_apply]
  exact (cutIsometry_basis S (fun _ => branchBit i)).symm

/-- Each global branch attains the half ceiling at every nontrivial cut. -/
theorem ghz_branch_fidelity {n : ℕ} (S : NontrivialCut n) (i : Fin 2) :
    GHZFidelityWitness.pureFidelity (ghz n) (branches (Fin n) i) = 1 / 2 := by
  have hi := (cutIsometry S.val).inner_map_map (ghz n) (branches (Fin n) i)
  unfold GHZFidelityWitness.pureFidelity
  rw [← hi, cutIsometry_ghz]
  change ‖inner ℂ (GHZFidelityWitness.balancedTarget _ _)
    (cutIsometry S.val (EuclideanSpace.basisFun (Fin n → Bool) ℂ (fun _ => branchBit i)))‖ ^ 2 = _
  rw [cutIsometry_basis]
  exact (GHZFidelityWitness.schmidt_basis_fidelity _ _ _
    (left_branches_orthonormal S) (right_branches_orthonormal S) i).trans
    GHZFidelityWitness.halfAmplitude_norm_sq

/-- Any singleton of a three-qubit register is a nontrivial physical cut. -/
def singletonCut (i : Fin 3) : NontrivialCut 3 :=
  ⟨{i}, by
    constructor
    · exact ⟨i, by simp⟩
    · fin_cases i
      · exact ⟨1, by decide⟩
      · exact ⟨0, by decide⟩
      · exact ⟨0, by decide⟩⟩

/-- The two components deliberately use different bipartitions. -/
def exampleCuts : Fin 2 → NontrivialCut 3 := ![singletonCut 0, singletonCut 1]

theorem exampleCuts_different : (exampleCuts 0).val ≠ (exampleCuts 1).val := by decide

/-- A concrete three-qubit mixture: equal weights, normalized products, and
fidelity exactly one-half, even though its components use different cuts. -/
theorem three_qubit_mixture_saturates :
    (∑ _j : Fin 2, (1 : ℝ) / 2) = 1 ∧ (0 : ℝ) ≤ 1 / 2 ∧
    (∀ j : Fin 2, ‖branches {i // i ∈ (exampleCuts j).val} j‖ = 1 ∧
      ‖branches {i // i ∉ (exampleCuts j).val} j‖ = 1) ∧
    GHZFidelityWitness.ensembleFidelity (ghz 3) (fun _ : Fin 2 => (1 : ℝ) / 2)
      (fun j => cutProduct (exampleCuts j).val
        (branches {i // i ∈ (exampleCuts j).val} j)
        (branches {i // i ∉ (exampleCuts j).val} j)) = 1 / 2 := by
  refine ⟨by norm_num, by norm_num, ?_, ?_⟩
  · intro j
    exact ⟨branches_norm _ _, branches_norm _ _⟩
  · unfold GHZFidelityWitness.ensembleFidelity
    simp only [cutProduct_branch, ghz_branch_fidelity (singletonCut 0)]
    norm_num

/-- The concrete GHZ state has fidelity one, so it lies strictly above the
half ceiling of every represented finite biseparable ensemble. -/
theorem three_qubit_self_fidelity :
    GHZFidelityWitness.pureFidelity (ghz 3) (ghz 3) = 1 := by
  simp [GHZFidelityWitness.pureFidelity, inner_self_eq_norm_sq_to_K,
    ghz_norm (show 0 < 3 by norm_num)]

/-- A pure product is the one-component case of the actual mixture theorem. -/
theorem ghz_cut_product_fidelity_le {n : ℕ} (S : NontrivialCut n)
    (x : LeftSpace S.val) (y : RightSpace S.val) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    GHZFidelityWitness.pureFidelity (ghz n) (cutProduct S.val x y) ≤ 1 / 2 := by
  have h := ghz_product_ensemble_fidelity_le (fun _ : Unit => S) (fun _ => 1)
    (fun _ => x) (fun _ => y) (fun _ => by norm_num) (by simp)
    (fun _ => hx) (fun _ => hy)
  simpa [GHZFidelityWitness.ensembleFidelity] using h

/-- The actual three-qubit target is entangled at every nontrivial physical cut. -/
theorem three_qubit_not_product (S : NontrivialCut 3) :
    ¬ ∃ (x : LeftSpace S.val) (y : RightSpace S.val),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ ghz 3 = cutProduct S.val x y := by
  rintro ⟨x, y, hx, hy, heq⟩
  have h := ghz_cut_product_fidelity_le S x y hx hy
  rw [← heq, three_qubit_self_fidelity] at h
  norm_num at h

/-- On an empty side the two restricted assignments coincide: the needed
orthogonality hypothesis fails, despite the split map still existing. -/
theorem empty_side_branches_coincide (n : ℕ) :
    branches {i : Fin n // i ∈ (∅ : Finset (Fin n))} 0 =
      branches {i : Fin n // i ∈ (∅ : Finset (Fin n))} 1 := by
  unfold branches
  apply congrArg (fun f => EuclideanSpace.basisFun
    ({i : Fin n // i ∈ (∅ : Finset (Fin n))} → Bool) ℂ f)
  funext i
  exact False.elim (Finset.notMem_empty i.val i.property)

/-- A concrete trivial-cut control: the three-qubit GHZ target itself is a
unit product across the empty cut and has product fidelity one. Including
this cut would make the half-ceiling statement false. -/
theorem empty_cut_product_control :
    ∃ (x : LeftSpace (∅ : Finset (Fin 3))) (y : RightSpace (∅ : Finset (Fin 3))),
      ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ ghz 3 = cutProduct ∅ x y ∧
      GHZFidelityWitness.pureFidelity (ghz 3) (cutProduct ∅ x y) = 1 := by
  let x := branches {i : Fin 3 // i ∈ (∅ : Finset (Fin 3))} 0
  let y := ∑ j : Fin 2, GHZFidelityWitness.halfAmplitude •
    branches {i : Fin 3 // i ∉ (∅ : Finset (Fin 3))} j
  haveI : Nonempty {i : Fin 3 // i ∉ (∅ : Finset (Fin 3))} := ⟨⟨0, by simp⟩⟩
  have hy : ‖y‖ = 1 := by
    have hs : ‖y‖ ^ 2 = 1 := by
      dsimp [y]
      rw [GHZFidelityWitness.orthonormal_sum_norm_sq _ _ (branches_orthonormal _)]
      norm_num [GHZFidelityWitness.halfAmplitude_norm_sq]
    nlinarith [norm_nonneg y]
  have heq : ghz 3 = cutProduct ∅ x y := by
    apply (cutIsometry ∅).injective
    rw [cutProduct, LinearIsometryEquiv.apply_symm_apply, cutIsometry_ghz]
    simp only [GHZFidelityWitness.balancedTarget, GHZFidelityWitness.schmidtState,
      Fin.sum_univ_two, x, y, TensorProduct.tmul_add, TensorProduct.tmul_smul]
    rw [empty_side_branches_coincide]
  refine ⟨x, y, branches_norm _ _, hy, heq, ?_⟩
  rw [← heq]
  exact three_qubit_self_fidelity

example : ¬ (∅ : Finset (Fin 3)).Nonempty := by simp
example : ‖ghz 3‖ = 1 := ghz_norm (by norm_num)
example : (exampleCuts 0).val ≠ (exampleCuts 1).val := exampleCuts_different
example : ¬ ∃ (x : LeftSpace (singletonCut 0).val) (y : RightSpace (singletonCut 0).val),
    ‖x‖ = 1 ∧ ‖y‖ = 1 ∧ ghz 3 = cutProduct (singletonCut 0).val x y :=
  three_qubit_not_product (singletonCut 0)

#check cutIsometry_ghz
#check ghz_product_ensemble_fidelity_le

assert_pure_kernel cutIsometry_basis
assert_pure_kernel branchBit_injective
assert_pure_kernel branches_orthonormal
assert_pure_kernel ghz_norm
assert_pure_kernel cutIsometry_ghz
assert_pure_kernel left_branches_orthonormal
assert_pure_kernel right_branches_orthonormal
assert_pure_kernel cutProduct_norm
assert_pure_kernel ghz_product_ensemble_fidelity_le

assert_pure_kernel branches_norm
assert_pure_kernel cutProduct_branch
assert_pure_kernel ghz_branch_fidelity
assert_pure_kernel exampleCuts_different
assert_pure_kernel three_qubit_mixture_saturates
assert_pure_kernel three_qubit_self_fidelity
assert_pure_kernel ghz_cut_product_fidelity_le
assert_pure_kernel three_qubit_not_product
assert_pure_kernel empty_side_branches_coincide
assert_pure_kernel empty_cut_product_control

end PhysProof.GHZBipartitionMap
