/-
Copyright (c) 2026 Mischa. Apache 2.0.
Authors: Mischa / PhysProof contributors (Claude Code worker, session 1062).
-/

import Mathlib.NumberTheory.ZetaValues
import Mathlib.Probability.Independence.InfinitePi
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.FunctionalIntegral.EllTwoGaussian
import PhysProof.Analysis.Measure.RapidDecreaseWhiteNoise
import PhysProof.Util.AssertPureKernel

/-!
# Discrete white noise in coordinates: independent standard normals

`RapidDecreaseWhiteNoise.lean` builds discrete white noise: a probability measure `ν` on
`WeakDual ℝ RapidDecrease` (cylinder σ-algebra) extending the centred Gaussian cylindrical
measure `gaussian ell2Cov` of covariance `ell2Cov f g = ∑ₙ fₙ gₙ`, unique among such extensions.
Its module doc says, without proof, that "in coordinates this is a sequence of independent
standard Gaussians". This module proves that sentence and what follows from it about `ℓ²`.

Throughout, `ν` is ANY measure with `Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)`.
That hypothesis already forces `ν` to be a probability measure
(`isProbabilityMeasure_of_extends`), so no separate probability hypothesis is carried. Such a
`ν` exists (`whiteNoise_exists`), and `whiteNoise_coords_exists` packages one. The coordinates
are `ξₙ(ω) = ω(δₙ)`, `δₙ = RapidDecrease.unitSeq n`.

## Main results

* `ell2Cov_unitSeq`: `ell2Cov δₘ δₙ = if m = n then 1 else 0`. `bilinGram_unitSeq`: the Gram
  matrix of an injectively indexed family of unit sequences is the identity matrix.
* `whiteNoise_coords_map_eq_infinitePi`: the law of `(ξₙ)ₙ` on `ℕ → ℝ` is
  `Measure.infinitePi (fun _ => gaussianReal 0 1)`. Mathlib's `Measure.eq_infinitePi` reduces
  this to boxes over a finset `s ⊆ ℕ`. Enumerating `s` by `Fin s.card` (`Finset.equivFin`)
  turns each box into a finite marginal of the cylindrical measure (this is where `Extends` is
  used). Its Gram matrix is the identity, and `multivariateGaussian 0 1` is Mathlib's
  `stdGaussian`, the product of standard normals (`gaussianVec_one_eq_pi`).
* `whiteNoise_coord_map`, `whiteNoise_coords_iIndepFun`: each `ξₙ` has law `N(0,1)` and the
  family `(ξₙ)` is independent, via Mathlib's `iIndepFun_iff_map_fun_eq_infinitePi_map`.
* `whiteNoise_coords_ae_not_memℓp`: almost surely `(ξₙ)` is not square-summable. This is the
  in-tree `EllTwoGaussian.ae_not_memℓp_productGaussian` at constant variance `1`, pulled back
  along the coordinate map.
* Scaled coordinates, for any real weights `c : ℕ → ℝ`:
  `whiteNoise_scaled_coords_map` (the law of `(cₙ ξₙ)` is
  `EllTwoGaussian.productGaussian (scaledVar c)`, variances `cₙ²`);
  `whiteNoise_scaled_ae_memℓp` (if `∑ cₙ² < ∞`, `(cₙ ξₙ)` is almost surely in `ℓ²`),
  `whiteNoise_scaled_ae_not_memℓp` (if `∑ cₙ² = ∞`, it is almost surely not in `ℓ²`) and
  `whiteNoise_scaled_ae_memℓp_iff`; `whiteNoise_scaled_law` (its image in `ℓ²` under
  `EllTwoGaussian.toEll2` has law `EllTwoGaussian.ell2Gaussian (scaledVar c)`, with no
  summability hypothesis; when `∑ cₙ² = ∞` both sides are the point mass at `0`,
  `whiteNoise_scaled_law_eq_dirac`); and `whiteNoise_scaled_gaussianCharFunctionHolds` (when
  `∑ cₙ² < ∞` the image law has characteristic functional `exp (-⟪x, C x⟫ / 2)`,
  `C = diag (cₙ²)`).
* The damping `cₙ = (n+1)⁻¹`: `whiteNoise_damped_coords_map`, `whiteNoise_weighted_ae_memℓp`,
  `whiteNoise_weighted_law` (law `EllTwoGaussian.ell2Gaussian dampedVar`,
  `dampedVar n = (n+1)⁻²`), and `whiteNoise_weighted_meanEnergy`: the mean squared `ℓ²` norm
  of the damped noise is `∑ₙ (n+1)⁻² = π²/6` (Mathlib's `hasSum_zeta_two`).
* `whiteNoise_coords_exists`: an unconditional instance, via `whiteNoise_exists`.

## Controls

* `dirac_zero_coords_ne_infinitePi` (drop `Extends`): the Dirac mass at the zero functional is
  a probability measure on the weak dual whose coordinate law is not the product of standard
  normals. The hypothesis does work.
* `whiteNoise_coords_map_ne_infinitePi_two` (wrong variance): the coordinate law is not the
  product of `N(0, 2)`.
* `bilinGram_unitSeq_const_ne_one` (drop injectivity): the Gram matrix of `(δ₀, δ₀)` is not
  the identity.
* `whiteNoise_undamped_toEll2_eq_dirac` (drop the damping): without weights the image of the
  coordinates in `ℓ²` is the point mass at `0`, because `toEll2` sends every
  non-square-summable sequence to `0`. The damping is what makes `whiteNoise_weighted_law`
  non-degenerate.
* `whiteNoise_weighted_law_ne_dirac` (non-degeneracy): the damped `ℓ²` law is not the point
  mass at `0`, so `whiteNoise_weighted_law` does not hold for the trivial reason that
  `whiteNoise_undamped_toEll2_eq_dirac` does.
* `whiteNoise_damped_coords_map_ne_unsquared` (wrong power): the damped law is not the
  product with variances `(n+1)⁻¹`.

## Scope and what is not proved

* Not continuum white noise on `𝒮'(ℝ)`: the Hermite isomorphism `𝒮(ℝ) ≅ s` is not in the tree,
  so nothing here concerns Schwartz space, a free field or Yang–Mills (same scope as
  `RapidDecreaseWhiteNoise.lean`).
* Every statement is about the cylinder σ-algebra of the weak dual and the countable family
  `ω(δₙ)`. That `ω` is determined by its coordinates (`ω f = ∑ₙ fₙ ω(δₙ)`, which would follow
  from continuity of `ω` and convergence of truncations in `s`) is NOT proved here; the
  coordinate statements do not use it.
* The tree proves only almost-everywhere measurability of `EllTwoGaussian.toEll2`
  (`EllTwoGaussian.aemeasurable_toEll2`, under a summable-variance product law); the `ℓ²` laws
  here are push-forwards along it, as in `EllTwoGaussian.ell2Gaussian` itself. Measurability of
  the total map is neither used nor proved.
* The `ℓ²`-image results are for diagonal damping in the unit-sequence basis only.

Provenance: session 1062, task claude-white-noise-coords-iid-2026-11-16.
-/

noncomputable section

namespace PhysProof.RapidDecreaseWhiteNoise

open MeasureTheory ProbabilityTheory CylindricalMeasure GaussianCylindrical Filter
open scoped ENNReal NNReal

open RapidDecrease (unitSeq)

/-! ### The Gram matrix of the unit sequences -/

/-- **The unit sequences are `ell2Cov`-orthonormal**: `ell2Cov δₘ δₙ = δₘₙ`. -/
theorem ell2Cov_unitSeq (m n : ℕ) :
    ell2Cov (unitSeq m) (unitSeq n) = if m = n then 1 else 0 := by
  rw [ell2Cov_apply, RapidDecrease.weightLp_unitSeq, RapidDecrease.weightLp_unitSeq,
    real_inner_smul_left, real_inner_smul_right, RapidDecrease.inner_single_single]
  simp [rapidWeight]

/-- **The Gram matrix of distinct unit sequences is the identity.** For an injective index map
`e : Fin k → ℕ`, `(ell2Cov δ_{e i} δ_{e j})ᵢⱼ = 1`. Injectivity is needed:
`bilinGram_unitSeq_const_ne_one`. -/
theorem bilinGram_unitSeq {k : ℕ} {e : Fin k → ℕ} (he : Function.Injective e) :
    bilinGram ell2Cov (fun i => unitSeq (e i)) = 1 := by
  ext i j
  simp [bilinGram, ell2Cov_unitSeq, Matrix.one_apply, he.eq_iff]

/-- **Negative control for injectivity:** the Gram matrix of the repeated family `(δ₀, δ₀)` is
the all-ones matrix, not the identity. -/
theorem bilinGram_unitSeq_const_ne_one :
    bilinGram ell2Cov (fun _ : Fin 2 => unitSeq 0) ≠ 1 := by
  intro h
  have h01 := congrFun (congrFun h 0) 1
  simp [bilinGram, ell2Cov_unitSeq] at h01

/-- The centred Gaussian on `Fin k → ℝ` with identity covariance is the product of standard
normals: `gaussianVec 1 = Measure.pi (fun _ => N(0,1))`. From Mathlib's
`multivariateGaussian_zero_one` and `map_pi_eq_stdGaussian`. -/
theorem gaussianVec_one_eq_pi (k : ℕ) :
    gaussianVec (1 : Matrix (Fin k) (Fin k) ℝ) =
      Measure.pi (fun _ : Fin k => gaussianReal 0 1) := by
  rw [gaussianVec, multivariateGaussian_zero_one, ← map_pi_eq_stdGaussian,
    Measure.map_map (by fun_prop) (by fun_prop)]
  exact Measure.map_id

/-- A measure on the weak dual that extends a cylindrical measure is a probability measure:
its push-forward to `Fin 0 → ℝ` is the probability marginal of the empty family. -/
theorem isProbabilityMeasure_of_extends {E : Type*} [AddCommGroup E] [Module ℝ E]
    [TopologicalSpace E] {ν : Measure (WeakDual ℝ E)} {μ : CylindricalMeasure E}
    (h : Extends ν μ) : IsProbabilityMeasure ν := by
  have h1 : ν.map (WeakDual.evalAt (Fin.elim0 : Fin 0 → E)) Set.univ =
      μ.marginal 0 Fin.elim0 Set.univ := by rw [h 0 Fin.elim0]
  rw [Measure.map_apply (WeakDual.measurable_evalAt _) MeasurableSet.univ,
    Set.preimage_univ] at h1
  exact ⟨h1.trans measure_univ⟩

/-! ### The coordinate law -/

variable {ν : Measure (WeakDual ℝ RapidDecrease)}

/-- The coordinate map `ω ↦ (ω δₙ)ₙ` is measurable for the cylinder σ-algebra. -/
theorem measurable_coords :
    Measurable (fun (ω : WeakDual ℝ RapidDecrease) (n : ℕ) => ω (unitSeq n)) :=
  measurable_pi_iff.2 fun _ => WeakDual.measurable_eval _

/-- **Finite marginals.** For distinct indices `e 0, …, e (k-1)`, the joint law of
`(ω δ_{e i})ᵢ` under `ν` is the product of `k` standard normals. -/
theorem map_evalAt_unitSeq (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg))
    {k : ℕ} {e : Fin k → ℕ} (he : Function.Injective e) :
    ν.map (fun ω (i : Fin k) => ω (unitSeq (e i))) =
      Measure.pi (fun _ : Fin k => gaussianReal 0 1) := by
  have h : ν.map (WeakDual.evalAt fun i => unitSeq (e i)) =
      gaussianVec (bilinGram ell2Cov fun i => unitSeq (e i)) := hν k _
  rw [bilinGram_unitSeq he, gaussianVec_one_eq_pi] at h
  exact h

/-- **Discrete white noise in coordinates is i.i.d. standard normal (joint law).** For every
measure `ν` on `WeakDual ℝ RapidDecrease` extending the Gaussian cylindrical measure of
covariance `ell2Cov`, the law of the coordinate sequence `(ω δₙ)ₙ` is the countable product of
standard normals. -/
theorem whiteNoise_coords_map_eq_infinitePi
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν.map (fun ω (n : ℕ) => ω (unitSeq n)) =
      Measure.infinitePi (fun _ : ℕ => gaussianReal 0 1) := by
  refine Measure.eq_infinitePi _ fun s t ht => ?_
  rw [Measure.map_apply measurable_coords (MeasurableSet.pi s.countable_toSet fun i _ => ht i)]
  set e : Fin s.card ≃ s := s.equivFin.symm
  have he : Function.Injective (fun i : Fin s.card => (e i : ℕ)) :=
    Subtype.val_injective.comp e.injective
  have hpre : (fun (ω : WeakDual ℝ RapidDecrease) (n : ℕ) => ω (unitSeq n)) ⁻¹'
      (s : Set ℕ).pi t =
      (fun ω (i : Fin s.card) => ω (unitSeq (e i))) ⁻¹' Set.univ.pi (fun i => t (e i)) := by
    ext ω
    simp only [Set.mem_preimage, Set.mem_pi, Finset.mem_coe, Set.mem_univ, true_implies]
    constructor
    · intro h i
      exact h _ (e i).2
    · intro h n hn
      simpa using h (e.symm ⟨n, hn⟩)
  rw [hpre, ← Measure.map_apply (measurable_pi_iff.2 fun i => WeakDual.measurable_eval _)
    (MeasurableSet.univ_pi fun i => ht _), map_evalAt_unitSeq hν he, Measure.pi_pi,
    ← Finset.prod_coe_sort s]
  exact Fintype.prod_equiv e _ _ (fun _ => rfl)

/-- **Each coordinate is a standard normal:** `ω δₙ ~ N(0,1)` under `ν`. -/
theorem whiteNoise_coord_map (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg))
    (n : ℕ) : ν.map (fun ω => ω (unitSeq n)) = gaussianReal 0 1 := by
  have h := congrArg (fun P : Measure (ℕ → ℝ) => P.map (fun x => x n))
    (whiteNoise_coords_map_eq_infinitePi hν)
  rwa [Measure.map_map (measurable_pi_apply n) measurable_coords,
    Measure.infinitePi_map_eval] at h

/-- **The coordinates are independent.** Together with `whiteNoise_coord_map`: the coordinates
`ω δₙ` of discrete white noise are i.i.d. standard normals. -/
theorem whiteNoise_coords_iIndepFun
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    iIndepFun (fun (n : ℕ) (ω : WeakDual ℝ RapidDecrease) => ω (unitSeq n)) ν := by
  have := isProbabilityMeasure_of_extends hν
  rw [iIndepFun_iff_map_fun_eq_infinitePi_map (fun n => WeakDual.measurable_eval _)]
  simp_rw [whiteNoise_coord_map hν]
  exact whiteNoise_coords_map_eq_infinitePi hν

/-- **Unconditional form.** There is a probability measure on `WeakDual ℝ RapidDecrease`
extending `gaussian ell2Cov` (it is unique, `whiteNoise_unique`) whose coordinates are i.i.d.
standard normals. -/
theorem whiteNoise_coords_exists :
    ∃ ν : Measure (WeakDual ℝ RapidDecrease), IsProbabilityMeasure ν ∧
      Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg) ∧
      ν.map (fun ω (n : ℕ) => ω (unitSeq n)) =
        Measure.infinitePi (fun _ : ℕ => gaussianReal 0 1) ∧
      iIndepFun (fun (n : ℕ) (ω : WeakDual ℝ RapidDecrease) => ω (unitSeq n)) ν := by
  obtain ⟨ν, hp, hν, -⟩ := whiteNoise_exists
  exact ⟨ν, hp, hν, whiteNoise_coords_map_eq_infinitePi hν, whiteNoise_coords_iIndepFun hν⟩

/-! ### Too rough for `ℓ²` -/

/-- The constant sequence `1` is not summable in `ℝ≥0`. -/
theorem not_summable_const_one_nnreal : ¬ Summable (fun _ : ℕ => (1 : ℝ≥0)) := by
  intro h
  have h' : Summable (fun _ : ℕ => (1 : ℝ)) := by
    have := NNReal.summable_coe.2 h
    simpa using this
  exact one_ne_zero ((summable_const_iff (1 : ℝ)).1 h')

/-- **White noise is almost surely not square-summable.** For `ν`-almost every `ω`, the
coordinate sequence `(ω δₙ)ₙ` is not in `ℓ²`. -/
theorem whiteNoise_coords_ae_not_memℓp
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ∀ᵐ ω ∂ν, ¬ Memℓp (fun n => ω (unitSeq n)) 2 := by
  have h := EllTwoGaussian.ae_not_memℓp_productGaussian (fun _ => 1)
    not_summable_const_one_nnreal
  have h2 : EllTwoGaussian.productGaussian (fun _ => 1) =
      ν.map (fun ω (n : ℕ) => ω (unitSeq n)) := by
    rw [whiteNoise_coords_map_eq_infinitePi hν, EllTwoGaussian.productGaussian]
  rw [h2] at h
  exact ae_of_ae_map measurable_coords.aemeasurable h

/-- **Control: without damping the `ℓ²` image collapses.** `EllTwoGaussian.toEll2` sends every
non-square-summable sequence to `0`, so the image in `ℓ²` of the undamped coordinates is the
point mass at `0`. -/
theorem whiteNoise_undamped_toEll2_eq_dirac
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν.map (fun ω => EllTwoGaussian.toEll2 (fun n => ω (unitSeq n))) = Measure.dirac 0 := by
  have := isProbabilityMeasure_of_extends hν
  have h : (fun ω : WeakDual ℝ RapidDecrease => EllTwoGaussian.toEll2 (fun n => ω (unitSeq n)))
      =ᵐ[ν] fun _ => (0 : EllTwoGaussian.Ell2) := by
    filter_upwards [whiteNoise_coords_ae_not_memℓp hν] with ω hω
    simp [EllTwoGaussian.toEll2, hω]
  rw [Measure.map_congr h, Measure.map_const, measure_univ, one_smul]

/-! ### Scaled coordinates -/

/-- The variances `cₙ²` of the scaled coordinates `cₙ ξₙ`, as `ℝ≥0`. -/
def scaledVar (c : ℕ → ℝ) (n : ℕ) : ℝ≥0 := ⟨c n ^ 2, sq_nonneg _⟩

@[simp] theorem coe_scaledVar (c : ℕ → ℝ) (n : ℕ) : (scaledVar c n : ℝ) = c n ^ 2 := rfl

theorem summable_scaledVar_iff (c : ℕ → ℝ) :
    Summable (scaledVar c) ↔ Summable (fun n => c n ^ 2) := by
  rw [← NNReal.summable_coe]
  rfl

theorem measurable_scaledCoords (c : ℕ → ℝ) :
    Measurable (fun (ω : WeakDual ℝ RapidDecrease) (n : ℕ) => c n * ω (unitSeq n)) :=
  measurable_pi_iff.2 fun _ => (WeakDual.measurable_eval _).const_mul _

/-- **Law of the scaled coordinates.** For any real weights `c`, the sequence `(cₙ ω δₙ)ₙ` has
law `EllTwoGaussian.productGaussian (scaledVar c)`: independent `N(0, cₙ²)`. No summability is
assumed. -/
theorem whiteNoise_scaled_coords_map
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (c : ℕ → ℝ) :
    ν.map (fun ω (n : ℕ) => c n * ω (unitSeq n)) =
      EllTwoGaussian.productGaussian (scaledVar c) := by
  have hD : Measurable (fun (y : ℕ → ℝ) (n : ℕ) => c n * y n) := by fun_prop
  have hcomp : (fun ω (n : ℕ) => c n * ω (unitSeq n)) =
      (fun (y : ℕ → ℝ) (n : ℕ) => c n * y n) ∘
        (fun (ω : WeakDual ℝ RapidDecrease) (n : ℕ) => ω (unitSeq n)) := rfl
  rw [hcomp, ← Measure.map_map hD measurable_coords, whiteNoise_coords_map_eq_infinitePi hν,
    Measure.infinitePi_map_pi _ (f := fun (n : ℕ) (x : ℝ) => c n * x)
      (fun n => measurable_const_mul _), EllTwoGaussian.productGaussian]
  congr 1
  funext n
  rw [gaussianReal_map_const_mul, mul_zero, mul_one]
  rfl

/-- **Square-summable weights put the scaled noise in `ℓ²`.** If `∑ cₙ² < ∞` then
`(cₙ ω δₙ)ₙ ∈ ℓ²` for `ν`-almost every `ω` (`EllTwoGaussian.ae_memℓp_productGaussian`, pulled
back along the coordinate map). -/
theorem whiteNoise_scaled_ae_memℓp
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (c : ℕ → ℝ)
    (hc : Summable (fun n => c n ^ 2)) :
    ∀ᵐ ω ∂ν, Memℓp (fun n : ℕ => c n * ω (unitSeq n)) 2 := by
  have h1 : ∀ᵐ y ∂(ν.map (fun ω (n : ℕ) => c n * ω (unitSeq n))), Memℓp y 2 := by
    rw [whiteNoise_scaled_coords_map hν c]
    exact EllTwoGaussian.ae_memℓp_productGaussian _ ((summable_scaledVar_iff c).2 hc)
  exact ae_of_ae_map (measurable_scaledCoords c).aemeasurable h1

/-- **Otherwise the scaled noise is almost surely outside `ℓ²`.** If `∑ cₙ² = ∞` then
`(cₙ ω δₙ)ₙ ∉ ℓ²` for `ν`-almost every `ω` (`EllTwoGaussian.ae_not_memℓp_productGaussian`,
pulled back). -/
theorem whiteNoise_scaled_ae_not_memℓp
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (c : ℕ → ℝ)
    (hc : ¬ Summable (fun n => c n ^ 2)) :
    ∀ᵐ ω ∂ν, ¬ Memℓp (fun n : ℕ => c n * ω (unitSeq n)) 2 := by
  have h1 : ∀ᵐ y ∂(ν.map (fun ω (n : ℕ) => c n * ω (unitSeq n))), ¬ Memℓp y 2 := by
    rw [whiteNoise_scaled_coords_map hν c]
    exact EllTwoGaussian.ae_not_memℓp_productGaussian _
      (fun h => hc ((summable_scaledVar_iff c).1 h))
  exact ae_of_ae_map (measurable_scaledCoords c).aemeasurable h1

/-- **The scaled noise is almost surely in `ℓ²` exactly when the weights are square-summable:**
`(∀ᵐ ω, (cₙ ω δₙ)ₙ ∈ ℓ²) ↔ ∑ cₙ² < ∞`. The reverse direction is `whiteNoise_scaled_ae_memℓp`;
the forward one uses `whiteNoise_scaled_ae_not_memℓp` and `ν ≠ 0`. -/
theorem whiteNoise_scaled_ae_memℓp_iff
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (c : ℕ → ℝ) :
    (∀ᵐ ω ∂ν, Memℓp (fun n : ℕ => c n * ω (unitSeq n)) 2) ↔ Summable (fun n => c n ^ 2) := by
  refine ⟨fun h => ?_, whiteNoise_scaled_ae_memℓp hν c⟩
  by_contra hs
  have hF : ∀ᵐ _ ∂ν, False := by
    filter_upwards [h, whiteNoise_scaled_ae_not_memℓp hν c hs] with ω h1 h2
    exact h2 h1
  have := isProbabilityMeasure_of_extends hν
  exact IsProbabilityMeasure.ne_zero ν (ae_eq_bot.1 (eventually_false_iff_eq_bot.1 hF))

/-- **Without square-summable weights the `ℓ²` image is the point mass at `0`**, because
`EllTwoGaussian.toEll2` sends every non-square-summable sequence to `0`. -/
theorem whiteNoise_scaled_law_eq_dirac
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (c : ℕ → ℝ)
    (hc : ¬ Summable (fun n => c n ^ 2)) :
    ν.map (fun ω => EllTwoGaussian.toEll2 (fun n => c n * ω (unitSeq n))) =
      Measure.dirac 0 := by
  have := isProbabilityMeasure_of_extends hν
  have h : (fun ω : WeakDual ℝ RapidDecrease =>
      EllTwoGaussian.toEll2 (fun n => c n * ω (unitSeq n))) =ᵐ[ν]
        fun _ => (0 : EllTwoGaussian.Ell2) := by
    filter_upwards [whiteNoise_scaled_ae_not_memℓp hν c hc] with ω hω
    simp [EllTwoGaussian.toEll2, hω]
  rw [Measure.map_congr h, Measure.map_const, measure_univ, one_smul]

/-- **The `ℓ²` law of scaled white noise.** For any real weights `c`, the image of
`(cₙ ω δₙ)ₙ` in `ℓ²` under `EllTwoGaussian.toEll2` has law
`EllTwoGaussian.ell2Gaussian (scaledVar c)`. No summability is assumed. When `∑ cₙ² < ∞` this
is the centred Gaussian on `ℓ²` with diagonal covariance `diag (cₙ²)`
(`whiteNoise_scaled_gaussianCharFunctionHolds`); when `∑ cₙ² = ∞` both sides are the point
mass at `0` (`whiteNoise_scaled_law_eq_dirac`,
`EllTwoGaussian.ell2Gaussian_eq_dirac_of_not_summable`), so the content is the summable case. -/
theorem whiteNoise_scaled_law
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (c : ℕ → ℝ) :
    ν.map (fun ω => EllTwoGaussian.toEll2 (fun n => c n * ω (unitSeq n))) =
      EllTwoGaussian.ell2Gaussian (scaledVar c) := by
  by_cases hc : Summable (fun n => c n ^ 2)
  · have hf := (measurable_scaledCoords c).aemeasurable (μ := ν)
    have hg : AEMeasurable EllTwoGaussian.toEll2
        (ν.map (fun ω (n : ℕ) => c n * ω (unitSeq n))) := by
      rw [whiteNoise_scaled_coords_map hν c]
      exact EllTwoGaussian.aemeasurable_toEll2 _ ((summable_scaledVar_iff c).2 hc)
    rw [EllTwoGaussian.ell2Gaussian, ← whiteNoise_scaled_coords_map hν c,
      AEMeasurable.map_map_of_aemeasurable hg hf]
    rfl
  · rw [whiteNoise_scaled_law_eq_dirac hν c hc,
      EllTwoGaussian.ell2Gaussian_eq_dirac_of_not_summable _
        (fun h => hc ((summable_scaledVar_iff c).1 h))]

/-- **Characteristic functional of square-summably scaled white noise in `ℓ²`:**
`exp (-⟪x, C x⟫ / 2)` with `C = diag (cₙ²)` (`EllTwoGaussian.diagCovariance`). -/
theorem whiteNoise_scaled_gaussianCharFunctionHolds
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) (c : ℕ → ℝ)
    (hc : Summable (fun n => c n ^ 2)) :
    GaussianCharFunctionHolds (0 : EllTwoGaussian.Ell2)
      (EllTwoGaussian.diagCovariance (scaledVar c) ((summable_scaledVar_iff c).2 hc))
      (ν.map (fun ω => EllTwoGaussian.toEll2 (fun n => c n * ω (unitSeq n)))) := by
  rw [whiteNoise_scaled_law hν c]
  exact EllTwoGaussian.gaussianCharFunctionHolds_ell2 _ _

/-! ### The damping `(n+1)⁻¹` -/

/-- The damped variances `(n+1)⁻²`. -/
def dampedVar (n : ℕ) : ℝ≥0 := (((n : ℝ≥0) + 1) ^ 2)⁻¹

theorem coe_dampedVar (n : ℕ) : (dampedVar n : ℝ) = (((n : ℝ) + 1) ^ 2)⁻¹ := by
  simp [dampedVar]

theorem scaledVar_damped : scaledVar (fun n => ((n : ℝ) + 1)⁻¹) = dampedVar := by
  funext n
  apply NNReal.eq
  rw [coe_scaledVar, coe_dampedVar, inv_pow]

theorem summable_damped_sq : Summable (fun n : ℕ => (((n : ℝ) + 1)⁻¹) ^ 2) := by
  simp_rw [inv_pow]
  exact RapidDecrease.summable_inv_succ_sq

theorem summable_dampedVar : Summable dampedVar := by
  rw [← scaledVar_damped, summable_scaledVar_iff]
  exact summable_damped_sq

/-- The damped coordinates `((n+1)⁻¹ ω δₙ)ₙ` are independent `N(0, (n+1)⁻²)`. -/
theorem whiteNoise_damped_coords_map
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν.map (fun ω (n : ℕ) => ((n : ℝ) + 1)⁻¹ * ω (unitSeq n)) =
      EllTwoGaussian.productGaussian dampedVar := by
  rw [← scaledVar_damped]
  exact whiteNoise_scaled_coords_map hν _

/-- **Damped white noise is almost surely square-summable.** -/
theorem whiteNoise_weighted_ae_memℓp
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ∀ᵐ ω ∂ν, Memℓp (fun n : ℕ => ((n : ℝ) + 1)⁻¹ * ω (unitSeq n)) 2 :=
  whiteNoise_scaled_ae_memℓp hν _ summable_damped_sq

/-- **The law of damped white noise in `ℓ²`.** The image of `((n+1)⁻¹ ω δₙ)ₙ` in `ℓ²` has law
`EllTwoGaussian.ell2Gaussian dampedVar`, the centred Gaussian on `ℓ²` with diagonal covariance
`diag ((n+1)⁻²)`. -/
theorem whiteNoise_weighted_law
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν.map (fun ω => EllTwoGaussian.toEll2 (fun n => ((n : ℝ) + 1)⁻¹ * ω (unitSeq n))) =
      EllTwoGaussian.ell2Gaussian dampedVar := by
  rw [← scaledVar_damped]
  exact whiteNoise_scaled_law hν _

/-- The Basel sum: `∑ₙ (n+1)⁻² = π²/6` (Mathlib's `hasSum_zeta_two`, shifted by one). -/
theorem hasSum_dampedVar : HasSum (fun n => (dampedVar n : ℝ)) (Real.pi ^ 2 / 6) := by
  have h := (hasSum_nat_add_iff' 1).2 hasSum_zeta_two
  simp only [Finset.range_one, Finset.sum_singleton, CharP.cast_eq_zero, ne_eq,
    OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, div_zero, sub_zero] at h
  convert h using 1
  funext n
  rw [coe_dampedVar]
  push_cast
  ring

/-- **Mean energy of damped white noise is the Basel sum:** `E ‖X‖² = ∑ₙ (n+1)⁻² = π²/6` for
`X` the `ℓ²` image of `((n+1)⁻¹ ω δₙ)ₙ` (from `EllTwoGaussian.lintegral_nnnorm_sq_ell2Gaussian`). -/
theorem whiteNoise_weighted_meanEnergy
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ∫⁻ x, ((‖x‖₊ ^ 2 : ℝ≥0) : ℝ≥0∞) ∂(ν.map
      (fun ω => EllTwoGaussian.toEll2 (fun n => ((n : ℝ) + 1)⁻¹ * ω (unitSeq n)))) =
      ENNReal.ofReal (Real.pi ^ 2 / 6) := by
  rw [whiteNoise_weighted_law hν,
    EllTwoGaussian.lintegral_nnnorm_sq_ell2Gaussian _ summable_dampedVar]
  have hc : (fun n => (dampedVar n : ℝ≥0∞)) = fun n => ENNReal.ofReal (dampedVar n : ℝ) := by
    funext n
    rw [ENNReal.ofReal_coe_nnreal]
  rw [hc, ← ENNReal.ofReal_tsum_of_nonneg (fun n => NNReal.coe_nonneg _)
    hasSum_dampedVar.summable, hasSum_dampedVar.tsum_eq]

/-! ### Negative controls -/

/-- `N(0,1)` is not the point mass at `0` (their variances are `1` and `0`). -/
theorem gaussianReal_zero_one_ne_dirac_zero : gaussianReal 0 1 ≠ Measure.dirac (0 : ℝ) := by
  intro h
  rw [← gaussianReal_zero_var] at h
  have h4 := congrArg (fun P : Measure ℝ => Var[fun x => x; P]) h
  simp only [variance_fun_id_gaussianReal] at h4
  norm_num at h4

/-- **Negative control: `Extends` is load-bearing.** The Dirac mass at the zero functional is a
probability measure on `WeakDual ℝ RapidDecrease`, and its coordinate law is not the product of
standard normals (its first coordinate is the point mass at `0`). -/
theorem dirac_zero_coords_ne_infinitePi :
    (Measure.dirac (0 : WeakDual ℝ RapidDecrease)).map (fun ω (n : ℕ) => ω (unitSeq n)) ≠
      Measure.infinitePi (fun _ : ℕ => gaussianReal 0 1) := by
  intro h
  have h2 := congrArg (fun P : Measure (ℕ → ℝ) => P.map (fun x => x 0)) h
  rw [Measure.map_map (measurable_pi_apply 0) measurable_coords, Measure.infinitePi_map_eval,
    Measure.map_dirac' ((measurable_pi_apply 0).comp measurable_coords)] at h2
  apply gaussianReal_zero_one_ne_dirac_zero
  rw [← h2]
  rfl

/-- **Negative control: the variance is `1`.** The coordinate law is not the product of
`N(0, 2)` (the first coordinate has variance `1`). -/
theorem whiteNoise_coords_map_ne_infinitePi_two
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν.map (fun ω (n : ℕ) => ω (unitSeq n)) ≠
      Measure.infinitePi (fun _ : ℕ => gaussianReal 0 2) := by
  intro h
  have h2 := congrArg (fun P : Measure (ℕ → ℝ) => P.map (fun x => x 0)) h
  rw [Measure.map_map (measurable_pi_apply 0) measurable_coords,
    Measure.infinitePi_map_eval] at h2
  have h3 : ν.map (fun ω => ω (unitSeq 0)) = gaussianReal 0 2 := h2
  rw [whiteNoise_coord_map hν] at h3
  have h4 := congrArg (fun P : Measure ℝ => Var[fun x => x; P]) h3
  simp only [variance_fun_id_gaussianReal] at h4
  norm_num at h4

/-- **Negative control: the damping enters squared.** The damped law is not the product with
variances `(n+1)⁻¹` (at `n = 1` the variances are `1/4` and `1/2`). -/
theorem whiteNoise_damped_coords_map_ne_unsquared
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν.map (fun ω (n : ℕ) => ((n : ℝ) + 1)⁻¹ * ω (unitSeq n)) ≠
      EllTwoGaussian.productGaussian (fun n => ((n : ℝ≥0) + 1)⁻¹) := by
  rw [whiteNoise_damped_coords_map hν]
  intro h
  have h2 := congrArg (fun P : Measure (ℕ → ℝ) => P.map (fun x => x 1)) h
  simp only [EllTwoGaussian.productGaussian, Measure.infinitePi_map_eval] at h2
  have h4 := congrArg (fun P : Measure ℝ => Var[fun x => x; P]) h2
  simp only [variance_fun_id_gaussianReal, coe_dampedVar] at h4
  norm_num at h4

/-- **Negative control: the damped `ℓ²` law is not degenerate.** Unlike the undamped image
(`whiteNoise_undamped_toEll2_eq_dirac`), the image of the damped coordinates is not the point
mass at `0`: the point mass fails the characteristic-functional identity at `e₀`
(`EllTwoGaussian.not_gaussianCharFunctionHolds_dirac`, with `dampedVar 0 = 1 ≠ 0`). -/
theorem whiteNoise_weighted_law_ne_dirac
    (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν.map (fun ω => EllTwoGaussian.toEll2 (fun n => ((n : ℝ) + 1)⁻¹ * ω (unitSeq n))) ≠
      Measure.dirac 0 := by
  rw [whiteNoise_weighted_law hν]
  intro h
  have h1 := EllTwoGaussian.gaussianCharFunctionHolds_ell2 dampedVar summable_dampedVar
  rw [h] at h1
  exact EllTwoGaussian.not_gaussianCharFunctionHolds_dirac dampedVar summable_dampedVar
    (by simp [dampedVar]) h1

/-! ### Checks -/

-- Concrete Gram entries: `⟨δ₃, δ₃⟩ = 1`, `⟨δ₂, δ₅⟩ = 0`.
example : ell2Cov (unitSeq 3) (unitSeq 3) = 1 := by rw [ell2Cov_unitSeq]; simp
example : ell2Cov (unitSeq 2) (unitSeq 5) = 0 := by rw [ell2Cov_unitSeq]; simp

-- The Gram matrix of `δ₀, δ₁, δ₂` is the `3 × 3` identity.
example : bilinGram ell2Cov (fun i : Fin 3 => unitSeq i) = 1 :=
  bilinGram_unitSeq Fin.val_injective

-- The damped variance at `n = 1` is `1/4`.
example : (dampedVar 1 : ℝ) = 1 / 4 := by rw [coe_dampedVar]; norm_num

-- Two distinct coordinates are independent, and the seventh is a standard normal.
example (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    IndepFun (fun ω : WeakDual ℝ RapidDecrease => ω (unitSeq 0))
      (fun ω => ω (unitSeq 1)) ν :=
  (whiteNoise_coords_iIndepFun hν).indepFun (by decide)

example (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν.map (fun ω => ω (unitSeq 7)) = gaussianReal 0 1 :=
  whiteNoise_coord_map hν 7

-- Weights `2⁻ⁿ` are square-summable, so `(2⁻ⁿ ω δₙ)` is almost surely in `ℓ²`.
example (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ∀ᵐ ω ∂ν, Memℓp (fun n : ℕ => ((1 : ℝ) / 2) ^ n * ω (unitSeq n)) 2 := by
  refine (whiteNoise_scaled_ae_memℓp_iff hν _).2 ?_
  simp_rw [← pow_mul]
  exact summable_geometric_of_lt_one (by norm_num) (by norm_num) |>.comp_injective
    (fun a b h => by simpa using h)

#check @whiteNoise_coords_map_eq_infinitePi
#check @whiteNoise_coords_iIndepFun
#check @whiteNoise_coords_ae_not_memℓp
#check @whiteNoise_weighted_law
#check @whiteNoise_scaled_ae_memℓp_iff

end PhysProof.RapidDecreaseWhiteNoise

namespace PhysProof.RapidDecreaseWhiteNoise

assert_no_sorry whiteNoise_coords_map_eq_infinitePi
assert_no_sorry whiteNoise_weighted_law

assert_pure_kernel ell2Cov_unitSeq
assert_pure_kernel bilinGram_unitSeq
assert_pure_kernel bilinGram_unitSeq_const_ne_one
assert_pure_kernel gaussianVec_one_eq_pi
assert_pure_kernel isProbabilityMeasure_of_extends
assert_pure_kernel measurable_coords
assert_pure_kernel map_evalAt_unitSeq
assert_pure_kernel whiteNoise_coords_map_eq_infinitePi
assert_pure_kernel whiteNoise_coord_map
assert_pure_kernel whiteNoise_coords_iIndepFun
assert_pure_kernel whiteNoise_coords_exists
assert_pure_kernel not_summable_const_one_nnreal
assert_pure_kernel whiteNoise_coords_ae_not_memℓp
assert_pure_kernel whiteNoise_undamped_toEll2_eq_dirac
assert_pure_kernel scaledVar
assert_pure_kernel coe_scaledVar
assert_pure_kernel summable_scaledVar_iff
assert_pure_kernel measurable_scaledCoords
assert_pure_kernel whiteNoise_scaled_coords_map
assert_pure_kernel whiteNoise_scaled_ae_memℓp
assert_pure_kernel whiteNoise_scaled_ae_not_memℓp
assert_pure_kernel whiteNoise_scaled_ae_memℓp_iff
assert_pure_kernel whiteNoise_scaled_law
assert_pure_kernel whiteNoise_scaled_law_eq_dirac
assert_pure_kernel whiteNoise_scaled_gaussianCharFunctionHolds
assert_pure_kernel dampedVar
assert_pure_kernel coe_dampedVar
assert_pure_kernel scaledVar_damped
assert_pure_kernel summable_damped_sq
assert_pure_kernel summable_dampedVar
assert_pure_kernel whiteNoise_damped_coords_map
assert_pure_kernel whiteNoise_weighted_ae_memℓp
assert_pure_kernel whiteNoise_weighted_law
assert_pure_kernel hasSum_dampedVar
assert_pure_kernel whiteNoise_weighted_meanEnergy
assert_pure_kernel gaussianReal_zero_one_ne_dirac_zero
assert_pure_kernel dirac_zero_coords_ne_infinitePi
assert_pure_kernel whiteNoise_coords_map_ne_infinitePi_two
assert_pure_kernel whiteNoise_damped_coords_map_ne_unsquared
assert_pure_kernel whiteNoise_weighted_law_ne_dirac

#print axioms ell2Cov_unitSeq
#print axioms whiteNoise_coords_map_eq_infinitePi
#print axioms whiteNoise_coords_iIndepFun
#print axioms whiteNoise_coords_ae_not_memℓp
#print axioms whiteNoise_scaled_ae_memℓp_iff
#print axioms whiteNoise_scaled_law
#print axioms whiteNoise_weighted_law
#print axioms whiteNoise_weighted_meanEnergy
#print axioms dirac_zero_coords_ne_infinitePi
#print axioms whiteNoise_weighted_law_ne_dirac

end PhysProof.RapidDecreaseWhiteNoise
