/- @dashboard
id: top_quark_test
label: Top Quark Mass Validation
domain: particle_physics
phase: 4
difficulty: easy
blocks: grand_unification
blockedBy: measurement, consistency, testable_prediction
desc: Top quark mass from CMS and ATLAS — heaviest fundamental particle with Yukawa ≈ 1
relevance: The top quark mass m_t = 172.57 ± 0.29 GeV is the heaviest fundamental particle, with a Yukawa coupling y_t ≈ 1 suggesting a special role in electroweak symmetry breaking. Its mass is a critical input for vacuum stability analysis and GUT predictions. Encodes the ATLAS+CMS 7+8 TeV joint combination (172.52 ± 0.33 GeV), the CMS-only 7+8 TeV combination (172.52 ± 0.42 GeV), the ATLAS-only 7+8 TeV combination (172.71 ± 0.48 GeV) from PRL 132, 261902 (arXiv:2402.08713 Table 1), and the PDG 2024 world average (172.57 ± 0.29 GeV).
ref: ATLAS+CMS combination, PRL 132, 261902 (2024); PDG 2024
url: https://doi.org/10.1103/PhysRevLett.132.261902
links:
  - ATLAS-CMS Combination 2024: Combination of top quark mass measurements at 7 and 8 TeV | https://arxiv.org/abs/2402.08713 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: top_mass_cms
  display_name: "Top quark mass (ATLAS+CMS 7+8 TeV combination, 2024)"
  lean_def: top_mass_cms
  value: 172.52
  uncertainty: 0.33
  unit: "GeV"
  theory_bound: "[150, 200]"
  theory_bound_name: "SM naturalness window"
  pass: true
  reference: "ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024); arXiv:2402.08713 Table 1 col 1 (172.52 ± 0.14 (stat) ± 0.30 (syst) = 172.52 ± 0.33 GeV)"
  doi: "10.1103/PhysRevLett.132.261902"
  year: 2024
  lab: "CERN ATLAS+CMS"
- name: top_mass_atlas
  display_name: "Top quark mass (CMS-only 7+8 TeV combination, PRL 132, 261902 Table 1)"
  lean_def: top_mass_atlas
  value: 172.52
  uncertainty: 0.42
  unit: "GeV"
  theory_bound: "[150, 200]"
  theory_bound_name: "SM naturalness window"
  pass: true
  reference: "ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024); arXiv:2402.08713 Table 1 col 3 & L243: CMS-only 7+8 TeV combination 172.52 ± 0.14 (stat) ± 0.39 (syst) = 172.52 ± 0.42 GeV (resolves s921 CITATION DEFECT; identifier top_mass_atlas retained for compatibility)"
  doi: "10.1103/PhysRevLett.132.261902"
  year: 2024
  lab: "CERN CMS (via ATLAS+CMS 2024 Table 1)"
- name: top_mass_atlas_7_8_tev
  display_name: "Top quark mass (ATLAS-only 7+8 TeV combination, PRL 132, 261902 Table 1)"
  lean_def: top_mass_atlas_7_8_tev
  value: 172.71
  uncertainty: 0.48
  unit: "GeV"
  theory_bound: "[150, 200]"
  theory_bound_name: "SM naturalness window"
  pass: true
  reference: "ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024); arXiv:2402.08713 Table 1 col 2 & L243: ATLAS-only 7+8 TeV combination 172.71 ± 0.25 (stat) ± 0.41 (syst) = 172.71 ± 0.48 GeV"
  doi: "10.1103/PhysRevLett.132.261902"
  year: 2024
  lab: "CERN ATLAS"
- name: top_mass_world
  display_name: "Top quark mass (PDG 2024 world average)"
  lean_def: top_mass_world
  value: 172.57
  uncertainty: 0.29
  unit: "GeV"
  theory_bound: "[150, 200]"
  theory_bound_name: "SM naturalness window"
  pass: true
  reference: "PDG 2024, Navas et al., Phys. Rev. D 110, 030001 (2024)"
  doi: "10.1103/PhysRevD.110.030001"
  year: 2024
  lab: "PDG"
-/

/- PLAIN
Picture three different laboratories each weighing the same unusually heavy object and writing the result as an exact fraction with a small give-or-take margin. This file records those weigh-ins (the joint ATLAS+CMS combination, the CMS-only and ATLAS-only 7+8 TeV combinations, and the PDG world average) and proves, with no rounding fudge, that their margins line up on a single value, that the object really is heavier than a known lighter one (the W boson), and that any catalog claiming it weighs less than a set threshold must be wrong. It is essentially a tamper-proof receipt for the **top quark** mass — the heaviest known fundamental particle — checked so tightly that a computer agrees the numbers line up. Every statement here is fully verified.
confidence: 77
breaks: The error-bar image suggests a statistical combination of measurements, but these are exact rational interval bounds verified by arithmetic; it also drops the Yukawa-near-unity physics and the electroweak-naturalness window.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="58" x2="72" y2="58" stroke="var(--text2)"/>
  <line x1="54" y1="14" x2="54" y2="58" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="44" y1="20" x2="64" y2="20" stroke="var(--text2)"/>
  <circle cx="54" cy="20" r="1.8" stroke="var(--text2)"/>
  <line x1="42" y1="30" x2="66" y2="30" stroke="var(--text2)"/>
  <circle cx="54" cy="30" r="1.8" stroke="var(--text2)"/>
  <line x1="46" y1="40" x2="62" y2="40" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="54" cy="40" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="54" cy="58" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="28" cy="58" r="3" stroke="var(--text2)"/>
  <line x1="9" y1="54" x2="15" y2="62" stroke="var(--red)"/>
  <line x1="15" y1="54" x2="9" y2="62" stroke="var(--red)"/>
</svg>
-/
# Top Quark Mass Validation

The top quark is the heaviest fundamental particle in the Standard Model, with
mass m_t = 172.57 +- 0.29 GeV (PDG 2024 world average). Its Yukawa coupling
y_t = sqrt(2) * m_t / v ~ 1 is uniquely close to unity, suggesting a special
role in electroweak symmetry breaking and vacuum stability.

## Main definitions

- `top_mass_cms`           : m_t = 172.52 +- 0.33 GeV (ATLAS+CMS 7+8 TeV joint combination, PRL 132, 261902 Table 1 col 1)
- `top_mass_atlas`         : m_t = 172.52 +- 0.42 GeV (CMS-only 7+8 TeV combination, PRL 132, 261902 Table 1 col 3; identifier retained)
- `top_mass_atlas_7_8_tev` : m_t = 172.71 +- 0.48 GeV (ATLAS-only 7+8 TeV combination, PRL 132, 261902 Table 1 col 2)
- `top_mass_world`         : m_t = 172.57 +- 0.29 GeV (PDG 2024 world average)

## Main results

- `top_mass_positive`           : the measured top mass is positive
- `top_mass_cms_atlas_consistent` : both 172.52 GeV rows lie in [172, 173] GeV
- `top_mass_atlas_7_8_tev_consistent` : ATLAS-only 7+8 TeV combination lies in [172, 174] GeV and [150, 200] GeV
- `top_mass_all_four_overlap`   : all four top-mass intervals share a common overlap point (172.52 GeV)
- `top_mass_sanity_lower`       : m_t > 170 GeV
- `top_mass_sanity_upper`       : m_t < 175 GeV
- `top_heavier_than_w`          : m_t - uncertainty > 80.5 GeV (heavier than W boson)
- `top_yukawa_near_unity`       : m_t / v in [0.69, 0.72]
- `technicolor_light_top_falsified` : any theory predicting m_t < 100 GeV is falsified
- `topQuarkMassTest_consistent` : testable prediction consistency

## References

- ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024), arXiv:2402.08713 Table 1 — 7+8 TeV joint, ATLAS-only, and CMS-only combinations
- PDG 2024 world average
-/

/- NARRATIVE
This file validates the mass of the heaviest fundamental particle in the Standard Model:
the top quark at m_t = 172.57 +- 0.29 GeV (PDG 2024 world average). From Table 1 of the
ATLAS+CMS 7+8 TeV combination paper (Phys. Rev. Lett. 132, 261902 (2024), arXiv:2402.08713),
it encodes all three combinations reported there: the joint ATLAS+CMS combination
(172.52 +- 0.14 (stat) +- 0.30 (syst) = 172.52 +- 0.33 GeV, `top_mass_cms`), the CMS-only
7+8 TeV combination (172.52 +- 0.14 (stat) +- 0.39 (syst) = 172.52 +- 0.42 GeV, `top_mass_atlas`),
and the ATLAS-only 7+8 TeV combination (172.71 +- 0.25 (stat) +- 0.41 (syst) = 172.71 +- 0.48 GeV,
`top_mass_atlas_7_8_tev`), proving their mutual consistency. The top Yukawa coupling y_t = sqrt(2)*m_t/v is proved to lie in
[0.69, 0.72], uniquely close to unity among all fermions, suggesting a special role in
electroweak symmetry breaking and vacuum stability. The file falsifies early technicolor
models that predicted a lighter top quark (m_t < 100 GeV) and provides TestablePrediction
instances for the SM naturalness window [150, 200] GeV. The top mass is a critical input
for vacuum stability analysis and GUT coupling unification predictions.
-/

/- REFERENCES
PAPER: ATLAS and CMS Collaborations, "Combination of Measurements of the Top Quark Mass from Data Collected by the ATLAS and CMS Experiments at sqrt(s) = 7 and 8 TeV", Phys. Rev. Lett. 132, 261902 (2024)
  url: https://doi.org/10.1103/PhysRevLett.132.261902
  doi: 10.1103/PhysRevLett.132.261902
  arxiv: 2402.08713
  "Table 1 (arXiv:2402.08713, TOP-22-001_temp.tex L243): joint ATLAS+CMS combination m_t = 172.52 +- 0.14 (stat) +- 0.30 (syst) = 172.52 +- 0.33 GeV (col 1); ATLAS-only 7+8 TeV combination m_t = 172.71 +- 0.25 (stat) +- 0.41 (syst) = 172.71 +- 0.48 GeV (col 2); CMS-only 7+8 TeV combination m_t = 172.52 +- 0.14 (stat) +- 0.39 (syst) = 172.52 +- 0.42 GeV (col 3, resolving the s921 provenance question on `top_mass_atlas`)"

PAPER: PDG 2024, Navas et al., "Review of Particle Physics", Phys. Rev. D 110, 030001 (2024)
  url: https://doi.org/10.1103/PhysRevD.110.030001
  doi: 10.1103/PhysRevD.110.030001
  cited_by: 8000
  "Top quark mass world average: m_t = 172.57 +- 0.29 GeV (2024 Listings average; PDG 2022 Workman/PTEP gave 172.69 +- 0.30 — edition DOI corrected pass-28)"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Validation.ParticlePhysics.HiggsTest

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- Top quark mass from the ATLAS+CMS combination of the 7 and 8 TeV measurements (2024):
    m_t = 172.52 ± 0.14 (stat) ± 0.30 (syst) GeV, stored here with the quadrature sum ± 0.33 GeV.
    **CITATION REPAIRED (s921):** this row was labelled "CMS Collaboration, PRL 132, 252001"
    with a DOI that does not resolve; the value is the joint ATLAS+CMS combination
    (Table 1, column 1 of arXiv:2402.08713).
    Reference: ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024). -/
def top_mass_cms : Measurement where
  experimentName := "Top quark mass (ATLAS+CMS 7+8 TeV combination, 2024)"
  source := "ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024), Table 1 col 1"
  doi := "10.1103/PhysRevLett.132.261902"
  year := 2024
  value := 17252 / 100 -- 172.52 GeV
  uncertainty := 33 / 100 -- +- 0.33 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Top quark mass, 172.52 ± 0.42 GeV: CMS-only 7+8 TeV combination from Table 1, column 3
    (and text p. 4 / `TOP-22-001_temp.tex` line 243) of ATLAS and CMS Collaborations,
    Phys. Rev. Lett. 132, 261902 (2024), arXiv:2402.08713:
    `m_t^CMS = 172.52 ± 0.14 (stat) ± 0.39 (syst) = 172.52 ± 0.42 GeV`.
    **PRIMARY-SOURCE RESOLUTION:** Originally mis-labeled as "ATLAS" when `top_mass_cms`
    took the joint ATLAS+CMS value (172.52 ± 0.33 GeV) instead of the CMS-only column
    (172.52 ± 0.42 GeV). The declaration name `top_mass_atlas` and its exact rational
    bounds are preserved for downstream compatibility; the companion ATLAS-only 7+8 TeV
    combination (172.71 ± 0.48 GeV, Table 1 col 2) is encoded below as
    `top_mass_atlas_7_8_tev`. -/
def top_mass_atlas : Measurement where
  experimentName := "Top quark mass (CMS-only 7+8 TeV combination, PRL 132, 261902 Table 1 col 3)"
  source := "ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024), arXiv:2402.08713 Table 1 col 3 (CMS-only 7+8 TeV combination: 172.52 ± 0.14 (stat) ± 0.39 (syst) = 172.52 ± 0.42 GeV)"
  doi := "10.1103/PhysRevLett.132.261902"
  year := 2024
  value := 17252 / 100 -- 172.52 GeV
  uncertainty := 42 / 100 -- +- 0.42 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Top quark mass from the ATLAS-only 7+8 TeV combination (Table 1, column 2 and L243
    of ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024), arXiv:2402.08713):
    `m_t^ATLAS = 172.71 ± 0.25 (stat) ± 0.41 (syst) = 172.71 ± 0.48 GeV`. -/
def top_mass_atlas_7_8_tev : Measurement where
  experimentName := "Top quark mass (ATLAS-only 7+8 TeV combination, PRL 132, 261902 Table 1 col 2)"
  source := "ATLAS and CMS Collaborations, Phys. Rev. Lett. 132, 261902 (2024), arXiv:2402.08713 Table 1 col 2"
  doi := "10.1103/PhysRevLett.132.261902"
  year := 2024
  value := 17271 / 100 -- 172.71 GeV
  uncertainty := 48 / 100 -- +- 0.48 GeV = sqrt(0.25^2 + 0.41^2) GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- Top quark mass (PDG 2024 world average).
    Reference: PDG 2024, Navas et al., Phys. Rev. D 110, 030001 (2024).

    **Edition provenance (pass-28 correction).** The literals 172.57 ± 0.29
    are the PDG **2024** average of published direct measurements (Navas et
    al., Top Quark Listings, rpp2024) — verified against both editions:
    PDG 2022 (Workman et al., PTEP 2022, 083C01) gives 172.69 ± 0.30, which
    matches NEITHER literal. This def was previously labeled "PDG 2024"
    while carrying the PDG-2022 DOI (10.1093/ptep/ptac097): the label was
    right, the DOI was the prior edition's. DOI and author are harmonized
    to the edition the number actually comes from; the kernel-consumed
    value/uncertainty are untouched (consumers: `top_yukawa_near_unity`,
    `topYukawaSq_derived_mem_band`, `topQuarkMassTest_consistent`, the
    long-chain bundle). Fine print: 172.57 ± 0.29 is the 2024 *Listings*
    average; the 2024 top-quark review's own headline average is
    172.56 ± 0.31 — the file transcribes the former. -/
def top_mass_world : Measurement where
  experimentName := "Top quark mass (PDG 2024 world average)"
  source := "PDG 2024, Navas et al., Phys. Rev. D 110, 030001"
  doi := "10.1103/PhysRevD.110.030001"
  year := 2024
  value := 17257 / 100 -- 172.57 GeV
  uncertainty := 29 / 100 -- +- 0.29 GeV
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-! ## Basic properties -/

/-- The measured top quark mass is positive.
    m_t - uncertainty = 172.28 GeV > 0. -/
theorem top_mass_positive :
    (0 : ℝ) < (top_mass_world.value : ℝ) - top_mass_world.uncertainty := by
  simp [top_mass_world]; norm_num

/-! ## CMS-ATLAS consistency -/

/-- Both 172.52 GeV rows are consistent: their intervals lie within [172, 173].
    `top_mass_cms` (ATLAS+CMS joint combination) interval: [172.19, 172.85] GeV
    `top_mass_atlas` (CMS-only 7+8 TeV combination, Table 1 col 3) interval: [172.10, 172.94] GeV
    Both are subsets of [172, 173]. -/
theorem top_mass_cms_atlas_consistent :
    top_mass_cms.consistentWith (Set.Icc (172 : ℝ) 173) ∧
    top_mass_atlas.consistentWith (Set.Icc (172 : ℝ) 173) := by
  constructor
  · apply Measurement.consistentWith_Icc
    · simp [top_mass_cms]; norm_num
    · simp [top_mass_cms]; norm_num
  · apply Measurement.consistentWith_Icc
    · simp [top_mass_atlas]; norm_num
    · simp [top_mass_atlas]; norm_num

/-- The ATLAS-only 7+8 TeV combination (`172.71 ± 0.48 GeV`, interval `[172.23, 173.19] GeV`)
    is consistent with both the narrow `[172, 174] GeV` window and the SM naturalness
    window `[150, 200] GeV`. -/
theorem top_mass_atlas_7_8_tev_consistent :
    top_mass_atlas_7_8_tev.consistentWith (Set.Icc (172 : ℝ) 174) ∧
    top_mass_atlas_7_8_tev.consistentWith (Set.Icc (150 : ℝ) 200) := by
  constructor
  · apply Measurement.consistentWith_Icc <;> (simp [top_mass_atlas_7_8_tev]; norm_num)
  · apply Measurement.consistentWith_Icc <;> (simp [top_mass_atlas_7_8_tev]; norm_num)

/-- All four top-quark mass determinations (joint ATLAS+CMS `172.52 ± 0.33`,
    CMS-only `172.52 ± 0.42`, ATLAS-only `172.71 ± 0.48`, and PDG 2024 `172.57 ± 0.29`)
    mutually overlap at `172.52 GeV`. -/
theorem top_mass_all_four_overlap :
    ∃ m : ℝ,
      m ∈ top_mass_cms.interval ∧
      m ∈ top_mass_atlas.interval ∧
      m ∈ top_mass_atlas_7_8_tev.interval ∧
      m ∈ top_mass_world.interval := by
  refine ⟨17252 / 100, ?_, ?_, ?_, ?_⟩ <;>
    · simp only [Measurement.interval, Set.mem_Icc,
        top_mass_cms, top_mass_atlas, top_mass_atlas_7_8_tev, top_mass_world]
      norm_num

/-! ## Sanity bounds -/

/-- The top quark mass is above 170 GeV. -/
theorem top_mass_sanity_lower :
    (170 : ℝ) < (top_mass_world.value : ℝ) := by
  simp [top_mass_world]; norm_num

/-- The top quark mass is below 175 GeV. -/
theorem top_mass_sanity_upper :
    (top_mass_world.value : ℝ) < 175 := by
  simp [top_mass_world]; norm_num

/-! ## Mass hierarchy -/

/-- The top quark is heavier than the W boson: even the lower bound of the
    top mass interval (172.28 GeV) is well above the W boson mass (~80.4 GeV).
    We prove m_t - uncertainty > 80.5 GeV as a conservative bound. -/
theorem top_heavier_than_w :
    (805 / 10 : ℝ) < (top_mass_world.value : ℝ) - top_mass_world.uncertainty := by
  simp [top_mass_world]; norm_num

/-! ## Yukawa coupling -/

/-- The ratio m_t / v (where v = 246.22 GeV is the Higgs VEV) lies in [0.69, 0.72].
    This means the top Yukawa coupling y_t = sqrt(2) * m_t / v is close to 1,
    uniquely among all fermions.

    Proof: 17257/24622 ~ 0.7009, and we verify 69/100 <= 17257/24622 <= 72/100
    by cross-multiplying. -/
theorem top_yukawa_near_unity :
    (top_mass_world.value : ℝ) / (24622 / 100 : ℝ) ∈ Set.Icc (69/100 : ℝ) (72/100) := by
  simp [top_mass_world]
  constructor <;> norm_num

/-! ## Yukawa coupling, derived from the Fermi constant (pass 28)

Until pass 28 the Yukawa divisor `24622/100` above was a bare literal with
no kernel tie to the Higgs VEV Measurement it transcribes, and nothing
derived `y_t` from first principles. The three declarations below (1) lock
the literal to `higgs_vev.value` as an exact-`ℚ` identity, (2) derive
`y_t² = 2 m_t²/v² = 2√2·G_F·m_t²` from the measured Fermi constant via the
tree-level relation `v² = (√2 G_F)⁻¹`, and (3) bundle the committed
`[0.69, 0.72]` band (restated over the Measurement, no bare literal) with
the derived `y_t²` band — the `*_matches_derived` campaign idiom. -/

/-- **Lock:** the bare Yukawa divisor `24622/100` in `top_yukawa_near_unity`
    IS the Higgs-VEV Measurement value (`higgs_vev.value` = 246.22 GeV),
    itself reproduced from the measured Fermi constant
    (`higgs_vev_matches_derived`, HiggsTest). Exact `ℚ` identity —
    asserted-literal drift on either side breaks this. -/
theorem top_yukawa_divisor_locked : (24622 / 100 : ℚ) = higgs_vev.value := by
  norm_num [higgs_vev]

/-- **Top Yukawa squared derived from the Fermi constant**:
    `y_t² = 2 m_t²/v² = 2√2·G_F·m_t²` via the tree-level relation
    `v² = (√2 G_F)⁻¹`. DERIVED: the electroweak relation. ASSERTED (measured
    inputs): `G_F` (`fermiConstant_GeVm2`, PDG 2025/2026 constants table —
    refreshed s726) and `m_t` (`top_mass_world`, PDG 2024). `y_t` itself
    (≈ 0.9912) is not extracted (avoids a second square root). -/
noncomputable def topYukawaSq_derived : ℝ :=
  2 * Real.sqrt 2 * fermiConstant_GeVm2 * ((top_mass_world.value : ℝ)) ^ 2

/-- **y_t² ∈ [0.982, 0.983] — DERIVED, not asserted**; central value 0.98246
    (so `y_t ≈ 0.9912`, near unity). The band arithmetic is exact-rational
    with `√2` bracketed by `[1.4142, 1.4143]` (the `higgsVev_derived_mem_band`
    idiom). Flip test: a PDG `m_t` revision of ≳ 0.03 GeV (e.g. 172.57 →
    172.4 gives 0.9805) or any `G_F` slip in the 4th significant digit or
    earlier leaves the band. -/
theorem topYukawaSq_derived_mem_band :
    topYukawaSq_derived ∈ Set.Icc (982/1000 : ℝ) (983/1000) := by
  unfold topYukawaSq_derived fermiConstant_GeVm2
  have h2lo : (14142 / 10000 : ℝ) ≤ Real.sqrt 2 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2hi : Real.sqrt 2 ≤ 14143 / 10000 := by
    rw [show (14143 / 10000 : ℝ) = Real.sqrt ((14143 / 10000) ^ 2) from
      (Real.sqrt_sq (by norm_num)).symm]
    exact Real.sqrt_le_sqrt (by norm_num)
  simp only [top_mass_world]
  refine ⟨?_, ?_⟩ <;> push_cast <;> nlinarith [h2lo, h2hi]

/-- **Matches-derived:** the committed headline band restated over the
    Measurement (no bare literal) AND the first-principles `y_t²` band.
    DERIVED: the electroweak relation `v² = (√2 G_F)⁻¹` + the band
    arithmetic. ASSERTED: the `G_F` and `m_t` literals (measured inputs).
    CITED: PDG 2026 (G_F) / PDG 2024 (m_t). The committed `[0.69, 0.72]`
    band is untouched — restated via `top_yukawa_divisor_locked`, never
    widened. -/
theorem top_yukawa_matches_derived_via_fermi :
    (top_mass_world.value : ℝ) / (higgs_vev.value : ℝ) ∈ Set.Icc (69/100 : ℝ) (72/100) ∧
    topYukawaSq_derived ∈ Set.Icc (982/1000 : ℝ) (983/1000) := by
  refine ⟨?_, topYukawaSq_derived_mem_band⟩
  have h := top_yukawa_near_unity
  rw [show ((higgs_vev.value : ℝ)) = (24622 / 100 : ℝ) by norm_num [higgs_vev]]
  exact h

/-! ## Falsification -/

/-- Some technicolor and composite Higgs models predicted a lighter top quark
    (m_t < 100 GeV). The measured top mass violates the bound [0, 100] GeV. -/
theorem technicolor_light_top_violates :
    ¬ (top_mass_world.consistentWith (Set.Icc (0 : ℝ) 100)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff top_mass_world 0 100).mp hc
  simp [top_mass_world] at this
  linarith [this.2]

/-- Any theory T predicting m_t < 100 GeV is falsified by the PDG world average.
    This rules out early technicolor variants that predicted a lighter top quark. -/
theorem technicolor_light_top_falsified (T : Prop)
    (hT : T → top_mass_world.consistentWith (Set.Icc (0 : ℝ) 100)) : ¬ T :=
  Measurement.falsifies hT technicolor_light_top_violates

/-! ## TestablePrediction instance -/

/-- Phantom type for the top quark mass testable prediction. -/
inductive TopQuarkMassTest : Type

/-- The top quark mass test: SM naturalness predicts m_t in [150, 200] GeV.
    The lower bound comes from direct search exclusion at LEP/Tevatron,
    the upper bound from perturbative unitarity of top Yukawa coupling. -/
noncomputable instance : TestablePrediction TopQuarkMassTest where
  theoreticalBound := Set.Icc 150 200
  measurement := top_mass_world

/-- The top quark mass is consistent with the SM naturalness window [150, 200] GeV. -/
theorem topQuarkMassTest_consistent :
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) := by
  change top_mass_world.consistentWith (Set.Icc 150 200)
  apply Measurement.consistentWith_Icc
  · simp [top_mass_world]; norm_num
  · simp [top_mass_world]; norm_num

/-! ## Type checks -/

#check top_mass_cms
#check top_mass_atlas
#check top_mass_atlas_7_8_tev
#check top_mass_world
#check top_mass_positive
#check top_mass_cms_atlas_consistent
#check top_mass_atlas_7_8_tev_consistent
#check top_mass_all_four_overlap
#check top_mass_sanity_lower
#check top_mass_sanity_upper
#check top_heavier_than_w
#check top_yukawa_near_unity
#check top_yukawa_divisor_locked
#check topYukawaSq_derived
#check @topYukawaSq_derived_mem_band
#check @top_yukawa_matches_derived_via_fermi
#check technicolor_light_top_violates
#check technicolor_light_top_falsified
#check TopQuarkMassTest
#check topQuarkMassTest_consistent

/-! ## Long-chain reasoning: top quark mass + Yukawa + W-hierarchy + technicolor falsifier -/

/-- **Long-chain reasoning theorem** bundling top-quark precision
    measurements + Yukawa coupling + mass hierarchy + technicolor
    falsification.

    ### The chain

    1. **Two-row consistency** (`top_mass_cms_atlas_consistent`): the ATLAS+CMS
       combination and the CMS-only 7+8 TeV combination both lie in `[172, 173]` GeV.
    2. **Top heavier than W** (`top_heavier_than_w`): `m_t 1σ lower > 80.5 GeV`.
    3. **Top Yukawa near unity** (`top_yukawa_near_unity`):
       `m_t/v ∈ [0.69, 0.72]` — `y_t = √2·m_t/v ≈ 1`.
    4. **Technicolor falsification** (`technicolor_light_top_violates`):
       light-top (< 100 GeV) excluded.

    Chain depth: 4 named cross-refs → bundle. -/
theorem top_quark_long_chain_yukawa_hierarchy_falsifier :
    (top_mass_cms.consistentWith (Set.Icc (172 : ℝ) 173) ∧
     top_mass_atlas.consistentWith (Set.Icc (172 : ℝ) 173)) ∧
    (805 / 10 : ℝ) < (top_mass_world.value : ℝ) -
      (top_mass_world.uncertainty : ℝ) ∧
    (top_mass_world.value : ℝ) / (24622 / 100 : ℝ) ∈
      Set.Icc (69 / 100 : ℝ) (72 / 100) ∧
    ¬ top_mass_world.consistentWith (Set.Icc (0 : ℝ) 100) :=
  ⟨top_mass_cms_atlas_consistent,
   top_heavier_than_w,
   top_yukawa_near_unity,
   technicolor_light_top_violates⟩

#check top_quark_long_chain_yukawa_hierarchy_falsifier

/-- **LHC Run-1 top-quark combinations match derived Fermi-Yukawa band and 4-way overlap.**
    Proves that the top Yukawa squared `2 √2 G_F m_t²` evaluated at the ATLAS+CMS
    joint combination (`top_mass_cms = 172.52 GeV`) lands in `[0.981, 0.983]`, and
    conjoins the `[172, 173]` / `[172, 174]` consistency certificates and 4-way
    interval overlap (`top_mass_all_four_overlap`). -/
theorem top_quark_lhc_combinations_matches_derived :
    2 * Real.sqrt 2 * fermiConstant_GeVm2 * ((top_mass_cms.value : ℝ)) ^ 2 ∈
      Set.Icc (981/1000 : ℝ) (983/1000) ∧
    (top_mass_cms.consistentWith (Set.Icc (172 : ℝ) 173) ∧
     top_mass_atlas.consistentWith (Set.Icc (172 : ℝ) 173)) ∧
    (top_mass_atlas_7_8_tev.consistentWith (Set.Icc (172 : ℝ) 174) ∧
     top_mass_atlas_7_8_tev.consistentWith (Set.Icc (150 : ℝ) 200)) ∧
    (∃ m : ℝ,
      m ∈ top_mass_cms.interval ∧
      m ∈ top_mass_atlas.interval ∧
      m ∈ top_mass_atlas_7_8_tev.interval ∧
      m ∈ top_mass_world.interval) := by
  refine ⟨?_, top_mass_cms_atlas_consistent,
          top_mass_atlas_7_8_tev_consistent, top_mass_all_four_overlap⟩
  unfold fermiConstant_GeVm2
  have h2lo : (14142 / 10000 : ℝ) ≤ Real.sqrt 2 := Real.le_sqrt_of_sq_le (by norm_num)
  have h2hi : Real.sqrt 2 ≤ 14143 / 10000 := by
    rw [show (14143 / 10000 : ℝ) = Real.sqrt ((14143 / 10000) ^ 2) from
      (Real.sqrt_sq (by norm_num)).symm]
    exact Real.sqrt_le_sqrt (by norm_num)
  simp only [top_mass_cms, Set.mem_Icc]
  push_cast
  constructor <;> linarith

#check @top_quark_lhc_combinations_matches_derived
assert_no_sorry top_quark_lhc_combinations_matches_derived

/-- **Top Yukawa squared 2 (m_t / v)² from VEV literal matches derived Fermi band.**
    Proves that the direct VEV-ratio formula `2 (m_t / v)²` lands in the same
    `[0.982, 0.983]` band as `topYukawaSq_derived`, conjoined with the exact VEV
    divisor identity `(24622 / 100 : ℚ) = higgs_vev.value` (`top_yukawa_divisor_locked`)
    and `TestablePrediction.isConsistent (alpha := TopQuarkMassTest)`. -/
theorem top_quark_yukawa_vev_identity_matches_derived :
    2 * ((top_mass_world.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2 ∈
      Set.Icc (982/1000 : ℝ) (983/1000) ∧
    (24622 / 100 : ℚ) = higgs_vev.value ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) := by
  refine ⟨?_, top_yukawa_divisor_locked, topQuarkMassTest_consistent⟩
  simp only [top_mass_world, higgs_vev, Set.mem_Icc]
  norm_num

#check @top_quark_yukawa_vev_identity_matches_derived
assert_no_sorry top_quark_yukawa_vev_identity_matches_derived

example :
    2 * ((top_mass_world.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2 ∈
      Set.Icc (982/1000 : ℝ) (983/1000) :=
  top_quark_yukawa_vev_identity_matches_derived.1

local elab "assert_pure_kernel " n:ident : command => do
  let name ← Lean.Elab.Command.liftCoreM <| Lean.Elab.realizeGlobalConstNoOverloadWithInfo n
  let axs ← Lean.collectAxioms name
  let standard : List Lean.Name := [``propext, ``Classical.choice, ``Quot.sound]
  let extra := axs.toList.filter (fun a => !standard.contains a)
  if !extra.isEmpty then
    Lean.throwError "assert_pure_kernel failed: '{name}' depends on {extra}"

/-- **ATLAS Run-1 top-quark combination matches derived Fermi-Yukawa and VEV-ratio bands.**
    Proves that both the Fermi-derived Yukawa squared `2 √2 G_F m_t²` and the VEV-ratio
    formula `2 (m_t / v)²` evaluated at the ATLAS-only 7+8 TeV combination
    (`top_mass_atlas_7_8_tev = 172.71 GeV`) land in `[0.983, 0.985]`, conjoined with
    `top_mass_atlas_7_8_tev_consistent` and `top_mass_all_four_overlap`. -/
theorem top_w7_atlas_run1_yukawa_and_consistency_matches_derived :
    2 * Real.sqrt 2 * fermiConstant_GeVm2 * ((top_mass_atlas_7_8_tev.value : ℝ)) ^ 2 ∈
      Set.Icc (983 / 1000 : ℝ) (985 / 1000) ∧
    2 * ((top_mass_atlas_7_8_tev.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2 ∈
      Set.Icc (983 / 1000 : ℝ) (985 / 1000) ∧
    (top_mass_atlas_7_8_tev.consistentWith (Set.Icc (172 : ℝ) 174) ∧
     top_mass_atlas_7_8_tev.consistentWith (Set.Icc (150 : ℝ) 200)) ∧
    (∃ m : ℝ,
      m ∈ top_mass_cms.interval ∧
      m ∈ top_mass_atlas.interval ∧
      m ∈ top_mass_atlas_7_8_tev.interval ∧
      m ∈ top_mass_world.interval) := by
  refine ⟨?_, ?_, top_mass_atlas_7_8_tev_consistent, top_mass_all_four_overlap⟩
  · unfold fermiConstant_GeVm2
    have h2lo : (14142 / 10000 : ℝ) ≤ Real.sqrt 2 := Real.le_sqrt_of_sq_le (by norm_num)
    have h2hi : Real.sqrt 2 ≤ 14143 / 10000 := by
      rw [show (14143 / 10000 : ℝ) = Real.sqrt ((14143 / 10000) ^ 2) from
        (Real.sqrt_sq (by norm_num)).symm]
      exact Real.sqrt_le_sqrt (by norm_num)
    simp only [top_mass_atlas_7_8_tev, Set.mem_Icc]
    push_cast
    constructor <;> linarith
  · simp only [top_mass_atlas_7_8_tev, higgs_vev, Set.mem_Icc]
    norm_num

#check @top_w7_atlas_run1_yukawa_and_consistency_matches_derived
assert_no_sorry top_w7_atlas_run1_yukawa_and_consistency_matches_derived
assert_pure_kernel top_w7_atlas_run1_yukawa_and_consistency_matches_derived

/-- **Top-to-Higgs squared mass ratio matches derived Yukawa-to-quartic coupling ratio `y_t² / (4 λ)`.**
    Proves that the tree-level coupling ratio `y_t² / (4 λ)` (where `y_t² = 2 (m_t / v)²`
    and `λ = m_H² / (2 v²)`) equals `m_t² / m_H²` with common VEV `v` canceling out, that
    `m_t² / m_H² ∈ [1.89, 1.91]`, and conjoins `topYukawaSq_derived_mem_band`,
    `higgs_quartic_lambda_derived`, and the consistency certificates for `TopQuarkMassTest`
    and `HiggsMassTest`. -/
theorem top_w7_top_to_higgs_mass_ratio_matches_derived :
    (2 * ((top_mass_world.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2) /
      (4 * ((higgs_mass_combined.value : ℝ) ^ 2 / (2 * (higgs_vev.value : ℝ) ^ 2))) =
      (top_mass_world.value : ℝ) ^ 2 / (higgs_mass_combined.value : ℝ) ^ 2 ∧
    (top_mass_world.value : ℝ) ^ 2 / (higgs_mass_combined.value : ℝ) ^ 2 ∈
      Set.Icc (189 / 100 : ℝ) (191 / 100) ∧
    topYukawaSq_derived ∈ Set.Icc (982 / 1000 : ℝ) (983 / 1000) ∧
    (higgs_mass_combined.value : ℝ) ^ 2 / (2 * (higgs_vev.value : ℝ) ^ 2) ∈
      Set.Icc (129 / 1000 : ℝ) (130 / 1000) ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨?_, ?_, topYukawaSq_derived_mem_band, higgs_quartic_lambda_derived,
          topQuarkMassTest_consistent, higgsMassTest_consistent⟩
  · simp only [top_mass_world, higgs_vev, higgs_mass_combined]
    norm_num
  · simp only [top_mass_world, higgs_mass_combined, Set.mem_Icc]
    norm_num

#check @top_w7_top_to_higgs_mass_ratio_matches_derived
assert_no_sorry top_w7_top_to_higgs_mass_ratio_matches_derived
assert_pure_kernel top_w7_top_to_higgs_mass_ratio_matches_derived

/-- **Uncorrelated inverse-variance ATLAS+CMS 7+8 TeV weighted mean and four-determination Yukawa spread lock.**
    Proves that the uncorrelated inverse-variance weighted average
    `(m_CMS σ_ATLAS² + m_ATLAS σ_CMS²) / (σ_CMS² + σ_ATLAS²) = 1950407 / 11300 ≈ 172.602` GeV
    of the CMS-only (`top_mass_atlas`) and ATLAS-only (`top_mass_atlas_7_8_tev`) 7+8 TeV
    combinations lies inside all four recorded 1σ intervals (`top_mass_cms`, `top_mass_atlas`,
    `top_mass_atlas_7_8_tev`, `top_mass_world`), differs from `top_mass_world.value` by `< 0.04` GeV,
    and brackets the spread in `y_t² = 2 (m_t / v)²` across the four determinations in
    `[0.0021, 0.0022]`. -/
theorem top_w9_inverse_variance_combination_and_yukawa_spread_matches_derived :
    let m_iv : ℝ :=
      ((top_mass_atlas.value : ℝ) * (top_mass_atlas_7_8_tev.uncertainty : ℝ) ^ 2 +
        (top_mass_atlas_7_8_tev.value : ℝ) * (top_mass_atlas.uncertainty : ℝ) ^ 2) /
        ((top_mass_atlas.uncertainty : ℝ) ^ 2 + (top_mass_atlas_7_8_tev.uncertainty : ℝ) ^ 2)
    m_iv = 1950407 / 11300 ∧
    m_iv ∈ top_mass_cms.interval ∧
    m_iv ∈ top_mass_atlas.interval ∧
    m_iv ∈ top_mass_atlas_7_8_tev.interval ∧
    m_iv ∈ top_mass_world.interval ∧
    |m_iv - (top_mass_world.value : ℝ)| < 4 / 100 ∧
    2 * ((top_mass_atlas_7_8_tev.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2 -
      2 * ((top_mass_cms.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2 ∈
      Set.Icc (21 / 10000 : ℝ) (22 / 10000) := by
  intro m_iv
  have hm : m_iv = 1950407 / 11300 := by
    dsimp [m_iv]
    simp only [top_mass_atlas, top_mass_atlas_7_8_tev]
    norm_num
  refine ⟨hm, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hm]; simp only [Measurement.interval, Set.mem_Icc, top_mass_cms]; constructor <;> norm_num
  · rw [hm]; simp only [Measurement.interval, Set.mem_Icc, top_mass_atlas]; constructor <;> norm_num
  · rw [hm]; simp only [Measurement.interval, Set.mem_Icc, top_mass_atlas_7_8_tev]; constructor <;> norm_num
  · rw [hm]; simp only [Measurement.interval, Set.mem_Icc, top_mass_world]; constructor <;> norm_num
  · rw [hm, abs_lt]; simp only [top_mass_world]; constructor <;> norm_num
  · simp only [top_mass_atlas_7_8_tev, top_mass_cms, higgs_vev, Set.mem_Icc]
    constructor <;> norm_num

/-- **One-loop Higgs quartic beta-function top-box dominance (`16 π² β_λ^{(t,H)} ∈ [-3.87, -3.86] < 0`) lock.**
    Evaluates the one-loop `(y_t, λ)`-sector renormalization-group combination
    `24 λ² + 12 λ y_t² − 6 y_t⁴` from the tree-level couplings
    `y_t² = 2 (m_t / v)²` and `λ = m_H² / (2 v²)`, proving the exact VEV-quartic identity
    `24 λ² + 12 λ y_t² − 6 y_t⁴ = 6 (m_H⁴ + 2 m_H² m_t² − 4 m_t⁴) / v⁴`, enclosing its
    value at `top_mass_world` in `[-3.87, -3.86]` (negative because the `-6 y_t⁴` top-quark
    box loop dominates `+24 λ² + 12 λ y_t²`), and contrasting it with the positive sign at
    a hypothetical light top mass `m_t = 80` GeV (`technicolor_light_top_violates`). -/
theorem top_w9_electroweak_vacuum_beta_lambda_top_dominance_matches_derived :
    let yt2 : ℝ := 2 * ((top_mass_world.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2
    let lam : ℝ := (higgs_mass_combined.value : ℝ) ^ 2 / (2 * (higgs_vev.value : ℝ) ^ 2)
    24 * lam ^ 2 + 12 * lam * yt2 - 6 * yt2 ^ 2 =
      6 * ((higgs_mass_combined.value : ℝ) ^ 4 +
        2 * (higgs_mass_combined.value : ℝ) ^ 2 * (top_mass_world.value : ℝ) ^ 2 -
        4 * (top_mass_world.value : ℝ) ^ 4) / (higgs_vev.value : ℝ) ^ 4 ∧
    24 * lam ^ 2 + 12 * lam * yt2 - 6 * yt2 ^ 2 ∈
      Set.Icc (-387 / 100 : ℝ) (-386 / 100) ∧
    0 < 24 * lam ^ 2 + 12 * lam * (2 * ((80 : ℝ) / (higgs_vev.value : ℝ)) ^ 2) -
      6 * (2 * ((80 : ℝ) / (higgs_vev.value : ℝ)) ^ 2) ^ 2 ∧
    ¬ top_mass_world.consistentWith (Set.Icc (0 : ℝ) 100) ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) := by
  intro yt2 lam
  refine ⟨?_, ?_, ?_, technicolor_light_top_violates, topQuarkMassTest_consistent⟩
  · dsimp [yt2, lam]
    simp only [top_mass_world, higgs_vev, higgs_mass_combined]
    norm_num
  · dsimp [yt2, lam]
    simp only [top_mass_world, higgs_vev, higgs_mass_combined, Set.mem_Icc]
    constructor <;> norm_num
  · dsimp [lam]
    simp only [higgs_vev, higgs_mass_combined]
    norm_num

#check @top_w9_inverse_variance_combination_and_yukawa_spread_matches_derived
#check @top_w9_electroweak_vacuum_beta_lambda_top_dominance_matches_derived
assert_no_sorry top_w9_inverse_variance_combination_and_yukawa_spread_matches_derived
assert_no_sorry top_w9_electroweak_vacuum_beta_lambda_top_dominance_matches_derived
assert_pure_kernel top_w9_inverse_variance_combination_and_yukawa_spread_matches_derived
assert_pure_kernel top_w9_electroweak_vacuum_beta_lambda_top_dominance_matches_derived

example :
    (top_mass_world.value : ℝ) ^ 2 / (higgs_mass_combined.value : ℝ) ^ 2 ∈
      Set.Icc (189 / 100 : ℝ) (191 / 100) :=
  top_w7_top_to_higgs_mass_ratio_matches_derived.2.1

/-! ## Wave 14 (s992): CMS-only Yukawa + stat/syst quadrature & t → Wb phase-space suppression -/

/-- **Derived CMS-only top Yukawa coupling and LHC stat/syst quadrature lock.**
    Proves the algebraic tree-level Yukawa identity `2 (m_t / v)² = 2 m_t² / v²`,
    verifies that the joint ATLAS+CMS (`top_mass_cms`) and CMS-only (`top_mass_atlas`)
    7+8 TeV combinations produce identical central Yukawa squared values inside
    `[0.981, 0.983]`, connects the PRL 132, 261902 statistical and systematic
    quadrature sums (`0.14² + 0.30² = 0.1096` vs `0.33² = 0.1089` for joint, and
    `0.25² + 0.41² = 0.2306` vs `0.48² = 0.2304` for ATLAS-only) to the recorded
    uncertainties, and bundles `TopQuarkMassTest` and `HiggsMassTest` consistency. -/
theorem top_s992_cms_only_yukawa_and_stat_syst_quadrature_matches_derived :
    (∀ m_t v : ℝ, 2 * (m_t / v) ^ 2 = 2 * m_t ^ 2 / v ^ 2) ∧
    2 * ((top_mass_cms.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2 =
      2 * ((top_mass_atlas.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2 ∧
    2 * ((top_mass_cms.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2 ∈
      Set.Icc (981 / 1000 : ℝ) (983 / 1000) ∧
    (14 / 100 : ℝ) ^ 2 + (30 / 100 : ℝ) ^ 2 - (top_mass_cms.uncertainty : ℝ) ^ 2 =
      7 / 10000 ∧
    (25 / 100 : ℝ) ^ 2 + (41 / 100 : ℝ) ^ 2 -
      (top_mass_atlas_7_8_tev.uncertainty : ℝ) ^ 2 = 2 / 10000 ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨fun m_t v => by ring, ?_, ?_, ?_, ?_,
    topQuarkMassTest_consistent, higgsMassTest_consistent⟩
  · simp only [top_mass_cms, top_mass_atlas]
  · simp only [top_mass_cms, higgs_vev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [top_mass_cms]
    norm_num
  · simp only [top_mass_atlas_7_8_tev]
    norm_num

/-- **Derived `t → W b` on-shell kinematic phase-space factor and top/W mass ratio lock.**
    Proves the exact polynomial factorization of the tree-level `t → W⁺ b` kinematic
    phase-space suppression factor `(1 - r)² (1 + 2r) = 1 - 3r² + 2r³` where
    `r = m_W² / m_t²`, encloses `r = ((805 / 10) / top_mass_world.value)²` at the
    committed `top_heavier_than_w` W-mass threshold `80.5` GeV in `[0.217, 0.218]`,
    encloses the phase-space suppression factor `(1 - r)² (1 + 2r)` in `[0.878, 0.879]`,
    encloses the linear mass ratio `m_t / 80.5` in `[2.14, 2.15]`, and bundles
    `top_heavier_than_w`, `TopQuarkMassTest`, and `HiggsMassTest` consistency. -/
theorem top_s992_top_w_mass_ratio_and_phase_space_suppression_matches_derived :
    (∀ r : ℝ, (1 - r) ^ 2 * (1 + 2 * r) = 1 - 3 * r ^ 2 + 2 * r ^ 3) ∧
    let r_tw : ℝ := ((805 / 10 : ℝ) / (top_mass_world.value : ℝ)) ^ 2
    r_tw ∈ Set.Icc (217 / 1000 : ℝ) (218 / 1000) ∧
    (1 - r_tw) ^ 2 * (1 + 2 * r_tw) ∈ Set.Icc (878 / 1000 : ℝ) (879 / 1000) ∧
    (top_mass_world.value : ℝ) / (805 / 10 : ℝ) ∈
      Set.Icc (214 / 100 : ℝ) (215 / 100) ∧
    (805 / 10 : ℝ) < (top_mass_world.value : ℝ) - top_mass_world.uncertainty ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨fun r => by ring, ?_⟩
  intro r_tw
  refine ⟨?_, ?_, ?_, top_heavier_than_w, topQuarkMassTest_consistent, higgsMassTest_consistent⟩
  · dsimp [r_tw]
    simp only [top_mass_world, Set.mem_Icc]
    constructor <;> norm_num
  · dsimp [r_tw]
    simp only [top_mass_world, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [top_mass_world, Set.mem_Icc]
    constructor <;> norm_num

/-- Tree-level longitudinal W-boson helicity fraction `F_0(r) = 1 / (1 + 2 r)` in
    `t → W⁺ b` decay (`m_b → 0` chiral limit, `r = m_W² / m_t²`). -/
noncomputable def top_w19_longitudinalHelicityFraction (r : ℝ) : ℝ :=
  1 / (1 + 2 * r)

/-- Tree-level left-handed transverse W-boson helicity fraction `F_L(r) = 2 r / (1 + 2 r)` in
    `t → W⁺ b` decay (`m_b → 0` chiral limit, `r = m_W² / m_t²`). -/
noncomputable def top_w19_leftHandedHelicityFraction (r : ℝ) : ℝ :=
  2 * r / (1 + 2 * r)

/-- Top-minus-Higgs squared-mass splitting `m_t² - m_H²` governing the `(y_t, λ)` sector
    of the one-loop Higgs quadratic divergence. -/
noncomputable def top_w19_topHiggsMassSqDiff (m_t m_H : ℝ) : ℝ :=
  m_t ^ 2 - m_H ^ 2

/-- **Derived `t → W⁺ b` longitudinal (`F_0 ≈ 0.697`) and left-handed (`F_L ≈ 0.303`)
    W-boson helicity fractions and Goldstone equivalence dominance.**
    Proves the exact chiral V−A helicity unitarity identity `F_0(r) + F_L(r) = 1` and ratio
    `F_0(r) / F_L(r) = 1 / (2 r)`, encloses `F_0(r_tw)` in `[0.696, 0.697]` and `F_L(r_tw)` in
    `[0.303, 0.304]` at `r_tw = (80.5 / top_mass_world.value)²`, proves longitudinal dominance
    `F_L(r_tw) < F_0(r_tw)`, and conjoins `TopQuarkMassTest` and `HiggsMassTest` consistency. -/
theorem top_w19_w_boson_helicity_fractions_in_top_decay_matches_derived :
    (∀ r : ℝ, 1 + 2 * r ≠ 0 →
      top_w19_longitudinalHelicityFraction r + top_w19_leftHandedHelicityFraction r = 1) ∧
    (∀ r : ℝ, r ≠ 0 → 1 + 2 * r ≠ 0 →
      top_w19_longitudinalHelicityFraction r / top_w19_leftHandedHelicityFraction r =
        1 / (2 * r)) ∧
    let r_tw : ℝ := ((805 / 10 : ℝ) / (top_mass_world.value : ℝ)) ^ 2
    top_w19_longitudinalHelicityFraction r_tw ∈ Set.Icc (696 / 1000 : ℝ) (697 / 1000) ∧
    top_w19_leftHandedHelicityFraction r_tw ∈ Set.Icc (303 / 1000 : ℝ) (304 / 1000) ∧
    top_w19_leftHandedHelicityFraction r_tw < top_w19_longitudinalHelicityFraction r_tw ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨?_, ?_, ?_⟩
  · intro r hr
    unfold top_w19_longitudinalHelicityFraction top_w19_leftHandedHelicityFraction
    field_simp
  · intro r hr1 hr2
    unfold top_w19_longitudinalHelicityFraction top_w19_leftHandedHelicityFraction
    field_simp
  · intro r_tw
    refine ⟨?_, ?_, ?_, topQuarkMassTest_consistent, higgsMassTest_consistent⟩
    · dsimp [r_tw]; unfold top_w19_longitudinalHelicityFraction
      simp only [top_mass_world, Set.mem_Icc]; constructor <;> norm_num
    · dsimp [r_tw]; unfold top_w19_leftHandedHelicityFraction
      simp only [top_mass_world, Set.mem_Icc]; constructor <;> norm_num
    · dsimp [r_tw]; unfold top_w19_leftHandedHelicityFraction top_w19_longitudinalHelicityFraction
      simp only [top_mass_world]; norm_num

/-- **Derived `(y_t, λ)` Veltman squared-mass splitting `m_t² - m_H²` and LHC Run-1
    combination variance hierarchy.**
    Proves the algebraic identity `(2 (m_t / v)² - 4 (m_H² / (2 v²))) v² = 2 (m_t² - m_H²)`,
    evaluates `top_w19_topHiggsMassSqDiff top_mass_world.value higgs_mass_combined.value = 140928424 / 10000` GeV²
    (`∈ [14092, 14093]` GeV²), establishes the strict variance reduction chain across the four
    recorded determinations `σ_world² < σ_CMS² < σ_ATLAS² < σ_ATLAS_7_8²` with exact variance drops,
    and conjoins `TopQuarkMassTest` and `HiggsMassTest` consistency. -/
theorem top_w19_veltman_quadratic_divergence_balance_and_lhc_precision_gain_matches_derived :
    (∀ m_t m_H v : ℝ, v ≠ 0 →
      (2 * (m_t / v) ^ 2 - 4 * (m_H ^ 2 / (2 * v ^ 2))) * v ^ 2 =
        2 * top_w19_topHiggsMassSqDiff m_t m_H) ∧
    top_w19_topHiggsMassSqDiff top_mass_world.value higgs_mass_combined.value =
      140928424 / 10000 ∧
    top_w19_topHiggsMassSqDiff top_mass_world.value higgs_mass_combined.value ∈
      Set.Icc (14092 : ℝ) 14093 ∧
    (top_mass_atlas.uncertainty : ℝ) ^ 2 - (top_mass_cms.uncertainty : ℝ) ^ 2 = 27 / 400 ∧
    (top_mass_atlas_7_8_tev.uncertainty : ℝ) ^ 2 - (top_mass_cms.uncertainty : ℝ) ^ 2 =
      243 / 2000 ∧
    ((top_mass_world.uncertainty : ℝ) ^ 2 < (top_mass_cms.uncertainty : ℝ) ^ 2 ∧
     (top_mass_cms.uncertainty : ℝ) ^ 2 < (top_mass_atlas.uncertainty : ℝ) ^ 2 ∧
     (top_mass_atlas.uncertainty : ℝ) ^ 2 < (top_mass_atlas_7_8_tev.uncertainty : ℝ) ^ 2) ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ⟨?_, ?_, ?_⟩,
    topQuarkMassTest_consistent, higgsMassTest_consistent⟩
  · intro m_t m_H v hv
    unfold top_w19_topHiggsMassSqDiff
    have hv2 : v ^ 2 ≠ 0 := pow_ne_zero 2 hv
    rw [div_pow]
    linear_combination (2 * m_t ^ 2 - 2 * m_H ^ 2) * (div_mul_cancel₀ 1 hv2)
  · unfold top_w19_topHiggsMassSqDiff
    simp only [top_mass_world, higgs_mass_combined]; push_cast; norm_num
  · unfold top_w19_topHiggsMassSqDiff
    simp only [top_mass_world, higgs_mass_combined, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num
  · simp only [top_mass_atlas, top_mass_cms]; norm_num
  · simp only [top_mass_atlas_7_8_tev, top_mass_cms]; norm_num
  · simp only [top_mass_world, top_mass_cms]; norm_num
  · simp only [top_mass_cms, top_mass_atlas]; norm_num
  · simp only [top_mass_atlas, top_mass_atlas_7_8_tev]; norm_num

/-- Longitudinal-minus-left-handed W-boson helicity asymmetry
    `A_{0L}(r) = F_0(r) - F_L(r) = (1 - 2 r) / (1 + 2 r)` in `t → W⁺ b` decay. -/
noncomputable def top_w23_helicityAsymmetry (r : ℝ) : ℝ :=
  (1 - 2 * r) / (1 + 2 * r)

/-- One-loop top-Yukawa self-coupling beta coefficient `(9/2) y_t² = (N_c + 3/2) y_t²` (`N_c = 3`). -/
noncomputable def top_w23_oneLoopTopYukawaBetaCoeff (y_t_sq : ℝ) : ℝ :=
  (9 / 2) * y_t_sq

/-- **Derived `t → W⁺ b` W-boson helicity asymmetry `A_{0L} ∈ [0.393, 0.394]` and
    rest-frame W recoil energy/momentum partition.**
    Proves the exact chiral V−A identities `F_0(r) - F_L(r) = A_{0L}(r)` and
    `F_0(r)² - F_L(r)² = A_{0L}(r)`, encloses `A_{0L}(r_tw)` in `[0.393, 0.394]` at
    `r_tw = (80.5 / top_mass_world.value)²`, proves the rest-frame W energy-momentum partition
    `m_t (1 + r) / 2 + m_t (1 - r) / 2 = m_t` with `p_W ∈ [67.5, 67.6]` GeV and
    `E_W ∈ [105.0, 105.1]` GeV, and conjoins `TopQuarkMassTest` and `HiggsMassTest` consistency. -/
theorem top_w23_helicity_asymmetry_and_w_recoil_kinematics_matches_derived :
    (∀ r : ℝ, 1 + 2 * r ≠ 0 →
      top_w19_longitudinalHelicityFraction r - top_w19_leftHandedHelicityFraction r =
        top_w23_helicityAsymmetry r) ∧
    (∀ r : ℝ, 1 + 2 * r ≠ 0 →
      top_w19_longitudinalHelicityFraction r ^ 2 - top_w19_leftHandedHelicityFraction r ^ 2 =
        top_w23_helicityAsymmetry r) ∧
    (∀ m_t r : ℝ, m_t * (1 + r) / 2 + m_t * (1 - r) / 2 = m_t) ∧
    let r_tw : ℝ := ((805 / 10 : ℝ) / (top_mass_world.value : ℝ)) ^ 2
    top_w23_helicityAsymmetry r_tw ∈ Set.Icc (393 / 1000 : ℝ) (394 / 1000) ∧
    (top_mass_world.value : ℝ) * (1 - r_tw) / 2 ∈ Set.Icc (675 / 10 : ℝ) (676 / 10) ∧
    (top_mass_world.value : ℝ) * (1 + r_tw) / 2 ∈ Set.Icc (1050 / 10 : ℝ) (1051 / 10) ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨?_, ?_, fun m_t r => by ring, ?_⟩
  · intro r hr
    unfold top_w19_longitudinalHelicityFraction top_w19_leftHandedHelicityFraction
      top_w23_helicityAsymmetry
    field_simp
  · intro r hr
    unfold top_w19_longitudinalHelicityFraction top_w19_leftHandedHelicityFraction
      top_w23_helicityAsymmetry
    field_simp
    ring
  · intro r_tw
    refine ⟨?_, ?_, ?_, topQuarkMassTest_consistent, higgsMassTest_consistent⟩
    · dsimp [r_tw]; unfold top_w23_helicityAsymmetry
      simp only [top_mass_world, Set.mem_Icc]; constructor <;> norm_num
    · dsimp [r_tw]; simp only [top_mass_world, Set.mem_Icc]; constructor <;> norm_num
    · dsimp [r_tw]; simp only [top_mass_world, Set.mem_Icc]; constructor <;> norm_num

/-- **Derived one-loop top-Yukawa anomalous dimension `(9/2) y_t² ∈ [4.42, 4.43]` and
    linear top–Higgs mass gap/sum factorization.**
    Proves `(9/2) · (2 (m_t / v)²) = 9 m_t² / v²` and `m_t² - m_H² = (m_t - m_H)(m_t + m_H)`,
    encloses `(9/2) y_t²` at `top_mass_world` in `[4.42, 4.43]`, evaluates the linear mass gap
    `m_t - m_H = 4732 / 100` GeV (`47.32` GeV), sum `m_t + m_H = 29782 / 100` GeV (`297.82` GeV),
    and ratio `m_t / m_H = 17257 / 12525 ∈ [1.37, 1.38]`, and conjoins `TopQuarkMassTest`
    and `HiggsMassTest` consistency. -/
theorem top_w23_yukawa_anomalous_dimension_and_top_higgs_linear_splitting_matches_derived :
    (∀ m_t v : ℝ, top_w23_oneLoopTopYukawaBetaCoeff (2 * (m_t / v) ^ 2) =
      9 * m_t ^ 2 / v ^ 2) ∧
    (∀ m_t m_H : ℝ, top_w19_topHiggsMassSqDiff m_t m_H = (m_t - m_H) * (m_t + m_H)) ∧
    top_w23_oneLoopTopYukawaBetaCoeff
      (2 * ((top_mass_world.value : ℝ) / (higgs_vev.value : ℝ)) ^ 2) ∈
      Set.Icc (442 / 100 : ℝ) (443 / 100) ∧
    (top_mass_world.value : ℝ) - higgs_mass_combined.value = 4732 / 100 ∧
    (top_mass_world.value : ℝ) + higgs_mass_combined.value = 29782 / 100 ∧
    (top_mass_world.value : ℝ) / higgs_mass_combined.value = 17257 / 12525 ∧
    (top_mass_world.value : ℝ) / higgs_mass_combined.value ∈
      Set.Icc (137 / 100 : ℝ) (138 / 100) ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨fun m_t v => by unfold top_w23_oneLoopTopYukawaBetaCoeff; ring,
    fun m_t m_H => by unfold top_w19_topHiggsMassSqDiff; ring,
    ?_, ?_, ?_, ?_, ?_, topQuarkMassTest_consistent, higgsMassTest_consistent⟩
  · unfold top_w23_oneLoopTopYukawaBetaCoeff
    simp only [top_mass_world, higgs_vev, Set.mem_Icc]
    constructor <;> norm_num
  · simp only [top_mass_world, higgs_mass_combined]; push_cast; norm_num
  · simp only [top_mass_world, higgs_mass_combined]; push_cast; norm_num
  · simp only [top_mass_world, higgs_mass_combined]; push_cast; norm_num
  · simp only [top_mass_world, higgs_mass_combined, Set.mem_Icc]
    constructor <;> push_cast <;> norm_num

/-- **Tree-level W-helicity product identity (`F_0(r) F_L(r) = 2 r / (1 + 2 r)²`), quadratic unit-sum identity (`A_{0L}(r)² + 4 F_0(r) F_L(r) = 1`), and PDG/CMS 1σ window slacks inside `[170, 175]` GeV match top-quark data.**
    Proves that `F_0(r) * F_L(r) = 2 * r / (1 + 2 * r) ^ 2` and
    `A_{0L}(r) ^ 2 + 4 * F_0(r) * F_L(r) = 1` for `1 + 2 * r ≠ 0`, and pins the lower and upper
    1σ interior window slacks inside `[170, 175]` GeV for `top_mass_world` (`57 / 25` and `107 / 50`)
    and `top_mass_cms` (`219 / 100` and `43 / 20`) alongside `TopQuarkMassTest` and `HiggsMassTest` consistency. -/
theorem top_s1006_helicity_product_identity_and_cms_atlas_window_slacks_matches_derived :
    (∀ r : ℝ, 1 + 2 * r ≠ 0 →
      top_w19_longitudinalHelicityFraction r * top_w19_leftHandedHelicityFraction r =
        2 * r / (1 + 2 * r) ^ 2) ∧
    (∀ r : ℝ, 1 + 2 * r ≠ 0 →
      top_w23_helicityAsymmetry r ^ 2 +
        4 * top_w19_longitudinalHelicityFraction r * top_w19_leftHandedHelicityFraction r = 1) ∧
    (top_mass_world.value - top_mass_world.uncertainty) - 170 = 57 / 25 ∧
    175 - (top_mass_world.value + top_mass_world.uncertainty) = 107 / 50 ∧
    (top_mass_cms.value - top_mass_cms.uncertainty) - 170 = 219 / 100 ∧
    175 - (top_mass_cms.value + top_mass_cms.uncertainty) = 43 / 20 ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨?_, ?_,
          by norm_num [top_mass_world],
          by norm_num [top_mass_world],
          by norm_num [top_mass_cms],
          by norm_num [top_mass_cms],
          topQuarkMassTest_consistent,
          higgsMassTest_consistent⟩
  · intro r hr
    unfold top_w19_longitudinalHelicityFraction top_w19_leftHandedHelicityFraction
    field_simp [hr]
  · intro r hr
    unfold top_w23_helicityAsymmetry top_w19_longitudinalHelicityFraction
      top_w19_leftHandedHelicityFraction
    field_simp [hr]
    ring

/-- **ATLAS Run-1 vs Run-2 central mass shift (`19 / 100 GeV`) and uncertainty reduction (`3 / 50 GeV`), world-to-CMS shift (`1 / 20 GeV`), and electroweak VEV–top splitting (`73.65 GeV` and `418.79 GeV`) match top-quark measurements.**
    Evaluates `top_mass_atlas_7_8_tev.value - top_mass_atlas.value = 19 / 100`,
    `top_mass_atlas_7_8_tev.uncertainty - top_mass_atlas.uncertainty = 3 / 50`, and
    `top_mass_world.value - top_mass_cms.value = 1 / 20`, and pins the VEV–top linear difference
    `higgs_vev.value - top_mass_world.value = 1473 / 20`, sum `41879 / 100`, and difference-of-squares
    identity alongside `TopQuarkMassTest` and `HiggsMassTest` consistency. -/
theorem top_s1006_atlas_run1_vs_run2_shift_and_top_vev_difference_matches_derived :
    top_mass_atlas_7_8_tev.value - top_mass_atlas.value = 19 / 100 ∧
    top_mass_atlas_7_8_tev.uncertainty - top_mass_atlas.uncertainty = 3 / 50 ∧
    top_mass_world.value - top_mass_cms.value = 1 / 20 ∧
    higgs_vev.value - top_mass_world.value = 1473 / 20 ∧
    higgs_vev.value + top_mass_world.value = 41879 / 100 ∧
    higgs_vev.value ^ 2 - top_mass_world.value ^ 2 =
      (higgs_vev.value - top_mass_world.value) * (higgs_vev.value + top_mass_world.value) ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨by norm_num [top_mass_atlas_7_8_tev, top_mass_atlas],
          by norm_num [top_mass_atlas_7_8_tev, top_mass_atlas],
          by norm_num [top_mass_world, top_mass_cms],
          by norm_num [higgs_vev, top_mass_world],
          by norm_num [higgs_vev, top_mass_world],
          by ring,
          topQuarkMassTest_consistent,
          higgsMassTest_consistent⟩

/-- **Tree-level W-helicity ratio (`F_0(r) / F_L(r) = 1 / (2r)`), asymmetry relation (`(1 + A_{0L}(r)) · (2r) = 1 - A_{0L}(r)`), and total two-sided `[170, 175]` GeV window slacks (`221 / 50` and `217 / 50`) match top-quark data.**
    Proves that `F_0(r) / F_L(r) = 1 / (2 * r)` and `(1 + A_{0L}(r)) * (2 * r) = 1 - A_{0L}(r)`
    for `1 + 2 * r ≠ 0` and `r ≠ 0`, and pins the total two-sided 1σ interior slacks inside
    `[170, 175]` GeV for `top_mass_world` (`221 / 50`) and `top_mass_cms` (`217 / 50`) alongside
    `TopQuarkMassTest` and `HiggsMassTest` consistency. -/
theorem top_s1010_helicity_ratio_matches_derived :
    (∀ r : ℝ, 1 + 2 * r ≠ 0 → r ≠ 0 →
      top_w19_longitudinalHelicityFraction r / top_w19_leftHandedHelicityFraction r =
        1 / (2 * r)) ∧
    (∀ r : ℝ, 1 + 2 * r ≠ 0 →
      (1 + top_w23_helicityAsymmetry r) * (2 * r) = 1 - top_w23_helicityAsymmetry r) ∧
    ((top_mass_world.value - top_mass_world.uncertainty) - 170) +
      (175 - (top_mass_world.value + top_mass_world.uncertainty)) = 221 / 50 ∧
    ((top_mass_cms.value - top_mass_cms.uncertainty) - 170) +
      (175 - (top_mass_cms.value + top_mass_cms.uncertainty)) = 217 / 50 ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨?_, ?_,
          by norm_num [top_mass_world],
          by norm_num [top_mass_cms],
          topQuarkMassTest_consistent,
          higgsMassTest_consistent⟩
  · intro r hr hr0
    unfold top_w19_longitudinalHelicityFraction top_w19_leftHandedHelicityFraction
    field_simp [hr, hr0]
  · intro r hr
    unfold top_w23_helicityAsymmetry
    field_simp [hr]
    ring

/-- **CMS-only and ATLAS-only 7+8 TeV 1σ interior window slacks inside `[170, 175]` GeV (`21/10`, `103/50`, `223/100`, `181/100`) and top-to-VEV mass ratio (`17257 / 24622`) match top-quark measurements.**
    Pins the lower and upper 1σ interior slacks inside `[170, 175]` GeV for `top_mass_atlas`
    (`21 / 10` and `103 / 50`) and `top_mass_atlas_7_8_tev` (`223 / 100` and `181 / 100`),
    together with `top_mass_world.value / higgs_vev.value = 17257 / 24622` alongside
    `TopQuarkMassTest` and `HiggsMassTest` consistency. -/
theorem top_s1010_atlas_cms_slacks_matches_derived :
    (top_mass_atlas.value - top_mass_atlas.uncertainty) - 170 = 21 / 10 ∧
    175 - (top_mass_atlas.value + top_mass_atlas.uncertainty) = 103 / 50 ∧
    (top_mass_atlas_7_8_tev.value - top_mass_atlas_7_8_tev.uncertainty) - 170 = 223 / 100 ∧
    175 - (top_mass_atlas_7_8_tev.value + top_mass_atlas_7_8_tev.uncertainty) = 181 / 100 ∧
    top_mass_world.value / higgs_vev.value = 17257 / 24622 ∧
    TestablePrediction.isConsistent (alpha := TopQuarkMassTest) ∧
    TestablePrediction.isConsistent (alpha := HiggsMassTest) := by
  refine ⟨by norm_num [top_mass_atlas],
          by norm_num [top_mass_atlas],
          by norm_num [top_mass_atlas_7_8_tev],
          by norm_num [top_mass_atlas_7_8_tev],
          by norm_num [top_mass_world, higgs_vev],
          topQuarkMassTest_consistent,
          higgsMassTest_consistent⟩

#check @top_s992_cms_only_yukawa_and_stat_syst_quadrature_matches_derived
#check @top_s992_top_w_mass_ratio_and_phase_space_suppression_matches_derived
#check @top_w19_longitudinalHelicityFraction
#check @top_w19_leftHandedHelicityFraction
#check @top_w19_topHiggsMassSqDiff
#check @top_w19_w_boson_helicity_fractions_in_top_decay_matches_derived
#check @top_w19_veltman_quadratic_divergence_balance_and_lhc_precision_gain_matches_derived
#check @top_w23_helicityAsymmetry
#check @top_w23_oneLoopTopYukawaBetaCoeff
#check @top_w23_helicity_asymmetry_and_w_recoil_kinematics_matches_derived
#check @top_w23_yukawa_anomalous_dimension_and_top_higgs_linear_splitting_matches_derived
#check @top_s1006_helicity_product_identity_and_cms_atlas_window_slacks_matches_derived
#check @top_s1006_atlas_run1_vs_run2_shift_and_top_vev_difference_matches_derived
#check @top_s1010_helicity_ratio_matches_derived
#check @top_s1010_atlas_cms_slacks_matches_derived
assert_no_sorry top_s992_cms_only_yukawa_and_stat_syst_quadrature_matches_derived
assert_no_sorry top_s992_top_w_mass_ratio_and_phase_space_suppression_matches_derived
assert_no_sorry top_w19_w_boson_helicity_fractions_in_top_decay_matches_derived
assert_no_sorry top_w19_veltman_quadratic_divergence_balance_and_lhc_precision_gain_matches_derived
assert_no_sorry top_w23_helicity_asymmetry_and_w_recoil_kinematics_matches_derived
assert_no_sorry top_w23_yukawa_anomalous_dimension_and_top_higgs_linear_splitting_matches_derived
assert_no_sorry top_s1006_helicity_product_identity_and_cms_atlas_window_slacks_matches_derived
assert_no_sorry top_s1006_atlas_run1_vs_run2_shift_and_top_vev_difference_matches_derived
assert_no_sorry top_s1010_helicity_ratio_matches_derived
assert_no_sorry top_s1010_atlas_cms_slacks_matches_derived
assert_pure_kernel top_s992_cms_only_yukawa_and_stat_syst_quadrature_matches_derived
assert_pure_kernel top_s992_top_w_mass_ratio_and_phase_space_suppression_matches_derived
assert_pure_kernel top_w19_w_boson_helicity_fractions_in_top_decay_matches_derived
assert_pure_kernel top_w19_veltman_quadratic_divergence_balance_and_lhc_precision_gain_matches_derived
assert_pure_kernel top_w23_helicity_asymmetry_and_w_recoil_kinematics_matches_derived
assert_pure_kernel top_w23_yukawa_anomalous_dimension_and_top_higgs_linear_splitting_matches_derived
assert_pure_kernel top_s1006_helicity_product_identity_and_cms_atlas_window_slacks_matches_derived
assert_pure_kernel top_s1006_atlas_run1_vs_run2_shift_and_top_vev_difference_matches_derived
assert_pure_kernel top_s1010_helicity_ratio_matches_derived
assert_pure_kernel top_s1010_atlas_cms_slacks_matches_derived

end PhysProof

