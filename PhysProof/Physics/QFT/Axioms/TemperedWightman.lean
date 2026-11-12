/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Analysis.LocallyConvex.WithSeminorms
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Util.AssertPureKernel

/-!
# Schwartz-Continuous and Domain-Linear Wightman Field Specification

`WightmanAxioms.lean` packages `WightmanTheory FieldIndex H` with
`fieldMap : FieldIndex → SchwartzSpace4 → (commonDomain →ₗ[ℂ] commonDomain)` and
`spinRep : SL2C → FieldIndex → FieldIndex → ℂ`, leaving four standard Streater-Wightman
regularity and algebraic clauses implicit in docstrings:

1. **Tempered Schwartz continuity of matrix elements (`W4` distributional continuity):**
   For every field component `α` and domain vectors `ψ, φ ∈ commonDomain`, the smeared
   matrix element `f ↦ ⟨ψ, φ_α(f) φ⟩` is a continuous linear functional on `SchwartzSpace4`
   (`SchwartzSpace4 →L[ℝ] ℂ`, i.e., `TemperedDistributionC 4`; `SchwartzSpace4` in
   `WightmanAxioms.lean` is real-valued `SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ`).
2. **Test-function and domain linearity (`fieldMap_test_add`, `fieldMap_test_smul`,
   `fieldMap_add`, `fieldMap_smul`):**
   We prove that `matrixElementCLM` together with density of `commonDomain` (`W5`)
   automatically forces linearity of `f ↦ fieldMap α f` in the test function `f`, alongside
   explicit `ℂ`-linearity on `commonDomain`.
3. **Hermiticity / star-adjoint relation on real Schwartz test functions:**
   Involutive charge-conjugation / adjoint index `starIndex : FI → FI` satisfying
   `⟨φ_α(f) ψ, χ⟩ = ⟨ψ, φ_{starIndex α}(f) χ⟩` for real-valued `f ∈ SchwartzSpace4` and
   `ψ, χ ∈ commonDomain` (with `starIndex = id` for neutral bosonic fields).
4. **Finite-dimensional Lorentz spin representation homomorphism laws (`W6`):**
   `spinRep_one` (`S(1)_{α,β} = δ_{α,β}`) and `spinRep_mul`
   (`S(A * B)_{α,γ} = ∑_β S(A)_{α,β} S(B)_{β,γ}`).

From `TemperedWightmanEnhancement`, we prove in pure kernel:
- `smeared_twoPoint_continuous` and `smeared_twoPoint_continuous_right` (separate Schwartz
  continuity of `W₂(α, f; β, g)` in both test-function slots, the second slot using
  Hermiticity!),
- `smeared_twoPoint_seminorm_bound` (finite Schwartz seminorm majorization of `W₂`),
- `fieldMap_zero_right` and `fieldMap_zero_test`,
- `spinRep_inv_mul_cancel` and `spinRep_mul_inv_cancel`,
- and construct a concrete pure-kernel inhabited model (`vacuumWightmanTheory` +
  `vacuumTemperedWightmanEnhancement`) certifying joint non-vacuity of all Wightman and
  temperedness axioms!
-/

set_option autoImplicit false

/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* The only inhabitant built here, `vacuumTemperedWightmanEnhancement`, lives on a
  `WightmanTheory Unit ℂ` (a one-dimensional Hilbert space). It shows the added clauses
  are jointly consistent; it is not evidence that a non-trivial tempered theory exists.
-/

noncomputable section

namespace PhysProof.Physics.QFT.Axioms

open MeasureTheory PhysProof
open scoped BigOperators NNReal

/-! ## 1. `TemperedWightmanEnhancement` Structure -/

/-- Tempered-distribution, Hermiticity, and Lorentz-spin homomorphism enhancement over
`WightmanTheory FI H`. -/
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
  /-- Explicit domain addition law on `qft.commonDomain`. -/
  fieldMap_add :
    ∀ (α : FI) (f : SchwartzSpace4) (ψ φ : qft.commonDomain),
      qft.fieldMap α f (ψ + φ) = qft.fieldMap α f ψ + qft.fieldMap α f φ
  /-- Explicit domain `ℂ`-scalar-multiplication law on `qft.commonDomain`. -/
  fieldMap_smul :
    ∀ (α : FI) (f : SchwartzSpace4) (c : ℂ) (ψ : qft.commonDomain),
      qft.fieldMap α f (c • ψ) = c • qft.fieldMap α f ψ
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

/-- Smeared field operators map the zero domain vector `0 ∈ commonDomain` to `0`. -/
theorem TemperedWightmanEnhancement.fieldMap_zero_right
    (enh : TemperedWightmanEnhancement qft) (α : FI) (f : SchwartzSpace4) :
    qft.fieldMap α f 0 = 0 := by
  have h := enh.fieldMap_smul α f 0 0
  rwa [zero_smul, zero_smul] at h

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
  fieldMap_add _ _ _ _ := by simp
  fieldMap_smul _ _ _ _ := by simp
  starIndex := id
  starIndex_involutive _ := rfl
  fieldMap_hermitian _ _ _ _ := by simp
  spinRep_one α β := by
    cases α; cases β
    simp
  spinRep_mul _ _ _ _ := by simp

/-- **Joint Inhabitation Theorem:** `WightmanTheory` together with
`TemperedWightmanEnhancement` is inhabited in pure kernel with zero custom axioms! -/
theorem temperedWightman_inhabited :
    ∃ (qft : WightmanTheory Unit ℂ), Nonempty (TemperedWightmanEnhancement qft) :=
  ⟨vacuumWightmanTheory, ⟨vacuumTemperedWightmanEnhancement⟩⟩

/-! ## 4. Inline `#check` and Concrete `example` Instantiations -/

#check @TemperedWightmanEnhancement
#check @TemperedWightmanEnhancement.smeared_twoPoint_continuous
#check @TemperedWightmanEnhancement.smeared_twoPoint_continuous_right
#check @TemperedWightmanEnhancement.smeared_twoPoint_seminorm_bound
#check @TemperedWightmanEnhancement.fieldMap_zero_right
#check @TemperedWightmanEnhancement.fieldMap_test_add
#check @TemperedWightmanEnhancement.fieldMap_test_smul
#check @TemperedWightmanEnhancement.spinRep_inv_mul_cancel
#check @vacuumWightmanTheory
#check @vacuumTemperedWightmanEnhancement
#check @temperedWightman_inhabited

example (A : SL2C) :
    (∑ β : Unit, vacuumWightmanTheory.spinRep A⁻¹ () β *
      vacuumWightmanTheory.spinRep A β ()) = 1 := by
  have h := vacuumTemperedWightmanEnhancement.spinRep_inv_mul_cancel A () ()
  simpa only [↓reduceIte] using h

example (g : SchwartzSpace4) :
    Continuous (fun f : SchwartzSpace4 =>
      smearedWightmanFunction vacuumWightmanTheory [((), f), ((), g)]) :=
  vacuumTemperedWightmanEnhancement.smeared_twoPoint_continuous () () g

/-! ## 5. Pure-Kernel and Sorry-Free Verification Guards -/

assert_no_sorry TemperedWightmanEnhancement
assert_no_sorry TemperedWightmanEnhancement.fieldMap_zero_right
assert_no_sorry TemperedWightmanEnhancement.fieldMap_test_add
assert_no_sorry TemperedWightmanEnhancement.fieldMap_test_smul
assert_no_sorry TemperedWightmanEnhancement.fieldMap_zero_test
assert_no_sorry TemperedWightmanEnhancement.smeared_twoPoint_continuous
assert_no_sorry TemperedWightmanEnhancement.smeared_twoPoint_continuous_right
assert_no_sorry TemperedWightmanEnhancement.smeared_twoPoint_seminorm_bound
assert_no_sorry TemperedWightmanEnhancement.spinRep_inv_mul_cancel
assert_no_sorry TemperedWightmanEnhancement.spinRep_mul_inv_cancel
assert_no_sorry vacuumWightmanTheory
assert_no_sorry vacuumTemperedWightmanEnhancement
assert_no_sorry temperedWightman_inhabited

assert_pure_kernel TemperedWightmanEnhancement
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_zero_right
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_test_add
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_test_smul
assert_pure_kernel TemperedWightmanEnhancement.fieldMap_zero_test
assert_pure_kernel TemperedWightmanEnhancement.smeared_twoPoint_continuous
assert_pure_kernel TemperedWightmanEnhancement.smeared_twoPoint_continuous_right
assert_pure_kernel TemperedWightmanEnhancement.smeared_twoPoint_seminorm_bound
assert_pure_kernel TemperedWightmanEnhancement.spinRep_inv_mul_cancel
assert_pure_kernel TemperedWightmanEnhancement.spinRep_mul_inv_cancel
assert_pure_kernel vacuumWightmanTheory
assert_pure_kernel vacuumTemperedWightmanEnhancement
assert_pure_kernel temperedWightman_inhabited

end PhysProof.Physics.QFT.Axioms
