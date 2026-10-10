/- @dashboard
id: hydrogen_2026_test
label: Hydrogen 2026 — experiment resolves the Rydberg approximation
phase: 10
difficulty: medium
blocks:
blockedBy: spectral_test
witness_level: intended
domain: particle_physics
desc: The 2026 hydrogen 2S–6P centroid and the stored 1S–2S interval cannot both fit any common pure inverse-square Rydberg scale. The universal 8/27 transition ratio is derived algebraically, and its predicted interval is disjoint from the new observation. Relativistic and QED corrections remain required; this does not refute quantum electrodynamics.
relevance: Uses precision data to expose the limits of a formal approximation, preserving a failed model comparison rather than widening its band.
diffRationale: Exact rational transition algebra and interval separation. The full precision-QED calculation is not in the repository.
-/

/- @experiment
- name: hydrogen_2s_6p_2026
  display_name: "Hydrogen 2S–6P centroid (Maisenbacher 2026)"
  lean_def: hydrogen_2s_6p_2026
  value: 730690248610790
  uncertainty: 480
  unit: "Hz"
  theory_bound: "(8/27) times the Matveev 2013 1S–2S interval"
  theory_bound_name: "Pure inverse-square spectrum with any common Rydberg scale"
  pass: false
  reference: "Maisenbacher et al., Nature (2026), Table 1; arXiv:2602.14980v1"
  doi: "10.1038/s41586-026-10124-3"
  year: 2026
  lab: "Max Planck Institute of Quantum Optics / collaborators"
  witness_level: intended
  note: "730690248610.79(48) kHz converted to Hz; combined statistical/systematic one-standard-deviation uncertainty. Failure is of the leading inverse-square approximation at this precision, not of QED. The paper's full Standard Model prediction is external, not proved here."
-/

/- NARRATIVE
The leading Coulomb spectrum fixes the ratio of the 2S–6P and 1S–2S
frequencies to 8/27, independently of the Rydberg scale, including any common
reduced-mass rescaling. The new centroid resolves corrections omitted by
that approximation. This module proves that no choice of the common scale
puts both transitions in their recorded intervals. Thus the data inform
the formal model by identifying a prediction that must be refined.
-/

/- PLAIN
A simple hydrogen formula predicts a fixed ratio between two spectral lines.
The newest measurement is precise enough to disagree with that ratio.
The proof records this disagreement and keeps the missing corrections visible.
confidence: 88
breaks: Rejecting the leading approximation does not reject the full theory, which includes relativistic, recoil, radiative and finite-size corrections.
-/

import PhysProof.Validation.ParticlePhysics.SpectralTest
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof

/-- Published fine-structure centroid; kHz converted to Hz exactly. -/
def hydrogen_2s_6p_2026 : Measurement where
  experimentName := "Maisenbacher 2026 hydrogen 2S–6P fine-structure centroid"
  source := "Maisenbacher et al., Nature (2026), Table 1; arXiv:2602.14980v1"
  doi := "10.1038/s41586-026-10124-3"
  year := 2026
  value := 730690248610790
  uncertainty := 480
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency

/-- The 2S–6P coefficient of the leading inverse-square spectrum is 2/9. -/
theorem rydbergTransition_2s_6p (R : ℚ) :
    rydbergTransition R 2 6 (by norm_num) (by norm_num) = R * 2 / 9 := by
  norm_num [rydbergTransition]
  ring

/-- The same scale cancels, without assuming a measured Rydberg constant. -/
theorem rydberg_two_transition_ratio (R : ℚ) :
    rydbergTransition R 2 6 (by norm_num) (by norm_num) =
      (8 / 27 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num) := by
  rw [rydbergTransition_2s_6p, rydbergTransition_1s_2s]
  ring

/-- Propagate the older measured interval through the derived ratio.
This is deterministic interval arithmetic; it assigns no joint confidence level. -/
noncomputable def hydrogenLeadingBand : Set ℝ :=
  Set.Icc ((8 / 27 : ℝ) * ((hydrogen_1s_2s.value : ℝ) - hydrogen_1s_2s.uncertainty))
    ((8 / 27 : ℝ) * ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty))

/-- Every common-scale prediction fitting the old interval enters this band. -/
theorem rydberg_scaled_prediction_in_band (R : ℚ)
    (h : (rydbergTransition R 1 2 (by norm_num) (by norm_num) : ℝ) ∈
      hydrogen_1s_2s.interval) :
    (rydbergTransition R 2 6 (by norm_num) (by norm_num) : ℝ) ∈ hydrogenLeadingBand := by
  rw [rydberg_two_transition_ratio]
  push_cast
  exact ⟨mul_le_mul_of_nonneg_left h.1 (by norm_num),
    mul_le_mul_of_nonneg_left h.2 (by norm_num)⟩

/-- The highest leading-order prediction is below the lowest new recorded value. -/
theorem hydrogen2026_intervals_separated :
    (8 / 27 : ℝ) * ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty) <
    (hydrogen_2s_6p_2026.value : ℝ) - hydrogen_2s_6p_2026.uncertainty := by
  norm_num [hydrogen_1s_2s, hydrogen_2s_6p_2026]

/-- No leading inverse-square spectrum fits both reported intervals. -/
theorem hydrogen2026_excludes_common_rydberg_scale :
    ∀ R : ℚ,
      (rydbergTransition R 1 2 (by norm_num) (by norm_num) : ℝ) ∈ hydrogen_1s_2s.interval →
      (rydbergTransition R 2 6 (by norm_num) (by norm_num) : ℝ) ∉ hydrogen_2s_6p_2026.interval := by
  intro R hfirst hsecond
  have hband := rydberg_scaled_prediction_in_band R hfirst
  exact (not_le_of_gt hydrogen2026_intervals_separated) (hsecond.1.trans hband.2)

/-- The exclusion also covers arbitrary real scales, not just the rational
parameters used by the existing `rydbergTransition` definition. -/
theorem hydrogen2026_excludes_real_scale :
    ∀ R : ℝ, R * 3 / 4 ∈ hydrogen_1s_2s.interval →
      R * 2 / 9 ∉ hydrogen_2s_6p_2026.interval := by
  intro R hfirst hsecond
  have hs := hydrogen2026_intervals_separated
  have hupper := hfirst.2
  have hlower := hsecond.1
  change R * 3 / 4 ≤ _ at hupper
  change _ ≤ R * 2 / 9 at hlower
  linarith

/-- Registered negative result: the new interval does not fit the leading band. -/
theorem hydrogen2026_refutes_leading_band :
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenLeadingBand := by
  intro h
  have hb := h hydrogen_2s_6p_2026.value_mem_interval
  norm_num [hydrogenLeadingBand, hydrogen_1s_2s, hydrogen_2s_6p_2026] at hb

def Hydrogen2026Certificate : Prop :=
  (∀ R : ℚ, rydbergTransition R 2 6 (by norm_num) (by norm_num) =
    (8 / 27 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
  (∀ R : ℚ,
    (rydbergTransition R 1 2 (by norm_num) (by norm_num) : ℝ) ∈ hydrogen_1s_2s.interval →
    (rydbergTransition R 2 6 (by norm_num) (by norm_num) : ℝ) ∉ hydrogen_2s_6p_2026.interval) ∧
  ∀ R : ℝ, R * 3 / 4 ∈ hydrogen_1s_2s.interval →
    R * 2 / 9 ∉ hydrogen_2s_6p_2026.interval

theorem hydrogen2026_certificate : Hydrogen2026Certificate :=
  ⟨rydberg_two_transition_ratio, hydrogen2026_excludes_common_rydberg_scale,
    hydrogen2026_excludes_real_scale⟩

#check hydrogen_2s_6p_2026
#check hydrogen2026_certificate

-- The model is inhabited and the first transition can fit exactly; rejection
-- comes from the second transition, not impossible premises.
example : rydbergTransition (hydrogen_1s_2s.value * 4 / 3) 1 2
    (by norm_num) (by norm_num) = hydrogen_1s_2s.value := by
  rw [rydbergTransition_1s_2s]
  ring

assert_no_sorry hydrogen2026_certificate
assert_pure_kernel hydrogen2026_certificate
assert_pure_kernel hydrogen2026_refutes_leading_band

end PhysProof
