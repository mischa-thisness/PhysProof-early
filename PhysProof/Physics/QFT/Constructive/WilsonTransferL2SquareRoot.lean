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

/-- The L² quadratic form of the glued Wilson transfer operator equals the
squared norm of its positive square root. -/
theorem inner_transfer_self_eq_norm_sqrtTransfer_sq {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ⟪f, transfer ν hβ f⟫_ℂ = ((‖sqrtTransfer ν hβ f‖ : ℂ) ^ 2) := by
  rw [transfer_eq_adjoint_mul_sqrtTransfer, ContinuousLinearMap.mul_apply,
    ContinuousLinearMap.adjoint_inner_right, inner_self_eq_norm_sq_to_K]
  rfl

/-- Real part of the L² transfer quadratic form equals the real squared norm
of the positive square root applied to the state. -/
theorem re_inner_transfer_self_eq_norm_sqrtTransfer_sq {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).re = ‖sqrtTransfer ν hβ f‖ ^ 2 := by
  rw [inner_transfer_self_eq_norm_sqrtTransfer_sq, sq, ← Complex.ofReal_mul,
    Complex.ofReal_re, ← sq]

/-- The nullspace of the glued Wilson L² transfer operator coincides with the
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

/-- One full two-step transfer cannot exceed the norm of a single half-step
square-root application. -/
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

/-- Even powers `2 * n` of the positive square-root operator equal `n`-step
powers of the glued Wilson L² transfer operator. -/
theorem sqrtTransfer_pow_two_mul {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) :
    sqrtTransfer (N := N) ν hβ ^ (2 * n) = transfer (N := N) ν hβ ^ n := by
  rw [pow_mul, sq, sqrtTransfer_mul_self]

/-- The polarized L² transfer bilinear form factors as the inner product of the
positive square-root operator applied to both slice states. -/
theorem inner_transfer_eq_inner_sqrtTransfer {β : ℝ} (hβ : 0 ≤ β)
    (f g : State N ν) :
    ⟪f, transfer ν hβ g⟫_ℂ = ⟪sqrtTransfer ν hβ f, sqrtTransfer ν hβ g⟫_ℂ := by
  rw [transfer_eq_adjoint_mul_sqrtTransfer, ContinuousLinearMap.mul_apply,
    ContinuousLinearMap.adjoint_inner_right]

/-- The imaginary part of the L² transfer quadratic form vanishes on every slice state. -/
theorem im_inner_transfer_self_eq_zero {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).im = 0 := by
  rw [inner_transfer_self_eq_norm_sqrtTransfer_sq, sq, ← Complex.ofReal_mul,
    Complex.ofReal_im]

/-- Cauchy–Schwarz bound for the L² transfer bilinear form in terms of the
half-step square-root norms. -/
theorem norm_inner_transfer_le_mul_norm_sqrtTransfer {β : ℝ} (hβ : 0 ≤ β)
    (f g : State N ν) :
    ‖⟪f, transfer ν hβ g⟫_ℂ‖ ≤ ‖sqrtTransfer ν hβ f‖ * ‖sqrtTransfer ν hβ g‖ := by
  rw [inner_transfer_eq_inner_sqrtTransfer]
  exact norm_inner_le_norm _ _

/-- Quadratic L² transfer Cauchy–Schwarz inequality:
`‖⟪f, T_β g⟫‖² ≤ Re ⟪f, T_β f⟫ · Re ⟪g, T_β g⟫`. -/
theorem norm_inner_transfer_sq_le_re_inner_mul_re_inner {β : ℝ} (hβ : 0 ≤ β)
    (f g : State N ν) :
    ‖⟪f, transfer ν hβ g⟫_ℂ‖ ^ 2 ≤
      (⟪f, transfer ν hβ f⟫_ℂ).re * (⟪g, transfer ν hβ g⟫_ℂ).re := by
  rw [re_inner_transfer_self_eq_norm_sqrtTransfer_sq,
    re_inner_transfer_self_eq_norm_sqrtTransfer_sq, ← mul_pow]
  exact pow_le_pow_left₀ (norm_nonneg _)
    (norm_inner_transfer_le_mul_norm_sqrtTransfer ν hβ f g) 2

/-- The positive square root commutes with the glued Wilson L² transfer operator. -/
theorem sqrtTransfer_comm_transfer {β : ℝ} (hβ : 0 ≤ β) :
    sqrtTransfer (N := N) ν hβ * transfer (N := N) ν hβ =
      transfer (N := N) ν hβ * sqrtTransfer (N := N) ν hβ := by
  rw [← sqrtTransfer_mul_self, mul_assoc]

/-- Odd powers `2 * n + 1` of the positive square-root operator factor into `n`
full transfer steps followed by one half-step square-root application. -/
theorem sqrtTransfer_pow_two_mul_add_one {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) :
    sqrtTransfer (N := N) ν hβ ^ (2 * n + 1) =
      transfer (N := N) ν hβ ^ n * sqrtTransfer (N := N) ν hβ := by
  rw [pow_succ, sqrtTransfer_pow_two_mul]

/-- Hilbert-space adjoint of the positive square root equals itself. -/
theorem sqrtTransfer_adjoint_eq_self {β : ℝ} (hβ : 0 ≤ β) :
    (sqrtTransfer (N := N) ν hβ).adjoint = sqrtTransfer ν hβ := by
  rw [← ContinuousLinearMap.star_eq_adjoint, (sqrtTransfer_isSelfAdjoint ν hβ).star_eq]

/-- Hilbert-space adjoint of the glued Wilson L² transfer operator equals itself. -/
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

/-- The two-step L² transfer quadratic form `⟪f, T_β² f⟫` equals the squared L² norm of `T_β f`. -/
theorem inner_transfer_pow_two_self_eq_norm_transfer_sq {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    ⟪f, (transfer ν hβ ^ 2) f⟫_ℂ = ((‖transfer ν hβ f‖ : ℂ) ^ 2) := by
  rw [sq, ContinuousLinearMap.mul_apply, ← inner_transfer_left,
    inner_self_eq_norm_sq_to_K]
  rfl

/-- Real part of the two-step L² transfer quadratic form equals `‖T_β f‖²`. -/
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

/-- Cauchy–Schwarz upper bound `Re ⟪f, T_β f⟫ ≤ ‖f‖ · ‖T_β f‖` on the one-step quadratic form. -/
theorem re_inner_transfer_self_le_norm_mul_norm_transfer {β : ℝ} (hβ : 0 ≤ β)
    (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).re ≤ ‖f‖ * ‖transfer ν hβ f‖ := by
  rw [← norm_inner_transfer_self_eq_re_inner_transfer_self]
  exact norm_inner_le_norm f (transfer ν hβ f)

/-- **OS reflection-positivity two-step log-convexity / Rayleigh-quotient monotonicity:**
`(Re ⟪f, T_β f⟫)² ≤ ‖f‖² · Re ⟪f, T_β² f⟫`. -/
theorem re_inner_transfer_self_sq_le_norm_sq_mul_re_inner_transfer_pow_two {β : ℝ}
    (hβ : 0 ≤ β) (f : State N ν) :
    (⟪f, transfer ν hβ f⟫_ℂ).re ^ 2 ≤
      ‖f‖ ^ 2 * (⟪f, (transfer ν hβ ^ 2) f⟫_ℂ).re := by
  rw [re_inner_transfer_pow_two_self_eq_norm_transfer_sq, ← mul_pow]
  exact pow_le_pow_left₀ (re_inner_transfer_nonneg ν hβ f)
    (re_inner_transfer_self_le_norm_mul_norm_transfer ν hβ f) 2

/-- Every one-step Wilson L² quadratic form is bounded by the state norm squared `‖f‖²`. -/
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

/-- Monotone quadratic-form decay from one step to two steps:
`Re ⟪f, T_β² f⟫ ≤ Re ⟪f, T_β f⟫`. -/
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

/-- The `n`-step transfer matrix element `⟪f, T_β^n g⟫` factors symmetrically through
`sqrtTransfer^n`. -/
theorem inner_transfer_pow_eq_inner_sqrtTransfer_pow {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f g : State N ν) :
    ⟪f, (transfer (N := N) ν hβ ^ n) g⟫_ℂ =
      ⟪(sqrtTransfer (N := N) ν hβ ^ n) f, (sqrtTransfer (N := N) ν hβ ^ n) g⟫_ℂ := by
  rw [inner_sqrtTransfer_pow_left, ← ContinuousLinearMap.mul_apply, ← pow_add, ← two_mul,
    sqrtTransfer_pow_two_mul]

/-- For every `n : ℕ`, the `n`-step quadratic form `⟪f, T_β^n f⟫` equals `‖sqrtTransfer^n f‖²`. -/
theorem inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    ⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ =
      ((‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ : ℂ) ^ 2) := by
  rw [inner_transfer_pow_eq_inner_sqrtTransfer_pow, inner_self_eq_norm_sq_to_K]
  rfl

/-- Real part of the `n`-step quadratic form equals `‖sqrtTransfer^n f‖²`. -/
theorem re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re =
      ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ ^ 2 := by
  rw [inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq, sq, ← Complex.ofReal_mul,
    Complex.ofReal_re, ← sq]

/-- Every `n`-step Wilson L² quadratic form `Re ⟪f, T_β^n f⟫` is non-negative. -/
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

/-- Even-step quadratic form `Re ⟪f, T_β^(2n) f⟫ = ‖T_β^n f‖²`. -/
theorem re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq {β : ℝ} (hβ : 0 ≤ β)
    (n : ℕ) (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re =
      ‖(transfer (N := N) ν hβ ^ n) f‖ ^ 2 := by
  rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq, sqrtTransfer_pow_two_mul]

/-- Splitting the `(n + m)`-step quadratic form across `T_β^n f` and `T_β^m f`. -/
theorem inner_transfer_pow_add_self_eq_inner_transfer_pow {β : ℝ} (hβ : 0 ≤ β) (n m : ℕ)
    (f : State N ν) :
    ⟪f, (transfer (N := N) ν hβ ^ (n + m)) f⟫_ℂ =
      ⟪(transfer (N := N) ν hβ ^ n) f, (transfer (N := N) ν hβ ^ m) f⟫_ℂ := by
  rw [pow_add, ContinuousLinearMap.mul_apply, inner_transfer_pow_left]

/-- Cauchy–Schwarz upper bound `Re ⟪f, T_β^(n+m) f⟫ ≤ ‖T_β^n f‖ · ‖T_β^m f‖`. -/
theorem re_inner_transfer_pow_add_self_le_norm_mul_norm {β : ℝ} (hβ : 0 ≤ β) (n m : ℕ)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ (n + m)) f⟫_ℂ).re ≤
      ‖(transfer (N := N) ν hβ ^ n) f‖ * ‖(transfer (N := N) ν hβ ^ m) f‖ := by
  rw [← norm_inner_transfer_pow_self_eq_re, inner_transfer_pow_add_self_eq_inner_transfer_pow]
  exact norm_inner_le_norm
    ((transfer (N := N) ν hβ ^ n) f)
    ((transfer (N := N) ν hβ ^ m) f)

/-- **Multi-step Osterwalder–Schrader Hölder / log-convexity inequality:**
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

/-- **General `n`-step monotone correlation decay:**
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

/-- **Consecutive three-step OS log-convexity (effective-mass monotonicity) at step `n`:**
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

/-! ## Multi-step $L^2$ transfer power monotonicity, even-step log-convexity, and kernel stabilization

Iterating the one-step $L^2$ contraction `‖sqrtTransfer ν hβ‖ ≤ 1` and the multi-step Hölder
bound yields global monotonicity of Euclidean $n$-step correlations `Re ⟪f, T_β^n f⟫` and operator
norms `‖T_β^n f‖`, `‖S_β^n f‖` in the Euclidean time separation `n : ℕ`, general even-step
log-convexity `(Re ⟪f, T_β^n f⟫)² ≤ ‖f‖² · Re ⟪f, T_β^(2n) f⟫`, and complete stabilization of the
null spaces `ker(T_β^(n+1)) = ker(T_β) = ker(S_β) = ker(S_β^(n+1))` for all `n : ℕ`. -/

@[simp] theorem re_inner_transfer_pow_zero_self {β : ℝ} (hβ : 0 ≤ β) (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ 0) f⟫_ℂ).re = ‖f‖ ^ 2 := by
  rw [re_inner_transfer_pow_self_eq_norm_sqrtTransfer_pow_sq, pow_zero,
    ContinuousLinearMap.one_apply]

/-- **Multi-step Euclidean correlation monotonicity:** for `m ≤ n`, the $n$-step reflection-positive
expectation `Re ⟪f, T_β^n f⟫` is bounded above by the $m$-step expectation `Re ⟪f, T_β^m f⟫`. -/
theorem re_inner_transfer_pow_mono {β : ℝ} (hβ : 0 ≤ β) {m n : ℕ} (hmn : m ≤ n)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ≤
      (⟪f, (transfer (N := N) ν hβ ^ m) f⟫_ℂ).re := by
  induction hmn with
  | refl => exact le_rfl
  | @step k _ ih => exact (re_inner_transfer_pow_succ_self_le ν hβ k f).trans ih

/-- Every $n$-step transfer expectation is bounded by `‖f‖²`. -/
theorem re_inner_transfer_pow_self_le_norm_sq {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ≤ ‖f‖ ^ 2 := by
  rw [← re_inner_transfer_pow_zero_self ν hβ f]
  exact re_inner_transfer_pow_mono ν hβ (Nat.zero_le n) f

/-- One-step $L^2$ norm contraction along powers of `sqrtTransfer ν hβ`. -/
theorem norm_sqrtTransfer_pow_apply_succ_le {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    ‖(sqrtTransfer (N := N) ν hβ ^ (n + 1)) f‖ ≤
      ‖(sqrtTransfer (N := N) ν hβ ^ n) f‖ := by
  rw [pow_succ', ContinuousLinearMap.mul_apply]
  exact (ContinuousLinearMap.le_opNorm _ _).trans
    (mul_le_of_le_one_left (norm_nonneg _) (norm_sqrtTransfer_le_one ν hβ))

/-- Multi-step $L^2$ norm monotonicity for powers of `sqrtTransfer ν hβ`. -/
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

/-- One-step $L^2$ norm contraction along powers of `transfer ν hβ`. -/
theorem norm_transfer_pow_apply_succ_le {β : ℝ} (hβ : 0 ≤ β) (n : ℕ) (f : State N ν) :
    ‖(transfer (N := N) ν hβ ^ (n + 1)) f‖ ≤ ‖(transfer (N := N) ν hβ ^ n) f‖ := by
  rw [← sqrtTransfer_pow_two_mul, ← sqrtTransfer_pow_two_mul]
  exact norm_sqrtTransfer_pow_apply_mono ν hβ (by omega : 2 * n ≤ 2 * (n + 1)) f

/-- Multi-step $L^2$ norm monotonicity for powers of `transfer ν hβ`. -/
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

/-- Cauchy–Schwarz bound `Re ⟪f, T_β^n f⟫ ≤ ‖f‖ · ‖T_β^n f‖` for arbitrary step `n : ℕ`. -/
theorem re_inner_transfer_pow_self_le_norm_mul_norm_transfer_pow {β : ℝ} (hβ : 0 ≤ β)
    (n : ℕ) (f : State N ν) :
    (⟪f, (transfer (N := N) ν hβ ^ n) f⟫_ℂ).re ≤
      ‖f‖ * ‖(transfer (N := N) ν hβ ^ n) f‖ := by
  simpa using re_inner_transfer_pow_add_self_le_norm_mul_norm ν hβ 0 n f

/-- **General even-step log-convexity:** for every `n : ℕ`,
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

/-- Halving step for the transfer kernel: `(T_β^(2n)) f = 0` implies `(T_β^n) f = 0`. -/
theorem transfer_pow_apply_eq_zero_of_two_mul_eq_zero {β : ℝ} (hβ : 0 ≤ β)
    {n : ℕ} {f : State N ν}
    (h : (transfer (N := N) ν hβ ^ (2 * n)) f = 0) :
    (transfer (N := N) ν hβ ^ n) f = 0 := by
  have hre : (⟪f, (transfer (N := N) ν hβ ^ (2 * n)) f⟫_ℂ).re = 0 := by simp [h]
  rw [re_inner_transfer_pow_two_mul_self_eq_norm_transfer_pow_sq] at hre
  exact norm_eq_zero.mp (sq_eq_zero_iff.mp hre)

/-- Dyadic halving for the transfer kernel: `(T_β^(2^k)) f = 0` implies `T_β f = 0`. -/
theorem transfer_apply_eq_zero_of_two_pow_apply_eq_zero {β : ℝ} (hβ : 0 ≤ β) :
    ∀ (k : ℕ) {f : State N ν},
      (transfer (N := N) ν hβ ^ (2 ^ k)) f = 0 → transfer (N := N) ν hβ f = 0
  | 0, f, h => by simpa using h
  | k + 1, f, h => by
    apply transfer_apply_eq_zero_of_two_pow_apply_eq_zero hβ k
    apply transfer_pow_apply_eq_zero_of_two_mul_eq_zero ν hβ
    have hexp : 2 * 2 ^ k = 2 ^ (k + 1) := by ring
    rwa [hexp]

/-- **Kernel stabilization for positive powers of the $L^2$ Wilson transfer operator:**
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

/-- **Kernel stabilization for positive powers of the $L^2$ transfer square root:**
`(sqrtTransfer ν hβ ^ (n + 1)) f = 0` iff `sqrtTransfer ν hβ f = 0`. -/
theorem sqrtTransfer_pow_succ_apply_eq_zero_iff {β : ℝ} (hβ : 0 ≤ β) (n : ℕ)
    (f : State N ν) :
    (sqrtTransfer (N := N) ν hβ ^ (n + 1)) f = 0 ↔ sqrtTransfer (N := N) ν hβ f = 0 := by
  rw [← transfer_pow_apply_eq_zero_iff_sqrtTransfer_pow_apply_eq_zero,
    transfer_pow_succ_apply_eq_zero_iff,
    transfer_apply_eq_zero_iff_sqrtTransfer_apply_eq_zero]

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

-- Concrete SU(2) controls cover interacting coupling, normalization and uniqueness's premise.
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

end PhysProof.WilsonTransferL2

