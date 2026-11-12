/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Algebra.Star.Subalgebra
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.SpectralTheory.BorelPVM4FunctionalCalculus
import PhysProof.Physics.QFT.Axioms.HaagKastler
import PhysProof.Util.AssertPureKernel

/-!
# Multiplicative StarSubalgebra Haag-Kastler Net and Joint Mass Gap

This module provides a Hilbert-space operator-algebraic Haag-Kastler net specification
(`BoundedHKNet`) repairing three structural weaknesses identified in legacy algebraic QFT
interfaces:

1. **Genuine multiplicative `*-subalgebra` local algebras (`StarSubalgebra ℂ (H →L[ℂ] H)`):**
   Every bounded causal diamond `O : CausalDiamond` is assigned a unital `*-subalgebra` of
   bounded Hilbert-space operators `H →L[ℂ] H`, closed under operator composition `A * B`,
   identity `1 = ContinuousLinearMap.id ℂ H`, and Hilbert-space adjoint
   `star A = ContinuousLinearMap.adjoint A`.
2. **Non-redundant Poincaré covariance and 4D SNAG joint spectral condition:**
   Spacetime translations `translationRep : MinkowskiSpace → (H →L[ℂ] H)` are tied directly
   to a joint 4-momentum Borel projection-valued measure `jointMomentumPVM : BorelPVM4 H`
   via the 4D Stone-Naimark-Ambrose-Godement (SNAG) spectral integral
   `U(a) = ∫_{ℝ⁴} exp(i p · a) dE(p)`, whose support lies in `forwardLightCone` (replacing
   duplicate vacuum-invariance placeholders).
3. **Joint energy-momentum mass-gap predicate (`BoundedHKNet.hasJointMassGap`):**
   Tests the joint 4-momentum Borel spectral measure on the relativistic mass hyperboloid
   interior `{p ∈ V⁺ | -η(p, p) ≥ Δ²}` together with vacuum ray uniqueness at `p = 0` and
   non-vanishing massive spectral projection, excluding vacuum-only 1D models while admitting
   a pure-kernel 2-state gapped qubit positive control (`gappedQubitBoundedHKNet`).
-/

set_option autoImplicit false

/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* `BoundedHKNet` ties only the translations to `jointMomentumPVM`. It has no unitary
  Lorentz implementation and no Lorentz invariance of the spectrum.
* Its gapped positive control, `gappedQubitBoundedHKNet`, assigns the same commutative
  algebra (`qubitDiagonalStarSubalgebra`) to every region and uses the identity
  Poincaré action (`StarAlgHom.id`); its momentum spectrum is the two points `0` and
  `(Δ, 0, 0, 0)`, which is not a Lorentz-invariant set.
  Read "non-redundant Poincaré covariance" and "relativistic joint mass gap" with that limit.
-/

noncomputable section

namespace PhysProof.Physics.QFT.Axioms

open MeasureTheory Set PhysProof Function
open scoped BigOperators

/-- Local helper avoiding deprecated `ContinuousLinearMap.mul_apply`. -/
private theorem clm_mul_apply {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E]
    (A B : E →L[ℂ] E) (x : E) : (A * B) x = A (B x) := rfl

/-! ## 1. Bounded Causal Diamonds and Spacelike Separation -/

/-- The identity element of `PoincareCover` acts as the identity on spacetime regions. -/
theorem poincareActOnRegion_one (S : Set MinkowskiSpace) :
    poincareActOnRegion (1 : PoincareCover) S = S := by
  change (fun x : MinkowskiSpace =>
      lorentzAction (sl2c_to_lorentz (1 : SL2C)) x + (0 : MinkowskiSpace)) '' S = S
  have hid : (fun x : MinkowskiSpace =>
      lorentzAction (sl2c_to_lorentz (1 : SL2C)) x + (0 : MinkowskiSpace)) = id := by
    funext x
    rw [map_one, add_zero]
    exact Matrix.one_mulVec x
  rw [hid, Set.image_id]

/-- `poincareActOnRegion` respects multiplication in `PoincareCover`. -/
theorem poincareActOnRegion_mul (g₁ g₂ : PoincareCover) (S : Set MinkowskiSpace) :
    poincareActOnRegion (g₁ * g₂) S =
      poincareActOnRegion g₁ (poincareActOnRegion g₂ S) := by
  rcases g₁ with ⟨a₁, A₁⟩
  rcases g₂ with ⟨a₂, A₂⟩
  change (fun x : MinkowskiSpace =>
      lorentzAction (sl2c_to_lorentz (A₁ * A₂)) x +
        (a₁ + lorentzAction (sl2c_to_lorentz A₁) a₂)) '' S =
    (fun y : MinkowskiSpace => lorentzAction (sl2c_to_lorentz A₁) y + a₁) ''
      ((fun x : MinkowskiSpace => lorentzAction (sl2c_to_lorentz A₂) x + a₂) '' S)
  rw [← Set.image_comp]
  congr 1
  funext x
  simp only [Function.comp_apply, map_mul, lorentzAction, RestrictedLorentzGroup.mul_val,
    Matrix.mulVec_add, ← Matrix.mulVec_mulVec]
  abel

/-- A bounded causal diamond in 4D Minkowski spacetime: a nonempty subset realized as the
Poincaré image `poincareActOnRegion g (DoubleCone x y)` of a nonempty double cone. -/
@[ext]
structure CausalDiamond where
  /-- Underlying subset of Minkowski spacetime `ℝ⁴`. -/
  region : Set MinkowskiSpace
  /-- Every causal diamond is nonempty. -/
  nonempty : region.Nonempty
  /-- Realization as a Poincaré-transformed double cone. -/
  is_poincare_doubleCone :
    ∃ (g : PoincareCover) (x y : MinkowskiSpace),
      region = poincareActOnRegion g (DoubleCone x y)

instance : HasSubset CausalDiamond where
  Subset O₁ O₂ := O₁.region ⊆ O₂.region

@[simp]
theorem CausalDiamond.subset_def (O₁ O₂ : CausalDiamond) :
    (O₁ ⊆ O₂) ↔ O₁.region ⊆ O₂.region := Iff.rfl

/-- Construct a `CausalDiamond` directly from a nonempty `DoubleCone x y`. -/
def CausalDiamond.ofDoubleCone (x y : MinkowskiSpace)
    (h : (DoubleCone x y).Nonempty) : CausalDiamond where
  region := DoubleCone x y
  nonempty := h
  is_poincare_doubleCone := ⟨1, x, y, (poincareActOnRegion_one (DoubleCone x y)).symm⟩

@[simp]
theorem CausalDiamond.ofDoubleCone_region (x y : MinkowskiSpace)
    (h : (DoubleCone x y).Nonempty) :
    (CausalDiamond.ofDoubleCone x y h).region = DoubleCone x y := rfl

/-- Covariant action of `PoincareCover` on `CausalDiamond`. -/
def CausalDiamond.poincareAct (g : PoincareCover) (O : CausalDiamond) : CausalDiamond where
  region := poincareActOnRegion g O.region
  nonempty := O.nonempty.image _
  is_poincare_doubleCone := by
    obtain ⟨h, x, y, hreg⟩ := O.is_poincare_doubleCone
    rw [hreg]
    exact ⟨g * h, x, y, (poincareActOnRegion_mul g h (DoubleCone x y)).symm⟩

@[simp]
theorem CausalDiamond.poincareAct_one (O : CausalDiamond) :
    O.poincareAct 1 = O := by
  ext z
  simp [CausalDiamond.poincareAct, poincareActOnRegion_one]

theorem CausalDiamond.poincareAct_mul (g₁ g₂ : PoincareCover) (O : CausalDiamond) :
    O.poincareAct (g₁ * g₂) = (O.poincareAct g₂).poincareAct g₁ := by
  ext z
  simp [CausalDiamond.poincareAct, poincareActOnRegion_mul]

/-- Pure spacetime translation of a causal diamond by `a ∈ MinkowskiSpace`. -/
def CausalDiamond.translate (a : MinkowskiSpace) (O : CausalDiamond) : CausalDiamond :=
  O.poincareAct (a, 1)

/-- Two causal diamonds are spacelike separated when every point of `O₂` lies in the
causal complement `O₁'` (`lorentzInner (y - x) (y - x) > 0`). -/
def SpacelikeSeparated (O₁ O₂ : CausalDiamond) : Prop :=
  O₂.region ⊆ causalComplement O₁.region

/-- Spacelike separation of causal diamonds is symmetric. -/
theorem SpacelikeSeparated.symm {O₁ O₂ : CausalDiamond}
    (h : SpacelikeSeparated O₁ O₂) : SpacelikeSeparated O₂ O₁ := by
  intro x hx y hy
  have hyx : lorentzInner (y - x) (y - x) > 0 := h hy x hx
  rwa [lorentzInner_sub_self_comm x y]

/-- Spacelike separation is preserved upon shrinking either causal diamond. -/
theorem SpacelikeSeparated.mono {O₁' O₁ O₂' O₂ : CausalDiamond}
    (h₁ : O₁' ⊆ O₁) (h₂ : O₂' ⊆ O₂) (hsep : SpacelikeSeparated O₁ O₂) :
    SpacelikeSeparated O₁' O₂' :=
  Set.Subset.trans h₂ (Set.Subset.trans hsep (causalComplement_antitone h₁))

/-- Concrete right causal diamond centered at `(0, a + 4, 0, 0)`. -/
def rightCausalDiamond (a : ℝ) : CausalDiamond :=
  CausalDiamond.ofDoubleCone ![-1, a + 4, 0, 0] ![1, a + 4, 0, 0]
    (rightDoubleCone_nonempty a)

/-- Concrete left causal diamond centered at `(0, -(a + 4), 0, 0)`. -/
def leftCausalDiamond (a : ℝ) : CausalDiamond :=
  CausalDiamond.ofDoubleCone ![-1, -(a + 4), 0, 0] ![1, -(a + 4), 0, 0]
    (leftDoubleCone_nonempty a)

/-- For `a > 0`, `leftCausalDiamond a` and `rightCausalDiamond a` are genuinely
spacelike separated. -/
theorem spacelikeSeparated_right_left {a : ℝ} (ha : 0 < a) :
    SpacelikeSeparated (rightCausalDiamond a) (leftCausalDiamond a) :=
  (rightDoubleCone_leftDoubleCone_causalCompletion_separated ha).2.2.1

/-! ## 2. Joint 4-Momentum SNAG Symbol and Relativistic Mass Hyperboloid -/

/-- The 4D SNAG Fourier phase `p ↦ exp(i ∑_μ p_μ a_μ)` for a spacetime translation `a`. -/
def snagPhase (a : MinkowskiSpace) (p : Fin 4 → ℝ) : ℂ :=
  Complex.exp (Complex.I * ((∑ μ : Fin 4, p μ * a μ : ℝ) : ℂ))

theorem snagPhase_measurable (a : MinkowskiSpace) : Measurable (snagPhase a) := by
  unfold snagPhase
  fun_prop

theorem snagPhase_norm_le_one (a : MinkowskiSpace) (p : Fin 4 → ℝ) :
    ‖snagPhase a p‖ ≤ 1 := by
  unfold snagPhase
  rw [mul_comm Complex.I _, Complex.norm_exp_ofReal_mul_I]

@[simp]
theorem snagPhase_zero_left (p : Fin 4 → ℝ) : snagPhase 0 p = 1 := by
  simp [snagPhase]

@[simp]
theorem snagPhase_zero_right (a : MinkowskiSpace) : snagPhase a 0 = 1 := by
  simp [snagPhase]

theorem snagPhase_add (a b : MinkowskiSpace) (p : Fin 4 → ℝ) :
    snagPhase (a + b) p = snagPhase a p * snagPhase b p := by
  unfold snagPhase
  rw [← Complex.exp_add]
  congr 1
  simp only [Pi.add_apply, mul_add, Finset.sum_add_distrib, Complex.ofReal_add]

/-- Continuity of the Lorentz self-inner-product `p ↦ lorentzInner p p` on `Fin 4 → ℝ`. -/
theorem continuous_lorentzInner_self :
    Continuous (fun p : Fin 4 → ℝ => lorentzInner p p) := by
  have heq : (fun p : Fin 4 → ℝ => lorentzInner p p) =
      fun p => -(p 0) ^ 2 + (p 1) ^ 2 + (p 2) ^ 2 + (p 3) ^ 2 := by
    funext p
    exact lorentzInner_self_eq p
  rw [heq]
  fun_prop

/-- `forwardLightCone` is Borel measurable in `Fin 4 → ℝ`. -/
theorem measurableSet_forwardLightCone : MeasurableSet forwardLightCone := by
  change MeasurableSet ({p : Fin 4 → ℝ | 0 ≤ p 0} ∩ {p : Fin 4 → ℝ | lorentzInner p p ≤ 0})
  exact (isClosed_le continuous_const (continuous_apply 0)).measurableSet.inter
    (isClosed_le continuous_lorentzInner_self continuous_const).measurableSet

/-- The interior and boundary of the forward relativistic mass hyperboloid of mass `Δ`:
`H_Δ⁺ = { p ∈ V⁺ | Δ² ≤ -η(p, p) = p₀² - |p⃗|² }`. -/
def massHyperboloidInterior (Δ : ℝ) : Set (Fin 4 → ℝ) :=
  { p | p ∈ forwardLightCone ∧ Δ ^ 2 ≤ -lorentzInner p p }

/-- `massHyperboloidInterior Δ` is Borel measurable in `Fin 4 → ℝ`. -/
theorem measurableSet_massHyperboloidInterior (Δ : ℝ) :
    MeasurableSet (massHyperboloidInterior Δ) :=
  measurableSet_forwardLightCone.inter
    (isClosed_le continuous_const continuous_lorentzInner_self.neg).measurableSet

/-- Every point in `massHyperboloidInterior Δ` with `Δ > 0` is strictly nonzero. -/
theorem zero_notMem_massHyperboloidInterior {Δ : ℝ} (hΔ : 0 < Δ) :
    (0 : Fin 4 → ℝ) ∉ massHyperboloidInterior Δ := by
  rintro ⟨_, hmass⟩
  have hz : lorentzInner (0 : Fin 4 → ℝ) 0 = 0 := by
    rw [lorentzInner_self_eq]
    norm_num
  rw [hz, neg_zero] at hmass
  nlinarith

/-! ## 3. Multiplicative StarSubalgebra Haag-Kastler Net (`BoundedHKNet`) -/

/-- A concrete Hilbert-space Haag-Kastler local observable net with genuine operator
multiplication (`StarSubalgebra ℂ (H →L[ℂ] H)`), Einstein causality, Poincaré covariance,
normalized vacuum vector `Ω`, and 4D SNAG joint energy-momentum spectral measure. -/
structure BoundedHKNet (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- Assignment of a unital `*-subalgebra` of bounded operators `H →L[ℂ] H` to each
  bounded causal diamond `O`. Multiplication is operator composition `A * B` and `star`
  is `ContinuousLinearMap.adjoint`. -/
  localAlg : CausalDiamond → StarSubalgebra ℂ (H →L[ℂ] H)
  /-- **HK1 (Isotony):** Larger causal diamonds carry larger `*-subalgebras`. -/
  isotony : ∀ {O₁ O₂ : CausalDiamond}, O₁ ⊆ O₂ → localAlg O₁ ≤ localAlg O₂
  /-- **HK2 (Einstein Causality):** Observables localized in spacelike-separated causal
  diamonds commute under operator multiplication (`A * B = B * A`). -/
  einstein_causality :
    ∀ {O₁ O₂ : CausalDiamond}, SpacelikeSeparated O₁ O₂ →
      ∀ A ∈ localAlg O₁, ∀ B ∈ localAlg O₂, Commute A B
  /-- **HK3a (Poincaré `*-automorphism` action):** Group action of `PoincareCover` by
  unital `*-homomorphisms` of `H →L[ℂ] H` mapping `localAlg O` into `localAlg (g · O)`. -/
  poincareAction : PoincareCover → ((H →L[ℂ] H) →⋆ₐ[ℂ] (H →L[ℂ] H))
  poincareAction_one : poincareAction 1 = StarAlgHom.id ℂ (H →L[ℂ] H)
  poincareAction_mul :
    ∀ g₁ g₂ : PoincareCover,
      poincareAction (g₁ * g₂) = (poincareAction g₁).comp (poincareAction g₂)
  poincare_covariant :
    ∀ (g : PoincareCover) (O : CausalDiamond) (A : H →L[ℂ] H),
      A ∈ localAlg O → poincareAction g A ∈ localAlg (O.poincareAct g)
  /-- **HK3b (Unitary spacetime translation group):** Unitary operators `U(a)` (`a ∈ ℝ⁴`)
  implementing spacetime translations on local observables. -/
  translationRep : MinkowskiSpace → (H →L[ℂ] H)
  translation_implements_local :
    ∀ (a : MinkowskiSpace) (O : CausalDiamond) (A : H →L[ℂ] H),
      A ∈ localAlg O →
      poincareAction (a, 1) A =
        translationRep a * A * ContinuousLinearMap.adjoint (translationRep a)
  /-- **HK4 (Normalized vacuum vector):** Unit vector `Ω ∈ H` (`‖Ω‖ = 1`) invariant under
  spacetime translations and inducing a Poincaré-invariant state on all local algebras. -/
  Ω : H
  Ω_norm : ‖Ω‖ = 1
  translation_Ω : ∀ a : MinkowskiSpace, translationRep a Ω = Ω
  poincare_vacuum_invariant :
    ∀ (g : PoincareCover) (O : CausalDiamond) (A : H →L[ℂ] H),
      A ∈ localAlg O →
      @inner ℂ H _ Ω (poincareAction g A Ω) = @inner ℂ H _ Ω (A Ω)
  /-- **HK5 (Joint energy-momentum Borel PVM and SNAG tie):** Joint 4-momentum spectral
  measure `E` on `ℝ⁴` generating `translationRep a = ∫ exp(i p · a) dE(p)` and supported
  in the closed forward light cone `V⁺`, with `Ω` at zero 4-momentum. -/
  jointMomentumPVM : BorelPVM4 H
  translation_eq_snag :
    ∀ a : MinkowskiSpace,
      translationRep a = BorelPVM4.boundedOp jointMomentumPVM
        (snagPhase a) (snagPhase_measurable a) (snagPhase_norm_le_one a)
  jointSpectralCondition :
    ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S),
      S ⊆ forwardLightConeᶜ →
      jointMomentumPVM.proj S hS = OrthogonalProjection.zero
  vacuum_zero_momentum :
    (jointMomentumPVM.proj ({0} : Set (Fin 4 → ℝ))
      (measurableSet_singleton 0)).toClm Ω = Ω

section Consequences

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Verify that the `Star` operation inherited by every `localAlg O` is literally the
Hilbert-space operator adjoint `ContinuousLinearMap.adjoint`. -/
theorem star_eq_adjoint_on_clm (A : H →L[ℂ] H) :
    star A = ContinuousLinearMap.adjoint A :=
  ContinuousLinearMap.star_eq_adjoint A

/-- Every local algebra contains the identity operator `1 = ContinuousLinearMap.id ℂ H`. -/
theorem BoundedHKNet.localAlg_one_mem (net : BoundedHKNet H) (O : CausalDiamond) :
    (1 : H →L[ℂ] H) ∈ net.localAlg O :=
  (net.localAlg O).one_mem

/-- Every local algebra is closed under genuine operator multiplication `A * B`. -/
theorem BoundedHKNet.localAlg_mul_mem (net : BoundedHKNet H) {O : CausalDiamond}
    {A B : H →L[ℂ] H} (hA : A ∈ net.localAlg O) (hB : B ∈ net.localAlg O) :
    A * B ∈ net.localAlg O :=
  (net.localAlg O).mul_mem hA hB

/-- Every local algebra is closed under Hilbert-space operator adjoint
`ContinuousLinearMap.adjoint`. -/
theorem BoundedHKNet.localAlg_star_mem (net : BoundedHKNet H) {O : CausalDiamond}
    {A : H →L[ℂ] H} (hA : A ∈ net.localAlg O) :
    ContinuousLinearMap.adjoint A ∈ net.localAlg O := by
  rw [← ContinuousLinearMap.star_eq_adjoint]
  exact star_mem hA

/-- **Einstein Causality Commutator Vanishing:** For spacelike-separated causal diamonds
`O₁, O₂`, the operator commutator `[A, B] = A * B - B * A` vanishes identically on `H`. -/
theorem BoundedHKNet.commutator_eq_zero_of_spacelike (net : BoundedHKNet H)
    {O₁ O₂ : CausalDiamond} (hsep : SpacelikeSeparated O₁ O₂)
    {A B : H →L[ℂ] H} (hA : A ∈ net.localAlg O₁) (hB : B ∈ net.localAlg O₂) :
    A * B - B * A = 0 :=
  sub_eq_zero.mpr (net.einstein_causality hsep A hA B hB)

/-- **Isotony + Locality Monotonicity:** Sub-diamonds `O₁' ⊆ O₁` and `O₂' ⊆ O₂` of
spacelike-separated diamonds have mutually commuting local observables. -/
theorem BoundedHKNet.isotony_commute_mono (net : BoundedHKNet H)
    {O₁' O₁ O₂' O₂ : CausalDiamond}
    (h₁ : O₁' ⊆ O₁) (h₂ : O₂' ⊆ O₂) (hsep : SpacelikeSeparated O₁ O₂)
    {A B : H →L[ℂ] H} (hA : A ∈ net.localAlg O₁') (hB : B ∈ net.localAlg O₂') :
    Commute A B :=
  net.einstein_causality hsep A (net.isotony h₁ hA) B (net.isotony h₂ hB)

/-- Spacetime translations automatically form a group representation (`U(0) = 1` and
`U(a + b) = U(a) * U(b)`) by the SNAG multiplicative functional calculus! -/
theorem BoundedHKNet.translationRep_zero (net : BoundedHKNet H) :
    net.translationRep 0 = 1 := by
  rw [net.translation_eq_snag 0]
  have hconst : snagPhase 0 = fun _ : Fin 4 → ℝ => (1 : ℂ) := by
    funext p
    exact snagPhase_zero_left p
  rw [BorelPVM4.boundedOp_congr net.jointMomentumPVM hconst
    (snagPhase_measurable 0) (snagPhase_norm_le_one 0)
    measurable_const (D := 1) (fun _ => by simp)]
  simpa using BorelPVM4.boundedOp_const net.jointMomentumPVM (1 : ℂ) (fun _ => le_rfl)

theorem BoundedHKNet.translationRep_add (net : BoundedHKNet H)
    (a b : MinkowskiSpace) :
    net.translationRep (a + b) = net.translationRep a * net.translationRep b := by
  rw [net.translation_eq_snag (a + b), net.translation_eq_snag a, net.translation_eq_snag b]
  change _ = (BorelPVM4.boundedOp net.jointMomentumPVM _ _ _).comp _
  rw [BorelPVM4.boundedOp_mul net.jointMomentumPVM
    (snagPhase a) (snagPhase b)
    (snagPhase_measurable a) (snagPhase_norm_le_one a)
    (snagPhase_measurable b) (snagPhase_norm_le_one b)
    ((snagPhase_measurable b).mul (snagPhase_measurable a))
    (fun q => by
      rw [norm_mul]
      calc ‖snagPhase b q‖ * ‖snagPhase a q‖
          ≤ 1 * 1 := mul_le_mul (snagPhase_norm_le_one b q) (snagPhase_norm_le_one a q)
              (norm_nonneg _) zero_le_one
        _ = 1 := one_mul 1)]
  apply BorelPVM4.boundedOp_congr
  funext q
  rw [snagPhase_add, mul_comm]

/-- Spacetime translations are strongly continuous on every state `ψ ∈ H` via
`BorelPVM4.continuous_boundedOp_apply`. -/
theorem BoundedHKNet.translationRep_stronglyContinuous (net : BoundedHKNet H) (ψ : H) :
    Continuous (fun a : MinkowskiSpace => net.translationRep a ψ) := by
  have heq : (fun a : MinkowskiSpace => net.translationRep a ψ) =
      fun a => BorelPVM4.boundedOp net.jointMomentumPVM
        (snagPhase a) (snagPhase_measurable a) (snagPhase_norm_le_one a) ψ := by
    funext a
    rw [net.translation_eq_snag a]
  rw [heq]
  exact BorelPVM4.continuous_boundedOp_apply net.jointMomentumPVM
    snagPhase snagPhase_measurable snagPhase_norm_le_one
    (fun q => by unfold snagPhase; fun_prop) ψ

/-- **Joint Energy-Momentum Mass-Gap Predicate:**
A `BoundedHKNet` has a relativistic joint mass gap `Δ > 0` when:
1. `0 < Δ`;
2. `jointMomentumPVM` vanishes on every Borel set disjoint from
   `{0} ∪ massHyperboloidInterior Δ`;
3. `Ω` spans the zero-4-momentum subspace `E({0}) H`;
4. The massive spectral subspace `E(massHyperboloidInterior Δ) H` is non-zero. -/
def BoundedHKNet.hasJointMassGap (net : BoundedHKNet H) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  (∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S),
    S ⊆ ({0} ∪ massHyperboloidInterior Δ)ᶜ →
    net.jointMomentumPVM.proj S hS = OrthogonalProjection.zero) ∧
  (∀ ψ : H,
    (net.jointMomentumPVM.proj ({0} : Set (Fin 4 → ℝ))
      (measurableSet_singleton 0)).toClm ψ = ψ →
    ∃ c : ℂ, ψ = c • net.Ω) ∧
  net.jointMomentumPVM.proj (massHyperboloidInterior Δ)
    (measurableSet_massHyperboloidInterior Δ) ≠ OrthogonalProjection.zero

end Consequences

/-! ## 4. Vacuum-Only 1D Control and Its Exclusion by `hasJointMassGap` -/

/-- For a Dirac joint PVM at `0 ∈ ℝ⁴`, the SNAG spectral integral of `snagPhase a` is `1`. -/
theorem boundedOp_diracPVM4_zero_snagPhase
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (a : MinkowskiSpace) :
    BorelPVM4.boundedOp ((diracPVM4 (H := H) 0).toBorelPVM4)
      (snagPhase a) (snagPhase_measurable a) (snagPhase_norm_le_one a) = 1 := by
  symm
  unfold BorelPVM4.boundedOp
  apply BorelPVM.eq_offDiagOpB_of_inner
  refine BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (fun v => ?_)
  dsimp only [Function.comp_apply]
  rw [← BorelPVM4.integral_scalarMeasure _ v (snagPhase a)
    (snagPhase_measurable a).stronglyMeasurable]
  have hmeas : BorelPVM4.scalarMeasure ((diracPVM4 (H := H) 0).toBorelPVM4) v =
      ENNReal.ofReal (‖v‖ ^ 2) • Measure.dirac 0 := by
    ext S hS
    rw [BorelPVM4.scalarMeasure_apply _ v S hS, Measure.smul_apply,
      Measure.dirac_apply' 0 hS, smul_eq_mul]
    by_cases h0 : (0 : Fin 4 → ℝ) ∈ S
    · simp [diracPVM4, h0, OrthogonalProjection.id, Set.indicator_of_mem]
    · simp [diracPVM4, h0, OrthogonalProjection.zero, Set.indicator_of_notMem]
  rw [hmeas, integral_smul_measure, integral_dirac, snagPhase_zero_right,
    ENNReal.toReal_ofReal (sq_nonneg ‖v‖)]
  simp [Complex.real_smul, inner_self_eq_norm_sq_to_K]

/-- Vacuum-only 1-dimensional `BoundedHKNet` on `ℂ` (`Ω = 1`, trivial translations,
full commutative algebra `ℂ →L[ℂ] ℂ`). -/
def vacuumBoundedHKNet : BoundedHKNet ℂ where
  localAlg _ := ⊤
  isotony _ := le_rfl
  einstein_causality _ A _ B _ := by
    change A * B = B * A
    apply ContinuousLinearMap.ext
    intro z
    change A (B z) = B (A z)
    have hA : A z = z * A 1 := by
      simpa using A.map_smul z (1 : ℂ)
    have hB : B z = z * B 1 := by
      simpa using B.map_smul z (1 : ℂ)
    have hAB : A (B z) = B z * A 1 := by
      simpa using A.map_smul (B z) (1 : ℂ)
    have hBA : B (A z) = A z * B 1 := by
      simpa using B.map_smul (A z) (1 : ℂ)
    rw [hAB, hBA, hA, hB]
    ring
  poincareAction _ := StarAlgHom.id ℂ (ℂ →L[ℂ] ℂ)
  poincareAction_one := rfl
  poincareAction_mul _ _ := rfl
  poincare_covariant _ _ _ _ := trivial
  translationRep _ := 1
  translation_implements_local _ _ A _ := by
    simp [ContinuousLinearMap.one_def, ContinuousLinearMap.adjoint_id]
    rfl
  Ω := 1
  Ω_norm := norm_one
  translation_Ω _ := rfl
  poincare_vacuum_invariant _ _ _ _ := rfl
  jointMomentumPVM := (diracPVM4 0).toBorelPVM4
  translation_eq_snag a := (boundedOp_diracPVM4_zero_snagPhase a).symm
  jointSpectralCondition S hS hsub := by
    have h0 : (0 : Fin 4 → ℝ) ∈ forwardLightCone := by
      refine ⟨le_rfl, ?_⟩
      rw [lorentzInner_self_eq]
      norm_num
    have hnot : (0 : Fin 4 → ℝ) ∉ S := fun hm => hsub hm h0
    simp [diracPVM4, hnot]
  vacuum_zero_momentum := by
    simp [diracPVM4, OrthogonalProjection.id]

/-- **Negative Control (Vacuum Exclusion):** `vacuumBoundedHKNet` does NOT satisfy
`hasJointMassGap Δ` for any `Δ : ℝ`, because its joint spectral projection onto
`massHyperboloidInterior Δ` vanishes! -/
theorem not_hasJointMassGap_vacuumBoundedHKNet (Δ : ℝ) :
    ¬ vacuumBoundedHKNet.hasJointMassGap Δ := by
  rintro ⟨hΔ, _, _, hnonzero⟩
  apply hnonzero
  have hnot : (0 : Fin 4 → ℝ) ∉ massHyperboloidInterior Δ :=
    zero_notMem_massHyperboloidInterior hΔ
  simp [vacuumBoundedHKNet, diracPVM4, hnot]

/-! ## 5. Non-Vacuous 2-State Gapped Qubit Positive Control on `EuclideanSpace ℂ (Fin 2)` -/

/-- Two-dimensional Hilbert space `ℂ²` for the gapped 2-state positive control. -/
abbrev QubitHilbert : Type := EuclideanSpace ℂ (Fin 2)

/-- Unit vacuum vector `e₀ = (1, 0)` in `QubitHilbert`. -/
def qubitVacuum : QubitHilbert := EuclideanSpace.single 0 1

/-- Unit orthogonal excited state `e₁ = (0, 1)` in `QubitHilbert`. -/
def qubitExcited : QubitHilbert := EuclideanSpace.single 1 1

theorem qubitVacuum_norm : ‖qubitVacuum‖ = 1 := by
  simp [qubitVacuum]

theorem qubitExcited_norm : ‖qubitExcited‖ = 1 := by
  simp [qubitExcited]

theorem qubitVacuum_inner_excited :
    @inner ℂ QubitHilbert _ qubitVacuum qubitExcited = 0 := by
  simp [qubitVacuum, qubitExcited, PiLp.inner_apply]

/-- Coordinate projection `P_i : QubitHilbert →L[ℂ] QubitHilbert` onto basis slot `i`. -/
def qubitProjCLM (i : Fin 2) : QubitHilbert →L[ℂ] QubitHilbert :=
  LinearMap.mkContinuous
    { toFun := fun v => EuclideanSpace.single i (v i)
      map_add' := fun u v => by
        ext j
        simp [PiLp.single_apply]
        split_ifs <;> ring
      map_smul' := fun c v => by
        ext j
        simp [PiLp.single_apply] }
    1
    (fun v => by
      change ‖(EuclideanSpace.single i (v i) : QubitHilbert)‖ ≤ 1 * ‖v‖
      have hsq : ‖(EuclideanSpace.single i (v i) : QubitHilbert)‖ ^ 2 ≤ (1 * ‖v‖) ^ 2 := by
        rw [one_mul, EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq]
        fin_cases i <;> simp [Fin.sum_univ_two, PiLp.single_apply]
      nlinarith [norm_nonneg (EuclideanSpace.single i (v i) : QubitHilbert),
        norm_nonneg v, hsq])

@[simp]
theorem qubitProjCLM_apply (i j : Fin 2) (v : QubitHilbert) :
    (qubitProjCLM i v) j = if j = i then v i else 0 := by
  simp [qubitProjCLM, PiLp.single_apply]

theorem qubitProjCLM_add_eq_one :
    qubitProjCLM 0 + qubitProjCLM 1 = (1 : QubitHilbert →L[ℂ] QubitHilbert) := by
  ext v j
  fin_cases j <;> simp [ContinuousLinearMap.one_def]

theorem qubitProjCLM_mul_self (i : Fin 2) :
    qubitProjCLM i * qubitProjCLM i = qubitProjCLM i := by
  ext v j
  fin_cases i <;> fin_cases j <;> simp

theorem qubitProjCLM_mul_of_ne {i k : Fin 2} (hik : i ≠ k) :
    qubitProjCLM i * qubitProjCLM k = 0 := by
  ext v j
  fin_cases i <;> fin_cases k <;> fin_cases j <;> simp_all

theorem qubitProjCLM_self_adjoint (i : Fin 2) (u v : QubitHilbert) :
    @inner ℂ QubitHilbert _ (qubitProjCLM i u) v =
      @inner ℂ QubitHilbert _ u (qubitProjCLM i v) := by
  fin_cases i <;>
    simp [PiLp.inner_apply, Fin.sum_univ_two]

theorem qubitProjCLM_adjoint (i : Fin 2) :
    ContinuousLinearMap.adjoint (qubitProjCLM i) = qubitProjCLM i := by
  apply ContinuousLinearMap.ext
  intro u
  refine ext_inner_right ℂ fun v => ?_
  rw [ContinuousLinearMap.adjoint_inner_left]
  exact (qubitProjCLM_self_adjoint i u v).symm

/-- `qubitProjCLM i` packaged as an `OrthogonalProjection QubitHilbert`. -/
def qubitOrthProj (i : Fin 2) : OrthogonalProjection QubitHilbert where
  toClm := qubitProjCLM i
  idempotent := qubitProjCLM_mul_self i
  self_adjoint := qubitProjCLM_self_adjoint i

open Classical in
/-- Sum of `qubitProjCLM 0` and `qubitProjCLM 1` gated by membership of `p₀, p₁ ∈ S`
is an `OrthogonalProjection QubitHilbert`. -/
def twoPointOrthProj (p₀ p₁ : Fin 4 → ℝ) (S : Set (Fin 4 → ℝ)) :
    OrthogonalProjection QubitHilbert where
  toClm :=
    (if p₀ ∈ S then qubitProjCLM 0 else 0) +
    (if p₁ ∈ S then qubitProjCLM 1 else 0)
  idempotent := by
    by_cases h0 : p₀ ∈ S <;> by_cases h1 : p₁ ∈ S
    · simp only [h0, h1, ↓reduceIte, qubitProjCLM_add_eq_one]
      rfl
    · simp only [h0, h1, ↓reduceIte, add_zero]
      exact qubitProjCLM_mul_self 0
    · simp only [h0, h1, ↓reduceIte, zero_add]
      exact qubitProjCLM_mul_self 1
    · simp [h0, h1]
  self_adjoint u v := by
    by_cases h0 : p₀ ∈ S <;> by_cases h1 : p₁ ∈ S
    · simp [h0, h1, qubitProjCLM_add_eq_one, ContinuousLinearMap.one_def]
    · simp [h0, h1, qubitProjCLM_self_adjoint 0]
    · simp [h0, h1, qubitProjCLM_self_adjoint 1]
    · simp [h0, h1]

open Classical in
/-- Helper: disjoint-union countable additivity for a single gated projection term. -/
private theorem tendsto_gated_iUnion {f : ℕ → Set (Fin 4 → ℝ)}
    (hf : Pairwise (Disjoint on f)) (p : Fin 4 → ℝ) (w : QubitHilbert) :
    Filter.Tendsto
      (fun n => ∑ k ∈ Finset.range n, if p ∈ f k then w else 0)
      Filter.atTop
      (nhds (if p ∈ ⋃ k, f k then w else 0)) := by
  by_cases h : p ∈ ⋃ k, f k
  · obtain ⟨k₀, hk₀⟩ := Set.mem_iUnion.mp h
    have hnot : ∀ j, j ≠ k₀ → p ∉ f j := fun j hj hmem =>
      Set.disjoint_left.mp (hf hj) hmem hk₀
    simp only [h, ↓reduceIte]
    refine tendsto_atTop_of_eventually_const (i₀ := k₀ + 1) (fun n hn => ?_)
    rw [Finset.sum_eq_single k₀]
    · simp [hk₀]
    · intro j _ hj
      simp [hnot j hj]
    · intro hk₀n
      exact absurd (Finset.mem_range.mpr (by omega)) hk₀n
  · have hnot : ∀ j, p ∉ f j := fun j hmem => h (Set.mem_iUnion.mpr ⟨j, hmem⟩)
    simp only [h, ↓reduceIte, hnot, Finset.sum_const_zero]
    exact tendsto_const_nhds

/-- Extensionality for `OrthogonalProjection` via its underlying `toClm`. -/
private theorem orthProj_ext {K : Type*} [NormedAddCommGroup K]
    [InnerProductSpace ℂ K] [CompleteSpace K]
    {P Q : OrthogonalProjection K} (h : P.toClm = Q.toClm) : P = Q := by
  cases P
  cases Q
  cases h
  rfl

/-- Joint 2-state Borel PVM on `QubitHilbert` placing vacuum projection `P₀` at `p₀`
and excited projection `P₁` at `p₁`. -/
def twoPointBorelPVM4 (p₀ p₁ : Fin 4 → ℝ) : BorelPVM4 QubitHilbert where
  proj S _ := twoPointOrthProj p₀ p₁ S
  proj_empty := by
    apply orthProj_ext
    simp [twoPointOrthProj, OrthogonalProjection.zero]
  proj_univ := by
    apply orthProj_ext
    simp [twoPointOrthProj, qubitProjCLM_add_eq_one, OrthogonalProjection.id,
      ContinuousLinearMap.one_def]
  proj_inter S T _ _ := by
    ext v j
    by_cases h0S : p₀ ∈ S <;> by_cases h0T : p₀ ∈ T <;>
      by_cases h1S : p₁ ∈ S <;> by_cases h1T : p₁ ∈ T <;>
      fin_cases j <;>
      simp [twoPointOrthProj, h0S, h0T, h1S, h1T]
  proj_iUnion_disjoint s _ hd v := by
    classical
    have hsum : (fun n => ∑ k ∈ Finset.range n, (twoPointOrthProj p₀ p₁ (s k)).toClm v) =
        fun n =>
          (∑ k ∈ Finset.range n, if p₀ ∈ s k then qubitProjCLM 0 v else 0) +
          (∑ k ∈ Finset.range n, if p₁ ∈ s k then qubitProjCLM 1 v else 0) := by
      funext n
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl (fun k _ => ?_)
      by_cases h0 : p₀ ∈ s k <;> by_cases h1 : p₁ ∈ s k <;>
        simp [twoPointOrthProj, h0, h1]
    have hrhs : (twoPointOrthProj p₀ p₁ (⋃ k, s k)).toClm v =
        (if p₀ ∈ ⋃ k, s k then qubitProjCLM 0 v else 0) +
        (if p₁ ∈ ⋃ k, s k then qubitProjCLM 1 v else 0) := by
      by_cases h0 : p₀ ∈ ⋃ k, s k <;> by_cases h1 : p₁ ∈ ⋃ k, s k <;>
        simp [twoPointOrthProj, h0, h1]
    rw [hsum, hrhs]
    exact (tendsto_gated_iUnion hd p₀ (qubitProjCLM 0 v)).add
      (tendsto_gated_iUnion hd p₁ (qubitProjCLM 1 v))

/-- Scalar spectral measure of `twoPointBorelPVM4 p₀ p₁` at `v ∈ QubitHilbert`. -/
theorem scalarMeasure_twoPointBorelPVM4 (p₀ p₁ : Fin 4 → ℝ) (v : QubitHilbert) :
    BorelPVM4.scalarMeasure (twoPointBorelPVM4 p₀ p₁) v =
      ENNReal.ofReal (‖v 0‖ ^ 2) • Measure.dirac p₀ +
      ENNReal.ofReal (‖v 1‖ ^ 2) • Measure.dirac p₁ := by
  ext S hS
  rw [BorelPVM4.scalarMeasure_apply _ v S hS, Measure.add_apply,
    Measure.smul_apply, Measure.smul_apply,
    Measure.dirac_apply' p₀ hS, Measure.dirac_apply' p₁ hS,
    smul_eq_mul, smul_eq_mul]
  have hnorm2 : ∀ w : QubitHilbert, ‖w‖ ^ 2 = ‖w 0‖ ^ 2 + ‖w 1‖ ^ 2 := by
    intro w
    rw [EuclideanSpace.norm_sq_eq]
    simp [Fin.sum_univ_two]
  by_cases h0 : p₀ ∈ S <;> by_cases h1 : p₁ ∈ S
  · simp only [twoPointBorelPVM4, twoPointOrthProj, h0, h1, ↓reduceIte,
      Set.indicator_of_mem, Pi.one_apply, mul_one, qubitProjCLM_add_eq_one]
    change ENNReal.ofReal (‖v‖ ^ 2) = _
    rw [hnorm2 v, ENNReal.ofReal_add (sq_nonneg _) (sq_nonneg _)]
  · rw [Set.indicator_of_mem h0, Set.indicator_of_notMem h1]
    simp only [twoPointBorelPVM4, twoPointOrthProj, h0, h1, ↓reduceIte,
      add_zero, Pi.one_apply, mul_one, mul_zero]
    rw [hnorm2 (qubitProjCLM 0 v)]
    simp
  · rw [Set.indicator_of_notMem h0, Set.indicator_of_mem h1]
    simp only [twoPointBorelPVM4, twoPointOrthProj, h0, h1, ↓reduceIte,
      zero_add, Pi.one_apply, mul_one, mul_zero]
    rw [hnorm2 (qubitProjCLM 1 v)]
    simp
  · simp [twoPointBorelPVM4, twoPointOrthProj, h0, h1]

/-- Explicit evaluation of `BorelPVM4.boundedOp` on `twoPointBorelPVM4 p₀ p₁`. -/
theorem boundedOp_twoPointBorelPVM4 (p₀ p₁ : Fin 4 → ℝ)
    (f : (Fin 4 → ℝ) → ℂ) {C : ℝ} (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C) :
    BorelPVM4.boundedOp (twoPointBorelPVM4 p₀ p₁) f hf hb =
      f p₀ • qubitProjCLM 0 + f p₁ • qubitProjCLM 1 := by
  symm
  unfold BorelPVM4.boundedOp
  apply BorelPVM.eq_offDiagOpB_of_inner
  refine BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (fun v => ?_)
  dsimp only [Function.comp_apply]
  rw [← BorelPVM4.integral_scalarMeasure _ v f hf.stronglyMeasurable,
    scalarMeasure_twoPointBorelPVM4 p₀ p₁ v,
    integral_add_measure
      ((integrable_dirac enorm_lt_top).smul_measure ENNReal.ofReal_ne_top)
      ((integrable_dirac enorm_lt_top).smul_measure ENNReal.ofReal_ne_top),
    integral_smul_measure, integral_smul_measure, integral_dirac, integral_dirac,
    ENNReal.toReal_ofReal (sq_nonneg _), ENNReal.toReal_ofReal (sq_nonneg _)]
  suffices hgoal :
      f p₀ * v.ofLp 0 * (starRingEnd ℂ) (v.ofLp 0) +
        f p₁ * v.ofLp 1 * (starRingEnd ℂ) (v.ofLp 1) =
      f p₀ * (‖v.ofLp 0‖ : ℂ) ^ 2 + f p₁ * (‖v.ofLp 1‖ : ℂ) ^ 2 by
    simpa [PiLp.inner_apply, Fin.sum_univ_two, qubitProjCLM, mul_comm] using hgoal
  rw [mul_assoc (f p₀), mul_assoc (f p₁), Complex.mul_conj, Complex.mul_conj,
    Complex.normSq_eq_norm_sq, Complex.normSq_eq_norm_sq]
  push_cast
  ring

/-- The 2-dimensional diagonal `*-subalgebra` of `QubitHilbert →L[ℂ] QubitHilbert`,
defined cleanly as the commutant `{ A | Commute A (qubitProjCLM 0) }` of the self-adjoint
vacuum projector `P₀`. -/
def qubitDiagonalStarSubalgebra : StarSubalgebra ℂ (QubitHilbert →L[ℂ] QubitHilbert) where
  carrier := { A | Commute A (qubitProjCLM 0) }
  mul_mem' {A B} hA hB := Commute.mul_left hA hB
  one_mem' := Commute.one_left _
  add_mem' {A B} hA hB := Commute.add_left hA hB
  zero_mem' := Commute.zero_left _
  algebraMap_mem' c := by
    rw [Algebra.algebraMap_eq_smul_one]
    exact (Commute.one_left _).smul_left c
  star_mem' {A} hA := by
    change star A * qubitProjCLM 0 = qubitProjCLM 0 * star A
    have hP0 : star (qubitProjCLM 0) = qubitProjCLM 0 := by
      rw [ContinuousLinearMap.star_eq_adjoint, qubitProjCLM_adjoint]
    rw [← hP0, ← star_mul, ← star_mul, hA.eq]

/-- Every operator in `qubitDiagonalStarSubalgebra` acts diagonally in the `{e₀, e₁}` basis:
`(A v) i = (A (EuclideanSpace.single i 1) i) * v i`. -/
theorem qubitDiagonal_apply (A : QubitHilbert →L[ℂ] QubitHilbert)
    (hA : A ∈ qubitDiagonalStarSubalgebra) (v : QubitHilbert) (j : Fin 2) :
    (A v) j = (A (EuclideanSpace.single j 1) j) * v j := by
  have hcomm : A * qubitProjCLM 0 = qubitProjCLM 0 * A := hA
  have hv : v = v 0 • qubitVacuum + v 1 • qubitExcited := by
    ext k
    fin_cases k <;> simp [qubitVacuum, qubitExcited]
  have hP0_vac : qubitProjCLM 0 qubitVacuum = qubitVacuum := by
    ext k; fin_cases k <;> simp [qubitVacuum]
  have hP0_exc : qubitProjCLM 0 qubitExcited = 0 := by
    ext k; fin_cases k <;> simp [qubitExcited]
  have hAe0 : (A qubitVacuum) 1 = 0 := by
    have h := congr_arg (fun T : QubitHilbert →L[ℂ] QubitHilbert => (T qubitVacuum) 1) hcomm
    simpa [clm_mul_apply, hP0_vac] using h
  have hAe1 : (A qubitExcited) 0 = 0 := by
    have h := congr_arg (fun T : QubitHilbert →L[ℂ] QubitHilbert => (T qubitExcited) 0) hcomm.symm
    simpa [clm_mul_apply, hP0_exc] using h
  conv_lhs => rw [hv]
  rw [map_add, map_smul, map_smul]
  fin_cases j
  · dsimp [qubitVacuum, qubitExcited] at hAe1 ⊢
    simp [hAe1]
    ring
  · dsimp [qubitVacuum, qubitExcited] at hAe0 ⊢
    simp [hAe0]
    ring

/-- Any two operators in `qubitDiagonalStarSubalgebra` commute (`A * B = B * A`). -/
theorem qubitDiagonal_commute {A B : QubitHilbert →L[ℂ] QubitHilbert}
    (hA : A ∈ qubitDiagonalStarSubalgebra) (hB : B ∈ qubitDiagonalStarSubalgebra) :
    Commute A B := by
  change A * B = B * A
  ext v j
  change A (B v) j = B (A v) j
  rw [qubitDiagonal_apply A hA (B v) j, qubitDiagonal_apply B hB v j,
    qubitDiagonal_apply B hB (A v) j, qubitDiagonal_apply A hA v j]
  ring

/-- `qubitProjCLM 1` belongs to `qubitDiagonalStarSubalgebra` and is NOT a scalar multiple
of `1`, certifying that every local algebra in `gappedQubitBoundedHKNet` is non-scalar. -/
theorem qubitProjCLM_one_mem_diagonal_and_nonscalar :
    qubitProjCLM 1 ∈ qubitDiagonalStarSubalgebra ∧
    ¬ ∃ c : ℂ, qubitProjCLM 1 = c • (1 : QubitHilbert →L[ℂ] QubitHilbert) := by
  refine ⟨?_, ?_⟩
  · change qubitProjCLM 1 * qubitProjCLM 0 = qubitProjCLM 0 * qubitProjCLM 1
    rw [qubitProjCLM_mul_of_ne (by decide), qubitProjCLM_mul_of_ne (by decide)]
  · rintro ⟨c, hc⟩
    have h0 := congr_arg (fun T : QubitHilbert →L[ℂ] QubitHilbert => (T qubitVacuum) 0) hc
    have h1 := congr_arg (fun T : QubitHilbert →L[ℂ] QubitHilbert => (T qubitExcited) 1) hc
    simp [qubitVacuum, qubitExcited, ContinuousLinearMap.one_def] at h0 h1
    exact one_ne_zero (h1.trans h0.symm)

/-- The massive rest-frame 4-momentum `p_Δ = (Δ, 0, 0, 0) ∈ ℝ⁴`. -/
def restMassFourMomentum (Δ : ℝ) : Fin 4 → ℝ := Pi.single 0 Δ

theorem restMassFourMomentum_mem_massHyperboloidInterior {Δ : ℝ} (hΔ : 0 < Δ) :
    restMassFourMomentum Δ ∈ massHyperboloidInterior Δ := by
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · simp [restMassFourMomentum, hΔ.le]
  · rw [lorentzInner_self_eq]
    simp [restMassFourMomentum]
    nlinarith
  · rw [lorentzInner_self_eq]
    simp [restMassFourMomentum]

/-- **2-State Gapped Qubit Positive Control (`gappedQubitBoundedHKNet`):**
On `QubitHilbert = EuclideanSpace ℂ (Fin 2)` with mass gap `Δ > 0`, unit vacuum
`qubitVacuum = (1, 0)`, orthogonal excited state `qubitExcited = (0, 1)`, diagonal
2-dimensional observable `*-subalgebra`, and 4D SNAG translation group
`U(a) = P₀ + exp(i Δ a₀) P₁` generated by `twoPointBorelPVM4 0 (Δ, 0, 0, 0)`. -/
def gappedQubitBoundedHKNet (Δ : ℝ) (hΔ : 0 < Δ) : BoundedHKNet QubitHilbert where
  localAlg _ := qubitDiagonalStarSubalgebra
  isotony _ := le_rfl
  einstein_causality _ _ hA _ hB := qubitDiagonal_commute hA hB
  poincareAction _ := StarAlgHom.id ℂ (QubitHilbert →L[ℂ] QubitHilbert)
  poincareAction_one := rfl
  poincareAction_mul _ _ := rfl
  poincare_covariant _ _ _ hA := hA
  translationRep a :=
    qubitProjCLM 0 +
      Complex.exp (Complex.I * ((Δ * a 0 : ℝ) : ℂ)) • qubitProjCLM 1
  translation_implements_local a _ A hA := by
    let z : ℂ := Complex.exp (Complex.I * ((Δ * a 0 : ℝ) : ℂ))
    let U : QubitHilbert →L[ℂ] QubitHilbert := qubitProjCLM 0 + z • qubitProjCLM 1
    have hU_mem : U ∈ qubitDiagonalStarSubalgebra := by
      refine qubitDiagonalStarSubalgebra.add_mem ?_
        (qubitDiagonalStarSubalgebra.smul_mem qubitProjCLM_one_mem_diagonal_and_nonscalar.1 z)
      exact Commute.refl (qubitProjCLM 0)
    have hcomm : U * A = A * U := qubitDiagonal_commute hU_mem hA
    have hU_unit : U * ContinuousLinearMap.adjoint U = 1 := by
      have hadj : ContinuousLinearMap.adjoint U =
          qubitProjCLM 0 + (starRingEnd ℂ z) • qubitProjCLM 1 := by
        simp only [U, map_add, map_smulₛₗ ContinuousLinearMap.adjoint, qubitProjCLM_adjoint]
      have hznorm : ‖z‖ = 1 := by
        dsimp [z]
        rw [mul_comm Complex.I _, Complex.norm_exp_ofReal_mul_I]
      have hz_mul : z * starRingEnd ℂ z = 1 := by
        rw [Complex.mul_conj, Complex.normSq_eq_norm_sq, hznorm]
        norm_num
      rw [hadj]
      ext v j
      fin_cases j <;>
        simp [U, smul_smul, hz_mul, ContinuousLinearMap.one_def]
    change A = U * A * ContinuousLinearMap.adjoint U
    rw [hcomm, mul_assoc, hU_unit, mul_one]
  Ω := qubitVacuum
  Ω_norm := qubitVacuum_norm
  translation_Ω a := by
    ext j
    fin_cases j <;> simp [qubitVacuum]
  poincare_vacuum_invariant _ _ _ _ := rfl
  jointMomentumPVM := twoPointBorelPVM4 0 (restMassFourMomentum Δ)
  translation_eq_snag a := by
    rw [boundedOp_twoPointBorelPVM4 0 (restMassFourMomentum Δ)
      (snagPhase a) (snagPhase_measurable a) (snagPhase_norm_le_one a)]
    have hp0 : snagPhase a 0 = 1 := snagPhase_zero_right a
    have hp1 : snagPhase a (restMassFourMomentum Δ) =
        Complex.exp (Complex.I * ((Δ * a 0 : ℝ) : ℂ)) := by
      unfold snagPhase restMassFourMomentum
      congr 2
      simp [Fin.sum_univ_four]
    rw [hp0, hp1, one_smul]
  jointSpectralCondition S hS hsub := by
    have h0_in : (0 : Fin 4 → ℝ) ∈ forwardLightCone := by
      refine ⟨le_rfl, ?_⟩
      rw [lorentzInner_self_eq]
      norm_num
    have hp_in : restMassFourMomentum Δ ∈ forwardLightCone :=
      (restMassFourMomentum_mem_massHyperboloidInterior hΔ).1
    have h0_not : (0 : Fin 4 → ℝ) ∉ S := fun hm => hsub hm h0_in
    have hp_not : restMassFourMomentum Δ ∉ S := fun hm => hsub hm hp_in
    apply orthProj_ext
    simp [twoPointBorelPVM4, twoPointOrthProj, h0_not, hp_not, OrthogonalProjection.zero]
  vacuum_zero_momentum := by
    have hne : restMassFourMomentum Δ ≠ 0 := by
      intro heq
      have h0 := congr_fun heq 0
      simp [restMassFourMomentum] at h0
      linarith
    ext j
    fin_cases j <;>
      simp [twoPointBorelPVM4, twoPointOrthProj, hne, qubitVacuum]

/-- **Positive Control Theorem:** For every `Δ > 0`, `gappedQubitBoundedHKNet Δ hΔ`
satisfies `hasJointMassGap Δ` and possesses the unit excited state `qubitExcited = (0, 1)`
orthogonal to `Ω = (1, 0)` with non-trivial time-evolution phase `U(π / Δ, 0, 0, 0) e₁ = -e₁`. -/
theorem gappedQubitBoundedHKNet_hasJointMassGap {Δ : ℝ} (hΔ : 0 < Δ) :
    (gappedQubitBoundedHKNet Δ hΔ).hasJointMassGap Δ := by
  have hp_mem : restMassFourMomentum Δ ∈ massHyperboloidInterior Δ :=
    restMassFourMomentum_mem_massHyperboloidInterior hΔ
  have hp_ne_zero : restMassFourMomentum Δ ≠ 0 := by
    intro heq
    have h0 := congr_fun heq 0
    simp [restMassFourMomentum] at h0
    linarith
  refine ⟨hΔ, ?_, ?_, ?_⟩
  · intro S hS hsub
    have h0_not : (0 : Fin 4 → ℝ) ∉ S :=
      fun hm => hsub hm (Or.inl rfl)
    have hp_not : restMassFourMomentum Δ ∉ S :=
      fun hm => hsub hm (Or.inr hp_mem)
    apply orthProj_ext
    simp [gappedQubitBoundedHKNet, twoPointBorelPVM4, twoPointOrthProj,
      h0_not, hp_not, OrthogonalProjection.zero]
  · intro ψ hψ
    refine ⟨ψ 0, ?_⟩
    have h1 : ψ 1 = 0 := by
      have happ := congr_fun (congr_arg WithLp.ofLp hψ) 1
      simpa [gappedQubitBoundedHKNet, twoPointBorelPVM4, twoPointOrthProj,
        hp_ne_zero] using happ.symm
    ext j
    fin_cases j
    · simp [gappedQubitBoundedHKNet, qubitVacuum]
    · simp [gappedQubitBoundedHKNet, qubitVacuum, h1]
  · intro hzero
    have happ := congr_arg
      (fun P : OrthogonalProjection QubitHilbert => (P.toClm qubitExcited) 1) hzero
    have h0_not : (0 : Fin 4 → ℝ) ∉ massHyperboloidInterior Δ :=
      zero_notMem_massHyperboloidInterior hΔ
    simp [gappedQubitBoundedHKNet, twoPointBorelPVM4, twoPointOrthProj,
      h0_not, hp_mem, qubitExcited, OrthogonalProjection.zero] at happ

/-- **Joint Satisfiability Certificate:** `BoundedHKNet`, `hasJointMassGap Δ`, and an
orthogonal unit excited state with non-trivial dynamical time evolution are jointly
satisfiable in pure kernel for every `Δ > 0`. -/
theorem boundedHKNet_jointMassGap_satisfiable {Δ : ℝ} (hΔ : 0 < Δ) :
    ∃ (net : BoundedHKNet QubitHilbert) (ψ₁ : QubitHilbert),
      net.hasJointMassGap Δ ∧
      ‖ψ₁‖ = 1 ∧
      @inner ℂ QubitHilbert _ net.Ω ψ₁ = 0 ∧
      net.translationRep (Pi.single 0 (Real.pi / Δ)) ψ₁ = -ψ₁ := by
  refine ⟨gappedQubitBoundedHKNet Δ hΔ, qubitExcited,
    gappedQubitBoundedHKNet_hasJointMassGap hΔ,
    qubitExcited_norm, qubitVacuum_inner_excited, ?_⟩
  have hmul : Δ * (Real.pi / Δ) = Real.pi := mul_div_cancel₀ Real.pi hΔ.ne'
  have hexp : Complex.exp (Complex.I * ((Δ : ℂ) * ((Real.pi : ℂ) / (Δ : ℂ)))) = -1 := by
    rw [← Complex.ofReal_div, ← Complex.ofReal_mul, hmul,
      mul_comm Complex.I _, Complex.exp_pi_mul_I]
  ext j
  fin_cases j <;>
    simp [gappedQubitBoundedHKNet, qubitExcited, hexp]

/-! ## 6. Inline `#check` and Concrete `example` Instantiations -/

#check @BoundedHKNet
#check @BoundedHKNet.localAlg_mul_mem
#check @BoundedHKNet.localAlg_star_mem
#check @BoundedHKNet.commutator_eq_zero_of_spacelike
#check @BoundedHKNet.isotony_commute_mono
#check @BoundedHKNet.hasJointMassGap
#check @vacuumBoundedHKNet
#check @not_hasJointMassGap_vacuumBoundedHKNet
#check @gappedQubitBoundedHKNet
#check @gappedQubitBoundedHKNet_hasJointMassGap
#check @boundedHKNet_jointMassGap_satisfiable

-- Concrete instantiation at Δ = 1 on spacelike-separated causal diamonds `rightCausalDiamond 1`
-- and `leftCausalDiamond 1`.
example : (gappedQubitBoundedHKNet 1 one_pos).hasJointMassGap 1 ∧
    ¬ vacuumBoundedHKNet.hasJointMassGap 1 :=
  ⟨gappedQubitBoundedHKNet_hasJointMassGap one_pos,
   not_hasJointMassGap_vacuumBoundedHKNet 1⟩

example {A B : QubitHilbert →L[ℂ] QubitHilbert}
    (hA : A ∈ (gappedQubitBoundedHKNet 1 one_pos).localAlg (rightCausalDiamond 1))
    (hB : B ∈ (gappedQubitBoundedHKNet 1 one_pos).localAlg (leftCausalDiamond 1)) :
    A * B - B * A = 0 :=
  (gappedQubitBoundedHKNet 1 one_pos).commutator_eq_zero_of_spacelike
    (spacelikeSeparated_right_left one_pos) hA hB

/-! ## 7. Pure-Kernel and Sorry-Free Verification Guards -/

assert_no_sorry CausalDiamond
assert_no_sorry SpacelikeSeparated
assert_no_sorry spacelikeSeparated_right_left
assert_no_sorry BoundedHKNet
assert_no_sorry BoundedHKNet.localAlg_mul_mem
assert_no_sorry BoundedHKNet.localAlg_star_mem
assert_no_sorry BoundedHKNet.commutator_eq_zero_of_spacelike
assert_no_sorry BoundedHKNet.isotony_commute_mono
assert_no_sorry BoundedHKNet.translationRep_zero
assert_no_sorry BoundedHKNet.translationRep_add
assert_no_sorry BoundedHKNet.translationRep_stronglyContinuous
assert_no_sorry BoundedHKNet.hasJointMassGap
assert_no_sorry vacuumBoundedHKNet
assert_no_sorry not_hasJointMassGap_vacuumBoundedHKNet
assert_no_sorry gappedQubitBoundedHKNet
assert_no_sorry gappedQubitBoundedHKNet_hasJointMassGap
assert_no_sorry boundedHKNet_jointMassGap_satisfiable

assert_pure_kernel CausalDiamond
assert_pure_kernel SpacelikeSeparated
assert_pure_kernel spacelikeSeparated_right_left
assert_pure_kernel BoundedHKNet
assert_pure_kernel BoundedHKNet.localAlg_mul_mem
assert_pure_kernel BoundedHKNet.localAlg_star_mem
assert_pure_kernel BoundedHKNet.commutator_eq_zero_of_spacelike
assert_pure_kernel BoundedHKNet.isotony_commute_mono
assert_pure_kernel BoundedHKNet.translationRep_zero
assert_pure_kernel BoundedHKNet.translationRep_add
assert_pure_kernel BoundedHKNet.translationRep_stronglyContinuous
assert_pure_kernel BoundedHKNet.hasJointMassGap
assert_pure_kernel vacuumBoundedHKNet
assert_pure_kernel not_hasJointMassGap_vacuumBoundedHKNet
assert_pure_kernel gappedQubitBoundedHKNet
assert_pure_kernel gappedQubitBoundedHKNet_hasJointMassGap
assert_pure_kernel boundedHKNet_jointMassGap_satisfiable

end PhysProof.Physics.QFT.Axioms
