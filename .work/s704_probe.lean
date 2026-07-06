-- s704 scratch probe: Berut kT->kT ln 2 encoding lock + Awareness A2 witness lock
import PhysProof.Validation.LandauerTest
import PhysProof.Validation.AwarenessTest
import Mathlib.Analysis.Complex.ExponentialBounds

set_option autoImplicit false

namespace PhysProof

-- Probe 1: the Berut conversion lock
theorem berut_encoding_matches_derived_probe :
    |(71 / 100 : ℝ) / Real.log 2 - (landauer_erasure_berut.value : ℝ)| < 1 / 200 ∧
    |(5 / 100 : ℝ) / Real.log 2 - (landauer_erasure_berut.uncertainty : ℝ)| < 1 / 200 := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hpos : (0 : ℝ) < Real.log 2 := lt_trans (by norm_num) hl
  constructor
  · rw [abs_lt]
    constructor
    · rw [lt_sub_iff_add_lt, lt_div_iff₀ hpos]
      simp only [landauer_erasure_berut]
      push_cast
      nlinarith
    · rw [sub_lt_iff_lt_add, div_lt_iff₀ hpos]
      simp only [landauer_erasure_berut]
      push_cast
      nlinarith
  · rw [abs_lt]
    constructor
    · rw [lt_sub_iff_add_lt, lt_div_iff₀ hpos]
      simp only [landauer_erasure_berut]
      push_cast
      nlinarith
    · rw [sub_lt_iff_lt_add, div_lt_iff₀ hpos]
      simp only [landauer_erasure_berut]
      push_cast
      nlinarith

-- Probe 2: the A2 witness-drift lock
theorem awareness_A2_matches_witness_probe :
    ((awareness_A2_temperature.value : ℚ) : ℝ) = Awareness.siliconSubstrate.temperature := by
  norm_num [awareness_A2_temperature, Awareness.siliconSubstrate]

-- Probe 3 (falsifiability sanity, NOT for the real file):
-- the s647 slip value 0.71 must FAIL the lock — the negation proves.
example :
    ¬ (|(71 / 100 : ℝ) / Real.log 2 - (71 / 100 : ℝ)| < 1 / 200) := by
  have hu := Real.log_two_lt_d9
  have hl := Real.log_two_gt_d9
  have hpos : (0 : ℝ) < Real.log 2 := lt_trans (by norm_num) hl
  intro h
  rw [abs_lt] at h
  obtain ⟨-, h2⟩ := h
  rw [sub_lt_iff_lt_add, div_lt_iff₀ hpos] at h2
  nlinarith

end PhysProof
