import Mathlib.Analysis.Matrix.Order
import Mathlib.LinearAlgebra.Matrix.Vec
import Mathlib.Analysis.InnerProductSpace.Trace
import Mathlib.Algebra.Lie.Killing
import Mathlib.Algebra.Lie.Classical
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
-- RC2: `LieRing.ofAssociativeRing` is an `@[instance_reducible] def`, no longer a global
-- instance (Mathlib/Algebra/Lie/OfAssociative.lean:46-47; 4.30 had `instance (priority := 100)`
-- at :49); restore it locally at the 4.30 priority, as Mathlib's own consumers do
-- (e.g. Mathlib/Algebra/Lie/Classical.lean:87).
attribute [local instance 100] LieRing.ofAssociativeRing
variable {n : Type*} [Fintype n] [DecidableEq n]

/-- Adjoint for the Gram matrix Q. -/
def adjoint (Q A : Matrix n n ℝ) : Matrix n n ℝ := Q⁻¹ * Aᵀ * Q

/-- The two-sided weighted Hilbert–Schmidt pairing. -/
def tracePair (Q A B : Matrix n n ℝ) : ℝ := (adjoint Q A * B).trace

#check adjoint
#check tracePair

variable {Q : Matrix n n ℝ} (hQ : Q.PosDef)

include hQ

omit [Fintype n] [DecidableEq n] in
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
  rw [tracePair, adjoint_lie hQ]
  simp only [tracePair, Ring.lie_def, sub_mul, mul_sub, trace_sub]
  simp only [mul_assoc]
  rw [Matrix.trace_mul_comm (adjoint Q A) (adjoint Q X * Y)]
  simp only [mul_assoc]

/-- The weighted inner product restricted to a matrix Lie subalgebra.
It is used locally; no global norm or topology is replaced. -/
@[implicit_reducible]
def traceCore (L : LieSubalgebra ℝ (Matrix n n ℝ)) : InnerProductSpace.Core ℝ L where
  inner A B := tracePair Q A B
  conj_inner_symm A B := by simpa only [conj_trivial] using tracePair_symm hQ B A
  re_inner_nonneg A := tracePair_nonneg hQ A
  add_left A B C := by simp [tracePair, adjoint, transpose_add, mul_add, add_mul]
  smul_left A B t := by simp [tracePair, adjoint, transpose_smul]
  definite A h := by
    by_contra hn
    have ha : (A : Matrix n n ℝ) ≠ 0 := fun h => hn (Subtype.ext h)
    exact (ne_of_gt (tracePair_pos hQ ha)) h

section Abstract
variable {V : Type*} [LieRing V] [LieAlgebra ℝ V]
  [InnerProductSpace.Core ℝ V]
local instance : NormedAddCommGroup V :=
  InnerProductSpace.Core.toNormedAddCommGroup (𝕜 := ℝ)
local instance : InnerProductSpace ℝ V :=
  InnerProductSpace.ofCore (inferInstance : PreInnerProductSpace.Core ℝ V)
open scoped InnerProductSpace

omit hQ in
/-- The Killing form is a sum of nonnegative squared bracket lengths. -/
theorem killing_adjoint_sum {ι : Type*} [Fintype ι] (b : OrthonormalBasis ι ℝ V)
    (J : V → V)
    (hJ : ∀ (A X Y : V), ⟪⁅A, X⁆, Y⟫_ℝ = ⟪X, ⁅J A, Y⁆⟫_ℝ) (A : V) :
    killingForm ℝ V (J A) A = ∑ i, ⟪⁅A, b i⁆, ⁅A, b i⁆⟫_ℝ := by
  rw [killingForm_apply_apply, LinearMap.trace_eq_sum_inner _ b]
  apply Finset.sum_congr rfl
  intro i _
  exact (hJ A (b i) ⁅A, b i⁆).symm

omit hQ in
/-- Adjoint stability identifies the Killing radical with the actual center. -/
theorem killingCompl_eq_center_of_adjoint [Module.Finite ℝ V]
    (J : V → V)
    (hJ : ∀ (A X Y : V), ⟪⁅A, X⁆, Y⟫_ℝ = ⟪X, ⁅J A, Y⁆⟫_ℝ) :
    LieIdeal.killingCompl ℝ V ⊤ = LieAlgebra.center ℝ V := by
  classical
  let b := stdOrthonormalBasis ℝ V
  ext A
  rw [LieIdeal.mem_killingCompl]
  constructor
  · intro h
    have hz := h (J A) (by trivial)
    rw [killing_adjoint_sum b J hJ] at hz
    have hb : ∀ i, ⁅A, b i⁆ = 0 := by
      intro i
      exact inner_self_eq_zero.mp
        ((Finset.sum_eq_zero_iff_of_nonneg (fun j _ => real_inner_self_nonneg)).mp hz i
          (Finset.mem_univ i))
    have ha : LieAlgebra.ad ℝ V A = 0 := by
      apply b.toBasis.ext
      intro i
      exact hb i
    rw [← LieAlgebra.self_module_ker_eq_center, ← LieAlgebra.ad_ker_eq_self_module_ker]
    exact ha
  · intro h B _
    have ha : LieAlgebra.ad ℝ V A = 0 := by
      rwa [← LieAlgebra.self_module_ker_eq_center, ← LieAlgebra.ad_ker_eq_self_module_ker] at h
    simp [killingForm_apply_apply, ha]
end Abstract

/-- For a positive-Gram adjoint-stable matrix Lie algebra, the Killing radical is its center. -/
theorem killingCompl_eq_center (L : LieSubalgebra ℝ (Matrix n n ℝ))
    (hstable : ∀ A ∈ L, adjoint Q A ∈ L) :
    LieIdeal.killingCompl ℝ L ⊤ = LieAlgebra.center ℝ L := by
  letI : InnerProductSpace.Core ℝ L := traceCore hQ L
  letI : NormedAddCommGroup L := InnerProductSpace.Core.toNormedAddCommGroup (𝕜 := ℝ)
  letI : InnerProductSpace ℝ L :=
    InnerProductSpace.ofCore (inferInstance : PreInnerProductSpace.Core ℝ L)
  let J : L → L := fun A => ⟨adjoint Q A, hstable A A.property⟩
  apply killingCompl_eq_center_of_adjoint J
  intro A X Y
  exact tracePair_lie hQ A X Y

/-- A genuine zero-center hypothesis yields a nondegenerate Killing form. -/
theorem isKilling_of_center_eq_bot (L : LieSubalgebra ℝ (Matrix n n ℝ))
    (hstable : ∀ A ∈ L, adjoint Q A ∈ L) (hcenter : LieAlgebra.center ℝ L = ⊥) :
    LieAlgebra.IsKilling ℝ L :=
  ⟨(killingCompl_eq_center hQ L hstable).trans hcenter⟩

theorem killingForm_nondegenerate (L : LieSubalgebra ℝ (Matrix n n ℝ))
    (hstable : ∀ A ∈ L, adjoint Q A ∈ L) (hcenter : LieAlgebra.center ℝ L = ⊥) :
    (killingForm ℝ L).Nondegenerate := by
  letI := isKilling_of_center_eq_bot hQ L hstable hcenter
  exact LieAlgebra.IsKilling.killingForm_nondegenerate ℝ L

theorem isSemisimple_of_center_eq_bot (L : LieSubalgebra ℝ (Matrix n n ℝ))
    (hstable : ∀ A ∈ L, adjoint Q A ∈ L) (hcenter : LieAlgebra.center ℝ L = ⊥) :
    LieAlgebra.IsSemisimple ℝ L := by
  letI := isKilling_of_center_eq_bot hQ L hstable hcenter
  infer_instance

omit hQ

/-- The actual trace-zero two-by-two real matrix Lie algebra supplies a nontrivial control. -/
abbrev slTwo := LieAlgebra.SpecialLinear.sl (Fin 2) ℝ

private def slRaising : slTwo := ⟨!![0, 1; 0, 0], by
  change Matrix.trace (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) ℝ) = 0
  norm_num [Matrix.trace, Fin.sum_univ_two]⟩

private def slLowering : slTwo := ⟨!![0, 0; 1, 0], by
  change Matrix.trace (!![0, 0; 1, 0] : Matrix (Fin 2) (Fin 2) ℝ) = 0
  norm_num [Matrix.trace, Fin.sum_univ_two]⟩

theorem slTwo_center_eq_bot : LieAlgebra.center ℝ slTwo = ⊥ := by
  apply eq_bot_iff.mpr
  intro A hA
  change A = 0
  change ∀ X : slTwo, ⁅X, A⁆ = 0 at hA
  have he := congrArg (fun X : slTwo => (X : Matrix (Fin 2) (Fin 2) ℝ))
    (hA slRaising)
  have hf := congrArg (fun X : slTwo => (X : Matrix (Fin 2) (Fin 2) ℝ))
    (hA slLowering)
  have he00 := congrFun (congrFun he 0) 0
  have he01 := congrFun (congrFun he 0) 1
  have hf00 := congrFun (congrFun hf 0) 0
  change ((slRaising : Matrix (Fin 2) (Fin 2) ℝ) * A -
    A * (slRaising : Matrix (Fin 2) (Fin 2) ℝ)) 0 0 = 0 at he00
  change ((slRaising : Matrix (Fin 2) (Fin 2) ℝ) * A -
    A * (slRaising : Matrix (Fin 2) (Fin 2) ℝ)) 0 1 = 0 at he01
  change ((slLowering : Matrix (Fin 2) (Fin 2) ℝ) * A -
    A * (slLowering : Matrix (Fin 2) (Fin 2) ℝ)) 0 0 = 0 at hf00
  norm_num [slRaising, slLowering, Matrix.mul_apply, Matrix.vecMul, dotProduct,
    Fin.sum_univ_two] at he00 he01 hf00
  have ht : (A : Matrix (Fin 2) (Fin 2) ℝ).trace = 0 := A.property
  simp only [Matrix.trace, Matrix.diag, Fin.sum_univ_two] at ht
  apply Subtype.ext
  change (A : Matrix (Fin 2) (Fin 2) ℝ) = 0
  ext i j
  fin_cases i <;> fin_cases j
  · change (A : Matrix (Fin 2) (Fin 2) ℝ) 0 0 = 0
    linarith
  · exact hf00
  · exact he00
  · change (A : Matrix (Fin 2) (Fin 2) ℝ) 1 1 = 0
    linarith

theorem slTwo_adjoint_stable : ∀ A ∈ slTwo, adjoint 1 A ∈ slTwo := by
  intro A hA
  change A.trace = 0 at hA
  change (adjoint 1 A).trace = 0
  simpa [adjoint] using hA

/-- The main theorem applies to an actual nonzero matrix Lie algebra. -/
theorem slTwo_positive_control : LieAlgebra.IsSemisimple ℝ slTwo ∧ ∃ A : slTwo, A ≠ 0 := by
  refine ⟨isSemisimple_of_center_eq_bot Matrix.PosDef.one slTwo
    slTwo_adjoint_stable slTwo_center_eq_bot, slRaising, ?_⟩
  intro h
  have he := congrArg (fun A : slTwo => (A : Matrix (Fin 2) (Fin 2) ℝ) 0 1) h
  norm_num [slRaising] at he

/-- Positive weighted matrix geometry alone cannot remove a nonzero center. -/
theorem full_matrix_negative_control :
    tracePair (1 : Matrix (Fin 2) (Fin 2) ℝ) 1 1 = 2 ∧
    ¬ LieAlgebra.IsKilling ℝ (Matrix (Fin 2) (Fin 2) ℝ) := by
  constructor
  · norm_num [tracePair, adjoint, Matrix.trace, Fin.sum_univ_two]
  · intro h
    letI := h
    have ha : LieAlgebra.ad ℝ (Matrix (Fin 2) (Fin 2) ℝ) 1 = 0 := by
      ext X i j
      simp [LieAlgebra.ad_apply, Ring.lie_def]
    have hk : ∀ B, killingForm ℝ (Matrix (Fin 2) (Fin 2) ℝ) 1 B = 0 := by
      intro B
      simp [killingForm_apply_apply, ha]
    exact one_ne_zero ((LieAlgebra.IsKilling.killingForm_nondegenerate ℝ
      (Matrix (Fin 2) (Fin 2) ℝ)).1 1 hk)

assert_pure_kernel adjoint
assert_pure_kernel tracePair
assert_pure_kernel gram_transpose
assert_pure_kernel inv_transpose
assert_pure_kernel adjoint_eq_iff
assert_pure_kernel adjoint_involutive
assert_pure_kernel adjoint_mul
assert_pure_kernel adjoint_lie
assert_pure_kernel tracePair_vec
assert_pure_kernel tracePair_symm
assert_pure_kernel tracePair_pos
assert_pure_kernel tracePair_nonneg
assert_pure_kernel tracePair_lie
assert_pure_kernel traceCore
assert_pure_kernel killing_adjoint_sum
assert_pure_kernel killingCompl_eq_center_of_adjoint
assert_pure_kernel killingCompl_eq_center
assert_pure_kernel isKilling_of_center_eq_bot
assert_pure_kernel killingForm_nondegenerate
assert_pure_kernel isSemisimple_of_center_eq_bot
assert_pure_kernel slTwo
assert_pure_kernel slTwo_center_eq_bot
assert_pure_kernel slTwo_adjoint_stable
assert_pure_kernel slTwo_positive_control
assert_pure_kernel full_matrix_negative_control
#print axioms tracePair_pos
#print axioms tracePair_lie
#print axioms killingCompl_eq_center
#print axioms isSemisimple_of_center_eq_bot
#print axioms slTwo_positive_control
#print axioms full_matrix_negative_control
end PhysProof.PositiveAdjointMatrixLieAlgebra
