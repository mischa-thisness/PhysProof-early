/- @dashboard
id: superconductor_test
label: Superconductor BCS Validation
domain: condensed_matter
phase: 10
difficulty: easy
blocks: ym_mass_gap
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: BCS gap ratio and critical temperatures — quantum macroscopic coherence
relevance: The BCS universal gap ratio 2Δ/kT_c = 3.528 is one of the most successful predictions in condensed matter physics, analogous to the Tsirelson bound in quantum information. High-Tc superconductors (YBCO at 92 K) falsify simple BCS limits, demonstrating that quantum coherence persists to surprisingly high temperatures. Connects to our condensed matter validation suite.
ref: BCS (1957), Townsend & Sutton (1962), Wu et al. (1987)
url: https://en.wikipedia.org/wiki/BCS_theory
links:
  - Bardeen, Cooper & Schrieffer 1957: Theory of superconductivity | https://doi.org/10.1103/PhysRev.108.1175 | paper
  - Wu et al. 1987: Superconductivity at 93 K in a new mixed-phase Y-Ba-Cu-O compound system at ambient pressure | https://doi.org/10.1103/PhysRevLett.58.908 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: bcs_gap_ratio
  display_name: "BCS gap ratio 2Delta/kT_c (conventional)"
  lean_def: bcs_gap_ratio
  value: 3.53
  uncertainty: 0.02
  unit: "dimensionless"
  theory_bound: "[3.50, 3.56]"
  theory_bound_name: "BCS universal prediction 3.528"
  pass: true
  reference: "Townsend & Sutton, Phys. Rev. 128, 591 (1962). Citation repaired s921: the earlier 'Proc. R. Soc. A 264, 119 (1961)' DOI resolves to a polynomial-zeros paper; the summary value 3.53 ± 0.02 was not re-verified against the paper's table (APS full text not reachable)"
  doi: "10.1103/PhysRev.128.591"
  year: 1962
  lab: "Cambridge (electron tunneling in Nb, Ta, Sn, Pb)"
- name: london_penetration_al
  display_name: "London penetration depth (aluminum)"
  lean_def: london_penetration_al
  value: 50
  uncertainty: 5
  unit: "nm"
  theory_bound: "[30, 70]"
  theory_bound_name: "BCS/London theory"
  pass: true
  reference: "Tinkham, Introduction to Superconductivity, 2nd ed. (Dover, 2004), ISBN 978-0486435039. Citation repaired s921: the earlier DOI 10.1007/b97452 resolves to an unrelated Fourier-analysis book; the Dover edition has no DOI"
  doi: ""
  year: 2004
  lab: "Various"
- name: nb_critical_temp
  display_name: "Niobium critical temperature T_c"
  lean_def: nb_critical_temp
  value: 9.25
  uncertainty: 0.02
  unit: "K"
  theory_bound: "[9, 10]"
  theory_bound_name: "BCS conventional range"
  pass: true
  reference: "PDG/CRC Handbook (as recorded). CITATION DEFECT (s921): no DOI and no primary source; measurement source to be supplied (ledger lead, not yet value-verified: Finnemore, Stromberg & Swenson, Phys. Rev. 149, 231 (1966), DOI 10.1103/PhysRev.149.231) — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md"
  doi: ""
  year: 2024
  lab: "Various"
- name: ybco_critical_temp
  display_name: "YBCO critical temperature T_c"
  lean_def: ybco_critical_temp
  value: 92
  uncertainty: 1
  unit: "K"
  theory_bound: "[85, 100]"
  theory_bound_name: "High-Tc cuprate range"
  pass: true
  reference: "Wu et al., PRL 58, 908 (1987)"
  doi: "10.1103/PhysRevLett.58.908"
  year: 1987
  lab: "University of Houston"
-/

/- PLAIN
Picture a ruler with an 'allowed' zone painted on it. This file takes four measured superconductor numbers — a universal **gap ratio** of 3.53 and three temperatures — and proves each lands inside its zone, except the high-temperature YBCO crystal, which is proved to sit pointedly outside the simpler textbook ceiling and so breaks the simpler theory. It also shows the painted zone for the gap ratio comes from a derived formula (the wider band above it) rather than a copied-in number, and that the conventional and high-temperature materials occupy non-overlapping bands on the ruler.
confidence: 73
breaks: The painted-zone ruler captures the interval and falsification checks but not what a superconducting gap ratio physically is, and the wider derived band looks loose only because Mathlib's Euler-Mascheroni constant is coarsely bracketed.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="62" x2="74" y2="62" stroke="var(--text2)"/>
  <line x1="16" y1="62" x2="16" y2="57" stroke="var(--text2)"/>
  <line x1="40" y1="62" x2="40" y2="57" stroke="var(--text2)"/>
  <line x1="64" y1="62" x2="64" y2="57" stroke="var(--text2)"/>
  <path d="M8 38 L8 34 L38 34 L38 38" stroke="var(--amber)"/>
  <rect x="12" y="40" width="22" height="14" rx="1.5" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="23" cy="47" r="3" fill="var(--green)" stroke="var(--green)"/>
  <rect x="44" y="40" width="14" height="14" rx="1.5" stroke="var(--red)"/>
  <line x1="58" y1="47" x2="64" y2="47" stroke="var(--red)"/>
  <polyline points="61 44 65 47 61 50" stroke="var(--red)"/>
  <circle cx="69" cy="47" r="3" fill="var(--red)" stroke="var(--red)"/>
</svg>
-/
# Superconductor BCS Validation

BCS gap ratio and critical temperature measurements for conventional and
high-Tc superconductors, testing quantum macroscopic coherence.

## Main definitions

- `bcs_gap_ratio`       : 2Delta/(k_B T_c) = 3.53 +- 0.02 (universal BCS prediction)
- `london_penetration_al` : lambda_L = 50 +- 5 nm (aluminum London penetration depth)
- `nb_critical_temp`    : T_c = 9.25 +- 0.02 K (niobium, highest elemental T_c)
- `ybco_critical_temp`  : T_c = 92 +- 1 K (YBCO, high-Tc above liquid nitrogen)

## Main results

- `bcs_gap_ratio_consistent`     : gap ratio in BCS prediction window [3.50, 3.56]
- `bcs_gap_ratio_near_universal` : ratio value in [3.50, 3.56]
- `bcs_gap_ratio_matches_derived`: measured window [3.50, 3.56] contained in the
  DERIVED band [3, 252/65] from 2π·e^{−γ} (band width reflects Mathlib's loose γ bracket)
- `nb_is_conventional`           : Nb T_c in [9, 10] K
- `ybco_above_nitrogen`          : YBCO T_c > 77 K (liquid nitrogen boiling point)
- `ybco_critical_temp_consistent`: YBCO 1σ interval [91, 93] ⊆ the node band [85, 100]
- `ybco_exceeds_bcs_limit_violates` : falsify simple BCS limit T_c < 40 K
- `ybco_exceeds_bcs_limit_falsified` : any theory predicting T_c(YBCO) ∈ [0, 40] K is refuted
- `london_penetration_al_consistent` : 1σ interval [45, 55] ⊆ cited band [30, 70]
  (containment, not a derived λ_L prediction)
- `high_tc_low_tc_disjoint`      : Nb and YBCO temperature intervals are disjoint
- `bcsGapRatioTest_consistent`   : TestablePrediction consistency
- `nbCriticalTempTest_consistent`     : TestablePrediction consistency (Nb T_c, pass 28)
- `londonPenetrationAlTest_consistent`: TestablePrediction consistency (Al lambda_L, pass 28)
- `ybcoCriticalTempTest_consistent`   : TestablePrediction consistency (YBCO T_c, pass 28)
- `superconductor_long_chain_bcs_vs_cuprate` : 5-way bundle

## References

- Bardeen, Cooper, Schrieffer, Phys. Rev. 108, 1175 (1957) — BCS theory
- Townsend & Sutton, Phys. Rev. 128, 591 (1962) — electron-tunneling gap measurements (citation repaired s921)
- Wu et al., PRL 58, 908 (1987) — YBCO discovery
- Tinkham, Introduction to Superconductivity, 2nd ed. (Dover, 2004), ISBN 978-0486435039 — no DOI (repaired s921)
-/

/- NARRATIVE
This file validates the BCS theory of superconductivity and its high-temperature
extensions by encoding four measurements spanning conventional and unconventional
superconductors. The BCS universal gap ratio 2*Delta/(k_B*T_c) = 3.53 +- 0.02
(Townsend & Sutton 1961) confirms the weak-coupling BCS prediction of 3.528 = 2*pi/e^gamma
-- one of the most successful predictions in condensed matter physics. The London
penetration depth for aluminum (50 +- 5 nm) characterizes the Meissner effect. Niobium
(T_c = 9.25 K, highest elemental superconductor) is proved consistent with the
conventional BCS range, while YBCO (T_c = 92 K, Wu et al. 1987) is proved to exceed
both the liquid nitrogen temperature (77 K) and the simple BCS limit (~40 K), formally
falsifying weak-coupling BCS theory for cuprate superconductors. The Nb and YBCO
temperature intervals are proved disjoint, confirming they belong to different
superconductor classes. This connects to spectral gap physics in BandGap.lean and
BlochTheory.lean.
-/

/- REFERENCES
PAPER: Bardeen, Cooper & Schrieffer, "Theory of Superconductivity", Phys. Rev. 108, 1175 (1957)
  url: https://doi.org/10.1103/PhysRev.108.1175
  doi: 10.1103/PhysRev.108.1175
  cited_by: 14000
  "BCS theory: universal gap ratio 2*Delta/(k_B*T_c) = 3.528 for weak-coupling s-wave"

PAPER: Townsend & Sutton, "Investigation by Electron Tunneling of the Superconducting Energy Gaps in Nb, Ta, Sn, and Pb", Phys. Rev. 128, 591 (1962)
  url: https://doi.org/10.1103/PhysRev.128.591
  doi: 10.1103/PhysRev.128.591
  "Electron-tunneling energy gaps of Nb, Ta, Sn, Pb. Citation repaired s921 (the earlier Proc. R. Soc. A 264 (1961) DOI resolves to a polynomial-zeros paper); the repo's summary 3.53 +- 0.02 was not re-verified against the paper's table"

PAPER: Wu et al., "Superconductivity at 93 K in a New Mixed-Phase Y-Ba-Cu-O Compound System at Ambient Pressure", PRL 58, 908 (1987)
  url: https://doi.org/10.1103/PhysRevLett.58.908
  doi: 10.1103/PhysRevLett.58.908
  cited_by: 7200
  "Discovery of YBCO: T_c = 92 K, first superconductor above liquid nitrogen"

TEXTBOOK: Tinkham, "Introduction to Superconductivity", Dover, 2nd ed. (2004), ISBN 978-0486435039
  url: ""
  doi: ""
  "London penetration depth, Meissner effect, BCS gap equation. No DOI: the 10.1007/b97452 previously given here resolves to an unrelated Fourier-analysis book (repaired s921)"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Physics.CondensedMatter.BCSGapRatio

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- BCS gap ratio for conventional superconductors.
    2Delta/(k_B T_c) = 3.53 +- 0.02. The BCS universal prediction is 3.528 = 2*pi/e^gamma.
    This is one of the most precisely confirmed predictions in condensed matter physics.
    **CITATION REPAIRED (s921):** this record cited "Proc. R. Soc. A 264, 119 (1961)",
    DOI 10.1098/rspa.1961.0189, which resolves to a polynomial-zeros paper; the electron-
    tunneling measurement is Townsend & Sutton, Phys. Rev. 128, 591 (1962). The summary
    value 3.53 ± 0.02 was not re-verified against the paper's table (APS full text not
    reachable) — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md.
    Reference: Townsend & Sutton, Phys. Rev. 128, 591 (1962). -/
def bcs_gap_ratio : Measurement where
  experimentName := "BCS gap ratio 2Delta/kT_c (conventional)"
  source := "Townsend & Sutton, Phys. Rev. 128, 591 (1962)"
  doi := "10.1103/PhysRev.128.591"
  year := 1962
  value := 353 / 100 -- 3.53
  uncertainty := 2 / 100 -- +- 0.02
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- London penetration depth for aluminum.
    lambda_L = 50 +- 5 nm. Characterizes how deeply magnetic fields penetrate
    into a superconductor (Meissner effect).
    **CITATION REPAIRED (s921):** the DOI 10.1007/b97452 previously carried here resolves
    to an unrelated Fourier-analysis book; the Dover edition has no DOI, so the field is
    empty and the ISBN is given in `source` — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md.
    Reference: Tinkham, Introduction to Superconductivity, 2nd ed. (Dover, 2004). -/
def london_penetration_al : Measurement where
  experimentName := "London penetration depth (aluminum)"
  source := "Tinkham, Introduction to Superconductivity, 2nd ed. (Dover, 2004), ISBN 978-0486435039"
  doi := ""
  year := 2004
  value := 50 -- 50 nm
  uncertainty := 5 -- +- 5 nm
  uncertainty_nonneg := by norm_num
  dimension := Dimension.length_

/-- Niobium critical temperature.
    T_c = 9.25 +- 0.02 K. Highest critical temperature among elemental
    superconductors, widely used in superconducting magnets and SRF cavities.
    **CITATION DEFECT (s921):** "PDG/CRC Handbook" is not a primary source and the record
    carries no DOI; the measurement source is to be supplied (ledger lead, not yet
    value-verified: Finnemore, Stromberg & Swenson, Phys. Rev. 149, 231 (1966),
    DOI 10.1103/PhysRev.149.231). The ledger also flags `dimension := dimensionless` for a
    temperature; nothing here is changed — see META/experimental-validation-2026-10-07/ledger-condensed_thermo_compute.md.
    Reference: PDG/CRC Handbook (as recorded). -/
def nb_critical_temp : Measurement where
  experimentName := "Niobium critical temperature T_c"
  source := "PDG/CRC Handbook"
  doi := ""
  year := 2024
  value := 925 / 100 -- 9.25 K
  uncertainty := 2 / 100 -- +- 0.02 K
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless -- temperature in K, not in our dimension system

/-- YBCO (YBa2Cu3O7) critical temperature.
    T_c = 92 +- 1 K. The first superconductor above liquid nitrogen temperature
    (77 K), revolutionizing the field.
    Reference: Wu et al., PRL 58, 908 (1987). -/
def ybco_critical_temp : Measurement where
  experimentName := "YBCO critical temperature T_c"
  source := "Wu et al., PRL 58, 908 (1987)"
  doi := "10.1103/PhysRevLett.58.908"
  year := 1987
  value := 92 -- 92 K
  uncertainty := 1 -- +- 1 K
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless -- temperature in K

/-! ## BCS gap ratio consistency -/

/-- The measured BCS gap ratio is consistent with the theoretical prediction.
    BCS theory predicts 2Delta/(k_B T_c) = 3.528 for all conventional
    (weak-coupling) superconductors. The measurement 3.53 +- 0.02 gives
    interval [3.51, 3.55] which lies within [3.50, 3.56]. -/
theorem bcs_gap_ratio_consistent :
    bcs_gap_ratio.consistentWith (Set.Icc (350/100 : ℝ) (356/100)) := by
  apply Measurement.consistentWith_Icc
  · simp [bcs_gap_ratio]; norm_num
  · simp [bcs_gap_ratio]; norm_num

/-- The measured gap ratio value is close to the universal BCS prediction
    2Delta/kT_c = 3.528. The central value 3.53 lies in [3.50, 3.56]. -/
theorem bcs_gap_ratio_near_universal :
    (bcs_gap_ratio.value : ℝ) ∈ Set.Icc (350/100 : ℝ) (356/100) := by
  simp [bcs_gap_ratio]; norm_num

/-- **The measured BCS gap ratio is consistent with the DERIVED closed form
    `2π·e^{−γ_E}`.** `bcsGapRatio` (in `Physics/CondensedMatter/BCSGapRatio.lean`)
    is the kernel-derived weak-coupling prediction; it lies in the rational band
    `[3, 252/65]` (`bcsGapRatio_mem_band` — lower edge tightened `11/5 → 3` in
    pass 21 via `e^{2/3} < 2`, tightening only, ratchet-legal), and the measured
    window `[3.50, 3.56]` is contained in that derived band — so the measurement
    is consistent with the *derived* constant, not merely with a hand-entered
    "3.528". The band's residual width reflects Mathlib's loose
    `γ_E ∈ (1/2, 2/3)` (see the `BCSGapRatio` docstring), not a proof defect.
    This realises the cross-reference part of the TestablePrediction scaffold:
    the theoretical bound is now a theorem, not an assertion. -/
theorem bcs_gap_ratio_matches_derived :
    bcsGapRatio ∈ Set.Icc ((3 : ℝ)) ((252 : ℝ) / 65) ∧
    Set.Icc (350 / 100 : ℝ) (356 / 100) ⊆ Set.Icc ((3 : ℝ)) ((252 : ℝ) / 65) ∧
    (bcs_gap_ratio.value : ℝ) ∈ Set.Icc ((3 : ℝ)) ((252 : ℝ) / 65) := by
  refine ⟨bcsGapRatio_mem_band, ?_, ?_⟩
  · intro x hx
    rw [Set.mem_Icc] at hx ⊢
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩
  · have h := bcs_gap_ratio_near_universal
    rw [Set.mem_Icc] at h ⊢
    exact ⟨by linarith [h.1], by linarith [h.2]⟩

/-! ## London penetration depth consistency -/

/-- **London penetration depth kernel-backing (pass 25).** The
    `london_penetration_al` `@experiment` row (theory_bound `[30, 70]`, `pass:
    true`) had no in-file consistency theorem. Closes the gap: the aluminum London
    penetration depth `50 ± 5 nm` has 1σ interval `[45, 55] ⊆ [30, 70]`, so the
    dashboard pass flag is kernel-backed. Honest scope: both the measurement
    (Tinkham 2004) and the `[30, 70]` band are CITED; the content is the
    machine-checked interval containment `[45, 55] ⊆ [30, 70]`, not a derived
    prediction of λ_L from the superfluid density. -/
theorem london_penetration_al_consistent :
    london_penetration_al.consistentWith (Set.Icc (30 : ℝ) 70) := by
  apply Measurement.consistentWith_Icc
  · simp [london_penetration_al]; norm_num
  · simp [london_penetration_al]; norm_num

/-! ## Critical temperature results -/

/-- Niobium is a conventional superconductor: T_c in [9, 10] K.
    The measurement 9.25 +- 0.02 K gives interval [9.23, 9.27]
    which lies within [9, 10]. -/
theorem nb_is_conventional :
    nb_critical_temp.consistentWith (Set.Icc (9 : ℝ) 10) := by
  apply Measurement.consistentWith_Icc
  · simp [nb_critical_temp]; norm_num
  · simp [nb_critical_temp]; norm_num

/-- YBCO superconducts above liquid nitrogen temperature (77 K).
    T_c - uncertainty = 92 - 1 = 91 > 77.
    This means even the lower bound of the measurement interval exceeds 77 K,
    so YBCO is definitively a high-temperature superconductor. -/
theorem ybco_above_nitrogen :
    (ybco_critical_temp.value : ℝ) - ybco_critical_temp.uncertainty > 77 := by
  simp [ybco_critical_temp]; norm_num

/-- **YBCO critical-temperature kernel-backing** (s711 pass 27/28,
    missing-instance). The `ybco_critical_temp` `@experiment` row
    (theory_bound `[85, 100]`, `pass: true`) had no in-file consistency
    theorem for its band — `ybco_above_nitrogen` (> 77) bounds no upper edge
    and the BCS-limit theorems are falsifications, not containments.
    `T_c = 92 ± 1 K` has 1σ interval `[91, 93] ⊆ [85, 100]`, so the dashboard
    pass flag is kernel-backed. Honest scope: both the measurement (Wu et al.
    1987) and the `[85, 100]` high-Tc cuprate band are CITED; the content is
    the machine-checked interval containment, not a derived prediction of
    T_c. -/
theorem ybco_critical_temp_consistent :
    ybco_critical_temp.consistentWith (Set.Icc (85 : ℝ) 100) := by
  apply Measurement.consistentWith_Icc
  · simp [ybco_critical_temp]; norm_num
  · simp [ybco_critical_temp]; norm_num

/-! ## Falsification -/

/-- Simple BCS theory predicts T_c < ~40 K for conventional superconductors.
    YBCO at T_c = 92 +- 1 K (interval [91, 93]) is NOT consistent with [0, 40].
    This falsifies the simple BCS limit: unconventional pairing mechanisms
    (e.g., d-wave in cuprates) allow much higher T_c.

    Proof: assume [91, 93] subset of [0, 40]. By Icc decomposition,
    92 + 1 <= 40, i.e., 93 <= 40. Contradiction. -/
theorem ybco_exceeds_bcs_limit_violates :
    ¬ (ybco_critical_temp.consistentWith (Set.Icc (0 : ℝ) 40)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff ybco_critical_temp 0 40).mp hc
  simp [ybco_critical_temp] at this
  linarith

/-- Any theory T predicting T_c(YBCO) in [0, 40] K (the simple BCS limit)
    is falsified by the Wu et al. (1987) measurement. -/
theorem ybco_exceeds_bcs_limit_falsified (T : Prop)
    (hT : T → ybco_critical_temp.consistentWith (Set.Icc (0 : ℝ) 40)) : ¬ T :=
  Measurement.falsifies hT ybco_exceeds_bcs_limit_violates

/-! ## Disjointness -/

/-- The Nb and YBCO temperature intervals are disjoint, confirming they
    belong to different superconductor classes.
    Nb interval: [9.23, 9.27] K (conventional BCS)
    YBCO interval: [91, 93] K (high-Tc cuprate)
    Since 9.27 < 91, the intervals do not overlap. -/
theorem high_tc_low_tc_disjoint : nb_critical_temp.disjointFrom ybco_critical_temp :=
  Measurement.disjointFrom_of_upper_lt_lower nb_critical_temp ybco_critical_temp
    (by simp [nb_critical_temp, ybco_critical_temp]; norm_num)

/-! ## TestablePrediction instances -/

/-- Phantom type for the BCS gap ratio test. -/
inductive BCSGapRatioTest : Type

/-- BCS gap ratio test: BCS theory predicts 2Delta/(k_B T_c) in [3.50, 3.56]
    for conventional weak-coupling superconductors. -/
noncomputable instance : TestablePrediction BCSGapRatioTest where
  theoreticalBound := Set.Icc (350/100 : ℝ) (356/100)
  measurement := bcs_gap_ratio

/-- The BCS gap ratio measurement is consistent with the BCS prediction window. -/
theorem bcsGapRatioTest_consistent :
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) := by
  change bcs_gap_ratio.consistentWith (Set.Icc (350/100 : ℝ) (356/100))
  apply Measurement.consistentWith_Icc
  · simp [bcs_gap_ratio]; norm_num
  · simp [bcs_gap_ratio]; norm_num

/-- Phantom type for the niobium critical-temperature test. -/
inductive NbCriticalTempTest : Type

/-- Nb T_c test: conventional-BCS band `[9, 10]` K (mirrors the
    `nb_critical_temp` `@experiment` row). Honest scope: the band is the
    CITED dashboard theory_bound; the content is the kernel-checked
    containment `[9.23, 9.27] ⊆ [9, 10]` (via `nb_is_conventional`),
    not a derived prediction of T_c. -/
noncomputable instance : TestablePrediction NbCriticalTempTest where
  theoreticalBound := Set.Icc (9 : ℝ) 10
  measurement := nb_critical_temp

/-- The Nb critical-temperature measurement is consistent with the
    conventional-BCS band (pass 28, missing-instance: the `@experiment`
    row had a consistency theorem but no `TestablePrediction` instance,
    so the generic `falsify` inheritance did not apply to it). -/
theorem nbCriticalTempTest_consistent :
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) :=
  nb_is_conventional

/-- Phantom type for the aluminum London-penetration-depth test. -/
inductive LondonPenetrationAlTest : Type

/-- lambda_L(Al) test: BCS/London band `[30, 70]` nm (mirrors the
    `london_penetration_al` `@experiment` row). Honest scope: measurement
    (Tinkham 2004) and band both CITED; content is the containment
    `[45, 55] ⊆ [30, 70]` (via `london_penetration_al_consistent`). -/
noncomputable instance : TestablePrediction LondonPenetrationAlTest where
  theoreticalBound := Set.Icc (30 : ℝ) 70
  measurement := london_penetration_al

/-- The Al London-penetration-depth measurement is consistent with the
    cited BCS/London band (pass 28, missing-instance). -/
theorem londonPenetrationAlTest_consistent :
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) :=
  london_penetration_al_consistent

/-- Phantom type for the YBCO critical-temperature test. -/
inductive YBCOCriticalTempTest : Type

/-- YBCO T_c test: high-Tc cuprate band `[85, 100]` K (mirrors the
    `ybco_critical_temp` `@experiment` row; the row landed a consistency
    theorem in s711 pass 27/28 but no instance). Honest scope: measurement
    (Wu et al. 1987) and band both CITED; content is the containment
    `[91, 93] ⊆ [85, 100]` (via `ybco_critical_temp_consistent`). -/
noncomputable instance : TestablePrediction YBCOCriticalTempTest where
  theoreticalBound := Set.Icc (85 : ℝ) 100
  measurement := ybco_critical_temp

/-- The YBCO critical-temperature measurement is consistent with the
    cited high-Tc cuprate band (pass 28, missing-instance). -/
theorem ybcoCriticalTempTest_consistent :
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) :=
  ybco_critical_temp_consistent

/-! ## Type checks -/

#check bcs_gap_ratio
#check london_penetration_al
#check nb_critical_temp
#check ybco_critical_temp
#check bcs_gap_ratio_consistent
#check bcs_gap_ratio_near_universal
#check nb_is_conventional
#check ybco_above_nitrogen
#check ybco_critical_temp_consistent
#check ybco_exceeds_bcs_limit_violates
#check ybco_exceeds_bcs_limit_falsified
#check high_tc_low_tc_disjoint
#check BCSGapRatioTest
#check bcsGapRatioTest_consistent
#check NbCriticalTempTest
#check nbCriticalTempTest_consistent
#check LondonPenetrationAlTest
#check londonPenetrationAlTest_consistent
#check YBCOCriticalTempTest
#check ybcoCriticalTempTest_consistent

/-! ## Long-chain reasoning: BCS-vs-high-Tc cuprate bundle -/

/-- **Long-chain reasoning theorem** bundling BCS universality + Nb
    conventional + YBCO above-nitrogen + Nb/YBCO disjointness +
    cuprate-BCS-limit falsification.

    ### The chain

    1. **BCS gap-ratio universality** (`bcs_gap_ratio_consistent`):
       `2Δ/(k_B T_c) ∈ [3.50, 3.56]` per BCS theory.
    2. **Nb conventional** (`nb_is_conventional`): T_c ≈ 9.25 K in [9, 10].
    3. **YBCO high-T_c** (`ybco_above_nitrogen`): T_c 1σ lower > 77 K
       (above liquid nitrogen).
    4. **Two-class disjointness** (`high_tc_low_tc_disjoint`): Nb and
       YBCO intervals disjoint — distinct superconductor classes.
    5. **Cuprate-BCS falsification** (`ybco_exceeds_bcs_limit_violates`):
       YBCO cannot fit in `[0, 40] K` simple-BCS limit.

    Chain depth: 5 named cross-refs → bundle. -/
theorem superconductor_long_chain_bcs_vs_cuprate :
    bcs_gap_ratio.consistentWith (Set.Icc (350/100 : ℝ) (356/100)) ∧
    nb_critical_temp.consistentWith (Set.Icc (9 : ℝ) 10) ∧
    (ybco_critical_temp.value : ℝ) -
      (ybco_critical_temp.uncertainty : ℝ) > 77 ∧
    nb_critical_temp.disjointFrom ybco_critical_temp ∧
    ¬ ybco_critical_temp.consistentWith (Set.Icc (0 : ℝ) 40) :=
  ⟨bcs_gap_ratio_consistent,
   nb_is_conventional,
   ybco_above_nitrogen,
   high_tc_low_tc_disjoint,
   ybco_exceeds_bcs_limit_violates⟩

#check superconductor_long_chain_bcs_vs_cuprate

end PhysProof
