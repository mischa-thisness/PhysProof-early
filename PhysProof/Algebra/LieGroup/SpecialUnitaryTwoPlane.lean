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
  (e.toEquivRange.sumCongr (Equiv.refl _)).trans (Equiv.Set.sumCompl (range e))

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
  simp [liftMatrix, fromBlocks_conjTranspose]

@[simp] theorem det_liftMatrix (e : Fin 2 ↪ Fin n)
    (A : Matrix (Fin 2) (Fin 2) ℂ) : (liftMatrix e A).det = A.det := by
  simp [liftMatrix]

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
      convert liftMatrix_apply_complement e A i' j using 1 <;> simp [i', Subtype.ext_iff] <;> rfl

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
      convert liftMatrix_apply_complement e A i j' using 1 <;> simp [j', Subtype.ext_iff] <;> rfl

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
      simp [hij]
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

/-- Diagonal conjugation acts only on the chosen two-coordinate block. -/
theorem diagonal_conjugate_lift (e : Fin 2 ↪ Fin n) (f : Fin n → ℂ)
    (hf : ∀ i, f i * star (f i) = 1) (A : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix.diagonal f * liftMatrix e A * (Matrix.diagonal f).conjTranspose =
      liftMatrix e (Matrix.diagonal (fun i => f (e i)) * A *
        (Matrix.diagonal (fun i => f (e i))).conjTranspose) := by
  ext i j
  simp only [Matrix.diagonal_conjTranspose, Matrix.mul_diagonal,
    Matrix.diagonal_mul, Pi.star_apply]
  by_cases hi : i ∈ range e
  · obtain ⟨i, rfl⟩ := hi
    by_cases hj : j ∈ range e
    · obtain ⟨j, rfl⟩ := hj
      simp [Matrix.diagonal_mul, Matrix.mul_diagonal]
    · rw [liftMatrix_apply_of_not_mem_range_right e _ _ hj,
        liftMatrix_apply_of_not_mem_range_right e _ _ hj]
      have hij : e i ≠ j := fun h => hj ⟨i, h⟩
      simp [hij]
  · rw [liftMatrix_apply_of_not_mem_range e _ hi,
      liftMatrix_apply_of_not_mem_range e _ hi]
    split_ifs with hij
    · subst j
      simpa using hf i
    · simp

/-- Unitary conjugation preserves the special-unitary conditions. -/
def unitaryConjugate (V : Matrix.unitaryGroup (Fin 2) ℂ)
    (A : SpecialUnitaryGroup 2) : SpecialUnitaryGroup 2 :=
  ⟨V.val * A.val * star V.val, by
    have hA : A.val ∈ Matrix.unitaryGroup (Fin 2) ℂ := by
      simpa only [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose]
        using A.property.1
    constructor
    · have h := (Matrix.unitaryGroup (Fin 2) ℂ).mul_mem
        ((Matrix.unitaryGroup (Fin 2) ℂ).mul_mem V.property hA) V⁻¹.property
      rw [← Unitary.star_eq_inv V, Unitary.coe_star] at h
      simpa only [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose] using h
    · have hV := congrArg Matrix.det (Matrix.mem_unitaryGroup_iff.mp V.property)
      simpa only [Matrix.det_mul, Matrix.det_one, A.property.2, mul_one] using hV⟩

@[simp] theorem unitaryConjugate_val (V : Matrix.unitaryGroup (Fin 2) ℂ)
    (A : SpecialUnitaryGroup 2) :
    (unitaryConjugate V A).val = V.val * A.val * star V.val := rfl

/-- A rational rotation with both diagonal and off-diagonal entries nonzero. -/
def rotation : SpecialUnitaryGroup 2 :=
  ⟨!![(3/5 : ℂ), -(4/5 : ℂ); (4/5 : ℂ), (3/5 : ℂ)], by
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        norm_num [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply,
          Matrix.one_apply, map_ofNat]
    · norm_num [Matrix.det_fin_two]⟩

/-- A determinant-one diagonal phase that detects nonzero off-diagonal entries. -/
def phase : SpecialUnitaryGroup 2 :=
  ⟨Matrix.diagonal ![Complex.I, -Complex.I], by
    constructor
    · ext i j
      fin_cases i <;> fin_cases j <;>
        simp [Matrix.diagonal_conjTranspose]
    · simp⟩

theorem offDiagonal_eq_zero_of_mem_center (A : SpecialUnitaryGroup 2)
    (hA : A ∈ Subgroup.center (SpecialUnitaryGroup 2)) : A.val 0 1 = 0 := by
  have h := congrArg (fun B : SpecialUnitaryGroup 2 => B.val 0 1)
    (Subgroup.mem_center_iff.mp hA phase)
  change (phase.val * A.val) 0 1 = (A.val * phase.val) 0 1 at h
  simp only [phase, Matrix.diagonal_mul, Matrix.mul_diagonal,
    Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one] at h
  have hh : (2 * Complex.I) * A.val 0 1 = 0 := by linear_combination h
  exact (mul_eq_zero.mp hh).resolve_left (by norm_num)

/-- A normal subgroup containing a diagonal with unequal entries has a
noncentral inverse image in the corresponding coordinate copy of SU(2). -/
theorem noncentral_comap_of_diagonal
    (N : Subgroup (SpecialUnitaryGroup n)) [N.Normal]
    (D : SpecialUnitaryGroup n) (f : Fin n → ℂ)
    (hD : D.val = Matrix.diagonal f) (hmem : D ∈ N)
    (e : Fin 2 ↪ Fin n) (hneq : f (e 0) ≠ f (e 1)) :
    ¬ N.comap (embed e) ≤ Subgroup.center (SpecialUnitaryGroup 2) := by
  have hf (i : Fin n) : f i * star (f i) = 1 := by
    have h := congrArg (fun M : Matrix (Fin n) (Fin n) ℂ => M i i) D.property.1
    simpa [hD, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal] using h
  let L : Matrix.unitaryGroup (Fin 2) ℂ :=
    ⟨Matrix.diagonal (fun i => f (e i)), by
      rw [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose,
        Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
      ext i j
      by_cases hij : i = j
      · subst j
        simp only [Matrix.diagonal_apply_eq, Matrix.one_apply_eq]
        exact hf (e i)
      · simp [hij]⟩
  let C : SpecialUnitaryGroup 2 := unitaryConjugate L rotation * rotation⁻¹
  have hcomm : embed e C = D * embed e rotation * D⁻¹ * (embed e rotation)⁻¹ := by
    apply Subtype.ext
    change liftMatrix e ((L.val * rotation.val * star L.val) *
      rotation.val.conjTranspose) =
      D.val * liftMatrix e rotation.val * D.val.conjTranspose *
        (liftMatrix e rotation.val).conjTranspose
    rw [liftMatrix_mul, liftMatrix_conjTranspose, hD,
      diagonal_conjugate_lift e f hf]
    rfl
  have hCN : C ∈ N.comap (embed e) := by
    change embed e C ∈ N
    rw [hcomm]
    have h := N.mul_mem hmem
      (Subgroup.Normal.conj_mem inferInstance D⁻¹ (N.inv_mem hmem) (embed e rotation))
    simpa only [mul_assoc] using h
  have hentry : C.val 0 1 = (12/25 : ℂ) * (1 - f (e 0) * star (f (e 1))) := by
    change ((Matrix.diagonal (fun i => f (e i)) * rotation.val *
      (Matrix.diagonal (fun i => f (e i))).conjTranspose) *
      rotation.val.conjTranspose) 0 1 = _
    norm_num [rotation, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.conjTranspose_apply, Matrix.diagonal_apply, map_ofNat]
    have hf0 : f (e 0) * (starRingEnd ℂ) (f (e 0)) = 1 := hf (e 0)
    linear_combination (12/25 : ℂ) * hf0
  intro hc
  have hz := offDiagonal_eq_zero_of_mem_center C (hc hCN)
  rw [hentry] at hz
  have hab : f (e 0) * star (f (e 1)) = 1 := by
    have := (mul_eq_zero.mp hz).resolve_left (by norm_num)
    linear_combination -this
  apply hneq
  calc
    f (e 0) = f (e 0) * (star (f (e 1)) * f (e 1)) := by
      rw [mul_comm (star (f (e 1))), hf, mul_one]
    _ = f (e 1) := by rw [← mul_assoc, hab, one_mul]

/-- The rational rotation is a concrete noncentral special-unitary matrix. -/
theorem rotation_not_mem_center : rotation ∉ Subgroup.center (SpecialUnitaryGroup 2) := by
  intro h
  have hz := offDiagonal_eq_zero_of_mem_center rotation h
  norm_num [rotation] at hz

example : (embed (Function.Embedding.refl (Fin 2)) rotation).val 0 1 = -(4/5 : ℂ) := by
  change (embed (Function.Embedding.refl (Fin 2)) rotation).val
    ((Function.Embedding.refl (Fin 2)) 0) ((Function.Embedding.refl (Fin 2)) 1) = _
  rw [embed_apply_of_image]
  rfl

example : (embed (Function.Embedding.embFinTwo (by decide : (0 : Fin 3) ≠ 1))
    rotation).val 2 2 = 1 := by
  rw [embed_apply_of_not_mem_range]
  · simp
  · rintro ⟨i, hi⟩
    fin_cases i
    · change (0 : Fin 3) = 2 at hi
      exact (by decide : (0 : Fin 3) ≠ 2) hi
    · change (1 : Fin 3) = 2 at hi
      exact (by decide : (1 : Fin 3) ≠ 2) hi

example : ¬ (⊤ : Subgroup (SpecialUnitaryGroup 2)).comap
    (embed (Function.Embedding.refl (Fin 2))) ≤
      Subgroup.center (SpecialUnitaryGroup 2) := by
  apply noncentral_comap_of_diagonal ⊤ phase ![Complex.I, -Complex.I]
    rfl (by trivial) (Function.Embedding.refl (Fin 2))
  intro h
  have h' := congrArg Complex.im h
  norm_num at h'

#print axioms noncentral_comap_of_diagonal
#print axioms exists_unitary_conjugating_embed

#check embed
assert_pure_kernel embed
assert_pure_kernel embed_injective
assert_pure_kernel embed_diagonal
assert_pure_kernel exists_unitary_conjugating_embed
assert_pure_kernel diagonal_conjugate_lift
assert_pure_kernel unitaryConjugate
assert_pure_kernel rotation
assert_pure_kernel phase
assert_pure_kernel offDiagonal_eq_zero_of_mem_center
assert_pure_kernel noncentral_comap_of_diagonal
assert_pure_kernel rotation_not_mem_center

end PhysProof.SpecialUnitaryTwoPlane

end
