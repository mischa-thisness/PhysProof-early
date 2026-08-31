/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: rectangle_haar_point
label: The Haar point kills every odd loop, not just the plaquette
phase: 4
difficulty: medium
blocks:
blockedBy: rectangle_expectation
desc: road-003 U4b sub-unit (ii), first half — the s888 center trick generalized from a Fin-4 plaquette to an oriented edge list of any length. The center element −1 ∈ SU(2) is its own inverse, so a BACKWARD traversal of the flipped link picks up the same factor as a forward one; the holonomy therefore acquires exactly (−1)^(number of traversals) and the observable is negated whenever that count is ODD. Against the left-invariant product Haar measure the integral then equals its own negation, so W(I,J) = 0 at β = 0 for every rectangle traversing some link an odd number of times.
relevance: s888 refuted WilsonLoopExpectation.expectation_pos at ONE loop (the anchor plaquette). That left open whether the failure was an artifact of the four-edge case. It is not: the refutation is now a family statement, and the 2×1 rectangle instance is a loop no Fin-4 plaquette tuple can express. This is the half of U4b-ii that does NOT need differentiation under the integral sign — it fixes the value any β > 0 positivity argument has to move away from, and it says the argument must be about β, not about the shape of the loop.
diffRationale: Medium. The centrality bookkeeping is the work: −1 commutes through the ordered SU(2) product and is its own inverse, and both facts are needed for the orientation-blind count. The induction itself is short.
ref: road-2026-08-26-003 U4b-ii; HaarPointExpectation.lean; RectangleExpectation.lean; LatticeRectangle.lean
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The Haar point kills every odd loop

`HaarPointExpectation.lean` (s888) proved the constructed plaquette
expectation is exactly `0` at `β = 0`, by the `SU(2)` center trick: flip
the configuration by `−1` on one edge of the plaquette, the holonomy is
negated, the product Haar measure is left-invariant, so the integral
equals its own negation.

That was stated for a `Fin 4` tuple traversing the flipped edge **once,
forward**, with the other three edges distinct from it. Two questions it
left open, and this module answers both:

1. **Does orientation matter?** No. `negOneSU2` is its own inverse, so a
   *backward* traversal of the flipped link contributes the same factor
   as a forward one. The count is orientation-blind
   (`edgeFactor_centerFlip_hit` handles both branches).
2. **Was the failure an artifact of four edges?** No. The holonomy of any
   oriented edge list acquires exactly `(−1)^(hits l e₀)`
   (`loopHolonomy_centerFlip`), so the observable is negated whenever
   that count is odd, whatever the perimeter.

The consequence for road-003 U4b: `wilsonW_haar_zero` gives `W(I,J) = 0`
at `β = 0` for every rectangle that traverses some link an odd number of
times, and `rectangle_haar_point_refutes_positivity` instantiates it on
the `2 × 1` rectangle — a loop **no `Fin 4` plaquette tuple can
express**. So the refutation of `expectation_pos` is a statement about a
family, not about one hand-picked plaquette, and a positivity argument
for sub-unit (ii) has to be an argument about `β`, not about the shape of
the loop.

**What this is not.** No positivity at `β > 0`. This fixes the value the
argument must move away from; it does not move away from it.
-/

import PhysProof.Physics.QFT.Constructive.RectangleExpectation
import PhysProof.Physics.QFT.Constructive.HaarPointExpectation
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace LatticeRectangle

open MeasureTheory Matrix WilsonConfiguration WilsonGibbs

variable {E : Type*} [Fintype E] [DecidableEq E]

/-! ## The center element is its own inverse, and central -/

theorem negOneSU2_mul_self : negOneSU2 * negOneSU2 = 1 := by
  apply Subtype.ext
  change ((-1 : Matrix (Fin 2) (Fin 2) ℂ)) * (-1) = 1
  rw [neg_mul_neg, one_mul]

@[simp] theorem negOneSU2_sq : negOneSU2 ^ 2 = 1 := by
  rw [pow_two, negOneSU2_mul_self]

@[simp] theorem negOneSU2_inv : negOneSU2⁻¹ = negOneSU2 :=
  inv_eq_of_mul_eq_one_right negOneSU2_mul_self

/-- `−1` commutes with every element of `SU(2)`: it is a scalar. This is
what lets the factor be collected out of an ordered, noncommutative
holonomy product. -/
theorem negOneSU2_commute (g : GaugeGroup 2) : Commute negOneSU2 g := by
  apply Subtype.ext
  simp [coe_negOneSU2]

/-! ## Counting traversals, blind to orientation -/

/-- How many times an oriented edge list traverses the link `e₀`, in
**either** direction. Orientation is deliberately ignored: `negOneSU2` is
its own inverse, so a backward traversal picks up the same factor. -/
def hits (l : List (E × Bool)) (e₀ : E) : ℕ :=
  l.countP fun eb => decide (eb.1 = e₀)

omit [Fintype E] in
@[simp] theorem hits_nil (e₀ : E) : hits ([] : List (E × Bool)) e₀ = 0 := rfl

omit [Fintype E] in
theorem hits_cons_hit {eb : E × Bool} {e₀ : E} (h : eb.1 = e₀)
    (l : List (E × Bool)) : hits (eb :: l) e₀ = hits l e₀ + 1 := by
  simp [hits, List.countP_cons, h]

omit [Fintype E] in
theorem hits_cons_miss {eb : E × Bool} {e₀ : E} (h : eb.1 ≠ e₀)
    (l : List (E × Bool)) : hits (eb :: l) e₀ = hits l e₀ := by
  simp [hits, List.countP_cons, h]

/-! ## The center flip on a single edge factor -/

omit [Fintype E] in
theorem edgeFactor_centerFlip_miss (e₀ : E) (U : ConfigSpace 2 E)
    (eb : E × Bool) (h : eb.1 ≠ e₀) :
    edgeFactor (centerFlip e₀ * U) eb = edgeFactor U eb := by
  have happ : (centerFlip e₀ * U) eb.1 = U eb.1 := by
    simp [centerFlip, Function.update_apply, h]
  unfold edgeFactor
  rw [happ]

omit [Fintype E] in
/-- **The orientation-blind step.** On a forward traversal the factor is
`negOneSU2 * U e₀`; on a backward one it is `(negOneSU2 * U e₀)⁻¹`, which
is `(U e₀)⁻¹ * negOneSU2⁻¹ = negOneSU2 * (U e₀)⁻¹` because the center
element is central and self-inverse. Same factor either way — which is
exactly what the s888 plaquette statement had to assume away with its
`p 0 = (e₀, true)` hypothesis. -/
theorem edgeFactor_centerFlip_hit (e₀ : E) (U : ConfigSpace 2 E)
    (eb : E × Bool) (h : eb.1 = e₀) :
    edgeFactor (centerFlip e₀ * U) eb = negOneSU2 * edgeFactor U eb := by
  have happ : (centerFlip e₀ * U) eb.1 = negOneSU2 * U eb.1 := by
    simp [centerFlip, h]
  -- the whole content of "orientation does not matter", in one line
  have key : ∀ g : GaugeGroup 2, (negOneSU2 * g)⁻¹ = negOneSU2 * g⁻¹ := by
    intro g
    rw [_root_.mul_inv_rev, negOneSU2_inv, ← (negOneSU2_commute g⁻¹).eq]
  unfold edgeFactor
  rw [happ]
  by_cases hb : eb.2 = true
  · simp [hb]
  · simp [hb, key]

/-! ## The holonomy picks up `(−1)^hits` -/

theorem negOneSU2_pow_commute (n : ℕ) (g : GaugeGroup 2) :
    Commute (negOneSU2 ^ n) g := (negOneSU2_commute g).pow_left n

/-- The one rearrangement the induction needs: a central factor at the
head of an ordered product merges with a central power further in.
`SU(N)` does not commute, so this cannot be `group` or `ring`. -/
theorem center_rearrange (n : ℕ) (a b : GaugeGroup 2) :
    negOneSU2 * a * (negOneSU2 ^ n * b) = negOneSU2 ^ (n + 1) * (a * b) := by
  have hcomm : a * negOneSU2 ^ n = negOneSU2 ^ n * a :=
    (negOneSU2_pow_commute n a).symm.eq
  rw [pow_succ]
  calc negOneSU2 * a * (negOneSU2 ^ n * b)
      = negOneSU2 * (a * negOneSU2 ^ n) * b := by simp [mul_assoc]
    _ = negOneSU2 * (negOneSU2 ^ n * a) * b := by rw [hcomm]
    _ = negOneSU2 * negOneSU2 ^ n * (a * b) := by simp [mul_assoc]
    _ = negOneSU2 ^ n * negOneSU2 * (a * b) := by
          rw [(negOneSU2_commute (negOneSU2 ^ n)).eq]

omit [Fintype E] in
theorem loopHolonomy_centerFlip (e₀ : E) (U : ConfigSpace 2 E)
    (l : List (E × Bool)) :
    loopHolonomy (centerFlip e₀ * U) l
      = negOneSU2 ^ hits l e₀ * loopHolonomy U l := by
  induction l with
  | nil => simp
  | cons eb t ih =>
      rw [loopHolonomy_cons, loopHolonomy_cons, ih]
      by_cases h : eb.1 = e₀
      · rw [edgeFactor_centerFlip_hit e₀ U eb h, hits_cons_hit h]
        exact center_rearrange _ _ _
      · rw [edgeFactor_centerFlip_miss e₀ U eb h, hits_cons_miss h,
          ← mul_assoc, ← (negOneSU2_pow_commute (hits t e₀) _).eq, mul_assoc]

/-! ## The observable is negated on an odd loop -/

omit [Fintype E] in
theorem loopObservable_centerFlip_mul (e₀ : E) (l : List (E × Bool))
    (hodd : Odd (hits l e₀)) (U : ConfigSpace 2 E) :
    loopObservable (N := 2) l (centerFlip e₀ * U)
      = -loopObservable (N := 2) l U := by
  obtain ⟨k, hk⟩ := hodd
  have hpow : negOneSU2 ^ hits l e₀ = negOneSU2 := by
    rw [hk, pow_add, pow_mul, negOneSU2_sq, one_pow, one_mul, pow_one]
  unfold loopObservable
  rw [loopHolonomy_centerFlip, hpow]
  have hcoe : ((negOneSU2 * loopHolonomy U l : GaugeGroup 2)
      : Matrix (Fin 2) (Fin 2) ℂ)
      = -((loopHolonomy U l : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) := by
    simp [coe_negOneSU2]
  rw [hcoe, Matrix.trace_neg, Complex.neg_re, mul_neg]

/-- **The Haar-point expectation of an odd loop vanishes**, for a loop of
any perimeter. The flip negates the observable and preserves the
left-invariant product Haar measure, so the integral equals its own
negation. -/
theorem loopExpectation_haar_zero (P : Finset (Fin 4 → E × Bool))
    (e₀ : E) (l : List (E × Bool)) (hodd : Odd (hits l e₀)) :
    loopExpectation (N := 2) (E := E) P 0 l = 0 := by
  unfold loopExpectation
  rw [wilsonGibbs_zero]
  exact integral_eq_zero_of_mul_left_eq_neg (g := centerFlip e₀)
    (fun U => loopObservable_centerFlip_mul e₀ l hodd U)

/-! ## The rectangle family -/

/-- **`W(I,J) = 0` at `β = 0`** for every rectangle that traverses some
link an odd number of times. The value any `β > 0` positivity argument
must move away from. -/
theorem wilsonW_haar_zero {d L : ℕ} [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (x : Site d L) (μ ν : Fin d)
    (I J : ℕ) (e₀ : Edge d L) (hodd : Odd (hits (rectangleLoop x μ ν I J) e₀)) :
    wilsonW (N := 2) P 0 x μ ν I J = 0 :=
  loopExpectation_haar_zero P e₀ _ hodd

/-! ## The concrete anchor: a loop no plaquette tuple can express -/

/-- The `2 × 1` rectangle at the origin of the 2-D side-3 lattice
traverses its base link exactly once. Decided, not argued: the loop is a
six-element list over a finite decidable type. -/
theorem anchorRect21_hits_base :
    hits (rectangleLoop ((fun _ => 0) : Site 2 3) 0 1 2 1)
      (((fun _ => 0) : Site 2 3), 0) = 1 := by
  decide

/-- **The s888 refutation, as a family statement.** Strict positivity of
the constructed Wilson-loop expectation fails at the Haar point for the
`2 × 1` rectangle — a loop of perimeter six that **no `Fin 4` plaquette
tuple can express**. s888 established this for one hand-picked plaquette,
which left open whether the failure was an artifact of the four-edge
case. It is not. -/
theorem rectangle_haar_point_refutes_positivity
    (P : Finset (Fin 4 → Edge 2 3 × Bool)) :
    ¬ (0 < wilsonW (N := 2) P 0 ((fun _ => 0) : Site 2 3) 0 1 2 1) := by
  rw [wilsonW_haar_zero P _ 0 1 2 1 (((fun _ => 0) : Site 2 3), 0)
    (by rw [anchorRect21_hits_base]; exact odd_one)]
  exact lt_irrefl 0

-- Type-check verification (Core Principle 6)
#check @hits
#check @edgeFactor_centerFlip_hit
#check @loopHolonomy_centerFlip
#check @loopExpectation_haar_zero
#check @wilsonW_haar_zero
#check @rectangle_haar_point_refutes_positivity

end LatticeRectangle
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.LatticeRectangle
assert_no_sorry negOneSU2_commute
assert_no_sorry edgeFactor_centerFlip_hit
assert_no_sorry loopHolonomy_centerFlip
assert_no_sorry loopObservable_centerFlip_mul
assert_no_sorry loopExpectation_haar_zero
assert_no_sorry wilsonW_haar_zero
assert_no_sorry rectangle_haar_point_refutes_positivity
end PhysProof.LatticeRectangle
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.LatticeRectangle
assert_pure_kernel loopHolonomy_centerFlip
assert_pure_kernel loopObservable_centerFlip_mul
assert_pure_kernel wilsonW_haar_zero
assert_pure_kernel rectangle_haar_point_refutes_positivity
end PhysProof.LatticeRectangle
-- ============================================================
