/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: second_order_product
label: The prodErr tower, one order deeper
phase: 2
difficulty: hard
blocks:
blockedBy: second_order_expansion
desc: road-002 U6b-ii — the product-step error budget carried one order deeper, which is the road's own phrase for what the general C1 identification needs. s880's norm_mul_sub_one_sub_add_le compares a two-factor product against 1 + (X+Y) and hides every second-order term in the prodErr budget; this compares it against 1 + (X+Y) + (Q+R+XY), keeping each factor's own second-order term Q and the cross term XY in the statement, so the budget is genuinely third order. Composed three times it gives the four-factor form whose second-order part is the ORDERED pairs sum, and a consistency theorem proves that model is exactly s888 U3's exact expansion at Q = 0 -- the first consumption of U3 in the tree.
relevance: The general C1 identification (U6b) has no exact identity available, because a general connection's four edges are transports rather than exponentials. Each edge must therefore be expanded to second order by hand (U6b-i, landed s896) and the four expansions composed keeping the cross terms visible. This is that composition. The cross term XY is precisely where the commutator half of F = d1A2 - d2A1 + [A1,A2] survives a norm budget.
diffRationale: Hard — each step is one noncomm_ring expansion and ten norm bounds, but the composition has to carry the accumulated second-order term through three nestings without ever collapsing it into the budget, which is exactly what the first-order tower does and why it cannot see a commutator.
ref: road-2026-08-26-002 U6b-ii; UnitaryBundleLift.lean norm_mul_sub_one_sub_add_le + prodErr (s879/s880); SecondOrderExpansion.lean mul4_one_add_expand (s888 U3); SecondOrderTransport.lean (s896 U6b-i)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The `prodErr` tower, one order deeper

s880's `norm_mul_sub_one_sub_add_le` compares `x·y` against `1 + (X + Y)`
and puts everything else into `prodErr`. That is the right grade for an
`O(ε²)` magnitude bound and the wrong one for an identification: a norm
budget cannot distinguish `X·Y` from `Y·X`, so the commutator the `−ε²·F`
statement is about is invisible at that grade.

This module carries the same construction one order deeper. Each factor
arrives as

    ‖xᵢ − (1 + Xᵢ + Qᵢ)‖ ≤ rᵢ

with `Xᵢ` its first-order term, `Qᵢ` its own second-order term (for an edge
transport, the Dyson term of U6b-i) and `rᵢ` a third-order remainder. The
two-factor step then compares against

    1 + (X + Y) + (Q + R + X·Y)

— the cross term `X·Y` **in the statement**, in that order — and every term
of the resulting budget carries at least three factors.

Composed three times, the four-factor model's second-order part is

    ΣQᵢ + Σᵢ<ⱼ XᵢXⱼ

the *ordered* pairs sum, which is exactly what s888 U3's exact expansion
produces when every `Qᵢ` is zero. `model_agrees_with_expansion` proves that,
and is the first consumption of U3 in the tree — U6a turned out not to need
it, and this is what it was for.
-/

import PhysProof.Geometry.FiberBundle.SecondOrderExpansion
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift
namespace SecondOrder

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]

/-- **The second-order product-step budget.** Ten terms, each a product of at
least three of the six inputs when read at the intended scaling
(`m = O(ε)`, `q = O(ε²)`, `r = O(ε³)`) — so the whole budget is `O(ε³)`,
where `prodErr`'s is `O(ε²)`. -/
def prodErr2 (rA mA qA rB mB qB : ℝ) : ℝ :=
  rB + rA + mA * qB + qA * mB
    + mA * rB + qA * rB + rA * mB + rA * qB + qA * qB + rA * rB

/-- **The two-factor step, second order.**

`‖x·y − (1 + (X + Y) + (Q + R + X·Y))‖ ≤ prodErr2 …`

The cross term `X·Y` survives into the statement in that order, which is the
whole point: `prodErr`'s conclusion `1 + (X + Y)` absorbs it into a norm and
`X·Y` and `Y·X` become indistinguishable there. -/
theorem norm_mul_sub_second_order_le {x y X Y Q R : 𝔸}
    {rx ry mx my qx qy : ℝ}
    (hx : ‖x - (1 + X + Q)‖ ≤ rx) (hy : ‖y - (1 + Y + R)‖ ≤ ry)
    (hX : ‖X‖ ≤ mx) (hY : ‖Y‖ ≤ my) (hQ : ‖Q‖ ≤ qx) (hR : ‖R‖ ≤ qy) :
    ‖x * y - (1 + (X + Y) + (Q + R + X * Y))‖
      ≤ prodErr2 rx mx qx ry my qy := by
  set u : 𝔸 := x - (1 + X + Q) with hu
  set v : 𝔸 := y - (1 + Y + R) with hv
  have hxe : x = 1 + X + Q + u := by rw [hu]; abel
  have hye : y = 1 + Y + R + v := by rw [hv]; abel
  have hexp : x * y - (1 + (X + Y) + (Q + R + X * Y))
      = v + u + X * R + Q * Y + X * v + Q * v + u * Y + u * R
        + Q * R + u * v := by
    rw [hxe, hye]; noncomm_ring
  have hmul : ∀ (p q' : 𝔸) (mp mq : ℝ), ‖p‖ ≤ mp → ‖q'‖ ≤ mq → 0 ≤ mq →
      ‖p * q'‖ ≤ mp * mq := by
    intro p q' mp mq hp hq hmq
    exact (norm_mul_le p q').trans
      (mul_le_mul hp hq (norm_nonneg q') ((norm_nonneg p).trans hp))
  have hrxnn : 0 ≤ rx := (norm_nonneg u).trans hx
  have hrynn : 0 ≤ ry := (norm_nonneg v).trans hy
  have hmynn : 0 ≤ my := (norm_nonneg Y).trans hY
  have hqynn : 0 ≤ qy := (norm_nonneg R).trans hR
  rw [hexp, prodErr2]
  calc ‖v + u + X * R + Q * Y + X * v + Q * v + u * Y + u * R + Q * R + u * v‖
      ≤ ‖v‖ + ‖u‖ + ‖X * R‖ + ‖Q * Y‖ + ‖X * v‖ + ‖Q * v‖ + ‖u * Y‖
          + ‖u * R‖ + ‖Q * R‖ + ‖u * v‖ := by
        refine (norm_add_le _ _).trans (add_le_add ?_ le_rfl)
        refine (norm_add_le _ _).trans (add_le_add ?_ le_rfl)
        refine (norm_add_le _ _).trans (add_le_add ?_ le_rfl)
        refine (norm_add_le _ _).trans (add_le_add ?_ le_rfl)
        refine (norm_add_le _ _).trans (add_le_add ?_ le_rfl)
        refine (norm_add_le _ _).trans (add_le_add ?_ le_rfl)
        refine (norm_add_le _ _).trans (add_le_add ?_ le_rfl)
        refine (norm_add_le _ _).trans (add_le_add ?_ le_rfl)
        exact norm_add_le _ _
    _ ≤ ry + rx + mx * qy + qx * my + mx * ry + qx * ry + rx * my
          + rx * qy + qx * qy + rx * ry := by
        gcongr <;>
          first
            | exact hx
            | exact hy
            | exact hmul X R mx qy hX hR hqynn
            | exact hmul Q Y qx my hQ hY hmynn
            | exact hmul X v mx ry hX hy hrynn
            | exact hmul Q v qx ry hQ hy hrynn
            | exact hmul u Y rx my hx hY hmynn
            | exact hmul u R rx qy hx hR hqynn
            | exact hmul Q R qx qy hQ hR hqynn
            | exact hmul u v rx ry hx hy hrynn

/-- **Four factors, second-order terms carried.**

Three nested applications of the two-factor step. The model's second-order
part is `ΣQᵢ + Σᵢ<ⱼ XᵢXⱼ` — the *ordered* pairs sum, so the commutator
content is still present in the statement rather than dissolved into the
budget.

The bound is left in its nested `prodErr2` form for the same reason s880
left its own nested: the nesting is the readable fact, and collecting it
produces a forty-term expression in which nobody can see that it is three
applications of one rule. -/
theorem norm_mul4_sub_second_order_le
    {x₀ x₁ x₂ x₃ X₀ X₁ X₂ X₃ Q₀ Q₁ Q₂ Q₃ : 𝔸}
    {r₀ r₁ r₂ r₃ m₀ m₁ m₂ m₃ q₀ q₁ q₂ q₃ : ℝ}
    (h₀ : ‖x₀ - (1 + X₀ + Q₀)‖ ≤ r₀) (h₁ : ‖x₁ - (1 + X₁ + Q₁)‖ ≤ r₁)
    (h₂ : ‖x₂ - (1 + X₂ + Q₂)‖ ≤ r₂) (h₃ : ‖x₃ - (1 + X₃ + Q₃)‖ ≤ r₃)
    (hX₀ : ‖X₀‖ ≤ m₀) (hX₁ : ‖X₁‖ ≤ m₁)
    (hX₂ : ‖X₂‖ ≤ m₂) (hX₃ : ‖X₃‖ ≤ m₃)
    (hQ₀ : ‖Q₀‖ ≤ q₀) (hQ₁ : ‖Q₁‖ ≤ q₁)
    (hQ₂ : ‖Q₂‖ ≤ q₂) (hQ₃ : ‖Q₃‖ ≤ q₃) :
    ‖x₀ * x₁ * x₂ * x₃
        - (1 + (X₀ + X₁ + X₂ + X₃)
            + ((Q₀ + Q₁ + Q₂ + Q₃)
              + (X₀ * X₁ + X₀ * X₂ + X₀ * X₃ + X₁ * X₂ + X₁ * X₃
                  + X₂ * X₃)))‖
      ≤ prodErr2
          (prodErr2 (prodErr2 r₀ m₀ q₀ r₁ m₁ q₁)
            (m₀ + m₁) (q₀ + q₁ + m₀ * m₁) r₂ m₂ q₂)
          (m₀ + m₁ + m₂)
          (q₀ + q₁ + m₀ * m₁ + q₂ + (m₀ + m₁) * m₂)
          r₃ m₃ q₃ := by
  -- step 1
  have h01 := norm_mul_sub_second_order_le h₀ h₁ hX₀ hX₁ hQ₀ hQ₁
  have hS1 : ‖X₀ + X₁‖ ≤ m₀ + m₁ := (norm_add_le _ _).trans (add_le_add hX₀ hX₁)
  have hT1 : ‖Q₀ + Q₁ + X₀ * X₁‖ ≤ q₀ + q₁ + m₀ * m₁ := by
    refine (norm_add_le _ _).trans (add_le_add ((norm_add_le _ _).trans
      (add_le_add hQ₀ hQ₁)) ?_)
    exact (norm_mul_le _ _).trans
      (mul_le_mul hX₀ hX₁ (norm_nonneg _) ((norm_nonneg _).trans hX₀))
  -- step 2
  have h012 := norm_mul_sub_second_order_le h01 h₂ hS1 hX₂ hT1 hQ₂
  have hS2 : ‖X₀ + X₁ + X₂‖ ≤ m₀ + m₁ + m₂ :=
    (norm_add_le _ _).trans (add_le_add hS1 hX₂)
  have hT2 : ‖Q₀ + Q₁ + X₀ * X₁ + Q₂ + (X₀ + X₁) * X₂‖
      ≤ q₀ + q₁ + m₀ * m₁ + q₂ + (m₀ + m₁) * m₂ := by
    refine (norm_add_le _ _).trans (add_le_add
      ((norm_add_le _ _).trans (add_le_add hT1 hQ₂)) ?_)
    exact (norm_mul_le _ _).trans
      (mul_le_mul hS1 hX₂ (norm_nonneg _) ((norm_nonneg _).trans hS1))
  -- step 3
  have h0123 := norm_mul_sub_second_order_le h012 h₃ hS2 hX₃ hT2 hQ₃
  -- the composed model is the canonical one
  have hmodel :
      (1 : 𝔸) + (X₀ + X₁ + X₂ + X₃)
          + ((Q₀ + Q₁ + Q₂ + Q₃)
            + (X₀ * X₁ + X₀ * X₂ + X₀ * X₃ + X₁ * X₂ + X₁ * X₃ + X₂ * X₃))
        = 1 + (X₀ + X₁ + X₂ + X₃)
          + (Q₀ + Q₁ + X₀ * X₁ + Q₂ + (X₀ + X₁) * X₂ + Q₃
              + (X₀ + X₁ + X₂) * X₃) := by
    noncomm_ring
  rw [hmodel]
  exact h0123

/-- **Consistency with the exact expansion (road-002 U3).**

At `Qᵢ = 0` the four-factor model above is `1 + ΣX + Σᵢ<ⱼ XᵢXⱼ`, and
`mul4_one_add_expand` (s888 U3) says the exact product is that plus
`secondOrderRemainder`. So the model this module composes toward is not a
guess — it is U3's exact second-order part.

This is the first place U3 is consumed. U6a (s896) turned out not to need
it: the constant case has an exact identity that reduces the four-factor
product to a two-factor ordering difference. U6b has no such identity, and
this is what the expansion was for. -/
theorem model_agrees_with_expansion (X₀ X₁ X₂ X₃ : 𝔸) :
    (1 + X₀) * (1 + X₁) * (1 + X₂) * (1 + X₃)
      = (1 + (X₀ + X₁ + X₂ + X₃)
          + (((0 : 𝔸) + 0 + 0 + 0)
            + (X₀ * X₁ + X₀ * X₂ + X₀ * X₃ + X₁ * X₂ + X₁ * X₃
                + X₂ * X₃)))
        + secondOrderRemainder X₀ X₁ X₂ X₃ := by
  rw [mul4_one_add_expand]
  abel

/-- **The budget really is one order deeper than `prodErr`'s.** At the
intended scaling — first-order sizes `ε`, second-order `ε²`, remainders
`ε³` — `prodErr2` evaluates to a polynomial whose lowest-degree term is
`ε³`, where `prodErr ε ε ε ε` has an `ε²`. Stated at the concrete
substitution so the claim is checked rather than asserted. -/
theorem prodErr2_cubic_floor (ε : ℝ) :
    prodErr2 (ε ^ 3) ε (ε ^ 2) (ε ^ 3) ε (ε ^ 2)
      = 2 * ε ^ 3 + 2 * ε ^ 3 + 2 * ε ^ 4 + 2 * ε ^ 5 + ε ^ 4 + ε ^ 6 := by
  rw [prodErr2]; ring

/-- The first-order budget, at the same substitution, has an `ε²` term —
the term that makes it blind to a commutator. -/
theorem prodErr_quadratic_floor (ε : ℝ) :
    prodErr (ε ^ 3) ε (ε ^ 3) ε = 2 * ε ^ 3 + ε ^ 2 + 2 * ε ^ 4 + ε ^ 6 := by
  rw [prodErr]; ring

-- Type-check verification (Core Principle 6)
#check @prodErr2
#check @norm_mul_sub_second_order_le
#check @norm_mul4_sub_second_order_le
#check @model_agrees_with_expansion
#check @prodErr2_cubic_floor

-- Inline probe (Core Principle 6): with exact factors and no second-order
-- terms the two-factor step degenerates to the exact statement `x*y = x*y`
-- with a zero budget.
example (X Y : 𝔸) :
    ‖(1 + X + 0) * (1 + Y + 0) - (1 + (X + Y) + (0 + 0 + X * Y))‖
      ≤ prodErr2 0 ‖X‖ 0 0 ‖Y‖ 0 :=
  norm_mul_sub_second_order_le (by simp) (by simp) le_rfl le_rfl
    (by simp) (by simp)

end SecondOrder
end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift.SecondOrder
assert_no_sorry norm_mul_sub_second_order_le
assert_no_sorry norm_mul4_sub_second_order_le
assert_no_sorry model_agrees_with_expansion
assert_no_sorry prodErr2_cubic_floor
assert_no_sorry prodErr_quadratic_floor
end PhysProof.UnitaryBundleLift.SecondOrder
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift.SecondOrder
assert_pure_kernel norm_mul_sub_second_order_le
assert_pure_kernel norm_mul4_sub_second_order_le
assert_pure_kernel model_agrees_with_expansion
assert_pure_kernel prodErr2_cubic_floor
assert_pure_kernel prodErr_quadratic_floor
end PhysProof.UnitaryBundleLift.SecondOrder
-- ============================================================
