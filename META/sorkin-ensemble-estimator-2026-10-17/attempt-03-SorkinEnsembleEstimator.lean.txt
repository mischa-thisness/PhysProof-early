/- @dashboard
id: sorkin_ensemble_estimator
label: Three-path ensemble estimator and calibration
domain: quantum_info
phase: 10
difficulty: medium
blocks: sorkin_three_slit_test
blockedBy: sorkin_detector_response
desc: Derives the ratio of averaged eight-setting contrasts and pair scales, with a covariance identity, calibrated error bound and finite-sample controls.
relevance: Separates averaging ratios from dividing averaged terms. A deterministic calibration bound survives arbitrary dependence between cycles; statistical unbiasedness is a separate question.
ref: Kauten et al., New J. Phys. 19, 033017 (2017), equations 4-5 and supplemental S4
url: https://arxiv.org/abs/1508.03253
-/

/- PLAIN
Each shutter cycle produces an interference contrast and a scale. Dividing the
total contrast by the total scale weights the cycles differently from averaging
their individual ratios. This module calculates that difference and bounds the
effect of independently calibrated errors across a complete collection of cycles.
confidence: 94
breaks: The finite collection is explicit; it does not prove that sampling, filtering, detector corrections or confidence intervals match a particular apparatus.
-/

import PhysProof.Physics.Quantum.SorkinDetectorResponse

/-!
# A finite version of the ratio-of-averages estimator

Kauten et al., DOI 10.1088/1367-2630/aa5d98, equation 5, form the ratio of
averaged contrasts and averaged pairwise scales. Here every cycle retains its
eight readouts. The scale is evaluated before averaging, so cancellation of
oppositely signed pairwise interference is not silently moved inside an absolute
value. Weights are nonnegative and sum to one. They may describe a finite batch
or a finite sampling law; the interpretation must be specified by the caller.

All error bounds are deterministic. There is no assumption of independence
between cycles, and no inference that adding cycles shrinks a worst-case error.
The covariance identity compares two finite statistics. It does not make a ratio
of random averages an unbiased estimator. An explicit two-draw control below
shows the distinction, without claiming it represents the published apparatus.
-/

set_option autoImplicit false
set_option linter.style.longLine false

noncomputable section
open scoped BigOperators

namespace PhysProof.Quantum.SorkinEnsembleEstimator

open PhysProof.Quantum.SorkinDetectorResponse

structure Ensemble (ι : Type*) [Fintype ι] where
  weight : ι → ℝ
  weight_nonneg : ∀ i, 0 ≤ weight i
  weight_sum : ∑ i, weight i = 1
  cycle : ι → Readings

variable {ι : Type*} [Fintype ι]

def Ensemble.average (e : Ensemble ι) (f : ι → ℝ) : ℝ :=
  ∑ i, e.weight i * f i

def Ensemble.residualMean (e : Ensemble ι) : ℝ := e.average (fun i => (e.cycle i).residual)
def Ensemble.scaleMean (e : Ensemble ι) : ℝ := e.average (fun i => (e.cycle i).pairScale)
def Ensemble.ratioOfMeans (e : Ensemble ι) : ℝ := e.residualMean / e.scaleMean
def Ensemble.meanOfRatios (e : Ensemble ι) : ℝ := e.average (fun i => (e.cycle i).kappa)

/-- Finite covariance of the pairwise scale with the cycle's normalized contrast. -/
def Ensemble.scaleCovariance (e : Ensemble ι) : ℝ :=
  e.average (fun i => (e.cycle i).pairScale * (e.cycle i).kappa) -
    e.scaleMean * e.meanOfRatios

theorem Ensemble.average_const (e : Ensemble ι) (c : ℝ) :
    e.average (fun _ => c) = c := by
  simp [average, ← Finset.sum_mul, e.weight_sum]

theorem Ensemble.scaleMean_pos (e : Ensemble ι)
    (hscale : ∀ i, 0 < (e.cycle i).pairScale) : 0 < e.scaleMean := by
  have hw : ∃ i, 0 < e.weight i := by
    by_contra h
    push Not at h
    have hs : ∑ i, e.weight i ≤ 0 := Finset.sum_nonpos (fun i _ => h i)
    rw [e.weight_sum] at hs
    norm_num at hs
  rcases hw with ⟨j, hj⟩
  apply Finset.sum_pos'
  · intro i _
    exact mul_nonneg (e.weight_nonneg i) (hscale i).le
  · exact ⟨j, Finset.mem_univ _, mul_pos hj (hscale j)⟩

/-- Multiplying each physically defined cycle ratio by its actual scale
recovers the contrast before averaging. -/
theorem Ensemble.residualMean_eq_scaled_ratios (e : Ensemble ι)
    (hscale : ∀ i, (e.cycle i).pairScale ≠ 0) :
    e.residualMean =
      e.average (fun i => (e.cycle i).pairScale * (e.cycle i).kappa) := by
  apply Finset.sum_congr rfl
  intro i _
  dsimp only
  rw [Readings.kappa]
  field_simp [hscale i]

/-- The estimator discrepancy is precisely a scale-ratio covariance term.
This is a finite algebraic identity, not a statistical unbiasedness theorem. -/
theorem Ensemble.ratioOfMeans_eq_mean_add_covariance (e : Ensemble ι)
    (hscale : ∀ i, 0 < (e.cycle i).pairScale) :
    e.ratioOfMeans = e.meanOfRatios + e.scaleCovariance / e.scaleMean := by
  have hn := ne_of_gt (e.scaleMean_pos hscale)
  have he := e.residualMean_eq_scaled_ratios (fun i => ne_of_gt (hscale i))
  unfold ratioOfMeans scaleCovariance
  rw [← he]
  field_simp
  ring

/-- Constant cycle scale is a sufficient condition for the two averages to agree. -/
theorem Ensemble.constant_scale (e : Ensemble ι) (d : ℝ) (hd : 0 < d)
    (hscale : ∀ i, (e.cycle i).pairScale = d) :
    e.ratioOfMeans = e.meanOfRatios := by
  have hs : e.scaleMean = d := by
    simp_rw [scaleMean, hscale]
    exact e.average_const d
  have hr := e.residualMean_eq_scaled_ratios (fun i => by rw [hscale i]; exact ne_of_gt hd)
  unfold ratioOfMeans
  rw [hr, hs]
  unfold average meanOfRatios
  simp_rw [hscale]
  rw [Finset.sum_div]
  apply Finset.sum_congr rfl
  intro i _
  field_simp

/-- Pointwise affine Born nulls survive averaging even when amplitudes, gains
and backgrounds vary between cycles. Each cycle must keep its path amplitudes
and detector response fixed across its eight shutter settings. -/
theorem Ensemble.affine_ideal_null (e : Ensemble ι) (a b c : ι → ℂ)
    (g background : ι → ℝ)
    (hmodel : ∀ i, e.cycle i = (ideal (a i) (b i) (c i)).affine (g i) (background i))
    (hscale : 0 < e.scaleMean) : 0 < e.scaleMean ∧ e.ratioOfMeans = 0 := by
  refine ⟨hscale, ?_⟩
  have hr : e.residualMean = 0 := by
    apply Finset.sum_eq_zero
    intro i _
    dsimp only
    rw [hmodel i, Readings.residual_affine, ideal_residual]
    ring
  rw [ratioOfMeans, hr, zero_div]

/-- Deterministic propagation of eight per-setting errors per cycle. The error
envelope is averaged with the same weights; no independence is needed. -/
theorem Ensemble.calibrated_residual_bound (e : Ensemble ι) (a b c : ι → ℂ)
    (g background eta : ι → ℝ)
    (herror : ∀ i, ErrorBounds ((ideal (a i) (b i) (c i)).affine (g i) (background i))
      (e.cycle i) (eta i)) :
    |e.residualMean| ≤ 8 * e.average eta := by
  have hb (i : ι) : |(e.cycle i).residual| ≤ 8 * eta i := by
    have h := residual_error_bound _ _ _ (herror i)
    simpa only [Readings.residual_affine, ideal_residual, mul_zero, sub_zero] using h
  calc
    |e.residualMean| ≤ ∑ i, |e.weight i * (e.cycle i).residual| := Finset.abs_sum_le_sum_abs _ _
    _ = ∑ i, e.weight i * |(e.cycle i).residual| := by
      apply Finset.sum_congr rfl
      intro i _
      rw [abs_mul, abs_of_nonneg (e.weight_nonneg i)]
    _ ≤ ∑ i, e.weight i * (8 * eta i) :=
      Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (hb i) (e.weight_nonneg i))
    _ = 8 * e.average eta := by
      rw [average, Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      ring

theorem Ensemble.calibrated_ratio_bound (e : Ensemble ι) (a b c : ι → ℂ)
    (g background eta : ι → ℝ)
    (herror : ∀ i, ErrorBounds ((ideal (a i) (b i) (c i)).affine (g i) (background i))
      (e.cycle i) (eta i)) (hscale : 0 < e.scaleMean) :
    |e.ratioOfMeans| ≤ 8 * e.average eta / e.scaleMean := by
  rw [ratioOfMeans, abs_div, abs_of_pos hscale]
  exact (div_le_div_iff_of_pos_right hscale).mpr
    (e.calibrated_residual_bound a b c g background eta herror)

/-- Common detector gain and background applied across the complete collection. -/
def Ensemble.affine (e : Ensemble ι) (g background : ℝ) : Ensemble ι :=
  { e with cycle := fun i => (e.cycle i).affine g background }

theorem Ensemble.affine_scaleMean (e : Ensemble ι) (g background : ℝ) (hg : 0 ≤ g) :
    (e.affine g background).scaleMean = g * e.scaleMean := by
  simp only [scaleMean, average, affine, Readings.pairScale_affine _ _ _ hg]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  ring

/-- A single positive gain cancels against the averaged actual scales too. -/
theorem Ensemble.affine_ratioOfMeans (e : Ensemble ι) (g background : ℝ)
    (hg : 0 < g) (hscale : 0 < e.scaleMean) :
    0 < (e.affine g background).scaleMean ∧
      (e.affine g background).ratioOfMeans = e.ratioOfMeans := by
  have hs := e.affine_scaleMean g background hg.le
  have hr : (e.affine g background).residualMean = g * e.residualMean := by
    simp only [residualMean, average, affine, Readings.residual_affine]
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro i _
    ring
  refine ⟨by rw [hs]; exact mul_pos hg hscale, ?_⟩
  unfold ratioOfMeans
  rw [hr, hs]
  exact mul_div_mul_left _ _ (ne_of_gt hg)

/-- Averaging the readout fields is a different operation from averaging the
absolute pairwise contrasts used in the paper's normalization. -/
def Ensemble.averagedReadings (e : Ensemble ι) : Readings :=
  ⟨e.average (fun i => (e.cycle i).closed), e.average (fun i => (e.cycle i).a),
    e.average (fun i => (e.cycle i).b), e.average (fun i => (e.cycle i).c),
    e.average (fun i => (e.cycle i).ab), e.average (fun i => (e.cycle i).ac),
    e.average (fun i => (e.cycle i).bc), e.average (fun i => (e.cycle i).abc)⟩

def oppositePhases : Ensemble Bool where
  weight := fun _ => 1/2
  weight_nonneg := by intro _; norm_num
  weight_sum := by norm_num
  cycle := fun i => if i then ideal 1 (-1) 0 else ideal 1 1 0

/-- Two valid Born cycles retain positive averaged pairwise scale, while
computing the scale after fieldwise averaging would erase the normalization. -/
theorem normalization_order_counterexample :
    oppositePhases.scaleMean = 2 ∧ oppositePhases.averagedReadings.pairScale = 0 ∧
      oppositePhases.ratioOfMeans = 0 := by
  norm_num [oppositePhases, Ensemble.scaleMean, Ensemble.average,
    Ensemble.averagedReadings, Ensemble.residualMean, Ensemble.ratioOfMeans,
    ideal, Readings.residual, Readings.pairScale, Readings.pairAB, Readings.pairAC,
    Readings.pairBC]

/-- Two explicitly nonnegative readout cycles, with different positive scales. -/
def contrastCycle (high : Bool) : Readings :=
  if high then { (ideal 1 1 1).affine 2 0 with abc := 17 }
  else { ideal 1 1 1 with abc := 10 }

def twoCycles : Ensemble Bool where
  weight := fun _ => 1/2
  weight_nonneg := by intro _; norm_num
  weight_sum := by norm_num
  cycle := contrastCycle

/-- Zero averaged contrast does not make the mean of individual ratios zero. -/
theorem averaging_order_counterexample :
    twoCycles.residualMean = 0 ∧ twoCycles.scaleMean = 9 ∧
    twoCycles.ratioOfMeans = 0 ∧ twoCycles.meanOfRatios = 1/24 ∧
    twoCycles.scaleCovariance = -(3/8) := by
  norm_num [twoCycles, Ensemble.residualMean, Ensemble.scaleMean, Ensemble.average,
    Ensemble.ratioOfMeans, Ensemble.meanOfRatios, Ensemble.scaleCovariance,
    contrastCycle, ideal, Readings.affine, Readings.map, Readings.residual,
    Readings.pairScale, Readings.pairAB, Readings.pairAC, Readings.pairBC, Readings.kappa]

/-- A batch with two independent fair draws from the explicit two-cycle law.
The distribution over batches is the four equally weighted Boolean pairs. -/
def twoDrawBatch (sample : Bool × Bool) : Ensemble Bool where
  weight := fun _ => 1/2
  weight_nonneg := by intro _; norm_num
  weight_sum := by norm_num
  cycle := fun i => contrastCycle (if i then sample.2 else sample.1)

/-- The expected two-draw ratio of averages is nonzero although the population
ratio is zero. Dividing sample means does not by itself prove unbiasedness. -/
theorem finite_sample_ratio_bias :
    twoCycles.ratioOfMeans = 0 ∧
      (∑ sample : Bool × Bool, (1/4 : ℝ) * (twoDrawBatch sample).ratioOfMeans) = 1/48 := by
  constructor
  · exact averaging_order_counterexample.2.2.1
  · norm_num [twoDrawBatch, Ensemble.ratioOfMeans, Ensemble.residualMean,
      Ensemble.scaleMean, Ensemble.average, contrastCycle, ideal, Readings.affine,
      Readings.map, Readings.residual, Readings.pairScale, Readings.pairAB,
      Readings.pairAC, Readings.pairBC, Fintype.sum_prod_type]

#check Ensemble.ratioOfMeans_eq_mean_add_covariance
#check Ensemble.calibrated_ratio_bound
#check averaging_order_counterexample
#check finite_sample_ratio_bias

assert_pure_kernel Ensemble.scaleMean_pos
assert_pure_kernel Ensemble.residualMean_eq_scaled_ratios
assert_pure_kernel Ensemble.ratioOfMeans_eq_mean_add_covariance
assert_pure_kernel Ensemble.constant_scale
assert_pure_kernel Ensemble.affine_ideal_null
assert_pure_kernel Ensemble.calibrated_residual_bound
assert_pure_kernel Ensemble.calibrated_ratio_bound
assert_pure_kernel Ensemble.affine_ratioOfMeans
assert_pure_kernel normalization_order_counterexample
assert_pure_kernel averaging_order_counterexample
assert_pure_kernel finite_sample_ratio_bias

end PhysProof.Quantum.SorkinEnsembleEstimator
