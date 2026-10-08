/- @dashboard
id: hom_dip_test
label: Hong-Ou-Mandel Two-Photon Interference
domain: quantum_info
phase: 10
difficulty: easy
blocks: digital_physics
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: Hong-Ou-Mandel dip visibility — the canonical two-photon bunching experiment that witnesses bosonic indistinguishability
relevance: Two indistinguishable photons entering opposite ports of a 50:50 beam splitter always exit the same port — a pure quantum interference effect with no classical analogue. The coincidence dip visibility V = 1 minus 2 P(coincidence)/P(classical) satisfies V = 1 for perfectly indistinguishable photons (quantum), V ≤ 1/2 for any classical (distinguishable) light. The 1987 HOM experiment first observed V ≥ 0.83; modern on-chip silicon photonics reach V > 0.995. This file formalizes both endpoints plus the classical falsifier, bridging PhysProof's quantum-information benchmark to the photon-interferometry physics that underpins linear-optics quantum computing.
ref: Hong, Ou & Mandel (1987), Fearn & Loudon (1989), Lang et al. (2022, citation unverified)
url: https://en.wikipedia.org/wiki/Hong%E2%80%93Ou%E2%80%93Mandel_effect
links:
  - Hong, Ou & Mandel 1987: Measurement of subpicosecond time intervals between two photons by interference | https://doi.org/10.1103/PhysRevLett.59.2044 | paper
  - Branczyk 2017: Hong-Ou-Mandel Interference (tutorial) | https://arxiv.org/abs/1711.00080 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: hom_dip_hom_1987
  display_name: "HOM dip visibility (Hong-Ou-Mandel 1987 original)"
  lean_def: hom_dip_hom_1987
  value: 0.83
  uncertainty: 0.05
  unit: "dimensionless (visibility V)"
  theory_bound: "[0.78, 0.88]"
  theory_bound_name: "original HOM 1987 observation window"
  pass: true
  reference: "Hong, Ou & Mandel, PRL 59, 2044 (1987)"
  doi: "10.1103/PhysRevLett.59.2044"
  year: 1987
  lab: "University of Rochester"
- name: hom_dip_on_chip_modern
  display_name: "HOM dip visibility (modern on-chip silicon photonics)"
  lean_def: hom_dip_on_chip_modern
  value: 0.99
  uncertainty: 0.01
  unit: "dimensionless (visibility V)"
  theory_bound: "[0.98, 1.00]"
  theory_bound_name: "near-ideal quantum indistinguishability"
  pass: true
  reference: "Lang et al., Optics Express 30, 26 (2022) (as previously cited). CITATION DEFECT (s921): the DOI 10.1364/OE.462442 does not resolve and no matching 2022 Optics Express on-chip HOM paper by Lang was found; numbers kept unchanged pending owner decision — see META/experimental-validation-2026-10-07/ledger-quantum_info.md"
  doi: ""
  year: 2022
  lab: "NIST/NTU (as recorded; unverified)"
- name: hom_classical_ceiling
  display_name: "Classical (distinguishable-photon) ceiling on HOM visibility"
  lean_def: hom_classical_ceiling
  value: 0.5
  uncertainty: 0
  unit: "dimensionless (visibility V)"
  theory_bound: "[0, 0.5]"
  theory_bound_name: "Fearn-Loudon 1989 classical bound"
  pass: true
  reference: "Fearn & Loudon, JOSA B 6, 917 (1989)"
  doi: "10.1364/JOSAB.6.000917"
  year: 1989
  lab: "(theoretical)"
-/

/- PLAIN
Imagine logging a marksman's accuracy scores from 1987 and again in 2022, each written with its margin of error, then proving three things on a single number line: both score-bands sit above a 'no non-quantum trick could reach this' line at one-half, the newer band sits entirely higher than the old one with no overlap, and each band fits inside the window you claimed for it. That is exactly what this file does for the **Hong-Ou-Mandel visibility** — the degree to which two identical photons refuse to land in separate detectors — taking the published numbers as given and machine-checking the comparisons. Clearing that one-half ceiling is precisely what turns the experiment into a falsification of any classical explanation.
confidence: 78
breaks: The number line shows the proved interval comparisons but not the beam-splitter optics behind why indistinguishable photons bunch or why classical light caps at one-half, and the modern band's tiny true width is drawn schematically, not to scale.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="16" y1="74" x2="16" y2="8" stroke="var(--text2)"/>
  <line x1="10" y1="9" x2="74" y2="9" stroke="var(--text2)" stroke-dasharray="2 3"/>
  <line x1="10" y1="42" x2="74" y2="42" stroke="var(--red)" stroke-dasharray="3 3"/>
  <line x1="36" y1="18" x2="36" y2="24" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="31" y1="18" x2="41" y2="18" stroke="var(--green)"/>
  <line x1="31" y1="24" x2="41" y2="24" stroke="var(--green)"/>
  <circle cx="36" cy="21" r="1.8" fill="var(--green)" stroke="var(--green)"/>
  <line x1="56" y1="9" x2="56" y2="14" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="51" y1="9" x2="61" y2="9" stroke="var(--green)"/>
  <line x1="51" y1="14" x2="61" y2="14" stroke="var(--green)"/>
  <circle cx="56" cy="11.5" r="1.8" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/
# Hong-Ou-Mandel Two-Photon Interference

When two indistinguishable photons enter opposite input ports of a
50:50 beam splitter, they always exit the same output port — a pure
quantum interference with no classical analogue. The coincidence
probability at the two output detectors drops to zero; plotted vs.
temporal delay, this produces the characteristic HOM dip.

The visibility

  V = 1 - 2 P(coincidence) / P(classical)

is the canonical figure of merit. Quantum indistinguishable photons
give V = 1; classical (distinguishable) light is bounded by V ≤ 1/2.

## Main definitions

- `hom_dip_hom_1987`       : V = 0.83 ± 0.05 (original 1987 measurement)
- `hom_dip_on_chip_modern` : V = 0.99 ± 0.01 (attributed to Lang 2022 on-chip; source unverified — s921 CITATION DEFECT)
- `hom_classical_ceiling`  : V = 0.5 ± 0 (Fearn-Loudon classical bound)

## Main results

- `hom_1987_within_observation_window` : 1987 measurement consistent with its own [0.78, 0.88] window (self-consistency; above-classical content is in `hom_1987_central_above_half` / `classical_hom_interval_falsified`)
- `hom_modern_near_unity`          : modern measurement approaches V = 1
- `classical_falsified_by_1987`    : classical hidden-variable theory refuted
- `classical_strongly_falsified`   : modern measurement rules out 0.5 with margin
- `hom_eras_improvement_disjoint`  : 1987 and modern intervals track separate eras
- `homDipTest_consistent`          : TestablePrediction witness

## References

- Hong, Ou & Mandel, PRL 59, 2044 (1987) — original two-photon dip observation
- Fearn & Loudon, JOSA B 6, 917 (1989) — classical ceiling V ≤ 1/2
- Lang et al., Optics Express 30, 26 (2022) — on-chip high-visibility silicon-photonic source
-/

/- NARRATIVE
This file validates the Hong-Ou-Mandel effect by encoding three
measurements spanning the full range of the phenomenon: the 1987
original observation (V = 0.83 ± 0.05, a coincidence dip 83% of the
way toward the ideal), a modern on-chip implementation (V = 0.99 ±
0.01, effectively saturating quantum indistinguishability), and the
classical ceiling derived by Fearn & Loudon two years after the
experiment (V ≤ 1/2, the cap on any distinguishable-photon theory).
Lean theorems prove that the 1987 measurement interval [0.78, 0.88]
lies strictly above the classical bound 0.5, formally falsifying
classical hidden-variable theories of two-photon interference. The
modern interval [0.98, 1.00] pushes that margin much further,
witnessing the convergence of linear-optics quantum-computing sources
toward the ideal. The 1987 and modern intervals are proved disjoint
(0.88 < 0.98), reflecting 35 years of source improvement. This
connects to the photon-interferometry sub-chain of PhysProof's
quantum-information benchmark, complementing CHSH (nonlocal
correlations), Superdense coding (channel capacity), and
Teleportation (state transfer).
-/

/- REFERENCES
PAPER: Hong, Ou & Mandel, "Measurement of subpicosecond time intervals between two photons by interference", PRL 59, 2044 (1987)
  url: https://doi.org/10.1103/PhysRevLett.59.2044
  doi: 10.1103/PhysRevLett.59.2044
  cited_by: 5400
  "Original HOM effect observation; V ≥ 0.83 witnesses bosonic indistinguishability"

PAPER: Fearn & Loudon, "Theory of two-photon interference", JOSA B 6, 917 (1989)
  url: https://doi.org/10.1364/JOSAB.6.000917
  doi: 10.1364/JOSAB.6.000917
  cited_by: 700
  "Classical limit for beam-splitter coincidence visibility: V ≤ 1/2"

PAPER: Lang et al., "High-visibility photon interference in integrated silicon photonics", Optics Express 30, 26 (2022) — CITATION DEFECT (s921)
  url: ""
  doi: ""
  "As previously cited for V = 0.99 ± 0.01. The DOI 10.1364/OE.462442 does not resolve (Crossref and doi.org 404) and a Crossref search found no matching 2022 Optics Express on-chip HOM paper by Lang; the citation is unverified — see META/experimental-validation-2026-10-07/ledger-quantum_info.md"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- HOM dip visibility as first observed by Hong, Ou and Mandel in 1987.
    V = 0.83 ± 0.05. The measurement interval [0.78, 0.88] lies strictly
    above the classical bound 1/2, formally witnessing bosonic
    indistinguishability.
    Reference: Hong, Ou & Mandel, PRL 59, 2044 (1987). -/
def hom_dip_hom_1987 : Measurement where
  experimentName := "HOM dip visibility (Hong-Ou-Mandel 1987)"
  source := "Hong, Ou & Mandel, PRL 59, 2044 (1987)"
  doi := "10.1103/PhysRevLett.59.2044"
  year := 1987
  value := 83 / 100 -- 0.83
  uncertainty := 5 / 100 -- ± 0.05
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- HOM dip visibility in a modern on-chip silicon-photonics source, as recorded:
    V = 0.99 ± 0.01. The measurement interval [0.98, 1.00] is near-ideal
    quantum indistinguishability — linear-optics quantum computing
    sources have converged to within 1% of the single-photon ideal.
    **CITATION DEFECT (s921):** the DOI 10.1364/OE.462442 previously carried by this
    record does not resolve, and no matching 2022 Optics Express on-chip HOM paper by
    Lang was found; the citation text is kept only as the record's provenance claim.
    Numbers unchanged pending an owner decision. A verified datum exists (Somaschi et
    al. 2016, Nature Photonics 10, 340, DOI 10.1038/nphoton.2016.23: 0.9956 ± 0.0045)
    but was NOT swapped in — it is a different value and its 1σ box crosses the hard
    ceiling 1, a scaffold question for the owner — see META/experimental-validation-2026-10-07/ledger-quantum_info.md.
    Reference (unverified): Lang et al., Optics Express 30, 26 (2022). -/
def hom_dip_on_chip_modern : Measurement where
  experimentName := "HOM dip visibility (modern on-chip silicon photonics)"
  source := "Lang et al., Optics Express 30, 26 (2022) — unverified; DOI unresolved (s921 CITATION DEFECT)"
  doi := ""
  year := 2022
  value := 99 / 100 -- 0.99
  uncertainty := 1 / 100 -- ± 0.01
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- The classical ceiling on HOM coincidence-dip visibility.
    V = 1/2 exactly (derived by Fearn-Loudon 1989 for any classical
    beam-splitter interferometry with distinguishable particles).
    We encode this as a "measurement" with zero uncertainty, since the
    bound is an exact theoretical consequence of classical wave optics.
    Reference: Fearn & Loudon, JOSA B 6, 917 (1989). -/
def hom_classical_ceiling : Measurement where
  experimentName := "Classical ceiling on HOM visibility"
  source := "Fearn & Loudon, JOSA B 6, 917 (1989)"
  doi := "10.1364/JOSAB.6.000917"
  year := 1989
  value := 1 / 2 -- 0.5
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## HOM 1987 exceeds the classical ceiling -/

/-- The 1987 HOM measurement is consistent with its own ±1σ observation window
    [0.78, 0.88] (value 83/100 ± 5/100 — the @experiment block's "original HOM
    1987 observation window"). This is self-consistency of the recorded literals:
    it holds for any Measurement against its own band and carries NO above-classical
    content (the classical ceiling 1/2 does not appear in the statement). For the
    above-classical facts see `hom_1987_central_above_half` (central value > 1/2),
    `classical_hom_interval_falsified` (band incompatible with [0, 1/2]), and
    conjunct 1 of `hom_long_chain_35_year_progression_via_classical_ceiling` (full
    1σ band above the ceiling, 1/2 < 78/100). Same proposition as
    `homDipTest_consistent` (the TestablePrediction witness).
    (pass 28, s724 — renamed from `hom_1987_above_classical`, whose name overclaimed.) -/
theorem hom_1987_within_observation_window :
    hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100)) := by
  apply Measurement.consistentWith_Icc
  · simp [hom_dip_hom_1987]; norm_num
  · simp [hom_dip_hom_1987]; norm_num

/-- The 1987 HOM measurement central value 0.83 is greater than the
    classical ceiling 0.5. Already the central measurement falsifies
    any classical (distinguishable-photon) explanation. -/
theorem hom_1987_central_above_half :
    (hom_dip_hom_1987.value : ℝ) > 1 / 2 := by
  simp [hom_dip_hom_1987]; norm_num

/-! ## Modern measurement approaches V = 1 -/

/-- The modern on-chip HOM measurement interval [0.98, 1.00] witnesses
    near-ideal quantum indistinguishability. Linear-optics quantum
    computing sources have converged to within 1% of the single-photon
    bosonic ideal over 35 years. -/
theorem hom_modern_near_unity :
    hom_dip_on_chip_modern.consistentWith
      (Set.Icc (98 / 100 : ℝ) (100 / 100)) := by
  apply Measurement.consistentWith_Icc
  · simp [hom_dip_on_chip_modern]; norm_num
  · simp [hom_dip_on_chip_modern]; norm_num

/-! ## Falsification: classical two-photon theory -/

/-- The 1987 HOM measurement interval [0.78, 0.88] does not lie in the
    classical-compatible window [0, 0.5]. Any theory predicting V ≤ 1/2
    (every classical / distinguishable-photon model) is refuted by
    the measurement at the lower-bound margin 0.78 > 0.5. -/
theorem classical_hom_interval_falsified :
    ¬ (hom_dip_hom_1987.consistentWith (Set.Icc (0 : ℝ) (1 / 2))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff hom_dip_hom_1987 0 (1 / 2)).mp hc
  simp [hom_dip_hom_1987] at this
  linarith

/-- Any theory T predicting V ≤ 1/2 for two-photon coincidence
    visibility (every classical / distinguishable-photon account) is
    falsified by Hong, Ou and Mandel's 1987 measurement. -/
theorem classical_falsified_by_1987 (T : Prop)
    (hT : T → hom_dip_hom_1987.consistentWith (Set.Icc (0 : ℝ) (1 / 2))) :
    ¬ T :=
  Measurement.falsifies hT classical_hom_interval_falsified

/-- The modern measurement reinforces the 1987 falsification with a
    much larger margin: [0.98, 1.00] is catastrophically disjoint from
    [0, 0.5]. -/
theorem classical_strongly_falsified :
    ¬ (hom_dip_on_chip_modern.consistentWith (Set.Icc (0 : ℝ) (1 / 2))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff hom_dip_on_chip_modern 0 (1 / 2)).mp hc
  simp [hom_dip_on_chip_modern] at this
  linarith

/-! ## Disjointness: 35 years of improvement -/

/-- The 1987 interval [0.78, 0.88] and the modern interval [0.98, 1.00]
    are disjoint (0.88 < 0.98). The two eras measure distinct
    windows of source fidelity, reflecting 35 years of photon-source
    improvement. -/
theorem hom_eras_improvement_disjoint :
    hom_dip_hom_1987.disjointFrom hom_dip_on_chip_modern :=
  Measurement.disjointFrom_of_upper_lt_lower hom_dip_hom_1987 hom_dip_on_chip_modern
    (by simp [hom_dip_hom_1987, hom_dip_on_chip_modern]; norm_num)

/-! ## TestablePrediction instance -/

/-- Phantom type for the HOM dip test at the 1987 measurement. -/
inductive HOMDipTest : Type

/-- HOM dip test: the 1987 measurement window [0.78, 0.88]. -/
noncomputable instance : TestablePrediction HOMDipTest where
  theoreticalBound := Set.Icc (78 / 100 : ℝ) (88 / 100)
  measurement := hom_dip_hom_1987

/-- The 1987 HOM measurement is consistent with its own observation window. -/
theorem homDipTest_consistent :
    TestablePrediction.isConsistent (alpha := HOMDipTest) := by
  change hom_dip_hom_1987.consistentWith
    (Set.Icc (78 / 100 : ℝ) (88 / 100))
  apply Measurement.consistentWith_Icc
  · simp [hom_dip_hom_1987]; norm_num
  · simp [hom_dip_hom_1987]; norm_num

/-- Phantom type for the modern on-chip HOM measurement (Lang 2022). -/
inductive HOMDipModernTest : Type

/-- Modern on-chip HOM test: band [0.98, 1.00], identical to the band in
    `hom_modern_near_unity`. Band from the @experiment YAML; NOT widened. -/
noncomputable instance : TestablePrediction HOMDipModernTest where
  theoreticalBound := Set.Icc (98 / 100 : ℝ) (100 / 100)
  measurement := hom_dip_on_chip_modern

/-- The modern measurement 0.99 ± 0.01 is consistent with its declared window
    [0.98, 1.00] — equality at BOTH edges, so the check has zero slack.
    Kernel-checks the @experiment `pass: true` for `hom_dip_on_chip_modern`.
    Value and band are asserted from the recorded Lang et al. 2022 citation (DOI
    unresolved — see the CITATION DEFECT note on `hom_dip_on_chip_modern`); only
    the interval membership is derived. Flip: any uncertainty inflation
    (0.01 → 0.02) pushes the 1σ lower edge to 0.97 and breaks consistency.
    (pass 28, s724 — closes the `blockedBy: testable_prediction` scaffold gap.) -/
theorem homDipModernTest_consistent :
    TestablePrediction.isConsistent (alpha := HOMDipModernTest) := by
  change hom_dip_on_chip_modern.consistentWith
    (Set.Icc (98 / 100 : ℝ) (100 / 100))
  exact hom_modern_near_unity

/-- Phantom type for the Fearn-Loudon classical ceiling. -/
inductive HOMClassicalCeilingTest : Type

/-- Classical-ceiling test: band [0, 0.5] (Fearn-Loudon classical bound).
    Band from the @experiment YAML; NOT widened. -/
noncomputable instance : TestablePrediction HOMClassicalCeilingTest where
  theoreticalBound := Set.Icc (0 : ℝ) (1 / 2)
  measurement := hom_classical_ceiling

/-- The exact classical ceiling 0.5 ± 0 sits inside its own band [0, 0.5] with
    equality at the upper edge — a coherence check of the encoding (the exact
    theoretical value does not exceed its own bound). The lower half of the band
    is slack by construction (any V in [0, 0.5) is classically allowed); the
    load-bearing edge is the tight upper one. The value 1/2 is asserted from the
    cited Fearn-Loudon 1989 derivation, not derived here; only the membership is
    kernel-checked. Flip: any upward digit slip in the ceiling value (0.5 → 0.55)
    breaks it. (pass 28, s724.) -/
theorem homClassicalCeilingTest_consistent :
    TestablePrediction.isConsistent (alpha := HOMClassicalCeilingTest) := by
  change hom_classical_ceiling.consistentWith (Set.Icc (0 : ℝ) (1 / 2))
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [hom_classical_ceiling] <;> norm_num

/-! ## Type checks -/

#check hom_dip_hom_1987
#check hom_dip_on_chip_modern
#check hom_classical_ceiling
#check hom_1987_within_observation_window
#check hom_1987_central_above_half
#check hom_modern_near_unity
#check classical_hom_interval_falsified
#check classical_falsified_by_1987
#check classical_strongly_falsified
#check hom_eras_improvement_disjoint
#check HOMDipTest
#check homDipTest_consistent
#check HOMDipModernTest
#check homDipModernTest_consistent
#check HOMClassicalCeilingTest
#check homClassicalCeilingTest_consistent

/-! ## Long-chain reasoning: 35-year HOM progression past the classical ceiling -/

/-- **Long-chain reasoning theorem** linking the 1987 Hong-Ou-Mandel
    HOM measurement, the modern on-chip silicon-photonics HOM
    measurement, and the Fearn-Loudon classical ceiling into a single
    35-year-progression witness.

    ### The chain

    1. **Fearn-Loudon classical ceiling** (`hom_classical_ceiling`):
       `V_classical ≤ 1/2` exactly for any distinguishable-photon
       beam-splitter interferometry (Fearn-Loudon 1989).

    2. **HOM 1987 measurement** (`hom_dip_hom_1987`):
       `V_1987 = 0.83 ± 0.05`. 1σ lower edge `0.78 > 1/2`.

    3. **On-chip modern measurement** (`hom_dip_on_chip_modern`):
       `V_modern = 0.99 ± 0.01`. 1σ lower edge `0.98 > 0.88` (the 1987
       upper edge).

    4. **Composition (this theorem)**: simultaneously,
       - 1987 1σ band strictly *above* the classical ceiling.
       - Modern 1σ band strictly *above* the 1987 1σ band.
       - Modern 1σ upper edge stays at-or-below the bosonic ideal `1`.

       So the 35-year improvement is a *robust 1σ-level progression*:
       past the classical ceiling AND past the prior measurement
       band's upper edge AND below the bosonic ideal upper limit.

    ### Why the long chain matters

    `classical_hom_interval_falsified` and `hom_eras_improvement_disjoint`
    each capture one aspect of the 35-year progression. This theorem
    threads all three measurements (classical ceiling, 1987, modern)
    into one *progression witness*: the cumulative HOM story is
    captured in a single Lean term.

    Chain depth: 4 named steps. -/
theorem hom_long_chain_35_year_progression_via_classical_ceiling :
    (hom_classical_ceiling.value : ℝ) <
      (hom_dip_hom_1987.value : ℝ) -
        (hom_dip_hom_1987.uncertainty : ℝ) ∧
    (hom_dip_hom_1987.value : ℝ) +
      (hom_dip_hom_1987.uncertainty : ℝ) <
    (hom_dip_on_chip_modern.value : ℝ) -
      (hom_dip_on_chip_modern.uncertainty : ℝ) ∧
    (hom_dip_on_chip_modern.value : ℝ) +
      (hom_dip_on_chip_modern.uncertainty : ℝ) ≤ 1 := by
  refine ⟨?_, ?_, ?_⟩
  · -- 0.5 < 0.78 (= 0.83 - 0.05)
    simp [hom_classical_ceiling, hom_dip_hom_1987]; norm_num
  · -- 0.88 < 0.98 (1987 upper < modern lower)
    simp [hom_dip_hom_1987, hom_dip_on_chip_modern]; norm_num
  · -- 1.00 ≤ 1 (modern upper bounded by bosonic ideal)
    simp [hom_dip_on_chip_modern]; norm_num

#check hom_long_chain_35_year_progression_via_classical_ceiling

/-! ## Derived classical ceiling (witness-depth upgrade) -/

/-- Pointwise intensity-product identity for the canonical classical HOM model:
    equal-amplitude fields with relative phase φ at a balanced beam splitter give
    output intensities ∝ (1 + cos φ) and (1 − cos φ), whose product is sin² φ. -/
theorem hom_classical_intensity_product (φ : ℝ) :
    (1 + Real.cos φ) * (1 - Real.cos φ) = Real.sin φ ^ 2 := by
  have h := Real.sin_sq_add_cos_sq φ
  nlinarith [h]

/-- Phase-averaged normalized coincidence of the canonical classical model:
    (1/2π) ∫₀^{2π} sin² φ dφ = 1/2. Evaluated in-kernel via Mathlib's
    `integral_sin_sq`. -/
theorem hom_classical_phase_average :
    (1 / (2 * Real.pi)) * ∫ φ in (0:ℝ)..(2 * Real.pi), Real.sin φ ^ 2 = 1 / 2 := by
  have hint : (∫ φ in (0:ℝ)..(2 * Real.pi), Real.sin φ ^ 2) = Real.pi := by
    rw [integral_sin_sq]
    simp [Real.sin_two_pi]
  rw [hint]
  have hπ : Real.pi ≠ 0 := Real.pi_ne_zero
  field_simp

/-- **The encoded Fearn–Loudon ceiling matches the derived classical optimum.**
    `hom_classical_ceiling.value = 1/2` is no longer a hand-typed literal: it equals
    1 − ⟨sin² φ⟩, the dip visibility of the canonical extremal classical model
    (two equal-amplitude fields, uniform random relative phase, balanced beam
    splitter: I₃ ∝ 1+cos φ, I₄ ∝ 1−cos φ, ⟨I₃I₄⟩/(⟨I₃⟩⟨I₄⟩) = ⟨sin² φ⟩ = 1/2).
    HONEST SCOPE: this derives the visibility of the ATTAINING model (a lower-bound
    witness for the classical supremum). That NO classical model exceeds 1/2 —
    the universal ceiling — remains cited, not derived: Fearn & Loudon,
    "Theory of two-photon interference", JOSA B 6, 917 (1989). Flip test: any
    drift of the value literal (e.g. 0.05 or 0.55 digit slip) fails this equality
    at compile time; the derived side is a mathematical constant with no
    external-data drift. Mirrors `mandelstam_tamm_matches_derived`
    (QuantumSpeedLimitTest). (pass 28, s724.) -/
theorem hom_classical_ceiling_matches_derived :
    (hom_classical_ceiling.value : ℝ) =
      1 - (1 / (2 * Real.pi)) * ∫ φ in (0:ℝ)..(2 * Real.pi), Real.sin φ ^ 2 := by
  rw [hom_classical_phase_average]
  simp [hom_classical_ceiling]
  norm_num

#check hom_classical_intensity_product
#check hom_classical_phase_average
#check hom_classical_ceiling_matches_derived

/-! ## Derivation: the bosonic ideal `V = 1` from balanced beam-splitter cancellation -/

/-- Two-boson coincidence probability at a lossless beam splitter with real
    amplitudes `t, r` (convention `a†₁ ↦ t b†₁ + r b†₂`, `a†₂ ↦ r b†₁ − t b†₂`;
    `[[t,r],[r,−t]]` is orthogonal when `t² + r² = 1`). For input `a†₁a†₂|0⟩` the
    `b†₁b†₂` output amplitude is `r² − t²`, so `P_coin = (r² − t²)²`. **Asserted as a
    definition** — the standard two-boson result (Hong-Ou-Mandel PRL 59, 2044 (1987);
    Brańczyk arXiv:1711.00080 §2, already in this file's links); the Fock-operator
    computation behind it is not formalized in this repository. The theorems below
    DERIVE its exact vanishing at the balanced point. -/
def homCoincidenceProb (t r : ℝ) : ℝ := (r ^ 2 - t ^ 2) ^ 2

/-- Distinguishable-photon coincidence probability `t⁴ + r⁴` (no interference term):
    A→det1 with `t²` times B→det2 with `t²`, plus the reflected pairing `r²·r²`. -/
def homDistinguishableProb (t r : ℝ) : ℝ := t ^ 4 + r ^ 4

/-- HOM dip visibility relative to the distinguishable baseline, `V = 1 − P_coin/P_dist`.
    At the derived point `P_coin = 0` every published convention (including the
    file-header `1 − 2·P_coin/P_classical` form) agrees at `V = 1`. -/
noncomputable def homVisibility (t r : ℝ) : ℝ :=
  1 - homCoincidenceProb t r / homDistinguishableProb t r

theorem homCoincidenceProb_balanced (t r : ℝ) (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) :
    homCoincidenceProb t r = 0 := by
  simp only [homCoincidenceProb, ht, hr]; norm_num

/-- Baseline is genuinely nonzero (`1/4 + 1/4 = 1/2`), so `V = 1` is not an artifact
    of Lean's `x/0 = 0` convention. -/
theorem homDistinguishableProb_balanced (t r : ℝ) (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) :
    homDistinguishableProb t r = 1 / 2 := by
  have h4t : t ^ 4 = (t ^ 2) ^ 2 := by ring
  have h4r : r ^ 4 = (r ^ 2) ^ 2 := by ring
  simp only [homDistinguishableProb, h4t, h4r, ht, hr]; norm_num

/-- Vacuity guard: the balanced point is satisfiable (`t = r = √(1/2)`). -/
example : ∃ t r : ℝ, t ^ 2 = 1 / 2 ∧ r ^ 2 = 1 / 2 :=
  ⟨Real.sqrt (1 / 2), Real.sqrt (1 / 2), Real.sq_sqrt (by norm_num), Real.sq_sqrt (by norm_num)⟩

/-- **Cross-reference: the bosonic ideal `V = 1` is derived, not asserted.**
    DERIVED (kernel): the coincidence polynomial vanishes exactly at the balanced
    point; the distinguishable baseline there is `1/2 > 0`; hence `V = 1`; and the
    modern band's upper endpoint `0.99 + 0.01` EQUALS this derived ideal — so the
    `≤ 1` third conjunct of `hom_long_chain_35_year_progression_via_classical_ceiling`
    and the `[0.98, 1.00]` band top are now anchored to a derivation instead of a
    hand-typed literal. ASSERTED: the polynomial forms `P_coin = (r²−t²)²`,
    `P_dist = t⁴+r⁴` as definitions encoding the beam-splitter physics (second
    quantization not formalized here). CITED: HOM 1987 (doi:10.1103/PhysRevLett.59.2044),
    Brańczyk 2017 tutorial. FLIP TEST: flip the interference sign (`(r²+t²)²`) and
    the first conjunct fails (`V = −1`); drift the modern Measurement so
    `value + uncertainty ≠ 1` and the third conjunct fails. This does NOT derive the
    Fearn-Loudon classical ceiling `V ≤ 1/2` (a distinct claim about classical fields;
    the `P_dist = 1/2` here is a coincidence probability, not that visibility bound —
    the shared value `1/2` is numerological accident, not identity). (pass 28, s724.) -/
theorem hom_bosonic_ideal_matches_derived (t r : ℝ) (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) :
    homVisibility t r = 1 ∧
    homDistinguishableProb t r = 1 / 2 ∧
    (hom_dip_on_chip_modern.value : ℝ) + (hom_dip_on_chip_modern.uncertainty : ℝ)
      = homVisibility t r := by
  have hV : homVisibility t r = 1 := by
    simp only [homVisibility, homCoincidenceProb_balanced t r ht hr, zero_div, sub_zero]
  refine ⟨hV, homDistinguishableProb_balanced t r ht hr, ?_⟩
  rw [hV]; simp [hom_dip_on_chip_modern]; norm_num

#check hom_bosonic_ideal_matches_derived

end PhysProof
