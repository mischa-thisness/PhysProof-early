import PhysProof.Algebra.LieGroup.SpecialOrthogonalGroup
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.InnerProductSpace.Adjoint
import PhysProof.Util.AssertPureKernel

/-!
# Reflections in the concrete orthogonal matrix group

Transport between Euclidean isometries and their matrices lets the in-house
special orthogonal group reuse Mathlib's Cartan–Dieudonné factorization.
-/

noncomputable section

namespace PhysProof.SpecialOrthogonalReflections

open Matrix Module

abbrev Vec (n : ℕ) := EuclideanSpace ℝ (Fin n)

/-- Matrix of a Euclidean isometry in the standard orthonormal basis. -/
def matrixHom (n : ℕ) : (Vec n ≃ₗᵢ[ℝ] Vec n) →* Matrix (Fin n) (Fin n) ℝ where
  toFun e := (Matrix.toEuclideanLin).symm e.toLinearMap
  map_one' := Matrix.toLpLin_symm_id 2
  map_mul' e f := by
    change (Matrix.toLpLin 2 2).symm (e.toLinearMap ∘ₗ f.toLinearMap) = _
    exact Matrix.toLpLin_symm_comp 2 2 2 _ _

theorem matrixHom_orthogonal {n : ℕ} (e : Vec n ≃ₗᵢ[ℝ] Vec n) :
    matrixHom n e * (matrixHom n e).transpose = 1 := by
  have h := e.toMatrix_mem_unitaryGroup (EuclideanSpace.basisFun (Fin n) ℝ)
    (EuclideanSpace.basisFun (Fin n) ℝ)
  simp only [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose,
    Matrix.conjTranspose_eq_transpose_of_trivial] at h
  convert h using 1 <;> rfl

/-- A concrete orthogonal matrix acts by a Euclidean linear isometry. -/
def isometryOfOrthogonal {n : ℕ} (A : Matrix (Fin n) (Fin n) ℝ)
    (hA : A * A.transpose = 1) : Vec n ≃ₗᵢ[ℝ] Vec n := by
  let e : Vec n ≃ₗ[ℝ] Vec n :=
    { A.toEuclideanLin with
      invFun := A.transpose.toEuclideanLin
      left_inv := by
        intro x
        change (A.transpose.toEuclideanLin ∘ₗ A.toEuclideanLin) x = x
        rw [← Matrix.toLpLin_mul_same, mul_eq_one_comm.mp hA, Matrix.toLpLin_one]
        rfl
      right_inv := by
        intro x
        change (A.toEuclideanLin ∘ₗ A.transpose.toEuclideanLin) x = x
        rw [← Matrix.toLpLin_mul_same, hA, Matrix.toLpLin_one]
        rfl }
  refine e.isometryOfInner ?_
  intro x y
  change inner ℝ (A.toEuclideanLin x) (A.toEuclideanLin y) = inner ℝ x y
  rw [← LinearMap.adjoint_inner_right]
  erw [← Matrix.toEuclideanLin_conjTranspose_eq_adjoint A,
    Matrix.conjTranspose_eq_transpose_of_trivial]
  change inner ℝ x ((A.transpose.toEuclideanLin ∘ₗ A.toEuclideanLin) y) = _
  rw [← Matrix.toLpLin_mul_same, mul_eq_one_comm.mp hA, Matrix.toLpLin_one]
  rfl

@[simp] theorem matrixHom_isometryOfOrthogonal {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℝ) (hA : A * A.transpose = 1) :
    matrixHom n (isometryOfOrthogonal A hA) = A := by
  change Matrix.toEuclideanLin.symm (Matrix.toEuclideanLin A) = A
  exact Matrix.toEuclideanLin.symm_apply_apply A

theorem matrixHom_det {n : ℕ} (e : Vec n ≃ₗᵢ[ℝ] Vec n) :
    (matrixHom n e).det = LinearMap.det e.toLinearMap := by
  exact LinearMap.det_toMatrix (EuclideanSpace.basisFun (Fin n) ℝ).toBasis _

theorem matrixHom_injective (n : ℕ) : Function.Injective (matrixHom n) := by
  intro e f h
  have hlin : e.toLinearMap = f.toLinearMap := Matrix.toEuclideanLin.symm.injective h
  apply LinearIsometryEquiv.ext
  intro x
  exact congrArg (fun T : Vec n →ₗ[ℝ] Vec n => T x) hlin

/-- The faithful action of the concrete special orthogonal matrix group. -/
def isometryHom (n : ℕ) : SpecialOrthogonalGroup n →* (Vec n ≃ₗᵢ[ℝ] Vec n) where
  toFun A := isometryOfOrthogonal A.val A.property.1
  map_one' := by
    apply matrixHom_injective n
    rw [matrixHom_isometryOfOrthogonal, map_one]
    rfl
  map_mul' A B := by
    apply matrixHom_injective n
    rw [matrixHom_isometryOfOrthogonal, map_mul,
      matrixHom_isometryOfOrthogonal, matrixHom_isometryOfOrthogonal]
    rfl

@[simp] theorem matrixHom_isometryHom {n : ℕ} (A : SpecialOrthogonalGroup n) :
    matrixHom n (isometryHom n A) = A.val :=
  matrixHom_isometryOfOrthogonal A.val A.property.1

theorem isometryHom_injective (n : ℕ) : Function.Injective (isometryHom n) := by
  intro A B h
  apply Subtype.ext
  simpa only [matrixHom_isometryHom] using congrArg (matrixHom n) h

@[simp] theorem isometryHom_det {n : ℕ} (A : SpecialOrthogonalGroup n) :
    LinearMap.det (isometryHom n A).toLinearMap = 1 := by
  rw [← matrixHom_det, matrixHom_isometryHom, A.property.2]

/-- Determinant-one Euclidean isometries give concrete special orthogonal matrices. -/
def toSpecialOrthogonal {n : ℕ} (e : Vec n ≃ₗᵢ[ℝ] Vec n)
    (hdet : LinearMap.det e.toLinearMap = 1) : SpecialOrthogonalGroup n :=
  ⟨matrixHom n e, matrixHom_orthogonal e, (matrixHom_det e).trans hdet⟩

@[simp] theorem isometryHom_toSpecialOrthogonal {n : ℕ} (e : Vec n ≃ₗᵢ[ℝ] Vec n)
    (hdet : LinearMap.det e.toLinearMap = 1) :
    isometryHom n (toSpecialOrthogonal e hdet) = e := by
  apply matrixHom_injective n
  rw [matrixHom_isometryHom]
  rfl

/-- Reflection across the hyperplane perpendicular to `v`. The zero normal gives identity. -/
def reflectionMatrix {n : ℕ} (v : Vec n) : Matrix (Fin n) (Fin n) ℝ :=
  matrixHom n ((ℝ ∙ v)ᗮ.reflection)

@[simp] theorem reflectionMatrix_zero (n : ℕ) : reflectionMatrix (0 : Vec n) = 1 := by
  have h : (ℝ ∙ (0 : Vec n))ᗮ.reflection = 1 := by
    apply LinearIsometryEquiv.ext
    intro x
    apply Submodule.reflection_mem_subspace_eq_self
    simp
  simp only [reflectionMatrix, h, map_one]

theorem reflectionMatrix_orthogonal {n : ℕ} (v : Vec n) :
    reflectionMatrix v * (reflectionMatrix v).transpose = 1 :=
  matrixHom_orthogonal _

theorem reflectionMatrix_det {n : ℕ} {v : Vec n} (hv : v ≠ 0) :
    (reflectionMatrix v).det = -1 := by
  rw [reflectionMatrix, matrixHom_det, Submodule.det_reflection,
    Submodule.orthogonal_orthogonal, finrank_span_singleton hv, pow_one]

theorem reflectionMatrix_mul_self {n : ℕ} (v : Vec n) :
    reflectionMatrix v * reflectionMatrix v = 1 := by
  rw [reflectionMatrix, ← map_mul, Submodule.reflection_mul_reflection, map_one]

theorem prod_reflectionMatrix_filter_nonzero {n : ℕ} (l : List (Vec n)) :
    ((l.filter fun v => v ≠ 0).map reflectionMatrix).prod =
      (l.map reflectionMatrix).prod := by
  classical
  induction l with
  | nil => rfl
  | cons v l ih =>
    simp only [decide_not] at ih
    by_cases hv : v = 0
    · simp [hv, ih]
    · simp [hv, ih]

theorem det_prod_reflectionMatrix {n : ℕ} (l : List (Vec n))
    (hl : ∀ v ∈ l, v ≠ 0) :
    ((l.map reflectionMatrix).prod).det = (-1 : ℝ) ^ l.length := by
  induction l with
  | nil => simp
  | cons v l ih =>
    have hv : v ≠ 0 := hl v (by simp)
    have ht : ∀ w ∈ l, w ≠ 0 := fun w hw => hl w (by simp [hw])
    simp only [List.map_cons, List.prod_cons, Matrix.det_mul, List.length_cons]
    rw [reflectionMatrix_det hv, ih ht, pow_succ, mul_comm]

/-- Cartan–Dieudonné with zero factors removed: every determinant-one matrix is
a product of an even number of genuine hyperplane reflections, at most `n`. -/
theorem exists_even_reflection_factorization {n : ℕ} (A : SpecialOrthogonalGroup n) :
    ∃ l : List (Vec n), (∀ v ∈ l, v ≠ 0) ∧ l.length ≤ n ∧ Even l.length ∧
      A.val = (l.map reflectionMatrix).prod := by
  classical
  obtain ⟨l, hl, he⟩ := (isometryOfOrthogonal A.val A.property.1).reflections_generate_dim
  have hp : A.val = (l.map reflectionMatrix).prod := by
    have h := congrArg (matrixHom n) he
    simp only [matrixHom_isometryOfOrthogonal, map_list_prod, List.map_map,
      Function.comp_def] at h
    convert h using 1 <;> rfl
  let t := l.filter fun v => v ≠ 0
  have ht : ∀ v ∈ t, v ≠ 0 := by
    intro v hv
    exact of_decide_eq_true (List.mem_filter.mp hv).2
  have htprod : A.val = (t.map reflectionMatrix).prod :=
    hp.trans (prod_reflectionMatrix_filter_nonzero l).symm
  refine ⟨t, ht, ?_, ?_, htprod⟩
  · have hlen : t.length ≤ l.length := List.length_filter_le _ _
    exact hlen.trans (by simpa [Vec] using hl)
  · apply (neg_one_pow_eq_one_iff_even (by norm_num : (-1 : ℝ) ≠ 1)).mp
    rw [← det_prod_reflectionMatrix t ht, ← htprod, A.property.2]

/-- The product of two genuine hyperplane reflections is a special orthogonal matrix. -/
def reflectionPair {n : ℕ} (v w : Vec n) (hv : v ≠ 0) (hw : w ≠ 0) :
    SpecialOrthogonalGroup n :=
  ⟨reflectionMatrix v * reflectionMatrix w, by
    constructor
    · rw [Matrix.transpose_mul, Matrix.mul_assoc,
        ← Matrix.mul_assoc (reflectionMatrix w), reflectionMatrix_orthogonal,
        Matrix.one_mul, reflectionMatrix_orthogonal]
    · rw [Matrix.det_mul, reflectionMatrix_det hv, reflectionMatrix_det hw]
      norm_num⟩

/-- Reflection pairs generate SO(n). The membership hypothesis is on an explicit
generating family, and the conclusion follows from even reflection factorization. -/
theorem eq_top_of_reflectionPair_mem {n : ℕ} (N : Subgroup (SpecialOrthogonalGroup n))
    (hN : ∀ (v w : Vec n) (hv : v ≠ 0) (hw : w ≠ 0), reflectionPair v w hv hw ∈ N) :
    N = ⊤ := by
  have hlist : ∀ l : List (Vec n), (∀ v ∈ l, v ≠ 0) → Even l.length →
      ∃ A : SpecialOrthogonalGroup n, A ∈ N ∧ A.val = (l.map reflectionMatrix).prod := by
    intro l
    induction l using List.twoStepInduction with
    | nil =>
      intro _ _
      exact ⟨1, N.one_mem, rfl⟩
    | singleton v =>
      intro _ he
      obtain ⟨k, hk⟩ := he
      simp only [List.length_singleton] at hk
      omega
    | cons_cons v w l ih _ =>
      intro hl he
      have hv : v ≠ 0 := hl v (by simp)
      have hw : w ≠ 0 := hl w (by simp)
      have ht : ∀ z ∈ l, z ≠ 0 := fun z hz => hl z (by simp [hz])
      have ht_even : Even l.length := by
        obtain ⟨k, hk⟩ := he
        refine ⟨k - 1, ?_⟩
        simp only [List.length_cons] at hk
        omega
      obtain ⟨B, hB, hBval⟩ := ih ht ht_even
      refine ⟨reflectionPair v w hv hw * B, N.mul_mem (hN v w hv hw) hB, ?_⟩
      change (reflectionMatrix v * reflectionMatrix w) * B.val =
        reflectionMatrix v * (reflectionMatrix w * (l.map reflectionMatrix).prod)
      rw [hBval, Matrix.mul_assoc]
  rw [Subgroup.eq_top_iff']
  intro A
  obtain ⟨l, hl, _, he, hprod⟩ := exists_even_reflection_factorization A
  obtain ⟨B, hB, hBval⟩ := hlist l hl he
  have hAB : A = B := Subtype.ext (hprod.trans hBval.symm)
  rwa [hAB]

/-- A genuine single reflection is excluded by determinant one. -/
theorem reflectionMatrix_not_specialOrthogonal {n : ℕ} {v : Vec n} (hv : v ≠ 0) :
    ¬ ∃ A : SpecialOrthogonalGroup n, A.val = reflectionMatrix v := by
  rintro ⟨A, hA⟩
  have hdet := A.property.2
  rw [hA, reflectionMatrix_det hv] at hdet
  norm_num at hdet

/-- The nonidentity half-turn in two dimensions requires exactly two factors. -/
theorem two_dimensional_nontrivial_factorization :
    ∃ l : List (Vec 2), (∀ v ∈ l, v ≠ 0) ∧ l.length = 2 ∧
      (-1 : Matrix (Fin 2) (Fin 2) ℝ) = (l.map reflectionMatrix).prod := by
  let A : SpecialOrthogonalGroup 2 := ⟨-1, by
    constructor
    · rw [Matrix.transpose_neg, Matrix.transpose_one, neg_mul_neg, one_mul]
    · simp [Matrix.det_neg]⟩
  have hA : A.val ≠ 1 := by
    intro h
    have h00 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℝ => M 0 0) h
    norm_num [A] at h00
  obtain ⟨l, hl, hlen, he, hp⟩ := exists_even_reflection_factorization A
  have hne : l ≠ [] := by
    intro h
    apply hA
    simpa [h] using hp
  have hpos : 0 < l.length := List.length_pos_iff.mpr hne
  refine ⟨l, hl, ?_, hp⟩
  obtain ⟨k, hk⟩ := he
  omega

#check matrixHom
#check isometryOfOrthogonal
assert_pure_kernel matrixHom_orthogonal
assert_pure_kernel isometryOfOrthogonal
assert_pure_kernel matrixHom_isometryOfOrthogonal
assert_pure_kernel matrixHom_det
assert_pure_kernel toSpecialOrthogonal
assert_pure_kernel reflectionMatrix_zero
assert_pure_kernel reflectionMatrix_det
assert_pure_kernel reflectionMatrix_mul_self
assert_pure_kernel exists_even_reflection_factorization
assert_pure_kernel reflectionPair
assert_pure_kernel matrixHom_injective
assert_pure_kernel isometryHom
assert_pure_kernel isometryHom_injective
assert_pure_kernel isometryHom_det
assert_pure_kernel isometryHom_toSpecialOrthogonal
assert_pure_kernel eq_top_of_reflectionPair_mem
assert_pure_kernel reflectionMatrix_not_specialOrthogonal
assert_pure_kernel two_dimensional_nontrivial_factorization

#print axioms eq_top_of_reflectionPair_mem

end PhysProof.SpecialOrthogonalReflections
