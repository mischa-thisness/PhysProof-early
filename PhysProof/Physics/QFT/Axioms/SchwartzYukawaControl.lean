/- @dashboard
id: schwartz_yukawa_o4_control
label: O(4)-Invariant Schwartz Yukawa 2-Point Control
phase: 3
difficulty: hard
status: done
blocks: os_recon
blockedBy: os_axioms
desc: >
  Pure-kernel O(d) and O(4) Euclidean-invariant, zero-tadpole, rank >= 2 massive free-scalar
  (Yukawa) 2-point Schwinger functional on Schwartz space, linked to its positive-time
  spatial-momentum Laplace representation via 1D improper integration and Fourier inversion,
  satisfying OS reflection positivity, Riemann-Lebesgue clustering, and
  SchwartzOSMassGapHypotheses while strictly violating rank-1 Cauchy-Schwarz equality.
relevance: >
  Supplies the genuine rotationally invariant massive free-scalar 2-point positive control on
  SchwartzSpace4 that neither rank-1 product controls (SchwartzOSTheory, SchwartzPositiveControls)
  nor the axis-split Gaussian kernel (SchwartzMassiveControl, which breaks O(4) time-space
  rotation symmetry) provided.
diffRationale: >
  Combines Schwartz-space Fourier analysis and Plancherel/inversion machinery on general
  finite-dimensional real inner-product spaces with Riemann-Lebesgue cocompact decay, a
  4D-to-(1D x 3D) measure-preserving Fubini factorization, and 1D Laplace-Fourier inversion on
  positive-time Schwartz test functions.
ref: >
  Osterwalder & Schrader, Commun. Math. Phys. 31 (1973) 83-112; Glimm & Jaffe, Quantum Physics
  (2nd ed., Springer 1987) Ch. 6-7
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-11-12
---
# O(4)-Invariant Schwartz Yukawa 2-Point Positive Control

Constructs the momentum-space Yukawa / massive free Euclidean scalar 2-point Schwinger functional
on Schwartz test functions in pure Lean kernel (`0 sorry`, `0` custom axioms), proves full
orthogonal `O(E)` / `O(4)` rotation-reflection invariance and Euclidean translation invariance,
bridges the momentum-space propagator `((2π ‖ξ‖)² + m²)⁻¹` to the positive-time spatial-momentum
Laplace representation via `∫_{0}^{∞} e^{-ω t} cos(p₀ t) dt = ω / (p₀² + ω²)`
and 1D Fourier inversion, inhabits `SchwartzEuclideanTwoPoint` and `SchwartzOSMassGapHypotheses`,
and establishes strict Cauchy-Schwarz inequality (`rank ≥ 2`) both on full `SchwartzSpace4` and on
positive-time test functions.
-/

/- PLAIN
Earlier test models for imaginary-time quantum fields in this library either had no spatial life
at all (rank-one toys where every state is a multiple of one wave) or glued time decay to spatial
bell curves in a way that treated the time axis differently from the three space axes, breaking
four-dimensional rotational symmetry. This file builds the genuine massive free-particle two-point
correlation (the 4D Yukawa propagator) on smooth rapidly-falling test waves by weighting each
four-momentum wave by 1 / (p^2 + m^2), proving it is completely unchanged under any 4D rotation
or shift, decays at large separation, satisfies Osterwalder-Schrader reflection positivity with
exponential mass-gap decay, and genuinely spans multiple independent directions.
confidence: 88
breaks: Calling the 2-point correlation a "free-particle model" covers only the two-point
(single-particle) sector S_1 = 0, S_2 = (-Delta + m^2)^{-1}; Wick-factorized higher n-point
Schwinger functionals and non-Gaussian interactions are not constructed in this file.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6"
  stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="28" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <circle cx="40" cy="40" r="16" stroke="var(--green)" stroke-width="2"/>
  <line x1="8" y1="40" x2="72" y2="40" stroke="var(--text2)"/>
  <line x1="40" y1="8" x2="40" y2="72" stroke="var(--text2)"/>
  <path d="M 42 36 Q 52 20 68 34" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="40" cy="40" r="2.8" fill="var(--green)" stroke="none"/>
</svg>
-/

import Mathlib.Analysis.Distribution.SchwartzSpace.Fourier
import Mathlib.Analysis.Fourier.RiemannLebesgueLemma
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.Util.AssertNoSorry
import PhysProof.Physics.QFT.Axioms.SchwartzMassiveControl
import PhysProof.Util.AssertPureKernel

/-!
# O(4)-Invariant Massive Euclidean Yukawa 2-Point Positive Control on Schwartz Space

## Context and Purpose

Prior positive controls on `SchwartzSpace4` left a structural gap between Euclidean symmetry and
non-degenerate dynamics:
- `integralProductSchwartzTwoPoint` (`SchwartzOSTheory.lean`) and `timeKernelForm`
  (`SchwartzPositiveControls.lean`) are rank-1 models on which Cauchy-Schwarz holds with equality
  everywhere;
- `massiveGaussianSchwartzTwoPoint` (`SchwartzMassiveControl.lean`) has infinite rank and mass-gap
  semigroup decay, but its kernel `exp(-m |x₀ - y₀| - (1/2) ‖x⃗ - y⃗‖²)` splits time from space by
  hand and **violates `O(4)` Euclidean rotation invariance** (proved explicitly below in
  `massiveGaussianKernel_not_o4_invariant`).

This module constructs the canonical **massive free Euclidean scalar (Yukawa) 2-point Schwinger
functional** in pure Lean kernel (`0 sorry`, `0` custom axioms):

$$S_{2,m}(f, g) =
  \operatorname{Re} \int_{E} \frac{\overline{\widehat{f}(\xi)} \, \widehat{g}(\xi)}
    {(2\pi)^2 \|\xi\|^2 + m^2} \, d\xi$$

first on `𝓢(E, ℝ)` for **any** finite-dimensional real inner-product space `E` (giving exact
`O(E)` orthogonal invariance, translation invariance, strict Euclidean positive-definiteness, and
Riemann-Lebesgue cluster decomposition), and then specialized to `Spacetime4 = ℝ⁴`, where:

1. **1D Laplace-Fourier Identity (`integral_Ioi_exp_neg_mul_cos` & `fourierInv_yukawaSlice`)**:
   Elementary improper integration establishes
   `∫ t in Set.Ioi 0, Real.exp (-ω * t) * Real.cos (p₀ * t) = ω / (p₀ ^ 2 + ω ^ 2)` for `ω > 0`,
   hence `𝓕(t ↦ (2ω)⁻¹ e^{-ω |t|})(ξ₀) = ((2π ξ₀)² + ω²)⁻¹` and its 1D Fourier inverse.
2. **Exact Coordinate/Momentum-to-Laplace Bridge (`yukawaForm_timeReflect_eq_laplace`)**:
   Splitting `Spacetime4 ≃ᵐ ℝ × ℝ³` (`measurePreserving_spacetimeSplit`) and applying Fubini on
   each spatial momentum fiber `ξ⃗ ∈ ℝ³` with dispersion `ω_m(ξ⃗) = √((2π)² ‖ξ⃗‖² + m²)` identifies
   `S_{2,m}(θf, g)` on positive-time Schwartz test functions with the spatial-momentum Laplace
   pairing `∫_{ℝ³} (2 ω_m(ξ⃗))⁻¹ Re(conj(ℒ_m f ξ⃗) · ℒ_m g ξ⃗) dξ⃗`.
3. **`SchwartzEuclideanTwoPoint` & `SchwartzOSMassGapHypotheses` Inhabitation**:
   `yukawaSchwartzTwoPoint m hm` (`S₁ = 0`, `S₂ = yukawaForm m`) inhabits
   `SchwartzEuclideanTwoPoint` with full `O(4)` invariance (`yukawaForm_o4_invariant`) and
   satisfies `SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint m hm) m`.
4. **Strict Cauchy-Schwarz (Rank ≥ 2) & Exclusion of All Rank-1 Factorizations**:
   Both `yukawaForm m` on `SchwartzSpace4` and its OS reflection pairing `(f, g) ↦ S_{2,m}(θf, g)`
   on positive-time Schwartz test functions satisfy strict Cauchy-Schwarz inequality (`B(f₁, f₂)² <
   B(f₁, f₁) B(f₂, f₂)`), ruling out every rank-1 product `productTwoPoint L`, every
   `reflectedProductForm L`, and `timeKernelForm`.

## Honest Scope Note

This module constructs and verifies the **2-point** (`S₁ = 0`, `S₂`) Euclidean massive free-scalar
control on `SchwartzSpace4` (and `𝓢(E, ℝ)`), in compliance with `DIRECTIVES.md` ("Schwartz OS
prototype: controls before more generic lemmas": no generic lemmas about `OSPreHilbert` or
`osTimeTranslate` for arbitrary `B` are added). Extending `S₂` via Wick's theorem to an all-orders
Gaussian Schwinger family `S_n` across `n : ℕ` and constructing non-Gaussian interacting theories
remain separate higher-order tasks.
-/

set_option autoImplicit false

noncomputable section

open MeasureTheory Filter Topology Complex
open scoped SchwartzMap FourierTransform RealInnerProductSpace BigOperators

namespace PhysProof.Physics.QFT.Axioms

/-! ## 1. General O(E)-Invariant Fourier-Yukawa Functional on `𝓢(E, ℝ)` -/

section GeneralInnerProduct

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- Complexification `f ↦ (x ↦ (f x : ℂ))` as a continuous `ℝ`-linear map
`𝓢(E, ℝ) →L[ℝ] 𝓢(E, ℂ)`. -/
def schwartzComplexify : 𝓢(E, ℝ) →L[ℝ] 𝓢(E, ℂ) :=
  SchwartzMap.postcompCLM (𝕜 := ℝ) Complex.ofRealCLM

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
@[simp] theorem schwartzComplexify_apply (f : 𝓢(E, ℝ)) (x : E) :
    schwartzComplexify f x = (f x : ℂ) := rfl

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
theorem schwartzComplexify_injective :
    Function.Injective (schwartzComplexify (E := E)) := by
  intro f g h
  ext x
  have hx := congrArg (fun u : 𝓢(E, ℂ) => (u x).re) h
  simpa [schwartzComplexify_apply] using hx

/-- Real-linear Fourier transform `f ↦ 𝓕(complexify f)` on real-valued Schwartz space
`𝓢(E, ℝ) →L[ℝ] 𝓢(E, ℂ)`. -/
def schwartzFourierReal : 𝓢(E, ℝ) →L[ℝ] 𝓢(E, ℂ) :=
  (SchwartzMap.fourierTransformCLM ℝ).comp schwartzComplexify

@[simp] theorem schwartzFourierReal_apply (f : 𝓢(E, ℝ)) :
    schwartzFourierReal f = 𝓕 (schwartzComplexify f) := rfl

theorem schwartzFourierReal_apply_eq_integral (f : 𝓢(E, ℝ)) (ξ : E) :
    schwartzFourierReal f ξ = ∫ x : E, 𝐞 (-⟪x, ξ⟫) • (f x : ℂ) := by
  rw [schwartzFourierReal_apply, SchwartzMap.fourier_coe, Real.fourier_eq]
  rfl

/-- Fourier inversion makes `schwartzFourierReal` injective on `𝓢(E, ℝ)`. -/
theorem schwartzFourierReal_injective :
    Function.Injective (schwartzFourierReal (E := E)) := by
  intro f g h
  apply schwartzComplexify_injective
  have hinv := congrArg (𝓕⁻ : 𝓢(E, ℂ) → 𝓢(E, ℂ)) h
  simpa [schwartzFourierReal_apply, FourierTransform.fourierInv_fourier_eq] using hinv

/-- Pullback of a real Schwartz function on `E` along an orthogonal transformation
`R : E ≃ₗᵢ[ℝ] E`. -/
def schwartzOrthogonalPullback (R : E ≃ₗᵢ[ℝ] E) : 𝓢(E, ℝ) →L[ℝ] 𝓢(E, ℝ) :=
  SchwartzMap.compCLMOfContinuousLinearEquiv ℝ R.toContinuousLinearEquiv

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
@[simp] theorem schwartzOrthogonalPullback_apply (R : E ≃ₗᵢ[ℝ] E) (f : 𝓢(E, ℝ)) (x : E) :
    schwartzOrthogonalPullback R f x = f (R x) := rfl

/-- Orthogonal equivariance of `schwartzFourierReal`:
`𝓕(f ∘ R)(ξ) = (𝓕 f)(R ξ)` for every `R : E ≃ₗᵢ[ℝ] E`. -/
theorem schwartzFourierReal_orthogonal (R : E ≃ₗᵢ[ℝ] E) (f : 𝓢(E, ℝ)) (ξ : E) :
    schwartzFourierReal (schwartzOrthogonalPullback R f) ξ = schwartzFourierReal f (R ξ) := by
  have hcomp : (schwartzComplexify (schwartzOrthogonalPullback R f) : E → ℂ) =
      (schwartzComplexify f : E → ℂ) ∘ R := by
    ext x
    rfl
  rw [schwartzFourierReal_apply, SchwartzMap.fourier_coe, hcomp,
    Real.fourier_comp_linearIsometry R, ← SchwartzMap.fourier_coe, schwartzFourierReal_apply]

/-- Translation phase law for `schwartzFourierReal`: shifting `f` by `a` (`x ↦ f(x - a)`)
multiplies its Fourier transform at `ξ` by `𝐞 (-⟪a, ξ⟫)`. -/
theorem schwartzFourierReal_compSubConst (a : E) (f : 𝓢(E, ℝ)) (ξ : E) :
    schwartzFourierReal (SchwartzMap.compSubConstCLM ℝ a f) ξ =
      𝐞 (-⟪a, ξ⟫) • schwartzFourierReal f ξ := by
  rw [schwartzFourierReal_apply_eq_integral, schwartzFourierReal_apply_eq_integral]
  have hsub := integral_sub_right_eq_self (μ := (volume : Measure E))
    (fun u : E => 𝐞 (-⟪u + a, ξ⟫) • (f u : ℂ)) a
  have hcongr : (∫ x : E, 𝐞 (-⟪x, ξ⟫) • ((SchwartzMap.compSubConstCLM ℝ a f) x : ℂ)) =
      ∫ x : E, 𝐞 (-⟪(x - a) + a, ξ⟫) • (f (x - a) : ℂ) := by
    congr 1 with x
    simp [SchwartzMap.compSubConstCLM_apply]
  rw [hcongr, hsub]
  simp only [Circle.smul_def, smul_eq_mul, ← integral_const_mul]
  congr 1 with u
  rw [inner_add_left, neg_add, AddChar.map_add_eq_mul, Circle.coe_mul]
  ring

/-- Momentum-space Yukawa / massive Klein-Gordon multiplier `((2π)² ‖ξ‖² + m²)⁻¹` on `E`. -/
def yukawaMultiplier (m : ℝ) (ξ : E) : ℝ :=
  ((2 * Real.pi) ^ 2 * ‖ξ‖ ^ 2 + m ^ 2)⁻¹

omit [InnerProductSpace ℝ E] [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
theorem yukawaMultiplier_pos {m : ℝ} (hm : 0 < m) (ξ : E) :
    0 < yukawaMultiplier m ξ := by
  unfold yukawaMultiplier
  positivity

omit [InnerProductSpace ℝ E] [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
theorem yukawaMultiplier_nonneg (m : ℝ) (ξ : E) :
    0 ≤ yukawaMultiplier m ξ := by
  unfold yukawaMultiplier
  positivity

omit [InnerProductSpace ℝ E] [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
theorem yukawaMultiplier_le_inv_sq {m : ℝ} (hm : 0 < m) (ξ : E) :
    yukawaMultiplier m ξ ≤ (m ^ 2)⁻¹ := by
  unfold yukawaMultiplier
  exact inv_anti₀ (sq_pos_of_pos hm) (le_add_of_nonneg_left (by positivity))

omit [InnerProductSpace ℝ E] [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
theorem yukawaMultiplier_continuous {m : ℝ} (hm : 0 < m) :
    Continuous (yukawaMultiplier m : E → ℝ) := by
  unfold yukawaMultiplier
  refine Continuous.inv₀ ?_ (fun ξ => by positivity)
  exact ((continuous_const.mul (continuous_norm.pow 2)).add continuous_const)

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
@[simp] theorem yukawaMultiplier_orthogonal (m : ℝ) (R : E ≃ₗᵢ[ℝ] E) (ξ : E) :
    yukawaMultiplier m (R ξ) = yukawaMultiplier m ξ := by
  simp [yukawaMultiplier, R.norm_map]

/-- Complex momentum-space integrand `conj(𝓕 f ξ) * 𝓕 g ξ * ((2π)² ‖ξ‖² + m²)⁻¹`. -/
def yukawaIntegrand (m : ℝ) (f g : 𝓢(E, ℝ)) (ξ : E) : ℂ :=
  starRingEnd ℂ (schwartzFourierReal f ξ) * schwartzFourierReal g ξ * (yukawaMultiplier m ξ : ℂ)

theorem norm_yukawaIntegrand_le {m : ℝ} (hm : 0 < m) (f g : 𝓢(E, ℝ)) (ξ : E) :
    ‖yukawaIntegrand m f g ξ‖ ≤
      ‖schwartzFourierReal f ξ‖ * (‖(schwartzComplexify g).toLp 1‖ * (m ^ 2)⁻¹) := by
  unfold yukawaIntegrand
  rw [norm_mul, norm_mul, RCLike.norm_conj, Complex.norm_real,
    Real.norm_of_nonneg (yukawaMultiplier_nonneg m ξ), mul_assoc]
  exact mul_le_mul_of_nonneg_left
    (mul_le_mul (SchwartzMap.norm_fourier_apply_le_toLp_one (schwartzComplexify g) ξ)
      (yukawaMultiplier_le_inv_sq hm ξ) (yukawaMultiplier_nonneg m ξ) (norm_nonneg _))
    (norm_nonneg _)

theorem integrable_yukawaIntegrand {m : ℝ} (hm : 0 < m) (f g : 𝓢(E, ℝ)) :
    Integrable (yukawaIntegrand m f g) := by
  have hdom : Integrable (fun ξ : E =>
      ‖schwartzFourierReal f ξ‖ * (‖(schwartzComplexify g).toLp 1‖ * (m ^ 2)⁻¹)) :=
    (schwartzFourierReal f).integrable.norm.mul_const _
  refine hdom.mono' ?_ (Eventually.of_forall (norm_yukawaIntegrand_le hm f g))
  unfold yukawaIntegrand
  refine (((Complex.continuous_conj.comp (schwartzFourierReal f).continuous).mul
    (schwartzFourierReal g).continuous).mul
    (Complex.continuous_ofReal.comp (yukawaMultiplier_continuous hm))).aestronglyMeasurable

/-- Raw pairing `S_{2,m}(f, g) = Re ∫_E conj(𝓕 f ξ) * 𝓕 g ξ * ((2π)² ‖ξ‖² + m²)⁻¹ dξ`. -/
def yukawaPairingGeneral (m : ℝ) (f g : 𝓢(E, ℝ)) : ℝ :=
  (∫ ξ : E, yukawaIntegrand m f g ξ).re

/-- Bilinear massive Euclidean Yukawa 2-point form on `𝓢(E, ℝ)` for `m > 0`.
(For `m ≤ 0`, we still obtain a linear map via Bochner's default zero integral when needed,
while `integrable_yukawaIntegrand` supplies linearity unconditionally for `0 < m`.) -/
def yukawaFormGeneral (m : ℝ) (hm : 0 < m) : 𝓢(E, ℝ) →ₗ[ℝ] 𝓢(E, ℝ) →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ (yukawaPairingGeneral m)
    (fun f₁ f₂ g => by
      unfold yukawaPairingGeneral
      have hcongr : yukawaIntegrand m (f₁ + f₂) g =
          fun ξ => yukawaIntegrand m f₁ g ξ + yukawaIntegrand m f₂ g ξ := by
        ext ξ
        simp [yukawaIntegrand, map_add, add_mul]
      rw [hcongr, integral_add (integrable_yukawaIntegrand hm f₁ g)
        (integrable_yukawaIntegrand hm f₂ g), Complex.add_re])
    (fun c f g => by
      unfold yukawaPairingGeneral
      have hcongr : yukawaIntegrand m (c • f) g =
          fun ξ => (c : ℂ) * yukawaIntegrand m f g ξ := by
        ext ξ
        simp only [yukawaIntegrand, map_smul, smul_apply, Complex.real_smul,
          map_mul, Complex.conj_ofReal]
        ring
      rw [hcongr, integral_const_mul, smul_eq_mul, Complex.mul_re, Complex.ofReal_re,
        Complex.ofReal_im, zero_mul, sub_zero])
    (fun f g₁ g₂ => by
      unfold yukawaPairingGeneral
      have hcongr : yukawaIntegrand m f (g₁ + g₂) =
          fun ξ => yukawaIntegrand m f g₁ ξ + yukawaIntegrand m f g₂ ξ := by
        ext ξ
        simp [yukawaIntegrand, map_add, mul_add, add_mul]
      rw [hcongr, integral_add (integrable_yukawaIntegrand hm f g₁)
        (integrable_yukawaIntegrand hm f g₂), Complex.add_re])
    (fun c f g => by
      unfold yukawaPairingGeneral
      have hcongr : yukawaIntegrand m f (c • g) =
          fun ξ => (c : ℂ) * yukawaIntegrand m f g ξ := by
        ext ξ
        simp only [yukawaIntegrand, map_smul, smul_apply, Complex.real_smul]
        ring
      rw [hcongr, integral_const_mul, smul_eq_mul, Complex.mul_re, Complex.ofReal_re,
        Complex.ofReal_im, zero_mul, sub_zero])

@[simp] theorem yukawaFormGeneral_apply {m : ℝ} (hm : 0 < m) (f g : 𝓢(E, ℝ)) :
    yukawaFormGeneral m hm f g = (∫ ξ : E, yukawaIntegrand m f g ξ).re := rfl

/-- Exchange symmetry `S_{2,m}(f, g) = S_{2,m}(g, f)`. -/
theorem yukawaFormGeneral_symm {m : ℝ} (hm : 0 < m) (f g : 𝓢(E, ℝ)) :
    yukawaFormGeneral m hm f g = yukawaFormGeneral m hm g f := by
  simp only [yukawaFormGeneral_apply]
  have hconj : (∫ ξ : E, yukawaIntegrand m f g ξ) =
      starRingEnd ℂ (∫ ξ : E, yukawaIntegrand m g f ξ) := by
    rw [← integral_conj]
    congr 1 with ξ
    unfold yukawaIntegrand
    rw [map_mul, map_mul, Complex.conj_conj, Complex.conj_ofReal]
    ring
  rw [hconj, Complex.conj_re]

/-- Pointwise `L¹` bound `|S_{2,m}(f, g)| ≤ (∫ ‖𝓕 f‖) * m⁻² * ‖(complexify g).toLp 1‖`. -/
theorem abs_yukawaFormGeneral_le {m : ℝ} (hm : 0 < m) (f g : 𝓢(E, ℝ)) :
    |yukawaFormGeneral m hm f g| ≤
      ((∫ ξ : E, ‖schwartzFourierReal f ξ‖) * (m ^ 2)⁻¹) *
        ‖(schwartzComplexify g).toLp 1‖ := by
  rw [yukawaFormGeneral_apply]
  set N : ℝ := ‖(schwartzComplexify g).toLp 1‖
  have hbound : ∀ ξ : E, ‖yukawaIntegrand m f g ξ‖ ≤ ‖schwartzFourierReal f ξ‖ * (N * (m ^ 2)⁻¹) :=
    norm_yukawaIntegrand_le hm f g
  calc |(∫ ξ : E, yukawaIntegrand m f g ξ).re|
      ≤ ‖∫ ξ : E, yukawaIntegrand m f g ξ‖ := Complex.abs_re_le_norm _
    _ ≤ ∫ ξ : E, ‖yukawaIntegrand m f g ξ‖ := norm_integral_le_integral_norm _
    _ ≤ ∫ ξ : E, ‖schwartzFourierReal f ξ‖ * (N * (m ^ 2)⁻¹) :=
        integral_mono (integrable_yukawaIntegrand hm f g).norm
          ((schwartzFourierReal f).integrable.norm.mul_const (N * (m ^ 2)⁻¹))
          hbound
    _ = ((∫ ξ : E, ‖schwartzFourierReal f ξ‖) * (m ^ 2)⁻¹) * N := by
        rw [integral_mul_const]
        ring

/-- Separate Schwartz continuity of `yukawaFormGeneral` in its second argument. -/
theorem yukawaFormGeneral_continuous_right {m : ℝ} (hm : 0 < m) (f : 𝓢(E, ℝ)) :
    Continuous (fun g : 𝓢(E, ℝ) => yukawaFormGeneral m hm f g) := by
  let L : 𝓢(E, ℝ) →L[ℝ] Lp ℂ 1 (volume : Measure E) :=
    (SchwartzMap.toLpCLM ℝ ℂ 1 (volume : Measure E)).comp schwartzComplexify
  let C : ℝ := (∫ ξ : E, ‖schwartzFourierReal f ξ‖) * (m ^ 2)⁻¹
  rw [continuous_iff_continuousAt]
  intro g₀
  rw [ContinuousAt, tendsto_iff_dist_tendsto_zero]
  have hL : Tendsto (fun g : 𝓢(E, ℝ) => C * dist (L g) (L g₀)) (𝓝 g₀) (𝓝 0) := by
    simpa [mul_zero] using
      (tendsto_iff_dist_tendsto_zero.mp (L.continuous.continuousAt (x := g₀))).const_mul C
  refine squeeze_zero (fun _ => dist_nonneg) (fun g => ?_) hL
  rw [Real.dist_eq, ← map_sub, dist_eq_norm, ← map_sub]
  exact abs_yukawaFormGeneral_le hm f (g - g₀)

/-- Separate Schwartz continuity of `yukawaFormGeneral` in its first argument. -/
theorem yukawaFormGeneral_continuous_left {m : ℝ} (hm : 0 < m) (g : 𝓢(E, ℝ)) :
    Continuous (fun f : 𝓢(E, ℝ) => yukawaFormGeneral m hm f g) := by
  have heq : (fun f : 𝓢(E, ℝ) => yukawaFormGeneral m hm f g) =
      fun f : 𝓢(E, ℝ) => yukawaFormGeneral m hm g f := by
    ext f
    exact yukawaFormGeneral_symm hm f g
  rw [heq]
  exact yukawaFormGeneral_continuous_right hm g

/-- Diagonal identity `S_{2,m}(f, f) = ∫_E ‖𝓕 f ξ‖² * ((2π)² ‖ξ‖² + m²)⁻¹ dξ`. -/
theorem yukawaFormGeneral_self_eq {m : ℝ} (hm : 0 < m) (f : 𝓢(E, ℝ)) :
    yukawaFormGeneral m hm f f =
      ∫ ξ : E, ‖schwartzFourierReal f ξ‖ ^ 2 * yukawaMultiplier m ξ := by
  rw [yukawaFormGeneral_apply]
  have hreal : ∀ ξ : E, yukawaIntegrand m f f ξ =
      ((‖schwartzFourierReal f ξ‖ ^ 2 * yukawaMultiplier m ξ : ℝ) : ℂ) := by
    intro ξ
    unfold yukawaIntegrand
    rw [mul_comm (starRingEnd ℂ _), Complex.mul_conj, Complex.normSq_eq_norm_sq,
      ← Complex.ofReal_mul]
  simp_rw [hreal]
  rw [integral_complex_ofReal, Complex.ofReal_re]

/-- Non-negativity `0 ≤ S_{2,m}(f, f)` on all of `𝓢(E, ℝ)`. -/
theorem yukawaFormGeneral_self_nonneg {m : ℝ} (hm : 0 < m) (f : 𝓢(E, ℝ)) :
    0 ≤ yukawaFormGeneral m hm f f := by
  rw [yukawaFormGeneral_self_eq hm]
  exact integral_nonneg fun ξ => mul_nonneg (sq_nonneg _) (yukawaMultiplier_nonneg m ξ)

/-- **Strict Euclidean Positive-Definiteness**: For any nonzero `f : 𝓢(E, ℝ)`,
`0 < S_{2,m}(f, f)`. -/
theorem yukawaFormGeneral_self_pos_of_ne_zero {m : ℝ} (hm : 0 < m) {f : 𝓢(E, ℝ)} (hf : f ≠ 0) :
    0 < yukawaFormGeneral m hm f f := by
  rw [yukawaFormGeneral_self_eq hm]
  have hFne : schwartzFourierReal f ≠ 0 := fun h =>
    hf (schwartzFourierReal_injective (by simpa using h))
  have hex : ∃ ξ₀ : E, schwartzFourierReal f ξ₀ ≠ 0 := by
    by_contra hall
    push Not at hall
    apply hFne
    ext ξ
    exact hall ξ
  obtain ⟨ξ₀, hξ₀⟩ := hex
  have hcont : Continuous (fun ξ : E => ‖schwartzFourierReal f ξ‖ ^ 2 * yukawaMultiplier m ξ) :=
    ((continuous_norm.comp (schwartzFourierReal f).continuous).pow 2).mul
      (yukawaMultiplier_continuous hm)
  have hint : Integrable (fun ξ : E => ‖schwartzFourierReal f ξ‖ ^ 2 * yukawaMultiplier m ξ) := by
    have hc := integrable_yukawaIntegrand hm f f
    have heq : (fun ξ : E => ‖schwartzFourierReal f ξ‖ ^ 2 * yukawaMultiplier m ξ) =
        fun ξ : E => (yukawaIntegrand m f f ξ).re := by
      ext ξ
      unfold yukawaIntegrand
      rw [mul_comm (starRingEnd ℂ _), Complex.mul_conj, Complex.normSq_eq_norm_sq,
        ← Complex.ofReal_mul, Complex.ofReal_re]
    rw [heq]
    exact Complex.reCLM.integrable_comp hc
  refine integral_pos_of_integrable_nonneg_ne_zero hcont hint
    (fun ξ => mul_nonneg (sq_nonneg _) (yukawaMultiplier_nonneg m ξ)) (x := ξ₀) ?_
  exact mul_ne_zero (pow_ne_zero 2 (norm_ne_zero_iff.mpr hξ₀)) (yukawaMultiplier_pos hm ξ₀).ne'

theorem yukawaFormGeneral_self_eq_zero_iff {m : ℝ} (hm : 0 < m) (f : 𝓢(E, ℝ)) :
    yukawaFormGeneral m hm f f = 0 ↔ f = 0 := by
  refine ⟨fun h => ?_, fun h => by simp [h]⟩
  by_contra hne
  exact (yukawaFormGeneral_self_pos_of_ne_zero hm hne).ne' h

/-- **Exact `O(E)` Orthogonal Invariance**: For every linear isometry equivalence
`R : E ≃ₗᵢ[ℝ] E` (any rotation or reflection of `E`),
`S_{2,m}(f ∘ R, g ∘ R) = S_{2,m}(f, g)`. -/
theorem yukawaFormGeneral_orthogonal_invariant {m : ℝ} (hm : 0 < m)
    (R : E ≃ₗᵢ[ℝ] E) (f g : 𝓢(E, ℝ)) :
    yukawaFormGeneral m hm (schwartzOrthogonalPullback R f) (schwartzOrthogonalPullback R g) =
      yukawaFormGeneral m hm f g := by
  simp only [yukawaFormGeneral_apply]
  congr 1
  have hcongr : yukawaIntegrand m (schwartzOrthogonalPullback R f)
      (schwartzOrthogonalPullback R g) = fun ξ => yukawaIntegrand m f g (R ξ) := by
    ext ξ
    unfold yukawaIntegrand
    rw [schwartzFourierReal_orthogonal, schwartzFourierReal_orthogonal,
      yukawaMultiplier_orthogonal]
  rw [hcongr]
  exact R.measurePreserving.integral_comp R.toHomeomorph.measurableEmbedding (yukawaIntegrand m f g)

/-- **Exact Euclidean Translation Invariance**: Shifting both `f` and `g` by `a ∈ E` preserves
`S_{2,m}` identically (`conj(e^{-2πi ⟨a, ξ⟩}) * e^{-2πi ⟨a, ξ⟩} = 1`). -/
theorem yukawaFormGeneral_translate_invariant {m : ℝ} (hm : 0 < m)
    (a : E) (f g : 𝓢(E, ℝ)) :
    yukawaFormGeneral m hm (SchwartzMap.compSubConstCLM ℝ a f)
      (SchwartzMap.compSubConstCLM ℝ a g) = yukawaFormGeneral m hm f g := by
  simp only [yukawaFormGeneral_apply]
  congr 1
  congr 1 with ξ
  unfold yukawaIntegrand
  rw [schwartzFourierReal_compSubConst, schwartzFourierReal_compSubConst]
  simp only [Circle.smul_def, smul_eq_mul, map_mul]
  have hunit : starRingEnd ℂ (𝐞 (-⟪a, ξ⟫) : ℂ) * (𝐞 (-⟪a, ξ⟫) : ℂ) = 1 := by
    rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq, Circle.norm_coe, one_pow,
      Complex.ofReal_one]
  calc (starRingEnd ℂ (𝐞 (-⟪a, ξ⟫) : ℂ) * starRingEnd ℂ (schwartzFourierReal f ξ)) *
        ((𝐞 (-⟪a, ξ⟫) : ℂ) * schwartzFourierReal g ξ) * (yukawaMultiplier m ξ : ℂ)
      = (starRingEnd ℂ (𝐞 (-⟪a, ξ⟫) : ℂ) * (𝐞 (-⟪a, ξ⟫) : ℂ)) *
          (starRingEnd ℂ (schwartzFourierReal f ξ) * schwartzFourierReal g ξ *
            (yukawaMultiplier m ξ : ℂ)) := by ring
    _ = starRingEnd ℂ (schwartzFourierReal f ξ) * schwartzFourierReal g ξ *
          (yukawaMultiplier m ξ : ℂ) := by rw [hunit, one_mul]

/-- **Relative Cluster Decomposition via Riemann-Lebesgue**: Shifting *only* `g` by `a ∈ E` sends
`S_{2,m}(f, τ_a g) → 0` along `Bornology.cobounded E`. -/
theorem yukawaFormGeneral_cluster {m : ℝ} (hm : 0 < m) (f g : 𝓢(E, ℝ)) :
    Tendsto (fun a : E => yukawaFormGeneral m hm f (SchwartzMap.compSubConstCLM ℝ a g))
      (Bornology.cobounded E) (𝓝 0) := by
  have heq : (fun a : E => yukawaFormGeneral m hm f (SchwartzMap.compSubConstCLM ℝ a g)) =
      fun a : E => (∫ ξ : E, 𝐞 (-⟪ξ, a⟫) • yukawaIntegrand m f g ξ).re := by
    ext a
    rw [yukawaFormGeneral_apply]
    congr 2 with ξ
    unfold yukawaIntegrand
    rw [schwartzFourierReal_compSubConst, real_inner_comm a ξ]
    simp only [Circle.smul_def, smul_eq_mul]
    ring
  rw [heq, Metric.cobounded_eq_cocompact]
  have hrl := tendsto_integral_exp_inner_smul_cocompact (yukawaIntegrand m f g)
  have hre := (Complex.continuous_re.tendsto (0 : ℂ)).comp hrl
  simpa [Function.comp_def] using hre

end GeneralInnerProduct

/-! ## 2. 1D Laplace-Fourier Identity and Fourier Inversion of `e^{-ω |t|}` -/

/-- **1D Laplace-Cosine Improper Integral**:
For every `ω > 0` and real frequency `p₀ : ℝ`,
`∫_{0}^{∞} e^{-ω t} cos(p₀ t) dt = ω / (p₀² + ω²)`. -/
theorem integral_Ioi_exp_neg_mul_cos {ω : ℝ} (hω : 0 < ω) (p₀ : ℝ) :
    (∫ t : ℝ in Set.Ioi (0 : ℝ), Real.exp (-ω * t) * Real.cos (p₀ * t)) =
      ω / (p₀ ^ 2 + ω ^ 2) := by
  let a : ℂ := -(ω : ℂ) - (p₀ : ℂ) * Complex.I
  have ha_re : a.re < 0 := by
    simp [a, hω]
  have hint : IntegrableOn (fun t : ℝ => Complex.exp (a * (t : ℂ))) (Set.Ioi (0 : ℝ)) :=
    integrableOn_exp_mul_complex_Ioi ha_re 0
  have hval := integral_exp_mul_complex_Ioi ha_re 0
  have hre : (∫ t : ℝ in Set.Ioi (0 : ℝ), (Complex.exp (a * (t : ℂ))).re) =
      ((-1 : ℂ) / a).re := by
    refine (integral_re hint).trans ?_
    rw [hval, RCLike.re_to_complex, Complex.ofReal_zero, mul_zero, Complex.exp_zero]
  have hpt : ∀ t : ℝ, (Complex.exp (a * (t : ℂ))).re = Real.exp (-ω * t) * Real.cos (p₀ * t) := by
    intro t
    have hexp : a * (t : ℂ) = ((-ω * t : ℝ) : ℂ) + ((-p₀ * t : ℝ) : ℂ) * Complex.I := by
      simp only [a, Complex.ofReal_mul, Complex.ofReal_neg]
      ring
    rw [hexp, Complex.exp_add_mul_I, ← Complex.ofReal_exp, ← Complex.ofReal_cos,
      ← Complex.ofReal_sin, Complex.mul_re, Complex.add_re, Complex.mul_re,
      Complex.add_im, Complex.mul_im]
    simp only [Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im,
      mul_zero, add_zero, zero_mul, sub_zero, zero_add]
    rw [show -p₀ * t = -(p₀ * t) by ring, Real.cos_neg]
  simp_rw [hpt] at hre
  rw [hre]
  have hdiv : (-1 : ℂ) / a = ((ω / (p₀ ^ 2 + ω ^ 2) : ℝ) : ℂ) -
      ((p₀ / (p₀ ^ 2 + ω ^ 2) : ℝ) : ℂ) * Complex.I := by
    have ha_ne : a ≠ 0 := by
      intro h0
      have := congrArg Complex.re h0
      simp [a] at this
      linarith
    have hden : (p₀ : ℂ) ^ 2 + (ω : ℂ) ^ 2 ≠ 0 := by
      exact_mod_cast (by positivity : p₀ ^ 2 + ω ^ 2 ≠ 0)
    rw [div_eq_iff ha_ne]
    push_cast
    dsimp [a]
    field_simp [hden]
    ring_nf
    rw [Complex.I_sq]
    ring
  rw [hdiv, Complex.sub_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_re,
    Complex.ofReal_im, Complex.I_re, Complex.I_im]
  ring

/-- Two-sided complex 1D Fourier integral of `(2ω)⁻¹ e^{-ω |t|}`:
`𝓕(t ↦ (2ω)⁻¹ e^{-ω |t|})(ξ₀) = ((2π ξ₀)² + ω²)⁻¹`. -/
theorem fourier_exp_neg_abs {ω : ℝ} (hω : 0 < ω) (ξ₀ : ℝ) :
    𝓕 (fun t : ℝ => (((2 * ω)⁻¹ : ℝ) : ℂ) * Complex.ofReal (Real.exp (-ω * |t|))) ξ₀ =
      ((((2 * Real.pi * ξ₀) ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ) := by
  let p₀ : ℝ := 2 * Real.pi * ξ₀
  let ap : ℂ := -(ω : ℂ) - (p₀ : ℂ) * Complex.I
  let am : ℂ := (ω : ℂ) - (p₀ : ℂ) * Complex.I
  have hap : ap.re < 0 := by simp [ap, hω]
  have ham : 0 < am.re := by simp [am, hω]
  rw [Real.fourier_real_eq_integral_exp_smul]
  have hsmul : (fun v : ℝ =>
      Complex.exp (↑(-2 * Real.pi * v * ξ₀) * Complex.I) •
        ((((2 * ω)⁻¹ : ℝ) : ℂ) * Complex.ofReal (Real.exp (-ω * |v|)))) =
      fun v : ℝ => (((2 * ω)⁻¹ : ℝ) : ℂ) *
        (Complex.exp (↑(-2 * Real.pi * v * ξ₀) * Complex.I) *
          Complex.ofReal (Real.exp (-ω * |v|))) := by
    ext v
    simp [smul_eq_mul, mul_left_comm]
  rw [hsmul, integral_const_mul]
  let g : ℝ → ℂ := fun v =>
    Complex.exp (↑(-2 * Real.pi * v * ξ₀) * Complex.I) * Complex.ofReal (Real.exp (-ω * |v|))
  have hg_Ioi : Set.EqOn g (fun v : ℝ => Complex.exp (ap * (v : ℂ))) (Set.Ioi 0) := by
    intro v hv
    dsimp [g, ap, p₀]
    rw [abs_of_pos hv, Complex.ofReal_exp, ← Complex.exp_add]
    congr 1
    push_cast
    ring
  have hg_Iic : Set.EqOn g (fun v : ℝ => Complex.exp (am * (v : ℂ))) (Set.Iic 0) := by
    intro v hv
    dsimp [g, am, p₀]
    rw [abs_of_nonpos hv, Complex.ofReal_exp, ← Complex.exp_add]
    congr 1
    push_cast
    ring
  have hint_Ioi : IntegrableOn g (Set.Ioi 0) :=
    (integrableOn_exp_mul_complex_Ioi hap 0).congr_fun hg_Ioi.symm measurableSet_Ioi
  have hint_Iic : IntegrableOn g (Set.Iic 0) :=
    (integrableOn_exp_mul_complex_Iic ham 0).congr_fun hg_Iic.symm measurableSet_Iic
  change (((2 * ω)⁻¹ : ℝ) : ℂ) * (∫ v : ℝ, g v) = (((p₀ ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ)
  rw [← setIntegral_univ, ← Set.Iic_union_Ioi (a := (0 : ℝ)),
    setIntegral_union (Set.Iic_disjoint_Ioi le_rfl) measurableSet_Ioi hint_Iic hint_Ioi,
    setIntegral_congr_fun measurableSet_Iic hg_Iic,
    setIntegral_congr_fun measurableSet_Ioi hg_Ioi,
    integral_exp_mul_complex_Iic ham 0, integral_exp_mul_complex_Ioi hap 0]
  simp only [Complex.ofReal_zero, mul_zero, Complex.exp_zero]
  have hap_ne : ap ≠ 0 := fun h => by have := congrArg Complex.re h; simp [ap] at this; linarith
  have ham_ne : am ≠ 0 := fun h => by have := congrArg Complex.re h; simp [am] at this; linarith
  have hω_ne : (ω : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hω.ne'
  have hden : (p₀ : ℂ) ^ 2 + (ω : ℂ) ^ 2 ≠ 0 := by
    exact_mod_cast (by positivity : p₀ ^ 2 + ω ^ 2 ≠ 0)
  push_cast
  field_simp [hap_ne, ham_ne, hω_ne, hden]
  dsimp [ap, am]
  ring_nf
  rw [Complex.I_sq]
  ring

theorem integrable_exp_neg_abs {ω : ℝ} (hω : 0 < ω) :
    Integrable (fun t : ℝ => (((2 * ω)⁻¹ : ℝ) : ℂ) * Complex.ofReal (Real.exp (-ω * |t|))) := by
  have hint_real : Integrable (fun t : ℝ => Real.exp (-ω * |t|)) := by
    rw [← integrableOn_univ, ← Set.Iic_union_Ioi (a := (0 : ℝ)), integrableOn_union]
    refine ⟨?_, ?_⟩
    · refine (integrableOn_exp_mul_Iic hω 0).congr_fun (fun t ht => ?_) measurableSet_Iic
      dsimp
      rw [abs_of_nonpos ht]
      congr 1
      ring
    · refine (integrableOn_exp_mul_Ioi (neg_lt_zero.mpr hω) 0).congr_fun
        (fun t ht => ?_) measurableSet_Ioi
      dsimp
      rw [abs_of_pos ht]
  exact (Complex.ofRealCLM.integrable_comp hint_real).const_mul _

theorem integrable_yukawaSliceMultiplier {ω : ℝ} (hω : 0 < ω) :
    Integrable (fun ξ₀ : ℝ => (((2 * Real.pi * ξ₀) ^ 2 + ω ^ 2)⁻¹ : ℝ)) := by
  have hb : (2 * Real.pi / ω) ≠ 0 := div_ne_zero (by positivity) hω.ne'
  have hbase := (integrable_inv_one_add_mul_sq hb).const_mul ((ω ^ 2)⁻¹)
  refine hbase.congr (Eventually.of_forall fun ξ₀ => ?_)
  dsimp
  have hω2 : ω ^ 2 ≠ 0 := pow_ne_zero 2 hω.ne'
  field_simp [hω2]
  ring

/-- **1D Fourier Inversion of the Massive Slice Propagator**:
For `ω > 0` and any `u : ℝ`,
`∫ ξ₀ : ℝ, 𝐞(ξ₀ * u) • (((2π ξ₀)² + ω²)⁻¹ : ℂ) = (2ω)⁻¹ e^{-ω |u|}`. -/
theorem fourierInv_yukawaSlice {ω : ℝ} (hω : 0 < ω) (u : ℝ) :
    (∫ ξ₀ : ℝ, 𝐞 (ξ₀ * u) • ((((2 * Real.pi * ξ₀) ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ)) =
      (((2 * ω)⁻¹ : ℝ) : ℂ) * Complex.ofReal (Real.exp (-ω * |u|)) := by
  let k : ℝ → ℂ := fun t => (((2 * ω)⁻¹ : ℝ) : ℂ) * Complex.ofReal (Real.exp (-ω * |t|))
  have hk_cont : Continuous k :=
    continuous_const.mul (Complex.continuous_ofReal.comp
      (Real.continuous_exp.comp (continuous_const.mul continuous_abs)))
  have hk_int : Integrable k := integrable_exp_neg_abs hω
  have hFk_eq : 𝓕 k = fun ξ₀ : ℝ => ((((2 * Real.pi * ξ₀) ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ) := by
    ext ξ₀
    exact fourier_exp_neg_abs hω ξ₀
  have hFk_int : Integrable (𝓕 k) := by
    rw [hFk_eq]
    exact Complex.ofRealCLM.integrable_comp (integrable_yukawaSliceMultiplier hω)
  have hinv := congrFun (hk_cont.fourierInv_fourier_eq hk_int hFk_int) u
  rw [hFk_eq, Real.fourierInv_eq] at hinv
  dsimp [k] at hinv
  rw [← hinv]
  congr 1 with ξ₀
  simp only [conj_trivial, mul_comm ξ₀ u]

/-! ## 3. 4D Spacetime Time-Space Split, Spatial-Momentum Laplace Bridge, and OS Positivity -/

/-- Three-dimensional Euclidean spatial momentum/coordinate space `ℝ³`. -/
abbrev EuclideanSpace3 : Type := EuclideanSpace ℝ (Fin 3)

/-- Measure-preserving decomposition `Spacetime4 ≃ᵐ ℝ × EuclideanSpace3` splitting time `x₀`
from spatial vector `x⃗ = (x₁, x₂, x₃)`. -/
def spacetimeSplit : Spacetime4 ≃ᵐ ℝ × EuclideanSpace3 :=
  (MeasurableEquiv.toLp 2 (Fin (4 * 1) → ℝ)).symm.trans
    ((MeasurableEquiv.piFinSuccAbove (fun _ : Fin 4 => ℝ) 0).trans
      ((MeasurableEquiv.refl ℝ).prodCongr (MeasurableEquiv.toLp 2 (Fin 3 → ℝ))))

theorem measurePreserving_spacetimeSplit : MeasurePreserving spacetimeSplit :=
  ((MeasurePreserving.id volume).prod (PiLp.volume_preserving_toLp (Fin 3))).comp
    ((volume_preserving_piFinSuccAbove (fun _ : Fin 4 => ℝ) 0).comp
      (EuclideanSpace.volume_preserving_symm_measurableEquiv_toLp (Fin (4 * 1))))

theorem spacetimeSplit_symm_coord0 (t : ℝ) (y : EuclideanSpace3) :
    coord0 (spacetimeSplit.symm (t, y)) = t := rfl

theorem spacetimeSplit_symm_coord_succ (t : ℝ) (y : EuclideanSpace3) (i : Fin 3) :
    (spacetimeSplit.symm (t, y)).ofLp i.succ = y.ofLp i := rfl

theorem spacetimeSplit_symm_norm_sq (t : ℝ) (y : EuclideanSpace3) :
    ‖spacetimeSplit.symm (t, y)‖ ^ 2 = t ^ 2 + ‖y‖ ^ 2 := by
  rw [EuclideanSpace.norm_sq_eq, EuclideanSpace.norm_sq_eq]
  change (∑ i : Fin 4, ‖(spacetimeSplit.symm (t, y)).ofLp i‖ ^ 2) =
    t ^ 2 + ∑ j : Fin 3, ‖y.ofLp j‖ ^ 2
  rw [Fin.sum_univ_four, Fin.sum_univ_three]
  change ‖coord0 (spacetimeSplit.symm (t, y))‖ ^ 2 +
    ‖(spacetimeSplit.symm (t, y)).ofLp (0 : Fin 3).succ‖ ^ 2 +
    ‖(spacetimeSplit.symm (t, y)).ofLp (1 : Fin 3).succ‖ ^ 2 +
    ‖(spacetimeSplit.symm (t, y)).ofLp (2 : Fin 3).succ‖ ^ 2 =
    t ^ 2 + (‖y.ofLp 0‖ ^ 2 + ‖y.ofLp 1‖ ^ 2 + ‖y.ofLp 2‖ ^ 2)
  rw [spacetimeSplit_symm_coord0, spacetimeSplit_symm_coord_succ,
    spacetimeSplit_symm_coord_succ, spacetimeSplit_symm_coord_succ,
    Real.norm_eq_abs, sq_abs]
  ring

theorem spacetimeSplit_symm_inner (t s : ℝ) (y z : EuclideanSpace3) :
    ⟪spacetimeSplit.symm (t, y), spacetimeSplit.symm (s, z)⟫ = t * s + ⟪y, z⟫ := by
  rw [PiLp.inner_apply, PiLp.inner_apply]
  change (∑ i : Fin 4, ⟪(spacetimeSplit.symm (t, y)).ofLp i,
      (spacetimeSplit.symm (s, z)).ofLp i⟫) =
    t * s + ∑ j : Fin 3, ⟪y.ofLp j, z.ofLp j⟫
  rw [Fin.sum_univ_four, Fin.sum_univ_three]
  change ⟪coord0 (spacetimeSplit.symm (t, y)), coord0 (spacetimeSplit.symm (s, z))⟫ +
    ⟪(spacetimeSplit.symm (t, y)).ofLp (0 : Fin 3).succ,
      (spacetimeSplit.symm (s, z)).ofLp (0 : Fin 3).succ⟫ +
    ⟪(spacetimeSplit.symm (t, y)).ofLp (1 : Fin 3).succ,
      (spacetimeSplit.symm (s, z)).ofLp (1 : Fin 3).succ⟫ +
    ⟪(spacetimeSplit.symm (t, y)).ofLp (2 : Fin 3).succ,
      (spacetimeSplit.symm (s, z)).ofLp (2 : Fin 3).succ⟫ =
    t * s + (⟪y.ofLp 0, z.ofLp 0⟫ + ⟪y.ofLp 1, z.ofLp 1⟫ + ⟪y.ofLp 2, z.ofLp 2⟫)
  rw [spacetimeSplit_symm_coord0, spacetimeSplit_symm_coord0,
    spacetimeSplit_symm_coord_succ, spacetimeSplit_symm_coord_succ,
    spacetimeSplit_symm_coord_succ, spacetimeSplit_symm_coord_succ,
    spacetimeSplit_symm_coord_succ, spacetimeSplit_symm_coord_succ]
  simp only [RCLike.inner_apply, conj_trivial]
  ring

theorem timeReflectConfig_spacetimeSplit_symm (t : ℝ) (y : EuclideanSpace3) :
    PhysProof.OSSchwartz.timeReflectConfig 1 (spacetimeSplit.symm (t, y)) =
      spacetimeSplit.symm (-t, y) := by
  apply (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).injective
  funext i
  rw [PhysProof.OSSchwartz.timeReflectConfig_coord]
  refine Fin.cases ?_ ?_ i
  · change (if (0 : ℕ) % 4 = 0 then -coord0 (spacetimeSplit.symm (t, y))
      else coord0 (spacetimeSplit.symm (t, y))) = coord0 (spacetimeSplit.symm (-t, y))
    simp [spacetimeSplit_symm_coord0]
  · intro j
    have hmod : ¬ (((j.succ : Fin 4) : ℕ) % 4 = 0) := by
      have hj := j.isLt
      change ¬ ((j.val + 1) % 4 = 0)
      omega
    change (if ((j.succ : Fin 4) : ℕ) % 4 = 0 then _ else
      (spacetimeSplit.symm (t, y)).ofLp j.succ) = (spacetimeSplit.symm (-t, y)).ofLp j.succ
    rw [ite_eq_right_iff.mpr fun h => (hmod h).elim,
      spacetimeSplit_symm_coord_succ, spacetimeSplit_symm_coord_succ]

theorem spacetimeSplit_symm_sub_timeDisp (t τ : ℝ) (y : EuclideanSpace3) :
    spacetimeSplit.symm (t, y) - timeDisp τ = spacetimeSplit.symm (t - τ, y) := by
  apply (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).injective
  funext i
  refine Fin.cases ?_ ?_ i
  · change coord0 (spacetimeSplit.symm (t, y)) - coord0 (timeDisp τ) =
      coord0 (spacetimeSplit.symm (t - τ, y))
    rw [spacetimeSplit_symm_coord0, coord0_timeDisp, spacetimeSplit_symm_coord0]
  · intro j
    have htd : (timeDisp τ).ofLp j.succ = 0 := by
      fin_cases j
      · exact coord1_timeDisp τ
      · exact coord2_timeDisp τ
      · exact coord3_timeDisp τ
    change (spacetimeSplit.symm (t, y)).ofLp j.succ - (timeDisp τ).ofLp j.succ =
      (spacetimeSplit.symm (t - τ, y)).ofLp j.succ
    rw [htd, sub_zero, spacetimeSplit_symm_coord_succ, spacetimeSplit_symm_coord_succ]

theorem continuous_spacetimeSplit_symm :
    Continuous (spacetimeSplit.symm : ℝ × EuclideanSpace3 → Spacetime4) := by
  have heq : (spacetimeSplit.symm : ℝ × EuclideanSpace3 → Spacetime4) =
      fun p => WithLp.toLp 2 (fun i : Fin (4 * 1) =>
        Fin.cases p.1 (fun j : Fin 3 => p.2.ofLp j) i) := by
    ext p i
    refine Fin.cases ?_ ?_ i
    · exact spacetimeSplit_symm_coord0 p.1 p.2
    · intro j
      exact spacetimeSplit_symm_coord_succ p.1 p.2 j
  rw [heq]
  refine (PiLp.continuous_toLp 2 (fun _ : Fin (4 * 1) => ℝ)).comp (continuous_pi fun i => ?_)
  refine Fin.cases continuous_fst (fun j => ?_) i
  exact ((continuous_apply j).comp (PiLp.continuous_ofLp 2 (fun _ : Fin 3 => ℝ))).comp
    continuous_snd

/-- Relativistic spatial-momentum dispersion energy `ω_m(ξ⃗) = √((2π)² ‖ξ⃗‖² + m²)`. -/
def yukawaDispersion (m : ℝ) (ξ : EuclideanSpace3) : ℝ :=
  Real.sqrt ((2 * Real.pi) ^ 2 * ‖ξ‖ ^ 2 + m ^ 2)

theorem le_yukawaDispersion {m : ℝ} (hm : 0 ≤ m) (ξ : EuclideanSpace3) :
    m ≤ yukawaDispersion m ξ := by
  unfold yukawaDispersion
  conv_lhs => rw [← Real.sqrt_sq hm]
  exact Real.sqrt_le_sqrt (le_add_of_nonneg_left (mul_nonneg (sq_nonneg _) (sq_nonneg _)))

theorem yukawaDispersion_pos {m : ℝ} (hm : 0 < m) (ξ : EuclideanSpace3) :
    0 < yukawaDispersion m ξ :=
  lt_of_lt_of_le hm (le_yukawaDispersion hm.le ξ)

theorem yukawaDispersion_sq (m : ℝ) (ξ : EuclideanSpace3) :
    yukawaDispersion m ξ ^ 2 = (2 * Real.pi) ^ 2 * ‖ξ‖ ^ 2 + m ^ 2 :=
  Real.sq_sqrt (by positivity)

theorem yukawaDispersion_continuous (m : ℝ) :
    Continuous (yukawaDispersion m) :=
  Real.continuous_sqrt.comp ((continuous_const.mul (continuous_norm.pow 2)).add continuous_const)

theorem yukawaMultiplier_spacetimeSplit_symm (m ξ₀ : ℝ) (ξ : EuclideanSpace3) :
    yukawaMultiplier m (spacetimeSplit.symm (ξ₀, ξ)) =
      ((2 * Real.pi * ξ₀) ^ 2 + yukawaDispersion m ξ ^ 2)⁻¹ := by
  unfold yukawaMultiplier
  rw [spacetimeSplit_symm_norm_sq, yukawaDispersion_sq]
  congr 1
  ring

/-- Spatial-slice 3D Fourier transform `ψ_f(ξ⃗, t) = ∫_{ℝ³} 𝐞(-⟪y, ξ⃗⟫) f(t, y) dy`. -/
def spatialSliceFourier (f : SchwartzSpace4) (ξ : EuclideanSpace3) (t : ℝ) : ℂ :=
  ∫ y : EuclideanSpace3, 𝐞 (-⟪y, ξ⟫) • (f (spacetimeSplit.symm (t, y)) : ℂ)

theorem integrable_spacetimeSplit_symm_comp (f : SchwartzSpace4) :
    Integrable (fun p : ℝ × EuclideanSpace3 => f (spacetimeSplit.symm p)) :=
  measurePreserving_spacetimeSplit.symm.integrable_comp_emb
    spacetimeSplit.symm.measurableEmbedding |>.mpr f.integrable

theorem spatialSliceFourier_eq_zero_of_nonpos {f : SchwartzSpace4}
    (hf : PositiveTimeSupported f) (ξ : EuclideanSpace3) {t : ℝ} (ht : t ≤ 0) :
    spatialSliceFourier f ξ t = 0 := by
  unfold spatialSliceFourier
  have hzero : ∀ y : EuclideanSpace3,
      𝐞 (-⟪y, ξ⟫) • (f (spacetimeSplit.symm (t, y)) : ℂ) = 0 := by
    intro y
    have hfy : f (spacetimeSplit.symm (t, y)) = 0 :=
      eq_zero_of_positiveTimeSupported hf (by rw [spacetimeSplit_symm_coord0]; exact ht)
    simp [hfy]
  simp_rw [hzero]
  simp

theorem integrable_spatialSliceFourier (f : SchwartzSpace4) (ξ : EuclideanSpace3) :
    Integrable (spatialSliceFourier f ξ) := by
  have hchar : Continuous (fun p : ℝ × EuclideanSpace3 => 𝐞 (-⟪p.2, ξ⟫)) :=
    Real.continuous_fourierChar.comp
      (continuous_snd.inner (continuous_const : Continuous fun _ : ℝ × EuclideanSpace3 => ξ)).neg
  have hjoint_cont : Continuous (fun p : ℝ × EuclideanSpace3 =>
      𝐞 (-⟪p.2, ξ⟫) • (f (spacetimeSplit.symm p) : ℂ)) :=
    hchar.smul (Complex.continuous_ofReal.comp (f.continuous.comp continuous_spacetimeSplit_symm))
  have hjoint_int : Integrable (fun p : ℝ × EuclideanSpace3 =>
      𝐞 (-⟪p.2, ξ⟫) • (f (spacetimeSplit.symm p) : ℂ)) := by
    refine (integrable_spacetimeSplit_symm_comp f).norm.mono'
      hjoint_cont.aestronglyMeasurable (Eventually.of_forall fun p => ?_)
    rw [Circle.norm_smul, Complex.norm_real]
  exact hjoint_int.integral_prod_left

/-- Decomposition of the 4D Fourier transform into the 1D time integral of `spatialSliceFourier`. -/
theorem schwartzFourierReal_spacetimeSplit_symm (f : SchwartzSpace4)
    (ξ₀ : ℝ) (ξ : EuclideanSpace3) :
    schwartzFourierReal f (spacetimeSplit.symm (ξ₀, ξ)) =
      ∫ t : ℝ, 𝐞 (-(t * ξ₀)) • spatialSliceFourier f ξ t := by
  rw [schwartzFourierReal_apply_eq_integral,
    ← measurePreserving_spacetimeSplit.symm.integral_comp spacetimeSplit.symm.measurableEmbedding]
  have hprod_int : Integrable (fun p : ℝ × EuclideanSpace3 =>
      𝐞 (-⟪spacetimeSplit.symm p, spacetimeSplit.symm (ξ₀, ξ)⟫) •
        (f (spacetimeSplit.symm p) : ℂ)) := by
    have hchar : Continuous (fun p : ℝ × EuclideanSpace3 =>
        𝐞 (-⟪spacetimeSplit.symm p, spacetimeSplit.symm (ξ₀, ξ)⟫)) :=
      Real.continuous_fourierChar.comp
        (continuous_spacetimeSplit_symm.inner
          (continuous_const :
            Continuous fun _ : ℝ × EuclideanSpace3 => spacetimeSplit.symm (ξ₀, ξ))).neg
    refine (integrable_spacetimeSplit_symm_comp f).norm.mono'
      (hchar.smul (Complex.continuous_ofReal.comp
        (f.continuous.comp continuous_spacetimeSplit_symm))).aestronglyMeasurable
      (Eventually.of_forall fun p => ?_)
    rw [Circle.norm_smul, Complex.norm_real]
  rw [show (volume : Measure (ℝ × EuclideanSpace3)) = volume.prod volume from rfl,
    integral_prod _ hprod_int]
  congr 1 with t
  unfold spatialSliceFourier
  simp only [Circle.smul_def, smul_eq_mul, ← integral_const_mul]
  congr 1 with y
  rw [spacetimeSplit_symm_inner, neg_add, AddChar.map_add_eq_mul, Circle.coe_mul, mul_assoc]

theorem spatialSliceFourier_timeReflect (f : SchwartzSpace4) (ξ : EuclideanSpace3) (t : ℝ) :
    spatialSliceFourier (timeReflect f) ξ t = spatialSliceFourier f ξ (-t) := by
  unfold spatialSliceFourier
  congr 1 with y
  rw [timeReflect_apply, timeReflectConfig_spacetimeSplit_symm]

/-- Conjugate time-reflected 4D Fourier decomposition:
`conj(𝓕(θf)(ξ₀, ξ⃗)) = ∫ s : ℝ, 𝐞(-(s * ξ₀)) • conj(ψ_f(ξ⃗, s))`. -/
theorem conj_schwartzFourierReal_timeReflect (f : SchwartzSpace4)
    (ξ₀ : ℝ) (ξ : EuclideanSpace3) :
    starRingEnd ℂ (schwartzFourierReal (timeReflect f) (spacetimeSplit.symm (ξ₀, ξ))) =
      ∫ s : ℝ, 𝐞 (-(s * ξ₀)) • starRingEnd ℂ (spatialSliceFourier f ξ s) := by
  rw [schwartzFourierReal_spacetimeSplit_symm]
  simp_rw [spatialSliceFourier_timeReflect]
  have hneg := integral_neg_eq_self (μ := (volume : Measure ℝ))
    (fun s : ℝ => 𝐞 (s * ξ₀) • spatialSliceFourier f ξ s)
  have hcongr : (∫ t : ℝ, 𝐞 (-(t * ξ₀)) • spatialSliceFourier f ξ (-t)) =
      ∫ t : ℝ, 𝐞 ((-t) * ξ₀) • spatialSliceFourier f ξ (-t) := by
    congr 1 with t
    rw [neg_mul]
  rw [hcongr, hneg, ← integral_conj]
  congr 1 with s
  rw [Circle.smul_def, Circle.smul_def, smul_eq_mul, smul_eq_mul,
    map_mul, ← Circle.coe_inv_eq_conj, ← AddChar.map_neg_eq_inv]

/-- Spatial-momentum Laplace mode on `ℝ³`:
`ℒ_m f (ξ⃗) = ∫ t : ℝ, e^{-ω_m(ξ⃗) |t|} ψ_f(ξ⃗, t) dt`.
Using `|t|` makes the integrand unconditionally integrable on `ℝ` for every `f : SchwartzSpace4`
and `m : ℝ`, while agreeing identically with `e^{-ω_m(ξ⃗) t}` on `{t > 0}` whenever
`PositiveTimeSupported f`. -/
def yukawaLaplaceMode (m : ℝ) (f : SchwartzSpace4) (ξ : EuclideanSpace3) : ℂ :=
  ∫ t : ℝ, Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |t|)) * spatialSliceFourier f ξ t

theorem exp_neg_yukawaDispersion_mul_abs_le_one (m : ℝ) (ξ : EuclideanSpace3) (t : ℝ) :
    Real.exp (-yukawaDispersion m ξ * |t|) ≤ 1 := by
  apply Real.exp_le_one_iff.mpr
  have hω : 0 ≤ yukawaDispersion m ξ := Real.sqrt_nonneg _
  nlinarith [abs_nonneg t]

theorem integrable_yukawaLaplaceMode_integrand (m : ℝ) (f : SchwartzSpace4) (ξ : EuclideanSpace3) :
    Integrable (fun t : ℝ =>
      Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |t|)) * spatialSliceFourier f ξ t) := by
  refine (integrable_spatialSliceFourier f ξ).norm.mono' ?_ (Eventually.of_forall fun t => ?_)
  · refine Continuous.aestronglyMeasurable (Complex.continuous_ofReal.comp
      (Real.continuous_exp.comp (continuous_const.mul continuous_abs))) |>.mul
      (integrable_spatialSliceFourier f ξ).aestronglyMeasurable
  · rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le]
    exact mul_le_of_le_one_left (norm_nonneg _) (exp_neg_yukawaDispersion_mul_abs_le_one m ξ t)

/-- Joint product-integral formula for `yukawaLaplaceMode` over `ℝ × ℝ³`. -/
theorem yukawaLaplaceMode_eq_prod_integral (m : ℝ) (f : SchwartzSpace4) (ξ : EuclideanSpace3) :
    yukawaLaplaceMode m f ξ =
      ∫ p : ℝ × EuclideanSpace3,
        Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |p.1|)) *
          (𝐞 (-⟪p.2, ξ⟫) • (f (spacetimeSplit.symm p) : ℂ)) := by
  have hchar : Continuous (fun p : ℝ × EuclideanSpace3 => 𝐞 (-⟪p.2, ξ⟫)) :=
    Real.continuous_fourierChar.comp
      (continuous_snd.inner (continuous_const : Continuous fun _ : ℝ × EuclideanSpace3 => ξ)).neg
  have hcont : Continuous (fun p : ℝ × EuclideanSpace3 =>
      Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |p.1|)) *
        (𝐞 (-⟪p.2, ξ⟫) • (f (spacetimeSplit.symm p) : ℂ))) :=
    (Complex.continuous_ofReal.comp
      (Real.continuous_exp.comp (continuous_const.mul (continuous_abs.comp continuous_fst)))).mul
      (hchar.smul
        (Complex.continuous_ofReal.comp (f.continuous.comp continuous_spacetimeSplit_symm)))
  have hint : Integrable (fun p : ℝ × EuclideanSpace3 =>
      Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |p.1|)) *
        (𝐞 (-⟪p.2, ξ⟫) • (f (spacetimeSplit.symm p) : ℂ))) := by
    refine (integrable_spacetimeSplit_symm_comp f).norm.mono'
      hcont.aestronglyMeasurable (Eventually.of_forall fun p => ?_)
    rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le,
      Circle.norm_smul, Complex.norm_real]
    exact mul_le_of_le_one_left (norm_nonneg _) (exp_neg_yukawaDispersion_mul_abs_le_one m ξ p.1)
  rw [show (volume : Measure (ℝ × EuclideanSpace3)) = volume.prod volume from rfl,
    integral_prod _ hint]
  unfold yukawaLaplaceMode spatialSliceFourier
  congr 1 with t
  dsimp
  rw [← integral_const_mul]

/-- Continuity of `ξ⃗ ↦ yukawaLaplaceMode m f ξ⃗` on `ℝ³` via Lebesgue dominated convergence. -/
theorem continuous_yukawaLaplaceMode (m : ℝ) (f : SchwartzSpace4) :
    Continuous (yukawaLaplaceMode m f) := by
  have heq : yukawaLaplaceMode m f = fun ξ : EuclideanSpace3 =>
      ∫ p : ℝ × EuclideanSpace3,
        Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |p.1|)) *
          (𝐞 (-⟪p.2, ξ⟫) • (f (spacetimeSplit.symm p) : ℂ)) := by
    ext ξ
    exact yukawaLaplaceMode_eq_prod_integral m f ξ
  rw [heq]
  refine MeasureTheory.continuous_of_dominated
    (bound := fun p : ℝ × EuclideanSpace3 => ‖f (spacetimeSplit.symm p)‖)
    (fun ξ => ?_) (fun ξ => Eventually.of_forall fun p => ?_)
    (integrable_spacetimeSplit_symm_comp f).norm
    (Eventually.of_forall fun p => ?_)
  · have hchar : Continuous (fun p : ℝ × EuclideanSpace3 => 𝐞 (-⟪p.2, ξ⟫)) :=
      Real.continuous_fourierChar.comp
        (continuous_snd.inner (continuous_const : Continuous fun _ : ℝ × EuclideanSpace3 => ξ)).neg
    exact ((Complex.continuous_ofReal.comp
      (Real.continuous_exp.comp (continuous_const.mul (continuous_abs.comp continuous_fst)))).mul
      (hchar.smul (Complex.continuous_ofReal.comp
        (f.continuous.comp continuous_spacetimeSplit_symm)))).aestronglyMeasurable
  · rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le,
      Circle.norm_smul, Complex.norm_real]
    exact mul_le_of_le_one_left (norm_nonneg _) (exp_neg_yukawaDispersion_mul_abs_le_one m ξ p.1)
  · have hchar : Continuous (fun ξ : EuclideanSpace3 => 𝐞 (-⟪p.2, ξ⟫)) :=
      Real.continuous_fourierChar.comp
        ((continuous_const : Continuous fun _ : EuclideanSpace3 => p.2).inner continuous_id).neg
    refine (Complex.continuous_ofReal.comp (Real.continuous_exp.comp
      ((yukawaDispersion_continuous m).neg.mul
        (continuous_const : Continuous fun _ : EuclideanSpace3 => |p.1|)))).mul ?_
    exact hchar.smul (continuous_const : Continuous fun _ : EuclideanSpace3 =>
      (f (spacetimeSplit.symm p) : ℂ))

/-- **1D Fiber Fubini-Laplace Identity**:
For positive-time Schwartz test functions `f, g` and any spatial momentum `ξ⃗ ∈ ℝ³` (`m > 0`),
integrating `yukawaIntegrand m (timeReflect f) g` along the temporal frequency fiber `ξ₀ ∈ ℝ`
evaluates to `(2 ω_m(ξ⃗))⁻¹ * conj(ℒ_m f ξ⃗) * ℒ_m g ξ⃗`. -/
theorem yukawaSlice_fubini_identity {m : ℝ} (hm : 0 < m)
    {f g : SchwartzSpace4} (hf : PositiveTimeSupported f) (hg : PositiveTimeSupported g)
    (ξ : EuclideanSpace3) :
    (∫ ξ₀ : ℝ, yukawaIntegrand m (timeReflect f) g (spacetimeSplit.symm (ξ₀, ξ))) =
      (((2 * yukawaDispersion m ξ)⁻¹ : ℝ) : ℂ) *
        starRingEnd ℂ (yukawaLaplaceMode m f ξ) * yukawaLaplaceMode m g ξ := by
  set ω : ℝ := yukawaDispersion m ξ
  have hω : 0 < ω := yukawaDispersion_pos hm ξ
  let H : ℝ → ℝ × ℝ → ℂ := fun ξ₀ p =>
    (starRingEnd ℂ (spatialSliceFourier f ξ p.1) * spatialSliceFourier g ξ p.2) *
      (𝐞 (ξ₀ * -(p.1 + p.2)) • ((((2 * Real.pi * ξ₀) ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ))
  have hfiber : ∀ ξ₀ : ℝ,
      yukawaIntegrand m (timeReflect f) g (spacetimeSplit.symm (ξ₀, ξ)) =
        ∫ p : ℝ × ℝ, H ξ₀ p := by
    intro ξ₀
    unfold yukawaIntegrand
    rw [conj_schwartzFourierReal_timeReflect, schwartzFourierReal_spacetimeSplit_symm,
      yukawaMultiplier_spacetimeSplit_symm,
      show (volume : Measure (ℝ × ℝ)) = volume.prod volume from rfl,
      ← integral_prod_mul
        (fun s : ℝ => 𝐞 (-(s * ξ₀)) • starRingEnd ℂ (spatialSliceFourier f ξ s))
        (fun t : ℝ => 𝐞 (-(t * ξ₀)) • spatialSliceFourier g ξ t),
      ← integral_mul_const]
    congr 1 with p
    dsimp [H, ω]
    have hchar : (𝐞 (-(p.1 * ξ₀)) : ℂ) * (𝐞 (-(p.2 * ξ₀)) : ℂ) =
        (𝐞 (ξ₀ * -(p.1 + p.2)) : ℂ) := by
      rw [← Circle.coe_mul, ← AddChar.map_add_eq_mul]
      congr 2
      ring
    simp only [Circle.smul_def, smul_eq_mul]
    calc ((𝐞 (-(p.1 * ξ₀)) : ℂ) * starRingEnd ℂ (spatialSliceFourier f ξ p.1)) *
          ((𝐞 (-(p.2 * ξ₀)) : ℂ) * spatialSliceFourier g ξ p.2) *
            ((((2 * Real.pi * ξ₀) ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ)
        = (starRingEnd ℂ (spatialSliceFourier f ξ p.1) * spatialSliceFourier g ξ p.2) *
            (((𝐞 (-(p.1 * ξ₀)) : ℂ) * (𝐞 (-(p.2 * ξ₀)) : ℂ)) *
              ((((2 * Real.pi * ξ₀) ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ)) := by ring
      _ = (starRingEnd ℂ (spatialSliceFourier f ξ p.1) * spatialSliceFourier g ξ p.2) *
            ((𝐞 (ξ₀ * -(p.1 + p.2)) : ℂ) *
              ((((2 * Real.pi * ξ₀) ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ)) := by rw [hchar]
  simp_rw [hfiber]
  have hH_int : Integrable (Function.uncurry H) ((volume : Measure ℝ).prod volume) := by
    have hdom : Integrable (fun q : ℝ × (ℝ × ℝ) =>
        (((2 * Real.pi * q.1) ^ 2 + ω ^ 2)⁻¹ : ℝ) *
          (‖spatialSliceFourier f ξ q.2.1‖ * ‖spatialSliceFourier g ξ q.2.2‖))
        ((volume : Measure ℝ).prod volume) :=
      (integrable_yukawaSliceMultiplier hω).mul_prod
        ((integrable_spatialSliceFourier f ξ).norm.mul_prod
          (integrable_spatialSliceFourier g ξ).norm)
    refine hdom.mono' ?_ (Eventually.of_forall fun q => ?_)
    · have hψf : AEStronglyMeasurable
          (fun q : ℝ × (ℝ × ℝ) => starRingEnd ℂ (spatialSliceFourier f ξ q.2.1))
          ((volume : Measure ℝ).prod volume) :=
        ((Complex.continuous_conj.comp_aestronglyMeasurable
          (integrable_spatialSliceFourier f ξ).aestronglyMeasurable).comp_fst).comp_snd
      have hψg : AEStronglyMeasurable
          (fun q : ℝ × (ℝ × ℝ) => spatialSliceFourier g ξ q.2.2)
          ((volume : Measure ℝ).prod volume) :=
        ((integrable_spatialSliceFourier g ξ).aestronglyMeasurable.comp_snd).comp_snd
      have hchar : Continuous (fun q : ℝ × (ℝ × ℝ) => 𝐞 (q.1 * -(q.2.1 + q.2.2))) :=
        Real.continuous_fourierChar.comp
          (continuous_fst.mul ((continuous_fst.comp continuous_snd).add
            (continuous_snd.comp continuous_snd)).neg)
      have hmult : Continuous (fun q : ℝ × (ℝ × ℝ) =>
          ((((2 * Real.pi * q.1) ^ 2 + ω ^ 2)⁻¹ : ℝ) : ℂ)) := by
        refine Complex.continuous_ofReal.comp (Continuous.inv₀ ?_ fun q => by positivity)
        exact ((continuous_const.mul continuous_fst).pow 2).add continuous_const
      exact (hψf.mul hψg).mul (hchar.smul hmult).aestronglyMeasurable
    · dsimp [Function.uncurry, H]
      rw [norm_mul, norm_mul, RCLike.norm_conj, Circle.norm_smul, Complex.norm_real,
        Real.norm_of_nonneg (by positivity), mul_comm]
  rw [show (volume : Measure (ℝ × ℝ)) = volume.prod volume from rfl] at hH_int ⊢
  rw [integral_integral_swap hH_int]
  have hinner : ∀ p : ℝ × ℝ,
      (∫ ξ₀ : ℝ, H ξ₀ p) =
        (((2 * ω)⁻¹ : ℝ) : ℂ) *
          (starRingEnd ℂ (Complex.ofReal (Real.exp (-ω * |p.1|)) * spatialSliceFourier f ξ p.1) *
            (Complex.ofReal (Real.exp (-ω * |p.2|)) * spatialSliceFourier g ξ p.2)) := by
    intro p
    dsimp [H]
    rw [integral_const_mul, fourierInv_yukawaSlice hω (-(p.1 + p.2)), abs_neg]
    by_cases hp1 : p.1 ≤ 0
    · rw [spatialSliceFourier_eq_zero_of_nonpos hf ξ hp1]
      simp
    by_cases hp2 : p.2 ≤ 0
    · rw [spatialSliceFourier_eq_zero_of_nonpos hg ξ hp2]
      simp
    push Not at hp1 hp2
    rw [abs_of_pos (add_pos hp1 hp2), abs_of_pos hp1, abs_of_pos hp2,
      mul_add, Real.exp_add, Complex.ofReal_mul, map_mul, Complex.conj_ofReal]
    ring
  simp_rw [hinner]
  rw [integral_const_mul,
    integral_prod_mul
      (fun s : ℝ => starRingEnd ℂ
        (Complex.ofReal (Real.exp (-ω * |s|)) * spatialSliceFourier f ξ s))
      (fun t : ℝ => Complex.ofReal (Real.exp (-ω * |t|)) * spatialSliceFourier g ξ t),
    integral_conj]
  dsimp [yukawaLaplaceMode, ω]
  ring

/-- Integrability of `(2 ω_m(ξ⃗))⁻¹ * conj(ℒ_m f ξ⃗) * ℒ_m g ξ⃗` on `ℝ³`
for positive-time `f, g`. -/
theorem integrable_yukawaLaplaceFiber {m : ℝ} (hm : 0 < m)
    {f g : SchwartzSpace4} (hf : PositiveTimeSupported f) (hg : PositiveTimeSupported g) :
    Integrable (fun ξ : EuclideanSpace3 =>
      (((2 * yukawaDispersion m ξ)⁻¹ : ℝ) : ℂ) *
        starRingEnd ℂ (yukawaLaplaceMode m f ξ) * yukawaLaplaceMode m g ξ) := by
  have hsplit_int : Integrable (fun q : ℝ × EuclideanSpace3 =>
      yukawaIntegrand m (timeReflect f) g (spacetimeSplit.symm q))
      ((volume : Measure ℝ).prod volume) :=
    measurePreserving_spacetimeSplit.symm.integrable_comp_emb
      spacetimeSplit.symm.measurableEmbedding |>.mpr
      (integrable_yukawaIntegrand hm (timeReflect f) g)
  have hright := hsplit_int.integral_prod_right
  refine hright.congr (Eventually.of_forall fun ξ => ?_)
  exact yukawaSlice_fubini_identity hm hf hg ξ

/-- **Coordinate/Momentum-to-Laplace Bridge (`yukawaForm_timeReflect_eq_laplace`)**:
For positive-time Schwartz test functions `f, g` and `m > 0`, the 4D momentum-space Yukawa
pairing `S_{2,m}(θf, g)` equals the spatial-momentum Laplace integral
`∫_{ℝ³} (2 ω_m(ξ⃗))⁻¹ Re(conj(ℒ_m f ξ⃗) · ℒ_m g ξ⃗) dξ⃗`. -/
theorem yukawaForm_timeReflect_eq_laplace {m : ℝ} (hm : 0 < m)
    {f g : SchwartzSpace4} (hf : PositiveTimeSupported f) (hg : PositiveTimeSupported g) :
    yukawaFormGeneral m hm (timeReflect f) g =
      ∫ ξ : EuclideanSpace3, (2 * yukawaDispersion m ξ)⁻¹ *
        (starRingEnd ℂ (yukawaLaplaceMode m f ξ) * yukawaLaplaceMode m g ξ).re := by
  rw [yukawaFormGeneral_apply,
    ← measurePreserving_spacetimeSplit.symm.integral_comp spacetimeSplit.symm.measurableEmbedding]
  have hsplit_int : Integrable (fun q : ℝ × EuclideanSpace3 =>
      yukawaIntegrand m (timeReflect f) g (spacetimeSplit.symm q))
      ((volume : Measure ℝ).prod volume) :=
    measurePreserving_spacetimeSplit.symm.integrable_comp_emb
      spacetimeSplit.symm.measurableEmbedding |>.mpr
      (integrable_yukawaIntegrand hm (timeReflect f) g)
  rw [show (volume : Measure (ℝ × EuclideanSpace3)) = volume.prod volume from rfl,
    integral_prod_symm _ hsplit_int]
  simp_rw [yukawaSlice_fubini_identity hm hf hg]
  rw [← RCLike.re_to_complex, ← integral_re (integrable_yukawaLaplaceFiber hm hf hg)]
  congr 1 with ξ
  rw [RCLike.re_to_complex, mul_assoc, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
    zero_mul, sub_zero]

/-- Diagonal positive-time Laplace norm formula:
`S_{2,m}(θf, f) = ∫_{ℝ³} (2 ω_m(ξ⃗))⁻¹ ‖ℒ_m f ξ⃗‖² dξ⃗` for positive-time `f`. -/
theorem yukawaForm_timeReflect_self_eq_laplace {m : ℝ} (hm : 0 < m)
    {f : SchwartzSpace4} (hf : PositiveTimeSupported f) :
    yukawaFormGeneral m hm (timeReflect f) f =
      ∫ ξ : EuclideanSpace3, (2 * yukawaDispersion m ξ)⁻¹ * ‖yukawaLaplaceMode m f ξ‖ ^ 2 := by
  rw [yukawaForm_timeReflect_eq_laplace hm hf hf]
  congr 1 with ξ
  rw [mul_comm (starRingEnd ℂ _), Complex.mul_conj, Complex.normSq_eq_norm_sq, Complex.ofReal_re]

theorem integrable_yukawaLaplaceNormSq {m : ℝ} (hm : 0 < m)
    {f : SchwartzSpace4} (hf : PositiveTimeSupported f) :
    Integrable (fun ξ : EuclideanSpace3 =>
      (2 * yukawaDispersion m ξ)⁻¹ * ‖yukawaLaplaceMode m f ξ‖ ^ 2) := by
  have hc := Complex.reCLM.integrable_comp (integrable_yukawaLaplaceFiber hm hf hf)
  refine hc.congr (Eventually.of_forall fun ξ => ?_)
  dsimp
  rw [mul_assoc, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero,
    mul_comm (starRingEnd ℂ _), Complex.mul_conj, Complex.normSq_eq_norm_sq, Complex.ofReal_re]

/-- **Osterwalder-Schrader Reflection Positivity** of the 4D massive Yukawa 2-point form on
positive-time Schwartz test functions: `0 ≤ S_{2,m}(θf, f)`. -/
theorem yukawaForm_reflection_pos {m : ℝ} (hm : 0 < m)
    (f : SchwartzSpace4) (hf : SupportedInPositiveTime f) :
    0 ≤ yukawaFormGeneral m hm (timeReflect f) f := by
  rw [yukawaForm_timeReflect_self_eq_laplace hm hf]
  refine integral_nonneg fun ξ => mul_nonneg ?_ (sq_nonneg _)
  exact inv_nonneg.mpr (mul_nonneg (by norm_num) (yukawaDispersion_pos hm ξ).le)

/-- Four-dimensional massive Euclidean Yukawa 2-point bilinear form on `SchwartzSpace4`. -/
def yukawaForm (m : ℝ) (hm : 0 < m) : SchwartzSpace4 →ₗ[ℝ] SchwartzSpace4 →ₗ[ℝ] ℝ :=
  yukawaFormGeneral m hm

@[simp] theorem yukawaForm_apply {m : ℝ} (hm : 0 < m) (f g : SchwartzSpace4) :
    yukawaForm m hm f g = (∫ ξ : Spacetime4, yukawaIntegrand m f g ξ).re := rfl

/-- **Exact `O(4)` Euclidean Rotation-Reflection Invariance** of `yukawaForm`:
For every `R : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4`, `S_{2,m}(f ∘ R, g ∘ R) = S_{2,m}(f, g)`. -/
theorem yukawaForm_o4_invariant {m : ℝ} (hm : 0 < m)
    (R : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4) (f g : SchwartzSpace4) :
    yukawaForm m hm (schwartzOrthogonalPullback R f) (schwartzOrthogonalPullback R g) =
      yukawaForm m hm f g :=
  yukawaFormGeneral_orthogonal_invariant hm R f g

/-- Euclidean time-reflection invariance `S_{2,m}(θf, θg) = S_{2,m}(f, g)` as a special case
of `O(4)` invariance applied to `timeReflectIsometry4 ∈ O(4)`. -/
theorem yukawaForm_reflection_symm {m : ℝ} (hm : 0 < m) (f g : SchwartzSpace4) :
    yukawaForm m hm (timeReflect f) (timeReflect g) = yukawaForm m hm f g := by
  have htr : ∀ h : SchwartzSpace4,
      timeReflect h = schwartzOrthogonalPullback timeReflectIsometry4 h := by
    intro h
    ext x
    rfl
  rw [htr f, htr g]
  exact yukawaForm_o4_invariant hm timeReflectIsometry4 f g

/-- Simultaneous 4D Euclidean translation invariance `S_{2,m}(τ_a f, τ_a g) = S_{2,m}(f, g)`. -/
theorem yukawaForm_translation_invariant {m : ℝ} (hm : 0 < m)
    (a : Spacetime4) (f g : SchwartzSpace4) :
    yukawaForm m hm (translate a f) (translate a g) = yukawaForm m hm f g :=
  yukawaFormGeneral_translate_invariant hm a f g

/-- **O(4)-Invariant Massive Euclidean Yukawa `SchwartzEuclideanTwoPoint` Control (`m > 0`)**:
Inhabits `SchwartzEuclideanTwoPoint` with zero tadpole `S₁ = 0` and exact momentum-space
propagator `((2π)² ‖ξ‖² + m²)⁻¹`. -/
def yukawaSchwartzTwoPoint (m : ℝ) (hm : 0 < m) : SchwartzEuclideanTwoPoint where
  S₁ := 0
  S₂ := yukawaForm m hm
  continuous_left := yukawaFormGeneral_continuous_left hm
  continuous_right := yukawaFormGeneral_continuous_right hm
  symm := yukawaFormGeneral_symm hm
  reflection_symm := yukawaForm_reflection_symm hm
  reflection_pos := yukawaForm_reflection_pos hm
  translation_invariant := yukawaForm_translation_invariant hm
  cluster f g := by
    rw [zero_apply, zero_mul]
    exact yukawaFormGeneral_cluster (E := Spacetime4) hm f g

@[simp] theorem yukawaSchwartzTwoPoint_S₁_apply
    (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    (yukawaSchwartzTwoPoint m hm).S₁ f = 0 := rfl

@[simp] theorem yukawaSchwartzTwoPoint_S₂_apply
    (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    (yukawaSchwartzTwoPoint m hm).S₂ f g = yukawaForm m hm f g := rfl

/-- Single-order OS reflection positivity of `yukawaForm m hm` in `PhysProof.OSSchwartz`. -/
theorem isOSReflectionPositive_yukawaForm {m : ℝ} (hm : 0 < m) :
    PhysProof.OSSchwartz.IsOSReflectionPositive (yukawaForm m hm) where
  symm f g _ _ := by
    calc yukawaForm m hm (timeReflect f) g
        = yukawaForm m hm (timeReflect (timeReflect f)) (timeReflect g) :=
            (yukawaForm_reflection_symm hm (timeReflect f) g).symm
      _ = yukawaForm m hm f (timeReflect g) := by rw [timeReflect_involutive]
      _ = yukawaForm m hm (timeReflect g) f := yukawaFormGeneral_symm hm f (timeReflect g)
  nonneg f hf := yukawaForm_reflection_pos hm f hf

/-- Block-translation invariance of `yukawaForm m hm` in `PhysProof.OSSchwartz`. -/
theorem isBlockTranslateInvariant_yukawaForm {m : ℝ} (hm : 0 < m) :
    PhysProof.OSSchwartz.IsBlockTranslateInvariant (yukawaForm m hm) :=
  fun a f g => yukawaForm_translation_invariant hm (PhysProof.OSSchwartz.blockDisp 1 a) f g

/-! ## 4. Mass-Gap Semigroup Decay, Strict Cauchy-Schwarz (Rank ≥ 2), and O(4) Discrimination -/

theorem spatialSliceFourier_timeShift (τ : ℝ) (f : SchwartzSpace4)
    (ξ : EuclideanSpace3) (t : ℝ) :
    spatialSliceFourier (timeShift τ f) ξ t = spatialSliceFourier f ξ (t - τ) := by
  unfold spatialSliceFourier
  congr 1 with y
  rw [timeShift_apply, spacetimeSplit_symm_sub_timeDisp]

/-- Forward Euclidean time translation (`τ ≥ 0`) scales each spatial-momentum Laplace mode of a
positive-time test function by its dispersion factor `e^{-ω_m(ξ⃗) τ}`:
`ℒ_m (timeShift τ f) ξ⃗ = e^{-ω_m(ξ⃗) τ} · ℒ_m f ξ⃗`. -/
theorem yukawaLaplaceMode_timeShift (m : ℝ) {f : SchwartzSpace4}
    (hf : PositiveTimeSupported f) {τ : ℝ} (hτ : 0 ≤ τ) (ξ : EuclideanSpace3) :
    yukawaLaplaceMode m (timeShift τ f) ξ =
      Complex.ofReal (Real.exp (-yukawaDispersion m ξ * τ)) * yukawaLaplaceMode m f ξ := by
  unfold yukawaLaplaceMode
  simp_rw [spatialSliceFourier_timeShift]
  have hsub := integral_sub_right_eq_self (μ := (volume : Measure ℝ))
    (fun s : ℝ =>
      Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |s + τ|)) *
        spatialSliceFourier f ξ s)
    τ
  have hcongr : (∫ t : ℝ,
      Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |t|)) *
        spatialSliceFourier f ξ (t - τ)) =
      ∫ t : ℝ,
        Complex.ofReal (Real.exp (-yukawaDispersion m ξ * |(t - τ) + τ|)) *
          spatialSliceFourier f ξ (t - τ) := by
    congr 1 with t
    rw [sub_add_cancel]
  rw [hcongr, hsub, ← integral_const_mul]
  congr 1 with s
  by_cases hs : s ≤ 0
  · rw [spatialSliceFourier_eq_zero_of_nonpos hf ξ hs]
    simp
  push Not at hs
  rw [abs_of_pos (by linarith), abs_of_pos hs, mul_add, Real.exp_add, Complex.ofReal_mul]
  ring

/-- **Exact Dispersion-Resolved Semigroup Formula** and **Exponential Mass-Gap Decay Bound**:
Because `ω_m(ξ⃗) = √((2π)² ‖ξ⃗‖² + m²) ≥ m` for every spatial momentum `ξ⃗ ∈ ℝ³`, forward time
shift `τ ≥ 0` satisfies
`S_{2,m}(θf, timeShift τ f) ≤ e^{-m τ} S_{2,m}(θf, f)` for every positive-time `f`. -/
theorem yukawa_semigroup_decay {m : ℝ} (hm : 0 < m)
    {f : SchwartzSpace4} (hf : PositiveTimeSupported f) {τ : ℝ} (hτ : 0 ≤ τ) :
    (yukawaSchwartzTwoPoint m hm).S₂ (timeReflect f) (timeShift τ f) ≤
      Real.exp (-m * τ) * (yukawaSchwartzTwoPoint m hm).S₂ (timeReflect f) f := by
  simp only [yukawaSchwartzTwoPoint_S₂_apply, yukawaForm]
  rw [yukawaForm_timeReflect_eq_laplace hm hf (hf.timeShift hτ),
    yukawaForm_timeReflect_self_eq_laplace hm hf, ← integral_const_mul]
  have hint_lhs : Integrable (fun ξ : EuclideanSpace3 =>
      (2 * yukawaDispersion m ξ)⁻¹ *
        (starRingEnd ℂ (yukawaLaplaceMode m f ξ) *
          yukawaLaplaceMode m (timeShift τ f) ξ).re) := by
    have hc := Complex.reCLM.integrable_comp
      (integrable_yukawaLaplaceFiber hm hf (hf.timeShift hτ))
    refine hc.congr (Eventually.of_forall fun ξ => ?_)
    dsimp
    rw [mul_assoc, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
  refine integral_mono hint_lhs ((integrable_yukawaLaplaceNormSq hm hf).const_mul _) fun ξ => ?_
  dsimp
  rw [yukawaLaplaceMode_timeShift m hf hτ ξ]
  have hprod : (starRingEnd ℂ (yukawaLaplaceMode m f ξ) *
      (Complex.ofReal (Real.exp (-yukawaDispersion m ξ * τ)) * yukawaLaplaceMode m f ξ)).re =
      Real.exp (-yukawaDispersion m ξ * τ) * ‖yukawaLaplaceMode m f ξ‖ ^ 2 := by
    have hcomm : starRingEnd ℂ (yukawaLaplaceMode m f ξ) *
        (Complex.ofReal (Real.exp (-yukawaDispersion m ξ * τ)) * yukawaLaplaceMode m f ξ) =
        Complex.ofReal (Real.exp (-yukawaDispersion m ξ * τ)) *
          (yukawaLaplaceMode m f ξ * starRingEnd ℂ (yukawaLaplaceMode m f ξ)) := by ring
    rw [hcomm, Complex.mul_conj, Complex.normSq_eq_norm_sq,
      ← Complex.ofReal_mul, Complex.ofReal_re]
  rw [hprod]
  have hexp_le : Real.exp (-yukawaDispersion m ξ * τ) ≤ Real.exp (-m * τ) := by
    apply Real.exp_le_exp.mpr
    have hmω := le_yukawaDispersion hm.le ξ
    nlinarith
  have hnonneg : 0 ≤ (2 * yukawaDispersion m ξ)⁻¹ * ‖yukawaLaplaceMode m f ξ‖ ^ 2 :=
    mul_nonneg (inv_nonneg.mpr (mul_nonneg (by norm_num) (yukawaDispersion_pos hm ξ).le))
      (sq_nonneg _)
  calc (2 * yukawaDispersion m ξ)⁻¹ *
        (Real.exp (-yukawaDispersion m ξ * τ) * ‖yukawaLaplaceMode m f ξ‖ ^ 2)
      = Real.exp (-yukawaDispersion m ξ * τ) *
          ((2 * yukawaDispersion m ξ)⁻¹ * ‖yukawaLaplaceMode m f ξ‖ ^ 2) := by ring
    _ ≤ Real.exp (-m * τ) *
          ((2 * yukawaDispersion m ξ)⁻¹ * ‖yukawaLaplaceMode m f ξ‖ ^ 2) :=
        mul_le_mul_of_nonneg_right hexp_le hnonneg

/-- Strict positivity of the zero-spatial-momentum Laplace mode on `positiveTimeWitness`. -/
theorem yukawaLaplaceMode_positiveTimeWitness_zero_ne_zero {m : ℝ} (hm : 0 < m) :
    yukawaLaplaceMode m positiveTimeWitness 0 ≠ 0 := by
  rw [yukawaLaplaceMode_eq_prod_integral]
  have hdisp0 : yukawaDispersion m 0 = m := by
    unfold yukawaDispersion
    simp [Real.sqrt_sq hm.le]
  have hreal : (∫ p : ℝ × EuclideanSpace3,
      Complex.ofReal (Real.exp (-yukawaDispersion m 0 * |p.1|)) *
        (𝐞 (-⟪p.2, (0 : EuclideanSpace3)⟫) •
          (positiveTimeWitness (spacetimeSplit.symm p) : ℂ))) =
      Complex.ofReal (∫ x : Spacetime4,
        Real.exp (-m * |coord0 x|) * positiveTimeWitness x) := by
    rw [← measurePreserving_spacetimeSplit.symm.integral_comp
      spacetimeSplit.symm.measurableEmbedding, ← integral_complex_ofReal]
    congr 1 with p
    rcases p with ⟨t, y⟩
    simp [hdisp0, spacetimeSplit_symm_coord0]
  rw [hreal, Complex.ofReal_ne_zero]
  refine ne_of_gt ?_
  have hd : timeDisp 2 ∈ Function.support
      (fun x : Spacetime4 => Real.exp (-m * |coord0 x|) * positiveTimeWitness x) := by
    rw [Function.mem_support]
    have hpw : positiveTimeWitness (timeDisp 2) = PhysProof.OSSchwartz.unitBump 1 0 := by
      dsimp [positiveTimeWitness, timeDisp]
      rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply, sub_self]
    rw [hpw]
    exact mul_ne_zero (Real.exp_pos _).ne' (PhysProof.OSSchwartz.unitBump_pos_at_zero 1).ne'
  refine Continuous.integral_pos_of_hasCompactSupport_nonneg_ne_zero ?_ ?_ ?_ hd
  · exact (Real.continuous_exp.comp
      (continuous_const.mul (continuous_abs.comp coord0.continuous))).mul
      positiveTimeWitness.continuous
  · have hc : HasCompactSupport (fun x : Spacetime4 => positiveTimeWitness x) :=
      ((default : ContDiffBump (0 : Spacetime4)).hasCompactSupport_normed
        (μ := volume)).comp_homeomorph (Homeomorph.subRight (timeDisp 2))
    exact hc.mul_left
  · intro x
    refine mul_nonneg (Real.exp_pos _).le ?_
    dsimp [positiveTimeWitness]
    rw [PhysProof.OSSchwartz.shiftedBump, PhysProof.OSSchwartz.blockTranslate_apply]
    exact (default : ContDiffBump (0 : Spacetime4)).nonneg_normed _

/-- Strict reflection positivity `0 < S_{2,m}(θ positiveTimeWitness, positiveTimeWitness)` of
the 4D Yukawa 2-point functional. -/
theorem yukawa_positiveTimeWitness_pos {m : ℝ} (hm : 0 < m) :
    0 < (yukawaSchwartzTwoPoint m hm).S₂
      (timeReflect positiveTimeWitness) positiveTimeWitness := by
  simp only [yukawaSchwartzTwoPoint_S₂_apply, yukawaForm]
  rw [yukawaForm_timeReflect_self_eq_laplace hm positiveTimeWitness_supported]
  have hcont : Continuous (fun ξ : EuclideanSpace3 =>
      (2 * yukawaDispersion m ξ)⁻¹ * ‖yukawaLaplaceMode m positiveTimeWitness ξ‖ ^ 2) := by
    refine (Continuous.inv₀ (continuous_const.mul (yukawaDispersion_continuous m))
      fun ξ => (mul_pos (by norm_num) (yukawaDispersion_pos hm ξ)).ne').mul ?_
    exact (continuous_norm.comp (continuous_yukawaLaplaceMode m positiveTimeWitness)).pow 2
  refine integral_pos_of_integrable_nonneg_ne_zero hcont
    (integrable_yukawaLaplaceNormSq hm positiveTimeWitness_supported)
    (fun ξ => mul_nonneg
      (inv_nonneg.mpr (mul_nonneg (by norm_num) (yukawaDispersion_pos hm ξ).le)) (sq_nonneg _))
    (x := (0 : EuclideanSpace3)) ?_
  exact mul_ne_zero
    (inv_ne_zero (mul_pos (by norm_num) (yukawaDispersion_pos hm 0)).ne')
    (pow_ne_zero 2 (norm_ne_zero_iff.mpr (yukawaLaplaceMode_positiveTimeWitness_zero_ne_zero hm)))

theorem yukawa_connected_variance_pos {m : ℝ} (hm : 0 < m) :
    ((yukawaSchwartzTwoPoint m hm).S₁ positiveTimeWitness) ^ 2 <
      (yukawaSchwartzTwoPoint m hm).S₂
        (timeReflect positiveTimeWitness) positiveTimeWitness := by
  rw [yukawaSchwartzTwoPoint_S₁_apply, sq, zero_mul]
  exact yukawa_positiveTimeWitness_pos hm

/-- **`SchwartzOSMassGapHypotheses` Inhabitation by the O(4)-Invariant Yukawa Control**:
For every `m > 0`, `yukawaSchwartzTwoPoint m hm` satisfies all hypotheses of
`SchwartzOSMassGapHypotheses` in pure kernel. -/
theorem yukawa_satisfies_massGapHypotheses {m : ℝ} (hm : 0 < m) :
    SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint m hm) m where
  mass_pos := hm
  connected_variance_pos :=
    ⟨positiveTimeWitness, positiveTimeWitness_supported, yukawa_connected_variance_pos hm⟩
  connected_semigroup_decay f hf τ hτ := by
    simp only [yukawaSchwartzTwoPoint_S₁_apply, mul_zero, sq, sub_zero]
    exact yukawa_semigroup_decay hm hf hτ

/-- `yukawaSchwartzTwoPoint m hm` is strictly distinct from `zeroSchwartzTwoPoint`. -/
theorem yukawaSchwartzTwoPoint_ne_zero {m : ℝ} (hm : 0 < m) :
    yukawaSchwartzTwoPoint m hm ≠ zeroSchwartzTwoPoint := by
  intro h
  have hpos := yukawa_connected_variance_pos hm
  rw [h, zeroSchwartzTwoPoint_connected_variance_eq] at hpos
  exact lt_irrefl _ hpos

/-- `yukawaSchwartzTwoPoint m hm` is strictly distinct from `integralProductSchwartzTwoPoint`. -/
theorem yukawaSchwartzTwoPoint_ne_integralProduct {m : ℝ} (hm : 0 < m) :
    yukawaSchwartzTwoPoint m hm ≠ integralProductSchwartzTwoPoint := by
  intro h
  have hpos := yukawa_connected_variance_pos hm
  rw [h, integralProductSchwartzTwoPoint_connected_variance_eq] at hpos
  exact lt_irrefl _ hpos

/-- Rank-1 factorized bilinear 2-point form `(S₁ ⊗ S₁)(f, g) = S₁ f * S₁ g` on `𝓢(E, ℝ)`. -/
def productTwoPoint {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (S₁ : 𝓢(E, ℝ) →ₗ[ℝ] ℝ) : 𝓢(E, ℝ) →ₗ[ℝ] 𝓢(E, ℝ) →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ (fun f g => S₁ f * S₁ g)
    (fun f₁ f₂ g => by simp [map_add, add_mul])
    (fun c f g => by simp [map_smul, smul_eq_mul, mul_assoc])
    (fun f g₁ g₂ => by simp [map_add, mul_add])
    (fun c f g => by simp [map_smul, smul_eq_mul, mul_left_comm])

@[simp] theorem productTwoPoint_apply {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (S₁ : 𝓢(E, ℝ) →ₗ[ℝ] ℝ) (f g : 𝓢(E, ℝ)) :
    productTwoPoint S₁ f g = S₁ f * S₁ g := rfl

/-- **Rank-1 Cauchy-Schwarz Equality**: Every rank-1 product form `S₁ ⊗ S₁` satisfies
`((S₁ ⊗ S₁)(f₁, f₂))² = (S₁ ⊗ S₁)(f₁, f₁) * (S₁ ⊗ S₁)(f₂, f₂)` with **equality** for all
`f₁, f₂`. -/
theorem rankOne_cauchySchwarz_eq {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (S₁ : 𝓢(E, ℝ) →ₗ[ℝ] ℝ) (f₁ f₂ : 𝓢(E, ℝ)) :
    (productTwoPoint S₁ f₁ f₂) ^ 2 =
      productTwoPoint S₁ f₁ f₁ * productTwoPoint S₁ f₂ f₂ := by
  simp only [productTwoPoint_apply]
  ring

/-- Every `reflectedProductForm L` satisfies OS Cauchy-Schwarz with **equality** for all
`f₁, f₂`. -/
theorem reflectedRankOne_os_cauchySchwarz_eq
    (L : PhysProof.OSSchwartz.Functional 1) (f₁ f₂ : SchwartzSpace4) :
    (PhysProof.OSSchwartz.reflectedProductForm L (timeReflect f₁) f₂) ^ 2 =
      PhysProof.OSSchwartz.reflectedProductForm L (timeReflect f₁) f₁ *
        PhysProof.OSSchwartz.reflectedProductForm L (timeReflect f₂) f₂ := by
  unfold timeReflect
  simp only [PhysProof.OSSchwartz.reflectedProductForm_apply,
    PhysProof.OSSchwartz.timeReflect_involutive]
  ring

/-- `timeKernelForm` (`e^{-|x₀ - y₀|}`) satisfies OS Cauchy-Schwarz with **equality** on all
positive-time test functions `f₁, f₂`. -/
theorem timeKernelForm_os_cauchySchwarz_eq {f₁ f₂ : SchwartzSpace4}
    (hf₁ : PositiveTimeSupported f₁) (hf₂ : PositiveTimeSupported f₂) :
    (PhysProof.OSSchwartz.timeKernelForm (timeReflect f₁) f₂) ^ 2 =
      PhysProof.OSSchwartz.timeKernelForm (timeReflect f₁) f₁ *
        PhysProof.OSSchwartz.timeKernelForm (timeReflect f₂) f₂ := by
  unfold timeReflect
  rw [PhysProof.OSSchwartz.timeKernelForm_timeReflect_eq hf₁ hf₂,
    PhysProof.OSSchwartz.timeKernelForm_timeReflect_eq hf₁ hf₁,
    PhysProof.OSSchwartz.timeKernelForm_timeReflect_eq hf₂ hf₂]
  ring

/-- Purely spatial translation ray `r ↦ (0, r, 0, 0) ∈ Spacetime4` along the `x₁`-axis. -/
def spatialRay (r : ℝ) : Spacetime4 :=
  PiLp.single (β := fun _ : Fin (4 * 1) => ℝ) 2 (1 : Fin (4 * 1)) r

@[simp] theorem coord0_spatialRay (r : ℝ) : coord0 (spatialRay r) = 0 := by
  change Pi.single (M := fun _ : Fin (4 * 1) => ℝ) (1 : Fin (4 * 1)) r 0 = 0
  simp

theorem norm_spatialRay (r : ℝ) : ‖spatialRay r‖ = |r| := by
  unfold spatialRay
  rw [PiLp.norm_single, Real.norm_eq_abs]

theorem tendsto_spatialRay_cobounded :
    Tendsto spatialRay atTop (Bornology.cobounded Spacetime4) := by
  rw [← tendsto_norm_atTop_iff_cobounded]
  have h : Tendsto (fun r : ℝ => |r|) atTop atTop := tendsto_abs_atTop_atTop
  simpa only [norm_spatialRay] using h

theorem timeReflectConfig_spatialRay (r : ℝ) :
    PhysProof.OSSchwartz.timeReflectConfig 1 (spatialRay r) = spatialRay r := by
  apply (WithLp.equiv 2 (Fin (4 * 1) → ℝ)).injective
  funext i
  rw [PhysProof.OSSchwartz.timeReflectConfig_coord]
  split_ifs with hi
  · have hi0 : i = 0 := by
      ext
      change i.val = 0
      have hlt : i.val < 4 := i.isLt
      omega
    subst hi0
    change -Pi.single (M := fun _ : Fin (4 * 1) => ℝ) (1 : Fin (4 * 1)) r 0 =
      Pi.single (M := fun _ : Fin (4 * 1) => ℝ) (1 : Fin (4 * 1)) r 0
    simp
  · rfl

theorem timeReflect_translate_spatialRay (r : ℝ) (f : SchwartzSpace4) :
    timeReflect (translate (spatialRay r) f) = translate (spatialRay r) (timeReflect f) := by
  ext x
  simp only [timeReflect_apply, translate_apply]
  congr 1
  have hlin : PhysProof.OSSchwartz.timeReflectConfig 1 (x - spatialRay r) =
      PhysProof.OSSchwartz.timeReflectConfig 1 x -
        PhysProof.OSSchwartz.timeReflectConfig 1 (spatialRay r) :=
    map_sub (PhysProof.OSSchwartz.timeReflectLinearEquiv 1) x (spatialRay r)
  rw [hlin, timeReflectConfig_spatialRay]

theorem PositiveTimeSupported.translate_spatialRay {f : SchwartzSpace4}
    (hf : PositiveTimeSupported f) (r : ℝ) :
    PositiveTimeSupported (translate (spatialRay r) f) := by
  intro x ⟨k, hk⟩
  have hk0 : k = 0 := Subsingleton.elim k 0
  subst hk0
  rw [translate_apply]
  apply eq_zero_of_positiveTimeSupported hf
  rw [map_sub, coord0_spatialRay, sub_zero]
  exact hk

/-- **Strict Euclidean Cauchy-Schwarz Inequality (`yukawaTwoPoint_strict_cauchySchwarz`)**:
For every `m > 0`, there exist Schwartz test functions `f₁, f₂ : SchwartzSpace4` with
`(S_{2,m}(f₁, f₂))² < S_{2,m}(f₁, f₁) * S_{2,m}(f₂, f₂)` (`rank ≥ 2`). -/
theorem yukawaTwoPoint_strict_cauchySchwarz {m : ℝ} (hm : 0 < m) :
    ∃ f₁ f₂ : SchwartzSpace4,
      (yukawaForm m hm f₁ f₂) ^ 2 < yukawaForm m hm f₁ f₁ * yukawaForm m hm f₂ f₂ := by
  let f₁ : SchwartzSpace4 := schwartzUnitBump
  have hf₁_ne : f₁ ≠ 0 := by
    intro h0
    have := schwartzIntegral_unitBump
    rw [show schwartzUnitBump = f₁ from rfl, h0, map_zero] at this
    exact zero_ne_one this
  set c : ℝ := yukawaForm m hm f₁ f₁
  have hc_pos : 0 < c := yukawaFormGeneral_self_pos_of_ne_zero hm hf₁_ne
  have hlim : Tendsto (fun r : ℝ => yukawaForm m hm f₁ (translate (spatialRay r) f₁))
      atTop (𝓝 0) :=
    (yukawaFormGeneral_cluster hm f₁ f₁).comp tendsto_spatialRay_cobounded
  have hev : ∀ᶠ r : ℝ in atTop,
      |yukawaForm m hm f₁ (translate (spatialRay r) f₁)| < c / 2 := by
    have hball : Metric.ball (0 : ℝ) (c / 2) ∈ 𝓝 (0 : ℝ) :=
      Metric.ball_mem_nhds 0 (half_pos hc_pos)
    filter_upwards [hlim.eventually hball] with r hr
    simpa [Metric.mem_ball, Real.dist_eq] using hr
  obtain ⟨r, hr⟩ := hev.exists
  refine ⟨f₁, translate (spatialRay r) f₁, ?_⟩
  have hdiag : yukawaForm m hm (translate (spatialRay r) f₁) (translate (spatialRay r) f₁) = c :=
    yukawaForm_translation_invariant hm (spatialRay r) f₁ f₁
  rw [hdiag]
  have hsq : (yukawaForm m hm f₁ (translate (spatialRay r) f₁)) ^ 2 < (c / 2) ^ 2 :=
    sq_lt_sq.mpr (by rw [abs_of_pos (half_pos hc_pos)]; exact hr)
  nlinarith [hc_pos]

/-- **Strict Positive-Time OS Cauchy-Schwarz Inequality
(`yukawa_positiveTime_strict_cauchySchwarz`)**:
For every `m > 0`, there exist positive-time Schwartz test functions `f₁, f₂` with
`(S_{2,m}(θf₁, f₂))² < S_{2,m}(θf₁, f₁) * S_{2,m}(θf₂, f₂)`. -/
theorem yukawa_positiveTime_strict_cauchySchwarz {m : ℝ} (hm : 0 < m) :
    ∃ f₁ f₂ : SchwartzSpace4,
      PositiveTimeSupported f₁ ∧ PositiveTimeSupported f₂ ∧
        (yukawaForm m hm (timeReflect f₁) f₂) ^ 2 <
          yukawaForm m hm (timeReflect f₁) f₁ * yukawaForm m hm (timeReflect f₂) f₂ := by
  let f₁ : SchwartzSpace4 := positiveTimeWitness
  set c : ℝ := yukawaForm m hm (timeReflect f₁) f₁
  have hc_pos : 0 < c := yukawa_positiveTimeWitness_pos hm
  have hlim : Tendsto (fun r : ℝ =>
      yukawaForm m hm (timeReflect f₁) (translate (spatialRay r) f₁)) atTop (𝓝 0) :=
    (yukawaFormGeneral_cluster hm (timeReflect f₁) f₁).comp tendsto_spatialRay_cobounded
  have hev : ∀ᶠ r : ℝ in atTop,
      |yukawaForm m hm (timeReflect f₁) (translate (spatialRay r) f₁)| < c / 2 := by
    have hball : Metric.ball (0 : ℝ) (c / 2) ∈ 𝓝 (0 : ℝ) :=
      Metric.ball_mem_nhds 0 (half_pos hc_pos)
    filter_upwards [hlim.eventually hball] with r hr
    simpa [Metric.mem_ball, Real.dist_eq] using hr
  obtain ⟨r, hr⟩ := hev.exists
  refine ⟨f₁, translate (spatialRay r) f₁, positiveTimeWitness_supported,
    positiveTimeWitness_supported.translate_spatialRay r, ?_⟩
  have hdiag : yukawaForm m hm (timeReflect (translate (spatialRay r) f₁))
      (translate (spatialRay r) f₁) = c := by
    rw [timeReflect_translate_spatialRay,
      yukawaForm_translation_invariant hm (spatialRay r) (timeReflect f₁) f₁]
  rw [hdiag]
  have hsq : (yukawaForm m hm (timeReflect f₁) (translate (spatialRay r) f₁)) ^ 2 <
      (c / 2) ^ 2 :=
    sq_lt_sq.mpr (by rw [abs_of_pos (half_pos hc_pos)]; exact hr)
  nlinarith [hc_pos]

/-- **Impossibility of Rank-1 Factorization (`yukawaForm_ne_productTwoPoint`)**:
For every `m > 0` and **every** linear functional `S₁ : SchwartzSpace4 →ₗ[ℝ] ℝ` (even
discontinuous!), `yukawaForm m hm ≠ productTwoPoint S₁`. -/
theorem yukawaForm_ne_productTwoPoint {m : ℝ} (hm : 0 < m)
    (S₁ : SchwartzSpace4 →ₗ[ℝ] ℝ) :
    yukawaForm m hm ≠ productTwoPoint S₁ := by
  intro h
  obtain ⟨f₁, f₂, hlt⟩ := yukawaTwoPoint_strict_cauchySchwarz hm
  rw [h, rankOne_cauchySchwarz_eq] at hlt
  exact lt_irrefl _ hlt

/-- **Impossibility of Reflected Rank-1 Factorization (`yukawaForm_ne_reflectedProductForm`)**:
For every `m > 0` and every `L : Functional 1`, `yukawaForm m hm ≠ reflectedProductForm L`. -/
theorem yukawaForm_ne_reflectedProductForm {m : ℝ} (hm : 0 < m)
    (L : PhysProof.OSSchwartz.Functional 1) :
    yukawaForm m hm ≠ PhysProof.OSSchwartz.reflectedProductForm L := by
  intro h
  obtain ⟨f₁, f₂, _, _, hlt⟩ := yukawa_positiveTime_strict_cauchySchwarz hm
  rw [h, reflectedRankOne_os_cauchySchwarz_eq] at hlt
  exact lt_irrefl _ hlt

/-- **Distinctness from `timeKernelForm` (`yukawaForm_ne_timeKernelForm`)**:
`yukawaForm m hm` cannot equal `timeKernelForm` at any `m > 0`, because `timeKernelForm`
satisfies OS Cauchy-Schwarz with equality on positive-time test functions whereas `yukawaForm`
satisfies strict OS Cauchy-Schwarz. -/
theorem yukawaForm_ne_timeKernelForm {m : ℝ} (hm : 0 < m) :
    yukawaForm m hm ≠ PhysProof.OSSchwartz.timeKernelForm := by
  intro h
  obtain ⟨f₁, f₂, hf₁, hf₂, hlt⟩ := yukawa_positiveTime_strict_cauchySchwarz hm
  rw [h, timeKernelForm_os_cauchySchwarz_eq hf₁ hf₂] at hlt
  exact lt_irrefl _ hlt

/-- **Rank ≥ 2 of the Single-Order Yukawa OS Pre-Hilbert Quotient**:
Unlike `reflectedProductForm L` (rank `≤ 1`) and `timeKernelForm` (rank `= 1`) in
`SchwartzPositiveControls.lean`, the positive-time OS quotient of `yukawaForm m hm` has
dimension at least `2`. -/
theorem two_le_rank_osPreHilbert_yukawaForm {m : ℝ} (hm : 0 < m) :
    (2 : Cardinal) ≤ Module.rank ℝ
      (PhysProof.OSSchwartz.OSPreHilbert (yukawaForm m hm)
        (isOSReflectionPositive_yukawaForm hm)) := by
  have : Module.Free ℝ
      (PhysProof.OSSchwartz.OSPreHilbert (yukawaForm m hm)
        (isOSReflectionPositive_yukawaForm hm)) :=
    Module.Free.of_divisionRing ℝ _
  rw [Cardinal.two_le_iff_one_lt, ← not_le, rank_le_one_iff]
  rintro ⟨v₀, hv₀⟩
  obtain ⟨f₁, f₂, hf₁, hf₂, hlt⟩ := yukawa_positiveTime_strict_cauchySchwarz hm
  let u₁ := PhysProof.OSSchwartz.osQuotientMk (yukawaForm m hm)
    (isOSReflectionPositive_yukawaForm hm) ⟨f₁, hf₁⟩
  let u₂ := PhysProof.OSSchwartz.osQuotientMk (yukawaForm m hm)
    (isOSReflectionPositive_yukawaForm hm) ⟨f₂, hf₂⟩
  obtain ⟨c₁, hc₁⟩ := hv₀ u₁
  obtain ⟨c₂, hc₂⟩ := hv₀ u₂
  let ip := PhysProof.OSSchwartz.osInnerProduct (yukawaForm m hm)
    (isOSReflectionPositive_yukawaForm hm)
  have h12 : ip u₁ u₂ = yukawaForm m hm (timeReflect f₁) f₂ :=
    PhysProof.OSSchwartz.osInnerProduct_mk_mk _ _ ⟨f₁, hf₁⟩ ⟨f₂, hf₂⟩
  have h11 : ip u₁ u₁ = yukawaForm m hm (timeReflect f₁) f₁ :=
    PhysProof.OSSchwartz.osInnerProduct_mk_mk _ _ ⟨f₁, hf₁⟩ ⟨f₁, hf₁⟩
  have h22 : ip u₂ u₂ = yukawaForm m hm (timeReflect f₂) f₂ :=
    PhysProof.OSSchwartz.osInnerProduct_mk_mk _ _ ⟨f₂, hf₂⟩ ⟨f₂, hf₂⟩
  rw [← h12, ← h11, ← h22, ← hc₁, ← hc₂] at hlt
  simp only [ip, map_smul, LinearMap.smul_apply, smul_eq_mul] at hlt
  linarith [ (by ring :
    (c₁ * (c₂ * ip v₀ v₀)) ^ 2 = (c₁ * (c₁ * ip v₀ v₀)) * (c₂ * (c₂ * ip v₀ v₀))) ]

/-- Orthogonal coordinate swap `(x₀, x₁, x₂, x₃) ↦ (x₁, x₀, x₂, x₃)` in `O(4)`. -/
def swapTimeSpace01 : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4 :=
  LinearIsometryEquiv.piLpCongrLeft 2 ℝ ℝ (Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1)))

/-- **Explicit `O(4)` Symmetry Breaking of `massiveGaussianKernel`**:
Unlike `yukawaForm` (`yukawaForm_o4_invariant`), the axis-split kernel
`massiveGaussianKernel m (x, y) = exp(-m |x₀ - y₀| - (1/2) ‖x⃗ - y⃗‖²)` from
`SchwartzMassiveControl.lean` is **not** `O(4)`-invariant at any `m > 0`: swapping `x₀` and `x₁`
via `swapTimeSpace01 ∈ O(4)` at `x = timeDisp (2 * m + 1)` turns linear exponential decay
`exp(-m (2m + 1))` into Gaussian decay `exp(-(1/2)(2m + 1)²)`. -/
theorem massiveGaussianKernel_not_o4_invariant {m : ℝ} (hm : 0 < m) :
    ¬ ∀ (R : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4) (x : Spacetime4),
      massiveGaussianKernel m (R x, 0) = massiveGaussianKernel m (x, 0) := by
  intro hall
  let t : ℝ := 2 * m + 1
  have ht_pos : 0 < t := by dsimp [t]; linarith
  have hval := hall swapTimeSpace01 (timeDisp t)
  have hc0_rot : coord0 (swapTimeSpace01 (timeDisp t)) = 0 := by
    change (LinearIsometryEquiv.piLpCongrLeft 2 ℝ ℝ
      (Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))) (timeDisp t)).ofLp 0 = 0
    rw [LinearIsometryEquiv.piLpCongrLeft_apply]
    change (timeDisp t).ofLp ((Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))).symm 0) = 0
    rw [Equiv.symm_swap, Equiv.swap_apply_left]
    exact coord1_timeDisp t
  have hc1_rot : coord1 (swapTimeSpace01 (timeDisp t)) = t := by
    change (LinearIsometryEquiv.piLpCongrLeft 2 ℝ ℝ
      (Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))) (timeDisp t)).ofLp 1 = t
    rw [LinearIsometryEquiv.piLpCongrLeft_apply]
    change (timeDisp t).ofLp ((Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))).symm 1) = t
    rw [Equiv.symm_swap, Equiv.swap_apply_right]
    exact coord0_timeDisp t
  have hc2_rot : coord2 (swapTimeSpace01 (timeDisp t)) = 0 := by
    change (LinearIsometryEquiv.piLpCongrLeft 2 ℝ ℝ
      (Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))) (timeDisp t)).ofLp 2 = 0
    rw [LinearIsometryEquiv.piLpCongrLeft_apply]
    change (timeDisp t).ofLp ((Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))).symm 2) = 0
    rw [Equiv.symm_swap, Equiv.swap_apply_of_ne_of_ne (by decide) (by decide)]
    exact coord2_timeDisp t
  have hc3_rot : coord3 (swapTimeSpace01 (timeDisp t)) = 0 := by
    change (LinearIsometryEquiv.piLpCongrLeft 2 ℝ ℝ
      (Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))) (timeDisp t)).ofLp 3 = 0
    rw [LinearIsometryEquiv.piLpCongrLeft_apply]
    change (timeDisp t).ofLp ((Equiv.swap (0 : Fin (4 * 1)) (1 : Fin (4 * 1))).symm 3) = 0
    rw [Equiv.symm_swap, Equiv.swap_apply_of_ne_of_ne (by decide) (by decide)]
    exact coord3_timeDisp t
  unfold massiveGaussianKernel spatialSqDist at hval
  simp only [map_zero, sub_zero, hc0_rot, hc1_rot, hc2_rot, hc3_rot,
    coord0_timeDisp, coord1_timeDisp, coord2_timeDisp, coord3_timeDisp,
    abs_zero, abs_of_pos ht_pos] at hval
  have hexp_eq := Real.exp_injective hval
  dsimp [t] at hexp_eq
  nlinarith [hm]

/-! ## 5. Inline Verification, Concrete Examples, and Pure-Kernel / No-Sorry Guards -/

#check @yukawaFormGeneral
#check @yukawaFormGeneral_orthogonal_invariant
#check @yukawaFormGeneral_translate_invariant
#check @yukawaFormGeneral_self_pos_of_ne_zero
#check @yukawaFormGeneral_cluster
#check @integral_Ioi_exp_neg_mul_cos
#check @fourier_exp_neg_abs
#check @fourierInv_yukawaSlice
#check @yukawaForm_timeReflect_eq_laplace
#check @yukawaForm_reflection_pos
#check @yukawaForm_o4_invariant
#check @yukawaSchwartzTwoPoint
#check @yukawa_semigroup_decay
#check @yukawa_satisfies_massGapHypotheses
#check @rankOne_cauchySchwarz_eq
#check @yukawaTwoPoint_strict_cauchySchwarz
#check @yukawa_positiveTime_strict_cauchySchwarz
#check @yukawaForm_ne_productTwoPoint
#check @yukawaForm_ne_reflectedProductForm
#check @yukawaForm_ne_timeKernelForm
#check @two_le_rank_osPreHilbert_yukawaForm
#check @massiveGaussianKernel_not_o4_invariant

example :
    (∫ t : ℝ in Set.Ioi (0 : ℝ), Real.exp (-1 * t) * Real.cos (0 * t)) = 1 := by
  simpa using integral_Ioi_exp_neg_mul_cos one_pos 0

example : SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) 1 :=
  yukawa_satisfies_massGapHypotheses one_pos

example (R : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4) (f g : SchwartzSpace4) :
    yukawaForm 1 one_pos (schwartzOrthogonalPullback R f) (schwartzOrthogonalPullback R g) =
      yukawaForm 1 one_pos f g :=
  yukawaForm_o4_invariant one_pos R f g

example (S₁ : SchwartzSpace4 →ₗ[ℝ] ℝ) :
    yukawaForm 1 one_pos ≠ productTwoPoint S₁ :=
  yukawaForm_ne_productTwoPoint one_pos S₁

example :
    (2 : Cardinal) ≤ Module.rank ℝ
      (PhysProof.OSSchwartz.OSPreHilbert (yukawaForm 1 one_pos)
        (isOSReflectionPositive_yukawaForm one_pos)) :=
  two_le_rank_osPreHilbert_yukawaForm one_pos

example :
    ¬ ∀ (R : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4) (x : Spacetime4),
      massiveGaussianKernel 1 (R x, 0) = massiveGaussianKernel 1 (x, 0) :=
  massiveGaussianKernel_not_o4_invariant one_pos

assert_no_sorry schwartzComplexify
assert_no_sorry schwartzFourierReal
assert_no_sorry schwartzFourierReal_injective
assert_no_sorry schwartzOrthogonalPullback
assert_no_sorry schwartzFourierReal_orthogonal
assert_no_sorry schwartzFourierReal_compSubConst
assert_no_sorry yukawaMultiplier
assert_no_sorry yukawaIntegrand
assert_no_sorry integrable_yukawaIntegrand
assert_no_sorry yukawaFormGeneral
assert_no_sorry yukawaFormGeneral_symm
assert_no_sorry yukawaFormGeneral_continuous_right
assert_no_sorry yukawaFormGeneral_continuous_left
assert_no_sorry yukawaFormGeneral_self_nonneg
assert_no_sorry yukawaFormGeneral_self_pos_of_ne_zero
assert_no_sorry yukawaFormGeneral_self_eq_zero_iff
assert_no_sorry yukawaFormGeneral_orthogonal_invariant
assert_no_sorry yukawaFormGeneral_translate_invariant
assert_no_sorry yukawaFormGeneral_cluster
assert_no_sorry integral_Ioi_exp_neg_mul_cos
assert_no_sorry fourier_exp_neg_abs
assert_no_sorry fourierInv_yukawaSlice
assert_no_sorry spacetimeSplit
assert_no_sorry measurePreserving_spacetimeSplit
assert_no_sorry yukawaDispersion
assert_no_sorry spatialSliceFourier
assert_no_sorry schwartzFourierReal_spacetimeSplit_symm
assert_no_sorry conj_schwartzFourierReal_timeReflect
assert_no_sorry yukawaLaplaceMode
assert_no_sorry continuous_yukawaLaplaceMode
assert_no_sorry yukawaSlice_fubini_identity
assert_no_sorry yukawaForm_timeReflect_eq_laplace
assert_no_sorry yukawaForm_timeReflect_self_eq_laplace
assert_no_sorry yukawaForm_reflection_pos
assert_no_sorry yukawaForm
assert_no_sorry yukawaForm_o4_invariant
assert_no_sorry yukawaForm_reflection_symm
assert_no_sorry yukawaForm_translation_invariant
assert_no_sorry yukawaSchwartzTwoPoint
assert_no_sorry isOSReflectionPositive_yukawaForm
assert_no_sorry isBlockTranslateInvariant_yukawaForm
assert_no_sorry yukawaLaplaceMode_timeShift
assert_no_sorry yukawa_semigroup_decay
assert_no_sorry yukawa_positiveTimeWitness_pos
assert_no_sorry yukawa_connected_variance_pos
assert_no_sorry yukawa_satisfies_massGapHypotheses
assert_no_sorry yukawaSchwartzTwoPoint_ne_zero
assert_no_sorry yukawaSchwartzTwoPoint_ne_integralProduct
assert_no_sorry productTwoPoint
assert_no_sorry rankOne_cauchySchwarz_eq
assert_no_sorry reflectedRankOne_os_cauchySchwarz_eq
assert_no_sorry timeKernelForm_os_cauchySchwarz_eq
assert_no_sorry yukawaTwoPoint_strict_cauchySchwarz
assert_no_sorry yukawa_positiveTime_strict_cauchySchwarz
assert_no_sorry yukawaForm_ne_productTwoPoint
assert_no_sorry yukawaForm_ne_reflectedProductForm
assert_no_sorry yukawaForm_ne_timeKernelForm
assert_no_sorry two_le_rank_osPreHilbert_yukawaForm
assert_no_sorry swapTimeSpace01
assert_no_sorry massiveGaussianKernel_not_o4_invariant

assert_pure_kernel schwartzComplexify
assert_pure_kernel schwartzFourierReal
assert_pure_kernel schwartzFourierReal_injective
assert_pure_kernel schwartzOrthogonalPullback
assert_pure_kernel schwartzFourierReal_orthogonal
assert_pure_kernel schwartzFourierReal_compSubConst
assert_pure_kernel yukawaMultiplier
assert_pure_kernel yukawaIntegrand
assert_pure_kernel integrable_yukawaIntegrand
assert_pure_kernel yukawaFormGeneral
assert_pure_kernel yukawaFormGeneral_symm
assert_pure_kernel yukawaFormGeneral_continuous_right
assert_pure_kernel yukawaFormGeneral_continuous_left
assert_pure_kernel yukawaFormGeneral_self_nonneg
assert_pure_kernel yukawaFormGeneral_self_pos_of_ne_zero
assert_pure_kernel yukawaFormGeneral_self_eq_zero_iff
assert_pure_kernel yukawaFormGeneral_orthogonal_invariant
assert_pure_kernel yukawaFormGeneral_translate_invariant
assert_pure_kernel yukawaFormGeneral_cluster
assert_pure_kernel integral_Ioi_exp_neg_mul_cos
assert_pure_kernel fourier_exp_neg_abs
assert_pure_kernel fourierInv_yukawaSlice
assert_pure_kernel spacetimeSplit
assert_pure_kernel measurePreserving_spacetimeSplit
assert_pure_kernel yukawaDispersion
assert_pure_kernel spatialSliceFourier
assert_pure_kernel schwartzFourierReal_spacetimeSplit_symm
assert_pure_kernel conj_schwartzFourierReal_timeReflect
assert_pure_kernel yukawaLaplaceMode
assert_pure_kernel continuous_yukawaLaplaceMode
assert_pure_kernel yukawaSlice_fubini_identity
assert_pure_kernel yukawaForm_timeReflect_eq_laplace
assert_pure_kernel yukawaForm_timeReflect_self_eq_laplace
assert_pure_kernel yukawaForm_reflection_pos
assert_pure_kernel yukawaForm
assert_pure_kernel yukawaForm_o4_invariant
assert_pure_kernel yukawaForm_reflection_symm
assert_pure_kernel yukawaForm_translation_invariant
assert_pure_kernel yukawaSchwartzTwoPoint
assert_pure_kernel isOSReflectionPositive_yukawaForm
assert_pure_kernel isBlockTranslateInvariant_yukawaForm
assert_pure_kernel yukawaLaplaceMode_timeShift
assert_pure_kernel yukawa_semigroup_decay
assert_pure_kernel yukawa_positiveTimeWitness_pos
assert_pure_kernel yukawa_connected_variance_pos
assert_pure_kernel yukawa_satisfies_massGapHypotheses
assert_pure_kernel yukawaSchwartzTwoPoint_ne_zero
assert_pure_kernel yukawaSchwartzTwoPoint_ne_integralProduct
assert_pure_kernel productTwoPoint
assert_pure_kernel rankOne_cauchySchwarz_eq
assert_pure_kernel reflectedRankOne_os_cauchySchwarz_eq
assert_pure_kernel timeKernelForm_os_cauchySchwarz_eq
assert_pure_kernel yukawaTwoPoint_strict_cauchySchwarz
assert_pure_kernel yukawa_positiveTime_strict_cauchySchwarz
assert_pure_kernel yukawaForm_ne_productTwoPoint
assert_pure_kernel yukawaForm_ne_reflectedProductForm
assert_pure_kernel yukawaForm_ne_timeKernelForm
assert_pure_kernel two_le_rank_osPreHilbert_yukawaForm
assert_pure_kernel swapTimeSpace01
assert_pure_kernel massiveGaussianKernel_not_o4_invariant

end PhysProof.Physics.QFT.Axioms
