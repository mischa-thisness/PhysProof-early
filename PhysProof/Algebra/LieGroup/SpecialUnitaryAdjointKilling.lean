/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Algebra.LieGroup.SpecialUnitaryAdjoint
import PhysProof.Algebra.LieGroup.SpecialUnitaryRealKilling
import PhysProof.Util.AssertPureKernel

/-!
# `Ad g` as a Lie algebra automorphism of `su(n)` preserving its Killing form

For `g` in the in-house special unitary group `SpecialUnitaryGroup n` and Mathlib's real
Lie subalgebra `suLie n` of `Matrix (Fin n) (Fin n) ℂ` (the skew-Hermitian trace-zero
matrices, bracket `XY - YX`, from `SpecialUnitaryRealKilling.lean`), this module defines

  `adSuLie g : suLie n ≃ₗ⁅ℝ⁆ suLie n`,   `X ↦ g X g†`,   inverse `X ↦ g† X g`  (`adSuLie`),

a Mathlib Lie algebra equivalence, and connects it to the in-house adjoint action
`SpecialUnitaryAdjoint.Ad` and to Mathlib's Killing form `κ(X, Y) = tr_ℝ(ad X ∘ ad Y)`.

The hinge has two halves. The bracket law of `adSuLie g` is the in-house
`SpecialUnitaryAdjoint.Ad_bracket` read on matrices; it rests on
`(g A g†)(g B g†) = g (A B) g†`, which uses `g† g = 1`. Once `Ad g` is a Mathlib
`LieEquiv`, invariance of the Killing form is Mathlib's `killingForm_of_equiv_apply`
applied to `adSuLie g` (the trace of a conjugated endomorphism is unchanged), and that
proof uses no formula for `κ`. A second proof, which does not apply
`killingForm_of_equiv_apply` to `Ad g` and does not use the bracket law of `Ad g`, is
stated for the bare linear map `adSuLinear g`: it rewrites `κ` with
`killingForm_suLie_eq_inHouse` (`κ = 2n · Re tr(XY)`) and applies the in-house
trace-cyclicity proof `SpecialUnitaryAdjoint.killingForm_Ad`. The two routes are not
independent: `killingForm_suLie_eq_inHouse` is itself proved with
`killingForm_of_equiv_apply`, applied to the complexification isomorphism
`suComplexEquiv n`. And the second route consumes the factor `2n` without testing it:
invariance holds for `c · Re tr(XY)` at every constant `c` (`scaled_traceForm_Ad`).
These dependency statements were checked by walking the transitive constant closure of each
theorem (the receipt records the walk).

## What is proved

* Carriers: `ofLieAlg` (the inverse of `SpecialUnitaryRealKilling.toLieAlg`, same
  matrix), `lie_val` (the bracket of `suLie n` is the commutator), and
  `ad_eq_lieAlgebra_ad`: the in-house `SpecialUnitaryAdjoint.ad` is Mathlib's
  `LieAlgebra.ad ℝ (suLie n)` read through `toLieAlg`.
* The in-house Killing form as a trace: `inHouse_killingForm_eq_trace_ad` writes the
  in-house `2n · Re tr(XY)` as the real trace of Mathlib's `ad X ∘ ad Y` (a restatement of
  `killingForm_suLie_eq_inHouse`; it does not use `ad_eq_lieAlgebra_ad`).
  `adInHouseLinear X` is the in-house `ad X` as an `ℝ`-linear endomorphism of the real
  vector space `suLie n` (same matrices), and `inHouse_killingForm_eq_trace_adInHouse`
  states `SpecialUnitaryGroup.killingForm n X Y = tr_ℝ(adInHouseLinear X ∘ adInHouseLinear Y)`
  for `X Y : LieAlg n`, using `ad_eq_lieAlgebra_ad` (through `adInHouseLinear_eq`) and
  `killingForm_suLie_eq_inHouse`. This is the identity the header of
  `SpecialUnitaryAdjoint.lean` lists as not proved there, with the trace taken on Mathlib's
  real vector space `suLie n` (the same matrices as the in-house `suSubmodule n`).
* The automorphism: `adSuLie g` with `adSuLie_toLieAlg` and `adSuLie_ofLieAlg`
  (compatibility with `SpecialUnitaryAdjoint.Ad`), `adSuLie_symm` (the inverse is
  `adSuLie g⁻¹`), `adSuLie_one` (`= 1`), `adSuLie_mul` (`adSuLie (g h)` is
  `adSuLie h` followed by `adSuLie g`), and `lieAlgebra_ad_adSuLie`
  (`ad (Ad g X) = Ad g ∘ ad X ∘ Ad g⁻¹` for Mathlib's `ad`; a specialization of Mathlib's
  `LieAlgebra.conj_ad_apply`, and the Mathlib-side form of `SpecialUnitaryAdjoint.ad_Ad`).
* Group packaging. The pinned Mathlib has no `Group` or `Monoid` instance on
  `L ≃ₗ⁅R⁆ L` or on `L →ₗ⁅R⁆ L` (a text search of `Mathlib/` finds none, and instance
  synthesis of `Mul` on both fails in this module's import closure). This module therefore
  defines `lieAutSubgroup R L`, the bracket-preserving elements of Mathlib's group
  `L ≃ₗ[R] L` of linear automorphisms. `mem_lieAutSubgroup_iff` says its elements are
  exactly the linear equivalences underlying Lie equivalences `L ≃ₗ⁅R⁆ L`. Then
  `adSuAut n : SpecialUnitaryGroup n →* lieAutSubgroup ℝ (suLie n)` is a group
  homomorphism (`toLieEquiv_adSuAut` recovers `adSuLie g`), and
  `adSuRep n : Representation ℝ (SpecialUnitaryGroup n) (suLie n)` is the corresponding
  monoid hom into `ℝ`-linear endomorphisms, with `adSuRep_lie` (each `adSuRep n g`
  preserves the bracket) and `adSuRep_suSubmoduleEquiv` (it is the in-house
  `SpecialUnitaryAdjoint.adRep` transported along the identity-carrier linear equivalence
  `suSubmoduleEquiv`).
* Killing form: `killingForm_adSuLie`
  (`κ(Ad g X, Ad g Y) = κ(X, Y)`, Mathlib route), `killingForm_adSuLinear_via_inHouse`
  (the same identity for the bare linear map `adSuLinear g`, in-house route) and
  `killingForm_adSuLie_via_inHouse` (its `adSuLie` form), `killingForm_lieAut` (every element of
  `lieAutSubgroup R L`, for a finite free `R`-module `L`, preserves `κ`; this is
  `killingForm_of_equiv_apply` applied to `toLieEquiv e`) and `killingForm_adSuAut`.
  `scaled_traceForm_Ad` records that `c · Re tr(XY)` is `Ad`-invariant for every real `c`,
  so neither route checks the normalization `2n`.

## Controls (SU(2), with the in-house `diagI = diag(-i, i)`, `-1` and generator `T₁`)

* Non-triviality: `adSuLie diagI` sends `T₁` to `-T₁ ≠ T₁` (`adSuLie_diagI_T₁_ne`), so
  `adSuLie_diagI_ne_one` and `adSuAut_ne_one`. `killingForm_adSuLie_diagI_T₁` evaluates
  `κ(Ad diagI T₁, Ad diagI T₁) = -2` at a point that `Ad diagI` moves.
* Non-injectivity: `adSuLie_negOne` (`Ad(-1) = 1`), hence `adSuAut_not_injective` and
  `adSuRep_not_injective`.
* The Lie-equivalence hypothesis of the general invariance lemma
  (`killingForm_of_equiv_apply`, `killingForm_lieAut`) is load-bearing: the real-linear
  automorphism `scaleTwo : X ↦ 2X` of `su(2)` changes `κ(H, H)` from `-8` to `-32` at
  `H = diag(i, -i)` (`scaleTwo_changes_killingForm`), so the claim "every real-linear
  automorphism preserves `κ`" is false (`not_forall_linearEquiv_preserves_killingForm`) and
  `scaleTwo ∉ lieAutSubgroup` (`scaleTwo_not_mem_lieAutSubgroup`). This does not say that
  the bracket law is needed for the invariance of `κ` under `Ad g` itself: the in-house
  route `killingForm_adSuLinear_via_inHouse` gets that from unitarity and trace cyclicity.
* The inverse needs `g⁻¹`: for the quarter turn `q = exp((π/2) T₃)`, `q² = diagI`
  (`quarterTurn_mul_self`) and `(adSuLie q).symm ≠ adSuLie q` (`adSuLie_symm_ne_self`).
  For `diagI` itself the two agree (`adSuLie_diagI_symm`), because `diagI² = -1`
  (`diagI_mul_self`) acts trivially.
* Degenerate model: on `SU(1)` every `adSuLie g` is `1` (`adSuLie_su_one`), because
  `su(1) = 0`. Every general statement above also holds for an identity action there; the
  SU(2) controls are what separate `adSuLie` from the identity.

## What is not proved here

* The kernel of `adSuAut 2` is shown to contain `-1`; that it is exactly `{±1}`, and that
  the image is all of the Lie automorphism group of `su(2)` or is `SO(3)`, are not proved
  here. The tree's double cover `SU2_double_covers_SO3` in `SpecialOrthogonalGroup.lean`
  is stated through private declarations and is not linked to this module.
* Whether `adSuAut n` is onto `lieAutSubgroup ℝ (suLie n)` is not addressed. (Classically
  it is not onto for `n ≥ 3`, where `X ↦ X̄` is an outer automorphism; that statement is
  cited, not proved here.)
* No continuity or smoothness of `g ↦ adSuAut n g`, and no operator identity
  `Ad(exp X) = exp(ad X)`; `lieAutSubgroup` carries no topology.
* `lieAutSubgroup` is a stand-in defined here, not a Mathlib API.
* The identity placeholders `PhysProof.adjointAction`, `PhysProof.adjointRep` and the
  structure `PhysProof.AdjointRep` named in the header of `SpecialUnitaryAdjoint.lean` are
  neither changed nor rewired. Nothing in the tree consumes this module yet.

Instance note: as in `SpecialUnitaryRealKilling.lean`, this file enables Mathlib's
non-global `LieRing.ofAssociativeRing` locally at priority 100. No global instance is
added.
-/

noncomputable section
namespace PhysProof.SpecialUnitaryAdjointKilling

open Matrix LieAlgebra
open PhysProof.SpecialUnitaryRealKilling (suLie mem_suLie_iff toLieAlg killingForm_suLie_eq_inHouse)

attribute [local instance 100] LieRing.ofAssociativeRing

variable {n : ℕ}

/-! ## Carrier bookkeeping -/

/-- An element of the in-house `LieAlg n` read as an element of Mathlib's `suLie n`
(same matrix, same membership predicate). -/
def ofLieAlg (X : SpecialUnitaryGroup.LieAlg n) : suLie n := ⟨X.val, X.prop⟩

@[simp] theorem ofLieAlg_val (X : SpecialUnitaryGroup.LieAlg n) :
    ((ofLieAlg X : suLie n) : Matrix (Fin n) (Fin n) ℂ) = X.val := rfl

@[simp] theorem toLieAlg_val (X : suLie n) :
    (toLieAlg X).val = (X : Matrix (Fin n) (Fin n) ℂ) := rfl

theorem toLieAlg_ofLieAlg (X : SpecialUnitaryGroup.LieAlg n) : toLieAlg (ofLieAlg X) = X := rfl

theorem ofLieAlg_toLieAlg (X : suLie n) : ofLieAlg (toLieAlg X) = X := rfl

/-- The bracket of `suLie n` is the matrix commutator. -/
theorem lie_val (X Y : suLie n) :
    ((⁅X, Y⁆ : suLie n) : Matrix (Fin n) (Fin n) ℂ) =
      (X : Matrix (Fin n) (Fin n) ℂ) * Y - (Y : Matrix (Fin n) (Fin n) ℂ) * X := by
  rw [LieSubalgebra.coe_bracket, Ring.lie_def]

/-- **The in-house `ad` is Mathlib's `LieAlgebra.ad`** on `suLie n`, read through `toLieAlg`. -/
theorem ad_eq_lieAlgebra_ad (X Y : suLie n) :
    toLieAlg (LieAlgebra.ad ℝ (suLie n) X Y) =
      SpecialUnitaryAdjoint.ad (toLieAlg X) (toLieAlg Y) := by
  apply Subtype.ext
  rw [LieAlgebra.ad_apply, toLieAlg_val, lie_val, SpecialUnitaryAdjoint.ad_val, toLieAlg_val,
    toLieAlg_val]

/-- The in-house `κ(X, Y) = 2n · Re tr(XY)` is the real trace of Mathlib's `ad X ∘ ad Y` on
`suLie n`. This restates `killingForm_suLie_eq_inHouse` through Mathlib's
`killingForm_apply_apply`; it does not use `ad_eq_lieAlgebra_ad`. For the same identity
with the in-house `ad`, see `inHouse_killingForm_eq_trace_adInHouse`. -/
theorem inHouse_killingForm_eq_trace_ad (X Y : suLie n) :
    SpecialUnitaryGroup.killingForm n (toLieAlg X) (toLieAlg Y) =
      LinearMap.trace ℝ (suLie n) (LieAlgebra.ad ℝ (suLie n) X ∘ₗ LieAlgebra.ad ℝ (suLie n) Y) := by
  rw [← killingForm_suLie_eq_inHouse, killingForm_apply_apply]

/-- `ad_eq_lieAlgebra_ad` read from the in-house side: the in-house `ad X Y`, carried to
`suLie n`, is Mathlib's `ad (ofLieAlg X) Y`. -/
theorem ofLieAlg_ad (X : SpecialUnitaryGroup.LieAlg n) (Y : suLie n) :
    ofLieAlg (SpecialUnitaryAdjoint.ad X (toLieAlg Y)) =
      LieAlgebra.ad ℝ (suLie n) (ofLieAlg X) Y :=
  (congrArg ofLieAlg (ad_eq_lieAlgebra_ad (ofLieAlg X) Y)).symm

/-- The in-house `SpecialUnitaryAdjoint.ad X` (`Y ↦ XY - YX` on `LieAlg n`) as an `ℝ`-linear
endomorphism of the real vector space `suLie n` (the same matrices). The function is the
in-house `ad`; its linearity is read off `ofLieAlg_ad`, that is, off `ad_eq_lieAlgebra_ad`. -/
def adInHouseLinear (X : SpecialUnitaryGroup.LieAlg n) : suLie n →ₗ[ℝ] suLie n where
  toFun Y := ofLieAlg (SpecialUnitaryAdjoint.ad X (toLieAlg Y))
  map_add' Y Z := by simp only [ofLieAlg_ad, map_add]
  map_smul' r Y := by simp only [ofLieAlg_ad, map_smul, RingHom.id_apply]

@[simp] theorem adInHouseLinear_apply (X : SpecialUnitaryGroup.LieAlg n) (Y : suLie n) :
    adInHouseLinear X Y = ofLieAlg (SpecialUnitaryAdjoint.ad X (toLieAlg Y)) := rfl

/-- The in-house `ad X`, as a linear map on `suLie n`, is Mathlib's `ad (ofLieAlg X)`. -/
theorem adInHouseLinear_eq (X : SpecialUnitaryGroup.LieAlg n) :
    adInHouseLinear X = LieAlgebra.ad ℝ (suLie n) (ofLieAlg X) :=
  LinearMap.ext (ofLieAlg_ad X)

/-- **The in-house Killing form is the trace of the in-house `ad X ∘ ad Y`.** For
`X Y : LieAlg n`, `SpecialUnitaryGroup.killingForm n X Y`, which `MatrixLieGroup.lean`
defines as `2n · Re tr(XY)`, equals the real trace of `adInHouseLinear X ∘ adInHouseLinear Y`
on the real vector space `suLie n`. The proof identifies `adInHouseLinear` with Mathlib's `ad`
(`adInHouseLinear_eq`, from `ad_eq_lieAlgebra_ad`) and then uses
`killingForm_suLie_eq_inHouse`; the trace is taken over Mathlib's real vector space
`suLie n`, whose elements are the matrices of `LieAlg n`. -/
theorem inHouse_killingForm_eq_trace_adInHouse (X Y : SpecialUnitaryGroup.LieAlg n) :
    SpecialUnitaryGroup.killingForm n X Y =
      LinearMap.trace ℝ (suLie n) (adInHouseLinear X ∘ₗ adInHouseLinear Y) := by
  rw [adInHouseLinear_eq, adInHouseLinear_eq, ← killingForm_apply_apply]
  exact (killingForm_suLie_eq_inHouse (ofLieAlg X) (ofLieAlg Y)).symm

/-! ## `Ad g` on `suLie n` -/

/-- `X ↦ g X g†` on `suLie n`, as an `ℝ`-linear map. -/
def adSuLinear (g : SpecialUnitaryGroup n) : suLie n →ₗ[ℝ] suLie n where
  toFun X := ⟨g.val * X.1 * g.valᴴ, SpecialUnitaryAdjoint.Ad_mem g X.2⟩
  map_add' X Y := Subtype.ext (by
    change g.val * (X.1 + Y.1) * g.valᴴ = g.val * X.1 * g.valᴴ + g.val * Y.1 * g.valᴴ
    rw [Matrix.mul_add, Matrix.add_mul])
  map_smul' r X := Subtype.ext (by
    change g.val * (r • X.1) * g.valᴴ = r • (g.val * X.1 * g.valᴴ)
    rw [Matrix.mul_smul, Matrix.smul_mul])

@[simp] theorem adSuLinear_val (g : SpecialUnitaryGroup n) (X : suLie n) :
    ((adSuLinear g X : suLie n) : Matrix (Fin n) (Fin n) ℂ) = g.val * X.1 * g.valᴴ := rfl

/-- `adSuLinear g` preserves the bracket; the proof is the in-house
`SpecialUnitaryAdjoint.Ad_bracket` read on matrices. -/
theorem adSuLinear_lie (g : SpecialUnitaryGroup n) (X Y : suLie n) :
    adSuLinear g ⁅X, Y⁆ = ⁅adSuLinear g X, adSuLinear g Y⁆ := by
  apply Subtype.ext
  rw [adSuLinear_val, lie_val, lie_val, adSuLinear_val, adSuLinear_val]
  exact congrArg Subtype.val (SpecialUnitaryAdjoint.Ad_bracket g (toLieAlg X) (toLieAlg Y))

/-- `Ad g⁻¹` undoes `Ad g` on `suLie n`. -/
theorem adSuLinear_inv_apply (g : SpecialUnitaryGroup n) (X : suLie n) :
    adSuLinear g⁻¹ (adSuLinear g X) = X :=
  congrArg ofLieAlg (SpecialUnitaryAdjoint.Ad_inv_Ad g (toLieAlg X))

/-- `Ad g` undoes `Ad g⁻¹` on `suLie n`. -/
theorem adSuLinear_apply_inv (g : SpecialUnitaryGroup n) (X : suLie n) :
    adSuLinear g (adSuLinear g⁻¹ X) = X :=
  congrArg ofLieAlg (SpecialUnitaryAdjoint.Ad_Ad_inv g (toLieAlg X))

/-- **`Ad g` is a Lie algebra automorphism** of Mathlib's real Lie algebra `su(n)`:
`X ↦ g X g†`, with inverse `Ad g⁻¹ : X ↦ g† X g`. -/
def adSuLie (g : SpecialUnitaryGroup n) : suLie n ≃ₗ⁅ℝ⁆ suLie n :=
  { adSuLinear g with
    map_lie' := fun {X Y} => adSuLinear_lie g X Y
    invFun := adSuLinear g⁻¹
    left_inv := adSuLinear_inv_apply g
    right_inv := adSuLinear_apply_inv g }

@[simp] theorem adSuLie_apply_val (g : SpecialUnitaryGroup n) (X : suLie n) :
    ((adSuLie g X : suLie n) : Matrix (Fin n) (Fin n) ℂ) = g.val * X.1 * g.valᴴ := rfl

/-- **Compatibility with the in-house `Ad`**: through `toLieAlg`, `adSuLie g` is
`SpecialUnitaryAdjoint.Ad g`. -/
theorem adSuLie_toLieAlg (g : SpecialUnitaryGroup n) (X : suLie n) :
    toLieAlg (adSuLie g X) = SpecialUnitaryAdjoint.Ad g (toLieAlg X) := rfl

/-- The same compatibility read from the in-house side. -/
theorem adSuLie_ofLieAlg (g : SpecialUnitaryGroup n) (X : SpecialUnitaryGroup.LieAlg n) :
    adSuLie g (ofLieAlg X) = ofLieAlg (SpecialUnitaryAdjoint.Ad g X) := rfl

/-- The inverse of `adSuLie g` is `adSuLie g⁻¹`. -/
theorem adSuLie_symm (g : SpecialUnitaryGroup n) : (adSuLie g).symm = adSuLie g⁻¹ :=
  LieEquiv.ext fun _ => rfl

/-- `Ad 1` is the identity Lie automorphism. -/
theorem adSuLie_one : adSuLie (1 : SpecialUnitaryGroup n) = 1 :=
  LieEquiv.ext fun X => congrArg ofLieAlg (SpecialUnitaryAdjoint.Ad_one (toLieAlg X))

/-- `Ad (g h) = Ad g ∘ Ad h`, as Lie automorphisms. -/
theorem adSuLie_mul (g h : SpecialUnitaryGroup n) :
    adSuLie (g * h) = (adSuLie h).trans (adSuLie g) :=
  LieEquiv.ext fun X => congrArg ofLieAlg (SpecialUnitaryAdjoint.Ad_mul g h (toLieAlg X))

theorem adSuLie_mul_apply (g h : SpecialUnitaryGroup n) (X : suLie n) :
    adSuLie (g * h) X = adSuLie g (adSuLie h X) := by
  rw [adSuLie_mul, LieEquiv.trans_apply]

/-! ## The Killing form -/

/-- **`Ad g` preserves the Killing form of `su(n)`**, Mathlib's
`κ(X, Y) = tr_ℝ(ad X ∘ ad Y)`. The proof is Mathlib's `killingForm_of_equiv_apply` for the
Lie automorphism `adSuLie g`; it uses no formula for `κ`. -/
theorem killingForm_adSuLie (g : SpecialUnitaryGroup n) (X Y : suLie n) :
    killingForm ℝ (suLie n) (adSuLie g X) (adSuLie g Y) = killingForm ℝ (suLie n) X Y :=
  killingForm_of_equiv_apply (adSuLie g) X Y

/-- **Second route, for the bare linear map `adSuLinear g`**: rewrite both sides with
`killingForm_suLie_eq_inHouse` (`κ = 2n·Re tr(XY)`) and apply the in-house
`SpecialUnitaryAdjoint.killingForm_Ad`, which proves invariance of that trace formula by
unitarity and trace cyclicity.

The statement is about `adSuLinear g`, whose definition carries no bracket law, and the
proof does not apply `killingForm_of_equiv_apply` to `Ad g`. Neither `adSuLinear_lie` nor
`SpecialUnitaryAdjoint.Ad_bracket` is among its transitive dependencies. It is not
independent of Mathlib's lemma, though: `killingForm_suLie_eq_inHouse` is proved with
`killingForm_of_equiv_apply` applied to the complexification isomorphism
`SpecialUnitaryRealKilling.suComplexEquiv n`, so both routes use that lemma, for different
equivalences. This route also takes the factor `2n` from `killingForm_suLie_eq_inHouse`
without testing it: invariance holds for `c · Re tr(XY)` at every constant `c`. -/
theorem killingForm_adSuLinear_via_inHouse (g : SpecialUnitaryGroup n) (X Y : suLie n) :
    killingForm ℝ (suLie n) (adSuLinear g X) (adSuLinear g Y) = killingForm ℝ (suLie n) X Y := by
  rw [killingForm_suLie_eq_inHouse, killingForm_suLie_eq_inHouse]
  exact SpecialUnitaryAdjoint.killingForm_Ad g (toLieAlg X) (toLieAlg Y)

/-- The second route read on `adSuLie g` (its underlying function is `adSuLinear g`). The
statement mentions `adSuLie`, so the bracket law enters through that definition; the proof
is `killingForm_adSuLinear_via_inHouse`. -/
theorem killingForm_adSuLie_via_inHouse (g : SpecialUnitaryGroup n) (X Y : suLie n) :
    killingForm ℝ (suLie n) (adSuLie g X) (adSuLie g Y) = killingForm ℝ (suLie n) X Y :=
  killingForm_adSuLinear_via_inHouse g X Y

/-- **Control: invariance does not test the normalization.** The trace form
`c · Re tr(XY)` is `Ad`-invariant for every real constant `c`, so agreement of the two
Killing routes cannot detect a wrong factor in place of `2n`; that factor is fixed only by
`killingForm_suLie_eq_inHouse`, which the in-house route consumes. -/
theorem scaled_traceForm_Ad (c : ℝ) (g : SpecialUnitaryGroup n)
    (X Y : SpecialUnitaryGroup.LieAlg n) :
    c * ((SpecialUnitaryAdjoint.Ad g X).val * (SpecialUnitaryAdjoint.Ad g Y).val).trace.re =
      c * (X.val * Y.val).trace.re := by
  rw [SpecialUnitaryAdjoint.Ad_val, SpecialUnitaryAdjoint.Ad_val,
    SpecialUnitaryAdjoint.conj_mul_conj, SpecialUnitaryAdjoint.trace_conj]

/-- `Ad g` intertwines Mathlib's `ad`: `ad (Ad g X) = Ad g ∘ ad X ∘ Ad g⁻¹`. This is a
specialization of Mathlib's `LieAlgebra.conj_ad_apply` (stated for any Lie equivalence) to
`adSuLie g`, and the Mathlib-side form of the in-house `SpecialUnitaryAdjoint.ad_Ad`; the
proof here calls neither: it rewrites with `LieEquiv.map_lie`, `adSuLie_symm` and
`LieEquiv.apply_symm_apply`. -/
theorem lieAlgebra_ad_adSuLie (g : SpecialUnitaryGroup n) (X Y : suLie n) :
    LieAlgebra.ad ℝ (suLie n) (adSuLie g X) Y =
      adSuLie g (LieAlgebra.ad ℝ (suLie n) X (adSuLie g⁻¹ Y)) := by
  rw [LieAlgebra.ad_apply, LieAlgebra.ad_apply, LieEquiv.map_lie, ← adSuLie_symm,
    LieEquiv.apply_symm_apply]


/-! ## The Lie automorphism group and the adjoint homomorphism -/

section LieAut

variable (R L : Type*) [CommRing R] [LieRing L] [LieAlgebra R L]

/-- The bracket-preserving elements of the group `L ≃ₗ[R] L` of `R`-linear automorphisms
of a Lie algebra `L`. The pinned Mathlib puts no `Group` or `Monoid` structure on
`L ≃ₗ⁅R⁆ L` or on `L →ₗ⁅R⁆ L`; this subgroup is a stand-in for the Lie automorphism group,
and `mem_lieAutSubgroup_iff` identifies its elements with Lie equivalences. -/
def lieAutSubgroup : Subgroup (L ≃ₗ[R] L) where
  carrier := {e | ∀ x y : L, e ⁅x, y⁆ = ⁅e x, e y⁆}
  one_mem' _ _ := rfl
  mul_mem' {e f} he hf x y := by
    rw [LinearEquiv.mul_apply, LinearEquiv.mul_apply, LinearEquiv.mul_apply, hf, he]
  inv_mem' {e} he x y := by
    rw [LinearEquiv.coe_inv]
    apply e.injective
    rw [he, e.apply_symm_apply, e.apply_symm_apply, e.apply_symm_apply]

variable {R L}

/-- An element of `lieAutSubgroup R L` as a Mathlib Lie equivalence. -/
def toLieEquiv (e : lieAutSubgroup R L) : L ≃ₗ⁅R⁆ L :=
  { (e : L ≃ₗ[R] L) with map_lie' := fun {x y} => e.2 x y }

@[simp] theorem toLieEquiv_apply (e : lieAutSubgroup R L) (x : L) :
    toLieEquiv e x = (e : L ≃ₗ[R] L) x := rfl

/-- The elements of `lieAutSubgroup R L` are exactly the linear automorphisms underlying
Lie equivalences `L ≃ₗ⁅R⁆ L`. -/
theorem mem_lieAutSubgroup_iff (e : L ≃ₗ[R] L) :
    e ∈ lieAutSubgroup R L ↔ ∃ f : L ≃ₗ⁅R⁆ L, f.toLinearEquiv = e := by
  constructor
  · intro he
    exact ⟨toLieEquiv ⟨e, he⟩, LinearEquiv.ext fun _ => rfl⟩
  · rintro ⟨f, rfl⟩ x y
    exact f.map_lie x y

/-- Every element of `lieAutSubgroup R L` preserves the Killing form (Mathlib's
`killingForm_of_equiv_apply` for `toLieEquiv e`). -/
theorem killingForm_lieAut [Module.Free R L] [Module.Finite R L] (e : lieAutSubgroup R L)
    (x y : L) :
    killingForm R L ((e : L ≃ₗ[R] L) x) ((e : L ≃ₗ[R] L) y) = killingForm R L x y :=
  killingForm_of_equiv_apply (toLieEquiv e) x y

end LieAut

variable (n) in
/-- **The adjoint action as a group homomorphism** `SU(n) →* Aut_Lie(su(n))`, into the
bracket-preserving real-linear automorphisms of Mathlib's `suLie n`. -/
def adSuAut : SpecialUnitaryGroup n →* lieAutSubgroup ℝ (suLie n) where
  toFun g := ⟨(adSuLie g).toLinearEquiv, fun X Y => (adSuLie g).map_lie X Y⟩
  map_one' := Subtype.ext (LinearEquiv.ext fun X =>
    congrArg ofLieAlg (SpecialUnitaryAdjoint.Ad_one (toLieAlg X)))
  map_mul' g h := Subtype.ext (LinearEquiv.ext fun X => adSuLie_mul_apply g h X)

@[simp] theorem adSuAut_apply (g : SpecialUnitaryGroup n) (X : suLie n) :
    ((adSuAut n g : lieAutSubgroup ℝ (suLie n)) : suLie n ≃ₗ[ℝ] suLie n) X = adSuLie g X := rfl

theorem toLieEquiv_adSuAut (g : SpecialUnitaryGroup n) : toLieEquiv (adSuAut n g) = adSuLie g :=
  LieEquiv.ext fun _ => rfl

variable (n) in
/-- The adjoint representation of `SU(n)` on Mathlib's real Lie algebra `suLie n`, as a
Mathlib `Representation` (a monoid hom into `ℝ`-linear endomorphisms): `adSuAut` followed by
the inclusion into `suLie n ≃ₗ[ℝ] suLie n` and Mathlib's
`LinearEquiv.automorphismGroup.toLinearMapMonoidHom`. -/
def adSuRep : Representation ℝ (SpecialUnitaryGroup n) (suLie n) :=
  LinearEquiv.automorphismGroup.toLinearMapMonoidHom.comp
    ((lieAutSubgroup ℝ (suLie n)).subtype.comp (adSuAut n))

@[simp] theorem adSuRep_apply (g : SpecialUnitaryGroup n) (X : suLie n) :
    adSuRep n g X = adSuLie g X := rfl

/-- Each `adSuRep n g` preserves the bracket. -/
theorem adSuRep_lie (g : SpecialUnitaryGroup n) (X Y : suLie n) :
    adSuRep n g ⁅X, Y⁆ = ⁅adSuRep n g X, adSuRep n g Y⁆ :=
  (adSuLie g).map_lie X Y

variable (n) in
/-- The in-house `SpecialUnitaryAdjoint.suSubmodule n` and Mathlib's `suLie n` are the same
real vector space (identity on matrices). -/
def suSubmoduleEquiv : SpecialUnitaryAdjoint.suSubmodule n ≃ₗ[ℝ] suLie n where
  toFun M := ⟨M.1, M.2⟩
  invFun X := ⟨X.1, X.2⟩
  map_add' _ _ := rfl
  map_smul' _ _ := rfl
  left_inv _ := rfl
  right_inv _ := rfl

/-- `adSuRep` is the in-house `SpecialUnitaryAdjoint.adRep` transported along
`suSubmoduleEquiv`. -/
theorem adSuRep_suSubmoduleEquiv (g : SpecialUnitaryGroup n)
    (M : SpecialUnitaryAdjoint.suSubmodule n) :
    adSuRep n g (suSubmoduleEquiv n M) =
      suSubmoduleEquiv n (SpecialUnitaryAdjoint.adRep n g M) := rfl

/-- `Ad g` preserves the Killing form, read through the representation `adSuRep`; the proof
is `killingForm_lieAut` at the group element `adSuAut n g`. -/
theorem killingForm_adSuAut (g : SpecialUnitaryGroup n) (X Y : suLie n) :
    killingForm ℝ (suLie n) (adSuRep n g X) (adSuRep n g Y) = killingForm ℝ (suLie n) X Y :=
  killingForm_lieAut (adSuAut n g) X Y

/-! ## The degenerate model `n = 1` -/

/-- On `SU(1)` every `adSuLie g` is the identity, because `su(1) = 0`; every general
statement above holds for an identity action in this model. The SU(2) controls below
separate `adSuLie` from the identity. -/
theorem adSuLie_su_one (g : SpecialUnitaryGroup 1) : adSuLie g = 1 :=
  LieEquiv.ext fun X => congrArg ofLieAlg (SpecialUnitaryAdjoint.Ad_su_one g (toLieAlg X))

/-! ## SU(2) controls -/

namespace SU2Control

open PhysProof.SpecialUnitaryAdjoint.SU2Control (diagI negOne Ad_diagI_T₁_val Ad_diagI_T₁_ne
  Ad_negOne negOne_ne_one T₁_val)
open PhysProof.SpecialUnitaryGroup.SU2 (T₁)
open PhysProof.SpecialUnitaryRealKilling (suH killingForm_suH killingForm_suLie_apply)

/-- `adSuLie diagI` moves `T₁` (to `-T₁`, `SpecialUnitaryAdjoint.SU2Control.Ad_diagI_T₁_val`). -/
theorem adSuLie_diagI_T₁_ne : adSuLie diagI (ofLieAlg T₁) ≠ ofLieAlg T₁ := fun h =>
  Ad_diagI_T₁_ne (congrArg toLieAlg h)

/-- **Non-triviality**: `adSuLie diagI` is not the identity Lie automorphism. -/
theorem adSuLie_diagI_ne_one : adSuLie diagI ≠ 1 := fun h =>
  adSuLie_diagI_T₁_ne (by rw [h]; rfl)

/-- The homomorphism `adSuAut 2` is not the trivial homomorphism. -/
theorem adSuAut_ne_one : adSuAut 2 ≠ 1 := fun h =>
  adSuLie_diagI_T₁_ne (by
    have h1 := congrArg (fun φ : SpecialUnitaryGroup 2 →* lieAutSubgroup ℝ (suLie 2) =>
      ((φ diagI : lieAutSubgroup ℝ (suLie 2)) : suLie 2 ≃ₗ[ℝ] suLie 2) (ofLieAlg T₁)) h
    exact h1)

/-- `Ad(-1)` is the identity Lie automorphism of `su(2)`. -/
theorem adSuLie_negOne : adSuLie negOne = 1 :=
  LieEquiv.ext fun X => congrArg ofLieAlg (Ad_negOne (toLieAlg X))

/-- **The adjoint homomorphism is not injective**: `-1 ≠ 1` in `SU(2)` and both act as the
identity on `su(2)`. -/
theorem adSuAut_not_injective : ¬ Function.Injective (adSuAut 2) := by
  intro hinj
  apply negOne_ne_one
  apply hinj
  rw [map_one]
  exact Subtype.ext (LinearEquiv.ext fun X => congrArg ofLieAlg (Ad_negOne (toLieAlg X)))

/-- The representation `adSuRep 2` is not injective either. -/
theorem adSuRep_not_injective : ¬ Function.Injective (adSuRep 2) := by
  intro hinj
  apply negOne_ne_one
  apply hinj
  rw [map_one]
  exact LinearMap.ext fun X => congrArg ofLieAlg (Ad_negOne (toLieAlg X))

/-- A concrete instance where `Ad` acts non-trivially and the Killing form is unchanged:
`Ad diagI T₁ = -T₁` and `κ(Ad diagI T₁, Ad diagI T₁) = κ(T₁, T₁) = 2·2·Re tr(T₁²) = -2`. -/
theorem killingForm_adSuLie_diagI_T₁ :
    killingForm ℝ (suLie 2) (adSuLie diagI (ofLieAlg T₁)) (adSuLie diagI (ofLieAlg T₁)) = -2 := by
  rw [killingForm_adSuLie, killingForm_suLie_apply, ofLieAlg_val, T₁_val]
  simp [Matrix.trace_fin_two]
  norm_num

/-- The scaling `X ↦ 2X`: a real-linear automorphism of `su(2)`. -/
def scaleTwo : suLie 2 ≃ₗ[ℝ] suLie 2 := LinearEquiv.smulOfNeZero ℝ (suLie 2) 2 two_ne_zero

/-- `κ(2H, 2H) = 4 κ(H, H) = -32` at `H = diag(i, -i)`. -/
theorem killingForm_scaleTwo_suH :
    killingForm ℝ (suLie 2) (scaleTwo suH) (scaleTwo suH) = -32 := by
  change killingForm ℝ (suLie 2) ((2 : ℝ) • suH) ((2 : ℝ) • suH) = -32
  simp only [map_smul, LinearMap.smul_apply, killingForm_suH, smul_eq_mul]
  norm_num

/-- **Negative control (weaken the Lie-equivalence hypothesis of `killingForm_lieAut` to
linear equivalence)**: a real-linear automorphism of `su(2)` need not preserve the Killing
form; `scaleTwo` changes `κ(H, H)` from `-8` to `-32`. -/
theorem scaleTwo_changes_killingForm :
    killingForm ℝ (suLie 2) (scaleTwo suH) (scaleTwo suH) ≠ killingForm ℝ (suLie 2) suH suH := by
  rw [killingForm_scaleTwo_suH, killingForm_suH]
  norm_num

/-- Hence `scaleTwo` is not a Lie automorphism: Killing invariance (`killingForm_lieAut`)
excludes it from `lieAutSubgroup`. -/
theorem scaleTwo_not_mem_lieAutSubgroup : scaleTwo ∉ lieAutSubgroup ℝ (suLie 2) := fun h =>
  scaleTwo_changes_killingForm (killingForm_lieAut ⟨scaleTwo, h⟩ suH suH)

/-- **Negative control (Lie equivalence weakened to linear equivalence), quantified form**:
the claim "every real-linear automorphism of `su(2)` preserves the Killing form" is false. -/
theorem not_forall_linearEquiv_preserves_killingForm :
    ¬ ∀ (e : suLie 2 ≃ₗ[ℝ] suLie 2) (X Y : suLie 2),
      killingForm ℝ (suLie 2) (e X) (e Y) = killingForm ℝ (suLie 2) X Y := fun h =>
  scaleTwo_changes_killingForm (h scaleTwo suH suH)

/-- The quarter turn `q = exp((π/2) T₃)` in `SU(2)`. -/
def quarterTurn : SpecialUnitaryGroup 2 :=
  SpecialUnitaryGroup.expMap 2
    (SpecialUnitaryAdjoint.rsmul (Real.pi / 2) SpecialUnitaryGroup.SU2.T₃)

/-- `q² = exp(π T₃) = diagI`. -/
theorem quarterTurn_mul_self : quarterTurn * quarterTurn = diagI := by
  rw [← SpecialUnitaryAdjoint.SU2Control.expMap_pi_T₃]
  apply Subtype.ext
  simp only [SpecialUnitaryAdjoint.mul_val, quarterTurn, SpecialUnitaryAdjoint.expMap_val,
    SpecialUnitaryAdjoint.rsmul_val]
  rw [← Matrix.exp_add_of_commute _ _ (Commute.refl _), ← add_smul,
    show ((Real.pi / 2 : ℝ) : ℂ) + ((Real.pi / 2 : ℝ) : ℂ) = ((Real.pi : ℝ) : ℂ) by
      push_cast; ring]

/-- **Negative control (the inverse is `Ad g⁻¹`, not `Ad g`)**: `Ad g` is not an involution
in general. For the quarter turn, `Ad q ∘ Ad q = Ad diagI` moves `T₁`, so
`(adSuLie q).symm ≠ adSuLie q`. (For `diagI` itself the two agree, `adSuLie_diagI_symm`,
since `diagI² = -1` acts trivially; the control needs `q`.) -/
theorem adSuLie_symm_ne_self : (adSuLie quarterTurn).symm ≠ adSuLie quarterTurn := by
  intro h
  apply adSuLie_diagI_T₁_ne
  have h1 := congrArg (fun e : suLie 2 ≃ₗ⁅ℝ⁆ suLie 2 => e (adSuLie quarterTurn (ofLieAlg T₁))) h
  simp only [LieEquiv.symm_apply_apply] at h1
  rw [← quarterTurn_mul_self, adSuLie_mul_apply]
  exact h1.symm

/-- `diagI² = -1` in `SU(2)`: `diag(-i, i)² = diag(-1, -1)`. -/
theorem diagI_mul_self : diagI * diagI = negOne := by
  apply Subtype.ext
  rw [SpecialUnitaryAdjoint.mul_val, SpecialUnitaryAdjoint.SU2Control.diagI_val,
    SpecialUnitaryAdjoint.SU2Control.negOne_val]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.mul_apply, Fin.sum_univ_two]

/-- For `diagI`, unlike the quarter turn, `Ad` is an involution:
`(adSuLie diagI).symm = adSuLie diagI`, because `Ad diagI ∘ Ad diagI = Ad (diagI²) = Ad (-1)`
is the identity. -/
theorem adSuLie_diagI_symm : (adSuLie diagI).symm = adSuLie diagI :=
  LieEquiv.ext fun X => by
    have h : adSuLie diagI (adSuLie diagI X) = X := by
      rw [← adSuLie_mul_apply, diagI_mul_self, adSuLie_negOne, one_apply_eq_self]
    conv_lhs => rw [← h]
    exact LieEquiv.symm_apply_apply _ _

end SU2Control

/-! ## Checks -/

example (g : SpecialUnitaryGroup 3) (X Y : suLie 3) :
    killingForm ℝ (suLie 3) (adSuLie g X) (adSuLie g Y) = killingForm ℝ (suLie 3) X Y :=
  killingForm_adSuLie g X Y

-- The Mathlib route and the in-house route have the same statement. This `rfl` is proof
-- irrelevance: it checks only that the two statements coincide, not that either proof is
-- right, so it is not a cross-check.
example (g : SpecialUnitaryGroup 3) (X Y : suLie 3) :
    killingForm_adSuLie g X Y = killingForm_adSuLie_via_inHouse g X Y := rfl

-- The in-house trace identity at `n = 2`, `X = Y = T₁`: `κ(T₁, T₁) = -2` is the trace of the
-- in-house `ad T₁ ∘ ad T₁` on the 3-dimensional real space `su(2)`.
example :
    LinearMap.trace ℝ (suLie 2)
      (adInHouseLinear SpecialUnitaryGroup.SU2.T₁ ∘ₗ adInHouseLinear SpecialUnitaryGroup.SU2.T₁) =
      -2 := by
  rw [← inHouse_killingForm_eq_trace_adInHouse, ← toLieAlg_ofLieAlg SpecialUnitaryGroup.SU2.T₁,
    ← killingForm_suLie_eq_inHouse, ← SU2Control.killingForm_adSuLie_diagI_T₁,
    killingForm_adSuLie]

example (g h : SpecialUnitaryGroup 4) : adSuAut 4 (g * h) = adSuAut 4 g * adSuAut 4 h :=
  map_mul _ g h

example (g : SpecialUnitaryGroup 3) : adSuAut 3 g⁻¹ = (adSuAut 3 g)⁻¹ := map_inv _ g

example (g : SpecialUnitaryGroup 3) (X Y : suLie 3) :
    adSuLie g ⁅X, Y⁆ = ⁅adSuLie g X, adSuLie g Y⁆ := LieEquiv.map_lie _ X Y

-- `Ad g X = g X g⁻¹` at the level of matrices, with `g⁻¹ = g†` in `SU(n)`.
example (g : SpecialUnitaryGroup 3) (X : suLie 3) :
    ((adSuLie g X : suLie 3) : Matrix (Fin 3) (Fin 3) ℂ) = g.val * X.1 * (g⁻¹).val := rfl

example : adSuLie SpecialUnitaryAdjoint.SU2Control.negOne = 1 := SU2Control.adSuLie_negOne

#check @adSuLie
#check @adSuLie_toLieAlg
#check @adSuAut
#check @adSuRep
#check @killingForm_adSuLie
#check @killingForm_adSuLie_via_inHouse
#check @killingForm_adSuLinear_via_inHouse
#check @inHouse_killingForm_eq_trace_adInHouse
#check @ad_eq_lieAlgebra_ad
#check @SU2Control.adSuLie_diagI_ne_one
#check @SU2Control.adSuAut_not_injective
#check @SU2Control.scaleTwo_not_mem_lieAutSubgroup

/-! ## Kernel guards -/

assert_pure_kernel ofLieAlg
assert_pure_kernel ofLieAlg_val
assert_pure_kernel toLieAlg_val
assert_pure_kernel toLieAlg_ofLieAlg
assert_pure_kernel ofLieAlg_toLieAlg
assert_pure_kernel lie_val
assert_pure_kernel ad_eq_lieAlgebra_ad
assert_pure_kernel inHouse_killingForm_eq_trace_ad
assert_pure_kernel ofLieAlg_ad
assert_pure_kernel adInHouseLinear
assert_pure_kernel adInHouseLinear_apply
assert_pure_kernel adInHouseLinear_eq
assert_pure_kernel inHouse_killingForm_eq_trace_adInHouse
assert_pure_kernel adSuLinear
assert_pure_kernel adSuLinear_val
assert_pure_kernel adSuLinear_lie
assert_pure_kernel adSuLinear_inv_apply
assert_pure_kernel adSuLinear_apply_inv
assert_pure_kernel adSuLie
assert_pure_kernel adSuLie_apply_val
assert_pure_kernel adSuLie_toLieAlg
assert_pure_kernel adSuLie_ofLieAlg
assert_pure_kernel adSuLie_symm
assert_pure_kernel adSuLie_one
assert_pure_kernel adSuLie_mul
assert_pure_kernel adSuLie_mul_apply
assert_pure_kernel killingForm_adSuLie
assert_pure_kernel killingForm_adSuLinear_via_inHouse
assert_pure_kernel killingForm_adSuLie_via_inHouse
assert_pure_kernel scaled_traceForm_Ad
assert_pure_kernel lieAlgebra_ad_adSuLie
assert_pure_kernel lieAutSubgroup
assert_pure_kernel toLieEquiv
assert_pure_kernel toLieEquiv_apply
assert_pure_kernel mem_lieAutSubgroup_iff
assert_pure_kernel killingForm_lieAut
assert_pure_kernel adSuAut
assert_pure_kernel adSuAut_apply
assert_pure_kernel toLieEquiv_adSuAut
assert_pure_kernel adSuRep
assert_pure_kernel adSuRep_apply
assert_pure_kernel adSuRep_lie
assert_pure_kernel suSubmoduleEquiv
assert_pure_kernel adSuRep_suSubmoduleEquiv
assert_pure_kernel killingForm_adSuAut
assert_pure_kernel adSuLie_su_one
assert_pure_kernel SU2Control.adSuLie_diagI_T₁_ne
assert_pure_kernel SU2Control.adSuLie_diagI_ne_one
assert_pure_kernel SU2Control.adSuAut_ne_one
assert_pure_kernel SU2Control.adSuLie_negOne
assert_pure_kernel SU2Control.adSuAut_not_injective
assert_pure_kernel SU2Control.adSuRep_not_injective
assert_pure_kernel SU2Control.killingForm_adSuLie_diagI_T₁
assert_pure_kernel SU2Control.scaleTwo
assert_pure_kernel SU2Control.killingForm_scaleTwo_suH
assert_pure_kernel SU2Control.scaleTwo_changes_killingForm
assert_pure_kernel SU2Control.scaleTwo_not_mem_lieAutSubgroup
assert_pure_kernel SU2Control.not_forall_linearEquiv_preserves_killingForm
assert_pure_kernel SU2Control.quarterTurn
assert_pure_kernel SU2Control.quarterTurn_mul_self
assert_pure_kernel SU2Control.adSuLie_symm_ne_self
assert_pure_kernel SU2Control.diagI_mul_self
assert_pure_kernel SU2Control.adSuLie_diagI_symm

#print axioms adSuLie
#print axioms adSuLie_one
#print axioms adSuLie_mul
#print axioms adSuLie_symm
#print axioms adSuLie_toLieAlg
#print axioms adSuAut
#print axioms adSuRep
#print axioms killingForm_adSuLie
#print axioms killingForm_adSuLinear_via_inHouse
#print axioms killingForm_adSuLie_via_inHouse
#print axioms scaled_traceForm_Ad
#print axioms killingForm_adSuAut
#print axioms ad_eq_lieAlgebra_ad
#print axioms inHouse_killingForm_eq_trace_ad
#print axioms adInHouseLinear
#print axioms inHouse_killingForm_eq_trace_adInHouse
#print axioms lieAlgebra_ad_adSuLie
#print axioms mem_lieAutSubgroup_iff
#print axioms adSuRep_suSubmoduleEquiv
#print axioms adSuLie_su_one
#print axioms SU2Control.adSuLie_diagI_ne_one
#print axioms SU2Control.adSuAut_ne_one
#print axioms SU2Control.adSuLie_negOne
#print axioms SU2Control.adSuAut_not_injective
#print axioms SU2Control.adSuRep_not_injective
#print axioms SU2Control.killingForm_adSuLie_diagI_T₁
#print axioms SU2Control.scaleTwo_not_mem_lieAutSubgroup
#print axioms SU2Control.not_forall_linearEquiv_preserves_killingForm
#print axioms SU2Control.adSuLie_symm_ne_self
#print axioms SU2Control.adSuLie_diagI_symm

end PhysProof.SpecialUnitaryAdjointKilling
