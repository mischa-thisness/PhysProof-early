import PhysProof.Physics.QFT.Constructive.WilsonTransferL2
import Mathlib.Analysis.InnerProductSpace.StarOrder
import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Isometric

/-!
# Positive square root of the interacting Wilson L² operator

Continuous functional calculus constructs the unique positive square root of
the raw glued Wilson operator on complex L². Its square is the original
operator, its norm is at most one, and it gives the factorization `T = A† * A`.
At zero coupling the square root is the same rank-one mean projection.

The order here is Mathlib's Loewner order on bounded Hilbert-space operators.
The underlying kernel is the side-four Wilson weight under probability Haar,
without partition-function normalization. This construction does not identify
physical time evolution or assert a spectral gap or a continuum limit.
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonTransferL2

open scoped InnerProductSpace

variable {N : ℕ} (ν : Fin 4)

/-- The interacting transfer operator is nonnegative in the Loewner order. -/
theorem transfer_nonneg {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ transfer (N := N) ν hβ :=
  (ContinuousLinearMap.nonneg_iff_isPositive _).mpr (transfer_isPositive ν hβ)

/-- The positive square root on the actual complex L² Hilbert space. -/
def sqrtTransfer {β : ℝ} (hβ : 0 ≤ β) : State N ν →L[ℂ] State N ν :=
  CFC.sqrt (transfer ν hβ)

/-- Functional calculus supplies a nonnegative square root in the Loewner order. -/
theorem sqrtTransfer_nonneg {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ sqrtTransfer (N := N) ν hβ :=
  CFC.sqrt_nonneg _

/-- The square root is positive as a bounded operator on the whole L² space. -/
theorem sqrtTransfer_isPositive {β : ℝ} (hβ : 0 ≤ β) :
    (sqrtTransfer (N := N) ν hβ).IsPositive :=
  (ContinuousLinearMap.nonneg_iff_isPositive _).mp (sqrtTransfer_nonneg ν hβ)

/-- Positivity makes the square root self-adjoint. -/
theorem sqrtTransfer_isSelfAdjoint {β : ℝ} (hβ : 0 ≤ β) :
    IsSelfAdjoint (sqrtTransfer (N := N) ν hβ) :=
  (sqrtTransfer_nonneg ν hβ).isSelfAdjoint

/-- The constructed square root squares to the actual interacting operator. -/
theorem sqrtTransfer_mul_self {β : ℝ} (hβ : 0 ≤ β) :
    sqrtTransfer (N := N) ν hβ * sqrtTransfer ν hβ = transfer ν hβ :=
  CFC.sqrt_mul_sqrt_self _ (transfer_nonneg ν hβ)

/-- The Wilson operator has the bounded-operator factorization `T = A† * A`. -/
theorem transfer_eq_adjoint_mul_sqrtTransfer {β : ℝ} (hβ : 0 ≤ β) :
    transfer (N := N) ν hβ =
      (sqrtTransfer ν hβ).adjoint * sqrtTransfer ν hβ := by
  rw [← ContinuousLinearMap.star_eq_adjoint,
    (sqrtTransfer_isSelfAdjoint ν hβ).star_eq, sqrtTransfer_mul_self]

/-- The norm is exactly the square root of the interacting operator norm. -/
theorem norm_sqrtTransfer {β : ℝ} (hβ : 0 ≤ β) :
    ‖sqrtTransfer (N := N) ν hβ‖ = Real.sqrt ‖transfer (N := N) ν hβ‖ :=
  CFC.norm_sqrt _ (transfer_nonneg ν hβ)

/-- The positive square root is also a contraction. -/
theorem norm_sqrtTransfer_le_one {β : ℝ} (hβ : 0 ≤ β) :
    ‖sqrtTransfer (N := N) ν hβ‖ ≤ 1 := by
  rw [norm_sqrtTransfer]
  simpa using Real.sqrt_le_sqrt (norm_transfer_le_one (N := N) ν hβ)

/-- Uniqueness holds among positive bounded operators, with no spectral premise. -/
theorem sqrtTransfer_unique {β : ℝ} (hβ : 0 ≤ β)
    (A : State N ν →L[ℂ] State N ν) (hA : A.IsPositive)
    (hsq : A * A = transfer ν hβ) : sqrtTransfer ν hβ = A :=
  CFC.sqrt_unique hsq ((ContinuousLinearMap.nonneg_iff_isPositive A).mpr hA)

/-- At zero coupling the mean projection is its own positive square root. -/
theorem sqrtTransfer_zero_eq_transfer :
    sqrtTransfer (N := N) ν (le_refl (0 : ℝ)) = transfer ν (le_refl (0 : ℝ)) :=
  sqrtTransfer_unique ν _ _ (transfer_isPositive ν _) (transfer_zero_idempotent ν)

/-- Zero coupling gives the normalized rank-one projection onto constants. -/
theorem sqrtTransfer_zero_eq_rankOne :
    sqrtTransfer (N := N) ν (le_refl (0 : ℝ)) =
      InnerProductSpace.rankOne ℂ (unitState ν) (unitState ν) := by
  rw [sqrtTransfer_zero_eq_transfer, transfer_zero_eq_rankOne]

/-- The square-root contraction bound is attained at zero coupling. -/
theorem norm_sqrtTransfer_zero :
    ‖sqrtTransfer (N := N) ν (le_refl (0 : ℝ))‖ = 1 := by
  rw [sqrtTransfer_zero_eq_transfer, norm_transfer_zero]

/-- A negative square root also exists at zero coupling; positivity is essential. -/
theorem neg_transfer_zero_mul_self :
    (-transfer (N := N) ν (le_refl (0 : ℝ))) *
      (-transfer ν (le_refl (0 : ℝ))) = transfer ν (le_refl (0 : ℝ)) := by
  simpa only [neg_mul_neg] using (transfer_zero_idempotent (N := N) ν)

/-- The negative zero-coupling square root is not a positive operator. -/
theorem neg_transfer_zero_not_isPositive :
    ¬(-transfer (N := N) ν (le_refl (0 : ℝ))).IsPositive := by
  intro hneg
  have hzero : transfer (N := N) ν (le_refl (0 : ℝ)) = 0 :=
    le_antisymm (neg_nonneg.mp ((ContinuousLinearMap.nonneg_iff_isPositive _).mpr hneg))
      (transfer_nonneg ν _)
  have hnorm := norm_transfer_zero (N := N) ν
  rw [hzero, norm_zero] at hnorm
  norm_num at hnorm

#check sqrtTransfer
#check transfer_eq_adjoint_mul_sqrtTransfer
#check sqrtTransfer_unique

-- Concrete SU(2) controls cover interacting coupling, normalization and uniqueness's premise.
example : (sqrtTransfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num)).IsPositive :=
  sqrtTransfer_isPositive (0 : Fin 4) (by norm_num)

example : ‖sqrtTransfer (N := 2) (0 : Fin 4) (show 0 ≤ (0 : ℝ) by norm_num)‖ = 1 :=
  norm_sqrtTransfer_zero (0 : Fin 4)

example : ¬(-transfer (N := 2) (0 : Fin 4) (show 0 ≤ (0 : ℝ) by norm_num)).IsPositive :=
  neg_transfer_zero_not_isPositive (0 : Fin 4)

assert_pure_kernel transfer_nonneg
assert_pure_kernel sqrtTransfer
assert_pure_kernel sqrtTransfer_isPositive
assert_pure_kernel sqrtTransfer_isSelfAdjoint
assert_pure_kernel sqrtTransfer_mul_self
assert_pure_kernel transfer_eq_adjoint_mul_sqrtTransfer
assert_pure_kernel norm_sqrtTransfer
assert_pure_kernel norm_sqrtTransfer_le_one
assert_pure_kernel sqrtTransfer_unique
assert_pure_kernel sqrtTransfer_zero_eq_rankOne
assert_pure_kernel norm_sqrtTransfer_zero
assert_pure_kernel neg_transfer_zero_mul_self
assert_pure_kernel neg_transfer_zero_not_isPositive
assert_no_sorry sqrtTransfer
assert_no_sorry transfer_eq_adjoint_mul_sqrtTransfer
assert_no_sorry sqrtTransfer_unique

#print axioms sqrtTransfer
#print axioms sqrtTransfer_mul_self
#print axioms transfer_eq_adjoint_mul_sqrtTransfer
#print axioms norm_sqrtTransfer_le_one
#print axioms sqrtTransfer_unique
#print axioms sqrtTransfer_zero_eq_rankOne
#print axioms neg_transfer_zero_not_isPositive

end PhysProof.WilsonTransferL2
