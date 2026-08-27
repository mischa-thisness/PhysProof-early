/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: derivative_extraction
label: The derivative extraction from the first-order term
phase: 2
difficulty: hard
blocks:
blockedBy: planar_connection_c1
desc: road-002 U4 — firstOrderTerm(S,T) = S·T·(∂₂A₁ − ∂₁A₂)(0,0) + o(S·T), proved in the honest ε-δ box form. The s877 bound only ESTIMATES the transverse differences (‖firstOrderTerm‖ ≤ 2L·S·T says the term is O(area)); this unit converts them into the derivative half of F: per-slice FTC (A₁(σ,T) − A₁(σ,0) = ∫₀ᵀ ∂₂A₁, kernel-checked via integral_eq_sub_of_hasDerivAt) plus the modulus of continuity of the partials at the corner. Required the U2 structure amendment landed with this unit: PlanarConnectionC1 as first landed carried only differentiability witnesses — "differentiable", not C1 — and the extraction genuinely needs the joint continuity fields (FTC integrability + the corner modulus), the session's third statement-grade finding. Consistency: exact 0 on constPlanarC1 (s877 agreement); the sine-shear witness extracts coefficient c ≠ 0 at quatI.
relevance: The derivative half of the −ε²·F identification (road-002's target): F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂], and this theorem is what pins ∂₂A₁ − ∂₁A₂ as the leading coefficient of the tower's own firstOrderTerm. Together with U3's exact commutator expansion, both halves of F are now extracted from proved objects.
diffRationale: Hard — the two symmetric halves each need slice-FTC inside a pointwise bound inside an outer interval bound, and the statement had to be corrected structurally (the C1 amendment) before it was provable at all.
ref: road-2026-08-26-002 U4; PlanarConnectionC1.lean (amended s888); UnitaryBundleLift.lean norm_firstOrderTerm_le (s877)
integrity: 100
findings: 1
contagion: 0
auditDate: 2026-08-26
---
# The derivative extraction: `firstOrderTerm = S·T·(∂₂A₁ − ∂₁A₂)(0,0) + o(S·T)`

The s877 four-edge cancellation bounds `firstOrderTerm` by `O(S·T)`.
This module identifies the coefficient: in the ε-δ box form,

`‖firstOrderTerm(S,T) − (S·T) • (∂₂A₁ − ∂₁A₂)(0,0)‖ ≤ ε·S·T`

for all `0 ≤ S,T ≤ δ(ε)`. The proof is per-slice FTC (each transverse
difference IS the integral of the corresponding partial) plus the joint
continuity of the partials at the corner — which is exactly why the C1
structure needed its s888 amendment: differentiability alone provides
neither the FTC integrability nor the corner modulus.
-/

import PhysProof.Geometry.FiberBundle.PlanarConnectionC1
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift

open MeasureTheory intervalIntegral Set

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

namespace PlanarConnectionC1

variable (P : PlanarConnectionC1 𝔸)

/-- **Per-slice FTC in the second variable**: the transverse difference of
`A₁` IS the integral of `∂₂A₁` along the slice. -/
theorem slice_A₁ (σ T : ℝ) :
    P.toPlanarConnection.A₁ σ T - P.toPlanarConnection.A₁ σ 0
      = ∫ t in (0 : ℝ)..T, P.d₂A₁ σ t := by
  have hcont : Continuous fun t => P.d₂A₁ σ t :=
    P.contd₂A₁.comp (continuous_const.prodMk continuous_id)
  exact (integral_eq_sub_of_hasDerivAt (fun t _ => P.hd₂A₁ σ t)
    (hcont.intervalIntegrable 0 T)).symm

/-- **Per-slice FTC in the first variable**: the transverse difference of
`A₂` IS the integral of `∂₁A₂` along the slice. -/
theorem slice_A₂ (τ S : ℝ) :
    P.toPlanarConnection.A₂ S τ - P.toPlanarConnection.A₂ 0 τ
      = ∫ s in (0 : ℝ)..S, P.d₁A₂ s τ := by
  have hcont : Continuous fun s => P.d₁A₂ s τ :=
    P.contd₁A₂.comp (continuous_id.prodMk continuous_const)
  exact (integral_eq_sub_of_hasDerivAt (fun s _ => P.hd₁A₂ s τ)
    (hcont.intervalIntegrable 0 S)).symm

/-- The ε-δ modulus of a jointly continuous two-variable function at the
corner, on the closed box. -/
private theorem modulus {g : ℝ → ℝ → 𝔸} (hg : Continuous (Function.uncurry g))
    {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ x t : ℝ, |x| ≤ δ → |t| ≤ δ → ‖g x t - g 0 0‖ ≤ ε := by
  obtain ⟨δ₀, hδ₀, h⟩ :=
    Metric.continuousAt_iff.mp (hg.continuousAt (x := ((0 : ℝ), (0 : ℝ)))) ε hε
  refine ⟨δ₀ / 2, by positivity, fun x t hx ht => ?_⟩
  have hdist : dist ((x, t) : ℝ × ℝ) ((0 : ℝ), (0 : ℝ)) < δ₀ := by
    rw [Prod.dist_eq]
    apply max_lt
    · rw [Real.dist_eq, sub_zero]
      exact lt_of_le_of_lt hx (by linarith)
    · rw [Real.dist_eq, sub_zero]
      exact lt_of_le_of_lt ht (by linarith)
  have hlt := h hdist
  rw [dist_eq_norm] at hlt
  exact hlt.le

/-- **The derivative extraction** (road-002 U4): the first-order term of
the rectangle holonomy has leading coefficient `(∂₂A₁ − ∂₁A₂)(0,0)` in
the area, with the `o(S·T)` remainder in the honest ε-δ box form. The
s877 bound says `firstOrderTerm = O(S·T)`; this theorem says WHICH
multiple of `S·T` it is. -/
theorem firstOrderTerm_extraction {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ S T : ℝ, 0 ≤ S → S ≤ δ → 0 ≤ T → T ≤ δ →
      ‖P.toPlanarConnection.firstOrderTerm S T
          - (S * T) • (P.d₂A₁ 0 0 - P.d₁A₂ 0 0)‖ ≤ ε * (S * T) := by
  obtain ⟨δ₁, hδ₁, hmod₁⟩ := modulus P.contd₂A₁ (half_pos hε)
  obtain ⟨δ₂, hδ₂, hmod₂⟩ := modulus P.contd₁A₂ (half_pos hε)
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, fun S T hS hSδ hT hTδ => ?_⟩
  have hSδ₁ : S ≤ δ₁ := hSδ.trans (min_le_left _ _)
  have hSδ₂ : S ≤ δ₂ := hSδ.trans (min_le_right _ _)
  have hTδ₁ : T ≤ δ₁ := hTδ.trans (min_le_left _ _)
  have hTδ₂ : T ≤ δ₂ := hTδ.trans (min_le_right _ _)
  -- Half 1: the A₁ integral concentrates on (S·T) • ∂₂A₁(0,0).
  have half1 : ‖(∫ σ in (0 : ℝ)..S,
        (P.toPlanarConnection.A₁ σ T - P.toPlanarConnection.A₁ σ 0))
      - (S * T) • P.d₂A₁ 0 0‖ ≤ ε / 2 * (S * T) := by
    have hpt : ∀ σ : ℝ, 0 ≤ σ → σ ≤ δ₁ →
        ‖(P.toPlanarConnection.A₁ σ T - P.toPlanarConnection.A₁ σ 0)
            - T • P.d₂A₁ 0 0‖ ≤ ε / 2 * T := by
      intro σ hσ0 hσδ
      rw [P.slice_A₁ σ T]
      have hconst : T • P.d₂A₁ 0 0 = ∫ _t in (0 : ℝ)..T, P.d₂A₁ 0 0 := by
        rw [intervalIntegral.integral_const, sub_zero]
      have hint : IntervalIntegrable (fun t => P.d₂A₁ σ t) volume 0 T :=
        (P.contd₂A₁.comp (continuous_const.prodMk continuous_id)
          : Continuous fun t => P.d₂A₁ σ t).intervalIntegrable 0 T
      rw [hconst, ← integral_sub hint (intervalIntegrable_const)]
      have hb := norm_integral_le_of_norm_le_const (C := ε / 2)
        (f := fun t => P.d₂A₁ σ t - P.d₂A₁ 0 0) (a := (0 : ℝ)) (b := T)
        (fun t htI => by
          rw [uIoc_of_le hT] at htI
          exact hmod₁ σ t (by rw [abs_of_nonneg hσ0]; exact hσδ)
            (by rw [abs_of_nonneg htI.1.le]; exact htI.2.trans hTδ₁))
      rw [sub_zero, abs_of_nonneg hT] at hb
      exact hb
    have hint_out : IntervalIntegrable
        (fun σ => P.toPlanarConnection.A₁ σ T - P.toPlanarConnection.A₁ σ 0)
        volume 0 S :=
      ((P.toPlanarConnection.cont₁.comp (continuous_id.prodMk continuous_const)
          : Continuous fun σ => P.toPlanarConnection.A₁ σ T).sub
        (P.toPlanarConnection.cont₁.comp (continuous_id.prodMk continuous_const)
          : Continuous fun σ => P.toPlanarConnection.A₁ σ 0)).intervalIntegrable
        0 S
    have hconst2 : (S * T) • P.d₂A₁ 0 0
        = ∫ _σ in (0 : ℝ)..S, T • P.d₂A₁ 0 0 := by
      rw [intervalIntegral.integral_const, sub_zero, smul_smul]
    rw [hconst2, ← integral_sub hint_out (intervalIntegrable_const)]
    have hb := norm_integral_le_of_norm_le_const (C := ε / 2 * T)
      (f := fun σ => (P.toPlanarConnection.A₁ σ T
        - P.toPlanarConnection.A₁ σ 0) - T • P.d₂A₁ 0 0)
      (a := (0 : ℝ)) (b := S)
      (fun σ hσI => by
        rw [uIoc_of_le hS] at hσI
        exact hpt σ hσI.1.le (hσI.2.trans hSδ₁))
    rw [sub_zero, abs_of_nonneg hS] at hb
    calc ‖∫ σ in (0 : ℝ)..S, ((P.toPlanarConnection.A₁ σ T
            - P.toPlanarConnection.A₁ σ 0) - T • P.d₂A₁ 0 0)‖
        ≤ ε / 2 * T * S := hb
      _ = ε / 2 * (S * T) := by ring
  -- Half 2: the A₂ integral concentrates on (S·T) • ∂₁A₂(0,0).
  have half2 : ‖(∫ τ in (0 : ℝ)..T,
        (P.toPlanarConnection.A₂ S τ - P.toPlanarConnection.A₂ 0 τ))
      - (S * T) • P.d₁A₂ 0 0‖ ≤ ε / 2 * (S * T) := by
    have hpt : ∀ τ : ℝ, 0 ≤ τ → τ ≤ δ₂ →
        ‖(P.toPlanarConnection.A₂ S τ - P.toPlanarConnection.A₂ 0 τ)
            - S • P.d₁A₂ 0 0‖ ≤ ε / 2 * S := by
      intro τ hτ0 hτδ
      rw [P.slice_A₂ τ S]
      have hconst : S • P.d₁A₂ 0 0 = ∫ _s in (0 : ℝ)..S, P.d₁A₂ 0 0 := by
        rw [intervalIntegral.integral_const, sub_zero]
      have hint : IntervalIntegrable (fun s => P.d₁A₂ s τ) volume 0 S :=
        (P.contd₁A₂.comp (continuous_id.prodMk continuous_const)
          : Continuous fun s => P.d₁A₂ s τ).intervalIntegrable 0 S
      rw [hconst, ← integral_sub hint (intervalIntegrable_const)]
      have hb := norm_integral_le_of_norm_le_const (C := ε / 2)
        (f := fun s => P.d₁A₂ s τ - P.d₁A₂ 0 0) (a := (0 : ℝ)) (b := S)
        (fun s hsI => by
          rw [uIoc_of_le hS] at hsI
          exact hmod₂ s τ (by rw [abs_of_nonneg hsI.1.le]; exact hsI.2.trans hSδ₂)
            (by rw [abs_of_nonneg hτ0]; exact hτδ))
      rw [sub_zero, abs_of_nonneg hS] at hb
      exact hb
    have hint_out : IntervalIntegrable
        (fun τ => P.toPlanarConnection.A₂ S τ - P.toPlanarConnection.A₂ 0 τ)
        volume 0 T :=
      ((P.toPlanarConnection.cont₂.comp (continuous_const.prodMk continuous_id)
          : Continuous fun τ => P.toPlanarConnection.A₂ S τ).sub
        (P.toPlanarConnection.cont₂.comp (continuous_const.prodMk continuous_id)
          : Continuous fun τ => P.toPlanarConnection.A₂ 0 τ)).intervalIntegrable
        0 T
    have hconst2 : (S * T) • P.d₁A₂ 0 0
        = ∫ _τ in (0 : ℝ)..T, S • P.d₁A₂ 0 0 := by
      rw [intervalIntegral.integral_const, sub_zero, smul_smul, mul_comm]
    rw [hconst2, ← integral_sub hint_out (intervalIntegrable_const)]
    have hb := norm_integral_le_of_norm_le_const (C := ε / 2 * S)
      (f := fun τ => (P.toPlanarConnection.A₂ S τ
        - P.toPlanarConnection.A₂ 0 τ) - S • P.d₁A₂ 0 0)
      (a := (0 : ℝ)) (b := T)
      (fun τ hτI => by
        rw [uIoc_of_le hT] at hτI
        exact hpt τ hτI.1.le (hτI.2.trans hTδ₂))
    rw [sub_zero, abs_of_nonneg hT] at hb
    calc ‖∫ τ in (0 : ℝ)..T, ((P.toPlanarConnection.A₂ S τ
            - P.toPlanarConnection.A₂ 0 τ) - S • P.d₁A₂ 0 0)‖
        ≤ ε / 2 * S * T := hb
      _ = ε / 2 * (S * T) := by ring
  -- Combine: firstOrderTerm − (S·T)•(∂₂A₁ − ∂₁A₂) splits into the halves.
  have hexpand : P.toPlanarConnection.firstOrderTerm S T
        - (S * T) • (P.d₂A₁ 0 0 - P.d₁A₂ 0 0)
      = ((∫ σ in (0 : ℝ)..S, (P.toPlanarConnection.A₁ σ T
            - P.toPlanarConnection.A₁ σ 0)) - (S * T) • P.d₂A₁ 0 0)
        - ((∫ τ in (0 : ℝ)..T, (P.toPlanarConnection.A₂ S τ
            - P.toPlanarConnection.A₂ 0 τ)) - (S * T) • P.d₁A₂ 0 0) := by
    simp only [PlanarConnection.firstOrderTerm, smul_sub]
    abel
  rw [hexpand]
  calc ‖_ - _‖ ≤ _ + _ := norm_sub_le _ _
    _ ≤ ε / 2 * (S * T) + ε / 2 * (S * T) := add_le_add half1 half2
    _ = ε * (S * T) := by ring

end PlanarConnectionC1

/-- **Consistency with s877/s886**: on the constant connection the
extraction is EXACT — the first-order term is `0` and so is the extracted
coefficient. -/
theorem constPlanarC1_extraction_exact (a b : 𝔸) (ha : star a = -a)
    (hb : star b = -b) (S T : ℝ) :
    (constPlanarC1 a b ha hb).toPlanarConnection.firstOrderTerm S T
      - (S * T) • ((constPlanarC1 a b ha hb).d₂A₁ 0 0
          - (constPlanarC1 a b ha hb).d₁A₂ 0 0) = 0 := by
  rw [show (constPlanarC1 a b ha hb).toPlanarConnection
      = PlanarConnection.constPlanar a b ha hb from rfl,
    PlanarConnection.constPlanar_firstOrderTerm]
  simp [constPlanarC1]

/-- **The non-constant witness extracts a nonzero coefficient**: for the
sine shear the extracted derivative coefficient is `c` itself
(`∂₂A₁(0,0) = cos(0)•c = c`, `∂₁A₂ = 0`). -/
theorem sinShear_extraction_coeff (c : 𝔸) (hc : star c = -c) :
    (sinShear c hc).d₂A₁ 0 0 - (sinShear c hc).d₁A₂ 0 0 = c := by
  simp [sinShear]

/-- The quaternion instance of the witness: the extracted coefficient is
`quatI ≠ 0`, so `firstOrderTerm_extraction` is not vacuously about
connections with vanishing derivative half. -/
theorem sinShear_quat_extraction_ne_zero :
    (sinShear quatI star_quatI).d₂A₁ 0 0
      - (sinShear quatI star_quatI).d₁A₂ 0 0 ≠ 0 := by
  rw [sinShear_extraction_coeff]
  intro h
  have hnorm := norm_quatI
  rw [h, norm_zero] at hnorm
  norm_num at hnorm

-- Type-check verification (Core Principle 6)
#check @PlanarConnectionC1.slice_A₁
#check @PlanarConnectionC1.slice_A₂
#check @PlanarConnectionC1.firstOrderTerm_extraction
#check @constPlanarC1_extraction_exact
#check @sinShear_quat_extraction_ne_zero

end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift
assert_no_sorry PlanarConnectionC1.slice_A₁
assert_no_sorry PlanarConnectionC1.slice_A₂
assert_no_sorry PlanarConnectionC1.firstOrderTerm_extraction
assert_no_sorry constPlanarC1_extraction_exact
assert_no_sorry sinShear_quat_extraction_ne_zero
end PhysProof.UnitaryBundleLift
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift
assert_pure_kernel PlanarConnectionC1.slice_A₁
assert_pure_kernel PlanarConnectionC1.slice_A₂
assert_pure_kernel PlanarConnectionC1.firstOrderTerm_extraction
assert_pure_kernel constPlanarC1_extraction_exact
assert_pure_kernel sinShear_quat_extraction_ne_zero
end PhysProof.UnitaryBundleLift
-- ============================================================
