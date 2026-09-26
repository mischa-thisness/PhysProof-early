/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: second_order_expansion
label: The exact non-commutative second-order product expansion
phase: 2
difficulty: medium
blocks:
blockedBy: unitarybundlelift_statement_audit_unitarybundlelift
desc: road-002 U3 — the exact algebraic expansion of (1+X₀)(1+X₁)(1+X₂)(1+X₃) with the commutator sum EXPLICIT, at the identification grade where norm-only prodErr bookkeeping is structurally blind. Statement CORRECTED before execution (s888 audit): the s887 draft omitted the −½ΣXᵢ² diagonal term — O(ε²), not absorbable; the true identity is 1 + ΣX + ½(ΣX)² − ½ΣXᵢ² + ½Σᵢ<ⱼ⁅Xᵢ,Xⱼ⁆ + R₃, proved here EXACTLY (ring-level, then the ½-form over the ℝ-algebra) with ‖R₃‖ ≤ 4M³+M⁴ and the quaternion witness ⁅quatI,quatJ⁆ ≠ 0 riding quat_curvature_ne_zero — the commutator term the −ε²·F identification needs is genuinely nonzero.
relevance: The bridge between the road-002 tower's norm bookkeeping and the −ε²·F identification: rectHolonomy's four factors are 1+Xᵢ to first order, and F = ∂₁A₂ − ∂₂A₁ + [A₁,A₂] needs the [A₁,A₂] that only an EXACT second-order expansion exposes. Also serves the subdivision-multiplicativity arc (same brick, coarser grade).
diffRationale: Medium — the identity is noncomm_ring mechanical once STATED correctly; the session's value was the pre-execution statement audit that refuted the drafted form.
ref: road-2026-08-26-002 U3 (corrected s888); UnitaryBundleLiftStatementAudit.lean; UnitaryBundleLift.lean norm_mul4_sub_one_sub_add_le
integrity: 100
findings: 1
contagion: 0
auditDate: 2026-08-26
---
# The exact non-commutative second-order product expansion

`norm_mul4_sub_one_sub_add_le` (s877) bounds the 4-product to FIRST
order: everything beyond `1 + ΣXᵢ` disappears into a `prodErr` norm
budget, and a norm budget cannot distinguish `X₀X₁` from `X₁X₀` — the
commutator the `−ε²·F` identification needs is invisible at that grade.

This brick is the second-order upgrade, EXACT: the product equals

`1 + ΣXᵢ + ½(ΣXᵢ)² − ½ΣXᵢ² + ½Σᵢ<ⱼ⁅Xᵢ,Xⱼ⁆ + R₃`

with `R₃` written out (four ordered triples and the quadruple) and
bounded by `4M³ + M⁴`. The `−½ΣXᵢ²` term is the s888 statement
correction: the s887 road draft omitted it, and it is second order —
the audit refuted the drafted identity by direct expansion before any
proof attempt was spent on it.
-/

import PhysProof.Geometry.FiberBundle.UnitaryBundleLiftStatementAudit
import Mathlib.Algebra.Lie.OfAssociative
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift
namespace SecondOrder

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]

/-- **The exact cubic-and-higher remainder** of the 4-fold product
expansion: the four ordered triple products and the quadruple. Nothing
is hidden in it — `mul4_one_add_expand` is an identity. -/
def secondOrderRemainder (X₀ X₁ X₂ X₃ : 𝔸) : 𝔸 :=
  X₀ * X₁ * X₂ + X₀ * X₁ * X₃ + X₀ * X₂ * X₃ + X₁ * X₂ * X₃
    + X₀ * X₁ * X₂ * X₃

/-- **The exact expansion, ring level**: the second-order part is the
ORDERED pairs sum `Σᵢ<ⱼ XᵢXⱼ` — order preserved, which is where the
non-commutativity lives. -/
theorem mul4_one_add_expand (X₀ X₁ X₂ X₃ : 𝔸) :
    (1 + X₀) * (1 + X₁) * (1 + X₂) * (1 + X₃)
      = 1 + (X₀ + X₁ + X₂ + X₃)
        + (X₀ * X₁ + X₀ * X₂ + X₀ * X₃ + X₁ * X₂ + X₁ * X₃ + X₂ * X₃)
        + secondOrderRemainder X₀ X₁ X₂ X₃ := by
  unfold secondOrderRemainder
  noncomm_ring

/-- **Twice the ordered-pairs sum, in bracket form** — characteristic-free:
`2 • Σᵢ<ⱼ XᵢXⱼ = (ΣX)² − ΣXᵢ² + Σᵢ<ⱼ ⁅Xᵢ,Xⱼ⁆`. The `−ΣXᵢ²` diagonal is
the term the s887 road draft omitted (the s888 statement correction). -/
theorem two_nsmul_orderedPairs_eq (X₀ X₁ X₂ X₃ : 𝔸) :
    2 • (X₀ * X₁ + X₀ * X₂ + X₀ * X₃ + X₁ * X₂ + X₁ * X₃ + X₂ * X₃)
      = (X₀ + X₁ + X₂ + X₃) * (X₀ + X₁ + X₂ + X₃)
        - (X₀ * X₀ + X₁ * X₁ + X₂ * X₂ + X₃ * X₃)
        + (⁅X₀, X₁⁆ + ⁅X₀, X₂⁆ + ⁅X₀, X₃⁆ + ⁅X₁, X₂⁆ + ⁅X₁, X₃⁆
            + ⁅X₂, X₃⁆) := by
  simp only [Ring.lie_def, two_smul]
  noncomm_ring

/-- The `½`-form over the `ℝ`-algebra — the identification-grade shape. -/
theorem orderedPairs_eq_half (X₀ X₁ X₂ X₃ : 𝔸) :
    X₀ * X₁ + X₀ * X₂ + X₀ * X₃ + X₁ * X₂ + X₁ * X₃ + X₂ * X₃
      = (2⁻¹ : ℝ) • ((X₀ + X₁ + X₂ + X₃) * (X₀ + X₁ + X₂ + X₃)
          - (X₀ * X₀ + X₁ * X₁ + X₂ * X₂ + X₃ * X₃)
          + (⁅X₀, X₁⁆ + ⁅X₀, X₂⁆ + ⁅X₀, X₃⁆ + ⁅X₁, X₂⁆ + ⁅X₁, X₃⁆
              + ⁅X₂, X₃⁆)) := by
  rw [← two_nsmul_orderedPairs_eq, ← Nat.cast_smul_eq_nsmul ℝ, smul_smul]
  norm_num

/-- **The headline: the exact non-commutative second-order expansion.**
The commutator sum is EXPLICIT — this is what the `−ε²·F` identification
consumes and what no norm-only budget can see. -/
theorem mul4_second_order_exact (X₀ X₁ X₂ X₃ : 𝔸) :
    (1 + X₀) * (1 + X₁) * (1 + X₂) * (1 + X₃)
      = 1 + (X₀ + X₁ + X₂ + X₃)
        + (2⁻¹ : ℝ) • ((X₀ + X₁ + X₂ + X₃) * (X₀ + X₁ + X₂ + X₃)
            - (X₀ * X₀ + X₁ * X₁ + X₂ * X₂ + X₃ * X₃)
            + (⁅X₀, X₁⁆ + ⁅X₀, X₂⁆ + ⁅X₀, X₃⁆ + ⁅X₁, X₂⁆ + ⁅X₁, X₃⁆
                + ⁅X₂, X₃⁆))
        + secondOrderRemainder X₀ X₁ X₂ X₃ := by
  rw [← orderedPairs_eq_half]
  exact mul4_one_add_expand X₀ X₁ X₂ X₃

/-- **The remainder is third order**: `‖R₃‖ ≤ 4M³ + M⁴` when every
factor is bounded by `M`. -/
theorem norm_secondOrderRemainder_le {X₀ X₁ X₂ X₃ : 𝔸} {M : ℝ}
    (h₀ : ‖X₀‖ ≤ M) (h₁ : ‖X₁‖ ≤ M) (h₂ : ‖X₂‖ ≤ M) (h₃ : ‖X₃‖ ≤ M) :
    ‖secondOrderRemainder X₀ X₁ X₂ X₃‖ ≤ 4 * M ^ 3 + M ^ 4 := by
  have hM : 0 ≤ M := (norm_nonneg X₀).trans h₀
  have hmul : ∀ (a b : 𝔸) (mb : ℝ), ‖a‖ ≤ mb → ‖b‖ ≤ M →
      ‖a * b‖ ≤ mb * M := fun a b mb ha hb =>
    (norm_mul_le a b).trans
      (mul_le_mul ha hb (norm_nonneg b) ((norm_nonneg a).trans ha))
  have t3 : ∀ (a b c : 𝔸), ‖a‖ ≤ M → ‖b‖ ≤ M → ‖c‖ ≤ M →
      ‖a * b * c‖ ≤ M ^ 3 := by
    intro a b c ha hb hc
    have hab : ‖a * b‖ ≤ M * M := hmul a b M ha hb
    have := hmul (a * b) c (M * M) hab hc
    calc ‖a * b * c‖ ≤ M * M * M := this
      _ = M ^ 3 := by ring
  have t012 := t3 X₀ X₁ X₂ h₀ h₁ h₂
  have t013 := t3 X₀ X₁ X₃ h₀ h₁ h₃
  have t023 := t3 X₀ X₂ X₃ h₀ h₂ h₃
  have t123 := t3 X₁ X₂ X₃ h₁ h₂ h₃
  have t0123 : ‖X₀ * X₁ * X₂ * X₃‖ ≤ M ^ 4 := by
    have := hmul (X₀ * X₁ * X₂) X₃ (M ^ 3) t012 h₃
    calc ‖X₀ * X₁ * X₂ * X₃‖ ≤ M ^ 3 * M := this
      _ = M ^ 4 := by ring
  unfold secondOrderRemainder
  calc ‖X₀ * X₁ * X₂ + X₀ * X₁ * X₃ + X₀ * X₂ * X₃ + X₁ * X₂ * X₃
        + X₀ * X₁ * X₂ * X₃‖
      ≤ ‖X₀ * X₁ * X₂ + X₀ * X₁ * X₃ + X₀ * X₂ * X₃ + X₁ * X₂ * X₃‖
        + ‖X₀ * X₁ * X₂ * X₃‖ := norm_add_le _ _
    _ ≤ (‖X₀ * X₁ * X₂ + X₀ * X₁ * X₃ + X₀ * X₂ * X₃‖ + ‖X₁ * X₂ * X₃‖)
        + ‖X₀ * X₁ * X₂ * X₃‖ := by
          gcongr
          exact norm_add_le _ _
    _ ≤ ((‖X₀ * X₁ * X₂ + X₀ * X₁ * X₃‖ + ‖X₀ * X₂ * X₃‖) + ‖X₁ * X₂ * X₃‖)
        + ‖X₀ * X₁ * X₂ * X₃‖ := by
          gcongr
          exact norm_add_le _ _
    _ ≤ (((‖X₀ * X₁ * X₂‖ + ‖X₀ * X₁ * X₃‖) + ‖X₀ * X₂ * X₃‖)
          + ‖X₁ * X₂ * X₃‖) + ‖X₀ * X₁ * X₂ * X₃‖ := by
          gcongr
          exact norm_add_le _ _
    _ ≤ (((M ^ 3 + M ^ 3) + M ^ 3) + M ^ 3) + M ^ 4 := by
          gcongr
    _ = 4 * M ^ 3 + M ^ 4 := by ring

/-- **The quaternion witness** (the unit's verify criterion): the
commutator term of the expansion is genuinely nonzero — at
`(quatI, quatJ)` the bracket is `constF quatI quatJ = ij − ji = 2k ≠ 0`
(riding the s865 `quat_curvature_ne_zero`). Norm-only bookkeeping
bounds this term; only the exact expansion EXHIBITS it. -/
theorem bracket_quatI_quatJ_ne_zero : ⁅quatI, quatJ⁆ ≠ 0 := by
  have h : ⁅quatI, quatJ⁆ = StatementAudit.constF quatI quatJ := by
    rw [Ring.lie_def, StatementAudit.constF]
  rw [h]
  exact quat_curvature_ne_zero

/-- The expansion instantiated at `(quatI, quatJ, 0, 0)`: the bracket
sum collapses to the single nonzero commutator, so the second-order
term of THIS product is not a norm artifact. -/
theorem expansion_bracket_witness :
    ⁅quatI, quatJ⁆ + ⁅quatI, (0 : Quaternion ℝ)⁆ + ⁅quatI, (0 : Quaternion ℝ)⁆
      + ⁅quatJ, (0 : Quaternion ℝ)⁆ + ⁅quatJ, (0 : Quaternion ℝ)⁆
      + ⁅(0 : Quaternion ℝ), (0 : Quaternion ℝ)⁆ ≠ 0 := by
  simp only [Ring.lie_def, mul_zero, zero_mul, sub_zero, sub_self, add_zero]
  intro h
  exact bracket_quatI_quatJ_ne_zero (by rw [Ring.lie_def]; simpa using h)

-- Type-check verification (Core Principle 6)
#check @mul4_one_add_expand
#check @two_nsmul_orderedPairs_eq
#check @mul4_second_order_exact
#check @norm_secondOrderRemainder_le
#check @bracket_quatI_quatJ_ne_zero

end SecondOrder
end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift.SecondOrder
assert_no_sorry mul4_one_add_expand
assert_no_sorry two_nsmul_orderedPairs_eq
assert_no_sorry mul4_second_order_exact
assert_no_sorry norm_secondOrderRemainder_le
assert_no_sorry bracket_quatI_quatJ_ne_zero
end PhysProof.UnitaryBundleLift.SecondOrder
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift.SecondOrder
assert_pure_kernel mul4_one_add_expand
assert_pure_kernel two_nsmul_orderedPairs_eq
assert_pure_kernel mul4_second_order_exact
assert_pure_kernel norm_secondOrderRemainder_le
assert_pure_kernel bracket_quatI_quatJ_ne_zero
end PhysProof.UnitaryBundleLift.SecondOrder
-- ============================================================
