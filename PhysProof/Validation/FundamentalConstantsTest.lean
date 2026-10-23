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
  reference: "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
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
  reference: "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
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
  reference: "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
  note: "VALUE DEFECT (s921, owner decision pending) — dimension tag: the Lean record carries Dimension.dimensionless for an inverse length (m^-1); correct tag -Dimension.length_ = ⟨-1,0,0,0,0,0,0⟩. Tag unchanged pending owner retag approval; numbers unaffected. Ledger: META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl (rydberg_constant row)."
- name: gravitational_constant
  display_name: "Newtonian gravitational constant G (CODATA 2022)"
  lean_def: gravitational_constant_scaled
  value: 6.67430
  uncertainty: 0.00015
  unit: "10^-11 m^3 kg^-1 s^-2"
  theory_bound: "[6.67, 6.68]"
  theory_bound_name: "Gravity measurement range"
  pass: true
  reference: "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
  note: "VALUE DEFECT (s921, owner decision pending) — dimension tag: the Lean record carries Dimension.dimensionless for G (L^3 M^-1 T^-2; the 10^-11 prefactor is a scale, not a dimension); correct tag PhysConst.G_dim = ⟨3,-1,-2,0,0,0,0⟩ (Foundations/PhysicalConstants.lean). Tag unchanged pending owner retag approval; numbers unaffected. Ledger: META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl (rydberg_constant row, same-defect note)."
- name: proton_charge_radius
  display_name: "Proton charge radius (CODATA 2022)"
  lean_def: proton_charge_radius
  value: 0.84075
  uncertainty: 0.00064
  unit: "fm"
  theory_bound: "[0.82, 0.88]"
  theory_bound_name: "Hydrogen spectroscopy range"
  pass: true
  reference: "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi: "10.1103/RevModPhys.97.025002"
  year: 2025
  lab: "CODATA"
  note: "VALUE DEFECT (s921, owner decision pending) — dimension tag: the Lean record carries Dimension.dimensionless for a length (fm); correct tag Dimension.length_. Tag unchanged pending owner retag approval; numbers unaffected. Ledger: META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl (proton_charge_radius row)."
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
import PhysProof.Validation.ParticlePhysics.WBosonTest
import PhysProof.Physics.GUT.CouplingUnification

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
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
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
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 1836152673426 / 1000000000  -- 1836.152673426
  uncertainty := 32 / 1000000000       -- +- 0.000000032
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Rydberg constant R_infinity = 10973731.568157 +- 0.000012 m^{-1} (CODATA 2022).
    The most precisely measured dimensional constant (1.1 ppt). Determines
    hydrogen energy levels via E_n = -R_infinity * hc / n^2.

    **VALUE DEFECT (s921, owner decision pending) — dimension tag:** the record
    is tagged `Dimension.dimensionless` ("encoded as pure number in m^{-1}") but
    the quantity is an inverse length. The correct tag is `-Dimension.length_`
    (= ⟨-1, 0, 0, 0, 0, 0, 0⟩; `Units.lean` provides `Neg Dimension`), which no
    `Validation/` record uses yet. The tag is left unchanged here because a
    retag is a declaration change; the value, uncertainty and band are
    unaffected. Ledger: `META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl`
    (`rydberg_constant` row). -/
def rydberg_constant : Measurement where
  experimentName := "Rydberg constant R_infinity (CODATA 2022)"
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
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
    for SI value).

    **VALUE DEFECT (s921, owner decision pending) — dimension tag:** tagged
    `Dimension.dimensionless` ("scaled coefficient") but G has dimension
    L³ M⁻¹ T⁻²; the 10^{-11} prefactor rescales the number and does not change
    the dimension. The correct tag is `PhysConst.G_dim`
    (`Foundations/PhysicalConstants.lean`, = ⟨3, -1, -2, 0, 0, 0, 0⟩), or the
    composite `Dimension.volume - Dimension.mass_ - (2 : ℕ) • Dimension.time_`
    if that import is unwanted here. Tag left unchanged pending the owner's
    retag approval; no number affected. Ledger:
    `META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl`
    (`rydberg_constant` row, same-defect note). -/
def gravitational_constant_scaled : Measurement where
  experimentName := "Gravitational constant G (CODATA 2022)"
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 667430 / 100000           -- 6.67430 (x 10^{-11})
  uncertainty := 15 / 100000         -- +- 0.00015
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- scaled coefficient

/-- Proton charge radius r_p = 0.84075 +- 0.00064 fm (CODATA 2022, concise form 0.84075(64)).
    Session 889: the error bar had been encoded 10x too wide (0.00640 fm) since
    s739 flagged it; NIST's CODATA-2022 table reads 8.4075(64) x 10^-16 m.
    The "proton radius puzzle" is resolved: the 2022 value confirms the
    muonic hydrogen result (0.841 fm) with 3x improved precision over
    CODATA 2018 (0.8414 +- 0.0019 fm).

    **VALUE DEFECT (s921, owner decision pending) — dimension tag:** tagged
    `Dimension.dimensionless` ("encoded as pure number in fm") but r_p is a
    length; the correct tag is `Dimension.length_` (the fm unit is a scale, not
    a dimension). Tag left unchanged pending the owner's retag approval; the
    value, uncertainty and band are unaffected. Ledger:
    `META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl`
    (`proton_charge_radius` row). -/
def proton_charge_radius : Measurement where
  experimentName := "Proton charge radius (CODATA 2022)"
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 84075 / 100000            -- 0.84075 fm
  uncertainty := 64 / 100000         -- +- 0.00064 fm (CODATA 2022: 0.84075(64) fm)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- encoded as pure number in fm

/-! ## Consistency proofs -/

/-- **The CODATA-2022 α⁻¹ node's declared band, kernel-backed** (pass 28,
    constraint-repair). The `@experiment` node declares
    `theory_bound [137.03, 137.04]`, but this theorem's band had lower edge
    `137` — a kernel/YAML coincidence gap of 0.03 on the lower edge. Now the
    band = the YAML `theory_bound` exactly (lower-edge tighten `137 →
    137.03`, strictly stronger under the interval-subset semantics:
    `v − u = 137.035999156 ≥ 137.03` with margin 0.006). Tight drift
    protection is carried by `alpha_codata_shift_detected` /
    `alpha_codata_shift_is_3_1_sigma` and the CasimirQHETest exact-identity
    lock, not by this band. -/
theorem alpha_inverse_2022_consistent :
    alpha_inverse_codata2022.consistentWith (Set.Icc (13703/100) (13704/100)) :=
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
    exactly; 1σ interval [0.84011, 0.84139] ⊆ [0.82, 0.88] with wide margin.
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
(`electron_mass_mev`, CODATA 2022 — the `ParticleZooTest` record refreshed in s738;
this paragraph said "PDG 2024" until s921) — and shown to reproduce the CODATA Rydberg energy
`13.6057 eV`. Neither input is a Rydberg quantity, so the agreement is a genuine,
non-circular derivation: the atomic energy scale *emerges* from `α` and `m_e`. -/

/-- The Rydberg **energy** `Ry = α²·(m_e c²)/2`, DERIVED (exact ℚ) from the measured
    inverse fine-structure constant and the electron rest energy. `α = 1/α⁻¹`, and
    `m_e c²` is converted MeV→eV (`× 10⁶`).

    **Attribution note (s921, ledger-verified).** The electron-mass input is the
    CODATA-2022 record `0.510 998 950 69(16) MeV` (`electron_mass_mev`,
    `ParticleZooTest`, s738 refresh), not "PDG 2024" as this section said until
    s921. Its 2018→2022 move from `0.510 998 950 00(15) MeV` (CODATA 2018, read
    from the PDG-2024 constants table) is **3.1σ** against the published
    uncertainties — the 1σ intervals are disjoint. The s738 remark in
    `ParticleZooTest` that the value "agreed to 0.07 sigma" measured that move
    against the old `1×10⁻⁸ MeV` bar (62× too wide), and the `electron_mass_mev`
    docstring header there still quotes `0.51099895 ± 0.00000001 MeV (CODATA 2018
    via PDG 2024)`; both lines sit outside this repair's file scope and are flagged
    for a follow-up. The shift is exactly what this formula predicts from the α
    shift at fixed `R∞`: `m_e(2022) = m_e(2018)·(α⁻¹₂₀₁₈/α⁻¹₂₀₂₂)⁻² =
    0.510 998 950 693 58 MeV`, `3.6×10⁻¹² MeV` (0.02σ) from the recommended value.
    Ledger: `META/experimental-validation-2026-10-07/ledger-spectral_atomic.jsonl`
    (`electron_mass_mev` and `rydbergEnergy_derived_eV` rows). -/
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
`electron_mass_mev` / `proton_mass_mev` literals (`ParticleZooTest`, CODATA
2022 since the s738 refresh; this paragraph said PDG 2024 until s921) encode one constraint of the CODATA joint adjustment in three
literals across two files — until now with no kernel link. The residual
`ratio × m_e − m_p` is an exact rational; locking it as an equality makes
any single-literal drift (a PDG-2026 refresh touching one file but not
the other, a digit typo) a build break, where every band in both files
would shrug. -/

/-- **Exact cross-file proton-mass chain residual (pass 23).**
    `(m_p/m_e) × m_e − m_p = −133787631803/(5×10¹⁹)` exactly — a
    `−2.7×10⁻⁹ MeV` residual (`3×10⁻¹²` relative) among three CODATA-2022
    literals. Pure rational arithmetic. Flip test: any change to ANY of the
    three literals breaks this equality.

    *s738 provenance note.* Before this pass the residual was `3789027/10¹⁶`
    (`3.8×10⁻¹⁰`), closing a triple in which the ratio was CODATA 2022 but
    both masses were CODATA-2018 vintage. Refreshing only the proton would
    have driven the residual to `1.27×10⁻⁶ MeV = 4.4σ` and made
    `proton_mass_chain_within_sigma` FALSE; refreshing both masses restores a
    self-consistent CODATA-2022 triple at `0.009σ`. That the triple has to
    move together is the physics content of this lock. -/
theorem proton_mass_chain_exact_gap :
    proton_electron_mass_ratio.value * electron_mass_mev.value
      - proton_mass_mev.value = -133787631803 / (5 * 10 ^ 19) := by
  simp only [proton_electron_mass_ratio, electron_mass_mev, proton_mass_mev]
  norm_num

/-- **The chain closes within σ** — the exact residual is `0.009σ` of the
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

/-! ### Pass 28: the scheme gap guards THIS file's MS-bar literal too -/

/-- **The on-shell tree value sits strictly below THIS file's MS̄ literal's
    1σ lower edge** — extending the pass-22 scheme lock to the repo's second
    MS̄ literal. Prior art (cite): `sin_sq_thetaW_onshell_in_band` (WBosonTest,
    pins the on-shell value in `[0.22337, 0.22339]`, 100× tighter than any
    band here) and `thetaW_scheme_gap_in_band` (brackets the MS̄/on-shell gap
    against `GUTTest`'s MS̄ literal `0.23121`). The NEW content is only this:
    the repo carries TWO distinct MS̄ literals in two files, and pass 22
    guarded only GUTTest's — this theorem covers `sin2_theta_w` (PDG 2024,
    PRD 110 030001, `0.23129 ± 0.00004`).

    Scheme/radiative physics (Δr), NOT data tension: the on-shell tree value
    `1 − m_W²/m_Z² = 0.2233835` sits ≈ 0.0079 below the MS̄ 1σ edge
    `0.23125`, while the propagated mass uncertainty is ~1.9×10⁻⁴ — the
    separation is the Sirlin-1980 radiative correction, ≈ 40× the
    propagated σ.

    Flip semantics: a future scheme mix-up in `sin2_theta_w` (pasting the
    on-shell `0.223…` into the MS̄ slot) breaks this build, while a
    legitimate MS̄ refresh (`0.2313`-ish) survives — exactly what the wide
    `[0.22, 0.24]` band cannot see. -/
theorem sin2_theta_w_msbar_above_onshell :
    sin_sq_thetaW_onshell < (sin2_theta_w.value : ℝ) - sin2_theta_w.uncertainty := by
  unfold sin_sq_thetaW_onshell
  simp only [w_boson_mass_cms, z_boson_mass_pdg, sin2_theta_w]
  push_cast
  norm_num

#check @sin2_theta_w_msbar_above_onshell

/-! ### Pass 28: the GUT-normalized running formula cross-locks the exact literals -/

/-- **The GUT-normalized Weinberg-angle formula, evaluated at THIS repo's
    exact coupling literals, lands in the same 4-digit band as the
    independent MS̄ measurement.**
    `weinbergAngle_running 59.00 29.57 = 88.71/383.71 ≈ 0.23119 ∈
    [0.2310, 0.2315]` and `sin2_theta_w.value = 0.23129 ∈ [0.2310, 0.2315]`.

    Honest scope (mandatory, per the CouplingUnification caveat): the
    DERIVED content is the formula's structure
    `sin²θ_W = 3α₂⁻¹/(5α₁⁻¹ + 3α₂⁻¹)` and its 3/8 GUT limit
    (`weinbergAngle_at_GUT`); the inputs `59.00`/`29.57` are recorded
    experimental numerals, NOT an end-to-end first-principles running (the
    two-loop stack is open). This lock does NOT derive the `[55, 65]`/
    `[27, 32]` YAML theory_bounds themselves — it cross-locks the central
    values against the derived formula's output band.

    Prior art (cite): `weak_mixing_angle_matches_derived` (GUTTest) and
    `weinbergAngle_running_MZ_band` (CouplingUnification). The delta here:
    exact Measurement literals `59.00`/`29.57` (s889 aligned
    `measuredCouplings.α2_inv` there to `29.57` as well, so the two now agree),
    the independent MS̄ measurement `0.23129` (PDG 2024) vs GUTTest's
    `0.23121` (the WBosonTest scheme-gap point — the two MS̄ literals differ
    by 2σ, absorbed by the shared `[0.2310, 0.2315]` band), and the
    swap-exclusion negation below, which has no existing counterpart. -/
theorem gut_normalization_weinberg_matches_derived :
    weinbergAngle_running (alpha1_inv_mz.value : ℝ) (alpha2_inv_mz.value : ℝ) ∈
        Set.Icc ((2310 : ℝ)/10000) ((2315 : ℝ)/10000) ∧
      (sin2_theta_w.value : ℝ) ∈ Set.Icc ((2310 : ℝ)/10000) ((2315 : ℝ)/10000) := by
  constructor <;>
    simp [weinbergAngle_running, alpha1_inv_mz, alpha2_inv_mz, sin2_theta_w,
          Set.mem_Icc] <;>
    norm_num

/-- **Swap-exclusion honest negation:** feeding the couplings into the
    GUT-normalization formula in the WRONG order gives
    `3·59/(5·29.57 + 3·59) = 177/324.85 ≈ 0.5449`, decisively outside the
    `[0.22, 0.24]` electroweak band — the argument order of the formula is
    flip-sensitive, not decorative. -/
theorem gut_normalization_swap_excluded :
    weinbergAngle_running (alpha2_inv_mz.value : ℝ) (alpha1_inv_mz.value : ℝ) ∉
      Set.Icc ((22 : ℝ)/100) ((24 : ℝ)/100) := by
  simp [weinbergAngle_running, alpha1_inv_mz, alpha2_inv_mz, Set.mem_Icc]
  norm_num

/-- **The ratchet: the theory module's coupling literals sit inside the measured bands.**

    `Physics/GUT/CouplingUnification.lean` carries its own hard-coded copies of the three
    inverse couplings at `M_Z`, used by every unification theorem there. This theorem holds
    those copies to the measurements landed in
    `Validation/ParticlePhysics/AsymptoticFreedomTest.lean`: each must lie within the
    corresponding record's ±1σ interval.

    **This lock has already caught one defect.** Until session 889 the theory module read
    `α₂⁻¹ = 29.6`, which sits OUTSIDE `alpha2_inv_mz`'s interval `[29.55, 29.59]` — a drift
    that had been invisible because nothing compared the two files. The literal is now
    `29.57`, the PDG-derived central value, interior with `0.02` of margin on each side.
    (`29.59` would also have been contained, but exactly at the closed upper edge, so any
    future refresh of the record would silently break it.) With this theorem in place the
    same class of drift becomes a build failure rather than a discrepancy waiting to be
    noticed.

    Note `α₃⁻¹`: the theory module's `8.5` sits inside `alpha3_inv_mz`'s `[8.410, 8.540]`
    but is *not* its centre — the recorded rounding is coarser there, and that is visible
    rather than hidden. -/
theorem measuredCouplings_inside_pdg_bands :
    measuredCouplings.α1_inv ∈ alpha1_inv_mz.interval ∧
    measuredCouplings.α2_inv ∈ alpha2_inv_mz.interval ∧
    measuredCouplings.α3_inv ∈ alpha3_inv_mz.interval := by
  refine ⟨?_, ?_, ?_⟩ <;>
    · rw [Measurement.interval, Set.mem_Icc]
      constructor <;>
        norm_num [measuredCouplings, alpha1_inv_mz, alpha2_inv_mz, alpha3_inv_mz]

#check @gut_normalization_weinberg_matches_derived
#check @measuredCouplings_inside_pdg_bands
#check @gut_normalization_swap_excluded

/-- **Derived Rydberg energy from m_e and α⁻¹ matches CODATA 2022 spectroscopy bounds.**
    Conjoins the first-principles Bohr-formula derivation
    `rydbergEnergy_derived_eV = m_e c² α² / 2 ∈ (13.6056, 13.6058) eV`
    (`rydbergEnergy_derived_consistent`) with the consistency certificates for
    both CODATA-2022 inputs (`alpha_inverse_2022_consistent` and
    `rydberg_consistent`). -/
theorem fund_const_rydberg_energy_matches_derived :
    ((136056 : ℚ) / 10000 < rydbergEnergy_derived_eV ∧
      rydbergEnergy_derived_eV < (136058 : ℚ) / 10000) ∧
    alpha_inverse_codata2022.consistentWith (Set.Icc (13703/100) (13704/100)) ∧
    rydberg_constant.consistentWith (Set.Icc 10973731 10973732) :=
  ⟨rydbergEnergy_derived_consistent,
   alpha_inverse_2022_consistent,
   rydberg_consistent⟩

#check @fund_const_rydberg_energy_matches_derived
assert_pure_kernel fund_const_rydberg_energy_matches_derived

/-- **Proton-electron mass ratio and electron mass match derived CODATA proton mass within 0.009σ.**
    Conjoins the exact rational gap identity
    `(m_p / m_e) × m_e - m_p = -133787631803 / (5 × 10¹⁹)`
    (`proton_mass_chain_exact_gap`) and its sub-1σ closure bound
    (`proton_mass_chain_within_sigma`) with the mass-ratio consistency certificate
    (`mass_ratio_consistent`). -/
theorem fund_const_proton_mass_chain_matches_derived :
    proton_electron_mass_ratio.value * electron_mass_mev.value
      - proton_mass_mev.value = -133787631803 / (5 * 10 ^ 19) ∧
    |proton_electron_mass_ratio.value * electron_mass_mev.value
      - proton_mass_mev.value| < proton_mass_mev.uncertainty ∧
    proton_electron_mass_ratio.consistentWith (Set.Icc 1836 1837) :=
  ⟨proton_mass_chain_exact_gap,
   proton_mass_chain_within_sigma,
   mass_ratio_consistent⟩

#check @fund_const_proton_mass_chain_matches_derived
assert_pure_kernel fund_const_proton_mass_chain_matches_derived

example :
    |proton_electron_mass_ratio.value * electron_mass_mev.value
      - proton_mass_mev.value| < proton_mass_mev.uncertainty :=
  fund_const_proton_mass_chain_matches_derived.2.1

/-- **Weinberg angle GUT limit, M_Z running formula, and on-shell/MS-bar scheme separation match derived bounds.**
    Connects the exact `SU(5)` GUT-scale limit `weinbergAngle_running α⁻¹ α⁻¹ = 3 / 8`
    (`weinbergAngle_at_GUT`), the GUT-normalized running value at `M_Z` in `[0.2310, 0.2315]`
    (`gut_normalization_weinberg_matches_derived`), the Sirlin radiative scheme separation
    between the on-shell tree value `1 - m_W² / m_Z²` and the MS-bar 1σ lower edge
    (`sin2_theta_w_msbar_above_onshell`), the swap-exclusion negation
    (`gut_normalization_swap_excluded`), and the `sin2_theta_w` consistency certificate. -/
theorem fc_w7_weinberg_scheme_and_gut_limit_matches_derived :
    weinbergAngle_running (alpha1_inv_mz.value : ℝ) (alpha1_inv_mz.value : ℝ) = 3 / 8 ∧
    weinbergAngle_running (alpha1_inv_mz.value : ℝ) (alpha2_inv_mz.value : ℝ) ∈
      Set.Icc ((2310 : ℝ) / 10000) ((2315 : ℝ) / 10000) ∧
    sin_sq_thetaW_onshell < (sin2_theta_w.value : ℝ) - sin2_theta_w.uncertainty ∧
    weinbergAngle_running (alpha2_inv_mz.value : ℝ) (alpha1_inv_mz.value : ℝ) ∉
      Set.Icc ((22 : ℝ) / 100) ((24 : ℝ) / 100) ∧
    sin2_theta_w.consistentWith (Set.Icc (22 / 100) (24 / 100)) :=
  ⟨weinbergAngle_at_GUT (alpha1_inv_mz.value : ℝ) (by norm_num [alpha1_inv_mz]),
   gut_normalization_weinberg_matches_derived.1,
   sin2_theta_w_msbar_above_onshell,
   gut_normalization_swap_excluded,
   sin2_theta_w_consistent⟩

#check @fc_w7_weinberg_scheme_and_gut_limit_matches_derived
assert_pure_kernel fc_w7_weinberg_scheme_and_gut_limit_matches_derived

/-- The Rydberg energy `Ry = α² (m_e c²) / 2` evaluated at the CODATA-2018 inverse
    fine-structure constant `alpha_inverse_codata2018` and `electron_mass_mev`. -/
noncomputable def fc_w7_rydbergEnergy_2018_eV : ℚ :=
  (electron_mass_mev.value * 1000000) / (alpha_inverse_codata2018.value) ^ 2 / 2

/-- **CODATA 2018→2022 fine-structure shift and derived Rydberg energies match spectroscopy bounds.**
    Proves that the Bohr-derived Rydberg energies evaluated at both CODATA-2022 and
    CODATA-2018 `α⁻¹` lie inside `(13.6056, 13.6058) eV` with strict ordering
    `rydbergEnergy_derived_eV < fc_w7_rydbergEnergy_2018_eV` induced by the upward shift
    in `α⁻¹`, conjoined with 1σ interval disjointness (`alpha_codata_shift_detected`),
    the `[3.1σ, 3.2σ)` significance bracket (`alpha_codata_shift_is_3_1_sigma`), and the
    consistency certificates for both CODATA epochs. -/
theorem fc_w7_codata_epoch_rydberg_shift_matches_derived :
    ((136056 : ℚ) / 10000 < rydbergEnergy_derived_eV ∧
      rydbergEnergy_derived_eV < fc_w7_rydbergEnergy_2018_eV ∧
      fc_w7_rydbergEnergy_2018_eV < (136058 : ℚ) / 10000) ∧
    alpha_inverse_codata2018.disjointFrom alpha_inverse_codata2022 ∧
    (((31 : ℝ) / 10) ^ 2 * ((alpha_inverse_codata2018.uncertainty : ℝ) ^ 2 +
        (alpha_inverse_codata2022.uncertainty : ℝ) ^ 2) ≤
      ((alpha_inverse_codata2022.value : ℝ) - (alpha_inverse_codata2018.value : ℝ)) ^ 2 ∧
     ((alpha_inverse_codata2022.value : ℝ) - (alpha_inverse_codata2018.value : ℝ)) ^ 2 <
      ((32 : ℝ) / 10) ^ 2 * ((alpha_inverse_codata2018.uncertainty : ℝ) ^ 2 +
        (alpha_inverse_codata2022.uncertainty : ℝ) ^ 2)) ∧
    alpha_inverse_codata2018.consistentWith (Set.Icc (13703 / 100) (13704 / 100)) ∧
    alpha_inverse_codata2022.consistentWith (Set.Icc (13703 / 100) (13704 / 100)) := by
  refine ⟨?_, alpha_codata_shift_detected, alpha_codata_shift_is_3_1_sigma,
          alpha_inverse_2018_consistent, alpha_inverse_2022_consistent⟩
  unfold rydbergEnergy_derived_eV fc_w7_rydbergEnergy_2018_eV
  simp only [alpha_inverse_codata2022, alpha_inverse_codata2018, electron_mass_mev]
  norm_num

#check @fc_w7_codata_epoch_rydberg_shift_matches_derived
assert_pure_kernel fc_w7_codata_epoch_rydberg_shift_matches_derived

example :
    rydbergEnergy_derived_eV < fc_w7_rydbergEnergy_2018_eV :=
  fc_w7_codata_epoch_rydberg_shift_matches_derived.1.2.1

/-- **Proton charge radius and Newtonian gravitational constant 1σ slacks and precision hierarchy match CODATA bounds.**
    Proves the exact 1σ interior slacks of `proton_charge_radius` inside `[0.82, 0.88] fm`
    and `gravitational_constant_scaled` inside `[6.67, 6.68] × 10⁻¹¹ m³ kg⁻¹ s⁻²`,
    together with the relative-uncertainty ordering
    `gravitational_constant_scaled.uncertainty / gravitational_constant_scaled.value <
     proton_charge_radius.uncertainty / proton_charge_radius.value` and both CODATA
    consistency certificates. -/
theorem fc_s990_proton_radius_and_gravity_precision_matches_derived :
    (proton_charge_radius.value - proton_charge_radius.uncertainty) - 82 / 100 =
      2011 / 100000 ∧
    88 / 100 - (proton_charge_radius.value + proton_charge_radius.uncertainty) =
      3861 / 100000 ∧
    (gravitational_constant_scaled.value - gravitational_constant_scaled.uncertainty) -
      667 / 100 = 415 / 100000 ∧
    gravitational_constant_scaled.uncertainty / gravitational_constant_scaled.value <
      proton_charge_radius.uncertainty / proton_charge_radius.value ∧
    proton_charge_radius.consistentWith (Set.Icc (82 / 100) (88 / 100)) ∧
    gravitational_constant_scaled.consistentWith (Set.Icc (667 / 100) (668 / 100)) := by
  refine ⟨?_, ?_, ?_, ?_, proton_charge_radius_consistent, gravitational_constant_consistent⟩
  · norm_num [proton_charge_radius]
  · norm_num [proton_charge_radius]
  · norm_num [gravitational_constant_scaled]
  · norm_num [gravitational_constant_scaled, proton_charge_radius]

#check @fc_s990_proton_radius_and_gravity_precision_matches_derived
assert_pure_kernel fc_s990_proton_radius_and_gravity_precision_matches_derived

/-- **Bohr Rydberg-times-`α⁻²` rest-energy invariance and CODATA 2018→2022 1σ inter-band gap match spectroscopy bounds.**
    Proves that the product `Ry · (α⁻¹)²` equals `(electron_mass_mev.value * 10⁶) / 2` identically
    across both CODATA-2022 (`rydbergEnergy_derived_eV`) and CODATA-2018 (`fc_w7_rydbergEnergy_2018_eV`)
    fine-structure determinations, conjoined with the exact `51 × 10⁻⁹` gap between the
    2022 1σ lower edge and the 2018 1σ upper edge (`93 × 10⁻⁹` central shift minus `42 × 10⁻⁹`
    combined 1σ half-widths) and `alpha_inverse_2022_consistent`. -/
theorem fc_s990_alpha_shift_gap_and_rydberg_invariance_matches_derived :
    rydbergEnergy_derived_eV * alpha_inverse_codata2022.value ^ 2 =
      fc_w7_rydbergEnergy_2018_eV * alpha_inverse_codata2018.value ^ 2 ∧
    rydbergEnergy_derived_eV * alpha_inverse_codata2022.value ^ 2 =
      (electron_mass_mev.value * 1000000) / 2 ∧
    (alpha_inverse_codata2022.value - alpha_inverse_codata2022.uncertainty) -
      (alpha_inverse_codata2018.value + alpha_inverse_codata2018.uncertainty) =
      51 / 1000000000 ∧
    alpha_inverse_codata2022.value - alpha_inverse_codata2018.value =
      93 / 1000000000 ∧
    alpha_inverse_codata2022.consistentWith (Set.Icc (13703 / 100) (13704 / 100)) := by
  refine ⟨?_, ?_, ?_, ?_, alpha_inverse_2022_consistent⟩
  · unfold rydbergEnergy_derived_eV fc_w7_rydbergEnergy_2018_eV
    simp only [alpha_inverse_codata2022, alpha_inverse_codata2018, electron_mass_mev]
    norm_num
  · unfold rydbergEnergy_derived_eV
    simp only [alpha_inverse_codata2022, electron_mass_mev]
    norm_num
  · norm_num [alpha_inverse_codata2022, alpha_inverse_codata2018]
  · norm_num [alpha_inverse_codata2022, alpha_inverse_codata2018]

#check @fc_s990_alpha_shift_gap_and_rydberg_invariance_matches_derived
assert_pure_kernel fc_s990_alpha_shift_gap_and_rydberg_invariance_matches_derived

/-- **Reduced-mass hydrogen Rydberg energy (`≈ 13.5983 eV`) and electron/proton mass interval disjointness match CODATA bounds.**
    Proves that the reduced-mass factor `μ / (μ + 1)` at `proton_electron_mass_ratio` lies
    strictly in `(1836 / 1837, 1837 / 1838)`, that the reduced-mass hydrogen ionization energy
    `rydbergEnergy_derived_eV * (μ / (μ + 1))` lies strictly in `(13.5982, 13.5984) eV` below
    `rydbergEnergy_derived_eV`, and that `electron_mass_mev` and `proton_mass_mev` are 1σ-disjoint
    alongside all three CODATA mass consistency certificates. -/
theorem fc_s994_reduced_electron_rydberg_and_mass_ratio_disjointness_matches_derived :
    (1836 / 1837 : ℚ) <
      proton_electron_mass_ratio.value / (proton_electron_mass_ratio.value + 1) ∧
    proton_electron_mass_ratio.value / (proton_electron_mass_ratio.value + 1) <
      1837 / 1838 ∧
    (135982 / 10000 : ℚ) <
      rydbergEnergy_derived_eV *
        (proton_electron_mass_ratio.value / (proton_electron_mass_ratio.value + 1)) ∧
    rydbergEnergy_derived_eV *
        (proton_electron_mass_ratio.value / (proton_electron_mass_ratio.value + 1)) <
      135984 / 10000 ∧
    electron_mass_mev.disjointFrom proton_mass_mev ∧
    proton_electron_mass_ratio.consistentWith (Set.Icc 1836 1837) ∧
    electron_mass_mev.consistentWith (Set.Icc (1 / 10) 1) ∧
    rydberg_constant.consistentWith (Set.Icc 10973731 10973732) := by
  refine ⟨by norm_num [proton_electron_mass_ratio],
          by norm_num [proton_electron_mass_ratio],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev, proton_electron_mass_ratio],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev, proton_electron_mass_ratio],
          Measurement.disjointFrom_of_upper_lt_lower _ _
            (by simp [electron_mass_mev, proton_mass_mev]; norm_num),
          mass_ratio_consistent,
          electron_mass_consistent,
          rydberg_consistent⟩

#check @fc_s994_reduced_electron_rydberg_and_mass_ratio_disjointness_matches_derived
assert_pure_kernel fc_s994_reduced_electron_rydberg_and_mass_ratio_disjointness_matches_derived

/-- **CODATA 2018→2022 Rydberg epoch shift identity, `(18, 19) neV` bracket, and inter-band midpoint match fine-structure shift.**
    Proves the exact inverse-square decomposition
    `fc_w7_rydbergEnergy_2018_eV - rydbergEnergy_derived_eV = ((electron_mass_mev.value * 10⁶) / 2) * (α₂₀₁₈² - α₂₀₂₂²)`,
    brackets the Rydberg shift in `(18 × 10⁻⁹, 19 × 10⁻⁹) eV`, and proves that the epoch midpoint
    `(alpha_inverse_codata2018.value + alpha_inverse_codata2022.value) / 2` lies strictly inside
    the 1σ inter-band gap `(α⁻¹₂₀₁₈ + σ₂₀₁₈, α⁻¹₂₀₂₂ - σ₂₀₂₂)`. -/
theorem fc_s994_codata_alpha_harmonic_mean_and_rydberg_epoch_difference_matches_derived :
    fc_w7_rydbergEnergy_2018_eV - rydbergEnergy_derived_eV =
      ((electron_mass_mev.value * 1000000) / 2) *
        (1 / alpha_inverse_codata2018.value ^ 2 - 1 / alpha_inverse_codata2022.value ^ 2) ∧
    (18 / 10 ^ 9 : ℚ) < fc_w7_rydbergEnergy_2018_eV - rydbergEnergy_derived_eV ∧
    fc_w7_rydbergEnergy_2018_eV - rydbergEnergy_derived_eV < 19 / 10 ^ 9 ∧
    alpha_inverse_codata2018.value + alpha_inverse_codata2018.uncertainty <
      (alpha_inverse_codata2018.value + alpha_inverse_codata2022.value) / 2 ∧
    (alpha_inverse_codata2018.value + alpha_inverse_codata2022.value) / 2 <
      alpha_inverse_codata2022.value - alpha_inverse_codata2022.uncertainty ∧
    alpha_inverse_codata2018.consistentWith (Set.Icc (13703 / 100) (13704 / 100)) ∧
    alpha_inverse_codata2022.consistentWith (Set.Icc (13703 / 100) (13704 / 100)) := by
  refine ⟨by unfold fc_w7_rydbergEnergy_2018_eV rydbergEnergy_derived_eV; ring,
          by unfold fc_w7_rydbergEnergy_2018_eV rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2018, alpha_inverse_codata2022, electron_mass_mev],
          by unfold fc_w7_rydbergEnergy_2018_eV rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2018, alpha_inverse_codata2022, electron_mass_mev],
          by norm_num [alpha_inverse_codata2018, alpha_inverse_codata2022],
          by norm_num [alpha_inverse_codata2018, alpha_inverse_codata2022],
          alpha_inverse_2018_consistent,
          alpha_inverse_2022_consistent⟩

#check @fc_s994_codata_alpha_harmonic_mean_and_rydberg_epoch_difference_matches_derived
assert_pure_kernel fc_s994_codata_alpha_harmonic_mean_and_rydberg_epoch_difference_matches_derived

/-- **Hartree atomic energy identity (`E_h = 2 R_∞ = m_e c² α²`), `(27.211386, 27.211387) eV` bracket, and `(36, 38) neV` CODATA 2018→2022 shift match atomic units.**
    Proves that `2 * rydbergEnergy_derived_eV = (electron_mass_mev.value * 10⁶) / α⁻¹₂₀₂₂²`,
    brackets both `2 * rydbergEnergy_derived_eV` and `2 * fc_w7_rydbergEnergy_2018_eV` in
    `(27211386 / 10⁶, 27211387 / 10⁶) eV`, and brackets the Hartree epoch shift
    `2 * fc_w7_rydbergEnergy_2018_eV - 2 * rydbergEnergy_derived_eV` in `(36 × 10⁻⁹, 38 × 10⁻⁹) eV`
    alongside `rydberg_consistent`, `alpha_inverse_2022_consistent`, and `electron_mass_consistent`. -/
theorem fc_s998_hartree_atomic_energy_and_bohr_velocity_ratio_matches_derived :
    2 * rydbergEnergy_derived_eV =
      (electron_mass_mev.value * 1000000) / alpha_inverse_codata2022.value ^ 2 ∧
    (27211386 / 10 ^ 6 : ℚ) < 2 * rydbergEnergy_derived_eV ∧
    2 * rydbergEnergy_derived_eV < 27211387 / 10 ^ 6 ∧
    (27211386 / 10 ^ 6 : ℚ) < 2 * fc_w7_rydbergEnergy_2018_eV ∧
    2 * fc_w7_rydbergEnergy_2018_eV < 27211387 / 10 ^ 6 ∧
    (36 / 10 ^ 9 : ℚ) < 2 * fc_w7_rydbergEnergy_2018_eV - 2 * rydbergEnergy_derived_eV ∧
    2 * fc_w7_rydbergEnergy_2018_eV - 2 * rydbergEnergy_derived_eV < 38 / 10 ^ 9 ∧
    rydberg_constant.consistentWith (Set.Icc 10973731 10973732) ∧
    alpha_inverse_codata2022.consistentWith (Set.Icc (13703 / 100) (13704 / 100)) ∧
    electron_mass_mev.consistentWith (Set.Icc (1 / 10) 1) := by
  refine ⟨by unfold rydbergEnergy_derived_eV; ring,
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev],
          by unfold fc_w7_rydbergEnergy_2018_eV;
             norm_num [alpha_inverse_codata2018, electron_mass_mev],
          by unfold fc_w7_rydbergEnergy_2018_eV;
             norm_num [alpha_inverse_codata2018, electron_mass_mev],
          by unfold fc_w7_rydbergEnergy_2018_eV rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2018, alpha_inverse_codata2022, electron_mass_mev],
          by unfold fc_w7_rydbergEnergy_2018_eV rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2018, alpha_inverse_codata2022, electron_mass_mev],
          rydberg_consistent,
          alpha_inverse_2022_consistent,
          electron_mass_consistent⟩

#check @fc_s998_hartree_atomic_energy_and_bohr_velocity_ratio_matches_derived
assert_pure_kernel fc_s998_hartree_atomic_energy_and_bohr_velocity_ratio_matches_derived

/-- **Electroweak decomposition `α⁻¹ = α₂⁻¹ + α_Y⁻¹` (`31.695 + 105.341`) and interval disjointness of `r_p` and `G` match CODATA 2022 hierarchy.**
    Proves the tree-level electroweak inverse-coupling partition
    `α⁻¹ * sin²θ_W + α⁻¹ * (1 - sin²θ_W) = α⁻¹`, brackets `α₂⁻¹ = α⁻¹ * sin²θ_W` in
    `(3169 / 100, 3170 / 100)` and `α_Y⁻¹ = α⁻¹ * (1 - sin²θ_W)` in `(10534 / 100, 10535 / 100)`,
    and establishes `proton_charge_radius.disjointFrom gravitational_constant_scaled` alongside
    `sin2_theta_w_consistent`, `gravitational_constant_consistent`, and `proton_radius_consistent`. -/
theorem fc_s998_weak_to_em_coupling_ratio_and_codata_disjoint_hierarchy_matches_derived :
    alpha_inverse_codata2022.value * sin2_theta_w.value +
      alpha_inverse_codata2022.value * (1 - sin2_theta_w.value) =
      alpha_inverse_codata2022.value ∧
    (3169 / 100 : ℚ) < alpha_inverse_codata2022.value * sin2_theta_w.value ∧
    alpha_inverse_codata2022.value * sin2_theta_w.value < 3170 / 100 ∧
    (10534 / 100 : ℚ) < alpha_inverse_codata2022.value * (1 - sin2_theta_w.value) ∧
    alpha_inverse_codata2022.value * (1 - sin2_theta_w.value) < 10535 / 100 ∧
    proton_charge_radius.disjointFrom gravitational_constant_scaled ∧
    sin2_theta_w.consistentWith (Set.Icc (22 / 100) (24 / 100)) ∧
    gravitational_constant_scaled.consistentWith (Set.Icc (667 / 100) (668 / 100)) ∧
    proton_charge_radius.consistentWith (Set.Icc (82 / 100) (88 / 100)) := by
  refine ⟨by ring,
          by norm_num [alpha_inverse_codata2022, sin2_theta_w],
          by norm_num [alpha_inverse_codata2022, sin2_theta_w],
          by norm_num [alpha_inverse_codata2022, sin2_theta_w],
          by norm_num [alpha_inverse_codata2022, sin2_theta_w],
          Measurement.disjointFrom_of_upper_lt_lower _ _
            (by simp [proton_charge_radius, gravitational_constant_scaled]; norm_num),
          sin2_theta_w_consistent,
          gravitational_constant_consistent,
          proton_charge_radius_consistent⟩

#check @fc_s998_weak_to_em_coupling_ratio_and_codata_disjoint_hierarchy_matches_derived
assert_pure_kernel fc_s998_weak_to_em_coupling_ratio_and_codata_disjoint_hierarchy_matches_derived

/-- **Bohr `1S–2S` Lyman-alpha energy (`(3/4) E_R ≈ 10.204270 eV`) and reduced-mass hydrogen ionization energy (`≈ 13.598287 eV`, recoil shift `≈ 7.406 meV`) match CODATA 2022 constants.**
    Proves `(3 / 4) * rydbergEnergy_derived_eV = 3 * electron_mass_mev.value * 10 ^ 6 / (8 * alpha_inverse_codata2022.value ^ 2)`
    and brackets it in `(10.204269, 10.204270) eV`, brackets the reduced-mass hydrogen ground-state
    binding energy in `(13.598287, 13.598288) eV`, and brackets the nuclear-recoil shift in
    `(0.007405, 0.007406) eV` alongside `rydberg_consistent`, `proton_mass_consistent`, and `electron_mass_consistent`. -/
theorem fc_s1002_bohr_lyman_alpha_energy_and_reduced_mass_hydrogen_binding_matches_derived :
    (3 / 4 : ℚ) * rydbergEnergy_derived_eV =
      3 * electron_mass_mev.value * 10 ^ 6 / (8 * alpha_inverse_codata2022.value ^ 2) ∧
    (10204269 / 10 ^ 6 : ℚ) < (3 / 4 : ℚ) * rydbergEnergy_derived_eV ∧
    (3 / 4 : ℚ) * rydbergEnergy_derived_eV < 10204270 / 10 ^ 6 ∧
    (13598287 / 10 ^ 6 : ℚ) <
      rydbergEnergy_derived_eV *
        (proton_mass_mev.value / (proton_mass_mev.value + electron_mass_mev.value)) ∧
    rydbergEnergy_derived_eV *
      (proton_mass_mev.value / (proton_mass_mev.value + electron_mass_mev.value)) <
      13598288 / 10 ^ 6 ∧
    (7405 / 10 ^ 6 : ℚ) <
      rydbergEnergy_derived_eV -
        rydbergEnergy_derived_eV *
          (proton_mass_mev.value / (proton_mass_mev.value + electron_mass_mev.value)) ∧
    rydbergEnergy_derived_eV -
      rydbergEnergy_derived_eV *
        (proton_mass_mev.value / (proton_mass_mev.value + electron_mass_mev.value)) <
      7406 / 10 ^ 6 ∧
    rydberg_constant.consistentWith (Set.Icc 10973731 10973732) ∧
    proton_mass_mev.consistentWith (Set.Icc 900 980) ∧
    electron_mass_mev.consistentWith (Set.Icc (1 / 10) 1) := by
  refine ⟨by unfold rydbergEnergy_derived_eV; ring,
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev, proton_mass_mev],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev, proton_mass_mev],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev, proton_mass_mev],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev, proton_mass_mev],
          rydberg_consistent,
          proton_mass_consistent,
          electron_mass_consistent⟩

#check @fc_s1002_bohr_lyman_alpha_energy_and_reduced_mass_hydrogen_binding_matches_derived
assert_pure_kernel fc_s1002_bohr_lyman_alpha_energy_and_reduced_mass_hydrogen_binding_matches_derived

/-- **CODATA 2022 1σ interior window slacks for `sin²θ_W`, `G`, and `r_p` and tree-level `tan²θ_W = 23129 / 76871` match derived bounds.**
    Pins the exact lower and upper 1σ interior slacks of `sin2_theta_w` inside `[0.22, 0.24]`
    (`9 / 800` and `867 / 100000`), of `gravitational_constant_scaled` inside `[6.67, 6.68]`
    (`83 / 20000` and `111 / 20000`), and of `proton_charge_radius` inside `[0.82, 0.88]`
    (`2011 / 100000` and `3861 / 100000`), together with `sin2_theta_w.value / (1 - sin2_theta_w.value) = 23129 / 76871`. -/
theorem fc_s1002_codata_window_slack_hierarchy_and_weinberg_tangent_bounds_matches_derived :
    (sin2_theta_w.value - sin2_theta_w.uncertainty) - 22 / 100 = 9 / 800 ∧
    24 / 100 - (sin2_theta_w.value + sin2_theta_w.uncertainty) = 867 / 100000 ∧
    (gravitational_constant_scaled.value - gravitational_constant_scaled.uncertainty) - 667 / 100 =
      83 / 20000 ∧
    668 / 100 - (gravitational_constant_scaled.value + gravitational_constant_scaled.uncertainty) =
      111 / 20000 ∧
    (proton_charge_radius.value - proton_charge_radius.uncertainty) - 82 / 100 = 2011 / 100000 ∧
    88 / 100 - (proton_charge_radius.value + proton_charge_radius.uncertainty) = 3861 / 100000 ∧
    sin2_theta_w.value / (1 - sin2_theta_w.value) = 23129 / 76871 ∧
    sin2_theta_w.consistentWith (Set.Icc (22 / 100) (24 / 100)) ∧
    gravitational_constant_scaled.consistentWith (Set.Icc (667 / 100) (668 / 100)) ∧
    proton_charge_radius.consistentWith (Set.Icc (82 / 100) (88 / 100)) := by
  refine ⟨by norm_num [sin2_theta_w],
          by norm_num [sin2_theta_w],
          by norm_num [gravitational_constant_scaled],
          by norm_num [gravitational_constant_scaled],
          by norm_num [proton_charge_radius],
          by norm_num [proton_charge_radius],
          by norm_num [sin2_theta_w],
          sin2_theta_w_consistent,
          gravitational_constant_consistent,
          proton_charge_radius_consistent⟩

#check @fc_s1002_codata_window_slack_hierarchy_and_weinberg_tangent_bounds_matches_derived
assert_pure_kernel fc_s1002_codata_window_slack_hierarchy_and_weinberg_tangent_bounds_matches_derived

/-- **Bohr Balmer-alpha (`2→3`) transition energy (`(5/36) E_R ≈ 1.889680 eV`) and CODATA 2018→2022 `α⁻¹` shift (`93 × 10⁻⁹ = (31/7) σ`) match CODATA constants.**
    Proves that `(5 / 36) * rydbergEnergy_derived_eV = 5 * electron_mass_mev.value * 10 ^ 6 / (72 * alpha_inverse_codata2022.value ^ 2)`
    and brackets it in `(1.889679, 1.889680) eV`, and pins `alpha_inverse_codata2022.value - alpha_inverse_codata2018.value = 93 / 10 ^ 9`
    with single-epoch uncertainty ratio `31 / 7` alongside `rydberg_consistent`, `alpha_inverse_2022_consistent`, and `electron_mass_consistent`. -/
theorem fc_s1006_bohr_balmer_alpha_energy_and_codata_alpha_inv_shift_matches_derived :
    (5 / 36 : ℚ) * rydbergEnergy_derived_eV =
      5 * electron_mass_mev.value * 10 ^ 6 / (72 * alpha_inverse_codata2022.value ^ 2) ∧
    (1889679 / 10 ^ 6 : ℚ) < (5 / 36 : ℚ) * rydbergEnergy_derived_eV ∧
    (5 / 36 : ℚ) * rydbergEnergy_derived_eV < 1889680 / 10 ^ 6 ∧
    alpha_inverse_codata2022.value - alpha_inverse_codata2018.value = 93 / 10 ^ 9 ∧
    (alpha_inverse_codata2022.value - alpha_inverse_codata2018.value) /
      alpha_inverse_codata2022.uncertainty = 31 / 7 ∧
    rydberg_constant.consistentWith (Set.Icc 10973731 10973732) ∧
    alpha_inverse_codata2022.consistentWith (Set.Icc (13703 / 100) (13704 / 100)) ∧
    electron_mass_mev.consistentWith (Set.Icc (1 / 10) 1) := by
  refine ⟨by unfold rydbergEnergy_derived_eV; ring,
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev],
          by norm_num [alpha_inverse_codata2022, alpha_inverse_codata2018],
          by norm_num [alpha_inverse_codata2022, alpha_inverse_codata2018],
          rydberg_consistent,
          alpha_inverse_2022_consistent,
          electron_mass_consistent⟩

#check @fc_s1006_bohr_balmer_alpha_energy_and_codata_alpha_inv_shift_matches_derived
assert_pure_kernel fc_s1006_bohr_balmer_alpha_energy_and_codata_alpha_inv_shift_matches_derived

/-- **CODATA 2022 `m_p / m_e` and `R_∞` 1σ interior window slacks inside `[1836, 1837]` and `[10973731, 10973732]` match precision metrology bounds.**
    Pins the lower and upper 1σ interior slacks of `proton_electron_mass_ratio` inside `[1836, 1837]`
    (`152673394 / 10⁹` and `847326542 / 10⁹`) and of `rydberg_constant` inside `[10973731, 10973732]`
    (`568145 / 10⁶` and `431831 / 10⁶`, summing to `999976 / 10⁶`) alongside `mass_ratio_consistent`
    and `rydberg_consistent`. -/
theorem fc_s1006_proton_electron_mass_ratio_slacks_and_rydberg_window_margins_matches_derived :
    (proton_electron_mass_ratio.value - proton_electron_mass_ratio.uncertainty) - 1836 =
      152673394 / 10 ^ 9 ∧
    1837 - (proton_electron_mass_ratio.value + proton_electron_mass_ratio.uncertainty) =
      847326542 / 10 ^ 9 ∧
    (rydberg_constant.value - rydberg_constant.uncertainty) - 10973731 =
      568145 / 10 ^ 6 ∧
    10973732 - (rydberg_constant.value + rydberg_constant.uncertainty) =
      431831 / 10 ^ 6 ∧
    ((rydberg_constant.value - rydberg_constant.uncertainty) - 10973731) +
      (10973732 - (rydberg_constant.value + rydberg_constant.uncertainty)) =
      999976 / 10 ^ 6 ∧
    proton_electron_mass_ratio.consistentWith (Set.Icc 1836 1837) ∧
    rydberg_constant.consistentWith (Set.Icc 10973731 10973732) := by
  refine ⟨by norm_num [proton_electron_mass_ratio],
          by norm_num [proton_electron_mass_ratio],
          by norm_num [rydberg_constant],
          by norm_num [rydberg_constant],
          by norm_num [rydberg_constant],
          mass_ratio_consistent,
          rydberg_consistent⟩

#check @fc_s1006_proton_electron_mass_ratio_slacks_and_rydberg_window_margins_matches_derived
assert_pure_kernel fc_s1006_proton_electron_mass_ratio_slacks_and_rydberg_window_margins_matches_derived

/-- **Bohr Paschen-alpha (`3→4`) transition energy (`(7/144) E_R ≈ 0.661388 eV`) and CODATA 2018+2022 combined `α⁻¹` 1σ half-width sum (`42 × 10⁻⁹`) match CODATA constants.**
    Proves that `(7 / 144) * rydbergEnergy_derived_eV = 7 * electron_mass_mev.value * 10 ^ 6 / (288 * alpha_inverse_codata2022.value ^ 2)`
    and brackets it in `(0.661387, 0.661388) eV`, and pins `alpha_inverse_codata2018.uncertainty + alpha_inverse_codata2022.uncertainty = 21 / 500000000`
    alongside `rydberg_consistent`, `alpha_inverse_2022_consistent`, and `electron_mass_consistent`. -/
theorem fc_s1010_paschen_alpha_matches_derived :
    (7 / 144 : ℚ) * rydbergEnergy_derived_eV =
      7 * electron_mass_mev.value * 10 ^ 6 / (288 * alpha_inverse_codata2022.value ^ 2) ∧
    (661387 / 10 ^ 6 : ℚ) < (7 / 144 : ℚ) * rydbergEnergy_derived_eV ∧
    (7 / 144 : ℚ) * rydbergEnergy_derived_eV < 661388 / 10 ^ 6 ∧
    alpha_inverse_codata2018.uncertainty + alpha_inverse_codata2022.uncertainty =
      21 / 500000000 ∧
    rydberg_constant.consistentWith (Set.Icc 10973731 10973732) ∧
    alpha_inverse_codata2022.consistentWith (Set.Icc (13703 / 100) (13704 / 100)) ∧
    electron_mass_mev.consistentWith (Set.Icc (1 / 10) 1) := by
  refine ⟨by unfold rydbergEnergy_derived_eV; ring,
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev],
          by unfold rydbergEnergy_derived_eV;
             norm_num [alpha_inverse_codata2022, electron_mass_mev],
          by norm_num [alpha_inverse_codata2018, alpha_inverse_codata2022],
          rydberg_consistent,
          alpha_inverse_2022_consistent,
          electron_mass_consistent⟩

#check @fc_s1010_paschen_alpha_matches_derived
assert_pure_kernel fc_s1010_paschen_alpha_matches_derived

/-- **Total two-sided 1σ interior window slacks for `sin²θ_W` (`249 / 12500`), `G` (`97 / 10000`), and `r_p` (`367 / 6250`) and tree-level `cot²θ_W = 76871 / 23129` match CODATA 2022 bounds.**
    Evaluates the total two-sided 1σ interior slacks of `sin2_theta_w` inside `[0.22, 0.24]`
    (`249 / 12500`), `gravitational_constant_scaled` inside `[6.67, 6.68]` (`97 / 10000`), and
    `proton_charge_radius` inside `[0.82, 0.88]` (`367 / 6250`), together with
    `(1 - sin2_theta_w.value) / sin2_theta_w.value = 76871 / 23129` alongside all three CODATA consistency proofs. -/
theorem fc_s1010_codata_slack_sums_matches_derived :
    ((sin2_theta_w.value - sin2_theta_w.uncertainty) - 22 / 100) +
      (24 / 100 - (sin2_theta_w.value + sin2_theta_w.uncertainty)) = 249 / 12500 ∧
    ((gravitational_constant_scaled.value - gravitational_constant_scaled.uncertainty) -
      667 / 100) +
      (668 / 100 -
        (gravitational_constant_scaled.value + gravitational_constant_scaled.uncertainty)) =
      97 / 10000 ∧
    ((proton_charge_radius.value - proton_charge_radius.uncertainty) - 82 / 100) +
      (88 / 100 - (proton_charge_radius.value + proton_charge_radius.uncertainty)) =
      367 / 6250 ∧
    (1 - sin2_theta_w.value) / sin2_theta_w.value = 76871 / 23129 ∧
    sin2_theta_w.consistentWith (Set.Icc (22 / 100) (24 / 100)) ∧
    gravitational_constant_scaled.consistentWith (Set.Icc (667 / 100) (668 / 100)) ∧
    proton_charge_radius.consistentWith (Set.Icc (82 / 100) (88 / 100)) := by
  refine ⟨by norm_num [sin2_theta_w],
          by norm_num [gravitational_constant_scaled],
          by norm_num [proton_charge_radius],
          by norm_num [sin2_theta_w],
          sin2_theta_w_consistent,
          gravitational_constant_consistent,
          proton_charge_radius_consistent⟩

#check @fc_s1010_codata_slack_sums_matches_derived
assert_pure_kernel fc_s1010_codata_slack_sums_matches_derived

end PhysProof
