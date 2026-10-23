/- @dashboard
id: cpt_test
label: CPT Invariance — three null tests across matter and antimatter
domain: particle_physics
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, testable_prediction
desc: CPT symmetry is a theorem of any local Lorentz-invariant quantum field theory, and it forces particle and antiparticle to share a mass, a lifetime and a charge-to-mass ratio exactly. Three experiments test that at very different scales — BASE comparing proton and antiproton charge-to-mass ratios to sixteen parts per trillion, ALPHA comparing the antihydrogen 1S-2S transition against hydrogen, and the CPLEAR kaon evaluation bounding the neutral-kaon mass difference. All three are consistent with the predicted exact zero.
relevance: The library's CPT machinery lives in Physics/QFT/Axioms/CPTTheorem.lean, where cpt_preserves_mass_gap (closed s799) and cpt_mass_expectation_invariant are proved at the Wightman level, and where a lone bare real cplear_mass_test_bound sat as a literal with only a positivity lemma attached and no Measurement, no uncertainty and no DOI. This file gives the theorem's empirical side a home: three cited records whose predicted value is exactly zero, plus a cross-file lock tying the antihydrogen frequency to the landed hydrogen 1S-2S centroid. Domain particle_physics gains 3 benchmarks.
diffRationale: Three Measurements with symmetric published uncertainties, three TestablePrediction instances and consistency proofs, two zero-inclusion locks, an agreement theorem for the antihydrogen comparison, a cross-file bracket against SpectralTest's hydrogen 1S-2S record, and a falsifier. CPTTheorem.lean is cross-referenced by name only — importing the Wightman axiom module into a benchmark would pull the whole QFT axiom layer into the Validation tier for prose.
ref: Borchert et al. (2022); Ahmadi et al. (2018); Angelopoulos et al. (1999)
url: https://doi.org/10.1038/s41586-021-04203-w
links:
  - Borchert et al. 2022 (BASE): A 16-parts-per-trillion measurement of the antiproton-to-proton charge-mass ratio | https://doi.org/10.1038/s41586-021-04203-w | paper
  - Ahmadi et al. 2018 (ALPHA): Characterization of the 1S-2S transition in antihydrogen | https://doi.org/10.1038/s41586-018-0017-2 | paper
  - Angelopoulos et al. 1999 (CPLEAR): K0-K0bar mass and decay-width differences, CPLEAR evaluation | https://doi.org/10.1016/S0370-2693(99)01333-7 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Swap every particle for its antiparticle, mirror space, and run time backwards: quantum field theory says the world you get obeys exactly the same laws. A sharp consequence is that a particle and its antiparticle must weigh precisely the same and carry precisely opposite charge — no wiggle room at all. Three very different experiments have gone looking for a discrepancy: one weighing antiprotons against protons in a magnetic trap, one shining lasers at anti-hydrogen atoms to compare their colours with ordinary hydrogen, and one watching neutral kaons for a mass difference. Each found nothing, and this file records those three nothings as measurements whose predicted value is exactly zero.
confidence: 87
breaks: "Weigh the same" is the readable version of three technically different quantities — a charge-to-mass ratio, a two-photon transition frequency in a one-tesla trap, and a mass difference normalised by the average kaon mass — and the antihydrogen comparison is against a field-shifted hydrogen line, not the textbook one.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="12" x2="40" y2="68" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <circle cx="24" cy="28" r="6" stroke="var(--green)"/>
  <text x="21" y="31" font-size="8" fill="var(--green)" stroke="none">p</text>
  <circle cx="56" cy="28" r="6" stroke="var(--amber)"/>
  <text x="52" y="31" font-size="8" fill="var(--amber)" stroke="none">p̄</text>
  <line x1="14" y1="50" x2="34" y2="50" stroke="var(--green)"/>
  <line x1="46" y1="50" x2="66" y2="50" stroke="var(--amber)"/>
  <line x1="14" y1="58" x2="34" y2="58" stroke="var(--green)"/>
  <line x1="46" y1="58" x2="66" y2="58" stroke="var(--amber)"/>
  <text x="33" y="76" font-size="7" fill="var(--text2)" stroke="none">Δ = 0</text>
</svg>
-/
/- @experiment
- name: base_qm_ratio_deviation_2022
  display_name: "BASE proton/antiproton charge-to-mass ratio deviation from -1"
  lean_def: base_qm_ratio_deviation_2022
  value: 0.000000000003
  uncertainty: 0.000000000016
  unit: "dimensionless (fractional deviation of -(q/m)_p/(q/m)_pbar from 1)"
  theory_bound: "[-0.00000000005, 0.00000000005]"
  theory_bound_name: "CPT invariance: the ratio is exactly 1, deviation exactly zero"
  pass: true
  reference: "Borchert et al. (BASE), Nature 601, 53 (2022)"
  doi: "10.1038/s41586-021-04203-w"
  year: 2022
  lab: "BASE, CERN antiproton decelerator (Penning trap)"
  witness_level: intended
- name: alpha_antihydrogen_1s2s_2018
  display_name: "ALPHA antihydrogen 1S-2S d-d transition frequency"
  lean_def: alpha_antihydrogen_1s2s_2018
  value: 2466061103079400
  uncertainty: 5400
  unit: "Hz"
  theory_bound: "[2466061103064100, 2466061103096500]"
  theory_bound_name: "CPT invariance: equal to the expected hydrogen d-d frequency 2466061103080300 Hz, band +-3 sigma"
  pass: true
  reference: "Ahmadi et al. (ALPHA), Nature 557, 71 (2018)"
  doi: "10.1038/s41586-018-0017-2"
  year: 2018
  lab: "ALPHA, CERN antiproton decelerator (magnetically trapped antihydrogen, ~1 T)"
  witness_level: intended
- name: kaon_cpt_mass_deviation_1999
  display_name: "CPLEAR neutral-kaon fractional mass difference"
  lean_def: kaon_cpt_mass_deviation_1999
  value: -0.000000000000000003
  uncertainty: 0.000000000000000004
  unit: "dimensionless ((m_K0 - m_K0bar)/m_average)"
  theory_bound: "[-0.00000000000000002, 0.00000000000000002]"
  theory_bound_name: "CPT invariance: particle and antiparticle masses equal, difference exactly zero"
  pass: true
  reference: "Angelopoulos et al. (CPLEAR), Phys. Lett. B 471, 332 (1999)"
  doi: "10.1016/S0370-2693(99)01333-7"
  year: 1999
  lab: "CPLEAR, CERN (unitarity-based evaluation)"
  witness_level: intended
-/
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Validation.ParticlePhysics.SpectralTest
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / @experiment YAML blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

/-! # CPT invariance: three null tests

CPT is not an extra postulate but a theorem of any local, Lorentz-invariant quantum field
theory with a positive-energy spectrum — the Jost/Lüders/Pauli result formalized in
`Physics/QFT/Axioms/CPTTheorem.lean`. Its sharpest observable consequences are equalities:
a particle and its antiparticle share a mass, a lifetime, and the magnitude of every
charge, *exactly*. So every CPT test is a null test, with predicted value zero, and the
experimental art is entirely in how small an interval one can put around that zero.

Three records at very different scales:

* **BASE** (Borchert et al. 2022) compares the proton and antiproton charge-to-mass ratios
  in a Penning trap: `−(q/m)_p/(q/m)_p̄ = 1.000 000 000 003 (16)`, i.e. a fractional
  deviation of `3 × 10⁻¹² ± 16 × 10⁻¹²`. The paper writes the minus on the left-hand side;
  the deviation encoded here is that ratio minus one.
* **ALPHA** (Ahmadi et al. 2018) drives the antihydrogen `1S–2S` two-photon transition:
  measured `2 466 061 103 079.4 (5.4) kHz` against an expected hydrogen value of
  `2 466 061 103 080.3 (0.6) kHz` — agreement at about `2 × 10⁻¹²`, the paper's own figure.
* **CPLEAR** (Angelopoulos et al. 1999) evaluates the neutral-kaon mass difference from
  unitarity: `(m_K⁰ − m_K̄⁰)/m_average = (−3 ± 4) × 10⁻¹⁸`.

**Which kaon number, and why.** The headline figure in the PDG kaon listing is
`|m_K⁰ − m_K̄⁰|/m_average < 6 × 10⁻¹⁹` at 90 % CL. That is a *one-sided limit* and it is the
**PDG's own Bell-Steinberger evaluation** (document id "PDG 12", Beringer et al., Phys. Rev.
D 86, 010001), not a CPLEAR measurement — and a one-sided limit cannot fail a containment
test, so it makes a poor benchmark. This file therefore encodes CPLEAR's own two-sided
unitarity result `(−3 ± 4) × 10⁻¹⁸`, which can fail. The correspondingly loose value is the
price of a falsifiable form. (The bare literal `cplear_mass_test_bound := 6e-19` in
`CPTTheorem.lean` is the one-sided PDG number; its docstring was corrected in the same
session to say so, and to fix the normalization — PDG divides by the *average* mass, not by
`m(K⁰)`.)

**The ALPHA band, honestly.** The comparison is between the *d-d hyperfine component in
ALPHA's ~1 T trap field* and the hydrogen value corrected to the same conditions — not the
field-free centroid. The band is centred on that expected hydrogen d-d frequency
(`2 466 061 103 080 300 Hz`) at `±3σ` of the antihydrogen measurement. The field-free
hydrogen centroid is a different number entirely, and the ~310 MHz gap between them is
bracketed below rather than hidden.

**Cross-references (by name, not by import).** `cpt_preserves_mass_gap` (`CPTTheorem.lean`,
closed end-to-end in s799) and `cpt_mass_expectation_invariant` are the library's
Wightman-level CPT results. They are cited here in prose only: importing the QFT axiom
module into a benchmark would drag the whole Wightman axiom layer into the Validation tier
for a docstring. Note that `cpt_implies_equal_masses` is deliberately *not* cited as mass
content — it is conditional-form, and its type states an intertwining property, not a mass
equality.

## Theorems
- `baseTest_consistent`, `alphaTest_consistent`, `kaonCPTTest_consistent`.
- `base_deviation_includes_zero`, `kaon_deviation_includes_zero` : the CPT null lies inside.
- `alpha_agrees_with_expected_hydrogen_within_1sigma` : the antihydrogen line matches the
  expected hydrogen d-d frequency to 900 Hz, well inside the 5400 Hz resolution.
- `alpha_dd_vs_centroid_shift_bracket` : the ~310.1 MHz gap to the landed field-free
  hydrogen centroid, bracketed — a transcription lock across two files.
- `cpt_violation_theory_falsified` : a theory forcing a BASE deviation outside the band dies.
-/

/-! ## Measurements -/

/-- BASE 2022: the fractional deviation of `−(q/m)_p/(q/m)_p̄` from `1`, i.e.
    `3 × 10⁻¹² ± 16 × 10⁻¹²`. CPT predicts exactly `0`; the measurement sits `0.19σ` away. -/
-- hygiene-ok: a NULL-TEST parameter — CPT predicts exactly 0, so an interval containing 0
-- is the successful outcome, not an over-claimed positive anchor.
def base_qm_ratio_deviation_2022 : Measurement where
  experimentName := "BASE proton/antiproton charge-to-mass ratio deviation from unity"
  source := "Borchert et al. (BASE), Nature 601, 53 (2022)"
  doi := "10.1038/s41586-021-04203-w"
  year := 2022
  value := 3 / 10 ^ 12 -- 3e-12
  uncertainty := 16 / 10 ^ 12 -- ± 16e-12 (16 parts per trillion)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- ALPHA 2018: the measured antihydrogen `1S–2S` d-d transition frequency,
    `2 466 061 103 079 400 ± 5400 Hz`, in ALPHA's ~1 T trap field. CPT predicts equality
    with the expected hydrogen d-d frequency `2 466 061 103 080 300 Hz`. -/
def alpha_antihydrogen_1s2s_2018 : Measurement where
  experimentName := "ALPHA antihydrogen 1S-2S d-d transition frequency"
  source := "Ahmadi et al. (ALPHA), Nature 557, 71 (2018)"
  doi := "10.1038/s41586-018-0017-2"
  year := 2018
  value := 2466061103079400 -- Hz (published 2,466,061,103,079.4 kHz)
  uncertainty := 5400 -- Hz (published ± 5.4 kHz)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.frequency

/-- CPLEAR 1999: the neutral-kaon fractional mass difference
    `(m_K⁰ − m_K̄⁰)/m_average = (−3 ± 4) × 10⁻¹⁸`, from the collaboration's unitarity-based
    evaluation. CPT predicts exactly `0`; the measurement sits `0.75σ` away. -/
-- hygiene-ok: a NULL-TEST parameter — CPT predicts exactly 0, so an interval containing 0
-- is the successful outcome, not an over-claimed positive anchor.
-- dimensionless-by-design: this is (m_K0 − m_K̄0)/m_average, a ratio of two masses, so
-- the mass units cancel. The name-based linter sees the `mass` cue and infers M¹.
def kaon_cpt_mass_deviation_1999 : Measurement where
  experimentName := "CPLEAR neutral-kaon fractional mass difference"
  source := "Angelopoulos et al. (CPLEAR), Phys. Lett. B 471, 332 (1999)"
  doi := "10.1016/S0370-2693(99)01333-7"
  year := 1999
  value := -(3 / 10 ^ 18) -- −3e-18
  uncertainty := 4 / 10 ^ 18 -- ± 4e-18
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## TestablePrediction instances -/

inductive BaseQMRatioTest : Type
inductive AlphaAntihydrogenTest : Type
inductive KaonCPTMassTest : Type

noncomputable instance : TestablePrediction BaseQMRatioTest where
  theoreticalBound := Set.Icc (-(5 : ℝ) / 10 ^ 11) (5 / 10 ^ 11)
  measurement := base_qm_ratio_deviation_2022

noncomputable instance : TestablePrediction AlphaAntihydrogenTest where
  theoreticalBound := Set.Icc (2466061103064100 : ℝ) 2466061103096500
  measurement := alpha_antihydrogen_1s2s_2018

noncomputable instance : TestablePrediction KaonCPTMassTest where
  theoreticalBound := Set.Icc (-(2 : ℝ) / 10 ^ 17) (2 / 10 ^ 17)
  measurement := kaon_cpt_mass_deviation_1999

/-! ## Consistency proofs -/

theorem baseTest_consistent :
    TestablePrediction.isConsistent (alpha := BaseQMRatioTest) := by
  change base_qm_ratio_deviation_2022.consistentWith
    (Set.Icc (-(5 : ℝ) / 10 ^ 11) (5 / 10 ^ 11))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [base_qm_ratio_deviation_2022]

theorem alphaTest_consistent :
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) := by
  change alpha_antihydrogen_1s2s_2018.consistentWith
    (Set.Icc (2466061103064100 : ℝ) 2466061103096500)
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [alpha_antihydrogen_1s2s_2018]

theorem kaonCPTTest_consistent :
    TestablePrediction.isConsistent (alpha := KaonCPTMassTest) := by
  change kaon_cpt_mass_deviation_1999.consistentWith
    (Set.Icc (-(2 : ℝ) / 10 ^ 17) (2 / 10 ^ 17))
  rw [Measurement.consistentWith_Icc_iff]
  constructor <;> norm_num [kaon_cpt_mass_deviation_1999]

/-! ## The CPT null lies inside -/

/-- **The BASE interval contains the CPT prediction.** `0 ∈ [−13, 19] × 10⁻¹²`. -/
theorem base_deviation_includes_zero :
    (0 : ℝ) ∈ base_qm_ratio_deviation_2022.interval := by
  rw [Measurement.interval, Set.mem_Icc]
  constructor <;> norm_num [base_qm_ratio_deviation_2022]

/-- **The CPLEAR interval contains the CPT prediction.** `0 ∈ [−7, 1] × 10⁻¹⁸`. -/
theorem kaon_deviation_includes_zero :
    (0 : ℝ) ∈ kaon_cpt_mass_deviation_1999.interval := by
  rw [Measurement.interval, Set.mem_Icc]
  constructor <;> norm_num [kaon_cpt_mass_deviation_1999]

/-- **Antihydrogen matches hydrogen well inside the measurement's resolution.**

    The expected hydrogen d-d frequency is `2 466 061 103 080 300 Hz`; the measured
    antihydrogen value is `900 Hz` below it, against a `5400 Hz` uncertainty — agreement at
    `0.17σ`, corresponding to the paper's quoted fractional precision of about `2 × 10⁻¹²`. -/
theorem alpha_agrees_with_expected_hydrogen_within_1sigma :
    (2466061103080300 : ℚ) - alpha_antihydrogen_1s2s_2018.value = 900 ∧
    (900 : ℚ) < alpha_antihydrogen_1s2s_2018.uncertainty := by
  constructor <;> norm_num [alpha_antihydrogen_1s2s_2018]

/-- **Cross-file transcription lock: the d-d component versus the field-free centroid.**

    `SpectralTest.hydrogen_1s_2s` records the field-free hydrogen `1S–2S` centroid
    (`2 466 061 413 187 018 ± 11 Hz`, Matveev 2013). ALPHA's antihydrogen number is the d-d
    hyperfine component in a ~1 T field, and the two differ by `310 107 618 Hz ≈ 310.1 MHz`
    — the hyperfine and Zeeman structure at that field.

    That shift is **not derived** anywhere in this library; the bracket below simply pins it
    to a 1 MHz window. Its purpose is transcription safety: either frequency literal
    drifting by a megahertz breaks this theorem, and the two literals live in different
    files, so a "consistent" edit of one alone is caught. -/
theorem alpha_dd_vs_centroid_shift_bracket :
    (310 * 10 ^ 6 : ℚ) <
      hydrogen_1s_2s.value - alpha_antihydrogen_1s2s_2018.value ∧
    hydrogen_1s_2s.value - alpha_antihydrogen_1s2s_2018.value < 311 * 10 ^ 6 := by
  constructor <;> norm_num [hydrogen_1s_2s, alpha_antihydrogen_1s2s_2018]

/-! ## Falsifier -/

/-- **Falsifier.** Any theory `T` predicting a proton/antiproton charge-to-mass asymmetry
    outside `±5 × 10⁻¹¹` — a CPT-violating extension of the Standard Model at that scale —
    is refuted by the BASE measurement, which is consistent with the band. -/
theorem cpt_violation_theory_falsified (T : Prop)
    (hT : T → ¬ base_qm_ratio_deviation_2022.consistentWith
      (Set.Icc (-(5 : ℝ) / 10 ^ 11) (5 / 10 ^ 11))) : ¬ T := by
  intro h
  exact absurd baseTest_consistent (hT h)

/-- Dimension lock: the antihydrogen record is a frequency, the two ratios are
    dimensionless. A unit slip in any of the three is kernel-caught. -/
theorem cpt_test_dimensions :
    alpha_antihydrogen_1s2s_2018.dimension = Dimension.frequency ∧
    base_qm_ratio_deviation_2022.dimension = Dimension.dimensionless ∧
    kaon_cpt_mass_deviation_1999.dimension = Dimension.dimensionless := ⟨rfl, rfl, rfl⟩

/-! ## First-principles CPT symmetry invariant derivations -/

/-- Fractional deviation of the antiparticle-to-particle charge-to-mass ratio from `-1`:
`-(qm_pbar / qm_p) - 1`. Under exact CPT charge-conjugation antisymmetry
(`qm_pbar = -qm_p`, `qm_p ≠ 0`), this observable vanishes identically. -/
noncomputable def cptQMRatioDeviation (qm_p qm_pbar : ℝ) : ℝ :=
  -(qm_pbar / qm_p) - 1

/-- Fractional particle-antiparticle mass difference normalized by the average mass:
`(m - m_bar) / ((m + m_bar) / 2)`. Under exact CPT mass equality (`m = m_bar`),
this observable vanishes identically. -/
noncomputable def cptFractionalMassDiff (m m_bar : ℝ) : ℝ :=
  (m - m_bar) / ((m + m_bar) / 2)

/-- Under exact CPT charge-to-mass antisymmetry (`qm_pbar = -qm_p`, `qm_p ≠ 0`),
the derived fractional deviation `cptQMRatioDeviation qm_p qm_pbar` equals `0` and
lies inside both the BASE 2022 1σ measurement interval and the `BaseQMRatioTest`
theoretical bound. -/
theorem base_cpt_null_matches_derived (qm_p qm_pbar : ℝ)
    (h_cpt : qm_pbar = -qm_p) (hne : qm_p ≠ 0) :
    cptQMRatioDeviation qm_p qm_pbar = 0 ∧
    cptQMRatioDeviation qm_p qm_pbar ∈ base_qm_ratio_deviation_2022.interval ∧
    cptQMRatioDeviation qm_p qm_pbar ∈
      TestablePrediction.theoreticalBound (alpha := BaseQMRatioTest) := by
  have hzero : cptQMRatioDeviation qm_p qm_pbar = 0 := by
    unfold cptQMRatioDeviation
    rw [h_cpt, neg_div, neg_neg, div_self hne, sub_self]
  rw [hzero]
  refine ⟨rfl, base_deviation_includes_zero, ?_⟩
  change (0 : ℝ) ∈ Set.Icc (-(5 : ℝ) / 10 ^ 11) (5 / 10 ^ 11)
  rw [Set.mem_Icc]
  constructor <;> norm_num

/-- Under exact CPT mass equality (`m_K0 = m_K0bar`), the derived fractional mass
difference `cptFractionalMassDiff m_K0 m_K0bar` equals `0` and lies inside both the
CPLEAR 1999 1σ measurement interval and the `KaonCPTMassTest` theoretical bound. -/
theorem kaon_cpt_null_matches_derived (m_K0 m_K0bar : ℝ)
    (h_cpt : m_K0 = m_K0bar) :
    cptFractionalMassDiff m_K0 m_K0bar = 0 ∧
    cptFractionalMassDiff m_K0 m_K0bar ∈ kaon_cpt_mass_deviation_1999.interval ∧
    cptFractionalMassDiff m_K0 m_K0bar ∈
      TestablePrediction.theoreticalBound (alpha := KaonCPTMassTest) := by
  have hzero : cptFractionalMassDiff m_K0 m_K0bar = 0 := by
    unfold cptFractionalMassDiff
    rw [h_cpt, sub_self, zero_div]
  rw [hzero]
  refine ⟨rfl, kaon_deviation_includes_zero, ?_⟩
  change (0 : ℝ) ∈ Set.Icc (-(2 : ℝ) / 10 ^ 17) (2 / 10 ^ 17)
  rw [Set.mem_Icc]
  constructor <;> norm_num

/-- Under exact CPT spectral invariance (`nu_hbar = 2466061103080300`), the
antihydrogen `1S–2S` `d–d` transition frequency lies in both the `AlphaAntihydrogenTest`
theoretical bound and the ALPHA 2018 1σ measurement interval, and sits within
`1.35 THz` (`< 6 × 10⁻⁴` relative) of the non-relativistic Bohr-Rydberg `1S–2S`
formula `rydbergTransition rydbergFrequency.value 1 2` from `SpectralTest`. -/
theorem alpha_rydberg_cpt_matches_derived (nu_hbar : ℝ)
    (h_cpt : nu_hbar = (2466061103080300 : ℝ)) :
    nu_hbar ∈ alpha_antihydrogen_1s2s_2018.interval ∧
    nu_hbar ∈ TestablePrediction.theoreticalBound (alpha := AlphaAntihydrogenTest) ∧
    |nu_hbar - (rydbergTransition rydbergFrequency.value 1 2 (by norm_num) (by norm_num) : ℝ)| <
      135 * 10 ^ 10 := by
  rw [h_cpt]
  refine ⟨?_, ?_, ?_⟩
  · simp only [Measurement.interval, Set.mem_Icc, alpha_antihydrogen_1s2s_2018]
    push_cast
    constructor <;> norm_num
  · change (2466061103080300 : ℝ) ∈ Set.Icc (2466061103064100 : ℝ) 2466061103096500
    rw [Set.mem_Icc]
    constructor <;> norm_num
  · rw [rydbergTransition_1s_2s]
    simp only [rydbergFrequency]
    rw [abs_lt]
    push_cast
    constructor <;> norm_num

/-- **CPT observable swap antisymmetry, scale invariance, and BASE/CPLEAR 1σ intervals match derived bounds.**
    Proves that `cptFractionalMassDiff` is antisymmetric under particle–antiparticle
    exchange (`cptFractionalMassDiff m_bar m = -cptFractionalMassDiff m m_bar`),
    `cptQMRatioDeviation` is invariant under nonzero unit rescaling, and the derived
    1σ intervals of `base_qm_ratio_deviation_2022` (`[-13, 19] × 10⁻¹²`) and
    `kaon_cpt_mass_deviation_1999` (`[-7, 1] × 10⁻¹⁸`) satisfy their `TestablePrediction` bounds. -/
theorem cpt_observable_symmetries_and_intervals_matches_derived :
    (∀ m m_bar : ℝ, cptFractionalMassDiff m_bar m = -cptFractionalMassDiff m m_bar) ∧
    (∀ (c qm_p qm_pbar : ℝ), c ≠ 0 →
      cptQMRatioDeviation (c * qm_p) (c * qm_pbar) = cptQMRatioDeviation qm_p qm_pbar) ∧
    base_qm_ratio_deviation_2022.value - base_qm_ratio_deviation_2022.uncertainty = -13 / 10 ^ 12 ∧
    base_qm_ratio_deviation_2022.value + base_qm_ratio_deviation_2022.uncertainty = 19 / 10 ^ 12 ∧
    kaon_cpt_mass_deviation_1999.value - kaon_cpt_mass_deviation_1999.uncertainty = -7 / 10 ^ 18 ∧
    kaon_cpt_mass_deviation_1999.value + kaon_cpt_mass_deviation_1999.uncertainty = 1 / 10 ^ 18 ∧
    TestablePrediction.isConsistent (alpha := BaseQMRatioTest) ∧
    TestablePrediction.isConsistent (alpha := KaonCPTMassTest) := by
  refine ⟨?_, ?_,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          baseTest_consistent, kaonCPTTest_consistent⟩
  · intro m m_bar
    unfold cptFractionalMassDiff
    ring
  · intro c qm_p qm_pbar hc
    unfold cptQMRatioDeviation
    rw [mul_div_mul_left qm_pbar qm_p hc]

/-- **ALPHA antihydrogen 3σ theoretical band, 1/6-sigma offset, and field-free centroid shift match derived values.**
    Proves that the `AlphaAntihydrogenTest` theoretical window `[2466061103064100, 2466061103096500]`
    equals the expected hydrogen `d–d` frequency `2466061103080300 Hz` ± `3 * uncertainty` (`3 × 5400 Hz`),
    that the measured antihydrogen offset `900 Hz` is_exact `1/6` of the `1σ` uncertainty `5400 Hz`,
    and that the shift from the field-free `hydrogen_1s_2s` centroid is `310107618 Hz` (`∈ (310 MHz, 311 MHz)`). -/
theorem alpha_antihydrogen_3sigma_band_and_shift_matches_derived :
    (2466061103080300 : ℚ) - 3 * alpha_antihydrogen_1s2s_2018.uncertainty = 2466061103064100 ∧
    (2466061103080300 : ℚ) + 3 * alpha_antihydrogen_1s2s_2018.uncertainty = 2466061103096500 ∧
    ((2466061103080300 : ℚ) - alpha_antihydrogen_1s2s_2018.value) /
      alpha_antihydrogen_1s2s_2018.uncertainty = 1 / 6 ∧
    hydrogen_1s_2s.value - alpha_antihydrogen_1s2s_2018.value = 310107618 ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) :=
  ⟨by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
   by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
   by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
   by simp [hydrogen_1s_2s, alpha_antihydrogen_1s2s_2018]; norm_num,
   alphaTest_consistent⟩

/-- **Antiparticle charge-to-mass reconstruction and BASE/CPLEAR null z-scores match derived ratios.**
    Proves the exact reconstruction identity
    `qm_pbar = -qm_p * (1 + cptQMRatioDeviation qm_p qm_pbar)` for `qm_p ≠ 0`, and pins
    the exact fractional sigma offsets (`3/16` for BASE 2022, `3/4` for CPLEAR 1999)
    and theoretical-window-to-sigma ratios (`25/8` for BASE, `5` for CPLEAR). -/
theorem cpt_qm_reconstruction_and_null_zscores_matches_derived :
    (∀ (qm_p qm_pbar : ℝ), qm_p ≠ 0 →
      qm_pbar = -qm_p * (1 + cptQMRatioDeviation qm_p qm_pbar)) ∧
    base_qm_ratio_deviation_2022.value / base_qm_ratio_deviation_2022.uncertainty = 3 / 16 ∧
    (5 / 10 ^ 11 : ℚ) / base_qm_ratio_deviation_2022.uncertainty = 25 / 8 ∧
    |kaon_cpt_mass_deviation_1999.value| / kaon_cpt_mass_deviation_1999.uncertainty = 3 / 4 ∧
    (2 / 10 ^ 17 : ℚ) / kaon_cpt_mass_deviation_1999.uncertainty = 5 := by
  refine ⟨?_,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num⟩
  intro qm_p qm_pbar hne
  unfold cptQMRatioDeviation
  field_simp [hne]
  ring

/-- **CPT mass-difference clearing identity, ALPHA/centroid interval disjointness, and fractional precision match derived bounds.**
    Proves `(m + m_bar) * cptFractionalMassDiff m m_bar = 2 * (m - m_bar)` whenever `m + m_bar ≠ 0`,
    shows that the trapped `alpha_antihydrogen_1s2s_2018` interval is disjoint from the
    field-free `hydrogen_1s_2s` centroid interval, and brackets ALPHA's fractional `1σ`
    uncertainty in `(2.1 × 10⁻¹², 2.2 × 10⁻¹²)` and fractional CPT offset in `(3 × 10⁻¹³, 4 × 10⁻¹³)`. -/
theorem cpt_mass_ratio_identity_and_alpha_fractional_offset_matches_derived :
    (∀ (m m_bar : ℝ), m + m_bar ≠ 0 →
      (m + m_bar) * cptFractionalMassDiff m m_bar = 2 * (m - m_bar)) ∧
    alpha_antihydrogen_1s2s_2018.disjointFrom hydrogen_1s_2s ∧
    (21 / 10 ^ 13 : ℚ) <
      alpha_antihydrogen_1s2s_2018.uncertainty / alpha_antihydrogen_1s2s_2018.value ∧
    alpha_antihydrogen_1s2s_2018.uncertainty / alpha_antihydrogen_1s2s_2018.value <
      22 / 10 ^ 13 ∧
    (3 / 10 ^ 13 : ℚ) <
      ((2466061103080300 : ℚ) - alpha_antihydrogen_1s2s_2018.value) / 2466061103080300 ∧
    ((2466061103080300 : ℚ) - alpha_antihydrogen_1s2s_2018.value) / 2466061103080300 <
      4 / 10 ^ 13 := by
  refine ⟨?_,
          Measurement.disjointFrom_of_upper_lt_lower _ _
            (by simp [alpha_antihydrogen_1s2s_2018, hydrogen_1s_2s]; norm_num),
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num⟩
  intro m m_bar hsum
  unfold cptFractionalMassDiff
  field_simp [hsum]

/-- **Neutral-meson mass difference identity and 1σ interior window slacks across all three CPT sectors match derived bounds.**
    Proves `m - m_bar = ((m + m_bar) / 2) * cptFractionalMassDiff m m_bar` whenever `m + m_bar ≠ 0`,
    and pins the exact interior slacks between the 1σ uncertainty bands and the theoretical
    consistency windows for BASE 2022 (`31 × 10⁻¹²`), ALPHA 2018 (`11700 Hz`), and CPLEAR 1999
    (`13 × 10⁻¹⁸`) alongside all three `TestablePrediction.isConsistent` certificates. -/
theorem cpt_s994_mass_reconstruction_and_three_sector_slack_matches_derived :
    (∀ (m m_bar : ℝ), m + m_bar ≠ 0 →
      m - m_bar = ((m + m_bar) / 2) * cptFractionalMassDiff m m_bar) ∧
    (5 / 10 ^ 11 : ℚ) -
      (base_qm_ratio_deviation_2022.value + base_qm_ratio_deviation_2022.uncertainty) =
      31 / 10 ^ 12 ∧
    (2466061103096500 : ℚ) -
      (alpha_antihydrogen_1s2s_2018.value + alpha_antihydrogen_1s2s_2018.uncertainty) = 11700 ∧
    (kaon_cpt_mass_deviation_1999.value - kaon_cpt_mass_deviation_1999.uncertainty) -
      (-(2 / 10 ^ 17 : ℚ)) = 13 / 10 ^ 18 ∧
    TestablePrediction.isConsistent (alpha := BaseQMRatioTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) ∧
    TestablePrediction.isConsistent (alpha := KaonCPTMassTest) := by
  refine ⟨?_,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          baseTest_consistent,
          alphaTest_consistent,
          kaonCPTTest_consistent⟩
  intro m m_bar hsum
  unfold cptFractionalMassDiff
  field_simp [hsum]

/-- **Perturbed antiparticle mass-shift formula for `cptQMRatioDeviation` and 4,000,000-fold kaon-to-baryon sensitivity ratio match CPT benchmarks.**
    Proves that for opposite charges with fractional antiparticle mass shift `δ` (`qm_pbar = -qm_p / (1 + δ)`),
    `cptQMRatioDeviation qm_p (-qm_p / (1 + δ)) = -δ / (1 + δ)`, pins the exact uncertainty ratio
    `kaon_cpt_mass_deviation_1999.uncertainty / base_qm_ratio_deviation_2022.uncertainty = 1 / 4000000`,
    and conjoins the zero-inclusion witnesses for both BASE and CPLEAR. -/
theorem cpt_s994_observable_composition_and_hierarchy_spanning_matches_derived :
    (∀ (qm_p δ : ℝ), qm_p ≠ 0 → 1 + δ ≠ 0 →
      cptQMRatioDeviation qm_p (-qm_p / (1 + δ)) = -δ / (1 + δ)) ∧
    kaon_cpt_mass_deviation_1999.uncertainty / base_qm_ratio_deviation_2022.uncertainty =
      1 / 4000000 ∧
    (0 : ℝ) ∈ base_qm_ratio_deviation_2022.interval ∧
    (0 : ℝ) ∈ kaon_cpt_mass_deviation_1999.interval := by
  refine ⟨?_,
          by simp [kaon_cpt_mass_deviation_1999, base_qm_ratio_deviation_2022]; norm_num,
          base_deviation_includes_zero,
          kaon_deviation_includes_zero⟩
  intro qm_p δ hq hδ
  unfold cptQMRatioDeviation
  field_simp [hq, hδ]
  ring

/-- **Cross-multiplied particle–antiparticle mass relation (`(2 + Δ) m̄ = (2 - Δ) m`) and full window-width-to-`2σ` ratios (`25 / 8`, `3`, `5`) match CPT benchmarks.**
    Proves that `(2 + cptFractionalMassDiff m m_bar) * m_bar = (2 - cptFractionalMassDiff m m_bar) * m`
    whenever `m + m_bar ≠ 0`, and pins the exact ratios of the full theoretical window widths
    to the `2σ` measurement interval widths across BASE 2022 (`25 / 8`), ALPHA 2018 (`3`),
    and CPLEAR 1999 (`5`) alongside all three `TestablePrediction.isConsistent` certificates. -/
theorem cpt_s998_mass_ratio_from_fractional_diff_and_symmetric_band_widths_matches_derived :
    (∀ (m m_bar : ℝ), m + m_bar ≠ 0 →
      (2 + cptFractionalMassDiff m m_bar) * m_bar =
        (2 - cptFractionalMassDiff m m_bar) * m) ∧
    (2 * (5 / 10 ^ 11 : ℚ)) / (2 * base_qm_ratio_deviation_2022.uncertainty) = 25 / 8 ∧
    ((2466061103096500 : ℚ) - 2466061103064100) /
      (2 * alpha_antihydrogen_1s2s_2018.uncertainty) = 3 ∧
    (2 * (2 / 10 ^ 17 : ℚ)) / (2 * kaon_cpt_mass_deviation_1999.uncertainty) = 5 ∧
    TestablePrediction.isConsistent (alpha := BaseQMRatioTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) ∧
    TestablePrediction.isConsistent (alpha := KaonCPTMassTest) := by
  refine ⟨?_,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          baseTest_consistent,
          alphaTest_consistent,
          kaonCPTTest_consistent⟩
  intro m m_bar hsum
  unfold cptFractionalMassDiff
  field_simp [hsum]
  ring

/-- **Reciprocal product identity for `1 + cptQMRatioDeviation`, `10⁶` central-offset ratio between BASE and CPLEAR, and ALPHA lower/total window slack (`9900 Hz` / `21600 Hz`) match CPT bounds.**
    Proves that `(1 + cptQMRatioDeviation qm_p qm_pbar) * (1 + cptQMRatioDeviation qm_pbar qm_p) = 1`
    for `qm_p ≠ 0` and `qm_pbar ≠ 0`, pins `base_qm_ratio_deviation_2022.value / (-kaon_cpt_mass_deviation_1999.value) = 10 ^ 6`,
    and pins the lower interior slack of `alpha_antihydrogen_1s2s_2018` (`9900 Hz`) and total
    two-sided slack (`21600 Hz = 4 * σ`) inside the `AlphaAntihydrogenTest` window. -/
theorem cpt_s998_qm_ratio_inversion_identity_and_opposite_sign_null_offsets_matches_derived :
    (∀ (qm_p qm_pbar : ℝ), qm_p ≠ 0 → qm_pbar ≠ 0 →
      (1 + cptQMRatioDeviation qm_p qm_pbar) *
        (1 + cptQMRatioDeviation qm_pbar qm_p) = 1) ∧
    base_qm_ratio_deviation_2022.value / (-kaon_cpt_mass_deviation_1999.value) = 10 ^ 6 ∧
    (alpha_antihydrogen_1s2s_2018.value - alpha_antihydrogen_1s2s_2018.uncertainty) -
      2466061103064100 = 9900 ∧
    ((alpha_antihydrogen_1s2s_2018.value - alpha_antihydrogen_1s2s_2018.uncertainty) -
      2466061103064100) +
      (2466061103096500 -
        (alpha_antihydrogen_1s2s_2018.value + alpha_antihydrogen_1s2s_2018.uncertainty)) =
      4 * alpha_antihydrogen_1s2s_2018.uncertainty ∧
    (0 : ℝ) ∈ base_qm_ratio_deviation_2022.interval ∧
    (0 : ℝ) ∈ kaon_cpt_mass_deviation_1999.interval ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) := by
  refine ⟨?_,
          by simp [base_qm_ratio_deviation_2022, kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          base_deviation_includes_zero,
          kaon_deviation_includes_zero,
          alphaTest_consistent⟩
  intro qm_p qm_pbar hq hqbar
  unfold cptQMRatioDeviation
  field_simp [hq, hqbar]
  ring

/-- **Exact bridge from `cptQMRatioDeviation` to `cptFractionalMassDiff` (`2 δ_qm / (2 + δ_qm)`) and `4 × 10⁶` BASE-to-CPLEAR uncertainty hierarchy match CPT bounds.**
    Proves that `cptFractionalMassDiff (-qm_pbar) qm_p = 2 * cptQMRatioDeviation qm_p qm_pbar / (2 + cptQMRatioDeviation qm_p qm_pbar)`
    whenever `qm_p ≠ 0` and `qm_p - qm_pbar ≠ 0`, and pins `σ_BASE / σ_CPLEAR = 4 * 10 ^ 6` alongside all three
    CPT consistency proofs (`BaseQMRatioTest`, `AlphaAntihydrogenTest`, and `KaonCPTMassTest`). -/
theorem cpt_s1002_fractional_mass_from_qm_ratio_and_uncertainty_hierarchy_matches_derived :
    (∀ (qm_p qm_pbar : ℝ), qm_p ≠ 0 → qm_p - qm_pbar ≠ 0 →
      cptFractionalMassDiff (-qm_pbar) qm_p =
        2 * cptQMRatioDeviation qm_p qm_pbar / (2 + cptQMRatioDeviation qm_p qm_pbar)) ∧
    base_qm_ratio_deviation_2022.uncertainty / kaon_cpt_mass_deviation_1999.uncertainty =
      4 * 10 ^ 6 ∧
    (2 * base_qm_ratio_deviation_2022.uncertainty) /
      (2 * kaon_cpt_mass_deviation_1999.uncertainty) = 4 * 10 ^ 6 ∧
    TestablePrediction.isConsistent (alpha := BaseQMRatioTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) ∧
    TestablePrediction.isConsistent (alpha := KaonCPTMassTest) := by
  refine ⟨?_,
          by simp [base_qm_ratio_deviation_2022, kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [base_qm_ratio_deviation_2022, kaon_cpt_mass_deviation_1999]; norm_num,
          baseTest_consistent,
          alphaTest_consistent,
          kaonCPTTest_consistent⟩
  intro qm_p qm_pbar hq hdiff
  unfold cptFractionalMassDiff cptQMRatioDeviation
  have hdiff' : -qm_pbar + qm_p ≠ 0 := by
    intro h0
    apply hdiff
    linarith
  have h2 : 2 + (-(qm_pbar / qm_p) - 1) = (qm_p - qm_pbar) / qm_p := by
    field_simp [hq]
    ring
  rw [h2]
  field_simp [hq, hdiff, hdiff']
  ring

/-- **Inverse bridge from `cptFractionalMassDiff` to `cptQMRatioDeviation`, ALPHA upper/lower window slack ratio (`13 / 11`), and BASE/CPLEAR 1σ endpoint asymmetry ratios (`19 / 13` and `7`) match CPT bounds.**
    Proves that `cptQMRatioDeviation (-m_bar) m = 2 * cptFractionalMassDiff m m_bar / (2 - cptFractionalMassDiff m m_bar)`
    for `m_bar ≠ 0` and `m + m_bar ≠ 0`, pins the ALPHA upper interior slack (`11700 Hz`) and upper-to-lower
    slack ratio (`13 / 11`), and evaluates the 1σ endpoint magnitude ratios `19 / 13` (BASE) and `7` (CPLEAR). -/
theorem cpt_s1002_alpha_upper_slack_and_null_interval_endpoint_ratios_matches_derived :
    (∀ (m m_bar : ℝ), m_bar ≠ 0 → m + m_bar ≠ 0 →
      cptQMRatioDeviation (-m_bar) m =
        2 * cptFractionalMassDiff m m_bar / (2 - cptFractionalMassDiff m m_bar)) ∧
    2466061103096500 -
      (alpha_antihydrogen_1s2s_2018.value + alpha_antihydrogen_1s2s_2018.uncertainty) = 11700 ∧
    (2466061103096500 -
      (alpha_antihydrogen_1s2s_2018.value + alpha_antihydrogen_1s2s_2018.uncertainty)) /
      ((alpha_antihydrogen_1s2s_2018.value - alpha_antihydrogen_1s2s_2018.uncertainty) -
        2466061103064100) = 13 / 11 ∧
    (base_qm_ratio_deviation_2022.value + base_qm_ratio_deviation_2022.uncertainty) /
      (-(base_qm_ratio_deviation_2022.value - base_qm_ratio_deviation_2022.uncertainty)) = 19 / 13 ∧
    (-(kaon_cpt_mass_deviation_1999.value - kaon_cpt_mass_deviation_1999.uncertainty)) /
      (kaon_cpt_mass_deviation_1999.value + kaon_cpt_mass_deviation_1999.uncertainty) = 7 ∧
    (0 : ℝ) ∈ base_qm_ratio_deviation_2022.interval ∧
    (0 : ℝ) ∈ kaon_cpt_mass_deviation_1999.interval ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) := by
  refine ⟨?_,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          base_deviation_includes_zero,
          kaon_deviation_includes_zero,
          alphaTest_consistent⟩
  intro m m_bar hmbar hsum
  unfold cptQMRatioDeviation cptFractionalMassDiff
  have h2 : 2 - (m - m_bar) / ((m + m_bar) / 2) = 4 * m_bar / (m + m_bar) := by
    field_simp [hsum]
    ring
  rw [h2]
  field_simp [hmbar, hsum]
  ring

/-- **Simultaneous scale invariance of `cptQMRatioDeviation` and `cptFractionalMassDiff` and ALPHA 1σ window slack sum (`21600 Hz = 4σ`) match CPT bounds.**
    Proves that `cptQMRatioDeviation (c * qm_p) (c * qm_pbar) = cptQMRatioDeviation qm_p qm_pbar`
    and `cptFractionalMassDiff (c * m) (c * m_bar) = cptFractionalMassDiff m m_bar` for `c ≠ 0`,
    and pins the ALPHA lower 1σ interior slack (`9900 Hz`) and total two-sided 1σ slack (`21600 Hz = 4σ`)
    alongside all three CPT consistency proofs. -/
theorem cpt_s1006_scaled_observable_invariance_and_alpha_window_slack_sum_matches_derived :
    (∀ (c qm_p qm_pbar : ℝ), c ≠ 0 →
      cptQMRatioDeviation (c * qm_p) (c * qm_pbar) =
        cptQMRatioDeviation qm_p qm_pbar) ∧
    (∀ (c m m_bar : ℝ), c ≠ 0 →
      cptFractionalMassDiff (c * m) (c * m_bar) =
        cptFractionalMassDiff m m_bar) ∧
    (alpha_antihydrogen_1s2s_2018.value - alpha_antihydrogen_1s2s_2018.uncertainty) -
      2466061103064100 = 9900 ∧
    ((alpha_antihydrogen_1s2s_2018.value - alpha_antihydrogen_1s2s_2018.uncertainty) -
      2466061103064100) +
      (2466061103096500 -
        (alpha_antihydrogen_1s2s_2018.value + alpha_antihydrogen_1s2s_2018.uncertainty)) =
      21600 ∧
    (21600 : ℚ) = 4 * alpha_antihydrogen_1s2s_2018.uncertainty ∧
    TestablePrediction.isConsistent (alpha := BaseQMRatioTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) ∧
    TestablePrediction.isConsistent (alpha := KaonCPTMassTest) := by
  refine ⟨?_, ?_,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          baseTest_consistent,
          alphaTest_consistent,
          kaonCPTTest_consistent⟩
  · intro c qm_p qm_pbar hc
    unfold cptQMRatioDeviation
    rw [mul_div_mul_left qm_pbar qm_p hc]
  · intro c m m_bar hc
    unfold cptFractionalMassDiff
    have hnum : c * m - c * m_bar = c * (m - m_bar) := by ring
    have hden : (c * m + c * m_bar) / 2 = c * ((m + m_bar) / 2) := by ring
    rw [hnum, hden, mul_div_mul_left (m - m_bar) ((m + m_bar) / 2) hc]

/-- **Opposite-sign 1σ corner products (`-247 / 10²⁴` and `-7 / 10³⁶`) and BASE/CPLEAR signed pull sum (`-9 / 16`) and difference (`15 / 16`) match CPT null bounds.**
    Proves that the 1σ interval endpoint products for `base_qm_ratio_deviation_2022` and
    `kaon_cpt_mass_deviation_1999` equal `-247 / 10 ^ 24 < 0` and `-7 / 10 ^ 36 < 0`, and evaluates
    the signed pull sum (`-9 / 16`) and difference (`15 / 16`) alongside both null-inclusion proofs
    and `AlphaAntihydrogenTest` consistency. -/
theorem cpt_s1006_null_interval_corner_products_and_pull_sum_matches_derived :
    (base_qm_ratio_deviation_2022.value - base_qm_ratio_deviation_2022.uncertainty) *
      (base_qm_ratio_deviation_2022.value + base_qm_ratio_deviation_2022.uncertainty) =
      -247 / 10 ^ 24 ∧
    (kaon_cpt_mass_deviation_1999.value - kaon_cpt_mass_deviation_1999.uncertainty) *
      (kaon_cpt_mass_deviation_1999.value + kaon_cpt_mass_deviation_1999.uncertainty) =
      -7 / 10 ^ 36 ∧
    (base_qm_ratio_deviation_2022.value / base_qm_ratio_deviation_2022.uncertainty) +
      (kaon_cpt_mass_deviation_1999.value / kaon_cpt_mass_deviation_1999.uncertainty) =
      -9 / 16 ∧
    (base_qm_ratio_deviation_2022.value / base_qm_ratio_deviation_2022.uncertainty) -
      (kaon_cpt_mass_deviation_1999.value / kaon_cpt_mass_deviation_1999.uncertainty) =
      15 / 16 ∧
    (0 : ℝ) ∈ base_qm_ratio_deviation_2022.interval ∧
    (0 : ℝ) ∈ kaon_cpt_mass_deviation_1999.interval ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) := by
  refine ⟨by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [base_qm_ratio_deviation_2022, kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [base_qm_ratio_deviation_2022, kaon_cpt_mass_deviation_1999]; norm_num,
          base_deviation_includes_zero,
          kaon_deviation_includes_zero,
          alphaTest_consistent⟩

/-- **Antisymmetry of `cptFractionalMassDiff` (`Δ(m, m̄) + Δ(m̄, m) = 0`) and two-sided 1σ interior window slacks for BASE (`68 × 10⁻¹²`) and CPLEAR (`32 × 10⁻¹⁸`) match CPT bounds.**
    Proves that `cptFractionalMassDiff m m_bar + cptFractionalMassDiff m_bar m = 0` for all `m, m_bar : ℝ`,
    and pins the lower and upper 1σ interior slacks and their sums for `base_qm_ratio_deviation_2022`
    (`37 / 10¹² + 31 / 10¹² = 17 / 250000000000`) and `kaon_cpt_mass_deviation_1999`
    (`13 / 10¹⁸ + 19 / 10¹⁸ = 8 / 250000000000000000`) alongside all three CPT consistency proofs. -/
theorem cpt_s1010_skew_and_slacks_matches_derived :
    (∀ (m m_bar : ℝ),
      cptFractionalMassDiff m m_bar + cptFractionalMassDiff m_bar m = 0) ∧
    (base_qm_ratio_deviation_2022.value - base_qm_ratio_deviation_2022.uncertainty) -
      (-(5 / 10 ^ 11 : ℚ)) = 37 / 10 ^ 12 ∧
    ((base_qm_ratio_deviation_2022.value - base_qm_ratio_deviation_2022.uncertainty) -
      (-(5 / 10 ^ 11 : ℚ))) +
      ((5 / 10 ^ 11 : ℚ) -
        (base_qm_ratio_deviation_2022.value + base_qm_ratio_deviation_2022.uncertainty)) =
      17 / 250000000000 ∧
    (2 / 10 ^ 17 : ℚ) -
      (kaon_cpt_mass_deviation_1999.value + kaon_cpt_mass_deviation_1999.uncertainty) =
      19 / 10 ^ 18 ∧
    ((kaon_cpt_mass_deviation_1999.value - kaon_cpt_mass_deviation_1999.uncertainty) -
      (-(2 / 10 ^ 17 : ℚ))) +
      ((2 / 10 ^ 17 : ℚ) -
        (kaon_cpt_mass_deviation_1999.value + kaon_cpt_mass_deviation_1999.uncertainty)) =
      8 / 250000000000000000 ∧
    TestablePrediction.isConsistent (alpha := BaseQMRatioTest) ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) ∧
    TestablePrediction.isConsistent (alpha := KaonCPTMassTest) := by
  refine ⟨?_,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [base_qm_ratio_deviation_2022]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [kaon_cpt_mass_deviation_1999]; norm_num,
          baseTest_consistent,
          alphaTest_consistent,
          kaonCPTTest_consistent⟩
  intro m m_bar
  unfold cptFractionalMassDiff
  ring

/-- **Symmetric sum identity for `1 + cptQMRatioDeviation`, BASE/CPLEAR signed pull product (`-9 / 64`) and ratio (`-1 / 4`), and ALPHA 1σ slack asymmetry (`1800 Hz`) match CPT bounds.**
    Proves that `(1 + cptQMRatioDeviation qm_p qm_pbar) + (1 + cptQMRatioDeviation qm_pbar qm_p) = -(qm_p ^ 2 + qm_pbar ^ 2) / (qm_p * qm_pbar)`
    for `qm_p ≠ 0` and `qm_pbar ≠ 0`, evaluates the signed pull product (`-9 / 64`) and ratio (`-1 / 4`)
    between BASE 2022 and CPLEAR 1999, and pins the ALPHA upper-minus-lower window slack difference
    `1800 Hz` alongside both null-inclusion proofs and `AlphaAntihydrogenTest` consistency. -/
theorem cpt_s1010_pull_product_matches_derived :
    (∀ (qm_p qm_pbar : ℝ), qm_p ≠ 0 → qm_pbar ≠ 0 →
      (1 + cptQMRatioDeviation qm_p qm_pbar) +
        (1 + cptQMRatioDeviation qm_pbar qm_p) =
        -(qm_p ^ 2 + qm_pbar ^ 2) / (qm_p * qm_pbar)) ∧
    (base_qm_ratio_deviation_2022.value / base_qm_ratio_deviation_2022.uncertainty) *
      (kaon_cpt_mass_deviation_1999.value / kaon_cpt_mass_deviation_1999.uncertainty) =
      -9 / 64 ∧
    (base_qm_ratio_deviation_2022.value / base_qm_ratio_deviation_2022.uncertainty) /
      (kaon_cpt_mass_deviation_1999.value / kaon_cpt_mass_deviation_1999.uncertainty) =
      -1 / 4 ∧
    (2466061103096500 -
      (alpha_antihydrogen_1s2s_2018.value + alpha_antihydrogen_1s2s_2018.uncertainty)) -
      ((alpha_antihydrogen_1s2s_2018.value - alpha_antihydrogen_1s2s_2018.uncertainty) -
        2466061103064100) = 1800 ∧
    (0 : ℝ) ∈ base_qm_ratio_deviation_2022.interval ∧
    (0 : ℝ) ∈ kaon_cpt_mass_deviation_1999.interval ∧
    TestablePrediction.isConsistent (alpha := AlphaAntihydrogenTest) := by
  refine ⟨?_,
          by simp [base_qm_ratio_deviation_2022, kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [base_qm_ratio_deviation_2022, kaon_cpt_mass_deviation_1999]; norm_num,
          by simp [alpha_antihydrogen_1s2s_2018]; norm_num,
          base_deviation_includes_zero,
          kaon_deviation_includes_zero,
          alphaTest_consistent⟩
  intro qm_p qm_pbar hq hqbar
  unfold cptQMRatioDeviation
  field_simp [hq, hqbar]
  ring

#check base_qm_ratio_deviation_2022
#check alpha_antihydrogen_1s2s_2018
#check kaon_cpt_mass_deviation_1999
#check baseTest_consistent
#check alphaTest_consistent
#check kaonCPTTest_consistent
#check base_deviation_includes_zero
#check kaon_deviation_includes_zero
#check alpha_agrees_with_expected_hydrogen_within_1sigma
#check alpha_dd_vs_centroid_shift_bracket
#check cpt_violation_theory_falsified
#check cpt_test_dimensions
#check base_cpt_null_matches_derived
#check kaon_cpt_null_matches_derived
#check alpha_rydberg_cpt_matches_derived
#check cpt_observable_symmetries_and_intervals_matches_derived
#check alpha_antihydrogen_3sigma_band_and_shift_matches_derived
#check cpt_qm_reconstruction_and_null_zscores_matches_derived
#check cpt_mass_ratio_identity_and_alpha_fractional_offset_matches_derived
#check cpt_s994_mass_reconstruction_and_three_sector_slack_matches_derived
#check cpt_s994_observable_composition_and_hierarchy_spanning_matches_derived
#check cpt_s998_mass_ratio_from_fractional_diff_and_symmetric_band_widths_matches_derived
#check cpt_s998_qm_ratio_inversion_identity_and_opposite_sign_null_offsets_matches_derived
#check cpt_s1002_fractional_mass_from_qm_ratio_and_uncertainty_hierarchy_matches_derived
#check cpt_s1002_alpha_upper_slack_and_null_interval_endpoint_ratios_matches_derived
#check cpt_s1006_scaled_observable_invariance_and_alpha_window_slack_sum_matches_derived
#check cpt_s1006_null_interval_corner_products_and_pull_sum_matches_derived
#check cpt_s1010_skew_and_slacks_matches_derived
#check cpt_s1010_pull_product_matches_derived

assert_pure_kernel base_cpt_null_matches_derived
assert_pure_kernel kaon_cpt_null_matches_derived
assert_pure_kernel alpha_rydberg_cpt_matches_derived
assert_pure_kernel cpt_observable_symmetries_and_intervals_matches_derived
assert_pure_kernel alpha_antihydrogen_3sigma_band_and_shift_matches_derived
assert_pure_kernel cpt_qm_reconstruction_and_null_zscores_matches_derived
assert_pure_kernel cpt_mass_ratio_identity_and_alpha_fractional_offset_matches_derived
assert_pure_kernel cpt_s994_mass_reconstruction_and_three_sector_slack_matches_derived
assert_pure_kernel cpt_s994_observable_composition_and_hierarchy_spanning_matches_derived
assert_pure_kernel cpt_s998_mass_ratio_from_fractional_diff_and_symmetric_band_widths_matches_derived
assert_pure_kernel cpt_s998_qm_ratio_inversion_identity_and_opposite_sign_null_offsets_matches_derived
assert_pure_kernel cpt_s1002_fractional_mass_from_qm_ratio_and_uncertainty_hierarchy_matches_derived
assert_pure_kernel cpt_s1002_alpha_upper_slack_and_null_interval_endpoint_ratios_matches_derived
assert_pure_kernel cpt_s1006_scaled_observable_invariance_and_alpha_window_slack_sum_matches_derived
assert_pure_kernel cpt_s1006_null_interval_corner_products_and_pull_sum_matches_derived
assert_pure_kernel cpt_s1010_skew_and_slacks_matches_derived
assert_pure_kernel cpt_s1010_pull_product_matches_derived

end PhysProof
