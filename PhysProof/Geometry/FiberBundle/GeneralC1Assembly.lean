/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: general_c1_assembly
label: The general C1 identification, proved
phase: 2
difficulty: hard
blockedBy: plaquette_model, bracket_extraction, derivative_extraction
desc: road-002 U6b-general-c1 — the road's target claim, closed. For EVERY C1 planar connection the holonomy around the boundary of a square of side eps, based at the origin, is 1 - eps^2 * F(0,0) + o(eps^2), with F the full field strength: derivative half and commutator half. The route is the one the road named and every step of it was already landed; this module is the chaining. Five pieces, each driven below eta/5 times eps^2 - the plaquette-vs-model remainder (the three-level prodErr2 budget, shown cubic on [0,1]), the first-order sum (sq_firstOrder_sum then firstOrderTerm_extraction), the four Dyson terms against L^2+U^2 (norm_dysonPair_sub_sq_le twice), the bracket (bracket_extraction), and the six transverse-difference leftovers (sqLR_small, sqUB_small). The collapse identity secondOrder_model_collapses_star is the hinge between the third piece and the fifth.
relevance: This is the first time the tree states and proves the plaquette-curvature identification for a connection whose field strength genuinely carries its derivative half. The constant case (U6a) closed by an exact exponential identity that has no analogue here. Both non-degeneracy witnesses now ride the general theorem rather than their own proofs: the constant family, and sqrtShear - the counterexample whose eps^(5/2) deviation refuted the road's original cubic rate and which therefore CAN break a false rate.
diffRationale: Hard. Mechanically it is norm bookkeeping over landed lemmas, but the five error budgets have to be driven simultaneously by one delta, the three-level product budget has to be shown cubic through a monotonicity-then-scaling argument, and one landed hypothesis had to be weakened first - the pairing lemma demanded its coefficient difference globally, and a transverse difference is only small on the window.
ref: road-2026-08-26-002 U6b-general-c1; PlaquetteModel.lean norm_plaquette_sub_model_le (s899 U6b-vii); SecondOrderTransport.lean secondOrder_model_collapses_star + norm_dysonPair_sub_sq_le (s897/s898); DerivativeExtraction.lean firstOrderTerm_extraction (s888 U4); BracketExtraction.lean bracket_extraction (s898 U6b-vi)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The general C1 identification, proved

`Identification.GeneralC1Identification P` says: for every `η > 0` there is a
`δ > 0` such that on every square of side `ε ≤ δ`, and for every choice of the
four edge transports,

    ‖plaquette − (1 − ε²•F(0,0))‖ ≤ η·ε²

This module proves it for every `PlanarConnectionC1`.

## The five pieces

Write `L, U, R, B` for the four signed edge integrals and `Q_•` for the four
Dyson terms. `norm_plaquette_sub_model_le` (U6b-vii) reduces the plaquette to

    1 + (L+U+R+B) + ((ΣQ) + cross(L,U,R,B))

and then nothing about the differential equations is needed again. The rest is
five bounds, each driven below `η/5·ε²` by one `δ`:

1. **the model remainder** — the three-level `prodErr2` budget, shown `O(ε³)`;
2. **the first-order sum** — `sq_firstOrder_sum` turns `L+U+R+B` into
   `firstOrderTerm ε ε`, which `firstOrderTerm_extraction` identifies as
   `ε²•(∂₂A₁ − ∂₁A₂)(0,0) + o(ε²)`: the derivative half of `F`;
3. **the Dyson sum** — `norm_dysonPair_sub_sq_le` twice, pairing each edge
   with the OPPOSITE one, gives `ΣQ ≈ L² + U²`;
4. **the bracket** — `secondOrder_model_collapses_star` turns `L² + U² + cross`
   into `⁅R,B⁆` plus leftovers, and `bracket_extraction` identifies `⁅R,B⁆` as
   `ε²•⁅A₂,A₁⁆(0,0) + o(ε²)`: the commutator half of `F`;
5. **the leftovers** — six terms, each carrying a transverse difference
   (`L+R` or `U+B`), each `o(ε)` against an `O(ε)` partner.

The two halves meet exactly: `⁅A₂,A₁⁆ = −(A₁A₂ − A₂A₁)` and
`(∂₂A₁ − ∂₁A₂) = −(∂₁A₂ − ∂₂A₁)`, so their sum is `−F` and the target is
`1 − ε²•F`.

## What had to be weakened first

`norm_dysonPair_sub_sq_le` as landed at s898 demanded
`∀ t, ‖A t − A' t‖ ≤ D` — globally. The `A, A'` a rectangle hands it are the
same component at two values of the transverse coordinate, and their
difference is small only ON THE WINDOW: a bounded, jointly continuous field
need not be uniformly continuous on the line. The three lemmas only ever used
the bound on `[0,T]`, so the hypothesis was weakened to match; no call site
outside that chain existed.
-/

import PhysProof.Geometry.FiberBundle.PlaquetteModel
import PhysProof.Geometry.FiberBundle.DerivativeExtraction
import PhysProof.Geometry.FiberBundle.CubicRateRefuted
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift

open Set Identification SecondOrder

/-! ## §1 — the product budget is cubic

`prodErr2`'s ten terms each carry at least three factors of `ε` at the
intended scaling (`m = O(ε)`, `q = O(ε²)`, `r = O(ε³)`); on `[0,1]` the higher
powers are absorbed into the cubic one. Three nested applications then bound
`plaquetteErr` itself. -/

namespace SecondOrder

/-- The coefficient one `prodErr2` step produces at the intended scaling. -/
def cubicCoeff (ρA μA κA ρB μB κB : ℝ) : ℝ :=
  ρB + ρA + μA * κB + κA * μB + μA * ρB + κA * ρB + ρA * μB
    + ρA * κB + κA * κB + ρA * ρB

theorem cubicCoeff_nonneg {ρA μA κA ρB μB κB : ℝ}
    (hρA : 0 ≤ ρA) (hμA : 0 ≤ μA) (hκA : 0 ≤ κA)
    (hρB : 0 ≤ ρB) (hμB : 0 ≤ μB) (hκB : 0 ≤ κB) :
    0 ≤ cubicCoeff ρA μA κA ρB μB κB := by
  rw [cubicCoeff]; positivity

/-- `prodErr2` is monotone in each argument, on nonnegative data. -/
theorem prodErr2_mono {rA mA qA rB mB qB rA' mA' qA' rB' mB' qB' : ℝ}
    (h0rA : 0 ≤ rA) (h0mA : 0 ≤ mA) (h0qA : 0 ≤ qA)
    (h0rB : 0 ≤ rB) (h0mB : 0 ≤ mB) (h0qB : 0 ≤ qB)
    (hrA : rA ≤ rA') (hmA : mA ≤ mA') (hqA : qA ≤ qA')
    (hrB : rB ≤ rB') (hmB : mB ≤ mB') (hqB : qB ≤ qB') :
    prodErr2 rA mA qA rB mB qB ≤ prodErr2 rA' mA' qA' rB' mB' qB' := by
  have h0rA' : 0 ≤ rA' := h0rA.trans hrA
  have h0mA' : 0 ≤ mA' := h0mA.trans hmA
  have h0qA' : 0 ≤ qA' := h0qA.trans hqA
  have h0rB' : 0 ≤ rB' := h0rB.trans hrB
  have h0mB' : 0 ≤ mB' := h0mB.trans hmB
  have h0qB' : 0 ≤ qB' := h0qB.trans hqB
  rw [prodErr2, prodErr2]
  gcongr <;> assumption

theorem prodErr2_nonneg {rA mA qA rB mB qB : ℝ}
    (h0rA : 0 ≤ rA) (h0mA : 0 ≤ mA) (h0qA : 0 ≤ qA)
    (h0rB : 0 ≤ rB) (h0mB : 0 ≤ mB) (h0qB : 0 ≤ qB) :
    0 ≤ prodErr2 rA mA qA rB mB qB := by
  rw [prodErr2]; positivity

/-- **One product step is cubic.** Every term of `prodErr2` carries at least
three factors of `ε`; on `[0,1]` the quartic, quintic and sextic ones are
below the cubic. -/
theorem prodErr2_le_cubic {ρA μA κA ρB μB κB ε : ℝ}
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (hρA : 0 ≤ ρA) (hμA : 0 ≤ μA) (hκA : 0 ≤ κA)
    (hρB : 0 ≤ ρB) (hμB : 0 ≤ μB) (hκB : 0 ≤ κB) :
    prodErr2 (ρA * ε ^ 3) (μA * ε) (κA * ε ^ 2)
        (ρB * ε ^ 3) (μB * ε) (κB * ε ^ 2)
      ≤ cubicCoeff ρA μA κA ρB μB κB * ε ^ 3 := by
  have h4 : ε ^ 4 ≤ ε ^ 3 := pow_le_pow_of_le_one hε0 hε1 (by norm_num)
  have h5 : ε ^ 5 ≤ ε ^ 3 := pow_le_pow_of_le_one hε0 hε1 (by norm_num)
  have h6 : ε ^ 6 ≤ ε ^ 3 := pow_le_pow_of_le_one hε0 hε1 (by norm_num)
  calc prodErr2 (ρA * ε ^ 3) (μA * ε) (κA * ε ^ 2)
          (ρB * ε ^ 3) (μB * ε) (κB * ε ^ 2)
      = ρB * ε ^ 3 + ρA * ε ^ 3 + (μA * κB) * ε ^ 3 + (κA * μB) * ε ^ 3
        + (μA * ρB) * ε ^ 4 + (κA * ρB) * ε ^ 5 + (ρA * μB) * ε ^ 4
        + (ρA * κB) * ε ^ 5 + (κA * κB) * ε ^ 4 + (ρA * ρB) * ε ^ 6 := by
        rw [prodErr2]; ring
    _ ≤ ρB * ε ^ 3 + ρA * ε ^ 3 + (μA * κB) * ε ^ 3 + (κA * μB) * ε ^ 3
        + (μA * ρB) * ε ^ 3 + (κA * ρB) * ε ^ 3 + (ρA * μB) * ε ^ 3
        + (ρA * κB) * ε ^ 3 + (κA * κB) * ε ^ 3 + (ρA * ρB) * ε ^ 3 := by
        gcongr
    _ = cubicCoeff ρA μA κA ρB μB κB * ε ^ 3 := by rw [cubicCoeff]; ring

end SecondOrder

namespace PlanarConnection

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- **The plaquette budget is `O(ε³)`.** Three nested `prodErr2` steps, each
bounded by `prodErr2_le_cubic` after the level's `m` and `q` are put into
scaled form. The constant is explicit but not sharp — all that is used
downstream is that it does not depend on `ε`. -/
theorem exists_plaquetteErr_bound (N b : ℝ) (hN : 0 ≤ N) (hb : 0 ≤ b) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ ε : ℝ, 0 ≤ ε → ε ≤ 1 →
      plaquetteErr N b ε ≤ K * ε ^ 3 := by
  set ρ : ℝ := b ^ 3 * (N * Real.exp b) with hρdef
  have hρ : 0 ≤ ρ := by rw [hρdef]; positivity
  have hb2 : (0 : ℝ) ≤ b ^ 2 := by positivity
  set C₁ : ℝ := SecondOrder.cubicCoeff ρ b (b ^ 2) ρ b (b ^ 2) with hC₁def
  have hC₁ : 0 ≤ C₁ := by
    rw [hC₁def]; exact SecondOrder.cubicCoeff_nonneg hρ hb hb2 hρ hb hb2
  set C₂ : ℝ := SecondOrder.cubicCoeff C₁ (2 * b) (3 * b ^ 2) ρ b (b ^ 2)
    with hC₂def
  have hC₂ : 0 ≤ C₂ := by
    rw [hC₂def]
    exact SecondOrder.cubicCoeff_nonneg hC₁ (by linarith) (by positivity)
      hρ hb hb2
  set C₃ : ℝ := SecondOrder.cubicCoeff C₂ (3 * b) (6 * b ^ 2) ρ b (b ^ 2)
    with hC₃def
  have hC₃ : 0 ≤ C₃ := by
    rw [hC₃def]
    exact SecondOrder.cubicCoeff_nonneg hC₂ (by linarith) (by positivity)
      hρ hb hb2
  refine ⟨C₃, hC₃, fun ε hε0 hε1 => ?_⟩
  have hε3 : (0 : ℝ) ≤ ε ^ 3 := by positivity
  have hε2 : (0 : ℝ) ≤ ε ^ 2 := by positivity
  -- the level-0 remainder, with `exp (b·ε) ≤ exp b`
  have hr₀ : b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3 ≤ ρ * ε ^ 3 := by
    rw [hρdef]
    have hexp : Real.exp (b * ε) ≤ Real.exp b :=
      Real.exp_le_exp.mpr (by nlinarith)
    have : b ^ 3 * (N * Real.exp (b * ε)) ≤ b ^ 3 * (N * Real.exp b) := by
      have h3 : (0 : ℝ) ≤ b ^ 3 := by positivity
      exact mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_left hexp hN) h3
    exact mul_le_mul_of_nonneg_right this hε3
  have hr₀nn : (0 : ℝ) ≤ b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3 := by positivity
  have hm₀nn : (0 : ℝ) ≤ b * ε := by positivity
  have hq₀nn : (0 : ℝ) ≤ b ^ 2 * ε ^ 2 := by positivity
  -- level 1
  have hlev1 :
      prodErr2 (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε) (b ^ 2 * ε ^ 2)
          (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε) (b ^ 2 * ε ^ 2)
        ≤ C₁ * ε ^ 3 := by
    refine le_trans (SecondOrder.prodErr2_mono hr₀nn hm₀nn hq₀nn hr₀nn hm₀nn
      hq₀nn hr₀ le_rfl le_rfl hr₀ le_rfl le_rfl) ?_
    rw [hC₁def]
    exact SecondOrder.prodErr2_le_cubic hε0 hε1 hρ hb hb2 hρ hb hb2
  have hlev1nn :
      (0 : ℝ) ≤ prodErr2 (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε)
        (b ^ 2 * ε ^ 2) (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε)
        (b ^ 2 * ε ^ 2) :=
    SecondOrder.prodErr2_nonneg hr₀nn hm₀nn hq₀nn hr₀nn hm₀nn hq₀nn
  -- level 2
  have hm₁ : b * ε + b * ε ≤ (2 * b) * ε := le_of_eq (by ring)
  have hq₁ : b ^ 2 * ε ^ 2 + b ^ 2 * ε ^ 2 + b * ε * (b * ε)
      ≤ (3 * b ^ 2) * ε ^ 2 := le_of_eq (by ring)
  have hm₁nn : (0 : ℝ) ≤ b * ε + b * ε := by positivity
  have hq₁nn : (0 : ℝ) ≤ b ^ 2 * ε ^ 2 + b ^ 2 * ε ^ 2 + b * ε * (b * ε) := by
    positivity
  have hlev2 :
      prodErr2
          (prodErr2 (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε)
            (b ^ 2 * ε ^ 2) (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε)
            (b ^ 2 * ε ^ 2))
          (b * ε + b * ε)
          (b ^ 2 * ε ^ 2 + b ^ 2 * ε ^ 2 + b * ε * (b * ε))
          (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε) (b ^ 2 * ε ^ 2)
        ≤ C₂ * ε ^ 3 := by
    refine le_trans (SecondOrder.prodErr2_mono hlev1nn hm₁nn hq₁nn hr₀nn hm₀nn
      hq₀nn hlev1 hm₁ hq₁ hr₀ le_rfl le_rfl) ?_
    rw [hC₂def]
    exact SecondOrder.prodErr2_le_cubic hε0 hε1 hC₁ (by linarith)
      (by positivity) hρ hb hb2
  have hlev2nn := SecondOrder.prodErr2_nonneg hlev1nn hm₁nn hq₁nn hr₀nn hm₀nn
    hq₀nn
  -- level 3
  have hm₂ : b * ε + b * ε + b * ε ≤ (3 * b) * ε := le_of_eq (by ring)
  have hq₂ : b ^ 2 * ε ^ 2 + b ^ 2 * ε ^ 2 + b * ε * (b * ε) + b ^ 2 * ε ^ 2
      + (b * ε + b * ε) * (b * ε) ≤ (6 * b ^ 2) * ε ^ 2 := le_of_eq (by ring)
  have hm₂nn : (0 : ℝ) ≤ b * ε + b * ε + b * ε := by positivity
  have hq₂nn : (0 : ℝ) ≤ b ^ 2 * ε ^ 2 + b ^ 2 * ε ^ 2 + b * ε * (b * ε)
      + b ^ 2 * ε ^ 2 + (b * ε + b * ε) * (b * ε) := by positivity
  rw [plaquetteErr]
  refine le_trans (SecondOrder.prodErr2_mono hlev2nn hm₂nn hq₂nn hr₀nn hm₀nn
    hq₀nn hlev2 hm₂ hq₂ hr₀ le_rfl le_rfl) ?_
  rw [hC₃def]
  exact SecondOrder.prodErr2_le_cubic hε0 hε1 hC₂ (by linarith)
    (by positivity) hρ hb hb2

end PlanarConnection

/-! ## §2 — two size helpers -/

section Helpers

variable {𝔸 : Type*} [NormedRing 𝔸]

theorem norm_mul_le_of {p q : 𝔸} {mp mq : ℝ} (hp : ‖p‖ ≤ mp) (hq : ‖q‖ ≤ mq) :
    ‖p * q‖ ≤ mp * mq :=
  (norm_mul_le p q).trans
    (mul_le_mul hp hq (norm_nonneg q) ((norm_nonneg p).trans hp))

theorem norm_lie_le_of {p q : 𝔸} {mp mq : ℝ} (hp : ‖p‖ ≤ mp) (hq : ‖q‖ ≤ mq) :
    ‖⁅p, q⁆‖ ≤ 2 * (mp * mq) := by
  rw [Ring.lie_def]
  calc ‖p * q - q * p‖ ≤ ‖p * q‖ + ‖q * p‖ := norm_sub_le _ _
    _ ≤ mp * mq + mq * mp :=
        add_le_add (norm_mul_le_of hp hq) (norm_mul_le_of hq hp)
    _ = 2 * (mp * mq) := by ring

end Helpers

/-! ## §3 — the identification -/

namespace PlanarConnectionC1

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] [NormedStarGroup 𝔸]

/-- **The general C1 identification (road-002 U6b), proved.**

For every `PlanarConnectionC1` the holonomy around `∂([0,ε]²)` based at the
origin is `1 − ε²•F(0,0) + o(ε²)`, with `F` the full field strength.

The five error budgets are driven simultaneously by one `δ`; each piece is
held below `η/5·ε²`. See the module docstring for the map. -/
theorem generalC1_identification (P : PlanarConnectionC1 𝔸) :
    Identification.GeneralC1Identification P := by
  classical
  intro η hη
  set P₀ : PlanarConnection 𝔸 := P.toPlanarConnection with hP₀
  set b : ℝ := (P₀.bd : ℝ) with hbdef
  have hbnn : 0 ≤ b := by rw [hbdef]; exact P₀.bd.coe_nonneg
  have hbd₁ : ∀ s t, ‖P₀.A₁ s t‖ ≤ b := by
    intro s t; rw [hbdef, ← coe_nnnorm, NNReal.coe_le_coe]; exact P₀.bd₁ s t
  have hbd₂ : ∀ s t, ‖P₀.A₂ s t‖ ≤ b := by
    intro s t; rw [hbdef, ← coe_nnnorm, NNReal.coe_le_coe]; exact P₀.bd₂ s t
  obtain ⟨K, hKnn, hK⟩ :=
    PlanarConnection.exists_plaquetteErr_bound ‖(1 : 𝔸)‖ b (norm_nonneg _) hbnn
  -- the five tolerances
  set θ : ℝ := min 1 (η / (5 * (8 * b + 3))) with hθdef
  have hθpos : 0 < θ := by
    rw [hθdef]; exact lt_min one_pos (by positivity)
  have hθ1 : θ ≤ 1 := min_le_left _ _
  have hθb : θ * (8 * b + 3) ≤ η / 5 := by
    have h : θ ≤ η / (5 * (8 * b + 3)) := by rw [hθdef]; exact min_le_right _ _
    have hpos : (0 : ℝ) < 8 * b + 3 := by linarith
    have hid : (η / (5 * (8 * b + 3))) * (8 * b + 3) = η / 5 := by
      field_simp
    exact (mul_le_mul_of_nonneg_right h (by linarith)).trans (le_of_eq hid)
  set θ' : ℝ := η / (5 * (4 * b + 1)) with hθ'def
  have hθ'pos : 0 < θ' := by rw [hθ'def]; positivity
  have hθ'b : 4 * b * θ' ≤ η / 5 := by
    have hpos : (0 : ℝ) < 4 * b + 1 := by linarith
    have hcnn : (0 : ℝ) ≤ η / (5 * (4 * b + 1)) :=
      le_of_lt (div_pos hη (by positivity))
    have hid : (4 * b + 1) * (η / (5 * (4 * b + 1))) = η / 5 := by
      field_simp
    calc 4 * b * θ' = 4 * b * (η / (5 * (4 * b + 1))) := by rw [hθ'def]
      _ ≤ (4 * b + 1) * (η / (5 * (4 * b + 1))) :=
          mul_le_mul_of_nonneg_right (by linarith) hcnn
      _ = η / 5 := hid
  -- the moduli
  obtain ⟨δ₁, hδ₁, hLR⟩ := P₀.sqLR_small hθpos
  obtain ⟨δ₂, hδ₂, hUB⟩ := P₀.sqUB_small hθpos
  obtain ⟨δ₃, hδ₃, hbr⟩ :=
    P₀.bracket_extraction (div_pos hη (by norm_num : (0 : ℝ) < 5))
  obtain ⟨δ₄, hδ₄, hfo⟩ :=
    P.firstOrderTerm_extraction (div_pos hη (by norm_num : (0 : ℝ) < 5))
  obtain ⟨δ₅, hδ₅, hm₂⟩ :=
    PlanarConnection.corner_modulus (g := P₀.A₂) P₀.cont₂ (half_pos hθ'pos)
  obtain ⟨δ₆, hδ₆, hm₁⟩ :=
    PlanarConnection.corner_modulus (g := P₀.A₁) P₀.cont₁ (half_pos hθ'pos)
  set δ : ℝ := min (min (min δ₁ δ₂) (min δ₃ δ₄)) (min (min δ₅ δ₆)
    (min 1 (η / (5 * (K + 1))))) with hδdef
  have hδpos : 0 < δ := by
    rw [hδdef]
    exact lt_min (lt_min (lt_min hδ₁ hδ₂) (lt_min hδ₃ hδ₄))
      (lt_min (lt_min hδ₅ hδ₆) (lt_min one_pos (by positivity)))
  refine ⟨δ, hδpos, ?_⟩
  intro ε hε0 hεδ gb gr gt gl hgb hgr hgt hgl
  have hd₁ : ε ≤ δ₁ := hεδ.trans (le_trans (min_le_left _ _)
    (le_trans (min_le_left _ _) (min_le_left _ _)))
  have hd₂ : ε ≤ δ₂ := hεδ.trans (le_trans (min_le_left _ _)
    (le_trans (min_le_left _ _) (min_le_right _ _)))
  have hd₃ : ε ≤ δ₃ := hεδ.trans (le_trans (min_le_left _ _)
    (le_trans (min_le_right _ _) (min_le_left _ _)))
  have hd₄ : ε ≤ δ₄ := hεδ.trans (le_trans (min_le_left _ _)
    (le_trans (min_le_right _ _) (min_le_right _ _)))
  have hd₅ : ε ≤ δ₅ := hεδ.trans (le_trans (min_le_right _ _)
    (le_trans (min_le_left _ _) (min_le_left _ _)))
  have hd₆ : ε ≤ δ₆ := hεδ.trans (le_trans (min_le_right _ _)
    (le_trans (min_le_left _ _) (min_le_right _ _)))
  have hε1 : ε ≤ 1 := hεδ.trans (le_trans (min_le_right _ _)
    (le_trans (min_le_right _ _) (min_le_left _ _)))
  have hεK : ε ≤ η / (5 * (K + 1)) := hεδ.trans (le_trans (min_le_right _ _)
    (le_trans (min_le_right _ _) (min_le_right _ _)))
  have hε2 : (0 : ℝ) ≤ ε ^ 2 := by positivity
  -- the four edges, as admissible coefficients
  obtain ⟨hbB, hbC, hbA⟩ := P₀.bottom_admissible
  obtain ⟨hrB, hrC, hrA⟩ := P₀.right_admissible ε
  obtain ⟨htB, htC, htA⟩ := P₀.top_admissible ε
  obtain ⟨hlB, hlC, hlA⟩ := P₀.left_admissible
  have coe : ∀ {f : ℝ → 𝔸}, (∀ u, ‖f u‖₊ ≤ P₀.bd) → ∀ u, ‖f u‖ ≤ b := by
    intro f h u
    rw [hbdef, ← coe_nnnorm, NNReal.coe_le_coe]
    exact h u
  have hbN := coe hbB
  have hrN := coe hrB
  have htN := coe htB
  have hlN := coe hlB
  have hbεnn : (0 : ℝ) ≤ b * ε := by positivity
  have hθεnn : (0 : ℝ) ≤ θ * ε := by positivity
  -- the four first-order sizes
  have hLb : ‖P₀.sqL ε‖ ≤ b * ε := by
    rw [PlanarConnection.sqL, hbdef]; exact P₀.norm_edge_le_bd hlN hε0
  have hUb : ‖P₀.sqU ε‖ ≤ b * ε := by
    rw [PlanarConnection.sqU, hbdef]; exact P₀.norm_edge_le_bd htN hε0
  have hRb : ‖P₀.sqR ε‖ ≤ b * ε := by
    rw [PlanarConnection.sqR, norm_neg, hbdef]; exact P₀.norm_edge_le_bd hrN hε0
  have hBb : ‖P₀.sqB ε‖ ≤ b * ε := by
    rw [PlanarConnection.sqB, norm_neg, hbdef]; exact P₀.norm_edge_le_bd hbN hε0
  -- the two transverse differences
  have hlam : ‖P₀.sqL ε + P₀.sqR ε‖ ≤ θ * ε := hLR ε hε0 hd₁
  have hmu : ‖P₀.sqU ε + P₀.sqB ε‖ ≤ θ * ε := hUB ε hε0 hd₂
  /- ### piece 1 — the plaquette against the model -/
  have hbudget : PlanarConnection.plaquetteErr ‖(1 : 𝔸)‖ b ε ≤ η / 5 * ε ^ 2 := by
    refine (hK ε hε0 hε1).trans ?_
    have hcnn : (0 : ℝ) ≤ η / (5 * (K + 1)) := le_of_lt (div_pos hη (by positivity))
    have hid : (K + 1) * (η / (5 * (K + 1))) = η / 5 := by field_simp
    have hKε : K * ε ≤ η / 5 :=
      (mul_le_mul_of_nonneg_left hεK hKnn).trans
        ((mul_le_mul_of_nonneg_right (by linarith : K ≤ K + 1) hcnn).trans
          (le_of_eq hid))
    calc K * ε ^ 3 = K * ε * ε ^ 2 := by ring
      _ ≤ η / 5 * ε ^ 2 := mul_le_mul_of_nonneg_right hKε hε2
  have hPiece1 : ‖star (gl ε) * star (gt ε) * gr ε * gb ε
      - (1 + (P₀.sqL ε + P₀.sqU ε + P₀.sqR ε + P₀.sqB ε)
        + ((P₀.sqQL ε + P₀.sqQU ε + P₀.sqQR ε + P₀.sqQB ε)
          + (P₀.sqL ε * P₀.sqU ε + P₀.sqL ε * P₀.sqR ε + P₀.sqL ε * P₀.sqB ε
            + P₀.sqU ε * P₀.sqR ε + P₀.sqU ε * P₀.sqB ε
            + P₀.sqR ε * P₀.sqB ε)))‖ ≤ η / 5 * ε ^ 2 :=
    (P₀.norm_plaquette_sub_model_le hε0 hgb hgr hgt hgl).trans hbudget
  /- ### piece 2 — the first-order sum is the derivative half -/
  have hPiece2 : ‖(P₀.sqL ε + P₀.sqU ε + P₀.sqR ε + P₀.sqB ε)
      - ε ^ 2 • (P.d₂A₁ 0 0 - P.d₁A₂ 0 0)‖ ≤ η / 5 * ε ^ 2 := by
    have h := hfo ε ε hε0 hd₄ hε0 hd₄
    rw [P₀.sq_firstOrder_sum ε]
    have hsq : ε * ε = ε ^ 2 := by ring
    rw [hsq] at h
    exact h
  /- ### piece 3 — the Dyson sum against the two starred squares -/
  have hD₂ : ∀ t ∈ Icc (0 : ℝ) ε, ‖P₀.left t - P₀.right ε t‖ ≤ θ' := by
    intro t ht
    have ht' : |t| ≤ δ₅ := by
      rw [abs_of_nonneg ht.1]; exact ht.2.trans hd₅
    have h0 : ‖P₀.A₂ 0 t - P₀.A₂ 0 0‖ ≤ θ' / 2 :=
      hm₂ 0 t (by simpa using hδ₅.le) ht'
    have h1 : ‖P₀.A₂ ε t - P₀.A₂ 0 0‖ ≤ θ' / 2 :=
      hm₂ ε t (by rw [abs_of_nonneg hε0]; exact hd₅) ht'
    have hsplit : P₀.left t - P₀.right ε t
        = (P₀.A₂ 0 t - P₀.A₂ 0 0) - (P₀.A₂ ε t - P₀.A₂ 0 0) := by
      simp only [PlanarConnection.left, PlanarConnection.right]; abel
    rw [hsplit]
    refine (norm_sub_le _ _).trans ?_
    linarith
  have hD₁ : ∀ t ∈ Icc (0 : ℝ) ε, ‖P₀.top ε t - P₀.bottom t‖ ≤ θ' := by
    intro t ht
    have ht' : |t| ≤ δ₆ := by
      rw [abs_of_nonneg ht.1]; exact ht.2.trans hd₆
    have h0 : ‖P₀.A₁ t ε - P₀.A₁ 0 0‖ ≤ θ' / 2 :=
      hm₁ t ε ht' (by rw [abs_of_nonneg hε0]; exact hd₆)
    have h1 : ‖P₀.A₁ t 0 - P₀.A₁ 0 0‖ ≤ θ' / 2 :=
      hm₁ t 0 ht' (by simpa using hδ₆.le)
    have hsplit : P₀.top ε t - P₀.bottom t
        = (P₀.A₁ t ε - P₀.A₁ 0 0) - (P₀.A₁ t 0 - P₀.A₁ 0 0) := by
      simp only [PlanarConnection.top, PlanarConnection.bottom]; abel
    rw [hsplit]
    refine (norm_sub_le _ _).trans ?_
    linarith
  have hpairL : ‖P₀.sqQL ε + P₀.sqQR ε - P₀.sqL ε * P₀.sqL ε‖
      ≤ (b + b) * θ' * ε ^ 2 := by
    rw [PlanarConnection.sqQL, PlanarConnection.sqQR, PlanarConnection.sqL]
    exact norm_dysonPair_sub_sq_le hε0 hlC hrC hlN hrN hD₂
  have hpairU : ‖P₀.sqQU ε + P₀.sqQB ε - P₀.sqU ε * P₀.sqU ε‖
      ≤ (b + b) * θ' * ε ^ 2 := by
    rw [PlanarConnection.sqQU, PlanarConnection.sqQB, PlanarConnection.sqU]
    exact norm_dysonPair_sub_sq_le hε0 htC hbC htN hbN hD₁
  have hPiece3 : ‖(P₀.sqQL ε + P₀.sqQU ε + P₀.sqQR ε + P₀.sqQB ε)
      - (P₀.sqL ε * P₀.sqL ε + P₀.sqU ε * P₀.sqU ε)‖ ≤ η / 5 * ε ^ 2 := by
    have hsplit : (P₀.sqQL ε + P₀.sqQU ε + P₀.sqQR ε + P₀.sqQB ε)
        - (P₀.sqL ε * P₀.sqL ε + P₀.sqU ε * P₀.sqU ε)
        = (P₀.sqQL ε + P₀.sqQR ε - P₀.sqL ε * P₀.sqL ε)
          + (P₀.sqQU ε + P₀.sqQB ε - P₀.sqU ε * P₀.sqU ε) := by abel
    rw [hsplit]
    refine (norm_add_le _ _).trans ?_
    refine (add_le_add hpairL hpairU).trans ?_
    have hcollect : (b + b) * θ' * ε ^ 2 + (b + b) * θ' * ε ^ 2
        = (4 * b * θ') * ε ^ 2 := by ring
    rw [hcollect]
    exact mul_le_mul_of_nonneg_right hθ'b hε2
  /- ### piece 4 — the bracket is the commutator half -/
  have hPiece4 : ‖⁅P₀.sqR ε, P₀.sqB ε⁆
      - ε ^ 2 • ⁅P₀.A₂ 0 0, P₀.A₁ 0 0⁆‖ ≤ η / 5 * ε ^ 2 := by
    have h := hbr ε ε hε0 hd₃ hε0 hd₃
    have hsq : ε * ε = ε ^ 2 := by ring
    rw [hsq] at h
    have hRB : ⁅P₀.sqR ε, P₀.sqB ε⁆
        = ⁅∫ τ in (0 : ℝ)..ε, P₀.A₂ ε τ, ∫ σ in (0 : ℝ)..ε, P₀.A₁ σ 0⁆ := by
      rw [PlanarConnection.sqR, PlanarConnection.sqB]
      simp only [PlanarConnection.right, PlanarConnection.bottom,
        Ring.lie_def]
      noncomm_ring
    rw [hRB]
    exact h
  /- ### piece 5 — the six transverse-difference leftovers -/
  have hPiece5 : ‖(⁅P₀.sqU ε + P₀.sqB ε, P₀.sqR ε⁆
        + (P₀.sqL ε + P₀.sqR ε) * (P₀.sqU ε + P₀.sqB ε)
        + (P₀.sqL ε + P₀.sqR ε) * P₀.sqR ε
        + (P₀.sqU ε + P₀.sqB ε) * P₀.sqB ε)
      + (((P₀.sqL ε + P₀.sqR ε) * P₀.sqL ε
            + P₀.sqL ε * (P₀.sqL ε + P₀.sqR ε)
            - (P₀.sqL ε + P₀.sqR ε) * (P₀.sqL ε + P₀.sqR ε))
          + ((P₀.sqU ε + P₀.sqB ε) * P₀.sqU ε
            + P₀.sqU ε * (P₀.sqU ε + P₀.sqB ε)
            - (P₀.sqU ε + P₀.sqB ε) * (P₀.sqU ε + P₀.sqB ε)))‖
      ≤ η / 5 * ε ^ 2 := by
    have hbnd : ‖(⁅P₀.sqU ε + P₀.sqB ε, P₀.sqR ε⁆
          + (P₀.sqL ε + P₀.sqR ε) * (P₀.sqU ε + P₀.sqB ε)
          + (P₀.sqL ε + P₀.sqR ε) * P₀.sqR ε
          + (P₀.sqU ε + P₀.sqB ε) * P₀.sqB ε)
        + (((P₀.sqL ε + P₀.sqR ε) * P₀.sqL ε
              + P₀.sqL ε * (P₀.sqL ε + P₀.sqR ε)
              - (P₀.sqL ε + P₀.sqR ε) * (P₀.sqL ε + P₀.sqR ε))
            + ((P₀.sqU ε + P₀.sqB ε) * P₀.sqU ε
              + P₀.sqU ε * (P₀.sqU ε + P₀.sqB ε)
              - (P₀.sqU ε + P₀.sqB ε) * (P₀.sqU ε + P₀.sqB ε)))‖
        ≤ (2 * ((θ * ε) * (b * ε)) + (θ * ε) * (θ * ε)
            + (θ * ε) * (b * ε) + (θ * ε) * (b * ε))
          + (((θ * ε) * (b * ε) + (b * ε) * (θ * ε) + (θ * ε) * (θ * ε))
            + ((θ * ε) * (b * ε) + (b * ε) * (θ * ε) + (θ * ε) * (θ * ε))) := by
      refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
      · refine (norm_add_le _ _).trans (add_le_add ?_ (norm_mul_le_of hmu hBb))
        refine (norm_add_le _ _).trans (add_le_add ?_ (norm_mul_le_of hlam hRb))
        exact (norm_add_le _ _).trans
          (add_le_add (norm_lie_le_of hmu hRb) (norm_mul_le_of hlam hmu))
      · refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
        · refine (norm_sub_le _ _).trans (add_le_add ?_ (norm_mul_le_of hlam hlam))
          exact (norm_add_le _ _).trans
            (add_le_add (norm_mul_le_of hlam hLb) (norm_mul_le_of hLb hlam))
        · refine (norm_sub_le _ _).trans (add_le_add ?_ (norm_mul_le_of hmu hmu))
          exact (norm_add_le _ _).trans
            (add_le_add (norm_mul_le_of hmu hUb) (norm_mul_le_of hUb hmu))
    refine hbnd.trans ?_
    have hcollect : (2 * ((θ * ε) * (b * ε)) + (θ * ε) * (θ * ε)
          + (θ * ε) * (b * ε) + (θ * ε) * (b * ε))
        + (((θ * ε) * (b * ε) + (b * ε) * (θ * ε) + (θ * ε) * (θ * ε))
          + ((θ * ε) * (b * ε) + (b * ε) * (θ * ε) + (θ * ε) * (θ * ε)))
        = (8 * θ * b + 3 * θ ^ 2) * ε ^ 2 := by ring
    rw [hcollect]
    refine mul_le_mul_of_nonneg_right ?_ hε2
    have hsq : 3 * θ ^ 2 ≤ 3 * θ := by nlinarith [hθpos.le, hθ1]
    calc 8 * θ * b + 3 * θ ^ 2 ≤ 8 * θ * b + 3 * θ := by linarith
      _ = θ * (8 * b + 3) := by ring
      _ ≤ η / 5 := hθb
  /- ### the two halves of `F` meet exactly -/
  have hinner : ⁅P₀.A₂ 0 0, P₀.A₁ 0 0⁆
      + (P.d₂A₁ 0 0 - P.d₁A₂ 0 0) + P.F 0 0 = 0 := by
    have hF : P.F 0 0 = P.d₁A₂ 0 0 - P.d₂A₁ 0 0
        + (P₀.A₁ 0 0 * P₀.A₂ 0 0 - P₀.A₂ 0 0 * P₀.A₁ 0 0) := rfl
    rw [hF, Ring.lie_def]
    abel
  have hF0 : ε ^ 2 • ⁅P₀.A₂ 0 0, P₀.A₁ 0 0⁆
      + ε ^ 2 • (P.d₂A₁ 0 0 - P.d₁A₂ 0 0) + ε ^ 2 • P.F 0 0 = 0 := by
    rw [← smul_add, ← smul_add, hinner, smul_zero]
  have hcol := secondOrder_model_collapses_star (P₀.sqL ε) (P₀.sqU ε)
    (P₀.sqR ε) (P₀.sqB ε)
  have hcol' : ⁅P₀.sqR ε, P₀.sqB ε⁆
      + ((⁅P₀.sqU ε + P₀.sqB ε, P₀.sqR ε⁆
          + (P₀.sqL ε + P₀.sqR ε) * (P₀.sqU ε + P₀.sqB ε)
          + (P₀.sqL ε + P₀.sqR ε) * P₀.sqR ε
          + (P₀.sqU ε + P₀.sqB ε) * P₀.sqB ε)
        + (((P₀.sqL ε + P₀.sqR ε) * P₀.sqL ε
              + P₀.sqL ε * (P₀.sqL ε + P₀.sqR ε)
              - (P₀.sqL ε + P₀.sqR ε) * (P₀.sqL ε + P₀.sqR ε))
            + ((P₀.sqU ε + P₀.sqB ε) * P₀.sqU ε
              + P₀.sqU ε * (P₀.sqU ε + P₀.sqB ε)
              - (P₀.sqU ε + P₀.sqB ε) * (P₀.sqU ε + P₀.sqB ε))))
      = (P₀.sqL ε * P₀.sqL ε + P₀.sqU ε * P₀.sqU ε)
        + (P₀.sqL ε * P₀.sqU ε + P₀.sqL ε * P₀.sqR ε + P₀.sqL ε * P₀.sqB ε
          + P₀.sqU ε * P₀.sqR ε + P₀.sqU ε * P₀.sqB ε
          + P₀.sqR ε * P₀.sqB ε) := by
    linear_combination (norm := abel) -hcol
  /- ### the assembly -/
  have hkey : star (gl ε) * star (gt ε) * gr ε * gb ε - (1 - ε ^ 2 • P.F 0 0)
      = (star (gl ε) * star (gt ε) * gr ε * gb ε
          - (1 + (P₀.sqL ε + P₀.sqU ε + P₀.sqR ε + P₀.sqB ε)
            + ((P₀.sqQL ε + P₀.sqQU ε + P₀.sqQR ε + P₀.sqQB ε)
              + (P₀.sqL ε * P₀.sqU ε + P₀.sqL ε * P₀.sqR ε
                + P₀.sqL ε * P₀.sqB ε + P₀.sqU ε * P₀.sqR ε
                + P₀.sqU ε * P₀.sqB ε + P₀.sqR ε * P₀.sqB ε))))
        + ((P₀.sqL ε + P₀.sqU ε + P₀.sqR ε + P₀.sqB ε)
            - ε ^ 2 • (P.d₂A₁ 0 0 - P.d₁A₂ 0 0))
        + ((P₀.sqQL ε + P₀.sqQU ε + P₀.sqQR ε + P₀.sqQB ε)
            - (P₀.sqL ε * P₀.sqL ε + P₀.sqU ε * P₀.sqU ε))
        + (⁅P₀.sqR ε, P₀.sqB ε⁆ - ε ^ 2 • ⁅P₀.A₂ 0 0, P₀.A₁ 0 0⁆)
        + ((⁅P₀.sqU ε + P₀.sqB ε, P₀.sqR ε⁆
              + (P₀.sqL ε + P₀.sqR ε) * (P₀.sqU ε + P₀.sqB ε)
              + (P₀.sqL ε + P₀.sqR ε) * P₀.sqR ε
              + (P₀.sqU ε + P₀.sqB ε) * P₀.sqB ε)
            + (((P₀.sqL ε + P₀.sqR ε) * P₀.sqL ε
                  + P₀.sqL ε * (P₀.sqL ε + P₀.sqR ε)
                  - (P₀.sqL ε + P₀.sqR ε) * (P₀.sqL ε + P₀.sqR ε))
                + ((P₀.sqU ε + P₀.sqB ε) * P₀.sqU ε
                  + P₀.sqU ε * (P₀.sqU ε + P₀.sqB ε)
                  - (P₀.sqU ε + P₀.sqB ε) * (P₀.sqU ε + P₀.sqB ε)))) := by
    linear_combination (norm := abel) hF0 - hcol'
  rw [hkey]
  have hsum : η / 5 * ε ^ 2 + η / 5 * ε ^ 2 + η / 5 * ε ^ 2 + η / 5 * ε ^ 2
      + η / 5 * ε ^ 2 = η * ε ^ 2 := by ring
  refine le_trans ?_ (le_of_eq hsum)
  refine (norm_add_le _ _).trans (add_le_add ?_ hPiece5)
  refine (norm_add_le _ _).trans (add_le_add ?_ hPiece4)
  refine (norm_add_le _ _).trans (add_le_add ?_ hPiece3)
  exact (norm_add_le _ _).trans (add_le_add hPiece1 hPiece2)

end PlanarConnectionC1

/-! ## §4 — the two instantiation checks

The road's verify-by asks for `GeneralC1Identification` instantiated, and it
names the witness the instantiation has to survive. Not `sinShear`: that
connection is `C^∞`, its deviation is `O(ε⁴)`, and it satisfies even the
REFUTED `K·ε³` form comfortably — so it cannot detect a false rate. The
witness is `sqrtShear`, whose `ε^{5/2}` deviation refutes the cubic rate
(`Identification.cubic_rate_refuted`) and which therefore *can* break the
claim. A witness that cannot fail is not evidence.

Both instances below were separate proofs before this module; they are now
corollaries of one theorem. -/

section Instances

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] [NormedStarGroup 𝔸]

/-- **The constant family, as a corollary.** `Identification.constPlanarC1_generalC1Identification`
(s899) proved this along the exact constant-case route, through
`norm_rectHolonomy_sub_fieldStrength_le`. It now also follows from the general
theorem — the two routes agreeing is the consistency check between them. -/
theorem constPlanarC1_identification_via_general (a c : 𝔸)
    (ha : star a = -a) (hc : star c = -c) :
    Identification.GeneralC1Identification (constPlanarC1 a c ha hc) :=
  PlanarConnectionC1.generalC1_identification _

end Instances

/-- **The counterexample witness, as a corollary.** `sqrtShear` separates the
two rates exactly: it refutes `K·ε³` and satisfies `o(ε²)`. That the general
theorem covers it is the mutation standard applied to a statement — the check
that the s899 rate correction was neither too strong nor too weak. -/
theorem sqrtShear_identification_via_general :
    Identification.GeneralC1Identification Identification.sqrtShear :=
  PlanarConnectionC1.generalC1_identification _

-- Type-check verification (Core Principle 6)
#check @SecondOrder.prodErr2_le_cubic
#check @PlanarConnection.exists_plaquetteErr_bound
#check @PlanarConnectionC1.generalC1_identification
#check @sqrtShear_identification_via_general

-- Inline probe (Core Principle 6): the identification's target at a flat
-- connection is bare `1` — the field strength is zero, so the plaquette
-- deviation is `o(ε²)` with no leading term at all.
example (a c : Quaternion ℝ) (ha : star a = -a) (hc : star c = -c) :
    (constPlanarC1 a c ha hc).F 0 0 = a * c - c * a :=
  constPlanarC1_F a c ha hc 0 0

end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift
assert_no_sorry SecondOrder.prodErr2_le_cubic
assert_no_sorry PlanarConnection.exists_plaquetteErr_bound
assert_no_sorry PlanarConnectionC1.generalC1_identification
assert_no_sorry constPlanarC1_identification_via_general
assert_no_sorry sqrtShear_identification_via_general
end PhysProof.UnitaryBundleLift
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift
assert_pure_kernel SecondOrder.prodErr2_le_cubic
assert_pure_kernel PlanarConnection.exists_plaquetteErr_bound
assert_pure_kernel PlanarConnectionC1.generalC1_identification
assert_pure_kernel constPlanarC1_identification_via_general
assert_pure_kernel sqrtShear_identification_via_general
end PhysProof.UnitaryBundleLift
-- ============================================================
