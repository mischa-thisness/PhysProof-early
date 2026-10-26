import PhysProof.Analysis.SpectralTheory.BorelPVM4FunctionalCalculus
import PhysProof.Physics.QFT.FreeField.FreeScalarMassiveJointSupport

/-!
# Actual free-scalar operators and coefficients in the future tube

The original joint PVM and massive vacuum-complement projection define the
operators. Coefficient regularity is proved on the full complex spacetime, with
no moment hypotheses on the states. The original arbitrary-region HK majorant
and generic OS construction are not asserted by this module.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped BigOperators Topology

namespace PhysProof.FreeScalarFutureTubeCorrelation
open FreeScalarMassiveJointSupport FreeScalarTranslationSpectrum
open FreeScalarEuclideanDecay BoseFockSpace FockAntiunitary

abbrev ComplexSpacetime := Fin 4 → ℂ

def imagPart (z : ComplexSpacetime) : MinkowskiSpace := fun i => (z i).im
def ofRealSpace (x : MinkowskiSpace) : ComplexSpacetime := fun i => (x i : ℂ)
def margin (z : ComplexSpacetime) : ℝ := imagPart z 0 - ‖spatialPart (imagPart z)‖
def futureTube : Set ComplexSpacetime := {z | 0 < margin z}
def closedFutureTube : Set ComplexSpacetime := {z | 0 ≤ margin z}

theorem continuous_spatialPart : Continuous spatialPart := by
  unfold spatialPart
  fun_prop

theorem continuous_margin : Continuous margin := by
  unfold margin imagPart
  exact (Complex.continuous_im.comp (continuous_apply 0)).sub
    ((continuous_spatialPart.comp (continuous_pi (fun i =>
      Complex.continuous_im.comp (continuous_apply i)))).norm)

theorem isOpen_futureTube : IsOpen futureTube := isOpen_lt continuous_const continuous_margin

/-- The positive massive cone bounds every spatial coordinate by the energy. -/
theorem massive_spatial_le {m : ℝ} {q : MinkowskiSpace} (hq : q ∈ massiveBand m) :
    ‖spatialPart q‖ ≤ q 0 := by
  have h := hq.2
  rw [lorentz_eq_time_spatial] at h
  nlinarith [sq_nonneg (2 * Real.pi * m), norm_nonneg (spatialPart q), hq.1]

theorem massive_coordinate_le {m : ℝ} {q : MinkowskiSpace} (hq : q ∈ massiveBand m)
    (i : Fin 4) : |q i| ≤ q 0 := by
  refine Fin.cases ?_ (fun j => ?_) i
  · rw [abs_of_nonneg hq.1]
  · exact (show |q j.succ| ≤ ‖spatialPart q‖ from
      (PiLp.norm_apply_le (spatialPart q) j)).trans (massive_spatial_le hq)

/-- A positive tube margin dominates the actual positive Fourier phase. -/
theorem phase_margin_lower {m : ℝ} {q : MinkowskiSpace} (hq : q ∈ massiveBand m)
    (z : ComplexSpacetime) : q 0 * margin z ≤ phasePairing q (imagPart z) := by
  rw [phasePairing_eq]
  have hcs := neg_le_of_abs_le (abs_real_inner_le_norm
    (spatialPart q) (spatialPart (imagPart z)))
  have hmul := mul_le_mul_of_nonneg_right (massive_spatial_le hq)
    (norm_nonneg (spatialPart (imagPart z)))
  dsimp [margin]
  nlinarith

/-- The invariant phase lower bound also includes null and real boundary directions. -/
theorem massive_phase_lower_closed (m : ℝ) (hm : 0 < m) {q y : MinkowskiSpace}
    (hq : q ∈ massiveBand m) (hy : ‖spatialPart y‖ ≤ y 0) :
    (2 * Real.pi * m) * Real.sqrt (-lorentzInner y y) ≤ phasePairing q y := by
  have hk : 0 ≤ 2 * Real.pi * m := by positivity
  have hq' := hq.2
  rw [lorentz_eq_time_spatial] at hq'
  have hc : 0 ≤ y 0 := (norm_nonneg _).trans hy
  have hd : 0 ≤ q 0 * y 0 - ‖spatialPart q‖ * ‖spatialPart y‖ := by
    have h := mul_le_mul (massive_spatial_le hq) hy (norm_nonneg _) hq.1
    linarith
  have hs : 0 ≤ (y 0)^2 - ‖spatialPart y‖^2 := by nlinarith [norm_nonneg (spatialPart y)]
  have hr := Real.sq_sqrt hs
  have hp := mul_le_mul_of_nonneg_right hq' hs
  have hb : (2 * Real.pi * m) * Real.sqrt ((y 0)^2 - ‖spatialPart y‖^2) ≤
      q 0 * y 0 - ‖spatialPart q‖ * ‖spatialPart y‖ := by
    apply (sq_le_sq₀ (mul_nonneg hk (Real.sqrt_nonneg _)) hd).mp
    nlinarith [sq_nonneg (q 0 * ‖spatialPart y‖ - ‖spatialPart q‖ * y 0)]
  rw [lorentz_eq_time_spatial, phasePairing_eq]
  have hcs := neg_le_of_abs_le (abs_real_inner_le_norm (spatialPart q) (spatialPart y))
  linarith

/-- Cut the entire joint symbol to the earned massive band. -/
def cutSymbol (m : ℝ) (z : ComplexSpacetime) : MinkowskiSpace → ℂ :=
  (massiveBand m).indicator (fun q => tubeSymbol q z)

theorem cutSymbol_measurable (m : ℝ) (z : ComplexSpacetime) : Measurable (cutSymbol m z) := by
  apply Measurable.indicator _ (measurableSet_massiveBand m)
  unfold tubeSymbol
  fun_prop

theorem continuous_cutSymbol (m : ℝ) (q : MinkowskiSpace) :
    Continuous (fun z => cutSymbol m z q) := by
  by_cases hq : q ∈ massiveBand m
  · simp only [cutSymbol, indicator_of_mem hq]
    unfold tubeSymbol
    fun_prop
  · simp only [cutSymbol, indicator_of_notMem hq]
    exact continuous_const

theorem cutSymbol_bound (m : ℝ) (hm : 0 < m) {z : ComplexSpacetime}
    (hz : z ∈ closedFutureTube) (q : MinkowskiSpace) :
    ‖cutSymbol m z q‖ ≤ Real.exp (-(2 * Real.pi * m) *
      Real.sqrt (-lorentzInner (imagPart z) (imagPart z))) := by
  by_cases hq : q ∈ massiveBand m
  · rw [cutSymbol, indicator_of_mem hq, tubeSymbol_norm]
    apply Real.exp_le_exp.mpr
    have h := massive_phase_lower_closed m hm hq (show ‖spatialPart (imagPart z)‖ ≤
      imagPart z 0 by exact sub_nonneg.mp hz)
    change -(phasePairing q (imagPart z)) ≤ _
    linarith
  · rw [cutSymbol, indicator_of_notMem hq, norm_zero]
    positivity

theorem cutSymbol_le_one (m : ℝ) (hm : 0 < m) {z : ComplexSpacetime}
    (hz : z ∈ closedFutureTube) (q : MinkowskiSpace) : ‖cutSymbol m z q‖ ≤ 1 := by
  apply (cutSymbol_bound m hm hz q).trans
  apply Real.exp_le_one_iff.mpr
  have hk : 0 ≤ 2 * Real.pi * m := by positivity
  nlinarith [Real.sqrt_nonneg (-lorentzInner (imagPart z) (imagPart z))]

/-- The full complex-linear differential of the phase. -/
def phaseForm (q : MinkowskiSpace) : ComplexSpacetime →L[ℂ] ℂ :=
  Complex.I • ∑ i : Fin 4, (q i : ℂ) •
    ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Fin 4 => ℂ) i

theorem phaseForm_apply (q : MinkowskiSpace) (h : ComplexSpacetime) :
    phaseForm q h = Complex.I * ∑ i, (q i : ℂ) * h i := by
  simp only [phaseForm, ContinuousLinearMap.smul_apply, ContinuousLinearMap.sum_apply,
    ContinuousLinearMap.proj_apply, smul_eq_mul]

theorem continuous_phaseForm : Continuous phaseForm := by
  unfold phaseForm
  fun_prop

theorem phaseForm_bound {m : ℝ} {q : MinkowskiSpace} (hq : q ∈ massiveBand m) :
    ‖phaseForm q‖ ≤ 4 * q 0 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by positivity [hq.1])
  intro h
  rw [phaseForm_apply, norm_mul, Complex.norm_I, one_mul]
  calc
    ‖∑ i, (q i : ℂ) * h i‖ ≤ ∑ i, ‖(q i : ℂ) * h i‖ := norm_sum_le _ _
    _ ≤ ∑ _i : Fin 4, q 0 * ‖h‖ := by
      apply Finset.sum_le_sum
      intro i _
      rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
      exact mul_le_mul (massive_coordinate_le hq i) (norm_le_pi_norm h i)
        (norm_nonneg _) hq.1
    _ = (4 * q 0) * ‖h‖ := by simp; ring

/-- A CLM-valued derivative, defined even outside the tube. -/
def derivativeSymbol (m : ℝ) (z : ComplexSpacetime) (q : MinkowskiSpace) :
    ComplexSpacetime →L[ℂ] ℂ := cutSymbol m z q • phaseForm q

theorem derivativeSymbol_measurable (m : ℝ) (z : ComplexSpacetime) :
    Measurable (derivativeSymbol m z) :=
  (cutSymbol_measurable m z).smul continuous_phaseForm.measurable

theorem cutSymbol_hasFDerivAt (m : ℝ) (q : MinkowskiSpace) (z : ComplexSpacetime) :
    HasFDerivAt (fun w => cutSymbol m w q) (derivativeSymbol m z q) z := by
  by_cases hq : q ∈ massiveBand m
  · have h := ((phaseForm q).hasFDerivAt (x := z)).cexp
    simpa only [cutSymbol, indicator_of_mem hq, derivativeSymbol, tubeSymbol,
      phaseForm_apply] using h
  · simp only [cutSymbol, indicator_of_notMem hq, derivativeSymbol, zero_smul]
    exact hasFDerivAt_const 0 z

/-- Uniform domination on a positive-margin neighborhood, with no state moments. -/
theorem derivativeSymbol_bound (m : ℝ) {a : ℝ} (ha : 0 < a)
    {z : ComplexSpacetime} (hz : a ≤ margin z) (q : MinkowskiSpace) :
    ‖derivativeSymbol m z q‖ ≤ 4 / a := by
  by_cases hq : q ∈ massiveBand m
  · rw [derivativeSymbol, norm_smul, cutSymbol, indicator_of_mem hq, tubeSymbol_norm]
    have hp : a * q 0 ≤ phasePairing q (imagPart z) := by
      have h := mul_le_mul_of_nonneg_left hz hq.1
      nlinarith [phase_margin_lower hq z]
    have he : Real.exp (-phasePairing q (imagPart z)) ≤ Real.exp (-a * q 0) :=
      Real.exp_le_exp.mpr (by linarith)
    have hx : (a * q 0) * Real.exp (-(a * q 0)) ≤ 1 :=
      (Real.mul_exp_neg_le_exp_neg_one _).trans
        (Real.exp_le_one_iff.mpr (by norm_num))
    apply (mul_le_mul he (phaseForm_bound hq) (norm_nonneg _) (Real.exp_pos _).le).trans
    apply (le_div_iff₀ ha).mpr
    rw [neg_mul]
    nlinarith
  · simp only [derivativeSymbol, cutSymbol, indicator_of_notMem hq, zero_smul, norm_zero]
    positivity

/-- A full Fréchet derivative under every finite positive measure on joint momentum. -/
theorem hasFDerivAt_integral_cutSymbol (m : ℝ) (hm : 0 < m)
    (μ : Measure MinkowskiSpace) [IsFiniteMeasure μ] {z : ComplexSpacetime}
    (hz : z ∈ futureTube) :
    HasFDerivAt (fun w => ∫ q, cutSymbol m w q ∂μ)
      (∫ q, derivativeSymbol m z q ∂μ) z := by
  have hz0 : 0 < margin z := hz
  let a := margin z / 2
  have ha : 0 < a := by dsimp [a]; exact half_pos hz0
  have hs : {w : ComplexSpacetime | a < margin w} ∈ 𝓝 z :=
    (isOpen_lt continuous_const continuous_margin).mem_nhds (by dsimp [a]; linarith)
  have hi : Integrable (cutSymbol m z) μ :=
    (integrable_const (1 : ℝ)).mono' (cutSymbol_measurable m z).aestronglyMeasurable
      (ae_of_all _ (cutSymbol_le_one m hm hz0.le))
  exact hasFDerivAt_integral_of_dominated_of_fderiv_le hs
    (Eventually.of_forall (fun w => (cutSymbol_measurable m w).aestronglyMeasurable)) hi
    (derivativeSymbol_measurable m z).aestronglyMeasurable
    (ae_of_all _ (fun q w hw => derivativeSymbol_bound m ha hw.le q))
    (integrable_const (4 / a))
    (ae_of_all _ (fun q w _ => cutSymbol_hasFDerivAt m q w))

variable (m : ℝ) (hm : 0 < m)

/-- The massive part of the actual joint operator on the closed future tube. -/
def operator (z : closedFutureTube) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm :=
  BorelPVM4.boundedOp (momentumPVM m hm) (cutSymbol m z)
    (cutSymbol_measurable m z) (cutSymbol_le_one m hm z.property)

theorem norm_operator_le (z : closedFutureTube) :
    ‖operator m hm z‖ ≤ Real.exp (-(2 * Real.pi * m) *
      Real.sqrt (-lorentzInner (imagPart z) (imagPart z))) := by
  have he := BorelPVM4.boundedOp_congr (momentumPVM m hm) (f := cutSymbol m z)
    rfl (cutSymbol_measurable m z) (cutSymbol_le_one m hm z.property)
    (cutSymbol_measurable m z) (cutSymbol_bound m hm z.property)
  rw [operator, he]
  exact BorelPVM4.norm_boundedOp_le _ _ _ _

theorem continuous_operator_apply (v : ScalarFockSpace m hm) :
    Continuous (fun z : closedFutureTube => operator m hm z v) :=
  BorelPVM4.continuous_boundedOp_apply (X := closedFutureTube) _
    (fun z q => cutSymbol m z q)
    (fun z => cutSymbol_measurable m z) (fun z => cutSymbol_le_one m hm z.property)
    (fun q => (continuous_cutSymbol m q).comp continuous_subtype_val) v

/-- The actual joint coefficient, with the vacuum removed in both slots. -/
def correlation (u v : ScalarFockSpace m hm) (z : ComplexSpacetime) : ℂ :=
  BorelPVM4.integral (momentumPVM m hm) (cutSymbol m z) (centered m hm u) (centered m hm v)

theorem correlation_eq_inner (u v : ScalarFockSpace m hm) (z : closedFutureTube) :
    correlation m hm u v z = inner ℂ (centered m hm u) (operator m hm z (centered m hm v)) :=
  (BorelPVM4.boundedOp_inner _ _ _ _ _ _).symm

theorem norm_correlation_le (u v : ScalarFockSpace m hm) {z : ComplexSpacetime}
    (hz : z ∈ closedFutureTube) :
    ‖correlation m hm u v z‖ ≤ Real.exp (-(2 * Real.pi * m) *
      Real.sqrt (-lorentzInner (imagPart z) (imagPart z))) * ‖centered m hm u‖ *
        ‖centered m hm v‖ :=
  BorelPVM4.norm_integral_le _ _ (cutSymbol_measurable m z) (cutSymbol_bound m hm hz) _ _

/-- Explicit complex-linear derivative of the polarized actual coefficient. -/
def correlationDerivative (u v : ScalarFockSpace m hm) (z : ComplexSpacetime) :
    ComplexSpacetime →L[ℂ] ℂ :=
  let E := momentumPVM m hm
  let u' := centered m hm u
  let v' := centered m hm v
  (4 : ℂ)⁻¹ • ((∫ q, derivativeSymbol m z q ∂BorelPVM4.scalarMeasure E (u' + v')) -
    (∫ q, derivativeSymbol m z q ∂BorelPVM4.scalarMeasure E (u' - v')) +
    Complex.I • ((∫ q, derivativeSymbol m z q ∂BorelPVM4.scalarMeasure E (u' - Complex.I • v')) -
      (∫ q, derivativeSymbol m z q ∂BorelPVM4.scalarMeasure E (u' + Complex.I • v'))))

theorem hasFDerivAt_correlation (u v : ScalarFockSpace m hm) {z : ComplexSpacetime}
    (hz : z ∈ futureTube) :
    HasFDerivAt (correlation m hm u v) (correlationDerivative m hm u v z) z := by
  have h (w : ScalarFockSpace m hm) :=
    hasFDerivAt_integral_cutSymbol m hm (BorelPVM4.scalarMeasure (momentumPVM m hm) w) hz
  have hd := (((h (centered m hm u + centered m hm v)).sub
    (h (centered m hm u - centered m hm v))).add
    (((h (centered m hm u - Complex.I • centered m hm v)).sub
      (h (centered m hm u + Complex.I • centered m hm v))).const_smul Complex.I)).const_smul
        ((4 : ℂ)⁻¹)
  convert hd using 1
  funext w
  have algebra (a b c d : ℂ) : (a - b + (c - d) * Complex.I) / 4 =
      (4 : ℂ)⁻¹ * (a - b + Complex.I * (c - d)) := by ring
  exact algebra _ _ _ _

/-- Every complex affine line has an analytic restriction on its open tube domain. -/
theorem analyticOnNhd_line (u v : ScalarFockSpace m hm) (z h : ComplexSpacetime) :
    AnalyticOnNhd ℂ (fun w : ℂ => correlation m hm u v (z + w • h))
      {w | z + w • h ∈ futureTube} := by
  apply DifferentiableOn.analyticOnNhd
  · intro w hw
    exact ((hasFDerivAt_correlation m hm u v hw).differentiableAt.comp w
      (by fun_prop : DifferentiableAt ℂ (fun w : ℂ => z + w • h) w)).differentiableWithinAt
  · exact isOpen_futureTube.preimage (by fun_prop)

end PhysProof.FreeScalarFutureTubeCorrelation
