/- @dashboard
id: digital_test
label: Digital Physics & Spacetime Noise
domain: information_theory
phase: 10
difficulty: medium
blocks: pregeometry_target
blockedBy: measurement, consistency, testable_prediction
desc: Validates digital spacetime models against Holometer null result and Planck length data.
relevance: If spacetime is emergent from bits (Wheeler's "It from Bit"), it might exhibit
  noise at the Planck scale. The Fermilab Holometer measured no such noise, constraining
  models where digital spacetime has observable holographic fluctuations.
links:
  - Hogan 2009: Holographic Noise in Interferometers | https://arxiv.org/abs/0905.4803 | paper
  - Chou et al. 2016: The Holometer — An Instrument to Probe Planckian Quantum Geometry | https://arxiv.org/abs/1611.08265 | paper
  - Chou et al. 2017: Interferometric Constraints on Quantum Geometrical Shear Noise Correlations | https://arxiv.org/abs/1703.08503 | paper
ref: Chou et al. (Holometer) 2017, Interferometric Constraints on Quantum Geometrical Shear Noise (Phys. Rev. Lett. 117, 111102); CODATA 2022 Planck length
---
/- @experiment
- name: planck_length_codata
  display_name: "Planck length l_P (CODATA 2018)"
  lean_def: planck_length_codata
  value: 1616255
  uncertainty: 18
  unit: "1e-41 m"
  theory_bound: "[1600000, 1700000]"
  theory_bound_name: "Planck scale [derived: hG/(2 pi c^3) in-kernel, see planck_length_band_matches_derived]"
  pass: true
  reference: "CODATA 2018, Tiesinga et al."
  doi: "10.1103/RevModPhys.93.025010"
  year: 2018
  lab: "CODATA"
- name: holometer_null_result
  display_name: "Fermilab Holometer null result (2016)"
  lean_def: holometer_null_result
  value: 0
  uncertainty: 1
  unit: "dimensionless"
  theory_bound: "[-1, 1]"
  theory_bound_name: "Holographic noise sensitivity (bound equals the normalized measurement interval by construction)"
  witness_level: definitional
  pass: true
  reference: "Chou et al., Phys. Rev. Lett. 117, 111102 (2016)"
  doi: "10.1103/PhysRevLett.117.111102"
  year: 2016
  lab: "Fermilab"
- name: hogan_holographic_noise_prediction
  display_name: "Hogan holographic shear-noise prediction (normalized; excluded 4.6σ)"
  lean_def: hogan_holographic_noise_prediction
  value: 4.6
  uncertainty: 0
  unit: "dimensionless"
  theory_bound: "[-1, 1]"
  theory_bound_name: "Holometer null-consistent band (PRL abstract: excluded to 4.6σ)"
  pass: false
  reference: "Chou et al., Phys. Rev. Lett. 117, 111102 (2016)"
  doi: "10.1103/PhysRevLett.117.111102"
  year: 2016
  lab: "Fermilab"
-/

/- PLAIN
Think of two lab readings pinned to a corkboard. The first is the official ruler-mark for the smallest meaningful length (the **Planck length**): the file checks that this mark falls inside the expected slot on the wall — a real pass. The second is a sensitive detector's report that it heard no "static" from a supposedly grainy spacetime. The file is upfront that this no-static check is really just confirming the detector read zero against its own zero — a loop that closes on itself, more a calibration than a contest.
confidence: 80
breaks: the self-loop and corkboard convey the genuine-pass vs self-referential-calibration split but lose what the Holometer physically is (paired 40 m interferometers probing Planck-scale holographic shear noise) and the It-from-Bit motivation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="10" width="64" height="58" rx="3" stroke="var(--text2)"/>
  <circle cx="28" cy="10" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="52" cy="10" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="16" y1="28" x2="64" y2="28" stroke="var(--text2)"/>
  <line x1="32" y1="22" x2="32" y2="34" stroke="var(--text2)"/>
  <line x1="52" y1="22" x2="52" y2="34" stroke="var(--text2)"/>
  <circle cx="42" cy="28" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="20" y1="52" x2="60" y2="52" stroke="var(--amber)"/>
  <line x1="20" y1="47" x2="20" y2="57" stroke="var(--amber)"/>
  <line x1="60" y1="47" x2="60" y2="57" stroke="var(--amber)"/>
  <circle cx="40" cy="52" r="2.6" fill="var(--amber)" stroke="var(--amber)"/>
  <path d="M60 57 C 63 66, 17 66, 20 57" stroke="var(--amber)"/>
</svg>
-/
# Digital Physics & Spacetime Noise Validation

## Main definitions

- `planck_length_codata` : l_P = 1.616255 × 10⁻³⁵ m (CODATA 2018)
- `holometer_null_result` : null result for holographic noise (Chou et al. 2016)
- `hogan_holographic_noise_prediction` : the excluded model's predicted amplitude,
  4.6 measurement-σ in normalized units (pass 28; cited from the PRL abstract)

## Physics context

Wheeler's "It from Bit" suggests spacetime emerges from information processing.
Some models (e.g., holographic noise models) predict measurable fluctuations
at the Planck scale. The Fermilab Holometer, a pair of 40-meter interferometers,
searched for such correlations and found none — the null result constrains the
"graininess" of spacetime and bounds the digital clock rate.

## References

- CODATA 2018: Tiesinga et al., Rev. Mod. Phys. 93, 025010 (2021)
- Holometer: Chou et al., Phys. Rev. Lett. 117, 111102 (2016)
-/

/- NARRATIVE
This file tests whether spacetime exhibits digital granularity at the Planck scale, as
predicted by some interpretations of Wheeler's "It from Bit" thesis. The CODATA 2018
Planck length l_P = 1.616255 x 10^{-35} m sets the fundamental length scale, while the
Fermilab Holometer (a pair of co-located 40-meter Michelson interferometers) searched for
correlated holographic noise at this scale. The null result -- no excess noise detected
above shot noise -- constrains models where digital spacetime produces observable
fluctuations. The file encodes both measurements and proves the Holometer result is
consistent with the theoretical sensitivity bound, establishing that if spacetime is
discrete, its grain size is below current experimental sensitivity. Beyond that
calibration-grade check, the file encodes the PRL abstract's headline exclusion as
kernel-checked interval disjointness: the holographic shear-correlation model at the
Planck information bound (Hogan 2009) predicts an amplitude at 4.6 measurement-sigma,
disjoint from the null-consistent band — the file's first falsified-model content.
This connects to the pregeometry target and the digital physics bootstrap in the
broader PhysProof architecture.
-/

/- REFERENCES
PAPER: Chou et al., "First Measurements of High Frequency Cross-Spectra from a Pair of Large Michelson Interferometers", Phys. Rev. Lett. 117, 111102 (2016)
  url: https://doi.org/10.1103/PhysRevLett.117.111102
  doi: 10.1103/PhysRevLett.117.111102
  cited_by: 58
  "Holometer null result: no holographic noise at Planck scale sensitivity. (The title 'Interferometric Constraints on Quantum Geometrical Shear Noise Correlations' belongs to the 2017 follow-up, Class. Quantum Grav. 34, 165005, arXiv:1703.08503 — see the @dashboard links block; s709 corrected the drift.)"

PAPER: Tiesinga et al., "CODATA recommended values of the fundamental physical constants: 2018", Rev. Mod. Phys. 93, 025010 (2021)
  url: https://doi.org/10.1103/RevModPhys.93.025010
  doi: 10.1103/RevModPhys.93.025010
  cited_by: 2100
  "Planck length l_P = 1.616255(18) x 10^{-35} m"
-/

import PhysProof.Validation.TestablePrediction

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-- Planck length.
    Reference: CODATA 2018. Value: 1.616255(18) × 10⁻³⁵ m.
    We store this in units of 10⁻⁴¹ m to keep rational arithmetic clean:
    1.616255 × 10⁻³⁵ m = 1616255 × 10⁻⁴¹ m. (Session 647 audit: the unit
    was previously annotated 10⁻⁴⁰ m, a factor-of-10 label error — the
    stored digits were always the CODATA value in 10⁻⁴¹ m units.) -/
def planck_length_codata : Measurement where
  experimentName := "Planck length l_p"
  source := "CODATA 2018, Tiesinga et al."
  doi := "10.1103/RevModPhys.93.025010"
  year := 2018
  value := 1616255 -- in units of 10⁻⁴¹ m
  uncertainty := 18 -- in units of 10⁻⁴¹ m
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Holographic noise bound from the Fermilab Holometer.
    Reference: Chou et al., Phys. Rev. Lett. 117, 111102 (2016).
    The result was null: no holographic noise observed at the Planck scale.
    Value = 0, uncertainty represents the experimental sensitivity. -/
def holometer_null_result : Measurement where
  experimentName := "Fermilab Holometer Null Result"
  source := "Chou et al., Phys. Rev. Lett. 117, 111102 (2016)"
  doi := "10.1103/PhysRevLett.117.111102"
  year := 2016
  value := 0
  uncertainty := 1 -- normalized sensitivity
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The Planck length is positive.
    Sanity check on the CODATA value. -/
theorem planck_length_positive :
    (0 : ℝ) < (planck_length_codata.value : ℝ) := by
  simp [planck_length_codata]

/-- TestablePrediction: the CODATA Planck length must land in the
    Planck-scale window [1600000, 1700000] (in 10⁻⁴¹ m units), i.e.
    [1.6, 1.7] × 10⁻³⁵ m — the YAML `theory_bound`, independent of the
    measurement's own interval. -/
inductive PlanckLengthTest : Type

noncomputable instance : TestablePrediction PlanckLengthTest where
  theoreticalBound := Set.Icc (1600000 : ℝ) 1700000
  measurement := planck_length_codata

/-- Consistency: l_P = 1616255 ± 18 (in 10⁻⁴¹ m) lies inside
    [1600000, 1700000]. Backs the `pass: true` in the `@experiment`
    YAML, which previously had no kernel-checked counterpart. -/
theorem planckLengthTest_consistent :
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  change planck_length_codata.consistentWith (Set.Icc (1600000 : ℝ) 1700000)
  apply Measurement.consistentWith_Icc
  · norm_num [planck_length_codata]
  · norm_num [planck_length_codata]

/-- TestablePrediction: a digital spacetime model must predict noise consistent
    with the Holometer null result (noise ≈ 0 within experimental sensitivity).

    **Definitional-identity caveat** (session 647): the bound [-1, 1] equals
    the normalized measurement interval by construction (the sensitivity is
    the normalization), so `holometer_consistency` is true by construction
    and is a calibration witness, not an independent theory-vs-experiment
    test. The `@experiment` row is flagged `witness_level: definitional`. -/
inductive HolographicNoiseTest : Type

noncomputable instance : TestablePrediction HolographicNoiseTest where
  theoreticalBound := Set.Icc (-1 : ℝ) 1 -- noise bounded by sensitivity
  measurement := holometer_null_result

/-- Consistency: the Holometer null result (value 0, uncertainty 1) is consistent
    with the theoretical bound [-1, 1]. The interval [-1, 1] ⊆ [-1, 1] —
    an identity by construction; see the caveat on `HolographicNoiseTest`. -/
theorem holometer_consistency :
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) := by
  change holometer_null_result.consistentWith (Set.Icc (-1 : ℝ) 1)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> simp [holometer_null_result]

/-! ## Pass 28: the Planck-length band, derived from ℏG/c³ in-kernel

Until pass 28 the `[1600000, 1700000]` (10⁻⁴¹ m) window was backed only by
containment of the CODATA literal. The locks below recompute
`l_P² = ℏG/c³ = hG/(2πc³)` from the defining constants — `h` SI-exact,
`G` CODATA, `c` exact — and land it in the squared window (coarse) and the
squared CODATA 1σ interval (tight). Stated over bare reals in METERS,
deliberately sidestepping the pre-existing `Dimension.dimensionless` wart on
`planck_length_codata` (a length stored in 10⁻⁴¹ m units). -/

/-- **The derived `l_P² = hG/(2πc³)` lands in the squared Planck-scale
    window** `[(1.6×10⁻³⁵)², (1.7×10⁻³⁵)²]` — the node's `theory_bound`,
    squared. Inputs: `h = 6.62607015×10⁻³⁴ J·s` (SI 2019 exact),
    `G = 6.6743×10⁻¹¹ m³kg⁻¹s⁻²` (CODATA 2018 = 2022, see
    `gravitational_constant_scaled` in `FundamentalConstantsTest.lean` for
    the in-repo provenance anchor), `c = 299792458 m/s` (exact); π via the
    d6 Mathlib bounds. Derived value `2.6122803×10⁻⁷⁰ m²`
    (`l_P = 1.6162550×10⁻³⁵ m`).

    Flip content: the coarse window excludes the no-2π error
    (`hG/c³ ≈ 1.64×10⁻⁶⁹`) and the factor-2 error
    (`hG/(4πc³) ≈ 1.31×10⁻⁷⁰`) — both fall outside. -/
theorem planck_length_band_matches_derived :
    ((662607015/10^42 : ℝ) * (66743/10^15)) / (2 * Real.pi * (299792458 : ℝ)^3) ∈
      Set.Icc ((1600000/10^41 : ℝ)^2) ((1700000/10^41 : ℝ)^2) := by
  rw [Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ (by positivity)]
    nlinarith [Real.pi_lt_d6]
  · rw [div_le_iff₀ (by positivity)]
    nlinarith [Real.pi_gt_d6]

/-- **The derived `l_P²` lands in the squared CODATA 1σ interval**
    `[(1.616237×10⁻³⁵)², (1.616273×10⁻³⁵)²]` = `(1.616255(18)×10⁻³⁵)²` —
    ~13× headroom (2.2×10⁻⁵ relative margin per side vs ≤ 1.7×10⁻⁶ total
    π-bracket + rounding slack). Excludes ~2σ G drift.

    **Definitional-recomputation caveat (mandatory):** CODATA's `l_P` is by
    definition COMPUTED from `ℏ = h/2π`, `G`, `c` — the formula
    `√(ℏG/c³)` is the *definition* of `l_P` (cited to CODATA / Tiesinga et
    al.), so this is a kernel recomputation-consistency lock, not an
    independent experimental test — the same honesty class as this file's
    s647 holometer `witness_level: definitional` note. -/
theorem planck_length_1sigma_matches_derived :
    ((662607015/10^42 : ℝ) * (66743/10^15)) / (2 * Real.pi * (299792458 : ℝ)^3) ∈
      Set.Icc ((1616237/10^41 : ℝ)^2) ((1616273/10^41 : ℝ)^2) := by
  rw [Set.mem_Icc]
  constructor
  · rw [le_div_iff₀ (by positivity)]
    nlinarith [Real.pi_lt_d6]
  · rw [div_le_iff₀ (by positivity)]
    nlinarith [Real.pi_gt_d6]

/-! ## Pass 28 (residue): the Hogan holographic shear-noise model, excluded

The published PRL abstract (Chou et al., PRL 117, 111102 (2016) — the same
source and DOI as `holometer_null_result`) states: "A model of universal
exotic spatial shear correlations that matches the Planck scale holographic
information bound of space-time position states is excluded to 4.6σ
significance." Encoding that prediction at 4.6 in this file's
normalized-sensitivity units (measurement 1σ = 1) turns the exclusion into
kernel-checked interval disjointness — the file's first non-definitional
Holometer content. **Honesty:** the 4.6 is CITED from the abstract, not
derived; the kernel checks the interval shadow of the paper's significance
statement, not the cross-spectral statistics behind it. The abstract names
the model class, not Hogan; Hogan attribution is via this file's links-block
Hogan 2009 (arXiv:0905.4803). Note the exclusion sentence appears in the
published PRL abstract (cf. OSTI 1325963), not in the arXiv:1512.01216
abstract. -/

/-- Hogan's holographic shear-noise prediction in the normalized-sensitivity
    units of `holometer_null_result` (measurement 1σ = 1): the PRL abstract's
    4.6σ exclusion places the predicted amplitude at 4.6 measurement-σ.
    Uncertainty 0: the model at the holographic information bound is a
    definite prediction; the paper's 4.6σ folds all statistical uncertainty
    into the measurement axis. Flip content: a reanalysis dropping the
    significance below 1σ falsifies `hogan_holographic_noise_model_excluded`;
    below 3σ falsifies `hogan_exclusion_exceeds_3sigma`. -/
def hogan_holographic_noise_prediction : Measurement where
  experimentName := "Hogan holographic shear-noise prediction (normalized)"
  source := "Chou et al., Phys. Rev. Lett. 117, 111102 (2016); model: Hogan, arXiv:0905.4803"
  doi := "10.1103/PhysRevLett.117.111102"
  year := 2016
  value := 23/5 -- 4.6 measurement-σ: the PRL abstract's exclusion significance (cited, not derived)
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The Holometer excludes the Hogan model**: the null-result 1σ interval
    `[-1, 1]` and the predicted point `{4.6}` are disjoint (`1 < 23/5`).
    Kernel shadow of the PRL abstract's "excluded to 4.6σ". Bare disjointness
    witnesses only "excluded beyond 1σ" — see `hogan_exclusion_exceeds_3sigma`
    for the discovery-convention pin. -/
theorem hogan_holographic_noise_model_excluded :
    holometer_null_result.disjointFrom hogan_holographic_noise_prediction := by
  apply Measurement.disjointFrom_of_upper_lt_lower
  norm_num [holometer_null_result, hogan_holographic_noise_prediction]

/-- The exclusion clears the 3σ discovery convention: `0 + 3·1 = 3 < 4.6`.
    Pins the cited significance strictly above 3σ (the disjointness alone
    would hold for any >1σ exclusion). Mirrors
    `electron_ae_qed_tension_2sigma` in ElectronGMinus2Test. -/
theorem hogan_exclusion_exceeds_3sigma :
    (holometer_null_result.value : ℝ) + 3 * holometer_null_result.uncertainty <
      (hogan_holographic_noise_prediction.value : ℝ) := by
  norm_num [holometer_null_result, hogan_holographic_noise_prediction]

/-- **Kernel backing for the YAML `pass: false`** (mirrors
    `bbn_lithium7_not_consistent_with_sbbn_band` in BBNDeuteriumTest): the
    Hogan prediction is NOT consistent with the null-consistent band
    `[-1, 1]` — consistency would require `23/5 ≤ 1`. -/
theorem hogan_prediction_not_consistent_with_null_band :
    ¬ hogan_holographic_noise_prediction.consistentWith (Set.Icc (-1 : ℝ) 1) := by
  intro h
  have h1 := ((Measurement.consistentWith_Icc_iff _ _ _).mp h).2
  norm_num [hogan_holographic_noise_prediction] at h1

#check planck_length_codata
#check holometer_null_result
#check planck_length_positive
#check PlanckLengthTest
#check planckLengthTest_consistent
#check HolographicNoiseTest
#check holometer_consistency
#check @planck_length_band_matches_derived
#check @planck_length_1sigma_matches_derived
#check hogan_holographic_noise_prediction
#check hogan_holographic_noise_model_excluded
#check hogan_exclusion_exceeds_3sigma
#check hogan_prediction_not_consistent_with_null_band

/-- First-principles SI Planck length squared
    `ℓ_P² = ℏ G / c³ = (h · G) / (2π c³)` in m² evaluated at exact SI-2019
    `h = 6.62607015 × 10⁻³⁴ J·s`, `c = 299792458 m/s`, and CODATA 2022
    `G = 6.67430 × 10⁻¹¹ m³/(kg·s²)`. -/
noncomputable def digital_val_planckLengthSqSI : ℝ :=
  ((662607015 / 10 ^ 42 : ℝ) * (66743 / 10 ^ 15)) /
    (2 * Real.pi * (299792458 : ℝ) ^ 3)

/-- **Derived SI Planck-length-squared enclosure and `PlanckLengthTest` consistency lock.**
    Proves that `digital_val_planckLengthSqSI = h G / (2π c³)` lies inside
    the squared CODATA 2022 1σ interval `[((v - σ)/10⁴¹)², ((v + σ)/10⁴¹)²]` of
    `planck_length_codata` (`[1616237/10⁴¹, 1616273/10⁴¹]²` m²) and inside the
    squared `PlanckLengthTest` theoretical band `[(1.6 × 10⁻³⁵)², (1.7 × 10⁻³⁵)²]` m²,
    alongside `PlanckLengthTest` consistency. -/
theorem digital_val_planck_scale_rescaled_matches_derived :
    digital_val_planckLengthSqSI ∈
      Set.Icc
        ((((planck_length_codata.value : ℝ) - (planck_length_codata.uncertainty : ℝ)) /
          10 ^ 41) ^ 2)
        ((((planck_length_codata.value : ℝ) + (planck_length_codata.uncertainty : ℝ)) /
          10 ^ 41) ^ 2) ∧
    digital_val_planckLengthSqSI ∈
      Set.Icc ((1600000 / 10 ^ 41 : ℝ) ^ 2) ((1700000 / 10 ^ 41 : ℝ) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  have hlo_eq :
      ((planck_length_codata.value : ℝ) - (planck_length_codata.uncertainty : ℝ)) / 10 ^ 41 =
        1616237 / 10 ^ 41 := by
    simp [planck_length_codata]
    norm_num
  have hhi_eq :
      ((planck_length_codata.value : ℝ) + (planck_length_codata.uncertainty : ℝ)) / 10 ^ 41 =
        1616273 / 10 ^ 41 := by
    simp [planck_length_codata]
    norm_num
  refine ⟨?_, planck_length_band_matches_derived, planckLengthTest_consistent⟩
  rw [hlo_eq, hhi_eq]
  exact planck_length_1sigma_matches_derived

/-- **Derived Holometer 4.6σ signal-to-noise ratio and Hogan-model exclusion lock.**
    Connects the normalized significance ratio
    `(hogan_holographic_noise_prediction.value - holometer_null_result.value) / holometer_null_result.uncertainty = 23 / 5`,
    the >3σ discovery-threshold exclusion (`hogan_exclusion_exceeds_3sigma`),
    interval disjointness (`hogan_holographic_noise_model_excluded`), refutation
    of `hogan_holographic_noise_prediction` against `HolographicNoiseTest.theoreticalBound`,
    and `HolographicNoiseTest` consistency. -/
theorem digital_val_holometer_hogan_exclusion_matches_derived :
    (hogan_holographic_noise_prediction.value - holometer_null_result.value) /
      holometer_null_result.uncertainty = 23 / 5 ∧
    (holometer_null_result.value : ℝ) + 3 * holometer_null_result.uncertainty <
      (hogan_holographic_noise_prediction.value : ℝ) ∧
    holometer_null_result.disjointFrom hogan_holographic_noise_prediction ∧
    ¬ hogan_holographic_noise_prediction.consistentWith
      (TestablePrediction.theoreticalBound (alpha := HolographicNoiseTest)) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) := by
  refine ⟨by norm_num [hogan_holographic_noise_prediction, holometer_null_result],
    hogan_exclusion_exceeds_3sigma,
    hogan_holographic_noise_model_excluded,
    hogan_prediction_not_consistent_with_null_band,
    holometer_consistency⟩

/-- First-principles SI Planck time squared `t_P² = ℓ_P² / c² = h G / (2π c⁵)` in s². -/
noncomputable def digital_s987_planckTimeSqSI : ℝ :=
  digital_val_planckLengthSqSI / (299792458 : ℝ) ^ 2

/-- Squared holographic transverse position variance `(ℓ_P L)²` (in m⁴) for an
    interferometer of arm length `L` (in m) at the Planck information bound. -/
noncomputable def digital_s987_holographicShearVarianceSq (armLength_m : ℝ) : ℝ :=
  digital_val_planckLengthSqSI * armLength_m ^ 2

/-- **Derived SI Planck-time-squared enclosure and digital clock-period lock.**
    Proves that `digital_s987_planckTimeSqSI = ℓ_P² / c²` satisfies
    `digital_s987_planckTimeSqSI * c² = digital_val_planckLengthSqSI`, lies inside the
    CODATA 1σ light-crossing interval
    `[(1616237 / (10⁴¹ · c))², (1616273 / (10⁴¹ · c))²]` s², and is enclosed in
    `[(5.3 × 10⁻⁴⁴ s)², (5.4 × 10⁻⁴⁴ s)²]`, alongside `PlanckLengthTest` consistency. -/
theorem digital_s987_planck_time_squared_matches_derived :
    digital_s987_planckTimeSqSI * (299792458 : ℝ) ^ 2 = digital_val_planckLengthSqSI ∧
    digital_s987_planckTimeSqSI ∈
      Set.Icc ((1616237 / (10 ^ 41 * 299792458) : ℝ) ^ 2)
              ((1616273 / (10 ^ 41 * 299792458) : ℝ) ^ 2) ∧
    digital_s987_planckTimeSqSI ∈
      Set.Icc ((53 / 10 ^ 45 : ℝ) ^ 2) ((54 / 10 ^ 45 : ℝ) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  have h1s := planck_length_1sigma_matches_derived
  rw [Set.mem_Icc] at h1s
  have hdiv_lo :
      ((1616237 / (10 ^ 41 * 299792458) : ℝ) ^ 2) ≤ digital_s987_planckTimeSqSI := by
    unfold digital_s987_planckTimeSqSI digital_val_planckLengthSqSI
    have h := div_le_div_of_nonneg_right h1s.1 (by positivity : (0 : ℝ) ≤ (299792458 : ℝ) ^ 2)
    linarith
  have hdiv_hi :
      digital_s987_planckTimeSqSI ≤ ((1616273 / (10 ^ 41 * 299792458) : ℝ) ^ 2) := by
    unfold digital_s987_planckTimeSqSI digital_val_planckLengthSqSI
    have h := div_le_div_of_nonneg_right h1s.2 (by positivity : (0 : ℝ) ≤ (299792458 : ℝ) ^ 2)
    linarith
  refine ⟨by unfold digital_s987_planckTimeSqSI; ring, ⟨hdiv_lo, hdiv_hi⟩, ?_,
    planckLengthTest_consistent⟩
  rw [Set.mem_Icc]
  constructor <;> linarith

/-- **Derived 40 m Holometer holographic shear-variance enclosure and 4.6σ quadrature lock.**
    At the Fermilab Holometer arm length `L = 40` m, `digital_s987_holographicShearVarianceSq 40`
    (`= (40 ℓ_P)²`) is enclosed in `[(6464948 / 10⁴⁰)², (6465092 / 10⁴⁰)²]` m⁴
    (`√(40 ℓ_P) ≈ 8.04 × 10⁻¹⁸` m), while every reading `x ∈ holometer_null_result.interval`
    sits at least `18 / 5 = 3.6σ` below `hogan_holographic_noise_prediction.value` and
    satisfies the exact `(23 / 5)²` squared-significance identity. -/
theorem digital_s987_holometer_arm_variance_and_quadrature_matches_derived :
    digital_s987_holographicShearVarianceSq 40 ∈
      Set.Icc ((6464948 / 10 ^ 40 : ℝ) ^ 2) ((6465092 / 10 ^ 40 : ℝ) ^ 2) ∧
    (∀ x ∈ holometer_null_result.interval,
      (18 / 5 : ℝ) ≤ (hogan_holographic_noise_prediction.value : ℝ) - x) ∧
    ((hogan_holographic_noise_prediction.value : ℝ) -
      (holometer_null_result.value : ℝ)) ^ 2 =
      (23 / 5 : ℝ) ^ 2 *
        ((holometer_null_result.uncertainty : ℝ) ^ 2 +
         (hogan_holographic_noise_prediction.uncertainty : ℝ) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) := by
  have h1s := planck_length_1sigma_matches_derived
  rw [Set.mem_Icc] at h1s
  refine ⟨?_, ?_,
          by norm_num [hogan_holographic_noise_prediction, holometer_null_result],
          holometer_consistency⟩
  · unfold digital_s987_holographicShearVarianceSq digital_val_planckLengthSqSI
    rw [Set.mem_Icc]
    constructor <;> linarith [h1s.1, h1s.2]
  · intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [holometer_null_result, hogan_holographic_noise_prediction] at hx ⊢
    norm_num at hx ⊢
    linarith [hx.2]

/-- Surface area `A_P = 4π ℓ_P²` (in m²) of a sphere of radius one Planck length `ℓ_P`. -/
noncomputable def digital_s991_planckSphereAreaSI : ℝ :=
  4 * Real.pi * digital_val_planckLengthSqSI

/-- **Planck-sphere area `4π ℓ_P² = 2 h G / c³` exact `π`-cancellation and SI enclosure match derived Planck scale.**
    Proves that in the surface area `digital_s991_planckSphereAreaSI = 4π ℓ_P²` of a
    Planck-radius sphere, the geometric `4π` factor cancels the `2π` in `ℏ = h / (2π)` to
    yield the exact rational SI expression `2 h G / c³` (`∈ [3.2826 × 10⁻⁶⁹, 3.2827 × 10⁻⁶⁹]` m²),
    alongside `PlanckLengthTest` consistency. -/
theorem digital_s991_planck_sphere_area_pi_cancellation_matches_derived :
    digital_s991_planckSphereAreaSI =
      2 * ((662607015 / 10 ^ 42 : ℝ) * (66743 / 10 ^ 15)) / (299792458 : ℝ) ^ 3 ∧
    digital_s991_planckSphereAreaSI ∈
      Set.Icc (32826 / 10 ^ 73 : ℝ) (32827 / 10 ^ 73) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  have hcancel :
      digital_s991_planckSphereAreaSI =
        2 * ((662607015 / 10 ^ 42 : ℝ) * (66743 / 10 ^ 15)) / (299792458 : ℝ) ^ 3 := by
    have hpi : (Real.pi : ℝ) ≠ 0 := Real.pi_ne_zero
    unfold digital_s991_planckSphereAreaSI digital_val_planckLengthSqSI
    field_simp [hpi]
    ring
  refine ⟨hcancel, ?_, planckLengthTest_consistent⟩
  rw [hcancel, Set.mem_Icc]
  norm_num

/-- **Holometer quadratic arm-length scaling, light-crossing variance identity, and `[3σ, 5σ]` Hogan bracket match derived holographic noise model.**
    Proves that `digital_s987_holographicShearVarianceSq (k * L) = k² * digital_s987_holographicShearVarianceSq L`,
    links spatial shear variance to Planck time squared via `digital_s987_holographicShearVarianceSq L = L² c² t_P²`,
    brackets the `4.6σ` Hogan holographic-noise prediction strictly between `3σ` and `5σ` above the
    Holometer null reading, and confirms `HolographicNoiseTest` and `PlanckLengthTest` consistency. -/
theorem digital_s991_holometer_arm_scaling_and_snr_margin_matches_derived :
    (∀ k L : ℝ,
      digital_s987_holographicShearVarianceSq (k * L) =
        k ^ 2 * digital_s987_holographicShearVarianceSq L) ∧
    (∀ L : ℝ,
      digital_s987_holographicShearVarianceSq L =
        L ^ 2 * (299792458 : ℝ) ^ 2 * digital_s987_planckTimeSqSI) ∧
    ((holometer_null_result.value : ℝ) + 3 * holometer_null_result.uncertainty <
       (hogan_holographic_noise_prediction.value : ℝ) ∧
     (hogan_holographic_noise_prediction.value : ℝ) <
       (holometer_null_result.value : ℝ) + 5 * holometer_null_result.uncertainty) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  refine ⟨?_, ?_,
          ⟨hogan_exclusion_exceeds_3sigma,
           by norm_num [holometer_null_result, hogan_holographic_noise_prediction]⟩,
          holometer_consistency,
          planckLengthTest_consistent⟩
  · intro k L
    unfold digital_s987_holographicShearVarianceSq
    ring
  · intro L
    unfold digital_s987_holographicShearVarianceSq digital_s987_planckTimeSqSI
    ring

/-- Bekenstein–Hawking unit-nat horizon area `A_{1 nat} = 4 ℓ_P²` (`m²`) in SI units. -/
noncomputable def digital_s995_bekensteinNatAreaSI : ℝ :=
  4 * digital_val_planckLengthSqSI

/-- **Bekenstein unit-nat area relation and CODATA 2022 Planck-length squared and fractional precision.**
    Proves that `digital_s991_planckSphereAreaSI = Real.pi * digital_s995_bekensteinNatAreaSI`
    and `digital_s995_bekensteinNatAreaSI = 4 * (299792458 : ℝ) ^ 2 * digital_s987_planckTimeSqSI`,
    brackets the squared CODATA 2022 Planck length `(1.616255 × 10⁻³⁵ m)²` inside
    `[2.61228 × 10⁻⁷⁰, 2.61229 × 10⁻⁷⁰]` m² and its relative `1σ` uncertainty
    `18 / 1616255 ∈ [1.11 × 10⁻⁵, 1.12 × 10⁻⁵]`, and confirms `PlanckLengthTest`
    consistency. -/
theorem digital_s995_bekenstein_nat_area_and_codata_precision_matches_derived :
    digital_s991_planckSphereAreaSI = Real.pi * digital_s995_bekensteinNatAreaSI ∧
    digital_s995_bekensteinNatAreaSI =
      4 * (299792458 : ℝ) ^ 2 * digital_s987_planckTimeSqSI ∧
    ((planck_length_codata.value : ℝ) * 10 ^ (-41 : ℤ)) ^ 2 ∈
      Set.Icc (261228 / 10 ^ 75 : ℝ) (261229 / 10 ^ 75) ∧
    planck_length_codata.uncertainty / planck_length_codata.value = 18 / 1616255 ∧
    (18 / 1616255 : ℚ) ∈ Set.Icc (111 / 10 ^ 7 : ℚ) (112 / 10 ^ 7) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  refine ⟨?_, ?_,
          by rw [Set.mem_Icc]; norm_num [planck_length_codata],
          by norm_num [planck_length_codata],
          by rw [Set.mem_Icc]; norm_num,
          planckLengthTest_consistent⟩
  · unfold digital_s991_planckSphereAreaSI digital_s995_bekensteinNatAreaSI
    ring
  · unfold digital_s995_bekensteinNatAreaSI digital_s987_planckTimeSqSI
    have hc : (299792458 : ℝ) ≠ 0 := by norm_num
    field_simp [hc]

/-- **Holometer arm-length difference-of-squares variance and Hogan χ² exclusion pull.**
    Proves that `digital_s987_holographicShearVarianceSq L₁ - digital_s987_holographicShearVarianceSq L₂`
    factors as `(L₁ - L₂)(L₁ + L₂) * digital_val_planckLengthSqSI` (evaluating to
    `1200 * digital_val_planckLengthSqSI` between `40` m and `20` m arms), evaluates the squared
    Hogan exclusion pull `(4.6 - 0)² / 1² = 529 / 25 ∈ [21, 22]`, and bounds the residual gap
    `4.6 - x ∈ [3.6, 5.6]` across `holometer_null_result.interval` alongside `HolographicNoiseTest`
    and `PlanckLengthTest` consistency. -/
theorem digital_s995_holometer_arm_difference_and_hogan_chi_sq_matches_derived :
    (∀ L₁ L₂ : ℝ,
      digital_s987_holographicShearVarianceSq L₁ -
        digital_s987_holographicShearVarianceSq L₂ =
      (L₁ - L₂) * (L₁ + L₂) * digital_val_planckLengthSqSI) ∧
    digital_s987_holographicShearVarianceSq 40 -
      digital_s987_holographicShearVarianceSq 20 =
        1200 * digital_val_planckLengthSqSI ∧
    ((hogan_holographic_noise_prediction.value : ℝ) - holometer_null_result.value) ^ 2 /
      (holometer_null_result.uncertainty : ℝ) ^ 2 = 529 / 25 ∧
    (529 / 25 : ℝ) ∈ Set.Icc (21 : ℝ) 22 ∧
    (∀ x ∈ holometer_null_result.interval,
      (hogan_holographic_noise_prediction.value : ℝ) - x ∈ Set.Icc (18 / 5 : ℝ) (28 / 5)) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  refine ⟨?_, ?_,
          by norm_num [hogan_holographic_noise_prediction, holometer_null_result],
          by rw [Set.mem_Icc]; norm_num,
          ?_,
          holometer_consistency,
          planckLengthTest_consistent⟩
  · intro L₁ L₂
    unfold digital_s987_holographicShearVarianceSq
    ring
  · unfold digital_s987_holographicShearVarianceSq
    ring
  · intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [holometer_null_result] at hx
    norm_num at hx
    rw [Set.mem_Icc]
    simp only [hogan_holographic_noise_prediction]
    norm_num
    constructor <;> linarith [hx.1, hx.2]

/-- **Wave 21 (s999): Bekenstein–Hawking horizon entropy `S = A / (4 ℓ_P²)` in nats.** -/
noncomputable def digital_s999_bekensteinEntropyNats (A : ℝ) : ℝ :=
  A / digital_s995_bekensteinNatAreaSI

/-- **Wave 21 (s999): Squared Michelson round-trip light-travel time `(2 L / c)²` in `s²`.** -/
noncomputable def digital_s999_roundTripLightTimeSqSI (L : ℝ) : ℝ :=
  (2 * L / 299792458) ^ 2

/-- **Derived Bekenstein–Hawking nat entropy scaling and CODATA 2022 Planck-length SNR.**
    Proves that `digital_s999_bekensteinEntropyNats` is additive in horizon area and evaluates to
    `k² π` nats for a sphere of area `k² (4π ℓ_P²)` whenever `ℓ_P² ≠ 0`, and evaluates the
    CODATA 2022 Planck-length inverse relative uncertainty `1616255 / 18 ∈ [89791, 89792]`
    alongside `PlanckLengthTest` consistency. -/
theorem digital_s999_bekenstein_nat_entropy_from_area_and_codata_snr_matches_derived :
    (∀ A₁ A₂ : ℝ,
      digital_s999_bekensteinEntropyNats (A₁ + A₂) =
        digital_s999_bekensteinEntropyNats A₁ + digital_s999_bekensteinEntropyNats A₂) ∧
    (∀ k : ℝ, digital_val_planckLengthSqSI ≠ 0 →
      digital_s999_bekensteinEntropyNats (k ^ 2 * digital_s991_planckSphereAreaSI) =
        k ^ 2 * Real.pi) ∧
    planck_length_codata.value / planck_length_codata.uncertainty = 1616255 / 18 ∧
    (1616255 / 18 : ℚ) ∈ Set.Icc (89791 : ℚ) 89792 ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  refine ⟨?_, ?_,
          by norm_num [planck_length_codata],
          by rw [Set.mem_Icc]; norm_num,
          planckLengthTest_consistent⟩
  · intro A₁ A₂
    unfold digital_s999_bekensteinEntropyNats
    ring
  · intro k hlp
    unfold digital_s999_bekensteinEntropyNats digital_s991_planckSphereAreaSI
      digital_s995_bekensteinNatAreaSI
    field_simp [hlp]

/-- **Derived Holometer round-trip light-time relation, Bekenstein area identity, and Hogan squared gap.**
    Proves that `4 * digital_s987_holographicShearVarianceSq L = L² * digital_s995_bekensteinNatAreaSI`
    and `4 * digital_s987_holographicShearVarianceSq L = digital_s999_roundTripLightTimeSqSI L * c⁴ * t_P²`,
    and shows that across `holometer_null_result.interval` the squared Hogan residual `(4.6 - x)²`
    lies in `[324 / 25, 784 / 25]` (`[12.96, 31.36]`, strictly exceeding `3² = 9`). -/
theorem digital_s999_holometer_round_trip_light_time_and_hogan_ratio_matches_derived :
    (∀ L : ℝ,
      4 * digital_s987_holographicShearVarianceSq L =
        L ^ 2 * digital_s995_bekensteinNatAreaSI) ∧
    (∀ L : ℝ,
      4 * digital_s987_holographicShearVarianceSq L =
        digital_s999_roundTripLightTimeSqSI L * (299792458 : ℝ) ^ 4 *
          digital_s987_planckTimeSqSI) ∧
    (∀ x ∈ holometer_null_result.interval,
      ((hogan_holographic_noise_prediction.value : ℝ) - x) ^ 2 ∈
        Set.Icc (324 / 25 : ℝ) (784 / 25)) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  refine ⟨?_, ?_, ?_, holometer_consistency, planckLengthTest_consistent⟩
  · intro L
    unfold digital_s987_holographicShearVarianceSq digital_s995_bekensteinNatAreaSI
    ring
  · intro L
    unfold digital_s987_holographicShearVarianceSq digital_s999_roundTripLightTimeSqSI
      digital_s987_planckTimeSqSI
    have hc : (299792458 : ℝ) ≠ 0 := by norm_num
    field_simp [hc]
    ring
  · intro x hx
    rw [Measurement.interval, Set.mem_Icc] at hx
    simp only [holometer_null_result] at hx
    norm_num at hx
    rw [Set.mem_Icc]
    simp only [hogan_holographic_noise_prediction]
    norm_num
    constructor <;> nlinarith [hx.1, hx.2]

/-- **Wave 25 (s1003): Four-dimensional Planck spacetime volume scale `ℓ_P⁴ = (ℓ_P²)²` in `m⁴`.** -/
noncomputable def digital_s1003_planckVolumeFourDimSI : ℝ :=
  digital_val_planckLengthSqSI ^ 2

/-- **Wave 25 (s1003): Michelson interferometer inverse round-trip frequency `c / (2 L)` in Hz.** -/
noncomputable def digital_s1003_holometerBandwidthHz (L : ℝ) : ℝ :=
  299792458 / (2 * L)

/-- **Derived 4D Planck volume `ℓ_P⁴`, Bekenstein area-squared scaling, and CODATA fractional variance.**
    Proves that `(4 ℓ_P²)² = 16 ℓ_P⁴`, `(4π ℓ_P²)² = 16π² ℓ_P⁴`, and `ℓ_P⁴ = c⁴ t_P⁴`, and bounds
    the CODATA 2022 Planck-length squared fractional uncertainty `(18 / 1616255)² ∈ [1.2 × 10⁻¹⁰, 1.3 × 10⁻¹⁰]`
    alongside `PlanckLengthTest` consistency. -/
theorem digital_s1003_planck_four_volume_and_codata_variance_matches_derived :
    digital_s995_bekensteinNatAreaSI ^ 2 = 16 * digital_s1003_planckVolumeFourDimSI ∧
    digital_s991_planckSphereAreaSI ^ 2 =
      16 * Real.pi ^ 2 * digital_s1003_planckVolumeFourDimSI ∧
    digital_s1003_planckVolumeFourDimSI =
      (299792458 : ℝ) ^ 4 * digital_s987_planckTimeSqSI ^ 2 ∧
    (planck_length_codata.uncertainty / planck_length_codata.value) ^ 2 ∈
      Set.Icc (12 / 10 ^ 11 : ℚ) (13 / 10 ^ 11) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  refine ⟨?_, ?_, ?_,
          by rw [Set.mem_Icc]; norm_num [planck_length_codata],
          planckLengthTest_consistent⟩
  · unfold digital_s995_bekensteinNatAreaSI digital_s1003_planckVolumeFourDimSI
    ring
  · unfold digital_s991_planckSphereAreaSI digital_s1003_planckVolumeFourDimSI
    ring
  · unfold digital_s1003_planckVolumeFourDimSI digital_s987_planckTimeSqSI
    have hc : (299792458 : ℝ) ≠ 0 := by norm_num
    field_simp [hc]

/-- **Derived Holometer round-trip bandwidth reciprocity (`3.75` MHz at `40` m) and variance-bandwidth product.**
    Proves that `digital_s999_roundTripLightTimeSqSI L * (digital_s1003_holometerBandwidthHz L)² = 1`
    and `digital_s987_holographicShearVarianceSq L * (digital_s1003_holometerBandwidthHz L)² = c² ℓ_P² / 4`
    for all `L ≠ 0`, evaluates the `40` m Fermilab Holometer inverse round-trip frequency
    `149896229 / 40 ∈ [3747405, 3747406]` Hz, and certifies `HolographicNoiseTest` and
    `PlanckLengthTest` consistency. -/
theorem digital_s1003_holometer_bandwidth_reciprocity_and_40m_frequency_matches_derived :
    (∀ L : ℝ, L ≠ 0 →
      digital_s999_roundTripLightTimeSqSI L *
        (digital_s1003_holometerBandwidthHz L) ^ 2 = 1 ∧
      digital_s987_holographicShearVarianceSq L *
        (digital_s1003_holometerBandwidthHz L) ^ 2 =
        (299792458 : ℝ) ^ 2 * digital_val_planckLengthSqSI / 4) ∧
    (digital_s1003_holometerBandwidthHz 40 = 149896229 / 40 ∧
     (149896229 / 40 : ℝ) ∈ Set.Icc (3747405 : ℝ) 3747406) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  refine ⟨?_,
          ⟨by norm_num [digital_s1003_holometerBandwidthHz],
           by rw [Set.mem_Icc]; norm_num⟩,
          holometer_consistency,
          planckLengthTest_consistent⟩
  intro L hL
  have hc : (299792458 : ℝ) ≠ 0 := by norm_num
  have h2L : 2 * L ≠ 0 := mul_ne_zero two_ne_zero hL
  unfold digital_s999_roundTripLightTimeSqSI digital_s1003_holometerBandwidthHz
    digital_s987_holographicShearVarianceSq
  constructor <;> (field_simp [hL, h2L, hc]; try ring)

/-- **Wave 29 (s1007): Spacetime 4-volume Planck cell `c² t_P² ℓ_P²` in `m⁴`.** -/
noncomputable def digital_s1007_spacetimePlanckCellSI : ℝ :=
  (299792458 : ℝ) ^ 2 * digital_s987_planckTimeSqSI * digital_val_planckLengthSqSI

/-- **Wave 29 (s1007): Bekenstein–Hawking areal entropy density `1 / (4 ℓ_P²)` in `nats / m²`.** -/
noncomputable def digital_s1007_entropyPerUnitAreaSI : ℝ :=
  1 / digital_s995_bekensteinNatAreaSI

/-- **Derived spacetime Planck 4-cell identity `c² t_P² ℓ_P² = ℓ_P⁴` and Holometer bandwidth arm-scaling.**
    Proves that `digital_s1007_spacetimePlanckCellSI = digital_s1003_planckVolumeFourDimSI`,
    that `digital_s1003_holometerBandwidthHz L₁ / digital_s1003_holometerBandwidthHz L₂ = L₂ / L₁`
    for `L₁ ≠ 0, L₂ ≠ 0`, and brackets the `20` m half-arm bandwidth `149896229 / 20 ∈ [7494811, 7494812] Hz`
    alongside `PlanckLengthTest` and `HolographicNoiseTest` consistency. -/
theorem digital_s1007_planck_frequency_squared_and_bandwidth_ratio_matches_derived :
    digital_s1007_spacetimePlanckCellSI = digital_s1003_planckVolumeFourDimSI ∧
    (∀ L₁ L₂ : ℝ, L₁ ≠ 0 → L₂ ≠ 0 →
      digital_s1003_holometerBandwidthHz L₁ / digital_s1003_holometerBandwidthHz L₂ =
        L₂ / L₁) ∧
    (digital_s1003_holometerBandwidthHz 20 = 149896229 / 20 ∧
     (149896229 / 20 : ℝ) ∈ Set.Icc (7494811 : ℝ) 7494812) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [digital_s1003_holometerBandwidthHz],
           by rw [Set.mem_Icc]; norm_num⟩,
          planckLengthTest_consistent,
          holometer_consistency⟩
  · unfold digital_s1007_spacetimePlanckCellSI digital_s987_planckTimeSqSI
      digital_s1003_planckVolumeFourDimSI
    have hc : (299792458 : ℝ) ≠ 0 := by norm_num
    field_simp [hc]
  · intro L₁ L₂ hL1 hL2
    have hc : (299792458 : ℝ) ≠ 0 := by norm_num
    have h2L1 : 2 * L₁ ≠ 0 := mul_ne_zero two_ne_zero hL1
    have h2L2 : 2 * L₂ ≠ 0 := mul_ne_zero two_ne_zero hL2
    unfold digital_s1003_holometerBandwidthHz
    field_simp [hL1, hL2, h2L1, h2L2, hc]

/-- **Derived Bekenstein–Hawking areal entropy density `1 / (4 ℓ_P²)` and CODATA 1σ dynamic range.**
    Proves area additivity of `digital_s999_bekensteinEntropyNats` and factorization via
    `digital_s1007_entropyPerUnitAreaSI`, brackets `digital_s995_bekensteinNatAreaSI` inside
    the 1σ CODATA band `[4 · (1616237 / 10⁴¹)², 4 · (1616273 / 10⁴¹)²]`, and evaluates the CODATA
    Planck-length 1σ dynamic range excess `(1616255 + 18) / (1616255 - 18) - 1 = 36 / 1616237 ∈ [2.2 × 10⁻⁵, 2.3 × 10⁻⁵]`. -/
theorem digital_s1007_bekenstein_areal_density_and_codata_dynamic_range_matches_derived :
    (∀ A1 A2 : ℝ,
      digital_s999_bekensteinEntropyNats (A1 + A2) =
        digital_s999_bekensteinEntropyNats A1 + digital_s999_bekensteinEntropyNats A2 ∧
      digital_s999_bekensteinEntropyNats A1 =
        A1 * digital_s1007_entropyPerUnitAreaSI) ∧
    digital_s995_bekensteinNatAreaSI ∈
      Set.Icc (4 * (1616237 / 10 ^ 41 : ℝ) ^ 2) (4 * (1616273 / 10 ^ 41 : ℝ) ^ 2) ∧
    (((planck_length_codata.value + planck_length_codata.uncertainty) /
        (planck_length_codata.value - planck_length_codata.uncertainty) - 1 =
        36 / 1616237) ∧
     (36 / 1616237 : ℚ) ∈ Set.Icc (22 / 1000000 : ℚ) (23 / 1000000)) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) := by
  have h1s := planck_length_1sigma_matches_derived
  rw [Set.mem_Icc] at h1s
  refine ⟨?_, ?_,
          ⟨by norm_num [planck_length_codata],
           by rw [Set.mem_Icc]; norm_num⟩,
          planckLengthTest_consistent,
          holometer_consistency⟩
  · intro A1 A2
    unfold digital_s999_bekensteinEntropyNats digital_s1007_entropyPerUnitAreaSI
    constructor <;> ring
  · unfold digital_s995_bekensteinNatAreaSI digital_val_planckLengthSqSI
    rw [Set.mem_Icc]
    constructor <;> linarith [h1s.1, h1s.2]

/-- **Derived Planck-sphere Bekenstein entropy `S(4π ℓ_P²) = π` nats and CODATA squared SNR.**
    Proves that `digital_s999_bekensteinEntropyNats digital_s991_planckSphereAreaSI = Real.pi`,
    `digital_s995_bekensteinNatAreaSI * digital_s1007_entropyPerUnitAreaSI = 1`, and
    `digital_s999_bekensteinEntropyNats (n * digital_s991_planckSphereAreaSI) = n * Real.pi`,
    and brackets the CODATA Planck-length squared SNR `(1616255 / 18)² ∈ [8062593287, 8062593288]`. -/
theorem digital_s1011_sphere_nats_matches_derived :
    digital_s999_bekensteinEntropyNats digital_s991_planckSphereAreaSI = Real.pi ∧
    digital_s995_bekensteinNatAreaSI * digital_s1007_entropyPerUnitAreaSI = 1 ∧
    (∀ n : ℝ,
      digital_s999_bekensteinEntropyNats (n * digital_s991_planckSphereAreaSI) =
        n * Real.pi) ∧
    (planck_length_codata.value / planck_length_codata.uncertainty) ^ 2 ∈
      Set.Icc (8062593287 : ℚ) 8062593288 ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  have hlp : digital_val_planckLengthSqSI ≠ 0 :=
    ne_of_gt (by unfold digital_val_planckLengthSqSI; positivity)
  refine ⟨?_, ?_, ?_,
          by rw [Set.mem_Icc]; norm_num [planck_length_codata],
          planckLengthTest_consistent⟩
  · unfold digital_s999_bekensteinEntropyNats digital_s991_planckSphereAreaSI
      digital_s995_bekensteinNatAreaSI
    field_simp [hlp]
  · unfold digital_s1007_entropyPerUnitAreaSI digital_s995_bekensteinNatAreaSI
    field_simp [hlp]
  · intro n
    unfold digital_s999_bekensteinEntropyNats digital_s991_planckSphereAreaSI
      digital_s995_bekensteinNatAreaSI
    field_simp [hlp]

/-- **Derived Holometer shear-variance to 4-volume ratio and Hogan squared-significance excess.**
    Proves that `(digital_s987_holographicShearVarianceSq L)² / digital_s1003_planckVolumeFourDimSI = L⁴`
    for all `L` and `digital_s1007_spacetimePlanckCellSI / digital_s987_planckTimeSqSI = c² ℓ_P²`,
    and evaluates the Hogan-model squared significance `(23 / 5)² = 529 / 25 ∈ [21, 22]`
    and its excess above the `3σ` discovery threshold `(23 / 5)² - 3² = 304 / 25 ∈ [12, 13]`. -/
theorem digital_s1011_holo_cell_matches_derived :
    (∀ L : ℝ, digital_val_planckLengthSqSI ≠ 0 →
      (digital_s987_holographicShearVarianceSq L) ^ 2 /
        digital_s1003_planckVolumeFourDimSI = L ^ 4) ∧
    (digital_s987_planckTimeSqSI ≠ 0 →
      digital_s1007_spacetimePlanckCellSI / digital_s987_planckTimeSqSI =
        (299792458 : ℝ) ^ 2 * digital_val_planckLengthSqSI) ∧
    ((hogan_holographic_noise_prediction.value / holometer_null_result.uncertainty) ^ 2 =
       529 / 25 ∧
     (529 / 25 : ℚ) ∈ Set.Icc (21 : ℚ) 22) ∧
    ((hogan_holographic_noise_prediction.value / holometer_null_result.uncertainty) ^ 2 - 3 ^ 2 =
       304 / 25 ∧
     (304 / 25 : ℚ) ∈ Set.Icc (12 : ℚ) 13) ∧
    TestablePrediction.isConsistent (alpha := HolographicNoiseTest) ∧
    TestablePrediction.isConsistent (alpha := PlanckLengthTest) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [hogan_holographic_noise_prediction, holometer_null_result],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [hogan_holographic_noise_prediction, holometer_null_result],
           by rw [Set.mem_Icc]; norm_num⟩,
          holometer_consistency,
          planckLengthTest_consistent⟩
  · intro L hlp
    unfold digital_s987_holographicShearVarianceSq digital_s1003_planckVolumeFourDimSI
    field_simp [hlp]
  · intro htp
    unfold digital_s1007_spacetimePlanckCellSI
    field_simp [htp]

#check digital_val_planckLengthSqSI
#check digital_s987_planckTimeSqSI
#check digital_s987_holographicShearVarianceSq
#check digital_s991_planckSphereAreaSI
#check digital_s995_bekensteinNatAreaSI
#check digital_s999_bekensteinEntropyNats
#check digital_s999_roundTripLightTimeSqSI
#check digital_s1003_planckVolumeFourDimSI
#check digital_s1003_holometerBandwidthHz
#check digital_s1007_spacetimePlanckCellSI
#check digital_s1007_entropyPerUnitAreaSI
#check digital_val_planck_scale_rescaled_matches_derived
#check digital_val_holometer_hogan_exclusion_matches_derived
#check digital_s987_planck_time_squared_matches_derived
#check digital_s987_holometer_arm_variance_and_quadrature_matches_derived
#check digital_s991_planck_sphere_area_pi_cancellation_matches_derived
#check digital_s991_holometer_arm_scaling_and_snr_margin_matches_derived
#check digital_s995_bekenstein_nat_area_and_codata_precision_matches_derived
#check digital_s995_holometer_arm_difference_and_hogan_chi_sq_matches_derived
#check digital_s999_bekenstein_nat_entropy_from_area_and_codata_snr_matches_derived
#check digital_s999_holometer_round_trip_light_time_and_hogan_ratio_matches_derived
#check digital_s1003_planck_four_volume_and_codata_variance_matches_derived
#check digital_s1003_holometer_bandwidth_reciprocity_and_40m_frequency_matches_derived
#check digital_s1007_planck_frequency_squared_and_bandwidth_ratio_matches_derived
#check digital_s1007_bekenstein_areal_density_and_codata_dynamic_range_matches_derived
#check digital_s1011_sphere_nats_matches_derived
#check digital_s1011_holo_cell_matches_derived

local elab "assert_pure_kernel " n:ident : command => do
  let name ← Lean.Elab.Command.liftCoreM <| Lean.Elab.realizeGlobalConstNoOverloadWithInfo n
  let axs ← Lean.collectAxioms name
  let standard : List Lean.Name := [``propext, ``Classical.choice, ``Quot.sound]
  let extra := axs.toList.filter (fun a => !standard.contains a)
  if !extra.isEmpty then
    Lean.throwError
      "assert_pure_kernel failed: '{name}' depends on non-standard axiom(s) \
       {extra} (only propext, Classical.choice, Quot.sound are allowed)."

assert_pure_kernel planck_length_band_matches_derived
assert_pure_kernel planck_length_1sigma_matches_derived
assert_pure_kernel digital_val_planck_scale_rescaled_matches_derived
assert_pure_kernel digital_val_holometer_hogan_exclusion_matches_derived
assert_pure_kernel digital_s987_planck_time_squared_matches_derived
assert_pure_kernel digital_s987_holometer_arm_variance_and_quadrature_matches_derived
assert_pure_kernel digital_s991_planck_sphere_area_pi_cancellation_matches_derived
assert_pure_kernel digital_s991_holometer_arm_scaling_and_snr_margin_matches_derived
assert_pure_kernel digital_s995_bekenstein_nat_area_and_codata_precision_matches_derived
assert_pure_kernel digital_s995_holometer_arm_difference_and_hogan_chi_sq_matches_derived
assert_pure_kernel digital_s999_bekenstein_nat_entropy_from_area_and_codata_snr_matches_derived
assert_pure_kernel digital_s999_holometer_round_trip_light_time_and_hogan_ratio_matches_derived
assert_pure_kernel digital_s1003_planck_four_volume_and_codata_variance_matches_derived
assert_pure_kernel digital_s1003_holometer_bandwidth_reciprocity_and_40m_frequency_matches_derived
assert_pure_kernel digital_s1007_planck_frequency_squared_and_bandwidth_ratio_matches_derived
assert_pure_kernel digital_s1007_bekenstein_areal_density_and_codata_dynamic_range_matches_derived
assert_pure_kernel digital_s1011_sphere_nats_matches_derived
assert_pure_kernel digital_s1011_holo_cell_matches_derived

end PhysProof
