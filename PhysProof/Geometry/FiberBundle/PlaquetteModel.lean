/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: plaquette_model
label: The four-edge second-order model, assembled
phase: 2
difficulty: hard
blocks: general_c1_identification
blockedBy: second_order_product, bracket_extraction
desc: road-002 U6b-vii — the first half of the general-C1 assembly, and the seam the s898 journal named ("bound the leftovers versus assemble the model"). This is the model half. For a general PlanarConnection and any four genuine edge transports over an eps-by-eps window, the plaquette equals 1 + (sum of four first-order edge terms) + (sum of four Dyson terms + the six cross products) to within the prodErr2 tower's budget. Every input is a landed unit — U6b-i for the two forward edges, U6b-iii for the two starred ones, U6b-ii for the four-factor product, and the two crude Dyson size bounds added with this unit because prodErr2 takes them as inputs and nothing earlier produced them.
relevance: With this, what remains of the general C1 identification is arithmetic on the model, not analysis of the transports: U6b-iv collapses the second-order part to a bracket plus four transverse-difference leftovers, U4 identifies the first-order part, U6b-vi identifies the bracket. No further estimate of any g is needed.
diffRationale: Hard — mechanically it is one application of norm_mul4_sub_second_order_le, but every one of its twelve hypotheses has to be produced from the connection's admissibility data, the two forward edges arrive in a 1 - X + Q shape that has to be re-associated into 1 + X + Q, and the budget has to be stated as a closed term rather than left implicit.
ref: road-2026-08-26-002 U6b-vii; SecondOrderProduct.lean norm_mul4_sub_second_order_le (s897 U6b-ii); SecondOrderTransport.lean (s897 U6b-i/iii, s899 size bounds)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The four-edge second-order model, assembled

The general C1 identification's route has two halves. This is the first:
turn the *four transports* into a *polynomial in their edge integrals*, with
an explicit remainder. After it, nothing about the differential equations is
needed again — what remains is ring algebra on the model plus the two corner
extractions.

The model is exactly the one `SecondOrder.norm_mul4_sub_second_order_le`
produces:

    1 + (L + U + R + B) + ((Q_L + Q_U + Q_R + Q_B) + cross(L,U,R,B))

with `L, U` the two *starred* (backwards-traversed) edges — which enter with
a `+` sign and a *reversed* Dyson term — and `R, B` the two forward ones,
which enter with a `−`. That asymmetry is not cosmetic: it is where the
commutator of `F` comes from (s897 U6b-iii/iv).
-/

import PhysProof.Geometry.FiberBundle.BracketExtraction
import PhysProof.Geometry.FiberBundle.SecondOrderProduct
import PhysProof.Geometry.FiberBundle.HolonomyIdentification
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift
namespace PlanarConnection

open Set Identification SecondOrder

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] [NormedStarGroup 𝔸]

variable (P : PlanarConnection 𝔸)

/-! ## §1 — the four edge terms, at a square window -/

/-- Left edge, traversed backwards: enters with `+`. -/
noncomputable def sqL (ε : ℝ) : 𝔸 := ∫ τ in (0 : ℝ)..ε, P.left τ

/-- Top edge, traversed backwards: enters with `+`. -/
noncomputable def sqU (ε : ℝ) : 𝔸 := ∫ σ in (0 : ℝ)..ε, P.top ε σ

/-- Right edge, forwards: enters with `−`. -/
noncomputable def sqR (ε : ℝ) : 𝔸 := -∫ τ in (0 : ℝ)..ε, P.right ε τ

/-- Bottom edge, forwards: enters with `−`. -/
noncomputable def sqB (ε : ℝ) : 𝔸 := -∫ σ in (0 : ℝ)..ε, P.bottom σ

/-- Left edge's second-order term — *reversed*, because the edge is starred. -/
noncomputable def sqQL (ε : ℝ) : 𝔸 := dysonSecondRev P.left ε

/-- Top edge's second-order term — reversed, as above. -/
noncomputable def sqQU (ε : ℝ) : 𝔸 := dysonSecondRev (P.top ε) ε

/-- Right edge's second-order term. -/
noncomputable def sqQR (ε : ℝ) : 𝔸 := dysonSecond (P.right ε) ε

/-- Bottom edge's second-order term. -/
noncomputable def sqQB (ε : ℝ) : 𝔸 := dysonSecond P.bottom ε

/-- The budget: `prodErr2`'s three-step tower read at uniform per-factor data
`r = b³·(N·e^{bε})·ε³`, `m = b·ε`, `q = b²·ε²`. -/
noncomputable def plaquetteErr (N b ε : ℝ) : ℝ :=
  prodErr2
    (prodErr2
      (prodErr2 (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε) (b ^ 2 * ε ^ 2)
        (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε) (b ^ 2 * ε ^ 2))
      (b * ε + b * ε) (b ^ 2 * ε ^ 2 + b ^ 2 * ε ^ 2 + b * ε * (b * ε))
      (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε) (b ^ 2 * ε ^ 2))
    (b * ε + b * ε + b * ε)
    (b ^ 2 * ε ^ 2 + b ^ 2 * ε ^ 2 + b * ε * (b * ε) + b ^ 2 * ε ^ 2
      + (b * ε + b * ε) * (b * ε))
    (b ^ 3 * (N * Real.exp (b * ε)) * ε ^ 3) (b * ε) (b ^ 2 * ε ^ 2)

/-! ## §2 — the model -/

/-- **The plaquette, to second order.** For any four genuine edge transports
over the square `[0,ε]²`, the composite is the four-factor model of U6b-ii at
the edge data, with the `prodErr2` budget.

Nothing about the transports is needed after this: the remaining work is ring
algebra on the model (U6b-iv) plus the two corner extractions (U4, U6b-vi). -/
theorem norm_plaquette_sub_model_le {ε : ℝ} (hε : 0 ≤ ε)
    {gb gr gt gl : ℝ → 𝔸}
    (hgb : IsEdgeTransport P.bottom ε gb)
    (hgr : IsEdgeTransport (P.right ε) ε gr)
    (hgt : IsEdgeTransport (P.top ε) ε gt)
    (hgl : IsEdgeTransport P.left ε gl) :
    ‖star (gl ε) * star (gt ε) * gr ε * gb ε
        - (1 + (P.sqL ε + P.sqU ε + P.sqR ε + P.sqB ε)
          + ((P.sqQL ε + P.sqQU ε + P.sqQR ε + P.sqQB ε)
            + (P.sqL ε * P.sqU ε + P.sqL ε * P.sqR ε + P.sqL ε * P.sqB ε
              + P.sqU ε * P.sqR ε + P.sqU ε * P.sqB ε + P.sqR ε * P.sqB ε)))‖
      ≤ plaquetteErr ‖(1 : 𝔸)‖ (P.bd : ℝ) ε := by
  set b : ℝ := (P.bd : ℝ) with hbdef
  have hbnn : 0 ≤ b := by rw [hbdef]; exact P.bd.coe_nonneg
  obtain ⟨hbB, hbC, hbA⟩ := P.bottom_admissible
  obtain ⟨hrB, hrC, hrA⟩ := P.right_admissible ε
  obtain ⟨htB, htC, htA⟩ := P.top_admissible ε
  obtain ⟨hlB, hlC, hlA⟩ := P.left_admissible
  have coe : ∀ {f : ℝ → 𝔸}, (∀ u, ‖f u‖₊ ≤ P.bd) → ∀ u, ‖f u‖ ≤ b := by
    intro f h u
    rw [hbdef, ← coe_nnnorm, NNReal.coe_le_coe]
    exact h u
  have hbN := coe hbB
  have hrN := coe hrB
  have htN := coe htB
  have hlN := coe hlB
  -- the four per-factor second-order expansions
  have h₀ : ‖star (gl ε) - (1 + P.sqL ε + P.sqQL ε)‖
      ≤ b ^ 3 * (‖(1 : 𝔸)‖ * Real.exp (b * ε)) * ε ^ 3 :=
    norm_star_transport_sub_second_order_le hε hbnn hlC (fun t _ => hlN t) hlA
      hgl.1 hgl.2
  have h₁ : ‖star (gt ε) - (1 + P.sqU ε + P.sqQU ε)‖
      ≤ b ^ 3 * (‖(1 : 𝔸)‖ * Real.exp (b * ε)) * ε ^ 3 :=
    norm_star_transport_sub_second_order_le hε hbnn htC (fun t _ => htN t) htA
      hgt.1 hgt.2
  have h₂ : ‖gr ε - (1 + P.sqR ε + P.sqQR ε)‖
      ≤ b ^ 3 * (‖(1 : 𝔸)‖ * Real.exp (b * ε)) * ε ^ 3 := by
    have h := norm_transport_sub_second_order_le (A := P.right ε) (g := gr) hε hbnn
      hrC (fun t _ => hrN t) hgr.1 hgr.2
    have hshape : (1 : 𝔸) - (∫ t in (0 : ℝ)..ε, P.right ε t)
        + dysonSecond (P.right ε) ε = 1 + P.sqR ε + P.sqQR ε := by
      rw [sqR, sqQR, sub_eq_add_neg]
    rwa [hshape] at h
  have h₃ : ‖gb ε - (1 + P.sqB ε + P.sqQB ε)‖
      ≤ b ^ 3 * (‖(1 : 𝔸)‖ * Real.exp (b * ε)) * ε ^ 3 := by
    have h := norm_transport_sub_second_order_le (A := P.bottom) (g := gb) hε hbnn
      hbC (fun t _ => hbN t) hgb.1 hgb.2
    have hshape : (1 : 𝔸) - (∫ t in (0 : ℝ)..ε, P.bottom t)
        + dysonSecond P.bottom ε = 1 + P.sqB ε + P.sqQB ε := by
      rw [sqB, sqQB, sub_eq_add_neg]
    rwa [hshape] at h
  -- the first-order sizes
  have hmL : ‖P.sqL ε‖ ≤ b * ε := by rw [sqL, hbdef]; exact P.norm_edge_le_bd hlN hε
  have hmU : ‖P.sqU ε‖ ≤ b * ε := by rw [sqU, hbdef]; exact P.norm_edge_le_bd htN hε
  have hmR : ‖P.sqR ε‖ ≤ b * ε := by
    rw [sqR, norm_neg, hbdef]; exact P.norm_edge_le_bd hrN hε
  have hmB : ‖P.sqB ε‖ ≤ b * ε := by
    rw [sqB, norm_neg, hbdef]; exact P.norm_edge_le_bd hbN hε
  -- the second-order sizes
  have hqL : ‖P.sqQL ε‖ ≤ b ^ 2 * ε ^ 2 :=
    norm_dysonSecondRev_le hε hbnn hlC hlN
  have hqU : ‖P.sqQU ε‖ ≤ b ^ 2 * ε ^ 2 :=
    norm_dysonSecondRev_le hε hbnn htC htN
  have hqR : ‖P.sqQR ε‖ ≤ b ^ 2 * ε ^ 2 :=
    norm_dysonSecond_le hε hbnn hrC hrN
  have hqB : ‖P.sqQB ε‖ ≤ b ^ 2 * ε ^ 2 :=
    norm_dysonSecond_le hε hbnn hbC hbN
  exact norm_mul4_sub_second_order_le h₀ h₁ h₂ h₃ hmL hmU hmR hmB hqL hqU hqR hqB

-- Type-check verification (Core Principle 6)
#check @plaquetteErr
#check @norm_plaquette_sub_model_le

end PlanarConnection
end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry-freedom guards
namespace PhysProof.UnitaryBundleLift.PlanarConnection
assert_no_sorry norm_plaquette_sub_model_le
end PhysProof.UnitaryBundleLift.PlanarConnection
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift.PlanarConnection
assert_pure_kernel norm_plaquette_sub_model_le
end PhysProof.UnitaryBundleLift.PlanarConnection
-- ============================================================
