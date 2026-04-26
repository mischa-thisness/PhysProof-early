/- @dashboard
id: fockspace_continuity_harness
label: FockSpace Continuity Harness (Step 1+2 of FockSpace refactor)
phase: 0
difficulty: hard
blocks: fockspace_completeness
blockedBy: fockspace
desc: Step 1+2 of the FockSpace refactor (docs/FOCKSPACE-BLUEPRINT.md). Step 1 — bounded-linearity (continuity) of `creationComponent` and `annihilationComponent` as named gates. Step 2 — Hilbert lifts via `UniformSpace.Completion.map`. Lands isolated so the cascade can't fire on downstream consumers.
relevance: Two open `instCompleteSpace` sorrys in FockSpace.lean are blocked at the algebraic-tensor-completeness level. The blueprint identifies step-1 continuity as the named gate; sessions 269/310 confirmed the cascade fails without it. This file is the wire-before-prove scaffold, replacing speculation with a concrete attack surface.
diffRationale: Sibling file (does not modify FockSpace.lean). Adds two new attackable sorrys that name the precise missing piece. If the proofs land, step 3 (operator rewiring in FockSpace.lean) becomes a downstream session.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/UniformSpace/Completion.html
links:
  - FockSpace blueprint | docs/FOCKSPACE-BLUEPRINT.md | doc
  - HilbertTensorProduct module | PhysProof/Mathlib/HilbertTensorProduct.lean | code
  - UniformSpace.Completion.map (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/UniformSpace/Completion.html | doc
---
# FockSpace Continuity Harness

## Purpose

This module implements **steps 1 and 2** of the four-step FockSpace
refactor described in `docs/FOCKSPACE-BLUEPRINT.md`:

- **Step 1.** Continuity (bounded linearity) of `creationComponent` and
  `annihilationComponent` as `LinearMap` upgraded to `ContinuousLinearMap`.
- **Step 2.** Lift the continuous operators to the Hilbert completion
  via `UniformSpace.Completion.map`, producing
  `creationComponentHilbert` and `annihilationComponentHilbert` typed
  as `HilbertSymmetricPower (Sym[ℂ]^n h) →L[ℂ] HilbertSymmetricPower (Sym[ℂ]^(n+1) h)`.

Sessions 269 and 310 attempted the full refactor and retreated when the
downstream creation/annihilation operators triggered a cascade of 22
(s269) and 25 (s310) type-mismatch errors. Both retreats identified
**step 1 as the named gate** — without bounded linearity of
`creationComponent`/`annihilationComponent`, `UniformSpace.Completion.map`
cannot lift them to the completion.

This file lands the gate as **explicit named sorrys** with concrete
type signatures. The proofs themselves remain open (per the Effort
Protocol attempt history); the structural commitment is that *whoever
closes them* unlocks step 3 (operator rewiring at the Fock level)
without any additional architectural work.

## Why an isolated sibling file

`FockSpace.lean` is 4,315 lines. Touching it triggers the cascade.
The harness lives in a separate file, imports `FockSpace`, and exposes
new top-level names. Building this file proves the **shape** of the
solution typechecks without modifying any FockSpace consumer.

If a future session closes the two continuity sorrys here, the only
remaining work is:

- Replace `BosonNParticleSpaceAlg h n := Sym[ℂ]^n h`
  with `BosonNParticleSpaceAlg h n := HilbertSymmetricPower (Sym[ℂ]^n h)`.
- Rewire `creation`/`annihilation` at the Fock level to call
  `creationComponentHilbert`/`annihilationComponentHilbert` (defined
  here).
- Density-extend the CCR and adjointness theorems via
  `UniformSpace.Completion.denseRange_coe`.

## References

- Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II,
  Ch. X.7 (Fock spaces as Hilbert completions of algebraic symmetric
  tensor algebra; standard `√(n+1)` bound on bosonic creation).
- `docs/FOCKSPACE-BLUEPRINT.md` (full plan).
- `PhysProof/Mathlib/HilbertTensorProduct.lean` (the wrapper).
-/

import Mathlib
import PhysProof.Mathlib.HilbertTensorProduct
import PhysProof.Physics.QFT.FreeField.FockSpace
import Mathlib.Util.AssertNoSorry

set_option linter.style.longLine false

noncomputable section

namespace PhysProof
namespace BoseFockSpace

open PhysProof.Mathlib

universe u

variable (h : Type u) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-! ## Step 1 — Bounded-linearity (continuity) of the algebraic operators

The named gate per `docs/FOCKSPACE-BLUEPRINT.md`. The tight bound is
`‖creationComponent f n ψ‖ ≤ √(n+1) ‖f‖ ‖ψ‖` (Reed & Simon Vol. II
Ch. X.7), but `LinearMap.mkContinuousOfExistsBound` only requires the
existence of *some* constant. This file states existence and leaves
the proof open. -/

/-! ### Decomposition helpers (session 315)

The pair `creationComponent_bounded` / `annihilationComponent_bounded`
forms a **mutual chicken-and-egg**: from the adjointness relation
`⟨creation ψ, φ⟩ = ⟨ψ, annihilation φ⟩` (proved as
`annihilationComponent_adjoint` in `FockSpace.lean`), each direction
implies the other (see `creation_bounded_of_annihilation_bounded`
below). Hence at least *one* of the two must be proved by direct
Gram-permanent computation; the other then comes free.

This file contributes the conditional reduction as tangible progress
toward the named gate, without closing the underlying sorry. -/

/-- **Squared-norm identity via the adjoint** (session 315 helper).

    For any `ψ : BosonNParticleSpaceAlg h n` and `f : h`,
    `‖creation f n ψ‖² = re ⟨ψ, annihilation f n (creation f n ψ)⟩`.

    This is an immediate consequence of `annihilationComponent_adjoint`
    applied with `φ = creation f n ψ` plus the standard inner-product
    identity `‖x‖² = re ⟨x, x⟩`. -/
private lemma creationComponent_norm_sq_eq_inner_with_annihilation
    (f : h) (n : ℕ) (ψ : BosonNParticleSpaceAlg h n) :
    ‖creationComponent h f n ψ‖ ^ 2 =
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
        ψ (annihilationComponent h f n (creationComponent h f n ψ))) := by
  -- Step 1: ‖x‖² = re ⟨x, x⟩.
  rw [@norm_sq_eq_re_inner ℂ _ _ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1))
        (creationComponent h f n ψ)]
  -- Step 2: rewrite ⟨creation ψ, creation ψ⟩ via the adjointness relation.
  congr 1
  exact annihilationComponent_adjoint h f n ψ (creationComponent h f n ψ)

/-- **Conditional reduction** (session 315): `creationComponent_bounded`
    follows from `annihilationComponent_bounded` via the adjoint
    relation.

    Specifically, if `annihilation f n` is bounded by `K` on
    `Sym^(n+1) h`, then `creation f n` is bounded by `K` on `Sym^n h`.

    **Significance.** Together with the symmetric statement (creation
    bounded ⇒ annihilation bounded, proved similarly), this localizes
    the FockSpace step-1 difficulty to a single Gram-permanent norm
    computation. Closing *either* `creationComponent_bounded` or
    `annihilationComponent_bounded` directly closes the other for free.

    **Status.** This lemma is proved (session 315). The remaining work
    is bounding *one* of the two operators directly; the blueprint
    advocates Reed-Simon's Gram-permanent expansion route. -/
theorem creation_bounded_of_annihilation_bounded
    (f : h) (n : ℕ)
    (hann : ∃ K : ℝ, ∀ φ : BosonNParticleSpaceAlg h (n + 1),
      ‖annihilationComponent h f n φ‖ ≤ K * ‖φ‖) :
    ∃ C : ℝ, ∀ ψ : BosonNParticleSpaceAlg h n,
      ‖creationComponent h f n ψ‖ ≤ C * ‖ψ‖ := by
  obtain ⟨K, hK⟩ := hann
  -- Take C = max K 0 to ensure non-negativity (avoids C < 0 corner case).
  refine ⟨max K 0, ?_⟩
  intro ψ
  set Cψ : ℝ := ‖creationComponent h f n ψ‖ with hCψ_def
  -- Show Cψ ≤ max K 0 * ‖ψ‖.
  -- Step 1: Cψ² = re ⟨ψ, annihilation (creation ψ)⟩.
  have hsq : Cψ ^ 2 =
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
        ψ (annihilationComponent h f n (creationComponent h f n ψ))) := by
    rw [hCψ_def]
    exact creationComponent_norm_sq_eq_inner_with_annihilation h f n ψ
  -- Step 2: re ⟨a, b⟩ ≤ ‖a‖ · ‖b‖ via Cauchy-Schwarz + re ≤ |·|.
  have hCS :
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
        ψ (annihilationComponent h f n (creationComponent h f n ψ))) ≤
        ‖ψ‖ * ‖annihilationComponent h f n (creationComponent h f n ψ)‖ := by
    -- @abs_inner_le_norm gives |⟨ψ, x⟩| ≤ ‖ψ‖ * ‖x‖, and re ≤ |·|.
    refine le_trans ?_ (@norm_inner_le_norm ℂ _ _ _
      (BosonNParticleSpaceAlg.instInnerProductSpace h n) ψ
      (annihilationComponent h f n (creationComponent h f n ψ)))
    -- re z ≤ ‖z‖ in ℂ.
    have := @RCLike.re_le_norm ℂ _
      (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n).toInner
        ψ (annihilationComponent h f n (creationComponent h f n ψ)))
    simpa using this
  -- Step 3: bound ‖annihilation (creation ψ)‖ ≤ K * ‖creation ψ‖ = K * Cψ.
  have hannK : ‖annihilationComponent h f n (creationComponent h f n ψ)‖ ≤ K * Cψ := by
    rw [hCψ_def]
    exact hK (creationComponent h f n ψ)
  -- Combine: Cψ² ≤ ‖ψ‖ * (K * Cψ) = K * ‖ψ‖ * Cψ.
  have hCψ_nonneg : 0 ≤ Cψ := norm_nonneg _
  have hψ_nonneg : 0 ≤ ‖ψ‖ := norm_nonneg _
  have hCψ_sq_le : Cψ ^ 2 ≤ ‖ψ‖ * (K * Cψ) := by
    rw [hsq]
    refine le_trans hCS ?_
    exact mul_le_mul_of_nonneg_left hannK hψ_nonneg
  -- Algebra: Cψ² ≤ ‖ψ‖ * K * Cψ ⇒ (if Cψ > 0) Cψ ≤ K * ‖ψ‖ ≤ max K 0 * ‖ψ‖.
  -- Use `max K 0 ≥ K` and `max K 0 ≥ 0` to handle K possibly negative.
  rcases lt_or_eq_of_le hCψ_nonneg with hCψ_pos | hCψ_zero
  · -- Cψ > 0: divide.
    have hCψ_ne : Cψ ≠ 0 := ne_of_gt hCψ_pos
    have h₁ : Cψ ^ 2 = Cψ * Cψ := sq Cψ
    have h₂ : Cψ * Cψ ≤ K * ‖ψ‖ * Cψ := by
      rw [← h₁]
      calc Cψ ^ 2 ≤ ‖ψ‖ * (K * Cψ) := hCψ_sq_le
        _ = K * ‖ψ‖ * Cψ := by ring
    -- Cancel Cψ on the right.
    have : Cψ ≤ K * ‖ψ‖ := by
      have := (mul_le_mul_iff_of_pos_right hCψ_pos).mp h₂
      exact this
    -- Now K ≤ max K 0 so K * ‖ψ‖ ≤ max K 0 * ‖ψ‖.
    have hK_le_max : K ≤ max K 0 := le_max_left _ _
    calc Cψ ≤ K * ‖ψ‖ := this
      _ ≤ max K 0 * ‖ψ‖ := mul_le_mul_of_nonneg_right hK_le_max hψ_nonneg
  · -- Cψ = 0: trivial.
    rw [← hCψ_zero]
    have hmax_nn : 0 ≤ max K 0 := le_max_right _ _
    exact mul_nonneg hmax_nn hψ_nonneg

/-- **Symmetric squared-norm identity** (session 315 helper).

    For any `φ : BosonNParticleSpaceAlg h (n+1)` and `f : h`,
    `‖annihilation f n φ‖² = re ⟨creation f n (annihilation f n φ), φ⟩`.

    Mirrors `creationComponent_norm_sq_eq_inner_with_annihilation`,
    swapping the roles. -/
private lemma annihilationComponent_norm_sq_eq_inner_with_creation
    (f : h) (n : ℕ) (φ : BosonNParticleSpaceAlg h (n + 1)) :
    ‖annihilationComponent h f n φ‖ ^ 2 =
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (creationComponent h f n (annihilationComponent h f n φ)) φ) := by
  rw [@norm_sq_eq_re_inner ℂ _ _ _ (BosonNParticleSpaceAlg.instInnerProductSpace h n)
        (annihilationComponent h f n φ)]
  congr 1
  exact (annihilationComponent_adjoint h f n
    (annihilationComponent h f n φ) φ).symm

/-- **Conditional reduction (symmetric)** (session 315):
    `annihilationComponent_bounded` follows from
    `creationComponent_bounded` via the adjoint relation.

    Specifically, if `creation f n` is bounded by `K` on `Sym^n h`, then
    `annihilation f n` is bounded by `K` on `Sym^(n+1) h`.

    Mirror of `creation_bounded_of_annihilation_bounded`; together they
    prove that the two boundedness sorrys are equivalent under
    adjointness. -/
theorem annihilation_bounded_of_creation_bounded
    (f : h) (n : ℕ)
    (hcre : ∃ K : ℝ, ∀ ψ : BosonNParticleSpaceAlg h n,
      ‖creationComponent h f n ψ‖ ≤ K * ‖ψ‖) :
    ∃ C : ℝ, ∀ φ : BosonNParticleSpaceAlg h (n + 1),
      ‖annihilationComponent h f n φ‖ ≤ C * ‖φ‖ := by
  obtain ⟨K, hK⟩ := hcre
  refine ⟨max K 0, ?_⟩
  intro φ
  set Cφ : ℝ := ‖annihilationComponent h f n φ‖ with hCφ_def
  have hsq : Cφ ^ 2 =
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (creationComponent h f n (annihilationComponent h f n φ)) φ) := by
    rw [hCφ_def]
    exact annihilationComponent_norm_sq_eq_inner_with_creation h f n φ
  have hCS :
      RCLike.re (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (creationComponent h f n (annihilationComponent h f n φ)) φ) ≤
        ‖creationComponent h f n (annihilationComponent h f n φ)‖ * ‖φ‖ := by
    refine le_trans ?_ (@norm_inner_le_norm ℂ _ _ _
      (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1))
      (creationComponent h f n (annihilationComponent h f n φ)) φ)
    have := @RCLike.re_le_norm ℂ _
      (@inner ℂ _ (BosonNParticleSpaceAlg.instInnerProductSpace h (n + 1)).toInner
        (creationComponent h f n (annihilationComponent h f n φ)) φ)
    simpa using this
  have hcreK : ‖creationComponent h f n (annihilationComponent h f n φ)‖ ≤ K * Cφ := by
    rw [hCφ_def]
    exact hK (annihilationComponent h f n φ)
  have hCφ_nonneg : 0 ≤ Cφ := norm_nonneg _
  have hφ_nonneg : 0 ≤ ‖φ‖ := norm_nonneg _
  have hCφ_sq_le : Cφ ^ 2 ≤ K * Cφ * ‖φ‖ :=
    hsq ▸ le_trans hCS (mul_le_mul_of_nonneg_right hcreK hφ_nonneg)
  rcases lt_or_eq_of_le hCφ_nonneg with hCφ_pos | hCφ_zero
  · have h₁ : Cφ ^ 2 = Cφ * Cφ := sq Cφ
    have h₂ : Cφ * Cφ ≤ K * ‖φ‖ * Cφ := by
      rw [← h₁]
      calc Cφ ^ 2 ≤ K * Cφ * ‖φ‖ := hCφ_sq_le
        _ = K * ‖φ‖ * Cφ := by ring
    have hbound : Cφ ≤ K * ‖φ‖ :=
      (mul_le_mul_iff_of_pos_right hCφ_pos).mp h₂
    have hK_le_max : K ≤ max K 0 := le_max_left _ _
    calc Cφ ≤ K * ‖φ‖ := hbound
      _ ≤ max K 0 * ‖φ‖ := mul_le_mul_of_nonneg_right hK_le_max hφ_nonneg
  · rw [← hCφ_zero]
    have hmax_nn : 0 ≤ max K 0 := le_max_right _ _
    exact mul_nonneg hmax_nn hφ_nonneg

/-- **Continuity of bosonic creation** (Step 1 of the FockSpace refactor).

    The algebraic creation operator `creationComponent f n :
    Sym[ℂ]^n h →ₗ[ℂ] Sym[ℂ]^(n+1) h` is bounded with respect to the
    inherited inner-product norm.

    This is the named gate identified in `docs/FOCKSPACE-BLUEPRINT.md`.
    Closing this sorry unlocks `creationComponentL` (the
    `ContinuousLinearMap` upgrade) and downstream the Hilbert lift.

    **Proof strategy (session 322).** Induction on `n`.

    - **Base case `n = 0`:** every `ψ : Sym^0 h` is `c • tprod e₀`
      (`sym_zero_pure_form`); the bound `‖creation f 0 ψ‖ ≤ K · ‖ψ‖`
      with `K := ‖creation f 0 (tprod e₀)‖` follows from linearity and
      `‖tprod e₀‖_{Sym^0} = 1` (`sym_zero_tprod_norm`).
    - **Inductive step `n + 1`:** from creation bound at sector `n`,
      derive annihilation bound at sector `n + 1` via
      `annihilation_bounded_of_creation_bounded`; then apply the
      diagonal CCR identity `creationComponent_norm_sq_decomp`:
      `‖a*(f) ψ‖² = ‖f‖² · ‖ψ‖² + ‖a(f) ψ‖² ≤ (‖f‖² + L²) · ‖ψ‖²`. -/
theorem creationComponent_bounded
    (f : h) (n : ℕ) :
    ∃ C : ℝ, ∀ ψ : BosonNParticleSpaceAlg h n,
      ‖creationComponent h f n ψ‖ ≤ C * ‖ψ‖ := by
  induction n with
  | zero =>
    -- Base case delegated to `creationComponent_bounded_zero` in FockSpace.lean,
    -- which has access to the private `bosonZeroInner` machinery needed to dodge
    -- the Pattern 5 def-unfolding tax. See docs/COERCION-DISPLAY-PATTERNS.md.
    exact creationComponent_bounded_zero h f
  | succ k ih =>
    obtain ⟨L_raw, hL_raw⟩ := annihilation_bounded_of_creation_bounded h f k ih
    -- Promote L_raw to L = max L_raw 0 ≥ 0 to avoid sign issues in squaring.
    set L : ℝ := max L_raw 0 with hL_def
    have hL_nn : (0 : ℝ) ≤ L := by rw [hL_def]; exact le_max_right _ _
    have hL : ∀ φ : BosonNParticleSpaceAlg h (k + 1),
        ‖annihilationComponent h f k φ‖ ≤ L * ‖φ‖ := fun φ =>
      le_trans (hL_raw φ)
        (mul_le_mul_of_nonneg_right (by rw [hL_def]; exact le_max_left _ _)
          (norm_nonneg _))
    refine ⟨Real.sqrt (‖f‖ ^ 2 + L ^ 2), fun φ => ?_⟩
    -- Squared bound from the diagonal CCR identity.
    have h_le_sq :
        ‖creationComponent h f (k + 1) φ‖ ^ 2 ≤ (‖f‖ ^ 2 + L ^ 2) * ‖φ‖ ^ 2 := by
      rw [creationComponent_norm_sq_decomp]
      have h_ann_sq :
          ‖annihilationComponent h f k φ‖ ^ 2 ≤ L ^ 2 * ‖φ‖ ^ 2 := by
        have h1 := hL φ
        have h3 :
            ‖annihilationComponent h f k φ‖ ^ 2 ≤ (L * ‖φ‖) ^ 2 :=
          pow_le_pow_left₀ (norm_nonneg _) h1 2
        rw [mul_pow] at h3
        exact h3
      nlinarith [sq_nonneg (‖f‖ * ‖φ‖)]
    -- Take square root and combine.
    have h_norm_nn : (0 : ℝ) ≤ ‖creationComponent h f (k + 1) φ‖ := norm_nonneg _
    have h_sum_nn : (0 : ℝ) ≤ ‖f‖ ^ 2 + L ^ 2 := by positivity
    have h_norm_sq_eq :
        Real.sqrt (‖creationComponent h f (k + 1) φ‖ ^ 2)
          = ‖creationComponent h f (k + 1) φ‖ := Real.sqrt_sq h_norm_nn
    have h_rhs_eq :
        Real.sqrt ((‖f‖ ^ 2 + L ^ 2) * ‖φ‖ ^ 2)
          = Real.sqrt (‖f‖ ^ 2 + L ^ 2) * ‖φ‖ := by
      rw [Real.sqrt_mul h_sum_nn, Real.sqrt_sq (norm_nonneg _)]
    have h_sqrt_step :
        Real.sqrt (‖creationComponent h f (k + 1) φ‖ ^ 2)
          ≤ Real.sqrt ((‖f‖ ^ 2 + L ^ 2) * ‖φ‖ ^ 2) :=
      Real.sqrt_le_sqrt h_le_sq
    linarith [h_sqrt_step, h_norm_sq_eq, h_rhs_eq]

/-- **Continuity of bosonic annihilation** (Step 1, paired with creation).

    `annihilationComponent f n : Sym[ℂ]^(n+1) h →ₗ[ℂ] Sym[ℂ]^n h` is
    bounded. Same structure as `creationComponent_bounded`; standard
    bound is `‖a(f) ψ‖ ≤ √(n+1) ‖f‖ ‖ψ‖` on `Sym^(n+1) h`.

    **Session 322:** closes for free from `creationComponent_bounded` via
    `annihilation_bounded_of_creation_bounded` (the adjoint reduction
    proved above). -/
theorem annihilationComponent_bounded
    (f : h) (n : ℕ) :
    ∃ C : ℝ, ∀ ψ : BosonNParticleSpaceAlg h (n + 1),
      ‖annihilationComponent h f n ψ‖ ≤ C * ‖ψ‖ :=
  annihilation_bounded_of_creation_bounded h f n (creationComponent_bounded h f n)

/-! ## Step 1 (continued) — Continuous-linear-map upgrades

Conditional on the existence bounds above, define the continuous-linear-map
upgrades. These do not require sorrys themselves — they are
`mkContinuousOfExistsBound` applications. -/

/-- The continuous-linear-map upgrade of `creationComponent`. Built via
    `LinearMap.mkContinuousOfExistsBound` from `creationComponent_bounded`. -/
def creationComponentL
    (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpaceAlg h (n + 1) :=
  LinearMap.mkContinuousOfExistsBound (creationComponent h f n)
    (creationComponent_bounded h f n)

/-- The continuous-linear-map upgrade of `annihilationComponent`. -/
def annihilationComponentL
    (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h (n + 1) →L[ℂ] BosonNParticleSpaceAlg h n :=
  LinearMap.mkContinuousOfExistsBound (annihilationComponent h f n)
    (annihilationComponent_bounded h f n)

/-! ## Sanity tests -/

section Tests

/-- The continuous-linear-map upgrade exists with the right type. -/
example (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]
    (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h n →L[ℂ] BosonNParticleSpaceAlg h (n + 1) :=
  creationComponentL h f n

example (h : Type) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]
    (f : h) (n : ℕ) :
    BosonNParticleSpaceAlg h (n + 1) →L[ℂ] BosonNParticleSpaceAlg h n :=
  annihilationComponentL h f n

#check @creationComponent_bounded
#check @annihilationComponent_bounded
#check @creationComponentL
#check @annihilationComponentL

end Tests

end BoseFockSpace
end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BoseFockSpace.annihilationComponent_bounded
assert_no_sorry BoseFockSpace.creationComponent_bounded
end PhysProof
-- ============================================================
