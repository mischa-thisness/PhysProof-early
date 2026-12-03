/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/
import Mathlib.Analysis.LocallyConvex.WithSeminorms
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Physics.QFT.Axioms.SchwartzOSTheory
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Util.AssertPureKernel

/-!
# Schwartz-Tempered Wightman Field Specification and Non-Zero Mean-Field Witness

`WightmanAxioms.lean` packages `WightmanTheory FieldIndex H` with
`fieldMap : FieldIndex → SchwartzSpace4 → (commonDomain →ₗ[ℂ] commonDomain)` and
`spinRep : SL2C → FieldIndex → FieldIndex → ℂ`, leaving four standard Streater-Wightman
regularity and algebraic clauses implicit in docstrings:

1. **Weak tempered Schwartz continuity of matrix elements (`W4` distributional continuity):**
   For every field component `α` and domain vectors `ψ, φ ∈ commonDomain`, the smeared
   matrix element `f ↦ ⟨ψ, φ_α(f) φ⟩` is a continuous linear functional on `SchwartzSpace4`
   (`SchwartzSpace4 →L[ℝ] ℂ`, i.e., `TemperedDistributionC 4`; `SchwartzSpace4` in
   `WightmanAxioms.lean` is real-valued `SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ`).
2. **Strong vector-norm Schwartz-seminorm temperedness (`fieldMap_seminorm_bound`):**
   For every `α : FI` and `ψ ∈ commonDomain`, the Hilbert-space vector norm
   `‖(qft.fieldMap α f ψ : H)‖` is bounded by a finite supremum of Laurent-Schwartz seminorms
   `C * (s.sup (schwartzSeminormFamily ℝ (EuclideanSpace ℝ (Fin 4)) ℝ)) f`. Unlike weak
   continuity on an incomplete dense domain `commonDomain`, this bounds `f ↦ φ_α(f) ψ ∈ H`
   directly in norm and upgrades it via `SchwartzMap.mkCLMtoNormedSpace` to a strong continuous
   linear map `fieldMapVectorCLM α ψ : SchwartzSpace4 →L[ℝ] H`. (Domain `ℂ`-linearity of
   `qft.fieldMap α f` is already enforced by `→ₗ[ℂ]`; `fieldMap_add` and `fieldMap_smul` are
   provided as derived `[simp]` lemmas.)
3. **Hermiticity / star-adjoint relation on real Schwartz test functions:**
   Involutive charge-conjugation / adjoint index `starIndex : FI → FI` satisfying
   `⟨φ_α(f) ψ, χ⟩ = ⟨ψ, φ_{starIndex α}(f) χ⟩` for real-valued `f ∈ SchwartzSpace4` and
   `ψ, χ ∈ commonDomain` (with `starIndex = id` for neutral bosonic fields).
4. **Finite-dimensional Lorentz spin representation homomorphism laws (`W6`):**
   `spinRep_one` (`S(1)_{α,β} = δ_{α,β}`) and `spinRep_mul`
   (`S(A * B)_{α,γ} = ∑_β S(A)_{α,β} S(B)_{β,γ}`).

From `TemperedWightmanEnhancement`, we prove in pure kernel:
- `fieldMap_test_add` and `fieldMap_test_smul` (`matrixElementCLM` + density of `commonDomain`
  force `ℝ`-linearity in the test function `f`),
- `fieldMapVectorCLM` and `fieldMap_vector_continuous` (strong norm continuity of `f ↦ φ_α(f) ψ`),
- `smeared_twoPoint_continuous` and `smeared_twoPoint_continuous_right` (separate Schwartz
  continuity of `W₂(α, f; β, g)` in both test-function slots, the second slot via Hermiticity),
- `smeared_twoPoint_seminorm_bound` (finite Schwartz seminorm majorization of `W₂`),
- `spinRep_inv_mul_cancel` and `spinRep_mul_inv_cancel`,
- and construct both `vacuumWightmanTheory` (`fieldMap = 0`) and a **non-zero c-number mean-field
  witness** `meanFieldWightmanTheory` (`fieldMap () f = ((schwartzIntegral f : ℝ) : ℂ) • id` on
  `H = ℂ`), proving `PoincareCover` invariance of Lebesgue integration on `ℝ⁴` via `det Λ = 1`
  (`schwartzIntegral_poincareActTestFn`), non-vanishing field operators and 2-point functions on
  `schwartzUnitBump`, `isNonGaussian`, and the honest 1D scope boundary
  `¬ meanFieldWightmanTheory.isNontrivial` (since any finite-dimensional unitary representation of
  `PoincareCover` with unique vacuum has `dim H ≤ 1`, where every vector lies in `ℂ ∙ Ω`).
- and the weak-W4 witness `squaredMeanFieldWightmanTheory` (`fieldMap () f = (∫ f)² • id`), a
  `WightmanTheory` whose field is not additive in `f`
  (`squaredMeanFieldWightmanTheory_fieldMap_not_additive`) and so admits no enhancement
  (`squaredMeanFieldWightmanTheory_not_tempered`): bare `WightmanTheory` does not encode W4.
-/

set_option autoImplicit false

/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* The only inhabitant built here, `vacuumTemperedWightmanEnhancement`, lives on a
  `WightmanTheory Unit ℂ` (a one-dimensional Hilbert space). It shows the added clauses
  are jointly consistent; it is not evidence that a non-trivial tempered theory exists.
* Update (2026-11-12): Replaced the redundant `fieldMap_add` / `fieldMap_smul` structure fields
  (already given by `commonDomain →ₗ[ℂ] commonDomain`, kept as derived `[simp]` lemmas) with
  strong vector-norm Schwartz-seminorm temperedness (`fieldMap_seminorm_bound`, yielding
  `fieldMapVectorCLM : SchwartzSpace4 →L[ℝ] H`), and added a non-zero 1D c-number mean-field
  witness (`meanFieldWightmanTheory`, `meanFieldTemperedWightmanEnhancement`) with
  `fieldMap () schwartzUnitBump ≠ 0`, `smearedWightmanFunction ≠ 0`, and `isNonGaussian`, while
  recording its exact 1D scope boundary (`not_isNontrivial_meanFieldWightmanTheory`).
-/

noncomputable section

namespace PhysProof.Physics.QFT.Axioms

open MeasureTheory PhysProof
open scoped BigOperators NNReal

/-! ## 1. `TemperedWightmanEnhancement` Structure -/

/-- Tempered-distribution, strong vector-norm seminorm control, Hermiticity, and Lorentz-spin
homomorphism enhancement over `WightmanTheory FI H`. -/
structure TemperedWightmanEnhancement
    {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) where
  /-- Continuous `ℝ`-linear tempered distribution `f ↦ ⟨ψ, φ_α(f) φ⟩` on real-valued
  `SchwartzSpace4` (`TemperedDistributionC 4`). -/
  matrixElementCLM :
    FI → qft.commonDomain → qft.commonDomain → (SchwartzSpace4 →L[ℝ] ℂ)
  /-- Compatibility pinning `matrixElementCLM α ψ φ f` to the Hilbert-space matrix element
  `⟨ψ, φ_α(f) φ⟩`. -/
  matrixElementCLM_apply :
    ∀ (α : FI) (ψ φ : qft.commonDomain) (f : SchwartzSpace4),
      matrixElementCLM α ψ φ f = @inner ℂ H _ (ψ : H) (qft.fieldMap α f φ : H)
  /-- Strong vector-norm Schwartz-seminorm temperedness: for each component `α : FI` and domain
  vector `ψ ∈ qft.commonDomain`, the Hilbert-space vector norm `‖(qft.fieldMap α f ψ : H)‖` is
  controlled by a finite supremum of Laurent-Schwartz seminorms on `SchwartzSpace4`. -/
  fieldMap_seminorm_bound :
    ∀ (α : FI) (ψ : qft.commonDomain),
      ∃ (s : Finset (ℕ × ℕ)) (C : ℝ), 0 ≤ C ∧
        ∀ f : SchwartzSpace4,
          ‖(qft.fieldMap α f ψ : H)‖ ≤
            C * (s.sup (schwartzSeminormFamily ℝ (EuclideanSpace ℝ (Fin 4)) ℝ)) f
  /-- Charge-conjugation / Hermitian-adjoint component involution on `FI`
  (`id` for neutral real bosonic fields). -/
  starIndex : FI → FI
  starIndex_involutive : Function.Involutive starIndex
  /-- Hermiticity on `qft.commonDomain` for real-valued Schwartz test functions `f`:
  `⟨φ_α(f) ψ, χ⟩ = ⟨ψ, φ_{starIndex α}(f) χ⟩`. -/
  fieldMap_hermitian :
    ∀ (α : FI) (f : SchwartzSpace4) (ψ χ : qft.commonDomain),
      @inner ℂ H _ (qft.fieldMap α f ψ : H) (χ : H) =
        @inner ℂ H _ (ψ : H) (qft.fieldMap (starIndex α) f χ : H)
  /-- Identity law `S(1)_{α,β} = δ_{α,β}` for the spin representation of `SL(2, ℂ)`. -/
  spinRep_one :
    ∀ (α β : FI), qft.spinRep 1 α β = if α = β then 1 else 0
  /-- Multiplicative matrix-homomorphism law `S(A * B) = S(A) * S(B)` on `SL(2, ℂ)`. -/
  spinRep_mul :
    ∀ (A B : SL2C) (α γ : FI),
      qft.spinRep (A * B) α γ = ∑ β : FI, qft.spinRep A α β * qft.spinRep B β γ

/-! ## 2. Pure-Kernel Consequences of `TemperedWightmanEnhancement` -/

section Consequences

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
  {qft : WightmanTheory FI H}

/-- Domain addition law on `qft.commonDomain` (inherited directly from the `→ₗ[ℂ]` type of
`qft.fieldMap α f`). -/
@[simp]
theorem TemperedWightmanEnhancement.fieldMap_add
    (_enh : TemperedWightmanEnhancement qft) (α : FI) (f : SchwartzSpace4)
    (ψ φ : qft.commonDomain) :
    qft.fieldMap α f (ψ + φ) = qft.fieldMap α f ψ + qft.fieldMap α f φ :=
  (qft.fieldMap α f).map_add ψ φ

/-- Domain `ℂ`-scalar-multiplication law on `qft.commonDomain` (inherited directly from the
`→ₗ[ℂ]` type of `qft.fieldMap α f`). -/
@[simp]
theorem TemperedWightmanEnhancement.fieldMap_smul
    (_enh : TemperedWightmanEnhancement qft) (α : FI) (f : SchwartzSpace4)
    (c : ℂ) (ψ : qft.commonDomain) :
    qft.fieldMap α f (c • ψ) = c • qft.fieldMap α f ψ :=
  (qft.fieldMap α f).map_smul c ψ

/-- Smeared field operators map the zero domain vector `0 ∈ commonDomain` to `0`. -/
theorem TemperedWightmanEnhancement.fieldMap_zero_right
    (_enh : TemperedWightmanEnhancement qft) (α : FI) (f : SchwartzSpace4) :
    qft.fieldMap α f 0 = 0 :=
  (qft.fieldMap α f).map_zero

/-- **Derived Test-Function Additivity:** Continuity/linearity of `matrixElementCLM` plus
density of `qft.commonDomain` forces `qft.fieldMap α (f + g) = qft.fieldMap α f + qft.fieldMap α g`
on `commonDomain`! -/
theorem TemperedWightmanEnhancement.fieldMap_test_add
    (enh : TemperedWightmanEnhancement qft) (α : FI) (f g : SchwartzSpace4) :
    qft.fieldMap α (f + g) = qft.fieldMap α f + qft.fieldMap α g := by
  apply LinearMap.ext
  intro φ
  apply Subtype.ext
  rw [LinearMap.add_apply, Submodule.coe_add]
  apply qft.domain_dense.eq_of_inner_right ℂ
  intro ψ hψ
  let ψD : qft.commonDomain := ⟨ψ, hψ⟩
  rw [inner_add_right]
  change @inner ℂ H _ (ψD : H) (qft.fieldMap α (f + g) φ : H) =
    @inner ℂ H _ (ψD : H) (qft.fieldMap α f φ : H) +
      @inner ℂ H _ (ψD : H) (qft.fieldMap α g φ : H)
  rw [← enh.matrixElementCLM_apply, ← enh.matrixElementCLM_apply,
    ← enh.matrixElementCLM_apply, map_add]

/-- **Derived Test-Function `ℝ`-Homogeneity:** `matrixElementCLM` + `domain_dense` forces
`qft.fieldMap α (c • f) φ = (c : ℂ) • qft.fieldMap α f φ`! -/
theorem TemperedWightmanEnhancement.fieldMap_test_smul
    (enh : TemperedWightmanEnhancement qft) (α : FI) (c : ℝ) (f : SchwartzSpace4)
    (φ : qft.commonDomain) :
    qft.fieldMap α (c • f) φ = (c : ℂ) • qft.fieldMap α f φ := by
  apply Subtype.ext
  rw [Submodule.coe_smul]
  apply qft.domain_dense.eq_of_inner_right ℂ
  intro ψ hψ
  let ψD : qft.commonDomain := ⟨ψ, hψ⟩
  rw [inner_smul_right]
  change @inner ℂ H _ (ψD : H) (qft.fieldMap α (c • f) φ : H) =
    (c : ℂ) * @inner ℂ H _ (ψD : H) (qft.fieldMap α f φ : H)
  rw [← enh.matrixElementCLM_apply, ← enh.matrixElementCLM_apply,
    map_smul, Complex.real_smul]

/-- Smeared against the zero test function `0 : SchwartzSpace4`, every field operator
vanishes on `qft.commonDomain`. -/
theorem TemperedWightmanEnhancement.fieldMap_zero_test
    (enh : TemperedWightmanEnhancement qft) (α : FI) (φ : qft.commonDomain) :
    qft.fieldMap α 0 φ = 0 := by
  simpa using enh.fieldMap_test_smul α 0 0 φ

/-- **Strong Hilbert-Space Vector-Valued Tempered Distribution (`SchwartzSpace4 →L[ℝ] H`):**
Combining derived test-function `ℝ`-linearity (`fieldMap_test_add`, `fieldMap_test_smul`) with
`fieldMap_seminorm_bound` upgrades `f ↦ (qft.fieldMap α f ψ : H)` to a norm-continuous `ℝ`-linear
map from `SchwartzSpace4` into `H`. -/
def TemperedWightmanEnhancement.fieldMapVectorCLM
    (enh : TemperedWightmanEnhancement qft) (α : FI) (ψ : qft.commonDomain) :
    SchwartzSpace4 →L[ℝ] H :=
  SchwartzMap.mkCLMtoNormedSpace (𝕜 := ℝ) (fun f : SchwartzSpace4 => (qft.fieldMap α f ψ : H))
    (fun f g => by
      rw [enh.fieldMap_test_add α f g]
      rfl)
    (fun c f => by
      rw [enh.fieldMap_test_smul α c f ψ, Submodule.coe_smul, Complex.coe_smul,
        RingHom.id_apply])
    (enh.fieldMap_seminorm_bound α ψ)

@[simp]
theorem TemperedWightmanEnhancement.fieldMapVectorCLM_apply
    (enh : TemperedWightmanEnhancement qft) (α : FI) (ψ : qft.commonDomain)
    (f : SchwartzSpace4) :
    enh.fieldMapVectorCLM α ψ f = (qft.fieldMap α f ψ : H) := rfl

/-- Strong norm continuity of `f ↦ (qft.fieldMap α f ψ : H)` on `SchwartzSpace4`. -/
theorem TemperedWightmanEnhancement.fieldMap_vector_continuous
    (enh : TemperedWightmanEnhancement qft) (α : FI) (ψ : qft.commonDomain) :
    Continuous (fun f : SchwartzSpace4 => (qft.fieldMap α f ψ : H)) :=
  (enh.fieldMapVectorCLM α ψ).continuous

/-- Express the smeared 2-point Wightman function `W₂(α, f; β, g)` directly as the
continuous linear functional `enh.matrixElementCLM α vac (qft.fieldMap β g vac) f`. -/
theorem TemperedWightmanEnhancement.smeared_twoPoint_eq_matrixElementCLM
    (enh : TemperedWightmanEnhancement qft) (α β : FI) (f g : SchwartzSpace4) :
    smearedWightmanFunction qft [(α, f), (β, g)] =
      enh.matrixElementCLM α ⟨qft.vacuum, qft.vacuum_in_domain⟩
        (qft.fieldMap β g ⟨qft.vacuum, qft.vacuum_in_domain⟩) f := by
  simp [smearedWightmanFunction, WightmanTheory.applyFieldOps, enh.matrixElementCLM_apply]

/-- **Schwartz Continuity of Smeared 2-Point Function (First Slot):**
For every fixed `g : SchwartzSpace4`, `f ↦ W₂(α, f; β, g)` is continuous on `SchwartzSpace4`. -/
theorem TemperedWightmanEnhancement.smeared_twoPoint_continuous
    (enh : TemperedWightmanEnhancement qft) (α β : FI) (g : SchwartzSpace4) :
    Continuous (fun f : SchwartzSpace4 => smearedWightmanFunction qft [(α, f), (β, g)]) := by
  have heq : (fun f : SchwartzSpace4 => smearedWightmanFunction qft [(α, f), (β, g)]) =
      enh.matrixElementCLM α ⟨qft.vacuum, qft.vacuum_in_domain⟩
        (qft.fieldMap β g ⟨qft.vacuum, qft.vacuum_in_domain⟩) := by
    funext f
    exact enh.smeared_twoPoint_eq_matrixElementCLM α β f g
  rw [heq]
  exact (enh.matrixElementCLM α _ _).continuous

/-- **Schwartz Continuity of Smeared 2-Point Function (Second Slot via Hermiticity):**
Using `fieldMap_hermitian` with `involutive starIndex`,
`⟨Ω, φ_α(f) φ_β(g) Ω⟩ = ⟨φ_{starIndex α}(f) Ω, φ_β(g) Ω⟩`, so `g ↦ W₂(α, f; β, g)` is
also continuous on `SchwartzSpace4`! -/
theorem TemperedWightmanEnhancement.smeared_twoPoint_continuous_right
    (enh : TemperedWightmanEnhancement qft) (α β : FI) (f : SchwartzSpace4) :
    Continuous (fun g : SchwartzSpace4 => smearedWightmanFunction qft [(α, f), (β, g)]) := by
  let vac : qft.commonDomain := ⟨qft.vacuum, qft.vacuum_in_domain⟩
  have heq : (fun g : SchwartzSpace4 => smearedWightmanFunction qft [(α, f), (β, g)]) =
      enh.matrixElementCLM β (qft.fieldMap (enh.starIndex α) f vac) vac := by
    funext g
    simp only [smearedWightmanFunction, WightmanTheory.applyFieldOps, List.foldr_cons,
      List.foldr_nil, enh.matrixElementCLM_apply]
    have hherm := enh.fieldMap_hermitian (enh.starIndex α) f vac (qft.fieldMap β g vac)
    rw [enh.starIndex_involutive α] at hherm
    exact hherm.symm
  rw [heq]
  exact (enh.matrixElementCLM β _ _).continuous

/-- **Schwartz Seminorm Majorization of Smeared 2-Point Function:**
For every `α, β : FI` and fixed `g : SchwartzSpace4`, there exist a finite index set
`s : Finset (ℕ × ℕ)` and a strictly positive constant `C : ℝ≥0` (`C ≠ 0`) bounding
`‖W₂(α, f; β, g)‖ ≤ C * (s.sup (schwartzSeminormFamily ℝ (EuclideanSpace ℝ (Fin 4)) ℝ)) f`
for all `f : SchwartzSpace4`. -/
theorem TemperedWightmanEnhancement.smeared_twoPoint_seminorm_bound
    (enh : TemperedWightmanEnhancement qft) (α β : FI) (g : SchwartzSpace4) :
    ∃ (s : Finset (ℕ × ℕ)) (C : ℝ≥0), C ≠ 0 ∧
      ∀ f : SchwartzSpace4,
        ‖smearedWightmanFunction qft [(α, f), (β, g)]‖ ≤
          (C : ℝ) *
            (s.sup (schwartzSeminormFamily ℝ (EuclideanSpace ℝ (Fin 4)) ℝ)) f := by
  let L : SchwartzSpace4 →L[ℝ] ℂ :=
    enh.matrixElementCLM α ⟨qft.vacuum, qft.vacuum_in_domain⟩
      (qft.fieldMap β g ⟨qft.vacuum, qft.vacuum_in_domain⟩)
  let q : Seminorm ℝ SchwartzSpace4 := (normSeminorm ℝ ℂ).comp L.toLinearMap
  have hq_cont : Continuous q := continuous_norm.comp L.continuous
  obtain ⟨s, C, hC, hle⟩ :=
    Seminorm.bound_of_continuous
      (schwartz_withSeminorms ℝ (EuclideanSpace ℝ (Fin 4)) ℝ) q hq_cont
  refine ⟨s, C, hC, fun f => ?_⟩
  rw [enh.smeared_twoPoint_eq_matrixElementCLM α β f g]
  simpa [q, L, NNReal.smul_def] using hle f

/-- **Left-Inverse Law for Lorentz Spin Representation:**
`∑_β S(A⁻¹)_{α,β} S(A)_{β,γ} = δ_{α,γ}` for every `A ∈ SL(2, ℂ)`. -/
theorem TemperedWightmanEnhancement.spinRep_inv_mul_cancel
    (enh : TemperedWightmanEnhancement qft) (A : SL2C) (α γ : FI) :
    (∑ β : FI, qft.spinRep A⁻¹ α β * qft.spinRep A β γ) =
      if α = γ then 1 else 0 := by
  rw [← enh.spinRep_mul A⁻¹ A α γ, inv_mul_cancel, enh.spinRep_one]

/-- **Right-Inverse Law for Lorentz Spin Representation:**
`∑_β S(A)_{α,β} S(A⁻¹)_{β,γ} = δ_{α,γ}` for every `A ∈ SL(2, ℂ)`. -/
theorem TemperedWightmanEnhancement.spinRep_mul_inv_cancel
    (enh : TemperedWightmanEnhancement qft) (A : SL2C) (α γ : FI) :
    (∑ β : FI, qft.spinRep A α β * qft.spinRep A⁻¹ β γ) =
      if α = γ then 1 else 0 := by
  rw [← enh.spinRep_mul A A⁻¹ α γ, mul_inv_cancel, enh.spinRep_one]

end Consequences

/-! ## 3. Concrete Pure-Kernel Inhabited Model (`WightmanTheory Unit ℂ`) -/

/-- Every vector `x ∈ ℂ` lies in the Stone generator domain of `trivialGroup`, and its
generator value is `0`. -/
theorem trivialGroup_generator_domain_and_zero (x : ℂ) :
    ∃ hx : x ∈ StronglyContUnitaryGroup.trivialGroup.generator.domain,
      StronglyContUnitaryGroup.trivialGroup.generator.toFun ⟨x, hx⟩ = 0 := by
  have hlim : Filter.Tendsto
      (fun t : ℝ =>
        ((t : ℂ) * Complex.I)⁻¹ •
          (((StronglyContUnitaryGroup.trivialGroup.U t).toClm x) - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (0 : ℂ)) := by
    have hzero : (fun t : ℝ =>
        ((t : ℂ) * Complex.I)⁻¹ •
          (((StronglyContUnitaryGroup.trivialGroup.U t).toClm x) - x)) =
        fun _ => (0 : ℂ) := by
      funext t
      simp [StronglyContUnitaryGroup.trivialGroup, UnitaryOp.one]
    rw [hzero]
    exact tendsto_const_nhds
  have hx : x ∈ StronglyContUnitaryGroup.trivialGroup.generator.domain := ⟨0, hlim⟩
  exact ⟨hx, tendsto_nhds_unique hx.choose_spec hlim⟩

/-- Extensionality for `BorelPVM` via its projection family. -/
private theorem borelPVM_ext {K : Type*} [NormedAddCommGroup K]
    [InnerProductSpace ℂ K] [CompleteSpace K]
    {E₁ E₂ : BorelPVM K}
    (h : ∀ (S : Set ℝ) (hS : MeasurableSet S), E₁.proj S hS = E₂.proj S hS) :
    E₁ = E₂ := by
  cases E₁
  cases E₂
  have hproj : _ = _ := funext fun S => funext fun hS => h S hS
  subst hproj
  rfl

/-- The `μ`-marginal of `(diracPVM4 0).toBorelPVM4` on `ℂ` is `BorelPVM.dirac 0`. -/
theorem marginalPVMB_diracPVM4_zero (μ : Fin 4) :
    ((diracPVM4 (H := ℂ) 0).toBorelPVM4).marginalPVMB μ = BorelPVM.dirac 0 := by
  apply borelPVM_ext
  intro S hS
  by_cases h0 : (0 : ℝ) ∈ S
  · have hp : (0 : Fin 4 → ℝ) ∈ (fun p : Fin 4 → ℝ => p μ) ⁻¹' S := h0
    simp [BorelPVM4.marginalPVMB, diracPVM4, BorelPVM.dirac, h0, hp]
  · have hp : (0 : Fin 4 → ℝ) ∉ (fun p : Fin 4 → ℝ => p μ) ⁻¹' S := h0
    simp [BorelPVM4.marginalPVMB, diracPVM4, BorelPVM.dirac, h0, hp]

/-- `BorelPVM.dirac 0` represents `trivialGroup.generator` at the `RepresentsBW` grade. -/
theorem representsBW_trivialGroup_dirac_zero :
    BoundedTransformLift.RepresentsBW
      StronglyContUnitaryGroup.trivialGroup.generator
      (stones_theorem_reverse StronglyContUnitaryGroup.trivialGroup)
      (BorelPVM.dirac (H := ℂ) 0) := by
  rw [BorelPVM.representsBW_iff_dom_tie]
  refine ⟨fun x => ?_, fun x y => ?_⟩
  · constructor
    · intro _
      rw [BorelPVM.scalarPVMMeasureB_dirac]
      exact (integrable_dirac enorm_lt_top).smul_measure ENNReal.ofReal_ne_top
    · intro _
      exact (trivialGroup_generator_domain_and_zero x).1
  · obtain ⟨hx, hval⟩ := trivialGroup_generator_domain_and_zero (x : ℂ)
    have hxeq : x = ⟨(x : ℂ), hx⟩ := Subtype.ext rfl
    rw [hxeq, hval, inner_zero_left, BorelPVM.offDiagIntegralB_dirac]
    simp

/-- Concrete pure-kernel inhabited `WightmanTheory Unit ℂ`:
1D vacuum sector `H = ℂ` with `Ω = 1`, trivial `PoincareCover` representation, Stone-verified
zero momentum generators `trivialGroup.generator`, Borel-grade Dirac spectral measures at
`p = 0 ∈ V⁺`, and zero smeared scalar field. -/
def vacuumWightmanTheory : WightmanTheory Unit ℂ where
  separable := inferInstance
  commonDomain := ⊤
  domain_dense := by simp
  vacuum := 1
  vacuum_in_domain := Submodule.mem_top
  vacuum_norm := norm_one
  poincareRep _ := 1
  poincareRep_mul _ _ := (mul_one 1).symm
  poincareRep_one := rfl
  poincareRep_unitary _ _ _ := rfl
  vacuum_invariant _ := rfl
  vacuum_unique ψ _ := ⟨ψ, by simp⟩
  energyMomentumOp _ := StronglyContUnitaryGroup.trivialGroup.generator
  momentum_selfAdjoint _ :=
    stones_theorem_reverse StronglyContUnitaryGroup.trivialGroup
  translations_generated _ :=
    ⟨StronglyContUnitaryGroup.trivialGroup, fun _ => rfl,
      Set.Subset.rfl, Set.Subset.rfl⟩
  spectralMeasureH :=
    { pvm := BorelPVM.dirac 0
      represents := representsBW_trivialGroup_dirac_zero }
  jointSpectralMeasure :=
    { pvm := (diracPVM4 0).toBorelPVM4
      represents := fun μ => by
        rw [marginalPVMB_diracPVM4_zero μ]
        exact representsBW_trivialGroup_dirac_zero }
  spectralCondition S _ hsub := by
    have h0 : (0 : Fin 4 → ℝ) ∈ forwardLightCone := by
      refine ⟨le_rfl, ?_⟩
      simp [lorentzInner]
    have hnot : (0 : Fin 4 → ℝ) ∉ S := fun hm => hsub hm h0
    simp [diracPVM4, hnot]
  fieldMap _ _ := 0
  spinRep _ _ _ := 1
  poincareRep_domain _ _ := Submodule.mem_top
  covariance _ _ _ _ := by simp
  locality _ _ _ _ _ _ := rfl

@[simp]
theorem vacuumWightmanTheory_fieldMap (α : Unit) (f : SchwartzSpace4) :
    vacuumWightmanTheory.fieldMap α f = 0 := rfl

@[simp]
theorem vacuumWightmanTheory_spinRep (A : SL2C) (α β : Unit) :
    vacuumWightmanTheory.spinRep A α β = 1 := rfl

/-- Concrete pure-kernel `TemperedWightmanEnhancement` on `vacuumWightmanTheory`. -/
def vacuumTemperedWightmanEnhancement :
    TemperedWightmanEnhancement vacuumWightmanTheory where
  matrixElementCLM _ _ _ := 0
  matrixElementCLM_apply _ _ _ _ := by simp
  fieldMap_seminorm_bound _ _ := ⟨∅, 0, le_rfl, fun _ => by simp⟩
  starIndex := id
  starIndex_involutive _ := rfl
  fieldMap_hermitian _ _ _ _ := by simp
  spinRep_one α β := by
    cases α; cases β
    simp
  spinRep_mul _ _ _ _ := by simp

/-! ## 3B. Non-Zero Mean-Field Witness (`meanFieldWightmanTheory`) and 1D Scope Boundary -/

/-- **Poincaré Invariance of Lebesgue Integration on `SchwartzSpace4`:**
For every `g = (a, A) ∈ PoincareCover = ℝ⁴ ⋊ SL(2, ℂ)` and `f : SchwartzSpace4`,
`schwartzIntegral (poincareActTestFn g f) = schwartzIntegral f`, because `(sl2c_to_lorentz A)⁻¹`
belongs to `RestrictedLorentzGroup` (`det = 1`) and Haar/Lebesgue measure on `ℝ⁴` is invariant
under both translations and unit-determinant linear maps. -/
theorem schwartzIntegral_poincareActTestFn (g : PoincareCover) (f : SchwartzSpace4) :
    schwartzIntegral (poincareActTestFn g f) = schwartzIntegral f := by
  let ec : Spacetime4 ≃L[ℝ] (Fin 4 → ℝ) := PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 4 => ℝ)
  let e : Spacetime4 ≃ₗ[ℝ] (Fin 4 → ℝ) := ec.toLinearEquiv
  let Λ_inv : RestrictedLorentzGroup := (sl2c_to_lorentz g.2)⁻¹
  let L_E : Spacetime4 →ₗ[ℝ] Spacetime4 :=
    e.symm.toLinearMap.comp (Λ_inv.val.mulVecLin.comp e.toLinearMap)
  have hL_conj : L_E =
      (e.symm : (Fin 4 → ℝ) →ₗ[ℝ] Spacetime4) ∘ₗ
        Λ_inv.val.mulVecLin ∘ₗ (e.symm.symm : Spacetime4 →ₗ[ℝ] (Fin 4 → ℝ)) := rfl
  have hdet : LinearMap.det L_E = 1 := by
    rw [hL_conj, LinearMap.det_conj, show Λ_inv.val.mulVecLin = Matrix.toLin' Λ_inv.val from rfl,
      LinearMap.det_toLin', Λ_inv.prop.2.1]
  have hdet_ne : LinearMap.det L_E ≠ 0 := by
    rw [hdet]
    exact one_ne_zero
  let cle_L : Spacetime4 ≃L[ℝ] Spacetime4 := (L_E.equivOfDetNeZero hdet_ne).toContinuousLinearEquiv
  let me_L : Spacetime4 ≃ᵐ Spacetime4 := cle_L.toHomeomorph.toMeasurableEquiv
  have hme_coe : (me_L : Spacetime4 → Spacetime4) = ⇑L_E := rfl
  have hmap : Measure.map me_L (volume : Measure Spacetime4) = volume := by
    rw [hme_coe, Measure.map_linearMap_addHaar_eq_smul_addHaar volume hdet_ne, hdet, inv_one,
      abs_one, ENNReal.ofReal_one, one_smul]
  have hpt : ∀ x : Spacetime4, poincareActTestFn g f x = f (me_L (x - e.symm g.1)) := by
    intro x
    change f ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
      (Λ_inv.val.mulVec ((WithLp.equiv 2 (Fin 4 → ℝ)) x - g.1))) =
      f (e.symm (Λ_inv.val.mulVec (e (x - e.symm g.1))))
    have hex : e (x - e.symm g.1) = (WithLp.equiv 2 (Fin 4 → ℝ)) x - g.1 := by
      rw [map_sub, e.apply_symm_apply]
      rfl
    rw [hex]
    rfl
  simp only [schwartzIntegral_apply]
  simp_rw [hpt]
  rw [integral_sub_right_eq_self (fun y : Spacetime4 => f (me_L y)) (e.symm g.1)]
  rw [← integral_map_equiv me_L (fun z : Spacetime4 => f z), hmap]

/-- **Non-Zero C-Number Mean-Field `WightmanTheory Unit ℂ`:**
Upgrades `vacuumWightmanTheory` on `H = ℂ` with the non-zero Poincaré-invariant smeared scalar
field `fieldMap () f = ((schwartzIntegral f : ℝ) : ℂ) • LinearMap.id`. Covariance holds by
`schwartzIntegral_poincareActTestFn`, and bosonic locality holds everywhere because scalar
multiples of the identity commute. -/
def meanFieldWightmanTheory : WightmanTheory Unit ℂ :=
  { vacuumWightmanTheory with
    fieldMap := fun _ f => ((schwartzIntegral f : ℝ) : ℂ) • LinearMap.id
    covariance := fun g _ f x => by
      simp only [vacuumWightmanTheory, Finset.univ_unique, Finset.sum_singleton, one_smul,
        schwartzIntegral_poincareActTestFn]
      rfl
    locality := fun _ _ f g _ ψ => by
      ext
      simp only [LinearMap.smul_apply, LinearMap.id_apply, Submodule.coe_smul, smul_eq_mul]
      exact mul_left_comm ((schwartzIntegral f : ℝ) : ℂ) ((schwartzIntegral g : ℝ) : ℂ) (ψ : ℂ) }

@[simp]
theorem meanFieldWightmanTheory_vacuum :
    meanFieldWightmanTheory.vacuum = 1 := rfl

@[simp]
theorem meanFieldWightmanTheory_fieldMap_apply (α : Unit) (f : SchwartzSpace4)
    (ψ : meanFieldWightmanTheory.commonDomain) :
    (meanFieldWightmanTheory.fieldMap α f ψ : ℂ) =
      ((schwartzIntegral f : ℝ) : ℂ) * (ψ : ℂ) := rfl

/-- Non-zero `TemperedWightmanEnhancement` on `meanFieldWightmanTheory`:
`matrixElementCLM` pairs `(ψ, φ)` with `Complex.ofRealCLM.comp schwartzIntegral`,
`fieldMap_seminorm_bound` uses Mathlib's temperate-growth `L¹` seminorm majorization
`SchwartzMap.norm_toLp_le_seminorm`, and `fieldMap_hermitian` uses real-valuedness of
`schwartzIntegral f`. -/
def meanFieldTemperedWightmanEnhancement :
    TemperedWightmanEnhancement meanFieldWightmanTheory where
  matrixElementCLM _ ψ φ :=
    (@inner ℂ ℂ _ (ψ : ℂ) (φ : ℂ)) •
      (Complex.ofRealCLM.comp schwartzIntegral)
  matrixElementCLM_apply _ ψ φ f := by
    simp only [smul_apply, ContinuousLinearMap.comp_apply,
      Complex.ofRealCLM_apply, meanFieldWightmanTheory_fieldMap_apply, smul_eq_mul]
    rw [show ((schwartzIntegral f : ℝ) : ℂ) * (φ : ℂ) =
      ((schwartzIntegral f : ℝ) : ℂ) • (φ : ℂ) from rfl,
      inner_smul_right, mul_comm]
  fieldMap_seminorm_bound _ ψ := by
    rcases SchwartzMap.norm_toLp_le_seminorm ℝ ℝ 1 (volume : Measure Spacetime4) with
      ⟨k, C₀, hC₀, hle⟩
    refine ⟨Finset.Iic (k, 0), ‖(ψ : ℂ)‖ * C₀, mul_nonneg (norm_nonneg _) hC₀, fun f => ?_⟩
    rw [meanFieldWightmanTheory_fieldMap_apply, norm_mul, Complex.norm_real]
    have hint : ‖schwartzIntegral f‖ ≤ ‖f.toLp 1 (volume : Measure Spacetime4)‖ := by
      rw [schwartzIntegral_apply, SchwartzMap.norm_toLp_one]
      exact norm_integral_le_integral_norm (fun x : Spacetime4 => f x)
    calc ‖schwartzIntegral f‖ * ‖(ψ : ℂ)‖
        = ‖(ψ : ℂ)‖ * ‖schwartzIntegral f‖ := mul_comm _ _
      _ ≤ ‖(ψ : ℂ)‖ * ‖f.toLp 1 (volume : Measure Spacetime4)‖ :=
          mul_le_mul_of_nonneg_left hint (norm_nonneg _)
      _ ≤ ‖(ψ : ℂ)‖ *
            (C₀ * (Finset.Iic (k, 0)).sup (schwartzSeminormFamily ℝ Spacetime4 ℝ) f) :=
          mul_le_mul_of_nonneg_left (hle f) (norm_nonneg _)
      _ = (‖(ψ : ℂ)‖ * C₀) *
            (Finset.Iic (k, 0)).sup (schwartzSeminormFamily ℝ Spacetime4 ℝ) f :=
          (mul_assoc _ _ _).symm
  starIndex := id
  starIndex_involutive _ := rfl
  fieldMap_hermitian _ f ψ χ := by
    simp only [id_eq, meanFieldWightmanTheory_fieldMap_apply]
    rw [show ((schwartzIntegral f : ℝ) : ℂ) * (ψ : ℂ) =
      ((schwartzIntegral f : ℝ) : ℂ) • (ψ : ℂ) from rfl,
      show ((schwartzIntegral f : ℝ) : ℂ) * (χ : ℂ) =
      ((schwartzIntegral f : ℝ) : ℂ) • (χ : ℂ) from rfl,
      inner_smul_left, inner_smul_right, Complex.conj_ofReal]
  spinRep_one α β := by
    cases α; cases β
    simp [meanFieldWightmanTheory, vacuumWightmanTheory]
  spinRep_mul _ _ _ _ := by
    simp [meanFieldWightmanTheory, vacuumWightmanTheory]

/-- `meanFieldWightmanTheory.fieldMap () schwartzUnitBump` is a non-zero operator on
`commonDomain` (it acts as the identity `1 ≠ 0` since `∫ schwartzUnitBump = 1`). -/
theorem meanFieldWightmanTheory_fieldMap_ne_zero :
    meanFieldWightmanTheory.fieldMap () schwartzUnitBump ≠ 0 := by
  intro hzero
  have h1 : (meanFieldWightmanTheory.fieldMap () schwartzUnitBump
      ⟨1, Submodule.mem_top⟩ : ℂ) = 0 := by
    rw [hzero]
    rfl
  rw [meanFieldWightmanTheory_fieldMap_apply, schwartzIntegral_unitBump,
    Complex.ofReal_one, one_mul] at h1
  exact one_ne_zero h1

/-- Evaluating the smeared 2-point Wightman function of `meanFieldWightmanTheory` on
`schwartzUnitBump` yields `1 ≠ 0`. -/
theorem meanFieldWightmanTheory_twoPoint_unitBump :
    smearedWightmanFunction meanFieldWightmanTheory
      [((), schwartzUnitBump), ((), schwartzUnitBump)] = 1 := by
  simp only [smearedWightmanFunction, WightmanTheory.applyFieldOps, List.foldr_cons,
    List.foldr_nil, meanFieldWightmanTheory_fieldMap_apply, schwartzIntegral_unitBump,
    meanFieldWightmanTheory_vacuum, Complex.ofReal_one, one_mul]
  simp

/-- The continuous linear distribution `matrixElementCLM` of
`meanFieldTemperedWightmanEnhancement` is non-zero on the vacuum state. -/
theorem meanFieldTemperedWightmanEnhancement_matrixElement_ne_zero :
    meanFieldTemperedWightmanEnhancement.matrixElementCLM ()
      ⟨meanFieldWightmanTheory.vacuum, meanFieldWightmanTheory.vacuum_in_domain⟩
      ⟨meanFieldWightmanTheory.vacuum, meanFieldWightmanTheory.vacuum_in_domain⟩ ≠ 0 := by
  intro hzero
  have hval : meanFieldTemperedWightmanEnhancement.matrixElementCLM ()
      ⟨meanFieldWightmanTheory.vacuum, meanFieldWightmanTheory.vacuum_in_domain⟩
      ⟨meanFieldWightmanTheory.vacuum, meanFieldWightmanTheory.vacuum_in_domain⟩
      schwartzUnitBump = 0 := by
    rw [hzero]
    rfl
  rw [meanFieldTemperedWightmanEnhancement.matrixElementCLM_apply,
    meanFieldWightmanTheory_fieldMap_apply, schwartzIntegral_unitBump] at hval
  simp only [meanFieldWightmanTheory_vacuum, Complex.ofReal_one, one_mul] at hval
  simp at hval

/-- `meanFieldWightmanTheory` satisfies the predicate `isNonGaussian`: at four copies of
`schwartzUnitBump`, `W₄ = 1` whereas the sum of the three `W₂·W₂` pairings is `3`.

This is not a non-vanishing connected 4-point function. The model is a c-number field with
`W₁ ≠ 0` and `W₂(f, g) = W₁(f) · W₁(g)`, so every truncated function above order 1 is zero;
`isNonGaussian` compares `W₄` with the pairings only, which is the connected function only
when `W₁ = 0`. (Integration review, 2026-11-13.) -/
theorem meanFieldWightmanTheory_isNonGaussian :
    meanFieldWightmanTheory.isNonGaussian := by
  refine ⟨(), (), (), (), schwartzUnitBump, schwartzUnitBump, schwartzUnitBump,
    schwartzUnitBump, ?_⟩
  simp only [smearedWightmanFunction, WightmanTheory.applyFieldOps, List.foldr_cons,
    List.foldr_nil, meanFieldWightmanTheory_fieldMap_apply, schwartzIntegral_unitBump,
    meanFieldWightmanTheory_vacuum, Complex.ofReal_one, one_mul]
  simp only [RCLike.inner_apply, map_one, mul_one]
  norm_num

/-- **Honest 1D Scope Boundary:** Although `meanFieldWightmanTheory` has `fieldMap ≠ 0`,
`smearedWightmanFunction ≠ 0`, and `isNonGaussian`, its 1-dimensional Hilbert space `H = ℂ`
means every vector `φ(f) Ω` is collinear with `Ω = 1`, so `WightmanTheory.isNontrivial` fails
(matching the session 193 note in `WightmanAxioms.lean`). -/
theorem not_isNontrivial_meanFieldWightmanTheory :
    ¬ meanFieldWightmanTheory.isNontrivial := by
  rintro ⟨α, f, hnot⟩
  apply hnot
  refine ⟨((schwartzIntegral f : ℝ) : ℂ), ?_⟩
  ext
  simp only [meanFieldWightmanTheory_fieldMap_apply, meanFieldWightmanTheory_vacuum,
    smul_eq_mul, mul_one]

/-- **Joint Inhabitation Theorem:** `WightmanTheory` together with
`TemperedWightmanEnhancement` is inhabited in pure kernel with zero custom axioms! -/
theorem temperedWightman_inhabited :
    ∃ (qft : WightmanTheory Unit ℂ), Nonempty (TemperedWightmanEnhancement qft) :=
  ⟨meanFieldWightmanTheory, ⟨meanFieldTemperedWightmanEnhancement⟩⟩

/-- **Non-Zero Field Joint Inhabitation Theorem:** There exists a pure-kernel
`WightmanTheory Unit ℂ` equipped with `TemperedWightmanEnhancement` whose `fieldMap` and
smeared 2-point Wightman function are both genuinely non-zero. -/
theorem temperedWightman_nonzero_inhabited :
    ∃ (qft : WightmanTheory Unit ℂ) (_enh : TemperedWightmanEnhancement qft),
      (∃ f : SchwartzSpace4, qft.fieldMap () f ≠ 0) ∧
        (∃ f g : SchwartzSpace4, smearedWightmanFunction qft [((), f), ((), g)] ≠ 0) :=
  ⟨meanFieldWightmanTheory, meanFieldTemperedWightmanEnhancement,
    ⟨schwartzUnitBump, meanFieldWightmanTheory_fieldMap_ne_zero⟩,
    ⟨schwartzUnitBump, schwartzUnitBump, by
      rw [meanFieldWightmanTheory_twoPoint_unitBump]
      exact one_ne_zero⟩⟩

/-! ## 3C. `WightmanTheory` Alone Does Not Make `fieldMap` Additive in the Test Function -/

/-- **Weak-W4 witness:** a `WightmanTheory Unit ℂ` whose smeared field is the c-number
`(∫ f)² • id`. Every field of `WightmanTheory` holds (covariance by
`schwartzIntegral_poincareActTestFn`, locality because scalars commute), yet the field is
neither additive nor homogeneous in `f`. It exists to pin in the kernel that the W4 linearity
and temperedness clauses are not fields of `WightmanTheory`; they are supplied by
`TemperedWightmanEnhancement`, which this model does not admit. -/
def squaredMeanFieldWightmanTheory : WightmanTheory Unit ℂ :=
  { vacuumWightmanTheory with
    fieldMap := fun _ f => ((schwartzIntegral f ^ 2 : ℝ) : ℂ) • LinearMap.id
    covariance := fun g _ f x => by
      simp only [vacuumWightmanTheory, Finset.univ_unique, Finset.sum_singleton, one_smul,
        schwartzIntegral_poincareActTestFn]
      rfl
    locality := fun _ _ f g _ ψ => by
      ext
      simp only [LinearMap.smul_apply, LinearMap.id_apply, Submodule.coe_smul, smul_eq_mul]
      exact mul_left_comm ((schwartzIntegral f ^ 2 : ℝ) : ℂ) ((schwartzIntegral g ^ 2 : ℝ) : ℂ)
        (ψ : ℂ) }

@[simp]
theorem squaredMeanFieldWightmanTheory_fieldMap_apply (α : Unit) (f : SchwartzSpace4)
    (ψ : squaredMeanFieldWightmanTheory.commonDomain) :
    (squaredMeanFieldWightmanTheory.fieldMap α f ψ : ℂ) =
      ((schwartzIntegral f ^ 2 : ℝ) : ℂ) * (ψ : ℂ) := rfl

/-- **`WightmanTheory.fieldMap` need not be additive in the test function.** At
`f = g = schwartzUnitBump` the squared mean field gives `(1 + 1)² = 4` on the left and
`1² + 1² = 2` on the right. Consequently a statement of the form "there exists a
`WightmanTheory` with property P" does not by itself assert Streater–Wightman's W4
(operator-valued tempered distributions); pair the theory with a
`TemperedWightmanEnhancement` for that. -/
theorem squaredMeanFieldWightmanTheory_fieldMap_not_additive :
    squaredMeanFieldWightmanTheory.fieldMap () (schwartzUnitBump + schwartzUnitBump) ≠
      squaredMeanFieldWightmanTheory.fieldMap () schwartzUnitBump +
        squaredMeanFieldWightmanTheory.fieldMap () schwartzUnitBump := by
  intro h
  have h1 := congrArg
    (fun T : squaredMeanFieldWightmanTheory.commonDomain →ₗ[ℂ]
        squaredMeanFieldWightmanTheory.commonDomain =>
      ((T ⟨1, Submodule.mem_top⟩ : squaredMeanFieldWightmanTheory.commonDomain) : ℂ)) h
  simp only [LinearMap.add_apply, Submodule.coe_add,
    squaredMeanFieldWightmanTheory_fieldMap_apply, map_add, schwartzIntegral_unitBump] at h1
  norm_num at h1

/-- Existential form of `squaredMeanFieldWightmanTheory_fieldMap_not_additive`. -/
theorem wightmanTheory_fieldMap_not_additive_in_test :
    ∃ (qft : WightmanTheory Unit ℂ) (f g : SchwartzSpace4),
      qft.fieldMap () (f + g) ≠ qft.fieldMap () f + qft.fieldMap () g :=
  ⟨squaredMeanFieldWightmanTheory, schwartzUnitBump, schwartzUnitBump,
    squaredMeanFieldWightmanTheory_fieldMap_not_additive⟩

/-- No `TemperedWightmanEnhancement` exists on `squaredMeanFieldWightmanTheory`: an enhancement
forces additivity in the test function (`TemperedWightmanEnhancement.fieldMap_test_add`). -/
theorem squaredMeanFieldWightmanTheory_not_tempered :
    IsEmpty (TemperedWightmanEnhancement squaredMeanFieldWightmanTheory) :=
  ⟨fun enh => squaredMeanFieldWightmanTheory_fieldMap_not_additive
    (enh.fieldMap_test_add () schwartzUnitBump schwartzUnitBump)⟩

/-! ## 4. Inline `#check` and Concrete `example` Instantiations -/

#check @TemperedWightmanEnhancement
#check @TemperedWightmanEnhancement.fieldMapVectorCLM
#check @TemperedWightmanEnhancement.fieldMap_vector_continuous
#check @TemperedWightmanEnhancement.smeared_twoPoint_continuous
#check @TemperedWightmanEnhancement.smeared_twoPoint_continuous_right
#check @TemperedWightmanEnhancement.smeared_twoPoint_seminorm_bound
#check @TemperedWightmanEnhancement.fieldMap_add
#check @TemperedWightmanEnhancement.fieldMap_smul
#check @TemperedWightmanEnhancement.fieldMap_zero_right
#check @TemperedWightmanEnhancement.fieldMap_test_add
#check @TemperedWightmanEnhancement.fieldMap_test_smul
#check @TemperedWightmanEnhancement.spinRep_inv_mul_cancel
#check @vacuumWightmanTheory
#check @vacuumTemperedWightmanEnhancement
#check @schwartzIntegral_poincareActTestFn
#check @meanFieldWightmanTheory
#check @meanFieldTemperedWightmanEnhancement
#check @meanFieldWightmanTheory_fieldMap_ne_zero
#check @meanFieldWightmanTheory_twoPoint_unitBump
#check @meanFieldWightmanTheory_isNonGaussian
#check @not_isNontrivial_meanFieldWightmanTheory
#check @temperedWightman_inhabited
#check @temperedWightman_nonzero_inhabited

example (A : SL2C) :
    (∑ β : Unit, meanFieldWightmanTheory.spinRep A⁻¹ () β *
      meanFieldWightmanTheory.spinRep A β ()) = 1 := by
  have h := meanFieldTemperedWightmanEnhancement.spinRep_inv_mul_cancel A () ()
  simpa only [↓reduceIte] using h

example (g : SchwartzSpace4) :
    Continuous (fun f : SchwartzSpace4 =>
      smearedWightmanFunction meanFieldWightmanTheory [((), f), ((), g)]) :=
  meanFieldTemperedWightmanEnhancement.smeared_twoPoint_continuous () () g

example :
    smearedWightmanFunction meanFieldWightmanTheory
      [((), schwartzUnitBump), ((), schwartzUnitBump)] ≠ 0 := by
  rw [meanFieldWightmanTheory_twoPoint_unitBump]
  exact one_ne_zero

/-! ## 5. Pure-Kernel and Sorry-Free Verification Guards -/

assert_no_sorry TemperedWightmanEnhancement
assert_no_sorry TemperedWightmanEnhancement.fieldMap_add
assert_no_sorry TemperedWightmanEnhancement.fieldMap_smul
assert_no_sorry TemperedWightmanEnhancement.fieldMap_zero_right
assert_no_sorry TemperedWightmanEnhancement.fieldMap_test_add
assert_no_sorry TemperedWightmanEnhancement.fieldMap_test_smul
assert_no_sorry TemperedWightmanEnhancement.fieldMap_zero_test
assert_no_sorry TemperedWightmanEnhancement.fieldMapVectorCLM
assert_no_sorry TemperedWightmanEnhancement.fieldMap_vector_continuous
assert_no_sorry TemperedWightmanEnhancement.smeared_twoPoint_continuous
assert_no_sorry TemperedWightmanEnhancement.smeared_twoPoint_continuous_right
assert_no_sorry TemperedWightmanEnhancement.smeared_twoPoint_seminorm_bound
assert_no_sorry TemperedWightmanEnhancement.spinRep_inv_mul_cancel
assert_no_sorry TemperedWightmanEnhancement.spinRep_mul_inv_cancel
assert_no_sorry vacuumWightmanTheory
assert_no_sorry vacuumTemperedWightmanEnhancement
assert_no_sorry schwartzIntegral_poincareActTestFn
assert_no_sorry meanFieldWightmanTheory
assert_no_sorry meanFieldTemperedWightmanEnhancement
assert_no_sorry meanFieldWightmanTheory_fieldMap_ne_zero
assert_no_sorry meanFieldWightmanTheory_twoPoint_unitBump
assert_no_sorry meanFieldTemperedWightmanEnhancement_matrixElement_ne_zero
assert_no_sorry meanFieldWightmanTheory_isNonGaussian
assert_no_sorry not_isNontrivial_meanFieldWightmanTheory
assert_no_sorry temperedWightman_inhabited
assert_no_sorry temperedWightman_nonzero_inhabited
assert_no_sorry squaredMeanFieldWightmanTheory
assert_no_sorry squaredMeanFieldWightmanTheory_fieldMap_not_additive
assert_no_sorry wightmanTheory_fieldMap_not_additive_in_test
assert_no_sorry squaredMeanFieldWightmanTheory_not_tempered

assert_pure_kernel TemperedWightmanEnhancement
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_add
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_smul
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_zero_right
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_test_add
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_test_smul
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_zero_test
assert_pure_kernel TemperedWightmanEnhancement.fieldMapVectorCLM
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_vector_continuous
assert_pure_kernel TemperedWightmanEnhancement.smeared_twoPoint_continuous
assert_pure_kernel TemperedWightmanEnhancement.smeared_twoPoint_continuous_right
assert_pure_kernel TemperedWightmanEnhancement.smeared_twoPoint_seminorm_bound
assert_pure_kernel TemperedWightmanEnhancement.spinRep_inv_mul_cancel
assert_pure_kernel TemperedWightmanEnhancement.spinRep_mul_inv_cancel
assert_pure_kernel vacuumWightmanTheory
assert_pure_kernel vacuumTemperedWightmanEnhancement
assert_pure_kernel schwartzIntegral_poincareActTestFn
assert_pure_kernel meanFieldWightmanTheory
assert_pure_kernel meanFieldTemperedWightmanEnhancement
assert_pure_kernel meanFieldWightmanTheory_fieldMap_ne_zero
assert_pure_kernel meanFieldWightmanTheory_twoPoint_unitBump
assert_pure_kernel meanFieldTemperedWightmanEnhancement_matrixElement_ne_zero
assert_pure_kernel meanFieldWightmanTheory_isNonGaussian
assert_pure_kernel not_isNontrivial_meanFieldWightmanTheory
assert_pure_kernel temperedWightman_inhabited
assert_pure_kernel temperedWightman_nonzero_inhabited
assert_pure_kernel squaredMeanFieldWightmanTheory
assert_pure_kernel squaredMeanFieldWightmanTheory_fieldMap_not_additive
assert_pure_kernel wightmanTheory_fieldMap_not_additive_in_test
assert_pure_kernel squaredMeanFieldWightmanTheory_not_tempered

end PhysProof.Physics.QFT.Axioms
