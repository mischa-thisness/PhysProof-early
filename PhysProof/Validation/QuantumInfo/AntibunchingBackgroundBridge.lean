/- @dashboard
id: antibunching_background_bridge
label: Antibunching with independent Poisson background
domain: quantum_info
phase: 10
difficulty: medium
blocks:
blockedBy: photon_counting_background, antibunching_source_test
desc: The recorded subunit interval excludes classical counts plus independent Poisson background.
relevance: Background robustness follows from actual joint moments with explicit independence.
ref: Beveratos et al., Phys. Rev. A 64, 061802 (2001), background correction paragraph
url: https://arxiv.org/abs/quant-ph/0104028
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Adding independent Poisson background counts cannot make a classical mixture's
factorial correlation fall below one. The already recorded subunit interval
therefore also excludes that extended model. This does not authenticate the
recorded measurement or establish how a laboratory coincidence estimator maps
to the fixed-gate count statistic.
confidence: 90
breaks: Count addition, background independence, Poisson background statistics
and the measurement-to-count correspondence require independent justification.
-/

import PhysProof.Physics.Quantum.PhotonCountingBackground
import PhysProof.Validation.QuantumInfo.AntibunchingSourceTest
import Mathlib.Util.AssertNoSorry

namespace PhysProof

open Quantum.PhotonCountingBackground
set_option autoImplicit false

/-!
The original experiment, uncertainty, metadata, certificate and all old theorem
types are imported unchanged. This file proves only an additional model-class
exclusion. It does not infer a signal fraction from a small observed value or
assert that the published HBT estimator is the count statistic in this model.
-/

/-- A finite classical intensity mixture with independent Poisson background
still has an actual summed-count correlation at least one. -/
theorem classical_counts_with_background_floor {n : ℕ} (m : FiniteIntensityModel n)
    (rate : ℝ) (hr : 0 ≤ rate) :
    1 ≤ observedG2 (ofPoissonMixture m.poissonCounts) (poisson rate hr) :=
  classical_background_floor m.poissonCounts rate m.mean_pos hr

/-- The unchanged recorded interval misses the larger explicit product-count model. -/
theorem somaschi2016_excludes_independent_poisson_background {n : ℕ}
    (m : FiniteIntensityModel n) (rate : ℝ) (hr : 0 ≤ rate) :
    observedG2 (ofPoissonMixture m.poissonCounts) (poisson rate hr) ∉
      somaschi2016_g2.interval := by
  intro h
  exact (not_lt_of_ge (classical_counts_with_background_floor m rate hr))
    ((somaschi2016AntibunchingTest_consistent h).2)

/-- Interpreting any observed subunit value within this model forces a subunit signal. -/
theorem subunit_observation_requires_subunit_signal (s : CountLaw) (rate : ℝ)
    (hs : 0 < s.mean) (hr : 0 ≤ rate)
    (h : observedG2 s (poisson rate hr) ∈ somaschi2016_g2.interval) : s.g2 < 1 :=
  (observed_lt_one_iff s rate hs hr).mp ((somaschi2016AntibunchingTest_consistent h).2)

example : observedG2 (ofPoissonMixture steadyIntensity.poissonCounts)
    (poisson 1 (by norm_num)) ∉ somaschi2016_g2.interval :=
  somaschi2016_excludes_independent_poisson_background _ 1 (by norm_num)

example : observedG2 (point 1) (poisson 1 (by norm_num)) = 3/4 :=
  one_photon_with_background.2.2.2.2

/-- Derived classical Poisson-mixture floor with independent Poisson background
excludes Somaschi 2016's interval. -/
theorem antibunching_poisson_background_floor_matches_derived {n : ℕ}
    (m : FiniteIntensityModel n) (rate : ℝ) (hr : 0 ≤ rate) :
    1 ≤ observedG2 (ofPoissonMixture m.poissonCounts) (poisson rate hr) ∧
      observedG2 (ofPoissonMixture m.poissonCounts) (poisson rate hr) ∉
        somaschi2016_g2.interval :=
  ⟨classical_counts_with_background_floor m rate hr,
    somaschi2016_excludes_independent_poisson_background m rate hr⟩

/-- Derived single-photon point source with unit-rate Poisson background gives `g²(0) = 3/4`. -/
theorem antibunching_one_photon_background_matches_derived :
    observedG2 (point 1) (poisson 1 (by norm_num)) = 3 / 4 :=
  one_photon_with_background.2.2.2.2

/-- Derived signal-fraction lower bound (`249/250 ≤ (signalFraction s rate)^2`) and
undiluted signal ordering (`s.g2 ≤ observedG2 s (poisson rate hr) < 1`) whenever the
background-diluted correlation lies in Somaschi 2016's recorded interval `[0.0016, 0.0040]`. -/
theorem antib_bg_w6_signal_fraction_floor_and_subunit_inversion_matches_derived
    (s : CountLaw) (rate : ℝ) (hs : 0 < s.mean) (hr : 0 ≤ rate)
    (h : observedG2 s (poisson rate hr) ∈ somaschi2016_g2.interval) :
    s.g2 < 1 ∧
    s.g2 ≤ observedG2 s (poisson rate hr) ∧
    observedG2 s (poisson rate hr) ≤ 1 / 250 ∧
    249 / 250 ≤ (signalFraction s rate) ^ 2 := by
  have hsub : s.g2 < 1 := subunit_observation_requires_subunit_signal s rate hs hr h
  have hdil := subunit_dilution_range s rate hs hr (le_of_lt hsub)
  have hhi : observedG2 s (poisson rate hr) ≤ 1 / 250 := by
    norm_num [Measurement.interval, somaschi2016_g2] at h
    linarith [h.2]
  refine ⟨hsub, hdil.2.1, hhi, ?_⟩
  linarith [hdil.1, hhi]

/-- Derived single-photon Fock point law with unit-rate independent Poisson background
(`observedG2 = 3/4`) lies inside the nonclassical `Somaschi2016AntibunchingTest` window
`[0, 1)`, whereas the correlated-background counterexample (`sameCountG2 1 = 3/2`) lies
outside `[0, 1)`. -/
theorem antib_bg_w6_ideal_single_photon_and_correlated_control_matches_derived :
    (point 1).g2 = 0 ∧
    observedG2 (point 1) (poisson 1 (by norm_num)) = 3 / 4 ∧
    observedG2 (point 1) (poisson 1 (by norm_num)) ∈
      TestablePrediction.theoreticalBound (alpha := Somaschi2016AntibunchingTest) ∧
    sameCountG2 1 = 3 / 2 ∧
    sameCountG2 1 ∉
      TestablePrediction.theoreticalBound (alpha := Somaschi2016AntibunchingTest) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  refine ⟨one_photon_with_background.2.2.1,
    antibunching_one_photon_background_matches_derived, ?_,
    correlated_poisson_counterexample.2.2.1, ?_,
    somaschi2016AntibunchingTest_consistent⟩
  · change observedG2 (point 1) (poisson 1 (by norm_num)) ∈ Set.Ico 0 1
    rw [antibunching_one_photon_background_matches_derived, Set.mem_Ico]
    norm_num
  · change sameCountG2 1 ∉ Set.Ico 0 1
    rw [correlated_poisson_counterexample.2.2.1, Set.mem_Ico]
    norm_num

/-- Derived zero-signal Poisson background control (`observedG2 (point 0) (poisson 1) = 1`),
correlated-background vs independent-background gap (`3/2 - 1 = 1/2`), and exclusion of both
from Somaschi 2016's recorded interval. -/
theorem antib_bg_w3_zero_signal_and_correlated_moment_exclusion_matches_derived :
    (point 0).mean = 0 ∧
    signalFraction (point 0) 1 = 0 ∧
    observedG2 (point 0) (poisson 1 (by norm_num)) = 1 ∧
    observedG2 (point 0) (poisson 1 (by norm_num)) ∉ somaschi2016_g2.interval ∧
    sameCountG2 1 - observedG2 (poisson 1 (by norm_num)) (poisson 1 (by norm_num)) = 1 / 2 ∧
    sameCountG2 1 ∉ somaschi2016_g2.interval := by
  refine ⟨zero_signal_control.1, zero_signal_control.2.1, zero_signal_control.2.2,
    ?_, ?_, ?_⟩
  · rw [zero_signal_control.2.2]
    norm_num [Measurement.interval, somaschi2016_g2]
  · rw [correlated_poisson_counterexample.2.2.1, correlated_poisson_counterexample.2.2.2]
    norm_num
  · rw [correlated_poisson_counterexample.2.2.1]
    norm_num [Measurement.interval, somaschi2016_g2]

/-- Derived exact background-dilution and inversion identities for any positive-mean signal
count law `s`, together with the `249 / 250` separation margin between every finite classical
intensity mixture with independent Poisson background and Somaschi 2016's recorded interval. -/
theorem antib_bg_w3_background_inversion_and_somaschi_margin_matches_derived
    {n : ℕ} (m : FiniteIntensityModel n) (s : CountLaw) (rate : ℝ)
    (hs : 0 < s.mean) (hr : 0 ≤ rate) :
    observedG2 s (poisson rate hr) =
      1 + (signalFraction s rate) ^ 2 * (s.g2 - 1) ∧
    s.g2 =
      1 + (observedG2 s (poisson rate hr) - 1) / (signalFraction s rate) ^ 2 ∧
    (∀ v ∈ somaschi2016_g2.interval,
      v + 249 / 250 ≤
        observedG2 (ofPoissonMixture m.poissonCounts) (poisson rate hr)) := by
  refine ⟨poisson_background_dilution s rate hs hr,
    poisson_background_inversion s rate hs hr, ?_⟩
  intro v hv
  have hfloor := classical_counts_with_background_floor m rate hr
  norm_num [Measurement.interval, somaschi2016_g2] at hv
  linarith [hv.2, hfloor]

/-- Derived two-photon Fock point law `point 2` moments (`mean = 2`, `second = 2`, `g²(0) = 1/2`)
and balanced Poisson background dilution (`signalFraction (point 2) 2 = 1/2`,
`observedG2 (point 2) (poisson 2) = 7/8`), lying inside the nonclassical `[0, 1)` bound of
`Somaschi2016AntibunchingTest` while excluded from Somaschi 2016's recorded single-photon
interval `[0.0016, 0.0040]`. -/
theorem antib_bg_s992_two_photon_fock_background_dilution_matches_derived :
    (point 2).mean = 2 ∧
    (point 2).second = 2 ∧
    (point 2).g2 = 1 / 2 ∧
    signalFraction (point 2) 2 = 1 / 2 ∧
    observedG2 (point 2) (poisson 2 (by norm_num)) = 7 / 8 ∧
    observedG2 (point 2) (poisson 2 (by norm_num)) ∈
      TestablePrediction.theoreticalBound (alpha := Somaschi2016AntibunchingTest) ∧
    observedG2 (point 2) (poisson 2 (by norm_num)) ∉ somaschi2016_g2.interval := by
  have hm : (point 2).mean = 2 := by
    simp [point, CountLaw.mean]
  have hs : (point 2).second = 2 := by
    norm_num [point, CountLaw.second, factorialCount]
  have hg : (point 2).g2 = 1 / 2 := by
    norm_num [CountLaw.g2, hm, hs]
  have hsf : signalFraction (point 2) 2 = 1 / 2 := by
    norm_num [signalFraction, hm]
  have hob : observedG2 (point 2) (poisson 2 (by norm_num)) = 7 / 8 := by
    rw [poisson_background_dilution (point 2) 2 (by linarith) (by norm_num), hsf, hg]
    norm_num
  refine ⟨hm, hs, hg, hsf, hob, ?_, ?_⟩
  · change observedG2 (point 2) (poisson 2 (by norm_num)) ∈ Set.Ico 0 1
    rw [hob, Set.mem_Ico]
    norm_num
  · rw [hob]
    norm_num [Measurement.interval, somaschi2016_g2]

/-- Derived closed-form single-photon background dilution law
`observedG2 (point 1) (poisson rate hr) = 1 - 1 / (1 + rate)^2` for every background rate
`rate ≥ 0`, evaluated at `rate = 1/9` (`signalFraction = 9/10`, `observedG2 = 19/100`),
alongside `Somaschi2016AntibunchingTest` consistency. -/
theorem antib_bg_s992_one_photon_arbitrary_background_rate_matches_derived :
    (∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 1) rate = 1 / (1 + rate) ∧
      observedG2 (point 1) (poisson rate hr) = 1 - 1 / (1 + rate) ^ 2) ∧
    signalFraction (point 1) (1 / 9) = 9 / 10 ∧
    observedG2 (point 1) (poisson (1 / 9) (by norm_num)) = 19 / 100 ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  have hgen : ∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 1) rate = 1 / (1 + rate) ∧
      observedG2 (point 1) (poisson rate hr) = 1 - 1 / (1 + rate) ^ 2 := by
    intro rate hr
    have hsf : signalFraction (point 1) rate = 1 / (1 + rate) := by
      unfold signalFraction
      rw [one_photon_with_background.1]
    refine ⟨hsf, ?_⟩
    rw [poisson_background_dilution (point 1) rate
          (by linarith [one_photon_with_background.1]) hr,
        hsf, one_photon_with_background.2.2.1, div_pow, one_pow]
    ring
  refine ⟨hgen, ?_, ?_, somaschi2016AntibunchingTest_consistent⟩
  · rw [(hgen (1 / 9) (by norm_num)).1]
    norm_num
  · rw [(hgen (1 / 9) (by norm_num)).2]
    norm_num

/-- Wave 19 derived three-photon Fock state (`point 3`, `mean = 3`, `second = 6`, `g2 = 2/3`)
under unit-rate independent Poisson background (`signalFraction = 3/4`, `observedG2 = 13/16`),
remaining sub-Poissonian inside `Somaschi2016AntibunchingTest` while excluded from
`somaschi2016_g2.interval` (`[4/2500, 1/250]`). -/
theorem antib_bg_w19_three_photon_fock_background_dilution_matches_derived :
    (point 3).mean = 3 ∧
    (point 3).second = 6 ∧
    (point 3).g2 = 2 / 3 ∧
    signalFraction (point 3) 1 = 3 / 4 ∧
    observedG2 (point 3) (poisson 1 (by norm_num)) = 13 / 16 ∧
    observedG2 (point 3) (poisson 1 (by norm_num)) ∈
      TestablePrediction.theoreticalBound (alpha := Somaschi2016AntibunchingTest) ∧
    observedG2 (point 3) (poisson 1 (by norm_num)) ∉ somaschi2016_g2.interval ∧
    somaschi2016_g2.consistentWith (Set.Icc (4 / 2500 : ℝ) (1 / 250)) := by
  have hm : (point 3).mean = 3 := by
    simp [point, CountLaw.mean]
  have hs : (point 3).second = 6 := by
    norm_num [point, CountLaw.second, factorialCount]
  have hg : (point 3).g2 = 2 / 3 := by
    norm_num [CountLaw.g2, hm, hs]
  have hsf : signalFraction (point 3) 1 = 3 / 4 := by
    norm_num [signalFraction, hm]
  have hob : observedG2 (point 3) (poisson 1 (by norm_num)) = 13 / 16 := by
    rw [poisson_background_dilution (point 3) 1 (by linarith) (by norm_num), hsf, hg]
    norm_num
  refine ⟨hm, hs, hg, hsf, hob, ?_, ?_, ?_⟩
  · change observedG2 (point 3) (poisson 1 (by norm_num)) ∈ Set.Ico 0 1
    rw [hob, Set.mem_Ico]
    norm_num
  · rw [hob]
    norm_num [Measurement.interval, somaschi2016_g2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [somaschi2016_g2]

/-- Wave 19 derived closed-form two-photon Fock background dilution law
`observedG2 (point 2) (poisson rate hr) = 1 - 2 / (2 + rate)^2` for every background rate
`rate ≥ 0`, evaluated at `rate = 1` (`signalFraction = 2/3`, `observedG2 = 7/9`), together with
the unit-rate correlated-versus-independent gap
`sameCountG2 1 - observedG2 (poisson 1) (poisson 1) = 1/2` and `Somaschi2016AntibunchingTest`
consistency. -/
theorem antib_bg_w19_correlated_rate_invariance_and_mixed_moment_matches_derived :
    (∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 2) rate = 2 / (2 + rate) ∧
      observedG2 (point 2) (poisson rate hr) = 1 - 2 / (2 + rate) ^ 2) ∧
    signalFraction (point 2) 1 = 2 / 3 ∧
    observedG2 (point 2) (poisson 1 (by norm_num)) = 7 / 9 ∧
    sameCountG2 1 - observedG2 (poisson 1 (by norm_num)) (poisson 1 (by norm_num)) = 1 / 2 ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  have hm2 : (point 2).mean = 2 :=
    antib_bg_s992_two_photon_fock_background_dilution_matches_derived.1
  have hg2 : (point 2).g2 = 1 / 2 :=
    antib_bg_s992_two_photon_fock_background_dilution_matches_derived.2.2.1
  have hgen : ∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 2) rate = 2 / (2 + rate) ∧
      observedG2 (point 2) (poisson rate hr) = 1 - 2 / (2 + rate) ^ 2 := by
    intro rate hr
    have hsf : signalFraction (point 2) rate = 2 / (2 + rate) := by
      unfold signalFraction
      rw [hm2]
    refine ⟨hsf, ?_⟩
    rw [poisson_background_dilution (point 2) rate (by linarith [hm2]) hr,
        hsf, hg2, div_pow]
    ring
  refine ⟨hgen, ?_, ?_,
    antib_bg_w3_zero_signal_and_correlated_moment_exclusion_matches_derived.2.2.2.2.1,
    somaschi2016AntibunchingTest_consistent⟩
  · rw [(hgen 1 (by norm_num)).1]
    norm_num
  · rw [(hgen 1 (by norm_num)).2]
    norm_num

/-- Wave 23 derived four-photon Fock state (`point 4`, `mean = 4`, `second = 12`, `g2 = 3/4`)
under unit-rate independent Poisson background (`signalFraction = 4/5`, `observedG2 = 21/25`),
remaining sub-Poissonian inside `Somaschi2016AntibunchingTest` while excluded from
`somaschi2016_g2.interval` (`[4/2500, 1/250]`). -/
theorem antib_bg_w23_four_photon_fock_background_dilution_matches_derived :
    (point 4).mean = 4 ∧
    (point 4).second = 12 ∧
    (point 4).g2 = 3 / 4 ∧
    signalFraction (point 4) 1 = 4 / 5 ∧
    observedG2 (point 4) (poisson 1 (by norm_num)) = 21 / 25 ∧
    observedG2 (point 4) (poisson 1 (by norm_num)) ∈
      TestablePrediction.theoreticalBound (alpha := Somaschi2016AntibunchingTest) ∧
    observedG2 (point 4) (poisson 1 (by norm_num)) ∉ somaschi2016_g2.interval ∧
    somaschi2016_g2.consistentWith (Set.Icc (4 / 2500 : ℝ) (1 / 250)) := by
  have hm : (point 4).mean = 4 := by
    simp [point, CountLaw.mean]
  have hs : (point 4).second = 12 := by
    norm_num [point, CountLaw.second, factorialCount]
  have hg : (point 4).g2 = 3 / 4 := by
    norm_num [CountLaw.g2, hm, hs]
  have hsf : signalFraction (point 4) 1 = 4 / 5 := by
    norm_num [signalFraction, hm]
  have hob : observedG2 (point 4) (poisson 1 (by norm_num)) = 21 / 25 := by
    rw [poisson_background_dilution (point 4) 1 (by linarith) (by norm_num), hsf, hg]
    norm_num
  refine ⟨hm, hs, hg, hsf, hob, ?_, ?_, ?_⟩
  · change observedG2 (point 4) (poisson 1 (by norm_num)) ∈ Set.Ico 0 1
    rw [hob, Set.mem_Ico]
    norm_num
  · rw [hob]
    norm_num [Measurement.interval, somaschi2016_g2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [somaschi2016_g2]

/-- Wave 23 derived closed-form three-photon Fock background dilution law
`observedG2 (point 3) (poisson rate hr) = 1 - 3 / (3 + rate)^2` for every background rate
`rate ≥ 0`, evaluated at equal signal-and-background intensity `rate = 3`
(`signalFraction = 1/2`, `observedG2 = 11/12`), paired with Somaschi 2016 consistency. -/
theorem antib_bg_w23_three_photon_arbitrary_background_rate_matches_derived :
    (∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 3) rate = 3 / (3 + rate) ∧
      observedG2 (point 3) (poisson rate hr) = 1 - 3 / (3 + rate) ^ 2) ∧
    signalFraction (point 3) 3 = 1 / 2 ∧
    observedG2 (point 3) (poisson 3 (by norm_num)) = 11 / 12 ∧
    somaschi2016_g2.consistentWith (Set.Icc (4 / 2500 : ℝ) (1 / 250)) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  have hm3 : (point 3).mean = 3 :=
    antib_bg_w19_three_photon_fock_background_dilution_matches_derived.1
  have hg3 : (point 3).g2 = 2 / 3 :=
    antib_bg_w19_three_photon_fock_background_dilution_matches_derived.2.2.1
  have hgen : ∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 3) rate = 3 / (3 + rate) ∧
      observedG2 (point 3) (poisson rate hr) = 1 - 3 / (3 + rate) ^ 2 := by
    intro rate hr
    have hsf : signalFraction (point 3) rate = 3 / (3 + rate) := by
      unfold signalFraction
      rw [hm3]
    refine ⟨hsf, ?_⟩
    rw [poisson_background_dilution (point 3) rate (by linarith [hm3]) hr,
        hsf, hg3, div_pow]
    ring
  refine ⟨hgen, ?_, ?_,
    antib_bg_w19_three_photon_fock_background_dilution_matches_derived.2.2.2.2.2.2.2,
    somaschi2016AntibunchingTest_consistent⟩
  · rw [(hgen 3 (by norm_num)).1]
    norm_num
  · rw [(hgen 3 (by norm_num)).2]
    norm_num

/-- Wave 27 derived five-photon Fock state (`point 5`, `mean = 5`, `second = 20`, `g2 = 4/5`)
under unit-rate independent Poisson background (`signalFraction = 5/6`, `observedG2 = 31/36`),
remaining sub-Poissonian inside `Somaschi2016AntibunchingTest` while excluded from
`somaschi2016_g2.interval` (`[4/2500, 1/250]`). -/
theorem antib_bg_w27_five_photon_fock_background_dilution_matches_derived :
    (point 5).mean = 5 ∧
    (point 5).second = 20 ∧
    (point 5).g2 = 4 / 5 ∧
    signalFraction (point 5) 1 = 5 / 6 ∧
    observedG2 (point 5) (poisson 1 (by norm_num)) = 31 / 36 ∧
    observedG2 (point 5) (poisson 1 (by norm_num)) ∈
      TestablePrediction.theoreticalBound (alpha := Somaschi2016AntibunchingTest) ∧
    observedG2 (point 5) (poisson 1 (by norm_num)) ∉ somaschi2016_g2.interval ∧
    somaschi2016_g2.consistentWith (Set.Icc (4 / 2500 : ℝ) (1 / 250)) := by
  have hm : (point 5).mean = 5 := by
    simp [point, CountLaw.mean]
  have hs : (point 5).second = 20 := by
    norm_num [point, CountLaw.second, factorialCount]
  have hg : (point 5).g2 = 4 / 5 := by
    norm_num [CountLaw.g2, hm, hs]
  have hsf : signalFraction (point 5) 1 = 5 / 6 := by
    norm_num [signalFraction, hm]
  have hob : observedG2 (point 5) (poisson 1 (by norm_num)) = 31 / 36 := by
    rw [poisson_background_dilution (point 5) 1 (by linarith) (by norm_num), hsf, hg]
    norm_num
  refine ⟨hm, hs, hg, hsf, hob, ?_, ?_, ?_⟩
  · change observedG2 (point 5) (poisson 1 (by norm_num)) ∈ Set.Ico 0 1
    rw [hob, Set.mem_Ico]
    norm_num
  · rw [hob]
    norm_num [Measurement.interval, somaschi2016_g2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [somaschi2016_g2]

/-- Wave 27 derived closed-form four-photon Fock background dilution law
`observedG2 (point 4) (poisson rate hr) = 1 - 4 / (4 + rate)^2` for every background rate
`rate ≥ 0`, evaluated at equal signal-and-background intensity `rate = 4`
(`signalFraction = 1/2`, `observedG2 = 15/16`), paired with Somaschi 2016 consistency. -/
theorem antib_bg_w27_four_photon_arbitrary_background_rate_matches_derived :
    (∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 4) rate = 4 / (4 + rate) ∧
      observedG2 (point 4) (poisson rate hr) = 1 - 4 / (4 + rate) ^ 2) ∧
    signalFraction (point 4) 4 = 1 / 2 ∧
    observedG2 (point 4) (poisson 4 (by norm_num)) = 15 / 16 ∧
    somaschi2016_g2.consistentWith (Set.Icc (4 / 2500 : ℝ) (1 / 250)) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  have hm4 : (point 4).mean = 4 :=
    antib_bg_w23_four_photon_fock_background_dilution_matches_derived.1
  have hg4 : (point 4).g2 = 3 / 4 :=
    antib_bg_w23_four_photon_fock_background_dilution_matches_derived.2.2.1
  have hgen : ∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 4) rate = 4 / (4 + rate) ∧
      observedG2 (point 4) (poisson rate hr) = 1 - 4 / (4 + rate) ^ 2 := by
    intro rate hr
    have hsf : signalFraction (point 4) rate = 4 / (4 + rate) := by
      unfold signalFraction
      rw [hm4]
    refine ⟨hsf, ?_⟩
    rw [poisson_background_dilution (point 4) rate (by linarith [hm4]) hr,
        hsf, hg4, div_pow]
    ring
  refine ⟨hgen, ?_, ?_,
    antib_bg_w23_four_photon_fock_background_dilution_matches_derived.2.2.2.2.2.2.2,
    somaschi2016AntibunchingTest_consistent⟩
  · rw [(hgen 4 (by norm_num)).1]
    norm_num
  · rw [(hgen 4 (by norm_num)).2]
    norm_num

/-- Wave 31 derived six-photon Fock (`point 6`) dilution under unit-rate independent Poisson
background: `mean = 6`, `second = 30`, `g2 = 5/6`, `signalFraction (point 6) 1 = 6/7`, and
`observedG2 = 43/49`, which lies inside the sub-Poissonian window `Set.Ico 0 1` yet is strictly
excluded from the Somaschi 2016 interval `[4/2500, 1/250]`. -/
theorem antib_bg_w31_six_fock_bg_matches_derived :
    (point 6).mean = 6 ∧
    (point 6).second = 30 ∧
    (point 6).g2 = 5 / 6 ∧
    signalFraction (point 6) 1 = 6 / 7 ∧
    observedG2 (point 6) (poisson 1 (by norm_num)) = 43 / 49 ∧
    observedG2 (point 6) (poisson 1 (by norm_num)) ∈
      TestablePrediction.theoreticalBound (alpha := Somaschi2016AntibunchingTest) ∧
    observedG2 (point 6) (poisson 1 (by norm_num)) ∉ somaschi2016_g2.interval ∧
    somaschi2016_g2.consistentWith (Set.Icc (4 / 2500 : ℝ) (1 / 250)) := by
  have hm : (point 6).mean = 6 := by
    simp [point, CountLaw.mean]
  have hs : (point 6).second = 30 := by
    norm_num [point, CountLaw.second, factorialCount]
  have hg : (point 6).g2 = 5 / 6 := by
    norm_num [CountLaw.g2, hm, hs]
  have hsf : signalFraction (point 6) 1 = 6 / 7 := by
    norm_num [signalFraction, hm]
  have hob : observedG2 (point 6) (poisson 1 (by norm_num)) = 43 / 49 := by
    rw [poisson_background_dilution (point 6) 1 (by linarith) (by norm_num), hsf, hg]
    norm_num
  refine ⟨hm, hs, hg, hsf, hob, ?_, ?_, ?_⟩
  · change observedG2 (point 6) (poisson 1 (by norm_num)) ∈ Set.Ico 0 1
    rw [hob, Set.mem_Ico]
    norm_num
  · rw [hob]
    norm_num [Measurement.interval, somaschi2016_g2]
  · rw [Measurement.consistentWith_Icc_iff]
    norm_num [somaschi2016_g2]

/-- Wave 31 derived closed-form five-photon Fock background dilution law
`observedG2 (point 5) (poisson rate hr) = 1 - 5 / (5 + rate)^2` for every background rate
`rate ≥ 0`, evaluated at equal signal-and-background intensity `rate = 5`
(`signalFraction = 1/2`, `observedG2 = 19/20`), paired with Somaschi 2016 consistency. -/
theorem antib_bg_w31_five_rate_law_matches_derived :
    (∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 5) rate = 5 / (5 + rate) ∧
      observedG2 (point 5) (poisson rate hr) = 1 - 5 / (5 + rate) ^ 2) ∧
    signalFraction (point 5) 5 = 1 / 2 ∧
    observedG2 (point 5) (poisson 5 (by norm_num)) = 19 / 20 ∧
    somaschi2016_g2.consistentWith (Set.Icc (4 / 2500 : ℝ) (1 / 250)) ∧
    TestablePrediction.isConsistent (alpha := Somaschi2016AntibunchingTest) := by
  have hm5 : (point 5).mean = 5 :=
    antib_bg_w27_five_photon_fock_background_dilution_matches_derived.1
  have hg5 : (point 5).g2 = 4 / 5 :=
    antib_bg_w27_five_photon_fock_background_dilution_matches_derived.2.2.1
  have hgen : ∀ (rate : ℝ) (hr : 0 ≤ rate),
      signalFraction (point 5) rate = 5 / (5 + rate) ∧
      observedG2 (point 5) (poisson rate hr) = 1 - 5 / (5 + rate) ^ 2 := by
    intro rate hr
    have hsf : signalFraction (point 5) rate = 5 / (5 + rate) := by
      unfold signalFraction
      rw [hm5]
    refine ⟨hsf, ?_⟩
    rw [poisson_background_dilution (point 5) rate (by linarith [hm5]) hr,
        hsf, hg5, div_pow]
    ring
  refine ⟨hgen, ?_, ?_,
    antib_bg_w27_five_photon_fock_background_dilution_matches_derived.2.2.2.2.2.2.2,
    somaschi2016AntibunchingTest_consistent⟩
  · rw [(hgen 5 (by norm_num)).1]
    norm_num
  · rw [(hgen 5 (by norm_num)).2]
    norm_num

#check classical_counts_with_background_floor
#check somaschi2016_excludes_independent_poisson_background
#check subunit_observation_requires_subunit_signal
#check antibunching_poisson_background_floor_matches_derived
#check antibunching_one_photon_background_matches_derived
#check antib_bg_w6_signal_fraction_floor_and_subunit_inversion_matches_derived
#check antib_bg_w6_ideal_single_photon_and_correlated_control_matches_derived
#check antib_bg_w3_zero_signal_and_correlated_moment_exclusion_matches_derived
#check antib_bg_w3_background_inversion_and_somaschi_margin_matches_derived
#check antib_bg_s992_two_photon_fock_background_dilution_matches_derived
#check antib_bg_s992_one_photon_arbitrary_background_rate_matches_derived
#check antib_bg_w19_three_photon_fock_background_dilution_matches_derived
#check antib_bg_w19_correlated_rate_invariance_and_mixed_moment_matches_derived
#check antib_bg_w23_four_photon_fock_background_dilution_matches_derived
#check antib_bg_w23_three_photon_arbitrary_background_rate_matches_derived
#check antib_bg_w27_five_photon_fock_background_dilution_matches_derived
#check antib_bg_w27_four_photon_arbitrary_background_rate_matches_derived
#check antib_bg_w31_six_fock_bg_matches_derived
#check antib_bg_w31_five_rate_law_matches_derived
assert_pure_kernel antib_bg_w6_signal_fraction_floor_and_subunit_inversion_matches_derived
assert_pure_kernel antib_bg_w6_ideal_single_photon_and_correlated_control_matches_derived
assert_pure_kernel antib_bg_w3_zero_signal_and_correlated_moment_exclusion_matches_derived
assert_pure_kernel antib_bg_w3_background_inversion_and_somaschi_margin_matches_derived
assert_pure_kernel antib_bg_s992_two_photon_fock_background_dilution_matches_derived
assert_pure_kernel antib_bg_s992_one_photon_arbitrary_background_rate_matches_derived
assert_pure_kernel antib_bg_w19_three_photon_fock_background_dilution_matches_derived
assert_pure_kernel antib_bg_w19_correlated_rate_invariance_and_mixed_moment_matches_derived
assert_pure_kernel antib_bg_w23_four_photon_fock_background_dilution_matches_derived
assert_pure_kernel antib_bg_w23_three_photon_arbitrary_background_rate_matches_derived
assert_pure_kernel antib_bg_w27_five_photon_fock_background_dilution_matches_derived
assert_pure_kernel antib_bg_w27_four_photon_arbitrary_background_rate_matches_derived
assert_pure_kernel antib_bg_w31_six_fock_bg_matches_derived
assert_pure_kernel antib_bg_w31_five_rate_law_matches_derived

end PhysProof

assert_pure_kernel PhysProof.classical_counts_with_background_floor
assert_pure_kernel PhysProof.somaschi2016_excludes_independent_poisson_background
assert_pure_kernel PhysProof.subunit_observation_requires_subunit_signal
assert_pure_kernel PhysProof.antibunching_poisson_background_floor_matches_derived
assert_pure_kernel PhysProof.antibunching_one_photon_background_matches_derived
assert_pure_kernel PhysProof.antib_bg_w6_signal_fraction_floor_and_subunit_inversion_matches_derived
assert_pure_kernel PhysProof.antib_bg_w6_ideal_single_photon_and_correlated_control_matches_derived
assert_pure_kernel PhysProof.antib_bg_w3_zero_signal_and_correlated_moment_exclusion_matches_derived
assert_pure_kernel PhysProof.antib_bg_w3_background_inversion_and_somaschi_margin_matches_derived
assert_pure_kernel PhysProof.antib_bg_s992_two_photon_fock_background_dilution_matches_derived
assert_pure_kernel PhysProof.antib_bg_s992_one_photon_arbitrary_background_rate_matches_derived
assert_pure_kernel PhysProof.antib_bg_w19_three_photon_fock_background_dilution_matches_derived
assert_pure_kernel PhysProof.antib_bg_w19_correlated_rate_invariance_and_mixed_moment_matches_derived
assert_pure_kernel PhysProof.antib_bg_w23_four_photon_fock_background_dilution_matches_derived
assert_pure_kernel PhysProof.antib_bg_w23_three_photon_arbitrary_background_rate_matches_derived
assert_pure_kernel PhysProof.antib_bg_w27_five_photon_fock_background_dilution_matches_derived
assert_pure_kernel PhysProof.antib_bg_w27_four_photon_arbitrary_background_rate_matches_derived
assert_pure_kernel PhysProof.antib_bg_w31_six_fock_bg_matches_derived
assert_pure_kernel PhysProof.antib_bg_w31_five_rate_law_matches_derived
#print axioms PhysProof.somaschi2016_excludes_independent_poisson_background

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry classical_counts_with_background_floor
end PhysProof
-- ============================================================
