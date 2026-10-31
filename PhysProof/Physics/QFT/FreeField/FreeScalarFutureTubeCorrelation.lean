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

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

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
  have hd : HasFDerivAt _ (correlationDerivative m hm u v z) z :=
    (((h (centered m hm u + centered m hm v)).sub
      (h (centered m hm u - centered m hm v))).add
      (((h (centered m hm u - Complex.I • centered m hm v)).sub
        (h (centered m hm u + Complex.I • centered m hm v))).const_smul Complex.I)).const_smul
          ((4 : ℂ)⁻¹)
  refine hd.congr_of_eventuallyEq (Filter.Eventually.of_forall fun w => ?_)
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


/-- The closed cone is stable under addition, including its real boundary. -/
theorem closedFutureTube_add {z w : ComplexSpacetime}
    (hz : z ∈ closedFutureTube) (hw : w ∈ closedFutureTube) : z + w ∈ closedFutureTube := by
  have he : spatialPart (imagPart (z + w)) =
      spatialPart (imagPart z) + spatialPart (imagPart w) := by ext i; rfl
  change 0 ≤ imagPart (z + w) 0 - ‖spatialPart (imagPart (z + w))‖
  rw [he]
  have hz' : ‖spatialPart (imagPart z)‖ ≤ imagPart z 0 := sub_nonneg.mp hz
  have hw' : ‖spatialPart (imagPart w)‖ ≤ imagPart w 0 := sub_nonneg.mp hw
  have ht := norm_add_le (spatialPart (imagPart z)) (spatialPart (imagPart w))
  change 0 ≤ imagPart z 0 + imagPart w 0 - _
  linarith

theorem tubeSymbol_add (q : MinkowskiSpace) (z w : ComplexSpacetime) :
    tubeSymbol q (z + w) = tubeSymbol q z * tubeSymbol q w := by
  simp only [tubeSymbol, Pi.add_apply, mul_add, Finset.sum_add_distrib, Complex.exp_add]

theorem cutSymbol_add (z w : ComplexSpacetime) (q : MinkowskiSpace) :
    cutSymbol m (z + w) q = cutSymbol m w q * cutSymbol m z q := by
  by_cases hq : q ∈ massiveBand m
  · simp only [cutSymbol, indicator_of_mem hq, tubeSymbol_add, mul_comm]
  · simp only [cutSymbol, indicator_of_notMem hq, mul_zero]

theorem operator_add (z w : closedFutureTube) :
    operator m hm ⟨z + w, closedFutureTube_add z.property w.property⟩ =
      (operator m hm z).comp (operator m hm w) := by
  have hp : ∀ q, ‖cutSymbol m w q * cutSymbol m z q‖ ≤ 1 := by
    intro q
    rw [norm_mul]
    simpa only [one_mul] using mul_le_mul (cutSymbol_le_one m hm w.property q)
      (cutSymbol_le_one m hm z.property q) (norm_nonneg _) zero_le_one
  rw [operator, operator, operator, BorelPVM4.boundedOp_mul _ _ _ _ _ _ _
    ((cutSymbol_measurable m w).mul (cutSymbol_measurable m z)) hp]
  exact BorelPVM4.boundedOp_congr _ (funext (cutSymbol_add m z w)) _ _ _ _

theorem ofRealSpace_mem (x : MinkowskiSpace) : ofRealSpace x ∈ closedFutureTube := by
  have hi : imagPart (ofRealSpace x) = 0 := by ext i; simp [imagPart, ofRealSpace]
  have hs : spatialPart 0 = 0 := by ext i; rfl
  simp [closedFutureTube, margin, hi, hs]

/-- The uncut real symbol is globally unitary, so its joint calculus is defined. -/
theorem realSymbol_norm (x q : MinkowskiSpace) : ‖tubeSymbol q (ofRealSpace x)‖ = 1 := by
  simp [tubeSymbol_norm, ofRealSpace, phasePairing]

theorem realSymbol_measurable (x : MinkowskiSpace) :
    Measurable (fun q => tubeSymbol q (ofRealSpace x)) := by unfold tubeSymbol; fun_prop

def realOperator (x : MinkowskiSpace) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm :=
  BorelPVM4.boundedOp (momentumPVM m hm) (fun q => tubeSymbol q (ofRealSpace x))
    (realSymbol_measurable x) (fun q => (realSymbol_norm x q).le)

theorem realOperator_add (x y : MinkowskiSpace) :
    realOperator m hm (x + y) = (realOperator m hm x).comp (realOperator m hm y) := by
  have hp : ∀ q, ‖tubeSymbol q (ofRealSpace y) * tubeSymbol q (ofRealSpace x)‖ ≤ 1 := by
    intro q; simp only [norm_mul, realSymbol_norm, one_mul, le_refl]
  rw [realOperator, realOperator, realOperator, BorelPVM4.boundedOp_mul _ _ _ _ _ _ _
    ((realSymbol_measurable y).mul (realSymbol_measurable x)) hp]
  apply BorelPVM4.boundedOp_congr _ (funext fun q => ?_) _ _ _ _
  have he : ofRealSpace (x + y) = ofRealSpace x + ofRealSpace y := by
    ext i; simp [ofRealSpace]
  rw [he, tubeSymbol_add, mul_comm]

theorem realOperator_coordinate (i : Fin 4) (t : ℝ) :
    realOperator m hm (Pi.single i t) = translation m hm (Pi.single i t) := by
  have he : (fun q => tubeSymbol q (ofRealSpace (Pi.single i t))) =
      fun q => expFun t (q i) := by
    funext q
    simp only [tubeSymbol, ofRealSpace, expFun]
    have hs : (∑ j : Fin 4, (q j : ℂ) * ((Pi.single i t : MinkowskiSpace) j : ℂ)) =
        (q i : ℂ) * (t : ℂ) := by simp [Pi.single_apply, apply_ite]
    rw [hs]
    congr 1
    ring
  rw [realOperator, BorelPVM4.boundedOp_congr _ he _ _
    ((expFun_measurable t).comp (measurable_pi_apply i))
    (fun q => (BorelPVM.expFun_norm t (q i)).le)]
  exact (BorelPVM4.boundedOp_coordinate (momentumPVM m hm) i (expFun t)
    (expFun_measurable t) (fun q => (BorelPVM.expFun_norm t q).le)).trans
      (coordinate_expOp_eq_translation m hm i t)

-- Local elaboration transparency resolves the existing ScalarFockSpace/CLM instance aliases.
-- Kernel checking and every strict axiom guard remain enabled.
set_option backward.isDefEq.respectTransparency false in
theorem translation_add (x y : MinkowskiSpace) :
    translation m hm (x + y) = (translation m hm x).comp (translation m hm y) := by
  have he : (⟨x, (1 : SL2C)⟩ * ⟨y, 1⟩ : PoincareCover) = (x + y, 1) := by
    change (⟨x + lorentzAction (sl2c_to_lorentz 1) y, (1 : SL2C) * 1⟩ : PoincareCover) = _
    simp [lorentzAction, map_one, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
  have h := poincare_mul m hm (x, 1) (y, 1)
  rw [he, poincare_translation, poincare_translation, poincare_translation] at h
  exact h

/-- The actual public translation is earned from all four spectral coordinates. -/
theorem realOperator_eq_translation (x : MinkowskiSpace) :
    realOperator m hm x = translation m hm x := by
  have hx : x = Pi.single 0 (x 0) + Pi.single 1 (x 1) + Pi.single 2 (x 2) +
      Pi.single 3 (x 3) := by ext i; fin_cases i <;> simp
  rw [hx, realOperator_add, realOperator_add, realOperator_add,
    realOperator_coordinate, realOperator_coordinate, realOperator_coordinate,
    realOperator_coordinate, translation_add, translation_add, translation_add]

set_option backward.isDefEq.respectTransparency false in
/-- The closed-tube boundary is exactly public translation after vacuum subtraction. -/
theorem operator_real (x : MinkowskiSpace) :
    operator m hm ⟨ofRealSpace x, ofRealSpace_mem x⟩ =
      (translation m hm x).comp (centered m hm) := by
  let S := massiveBand m
  have he : cutSymbol m (ofRealSpace x) =
      fun q => S.indicator (fun _ => (1 : ℂ)) q * tubeSymbol q (ofRealSpace x) := by
    funext q
    by_cases hq : q ∈ S <;> simp [cutSymbol, S, hq]
  have hp : ∀ q, ‖S.indicator (fun _ => (1 : ℂ)) q * tubeSymbol q (ofRealSpace x)‖ ≤ 1 := by
    intro q
    rw [norm_mul, realSymbol_norm, mul_one]
    exact BorelPVM4.indicator_bound S q
  rw [← realOperator_eq_translation, ← massive_projection_eq_centered,
    ← BorelPVM4.boundedOp_indicator _ _ (measurableSet_massiveBand m), realOperator,
    BorelPVM4.boundedOp_mul _ _ _ _ _ _ _
      ((measurable_const.indicator (measurableSet_massiveBand m)).mul (realSymbol_measurable x)) hp]
  exact BorelPVM4.boundedOp_congr _ he _ _ _ _

@[simp] private theorem ofRealSpace_zero : ofRealSpace 0 = 0 := by
  ext i; simp [ofRealSpace]

theorem operator_zero : operator m hm ⟨0, by simpa [ofRealSpace] using ofRealSpace_mem 0⟩ =
    centered m hm := by
  have he : cutSymbol m 0 = (massiveBand m).indicator (fun _ => (1 : ℂ)) := by
    funext q
    by_cases hq : q ∈ massiveBand m <;> simp [cutSymbol, hq, tubeSymbol]
  rw [operator, BorelPVM4.boundedOp_congr _ he _ _
    (measurable_const.indicator (measurableSet_massiveBand m))
    (BorelPVM4.indicator_bound _),
    BorelPVM4.boundedOp_indicator _ _ (measurableSet_massiveBand m),
    massive_projection_eq_centered]

theorem centered_idempotent (v : ScalarFockSpace m hm) :
    centered m hm (centered m hm v) = centered m hm v := by
  rw [← massive_projection_eq_centered m hm]
  exact ((momentumPVM m hm).proj _ _).apply_apply v

set_option backward.isDefEq.respectTransparency false in
theorem correlation_zero (u v : ScalarFockSpace m hm) :
    correlation m hm u v 0 = inner ℂ (centered m hm u) (centered m hm v) := by
  rw [correlation_eq_inner m hm u v ⟨0, by simpa [ofRealSpace] using ofRealSpace_mem 0⟩,
    operator_zero]
  exact congrArg (inner ℂ (centered m hm u)) (centered_idempotent m hm v)

set_option backward.isDefEq.respectTransparency false in
/-- All real spacetime boundary coefficients use the public translation family. -/
theorem correlation_real (u v : ScalarFockSpace m hm) (x : MinkowskiSpace) :
    correlation m hm u v (ofRealSpace x) = inner ℂ u (translation m hm x v) -
      inner ℂ u (vacuum (OneParticleSpace m hm)) *
        inner ℂ (vacuum (OneParticleSpace m hm)) v := by
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  let T := translation m hm x
  have hfix : T Ω = Ω := secondQuantization_vacuum _ _
  have hunit (a b : ScalarFockSpace m hm) : inner ℂ (T a) (T b) = inner ℂ a b := by
    rw [show T = poincare m hm (x, 1) from (poincare_translation m hm x).symm]
    exact (FreeScalarLocalAlgebras.poincareFockEquiv m hm (x, 1)).inner_map_map a b
  have hΩ : inner ℂ Ω Ω = 1 := vacuum_inner_self
  have hv : inner ℂ Ω (centered m hm v) = 0 := by
    change inner ℂ Ω ((v : BoseFockSpace (OneParticleSpace m hm)) - inner ℂ Ω v •
      (Ω : BoseFockSpace (OneParticleSpace m hm))) = 0
    simp only [inner_sub_right, inner_smul_right, hΩ, mul_one, sub_self]
  have htv : inner ℂ Ω (T (centered m hm v)) = 0 := by
    rw [← hfix]
    exact (hunit Ω (centered m hm v)).trans hv
  have hl : inner ℂ (centered m hm u) (T (centered m hm v)) =
      inner ℂ u (T (centered m hm v)) := by
    change inner ℂ ((u : BoseFockSpace (OneParticleSpace m hm)) - inner ℂ Ω u •
      (Ω : BoseFockSpace (OneParticleSpace m hm))) _ = _
    rw [inner_sub_left, inner_smul_left, htv, mul_zero, sub_zero]
  have he : T (centered m hm v) = T v - inner ℂ Ω v • Ω := by
    change T ((v : BoseFockSpace (OneParticleSpace m hm)) - inner ℂ Ω v •
      (Ω : BoseFockSpace (OneParticleSpace m hm))) = _
    rw [map_sub, map_smul, hfix]
  rw [correlation_eq_inner m hm u v ⟨ofRealSpace x, ofRealSpace_mem x⟩, operator_real,
    ContinuousLinearMap.comp_apply]
  erw [centered_idempotent m hm v]
  change inner ℂ (centered m hm u) (T (centered m hm v)) = _
  rw [hl, he, inner_sub_right, inner_smul_right]
  ring

/-- Strong closed-tube continuity also supplies the actual coefficient boundary limits. -/
theorem continuous_correlation (u v : ScalarFockSpace m hm) :
    Continuous (fun z : closedFutureTube => correlation m hm u v z) := by
  have he : (fun z : closedFutureTube => correlation m hm u v z) =
      fun z => inner ℂ (centered m hm u) (operator m hm z (centered m hm v)) :=
    funext fun z => correlation_eq_inner m hm u v z
  rw [he]
  exact continuous_const.inner (continuous_operator_apply m hm _)


/-- Complex time is the zeroth coordinate of the same spacetime construction. -/
def temporal (z : ℂ) : ComplexSpacetime := Pi.single 0 z

theorem temporal_margin (z : ℂ) : margin (temporal z) = z.im := by
  have hs : spatialPart (imagPart (temporal z)) = 0 := by
    ext i; simp [spatialPart, imagPart, temporal, Fin.succ_ne_zero]
  rw [margin, hs, norm_zero, sub_zero]
  simp [imagPart, temporal]

theorem temporal_mem {z : ℂ} (hz : 0 ≤ z.im) : temporal z ∈ closedFutureTube := by
  simpa only [closedFutureTube, mem_setOf_eq, temporal_margin] using hz

include hm in
theorem massive_energy_le {q : MinkowskiSpace} (hq : q ∈ massiveBand m) :
    2 * Real.pi * m ≤ q 0 := by
  have h := hq.2
  rw [lorentz_eq_time_spatial] at h
  have hk : 0 ≤ 2 * Real.pi * m := by positivity
  nlinarith [hq.1, sq_nonneg ‖spatialPart q‖]

include hm in
theorem cutSymbol_temporal (z : ℂ) : cutSymbol m (temporal z) =
    fun q => (massiveBand m).indicator (fun _ => (1 : ℂ)) q *
      FreeScalarComplexTimeCorrelation.symbol (2 * Real.pi * m) z (q 0) := by
  funext q
  by_cases hq : q ∈ massiveBand m
  · have hE : q 0 ∈ Ici (2 * Real.pi * m) := massive_energy_le m hm hq
    simp only [cutSymbol, indicator_of_mem hq, one_mul,
      FreeScalarComplexTimeCorrelation.symbol, indicator_of_mem hE]
    simp only [tubeSymbol, temporal, Pi.single_apply, mul_ite, mul_zero,
      Finset.sum_ite_eq', Finset.mem_univ, ite_true]
    congr 1
    ring
  · simp only [cutSymbol, indicator_of_notMem hq, zero_mul]

set_option backward.isDefEq.respectTransparency false in
/-- Temporal restriction agrees with the actual old energy calculus after centering. -/
theorem operator_temporal (z : ℂ) (hz : 0 ≤ z.im) :
    operator m hm ⟨temporal z, temporal_mem hz⟩ =
      (BorelPVM.offDiagOpB ((momentumPVM m hm).marginalPVMB 0)
        (FreeScalarComplexTimeCorrelation.symbol (2 * Real.pi * m) z)
        (FreeScalarComplexTimeCorrelation.symbol_measurable _ z)
        (FreeScalarComplexTimeCorrelation.symbol_le_one (by positivity) hz)).comp
          (centered m hm) := by
  let f := FreeScalarComplexTimeCorrelation.symbol (2 * Real.pi * m) z
  have hf : Measurable f := FreeScalarComplexTimeCorrelation.symbol_measurable _ z
  have hb : ∀ t, ‖f t‖ ≤ 1 := FreeScalarComplexTimeCorrelation.symbol_le_one (by positivity) hz
  have hp : ∀ q : MinkowskiSpace,
      ‖(massiveBand m).indicator (fun _ => (1 : ℂ)) q * f (q 0)‖ ≤ 1 := by
    intro q
    rw [norm_mul]
    simpa only [one_mul] using mul_le_mul (BorelPVM4.indicator_bound _ q) (hb (q 0))
      (norm_nonneg _) zero_le_one
  rw [← BorelPVM4.boundedOp_coordinate (momentumPVM m hm) 0 f hf hb,
    ← massive_projection_eq_centered,
    ← BorelPVM4.boundedOp_indicator _ _ (measurableSet_massiveBand m)]
  erw [BorelPVM4.boundedOp_mul _ _ _ _ _ _ _
      ((measurable_const.indicator (measurableSet_massiveBand m)).mul
        (hf.comp (measurable_pi_apply 0))) hp]
  exact BorelPVM4.boundedOp_congr _ (cutSymbol_temporal m hm z) _ _ _ _

set_option backward.isDefEq.respectTransparency false in
theorem correlation_temporal (u v : ScalarFockSpace m hm) (z : ℂ) (hz : 0 ≤ z.im) :
    correlation m hm u v (temporal z) =
      FreeScalarComplexTimeCorrelation.correlation m hm u v z := by
  rw [correlation_eq_inner m hm u v ⟨temporal z, temporal_mem hz⟩, operator_temporal m hm z hz,
    ContinuousLinearMap.comp_apply]
  erw [centered_idempotent m hm v]
  exact BorelPVM.offDiagOpB_inner _ _ _ _ _ _

theorem correlation_imaginary (u v : ScalarFockSpace m hm) (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation m hm u v (temporal ((τ : ℂ) * Complex.I)) = connected m hm u v τ hτ := by
  rw [correlation_temporal m hm u v _ (by simpa using hτ)]
  exact FreeScalarComplexTimeCorrelation.correlation_imaginary m hm u v τ hτ

/-- The semigroup has the vacuum-complement identity, rather than the full-space identity. -/
theorem operator_centered (z : closedFutureTube) :
    (operator m hm z).comp (centered m hm) = operator m hm z := by
  have h := (operator_add m hm z ⟨0, by simpa [ofRealSpace] using ofRealSpace_mem 0⟩).symm
  simpa only [add_zero, operator_zero] using h

set_option backward.isDefEq.respectTransparency false in
theorem operator_vacuum (z : closedFutureTube) :
    operator m hm z (vacuum (OneParticleSpace m hm)) = 0 := by
  have hc : centered m hm (vacuum (OneParticleSpace m hm)) = 0 := by
    rw [← massive_projection_eq_centered]
    exact massive_projection_vacuum m hm
  have h := congrArg (fun T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm =>
    T (vacuum (OneParticleSpace m hm))) (operator_centered m hm z)
  exact h.symm.trans ((congrArg (operator m hm z) hc).trans (map_zero _))

/-- The public real boundary is a strong limit from the entire closed future tube. -/
theorem operator_boundary_value (x : MinkowskiSpace) (v : ScalarFockSpace m hm) :
    Tendsto (fun z : closedFutureTube => operator m hm z v)
      (𝓝 ⟨ofRealSpace x, ofRealSpace_mem x⟩)
      (𝓝 (translation m hm x (centered m hm v))) := by
  have h := (continuous_operator_apply m hm v).tendsto ⟨ofRealSpace x, ofRealSpace_mem x⟩
  simpa only [operator_real, ContinuousLinearMap.comp_apply] using h

open FreeScalarVacuumAlgebraNet

/-- Continuation of actual bounded-observable vacuum coefficients. -/
def observableCorrelation (A B : globalAlgebra m hm) (z : ComplexSpacetime) : ℂ :=
  correlation m hm
    ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
      (vacuum (OneParticleSpace m hm)))
    ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
      (vacuum (OneParticleSpace m hm))) z

set_option backward.isDefEq.respectTransparency false in
theorem observableCorrelation_real (A B : globalAlgebra m hm) (x : MinkowskiSpace) :
    observableCorrelation m hm A B (ofRealSpace x) =
      vacuumState m hm (A * action m hm (x, 1) B) - vacuumState m hm A * vacuumState m hm B := by
  rw [observableCorrelation, correlation_real, ← poincare_translation]
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  let A₁ : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm := A
  let B₁ : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm := B
  have he : vacuumState m hm (A * action m hm (x, 1) B) =
      inner ℂ (A₁.adjoint Ω) (poincare m hm (x, 1) (B₁ Ω)) := by
    change inner ℂ Ω (A₁ (poincare m hm (x, 1) (B₁ (poincare m hm (x, 1)⁻¹ Ω)))) = _
    have hΩ : poincare m hm (x, 1)⁻¹ Ω = Ω := secondQuantization_vacuum _ _
    rw [hΩ, ContinuousLinearMap.adjoint_inner_left]
  change inner ℂ (A₁.adjoint Ω) (poincare m hm (x, 1) (B₁ Ω)) -
    inner ℂ (A₁.adjoint Ω) Ω * inner ℂ Ω (B₁ Ω) = _
  rw [he]
  simp only [ContinuousLinearMap.adjoint_inner_left]
  rfl

theorem observableCorrelation_temporal (A B : globalAlgebra m hm) (z : ℂ) (hz : 0 ≤ z.im) :
    observableCorrelation m hm A B (temporal z) =
      FreeScalarComplexTimeCorrelation.observableCorrelation m hm A B z :=
  correlation_temporal m hm _ _ z hz

theorem continuous_observableCorrelation (A B : globalAlgebra m hm) :
    Continuous (fun z : closedFutureTube => observableCorrelation m hm A B z) :=
  continuous_correlation m hm _ _

theorem differentiableAt_observableCorrelation (A B : globalAlgebra m hm)
    {z : ComplexSpacetime} (hz : z ∈ futureTube) :
    DifferentiableAt ℂ (observableCorrelation m hm A B) z :=
  (hasFDerivAt_correlation m hm _ _ hz).differentiableAt

theorem analyticOnNhd_observable_line (A B : globalAlgebra m hm) (z h : ComplexSpacetime) :
    AnalyticOnNhd ℂ (fun w : ℂ => observableCorrelation m hm A B (z + w • h))
      {w | z + w • h ∈ futureTube} := analyticOnNhd_line m hm _ _ z h

/-- The actual one-particle control remains nonzero and contracts at positive imaginary time. -/
theorem oneParticle_control :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
      Ψ ≠ 0 ∧ Ψ ∈ finiteParticle (OneParticleSpace m hm) ∧ centered m hm Ψ = Ψ ∧
      correlation m hm Ψ Ψ 0 ≠ 0 ∧
      ∀ τ : ℝ, 0 < τ →
        ‖correlation m hm Ψ Ψ (temporal ((τ : ℂ) * Complex.I))‖ < ‖correlation m hm Ψ Ψ 0‖ := by
  obtain ⟨f, hf, hn, hfin, hc, hz, hd⟩ := FreeScalarComplexTimeCorrelation.oneParticle_control m hm
  refine ⟨f, hf, hn, hfin, hc, ?_, ?_⟩
  · have he := correlation_temporal m hm
      (oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f))
      (oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)) 0 (by simp)
    simpa only [temporal, Pi.single_zero] using he.trans_ne hz
  · intro τ hτ
    rw [correlation_temporal m hm _ _ _ (by simpa using hτ.le)]
    have he := correlation_temporal m hm
      (oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f))
      (oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)) 0 (by simp)
    simp only [temporal, Pi.single_zero] at he
    rw [he]
    exact hd τ hτ


/-- A nonzero boundary coefficient stays nonzero at sufficiently small positive height. -/
theorem positive_height_control (A B : globalAlgebra m hm)
    (h0 : 0 < (observableCorrelation m hm A B 0).re) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ τ : ℝ, 0 < τ → τ < ε →
      0 < (observableCorrelation m hm A B (temporal ((τ : ℂ) * Complex.I))).re ∧
      observableCorrelation m hm A B (temporal ((τ : ℂ) * Complex.I)) ≠ 0 := by
  let path (τ : ℝ) : closedFutureTube :=
    ⟨temporal (((|τ| : ℝ) : ℂ) * Complex.I), temporal_mem (by simp)⟩
  have hp : Continuous path := by
    apply Continuous.subtype_mk
    exact (continuous_single 0).comp (by fun_prop)
  have hf : Continuous (fun τ : ℝ => (observableCorrelation m hm A B (path τ)).re) :=
    Complex.continuous_re.comp ((continuous_observableCorrelation m hm A B).comp hp)
  have hn : {τ : ℝ | 0 < (observableCorrelation m hm A B (path τ)).re} ∈ 𝓝 0 :=
    (isOpen_lt continuous_const hf).mem_nhds (by simpa [path, temporal] using h0)
  obtain ⟨ε, hε, hball⟩ := Metric.mem_nhds_iff.mp hn
  refine ⟨ε, hε, fun τ hτ hτε => ?_⟩
  have ht := hball (show τ ∈ Metric.ball (0 : ℝ) ε by
    simpa [Real.dist_eq, abs_of_pos hτ] using hτε)
  have hpos : 0 < (observableCorrelation m hm A B (temporal ((τ : ℂ) * Complex.I))).re := by
    simpa only [mem_setOf_eq, path, abs_of_pos hτ] using ht
  refine ⟨hpos, ?_⟩
  intro he
  rw [he, Complex.zero_re] at hpos
  exact (lt_irrefl 0) hpos

open FreeScalarSubregionClustering in
/-- The construction is nontrivial on an actual bounded-region nonscalar observable,
including strictly interior tube points. No separated cross coefficient is asserted nonzero. -/
theorem local_observable_control :
    Bornology.IsBounded (modeRegion m hm) ∧ (modeRegion m hm).Nonempty ∧
      ∃ C : regionAlgebra m hm (modeRegion m hm),
        vacuumState m hm (embed m hm (modeRegion m hm) C) = 0 ∧
        (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
          c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
        0 < (observableCorrelation m hm (star (embed m hm (modeRegion m hm) C))
          (embed m hm (modeRegion m hm) C) 0).re ∧
        ∃ ε : ℝ, 0 < ε ∧ ∀ τ : ℝ, 0 < τ → τ < ε →
          temporal ((τ : ℂ) * Complex.I) ∈ futureTube ∧
          observableCorrelation m hm (star (embed m hm (modeRegion m hm) C))
            (embed m hm (modeRegion m hm) C) (temporal ((τ : ℂ) * Complex.I)) ≠ 0 := by
  obtain ⟨C, hC, hp, hn⟩ := mode_observable_control m hm
  let B := embed m hm (modeRegion m hm) C
  have hpos : 0 < (observableCorrelation m hm (star B) B 0).re := by
    have he := observableCorrelation_real m hm (star B) B 0
    have hx : ofRealSpace 0 = 0 := by ext i; simp [ofRealSpace]
    have hg : (1 : PoincareCover) = (0, 1) := rfl
    rw [hx, ← hg, action_one, show vacuumState m hm B = 0 from hC, mul_zero, sub_zero] at he
    rw [he]
    exact hp
  obtain ⟨ε, hε, hh⟩ := positive_height_control m hm (star B) B hpos
  refine ⟨modeRegion_bounded m hm, modeRegion_nonempty m hm, C, hC, hn, hpos,
    ε, hε, fun τ hτ hτε => ⟨?_, (hh τ hτ hτε).2⟩⟩
  simpa only [futureTube, mem_setOf_eq, temporal_margin, Complex.mul_im,
    Complex.ofReal_re, Complex.I_im, mul_one, Complex.ofReal_im, Complex.I_re,
    mul_zero, add_zero] using hτ


set_option backward.isDefEq.respectTransparency false in
/-- The imaginary-time operator is the existing Euclidean evolution with its vacuum removed. -/
theorem operator_imaginary (τ : ℝ) (hτ : 0 ≤ τ) :
    operator m hm ⟨temporal ((τ : ℂ) * Complex.I), temporal_mem (by simpa using hτ)⟩ =
      (evolution m hm τ hτ).comp (centered m hm) := by
  let E := (momentumPVM m hm).marginalPVMB 0
  let g := ProjectionValuedMeasure.laplaceKernelC τ
  have hg : Measurable g := (ProjectionValuedMeasure.laplaceKernelC_continuous τ).measurable
  have hb : ∀ t, ‖g t‖ ≤ 1 := BorelPVM.norm_laplaceKernelC_le_one hτ
  have hs := FreeScalarComplexTimeCorrelation.symbol_imaginary
    (show 0 ≤ 2 * Real.pi * m by positivity) τ
  have hms : Measurable (fun t => (Ici (2 * Real.pi * m)).indicator
      (fun _ => (1 : ℂ)) t * g t) :=
    (measurable_const.indicator measurableSet_Ici).mul hg
  have hbs : ∀ t, ‖(Ici (2 * Real.pi * m)).indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ 1 := by
    intro t
    by_cases ht : t ∈ Ici (2 * Real.pi * m)
    · simpa only [indicator_of_mem ht, one_mul] using hb t
    · simp only [indicator_of_notMem ht, zero_mul, norm_zero, zero_le_one]
  have he := BorelPVM.offDiagOpB_proj_right_of E g hg hb measurableSet_Ici hms hbs
  rw [operator_temporal m hm _ (by simpa using hτ)]
  rw [BorelPVM.offDiagOpB_congr _ hs _ _ hms hbs, ← he]
  change ((evolution m hm τ hτ).comp ((E.proj _ _).toClm)).comp (centered m hm) = _
  rw [← centered_eq_above_threshold m hm]
  apply ContinuousLinearMap.ext
  intro v
  change evolution m hm τ hτ (centered m hm (centered m hm v)) = _
  rw [centered_idempotent m hm v]
  rfl

/-- In the strict tube the actual massive operator is a strict contraction. -/
theorem norm_operator_lt_one (z : closedFutureTube) (hz : z.val ∈ futureTube) :
    ‖operator m hm z‖ < 1 := by
  apply (norm_operator_le m hm z).trans_lt
  apply Real.exp_lt_one_iff.mpr
  have hy : FutureTimelike (imagPart z) := sub_pos.mp hz
  have hs := Real.sqrt_pos.mpr (futureTimelike_mass_pos hy)
  have hk : 0 < 2 * Real.pi * m := by positivity
  nlinarith [mul_pos hk hs]

/-- The same invariant tube bound for actual bounded observables has their operator norms. -/
theorem norm_observableCorrelation_le (A B : globalAlgebra m hm) {z : ComplexSpacetime}
    (hz : z ∈ closedFutureTube) :
    ‖observableCorrelation m hm A B z‖ ≤ Real.exp (-(2 * Real.pi * m) *
      Real.sqrt (-lorentzInner (imagPart z) (imagPart z))) *
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  have hΩ : ‖Ω‖ = 1 := vacuum_norm _
  have hn (T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) :
      ‖centered m hm (T Ω)‖ ≤ ‖T‖ := by
    apply (norm_centered_le m hm _).trans
    calc
      ‖T Ω‖ ≤ ‖T‖ * ‖Ω‖ := T.le_opNorm Ω
      _ = ‖T‖ := by rw [hΩ, mul_one]
  have hA := hn (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
  rw [ContinuousLinearMap.adjoint.norm_map] at hA
  apply (norm_correlation_le m hm _ _ hz).trans
  apply mul_le_mul
  · exact mul_le_mul_of_nonneg_left hA (Real.exp_pos _).le
  · exact hn B
  · exact norm_nonneg _
  · positivity


/-- Joint complex differentiability, without asserting a multivariable power-series certificate. -/
theorem differentiableOn_correlation (u v : ScalarFockSpace m hm) :
    DifferentiableOn ℂ (correlation m hm u v) futureTube :=
  fun _ hz => (hasFDerivAt_correlation m hm u v hz).differentiableAt.differentiableWithinAt

theorem observableCorrelation_boundary_value (A B : globalAlgebra m hm) (x : MinkowskiSpace) :
    Tendsto (fun z : closedFutureTube => observableCorrelation m hm A B z)
      (𝓝 ⟨ofRealSpace x, ofRealSpace_mem x⟩)
      (𝓝 (vacuumState m hm (A * action m hm (x, 1) B) -
        vacuumState m hm A * vacuumState m hm B)) := by
  have h := (continuous_observableCorrelation m hm A B).tendsto
    ⟨ofRealSpace x, ofRealSpace_mem x⟩
  simpa only [observableCorrelation_real] using h

include hm in
/-- A genuine null imaginary direction is a closed-tube boundary point, not an interior
point. Actual shell phases approach zero there; this is a pointwise shell control,
not a claim of nonzero spectral projections at arbitrarily low directional frequency. -/
theorem null_boundary_control :
    let z : ComplexSpacetime := fun i => Complex.I * (nullDirection i : ℂ)
    z ∈ closedFutureTube ∧ z ∉ futureTube ∧
      ∀ ε : ℝ, 0 < ε → ∃ p : PauliJordan.Momentum,
        let q := MassShellSpectrum.totalMomentum m 1 (fun _ => p)
        q ∈ massiveBand m ∧ 0 < phasePairing q (imagPart z) ∧
          phasePairing q (imagPart z) < ε := by
  let z : ComplexSpacetime := fun i => Complex.I * (nullDirection i : ℂ)
  have hy : imagPart z = nullDirection := by ext i; simp [imagPart, z]
  have hn : ‖spatialPart nullDirection‖^2 = 1 := by
    rw [EuclideanSpace.real_norm_sq_eq]
    norm_num [spatialPart, nullDirection, Fin.sum_univ_succ]
  have hnorm : ‖spatialPart nullDirection‖ = 1 := by
    nlinarith [norm_nonneg (spatialPart nullDirection)]
  have hmargin : margin z = 0 := by rw [margin, hy, hnorm]; norm_num [nullDirection]
  refine ⟨by change 0 ≤ margin z; rw [hmargin], by change ¬0 < margin z; rw [hmargin]; simp, ?_⟩
  intro ε hε
  change ∃ p : PauliJordan.Momentum,
    let q := MassShellSpectrum.totalMomentum m 1 (fun _ => p)
    q ∈ massiveBand m ∧ 0 < phasePairing q (imagPart z) ∧
      phasePairing q (imagPart z) < ε
  rw [hy]
  exact null_no_positive_frequency_gap m hm ε hε

#check operator_real
#check operator_imaginary
#check hasFDerivAt_correlation
#check local_observable_control
example : temporal Complex.I ∈ futureTube := by
  simp [futureTube, temporal_margin]
example (u v : ScalarFockSpace 1 one_pos) :
    DifferentiableAt ℂ (correlation 1 one_pos u v) (temporal Complex.I) :=
  (hasFDerivAt_correlation 1 one_pos u v (by simp [futureTube, temporal_margin])).differentiableAt

assert_pure_kernel ComplexSpacetime
assert_pure_kernel imagPart
assert_pure_kernel ofRealSpace
assert_pure_kernel margin
assert_pure_kernel futureTube
assert_pure_kernel closedFutureTube
assert_pure_kernel continuous_spatialPart
assert_pure_kernel continuous_margin
assert_pure_kernel isOpen_futureTube
assert_pure_kernel massive_spatial_le
assert_pure_kernel massive_coordinate_le
assert_pure_kernel phase_margin_lower
assert_pure_kernel massive_phase_lower_closed
assert_pure_kernel cutSymbol
assert_pure_kernel cutSymbol_measurable
assert_pure_kernel continuous_cutSymbol
assert_pure_kernel cutSymbol_bound
assert_pure_kernel cutSymbol_le_one
assert_pure_kernel phaseForm
assert_pure_kernel phaseForm_apply
assert_pure_kernel continuous_phaseForm
assert_pure_kernel phaseForm_bound
assert_pure_kernel derivativeSymbol
assert_pure_kernel derivativeSymbol_measurable
assert_pure_kernel cutSymbol_hasFDerivAt
assert_pure_kernel derivativeSymbol_bound
assert_pure_kernel hasFDerivAt_integral_cutSymbol
assert_pure_kernel operator
assert_pure_kernel norm_operator_le
assert_pure_kernel continuous_operator_apply
assert_pure_kernel correlation
assert_pure_kernel correlation_eq_inner
assert_pure_kernel norm_correlation_le
assert_pure_kernel correlationDerivative
assert_pure_kernel hasFDerivAt_correlation
assert_pure_kernel analyticOnNhd_line
assert_pure_kernel closedFutureTube_add
assert_pure_kernel tubeSymbol_add
assert_pure_kernel cutSymbol_add
assert_pure_kernel operator_add
assert_pure_kernel ofRealSpace_mem
assert_pure_kernel realSymbol_norm
assert_pure_kernel realSymbol_measurable
assert_pure_kernel realOperator
assert_pure_kernel realOperator_add
assert_pure_kernel realOperator_coordinate
assert_pure_kernel translation_add
assert_pure_kernel realOperator_eq_translation
assert_pure_kernel operator_real
assert_pure_kernel operator_zero
assert_pure_kernel centered_idempotent
assert_pure_kernel correlation_zero
assert_pure_kernel correlation_real
assert_pure_kernel continuous_correlation
assert_pure_kernel temporal
assert_pure_kernel temporal_margin
assert_pure_kernel temporal_mem
assert_pure_kernel massive_energy_le
assert_pure_kernel cutSymbol_temporal
assert_pure_kernel operator_temporal
assert_pure_kernel correlation_temporal
assert_pure_kernel correlation_imaginary
assert_pure_kernel operator_centered
assert_pure_kernel operator_vacuum
assert_pure_kernel operator_boundary_value
assert_pure_kernel observableCorrelation
assert_pure_kernel observableCorrelation_real
assert_pure_kernel observableCorrelation_temporal
assert_pure_kernel continuous_observableCorrelation
assert_pure_kernel differentiableAt_observableCorrelation
assert_pure_kernel analyticOnNhd_observable_line
assert_pure_kernel oneParticle_control
assert_pure_kernel positive_height_control
assert_pure_kernel local_observable_control
assert_pure_kernel operator_imaginary
assert_pure_kernel norm_operator_lt_one
assert_pure_kernel norm_observableCorrelation_le
assert_pure_kernel differentiableOn_correlation
assert_pure_kernel observableCorrelation_boundary_value
assert_pure_kernel null_boundary_control
#print axioms operator_real
#print axioms operator_imaginary
#print axioms operator_add
#print axioms operator_boundary_value
#print axioms norm_observableCorrelation_le
#print axioms hasFDerivAt_correlation
#print axioms analyticOnNhd_line
#print axioms local_observable_control
#print axioms oneParticle_control
#print axioms null_boundary_control

end PhysProof.FreeScalarFutureTubeCorrelation
