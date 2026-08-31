/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: loop_observable_nondegenerate
label: The Wilson observable is not almost-everywhere zero
phase: 4
difficulty: medium
blocks:
blockedBy: rectangle_expectation
desc: road-003 U4b sub-unit (ii), the non-degeneracy half — the VALUE of g′(β) proved positive. At the identity configuration every edge factor is 1, so the holonomy of ANY loop is 1 and the observable is exactly 1 (for N > 0); the integrand f²·exp(β·f) is then continuous, non-negative, and strictly positive at that point, so its integral against product Haar is positive because Haar is an open-positive measure. The one shim needed: suHaar is a def, which hides haarMeasure's IsOpenPosMeasure instance, so it is re-exported the same way s888 re-exported left-invariance.
relevance: The single-plaquette positivity route for U4b-ii is g(β) = E[f·exp(βf)] with g(0) = 0 and g′(β) = E[f²·exp(βf)] > 0. GibbsDensityIntegral.lean removed the normalizer from the question; RectangleHaarPoint.lean proved g(0) = 0 for the whole odd-traversal family; this proves the g′ VALUE is positive. What is left is the analytic step alone — that this integral IS the derivative — via differentiation under the integral sign against a fixed probability measure on a compact space.
diffRationale: Medium. The mathematics is short once the right Mathlib lemma is named (integral_pos_iff_support_of_nonneg reduces it to the measure of the support, and IsOpenPosMeasure closes that); the work is the identity-configuration computation and noticing that the def wrapper hides the instance.
ref: road-2026-08-26-003 U4b-ii; GibbsDensityIntegral.lean; RectangleHaarPoint.lean; WilsonConfiguration.lean suHaar
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# `g′ > 0`, as a value

The single-plaquette route to road-003 U4b-ii is

```
g(β) = E[f · exp(β f)]     g(0) = 0     g′(β) = E[f² · exp(β f)] > 0
```

and it has three separable obligations. Two are now closed:

* **the normalizer** — `GibbsDensityIntegral.lean` proves the sign of a Gibbs
  expectation is the sign of a base-measure integral, so `Z` is out of it;
* **`g(0) = 0`** — `RectangleHaarPoint.lean` proves it for every rectangle
  traversing some link an odd number of times, not just one plaquette.

This file closes the third: **the number `E[f²·exp(βf)]` is positive.**

The argument is short and its two halves are both about non-degeneracy rather
than analysis:

1. **The observable is `1` somewhere.** At the identity configuration every
   edge factor is `1` (forward) or `1⁻¹ = 1` (backward), so the holonomy of
   *any* oriented edge list is `1`, `tr 1 = N`, and `f = (1/N)·N = 1`.
   `loopObservable_one`.
2. **Haar sees open sets.** `f²·exp(βf)` is continuous and non-negative, so
   `{x : 0 < h x}` is open and non-empty, and an `IsOpenPosMeasure` gives it
   positive mass. `integral_pos_iff_support_of_nonneg` turns the integral into
   exactly that measure.

**One shim.** `suHaar` is a `def`, which hides `haarMeasure`'s
`IsOpenPosMeasure` instance from search — the same trap s888 hit with
left-invariance and fixed the same way. `Measure.pi` then inherits it.

**What is left of sub-unit (ii)** is now the analytic step *alone*: that this
positive number is the derivative of `g`. Differentiation under the integral
sign against a fixed probability measure on a compact space, where the
domination hypothesis is easy because everything in sight is bounded. No
normalizer, no `g(0)`, no non-degeneracy — those are done.
-/

import PhysProof.Physics.QFT.Constructive.RectangleExpectation
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace LatticeRectangle

open MeasureTheory Matrix WilsonConfiguration WilsonGibbs

/-! ## The shim: an open-positive Haar measure behind a `def` -/

/-- `suHaar` is open-positive — `haarMeasure`'s own instance, re-exported
because `suHaar` is a `def` and instance search does not unfold it. Exactly
the situation s888 documented for `IsMulLeftInvariant`; `Measure.pi` inherits
open-positivity from the factors through `pi.isOpenPosMeasure`. -/
instance suHaar_isOpenPosMeasure (N : ℕ) : (suHaar N).IsOpenPosMeasure := by
  unfold suHaar
  infer_instance

/-! ## The identity configuration -/

variable {N : ℕ} {E : Type*}

@[simp] theorem edgeFactor_one (eb : E × Bool) :
    edgeFactor (1 : ConfigSpace N E) eb = 1 := by
  unfold edgeFactor
  by_cases h : eb.2 <;> simp [h]

/-- **The holonomy of any loop at the identity configuration is the
identity** — every edge factor is `1`, forward or backward. -/
@[simp] theorem loopHolonomy_one (l : List (E × Bool)) :
    loopHolonomy (1 : ConfigSpace N E) l = 1 := by
  induction l with
  | nil => rfl
  | cons eb t ih => rw [loopHolonomy_cons, edgeFactor_one, ih, one_mul]

/-- **The observable is exactly `1` at the identity configuration** (for
`N > 0`): `tr 1 = N` and the normalization is `1/N`. This is the point that
makes the integrand non-degenerate. -/
theorem loopObservable_one (hN : 0 < N) (l : List (E × Bool)) :
    loopObservable (N := N) l (1 : ConfigSpace N E) = 1 := by
  have hN' : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hN.ne'
  simp [loopObservable, Matrix.trace_one]
  field_simp

/-! ## A positive integral from an open-positive measure -/

/-- A continuous non-negative function that is positive *somewhere* has a
positive integral, against any finite open-positive measure. The support
contains a non-empty open set, and that is all `IsOpenPosMeasure` needs. -/
theorem integral_pos_of_continuous_nonneg {X : Type*} [TopologicalSpace X]
    [MeasurableSpace X] [BorelSpace X] (μ : Measure X) [IsFiniteMeasure μ]
    [μ.IsOpenPosMeasure] (h : X → ℝ) (hc : Continuous h) (hnn : 0 ≤ h)
    (hi : Integrable h μ) (x₀ : X) (hx : 0 < h x₀) : 0 < ∫ x, h x ∂μ := by
  rw [integral_pos_iff_support_of_nonneg hnn hi]
  have hopen : IsOpen {x | 0 < h x} := isOpen_lt continuous_const hc
  have hsub : {x | 0 < h x} ⊆ Function.support h := fun x hx' => ne_of_gt hx'
  exact lt_of_lt_of_le (hopen.measure_pos μ ⟨x₀, hx⟩) (measure_mono hsub)

/-! ## `g′(β) > 0` as a value -/

/-- **The `g′` integrand is positive on average.** `f²·exp(β·f)` is continuous
and non-negative, and it equals `exp β > 0` at the identity configuration, so
its integral against product Haar is strictly positive — for every `β`, every
loop, and every `N > 0`.

This is the third and last non-analytic obligation of the single-plaquette
positivity route for road-003 U4b-ii. -/
theorem integral_sq_exp_loopObservable_pos [Fintype E] (hN : 0 < N)
    (l : List (E × Bool)) (β : ℝ) :
    0 < ∫ U, (loopObservable (N := N) l U) ^ 2 *
          Real.exp (β * loopObservable (N := N) l U) ∂(configMeasure N E) := by
  set h : ConfigSpace N E → ℝ :=
    fun U => (loopObservable (N := N) l U) ^ 2 *
      Real.exp (β * loopObservable (N := N) l U) with hh
  have hcont : Continuous h := by
    have hf := continuous_loopObservable (N := N) (E := E) l
    exact (hf.pow 2).mul (Real.continuous_exp.comp (continuous_const.mul hf))
  have hnn : 0 ≤ h := fun U => by
    exact mul_nonneg (sq_nonneg _) (Real.exp_pos _).le
  -- bounded + continuous against a probability measure, via the s888 brick
  have hint : Integrable h (configMeasure N E) := by
    obtain ⟨M, _, hM⟩ := exists_abs_le h hcont
    exact Integrable.mono' (integrable_const M) hcont.aestronglyMeasurable
      (Filter.Eventually.of_forall fun U => by
        rw [Real.norm_eq_abs]; exact hM U)
  have hx : 0 < h (1 : ConfigSpace N E) := by
    rw [hh]
    simp only [loopObservable_one hN l, one_pow, one_mul, mul_one]
    exact Real.exp_pos _
  exact integral_pos_of_continuous_nonneg _ h hcont hnn hint 1 hx

-- Type-check verification (Core Principle 6)
#check @loopHolonomy_one
#check @loopObservable_one
#check @integral_pos_of_continuous_nonneg
#check @integral_sq_exp_loopObservable_pos

end LatticeRectangle
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.LatticeRectangle
assert_no_sorry loopHolonomy_one
assert_no_sorry loopObservable_one
assert_no_sorry integral_pos_of_continuous_nonneg
assert_no_sorry integral_sq_exp_loopObservable_pos
end PhysProof.LatticeRectangle
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.LatticeRectangle
assert_pure_kernel loopObservable_one
assert_pure_kernel integral_sq_exp_loopObservable_pos
end PhysProof.LatticeRectangle
-- ============================================================
