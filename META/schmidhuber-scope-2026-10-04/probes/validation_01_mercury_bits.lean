import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest
import PhysProof.Validation.CosmologyGravity.PrecisionGRTest

set_option autoImplicit false
namespace PhysProof.SchmidhuberScope

open PhysProof

/-- Newton's prediction for the ANOMALOUS residual is 0 (assumption of this scoping
    file: the residual is defined as observed minus Newtonian perturbation theory).
    It is not in the Park 2017 interval. -/
theorem newton_zero_not_mem_mercury_interval :
    (0 : ℝ) ∉ mercury_perihelion_residual.interval := by
  simp only [Measurement.interval, Set.mem_Icc, mercury_perihelion_residual]
  norm_num

/-- GR's derived prediction IS in the Park 2017 interval (restating the in-tree theorem
    as a membership). -/
theorem gr_mem_mercury_interval :
    (mercuryGRPrecession_arcsec_per_century : ℝ) ∈ mercury_perihelion_residual.interval := by
  have h := mercuryGRPrecession_matches_measured
  rw [abs_lt] at h
  simp only [Measurement.interval, Set.mem_Icc]
  constructor <;> linarith [h.1, h.2]

/-- Residual-magnitude ratio, two-sided: the Newtonian residual is between 2^15 and 2^16
    times the GR residual. Under ANY fixed-precision code whose length is
    log2(|residual|/precision) + const, the saving is strictly between 15 and 16 bits. -/
theorem mercury_residual_ratio_bracket :
    (2 : ℝ) ^ 15 * |(mercuryGRPrecession_arcsec_per_century : ℝ) -
        (mercury_perihelion_residual.value : ℝ)| <
      |(0 : ℝ) - (mercury_perihelion_residual.value : ℝ)| ∧
    |(0 : ℝ) - (mercury_perihelion_residual.value : ℝ)| <
      (2 : ℝ) ^ 16 * |(mercuryGRPrecession_arcsec_per_century : ℝ) -
        (mercury_perihelion_residual.value : ℝ)| := by
  have hval : (mercury_perihelion_residual.value : ℝ) = 429799 / 10000 :=
    mercury_perihelion_residual_value
  have hpos : (0 : ℝ) < (mercuryGRPrecession_arcsec_per_century : ℝ) - 429799 / 10000 := by
    unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
      mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
      speedOfLight_m_s julianCentury_days
    push_cast
    norm_num
  rw [hval, abs_of_pos hpos]
  have h0 : |(0 : ℝ) - 429799 / 10000| = 429799 / 10000 := by
    rw [zero_sub, abs_neg, abs_of_pos (by norm_num)]
  rw [h0]
  constructor <;>
    · unfold mercuryGRPrecession_arcsec_per_century sunGravParam_m3_s2
        mercurySemiMajorAxis_m mercuryEccentricity mercuryPeriod_days
        speedOfLight_m_s julianCentury_days
      push_cast
      norm_num

/-- Hulse-Taylor: Newtonian gravity predicts no orbital decay (ratio 0); GR predicts 1.
    Residual magnitudes: |0 - 0.9983| vs |1 - 0.9983| = 0.0017: ratio between 2^9 and 2^10. -/
theorem hulse_taylor_residual_ratio_bracket :
    (2 : ℝ) ^ 9 * |(1 : ℝ) - hulse_taylor_ratio.value| < |(0 : ℝ) - hulse_taylor_ratio.value| ∧
    |(0 : ℝ) - hulse_taylor_ratio.value| < (2 : ℝ) ^ 10 * |(1 : ℝ) - hulse_taylor_ratio.value| := by
  have hv : (hulse_taylor_ratio.value : ℝ) = 9983 / 10000 := hulse_taylor_ratio_value
  rw [hv]
  have h1 : |(1 : ℝ) - 9983 / 10000| = 17 / 10000 := by
    rw [abs_of_pos (by norm_num)]; norm_num
  have h0 : |(0 : ℝ) - 9983 / 10000| = 9983 / 10000 := by
    rw [zero_sub, abs_neg, abs_of_pos (by norm_num)]
  rw [h1, h0]
  constructor <;> norm_num

#print axioms mercury_residual_ratio_bracket
#print axioms hulse_taylor_residual_ratio_bracket
#print axioms newton_zero_not_mem_mercury_interval
#print axioms gr_mem_mercury_interval

end PhysProof.SchmidhuberScope
