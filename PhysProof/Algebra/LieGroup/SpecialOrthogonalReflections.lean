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
  simpa only [Matrix.mem_unitaryGroup_iff, Matrix.star_eq_conjTranspose,
    Matrix.conjTranspose_eq_transpose_of_trivial] using h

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

/-- Determinant-one Euclidean isometries give concrete special orthogonal matrices. -/
def toSpecialOrthogonal {n : ℕ} (e : Vec n ≃ₗᵢ[ℝ] Vec n)
    (hdet : LinearMap.det e.toLinearMap = 1) : SpecialOrthogonalGroup n :=
  ⟨matrixHom n e, matrixHom_orthogonal e, (matrixHom_det e).trans hdet⟩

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

end PhysProof.SpecialOrthogonalReflections
