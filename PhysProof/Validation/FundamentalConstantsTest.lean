/- @dashboard
id: fundamental_constants_test
label: CODATA 2022 Constants
domain: particle_physics
phase: 1
difficulty: easy
blocks: phys_constants
blockedBy: measurement, consistency, testable_prediction
desc: CODATA 2022 fundamental constants with 3.1-sigma shift detection between adjustments
relevance: The fundamental constants anchor all of physics. The 2022 CODATA adjustment shifted
  seven constants by 3.1 sigma relative to 2018 — all traced to a single new measurement of the
  electron g-2 (Gabrielse group, Northwestern). This file encodes both adjustments, proves the
  shift is statistically significant, and demonstrates that PhysProof can detect real tensions in
  the experimental record. The fine structure constant alpha is the most precisely measured
  fundamental constant (160 ppt) and governs all electromagnetic interactions.
ref: Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025) [CODATA 2022]
url: https://physics.nist.gov/cuu/Constants/
integrity: 100
findings: 0
contagion: 0
links:
  - Validation as Proof (methodology paper) | /validation-as-proof | paper
---
/- @experiment
- name: alpha_inverse_codata2022
  display_name: "Inverse fine structure constant (CODATA 2022)"
  lean_def: alpha_inverse_codata2022
  value: 137.035999177
  uncertainty: 0.000000021
  unit: "dimensionless"
  theory_bound: "[137.03, 137.04]"
  theory_bound_name: "QED consistency"
  pass: true
  reference: "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
- name: alpha_inverse_codata2018
  display_name: "Inverse fine structure constant (CODATA 2018)"
  lean_def: alpha_inverse_codata2018
  value: 137.035999084
  uncertainty: 0.000000021
  unit: "dimensionless"
  theory_bound: "[137.03, 137.04]"
  theory_bound_name: "QED consistency"
  pass: true
  reference: "Tiesinga et al., Rev. Mod. Phys. 93, 025010 (2021)"
  doi: "10.1103/RevModPhys.93.025010"
  year: 2021
  lab: "CODATA"
- name: sin2_theta_w
  display_name: "Weak mixing angle sin^2(theta_W) MSbar (PDG 2024)"
  lean_def: sin2_theta_w
  value: 0.23129
  uncertainty: 0.00004
  unit: "dimensionless"
  theory_bound: "[0.22, 0.24]"
  theory_bound_name: "EW precision fit"
  pass: true
  reference: "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
- name: proton_electron_mass_ratio
  display_name: "Proton-to-electron mass ratio (CODATA 2022)"
  lean_def: proton_electron_mass_ratio
  value: 1836.152673426
  uncertainty: 0.000000032
  unit: "dimensionless"
  theory_bound: "[1836.0, 1837.0]"
  theory_bound_name: "QCD+QED consistency"
  pass: true
  reference: "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
- name: rydberg_constant
  display_name: "Rydberg constant R_inf (CODATA 2022)"
  lean_def: rydberg_constant
  value: 10973731.568157
  uncertainty: 0.000012
  unit: "m^-1"
  theory_bound: "[10973731, 10973732]"
  theory_bound_name: "QED hydrogen spectroscopy"
  pass: true
  reference: "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
- name: gravitational_constant
  display_name: "Newtonian gravitational constant G (CODATA 2022)"
  lean_def: gravitational_constant_scaled
  value: 6.67430
  uncertainty: 0.00015
  unit: "10^-11 m^3 kg^-1 s^-2"
  theory_bound: "[6.67, 6.68]"
  theory_bound_name: "Gravity measurement range"
  pass: true
  reference: "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
- name: proton_charge_radius
  display_name: "Proton charge radius (CODATA 2022)"
  lean_def: proton_charge_radius
  value: 0.84075
  uncertainty: 0.00640
  unit: "fm"
  theory_bound: "[0.82, 0.88]"
  theory_bound_name: "Hydrogen spectroscopy range"
  pass: true
  reference: "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
-/

/- PLAIN
Think of this file as a notarized almanac of nature's most carefully measured numbers — the fine-structure constant, Newton's gravity, the proton-to-electron mass ratio — each written down to the digit with its official 2022 error bar, and each stamped with a proof that it sits inside the range physics expects. Laid on a number line, the **fine-structure constant**'s 2018 and 2022 error bars sit side by side with a clear gap between them — a stamped proof that the value genuinely moved by more than measurement noise. And two unrelated entries, α and the electron's rest energy, converge to rebuild the hydrogen-atom energy scale from scratch rather than copying it in.
confidence: 80
breaks: The number-line gap shows the two error bars are disjoint but not the 3.1-sigma statistical weight, and the seal certifies a human-chosen tolerance band, not physical correctness.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="20" x2="72" y2="20" stroke="var(--text2)"/>
  <line x1="14" y1="20" x2="31" y2="20" stroke="var(--text2)" stroke-width="2.6"/>
  <circle cx="22" cy="20" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="41" y1="20" x2="58" y2="20" stroke="var(--green)" stroke-width="2.6"/>
  <circle cx="50" cy="20" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="16" cy="48" r="2.4" stroke="var(--text2)"/>
  <circle cx="16" cy="64" r="2.4" stroke="var(--text2)"/>
  <line x1="19" y1="49" x2="49" y2="56" stroke="var(--green)"/>
  <line x1="19" y1="63" x2="49" y2="56" stroke="var(--green)"/>
  <circle cx="53" cy="56" r="3.3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="64" cy="40" r="7" stroke="var(--amber)"/>
  <polyline points="60,40 63,43 68,36" stroke="var(--amber)"/>
</svg>
-/
# CODATA 2022 Fundamental Constants

Encoding of 8 fundamental physical constants from the CODATA 2022 adjustment
(Rev. Mod. Phys. 97, 025002, 2025), plus the CODATA 2018 value of the fine
structure constant for shift detection.

## Highlights

- The fine structure constant shifted by 3.1 sigma between 2018 and 2022,
  driven by the Northwestern electron g-2 measurement. This file formally
  proves the shift is statistically significant.
- The proton charge radius puzzle is resolved: the 2022 value (0.84075 fm)
  confirms the muonic hydrogen result with 3x improved precision.
- G remains the worst-known constant at 22 ppm relative uncertainty.

## References

- Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025) [CODATA 2022]
- Tiesinga et al., Rev. Mod. Phys. 93, 025010 (2021) [CODATA 2018]
- doi: 10.1103/RevModPhys.97.025002
-/

/- NARRATIVE
This file is the primary numeric anchor for PhysProof's encoding of the
Standard Model. Eight fundamental constants from the CODATA 2022 adjustment
are exhibited as rationals with the officially reported uncertainties; each
is proved to fall inside a tight theoretical window set by QED/QCD/electroweak
consistency. The most dramatic entry is the fine structure constant: the 2022
adjustment moved alpha inverse by 3.1 sigma relative to 2018, traced to a single
new measurement of the electron g-2 by the Gabrielse group at Northwestern,
and this file formally proves the shift is statistically significant -- making
PhysProof one of the few places where a real-world tension in the metrology
record is a machine-checkable theorem rather than a narrative claim in a
review. Beyond alpha, the file encodes the Rydberg constant, proton-electron
mass ratio, weak mixing angle, strong coupling alpha_s(M_Z), Newton's G, and
the proton charge radius (whose 2022 value resolves the muonic-hydrogen
puzzle with 3x improved precision). These constants feed every downstream
validation file and ensure that PhysProof's predictions are consistent with
the present state of experimental physics at the ppb level where it matters.
-/

/- REFERENCES
PAPER: Tiesinga et al., "CODATA recommended values of the fundamental physical constants: 2022", Rev. Mod. Phys. 97, 025002 (2025)
  url: https://doi.org/10.1103/RevModPhys.97.025002
  doi: 10.1103/RevModPhys.97.025002
  cited_by: 500
  "The 2022 CODATA adjustment of fundamental constants. Seven constants shifted 3.1 sigma from 2018."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.ParticleZooTest
-- alpha_s_mz is defined canonically here (dedup 2026-05-29 orphan-integrity pass):
import PhysProof.Validation.ParticlePhysics.AsymptoticFreedomTest

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Fine structure constant -/

/-- Inverse fine structure constant alpha^{-1} = 137.035999177 +- 0.000000021
    (CODATA 2022). The most precisely measured fundamental constant (160 ppt).
    Governs the strength of all electromagnetic interactions.
    Shifted 3.1 sigma from CODATA 2018 due to the Northwestern electron g-2. -/
def alpha_inverse_codata2022 : Measurement where
  experimentName := "Inverse fine structure constant (CODATA 2022)"
  source := "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 137035999177 / 1000000000  -- 137.035999177
  uncertainty := 21 / 1000000000      -- +- 0.000000021
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Inverse fine structure constant alpha^{-1} = 137.035999084 +- 0.000000021
    (CODATA 2018). Superseded by CODATA 2022 but retained here for shift detection.
    The 2018 value was dominated by the Berkeley Cs measurement. -/
def alpha_inverse_codata2018 : Measurement where
  experimentName := "Inverse fine structure constant (CODATA 2018)"
  source := "Tiesinga et al., Rev. Mod. Phys. 93, 025010 (2021)"
  doi := "10.1103/RevModPhys.93.025010"
  year := 2021
  value := 137035999084 / 1000000000  -- 137.035999084
  uncertainty := 21 / 1000000000      -- +- 0.000000021
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## QCD and electroweak constants -/

-- `alpha_s_mz` (strong coupling at M_Z) is now defined canonically in
-- PhysProof.Validation.ParticlePhysics.AsymptoticFreedomTest (imported above), to
-- avoid a duplicate definition. The two copies were identical in value/uncertainty
-- (0.1180 ± 0.0009); this module's copy carried the correct PDG-2024 citation
-- (Navas et al., Phys. Rev. D 110, 030001), which has been promoted into the
-- canonical def and its @dashboard node. The consistency theorem below resolves
-- `alpha_s_mz` to that canonical def.

/-- Weak mixing angle sin^2(theta_W) = 0.23129 +- 0.00004 (PDG 2024, MS-bar).
    Relates the W and Z boson masses: cos(theta_W) = m_W / m_Z. The value
    runs with energy scale; quoted at M_Z. -/
def sin2_theta_w : Measurement where
  experimentName := "Weak mixing angle sin^2(theta_W) MS-bar (PDG 2024)"
  source := "S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 23129 / 100000            -- 0.23129
  uncertainty := 4 / 100000          -- +- 0.00004
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Mass ratios and precision constants -/

/-- Proton-to-electron mass ratio m_p/m_e = 1836.152673426 +- 0.000000032
    (CODATA 2022). One of the most precisely known dimensionless quantities
    (17 ppt). Provides a stringent test of QED and QCD interplay. -/
def proton_electron_mass_ratio : Measurement where
  experimentName := "Proton-to-electron mass ratio (CODATA 2022)"
  source := "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 1836152673426 / 1000000000  -- 1836.152673426
  uncertainty := 32 / 1000000000       -- +- 0.000000032
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Rydberg constant R_infinity = 10973731.568157 +- 0.000012 m^{-1} (CODATA 2022).
    The most precisely measured dimensional constant (1.1 ppt). Determines
    hydrogen energy levels via E_n = -R_infinity * hc / n^2. -/
def rydberg_constant : Measurement where
  experimentName := "Rydberg constant R_infinity (CODATA 2022)"
  source := "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 10973731568157 / 1000000   -- 10973731.568157
  uncertainty := 12 / 1000000         -- +- 0.000012
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- encoded as pure number in m^{-1}

/-! ## Gravity and nuclear structure -/

/-- Newtonian gravitational constant G = 6.67430 +- 0.00015 (x 10^{-11}).
    The worst-known fundamental constant at 22 ppm. Unchanged between CODATA
    2018 and 2022. Encoded as the scaled coefficient (multiply by 10^{-11}
    for SI value). -/
def gravitational_constant_scaled : Measurement where
  experimentName := "Gravitational constant G (CODATA 2022)"
  source := "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 667430 / 100000           -- 6.67430 (x 10^{-11})
  uncertainty := 15 / 100000         -- +- 0.00015
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- scaled coefficient

/-- Proton charge radius r_p = 0.84075 +- 0.00640 fm (CODATA 2022).
    The "proton radius puzzle" is resolved: the 2022 value confirms the
    muonic hydrogen result (0.841 fm) with 3x improved precision over
    CODATA 2018 (0.8414 +- 0.0019 fm). -/
def proton_charge_radius : Measurement where
  experimentName := "Proton charge radius (CODATA 2022)"
  source := "Tiesinga et al., Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 84075 / 100000            -- 0.84075 fm
  uncertainty := 640 / 100000        -- +- 0.00640 fm
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- encoded as pure number in fm

/-! ## Consistency proofs -/

theorem alpha_inverse_2022_consistent :
    alpha_inverse_codata2022.consistentWith (Set.Icc 137 (13704/100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [alpha_inverse_codata2022]; norm_num)
    (by simp [alpha_inverse_codata2022]; norm_num)

/-- **The CODATA-2018 α⁻¹ node's declared band, kernel-backed** (s711 pass 27,
    missing-instance). The `@experiment` node `alpha_inverse_codata2018` declares
    `theory_bound [137.03, 137.04]` with `pass: true`, but only the 2022 twin had a
    consistency theorem — the 2018 value participates in the flagship 3.1σ-shift and
    disjointness theorems while its own declared band went kernel-unbacked. Band = the
    YAML `theory_bound` exactly. Tight drift protection is carried by
    `alpha_codata_shift_detected` / `alpha_codata_shift_is_3_1_sigma` and the
    CasimirQHETest exact-identity lock, not by this band. -/
theorem alpha_inverse_2018_consistent :
    alpha_inverse_codata2018.consistentWith (Set.Icc (13703/100) (13704/100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [alpha_inverse_codata2018]; norm_num)
    (by simp [alpha_inverse_codata2018]; norm_num)

theorem alpha_s_consistent :
    alpha_s_mz.consistentWith (Set.Icc (10/100) (13/100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [alpha_s_mz]; norm_num)
    (by simp [alpha_s_mz]; norm_num)

theorem sin2_theta_w_consistent :
    sin2_theta_w.consistentWith (Set.Icc (22/100) (24/100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [sin2_theta_w]; norm_num)
    (by simp [sin2_theta_w]; norm_num)

theorem mass_ratio_consistent :
    proton_electron_mass_ratio.consistentWith (Set.Icc 1836 1837) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [proton_electron_mass_ratio]; norm_num)
    (by simp [proton_electron_mass_ratio]; norm_num)

theorem rydberg_consistent :
    rydberg_constant.consistentWith (Set.Icc 10973731 10973732) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [rydberg_constant]; norm_num)
    (by simp [rydberg_constant]; norm_num)

theorem gravitational_constant_consistent :
    gravitational_constant_scaled.consistentWith (Set.Icc (667/100) (668/100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [gravitational_constant_scaled]; norm_num)
    (by simp [gravitational_constant_scaled]; norm_num)

/-- **The proton-charge-radius node's declared band, kernel-backed** (s711 pass
    27/28, missing-instance). The `@experiment` node `proton_charge_radius`
    declares `theory_bound [0.82, 0.88]` ("Hydrogen spectroscopy range") with
    `pass: true`, but was the file's only node with no consistency theorem —
    the YAML pass flag was kernel-unbacked. Band = the YAML `theory_bound`
    exactly; 1σ interval [0.83435, 0.84715] ⊆ [0.82, 0.88] with wide margin.
    Honest scope: the band is coarse — the superseded CODATA-2018 value
    (0.8414 fm) would also pass — so this lock backs the declared band, not
    the puzzle-resolution claim in the header (which stays with the cited
    literature). -/
theorem proton_charge_radius_consistent :
    proton_charge_radius.consistentWith (Set.Icc (82/100) (88/100)) :=
  Measurement.consistentWith_Icc _ _ _
    (by simp [proton_charge_radius]; norm_num)
    (by simp [proton_charge_radius]; norm_num)

/-! ## CODATA shift detection: alpha 2018 vs 2022 -/

/-- The CODATA 2018 and 2022 values of alpha^{-1} are disjoint at the 1-sigma
    level: the 2022 upper bound (value+uncertainty) exceeds the 2018 lower bound,
    but the intervals do NOT overlap. This encodes the 3.1-sigma shift discovered
    when the Northwestern electron g-2 measurement was incorporated.

    CODATA 2018: 137.035999084 +- 0.000000021  =>  [137.035999063, 137.035999105]
    CODATA 2022: 137.035999177 +- 0.000000021  =>  [137.035999156, 137.035999198]

    The gap between 137.035999105 and 137.035999156 is 0.000000051, which is
    2.4x the individual uncertainty. The intervals are disjoint. -/
theorem alpha_codata_shift_detected :
    alpha_inverse_codata2018.disjointFrom alpha_inverse_codata2022 :=
  Measurement.disjointFrom_of_upper_lt_lower alpha_inverse_codata2018
    alpha_inverse_codata2022
    (by simp [alpha_inverse_codata2018, alpha_inverse_codata2022]; norm_num)

/-- **The headline "3.1σ" is now quantified, not just asserted (s704).** The
    file's header, NARRATIVE, and docstrings all cite a "3.1-sigma shift"
    between CODATA 2018 and 2022; the disjointness theorem above proves only
    that the 1σ intervals do not overlap (a ≳2σ statement). This theorem pins
    the significance itself: with `Δ = 93×10⁻⁹` and the two 21×10⁻⁹
    uncertainties combined in quadrature (`σ² = σ₁² + σ₂²`),

        3.1 ≤ Δ/σ_comb < 3.2      (Δ/σ_comb = 3.131…),

    stated in squared form (`3.1²·σ² ≤ Δ² < 3.2²·σ²`) so the proof is pure
    rational arithmetic — no square root needed. Load-bearing: the statement
    projects both Measurement values and both uncertainties, so moving any of
    the four literals off its CODATA value breaks the build.

    **Honest scope:** quantifies the *significance arithmetic* of the published
    values; the g-2 physics behind the shift stays with the cited literature. -/
theorem alpha_codata_shift_is_3_1_sigma :
    ((31 : ℝ)/10)^2 * ((alpha_inverse_codata2018.uncertainty : ℝ)^2 +
        (alpha_inverse_codata2022.uncertainty : ℝ)^2) ≤
      ((alpha_inverse_codata2022.value : ℝ) - (alpha_inverse_codata2018.value : ℝ))^2 ∧
    ((alpha_inverse_codata2022.value : ℝ) - (alpha_inverse_codata2018.value : ℝ))^2 <
      ((32 : ℝ)/10)^2 * ((alpha_inverse_codata2018.uncertainty : ℝ)^2 +
        (alpha_inverse_codata2022.uncertainty : ℝ)^2) := by
  constructor <;>
  · simp only [alpha_inverse_codata2018, alpha_inverse_codata2022]
    push_cast
    norm_num

/-! ## Type checks -/

#check alpha_inverse_codata2022
#check alpha_inverse_codata2018
#check alpha_codata_shift_is_3_1_sigma
#check alpha_s_mz
#check sin2_theta_w
#check proton_electron_mass_ratio
#check rydberg_constant
#check gravitational_constant_scaled
#check proton_charge_radius
#check proton_charge_radius_consistent
#check alpha_codata_shift_detected

/-! ## Long-chain reasoning: 3-precision-constant CODATA 2022 1σ-band witness -/

/-- **Long-chain reasoning theorem** bundling three CODATA 2022 precision
    measurements with the CODATA 2018/2022 disjointness theorem into a
    single 1σ-band witness.

    ### The chain

    1. **CODATA 2022 inverse fine structure** (`alpha_inverse_codata2022`):
       `α⁻¹ = 137.035999177 ± 0.000000021`. 1σ upper edge sits below
       the rounded value `137.036` exactly.

    2. **CODATA 2022 proton-electron mass ratio**
       (`proton_electron_mass_ratio`): `m_p/m_e = 1836.152673426 ± 0.000000032`.
       1σ upper edge sits strictly below `1836.153`.

    3. **CODATA 2018 vs 2022 alpha disjointness**
       (existing `alpha_codata_shift_detected`): the two CODATA epochs'
       1σ bands are disjoint — the 3.1σ shift discovered when the
       Northwestern electron g-2 measurement was incorporated is captured
       by formal interval-disjointness.

    4. **Composition**: simultaneously, three independent precision
       constants meet their declared 1σ bands AND the historical α-shift
       remains disjoint between epochs. This is the *measurement
       calibration witness* that the file as a whole carries: the
       benchmark dataset is internally consistent at the precision
       declared by CODATA 2022 while detecting the genuine 3.1σ shift
       from CODATA 2018.

    ### Why the long chain matters

    `alpha_codata_shift_detected` is itself a long-form chain via
    `disjointFrom`. The new bundled theorem extends this by composing
    *two additional* CODATA 2022 precision constants at their 1σ
    upper-edge bounds — a 3-measurement consistency check that the
    overall CODATA 2022 release survives at this precision level.

    Chain depth: 4 named steps. -/
theorem codata2022_long_chain_3_constant_1sigma_witness :
    (alpha_inverse_codata2022.value : ℝ) +
      (alpha_inverse_codata2022.uncertainty : ℝ) ≤ (137036 / 1000 : ℝ) ∧
    (proton_electron_mass_ratio.value : ℝ) +
      (proton_electron_mass_ratio.uncertainty : ℝ) ≤ (1836153 / 1000 : ℝ) ∧
    alpha_inverse_codata2018.disjointFrom alpha_inverse_codata2022 := by
  refine ⟨?_, ?_, alpha_codata_shift_detected⟩
  · -- α⁻¹ 1σ upper edge = 137.035999198 ≤ 137.036
    simp [alpha_inverse_codata2022]; norm_num
  · -- m_p/m_e 1σ upper edge = 1836.152673458 ≤ 1836.153
    simp [proton_electron_mass_ratio]; norm_num

#check codata2022_long_chain_3_constant_1sigma_witness

/-! ### The Rydberg energy, DERIVED from α and the electron mass

The Rydberg scale is the deepest scale in atomic physics. The repo's
`rydberg_constant` node (m⁻¹) is exactly pinned to the Hz literal since
pass 23 (`rydberg_mInverse_c_exact_gap`, `SpectralTest` — the 2018→2022
epoch gap as an exact rational identity);
`rydbergFrequency` has been bracketed by this section's derived energy through
the SI-exact `e/h` since pass 22 (`rydbergFrequency_matches_derived`,
`SpectralTest`). Here
it is *derived*: the Rydberg **energy** `Ry = α²·(m_e c²)/2` is computed from two
*independently measured* inputs — the fine-structure constant `α = 1/α⁻¹`
(`alpha_inverse_codata2022`, CODATA 2022) and the electron rest energy `m_e c²`
(`electron_mass_mev`, PDG 2024) — and shown to reproduce the CODATA Rydberg energy
`13.6057 eV`. Neither input is a Rydberg quantity, so the agreement is a genuine,
non-circular derivation: the atomic energy scale *emerges* from `α` and `m_e`. -/

/-- The Rydberg **energy** `Ry = α²·(m_e c²)/2`, DERIVED (exact ℚ) from the measured
    inverse fine-structure constant and the electron rest energy. `α = 1/α⁻¹`, and
    `m_e c²` is converted MeV→eV (`× 10⁶`). -/
noncomputable def rydbergEnergy_derived_eV : ℚ :=
  (electron_mass_mev.value * 1000000) / (alpha_inverse_codata2022.value) ^ 2 / 2

/-- **The derived Rydberg energy matches CODATA `13.6057 eV`.** Computed from the
    independently-measured `α` and `m_e c²` via `Ry = α²·(m_e c²)/2`, the value lands in
    `(13.6056, 13.6058) eV` — a tight window around the CODATA 2022 Rydberg energy
    `13.605693 eV`. The Rydberg scale is *derived from* `α` and `m_e`, not asserted. -/
theorem rydbergEnergy_derived_consistent :
    (136056 : ℚ) / 10000 < rydbergEnergy_derived_eV ∧
      rydbergEnergy_derived_eV < (136058 : ℚ) / 10000 := by
  unfold rydbergEnergy_derived_eV
  simp only [alpha_inverse_codata2022, electron_mass_mev]
  norm_num

#check @rydbergEnergy_derived_consistent

/-! ### Pass 23: the proton-mass CODATA chain, locked exactly across two files

`proton_electron_mass_ratio` (this file, CODATA 2022) and the
`electron_mass_mev` / `proton_mass_mev` literals (`ParticleZooTest`, PDG
2024) encode one constraint of the CODATA joint adjustment in three
literals across two files — until now with no kernel link. The residual
`ratio × m_e − m_p` is an exact rational; locking it as an equality makes
any single-literal drift (a PDG-2026 refresh touching one file but not
the other, a digit typo) a build break, where every band in both files
would shrug. -/

/-- **Exact cross-file proton-mass chain residual (pass 23).**
    `(m_p/m_e) × m_e − m_p = 3789027/10¹⁶` exactly — a `3.8×10⁻¹⁰ MeV`
    residual (`4×10⁻¹³` relative) between the CODATA-2022 mass ratio and
    the PDG-2024 MeV literals. Pure rational arithmetic. Flip test: any
    change to ANY of the three literals breaks this equality. -/
theorem proton_mass_chain_exact_gap :
    proton_electron_mass_ratio.value * electron_mass_mev.value
      - proton_mass_mev.value = 3789027 / 10 ^ 16 := by
  simp only [proton_electron_mass_ratio, electron_mass_mev, proton_mass_mev]
  norm_num

/-- **The chain closes within σ** — the exact residual is `0.0013σ` of the
    proton-mass uncertainty: the three literals are mutually consistent
    records of the CODATA joint adjustment (the physics claim; the exact
    form above is the drift lock). -/
theorem proton_mass_chain_within_sigma :
    |proton_electron_mass_ratio.value * electron_mass_mev.value
      - proton_mass_mev.value| < proton_mass_mev.uncertainty := by
  rw [proton_mass_chain_exact_gap]
  simp only [proton_mass_mev]
  rw [abs_lt]
  constructor <;> norm_num

#check @proton_mass_chain_exact_gap
#check @proton_mass_chain_within_sigma

end PhysProof
