/-
# Thermal-model limits of the stored fractional-charge comparison

The existing charge records, theorem types, and source-provenance admissions are
unchanged. This file adds a counterexample to applying the zero-temperature
partition estimator outside its model: a normalized independent thermal channel
with positive current/noise yields apparent charge twice the supplied charge.

The toy is not a fit to the de Picciotto experiment, evidence for one-sixth
carriers, or a claim that the experiment omitted thermal calibration. The
historical preprint explicitly discusses its finite-temperature interpolation
and separate calibrations. Here the charge is an input and the statistic is
finite-window variance, not a derived measured spectral density.
-/

import PhysProof.Physics.CondensedMatter.ThermalPartitionNoise
import PhysProof.Validation.CondensedMatter.FQHEFractionalChargeTest

set_option autoImplicit false

namespace PhysProof
open Physics.CondensedMatter.ThermalPartitionNoise
open Physics.CondensedMatter.PartitionNoise (inferredCharge)

/-- An independent thermal toy with positive observables defeats unqualified
use of the directed estimator even with transmission exactly known. -/
theorem thermal_partition_estimator_counterexample :
    current biasedThermalChannels (1/3) 1 = 1/12 ∧
    windowNoise biasedThermalChannels (1/3) 1 = 1/18 ∧
    inferredCharge (windowNoise biasedThermalChannels (1/3) 1)
      (current biasedThermalChannels (1/3) 1) (1/2) = 2/3 := by
  rw [(biased_thermal_charge (1/3)).1, (biased_thermal_charge (1/3)).2]
  norm_num [inferredCharge]

/-- Membership of an apparent charge in the stored one-third interval does not
alone identify carrier charge. This synthetic model uses q=1/6, outside that
interval, while its misapplied zero-temperature estimator yields 1/3 inside it. -/
theorem thermal_counterfeit_stored_third_interval :
    inferredCharge (windowNoise biasedThermalChannels (1/6) 1)
      (current biasedThermalChannels (1/6) 1) (1/2) ∈
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    (1/6 : ℝ) ∉ depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    0 < current biasedThermalChannels (1/6) 1 ∧
    0 < windowNoise biasedThermalChannels (1/6) 1 := by
  rw [biased_thermal_estimator (by norm_num : (0 : ℝ) < 1/6)]
  norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  exact biased_thermal_positive (by norm_num)

/-- The zero-temperature partition estimator applied to the biased thermal channel
model yields twice the supplied fractional charge 1/3. -/
theorem fqhe_thermal_partition_factor_matches_derived :
    inferredCharge (windowNoise biasedThermalChannels (1/3) 1)
      (current biasedThermalChannels (1/3) 1) (1/2) = 2 * (1/3 : ℝ) :=
  thermal_partition_estimator_counterexample.2.2.trans (by norm_num)

/-- Applying the zero-temperature partition estimator to a thermal channel with
carrier charge 1/6 produces an apparent charge inside the de Picciotto 1997 e/3 interval. -/
theorem fqhe_thermal_counterfeit_matches_derived :
    inferredCharge (windowNoise biasedThermalChannels (1/6) 1)
      (current biasedThermalChannels (1/6) 1) (1/2) ∈
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval :=
  thermal_counterfeit_stored_third_interval.1

/-- When the carrier charge is `q = 1/3`, the uncalibrated zero-temperature partition estimator
applied to `biasedThermalChannels` doubles the apparent charge to `2/3`, falling outside both
the de Picciotto 1997 and Laughlin 1983 `e/3` intervals while `1/3` lies inside both. -/
theorem therm_part_w7_laughlin_charge_thermal_overshoot_matches_derived :
    inferredCharge (windowNoise biasedThermalChannels (1/3) 1)
      (current biasedThermalChannels (1/3) 1) (1/2) ∉
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise biasedThermalChannels (1/3) 1)
      (current biasedThermalChannels (1/3) 1) (1/2) ∉
        laughlin_1983_fqhe_fractional_charge_third.interval ∧
    (1/3 : ℝ) ∈ depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    (1/3 : ℝ) ∈ laughlin_1983_fqhe_fractional_charge_third.interval := by
  rw [thermal_partition_estimator_counterexample.2.2]
  norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third,
    laughlin_1983_fqhe_fractional_charge_third]

/-- Applying the zero-temperature partition estimator to `biasedThermalChannels` with input
charge `q = 1/8` yields positive current `1/32`, window noise `1/128`, and an apparent charge
`1/4` inside the Dolev 2008 `e/4` interval while `1/8` lies outside it. -/
theorem therm_part_w7_dolev_quarter_thermal_counterfeit_matches_derived :
    current biasedThermalChannels (1/8) 1 = 1/32 ∧
    windowNoise biasedThermalChannels (1/8) 1 = 1/128 ∧
    inferredCharge (windowNoise biasedThermalChannels (1/8) 1)
      (current biasedThermalChannels (1/8) 1) (1/2) ∈
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    (1/8 : ℝ) ∉ dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hc := biased_thermal_charge (1/8)
  have he := biased_thermal_estimator (by norm_num : (0 : ℝ) < 1/8)
  refine ⟨by linarith [hc.1], by norm_num [hc.2], ?_, ?_⟩
  · rw [he]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- For every positive carrier charge `q > 0`, `biasedThermalChannels` has
current `q / 4`, window noise `q² / 2`, and zero-temperature partition estimator
`2 q`, derived from the microscopic transfer outcome probabilities `(9/32, 1/32, 11/16)`
of `biasedThermal`. -/
theorem therm_part_w1_general_thermal_doubling_and_fano_matches_derived
    (q : ℝ) (hq : 0 < q) :
    current biasedThermalChannels q 1 = q / 4 ∧
    windowNoise biasedThermalChannels q 1 = q ^ 2 / 2 ∧
    inferredCharge (windowNoise biasedThermalChannels q 1)
      (current biasedThermalChannels q 1) (1 / 2) = 2 * q ∧
    biasedThermal.probability 1 = 9 / 32 ∧
    biasedThermal.probability (-1) = 1 / 32 ∧
    biasedThermal.probability 0 = 11 / 16 := by
  have hprob := biasedThermal.transfer_probabilities
  refine ⟨(biased_thermal_charge q).1, (biased_thermal_charge q).2,
    biased_thermal_estimator hq, ?_, ?_, ?_⟩
  · rw [hprob.1]; norm_num [biasedThermal]
  · rw [hprob.2.1]; norm_num [biasedThermal]
  · rw [hprob.2.2]; norm_num [biasedThermal]

/-- When the true Moore–Read carrier charge `q = 1/4` is transported through
`biasedThermalChannels`, the uncalibrated zero-temperature partition estimator
reports apparent charge `1/2`, overshooting both the Dolev 2008 `e/4` and
de Picciotto 1997 `e/3` intervals. -/
theorem therm_part_w1_dolev_quarter_thermal_overshoot_matches_derived :
    current biasedThermalChannels (1 / 4) 1 = 1 / 16 ∧
    windowNoise biasedThermalChannels (1 / 4) 1 = 1 / 32 ∧
    inferredCharge (windowNoise biasedThermalChannels (1 / 4) 1)
      (current biasedThermalChannels (1 / 4) 1) (1 / 2) = 1 / 2 ∧
    inferredCharge (windowNoise biasedThermalChannels (1 / 4) 1)
      (current biasedThermalChannels (1 / 4) 1) (1 / 2) ∉
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    inferredCharge (windowNoise biasedThermalChannels (1 / 4) 1)
      (current biasedThermalChannels (1 / 4) 1) (1 / 2) ∉
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval := by
  have hc := biased_thermal_charge (1 / 4)
  have he : inferredCharge (windowNoise biasedThermalChannels (1 / 4) 1)
      (current biasedThermalChannels (1 / 4) 1) (1 / 2) = 1 / 2 := by
    rw [biased_thermal_estimator (by norm_num : (0 : ℝ) < 1 / 4)]
    norm_num
  refine ⟨by linarith [hc.1], by norm_num [hc.2], he, ?_, ?_⟩
  · rw [he]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · rw [he]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]

#check thermal_counterfeit_stored_third_interval
#check fqhe_thermal_partition_factor_matches_derived
#check fqhe_thermal_counterfeit_matches_derived
#check therm_part_w7_laughlin_charge_thermal_overshoot_matches_derived
#check therm_part_w7_dolev_quarter_thermal_counterfeit_matches_derived
#check therm_part_w1_general_thermal_doubling_and_fano_matches_derived
#check therm_part_w1_dolev_quarter_thermal_overshoot_matches_derived
assert_pure_kernel thermal_partition_estimator_counterexample
assert_pure_kernel thermal_counterfeit_stored_third_interval
assert_pure_kernel fqhe_thermal_partition_factor_matches_derived
assert_pure_kernel fqhe_thermal_counterfeit_matches_derived
assert_pure_kernel therm_part_w7_laughlin_charge_thermal_overshoot_matches_derived
assert_pure_kernel therm_part_w7_dolev_quarter_thermal_counterfeit_matches_derived
assert_pure_kernel therm_part_w1_general_thermal_doubling_and_fano_matches_derived
assert_pure_kernel therm_part_w1_dolev_quarter_thermal_overshoot_matches_derived

end PhysProof
