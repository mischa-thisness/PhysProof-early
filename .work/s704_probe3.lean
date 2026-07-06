-- s704 scratch probe 3: tight MT falsifier at the derived pi/2 threshold
import PhysProof.Validation.QuantumSpeedLimitTest

set_option autoImplicit false

namespace PhysProof

theorem sub_mandelstam_tamm_evolution_falsified_tight_probe :
    ¬ (mandelstam_tamm_saturation_coefficient.consistentWith
        (Set.Iio mtSaturationCoefficient)) := by
  intro h
  have h0 : (0 : ℝ) ≤ (mandelstam_tamm_saturation_coefficient.uncertainty : ℝ) := by
    exact_mod_cast mandelstam_tamm_saturation_coefficient.uncertainty_nonneg
  have hedge : ((mandelstam_tamm_saturation_coefficient.value : ℝ) +
      (mandelstam_tamm_saturation_coefficient.uncertainty : ℝ)) ∈
      mandelstam_tamm_saturation_coefficient.interval := by
    unfold Measurement.interval
    rw [Set.mem_Icc]
    constructor <;> linarith
  have hin := h hedge
  rw [Set.mem_Iio] at hin
  have hsum : (mandelstam_tamm_saturation_coefficient.value : ℝ) +
      (mandelstam_tamm_saturation_coefficient.uncertainty : ℝ) = 15709 / 10000 := by
    simp [mandelstam_tamm_saturation_coefficient]
    norm_num
  rw [hsum] at hin
  have hband := mtSaturationCoefficient_mem_band
  rw [Set.mem_Icc] at hband
  linarith [hband.2]

theorem sub_mandelstam_tamm_evolution_falsified_rational_probe :
    ¬ (mandelstam_tamm_saturation_coefficient.consistentWith
        (Set.Iio ((15707 : ℝ) / 10000))) := by
  intro h
  have hin := h mandelstam_tamm_saturation_coefficient.value_mem_interval
  rw [Set.mem_Iio] at hin
  simp [mandelstam_tamm_saturation_coefficient] at hin
  norm_num at hin

end PhysProof
