/- @dashboard
id: superconductor_test
label: Superconductor BCS Validation
domain: condensed_matter
phase: 10
difficulty: easy
blocks: ym_mass_gap
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: BCS gap ratio and critical temperatures — quantum macroscopic coherence
relevance: The weak-coupling BCS formula gives a gap-to-temperature ratio approximately 3.528. The specified formula is proved to lie in the stored measurement interval; its physical derivation and the record's source-table verification remain separate. YBCO at 92 K excludes the recorded [0, 40] K cap, without establishing a universal BCS temperature bound. Connects to our condensed matter validation suite.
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
Picture a ruler with a measurement and its uncertainty marked on it. The exact gap-ratio formula is proved to land between 3.52 and 3.54, inside the recorded measurement interval from 3.51 to 3.55. Shifting the formula by 0.10 moves it outside and the check rejects it. Other theorems compare the stored London penetration depth and critical temperatures with cited bands.
confidence: 84
breaks: The ruler checks numerical relations. It does not derive the superconducting gap equation, authenticate the experimental record, or assign a statistical confidence level.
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
- `bcs_gap_ratio_matches_derived`: original coarse-band comparison, retained
- `bcs_gap_ratio_prediction_mem_measurement`: actual formula lies in [3.51, 3.55]
- `bcs_gap_ratio_prediction_error`: absolute error from the stored center is at most 0.01
- `bcs_gap_ratio_shifted_prediction_rejected`: a +0.10 formula mutation is excluded
- `nb_is_conventional`           : Nb T_c in [9, 10] K
- `ybco_above_nitrogen`          : YBCO T_c > 77 K (liquid nitrogen boiling point)
- `ybco_critical_temp_consistent`: YBCO 1σ interval [91, 93] ⊆ the node band [85, 100]
- `ybco_exceeds_bcs_limit_violates` : recorded interval excludes the [0, 40] K cap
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
This file compares four stored superconductor measurements with numerical bands.
The specified weak-coupling BCS formula 2*pi*exp(-gamma_E) is analytically enclosed
in [3.52, 3.54], so its actual value lies within the stored gap-ratio interval
[3.51, 3.55]. The summary measurement 3.53 +- 0.02 still needs verification against
the Townsend & Sutton (1962) table. The microscopic gap equation is not derived.
The London depth and critical-temperature bands remain cited inputs. YBCO's
recorded [91, 93] K interval excludes the illustrative [0, 40] K band; this is a
refutation of that numerical cap, not of every BCS or electron-phonon model.
The Nb and YBCO temperature intervals are proved disjoint, which by itself does
not determine the pairing mechanism or classify a superconductor.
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
    2Delta/(k_B T_c) = 3.53 +- 0.02. The BCS universal prediction is 3.528 approximately equals 2*pi/e^gamma.
    The direct numerical comparison is proved below; the source-table caveat remains.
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

/-- The closed-form value and measured value share the original coarse band.
    This compatibility theorem preserves its original statement. Common membership
    in a broad interval alone does not establish agreement at measurement precision;
    `bcs_gap_ratio_prediction_mem_measurement` below proves the direct comparison. -/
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

/-- The specified BCS closed-form prediction itself lies in the recorded
    measurement interval [3.51, 3.55], using its analytic enclosure [3.52, 3.54].
    This is a numerical comparison with the stored measurement; it does not
    verify the source table or derive the microscopic BCS gap equation. -/
theorem bcs_gap_ratio_prediction_mem_measurement :
    bcsGapRatio ∈ bcs_gap_ratio.interval := by
  have h := bcsGapRatio_mem_precise_band
  norm_num [Measurement.interval, bcs_gap_ratio, Set.mem_Icc] at *
  constructor <;> linarith [h.1, h.2]

/-- The formula differs from the recorded central value by at most 0.01,
    less than the stored uncertainty 0.02. No statistical significance or
    confidence level is inferred from this deterministic interval statement. -/
theorem bcs_gap_ratio_prediction_error :
    |bcsGapRatio - (bcs_gap_ratio.value : ℝ)| ≤ (1 / 100 : ℝ) := by
  have h := bcsGapRatio_mem_precise_band
  rw [abs_le]
  norm_num [bcs_gap_ratio] at *
  constructor <;> linarith [h.1, h.2]

/-- Negative control: adding 0.10 to the actual formula is rejected by the
    recorded measurement interval. The comparison depends on the formula value. -/
theorem bcs_gap_ratio_shifted_prediction_rejected :
    bcsGapRatio + (1 / 10 : ℝ) ∉ bcs_gap_ratio.interval := by
  intro h
  have hlo := bcsGapRatio_mem_precise_band.1
  norm_num [Measurement.interval, bcs_gap_ratio, Set.mem_Icc] at h
  linarith [h.2]

assert_pure_kernel bcs_gap_ratio_prediction_mem_measurement
assert_pure_kernel bcs_gap_ratio_prediction_error
assert_pure_kernel bcs_gap_ratio_shifted_prediction_rejected

#check bcs_gap_ratio_prediction_mem_measurement
#check bcs_gap_ratio_prediction_error
#check bcs_gap_ratio_shifted_prediction_rejected

example : |bcsGapRatio - (353 / 100 : ℝ)| ≤ (1 / 100 : ℝ) := by
  simpa [bcs_gap_ratio] using bcs_gap_ratio_prediction_error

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

/-- The recorded YBCO interval [91, 93] K excludes the illustrative [0, 40] K
    cap. No universal 40 K upper bound is derived for BCS theory here, so this
    arithmetic theorem alone does not identify or refute a pairing mechanism.

    Proof: assume [91, 93] subset of [0, 40]. By Icc decomposition,
    92 + 1 <= 40, i.e., 93 <= 40. Contradiction. -/
theorem ybco_exceeds_bcs_limit_violates :
    ¬ (ybco_critical_temp.consistentWith (Set.Icc (0 : ℝ) 40)) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff ybco_critical_temp 0 40).mp hc
  simp [ybco_critical_temp] at this
  linarith

/-- Any theory T predicting T_c(YBCO) in the specified [0, 40] K band
    is falsified by the Wu et al. (1987) measurement. -/
theorem ybco_exceeds_bcs_limit_falsified (T : Prop)
    (hT : T → ybco_critical_temp.consistentWith (Set.Icc (0 : ℝ) 40)) : ¬ T :=
  Measurement.falsifies hT ybco_exceeds_bcs_limit_violates

/-! ## Disjointness -/

/-- The Nb and YBCO temperature intervals are disjoint. This numerical separation
    alone does not determine their pairing mechanisms.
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
    exclusion of the illustrative [0, 40] K cap.

    ### The chain

    1. **BCS gap-ratio universality** (`bcs_gap_ratio_consistent`):
       `2Δ/(k_B T_c) ∈ [3.50, 3.56]` per BCS theory.
    2. **Nb conventional** (`nb_is_conventional`): T_c ≈ 9.25 K in [9, 10].
    3. **YBCO high-T_c** (`ybco_above_nitrogen`): T_c 1σ lower > 77 K
       (above liquid nitrogen).
    4. **Two-class disjointness** (`high_tc_low_tc_disjoint`): Nb and
       YBCO temperature intervals do not overlap.
    5. **Specified temperature-cap exclusion** (`ybco_exceeds_bcs_limit_violates`):
       YBCO cannot fit in the specified `[0, 40] K` band.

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

/-! ## Session 982: Precise BCS Euler–Mascheroni gap-ratio enclosure and Nb/YBCO gap-scale bridges -/

/-- **Zero-temperature weak-coupling BCS double-gap temperature scale**
    `2Δ(0) / k_B = bcsGapRatio · T_c = 2π e^{-γ} · T_c` (in kelvin). -/
noncomputable def sc_val_bcsDoubleGap_K (Tc : ℝ) : ℝ :=
  bcsGapRatio * Tc

/-- **Precise BCS Euler–Mascheroni gap-ratio enclosure & shifted-formula rejection derived bridge
    (`sc_val_bcs_precise_enclosure_matches_derived`):**
    1. The closed-form weak-coupling BCS ratio `bcsGapRatio = 2π e^{-γ}` lies in the
       analytic Taylor/Euler–Mascheroni bracket `[3.52, 3.54]`;
    2. `bcsGapRatio` lies inside `bcs_gap_ratio.interval` (`[3.51, 3.55]`);
    3. Its deviation from `bcs_gap_ratio.value` (`3.53`) is at most `0.01`;
    4. Shifting the formula by `+0.10` exits `bcs_gap_ratio.interval`;
    5. `BCSGapRatioTest` satisfies `TestablePrediction.isConsistent`. -/
theorem sc_val_bcs_precise_enclosure_matches_derived :
    bcsGapRatio ∈ Set.Icc (352 / 100 : ℝ) (354 / 100) ∧
    bcsGapRatio ∈ bcs_gap_ratio.interval ∧
    |bcsGapRatio - (bcs_gap_ratio.value : ℝ)| ≤ (1 / 100 : ℝ) ∧
    bcsGapRatio + (1 / 10 : ℝ) ∉ bcs_gap_ratio.interval ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) :=
  ⟨bcsGapRatio_mem_precise_band,
   bcs_gap_ratio_prediction_mem_measurement,
   bcs_gap_ratio_prediction_error,
   bcs_gap_ratio_shifted_prediction_rejected,
   bcsGapRatioTest_consistent⟩

/-- **Niobium BCS double-gap temperature scale & Nb/YBCO regime separation derived bridge
    (`sc_val_nb_ybco_gap_scale_matches_derived`):**
    1. Across the entire measured 1σ niobium critical-temperature interval
       `Tc ∈ nb_critical_temp.interval` (`9.25 ± 0.02 K`, `[9.23, 9.27] K`), the weak-coupling
       BCS double-gap temperature `sc_val_bcsDoubleGap_K Tc = bcsGapRatio · Tc` is bracketed
       inside `[32, 34] K` (`[3.52 × 9.23, 3.54 × 9.27] = [32.4896, 32.8158] K`);
    2. `nb_critical_temp` and `ybco_critical_temp` are 1σ-disjoint (`Measurement.disjointFrom`);
    3. `ybco_critical_temp` refutes the `[0, 40] K` cap;
    4. `NbCriticalTempTest`, `YBCOCriticalTempTest`, and `LondonPenetrationAlTest` satisfy
       `TestablePrediction.isConsistent`. -/
theorem sc_val_nb_ybco_gap_scale_matches_derived :
    (∀ Tc ∈ nb_critical_temp.interval,
      sc_val_bcsDoubleGap_K Tc ∈ Set.Icc (32 : ℝ) 34) ∧
    nb_critical_temp.disjointFrom ybco_critical_temp ∧
    ¬ ybco_critical_temp.consistentWith (Set.Icc (0 : ℝ) 40) ∧
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) ∧
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) ∧
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  refine ⟨?_, high_tc_low_tc_disjoint, ybco_exceeds_bcs_limit_violates,
    nbCriticalTempTest_consistent, ybcoCriticalTempTest_consistent,
    londonPenetrationAlTest_consistent⟩
  intro Tc hTc
  simp only [Measurement.interval, nb_critical_temp, sc_val_bcsDoubleGap_K,
    Set.mem_Icc] at hTc ⊢
  push_cast at hTc
  constructor <;> nlinarith [hbcs.1, hbcs.2, hTc.1, hTc.2]

example : bcsGapRatio ∈ bcs_gap_ratio.interval :=
  sc_val_bcs_precise_enclosure_matches_derived.2.1

example : sc_val_bcsDoubleGap_K (nb_critical_temp.value : ℝ) ∈ Set.Icc (32 : ℝ) 34 := by
  apply sc_val_nb_ybco_gap_scale_matches_derived.1
  exact Measurement.value_mem_interval nb_critical_temp

#check sc_val_bcsDoubleGap_K
#check sc_val_bcs_precise_enclosure_matches_derived
#check sc_val_nb_ybco_gap_scale_matches_derived

/-! ## Session 985: BCS single-quasiparticle gap ratio and London superfluid stiffness / YBCO scale derived bridges -/

/-- **Single-quasiparticle weak-coupling BCS gap-to-`T_c` ratio**
    `Δ(0) / (k_B T_c) = bcsGapRatio / 2 = π e^{-γ_E} ≈ 1.76388`. -/
noncomputable def sc_w7_bcsSingleGapRatio : ℝ :=
  bcsGapRatio / 2

/-- **Single-quasiparticle weak-coupling BCS gap temperature**
    `Δ(0) / k_B = (bcsGapRatio / 2) · T_c` (in kelvin). -/
noncomputable def sc_w7_bcsSingleGap_K (Tc : ℝ) : ℝ :=
  sc_w7_bcsSingleGapRatio * Tc

/-- **London superfluid inverse-square penetration depth stiffness**
    `λ_L⁻² = 1 / λ_L²` (in `nm⁻²`), proportional to the superfluid density `n_s / m*`. -/
noncomputable def sc_w7_londonInverseSq_nm2 (lambda_nm : ℝ) : ℝ :=
  1 / lambda_nm ^ 2

/-- **BCS single-quasiparticle gap (`Δ(0)/k_B = π e^{-γ_E} T_c`) & Euler–Mascheroni identity derived bridge
    (`sc_w7_bcs_single_gap_and_euler_identity_matches_derived`):**
    1. The single-quasiparticle BCS ratio satisfies the exact Euler–Mascheroni identity
       `sc_w7_bcsSingleGapRatio * Real.exp Real.eulerMascheroniConstant = Real.pi` and
       `∀ Tc : ℝ, 2 * sc_w7_bcsSingleGap_K Tc = sc_val_bcsDoubleGap_K Tc`;
    2. `sc_w7_bcsSingleGapRatio` lies in the analytic bracket `[1.76, 1.77]`;
    3. Across the 1σ niobium critical-temperature interval `Tc ∈ nb_critical_temp.interval`
       (`[9.23, 9.27] K`), `sc_w7_bcsSingleGap_K Tc` lies in `[16.2, 16.5] K`;
    4. `bcsGapRatio` lies inside both `bcs_gap_ratio.interval` and
       `TestablePrediction.theoreticalBound (alpha := BCSGapRatioTest)`, and both
       `BCSGapRatioTest` and `NbCriticalTempTest` satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w7_bcs_single_gap_and_euler_identity_matches_derived :
    sc_w7_bcsSingleGapRatio * Real.exp Real.eulerMascheroniConstant = Real.pi ∧
    (∀ Tc : ℝ, 2 * sc_w7_bcsSingleGap_K Tc = sc_val_bcsDoubleGap_K Tc) ∧
    sc_w7_bcsSingleGapRatio ∈ Set.Icc (176 / 100 : ℝ) (177 / 100) ∧
    (∀ Tc ∈ nb_critical_temp.interval,
      sc_w7_bcsSingleGap_K Tc ∈ Set.Icc (162 / 10 : ℝ) (165 / 10)) ∧
    bcsGapRatio ∈ TestablePrediction.theoreticalBound (alpha := BCSGapRatioTest) ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) ∧
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) := by
  have hmul := bcsGapRatio_mul_exp_eulerMascheroni
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  refine ⟨?_, ?_, ?_, ?_, ?_, bcsGapRatioTest_consistent, nbCriticalTempTest_consistent⟩
  · unfold sc_w7_bcsSingleGapRatio
    linarith [hmul]
  · intro Tc
    unfold sc_w7_bcsSingleGap_K sc_w7_bcsSingleGapRatio sc_val_bcsDoubleGap_K
    ring
  · unfold sc_w7_bcsSingleGapRatio
    rw [Set.mem_Icc]
    constructor <;> linarith [hbcs.1, hbcs.2]
  · intro Tc hTc
    simp only [Measurement.interval, nb_critical_temp, sc_w7_bcsSingleGap_K,
      sc_w7_bcsSingleGapRatio, Set.mem_Icc] at hTc ⊢
    push_cast at hTc
    constructor <;> nlinarith [hbcs.1, hbcs.2, hTc.1, hTc.2]
  · change bcsGapRatio ∈ Set.Icc (350 / 100 : ℝ) (356 / 100)
    rw [Set.mem_Icc]
    constructor <;> linarith [hbcs.1, hbcs.2]

/-- **London superfluid stiffness (`λ_L⁻²`) & YBCO/Nb gap-scale hierarchy derived bridge
    (`sc_w7_london_stiffness_and_ybco_scale_matches_derived`):**
    1. Across the 1σ YBCO critical-temperature interval `Tc_ybco ∈ ybco_critical_temp.interval`
       (`[91, 93] K`), `sc_val_bcsDoubleGap_K Tc_ybco` lies in `[320, 330] K` and strictly
       exceeds `9 × sc_val_bcsDoubleGap_K Tc_nb` for every `Tc_nb ∈ nb_critical_temp.interval`;
    2. Across the aluminum London penetration depth interval `λ ∈ london_penetration_al.interval`
       (`[45, 55] nm`), the inverse-square London stiffness `sc_w7_londonInverseSq_nm2 λ` lies in
       `[1 / 3025, 1 / 2025] nm⁻² ⊆ [1 / 4900, 1 / 900] nm⁻²`;
    3. Both `LondonPenetrationAlTest` and `YBCOCriticalTempTest` satisfy `TestablePrediction.isConsistent`,
       and the 1σ lower edge of `ybco_critical_temp` exceeds the `77 K` liquid-nitrogen point. -/
theorem sc_w7_london_stiffness_and_ybco_scale_matches_derived :
    (∀ Tc_ybco ∈ ybco_critical_temp.interval,
      sc_val_bcsDoubleGap_K Tc_ybco ∈ Set.Icc (320 : ℝ) 330) ∧
    (∀ Tc_nb ∈ nb_critical_temp.interval, ∀ Tc_ybco ∈ ybco_critical_temp.interval,
      9 * sc_val_bcsDoubleGap_K Tc_nb < sc_val_bcsDoubleGap_K Tc_ybco) ∧
    (∀ lam ∈ london_penetration_al.interval,
      sc_w7_londonInverseSq_nm2 lam ∈ Set.Icc (1 / 3025 : ℝ) (1 / 2025)) ∧
    Set.Icc (1 / 3025 : ℝ) (1 / 2025) ⊆ Set.Icc (1 / 4900 : ℝ) (1 / 900) ∧
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) ∧
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) ∧
    (ybco_critical_temp.value : ℝ) - ybco_critical_temp.uncertainty > 77 := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  have hybco : ∀ Tc_ybco ∈ ybco_critical_temp.interval,
      sc_val_bcsDoubleGap_K Tc_ybco ∈ Set.Icc (320 : ℝ) 330 := by
    intro Tc_ybco hTc
    simp only [Measurement.interval, ybco_critical_temp, sc_val_bcsDoubleGap_K,
      Set.mem_Icc] at hTc ⊢
    push_cast at hTc
    constructor <;> nlinarith [hbcs.1, hbcs.2, hTc.1, hTc.2]
  refine ⟨hybco, ?_, ?_, ?_, londonPenetrationAlTest_consistent,
    ybcoCriticalTempTest_consistent, ybco_above_nitrogen⟩
  · intro Tc_nb hnb Tc_ybco hy
    have h1 := sc_val_nb_ybco_gap_scale_matches_derived.1 Tc_nb hnb
    have h2 := hybco Tc_ybco hy
    rw [Set.mem_Icc] at h1 h2
    linarith [h1.2, h2.1]
  · intro lam hlam
    simp only [Measurement.interval, london_penetration_al, sc_w7_londonInverseSq_nm2,
      Set.mem_Icc] at hlam ⊢
    push_cast at hlam
    have hlam_pos : (0 : ℝ) < lam ^ 2 := by nlinarith [hlam.1]
    have hsq_lo : (2025 : ℝ) ≤ lam ^ 2 := by nlinarith [hlam.1]
    have hsq_hi : lam ^ 2 ≤ (3025 : ℝ) := by nlinarith [hlam.1, hlam.2]
    constructor
    · rw [div_le_div_iff₀ (by norm_num) hlam_pos]
      linarith
    · rw [div_le_div_iff₀ hlam_pos (by norm_num)]
      linarith
  · intro x hx
    rw [Set.mem_Icc] at hx ⊢
    exact ⟨by linarith [hx.1], by linarith [hx.2]⟩

example : sc_w7_bcsSingleGapRatio * Real.exp Real.eulerMascheroniConstant = Real.pi :=
  sc_w7_bcs_single_gap_and_euler_identity_matches_derived.1

example : sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) ∈
    Set.Icc (1 / 3025 : ℝ) (1 / 2025) := by
  apply sc_w7_london_stiffness_and_ybco_scale_matches_derived.2.2.1
  exact Measurement.value_mem_interval london_penetration_al

#check sc_w7_bcsSingleGapRatio
#check sc_w7_bcsSingleGap_K
#check sc_w7_londonInverseSq_nm2
#check sc_w7_bcs_single_gap_and_euler_identity_matches_derived
#check sc_w7_london_stiffness_and_ybco_scale_matches_derived

/-! ## Session 990: BCS gap-to-T_c inversion and YBCO liquid-nitrogen margin / London stiffness reciprocity derived bridges -/

/-- **Inferred weak-coupling BCS critical temperature** `T_c = (2Δ(0)/k_B) / bcsGapRatio` (in kelvin)
    from a zero-temperature double-gap scale `2Δ(0)/k_B`. -/
noncomputable def sc_w12_bcsInferredTc_K (doubleGap_K : ℝ) : ℝ :=
  doubleGap_K / bcsGapRatio

/-- **Ratio of central YBCO and Nb critical temperatures** `T_c(YBCO) / T_c(Nb) = 92 / 9.25 = 368 / 37`. -/
noncomputable def sc_w12_ybcoOverNbTcRatio : ℝ :=
  (ybco_critical_temp.value : ℝ) / (nb_critical_temp.value : ℝ)

/-- **Thermal margin above the 77 K atmospheric liquid-nitrogen boiling point** (in kelvin). -/
noncomputable def sc_w12_nitrogenMargin_K (Tc : ℝ) : ℝ :=
  Tc - 77

/-- **Weak-coupling BCS gap-to-`T_c` inversion & YBCO/Nb gap-scale ratio invariance derived bridge
    (`sc_w12_bcs_gap_inversion_and_tc_ratio_matches_derived`):**
    1. Because `bcsGapRatio > 0`, `sc_w12_bcsInferredTc_K` and `sc_val_bcsDoubleGap_K` are exact
       two-sided inverses (`sc_w12_bcsInferredTc_K (sc_val_bcsDoubleGap_K Tc) = Tc`);
    2. At the niobium double-gap temperature `32.65 K`, the inferred critical temperature
       `sc_w12_bcsInferredTc_K (3265 / 100)` lies in `[9.22, 9.28] K ⊆ [9, 10] K`;
    3. The ratio of weak-coupling double-gap scales at the central YBCO and Nb temperatures equals
       `sc_w12_ybcoOverNbTcRatio = 368 / 37 ∈ [9.94, 9.95]` (canceling `bcsGapRatio`);
    4. Both `BCSGapRatioTest` and `NbCriticalTempTest` satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w12_bcs_gap_inversion_and_tc_ratio_matches_derived :
    (∀ Tc : ℝ, sc_w12_bcsInferredTc_K (sc_val_bcsDoubleGap_K Tc) = Tc) ∧
    sc_w12_bcsInferredTc_K (3265 / 100) ∈ Set.Icc (922 / 100 : ℝ) (928 / 100) ∧
    sc_w12_bcsInferredTc_K (3265 / 100) ∈
      TestablePrediction.theoreticalBound (alpha := NbCriticalTempTest) ∧
    sc_val_bcsDoubleGap_K (ybco_critical_temp.value : ℝ) /
      sc_val_bcsDoubleGap_K (nb_critical_temp.value : ℝ) = sc_w12_ybcoOverNbTcRatio ∧
    sc_w12_ybcoOverNbTcRatio ∈ Set.Icc (994 / 100 : ℝ) (995 / 100) ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) ∧
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  have hbcs_pos : (0 : ℝ) < bcsGapRatio := by linarith [hbcs.1]
  have hinferred : sc_w12_bcsInferredTc_K (3265 / 100) ∈ Set.Icc (922 / 100 : ℝ) (928 / 100) := by
    unfold sc_w12_bcsInferredTc_K
    rw [Set.mem_Icc]
    constructor
    · rw [le_div_iff₀ hbcs_pos]; linarith [hbcs.2]
    · rw [div_le_iff₀ hbcs_pos]; linarith [hbcs.1]
  refine ⟨?_, hinferred, ?_, ?_, ?_, bcsGapRatioTest_consistent, nbCriticalTempTest_consistent⟩
  · intro Tc
    unfold sc_w12_bcsInferredTc_K sc_val_bcsDoubleGap_K
    exact mul_div_cancel_left₀ Tc (ne_of_gt hbcs_pos)
  · change sc_w12_bcsInferredTc_K (3265 / 100) ∈ Set.Icc (9 : ℝ) 10
    rw [Set.mem_Icc] at hinferred ⊢
    constructor <;> linarith [hinferred.1, hinferred.2]
  · unfold sc_val_bcsDoubleGap_K sc_w12_ybcoOverNbTcRatio
    exact mul_div_mul_left (ybco_critical_temp.value : ℝ) (nb_critical_temp.value : ℝ)
      (ne_of_gt hbcs_pos)
  · unfold sc_w12_ybcoOverNbTcRatio
    simp only [ybco_critical_temp, nb_critical_temp, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

/-- **YBCO liquid-nitrogen boiling margin & London stiffness reciprocity derived bridge
    (`sc_w12_ybco_nitrogen_margin_and_london_stiffness_ratio_matches_derived`):**
    1. Across the 1σ YBCO critical-temperature interval `Tc ∈ ybco_critical_temp.interval`
       (`[91, 93] K`), the single-quasiparticle weak-coupling scale `sc_w7_bcsSingleGap_K Tc` lies in
       `[160, 165] K` and the liquid-nitrogen margin `sc_w12_nitrogenMargin_K Tc` lies in `[14, 16] K`;
    2. Across the aluminum London penetration depth interval `λ ∈ london_penetration_al.interval`
       (`[45, 55] nm`), `λ ^ 2 * sc_w7_londonInverseSq_nm2 λ = 1`, and at the central `50 nm` value
       `sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) = 1 / 2500 ∈ [1 / 3025, 1 / 2025]`;
    3. Both `LondonPenetrationAlTest` and `YBCOCriticalTempTest` satisfy `TestablePrediction.isConsistent`,
       and `ybco_critical_temp` refutes the `[0, 40] K` cap. -/
theorem sc_w12_ybco_nitrogen_margin_and_london_stiffness_ratio_matches_derived :
    (∀ Tc ∈ ybco_critical_temp.interval,
      sc_w7_bcsSingleGap_K Tc ∈ Set.Icc (160 : ℝ) 165 ∧
      sc_w12_nitrogenMargin_K Tc ∈ Set.Icc (14 : ℝ) 16) ∧
    (∀ lam ∈ london_penetration_al.interval,
      lam ^ 2 * sc_w7_londonInverseSq_nm2 lam = 1) ∧
    sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) = 1 / 2500 ∧
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) ∧
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) ∧
    ¬ ybco_critical_temp.consistentWith (Set.Icc (0 : ℝ) 40) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  refine ⟨?_, ?_, ?_, londonPenetrationAlTest_consistent, ybcoCriticalTempTest_consistent,
    ybco_exceeds_bcs_limit_violates⟩
  · intro Tc hTc
    simp only [Measurement.interval, ybco_critical_temp, sc_w7_bcsSingleGap_K,
      sc_w7_bcsSingleGapRatio, sc_w12_nitrogenMargin_K, Set.mem_Icc] at hTc ⊢
    push_cast at hTc
    refine ⟨⟨?_, ?_⟩, ?_, ?_⟩ <;> nlinarith [hbcs.1, hbcs.2, hTc.1, hTc.2]
  · intro lam hlam
    simp only [Measurement.interval, london_penetration_al, sc_w7_londonInverseSq_nm2,
      Set.mem_Icc] at hlam ⊢
    push_cast at hlam
    have hpos : (0 : ℝ) < lam ^ 2 := by nlinarith [hlam.1]
    exact mul_one_div_cancel (ne_of_gt hpos)
  · unfold sc_w7_londonInverseSq_nm2
    simp only [london_penetration_al]
    norm_num

example : sc_w12_bcsInferredTc_K (sc_val_bcsDoubleGap_K 9.25) = 9.25 :=
  sc_w12_bcs_gap_inversion_and_tc_ratio_matches_derived.1 9.25

example : sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) = 1 / 2500 :=
  sc_w12_ybco_nitrogen_margin_and_london_stiffness_ratio_matches_derived.2.2.1

#check sc_w12_bcsInferredTc_K
#check sc_w12_ybcoOverNbTcRatio
#check sc_w12_nitrogenMargin_K
#check sc_w12_bcs_gap_inversion_and_tc_ratio_matches_derived
#check sc_w12_ybco_nitrogen_margin_and_london_stiffness_ratio_matches_derived

/-! ## Session 994: BCS condensation-energy gap-squared scale and London superfluid stiffness scaling / BCS residual derived bridges -/

/-- **Squared BCS single-quasiparticle gap temperature scale**
    `Δ₀(T_c)² / k_B² = (bcsGapRatio / 2)² T_c²` (in `K²`), proportional to the BCS
    condensation energy density `E_cond = (1 / 2) N(0) Δ₀²`. -/
noncomputable def sc_w16_bcsCondensationScale_K2 (Tc : ℝ) : ℝ :=
  (sc_w7_bcsSingleGap_K Tc) ^ 2

/-- **Relative London superfluid stiffness ratio**
    `λ₁⁻² / λ₂⁻² = sc_w7_londonInverseSq_nm2 λ₁ / sc_w7_londonInverseSq_nm2 λ₂`
    between two penetration depths `λ₁, λ₂` (in `nm`). -/
noncomputable def sc_w16_londonStiffnessRatio (lam1 lam2 : ℝ) : ℝ :=
  sc_w7_londonInverseSq_nm2 lam1 / sc_w7_londonInverseSq_nm2 lam2

/-- **BCS condensation-energy gap-squared scale (`Δ₀(T_c)² / k_B²`) & YBCO/Nb squared-scale ratio derived bridge
    (`sc_w16_bcs_condensation_scale_and_nb_ybco_ratio_matches_derived`):**
    1. For every `Tc : ℝ`, `4 * sc_w16_bcsCondensationScale_K2 Tc = (sc_val_bcsDoubleGap_K Tc) ^ 2`
       and `sc_w16_bcsCondensationScale_K2 Tc = (bcsGapRatio ^ 2 / 4) * Tc ^ 2`;
    2. The universal squared BCS single-gap factor `bcsGapRatio ^ 2 / 4` lies in `[3.09, 3.14]`,
       and at the central niobium `T_c = 9.25 K`, `sc_w16_bcsCondensationScale_K2 9.25` lies in `[265, 269] K²`;
    3. The ratio of YBCO to Nb condensation scales equals `sc_w12_ybcoOverNbTcRatio ^ 2 = 135424 / 1369 ∈ [98.9, 99.0]`;
    4. `BCSGapRatioTest`, `NbCriticalTempTest`, and `YBCOCriticalTempTest` all satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w16_bcs_condensation_scale_and_nb_ybco_ratio_matches_derived :
    (∀ Tc : ℝ,
      4 * sc_w16_bcsCondensationScale_K2 Tc = (sc_val_bcsDoubleGap_K Tc) ^ 2 ∧
      sc_w16_bcsCondensationScale_K2 Tc = (bcsGapRatio ^ 2 / 4) * Tc ^ 2) ∧
    bcsGapRatio ^ 2 / 4 ∈ Set.Icc (309 / 100 : ℝ) (314 / 100) ∧
    sc_w16_bcsCondensationScale_K2 (nb_critical_temp.value : ℝ) ∈
      Set.Icc (265 : ℝ) 269 ∧
    sc_w16_bcsCondensationScale_K2 (ybco_critical_temp.value : ℝ) /
      sc_w16_bcsCondensationScale_K2 (nb_critical_temp.value : ℝ) =
      sc_w12_ybcoOverNbTcRatio ^ 2 ∧
    sc_w12_ybcoOverNbTcRatio ^ 2 ∈ Set.Icc (989 / 10 : ℝ) (990 / 10) ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) ∧
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) ∧
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  have hbcs_ne : bcsGapRatio ≠ 0 := by linarith [hbcs.1]
  refine ⟨?_, ?_, ?_, ?_, ?_,
    bcsGapRatioTest_consistent, nbCriticalTempTest_consistent, ybcoCriticalTempTest_consistent⟩
  · intro Tc
    unfold sc_w16_bcsCondensationScale_K2 sc_w7_bcsSingleGap_K
      sc_w7_bcsSingleGapRatio sc_val_bcsDoubleGap_K
    exact ⟨by ring, by ring⟩
  · rw [Set.mem_Icc]
    constructor <;> nlinarith [hbcs.1, hbcs.2]
  · unfold sc_w16_bcsCondensationScale_K2 sc_w7_bcsSingleGap_K sc_w7_bcsSingleGapRatio
    simp only [nb_critical_temp, Set.mem_Icc]
    push_cast
    constructor <;> nlinarith [hbcs.1, hbcs.2]
  · unfold sc_w16_bcsCondensationScale_K2 sc_w7_bcsSingleGap_K
      sc_w7_bcsSingleGapRatio sc_w12_ybcoOverNbTcRatio
    have hnb_ne : (nb_critical_temp.value : ℝ) ≠ 0 := by
      simp [nb_critical_temp]
    field_simp [hbcs_ne, hnb_ne]
  · unfold sc_w12_ybcoOverNbTcRatio
    simp only [ybco_critical_temp, nb_critical_temp, Set.mem_Icc]
    push_cast
    constructor <;> norm_num

/-- **London superfluid stiffness inverse-square scaling & BCS gap residual derived bridge
    (`sc_w16_london_stiffness_scaling_and_bcs_residual_matches_derived`):**
    1. For every `lam1 ≠ 0` and `lam2 ≠ 0`, `sc_w16_londonStiffnessRatio lam1 lam2 = (lam2 / lam1) ^ 2`;
    2. Between the lower (`45 nm`) and upper (`55 nm`) 1σ aluminum London penetration depth edges,
       `sc_w16_londonStiffnessRatio 45 55 = 121 / 81 ∈ [1.49, 1.50]`, and across `lam ∈ london_penetration_al.interval`,
       `sc_w16_londonStiffnessRatio lam 50 ∈ [100 / 121, 100 / 81]`;
    3. The theoretical-to-measured BCS gap residual satisfies `|bcsGapRatio - 3.53| ≤ 1 / 100`
       (at most half of the `0.02` experimental 1σ uncertainty);
    4. Both `LondonPenetrationAlTest` and `BCSGapRatioTest` satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w16_london_stiffness_scaling_and_bcs_residual_matches_derived :
    (∀ lam1 lam2 : ℝ, lam1 ≠ 0 → lam2 ≠ 0 →
      sc_w16_londonStiffnessRatio lam1 lam2 = (lam2 / lam1) ^ 2) ∧
    sc_w16_londonStiffnessRatio
      ((london_penetration_al.value : ℝ) - london_penetration_al.uncertainty)
      ((london_penetration_al.value : ℝ) + london_penetration_al.uncertainty) = 121 / 81 ∧
    (∀ lam ∈ london_penetration_al.interval,
      sc_w16_londonStiffnessRatio lam (london_penetration_al.value : ℝ) ∈
        Set.Icc (100 / 121 : ℝ) (100 / 81)) ∧
    |bcsGapRatio - (bcs_gap_ratio.value : ℝ)| ≤ 1 / 100 ∧
    |bcsGapRatio - (bcs_gap_ratio.value : ℝ)| ≤ (bcs_gap_ratio.uncertainty : ℝ) / 2 ∧
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  have hrel : ∀ lam1 lam2 : ℝ, lam1 ≠ 0 → lam2 ≠ 0 →
      sc_w16_londonStiffnessRatio lam1 lam2 = (lam2 / lam1) ^ 2 := by
    intro lam1 lam2 h1 h2
    unfold sc_w16_londonStiffnessRatio sc_w7_londonInverseSq_nm2
    field_simp [h1, h2]
  refine ⟨hrel, ?_, ?_, bcs_gap_ratio_prediction_error, ?_,
    londonPenetrationAlTest_consistent, bcsGapRatioTest_consistent⟩
  · unfold sc_w16_londonStiffnessRatio sc_w7_londonInverseSq_nm2
    simp [london_penetration_al]; norm_num
  · intro lam hlam
    simp only [Measurement.interval, london_penetration_al, Set.mem_Icc] at hlam ⊢
    push_cast at hlam ⊢
    have hlam_ne : lam ≠ 0 := by linarith [hlam.1]
    have hlam2_pos : (0 : ℝ) < lam ^ 2 := by nlinarith [hlam.1]
    have hlam2_lo : (2025 : ℝ) ≤ lam ^ 2 := by nlinarith [hlam.1]
    have hlam2_hi : lam ^ 2 ≤ 3025 := by nlinarith [hlam.1, hlam.2]
    rw [hrel lam 50 hlam_ne (by norm_num), div_pow]
    constructor
    · rw [le_div_iff₀ hlam2_pos]; linarith [hlam2_hi]
    · rw [div_le_iff₀ hlam2_pos]; linarith [hlam2_lo]
  · simp only [bcs_gap_ratio]
    push_cast
    rw [abs_le]
    constructor <;> linarith [hbcs.1, hbcs.2]

/-! ## Session 998: Single-quasiparticle gap inversion, Nb 1σ condensation-scale sweep, and London Meissner screening / Euler–Mascheroni product derived bridges -/

/-- **BCS critical temperature inferred from a single-quasiparticle gap**
    `T_c(Δ₀/k_B) = (Δ₀/k_B) / (bcsGapRatio / 2)` (in `K`). -/
noncomputable def sc_w20_bcsInferredTcFromSingleGap_K (singleGap_K : ℝ) : ℝ :=
  singleGap_K / sc_w7_bcsSingleGapRatio

/-- **Normalized Meissner penetration depth coordinate**
    `u(x, λ_L) = x / λ_L` entering the London field-screening profile `B(x) = B_0 e^{-x/λ_L}`. -/
noncomputable def sc_w20_londonSurfaceScreeningRatio (x_nm lam_nm : ℝ) : ℝ :=
  x_nm / lam_nm

/-- **Single-quasiparticle BCS gap inversion, Nb 1σ condensation-scale sweep (`[262, 272] K²`), and `77 K` nitrogen-margin sign contrast derived bridge
    (`sc_w20_bcs_single_gap_inversion_and_nb_condensation_sweeps_matches_derived`):**
    1. For every `Tc : ℝ`, `sc_w20_bcsInferredTcFromSingleGap_K (sc_w7_bcsSingleGap_K Tc) = Tc`
       and `sc_w20_bcsInferredTcFromSingleGap_K Tc = 2 * sc_w12_bcsInferredTc_K Tc`;
    2. Across the entire 1σ niobium interval `Tc ∈ nb_critical_temp.interval` (`[9.20, 9.30] K`),
       the BCS condensation-energy scale `sc_w16_bcsCondensationScale_K2 Tc` lies in `[262, 272] K²`;
    3. The YBCO–Nb critical-temperature separation is `92 - 9.25 = 331 / 4 K` (`82.75 K`), with
       `sc_w12_nitrogenMargin_K (nb_critical_temp.value : ℝ) = -271 / 4 < 0` vs.
       `sc_w12_nitrogenMargin_K (ybco_critical_temp.value : ℝ) = 15 > 0`;
    4. `BCSGapRatioTest`, `NbCriticalTempTest`, and `YBCOCriticalTempTest` all satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w20_bcs_single_gap_inversion_and_nb_condensation_sweeps_matches_derived :
    (∀ Tc : ℝ,
      sc_w20_bcsInferredTcFromSingleGap_K (sc_w7_bcsSingleGap_K Tc) = Tc ∧
      sc_w20_bcsInferredTcFromSingleGap_K Tc = 2 * sc_w12_bcsInferredTc_K Tc) ∧
    (∀ Tc ∈ nb_critical_temp.interval,
      sc_w16_bcsCondensationScale_K2 Tc ∈ Set.Icc (262 : ℝ) 272) ∧
    (ybco_critical_temp.value : ℝ) - (nb_critical_temp.value : ℝ) = 331 / 4 ∧
    sc_w12_nitrogenMargin_K (nb_critical_temp.value : ℝ) = -271 / 4 ∧
    sc_w12_nitrogenMargin_K (ybco_critical_temp.value : ℝ) = 15 ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) ∧
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) ∧
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  have hbcs_ne : bcsGapRatio ≠ 0 := by linarith [hbcs.1]
  refine ⟨?_, ?_, ?_, ?_, ?_,
    bcsGapRatioTest_consistent, nbCriticalTempTest_consistent, ybcoCriticalTempTest_consistent⟩
  · intro Tc
    unfold sc_w20_bcsInferredTcFromSingleGap_K sc_w7_bcsSingleGap_K
      sc_w7_bcsSingleGapRatio sc_w12_bcsInferredTc_K
    constructor
    · field_simp [hbcs_ne]
    · field_simp [hbcs_ne]
  · intro Tc hTc
    simp only [Measurement.interval, nb_critical_temp, sc_w16_bcsCondensationScale_K2,
      sc_w7_bcsSingleGap_K, sc_w7_bcsSingleGapRatio, Set.mem_Icc] at hTc ⊢
    push_cast at hTc
    have hlo1 : (2024 / 125 : ℝ) ≤ bcsGapRatio / 2 * Tc := by nlinarith [hbcs.1, hTc.1]
    have hhi1 : bcsGapRatio / 2 * Tc ≤ 16461 / 1000 := by nlinarith [hbcs.2, hTc.2]
    constructor <;> nlinarith [hlo1, hhi1]
  · simp [ybco_critical_temp, nb_critical_temp]; norm_num
  · unfold sc_w12_nitrogenMargin_K; simp [nb_critical_temp]; norm_num
  · unfold sc_w12_nitrogenMargin_K; simp [ybco_critical_temp]; norm_num

/-- **London Meissner screening ratio (`x / λ_L`) & universal Euler–Mascheroni gap product (`2Δ₀ e^{γ_E} = 2π k_B T_c`) derived bridge
    (`sc_w20_london_screening_attenuation_and_bcs_exp_gamma_product_matches_derived`):**
    1. For every depth `x_nm` and penetration depth `lam_nm`,
       `(sc_w20_londonSurfaceScreeningRatio x_nm lam_nm) ^ 2 = x_nm ^ 2 * sc_w7_londonInverseSq_nm2 lam_nm`;
    2. At the central aluminum penetration depth `x_nm = 50 nm`, across `lam ∈ london_penetration_al.interval`
       (`[45, 55] nm`), `sc_w20_londonSurfaceScreeningRatio 50 lam ∈ Set.Icc (10 / 11 : ℝ) (10 / 9)`
       and `(sc_w20_londonSurfaceScreeningRatio 50 lam) ^ 2 = sc_w16_londonStiffnessRatio lam 50`;
    3. For every `Tc : ℝ`, `sc_val_bcsDoubleGap_K Tc * Real.exp Real.eulerMascheroniConstant = 2 * Real.pi * Tc`
       and `sc_w7_bcsSingleGap_K Tc * Real.exp Real.eulerMascheroniConstant = Real.pi * Tc`;
    4. Both `LondonPenetrationAlTest` and `BCSGapRatioTest` satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w20_london_screening_attenuation_and_bcs_exp_gamma_product_matches_derived :
    (∀ x_nm lam_nm : ℝ,
      (sc_w20_londonSurfaceScreeningRatio x_nm lam_nm) ^ 2 =
        x_nm ^ 2 * sc_w7_londonInverseSq_nm2 lam_nm) ∧
    (∀ lam ∈ london_penetration_al.interval,
      sc_w20_londonSurfaceScreeningRatio (london_penetration_al.value : ℝ) lam ∈
        Set.Icc (10 / 11 : ℝ) (10 / 9) ∧
      (sc_w20_londonSurfaceScreeningRatio (london_penetration_al.value : ℝ) lam) ^ 2 =
        sc_w16_londonStiffnessRatio lam (london_penetration_al.value : ℝ)) ∧
    (∀ Tc : ℝ,
      sc_val_bcsDoubleGap_K Tc * Real.exp Real.eulerMascheroniConstant = 2 * Real.pi * Tc ∧
      sc_w7_bcsSingleGap_K Tc * Real.exp Real.eulerMascheroniConstant = Real.pi * Tc) ∧
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) := by
  have hmul := bcsGapRatio_mul_exp_eulerMascheroni
  refine ⟨?_, ?_, ?_, londonPenetrationAlTest_consistent, bcsGapRatioTest_consistent⟩
  · intro x_nm lam_nm
    unfold sc_w20_londonSurfaceScreeningRatio sc_w7_londonInverseSq_nm2
    ring
  · intro lam hlam
    simp only [Measurement.interval, london_penetration_al,
      sc_w20_londonSurfaceScreeningRatio, sc_w16_londonStiffnessRatio,
      sc_w7_londonInverseSq_nm2, Set.mem_Icc] at hlam ⊢
    push_cast at hlam ⊢
    have hlam_pos : (0 : ℝ) < lam := by linarith [hlam.1]
    have hlam_ne : lam ≠ 0 := ne_of_gt hlam_pos
    refine ⟨⟨?_, ?_⟩, ?_⟩
    · rw [le_div_iff₀ hlam_pos]; linarith [hlam.2]
    · rw [div_le_iff₀ hlam_pos]; linarith [hlam.1]
    · field_simp [hlam_ne]
  · intro Tc
    unfold sc_val_bcsDoubleGap_K sc_w7_bcsSingleGap_K sc_w7_bcsSingleGapRatio
    exact ⟨by linear_combination Tc * hmul, by linear_combination (Tc / 2) * hmul⟩

/-! ## Session 1002: YBCO-to-Nb quadratic condensation-scale ratio (`(368/37)² ≈ 98.92`), YBCO fractional liquid-N₂ margin (`15/92`), and London superfluid stiffness reciprocity derived bridges -/

/-- **YBCO-to-Nb BCS condensation energy-scale ratio**
    `Δ(0)_YBCO² / Δ(0)_Nb² = (T_{c,YBCO} / T_{c,Nb})²`. -/
noncomputable def sc_w24_ybcoOverNbCondensationRatio : ℝ :=
  sc_w16_bcsCondensationScale_K2 (ybco_critical_temp.value : ℝ) /
    sc_w16_bcsCondensationScale_K2 (nb_critical_temp.value : ℝ)

/-- **Relative 1σ uncertainty of the aluminum London penetration depth**
    `δλ_L / λ_{L,0} = 5 / 50 = 1 / 10`. -/
noncomputable def sc_w24_londonRelativeUncertainty : ℝ :=
  (london_penetration_al.uncertainty : ℝ) / (london_penetration_al.value : ℝ)

/-- **Quadratic condensation-scale scaling (`(T₁/T₂)²`), YBCO-to-Nb condensation ratio (`135424/1369 ∈ [98.9, 99.0]`), and YBCO fractional N₂ margin (`15/92`) derived bridge
    (`sc_w24_condensation_scale_ratio_and_nitrogen_fraction_matches_derived`):**
    1. For every `T₁, T₂ : ℝ` with `T₂ ≠ 0`,
       `sc_w16_bcsCondensationScale_K2 T1 / sc_w16_bcsCondensationScale_K2 T2 = (T1 / T2) ^ 2`;
    2. `sc_w24_ybcoOverNbCondensationRatio = sc_w12_ybcoOverNbTcRatio ^ 2 = 135424 / 1369 ∈ Set.Icc (989 / 10 : ℝ) (990 / 10)`;
    3. The fractional liquid-nitrogen headroom of YBCO is
       `sc_w12_nitrogenMargin_K (ybco_critical_temp.value : ℝ) / (ybco_critical_temp.value : ℝ) = 15 / 92`;
    4. Both `NbCriticalTempTest` and `YBCOCriticalTempTest` satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w24_condensation_scale_ratio_and_nitrogen_fraction_matches_derived :
    (∀ T1 T2 : ℝ, T2 ≠ 0 →
      sc_w16_bcsCondensationScale_K2 T1 / sc_w16_bcsCondensationScale_K2 T2 = (T1 / T2) ^ 2) ∧
    sc_w24_ybcoOverNbCondensationRatio = sc_w12_ybcoOverNbTcRatio ^ 2 ∧
    sc_w24_ybcoOverNbCondensationRatio = 135424 / 1369 ∧
    sc_w24_ybcoOverNbCondensationRatio ∈ Set.Icc (989 / 10 : ℝ) (990 / 10) ∧
    sc_w12_nitrogenMargin_K (ybco_critical_temp.value : ℝ) / (ybco_critical_temp.value : ℝ) =
      15 / 92 ∧
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) ∧
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  have hbcs_ne : bcsGapRatio ≠ 0 := by linarith [hbcs.1]
  have hscale : ∀ T1 T2 : ℝ, T2 ≠ 0 →
      sc_w16_bcsCondensationScale_K2 T1 / sc_w16_bcsCondensationScale_K2 T2 = (T1 / T2) ^ 2 := by
    intro T1 T2 hT2
    unfold sc_w16_bcsCondensationScale_K2 sc_w7_bcsSingleGap_K sc_w7_bcsSingleGapRatio
    field_simp [hbcs_ne, hT2]
  have hnb_ne : (nb_critical_temp.value : ℝ) ≠ 0 := by
    simp [nb_critical_temp]
  have hrat_sq : sc_w24_ybcoOverNbCondensationRatio = sc_w12_ybcoOverNbTcRatio ^ 2 := by
    unfold sc_w24_ybcoOverNbCondensationRatio sc_w12_ybcoOverNbTcRatio
    exact hscale (ybco_critical_temp.value : ℝ) (nb_critical_temp.value : ℝ) hnb_ne
  have hrat_val : sc_w24_ybcoOverNbCondensationRatio = 135424 / 1369 := by
    rw [hrat_sq]
    unfold sc_w12_ybcoOverNbTcRatio
    simp [ybco_critical_temp, nb_critical_temp]
    norm_num
  refine ⟨hscale, hrat_sq, hrat_val, ?_, ?_,
    nbCriticalTempTest_consistent, ybcoCriticalTempTest_consistent⟩
  · rw [hrat_val, Set.mem_Icc]; constructor <;> norm_num
  · unfold sc_w12_nitrogenMargin_K
    simp [ybco_critical_temp]; norm_num

/-- **London superfluid stiffness reciprocity (`S(λ₁,λ₂) S(λ₂,λ₁) = 1`), half-depth screening (`1/2`), and relative stiffness span (`4000/9801`) derived bridge
    (`sc_w24_london_stiffness_reciprocity_and_al_half_depth_matches_derived`):**
    1. For every `lam1 ≠ 0` and `lam2 ≠ 0`,
       `sc_w16_londonStiffnessRatio lam1 lam2 * sc_w16_londonStiffnessRatio lam2 lam1 = 1`;
    2. `sc_w20_londonSurfaceScreeningRatio ((london_penetration_al.value : ℝ) / 2) (london_penetration_al.value : ℝ) = 1 / 2`
       and `sc_w24_londonRelativeUncertainty = 1 / 10`;
    3. Across the `1σ` endpoints `45 nm` and `55 nm`, the relative superfluid stiffness span normalized by
       `sc_w7_londonInverseSq_nm2 50` is `(sc_w7_londonInverseSq_nm2 45 - sc_w7_londonInverseSq_nm2 55) / sc_w7_londonInverseSq_nm2 50 = 4000 / 9801`;
    4. Both `LondonPenetrationAlTest` and `BCSGapRatioTest` satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w24_london_stiffness_reciprocity_and_al_half_depth_matches_derived :
    (∀ lam1 lam2 : ℝ, lam1 ≠ 0 → lam2 ≠ 0 →
      sc_w16_londonStiffnessRatio lam1 lam2 * sc_w16_londonStiffnessRatio lam2 lam1 = 1) ∧
    sc_w20_londonSurfaceScreeningRatio
      ((london_penetration_al.value : ℝ) / 2) (london_penetration_al.value : ℝ) = 1 / 2 ∧
    sc_w24_londonRelativeUncertainty = 1 / 10 ∧
    (sc_w7_londonInverseSq_nm2 45 - sc_w7_londonInverseSq_nm2 55) /
      sc_w7_londonInverseSq_nm2 50 = 4000 / 9801 ∧
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) := by
  refine ⟨?_, ?_, ?_, ?_, londonPenetrationAlTest_consistent, bcsGapRatioTest_consistent⟩
  · intro lam1 lam2 h1 h2
    unfold sc_w16_londonStiffnessRatio sc_w7_londonInverseSq_nm2
    field_simp [h1, h2]
  · unfold sc_w20_londonSurfaceScreeningRatio
    simp [london_penetration_al]; norm_num
  · unfold sc_w24_londonRelativeUncertainty
    simp [london_penetration_al]; norm_num
  · unfold sc_w7_londonInverseSq_nm2; norm_num

example : 4 * sc_w16_bcsCondensationScale_K2 9.25 = (sc_val_bcsDoubleGap_K 9.25) ^ 2 :=
  (sc_w16_bcs_condensation_scale_and_nb_ybco_ratio_matches_derived.1 9.25).1

example : sc_w16_londonStiffnessRatio
    ((london_penetration_al.value : ℝ) - london_penetration_al.uncertainty)
    ((london_penetration_al.value : ℝ) + london_penetration_al.uncertainty) = 121 / 81 :=
  sc_w16_london_stiffness_scaling_and_bcs_residual_matches_derived.2.1

example : sc_w20_bcsInferredTcFromSingleGap_K (sc_w7_bcsSingleGap_K 9.25) = 9.25 :=
  (sc_w20_bcs_single_gap_inversion_and_nb_condensation_sweeps_matches_derived.1 9.25).1

/-! ## Session 1006: BCS spectroscopic gap-difference linearity (`2Δ₀(T₁) - 2Δ₀(T₂)`), YBCO–Nb gap separation (`∈ [291, 293] K`), and London superfluid stiffness Jensen convexity excess (`10100/9801`) derived bridges -/

/-- **Spectroscopic BCS double-gap temperature difference between two critical temperatures `T₁, T₂`**
    `(2Δ₀(T₁) - 2Δ₀(T₂)) / k_B = bcsGapRatio · (T₁ - T₂)` (in `K`). -/
noncomputable def sc_w28_bcsGapDifference_K (T1 T2 : ℝ) : ℝ :=
  sc_val_bcsDoubleGap_K T1 - sc_val_bcsDoubleGap_K T2

/-- **Arithmetic mean of the 1σ endpoint aluminum London superfluid stiffnesses (`45 nm` and `55 nm`)**
    `(λ_L⁻²(45) + λ_L⁻²(55)) / 2 = 101 / 245025 nm⁻²`. -/
noncomputable def sc_w28_londonMeanEndpointStiffness_nm2 : ℝ :=
  (sc_w7_londonInverseSq_nm2 45 + sc_w7_londonInverseSq_nm2 55) / 2

/-- **BCS spectroscopic gap-difference linearity, YBCO–Nb gap separation (`∈ [291, 293] K`), and relative `T_c` uncertainties derived bridge
    (`sc_w28_bcs_gap_difference_linearity_and_ybco_nb_gap_separation_matches_derived`):**
    1. For every `T₁, T₂ : ℝ`, `sc_w28_bcsGapDifference_K T1 T2 = bcsGapRatio * (T1 - T2)`
       and `sc_w12_bcsInferredTc_K (sc_w28_bcsGapDifference_K T1 T2) = T1 - T2`;
    2. Between YBCO (`92 K`) and Nb (`9.25 K`),
       `sc_w28_bcsGapDifference_K (ybco_critical_temp.value : ℝ) (nb_critical_temp.value : ℝ) ∈ Set.Icc (291 : ℝ) 293`;
    3. The relative 1σ critical-temperature uncertainties are `2 / 925` (Nb) and `1 / 92` (YBCO);
    4. `BCSGapRatioTest`, `NbCriticalTempTest`, and `YBCOCriticalTempTest` all satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w28_bcs_gap_difference_linearity_and_ybco_nb_gap_separation_matches_derived :
    (∀ T1 T2 : ℝ,
      sc_w28_bcsGapDifference_K T1 T2 = bcsGapRatio * (T1 - T2) ∧
      sc_w12_bcsInferredTc_K (sc_w28_bcsGapDifference_K T1 T2) = T1 - T2) ∧
    sc_w28_bcsGapDifference_K
      (ybco_critical_temp.value : ℝ) (nb_critical_temp.value : ℝ) ∈
      Set.Icc (291 : ℝ) 293 ∧
    (nb_critical_temp.uncertainty : ℝ) / (nb_critical_temp.value : ℝ) = 2 / 925 ∧
    (ybco_critical_temp.uncertainty : ℝ) / (ybco_critical_temp.value : ℝ) = 1 / 92 ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) ∧
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) ∧
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  have hbcs_ne : bcsGapRatio ≠ 0 := by linarith [hbcs.1]
  refine ⟨?_, ?_, ?_, ?_,
    bcsGapRatioTest_consistent, nbCriticalTempTest_consistent, ybcoCriticalTempTest_consistent⟩
  · intro T1 T2
    unfold sc_w28_bcsGapDifference_K sc_val_bcsDoubleGap_K sc_w12_bcsInferredTc_K
    refine ⟨by ring, ?_⟩
    field_simp [hbcs_ne]
  · unfold sc_w28_bcsGapDifference_K sc_val_bcsDoubleGap_K
    simp only [ybco_critical_temp, nb_critical_temp, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hbcs.1, hbcs.2]
  · simp only [nb_critical_temp]; norm_num
  · simp only [ybco_critical_temp]; norm_num

/-- **London superfluid stiffness Jensen convexity ratio (`10100 / 9801 > 1`) & BCS gap relative uncertainty (`2 / 353`) derived bridge
    (`sc_w28_london_stiffness_convexity_bias_and_bcs_relative_uncertainty_matches_derived`):**
    1. `sc_w28_londonMeanEndpointStiffness_nm2 = 101 / 245025` and its ratio to the central
       stiffness `sc_w7_londonInverseSq_nm2 50 = 1 / 2500` is `10100 / 9801`;
    2. By convexity of `λ ↦ λ⁻²`, `sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) < sc_w28_londonMeanEndpointStiffness_nm2`;
    3. The relative 1σ uncertainty of the BCS gap-ratio measurement is
       `(bcs_gap_ratio.uncertainty : ℝ) / bcs_gap_ratio.value = 2 / 353`;
    4. Both `LondonPenetrationAlTest` and `BCSGapRatioTest` satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w28_london_stiffness_convexity_bias_and_bcs_relative_uncertainty_matches_derived :
    sc_w28_londonMeanEndpointStiffness_nm2 = 101 / 245025 ∧
    sc_w28_londonMeanEndpointStiffness_nm2 /
      sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) = 10100 / 9801 ∧
    sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) <
      sc_w28_londonMeanEndpointStiffness_nm2 ∧
    (bcs_gap_ratio.uncertainty : ℝ) / (bcs_gap_ratio.value : ℝ) = 2 / 353 ∧
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) := by
  refine ⟨?_, ?_, ?_, ?_, londonPenetrationAlTest_consistent, bcsGapRatioTest_consistent⟩
  · unfold sc_w28_londonMeanEndpointStiffness_nm2 sc_w7_londonInverseSq_nm2; norm_num
  · unfold sc_w28_londonMeanEndpointStiffness_nm2 sc_w7_londonInverseSq_nm2
    simp [london_penetration_al]; norm_num
  · unfold sc_w28_londonMeanEndpointStiffness_nm2 sc_w7_londonInverseSq_nm2
    simp [london_penetration_al]; norm_num
  · simp [bcs_gap_ratio]; norm_num

/-! ## Session 1010: Single-quasiparticle BCS gap-difference linearity (`Δ₀(T₁) - Δ₀(T₂)`) and London superfluid stiffness Jensen convexity excess (`299/9801`) derived bridges -/

/-- **Single-quasiparticle BCS gap-difference linearity (`Δ₀(T₁) - Δ₀(T₂) = (2Δ₀(T₁) - 2Δ₀(T₂))/2`) & YBCO–Nb single-gap separation (`∈ [145, 147] K`) derived bridge
    (`sc_w32_single_gap_diff_matches_derived`):**
    1. For every `T₁, T₂ : ℝ`,
       `sc_w7_bcsSingleGap_K T1 - sc_w7_bcsSingleGap_K T2 = sc_w28_bcsGapDifference_K T1 T2 / 2`
       and `sc_w20_bcsInferredTcFromSingleGap_K (sc_w7_bcsSingleGap_K T1 - sc_w7_bcsSingleGap_K T2) = T1 - T2`;
    2. Between YBCO (`92 K`) and Nb (`9.25 K`), the single-quasiparticle gap separation
       `sc_w7_bcsSingleGap_K 92 - sc_w7_bcsSingleGap_K 9.25` lies in `Set.Icc (145 : ℝ) 147`;
    3. `BCSGapRatioTest`, `NbCriticalTempTest`, and `YBCOCriticalTempTest` all satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w32_single_gap_diff_matches_derived :
    (∀ T1 T2 : ℝ,
      sc_w7_bcsSingleGap_K T1 - sc_w7_bcsSingleGap_K T2 =
        sc_w28_bcsGapDifference_K T1 T2 / 2 ∧
      sc_w20_bcsInferredTcFromSingleGap_K
        (sc_w7_bcsSingleGap_K T1 - sc_w7_bcsSingleGap_K T2) = T1 - T2) ∧
    sc_w7_bcsSingleGap_K (ybco_critical_temp.value : ℝ) -
      sc_w7_bcsSingleGap_K (nb_critical_temp.value : ℝ) ∈
      Set.Icc (145 : ℝ) 147 ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) ∧
    TestablePrediction.isConsistent (alpha := NbCriticalTempTest) ∧
    TestablePrediction.isConsistent (alpha := YBCOCriticalTempTest) := by
  have hbcs := bcsGapRatio_mem_precise_band
  rw [Set.mem_Icc] at hbcs
  have hbcs_ne : bcsGapRatio ≠ 0 := by linarith [hbcs.1]
  refine ⟨?_, ?_,
    bcsGapRatioTest_consistent, nbCriticalTempTest_consistent, ybcoCriticalTempTest_consistent⟩
  · intro T1 T2
    unfold sc_w20_bcsInferredTcFromSingleGap_K sc_w7_bcsSingleGap_K
      sc_w7_bcsSingleGapRatio sc_w28_bcsGapDifference_K sc_val_bcsDoubleGap_K
    refine ⟨by ring, ?_⟩
    field_simp [hbcs_ne]
  · unfold sc_w7_bcsSingleGap_K sc_w7_bcsSingleGapRatio
    simp only [ybco_critical_temp, nb_critical_temp, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hbcs.1, hbcs.2]

/-- **London superfluid stiffness Jensen convexity excess (`299 / 24502500 nm⁻²`, relative excess `299 / 9801 ∈ [0.0305, 0.0306]`) derived bridge
    (`sc_w32_london_convexity_matches_derived`):**
    1. The absolute Jensen convexity excess of the 1σ endpoint mean stiffness over the central stiffness (`50 nm`) is
       `sc_w28_londonMeanEndpointStiffness_nm2 - sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) = 299 / 24502500`;
    2. Normalized by `sc_w7_londonInverseSq_nm2 50`, this relative convexity bias equals
       `299 / 9801 ∈ Set.Icc (305 / 10000 : ℝ) (306 / 10000)`;
    3. Both `LondonPenetrationAlTest` and `BCSGapRatioTest` satisfy `TestablePrediction.isConsistent`. -/
theorem sc_w32_london_convexity_matches_derived :
    sc_w28_londonMeanEndpointStiffness_nm2 -
      sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) = 299 / 24502500 ∧
    (sc_w28_londonMeanEndpointStiffness_nm2 -
      sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ)) /
      sc_w7_londonInverseSq_nm2 (london_penetration_al.value : ℝ) = 299 / 9801 ∧
    (299 / 9801 : ℝ) ∈ Set.Icc (305 / 10000 : ℝ) (306 / 10000) ∧
    TestablePrediction.isConsistent (alpha := LondonPenetrationAlTest) ∧
    TestablePrediction.isConsistent (alpha := BCSGapRatioTest) := by
  refine ⟨?_, ?_, ?_, londonPenetrationAlTest_consistent, bcsGapRatioTest_consistent⟩
  · unfold sc_w28_londonMeanEndpointStiffness_nm2 sc_w7_londonInverseSq_nm2
    simp [london_penetration_al]; norm_num
  · unfold sc_w28_londonMeanEndpointStiffness_nm2 sc_w7_londonInverseSq_nm2
    simp [london_penetration_al]; norm_num
  · rw [Set.mem_Icc]; constructor <;> norm_num

#check sc_w16_bcsCondensationScale_K2
#check sc_w16_londonStiffnessRatio
#check sc_w20_bcsInferredTcFromSingleGap_K
#check sc_w20_londonSurfaceScreeningRatio
#check sc_w24_ybcoOverNbCondensationRatio
#check sc_w24_londonRelativeUncertainty
#check sc_w28_bcsGapDifference_K
#check sc_w28_londonMeanEndpointStiffness_nm2
#check sc_w16_bcs_condensation_scale_and_nb_ybco_ratio_matches_derived
#check sc_w16_london_stiffness_scaling_and_bcs_residual_matches_derived
#check sc_w20_bcs_single_gap_inversion_and_nb_condensation_sweeps_matches_derived
#check sc_w20_london_screening_attenuation_and_bcs_exp_gamma_product_matches_derived
#check sc_w24_condensation_scale_ratio_and_nitrogen_fraction_matches_derived
#check sc_w24_london_stiffness_reciprocity_and_al_half_depth_matches_derived
#check sc_w28_bcs_gap_difference_linearity_and_ybco_nb_gap_separation_matches_derived
#check sc_w28_london_stiffness_convexity_bias_and_bcs_relative_uncertainty_matches_derived
#check sc_w32_single_gap_diff_matches_derived
#check sc_w32_london_convexity_matches_derived

assert_pure_kernel bcs_gap_ratio_matches_derived
assert_pure_kernel sc_val_bcs_precise_enclosure_matches_derived
assert_pure_kernel sc_val_nb_ybco_gap_scale_matches_derived
assert_pure_kernel sc_w7_bcs_single_gap_and_euler_identity_matches_derived
assert_pure_kernel sc_w7_london_stiffness_and_ybco_scale_matches_derived
assert_pure_kernel sc_w12_bcs_gap_inversion_and_tc_ratio_matches_derived
assert_pure_kernel sc_w12_ybco_nitrogen_margin_and_london_stiffness_ratio_matches_derived
assert_pure_kernel sc_w16_bcs_condensation_scale_and_nb_ybco_ratio_matches_derived
assert_pure_kernel sc_w16_london_stiffness_scaling_and_bcs_residual_matches_derived
assert_pure_kernel sc_w20_bcs_single_gap_inversion_and_nb_condensation_sweeps_matches_derived
assert_pure_kernel sc_w20_london_screening_attenuation_and_bcs_exp_gamma_product_matches_derived
assert_pure_kernel sc_w24_condensation_scale_ratio_and_nitrogen_fraction_matches_derived
assert_pure_kernel sc_w24_london_stiffness_reciprocity_and_al_half_depth_matches_derived
assert_pure_kernel sc_w28_bcs_gap_difference_linearity_and_ybco_nb_gap_separation_matches_derived
assert_pure_kernel sc_w28_london_stiffness_convexity_bias_and_bcs_relative_uncertainty_matches_derived
assert_pure_kernel sc_w32_single_gap_diff_matches_derived
assert_pure_kernel sc_w32_london_convexity_matches_derived

end PhysProof



