import PhysProof.Physics.QFT.Constructive.WilsonTransferL2
import Mathlib.Analysis.InnerProductSpace.StarOrder
import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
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

About `transfer ν hβ` at a general coupling, the theorems here use only that it is positive
(hence self-adjoint) and has norm at most one; every other fact they take from `WilsonTransferL2`
concerns the β = 0 operator, the rank-one orthogonal projection onto the constant state
`unitState ν`, or `unitState ν` itself. No theorem here assumes `0 < β`, and since both properties
also hold at `β = 0`, none separates `β > 0` from `β = 0`. For no `β > 0` does this module or
`WilsonTransferL2` show that `transfer ν hβ ≠ vacuumProj ν` or that `fluctuationTransfer ν hβ ≠ 0`,
and neither file decides, for any `β > 0`, whether `transfer ν hβ` maps `unitState ν` into its own
span (at `β = 0` it fixes `unitState ν`: `vacuumProj_unitState`).

Update (session 1061): `WilsonTransferL2Strict` now separates the two couplings for gauge rank
`N ≥ 2` and every `β > 0`: `re_inner_unitState_transfer_lt_one` (`Re ⟪1, T 1⟫ < 1`),
`transfer_ne_vacuumProj`, `norm_transfer_lt_one` (`‖T‖ < 1`) and `fluctuationTransfer_ne_zero`
(`Q T Q ≠ 0`). The statements above about this module and `WilsonTransferL2` remain true of those
two files, and the question whether `transfer ν hβ` maps `unitState ν` into its own span at
`β > 0` is still not decided anywhere. `WilsonGramPerronFrobenius.wilsonGram_groundState` gives a
simple top eigenvalue with an almost-everywhere positive eigenvector for the real-L² version of
this Gram operator. None of this is a statement about a transfer matrix or a Hamiltonian.
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonTransferL2

open scoped InnerProductSpace

variable {N : ℕ} (ν : Fin 4)

local instance : NonUnitalIsometricContinuousFunctionalCalculus ℝ
    (State N ν →L[ℂ] State N ν) IsSelfAdjoint :=
  IsSelfAdjoint.instNonUnitalIsometricContinuousFunctionalCalculus

/-- The reflection Gram operator `transfer` is nonnegative in the Loewner order. -/
theorem transfer_nonneg {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ transfer (N := N) ν hβ :=
  ContinuousLinearMap.nonneg_iff_isPositive.mpr (transfer_isPositive ν hβ)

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
  ContinuousLinearMap.nonneg_iff_isPositive.mp (sqrtTransfer_nonneg ν hβ)

/-- Positivity makes the square root self-adjoint. -/
theorem sqrtTransfer_isSelfAdjoint {β : ℝ} (hβ : 0 ≤ β) :
    IsSelfAdjoint (sqrtTransfer (N := N) ν hβ) :=
  (sqrtTransfer_nonneg ν hβ).isSelfAdjoint

/-- The constructed square root squares to the actual reflection Gram operator. -/
theorem sqrtTransfer_mul_self {β : ℝ} (hβ : 0 ≤ β) :
    sqrtTransfer (N := N) ν hβ * sqrtTransfer ν hβ = transfer ν hβ :=
  CFC.sqrt_mul_sqrt_self _ (transfer_nonneg ν hβ)

/-- The reflection Gram operator has the bounded-operator factorization `T = A† * A`. -/
theorem transfer_eq_adjoint_mul_sqrtTransfer {β : ℝ} (hβ : 0 ≤ β) :
    transfer (N := N) ν hβ =
      (sqrtTransfer ν hβ).adjoint * sqrtTransfer ν hβ := by
  rw [← ContinuousLinearMap.star_eq_adjoint,
    (sqrtTransfer_isSelfAdjoint ν hβ).star_eq, sqrtTransfer_mul_self]

/-- The norm is exactly the square root of the reflection Gram operator norm. -/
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
  CFC.sqrt_unique hsq ((ContinuousLinearMap.nonneg_iff_isPositive (f := A)).mpr hA)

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
  simpa only [neg_mul_neg] using (transfer_zero_idempotent (N := N) ν).eq

/-- The negative zero-coupling square root is not a positive operator. -/
theorem neg_transfer_zero_not_isPositive :
    ¬(-transfer (N := N) ν (le_refl (0 : ℝ))).IsPositive := by
  intro hneg
  have hzero : transfer (N := N) ν (le_refl (0 : ℝ)) = 0 :=
    le_antisymm (neg_nonneg.mp (ContinuousLinearMap.nonneg_iff_isPositive.mpr hneg))
      (transfer_nonneg ν _)
  have hnorm := norm_transfer_zero (N := N) ν
  rw [hzero, norm_zero] at hnorm
  norm_num at hnorm

/-- The L² quadratic form of the reflection Gram operator `transfer` equals the
squared norm of its positive square root. -/
theorem inner_transfer_self_eq_norm_sqrtTransfer_sq {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ⟪f, transfer ν hβ f⟫_ℂ = ((‖sqrtTransfer ν hβ f‖ : ℂ) ^ 2) := by
  rw [transfer_eq_adjoint_mul_sqrtTransfer, ContinuousLinearMap.mul_apply,
    ContinuousLinearMap.adjoint_inner_right, inner_self_eq_norm_sq_to_K]
  rfl

/-- Real part of the L² quadratic form of `transfer` equals the real squared norm
of the positive square root applied to the state. -/
theorem re_inner_transfer_self_eq_norm_sqrtTransfer_sq {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).re = ‖sqrtTransfer ν hβ f‖ ^ 2 := by
  rw [inner_transfer_self_eq_norm_sqrtTransfer_sq, sq, ← Complex.ofReal_mul,
    Complex.ofReal_re, ← sq]

/-- The nullspace of the reflection Gram operator `transfer` coincides with the
nullspace of its positive square root. -/
theorem transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    transfer ν hβ f = 0 ↔ sqrtTransfer ν hβ f = 0 := by
  constructor
  · intro hf
    have hre := re_inner_transfer_self_eq_norm_sqrtTransfer_sq ν hβ f
    rw [hf, inner_zero_right, Complex.zero_re] at hre
    exact norm_eq_zero.mp (sq_eq_zero_iff.mp hre.symm)
  · intro hsqrt
    rw [← sqrtTransfer_mul_self, ContinuousLinearMap.mul_apply, hsqrt, map_zero]

/-- Applying the reflection Gram operator `transfer` cannot exceed the norm of applying its
positive square root `sqrtTransfer`. -/
theorem norm_transfer_apply_le_norm_sqrtTransfer_apply {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ‖transfer ν hβ f‖ ≤ ‖sqrtTransfer ν hβ f‖ := by
  rw [← sqrtTransfer_mul_self, ContinuousLinearMap.mul_apply]
  calc
    ‖sqrtTransfer ν hβ (sqrtTransfer ν hβ f)‖ ≤
        ‖sqrtTransfer ν hβ‖ * ‖sqrtTransfer ν hβ f‖ :=
      (sqrtTransfer ν hβ).le_opNorm (sqrtTransfer ν hβ f)
    _ ≤ 1 * ‖sqrtTransfer ν hβ f‖ :=
      mul_le_mul_of_nonneg_right (norm_sqrtTransfer_le_one ν hβ) (norm_nonneg _)
    _ = ‖sqrtTransfer ν hβ f‖ := one_mul _

/-- Even powers `2 * n` of the positive square-root operator equal `n`-th
powers of the reflection Gram operator `transfer`. -/
theorem sqrtTransfer_pow_two_mul {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) :
    sqrtTransfer (N := N) ν hβ ^ (2 * n) = transfer (N := N) ν hβ ^ n := by
  rw [pow_mul, sq, sqrtTransfer_mul_self]

/-- The polarized L² bilinear form of `transfer` factors as the inner product of the
positive square-root operator applied to both slice states. -/
theorem inner_transfer_eq_inner_sqrtTransfer {β : ℝ} (hβ : 0 ≤ β)
    (f g : State N ν) :
    ⟪f, transfer ν hβ g⟫_ℂ = ⟪sqrtTransfer ν hβ f, sqrtTransfer ν hβ g⟫_ℂ := by
  rw [transfer_eq_adjoint_mul_sqrtTransfer, ContinuousLinearMap.mul_apply,
    ContinuousLinearMap.adjoint_inner_right]

/-- The imaginary part of the L² quadratic form of `transfer` vanishes on every slice state. -/
theorem im_inner_transfer_self_eq_zero {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).im = 0 := by
  rw [inner_transfer_self_eq_norm_sqrtTransfer_sq, sq, ← Complex.ofReal_mul,
    Complex.ofReal_im]

/-- Cauchy–Schwarz bound for the L² bilinear form of `transfer` in terms of the
positive square-root norms. -/
theorem norm_inner_transfer_le_mul_norm_sqrtTransfer {β : ℝ} (hβ : 0 ≤ β)
    (f g : State N ν) :
    ‖⟪f, transfer ν hβ g⟫_ℂ‖ ≤ ‖sqrtTransfer ν hβ f‖ * ‖sqrtTransfer ν hβ g‖ := by
  rw [inner_transfer_eq_inner_sqrtTransfer]
  exact norm_inner_le_norm _ _

/-- Quadratic L² Cauchy–Schwarz inequality for the reflection Gram operator:
`‖⟪f, T_β g⟫‖² ≤ Re ⟪f, T_β f⟫ · Re ⟪g, T_β g⟫`. -/
theorem norm_inner_transfer_sq_le_re_inner_mul_re_inner {β : ℝ} (hβ : 0 ≤ β)
    (f g : State N ν) :
    ‖⟪f, transfer ν hβ g⟫_ℂ‖ ^ 2 ≤
      (⟪f, transfer ν hβ f⟫_ℂ).re * (⟪g, transfer ν hβ g⟫_ℂ).re := by
  rw [re_inner_transfer_self_eq_norm_sqrtTransfer_sq,
    re_inner_transfer_self_eq_norm_sqrtTransfer_sq, ← mul_pow]
  exact pow_le_pow_left₀ (norm_nonneg _)
    (norm_inner_transfer_le_mul_norm_sqrtTransfer ν hβ f g) 2

/-- The positive square root commutes with the reflection Gram operator `transfer`. -/
theorem sqrtTransfer_comm_transfer {β : ℝ} (hβ : 0 ≤ β) :
    sqrtTransfer (N := N) ν hβ * transfer (N := N) ν hβ =
      transfer (N := N) ν hβ * sqrtTransfer (N := N) ν hβ := by
  rw [← sqrtTransfer_mul_self, mul_assoc]

/-- Odd powers `2 * n + 1` of the positive square-root operator factor into the `n`-th
power of `transfer` followed by one `sqrtTransfer` application. -/
theorem sqrtTransfer_pow_two_mul_add_one {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) :
    sqrtTransfer (N := N) ν hβ ^ (2 * n + 1) =
      transfer (N := N) ν hβ ^ n * sqrtTransfer (N := N) ν hβ := by
  rw [pow_succ, sqrtTransfer_pow_two_mul]

/-- Hilbert-space adjoint of the positive square root equals itself. -/
theorem sqrtTransfer_adjoint_eq_self {β : ℝ} (hβ : 0 ≤ β) :
    (sqrtTransfer (N := N) ν hβ).adjoint = sqrtTransfer ν hβ := by
  rw [← ContinuousLinearMap.star_eq_adjoint, (sqrtTransfer_isSelfAdjoint ν hβ).star_eq]

/-- Hilbert-space adjoint of the reflection Gram operator `transfer` equals itself. -/
theorem transfer_adjoint_eq_self {β : ℝ} (hβ : 0 ≤ β) :
    (transfer (N := N) ν hβ).adjoint = transfer ν hβ := by
  rw [← ContinuousLinearMap.star_eq_adjoint, (transfer_isSelfAdjoint ν hβ).star_eq]

/-- Moving `sqrtTransfer` from the left to the right slot of the L² inner product. -/
theorem inner_sqrtTransfer_left {β : ℝ} (hβ : 0 ≤ β) (f g : State N ν) :
    ⟪sqrtTransfer ν hβ f, g⟫_ℂ = ⟪f, sqrtTransfer ν hβ g⟫_ℂ := by
  rw [← ContinuousLinearMap.adjoint_inner_right, sqrtTransfer_adjoint_eq_self]

/-- Moving `transfer` from the left to the right slot of the L² inner product. -/
theorem inner_transfer_left {β : ℝ} (hβ : 0 ≤ β) (f g : State N ν) :
    ⟪transfer ν hβ f, g⟫_ℂ = ⟪f, transfer ν hβ g⟫_ℂ := by
  rw [← ContinuousLinearMap.adjoint_inner_right, transfer_adjoint_eq_self]

/-- The second-power L² quadratic form `⟪f, T_β² f⟫` of the reflection Gram operator equals the
squared L² norm of `T_β f`. -/
theorem inner_transfer_pow_two_self_eq_norm_transfer_sq {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ⟪f, (transfer ν hβ ^ 2) f⟫_ℂ = ((‖transfer ν hβ f‖ : ℂ) ^ 2) := by
  rw [sq, ContinuousLinearMap.mul_apply, ← inner_transfer_left,
    inner_self_eq_norm_sq_to_K]
  rfl

/-- Real part of the second-power L² quadratic form `Re ⟪f, T_β² f⟫` equals `‖T_β f‖²`. -/
theorem re_inner_transfer_pow_two_self_eq_norm_transfer_sq {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, (transfer ν hβ ^ 2) f⟫_ℂ).re = ‖transfer ν hβ f‖ ^ 2 := by
  rw [inner_transfer_pow_two_self_eq_norm_transfer_sq, sq, ← Complex.ofReal_mul,
    Complex.ofReal_re, ← sq]

/-- Because `T_β` is positive, the complex norm of `⟪f, T_β f⟫` equals its real part. -/
theorem norm_inner_transfer_self_eq_re_inner_transfer_self {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ‖⟪f, transfer ν hβ f⟫_ℂ‖ = (⟪f, transfer ν hβ f⟫_ℂ).re := by
  rw [re_inner_transfer_self_eq_norm_sqrtTransfer_sq,
    inner_transfer_self_eq_norm_sqrtTransfer_sq,
    norm_pow, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _)]

/-- Cauchy–Schwarz upper bound `Re ⟪f, T_β f⟫ ≤ ‖f‖ · ‖T_β f‖` on the quadratic form of the
reflection Gram operator. -/
theorem re_inner_transfer_self_le_norm_mul_norm_transfer {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).re ≤ ‖f‖ * ‖transfer ν hβ f‖ := by
  rw [← norm_inner_transfer_self_eq_re_inner_transfer_self]
  exact norm_inner_le_norm f (transfer ν hβ f)

/-- **Second-power Cauchy–Schwarz / log-convexity inequality for the reflection Gram operator:**
`(Re ⟪f, T_β f⟫)² ≤ ‖f‖² · Re ⟪f, T_β² f⟫`. -/
theorem re_inner_transfer_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two {β : ℝ}
    (hβ : 0 ≤ β) (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).re ^ 2 ≤
      ‖f‖ ^ 2 * (⟪f, (transfer ν hβ ^ 2) f⟫_ℂ).re := by
  rw [re_inner_transfer_pow_two_self_eq_norm_transfer_sq, ← mul_pow]
  exact pow_le_pow_left₀ (re_inner_transfer_nonneg ν hβ f)
    (re_inner_transfer_self_le_norm_mul_norm_transfer ν hβ f) 2

/-- Every quadratic form `Re ⟪f, T_β f⟫` of the reflection Gram operator is bounded by the state
norm squared `‖f‖²`. -/
theorem re_inner_transfer_self_le_norm_sq {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).re ≤ ‖f‖ ^ 2 := by
  rw [re_inner_transfer_self_eq_norm_sqrtTransfer_sq]
  have hle : ‖sqrtTransfer ν hβ f‖ ≤ ‖f‖ := by
    calc
      ‖sqrtTransfer ν hβ f‖ ≤ ‖sqrtTransfer ν hβ‖ * ‖f‖ :=
        (sqrtTransfer ν hβ).le_opNorm f
      _ ≤ 1 * ‖f‖ :=
        mul_le_mul_of_nonneg_right (norm_sqrtTransfer_le_one ν hβ) (norm_nonneg f)
      _ = ‖f‖ := one_mul _
  exact pow_le_pow_left₀ (norm_nonneg _) hle 2

/-- Monotone quadratic-form inequality from the first power to the second power of the reflection
Gram operator: `Re ⟪f, T_β² f⟫ ≤ Re ⟪f, T_β f⟫`. -/
theorem re_inner_transfer_pow_two_self_le_re_inner_transfer_self {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, (transfer ν hβ ^ 2) f⟫_ℂ).re ≤ (⟪f, transfer ν hβ f⟫_ℂ).re := by
  rw [re_inner_transfer_pow_two_self_eq_norm_transfer_sq,
    re_inner_transfer_self_eq_norm_sqrtTransfer_sq]
  exact pow_le_pow_left₀ (norm_nonneg _)
    (norm_transfer_apply_le_norm_sqrtTransfer_apply ν hβ f) 2

/-- Moving any power `sqrtTransfer ^ n` from the left to the right slot of the L² inner product. -/
theorem inner_sqrtTransfer_pow_left {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f g : State N ν) :
    ⟪(sqrtTransfer (N := N) ν hβ ^ n) f, g⟫_ℂ =
      ⟪f, (sqrtTransfer (N := N) ν hβ ^ n) g⟫_ℂ := by
  induction n generalizing f g with
  | zero => simp
  | succ k ih =>
    rw [pow_succ', ContinuousLinearMap.mul_apply, inner_sqrtTransfer_left, ih,
      ← ContinuousLinearMap.mul_apply, ← pow_succ', ← pow_succ]

/-- Moving any power `transfer ^ n` from the left to the right slot of the L² inner product. -/
theorem inner_transfer_pow_left {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f g : State N ν) :
    ⟪(transfer (N := N) ν hβ ^ n) f, g⟫_ℂ =
      ⟪f, (transfer (N := N) ν hβ ^ n) g⟫_ℂ := by
  induction n generalizing f g with
  | zero => simp
  | succ k ih =>
    rw [pow_succ', ContinuousLinearMap.mul_apply, inner_transfer_left, ih,
      ← ContinuousLinearMap.mul_apply, ← pow_succ', ← pow_succ]

/-- The `n`-th power inner product `⟪f, T_β^n g⟫` of the reflection Gram operator factors
symmetrically through `sqrtTransfer^n`. -/
theorem inner_transfer_pow_eq_inner_sqrtTransfer_pow {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f g : State N ν) :
    ⟪f, (transfer (N := N) ν hβ ^ n) g⟫_ℂ =
      ⟪(sqrtTransfer (N := N) ν hβ ^ n) f, (sqrtTransfer (N := N) ν hβ ^ n) g⟫_ℂ := by
  rw [inner_sqrtTransfer_pow_left, ← ContinuousLinearMap.mul_apply, ← pow_add, ← two_mul,
    sqrtTransfer_pow_two_mul]

/-- For every `n : ℕ`, the `n`-th power quadratic form `⟪f, T_β^n f⟫` of the reflection Gram
operator equals `‖sqrtTransfer^n f‖²`. -/
theorem inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    ⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ =
      ((‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ : ℂ) ^ 2) := by
  rw [inner_transfer_pow_eq_inner_sqrtTransfer_pow, inner_self_eq_norm_sq_to_K]
  rfl

/-- Real part of the `n`-th power quadratic form `Re ⟪f, T_β^n f⟫` of the reflection Gram operator
equals `‖sqrtTransfer^n f‖²`. -/
theorem re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re =
      ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ ^ 2 := by
  rw [inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq, sq, ← Complex.ofReal_mul,
    Complex.ofReal_re, ← sq]

/-- Every `n`-th power quadratic form `Re ⟪f, T_β^n f⟫` of the reflection Gram operator is
non-negative. -/
theorem re_inner_transfer_pow_self_nonneg {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    0 ≤ (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re := by
  rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq]
  exact sq_nonneg _

/-- Because `T_β^n` has a positive square-root factorization,
`‖⟪f, T_β^n f⟫‖ = Re ⟪f, T_β^n f⟫`. -/
theorem norm_inner_transfer_pow_self_eq_re {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    ‖⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ‖ =
      (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re := by
  rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq,
    inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq,
    norm_pow, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _)]

/-- Even-power quadratic form `Re ⟪f, T_β^(2n) f⟫ = ‖T_β^n f‖²` of the reflection Gram operator. -/
theorem re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq {β : ℝ} (hβ : 0 ≤ β)
    (n : ℕ) (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re =
      ‖(transfer (N := N) ν hβ ^ n) f‖ ^ 2 := by
  rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq, sqrtTransfer_pow_two_mul]

/-- Splitting the `(n + m)`-th power quadratic form of the reflection Gram operator across `T_β^n f`
and `T_β^m f`. -/
theorem inner_transfer_pow_add_self_eq_inner_transfer_pow {β : ℝ} (hβ : 0 ≤ β) (n m : ℕ)
    (f : State N ν) :
    ⟪f, (transfer (N := N) ν hβ ^ (n + m)) f⟫_ℂ =
      ⟪(transfer (N := N) ν hβ ^ n) f, (transfer (N := N) ν hβ ^ m) f⟫_ℂ := by
  rw [pow_add, ContinuousLinearMap.mul_apply, inner_transfer_pow_left]

/-- Cauchy–Schwarz upper bound `Re ⟪f, T_β^(n+m) f⟫ ≤ ‖T_β^n f‖ · ‖T_β^m f‖` for powers of the
reflection Gram operator. -/
theorem re_inner_transfer_pow_add_self_le_norm_mul_norm {β : ℝ} (hβ : 0 ≤ β) (n m : ℕ)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ (n + m)) f⟫_ℂ).re ≤
      ‖(transfer (N := N) ν hβ ^ n) f‖ * ‖(transfer (N := N) ν hβ ^ m) f‖ := by
  rw [← norm_inner_transfer_pow_self_eq_re, inner_transfer_pow_add_self_eq_inner_transfer_pow]
  exact norm_inner_le_norm
    ((transfer (N := N) ν hβ ^ n) f)
    ((transfer (N := N) ν hβ ^ m) f)

/-- **Multi-power Cauchy–Schwarz / log-convexity inequality for the reflection Gram operator:**
`(Re ⟪f, T_β^(n+m) f⟫)² ≤ Re ⟪f, T_β^(2n) f⟫ · Re ⟪f, T_β^(2m) f⟫`. -/
theorem re_inner_transfer_pow_add_self_sq_le {β : ℝ} (hβ : 0 ≤ β) (n m : ℕ)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ (n + m)) f⟫_ℂ).re ^ 2 ≤
      (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re *
        (⟪f, (transfer (N := N) ν hβ ^ (2 * m)) f⟫_ℂ).re := by
  rw [re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq,
    re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq, ← mul_pow]
  exact pow_le_pow_left₀ (re_inner_transfer_pow_self_nonneg ν hβ (n + m) f)
    (re_inner_transfer_pow_add_self_le_norm_mul_norm ν hβ n m f) 2

/-- **Monotonicity of the `n`-th power quadratic form `Re ⟪f, T_β^n f⟫` of the reflection Gram operator:**
`Re ⟪f, T_β^(n+1) f⟫ ≤ Re ⟪f, T_β^n f⟫` for every `n : ℕ`. -/
theorem re_inner_transfer_pow_succ_self_le {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ (n + 1)) f⟫_ℂ).re ≤
      (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re := by
  rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq,
    re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq,
    pow_succ' (sqrtTransfer (N := N) ν hβ) n, ContinuousLinearMap.mul_apply]
  have hle :
      ‖sqrtTransfer ν hβ ((sqrtTransfer (N := N) ν hβ ^ n) f)‖ ≤
        ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ := by
    calc
      ‖sqrtTransfer ν hβ ((sqrtTransfer (N := N) ν hβ ^ n) f)‖ ≤
          ‖sqrtTransfer ν hβ‖ * ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ :=
        (sqrtTransfer ν hβ).le_opNorm _
      _ ≤ 1 * ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ :=
        mul_le_mul_of_nonneg_right (norm_sqrtTransfer_le_one ν hβ) (norm_nonneg _)
      _ = ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ := one_mul _
  exact pow_le_pow_left₀ (norm_nonneg _) hle 2

/-- **Consecutive three-power log-convexity of the `n`-th power quadratic form `Re ⟪f, T_β^n f⟫` of
the reflection Gram operator:**
`(Re ⟪f, T_β^(n+1) f⟫)² ≤ Re ⟪f, T_β^n f⟫ · Re ⟪f, T_β^(n+2) f⟫`. -/
theorem re_inner_transfer_pow_succ_self_sq_le {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ (n + 1)) f⟫_ℂ).re ^ 2 ≤
      (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re *
        (⟪f, (transfer (N := N) ν hβ ^ (n + 2)) f⟫_ℂ).re := by
  have hsplit : ⟪f, (transfer (N := N) ν hβ ^ (n + 1)) f⟫_ℂ =
      ⟪(sqrtTransfer (N := N) ν hβ ^ n) f, (sqrtTransfer (N := N) ν hβ ^ (n + 2)) f⟫_ℂ := by
    rw [inner_sqrtTransfer_pow_left, ← ContinuousLinearMap.mul_apply, ← pow_add]
    have hexp : n + (n + 2) = 2 * (n + 1) := by omega
    rw [hexp, sqrtTransfer_pow_two_mul]
  have hcs : (⟪f, (transfer (N := N) ν hβ ^ (n + 1)) f⟫_ℂ).re ≤
      ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ *
        ‖(sqrtTransfer (N := N) ν hβ ^ (n + 2)) f‖ := by
    rw [← norm_inner_transfer_pow_self_eq_re, hsplit]
    exact norm_inner_le_norm _ _
  rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq ν hβ n f,
    re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq ν hβ (n + 2) f, ← mul_pow]
  exact pow_le_pow_left₀ (re_inner_transfer_pow_self_nonneg ν hβ (n + 1) f) hcs 2

/-! ## Operator-power monotonicity, even-power log-convexity, and kernel stabilization

Iterating the $L^2$ contraction `‖sqrtTransfer ν hβ‖ ≤ 1` and the multi-power Cauchy–Schwarz
bound yields monotonicity of the $n$-th power quadratic form `Re ⟪f, T_β^n f⟫` of the reflection
Gram operator and of the norms `‖T_β^n f‖`, `‖S_β^n f‖` in the exponent `n : ℕ`, general even-power
log-convexity `(Re ⟪f, T_β^n f⟫)² ≤ ‖f‖² · Re ⟪f, T_β^(2n) f⟫`, and complete stabilization of the
null spaces `ker(T_β^(n+1)) = ker(T_β) = ker(S_β) = ker(S_β^(n+1))` for all `n : ℕ`. Here `T_β` is
the side-4 link-reflection Gram operator on `State N ν`, so `n` is an operator power rather than a
lattice time separation. -/

@[simp] theorem re_inner_transfer_pow_zero_self {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ 0) f⟫_ℂ).re = ‖f‖ ^ 2 := by
  rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq, pow_zero,
    ContinuousLinearMap.one_apply]

/-- **Monotonicity of the `n`-th power quadratic form of the reflection Gram operator:** for `m ≤ n`,
the `n`-th power quadratic form `Re ⟪f, T_β^n f⟫` is bounded above by the `m`-th power quadratic
form `Re ⟪f, T_β^m f⟫`. -/
theorem re_inner_transfer_pow_mono {β : ℝ} (hβ : 0 ≤ β) {m n : ℕ} (hmn : m ≤ n)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ≤
      (⟪f, (transfer (N := N) ν hβ ^ m) f⟫_ℂ).re := by
  induction hmn with
  | refl => exact le_rfl
  | @step k _ ih => exact (re_inner_transfer_pow_succ_self_le ν hβ k f).trans ih

/-- Every `n`-th power quadratic form `Re ⟪f, T_β^n f⟫` of the reflection Gram operator is bounded
by `‖f‖²`. -/
theorem re_inner_transfer_pow_self_le_norm_sq {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ≤ ‖f‖ ^ 2 := by
  rw [← re_inner_transfer_pow_zero_self ν hβ f]
  exact re_inner_transfer_pow_mono ν hβ (Nat.zero_le n) f

/-- Single-power $L^2$ norm contraction along powers of `sqrtTransfer ν hβ`. -/
theorem norm_sqrtTransfer_pow_apply_succ_le {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    ‖(sqrtTransfer (N := N) ν hβ ^ (n + 1)) f‖ ≤
      ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ := by
  rw [pow_succ', ContinuousLinearMap.mul_apply]
  exact (ContinuousLinearMap.le_opNorm _ _).trans
    (mul_le_of_le_one_left (norm_nonneg _) (norm_sqrtTransfer_le_one ν hβ))

/-- Power $L^2$ norm monotonicity for powers of `sqrtTransfer ν hβ`. -/
theorem norm_sqrtTransfer_pow_apply_mono {β : ℝ} (hβ : 0 ≤ β) {m n : ℕ} (hmn : m ≤ n)
    (f : State N ν) :
    ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ ≤
      ‖(sqrtTransfer (N := N) ν hβ ^ m) f‖ := by
  induction hmn with
  | refl => exact le_rfl
  | @step k _ ih => exact (norm_sqrtTransfer_pow_apply_succ_le ν hβ k f).trans ih

/-- Every power of `sqrtTransfer ν hβ` is an $L^2$ contraction on states. -/
theorem norm_sqrtTransfer_pow_apply_le_norm {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ ≤ ‖f‖ := by
  simpa using norm_sqrtTransfer_pow_apply_mono ν hβ (Nat.zero_le n) f

/-- For every `n : ℕ`, `‖T_β^n f‖ ≤ ‖S_β^n f‖`. -/
theorem norm_transfer_pow_apply_le_norm_sqrtTransfer_pow_apply {β : ℝ} (hβ : 0 ≤ β)
    (n : ℕ) (f : State N ν) :
    ‖(transfer (N := N) ν hβ ^ n) f‖ ≤ ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ := by
  rw [← sqrtTransfer_pow_two_mul]
  exact norm_sqrtTransfer_pow_apply_mono ν hβ (by omega : n ≤ 2 * n) f

/-- Single-power $L^2$ norm contraction along powers of `transfer ν hβ`. -/
theorem norm_transfer_pow_apply_succ_le {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    ‖(transfer (N := N) ν hβ ^ (n + 1)) f‖ ≤ ‖(transfer (N := N) ν hβ ^ n) f‖ := by
  rw [← sqrtTransfer_pow_two_mul, ← sqrtTransfer_pow_two_mul]
  exact norm_sqrtTransfer_pow_apply_mono ν hβ (by omega : 2 * n ≤ 2 * (n + 1)) f

/-- Power $L^2$ norm monotonicity for powers of `transfer ν hβ`. -/
theorem norm_transfer_pow_apply_mono {β : ℝ} (hβ : 0 ≤ β) {m n : ℕ} (hmn : m ≤ n)
    (f : State N ν) :
    ‖(transfer (N := N) ν hβ ^ n) f‖ ≤ ‖(transfer (N := N) ν hβ ^ m) f‖ := by
  induction hmn with
  | refl => exact le_rfl
  | @step k _ ih => exact (norm_transfer_pow_apply_succ_le ν hβ k f).trans ih

/-- Every power of `transfer ν hβ` is an $L^2$ contraction on states. -/
theorem norm_transfer_pow_apply_le_norm {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    ‖(transfer (N := N) ν hβ ^ n) f‖ ≤ ‖f‖ := by
  simpa using norm_transfer_pow_apply_mono ν hβ (Nat.zero_le n) f

/-- Cauchy–Schwarz bound `Re ⟪f, T_β^n f⟫ ≤ ‖f‖ · ‖T_β^n f‖` for the `n`-th power quadratic form of
the reflection Gram operator. -/
theorem re_inner_transfer_pow_self_le_norm_mul_norm_transfer_pow {β : ℝ} (hβ : 0 ≤ β)
    (n : ℕ) (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ≤
      ‖f‖ * ‖(transfer (N := N) ν hβ ^ n) f‖ := by
  simpa using re_inner_transfer_pow_add_self_le_norm_mul_norm ν hβ 0 n f

/-- **General even-power log-convexity of the reflection Gram operator:** for every `n : ℕ`,
`(Re ⟪f, T_β^n f⟫)² ≤ ‖f‖² · Re ⟪f, T_β^(2n) f⟫`. -/
theorem re_inner_transfer_pow_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two_mul
    {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ^ 2 ≤
      ‖f‖ ^ 2 * (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re := by
  have h := re_inner_transfer_pow_add_self_sq_le ν hβ 0 n f
  rwa [zero_add, mul_zero, re_inner_transfer_pow_zero_self] at h

/-- For every `n : ℕ`, `T_β^n f = 0` if and only if `S_β^n f = 0`. -/
theorem transfer_pow_apply_eq_zero_iff_sqrtTransfer_pow_apply_eq_zero
    {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    (transfer (N := N) ν hβ ^ n) f = 0 ↔ (sqrtTransfer (N := N) ν hβ ^ n) f = 0 := by
  constructor
  · intro h
    have hre : (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re = 0 := by simp [h]
    rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq] at hre
    exact norm_eq_zero.mp (sq_eq_zero_iff.mp hre)
  · intro h
    have hle := norm_transfer_pow_apply_le_norm_sqrtTransfer_pow_apply ν hβ n f
    rw [h, norm_zero] at hle
    exact norm_le_zero_iff.mp hle

/-- Halving step for the reflection Gram operator kernel: `(T_β^(2n)) f = 0` implies
`(T_β^n) f = 0`. -/
theorem transfer_pow_apply_eq_zero_of_two_mul_eq_zero {β : ℝ} (hβ : 0 ≤ β)
    {n : ℕ} {f : State N ν}
    (h : (transfer (N := N) ν hβ ^ (2 * n)) f = 0) :
    (transfer (N := N) ν hβ ^ n) f = 0 := by
  have hre : (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re = 0 := by simp [h]
  rw [re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq] at hre
  exact norm_eq_zero.mp (sq_eq_zero_iff.mp hre)

/-- Dyadic halving for the reflection Gram operator kernel: `(T_β^(2^k)) f = 0` implies
`T_β f = 0`. -/
theorem transfer_apply_eq_zero_of_two_pow_apply_eq_zero {β : ℝ} (hβ : 0 ≤ β) :
    ∀ (k : ℕ) {f : State N ν},
      (transfer (N := N) ν hβ ^ (2 ^ k)) f = 0 → transfer (N := N) ν hβ f = 0
  | 0, f, h => by simpa using h
  | k + 1, f, h => by
    apply transfer_apply_eq_zero_of_two_pow_apply_eq_zero hβ k
    apply transfer_pow_apply_eq_zero_of_two_mul_eq_zero ν hβ
    have hexp : 2 * 2 ^ k = 2 ^ (k + 1) := by ring
    rwa [hexp]

/-- **Kernel stabilization for positive powers of the reflection Gram operator `transfer`:**
since `transfer ν hβ` is self-adjoint and positive, `(transfer ν hβ ^ (n + 1)) f = 0` iff
`transfer ν hβ f = 0`. -/
theorem transfer_pow_succ_apply_eq_zero_iff {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    (transfer (N := N) ν hβ ^ (n + 1)) f = 0 ↔ transfer (N := N) ν hβ f = 0 := by
  constructor
  · intro h
    have hle : n + 1 ≤ 2 ^ (n + 1) := Nat.le_of_lt Nat.lt_two_pow_self
    have hnorm := norm_transfer_pow_apply_mono ν hβ hle f
    rw [h, norm_zero] at hnorm
    exact transfer_apply_eq_zero_of_two_pow_apply_eq_zero ν hβ (n + 1)
      (norm_le_zero_iff.mp hnorm)
  · intro h
    rw [pow_succ, ContinuousLinearMap.mul_apply, h, map_zero]

/-- **Kernel stabilization for positive powers of the positive square root `sqrtTransfer`:**
`(sqrtTransfer ν hβ ^ (n + 1)) f = 0` iff `sqrtTransfer ν hβ f = 0`. -/
theorem sqrtTransfer_pow_succ_apply_eq_zero_iff {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    (sqrtTransfer (N := N) ν hβ ^ (n + 1)) f = 0 ↔ sqrtTransfer (N := N) ν hβ f = 0 := by
  rw [← transfer_pow_apply_eq_zero_iff_sqrtTransfer_pow_apply_eq_zero,
    transfer_pow_succ_apply_eq_zero_iff,
    transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero]

/-! ## Orthogonal β = 0 mean/mean-zero projection decomposition and Rayleigh lower bounds

The projections `vacuumProj` and `fluctuationProj` (and `fluctuationTransfer` below) are defined
relative to `β = 0`: `vacuumProj ν := transfer ν (le_refl 0)` is the β = 0 rank-one orthogonal
projection onto the constant Haar unit state `unitState ν`, and `fluctuationProj ν := 1 - vacuumProj ν`
is the complementary orthogonal projection onto mean-zero states. At `β > 0`, `transfer ν hβ` is
defined without partition-function normalization, and nothing here shows that it maps `unitState ν`
into its own span, so `fluctuationTransfer` is taken as the compression to the β = 0 mean-zero
subspace; whether that subspace is invariant under `transfer ν hβ` at `β > 0` (which would make the
compression a restriction) is not decided here. What earlier
notes called a "projection gap" or "strong-coupling mass gap" at `β = 0` is simply idempotence of
the β = 0 rank-one projection (`T_0^(n+1) = vacuumProj ν` and `T_0^(n+1) (fluctuationProj ν f) = 0`).
For general `β ≥ 0`, log-convexity of the reflection Gram operator propagates any `n`-th power
Rayleigh lower bound `c * ‖f‖² ≤ Re ⟪f, T_β^n f⟫` (`c ≥ 0`) to the doubled-power bound
`c² * ‖f‖² ≤ Re ⟪f, T_β^(2n) f⟫`. -/

/-- The β = 0 rank-one orthogonal projection onto the constant state `unitState ν` in `State N ν`,
defined relative to `β = 0` as `transfer ν (le_refl 0)`. -/
def vacuumProj : State N ν →L[ℂ] State N ν :=
  transfer (N := N) ν (le_refl (0 : ℝ))

/-- The complementary orthogonal projection `1 - vacuumProj ν` onto states orthogonal to
`unitState ν` (defined relative to `β = 0`). -/
def fluctuationProj : State N ν →L[ℂ] State N ν :=
  1 - vacuumProj (N := N) ν

@[simp] theorem vacuumProj_add_fluctuationProj :
    vacuumProj (N := N) ν + fluctuationProj (N := N) ν = 1 := by
  unfold fluctuationProj
  abel

@[simp] theorem vacuumProj_apply_add_fluctuationProj_apply (f : State N ν) :
    vacuumProj ν f + fluctuationProj ν f = f := by
  rw [← ContinuousLinearMap.add_apply, vacuumProj_add_fluctuationProj,
    ContinuousLinearMap.one_apply]

/-- `vacuumProj ν` is idempotent on `State N ν`. -/
theorem vacuumProj_idempotent : IsIdempotentElem (vacuumProj (N := N) ν) :=
  transfer_zero_idempotent (N := N) ν

@[simp] theorem vacuumProj_mul_self :
    vacuumProj (N := N) ν * vacuumProj (N := N) ν = vacuumProj (N := N) ν :=
  vacuumProj_idempotent ν

/-- `fluctuationProj ν` is idempotent on `State N ν`. -/
theorem fluctuationProj_idempotent : IsIdempotentElem (fluctuationProj (N := N) ν) :=
  (vacuumProj_idempotent (N := N) ν).one_sub

@[simp] theorem fluctuationProj_mul_self :
    fluctuationProj (N := N) ν * fluctuationProj (N := N) ν = fluctuationProj (N := N) ν :=
  fluctuationProj_idempotent ν

@[simp] theorem vacuumProj_mul_fluctuationProj :
    vacuumProj (N := N) ν * fluctuationProj (N := N) ν = 0 := by
  unfold fluctuationProj
  rw [mul_sub, mul_one, vacuumProj_mul_self, sub_self]

@[simp] theorem fluctuationProj_mul_vacuumProj :
    fluctuationProj (N := N) ν * vacuumProj (N := N) ν = 0 := by
  unfold fluctuationProj
  rw [sub_mul, one_mul, vacuumProj_mul_self, sub_self]

theorem vacuumProj_isSelfAdjoint :
    IsSelfAdjoint (vacuumProj (N := N) ν) :=
  transfer_isSelfAdjoint ν (le_refl (0 : ℝ))

theorem fluctuationProj_isSelfAdjoint :
    IsSelfAdjoint (fluctuationProj (N := N) ν) :=
  (IsSelfAdjoint.one _).sub (vacuumProj_isSelfAdjoint ν)

theorem vacuumProj_adjoint_eq_self :
    (vacuumProj (N := N) ν).adjoint = vacuumProj (N := N) ν :=
  transfer_adjoint_eq_self ν (le_refl (0 : ℝ))

theorem fluctuationProj_adjoint_eq_self :
    (fluctuationProj (N := N) ν).adjoint = fluctuationProj (N := N) ν := by
  rw [← ContinuousLinearMap.star_eq_adjoint, (fluctuationProj_isSelfAdjoint ν).star_eq]

/-- The β = 0 constant-state projection `vacuumProj ν f` is orthogonal in $L^2$ to the mean-zero
projection `fluctuationProj ν g`. -/
@[simp] theorem inner_vacuumProj_fluctuationProj (f g : State N ν) :
    ⟪vacuumProj ν f, fluctuationProj ν g⟫_ℂ = 0 := by
  rw [← ContinuousLinearMap.adjoint_inner_right, vacuumProj_adjoint_eq_self,
    ← ContinuousLinearMap.mul_apply, vacuumProj_mul_fluctuationProj,
    ContinuousLinearMap.zero_apply, inner_zero_right]

/-- The mean-zero projection `fluctuationProj ν f` is orthogonal in $L^2$ to the β = 0
constant-state projection `vacuumProj ν g`. -/
@[simp] theorem inner_fluctuationProj_vacuumProj (f g : State N ν) :
    ⟪fluctuationProj ν f, vacuumProj ν g⟫_ℂ = 0 := by
  rw [← ContinuousLinearMap.adjoint_inner_right, fluctuationProj_adjoint_eq_self,
    ← ContinuousLinearMap.mul_apply, fluctuationProj_mul_vacuumProj,
    ContinuousLinearMap.zero_apply, inner_zero_right]

/-- **Pythagorean $L^2$ norm decomposition relative to the β = 0 projection:**
`‖f‖² = ‖vacuumProj ν f‖² + ‖fluctuationProj ν f‖²` for every state `f : State N ν`. -/
theorem norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq (f : State N ν) :
    ‖f‖ ^ 2 = ‖vacuumProj ν f‖ ^ 2 + ‖fluctuationProj ν f‖ ^ 2 := by
  have h := norm_add_sq (𝕜 := ℂ) (vacuumProj ν f) (fluctuationProj ν f)
  rw [vacuumProj_apply_add_fluctuationProj_apply, inner_vacuumProj_fluctuationProj,
    map_zero, mul_zero, add_zero] at h
  exact h

/-- Idempotence of the β = 0 rank-one projection: every positive power `n + 1` of
`transfer ν (le_refl 0)` equals `vacuumProj ν`. -/
@[simp] theorem transfer_zero_pow_succ_eq_vacuumProj :
    ∀ n : ℕ, transfer (N := N) ν (le_refl (0 : ℝ)) ^ (n + 1) = vacuumProj (N := N) ν
  | 0 => pow_one _
  | n + 1 => by
    rw [pow_succ, transfer_zero_pow_succ_eq_vacuumProj n]
    exact vacuumProj_mul_self ν

/-- By idempotence of the β = 0 rank-one projection, every positive power `n + 1` of
`transfer ν (le_refl 0)` annihilates `fluctuationProj ν f` (formerly described as a "projection gap"
or "strong-coupling mass gap"). -/
@[simp] theorem transfer_zero_pow_succ_fluctuationProj (n : ℕ) (f : State N ν) :
    (transfer (N := N) ν (le_refl (0 : ℝ)) ^ (n + 1)) (fluctuationProj ν f) = 0 := by
  rw [transfer_zero_pow_succ_eq_vacuumProj, ← ContinuousLinearMap.mul_apply,
    vacuumProj_mul_fluctuationProj, ContinuousLinearMap.zero_apply]

/-- At `β = 0`, the `(n + 1)`-th power quadratic form `Re ⟪f, T_0^(n+1) f⟫` of the reflection Gram
operator equals `‖vacuumProj ν f‖²` by idempotence of the β = 0 rank-one projection. -/
@[simp] theorem re_inner_transfer_zero_pow_succ_self_eq_norm_vacuumProj_sq
    (n : ℕ) (f : State N ν) :
    (⟪f, (transfer (N := N) ν (le_refl (0 : ℝ)) ^ (n + 1)) f⟫_ℂ).re =
      ‖vacuumProj ν f‖ ^ 2 := by
  rw [transfer_zero_pow_succ_eq_vacuumProj]
  change (⟪f, transfer ν (le_refl (0 : ℝ)) f⟫_ℂ).re = ‖vacuumProj ν f‖ ^ 2
  rw [re_inner_transfer_self_eq_norm_sqrtTransfer_sq, sqrtTransfer_zero_eq_transfer]
  rfl

/-- Cauchy–Schwarz inequality between the positive square root and the reflection Gram operator:
`‖sqrtTransfer ν hβ f‖² ≤ ‖f‖ · ‖transfer ν hβ f‖`. -/
theorem norm_sqrtTransfer_sq_le_norm_mul_norm_transfer {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ‖sqrtTransfer ν hβ f‖ ^ 2 ≤ ‖f‖ * ‖transfer ν hβ f‖ := by
  rw [← re_inner_transfer_self_eq_norm_sqrtTransfer_sq]
  exact re_inner_transfer_self_le_norm_mul_norm_transfer ν hβ f

/-- **Doubled-power Rayleigh lower bound from log-convexity of the reflection Gram operator:**
if `0 ≤ c` and `c * ‖f‖² ≤ Re ⟪f, T_β^n f⟫`, then `c² * ‖f‖² ≤ Re ⟪f, T_β^(2n) f⟫`. -/
theorem sq_mul_norm_sq_le_re_inner_transfer_pow_two_mul_of_le {β : ℝ} (hβ : 0 ≤ β)
    (n : ℕ) {c : ℝ} (hc0 : 0 ≤ c) {f : State N ν}
    (h : c * ‖f‖ ^ 2 ≤ (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re) :
    c ^ 2 * ‖f‖ ^ 2 ≤ (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re := by
  by_cases hf : f = 0
  · simp [hf]
  · have hpos : 0 < ‖f‖ ^ 2 := sq_pos_of_pos (norm_pos_iff.mpr hf)
    have h1 : (c * ‖f‖ ^ 2) ^ 2 ≤ (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ^ 2 :=
      pow_le_pow_left₀ (by positivity) h 2
    have h2 := re_inner_transfer_pow_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two_mul ν hβ n f
    have h3 : ‖f‖ ^ 2 * (c ^ 2 * ‖f‖ ^ 2) ≤
        ‖f‖ ^ 2 * (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re := by
      calc ‖f‖ ^ 2 * (c ^ 2 * ‖f‖ ^ 2)
          = (c * ‖f‖ ^ 2) ^ 2 := by ring
        _ ≤ (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ^ 2 := h1
        _ ≤ ‖f‖ ^ 2 * (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re := h2
    exact le_of_mul_le_mul_left h3 hpos

/-! ## Compression of the reflection Gram operator to the β = 0 mean-zero subspace

Expressing the β = 0 projection `vacuumProj ν` as the rank-one projection onto `unitState ν`
identifies `‖fluctuationProj ν f‖²` with the Haar variance `‖f‖² - ‖⟪unitState ν, f⟫_ℂ‖²`. The
operator `fluctuationTransfer ν hβ := fluctuationProj ν * transfer ν hβ * fluctuationProj ν` is the
compression of the reflection Gram operator to the β = 0 mean-zero subspace. `vacuumProj` and
`fluctuationProj` are defined relative to `β = 0`, and nothing here shows that `transfer ν hβ` maps
`unitState ν` into its own span at `β > 0`, so whether this compression is a restriction to an
invariant subspace at `β > 0` is not decided here. It is a
self-adjoint positive contraction that vanishes at `β = 0` by idempotence of the β = 0 rank-one
projection, annihilates `unitState ν`, and satisfies
`Re ⟪fluctuationProj ν f, T_β^n (fluctuationProj ν f)⟫ ≤ ‖f‖² - ‖⟪unitState ν, f⟫_ℂ‖²`. -/

theorem vacuumProj_eq_rankOne :
    vacuumProj (N := N) ν = InnerProductSpace.rankOne ℂ (unitState ν) (unitState ν) :=
  transfer_zero_eq_rankOne ν

theorem vacuumProj_apply (f : State N ν) :
    vacuumProj ν f = ⟪unitState ν, f⟫_ℂ • unitState ν := by
  rw [vacuumProj_eq_rankOne, InnerProductSpace.rankOne_apply]

@[simp] theorem norm_vacuumProj_apply (f : State N ν) :
    ‖vacuumProj ν f‖ = ‖⟪unitState ν, f⟫_ℂ‖ := by
  rw [vacuumProj_apply, norm_smul, norm_unitState, mul_one]

@[simp] theorem vacuumProj_unitState :
    vacuumProj (N := N) ν (unitState ν) = unitState ν := by
  rw [vacuumProj_apply, inner_self_eq_norm_sq_to_K, norm_unitState]
  simp

@[simp] theorem fluctuationProj_unitState :
    fluctuationProj (N := N) ν (unitState ν) = 0 := by
  simp [fluctuationProj]

@[simp] theorem inner_unitState_fluctuationProj (f : State N ν) :
    ⟪unitState ν, fluctuationProj ν f⟫_ℂ = 0 := by
  rw [← vacuumProj_unitState, inner_vacuumProj_fluctuationProj]

theorem vacuumProj_eq_zero_iff_inner_unitState_eq_zero (f : State N ν) :
    vacuumProj ν f = 0 ↔ ⟪unitState ν, f⟫_ℂ = 0 := by
  rw [← norm_eq_zero, norm_vacuumProj_apply, norm_eq_zero]

theorem fluctuationProj_eq_self_iff_inner_unitState_eq_zero (f : State N ν) :
    fluctuationProj ν f = f ↔ ⟪unitState ν, f⟫_ℂ = 0 := by
  rw [← vacuumProj_eq_zero_iff_inner_unitState_eq_zero, fluctuationProj,
    ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply, sub_eq_self]

/-- **Haar variance identity relative to `unitState ν`:** the squared norm of the β = 0 mean-zero
component `fluctuationProj ν f` equals `‖f‖² - ‖⟪unitState ν, f⟫_ℂ‖²`. -/
theorem norm_fluctuationProj_sq_eq_norm_sq_sub_norm_inner_unitState_sq (f : State N ν) :
    ‖fluctuationProj ν f‖ ^ 2 = ‖f‖ ^ 2 - ‖⟪unitState ν, f⟫_ℂ‖ ^ 2 := by
  have h1 := norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq ν f
  have h2 : ‖vacuumProj ν f‖ ^ 2 = ‖⟪unitState ν, f⟫_ℂ‖ ^ 2 := by
    rw [norm_vacuumProj_apply]
  linarith

theorem norm_vacuumProj_le (f : State N ν) :
    ‖vacuumProj ν f‖ ≤ ‖f‖ := by
  have h : ‖vacuumProj ν f‖ ^ 2 ≤ ‖f‖ ^ 2 := by
    linarith [norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq ν f,
      sq_nonneg ‖fluctuationProj ν f‖]
  exact (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp h

theorem norm_fluctuationProj_le (f : State N ν) :
    ‖fluctuationProj ν f‖ ≤ ‖f‖ := by
  have h : ‖fluctuationProj ν f‖ ^ 2 ≤ ‖f‖ ^ 2 := by
    linarith [norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq ν f,
      sq_nonneg ‖vacuumProj ν f‖]
  exact (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp h

/-- Compression of the reflection Gram operator `transfer ν hβ` to the β = 0 mean-zero subspace
`fluctuationProj ν`. `vacuumProj` and `fluctuationProj` are defined relative to `β = 0`, and
invariance of that subspace under `transfer ν hβ` at `β > 0` is not shown here, so this is not
shown to be a restriction to an invariant subspace at `β > 0`. -/
def fluctuationTransfer {β : ℝ} (hβ : 0 ≤ β) : State N ν →L[ℂ] State N ν :=
  fluctuationProj (N := N) ν * transfer (N := N) ν hβ * fluctuationProj (N := N) ν

@[simp] theorem fluctuationTransfer_apply {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    fluctuationTransfer ν hβ f =
      fluctuationProj ν (transfer ν hβ (fluctuationProj ν f)) := rfl

/-- At `β = 0`, the compression `fluctuationTransfer` vanishes identically by idempotence of the
β = 0 rank-one projection. -/
@[simp] theorem fluctuationTransfer_zero :
    fluctuationTransfer (N := N) ν (le_refl (0 : ℝ)) = 0 := by
  unfold fluctuationTransfer
  change fluctuationProj ν * vacuumProj ν * fluctuationProj ν = 0
  rw [fluctuationProj_mul_vacuumProj, zero_mul]

/-- The compression `fluctuationTransfer` annihilates the constant state `unitState ν` (which lies
in the kernel of the β = 0 projection `fluctuationProj ν`). -/
@[simp] theorem fluctuationTransfer_unitState {β : ℝ} (hβ : 0 ≤ β) :
    fluctuationTransfer (N := N) ν hβ (unitState ν) = 0 := by
  simp [fluctuationTransfer_apply]

/-- Symmetric `A† * A` factorization of `fluctuationTransfer ν hβ` through
`sqrtTransfer ν hβ * fluctuationProj ν`. -/
theorem fluctuationTransfer_eq_adjoint_mul {β : ℝ} (hβ : 0 ≤ β) :
    fluctuationTransfer (N := N) ν hβ =
      (sqrtTransfer ν hβ * fluctuationProj ν).adjoint *
        (sqrtTransfer ν hβ * fluctuationProj ν) := by
  rw [← ContinuousLinearMap.star_eq_adjoint, star_mul,
    ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.star_eq_adjoint,
    sqrtTransfer_adjoint_eq_self, fluctuationProj_adjoint_eq_self, mul_assoc,
    ← mul_assoc (sqrtTransfer ν hβ), sqrtTransfer_mul_self, ← mul_assoc]
  rfl

theorem fluctuationTransfer_adjoint_eq_self {β : ℝ} (hβ : 0 ≤ β) :
    (fluctuationTransfer (N := N) ν hβ).adjoint = fluctuationTransfer (N := N) ν hβ := by
  unfold fluctuationTransfer
  rw [← ContinuousLinearMap.star_eq_adjoint, star_mul, star_mul,
    ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.star_eq_adjoint,
    fluctuationProj_adjoint_eq_self, transfer_adjoint_eq_self, ← mul_assoc]

theorem inner_fluctuationTransfer_eq_inner_transfer_fluctuationProj {β : ℝ} (hβ : 0 ≤ β)
    (f g : State N ν) :
    ⟪f, fluctuationTransfer ν hβ g⟫_ℂ =
      ⟪fluctuationProj ν f, transfer ν hβ (fluctuationProj ν g)⟫_ℂ := by
  rw [fluctuationTransfer_apply, ← ContinuousLinearMap.adjoint_inner_left,
    fluctuationProj_adjoint_eq_self]

theorem re_inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq
    {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    (⟪f, fluctuationTransfer ν hβ f⟫_ℂ).re =
      ‖sqrtTransfer ν hβ (fluctuationProj ν f)‖ ^ 2 := by
  rw [inner_fluctuationTransfer_eq_inner_transfer_fluctuationProj,
    re_inner_transfer_self_eq_norm_sqrtTransfer_sq]

theorem re_inner_fluctuationTransfer_self_nonneg {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    0 ≤ (⟪f, fluctuationTransfer ν hβ f⟫_ℂ).re := by
  rw [re_inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq]
  exact sq_nonneg _

theorem re_inner_fluctuationTransfer_self_le_norm_fluctuationProj_sq {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, fluctuationTransfer ν hβ f⟫_ℂ).re ≤ ‖fluctuationProj ν f‖ ^ 2 := by
  rw [inner_fluctuationTransfer_eq_inner_transfer_fluctuationProj]
  exact re_inner_transfer_self_le_norm_sq ν hβ (fluctuationProj ν f)

/-- **Power quadratic-form bound on the β = 0 mean-zero projection:** for every power `n : ℕ` and
coupling `β ≥ 0`, the `n`-th power quadratic form
`Re ⟪fluctuationProj ν f, T_β^n (fluctuationProj ν f)⟫` of the reflection Gram operator is bounded
by `‖f‖² - ‖⟪unitState ν, f⟫_ℂ‖²`. -/
theorem re_inner_transfer_pow_fluctuationProj_le_sub_norm_inner_unitState_sq
    {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    (⟪fluctuationProj ν f, (transfer (N := N) ν hβ ^ n) (fluctuationProj ν f)⟫_ℂ).re ≤
      ‖f‖ ^ 2 - ‖⟪unitState ν, f⟫_ℂ‖ ^ 2 := by
  rw [← norm_fluctuationProj_sq_eq_norm_sq_sub_norm_inner_unitState_sq]
  exact re_inner_transfer_pow_self_le_norm_sq ν hβ n (fluctuationProj ν f)

/-- The compression `fluctuationTransfer` of the reflection Gram operator is nonnegative in the
Loewner order. -/
theorem fluctuationTransfer_nonneg {β : ℝ} (hβ : 0 ≤ β) :
    0 ≤ fluctuationTransfer (N := N) ν hβ := by
  rw [fluctuationTransfer_eq_adjoint_mul, ← ContinuousLinearMap.star_eq_adjoint]
  exact star_mul_self_nonneg (sqrtTransfer ν hβ * fluctuationProj ν)

/-- The compression `fluctuationTransfer` is a positive bounded operator on $L^2$. -/
theorem fluctuationTransfer_isPositive {β : ℝ} (hβ : 0 ≤ β) :
    (fluctuationTransfer (N := N) ν hβ).IsPositive :=
  ContinuousLinearMap.nonneg_iff_isPositive.mp (fluctuationTransfer_nonneg ν hβ)

/-- The compression `fluctuationTransfer` is self-adjoint. -/
theorem fluctuationTransfer_isSelfAdjoint {β : ℝ} (hβ : 0 ≤ β) :
    IsSelfAdjoint (fluctuationTransfer (N := N) ν hβ) :=
  (fluctuationTransfer_nonneg ν hβ).isSelfAdjoint

theorem inner_fluctuationTransfer_left {β : ℝ} (hβ : 0 ≤ β)
    (f g : State N ν) :
    ⟪fluctuationTransfer ν hβ f, g⟫_ℂ = ⟪f, fluctuationTransfer ν hβ g⟫_ℂ := by
  rw [← ContinuousLinearMap.adjoint_inner_right, fluctuationTransfer_adjoint_eq_self]

theorem inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq
    {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    ⟪f, fluctuationTransfer ν hβ f⟫_ℂ =
      ((‖sqrtTransfer ν hβ (fluctuationProj ν f)‖ : ℂ) ^ 2) := by
  rw [inner_fluctuationTransfer_eq_inner_transfer_fluctuationProj,
    inner_transfer_self_eq_norm_sqrtTransfer_sq]

@[simp] theorem im_inner_fluctuationTransfer_self_eq_zero {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, fluctuationTransfer ν hβ f⟫_ℂ).im = 0 := by
  rw [inner_fluctuationTransfer_eq_inner_transfer_fluctuationProj,
    im_inner_transfer_self_eq_zero]

@[simp] theorem vacuumProj_mul_fluctuationTransfer {β : ℝ} (hβ : 0 ≤ β) :
    vacuumProj (N := N) ν * fluctuationTransfer (N := N) ν hβ = 0 := by
  unfold fluctuationTransfer
  rw [← mul_assoc, ← mul_assoc, vacuumProj_mul_fluctuationProj, zero_mul, zero_mul]

@[simp] theorem fluctuationTransfer_mul_vacuumProj {β : ℝ} (hβ : 0 ≤ β) :
    fluctuationTransfer (N := N) ν hβ * vacuumProj (N := N) ν = 0 := by
  unfold fluctuationTransfer
  rw [mul_assoc, fluctuationProj_mul_vacuumProj, mul_zero]

@[simp] theorem fluctuationProj_mul_fluctuationTransfer {β : ℝ} (hβ : 0 ≤ β) :
    fluctuationProj (N := N) ν * fluctuationTransfer (N := N) ν hβ =
      fluctuationTransfer (N := N) ν hβ := by
  unfold fluctuationTransfer
  rw [← mul_assoc, ← mul_assoc, fluctuationProj_mul_self]

@[simp] theorem fluctuationTransfer_mul_fluctuationProj {β : ℝ} (hβ : 0 ≤ β) :
    fluctuationTransfer (N := N) ν hβ * fluctuationProj (N := N) ν =
      fluctuationTransfer (N := N) ν hβ := by
  unfold fluctuationTransfer
  rw [mul_assoc, fluctuationProj_mul_self]

@[simp] theorem vacuumProj_fluctuationTransfer_apply {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    vacuumProj ν (fluctuationTransfer ν hβ f) = 0 := by
  rw [← ContinuousLinearMap.mul_apply, vacuumProj_mul_fluctuationTransfer,
    ContinuousLinearMap.zero_apply]

@[simp] theorem fluctuationProj_fluctuationTransfer_apply {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    fluctuationProj ν (fluctuationTransfer ν hβ f) = fluctuationTransfer ν hβ f := by
  rw [← ContinuousLinearMap.mul_apply, fluctuationProj_mul_fluctuationTransfer]

@[simp] theorem inner_unitState_fluctuationTransfer {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ⟪unitState ν, fluctuationTransfer ν hβ f⟫_ℂ = 0 := by
  rw [fluctuationTransfer_apply, inner_unitState_fluctuationProj]

theorem norm_fluctuationTransfer_apply_le_norm_sqrtTransfer_fluctuationProj
    {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    ‖fluctuationTransfer ν hβ f‖ ≤ ‖sqrtTransfer ν hβ (fluctuationProj ν f)‖ := by
  calc
    ‖fluctuationTransfer ν hβ f‖
      = ‖fluctuationProj ν (transfer ν hβ (fluctuationProj ν f))‖ := rfl
    _ ≤ ‖transfer ν hβ (fluctuationProj ν f)‖ := norm_fluctuationProj_le ν _
    _ ≤ ‖sqrtTransfer ν hβ (fluctuationProj ν f)‖ :=
        norm_transfer_apply_le_norm_sqrtTransfer_apply ν hβ _

theorem norm_fluctuationTransfer_apply_le_norm_fluctuationProj
    {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    ‖fluctuationTransfer ν hβ f‖ ≤ ‖fluctuationProj ν f‖ := by
  calc
    ‖fluctuationTransfer ν hβ f‖
      ≤ ‖sqrtTransfer ν hβ (fluctuationProj ν f)‖ :=
        norm_fluctuationTransfer_apply_le_norm_sqrtTransfer_fluctuationProj ν hβ f
    _ = ‖(sqrtTransfer ν hβ ^ 1) (fluctuationProj ν f)‖ := by rw [pow_one]
    _ ≤ ‖fluctuationProj ν f‖ := norm_sqrtTransfer_pow_apply_le_norm ν hβ 1 _

theorem norm_fluctuationTransfer_apply_le_norm {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ‖fluctuationTransfer ν hβ f‖ ≤ ‖f‖ :=
  (norm_fluctuationTransfer_apply_le_norm_fluctuationProj ν hβ f).trans
    (norm_fluctuationProj_le ν f)

/-- The compression `fluctuationTransfer` is an $L^2$ contraction (`‖fluctuationTransfer‖ ≤ 1`). -/
theorem norm_fluctuationTransfer_le_one {β : ℝ} (hβ : 0 ≤ β) :
    ‖fluctuationTransfer (N := N) ν hβ‖ ≤ 1 :=
  ContinuousLinearMap.opNorm_le_bound _ zero_le_one (fun f => by
    simpa only [one_mul] using norm_fluctuationTransfer_apply_le_norm ν hβ f)

/-- **Nullspace characterization of the compression `fluctuationTransfer`:**
`fluctuationTransfer ν hβ f = 0` if and only if `sqrtTransfer ν hβ (fluctuationProj ν f) = 0`. -/
theorem fluctuationTransfer_apply_eq_zero_iff_sqrtTransfer_fluctuationProj_eq_zero
    {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    fluctuationTransfer ν hβ f = 0 ↔
      sqrtTransfer ν hβ (fluctuationProj ν f) = 0 := by
  constructor
  · intro hf
    have hre := re_inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq ν hβ f
    rw [hf, inner_zero_right, Complex.zero_re] at hre
    exact norm_eq_zero.mp (sq_eq_zero_iff.mp hre.symm)
  · intro hsqrt
    have htr : transfer ν hβ (fluctuationProj ν f) = 0 :=
      (transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero ν hβ _).mpr hsqrt
    rw [fluctuationTransfer_apply, htr, map_zero]

/-- **Nullspace equivalence of `fluctuationTransfer` with `transfer` on `fluctuationProj`:**
compressing `transfer ν hβ (fluctuationProj ν f)` by `fluctuationProj ν` has the same kernel as
`transfer ν hβ` on `fluctuationProj ν f` (`fluctuationTransfer ν hβ f = 0 ↔ transfer ν hβ (fluctuationProj ν f) = 0`).
Since invariance of the mean-zero subspace under `transfer ν hβ` is not shown at `β > 0`, nothing
here identifies `(fluctuationTransfer ν hβ)^n` with
`fluctuationProj ν * (transfer ν hβ)^n * fluctuationProj ν` for `n ≥ 2` at `β > 0`. At `n = 1` the
two agree by definition, and at `β = 0` both vanish for every `n ≥ 1` (`fluctuationTransfer_zero`,
`transfer_zero_pow_succ_fluctuationProj`). -/
theorem fluctuationTransfer_apply_eq_zero_iff_transfer_fluctuationProj_eq_zero
    {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    fluctuationTransfer ν hβ f = 0 ↔
      transfer ν hβ (fluctuationProj ν f) = 0 := by
  rw [fluctuationTransfer_apply_eq_zero_iff_sqrtTransfer_fluctuationProj_eq_zero,
    transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero]

theorem inner_fluctuationTransfer_pow_left {β : ℝ} (hβ : 0 ≤ β)
    (n : ℕ) (f g : State N ν) :
    ⟪(fluctuationTransfer (N := N) ν hβ ^ n) f, g⟫_ℂ =
      ⟪f, (fluctuationTransfer (N := N) ν hβ ^ n) g⟫_ℂ := by
  induction n generalizing f g with
  | zero => simp
  | succ k ih =>
    rw [pow_succ', ContinuousLinearMap.mul_apply, inner_fluctuationTransfer_left, ih,
      ← ContinuousLinearMap.mul_apply, ← pow_succ', ← pow_succ]

theorem inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq
    {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    ⟪f, (fluctuationTransfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ =
      ((‖(fluctuationTransfer (N := N) ν hβ ^ n) f‖ : ℂ) ^ 2) := by
  have h2n : 2 * n = n + n := Nat.two_mul n
  rw [h2n, pow_add, ContinuousLinearMap.mul_apply,
    ← inner_fluctuationTransfer_pow_left, inner_self_eq_norm_sq_to_K]
  rfl

theorem re_inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq
    {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    (⟪f, (fluctuationTransfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re =
      ‖(fluctuationTransfer (N := N) ν hβ ^ n) f‖ ^ 2 := by
  rw [inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq, sq,
    ← Complex.ofReal_mul, Complex.ofReal_re, ← sq]

theorem re_inner_fluctuationTransfer_pow_two_mul_self_nonneg
    {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    0 ≤ (⟪f, (fluctuationTransfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re := by
  rw [re_inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq]
  exact sq_nonneg _

theorem norm_fluctuationTransfer_pow_apply_succ_le {β : ℝ} (hβ : 0 ≤ β)
    (n : ℕ) (f : State N ν) :
    ‖(fluctuationTransfer (N := N) ν hβ ^ (n + 1)) f‖ ≤
      ‖(fluctuationTransfer (N := N) ν hβ ^ n) f‖ := by
  rw [pow_succ', ContinuousLinearMap.mul_apply]
  exact norm_fluctuationTransfer_apply_le_norm ν hβ _

#check sqrtTransfer
#check transfer_eq_adjoint_mul_sqrtTransfer
#check sqrtTransfer_unique
#check inner_transfer_self_eq_norm_sqrtTransfer_sq
#check re_inner_transfer_self_eq_norm_sqrtTransfer_sq
#check transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero
#check norm_transfer_apply_le_norm_sqrtTransfer_apply
#check sqrtTransfer_pow_two_mul
#check inner_transfer_eq_inner_sqrtTransfer
#check im_inner_transfer_self_eq_zero
#check norm_inner_transfer_le_mul_norm_sqrtTransfer
#check norm_inner_transfer_sq_le_re_inner_mul_re_inner
#check sqrtTransfer_comm_transfer
#check sqrtTransfer_pow_two_mul_add_one
#check sqrtTransfer_adjoint_eq_self
#check transfer_adjoint_eq_self
#check inner_sqrtTransfer_left
#check inner_transfer_left
#check inner_transfer_pow_two_self_eq_norm_transfer_sq
#check re_inner_transfer_pow_two_self_eq_norm_transfer_sq
#check norm_inner_transfer_self_eq_re_inner_transfer_self
#check re_inner_transfer_self_le_norm_mul_norm_transfer
#check re_inner_transfer_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two
#check re_inner_transfer_self_le_norm_sq
#check re_inner_transfer_pow_two_self_le_re_inner_transfer_self
#check inner_sqrtTransfer_pow_left
#check inner_transfer_pow_left
#check inner_transfer_pow_eq_inner_sqrtTransfer_pow
#check inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq
#check re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq
#check re_inner_transfer_pow_self_nonneg
#check norm_inner_transfer_pow_self_eq_re
#check re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq
#check inner_transfer_pow_add_self_eq_inner_transfer_pow
#check re_inner_transfer_pow_add_self_le_norm_mul_norm
#check re_inner_transfer_pow_add_self_sq_le
#check re_inner_transfer_pow_succ_self_le
#check re_inner_transfer_pow_succ_self_sq_le
#check re_inner_transfer_pow_zero_self
#check re_inner_transfer_pow_mono
#check re_inner_transfer_pow_self_le_norm_sq
#check norm_sqrtTransfer_pow_apply_succ_le
#check norm_sqrtTransfer_pow_apply_mono
#check norm_sqrtTransfer_pow_apply_le_norm
#check norm_transfer_pow_apply_le_norm_sqrtTransfer_pow_apply
#check norm_transfer_pow_apply_succ_le
#check norm_transfer_pow_apply_mono
#check norm_transfer_pow_apply_le_norm
#check re_inner_transfer_pow_self_le_norm_mul_norm_transfer_pow
#check re_inner_transfer_pow_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two_mul
#check transfer_pow_apply_eq_zero_iff_sqrtTransfer_pow_apply_eq_zero
#check transfer_pow_apply_eq_zero_of_two_mul_eq_zero
#check transfer_apply_eq_zero_of_two_pow_apply_eq_zero
#check transfer_pow_succ_apply_eq_zero_iff
#check sqrtTransfer_pow_succ_apply_eq_zero_iff
#check vacuumProj
#check fluctuationProj
#check vacuumProj_idempotent
#check fluctuationProj_idempotent
#check inner_vacuumProj_fluctuationProj
#check norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq
#check transfer_zero_pow_succ_eq_vacuumProj
#check transfer_zero_pow_succ_fluctuationProj
#check re_inner_transfer_zero_pow_succ_self_eq_norm_vacuumProj_sq
#check norm_sqrtTransfer_sq_le_norm_mul_norm_transfer
#check sq_mul_norm_sq_le_re_inner_transfer_pow_two_mul_of_le
#check fluctuationTransfer
#check fluctuationTransfer_zero
#check norm_fluctuationProj_sq_eq_norm_sq_sub_norm_inner_unitState_sq
#check re_inner_transfer_pow_fluctuationProj_le_sub_norm_inner_unitState_sq
#check fluctuationTransfer_isPositive
#check norm_fluctuationTransfer_le_one
#check fluctuationTransfer_apply_eq_zero_iff_transfer_fluctuationProj_eq_zero
#check re_inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq

-- Concrete SU(2) instances. The β = 1 examples instantiate general-β theorems and do not
-- separate β = 1 from β = 0. The β = 0 examples show that the bound `‖sqrtTransfer‖ ≤ 1` is
-- attained, that `-transfer ν (le_refl 0)` is not positive (with `neg_transfer_zero_mul_self`,
-- this shows the positivity premise of `sqrtTransfer_unique` is needed), that `T_0^(n+1)`
-- annihilates mean-zero states, and that `fluctuationTransfer` vanishes at β = 0. One more
-- example checks the split `‖f‖² = ‖vacuumProj ν f‖² + ‖fluctuationProj ν f‖²`.
example : (sqrtTransfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num)).IsPositive :=
  sqrtTransfer_isPositive (0 : Fin 4) (by norm_num)

example : ‖sqrtTransfer (N := 2) (0 : Fin 4) (show 0 ≤ (0 : ℝ) by norm_num)‖ = 1 :=
  norm_sqrtTransfer_zero (0 : Fin 4)

example : ¬(-transfer (N := 2) (0 : Fin 4) (show 0 ≤ (0 : ℝ) by norm_num)).IsPositive :=
  neg_transfer_zero_not_isPositive (0 : Fin 4)

example (f : State 2 (0 : Fin 4)) :
    (⟪f, transfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) f⟫_ℂ).re =
      ‖sqrtTransfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) f‖ ^ 2 :=
  re_inner_transfer_self_eq_norm_sqrtTransfer_sq (0 : Fin 4) (by norm_num) f

example : sqrtTransfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ 6 =
    transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ 3 :=
  sqrtTransfer_pow_two_mul (0 : Fin 4) (by norm_num) 3

example (f g : State 2 (0 : Fin 4)) :
    ‖⟪f, transfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) g⟫_ℂ‖ ^ 2 ≤
      (⟪f, transfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) f⟫_ℂ).re *
        (⟪g, transfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) g⟫_ℂ).re :=
  norm_inner_transfer_sq_le_re_inner_mul_re_inner (0 : Fin 4) (by norm_num) f g

example (f : State 2 (0 : Fin 4)) :
    (⟪f, transfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) f⟫_ℂ).re ^ 2 ≤
      ‖f‖ ^ 2 * (⟪f, (transfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ 2) f⟫_ℂ).re :=
  re_inner_transfer_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two (0 : Fin 4) (by norm_num) f

example (f : State 2 (0 : Fin 4)) :
    (⟪f, (transfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ 2) f⟫_ℂ).re ≤
      (⟪f, transfer (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) f⟫_ℂ).re :=
  re_inner_transfer_pow_two_self_le_re_inner_transfer_self (0 : Fin 4) (by norm_num) f

example (n m : ℕ) (f : State 2 (0 : Fin 4)) :
    (⟪f, (transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ (n + m)) f⟫_ℂ).re ^ 2 ≤
      (⟪f, (transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ (2 * n)) f⟫_ℂ).re *
        (⟪f, (transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ (2 * m)) f⟫_ℂ).re :=
  re_inner_transfer_pow_add_self_sq_le (0 : Fin 4) (by norm_num) n m f

example (n : ℕ) (f : State 2 (0 : Fin 4)) :
    (⟪f, (transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ (n + 1)) f⟫_ℂ).re ^ 2 ≤
      (⟪f, (transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ n) f⟫_ℂ).re *
        (⟪f, (transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ (n + 2)) f⟫_ℂ).re :=
  re_inner_transfer_pow_succ_self_sq_le (0 : Fin 4) (by norm_num) n f

example (n : ℕ) (f : State 2 (0 : Fin 4)) :
    (transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) ^ (n + 1)) f = 0 ↔
      transfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num) f = 0 :=
  transfer_pow_succ_apply_eq_zero_iff (0 : Fin 4) (by norm_num) n f

example (f : State 2 (0 : Fin 4)) :
    ‖f‖ ^ 2 = ‖vacuumProj (0 : Fin 4) f‖ ^ 2 + ‖fluctuationProj (0 : Fin 4) f‖ ^ 2 :=
  norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq (0 : Fin 4) f

example (n : ℕ) (f : State 2 (0 : Fin 4)) :
    (transfer (N := 2) (0 : Fin 4) (le_refl (0 : ℝ)) ^ (n + 1)) (fluctuationProj (0 : Fin 4) f) = 0 :=
  transfer_zero_pow_succ_fluctuationProj (0 : Fin 4) n f

example : fluctuationTransfer (N := 2) (0 : Fin 4) (le_refl (0 : ℝ)) = 0 :=
  fluctuationTransfer_zero (0 : Fin 4)

example : (fluctuationTransfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num)).IsPositive :=
  fluctuationTransfer_isPositive (0 : Fin 4) (by norm_num)

example : ‖fluctuationTransfer (N := 2) (0 : Fin 4) (show 0 ≤ (1 : ℝ) by norm_num)‖ ≤ 1 :=
  norm_fluctuationTransfer_le_one (0 : Fin 4) (by norm_num)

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
assert_pure_kernel inner_transfer_self_eq_norm_sqrtTransfer_sq
assert_pure_kernel re_inner_transfer_self_eq_norm_sqrtTransfer_sq
assert_pure_kernel transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero
assert_pure_kernel norm_transfer_apply_le_norm_sqrtTransfer_apply
assert_pure_kernel sqrtTransfer_pow_two_mul
assert_pure_kernel inner_transfer_eq_inner_sqrtTransfer
assert_pure_kernel im_inner_transfer_self_eq_zero
assert_pure_kernel norm_inner_transfer_le_mul_norm_sqrtTransfer
assert_pure_kernel norm_inner_transfer_sq_le_re_inner_mul_re_inner
assert_pure_kernel sqrtTransfer_comm_transfer
assert_pure_kernel sqrtTransfer_pow_two_mul_add_one
assert_pure_kernel sqrtTransfer_adjoint_eq_self
assert_pure_kernel transfer_adjoint_eq_self
assert_pure_kernel inner_sqrtTransfer_left
assert_pure_kernel inner_transfer_left
assert_pure_kernel inner_transfer_pow_two_self_eq_norm_transfer_sq
assert_pure_kernel re_inner_transfer_pow_two_self_eq_norm_transfer_sq
assert_pure_kernel norm_inner_transfer_self_eq_re_inner_transfer_self
assert_pure_kernel re_inner_transfer_self_le_norm_mul_norm_transfer
assert_pure_kernel re_inner_transfer_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two
assert_pure_kernel re_inner_transfer_self_le_norm_sq
assert_pure_kernel re_inner_transfer_pow_two_self_le_re_inner_transfer_self
assert_pure_kernel inner_sqrtTransfer_pow_left
assert_pure_kernel inner_transfer_pow_left
assert_pure_kernel inner_transfer_pow_eq_inner_sqrtTransfer_pow
assert_pure_kernel inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq
assert_pure_kernel re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq
assert_pure_kernel re_inner_transfer_pow_self_nonneg
assert_pure_kernel norm_inner_transfer_pow_self_eq_re
assert_pure_kernel re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq
assert_pure_kernel inner_transfer_pow_add_self_eq_inner_transfer_pow
assert_pure_kernel re_inner_transfer_pow_add_self_le_norm_mul_norm
assert_pure_kernel re_inner_transfer_pow_add_self_sq_le
assert_pure_kernel re_inner_transfer_pow_succ_self_le
assert_pure_kernel re_inner_transfer_pow_succ_self_sq_le
assert_pure_kernel re_inner_transfer_pow_zero_self
assert_pure_kernel re_inner_transfer_pow_mono
assert_pure_kernel re_inner_transfer_pow_self_le_norm_sq
assert_pure_kernel norm_sqrtTransfer_pow_apply_succ_le
assert_pure_kernel norm_sqrtTransfer_pow_apply_mono
assert_pure_kernel norm_sqrtTransfer_pow_apply_le_norm
assert_pure_kernel norm_transfer_pow_apply_le_norm_sqrtTransfer_pow_apply
assert_pure_kernel norm_transfer_pow_apply_succ_le
assert_pure_kernel norm_transfer_pow_apply_mono
assert_pure_kernel norm_transfer_pow_apply_le_norm
assert_pure_kernel re_inner_transfer_pow_self_le_norm_mul_norm_transfer_pow
assert_pure_kernel re_inner_transfer_pow_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two_mul
assert_pure_kernel transfer_pow_apply_eq_zero_iff_sqrtTransfer_pow_apply_eq_zero
assert_pure_kernel transfer_pow_apply_eq_zero_of_two_mul_eq_zero
assert_pure_kernel transfer_apply_eq_zero_of_two_pow_apply_eq_zero
assert_pure_kernel transfer_pow_succ_apply_eq_zero_iff
assert_pure_kernel sqrtTransfer_pow_succ_apply_eq_zero_iff
assert_pure_kernel vacuumProj
assert_pure_kernel fluctuationProj
assert_pure_kernel vacuumProj_add_fluctuationProj
assert_pure_kernel vacuumProj_apply_add_fluctuationProj_apply
assert_pure_kernel vacuumProj_idempotent
assert_pure_kernel vacuumProj_mul_self
assert_pure_kernel fluctuationProj_idempotent
assert_pure_kernel fluctuationProj_mul_self
assert_pure_kernel vacuumProj_mul_fluctuationProj
assert_pure_kernel fluctuationProj_mul_vacuumProj
assert_pure_kernel vacuumProj_isSelfAdjoint
assert_pure_kernel fluctuationProj_isSelfAdjoint
assert_pure_kernel vacuumProj_adjoint_eq_self
assert_pure_kernel fluctuationProj_adjoint_eq_self
assert_pure_kernel inner_vacuumProj_fluctuationProj
assert_pure_kernel inner_fluctuationProj_vacuumProj
assert_pure_kernel norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq
assert_pure_kernel transfer_zero_pow_succ_eq_vacuumProj
assert_pure_kernel transfer_zero_pow_succ_fluctuationProj
assert_pure_kernel re_inner_transfer_zero_pow_succ_self_eq_norm_vacuumProj_sq
assert_pure_kernel norm_sqrtTransfer_sq_le_norm_mul_norm_transfer
assert_pure_kernel sq_mul_norm_sq_le_re_inner_transfer_pow_two_mul_of_le
assert_pure_kernel vacuumProj_eq_rankOne
assert_pure_kernel vacuumProj_apply
assert_pure_kernel norm_vacuumProj_apply
assert_pure_kernel vacuumProj_unitState
assert_pure_kernel fluctuationProj_unitState
assert_pure_kernel inner_unitState_fluctuationProj
assert_pure_kernel vacuumProj_eq_zero_iff_inner_unitState_eq_zero
assert_pure_kernel fluctuationProj_eq_self_iff_inner_unitState_eq_zero
assert_pure_kernel norm_fluctuationProj_sq_eq_norm_sq_sub_norm_inner_unitState_sq
assert_pure_kernel norm_vacuumProj_le
assert_pure_kernel norm_fluctuationProj_le
assert_pure_kernel fluctuationTransfer
assert_pure_kernel fluctuationTransfer_apply
assert_pure_kernel fluctuationTransfer_zero
assert_pure_kernel fluctuationTransfer_unitState
assert_pure_kernel fluctuationTransfer_eq_adjoint_mul
assert_pure_kernel fluctuationTransfer_adjoint_eq_self
assert_pure_kernel inner_fluctuationTransfer_eq_inner_transfer_fluctuationProj
assert_pure_kernel re_inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq
assert_pure_kernel re_inner_fluctuationTransfer_self_nonneg
assert_pure_kernel re_inner_fluctuationTransfer_self_le_norm_fluctuationProj_sq
assert_pure_kernel re_inner_transfer_pow_fluctuationProj_le_sub_norm_inner_unitState_sq
assert_pure_kernel fluctuationTransfer_nonneg
assert_pure_kernel fluctuationTransfer_isPositive
assert_pure_kernel fluctuationTransfer_isSelfAdjoint
assert_pure_kernel inner_fluctuationTransfer_left
assert_pure_kernel inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq
assert_pure_kernel im_inner_fluctuationTransfer_self_eq_zero
assert_pure_kernel vacuumProj_mul_fluctuationTransfer
assert_pure_kernel fluctuationTransfer_mul_vacuumProj
assert_pure_kernel fluctuationProj_mul_fluctuationTransfer
assert_pure_kernel fluctuationTransfer_mul_fluctuationProj
assert_pure_kernel vacuumProj_fluctuationTransfer_apply
assert_pure_kernel fluctuationProj_fluctuationTransfer_apply
assert_pure_kernel inner_unitState_fluctuationTransfer
assert_pure_kernel norm_fluctuationTransfer_apply_le_norm_sqrtTransfer_fluctuationProj
assert_pure_kernel norm_fluctuationTransfer_apply_le_norm_fluctuationProj
assert_pure_kernel norm_fluctuationTransfer_apply_le_norm
assert_pure_kernel norm_fluctuationTransfer_le_one
assert_pure_kernel fluctuationTransfer_apply_eq_zero_iff_sqrtTransfer_fluctuationProj_eq_zero
assert_pure_kernel fluctuationTransfer_apply_eq_zero_iff_transfer_fluctuationProj_eq_zero
assert_pure_kernel inner_fluctuationTransfer_pow_left
assert_pure_kernel inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq
assert_pure_kernel re_inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq
assert_pure_kernel re_inner_fluctuationTransfer_pow_two_mul_self_nonneg
assert_pure_kernel norm_fluctuationTransfer_pow_apply_succ_le
assert_no_sorry sqrtTransfer
assert_no_sorry transfer_eq_adjoint_mul_sqrtTransfer
assert_no_sorry sqrtTransfer_unique
assert_no_sorry inner_transfer_self_eq_norm_sqrtTransfer_sq
assert_no_sorry re_inner_transfer_self_eq_norm_sqrtTransfer_sq
assert_no_sorry transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero
assert_no_sorry norm_transfer_apply_le_norm_sqrtTransfer_apply
assert_no_sorry sqrtTransfer_pow_two_mul
assert_no_sorry inner_transfer_eq_inner_sqrtTransfer
assert_no_sorry im_inner_transfer_self_eq_zero
assert_no_sorry norm_inner_transfer_le_mul_norm_sqrtTransfer
assert_no_sorry norm_inner_transfer_sq_le_re_inner_mul_re_inner
assert_no_sorry sqrtTransfer_comm_transfer
assert_no_sorry sqrtTransfer_pow_two_mul_add_one
assert_no_sorry sqrtTransfer_adjoint_eq_self
assert_no_sorry transfer_adjoint_eq_self
assert_no_sorry inner_sqrtTransfer_left
assert_no_sorry inner_transfer_left
assert_no_sorry inner_transfer_pow_two_self_eq_norm_transfer_sq
assert_no_sorry re_inner_transfer_pow_two_self_eq_norm_transfer_sq
assert_no_sorry norm_inner_transfer_self_eq_re_inner_transfer_self
assert_no_sorry re_inner_transfer_self_le_norm_mul_norm_transfer
assert_no_sorry re_inner_transfer_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two
assert_no_sorry re_inner_transfer_self_le_norm_sq
assert_no_sorry re_inner_transfer_pow_two_self_le_re_inner_transfer_self
assert_no_sorry inner_sqrtTransfer_pow_left
assert_no_sorry inner_transfer_pow_left
assert_no_sorry inner_transfer_pow_eq_inner_sqrtTransfer_pow
assert_no_sorry inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq
assert_no_sorry re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq
assert_no_sorry re_inner_transfer_pow_self_nonneg
assert_no_sorry norm_inner_transfer_pow_self_eq_re
assert_no_sorry re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq
assert_no_sorry inner_transfer_pow_add_self_eq_inner_transfer_pow
assert_no_sorry re_inner_transfer_pow_add_self_le_norm_mul_norm
assert_no_sorry re_inner_transfer_pow_add_self_sq_le
assert_no_sorry re_inner_transfer_pow_succ_self_le
assert_no_sorry re_inner_transfer_pow_succ_self_sq_le
assert_no_sorry re_inner_transfer_pow_zero_self
assert_no_sorry re_inner_transfer_pow_mono
assert_no_sorry re_inner_transfer_pow_self_le_norm_sq
assert_no_sorry norm_sqrtTransfer_pow_apply_succ_le
assert_no_sorry norm_sqrtTransfer_pow_apply_mono
assert_no_sorry norm_sqrtTransfer_pow_apply_le_norm
assert_no_sorry norm_transfer_pow_apply_le_norm_sqrtTransfer_pow_apply
assert_no_sorry norm_transfer_pow_apply_succ_le
assert_no_sorry norm_transfer_pow_apply_mono
assert_no_sorry norm_transfer_pow_apply_le_norm
assert_no_sorry re_inner_transfer_pow_self_le_norm_mul_norm_transfer_pow
assert_no_sorry re_inner_transfer_pow_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two_mul
assert_no_sorry transfer_pow_apply_eq_zero_iff_sqrtTransfer_pow_apply_eq_zero
assert_no_sorry transfer_pow_apply_eq_zero_of_two_mul_eq_zero
assert_no_sorry transfer_apply_eq_zero_of_two_pow_apply_eq_zero
assert_no_sorry transfer_pow_succ_apply_eq_zero_iff
assert_no_sorry sqrtTransfer_pow_succ_apply_eq_zero_iff
assert_no_sorry vacuumProj
assert_no_sorry fluctuationProj
assert_no_sorry vacuumProj_add_fluctuationProj
assert_no_sorry vacuumProj_apply_add_fluctuationProj_apply
assert_no_sorry vacuumProj_idempotent
assert_no_sorry vacuumProj_mul_self
assert_no_sorry fluctuationProj_idempotent
assert_no_sorry fluctuationProj_mul_self
assert_no_sorry vacuumProj_mul_fluctuationProj
assert_no_sorry fluctuationProj_mul_vacuumProj
assert_no_sorry vacuumProj_isSelfAdjoint
assert_no_sorry fluctuationProj_isSelfAdjoint
assert_no_sorry vacuumProj_adjoint_eq_self
assert_no_sorry fluctuationProj_adjoint_eq_self
assert_no_sorry inner_vacuumProj_fluctuationProj
assert_no_sorry inner_fluctuationProj_vacuumProj
assert_no_sorry norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq
assert_no_sorry transfer_zero_pow_succ_eq_vacuumProj
assert_no_sorry transfer_zero_pow_succ_fluctuationProj
assert_no_sorry re_inner_transfer_zero_pow_succ_self_eq_norm_vacuumProj_sq
assert_no_sorry norm_sqrtTransfer_sq_le_norm_mul_norm_transfer
assert_no_sorry sq_mul_norm_sq_le_re_inner_transfer_pow_two_mul_of_le
assert_no_sorry vacuumProj_eq_rankOne
assert_no_sorry vacuumProj_apply
assert_no_sorry norm_vacuumProj_apply
assert_no_sorry vacuumProj_unitState
assert_no_sorry fluctuationProj_unitState
assert_no_sorry inner_unitState_fluctuationProj
assert_no_sorry vacuumProj_eq_zero_iff_inner_unitState_eq_zero
assert_no_sorry fluctuationProj_eq_self_iff_inner_unitState_eq_zero
assert_no_sorry norm_fluctuationProj_sq_eq_norm_sq_sub_norm_inner_unitState_sq
assert_no_sorry norm_vacuumProj_le
assert_no_sorry norm_fluctuationProj_le
assert_no_sorry fluctuationTransfer
assert_no_sorry fluctuationTransfer_apply
assert_no_sorry fluctuationTransfer_zero
assert_no_sorry fluctuationTransfer_unitState
assert_no_sorry fluctuationTransfer_eq_adjoint_mul
assert_no_sorry fluctuationTransfer_adjoint_eq_self
assert_no_sorry inner_fluctuationTransfer_eq_inner_transfer_fluctuationProj
assert_no_sorry re_inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq
assert_no_sorry re_inner_fluctuationTransfer_self_nonneg
assert_no_sorry re_inner_fluctuationTransfer_self_le_norm_fluctuationProj_sq
assert_no_sorry re_inner_transfer_pow_fluctuationProj_le_sub_norm_inner_unitState_sq
assert_no_sorry fluctuationTransfer_nonneg
assert_no_sorry fluctuationTransfer_isPositive
assert_no_sorry fluctuationTransfer_isSelfAdjoint
assert_no_sorry inner_fluctuationTransfer_left
assert_no_sorry inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq
assert_no_sorry im_inner_fluctuationTransfer_self_eq_zero
assert_no_sorry vacuumProj_mul_fluctuationTransfer
assert_no_sorry fluctuationTransfer_mul_vacuumProj
assert_no_sorry fluctuationProj_mul_fluctuationTransfer
assert_no_sorry fluctuationTransfer_mul_fluctuationProj
assert_no_sorry vacuumProj_fluctuationTransfer_apply
assert_no_sorry fluctuationProj_fluctuationTransfer_apply
assert_no_sorry inner_unitState_fluctuationTransfer
assert_no_sorry norm_fluctuationTransfer_apply_le_norm_sqrtTransfer_fluctuationProj
assert_no_sorry norm_fluctuationTransfer_apply_le_norm_fluctuationProj
assert_no_sorry norm_fluctuationTransfer_apply_le_norm
assert_no_sorry norm_fluctuationTransfer_le_one
assert_no_sorry fluctuationTransfer_apply_eq_zero_iff_sqrtTransfer_fluctuationProj_eq_zero
assert_no_sorry fluctuationTransfer_apply_eq_zero_iff_transfer_fluctuationProj_eq_zero
assert_no_sorry inner_fluctuationTransfer_pow_left
assert_no_sorry inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq
assert_no_sorry re_inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq
assert_no_sorry re_inner_fluctuationTransfer_pow_two_mul_self_nonneg
assert_no_sorry norm_fluctuationTransfer_pow_apply_succ_le

#print axioms sqrtTransfer
#print axioms sqrtTransfer_mul_self
#print axioms transfer_eq_adjoint_mul_sqrtTransfer
#print axioms norm_sqrtTransfer_le_one
#print axioms sqrtTransfer_unique
#print axioms sqrtTransfer_zero_eq_rankOne
#print axioms neg_transfer_zero_not_isPositive
#print axioms inner_transfer_self_eq_norm_sqrtTransfer_sq
#print axioms re_inner_transfer_self_eq_norm_sqrtTransfer_sq
#print axioms transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero
#print axioms norm_transfer_apply_le_norm_sqrtTransfer_apply
#print axioms sqrtTransfer_pow_two_mul
#print axioms inner_transfer_eq_inner_sqrtTransfer
#print axioms im_inner_transfer_self_eq_zero
#print axioms norm_inner_transfer_le_mul_norm_sqrtTransfer
#print axioms norm_inner_transfer_sq_le_re_inner_mul_re_inner
#print axioms sqrtTransfer_comm_transfer
#print axioms sqrtTransfer_pow_two_mul_add_one
#print axioms sqrtTransfer_adjoint_eq_self
#print axioms transfer_adjoint_eq_self
#print axioms inner_sqrtTransfer_left
#print axioms inner_transfer_left
#print axioms inner_transfer_pow_two_self_eq_norm_transfer_sq
#print axioms re_inner_transfer_pow_two_self_eq_norm_transfer_sq
#print axioms norm_inner_transfer_self_eq_re_inner_transfer_self
#print axioms re_inner_transfer_self_le_norm_mul_norm_transfer
#print axioms re_inner_transfer_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two
#print axioms re_inner_transfer_self_le_norm_sq
#print axioms re_inner_transfer_pow_two_self_le_re_inner_transfer_self
#print axioms inner_sqrtTransfer_pow_left
#print axioms inner_transfer_pow_left
#print axioms inner_transfer_pow_eq_inner_sqrtTransfer_pow
#print axioms inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq
#print axioms re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq
#print axioms re_inner_transfer_pow_self_nonneg
#print axioms norm_inner_transfer_pow_self_eq_re
#print axioms re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq
#print axioms inner_transfer_pow_add_self_eq_inner_transfer_pow
#print axioms re_inner_transfer_pow_add_self_le_norm_mul_norm
#print axioms re_inner_transfer_pow_add_self_sq_le
#print axioms re_inner_transfer_pow_succ_self_le
#print axioms re_inner_transfer_pow_succ_self_sq_le
#print axioms re_inner_transfer_pow_zero_self
#print axioms re_inner_transfer_pow_mono
#print axioms re_inner_transfer_pow_self_le_norm_sq
#print axioms norm_sqrtTransfer_pow_apply_succ_le
#print axioms norm_sqrtTransfer_pow_apply_mono
#print axioms norm_sqrtTransfer_pow_apply_le_norm
#print axioms norm_transfer_pow_apply_le_norm_sqrtTransfer_pow_apply
#print axioms norm_transfer_pow_apply_succ_le
#print axioms norm_transfer_pow_apply_mono
#print axioms norm_transfer_pow_apply_le_norm
#print axioms re_inner_transfer_pow_self_le_norm_mul_norm_transfer_pow
#print axioms re_inner_transfer_pow_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two_mul
#print axioms transfer_pow_apply_eq_zero_iff_sqrtTransfer_pow_apply_eq_zero
#print axioms transfer_pow_apply_eq_zero_of_two_mul_eq_zero
#print axioms transfer_apply_eq_zero_of_two_pow_apply_eq_zero
#print axioms transfer_pow_succ_apply_eq_zero_iff
#print axioms sqrtTransfer_pow_succ_apply_eq_zero_iff
#print axioms vacuumProj
#print axioms fluctuationProj
#print axioms vacuumProj_add_fluctuationProj
#print axioms vacuumProj_apply_add_fluctuationProj_apply
#print axioms vacuumProj_idempotent
#print axioms vacuumProj_mul_self
#print axioms fluctuationProj_idempotent
#print axioms fluctuationProj_mul_self
#print axioms vacuumProj_mul_fluctuationProj
#print axioms fluctuationProj_mul_vacuumProj
#print axioms vacuumProj_isSelfAdjoint
#print axioms fluctuationProj_isSelfAdjoint
#print axioms vacuumProj_adjoint_eq_self
#print axioms fluctuationProj_adjoint_eq_self
#print axioms inner_vacuumProj_fluctuationProj
#print axioms inner_fluctuationProj_vacuumProj
#print axioms norm_sq_eq_norm_vacuumProj_sq_add_norm_fluctuationProj_sq
#print axioms transfer_zero_pow_succ_eq_vacuumProj
#print axioms transfer_zero_pow_succ_fluctuationProj
#print axioms re_inner_transfer_zero_pow_succ_self_eq_norm_vacuumProj_sq
#print axioms norm_sqrtTransfer_sq_le_norm_mul_norm_transfer
#print axioms sq_mul_norm_sq_le_re_inner_transfer_pow_two_mul_of_le
#print axioms vacuumProj_eq_rankOne
#print axioms vacuumProj_apply
#print axioms norm_vacuumProj_apply
#print axioms vacuumProj_unitState
#print axioms fluctuationProj_unitState
#print axioms inner_unitState_fluctuationProj
#print axioms vacuumProj_eq_zero_iff_inner_unitState_eq_zero
#print axioms fluctuationProj_eq_self_iff_inner_unitState_eq_zero
#print axioms norm_fluctuationProj_sq_eq_norm_sq_sub_norm_inner_unitState_sq
#print axioms norm_vacuumProj_le
#print axioms norm_fluctuationProj_le
#print axioms fluctuationTransfer
#print axioms fluctuationTransfer_apply
#print axioms fluctuationTransfer_zero
#print axioms fluctuationTransfer_unitState
#print axioms fluctuationTransfer_eq_adjoint_mul
#print axioms fluctuationTransfer_adjoint_eq_self
#print axioms inner_fluctuationTransfer_eq_inner_transfer_fluctuationProj
#print axioms re_inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq
#print axioms re_inner_fluctuationTransfer_self_nonneg
#print axioms re_inner_fluctuationTransfer_self_le_norm_fluctuationProj_sq
#print axioms re_inner_transfer_pow_fluctuationProj_le_sub_norm_inner_unitState_sq
#print axioms fluctuationTransfer_nonneg
#print axioms fluctuationTransfer_isPositive
#print axioms fluctuationTransfer_isSelfAdjoint
#print axioms inner_fluctuationTransfer_left
#print axioms inner_fluctuationTransfer_self_eq_norm_sqrtTransfer_fluctuationProj_sq
#print axioms im_inner_fluctuationTransfer_self_eq_zero
#print axioms vacuumProj_mul_fluctuationTransfer
#print axioms fluctuationTransfer_mul_vacuumProj
#print axioms fluctuationProj_mul_fluctuationTransfer
#print axioms fluctuationTransfer_mul_fluctuationProj
#print axioms vacuumProj_fluctuationTransfer_apply
#print axioms fluctuationProj_fluctuationTransfer_apply
#print axioms inner_unitState_fluctuationTransfer
#print axioms norm_fluctuationTransfer_apply_le_norm_sqrtTransfer_fluctuationProj
#print axioms norm_fluctuationTransfer_apply_le_norm_fluctuationProj
#print axioms norm_fluctuationTransfer_apply_le_norm
#print axioms norm_fluctuationTransfer_le_one
#print axioms fluctuationTransfer_apply_eq_zero_iff_sqrtTransfer_fluctuationProj_eq_zero
#print axioms fluctuationTransfer_apply_eq_zero_iff_transfer_fluctuationProj_eq_zero
#print axioms inner_fluctuationTransfer_pow_left
#print axioms inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq
#print axioms re_inner_fluctuationTransfer_pow_two_mul_self_eq_norm_sq
#print axioms re_inner_fluctuationTransfer_pow_two_mul_self_nonneg
#print axioms norm_fluctuationTransfer_pow_apply_succ_le

end PhysProof.WilsonTransferL2

