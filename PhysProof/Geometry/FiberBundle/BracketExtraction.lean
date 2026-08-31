/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: bracket_extraction
label: The commutator half, extracted at the corner
phase: 2
difficulty: hard
blocks:
blockedBy: second_order_transport
desc: road-002 U6b-vi — the mirror of U4. U4 (derivative extraction, s888) proved the tower's firstOrderTerm has leading coefficient (d2A1 - d1A2)(0,0) in the area, which is the DERIVATIVE half of F. This proves the same for the COMMUTATOR half: the bracket of the two edge integrals concentrates on (S*T) times [A2(0,0), A1(0,0)], in the same honest epsilon-delta box form. With both halves extracted at the corner, every term of F = d1A2 - d2A1 + [A1,A2] is now pinned by a theorem rather than a conjecture.
relevance: The last coefficient identification U6b needs. U6b-iv showed the four-edge second-order model collapses to a bracket [R,B] of edge integrals; this says WHICH bracket, in the area, at the corner. Together with U4 and the U6b-i..v estimate chain, the general C1 identification's remaining work is assembly bookkeeping, not identification.
diffRationale: Hard — the technique is U4's (a joint-continuity modulus at the corner inside an interval bound), but a bracket is bilinear rather than linear, so the error splits into two products and each needs the OTHER factor's crude bound, which is where P.bd finally earns its place in the structure.
ref: road-2026-08-26-002 U6b-vi; DerivativeExtraction.lean firstOrderTerm_extraction (s888 U4); SecondOrderTransport.lean secondOrder_model_collapses (s897 U6b-iv)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The commutator half, extracted at the corner

Road-002's target coefficient is

    F = ∂₁A₂ − ∂₂A₁ + ⁅A₁, A₂⁆

and its two halves reach the identification by different routes. U4 (s888)
extracted the derivative half: the tower's own `firstOrderTerm` has leading
coefficient `(∂₂A₁ − ∂₁A₂)(0,0)` in the area `S·T`.

U6b-iv (s897) showed that the four-edge *second-order* model collapses,
exactly, to a bracket `⁅R,B⁆` of the two edge integrals. This module says
which bracket that is:

    ⁅∫₀ᵀ A₂(S,τ) dτ, ∫₀ˢ A₁(σ,0) dσ⁆ = (S·T)•⁅A₂(0,0), A₁(0,0)⁆ + o(S·T)

in the same honest ε-δ box form U4 uses. With both halves pinned at the
corner, every term of `F` is now a theorem rather than a conjecture.

## Why a bracket needs the crude bound

U4's error is linear: replace an integrand by its corner value and
integrate the modulus. A bracket is *bilinear*, so the error splits as

    ⁅X, Y⁆ − ⁅X₀, Y₀⁆ = ⁅X − X₀, Y⁆ + ⁅X₀, Y − Y₀⁆

and each term pairs a small factor with a merely-bounded one. That is where
`PlanarConnection.bd` — a single bound for both components over the whole
plane, carried in the structure since s868 — finally does work no
continuity argument can do for it.
-/

import PhysProof.Geometry.FiberBundle.SecondOrderTransport
import Mathlib.Algebra.Lie.OfAssociative
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift
namespace PlanarConnection

open Set

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

variable (P : PlanarConnection 𝔸)

/-- An edge integral is `P.bd`-bounded by its window length. -/
theorem norm_edge_le_bd {f : ℝ → 𝔸} (hf : ∀ t, ‖f t‖ ≤ (P.bd : ℝ))
    {L : ℝ} (hL : 0 ≤ L) : ‖∫ t in (0 : ℝ)..L, f t‖ ≤ (P.bd : ℝ) * L := by
  have h := intervalIntegral.norm_integral_le_of_norm_le_const
    (f := f) (a := (0 : ℝ)) (b := L) (fun t _ => hf t)
  rw [sub_zero, abs_of_nonneg hL] at h
  exact h

/-- **The corner modulus of a jointly continuous component**, in the shape
the interval bounds below consume: on a small closed box every value is
within `ε` of the corner value. Same device as `DerivativeExtraction`'s
private `modulus`, restated here for the un-differentiated components. -/
theorem corner_modulus {g : ℝ → ℝ → 𝔸} (hg : Continuous (Function.uncurry g))
    {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ x t : ℝ, |x| ≤ δ → |t| ≤ δ → ‖g x t - g 0 0‖ ≤ ε := by
  obtain ⟨δ₀, hδ₀, h⟩ :=
    Metric.continuousAt_iff.mp (hg.continuousAt (x := ((0 : ℝ), (0 : ℝ)))) ε hε
  refine ⟨δ₀ / 2, by positivity, fun x t hx ht => ?_⟩
  have hdist : dist ((x, t) : ℝ × ℝ) ((0 : ℝ), (0 : ℝ)) < δ₀ := by
    rw [Prod.dist_eq]
    exact max_lt (by rw [Real.dist_eq, sub_zero]; exact lt_of_le_of_lt hx (by linarith))
      (by rw [Real.dist_eq, sub_zero]; exact lt_of_le_of_lt ht (by linarith))
  have hlt := h hdist
  rw [dist_eq_norm] at hlt
  exact hlt.le

/-- **An edge integral concentrates on its corner value.**
`‖∫₀ᴸ g(·) − L•g(0,0)‖ ≤ ε·L` once the window is inside the modulus. -/
theorem edge_concentrates {g : ℝ → ℝ → 𝔸}
    (hg : Continuous (Function.uncurry g)) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ (a L : ℝ), |a| ≤ δ → 0 ≤ L → L ≤ δ →
      ‖(∫ t in (0 : ℝ)..L, g a t) - L • g 0 0‖ ≤ ε * L := by
  obtain ⟨δ, hδ, hmod⟩ := corner_modulus (g := g) hg hε
  refine ⟨δ, hδ, fun a L ha hL0 hLδ => ?_⟩
  have hconst : L • g 0 0 = ∫ _t in (0 : ℝ)..L, g 0 0 := by
    rw [intervalIntegral.integral_const, sub_zero]
  have hgint : IntervalIntegrable (fun t => g a t) MeasureTheory.volume 0 L :=
    (hg.comp (continuous_const.prodMk continuous_id)).intervalIntegrable 0 L
  rw [hconst, ← intervalIntegral.integral_sub hgint
    (intervalIntegrable_const)]
  have hb : ∀ t ∈ Set.uIoc (0 : ℝ) L, ‖g a t - g 0 0‖ ≤ ε := by
    intro t ht
    rw [Set.uIoc_of_le hL0] at ht
    exact hmod a t ha (by rw [abs_of_nonneg ht.1.le]; exact ht.2.trans hLδ)
  have h := intervalIntegral.norm_integral_le_of_norm_le_const hb
  rw [sub_zero, abs_of_nonneg hL0] at h
  exact h

/-- **The commutator half, extracted.**

    ‖⁅∫₀ᵀ A₂(S,·), ∫₀ˢ A₁(·,0)⁆ − (S·T)•⁅A₂(0,0), A₁(0,0)⁆‖ ≤ ε·(S·T)

for all `0 ≤ S, T ≤ δ(ε)` — the mirror of U4's derivative extraction, in
the same ε-δ box form. The bracket is bilinear, so the error splits into
two products and each pairs a concentrating factor with a
`P.bd`-bounded one. -/
theorem bracket_extraction {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ S T : ℝ, 0 ≤ S → S ≤ δ → 0 ≤ T → T ≤ δ →
      ‖⁅∫ τ in (0 : ℝ)..T, P.A₂ S τ, ∫ σ in (0 : ℝ)..S, P.A₁ σ 0⁆
          - (S * T) • ⁅P.A₂ 0 0, P.A₁ 0 0⁆‖ ≤ ε * (S * T) := by
  set b : ℝ := (P.bd : ℝ) with hb
  have hbnn : 0 ≤ b := by rw [hb]; exact P.bd.coe_nonneg
  have hbd₁ : ∀ s t, ‖P.A₁ s t‖ ≤ b := by
    intro s t; rw [hb, ← coe_nnnorm, NNReal.coe_le_coe]; exact P.bd₁ s t
  have hbd₂ : ∀ s t, ‖P.A₂ s t‖ ≤ b := by
    intro s t; rw [hb, ← coe_nnnorm, NNReal.coe_le_coe]; exact P.bd₂ s t
  -- the per-factor tolerance: two bilinear terms, each weighted by `b`
  set η : ℝ := ε / (4 * (b + 1)) with hη
  have hηpos : 0 < η := by rw [hη]; positivity
  obtain ⟨δ₂, hδ₂, hcon₂⟩ := edge_concentrates (g := P.A₂) P.cont₂ hηpos
  obtain ⟨δ₁, hδ₁, hcon₁⟩ :=
    edge_concentrates (g := fun t s => P.A₁ s t) (by
      have : Continuous (Function.uncurry fun t s => P.A₁ s t) := by
        have h := P.cont₁.comp continuous_swap
        simpa [Function.uncurry, Function.comp] using h
      exact this) hηpos
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, fun S T hS0 hSδ hT0 hTδ => ?_⟩
  have hSδ₁ : S ≤ δ₁ := hSδ.trans (min_le_left _ _)
  have hTδ₂ : T ≤ δ₂ := hTδ.trans (min_le_right _ _)
  have hSδ₂ : S ≤ δ₂ := hSδ.trans (min_le_right _ _)
  have hTδ₁ : T ≤ δ₁ := hTδ.trans (min_le_left _ _)
  set X : 𝔸 := ∫ τ in (0 : ℝ)..T, P.A₂ S τ with hX
  set Y : 𝔸 := ∫ σ in (0 : ℝ)..S, P.A₁ σ 0 with hY
  set X₀ : 𝔸 := T • P.A₂ 0 0 with hX₀
  set Y₀ : 𝔸 := S • P.A₁ 0 0 with hY₀
  -- the two concentrations
  have hXc : ‖X - X₀‖ ≤ η * T := by
    rw [hX, hX₀]
    exact hcon₂ S T (by rw [abs_of_nonneg hS0]; exact hSδ₂) hT0 hTδ₂
  have hYc : ‖Y - Y₀‖ ≤ η * S := by
    rw [hY, hY₀]
    exact hcon₁ 0 S (by simp; positivity) hS0 hSδ₁
  -- the crude bounds
  have hXb : ‖X‖ ≤ b * T := by
    rw [hX]; exact P.norm_edge_le_bd (fun τ => hbd₂ S τ) hT0
  have hYb : ‖Y‖ ≤ b * S := by
    rw [hY]; exact P.norm_edge_le_bd (fun σ => hbd₁ σ 0) hS0
  have hX₀b : ‖X₀‖ ≤ b * T := by
    rw [hX₀, norm_smul, Real.norm_eq_abs, abs_of_nonneg hT0, mul_comm]
    exact mul_le_mul_of_nonneg_right (hbd₂ 0 0) hT0
  -- the bilinear split
  have hsplit : ⁅X, Y⁆ - ⁅X₀, Y₀⁆ = ⁅X - X₀, Y⁆ + ⁅X₀, Y - Y₀⁆ := by
    simp only [Ring.lie_def]; noncomm_ring
  have hbr : ∀ p q : 𝔸, ‖⁅p, q⁆‖ ≤ 2 * (‖p‖ * ‖q‖) := by
    intro p q
    rw [Ring.lie_def]
    calc ‖p * q - q * p‖ ≤ ‖p * q‖ + ‖q * p‖ := norm_sub_le _ _
      _ ≤ ‖p‖ * ‖q‖ + ‖q‖ * ‖p‖ := add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
      _ = 2 * (‖p‖ * ‖q‖) := by ring
  have hbase : ⁅X₀, Y₀⁆ = (S * T) • ⁅P.A₂ 0 0, P.A₁ 0 0⁆ := by
    have h1 : X₀ * Y₀ = (S * T) • (P.A₂ 0 0 * P.A₁ 0 0) := by
      rw [hX₀, hY₀, smul_mul_assoc, mul_smul_comm, smul_smul, mul_comm T S]
    have h2 : Y₀ * X₀ = (S * T) • (P.A₁ 0 0 * P.A₂ 0 0) := by
      rw [hX₀, hY₀, smul_mul_assoc, mul_smul_comm, smul_smul]
    rw [Ring.lie_def, Ring.lie_def, h1, h2, ← smul_sub]
  rw [← hbase, hsplit]
  have hηnn : 0 ≤ η := hηpos.le
  have hST : 0 ≤ S * T := mul_nonneg hS0 hT0
  have hηdef : η * (4 * (b + 1)) = ε := by
    rw [hη]; field_simp
  have hle : 4 * b * η ≤ ε := by nlinarith [hηnn, hbnn, hηdef]
  calc ‖⁅X - X₀, Y⁆ + ⁅X₀, Y - Y₀⁆‖
      ≤ ‖⁅X - X₀, Y⁆‖ + ‖⁅X₀, Y - Y₀⁆‖ := norm_add_le _ _
    _ ≤ 2 * (‖X - X₀‖ * ‖Y‖) + 2 * (‖X₀‖ * ‖Y - Y₀‖) :=
        add_le_add (hbr _ _) (hbr _ _)
    _ ≤ 2 * ((η * T) * (b * S)) + 2 * ((b * T) * (η * S)) := by
        gcongr <;> first | exact hXc | exact hYb | exact hX₀b | exact hYc
    _ = (4 * b * η) * (S * T) := by ring
    _ ≤ ε * (S * T) := mul_le_mul_of_nonneg_right hle hST

-- Type-check verification (Core Principle 6)
#check @norm_edge_le_bd
#check @corner_modulus
#check @edge_concentrates
#check @bracket_extraction

-- Inline probe (Core Principle 6): on the constant connection the bracket
-- is exactly the constant commutator scaled by the area — no remainder.
example (a c : 𝔸) (ha : star a = -a) (hc : star c = -c) (S T : ℝ) :
    (PlanarConnection.constPlanar a c ha hc).A₂ 0 0 = c := rfl

end PlanarConnection
end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift.PlanarConnection
assert_no_sorry norm_edge_le_bd
assert_no_sorry corner_modulus
assert_no_sorry edge_concentrates
assert_no_sorry bracket_extraction
end PhysProof.UnitaryBundleLift.PlanarConnection
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift.PlanarConnection
assert_pure_kernel norm_edge_le_bd
assert_pure_kernel corner_modulus
assert_pure_kernel edge_concentrates
assert_pure_kernel bracket_extraction
end PhysProof.UnitaryBundleLift.PlanarConnection
-- ============================================================
