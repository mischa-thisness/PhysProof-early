import PhysProof.Algebra.LieGroup.SpecialOrthogonalCentralizer
import PhysProof.Algebra.LieGroup.SpecialOrthogonalCenter
import PhysProof.Algebra.LieGroup.SpecialOrthogonalSubspace
import PhysProof.Util.AssertPureKernel

/-!
# Centralizers of rotations on an orthogonal complement

The coordinate block centralizer is transported through an adapted basis.
Its scalar block supplies genuine real eigenvectors of an ambient isometry;
no invariant subspace is assumed before the block theorem proves it.
-/

noncomputable section

namespace PhysProof.SpecialOrthogonalStabilizer

open Module Matrix SpecialOrthogonalReflections SpecialOrthogonalSubspace

section Coordinates

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E]

/-- An orthonormal basis adapted to a subspace and its orthogonal complement. -/
def adaptedBasis (U : Submodule ℝ E) :
    OrthonormalBasis (Fin (finrank ℝ U) ⊕ Fin (finrank ℝ Uᗮ)) ℝ E :=
  ((stdOrthonormalBasis ℝ U).prod (stdOrthonormalBasis ℝ Uᗮ)).map
    U.orthogonalDecomposition.symm

@[simp] theorem adaptedBasis_inl (U : Submodule ℝ E) (i : Fin (finrank ℝ U)) :
    adaptedBasis U (Sum.inl i) = (stdOrthonormalBasis ℝ U i : E) := by
  simp [adaptedBasis, OrthonormalBasis.prod_apply]

@[simp] theorem adaptedBasis_inr (U : Submodule ℝ E) (i : Fin (finrank ℝ Uᗮ)) :
    adaptedBasis U (Sum.inr i) = (stdOrthonormalBasis ℝ Uᗮ i : E) := by
  simp [adaptedBasis, OrthonormalBasis.prod_apply]

omit [FiniteDimensional ℝ E] in
/-- A scalar second block acts by that scalar on each second-summand basis vector. -/
theorem apply_basis_inr_of_matrix_block {a b : ℕ}
    (v : Basis (Fin a ⊕ Fin b) ℝ E) (A : E →ₗ[ℝ] E)
    (C : Matrix (Fin a) (Fin a) ℝ) (μ : ℝ)
    (hA : LinearMap.toMatrix v v A = Matrix.fromBlocks C 0 0 (μ • 1))
    (j : Fin b) : A (v (Sum.inr j)) = μ • v (Sum.inr j) := by
  classical
  apply v.repr.injective
  ext i
  have h := congrFun (congrFun hA i) (Sum.inr j)
  rw [LinearMap.toMatrix_apply] at h
  cases i <;>
    simpa [Matrix.smul_apply, Matrix.one_apply, Finsupp.single_apply, eq_comm] using h

/-- The block conclusion itself proves scalar action on the whole complement. -/
theorem scalar_on_orthogonal_of_matrix_block (U : Submodule ℝ E)
    (A : E →ₗ[ℝ] E) (C : Matrix (Fin (finrank ℝ U)) (Fin (finrank ℝ U)) ℝ)
    (μ : ℝ)
    (hA : LinearMap.toMatrix (adaptedBasis U).toBasis (adaptedBasis U).toBasis A =
      Matrix.fromBlocks C 0 0 (μ • 1)) :
    ∀ x ∈ Uᗮ, A x = μ • x := by
  have hlin : A.comp Uᗮ.subtype = μ • Uᗮ.subtype := by
    apply (stdOrthonormalBasis ℝ Uᗮ).toBasis.ext
    intro j
    simpa using apply_basis_inr_of_matrix_block (adaptedBasis U).toBasis A C μ hA j
  intro x hx
  exact congrArg (fun f : Uᗮ →ₗ[ℝ] E => f ⟨x, hx⟩) hlin

/-- Rotations of the orthogonal complement have their expected block matrix. -/
theorem toMatrix_extend_orthogonal (U : Submodule ℝ E) (f : Uᗮ ≃ₗᵢ[ℝ] Uᗮ) :
    LinearMap.toMatrix (adaptedBasis U).toBasis (adaptedBasis U).toBasis
        (extend Uᗮ f).toLinearMap =
      Matrix.fromBlocks 1 0 0
        (LinearMap.toMatrix (stdOrthonormalBasis ℝ Uᗮ).toBasis
          (stdOrthonormalBasis ℝ Uᗮ).toBasis f.toLinearMap) := by
  classical
  have hleft (j : Fin (finrank ℝ U)) :
      extend Uᗮ f (stdOrthonormalBasis ℝ U j : E) =
        (stdOrthonormalBasis ℝ U j : E) := by
    apply extend_apply_orthogonal
    rw [Submodule.orthogonal_orthogonal]
    exact (stdOrthonormalBasis ℝ U j).property
  have hright (j : Fin (finrank ℝ Uᗮ)) :
      extend Uᗮ f (stdOrthonormalBasis ℝ Uᗮ j : E) =
        (f (stdOrthonormalBasis ℝ Uᗮ j) : E) := extend_apply_mem _ _ _
  ext (i | i) (j | j) <;>
    simp only [LinearMap.toMatrix_apply, OrthonormalBasis.coe_toBasis,
      LinearEquiv.coe_coe, adaptedBasis_inl, adaptedBasis_inr,
      LinearIsometryEquiv.coe_toLinearEquiv,
      hleft, hright, OrthonormalBasis.coe_toBasis_repr_apply,
      OrthonormalBasis.repr_apply_apply, adaptedBasis_inl, adaptedBasis_inr,
      Matrix.fromBlocks_apply₁₁, Matrix.fromBlocks_apply₁₂,
      Matrix.fromBlocks_apply₂₁, Matrix.fromBlocks_apply₂₂,
      Matrix.zero_apply, Matrix.one_apply]
  · exact (orthonormal_iff_ite.mp (stdOrthonormalBasis ℝ U).orthonormal) i j
  · exact Submodule.inner_right_of_mem_orthogonal
      (stdOrthonormalBasis ℝ U i).property (f (stdOrthonormalBasis ℝ Uᗮ j)).property
  · exact Submodule.inner_left_of_mem_orthogonal
      (stdOrthonormalBasis ℝ U j).property (stdOrthonormalBasis ℝ Uᗮ i).property
  · rfl

end Coordinates

section ComplementRotations

variable {n k : ℕ} {K : Submodule ℝ (Vec n)}

theorem toMatrix_inBasis (b : OrthonormalBasis (Fin k) ℝ K)
    (e : Vec k ≃ₗᵢ[ℝ] Vec k) :
    LinearMap.toMatrix b.toBasis b.toBasis (inBasis b e).toLinearMap = matrixHom k e := by
  classical
  ext i j
  change LinearMap.toMatrix b.toBasis b.toBasis (inBasis b e).toLinearMap i j =
    LinearMap.toMatrix (EuclideanSpace.basisFun (Fin k) ℝ).toBasis
      (EuclideanSpace.basisFun (Fin k) ℝ).toBasis e.toLinearMap i j
  rw [LinearMap.toMatrix_apply, LinearMap.toMatrix_apply]
  change b.toBasis.repr (b.repr.symm (e (b.repr (b j)))) i =
    (EuclideanSpace.basisFun (Fin k) ℝ).toBasis.repr
      (e ((EuclideanSpace.basisFun (Fin k) ℝ) j)) i
  simp only [OrthonormalBasis.coe_toBasis_repr_apply,
    LinearIsometryEquiv.apply_symm_apply, OrthonormalBasis.repr_self]
  simp only [EuclideanSpace.basisFun_repr, EuclideanSpace.basisFun_apply]

/-- The full special orthogonal action on the complement of U. -/
def complementRotation (U : Submodule ℝ (Vec n))
    (B : SpecialOrthogonalGroup (finrank ℝ Uᗮ)) : Vec n ≃ₗᵢ[ℝ] Vec n :=
  extend Uᗮ (inBasis (stdOrthonormalBasis ℝ Uᗮ) (isometryHom _ B))

theorem complementRotation_det (U : Submodule ℝ (Vec n))
    (B : SpecialOrthogonalGroup (finrank ℝ Uᗮ)) :
    LinearMap.det (complementRotation U B).toLinearMap = 1 := by
  rw [complementRotation, det_extend, det_inBasis, isometryHom_det]

theorem complementRotation_fix (U : Submodule ℝ (Vec n))
    (B : SpecialOrthogonalGroup (finrank ℝ Uᗮ)) :
    ∀ x ∈ U, complementRotation U B x = x := by
  intro x hx
  apply extend_apply_orthogonal
  simpa only [Submodule.orthogonal_orthogonal] using hx

theorem toMatrix_complementRotation (U : Submodule ℝ (Vec n))
    (B : SpecialOrthogonalGroup (finrank ℝ Uᗮ)) :
    LinearMap.toMatrix (adaptedBasis U).toBasis (adaptedBasis U).toBasis
        (complementRotation U B).toLinearMap = Matrix.fromBlocks 1 0 0 B.val := by
  rw [complementRotation, toMatrix_extend_orthogonal, toMatrix_inBasis,
    matrixHom_isometryHom]

/-- Centralizing all special rotations fixing U forces a genuine block decomposition.
Neither invariance of U nor invariance of its complement is assumed. -/
theorem exists_matrix_block_of_commute (U : Submodule ℝ (Vec n))
    (hdim : 3 ≤ finrank ℝ Uᗮ) (A : Vec n ≃ₗᵢ[ℝ] Vec n)
    (hA : ∀ g : Vec n ≃ₗᵢ[ℝ] Vec n, LinearMap.det g.toLinearMap = 1 →
      (∀ x ∈ U, g x = x) → A * g = g * A) :
    ∃ C : Matrix (Fin (finrank ℝ U)) (Fin (finrank ℝ U)) ℝ, ∃ μ : ℝ,
      LinearMap.toMatrix (adaptedBasis U).toBasis (adaptedBasis U).toBasis A.toLinearMap =
        Matrix.fromBlocks C 0 0 (μ • 1) := by
  apply SpecialOrthogonalCentralizer.eq_fromBlocks_of_commute hdim
  intro B
  have h := congrArg (fun g : Vec n ≃ₗᵢ[ℝ] Vec n =>
    LinearMap.toMatrix (adaptedBasis U).toBasis (adaptedBasis U).toBasis g.toLinearMap)
    (hA (complementRotation U B) (complementRotation_det U B) (complementRotation_fix U B))
  change LinearMap.toMatrix (adaptedBasis U).toBasis (adaptedBasis U).toBasis
      (A.toLinearMap ∘ₗ (complementRotation U B).toLinearMap) =
    LinearMap.toMatrix (adaptedBasis U).toBasis (adaptedBasis U).toBasis
      ((complementRotation U B).toLinearMap ∘ₗ A.toLinearMap) at h
  simpa only [LinearMap.toMatrix_comp (adaptedBasis U).toBasis
    (adaptedBasis U).toBasis (adaptedBasis U).toBasis, toMatrix_complementRotation] using h

/-- The scalar complement block of an isometry is necessarily +1 or -1. -/
theorem exists_scalar_on_orthogonal_of_commute (U : Submodule ℝ (Vec n))
    (hdim : 3 ≤ finrank ℝ Uᗮ) (A : Vec n ≃ₗᵢ[ℝ] Vec n)
    (hA : ∀ g : Vec n ≃ₗᵢ[ℝ] Vec n, LinearMap.det g.toLinearMap = 1 →
      (∀ x ∈ U, g x = x) → A * g = g * A) :
    ∃ μ : ℝ, (μ = 1 ∨ μ = -1) ∧ ∀ x ∈ Uᗮ, A x = μ • x := by
  obtain ⟨C, μ, hmatrix⟩ := exists_matrix_block_of_commute U hdim A hA
  have hscalar := scalar_on_orthogonal_of_matrix_block U A.toLinearMap C μ hmatrix
  refine ⟨μ, ?_, hscalar⟩
  let j : Fin (finrank ℝ Uᗮ) := ⟨0, by omega⟩
  let w : Uᗮ := stdOrthonormalBasis ℝ Uᗮ j
  have hw : ‖(w : Vec n)‖ = 1 := (stdOrthonormalBasis ℝ Uᗮ).norm_eq_one j
  have hnorm := congrArg norm (hscalar w w.property)
  change ‖A (w : Vec n)‖ = ‖μ • (w : Vec n)‖ at hnorm
  rw [A.norm_map, norm_smul, Real.norm_eq_abs, hw, mul_one] at hnorm
  by_cases hμ : 0 ≤ μ
  · left
    rw [abs_of_nonneg hμ] at hnorm
    exact hnorm.symm
  · right
    rw [abs_of_neg (lt_of_not_ge hμ)] at hnorm
    linarith

/-- If every rotation fixing v and A⁻¹v commutes with A, the block centralizer
produces a genuine real eigenvector. Dimension at least five leaves a complement
of dimension at least three after the two prescribed vectors are removed. -/
theorem exists_real_eigenvector_of_commutes_fixed_pairs (hn : 5 ≤ n)
    (A : Vec n ≃ₗᵢ[ℝ] Vec n)
    (hA : ∀ (v : Vec n), v ≠ 0 → ∀ g : Vec n ≃ₗᵢ[ℝ] Vec n,
      LinearMap.det g.toLinearMap = 1 → g v = v → g (A.symm v) = A.symm v →
      A * g = g * A) :
    ∃ w : Vec n, w ≠ 0 ∧ ∃ μ : ℝ, (μ = 1 ∨ μ = -1) ∧ A w = μ • w := by
  classical
  let i : Fin n := ⟨0, lt_of_lt_of_le (by decide : 0 < 5) hn⟩
  let v : Vec n := EuclideanSpace.basisFun (Fin n) ℝ i
  have hv : v ≠ 0 := (EuclideanSpace.basisFun (Fin n) ℝ).orthonormal.ne_zero i
  let U : Submodule ℝ (Vec n) := (ℝ ∙ v) ⊔ (ℝ ∙ A.symm v)
  have hvU : v ∈ U := (show (ℝ ∙ v) ≤ U from le_sup_left)
    (Submodule.mem_span_singleton_self v)
  have hAvU : A.symm v ∈ U := (show (ℝ ∙ A.symm v) ≤ U from le_sup_right)
    (Submodule.mem_span_singleton_self _)
  have hUdim : finrank ℝ U ≤ 2 := by
    have h := finrank_span_finset_le_card (R := ℝ) ({v, A.symm v} : Finset (Vec n))
    have he : Submodule.span ℝ (↑({v, A.symm v} : Finset (Vec n)) : Set (Vec n)) = U := by
      simp [U, Submodule.span_insert, Finset.coe_insert, Finset.coe_singleton]
    change finrank ℝ (Submodule.span ℝ (↑({v, A.symm v} : Finset (Vec n)) : Set (Vec n))) ≤ _ at h
    rw [he] at h
    exact h.trans (Finset.card_insert_le _ _ |>.trans (by simp))
  have hsum : finrank ℝ U + finrank ℝ Uᗮ = n := by
    simpa [Vec] using U.finrank_add_finrank_orthogonal
  have hdim : 3 ≤ finrank ℝ Uᗮ := by omega
  obtain ⟨μ, hμ, hscalar⟩ := exists_scalar_on_orthogonal_of_commute U hdim A
    (fun g hg hfix => hA v hv g hg (hfix v hvU) (hfix (A.symm v) hAvU))
  let j : Fin (finrank ℝ Uᗮ) := ⟨0, by omega⟩
  let w : Uᗮ := stdOrthonormalBasis ℝ Uᗮ j
  have hw : (w : Vec n) ≠ 0 := by
    intro hz
    apply (stdOrthonormalBasis ℝ Uᗮ).orthonormal.ne_zero j
    exact Subtype.ext hz
  exact ⟨w, hw, μ, hμ, hscalar w w.property⟩

/-- In even dimension, commuting with every special rotation fixing a vector
and its inverse image forces an orthogonal map of determinant one to be scalar.
The real eigenvector is produced by the preceding two-vector centralizer argument. -/
theorem scalar_of_commutes_fixed_pairs (hn : 6 ≤ n) (heven : Even n)
    (A : Vec n ≃ₗᵢ[ℝ] Vec n) (hdet : LinearMap.det A.toLinearMap = 1)
    (hA : ∀ (v : Vec n), v ≠ 0 → ∀ g : Vec n ≃ₗᵢ[ℝ] Vec n,
      LinearMap.det g.toLinearMap = 1 → g v = v → g (A.symm v) = A.symm v →
      A * g = g * A) :
    ∃ μ : ℝ, A.toLinearMap = μ • LinearMap.id := by
  classical
  obtain ⟨w, hw, μ, hμ, heigen⟩ :=
    exists_real_eigenvector_of_commutes_fixed_pairs (Nat.le_trans (by decide : 5 ≤ 6) hn) A hA
  have hinv : A.symm w = μ • w := by
    apply A.injective
    rw [A.apply_symm_apply, map_smul, heigen, smul_smul]
    rcases hμ with rfl | rfl <;> simp
  let U : Submodule ℝ (Vec n) := ℝ ∙ w
  have hUdim : finrank ℝ U = 1 := finrank_span_singleton hw
  have hsum : finrank ℝ U + finrank ℝ Uᗮ = n := by
    simpa [Vec] using U.finrank_add_finrank_orthogonal
  have hdim : 3 ≤ finrank ℝ Uᗮ := by omega
  have hodd : Odd (finrank ℝ Uᗮ) := by
    rcases heven with ⟨k, hk⟩
    refine ⟨k - 1, ?_⟩
    omega
  obtain ⟨C, ν, hblock⟩ := exists_matrix_block_of_commute U hdim A (by
    intro g hg hfix
    have hwfix : g w = w := hfix w (Submodule.mem_span_singleton_self w)
    apply hA w hw g hg hwfix
    rw [hinv, map_smul, hwfix])
  let b := adaptedBasis U
  have horth : LinearMap.toMatrix b.toBasis b.toBasis A.toLinearMap *
      (LinearMap.toMatrix b.toBasis b.toBasis A.toLinearMap).transpose = 1 := by
    simpa only [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose,
      Matrix.conjTranspose_eq_transpose_of_trivial] using A.toMatrix_mem_unitaryGroup b b
  have hdet' : (LinearMap.toMatrix b.toBasis b.toBasis A.toLinearMap).det = 1 := by
    rw [LinearMap.det_toMatrix, hdet]
  obtain ⟨ρ, hρ⟩ := SpecialOrthogonalCenter.eq_scalar_of_orthogonal_line_block
    hUdim hodd _ C ν hblock horth hdet'
  refine ⟨ρ, (LinearMap.toMatrix b.toBasis b.toBasis).injective ?_⟩
  simpa only [map_smul, LinearMap.toMatrix_id] using hρ

/-- Every nonscalar special orthogonal map in even dimension at least six
fails to commute with a rotation fixing some v and A⁻¹v. Both fixed vectors
are the actual ambient vectors used by the subsequent normal commutator. -/
theorem exists_noncommuting_fixed_pair (hn : 6 ≤ n) (heven : Even n)
    (A : SpecialOrthogonalGroup n)
    (hA : ¬ ∃ μ : ℝ, A.val = μ • (1 : Matrix (Fin n) (Fin n) ℝ)) :
    ∃ v : Vec n, v ≠ 0 ∧ ∃ B : SpecialOrthogonalGroup n,
      isometryHom n B v = v ∧
      isometryHom n B ((isometryHom n A).symm v) = (isometryHom n A).symm v ∧
      A * B ≠ B * A := by
  classical
  by_contra h
  push Not at h
  have hc : ∀ (v : Vec n), v ≠ 0 → ∀ g : Vec n ≃ₗᵢ[ℝ] Vec n,
      LinearMap.det g.toLinearMap = 1 → g v = v →
      g ((isometryHom n A).symm v) = (isometryHom n A).symm v →
      isometryHom n A * g = g * isometryHom n A := by
    intro v hv g hg hgv hgAv
    have hcomm := h v hv (toSpecialOrthogonal g hg)
      (by simpa only [isometryHom_toSpecialOrthogonal] using hgv)
      (by simpa only [isometryHom_toSpecialOrthogonal] using hgAv)
    simpa only [map_mul, isometryHom_toSpecialOrthogonal] using
      congrArg (isometryHom n) hcomm
  obtain ⟨μ, hμ⟩ := scalar_of_commutes_fixed_pairs hn heven (isometryHom n A)
    (isometryHom_det A) hc
  apply hA
  refine ⟨μ, ?_⟩
  rw [← matrixHom_isometryHom A]
  change (Matrix.toEuclideanLin).symm (isometryHom n A).toLinearMap = _
  rw [hμ, map_smul, Matrix.toLpLin_symm_id]

/-- A genuine six-dimensional quarter turn instantiates the witness theorem;
its nonzero off-diagonal entry rules out every scalar matrix. -/
theorem six_dimensional_noncommuting_fixed_pair :
    ∃ (A : SpecialOrthogonalGroup 6) (v : Vec 6),
      v ≠ 0 ∧ ∃ B : SpecialOrthogonalGroup 6,
        isometryHom 6 B v = v ∧
        isometryHom 6 B ((isometryHom 6 A).symm v) = (isometryHom 6 A).symm v ∧
        A * B ≠ B * A := by
  let A := givensRotationSO (0 : Fin 6) 1 (by decide) (Real.pi / 2)
  refine ⟨A, exists_noncommuting_fixed_pair (by decide) (by decide) A ?_⟩
  rintro ⟨μ, hμ⟩
  have h01 := congrArg (fun M : Matrix (Fin 6) (Fin 6) ℝ => M 0 1) hμ
  norm_num [A, givensRotationSO, givensRotation] at h01

end ComplementRotations

assert_pure_kernel apply_basis_inr_of_matrix_block
assert_pure_kernel scalar_on_orthogonal_of_matrix_block
assert_pure_kernel toMatrix_extend_orthogonal
assert_pure_kernel toMatrix_inBasis
assert_pure_kernel exists_matrix_block_of_commute
assert_pure_kernel exists_scalar_on_orthogonal_of_commute
assert_pure_kernel exists_real_eigenvector_of_commutes_fixed_pairs
assert_pure_kernel scalar_of_commutes_fixed_pairs
assert_pure_kernel exists_noncommuting_fixed_pair
assert_pure_kernel six_dimensional_noncommuting_fixed_pair
#print axioms exists_noncommuting_fixed_pair

end PhysProof.SpecialOrthogonalStabilizer
