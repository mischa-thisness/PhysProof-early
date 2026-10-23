/- @dashboard
id: hom_dip_test
label: Hong-Ou-Mandel Two-Photon Interference
domain: quantum_info
phase: 10
difficulty: easy
blocks: digital_physics
blockedBy: measurement, consistency, testable_prediction, falsifiability, hong_ou_mandel, classical_hom_phase_bound
desc: Hong-Ou-Mandel dip visibility — the canonical two-photon bunching experiment that witnesses bosonic indistinguishability
relevance: Connects unchanged HOM visibility records to bosonic state evolution and a derived classical comparison bound. A balanced unitary splitter gives zero identical-boson coincidence and a nonzero distinguishable baseline. Finite classical pulse mixtures obey the one-half visibility ceiling under explicit conditional phase moments; first-order incoherence alone does not suffice. Experimental provenance, phase calibration and detector identification remain external obligations.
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
  display_name: "Classical field HOM visibility ceiling (conditional phase model)"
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
Two routes can put one photon in each detector: both transmit, or both reflect. For identical photons these routes carry opposite amplitudes that cancel at a balanced splitter. A checked unitary matrix now derives that cancellation and its nonzero distinguishable-photon baseline. The retained number-line checks compare the recorded visibility intervals with the specified bands. A polarization model explains intermediate visibility as squared state overlap; it does not infer that overlap from apparatus data or repair the modern record's citation defect.
confidence: 87
breaks: The route analogy represents complex amplitudes, not hidden photon trajectories. The proof covers a finite lossless model and ideal detection. The classical bound requires conditional effective-phase moments; it is not universal over classical fields. The records' apparatus provenance remains separate.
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
bosonic interference in the ideal quantum model. The coincidence
probability at the two output detectors drops to zero; plotted vs.
temporal delay, this produces the characteristic HOM dip.

The visibility

  V = 1 - P(coincidence) / P(distinguishable)

is the convention used by the formal definitions. The normalized bosonic input
gives V = 1 at balanced splitting; orthogonal internal labels give V = 0.
The separate classical-field ceiling V ≤ 1/2 is derived below for finite pulse
mixtures with conditional effective-phase moments. It is not universal over
classical fields, and is not the distinguishable-photon coincidence probability.

## Main definitions

- `hom_dip_hom_1987`       : V = 0.83 ± 0.05 (original 1987 measurement)
- `hom_dip_on_chip_modern` : V = 0.99 ± 0.01 (attributed to Lang 2022 on-chip; source unverified — s921 CITATION DEFECT)
- `hom_classical_ceiling`  : V = 0.5 ± 0 (Fearn-Loudon classical bound)

## Main results

- `hom_1987_within_observation_window` : 1987 measurement consistent with its own [0.78, 0.88] window (self-consistency; above-classical content is in `hom_1987_central_above_half` / `classical_hom_interval_falsified`)
- `hom_modern_near_unity`          : modern measurement approaches V = 1
- `classical_falsified_by_1987`    : a theory implying the stated interval band is refuted by the encoded record
- `classical_strongly_falsified`   : modern measurement rules out 0.5 with margin
- `hom_eras_improvement_disjoint`  : 1987 and modern intervals track separate eras
- `homDipTest_consistent`          : TestablePrediction witness

## References

- Hong, Ou & Mandel, PRL 59, 2044 (1987) — original two-photon dip observation
- Fearn & Loudon, JOSA B 6, 917 (1989) — classical ceiling V ≤ 1/2
- Lang et al., Optics Express 30, 26 (2022) — recorded attribution, citation unverified
-/

/- NARRATIVE
The unchanged records store visibility 0.83 ± 0.05 for the original HOM experiment,
0.99 ± 0.01 for a modern attribution with an unresolved citation defect, and the
cited classical-field ceiling 0.5. Their interval-containment and exclusion
statements remain arithmetic claims about those encoded inputs. The new
HongOuMandel module derives the quantum coincidence polynomial from an explicit
unitary beam splitter acting on normalized symmetric complex amplitudes. It
also derives the distinguishable baseline and, with internal polarization,
visibility equal to the squared overlap of the two polarizations. A balanced
witness attains zero coincidence; unbalanced splitting and reversed exchange
parity are falsifying controls. The classical finite-mixture bound is now derived
under conditional phase moments, with explicit controls exceeding one half when
those conditions are relaxed. A universal classical-field ceiling of one half is
false. Loss, detector response, continuous spectra, source authentication and
identification of apparatus with the formal models remain separate obligations.
-/

/- REFERENCES
PAPER: Hong, Ou & Mandel, "Measurement of subpicosecond time intervals between two photons by interference", PRL 59, 2044 (1987)
  url: https://doi.org/10.1103/PhysRevLett.59.2044
  doi: 10.1103/PhysRevLett.59.2044
  cited_by: 5400
  "Original HOM effect observation; extraction of the encoded 0.83 ± 0.05 remains unresolved"

PAPER: Fearn & Loudon, "Theory of two-photon interference", JOSA B 6, 917 (1989)
  url: https://doi.org/10.1364/JOSAB.6.000917
  doi: 10.1364/JOSAB.6.000917
  cited_by: 700
  "Classical limit for beam-splitter coincidence visibility: V ≤ 1/2"

PAPER: Lang et al., "High-visibility photon interference in integrated silicon photonics", Optics Express 30, 26 (2022) — CITATION DEFECT (s921)
  "As previously cited for V = 0.99 ± 0.01. The DOI 10.1364/OE.462442 does not resolve (Crossref and doi.org 404) and a Crossref search found no matching 2022 Optics Express on-chip HOM paper by Lang; the citation is unverified — see META/experimental-validation-2026-10-07/ledger-quantum_info.md"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import PhysProof.Physics.Quantum.HongOuMandel
import PhysProof.Physics.Quantum.ClassicalHOM

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

open Quantum.HongOuMandel

/-! ## Experimental data -/

/-- Stored visibility attributed to Hong, Ou and Mandel in 1987.
    V = 0.83 ± 0.05; extraction of this precise value and uncertainty remains
    unresolved. Its encoded interval [0.78, 0.88] lies strictly above the
    conditional classical bound 1/2. Physical exclusion additionally requires
    source authentication and calibration of the comparison model's premises.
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
    V = 0.99 ± 0.01. The encoded interval [0.98, 1.00] is near the ideal
    value one; its arithmetic properties do not authenticate an experiment.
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

/-- The stored theoretical reference value for classical HOM visibility.
    The finite classical-field model below obeys V ≤ 1/2 under explicit
    conditional phase moments. This is not a bound over all classical fields
    or a distinguishable-photon probability. The legacy Measurement encoding
    has zero uncertainty; it is a theoretical reference, not an observation.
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

/-- The stored 1987 central value 0.83 is greater than 0.5. This arithmetic
    fact alone neither authenticates the datum nor excludes classical models
    outside the conditional phase class proved below. -/
theorem hom_1987_central_above_half :
    (hom_dip_hom_1987.value : ℝ) > 1 / 2 := by
  simp [hom_dip_hom_1987]; norm_num

/-! ## Modern measurement approaches V = 1 -/

/-- The modern record's encoded interval [0.98, 1.00] is consistent with
    that same band. The citation defect prevents reading this arithmetic
    self-consistency check as authenticated experimental evidence. -/
theorem hom_modern_near_unity :
    hom_dip_on_chip_modern.consistentWith
      (Set.Icc (98 / 100 : ℝ) (100 / 100)) := by
  apply Measurement.consistentWith_Icc
  · simp [hom_dip_on_chip_modern]; norm_num
  · simp [hom_dip_on_chip_modern]; norm_num

/-! ## Encoded interval exclusion for the conditional classical comparison band -/

/-- The stored 1987 interval [0.78, 0.88] does not lie in [0, 0.5].
    This is exact arithmetic on an encoded record. The one-half comparison
    applies to the phase-conditioned classical model below, not all classical
    fields. The source extraction for 0.83 ± 0.05 remains unresolved. -/
theorem classical_hom_interval_falsified :
    ¬ (hom_dip_hom_1987.consistentWith (Set.Icc (0 : ℝ) (1 / 2))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff hom_dip_hom_1987 0 (1 / 2)).mp hc
  simp [hom_dip_hom_1987] at this
  linarith

/-- Logical exclusion of any proposition implying containment of the stored
    interval in [0, 1/2]. The implication is an explicit hypothesis; this does
    not establish its applicability to all classical fields or authenticate
    the stored observation. -/
theorem classical_falsified_by_1987 (T : Prop)
    (hT : T → hom_dip_hom_1987.consistentWith (Set.Icc (0 : ℝ) (1 / 2))) :
    ¬ T :=
  Measurement.falsifies hT classical_hom_interval_falsified

/-- The modern record's encoded band [0.98, 1.00] is disjoint from [0, 0.5].
    This interval calculation does not repair its unresolved citation. -/
theorem classical_strongly_falsified :
    ¬ (hom_dip_on_chip_modern.consistentWith (Set.Icc (0 : ℝ) (1 / 2))) := by
  intro hc
  have := (Measurement.consistentWith_Icc_iff hom_dip_on_chip_modern 0 (1 / 2)).mp hc
  simp [hom_dip_on_chip_modern] at this
  linarith

/-! ## Disjointness: 35 years of improvement -/

/-- The encoded 1987 interval [0.78, 0.88] and modern interval [0.98, 1.00]
    are disjoint (0.88 < 0.98). Establishing experimental progress additionally
    requires authenticating both records and their comparison protocol. -/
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
    is slack by construction; the upper edge is the numerical check. This theorem
    checks only membership. The finite-mixture upper bound and an attaining
    example are separately derived in ClassicalHOM under explicit premises.
    Flip: any upward digit slip in the ceiling value (0.5 → 0.55) breaks this
    membership. (Original membership check: pass 28, s724.) -/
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
       the encoded value is 1/2. Its applicability to finite classical pulse
       mixtures requires the conditional phase assumptions proved below.

    2. **HOM 1987 measurement** (`hom_dip_hom_1987`):
       `V_1987 = 0.83 ± 0.05`. 1σ lower edge `0.78 > 1/2`.

    3. **On-chip modern measurement** (`hom_dip_on_chip_modern`):
       `V_modern = 0.99 ± 0.01`. 1σ lower edge `0.98 > 0.88` (the 1987
       upper edge).

    4. **Composition (this theorem)**: simultaneously,
       - 1987 1σ band strictly *above* the classical ceiling.
       - Modern 1σ band strictly *above* the 1987 1σ band.
       - Modern 1σ upper edge stays at-or-below the bosonic ideal `1`.

       These are exact inequalities between the encoded bands. They do not
       authenticate the quoted uncertainties, establish confidence coverage,
       or calibrate either experimental apparatus.

    ### Why the long chain matters

    `classical_hom_interval_falsified` and `hom_eras_improvement_disjoint`
    each capture one inequality between records. This theorem combines the
    theoretical reference and the two recorded observations into one term.
    The 1987 extraction and modern citation defects remain unresolved.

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
    The stored literal `hom_classical_ceiling.value = 1/2` equals
    1 − ⟨sin² φ⟩, the dip visibility of the canonical extremal classical model
    (two equal-amplitude fields, uniform random relative phase, balanced beam
    splitter: I₃ ∝ 1+cos φ, I₄ ∝ 1−cos φ, ⟨I₃I₄⟩/(⟨I₃⟩⟨I₄⟩) = ⟨sin² φ⟩ = 1/2).
    HONEST SCOPE: this derives the visibility of an attaining model. The finite
    mixture upper bound is now proved in `ClassicalHOM.Mixture.visibility_bounds`
    under explicit conditional effective-phase moments. There is no universal
    upper bound of 1/2 over all classical phase laws: the two-phase control in
    that module reaches 1. Flip test: any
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

/-- Legacy scalar interface for the bosonic coincidence probability. Its value is
    now proved equal to the Born coincidence of an explicitly transformed,
    normalized symmetric two-photon state in `homCoincidenceProb_matches_state_derived`.
    The real convention is `[[t,r],[r,-t]]`, unitary when `t²+r²=1`.
    This finite symmetric-sector calculation does not construct the full Fock space. -/
def homCoincidenceProb (t r : ℝ) : ℝ := (r ^ 2 - t ^ 2) ^ 2

/-- Distinguishable-photon coincidence probability `t⁴ + r⁴` (no interference term):
    A→det1 with `t²` times B→det2 with `t²`, plus the reflected pairing `r²·r²`. -/
def homDistinguishableProb (t r : ℝ) : ℝ := t ^ 4 + r ^ 4

/-- HOM dip visibility relative to the distinguishable baseline, `V = 1 − P_coin/P_dist`.
    The denominator at balanced splitting is derived as `1/2`, hence nonzero. -/
noncomputable def homVisibility (t r : ℝ) : ℝ :=
  1 - homCoincidenceProb t r / homDistinguishableProb t r

/-- The legacy scalar value equals the Born probability of a normalized symmetric input. -/
theorem homCoincidenceProb_matches_state_derived (t r s : ℝ) (hs : 2 * s ^ 2 = 1) :
    homCoincidenceProb t r = coincidence (evolve t r (bosonInput s)) :=
  (boson_coincidence t r s hs).symm

/-- The distinguishable scalar baseline is independently derived by matrix evolution. -/
theorem homDistinguishableProb_matches_state_derived (t r : ℝ) :
    homDistinguishableProb t r = coincidence (evolve t r distinguishableInput) :=
  (distinguishable_coincidence t r).symm

theorem homCoincidenceProb_balanced (t r : ℝ) (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) :
    homCoincidenceProb t r = 0 := by
  have hs : 2 * balancedAmplitude ^ 2 = 1 := by rw [balancedAmplitude_sq]; norm_num
  rw [homCoincidenceProb_matches_state_derived t r balancedAmplitude hs]
  exact (balanced_coincidence t r balancedAmplitude ht hr hs).1

/-- Baseline is genuinely nonzero (`1/4 + 1/4 = 1/2`), so `V = 1` is not an artifact
    of Lean's `x/0 = 0` convention. -/
theorem homDistinguishableProb_balanced (t r : ℝ) (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) :
    homDistinguishableProb t r = 1 / 2 := by
  have hs : 2 * balancedAmplitude ^ 2 = 1 := by rw [balancedAmplitude_sq]; norm_num
  rw [homDistinguishableProb_matches_state_derived]
  exact (balanced_coincidence t r balancedAmplitude ht hr hs).2

/-- Vacuity guard: the balanced point is satisfiable (`t = r = √(1/2)`). -/
example : ∃ t r : ℝ, t ^ 2 = 1 / 2 ∧ r ^ 2 = 1 / 2 :=
  ⟨Real.sqrt (1 / 2), Real.sqrt (1 / 2), Real.sq_sqrt (by norm_num), Real.sq_sqrt (by norm_num)⟩

/-- **The bosonic ideal `V = 1` follows from unitary two-photon evolution.**
    The original statement and all measurement values/bands are preserved. Its
    polynomial interfaces are connected to actual Born probabilities above:
    the normalized symmetric state gives zero coincidence, and the distinguishable
    input gives the nonzero `1/2` baseline. The modern interval's top equals this
    ideal by arithmetic, without authenticating that citation-defective record.
    This does not derive a universal classical-field visibility ceiling, detector
    behavior, losses or a continuous spectral/temporal dip profile. -/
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

/-- The continuous overlap model gives a derived visibility for normalized polarization states.
The recorded experimental visibilities are not premises and are not fitted by this theorem. -/
theorem hom_polarization_visibility_matches_derived (a b : ℂ)
    (hab : Complex.normSq a + Complex.normSq b = 1) :
    1 - polarizedCoincidence (evolvePolarized balancedAmplitude balancedAmplitude
      (polarizedInput balancedAmplitude a b)) /
      homDistinguishableProb balancedAmplitude balancedAmplitude = Complex.normSq a := by
  rw [homDistinguishableProb_matches_state_derived]
  apply polarized_visibility <;> try exact balancedAmplitude_sq
  · rw [balancedAmplitude_sq]; norm_num
  · exact hab

#check homCoincidenceProb_matches_state_derived
#check homDistinguishableProb_matches_state_derived
#check hom_polarization_visibility_matches_derived

/-! ## Derived classical model class and the unchanged observation intervals

The following implications consume a derived ceiling, not the ceiling as a
hypothesis. They exclude that model's predicted visibility from the stored
intervals. They do not prove the intervals contain a true physical value, settle
the unresolved 1987 extraction or modern citation, or calibrate phase/overlap
and detector response. In particular the classical-ceiling record is a theory
reference, not an independent experiment. All existing data and theorem types
are preserved.
-/

/-- Every admissible finite randomized mixture predicts within the encoded
    classical comparison band. Phase conditions and positive baseline are explicit. -/
theorem hom_randomized_classical_visibility_band
    {ι κ : Type*} [Fintype ι] [Fintype κ]
    (m : Quantum.ClassicalHOM.Mixture ι κ) (h : m.Randomized)
    (hD : 0 < m.baseline) :
    m.visibility ∈ Set.Icc (0 : ℝ) (hom_classical_ceiling.value : ℝ) := by
  simpa [hom_classical_ceiling] using m.visibility_bounds h hD

/-- The stored 1987 interval excludes this derived, explicitly restricted model. -/
theorem hom_1987_excludes_randomized_classical_model
    {ι κ : Type*} [Fintype ι] [Fintype κ]
    (m : Quantum.ClassicalHOM.Mixture ι κ) (h : m.Randomized)
    (hD : 0 < m.baseline) : m.visibility ∉ hom_dip_hom_1987.interval := by
  intro hm
  have hb := (m.visibility_bounds h hD).2
  have hl := hm.1
  norm_num [hom_dip_hom_1987] at hl
  linarith

/-- The stored modern interval also excludes this restricted model; its
    source citation remains unresolved and is not repaired by this proof. -/
theorem hom_modern_excludes_randomized_classical_model
    {ι κ : Type*} [Fintype ι] [Fintype κ]
    (m : Quantum.ClassicalHOM.Mixture ι κ) (h : m.Randomized)
    (hD : 0 < m.baseline) : m.visibility ∉ hom_dip_on_chip_modern.interval := by
  intro hm
  have hb := (m.visibility_bounds h hD).2
  have hl := hm.1
  norm_num [hom_dip_on_chip_modern] at hl
  linarith

#check hom_randomized_classical_visibility_band
#check hom_1987_excludes_randomized_classical_model
#check hom_modern_excludes_randomized_classical_model

/-- **Phase-averaged classical ceiling and 4-phase mixture attainment match HOM dip exclusions.**
    Connects the integral phase-average derivation `hom_classical_ceiling_matches_derived`,
    the exact attainment of `hom_classical_ceiling.value = 1 / 2` by the 4-phase randomized
    classical pulse mixture (`Quantum.ClassicalHOM.fourPhases_attains_half`), the exclusion
    of any randomized classical mixture from both the 1987 and modern HOM dip intervals,
    and the consistency certificates for `HOMClassicalCeilingTest`, `HOMDipTest`, and
    `HOMDipModernTest`. -/
theorem hom_w7_randomized_mixture_and_phase_average_matches_derived :
    (hom_classical_ceiling.value : ℝ) =
      1 - (1 / (2 * Real.pi)) * ∫ φ in (0 : ℝ)..(2 * Real.pi), Real.sin φ ^ 2 ∧
    (Quantum.ClassicalHOM.singlePulse Quantum.ClassicalHOM.unitPulse
      Quantum.ClassicalHOM.fourPhases).visibility = (hom_classical_ceiling.value : ℝ) ∧
    (∀ (m : Quantum.ClassicalHOM.Mixture (Fin 1) (Fin 4)),
      m.Randomized → 0 < m.baseline →
        m.visibility ∉ hom_dip_hom_1987.interval ∧
        m.visibility ∉ hom_dip_on_chip_modern.interval) ∧
    TestablePrediction.isConsistent (alpha := HOMClassicalCeilingTest) ∧
    TestablePrediction.isConsistent (alpha := HOMDipTest) ∧
    TestablePrediction.isConsistent (alpha := HOMDipModernTest) := by
  refine ⟨hom_classical_ceiling_matches_derived, ?_,
          fun m hm hD => ⟨hom_1987_excludes_randomized_classical_model m hm hD,
                          hom_modern_excludes_randomized_classical_model m hm hD⟩,
          homClassicalCeilingTest_consistent, homDipTest_consistent,
          homDipModernTest_consistent⟩
  rw [Quantum.ClassicalHOM.fourPhases_attains_half.2.2]
  simp [hom_classical_ceiling]

#check hom_w7_randomized_mixture_and_phase_average_matches_derived
assert_pure_kernel hom_w7_randomized_mixture_and_phase_average_matches_derived

/-- **Unitary two-photon output normalization and bosonic `V = 1` ideal match 35-year HOM progression.**
    Connects the unitary two-photon output probability normalization
    (`boson_output_normalized` at `balancedAmplitude`), the bosonic ideal visibility `V = 1`
    and `1 / 2` distinguishable baseline (`hom_bosonic_ideal_matches_derived`),
    the 35-year progression chain (`hom_long_chain_35_year_progression_via_classical_ceiling`),
    and 1σ interval disjointness (`hom_eras_improvement_disjoint`). -/
theorem hom_w7_unitary_splitter_and_35yr_progression_matches_derived :
    totalProbability (evolve balancedAmplitude balancedAmplitude
      (bosonInput balancedAmplitude)) = 1 ∧
    (homVisibility balancedAmplitude balancedAmplitude = 1 ∧
     homDistinguishableProb balancedAmplitude balancedAmplitude = 1 / 2 ∧
     (hom_dip_on_chip_modern.value : ℝ) + (hom_dip_on_chip_modern.uncertainty : ℝ) =
       homVisibility balancedAmplitude balancedAmplitude) ∧
    ((hom_classical_ceiling.value : ℝ) <
       (hom_dip_hom_1987.value : ℝ) - (hom_dip_hom_1987.uncertainty : ℝ) ∧
     (hom_dip_hom_1987.value : ℝ) + (hom_dip_hom_1987.uncertainty : ℝ) <
       (hom_dip_on_chip_modern.value : ℝ) - (hom_dip_on_chip_modern.uncertainty : ℝ) ∧
     (hom_dip_on_chip_modern.value : ℝ) + (hom_dip_on_chip_modern.uncertainty : ℝ) ≤ 1) ∧
    hom_dip_hom_1987.disjointFrom hom_dip_on_chip_modern :=
  ⟨boson_output_normalized balancedAmplitude balancedAmplitude balancedAmplitude
     (by rw [balancedAmplitude_sq]; norm_num)
     (by rw [balancedAmplitude_sq]; norm_num),
   hom_bosonic_ideal_matches_derived balancedAmplitude balancedAmplitude
     balancedAmplitude_sq balancedAmplitude_sq,
   hom_long_chain_35_year_progression_via_classical_ceiling,
   hom_eras_improvement_disjoint⟩

#check hom_w7_unitary_splitter_and_35yr_progression_matches_derived
assert_pure_kernel hom_w7_unitary_splitter_and_35yr_progression_matches_derived

example :
    totalProbability (evolve balancedAmplitude balancedAmplitude
      (bosonInput balancedAmplitude)) = 1 :=
  hom_w7_unitary_splitter_and_35yr_progression_matches_derived.1

/-- **Quantum coincidence reduction `P_dist - P_coinc = 2 t² r²` and `75 : 25` asymmetric visibility `3 / 5` match HOM bounds.**
    Proves the exact polynomial identity `homDistinguishableProb t r - homCoincidenceProb t r = 2 * t ^ 2 * r ^ 2`
    for arbitrary beam-splitter amplitudes `(t, r)`, shows that an asymmetric `3/4 : 1/4`
    beam splitter (`t² = 3/4`, `r² = 1/4`) yields `homVisibility t r = 3 / 5` (still strictly
    above the classical `1 / 2` ceiling), and conjoins `homDipTest_consistent` and
    `homDipModernTest_consistent`. -/
theorem hom_s990_coincidence_visibility_identity_and_unbalanced_matches_derived :
    (∀ t r : ℝ,
      homDistinguishableProb t r - homCoincidenceProb t r = 2 * t ^ 2 * r ^ 2) ∧
    (∀ t r : ℝ, t ^ 2 = 3 / 4 → r ^ 2 = 1 / 4 →
      homVisibility t r = 3 / 5 ∧ (hom_classical_ceiling.value : ℝ) < homVisibility t r) ∧
    TestablePrediction.isConsistent (alpha := HOMDipTest) ∧
    TestablePrediction.isConsistent (alpha := HOMDipModernTest) := by
  refine ⟨?_, ?_, homDipTest_consistent, homDipModernTest_consistent⟩
  · intro t r
    unfold homDistinguishableProb homCoincidenceProb
    ring
  · intro t r ht hr
    have hV : homVisibility t r = 3 / 5 := by
      unfold homVisibility homDistinguishableProb homCoincidenceProb
      have htr : r ^ 2 - t ^ 2 = -1 / 2 := by linarith
      have hsq : (r ^ 2 - t ^ 2) ^ 2 = 1 / 4 := by
        rw [htr]
        norm_num
      have hd : t ^ 4 + r ^ 4 = 5 / 8 := by
        calc t ^ 4 + r ^ 4 = (t ^ 2) ^ 2 + (r ^ 2) ^ 2 := by ring
          _ = (3 / 4) ^ 2 + (1 / 4) ^ 2 := by rw [ht, hr]
          _ = 5 / 8 := by norm_num
      rw [hsq, hd]
      norm_num
    refine ⟨hV, ?_⟩
    rw [hV]
    simp only [hom_classical_ceiling]
    norm_num

#check hom_s990_coincidence_visibility_identity_and_unbalanced_matches_derived
assert_pure_kernel hom_s990_coincidence_visibility_identity_and_unbalanced_matches_derived

/-- **Orthogonal-vs-parallel polarization visibility endpoints (`0` and `1`) and 1σ excesses above the Fearn-Loudon ceiling match HOM eras.**
    Proves that the derived two-mode polarization visibility formula vanishes (`V = 0`) for
    orthogonal polarizations `(a, b) = (0, 1)` and reaches unity (`V = 1`) for parallel
    polarizations `(a, b) = (1, 0)`, conjoined with the exact 1σ excesses above the `1 / 2`
    Fearn-Loudon ceiling (`28 / 100` for Hong-Ou-Mandel 1987 and `48 / 100` for modern on-chip
    sources) and `homClassicalCeilingTest_consistent`. -/
theorem hom_s990_polarization_endpoints_and_ceiling_margins_matches_derived :
    1 - polarizedCoincidence
        (evolvePolarized balancedAmplitude balancedAmplitude
          (polarizedInput balancedAmplitude 0 1)) /
      homDistinguishableProb balancedAmplitude balancedAmplitude = 0 ∧
    1 - polarizedCoincidence
        (evolvePolarized balancedAmplitude balancedAmplitude
          (polarizedInput balancedAmplitude 1 0)) /
      homDistinguishableProb balancedAmplitude balancedAmplitude = 1 ∧
    (hom_dip_hom_1987.value - hom_dip_hom_1987.uncertainty) -
      hom_classical_ceiling.value = 28 / 100 ∧
    (hom_dip_on_chip_modern.value - hom_dip_on_chip_modern.uncertainty) -
      hom_classical_ceiling.value = 48 / 100 ∧
    TestablePrediction.isConsistent (alpha := HOMClassicalCeilingTest) := by
  refine ⟨?_, ?_, ?_, ?_, homClassicalCeilingTest_consistent⟩
  · rw [hom_polarization_visibility_matches_derived 0 1 (by simp)]
    simp
  · rw [hom_polarization_visibility_matches_derived 1 0 (by simp)]
    simp
  · norm_num [hom_dip_hom_1987, hom_classical_ceiling]
  · norm_num [hom_dip_on_chip_modern, hom_classical_ceiling]

#check hom_s990_polarization_endpoints_and_ceiling_margins_matches_derived
assert_pure_kernel hom_s990_polarization_endpoints_and_ceiling_margins_matches_derived

/-- **Unitary beam-splitter probability identities and `2:1` (`t² = 2/3, r² = 1/3`) visibility inside HOM 1987
    (`hom_s994_two_thirds_splitting_and_unitary_conservation_matches_derived`):**
    1. For every lossless beam splitter (`t² + r² = 1`), `homDistinguishableProb t r = 1 - 2 * t² * r²`
       and `homCoincidenceProb t r = 1 - 4 * t² * r²`;
    2. At a `2:1` splitting ratio (`t² = 2 / 3`, `r² = 1 / 3`), `homDistinguishableProb t r = 5 / 9`,
       `homCoincidenceProb t r = 1 / 9`, and `homVisibility t r = 4 / 5`, which lies inside
       `hom_dip_hom_1987.interval` (`[0.78, 0.88]`), paired with `HOMDipTest` consistency. -/
theorem hom_s994_two_thirds_splitting_and_unitary_conservation_matches_derived :
    (∀ t r : ℝ, t ^ 2 + r ^ 2 = 1 →
      homDistinguishableProb t r = 1 - 2 * t ^ 2 * r ^ 2 ∧
      homCoincidenceProb t r = 1 - 4 * t ^ 2 * r ^ 2) ∧
    (∀ t r : ℝ, t ^ 2 = 2 / 3 → r ^ 2 = 1 / 3 →
      homVisibility t r = 4 / 5 ∧
      homVisibility t r ∈ hom_dip_hom_1987.interval) ∧
    TestablePrediction.isConsistent (alpha := HOMDipTest) := by
  refine ⟨?_, ?_, homDipTest_consistent⟩
  · intro t r htr
    unfold homDistinguishableProb homCoincidenceProb
    have h1 : (t ^ 2 + r ^ 2) ^ 2 = 1 := by rw [htr]; ring
    constructor <;> linarith
  · intro t r ht hr
    have hV : homVisibility t r = 4 / 5 := by
      unfold homVisibility homDistinguishableProb homCoincidenceProb
      have hdiff : r ^ 2 - t ^ 2 = -1 / 3 := by linarith
      have hsq : (r ^ 2 - t ^ 2) ^ 2 = 1 / 9 := by rw [hdiff]; norm_num
      have hd : t ^ 4 + r ^ 4 = 5 / 9 := by
        calc t ^ 4 + r ^ 4 = (t ^ 2) ^ 2 + (r ^ 2) ^ 2 := by ring
          _ = (2 / 3) ^ 2 + (1 / 3) ^ 2 := by rw [ht, hr]
          _ = 5 / 9 := by norm_num
      rw [hsq, hd]
      norm_num
    refine ⟨hV, ?_⟩
    rw [hV]
    simp [Measurement.interval, hom_dip_hom_1987, Set.mem_Icc]
    norm_num

#check hom_s994_two_thirds_splitting_and_unitary_conservation_matches_derived
assert_pure_kernel hom_s994_two_thirds_splitting_and_unitary_conservation_matches_derived

/-- **45-degree polarization superposition (`|a|² = 1/2`) hits the Fearn–Loudon ceiling and inter-era 1σ gap
    (`hom_s994_equal_superposition_polarization_and_era_gap_matches_derived`):**
    1. Whenever `Complex.normSq a = 1 / 2` and `Complex.normSq b = 1 / 2` (`45°` polarization mismatch),
       the derived two-mode polarization visibility equals `(hom_classical_ceiling.value : ℝ) = 1 / 2`;
    2. The inter-era 1σ separation between modern on-chip sources (`hom_dip_on_chip_modern`, lower edge `0.98`)
       and the 1987 Hong–Ou–Mandel bulk-crystal dip (`hom_dip_hom_1987`, upper edge `0.88`) equals `10 / 100`;
    3. Both `HOMDipModernTest` and `HOMClassicalCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem hom_s994_equal_superposition_polarization_and_era_gap_matches_derived :
    (∀ a b : ℂ, Complex.normSq a = 1 / 2 → Complex.normSq b = 1 / 2 →
      1 - polarizedCoincidence
          (evolvePolarized balancedAmplitude balancedAmplitude
            (polarizedInput balancedAmplitude a b)) /
        homDistinguishableProb balancedAmplitude balancedAmplitude =
        (hom_classical_ceiling.value : ℝ)) ∧
    ((hom_dip_on_chip_modern.value : ℝ) - hom_dip_on_chip_modern.uncertainty) -
      ((hom_dip_hom_1987.value : ℝ) + hom_dip_hom_1987.uncertainty) = 10 / 100 ∧
    TestablePrediction.isConsistent (alpha := HOMDipModernTest) ∧
    TestablePrediction.isConsistent (alpha := HOMClassicalCeilingTest) := by
  refine ⟨?_, ?_, homDipModernTest_consistent, homClassicalCeilingTest_consistent⟩
  · intro a b ha hb
    have hnorm : Complex.normSq a + Complex.normSq b = 1 := by linarith
    rw [hom_polarization_visibility_matches_derived a b hnorm, ha]
    simp [hom_classical_ceiling]
  · simp [hom_dip_on_chip_modern, hom_dip_hom_1987]
    norm_num

#check hom_s994_equal_superposition_polarization_and_era_gap_matches_derived
assert_pure_kernel hom_s994_equal_superposition_polarization_and_era_gap_matches_derived

/-- **Unitary coincidence-sum polynomial identity and `4:1` (`t² = 4/5, r² = 1/5`) sub-classical visibility
    (`hom_s998_four_fifths_splitting_and_coincidence_ratio_matches_derived`):**
    1. For every beam splitter `(t, r)`, `(t ^ 2 + r ^ 2) ^ 2 - homDistinguishableProb t r = 2 * t ^ 2 * r ^ 2`
       and `homDistinguishableProb t r + homCoincidenceProb t r = 2 * (t ^ 4 + r ^ 4 - t ^ 2 * r ^ 2)`;
    2. At an `80:20` splitting ratio (`t ^ 2 = 4 / 5`, `r ^ 2 = 1 / 5`), `homDistinguishableProb t r = 17 / 25`,
       `homCoincidenceProb t r = 9 / 25`, and `homVisibility t r = 8 / 17 < (hom_classical_ceiling.value : ℝ)`,
       showing that `4:1` splitting drops below the `1 / 2` Fearn–Loudon threshold;
    3. Both `hom_dip_hom_1987` and `hom_dip_on_chip_modern` satisfy tight bilateral `.consistentWith` bounds. -/
theorem hom_s998_four_fifths_splitting_and_coincidence_ratio_matches_derived :
    (∀ t r : ℝ,
      (t ^ 2 + r ^ 2) ^ 2 - homDistinguishableProb t r = 2 * t ^ 2 * r ^ 2 ∧
      homDistinguishableProb t r + homCoincidenceProb t r =
        2 * (t ^ 4 + r ^ 4 - t ^ 2 * r ^ 2)) ∧
    (∀ t r : ℝ, t ^ 2 = 4 / 5 → r ^ 2 = 1 / 5 →
      homDistinguishableProb t r = 17 / 25 ∧
      homCoincidenceProb t r = 9 / 25 ∧
      homVisibility t r = 8 / 17 ∧
      homVisibility t r < (hom_classical_ceiling.value : ℝ)) ∧
    hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100)) ∧
    hom_dip_on_chip_modern.consistentWith (Set.Icc (98 / 100 : ℝ) (100 / 100)) := by
  refine ⟨fun t r => by unfold homDistinguishableProb homCoincidenceProb; constructor <;> ring,
    ?_, hom_1987_within_observation_window, hom_modern_near_unity⟩
  intro t r ht hr
  have hd : homDistinguishableProb t r = 17 / 25 := by
    unfold homDistinguishableProb
    calc t ^ 4 + r ^ 4 = (t ^ 2) ^ 2 + (r ^ 2) ^ 2 := by ring
      _ = (4 / 5) ^ 2 + (1 / 5) ^ 2 := by rw [ht, hr]
      _ = 17 / 25 := by norm_num
  have hc : homCoincidenceProb t r = 9 / 25 := by
    unfold homCoincidenceProb
    have hdiff : r ^ 2 - t ^ 2 = -3 / 5 := by linarith
    rw [hdiff]
    norm_num
  have hV : homVisibility t r = 8 / 17 := by
    unfold homVisibility
    rw [hc, hd]
    norm_num
  refine ⟨hd, hc, hV, ?_⟩
  rw [hV]
  simp [hom_classical_ceiling]
  norm_num

#check hom_s998_four_fifths_splitting_and_coincidence_ratio_matches_derived
assert_pure_kernel hom_s998_four_fifths_splitting_and_coincidence_ratio_matches_derived

/-- **Polarization-overlap realizations of the 1987 (`0.83`) and modern (`0.99`) central visibilities
    (`hom_s998_polarization_match_1987_and_modern_central_matches_derived`):**
    1. Whenever `Complex.normSq a = 83 / 100` and `Complex.normSq b = 17 / 100`, the derived two-mode
       polarization visibility equals `(hom_dip_hom_1987.value : ℝ)` and belongs to `hom_dip_hom_1987.interval`;
    2. Whenever `Complex.normSq a = 99 / 100` and `Complex.normSq b = 1 / 100`, the derived two-mode
       polarization visibility equals `(hom_dip_on_chip_modern.value : ℝ)` and belongs to `hom_dip_on_chip_modern.interval`;
    3. The central-value gain across eras is `(hom_dip_on_chip_modern.value : ℝ) - (hom_dip_hom_1987.value : ℝ) = 4 / 25`,
       and `hom_classical_ceiling.consistentWith (Set.Icc (0 : ℝ) (1 / 2))`. -/
theorem hom_s998_polarization_match_1987_and_modern_central_matches_derived :
    (∀ a b : ℂ, Complex.normSq a = 83 / 100 → Complex.normSq b = 17 / 100 →
      1 - polarizedCoincidence
          (evolvePolarized balancedAmplitude balancedAmplitude
            (polarizedInput balancedAmplitude a b)) /
        homDistinguishableProb balancedAmplitude balancedAmplitude =
        (hom_dip_hom_1987.value : ℝ)) ∧
    (∀ a b : ℂ, Complex.normSq a = 99 / 100 → Complex.normSq b = 1 / 100 →
      1 - polarizedCoincidence
          (evolvePolarized balancedAmplitude balancedAmplitude
            (polarizedInput balancedAmplitude a b)) /
        homDistinguishableProb balancedAmplitude balancedAmplitude =
        (hom_dip_on_chip_modern.value : ℝ)) ∧
    (hom_dip_on_chip_modern.value : ℝ) - (hom_dip_hom_1987.value : ℝ) = 4 / 25 ∧
    hom_classical_ceiling.consistentWith (Set.Icc (0 : ℝ) (1 / 2)) := by
  refine ⟨?_, ?_, by norm_num [hom_dip_on_chip_modern, hom_dip_hom_1987],
    homClassicalCeilingTest_consistent⟩
  · intro a b ha hb
    have hnorm : Complex.normSq a + Complex.normSq b = 1 := by linarith
    rw [hom_polarization_visibility_matches_derived a b hnorm, ha]
    norm_num [hom_dip_hom_1987]
  · intro a b ha hb
    have hnorm : Complex.normSq a + Complex.normSq b = 1 := by linarith
    rw [hom_polarization_visibility_matches_derived a b hnorm, ha]
    norm_num [hom_dip_on_chip_modern]

#check hom_s998_polarization_match_1987_and_modern_central_matches_derived
assert_pure_kernel hom_s998_polarization_match_1987_and_modern_central_matches_derived

/-- **Bunching-difference identity, `3:1` (`t² = 3/4, r² = 1/4`) super-classical visibility (`3/5`), and 3-tier disjointness
    (`hom_s1002_three_fourths_splitting_and_classical_transition_matches_derived`):**
    1. For every beam splitter `(t, r)`, `homDistinguishableProb t r - homCoincidenceProb t r = 2 * t ^ 2 * r ^ 2`;
    2. At a `75:25` (`3:1`) splitting ratio (`t ^ 2 = 3 / 4`, `r ^ 2 = 1 / 4`), `homDistinguishableProb t r = 5 / 8`,
       `homCoincidenceProb t r = 1 / 4`, and `homVisibility t r = 3 / 5`, exceeding `(hom_classical_ceiling.value : ℝ) = 1 / 2`
       by `1 / 10` (so the Fearn–Loudon threshold `1 / 2` is bracketed strictly between `4:1` visibility `8 / 17` and `3:1` visibility `3 / 5`);
    3. `hom_classical_ceiling.disjointFrom hom_dip_hom_1987`, `hom_dip_hom_1987.disjointFrom hom_dip_on_chip_modern`,
       and both experimental dip records satisfy tight bilateral `.consistentWith` bounds. -/
theorem hom_s1002_three_fourths_splitting_and_classical_transition_matches_derived :
    (∀ t r : ℝ,
      homDistinguishableProb t r - homCoincidenceProb t r = 2 * t ^ 2 * r ^ 2) ∧
    (∀ t r : ℝ, t ^ 2 = 3 / 4 → r ^ 2 = 1 / 4 →
      homDistinguishableProb t r = 5 / 8 ∧
      homCoincidenceProb t r = 1 / 4 ∧
      homVisibility t r = 3 / 5 ∧
      homVisibility t r - (hom_classical_ceiling.value : ℝ) = 1 / 10) ∧
    hom_classical_ceiling.disjointFrom hom_dip_hom_1987 ∧
    hom_dip_hom_1987.disjointFrom hom_dip_on_chip_modern ∧
    hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100)) ∧
    hom_dip_on_chip_modern.consistentWith (Set.Icc (98 / 100 : ℝ) (100 / 100)) := by
  refine ⟨fun t r => by unfold homDistinguishableProb homCoincidenceProb; ring,
    ?_,
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [hom_classical_ceiling, hom_dip_hom_1987]),
    Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [hom_dip_hom_1987, hom_dip_on_chip_modern]),
    hom_1987_within_observation_window,
    hom_modern_near_unity⟩
  intro t r ht hr
  have hd : homDistinguishableProb t r = 5 / 8 := by
    unfold homDistinguishableProb
    calc t ^ 4 + r ^ 4 = (t ^ 2) ^ 2 + (r ^ 2) ^ 2 := by ring
      _ = (3 / 4) ^ 2 + (1 / 4) ^ 2 := by rw [ht, hr]
      _ = 5 / 8 := by norm_num
  have hc : homCoincidenceProb t r = 1 / 4 := by
    unfold homCoincidenceProb
    have hdiff : r ^ 2 - t ^ 2 = -1 / 2 := by linarith
    rw [hdiff]
    norm_num
  have hV : homVisibility t r = 3 / 5 := by
    unfold homVisibility
    rw [hc, hd]
    norm_num
  refine ⟨hd, hc, hV, ?_⟩
  rw [hV]
  norm_num [hom_classical_ceiling]

#check hom_s1002_three_fourths_splitting_and_classical_transition_matches_derived
assert_pure_kernel hom_s1002_three_fourths_splitting_and_classical_transition_matches_derived

/-- **Polarization-overlap realizations of 1σ endpoints (`0.78`, `0.88`, `0.98`) and 5× uncertainty compression
    (`hom_s1002_polarization_endpoint_bands_and_uncertainty_ratio_matches_derived`):**
    1. Whenever `(Complex.normSq a, Complex.normSq b) = (78 / 100, 22 / 100)` or `(88 / 100, 12 / 100)`,
       the derived two-mode polarization visibility equals the 1987 1σ lower edge `(hom_dip_hom_1987.value : ℝ) - hom_dip_hom_1987.uncertainty`
       (`39 / 50`) or upper edge `(hom_dip_hom_1987.value : ℝ) + hom_dip_hom_1987.uncertainty` (`22 / 25`);
    2. Whenever `(Complex.normSq a, Complex.normSq b) = (98 / 100, 2 / 100)`, the derived two-mode polarization
       visibility equals the modern on-chip 1σ lower edge `(hom_dip_on_chip_modern.value : ℝ) - hom_dip_on_chip_modern.uncertainty` (`49 / 50`);
    3. The 1σ uncertainty compression ratio across eras is `(hom_dip_hom_1987.uncertainty : ℝ) / hom_dip_on_chip_modern.uncertainty = 5`,
       `hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100))`, and both `HOMDipModernTest` and
       `HOMClassicalCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem hom_s1002_polarization_endpoint_bands_and_uncertainty_ratio_matches_derived :
    (∀ a b : ℂ, Complex.normSq a = 78 / 100 → Complex.normSq b = 22 / 100 →
      1 - polarizedCoincidence
          (evolvePolarized balancedAmplitude balancedAmplitude
            (polarizedInput balancedAmplitude a b)) /
        homDistinguishableProb balancedAmplitude balancedAmplitude =
        (hom_dip_hom_1987.value : ℝ) - hom_dip_hom_1987.uncertainty) ∧
    (∀ a b : ℂ, Complex.normSq a = 88 / 100 → Complex.normSq b = 12 / 100 →
      1 - polarizedCoincidence
          (evolvePolarized balancedAmplitude balancedAmplitude
            (polarizedInput balancedAmplitude a b)) /
        homDistinguishableProb balancedAmplitude balancedAmplitude =
        (hom_dip_hom_1987.value : ℝ) + hom_dip_hom_1987.uncertainty) ∧
    (∀ a b : ℂ, Complex.normSq a = 98 / 100 → Complex.normSq b = 2 / 100 →
      1 - polarizedCoincidence
          (evolvePolarized balancedAmplitude balancedAmplitude
            (polarizedInput balancedAmplitude a b)) /
        homDistinguishableProb balancedAmplitude balancedAmplitude =
        (hom_dip_on_chip_modern.value : ℝ) - hom_dip_on_chip_modern.uncertainty) ∧
    (hom_dip_hom_1987.uncertainty : ℝ) / hom_dip_on_chip_modern.uncertainty = 5 ∧
    hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100)) ∧
    TestablePrediction.isConsistent (alpha := HOMDipModernTest) ∧
    TestablePrediction.isConsistent (alpha := HOMClassicalCeilingTest) := by
  refine ⟨?_, ?_, ?_,
    by norm_num [hom_dip_hom_1987, hom_dip_on_chip_modern],
    hom_1987_within_observation_window,
    homDipModernTest_consistent,
    homClassicalCeilingTest_consistent⟩
  · intro a b ha hb
    have hnorm : Complex.normSq a + Complex.normSq b = 1 := by linarith
    rw [hom_polarization_visibility_matches_derived a b hnorm, ha]
    norm_num [hom_dip_hom_1987]
  · intro a b ha hb
    have hnorm : Complex.normSq a + Complex.normSq b = 1 := by linarith
    rw [hom_polarization_visibility_matches_derived a b hnorm, ha]
    norm_num [hom_dip_hom_1987]
  · intro a b ha hb
    have hnorm : Complex.normSq a + Complex.normSq b = 1 := by linarith
    rw [hom_polarization_visibility_matches_derived a b hnorm, ha]
    norm_num [hom_dip_on_chip_modern]

#check hom_s1002_polarization_endpoint_bands_and_uncertainty_ratio_matches_derived
assert_pure_kernel hom_s1002_polarization_endpoint_bands_and_uncertainty_ratio_matches_derived

/-- **Session 1006 — HOM distinguishable/coincidence midpoint-difference identities and `(3/5, 4/5)` beamsplitter visibility:**
    (1) for every `t r : ℝ`, `(homDistinguishableProb t r + homCoincidenceProb t r) / 2 = t ^ 4 - t ^ 2 * r ^ 2 + r ^ 4`
    and `(homDistinguishableProb t r - homCoincidenceProb t r) / 2 = t ^ 2 * r ^ 2`, so whenever
    `homDistinguishableProb t r ≠ 0`, `homVisibility t r = 2 * t ^ 2 * r ^ 2 / (t ^ 4 + r ^ 4)`;
    (2) at the normalized 3–4–5 beamsplitter `(t, r) = (3 / 5, 4 / 5)`, `homCoincidenceProb (3 / 5) (4 / 5) = 49 / 625`,
    `homDistinguishableProb (3 / 5) (4 / 5) = 337 / 625`, and `homVisibility (3 / 5) (4 / 5) = 288 / 337 ∈ Set.Icc (85 / 100 : ℝ) (86 / 100)`;
    (3) `hom_dip_hom_1987` and `hom_dip_on_chip_modern` satisfy tight bilateral `.consistentWith` bounds
    and `HOMDip1987Test` is consistent. -/
theorem hom_s1006_visibility_product_sum_identity_and_unbalanced_three_fifths_matches_derived :
    (∀ t r : ℝ,
      (homDistinguishableProb t r + homCoincidenceProb t r) / 2 =
        t ^ 4 - t ^ 2 * r ^ 2 + r ^ 4 ∧
      (homDistinguishableProb t r - homCoincidenceProb t r) / 2 = t ^ 2 * r ^ 2) ∧
    (∀ t r : ℝ, homDistinguishableProb t r ≠ 0 →
      homVisibility t r = 2 * t ^ 2 * r ^ 2 / (t ^ 4 + r ^ 4)) ∧
    homCoincidenceProb (3 / 5) (4 / 5) = 49 / 625 ∧
    homDistinguishableProb (3 / 5) (4 / 5) = 337 / 625 ∧
    homVisibility (3 / 5) (4 / 5) = 288 / 337 ∧
    homVisibility (3 / 5) (4 / 5) ∈ Set.Icc (85 / 100 : ℝ) (86 / 100) ∧
    hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100)) ∧
    hom_dip_on_chip_modern.consistentWith (Set.Icc (98 / 100 : ℝ) 1) ∧
    TestablePrediction.isConsistent (alpha := HOMDipModernTest) := by
  refine ⟨fun t r => by unfold homDistinguishableProb homCoincidenceProb; constructor <;> ring,
    ?_,
    by unfold homCoincidenceProb; norm_num,
    by unfold homDistinguishableProb; norm_num,
    by unfold homVisibility homCoincidenceProb homDistinguishableProb; norm_num,
    by unfold homVisibility homCoincidenceProb homDistinguishableProb; rw [Set.mem_Icc]; constructor <;> norm_num,
    hom_1987_within_observation_window,
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [hom_dip_on_chip_modern]) (by norm_num [hom_dip_on_chip_modern]),
    homDipModernTest_consistent⟩
  intro t r hne
  unfold homVisibility homCoincidenceProb homDistinguishableProb at *
  field_simp [hne]
  ring

#check hom_s1006_visibility_product_sum_identity_and_unbalanced_three_fifths_matches_derived
assert_pure_kernel hom_s1006_visibility_product_sum_identity_and_unbalanced_three_fifths_matches_derived

/-- **Session 1006 — Normalized quantum excess above the classical ceiling `1/2` and sigma significance:**
    (1) inside the quantum visibility corridor `[1/2, 1]` above `hom_classical_ceiling.value = 1 / 2`,
    the normalized excess fractions evaluate to `((hom_dip_hom_1987.value : ℝ) - hom_classical_ceiling.value) / (1 - hom_classical_ceiling.value) = 33 / 50`
    and `((hom_dip_on_chip_modern.value : ℝ) - hom_classical_ceiling.value) / (1 - hom_classical_ceiling.value) = 49 / 50`,
    with difference `8 / 25`;
    (2) the classical-ceiling exclusion significances equal `33 / 5` (`6.6σ`) for 1987 and `49` (`49σ`)
    for modern on-chip HOM, with 1σ lower-edge excesses `7 / 25` and `12 / 25`;
    (3) `hom_classical_ceiling`, `hom_dip_hom_1987`, and `hom_dip_on_chip_modern` form a pairwise
    disjoint ascending chain, `hom_dip_hom_1987` lies in `[78/100, 88/100]`, and both `TestablePrediction`
    instances are consistent. -/
theorem hom_s1006_normalized_classical_excess_and_sigma_significance_matches_derived :
    ((hom_dip_hom_1987.value : ℝ) - hom_classical_ceiling.value) /
      (1 - hom_classical_ceiling.value) = 33 / 50 ∧
    ((hom_dip_on_chip_modern.value : ℝ) - hom_classical_ceiling.value) /
      (1 - hom_classical_ceiling.value) = 49 / 50 ∧
    ((hom_dip_hom_1987.value : ℝ) - hom_classical_ceiling.value) /
      hom_dip_hom_1987.uncertainty = 33 / 5 ∧
    ((hom_dip_on_chip_modern.value : ℝ) - hom_classical_ceiling.value) /
      hom_dip_on_chip_modern.uncertainty = 49 ∧
    ((hom_dip_hom_1987.value : ℝ) - hom_dip_hom_1987.uncertainty) -
      hom_classical_ceiling.value = 7 / 25 ∧
    ((hom_dip_on_chip_modern.value : ℝ) - hom_dip_on_chip_modern.uncertainty) -
      hom_classical_ceiling.value = 12 / 25 ∧
    hom_classical_ceiling.disjointFrom hom_dip_hom_1987 ∧
    hom_dip_hom_1987.disjointFrom hom_dip_on_chip_modern ∧
    hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100)) ∧
    TestablePrediction.isConsistent (alpha := HOMDipModernTest) ∧
    TestablePrediction.isConsistent (alpha := HOMClassicalCeilingTest) :=
  ⟨by norm_num [hom_dip_hom_1987, hom_classical_ceiling],
   by norm_num [hom_dip_on_chip_modern, hom_classical_ceiling],
   by norm_num [hom_dip_hom_1987, hom_classical_ceiling],
   by norm_num [hom_dip_on_chip_modern, hom_classical_ceiling],
   by norm_num [hom_dip_hom_1987, hom_classical_ceiling],
   by norm_num [hom_dip_on_chip_modern, hom_classical_ceiling],
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [hom_classical_ceiling, hom_dip_hom_1987]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [hom_dip_hom_1987, hom_dip_on_chip_modern]),
   hom_1987_within_observation_window,
   homDipModernTest_consistent,
   homClassicalCeilingTest_consistent⟩

#check hom_s1006_normalized_classical_excess_and_sigma_significance_matches_derived
assert_pure_kernel hom_s1006_normalized_classical_excess_and_sigma_significance_matches_derived

/-- **Session 1010 — Pythagorean `(5/13, 12/13)` beamsplitter sub-classical visibility and probability sum identity
    (`hom_five_twelfths_beam_matches_derived`):**
    (1) for every `t r : ℝ`, `homDistinguishableProb t r + homCoincidenceProb t r = 2 * (t ^ 4 - t ^ 2 * r ^ 2 + r ^ 4)`
    and `(t ^ 2 + r ^ 2) ^ 2 - homDistinguishableProb t r = 2 * t ^ 2 * r ^ 2`;
    (2) at the normalized 5–12–13 beamsplitter `(t, r) = (5 / 13, 12 / 13)`, `homCoincidenceProb (5 / 13) (12 / 13) = 14161 / 28561`,
    `homDistinguishableProb (5 / 13) (12 / 13) = 21361 / 28561`, and `homVisibility (5 / 13) (12 / 13) = 7200 / 21361 < hom_classical_ceiling.value`;
    (3) `hom_dip_hom_1987` and `hom_dip_on_chip_modern` satisfy tight bilateral `.consistentWith` bounds. -/
theorem hom_five_twelfths_beam_matches_derived :
    (∀ t r : ℝ,
      homDistinguishableProb t r + homCoincidenceProb t r =
        2 * (t ^ 4 - t ^ 2 * r ^ 2 + r ^ 4) ∧
      (t ^ 2 + r ^ 2) ^ 2 - homDistinguishableProb t r = 2 * t ^ 2 * r ^ 2) ∧
    homCoincidenceProb (5 / 13) (12 / 13) = 14161 / 28561 ∧
    homDistinguishableProb (5 / 13) (12 / 13) = 21361 / 28561 ∧
    homVisibility (5 / 13) (12 / 13) = 7200 / 21361 ∧
    homVisibility (5 / 13) (12 / 13) < hom_classical_ceiling.value ∧
    hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100)) ∧
    hom_dip_on_chip_modern.consistentWith (Set.Icc (98 / 100 : ℝ) 1) :=
  ⟨fun t r => by unfold homDistinguishableProb homCoincidenceProb; constructor <;> ring,
   by unfold homCoincidenceProb; norm_num,
   by unfold homDistinguishableProb; norm_num,
   by unfold homVisibility homCoincidenceProb homDistinguishableProb; norm_num,
   by unfold homVisibility homCoincidenceProb homDistinguishableProb; norm_num [hom_classical_ceiling],
   hom_1987_within_observation_window,
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [hom_dip_on_chip_modern]) (by norm_num [hom_dip_on_chip_modern])⟩

#check hom_five_twelfths_beam_matches_derived
assert_pure_kernel hom_five_twelfths_beam_matches_derived

/-- **Session 1010 —Visibility complement `1 - V = P_c / P_d`, 1σ endpoint products, and residual-infidelity ratio
    (`hom_one_sigma_products_matches_derived`):**
    (1) for every `t r : ℝ` with `homDistinguishableProb t r ≠ 0`, `1 - homVisibility t r = homCoincidenceProb t r / homDistinguishableProb t r`;
    (2) the 1σ endpoint products evaluate to `429 / 625` for `hom_dip_hom_1987` and `49 / 50` for
    `hom_dip_on_chip_modern`, while the residual-infidelity ratio `(1 - hom_dip_hom_1987.value) / (1 - hom_dip_on_chip_modern.value) = 17`
    and uncertainty ratio `hom_dip_hom_1987.uncertainty / hom_dip_on_chip_modern.uncertainty = 5`;
    (3) `hom_dip_hom_1987` lies in `[78/100, 88/100]` and both `HOMDipModernTest` and
    `HOMClassicalCeilingTest` satisfy `TestablePrediction.isConsistent`. -/
theorem hom_one_sigma_products_matches_derived :
    (∀ t r : ℝ, homDistinguishableProb t r ≠ 0 →
      1 - homVisibility t r = homCoincidenceProb t r / homDistinguishableProb t r) ∧
    ((hom_dip_hom_1987.value : ℝ) - hom_dip_hom_1987.uncertainty) *
      ((hom_dip_hom_1987.value : ℝ) + hom_dip_hom_1987.uncertainty) = 429 / 625 ∧
    ((hom_dip_on_chip_modern.value : ℝ) - hom_dip_on_chip_modern.uncertainty) *
      ((hom_dip_on_chip_modern.value : ℝ) + hom_dip_on_chip_modern.uncertainty) = 49 / 50 ∧
    (1 - (hom_dip_hom_1987.value : ℝ)) / (1 - (hom_dip_on_chip_modern.value : ℝ)) = 17 ∧
    (hom_dip_hom_1987.uncertainty : ℝ) / hom_dip_on_chip_modern.uncertainty = 5 ∧
    hom_dip_hom_1987.consistentWith (Set.Icc (78 / 100 : ℝ) (88 / 100)) ∧
    TestablePrediction.isConsistent (alpha := HOMDipModernTest) ∧
    TestablePrediction.isConsistent (alpha := HOMClassicalCeilingTest) := by
  refine ⟨?_,
    by norm_num [hom_dip_hom_1987],
    by norm_num [hom_dip_on_chip_modern],
    by norm_num [hom_dip_hom_1987, hom_dip_on_chip_modern],
    by norm_num [hom_dip_hom_1987, hom_dip_on_chip_modern],
    hom_1987_within_observation_window,
    homDipModernTest_consistent,
    homClassicalCeilingTest_consistent⟩
  intro t r hne
  unfold homVisibility
  field_simp [hne]
  ring

#check hom_one_sigma_products_matches_derived
assert_pure_kernel hom_one_sigma_products_matches_derived

end PhysProof

assert_pure_kernel PhysProof.homCoincidenceProb_matches_state_derived
assert_pure_kernel PhysProof.homDistinguishableProb_matches_state_derived
assert_pure_kernel PhysProof.hom_bosonic_ideal_matches_derived
assert_pure_kernel PhysProof.hom_polarization_visibility_matches_derived
assert_pure_kernel PhysProof.hom_randomized_classical_visibility_band
assert_pure_kernel PhysProof.hom_1987_excludes_randomized_classical_model
assert_pure_kernel PhysProof.hom_modern_excludes_randomized_classical_model
