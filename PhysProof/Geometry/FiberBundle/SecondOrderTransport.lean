/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: second_order_transport
label: The transport expanded to second order — the Dyson term
phase: 2
difficulty: hard
blocks:
blockedBy: unitary_bundle_lift
desc: road-002 U6b-i — the transport's SECOND-order expansion, the brick the road names as "the prodErr tower one order deeper". s876's norm_transport_sub_first_order_le stops at ‖g T − (1 − ∫A)‖ ≤ O(T²); this identifies the O(T²) term itself as the second Dyson term ∫₀ᵀ A(t)·(∫₀ᵗ A(u) du) dt and pushes the remainder to O(T³). The route is one substitution — the integral form of the transport, read at the INNER window t rather than only at T — so the remainder is A(t) times the first-order error at window t, which s876 already bounds. Consistency: on a constant coefficient the Dyson term is the exact ½(T·a)² of the exponential series (dysonSecond_const), and the whole statement collapses to the exp second-order expansion.
relevance: U6a proved the −ε²·F identification for a CONSTANT connection, where the four edges are exponentials and an exact identity is available. The general C1 case (U6b) has no such identity — its edges are transports — so every edge must be expanded to second order by hand. This is that expansion, and it is the same brick the subdivision-multiplicativity arc (Next Priority #3) needs.
diffRationale: Hard — the mathematics is one substitution, but it is an identity between four interval integrals of Banach-valued functions and every one of them needs its integrability discharged; the primitive t ↦ ∫₀ᵗ A is where the continuity hypothesis has to be global rather than on the window.
ref: road-2026-08-26-002 U6b; UnitaryBundleLift.lean transport_integral_form + norm_transport_sub_first_order_le (s875/s876); HolonomyIdentification.lean (s896 U6a)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The transport to second order

`norm_transport_sub_first_order_le` (s876) says the transport is `1 − ∫A`
up to `O(T²)`. It does not say *what* the `O(T²)` is. This module does:

    g T = 1 − ∫₀ᵀ A + ∫₀ᵀ A(t)·(∫₀ᵗ A(u) du) dt + O(T³)

The middle term is the second term of the Dyson series, and the whole
derivation is one substitution. `transport_integral_form` (s875) gives
`g T = 1 − ∫₀ᵀ A·g`; reading the *same* identity at each inner window `t`
replaces `g(t)` by `1 − ∫₀ᵗ A·g`, and what is left over is `A(t)` times the
first-order error at window `t` — which s876 already bounds by `O(t²)`.
Integrating a `O(T²)` integrand over a window of length `T` gives `O(T³)`.

## Why this is the next brick

Session 896 proved the `−ε²·F` identification for a *constant* connection
(`HolonomyIdentification.lean`). That proof works because a constant
connection's four edges are exponentials, so `H·(e^Y e^X) = e^X e^Y` is an
exact identity and no expansion of any single edge is needed. A general C1
connection has no such identity: its edges are transports. Every edge then
has to be expanded to second order by hand, and this is that expansion.
-/

import PhysProof.Geometry.FiberBundle.UnitaryBundleLift
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift

open Set MeasureTheory

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- **The second Dyson term.** `∫₀ᵀ A(t)·(∫₀ᵗ A(u) du) dt` — the ordered
double integral. The inner integral is *not* pulled out: for a
non-commuting coefficient the order matters, and writing it as `½(∫A)²`
would be false. -/
noncomputable def dysonSecond (A : ℝ → 𝔸) (T : ℝ) : 𝔸 :=
  ∫ t in (0 : ℝ)..T, A t * (∫ u in (0 : ℝ)..t, A u)

/-- **The degenerate check**: for a constant coefficient the Dyson term is
`½(T•a)²` — exactly the quadratic term of `exp(-(T•a))`'s series, with the
sign absorbed since the transport solves `g' = −A·g`. So the general
statement below collapses on constants to the second-order expansion of the
exponential, which is the consistency the road's non-degeneracy roster
demands. -/
theorem dysonSecond_const (a : 𝔸) (T : ℝ) :
    dysonSecond (fun _ => a) T = (T ^ 2 / 2) • (a * a) := by
  have hinner : ∀ t : ℝ, (∫ _u in (0 : ℝ)..t, a) = t • a := by
    intro t; rw [intervalIntegral.integral_const]; simp
  have : dysonSecond (fun _ => a) T = ∫ t in (0 : ℝ)..T, t • (a * a) := by
    rw [dysonSecond]
    refine intervalIntegral.integral_congr (fun t _ => ?_)
    rw [hinner t, mul_smul_comm]
  rw [this, intervalIntegral.integral_smul_const]
  congr 1
  rw [integral_id]
  ring

/-- **The constant-coefficient model is the exponential's own truncation.**

    1 − ∫₀ᵀ a + dysonSecond (fun _ => a) T = 1 − T•a + ½(T•a)²

and the right-hand side is `exp(-(T•a))` cut after the quadratic term. This
is the road's non-degeneracy obligation for this unit discharged as a
theorem: on the one family where the answer is independently known, the
second-order model this module builds agrees with it. -/
theorem const_second_order_model (a : 𝔸) (T : ℝ) :
    (1 : 𝔸) - (∫ _t in (0 : ℝ)..T, a) + dysonSecond (fun _ => a) T
      = 1 - T • a + (2⁻¹ : ℝ) • ((T • a) * (T • a)) := by
  have hsq : (T • a) * (T • a) = (T ^ 2) • (a * a) := by
    rw [smul_mul_assoc, mul_smul_comm, smul_smul, ← pow_two]
  rw [dysonSecond_const, intervalIntegral.integral_const, hsq, smul_smul]
  simp only [sub_zero]
  congr 2
  ring

/-- **The transport, to second order.**

    ‖g T − (1 − ∫₀ᵀ A + dysonSecond A T)‖ ≤ C³ · (‖1‖ · exp(C·T)) · T³

with `C` a bound on the coefficient. The `O(T²)` term s876 left unnamed is
now named, and the error is one order smaller.

`A` is asked to be continuous on all of `ℝ` rather than on the window: the
primitive `t ↦ ∫₀ᵗ A` has to be continuous for the double integral to be
integrable, and the window-local hypothesis does not give that. Every caller
in this development has global continuity — the four edges of a
`PlanarConnection` are fully continuous by the `_admissible` lemmas, not
merely `ContinuousOn`. -/
theorem norm_transport_sub_second_order_le {T C : ℝ} (hT : 0 ≤ T) (hCnn : 0 ≤ C)
    {A g : ℝ → 𝔸} (hA : Continuous A)
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖ ≤ C)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ‖g T - (1 - (∫ t in (0 : ℝ)..T, A t) + dysonSecond A T)‖
      ≤ C ^ 3 * (‖(1 : 𝔸)‖ * Real.exp (C * T)) * T ^ 3 := by
  set M : ℝ := ‖(1 : 𝔸)‖ * Real.exp (C * T) with hMdef
  have hMnn : 0 ≤ M := by positivity
  have hgcont : ContinuousOn g (Icc 0 T) := HasDerivWithinAt.continuousOn hg
  -- the primitive is continuous, so the Dyson integrand is
  have hprim : Continuous (fun t : ℝ => ∫ u in (0 : ℝ)..t, A u) :=
    intervalIntegral.continuous_primitive
      (fun a b => (hA.intervalIntegrable a b)) 0
  -- the three integrands
  have hi1 : IntervalIntegrable (fun t => A t * g t) volume 0 T := by
    apply ContinuousOn.intervalIntegrable
    rw [Set.uIcc_of_le hT]; exact hA.continuousOn.mul hgcont
  have hi2 : IntervalIntegrable A volume 0 T := hA.intervalIntegrable 0 T
  have hi3 : IntervalIntegrable
      (fun t => A t * (∫ u in (0 : ℝ)..t, A u)) volume 0 T :=
    (hA.mul hprim).intervalIntegrable 0 T
  have hi12 : IntervalIntegrable (fun t => A t * g t - A t) volume 0 T :=
    hi1.sub hi2
  -- the remainder as a single integral
  set R : ℝ → 𝔸 :=
    fun t => A t * (g t - (1 - ∫ u in (0 : ℝ)..t, A u)) with hRdef
  have hRpt : ∀ t : ℝ,
      R t = (A t * g t - A t) + A t * (∫ u in (0 : ℝ)..t, A u) := by
    intro t; rw [hRdef]; simp only []; noncomm_ring
  have hRint : (∫ t in (0 : ℝ)..T, R t)
      = ((∫ t in (0 : ℝ)..T, A t * g t) - ∫ t in (0 : ℝ)..T, A t)
        + dysonSecond A T := by
    have hcongr : (∫ t in (0 : ℝ)..T, R t)
        = ∫ t in (0 : ℝ)..T,
            ((A t * g t - A t) + A t * (∫ u in (0 : ℝ)..t, A u)) :=
      intervalIntegral.integral_congr (fun t _ => hRpt t)
    rw [hcongr, intervalIntegral.integral_add hi12 hi3,
      intervalIntegral.integral_sub hi1 hi2, dysonSecond]
  -- the algebra: the target IS minus that integral
  have hIF : g T = 1 - ∫ t in (0 : ℝ)..T, A t * g t :=
    transport_integral_form hT hA.continuousOn hg0 hg
  have htarget : g T - (1 - (∫ t in (0 : ℝ)..T, A t) + dysonSecond A T)
      = -∫ t in (0 : ℝ)..T, R t := by
    rw [hIF, hRint]; abel
  rw [htarget, norm_neg]
  -- the pointwise bound, from s876 read at the inner window
  have hbound : ∀ t ∈ Set.uIoc (0 : ℝ) T, ‖R t‖ ≤ C ^ 3 * M * T ^ 2 := by
    intro t ht
    have htIcc : t ∈ Icc (0 : ℝ) T := by
      rw [Set.uIoc_of_le hT] at ht; exact ⟨ht.1.le, ht.2⟩
    have hsub : Icc (0 : ℝ) t ⊆ Icc (0 : ℝ) T :=
      Set.Icc_subset_Icc le_rfl htIcc.2
    have hgt : ∀ s ∈ Icc (0 : ℝ) t,
        HasDerivWithinAt g (-(A s * g s)) (Icc (0 : ℝ) t) s :=
      fun s hs => (hg s (hsub hs)).mono hsub
    have hinner := norm_transport_sub_first_order_le (T := t) (C := C)
      htIcc.1 hCnn hA.continuousOn (fun s hs => hC s (hsub hs)) hg0 hgt
    -- C * (C * (‖1‖ * exp (C*t)) * t) * t ≤ C² * M * T²
    have hexpmono : Real.exp (C * t) ≤ Real.exp (C * T) :=
      Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left htIcc.2 hCnn)
    have hMt : ‖(1 : 𝔸)‖ * Real.exp (C * t) ≤ M := by
      rw [hMdef]; exact mul_le_mul_of_nonneg_left hexpmono (norm_nonneg _)
    have hstep : ‖g t - (1 - ∫ u in (0 : ℝ)..t, A u)‖ ≤ C ^ 2 * M * T ^ 2 := by
      refine hinner.trans ?_
      have ht2 : t ^ 2 ≤ T ^ 2 := by nlinarith [htIcc.1, htIcc.2]
      have key : (‖(1 : 𝔸)‖ * Real.exp (C * t)) * t ^ 2 ≤ M * T ^ 2 :=
        mul_le_mul hMt ht2 (by positivity) hMnn
      calc C * (C * (‖(1 : 𝔸)‖ * Real.exp (C * t)) * t) * t
          = C ^ 2 * ((‖(1 : 𝔸)‖ * Real.exp (C * t)) * t ^ 2) := by ring
        _ ≤ C ^ 2 * (M * T ^ 2) := mul_le_mul_of_nonneg_left key (sq_nonneg C)
        _ = C ^ 2 * M * T ^ 2 := by ring
    calc ‖R t‖ ≤ ‖A t‖ * ‖g t - (1 - ∫ u in (0 : ℝ)..t, A u)‖ :=
          norm_mul_le _ _
      _ ≤ C * (C ^ 2 * M * T ^ 2) :=
          mul_le_mul (hC t htIcc) hstep (norm_nonneg _) hCnn
      _ = C ^ 3 * M * T ^ 2 := by ring
  have := intervalIntegral.norm_integral_le_of_norm_le_const hbound
  rw [sub_zero, abs_of_nonneg hT] at this
  calc ‖∫ t in (0 : ℝ)..T, R t‖ ≤ C ^ 3 * M * T ^ 2 * T := this
    _ = C ^ 3 * M * T ^ 3 := by ring

/-! ## The reversed edge, and where the commutator comes from

A rectangle's four edges are not traversed in the same direction: two of
them contribute `star` of a forward transport (s878). At first order that
only flips a sign — `star (1 − ∫A) = 1 + ∫A` for anti-Hermitian `A` — and
the four first-order terms then pair up into the transverse differences
s877 bounds.

At second order it does something else, and this is the mechanism the
`−ε²·F` identification runs on: `star` **reverses the order** of the Dyson
term. The forward edge carries `∫ A(t)·(∫₀ᵗ A)`, the return edge carries
`∫ (∫₀ᵗ A)·A(t)`, and their difference is an integral of commutators. A
norm budget cannot produce that; only keeping the two orders apart can. -/

/-- **The order-reversed Dyson term** — what a return edge contributes at
second order. -/
noncomputable def dysonSecondRev (A : ℝ → 𝔸) (T : ℝ) : 𝔸 :=
  ∫ t in (0 : ℝ)..T, (∫ u in (0 : ℝ)..t, A u) * A t

/-- **`star` reverses the Dyson term** (anti-Hermitian coefficient). The two
sign flips from `star (A t) = −A t` cancel, and what is left is the same
double integral with its two factors exchanged. -/
theorem star_dysonSecond [NormedStarGroup 𝔸] {A : ℝ → 𝔸} (hA : Continuous A)
    (hanti : ∀ t, star (A t) = -A t) (T : ℝ) :
    star (dysonSecond A T) = dysonSecondRev A T := by
  have hprim : Continuous (fun t : ℝ => ∫ u in (0 : ℝ)..t, A u) :=
    intervalIntegral.continuous_primitive
      (fun a b => (hA.intervalIntegrable a b)) 0
  have hi : IntervalIntegrable
      (fun t => A t * (∫ u in (0 : ℝ)..t, A u)) volume 0 T :=
    (hA.mul hprim).intervalIntegrable 0 T
  rw [dysonSecond, star_intervalIntegral _ hi, dysonSecondRev]
  refine intervalIntegral.integral_congr (fun t _ => ?_)
  have hstarPrim : star (∫ u in (0 : ℝ)..t, A u) = -∫ u in (0 : ℝ)..t, A u := by
    rw [star_intervalIntegral A (hA.intervalIntegrable 0 t)]
    simp only [hanti]
    rw [intervalIntegral.integral_neg]
  rw [star_mul, hstarPrim, hanti t, neg_mul_neg]

/-- **The return edge, to second order.**

`‖star (g T) − (1 + ∫₀ᵀ A + dysonSecondRev A T)‖ ≤ C³·(‖1‖·exp(C·T))·T³`

— the `+` on the first-order term is s878's sign flip, and the second-order
term is the *reversed* Dyson term. `star` is an isometry, so the bound is
the forward one unchanged. -/
theorem norm_star_transport_sub_second_order_le [NormedStarGroup 𝔸]
    {T C : ℝ} (hT : 0 ≤ T) (hCnn : 0 ≤ C)
    {A g : ℝ → 𝔸} (hA : Continuous A)
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖ ≤ C)
    (hanti : ∀ t, star (A t) = -A t)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ‖star (g T) - (1 + (∫ t in (0 : ℝ)..T, A t) + dysonSecondRev A T)‖
      ≤ C ^ 3 * (‖(1 : 𝔸)‖ * Real.exp (C * T)) * T ^ 3 := by
  have hAint : IntervalIntegrable A volume 0 T := hA.intervalIntegrable 0 T
  have hflip : star (1 - (∫ t in (0 : ℝ)..T, A t) + dysonSecond A T)
      = 1 + (∫ t in (0 : ℝ)..T, A t) + dysonSecondRev A T := by
    rw [star_add, star_sub, star_one, star_intervalIntegral A hAint,
      star_dysonSecond hA hanti T]
    simp only [hanti]
    rw [intervalIntegral.integral_neg, sub_neg_eq_add]
  rw [← hflip, ← star_sub, norm_star]
  exact norm_transport_sub_second_order_le hT hCnn hA hC hg0 hg

/-- **Where the commutator comes from.** The forward and reversed Dyson
terms differ by an integral of commutators:

    dysonSecond A T − dysonSecondRev A T = ∫₀ᵀ ⁅A t, ∫₀ᵗ A u du⁆ dt

A rectangle pairs each edge with its reverse, so this difference is what
survives the second-order cancellation — and it is the only place a
`⁅·,·⁆` can enter, because every other term in the tower is a norm. For a
constant coefficient the bracket vanishes identically, which is the
degenerate check: a single constant edge contributes no commutator, and the
`[A₁,A₂]` of the field strength comes from the *two different* components,
not from one edge with itself. -/
theorem dysonSecond_sub_rev [NormedStarGroup 𝔸] {A : ℝ → 𝔸}
    (hA : Continuous A) (T : ℝ) :
    dysonSecond A T - dysonSecondRev A T
      = ∫ t in (0 : ℝ)..T, ⁅A t, ∫ u in (0 : ℝ)..t, A u⁆ := by
  have hprim : Continuous (fun t : ℝ => ∫ u in (0 : ℝ)..t, A u) :=
    intervalIntegral.continuous_primitive
      (fun a b => (hA.intervalIntegrable a b)) 0
  have hi1 : IntervalIntegrable
      (fun t => A t * (∫ u in (0 : ℝ)..t, A u)) volume 0 T :=
    (hA.mul hprim).intervalIntegrable 0 T
  have hi2 : IntervalIntegrable
      (fun t => (∫ u in (0 : ℝ)..t, A u) * A t) volume 0 T :=
    (hprim.mul hA).intervalIntegrable 0 T
  rw [dysonSecond, dysonSecondRev, ← intervalIntegral.integral_sub hi1 hi2]
  refine intervalIntegral.integral_congr (fun t _ => ?_)
  rw [Ring.lie_def]

/-- **The degenerate check**: for a constant coefficient the bracket
vanishes at every `t`, so forward and reversed Dyson terms coincide. One
edge with itself contributes no commutator — the field strength's
`[A₁, A₂]` comes from two *different* components. -/
theorem dysonSecond_eq_rev_const [NormedStarGroup 𝔸] (a : 𝔸) (T : ℝ) :
    dysonSecond (fun _ => a) T = dysonSecondRev (fun _ => a) T := by
  have h := dysonSecond_sub_rev (A := fun _ : ℝ => a) continuous_const T
  have hzero : (∫ t in (0 : ℝ)..T, ⁅a, ∫ _u in (0 : ℝ)..t, a⁆) = 0 := by
    have : ∀ t : ℝ, ⁅a, ∫ _u in (0 : ℝ)..t, a⁆ = 0 := by
      intro t
      rw [intervalIntegral.integral_const]
      simp only [sub_zero]
      rw [Ring.lie_def, mul_smul_comm, smul_mul_assoc, sub_self]
    rw [intervalIntegral.integral_congr (fun t _ => this t)]
    simp
  rw [hzero] at h
  exact sub_eq_zero.mp h

/-! ## The exact cancellation

The forward and reversed Dyson terms have an exact *sum* as well as an
exact difference, and it is the sum that makes the four-edge second-order
cancellation work:

    dysonSecond A T + dysonSecondRev A T = (∫₀ᵀ A)²

— the product rule, integrated. Because a rectangle traverses each
coefficient family once forwards and once backwards, the four second-order
edge terms add up to `(∫A₁)² + (∫A₂)²`, and those are exactly the two
squares the cross-term expansion subtracts (`crossSum_decomp` below). What
survives is a commutator. -/

/-- **The exact sum: forward plus reversed is the square of the primitive.**

`d/dt (P t)² = A(t)·P(t) + P(t)·A(t)` with `P t = ∫₀ᵗ A` — the
non-commutative product rule, which keeps both orders — and integrating
that over `[0,T]` gives `P(T)² − P(0)² = (∫₀ᵀ A)²`. -/
theorem dysonSecond_add_rev {A : ℝ → 𝔸} (hA : Continuous A) (T : ℝ) :
    dysonSecond A T + dysonSecondRev A T
      = (∫ t in (0 : ℝ)..T, A t) * (∫ t in (0 : ℝ)..T, A t) := by
  set P : ℝ → 𝔸 := fun s => ∫ u in (0 : ℝ)..s, A u with hP
  have hPderiv : ∀ t : ℝ, HasDerivAt P (A t) t := by
    intro t
    exact intervalIntegral.integral_hasDerivAt_right
      (hA.intervalIntegrable 0 t) (hA.stronglyMeasurableAtFilter _ _)
      hA.continuousAt
  have hPcont : Continuous P :=
    intervalIntegral.continuous_primitive
      (fun a b => (hA.intervalIntegrable a b)) 0
  have hsq : ∀ t : ℝ, HasDerivAt (fun s => P s * P s) (A t * P t + P t * A t) t := by
    intro t
    convert (hPderiv t).mul (hPderiv t) using 1 <;> rfl
  have hint : IntervalIntegrable (fun t => A t * P t + P t * A t) volume 0 T :=
    ((hA.mul hPcont).add (hPcont.mul hA)).intervalIntegrable 0 T
  have hftc : (∫ t in (0 : ℝ)..T, (A t * P t + P t * A t))
      = P T * P T - P 0 * P 0 :=
    intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => hsq t) hint
  have hP0 : P 0 = 0 := by rw [hP]; simp
  have hsplit : (∫ t in (0 : ℝ)..T, (A t * P t + P t * A t))
      = dysonSecond A T + dysonSecondRev A T := by
    rw [dysonSecond, dysonSecondRev]
    exact intervalIntegral.integral_add
      ((hA.mul hPcont).intervalIntegrable 0 T)
      ((hPcont.mul hA).intervalIntegrable 0 T)
  rw [← hsplit, hftc, hP0, mul_zero, sub_zero]

/-- **The cross-term decomposition** — a pure ring identity, and the reason
the four-edge cancellation happens at all.

The four edges of the composite `star(gl)·star(gt)·gr·gb` contribute
first-order terms `L, U, R, B` in that order, so the second-order model's
cross part is the ordered pairs sum `LU + LR + LB + UR + UB + RB`. Writing
`λ = L + R` and `μ = U + B` — each a *transverse difference*, which s877
bounds by `O(S·T)` rather than by a side length — the sum decomposes as

    ⁅R,B⁆ − R² − B² + ⁅μ,R⁆ + λμ + λR + μB

The first three terms are the content: `⁅R,B⁆` is the commutator (with
`R ≈ −T•A₂` and `B ≈ −S•A₁` it is `S·T·⁅A₂,A₁⁆`), and `−R² − B²` is exactly
what `dysonSecond_add_rev` supplies with the opposite sign. The last four
each carry a transverse difference and are therefore third order. -/
theorem crossSum_decomp (L U R B : 𝔸) :
    L * U + L * R + L * B + U * R + U * B + R * B
      = ⁅R, B⁆ - R * R - B * B
        + ⁅U + B, R⁆ + (L + R) * (U + B) + (L + R) * R + (U + B) * B := by
  simp only [Ring.lie_def]
  noncomm_ring

/-- **The mechanism in one statement.** With the four second-order edge
terms supplied by `dysonSecond_add_rev` as `R² + B²`, the cross sum's own
`−R² − B²` cancels them exactly and what is left is the commutator plus the
four transverse-difference terms. Stated as a ring identity so the
cancellation is checked rather than described. -/
theorem secondOrder_model_collapses (L U R B : 𝔸) :
    (R * R + B * B) + (L * U + L * R + L * B + U * R + U * B + R * B)
      = ⁅R, B⁆
        + (⁅U + B, R⁆ + (L + R) * (U + B) + (L + R) * R + (U + B) * B) := by
  rw [crossSum_decomp]; abel

/-! ## Pairing OPPOSITE edges

`dysonSecond_add_rev` pairs an edge with *itself* traversed backwards, and
it is exact. A rectangle does something slightly different: it pairs the
**bottom** edge with the **top** one, whose coefficients are
`A₁(·,0)` and `A₁(·,T)` — the same component at two values of the
transverse coordinate, not the same function. The gap between the exact
pairing and the one a rectangle actually has is therefore controlled by
how much the Dyson term moves when its coefficient moves, and that is the
last analytic brick between the landed identities and the assembly. -/

/-- **The primitive is Lipschitz in its coefficient**: `‖∫₀ᵗ A − ∫₀ᵗ A'‖ ≤ D·t`
when `‖A u − A' u‖ ≤ D` on the window. -/
theorem norm_primitive_sub_le {A A' : ℝ → 𝔸} {D T : ℝ} (hT : 0 ≤ T)
    (hA : Continuous A) (hA' : Continuous A')
    (hD : ∀ u ∈ Icc (0 : ℝ) T, ‖A u - A' u‖ ≤ D)
    {t : ℝ} (ht : t ∈ Icc (0 : ℝ) T) :
    ‖(∫ u in (0 : ℝ)..t, A u) - ∫ u in (0 : ℝ)..t, A' u‖ ≤ D * T := by
  rw [← intervalIntegral.integral_sub (hA.intervalIntegrable 0 t)
    (hA'.intervalIntegrable 0 t)]
  have h := intervalIntegral.norm_integral_le_of_norm_le_const
    (f := fun u => A u - A' u) (a := (0 : ℝ)) (b := t)
    (fun u hu => by
      rw [Set.uIoc_of_le ht.1] at hu
      exact hD u ⟨hu.1.le, hu.2.trans ht.2⟩)
  rw [sub_zero, abs_of_nonneg ht.1] at h
  exact h.trans (mul_le_mul_of_nonneg_left ht.2
    ((norm_nonneg _).trans (hD 0 ⟨le_rfl, hT⟩)))

/-- **The Dyson term is Lipschitz in its coefficient.**

    ‖dysonSecond A T − dysonSecond A' T‖ ≤ (C + C')·D·T²

where `C, C'` bound the two coefficients and `D` bounds their pointwise
difference. Split `A·P − A'·P' = (A − A')·P + A'·(P − P')`: the first factor
of each product is small, the second is `O(T)`, and the outer integral adds
one more `T`.

This is what pairs the two *opposite* edges of a rectangle: their
coefficients are the same component at two values of the transverse
coordinate, so `D` is a transverse difference — `O(T)` or `O(S)` under a
Lipschitz connection — and the whole discrepancy is third order. -/
theorem norm_dysonSecond_sub_le {A A' : ℝ → 𝔸} {C C' D T : ℝ} (hT : 0 ≤ T)
    (hA : Continuous A) (hA' : Continuous A')
    (hC : ∀ t, ‖A t‖ ≤ C) (hC' : ∀ t, ‖A' t‖ ≤ C')
    (hD : ∀ t ∈ Icc (0 : ℝ) T, ‖A t - A' t‖ ≤ D) :
    ‖dysonSecond A T - dysonSecond A' T‖ ≤ (C + C') * D * T ^ 2 := by
  have hCnn : 0 ≤ C := (norm_nonneg _).trans (hC 0)
  have hC'nn : 0 ≤ C' := (norm_nonneg _).trans (hC' 0)
  have hDnn : 0 ≤ D := (norm_nonneg _).trans (hD 0 ⟨le_rfl, hT⟩)
  have hPc : Continuous (fun t : ℝ => ∫ u in (0 : ℝ)..t, A u) :=
    intervalIntegral.continuous_primitive (fun a b => hA.intervalIntegrable a b) 0
  have hP'c : Continuous (fun t : ℝ => ∫ u in (0 : ℝ)..t, A' u) :=
    intervalIntegral.continuous_primitive (fun a b => hA'.intervalIntegrable a b) 0
  have hsplit : dysonSecond A T - dysonSecond A' T
      = ∫ t in (0 : ℝ)..T,
          (A t * (∫ u in (0 : ℝ)..t, A u)
            - A' t * (∫ u in (0 : ℝ)..t, A' u)) :=
    (intervalIntegral.integral_sub ((hA.mul hPc).intervalIntegrable 0 T)
      ((hA'.mul hP'c).intervalIntegrable 0 T)).symm
  have hpt : ∀ t ∈ Set.uIoc (0 : ℝ) T,
      ‖A t * (∫ u in (0 : ℝ)..t, A u) - A' t * (∫ u in (0 : ℝ)..t, A' u)‖
        ≤ (C + C') * D * T := by
    intro t ht
    have htIcc : t ∈ Icc (0 : ℝ) T := by
      rw [Set.uIoc_of_le hT] at ht; exact ⟨ht.1.le, ht.2⟩
    have hfac : A t * (∫ u in (0 : ℝ)..t, A u) - A' t * (∫ u in (0 : ℝ)..t, A' u)
        = (A t - A' t) * (∫ u in (0 : ℝ)..t, A u)
          + A' t * ((∫ u in (0 : ℝ)..t, A u) - ∫ u in (0 : ℝ)..t, A' u) := by
      noncomm_ring
    have hPb : ‖∫ u in (0 : ℝ)..t, A u‖ ≤ C * T := by
      have h := intervalIntegral.norm_integral_le_of_norm_le_const
        (f := A) (a := (0 : ℝ)) (b := t) (fun u _ => hC u)
      rw [sub_zero, abs_of_nonneg htIcc.1] at h
      exact h.trans (mul_le_mul_of_nonneg_left htIcc.2 hCnn)
    have hPd : ‖(∫ u in (0 : ℝ)..t, A u) - ∫ u in (0 : ℝ)..t, A' u‖ ≤ D * T :=
      norm_primitive_sub_le hT hA hA' hD htIcc
    rw [hfac]
    calc ‖(A t - A' t) * (∫ u in (0 : ℝ)..t, A u)
            + A' t * ((∫ u in (0 : ℝ)..t, A u) - ∫ u in (0 : ℝ)..t, A' u)‖
        ≤ ‖(A t - A' t) * (∫ u in (0 : ℝ)..t, A u)‖
          + ‖A' t * ((∫ u in (0 : ℝ)..t, A u) - ∫ u in (0 : ℝ)..t, A' u)‖ :=
          norm_add_le _ _
      _ ≤ D * (C * T) + C' * (D * T) := by
          gcongr
          · exact (norm_mul_le _ _).trans
              (mul_le_mul (hD t htIcc) hPb (norm_nonneg _) hDnn)
          · exact (norm_mul_le _ _).trans
              (mul_le_mul (hC' t) hPd (norm_nonneg _) hC'nn)
      _ = (C + C') * D * T := by ring
  rw [hsplit]
  have h := intervalIntegral.norm_integral_le_of_norm_le_const hpt
  rw [sub_zero, abs_of_nonneg hT] at h
  exact h.trans (le_of_eq (by ring))

/-- **The opposite-edge pairing.** For two coefficients differing by at most
`D` pointwise,

    ‖dysonSecondRev A T + dysonSecond A' T − (∫₀ᵀ A)²‖ ≤ (C + C')·D·T²

— the exact self-pairing of `dysonSecond_add_rev` plus the Lipschitz
discrepancy. This is the form the rectangle needs: `A` is one edge's
coefficient, `A'` the opposite edge's, and `D` is the transverse difference
between them. -/
theorem norm_dysonPair_sub_sq_le {A A' : ℝ → 𝔸} {C C' D T : ℝ} (hT : 0 ≤ T)
    (hA : Continuous A) (hA' : Continuous A')
    (hC : ∀ t, ‖A t‖ ≤ C) (hC' : ∀ t, ‖A' t‖ ≤ C')
    (hD : ∀ t ∈ Icc (0 : ℝ) T, ‖A t - A' t‖ ≤ D) :
    ‖dysonSecondRev A T + dysonSecond A' T
        - (∫ t in (0 : ℝ)..T, A t) * (∫ t in (0 : ℝ)..T, A t)‖
      ≤ (C + C') * D * T ^ 2 := by
  have hsum := dysonSecond_add_rev hA T
  have hkey : dysonSecondRev A T + dysonSecond A' T
      - (∫ t in (0 : ℝ)..T, A t) * (∫ t in (0 : ℝ)..T, A t)
      = dysonSecond A' T - dysonSecond A T := by
    rw [← hsum]; abel
  rw [hkey]
  have := norm_dysonSecond_sub_le (A := A') (A' := A) hT hA' hA hC' hC
    (fun t ht => by
      have h := hD t ht
      rw [← norm_neg, neg_sub] at h
      exact h)
  exact this.trans (le_of_eq (by ring))

/-! ### Why that hypothesis is restricted to the window

`norm_primitive_sub_le`, `norm_dysonSecond_sub_le` and
`norm_dysonPair_sub_sq_le` ask for `‖A t − A' t‖ ≤ D` **on `[0,T]`**, not on
the line. The `A, A'` a rectangle hands them are the same component of a
connection read at two values of the transverse coordinate, and what makes `D`
small is joint continuity at the corner — which is a *local* statement.

That is a reason, and a reason in a docstring is not checked by anything
(`unconstrained_square_refuted` and `cubic_rate_refuted` are this road's two
earlier lessons on the point). So it is a theorem instead: `sinShift` below is
bounded by `1` and jointly continuous, and yet for **every** `ε > 0` its two
transverse slices differ somewhere by the full amplitude. A global hypothesis
with `D → 0` is therefore unsatisfiable for a perfectly ordinary field, and the
window restriction is not a convenience. -/

/-- `A(s,t) = sin(s·t)` — bounded, jointly continuous, and with no uniform
transverse modulus. -/
noncomputable def sinShift : ℝ → ℝ → ℝ := fun s t => Real.sin (s * t)

theorem sinShift_continuous : Continuous (Function.uncurry sinShift) :=
  Real.continuous_sin.comp (continuous_fst.mul continuous_snd)

theorem sinShift_bounded (s t : ℝ) : ‖sinShift s t‖ ≤ 1 := by
  rw [sinShift, Real.norm_eq_abs]
  exact Real.abs_sin_le_one _

/-- **No global transverse modulus.** However small `ε` is, the slices
`sinShift 0 ·` and `sinShift ε ·` are a full amplitude apart somewhere on the
line — at `t = π/(2ε)`, which runs off to infinity exactly as `ε` shrinks.

So `∀ t, ‖A t − A' t‖ ≤ D` cannot be had with `D → 0` for this field, while
`∀ t ∈ Icc 0 ε, …` can (by continuity at the corner). This is the theorem the
window restriction above rests on. -/
theorem sinShift_no_global_modulus {ε : ℝ} (hε : 0 < ε) :
    ∃ t : ℝ, ‖sinShift 0 t - sinShift ε t‖ = 1 := by
  refine ⟨Real.pi / (2 * ε), ?_⟩
  have h : ε * (Real.pi / (2 * ε)) = Real.pi / 2 := by
    field_simp
  rw [sinShift, sinShift, h, zero_mul, Real.sin_zero, Real.sin_pi_div_two,
    zero_sub, norm_neg, Real.norm_eq_abs, abs_one]

/-- **The window version is satisfiable for the same field** — the positive
half of the pair, so the restriction is shown to be exactly the right
weakening rather than merely a weaker one. On `[0,ε]` the two slices differ by
at most `ε²`. -/
theorem sinShift_window_modulus {ε : ℝ} (hε : 0 ≤ ε) :
    ∀ t ∈ Set.Icc (0 : ℝ) ε, ‖sinShift 0 t - sinShift ε t‖ ≤ ε ^ 2 := by
  intro t ht
  rw [sinShift, sinShift, zero_mul, Real.sin_zero, zero_sub, norm_neg,
    Real.norm_eq_abs]
  calc |Real.sin (ε * t)| ≤ |ε * t| := Real.abs_sin_le_abs
    _ = ε * t := by rw [abs_of_nonneg (mul_nonneg hε ht.1)]
    _ ≤ ε * ε := mul_le_mul_of_nonneg_left ht.2 hε
    _ = ε ^ 2 := by ring


/-- **The collapse, read at the two STARRED squares.**

`secondOrder_model_collapses` needs `R² + B²` — the two *forward* edges. What
the Dyson pairing actually produces is `L²` and `U²`, the two *starred* ones
(`norm_dysonPair_sub_sq_le` builds its square out of the reversed coefficient).
Converting one into the other through norms costs two more estimates; this
identity does it exactly instead, since `L² − R²` and `U² − B²` are themselves
built from the transverse differences `L + R` and `U + B`:

    L² − R² = (L+R)L + L(L+R) − (L+R)²

and likewise for `U`, `B`. So the same four leftovers absorb them, and the
whole second-order part still collapses onto the single bracket `⁅R,B⁆`. -/
theorem secondOrder_model_collapses_star (L U R B : 𝔸) :
    (L * L + U * U) + (L * U + L * R + L * B + U * R + U * B + R * B)
      = (⁅R, B⁆
          + (⁅U + B, R⁆ + (L + R) * (U + B) + (L + R) * R + (U + B) * B))
        + (((L + R) * L + L * (L + R) - (L + R) * (L + R))
            + ((U + B) * U + U * (U + B) - (U + B) * (U + B))) := by
  rw [← secondOrder_model_collapses L U R B]
  noncomm_ring

/-! ## The Dyson term's own size

The two lemmas above *compare* Dyson terms. The four-factor product expansion
(`SecondOrder.norm_mul4_sub_second_order_le`) needs each factor's second-order
term bounded on its own, which no earlier estimate supplies: `q₀ … q₃` are
inputs there, not outputs. Both bounds are the crude `C²T²` — one `C·T` for
the primitive, one for the outer integral — which is all the assembly needs,
since every `q` enters the budget multiplied by something already `O(area)`. -/

/-- **The Dyson term's crude size**: `‖dysonSecond A T‖ ≤ C²·T²`. -/
theorem norm_dysonSecond_le {A : ℝ → 𝔸} {C T : ℝ} (hT : 0 ≤ T) (hCnn : 0 ≤ C)
    (hA : Continuous A) (hC : ∀ t, ‖A t‖ ≤ C) :
    ‖dysonSecond A T‖ ≤ C ^ 2 * T ^ 2 := by
  have hinner : ∀ t ∈ Set.uIoc (0 : ℝ) T,
      ‖A t * (∫ u in (0 : ℝ)..t, A u)‖ ≤ C ^ 2 * T := by
    intro t ht
    have ht' : t ∈ Ioc (0 : ℝ) T := by rwa [Set.uIoc_of_le hT] at ht
    have hprim : ‖∫ u in (0 : ℝ)..t, A u‖ ≤ C * T := by
      have h := intervalIntegral.norm_integral_le_of_norm_le_const
        (f := A) (a := (0 : ℝ)) (b := t) (fun u _ => hC u)
      rw [sub_zero, abs_of_pos ht'.1] at h
      exact h.trans (mul_le_mul_of_nonneg_left ht'.2 hCnn)
    calc ‖A t * (∫ u in (0 : ℝ)..t, A u)‖
        ≤ ‖A t‖ * ‖∫ u in (0 : ℝ)..t, A u‖ := norm_mul_le _ _
      _ ≤ C * (C * T) := mul_le_mul (hC t) hprim (norm_nonneg _) hCnn
      _ = C ^ 2 * T := by ring
  have h := intervalIntegral.norm_integral_le_of_norm_le_const
    (f := fun t => A t * (∫ u in (0 : ℝ)..t, A u)) (a := (0 : ℝ)) (b := T) hinner
  rw [sub_zero, abs_of_nonneg hT] at h
  calc ‖dysonSecond A T‖ = ‖∫ t in (0 : ℝ)..T, A t * (∫ u in (0 : ℝ)..t, A u)‖ := by
        rw [dysonSecond]
    _ ≤ C ^ 2 * T * T := h
    _ = C ^ 2 * T ^ 2 := by ring

/-- **The reversed Dyson term's crude size** — the same bound, the same proof
with the two factors of the integrand swapped. -/
theorem norm_dysonSecondRev_le {A : ℝ → 𝔸} {C T : ℝ} (hT : 0 ≤ T) (hCnn : 0 ≤ C)
    (hA : Continuous A) (hC : ∀ t, ‖A t‖ ≤ C) :
    ‖dysonSecondRev A T‖ ≤ C ^ 2 * T ^ 2 := by
  have hinner : ∀ t ∈ Set.uIoc (0 : ℝ) T,
      ‖(∫ u in (0 : ℝ)..t, A u) * A t‖ ≤ C ^ 2 * T := by
    intro t ht
    have ht' : t ∈ Ioc (0 : ℝ) T := by rwa [Set.uIoc_of_le hT] at ht
    have hprim : ‖∫ u in (0 : ℝ)..t, A u‖ ≤ C * T := by
      have h := intervalIntegral.norm_integral_le_of_norm_le_const
        (f := A) (a := (0 : ℝ)) (b := t) (fun u _ => hC u)
      rw [sub_zero, abs_of_pos ht'.1] at h
      exact h.trans (mul_le_mul_of_nonneg_left ht'.2 hCnn)
    calc ‖(∫ u in (0 : ℝ)..t, A u) * A t‖
        ≤ ‖∫ u in (0 : ℝ)..t, A u‖ * ‖A t‖ := norm_mul_le _ _
      _ ≤ (C * T) * C := mul_le_mul hprim (hC t) (norm_nonneg _) (by positivity)
      _ = C ^ 2 * T := by ring
  have h := intervalIntegral.norm_integral_le_of_norm_le_const
    (f := fun t => (∫ u in (0 : ℝ)..t, A u) * A t) (a := (0 : ℝ)) (b := T) hinner
  rw [sub_zero, abs_of_nonneg hT] at h
  calc ‖dysonSecondRev A T‖ = ‖∫ t in (0 : ℝ)..T, (∫ u in (0 : ℝ)..t, A u) * A t‖ := by
        rw [dysonSecondRev]
    _ ≤ C ^ 2 * T * T := h
    _ = C ^ 2 * T ^ 2 := by ring

-- Type-check verification (Core Principle 6)
#check @dysonSecond
#check @dysonSecond_const
#check @const_second_order_model
#check @norm_transport_sub_second_order_le
#check @dysonSecondRev
#check @star_dysonSecond
#check @norm_star_transport_sub_second_order_le
#check @dysonSecond_sub_rev
#check @dysonSecond_add_rev
#check @crossSum_decomp
#check @secondOrder_model_collapses
#check @norm_primitive_sub_le
#check @norm_dysonSecond_sub_le
#check @norm_dysonPair_sub_sq_le
#check @sinShift_no_global_modulus

-- Inline probe (Core Principle 6): at the zero window the Dyson term
-- vanishes, so the second-order statement degenerates to `‖1 − 1‖ ≤ 0`.
example (A : ℝ → 𝔸) : dysonSecond A 0 = 0 := by
  rw [dysonSecond, intervalIntegral.integral_same]

end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryBundleLift
assert_no_sorry dysonSecond_const
assert_no_sorry const_second_order_model
assert_no_sorry norm_transport_sub_second_order_le
assert_no_sorry star_dysonSecond
assert_no_sorry norm_star_transport_sub_second_order_le
assert_no_sorry dysonSecond_sub_rev
assert_no_sorry dysonSecond_eq_rev_const
assert_no_sorry dysonSecond_add_rev
assert_no_sorry crossSum_decomp
assert_no_sorry secondOrder_model_collapses
assert_no_sorry norm_primitive_sub_le
assert_no_sorry norm_dysonSecond_sub_le
assert_no_sorry norm_dysonPair_sub_sq_le
assert_no_sorry sinShift_no_global_modulus
assert_no_sorry sinShift_window_modulus
assert_no_sorry norm_dysonSecond_le
assert_no_sorry norm_dysonSecondRev_le
assert_no_sorry secondOrder_model_collapses_star
end PhysProof.UnitaryBundleLift
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift
assert_pure_kernel dysonSecond_const
assert_pure_kernel const_second_order_model
assert_pure_kernel norm_transport_sub_second_order_le
assert_pure_kernel star_dysonSecond
assert_pure_kernel norm_star_transport_sub_second_order_le
assert_pure_kernel dysonSecond_sub_rev
assert_pure_kernel dysonSecond_eq_rev_const
assert_pure_kernel dysonSecond_add_rev
assert_pure_kernel crossSum_decomp
assert_pure_kernel secondOrder_model_collapses
assert_pure_kernel norm_primitive_sub_le
assert_pure_kernel norm_dysonSecond_sub_le
assert_pure_kernel norm_dysonPair_sub_sq_le
assert_pure_kernel sinShift_no_global_modulus
assert_pure_kernel sinShift_window_modulus
assert_pure_kernel norm_dysonSecond_le
assert_pure_kernel norm_dysonSecondRev_le
assert_pure_kernel secondOrder_model_collapses_star
end PhysProof.UnitaryBundleLift
-- ============================================================
