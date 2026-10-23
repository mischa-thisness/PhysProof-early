/-
Copyright (c) 2026 Michael R. Douglas. All rights reserved.
Released under Apache 2.0 license, reproduced at
META/axiom-minlos-support-2026-10-18/upstream/LICENSE.

Ported and adapted by Codex for PhysProof, 2026-10-18.
Source: mrdouglasny/bochner at 58405ecd328cf8383a1c0b53d37605fe61a0b3f6,
Minlos/SazonovTightness.lean (Gaussian averaging infrastructure),
Minlos/PietschBridge.lean (Hilbertian polarization and finite Pythagoras),
and Bochner/Sazonov.lean (quadratic form).
-/

import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.MeasureTheory.Measure.ProbabilityMeasure
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Positive
import Mathlib.Analysis.SpecialFunctions.Gaussian.FourierTransform
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Function.SpecialFunctions.RCLike
import Mathlib.Topology.Instances.RealVectorSpace
import Mathlib.Tactic
import PhysProof.Analysis.Measure.CylindricalBasic
import PhysProof.Util.AssertPureKernel

/-!
# Gaussian averaging and Hilbertian seminorm support for Minlos

These finite-dimensional Gaussian integral estimates and the polarization
identities for Hilbertian seminorms support the nuclear concentration proof.
They do not assume Minlos, positive-definite reconstruction or a measure on
the continuous dual. The imported cylindrical module supplies only definitions.
The port preserves the upstream mathematical statements at the project pin.
-/

open MeasureTheory Complex Filter Topology Set InnerProductSpace Function
open scoped Real FourierTransform BigOperators

noncomputable section

namespace PhysProof

/-- Quadratic form of a real continuous linear operator. -/
def quadForm {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]
    (S : H →L[ℝ] H) (x : H) : ℝ := @inner ℝ H _ x (S x)

section GaussianAveraging

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]
  [SecondCountableTopology V]

/-- Unnormalized isotropic Gaussian density with positive scale `σ`. -/
abbrev gaussDensity (σ : ℝ) (x : V) : ℝ :=
  Real.exp (-(1 / (2 * σ ^ 2)) * ‖x‖ ^ 2)

omit [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]
  [SecondCountableTopology V] in
lemma gaussDensity_nonneg' (σ : ℝ) (x : V) : 0 ≤ gaussDensity σ x :=
  Real.exp_nonneg _

omit [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]
  [SecondCountableTopology V] in
lemma gaussDensity_continuous' (σ : ℝ) : Continuous (gaussDensity (V := V) σ) := by
  unfold gaussDensity; fun_prop

omit [SecondCountableTopology V] in
lemma gaussDensity_integrable' (σ : ℝ) (hσ : 0 < σ) :
    Integrable (gaussDensity σ) (volume : Measure V) := by
  set b : ℝ := 1 / (2 * σ ^ 2)
  have hb : 0 < b := by positivity
  have hcint : Integrable (fun x : V => cexp (-(b : ℂ) * ↑(‖x‖ ^ 2))) := by
    have := GaussianFourier.integrable_cexp_neg_mul_sq_norm_add
      (show 0 < ((b : ℂ)).re by simp [hb]) (0 : ℂ) (0 : V)
    simp at this; convert this using 1; ext x; simp [Complex.ofReal_pow]
  have heq : gaussDensity (V := V) σ = fun x => ‖cexp (-(b : ℂ) * ↑(‖x‖ ^ 2))‖ := by
    ext x; unfold gaussDensity; rw [Complex.norm_exp]; congr 1
    simp only [Complex.neg_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
      mul_zero, sub_zero]; ring
  rw [heq]; exact hcint.norm

omit [SecondCountableTopology V] in
lemma gaussDensity_integral_pos' (σ : ℝ) (hσ : 0 < σ) :
    0 < ∫ x : V, gaussDensity σ x := by
  apply integral_pos_of_integrable_nonneg_nonzero (x := 0)
    (gaussDensity_continuous' σ) (gaussDensity_integrable' σ hσ)
    (fun x => gaussDensity_nonneg' σ x)
    (ne_of_gt (Real.exp_pos _))

omit [SecondCountableTopology V] in
private lemma gaussian_fourier_eq' (σ : ℝ) (hσ : 0 < σ) (y : V) :
    ∫ x : V, (gaussDensity σ x : ℂ) * cexp (↑(@inner ℝ V _ y x) * I) =
    ↑(∫ x : V, gaussDensity σ x) * cexp (-(σ ^ 2 * ‖y‖ ^ 2 / 2 : ℝ)) := by
  set b : ℝ := 1 / (2 * σ ^ 2) with hb_def
  have hb : 0 < b := by positivity
  have hb_re : 0 < ((b : ℂ)).re := by simp [hb]
  have step1 : (∫ x : V, (gaussDensity σ x : ℂ) * cexp (↑(@inner ℝ V _ y x) * I)) =
      ∫ x : V, cexp (-(b : ℂ) * ‖x‖ ^ 2 + I * ↑⟪y, x⟫_ℝ) := by
    congr 1; ext x
    rw [Complex.ofReal_exp, mul_comm (↑⟪y, x⟫_ℝ) I, ← exp_add]; congr 1
    rw [show (-(1 / (2 * σ ^ 2)) * ‖x‖ ^ 2 : ℝ) = -b * ‖x‖ ^ 2 from by rw [hb_def]]
    push_cast; ring
  rw [step1, GaussianFourier.integral_cexp_neg_mul_sq_norm_add hb_re I y]
  set n := Module.finrank ℝ V
  congr 1
  · have hgd : (∫ x : V, gaussDensity σ x) = (π / b) ^ ((n : ℝ) / 2) := by
      rw [show (∫ x : V, gaussDensity σ x) = ∫ x : V, Real.exp (-b * ‖x‖ ^ 2) from by
        congr 1]
      exact GaussianFourier.integral_rexp_neg_mul_sq_norm hb
    rw [hgd, ← Complex.ofReal_natCast n, ← Complex.ofReal_ofNat 2,
      ← Complex.ofReal_div, ← Complex.ofReal_div]
    exact (Complex.ofReal_cpow (le_of_lt (by positivity : (0 : ℝ) < π / b)) _).symm
  · congr 1; rw [I_sq]
    rw [show (b : ℂ) = 1 / (2 * (σ : ℂ) ^ 2) from by rw [hb_def]; push_cast; ring]
    push_cast; field_simp; ring

omit [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] [SecondCountableTopology V] in
private lemma exp_neg_sq_integrable_prob' (μ : ProbabilityMeasure V) (σ : ℝ) (_hσ : 0 < σ) :
    Integrable (fun y : V => Real.exp (-(σ ^ 2 * ‖y‖ ^ 2 / 2))) μ.toMeasure := by
  apply (integrable_const (1 : ℝ)).mono'
    (by fun_prop : Continuous (fun y : V =>
      Real.exp (-(σ ^ 2 * ‖y‖ ^ 2 / 2)))).aestronglyMeasurable
  filter_upwards with y
  simp only [Real.norm_eq_abs, abs_of_nonneg (Real.exp_nonneg _)]
  rw [← Real.exp_zero]
  exact Real.exp_le_exp_of_le (by nlinarith [sq_nonneg σ, sq_nonneg ‖y‖])

omit [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] [SecondCountableTopology V] in
private lemma cexp_neg_sq_integrable_prob' (μ : ProbabilityMeasure V) (σ : ℝ) (_hσ : 0 < σ) :
    Integrable (fun y : V => cexp (-(σ ^ 2 * ‖y‖ ^ 2 / 2 : ℝ))) μ.toMeasure := by
  have : (fun y : V => cexp (-(σ ^ 2 * ‖y‖ ^ 2 / 2 : ℝ))) =
      fun y => (Real.exp (-(σ ^ 2 * ‖y‖ ^ 2 / 2)) : ℂ) := by
    ext y; rw [← Complex.ofReal_neg, ← Complex.ofReal_exp]
  rw [this]
  exact (exp_neg_sq_integrable_prob' μ σ ‹_›).ofReal

lemma gaussDensity_mul_charFun_re_integrable' (μ : ProbabilityMeasure V)
    (φ : V → ℂ) (hφ : ∀ t, charFun μ.toMeasure t = φ t) (σ : ℝ) (hσ : 0 < σ) :
    Integrable (fun x : V => gaussDensity σ x * (φ x).re) volume := by
  have heq : (fun x => gaussDensity σ x * (φ x).re) =
      fun x => gaussDensity σ x * (charFun μ.toMeasure x).re := by
    ext x; rw [hφ]
  rw [heq]
  apply Integrable.mono' (gaussDensity_integrable' σ hσ)
    (((by fun_prop : Measurable (gaussDensity (V := V) σ)).mul
      (Measurable.re measurable_charFun)).aestronglyMeasurable)
  filter_upwards with x
  simp only [Pi.mul_apply]
  rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (gaussDensity_nonneg' σ x)]
  exact mul_le_of_le_one_right (gaussDensity_nonneg' σ x)
    (abs_re_le_norm _ |>.trans (norm_charFun_le_one (μ := μ.toMeasure) x))

private lemma gaussDensity_mul_charFun_integrable' (μ : ProbabilityMeasure V)
    (φ : V → ℂ) (hφ : ∀ t, charFun μ.toMeasure t = φ t) (σ : ℝ) (hσ : 0 < σ) :
    Integrable (fun x : V => (gaussDensity σ x : ℂ) * φ x) volume := by
  have heq : (fun x => (gaussDensity σ x : ℂ) * φ x) =
      fun x => (gaussDensity σ x : ℂ) * charFun μ.toMeasure x := by
    ext x; rw [hφ]
  rw [heq]
  apply Integrable.mono' (gaussDensity_integrable' σ hσ)
    ((Complex.measurable_ofReal.comp (by fun_prop : Measurable (gaussDensity (V := V) σ))
      |>.mul measurable_charFun).aestronglyMeasurable)
  filter_upwards with x
  simp only [Pi.mul_apply, Function.comp_apply, norm_mul, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (gaussDensity_nonneg' σ x)]
  exact mul_le_of_le_one_right (gaussDensity_nonneg' σ x)
    (norm_charFun_le_one (μ := μ.toMeasure) x)

/-- Fubini identity for Gaussian averaging:
    ∫_μ (1-exp(-σ²‖y‖²/2)) = C⁻¹ ∫ exp(-b‖x‖²) Re(1-φ(x)) dx. -/
theorem fubini_gaussian_charFun
    (μ : ProbabilityMeasure V) (φ : V → ℂ)
    (hφ : ∀ t, charFun μ.toMeasure t = φ t) (σ : ℝ) (hσ : 0 < σ) :
    ∫ y, (1 - Real.exp (-(σ ^ 2 * ‖y‖ ^ 2 / 2))) ∂μ.toMeasure =
    (∫ x : V, gaussDensity σ x)⁻¹ *
      ∫ x : V, gaussDensity σ x * (1 - (φ x).re) := by
  set C := ∫ x : V, gaussDensity σ x
  have hC_pos : 0 < C := gaussDensity_integral_pos' σ hσ
  have hC_ne : C ≠ 0 := ne_of_gt hC_pos
  have hexp_int := exp_neg_sq_integrable_prob' μ σ hσ
  have hcexp_int := cexp_neg_sq_integrable_prob' μ σ hσ
  have hgdre_int := gaussDensity_mul_charFun_re_integrable' μ φ hφ σ hσ
  have hgdphi_int := gaussDensity_mul_charFun_integrable' μ φ hφ σ hσ
  have norm_bound : ∀ y x : V,
      ‖(gaussDensity σ x : ℂ) * cexp (↑⟪y, x⟫_ℝ * I)‖ = gaussDensity σ x := by
    intro y x
    rw [norm_mul, Complex.norm_real, Complex.norm_exp,
      show (↑⟪y, x⟫_ℝ * I : ℂ).re = 0 from by simp [Complex.mul_re], Real.exp_zero,
      mul_one, Real.norm_eq_abs, abs_of_nonneg (gaussDensity_nonneg' σ x)]
  suffices key : C * ∫ y, Real.exp (-(σ ^ 2 * ‖y‖ ^ 2 / 2)) ∂μ.toMeasure =
      ∫ x, gaussDensity σ x * (φ x).re by
    rw [integral_sub (integrable_const 1) hexp_int]
    simp only [integral_const, Measure.real, measure_univ, ENNReal.toReal_one, one_smul]
    rw [show (fun x : V => gaussDensity σ x * (1 - (φ x).re)) =
      (fun x => gaussDensity σ x - gaussDensity σ x * (φ x).re) from by ext x; ring]
    rw [integral_sub (gaussDensity_integrable' σ hσ) hgdre_int,
      mul_sub, inv_mul_cancel₀ hC_ne]
    congr 1
    rw [← key, ← mul_assoc, inv_mul_cancel₀ hC_ne, one_mul]
  -- Product integrability
  have hprod : Integrable (uncurry (fun (y : V) (x : V) =>
      (gaussDensity σ x : ℂ) * cexp (↑⟪y, x⟫_ℝ * I)))
      (μ.toMeasure.prod volume) := by
    rw [integrable_prod_iff
      (by fun_prop : Continuous (uncurry fun (y : V) (x : V) =>
        (↑(gaussDensity σ x) : ℂ) * cexp (↑⟪y, x⟫_ℝ * I))).aestronglyMeasurable]
    constructor
    · filter_upwards with y
      apply Integrable.mono' (gaussDensity_integrable' σ hσ)
        (by fun_prop : Continuous (fun x : V =>
          (↑(gaussDensity σ x) : ℂ) * cexp (↑⟪y, x⟫_ℝ * I))).aestronglyMeasurable
      filter_upwards with x
      rw [norm_bound]
    · have : (fun y : V => ∫ x, ‖uncurry (fun (y : V) (x : V) =>
            (gaussDensity σ x : ℂ) * cexp (↑⟪y, x⟫_ℝ * I)) (y, x)‖ ∂volume) =
          fun _ => ∫ x : V, gaussDensity σ x := by
        ext y; congr 1; ext x
        simp only [Function.uncurry_apply_pair, norm_bound]
      rw [this]; exact integrable_const _
  have fubini := integral_integral_swap hprod
  have lhs_eq : ∫ y, (∫ x, (gaussDensity σ x : ℂ) * cexp (↑⟪y, x⟫_ℝ * I)) ∂μ.toMeasure =
      ↑C * ∫ y, cexp (-(σ ^ 2 * ‖y‖ ^ 2 / 2 : ℝ)) ∂μ.toMeasure := by
    trans ∫ y, (↑C : ℂ) * cexp (-(σ ^ 2 * ‖y‖ ^ 2 / 2 : ℝ)) ∂μ.toMeasure
    · congr 1; ext y; exact gaussian_fourier_eq' σ hσ y
    · exact integral_const_mul _ _
  have rhs_eq : ∫ x, (∫ y, (gaussDensity σ x : ℂ) * cexp (↑⟪y, x⟫_ℝ * I) ∂μ.toMeasure) =
      ∫ x, (gaussDensity σ x : ℂ) * φ x := by
    congr 1; ext x
    trans (↑(gaussDensity σ x) : ℂ) * ∫ y, cexp (↑⟪y, x⟫_ℝ * I) ∂μ.toMeasure
    · exact integral_const_mul _ _
    · congr 1
      show ∫ y, cexp (↑⟪y, x⟫_ℝ * I) ∂μ.toMeasure = φ x
      rw [← hφ x]; rfl
  have key_complex : ↑C * ∫ y, cexp (-(σ ^ 2 * ‖y‖ ^ 2 / 2 : ℝ)) ∂μ.toMeasure =
      ∫ x, (gaussDensity σ x : ℂ) * φ x := by
    rw [← lhs_eq, fubini, rhs_eq]
  have integral_re_eq : ∀ {f : V → ℂ} {ν : Measure V}, Integrable f ν →
      (∫ x, f x ∂ν).re = ∫ x, (f x).re ∂ν := by
    intro f ν hf
    exact (Complex.reCLM.integral_comp_comm hf).symm
  calc C * ∫ y, Real.exp (-(σ ^ 2 * ‖y‖ ^ 2 / 2)) ∂μ.toMeasure
      = (↑C * ∫ y, cexp (-(σ ^ 2 * ‖y‖ ^ 2 / 2 : ℝ)) ∂μ.toMeasure).re := by
        rw [re_ofReal_mul]; congr 1
        rw [integral_re_eq hcexp_int]
        congr 1; ext y
        rw [← Complex.ofReal_neg, ← Complex.ofReal_exp, Complex.ofReal_re]
    _ = (∫ x, (gaussDensity σ x : ℂ) * φ x).re := by rw [key_complex]
    _ = ∫ x, gaussDensity σ x * (φ x).re := by
        rw [integral_re_eq hgdphi_int]
        congr 1; ext x; exact re_ofReal_mul _ _

omit [SecondCountableTopology V] in
/-- The real Gaussian integral formula as a function of parameter c. -/
private lemma gaussian_real_formula' (b : ℝ) (hb : 0 < b) (w : V) (c : ℝ) :
    ∫ x : V, Real.exp (-b * ‖x‖ ^ 2 + c * @inner ℝ V _ w x) =
    (∫ x : V, Real.exp (-b * ‖x‖ ^ 2)) * Real.exp (c ^ 2 * ‖w‖ ^ 2 / (4 * b)) := by
  have hb_re : 0 < ((b : ℂ)).re := by simp [hb]
  rw [← Complex.ofReal_inj, Complex.ofReal_mul, Complex.ofReal_exp]
  have lift1 : (↑(∫ x : V, rexp (-b * ‖x‖ ^ 2 + c * ⟪w, x⟫_ℝ)) : ℂ) =
      ∫ x : V, cexp (-(b : ℂ) * ‖x‖ ^ 2 + ↑c * ↑⟪w, x⟫_ℝ) := by
    change ofRealLI (∫ x, _) = _
    rw [← ofRealLI.integral_comp_comm]
    congr 1; ext x; simp [Complex.ofRealLI_apply]
  have lift0 : (↑(∫ x : V, rexp (-b * ‖x‖ ^ 2)) : ℂ) =
      ∫ x : V, cexp (-(b : ℂ) * ‖x‖ ^ 2) := by
    change ofRealLI (∫ x, _) = _
    rw [← ofRealLI.integral_comp_comm]
    congr 1; ext x; simp [Complex.ofRealLI_apply]
  rw [lift1, lift0]
  rw [GaussianFourier.integral_cexp_neg_mul_sq_norm_add hb_re (c : ℂ) w,
    GaussianFourier.integral_cexp_neg_mul_sq_norm hb_re]
  congr 1; push_cast; ring

private lemma id_le_sinh' {t : ℝ} (ht : 0 ≤ t) : t ≤ Real.sinh t := by
  have hmono : MonotoneOn (fun x => Real.sinh x - x) (Set.Ici 0) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
    · exact (Real.continuous_sinh.sub continuous_id).continuousOn
    · intro x _
      exact ((Real.hasDerivAt_sinh x).sub (hasDerivAt_id x)).differentiableAt.differentiableWithinAt
    · intro x _
      have hd : HasDerivAt (fun y => Real.sinh y - y) (Real.cosh x - 1) x :=
        (Real.hasDerivAt_sinh x).sub (hasDerivAt_id x)
      rw [hd.deriv]
      linarith [Real.one_le_cosh x]
  have h0 : Real.sinh 0 - 0 = 0 := by simp [Real.sinh_zero]
  have := hmono (Set.mem_Ici.mpr le_rfl) (Set.mem_Ici.mpr ht) ht
  linarith [h0]

private lemma half_sq_le_cosh_sub_one' (x : ℝ) : x ^ 2 / 2 ≤ Real.cosh x - 1 := by
  suffices key : (x / 2) ^ 2 ≤ Real.sinh (x / 2) ^ 2 by
    have h1 := Real.cosh_two_mul (x / 2)
    rw [show 2 * (x / 2) = x from by ring] at h1
    nlinarith [Real.cosh_sq (x / 2)]
  set t := x / 2
  suffices h : 0 ≤ (Real.sinh t + t) * (Real.sinh t - t) by nlinarith [sq_sub_sq (Real.sinh t) t]
  by_cases ht : 0 ≤ t
  · have h1 := id_le_sinh' ht
    exact mul_nonneg (by linarith) (by linarith)
  · push Not at ht
    have h1 : Real.sinh t ≤ t := by
      have := id_le_sinh' (by linarith : 0 ≤ -t)
      rw [Real.sinh_neg] at this; linarith
    have h2 : Real.sinh t ≤ 0 := by
      have := id_le_sinh' (by linarith : 0 ≤ -t)
      rw [Real.sinh_neg] at this; linarith
    have ha : Real.sinh t + t ≤ 0 := by linarith
    have hb : Real.sinh t - t ≤ 0 := by linarith
    exact mul_nonneg_of_nonpos_of_nonpos ha hb

omit [SecondCountableTopology V] in
private lemma gaussDensity_mul_exp_inner_integrable' (σ : ℝ) (hσ : 0 < σ) (w : V) (c : ℝ) :
    Integrable (fun x : V => gaussDensity σ x * rexp (c * @inner ℝ V _ w x)) volume := by
  set b := 1 / (2 * σ ^ 2)
  have hb : 0 < b := by positivity
  have hb_re : 0 < ((b : ℂ)).re := by simp [hb]
  have hci := GaussianFourier.integrable_cexp_neg_mul_sq_norm_add hb_re (c : ℂ) w
  rw [show (fun x : V => gaussDensity σ x * rexp (c * @inner ℝ V _ w x)) =
    fun x => rexp (-b * ‖x‖ ^ 2 + c * @inner ℝ V _ w x) from by
    ext x; unfold gaussDensity; rw [← Real.exp_add]]
  have : (fun x : V => rexp (-b * ‖x‖ ^ 2 + c * @inner ℝ V _ w x)) =
      fun x => ‖cexp (-(b : ℂ) * ‖x‖ ^ 2 + ↑c * ↑⟪w, x⟫_ℝ)‖ := by
    ext x; rw [Complex.norm_exp]
    congr 1
    have : (-(b : ℂ) * ↑‖x‖ ^ 2 + ↑c * ↑⟪w, x⟫_ℝ) = ↑(-b * ‖x‖ ^ 2 + c * ⟪w, x⟫_ℝ) := by
      push_cast; ring
    rw [this, Complex.ofReal_re]
  rw [this]; exact hci.norm

omit [SecondCountableTopology V] in
private lemma gaussDensity_exp_inner_integral' (σ : ℝ) (hσ : 0 < σ) (w : V) (c : ℝ) :
    ∫ x : V, gaussDensity σ x * rexp (c * @inner ℝ V _ w x) =
    (∫ x : V, gaussDensity σ x) * rexp (c ^ 2 * σ ^ 2 * ‖w‖ ^ 2 / 2) := by
  set b := 1 / (2 * σ ^ 2) with hb_def
  have hb : 0 < b := by positivity
  have h := gaussian_real_formula' b hb w c
  have lhs_eq : (fun x : V => gaussDensity σ x * rexp (c * @inner ℝ V _ w x)) =
      fun x => rexp (-b * ‖x‖ ^ 2 + c * @inner ℝ V _ w x) := by
    ext x; unfold gaussDensity; rw [← Real.exp_add]
  have rhs_eq : c ^ 2 * σ ^ 2 * ‖w‖ ^ 2 / 2 = c ^ 2 * ‖w‖ ^ 2 / (4 * b) := by
    rw [hb_def]; field_simp; ring
  rw [lhs_eq, h, rhs_eq]

private lemma tendsto_exp_slope' (A : ℝ) :
    Filter.Tendsto (fun t => (rexp (t * A) - 1) / t) (nhdsWithin (0 : ℝ) (Set.Ioi 0))
      (nhds A) := by
  have hd : HasDerivAt (fun t => rexp (t * A) - 1) A 0 := by
    have h1 : HasDerivAt (fun t => rexp (t * A)) A 0 := by
      have := (Real.hasDerivAt_exp (0 * A)).comp (0 : ℝ)
        ((hasDerivAt_id (0 : ℝ)).mul_const A)
      simp [zero_mul, Real.exp_zero] at this; exact this
    have h2 : HasDerivAt (fun _ : ℝ => (1 : ℝ)) 0 0 := hasDerivAt_const 0 1
    exact (h1.sub h2).congr_deriv (by ring)
  have := hd.tendsto_slope_zero_right
  simp only [zero_add, zero_mul, Real.exp_zero, sub_self, sub_zero] at this
  exact this.congr fun t => by rw [smul_eq_mul, ← div_eq_inv_mul]

omit [SecondCountableTopology V] in
private lemma gaussDensity_mul_cosh_integrable' (σ : ℝ) (hσ : 0 < σ) (w : V) (c : ℝ) :
    Integrable (fun x : V => gaussDensity σ x * Real.cosh (c * @inner ℝ V _ w x)) volume := by
  have : (fun x : V => gaussDensity σ x * Real.cosh (c * @inner ℝ V _ w x)) =
      fun x => (gaussDensity σ x * rexp (c * @inner ℝ V _ w x) +
        gaussDensity σ x * rexp (-(c * @inner ℝ V _ w x))) / 2 := by
    ext x; rw [Real.cosh_eq]; ring
  rw [this]
  apply Integrable.div_const
  have : (fun x : V => gaussDensity σ x * rexp (c * @inner ℝ V _ w x) +
      gaussDensity σ x * rexp (-(c * @inner ℝ V _ w x))) =
    fun x => gaussDensity σ x * rexp (c * @inner ℝ V _ w x) +
      gaussDensity σ x * rexp ((-c) * @inner ℝ V _ w x) := by
    ext x; congr 1; congr 1; ring_nf
  rw [this]
  exact (gaussDensity_mul_exp_inner_integrable' σ hσ w c).add
    (gaussDensity_mul_exp_inner_integrable' σ hσ w (-c))

omit [SecondCountableTopology V] in
private lemma gaussDensity_cosh_integral' (σ : ℝ) (hσ : 0 < σ) (w : V) (c : ℝ) :
    ∫ x : V, gaussDensity σ x * Real.cosh (c * @inner ℝ V _ w x) =
    (∫ x : V, gaussDensity σ x) * rexp (c ^ 2 * σ ^ 2 * ‖w‖ ^ 2 / 2) := by
  have step1 : (fun x : V => gaussDensity σ x * Real.cosh (c * @inner ℝ V _ w x)) =
      fun x => (gaussDensity σ x * rexp (c * @inner ℝ V _ w x) +
        gaussDensity σ x * rexp (-(c * @inner ℝ V _ w x))) / 2 := by
    ext x; rw [Real.cosh_eq]; ring
  have hint_neg : Integrable (fun x : V => gaussDensity σ x *
      rexp (-(c * @inner ℝ V _ w x))) volume :=
    (gaussDensity_mul_exp_inner_integrable' σ hσ w (-c)).congr
      (Eventually.of_forall fun x => by show _ = _; ring_nf)
  rw [step1, integral_div, integral_add
    (gaussDensity_mul_exp_inner_integrable' σ hσ w c) hint_neg]
  have hrw : ∫ x : V, gaussDensity σ x * rexp (-(c * @inner ℝ V _ w x)) =
      ∫ x : V, gaussDensity σ x * rexp ((-c) * @inner ℝ V _ w x) :=
    integral_congr_ae (Eventually.of_forall fun x => by ring_nf)
  rw [gaussDensity_exp_inner_integral' σ hσ w c, hrw,
    gaussDensity_exp_inner_integral' σ hσ w (-c),
    show (-c) ^ 2 = c ^ 2 from by ring]; ring

private lemma gaussDensity_mul_inner_sq_integrable' (σ : ℝ) (hσ : 0 < σ) (w : V) :
    Integrable (fun x : V => gaussDensity σ x * (@inner ℝ V _ w x) ^ 2) volume := by
  apply ((gaussDensity_mul_cosh_integrable' σ hσ w 1).const_mul 2).mono'
    (by fun_prop : AEStronglyMeasurable
      (fun x : V => gaussDensity σ x * (@inner ℝ V _ w x) ^ 2) volume)
  filter_upwards with x
  rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (gaussDensity_nonneg' σ x)]
  show gaussDensity σ x * |(@inner ℝ V _ w x) ^ 2| ≤
    2 * (gaussDensity σ x * Real.cosh (1 * @inner ℝ V _ w x))
  rw [abs_of_nonneg (sq_nonneg _), one_mul]
  nlinarith [half_sq_le_cosh_sub_one' (@inner ℝ V _ w x),
    Real.one_le_cosh (@inner ℝ V _ w x),
    gaussDensity_nonneg' σ x, Real.cosh_pos (@inner ℝ V _ w x)]

private lemma gaussian_inner_sq_le' (σ : ℝ) (hσ : 0 < σ) (w : V) :
    ∫ x : V, gaussDensity σ x * (@inner ℝ V _ w x) ^ 2 ≤
    (∫ x : V, gaussDensity σ x) * (σ ^ 2 * ‖w‖ ^ 2) := by
  set C := ∫ x : V, gaussDensity σ x
  set I := ∫ x : V, gaussDensity σ x * (@inner ℝ V _ w x) ^ 2
  set A := σ ^ 2 * ‖w‖ ^ 2 / 2 with hA_def
  have hC_pos : 0 < C := gaussDensity_integral_pos' σ hσ
  have step1 : ∀ t : ℝ, 0 < t → I ≤ 2 * C * (rexp (t * A) - 1) / t := by
    intro t ht
    rw [le_div_iff₀ ht, mul_comm I t]
    set c := Real.sqrt t
    have hc : c ^ 2 = t := Real.sq_sqrt (le_of_lt ht)
    have htI : t * I = ∫ x : V, gaussDensity σ x * (c * @inner ℝ V _ w x) ^ 2 := by
      rw [show t = c ^ 2 from hc.symm, ← integral_const_mul]; congr 1; ext x; ring
    rw [htI]
    calc ∫ x, gaussDensity σ x * (c * @inner ℝ V _ w x) ^ 2
        ≤ ∫ x, gaussDensity σ x * (2 * (Real.cosh (c * @inner ℝ V _ w x) - 1)) := by
          apply integral_mono
            ((gaussDensity_mul_inner_sq_integrable' σ hσ w).const_mul (c ^ 2) |>.congr
              (Eventually.of_forall fun x => by show _ = _; ring))
            ((gaussDensity_mul_cosh_integrable' σ hσ w c).sub
              (gaussDensity_integrable' σ hσ) |>.const_mul 2 |>.congr
              (Eventually.of_forall fun x => by simp only [Pi.sub_apply]; ring))
            fun x => mul_le_mul_of_nonneg_left
              (by nlinarith [half_sq_le_cosh_sub_one' (c * @inner ℝ V _ w x)])
              (gaussDensity_nonneg' σ x)
      _ = 2 * C * (rexp (t * A) - 1) := by
          have step_a : ∫ x : V, gaussDensity σ x *
              (2 * (Real.cosh (c * @inner ℝ V _ w x) - 1)) =
              2 * ∫ x : V, (gaussDensity σ x * Real.cosh (c * @inner ℝ V _ w x) -
                gaussDensity σ x) := by
            rw [← integral_const_mul]; congr 1; ext x; ring
          rw [step_a, integral_sub (gaussDensity_mul_cosh_integrable' σ hσ w c)
            (gaussDensity_integrable' σ hσ), gaussDensity_cosh_integral' σ hσ w c, hc]
          have : rexp (t * σ ^ 2 * ‖w‖ ^ 2 / 2) = rexp (t * A) := by
            congr 1; rw [hA_def]; ring
          rw [this]; ring
  have step2 : Filter.Tendsto (fun t => 2 * C * (rexp (t * A) - 1) / t)
      (nhdsWithin (0 : ℝ) (Set.Ioi 0)) (nhds (C * (σ ^ 2 * ‖w‖ ^ 2))) := by
    have htarget : C * (σ ^ 2 * ‖w‖ ^ 2) = 2 * C * A := by rw [hA_def]; ring
    rw [htarget]
    have : (fun t => 2 * C * (rexp (t * A) - 1) / t) =
        (fun t => 2 * C * ((rexp (t * A) - 1) / t)) := by ext t; ring
    rw [this]
    exact (tendsto_exp_slope' A).const_mul (2 * C)
  exact ge_of_tendsto step2 (eventually_nhdsWithin_of_forall fun t ht => step1 t ht)

/-- Gaussian second moment bound:
    C⁻¹ ∫ exp(-b‖x‖²) ⟪x,Sx⟫ dx ≤ σ²·Tr(S).
    Uses spectral decomposition to reduce to single-direction bounds. -/
theorem gaussian_quadForm_integral_le
    (σ : ℝ) (hσ : 0 < σ)
    (S : V →L[ℝ] V) (hS : S.IsPositive)
    (T : ℝ) (_hT : 0 ≤ T)
    (h_trace : ∀ (ι : Type*) [Fintype ι] (b : OrthonormalBasis ι ℝ V),
      ∑ i, @inner ℝ V _ (b i) (S (b i)) ≤ T) :
    (∫ x : V, gaussDensity σ x)⁻¹ *
      ∫ x : V, gaussDensity σ x * quadForm S x ≤ σ ^ 2 * T := by
  set C := ∫ x : V, gaussDensity σ x
  have hC_pos : 0 < C := gaussDensity_integral_pos' σ hσ
  set n := Module.finrank ℝ V
  -- Spectral decomposition
  have hLPos : (S : V →ₗ[ℝ] V).IsPositive := hS.toLinearMap
  have hSym := hLPos.isSymmetric
  set b := hSym.eigenvectorBasis rfl
  set ev := hSym.eigenvalues rfl
  have hevnonneg : ∀ i, 0 ≤ ev i := hLPos.nonneg_eigenvalues rfl
  -- Key: ⟪e_i, Sx⟫ = λ_i * ⟪e_i, x⟫
  have hinner : ∀ (i : Fin n) (x : V),
      @inner ℝ V _ (b i) ((S : V →ₗ[ℝ] V) x) = ev i * @inner ℝ V _ (b i) x := by
    intro i x
    have := hSym.eigenvectorBasis_apply_self_apply rfl x i
    rwa [b.repr_apply_apply, b.repr_apply_apply] at this
  -- quadForm S x = ∑ᵢ λᵢ * ⟪b i, x⟫²
  have hqf : ∀ x : V, quadForm S x = ∑ i, ev i * (@inner ℝ V _ (b i) x) ^ 2 := by
    intro x; show @inner ℝ V _ x (S x) = _
    conv_lhs => rw [show (S : V →L[ℝ] V) x = (S : V →ₗ[ℝ] V) x from rfl]
    rw [← b.sum_inner_mul_inner x ((S : V →ₗ[ℝ] V) x)]
    congr 1; ext i; rw [hinner, real_inner_comm x (b i)]; ring
  -- ∫ gD * quadForm S = ∑ᵢ λᵢ * ∫ gD * ⟪b i, ·⟫²
  have hint_eq : ∫ x, gaussDensity σ x * quadForm S x =
      ∑ i, ev i * ∫ x, gaussDensity σ x * (@inner ℝ V _ (b i) x) ^ 2 := by
    simp_rw [hqf, Finset.mul_sum]
    rw [integral_finsetSum]
    · congr 1; ext i; rw [← integral_const_mul]; congr 1; ext x; ring
    · intro i _
      exact (gaussDensity_mul_inner_sq_integrable' σ hσ (b i)).const_mul (ev i) |>.congr
        (Eventually.of_forall fun x => by ring)
  have hbound : ∀ i, ∫ x : V, gaussDensity σ x * (@inner ℝ V _ (b i) x) ^ 2 ≤
      C * (σ ^ 2 * ‖b i‖ ^ 2) :=
    fun i => gaussian_inner_sq_le' σ hσ (b i)
  have hnorm : ∀ i, ‖b i‖ = 1 := fun i => b.orthonormal.1 i
  have heveq : ∀ i, ev i = @inner ℝ V _ (b i) (S (b i)) := by
    intro i
    have h := hinner i (b i)
    rw [real_inner_self_eq_norm_sq, hnorm i, one_pow, mul_one] at h
    exact h.symm
  rw [hint_eq]
  have hbound' : ∀ i, ∫ x : V, gaussDensity σ x * (@inner ℝ V _ (b i) x) ^ 2 ≤
      C * σ ^ 2 := by
    intro i; have := hbound i; rw [hnorm i, one_pow, mul_one] at this; exact this
  calc C⁻¹ * ∑ i, ev i * ∫ x, gaussDensity σ x * (@inner ℝ V _ (b i) x) ^ 2
      ≤ C⁻¹ * ∑ i, ev i * (C * σ ^ 2) := by
        apply mul_le_mul_of_nonneg_left _ (inv_nonneg.mpr (le_of_lt hC_pos))
        exact Finset.sum_le_sum fun i _ =>
          mul_le_mul_of_nonneg_left (hbound' i) (hevnonneg i)
    _ = σ ^ 2 * ∑ i, ev i := by
        trans C⁻¹ * ((C * σ ^ 2) * ∑ i, ev i)
        · congr 1; simp_rw [mul_comm (ev _) _]; rw [← Finset.mul_sum]
        · rw [← mul_assoc, ← mul_assoc, inv_mul_cancel₀ (ne_of_gt hC_pos), one_mul]
    _ = σ ^ 2 * ∑ i, @inner ℝ V _ (b i) (S (b i)) := by
        congr 1; exact Finset.sum_congr rfl fun i _ => heveq i
    _ ≤ σ ^ 2 * T := by
        have htrace : ∑ i : Fin n, @inner ℝ V _ (b i) (S (b i)) ≤ T := by
          have h := h_trace (ULift (Fin n)) (b.reindex Equiv.ulift.symm)
          simp only [OrthonormalBasis.reindex_apply, Equiv.symm_symm] at h
          rwa [Equiv.sum_comp Equiv.ulift
            (fun i => @inner ℝ V _ (b i) (S (b i)))] at h
        exact mul_le_mul_of_nonneg_left htrace (sq_nonneg σ)

private lemma mul_exp_neg_le_one' {t : ℝ} (_ht : 0 ≤ t) : t * Real.exp (-t) ≤ 1 := by
  rw [Real.exp_neg, ← div_eq_mul_inv, div_le_one (Real.exp_pos t)]
  linarith [Real.add_one_le_exp t]

omit [SecondCountableTopology V] in
lemma gaussDensity_mul_quadForm_integrable' (σ : ℝ) (hσ : 0 < σ)
    (S : V →L[ℝ] V) :
    Integrable (fun x => gaussDensity σ x * quadForm S x) volume := by
  set b := 1 / (2 * σ ^ 2) with hb_def
  have hb : 0 < b := by positivity
  set C := ‖S‖ * (2 / b)
  have hC : 0 ≤ C := by positivity
  have hbound_int : Integrable (fun x : V => C * Real.exp (-(b / 2) * ‖x‖ ^ 2)) volume := by
    apply Integrable.const_mul
    have h := gaussDensity_integrable' (V := V) (σ * Real.sqrt 2) (by positivity)
    unfold gaussDensity at h
    convert h using 1; ext x; congr 1
    rw [mul_pow, Real.sq_sqrt (by positivity : (2 : ℝ) ≥ 0)]; ring
  have hqf_cont : Continuous (fun x : V => quadForm S x) := by
    unfold quadForm; fun_prop
  apply hbound_int.mono'
  · exact ((gaussDensity_continuous' σ).mul hqf_cont).aestronglyMeasurable
  · filter_upwards with x
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (gaussDensity_nonneg' σ x)]
    have hqf_bound : |quadForm S x| ≤ ‖S‖ * ‖x‖ ^ 2 := by
      unfold quadForm
      calc |@inner ℝ V _ x (S x)| ≤ ‖x‖ * ‖S x‖ := abs_real_inner_le_norm x (S x)
        _ ≤ ‖x‖ * (‖S‖ * ‖x‖) :=
            mul_le_mul_of_nonneg_left (S.le_opNorm x) (norm_nonneg _)
        _ = ‖S‖ * ‖x‖ ^ 2 := by ring
    have hgsq_bound : gaussDensity σ x * ‖x‖ ^ 2 ≤
        (2 / b) * Real.exp (-(b / 2) * ‖x‖ ^ 2) := by
      unfold gaussDensity
      set s := ‖x‖ ^ 2
      have hs : 0 ≤ s := sq_nonneg _
      have h_split : Real.exp (-(1 / (2 * σ ^ 2)) * s) =
          Real.exp (-(b / 2) * s) * Real.exp (-(b / 2) * s) := by
        rw [← Real.exp_add]; congr 1; rw [hb_def]; ring
      rw [h_split]
      have hexp_nn := (Real.exp_pos (-(b / 2) * s)).le
      have key := mul_exp_neg_le_one' (show 0 ≤ b / 2 * s by positivity)
      have hkey2 : b / 2 * (Real.exp (-(b / 2 * s)) * s) ≤ 1 := by
        linarith [show b / 2 * s * Real.exp (-(b / 2 * s)) =
          b / 2 * (Real.exp (-(b / 2 * s)) * s) from by ring]
      have hse : Real.exp (-(b / 2 * s)) * s ≤ 2 / b := by
        rw [le_div_iff₀ (by positivity : (0 : ℝ) < b)]
        calc Real.exp (-(b / 2 * s)) * s * b
            = 2 * (b / 2 * (Real.exp (-(b / 2 * s)) * s)) := by ring
          _ = 2 * (b / 2 * s * Real.exp (-(b / 2 * s))) := by ring
          _ ≤ 2 * 1 := by linarith
          _ = 2 := by ring
      rw [show -(b / 2) * s = -(b / 2 * s) from by ring] at hexp_nn ⊢
      calc Real.exp (-(b / 2 * s)) * Real.exp (-(b / 2 * s)) * s
          = Real.exp (-(b / 2 * s)) * (Real.exp (-(b / 2 * s)) * s) := by ring
        _ ≤ Real.exp (-(b / 2 * s)) * (2 / b) :=
            mul_le_mul_of_nonneg_left hse hexp_nn
        _ = 2 / b * Real.exp (-(b / 2 * s)) := by ring
    calc gaussDensity σ x * |quadForm S x|
        ≤ gaussDensity σ x * (‖S‖ * ‖x‖ ^ 2) :=
          mul_le_mul_of_nonneg_left hqf_bound (gaussDensity_nonneg' σ x)
      _ = ‖S‖ * (gaussDensity σ x * ‖x‖ ^ 2) := by ring
      _ ≤ ‖S‖ * ((2 / b) * Real.exp (-(b / 2) * ‖x‖ ^ 2)) :=
          mul_le_mul_of_nonneg_left hgsq_bound (norm_nonneg S)
      _ = C * Real.exp (-(b / 2) * ‖x‖ ^ 2) := by ring


end GaussianAveraging

end PhysProof

section HilbertianPolarization

variable {E : Type*} [AddCommGroup E] [Module ℝ E]

private lemma R_congr' (R : Seminorm ℝ E) {x y : E} (h : x = y) : R x = R y := by rw [h]

/-- `ip(x, x) = R(x)²`. -/
lemma Seminorm.innerProd_self (R : Seminorm ℝ E) (x : E) :
    R.innerProd x x = R x ^ 2 := by
  simp only [Seminorm.innerProd, sub_self, map_zero, sq, zero_mul, sub_zero]
  rw [show x + x = (2 : ℝ) • x from by rw [two_smul], map_smul_eq_mul]
  simp; ring

/-- `ip(x, y) = ip(y, x)` (symmetry). -/
lemma Seminorm.innerProd_comm (R : Seminorm ℝ E) (x y : E) :
    R.innerProd x y = R.innerProd y x := by
  simp only [Seminorm.innerProd]
  have h1 : R (x + y) = R (y + x) := R_congr' R (by abel)
  have h2 : R (x - y) = R (y - x) := by
    rw [show x - y = -(y - x) from by abel, map_neg_eq_map]
  rw [h1, h2]

/-- `ip(-x, y) = -ip(x, y)`. -/
lemma Seminorm.innerProd_neg_left (R : Seminorm ℝ E) (x y : E) :
    R.innerProd (-x) y = -R.innerProd x y := by
  simp only [Seminorm.innerProd]
  have h1 : R (-x + y) = R (x - y) := by
    rw [show -x + y = -(x - y) from by abel, map_neg_eq_map]
  have h2 : R (-x - y) = R (x + y) := by
    rw [show -x - y = -(x + y) from by abel, map_neg_eq_map]
  rw [h1, h2]; ring

/-- `ip(x₁ + x₂, y) = ip(x₁, y) + ip(x₂, y)` (additivity from parallelogram law).

Uses four applications of the parallelogram identity with different argument pairs,
then combines by linear arithmetic. -/
lemma Seminorm.innerProd_add_left (R : Seminorm ℝ E) (hR : R.IsHilbertian) (x₁ x₂ y : E) :
    R.innerProd (x₁ + x₂) y = R.innerProd x₁ y + R.innerProd x₂ y := by
  simp only [Seminorm.innerProd]
  have p1 := hR (x₁ + y) x₂; have p2 := hR (x₁ - y) x₂
  have p3 := hR (x₂ + y) x₁; have p4 := hR (x₂ - y) x₁
  rw [R_congr' R (show x₁ + y + x₂ = x₁ + x₂ + y by abel),
      R_congr' R (show x₁ + y - x₂ = x₁ - x₂ + y by abel)] at p1
  rw [R_congr' R (show x₁ - y + x₂ = x₁ + x₂ - y by abel),
      R_congr' R (show x₁ - y - x₂ = x₁ - x₂ - y by abel)] at p2
  rw [R_congr' R (show x₂ + y + x₁ = x₁ + x₂ + y by abel)] at p3
  rw [show x₂ + y - x₁ = -(x₁ - x₂ - y) from by abel, map_neg_eq_map] at p3
  rw [R_congr' R (show x₂ - y + x₁ = x₁ + x₂ - y by abel)] at p4
  rw [show x₂ - y - x₁ = -(x₁ - x₂ + y) from by abel, map_neg_eq_map] at p4
  linarith

/-- `ip(∑ xⱼ, y) = ∑ ip(xⱼ, y)` (finite sum in first argument). -/
lemma Seminorm.innerProd_sum_left (R : Seminorm ℝ E) (hR : R.IsHilbertian) {ι : Type*}
    (s : Finset ι) (f : ι → E) (y : E) :
    R.innerProd (∑ j ∈ s, f j) y = ∑ j ∈ s, R.innerProd (f j) y := by
  induction s using Finset.cons_induction with
  | empty => simp [Seminorm.innerProd, map_neg_eq_map]
  | cons a s has ih => rw [Finset.sum_cons, R.innerProd_add_left hR, ih, Finset.sum_cons]

/-- Continuity of `t ↦ R(t • x + y)` as a function `ℝ → ℝ` (Lipschitz with constant `R(x)`). -/
private lemma Seminorm.continuous_smul_add (R : Seminorm ℝ E) (x y : E) :
    Continuous (fun t : ℝ => R (t • x + y)) := by
  rw [Metric.continuous_iff]
  intro s ε hε
  refine ⟨if R x = 0 then 1 else ε / R x, by split_ifs <;> positivity, fun t hst => ?_⟩
  rw [Real.dist_eq]
  have hst' : |t - s| < if R x = 0 then 1 else ε / R x := by
    rwa [dist_eq_norm, Real.norm_eq_abs] at hst
  calc |R (t • x + y) - R (s • x + y)|
      ≤ R (t • x + y - (s • x + y)) := abs_sub_map_le_sub R _ _
    _ = R ((t - s) • x) := by congr 1; rw [sub_smul]; abel
    _ = |t - s| * R x := by rw [map_smul_eq_mul]; simp
    _ < ε := by
        by_cases hRx : R x = 0
        · simp [hRx]; exact hε
        · rw [if_neg hRx] at hst'
          calc |t - s| * R x < ε / R x * R x :=
                mul_lt_mul_of_pos_right hst' (lt_of_le_of_ne (apply_nonneg R x) (Ne.symm hRx))
            _ = ε := div_mul_cancel₀ ε hRx

/-- `ip(a • x, y) = a * ip(x, y)` (real homogeneity).

Proof: `t ↦ ip(t•x, y)` is additive (from `innerProd_add_left`) and continuous
(since `R` is Lipschitz). A continuous additive function `ℝ → ℝ` is ℝ-linear
by `map_real_smul`. -/
lemma Seminorm.innerProd_smul_left (R : Seminorm ℝ E) (hR : R.IsHilbertian) (a : ℝ) (x y : E) :
    R.innerProd (a • x) y = a * R.innerProd x y := by
  let f : ℝ →+ ℝ := {
    toFun := fun t => R.innerProd (t • x) y
    map_zero' := by simp [Seminorm.innerProd, map_neg_eq_map]
    map_add' := fun s t => by rw [add_smul]; exact R.innerProd_add_left hR _ _ _ }
  have hf : Continuous f := by
    show Continuous (fun t => R.innerProd (t • x) y)
    simp only [Seminorm.innerProd]
    have h1 := R.continuous_smul_add x y
    have h2 : Continuous (fun t : ℝ => R (t • x - y)) := by
      have := R.continuous_smul_add x (-y); simp [sub_eq_add_neg] at this ⊢; exact this
    exact (h1.pow 2 |>.sub (h2.pow 2)).div_const 4
  have hsmul := map_real_smul f hf a 1
  simp [f] at hsmul; exact hsmul

/-! ### Bessel Inequality for Hilbertian Seminorms -/

/-- Pythagorean theorem: if `ip(x, y) = 0` then `R(x+y)² = R(x)² + R(y)²`. -/
private lemma Seminorm.sq_add_of_innerProd_eq_zero (R : Seminorm ℝ E)
    (hR : R.IsHilbertian) (x y : E) (hxy : R.innerProd x y = 0) :
    R (x + y) ^ 2 = R x ^ 2 + R y ^ 2 := by
  have h1 : R (x + y) ^ 2 = R (x - y) ^ 2 := by
    simp only [Seminorm.innerProd] at hxy; linarith
  linarith [hR x y]

/-- `R(vⱼ) = 1` for an R-orthonormal sequence. -/
private lemma R_orthonormal_norm (R : Seminorm ℝ E) {N : ℕ} (v : Fin N → E)
    (hv : R.IsOrthonormalSeq v) (j : Fin N) : R (v j) = 1 := by
  have h := hv j j; simp at h; rw [R.innerProd_self] at h
  nlinarith [apply_nonneg R (v j)]

/-- `R(∑ⱼ aⱼ • vⱼ)² = ∑ⱼ aⱼ²` for R-orthonormal `{vⱼ}` (by induction using Pythagoras). -/
lemma Seminorm.sq_sum_orthonormal (R : Seminorm ℝ E) (hR : R.IsHilbertian)
    {N : ℕ} (v : Fin N → E) (hv : R.IsOrthonormalSeq v) (a : Fin N → ℝ) :
    R (∑ j, a j • v j) ^ 2 = ∑ j, a j ^ 2 := by
  induction N with
  | zero => simp
  | succ n ih =>
    rw [Fin.sum_univ_castSucc, Fin.sum_univ_castSucc]
    set u := ∑ j : Fin n, a (Fin.castSucc j) • v (Fin.castSucc j)
    set w := a (Fin.last n) • v (Fin.last n)
    have hv' : R.IsOrthonormalSeq (fun j : Fin n => v (Fin.castSucc j)) := by
      intro i j
      rw [show (if i = j then (1:ℝ) else 0) =
            (if Fin.castSucc i = Fin.castSucc j then 1 else 0) by simp]
      exact hv (Fin.castSucc i) (Fin.castSucc j)
    have hIH : R u ^ 2 = ∑ j : Fin n, a (Fin.castSucc j) ^ 2 := ih _ hv' _
    have hw : R w ^ 2 = a (Fin.last n) ^ 2 := by
      simp [w, map_smul_eq_mul, sq_abs, R_orthonormal_norm R v hv (Fin.last n)]
    have horth : R.innerProd u w = 0 := by
      show R.innerProd (∑ j : Fin n, a (Fin.castSucc j) • v (Fin.castSucc j)) w = 0
      rw [R.innerProd_sum_left hR]
      apply Finset.sum_eq_zero; intro j _
      rw [R.innerProd_smul_left hR, R.innerProd_comm, R.innerProd_smul_left hR,
          R.innerProd_comm]
      have h0 : R.innerProd (v (Fin.castSucc j)) (v (Fin.last n)) = 0 := by
        have := hv (Fin.castSucc j) (Fin.last n)
        rw [if_neg (Fin.castSucc_ne_last j)] at this; exact this
      simp [h0]
    rw [R.sq_add_of_innerProd_eq_zero hR u w horth, hIH, hw]


end HilbertianPolarization

namespace PhysProof

/-- The real line is a countably-Hilbert nuclear space. The constant family of
norm seminorms generates its topology, and every orthonormal sequence has at
most one member, giving a Hilbert-Schmidt bound of one. -/
theorem isHilbertNuclear_real : IsHilbertNuclear ℝ := by
  refine ⟨fun _ => normSeminorm ℝ ℝ, ?_, ?_, ?_⟩
  · intro n x y
    simp only [coe_normSeminorm, Real.norm_eq_abs, sq_abs]
    ring
  · rw [SeminormFamily.withSeminorms_iff_nhds_eq_iInf, iInf_const,
      coe_normSeminorm, comap_norm_nhds_zero]
  · intro n
    refine ⟨le_refl _, 1, ?_⟩
    intro m e he
    have hunit (i : Fin m) : (normSeminorm ℝ ℝ) (e i) ^ 2 = 1 := by
      simpa only [Seminorm.innerProd_self, ite_true] using he i i
    have hm : m ≤ 1 := by
      by_contra hm
      have hm2 : 2 ≤ m := by omega
      let i : Fin m := ⟨0, by omega⟩
      let j : Fin m := ⟨1, by omega⟩
      have hij : i ≠ j := by simp [i, j]
      have horth := he i j
      simp only [Seminorm.innerProd, coe_normSeminorm, Real.norm_eq_abs,
        sq_abs, if_neg hij] at horth
      have hprod : e i * e j = 0 := by nlinarith [horth]
      have hi := hunit i
      have hj := hunit j
      simp only [coe_normSeminorm, Real.norm_eq_abs, sq_abs] at hi hj
      rcases mul_eq_zero.mp hprod with h | h
      · rw [h] at hi
        norm_num at hi
      · rw [h] at hj
        norm_num at hj
    calc ∑ i, (normSeminorm ℝ ℝ) (e i) ^ 2 = ∑ _i : Fin m, (1 : ℝ) :=
          Finset.sum_congr rfl fun i _ => hunit i
      _ = m := by simp
      _ ≤ 1 := by exact_mod_cast hm

end PhysProof

#check PhysProof.fubini_gaussian_charFun
#check PhysProof.gaussian_quadForm_integral_le
#check Seminorm.sq_sum_orthonormal

-- Finite-dimensional positive and zero controls for the support statements.
example (σ : ℝ) (hσ : 0 < σ) :
    0 < ∫ x : ℝ, PhysProof.gaussDensity σ x :=
  PhysProof.gaussDensity_integral_pos' σ hσ

example : (normSeminorm ℝ ℝ).innerProd (3 : ℝ) 4 = 12 := by
  norm_num [Seminorm.innerProd, coe_normSeminorm, Real.norm_eq_abs]

example : (normSeminorm ℝ ℝ).IsHilbertian := by
  intro x y
  simp only [coe_normSeminorm, Real.norm_eq_abs, sq_abs]
  ring

example (R : Seminorm ℝ ℝ) (hR : R.IsHilbertian)
    (v : Fin 1 → ℝ) (hv : R.IsOrthonormalSeq v) :
    R ((3 : ℝ) • v 0) ^ 2 = 9 := by
  simpa only [Fin.sum_univ_one, show (3 : ℝ) ^ 2 = 9 by norm_num] using
    R.sq_sum_orthonormal hR v hv (fun _ => 3)

assert_pure_kernel PhysProof.quadForm
assert_pure_kernel PhysProof.gaussDensity_nonneg'
assert_pure_kernel PhysProof.gaussDensity_integrable'
assert_pure_kernel PhysProof.gaussDensity_integral_pos'
assert_pure_kernel PhysProof.gaussDensity_mul_charFun_re_integrable'
assert_pure_kernel PhysProof.fubini_gaussian_charFun
assert_pure_kernel PhysProof.gaussian_quadForm_integral_le
assert_pure_kernel PhysProof.gaussDensity_mul_quadForm_integrable'
assert_pure_kernel Seminorm.innerProd_self
assert_pure_kernel Seminorm.innerProd_comm
assert_pure_kernel Seminorm.innerProd_add_left
assert_pure_kernel Seminorm.innerProd_smul_left
assert_pure_kernel Seminorm.sq_sum_orthonormal

assert_pure_kernel PhysProof.isHilbertNuclear_real
