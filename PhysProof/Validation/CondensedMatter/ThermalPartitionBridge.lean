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

/-- Single-channel zero-temperature directed ensemble at transmission `1/2`. -/
noncomputable def therm_part_s991_directedHalfChannels : Unit → Channel :=
  fun _ => directed (1 / 2) (by norm_num) (by norm_num)

/-- Compares the zero-temperature directed channel `therm_part_s991_directedHalfChannels`
against `biasedThermalChannels`: both have identical finite-window noise `q² / 2`,
but bidirectional thermal occupation `(3/4, 1/4)` halves the net current from `q / 2`
to `q / 4`, explaining why `inferredCharge` recovers `q` on the directed channel
(`1/3` and `1/4` inside the stored intervals) while doubling to `2 q` on the thermal channel. -/
theorem therm_part_s991_directed_vs_thermal_excess_variance_matches_derived
    (q : ℝ) (hq : 0 < q) :
    current therm_part_s991_directedHalfChannels q 1 = q / 2 ∧
    windowNoise therm_part_s991_directedHalfChannels q 1 = q ^ 2 / 2 ∧
    windowNoise biasedThermalChannels q 1 =
      windowNoise therm_part_s991_directedHalfChannels q 1 ∧
    current biasedThermalChannels q 1 =
      current therm_part_s991_directedHalfChannels q 1 / 2 ∧
    inferredCharge (windowNoise therm_part_s991_directedHalfChannels q 1)
      (current therm_part_s991_directedHalfChannels q 1) (1 / 2) = q ∧
    inferredCharge (windowNoise therm_part_s991_directedHalfChannels (1 / 3) 1)
      (current therm_part_s991_directedHalfChannels (1 / 3) 1) (1 / 2) ∈
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise therm_part_s991_directedHalfChannels (1 / 4) 1)
      (current therm_part_s991_directedHalfChannels (1 / 4) 1) (1 / 2) ∈
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hd_cur : ∀ r : ℝ, current therm_part_s991_directedHalfChannels r 1 = r / 2 := by
    intro r
    rw [current_eq]
    norm_num [therm_part_s991_directedHalfChannels, directed]
    ring
  have hd_noise : ∀ r : ℝ, windowNoise therm_part_s991_directedHalfChannels r 1 = r ^ 2 / 2 := by
    intro r
    rw [windowNoise_eq]
    norm_num [therm_part_s991_directedHalfChannels, directed]
    ring
  have hd_est : ∀ r : ℝ, 0 < r →
      inferredCharge (windowNoise therm_part_s991_directedHalfChannels r 1)
        (current therm_part_s991_directedHalfChannels r 1) (1 / 2) = r := by
    intro r hr
    rw [hd_cur r, hd_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  have hbt := biased_thermal_charge q
  refine ⟨hd_cur q, hd_noise q, ?_, ?_, hd_est q hq, ?_, ?_⟩
  · rw [hbt.2, hd_noise q]
  · rw [hbt.1, hd_cur q]; ring
  · rw [hd_est (1 / 3) (by norm_num)]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hd_est (1 / 4) (by norm_num)]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- On the two-channel product ensemble `mixedChannels` (one directed `p = 1/2` channel
and one full-transmission equilibrium thermal channel), the equilibrium channel adds
zero current and `1/2` variance on top of the directed `1/4` variance, so
`windowNoise = 3 q² / 2` and the uncalibrated zero-temperature estimator triples the
input charge to `3 q` (making `q = 1/9` counterfeit `1/3` and `q = 1/12` counterfeit `1/4`). -/
theorem therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived
    (q : ℝ) (hq : 0 < q) :
    current mixedChannels q 1 = q / 2 ∧
    windowNoise mixedChannels q 1 = 3 * q ^ 2 / 2 ∧
    inferredCharge (windowNoise mixedChannels q 1)
      (current mixedChannels q 1) (1 / 2) = 3 * q ∧
    inferredCharge (windowNoise mixedChannels (1 / 9) 1)
      (current mixedChannels (1 / 9) 1) (1 / 2) ∈
        laughlin_1983_fqhe_fractional_charge_third.interval ∧
    (1 / 9 : ℝ) ∉ depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise mixedChannels (1 / 12) 1)
      (current mixedChannels (1 / 12) 1) (1 / 2) ∈
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    (1 / 12 : ℝ) ∉ dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hm_cur : ∀ r : ℝ, current mixedChannels r 1 = r / 2 := by
    intro r
    rw [current_eq]
    norm_num [mixedChannels, equilibrium, directed]
    ring
  have hm_noise : ∀ r : ℝ, windowNoise mixedChannels r 1 = 3 * r ^ 2 / 2 := by
    intro r
    rw [windowNoise_eq]
    norm_num [mixedChannels, equilibrium, directed]
    ring
  have hm_est : ∀ r : ℝ, 0 < r →
      inferredCharge (windowNoise mixedChannels r 1)
        (current mixedChannels r 1) (1 / 2) = 3 * r := by
    intro r hr
    rw [hm_cur r, hm_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  refine ⟨hm_cur q, hm_noise q, hm_est q hq, ?_, ?_, ?_, ?_⟩
  · rw [hm_est (1 / 9) (by norm_num)]
    norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hm_est (1 / 12) (by norm_num)]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

#check therm_part_s991_directedHalfChannels
#check therm_part_s991_directed_vs_thermal_excess_variance_matches_derived
#check therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived
assert_pure_kernel therm_part_s991_directed_vs_thermal_excess_variance_matches_derived
assert_pure_kernel therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived

/-- Single-channel zero-temperature directed ensemble at transmission `1/4`, matching
    the net transmitted current `q / 4` of `biasedThermalChannels`. -/
noncomputable def therm_part_s995_directedQuarterChannels : Unit → Channel :=
  fun _ => directed (1 / 4) (by norm_num) (by norm_num)

/-- Compares `therm_part_s995_directedQuarterChannels` (`p = 1/4, f_L = 1, f_R = 0`) against
`biasedThermalChannels` (`p = 1/2, f_L = 3/4, f_R = 1/4`): both ensembles carry the exact same
net current `q / 4`, but `therm_part_s995_directedQuarterChannels` has finite-window shot noise
`3 q² / 8` whereas bidirectional thermal occupation raises `biasedThermalChannels` noise to
`q² / 2` (an excess thermal noise of `q² / 8`), while the `p = 1/4` estimator recovers `q`
(`1/3` and `1/4` inside the stored experimental intervals) on the directed channel. -/
theorem therm_part_s995_equal_current_thermal_excess_noise_matches_derived
    (q : ℝ) (hq : 0 < q) :
    current therm_part_s995_directedQuarterChannels q 1 = q / 4 ∧
    current biasedThermalChannels q 1 =
      current therm_part_s995_directedQuarterChannels q 1 ∧
    windowNoise therm_part_s995_directedQuarterChannels q 1 = 3 * q ^ 2 / 8 ∧
    windowNoise biasedThermalChannels q 1 -
      windowNoise therm_part_s995_directedQuarterChannels q 1 = q ^ 2 / 8 ∧
    inferredCharge (windowNoise therm_part_s995_directedQuarterChannels q 1)
      (current therm_part_s995_directedQuarterChannels q 1) (1 / 4) = q ∧
    inferredCharge (windowNoise therm_part_s995_directedQuarterChannels (1 / 3) 1)
      (current therm_part_s995_directedQuarterChannels (1 / 3) 1) (1 / 4) ∈
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise therm_part_s995_directedQuarterChannels (1 / 4) 1)
      (current therm_part_s995_directedQuarterChannels (1 / 4) 1) (1 / 4) ∈
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hd_cur : ∀ r : ℝ, current therm_part_s995_directedQuarterChannels r 1 = r / 4 := by
    intro r
    rw [current_eq]
    norm_num [therm_part_s995_directedQuarterChannels, directed]
    ring
  have hd_noise : ∀ r : ℝ,
      windowNoise therm_part_s995_directedQuarterChannels r 1 = 3 * r ^ 2 / 8 := by
    intro r
    rw [windowNoise_eq]
    norm_num [therm_part_s995_directedQuarterChannels, directed]
    ring
  have hd_est : ∀ r : ℝ, 0 < r →
      inferredCharge (windowNoise therm_part_s995_directedQuarterChannels r 1)
        (current therm_part_s995_directedQuarterChannels r 1) (1 / 4) = r := by
    intro r hr
    rw [hd_cur r, hd_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  have hbt := biased_thermal_charge q
  refine ⟨hd_cur q, ?_, hd_noise q, ?_, hd_est q hq, ?_, ?_⟩
  · rw [hbt.1, hd_cur q]
  · rw [hbt.2, hd_noise q]; ring
  · rw [hd_est (1 / 3) (by norm_num)]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hd_est (1 / 4) (by norm_num)]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- Proves the additive Johnson–Nyquist decomposition between `mixedChannels` and
`therm_part_s991_directedHalfChannels` (identical net current `q / 2`, excess equilibrium
noise `q²`, and `3×` noise ratio), the `1 : 2 : 3` arithmetic progression of zero-temperature
`p = 1/2` inferred charges across `directedHalfChannels`, `biasedThermalChannels`, and
`mixedChannels`, and the exclusion of the uncalibrated `mixedChannels` `q = 1/3` estimate (`= 1`)
from both `e/3` intervals. -/
theorem therm_part_s995_channel_fano_hierarchy_and_mixed_decomposition_matches_derived
    (q : ℝ) (hq : 0 < q) :
    current mixedChannels q 1 =
      current therm_part_s991_directedHalfChannels q 1 ∧
    windowNoise mixedChannels q 1 -
      windowNoise therm_part_s991_directedHalfChannels q 1 = q ^ 2 ∧
    windowNoise mixedChannels q 1 =
      3 * windowNoise therm_part_s991_directedHalfChannels q 1 ∧
    inferredCharge (windowNoise therm_part_s991_directedHalfChannels q 1)
      (current therm_part_s991_directedHalfChannels q 1) (1 / 2) +
      inferredCharge (windowNoise mixedChannels q 1)
        (current mixedChannels q 1) (1 / 2) =
      2 * inferredCharge (windowNoise biasedThermalChannels q 1)
        (current biasedThermalChannels q 1) (1 / 2) ∧
    inferredCharge (windowNoise mixedChannels (1 / 3) 1)
      (current mixedChannels (1 / 3) 1) (1 / 2) = 1 ∧
    inferredCharge (windowNoise mixedChannels (1 / 3) 1)
      (current mixedChannels (1 / 3) 1) (1 / 2) ∉
        laughlin_1983_fqhe_fractional_charge_third.interval ∧
    inferredCharge (windowNoise mixedChannels (1 / 3) 1)
      (current mixedChannels (1 / 3) 1) (1 / 2) ∉
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval := by
  have hd := therm_part_s991_directed_vs_thermal_excess_variance_matches_derived q hq
  have hm := therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived q hq
  have hbt_est : inferredCharge (windowNoise biasedThermalChannels q 1)
      (current biasedThermalChannels q 1) (1 / 2) = 2 * q := by
    rw [(biased_thermal_charge q).1, (biased_thermal_charge q).2]
    unfold inferredCharge
    have hq_ne : q ≠ 0 := ne_of_gt hq
    field_simp [hq_ne]
    ring
  have hm_third := (therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived
    (1 / 3) (by norm_num)).2.2.1
  have hm_one : inferredCharge (windowNoise mixedChannels (1 / 3) 1)
      (current mixedChannels (1 / 3) 1) (1 / 2) = 1 := by
    linarith [hm_third]
  refine ⟨?_, ?_, ?_, ?_, hm_one, ?_, ?_⟩
  · rw [hm.1, hd.1]
  · rw [hm.2.1, hd.2.1]; ring
  · rw [hm.2.1, hd.2.1]; ring
  · rw [hd.2.2.2.2.1, hm.2.2.1, hbt_est]; ring
  · rw [hm_one]
    norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · rw [hm_one]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]

#check therm_part_s995_directedQuarterChannels
#check therm_part_s995_equal_current_thermal_excess_noise_matches_derived
#check therm_part_s995_channel_fano_hierarchy_and_mixed_decomposition_matches_derived
assert_pure_kernel therm_part_s995_equal_current_thermal_excess_noise_matches_derived
assert_pure_kernel therm_part_s995_channel_fano_hierarchy_and_mixed_decomposition_matches_derived

/-- Single-channel zero-temperature directed ensemble at transmission `3/4`, particle-hole
    conjugate to `therm_part_s995_directedQuarterChannels`. -/
noncomputable def therm_part_s999_directedThreeQuarterChannels : Unit → Channel :=
  fun _ => directed (3 / 4) (by norm_num) (by norm_num)

/-- Excess-noise-subtracted variance `S_tot - S_eq` isolating the partition shot-noise
    component from an additive thermal or equilibrium background `S_eq`. -/
noncomputable def therm_part_s999_subtractedExcessNoise (S_tot S_eq : ℝ) : ℝ :=
  S_tot - S_eq

/-- Compares the particle-hole conjugate directed ensembles
`therm_part_s995_directedQuarterChannels` (`p = 1/4`) and
`therm_part_s999_directedThreeQuarterChannels` (`p = 3/4`): their currents `q/4` and `3q/4`
sum to `q`, their finite-window partition noises are identically `3 q² / 8`, and the `p = 3/4`
estimator recovers `q` (`1/3` and `1/4` inside the Laughlin, de Picciotto, and Dolev 1σ
intervals). -/
theorem therm_part_s999_conjugate_directed_channels_noise_invariance_matches_derived
    (q : ℝ) (hq : 0 < q) :
    current therm_part_s999_directedThreeQuarterChannels q 1 = 3 * q / 4 ∧
    current therm_part_s995_directedQuarterChannels q 1 +
      current therm_part_s999_directedThreeQuarterChannels q 1 = q ∧
    windowNoise therm_part_s999_directedThreeQuarterChannels q 1 = 3 * q ^ 2 / 8 ∧
    windowNoise therm_part_s999_directedThreeQuarterChannels q 1 =
      windowNoise therm_part_s995_directedQuarterChannels q 1 ∧
    inferredCharge (windowNoise therm_part_s999_directedThreeQuarterChannels q 1)
      (current therm_part_s999_directedThreeQuarterChannels q 1) (3 / 4) = q ∧
    inferredCharge (windowNoise therm_part_s999_directedThreeQuarterChannels (1 / 3) 1)
      (current therm_part_s999_directedThreeQuarterChannels (1 / 3) 1) (3 / 4) ∈
        laughlin_1983_fqhe_fractional_charge_third.interval ∧
    inferredCharge (windowNoise therm_part_s999_directedThreeQuarterChannels (1 / 4) 1)
      (current therm_part_s999_directedThreeQuarterChannels (1 / 4) 1) (3 / 4) ∈
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hd34_cur : ∀ r : ℝ,
      current therm_part_s999_directedThreeQuarterChannels r 1 = 3 * r / 4 := by
    intro r
    rw [current_eq]
    norm_num [therm_part_s999_directedThreeQuarterChannels, directed]
    ring
  have hd34_noise : ∀ r : ℝ,
      windowNoise therm_part_s999_directedThreeQuarterChannels r 1 = 3 * r ^ 2 / 8 := by
    intro r
    rw [windowNoise_eq]
    norm_num [therm_part_s999_directedThreeQuarterChannels, directed]
    ring
  have hd34_est : ∀ r : ℝ, 0 < r →
      inferredCharge (windowNoise therm_part_s999_directedThreeQuarterChannels r 1)
        (current therm_part_s999_directedThreeQuarterChannels r 1) (3 / 4) = r := by
    intro r hr
    rw [hd34_cur r, hd34_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  have hd14 := therm_part_s995_equal_current_thermal_excess_noise_matches_derived q hq
  refine ⟨hd34_cur q, ?_, hd34_noise q, ?_, hd34_est q hq, ?_, ?_⟩
  · rw [hd14.1, hd34_cur q]; ring
  · rw [hd34_noise q, hd14.2.2.1]
  · rw [hd34_est (1 / 3) (by norm_num)]
    norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]
  · rw [hd34_est (1 / 4) (by norm_num)]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- Proves that subtracting the equilibrium thermal variance `q²` from `mixedChannels`
and subtracting the excess bidirectional thermal variance `q² / 8` from `biasedThermalChannels`
restores exact carrier-charge recovery `q` under `inferredCharge` (placing `q = 1/3` and `q = 1/4`
inside the de Picciotto and Dolev 1σ intervals), whereas the uncalibrated `mixedChannels`
estimator at `q = 1/4` yields `3/4`, outside the Dolev `e/4` interval. -/
theorem therm_part_s999_excess_noise_subtraction_charge_recovery_matches_derived
    (q : ℝ) (hq : 0 < q) :
    inferredCharge
      (therm_part_s999_subtractedExcessNoise (windowNoise mixedChannels q 1) (q ^ 2))
      (current mixedChannels q 1) (1 / 2) = q ∧
    inferredCharge
      (therm_part_s999_subtractedExcessNoise (windowNoise biasedThermalChannels q 1) (q ^ 2 / 8))
      (current biasedThermalChannels q 1) (1 / 4) = q ∧
    inferredCharge
      (therm_part_s999_subtractedExcessNoise
        (windowNoise mixedChannels (1 / 3) 1) ((1 / 3 : ℝ) ^ 2))
      (current mixedChannels (1 / 3) 1) (1 / 2) ∈
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge
      (therm_part_s999_subtractedExcessNoise
        (windowNoise biasedThermalChannels (1 / 4) 1) ((1 / 4 : ℝ) ^ 2 / 8))
      (current biasedThermalChannels (1 / 4) 1) (1 / 4) ∈
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    inferredCharge (windowNoise mixedChannels (1 / 4) 1)
      (current mixedChannels (1 / 4) 1) (1 / 2) = 3 / 4 ∧
    inferredCharge (windowNoise mixedChannels (1 / 4) 1)
      (current mixedChannels (1 / 4) 1) (1 / 2) ∉
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hm_sub : ∀ r : ℝ, 0 < r →
      inferredCharge
        (therm_part_s999_subtractedExcessNoise (windowNoise mixedChannels r 1) (r ^ 2))
        (current mixedChannels r 1) (1 / 2) = r := by
    intro r hr
    have hm := therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived r hr
    rw [hm.1, hm.2.1]
    unfold therm_part_s999_subtractedExcessNoise inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  have hbt_sub : ∀ r : ℝ, 0 < r →
      inferredCharge
        (therm_part_s999_subtractedExcessNoise (windowNoise biasedThermalChannels r 1) (r ^ 2 / 8))
        (current biasedThermalChannels r 1) (1 / 4) = r := by
    intro r hr
    have hbt := biased_thermal_charge r
    rw [hbt.1, hbt.2]
    unfold therm_part_s999_subtractedExcessNoise inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  have hm_q4 := (therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived
    (1 / 4) (by norm_num)).2.2.1
  have hm_34 : inferredCharge (windowNoise mixedChannels (1 / 4) 1)
      (current mixedChannels (1 / 4) 1) (1 / 2) = 3 / 4 := by
    linarith [hm_q4]
  refine ⟨hm_sub q hq, hbt_sub q hq, ?_, ?_, hm_34, ?_⟩
  · rw [hm_sub (1 / 3) (by norm_num)]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hbt_sub (1 / 4) (by norm_num)]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · rw [hm_34]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

#check therm_part_s999_directedThreeQuarterChannels
#check therm_part_s999_subtractedExcessNoise
#check therm_part_s999_conjugate_directed_channels_noise_invariance_matches_derived
#check therm_part_s999_excess_noise_subtraction_charge_recovery_matches_derived
assert_pure_kernel therm_part_s999_conjugate_directed_channels_noise_invariance_matches_derived
assert_pure_kernel therm_part_s999_excess_noise_subtraction_charge_recovery_matches_derived

/-- Single-channel zero-temperature directed ensemble at transmission `1/3`. -/
noncomputable def therm_part_s1003_directedThirdChannels : Unit → Channel :=
  fun _ => directed (1 / 3) (by norm_num) (by norm_num)

/-- Single-channel zero-temperature directed ensemble at transmission `2/3`, particle-hole
    conjugate to `therm_part_s1003_directedThirdChannels`. -/
noncomputable def therm_part_s1003_directedTwoThirdChannels : Unit → Channel :=
  fun _ => directed (2 / 3) (by norm_num) (by norm_num)

/-- Compares the particle-hole conjugate directed ensembles
`therm_part_s1003_directedThirdChannels` (`p = 1/3`) and
`therm_part_s1003_directedTwoThirdChannels` (`p = 2/3`): their currents `q/3` and `2q/3`
sum to `q`, their finite-window partition noises are identically `4 q² / 9`, and both
estimators recover `q` (`1/3` and `1/4` inside the de Picciotto and Dolev 1σ intervals). -/
theorem therm_part_s1003_conjugate_third_channels_noise_invariance_matches_derived
    (q : ℝ) (hq : 0 < q) :
    current therm_part_s1003_directedThirdChannels q 1 = q / 3 ∧
    current therm_part_s1003_directedTwoThirdChannels q 1 = 2 * q / 3 ∧
    current therm_part_s1003_directedThirdChannels q 1 +
      current therm_part_s1003_directedTwoThirdChannels q 1 = q ∧
    windowNoise therm_part_s1003_directedThirdChannels q 1 = 4 * q ^ 2 / 9 ∧
    windowNoise therm_part_s1003_directedTwoThirdChannels q 1 =
      windowNoise therm_part_s1003_directedThirdChannels q 1 ∧
    inferredCharge (windowNoise therm_part_s1003_directedThirdChannels q 1)
      (current therm_part_s1003_directedThirdChannels q 1) (1 / 3) = q ∧
    inferredCharge (windowNoise therm_part_s1003_directedTwoThirdChannels q 1)
      (current therm_part_s1003_directedTwoThirdChannels q 1) (2 / 3) = q ∧
    inferredCharge (windowNoise therm_part_s1003_directedThirdChannels (1 / 3) 1)
      (current therm_part_s1003_directedThirdChannels (1 / 3) 1) (1 / 3) ∈
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise therm_part_s1003_directedTwoThirdChannels (1 / 4) 1)
      (current therm_part_s1003_directedTwoThirdChannels (1 / 4) 1) (2 / 3) ∈
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hd13_cur : ∀ r : ℝ,
      current therm_part_s1003_directedThirdChannels r 1 = r / 3 := by
    intro r
    rw [current_eq]
    norm_num [therm_part_s1003_directedThirdChannels, directed]
    ring
  have hd23_cur : ∀ r : ℝ,
      current therm_part_s1003_directedTwoThirdChannels r 1 = 2 * r / 3 := by
    intro r
    rw [current_eq]
    norm_num [therm_part_s1003_directedTwoThirdChannels, directed]
    ring
  have hd13_noise : ∀ r : ℝ,
      windowNoise therm_part_s1003_directedThirdChannels r 1 = 4 * r ^ 2 / 9 := by
    intro r
    rw [windowNoise_eq]
    norm_num [therm_part_s1003_directedThirdChannels, directed]
    ring
  have hd23_noise : ∀ r : ℝ,
      windowNoise therm_part_s1003_directedTwoThirdChannels r 1 = 4 * r ^ 2 / 9 := by
    intro r
    rw [windowNoise_eq]
    norm_num [therm_part_s1003_directedTwoThirdChannels, directed]
    ring
  have hd13_est : ∀ r : ℝ, 0 < r →
      inferredCharge (windowNoise therm_part_s1003_directedThirdChannels r 1)
        (current therm_part_s1003_directedThirdChannels r 1) (1 / 3) = r := by
    intro r hr
    rw [hd13_cur r, hd13_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  have hd23_est : ∀ r : ℝ, 0 < r →
      inferredCharge (windowNoise therm_part_s1003_directedTwoThirdChannels r 1)
        (current therm_part_s1003_directedTwoThirdChannels r 1) (2 / 3) = r := by
    intro r hr
    rw [hd23_cur r, hd23_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  refine ⟨hd13_cur q, hd23_cur q, ?_, hd13_noise q, ?_, hd13_est q hq, hd23_est q hq, ?_, ?_⟩
  · rw [hd13_cur q, hd23_cur q]; ring
  · rw [hd23_noise q, hd13_noise q]
  · rw [hd13_est (1 / 3) (by norm_num)]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hd23_est (1 / 4) (by norm_num)]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- Establishes the directed partition-noise differences across transmissions `p = 1/2`, `1/3`, `1/4`
(`q²/18` and `5q²/72`), the `4/3` and `3` thermal-to-directed variance inflation ratios of
`biasedThermalChannels` and `mixedChannels`, and the exclusion of the uncalibrated `biasedThermalChannels`
estimator at `q = 1/4` (`1/2`) from both the Dolev `e/4` and Laughlin `e/3` 1σ intervals. -/
theorem therm_part_s1003_transmission_noise_differences_and_thermal_inflation_matches_derived
    (q : ℝ) (hq : 0 < q) :
    windowNoise therm_part_s991_directedHalfChannels q 1 -
      windowNoise therm_part_s1003_directedThirdChannels q 1 = q ^ 2 / 18 ∧
    windowNoise therm_part_s1003_directedThirdChannels q 1 -
      windowNoise therm_part_s995_directedQuarterChannels q 1 = 5 * q ^ 2 / 72 ∧
    windowNoise biasedThermalChannels q 1 /
      windowNoise therm_part_s995_directedQuarterChannels q 1 = 4 / 3 ∧
    windowNoise mixedChannels q 1 /
      windowNoise therm_part_s991_directedHalfChannels q 1 = 3 ∧
    inferredCharge (windowNoise biasedThermalChannels (1 / 4) 1)
      (current biasedThermalChannels (1 / 4) 1) (1 / 2) = 1 / 2 ∧
    inferredCharge (windowNoise biasedThermalChannels (1 / 4) 1)
      (current biasedThermalChannels (1 / 4) 1) (1 / 2) ∉
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval ∧
    inferredCharge (windowNoise biasedThermalChannels (1 / 4) 1)
      (current biasedThermalChannels (1 / 4) 1) (1 / 2) ∉
        laughlin_1983_fqhe_fractional_charge_third.interval := by
  have hd12 := therm_part_s991_directed_vs_thermal_excess_variance_matches_derived q hq
  have hd13 := therm_part_s1003_conjugate_third_channels_noise_invariance_matches_derived q hq
  have hd14 := therm_part_s995_equal_current_thermal_excess_noise_matches_derived q hq
  have hm := therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived q hq
  have hbt := biased_thermal_charge q
  have hq_ne : q ≠ 0 := ne_of_gt hq
  have hbt_q4 : inferredCharge (windowNoise biasedThermalChannels (1 / 4) 1)
      (current biasedThermalChannels (1 / 4) 1) (1 / 2) = 1 / 2 := by
    rw [(biased_thermal_charge (1 / 4)).1, (biased_thermal_charge (1 / 4)).2]
    norm_num [inferredCharge]
  refine ⟨?_, ?_, ?_, ?_, hbt_q4, ?_, ?_⟩
  · rw [hd12.2.1, hd13.2.2.2.1]; ring
  · rw [hd13.2.2.2.1, hd14.2.2.1]; ring
  · rw [hbt.2, hd14.2.2.1]
    field_simp [hq_ne]
    ring
  · rw [hm.2.1, hd12.2.1]
    field_simp [hq_ne]
  · rw [hbt_q4]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]
  · rw [hbt_q4]
    norm_num [Measurement.interval, laughlin_1983_fqhe_fractional_charge_third]

#check therm_part_s1003_directedThirdChannels
#check therm_part_s1003_directedTwoThirdChannels
#check therm_part_s1003_conjugate_third_channels_noise_invariance_matches_derived
#check therm_part_s1003_transmission_noise_differences_and_thermal_inflation_matches_derived
assert_pure_kernel therm_part_s1003_conjugate_third_channels_noise_invariance_matches_derived
assert_pure_kernel therm_part_s1003_transmission_noise_differences_and_thermal_inflation_matches_derived

/-- Single-channel zero-temperature directed ensemble at transmission `1/5`. -/
noncomputable def therm_part_s1007_directedFifthChannels : Unit → Channel :=
  fun _ => directed (1 / 5) (by norm_num) (by norm_num)

/-- Single-channel zero-temperature directed ensemble at transmission `4/5`, particle-hole
    conjugate to `therm_part_s1007_directedFifthChannels`. -/
noncomputable def therm_part_s1007_directedFourFifthChannels : Unit → Channel :=
  fun _ => directed (4 / 5) (by norm_num) (by norm_num)

/-- Compares the particle-hole conjugate directed ensembles
`therm_part_s1007_directedFifthChannels` (`p = 1/5`) and
`therm_part_s1007_directedFourFifthChannels` (`p = 4/5`): their currents `q/5` and `4q/5`
sum to `q`, their finite-window partition noises are identically `8 q² / 25`, and both
estimators recover `q` (`1/3` and `1/4` inside the de Picciotto and Dolev 1σ intervals). -/
theorem therm_part_s1007_conjugate_fifth_channels_noise_invariance_matches_derived
    (q : ℝ) (hq : 0 < q) :
    current therm_part_s1007_directedFifthChannels q 1 = q / 5 ∧
    current therm_part_s1007_directedFourFifthChannels q 1 = 4 * q / 5 ∧
    current therm_part_s1007_directedFifthChannels q 1 +
      current therm_part_s1007_directedFourFifthChannels q 1 = q ∧
    windowNoise therm_part_s1007_directedFifthChannels q 1 = 8 * q ^ 2 / 25 ∧
    windowNoise therm_part_s1007_directedFourFifthChannels q 1 =
      windowNoise therm_part_s1007_directedFifthChannels q 1 ∧
    inferredCharge (windowNoise therm_part_s1007_directedFifthChannels q 1)
      (current therm_part_s1007_directedFifthChannels q 1) (1 / 5) = q ∧
    inferredCharge (windowNoise therm_part_s1007_directedFourFifthChannels q 1)
      (current therm_part_s1007_directedFourFifthChannels q 1) (4 / 5) = q ∧
    inferredCharge (windowNoise therm_part_s1007_directedFifthChannels (1 / 3) 1)
      (current therm_part_s1007_directedFifthChannels (1 / 3) 1) (1 / 5) ∈
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise therm_part_s1007_directedFourFifthChannels (1 / 4) 1)
      (current therm_part_s1007_directedFourFifthChannels (1 / 4) 1) (4 / 5) ∈
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hd15_cur : ∀ r : ℝ,
      current therm_part_s1007_directedFifthChannels r 1 = r / 5 := by
    intro r
    rw [current_eq]
    norm_num [therm_part_s1007_directedFifthChannels, directed]
    ring
  have hd45_cur : ∀ r : ℝ,
      current therm_part_s1007_directedFourFifthChannels r 1 = 4 * r / 5 := by
    intro r
    rw [current_eq]
    norm_num [therm_part_s1007_directedFourFifthChannels, directed]
    ring
  have hd15_noise : ∀ r : ℝ,
      windowNoise therm_part_s1007_directedFifthChannels r 1 = 8 * r ^ 2 / 25 := by
    intro r
    rw [windowNoise_eq]
    norm_num [therm_part_s1007_directedFifthChannels, directed]
    ring
  have hd45_noise : ∀ r : ℝ,
      windowNoise therm_part_s1007_directedFourFifthChannels r 1 = 8 * r ^ 2 / 25 := by
    intro r
    rw [windowNoise_eq]
    norm_num [therm_part_s1007_directedFourFifthChannels, directed]
    ring
  have hd15_est : ∀ r : ℝ, 0 < r →
      inferredCharge (windowNoise therm_part_s1007_directedFifthChannels r 1)
        (current therm_part_s1007_directedFifthChannels r 1) (1 / 5) = r := by
    intro r hr
    rw [hd15_cur r, hd15_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  have hd45_est : ∀ r : ℝ, 0 < r →
      inferredCharge (windowNoise therm_part_s1007_directedFourFifthChannels r 1)
        (current therm_part_s1007_directedFourFifthChannels r 1) (4 / 5) = r := by
    intro r hr
    rw [hd45_cur r, hd45_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  refine ⟨hd15_cur q, hd45_cur q, ?_, hd15_noise q, ?_, hd15_est q hq, hd45_est q hq, ?_, ?_⟩
  · rw [hd15_cur q, hd45_cur q]; ring
  · rw [hd45_noise q, hd15_noise q]
  · rw [hd15_est (1 / 3) (by norm_num)]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hd45_est (1 / 4) (by norm_num)]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- Establishes the directed partition-noise step from `p = 1/4` to `p = 1/5` (`11 q² / 200`)
and telescoping from `p = 1/2` to `p = 1/5` (`9 q² / 50`), the `25/16` and `25/18` variance
ratios against `biasedThermalChannels` and `therm_part_s1003_directedThirdChannels`, and the
exclusion of the uncalibrated `mixedChannels` estimator at `q = 1/5` (`3/5`) from both the
de Picciotto `e/3` and Dolev `e/4` 1σ intervals. -/
theorem therm_part_s1007_fifth_channel_noise_step_and_thermal_ratio_matches_derived
    (q : ℝ) (hq : 0 < q) :
    windowNoise therm_part_s995_directedQuarterChannels q 1 -
      windowNoise therm_part_s1007_directedFifthChannels q 1 = 11 * q ^ 2 / 200 ∧
    windowNoise therm_part_s991_directedHalfChannels q 1 -
      windowNoise therm_part_s1007_directedFifthChannels q 1 = 9 * q ^ 2 / 50 ∧
    windowNoise biasedThermalChannels q 1 /
      windowNoise therm_part_s1007_directedFifthChannels q 1 = 25 / 16 ∧
    windowNoise therm_part_s1003_directedThirdChannels q 1 /
      windowNoise therm_part_s1007_directedFifthChannels q 1 = 25 / 18 ∧
    inferredCharge (windowNoise mixedChannels (1 / 5) 1)
      (current mixedChannels (1 / 5) 1) (1 / 2) = 3 / 5 ∧
    inferredCharge (windowNoise mixedChannels (1 / 5) 1)
      (current mixedChannels (1 / 5) 1) (1 / 2) ∉
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise mixedChannels (1 / 5) 1)
      (current mixedChannels (1 / 5) 1) (1 / 2) ∉
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hd12 := therm_part_s991_directed_vs_thermal_excess_variance_matches_derived q hq
  have hd13 := therm_part_s1003_conjugate_third_channels_noise_invariance_matches_derived q hq
  have hd14 := therm_part_s995_equal_current_thermal_excess_noise_matches_derived q hq
  have hd15 := therm_part_s1007_conjugate_fifth_channels_noise_invariance_matches_derived q hq
  have hbt := biased_thermal_charge q
  have hq_ne : q ≠ 0 := ne_of_gt hq
  have hm_q5 := (therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived
    (1 / 5) (by norm_num)).2.2.1
  have hm_35 : inferredCharge (windowNoise mixedChannels (1 / 5) 1)
      (current mixedChannels (1 / 5) 1) (1 / 2) = 3 / 5 := by
    linarith [hm_q5]
  refine ⟨?_, ?_, ?_, ?_, hm_35, ?_, ?_⟩
  · rw [hd14.2.2.1, hd15.2.2.2.1]; ring
  · rw [hd12.2.1, hd15.2.2.2.1]; ring
  · rw [hbt.2, hd15.2.2.2.1]
    field_simp [hq_ne]
    ring
  · rw [hd13.2.2.2.1, hd15.2.2.2.1]
    field_simp [hq_ne]
    ring
  · rw [hm_35]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hm_35]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- Compares the particle-hole conjugate directed ensembles at transmission `p = 1/6` and
`p = 5/6`: their currents `q/6` and `5q/6` sum to `q`, their finite-window partition noises
are identically `5 q² / 18`, and both estimators recover `q` (`1/3` and `1/4` inside the
de Picciotto and Dolev 1σ intervals). -/
theorem therm_part_s1011_sixths_matches_derived
    (q : ℝ) (hq : 0 < q) :
    let C16 : Unit → Channel := fun _ => directed (1 / 6) (by norm_num) (by norm_num)
    let C56 : Unit → Channel := fun _ => directed (5 / 6) (by norm_num) (by norm_num)
    current C16 q 1 = q / 6 ∧
    current C56 q 1 = 5 * q / 6 ∧
    current C16 q 1 + current C56 q 1 = q ∧
    windowNoise C16 q 1 = 5 * q ^ 2 / 18 ∧
    windowNoise C56 q 1 = windowNoise C16 q 1 ∧
    inferredCharge (windowNoise C16 q 1) (current C16 q 1) (1 / 6) = q ∧
    inferredCharge (windowNoise C56 q 1) (current C56 q 1) (5 / 6) = q ∧
    inferredCharge (windowNoise C16 (1 / 3) 1) (current C16 (1 / 3) 1) (1 / 6) ∈
      depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise C56 (1 / 4) 1) (current C56 (1 / 4) 1) (5 / 6) ∈
      dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  dsimp
  have hd16_cur : ∀ r : ℝ,
      current (fun _ : Unit => directed (1 / 6) (by norm_num) (by norm_num)) r 1 = r / 6 := by
    intro r
    rw [current_eq]
    norm_num [directed]
    ring
  have hd56_cur : ∀ r : ℝ,
      current (fun _ : Unit => directed (5 / 6) (by norm_num) (by norm_num)) r 1 = 5 * r / 6 := by
    intro r
    rw [current_eq]
    norm_num [directed]
    ring
  have hd16_noise : ∀ r : ℝ,
      windowNoise (fun _ : Unit => directed (1 / 6) (by norm_num) (by norm_num)) r 1 =
        5 * r ^ 2 / 18 := by
    intro r
    rw [windowNoise_eq]
    norm_num [directed]
    ring
  have hd56_noise : ∀ r : ℝ,
      windowNoise (fun _ : Unit => directed (5 / 6) (by norm_num) (by norm_num)) r 1 =
        5 * r ^ 2 / 18 := by
    intro r
    rw [windowNoise_eq]
    norm_num [directed]
    ring
  have hd16_est : ∀ r : ℝ, 0 < r →
      inferredCharge
        (windowNoise (fun _ : Unit => directed (1 / 6) (by norm_num) (by norm_num)) r 1)
        (current (fun _ : Unit => directed (1 / 6) (by norm_num) (by norm_num)) r 1)
        (1 / 6) = r := by
    intro r hr
    rw [hd16_cur r, hd16_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  have hd56_est : ∀ r : ℝ, 0 < r →
      inferredCharge
        (windowNoise (fun _ : Unit => directed (5 / 6) (by norm_num) (by norm_num)) r 1)
        (current (fun _ : Unit => directed (5 / 6) (by norm_num) (by norm_num)) r 1)
        (5 / 6) = r := by
    intro r hr
    rw [hd56_cur r, hd56_noise r]
    unfold inferredCharge
    have hr_ne : r ≠ 0 := ne_of_gt hr
    field_simp [hr_ne]
    ring
  refine ⟨hd16_cur q, hd56_cur q, ?_, hd16_noise q, ?_, hd16_est q hq, hd56_est q hq, ?_, ?_⟩
  · rw [hd16_cur q, hd56_cur q]; ring
  · rw [hd56_noise q, hd16_noise q]
  · rw [hd16_est (1 / 3) (by norm_num)]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hd56_est (1 / 4) (by norm_num)]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

/-- Establishes the directed partition-noise step from `p = 1/3` to `p = 1/5` (`28 q² / 225`),
the `25/16` and `75/64` variance ratios of `p = 1/2` and `p = 1/4` against `p = 1/5`, and
the exclusion of the uncalibrated `mixedChannels` estimator at `q = 1/6` (`1/2`) from both
the de Picciotto `e/3` and Dolev `e/4` 1σ intervals. -/
theorem therm_part_s1011_ratios_matches_derived
    (q : ℝ) (hq : 0 < q) :
    windowNoise therm_part_s1003_directedThirdChannels q 1 -
      windowNoise therm_part_s1007_directedFifthChannels q 1 = 28 * q ^ 2 / 225 ∧
    windowNoise therm_part_s991_directedHalfChannels q 1 /
      windowNoise therm_part_s1007_directedFifthChannels q 1 = 25 / 16 ∧
    windowNoise therm_part_s995_directedQuarterChannels q 1 /
      windowNoise therm_part_s1007_directedFifthChannels q 1 = 75 / 64 ∧
    inferredCharge (windowNoise mixedChannels (1 / 6) 1)
      (current mixedChannels (1 / 6) 1) (1 / 2) = 1 / 2 ∧
    inferredCharge (windowNoise mixedChannels (1 / 6) 1)
      (current mixedChannels (1 / 6) 1) (1 / 2) ∉
        depicciotto_1997_fqhe_quasiparticle_charge_third.interval ∧
    inferredCharge (windowNoise mixedChannels (1 / 6) 1)
      (current mixedChannels (1 / 6) 1) (1 / 2) ∉
        dolev_2008_fqhe_quasiparticle_charge_quarter.interval := by
  have hd12 := therm_part_s991_directed_vs_thermal_excess_variance_matches_derived q hq
  have hd13 := therm_part_s1003_conjugate_third_channels_noise_invariance_matches_derived q hq
  have hd14 := therm_part_s995_equal_current_thermal_excess_noise_matches_derived q hq
  have hd15 := therm_part_s1007_conjugate_fifth_channels_noise_invariance_matches_derived q hq
  have hq_ne : q ≠ 0 := ne_of_gt hq
  have hm_q6 := (therm_part_s991_mixed_channels_and_equilibrium_noise_matches_derived
    (1 / 6) (by norm_num)).2.2.1
  have hm_12 : inferredCharge (windowNoise mixedChannels (1 / 6) 1)
      (current mixedChannels (1 / 6) 1) (1 / 2) = 1 / 2 := by
    linarith [hm_q6]
  refine ⟨?_, ?_, ?_, hm_12, ?_, ?_⟩
  · rw [hd13.2.2.2.1, hd15.2.2.2.1]; ring
  · rw [hd12.2.1, hd15.2.2.2.1]
    field_simp [hq_ne]
    ring
  · rw [hd14.2.2.1, hd15.2.2.2.1]
    field_simp [hq_ne]
    ring
  · rw [hm_12]
    norm_num [Measurement.interval, depicciotto_1997_fqhe_quasiparticle_charge_third]
  · rw [hm_12]
    norm_num [Measurement.interval, dolev_2008_fqhe_quasiparticle_charge_quarter]

#check therm_part_s1007_directedFifthChannels
#check therm_part_s1007_directedFourFifthChannels
#check therm_part_s1007_conjugate_fifth_channels_noise_invariance_matches_derived
#check therm_part_s1007_fifth_channel_noise_step_and_thermal_ratio_matches_derived
#check therm_part_s1011_sixths_matches_derived
#check therm_part_s1011_ratios_matches_derived
assert_pure_kernel therm_part_s1007_conjugate_fifth_channels_noise_invariance_matches_derived
assert_pure_kernel therm_part_s1007_fifth_channel_noise_step_and_thermal_ratio_matches_derived
assert_pure_kernel therm_part_s1011_sixths_matches_derived
assert_pure_kernel therm_part_s1011_ratios_matches_derived

end PhysProof


