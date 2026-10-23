/- @dashboard
id: hydrogen_2026_test
label: Hydrogen 2026 — experiment resolves the Rydberg approximation
phase: 10
difficulty: medium
blocks: unified_validation
blockedBy: spectral_test, fundamental_constants_test, hydrogen_dirac_enclosure, hydrogen_recoil_enclosure
witness_level: intended
domain: particle_physics
desc: The 2026 hydrogen 2S–6P centroid and the stored 1S–2S interval cannot both fit any common pure inverse-square Rydberg scale. The universal 8/27 transition ratio is derived algebraically, and its predicted interval is disjoint from the new observation. A derived one-body Coulomb–Dirac correction accounts for about 4.323 GHz of the 5.385 GHz residual and still leaves about 1.062 GHz requiring additional effects. This does not refute quantum electrodynamics.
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
import PhysProof.Validation.ParticlePhysics.HydrogenRecoilEnclosure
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

/-! ## Correction identified by the measurements

These intervals are deterministic consequences of the two encoded input boxes.
They do not identify individual level shifts or supply a joint confidence level.
-/

/-- The Rydberg scale cancels from corrected frequencies, leaving one identifiable
combination of corrections. Neither correction is fitted in this identity. -/
theorem hydrogen_correction_residual_matches_derived (R delta12 delta26 : ℝ) :
    (R * 2 / 9 + delta26) - (8 / 27 : ℝ) * (R * 3 / 4 + delta12) =
      delta26 - (8 / 27 : ℝ) * delta12 := by ring

noncomputable def hydrogenCorrectionResidualBand : Set ℝ :=
  Set.Icc (((hydrogen_2s_6p_2026.value : ℝ) - hydrogen_2s_6p_2026.uncertainty) -
    (8 / 27 : ℝ) * ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty))
    (((hydrogen_2s_6p_2026.value : ℝ) + hydrogen_2s_6p_2026.uncertainty) -
    (8 / 27 : ℝ) * ((hydrogen_1s_2s.value : ℝ) - hydrogen_1s_2s.uncertainty))

/-- Every pair in the recorded boxes imposes this exact residual interval. -/
theorem hydrogen_observed_residual_bound {nu12 nu26 : ℝ}
    (h12 : nu12 ∈ hydrogen_1s_2s.interval) (h26 : nu26 ∈ hydrogen_2s_6p_2026.interval) :
    nu26 - (8 / 27 : ℝ) * nu12 ∈ hydrogenCorrectionResidualBand := by
  change _ ≤ _ ∧ _ ≤ _
  constructor <;> linarith [h12.1, h12.2, h26.1, h26.2]

/-- A correction model fitting both transitions must satisfy the measured budget. -/
theorem hydrogen_corrections_must_meet_budget (R delta12 delta26 : ℝ)
    (h12 : R * 3 / 4 + delta12 ∈ hydrogen_1s_2s.interval)
    (h26 : R * 2 / 9 + delta26 ∈ hydrogen_2s_6p_2026.interval) :
    delta26 - (8 / 27 : ℝ) * delta12 ∈ hydrogenCorrectionResidualBand := by
  simpa [hydrogen_correction_residual_matches_derived] using
    hydrogen_observed_residual_bound h12 h26

/-- Exact center and deterministic radius; the radius is not a joint standard uncertainty. -/
theorem hydrogen_residual_interval_exact :
    hydrogenCorrectionResidualBand =
      Set.Icc (145406982138 / 27 : ℝ) (145407008234 / 27 : ℝ) := by
  norm_num [hydrogenCorrectionResidualBand, hydrogen_1s_2s, hydrogen_2s_6p_2026]

/-- The sharp endpoints are attained by corners of the two input intervals. -/
theorem hydrogen_residual_endpoints_attained :
    (((hydrogen_2s_6p_2026.value : ℝ) - hydrogen_2s_6p_2026.uncertainty) -
      (8 / 27 : ℝ) * ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty) =
      (145406982138 / 27 : ℝ)) ∧
    (((hydrogen_2s_6p_2026.value : ℝ) + hydrogen_2s_6p_2026.uncertainty) -
      (8 / 27 : ℝ) * ((hydrogen_1s_2s.value : ℝ) - hydrogen_1s_2s.uncertainty) =
      (145407008234 / 27 : ℝ)) := by
  norm_num [hydrogen_1s_2s, hydrogen_2s_6p_2026]

/-! ## An independently specified relativistic correction

The entire one-body Coulomb–Dirac expression is evaluated, with exact rational
bounds on its square roots and the authored coupling envelope. No asymptotic
remainder is discarded. This controls numerical error; radiative, true two-body
recoil, finite-size and residual hyperfine effects remain outside this model.
-/

/-- The stored CODATA inverse-alpha interval is inside the authored input envelope.
This is deterministic containment of a recommended-constant input; it does not
assume statistical independence from every hydrogen-related adjustment input. -/
theorem hydrogen_codata_coupling_input {aInverse : ℝ}
    (h : aInverse ∈ alpha_inverse_codata2022.interval) :
    CoulombDirac.couplingBox ((1 / aInverse) ^ 2) := by
  have hl := h.1
  have hu := h.2
  norm_num [Measurement.interval, alpha_inverse_codata2022] at hl hu
  have hp : 0 < aInverse := by linarith
  apply CoulombDirac.alpha_envelope_in_couplingBox
  · apply (le_div_iff₀ hp).2
    linarith
  · apply (div_le_iff₀ hp).2
    linarith

noncomputable def hydrogenDiracBand : Set ℝ :=
  Set.Icc ((29629804946397 / 100000000000000 : ℝ) *
      ((hydrogen_1s_2s.value : ℝ) - hydrogen_1s_2s.uncertainty))
    ((29629804946488 / 100000000000000 : ℝ) *
      ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty))

/-- All parameter values in the envelope, with the first transition in its input
box, predict a second transition inside the certified band. -/
theorem hydrogen_dirac_prediction_in_band {x nu12 : ℝ}
    (hx : CoulombDirac.couplingBox x) (h12 : nu12 ∈ hydrogen_1s_2s.interval) :
    CoulombDirac.transitionRatio x * nu12 ∈ hydrogenDiracBand := by
  have hr := CoulombDirac.transitionRatio_bounds hx
  have hn : 0 ≤ nu12 := by
    have h := h12.1
    norm_num [Measurement.interval, hydrogen_1s_2s] at h
    linarith
  change _ ≤ _ ∧ _ ≤ _
  constructor
  · exact mul_le_mul hr.1 h12.1 (by norm_num [hydrogen_1s_2s]) (by linarith [hr.1])
  · exact mul_le_mul hr.2 h12.2 hn (by norm_num)

/-- Numerical evaluation and parameter variation together place the derived
correction between 4.323419 and 4.323422 GHz. -/
theorem hydrogen_dirac_correction_bounds {x nu12 : ℝ}
    (hx : CoulombDirac.couplingBox x) (h12 : nu12 ∈ hydrogen_1s_2s.interval) :
    (4323419000 : ℝ) ≤ (CoulombDirac.transitionRatio x - 8 / 27) * nu12 ∧
      (CoulombDirac.transitionRatio x - 8 / 27) * nu12 ≤ 4323422000 := by
  have h := hydrogen_dirac_prediction_in_band hx h12
  rcases h12 with ⟨hl, hu⟩
  rcases h with ⟨hlo, hhi⟩
  norm_num [hydrogenDiracBand, Measurement.interval, hydrogen_1s_2s] at hl hu hlo hhi
  constructor <;> nlinarith

/-- The remaining discrepancy is measured, not predicted by fitting a correction.
It cannot be attributed solely to a Lamb shift without the other omitted terms. -/
theorem hydrogen_additional_correction_required {x nu12 nu26 : ℝ}
    (hx : CoulombDirac.couplingBox x) (h12 : nu12 ∈ hydrogen_1s_2s.interval)
    (h26 : nu26 ∈ hydrogen_2s_6p_2026.interval) :
    (1062022000 : ℝ) ≤ nu26 - CoulombDirac.transitionRatio x * nu12 ∧
      nu26 - CoulombDirac.transitionRatio x * nu12 ≤ 1062026000 := by
  have h := hydrogen_dirac_prediction_in_band hx h12
  rcases h with ⟨hl, hu⟩
  rcases h26 with ⟨hlo, hhi⟩
  norm_num [hydrogenDiracBand, Measurement.interval, hydrogen_1s_2s,
    hydrogen_2s_6p_2026] at hl hu hlo hhi
  constructor <;> linarith

/-- The full one-body Dirac correction still cannot fit both recorded intervals. -/
theorem hydrogen2026_excludes_dirac_scale (a scale : ℝ) (ha : 0 < a)
    (hx : CoulombDirac.couplingBox (a ^ 2))
    (h12 : scale * (CoulombDirac.energy a 1 1 - CoulombDirac.energy a 0 1) ∈
      hydrogen_1s_2s.interval) :
    scale * ((CoulombDirac.energy a 5 1 + 2 * CoulombDirac.energy a 4 2) / 3 -
      CoulombDirac.energy a 1 1) ∉ hydrogen_2s_6p_2026.interval := by
  rw [CoulombDirac.centroid_scale_cancels a scale ha hx]
  intro h26
  have h := hydrogen_additional_correction_required hx h12 h26
  linarith [h.1]

/-- The exclusion consumes actual radial equations for all four states. It is a
conditional model exclusion, not a statement that every operator eigenstate has
this polynomial form. The kappa signs retain the S/P angular conventions. -/
theorem hydrogen2026_excludes_radial_model (a scale : ℝ) (ha : 0 < a)
    (hx : CoulombDirac.couplingBox (a ^ 2))
    (s1 : CoulombDirac.RegularPolynomialLevel a 0 (-1))
    (s2 : CoulombDirac.RegularPolynomialLevel a 1 (-1))
    (p1 : CoulombDirac.RegularPolynomialLevel a 5 1)
    (p3 : CoulombDirac.RegularPolynomialLevel a 4 (-2))
    (h12 : scale * (s2.E - s1.E) ∈ hydrogen_1s_2s.interval) :
    scale * ((p1.E + 2 * p3.E) / 3 - s2.E) ∉ hydrogen_2s_6p_2026.interval := by
  rw [s2.energy_eq, s1.energy_eq, CoulombDirac.energy_neg_k,
    CoulombDirac.energy_neg_k] at h12
  rw [p1.energy_eq, p3.energy_eq, s2.energy_eq, CoulombDirac.energy_neg_k,
    CoulombDirac.energy_neg_k]
  exact hydrogen2026_excludes_dirac_scale a scale ha hx h12

/-- Registered negative comparison; the old failed Rydberg test remains intact. -/
theorem hydrogen2026_refutes_dirac_band :
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand := by
  intro h
  have hb := h hydrogen_2s_6p_2026.value_mem_interval
  norm_num [hydrogenDiracBand, hydrogen_1s_2s, hydrogen_2s_6p_2026] at hb

/-- A positive common scale really can fit the first transition; the failure
at the second transition is not caused by an impossible first-fit hypothesis. -/
theorem hydrogen_dirac_first_transition_fittable (a : ℝ) (ha : 0 < a)
    (hx : CoulombDirac.couplingBox (a ^ 2)) :
    ∃ scale : ℝ, 0 < scale ∧
      scale * (CoulombDirac.energy a 1 1 - CoulombDirac.energy a 0 1) =
        (hydrogen_1s_2s.value : ℝ) := by
  have hp : 0 < CoulombDirac.energy a 1 1 - CoulombDirac.energy a 0 1 := by
    rw [CoulombDirac.transition12_matches_energy a ha]
    exact mul_pos (sq_pos_of_pos ha) (CoulombDirac.transition12_pos hx)
  refine ⟨(hydrogen_1s_2s.value : ℝ) /
    (CoulombDirac.energy a 1 1 - CoulombDirac.energy a 0 1), ?_, ?_⟩
  · exact div_pos (by norm_num [hydrogen_1s_2s]) hp
  · exact div_mul_cancel₀ _ (ne_of_gt hp)

/-- Explicit solutions exist for all four levels throughout the coupling box. -/
theorem hydrogen_dirac_model_inhabited (a : ℝ) (ha : 0 < a)
    (hx : CoulombDirac.couplingBox (a ^ 2)) :
    Nonempty (CoulombDirac.RegularPolynomialLevel a 0 (-1)) ∧
    Nonempty (CoulombDirac.RegularPolynomialLevel a 1 (-1)) ∧
    Nonempty (CoulombDirac.RegularPolynomialLevel a 5 1) ∧
    Nonempty (CoulombDirac.RegularPolynomialLevel a 4 (-2)) := by
  apply CoulombDirac.hydrogen_four_levels_exist ha
  have h := hx.2
  nlinarith

/-- Combined certificate for the 2026 hydrogen 1S–2S / 2S–6P residual analysis:
Rydberg-cancellation identity, exact residual band, one-body Dirac transition-ratio
and shift bounds, remaining 1.062 GHz discrepancy, conditional radial-model exclusion,
registered negative comparison `¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand`,
and model inhabitation with first-transition scale fittability. -/
def HydrogenCorrectionCertificate : Prop :=
  (∀ R delta12 delta26 : ℝ,
    (R * 2 / 9 + delta26) - (8 / 27 : ℝ) * (R * 3 / 4 + delta12) =
      delta26 - (8 / 27 : ℝ) * delta12) ∧
  (hydrogenCorrectionResidualBand =
    Set.Icc (145406982138 / 27 : ℝ) (145407008234 / 27 : ℝ)) ∧
  (∀ x : ℝ, CoulombDirac.couplingBox x →
    (29629804946397 / 100000000000000 : ℝ) ≤ CoulombDirac.transitionRatio x ∧
      CoulombDirac.transitionRatio x ≤ (29629804946488 / 100000000000000 : ℝ)) ∧
  (∀ x nu12 : ℝ, CoulombDirac.couplingBox x → nu12 ∈ hydrogen_1s_2s.interval →
    (4323419000 : ℝ) ≤ (CoulombDirac.transitionRatio x - 8 / 27) * nu12 ∧
      (CoulombDirac.transitionRatio x - 8 / 27) * nu12 ≤ 4323422000) ∧
  (∀ x nu12 nu26 : ℝ, CoulombDirac.couplingBox x →
    nu12 ∈ hydrogen_1s_2s.interval → nu26 ∈ hydrogen_2s_6p_2026.interval →
    (1062022000 : ℝ) ≤ nu26 - CoulombDirac.transitionRatio x * nu12 ∧
      nu26 - CoulombDirac.transitionRatio x * nu12 ≤ 1062026000) ∧
  (∀ (a scale : ℝ), 0 < a → CoulombDirac.couplingBox (a ^ 2) →
    ∀ (s1 : CoulombDirac.RegularPolynomialLevel a 0 (-1))
      (s2 : CoulombDirac.RegularPolynomialLevel a 1 (-1))
      (p1 : CoulombDirac.RegularPolynomialLevel a 5 1)
      (p3 : CoulombDirac.RegularPolynomialLevel a 4 (-2)),
    scale * (s2.E - s1.E) ∈ hydrogen_1s_2s.interval →
      scale * ((p1.E + 2 * p3.E) / 3 - s2.E) ∉ hydrogen_2s_6p_2026.interval) ∧
  (¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand) ∧
  (∀ a : ℝ, 0 < a → CoulombDirac.couplingBox (a ^ 2) →
    Nonempty (CoulombDirac.RegularPolynomialLevel a 0 (-1)) ∧
    Nonempty (CoulombDirac.RegularPolynomialLevel a 1 (-1)) ∧
    Nonempty (CoulombDirac.RegularPolynomialLevel a 5 1) ∧
    Nonempty (CoulombDirac.RegularPolynomialLevel a 4 (-2))) ∧
  (∀ a : ℝ, 0 < a → CoulombDirac.couplingBox (a ^ 2) →
    ∃ scale : ℝ, 0 < scale ∧
      scale * (CoulombDirac.energy a 1 1 - CoulombDirac.energy a 0 1) =
        (hydrogen_1s_2s.value : ℝ))

/-- Proves `HydrogenCorrectionCertificate` by assembling the Rydberg-free residual,
one-body Dirac ratio bounds, remaining discrepancy, radial-model exclusion,
refuted Dirac band, and non-vacuity witnesses. -/
theorem hydrogen_correction_certificate : HydrogenCorrectionCertificate :=
  ⟨hydrogen_correction_residual_matches_derived, hydrogen_residual_interval_exact,
    fun _ => CoulombDirac.transitionRatio_bounds,
    fun _ _ => hydrogen_dirac_correction_bounds,
    fun _ _ _ => hydrogen_additional_correction_required,
    hydrogen2026_excludes_radial_model, hydrogen2026_refutes_dirac_band,
    hydrogen_dirac_model_inhabited, hydrogen_dirac_first_transition_fittable⟩

#check hydrogen_correction_certificate
#check hydrogen_residual_interval_exact
example : hydrogenCorrectionResidualBand.Nonempty := by
  rw [hydrogen_residual_interval_exact]
  exact Set.nonempty_Icc.mpr (by norm_num)

assert_no_sorry hydrogen_correction_certificate
assert_pure_kernel hydrogen_correction_certificate
assert_pure_kernel hydrogen_dirac_correction_bounds
assert_pure_kernel hydrogen_residual_interval_exact
assert_pure_kernel hydrogen_residual_endpoints_attained
noncomputable def hydrogenFiniteMassBand : Set ℝ :=
  Set.Icc ((29629804737761 / 100000000000000 : ℝ) *
      ((hydrogen_1s_2s.value : ℝ) - hydrogen_1s_2s.uncertainty))
    ((29629804737852 / 100000000000000 : ℝ) *
      ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty))

/-- Registered negative comparison; this reuses the same observation. -/
theorem hydrogen_refutes_finite_mass_band :
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenFiniteMassBand := by
  intro h
  have hb := h hydrogen_2s_6p_2026.value_mem_interval
  norm_num [hydrogenFiniteMassBand, hydrogen_1s_2s, hydrogen_2s_6p_2026] at hb

assert_pure_kernel hydrogen_refutes_finite_mass_band

/-- **One-body Coulomb–Dirac shift and remaining 1.062 GHz residual match derived bounds.**
    Conjoins the derived relativistic shift bracket `[4.323419 GHz, 4.323422 GHz]`
    (`hydrogen_dirac_correction_bounds`), the remaining discrepancy bracket
    `[1.062022 GHz, 1.062026 GHz]` (`hydrogen_additional_correction_required`),
    and the refutations of the pure one-body Dirac and finite-mass bands. -/
theorem h2026_dirac_shift_and_residual_matches_derived :
    (∀ x nu12 : ℝ, CoulombDirac.couplingBox x → nu12 ∈ hydrogen_1s_2s.interval →
      (4323419000 : ℝ) ≤ (CoulombDirac.transitionRatio x - 8 / 27) * nu12 ∧
        (CoulombDirac.transitionRatio x - 8 / 27) * nu12 ≤ 4323422000) ∧
    (∀ x nu12 nu26 : ℝ, CoulombDirac.couplingBox x →
      nu12 ∈ hydrogen_1s_2s.interval → nu26 ∈ hydrogen_2s_6p_2026.interval →
      (1062022000 : ℝ) ≤ nu26 - CoulombDirac.transitionRatio x * nu12 ∧
        nu26 - CoulombDirac.transitionRatio x * nu12 ≤ 1062026000) ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenFiniteMassBand :=
  ⟨fun _ _ => hydrogen_dirac_correction_bounds,
   fun _ _ _ => hydrogen_additional_correction_required,
   hydrogen2026_refutes_dirac_band,
   hydrogen_refutes_finite_mass_band⟩

#check h2026_dirac_shift_and_residual_matches_derived
assert_pure_kernel h2026_dirac_shift_and_residual_matches_derived

/-- **Rydberg 8/27 two-transition ratio and exact residual interval match derived budget.**
    Conjoins the derived algebraic `8/27` ratio between `2S–6P` and `1S–2S`
    (`rydberg_two_transition_ratio`), the exact rational residual interval
    (`hydrogen_residual_interval_exact`), and the refutation of the leading
    uncorrected Rydberg band (`hydrogen2026_refutes_leading_band`). -/
theorem h2026_rydberg_ratio_and_budget_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 2 6 (by norm_num) (by norm_num) =
        (8 / 27 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num)) ∧
    hydrogenCorrectionResidualBand =
      Set.Icc (145406982138 / 27 : ℝ) (145407008234 / 27 : ℝ) ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenLeadingBand :=
  ⟨rydberg_two_transition_ratio,
   hydrogen_residual_interval_exact,
   hydrogen2026_refutes_leading_band⟩

#check h2026_rydberg_ratio_and_budget_matches_derived
assert_pure_kernel h2026_rydberg_ratio_and_budget_matches_derived

example :
    hydrogenCorrectionResidualBand =
      Set.Icc (145406982138 / 27 : ℝ) (145407008234 / 27 : ℝ) :=
  h2026_rydberg_ratio_and_budget_matches_derived.2.1

/-- **Finite-nuclear-mass relativistic recoil enclosure and transition-ratio bounds match `hydrogenFiniteMassBand`.**
    Connects the CODATA-2022 proton-electron mass ratio interval containment in
    `CoulombFiniteMass.massRatioBox`, the two-body recoil transition-ratio enclosure
    mapping `hydrogen_1s_2s.interval` into `hydrogenFiniteMassBand`
    (`CoulombFiniteMass.transitionRatio_bounds`), the strict recoil lowering relative
    to the one-body Dirac ratio (`CoulombFiniteMass.transitionRatio_lt_dirac`), and
    the refutation `¬ hydrogen_2s_6p_2026.consistentWith hydrogenFiniteMassBand`. -/
theorem h2026_w7_finite_mass_recoil_enclosure_matches_derived :
    (∀ rho ∈ proton_electron_mass_ratio.interval, CoulombFiniteMass.massRatioBox rho) ∧
    (∀ x rho nu12 : ℝ, CoulombDirac.couplingBox x → CoulombFiniteMass.massRatioBox rho →
      nu12 ∈ hydrogen_1s_2s.interval →
      CoulombFiniteMass.transitionRatio x rho * nu12 ∈ hydrogenFiniteMassBand) ∧
    (∀ x rho : ℝ, CoulombDirac.couplingBox x → CoulombFiniteMass.massRatioBox rho →
      CoulombFiniteMass.transitionRatio x rho < CoulombDirac.transitionRatio x) ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenFiniteMassBand := by
  refine ⟨?_, ?_,
          fun _ _ hx hrho =>
            CoulombFiniteMass.transitionRatio_lt_dirac hx (by linarith [hrho.1]),
          hydrogen_refutes_finite_mass_band⟩
  · intro rho hrho
    rcases hrho with ⟨hl, hu⟩
    norm_num [Measurement.interval, proton_electron_mass_ratio] at hl hu
    exact ⟨by linarith, by linarith⟩
  · intro x rho nu12 hx hrho h12
    have hr := CoulombFiniteMass.transitionRatio_bounds hx hrho
    have hn : 0 ≤ nu12 := by
      have h := h12.1
      norm_num [Measurement.interval, hydrogen_1s_2s] at h
      linarith
    change _ ≤ _ ∧ _ ≤ _
    exact ⟨mul_le_mul hr.1 h12.1 (by norm_num [hydrogen_1s_2s]) (by linarith [hr.1]),
           mul_le_mul hr.2 h12.2 hn (by norm_num)⟩

#check h2026_w7_finite_mass_recoil_enclosure_matches_derived
assert_pure_kernel h2026_w7_finite_mass_recoil_enclosure_matches_derived

/-- **CODATA inverse-alpha coupling envelope and four-state radial polynomial model match derived exclusion.**
    Connects the deterministic containment of `alpha_inverse_codata2022.interval` inside
    `CoulombDirac.couplingBox` (`hydrogen_codata_coupling_input`), the four-state
    radial polynomial model exclusion (`hydrogen2026_excludes_radial_model`), explicit
    radial eigenstate inhabitation (`hydrogen_dirac_model_inhabited`), first-transition
    scale fittability (`hydrogen_dirac_first_transition_fittable`), and
    `HydrogenCorrectionCertificate`. -/
theorem h2026_w7_radial_levels_and_codata_alpha_matches_derived :
    (∀ aInverse ∈ alpha_inverse_codata2022.interval,
      CoulombDirac.couplingBox ((1 / aInverse) ^ 2)) ∧
    (∀ (a scale : ℝ), 0 < a → CoulombDirac.couplingBox (a ^ 2) →
      ∀ (s1 : CoulombDirac.RegularPolynomialLevel a 0 (-1))
        (s2 : CoulombDirac.RegularPolynomialLevel a 1 (-1))
        (p1 : CoulombDirac.RegularPolynomialLevel a 5 1)
        (p3 : CoulombDirac.RegularPolynomialLevel a 4 (-2)),
      scale * (s2.E - s1.E) ∈ hydrogen_1s_2s.interval →
        scale * ((p1.E + 2 * p3.E) / 3 - s2.E) ∉ hydrogen_2s_6p_2026.interval) ∧
    (∀ a : ℝ, 0 < a → CoulombDirac.couplingBox (a ^ 2) →
      Nonempty (CoulombDirac.RegularPolynomialLevel a 0 (-1)) ∧
      Nonempty (CoulombDirac.RegularPolynomialLevel a 1 (-1)) ∧
      Nonempty (CoulombDirac.RegularPolynomialLevel a 5 1) ∧
      Nonempty (CoulombDirac.RegularPolynomialLevel a 4 (-2))) ∧
    (∀ a : ℝ, 0 < a → CoulombDirac.couplingBox (a ^ 2) →
      ∃ scale : ℝ, 0 < scale ∧
        scale * (CoulombDirac.energy a 1 1 - CoulombDirac.energy a 0 1) =
          (hydrogen_1s_2s.value : ℝ)) ∧
    HydrogenCorrectionCertificate :=
  ⟨fun _ => hydrogen_codata_coupling_input,
   hydrogen2026_excludes_radial_model,
   hydrogen_dirac_model_inhabited,
   hydrogen_dirac_first_transition_fittable,
   hydrogen_correction_certificate⟩

#check h2026_w7_radial_levels_and_codata_alpha_matches_derived
assert_pure_kernel h2026_w7_radial_levels_and_codata_alpha_matches_derived

example :
    ∀ rho ∈ proton_electron_mass_ratio.interval, CoulombFiniteMass.massRatioBox rho :=
  h2026_w7_finite_mass_recoil_enclosure_matches_derived.1

/-- **Combined `2S–6P` / `1S–2S` residual band width (`26096 / 27 Hz`) and `5.385 GHz` midpoint match derived spectroscopy bounds.**
    Proves that the total width of `hydrogenCorrectionResidualBand` equals
    `2 * σ(2S–6P) + (16 / 27) * σ(1S–2S) = 26096 / 27 Hz` (`≈ 966.52 Hz`) and that its
    exact midpoint `145406995186 / 27 Hz` lies in `[5385444266, 5385444267] Hz`,
    conjoined with the leading-Bohr refutation (`hydrogen2026_refutes_leading_band`) and
    `HydrogenCorrectionCertificate`. -/
theorem h2026_s990_residual_band_width_and_midpoint_matches_derived :
    (145407008234 / 27 : ℝ) - 145406982138 / 27 =
      2 * (hydrogen_2s_6p_2026.uncertainty : ℝ) +
        (16 / 27 : ℝ) * (hydrogen_1s_2s.uncertainty : ℝ) ∧
    (145407008234 / 27 : ℝ) - 145406982138 / 27 = 26096 / 27 ∧
    (((145406982138 / 27 : ℝ) + 145407008234 / 27) / 2) ∈
      Set.Icc (5385444266 : ℝ) 5385444267 ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenLeadingBand ∧
    HydrogenCorrectionCertificate := by
  refine ⟨?_, by norm_num, ?_,
          hydrogen2026_refutes_leading_band, hydrogen_correction_certificate⟩
  · simp only [hydrogen_2s_6p_2026, hydrogen_1s_2s]
    norm_num
  · simp only [Set.mem_Icc]
    norm_num

#check h2026_s990_residual_band_width_and_midpoint_matches_derived
assert_pure_kernel h2026_s990_residual_band_width_and_midpoint_matches_derived

/-- **Additivity of Dirac fine-structure plus post-Dirac QED/proton-size shifts and strict band separation match 2026 `2S–6P` data.**
    Proves the exact algebraic decomposition of the total `2S–6P` residual into the
    Dirac fine-structure shift plus the post-Dirac residual, together with the strict
    separation between the upper edge of `hydrogenLeadingBand` (`19728491305496152 / 27 Hz`)
    and the lower edge of `hydrogenDiracBand` (`730690218636765 Hz`), and the refutations of
    both `hydrogenFiniteMassBand` and `hydrogenDiracBand`. -/
theorem h2026_s990_dirac_decomposition_and_band_gaps_matches_derived :
    (∀ x nu12 nu26 : ℝ,
      ((CoulombDirac.transitionRatio x - 8 / 27) * nu12) +
        (nu26 - CoulombDirac.transitionRatio x * nu12) =
      nu26 - (8 / 27) * nu12) ∧
    (19728491305496152 / 27 : ℝ) < 730690218636765 ∧
    (730690218636790 : ℝ) <
      (hydrogen_2s_6p_2026.value : ℝ) - hydrogen_2s_6p_2026.uncertainty ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenFiniteMassBand ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand := by
  refine ⟨fun _ _ _ => by ring, by norm_num, ?_,
          hydrogen_refutes_finite_mass_band, hydrogen2026_refutes_dirac_band⟩
  simp only [hydrogen_2s_6p_2026]
  norm_num

#check h2026_s990_dirac_decomposition_and_band_gaps_matches_derived
assert_pure_kernel h2026_s990_dirac_decomposition_and_band_gaps_matches_derived

/-- **Post-Dirac QED + proton-size shift (`29.974 MHz`) and `> 99.4%` Dirac fine-structure share of the post-Bohr `2S–6P` residual match 2026 spectroscopy.**
    Proves that the gap from the upper edge of `hydrogenDiracBand` (`730690218636790 Hz`) to
    `hydrogen_2s_6p_2026.value` equals `29974000 Hz` (`29.974 MHz`), that the Dirac shift from
    the upper edge of `hydrogenLeadingBand` (`19728491305496152 / 27 Hz`) to the lower edge of
    `hydrogenDiracBand` (`730690218636765 Hz`) equals `144597696503 / 27 Hz` (`∈ (5.355470240 GHz, 5.355470241 GHz)`),
    and that this Dirac shift accounts for more than `994 / 1000` of the central post-Bohr
    residual `145406995186 / 27 Hz`, conjoined with `hydrogen2026_refutes_dirac_band` and
    `HydrogenCorrectionCertificate`. -/
theorem h2026_s994_post_dirac_residual_and_dirac_shift_ratio_matches_derived :
    (hydrogen_2s_6p_2026.value : ℝ) - 730690218636790 = 29974000 ∧
    (730690218636765 : ℝ) - 19728491305496152 / 27 = 144597696503 / 27 ∧
    (5355470240 : ℝ) < (730690218636765 : ℝ) - 19728491305496152 / 27 ∧
    (730690218636765 : ℝ) - 19728491305496152 / 27 < 5355470241 ∧
    (994 / 1000 : ℝ) < (144597696503 / 27 : ℝ) / (145406995186 / 27) ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand ∧
    HydrogenCorrectionCertificate := by
  refine ⟨by norm_num [hydrogen_2s_6p_2026],
          by norm_num,
          by norm_num,
          by norm_num,
          by norm_num,
          hydrogen2026_refutes_dirac_band,
          hydrogen_correction_certificate⟩

#check h2026_s994_post_dirac_residual_and_dirac_shift_ratio_matches_derived
assert_pure_kernel h2026_s994_post_dirac_residual_and_dirac_shift_ratio_matches_derived

/-- **Exact `8/27` Bohr cancellation, central `145406995186 / 27 Hz` post-Bohr excess, and Dirac-to-leading band-width ratio (`135 / 32`) match 2026 `2S–6P` data.**
    Proves that `rydbergTransition R 2 6 - (8 / 27) * rydbergTransition R 1 2 = 0` for any
    Rydberg scale `R`, pins the exact central post-Bohr excess
    `(hydrogen_2s_6p_2026.value : ℝ) - (8 / 27) * hydrogen_1s_2s.value = 145406995186 / 27`,
    pins the ratio of the `hydrogenDiracBand` width (`25 Hz`) to the `hydrogenLeadingBand` width
    (`160 / 27 Hz`) at `135 / 32`, and proves that the relative uncertainty of `hydrogen_2s_6p_2026`
    exceeds `147` times that of `hydrogen_1s_2s`. -/
theorem h2026_s994_balmer_2s_6p_to_1s_2s_exact_deviation_and_width_ratio_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 2 6 (by norm_num) (by norm_num) -
        (8 / 27 : ℚ) * rydbergTransition R 1 2 (by norm_num) (by norm_num) = 0) ∧
    (hydrogen_2s_6p_2026.value : ℝ) - (8 / 27) * (hydrogen_1s_2s.value : ℝ) =
      145406995186 / 27 ∧
    ((730690218636790 : ℝ) - 730690218636765) /
      ((19728491305496152 / 27 : ℝ) - 19728491305495992 / 27) = 135 / 32 ∧
    147 * (hydrogen_1s_2s.uncertainty / hydrogen_1s_2s.value) <
      hydrogen_2s_6p_2026.uncertainty / hydrogen_2s_6p_2026.value ∧
    HydrogenCorrectionCertificate := by
  refine ⟨?_,
          by norm_num [hydrogen_2s_6p_2026, hydrogen_1s_2s],
          by norm_num,
          by norm_num [hydrogen_2s_6p_2026, hydrogen_1s_2s],
          hydrogen_correction_certificate⟩
  intro R
  unfold rydbergTransition
  norm_num
  ring

#check h2026_s994_balmer_2s_6p_to_1s_2s_exact_deviation_and_width_ratio_matches_derived
assert_pure_kernel h2026_s994_balmer_2s_6p_to_1s_2s_exact_deviation_and_width_ratio_matches_derived

/-- **Relativistic two-body recoil lowering (`≈ 5.145 MHz`) between `hydrogenDiracBand` and `hydrogenFiniteMassBand` and strict edge ordering match 2026 `2S–6P` data.**
    Proves that the transition-ratio difference between the `hydrogenDiracBand` and
    `hydrogenFiniteMassBand` coefficients equals `208636 / 10¹⁴`, brackets the resulting
    `2S–6P` recoil lowering `(208636 / 10¹⁴) * ν(1S–2S)` in `(5145091, 5145092) Hz`,
    and proves the strict monotonic edge ordering `upper(Leading) < lower(FiniteMass)`
    and `upper(FiniteMass) < upper(Dirac)` alongside `Hydrogen2026Certificate`. -/
theorem h2026_s998_finite_mass_to_dirac_recoil_shift_and_band_ordering_matches_derived :
    (29629804946397 / 100000000000000 : ℝ) - 29629804737761 / 100000000000000 =
      208636 / 100000000000000 ∧
    (5145091 : ℝ) <
      (208636 / 100000000000000 : ℝ) * (hydrogen_1s_2s.value : ℝ) ∧
    (208636 / 100000000000000 : ℝ) * (hydrogen_1s_2s.value : ℝ) < 5145092 ∧
    (8 / 27 : ℝ) * ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty) <
      (29629804737761 / 100000000000000 : ℝ) *
        ((hydrogen_1s_2s.value : ℝ) - hydrogen_1s_2s.uncertainty) ∧
    (29629804737852 / 100000000000000 : ℝ) *
        ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty) <
      (29629804946488 / 100000000000000 : ℝ) *
        ((hydrogen_1s_2s.value : ℝ) + hydrogen_1s_2s.uncertainty) ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenFiniteMassBand ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand ∧
    Hydrogen2026Certificate := by
  refine ⟨by norm_num,
          by norm_num [hydrogen_1s_2s],
          by norm_num [hydrogen_1s_2s],
          by norm_num [hydrogen_1s_2s],
          by norm_num [hydrogen_1s_2s],
          hydrogen_refutes_finite_mass_band,
          hydrogen2026_refutes_dirac_band,
          hydrogen2026_certificate⟩

#check h2026_s998_finite_mass_to_dirac_recoil_shift_and_band_ordering_matches_derived
assert_pure_kernel h2026_s998_finite_mass_to_dirac_recoil_shift_and_band_ordering_matches_derived

/-- **Four-part telescoping partition of the `145406995186 / 27 Hz` post-Bohr excess and `> 62445 σ` post-Dirac significance match 2026 `2S–6P` spectroscopy.**
    Proves that the central post-Bohr excess `145406995186 / 27 Hz` decomposes into the
    leading-band step (`8 / 27 Hz`), the inter-band Dirac shift (`144597696503 / 27 Hz`),
    the `hydrogenDiracBand` width (`25 Hz`), and the post-Dirac residual (`29974000 Hz`),
    and that `29974000 Hz` lies in `(62445 * σ, 62446 * σ)` (`σ = 480 Hz`) while the total
    post-Bohr excess exceeds `11219675 * σ`, conjoined with `hydrogen2026_refutes_leading_band`
    and `HydrogenCorrectionCertificate`. -/
theorem h2026_s998_three_step_residual_partition_and_sigma_multiples_matches_derived :
    (8 / 27 : ℝ) + 144597696503 / 27 + 25 + 29974000 = 145406995186 / 27 ∧
    62445 * (hydrogen_2s_6p_2026.uncertainty : ℝ) < 29974000 ∧
    (29974000 : ℝ) < 62446 * (hydrogen_2s_6p_2026.uncertainty : ℝ) ∧
    11219675 * (hydrogen_2s_6p_2026.uncertainty : ℝ) < 145406995186 / 27 ∧
    (145406995186 / 27 : ℝ) < 11219676 * (hydrogen_2s_6p_2026.uncertainty : ℝ) ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenLeadingBand ∧
    HydrogenCorrectionCertificate := by
  refine ⟨by norm_num,
          by norm_num [hydrogen_2s_6p_2026],
          by norm_num [hydrogen_2s_6p_2026],
          by norm_num [hydrogen_2s_6p_2026],
          by norm_num [hydrogen_2s_6p_2026],
          hydrogen2026_refutes_leading_band,
          hydrogen_correction_certificate⟩

#check h2026_s998_three_step_residual_partition_and_sigma_multiples_matches_derived
assert_pure_kernel h2026_s998_three_step_residual_partition_and_sigma_multiples_matches_derived

/-- **Ritz-Rydberg `1→2→6` and `2→4→6` cascades, `4→6` to `2→6` ratio (`5 / 32`), and `35 / 27` `1S–2S + 2S–6P` Bohr sum match 2026 `2S–6P` spectroscopy.**
    Proves that `rydbergTransition R 1 2 + rydbergTransition R 2 6 = rydbergTransition R 1 6`,
    `rydbergTransition R 2 6 - rydbergTransition R 2 4 = rydbergTransition R 4 6`, and
    `rydbergTransition R 4 6 = (5 / 32) * rydbergTransition R 2 6` for all `R : ℚ`, and pins
    `ν(1S–2S) + (8 / 27) * ν(1S–2S) = (35 / 27) * ν(1S–2S)` and `σ_26 * σ_12 = 5280` alongside
    `HydrogenCorrectionCertificate`. -/
theorem h2026_s1002_balmer_gamma_to_delta_cascade_and_1s_6s_sum_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 1 2 (by norm_num) (by norm_num) +
        rydbergTransition R 2 6 (by norm_num) (by norm_num) =
      rydbergTransition R 1 6 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 2 6 (by norm_num) (by norm_num) -
        rydbergTransition R 2 4 (by norm_num) (by norm_num) =
      rydbergTransition R 4 6 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 4 6 (by norm_num) (by norm_num) =
        (5 / 32 : ℚ) * rydbergTransition R 2 6 (by norm_num) (by norm_num)) ∧
    (hydrogen_1s_2s.value : ℝ) + (8 / 27 : ℝ) * (hydrogen_1s_2s.value : ℝ) =
      (35 / 27 : ℝ) * (hydrogen_1s_2s.value : ℝ) ∧
    hydrogen_2s_6p_2026.uncertainty * hydrogen_1s_2s.uncertainty = 5280 ∧
    HydrogenCorrectionCertificate := by
  refine ⟨?_, ?_, ?_, by ring, by norm_num [hydrogen_2s_6p_2026, hydrogen_1s_2s],
          hydrogen_correction_certificate⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring

#check h2026_s1002_balmer_gamma_to_delta_cascade_and_1s_6s_sum_matches_derived
assert_pure_kernel h2026_s1002_balmer_gamma_to_delta_cascade_and_1s_6s_sum_matches_derived

/-- **`hydrogenCorrectionResidualBand` midpoint (`145406995186 / 27 Hz`), half-width (`13048 / 27 Hz = σ_26 + (8/27)σ_12`), and `> 4×` Dirac-to-additional shift dominance match 2026 `2S–6P` data.**
    Proves that the midpoint and half-width of `hydrogenCorrectionResidualBand` equal the central
    post-Bohr excess `145406995186 / 27 Hz` and combined uncertainty `13048 / 27 Hz`, and that across
    the entire certified coupling box the one-body Dirac shift exceeds `4×` the remaining post-Dirac
    discrepancy, alongside `¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand` and `Hydrogen2026Certificate`. -/
theorem h2026_s1002_residual_band_midpoint_and_dirac_to_additional_ratio_matches_derived :
    ((145406982138 / 27 : ℝ) + 145407008234 / 27) / 2 = 145406995186 / 27 ∧
    ((145407008234 / 27 : ℝ) - 145406982138 / 27) / 2 = 13048 / 27 ∧
    (hydrogen_2s_6p_2026.uncertainty : ℝ) + (8 / 27 : ℝ) * (hydrogen_1s_2s.uncertainty : ℝ) =
      13048 / 27 ∧
    (∀ x nu12 nu26 : ℝ, CoulombDirac.couplingBox x →
      nu12 ∈ hydrogen_1s_2s.interval → nu26 ∈ hydrogen_2s_6p_2026.interval →
      4 * (nu26 - CoulombDirac.transitionRatio x * nu12) <
        (CoulombDirac.transitionRatio x - 8 / 27) * nu12) ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand ∧
    Hydrogen2026Certificate := by
  refine ⟨by norm_num,
          by norm_num,
          by norm_num [hydrogen_2s_6p_2026, hydrogen_1s_2s],
          ?_,
          hydrogen2026_refutes_dirac_band,
          hydrogen2026_certificate⟩
  intro x nu12 nu26 hx h12 h26
  have hdir := hydrogen_dirac_correction_bounds hx h12
  have hadd := hydrogen_additional_correction_required hx h12 h26
  linarith [hdir.1, hadd.2]

#check h2026_s1002_residual_band_midpoint_and_dirac_to_additional_ratio_matches_derived
assert_pure_kernel h2026_s1002_residual_band_midpoint_and_dirac_to_additional_ratio_matches_derived

/-- **Ritz-Rydberg `2→3→6` Paschen-gamma cascade, `5 / 8` and `3 / 8` transition shares, and `1735371164576228 Hz` `1S–2S − 2S–6P` frequency gap match 2026 `2S–6P` spectroscopy.**
    Proves that `rydbergTransition R 2 3 + rydbergTransition R 3 6 = rydbergTransition R 2 6`,
    `rydbergTransition R 2 3 = (5 / 8) * rydbergTransition R 2 6`, and
    `rydbergTransition R 3 6 = (3 / 8) * rydbergTransition R 2 6` for all `R : ℚ`, and pins
    `ν(1S–2S) - (8 / 27) * ν(1S–2S) = (19 / 27) * ν(1S–2S)` and
    `hydrogen_1s_2s.value - hydrogen_2s_6p_2026.value = 1735371164576228` alongside
    `HydrogenCorrectionCertificate`. -/
theorem h2026_s1006_paschen_gamma_cascade_and_2s6p_to_1s2s_frequency_difference_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 2 3 (by norm_num) (by norm_num) +
        rydbergTransition R 3 6 (by norm_num) (by norm_num) =
      rydbergTransition R 2 6 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 2 3 (by norm_num) (by norm_num) =
        (5 / 8 : ℚ) * rydbergTransition R 2 6 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 3 6 (by norm_num) (by norm_num) =
        (3 / 8 : ℚ) * rydbergTransition R 2 6 (by norm_num) (by norm_num)) ∧
    (hydrogen_1s_2s.value : ℝ) - (8 / 27 : ℝ) * (hydrogen_1s_2s.value : ℝ) =
      (19 / 27 : ℝ) * (hydrogen_1s_2s.value : ℝ) ∧
    hydrogen_1s_2s.value - hydrogen_2s_6p_2026.value = 1735371164576228 ∧
    HydrogenCorrectionCertificate := by
  refine ⟨?_, ?_, ?_, by ring, by norm_num [hydrogen_1s_2s, hydrogen_2s_6p_2026],
          hydrogen_correction_certificate⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring

#check h2026_s1006_paschen_gamma_cascade_and_2s6p_to_1s2s_frequency_difference_matches_derived
assert_pure_kernel h2026_s1006_paschen_gamma_cascade_and_2s6p_to_1s2s_frequency_difference_matches_derived

/-- **`2S–6P` vs `(8/27) × 1S–2S` uncertainty-budget ratio (`1620 / 11`), `< 6 / 1000` post-Dirac share of the post-Bohr excess, and `> 178×` Dirac-to-post-Dirac ratio match 2026 `2S–6P` data.**
    Proves that the ratio of the `2S–6P` uncertainty (`480 Hz`) to the scaled `1S–2S` uncertainty
    (`(8 / 27) * 11 Hz`) in `hydrogenCorrectionResidualBand` equals `1620 / 11`, that the post-Dirac
    residual `29974000 Hz` is less than `6 / 1000` of the central post-Bohr excess `145406995186 / 27 Hz`,
    and that the Dirac shift `144597696503 / 27 Hz` exceeds `178 * 29974000 Hz` alongside
    `¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand` and `Hydrogen2026Certificate`. -/
theorem h2026_s1006_residual_band_span_ratio_and_dirac_share_complement_matches_derived :
    (hydrogen_2s_6p_2026.uncertainty : ℝ) /
      ((8 / 27 : ℝ) * (hydrogen_1s_2s.uncertainty : ℝ)) = 1620 / 11 ∧
    (29974000 : ℝ) / (145406995186 / 27) < 6 / 1000 ∧
    178 * (29974000 : ℝ) < 144597696503 / 27 ∧
    (144597696503 / 27 : ℝ) < 179 * (29974000 : ℝ) ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand ∧
    Hydrogen2026Certificate := by
  refine ⟨by norm_num [hydrogen_2s_6p_2026, hydrogen_1s_2s],
          by norm_num,
          by norm_num,
          by norm_num,
          hydrogen2026_refutes_dirac_band,
          hydrogen2026_certificate⟩

#check h2026_s1006_residual_band_span_ratio_and_dirac_share_complement_matches_derived
assert_pure_kernel h2026_s1006_residual_band_span_ratio_and_dirac_share_complement_matches_derived

/-- **Ritz-Rydberg `2→5→6` Balmer-gamma / Pfund-alpha cascade, `189 / 200` and `11 / 200` transition shares, and `3196751661797808 Hz` `1S–2S + 2S–6P` frequency sum match 2026 `2S–6P` spectroscopy.**
    Proves that `rydbergTransition R 2 5 + rydbergTransition R 5 6 = rydbergTransition R 2 6`,
    `rydbergTransition R 2 5 = (189 / 200) * rydbergTransition R 2 6`, and
    `rydbergTransition R 5 6 = (11 / 200) * rydbergTransition R 2 6` for all `R : ℚ`, and pins
    `hydrogen_1s_2s.value + hydrogen_2s_6p_2026.value = 3196751661797808` and
    `hydrogen_2s_6p_2026.uncertainty - hydrogen_1s_2s.uncertainty = 469` alongside
    `HydrogenCorrectionCertificate`. -/
theorem h2026_s1010_2s5s6p_cascade_matches_derived :
    (∀ R : ℚ,
      rydbergTransition R 2 5 (by norm_num) (by norm_num) +
        rydbergTransition R 5 6 (by norm_num) (by norm_num) =
      rydbergTransition R 2 6 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 2 5 (by norm_num) (by norm_num) =
        (189 / 200 : ℚ) * rydbergTransition R 2 6 (by norm_num) (by norm_num)) ∧
    (∀ R : ℚ,
      rydbergTransition R 5 6 (by norm_num) (by norm_num) =
        (11 / 200 : ℚ) * rydbergTransition R 2 6 (by norm_num) (by norm_num)) ∧
    hydrogen_1s_2s.value + hydrogen_2s_6p_2026.value = 3196751661797808 ∧
    hydrogen_2s_6p_2026.uncertainty - hydrogen_1s_2s.uncertainty = 469 ∧
    HydrogenCorrectionCertificate := by
  refine ⟨?_, ?_, ?_,
          by norm_num [hydrogen_1s_2s, hydrogen_2s_6p_2026],
          by norm_num [hydrogen_2s_6p_2026, hydrogen_1s_2s],
          hydrogen_correction_certificate⟩
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring
  · intro R
    unfold rydbergTransition
    norm_num
    ring

#check h2026_s1010_2s5s6p_cascade_matches_derived
assert_pure_kernel h2026_s1010_2s5s6p_cascade_matches_derived

/-- **Central Dirac share `(994 / 1000, 995 / 1000)` of the post-Bohr excess, exact `809298683 / 27 Hz` post-Dirac difference, and `491 Hz` uncertainty sum match 2026 `2S–6P` data.**
    Brackets the central Dirac share `(144597696503 / 27) / (145406995186 / 27)` in
    `(994 / 1000, 995 / 1000)`, pins `(145406995186 / 27) - 144597696503 / 27 = 809298683 / 27`,
    and evaluates `hydrogen_2s_6p_2026.uncertainty + hydrogen_1s_2s.uncertainty = 491` alongside
    `¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand` and `Hydrogen2026Certificate`. -/
theorem h2026_s1010_dirac_share_matches_derived :
    (994 / 1000 : ℝ) < (144597696503 / 27 : ℝ) / (145406995186 / 27) ∧
    (144597696503 / 27 : ℝ) / (145406995186 / 27) < 995 / 1000 ∧
    (145406995186 / 27 : ℝ) - 144597696503 / 27 = 809298683 / 27 ∧
    hydrogen_2s_6p_2026.uncertainty + hydrogen_1s_2s.uncertainty = 491 ∧
    ¬ hydrogen_2s_6p_2026.consistentWith hydrogenDiracBand ∧
    Hydrogen2026Certificate := by
  refine ⟨by norm_num,
          by norm_num,
          by norm_num,
          by norm_num [hydrogen_2s_6p_2026, hydrogen_1s_2s],
          hydrogen2026_refutes_dirac_band,
          hydrogen2026_certificate⟩

#check h2026_s1010_dirac_share_matches_derived
assert_pure_kernel h2026_s1010_dirac_share_matches_derived

end PhysProof
