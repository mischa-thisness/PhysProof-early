/- @dashboard
id: branching_state_cuts
label: Branching states — explicit product branches at every cut
domain: quantum_info
phase: 2
difficulty: hard
blocks: qd_biseparable_bridge
blockedBy: branching_state_fidelity, ghz_bipartition_map
witness_level: declared
desc: Constructs finite rotated product vectors, their cut factorizations and overlap products, supporting fidelity bounds across physical bipartitions.
relevance: Replaces supplied cut decompositions with computational-basis product states and computed overlaps.
ref: Chen et al., Science Bulletin 64, 580–585 (2019), Eq.1; Bourennane et al., PRL 92, 087902 (2004), Appendix
url: https://doi.org/10.1016/j.scib.2019.03.032
-/

/- PLAIN
A branch made from local qubit rotations factors across every subset of
qubits. Its overlap with the all-zero branch is the product of the local
cosines. We construct the cut maps and prove these identities in the same
finite register, so later fidelity bounds use the actual target vectors.
confidence: 100
breaks: These are finite ideal qubit states. Experimental reconstruction,
calibration and statistical confidence remain separate.
-/

import PhysProof.Physics.Quantum.BranchingStateFidelity

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

open scoped BigOperators TensorProduct

namespace PhysProof.BranchingStateCuts

open GHZBipartitionMap BranchingStateFidelity

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- Computational-basis amplitudes of a finite product of local qubit vectors. -/
noncomputable def productVector (f : α → Bool → ℂ) : EuclideanSpace ℂ (α → Bool) :=
  WithLp.toLp 2 (fun z => ∏ i, f i (z i))

theorem productVector_inner (f g : α → Bool → ℂ) :
    inner ℂ (productVector f) (productVector g) =
      ∏ i, ∑ b : Bool, star (f i b) * g i b := by
  classical
  simp only [PiLp.inner_apply, RCLike.inner_apply', productVector]
  change (∑ z : α → Bool, star (∏ i, f i (z i)) * ∏ i, g i (z i)) = _
  simp_rw [star_prod, ← Finset.prod_mul_distrib]
  exact (Fintype.prod_sum (fun i b => star (f i b) * g i b)).symm

theorem productVector_norm (f : α → Bool → ℂ)
    (hf : ∀ i, ∑ b : Bool, star (f i b) * f i b = 1) : ‖productVector f‖ = 1 := by
  have hi : inner ℂ (productVector f) (productVector f) = 1 := by
    rw [productVector_inner]
    simp only [hf, Finset.prod_const_one]
  have hn : ‖productVector f‖ ^ 2 = 1 := by
    rw [← inner_self_eq_norm_sq (𝕜 := ℂ), hi]
    norm_num
  nlinarith [norm_nonneg (productVector f)]

/-- A y-axis rotation of the local zero vector, parameterized by its half-angle. -/
noncomputable def localRotation (θ : ℝ) (b : Bool) : ℂ :=
  if b then (Real.sin θ : ℂ) else (Real.cos θ : ℂ)

noncomputable def rotatedProduct (θ : α → ℝ) : EuclideanSpace ℂ (α → Bool) :=
  productVector (fun i => localRotation (θ i))

noncomputable def zeroVector (α : Type*) [Fintype α] [DecidableEq α] :
    EuclideanSpace ℂ (α → Bool) :=
  EuclideanSpace.basisFun (α → Bool) ℂ (fun _ => false)

theorem rotatedProduct_norm (θ : α → ℝ) : ‖rotatedProduct θ‖ = 1 := by
  apply productVector_norm
  intro i
  simp only [Fintype.sum_bool, localRotation, Bool.false_eq_true, ite_false, ite_true,
    Complex.star_def, Complex.conj_ofReal]
  have h : Real.cos (θ i) ^ 2 + Real.sin (θ i) ^ 2 = 1 := Real.cos_sq_add_sin_sq (θ i)
  exact_mod_cast (by nlinarith : Real.sin (θ i) * Real.sin (θ i) +
    Real.cos (θ i) * Real.cos (θ i) = 1)

theorem zeroVector_norm : ‖zeroVector α‖ = 1 :=
  (EuclideanSpace.basisFun (α → Bool) ℂ).orthonormal.norm_eq_one _

theorem zero_rotated_inner (θ : α → ℝ) :
    inner ℂ (zeroVector α) (rotatedProduct θ) = (∏ i, Real.cos (θ i) : ℝ) := by
  rw [zeroVector, EuclideanSpace.basisFun_apply, EuclideanSpace.inner_single_left]
  simp [rotatedProduct, productVector, localRotation]

/-- The existing basis reindexing computes the product factorization at any cut. -/
theorem cut_productVector {n : ℕ} (S : Finset (Fin n)) (f : Fin n → Bool → ℂ) :
    cutIsometry S (productVector f) =
      productVector (fun i : {i // i ∈ S} => f i) ⊗ₜ[ℂ]
        productVector (fun i : {i // i ∉ S} => f i) := by
  classical
  let basis := (EuclideanSpace.basisFun (LeftAssignment S) ℂ).tensorProduct
    (EuclideanSpace.basisFun (RightAssignment S) ℂ)
  apply basis.repr.injective
  ext z
  rcases z with ⟨x, y⟩
  simp only [basis, cutIsometry, LinearIsometryEquiv.trans_apply,
    LinearIsometryEquiv.apply_symm_apply, OrthonormalBasis.tensorProduct_repr_tmul_apply]
  change (∏ i, f i ((assignmentSplit S).symm (x, y) i)) =
    (∏ i : {i // i ∉ S}, f i (y i)) * ∏ i : {i // i ∈ S}, f i (x i)
  have hl (i : {i // i ∈ S}) : (assignmentSplit S).symm (x, y) i = x i := by
    simp [assignmentSplit, i.property]
  have hr (i : {i // i ∉ S}) : (assignmentSplit S).symm (x, y) i = y i := by
    simp [assignmentSplit, i.property]
  rw [← Fintype.prod_subtype_mul_prod_subtype (fun i => i ∈ S)]
  simp only [hl, hr, mul_comm]
  rw [Subsingleton.elim (Subtype.fintype (fun i : Fin n => i ∈ S)) (Finset.Subtype.fintype S)]

/-- Local branch overlap, including the empty product when the register is empty. -/
noncomputable def overlap (θ : α → ℝ) : ℝ := ∏ i, Real.cos (θ i)

omit [DecidableEq α] in
theorem overlap_nonneg (θ : α → ℝ) (h : ∀ i, 0 ≤ Real.cos (θ i)) : 0 ≤ overlap θ :=
  Finset.prod_nonneg (fun i _ => h i)

omit [DecidableEq α] in
/-- A nonempty product of factors in [0,r], r≤1, is bounded by r. -/
theorem overlap_le [Nonempty α] (θ : α → ℝ) (r : ℝ)
    (h0 : ∀ i, 0 ≤ Real.cos (θ i)) (hr : ∀ i, Real.cos (θ i) ≤ r) (hr1 : r ≤ 1) :
    overlap θ ≤ r := by
  classical
  let i : α := Classical.choice inferInstance
  calc
    overlap θ ≤ ∏ j ∈ ({i} : Finset α), Real.cos (θ j) :=
      Finset.prod_le_prod_of_subset_of_le_one₀ (Finset.subset_univ _)
        (fun j _ => h0 j) (fun j _ _ => (hr j).trans hr1)
    _ = Real.cos (θ i) := by simp
    _ ≤ r := hr i

omit [DecidableEq α] in
theorem overlap_eq_zero (θ : α → ℝ) (i : α) (h : Real.cos (θ i) = 0) :
    overlap θ = 0 := Finset.prod_eq_zero (Finset.mem_univ i) h

/-- Orthogonality is derived from a vanishing local overlap factor. -/
theorem zero_rotated_orthonormal (θ : α → ℝ) (h : overlap θ = 0) :
    Orthonormal ℂ ![zeroVector α, rotatedProduct θ] := by
  have hab : inner ℂ (zeroVector α) (rotatedProduct θ) = 0 := by
    rw [zero_rotated_inner]
    change (overlap θ : ℂ) = 0
    rw [h]
    norm_num
  have hba : inner ℂ (rotatedProduct θ) (zeroVector α) = 0 := by
    rw [← inner_conj_symm, hab]
    simp
  apply orthonormal_iff_ite.mpr
  intro i j
  fin_cases i <;> fin_cases j <;>
    simp [inner_self_eq_norm_sq_to_K, zeroVector_norm, rotatedProduct_norm, hab, hba]

/-- Equal coherent branch amplitudes in the global computational basis. -/
noncomputable def branchingVector {n : ℕ} (θ : Fin n → ℝ) : Register n :=
  (Real.sqrt 2 : ℂ)⁻¹ • (zeroVector (Fin n) + rotatedProduct θ)

/-- The target identity is computed at every subset, including trivial subsets. -/
theorem cut_branchingVector {n : ℕ} (S : Finset (Fin n)) (θ : Fin n → ℝ) :
    cutIsometry S (branchingVector θ) =
      branchTarget (zeroVector {i // i ∈ S}) (rotatedProduct (fun i : {i // i ∈ S} => θ i))
        ![zeroVector {i // i ∉ S}, rotatedProduct (fun i : {i // i ∉ S} => θ i)] := by
  simp only [branchingVector, map_smul, map_add, zeroVector, cutIsometry_basis,
    rotatedProduct, cut_productVector, branchTarget, Matrix.cons_val_zero, Matrix.cons_val_one]

/-- Swapping the two sides preserves the product fidelity. This lets the
orthogonal system branch sit on the second side whichever subset contains it. -/
theorem branch_fidelity_swap {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    [NormedAddCommGroup F] [InnerProductSpace ℂ F]
    (a b x : E) (c d y : F) :
    GHZFidelityWitness.pureFidelity (branchTarget a b ![c, d]) (x ⊗ₜ[ℂ] y) =
      GHZFidelityWitness.pureFidelity (branchTarget c d ![a, b]) (y ⊗ₜ[ℂ] x) := by
  unfold GHZFidelityWitness.pureFidelity
  congr 2
  simp only [branchTarget, Matrix.cons_val_zero, Matrix.cons_val_one,
    inner_smul_left, inner_add_left, TensorProduct.inner_tmul]
  ring

/-- Fidelity transport uses the actual global cut isometry. -/
theorem branching_product_fidelity {n : ℕ} (S : Finset (Fin n)) (θ : Fin n → ℝ)
    (x : LeftSpace S) (y : RightSpace S) :
    GHZFidelityWitness.pureFidelity (branchingVector θ) (cutProduct S x y) =
      GHZFidelityWitness.pureFidelity
        (branchTarget (zeroVector {i // i ∈ S}) (rotatedProduct (fun i : {i // i ∈ S} => θ i))
          ![zeroVector {i // i ∉ S}, rotatedProduct (fun i : {i // i ∉ S} => θ i)]) (x ⊗ₜ[ℂ] y) := by
  unfold GHZFidelityWitness.pureFidelity
  rw [← (cutIsometry S).inner_map_map, cut_branchingVector]
  simp only [cutProduct, LinearIsometryEquiv.apply_symm_apply]

/-- A common upper bound across all physical cuts. One actual local factor
has zero overlap (the system branch); every other factor lies in [0,r], r<1.
No target decomposition or fidelity inequality is assumed. -/
theorem all_cut_product_fidelity_le {n : ℕ} (θ : Fin n → ℝ) (system : Fin n) (r : ℝ)
    (hsystem : Real.cos (θ system) = 0)
    (h0 : ∀ i, 0 ≤ Real.cos (θ i)) (hr : ∀ i, Real.cos (θ i) ≤ r) (hr1 : r < 1)
    (S : NontrivialCut n) (x : LeftSpace S.val) (y : RightSpace S.val)
    (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    GHZFidelityWitness.pureFidelity (branchingVector θ) (cutProduct S.val x y) ≤ (1 + r) / 2 := by
  obtain ⟨i, hi⟩ := S.property.1
  obtain ⟨j, hj⟩ := S.property.2
  haveI : Nonempty {i // i ∈ S.val} := ⟨⟨i, hi⟩⟩
  haveI : Nonempty {i // i ∉ S.val} := ⟨⟨j, hj⟩⟩
  have hl := overlap_le (fun i : {i // i ∈ S.val} => θ i) r
    (fun i => h0 i) (fun i => hr i) hr1.le
  have hr' := overlap_le (fun i : {i // i ∉ S.val} => θ i) r
    (fun i => h0 i) (fun i => hr i) hr1.le
  rw [branching_product_fidelity]
  by_cases hs : system ∈ S.val
  · rw [branch_fidelity_swap]
    have horth := zero_rotated_orthonormal (fun i : {i // i ∈ S.val} => θ i)
      (overlap_eq_zero _ ⟨system, hs⟩ hsystem)
    exact (product_fidelity_le
      (zeroVector {i // i ∉ S.val}) (rotatedProduct (fun i : {i // i ∉ S.val} => θ i)) _
      (overlap (fun i : {i // i ∉ S.val} => θ i)) zeroVector_norm (rotatedProduct_norm _)
      (zero_rotated_inner (fun i : {i // i ∉ S.val} => θ i)) horth
      (overlap_nonneg _ (fun i => h0 i)) (lt_of_le_of_lt hr' hr1)
      y x hy hx).trans (by linarith)
  · have horth := zero_rotated_orthonormal (fun i : {i // i ∉ S.val} => θ i)
      (overlap_eq_zero _ ⟨system, hs⟩ hsystem)
    exact (product_fidelity_le
      (zeroVector {i // i ∈ S.val}) (rotatedProduct (fun i : {i // i ∈ S.val} => θ i)) _
      (overlap (fun i : {i // i ∈ S.val} => θ i)) zeroVector_norm (rotatedProduct_norm _)
      (zero_rotated_inner (fun i : {i // i ∈ S.val} => θ i)) horth
      (overlap_nonneg _ (fun i => h0 i)) (lt_of_le_of_lt hl hr1)
      x y hx hy).trans (by linarith)

/-- Finite biseparable mixtures may use a different actual physical cut for
each component; the common ceiling follows by convexity. -/
theorem all_cut_mixture_fidelity_le {n : ℕ} {J : Type*} [Fintype J]
    (θ : Fin n → ℝ) (system : Fin n) (r : ℝ)
    (hsystem : Real.cos (θ system) = 0)
    (h0 : ∀ i, 0 ≤ Real.cos (θ i)) (hr : ∀ i, Real.cos (θ i) ≤ r) (hr1 : r < 1)
    (cuts : J → NontrivialCut n) (weight : J → ℝ)
    (x : ∀ j, LeftSpace (cuts j).val) (y : ∀ j, RightSpace (cuts j).val)
    (hw : ∀ j, 0 ≤ weight j) (hsum : ∑ j, weight j = 1)
    (hx : ∀ j, ‖x j‖ = 1) (hy : ∀ j, ‖y j‖ = 1) :
    GHZFidelityWitness.ensembleFidelity (branchingVector θ) weight
      (fun j => cutProduct (cuts j).val (x j) (y j)) ≤ (1 + r) / 2 := by
  calc
    _ ≤ ∑ j, weight j * ((1 + r) / 2) := Finset.sum_le_sum (fun j _ =>
      mul_le_mul_of_nonneg_left (all_cut_product_fidelity_le θ system r hsystem h0 hr hr1
        (cuts j) (x j) (y j) (hx j) (hy j)) (hw j))
    _ = _ := by rw [← Finset.sum_mul, hsum, one_mul]

#check cut_productVector
#check all_cut_mixture_fidelity_le
assert_pure_kernel productVector_inner
assert_pure_kernel productVector_norm
assert_pure_kernel rotatedProduct_norm
assert_pure_kernel zero_rotated_inner
assert_pure_kernel cut_productVector
assert_pure_kernel overlap_le
assert_pure_kernel zero_rotated_orthonormal
assert_pure_kernel cut_branchingVector
assert_pure_kernel branch_fidelity_swap
assert_pure_kernel all_cut_product_fidelity_le
assert_pure_kernel all_cut_mixture_fidelity_le

end PhysProof.BranchingStateCuts
