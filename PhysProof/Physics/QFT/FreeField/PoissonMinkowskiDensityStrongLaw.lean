/- @dashboard
id: poisson_minkowski_density_strong_law
label: Almost-Sure Minkowski Density Recovery
phase: 6
difficulty: hard
blocks:
blockedBy: poisson_minkowski_count_concentration
desc: Actual and distinct cube-count densities converge almost surely to the process density.
relevance: Recovers density from one realization while preserving finite-window fluctuations.
diffRationale: Summable actual probabilities earn a measurable countable all-tail certificate.
ref: First Borel-Cantelli lemma and the real p-series test
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/OuterMeasure/BorelCantelli.html
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiCountConcentration
import Mathlib.Analysis.PSeries
import Mathlib.MeasureTheory.OuterMeasure.BorelCantelli

/-!
# Almost-sure density recovery along actual Minkowski cubes

The earned Chebyshev probabilities are summable because the actual cube volume
is `16 * (n + 1)^4`. The first Borel-Cantelli lemma and countably many positive
thresholds produce one measurable conull certificate. On this certificate every
positive error tolerance is eventually respected. The existing simultaneous
simplicity theorem transfers the all-tail statement to distinct retained points.

The windows are the fixed deterministic growing cubes. No independence of these
overlapping windows, adaptive-window limit, generic-manifold theorem, or new
meaning for an opaque pregeometry predicate is assumed or asserted.
-/

/- PLAIN
One realization can fluctuate in a small window while its density settles down
as the fixed observation cubes expand. The probability bounds are small enough
that repeated large errors cannot persist at any fixed positive tolerance.
confidence: 97
breaks: The window sequence is fixed in advance. This does not justify selecting
windows from the observed points or reconstructing a general curved geometry.
-/

set_option autoImplicit false
open MeasureTheory ProbabilityTheory Filter Set
open scoped ENNReal NNReal Topology

namespace PhysProof.PoissonMinkowskiDensityStrongLaw
open PoissonMinkowskiLocallyFinite PoissonMinkowskiBoundedLaw
open PoissonMinkowskiCountConcentration PoissonMinkowskiDistinctCount

/-- The countable certificate uses only the earned measurable regional count. -/
def CubeDensityCertificate (ρ : ℝ≥0) (ω : Sample) : Prop :=
  ∀ k : ℕ, ∃ N : ℕ, ∀ n ≥ N,
    |densityError ρ (growingCube n) ω| < 1 / ((k : ℝ) + 1)

#check CubeDensityCertificate

/-- Actual count-density errors are measurable for each fixed cube. -/
theorem cube_densityError_measurable (ρ : ℝ≥0) (n : ℕ) :
    Measurable (densityError ρ (growingCube n)) :=
  ((bounded_count_measurable _ (growingCube_measurable n)).div_const _).sub_const _

theorem cubeDensityCertificate_measurable (ρ : ℝ≥0) :
    MeasurableSet {ω | CubeDensityCertificate ρ ω} := by
  simp only [CubeDensityCertificate, setOf_forall, setOf_exists]
  apply MeasurableSet.iInter
  intro k
  apply MeasurableSet.iUnion
  intro N
  apply MeasurableSet.iInter
  intro n
  apply MeasurableSet.iInter
  intro _
  exact measurableSet_lt (cube_densityError_measurable ρ n).abs measurable_const

/-- The concrete fourth-power cube-volume reciprocal is summable. -/
theorem cube_reciprocal_fourth_summable :
    Summable (fun n : ℕ => 1 / ((n : ℝ) + 1) ^ 4) := by
  simpa only [Nat.cast_add, Nat.cast_one] using
    (summable_nat_add_iff (f := fun n : ℕ => 1 / (n : ℝ) ^ 4) 1).2
      (Real.summable_one_div_nat_pow.2 (by decide : 1 < 4))

/-- The actual deviation probabilities, not only a formal bound, have a finite sum. -/
theorem cube_error_probabilities_summable (ρ : ℝ≥0) (ε : ℝ) (hε : 0 < ε) :
    Summable (fun n => (samplingLaw ρ).real
      {ω | ε ≤ |densityError ρ (growingCube n) ω|}) := by
  apply Summable.of_nonneg_of_le (fun _ => measureReal_nonneg) _
    (cube_reciprocal_fourth_summable.mul_left ((ρ : ℝ) / (16 * ε ^ 2)))
  intro n
  calc
    _ ≤ (ρ : ℝ) / (ε ^ 2 * volume.real (growingCube n)) :=
      density_error_bound ρ _ (growingCube_measurable n) (growingCube_bounded n)
        (growingCube_volume_pos n) ε hε
    _ = (ρ : ℝ) / (16 * ε ^ 2) * (1 / ((n : ℝ) + 1) ^ 4) := by
      rw [growingCube_real_volume]
      simp only [mul_pow, div_eq_mul_inv, mul_inv_rev, one_mul]
      ring

/-- Finite probability measures justify the real-to-ENNReal conversion used by Borel-Cantelli. -/
theorem cube_error_measure_sum_ne_top (ρ : ℝ≥0) (ε : ℝ) (hε : 0 < ε) :
    (∑' n, samplingLaw ρ {ω | ε ≤ |densityError ρ (growingCube n) ω|}) ≠ ∞ := by
  have h := (cube_error_probabilities_summable ρ ε hε).tsum_ofReal_ne_top
  simpa only [measureReal_def, ENNReal.ofReal_toReal (measure_ne_top _ _)] using h

/-- First Borel-Cantelli needs no independence of the overlapping cubes. -/
theorem samplingLaw_ae_cube_error_eventually (ρ : ℝ≥0) (ε : ℝ) (hε : 0 < ε) :
    ∀ᵐ ω ∂samplingLaw ρ, ∀ᶠ n in atTop, |densityError ρ (growingCube n) ω| < ε := by
  have h := ae_eventually_notMem (cube_error_measure_sum_ne_top ρ ε hε)
  simpa only [mem_setOf_eq, not_le] using h

/-- One measurable conull set controls every member of the countable positive threshold family. -/
theorem samplingLaw_ae_cubeDensityCertificate (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ, CubeDensityCertificate ρ ω := by
  apply ae_all_iff.2
  intro k
  have h := samplingLaw_ae_cube_error_eventually ρ (1 / ((k : ℝ) + 1)) (by positivity)
  simpa only [eventually_atTop] using h

/-- Archimedean approximation promotes the countable certificate to every positive tolerance. -/
theorem CubeDensityCertificate.all_tail (ρ : ℝ≥0) (ω : Sample)
    (hω : CubeDensityCertificate ρ ω) (ε : ℝ) (hε : 0 < ε) :
    ∃ N : ℕ, ∀ n ≥ N, |densityError ρ (growingCube n) ω| < ε := by
  obtain ⟨k, hk⟩ := exists_nat_one_div_lt hε
  obtain ⟨N, hN⟩ := hω k
  exact ⟨N, fun n hn => (hN n hn).trans hk⟩

/-- Both actual multiplicity counts and distinct retained counts obey the same all-tail limit. -/
theorem samplingLaw_ae_cube_all_tail (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ, ∀ ε > 0, ∃ N : ℕ, ∀ n ≥ N,
      |(sampleMeasure ω).real (growingCube n) / volume.real (growingCube n) - ρ| < ε ∧
      |(distinctCount (growingCube n) ω : ℝ) / volume.real (growingCube n) - ρ| < ε := by
  filter_upwards [samplingLaw_ae_cubeDensityCertificate ρ,
    samplingLaw_ae_distinctCount ρ] with ω hω hd
  intro ε hε
  obtain ⟨N, hN⟩ := hω.all_tail ρ ω ε hε
  refine ⟨N, fun n hn => ⟨hN n hn, ?_⟩⟩
  rw [hd _ (growingCube_bounded n)]
  exact hN n hn

/-- An almost-sure limit of the actual process, on the earned measurable certificate. -/
theorem samplingLaw_ae_cube_density_limit (ρ : ℝ≥0) :
    ∀ᵐ ω ∂samplingLaw ρ,
      Tendsto (fun n => (sampleMeasure ω).real (growingCube n) /
        volume.real (growingCube n)) atTop (𝓝 (ρ : ℝ)) ∧
      Tendsto (fun n => (distinctCount (growingCube n) ω : ℝ) /
        volume.real (growingCube n)) atTop (𝓝 (ρ : ℝ)) := by
  filter_upwards [samplingLaw_ae_cube_all_tail ρ] with ω hω
  constructor
  · apply Metric.tendsto_atTop.2
    intro ε hε
    obtain ⟨N, hN⟩ := hω ε hε
    exact ⟨N, fun n hn => by simpa only [Real.dist_eq] using (hN n hn).1⟩
  · apply Metric.tendsto_atTop.2
    intro ε hε
    obtain ⟨N, hN⟩ := hω ε hε
    exact ⟨N, fun n hn => by simpa only [Real.dist_eq] using (hN n hn).2⟩

/-- Positive density permits relative normalization; the actual and distinct ratios tend to one. -/
theorem samplingLaw_ae_cube_relative_limit (ρ : ℝ≥0) (hρ : 0 < ρ) :
    ∀ᵐ ω ∂samplingLaw ρ,
      Tendsto (fun n => (sampleMeasure ω).real (growingCube n) /
        ((ρ : ℝ) * volume.real (growingCube n))) atTop (𝓝 1) ∧
      Tendsto (fun n => (distinctCount (growingCube n) ω : ℝ) /
        ((ρ : ℝ) * volume.real (growingCube n))) atTop (𝓝 1) := by
  have hp : (ρ : ℝ) ≠ 0 := ne_of_gt hρ
  filter_upwards [samplingLaw_ae_cube_density_limit ρ] with ω hω
  constructor
  · simpa only [div_self hp, div_div, mul_comm (volume.real _)] using hω.1.div_const (ρ : ℝ)
  · simpa only [div_self hp, div_div, mul_comm (volume.real _)] using hω.2.div_const (ρ : ℝ)

/-- Relative errors themselves converge to zero on the same almost-sure event. -/
theorem samplingLaw_ae_cube_relative_error_limit (ρ : ℝ≥0) (hρ : 0 < ρ) :
    ∀ᵐ ω ∂samplingLaw ρ,
      Tendsto (fun n => relativeError ρ (growingCube n) ω) atTop (𝓝 0) ∧
      Tendsto (fun n => (distinctCount (growingCube n) ω : ℝ) /
        ((ρ : ℝ) * volume.real (growingCube n)) - 1) atTop (𝓝 0) := by
  filter_upwards [samplingLaw_ae_cube_relative_limit ρ hρ] with ω hω
  exact ⟨by simpa only [relativeError, sub_self] using hω.1.sub_const 1,
    by simpa only [sub_self] using hω.2.sub_const 1⟩

/-- A positive finite-window fluctuation survives intersection with the full strong-law event. -/
theorem positive_fluctuation_with_certificate :
    0 < (samplingLaw 1).real {ω | CubeDensityCertificate 1 ω ∧
      1 ≤ |relativeError 1 (growingCube 0) ω|} ∧
    (samplingLaw 1).real {ω | CubeDensityCertificate 1 ω ∧
      1 ≤ |relativeError 1 (growingCube 0) ω|} ≤ 1 / 16 := by
  have he : {ω | CubeDensityCertificate 1 ω ∧ 1 ≤ |relativeError 1 (growingCube 0) ω|}
      =ᵐ[samplingLaw 1] {ω | 1 ≤ |relativeError 1 (growingCube 0) ω|} := by
    filter_upwards [samplingLaw_ae_cubeDensityCertificate 1] with ω hω
    exact propext (and_iff_right hω)
  rw [measureReal_congr he]
  exact positive_cube_fluctuation

/-- Zero density has the actual empty carrier and zero counts on every cube, with limit zero. -/
theorem zero_density_control :
    ∀ᵐ ω ∂samplingLaw 0, retainedLocations ω = ∅ ∧
      (∀ n, (sampleMeasure ω).real (growingCube n) = 0 ∧
        distinctCount (growingCube n) ω = 0) ∧
      CubeDensityCertificate 0 ω ∧
      Tendsto (fun n => (distinctCount (growingCube n) ω : ℝ) /
        volume.real (growingCube n)) atTop (𝓝 0) := by
  filter_upwards [PoissonMinkowskiSimplicity.samplingLaw_zero_measure,
    zero_density_retainedLocations, samplingLaw_ae_cubeDensityCertificate 0,
    samplingLaw_ae_cube_density_limit 0] with ω hμ hS hc hl
  refine ⟨hS, fun n => ?_, hc, ?_⟩
  · simp [hμ, measureReal_def, distinctCount, hS]
  · simpa only [NNReal.coe_zero] using hl.2

#check samplingLaw_ae_cube_all_tail
#check samplingLaw_ae_cube_density_limit
example : ∀ᵐ ω ∂samplingLaw 1,
    Tendsto (fun n => (distinctCount (growingCube n) ω : ℝ) /
      volume.real (growingCube n)) atTop (𝓝 1) := by
  simpa only [NNReal.coe_one] using (samplingLaw_ae_cube_density_limit 1).mono (fun _ h => h.2)

assert_pure_kernel cubeDensityCertificate_measurable
assert_pure_kernel cube_reciprocal_fourth_summable
assert_pure_kernel cube_error_probabilities_summable
assert_pure_kernel cube_error_measure_sum_ne_top
assert_pure_kernel samplingLaw_ae_cube_error_eventually
assert_pure_kernel samplingLaw_ae_cubeDensityCertificate
assert_pure_kernel CubeDensityCertificate.all_tail
assert_pure_kernel samplingLaw_ae_cube_all_tail
assert_pure_kernel samplingLaw_ae_cube_density_limit
assert_pure_kernel samplingLaw_ae_cube_relative_limit
assert_pure_kernel samplingLaw_ae_cube_relative_error_limit
assert_pure_kernel positive_fluctuation_with_certificate
assert_pure_kernel zero_density_control

#print axioms cubeDensityCertificate_measurable
#print axioms cube_error_probabilities_summable
#print axioms samplingLaw_ae_cubeDensityCertificate
#print axioms samplingLaw_ae_cube_all_tail
#print axioms samplingLaw_ae_cube_density_limit
#print axioms samplingLaw_ae_cube_relative_error_limit
#print axioms positive_fluctuation_with_certificate
#print axioms zero_density_control

end PhysProof.PoissonMinkowskiDensityStrongLaw
