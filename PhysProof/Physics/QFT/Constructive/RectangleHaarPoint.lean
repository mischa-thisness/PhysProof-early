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

/-! ## When is the count odd? A theorem, not a `decide`

`wilsonW_haar_zero` is conditional on some link being traversed an odd number
of times, and the anchor below discharges that by `decide` on one concrete
lattice. That does not scale and it does not say *why*. This section answers
the question in general: on a periodic lattice the base link `(x, μ)` is hit
exactly once precisely when the rectangle does not wrap back onto itself. -/

omit [Fintype E] in
theorem hits_append (l₁ l₂ : List (E × Bool)) (e₀ : E) :
    hits (l₁ ++ l₂) e₀ = hits l₁ e₀ + hits l₂ e₀ := by
  simp [hits, List.countP_append]

theorem hits_reverseWalk {d L : ℕ} (l : List (Edge d L × Bool))
    (e₀ : Edge d L) : hits (reverseWalk l) e₀ = hits l e₀ := by
  simp [hits, reverseWalk, List.countP_map, Function.comp_def]

theorem hits_forwardLeg {d L : ℕ} (y : Site d L) (μ : Fin d) (n : ℕ)
    (e₀ : Edge d L) :
    hits (forwardLeg y μ n) e₀
      = (List.range n).countP fun k => decide ((shiftBy y μ k, μ) = e₀) := by
  simp [hits, forwardLeg, List.countP_map, Function.comp_def]

/-- A leg running in direction `ν` never traverses a link in direction `μ`. -/
theorem hits_forwardLeg_dir_ne {d L : ℕ} (y x : Site d L) (μ ν : Fin d)
    (h : ν ≠ μ) (n : ℕ) :
    hits (forwardLeg y ν n) ((x, μ) : Edge d L) = 0 := by
  rw [hits_forwardLeg]
  refine List.countP_eq_zero.mpr fun k _ => ?_
  simp [Prod.ext_iff, h]

/-- The far `μ`-leg sits at `x + J·ν̂`, which is a different site from `x`
exactly when `J` is not a multiple of the lattice side. -/
theorem hits_forwardLeg_site_ne {d L : ℕ} [NeZero L] (x : Site d L)
    (μ ν : Fin d) (hμν : μ ≠ ν) (I J : ℕ) (hJ : ¬ (L ∣ J)) :
    hits (forwardLeg (shiftBy x ν J) μ I) ((x, μ) : Edge d L) = 0 := by
  have hne : ∀ k : ℕ, shiftBy (shiftBy x ν J) μ k ≠ x := by
    intro k hEq
    have h1 := congrFun hEq ν
    rw [shiftBy, Function.update_of_ne (Ne.symm hμν), shiftBy,
      Function.update_self] at h1
    have hz : x ν + (J : ZMod L) = x ν + 0 := by simpa using h1
    exact hJ ((ZMod.natCast_eq_zero_iff J L).mp (add_left_cancel hz))
  rw [hits_forwardLeg]
  refine List.countP_eq_zero.mpr fun k _ => ?_
  simp [Prod.ext_iff, hne k]

theorem countP_range_zero_eq_one {I : ℕ} (hI : 0 < I) :
    (List.range I).countP (fun k => decide (k = 0)) = 1 := by
  induction I with
  | zero => omega
  | succ n ih =>
      rcases Nat.eq_zero_or_pos n with h | h
      · subst h; decide
      · rw [List.range_succ, List.countP_append, ih h]
        simp; omega

/-- **The base link is traversed exactly once** by a leg of length `I ≤ L`:
`shiftBy x μ k = x` forces `L ∣ k`, and `k < I ≤ L` forces `k = 0`. -/
theorem hits_forwardLeg_base {d L : ℕ} [NeZero L] (x : Site d L) (μ : Fin d)
    (I : ℕ) (hI : 0 < I) (hIL : I ≤ L) :
    hits (forwardLeg x μ I) ((x, μ) : Edge d L) = 1 := by
  rw [hits_forwardLeg]
  have hcongr : ∀ k ∈ List.range I,
      (decide ((shiftBy x μ k, μ) = ((x, μ) : Edge d L)) = true
        ↔ decide (k = 0) = true) := by
    intro k hk
    rw [List.mem_range] at hk
    have hkL : k < L := lt_of_lt_of_le hk hIL
    have hiff : shiftBy x μ k = x ↔ k = 0 := by
      constructor
      · intro hEq
        have h1 := congrFun hEq μ
        rw [shiftBy, Function.update_self] at h1
        have hz : x μ + (k : ZMod L) = x μ + 0 := by simpa using h1
        exact Nat.eq_zero_of_dvd_of_lt
          ((ZMod.natCast_eq_zero_iff k L).mp (add_left_cancel hz)) hkL
      · rintro rfl; simp
    simp [Prod.ext_iff, hiff]
  rw [List.countP_congr hcongr]
  exact countP_range_zero_eq_one hI

/-- **The traversal count of the base link, in general.** No `decide`, no
concrete lattice: for `μ ≠ ν`, a `μ`-leg no longer than the lattice side, and a
`ν`-extent that is not a whole number of wraps, the `I × J` rectangle traverses
`(x, μ)` exactly once. -/
theorem hits_rectangleLoop_base {d L : ℕ} [NeZero L] (x : Site d L)
    (μ ν : Fin d) (hμν : μ ≠ ν) (I J : ℕ) (hI : 0 < I) (hIL : I ≤ L)
    (hJ : ¬ (L ∣ J)) :
    hits (rectangleLoop x μ ν I J) ((x, μ) : Edge d L) = 1 := by
  rw [rectangleLoop, hits_append, hits_append, hits_append,
    hits_reverseWalk, hits_reverseWalk,
    hits_forwardLeg_base x μ I hI hIL,
    hits_forwardLeg_dir_ne (shiftBy x μ I) x μ ν (Ne.symm hμν) J,
    hits_forwardLeg_site_ne x μ ν hμν I J hJ,
    hits_forwardLeg_dir_ne x x μ ν (Ne.symm hμν) J]

/-- **`W(I,J) = 0` at `β = 0` for an explicit infinite family** — the anchor's
statement with its `decide` replaced by hypotheses anyone can check. -/
theorem wilsonW_haar_zero_of_ne {d L : ℕ} [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (x : Site d L) (μ ν : Fin d)
    (hμν : μ ≠ ν) (I J : ℕ) (hI : 0 < I) (hIL : I ≤ L) (hJ : ¬ (L ∣ J)) :
    wilsonW (N := 2) P 0 x μ ν I J = 0 :=
  wilsonW_haar_zero P x μ ν I J (x, μ)
    (by rw [hits_rectangleLoop_base x μ ν hμν I J hI hIL hJ]; exact odd_one)

/-- **The `¬ (L ∣ J)` hypothesis is load-bearing for THIS witness.** At `J = L`
the rectangle wraps: the far `μ`-leg sits at `x + L·ν̂ = x`, so it is the near
leg again and the base link `(x, μ)` is traversed **twice**. The count is even
and the center trick says nothing *about this link*.

**It does not follow that the rectangle is out of reach**, and the first draft
of this docstring said it did. See `hits_rectangleLoop_base_dual`: at `J = L`
the `ν`-link `(x, ν)` is still traversed exactly once, so the trick applies
with a different witness. What the pair actually establishes is that the
witness must be chosen, not that some rectangles escape. -/
theorem hits_rectangleLoop_base_wrapped {d L : ℕ} [NeZero L] (x : Site d L)
    (μ ν : Fin d) (hμν : μ ≠ ν) (I : ℕ) (hI : 0 < I) (hIL : I ≤ L) :
    hits (rectangleLoop x μ ν I L) ((x, μ) : Edge d L) = 2 := by
  have hwrap : shiftBy x ν L = x := by
    funext ρ
    by_cases h : ρ = ν
    · subst h; simp [shiftBy, ZMod.natCast_self]
    · simp [shiftBy, Function.update_of_ne h]
  rw [rectangleLoop, hits_append, hits_append, hits_append,
    hits_reverseWalk, hits_reverseWalk, hwrap,
    hits_forwardLeg_base x μ I hI hIL,
    hits_forwardLeg_dir_ne (shiftBy x μ I) x μ ν (Ne.symm hμν) L,
    hits_forwardLeg_dir_ne x x μ ν (Ne.symm hμν) L]

/-! ### Is it a *rectangle*? Simplicity, the second unchecked name

`IsWalk` made "loop" a theorem. "Rectangle" is still doing informal work: a
closed path may retrace itself, and for `I ≥ L` this one does — it wraps and
becomes a Polyakov-like object. The statement that makes the word honest is
that **no link is traversed twice**, and `hits` is exactly the meter for it. -/

theorem countP_le_one_of_unique {α : Type*} (l : List α) (p : α → Bool)
    (h : ∀ a ∈ l, ∀ b ∈ l, p a → p b → a = b) (hl : l.Nodup) :
    l.countP p ≤ 1 := by
  induction l with
  | nil => simp
  | cons a t ih =>
      rw [List.countP_cons]
      by_cases hp : p a
      · have hzero : t.countP p = 0 := by
          refine List.countP_eq_zero.mpr fun b hb hpb => ?_
          have hab : a = b := h a (by simp) b (by simp [hb]) hp hpb
          exact (List.nodup_cons.mp hl).1 (by rw [hab]; exact hb)
        simp [hzero, hp]
      · simp only [hp, if_false, Bool.false_eq_true, add_zero]
        exact ih (fun a' ha' b' hb' => h a' (by simp [ha']) b' (by simp [hb']))
          (List.nodup_cons.mp hl).2

omit [Fintype E] in
theorem hits_forwardLeg_of_dir_ne' {d L : ℕ} (y : Site d L) (ν : Fin d)
    (n : ℕ) (e₀ : Edge d L) (h : e₀.2 ≠ ν) :
    hits (forwardLeg y ν n) e₀ = 0 := by
  rw [hits_forwardLeg]
  refine List.countP_eq_zero.mpr fun k _ => ?_
  simp only [decide_eq_true_eq]
  intro hEq
  exact h (by rw [← hEq])

omit [Fintype E] in
/-- A `μ`-leg never leaves the line it started on: every site it visits has the
same `ρ`-coordinate as its base, for every `ρ ≠ μ`. -/
theorem hits_forwardLeg_of_coord_ne {d L : ℕ} (y : Site d L) (μ ρ : Fin d)
    (hρμ : ρ ≠ μ) (n : ℕ) (e₀ : Edge d L) (h : e₀.1 ρ ≠ y ρ) :
    hits (forwardLeg y μ n) e₀ = 0 := by
  rw [hits_forwardLeg]
  refine List.countP_eq_zero.mpr fun k _ => ?_
  simp only [decide_eq_true_eq]
  intro hEq
  apply h
  rw [← hEq]
  simp [shiftBy, Function.update_of_ne hρμ]

/-- **No leg traverses any link twice**, as long as it is no longer than the
lattice side: `shiftBy y μ a = shiftBy y μ b` forces `a ≡ b` in `ZMod L`, and
`a, b < n ≤ L` promotes that to `a = b`. -/
theorem hits_forwardLeg_le_one {d L : ℕ} [NeZero L] (y : Site d L) (μ : Fin d)
    (n : ℕ) (hn : n ≤ L) (e₀ : Edge d L) : hits (forwardLeg y μ n) e₀ ≤ 1 := by
  rw [hits_forwardLeg]
  refine countP_le_one_of_unique _ _ ?_ (List.nodup_range)
  intro a ha b hb hpa hpb
  rw [List.mem_range] at ha hb
  simp only [decide_eq_true_eq] at hpa hpb
  have hsite : shiftBy y μ a = shiftBy y μ b :=
    congrArg Prod.fst (hpa.trans hpb.symm)
  have hmu := congrFun hsite μ
  rw [shiftBy, Function.update_self, shiftBy, Function.update_self] at hmu
  have hcast : ((a : ZMod L)) = (b : ZMod L) := add_left_cancel hmu
  have hval := congrArg ZMod.val hcast
  rwa [ZMod.val_cast_of_lt (lt_of_lt_of_le ha hn),
    ZMod.val_cast_of_lt (lt_of_lt_of_le hb hn)] at hval

/-- **The rectangle is simple**: no link is traversed twice, for `μ ≠ ν` and
extents that are strictly shorter than a full wrap in each direction. Together
with `rectangleLoop_isClosed` this is the word "rectangle" made checkable —
`IsWalk` gave the path, this gives the *simple* part.

The hypotheses are exactly the non-degeneracies: `I, J ≤ L` keeps a single leg
from retracing itself, and `L ∤ I`, `L ∤ J` keep the two parallel legs from
landing on the same line. Drop either and the loop genuinely does retrace — see
`hits_rectangleLoop_base_wrapped`, where the base link is hit twice. -/
theorem rectangleLoop_hits_le_one {d L : ℕ} [NeZero L] (x : Site d L)
    (μ ν : Fin d) (hμν : μ ≠ ν) (I J : ℕ) (hI : I ≤ L) (hJ : J ≤ L)
    (hIdvd : ¬ (L ∣ I)) (hJdvd : ¬ (L ∣ J)) (e₀ : Edge d L) :
    hits (rectangleLoop x μ ν I J) e₀ ≤ 1 := by
  have hshiftν : (shiftBy x ν J) ν ≠ x ν := by
    rw [shiftBy, Function.update_self]
    intro hEq
    have hz : x ν + (J : ZMod L) = x ν + 0 := by simpa using hEq
    exact hJdvd ((ZMod.natCast_eq_zero_iff J L).mp (add_left_cancel hz))
  have hshiftμ : (shiftBy x μ I) μ ≠ x μ := by
    rw [shiftBy, Function.update_self]
    intro hEq
    have hz : x μ + (I : ZMod L) = x μ + 0 := by simpa using hEq
    exact hIdvd ((ZMod.natCast_eq_zero_iff I L).mp (add_left_cancel hz))
  rw [rectangleLoop, hits_append, hits_append, hits_append,
    hits_reverseWalk, hits_reverseWalk]
  by_cases hdμ : e₀.2 = μ
  · -- the two ν-legs cannot carry a μ-link
    have hν : e₀.2 ≠ ν := by rw [hdμ]; exact hμν
    rw [hits_forwardLeg_of_dir_ne' (shiftBy x μ I) ν J e₀ hν,
      hits_forwardLeg_of_dir_ne' x ν J e₀ hν]
    by_cases hline : e₀.1 ν = x ν
    · -- on the near line, so the far μ-leg misses
      rw [hits_forwardLeg_of_coord_ne (shiftBy x ν J) μ ν (Ne.symm hμν) I e₀
        (by rw [hline]; exact fun h => hshiftν h.symm)]
      have := hits_forwardLeg_le_one x μ I hI e₀
      omega
    · rw [hits_forwardLeg_of_coord_ne x μ ν (Ne.symm hμν) I e₀ hline]
      have := hits_forwardLeg_le_one (shiftBy x ν J) μ I hI e₀
      omega
  · by_cases hdν : e₀.2 = ν
    · have hμ' : e₀.2 ≠ μ := hdμ
      rw [hits_forwardLeg_of_dir_ne' x μ I e₀ hμ',
        hits_forwardLeg_of_dir_ne' (shiftBy x ν J) μ I e₀ hμ']
      by_cases hline : e₀.1 μ = x μ
      · rw [hits_forwardLeg_of_coord_ne (shiftBy x μ I) ν μ hμν J e₀
          (by rw [hline]; exact fun h => hshiftμ h.symm)]
        have := hits_forwardLeg_le_one x ν J hJ e₀
        omega
      · rw [hits_forwardLeg_of_coord_ne x ν μ hμν J e₀ hline]
        have := hits_forwardLeg_le_one (shiftBy x μ I) ν J hJ e₀
        omega
    · -- a direction the rectangle never runs in
      rw [hits_forwardLeg_of_dir_ne' x μ I e₀ hdμ,
        hits_forwardLeg_of_dir_ne' (shiftBy x μ I) ν J e₀ hdν,
        hits_forwardLeg_of_dir_ne' (shiftBy x ν J) μ I e₀ hdμ,
        hits_forwardLeg_of_dir_ne' x ν J e₀ hdν]
      omega

/-- **The simplicity hypotheses are load-bearing, by witness rather than by
edit.** Drop `L ∤ J` and the rectangle really does retrace itself: at `J = L`
the far `μ`-leg is the near one and the base link is traversed twice, so the
bound is false. The control and the theorem share no proof. -/
theorem not_hits_le_one_wrapped {d L : ℕ} [NeZero L] (x : Site d L)
    (μ ν : Fin d) (hμν : μ ≠ ν) (I : ℕ) (hI : 0 < I) (hIL : I ≤ L) :
    ¬ (∀ e₀ : Edge d L, hits (rectangleLoop x μ ν I L) e₀ ≤ 1) := by
  intro h
  have hbase := h ((x, μ) : Edge d L)
  rw [hits_rectangleLoop_base_wrapped x μ ν hμν I hI hIL] at hbase
  omega

/-- Simplicity of the anchor, from the theorem… -/
example : ∀ e₀ : Edge 2 3,
    hits (rectangleLoop ((fun _ => 0) : Site 2 3) 0 1 2 1) e₀ ≤ 1 :=
  fun e₀ => rectangleLoop_hits_le_one _ 0 1 (by decide) 2 1 (by norm_num)
    (by norm_num) (by decide) (by decide) e₀

/-- …and by kernel evaluation over all eighteen links of the lattice. -/
example : ∀ e₀ : Edge 2 3,
    hits (rectangleLoop ((fun _ => 0) : Site 2 3) 0 1 2 1) e₀ ≤ 1 := by decide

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

/-! ### The dual witness: the wrapped case is reachable after all

`hits_rectangleLoop_base_wrapped` shows the *base* link's count is even at
`J = L`. That is a statement about one witness, and reading it as "this
rectangle is out of reach" is a mistake I made and then checked. The `ν`-legs
tell the other half of the story: leg 2 runs along `x + I·μ̂` and leg 4 along
`x`, so they traverse **different** links whenever `L ∤ I`, and the `ν`-link at
the base point is hit exactly once by leg 4 alone.

Together the two theorems cover every rectangle with `0 < I ≤ L` and
`0 < J ≤ L` **except** `I = J = L`, where both leg-pairs coincide and every
count this argument can see is even. -/

theorem hits_rectangleLoop_base_dual {d L : ℕ} [NeZero L] (x : Site d L)
    (μ ν : Fin d) (hμν : μ ≠ ν) (I J : ℕ) (hJ : 0 < J) (hJL : J ≤ L)
    (hI : ¬ (L ∣ I)) :
    hits (rectangleLoop x μ ν I J) ((x, ν) : Edge d L) = 1 := by
  rw [rectangleLoop, hits_append, hits_append, hits_append,
    hits_reverseWalk, hits_reverseWalk,
    hits_forwardLeg_dir_ne x x ν μ hμν I,
    hits_forwardLeg_site_ne x ν μ (Ne.symm hμν) J I hI,
    hits_forwardLeg_dir_ne (shiftBy x ν J) x ν μ hμν I,
    hits_forwardLeg_base x ν J hJ hJL]

/-- **The wrapped rectangle's expectation vanishes too**, through the `ν`-link
rather than the `μ`-link. This is the theorem that corrects the reading of
`hits_rectangleLoop_base_wrapped`. -/
theorem wilsonW_haar_zero_of_ne_dual {d L : ℕ} [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (x : Site d L) (μ ν : Fin d)
    (hμν : μ ≠ ν) (I J : ℕ) (hJ : 0 < J) (hJL : J ≤ L) (hI : ¬ (L ∣ I)) :
    wilsonW (N := 2) P 0 x μ ν I J = 0 :=
  wilsonW_haar_zero P x μ ν I J (x, ν)
    (by rw [hits_rectangleLoop_base_dual x μ ν hμν I J hJ hJL hI]; exact odd_one)

/-- The wrapped case, reached: `J = L` is excluded by `wilsonW_haar_zero_of_ne`
and covered by its dual whenever `L ∤ I`. -/
example {d L : ℕ} [NeZero L] (P : Finset (Fin 4 → Edge d L × Bool))
    (x : Site d L) (μ ν : Fin d) (hμν : μ ≠ ν) (I : ℕ) (hI0 : 0 < I)
    (hIL : I < L) : wilsonW (N := 2) P 0 x μ ν I L = 0 :=
  wilsonW_haar_zero_of_ne_dual P x μ ν hμν I L (Nat.pos_of_ne_zero
    (NeZero.ne L)) le_rfl (fun h => absurd (Nat.le_of_dvd hI0 h) (not_le.mpr hIL))

/-! ### The general theorem and the kernel agree

`anchorRect21_hits_base` computes the count by kernel evaluation;
`hits_rectangleLoop_base` derives it from hypotheses. They are independent
routes to the same number, so each is a check on the other — and the wrapped
case is checked the same way, which is what makes `¬ (L ∣ J)` a measured
restriction rather than a convenient one. -/

example : hits (rectangleLoop ((fun _ => 0) : Site 2 3) 0 1 2 1)
    (((fun _ => 0) : Site 2 3), 0) = 1 :=
  hits_rectangleLoop_base _ 0 1 (by decide) 2 1 (by norm_num) (by norm_num)
    (by decide)

/-- The same statement the theorem proves, decided instead — they agree. -/
example : hits (rectangleLoop ((fun _ => 0) : Site 2 3) 0 1 2 1)
    (((fun _ => 0) : Site 2 3), 0) = 1 := by decide

/-- At `J = L = 3` the count is two, by the theorem… -/
example : hits (rectangleLoop ((fun _ => 0) : Site 2 3) 0 1 2 3)
    (((fun _ => 0) : Site 2 3), 0) = 2 :=
  hits_rectangleLoop_base_wrapped _ 0 1 (by decide) 2 (by norm_num) (by norm_num)

/-- …and two by kernel evaluation. The wrap is real, not a proof artifact. -/
example : hits (rectangleLoop ((fun _ => 0) : Site 2 3) 0 1 2 3)
    (((fun _ => 0) : Site 2 3), 0) = 2 := by decide

-- Type-check verification (Core Principle 6)
#check @hits
#check @edgeFactor_centerFlip_hit
#check @loopHolonomy_centerFlip
#check @loopExpectation_haar_zero
#check @wilsonW_haar_zero
#check @hits_rectangleLoop_base
#check @wilsonW_haar_zero_of_ne
#check @hits_rectangleLoop_base_wrapped
#check @rectangleLoop_hits_le_one
#check @not_hits_le_one_wrapped
#check @hits_rectangleLoop_base_dual
#check @wilsonW_haar_zero_of_ne_dual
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
assert_no_sorry hits_rectangleLoop_base
assert_no_sorry wilsonW_haar_zero_of_ne
assert_no_sorry hits_rectangleLoop_base_wrapped
assert_no_sorry rectangleLoop_hits_le_one
assert_no_sorry not_hits_le_one_wrapped
assert_no_sorry hits_rectangleLoop_base_dual
assert_no_sorry wilsonW_haar_zero_of_ne_dual
assert_no_sorry rectangle_haar_point_refutes_positivity
end PhysProof.LatticeRectangle
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.LatticeRectangle
assert_pure_kernel loopHolonomy_centerFlip
assert_pure_kernel loopObservable_centerFlip_mul
assert_pure_kernel wilsonW_haar_zero
assert_pure_kernel hits_rectangleLoop_base
assert_pure_kernel wilsonW_haar_zero_of_ne
assert_pure_kernel hits_rectangleLoop_base_wrapped
assert_pure_kernel rectangleLoop_hits_le_one
assert_pure_kernel not_hits_le_one_wrapped
assert_pure_kernel hits_rectangleLoop_base_dual
assert_pure_kernel wilsonW_haar_zero_of_ne_dual
assert_pure_kernel rectangle_haar_point_refutes_positivity
end PhysProof.LatticeRectangle
-- ============================================================
