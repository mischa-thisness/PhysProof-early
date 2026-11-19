/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Algebra.Lie.BaseChange
import Mathlib.Algebra.Lie.Killing
import Mathlib.Algebra.Lie.Classical
import Mathlib.LinearAlgebra.Complex.FiniteDimensional
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.TensorProduct.Lift
import PhysProof.Algebra.LieGroup.SpecialLinearKilling
import PhysProof.Util.AssertPureKernel

/-!
# The Killing form of `su(n)` as a real Lie algebra

`su(n)` is the set of skew-Hermitian, trace-zero complex `n × n` matrices. It is a
Lie algebra over `ℝ`, not over `ℂ` (`i·X` is Hermitian, not skew-Hermitian), so
its Killing form is the *real* trace `κ(X, Y) = tr_ℝ(ad X ∘ ad Y)` over a real
vector space of dimension `n² - 1`. This module computes that form from Mathlib's
definition and proves:

* `suLie n : LieSubalgebra ℝ (Matrix (Fin n) (Fin n) ℂ)`, the real Lie subalgebra
  `{X | Xᴴ = -X ∧ tr X = 0}` (bracket `XY - YX`);
* `suComplexEquiv n : ℂ ⊗[ℝ] suLie n ≃ₗ⁅ℂ⁆ sl (Fin n) ℂ`, the complexification,
  `z ⊗ X ↦ z • X`, with inverse `A ↦ 1 ⊗ (A - Aᴴ)/2 + i ⊗ (-i)(A + Aᴴ)/2`;
* `killingForm_suLie_apply`: `κ(X, Y) = 2n · Re tr(XY)`, and the complex form
  `killingForm_suLie_apply_complex`: `κ(X, Y) = 2n · tr(XY)` in `ℂ`
  (so `tr(XY)` is real on `su(n)`);
* `killingForm_suLie_eq_inHouse`: `κ` equals the in-house
  `SpecialUnitaryGroup.killingForm`, which `MatrixLieGroup.lean` *defines* as
  `2n·Re tr(XY)`; that definition is now a theorem about the actual Killing form;
* `killingForm_suLie_neg`: `κ(X, X) < 0` for `X ≠ 0` (negative definite);
* `instIsKillingSuLie : IsKilling ℝ (suLie n)` and `isSemisimple_suLie`, by
  Mathlib's definitions (`IsKilling` then `IsKilling.instSemisimple`).

The hinge is Mathlib's `LieModule.traceForm_baseChange`: the Killing form of
`ℂ ⊗[ℝ] L` is the base change of the Killing form of `L`, so
`κ_ℝ(X, Y) = κ_ℂ(1 ⊗ X, 1 ⊗ Y)`. Transporting along `suComplexEquiv` and using the
in-tree `SpecialLinearKilling.killingForm_sl_apply` (`κ_sl = 2n·tr(XY)`) gives the
formula. Negativity is the in-house `SpecialUnitaryGroup.killingForm_negative_definite`
(`2 ≤ n`); for `n ≤ 1` the algebra is zero (`two_le_of_suLie_ne_zero`).
Non-degeneracy then follows from negativity alone, with no centre computation.
This closes the follow-up named in the header of `SpecialLinearKilling.lean` (the
base change `su(n) ⊗ ℂ ≅ sl(n, ℂ)`).

Scope and degenerate cases: the statements hold for every `n : ℕ`. For `n ≤ 1`
`su(n) = 0`, so `IsKilling`, semisimplicity and negativity are vacuous there; the
content is `n ≥ 2`. "Compact type" in the textbook sense (negative definite Killing
form) is `killingForm_suLie_neg`; Mathlib has no predicate of that name, and nothing
here concerns the Lie *group* `SU(n)`, its exponential map, `CompactSimpleLieGroup`,
`HasDynkinType`, RQ-1 or the compact-simple classification.

Controls proved here:
* `not_isKilling_uLie`: dropping tracelessness (the algebra `u(n)`, `n ≥ 1`) breaks
  `IsKilling`, because `i·1` is central; the trace condition is load-bearing.
* `killingForm_suH`: `κ(H, H) = -8` at `H = diag(i, -i) ∈ su(2)`, from the formula;
  `killingForm_suH_direct` recomputes `-8` straight from `tr(ad H ∘ ad H)` on the basis
  `iσ₁, iσ₂, iσ₃` (eigenvalues `-4, -4, 0`), with no tensor product and no `sl(n)`
  formula in its proof.
* `killingForm_suH_not_pos` (the sign cannot be flipped) and `killingForm_suH_ne_half`
  (the coefficient `n` in place of `2n` is wrong at `H`).

Instance note: Mathlib's `LieRing.ofAssociativeRing` is a non-global instance on
Lean 4.36-rc2; this file enables it locally at priority 100, as
`PositiveAdjointMatrixLieAlgebra.lean` and `SpecialLinearKilling.lean` do, so that
`Matrix (Fin n) (Fin n) ℂ` carries the commutator bracket. The real Lie algebra
structure is Mathlib's `LieAlgebra.ofAssociativeAlgebra` for the `ℝ`-algebra of
complex matrices.
-/

noncomputable section
namespace PhysProof.SpecialUnitaryRealKilling
open Matrix LieAlgebra LieAlgebra.SpecialLinear TensorProduct
open scoped TensorProduct

attribute [local instance 100] LieRing.ofAssociativeRing

/-! ## `su(n)` as a real Lie subalgebra -/

section Definition

variable (n : ℕ)

/-- `su(n)`: the skew-Hermitian, trace-zero complex matrices, as a real Lie subalgebra
of `Matrix (Fin n) (Fin n) ℂ` (bracket `XY - YX`). Its membership predicate is the
same as the carrier of the in-house `SpecialUnitaryGroup.LieAlg n`. -/
def suLie : LieSubalgebra ℝ (Matrix (Fin n) (Fin n) ℂ) where
  carrier := {X | Xᴴ = -X ∧ X.trace = 0}
  zero_mem' := by simp
  add_mem' {X Y} hX hY := ⟨by rw [conjTranspose_add, hX.1, hY.1, neg_add],
    by rw [trace_add, hX.2, hY.2, add_zero]⟩
  smul_mem' r X hX := ⟨by rw [conjTranspose_smul, hX.1, smul_neg, star_trivial],
    by rw [trace_smul, hX.2, smul_zero]⟩
  lie_mem' {X Y} hX hY := ⟨by
      rw [Ring.lie_def, conjTranspose_sub, conjTranspose_mul, conjTranspose_mul, hX.1, hY.1,
        neg_mul_neg, neg_mul_neg, neg_sub],
    by rw [Ring.lie_def, trace_sub, trace_mul_comm, sub_self]⟩

variable {n}

theorem mem_suLie_iff {X : Matrix (Fin n) (Fin n) ℂ} :
    X ∈ suLie n ↔ Xᴴ = -X ∧ X.trace = 0 := Iff.rfl

variable (n) in
/-- The inclusion `su(n) → sl(n, ℂ)`, as a real-linear map into the complex Lie
algebra `sl (Fin n) ℂ` (regarded as a real vector space). -/
def toSl : suLie n →ₗ[ℝ] sl (Fin n) ℂ where
  toFun X := ⟨X.1, X.2.2⟩
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

@[simp] theorem toSl_val (X : suLie n) :
    ((toSl n X : sl (Fin n) ℂ) : Matrix (Fin n) (Fin n) ℂ) = X.1 := rfl

/-- The same element in the in-house carrier `SpecialUnitaryGroup.LieAlg n`. -/
def toLieAlg (X : suLie n) : PhysProof.SpecialUnitaryGroup.LieAlg n := ⟨X.1, X.2⟩

/-- A nonzero element of `su(n)` forces `n ≥ 2`: for `n ≤ 1` every trace-zero matrix
vanishes. -/
theorem two_le_of_suLie_ne_zero {X : suLie n} (hX : X ≠ 0) : 2 ≤ n := by
  by_contra h
  apply hX
  have h1 : toSl n X = 0 :=
    PhysProof.SpecialLinearKilling.sl_eq_zero_of_card_le_one
      (by rw [Fintype.card_fin]; omega) (toSl n X)
  have h2 : (X : Matrix (Fin n) (Fin n) ℂ) = 0 := congrArg Subtype.val h1
  exact Subtype.ext h2

variable (n) in
/-- `dim_ℝ su(n) = n² - 1`, transported from the in-house
`SpecialUnitaryGroup.liealgebra_dim` (same carrier, identity map). -/
theorem finrank_suLie (hn : 1 ≤ n) : Module.finrank ℝ (suLie n) = n ^ 2 - 1 := by
  have h := PhysProof.SpecialUnitaryGroup.liealgebra_dim n hn
  simp only at h
  rw [← h]
  exact LinearEquiv.finrank_eq
    { toFun := fun X => ⟨X.1, X.2⟩
      invFun := fun X => ⟨X.1, X.2⟩
      map_add' := fun _ _ => rfl
      map_smul' := fun _ _ => rfl
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }

end Definition

/-! ## Cartesian decomposition of a matrix -/

section Decomposition

variable {n : ℕ}

/-- The skew-Hermitian part `(A - Aᴴ)/2`. -/
def skewMat (A : Matrix (Fin n) (Fin n) ℂ) : Matrix (Fin n) (Fin n) ℂ := (2 : ℂ)⁻¹ • (A - Aᴴ)

/-- `-i` times the Hermitian part, `-i(A + Aᴴ)/2`; it is skew-Hermitian. -/
def hermMat (A : Matrix (Fin n) (Fin n) ℂ) : Matrix (Fin n) (Fin n) ℂ :=
  (-(Complex.I / 2)) • (A + Aᴴ)

/-- Every complex matrix is `skew(A) + i·(-i·herm(A))`. -/
theorem skewMat_add_I_smul_hermMat (A : Matrix (Fin n) (Fin n) ℂ) :
    skewMat A + Complex.I • hermMat A = A := by
  unfold skewMat hermMat
  rw [smul_smul]
  have h : Complex.I * -(Complex.I / 2) = (2 : ℂ)⁻¹ := by
    rw [mul_neg, ← mul_div_assoc, Complex.I_mul_I]; ring
  rw [h, ← smul_add]
  rw [show A - Aᴴ + (A + Aᴴ) = (2 : ℂ) • A by rw [two_smul]; abel, smul_smul,
    inv_mul_cancel₀ two_ne_zero, one_smul]

theorem skewMat_mem {A : Matrix (Fin n) (Fin n) ℂ} (hA : A.trace = 0) :
    skewMat A ∈ suLie n := by
  refine ⟨?_, ?_⟩
  · unfold skewMat
    have h2 : star (2⁻¹ : ℂ) = 2⁻¹ := by simp
    rw [conjTranspose_smul, conjTranspose_sub, conjTranspose_conjTranspose, h2, ← smul_neg,
      neg_sub]
  · unfold skewMat
    rw [trace_smul, trace_sub, trace_conjTranspose, hA, star_zero, sub_zero, smul_zero]

theorem hermMat_mem {A : Matrix (Fin n) (Fin n) ℂ} (hA : A.trace = 0) :
    hermMat A ∈ suLie n := by
  refine ⟨?_, ?_⟩
  · unfold hermMat
    rw [conjTranspose_smul, conjTranspose_add, conjTranspose_conjTranspose, add_comm,
      ← neg_smul]
    congr 1
    simp only [star_neg, star_div₀, Complex.star_def, Complex.conj_I, map_ofNat]
    ring
  · unfold hermMat
    rw [trace_smul, trace_add, trace_conjTranspose, hA, star_zero, add_zero, smul_zero]

/-- On a skew-Hermitian `X`, the skew part of `z • X` is `(Re z) • X`. -/
theorem skewMat_smul_of_skew (z : ℂ) {X : Matrix (Fin n) (Fin n) ℂ} (hX : Xᴴ = -X) :
    skewMat (z • X) = (z.re : ℂ) • X := by
  unfold skewMat
  rw [conjTranspose_smul, hX, smul_neg, sub_neg_eq_add, ← add_smul, smul_smul]
  congr 1
  rw [Complex.star_def, Complex.add_conj]
  push_cast
  field_simp

/-- On a skew-Hermitian `X`, the rotated Hermitian part of `z • X` is `(Im z) • X`. -/
theorem hermMat_smul_of_skew (z : ℂ) {X : Matrix (Fin n) (Fin n) ℂ} (hX : Xᴴ = -X) :
    hermMat (z • X) = (z.im : ℂ) • X := by
  unfold hermMat
  rw [conjTranspose_smul, hX, smul_neg, ← sub_eq_add_neg, ← sub_smul, smul_smul]
  congr 1
  rw [Complex.star_def, Complex.sub_conj]
  field_simp
  rw [Complex.I_sq]
  push_cast
  ring

theorem skewMat_add (A B : Matrix (Fin n) (Fin n) ℂ) :
    skewMat (A + B) = skewMat A + skewMat B := by
  unfold skewMat
  rw [conjTranspose_add, ← smul_add]
  congr 1
  abel

theorem hermMat_add (A B : Matrix (Fin n) (Fin n) ℂ) :
    hermMat (A + B) = hermMat A + hermMat B := by
  unfold hermMat
  rw [conjTranspose_add, ← smul_add]
  congr 1
  abel

end Decomposition

/-! ## The complexification `ℂ ⊗[ℝ] su(n) ≃ sl(n, ℂ)` -/

section Complexification

variable {n : ℕ}

variable (n) in
/-- The complex-linear extension of the inclusion: `z ⊗ X ↦ z • X`. -/
def complexForward : ℂ ⊗[ℝ] suLie n →ₗ[ℂ] sl (Fin n) ℂ := (toSl n).liftBaseChange ℂ

theorem complexForward_tmul (z : ℂ) (X : suLie n) :
    complexForward n (z ⊗ₜ X) = z • toSl n X := rfl

/-- The skew-Hermitian part of a traceless matrix, as an element of `su(n)`. -/
def skewPart (A : sl (Fin n) ℂ) : suLie n := ⟨skewMat A.1, skewMat_mem A.2⟩

/-- `-i` times the Hermitian part of a traceless matrix, as an element of `su(n)`. -/
def hermPart (A : sl (Fin n) ℂ) : suLie n := ⟨hermMat A.1, hermMat_mem A.2⟩

/-- The inverse map `A ↦ 1 ⊗ skew(A) + i ⊗ (-i·herm(A))`. Only additivity is proved
for it directly; complex linearity of the equivalence comes from `complexForward`. -/
def complexBackward (A : sl (Fin n) ℂ) : ℂ ⊗[ℝ] suLie n :=
  (1 : ℂ) ⊗ₜ skewPart A + Complex.I ⊗ₜ hermPart A

theorem complexBackward_add (A B : sl (Fin n) ℂ) :
    complexBackward (A + B) = complexBackward A + complexBackward B := by
  have hs : skewPart (A + B) = skewPart A + skewPart B := Subtype.ext (skewMat_add A.1 B.1)
  have hh : hermPart (A + B) = hermPart A + hermPart B := Subtype.ext (hermMat_add A.1 B.1)
  unfold complexBackward
  rw [hs, hh, tmul_add, tmul_add]
  abel

theorem complexBackward_forward (x : ℂ ⊗[ℝ] suLie n) :
    complexBackward (complexForward n x) = x := by
  induction x using TensorProduct.inductionOn with
  | tmul z X =>
    rw [complexForward_tmul]
    have hs : skewPart (z • toSl n X) = z.re • X := by
      apply Subtype.ext
      change skewMat (z • X.1) = z.re • X.1
      rw [skewMat_smul_of_skew z X.2.1]
      ext i j
      simp [Complex.real_smul]
    have hh : hermPart (z • toSl n X) = z.im • X := by
      apply Subtype.ext
      change hermMat (z • X.1) = z.im • X.1
      rw [hermMat_smul_of_skew z X.2.1]
      ext i j
      simp [Complex.real_smul]
    unfold complexBackward
    rw [hs, hh, ← smul_tmul, ← smul_tmul, ← add_tmul]
    congr 1
    rw [Complex.real_smul, Complex.real_smul, mul_one]
    exact Complex.re_add_im z
  | add x y hx hy => rw [map_add, complexBackward_add, hx, hy]

theorem complexForward_backward (A : sl (Fin n) ℂ) :
    complexForward n (complexBackward A) = A := by
  unfold complexBackward
  rw [map_add, complexForward_tmul, complexForward_tmul, one_smul]
  apply Subtype.ext
  exact skewMat_add_I_smul_hermMat A.1

theorem complexForward_lie (x y : ℂ ⊗[ℝ] suLie n) :
    complexForward n ⁅x, y⁆ = ⁅complexForward n x, complexForward n y⁆ := by
  induction x using TensorProduct.inductionOn with
  | tmul z X =>
    induction y using TensorProduct.inductionOn with
    | tmul w Y =>
      rw [ExtendScalars.bracket_tmul, complexForward_tmul, complexForward_tmul,
        complexForward_tmul, smul_lie, lie_smul, smul_smul]
      rfl
    | add y v hy hv => simp only [lie_add, map_add, hy, hv]
  | add x v hx hv => simp only [add_lie, map_add, hx, hv]

variable (n) in
/-- **The complexification of `su(n)` is `sl(n, ℂ)`**: `ℂ ⊗[ℝ] su(n) ≃ sl(n, ℂ)` as
complex Lie algebras, `z ⊗ X ↦ z • X`. Both inverse laws and the bracket law are
proved; the Lie structure on the left is Mathlib's `LieAlgebra.ExtendScalars`. -/
def suComplexEquiv : ℂ ⊗[ℝ] suLie n ≃ₗ⁅ℂ⁆ sl (Fin n) ℂ :=
  { complexForward n with
    map_lie' := fun {x y} => complexForward_lie x y
    invFun := complexBackward
    left_inv := complexBackward_forward
    right_inv := complexForward_backward }

theorem suComplexEquiv_tmul (z : ℂ) (X : suLie n) :
    suComplexEquiv n (z ⊗ₜ X) = z • toSl n X := rfl

theorem suComplexEquiv_symm_apply (A : sl (Fin n) ℂ) :
    (suComplexEquiv n).symm A = (1 : ℂ) ⊗ₜ skewPart A + Complex.I ⊗ₜ hermPart A := rfl

end Complexification

/-! ## The Killing form -/

section Killing

variable {n : ℕ}

/-- Base change (Mathlib's `LieModule.traceForm_baseChange`): the Killing form of the
complexification at `1 ⊗ X, 1 ⊗ Y` is the real Killing form of `su(n)`. -/
theorem killingForm_baseChange_one_tmul (X Y : suLie n) :
    killingForm ℂ (ℂ ⊗[ℝ] suLie n) ((1 : ℂ) ⊗ₜ X) ((1 : ℂ) ⊗ₜ Y) =
      (killingForm ℝ (suLie n) X Y : ℂ) := by
  have h := LieModule.traceForm_baseChange ℝ (suLie n) (suLie n) ℂ
  change LieModule.traceForm ℂ (ℂ ⊗[ℝ] suLie n) (ℂ ⊗[ℝ] suLie n) _ _ = _
  rw [h, LinearMap.BilinForm.baseChange_tmul, one_mul, Complex.real_smul, mul_one]

/-- The real Killing form of `su(n)` is the restriction of the complex Killing form of
`sl(n, ℂ)`, read in `ℂ`. -/
theorem killingForm_suLie_eq_killingForm_sl (X Y : suLie n) :
    (killingForm ℝ (suLie n) X Y : ℂ) =
      killingForm ℂ (sl (Fin n) ℂ) (toSl n X) (toSl n Y) := by
  rw [← killingForm_baseChange_one_tmul, ← killingForm_of_equiv_apply (suComplexEquiv n),
    suComplexEquiv_tmul, suComplexEquiv_tmul, one_smul, one_smul]

/-- **The in-house definition is the Killing form.** Mathlib's Killing form of the real
Lie algebra `su(n)` equals `SpecialUnitaryGroup.killingForm`, which `MatrixLieGroup.lean`
defines as `2n·Re tr(XY)`. -/
theorem killingForm_suLie_eq_inHouse (X Y : suLie n) :
    killingForm ℝ (suLie n) X Y =
      PhysProof.SpecialUnitaryGroup.killingForm n (toLieAlg X) (toLieAlg Y) := by
  apply Complex.ofReal_injective
  rw [killingForm_suLie_eq_killingForm_sl,
    PhysProof.SpecialLinearKilling.su_killingForm_eq_killingForm_sl]
  rfl

/-- **Killing form of `su(n)`**: `κ(X, Y) = 2n · Re tr(XY)`, for every `n`. -/
theorem killingForm_suLie_apply (X Y : suLie n) :
    killingForm ℝ (suLie n) X Y =
      2 * (n : ℝ) *
        ((X : Matrix (Fin n) (Fin n) ℂ) * (Y : Matrix (Fin n) (Fin n) ℂ)).trace.re := by
  rw [killingForm_suLie_eq_inHouse]
  rfl

/-- The same formula without taking the real part: `κ(X, Y) = 2n · tr(XY)` in `ℂ`. -/
theorem killingForm_suLie_apply_complex (X Y : suLie n) :
    (killingForm ℝ (suLie n) X Y : ℂ) =
      2 * (n : ℂ) * ((X : Matrix (Fin n) (Fin n) ℂ) * (Y : Matrix (Fin n) (Fin n) ℂ)).trace := by
  rw [killingForm_suLie_eq_killingForm_sl, PhysProof.SpecialLinearKilling.killingForm_sl_apply,
    Fintype.card_fin]
  rfl

/-- **Negative definiteness**: `κ(X, X) < 0` for every nonzero `X ∈ su(n)`. -/
theorem killingForm_suLie_neg {X : suLie n} (hX : X ≠ 0) :
    killingForm ℝ (suLie n) X X < 0 := by
  rw [killingForm_suLie_eq_inHouse]
  exact PhysProof.SpecialUnitaryGroup.killingForm_negative_definite n
    (two_le_of_suLie_ne_zero hX) _ (fun h => hX (Subtype.ext h))

/-- `κ(X, X) ≤ 0` on all of `su(n)`. -/
theorem killingForm_suLie_self_nonpos (X : suLie n) : killingForm ℝ (suLie n) X X ≤ 0 := by
  by_cases hX : X = 0
  · subst hX; simp
  · exact (killingForm_suLie_neg hX).le

/-- `κ(X, X) = 0` exactly at `X = 0`. -/
theorem killingForm_suLie_self_eq_zero_iff (X : suLie n) :
    killingForm ℝ (suLie n) X X = 0 ↔ X = 0 := by
  refine ⟨fun h => ?_, fun h => by subst h; simp⟩
  by_contra hX
  exact (killingForm_suLie_neg hX).ne h

/-- **`su(n)` is Killing** (non-singular Killing form), for every `n`; the proof uses only
negative definiteness. -/
instance instIsKillingSuLie : IsKilling ℝ (suLie n) := by
  constructor
  rw [eq_bot_iff]
  intro X hX
  rw [LieIdeal.mem_killingCompl] at hX
  rw [LieSubmodule.mem_bot]
  by_contra h
  exact (killingForm_suLie_neg h).ne (hX X (LieSubmodule.mem_top _))

/-- Consequence via Mathlib (`LieAlgebra.IsKilling.instSemisimple`): `su(n)` is a
semisimple real Lie algebra. -/
theorem isSemisimple_suLie : IsSemisimple ℝ (suLie n) := inferInstance

theorem killingForm_suLie_nondegenerate : (killingForm ℝ (suLie n)).Nondegenerate :=
  IsKilling.killingForm_nondegenerate ℝ (suLie n)

/-- Cross-check through the equivalence: the complexification is Killing because
`sl(n, ℂ)` is (`SpecialLinearKilling.instIsKillingSl`). -/
instance instIsKillingComplexification : IsKilling ℂ (ℂ ⊗[ℝ] suLie n) :=
  (suComplexEquiv n).symm.isKilling

end Killing

/-! ## Controls -/

section Controls

variable (n : ℕ)

/-- `u(n)`: skew-Hermitian matrices with the trace left free. -/
def uLie : LieSubalgebra ℝ (Matrix (Fin n) (Fin n) ℂ) where
  carrier := {X | Xᴴ = -X}
  zero_mem' := by simp
  add_mem' {X Y} hX hY := by
    change (X + Y)ᴴ = -(X + Y)
    rw [conjTranspose_add, show Xᴴ = -X from hX, show Yᴴ = -Y from hY, neg_add]
  smul_mem' r X hX := by
    change (r • X)ᴴ = -(r • X)
    rw [conjTranspose_smul, show Xᴴ = -X from hX, smul_neg, star_trivial]
  lie_mem' {X Y} hX hY := by
    change (⁅X, Y⁆)ᴴ = -⁅X, Y⁆
    rw [Ring.lie_def, conjTranspose_sub, conjTranspose_mul, conjTranspose_mul,
      show Xᴴ = -X from hX, show Yᴴ = -Y from hY, neg_mul_neg, neg_mul_neg, neg_sub]

/-- The central element `i·1` of `u(n)`. -/
def uCentral : uLie n := ⟨Complex.I • (1 : Matrix (Fin n) (Fin n) ℂ), by
  change (Complex.I • (1 : Matrix (Fin n) (Fin n) ℂ))ᴴ = -(Complex.I • 1)
  rw [conjTranspose_smul, conjTranspose_one, Complex.star_def, Complex.conj_I, neg_smul]⟩

theorem ad_uCentral : LieAlgebra.ad ℝ (uLie n) (uCentral n) = 0 := by
  refine LinearMap.ext fun Y => ?_
  rw [LieAlgebra.ad_apply, LinearMap.zero_apply]
  apply Subtype.ext
  change Complex.I • (1 : Matrix (Fin n) (Fin n) ℂ) * Y.1 - Y.1 * (Complex.I • 1) = 0
  rw [smul_mul_assoc, one_mul, mul_smul_comm, mul_one, sub_self]

/-- **Negative control (drop tracelessness).** `u(n)` is not Killing for `n ≥ 1`: the
central element `i·1` is Killing-orthogonal to everything. So the trace condition in
`suLie` is what makes `instIsKillingSuLie` true. -/
theorem not_isKilling_uLie [NeZero n] : ¬ IsKilling ℝ (uLie n) := by
  intro hK
  have h1 : uCentral n ∈ LieIdeal.killingCompl ℝ (uLie n) ⊤ := by
    rw [LieIdeal.mem_killingCompl]
    intro Y _
    rw [killingForm_apply_apply, ad_uCentral, LinearMap.comp_zero, map_zero]
  rw [hK.killingCompl_top_eq_bot, LieSubmodule.mem_bot] at h1
  have h2 := congrArg (fun X : uLie n => (X : Matrix (Fin n) (Fin n) ℂ) 0 0) h1
  simp [uCentral] at h2

/-- `H = diag(i, -i) = iσ₃`. -/
def matH : Matrix (Fin 2) (Fin 2) ℂ := !![Complex.I, 0; 0, -Complex.I]
/-- `B₁ = iσ₁`. -/
def matB1 : Matrix (Fin 2) (Fin 2) ℂ := !![0, Complex.I; Complex.I, 0]
/-- `B₂ = iσ₂`. -/
def matB2 : Matrix (Fin 2) (Fin 2) ℂ := !![0, 1; -1, 0]

theorem matH_mem : matH ∈ suLie 2 := by
  refine ⟨?_, ?_⟩
  · ext i j; fin_cases i <;> fin_cases j <;> simp [matH]
  · simp [matH, Matrix.trace_fin_two]

theorem matB1_mem : matB1 ∈ suLie 2 := by
  refine ⟨?_, ?_⟩
  · ext i j; fin_cases i <;> fin_cases j <;> simp [matB1]
  · simp [matB1, Matrix.trace_fin_two]

theorem matB2_mem : matB2 ∈ suLie 2 := by
  refine ⟨?_, ?_⟩
  · ext i j; fin_cases i <;> fin_cases j <;> simp [matB2]
  · simp [matB2, Matrix.trace_fin_two]

/-- `H` as an element of `su(2)`. -/
def suH : suLie 2 := ⟨matH, matH_mem⟩

/-- `κ(H, H) = 2·2·Re tr(H²) = -8`, from the formula. -/
theorem killingForm_suH : killingForm ℝ (suLie 2) suH suH = -8 := by
  rw [killingForm_suLie_apply]
  simp [suH, matH, Matrix.trace_fin_two]
  norm_num

/-- Negative control (flip the sign): `κ(H, H)` is not positive. -/
theorem killingForm_suH_not_pos : ¬ 0 < killingForm ℝ (suLie 2) suH suH := by
  rw [killingForm_suH]; norm_num

/-- Negative control (wrong coefficient): `κ(H, H) ≠ n·Re tr(H²) = -4` at `n = 2`; the
factor is `2n`, not `n`. -/
theorem killingForm_suH_ne_half :
    killingForm ℝ (suLie 2) suH suH ≠ (2 : ℝ) * (matH * matH).trace.re := by
  rw [killingForm_suH]
  simp [matH, Matrix.trace_fin_two]
  norm_num

/-- The family `iσ₁, iσ₂, iσ₃` in `su(2)`. -/
def suB : Fin 3 → suLie 2 := ![⟨matB1, matB1_mem⟩, ⟨matB2, matB2_mem⟩, suH]

theorem suB_linearIndependent : LinearIndependent ℝ suB := by
  rw [Fintype.linearIndependent_iff]
  intro g hg
  rw [Fin.sum_univ_three] at hg
  have h00 := congrArg (fun X : suLie 2 => (X : Matrix (Fin 2) (Fin 2) ℂ) 0 0) hg
  have h01 := congrArg (fun X : suLie 2 => (X : Matrix (Fin 2) (Fin 2) ℂ) 0 1) hg
  simp [suB, matB1, matB2, suH, matH, Complex.ext_iff] at h00 h01
  intro i
  fin_cases i <;> simp <;> tauto

/-- `(ad H)²` is diagonal on `iσ₁, iσ₂, iσ₃` with eigenvalues `-4, -4, 0`. -/
theorem ad_suH_sq (i : Fin 3) :
    (LieAlgebra.ad ℝ (suLie 2) suH ∘ₗ LieAlgebra.ad ℝ (suLie 2) suH) (suB i) =
      (![-4, -4, 0] i : ℝ) • suB i := by
  rw [LinearMap.comp_apply, LieAlgebra.ad_apply, LieAlgebra.ad_apply]
  apply Subtype.ext
  change matH * (matH * (suB i).1 - (suB i).1 * matH) -
      (matH * (suB i).1 - (suB i).1 * matH) * matH = (![-4, -4, 0] i : ℝ) • (suB i).1
  fin_cases i <;>
  · ext a b
    fin_cases a <;> fin_cases b <;>
      simp [suB, suH, matH, matB1, matB2, Complex.ext_iff] <;>
      norm_num

/-- **Independent recomputation** of `κ(H, H) = -8` on `su(2)` straight from Mathlib's
definition `tr(ad H ∘ ad H)`, on the basis `iσ₁, iσ₂, iσ₃`. The proof uses neither the
complexification nor `killingForm_sl_apply`; it uses the in-house dimension count
(`finrank_suLie`, from `SpecialUnitaryGroup.liealgebra_dim`) to make the family a basis. -/
theorem killingForm_suH_direct : killingForm ℝ (suLie 2) suH suH = -8 := by
  have hcard : Fintype.card (Fin 3) = Module.finrank ℝ (suLie 2) := by
    rw [finrank_suLie 2 (by norm_num), Fintype.card_fin]
    norm_num
  let b := basisOfLinearIndependentOfCardEqFinrank suB_linearIndependent hcard
  have hb : ∀ j, (LieAlgebra.ad ℝ (suLie 2) suH ∘ₗ LieAlgebra.ad ℝ (suLie 2) suH) (b j) =
      (![-4, -4, 0] j : ℝ) • b j := by
    intro j
    simp only [b, coe_basisOfLinearIndependentOfCardEqFinrank]
    exact ad_suH_sq j
  rw [killingForm_apply_apply, LinearMap.trace_eq_matrix_trace ℝ b, Matrix.trace,
    Fin.sum_univ_three]
  simp only [Matrix.diag, LinearMap.toMatrix_apply, hb, map_smul, Module.Basis.repr_self,
    Finsupp.smul_apply]
  norm_num

end Controls

/-! ## Inline checks -/

#check @suLie
#check @suComplexEquiv
#check @killingForm_suLie_apply
#check @killingForm_suLie_eq_inHouse
#check @killingForm_suLie_neg
#check @instIsKillingSuLie
#check @isSemisimple_suLie

example : IsKilling ℝ (suLie 3) := inferInstance
example : IsSemisimple ℝ (suLie 2) := inferInstance
example : IsKilling ℂ (ℂ ⊗[ℝ] suLie 4) := inferInstance
example (X Y : suLie 3) :
    killingForm ℝ (suLie 3) X Y =
      6 * ((X : Matrix (Fin 3) (Fin 3) ℂ) * (Y : Matrix (Fin 3) (Fin 3) ℂ)).trace.re := by
  rw [killingForm_suLie_apply]; norm_num
example : Module.finrank ℝ (suLie 3) = 8 := by rw [finrank_suLie 3 (by norm_num)]; norm_num
example : ¬ IsKilling ℝ (uLie 2) := not_isKilling_uLie 2
example : suComplexEquiv 2 ((1 : ℂ) ⊗ₜ suH) = toSl 2 suH := by
  rw [suComplexEquiv_tmul, one_smul]
/-- The two routes to `κ(H, H)` agree. -/
example : killingForm ℝ (suLie 2) suH suH = killingForm ℝ (suLie 2) suH suH :=
  killingForm_suH.trans killingForm_suH_direct.symm

/-! ## Kernel guards -/

assert_pure_kernel suLie
assert_pure_kernel mem_suLie_iff
assert_pure_kernel toSl
assert_pure_kernel toSl_val
assert_pure_kernel toLieAlg
assert_pure_kernel two_le_of_suLie_ne_zero
assert_pure_kernel finrank_suLie
assert_pure_kernel skewMat
assert_pure_kernel hermMat
assert_pure_kernel skewMat_add_I_smul_hermMat
assert_pure_kernel skewMat_mem
assert_pure_kernel hermMat_mem
assert_pure_kernel skewMat_smul_of_skew
assert_pure_kernel hermMat_smul_of_skew
assert_pure_kernel skewMat_add
assert_pure_kernel hermMat_add
assert_pure_kernel complexForward
assert_pure_kernel complexForward_tmul
assert_pure_kernel skewPart
assert_pure_kernel hermPart
assert_pure_kernel complexBackward
assert_pure_kernel complexBackward_add
assert_pure_kernel complexBackward_forward
assert_pure_kernel complexForward_backward
assert_pure_kernel complexForward_lie
assert_pure_kernel suComplexEquiv
assert_pure_kernel suComplexEquiv_tmul
assert_pure_kernel suComplexEquiv_symm_apply
assert_pure_kernel killingForm_baseChange_one_tmul
assert_pure_kernel killingForm_suLie_eq_killingForm_sl
assert_pure_kernel killingForm_suLie_eq_inHouse
assert_pure_kernel killingForm_suLie_apply
assert_pure_kernel killingForm_suLie_apply_complex
assert_pure_kernel killingForm_suLie_neg
assert_pure_kernel killingForm_suLie_self_nonpos
assert_pure_kernel killingForm_suLie_self_eq_zero_iff
assert_pure_kernel instIsKillingSuLie
assert_pure_kernel isSemisimple_suLie
assert_pure_kernel killingForm_suLie_nondegenerate
assert_pure_kernel instIsKillingComplexification
assert_pure_kernel uLie
assert_pure_kernel uCentral
assert_pure_kernel ad_uCentral
assert_pure_kernel not_isKilling_uLie
assert_pure_kernel matH
assert_pure_kernel matB1
assert_pure_kernel matB2
assert_pure_kernel matH_mem
assert_pure_kernel matB1_mem
assert_pure_kernel matB2_mem
assert_pure_kernel suH
assert_pure_kernel killingForm_suH
assert_pure_kernel killingForm_suH_not_pos
assert_pure_kernel killingForm_suH_ne_half
assert_pure_kernel suB
assert_pure_kernel suB_linearIndependent
assert_pure_kernel ad_suH_sq
assert_pure_kernel killingForm_suH_direct

#print axioms suComplexEquiv
#print axioms killingForm_suLie_apply
#print axioms killingForm_suLie_apply_complex
#print axioms killingForm_suLie_eq_inHouse
#print axioms killingForm_suLie_eq_killingForm_sl
#print axioms killingForm_suLie_neg
#print axioms instIsKillingSuLie
#print axioms isSemisimple_suLie
#print axioms instIsKillingComplexification
#print axioms finrank_suLie
#print axioms not_isKilling_uLie
#print axioms killingForm_suH
#print axioms killingForm_suH_direct

end PhysProof.SpecialUnitaryRealKilling
