/- @dashboard
id: aharonov_bohm_visibility_bridge
label: Record-sensitive flux and quadrature readout
domain: quantum_info
phase: 10
difficulty: medium
blocks:
blockedBy: aharonov_bohm_visibility, aharonov_bohm_interference_bridge
desc: Composes finite transport with record-sensitive Born amplitudes and derives biased-reference orientation and quadrature controls.
relevance: Connects explicit path-record amplitudes to observable interference while separating mathematical prediction from calibration.
diffRationale: Inner-product interference, lossless normalization, attained contrast and populated readout controls.
ref: Schwindt, Kwiat and Englert, Quantitative wave-particle duality and non-erasing quantum erasure (1999)
url: https://arxiv.org/abs/quant-ph/9908072
-/
/- PLAIN
A second reference setting can distinguish opposite flux phases when the records still overlap. One unbiased output alone cannot. Orthogonal records erase this phase readout.
confidence: 100
breaks: Flux/action correspondence is an explicit input. The old 0.03 uncertainty remains unauthenticated; no unique unbounded flux inversion is claimed.
-/
import PhysProof.Physics.Quantum.AharonovBohmVisibility
import PhysProof.Validation.QuantumInfo.AharonovBohmInterferenceBridge

/-!

The finite path phase is coupled to explicit unit record vectors, and flux enters
through the predecessor's oriented-action correspondence. A calibrated quadrature
reference separates opposite phases when both the record overlap and the phase sine
are nonzero; an unbiased single port cannot do so. Orthogonal records destroy the
phase readout even though
the phase law itself still holds.

The source audit supports this ideal model correspondence, not a reconstruction of
the electron apparatus, a loss/noise calibration, or the archived ±0.03 uncertainty.
All old experimental declarations and their values remain unchanged.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.AharonovBohmVisibilityBridge

open AharonovBohmInterference AharonovBohmVisibility

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

/-- Actual record-valued amplitude, followed by the Born norm. -/
noncomputable def fluxBorn (a b : E) (e ℏ Φ θ : ℝ) : ℝ := born a b ((e / ℏ) * Φ) θ

#check fluxBorn

/-- No fringe law is assumed: the record overlap supplies its contrast. -/
theorem flux_readout (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) (e ℏ Φ θ : ℝ) :
    fluxBorn a b e ℏ Φ θ = (1 + r * Real.cos ((e / ℏ) * Φ - θ)) / 2 :=
  real_overlap_fringe a b ha hb r hab _ _

/-- The old finite-edge phase is composed with the new record amplitudes. -/
theorem path_record_to_flux {V : Type*} (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) (e ℏ Φ θ : ℝ)
    (edge : V → V → ℝ) (p q : ℕ → V) (n m : ℕ)
    (hflux : action edge p n - action edge q m = Φ) :
    ‖(1 / 2 : ℝ) • (transport (e / ℏ) edge p n • a +
      (phase θ * transport (e / ℏ) edge q m) • b)‖ ^ 2 = fluxBorn a b e ℏ Φ θ := by
  rw [transport_action, transport_action, ← phase_add]
  change born a b ((e / ℏ) * action edge p n)
    (θ + (e / ℏ) * action edge q m) = _
  rw [real_overlap_fringe a b ha hb r hab, flux_readout a b ha hb r hab]
  have hp : (e / ℏ) * action edge p n - (θ + (e / ℏ) * action edge q m) =
      (e / ℏ) * Φ - θ := by
    rw [← hflux]
    ring
  rw [hp]

/-- With identical records, the previously derived ideal fringe is recovered. -/
theorem ideal_recovered (e ℏ Φ θ : ℝ) :
    fluxBorn referenceRecord referenceRecord e ℏ Φ θ =
      AharonovBohmInterferenceBridge.fluxProbability e ℏ Φ θ := by
  rw [flux_readout _ _ referenceRecord_norm referenceRecord_norm 1,
    AharonovBohmInterferenceBridge.flux_prediction]
  · ring
  · simp [inner_self_eq_norm_sq_to_K]

/-- Zero reference bias loses orientation information even at nonzero contrast. -/
theorem unbiased_orientation_ambiguity (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) (e ℏ Φ : ℝ) :
    fluxBorn a b e ℏ (-Φ) 0 = fluxBorn a b e ℏ Φ 0 := by
  simp [flux_readout a b ha hb r hab, Real.cos_neg]

/-- A biased reference has an orientation-sensitive sine term. -/
theorem orientation_difference (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) (e ℏ Φ θ : ℝ) :
    fluxBorn a b e ℏ Φ θ - fluxBorn a b e ℏ (-Φ) θ =
      r * Real.sin ((e / ℏ) * Φ) * Real.sin θ := by
  simp only [flux_readout a b ha hb r hab, mul_neg, Real.cos_sub,
    Real.cos_neg, Real.sin_neg]
  ring

/-- Two calibrated reference settings recover the cosine and sine, when r ≠ 0.
This is phase modulo a full turn, not a unique real-valued flux inverse. -/
theorem quadrature_readout (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hr : r ≠ 0) (hab : inner ℂ a b = (r : ℂ)) (e ℏ Φ : ℝ) :
    (2 * fluxBorn a b e ℏ Φ 0 - 1) / r = Real.cos ((e / ℏ) * Φ) ∧
    (2 * fluxBorn a b e ℏ Φ (Real.pi / 2) - 1) / r = Real.sin ((e / ℏ) * Φ) := by
  simp only [flux_readout a b ha hb r hab, sub_zero, Real.cos_sub,
    Real.cos_pi_div_two, Real.sin_pi_div_two, mul_zero, mul_one, zero_add]
  constructor <;> field_simp <;> ring

/-- Concrete partial-contrast readout distinguishes the opposite quarter phases. -/
theorem biased_reference_control :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) 1 1 (Real.pi / 2) (Real.pi / 2) = 3 / 4 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) 1 1 (-Real.pi / 2) (Real.pi / 2) = 1 / 4 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) 1 1 (Real.pi / 2) 0 =
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) 1 1 (-Real.pi / 2) 0 := by
  have h := flux_readout referenceRecord (tiltedRecord (Real.pi / 3))
    referenceRecord_norm (tiltedRecord_norm _) _ (records_overlap _)
  norm_num [h, Real.cos_pi_div_three, neg_div,
    show -(Real.pi / 2) - Real.pi / 2 = -Real.pi by ring]

/-- The flux phase is present but inaccessible to this port with orthogonal records. -/
theorem recorded_flux_flat (e ℏ Φ θ : ℝ) :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 2)) e ℏ Φ θ = 1 / 2 :=
  orthogonal_control _ _

/-- A single superconducting flux quantum changes a partial fringe's sign. -/
theorem one_fluxon_partial_fringe (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) (e ℏ θ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn a b e ℏ (fluxQuantumNatural (2 * e) ℏ) θ = (1 - r * Real.cos θ) / 2 := by
  rw [flux_readout a b ha hb r hab, ab_phase_one_fluxon e ℏ he hℏ, Real.cos_pi_sub]
  ring

/-- Preserve the original numerical row; this is not a provenance validation. -/
theorem stored_measurement_preserved :
    aharonov_bohm_phase_ratio.value = 1 ∧ aharonov_bohm_phase_ratio.uncertainty = 3 / 100 := by
  constructor <;> rfl

/-- Identical path records recover the ideal Aharonov-Bohm two-port interference probability. -/
theorem ab_visibility_ideal_limit_matches_derived (e ℏ Φ θ : ℝ) :
    fluxBorn referenceRecord referenceRecord e ℏ Φ θ =
      AharonovBohmInterferenceBridge.fluxProbability e ℏ Φ θ :=
  ideal_recovered e ℏ Φ θ

/-- Partial-overlap quadrature readout separates opposite quarter-flux phases by `1/2`. -/
theorem ab_quadrature_separation_matches_derived :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) 1 1 (Real.pi / 2) (Real.pi / 2) -
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) 1 1 (-Real.pi / 2) (Real.pi / 2) =
      1 / 2 := by
  rw [biased_reference_control.1, biased_reference_control.2.1]
  norm_num

/-- Derived one-fluxon half-turn shifts the partial-visibility fringe so the difference
between zero flux and one Cooper-pair fluxon at zero bias equals `contrast a b`, while
their sum equals `aharonov_bohm_phase_ratio.value = 1`. -/
theorem ab_vis_w6_one_fluxon_contrast_inversion_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) (e ℏ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn a b e ℏ 0 0 - fluxBorn a b e ℏ (fluxQuantumNatural (2 * e) ℏ) 0 =
      contrast a b ∧
    fluxBorn a b e ℏ 0 0 + fluxBorn a b e ℏ (fluxQuantumNatural (2 * e) ℏ) 0 =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) e ℏ
      (fluxQuantumNatural (2 * e) ℏ) 0 = 1 / 4 := by
  have h0 := flux_readout a b ha hb r hab e ℏ 0 0
  have h1 := one_fluxon_partial_fringe a b ha hb r hab e ℏ 0 he hℏ
  have hc := contrast_eq_overlap a b ha hb r hab
  refine ⟨?_, ?_, ?_⟩
  · rw [h0, h1, hc]
    simp [Real.cos_zero]
    ring
  · rw [h0, h1, aharonov_bohm_phase_ratio_value]
    simp [Real.cos_zero]
    ring
  · have ht := one_fluxon_partial_fringe referenceRecord (tiltedRecord (Real.pi / 3))
      referenceRecord_norm (tiltedRecord_norm _) (Real.cos (Real.pi / 3))
      (records_overlap _) e ℏ 0 he hℏ
    rw [ht, Real.cos_zero, Real.cos_pi_div_three]
    norm_num

/-- Calibrated two-setting quadrature observables satisfy the Pythagorean unit-circle
identity matching `aharonov_bohm_phase_ratio.value = 1`, whereas orthogonal records
(`tiltedRecord (π / 2)`) erase the readout to `1 / 2`. -/
theorem ab_vis_w6_quadrature_norm_and_orthogonal_erasure_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hr : r ≠ 0) (hab : inner ℂ a b = (r : ℂ)) (e ℏ Φ : ℝ) :
    ((2 * fluxBorn a b e ℏ Φ 0 - 1) / r) ^ 2 +
      ((2 * fluxBorn a b e ℏ Φ (Real.pi / 2) - 1) / r) ^ 2 =
        (aharonov_bohm_phase_ratio.value : ℝ) ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 2)) e ℏ Φ 0 = 1 / 2 := by
  obtain ⟨hcos, hsin⟩ := quadrature_readout a b ha hb r hr hab e ℏ Φ
  refine ⟨?_, recorded_flux_flat e ℏ Φ 0⟩
  rw [hcos, hsin, Real.cos_sq_add_sin_sq, aharonov_bohm_phase_ratio_value]

/-- Derived intermediate-overlap (`η = π/3`, `cos η = 1/2`) zero-flux bright maximum `3/4`,
one-fluxon dark minimum `1/4`, fringe contrast `1/2`, and lossless two-port probability
conservation summing to `aharonov_bohm_phase_ratio.value = 1`. -/
theorem ab_vis_w3_intermediate_record_extrema_and_port_conservation_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (e ℏ Φ θ : ℝ)
    (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) e ℏ 0 0 = 3 / 4 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) e ℏ
      (fluxQuantumNatural (2 * e) ℏ) 0 = 1 / 4 ∧
    contrast referenceRecord (tiltedRecord (Real.pi / 3)) = 1 / 2 ∧
    fluxBorn a b e ℏ Φ θ + ‖otherPort a b ((e / ℏ) * Φ) θ‖ ^ 2 =
      (aharonov_bohm_phase_ratio.value : ℝ) := by
  refine ⟨?_, (ab_vis_w6_one_fluxon_contrast_inversion_matches_derived
    referenceRecord (tiltedRecord (Real.pi / 3)) referenceRecord_norm
    (tiltedRecord_norm _) (Real.cos (Real.pi / 3)) (records_overlap _) e ℏ he hℏ).2.2,
    intermediate_control.2.2, ?_⟩
  · unfold fluxBorn
    rw [mul_zero]
    exact intermediate_control.1
  · unfold fluxBorn
    rw [ports_normalized a b ha hb ((e / ℏ) * Φ) θ, aharonov_bohm_phase_ratio_value]

/-- At one Cooper-pair fluxon `(e/ℏ)Φ = π`, the orientation difference between `+Φ₀(2e)` and
`-Φ₀(2e)` vanishes at every reference bias `θ` (`sin π = 0`), while a purely imaginary record
overlap `I • referenceRecord` shifts the `0 / π` ports to `1/2` and attains full `1 - 0 = 1`
(`aharonov_bohm_phase_ratio.value`) separation at quadrature settings `± π/2`. -/
theorem ab_vis_w3_complex_record_phase_shift_and_fluxon_orientation_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ)) (e ℏ θ : ℝ)
    (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn a b e ℏ (fluxQuantumNatural (2 * e) ℏ) θ -
      fluxBorn a b e ℏ (-fluxQuantumNatural (2 * e) ℏ) θ = 0 ∧
    born referenceRecord (Complex.I • referenceRecord) 0 0 = 1 / 2 ∧
    born referenceRecord (Complex.I • referenceRecord) Real.pi 0 = 1 / 2 ∧
    born referenceRecord (Complex.I • referenceRecord) (Real.pi / 2) 0 -
      born referenceRecord (Complex.I • referenceRecord) (-Real.pi / 2) 0 =
        (aharonov_bohm_phase_ratio.value : ℝ) := by
  refine ⟨?_, complex_overlap_control.2.1, complex_overlap_control.2.2.1, ?_⟩
  · rw [orientation_difference a b ha hb r hab e ℏ (fluxQuantumNatural (2 * e) ℏ) θ,
      ab_phase_one_fluxon e ℏ he hℏ, Real.sin_pi]
    ring
  · rw [complex_overlap_control.2.2.2.1, complex_overlap_control.2.2.2.2,
      aharonov_bohm_phase_ratio_value]
    norm_num

/-- Derived half-fluxon (`± (1/2) · Φ₀(2e)`) biased quadrature readouts (`3/4` vs `1/4`)
for any nonzero `e, ℏ` under intermediate record overlap `tiltedRecord (π/3)`, together with
unit norm (`aharonov_bohm_phase_ratio.value = 1`) of the joint `pathState` and `outputState`
and `AharonovBohmTest` consistency. -/
theorem ab_vis_s992_half_fluxon_biased_extremum_and_splitter_norm_matches_derived
    (e ℏ α β : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) e ℏ
      ((1 / 2) * fluxQuantumNatural (2 * e) ℏ) (Real.pi / 2) = 3 / 4 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) e ℏ
      (-(1 / 2) * fluxQuantumNatural (2 * e) ℏ) (Real.pi / 2) = 1 / 4 ∧
    ‖pathState referenceRecord (tiltedRecord (Real.pi / 3)) α β‖ =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    ‖outputState referenceRecord (tiltedRecord (Real.pi / 3)) α β‖ =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hpos : (e / ℏ) * ((1 / 2) * fluxQuantumNatural (2 * e) ℏ) = Real.pi / 2 := by
    unfold fluxQuantumNatural
    field_simp
  have hneg : (e / ℏ) * (-(1 / 2) * fluxQuantumNatural (2 * e) ℏ) = -Real.pi / 2 := by
    unfold fluxQuantumNatural
    field_simp
  refine ⟨?_, ?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · unfold fluxBorn
    rw [hpos]
    simpa [fluxBorn] using biased_reference_control.1
  · unfold fluxBorn
    rw [hneg]
    simpa [fluxBorn] using biased_reference_control.2.1
  · rw [pathState_normalized referenceRecord (tiltedRecord (Real.pi / 3))
      referenceRecord_norm (tiltedRecord_norm _) α β, aharonov_bohm_phase_ratio_value]
  · rw [outputState_normalized referenceRecord (tiltedRecord (Real.pi / 3))
      referenceRecord_norm (tiltedRecord_norm _) α β, aharonov_bohm_phase_ratio_value]

/-- Derived complementary output-port probability `(1 - r cos((e/ℏ)Φ - θ)) / 2`, Cauchy–Schwarz
visibility bound `|r| ≤ aharonov_bohm_phase_ratio.value = 1`, and universal flux-fringe
bracket between the one-fluxon dark extremum and zero-flux bright extremum. -/
theorem ab_vis_s992_other_port_complement_and_visibility_bounds_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hr : 0 ≤ r) (hab : inner ℂ a b = (r : ℂ))
    (e ℏ Φ θ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    ‖otherPort a b ((e / ℏ) * Φ) θ‖ ^ 2 =
      (1 - r * Real.cos ((e / ℏ) * Φ - θ)) / 2 ∧
    |r| ≤ (aharonov_bohm_phase_ratio.value : ℝ) ∧
    fluxBorn a b e ℏ (fluxQuantumNatural (2 * e) ℏ) 0 ≤ fluxBorn a b e ℏ Φ θ ∧
    fluxBorn a b e ℏ Φ θ ≤ fluxBorn a b e ℏ 0 0 := by
  have hext := attained_extrema a b ha hb r hr hab
  refine ⟨?_, ?_, ?_, ?_⟩
  · have hsum := ports_normalized a b ha hb ((e / ℏ) * Φ) θ
    have hborn := flux_readout a b ha hb r hab e ℏ Φ θ
    unfold fluxBorn at hborn
    linarith
  · rw [aharonov_bohm_phase_ratio_value]
    exact real_overlap_bound a b ha hb r hab
  · unfold fluxBorn
    rw [ab_phase_one_fluxon e ℏ he hℏ]
    exact (hext.2.2 ((e / ℏ) * Φ) θ).1
  · unfold fluxBorn
    rw [mul_zero]
    exact (hext.2.2 ((e / ℏ) * Φ) θ).2

/-- Derived partial-visibility flux-shift complementary sum (`fluxBorn(Φ + Φ₀(2e), θ) + fluxBorn(Φ, θ) = 1`),
two-fluxon periodicity (`fluxBorn(Φ + 2 Φ₀(2e), θ) = fluxBorn(Φ, θ)`), zero-bias fringe difference
`r cos((e/ℏ)Φ)`, and `TestablePrediction.isConsistent` witness. -/
theorem ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ))
    (e ℏ Φ θ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ +
      fluxBorn a b e ℏ Φ θ = (aharonov_bohm_phase_ratio.value : ℝ) ∧
    fluxBorn a b e ℏ (Φ + 2 * fluxQuantumNatural (2 * e) ℏ) θ =
      fluxBorn a b e ℏ Φ θ ∧
    fluxBorn a b e ℏ Φ 0 -
      fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) 0 =
      r * Real.cos ((e / ℏ) * Φ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hshift1 :
      (e / ℏ) * (Φ + fluxQuantumNatural (2 * e) ℏ) - θ =
        ((e / ℏ) * Φ - θ) + Real.pi := by
    unfold fluxQuantumNatural
    field_simp
    ring
  have hshift2 :
      (e / ℏ) * (Φ + 2 * fluxQuantumNatural (2 * e) ℏ) - θ =
        ((e / ℏ) * Φ - θ) + 2 * Real.pi := by
    unfold fluxQuantumNatural
    field_simp
    ring
  have hshift0 :
      (e / ℏ) * (Φ + fluxQuantumNatural (2 * e) ℏ) =
        (e / ℏ) * Φ + Real.pi := by
    unfold fluxQuantumNatural
    field_simp
  refine ⟨?_, ?_, ?_, aharonovBohmTest_consistent⟩
  · rw [flux_readout a b ha hb r hab e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ,
        flux_readout a b ha hb r hab e ℏ Φ θ,
        hshift1, Real.cos_add_pi, aharonov_bohm_phase_ratio_value]
    ring
  · rw [flux_readout a b ha hb r hab e ℏ (Φ + 2 * fluxQuantumNatural (2 * e) ℏ) θ,
        flux_readout a b ha hb r hab e ℏ Φ θ,
        hshift2, Real.cos_add_two_pi]
  · rw [flux_readout a b ha hb r hab e ℏ Φ 0,
        flux_readout a b ha hb r hab e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) 0,
        sub_zero, sub_zero, hshift0, Real.cos_add_pi]
    ring

/-- Derived concrete `π/3`-tilted detector-record Born probabilities at `Φ₀(2e)/3` (`5/8`)
and `2 Φ₀(2e)/3` (`3/8`), their separation `1/4`, their unit sum `aharonov_bohm_phase_ratio.value = 1`,
and interval membership. -/
theorem ab_vis_s996_third_and_two_thirds_fluxon_partial_visibility_matches_derived
    (e ℏ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((1 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 5 / 8 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((2 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 3 / 8 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((1 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 -
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((2 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 1 / 4 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((1 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 +
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((2 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (aharonov_bohm_phase_ratio.value : ℝ) ∈ aharonov_bohm_phase_ratio.interval := by
  have hoverlap :
      inner ℂ referenceRecord (tiltedRecord (Real.pi / 3)) =
        ((Real.cos (Real.pi / 3) : ℝ) : ℂ) :=
    records_overlap (Real.pi / 3)
  have h13 : (e / ℏ) * ((1 / 3) * fluxQuantumNatural (2 * e) ℏ) = Real.pi / 3 := by
    unfold fluxQuantumNatural
    field_simp
  have h23 : (e / ℏ) * ((2 / 3) * fluxQuantumNatural (2 * e) ℏ) = Real.pi - Real.pi / 3 := by
    unfold fluxQuantumNatural
    field_simp
    ring
  have hp1 :
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ ((1 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 5 / 8 := by
    rw [flux_readout referenceRecord (tiltedRecord (Real.pi / 3))
          referenceRecord_norm (tiltedRecord_norm _)
          (Real.cos (Real.pi / 3)) hoverlap e ℏ ((1 / 3) * fluxQuantumNatural (2 * e) ℏ) 0,
        sub_zero, h13, Real.cos_pi_div_three]
    norm_num
  have hp2 :
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ ((2 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 3 / 8 := by
    rw [flux_readout referenceRecord (tiltedRecord (Real.pi / 3))
          referenceRecord_norm (tiltedRecord_norm _)
          (Real.cos (Real.pi / 3)) hoverlap e ℏ ((2 / 3) * fluxQuantumNatural (2 * e) ℏ) 0,
        sub_zero, h23, Real.cos_pi_sub, Real.cos_pi_div_three]
    norm_num
  refine ⟨hp1, hp2, by linarith, ?_,
    (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).1 ▸
      (ab_one_fluxon_phase_ratio_matches_derived 1 1 one_ne_zero one_ne_zero).2.1⟩
  rw [hp1, hp2, aharonov_bohm_phase_ratio_value]
  norm_num

/-- Derived partial-visibility simultaneous flux-and-bias reversal invariance
(`fluxBorn(-Φ, -θ) = fluxBorn(Φ, θ)`), half-fluxon quadrature sum of squares
(`(fluxBorn(Φ, θ) - 1/2)² + (fluxBorn(Φ + Φ₀(2e)/2, θ) - 1/2)² = (r² / 4) * aharonov_bohm_phase_ratio.value`),
and `TestablePrediction.isConsistent` witness. -/
theorem ab_vis_s1000_partial_visibility_quadrature_sum_and_sign_inversion_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ))
    (e ℏ Φ θ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn a b e ℏ (-Φ) (-θ) = fluxBorn a b e ℏ Φ θ ∧
    (fluxBorn a b e ℏ Φ θ - 1 / 2) ^ 2 +
      (fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ - 1 / 2) ^ 2 =
      (r ^ 2 / 4) * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hneg : (e / ℏ) * (-Φ) - (-θ) = -((e / ℏ) * Φ - θ) := by ring
  have hhalf :
      (e / ℏ) * (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) - θ =
        ((e / ℏ) * Φ - θ) + Real.pi / 2 := by
    unfold fluxQuantumNatural
    field_simp
    ring
  refine ⟨?_, ?_, aharonovBohmTest_consistent⟩
  · rw [flux_readout a b ha hb r hab e ℏ (-Φ) (-θ),
        flux_readout a b ha hb r hab e ℏ Φ θ,
        hneg, Real.cos_neg]
  · rw [flux_readout a b ha hb r hab e ℏ Φ θ,
        flux_readout a b ha hb r hab e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ,
        hhalf, Real.cos_add_pi_div_two, aharonov_bohm_phase_ratio_value]
    have hcs := Real.cos_sq_add_sin_sq ((e / ℏ) * Φ - θ)
    linear_combination (r ^ 2 / 4) * hcs

/-- Derived four-point half-fluxon quadrature cycle sum (`= 2 * aharonov_bohm_phase_ratio.value`)
and `π/3`-tilted detector-record quadrature sum of squares (`= 1/16`), alongside
`TestablePrediction.isConsistent`. -/
theorem ab_vis_s1000_four_point_partial_visibility_cycle_and_tilted_quadrature_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ))
    (e ℏ Φ θ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn a b e ℏ Φ θ +
      fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ +
      fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ +
      fluxBorn a b e ℏ (Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ) θ =
      2 * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    (fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) e ℏ Φ θ - 1 / 2) ^ 2 +
      (fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ - 1 / 2) ^ 2 = 1 / 16 ∧
    16 * ((fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) e ℏ Φ θ - 1 / 2) ^ 2 +
      (fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ - 1 / 2) ^ 2) =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hp1 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    a b ha hb r hab e ℏ Φ θ he hℏ).1
  have hp2 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    a b ha hb r hab e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ he hℏ).1
  have h32 :
      Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ + fluxQuantumNatural (2 * e) ℏ =
        Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ := by ring
  rw [h32] at hp2
  have htilted := (ab_vis_s1000_partial_visibility_quadrature_sum_and_sign_inversion_matches_derived
    referenceRecord (tiltedRecord (Real.pi / 3)) referenceRecord_norm (tiltedRecord_norm _)
    (Real.cos (Real.pi / 3)) (records_overlap (Real.pi / 3)) e ℏ Φ θ he hℏ).2.1
  rw [Real.cos_pi_div_three, aharonov_bohm_phase_ratio_value] at htilted
  have h16 :
      (fluxBorn referenceRecord (tiltedRecord (Real.pi / 3)) e ℏ Φ θ - 1 / 2) ^ 2 +
        (fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
          e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ - 1 / 2) ^ 2 = 1 / 16 := by
    linarith [htilted]
  refine ⟨by linarith [hp1, hp2], h16, ?_, aharonovBohmTest_consistent⟩
  rw [h16, aharonov_bohm_phase_ratio_value]
  norm_num

/-- Derived four-point half-fluxon partial-visibility quadrature variance
(`∑_{k=0}^3 (fluxBorn(Φ + k Φ₀(2e)/2, θ) - 1/2)² = (r² / 2) * aharonov_bohm_phase_ratio.value`),
simultaneous one-fluxon and `π`-bias co-translation invariance
(`fluxBorn(Φ + Φ₀(2e), θ + π) = fluxBorn(Φ, θ)`), and `TestablePrediction.isConsistent` witness. -/
theorem ab_vis_s1004_four_point_partial_visibility_variance_and_bias_cotranslation_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ))
    (e ℏ Φ θ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    (fluxBorn a b e ℏ Φ θ - 1 / 2) ^ 2 +
      (fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ - 1 / 2) ^ 2 +
      (fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ - 1 / 2) ^ 2 +
      (fluxBorn a b e ℏ (Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ) θ - 1 / 2) ^ 2 =
      (r ^ 2 / 2) * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) (θ + Real.pi) =
      fluxBorn a b e ℏ Φ θ ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hq1 := (ab_vis_s1000_partial_visibility_quadrature_sum_and_sign_inversion_matches_derived
    a b ha hb r hab e ℏ Φ θ he hℏ).2.1
  have hq2 := (ab_vis_s1000_partial_visibility_quadrature_sum_and_sign_inversion_matches_derived
    a b ha hb r hab e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ he hℏ).2.1
  have h32 :
      Φ + fluxQuantumNatural (2 * e) ℏ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ =
        Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ := by ring
  rw [h32] at hq2
  have hcotrans :
      (e / ℏ) * (Φ + fluxQuantumNatural (2 * e) ℏ) - (θ + Real.pi) =
        (e / ℏ) * Φ - θ := by
    unfold fluxQuantumNatural
    field_simp
    ring
  refine ⟨by linarith [hq1, hq2], ?_, aharonovBohmTest_consistent⟩
  rw [flux_readout a b ha hb r hab e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) (θ + Real.pi),
      flux_readout a b ha hb r hab e ℏ Φ θ, hcotrans]

/-- Derived concrete `π/3`-tilted detector-record Born probabilities at `4 Φ₀(2e)/3` (`3/8`)
and `5 Φ₀(2e)/3` (`5/8`), their separation `1/4`, their unit sum `aharonov_bohm_phase_ratio.value = 1`,
and `TestablePrediction.isConsistent` witness. -/
theorem ab_vis_s1004_four_thirds_and_five_thirds_fluxon_tilted_visibility_matches_derived
    (e ℏ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((4 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 3 / 8 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((5 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 5 / 8 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((5 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 -
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((4 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 1 / 4 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((4 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 +
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((5 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hthirds := ab_vis_s996_third_and_two_thirds_fluxon_partial_visibility_matches_derived
    e ℏ he hℏ
  have hshift1 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    referenceRecord (tiltedRecord (Real.pi / 3)) referenceRecord_norm (tiltedRecord_norm _)
    (Real.cos (Real.pi / 3)) (records_overlap (Real.pi / 3))
    e ℏ ((1 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 he hℏ).1
  have hshift2 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    referenceRecord (tiltedRecord (Real.pi / 3)) referenceRecord_norm (tiltedRecord_norm _)
    (Real.cos (Real.pi / 3)) (records_overlap (Real.pi / 3))
    e ℏ ((2 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 he hℏ).1
  have h43 :
      (1 / 3) * fluxQuantumNatural (2 * e) ℏ + fluxQuantumNatural (2 * e) ℏ =
        (4 / 3) * fluxQuantumNatural (2 * e) ℏ := by ring
  have h53 :
      (2 / 3) * fluxQuantumNatural (2 * e) ℏ + fluxQuantumNatural (2 * e) ℏ =
        (5 / 3) * fluxQuantumNatural (2 * e) ℏ := by ring
  rw [h43, aharonov_bohm_phase_ratio_value] at hshift1
  rw [h53, aharonov_bohm_phase_ratio_value] at hshift2
  have hp43 :
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ ((4 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 3 / 8 := by
    linarith [hthirds.1, hshift1]
  have hp53 :
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ ((5 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 5 / 8 := by
    linarith [hthirds.2.1, hshift2]
  refine ⟨hp43, hp53, by linarith, ?_, aharonovBohmTest_consistent⟩
  rw [hp43, hp53, aharonov_bohm_phase_ratio_value]
  norm_num

/-- Derived partial-visibility four-point half-fluxon sum of squared opposite-fluxon differences
(`(P(Φ + Φ₀) - P(Φ))² + (P(Φ + 3Φ₀/2) - P(Φ + Φ₀/2))² = r²`), uncentered second moment
(`∑_{k=0}^3 P(Φ + k Φ₀(2e)/2, θ)² = 1 + r² / 2`), and `TestablePrediction.isConsistent` witness. -/
theorem ab_vis_s1008_four_point_partial_visibility_second_moment_and_opposite_differences_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ))
    (e ℏ Φ θ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    (fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ -
        fluxBorn a b e ℏ Φ θ) ^ 2 +
      (fluxBorn a b e ℏ (Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ) θ -
        fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ) ^ 2 =
      r ^ 2 * (aharonov_bohm_phase_ratio.value : ℝ) ∧
    fluxBorn a b e ℏ Φ θ ^ 2 +
      fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ ^ 2 +
      fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ ^ 2 +
      fluxBorn a b e ℏ (Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ) θ ^ 2 =
      (aharonov_bohm_phase_ratio.value : ℝ) + r ^ 2 / 2 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hp1 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    a b ha hb r hab e ℏ Φ θ he hℏ).1
  have hp2 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    a b ha hb r hab e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ he hℏ).1
  have h32 :
      Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ + fluxQuantumNatural (2 * e) ℏ =
        Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ := by ring
  rw [h32, aharonov_bohm_phase_ratio_value] at hp2
  rw [aharonov_bohm_phase_ratio_value] at hp1
  have hq1 := (ab_vis_s1000_partial_visibility_quadrature_sum_and_sign_inversion_matches_derived
    a b ha hb r hab e ℏ Φ θ he hℏ).2.1
  have hsum := (ab_vis_s1000_four_point_partial_visibility_cycle_and_tilted_quadrature_matches_derived
    a b ha hb r hab e ℏ Φ θ he hℏ).1
  have hvar := (ab_vis_s1004_four_point_partial_visibility_variance_and_bias_cotranslation_matches_derived
    a b ha hb r hab e ℏ Φ θ he hℏ).1
  have hsub1 :
      fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ =
        1 - fluxBorn a b e ℏ Φ θ := by linarith [hp1]
  have hsub2 :
      fluxBorn a b e ℏ (Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ) θ =
        1 - fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ := by linarith [hp2]
  refine ⟨?_, ?_, aharonovBohmTest_consistent⟩
  · rw [hsub1, hsub2, aharonov_bohm_phase_ratio_value]
    rw [aharonov_bohm_phase_ratio_value] at hq1
    linarith [hq1]
  · rw [aharonov_bohm_phase_ratio_value] at hsum hvar ⊢
    linarith [hsum, hvar]

/-- Derived concrete `π/3`-tilted detector-record Born probabilities at `7 Φ₀(2e)/3` (`5/8`)
and `8 Φ₀(2e)/3` (`3/8`), their separation `1/4`, their unit sum `aharonov_bohm_phase_ratio.value = 1`,
and `TestablePrediction.isConsistent` witness. -/
theorem ab_vis_s1008_seven_thirds_and_eight_thirds_fluxon_tilted_visibility_matches_derived
    (e ℏ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((7 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 5 / 8 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((8 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 3 / 8 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((7 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 -
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((8 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 1 / 4 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((7 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 +
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((8 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hthirds := ab_vis_s996_third_and_two_thirds_fluxon_partial_visibility_matches_derived
    e ℏ he hℏ
  have hper1 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    referenceRecord (tiltedRecord (Real.pi / 3)) referenceRecord_norm (tiltedRecord_norm _)
    (Real.cos (Real.pi / 3)) (records_overlap (Real.pi / 3))
    e ℏ ((1 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 he hℏ).2.1
  have hper2 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    referenceRecord (tiltedRecord (Real.pi / 3)) referenceRecord_norm (tiltedRecord_norm _)
    (Real.cos (Real.pi / 3)) (records_overlap (Real.pi / 3))
    e ℏ ((2 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 he hℏ).2.1
  have h73 :
      (1 / 3) * fluxQuantumNatural (2 * e) ℏ + 2 * fluxQuantumNatural (2 * e) ℏ =
        (7 / 3) * fluxQuantumNatural (2 * e) ℏ := by ring
  have h83 :
      (2 / 3) * fluxQuantumNatural (2 * e) ℏ + 2 * fluxQuantumNatural (2 * e) ℏ =
        (8 / 3) * fluxQuantumNatural (2 * e) ℏ := by ring
  rw [h73] at hper1
  rw [h83] at hper2
  have hp73 :
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ ((7 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 5 / 8 := by
    linarith [hthirds.1, hper1]
  have hp83 :
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ ((8 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 3 / 8 := by
    linarith [hthirds.2.1, hper2]
  refine ⟨hp73, hp83, by linarith, ?_, aharonovBohmTest_consistent⟩
  rw [hp73, hp83, aharonov_bohm_phase_ratio_value]
  norm_num

/-- Derived concrete `π/3`-tilted detector-record Born probabilities at `10 Φ₀(2e)/3` (`3/8`)
and `11 Φ₀(2e)/3` (`5/8`), their separation `1/4`, their unit sum `aharonov_bohm_phase_ratio.value = 1`,
and `TestablePrediction.isConsistent` witness. -/
theorem ab_vis_s1012_thirds_matches_derived
    (e ℏ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((10 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 3 / 8 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((11 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 5 / 8 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((11 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 -
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((10 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 1 / 4 ∧
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((10 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 +
    fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
      e ℏ ((11 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 =
      (aharonov_bohm_phase_ratio.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have h45 := ab_vis_s1004_four_thirds_and_five_thirds_fluxon_tilted_visibility_matches_derived
    e ℏ he hℏ
  have hper1 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    referenceRecord (tiltedRecord (Real.pi / 3)) referenceRecord_norm (tiltedRecord_norm _)
    (Real.cos (Real.pi / 3)) (records_overlap (Real.pi / 3))
    e ℏ ((4 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 he hℏ).2.1
  have hper2 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    referenceRecord (tiltedRecord (Real.pi / 3)) referenceRecord_norm (tiltedRecord_norm _)
    (Real.cos (Real.pi / 3)) (records_overlap (Real.pi / 3))
    e ℏ ((5 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 he hℏ).2.1
  have h103 :
      (4 / 3) * fluxQuantumNatural (2 * e) ℏ + 2 * fluxQuantumNatural (2 * e) ℏ =
        (10 / 3) * fluxQuantumNatural (2 * e) ℏ := by ring
  have h113 :
      (5 / 3) * fluxQuantumNatural (2 * e) ℏ + 2 * fluxQuantumNatural (2 * e) ℏ =
        (11 / 3) * fluxQuantumNatural (2 * e) ℏ := by ring
  rw [h103] at hper1
  rw [h113] at hper2
  have hp103 :
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ ((10 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 3 / 8 := by
    linarith [h45.1, hper1]
  have hp113 :
      fluxBorn referenceRecord (tiltedRecord (Real.pi / 3))
        e ℏ ((11 / 3) * fluxQuantumNatural (2 * e) ℏ) 0 = 5 / 8 := by
    linarith [h45.2.1, hper2]
  refine ⟨hp103, hp113, by linarith, ?_, aharonovBohmTest_consistent⟩
  rw [hp103, hp113, aharonov_bohm_phase_ratio_value]
  norm_num

/-- Derived partial-visibility four-point half-fluxon opposite-pair product sum
(`P(Φ) P(Φ + Φ₀) + P(Φ + Φ₀/2) P(Φ + 3Φ₀/2) = 1/2 - r² / 4`), cubic moment
(`∑_{k=0}^3 P(Φ + k Φ₀(2e)/2, θ)³ = 1/2 + 3 r² / 4`), and `TestablePrediction.isConsistent` witness. -/
theorem ab_vis_s1012_quad_matches_derived
    (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1)
    (r : ℝ) (hab : inner ℂ a b = (r : ℂ))
    (e ℏ Φ θ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    fluxBorn a b e ℏ Φ θ *
        fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ +
      fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ *
        fluxBorn a b e ℏ (Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ) θ =
      (1 / 2) * (aharonov_bohm_phase_ratio.value : ℝ) - r ^ 2 / 4 ∧
    fluxBorn a b e ℏ Φ θ ^ 3 +
      fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ ^ 3 +
      fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ ^ 3 +
      fluxBorn a b e ℏ (Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ) θ ^ 3 =
      (1 / 2) * (aharonov_bohm_phase_ratio.value : ℝ) + (3 / 4) * r ^ 2 ∧
    TestablePrediction.isConsistent (alpha := AharonovBohmTest) := by
  have hp1 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    a b ha hb r hab e ℏ Φ θ he hℏ).1
  have hp2 := (ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
    a b ha hb r hab e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ he hℏ).1
  have h32 :
      Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ + fluxQuantumNatural (2 * e) ℏ =
        Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ := by ring
  rw [h32, aharonov_bohm_phase_ratio_value] at hp2
  rw [aharonov_bohm_phase_ratio_value] at hp1
  have hsub1 :
      fluxBorn a b e ℏ (Φ + fluxQuantumNatural (2 * e) ℏ) θ =
        1 - fluxBorn a b e ℏ Φ θ := by linarith [hp1]
  have hsub2 :
      fluxBorn a b e ℏ (Φ + (3 / 2) * fluxQuantumNatural (2 * e) ℏ) θ =
        1 - fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ := by linarith [hp2]
  have hq2 := (ab_vis_s1008_four_point_partial_visibility_second_moment_and_opposite_differences_matches_derived
    a b ha hb r hab e ℏ Φ θ he hℏ).2.1
  rw [hsub1, hsub2, aharonov_bohm_phase_ratio_value] at hq2
  have hid1 :
      fluxBorn a b e ℏ Φ θ * (1 - fluxBorn a b e ℏ Φ θ) +
        fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ *
          (1 - fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ) =
      1 - (fluxBorn a b e ℏ Φ θ ^ 2 +
        fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ ^ 2 +
        (1 - fluxBorn a b e ℏ Φ θ) ^ 2 +
        (1 - fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ) ^ 2) / 2 := by ring
  have hid2 :
      fluxBorn a b e ℏ Φ θ ^ 3 +
        fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ ^ 3 +
        (1 - fluxBorn a b e ℏ Φ θ) ^ 3 +
        (1 - fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ) ^ 3 =
      (3 / 2) * (fluxBorn a b e ℏ Φ θ ^ 2 +
        fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ ^ 2 +
        (1 - fluxBorn a b e ℏ Φ θ) ^ 2 +
        (1 - fluxBorn a b e ℏ (Φ + (1 / 2) * fluxQuantumNatural (2 * e) ℏ) θ) ^ 2) - 1 := by ring
  refine ⟨?_, ?_, aharonovBohmTest_consistent⟩
  · rw [hsub1, hsub2, aharonov_bohm_phase_ratio_value]
    linarith [hid1, hq2]
  · rw [hsub1, hsub2, aharonov_bohm_phase_ratio_value]
    linarith [hid2, hq2]

#check ab_visibility_ideal_limit_matches_derived
#check ab_quadrature_separation_matches_derived
#check ab_vis_w6_one_fluxon_contrast_inversion_matches_derived
#check ab_vis_w6_quadrature_norm_and_orthogonal_erasure_matches_derived
#check ab_vis_w3_intermediate_record_extrema_and_port_conservation_matches_derived
#check ab_vis_w3_complex_record_phase_shift_and_fluxon_orientation_matches_derived
#check ab_vis_s992_half_fluxon_biased_extremum_and_splitter_norm_matches_derived
#check ab_vis_s992_other_port_complement_and_visibility_bounds_matches_derived
#check ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
#check ab_vis_s996_third_and_two_thirds_fluxon_partial_visibility_matches_derived
#check ab_vis_s1000_partial_visibility_quadrature_sum_and_sign_inversion_matches_derived
#check ab_vis_s1000_four_point_partial_visibility_cycle_and_tilted_quadrature_matches_derived
#check ab_vis_s1004_four_point_partial_visibility_variance_and_bias_cotranslation_matches_derived
#check ab_vis_s1004_four_thirds_and_five_thirds_fluxon_tilted_visibility_matches_derived
#check ab_vis_s1008_four_point_partial_visibility_second_moment_and_opposite_differences_matches_derived
#check ab_vis_s1008_seven_thirds_and_eight_thirds_fluxon_tilted_visibility_matches_derived
#check ab_vis_s1012_thirds_matches_derived
#check ab_vis_s1012_quad_matches_derived

assert_pure_kernel flux_readout
assert_pure_kernel path_record_to_flux
assert_pure_kernel ideal_recovered
assert_pure_kernel unbiased_orientation_ambiguity
assert_pure_kernel orientation_difference
assert_pure_kernel quadrature_readout
assert_pure_kernel biased_reference_control
assert_pure_kernel recorded_flux_flat
assert_pure_kernel one_fluxon_partial_fringe
assert_pure_kernel stored_measurement_preserved
assert_pure_kernel ab_visibility_ideal_limit_matches_derived
assert_pure_kernel ab_quadrature_separation_matches_derived
assert_pure_kernel ab_vis_w6_one_fluxon_contrast_inversion_matches_derived
assert_pure_kernel ab_vis_w6_quadrature_norm_and_orthogonal_erasure_matches_derived
assert_pure_kernel ab_vis_w3_intermediate_record_extrema_and_port_conservation_matches_derived
assert_pure_kernel ab_vis_w3_complex_record_phase_shift_and_fluxon_orientation_matches_derived
assert_pure_kernel ab_vis_s992_half_fluxon_biased_extremum_and_splitter_norm_matches_derived
assert_pure_kernel ab_vis_s992_other_port_complement_and_visibility_bounds_matches_derived
assert_pure_kernel ab_vis_s996_general_flux_translation_inversion_and_periodicity_matches_derived
assert_pure_kernel ab_vis_s996_third_and_two_thirds_fluxon_partial_visibility_matches_derived
assert_pure_kernel ab_vis_s1000_partial_visibility_quadrature_sum_and_sign_inversion_matches_derived
assert_pure_kernel ab_vis_s1000_four_point_partial_visibility_cycle_and_tilted_quadrature_matches_derived
assert_pure_kernel ab_vis_s1004_four_point_partial_visibility_variance_and_bias_cotranslation_matches_derived
assert_pure_kernel ab_vis_s1004_four_thirds_and_five_thirds_fluxon_tilted_visibility_matches_derived
assert_pure_kernel ab_vis_s1008_four_point_partial_visibility_second_moment_and_opposite_differences_matches_derived
assert_pure_kernel ab_vis_s1008_seven_thirds_and_eight_thirds_fluxon_tilted_visibility_matches_derived
assert_pure_kernel ab_vis_s1012_thirds_matches_derived
assert_pure_kernel ab_vis_s1012_quad_matches_derived

end PhysProof.AharonovBohmVisibilityBridge


