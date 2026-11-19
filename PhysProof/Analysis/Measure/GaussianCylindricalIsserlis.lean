/-
Copyright (c) 2026 Mischa. Apache 2.0.
Authors: Mischa / PhysProof contributors (Claude Code worker, session 1062).
-/

import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Probability.Moments.MGFAnalytic
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.Measure.GaussianCylindricalMoments
import PhysProof.Analysis.Measure.RapidDecreaseDiagonalGaussian
import PhysProof.Util.AssertPureKernel

/-!
# The Isserlis (Wick) four-point formula for Minlos Gaussians on a weak dual

Charter Layer 3/4 (`docs/YANG-MILLS-CONSTRUCTION.md` §1). `GaussianCylindrical.lean` builds,
for a symmetric positive semidefinite bilinear form `B` on a real vector space `E`, the centred
Gaussian cylindrical measure `gaussian B hsymm hpos`, and `GaussianCylindricalMoments.lean`
reads off the first and second moments of the smeared values `ω ↦ ω f` under every measure
`ν` on `WeakDual ℝ E` (cylinder σ-algebra) that extends it: `∫ ω f dν = 0` and
`∫ ω f · ω g dν = B f g`. This module computes the fourth moments: the four-point function is
the sum, over the three ways of pairing four points, of products of two-point functions.
Layer 4 of the charter lists Wick ordering on Gaussian random fields "and the standard
computation rules"; this module supplies the three- and four-point rules, not `:φⁿ:`.

## Main results

* `integral_id_pow_four_gaussianReal`: `∫ x⁴ d(gaussianReal 0 v) = 3 v²`. Proof: Mathlib's
  `iteratedDeriv_mgf_zero` at `n = 4` for the moment-generating function
  `mgf_id_gaussianReal`, `t ↦ exp (v t² / 2)`, whose fourth derivative is computed by hand
  (`deriv_exp_mul_sq`, `deriv_two_exp_mul_sq`, `deriv_three_exp_mul_sq`,
  `deriv_four_exp_mul_sq_zero`); this is the route Mathlib itself takes for the variance.
* `integral_id_pow_three_gaussianReal`: `∫ x³ d(gaussianReal 0 v) = 0` (same route, `n = 3`).

For every `ν` with `Extends ν (gaussian B hsymm hpos)` (so `B` is symmetric and positive
semidefinite, and the Gaussian is centred):

* `integrable_eval_pow_four_of_extends_gaussian`: `ω ↦ (ω f)⁴` is integrable;
* `integral_eval_pow_four_of_extends_gaussian`: `∫ (ω f)⁴ dν = 3 (B f f)²`;
* `integral_eval_pow_three_of_extends_gaussian`: `∫ (ω f)³ dν = 0`;
* `integral_eval_mul_four_of_extends_gaussian` (**Isserlis, four points**):
  `∫ ω f₁ · ω f₂ · ω f₃ · ω f₄ dν = B f₁ f₂ · B f₃ f₄ + B f₁ f₃ · B f₂ f₄ + B f₁ f₄ · B f₂ f₃`;
* `integral_eval_mul_four_eq_pairings_of_extends_gaussian`: the same with each `B fᵢ fⱼ`
  replaced by the second moment `∫ ω fᵢ · ω fⱼ dν`, so the connected four-point function of
  `ν` vanishes;
* `integral_eval_mul_three_of_extends_gaussian`: `∫ ω f₁ · ω f₂ · ω f₃ dν = 0`;
* `integral_eval_sq_mul_sq_of_orthogonal`: if `B f g = 0`, then
  `∫ (ω f)² (ω g)² dν = (∫ (ω f)² dν) (∫ (ω g)² dν)`.

The mixed moments come from the diagonal ones by polarization. Each `ω` is linear, so for
`S ⊆ {1,2,3,4}` the value `ω (∑_{i ∈ S} fᵢ)` is `∑_{i ∈ S} ω fᵢ`, and the inclusion–exclusion
identity `24 x₁x₂x₃x₄ = ∑_S (-1)^(4-|S|) (∑_{i ∈ S} xᵢ)⁴` (`mul_four_eq_sum_pow_four`, sixteen
terms, `S` encoded as `Bool × Bool × Bool × Bool`) turns the four-point integrand into a signed
sum of sixteen fourth powers, each integrable. Integrating term by term and applying the
fourth-moment formula gives `∑_S (-1)^(4-|S|) · 3 · B(g_S, g_S)²` with `g_S = ∑_{i ∈ S} fᵢ`, and
expanding `B` bilinearly and using its symmetry this is `24 (B₁₂B₃₄ + B₁₃B₂₄ + B₁₄B₂₃)`
(`sum_sign_mul_three_mul_sq`). The symmetry of `B` is used there: the polarized sum depends
only on the quadratic form `g ↦ B g g`, which does not see the antisymmetric part of `B`, and
the control `sum_sign_mul_three_mul_sq_asymmForm` shows the identity failing for a
non-symmetric form.

Instances:

* white noise on `s′` (`B = ell2Cov`): `integral_eval_mul_four_whiteNoise`, and on unit
  sequences `integral_eval_unitSeq_pow_four_whiteNoise` (`∫ ω(δₙ)⁴ = 3`) and
  `integral_eval_unitSeq_sq_mul_sq_whiteNoise` (`∫ ω(δₘ)² ω(δₙ)² = 1` for `m ≠ n`), packaged
  unconditionally with `whiteNoise_exists` as `exists_whiteNoise_four_point`;
* the diagonal Gaussians of `RapidDecreaseDiagonalGaussian.lean` (`B = diagCov c`, `c ≥ 0`
  tempered): `integral_eval_mul_four_diagGaussian`,
  `integral_eval_unitSeq_pow_four_diagGaussian` (`∫ ω(δₙ)⁴ = 3 cₙ²`) and
  `integral_eval_unitSeq_sq_mul_sq_diagGaussian` (`∫ ω(δₘ)² ω(δₙ)² = cₘ cₙ` for `m ≠ n`).

## Controls

* `rademacherDual` (a non-Gaussian law with the Gaussian two-point function): the probability
  measure `½ (δ_{-id} + δ_{id})` on `WeakDual ℝ ℝ` has `∫ ω 1 · ω 1 = 1`, the second moment
  of the variance-`1` Gaussian (`integral_eval_one_sq_rademacherDual`), but
  `∫ (ω 1)⁴ = 1 ≠ 3` (`integral_eval_one_pow_four_rademacherDual`). So the fourth-moment
  identity is not implied by the two-point function, and
  `not_extends_gaussian_rademacherDual` uses `integral_eval_pow_four_of_extends_gaussian` to
  show that this measure extends no Gaussian of variance `1`; unconditional form
  `not_forall_integral_eval_pow_four_of_second_moment`. In the form without `B`,
  `integral_eval_mul_four_ne_pairings_rademacherDual`: its four-point function `1` is not the
  `3` that the pairings of its own second moments give.
* `integral_id_pow_four_gaussianReal_one_ne_one` and
  `not_forall_integral_id_pow_four_eq_sq` (the mutant "coefficient `1` instead of `3`"):
  `∫ x⁴ d(gaussianReal 0 1) = 3 ≠ 1`; on the weak dual,
  `not_forall_integral_eval_pow_four_eq_sq_whiteNoise`.
* `not_forall_two_pairings_whiteNoise` (all three pairings are needed): for white noise at
  `f₁ = f₂ = f₃ = f₄ = δ₀` the four-point function is `3`, while two pairings give `2`.
* `sum_sign_mul_three_mul_sq_asymmForm` (the symmetry hypothesis of the bilinear identity does
  work): for the non-symmetric form `x.1 · y.2` on `ℝ × ℝ` at `(e₁, e₁, e₂, e₂)` the polarized
  sum is `12` and `24` times the three pairings is `48`.

## Scope and what is not proved

* Only `n = 3` and `n = 4` are treated. The general Wick theorem for `2n` points (a sum over
  the `(2n-1)!!` perfect matchings), the vanishing of all odd moments beyond three points, and
  Wick-ordered powers `:φⁿ:` are not stated.
* The Gaussian is centred (the `gaussian` of `GaussianCylindrical.lean` has mean zero). No
  statement is made for Gaussians with a mean.
* The four-point formula is a statement about integrals; it is not a statement of the
  independence of the white-noise coordinates. `integral_eval_sq_mul_sq_of_orthogonal` and
  `integral_eval_unitSeq_sq_mul_sq_whiteNoise` (`E[X²Y²] = E[X²] E[Y²]` for two
  `B`-orthogonal directions) are consistent with independence at fourth order and do not
  prove it.
* This is the analysis layer only: nothing here concerns a free field, Schwartz space,
  renormalization or Yang–Mills. The σ-algebra on `WeakDual ℝ E` is the cylinder σ-algebra of
  `CylindricalBasic.lean`.
-/

noncomputable section

open MeasureTheory ProbabilityTheory
open scoped ENNReal NNReal

namespace PhysProof

namespace GaussianCylindricalIsserlis

open CylindricalMeasure

/-! ### The fourth derivative of `t ↦ exp (a t²)` -/

/-- `d/dt exp (a t²) = 2 a t exp (a t²)`. -/
theorem hasDerivAt_exp_mul_sq (a t : ℝ) :
    HasDerivAt (fun t : ℝ => Real.exp (a * t ^ 2)) (2 * a * t * Real.exp (a * t ^ 2)) t := by
  have h1 : HasDerivAt (fun t : ℝ => a * t ^ 2) (a * (2 * t)) t := by
    simpa using (hasDerivAt_pow 2 t).const_mul a
  convert h1.exp using 1
  ring

/-- First derivative of `t ↦ exp (a t²)`. -/
theorem deriv_exp_mul_sq (a : ℝ) :
    deriv (fun t : ℝ => Real.exp (a * t ^ 2)) = fun t => 2 * a * t * Real.exp (a * t ^ 2) := by
  ext t
  exact (hasDerivAt_exp_mul_sq a t).deriv

/-- Second derivative of `t ↦ exp (a t²)`: `(2a + 4a² t²) exp (a t²)`. -/
theorem deriv_two_exp_mul_sq (a : ℝ) :
    deriv (fun t : ℝ => 2 * a * t * Real.exp (a * t ^ 2)) =
      fun t => (2 * a + 4 * a ^ 2 * t ^ 2) * Real.exp (a * t ^ 2) := by
  ext t
  have hL : HasDerivAt (fun t : ℝ => 2 * a * t) (2 * a) t := by
    simpa using (hasDerivAt_id t).const_mul (2 * a)
  refine (hL.mul (hasDerivAt_exp_mul_sq a t)).deriv.trans ?_
  ring

/-- Third derivative of `t ↦ exp (a t²)`: `(12a² t + 8a³ t³) exp (a t²)`. -/
theorem deriv_three_exp_mul_sq (a : ℝ) :
    deriv (fun t : ℝ => (2 * a + 4 * a ^ 2 * t ^ 2) * Real.exp (a * t ^ 2)) =
      fun t => (12 * a ^ 2 * t + 8 * a ^ 3 * t ^ 3) * Real.exp (a * t ^ 2) := by
  ext t
  have hP : HasDerivAt (fun t : ℝ => 2 * a + 4 * a ^ 2 * t ^ 2) (4 * a ^ 2 * (2 * t)) t := by
    simpa using ((hasDerivAt_pow 2 t).const_mul (4 * a ^ 2)).const_add (2 * a)
  refine (hP.mul (hasDerivAt_exp_mul_sq a t)).deriv.trans ?_
  ring

/-- Fourth derivative of `t ↦ exp (a t²)` at `0`: `12 a²`. -/
theorem deriv_four_exp_mul_sq_zero (a : ℝ) :
    deriv (fun t : ℝ => (12 * a ^ 2 * t + 8 * a ^ 3 * t ^ 3) * Real.exp (a * t ^ 2)) 0 =
      12 * a ^ 2 := by
  have h1 : HasDerivAt (fun t : ℝ => 12 * a ^ 2 * t) (12 * a ^ 2) 0 := by
    simpa using (hasDerivAt_id (0 : ℝ)).const_mul (12 * a ^ 2)
  have h2 : HasDerivAt (fun t : ℝ => 8 * a ^ 3 * t ^ 3) (8 * a ^ 3 * (3 * 0 ^ 2)) 0 := by
    simpa using (hasDerivAt_pow 3 (0 : ℝ)).const_mul (8 * a ^ 3)
  have hP : HasDerivAt (fun t : ℝ => 12 * a ^ 2 * t + 8 * a ^ 3 * t ^ 3)
      (12 * a ^ 2 + 8 * a ^ 3 * (3 * 0 ^ 2)) 0 := h1.add h2
  refine (hP.mul (hasDerivAt_exp_mul_sq a 0)).deriv.trans ?_
  simp

/-! ### Third and fourth moments of a centred real Gaussian -/

/-- The moment-generating function of `gaussianReal 0 v`, written as `t ↦ exp ((v/2) t²)`. -/
theorem mgf_id_gaussianReal_zero (v : ℝ≥0) :
    mgf id (gaussianReal 0 v) = fun t => Real.exp (((v : ℝ) / 2) * t ^ 2) := by
  rw [mgf_id_gaussianReal]
  ext t
  ring_nf

/-- **Fourth moment of a centred real Gaussian**: `∫ x⁴ d(gaussianReal 0 v) = 3 v²`. The fourth
derivative at `0` of the moment-generating function `exp (v t² / 2)` (Mathlib's
`iteratedDeriv_mgf_zero`; the exponential moments exist for every `t`,
`integrableExpSet_id_gaussianReal`). -/
theorem integral_id_pow_four_gaussianReal (v : ℝ≥0) :
    ∫ x, x ^ 4 ∂(gaussianReal 0 v) = 3 * (v : ℝ) ^ 2 := by
  have h := iteratedDeriv_mgf_zero (X := id) (μ := gaussianReal 0 v) (by simp) 4
  rw [mgf_id_gaussianReal_zero, iteratedDeriv_succ, iteratedDeriv_succ, iteratedDeriv_succ,
    iteratedDeriv_one, deriv_exp_mul_sq, deriv_two_exp_mul_sq, deriv_three_exp_mul_sq,
    deriv_four_exp_mul_sq_zero] at h
  have hint : ∫ x, x ^ 4 ∂(gaussianReal 0 v) = (gaussianReal 0 v)[id ^ 4] := by
    simp [Pi.pow_apply]
  rw [hint, ← h]
  ring

/-- **Third moment of a centred real Gaussian**: `∫ x³ d(gaussianReal 0 v) = 0`. -/
theorem integral_id_pow_three_gaussianReal (v : ℝ≥0) :
    ∫ x, x ^ 3 ∂(gaussianReal 0 v) = 0 := by
  have h := iteratedDeriv_mgf_zero (X := id) (μ := gaussianReal 0 v) (by simp) 3
  rw [mgf_id_gaussianReal_zero, iteratedDeriv_succ, iteratedDeriv_succ,
    iteratedDeriv_one, deriv_exp_mul_sq, deriv_two_exp_mul_sq, deriv_three_exp_mul_sq] at h
  have hint : ∫ x, x ^ 3 ∂(gaussianReal 0 v) = (gaussianReal 0 v)[id ^ 3] := by
    simp [Pi.pow_apply]
  rw [hint, ← h]
  simp

/-- `x ↦ x⁴` is integrable for a real Gaussian (from `memLp_id_gaussianReal` at `p = 4`). -/
theorem integrable_pow_four_gaussianReal (m : ℝ) (v : ℝ≥0) :
    Integrable (fun x : ℝ => x ^ 4) (gaussianReal m v) := by
  have h := (memLp_id_gaussianReal (μ := m) (v := v) 4).integrable_norm_pow (by norm_num)
  refine h.congr (ae_of_all _ fun x => ?_)
  simp only [id, Real.norm_eq_abs]
  exact (by decide : Even 4).pow_abs x

/-- `x ↦ x³` is integrable for a real Gaussian (from `memLp_id_gaussianReal` at `p = 3`). -/
theorem integrable_pow_three_gaussianReal (m : ℝ) (v : ℝ≥0) :
    Integrable (fun x : ℝ => x ^ 3) (gaussianReal m v) := by
  have h := (memLp_id_gaussianReal (μ := m) (v := v) 3).integrable_norm_pow (by norm_num)
  refine (integrable_norm_iff (by fun_prop)).1 (h.congr (ae_of_all _ fun x => ?_))
  simp only [id, Real.norm_eq_abs, abs_pow]

/-! ### Polarization: sixteen fourth powers give the four-point product -/

/-- The sign `(-1)^(4 - |S|)` of the subset `S ⊆ {1,2,3,4}` encoded by `e`: a factor `-1` for
each index not in `S`. -/
def subsetSign (e : Bool × Bool × Bool × Bool) : ℝ :=
  (if e.1 then 1 else -1) * (if e.2.1 then 1 else -1) * (if e.2.2.1 then 1 else -1) *
    (if e.2.2.2 then 1 else -1)

/-- The partial sum `∑_{i ∈ S} fᵢ` of the subset `S ⊆ {1,2,3,4}` encoded by `e`. -/
def subsetSum {E : Type*} [AddCommGroup E] (e : Bool × Bool × Bool × Bool) (f₁ f₂ f₃ f₄ : E) :
    E :=
  (if e.1 then f₁ else 0) + (if e.2.1 then f₂ else 0) + (if e.2.2.1 then f₃ else 0) +
    (if e.2.2.2 then f₄ else 0)

/-- The sign of `S ⊆ {1,2,3}` (a factor `-1` per index not in `S`). -/
def subsetSign₃ (e : Bool × Bool × Bool) : ℝ :=
  (if e.1 then 1 else -1) * (if e.2.1 then 1 else -1) * (if e.2.2 then 1 else -1)

/-- The partial sum `∑_{i ∈ S} fᵢ` of `S ⊆ {1,2,3}`. -/
def subsetSum₃ {E : Type*} [AddCommGroup E] (e : Bool × Bool × Bool) (f₁ f₂ f₃ : E) : E :=
  (if e.1 then f₁ else 0) + (if e.2.1 then f₂ else 0) + (if e.2.2 then f₃ else 0)

section Polarization

variable {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]

/-- **Inclusion–exclusion for a product of four linear values.** For every `ω` in the weak
dual, `24 · ω f₁ ω f₂ ω f₃ ω f₄ = ∑_S (-1)^(4-|S|) (ω (∑_{i ∈ S} fᵢ))⁴`, the sum over the
sixteen subsets `S ⊆ {1,2,3,4}`. -/
theorem mul_four_eq_sum_pow_four (ω : WeakDual ℝ E) (f₁ f₂ f₃ f₄ : E) :
    24 * (ω f₁ * ω f₂ * ω f₃ * ω f₄) =
      ∑ e : Bool × Bool × Bool × Bool, subsetSign e * (ω (subsetSum e f₁ f₂ f₃ f₄)) ^ 4 := by
  simp only [Fintype.sum_prod_type, Fintype.sum_bool, subsetSign, subsetSum, ite_true,
    Bool.false_eq_true, ite_false, map_add, map_zero]
  ring

/-- **Inclusion–exclusion for a product of three linear values.**
`6 · ω f₁ ω f₂ ω f₃ = ∑_S (-1)^(3-|S|) (ω (∑_{i ∈ S} fᵢ))³` over the eight `S ⊆ {1,2,3}`. -/
theorem mul_three_eq_sum_pow_three (ω : WeakDual ℝ E) (f₁ f₂ f₃ : E) :
    6 * (ω f₁ * ω f₂ * ω f₃) =
      ∑ e : Bool × Bool × Bool, subsetSign₃ e * (ω (subsetSum₃ e f₁ f₂ f₃)) ^ 3 := by
  simp only [Fintype.sum_prod_type, Fintype.sum_bool, subsetSign₃, subsetSum₃, ite_true,
    Bool.false_eq_true, ite_false, map_add, map_zero]
  ring

omit [TopologicalSpace E] in
/-- **The bilinear side of the polarization.** For a symmetric bilinear form `B`,
`∑_S (-1)^(4-|S|) · 3 · B(g_S, g_S)² = 24 (B f₁ f₂ B f₃ f₄ + B f₁ f₃ B f₂ f₄ + B f₁ f₄ B f₂ f₃)`
with `g_S = ∑_{i ∈ S} fᵢ`. Symmetry (`hsymm`) is used to identify `B fⱼ fᵢ` with `B fᵢ fⱼ`. -/
theorem sum_sign_mul_three_mul_sq (B : LinearMap.BilinForm ℝ E)
    (hsymm : ∀ f g, B f g = B g f) (f₁ f₂ f₃ f₄ : E) :
    ∑ e : Bool × Bool × Bool × Bool,
        subsetSign e * (3 * (B (subsetSum e f₁ f₂ f₃ f₄) (subsetSum e f₁ f₂ f₃ f₄)) ^ 2) =
      24 * (B f₁ f₂ * B f₃ f₄ + B f₁ f₃ * B f₂ f₄ + B f₁ f₄ * B f₂ f₃) := by
  simp only [Fintype.sum_prod_type, Fintype.sum_bool, subsetSign, subsetSum, ite_true,
    Bool.false_eq_true, ite_false, map_add, map_zero, LinearMap.add_apply, LinearMap.zero_apply,
    add_zero, zero_add]
  simp only [hsymm f₂ f₁, hsymm f₃ f₁, hsymm f₄ f₁, hsymm f₃ f₂, hsymm f₄ f₂, hsymm f₄ f₃]
  ring

end Polarization

/-! ### Fourth moments of a Minlos Gaussian and the four-point formula -/

section Gaussian

variable {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]
variable (B : LinearMap.BilinForm ℝ E) (hsymm : ∀ f g, B f g = B g f) (hpos : ∀ f, 0 ≤ B f f)

/-- If `ν` extends `gaussian B`, then `ω ↦ (ω f)⁴` is integrable. -/
theorem integrable_eval_pow_four_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f : E) :
    Integrable (fun ω : WeakDual ℝ E => (ω f) ^ 4) ν := by
  have h := integrable_pow_four_gaussianReal 0 (B f f).toNNReal
  rw [← map_eval_of_extends_gaussian B hsymm hpos hν f] at h
  exact (integrable_map_measure (by fun_prop)
    (WeakDual.measurable_eval f).aemeasurable).1 h

/-- If `ν` extends `gaussian B`, then `ω ↦ (ω f)³` is integrable. -/
theorem integrable_eval_pow_three_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f : E) :
    Integrable (fun ω : WeakDual ℝ E => (ω f) ^ 3) ν := by
  have h := integrable_pow_three_gaussianReal 0 (B f f).toNNReal
  rw [← map_eval_of_extends_gaussian B hsymm hpos hν f] at h
  exact (integrable_map_measure (by fun_prop)
    (WeakDual.measurable_eval f).aemeasurable).1 h

/-- **Fourth moment of a Minlos Gaussian**: if `ν` extends `gaussian B`, then
`∫ (ω f)⁴ dν = 3 (B f f)²`. The law of `ω ↦ ω f` is `gaussianReal 0 (B f f)`
(`map_eval_of_extends_gaussian`), whose fourth moment is `integral_id_pow_four_gaussianReal`;
`hpos` turns `(B f f).toNNReal` back into `B f f`. -/
theorem integral_eval_pow_four_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f : E) :
    ∫ ω, (ω f) ^ 4 ∂ν = 3 * (B f f) ^ 2 := by
  have h := integral_map (μ := ν) (WeakDual.measurable_eval f).aemeasurable
    (f := fun x : ℝ => x ^ 4) (by fun_prop)
  rw [map_eval_of_extends_gaussian B hsymm hpos hν f, integral_id_pow_four_gaussianReal,
    Real.coe_toNNReal _ (hpos f)] at h
  exact h.symm

/-- **Third moment of a Minlos Gaussian**: if `ν` extends `gaussian B`, then
`∫ (ω f)³ dν = 0`. -/
theorem integral_eval_pow_three_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f : E) :
    ∫ ω, (ω f) ^ 3 ∂ν = 0 := by
  have h := integral_map (μ := ν) (WeakDual.measurable_eval f).aemeasurable
    (f := fun x : ℝ => x ^ 3) (by fun_prop)
  rw [map_eval_of_extends_gaussian B hsymm hpos hν f, integral_id_pow_three_gaussianReal] at h
  exact h.symm

/-- **Isserlis' theorem for four points (Wick's rule).** If `ν` is a measure on `WeakDual ℝ E`
that extends the centred Gaussian cylindrical measure `gaussian B hsymm hpos` of a symmetric
positive semidefinite bilinear form `B`, then for all `f₁ f₂ f₃ f₄ : E`

  `∫ ω f₁ · ω f₂ · ω f₃ · ω f₄ dν = B f₁ f₂ · B f₃ f₄ + B f₁ f₃ · B f₂ f₄ + B f₁ f₄ · B f₂ f₃`,

the sum over the three pairings of `{1,2,3,4}` of products of two-point functions
(`B f g = ∫ ω f · ω g dν`, `integral_eval_mul_eval_of_extends_gaussian`). Proof: polarization
(`mul_four_eq_sum_pow_four`), term-by-term integration of sixteen integrable fourth powers,
`integral_eval_pow_four_of_extends_gaussian`, and the bilinear identity
`sum_sign_mul_three_mul_sq`, which uses the symmetry of `B`. -/
theorem integral_eval_mul_four_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f₁ f₂ f₃ f₄ : E) :
    ∫ ω, ω f₁ * ω f₂ * ω f₃ * ω f₄ ∂ν =
      B f₁ f₂ * B f₃ f₄ + B f₁ f₃ * B f₂ f₄ + B f₁ f₄ * B f₂ f₃ := by
  have h24 : 24 * ∫ ω, ω f₁ * ω f₂ * ω f₃ * ω f₄ ∂ν =
      24 * (B f₁ f₂ * B f₃ f₄ + B f₁ f₃ * B f₂ f₄ + B f₁ f₄ * B f₂ f₃) := by
    rw [← integral_const_mul]
    have hfun : (fun ω : WeakDual ℝ E => 24 * (ω f₁ * ω f₂ * ω f₃ * ω f₄)) =
        fun ω => ∑ e : Bool × Bool × Bool × Bool,
          subsetSign e * (ω (subsetSum e f₁ f₂ f₃ f₄)) ^ 4 :=
      funext fun ω => mul_four_eq_sum_pow_four ω f₁ f₂ f₃ f₄
    rw [hfun, integral_finsetSum _ (fun e _ =>
      (integrable_eval_pow_four_of_extends_gaussian B hsymm hpos hν _).const_mul _)]
    simp only [integral_const_mul, integral_eval_pow_four_of_extends_gaussian B hsymm hpos hν]
    exact sum_sign_mul_three_mul_sq B hsymm f₁ f₂ f₃ f₄
  linarith

/-- **The four-point function is fixed by the two-point function of `ν` itself.** If `ν`
extends `gaussian B`, then
`∫ ω f₁ ω f₂ ω f₃ ω f₄ dν = E₁₂ E₃₄ + E₁₃ E₂₄ + E₁₄ E₂₃` with `Eᵢⱼ = ∫ ω fᵢ · ω fⱼ dν`: the
connected (truncated) four-point function of a centred Gaussian vanishes. This is
`integral_eval_mul_four_of_extends_gaussian` with `B fᵢ fⱼ` rewritten as `Eᵢⱼ`
(`integral_eval_mul_eval_of_extends_gaussian`). It fails for the non-Gaussian
`rademacherDual`, where at `f₁ = f₂ = f₃ = f₄ = 1` the left side is `1` and the right side `3`
(`integral_eval_mul_four_ne_pairings_rademacherDual`). -/
theorem integral_eval_mul_four_eq_pairings_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f₁ f₂ f₃ f₄ : E) :
    ∫ ω, ω f₁ * ω f₂ * ω f₃ * ω f₄ ∂ν =
      (∫ ω, ω f₁ * ω f₂ ∂ν) * (∫ ω, ω f₃ * ω f₄ ∂ν) +
        (∫ ω, ω f₁ * ω f₃ ∂ν) * (∫ ω, ω f₂ * ω f₄ ∂ν) +
          (∫ ω, ω f₁ * ω f₄ ∂ν) * (∫ ω, ω f₂ * ω f₃ ∂ν) := by
  simp only [integral_eval_mul_eval_of_extends_gaussian B hsymm hpos hν]
  exact integral_eval_mul_four_of_extends_gaussian B hsymm hpos hν f₁ f₂ f₃ f₄

/-- **The three-point function of a centred Minlos Gaussian vanishes**: if `ν` extends
`gaussian B`, then `∫ ω f₁ · ω f₂ · ω f₃ dν = 0`. Polarization over the eight subsets of
`{1,2,3}` and `integral_eval_pow_three_of_extends_gaussian`. -/
theorem integral_eval_mul_three_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f₁ f₂ f₃ : E) :
    ∫ ω, ω f₁ * ω f₂ * ω f₃ ∂ν = 0 := by
  have h6 : 6 * ∫ ω, ω f₁ * ω f₂ * ω f₃ ∂ν = 0 := by
    rw [← integral_const_mul]
    have hfun : (fun ω : WeakDual ℝ E => 6 * (ω f₁ * ω f₂ * ω f₃)) =
        fun ω => ∑ e : Bool × Bool × Bool, subsetSign₃ e * (ω (subsetSum₃ e f₁ f₂ f₃)) ^ 3 :=
      funext fun ω => mul_three_eq_sum_pow_three ω f₁ f₂ f₃
    rw [hfun, integral_finsetSum _ (fun e _ =>
      (integrable_eval_pow_three_of_extends_gaussian B hsymm hpos hν _).const_mul _)]
    simp only [integral_const_mul, integral_eval_pow_three_of_extends_gaussian B hsymm hpos hν,
      mul_zero, Finset.sum_const_zero]
  linarith

/-- **Fourth-order factorization for `B`-orthogonal directions.** If `ν` extends `gaussian B`
and `B f g = 0`, then
`∫ (ω f)² (ω g)² dν = (∫ (ω f)² dν) · (∫ (ω g)² dν)`, written with products
`ω f · ω f · ω g · ω g`: of the three pairings in `integral_eval_mul_four_of_extends_gaussian`
the two that pair `f` with `g` vanish, and the remaining one is the product of the second
moments (`integral_eval_mul_eval_of_extends_gaussian`). This is one fourth-order identity that
independent variables satisfy; it does not prove that `ω f` and `ω g` are independent. -/
theorem integral_eval_sq_mul_sq_of_orthogonal {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) {f g : E} (hfg : B f g = 0) :
    ∫ ω, ω f * ω f * ω g * ω g ∂ν = (∫ ω, ω f * ω f ∂ν) * ∫ ω, ω g * ω g ∂ν := by
  rw [integral_eval_mul_four_of_extends_gaussian B hsymm hpos hν,
    integral_eval_mul_eval_of_extends_gaussian B hsymm hpos hν,
    integral_eval_mul_eval_of_extends_gaussian B hsymm hpos hν, hfg]
  ring

end Gaussian

/-! ### Instances: white noise and the diagonal Gaussians on `s′` -/

section WhiteNoise

open RapidDecrease

variable {ν : Measure (WeakDual ℝ RapidDecrease)}
  (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg))
include hν

/-- **Four-point function of white noise on `s′`**: the Isserlis formula with
`B = ell2Cov`, `ell2Cov f g = ∑ₙ fₙ gₙ`. -/
theorem integral_eval_mul_four_whiteNoise (f₁ f₂ f₃ f₄ : RapidDecrease) :
    ∫ ω, ω f₁ * ω f₂ * ω f₃ * ω f₄ ∂ν =
      ell2Cov f₁ f₂ * ell2Cov f₃ f₄ + ell2Cov f₁ f₃ * ell2Cov f₂ f₄ +
        ell2Cov f₁ f₄ * ell2Cov f₂ f₃ :=
  integral_eval_mul_four_of_extends_gaussian _ _ _ hν f₁ f₂ f₃ f₄

/-- Each white-noise coordinate has fourth moment `3`: `∫ ω(δₙ)⁴ dν = 3`. -/
theorem integral_eval_unitSeq_pow_four_whiteNoise (n : ℕ) :
    ∫ ω, (ω (unitSeq n)) ^ 4 ∂ν = 3 := by
  rw [integral_eval_pow_four_of_extends_gaussian _ _ _ hν, ell2Cov_unitSeq]
  norm_num

/-- For two distinct white-noise coordinates, `∫ ω(δₘ)² ω(δₙ)² dν = 1`: the two cross pairings
vanish (`ell2Cov δₘ δₙ = 0`) and the remaining one is `ell2Cov δₘ δₘ · ell2Cov δₙ δₙ = 1 · 1`,
the product of the second moments (`integral_eval_sq_mul_sq_of_orthogonal`). -/
theorem integral_eval_unitSeq_sq_mul_sq_whiteNoise {m n : ℕ} (hmn : m ≠ n) :
    ∫ ω, ω (unitSeq m) * ω (unitSeq m) * ω (unitSeq n) * ω (unitSeq n) ∂ν = 1 := by
  rw [integral_eval_mul_four_whiteNoise hν]
  simp [ell2Cov_unitSeq, hmn]

omit hν in
/-- **Unconditional instance.** There is a probability measure `ν` on `s′` extending the
white-noise Gaussian (`whiteNoise_exists`) for which every coordinate has fourth moment `3`
and any two distinct coordinates have `∫ ω(δₘ)² ω(δₙ)² dν = 1`. -/
theorem exists_whiteNoise_four_point :
    ∃ ν : Measure (WeakDual ℝ RapidDecrease), IsProbabilityMeasure ν ∧
      Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg) ∧
      (∀ n, ∫ ω, (ω (unitSeq n)) ^ 4 ∂ν = 3) ∧
      ∀ m n, m ≠ n →
        ∫ ω, ω (unitSeq m) * ω (unitSeq m) * ω (unitSeq n) * ω (unitSeq n) ∂ν = 1 := by
  obtain ⟨ν, hprob, hν, -⟩ := RapidDecreaseWhiteNoise.whiteNoise_exists
  exact ⟨ν, hprob, hν, integral_eval_unitSeq_pow_four_whiteNoise hν,
    fun _ _ hmn => integral_eval_unitSeq_sq_mul_sq_whiteNoise hν hmn⟩

end WhiteNoise

section DiagonalGaussian

open RapidDecrease RapidDecreaseDiagonalGaussian

variable {c : ℕ → ℝ} (hc : Tempered c) (hnn : ∀ n, 0 ≤ c n)
  {ν : Measure (WeakDual ℝ RapidDecrease)} (hν : Extends ν (diagGaussian hc hnn))
include hν

/-- **Four-point function of a diagonal Gaussian on `s′`**: the Isserlis formula with
`B = diagCov c hc`, `diagCov c hc f g = ∑ₙ cₙ fₙ gₙ`, for tempered `c ≥ 0`. -/
theorem integral_eval_mul_four_diagGaussian (f₁ f₂ f₃ f₄ : RapidDecrease) :
    ∫ ω, ω f₁ * ω f₂ * ω f₃ * ω f₄ ∂ν =
      diagCov c hc f₁ f₂ * diagCov c hc f₃ f₄ + diagCov c hc f₁ f₃ * diagCov c hc f₂ f₄ +
        diagCov c hc f₁ f₄ * diagCov c hc f₂ f₃ :=
  integral_eval_mul_four_of_extends_gaussian _ _ _ hν f₁ f₂ f₃ f₄

/-- The `n`-th coordinate of a diagonal Gaussian has fourth moment `3 cₙ²`. -/
theorem integral_eval_unitSeq_pow_four_diagGaussian (n : ℕ) :
    ∫ ω, (ω (unitSeq n)) ^ 4 ∂ν = 3 * c n ^ 2 := by
  rw [integral_eval_pow_four_of_extends_gaussian _ _ _ hν, diagCov_unitSeq_self]

/-- For `m ≠ n`, `∫ ω(δₘ)² ω(δₙ)² dν = cₘ cₙ` under a diagonal Gaussian. -/
theorem integral_eval_unitSeq_sq_mul_sq_diagGaussian {m n : ℕ} (hmn : m ≠ n) :
    ∫ ω, ω (unitSeq m) * ω (unitSeq m) * ω (unitSeq n) * ω (unitSeq n) ∂ν = c m * c n := by
  rw [integral_eval_mul_four_diagGaussian hc hnn hν]
  simp [diagCov_unitSeq, hmn]

end DiagonalGaussian

/-! ### Controls -/

section Controls

/-- The identity functional `x ↦ x` as a point of `WeakDual ℝ ℝ`. -/
def idDual : WeakDual ℝ ℝ := StrongDual.toWeakDual (ContinuousLinearMap.id ℝ ℝ)

/-- **A symmetric two-point (Rademacher) law on the weak dual**: `½ (δ_{-id} + δ_{id})` on
`WeakDual ℝ ℝ`. Under it `ω 1 = ±1` with probability `½` each. -/
def rademacherDual : Measure (WeakDual ℝ ℝ) :=
  (2⁻¹ : ℝ≥0∞) • (Measure.dirac (-idDual) + Measure.dirac idDual)

theorem isProbabilityMeasure_rademacherDual : IsProbabilityMeasure rademacherDual := by
  constructor
  rw [rademacherDual, Measure.smul_apply, Measure.add_apply, measure_univ, measure_univ,
    one_add_one_eq_two, smul_eq_mul, ENNReal.inv_mul_cancel two_ne_zero ENNReal.ofNat_ne_top]

/-- Integrals against `rademacherDual` of a function of `ω 1`: `∫ g (ω 1) = ½ (g (-1) + g 1)`. -/
theorem integral_rademacherDual (g : ℝ → ℝ) (hg : Continuous g) :
    ∫ ω, g (ω 1) ∂rademacherDual = 2⁻¹ * (g (-1) + g 1) := by
  have hm : StronglyMeasurable (fun ω : WeakDual ℝ ℝ => g (ω 1)) :=
    (hg.measurable.comp (WeakDual.measurable_eval (1 : ℝ))).stronglyMeasurable
  rw [rademacherDual, integral_smul_measure,
    integral_add_measure (integrable_dirac' hm (by simp)) (integrable_dirac' hm (by simp)),
    integral_dirac' _ _ hm, integral_dirac' _ _ hm]
  have h1 : (idDual : WeakDual ℝ ℝ) 1 = 1 := rfl
  have h2 : (-idDual : WeakDual ℝ ℝ) 1 = -1 := rfl
  rw [h1, h2, ENNReal.toReal_inv, ENNReal.toReal_ofNat, smul_eq_mul]

/-- **Control: the Rademacher law has the Gaussian two-point function**:
`∫ ω 1 · ω 1 d(rademacherDual) = 1 = scaledMul 1 1 1`. -/
theorem integral_eval_one_sq_rademacherDual :
    ∫ ω, ω 1 * ω 1 ∂rademacherDual = scaledMul 1 1 1 := by
  rw [integral_rademacherDual (fun x => x * x) (by fun_prop), scaledMul_apply]
  norm_num

/-- **Control: the Rademacher law violates the fourth-moment identity**:
`∫ (ω 1)⁴ d(rademacherDual) = 1`, while a Gaussian of the same two-point function would give
`3 (scaledMul 1 1 1)² = 3`. -/
theorem integral_eval_one_pow_four_rademacherDual :
    ∫ ω, (ω 1) ^ 4 ∂rademacherDual = 1 ∧
      ∫ ω, (ω 1) ^ 4 ∂rademacherDual ≠ 3 * (scaledMul 1 1 1) ^ 2 := by
  have h : ∫ ω, (ω 1) ^ 4 ∂rademacherDual = 1 := by
    rw [integral_rademacherDual (fun x => x ^ 4) (by fun_prop)]
    norm_num
  refine ⟨h, ?_⟩
  rw [h, scaledMul_apply]
  norm_num

/-- **Control: the connected four-point function of the Rademacher law does not vanish.** At
`f₁ = f₂ = f₃ = f₄ = 1`, `∫ ω 1 · ω 1 · ω 1 · ω 1 = 1` while the three pairings of its own
second moments give `3`, so the conclusion of
`integral_eval_mul_four_eq_pairings_of_extends_gaussian` fails for this non-Gaussian law. -/
theorem integral_eval_mul_four_ne_pairings_rademacherDual :
    ∫ ω, ω 1 * ω 1 * ω 1 * ω 1 ∂rademacherDual = 1 ∧
      (∫ ω, ω 1 * ω 1 ∂rademacherDual) * (∫ ω, ω 1 * ω 1 ∂rademacherDual) +
        (∫ ω, ω 1 * ω 1 ∂rademacherDual) * (∫ ω, ω 1 * ω 1 ∂rademacherDual) +
          (∫ ω, ω 1 * ω 1 ∂rademacherDual) * (∫ ω, ω 1 * ω 1 ∂rademacherDual) = 3 := by
  constructor
  · rw [integral_rademacherDual (fun x => x * x * x * x) (by fun_prop)]
    norm_num
  · rw [integral_eval_one_sq_rademacherDual, scaledMul_apply]
    norm_num

/-- **The fourth moment detects non-Gaussianity.** The Rademacher law on `WeakDual ℝ ℝ`
has the two-point function of the variance-`1` Gaussian, yet it extends no Gaussian
cylindrical measure of variance `1`: if it did, `integral_eval_pow_four_of_extends_gaussian`
would give `∫ (ω 1)⁴ = 3`, and it is `1`. -/
theorem not_extends_gaussian_rademacherDual :
    ¬ Extends rademacherDual
      (gaussian (scaledMul 1) (scaledMul_symm 1) (scaledMul_nonneg zero_le_one)) := by
  intro h
  have h4 := integral_eval_pow_four_of_extends_gaussian _ _ _ h 1
  exact (integral_eval_one_pow_four_rademacherDual).2 h4

/-- **Control, unconditional: the fourth-moment identity is not implied by the second
moment.** It is not true that every probability measure on `WeakDual ℝ ℝ` with
`∫ ω 1 · ω 1 = scaledMul 1 1 1` has `∫ (ω 1)⁴ = 3 (scaledMul 1 1 1)²`: the Rademacher law is
a counterexample. -/
theorem not_forall_integral_eval_pow_four_of_second_moment :
    ¬ ∀ (μ : Measure (WeakDual ℝ ℝ)) [IsProbabilityMeasure μ],
      ∫ ω, ω 1 * ω 1 ∂μ = scaledMul 1 1 1 →
        ∫ ω, (ω 1) ^ 4 ∂μ = 3 * (scaledMul 1 1 1) ^ 2 := by
  intro h
  have := isProbabilityMeasure_rademacherDual
  exact (integral_eval_one_pow_four_rademacherDual).2
    (h rademacherDual integral_eval_one_sq_rademacherDual)

/-- **Control: the coefficient is `3`, not `1`.** `∫ x⁴ d(gaussianReal 0 1) = 3 ≠ 1`. -/
theorem integral_id_pow_four_gaussianReal_one_ne_one :
    ∫ x, x ^ 4 ∂(gaussianReal 0 1) = 3 ∧ ∫ x, x ^ 4 ∂(gaussianReal 0 1) ≠ 1 := by
  rw [integral_id_pow_four_gaussianReal]
  norm_num

/-- **Control, unconditional: the mutant `∫ x⁴ = v²` is false.** -/
theorem not_forall_integral_id_pow_four_eq_sq :
    ¬ ∀ v : ℝ≥0, ∫ x, x ^ 4 ∂(gaussianReal 0 v) = (v : ℝ) ^ 2 := by
  intro h
  have h1 := h 1
  rw [integral_id_pow_four_gaussianReal] at h1
  norm_num at h1

open RapidDecrease in
/-- **Control, unconditional, on `s′`: the mutant `∫ (ω f)⁴ = (B f f)²` is false.** White
noise exists, and for it `∫ ω(δ₀)⁴ = 3`, while `(ell2Cov δ₀ δ₀)² = 1`. -/
theorem not_forall_integral_eval_pow_four_eq_sq_whiteNoise :
    ¬ ∀ (ν : Measure (WeakDual ℝ RapidDecrease))
      (_ : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)),
      ∫ ω, (ω (unitSeq 0)) ^ 4 ∂ν = (ell2Cov (unitSeq 0) (unitSeq 0)) ^ 2 := by
  intro h
  obtain ⟨ν, -, hν, -⟩ := RapidDecreaseWhiteNoise.whiteNoise_exists
  have h1 := h ν hν
  rw [integral_eval_unitSeq_pow_four_whiteNoise hν, ell2Cov_unitSeq] at h1
  norm_num at h1

open RapidDecrease in
/-- **Control, unconditional: all three pairings are needed.** It is not true that the white
noise four-point function is the sum of the first two pairings only: at
`f₁ = f₂ = f₃ = f₄ = δ₀` the four-point function is `3` and two pairings give `2`. -/
theorem not_forall_two_pairings_whiteNoise :
    ¬ ∀ (ν : Measure (WeakDual ℝ RapidDecrease))
      (_ : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg))
      (f₁ f₂ f₃ f₄ : RapidDecrease),
      ∫ ω, ω f₁ * ω f₂ * ω f₃ * ω f₄ ∂ν =
        ell2Cov f₁ f₂ * ell2Cov f₃ f₄ + ell2Cov f₁ f₃ * ell2Cov f₂ f₄ := by
  intro h
  obtain ⟨ν, -, hν, -⟩ := RapidDecreaseWhiteNoise.whiteNoise_exists
  have h1 := h ν hν (unitSeq 0) (unitSeq 0) (unitSeq 0) (unitSeq 0)
  rw [integral_eval_mul_four_whiteNoise hν, ell2Cov_unitSeq] at h1
  norm_num at h1

/-- A non-symmetric bilinear form on `ℝ × ℝ`: `asymmForm x y = x.1 · y.2`. -/
def asymmForm : LinearMap.BilinForm ℝ (ℝ × ℝ) :=
  (LinearMap.mul ℝ ℝ).compl₁₂ (LinearMap.fst ℝ ℝ ℝ) (LinearMap.snd ℝ ℝ ℝ)

theorem asymmForm_apply (x y : ℝ × ℝ) : asymmForm x y = x.1 * y.2 := rfl

/-- **Control: the symmetry hypothesis of `sum_sign_mul_three_mul_sq` does work.** For the
non-symmetric form `asymmForm` and `(f₁, f₂, f₃, f₄) = (e₁, e₁, e₂, e₂)` the polarized sum
`∑_S (-1)^(4-|S|) · 3 · B(g_S, g_S)²` is `12`, while `24` times the three pairings is `48`
(`B e₁ e₂ = 1`, `B e₂ e₁ = B e₁ e₁ = B e₂ e₂ = 0`). The polarized sum only sees the
quadratic form `B(g, g)`, hence only the symmetric part of `B`. -/
theorem sum_sign_mul_three_mul_sq_asymmForm :
    ∑ e : Bool × Bool × Bool × Bool, subsetSign e *
        (3 * (asymmForm (subsetSum e ((1 : ℝ), (0 : ℝ)) (1, 0) (0, 1) (0, 1))
          (subsetSum e ((1 : ℝ), (0 : ℝ)) (1, 0) (0, 1) (0, 1))) ^ 2) = 12 ∧
      24 * (asymmForm (1, 0) (1, 0) * asymmForm (0, 1) (0, 1) +
        asymmForm (1, 0) (0, 1) * asymmForm (1, 0) (0, 1) +
        asymmForm (1, 0) (0, 1) * asymmForm (1, 0) (0, 1)) = 48 := by
  constructor
  · simp only [Fintype.sum_prod_type, Fintype.sum_bool, subsetSign, subsetSum, ite_true,
      Bool.false_eq_true, ite_false, asymmForm_apply, Prod.fst_add, Prod.snd_add, Prod.fst_zero,
      Prod.snd_zero]
    norm_num
  · simp only [asymmForm_apply]
    norm_num

end Controls

end GaussianCylindricalIsserlis

/-! ### Checks, examples and guards -/

#check @GaussianCylindricalIsserlis.integral_id_pow_four_gaussianReal
#check @GaussianCylindricalIsserlis.integral_eval_pow_four_of_extends_gaussian
#check @GaussianCylindricalIsserlis.integral_eval_mul_four_of_extends_gaussian
#check @GaussianCylindricalIsserlis.integral_eval_mul_three_of_extends_gaussian
#check @GaussianCylindricalIsserlis.integral_eval_mul_four_whiteNoise
#check @GaussianCylindricalIsserlis.integral_eval_mul_four_diagGaussian
#check @GaussianCylindricalIsserlis.not_extends_gaussian_rademacherDual

/-- Instance: `N(0, 2)` has fourth moment `12`. -/
example : ∫ x, x ^ 4 ∂(gaussianReal 0 2) = 12 := by
  rw [GaussianCylindricalIsserlis.integral_id_pow_four_gaussianReal]
  norm_num

/-- Instance on `ℝ` with variance `2`: `∫ ω 1 · ω 1 · ω 3 · ω 3 dν = 2·18 + 6·6 + 6·6 = 108`
for the Minlos Gaussian (`B x y = 2 x y`). -/
example {ν : Measure (WeakDual ℝ ℝ)}
    (hν : CylindricalMeasure.Extends ν (CylindricalMeasure.gaussian
      (CylindricalMeasure.scaledMul 2) (CylindricalMeasure.scaledMul_symm 2)
      (CylindricalMeasure.scaledMul_nonneg (by norm_num)))) :
    ∫ ω, ω 1 * ω 1 * ω 3 * ω 3 ∂ν = 108 := by
  rw [GaussianCylindricalIsserlis.integral_eval_mul_four_of_extends_gaussian _ _ _ hν]
  simp only [CylindricalMeasure.scaledMul_apply]
  norm_num

/-- Instance under white noise: `∫ ω(δ₀) ω(δ₀) ω(δ₀) ω(δ₁) dν = 0` (every pairing contains a
cross pair `ell2Cov δ₀ δ₁ = 0`). -/
example {ν : Measure (WeakDual ℝ RapidDecrease)}
    (hν : CylindricalMeasure.Extends ν
      (CylindricalMeasure.gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ∫ ω, ω (RapidDecrease.unitSeq 0) * ω (RapidDecrease.unitSeq 0) *
      ω (RapidDecrease.unitSeq 0) * ω (RapidDecrease.unitSeq 1) ∂ν = 0 := by
  rw [GaussianCylindricalIsserlis.integral_eval_mul_four_whiteNoise hν]
  simp [CylindricalMeasure.ell2Cov_unitSeq]

/-- Instance under the diagonal Gaussian with `cₙ = (n+1)²`: `∫ ω(δ₁)⁴ dν = 3 · 4² = 48`. -/
example {ν : Measure (WeakDual ℝ RapidDecrease)}
    (hν : CylindricalMeasure.Extends ν (RapidDecreaseDiagonalGaussian.diagGaussian
      (RapidDecreaseDiagonalGaussian.tempered_weight_sq 1)
      (RapidDecreaseDiagonalGaussian.weight_sq_nonneg 1))) :
    ∫ ω, (ω (RapidDecrease.unitSeq 1)) ^ 4 ∂ν = 48 := by
  rw [GaussianCylindricalIsserlis.integral_eval_unitSeq_pow_four_diagGaussian _ _ hν]
  norm_num [rapidWeight]

assert_no_sorry GaussianCylindricalIsserlis.integral_id_pow_four_gaussianReal
assert_no_sorry GaussianCylindricalIsserlis.integral_eval_mul_four_of_extends_gaussian

assert_pure_kernel GaussianCylindricalIsserlis.hasDerivAt_exp_mul_sq
assert_pure_kernel GaussianCylindricalIsserlis.deriv_exp_mul_sq
assert_pure_kernel GaussianCylindricalIsserlis.deriv_two_exp_mul_sq
assert_pure_kernel GaussianCylindricalIsserlis.deriv_three_exp_mul_sq
assert_pure_kernel GaussianCylindricalIsserlis.deriv_four_exp_mul_sq_zero
assert_pure_kernel GaussianCylindricalIsserlis.mgf_id_gaussianReal_zero
assert_pure_kernel GaussianCylindricalIsserlis.integral_id_pow_four_gaussianReal
assert_pure_kernel GaussianCylindricalIsserlis.integral_id_pow_three_gaussianReal
assert_pure_kernel GaussianCylindricalIsserlis.integrable_pow_four_gaussianReal
assert_pure_kernel GaussianCylindricalIsserlis.integrable_pow_three_gaussianReal
assert_pure_kernel GaussianCylindricalIsserlis.subsetSign
assert_pure_kernel GaussianCylindricalIsserlis.subsetSum
assert_pure_kernel GaussianCylindricalIsserlis.subsetSign₃
assert_pure_kernel GaussianCylindricalIsserlis.subsetSum₃
assert_pure_kernel GaussianCylindricalIsserlis.mul_four_eq_sum_pow_four
assert_pure_kernel GaussianCylindricalIsserlis.mul_three_eq_sum_pow_three
assert_pure_kernel GaussianCylindricalIsserlis.sum_sign_mul_three_mul_sq
assert_pure_kernel GaussianCylindricalIsserlis.integrable_eval_pow_four_of_extends_gaussian
assert_pure_kernel GaussianCylindricalIsserlis.integrable_eval_pow_three_of_extends_gaussian
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_pow_four_of_extends_gaussian
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_pow_three_of_extends_gaussian
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_mul_four_of_extends_gaussian
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_mul_three_of_extends_gaussian
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_mul_four_whiteNoise
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_unitSeq_pow_four_whiteNoise
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_unitSeq_sq_mul_sq_whiteNoise
assert_pure_kernel GaussianCylindricalIsserlis.exists_whiteNoise_four_point
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_mul_four_diagGaussian
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_unitSeq_pow_four_diagGaussian
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_unitSeq_sq_mul_sq_diagGaussian
assert_pure_kernel GaussianCylindricalIsserlis.idDual
assert_pure_kernel GaussianCylindricalIsserlis.rademacherDual
assert_pure_kernel GaussianCylindricalIsserlis.isProbabilityMeasure_rademacherDual
assert_pure_kernel GaussianCylindricalIsserlis.integral_rademacherDual
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_one_sq_rademacherDual
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_one_pow_four_rademacherDual
assert_pure_kernel GaussianCylindricalIsserlis.not_extends_gaussian_rademacherDual
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_mul_four_ne_pairings_rademacherDual
assert_pure_kernel GaussianCylindricalIsserlis.not_forall_integral_eval_pow_four_of_second_moment
assert_pure_kernel GaussianCylindricalIsserlis.integral_id_pow_four_gaussianReal_one_ne_one
assert_pure_kernel GaussianCylindricalIsserlis.not_forall_integral_id_pow_four_eq_sq
assert_pure_kernel GaussianCylindricalIsserlis.not_forall_integral_eval_pow_four_eq_sq_whiteNoise
assert_pure_kernel GaussianCylindricalIsserlis.not_forall_two_pairings_whiteNoise
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_sq_mul_sq_of_orthogonal
assert_pure_kernel GaussianCylindricalIsserlis.integral_eval_mul_four_eq_pairings_of_extends_gaussian
assert_pure_kernel GaussianCylindricalIsserlis.asymmForm
assert_pure_kernel GaussianCylindricalIsserlis.asymmForm_apply
assert_pure_kernel GaussianCylindricalIsserlis.sum_sign_mul_three_mul_sq_asymmForm

#print axioms GaussianCylindricalIsserlis.integral_id_pow_four_gaussianReal
#print axioms GaussianCylindricalIsserlis.integral_id_pow_three_gaussianReal
#print axioms GaussianCylindricalIsserlis.integral_eval_pow_four_of_extends_gaussian
#print axioms GaussianCylindricalIsserlis.integral_eval_mul_four_of_extends_gaussian
#print axioms GaussianCylindricalIsserlis.integral_eval_mul_three_of_extends_gaussian
#print axioms GaussianCylindricalIsserlis.integral_eval_mul_four_whiteNoise
#print axioms GaussianCylindricalIsserlis.exists_whiteNoise_four_point
#print axioms GaussianCylindricalIsserlis.integral_eval_mul_four_diagGaussian
#print axioms GaussianCylindricalIsserlis.not_extends_gaussian_rademacherDual
#print axioms GaussianCylindricalIsserlis.not_forall_integral_eval_pow_four_of_second_moment
#print axioms GaussianCylindricalIsserlis.not_forall_integral_id_pow_four_eq_sq
#print axioms GaussianCylindricalIsserlis.not_forall_integral_eval_pow_four_eq_sq_whiteNoise
#print axioms GaussianCylindricalIsserlis.not_forall_two_pairings_whiteNoise
#print axioms GaussianCylindricalIsserlis.integral_eval_sq_mul_sq_of_orthogonal
#print axioms GaussianCylindricalIsserlis.integral_eval_mul_four_eq_pairings_of_extends_gaussian
#print axioms GaussianCylindricalIsserlis.sum_sign_mul_three_mul_sq_asymmForm

#print axioms GaussianCylindricalIsserlis.hasDerivAt_exp_mul_sq
#print axioms GaussianCylindricalIsserlis.deriv_exp_mul_sq
#print axioms GaussianCylindricalIsserlis.deriv_two_exp_mul_sq
#print axioms GaussianCylindricalIsserlis.deriv_three_exp_mul_sq
#print axioms GaussianCylindricalIsserlis.deriv_four_exp_mul_sq_zero
#print axioms GaussianCylindricalIsserlis.mgf_id_gaussianReal_zero
#print axioms GaussianCylindricalIsserlis.integrable_pow_four_gaussianReal
#print axioms GaussianCylindricalIsserlis.integrable_pow_three_gaussianReal
#print axioms GaussianCylindricalIsserlis.subsetSign
#print axioms GaussianCylindricalIsserlis.subsetSum
#print axioms GaussianCylindricalIsserlis.subsetSign₃
#print axioms GaussianCylindricalIsserlis.subsetSum₃
#print axioms GaussianCylindricalIsserlis.mul_four_eq_sum_pow_four
#print axioms GaussianCylindricalIsserlis.mul_three_eq_sum_pow_three
#print axioms GaussianCylindricalIsserlis.sum_sign_mul_three_mul_sq
#print axioms GaussianCylindricalIsserlis.integrable_eval_pow_four_of_extends_gaussian
#print axioms GaussianCylindricalIsserlis.integrable_eval_pow_three_of_extends_gaussian
#print axioms GaussianCylindricalIsserlis.integral_eval_pow_three_of_extends_gaussian
#print axioms GaussianCylindricalIsserlis.integral_eval_unitSeq_pow_four_whiteNoise
#print axioms GaussianCylindricalIsserlis.integral_eval_unitSeq_sq_mul_sq_whiteNoise
#print axioms GaussianCylindricalIsserlis.integral_eval_unitSeq_pow_four_diagGaussian
#print axioms GaussianCylindricalIsserlis.integral_eval_unitSeq_sq_mul_sq_diagGaussian
#print axioms GaussianCylindricalIsserlis.idDual
#print axioms GaussianCylindricalIsserlis.rademacherDual
#print axioms GaussianCylindricalIsserlis.isProbabilityMeasure_rademacherDual
#print axioms GaussianCylindricalIsserlis.integral_rademacherDual
#print axioms GaussianCylindricalIsserlis.integral_eval_one_sq_rademacherDual
#print axioms GaussianCylindricalIsserlis.integral_eval_one_pow_four_rademacherDual
#print axioms GaussianCylindricalIsserlis.integral_eval_mul_four_ne_pairings_rademacherDual
#print axioms GaussianCylindricalIsserlis.integral_id_pow_four_gaussianReal_one_ne_one
#print axioms GaussianCylindricalIsserlis.asymmForm
#print axioms GaussianCylindricalIsserlis.asymmForm_apply
end PhysProof
