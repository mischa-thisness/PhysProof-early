/-
Copyright (c) 2026 Mischa. Apache 2.0.
Authors: Mischa / PhysProof contributors (Claude Code worker, session 1062).
-/

import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.Measure.GaussianCylindrical
import PhysProof.Analysis.Measure.RapidDecreaseWhiteNoise
import PhysProof.Util.AssertPureKernel

/-!
# Moments of a Minlos Gaussian on the weak dual and the Wiener isometry

Charter Layer 3 (`docs/YANG-MILLS-CONSTRUCTION.md` §1). `GaussianCylindrical.lean`
builds, for a symmetric positive semidefinite bilinear form `B` on a real vector
space `E`, the Gaussian cylindrical measure `gaussian B hsymm hpos`, and Minlos's
theorem (`minlos_gaussian`) produces a probability measure `ν` on `WeakDual ℝ E`
(cylinder σ-algebra) that extends it (`Extends ν (gaussian B hsymm hpos)`). This
module reads the moments of the smeared values `ω ↦ ω f` under such a `ν` and
assembles them into the Wiener map `f ↦ [ω ↦ ω f]` from `E` into `L²(ν)`.

Every statement about `ν` below is a statement about one finite marginal: `Extends`
says that `ν` pushed forward by `ω ↦ (ω (f i))ᵢ` IS the marginal of the cylindrical
measure on the family `f`, and integrals transport along that push-forward
(`integral_map`, `memLp_map_measure_iff`).

## Main results

Generic, for any cylindrical measure `μ` and any measure `ν` on the weak dual with
`Extends ν μ`:

* `Extends.isProbabilityMeasure`: `ν` is a probability measure (its push-forward to
  the one-point space `Fin 0 → ℝ` is the probability marginal of the empty family);
* `Extends.map_eval`: the law of `ω ↦ ω f` is the one-point marginal at `f`, read
  through the coordinate `v ↦ v 0`;
* `Extends.integral_eval`, `Extends.memLp_eval_iff`: first moment and `Lᵖ`
  membership of `ω ↦ ω f` are those of the one-point marginal;
* `Extends.integral_eval_mul_eval`: `∫ ω f · ω g dν = μ.twoPoint f g`. No
  integrability hypothesis: both sides are Bochner integrals related by
  `integral_map`, so they agree even where they are `0` by convention.

For `μ = gaussian B hsymm hpos`:

* `map_eval_of_extends_gaussian`: `ν.map (ω ↦ ω f) = gaussianReal 0 (B f f).toNNReal`
  (one-point law);
* `memLp_eval_of_extends_gaussian`: `ω ↦ ω f` is in `Lᵖ(ν)` for every `p ≠ ∞`;
* `integral_eval_of_extends_gaussian`: `∫ ω f dν = 0` (centring);
* `integral_eval_mul_eval_of_extends_gaussian`, `integral_eval_sq_of_extends_gaussian`:
  `∫ ω f · ω g dν = B f g`, `∫ (ω f)² dν = B f f`;
* `evalToLp`: for any `ν` in which every `ω ↦ ω f` is square integrable, the linear
  map `E →ₗ[ℝ] Lp ℝ 2 ν`, `f ↦ [ω ↦ ω f]`, with `inner_evalToLp`:
  `⟪evalToLp f, evalToLp g⟫ = ∫ ω f · ω g dν`;
* `wienerMap B hsymm hpos hν : E →ₗ[ℝ] Lp ℝ 2 ν`, with `wienerMap_ae_eq`
  (it is `ω ↦ ω f` almost everywhere), `inner_wienerMap` (`⟪W f, W g⟫ = B f g`),
  `norm_wienerMap_sq` (`‖W f‖² = B f f`), `norm_wienerMap`, `norm_wienerMap_sub_sq`;
* `continuous_wienerMap_iff`: for a topological additive group `E`, the Wiener map is
  continuous iff `f ↦ B f f` is, which is exactly Minlos's continuity hypothesis
  (`continuous_gaussian_charFn_iff`).

Instances:

* white noise on `s'` (`E = RapidDecrease`, `B = ell2Cov`, `whiteNoise_exists`):
  `norm_wienerMap_whiteNoise` (`‖W f‖ = ‖f‖_ℓ²`, via `weightLp 0`),
  `norm_wienerMap_whiteNoise_sq_eq_tsum` (`‖W f‖² = ∑ₙ fₙ²`),
  `dist_wienerMap_whiteNoise`, `injective_wienerMap_whiteNoise`,
  `continuous_wienerMap_whiteNoise`, `orthonormal_wienerMap_unitSeq` (the
  coordinates `ω(δₙ)` are orthonormal in `L²(ν)`), `map_eval_unitSeq_whiteNoise`
  (each `ω(δₙ)` is standard normal), `not_finiteDimensional_L2_whiteNoise`, and the
  packaged `whiteNoise_wienerIsometry`: there is a probability measure `ν` on `s'`
  and a continuous linear `W : s →L[ℝ] L²(ν)` with `W f = (ω ↦ ω f)` a.e. that is
  an isometry from `(s, ℓ²-norm)` and sends the unit sequences to an orthonormal
  family;
* the real line (`E = ℝ`, `B x y = c x y`): `norm_wienerMap_real`
  (`‖W x‖ = √c |x|`) and `exists_wienerMap_real`.

## Controls

* `not_memLp_eval_top_of_extends_gaussian` (sharpness of "every finite `p`"): if
  `B f f ≠ 0` then `ω ↦ ω f` is NOT in `L^∞(ν)`. Its finite-dimensional core is
  `GaussianCylindricalMoments.not_memLp_id_top_gaussianReal`.
* `integral_eval_mul_eval_dirac_ne` (the `Extends` hypothesis does work): under the
  Dirac mass at the zero functional on `WeakDual ℝ ℝ`, `∫ ω 1 · ω 1 = 0 ≠ 1`, so the
  second-moment identity fails for a measure that does not extend `gaussian B`.
* `norm_wienerMap_real_four` (square-root, not variance): at variance `c = 4`,
  `‖W 1‖ = 2`, and `2 ≠ 4`, so the naive variant `‖W f‖ = B f f` is false.
* `norm_wienerMap_unitSeq_ne_rapidSeminorm_one` (which norm): for white noise
  `‖W δ₁‖ = 1 ≠ 2 = p₁(δ₁)`, so `W` is an isometry for the `ℓ²` norm `p₀` and not for
  the stronger seminorm `p₁` of `s`.
* `not_finiteDimensional_L2_whiteNoise` (non-degeneracy): for white noise `L²(ν)` is
  infinite-dimensional, so the white-noise statements are not satisfied by a
  degenerate model such as `ν = δ₀`, `W = 0`.

## Scope and what is not proved

* Gaussianity of `ν` in Mathlib's `IsGaussian` sense is not stated: `WeakDual ℝ E`
  is not a normed space. Only the finite-dimensional marginals are Gaussian.
* The Wiener map is defined on `E` only. Its extension to the completion of `E`
  for the seminorm `√(B f f)`, the identification of the closure of its range (the
  first Wiener chaos), and the surjectivity question are not addressed.
* For white noise only orthonormality of the coordinates `ω(δₙ)` in `L²(ν)` and the
  law of each single coordinate are proved. Their joint independence is not
  proved here.
* Nothing here concerns Schwartz space or a free field: `𝒮(ℝ) ≅ s` (Hermite) is not
  in the tree, so `whiteNoise_wienerIsometry` is the discrete white noise on `s'`,
  not continuum white noise on `𝒮'(ℝ)`.
* The σ-algebra on `WeakDual ℝ E` is the cylinder σ-algebra of
  `CylindricalBasic.lean`, not a Borel σ-algebra.
-/

noncomputable section

open MeasureTheory ProbabilityTheory Filter Topology
open scoped ENNReal NNReal InnerProductSpace

namespace PhysProof

/-! ### A finite-dimensional fact: a nondegenerate real Gaussian is unbounded -/

namespace GaussianCylindricalMoments

/-- **A nondegenerate real Gaussian has no `L^∞` moment.** If `v ≠ 0`, the identity is
not essentially bounded under `gaussianReal 0 v`: Lebesgue measure is absolutely
continuous with respect to it (`gaussianReal_absolutelyContinuous'`), and every
half-line `(M, ∞)` has infinite Lebesgue measure. -/
theorem not_memLp_id_top_gaussianReal {v : ℝ≥0} (hv : v ≠ 0) :
    ¬ MemLp id ∞ (gaussianReal 0 v) := by
  intro h
  have hM : eLpNormEssSup id (gaussianReal 0 v) ≠ ∞ := by
    have := h.eLpNorm_ne_top
    rwa [eLpNorm_exponent_top aestronglyMeasurable_id] at this
  set M := eLpNormEssSup id (gaussianReal 0 v) with hMdef
  have hae : ∀ᵐ x ∂(volume : Measure ℝ), ‖x‖ₑ ≤ M :=
    (gaussianReal_absolutelyContinuous' 0 hv).ae_le ae_le_eLpNormEssSup
  have hnull : volume (Set.Ioi M.toReal) = 0 := by
    refine measure_mono_null (fun x (hx : M.toReal < x) => ?_) (ae_iff.1 hae)
    show ¬ ‖x‖ₑ ≤ M
    rw [not_le, Real.enorm_eq_ofReal_abs, ← ENNReal.ofReal_toReal hM]
    exact (ENNReal.ofReal_lt_ofReal_iff (lt_of_le_of_lt ENNReal.toReal_nonneg hx |>.trans_le
      (le_abs_self x))).2 (hx.trans_le (le_abs_self x))
  rw [Real.volume_Ioi] at hnull
  exact ENNReal.top_ne_zero hnull

end GaussianCylindricalMoments

open GaussianCylindricalMoments

namespace CylindricalMeasure

/-! ### Generic transport along an extension -/

section Generic

variable {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]

/-- **An extension is a probability measure.** The marginal of the empty family is a
probability measure on the one-point space `Fin 0 → ℝ`, and it is the push-forward
of `ν`, so `ν univ = 1`. -/
theorem Extends.isProbabilityMeasure {ν : Measure (WeakDual ℝ E)} {μ : CylindricalMeasure E}
    (h : Extends ν μ) : IsProbabilityMeasure ν := by
  have h0 := h 0 (fun i => Fin.elim0 i)
  constructor
  have h1 : (ν.map (WeakDual.evalAt (fun i : Fin 0 => (Fin.elim0 i : E)))) Set.univ = 1 := by
    rw [h0]; exact measure_univ
  rwa [Measure.map_apply (WeakDual.measurable_evalAt _) MeasurableSet.univ,
    Set.preimage_univ] at h1

/-- **One-point law under an extension.** The law of the smeared value `ω ↦ ω f`
is the one-point marginal of `μ` at `f`, read through the coordinate `v ↦ v 0`. -/
theorem Extends.map_eval {ν : Measure (WeakDual ℝ E)} {μ : CylindricalMeasure E}
    (h : Extends ν μ) (f : E) :
    ν.map (fun ω : WeakDual ℝ E => ω f) =
      (μ.marginal 1 (fun _ => f)).map (fun v : Fin 1 → ℝ => v 0) := by
  rw [← h 1 (fun _ => f), Measure.map_map (measurable_pi_apply 0)
    (WeakDual.measurable_evalAt _)]
  rfl

/-- **First moment under an extension**: `∫ ω f dν = ∫ v₀ d(marginal at f)`. Both are
Bochner integrals related by `integral_map`; no integrability hypothesis. -/
theorem Extends.integral_eval {ν : Measure (WeakDual ℝ E)} {μ : CylindricalMeasure E}
    (h : Extends ν μ) (f : E) :
    ∫ ω, ω f ∂ν = ∫ v, v 0 ∂(μ.marginal 1 (fun _ => f)) := by
  rw [← h 1 (fun _ => f), integral_map (WeakDual.measurable_evalAt _).aemeasurable
    (continuous_apply 0).aestronglyMeasurable]
  rfl

/-- **Second moment under an extension is the two-point function**:
`∫ ω f · ω g dν = μ.twoPoint f g`, for every cylindrical measure `μ` that `ν` extends.
Both sides are Bochner integrals related by `integral_map` along `ω ↦ (ω f, ω g)`; no
integrability hypothesis is needed (if the product is not integrable both read `0`). -/
theorem Extends.integral_eval_mul_eval {ν : Measure (WeakDual ℝ E)} {μ : CylindricalMeasure E}
    (h : Extends ν μ) (f g : E) :
    ∫ ω, ω f * ω g ∂ν = μ.twoPoint f g := by
  unfold twoPoint
  rw [← h 2 ![f, g], integral_map (f := fun v : Fin 2 → ℝ => v 0 * v 1)
    (WeakDual.measurable_evalAt _).aemeasurable (by fun_prop)]
  rfl

/-- **`Lᵖ` membership under an extension**: `ω ↦ ω f` is in `Lᵖ(ν)` iff the
coordinate is in `Lᵖ` of the one-point law `(marginal at f).map (v ↦ v 0)`. -/
theorem Extends.memLp_eval_iff {ν : Measure (WeakDual ℝ E)} {μ : CylindricalMeasure E}
    (h : Extends ν μ) (f : E) (p : ℝ≥0∞) :
    MemLp (fun ω : WeakDual ℝ E => ω f) p ν ↔
      MemLp id p ((μ.marginal 1 (fun _ => f)).map (fun v : Fin 1 → ℝ => v 0)) := by
  rw [← h.map_eval f, memLp_map_measure_iff aestronglyMeasurable_id
    (WeakDual.measurable_eval f).aemeasurable]
  rfl

end Generic

/-! ### Moments of a Gaussian extension -/

section Gaussian

variable {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]
variable (B : LinearMap.BilinForm ℝ E) (hsymm : ∀ f g, B f g = B g f) (hpos : ∀ f, 0 ≤ B f f)

/-- **One-point law of a Minlos Gaussian.** If `ν` extends `gaussian B`, the smeared
value `ω ↦ ω f` has law `gaussianReal 0 (B f f)`: a centred normal variable with
variance `B f f`. -/
theorem map_eval_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f : E) :
    ν.map (fun ω : WeakDual ℝ E => ω f) = gaussianReal 0 (B f f).toNNReal := by
  rw [hν.map_eval, gaussian_marginal_one, Measure.map_map (measurable_pi_apply 0)
    (by fun_prop)]
  rw [show ((fun v : Fin 1 → ℝ => v 0) ∘ fun x (_ : Fin 1) => x) = id from rfl, Measure.map_id]

/-- **Every finite moment exists.** If `ν` extends `gaussian B`, then `ω ↦ ω f` is in
`Lᵖ(ν)` for every `p ≠ ∞` (Mathlib's `memLp_id_gaussianReal'` transported along the
one-point law). `p = ∞` is excluded for a reason:
`not_memLp_eval_top_of_extends_gaussian`. -/
theorem memLp_eval_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f : E) {p : ℝ≥0∞} (hp : p ≠ ∞) :
    MemLp (fun ω : WeakDual ℝ E => ω f) p ν := by
  have h := memLp_id_gaussianReal' (μ := 0) (v := (B f f).toNNReal) p hp
  rw [← map_eval_of_extends_gaussian B hsymm hpos hν f] at h
  exact (memLp_map_measure_iff aestronglyMeasurable_id
    (WeakDual.measurable_eval f).aemeasurable).1 h

/-- **Centring.** If `ν` extends `gaussian B`, then `∫ ω f dν = 0` for every `f`. -/
theorem integral_eval_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f : E) : ∫ ω, ω f ∂ν = 0 := by
  have h := integral_map (μ := ν) (WeakDual.measurable_eval f).aemeasurable
    (f := fun x : ℝ => x) aestronglyMeasurable_id
  rw [map_eval_of_extends_gaussian B hsymm hpos hν f, integral_id_gaussianReal] at h
  exact h.symm

/-- **`B` is the covariance of a Minlos Gaussian.** If `ν` extends `gaussian B`, then
`∫ ω f · ω g dν = B f g`: the generic `Extends.integral_eval_mul_eval` composed with
`gaussian_twoPoint`. -/
theorem integral_eval_mul_eval_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f g : E) :
    ∫ ω, ω f * ω g ∂ν = B f g := by
  rw [hν.integral_eval_mul_eval, gaussian_twoPoint]

/-- **Variance.** If `ν` extends `gaussian B`, then `∫ (ω f)² dν = B f f`. -/
theorem integral_eval_sq_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f : E) :
    ∫ ω, (ω f) ^ 2 ∂ν = B f f := by
  simp_rw [sq]
  exact integral_eval_mul_eval_of_extends_gaussian B hsymm hpos hν f f

/-- **Sharpness of "every finite `p`".** If `ν` extends `gaussian B` and `B f f ≠ 0`,
then `ω ↦ ω f` is NOT essentially bounded: it is not in `L^∞(ν)`. -/
theorem not_memLp_eval_top_of_extends_gaussian {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) {f : E} (hf : B f f ≠ 0) :
    ¬ MemLp (fun ω : WeakDual ℝ E => ω f) ∞ ν := by
  intro h
  have h' : MemLp id ∞ (ν.map fun ω : WeakDual ℝ E => ω f) :=
    (memLp_map_measure_iff aestronglyMeasurable_id (WeakDual.measurable_eval f).aemeasurable).2 h
  rw [map_eval_of_extends_gaussian B hsymm hpos hν f] at h'
  refine not_memLp_id_top_gaussianReal ?_ h'
  rw [Ne, Real.toNNReal_eq_zero, not_le]
  exact lt_of_le_of_ne (hpos f) (Ne.symm hf)

end Gaussian

/-! ### The Wiener map into `L²(ν)` -/

section Wiener

variable {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]

/-- **Evaluation into `L²`.** For a measure `ν` on the weak dual in which every
smeared value `ω ↦ ω f` is square integrable (`hL2`), the linear map
`f ↦ [ω ↦ ω f] : E →ₗ[ℝ] Lp ℝ 2 ν`. Linearity is that of each `ω`, up to the
`Lp` quotient. -/
def evalToLp (ν : Measure (WeakDual ℝ E))
    (hL2 : ∀ f : E, MemLp (fun ω : WeakDual ℝ E => ω f) 2 ν) : E →ₗ[ℝ] Lp ℝ 2 ν where
  toFun f := (hL2 f).toLp (fun ω => ω f)
  map_add' f g := by
    rw [← MemLp.toLp_add]
    exact MemLp.toLp_congr _ _ (ae_of_all _ fun ω => by simp)
  map_smul' c f := by
    rw [← MemLp.toLp_const_smul]
    exact MemLp.toLp_congr _ _ (ae_of_all _ fun ω => by simp)

/-- `evalToLp ν hL2 f` is the function `ω ↦ ω f`, almost everywhere. -/
theorem evalToLp_ae_eq (ν : Measure (WeakDual ℝ E))
    (hL2 : ∀ f : E, MemLp (fun ω : WeakDual ℝ E => ω f) 2 ν) (f : E) :
    evalToLp ν hL2 f =ᵐ[ν] fun ω => ω f :=
  (hL2 f).coeFn_toLp

/-- The `L²` inner product of two smeared values is their mixed second moment:
`⟪evalToLp f, evalToLp g⟫ = ∫ ω f · ω g dν`. -/
theorem inner_evalToLp (ν : Measure (WeakDual ℝ E))
    (hL2 : ∀ f : E, MemLp (fun ω : WeakDual ℝ E => ω f) 2 ν) (f g : E) :
    ⟪evalToLp ν hL2 f, evalToLp ν hL2 g⟫_ℝ = ∫ ω, ω f * ω g ∂ν := by
  rw [L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [evalToLp_ae_eq ν hL2 f, evalToLp_ae_eq ν hL2 g] with ω hf hg
  rw [Real.inner_apply, hf, hg]

variable (B : LinearMap.BilinForm ℝ E) (hsymm : ∀ f g, B f g = B g f) (hpos : ∀ f, 0 ≤ B f f)

/-- **The Wiener map** of a Minlos Gaussian: if `ν` extends `gaussian B`, the linear
map `f ↦ [ω ↦ ω f] : E →ₗ[ℝ] Lp ℝ 2 ν`. Square integrability of each smeared value
is `memLp_eval_of_extends_gaussian` at `p = 2`. -/
def wienerMap {ν : Measure (WeakDual ℝ E)} (hν : Extends ν (gaussian B hsymm hpos)) :
    E →ₗ[ℝ] Lp ℝ 2 ν :=
  evalToLp ν fun f => memLp_eval_of_extends_gaussian B hsymm hpos hν f (by norm_num)

/-- The Wiener map sends `f` to the smeared value `ω ↦ ω f`, almost everywhere. -/
theorem wienerMap_ae_eq {ν : Measure (WeakDual ℝ E)} (hν : Extends ν (gaussian B hsymm hpos))
    (f : E) : wienerMap B hsymm hpos hν f =ᵐ[ν] fun ω => ω f :=
  evalToLp_ae_eq ν _ f

/-- **Wiener isometry, inner-product form**: `⟪W f, W g⟫_{L²(ν)} = B f g`. -/
theorem inner_wienerMap {ν : Measure (WeakDual ℝ E)} (hν : Extends ν (gaussian B hsymm hpos))
    (f g : E) : ⟪wienerMap B hsymm hpos hν f, wienerMap B hsymm hpos hν g⟫_ℝ = B f g := by
  rw [wienerMap, inner_evalToLp, integral_eval_mul_eval_of_extends_gaussian B hsymm hpos hν]

/-- **Wiener isometry, norm form**: `‖W f‖²_{L²(ν)} = B f f`. -/
theorem norm_wienerMap_sq {ν : Measure (WeakDual ℝ E)} (hν : Extends ν (gaussian B hsymm hpos))
    (f : E) : ‖wienerMap B hsymm hpos hν f‖ ^ 2 = B f f := by
  rw [← real_inner_self_eq_norm_sq, inner_wienerMap]

/-- `‖W f‖_{L²(ν)} = √(B f f)`. -/
theorem norm_wienerMap {ν : Measure (WeakDual ℝ E)} (hν : Extends ν (gaussian B hsymm hpos))
    (f : E) : ‖wienerMap B hsymm hpos hν f‖ = Real.sqrt (B f f) := by
  rw [← norm_wienerMap_sq B hsymm hpos hν f, Real.sqrt_sq (norm_nonneg _)]

/-- Distances: `‖W f - W g‖² = B (f - g) (f - g)`. -/
theorem norm_wienerMap_sub_sq {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) (f g : E) :
    ‖wienerMap B hsymm hpos hν f - wienerMap B hsymm hpos hν g‖ ^ 2 = B (f - g) (f - g) := by
  rw [← map_sub, norm_wienerMap_sq]

/-- **Continuity of the Wiener map is Minlos's continuity hypothesis.** For a
topological additive group `E`, the Wiener map is continuous iff the quadratic form
`f ↦ B f f` is (forward: `B f f = ‖W f‖²`; backward: `‖W f‖ = √(B f f) → 0` at `0`,
and a continuous-at-zero additive map is continuous). -/
theorem continuous_wienerMap_iff [IsTopologicalAddGroup E] {ν : Measure (WeakDual ℝ E)}
    (hν : Extends ν (gaussian B hsymm hpos)) :
    Continuous (wienerMap B hsymm hpos hν) ↔ Continuous fun f => B f f := by
  constructor
  · intro hW
    have : (fun f => B f f) = fun f => ‖wienerMap B hsymm hpos hν f‖ ^ 2 :=
      funext fun f => (norm_wienerMap_sq B hsymm hpos hν f).symm
    rw [this]
    exact (continuous_norm.comp hW).pow 2
  · intro hQ
    refine continuous_of_continuousAt_zero (wienerMap B hsymm hpos hν) ?_
    rw [ContinuousAt, map_zero, tendsto_zero_iff_norm_tendsto_zero]
    have h0 : Real.sqrt (B 0 0) = 0 := by simp
    have h := (hQ.sqrt).tendsto 0
    rw [h0] at h
    refine h.congr fun f => ?_
    rw [norm_wienerMap]

end Wiener

/-! ### Controls on the real line -/

section RealLine

/-- **Wiener map on `ℝ` with variance `c`**: `‖W x‖ = √c · |x|`. -/
theorem norm_wienerMap_real {c : ℝ} (hc : 0 ≤ c) {ν : Measure (WeakDual ℝ ℝ)}
    (hν : Extends ν (gaussian (scaledMul c) (scaledMul_symm c) (scaledMul_nonneg hc))) (x : ℝ) :
    ‖wienerMap _ _ _ hν x‖ = Real.sqrt c * |x| := by
  rw [norm_wienerMap, scaledMul_apply, Real.sqrt_mul hc, Real.sqrt_mul_self_eq_abs]

/-- **Instantiation on `ℝ`.** For every variance `c > 0` the Minlos Gaussian on
`WeakDual ℝ ℝ` exists (`minlos_gaussian_real`) and its Wiener map has
`‖W x‖ = √c · |x|`. -/
theorem exists_wienerMap_real {c : ℝ} (hc : 0 < c) :
    ∃ ν : Measure (WeakDual ℝ ℝ), IsProbabilityMeasure ν ∧
      ∃ hν : Extends ν (gaussian (scaledMul c) (scaledMul_symm c) (scaledMul_nonneg hc.le)),
        ∀ x : ℝ, ‖wienerMap _ _ _ hν x‖ = Real.sqrt c * |x| := by
  obtain ⟨ν, hprob, hν, -, -⟩ := minlos_gaussian_real hc
  exact ⟨ν, hprob, hν, norm_wienerMap_real hc.le hν⟩

/-- **Control: square root, not variance.** At variance `c = 4`, `‖W 1‖ = 2`, which is
not `4 = B 1 1`; the naive variant `‖W f‖ = B f f` of `norm_wienerMap_sq` is false. -/
theorem norm_wienerMap_real_four {ν : Measure (WeakDual ℝ ℝ)}
    (hν : Extends ν (gaussian (scaledMul 4) (scaledMul_symm 4)
      (scaledMul_nonneg (by norm_num)))) :
    ‖wienerMap _ _ _ hν 1‖ = 2 ∧ ‖wienerMap _ _ _ hν 1‖ ≠ scaledMul 4 1 1 := by
  have h2 : ‖wienerMap _ _ _ hν 1‖ = 2 := by
    rw [norm_wienerMap_real (by norm_num) hν, abs_one, mul_one,
      show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  refine ⟨h2, ?_⟩
  rw [h2, scaledMul_apply]
  norm_num

/-- **Control: the `Extends` hypothesis does work.** Under the Dirac mass at the zero
functional on `WeakDual ℝ ℝ`, `∫ ω 1 · ω 1 = 0`, which is not `scaledMul 1 1 1 = 1`.
So the second-moment identity `integral_eval_mul_eval_of_extends_gaussian` fails for
a probability measure that does not extend `gaussian B`. -/
theorem integral_eval_mul_eval_dirac_ne :
    ∫ ω, ω 1 * ω 1 ∂(Measure.dirac (0 : WeakDual ℝ ℝ)) ≠ scaledMul 1 1 1 := by
  have hf : StronglyMeasurable (fun ω : WeakDual ℝ ℝ => ω 1 * ω 1) :=
    ((WeakDual.measurable_eval (1 : ℝ)).mul (WeakDual.measurable_eval (1 : ℝ))).stronglyMeasurable
  rw [integral_dirac' _ _ hf, scaledMul_apply]
  change (0 : ℝ) * 0 ≠ 1 * (1 * 1)
  norm_num

end RealLine

/-! ### White noise on `s'`: an isometry from `(s, ℓ²)` into `L²(ν)` -/

section WhiteNoise

open RapidDecrease

/-- The unit sequences are `ell2Cov`-orthonormal: `ell2Cov δₙ δₘ = δₙₘ`. -/
theorem ell2Cov_unitSeq (n m : ℕ) :
    ell2Cov (unitSeq n) (unitSeq m) = if n = m then 1 else 0 := by
  rw [ell2Cov_apply, weightLp_unitSeq, weightLp_unitSeq]
  simp only [rapidWeight, pow_zero, one_smul]
  exact inner_single_single n m

variable {ν : Measure (WeakDual ℝ RapidDecrease)}
  (hν : Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg))
include hν

/-- **White-noise Wiener isometry**: `‖W f‖_{L²(ν)} = ‖f‖_{ℓ²}` (the `ℓ²` norm of the
sequence of `f`, written `‖weightLp 0 f‖`). -/
theorem norm_wienerMap_whiteNoise (f : RapidDecrease) :
    ‖wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν f‖ = ‖weightLp 0 f‖ := by
  rw [norm_wienerMap, ell2Cov_self, rapidSeminorm_apply, Real.sqrt_sq (norm_nonneg _)]

/-- In coordinates: `‖W f‖² = ∑ₙ fₙ²`. -/
theorem norm_wienerMap_whiteNoise_sq_eq_tsum (f : RapidDecrease) :
    ‖wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν f‖ ^ 2 = ∑' n, f.seq n ^ 2 := by
  rw [norm_wienerMap_sq, ell2Cov_eq_tsum]
  simp only [sq]

/-- Distance form of the white-noise isometry. -/
theorem dist_wienerMap_whiteNoise (f g : RapidDecrease) :
    ‖wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν f -
        wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν g‖ = ‖weightLp 0 f - weightLp 0 g‖ := by
  rw [← map_sub, ← map_sub, norm_wienerMap_whiteNoise hν]

/-- The white-noise Wiener map vanishes only at `0` (the `ℓ²` norm is a norm on `s`). -/
theorem wienerMap_whiteNoise_eq_zero_iff (f : RapidDecrease) :
    wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν f = 0 ↔ f = 0 := by
  rw [← norm_eq_zero, norm_wienerMap_whiteNoise hν, ← rapidSeminorm_apply,
    rapidSeminorm_zero_eq_zero_iff]

/-- The white-noise Wiener map is injective. -/
theorem injective_wienerMap_whiteNoise :
    Function.Injective (wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν) :=
  (injective_iff_map_eq_zero _).2 fun f hf => (wienerMap_whiteNoise_eq_zero_iff hν f).1 hf

/-- The white-noise Wiener map is continuous for the topology of `s`
(`continuous_wienerMap_iff` with `continuous_ell2Cov_self`). -/
theorem continuous_wienerMap_whiteNoise :
    Continuous (wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν) :=
  (continuous_wienerMap_iff _ _ _ hν).2 continuous_ell2Cov_self

/-- **The coordinates of white noise are orthonormal in `L²(ν)`**: the smeared values
`ω(δₙ)` satisfy `⟪W δₙ, W δₘ⟫ = δₙₘ`. (Orthonormality only: joint independence is
not proved here.) -/
theorem orthonormal_wienerMap_unitSeq :
    Orthonormal ℝ (fun n => wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν (unitSeq n)) := by
  classical
  rw [orthonormal_iff_ite]
  intro i j
  rw [inner_wienerMap, ell2Cov_unitSeq]

/-- **Each white-noise coordinate is standard normal**: `ω(δₙ) ~ N(0, 1)`. -/
theorem map_eval_unitSeq_whiteNoise (n : ℕ) :
    ν.map (fun ω : WeakDual ℝ RapidDecrease => ω (unitSeq n)) = gaussianReal 0 1 := by
  rw [map_eval_of_extends_gaussian _ _ _ hν, ell2Cov_unitSeq]
  simp

/-- **Non-degeneracy control**: `L²(ν)` of white noise is infinite-dimensional (it
contains the infinite orthonormal family `W δₙ`). So the white-noise statements are
not met by a degenerate model such as `ν = δ₀`, `W = 0`. -/
theorem not_finiteDimensional_L2_whiteNoise : ¬ FiniteDimensional ℝ (Lp ℝ 2 ν) := fun _ =>
  Module.Finite.not_linearIndependent_of_infinite _
    (orthonormal_wienerMap_unitSeq hν).linearIndependent

/-- **Control: the isometry is for the `ℓ²` norm `p₀`, not for `p₁`.** At `δ₁`,
`‖W δ₁‖ = 1` while `p₁(δ₁) = 2`, so `‖W f‖ = rapidSeminorm 1 f` is false: the `L²(ν)`
norm sees only the weakest of the seminorms that define the topology of `s`. -/
theorem norm_wienerMap_unitSeq_ne_rapidSeminorm_one :
    ‖wienerMap ell2Cov ell2Cov_symm ell2Cov_nonneg hν (unitSeq 1)‖ ≠
      rapidSeminorm 1 (unitSeq 1) := by
  rw [(orthonormal_wienerMap_unitSeq hν).1 1, rapidSeminorm_unitSeq]
  simp only [rapidWeight]
  norm_num

omit hν in
/-- **Discrete white noise realises `(s, ℓ²)` isometrically in `L²`.** There is a
probability measure `ν` on `WeakDual ℝ RapidDecrease` extending the Gaussian
cylindrical measure of covariance `ell2Cov` (`whiteNoise_exists`) and a continuous
linear map `W : s →L[ℝ] L²(ν)` that (i) sends each `f` to the smeared value
`ω ↦ ω f` almost everywhere, (ii) is an isometry from the `ℓ²` norm,
`‖W f - W g‖ = ‖f - g‖_{ℓ²}`, and (iii) sends the unit sequences to an orthonormal
family. -/
theorem whiteNoise_wienerIsometry :
    ∃ ν : Measure (WeakDual ℝ RapidDecrease), IsProbabilityMeasure ν ∧
      Extends ν (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg) ∧
      ∃ W : RapidDecrease →L[ℝ] Lp ℝ 2 ν,
        (∀ f, W f =ᵐ[ν] fun ω => ω f) ∧
        (∀ f g, ‖W f - W g‖ = ‖weightLp 0 f - weightLp 0 g‖) ∧
        Orthonormal ℝ (fun n => W (unitSeq n)) := by
  obtain ⟨ν, hprob, hν, -⟩ := RapidDecreaseWhiteNoise.whiteNoise_exists
  exact ⟨ν, hprob, hν, ⟨wienerMap _ _ _ hν, continuous_wienerMap_whiteNoise hν⟩,
    wienerMap_ae_eq _ _ _ hν, dist_wienerMap_whiteNoise hν, orthonormal_wienerMap_unitSeq hν⟩

end WhiteNoise

end CylindricalMeasure

/-! ### Checks, examples and guards -/

#check @CylindricalMeasure.Extends.integral_eval_mul_eval
#check @CylindricalMeasure.map_eval_of_extends_gaussian
#check @CylindricalMeasure.wienerMap
#check @CylindricalMeasure.inner_wienerMap
#check @CylindricalMeasure.whiteNoise_wienerIsometry

/-- Instance: under the white noise, `ω(δ₃)` and `ω(δ₅)` are orthogonal in `L²(ν)`, and
`‖W δ₃‖ = 1`. -/
example {ν : MeasureTheory.Measure (WeakDual ℝ RapidDecrease)}
    (hν : CylindricalMeasure.Extends ν
      (CylindricalMeasure.gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ⟪CylindricalMeasure.wienerMap _ _ _ hν (RapidDecrease.unitSeq 3),
        CylindricalMeasure.wienerMap _ _ _ hν (RapidDecrease.unitSeq 5)⟫_ℝ = 0 ∧
      ‖CylindricalMeasure.wienerMap _ _ _ hν (RapidDecrease.unitSeq 3)‖ = 1 := by
  refine ⟨?_, (CylindricalMeasure.orthonormal_wienerMap_unitSeq hν).1 3⟩
  rw [CylindricalMeasure.inner_wienerMap, CylindricalMeasure.ell2Cov_unitSeq]
  norm_num

/-- Instance: on `ℝ` with variance `2`, `∫ ω 1 · ω 3 dν = 6` for the Minlos Gaussian. -/
example {ν : MeasureTheory.Measure (WeakDual ℝ ℝ)}
    (hν : CylindricalMeasure.Extends ν (CylindricalMeasure.gaussian
      (CylindricalMeasure.scaledMul 2) (CylindricalMeasure.scaledMul_symm 2)
      (CylindricalMeasure.scaledMul_nonneg (by norm_num)))) :
    ∫ ω, ω 1 * ω 3 ∂ν = 6 := by
  rw [CylindricalMeasure.integral_eval_mul_eval_of_extends_gaussian _ _ _ hν,
    CylindricalMeasure.scaledMul_apply]
  norm_num

/-- Instance of the sharpness control: under white noise, `ω(δ₀)` is not in `L^∞(ν)`. -/
example {ν : MeasureTheory.Measure (WeakDual ℝ RapidDecrease)}
    (hν : CylindricalMeasure.Extends ν
      (CylindricalMeasure.gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ¬ MeasureTheory.MemLp (fun ω : WeakDual ℝ RapidDecrease => ω (RapidDecrease.unitSeq 0)) ⊤ ν :=
  CylindricalMeasure.not_memLp_eval_top_of_extends_gaussian _ _ _ hν
    (by rw [CylindricalMeasure.ell2Cov_unitSeq]; norm_num)

assert_no_sorry CylindricalMeasure.Extends.integral_eval_mul_eval
assert_no_sorry CylindricalMeasure.wienerMap
assert_no_sorry CylindricalMeasure.whiteNoise_wienerIsometry

assert_pure_kernel GaussianCylindricalMoments.not_memLp_id_top_gaussianReal
assert_pure_kernel CylindricalMeasure.Extends.isProbabilityMeasure
assert_pure_kernel CylindricalMeasure.Extends.map_eval
assert_pure_kernel CylindricalMeasure.Extends.integral_eval
assert_pure_kernel CylindricalMeasure.Extends.integral_eval_mul_eval
assert_pure_kernel CylindricalMeasure.Extends.memLp_eval_iff
assert_pure_kernel CylindricalMeasure.map_eval_of_extends_gaussian
assert_pure_kernel CylindricalMeasure.memLp_eval_of_extends_gaussian
assert_pure_kernel CylindricalMeasure.integral_eval_of_extends_gaussian
assert_pure_kernel CylindricalMeasure.integral_eval_mul_eval_of_extends_gaussian
assert_pure_kernel CylindricalMeasure.integral_eval_sq_of_extends_gaussian
assert_pure_kernel CylindricalMeasure.not_memLp_eval_top_of_extends_gaussian
assert_pure_kernel CylindricalMeasure.evalToLp
assert_pure_kernel CylindricalMeasure.evalToLp_ae_eq
assert_pure_kernel CylindricalMeasure.inner_evalToLp
assert_pure_kernel CylindricalMeasure.wienerMap
assert_pure_kernel CylindricalMeasure.wienerMap_ae_eq
assert_pure_kernel CylindricalMeasure.inner_wienerMap
assert_pure_kernel CylindricalMeasure.norm_wienerMap_sq
assert_pure_kernel CylindricalMeasure.norm_wienerMap
assert_pure_kernel CylindricalMeasure.norm_wienerMap_sub_sq
assert_pure_kernel CylindricalMeasure.continuous_wienerMap_iff
assert_pure_kernel CylindricalMeasure.norm_wienerMap_real
assert_pure_kernel CylindricalMeasure.exists_wienerMap_real
assert_pure_kernel CylindricalMeasure.norm_wienerMap_real_four
assert_pure_kernel CylindricalMeasure.integral_eval_mul_eval_dirac_ne
assert_pure_kernel CylindricalMeasure.ell2Cov_unitSeq
assert_pure_kernel CylindricalMeasure.norm_wienerMap_whiteNoise
assert_pure_kernel CylindricalMeasure.norm_wienerMap_whiteNoise_sq_eq_tsum
assert_pure_kernel CylindricalMeasure.dist_wienerMap_whiteNoise
assert_pure_kernel CylindricalMeasure.wienerMap_whiteNoise_eq_zero_iff
assert_pure_kernel CylindricalMeasure.injective_wienerMap_whiteNoise
assert_pure_kernel CylindricalMeasure.continuous_wienerMap_whiteNoise
assert_pure_kernel CylindricalMeasure.orthonormal_wienerMap_unitSeq
assert_pure_kernel CylindricalMeasure.map_eval_unitSeq_whiteNoise
assert_pure_kernel CylindricalMeasure.not_finiteDimensional_L2_whiteNoise
assert_pure_kernel CylindricalMeasure.norm_wienerMap_unitSeq_ne_rapidSeminorm_one
assert_pure_kernel CylindricalMeasure.whiteNoise_wienerIsometry

#print axioms GaussianCylindricalMoments.not_memLp_id_top_gaussianReal
#print axioms CylindricalMeasure.Extends.isProbabilityMeasure
#print axioms CylindricalMeasure.Extends.map_eval
#print axioms CylindricalMeasure.Extends.integral_eval
#print axioms CylindricalMeasure.Extends.integral_eval_mul_eval
#print axioms CylindricalMeasure.Extends.memLp_eval_iff
#print axioms CylindricalMeasure.map_eval_of_extends_gaussian
#print axioms CylindricalMeasure.memLp_eval_of_extends_gaussian
#print axioms CylindricalMeasure.integral_eval_of_extends_gaussian
#print axioms CylindricalMeasure.integral_eval_mul_eval_of_extends_gaussian
#print axioms CylindricalMeasure.integral_eval_sq_of_extends_gaussian
#print axioms CylindricalMeasure.not_memLp_eval_top_of_extends_gaussian
#print axioms CylindricalMeasure.evalToLp
#print axioms CylindricalMeasure.evalToLp_ae_eq
#print axioms CylindricalMeasure.inner_evalToLp
#print axioms CylindricalMeasure.wienerMap
#print axioms CylindricalMeasure.wienerMap_ae_eq
#print axioms CylindricalMeasure.inner_wienerMap
#print axioms CylindricalMeasure.norm_wienerMap_sq
#print axioms CylindricalMeasure.norm_wienerMap
#print axioms CylindricalMeasure.norm_wienerMap_sub_sq
#print axioms CylindricalMeasure.continuous_wienerMap_iff
#print axioms CylindricalMeasure.norm_wienerMap_real
#print axioms CylindricalMeasure.exists_wienerMap_real
#print axioms CylindricalMeasure.norm_wienerMap_real_four
#print axioms CylindricalMeasure.integral_eval_mul_eval_dirac_ne
#print axioms CylindricalMeasure.ell2Cov_unitSeq
#print axioms CylindricalMeasure.norm_wienerMap_whiteNoise
#print axioms CylindricalMeasure.norm_wienerMap_whiteNoise_sq_eq_tsum
#print axioms CylindricalMeasure.dist_wienerMap_whiteNoise
#print axioms CylindricalMeasure.wienerMap_whiteNoise_eq_zero_iff
#print axioms CylindricalMeasure.injective_wienerMap_whiteNoise
#print axioms CylindricalMeasure.continuous_wienerMap_whiteNoise
#print axioms CylindricalMeasure.orthonormal_wienerMap_unitSeq
#print axioms CylindricalMeasure.map_eval_unitSeq_whiteNoise
#print axioms CylindricalMeasure.not_finiteDimensional_L2_whiteNoise
#print axioms CylindricalMeasure.norm_wienerMap_unitSeq_ne_rapidSeminorm_one
#print axioms CylindricalMeasure.whiteNoise_wienerIsometry

end PhysProof
