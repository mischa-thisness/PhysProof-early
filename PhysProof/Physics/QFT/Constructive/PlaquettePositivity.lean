/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: plaquette_positivity
label: expectation_pos, proved for the constructed measure at β > 0
phase: 4
difficulty: hard
blocks:
blockedBy: haar_moment_derivative
desc: road-003 U4b sub-unit (ii), CLOSED — the plaquette expectation against the constructed Wilson-Gibbs measure is strictly positive for every β > 0. The last step is the bookkeeping the four analytic obligations were waiting on: for a single-plaquette family the action is exactly S = 1 − f, so exp(−βS) = exp(−β)·exp(βf), the constant factors out of the integral, and the sign reduction turns positivity of the expectation into positivity of the Haar moment g(β) — which is positive for β > 0 because g(0) = 0 (the SU(2) center trick) and g′ > 0 everywhere (differentiation under the integral sign).
relevance: This is the field s888 proved CANNOT hold at β = 0 (haar_point_refutes_positivity), stated with the β > 0 that refutation forced. It is the mathematical content of an honest WilsonLoopExpectation instance; what is left for U4b-iii is the design question of where β lives in that structure, which is a change to a published type and therefore a proposal rather than an edit.
diffRationale: Hard by position — it is the join of four separately-hard obligations — and short by execution, because each was landed as a reusable theorem first. The only new mathematics is the single-plaquette action identity and the exponential split.
ref: road-2026-08-26-003 U4b-ii; HaarMomentDerivative.lean; GibbsDensityIntegral.lean; HaarPointExpectation.lean haar_point_refutes_positivity
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# `expectation_pos`, at last, and only at `β > 0`

s888 proved that strict positivity of the constructed Wilson-loop expectation
**fails at the Haar point** — `haar_point_refutes_positivity`. That refutation
is what forced the `β > 0` this file carries: the statement is not "the
expectation is positive", it is "the expectation is positive *for* `β > 0`",
and the difference is a theorem rather than a caveat.

The chain, each link proved separately and reused here:

| step | where |
|---|---|
| `S = 1 − f` for a single-plaquette family | `wilsonGibbsAction_singleton`, below |
| `exp(−β·S) = exp(−β)·exp(β·f)`, constant factors out | `plaqIntegrand_eq`, below |
| the normalizer cannot change a sign | `GibbsDensityIntegral.gibbs_expectation_pos_iff` |
| `g(0) = 0` by the `SU(2)` center trick | `HaarPointExpectation.plaqExpectation_haar_zero` |
| `g′ > 0` as a value | `LoopObservableNondegenerate` |
| `g′` *is* the derivative | `HaarMomentDerivative.hasDerivAt_haarMoment` |

**The honest reading.** `plaqExpectation_pos` is the `expectation_pos` field of
`WilsonLoopExpectation` — for *this* measure, at *this* β range, on a plaquette
traversing the flipped link once. It is not an instance of that structure.
`WilsonLoopExpectation` as written **cannot express** a `β > 0` restriction at
all, which is exactly why s888 called every existing instance spec-level data;
deciding where `β` should live in it is sub-unit (iii), a change to a published
type, and therefore a proposal rather than an edit.
-/

import PhysProof.Physics.QFT.Constructive.HaarMomentDerivative
import PhysProof.Physics.QFT.Constructive.GibbsDensityIntegral
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace LatticeRectangle

open MeasureTheory Matrix WilsonConfiguration WilsonGibbs

variable {N : ℕ} {E : Type*} [Fintype E]

/-! ## The single-plaquette action -/

/-- **For a one-plaquette family the action is exactly `1 − f`.** This is the
identity the whole positivity argument turns on: it makes the Gibbs density
`exp(−β)·exp(β·f)`, whose constant factor is invisible to a sign. -/
theorem wilsonGibbsAction_singleton (p : Fin 4 → E × Bool)
    (U : ConfigSpace N E) :
    wilsonGibbsAction {p} U = 1 - plaqObservable (N := N) p U := by
  simp [wilsonGibbsAction, plaqObservable]

/-- The four-edge list of a plaquette tuple has the plaquette's observable —
so the `haarMoment` machinery, which is stated for lists, applies to it. -/
theorem loopObservable_ofPlaq (p : Fin 4 → E × Bool) (U : ConfigSpace N E) :
    loopObservable (N := N) [p 0, p 1, p 2, p 3] U = plaqObservable p U := by
  simp [loopObservable, plaqObservable, loopHolonomy, plaqHolonomy, mul_assoc]

/-- The Gibbs integrand of a single-plaquette family, split. -/
theorem plaqIntegrand_eq (p : Fin 4 → E × Bool) (β : ℝ)
    (U : ConfigSpace N E) :
    Real.exp (-β * wilsonGibbsAction {p} U) * plaqObservable (N := N) p U
      = Real.exp (-β) *
        (plaqObservable (N := N) p U *
          Real.exp (β * plaqObservable (N := N) p U)) := by
  rw [wilsonGibbsAction_singleton]
  rw [show -β * (1 - plaqObservable (N := N) p U)
      = -β + β * plaqObservable (N := N) p U by ring, Real.exp_add]
  ring

/-! ## The theorem -/

/-- **The plaquette expectation is strictly positive for every `β > 0`.**

The `β > 0` is not decoration: s888's `haar_point_refutes_positivity` proves
the statement is *false* at `β = 0`, so no argument that ignores `β` can be
correct. `N = 2` because the vanishing at the Haar point runs on the `SU(2)`
center element.

The hypotheses on `p` are s888's: the plaquette traverses the flipped link
`e₀` once, forward, and its other three edges are distinct from it. -/
theorem plaqExpectation_pos [DecidableEq E] (e₀ : E) (p : Fin 4 → E × Bool)
    (hp0 : p 0 = (e₀, true)) (h1 : (p 1).1 ≠ e₀) (h2 : (p 2).1 ≠ e₀)
    (h3 : (p 3).1 ≠ e₀) {β : ℝ} (hβ : 0 < β) :
    0 < plaqExpectation (N := 2) (E := E) {p} β p := by
  -- the Haar moment of the plaquette's own edge list
  set l : List (E × Bool) := [p 0, p 1, p 2, p 3] with hl
  have hobs : ∀ U : ConfigSpace 2 E,
      loopObservable (N := 2) l U = plaqObservable (N := 2) p U :=
    fun U => loopObservable_ofPlaq p U
  -- g(0) = 0, from the s888 center trick
  have hzero : haarMoment (N := 2) (E := E) l 0 = 0 := by
    rw [haarMoment_zero]
    have h : plaqExpectation (N := 2) (E := E) {p} 0 p = 0 :=
      plaqExpectation_haar_zero {p} e₀ p hp0 h1 h2 h3
    unfold plaqExpectation at h
    rw [wilsonGibbs_zero] at h
    simpa [hobs] using h
  -- g(β) > 0
  have hpos : 0 < haarMoment (N := 2) (E := E) l β :=
    haarMoment_pos_of_zero (by norm_num) l hzero hβ
  -- transport through the sign reduction
  rw [show plaqExpectation (N := 2) (E := E) {p} β p
      = ∫ U, plaqObservable (N := 2) p U ∂(wilsonGibbs {p} β) from rfl]
  rw [show wilsonGibbs (N := 2) (E := E) {p} β
      = gibbsMeasure (configMeasure 2 E) (wilsonGibbsAction {p}) β from rfl]
  rw [gibbs_expectation_pos_iff (configMeasure 2 E) (wilsonGibbsAction {p})
    (continuous_wilsonGibbsAction {p}) β (plaqObservable (N := 2) p)]
  have hsplit : ∫ U, Real.exp (-β * wilsonGibbsAction {p} U) *
        plaqObservable (N := 2) p U ∂(configMeasure 2 E)
      = Real.exp (-β) * haarMoment (N := 2) (E := E) l β := by
    unfold haarMoment
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
    simp only [hobs]
    exact plaqIntegrand_eq p β U
  rw [hsplit]
  exact mul_pos (Real.exp_pos _) hpos

/-! ## The anchor, on both sides of `β = 0` -/

/-- **The SU(2) 2×2-lattice anchor is strictly positive for `β > 0`** — the
computable non-degeneracy obligation of road-003, on the positivity side. -/
theorem su2_plaqExpectation_pos {β : ℝ} (hβ : 0 < β) :
    0 < plaqExpectation (N := 2) (E := Fin 8) {anchorPlaquette} β
      anchorPlaquette :=
  plaqExpectation_pos 0 anchorPlaquette rfl (by decide) (by decide) (by decide)
    hβ

/-- **The whole arc in one statement.** The *same* anchor plaquette against the
*same* constructed measure is exactly `0` at `β = 0` and strictly positive for
every `β > 0`.

s888 proved the left half and called it a refutation of `expectation_pos`; it
was, of the version that quantifies over all `β`. This is what survives, and
the `β > 0` in it is forced by the very theorem that refuted the naive form —
not chosen to make an argument work. -/
theorem su2_anchor_zero_at_haar_positive_beyond :
    plaqExpectation (N := 2) (E := Fin 8) {anchorPlaquette} 0 anchorPlaquette = 0
      ∧ ∀ β : ℝ, 0 < β →
        0 < plaqExpectation (N := 2) (E := Fin 8) {anchorPlaquette} β
          anchorPlaquette :=
  ⟨su2_haar_point_anchor, fun _ hβ => su2_plaqExpectation_pos hβ⟩

-- Type-check verification (Core Principle 6)
#check @wilsonGibbsAction_singleton
#check @loopObservable_ofPlaq
#check @plaqExpectation_pos
#check @su2_anchor_zero_at_haar_positive_beyond

end LatticeRectangle
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.LatticeRectangle
assert_no_sorry wilsonGibbsAction_singleton
assert_no_sorry loopObservable_ofPlaq
assert_no_sorry plaqIntegrand_eq
assert_no_sorry plaqExpectation_pos
assert_no_sorry su2_plaqExpectation_pos
assert_no_sorry su2_anchor_zero_at_haar_positive_beyond
end PhysProof.LatticeRectangle
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.LatticeRectangle
assert_pure_kernel wilsonGibbsAction_singleton
assert_pure_kernel plaqExpectation_pos
assert_pure_kernel su2_anchor_zero_at_haar_positive_beyond
end PhysProof.LatticeRectangle
-- ============================================================
