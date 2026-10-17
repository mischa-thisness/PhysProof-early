/- @dashboard
id: branching_state_fidelity
label: Nonorthogonal branches — sharp fidelity ceiling
domain: quantum_info
phase: 2
difficulty: hard
blocks: qd_branching_b_bridge
blockedBy: ghz_fidelity_witness, ghz_bipartition_map
witness_level: declared
desc: Constructs a Schmidt representation for balanced branches with a real local overlap and derives the resulting product-fidelity ceiling with an attaining product.
relevance: Nonorthogonal branches require their own target-dependent fidelity witness; the balanced GHZ half threshold does not transfer unchanged.
ref: Bourennane et al., Phys. Rev. Lett. 92, 087902 (2004), Appendix; Chen et al., Science Bulletin 64, 580–585 (2019), Eq.1
url: https://doi.org/10.1103/PhysRevLett.92.087902
-/

/- PLAIN
A balanced superposition can have nonorthogonal local branches. Taking
normalized sums and differences constructs its Schmidt representation.
If the overlap is a real number r between zero and one, the squared
Schmidt weights are (1+r)/2 and (1-r)/2. The first bounds all normalized
product fidelities and is attained by an explicit product. Finite convex
mixtures at the same cut obey the same ceiling.
confidence: 100
breaks: The opposite branches must be orthogonal and normalized. Overlap
one makes the difference normalization singular and gives a product target.
Theorems concern these modeled vectors, not a fitted experimental state.
-/

import PhysProof.Physics.Quantum.GHZBipartitionMap

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

open scoped BigOperators TensorProduct

namespace PhysProof.BranchingStateFidelity

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
  [NormedAddCommGroup F] [InnerProductSpace ℂ F]

/-- Normalized sum and difference, for unit branches with real overlap r.
The domain `0 ≤ r < 1` is supplied to the theorems, not hidden here. -/
noncomputable def schmidtPair (a b : E) (r : ℝ) : Fin 2 → E :=
  ![((Real.sqrt (2 * (1 + r)) : ℂ)⁻¹) • (a + b),
    ((Real.sqrt (2 * (1 - r)) : ℂ)⁻¹) • (a - b)]

noncomputable def coefficients (r : ℝ) : Fin 2 → ℂ :=
  ![(Real.sqrt (2 * (1 + r)) : ℂ) / 2, (Real.sqrt (2 * (1 - r)) : ℂ) / 2]

/-- Balanced branching vector. Opposite-side orthogonality normalizes it
regardless of the overlap of the first two branches. -/
noncomputable def branchTarget (a b : E) (v : Fin 2 → F) : E ⊗[ℂ] F :=
  (Real.sqrt 2 : ℂ)⁻¹ • (a ⊗ₜ[ℂ] v 0 + b ⊗ₜ[ℂ] v 1)

theorem sqrt_denominator_ne_zero {r : ℝ} (hr : 0 ≤ r) (hr1 : r < 1) :
    (Real.sqrt (2 * (1 + r)) : ℂ) ≠ 0 ∧ (Real.sqrt (2 * (1 - r)) : ℂ) ≠ 0 := by
  constructor <;> exact_mod_cast (ne_of_gt (Real.sqrt_pos.2 (by linarith)))

/-- Explicit orthogonalization of nonorthogonal unit branches. -/
theorem schmidtPair_orthonormal (a b : E) (r : ℝ) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (hab : inner ℂ a b = (r : ℂ)) (hr : 0 ≤ r) (hr1 : r < 1) :
    Orthonormal ℂ (schmidtPair a b r) := by
  have haa : inner ℂ a a = 1 := by simp [inner_self_eq_norm_sq_to_K, ha]
  have hbb : inner ℂ b b = 1 := by simp [inner_self_eq_norm_sq_to_K, hb]
  have hba : inner ℂ b a = (r : ℂ) := by
    rw [← inner_conj_symm, hab]
    simp
  obtain ⟨hp, hm⟩ := sqrt_denominator_ne_zero hr hr1
  have hps : (Real.sqrt (2 * (1 + r)) : ℂ) ^ 2 = (2 * (1 + r) : ℂ) := by
    exact_mod_cast Real.sq_sqrt (show 0 ≤ 2 * (1 + r) by linarith)
  have hms : (Real.sqrt (2 * (1 - r)) : ℂ) ^ 2 = (2 * (1 - r) : ℂ) := by
    exact_mod_cast Real.sq_sqrt (show 0 ≤ 2 * (1 - r) by linarith)
  apply orthonormal_iff_ite.mpr
  intro i j
  fin_cases i <;> fin_cases j
  all_goals simp only [schmidtPair, Matrix.cons_val_zero', Matrix.cons_val_succ',
      inner_smul_left,
      inner_smul_right, inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
      haa, hbb, hab, hba, map_inv₀, Complex.conj_ofReal]
  all_goals norm_num only [ite_true, ite_false, Fin.isValue, Fin.reduceEq, Fin.mk.injEq, Nat.zero_ne_one, Nat.one_ne_zero]
  all_goals field_simp [hp, hm]
  all_goals first | solve | ring | solve | linear_combination -hps | solve | linear_combination -hms

/-- The opposite branch pair is already orthonormal, so r=0 gives its
normalized Hadamard sum/difference basis. -/
theorem oppositePair_orthonormal (v : Fin 2 → F) (hv : Orthonormal ℂ v) :
    Orthonormal ℂ (schmidtPair (v 0) (v 1) 0) := by
  apply schmidtPair_orthonormal _ _ _ (hv.norm_eq_one 0) (hv.norm_eq_one 1)
  · simpa using orthonormal_iff_ite.mp hv (0 : Fin 2) 1
  · norm_num
  · norm_num

/-- The two squared Schmidt coefficients are (1+r)/2 and (1-r)/2. -/
theorem coefficient_squares (r : ℝ) (hr : 0 ≤ r) (hr1 : r < 1) :
    ‖coefficients r 0‖ ^ 2 = (1 + r) / 2 ∧
      ‖coefficients r 1‖ ^ 2 = (1 - r) / 2 := by
  constructor
  · simp only [coefficients, Matrix.cons_val_zero, norm_div, div_pow]
    rw [GHZFidelityWitness.norm_real_sqrt_sq (by linarith)]
    norm_num
    ring
  · simp only [coefficients, Matrix.cons_val_one, Matrix.cons_val_zero, norm_div, div_pow]
    rw [GHZFidelityWitness.norm_real_sqrt_sq (by linarith)]
    norm_num
    ring

/-- A constructed Schmidt expansion: no target identity is assumed. -/
theorem branchTarget_schmidt (a b : E) (v : Fin 2 → F) (r : ℝ)
    (hr : 0 ≤ r) (hr1 : r < 1) :
    branchTarget a b v = GHZFidelityWitness.schmidtState (coefficients r)
      (schmidtPair a b r) (schmidtPair (v 0) (v 1) 0) := by
  obtain ⟨hp, hm⟩ := sqrt_denominator_ne_zero hr hr1
  simp only [branchTarget, GHZFidelityWitness.schmidtState, Fin.sum_univ_two,
    coefficients, schmidtPair, Matrix.cons_val_zero, Matrix.cons_val_one,
    sub_zero, add_zero, mul_one,
    TensorProduct.smul_tmul, TensorProduct.tmul_smul, smul_smul]
  simp only [TensorProduct.add_tmul, TensorProduct.sub_tmul,
    TensorProduct.tmul_add, TensorProduct.tmul_sub, smul_add, smul_sub]
  match_scalars <;> field_simp [hp, hm] <;> ring

/-- The constructed branching target has unit norm. -/
theorem branchTarget_norm (a b : E) (v : Fin 2 → F) (r : ℝ)
    (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℂ a b = (r : ℂ))
    (hv : Orthonormal ℂ v) (hr : 0 ≤ r) (hr1 : r < 1) :
    ‖branchTarget a b v‖ = 1 := by
  have hn : ‖branchTarget a b v‖ ^ 2 = 1 := by
    rw [branchTarget_schmidt a b v r hr hr1,
      GHZFidelityWitness.schmidt_norm_sq _ _ _
        (schmidtPair_orthonormal a b r ha hb hab hr hr1) (oppositePair_orthonormal v hv),
      Fin.sum_univ_two, (coefficient_squares r hr hr1).1, (coefficient_squares r hr hr1).2]
    ring
  nlinarith [norm_nonneg (branchTarget a b v)]

/-- A target-dependent sharp ceiling, derived from the branch overlap. -/
theorem product_fidelity_le (a b : E) (v : Fin 2 → F) (r : ℝ)
    (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℂ a b = (r : ℂ))
    (hv : Orthonormal ℂ v) (hr : 0 ≤ r) (hr1 : r < 1)
    (x : E) (y : F) (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) :
    GHZFidelityWitness.pureFidelity (branchTarget a b v) (x ⊗ₜ[ℂ] y) ≤ (1 + r) / 2 := by
  rw [branchTarget_schmidt a b v r hr hr1]
  apply GHZFidelityWitness.schmidt_product_fidelity_le _ _ _
    (schmidtPair_orthonormal a b r ha hb hab hr hr1) (oppositePair_orthonormal v hv)
    x y hx hy _ (by linarith)
  intro i
  fin_cases i
  · exact le_of_eq (coefficient_squares r hr hr1).1
  · change ‖coefficients r 1‖ ^ 2 ≤ _
    rw [(coefficient_squares r hr hr1).2]
    linarith

/-- The upper coefficient is attained by the normalized sum on both sides. -/
theorem attaining_product (a b : E) (v : Fin 2 → F) (r : ℝ)
    (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℂ a b = (r : ℂ))
    (hv : Orthonormal ℂ v) (hr : 0 ≤ r) (hr1 : r < 1) :
    ‖schmidtPair a b r 0‖ = 1 ∧ ‖schmidtPair (v 0) (v 1) 0 0‖ = 1 ∧
    GHZFidelityWitness.pureFidelity (branchTarget a b v)
      (schmidtPair a b r 0 ⊗ₜ[ℂ] schmidtPair (v 0) (v 1) 0 0) = (1 + r) / 2 := by
  have hu := schmidtPair_orthonormal a b r ha hb hab hr hr1
  have hw := oppositePair_orthonormal v hv
  refine ⟨hu.norm_eq_one 0, hw.norm_eq_one 0, ?_⟩
  rw [branchTarget_schmidt a b v r hr hr1,
    GHZFidelityWitness.schmidt_basis_fidelity _ _ _ hu hw, (coefficient_squares r hr hr1).1]

/-- The crossed Schmidt product is orthogonal to the target and has zero fidelity. -/
theorem cross_product_fidelity_zero (a b : E) (v : Fin 2 → F) (r : ℝ)
    (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℂ a b = (r : ℂ))
    (hv : Orthonormal ℂ v) (hr : 0 ≤ r) (hr1 : r < 1) :
    GHZFidelityWitness.pureFidelity (branchTarget a b v)
      (schmidtPair a b r 0 ⊗ₜ[ℂ] schmidtPair (v 0) (v 1) 0 1) = 0 := by
  rw [branchTarget_schmidt a b v r hr hr1]
  unfold GHZFidelityWitness.pureFidelity
  rw [GHZFidelityWitness.schmidt_product_inner]
  simp [orthonormal_iff_ite.mp (schmidtPair_orthonormal a b r ha hb hab hr hr1),
    orthonormal_iff_ite.mp (oppositePair_orthonormal v hv)]

/-- Any finite convex mixture of products at this cut obeys the same bound.
This theorem by itself does not range over other physical bipartitions. -/
theorem product_mixture_fidelity_le {J : Type*} [Fintype J]
    (a b : E) (v : Fin 2 → F) (r : ℝ)
    (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℂ a b = (r : ℂ))
    (hv : Orthonormal ℂ v) (hr : 0 ≤ r) (hr1 : r < 1)
    (weight : J → ℝ) (x : J → E) (y : J → F)
    (hw : ∀ j, 0 ≤ weight j) (hsum : ∑ j, weight j = 1)
    (hx : ∀ j, ‖x j‖ = 1) (hy : ∀ j, ‖y j‖ = 1) :
    GHZFidelityWitness.ensembleFidelity (branchTarget a b v) weight
      (fun j => x j ⊗ₜ[ℂ] y j) ≤ (1 + r) / 2 := by
  calc
    _ ≤ ∑ j, weight j * ((1 + r) / 2) := Finset.sum_le_sum (fun j _ =>
      mul_le_mul_of_nonneg_left (product_fidelity_le a b v r ha hb hab hv hr hr1
        (x j) (y j) (hx j) (hy j)) (hw j))
    _ = _ := by rw [← Finset.sum_mul, hsum, one_mul]

/-- A real plane rotation in an orthonormal two-vector family. -/
noncomputable def rotated (v : Fin 2 → E) (θ : ℝ) : E :=
  (Real.cos θ : ℂ) • v 0 + (Real.sin θ : ℂ) • v 1

theorem rotated_norm (v : Fin 2 → E) (hv : Orthonormal ℂ v) (θ : ℝ) :
    ‖rotated v θ‖ = 1 := by
  have hn : ‖rotated v θ‖ ^ 2 = 1 := by
    have h := GHZFidelityWitness.orthonormal_sum_norm_sq
      ![(Real.cos θ : ℂ), (Real.sin θ : ℂ)] v hv
    simpa only [rotated, Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one,
      Complex.norm_real, Real.norm_eq_abs, sq_abs,
      Real.cos_sq_add_sin_sq] using h
  nlinarith [norm_nonneg (rotated v θ)]

theorem inner_first_rotated (v : Fin 2 → E) (hv : Orthonormal ℂ v) (θ : ℝ) :
    inner ℂ (v 0) (rotated v θ) = (Real.cos θ : ℂ) := by
  simp [rotated, inner_add_right, inner_smul_right, orthonormal_iff_ite.mp hv, hv.norm_eq_one]

/-- Zero overlap recovers the half ceiling, with no assumption of that bound. -/
theorem zero_overlap_control (a : Fin 2 → E) (v : Fin 2 → F)
    (ha : Orthonormal ℂ a) (hv : Orthonormal ℂ v) :
    GHZFidelityWitness.pureFidelity (branchTarget (a 0) (a 1) v)
      (schmidtPair (a 0) (a 1) 0 0 ⊗ₜ[ℂ] schmidtPair (v 0) (v 1) 0 0) = 1 / 2 := by
  have hab : inner ℂ (a 0) (a 1) = (0 : ℝ) := by
    simpa using orthonormal_iff_ite.mp ha (0 : Fin 2) 1
  simpa using (attaining_product (a 0) (a 1) v 0 (ha.norm_eq_one 0)
    (ha.norm_eq_one 1) hab hv (by norm_num) (by norm_num)).2.2

/-- At overlap one the difference vector vanishes and the target is itself
an inhabited normalized product. This boundary is excluded from orthogonalization. -/
theorem identical_branch_control (a : E) (ha : ‖a‖ = 1)
    (v : Fin 2 → F) (hv : Orthonormal ℂ v) :
    let y := schmidtPair (v 0) (v 1) 0 0
    ‖y‖ = 1 ∧ branchTarget a a v = a ⊗ₜ[ℂ] y ∧
      GHZFidelityWitness.pureFidelity (branchTarget a a v) (a ⊗ₜ[ℂ] y) = 1 := by
  dsimp only
  have hy := (oppositePair_orthonormal v hv).norm_eq_one 0
  have heq : branchTarget a a v = a ⊗ₜ[ℂ] schmidtPair (v 0) (v 1) 0 0 := by
    simp only [branchTarget, schmidtPair, Matrix.cons_val_zero, add_zero, mul_one,
      TensorProduct.tmul_smul, TensorProduct.tmul_add, smul_add]
  refine ⟨hy, heq, ?_⟩
  rw [heq]
  simp [GHZFidelityWitness.pureFidelity, inner_self_eq_norm_sq_to_K,
    TensorProduct.norm_tmul, ha, hy]

/-- A concrete rotated qubit has overlap one-half and product fidelity three-quarters. -/
example :
    let e := EuclideanSpace.basisFun (Fin 2) ℂ
    GHZFidelityWitness.pureFidelity (branchTarget (e 0) (rotated e (Real.pi / 3)) e)
      (schmidtPair (e 0) (rotated e (Real.pi / 3)) (1 / 2) 0 ⊗ₜ[ℂ]
        schmidtPair (e 0) (e 1) 0 0) = 3 / 4 := by
  dsimp only
  have he := (EuclideanSpace.basisFun (Fin 2) ℂ).orthonormal
  have h := attaining_product _ _ _ (1 / 2) (he.norm_eq_one 0)
    (rotated_norm _ he (Real.pi / 3))
    (by rw [inner_first_rotated _ he, Real.cos_pi_div_three]) he
    (by norm_num) (by norm_num)
  norm_num at h
  simpa only [EuclideanSpace.basisFun_apply] using h.2.2

#check branchTarget_schmidt
#check product_fidelity_le
#check attaining_product
assert_pure_kernel schmidtPair_orthonormal
assert_pure_kernel oppositePair_orthonormal
assert_pure_kernel coefficient_squares
assert_pure_kernel branchTarget_schmidt
assert_pure_kernel branchTarget_norm
assert_pure_kernel product_fidelity_le
assert_pure_kernel attaining_product
assert_pure_kernel cross_product_fidelity_zero
assert_pure_kernel product_mixture_fidelity_le
assert_pure_kernel rotated_norm
assert_pure_kernel inner_first_rotated
assert_pure_kernel zero_overlap_control
assert_pure_kernel identical_branch_control

end PhysProof.BranchingStateFidelity
