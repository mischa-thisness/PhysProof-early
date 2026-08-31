/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: gibbs_density_integral
label: The Gibbs expectation as a density-weighted integral, and the sign reduction
phase: 4
difficulty: medium
blocks:
blockedBy: wilson_gibbs_measure
desc: road-003 U4b sub-unit (ii), the reduction step — the missing brick that turns an expectation against the CONSTRUCTED Gibbs measure back into an integral against its base measure. integral_gibbsMeasure unfolds the withDensity and the Z⁻¹ scaling in one theorem; gibbs_expectation_pos_iff then observes that Z > 0, so the SIGN of a Gibbs expectation is the sign of ∫ exp(−βS)·g against the base measure, with the normalization entirely gone. Applied to the Wilson-Gibbs measure this says: the positivity of a Wilson loop expectation at β is exactly the positivity of a HAAR integral.
relevance: The stated obstacle to road-003 U4b-ii is that expectation_pos needs β > 0 plus a real argument, and the naive route (g(β) = E[f·exp(βf)], g(0) = 0, g′ = E[f²·exp(βf)] > 0) is stated against the Gibbs measure, whose Z⁻¹ makes the β-dependence opaque. This removes Z from the question. What is left for (ii) is differentiation under the integral sign against a FIXED probability measure — a Mathlib-shaped problem rather than a normalization problem.
diffRationale: Medium. The content is one unfolding done carefully: integral_smul_measure past a real scalar cast through ℝ≥0∞, integral_withDensity_eq_integral_toReal_smul with its finiteness side condition, and toReal of ofReal of a positive exponential. The sign corollary is then free, and it is the half that matters.
ref: road-2026-08-26-003 U4b-ii; WilsonGibbsMeasure.lean gibbsMeasure; RectangleHaarPoint.lean
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# Taking the normalization out of the positivity question

`gibbsMeasure μ S β = (ofReal Z)⁻¹ • μ.withDensity (fun x => ofReal (exp (−β·S x)))`.

Every statement about how a Gibbs expectation depends on `β` has, so far, had
to look through both of those: a `withDensity` and a scalar whose value is
itself a `β`-dependent integral. That is the actual reason road-003 U4b-ii
reads as hard. The mathematics of the single-plaquette argument —

```
g(β) = E[f · exp(β f)],   g(0) = 0,   g′(β) = E[f² · exp(β f)] > 0
```

— is about a **fixed** measure. It is only the `Z⁻¹` that makes it look
otherwise.

`integral_gibbsMeasure` does the unfolding once:

```
∫ g dμ_β  =  Z⁻¹ · ∫ exp(−β·S)·g  dμ
```

and `gibbs_expectation_pos_iff` draws the consequence that matters: `Z > 0` is
already a theorem (`partitionZ_pos`, s888), so

```
0 < ∫ g dμ_β   ↔   0 < ∫ exp(−β·S)·g  dμ
```

The normalization is gone from the sign question. For the Wilson–Gibbs measure
the right-hand side is an integral against **product Haar**, which is the
measure `RectangleHaarPoint.lean` already knows how to compute with.

**What this is not.** It is not positivity. `g(0) = 0` is proved
(`wilsonW_haar_zero_of_ne` and its dual); `g′ > 0` is not, and that is
sub-unit (ii)'s remaining content. What changed is its shape: differentiation
under the integral sign against a fixed probability measure, rather than an
argument that has to carry a `β`-dependent normalizer through every step.
-/

import PhysProof.Physics.QFT.Constructive.WilsonGibbsMeasure
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace WilsonGibbs

open MeasureTheory

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [Nonempty X]
  [MeasurableSpace X] [BorelSpace X]

/-- **The Gibbs expectation, unfolded.** An integral against the constructed
Gibbs measure is `Z⁻¹` times the density-weighted integral against the base
measure. Both layers — the `withDensity` and the scalar rescaling — are
discharged here so that nothing downstream has to look through them. -/
theorem integral_gibbsMeasure (μ : Measure X) [IsProbabilityMeasure μ]
    (S : X → ℝ) (hS : Continuous S) (β : ℝ) (g : X → ℝ) :
    ∫ x, g x ∂(gibbsMeasure μ S β)
      = (partitionZ μ S β)⁻¹ * ∫ x, Real.exp (-β * S x) * g x ∂μ := by
  have hZ : 0 < partitionZ μ S β := partitionZ_pos μ S hS β
  have hmeas : Measurable fun x => ENNReal.ofReal (Real.exp (-β * S x)) :=
    (Real.measurable_exp.comp
      ((measurable_const.mul hS.measurable))).ennreal_ofReal
  have hlt : ∀ᵐ x ∂μ, ENNReal.ofReal (Real.exp (-β * S x)) < ⊤ :=
    Filter.Eventually.of_forall fun x => ENNReal.ofReal_lt_top
  rw [gibbsMeasure, integral_smul_measure,
    integral_withDensity_eq_integral_toReal_smul hmeas hlt]
  have hdens : ∀ x, (ENNReal.ofReal (Real.exp (-β * S x))).toReal • g x
      = Real.exp (-β * S x) * g x := by
    intro x
    rw [ENNReal.toReal_ofReal (Real.exp_pos _).le, smul_eq_mul]
  simp only [hdens]
  rw [ENNReal.toReal_inv, ENNReal.toReal_ofReal hZ.le, smul_eq_mul]

/-- **The sign reduction.** `Z > 0` is a theorem, so it cannot change a sign:
the Gibbs expectation of `g` is positive exactly when the density-weighted
integral against the base measure is.

This is the statement road-003 U4b-ii actually needs. It says the `β > 0`
positivity question is a question about an integral against a *fixed*
probability measure, with no normalizer in it. -/
theorem gibbs_expectation_pos_iff (μ : Measure X) [IsProbabilityMeasure μ]
    (S : X → ℝ) (hS : Continuous S) (β : ℝ) (g : X → ℝ) :
    0 < ∫ x, g x ∂(gibbsMeasure μ S β)
      ↔ 0 < ∫ x, Real.exp (-β * S x) * g x ∂μ := by
  rw [integral_gibbsMeasure μ S hS β g]
  exact mul_pos_iff_of_pos_left (inv_pos.mpr (partitionZ_pos μ S hS β))

/-! ## Specialized to the Wilson–Gibbs measure -/

section Wilson

open WilsonConfiguration

variable {N : ℕ} {E : Type*} [Fintype E]

/-- The Wilson–Gibbs expectation as a product-Haar integral times `Z⁻¹`. -/
theorem integral_wilsonGibbs (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (g : ConfigSpace N E → ℝ) :
    ∫ U, g U ∂(wilsonGibbs (N := N) (E := E) P β)
      = (partitionZ (configMeasure N E) (wilsonGibbsAction P) β)⁻¹
        * ∫ U, Real.exp (-β * wilsonGibbsAction P U) * g U ∂(configMeasure N E) :=
  integral_gibbsMeasure (configMeasure N E) (wilsonGibbsAction P)
    (continuous_wilsonGibbsAction P) β g

/-- **The Wilson-loop positivity question, with the normalization removed.**
`0 < ⟨g⟩_β` exactly when the product-Haar integral of `exp(−β·S)·g` is
positive. This is the form road-003 U4b-ii should be attacked in: the
right-hand side is an integral against a *fixed* probability measure — product
Haar — which is the measure whose symmetries `RectangleHaarPoint.lean` already
exploits. -/
theorem wilsonGibbs_expectation_pos_iff (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (g : ConfigSpace N E → ℝ) :
    0 < ∫ U, g U ∂(wilsonGibbs (N := N) (E := E) P β)
      ↔ 0 < ∫ U, Real.exp (-β * wilsonGibbsAction P U) * g U
              ∂(configMeasure N E) :=
  gibbs_expectation_pos_iff (configMeasure N E) (wilsonGibbsAction P)
    (continuous_wilsonGibbsAction P) β g

end Wilson

-- Type-check verification (Core Principle 6)
#check @integral_gibbsMeasure
#check @gibbs_expectation_pos_iff
#check @integral_wilsonGibbs
#check @wilsonGibbs_expectation_pos_iff

end WilsonGibbs
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.WilsonGibbs
assert_no_sorry integral_gibbsMeasure
assert_no_sorry gibbs_expectation_pos_iff
assert_no_sorry integral_wilsonGibbs
assert_no_sorry wilsonGibbs_expectation_pos_iff
end PhysProof.WilsonGibbs
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.WilsonGibbs
assert_pure_kernel integral_gibbsMeasure
assert_pure_kernel gibbs_expectation_pos_iff
assert_pure_kernel integral_wilsonGibbs
assert_pure_kernel wilsonGibbs_expectation_pos_iff
end PhysProof.WilsonGibbs
-- ============================================================
