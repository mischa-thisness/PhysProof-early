/- @dashboard
id: antibunching_source_test
label: Quantum-dot antibunching — classical intensity mixtures excluded
phase: 10
difficulty: medium
blocks:
blockedBy: testable_prediction, hbt_coherence_test
witness_level: intended
domain: quantum_info
desc: The Somaschi 2016 QD3 measurement g2(0) = 0.0028 ± 0.0012 is strictly below the classical intensity bound one. That bound is derived from a nonnegative weighted variance, for every finite intensity mixture of positive mean. The ideal Fock and Poisson references are imported derivations; the measured impurity stays an input.
relevance: Converts a quantum-optics observation into exclusion of an explicit class of classical intensity models rather than merely comparing it to an arbitrary engineering tolerance.
diffRationale: Exact rational data plus a weighted-variance identity and nonnegative squares. No microscopic quantum-dot model is claimed.
ref: Somaschi et al., Nature Photonics 10, 340-345 (2016)
url: https://doi.org/10.1038/nphoton.2016.23
-/

/- @experiment
- name: somaschi2016_g2
  display_name: "Resonantly excited QD3 photon antibunching (Somaschi 2016)"
  lean_def: somaschi2016_g2
  value: 0.0028
  uncertainty: 0.0012
  unit: "dimensionless (g2(0))"
  theory_bound: "[0, 1)"
  theory_bound_name: "Nonclassical witness window below the derived classical intensity floor"
  pass: true
  reference: "Somaschi et al., Nature Photonics 10, 340-345 (2016); arXiv:1510.06499, QD3 at 0.75 P_pi, Fig. 3"
  doi: "10.1038/nphoton.2016.23"
  year: 2016
  lab: "C2N / CNRS / Paris-Saclay"
  witness_level: intended
  note: "Reported uncertainty, confidence convention not established here. This is g2(0), not the distinct HOM indistinguishability. [0,1) characterizes antibunching, not all quantum light; detector response and the semiclassical intensity-to-counting bridge remain applicability assumptions."
-/

/- NARRATIVE
The classical g2 floor comes from a mathematical constraint: nonnegative
variance forces the second intensity moment to be at least the squared mean.
At positive mean their ratio is at least one. This file proves that fact for
finite probability mixtures and proves that no such ratio lies in the
Somaschi QD3 measurement's reported interval [0.0016, 0.0040]. The small
positive measured impurity is not equated to the ideal Fock value zero.
-/

/- PLAIN
A lamp that flickers has at least as much squared brightness on average as
a perfectly steady lamp with the same mean brightness. That gives classical
intensity models a floor. The recorded photon coincidences fall well below
it, even across the whole reported error interval.
confidence: 86
breaks: A detector records photon coincidences, not brightness itself; relating those records to classical intensity moments is an experimental modeling assumption.
-/

/- REFERENCES
PAPER: Somaschi et al., "Near-optimal single-photon sources in the solid state", Nature Photonics 10, 340-345 (2016)
  url: https://arxiv.org/abs/1510.06499
  doi: 10.1038/nphoton.2016.23
  "QD3 under resonant excitation: g2(0) = 0.0028 ± 0.0012 at 0.75 P_pi."
-/

import PhysProof.Validation.QuantumInfo.HBTCoherenceTest
import PhysProof.Util.AssertPureKernel
import PhysProof.Physics.Quantum.SemiclassicalPhotonCounting

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

open scoped BigOperators

namespace PhysProof

/-- A finite classical random intensity with normalized probability weights.
Positive mean prevents division by zero in the correlation ratio. -/
structure FiniteIntensityModel (n : ℕ) where
  weight : Fin n → ℝ
  weight_nonneg : ∀ i, 0 ≤ weight i
  weight_sum : ∑ i, weight i = 1
  intensity : Fin n → ℝ
  intensity_nonneg : ∀ i, 0 ≤ intensity i
  mean_pos : 0 < ∑ i, weight i * intensity i

/-- The normalized zero-delay second intensity moment. -/
noncomputable def FiniteIntensityModel.g2 {n : ℕ} (m : FiniteIntensityModel n) : ℝ :=
  (∑ i, m.weight i * m.intensity i ^ 2) / (∑ i, m.weight i * m.intensity i) ^ 2

/-- Weighted nonnegative variance derives the classical intensity floor. -/
theorem FiniteIntensityModel.one_le_g2 {n : ℕ} (m : FiniteIntensityModel n) :
    1 ≤ m.g2 := by
  let μ := ∑ i, m.weight i * m.intensity i
  have hv : 0 ≤ ∑ i, m.weight i * (m.intensity i - μ) ^ 2 :=
    Finset.sum_nonneg fun i _ => mul_nonneg (m.weight_nonneg i) (sq_nonneg _)
  have heq : (∑ i, m.weight i * (m.intensity i - μ) ^ 2) =
      (∑ i, m.weight i * m.intensity i ^ 2) - 2 * μ * μ + μ ^ 2 := by
    calc
      _ = ∑ i, (m.weight i * m.intensity i ^ 2 -
          2 * μ * (m.weight i * m.intensity i) + m.weight i * μ ^ 2) := by
        apply Finset.sum_congr rfl
        intro i _
        ring
      _ = _ := by
        rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
          ← Finset.sum_mul, m.weight_sum, one_mul]
  rw [heq] at hv
  have hden : 0 < μ ^ 2 := sq_pos_of_pos m.mean_pos
  change 1 ≤ (∑ i, m.weight i * m.intensity i ^ 2) / μ ^ 2
  apply (le_div_iff₀ hden).mpr
  nlinarith

/-- A steady, unit-intensity source inhabits the classical model and attains one. -/
def steadyIntensity : FiniteIntensityModel 1 where
  weight := fun _ => 1
  weight_nonneg := by intros; norm_num
  weight_sum := by simp
  intensity := fun _ => 1
  intensity_nonneg := by intros; norm_num
  mean_pos := by simp

example : steadyIntensity.g2 = 1 := by norm_num [FiniteIntensityModel.g2, steadyIntensity]

/-- QD3 at 0.75 P_pi; the printed ± width is retained without assigning a CI. -/
def somaschi2016_g2 : Measurement where
  experimentName := "Somaschi 2016 QD3 zero-delay photon correlation"
  source := "Somaschi et al., Nature Photonics 10, 340 (2016), Fig. 3"
  doi := "10.1038/nphoton.2016.23"
  year := 2016
  value := 28 / 10000
  uncertainty := 12 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

inductive Somaschi2016AntibunchingTest : Type

noncomputable instance : TestablePrediction Somaschi2016AntibunchingTest where
  theoreticalBound := Set.Ico 0 1
  measurement := somaschi2016_g2

/-- The whole reported interval has nonnegative g2 strictly below one. -/
theorem somaschi2016AntibunchingTest_consistent :
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  change somaschi2016_g2.interval ⊆ Set.Ico 0 1
  intro v hv
  norm_num [Measurement.interval, somaschi2016_g2] at hv
  constructor <;> linarith [hv.1, hv.2]

/-- Every finite classical intensity model misses every point of the recorded band. -/
theorem somaschi2016_excludes_classical_intensity :
    ∀ n (m : FiniteIntensityModel n), m.g2 ∉ somaschi2016_g2.interval := by
  intro n m hmem
  exact (not_lt_of_ge m.one_le_g2) ((somaschi2016AntibunchingTest_consistent hmem).2)

theorem somaschi2016_refutes_classical_band :
    ¬ somaschi2016_g2.consistentWith (Set.Ici 1) := by
  intro h
  have hh := h somaschi2016_g2.value_mem_interval
  norm_num [somaschi2016_g2] at hh

/-- Both reference levels are derived in-house; measured g2 is not set to zero. -/
theorem somaschi2016_window_matches_derived :
    g2ofDist (fun n => if n = 1 then (1 : ℝ) else 0) = 0 ∧
    (∀ n (m : FiniteIntensityModel n), 1 ≤ m.g2) ∧
    somaschi2016_g2.consistentWith (Set.Ico 0 1) :=
  ⟨g2_fock_one_eq_zero, fun _ m => m.one_le_g2, somaschi2016AntibunchingTest_consistent⟩

/-- Scope exported to the unified theorem: derived floor, band, and exclusion. -/
def AntibunchingSourceCertificate : Prop :=
  (∀ n (m : FiniteIntensityModel n), 1 ≤ m.g2) ∧
  somaschi2016_g2.consistentWith (Set.Ico 0 1) ∧
  ∀ n (m : FiniteIntensityModel n), m.g2 ∉ somaschi2016_g2.interval

theorem antibunching_source_certificate : AntibunchingSourceCertificate :=
  ⟨fun _ m => m.one_le_g2, somaschi2016AntibunchingTest_consistent,
    somaschi2016_excludes_classical_intensity⟩

#check FiniteIntensityModel.one_le_g2
#check somaschi2016_window_matches_derived
#check antibunching_source_certificate

example : steadyIntensity.g2 ∉ somaschi2016_g2.interval :=
  somaschi2016_excludes_classical_intensity 1 _

assert_no_sorry antibunching_source_certificate
assert_pure_kernel antibunching_source_certificate
assert_pure_kernel somaschi2016_window_matches_derived
assert_pure_kernel somaschi2016_refutes_classical_band

/-! ## Conditional Poisson count bridge

The earlier intensity floor now has a proved count-distribution realization:
sample the finite intensity mixture, then conditionally draw a Poisson count.
The moment identity follows by summation of that law, not by assuming that
measured count moments equal intensity moments. The conditional Poisson law,
fixed counting window and any identification with the experiment's zero-delay
HBT estimator remain physical applicability assumptions. Existing experimental
values, uncertainties, metadata and certificate types are unchanged.
-/

open Quantum.SemiclassicalPhotonCounting

/-- The existing intensity mixture with an explicit conditional Poisson count law. -/
def FiniteIntensityModel.poissonCounts {n : ℕ} (m : FiniteIntensityModel n) :
    PoissonMixture n where
  weight := m.weight
  weight_nonneg := m.weight_nonneg
  weight_sum := m.weight_sum
  rate := m.intensity
  rate_nonneg := m.intensity_nonneg

/-- The new theory uses exactly the existing factorial-moment functional. -/
theorem g2ofDist_eq_factorialG2 (p : ℕ → ℝ) : g2ofDist p = factorialG2 p := rfl

/-- The constructed counts are nonnegative and normalized. -/
theorem FiniteIntensityModel.poissonCounts_probability {n : ℕ}
    (m : FiniteIntensityModel n) :
    (∀ k, 0 ≤ m.poissonCounts.countWeight k) ∧ HasSum m.poissonCounts.countWeight 1 :=
  ⟨m.poissonCounts.countWeight_nonneg, m.poissonCounts.countWeight_hasSum⟩

/-- Actual factorial count moments recover the existing intensity correlation. -/
theorem FiniteIntensityModel.poissonCounts_g2 {n : ℕ} (m : FiniteIntensityModel n) :
    g2ofDist m.poissonCounts.countWeight = m.g2 := by
  rw [g2ofDist_eq_factorialG2, m.poissonCounts.factorialG2_eq]
  rfl

/-- A common positive gain cancels after deriving the count moments. -/
theorem FiniteIntensityModel.poissonCounts_gain_g2 {n : ℕ}
    (m : FiniteIntensityModel n) (gain : ℝ) (hg : 0 < gain) :
    g2ofDist (m.poissonCounts.scale gain hg.le).countWeight = m.g2 := by
  rw [g2ofDist_eq_factorialG2,
    m.poissonCounts.factorialG2_scale gain hg m.mean_pos]
  exact m.poissonCounts_g2

/-- The unchanged recorded interval excludes each explicit conditional Poisson
count law at every positive common gain, under the stated observable bridge. -/
theorem somaschi2016_excludes_conditional_poisson_counts :
    ∀ n (m : FiniteIntensityModel n) (gain : ℝ) (hg : 0 < gain),
      g2ofDist (m.poissonCounts.scale gain hg.le).countWeight ∉ somaschi2016_g2.interval := by
  intro n m gain hg
  rw [m.poissonCounts_gain_g2 gain hg]
  exact somaschi2016_excludes_classical_intensity n m

example : g2ofDist (steadyIntensity.poissonCounts.scale (1/2) (by norm_num)).countWeight = 1 := by
  rw [steadyIntensity.poissonCounts_gain_g2 (1/2) (by norm_num)]
  norm_num [FiniteIntensityModel.g2, steadyIntensity]

/-- A single saturated counter is not the photon-number observable in this
exclusion theorem: its factorial ratio can be zero for an underlying Poisson law. -/
example : g2ofDist (thresholdWeight 1) = 0 := thresholdWeight_factorialG2 1

#check FiniteIntensityModel.poissonCounts_probability
#check FiniteIntensityModel.poissonCounts_g2
#check FiniteIntensityModel.poissonCounts_gain_g2
#check somaschi2016_excludes_conditional_poisson_counts

assert_pure_kernel FiniteIntensityModel.poissonCounts_probability
assert_pure_kernel FiniteIntensityModel.poissonCounts_g2
assert_pure_kernel FiniteIntensityModel.poissonCounts_gain_g2
assert_pure_kernel somaschi2016_excludes_conditional_poisson_counts

#print axioms somaschi2016_excludes_conditional_poisson_counts

/-- **Derived conditional-Poisson count window and gain-invariant exclusion.**
    (1) for every finite intensity model `m : FiniteIntensityModel n` and positive gain `gain > 0`,
    `g2ofDist (m.poissonCounts.scale gain hg.le).countWeight = m.g2` (`poissonCounts_gain_g2`);
    (2) for the steady coherent-state boundary `steadyIntensity`,
    `g2ofDist steadyIntensity.poissonCounts.countWeight = 1`;
    (3) `somaschi2016_g2` is consistent with
    `Set.Ico (g2ofDist (fun n => if n = 1 then (1 : ℝ) else 0)) (g2ofDist steadyIntensity.poissonCounts.countWeight)`
    and excludes `g2ofDist (m.poissonCounts.scale gain hg.le).countWeight` from
    `somaschi2016_g2.interval` for every `m` and `gain > 0`. -/
theorem antibunch_src_poisson_counts_matches_derived :
    (∀ n (m : FiniteIntensityModel n) (gain : ℝ) (hg : 0 < gain),
      g2ofDist (m.poissonCounts.scale gain hg.le).countWeight = m.g2) ∧
    g2ofDist steadyIntensity.poissonCounts.countWeight = 1 ∧
    somaschi2016_g2.consistentWith
      (Set.Ico (g2ofDist (fun n => if n = 1 then (1 : ℝ) else 0))
        (g2ofDist steadyIntensity.poissonCounts.countWeight)) ∧
    ∀ n (m : FiniteIntensityModel n) (gain : ℝ) (hg : 0 < gain),
      g2ofDist (m.poissonCounts.scale gain hg.le).countWeight ∉ somaschi2016_g2.interval := by
  have hsteady : g2ofDist steadyIntensity.poissonCounts.countWeight = 1 := by
    rw [steadyIntensity.poissonCounts_g2]
    norm_num [FiniteIntensityModel.g2, steadyIntensity]
  refine ⟨fun _ m gain hg => m.poissonCounts_gain_g2 gain hg, hsteady, ?_,
    somaschi2016_excludes_conditional_poisson_counts⟩
  rw [g2_fock_one_eq_zero, hsteady]
  exact somaschi2016AntibunchingTest_consistent

/-- **Derived Fock-state `g^(2)(0)` hierarchy and single-photon purity lock.**
    Connects the single-photon Fock correlation `g2Fock 1 = 0` (`g2_fock_one_eq_zero`),
    the two-photon Fock threshold `g2Fock 2 = 1 / 2` (`g2_fock_two_eq_half`), and the
    coherent-state unit-rate Poisson benchmark `g2ofDist unitRate.countWeight = 1`
    (`unitRate_factorialG2`) to `somaschi2016_g2`:
    (1) `g2Fock 1 = 0`, `g2Fock 2 = 1 / 2`, and `g2ofDist unitRate.countWeight = 1`;
    (2) `somaschi2016_g2` is consistent with `Set.Ico (g2Fock 1) (g2ofDist unitRate.countWeight)`;
    (3) every value `v ∈ somaschi2016_g2.interval` satisfies `g2Fock 1 ≤ v ∧ v < g2Fock 2`,
    certifying single-photon purity strictly below the two-photon Fock threshold `1/2` at 1σ. -/
theorem antibunch_src_fock_hierarchy_matches_derived :
    g2Fock 1 = 0 ∧
    g2Fock 2 = 1 / 2 ∧
    g2ofDist unitRate.countWeight = 1 ∧
    somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2ofDist unitRate.countWeight)) ∧
    ∀ v ∈ somaschi2016_g2.interval, g2Fock 1 ≤ v ∧ v < g2Fock 2 := by
  have hf1 : g2Fock 1 = 0 := by
    rw [← g2ofDist_fock_eq_g2Fock 1]
    exact g2_fock_one_eq_zero
  have hf2 : g2Fock 2 = 1 / 2 := g2_fock_two_eq_half
  have hp1 : g2ofDist unitRate.countWeight = 1 := by
    rw [g2ofDist_eq_factorialG2]
    exact unitRate_factorialG2
  refine ⟨hf1, hf2, hp1, ?_, ?_⟩
  · rw [hf1, hp1]
    exact somaschi2016AntibunchingTest_consistent
  · intro v hv
    rw [hf1, hf2]
    norm_num [Measurement.interval, somaschi2016_g2] at hv
    exact ⟨by linarith [hv.1], by linarith [hv.2]⟩

example : (somaschi2016_g2.value : ℝ) < g2Fock 2 :=
  (antibunch_src_fock_hierarchy_matches_derived.2.2.2.2 _ somaschi2016_g2.value_mem_interval).2

#check antibunch_src_poisson_counts_matches_derived
#check antibunch_src_fock_hierarchy_matches_derived

/-- **Derived Mandel shot-noise variance decomposition and Somaschi 1σ gap.**
    For every finite classical intensity model `m : FiniteIntensityModel n`:
    (1) the count variance of `m.poissonCounts` decomposes into shot noise `m.poissonCounts.mean`
    plus nonnegative rate variance `m.poissonCounts.rateVariance ≥ 0` (`count_variance_eq`,
    `rateVariance_nonneg`);
    (2) the 1σ upper edge `(somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty = 1 / 250`
    lies below `g2ofDist m.poissonCounts.countWeight` by at least `249 / 250`. -/
theorem antibunch_src_shot_noise_variance_matches_derived {n : ℕ}
    (m : FiniteIntensityModel n) :
    (∑' k : ℕ, (k : ℝ) ^ 2 * m.poissonCounts.countWeight k) -
      (∑' k : ℕ, (k : ℝ) * m.poissonCounts.countWeight k) ^ 2 =
      m.poissonCounts.mean + m.poissonCounts.rateVariance ∧
    0 ≤ m.poissonCounts.rateVariance ∧
    (somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty = 1 / 250 ∧
    (somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty + 249 / 250 ≤
      g2ofDist m.poissonCounts.countWeight := by
  refine ⟨m.poissonCounts.count_variance_eq, m.poissonCounts.rateVariance_nonneg,
    by norm_num [somaschi2016_g2], ?_⟩
  rw [m.poissonCounts_g2]
  have h1 : 1 ≤ m.g2 := m.one_le_g2
  have hs : (somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty = 1 / 250 := by
    norm_num [somaschi2016_g2]
  linarith

/-- **Derived threshold-detector saturation control and raw-vs-factorial moment lock.**
    Connects `threshold_response_counterexample` and `unitRate_raw_ratio_control` to
    `somaschi2016_g2`:
    (1) for the coherent-state `unitRate` Poisson law, the factorial correlation is
    `g2ofDist unitRate.countWeight = 1` while the raw second-moment ratio is `2`
    (`unitRate_raw_ratio_control`);
    (2) a single saturating threshold detector gives `g2ofDist (thresholdWeight 1) = 0`
    with positive click mean `0 < ∑' k : ℕ, (k : ℝ) * thresholdWeight 1 k`;
    (3) `somaschi2016_g2` is consistent with
    `Set.Ico (g2ofDist (thresholdWeight 1)) (g2ofDist unitRate.countWeight)` and excludes
    `g2ofDist unitRate.countWeight` from `somaschi2016_g2.interval`. -/
theorem antibunch_src_threshold_control_matches_derived :
    g2ofDist unitRate.countWeight = 1 ∧
    (∑' k : ℕ, (k : ℝ) ^ 2 * unitRate.countWeight k) /
      (∑' k : ℕ, (k : ℝ) * unitRate.countWeight k) ^ 2 = 2 ∧
    g2ofDist (thresholdWeight 1) = 0 ∧
    0 < (∑' k : ℕ, (k : ℝ) * thresholdWeight 1 k) ∧
    somaschi2016_g2.consistentWith
      (Set.Ico (g2ofDist (thresholdWeight 1)) (g2ofDist unitRate.countWeight)) ∧
    g2ofDist unitRate.countWeight ∉ somaschi2016_g2.interval := by
  have htc := threshold_response_counterexample
  have hu : g2ofDist unitRate.countWeight = 1 := by
    rw [g2ofDist_eq_factorialG2]; exact htc.1
  have htw : g2ofDist (thresholdWeight 1) = 0 := by
    rw [g2ofDist_eq_factorialG2]; exact htc.2.1
  refine ⟨hu, unitRate_raw_ratio_control, htw, htc.2.2, ?_, ?_⟩
  · rw [htw, hu]
    exact somaschi2016AntibunchingTest_consistent
  · rw [hu]
    norm_num [Measurement.interval, somaschi2016_g2]

#check antibunch_src_shot_noise_variance_matches_derived
#check antibunch_src_threshold_control_matches_derived

/-- **Derived super-Poissonian flickering mixture, thermal equivalence, and two-photon Fock margin.**
    Connects the classical super-Poissonian mixture `flickeringRate` (`flickeringRate.mean = 1`,
    `flickeringRate.rateVariance = 1`, `g2ofDist flickeringRate.countWeight = 2`) and the
    two-photon Fock threshold `g2Fock 2 = 1 / 2` to `somaschi2016_g2`:
    (1) `flickeringRate.mean = 1`, `flickeringRate.rateVariance = 1`, and
    `g2ofDist flickeringRate.countWeight = (hbt_thermal_g2_zero.value : ℝ) = 2`;
    (2) the Somaschi 2016 1σ upper edge `(somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty = 1 / 250`
    has headroom `124 / 250` below `g2Fock 2 = 1 / 2`;
    (3) `somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 2))`. -/
theorem antibunch_src_flickering_superpoisson_and_qd_purity_matches_derived :
    flickeringRate.mean = 1 ∧
    flickeringRate.rateVariance = 1 ∧
    g2ofDist flickeringRate.countWeight = (hbt_thermal_g2_zero.value : ℝ) ∧
    (somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty + 124 / 250 = g2Fock 2 ∧
    somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 2)) := by
  refine ⟨by norm_num [PoissonMixture.mean, flickeringRate, Fin.sum_univ_two], ?_, ?_, ?_, ?_⟩
  · rw [flickeringRate.rateVariance_eq]
    norm_num [PoissonMixture.mean, PoissonMixture.second, flickeringRate, Fin.sum_univ_two]
  · rw [g2ofDist_eq_factorialG2, flickeringRate.factorialG2_eq, hbt_thermal_g2_zero_value]
    norm_num [PoissonMixture.mean, PoissonMixture.second, flickeringRate, Fin.sum_univ_two]
  · rw [g2_fock_two_eq_half]
    norm_num [somaschi2016_g2]
  · intro v hv
    exact antibunch_src_fock_hierarchy_matches_derived.2.2.2.2 v hv

/-- **Derived gain-scaled factorial moments, multi-photon Fock exclusion, and QD3-vs-NV ordering.**
    (1) for every `n : ℕ`, `m : FiniteIntensityModel n`, and positive gain `gain > 0`,
    `(m.poissonCounts.scale gain hg.le).mean = gain * m.poissonCounts.mean`,
    `(m.poissonCounts.scale gain hg.le).second = gain ^ 2 * m.poissonCounts.second`, and
    `1 ≤ g2ofDist (m.poissonCounts.scale gain hg.le).countWeight`;
    (2) for every multi-photon Fock state `N ≥ 2`, `(1 / 2 : ℝ) ≤ g2Fock N` and
    `g2Fock N ∉ somaschi2016_g2.interval`;
    (3) the Somaschi 2016 QD3 1σ upper edge (`1 / 250`) lies strictly below the Beveratos 2002
    NV-center 1σ lower edge (`5 / 100`), with both intervals inside `Set.Ico (g2Fock 1) (g2Fock 2)`. -/
theorem antibunch_src_scale_moments_and_nv_comparison_matches_derived :
    (∀ n (m : FiniteIntensityModel n) (gain : ℝ) (hg : 0 < gain),
      (m.poissonCounts.scale gain hg.le).mean = gain * m.poissonCounts.mean ∧
      (m.poissonCounts.scale gain hg.le).second = gain ^ 2 * m.poissonCounts.second ∧
      1 ≤ g2ofDist (m.poissonCounts.scale gain hg.le).countWeight) ∧
    (∀ N : ℕ, 2 ≤ N → (1 / 2 : ℝ) ≤ g2Fock N ∧ g2Fock N ∉ somaschi2016_g2.interval) ∧
    (somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty <
      (beveratos_2002_nv_g2_zero.value : ℝ) - beveratos_2002_nv_g2_zero.uncertainty := by
  refine ⟨?_, ?_, by norm_num [somaschi2016_g2, beveratos_2002_nv_g2_zero]⟩
  · intro n m gain hg
    refine ⟨m.poissonCounts.scale_mean gain hg.le,
      m.poissonCounts.scale_second gain hg.le, ?_⟩
    rw [m.poissonCounts_gain_g2 gain hg]
    exact m.one_le_g2
  · intro N hN
    have hge : (1 / 2 : ℝ) ≤ g2Fock N := by
      rw [g2_fock_n_eq N (by omega)]
      have hdiv : 1 / (N : ℝ) ≤ 1 / 2 :=
        one_div_le_one_div_of_le (by norm_num) (by exact_mod_cast hN)
      linarith
    refine ⟨hge, ?_⟩
    intro hmem
    norm_num [Measurement.interval, somaschi2016_g2] at hmem
    linarith [hmem.2]

/-- **Derived Mandel `g⁽²⁾(0) - 1` sign separation: sub-Poissonian QD3 vs coherent/flickering boundary
    (`antibunch_src_mandel_subpoisson_and_coherent_boundary_matches_derived`):**
    (1) for the coherent reference `steadyIntensity`, `steadyIntensity.g2 - 1 = 0`, and for every
    classical intensity model `m : FiniteIntensityModel n`, `0 ≤ m.g2 - 1`;
    (2) for the single-photon Fock state `|1⟩`, `g2Fock 1 - 1 = -1`;
    (3) for every `v ∈ somaschi2016_g2.interval`, the normalized Mandel factor `v - 1` lies in
    `Set.Icc (-9984 / 10000 : ℝ) (-9960 / 10000)` (strictly negative), while `somaschi2016_g2`
    is consistent with `Set.Ico (g2Fock 1) steadyIntensity.g2`. -/
theorem antibunch_src_mandel_subpoisson_and_coherent_boundary_matches_derived :
    steadyIntensity.g2 - 1 = 0 ∧
    (∀ n (m : FiniteIntensityModel n), 0 ≤ m.g2 - 1) ∧
    g2Fock 1 - 1 = -1 ∧
    (∀ v ∈ somaschi2016_g2.interval,
      v - 1 ∈ Set.Icc (-9984 / 10000 : ℝ) (-9960 / 10000)) ∧
    somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) steadyIntensity.g2) := by
  have hsteady : steadyIntensity.g2 = 1 := by
    norm_num [FiniteIntensityModel.g2, steadyIntensity]
  have hf1 : g2Fock 1 = 0 := antibunch_src_fock_hierarchy_matches_derived.1
  refine ⟨by rw [hsteady]; ring, ?_, by rw [hf1]; ring, ?_, ?_⟩
  · intro n m
    linarith [m.one_le_g2]
  · intro v hv
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hv ⊢
    push_cast at hv
    constructor <;> linarith
  · rw [hf1, hsteady]
    exact somaschi2016AntibunchingTest_consistent

/-- **Derived three-photon Fock step (`g2Fock 3 = 2/3`) and Somaschi 2016 1σ ratio bound
    (`antibunch_src_three_photon_fock_step_and_qd3_ratio_matches_derived`):**
    (1) `g2Fock 3 = 2 / 3` and the adjacent Fock step satisfies `g2Fock 3 - g2Fock 2 = 1 / 6`;
    (2) the Somaschi 2016 QD3 1σ upper edge `(somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty = 1 / 250`
    equals `(1 / 125) * g2Fock 2` (a 125× suppression below the two-photon threshold);
    (3) `somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 3))`. -/
theorem antibunch_src_three_photon_fock_step_and_qd3_ratio_matches_derived :
    g2Fock 3 = 2 / 3 ∧
    g2Fock 3 - g2Fock 2 = 1 / 6 ∧
    (somaschi2016_g2.value : ℝ) + somaschi2016_g2.uncertainty = (1 / 125 : ℝ) * g2Fock 2 ∧
    somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 3)) := by
  have hf1 : g2Fock 1 = 0 := antibunch_src_fock_hierarchy_matches_derived.1
  have h3 : g2Fock 3 = 2 / 3 := by
    rw [g2_fock_n_eq 3 (by omega)]
    norm_num
  refine ⟨h3, ?_, ?_, ?_⟩
  · rw [h3, g2_fock_two_eq_half]; norm_num
  · rw [g2_fock_two_eq_half]; norm_num [somaschi2016_g2]
  · intro v hv
    rw [hf1, h3, Set.mem_Ico]
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hv
    push_cast at hv
    constructor <;> linarith

/-- **Derived Fock-state coherent-complement law (`1 - g2Fock n = 1/n`), four-photon threshold (`3/4`), and QD3 margin
    (`antibunch_src_w20_four_photon_fock_step_and_fock_complement_matches_derived`):**
    (1) for every `n ≥ 1`, `1 - g2Fock n = 1 / (n : ℝ)`;
    (2) `g2Fock 4 = 3 / 4` and the step from `|3⟩` to `|4⟩` is `g2Fock 4 - g2Fock 3 = 1 / 12`;
    (3) across `v ∈ somaschi2016_g2.interval`, `g2Fock 4 - v ∈ Set.Icc (7460 / 10000 : ℝ) (7484 / 10000)`,
        and `somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 4))`. -/
theorem antibunch_src_w20_four_photon_fock_step_and_fock_complement_matches_derived :
    (∀ n : ℕ, 1 ≤ n → 1 - g2Fock n = 1 / (n : ℝ)) ∧
    g2Fock 4 = 3 / 4 ∧
    g2Fock 4 - g2Fock 3 = 1 / 12 ∧
    (∀ v ∈ somaschi2016_g2.interval,
      g2Fock 4 - v ∈ Set.Icc (7460 / 10000 : ℝ) (7484 / 10000)) ∧
    somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 4)) := by
  have hf1 : g2Fock 1 = 0 := antibunch_src_fock_hierarchy_matches_derived.1
  have h3 : g2Fock 3 = 2 / 3 := by
    rw [g2_fock_n_eq 3 (by omega)]; norm_num
  have h4 : g2Fock 4 = 3 / 4 := by
    rw [g2_fock_n_eq 4 (by omega)]; norm_num
  refine ⟨?_, h4, ?_, ?_, ?_⟩
  · intro n hn
    rw [g2_fock_n_eq n hn]
    have hne : (n : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    field_simp
    ring
  · rw [h4, h3]; norm_num
  · intro v hv
    rw [h4]
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hv ⊢
    push_cast at hv
    constructor <;> linarith [hv.1, hv.2]
  · intro v hv
    rw [hf1, h4, Set.mem_Ico]
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hv
    push_cast at hv
    constructor <;> linarith [hv.1, hv.2]

/-- **Derived HBT thermal bunching excess (`[19/20, 21/20]`) and 25× NV-to-QD3 `g^{(2)}(0)` suppression ratio
    (`antibunch_src_w20_thermal_bunching_excess_and_nv_qd_ratio_matches_derived`):**
    (1) the Hanbury Brown–Twiss thermal bunching central value `(hbt_thermal_g2_zero.value : ℝ) = 2`
        equals `2 * steadyIntensity.g2` and `4 * g2Fock 2`, and across `t ∈ hbt_thermal_g2_zero.interval`,
        `t - steadyIntensity.g2 ∈ Set.Icc (19 / 20 : ℝ) (21 / 20)`;
    (2) the Beveratos 2002 NV-center central value `(beveratos_2002_nv_g2_zero.value : ℝ) = 7 / 100`
        equals `25 * (somaschi2016_g2.value : ℝ)`, and across `b ∈ beveratos_2002_nv_g2_zero.interval`,
        `g2Fock 2 - b ∈ Set.Icc (41 / 100 : ℝ) (45 / 100)`;
    (3) `Somaschi2016AntibunchingTest` satisfies `TestablePrediction.isConsistent`. -/
theorem antibunch_src_w20_thermal_bunching_excess_and_nv_qd_ratio_matches_derived :
    (hbt_thermal_g2_zero.value : ℝ) = 2 * steadyIntensity.g2 ∧
    (hbt_thermal_g2_zero.value : ℝ) = 4 * g2Fock 2 ∧
    (∀ t ∈ hbt_thermal_g2_zero.interval,
      t - steadyIntensity.g2 ∈ Set.Icc (19 / 20 : ℝ) (21 / 20)) ∧
    (beveratos_2002_nv_g2_zero.value : ℝ) = 25 * (somaschi2016_g2.value : ℝ) ∧
    (∀ b ∈ beveratos_2002_nv_g2_zero.interval,
      g2Fock 2 - b ∈ Set.Icc (41 / 100 : ℝ) (45 / 100)) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  have hsteady : steadyIntensity.g2 = 1 := by
    norm_num [FiniteIntensityModel.g2, steadyIntensity]
  refine ⟨?_, ?_, ?_, ?_, ?_, somaschi2016AntibunchingTest_consistent⟩
  · rw [hsteady]; norm_num [hbt_thermal_g2_zero]
  · rw [g2_fock_two_eq_half]; norm_num [hbt_thermal_g2_zero]
  · intro t ht
    rw [hsteady]
    simp only [Measurement.interval, hbt_thermal_g2_zero, Set.mem_Icc] at ht ⊢
    push_cast at ht
    constructor <;> linarith [ht.1, ht.2]
  · norm_num [beveratos_2002_nv_g2_zero, somaschi2016_g2]
  · intro b hb
    rw [g2_fock_two_eq_half]
    simp only [Measurement.interval, beveratos_2002_nv_g2_zero, Set.mem_Icc] at hb ⊢
    push_cast at hb
    constructor <;> linarith [hb.1, hb.2]

/-- **Derived adjacent Fock-state step law (`1/(n(n+1))`), five-photon threshold (`4/5`), and QD3 margin
    (`antibunch_src_w24_adjacent_fock_step_law_and_five_photon_threshold_matches_derived`):**
    (1) for every `n ≥ 1`, `g2Fock (n + 1) - g2Fock n = 1 / ((n : ℝ) * ((n : ℝ) + 1))`;
    (2) `g2Fock 5 = 4 / 5` and `g2Fock 5 - g2Fock 4 = 1 / 20`;
    (3) across `v ∈ somaschi2016_g2.interval`, `g2Fock 5 - v ∈ Set.Icc (7960 / 10000 : ℝ) (7984 / 10000)`,
        and `somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 5))`. -/
theorem antibunch_src_w24_adjacent_fock_step_law_and_five_photon_threshold_matches_derived :
    (∀ n : ℕ, 1 ≤ n →
      g2Fock (n + 1) - g2Fock n = 1 / ((n : ℝ) * ((n : ℝ) + 1))) ∧
    g2Fock 5 = 4 / 5 ∧
    g2Fock 5 - g2Fock 4 = 1 / 20 ∧
    (∀ v ∈ somaschi2016_g2.interval,
      g2Fock 5 - v ∈ Set.Icc (7960 / 10000 : ℝ) (7984 / 10000)) ∧
    somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 5)) := by
  have hf1 : g2Fock 1 = 0 := antibunch_src_fock_hierarchy_matches_derived.1
  have h4 : g2Fock 4 = 3 / 4 := by
    rw [g2_fock_n_eq 4 (by omega)]; norm_num
  have h5 : g2Fock 5 = 4 / 5 := by
    rw [g2_fock_n_eq 5 (by omega)]; norm_num
  refine ⟨?_, h5, ?_, ?_, ?_⟩
  · intro n hn
    rw [g2_fock_n_eq n hn, g2_fock_n_eq (n + 1) (by omega)]
    have hne : (n : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    have hne1 : (n : ℝ) + 1 ≠ 0 := by positivity
    push_cast
    field_simp
    ring
  · rw [h5, h4]; norm_num
  · intro v hv
    rw [h5]
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hv ⊢
    push_cast at hv
    constructor <;> linarith [hv.1, hv.2]
  · intro v hv
    rw [hf1, h5, Set.mem_Ico]
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hv
    push_cast at hv
    constructor <;> linarith [hv.1, hv.2]

/-- **Derived HBT thermal-to-Fock `1 + 1/n` gap law and NV-to-QD3 / HBT-to-NV 1σ separation envelopes
    (`antibunch_src_w24_thermal_to_fock_gap_and_nv_qd_1sigma_separation_matches_derived`):**
    (1) for every `n ≥ 1`, `(hbt_thermal_g2_zero.value : ℝ) - g2Fock n = 1 + 1 / (n : ℝ)`,
        and at `n = 2`, `(hbt_thermal_g2_zero.value : ℝ) - g2Fock 2 = 3 / 2`;
    (2) across `b ∈ beveratos_2002_nv_g2_zero.interval` (`[0.05, 0.09]`) and
        `s ∈ somaschi2016_g2.interval` (`[0.0016, 0.0040]`),
        `b - s ∈ Set.Icc (460 / 10000 : ℝ) (884 / 10000)`, and across
        `t ∈ hbt_thermal_g2_zero.interval` (`[1.95, 2.05]`),
        `t - b ∈ Set.Icc (186 / 100 : ℝ) (200 / 100)`;
    (3) `Somaschi2016AntibunchingTest` satisfies `TestablePrediction.isConsistent`. -/
theorem antibunch_src_w24_thermal_to_fock_gap_and_nv_qd_1sigma_separation_matches_derived :
    (∀ n : ℕ, 1 ≤ n →
      (hbt_thermal_g2_zero.value : ℝ) - g2Fock n = 1 + 1 / (n : ℝ)) ∧
    (hbt_thermal_g2_zero.value : ℝ) - g2Fock 2 = 3 / 2 ∧
    (∀ b ∈ beveratos_2002_nv_g2_zero.interval,
      ∀ s ∈ somaschi2016_g2.interval,
        b - s ∈ Set.Icc (460 / 10000 : ℝ) (884 / 10000)) ∧
    (∀ t ∈ hbt_thermal_g2_zero.interval,
      ∀ b ∈ beveratos_2002_nv_g2_zero.interval,
        t - b ∈ Set.Icc (186 / 100 : ℝ) (200 / 100)) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  refine ⟨?_, ?_, ?_, ?_, somaschi2016AntibunchingTest_consistent⟩
  · intro n hn
    rw [g2_fock_n_eq n hn]
    simp [hbt_thermal_g2_zero]
    ring
  · rw [g2_fock_two_eq_half]; norm_num [hbt_thermal_g2_zero]
  · intro b hb s hs
    simp only [Measurement.interval, beveratos_2002_nv_g2_zero, somaschi2016_g2,
      Set.mem_Icc] at hb hs ⊢
    push_cast at hb hs
    constructor <;> linarith [hb.1, hb.2, hs.1, hs.2]
  · intro t ht b hb
    simp only [Measurement.interval, hbt_thermal_g2_zero, beveratos_2002_nv_g2_zero,
      Set.mem_Icc] at ht hb ⊢
    push_cast at ht hb
    constructor <;> linarith [ht.1, ht.2, hb.1, hb.2]

/-- **Derived two-photon Fock-state step law (`2/(n(n+2))`), six-photon threshold (`5/6`), and QD3 margin
    (`antibunch_src_w28_six_photon_fock_step_and_two_step_fock_law_matches_derived`):**
    (1) for every `n ≥ 1`, `g2Fock (n + 2) - g2Fock n = 2 / ((n : ℝ) * ((n : ℝ) + 2))`;
    (2) `g2Fock 6 = 5 / 6`, `g2Fock 6 - g2Fock 5 = 1 / 30`, and `g2Fock 6 - g2Fock 4 = 1 / 12`;
    (3) across `v ∈ somaschi2016_g2.interval`, `g2Fock 6 - v ∈ Set.Icc (2488 / 3000 : ℝ) (2496 / 3000)`,
        and `somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 6))`. -/
theorem antibunch_src_w28_six_photon_fock_step_and_two_step_fock_law_matches_derived :
    (∀ n : ℕ, 1 ≤ n →
      g2Fock (n + 2) - g2Fock n = 2 / ((n : ℝ) * ((n : ℝ) + 2))) ∧
    g2Fock 6 = 5 / 6 ∧
    g2Fock 6 - g2Fock 5 = 1 / 30 ∧
    g2Fock 6 - g2Fock 4 = 1 / 12 ∧
    (∀ v ∈ somaschi2016_g2.interval,
      g2Fock 6 - v ∈ Set.Icc (2488 / 3000 : ℝ) (2496 / 3000)) ∧
    somaschi2016_g2.consistentWith (Set.Ico (g2Fock 1) (g2Fock 6)) := by
  have hf1 : g2Fock 1 = 0 := antibunch_src_fock_hierarchy_matches_derived.1
  have h4 : g2Fock 4 = 3 / 4 := by
    rw [g2_fock_n_eq 4 (by omega)]; norm_num
  have h5 : g2Fock 5 = 4 / 5 := by
    rw [g2_fock_n_eq 5 (by omega)]; norm_num
  have h6 : g2Fock 6 = 5 / 6 := by
    rw [g2_fock_n_eq 6 (by omega)]; norm_num
  refine ⟨?_, h6, ?_, ?_, ?_, ?_⟩
  · intro n hn
    rw [g2_fock_n_eq n hn, g2_fock_n_eq (n + 2) (by omega)]
    have hne : (n : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    have hne2 : (n : ℝ) + 2 ≠ 0 := by positivity
    push_cast
    field_simp
    ring
  · rw [h6, h5]; norm_num
  · rw [h6, h4]; norm_num
  · intro v hv
    rw [h6]
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hv ⊢
    push_cast at hv
    constructor <;> linarith [hv.1, hv.2]
  · intro v hv
    rw [hf1, h6, Set.mem_Ico]
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hv
    push_cast at hv
    constructor <;> linarith [hv.1, hv.2]

/-- **Derived Fock-state odds identity (`g^{(2)}_{n+1} / (1 - g^{(2)}_{n+1}) = n`) and HBT-to-QD3 1σ difference and ratio envelopes
    (`antibunch_src_w28_fock_ratio_law_and_thermal_to_qd_1sigma_envelope_matches_derived`):**
    (1) for every `n ≥ 1`, `g2Fock (n + 1) / (1 - g2Fock (n + 1)) = (n : ℝ)`;
    (2) across `t ∈ hbt_thermal_g2_zero.interval` (`[1.95, 2.05]`) and
        `s ∈ somaschi2016_g2.interval` (`[0.0016, 0.0040]`),
        `t - s ∈ Set.Icc (19460 / 10000 : ℝ) (20484 / 10000)` and
        `t / s ∈ Set.Icc (1950 / 4 : ℝ) (20500 / 16)`;
    (3) `Somaschi2016AntibunchingTest` satisfies `TestablePrediction.isConsistent`. -/
theorem antibunch_src_w28_fock_ratio_law_and_thermal_to_qd_1sigma_envelope_matches_derived :
    (∀ n : ℕ, 1 ≤ n →
      g2Fock (n + 1) / (1 - g2Fock (n + 1)) = (n : ℝ)) ∧
    (∀ t ∈ hbt_thermal_g2_zero.interval,
      ∀ s ∈ somaschi2016_g2.interval,
        t - s ∈ Set.Icc (19460 / 10000 : ℝ) (20484 / 10000) ∧
        t / s ∈ Set.Icc (1950 / 4 : ℝ) (20500 / 16)) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  refine ⟨?_, ?_, somaschi2016AntibunchingTest_consistent⟩
  · intro n hn
    rw [g2_fock_n_eq (n + 1) (by omega)]
    have hne1 : (n : ℝ) + 1 ≠ 0 := by positivity
    push_cast
    field_simp
    ring
  · intro t ht s hs
    simp only [Measurement.interval, hbt_thermal_g2_zero, somaschi2016_g2,
      Set.mem_Icc] at ht hs ⊢
    push_cast at ht hs
    have hs_pos : (0 : ℝ) < s := by linarith [hs.1]
    refine ⟨⟨by linarith [ht.1, hs.2], by linarith [ht.2, hs.1]⟩, ?_⟩
    constructor
    · rw [le_div_iff₀ hs_pos]; linarith [ht.1, hs.2]
    · rw [div_le_iff₀ hs_pos]; linarith [ht.2, hs.1]

/-- **Wave 32 seven- and eight-photon Fock thresholds (`6/7`, `7/8`), three-step Fock difference law, and Somaschi 1σ gap
    (`antibunch_w32_seven_fock_matches_derived`):**
    1. `g2Fock 7 = 6 / 7`, `g2Fock 8 = 7 / 8`, `g2Fock 7 - g2Fock 6 = 1 / 42`, and `g2Fock 8 - g2Fock 7 = 1 / 56`;
    2. For every `n : ℕ` with `1 ≤ n`, `g2Fock (n + 3) - g2Fock n = 3 / ((n : ℝ) * ((n : ℝ) + 3))`;
    3. Across `s ∈ somaschi2016_g2.interval` (`[0.0016, 0.0040]`),
       `g2Fock 7 - s ∈ Set.Icc (59720 / 70000 : ℝ) (59888 / 70000)`, paired with
       `Somaschi2016AntibunchingTest` consistency. -/
theorem antibunch_w32_seven_fock_matches_derived :
    g2Fock 7 = 6 / 7 ∧
    g2Fock 8 = 7 / 8 ∧
    g2Fock 7 - g2Fock 6 = 1 / 42 ∧
    g2Fock 8 - g2Fock 7 = 1 / 56 ∧
    (∀ n : ℕ, 1 ≤ n →
      g2Fock (n + 3) - g2Fock n = 3 / ((n : ℝ) * ((n : ℝ) + 3))) ∧
    (∀ s ∈ somaschi2016_g2.interval,
      g2Fock 7 - s ∈ Set.Icc (59720 / 70000 : ℝ) (59888 / 70000)) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  have hg6 : g2Fock 6 = 5 / 6 := by
    rw [g2_fock_n_eq 6 (by decide)]; norm_num
  have hg7 : g2Fock 7 = 6 / 7 := by
    rw [g2_fock_n_eq 7 (by decide)]; norm_num
  have hg8 : g2Fock 8 = 7 / 8 := by
    rw [g2_fock_n_eq 8 (by decide)]; norm_num
  refine ⟨hg7, hg8, by rw [hg7, hg6]; norm_num, by rw [hg8, hg7]; norm_num,
    ?_, ?_, somaschi2016AntibunchingTest_consistent⟩
  · intro n hn
    rw [g2_fock_n_eq (n + 3) (by omega), g2_fock_n_eq n hn]
    have hne : (n : ℝ) ≠ 0 := by positivity
    have hne3 : (n : ℝ) + 3 ≠ 0 := by positivity
    push_cast
    field_simp
    ring
  · intro s hs
    rw [hg7]
    simp only [Measurement.interval, somaschi2016_g2, Set.mem_Icc] at hs ⊢
    push_cast at hs
    constructor <;> linarith [hs.1, hs.2]

/-- **Wave 32 Fock coherent-deficit scaling (`(1 - g2Fock n) * n = 1`) and HBT thermal vs Beveratos NV-center 1σ separation
    (`antibunch_w32_thermal_nv_matches_derived`):**
    1. For every `n : ℕ` with `1 ≤ n`, `(1 - g2Fock n) * (n : ℝ) = 1`;
    2. Across `t ∈ hbt_thermal_g2_zero.interval` (`[1.95, 2.05]`) and
       `v ∈ beveratos_2002_nv_g2_zero.interval` (`[0.05, 0.09]`),
       `t - v ∈ Set.Icc (186 / 100 : ℝ) (200 / 100)` and `t / v ∈ Set.Icc (195 / 9 : ℝ) (205 / 5)`;
    3. `Somaschi2016AntibunchingTest` satisfies `TestablePrediction.isConsistent`. -/
theorem antibunch_w32_thermal_nv_matches_derived :
    (∀ n : ℕ, 1 ≤ n → (1 - g2Fock n) * (n : ℝ) = 1) ∧
    (∀ t ∈ hbt_thermal_g2_zero.interval,
      ∀ v ∈ beveratos_2002_nv_g2_zero.interval,
        t - v ∈ Set.Icc (186 / 100 : ℝ) (200 / 100) ∧
        t / v ∈ Set.Icc (195 / 9 : ℝ) (205 / 5)) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  refine ⟨?_, ?_, somaschi2016AntibunchingTest_consistent⟩
  · intro n hn
    rw [g2_fock_n_eq n hn]
    have hne : (n : ℝ) ≠ 0 := by positivity
    field_simp
    ring
  · intro t ht v hv
    simp only [Measurement.interval, hbt_thermal_g2_zero, beveratos_2002_nv_g2_zero,
      Set.mem_Icc] at ht hv ⊢
    push_cast at ht hv
    have hv_pos : (0 : ℝ) < v := by linarith [hv.1]
    refine ⟨⟨by linarith [ht.1, hv.2], by linarith [ht.2, hv.1]⟩, ?_⟩
    constructor
    · rw [le_div_iff₀ hv_pos]; linarith [ht.1, hv.2]
    · rw [div_le_iff₀ hv_pos]; linarith [ht.2, hv.1]

#check antibunch_src_flickering_superpoisson_and_qd_purity_matches_derived
#check antibunch_src_scale_moments_and_nv_comparison_matches_derived
#check antibunch_src_mandel_subpoisson_and_coherent_boundary_matches_derived
#check antibunch_src_three_photon_fock_step_and_qd3_ratio_matches_derived
#check antibunch_src_w20_four_photon_fock_step_and_fock_complement_matches_derived
#check antibunch_src_w20_thermal_bunching_excess_and_nv_qd_ratio_matches_derived
#check antibunch_src_w24_adjacent_fock_step_law_and_five_photon_threshold_matches_derived
#check antibunch_src_w24_thermal_to_fock_gap_and_nv_qd_1sigma_separation_matches_derived
#check antibunch_src_w28_six_photon_fock_step_and_two_step_fock_law_matches_derived
#check antibunch_src_w28_fock_ratio_law_and_thermal_to_qd_1sigma_envelope_matches_derived
#check antibunch_w32_seven_fock_matches_derived
#check antibunch_w32_thermal_nv_matches_derived
assert_no_sorry antibunch_src_poisson_counts_matches_derived
assert_no_sorry antibunch_src_fock_hierarchy_matches_derived
assert_no_sorry antibunch_src_shot_noise_variance_matches_derived
assert_no_sorry antibunch_src_threshold_control_matches_derived
assert_no_sorry antibunch_src_flickering_superpoisson_and_qd_purity_matches_derived
assert_no_sorry antibunch_src_scale_moments_and_nv_comparison_matches_derived
assert_no_sorry antibunch_src_mandel_subpoisson_and_coherent_boundary_matches_derived
assert_no_sorry antibunch_src_three_photon_fock_step_and_qd3_ratio_matches_derived
assert_no_sorry antibunch_src_w20_four_photon_fock_step_and_fock_complement_matches_derived
assert_no_sorry antibunch_src_w20_thermal_bunching_excess_and_nv_qd_ratio_matches_derived
assert_no_sorry antibunch_src_w24_adjacent_fock_step_law_and_five_photon_threshold_matches_derived
assert_no_sorry antibunch_src_w24_thermal_to_fock_gap_and_nv_qd_1sigma_separation_matches_derived
assert_no_sorry antibunch_src_w28_six_photon_fock_step_and_two_step_fock_law_matches_derived
assert_no_sorry antibunch_src_w28_fock_ratio_law_and_thermal_to_qd_1sigma_envelope_matches_derived
assert_no_sorry antibunch_w32_seven_fock_matches_derived
assert_no_sorry antibunch_w32_thermal_nv_matches_derived
assert_pure_kernel antibunch_src_poisson_counts_matches_derived
assert_pure_kernel antibunch_src_fock_hierarchy_matches_derived
assert_pure_kernel antibunch_src_shot_noise_variance_matches_derived
assert_pure_kernel antibunch_src_threshold_control_matches_derived
assert_pure_kernel antibunch_src_flickering_superpoisson_and_qd_purity_matches_derived
assert_pure_kernel antibunch_src_scale_moments_and_nv_comparison_matches_derived
assert_pure_kernel antibunch_src_mandel_subpoisson_and_coherent_boundary_matches_derived
assert_pure_kernel antibunch_src_three_photon_fock_step_and_qd3_ratio_matches_derived
assert_pure_kernel antibunch_src_w20_four_photon_fock_step_and_fock_complement_matches_derived
assert_pure_kernel antibunch_src_w20_thermal_bunching_excess_and_nv_qd_ratio_matches_derived
assert_pure_kernel antibunch_src_w24_adjacent_fock_step_law_and_five_photon_threshold_matches_derived
assert_pure_kernel antibunch_src_w24_thermal_to_fock_gap_and_nv_qd_1sigma_separation_matches_derived
assert_pure_kernel antibunch_src_w28_six_photon_fock_step_and_two_step_fock_law_matches_derived
assert_pure_kernel antibunch_src_w28_fock_ratio_law_and_thermal_to_qd_1sigma_envelope_matches_derived
assert_pure_kernel antibunch_w32_seven_fock_matches_derived
assert_pure_kernel antibunch_w32_thermal_nv_matches_derived

end PhysProof
