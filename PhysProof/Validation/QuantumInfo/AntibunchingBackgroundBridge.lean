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

#check classical_counts_with_background_floor
#check somaschi2016_excludes_independent_poisson_background
#check subunit_observation_requires_subunit_signal
#check antibunching_poisson_background_floor_matches_derived
#check antibunching_one_photon_background_matches_derived

end PhysProof

assert_pure_kernel PhysProof.classical_counts_with_background_floor
assert_pure_kernel PhysProof.somaschi2016_excludes_independent_poisson_background
assert_pure_kernel PhysProof.subunit_observation_requires_subunit_signal
assert_pure_kernel PhysProof.antibunching_poisson_background_floor_matches_derived
assert_pure_kernel PhysProof.antibunching_one_photon_background_matches_derived
#print axioms PhysProof.somaschi2016_excludes_independent_poisson_background

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry classical_counts_with_background_floor
end PhysProof
-- ============================================================
