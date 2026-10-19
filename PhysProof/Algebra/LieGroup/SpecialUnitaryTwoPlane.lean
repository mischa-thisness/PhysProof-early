import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Util.AssertPureKernel

/-!
# Special-unitary transformations on two coordinates

An ordered pair of distinct coordinates embeds SU(2) into SU(n), acting as the
identity on the complementary coordinates. These embeddings are conjugate by
unitary permutation matrices. A nonscalar diagonal element in a normal subgroup
produces a noncentral element in the inverse image of one such SU(2).
-/

noncomputable section
open Matrix Set

namespace PhysProof.SpecialUnitaryTwoPlane

attribute [local instance] Classical.propDecidable

variable {n : ℕ}

/-- Coordinates complementary to an embedded ordered pair. -/
abbrev Complement (e : Fin 2 ↪ Fin n) := {i : Fin n // i ∉ range e}

/-- Put the chosen pair first, followed by all complementary coordinates. -/
def indexEquiv (e : Fin 2 ↪ Fin n) : Fin 2 ⊕ Complement e ≃ Fin n :=
  (e.toEquivRange.sumCongr (Equiv.refl _)).trans (Equiv.sumCompl (range e))

@[simp] theorem indexEquiv_inl (e : Fin 2 ↪ Fin n) (i : Fin 2) :
    indexEquiv e (Sum.inl i) = e i := rfl

@[simp] theorem indexEquiv_inr (e : Fin 2 ↪ Fin n) (i : Complement e) :
    indexEquiv e (Sum.inr i) = i := rfl

@[simp] theorem indexEquiv_symm_image (e : Fin 2 ↪ Fin n) (i : Fin 2) :
    (indexEquiv e).symm (e i) = Sum.inl i :=
  (indexEquiv e).symm_apply_apply (Sum.inl i)

@[simp] theorem indexEquiv_symm_complement (e : Fin 2 ↪ Fin n) (i : Complement e) :
    (indexEquiv e).symm i = Sum.inr i :=
  (indexEquiv e).symm_apply_apply (Sum.inr i)

/-- Extend a two-by-two matrix by the identity on complementary coordinates. -/
def liftMatrix (e : Fin 2 ↪ Fin n) (A : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix (Fin n) (Fin n) ℂ :=
  reindex (indexEquiv e) (indexEquiv e) (fromBlocks A 0 0 1)

@[simp] theorem liftMatrix_apply_image (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) (i j : Fin 2) :
    liftMatrix e A (e i) (e j) = A i j := by
  simp [liftMatrix, reindex_apply, submatrix_apply]

@[simp] theorem liftMatrix_apply_complement (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) (i j : Complement e) :
    liftMatrix e A i j = if i = j then 1 else 0 := by
  simp [liftMatrix, reindex_apply, submatrix_apply, Matrix.one_apply]

@[simp] theorem liftMatrix_apply_image_complement (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) (i : Fin 2) (j : Complement e) :
    liftMatrix e A (e i) j = 0 := by
  simp [liftMatrix, reindex_apply, submatrix_apply]

@[simp] theorem liftMatrix_apply_complement_image (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) (i : Complement e) (j : Fin 2) :
    liftMatrix e A i (e j) = 0 := by
  simp [liftMatrix, reindex_apply, submatrix_apply]

@[simp] theorem liftMatrix_one (e : Fin 2 ↪ Fin n) : liftMatrix e 1 = 1 := by
  simp [liftMatrix, fromBlocks_one, reindex_apply, submatrix_one_equiv]

theorem liftMatrix_mul (e : Fin 2 ↪ Fin n) (A B : Matrix (Fin 2) (Fin 2) ℂ) :
    liftMatrix e (A * B) = liftMatrix e A * liftMatrix e B := by
  change reindexAlgEquiv ℂ ℂ (indexEquiv e) (fromBlocks (A * B) 0 0 1) =
    reindexAlgEquiv ℂ ℂ (indexEquiv e) (fromBlocks A 0 0 1) *
      reindexAlgEquiv ℂ ℂ (indexEquiv e) (fromBlocks B 0 0 1)
  rw [← map_mul]
  congr 1
  simp [fromBlocks_multiply]

@[simp] theorem liftMatrix_conjTranspose (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) :
    (liftMatrix e A).conjTranspose = liftMatrix e A.conjTranspose := by
  simp [liftMatrix, conjTranspose_reindex, fromBlocks_conjTranspose]

@[simp] theorem det_liftMatrix (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) : (liftMatrix e A).det = A.det := by
  simp [liftMatrix, det_reindex_self, det_fromBlocks_zero₂₁]

/-- The copy of SU(2) acting on an ordered pair of coordinates. -/
def embed (e : Fin 2 ↪ Fin n) : SpecialUnitaryGroup 2 →* SpecialUnitaryGroup n where
  toFun A := ⟨liftMatrix e A.val, by
    constructor
    · rw [liftMatrix_conjTranspose, ← liftMatrix_mul, A.property.1, liftMatrix_one]
    · rw [det_liftMatrix, A.property.2]⟩
  map_one' := Subtype.ext (liftMatrix_one e)
  map_mul' A B := Subtype.ext (liftMatrix_mul e A.val B.val)

@[simp] theorem embed_val (e : Fin 2 ↪ Fin n) (A : SpecialUnitaryGroup 2) :
    (embed e A).val = liftMatrix e A.val := rfl

@[simp] theorem embed_apply_of_image (e : Fin 2 ↪ Fin n)
    (A : SpecialUnitaryGroup 2) (i j : Fin 2) :
    (embed e A).val (e i) (e j) = A.val i j := liftMatrix_apply_image e A.val i j

theorem embed_injective (e : Fin 2 ↪ Fin n) : Function.Injective (embed e) := by
  intro A B h
  apply Subtype.ext
  ext i j
  simpa using congrArg (fun M : SpecialUnitaryGroup n => M.val (e i) (e j)) h

/-- An untouched row is the corresponding row of the identity. -/
theorem liftMatrix_apply_of_not_mem_range (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) {i : Fin n} (hi : i ∉ range e) (j : Fin n) :
    liftMatrix e A i j = if i = j then 1 else 0 := by
  let i' : Complement e := ⟨i, hi⟩
  obtain ⟨j, rfl⟩ := (indexEquiv e).surjective j
  cases j with
  | inl j =>
      have hij : i ≠ e j := fun h => hi ⟨j, h.symm⟩
      simpa [i', hij] using liftMatrix_apply_complement_image e A i' j
  | inr j =>
      simpa [i', Subtype.ext_iff] using liftMatrix_apply_complement e A i' j

/-- An untouched column is the corresponding column of the identity. -/
theorem liftMatrix_apply_of_not_mem_range_right (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) (i : Fin n) {j : Fin n} (hj : j ∉ range e) :
    liftMatrix e A i j = if i = j then 1 else 0 := by
  let j' : Complement e := ⟨j, hj⟩
  obtain ⟨i, rfl⟩ := (indexEquiv e).surjective i
  cases i with
  | inl i =>
      have hij : e i ≠ j := fun h => hj ⟨i, h⟩
      simpa [j', hij] using liftMatrix_apply_image_complement e A i j'
  | inr i =>
      simpa [j', Subtype.ext_iff] using liftMatrix_apply_complement e A i j'

@[simp] theorem embed_apply_of_not_mem_range (e : Fin 2 ↪ Fin n)
    (A : SpecialUnitaryGroup 2) {i : Fin n} (hi : i ∉ range e) (j : Fin n) :
    (embed e A).val i j = if i = j then 1 else 0 :=
  liftMatrix_apply_of_not_mem_range e A.val hi j

/-- A diagonal two-plane transformation is the diagonal matrix with the same
entries on the pair and ones on every remaining coordinate. -/
theorem liftMatrix_diagonal (e : Fin 2 ↪ Fin n) (a : Fin 2 → ℂ) (f : Fin n → ℂ)
    (ha : ∀ i, f (e i) = a i) (hf : ∀ i, i ∉ range e → f i = 1) :
    liftMatrix e (Matrix.diagonal a) = Matrix.diagonal f := by
  ext i j
  by_cases hi : i ∈ range e
  · obtain ⟨i, rfl⟩ := hi
    by_cases hj : j ∈ range e
    · obtain ⟨j, rfl⟩ := hj
      simp [Matrix.diagonal_apply, e.injective.eq_iff, ha]
    · rw [liftMatrix_apply_of_not_mem_range_right e _ _ hj]
      have hij : e i ≠ j := fun h => hj ⟨i, h⟩
      simp [Matrix.diagonal_apply, hij]
  · rw [liftMatrix_apply_of_not_mem_range e _ hi]
    simp [Matrix.diagonal_apply, hf i hi]

theorem embed_diagonal (e : Fin 2 ↪ Fin n) (A : SpecialUnitaryGroup 2)
    (a : Fin 2 → ℂ) (f : Fin n → ℂ) (hA : A.val = Matrix.diagonal a)
    (ha : ∀ i, f (e i) = a i) (hf : ∀ i, i ∉ range e → f i = 1) :
    (embed e A).val = Matrix.diagonal f := by
  rw [embed_val, hA]
  exact liftMatrix_diagonal e a f ha hf

/-- Extending the same two-plane matrix along two ordered coordinate embeddings
is equivariant under a permutation carrying the first pair to the second. -/
theorem liftMatrix_permutation (e e' : Fin 2 ↪ Fin n) (σ : Equiv.Perm (Fin n))
    (hσ : ∀ i, σ (e i) = e' i) (A : Matrix (Fin 2) (Fin 2) ℂ) :
    liftMatrix e' A = (liftMatrix e A).submatrix σ.symm σ.symm := by
  have hs (i : Fin 2) : σ.symm (e' i) = e i := by rw [← hσ i]; simp
  have hc {i : Fin n} (hi : i ∉ range e') : σ.symm i ∉ range e := by
    rintro ⟨j, hj⟩
    apply hi
    refine ⟨j, ?_⟩
    rw [← hσ j, hj, σ.apply_symm_apply]
  ext i j
  change liftMatrix e' A i j = liftMatrix e A (σ.symm i) (σ.symm j)
  by_cases hi : i ∈ range e'
  · obtain ⟨i, rfl⟩ := hi
    by_cases hj : j ∈ range e'
    · obtain ⟨j, rfl⟩ := hj
      simp [hs]
    · rw [liftMatrix_apply_of_not_mem_range_right e' A _ hj,
        liftMatrix_apply_of_not_mem_range_right e A _ (hc hj)]
      simp
  · rw [liftMatrix_apply_of_not_mem_range e' A hi,
      liftMatrix_apply_of_not_mem_range e A (hc hi)]
    simp

/-- Any two ordered coordinate copies of SU(2) are conjugate by a unitary
permutation matrix; its determinant need not be one. -/
theorem exists_unitary_conjugating_embed (e e' : Fin 2 ↪ Fin n) :
    ∃ V : Matrix.unitaryGroup (Fin n) ℂ, ∀ A : SpecialUnitaryGroup 2,
      (embed e' A).val = V.val * (embed e A).val * star V.val := by
  obtain ⟨σ, hσ⟩ := Equiv.Perm.exists_extending_pair e e' e.injective e'.injective
  have hu : (σ⁻¹).permMatrix ℂ ∈ Matrix.unitaryGroup (Fin n) ℂ := by
    rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose,
      Matrix.conjTranspose_permMatrix, ← Matrix.permMatrix_mul]
    simp
  refine ⟨⟨_, hu⟩, fun A => ?_⟩
  change liftMatrix e' A.val =
    (σ⁻¹).permMatrix ℂ * liftMatrix e A.val * star ((σ⁻¹).permMatrix ℂ)
  rw [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_permMatrix]
  simp only [Equiv.Perm.permMatrix, PEquiv.toMatrix_toPEquiv_mul,
    PEquiv.mul_toMatrix_toPEquiv, submatrix_submatrix]
  exact liftMatrix_permutation e e' σ hσ A.val

#check embed
assert_pure_kernel embed
assert_pure_kernel embed_injective
assert_pure_kernel embed_diagonal
assert_pure_kernel exists_unitary_conjugating_embed

end PhysProof.SpecialUnitaryTwoPlane

end
