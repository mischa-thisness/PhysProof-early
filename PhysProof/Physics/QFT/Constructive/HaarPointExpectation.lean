/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: haar_point_expectation
label: The Haar-point plaquette expectation vanishes (center trick)
phase: 4
difficulty: medium
blocks:
blockedBy: plaquette_expectation
desc: road-003 U5 — the s888 U4 statement finding upgraded to theorem grade. At β = 0 the Wilson-Gibbs measure collapses to product Haar (gibbsMeasure_zero, wilsonGibbs_zero — density exp(0) = 1, Z = 1, both PROVED) and the plaquette expectation is EXACTLY zero, by the SU(2) center trick: left-translating one plaquette edge by −1 ∈ SU(2) negates the observable while preserving the measure (Haar left-invariance through pi.isMulLeftInvariant), so ⟨W_p⟩ = −⟨W_p⟩ = 0. No character theory needed — the center element replaces Schur orthogonality for SU(2). haar_point_refutes_positivity is the kernel-checked refutation: a WilsonLoopExpectation instance built from THIS integral at β = 0 cannot satisfy expectation_pos.
relevance: Non-degeneracy for road-003: the framework computes an exact nontrivial closed-form value (0, the known physical answer at infinite coupling distance), which no assumed-fields instance ever exhibited. Also the formal floor under U4b: any honest instance must carry β > 0 in its statement.
diffRationale: Medium — the analytic content is one Mathlib lemma (integral_eq_zero_of_mul_left_eq_neg); the work is the invariance instance chain (suHaar re-export, pi transfer) and the pointwise center computation through the coercion.
ref: road-2026-08-26-003 U5; PlaquetteExpectation.lean; LatticeGaugeTheory.lean WilsonLoopExpectation.expectation_pos
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-26
---
# The plaquette expectation at the Haar point is exactly zero

The U4 statement audit argued that `expectation_pos` fails at `β = 0`
"by character orthogonality". This module removes the argument's one
unformalized step by proving it — and for `SU(2)` no character theory is
needed. The center element `−1 ∈ SU(2)` left-translated onto a single
plaquette edge negates the observable pointwise while preserving the
product Haar measure, so the expectation equals its own negation.

`β = 0` is reached honestly: `gibbsMeasure_zero` proves the Gibbs
engine collapses to its base measure at zero coupling (density `1`,
partition function `1`), so `wilsonGibbs P 0` IS the configuration
measure, and the whole chain from the constructed measure to the exact
value is kernel-checked.
-/

import PhysProof.Physics.QFT.Constructive.PlaquetteExpectation
import Mathlib.MeasureTheory.Group.Integral

set_option autoImplicit false

namespace PhysProof
namespace WilsonGibbs

open MeasureTheory WilsonConfiguration Matrix

/-! ## The β = 0 collapse of the Gibbs engine -/

section Generic

variable {X : Type*} [MeasurableSpace X]

/-- **At `β = 0` the Gibbs measure IS the base measure** — the density is
`exp 0 = 1` and the partition function is the total mass `1`. -/
theorem gibbsMeasure_zero (μ : Measure X) [IsProbabilityMeasure μ]
    (S : X → ℝ) : gibbsMeasure μ S 0 = μ := by
  have hden : (fun x => ENNReal.ofReal (Real.exp (-0 * S x)))
      = (1 : X → ENNReal) := by
    funext x; simp
  have hz : partitionZ μ S 0 = 1 := by
    unfold partitionZ
    simp [integral_const, probReal_univ]
  unfold gibbsMeasure
  rw [hden, hz, withDensity_one]
  simp

end Generic

/-! ## The Haar point of the Wilson–Gibbs measure -/

section Wilson

variable {N : ℕ} {E : Type*} [Fintype E]

/-- At `β = 0` the Wilson–Gibbs measure is the product Haar measure. -/
theorem wilsonGibbs_zero (P : Finset (Fin 4 → E × Bool)) :
    wilsonGibbs (N := N) (E := E) P 0 = configMeasure N E :=
  gibbsMeasure_zero _ _

/-- **`−1 ∈ SU(2)`** — the nontrivial center element: unitary
(`(−1)ᴴ(−1) = 1`) with determinant `(−1)² = 1`. -/
noncomputable def negOneSU2 : GaugeGroup 2 :=
  ⟨-1, by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    constructor
    · rw [Matrix.mem_unitaryGroup_iff', star_neg, star_one, neg_mul_neg,
        one_mul]
    · simp [Matrix.det_neg]⟩

/-- The coerced matrix of `negOneSU2` is `−1`. -/
@[simp] theorem coe_negOneSU2 :
    ((negOneSU2 : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) = -1 := rfl

/-- **The center flip**: the gauge configuration that is `−1` on one
chosen edge and `1` everywhere else. Left-multiplying by it is the
measure-preserving map of the center trick. -/
noncomputable def centerFlip [DecidableEq E] (e₀ : E) : ConfigSpace 2 E :=
  Function.update (1 : ConfigSpace 2 E) e₀ negOneSU2

/-- **The pointwise center trick**: for a plaquette that traverses the
flipped edge exactly once (forward at position `0`, the other three
edges distinct from it), the center flip negates the plaquette
observable — the `−1` commutes out of the holonomy product and the
trace is linear. -/
theorem plaqObservable_centerFlip_mul [DecidableEq E] (e₀ : E)
    (p : Fin 4 → E × Bool) (hp0 : p 0 = (e₀, true))
    (h1 : (p 1).1 ≠ e₀) (h2 : (p 2).1 ≠ e₀) (h3 : (p 3).1 ≠ e₀)
    (U : ConfigSpace 2 E) :
    plaqObservable p (centerFlip e₀ * U) = -plaqObservable p U := by
  have hedge0 : edgeFactor (centerFlip e₀ * U) (p 0)
      = negOneSU2 * edgeFactor U (p 0) := by
    rw [hp0]
    unfold edgeFactor
    simp [centerFlip, Function.update_apply]
  have hedge : ∀ i : Fin 4, (p i).1 ≠ e₀ →
      edgeFactor (centerFlip e₀ * U) (p i) = edgeFactor U (p i) := by
    intro i hi
    have happ : (centerFlip e₀ * U) (p i).1 = U (p i).1 := by
      simp [centerFlip, Function.update_apply, hi]
    unfold edgeFactor
    rw [happ]
  have hhol : plaqHolonomy (centerFlip e₀ * U) p
      = negOneSU2 * plaqHolonomy U p := by
    unfold plaqHolonomy
    rw [hedge0, hedge 1 h1, hedge 2 h2, hedge 3 h3]
    group
  unfold plaqObservable
  rw [hhol]
  have hcoe : ((negOneSU2 * plaqHolonomy U p : GaugeGroup 2)
      : Matrix (Fin 2) (Fin 2) ℂ)
      = -((plaqHolonomy U p : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) := by
    simp [neg_one_mul]
  rw [hcoe, Matrix.trace_neg, Complex.neg_re, mul_neg]

/-- **The Haar-point expectation vanishes** — the center trick against
the left-invariant product Haar measure: the flip negates the observable
and preserves the measure, so the integral equals its own negation. -/
theorem plaqExpectation_haar_zero [DecidableEq E]
    (P : Finset (Fin 4 → E × Bool)) (e₀ : E) (p : Fin 4 → E × Bool)
    (hp0 : p 0 = (e₀, true)) (h1 : (p 1).1 ≠ e₀) (h2 : (p 2).1 ≠ e₀)
    (h3 : (p 3).1 ≠ e₀) :
    plaqExpectation (N := 2) (E := E) P 0 p = 0 := by
  unfold plaqExpectation
  rw [wilsonGibbs_zero]
  exact integral_eq_zero_of_mul_left_eq_neg (g := centerFlip e₀)
    (fun U => plaqObservable_centerFlip_mul e₀ p hp0 h1 h2 h3 U)

/-- **The SU(2) 2×2-lattice anchor at the Haar point**: the expectation
of the genuine anchor plaquette at `β = 0` is exactly `0` — the known
physical value, computed by the constructed machinery. -/
theorem su2_haar_point_anchor :
    plaqExpectation (N := 2) (E := Fin 8) {anchorPlaquette} 0
      anchorPlaquette = 0 :=
  plaqExpectation_haar_zero {anchorPlaquette} 0 anchorPlaquette rfl
    (by decide) (by decide) (by decide)

/-- **The kernel-checked form of the s888 statement finding**: strict
positivity of the constructed Wilson-loop expectation FAILS at the Haar
point, so any `WilsonLoopExpectation` instance whose `expectation` is
this integral at `β = 0` cannot satisfy `expectation_pos`. The honest
instance (road-003 U4b) must carry `β > 0` in its statement. -/
theorem haar_point_refutes_positivity :
    ¬ (0 < plaqExpectation (N := 2) (E := Fin 8) {anchorPlaquette} 0
      anchorPlaquette) := by
  rw [su2_haar_point_anchor]
  exact lt_irrefl 0

-- Type-check verification (Core Principle 6)
#check @gibbsMeasure_zero
#check @wilsonGibbs_zero
#check @negOneSU2
#check @plaqObservable_centerFlip_mul
#check @plaqExpectation_haar_zero
#check @su2_haar_point_anchor
#check @haar_point_refutes_positivity

end Wilson

end WilsonGibbs
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.WilsonGibbs
assert_no_sorry gibbsMeasure_zero
assert_no_sorry plaqObservable_centerFlip_mul
assert_no_sorry plaqExpectation_haar_zero
assert_no_sorry su2_haar_point_anchor
assert_no_sorry haar_point_refutes_positivity
end PhysProof.WilsonGibbs
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.WilsonGibbs
assert_pure_kernel gibbsMeasure_zero
assert_pure_kernel plaqObservable_centerFlip_mul
assert_pure_kernel plaqExpectation_haar_zero
assert_pure_kernel su2_haar_point_anchor
assert_pure_kernel haar_point_refutes_positivity
end PhysProof.WilsonGibbs
-- ============================================================
