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

#check thermal_counterfeit_stored_third_interval
#check fqhe_thermal_partition_factor_matches_derived
#check fqhe_thermal_counterfeit_matches_derived
assert_pure_kernel thermal_partition_estimator_counterexample
assert_pure_kernel thermal_counterfeit_stored_third_interval
assert_pure_kernel fqhe_thermal_partition_factor_matches_derived
assert_pure_kernel fqhe_thermal_counterfeit_matches_derived

end PhysProof
