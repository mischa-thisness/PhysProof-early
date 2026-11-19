/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Analysis.Calculus.Deriv.Prod
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.RepresentationTheory.Basic
import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Util.AssertPureKernel

/-!
# The adjoint representation of SU(n) on su(n)

For `g` in the in-house special unitary group `SpecialUnitaryGroup n` and `X` in the
in-house Lie algebra `SpecialUnitaryGroup.LieAlg n` (the skew-Hermitian traceless
`n × n` complex matrices), this module defines

  `Ad g X := g X g†`                                                    (`Ad`).

Unitarity `g† g = 1` keeps `g X g†` skew-Hermitian, and trace cyclicity keeps it
traceless (`Ad_mem`), so `Ad g X ∈ su(n)`. The one identity behind every invariance
statement below is `(g A g†)(g B g†) = g (A B) g†` (`conj_mul_conj`), which uses only
`g† g = 1`.

## What is proved

* Group action: `Ad_one`, `Ad_mul`, `Ad_inv_Ad`, `Ad_Ad_inv`, `Ad_bijective`; the
  group homomorphism `AdPerm n : SU(n) →* Equiv.Perm (su(n))` with `Ad_inv`
  (`Ad g⁻¹` is the inverse permutation of `Ad g`).
* Linearity: `suSubmodule n` is `su(n)` as an `ℝ`-submodule of `Matrix (Fin n) (Fin n) ℂ`,
  and `adRep n : Representation ℝ (SpecialUnitaryGroup n) (suSubmodule n)` is a Mathlib
  representation (a monoid hom into `ℝ`-linear endomorphisms). `adRep_lieAlgEquiv`
  says it is `Ad` transported along the identity-carrier equivalence `lieAlgEquiv`.
* Brackets: with `bracket X Y = XY - YX` and `ad X := bracket X`, `Ad_bracket`
  (`Ad g [X,Y] = [Ad g X, Ad g Y]`), `ad_Ad` (`ad (Ad g X) = Ad g ∘ ad X ∘ Ad g⁻¹`)
  and `ad_bracket_val` (`ad X` is a derivation of the bracket).
* Trace form: `killingForm_Ad` (`κ(Ad g X, Ad g Y) = κ(X, Y)`) and its infinitesimal
  form `killingForm_ad` (`κ([X,Y],Z) + κ(Y,[X,Z]) = 0`).
* Derivative: for `s ↦ Ad(exp(sX)) Y`, every matrix entry has derivative
  `(Ad(exp(tX)) [X,Y])ᵢⱼ` at every `t` (`hasDerivAt_Ad_expMap_apply`); at `t = 0`
  this is `(XY - YX)ᵢⱼ` (`hasDerivAt_Ad_expMap_apply_zero`, `deriv_Ad_expMap_apply_zero`),
  and the same holds for the whole matrix as a map into `Fin n → Fin n → ℂ`
  (`hasDerivAt_Ad_expMap_at`, `hasDerivAt_Ad_expMap`).
* Fixed points and equivariance: `Ad_eq_self_iff` (`Ad g X = X` iff `g` commutes
  with `X`), `Ad_expMap_self` (`Ad(exp X) X = X`), `expMap_Ad`
  (`exp(Ad g X) = g exp(X) g⁻¹`).

## Controls (SU(2), with the in-house generators `T₁, T₂, T₃`)

* Non-triviality: `diagI = diag(-i, i) = exp(π T₃)` (`expMap_pi_T₃`) has
  `Ad diagI T₁ = -T₁` (`Ad_diagI_T₁_val`) while `Ad diagI T₃ = T₃` (`Ad_diagI_T₃`).
  Hence `Ad_ne_id`, `AdPerm_ne_one` and `not_forall_Ad_eq_self`: the adjoint action
  is not the identity. For `n = 1` it is the identity (`Ad_su_one`), because
  `su(1) = 0`, so every general statement above also holds in that degenerate model;
  the SU(2) controls are what separate this `Ad` from an identity map.
* Derivative: `d/ds (Ad(exp(s T₃)) T₁)₀₁ |₀ = -1/2`, the `(0,1)` entry of `T₂ = [T₃,T₁]`
  (`hasDerivAt_Ad_expMap_T₃_T₁`). The sign-flipped mutant `[T₁,T₃]`, whose `(0,1)`
  entry is `+1/2`, is refuted (`not_hasDerivAt_Ad_expMap_T₃_T₁_flipped`).
* Unitarity is load-bearing: `squeeze = diag(2, 1/2)` has determinant `1` but is not
  unitary, and `squeeze · T₁ · squeeze⁻¹` is not skew-Hermitian (`squeeze_control`).
  Conjugation by a non-unitary `g` with `g†` in place of `g⁻¹` also changes the
  trace form (`squeeze_changes_trace_form`).
* The kernel of `Ad` is not trivial: `exp(2π T₃) = -1` (`expMap_two_pi_T₃`), `-1 ≠ 1`,
  and `Ad(-1) = id` (`Ad_negOne`), so `AdPerm 2` is not injective
  (`AdPerm_not_injective`). This is the familiar statement that a 2π rotation
  changes the sign of a spin-1/2 doublet and fixes every adjoint direction.

## What is not proved here

* Continuity or smoothness of `g ↦ Ad g` (no topology is put on `LieAlg n`).
* The operator identity `Ad(exp X) = exp(ad X)`. The derivative statements are
  entrywise or as maps into `Fin n → Fin n → ℂ`. No statement uses an operator norm.
* That the kernel of `Ad` on SU(2) is exactly `{±1}`. Only `-1 ∈ ker` is shown.
  Surjectivity onto the isometry group of the trace form is also not proved.
* The in-house `SpecialUnitaryGroup.killingForm n X Y` is *defined* in
  `MatrixLieGroup.lean` as `2n · Re tr(XY)`. Invariance is proved for that formula.
  That it equals `tr(ad X ∘ ad Y)` for `su(n)` as a real Lie algebra is not proved
  here. `SpecialLinearKilling.lean` relates it to the Killing form of `sl(n, ℂ)`.
* No `LieRing`/`LieAlgebra` instance is installed on `LieAlg n`, and no global
  instance of any kind is added. The matrix norm used in the derivative proof is a
  local `let` inside one proof.

The identity placeholders `Connection.adjointAction` (FiberBundle/Connection.lean),
`Representations.adjointRep` (identity on `LieAlgebraOf G`) and the trivial-only
`YangMillsClassical.AdjointRep` are neither changed nor rewired. This module adds new
declarations under `PhysProof.SpecialUnitaryAdjoint` only, and nothing in the tree
consumes them yet.
-/

noncomputable section

namespace PhysProof.SpecialUnitaryAdjoint

open Matrix
open PhysProof.SpecialUnitaryGroup (LieAlg expMap killingForm)

variable {n : ℕ}

/-! ## Unitarity bookkeeping -/

/-- The identity of `SU(n)` is the identity matrix. -/
@[simp] theorem one_val : (1 : SpecialUnitaryGroup n).val = 1 := rfl

/-- The product in `SU(n)` is the matrix product. -/
@[simp] theorem mul_val (g h : SpecialUnitaryGroup n) : (g * h).val = g.val * h.val := rfl

/-- The inverse in `SU(n)` is the conjugate transpose. -/
@[simp] theorem inv_val (g : SpecialUnitaryGroup n) : (g⁻¹).val = g.valᴴ := rfl

/-- `g g† = 1` for `g ∈ SU(n)` (the defining condition). -/
theorem val_mul_conjTranspose (g : SpecialUnitaryGroup n) : g.val * g.valᴴ = 1 := g.prop.1

/-- `g† g = 1` for `g ∈ SU(n)`: a one-sided inverse of a square matrix is two-sided. -/
theorem conjTranspose_mul_val (g : SpecialUnitaryGroup n) : g.valᴴ * g.val = 1 :=
  mul_eq_one_comm.mp g.prop.1

/-- Elements of `su(n)` are determined by their matrices. -/
theorem lieAlg_ext {X Y : LieAlg n} (h : X.val = Y.val) : X = Y := Subtype.ext h

/-! ## The adjoint action -/

/-- Conjugation `M ↦ g M g†` by `g ∈ SU(n)` keeps a matrix skew-Hermitian and
traceless. The hypothesis `g† g = 1` is used in the trace part. Without unitarity
the skew-Hermitian part fails (`SU2Control.squeeze_control`). -/
theorem Ad_mem (g : SpecialUnitaryGroup n) {M : Matrix (Fin n) (Fin n) ℂ}
    (hM : Mᴴ = -M ∧ M.trace = 0) :
    (g.val * M * g.valᴴ)ᴴ = -(g.val * M * g.valᴴ) ∧ (g.val * M * g.valᴴ).trace = 0 := by
  refine ⟨?_, ?_⟩
  · rw [conjTranspose_mul, conjTranspose_mul, conjTranspose_conjTranspose, hM.1]
    simp only [Matrix.neg_mul, Matrix.mul_neg, Matrix.mul_assoc]
  · rw [Matrix.trace_mul_comm, ← Matrix.mul_assoc, conjTranspose_mul_val, Matrix.one_mul, hM.2]

/-- **The adjoint action** of `SU(n)` on `su(n)`: `Ad g X = g X g† = g X g⁻¹`. -/
def Ad (g : SpecialUnitaryGroup n) (X : LieAlg n) : LieAlg n :=
  ⟨g.val * X.val * g.valᴴ, Ad_mem g X.prop⟩

/-- The matrix of `Ad g X` is `g X g†`. -/
@[simp] theorem Ad_val (g : SpecialUnitaryGroup n) (X : LieAlg n) :
    (Ad g X).val = g.val * X.val * g.valᴴ := rfl

/-- `Ad 1 = id`. -/
theorem Ad_one (X : LieAlg n) : Ad 1 X = X := by
  apply lieAlg_ext; simp

/-- `Ad (g h) = Ad g ∘ Ad h`. -/
theorem Ad_mul (g h : SpecialUnitaryGroup n) (X : LieAlg n) :
    Ad (g * h) X = Ad g (Ad h X) := by
  apply lieAlg_ext; simp [conjTranspose_mul, Matrix.mul_assoc]

/-- The matrix of `Ad g⁻¹ X` is `g† X g`. -/
theorem Ad_inv_val (g : SpecialUnitaryGroup n) (X : LieAlg n) :
    (Ad g⁻¹ X).val = g.valᴴ * X.val * g.val := by
  simp

/-- `Ad g⁻¹` undoes `Ad g`. -/
theorem Ad_inv_Ad (g : SpecialUnitaryGroup n) (X : LieAlg n) : Ad g⁻¹ (Ad g X) = X := by
  rw [← Ad_mul, inv_mul_cancel, Ad_one]

/-- `Ad g` undoes `Ad g⁻¹`. -/
theorem Ad_Ad_inv (g : SpecialUnitaryGroup n) (X : LieAlg n) : Ad g (Ad g⁻¹ X) = X := by
  rw [← Ad_mul, mul_inv_cancel, Ad_one]

/-- Each `Ad g` is a bijection of `su(n)`. -/
theorem Ad_bijective (g : SpecialUnitaryGroup n) : Function.Bijective (Ad g) :=
  ⟨Function.LeftInverse.injective (Ad_inv_Ad g), Function.RightInverse.surjective (Ad_Ad_inv g)⟩

/-- The adjoint action as a group homomorphism `SU(n) →* Perm(su(n))`. -/
def AdPerm (n : ℕ) : SpecialUnitaryGroup n →* Equiv.Perm (LieAlg n) where
  toFun g := ⟨Ad g, Ad g⁻¹, Ad_inv_Ad g, Ad_Ad_inv g⟩
  map_one' := Equiv.ext Ad_one
  map_mul' g h := Equiv.ext (Ad_mul g h)

/-- `AdPerm n g` acts as `Ad g`. -/
@[simp] theorem AdPerm_apply (g : SpecialUnitaryGroup n) (X : LieAlg n) :
    AdPerm n g X = Ad g X := rfl

/-- `Ad g⁻¹` is the inverse permutation of `Ad g`. -/
theorem Ad_inv (g : SpecialUnitaryGroup n) :
    (AdPerm n g⁻¹ : LieAlg n → LieAlg n) = (AdPerm n g).symm := by
  rw [map_inv]; rfl

/-! ## The real-linear representation -/

/-- `su(n)` as an `ℝ`-submodule of `Matrix (Fin n) (Fin n) ℂ`: the skew-Hermitian
traceless matrices (the same carrier as `LieAlg n`). -/
def suSubmodule (n : ℕ) : Submodule ℝ (Matrix (Fin n) (Fin n) ℂ) where
  carrier := {X | Xᴴ = -X ∧ X.trace = 0}
  zero_mem' := ⟨by simp, by simp⟩
  add_mem' := fun ha hb =>
    ⟨by rw [conjTranspose_add, ha.1, hb.1, neg_add], by rw [trace_add, ha.2, hb.2, add_zero]⟩
  smul_mem' := fun r X hX =>
    ⟨by simp [conjTranspose_smul, hX.1, smul_neg], by rw [trace_smul, hX.2, smul_zero]⟩

/-- Membership in `suSubmodule n` is the defining condition of `LieAlg n`. -/
theorem mem_suSubmodule {M : Matrix (Fin n) (Fin n) ℂ} :
    M ∈ suSubmodule n ↔ Mᴴ = -M ∧ M.trace = 0 := Iff.rfl

/-- The in-house subtype `LieAlg n` and `suSubmodule n` have the same elements. -/
def lieAlgEquiv (n : ℕ) : LieAlg n ≃ suSubmodule n where
  toFun X := ⟨X.val, X.prop⟩
  invFun Y := ⟨Y.val, Y.prop⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- Conjugation `M ↦ g M g†` as an `ℝ`-linear map on all `n × n` complex matrices. -/
def conjLinear (g : SpecialUnitaryGroup n) :
    Matrix (Fin n) (Fin n) ℂ →ₗ[ℝ] Matrix (Fin n) (Fin n) ℂ where
  toFun M := g.val * M * g.valᴴ
  map_add' M N := by simp only [Matrix.mul_add, Matrix.add_mul]
  map_smul' r M := by simp only [Matrix.mul_smul, Matrix.smul_mul, RingHom.id_apply]

/-- **The adjoint representation** of `SU(n)` on the real vector space `su(n)`, as a
Mathlib `Representation`: a monoid homomorphism into `ℝ`-linear endomorphisms. -/
def adRep (n : ℕ) : Representation ℝ (SpecialUnitaryGroup n) (suSubmodule n) where
  toFun g := (conjLinear g).restrict (fun _ hM => Ad_mem g hM)
  map_one' := LinearMap.ext fun M => Subtype.ext (by simp [conjLinear, LinearMap.restrict_apply])
  map_mul' g h := LinearMap.ext fun M => Subtype.ext (by
    simp [conjLinear, LinearMap.restrict_apply, conjTranspose_mul, Matrix.mul_assoc])

/-- The matrix of `adRep n g M` is `g M g†`. -/
@[simp] theorem adRep_apply_val (g : SpecialUnitaryGroup n) (M : suSubmodule n) :
    (adRep n g M).val = g.val * M.val * g.valᴴ := rfl

/-- `adRep` is `Ad` transported along `lieAlgEquiv`. -/
theorem adRep_lieAlgEquiv (g : SpecialUnitaryGroup n) (X : LieAlg n) :
    adRep n g (lieAlgEquiv n X) = lieAlgEquiv n (Ad g X) := rfl

/-! ## Brackets and `ad` -/

/-- The commutator of two elements of `su(n)` is in `su(n)`. -/
theorem bracket_mem (X Y : LieAlg n) :
    (X.val * Y.val - Y.val * X.val)ᴴ = -(X.val * Y.val - Y.val * X.val) ∧
      (X.val * Y.val - Y.val * X.val).trace = 0 := by
  refine ⟨?_, ?_⟩
  · rw [conjTranspose_sub, conjTranspose_mul, conjTranspose_mul, X.prop.1, Y.prop.1]
    simp only [Matrix.neg_mul, Matrix.mul_neg, neg_neg, neg_sub]
  · rw [Matrix.trace_sub, Matrix.trace_mul_comm, sub_self]

/-- The Lie bracket `[X, Y] = XY - YX` on `su(n)`. -/
def bracket (X Y : LieAlg n) : LieAlg n := ⟨X.val * Y.val - Y.val * X.val, bracket_mem X Y⟩

/-- The matrix of `[X, Y]` is `XY - YX`. -/
@[simp] theorem bracket_val (X Y : LieAlg n) :
    (bracket X Y).val = X.val * Y.val - Y.val * X.val := rfl

/-- The adjoint map of the Lie algebra: `ad X Y = [X, Y]`. -/
def ad (X : LieAlg n) (Y : LieAlg n) : LieAlg n := bracket X Y

/-- The matrix of `ad X Y` is `XY - YX`. -/
@[simp] theorem ad_val (X Y : LieAlg n) : (ad X Y).val = X.val * Y.val - Y.val * X.val := rfl

/-- The hinge identity: `(g A g†)(g B g†) = g (A B) g†`, from `g† g = 1`. -/
theorem conj_mul_conj (g : SpecialUnitaryGroup n) (A B : Matrix (Fin n) (Fin n) ℂ) :
    g.val * A * g.valᴴ * (g.val * B * g.valᴴ) = g.val * (A * B) * g.valᴴ := by
  calc g.val * A * g.valᴴ * (g.val * B * g.valᴴ)
      = g.val * A * (g.valᴴ * g.val) * B * g.valᴴ := by simp only [Matrix.mul_assoc]
    _ = g.val * (A * B) * g.valᴴ := by
        rw [conjTranspose_mul_val, Matrix.mul_one]; simp only [Matrix.mul_assoc]

/-- **`Ad g` is a Lie algebra automorphism**: `Ad g [X, Y] = [Ad g X, Ad g Y]`. -/
theorem Ad_bracket (g : SpecialUnitaryGroup n) (X Y : LieAlg n) :
    Ad g (bracket X Y) = bracket (Ad g X) (Ad g Y) := by
  apply lieAlg_ext
  simp only [Ad_val, bracket_val, conj_mul_conj, Matrix.mul_sub, Matrix.sub_mul]

/-- Equivariance of `ad`: `ad (Ad g X) = Ad g ∘ ad X ∘ Ad g⁻¹`. -/
theorem ad_Ad (g : SpecialUnitaryGroup n) (X Y : LieAlg n) :
    ad (Ad g X) Y = Ad g (ad X (Ad g⁻¹ Y)) := by
  rw [ad, ad, Ad_bracket, Ad_Ad_inv]

/-- `ad X` is a derivation of the bracket (the Jacobi identity), as matrices:
`[X, [Y, Z]] = [[X, Y], Z] + [Y, [X, Z]]`. -/
theorem ad_bracket_val (X Y Z : LieAlg n) :
    (ad X (bracket Y Z)).val = (bracket (ad X Y) Z).val + (bracket Y (ad X Z)).val := by
  simp only [ad_val, bracket_val]
  noncomm_ring

/-! ## Invariance of the trace form -/

/-- Conjugation by `g ∈ SU(n)` preserves the trace of any matrix. -/
theorem trace_conj (g : SpecialUnitaryGroup n) (B : Matrix (Fin n) (Fin n) ℂ) :
    (g.val * B * g.valᴴ).trace = B.trace := by
  rw [Matrix.trace_mul_comm, ← Matrix.mul_assoc, conjTranspose_mul_val, Matrix.one_mul]

/-- **`Ad`-invariance of the in-house Killing form** `κ(X, Y) = 2n · Re tr(XY)`:
`κ(Ad g X, Ad g Y) = κ(X, Y)` for every `g ∈ SU(n)`. The statement is about the
formula that `MatrixLieGroup.lean` uses as its definition. -/
theorem killingForm_Ad (g : SpecialUnitaryGroup n) (X Y : LieAlg n) :
    killingForm n (Ad g X) (Ad g Y) = killingForm n X Y := by
  unfold killingForm
  rw [Ad_val, Ad_val, conj_mul_conj, trace_conj]

/-- Infinitesimal invariance (`ad X` is skew for `κ`):
`κ([X, Y], Z) + κ(Y, [X, Z]) = 0`. -/
theorem killingForm_ad (X Y Z : LieAlg n) :
    killingForm n (ad X Y) Z + killingForm n Y (ad X Z) = 0 := by
  unfold killingForm
  simp only [ad_val]
  have h : ((X.val * Y.val - Y.val * X.val) * Z.val).trace +
      (Y.val * (X.val * Z.val - Z.val * X.val)).trace = 0 := by
    rw [Matrix.sub_mul, Matrix.mul_sub, Matrix.trace_sub, Matrix.trace_sub]
    have h1 : (X.val * Y.val * Z.val).trace = (Y.val * (Z.val * X.val)).trace := by
      rw [Matrix.trace_mul_comm, ← Matrix.mul_assoc, Matrix.trace_mul_comm]
    rw [h1]; simp only [Matrix.mul_assoc]; ring
  have h2 := congrArg Complex.re h
  rw [Complex.add_re, Complex.zero_re] at h2
  linear_combination 2 * (n : ℝ) * h2

/-! ## Fixed points and equivariance of `exp` -/

/-- `Ad g X = X` exactly when `g` commutes with `X`. -/
theorem Ad_eq_self_iff (g : SpecialUnitaryGroup n) (X : LieAlg n) :
    Ad g X = X ↔ Commute g.val X.val := by
  constructor
  · intro h
    have hv : g.val * X.val * g.valᴴ = X.val := congrArg Subtype.val h
    show g.val * X.val = X.val * g.val
    calc g.val * X.val = g.val * X.val * (g.valᴴ * g.val) := by
          rw [conjTranspose_mul_val, Matrix.mul_one]
      _ = (g.val * X.val * g.valᴴ) * g.val := by simp only [Matrix.mul_assoc]
      _ = X.val * g.val := by rw [hv]
  · intro h
    apply lieAlg_ext
    rw [Ad_val, h.eq, Matrix.mul_assoc, val_mul_conjTranspose, Matrix.mul_one]

/-- The matrix of `expMap n X` is the matrix exponential of `X`. -/
theorem expMap_val (X : LieAlg n) : (expMap n X).val = NormedSpace.exp X.val := rfl

/-- A one-parameter subgroup fixes its own generator: `Ad(exp X) X = X`. -/
theorem Ad_expMap_self (X : LieAlg n) : Ad (expMap n X) X = X :=
  (Ad_eq_self_iff _ _).mpr ((Commute.refl X.val).exp_left)

/-- The underlying unit of the matrix ring of an element of `SU(n)`. -/
def toMatrixUnits (g : SpecialUnitaryGroup n) : (Matrix (Fin n) (Fin n) ℂ)ˣ :=
  ⟨g.val, g.valᴴ, val_mul_conjTranspose g, conjTranspose_mul_val g⟩

/-- The exponential map is `Ad`-equivariant: `exp(Ad g X) = g exp(X) g⁻¹`. -/
theorem expMap_Ad (g : SpecialUnitaryGroup n) (X : LieAlg n) :
    expMap n (Ad g X) = g * expMap n X * g⁻¹ := by
  apply Subtype.ext
  rw [expMap_val, Ad_val, mul_val, mul_val, inv_val, expMap_val]
  exact Matrix.exp_units_conj (toMatrixUnits g) X.val

/-! ## The derivative of `Ad` along one-parameter subgroups -/

/-- Real multiples of an element of `su(n)` stay in `su(n)`. -/
theorem rsmul_mem (t : ℝ) (X : LieAlg n) :
    ((t : ℂ) • X.val)ᴴ = -((t : ℂ) • X.val) ∧ ((t : ℂ) • X.val).trace = 0 := by
  refine ⟨?_, ?_⟩
  · rw [conjTranspose_smul, X.prop.1, Complex.star_def, Complex.conj_ofReal, smul_neg]
  · rw [Matrix.trace_smul, X.prop.2, smul_zero]

/-- Real scalar multiplication `t • X` on `su(n)`. -/
def rsmul (t : ℝ) (X : LieAlg n) : LieAlg n := ⟨(t : ℂ) • X.val, rsmul_mem t X⟩

/-- The matrix of `rsmul t X` is `t • X`. -/
@[simp] theorem rsmul_val (t : ℝ) (X : LieAlg n) : (rsmul t X).val = (t : ℂ) • X.val := rfl

/-- `exp(0 · X) = 1`. -/
theorem expMap_rsmul_zero (X : LieAlg n) : expMap n (rsmul 0 X) = 1 := by
  apply Subtype.ext
  rw [expMap_val, rsmul_val, Complex.ofReal_zero, zero_smul, NormedSpace.exp_zero]
  rfl

/-- Along `s ↦ exp(sX)`: `Ad(exp(sX)) Y = exp(sX) · Y · exp(-sX)`, as matrices. -/
theorem Ad_expMap_rsmul_val (X Y : LieAlg n) (s : ℝ) :
    (Ad (expMap n (rsmul s X)) Y).val =
      NormedSpace.exp (s • X.val) * Y.val * NormedSpace.exp (s • (-X.val)) := by
  rw [Ad_val, expMap_val, rsmul_val, ← Matrix.exp_conjTranspose, (rsmul_mem s X).1,
    Complex.coe_smul, ← smul_neg]

set_option maxSynthPendingDepth 8 in
/-- **The derivative of `Ad` is `ad`**, entrywise and at every time: each entry of
`s ↦ Ad(exp(sX)) Y` has derivative `(Ad(exp(tX)) [X, Y])ᵢⱼ` at `s = t`.
The proof uses the `ℓ∞`-operator norm on matrices only as a local `let`. The
statement itself is about scalar entries and depends on no choice of norm. -/
theorem hasDerivAt_Ad_expMap_apply (X Y : LieAlg n) (t : ℝ) (i j : Fin n) :
    HasDerivAt (fun s : ℝ => (Ad (expMap n (rsmul s X)) Y).val i j)
      ((Ad (expMap n (rsmul t X)) (ad X Y)).val i j) t := by
  have hf : (fun s : ℝ => (Ad (expMap n (rsmul s X)) Y).val i j) =
      fun s : ℝ => (NormedSpace.exp (s • X.val) * Y.val * NormedSpace.exp (s • (-X.val))) i j := by
    funext s; rw [Ad_expMap_rsmul_val]
  have hv : (Ad (expMap n (rsmul t X)) (ad X Y)).val i j =
      (NormedSpace.exp (t • X.val) * X.val * Y.val * NormedSpace.exp (t • (-X.val)) +
        NormedSpace.exp (t • X.val) * Y.val * ((-X.val) * NormedSpace.exp (t • (-X.val)))) i j := by
    have hm : NormedSpace.exp (t • X.val) * (X.val * Y.val - Y.val * X.val) *
          NormedSpace.exp (t • (-X.val)) =
        NormedSpace.exp (t • X.val) * X.val * Y.val * NormedSpace.exp (t • (-X.val)) +
          NormedSpace.exp (t • X.val) * Y.val * ((-X.val) * NormedSpace.exp (t • (-X.val))) := by
      noncomm_ring
    rw [Ad_expMap_rsmul_val, ad_val, hm]
  rw [hf, hv]
  let _ := Matrix.linftyOpNormedAddCommGroup (α := ℂ) (m := Fin n) (n := Fin n)
  let _ := Matrix.linftyOpNormedRing (α := ℂ) (n := Fin n)
  let _ := Matrix.linftyOpNormedAlgebra (α := ℂ) (n := Fin n) (R := ℝ)
  have h1 : HasDerivAt (fun s : ℝ => NormedSpace.exp (s • X.val))
      (NormedSpace.exp (t • X.val) * X.val) t := hasDerivAt_exp_smul_const X.val t
  have h2 : HasDerivAt (fun s : ℝ => NormedSpace.exp (s • (-X.val)))
      ((-X.val) * NormedSpace.exp (t • (-X.val))) t := hasDerivAt_exp_smul_const' (-X.val) t
  have h3 := (h1.mul_const Y.val).fun_mul h2
  let L : Matrix (Fin n) (Fin n) ℂ →L[ℝ] ℂ :=
    { toLinearMap := Matrix.entryLinearMap ℝ ℂ i j
      cont := (continuous_apply j).comp (continuous_apply i) }
  exact L.hasFDerivAt.comp_hasDerivAt t h3

/-- At `t = 0`: `d/ds (Ad(exp(sX)) Y)ᵢⱼ |_{s=0} = (XY - YX)ᵢⱼ`. -/
theorem hasDerivAt_Ad_expMap_apply_zero (X Y : LieAlg n) (i j : Fin n) :
    HasDerivAt (fun s : ℝ => (Ad (expMap n (rsmul s X)) Y).val i j)
      ((X.val * Y.val - Y.val * X.val) i j) 0 := by
  have h := hasDerivAt_Ad_expMap_apply X Y 0 i j
  rwa [expMap_rsmul_zero, Ad_one, ad_val] at h

/-- The same derivative at `0`, written with `deriv`. -/
theorem deriv_Ad_expMap_apply_zero (X Y : LieAlg n) (i j : Fin n) :
    deriv (fun s : ℝ => (Ad (expMap n (rsmul s X)) Y).val i j) 0 =
      (X.val * Y.val - Y.val * X.val) i j :=
  (hasDerivAt_Ad_expMap_apply_zero X Y i j).deriv

/-- The whole matrix at time `t`, as a map into `Fin n → Fin n → ℂ` with its product
norm: the derivative of `s ↦ Ad(exp(sX)) Y` at `t` is `Ad(exp(tX)) [X, Y]`. -/
theorem hasDerivAt_Ad_expMap_at (X Y : LieAlg n) (t : ℝ) :
    HasDerivAt (fun s : ℝ => Matrix.of.symm (Ad (expMap n (rsmul s X)) Y).val)
      (Matrix.of.symm (Ad (expMap n (rsmul t X)) (ad X Y)).val) t := by
  rw [hasDerivAt_pi]; intro i
  rw [hasDerivAt_pi]; intro j
  exact hasDerivAt_Ad_expMap_apply X Y t i j

/-- **`d/dt Ad(exp(tX)) Y |_{t=0} = XY - YX`**, for the whole matrix as a map into
`Fin n → Fin n → ℂ`. -/
theorem hasDerivAt_Ad_expMap (X Y : LieAlg n) :
    HasDerivAt (fun s : ℝ => Matrix.of.symm (Ad (expMap n (rsmul s X)) Y).val)
      (Matrix.of.symm (X.val * Y.val - Y.val * X.val)) 0 := by
  rw [hasDerivAt_pi]; intro i
  rw [hasDerivAt_pi]; intro j
  exact hasDerivAt_Ad_expMap_apply_zero X Y i j

/-! ## The degenerate model `n = 1` -/

/-- `su(1) = 0`: a traceless `1 × 1` matrix is zero. -/
theorem su_one_val_eq_zero (X : LieAlg 1) : X.val = 0 := by
  ext i j
  have hi : i = 0 := Subsingleton.elim i 0
  have hj : j = 0 := Subsingleton.elim j 0
  subst hi; subst hj
  have h := X.prop.2
  rw [Matrix.trace_fin_one] at h
  exact h

/-- On `SU(1)` the adjoint action is the identity, because `su(1) = 0`. Every
general theorem of this module therefore also holds for an identity action in this
model. The SU(2) controls below show that `Ad` is not the identity in general. -/
theorem Ad_su_one (g : SpecialUnitaryGroup 1) (X : LieAlg 1) : Ad g X = X := by
  apply lieAlg_ext
  rw [Ad_val, su_one_val_eq_zero X, Matrix.mul_zero, Matrix.zero_mul]

/-! ## SU(2) controls -/

namespace SU2Control

open PhysProof.SpecialUnitaryGroup.SU2 (T₁ T₂ T₃ pauli_comm_T3_T1)

/-- `diag(-i, i)` is special unitary. -/
theorem diagI_mem :
    !![-Complex.I, 0; 0, Complex.I] * (!![-Complex.I, 0; 0, Complex.I])ᴴ = 1 ∧
      (!![-Complex.I, 0; 0, Complex.I] : Matrix (Fin 2) (Fin 2) ℂ).det = 1 := by
  refine ⟨?_, ?_⟩
  · ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply, Complex.conj_I]
  · simp [Matrix.det_fin_two]

/-- The element `diag(-i, i)` of `SU(2)`. It equals `exp(π T₃)` (`expMap_pi_T₃`). -/
def diagI : SpecialUnitaryGroup 2 := ⟨!![-Complex.I, 0; 0, Complex.I], diagI_mem⟩

/-- The matrix of `diagI`. -/
theorem diagI_val : diagI.val = !![-Complex.I, 0; 0, Complex.I] := rfl

/-- The matrix of the in-house generator `T₁`. -/
theorem T₁_val : T₁.val = !![0, -(Complex.I / 2); -(Complex.I / 2), 0] := rfl

/-- The matrix of the in-house generator `T₂`. -/
theorem T₂_val : T₂.val = !![(0 : ℂ), -1 / 2; 1 / 2, 0] := rfl

/-- The matrix of the in-house generator `T₃`. -/
theorem T₃_val : T₃.val = !![-(Complex.I / 2 : ℂ), 0; 0, Complex.I / 2] := rfl

/-- `diagI` is on the one-parameter subgroup generated by `T₃`: `exp(π T₃) = diag(-i, i)`. -/
theorem expMap_pi_T₃ : expMap 2 (rsmul Real.pi T₃) = diagI := by
  apply Subtype.ext
  rw [expMap_val, rsmul_val, diagI_val]
  have hd : ((Real.pi : ℂ) • T₃.val) =
      Matrix.diagonal ![-(Real.pi : ℂ) / 2 * Complex.I, (Real.pi : ℂ) / 2 * Complex.I] := by
    rw [T₃_val]
    ext i j; fin_cases i <;> fin_cases j <;> simp <;> ring
  rw [hd, Matrix.exp_diagonal, Pi.exp_def]
  simp_rw [← Complex.exp_eq_exp_ℂ]
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [Complex.exp_neg_pi_div_two_mul_I, Complex.exp_pi_div_two_mul_I]

/-- `Ad(diag(-i, i))` reverses `T₁`: `diagI · T₁ · diagI† = -T₁`. -/
theorem Ad_diagI_T₁_val : (Ad diagI T₁).val = -T₁.val := by
  rw [Ad_val, diagI_val, T₁_val]
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply, Complex.conj_I] <;>
    ring_nf <;> simp <;> ring

/-- `Ad(diag(-i, i))` fixes `T₃`, the generator of its own one-parameter subgroup. -/
theorem Ad_diagI_T₃ : Ad diagI T₃ = T₃ := by
  apply lieAlg_ext
  rw [Ad_val, diagI_val, T₃_val]
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply, Complex.conj_I] <;>
    ring_nf <;> simp <;> ring

/-- `T₁ ≠ 0`. -/
theorem T₁_val_ne_zero : T₁.val ≠ 0 := by
  intro h
  have h01 := congrFun (congrFun h 0) 1
  rw [T₁_val] at h01
  simp at h01

/-- `Ad diagI` moves `T₁`. -/
theorem Ad_diagI_T₁_ne : Ad diagI T₁ ≠ T₁ := by
  intro h
  have hv := congrArg Subtype.val h
  rw [Ad_diagI_T₁_val] at hv
  have h2 : (2 : ℂ) • T₁.val = 0 := by
    rw [two_smul]; nth_rewrite 1 [← hv]; simp
  exact T₁_val_ne_zero ((smul_eq_zero.mp h2).resolve_left two_ne_zero)

/-- **`Ad` is not the identity**: on `SU(2)`, `Ad diagI ≠ id`. -/
theorem Ad_ne_id : Ad diagI ≠ id := fun h => Ad_diagI_T₁_ne (congrFun h T₁)

/-- The identity-placeholder claim "`Ad g X = X` for all `g, X`" is false on `SU(2)`. -/
theorem not_forall_Ad_eq_self : ¬ ∀ (g : SpecialUnitaryGroup 2) (X : LieAlg 2), Ad g X = X :=
  fun h => Ad_diagI_T₁_ne (h diagI T₁)

/-- The permutation `AdPerm 2 diagI` is not the identity permutation. -/
theorem AdPerm_ne_one : AdPerm 2 diagI ≠ 1 := fun h =>
  Ad_diagI_T₁_ne (by simpa using congrArg (fun e : Equiv.Perm (LieAlg 2) => e T₁) h)

/-- `ad T₃ T₁ = T₂` (the in-house structure equation `[T₃, T₁] = T₂`). -/
theorem ad_T₃_T₁ : (ad T₃ T₁).val = T₂.val := by
  rw [ad_val, pauli_comm_T3_T1]

/-- Concrete derivative: `d/ds (Ad(exp(s T₃)) T₁)₀₁ |₀ = -1/2`, the `(0,1)` entry of
`T₂ = [T₃, T₁]`. -/
theorem hasDerivAt_Ad_expMap_T₃_T₁ :
    HasDerivAt (fun s : ℝ => (Ad (expMap 2 (rsmul s T₃)) T₁).val 0 1) (-1 / 2) 0 := by
  have h := hasDerivAt_Ad_expMap_apply_zero T₃ T₁ 0 1
  rw [pauli_comm_T3_T1] at h
  convert h using 1
  rw [T₂_val]; simp

/-- Negative control, the sign-flipped mutant: the derivative is not `(YX - XY)ᵢⱼ`.
For `X = T₃`, `Y = T₁` the flipped value at `(0,1)` is `+1/2`, and derivatives are
unique. -/
theorem not_hasDerivAt_Ad_expMap_T₃_T₁_flipped :
    ¬ HasDerivAt (fun s : ℝ => (Ad (expMap 2 (rsmul s T₃)) T₁).val 0 1)
      ((T₁.val * T₃.val - T₃.val * T₁.val) 0 1) 0 := by
  intro h
  have hu := h.unique hasDerivAt_Ad_expMap_T₃_T₁
  have hflip : (T₁.val * T₃.val - T₃.val * T₁.val) 0 1 = 1 / 2 := by
    rw [← neg_sub, pauli_comm_T3_T1, T₂_val]; simp; norm_num
  rw [hflip] at hu
  norm_num at hu

/-- `diag(2, 1/2)`: determinant one, not unitary. -/
def squeeze : Matrix (Fin 2) (Fin 2) ℂ := !![2, 0; 0, 1 / 2]

/-- The inverse of `squeeze`. -/
def squeezeInv : Matrix (Fin 2) (Fin 2) ℂ := !![1 / 2, 0; 0, 2]

/-- Negative control, unitarity dropped: `squeeze` has determinant `1` and is not
unitary, and conjugating `T₁` by it (with the true inverse) leaves `su(2)`. So
`det g = 1` alone does not make `X ↦ g X g⁻¹` act on `su(n)`. -/
theorem squeeze_control :
    squeeze * squeezeInv = 1 ∧ squeeze.det = 1 ∧ squeeze * squeezeᴴ ≠ 1 ∧
      (squeeze * T₁.val * squeezeInv)ᴴ ≠ -(squeeze * T₁.val * squeezeInv) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · ext i j; fin_cases i <;> fin_cases j <;>
      simp [squeeze, squeezeInv, Matrix.mul_apply, Fin.sum_univ_two]
  · simp [squeeze, Matrix.det_fin_two]
  · intro h
    have h00 := congrFun (congrFun h 0) 0
    simp [squeeze, Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply] at h00
    rw [map_ofNat] at h00
    norm_num at h00
  · intro h
    have h10 := congrFun (congrFun h 1) 0
    rw [T₁_val] at h10
    simp [squeeze, squeezeInv, Matrix.conjTranspose_apply, Complex.conj_I] at h10
    have him := congrArg Complex.im h10
    simp at him
    norm_num at him

/-- Negative control for `killingForm_Ad`: with the non-unitary `squeeze`, the map
`X ↦ g X g†` changes the trace form, `tr((g T₃ g†)²) ≠ tr(T₃²)`. -/
theorem squeeze_changes_trace_form :
    ((squeeze * T₃.val * squeezeᴴ) * (squeeze * T₃.val * squeezeᴴ)).trace ≠
      (T₃.val * T₃.val).trace := by
  have hc : squeeze * T₃.val * squeezeᴴ = !![-(2 * Complex.I), 0; 0, Complex.I / 8] := by
    rw [T₃_val]
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [squeeze, Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply,
        map_ofNat] <;> ring
  rw [hc, T₃_val]
  intro h
  simp [Matrix.trace_fin_two] at h
  have hre := congrArg Complex.re h
  simp at hre
  norm_num at hre

/-- `-1 ∈ SU(2)`. -/
theorem negOne_mem :
    (-1 : Matrix (Fin 2) (Fin 2) ℂ) * (-1 : Matrix (Fin 2) (Fin 2) ℂ)ᴴ = 1 ∧
      (-1 : Matrix (Fin 2) (Fin 2) ℂ).det = 1 := by
  refine ⟨by simp, ?_⟩
  rw [Matrix.det_neg]; simp

/-- The central element `-1` of `SU(2)`. -/
def negOne : SpecialUnitaryGroup 2 := ⟨-1, negOne_mem⟩

/-- The matrix of `negOne`. -/
theorem negOne_val : negOne.val = -1 := rfl

/-- `-1 ≠ 1` in `SU(2)`. -/
theorem negOne_ne_one : negOne ≠ 1 := by
  intro h
  have h00 := congrFun (congrFun (congrArg Subtype.val h) 0) 0
  rw [negOne_val, one_val] at h00
  norm_num at h00

/-- `Ad(-1)` is the identity of `su(2)`. -/
theorem Ad_negOne (X : LieAlg 2) : Ad negOne X = X :=
  (Ad_eq_self_iff _ _).mpr (by rw [negOne_val]; exact (Commute.one_left X.val).neg_left)

/-- A full turn about `T₃` is `-1`: `exp(2π T₃) = -1` in `SU(2)`. -/
theorem expMap_two_pi_T₃ : expMap 2 (rsmul (2 * Real.pi) T₃) = negOne := by
  apply Subtype.ext
  rw [expMap_val, rsmul_val, negOne_val]
  have hd : (((2 * Real.pi : ℝ) : ℂ) • T₃.val) =
      Matrix.diagonal ![-((Real.pi : ℂ) * Complex.I), (Real.pi : ℂ) * Complex.I] := by
    rw [T₃_val]
    ext i j; fin_cases i <;> fin_cases j <;> simp <;> ring
  rw [hd, Matrix.exp_diagonal, Pi.exp_def]
  simp_rw [← Complex.exp_eq_exp_ℂ]
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [Complex.exp_neg_pi_mul_I, Complex.exp_pi_mul_I]

/-- `AdPerm 2` is not injective: `-1 ≠ 1` but `Ad(-1) = Ad(1) = id`. The adjoint
action cannot see the sign that a 2π rotation puts on a doublet. -/
theorem AdPerm_not_injective : ¬ Function.Injective (AdPerm 2) := by
  intro h
  apply negOne_ne_one
  apply h
  rw [map_one]
  exact Equiv.ext Ad_negOne

end SU2Control

/-! ## Checks -/

open SU2Control in
example : Ad diagI SpecialUnitaryGroup.SU2.T₁ ≠ SpecialUnitaryGroup.SU2.T₁ := Ad_diagI_T₁_ne

-- `exp(π T₃)` fixes `T₃`: `expMap_pi_T₃` and `Ad_diagI_T₃` agree.
open SU2Control in
example : Ad (expMap 2 (rsmul Real.pi SpecialUnitaryGroup.SU2.T₃)) SpecialUnitaryGroup.SU2.T₃ =
    SpecialUnitaryGroup.SU2.T₃ := by
  rw [expMap_pi_T₃]; exact Ad_diagI_T₃

-- `exp(π T₃)` reverses `T₁`.
open SU2Control in
example : (Ad (expMap 2 (rsmul Real.pi SpecialUnitaryGroup.SU2.T₃))
    SpecialUnitaryGroup.SU2.T₁).val = -SpecialUnitaryGroup.SU2.T₁.val := by
  rw [expMap_pi_T₃]; exact Ad_diagI_T₁_val

example (X : LieAlg 2) : Ad (expMap 2 (rsmul Real.pi X)) (rsmul Real.pi X) = rsmul Real.pi X :=
  Ad_expMap_self _

example (g : SpecialUnitaryGroup 3) (X Y : LieAlg 3) :
    killingForm 3 (Ad g X) (Ad g Y) = killingForm 3 X Y := killingForm_Ad g X Y

example (g h : SpecialUnitaryGroup 3) (M : suSubmodule 3) :
    adRep 3 (g * h) M = adRep 3 g (adRep 3 h M) := by
  rw [map_mul]; rfl

#check @Ad
#check @adRep
#check @Ad_bracket
#check @killingForm_Ad
#check @hasDerivAt_Ad_expMap
#check @SU2Control.Ad_ne_id

assert_pure_kernel Ad_mem
assert_pure_kernel Ad
assert_pure_kernel Ad_one
assert_pure_kernel Ad_mul
assert_pure_kernel Ad_inv_val
assert_pure_kernel Ad_inv_Ad
assert_pure_kernel Ad_Ad_inv
assert_pure_kernel Ad_bijective
assert_pure_kernel AdPerm
assert_pure_kernel Ad_inv
assert_pure_kernel suSubmodule
assert_pure_kernel lieAlgEquiv
assert_pure_kernel conjLinear
assert_pure_kernel adRep
assert_pure_kernel adRep_lieAlgEquiv
assert_pure_kernel bracket_mem
assert_pure_kernel bracket
assert_pure_kernel ad
assert_pure_kernel conj_mul_conj
assert_pure_kernel Ad_bracket
assert_pure_kernel ad_Ad
assert_pure_kernel ad_bracket_val
assert_pure_kernel trace_conj
assert_pure_kernel killingForm_Ad
assert_pure_kernel killingForm_ad
assert_pure_kernel Ad_eq_self_iff
assert_pure_kernel expMap_val
assert_pure_kernel Ad_expMap_self
assert_pure_kernel toMatrixUnits
assert_pure_kernel expMap_Ad
assert_pure_kernel rsmul_mem
assert_pure_kernel rsmul
assert_pure_kernel expMap_rsmul_zero
assert_pure_kernel Ad_expMap_rsmul_val
assert_pure_kernel hasDerivAt_Ad_expMap_apply
assert_pure_kernel hasDerivAt_Ad_expMap_apply_zero
assert_pure_kernel deriv_Ad_expMap_apply_zero
assert_pure_kernel hasDerivAt_Ad_expMap_at
assert_pure_kernel hasDerivAt_Ad_expMap
assert_pure_kernel su_one_val_eq_zero
assert_pure_kernel Ad_su_one
assert_pure_kernel SU2Control.diagI
assert_pure_kernel SU2Control.expMap_pi_T₃
assert_pure_kernel SU2Control.Ad_diagI_T₁_val
assert_pure_kernel SU2Control.Ad_diagI_T₃
assert_pure_kernel SU2Control.Ad_diagI_T₁_ne
assert_pure_kernel SU2Control.Ad_ne_id
assert_pure_kernel SU2Control.not_forall_Ad_eq_self
assert_pure_kernel SU2Control.AdPerm_ne_one
assert_pure_kernel SU2Control.ad_T₃_T₁
assert_pure_kernel SU2Control.hasDerivAt_Ad_expMap_T₃_T₁
assert_pure_kernel SU2Control.not_hasDerivAt_Ad_expMap_T₃_T₁_flipped
assert_pure_kernel SU2Control.squeeze_control
assert_pure_kernel SU2Control.squeeze_changes_trace_form
assert_pure_kernel SU2Control.negOne
assert_pure_kernel SU2Control.Ad_negOne
assert_pure_kernel SU2Control.expMap_two_pi_T₃
assert_pure_kernel SU2Control.AdPerm_not_injective

end PhysProof.SpecialUnitaryAdjoint
