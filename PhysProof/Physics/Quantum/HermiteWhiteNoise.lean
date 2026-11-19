/-
Copyright (c) 2026 Mischa. Apache 2.0.
Authors: Mischa / PhysProof contributors (Claude Code worker, session 1062).
-/

import PhysProof.Physics.Quantum.HermiteRapidDecrease
import PhysProof.Physics.Quantum.HermiteCompleteness
import PhysProof.Physics.Quantum.HermiteFunctionSchwartz
import PhysProof.Analysis.Measure.RapidDecreaseWhiteNoise
import PhysProof.Analysis.Measure.RapidDecreaseDiagonalGaussian
import PhysProof.Analysis.Measure.GaussianCylindricalMoments
import PhysProof.Util.AssertPureKernel

/-!
# Continuum white noise on `𝓢′(ℝ)`, pushed forward from discrete white noise on `s′`

`HermiteRapidDecrease.lean` proves that the Hermite coefficients of a real Schwartz function form
a rapidly decreasing sequence, continuously in the function: `hermiteSeq : 𝓢(ℝ, ℝ) →L[ℝ] s`,
`(hermiteSeq f)ₙ = ∫ Re φₙ · f`. Its scope note leaves Parseval, injectivity and white noise on
`𝓢′(ℝ)` open. `HermiteCompleteness.lean` proves that the same Hermite functions form a Hilbert
basis of `L²(ℝ, ℂ)`, and `RapidDecreaseWhiteNoise.lean` builds discrete white noise on `s′`.
This module joins the three.

## The mechanism

1. **Bridges.** The three Hermite modules each build their own `L²` class of `φₙ`. They are the
   same element of `L²(ℝ, ℂ)` (`hermiteL2_eq`, `hermiteLp_eq`, by `Lp.ext`), so the Hilbert-basis
   facts of `HermiteCompleteness` apply to the coefficients of `HermiteRapidDecrease`.
2. **Parseval and injectivity.** Applied to `toLp` of the complexified test functions, the
   Hilbert-basis Parseval identity reads `∑ₙ (hermiteSeq f)ₙ (hermiteSeq g)ₙ = ∫ f g`
   (`hasSum_hermiteSeq_mul`). Completeness of the Hermite functions together with Mathlib's
   `SchwartzMap.injective_toLp` gives `hermiteSeq_injective`.
3. **Transpose.** A continuous linear map `L : E →L[ℝ] F` has a transpose
   `weakDualComap L : F′ → E′`, `ω ↦ ω ∘ L`. Every evaluation of it is an evaluation on `F′`, so it
   is measurable for the cylinder σ-algebras (`measurable_weakDualComap`), and push-forward along
   it carries an extension of a cylindrical measure `μ` on `F` to an extension of the pulled-back
   cylindrical measure `μ.comapLinear L` (`Extends.map_weakDualComap`). The pull-back of a
   Gaussian cylindrical measure with covariance `B` is the Gaussian with covariance
   `B (L ·) (L ·)` (`gaussian_comapLinear`, definitional).
4. **White noise.** With `L = hermiteSeq` (`dualPullback = weakDualComap hermiteSeq`), discrete
   white noise on `s′` (covariance `ell2Cov a b = ∑ₙ aₙ bₙ`) pushes forward to a probability
   measure on `𝓢′(ℝ) = WeakDual ℝ 𝓢(ℝ, ℝ)` extending the Gaussian with covariance
   `ell2Cov (hermiteSeq f) (hermiteSeq g)`, and Parseval identifies that covariance with
   `l2Form f g = ∫ f g` (`l2Form_eq_compl₁₂`). Uniqueness is the in-tree
   `CylindricalMeasure.eq_of_extends`, which needs only a topology on the test space.

Neither Minlos's theorem on `𝓢(ℝ)` nor nuclearity of `𝓢(ℝ)` is used, and neither is proved:
existence comes from Minlos on `s` (already in the tree), transported by a measurable map.

## Main definitions

* `weakDualComap L : WeakDual ℝ F → WeakDual ℝ E`, `ω ↦ ω ∘ L`, and
  `dualPullback = weakDualComap hermiteSeq : WeakDual ℝ s → WeakDual ℝ 𝓢(ℝ, ℝ)`.
* `l2Form : LinearMap.BilinForm ℝ 𝓢(ℝ, ℝ)`, `l2Form f g = ⟪f, g⟫_{L²} = ∫ f g` (`l2Form_apply`).
  It is defined through Mathlib's `toLpCLM`, with no reference to Hermite functions.
* `schwartzWhiteNoiseCyl = gaussian l2Form …`, the centred Gaussian cylindrical measure on
  `𝓢(ℝ, ℝ)` with covariance `∫ f g`.
* `schwartzDiagCov c hc f g = ∑ₙ cₙ (hermiteSeq f)ₙ (hermiteSeq g)ₙ` for a tempered sequence `c`
  (`Tempered c`: `|cₙ| ≤ C (n+1)^(2k)` for some `C`, `k`), and `schwartzDiagGaussian hc hnn`, the
  centred Gaussian cylindrical measure with that covariance when every `cₙ ≥ 0`.

## Main results

* `hasSum_hermiteSeq_mul`, `hasSum_hermiteSeq_sq`, `ell2Cov_hermiteSeq` (Parseval);
  `hermiteSeq_injective`.
* `measurable_weakDualComap`, `Extends.map_weakDualComap`, `measurable_dualPullback`,
  `Extends.map_dualPullback`, `gaussian_comapLinear`.
* `l2Form_eq_compl₁₂` (`l2Form = ell2Cov ∘ (hermiteSeq × hermiteSeq)`), `l2Form_self_pos`
  (`f ≠ 0 → 0 < ∫ f²`, from Parseval and injectivity).
* `schwartzDiagonalGaussian_exists`, `schwartzDiagonalGaussian_unique` (every tempered `c ≥ 0`),
  `schwartzDiagCov_one` (`c ≡ 1` is `l2Form`).
* `Extends.map_dualPullback_whiteNoise`: the push-forward of ANY measure extending discrete white
  noise on `s′` extends `schwartzWhiteNoiseCyl`.
* `schwartzWhiteNoise_exists_unique`: exactly one probability measure on `WeakDual ℝ 𝓢(ℝ, ℝ)`
  (cylinder σ-algebra) extends `schwartzWhiteNoiseCyl`. `schwartzWhiteNoise_exists` packages one
  with its characteristic functional `exp (-(∫ f²)/2)`, its two-point function `∫ f g` and
  `ν ≠ δ₀`; `eq_map_dualPullback_of_extends` says it IS the push-forward of discrete white noise.
* For every `ν` extending `schwartzWhiteNoiseCyl`: `charFunctional_of_extends_schwartzWhiteNoise`,
  `map_eval_of_extends_schwartzWhiteNoise` (`ω(f) ~ N(0, ∫ f²)`),
  `integral_eval_mul_eval_of_extends_schwartzWhiteNoise` (`∫ ω(f) ω(g) dν = ∫ f g`),
  `isGaussian_of_extends_schwartzWhiteNoise` (Mathlib's `IsGaussian`),
  `norm_wienerMap_schwartzWhiteNoise` (the Wiener map `𝓢 → L²(ν)` is an isometry for the `L²(ℝ)`
  norm) and `injective_wienerMap_schwartzWhiteNoise`.

## Controls

* Positive: `l2Form_bump_pos` bounds the variance of the bump of `HermiteRapidDecrease` from below
  by its squared zeroth Hermite coefficient, which is positive
  (`hermiteSeq_bumpSchwartz_seq_zero_pos`); hence `ne_dirac_of_extends_schwartzWhiteNoise`.
* Negative (mutants proved false as theorems):
  `not_integral_eval_mul_eval_half` (the halved covariance `(∫ f g)/2` is false at the bump for
  every extension; an extension exists, so this is not vacuous) and
  `not_hasSum_hermiteSeq_sq_succ` (Parseval with the index `0` dropped is false at the bump).

## Scope and what is not proved

* One dimension, real test functions. The measure lives on `WeakDual ℝ 𝓢(ℝ, ℝ)`, the real
  tempered distributions on `ℝ`, with the cylinder σ-algebra of `CylindricalBasic.lean`; no
  statement is made for a Borel σ-algebra of the weak-* topology.
* Uniqueness is among probability measures extending the centred Gaussian cylindrical measure
  `schwartzWhiteNoiseCyl` (the scope of `eq_of_extends`); it is not uniqueness among all laws
  whose second moment is `∫ f g`.
* Not proved: surjectivity of `hermiteSeq`, an inverse, the isomorphism `𝓢(ℝ) ≅ s`, nuclearity
  of `𝓢(ℝ)`, or a Minlos theorem on `𝓢(ℝ)`. The construction does not need them.
* Not touched: a free field (covariance `(-Δ + m²)⁻¹`), higher dimensions, Yang–Mills.
* `schwartzDiagCov c hc` is defined through Hermite coefficients. Which continuum operator a
  given `c` represents is not computed here, except `c ≡ 1` (the identity, `schwartzDiagCov_one`).
* Scope sentences elsewhere in the tree that say white noise on `𝓢′(ℝ)` is absent
  (`RapidDecreaseWhiteNoise`, `GaussianCylindricalMoments`, `RapidDecreaseWhiteNoiseCoordinates`,
  `HermiteRapidDecrease`) are not edited by this module.
-/

noncomputable section

open MeasureTheory SchwartzMap ProbabilityTheory
open scoped ComplexConjugate InnerProductSpace

namespace PhysProof.HermiteWhiteNoise

open CylindricalMeasure HermiteRapidDecrease RapidDecreaseDiagonalGaussian

/-! ### Bridges between the three `L²` classes of the Hermite functions -/

/-- The `L²` class of `φₙ` built in `HermiteRapidDecrease` is the one of `HermiteCompleteness`:
both are represented almost everywhere by `hermiteFunction n`. -/
theorem hermiteL2_eq (n : ℕ) : HermiteRapidDecrease.hermiteL2 n = PhysProof.hermiteL2 n := by
  apply Lp.ext
  filter_upwards [HermiteRapidDecrease.coeFn_hermiteL2 n, PhysProof.hermiteL2_coeFn n]
    with x h1 h2
  rw [h1, h2]

/-- The `L²` class of `φₙ` built in `HermiteFunctionSchwartz` (as `toLp` of a Schwartz function)
is the one of `HermiteCompleteness`. -/
theorem hermiteLp_eq (n : ℕ) :
    Quantum.HermiteFunctionSchwartz.hermiteLp n = PhysProof.hermiteL2 n := by
  apply Lp.ext
  filter_upwards [Quantum.HermiteFunctionSchwartz.coeFn_hermiteLp n,
    PhysProof.hermiteL2_coeFn n] with x h1 h2
  rw [h1, h2]

/-! ### Parseval and injectivity -/

/-- The `n`-th entry of `hermiteSeq f`, as a complex number, is `⟪φₙ, f⟫_{L²}` with `φₙ` the
basis vector of `hermiteBasis`. -/
theorem ofReal_hermiteSeq_seq_eq_inner (f : 𝓢(ℝ, ℝ)) (n : ℕ) :
    ((hermiteSeq f).seq n : ℂ) = ⟪PhysProof.hermiteL2 n, (complexifyCLM f).toLp 2⟫_ℂ := by
  rw [ofReal_hermiteSeq_seq, hermiteCoeff_eq_inner, hermiteL2_eq]

/-- The complex `L²` inner product of two complexified real Schwartz functions is the real
integral `∫ f g`. -/
theorem inner_toLp_complexify (f g : 𝓢(ℝ, ℝ)) :
    ⟪(complexifyCLM f).toLp 2, (complexifyCLM g).toLp 2⟫_ℂ = ((∫ x, f x * g x : ℝ) : ℂ) := by
  rw [SchwartzMap.inner_toL2_toL2_eq (complexifyCLM f) (complexifyCLM g) volume,
    ← integral_complex_ofReal]
  congr 1; funext x
  rw [complexifyCLM_apply, complexifyCLM_apply, RCLike.inner_apply, Complex.conj_ofReal]
  push_cast; ring

/-- **Parseval for Hermite coefficients of Schwartz functions:**
`∑ₙ (hermiteSeq f)ₙ (hermiteSeq g)ₙ = ∫ f g` for all `f, g : 𝓢(ℝ, ℝ)`, as a `HasSum`. It is the
Hilbert-basis Parseval identity `hasSum_hermite_parseval` of `HermiteCompleteness` applied to the
`L²` classes of the complexified functions. -/
theorem hasSum_hermiteSeq_mul (f g : 𝓢(ℝ, ℝ)) :
    HasSum (fun n => (hermiteSeq f).seq n * (hermiteSeq g).seq n) (∫ x, f x * g x) := by
  have h := PhysProof.hasSum_hermite_parseval ((complexifyCLM f).toLp 2)
    ((complexifyCLM g).toLp 2)
  rw [inner_toLp_complexify] at h
  rw [← Complex.hasSum_ofReal]
  refine h.congr_fun fun n => ?_
  rw [← inner_conj_symm, ← ofReal_hermiteSeq_seq_eq_inner, ← ofReal_hermiteSeq_seq_eq_inner,
    Complex.conj_ofReal]
  push_cast; ring

/-- **Parseval, norm form:** `∑ₙ (hermiteSeq f)ₙ² = ∫ f²`. -/
theorem hasSum_hermiteSeq_sq (f : 𝓢(ℝ, ℝ)) :
    HasSum (fun n => (hermiteSeq f).seq n ^ 2) (∫ x, f x ^ 2) := by
  simpa only [sq] using hasSum_hermiteSeq_mul f f

/-- The `ℓ²` covariance of `s` pulled back along `hermiteSeq` is the `L²(ℝ)` inner product. -/
theorem ell2Cov_hermiteSeq (f g : 𝓢(ℝ, ℝ)) :
    ell2Cov (hermiteSeq f) (hermiteSeq g) = ∫ x, f x * g x := by
  rw [ell2Cov_eq_tsum]
  exact (hasSum_hermiteSeq_mul f g).tsum_eq

/-- **The Hermite coefficient map is injective** on `𝓢(ℝ, ℝ)`: if every coefficient of `f`
vanishes, `toLp f` is orthogonal to every Hermite function, hence `0` by completeness
(`eq_zero_of_forall_inner_hermite_eq_zero`), hence `f = 0` (`SchwartzMap.injective_toLp`). -/
theorem hermiteSeq_injective : Function.Injective (hermiteSeq : 𝓢(ℝ, ℝ) → RapidDecrease) := by
  rw [injective_iff_map_eq_zero]
  intro f hf
  have h0 : (complexifyCLM f).toLp 2 = 0 := by
    refine PhysProof.eq_zero_of_forall_inner_hermite_eq_zero _ fun n => ?_
    rw [← ofReal_hermiteSeq_seq_eq_inner, hf]
    simp
  have h1 : complexifyCLM f = 0 :=
    SchwartzMap.injective_toLp (E := ℝ) (F := ℂ) 2 volume
      (h0.trans (toLpCLM ℂ ℂ 2 (volume : Measure ℝ)).map_zero.symm)
  ext x
  have := congrArg (fun φ : 𝓢(ℝ, ℂ) => φ x) h1
  simpa [complexifyCLM_apply] using this

/-! ### The transpose of a continuous linear map, on weak duals -/

section Transpose

variable {E F : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]
  [AddCommGroup F] [Module ℝ F] [TopologicalSpace F]

/-- **The transpose** of `L : E →L[ℝ] F` on weak duals: `ω ↦ ω ∘ L`. -/
def weakDualComap (L : E →L[ℝ] F) (ω : WeakDual ℝ F) : WeakDual ℝ E :=
  StrongDual.toWeakDual ((WeakDual.toStrongDual ω).comp L)

@[simp] theorem weakDualComap_apply (L : E →L[ℝ] F) (ω : WeakDual ℝ F) (f : E) :
    weakDualComap L ω f = ω (L f) := rfl

/-- The transpose is measurable for the cylinder σ-algebras: the evaluation of
`weakDualComap L ω` at `f` is the evaluation of `ω` at `L f`. -/
theorem measurable_weakDualComap (L : E →L[ℝ] F) : Measurable (weakDualComap L) := by
  refine measurable_iff_comap_le.2 ?_
  change MeasurableSpace.comap _
    (⨆ f : E, MeasurableSpace.comap (fun ω : WeakDual ℝ E => ω f) inferInstance) ≤ _
  rw [MeasurableSpace.comap_iSup]
  refine iSup_le fun f => ?_
  rw [MeasurableSpace.comap_comp]
  exact measurable_iff_comap_le.1 (WeakDual.measurable_eval (L f))

/-- **Push-forward along the transpose pulls a cylindrical measure back.** If `ν` extends `μ` on
`F`, then `ν.map (weakDualComap L)` extends `μ.comapLinear L`: the marginal of a family `f` is the
marginal of `μ` at `L ∘ f`. -/
theorem Extends.map_weakDualComap (L : E →L[ℝ] F) {μ : CylindricalMeasure F}
    {ν : Measure (WeakDual ℝ F)} (h : Extends ν μ) :
    Extends (ν.map (weakDualComap L)) (μ.comapLinear L.toLinearMap) := by
  intro n f
  rw [Measure.map_map (WeakDual.measurable_evalAt f) (measurable_weakDualComap L)]
  exact h n (fun i => L (f i))

end Transpose

section GaussianPullback

variable {E F : Type*} [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]

/-- The pull-back of the Gaussian cylindrical measure with covariance `B` along a linear map `L`
is the Gaussian with covariance `B (L ·) (L ·)` (definitional: both marginals are the Gaussian
with Gram matrix `(B (L fᵢ) (L fⱼ))ᵢⱼ`). -/
theorem gaussian_comapLinear (L : E →ₗ[ℝ] F) (B : LinearMap.BilinForm ℝ F)
    (hs : ∀ f g, B f g = B g f) (hp : ∀ f, 0 ≤ B f f) :
    (gaussian B hs hp).comapLinear L =
      gaussian (B.compl₁₂ L L)
        (fun f g => by simp only [LinearMap.compl₁₂_apply]; exact hs (L f) (L g))
        (fun f => by simp only [LinearMap.compl₁₂_apply]; exact hp (L f)) :=
  CylindricalMeasure.ext (funext fun _ => funext fun _ => rfl)

end GaussianPullback

/-- **The dual pull-back** `s′ → 𝓢′(ℝ)`, `ω ↦ ω ∘ hermiteSeq`: a random sequence functional
becomes a random tempered distribution, `(dualPullback ω) f = ω (hermiteSeq f)`. -/
def dualPullback : WeakDual ℝ RapidDecrease → WeakDual ℝ 𝓢(ℝ, ℝ) := weakDualComap hermiteSeq

@[simp] theorem dualPullback_apply (ω : WeakDual ℝ RapidDecrease) (f : 𝓢(ℝ, ℝ)) :
    dualPullback ω f = ω (hermiteSeq f) := rfl

/-- `dualPullback` is measurable for the cylinder σ-algebras (`measurable_weakDualComap`). -/
theorem measurable_dualPullback : Measurable dualPullback :=
  measurable_weakDualComap hermiteSeq

/-- If `ν` extends `μ` on `s`, then `ν.map dualPullback` extends `μ.comapLinear hermiteSeq`. -/
theorem Extends.map_dualPullback {μ : CylindricalMeasure RapidDecrease}
    {ν : Measure (WeakDual ℝ RapidDecrease)} (h : Extends ν μ) :
    Extends (ν.map dualPullback) (μ.comapLinear hermiteSeq.toLinearMap) :=
  Extends.map_weakDualComap hermiteSeq h

/-! ### The `L²` covariance on `𝓢(ℝ, ℝ)` -/

/-- **The `L²(ℝ)` inner product as a bilinear form on `𝓢(ℝ, ℝ)`**: `⟪toLp f, toLp g⟫`, which is
`∫ f g` (`l2Form_apply`). No Hermite function enters the definition. -/
def l2Form : LinearMap.BilinForm ℝ 𝓢(ℝ, ℝ) :=
  (innerₗ (Lp ℝ 2 (volume : Measure ℝ))).compl₁₂
    (toLpCLM ℝ ℝ 2 (volume : Measure ℝ)).toLinearMap
    (toLpCLM ℝ ℝ 2 (volume : Measure ℝ)).toLinearMap

theorem l2Form_eq_inner (f g : 𝓢(ℝ, ℝ)) : l2Form f g = ⟪f.toLp 2, g.toLp 2⟫_ℝ := rfl

/-- `l2Form f g = ∫ f g` (Mathlib's `L2.inner_def` and `SchwartzMap.coeFn_toLp`). -/
theorem l2Form_apply (f g : 𝓢(ℝ, ℝ)) : l2Form f g = ∫ x, f x * g x := by
  rw [l2Form_eq_inner, L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [f.coeFn_toLp 2 volume, g.coeFn_toLp 2 volume] with x hf hg
  rw [hf, hg, RCLike.inner_apply, conj_trivial, mul_comm]

theorem l2Form_symm (f g : 𝓢(ℝ, ℝ)) : l2Form f g = l2Form g f := by
  rw [l2Form_eq_inner, l2Form_eq_inner]; exact real_inner_comm _ _

theorem l2Form_nonneg (f : 𝓢(ℝ, ℝ)) : 0 ≤ l2Form f f := by
  rw [l2Form_eq_inner]; exact real_inner_self_nonneg

/-- **Parseval as an identity of bilinear forms:** `∫ f g = ell2Cov (hermiteSeq f) (hermiteSeq g)`. -/
theorem l2Form_eq_compl₁₂ :
    l2Form = ell2Cov.compl₁₂ hermiteSeq.toLinearMap hermiteSeq.toLinearMap :=
  LinearMap.ext₂ fun f g => by
    rw [l2Form_apply, LinearMap.compl₁₂_apply]
    exact (ell2Cov_hermiteSeq f g).symm

/-- **`∫ f²` is positive definite on `𝓢(ℝ, ℝ)`**, read through the Hermite coefficients: if
`∫ f² = 0` then every coefficient vanishes (Parseval, nonnegative terms), so `f = 0`
(`hermiteSeq_injective`). -/
theorem l2Form_self_pos {f : 𝓢(ℝ, ℝ)} (hf : f ≠ 0) : 0 < l2Form f f := by
  refine (l2Form_nonneg f).lt_of_ne fun h0 => hf ?_
  have hs := hasSum_hermiteSeq_mul f f
  rw [← l2Form_apply, ← h0] at hs
  have hz := (hasSum_zero_iff_of_nonneg fun n => mul_self_nonneg ((hermiteSeq f).seq n)).1 hs
  have hH : hermiteSeq f = hermiteSeq 0 := by
    rw [map_zero]
    exact RapidDecrease.ext (funext fun n => mul_self_eq_zero.1 (congrFun hz n))
  exact hermiteSeq_injective hH

/-! ### Gaussian cylindrical measures on `𝓢(ℝ, ℝ)` -/

/-- **The white-noise cylindrical measure on `𝓢(ℝ, ℝ)`:** the centred Gaussian cylindrical
measure with covariance `l2Form f g = ∫ f g`. -/
abbrev schwartzWhiteNoiseCyl : CylindricalMeasure 𝓢(ℝ, ℝ) :=
  gaussian l2Form l2Form_symm l2Form_nonneg

/-- Discrete white noise on `s` pulled back along `hermiteSeq` is the white-noise cylindrical
measure on `𝓢(ℝ, ℝ)` (`gaussian_comapLinear` and Parseval, `l2Form_eq_compl₁₂`). -/
theorem comapLinear_gaussian_ell2Cov :
    (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg).comapLinear hermiteSeq.toLinearMap =
      schwartzWhiteNoiseCyl := by
  rw [gaussian_comapLinear]
  exact gaussian_congr l2Form_eq_compl₁₂.symm _ _ _ _

/-- **The diagonal covariance on `𝓢(ℝ, ℝ)` in the Hermite basis:**
`schwartzDiagCov c hc f g = ∑ₙ cₙ (hermiteSeq f)ₙ (hermiteSeq g)ₙ` for a tempered `c`. -/
def schwartzDiagCov (c : ℕ → ℝ) (hc : Tempered c) : LinearMap.BilinForm ℝ 𝓢(ℝ, ℝ) :=
  (diagCov c hc).compl₁₂ hermiteSeq.toLinearMap hermiteSeq.toLinearMap

theorem schwartzDiagCov_apply (c : ℕ → ℝ) (hc : Tempered c) (f g : 𝓢(ℝ, ℝ)) :
    schwartzDiagCov c hc f g = ∑' n, c n * (hermiteSeq f).seq n * (hermiteSeq g).seq n := rfl

theorem schwartzDiagCov_symm (c : ℕ → ℝ) (hc : Tempered c) (f g : 𝓢(ℝ, ℝ)) :
    schwartzDiagCov c hc f g = schwartzDiagCov c hc g f :=
  diagCov_symm c hc _ _

/-- Positivity of `schwartzDiagCov c hc` for `c ≥ 0` (from `diagCov_nonneg`). -/
theorem schwartzDiagCov_nonneg {c : ℕ → ℝ} (hc : Tempered c) (hnn : ∀ n, 0 ≤ c n)
    (f : 𝓢(ℝ, ℝ)) : 0 ≤ schwartzDiagCov c hc f f :=
  diagCov_nonneg hc hnn _

/-- The centred Gaussian cylindrical measure on `𝓢(ℝ, ℝ)` with covariance
`schwartzDiagCov c hc`, for tempered `c ≥ 0`. -/
abbrev schwartzDiagGaussian {c : ℕ → ℝ} (hc : Tempered c) (hnn : ∀ n, 0 ≤ c n) :
    CylindricalMeasure 𝓢(ℝ, ℝ) :=
  gaussian (schwartzDiagCov c hc) (schwartzDiagCov_symm c hc) (schwartzDiagCov_nonneg hc hnn)

/-- **`c ≡ 1` is the `L²(ℝ)` inner product.** -/
theorem schwartzDiagCov_one : schwartzDiagCov (fun _ => 1) tempered_one = l2Form := by
  rw [schwartzDiagCov, diagCov_one, l2Form_eq_compl₁₂]

/-- **Existence of the Hermite-diagonal Gaussian on `𝓢′(ℝ)`.** For every tempered `c ≥ 0` there
is a probability measure on `WeakDual ℝ 𝓢(ℝ, ℝ)` (cylinder σ-algebra) extending the centred
Gaussian cylindrical measure with covariance `schwartzDiagCov c hc`, with characteristic
functional `exp (-(∑ₙ cₙ (hermiteSeq f)ₙ²)/2)`. It is the push-forward along `dualPullback` of
the diagonal Gaussian on `s′` (`diagonalGaussian_exists`). -/
theorem schwartzDiagonalGaussian_exists {c : ℕ → ℝ} (hc : Tempered c) (hnn : ∀ n, 0 ≤ c n) :
    ∃ ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ)), IsProbabilityMeasure ν ∧
      Extends ν (schwartzDiagGaussian hc hnn) ∧
      ∀ f, charFunctional ν f =
        Complex.exp (-((∑' n, c n * (hermiteSeq f).seq n ^ 2 : ℝ) : ℂ) / 2) := by
  obtain ⟨ν₀, -, hν₀, -⟩ := diagonalGaussian_exists hc hnn
  have hext : Extends (ν₀.map dualPullback) (schwartzDiagGaussian hc hnn) := by
    have h := Extends.map_dualPullback hν₀
    rw [gaussian_comapLinear] at h
    exact h
  have := hext.isProbabilityMeasure
  refine ⟨ν₀.map dualPullback, this, hext, fun f => ?_⟩
  rw [← charFn_eq_charFunctional_of_extends _ _ hext, gaussian_charFn, schwartzDiagCov_apply]
  congr 4
  exact tsum_congr fun n => by ring

/-- **Uniqueness of the Hermite-diagonal Gaussian on `𝓢′(ℝ)`**: for every tempered `c ≥ 0`,
exactly one probability measure on `WeakDual ℝ 𝓢(ℝ, ℝ)` (cylinder σ-algebra) extends the centred
Gaussian cylindrical measure with covariance `schwartzDiagCov c hc` (`eq_of_extends`). -/
theorem schwartzDiagonalGaussian_unique {c : ℕ → ℝ} (hc : Tempered c) (hnn : ∀ n, 0 ≤ c n) :
    ∃! ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ)), IsProbabilityMeasure ν ∧
      Extends ν (schwartzDiagGaussian hc hnn) := by
  obtain ⟨ν, hprob, hν, -⟩ := schwartzDiagonalGaussian_exists hc hnn
  exact ⟨ν, ⟨hprob, hν⟩, fun ν' hν' => eq_of_extends _ hν'.2 hν⟩

/-! ### Continuum white noise on `𝓢′(ℝ)` -/

/-- **Discrete white noise pushes forward to continuum white noise.** If `ν₀` extends the
discrete white-noise cylindrical measure `gaussian ell2Cov` on `s`, then `ν₀.map dualPullback`
extends `schwartzWhiteNoiseCyl` on `𝓢(ℝ, ℝ)`. -/
theorem Extends.map_dualPullback_whiteNoise {ν₀ : Measure (WeakDual ℝ RapidDecrease)}
    (h : Extends ν₀ (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    Extends (ν₀.map dualPullback) schwartzWhiteNoiseCyl := by
  rw [← comapLinear_gaussian_ell2Cov]
  exact Extends.map_dualPullback h

/-- **Continuum white noise on `𝓢′(ℝ)` exists and is unique:** exactly one probability measure
on `WeakDual ℝ 𝓢(ℝ, ℝ)` (cylinder σ-algebra) extends the centred Gaussian cylindrical measure
with covariance `∫ f g`. Existence: push forward discrete white noise
(`RapidDecreaseWhiteNoise.whiteNoise_exists`) along `dualPullback`. Uniqueness: `eq_of_extends`.
Neither Minlos on `𝓢(ℝ)` nor nuclearity of `𝓢(ℝ)` is used. -/
theorem schwartzWhiteNoise_exists_unique :
    ∃! ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ)), IsProbabilityMeasure ν ∧
      Extends ν schwartzWhiteNoiseCyl := by
  obtain ⟨ν₀, -, hν₀, -⟩ := RapidDecreaseWhiteNoise.whiteNoise_exists
  have hext := Extends.map_dualPullback_whiteNoise hν₀
  exact ⟨ν₀.map dualPullback, ⟨hext.isProbabilityMeasure, hext⟩,
    fun ν' hν' => eq_of_extends _ hν'.2 hext⟩

/-- **The continuum white noise is the push-forward of the discrete one**: any `ν` extending
`schwartzWhiteNoiseCyl` equals `ν₀.map dualPullback` for any `ν₀` extending discrete white noise
on `s′`. -/
theorem eq_map_dualPullback_of_extends {ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ))}
    {ν₀ : Measure (WeakDual ℝ RapidDecrease)} (hν : Extends ν schwartzWhiteNoiseCyl)
    (hν₀ : Extends ν₀ (gaussian ell2Cov ell2Cov_symm ell2Cov_nonneg)) :
    ν = ν₀.map dualPullback :=
  eq_of_extends _ hν (Extends.map_dualPullback_whiteNoise hν₀)

section WhiteNoiseFacts

variable {ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ))}

/-- **Characteristic functional of continuum white noise:**
`∫ exp (i ω(f)) dν(ω) = exp (-(∫ f²)/2)` for every `ν` extending `schwartzWhiteNoiseCyl`. -/
theorem charFunctional_of_extends_schwartzWhiteNoise (hν : Extends ν schwartzWhiteNoiseCyl)
    (f : 𝓢(ℝ, ℝ)) :
    charFunctional ν f = Complex.exp (-((∫ x, f x ^ 2 : ℝ) : ℂ) / 2) := by
  have := hν.isProbabilityMeasure
  rw [← charFn_eq_charFunctional_of_extends ν _ hν, gaussian_charFn, l2Form_apply]
  simp only [sq]

/-- **One-point law:** under continuum white noise, `ω(f) ~ N(0, ∫ f²)`. -/
theorem map_eval_of_extends_schwartzWhiteNoise (hν : Extends ν schwartzWhiteNoiseCyl)
    (f : 𝓢(ℝ, ℝ)) :
    ν.map (fun ω : WeakDual ℝ 𝓢(ℝ, ℝ) => ω f) =
      gaussianReal 0 (∫ x, f x * f x).toNNReal := by
  rw [map_eval_of_extends_gaussian l2Form l2Form_symm l2Form_nonneg hν f, l2Form_apply]

/-- **Two-point function of continuum white noise:** `∫ ω(f) ω(g) dν(ω) = ∫ f g`. -/
theorem integral_eval_mul_eval_of_extends_schwartzWhiteNoise
    (hν : Extends ν schwartzWhiteNoiseCyl) (f g : 𝓢(ℝ, ℝ)) :
    ∫ ω, ω f * ω g ∂ν = ∫ x, f x * g x := by
  rw [integral_eval_mul_eval_of_extends_gaussian l2Form l2Form_symm l2Form_nonneg hν, l2Form_apply]

/-- Continuum white noise is Gaussian in Mathlib's sense (`isGaussian_of_extends_gaussian`). -/
theorem isGaussian_of_extends_schwartzWhiteNoise (hν : Extends ν schwartzWhiteNoiseCyl) :
    IsGaussian ν :=
  isGaussian_of_extends_gaussian l2Form l2Form_symm l2Form_nonneg hν

/-- **Wiener isometry:** the Wiener map `𝓢(ℝ, ℝ) → L²(ν)`, `f ↦ [ω ↦ ω(f)]`, preserves the
`L²(ℝ)` norm: `‖W f‖_{L²(ν)} = ‖f‖_{L²(ℝ)}`. -/
theorem norm_wienerMap_schwartzWhiteNoise (hν : Extends ν schwartzWhiteNoiseCyl)
    (f : 𝓢(ℝ, ℝ)) :
    ‖wienerMap l2Form l2Form_symm l2Form_nonneg hν f‖ = ‖f.toLp 2‖ := by
  rw [norm_wienerMap, l2Form_eq_inner, real_inner_self_eq_norm_sq, Real.sqrt_sq (norm_nonneg _)]

/-- The Wiener map of continuum white noise is injective (`l2Form_self_pos`). -/
theorem injective_wienerMap_schwartzWhiteNoise (hν : Extends ν schwartzWhiteNoiseCyl) :
    Function.Injective (wienerMap l2Form l2Form_symm l2Form_nonneg hν) :=
  (injective_wienerMap_iff _ _ _ hν).2 fun f hf => by
    by_contra hne
    exact (l2Form_self_pos hne).ne' hf

end WhiteNoiseFacts

/-! ### Controls -/

/-- **Positive control: the bump has nonzero variance.** `∫ bump² ≥ (hermiteSeq bump)₀² > 0`
(Parseval with nonnegative terms, and `hermiteSeq_bumpSchwartz_seq_zero_pos`). -/
theorem l2Form_bump_pos : 0 < l2Form bumpSchwartz bumpSchwartz := by
  have h0 := hermiteSeq_bumpSchwartz_seq_zero_pos
  have hle := le_hasSum (hasSum_hermiteSeq_mul bumpSchwartz bumpSchwartz) 0
    (fun j _ => mul_self_nonneg _)
  rw [l2Form_apply]
  exact (mul_pos h0 h0).trans_le hle

/-- **Non-degeneracy:** continuum white noise is not the Dirac mass at the zero distribution. -/
theorem ne_dirac_of_extends_schwartzWhiteNoise {ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ))}
    (hν : Extends ν schwartzWhiteNoiseCyl) : ν ≠ Measure.dirac 0 := by
  have := hν.isProbabilityMeasure
  exact ne_dirac_of_extends_gaussian l2Form l2Form_symm l2Form_nonneg ν hν l2Form_bump_pos.ne'

/-- **Continuum white noise, packaged:** a probability measure on `𝓢′(ℝ)` (cylinder σ-algebra)
extending `schwartzWhiteNoiseCyl`, with characteristic functional `exp (-(∫ f²)/2)`, two-point
function `∫ f g`, and not `δ₀`. By `schwartzWhiteNoise_exists_unique` it is the only probability
measure extending `schwartzWhiteNoiseCyl`. -/
theorem schwartzWhiteNoise_exists :
    ∃ ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ)), IsProbabilityMeasure ν ∧
      Extends ν schwartzWhiteNoiseCyl ∧
      (∀ f, charFunctional ν f = Complex.exp (-((∫ x, f x ^ 2 : ℝ) : ℂ) / 2)) ∧
      (∀ f g, ∫ ω, ω f * ω g ∂ν = ∫ x, f x * g x) ∧ ν ≠ Measure.dirac 0 := by
  obtain ⟨ν, ⟨hprob, hν⟩, -⟩ := schwartzWhiteNoise_exists_unique
  exact ⟨ν, hprob, hν, charFunctional_of_extends_schwartzWhiteNoise hν,
    integral_eval_mul_eval_of_extends_schwartzWhiteNoise hν,
    ne_dirac_of_extends_schwartzWhiteNoise hν⟩

/-- **Negative control (halved covariance).** For every `ν` extending `schwartzWhiteNoiseCyl`
(one exists, `schwartzWhiteNoise_exists_unique`), the two-point function is NOT `(∫ f g)/2`: at
the bump it would force `∫ bump² = 0`, contradicting `l2Form_bump_pos`. -/
theorem not_integral_eval_mul_eval_half {ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ))}
    (hν : Extends ν schwartzWhiteNoiseCyl) :
    ¬ ∀ f g : 𝓢(ℝ, ℝ), ∫ ω, ω f * ω g ∂ν = (∫ x, f x * g x) / 2 := by
  intro h
  have h1 := h bumpSchwartz bumpSchwartz
  rw [integral_eval_mul_eval_of_extends_schwartzWhiteNoise hν] at h1
  have h2 := l2Form_bump_pos
  rw [l2Form_apply] at h2
  linarith

/-- **Negative control (Parseval without `φ₀`).** Dropping the index `0` from Parseval is false:
at the bump it would force `(hermiteSeq bump)₀² = 0`. -/
theorem not_hasSum_hermiteSeq_sq_succ :
    ¬ ∀ f : 𝓢(ℝ, ℝ), HasSum (fun n => (hermiteSeq f).seq (n + 1) ^ 2) (∫ x, f x ^ 2) := by
  intro h
  have h1 := h bumpSchwartz
  have h2 := (hasSum_nat_add_iff' 1).2 (hasSum_hermiteSeq_sq bumpSchwartz)
  have h3 := h1.unique h2
  simp only [Finset.range_one, Finset.sum_singleton] at h3
  have h0 := hermiteSeq_bumpSchwartz_seq_zero_pos
  nlinarith

/-! ### Inline checks -/

#check @hasSum_hermiteSeq_mul
#check @hermiteSeq_injective
#check @Extends.map_dualPullback
#check @schwartzDiagonalGaussian_unique
#check @schwartzWhiteNoise_exists_unique
#check @schwartzWhiteNoise_exists

/-- Instance of Parseval at the bump: `∑ₙ (hermiteSeq bump)ₙ² = ∫ bump²`. -/
example : HasSum (fun n => (hermiteSeq bumpSchwartz).seq n ^ 2) (∫ x, bumpSchwartz x ^ 2) :=
  hasSum_hermiteSeq_sq bumpSchwartz

/-- Instance of the transpose: `(dualPullback ω)(bump) = ω (hermiteSeq bump)`. -/
example (ω : WeakDual ℝ RapidDecrease) : dualPullback ω bumpSchwartz = ω (hermiteSeq bumpSchwartz) :=
  dualPullback_apply ω bumpSchwartz

/-- Instance of the diagonal family at `cₙ = (n+1)²` (variances growing without bound). -/
example : ∃! ν : Measure (WeakDual ℝ 𝓢(ℝ, ℝ)), IsProbabilityMeasure ν ∧
    Extends ν (schwartzDiagGaussian (tempered_weight_sq 1) (weight_sq_nonneg 1)) :=
  schwartzDiagonalGaussian_unique (tempered_weight_sq 1) (weight_sq_nonneg 1)

end PhysProof.HermiteWhiteNoise

namespace PhysProof.HermiteWhiteNoise
assert_pure_kernel hermiteL2_eq
assert_pure_kernel hermiteLp_eq
assert_pure_kernel ofReal_hermiteSeq_seq_eq_inner
assert_pure_kernel inner_toLp_complexify
assert_pure_kernel hasSum_hermiteSeq_mul
assert_pure_kernel hasSum_hermiteSeq_sq
assert_pure_kernel ell2Cov_hermiteSeq
assert_pure_kernel hermiteSeq_injective
assert_pure_kernel weakDualComap
assert_pure_kernel weakDualComap_apply
assert_pure_kernel measurable_weakDualComap
assert_pure_kernel Extends.map_weakDualComap
assert_pure_kernel gaussian_comapLinear
assert_pure_kernel dualPullback
assert_pure_kernel dualPullback_apply
assert_pure_kernel measurable_dualPullback
assert_pure_kernel Extends.map_dualPullback
assert_pure_kernel l2Form
assert_pure_kernel l2Form_eq_inner
assert_pure_kernel l2Form_apply
assert_pure_kernel l2Form_symm
assert_pure_kernel l2Form_nonneg
assert_pure_kernel l2Form_eq_compl₁₂
assert_pure_kernel l2Form_self_pos
assert_pure_kernel schwartzWhiteNoiseCyl
assert_pure_kernel comapLinear_gaussian_ell2Cov
assert_pure_kernel schwartzDiagCov
assert_pure_kernel schwartzDiagCov_apply
assert_pure_kernel schwartzDiagCov_symm
assert_pure_kernel schwartzDiagCov_nonneg
assert_pure_kernel schwartzDiagGaussian
assert_pure_kernel schwartzDiagCov_one
assert_pure_kernel schwartzDiagonalGaussian_exists
assert_pure_kernel schwartzDiagonalGaussian_unique
assert_pure_kernel Extends.map_dualPullback_whiteNoise
assert_pure_kernel schwartzWhiteNoise_exists_unique
assert_pure_kernel eq_map_dualPullback_of_extends
assert_pure_kernel charFunctional_of_extends_schwartzWhiteNoise
assert_pure_kernel map_eval_of_extends_schwartzWhiteNoise
assert_pure_kernel integral_eval_mul_eval_of_extends_schwartzWhiteNoise
assert_pure_kernel isGaussian_of_extends_schwartzWhiteNoise
assert_pure_kernel norm_wienerMap_schwartzWhiteNoise
assert_pure_kernel injective_wienerMap_schwartzWhiteNoise
assert_pure_kernel l2Form_bump_pos
assert_pure_kernel ne_dirac_of_extends_schwartzWhiteNoise
assert_pure_kernel schwartzWhiteNoise_exists
assert_pure_kernel not_integral_eval_mul_eval_half
assert_pure_kernel not_hasSum_hermiteSeq_sq_succ
end PhysProof.HermiteWhiteNoise
