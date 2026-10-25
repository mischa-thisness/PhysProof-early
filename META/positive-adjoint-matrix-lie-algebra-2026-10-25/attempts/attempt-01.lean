import Mathlib.Analysis.Matrix.Order
import Mathlib.LinearAlgebra.Matrix.Vec
import Mathlib.Analysis.InnerProductSpace.Trace
import Mathlib.Algebra.Lie.Killing
import PhysProof.Util.AssertPureKernel

/-!
# Positive adjoints and the Killing form of real matrix Lie algebras

The two-sided weighted Hilbert–Schmidt form is positive for a positive Gram
matrix. On an adjoint-stable Lie subalgebra, the adjoint of commutation by A
is commutation by its Gram adjoint. Consequently a zero center makes the
Killing form nondegenerate. The zero-center hypothesis is retained explicitly.
-/

noncomputable section
namespace PhysProof.PositiveAdjointMatrixLieAlgebra
open Matrix
open scoped Kronecker
variable {n : Type*} [Fintype n] [DecidableEq n]

/-- Adjoint for the Gram matrix Q. -/
def adjoint (Q A : Matrix n n ℝ) : Matrix n n ℝ := Q⁻¹ * Aᵀ * Q

/-- The two-sided weighted Hilbert–Schmidt pairing. -/
def tracePair (Q A B : Matrix n n ℝ) : ℝ := (adjoint Q A * B).trace

#check adjoint
#check tracePair

variable {Q : Matrix n n ℝ} (hQ : Q.PosDef)

theorem gram_transpose : Qᵀ = Q := by
  simpa only [Matrix.IsHermitian, conjTranspose_eq_transpose_of_trivial] using hQ.isHermitian

theorem inv_transpose : (Q⁻¹)ᵀ = Q⁻¹ := gram_transpose hQ.inv

theorem adjoint_eq_iff (A B : Matrix n n ℝ) :
    adjoint Q A = B ↔ Aᵀ * Q = Q * B := by
  have hd : IsUnit Q.det := (Matrix.isUnit_iff_isUnit_det _).mp hQ.isUnit
  constructor
  · rintro rfl
    simp only [adjoint, mul_assoc, Matrix.mul_nonsing_inv_cancel_left Q _ hd]
  · intro h
    rw [adjoint, mul_assoc, h, Matrix.nonsing_inv_mul_cancel_left Q _ hd]

theorem adjoint_involutive (A : Matrix n n ℝ) : adjoint Q (adjoint Q A) = A := by
  apply (adjoint_eq_iff hQ _ _).mpr
  have h := congrArg Matrix.transpose ((adjoint_eq_iff hQ A (adjoint Q A)).mp rfl)
  simpa only [transpose_mul, transpose_transpose, gram_transpose hQ] using h.symm

theorem adjoint_mul (A B : Matrix n n ℝ) :
    adjoint Q (A * B) = adjoint Q B * adjoint Q A := by
  have hd : IsUnit Q.det := (Matrix.isUnit_iff_isUnit_det _).mp hQ.isUnit
  simp only [adjoint, transpose_mul, mul_assoc, Matrix.mul_nonsing_inv_cancel_left Q _ hd]

theorem adjoint_lie (A B : Matrix n n ℝ) :
    adjoint Q ⁅A, B⁆ = ⁅adjoint Q B, adjoint Q A⁆ := by
  have hs (X Y : Matrix n n ℝ) : adjoint Q (X - Y) = adjoint Q X - adjoint Q Y := by
    simp only [adjoint, transpose_sub, mul_sub, sub_mul]
  simp only [Ring.lie_def, hs, adjoint_mul hQ]

theorem tracePair_vec (A B : Matrix n n ℝ) :
    tracePair Q A B = A.vec ⬝ᵥ ((Q⁻¹ ⊗ₖ Q) *ᵥ B.vec) := by
  rw [Matrix.kronecker_mulVec_vec, Matrix.vec_dotProduct_vec, inv_transpose hQ]
  simpa only [tracePair, adjoint, mul_assoc] using
    (Matrix.trace_mul_comm Q⁻¹ (Aᵀ * Q * B))

theorem tracePair_symm (A B : Matrix n n ℝ) : tracePair Q A B = tracePair Q B A := by
  unfold tracePair adjoint
  rw [← Matrix.trace_transpose (Q⁻¹ * Bᵀ * Q * A)]
  simp only [transpose_mul, transpose_transpose, gram_transpose hQ, inv_transpose hQ]
  simpa only [mul_assoc] using Matrix.trace_mul_comm Q⁻¹ (Aᵀ * Q * B)

theorem tracePair_pos {A : Matrix n n ℝ} (hA : A ≠ 0) : 0 < tracePair Q A A := by
  rw [tracePair_vec hQ]
  simpa only [star_trivial] using
    (hQ.inv.kronecker hQ).dotProduct_mulVec_pos (Matrix.vec_eq_zero_iff.not.mpr hA)

theorem tracePair_nonneg (A : Matrix n n ℝ) : 0 ≤ tracePair Q A A := by
  by_cases hA : A = 0
  · subst A; simp [tracePair, adjoint]
  · exact (tracePair_pos hQ hA).le

theorem tracePair_lie (A X Y : Matrix n n ℝ) :
    tracePair Q ⁅A, X⁆ Y = tracePair Q X ⁅adjoint Q A, Y⁆ := by
  simp only [tracePair, adjoint_lie hQ, Ring.lie_def, sub_mul, mul_sub, trace_sub]
  rw [Matrix.trace_mul_cycle (adjoint Q A) (adjoint Q X) Y]
  simp only [mul_assoc]

/-- The weighted inner product restricted to a matrix Lie subalgebra.
It is used locally; no global norm or topology is replaced. -/
def traceCore (L : LieSubalgebra ℝ (Matrix n n ℝ)) : InnerProductSpace.Core ℝ L where
  inner A B := tracePair Q A B
  conj_inner_symm A B := by simpa only [conj_trivial] using tracePair_symm hQ B A
  re_inner_nonneg A := tracePair_nonneg hQ A
  add_left A B C := by simp [tracePair, adjoint, transpose_add, mul_add, add_mul]
  smul_left A B t := by simp [tracePair, adjoint, transpose_smul]
  definite A h := by
    by_contra hn
    have ha : (A : Matrix n n ℝ) ≠ 0 := by simpa only [← LieSubalgebra.coe_zero,
      SetLike.coe_ne_coe] using hn
    exact (ne_of_gt (tracePair_pos hQ ha)) h

assert_pure_kernel gram_transpose
assert_pure_kernel adjoint_involutive
assert_pure_kernel tracePair_vec
assert_pure_kernel tracePair_pos
assert_pure_kernel tracePair_lie
assert_pure_kernel traceCore
#print axioms tracePair_pos
#print axioms tracePair_lie
end PhysProof.PositiveAdjointMatrixLieAlgebra
