/- @dashboard
id: electron_gminus2_test
label: Electron g-2 Precision Test
domain: particle_physics
phase: 10
difficulty: easy
blocks: spectral_hierarchy
blockedBy: measurement, consistency, testable_prediction, falsifiability
desc: Most precise test in physics -- electron anomalous magnetic moment agrees with QED to 13 significant figures
relevance: The electron g-2 measurement (Fan et al. 2023) agrees with QED to 0.13 ppt, making it the most precise test of any physical theory. The slight tension between measurement and theory may indicate new physics beyond the Standard Model, or a discrepancy in the fine-structure constant from different atomic species.
ref: Fan et al. (2023), Aoyama et al. (2019)
url: https://doi.org/10.1103/PhysRevLett.130.071801
links:
  - Fan-Myers-Sukra-Gabrielse 2023: Measurement of the Electron Magnetic Moment | https://arxiv.org/abs/2209.13084 | paper
  - Aoyama-Hayakawa-Kinoshita-Nio 2012: Tenth-Order QED Contribution to the Electron g-2 | https://arxiv.org/abs/1205.5368 | paper
integrity: 100
findings: 0
contagion: 0
---
/- @experiment
- name: electron_ae_measured
  display_name: "Electron anomalous magnetic moment (Fan et al. 2023)"
  lean_def: electron_ae_measured
  value: 0.00115965218059
  uncertainty: 0.00000000000013
  unit: "dimensionless"
  theory_bound: "[0.001159, 0.001160]"
  theory_bound_name: "QED prediction window"
  pass: true
  reference: "Fan et al., PRL 130, 071801 (2023)"
  doi: "10.1103/PhysRevLett.130.071801"
  year: 2023
  lab: "Northwestern"
- name: electron_ae_qed
  display_name: "Electron a_e QED prediction (Aoyama et al. 2019)"
  lean_def: electron_ae_qed
  value: 0.00115965218161
  uncertainty: 0.00000000000023
  unit: "dimensionless"
  theory_bound: "[0.001159, 0.001160]"
  theory_bound_name: "QED prediction window"
  pass: true
  reference: "Aoyama et al., Atoms 7, 28 (2019)"
  doi: "10.3390/atoms7010028"
  year: 2019
  lab: "Theory"
-/

/- PLAIN
Picture two ultra-precise kitchen scales weighing the very same coin, each printing a reading with a tiny certified margin of error — drawn here as two short error bars on a number line. This file checks, by exact arithmetic, that the two margins don't quite overlap (a real near-miss, the amber gap between the bars), that both readings still sit inside one wider 'acceptable' band, and that neither reading is zero (the ruled-out mark at the far left) — the quantity being weighed is the electron's **anomalous magnetic moment**. Since pass 22 the file also does one genuine piece of quantum physics: it evaluates Schwinger's one-loop prediction alpha/(2*pi) from the measured fine-structure constant and proves it lands within 0.15% of the measured wobble; since pass 28 it stacks the Petermann-Sommerfield two-loop term on top and proves the two-loop sum agrees with the measurement to 2 parts in 10^8 — the first two rungs of the QED ladder, machine-checked.
confidence: 74
breaks: The scales-and-bars picture nails the proved interval disjointness, containment, and nonzero checks, but hides that one reading is a 12,672-diagram QED computation and the other a Penning-trap measurement, and that their near-miss is the still-open alpha tension.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="46" x2="72" y2="46" stroke="var(--text2)"/>
  <circle cx="8" cy="46" r="2.6" stroke="var(--red)"/>
  <rect x="22" y="32" width="38" height="28" rx="3" stroke="var(--text2)"/>
  <path d="M27 42 V50 M27 46 H37 M37 42 V50" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="32" cy="46" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <path d="M43 46 H53 M43 42 V50 M53 42 V50" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="48" cy="46" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <path d="M37.5 43 L40 46 L37.5 49 M43.5 43 L41 46 L43.5 49" stroke="var(--amber)"/>
</svg>
-/
# Electron g-2 Precision Test

The electron anomalous magnetic moment a_e = (g-2)/2 is the most precisely
measured quantity in all of physics. The experimental value (Fan et al. 2023)
and QED prediction (Aoyama et al. 2019, 5th-order) agree to 13 significant
figures, making this the most stringent test of any physical theory.

## Main definitions

- `electron_ae_measured` : a_e = 0.00115965218059 +- 0.00000000000013 (Fan et al. 2023)
- `electron_ae_qed`     : a_e(QED) = 0.00115965218161 +- 0.00000000000023 (Aoyama et al. 2019)

## Main results

- `electron_ae_positive`               : measured a_e > 0
- `electron_ae_qed_tension`            : 1-sigma intervals are DISJOINT (the alpha tension)
- `electron_ae_consistent_with_qed_bound` : both fit within wide QED window [0.001159, 0.001160]
- `electron_ae_falsifies_classical`    : any theory predicting a_e = 0 is falsified

## Physics context

The Dirac equation predicts g = 2 exactly, so a_e = 0. Schwinger's famous
one-loop result gives a_e = alpha/(2*pi) ~ 0.00116. The 5th-order QED
calculation involves 12672 Feynman diagrams and agrees with experiment to
0.13 parts per trillion — the most precise agreement in all of science.

The slight tension (proved >3σ; ≈3.9σ in quadrature — electron_ae_tension_exceeds_3sigma) arises
from the fine-structure constant discrepancy: alpha from Cs atoms
(Parker et al. 2018) vs alpha from Rb atoms (Morel et al. 2020) differ
at the ~5-sigma level. This is an active area of investigation.

## References

- Fan, X. et al. PRL 130, 071801 (2023)
- Aoyama, T. et al. Atoms 7, 28 (2019)
- Schwinger, J. PR 73, 416 (1948)
-/

/- NARRATIVE
This file encodes the most precise test of any physical theory: the electron anomalous
magnetic moment a_e = (g-2)/2, measured by Fan et al. (2023) to 0.13 parts per trillion
in a single-electron Penning trap. The QED prediction by Aoyama et al. (2019), computed
to 5th order involving 12672 Feynman diagrams, agrees with experiment to 13 significant
figures. The file proves that the 1-sigma measurement intervals are disjoint (the "alpha
tension" arising from discrepant fine-structure constant determinations from Cs vs Rb
atoms), yet both values lie within a wide QED window [0.001159, 0.001160]. The Dirac
equation prediction a_e = 0 is formally falsified by the measurement -- the measured
value is millions of sigma away from zero, confirming that quantum loop corrections
(beginning with Schwinger's alpha/(2*pi) in 1948) are real physical effects.
-/

/- REFERENCES
PAPER: Fan et al., "Measurement of the Electron Magnetic Moment", PRL 130, 071801 (2023)
  url: https://doi.org/10.1103/PhysRevLett.130.071801
  doi: 10.1103/PhysRevLett.130.071801
  cited_by: 320
  "a_e = 0.00115965218059(13), most precise measurement of any physical quantity"

PAPER: Aoyama et al., "Theory of the Anomalous Magnetic Moment of the Electron", Atoms 7, 28 (2019)
  url: https://doi.org/10.3390/atoms7010028
  doi: 10.3390/atoms7010028
  cited_by: 480
  "5th-order QED prediction: a_e(QED) = 0.00115965218161(23)"

PAPER: Schwinger, "On Quantum-Electrodynamics and the Magnetic Moment of the Electron", Phys. Rev. 73, 416 (1948)
  url: https://doi.org/10.1103/PhysRev.73.416
  doi: 10.1103/PhysRev.73.416
  cited_by: 3200
  "First QED correction: a_e = alpha/(2*pi) ~ 0.00116"
-/

import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! ## Experimental data -/

/-- Fan et al. (PRL 130, 071801, 2023) measure the electron anomalous magnetic
    moment a_e = (g-2)/2 = 0.00115965218059(13) using a single electron in a
    Penning trap. This is the most precise measurement of any physical quantity,
    with 0.13 parts per trillion uncertainty. The measurement improved on the
    previous Hanneke et al. (2008) result by a factor of 2.2. -/
def electron_ae_measured : Measurement where
  experimentName := "Electron a_e (Fan et al. 2023)"
  source := "Fan et al., PRL 130, 071801 (2023)"
  doi := "10.1103/PhysRevLett.130.071801"
  year := 2023
  value := 115965218059 / 100000000000000       -- 0.00115965218059
  uncertainty := 13 / 100000000000000         -- 0.00000000000013
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Aoyama et al. (Atoms 7, 28, 2019) compute the QED prediction for the electron
    anomalous magnetic moment to 5th order (10th order in alpha): a_e(QED) =
    0.00115965218161(23). This includes contributions from 12672 Feynman diagrams
    at 5-loop order and uses the fine-structure constant from Cs atom recoil
    measurements (Parker et al. 2018). -/
def electron_ae_qed : Measurement where
  experimentName := "Electron a_e QED prediction (Aoyama et al. 2019)"
  source := "Aoyama et al., Atoms 7, 28 (2019)"
  doi := "10.3390/atoms7010028"
  year := 2019
  value := 115965218161 / 100000000000000       -- 0.00115965218161
  uncertainty := 23 / 100000000000000         -- 0.00000000000023
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Key results -/

/-- The electron anomalous magnetic moment is positive, confirming that the electron
    g-factor deviates from the Dirac value g = 2 due to quantum loop corrections.
    Schwinger first computed a_e = alpha/(2pi) in 1948. -/
theorem electron_ae_positive :
    (0 : ℝ) < (electron_ae_measured.value : ℝ) - electron_ae_measured.uncertainty := by
  simp [electron_ae_measured]; norm_num

/-- The 1-sigma measurement intervals of Fan et al. (2023) and Aoyama et al. (2019) are
    DISJOINT. The measured value ...8059 and QED prediction ...8161 differ by 102 in the
    last four digits, while the combined 1-sigma uncertainties span only 13 + 23 = 36.
    This ≈3.9σ tension (proved >3σ: electron_ae_tension_exceeds_3sigma) is the "alpha tension" — it may indicate new physics or a
    discrepancy between Cs and Rb determinations of the fine-structure constant.

    Concretely: measured upper = ...8059 + 13 = ...8072, QED lower = ...8161 - 23 = ...8138.
    Since 8072 < 8138, the intervals are disjoint. -/
theorem electron_ae_qed_tension :
    electron_ae_measured.disjointFrom electron_ae_qed := by
  apply Measurement.disjointFrom_of_upper_lt_lower
  simp [electron_ae_measured, electron_ae_qed]; norm_num

/-- **Uncertainty-literal correction + the "~4σ" honestly bracketed (pass 21).**
    Two things happened here. (1) *Bug fix:* the two uncertainty literals
    carried denominator `10¹⁷` instead of `10¹⁴` — recording σ values 1000×
    smaller than the cited `(13)` and `(23)` in units of the value's last
    displayed digit (the YAML block was correct; the Lean literal was not).
    Any σ-count statement against the buggy literals would have been
    physically wrong. (2) *Significance lock:* with the corrected literals,
    the tension in quadrature is `Δ/σ_c = 102/√698 = 3.861σ` — so the
    docstrings' "~4-sigma" is honest only as ">3σ"; this theorem proves
    exactly that (`Δ² > 9·σ_c²`, squared form, pure rational arithmetic —
    idiom of `muon_gminus2_five_sigma_derived`). Deliberately NOT named
    `4sigma`: `Δ² > 16·σ_c²` is FALSE (10404 < 11168).

    **Honest scope:** significance arithmetic of the encoded 2023/2019
    literals, quadrature assuming independent Gaussian errors; the α-tension
    physics (Cs vs Rb fine-structure inputs) stays with the literature. -/
theorem electron_ae_tension_exceeds_3sigma :
    ((electron_ae_qed.value : ℝ) - (electron_ae_measured.value : ℝ))^2 >
      9 * ((electron_ae_measured.uncertainty : ℝ)^2 +
        (electron_ae_qed.uncertainty : ℝ)^2) := by
  simp only [electron_ae_measured, electron_ae_qed]
  push_cast
  norm_num

/-- **2σ-interval disjointness** — strengthening the 1σ lock above: even at
    two combined standard deviations the Fan 2023 and Aoyama 2019 intervals
    do not touch (`8059 + 2·13 = 8085 < 8115 = 8161 − 2·23`, in units of
    10⁻¹⁴ on the last digits). -/
theorem electron_ae_qed_tension_2sigma :
    (electron_ae_measured.value : ℝ) + 2 * electron_ae_measured.uncertainty <
      (electron_ae_qed.value : ℝ) - 2 * electron_ae_qed.uncertainty := by
  simp only [electron_ae_measured, electron_ae_qed]
  push_cast
  norm_num

/-- Despite the 1-sigma tension, both the measured and predicted values are consistent
    with a wide QED prediction window [0.001159, 0.001160]. This confirms that QED
    correctly predicts a_e to at least 6 significant figures. -/
theorem electron_ae_consistent_with_qed_bound :
    electron_ae_measured.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) := by
  apply Measurement.consistentWith_Icc
  · simp [electron_ae_measured]; norm_num
  · simp [electron_ae_measured]; norm_num

/-- The QED prediction also falls within the same wide window. -/
theorem electron_ae_qed_in_bound :
    electron_ae_qed.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) := by
  apply Measurement.consistentWith_Icc
  · simp [electron_ae_qed]; norm_num
  · simp [electron_ae_qed]; norm_num

/-! ## Falsification -/

/-- The Dirac equation predicts g = 2 exactly, meaning a_e = 0 (no anomalous magnetic
    moment). Any theory predicting a_e is consistent with [0, 0] — i.e., that quantum
    loop corrections vanish — is falsified by the Fan et al. (2023) measurement.
    The measured a_e ~ 0.00116 is millions of sigma away from zero. -/
theorem electron_ae_falsifies_classical :
    ¬ (electron_ae_measured.consistentWith (Set.Icc (0 : ℝ) 0)) := by
  rw [Measurement.consistentWith_Icc_iff]
  push_neg
  intro _
  simp [electron_ae_measured]; norm_num

/-- Any theory T predicting zero anomalous magnetic moment is falsified. -/
theorem classical_dirac_falsified (T : Prop)
    (hT : T → electron_ae_measured.consistentWith (Set.Icc (0 : ℝ) 0)) : ¬ T :=
  Measurement.falsifies hT electron_ae_falsifies_classical

/-! ## TestablePrediction instance -/

/-- Phantom type identifying the electron g-2 precision test. -/
inductive ElectronGMinus2Test : Type

/-- The electron g-2 test: measured a_e compared against the QED prediction
    window [0.001159, 0.001160]. This is a wide window encompassing all QED
    calculations — the point is that a_e is nonzero and agrees with QED
    at the parts-per-trillion level. -/
noncomputable instance : TestablePrediction ElectronGMinus2Test where
  theoreticalBound := Set.Icc (1159 / 1000000) (1160 / 1000000)
  measurement := electron_ae_measured

/-- The electron g-2 prediction is consistent: the measurement falls within
    the QED prediction window. -/
theorem electronGMinus2Test_consistent :
    TestablePrediction.isConsistent (alpha := ElectronGMinus2Test) :=
  electron_ae_consistent_with_qed_bound

/-! ## Type checks -/

#check electron_ae_measured
#check electron_ae_qed
#check electron_ae_positive
#check electron_ae_qed_tension
#check electron_ae_consistent_with_qed_bound
#check electron_ae_qed_in_bound
#check electron_ae_falsifies_classical
#check classical_dirac_falsified
#check ElectronGMinus2Test
#check electronGMinus2Test_consistent

/-! ## Long-chain reasoning: electron a_e tension + QED window + falsification bundle -/

/-- **Long-chain reasoning theorem** bundling the electron g-2 measurement
    + QED-prediction tension + QED-scale containment + classical
    falsification into a single witness.

    ### The chain

    1. **Cs/Rb α-tension** (`electron_ae_qed_tension`): measured Fan
       2023 a_e and the QED prediction have *disjoint* 1σ intervals
       — the ≈3.9σ tension is real at the measurement-band level.

    2. **QED-scale containment of measurement** (`electron_ae_consistent_with_qed_bound`):
       Fan a_e falls in the wide QED window `[0.001159, 0.001160]`.

    3. **QED-scale containment of theory** (`electron_ae_qed_in_bound`):
       the QED prediction itself also falls in that window — both
       measurement and theory agree to ~6 sig figs.

    4. **Classical Dirac falsification** (`electron_ae_falsifies_classical`):
       a_e = 0 (Dirac equation) is rejected by the measurement at
       ~millions of sigma — quantum loop corrections are *real*.

    Chain depth: 4 named cross-references → bundle. -/
theorem electron_ae_long_chain_QED_with_tension_bundle :
    electron_ae_measured.disjointFrom electron_ae_qed ∧
    electron_ae_measured.consistentWith
      (Set.Icc (1159 / 1000000 : ℝ) (1160 / 1000000)) ∧
    electron_ae_qed.consistentWith
      (Set.Icc (1159 / 1000000 : ℝ) (1160 / 1000000)) ∧
    ¬ electron_ae_measured.consistentWith (Set.Icc (0 : ℝ) 0) :=
  ⟨electron_ae_qed_tension,
   electron_ae_consistent_with_qed_bound,
   electron_ae_qed_in_bound,
   electron_ae_falsifies_classical⟩

#check electron_ae_long_chain_QED_with_tension_bundle
#check electron_ae_tension_exceeds_3sigma
#check electron_ae_qed_tension_2sigma

/-! ## Pass 22: the Schwinger term, derived — the file's first `_derived` lock

`a_e = α/(2π) ≈ 0.00116` (Schwinger 1948) had appeared in this file only as
prose. The two theorems below make it load-bearing: the one-loop QED
prediction, evaluated at the CODATA-2022 fine-structure constant (imported
from `FundamentalConstantsTest`), lands in a kernel-checked band and
reproduces the Fan 2023 measurement to `< 2×10⁻⁶` (0.16% relative). -/

/-- The CODATA-2022 fine-structure constant as the exact reciprocal of the
    `alpha_inverse_codata2022` Measurement literal: `α = 1/137.035999177`.
    Exact rational; the α-literal itself is a measured CODATA value (not
    SI-exact). -/
noncomputable def alphaCODATA2022 : ℝ :=
  1 / (alpha_inverse_codata2022.value : ℝ)

/-- **Schwinger's one-loop term lands in `(0.0011614, 0.0011615)`** —
    `α/(2π)` at the CODATA-2022 `α`, bracketed via the d4 π bounds
    (π-sensitivity ≈ 3.7×10⁻⁸ — about a third of the 10⁻⁷ band width; the
    d4 bounds clear the tight lower edge by ≈ 4.4×10⁻⁸). -/
theorem schwinger_term_in_band :
    (11614 / 10 ^ 7 : ℝ) < alphaCODATA2022 / (2 * Real.pi) ∧
    alphaCODATA2022 / (2 * Real.pi) < 11615 / 10 ^ 7 := by
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hπpos : (0 : ℝ) < 2 * Real.pi := by positivity
  constructor
  · rw [lt_div_iff₀ hπpos, hα]
    nlinarith [Real.pi_lt_d4]
  · rw [div_lt_iff₀ hπpos, hα]
    nlinarith [Real.pi_gt_d4]

/-- **One-loop QED reproduces the most precise measurement in physics to
    0.15%:** `|a_e^{Fan 2023} − α/(2π)| < 2×10⁻⁶` (the proved bound is 0.17%
    relative; the actual residual is 0.15%). The residual
    (≈ 1.76×10⁻⁶) is the genuine higher-order QED content — two- through
    five-loop terms, 12672 Feynman diagrams at 10th order (Aoyama et al.),
    NOT formalized here; this lock prices exactly the one-loop reach.
    Flipping the measured literal or the α literal breaks it. -/
theorem schwinger_term_matches_measured :
    |(electron_ae_measured.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)| <
      2 / 10 ^ 6 := by
  have h := schwinger_term_in_band
  rw [abs_lt]
  have hval : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  rw [hval]
  constructor <;> linarith [h.1, h.2]

/-- **The one-loop term OVERSHOOTS the measurement — an honest-negation lock**
    (s711 pass 27). At the encoded CODATA-2022 `α`, Schwinger's `α/(2π)`
    strictly exceeds the measured `a_e` — by more than `10⁷` measurement
    sigmas (`1.4×10⁷σ` fails, so `10⁷` is the honest round exponent) — and the
    kernel brackets the residual: `α/(2π) − a_e^{meas} ∈ (1.748, 1.848)×10⁻⁶`,
    a strictly negative net correction beyond one loop. This certifies that
    the **net higher-order (beyond one-loop) contribution is negative** (the
    interval brackets the known `−1.772×10⁻⁶` two-loop term plus the
    `+1.5×10⁻⁸` three-loop term); it does NOT claim the two-loop coefficient
    alone. One-loop alone also sits outside the file's QED window
    `[0.001159, 0.001160]`. Scope: all statements at the encoded CODATA-2022
    `α` (pass-22 idiom). -/
theorem schwinger_one_loop_overshoots :
    (electron_ae_measured.value : ℝ) < alphaCODATA2022 / (2 * Real.pi) ∧
    (electron_ae_measured.value : ℝ) + 10 ^ 7 * electron_ae_measured.uncertainty
        < alphaCODATA2022 / (2 * Real.pi) ∧
    (174781941 / 10 ^ 14 : ℝ)
        < alphaCODATA2022 / (2 * Real.pi) - electron_ae_measured.value ∧
    alphaCODATA2022 / (2 * Real.pi) - (electron_ae_measured.value : ℝ)
        < 184781941 / 10 ^ 14 := by
  have h := schwinger_term_in_band
  have hval : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  have hunc : (electron_ae_measured.uncertainty : ℝ) = 13 / 100000000000000 := by
    simp [electron_ae_measured]
  refine ⟨by rw [hval]; linarith [h.1], ?_,
    by rw [hval]; linarith [h.1], by rw [hval]; linarith [h.2]⟩
  rw [hval, hunc]
  linarith [h.1]

/-! ## Pass 28: the two-loop rung — Petermann-Sommerfield, derived -/

/-- The Petermann (Helv. Phys. Acta 30, 407, 1957) / Sommerfield (Phys. Rev.
    107, 328, 1957) two-loop QED coefficient
    A₁⁽⁴⁾ = 197/144 + π²/12 − (π²/2)·ln 2 + (3/4)·ζ(3) = −0.328478965579…,
    encoded as the truncated 12-digit CITED literal (exact rational; matches
    the analytic form to 1.9×10⁻¹³). The analytic closed form is cited, NOT
    formalized: this literal is asserted. -/
def qedTwoLoopCoeff : ℚ := -328478965579 / 10 ^ 12

/-- **Two-loop QED sum lands in `(0.0011596372, 0.0011596377)`** — `α/(2π)` +
    c₂·(α/π)² at the encoded CODATA-2022 `α`, bracketed via the **d6** π
    bounds. d4 is INSUFFICIENT here: π-sensitivity ≈ 3.7×10⁻⁴ smears a
    10⁻⁴-wide π window into ±3.7×10⁻⁸ — wider than the ≈5.2×10⁻⁹ margin the
    residual lock needs; d6 smears only ±3.7×10⁻¹⁰ (band-edge margins
    9.9×10⁻¹¹ lower, 3.2×10⁻¹¹ upper at the d6 endpoints). -/
theorem two_loop_sum_in_band :
    (11596372 / 10 ^ 10 : ℝ) <
        alphaCODATA2022 / (2 * Real.pi)
          + (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 ∧
    alphaCODATA2022 / (2 * Real.pi)
          + (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2
        < 11596377 / 10 ^ 10 := by
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hrw : alphaCODATA2022 / (2 * Real.pi)
        + (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2
      = (alphaCODATA2022 * Real.pi
          + 2 * (qedTwoLoopCoeff : ℝ) * alphaCODATA2022 ^ 2) / (2 * Real.pi ^ 2) := by
    have := Real.pi_ne_zero
    field_simp
  have h2π : (0 : ℝ) < 2 * Real.pi ^ 2 := by positivity
  rw [hrw, hα]
  constructor
  · rw [lt_div_iff₀ h2π]
    simp only [qedTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]
  · rw [div_lt_iff₀ h2π]
    simp only [qedTwoLoopCoeff]
    push_cast
    nlinarith [Real.pi_gt_d6, Real.pi_lt_d6]

/-- **Two loops of QED reproduce the most precise measurement in physics to
    2×10⁻⁸ (17 ppb relative):** `|a_e^{Fan 2023} − (α/(2π) + c₂(α/π)²)| < 2×10⁻⁸`.
    The actual residual is +1.475×10⁻⁸, which matches the Laporta-Remiddi
    three-loop term 1.181241456·(α/π)³ ≈ +1.480×10⁻⁸ *to within the four-loop
    term* (≈ −5.6×10⁻¹¹) — NOT "precisely": three- and four-loop values are
    cited prose here, not formalized. DERIVED: the inequality, from the
    encoded a_e / α literals and d6 π bounds. ASSERTED: the c₂ literal
    (analytic form cited). Flip test: a c₂ third-decimal typo (shifts the
    sum ≈5×10⁻⁹ — the whole margin), a measured-literal digit slip, or
    retreating to d4 π bounds each break the proof; dropping c₂ misses by
    89×. Extends the pass-22 one-loop lock (2×10⁻⁶) by two orders of
    magnitude; no committed band widened. -/
theorem two_loop_qed_residual_derived :
    |(electron_ae_measured.value : ℝ) -
        (alphaCODATA2022 / (2 * Real.pi)
          + (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)| <
      2 / 10 ^ 8 := by
  have h := two_loop_sum_in_band
  have hval : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  rw [abs_lt, hval]
  constructor <;> linarith [h.1, h.2]

/-- The two-loop QED formula `α/(2π) + c₂(α/π)²` lies inside the `ElectronGMinus2Test`
theoretical bound `[0.001159, 0.001160]` and matches both the Fan et al. 2023 measurement
and the Aoyama et al. 2019 5-loop QED prediction to within `2 × 10⁻⁸`. -/
theorem electron_ae_two_loop_band_matches_derived :
    alphaCODATA2022 / (2 * Real.pi) +
      (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 ∈
      TestablePrediction.theoreticalBound (alpha := ElectronGMinus2Test) ∧
    |(electron_ae_measured.value : ℝ) -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)| < 2 / 10 ^ 8 ∧
    |(electron_ae_qed.value : ℝ) -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)| < 2 / 10 ^ 8 := by
  have h2 := two_loop_sum_in_band
  have hqed : (electron_ae_qed.value : ℝ) = 115965218161 / 100000000000000 := by
    simp [electron_ae_qed]
  refine ⟨?_, two_loop_qed_residual_derived, ?_⟩
  · change _ ∈ Set.Icc (1159 / 1000000 : ℝ) (1160 / 1000000)
    rw [Set.mem_Icc]
    constructor <;> linarith [h2.1, h2.2]
  · rw [abs_lt, hqed]
    constructor <;> linarith [h2.1, h2.2]

/-- The one-loop Schwinger term `α/(2π)` overshoots the `ElectronGMinus2Test` window
`[0.001159, 0.001160]`, and adding the negative two-loop Sommerfeld-Petermann shift
`c₂(α/π)²` pulls the prediction strictly down into `ElectronGMinus2Test.theoreticalBound`,
bracketing `electron_ae_measured` between two-loop and one-loop QED. -/
theorem electron_ae_schwinger_shift_matches_derived :
    alphaCODATA2022 / (2 * Real.pi) ∉
      TestablePrediction.theoreticalBound (alpha := ElectronGMinus2Test) ∧
    alphaCODATA2022 / (2 * Real.pi) +
      (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 ∈
      TestablePrediction.theoreticalBound (alpha := ElectronGMinus2Test) ∧
    alphaCODATA2022 / (2 * Real.pi) +
      (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 <
      (electron_ae_measured.value : ℝ) - electron_ae_measured.uncertainty ∧
    (electron_ae_measured.value : ℝ) + electron_ae_measured.uncertainty <
      alphaCODATA2022 / (2 * Real.pi) := by
  have h1 := schwinger_term_in_band
  have h2 := two_loop_sum_in_band
  have hmeas : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  have hunc : (electron_ae_measured.uncertainty : ℝ) = 13 / 100000000000000 := by
    simp [electron_ae_measured]
  refine ⟨?_, electron_ae_two_loop_band_matches_derived.1, ?_, ?_⟩
  · change ¬ (alphaCODATA2022 / (2 * Real.pi) ∈ Set.Icc (1159 / 1000000 : ℝ) (1160 / 1000000))
    rw [Set.mem_Icc]
    intro hmem
    linarith [h1.1, hmem.2]
  · rw [hmeas, hunc]
    linarith [h2.2]
  · rw [hmeas, hunc]
    linarith [h1.1]

/-- Laporta-Remiddi (Phys. Lett. B 379, 283, 1996) analytic three-loop QED
    coefficient `A₁⁽⁶⁾ = 1.181241456…`, encoded as the 10-significant-figure
    rational literal. -/
def eg2_w6_qedThreeLoopCoeff : ℚ := 1181241456 / 10 ^ 9

/-- Three-loop QED universal series `α/(2π) + c₂(α/π)² + c₃(α/π)³` evaluated at
    `alphaCODATA2022`. -/
noncomputable def eg2_w6_threeLoopSum : ℝ :=
  alphaCODATA2022 / (2 * Real.pi) +
    (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 +
    (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3

/-- The CODATA-2018 fine-structure constant `α₂₀₁₈ = 1 / 137.035999084` from
    `alpha_inverse_codata2018`. -/
noncomputable def eg2_w6_alphaCODATA2018 : ℝ :=
  1 / (alpha_inverse_codata2018.value : ℝ)

/-- Adding the positive Laporta-Remiddi three-loop term `c₃(α/π)³` to the
    two-loop QED sum keeps `eg2_w6_threeLoopSum` inside
    `ElectronGMinus2Test.theoreticalBound` (`[0.001159, 0.001160]`) and tightens
    agreement with both `electron_ae_measured` and `electron_ae_qed` from the
    two-loop residual (`> 1.4 × 10⁻⁸`) to within `10⁻⁹`. -/
theorem eg2_w6_three_loop_qed_matches_derived :
    eg2_w6_threeLoopSum ∈
      TestablePrediction.theoreticalBound (alpha := ElectronGMinus2Test) ∧
    (14 / 10 ^ 9 : ℝ) <
      (electron_ae_measured.value : ℝ) -
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∧
    |(electron_ae_measured.value : ℝ) - eg2_w6_threeLoopSum| < 1 / 10 ^ 9 ∧
    |(electron_ae_qed.value : ℝ) - eg2_w6_threeLoopSum| < 1 / 10 ^ 9 := by
  have h2 := two_loop_sum_in_band
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hπpos : (0 : ℝ) < Real.pi := Real.pi_pos
  have hπ3pos : (0 : ℝ) < Real.pi ^ 3 := by positivity
  have h3_lo : (147 / 10 ^ 10 : ℝ) <
      (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 := by
    rw [div_pow, ← mul_div_assoc, lt_div_iff₀ hπ3pos, hα]
    simp only [eg2_w6_qedThreeLoopCoeff]
    push_cast
    have hπu := Real.pi_lt_d6
    have hπ_nonneg : (0 : ℝ) ≤ Real.pi := Real.pi_pos.le
    have hπ3_bound := pow_le_pow_left₀ hπ_nonneg hπu.le 3
    linarith
  have h3_hi : (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 <
      149 / 10 ^ 10 := by
    rw [div_pow, ← mul_div_assoc, div_lt_iff₀ hπ3pos, hα]
    simp only [eg2_w6_qedThreeLoopCoeff]
    push_cast
    have hπl := Real.pi_gt_d6
    have hπ3_bound := pow_le_pow_left₀ (by norm_num) hπl.le 3
    linarith
  have hmeas : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  have hqed : (electron_ae_qed.value : ℝ) = 115965218161 / 100000000000000 := by
    simp [electron_ae_qed]
  refine ⟨?_, ?_, ?_, ?_⟩
  · change eg2_w6_threeLoopSum ∈ Set.Icc (1159 / 1000000 : ℝ) (1160 / 1000000)
    rw [Set.mem_Icc]
    unfold eg2_w6_threeLoopSum
    constructor <;> linarith [h2.1, h2.2, h3_lo, h3_hi]
  · rw [hmeas]
    linarith [h2.2]
  · rw [abs_lt, hmeas]
    unfold eg2_w6_threeLoopSum
    constructor <;> linarith [h2.1, h2.2, h3_lo, h3_hi]
  · rw [abs_lt, hqed]
    unfold eg2_w6_threeLoopSum
    constructor <;> linarith [h2.1, h2.2, h3_lo, h3_hi]

/-- Evaluating the one-loop Schwinger formula `α/(2π)` at `eg2_w6_alphaCODATA2018`
    versus `alphaCODATA2022` produces a positive shift bracketed in
    `(7.8 × 10⁻¹³, 7.9 × 10⁻¹³)`, matching the sign and scale of the
    `electron_ae_qed` vs `electron_ae_measured` shift (`1.02 × 10⁻¹²`). -/
theorem eg2_w6_alpha_shift_tension_matches_derived :
    (78 / 10 ^ 14 : ℝ) <
      eg2_w6_alphaCODATA2018 / (2 * Real.pi) - alphaCODATA2022 / (2 * Real.pi) ∧
    eg2_w6_alphaCODATA2018 / (2 * Real.pi) - alphaCODATA2022 / (2 * Real.pi) <
      79 / 10 ^ 14 ∧
    eg2_w6_alphaCODATA2018 / (2 * Real.pi) - alphaCODATA2022 / (2 * Real.pi) <
      (electron_ae_qed.value : ℝ) - (electron_ae_measured.value : ℝ) ∧
    electron_ae_measured.disjointFrom electron_ae_qed := by
  have hα22 : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hα18 : eg2_w6_alphaCODATA2018 = 10 ^ 9 / 137035999084 := by
    unfold eg2_w6_alphaCODATA2018
    simp only [alpha_inverse_codata2018]
    push_cast
    norm_num
  have h2π : (0 : ℝ) < 2 * Real.pi := by positivity
  have hdiff : eg2_w6_alphaCODATA2018 / (2 * Real.pi) - alphaCODATA2022 / (2 * Real.pi) =
      (eg2_w6_alphaCODATA2018 - alphaCODATA2022) / (2 * Real.pi) := by ring
  have hlo : (78 / 10 ^ 14 : ℝ) <
      eg2_w6_alphaCODATA2018 / (2 * Real.pi) - alphaCODATA2022 / (2 * Real.pi) := by
    rw [hdiff, lt_div_iff₀ h2π, hα18, hα22]
    nlinarith [Real.pi_lt_d4]
  have hhi : eg2_w6_alphaCODATA2018 / (2 * Real.pi) - alphaCODATA2022 / (2 * Real.pi) <
      79 / 10 ^ 14 := by
    rw [hdiff, div_lt_iff₀ h2π, hα18, hα22]
    nlinarith [Real.pi_gt_d4]
  have hmeas : (electron_ae_measured.value : ℝ) = 115965218059 / 100000000000000 := by
    simp [electron_ae_measured]
  have hqed : (electron_ae_qed.value : ℝ) = 115965218161 / 100000000000000 := by
    simp [electron_ae_qed]
  refine ⟨hlo, hhi, ?_, electron_ae_qed_tension⟩
  rw [hmeas, hqed]
  linarith [hhi]

/-- The electron gyromagnetic factor `g = 2 (1 + a_e)` as a function of the
    anomalous magnetic moment `a_e`. -/
noncomputable def eg2_electronGFactor (ae : ℝ) : ℝ := 2 * (1 + ae)

/-- **Derived Dirac gyromagnetic baseline `g(0) = 2`, alternating loop bracket, and strict 1→2→3-loop residual convergence.**
    Proves that `eg2_electronGFactor 0 = 2` (tree-level Dirac value) and
    `(eg2_electronGFactor a_e − 2) / 2 = a_e`, that the Fan 2023 measurement is
    strictly bracketed between two-loop QED (below) and one-loop Schwinger QED (above),
    and that the absolute residual `|a_e^{meas} − a_e^{(n)}|` strictly decreases at
    each loop order from 1-loop to 2-loop to 3-loop. -/
theorem eg2_dirac_gyromagnetic_and_loop_hierarchy_matches_derived :
    eg2_electronGFactor 0 = 2 ∧
    (eg2_electronGFactor (electron_ae_measured.value : ℝ) - 2) / 2 =
      (electron_ae_measured.value : ℝ) ∧
    alphaCODATA2022 / (2 * Real.pi) +
      (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 <
      (electron_ae_measured.value : ℝ) ∧
    (electron_ae_measured.value : ℝ) < alphaCODATA2022 / (2 * Real.pi) ∧
    |(electron_ae_measured.value : ℝ) - eg2_w6_threeLoopSum| <
      |(electron_ae_measured.value : ℝ) -
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)| ∧
    |(electron_ae_measured.value : ℝ) -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)| <
      |(electron_ae_measured.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)| := by
  have h3 := eg2_w6_three_loop_qed_matches_derived
  have h2 := two_loop_qed_residual_derived
  have h1 := schwinger_one_loop_overshoots
  have habs2 : (14 / 10 ^ 9 : ℝ) <
      |(electron_ae_measured.value : ℝ) -
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)| :=
    lt_of_lt_of_le h3.2.1 (le_abs_self _)
  have habs1 : (174781941 / 10 ^ 14 : ℝ) <
      |(electron_ae_measured.value : ℝ) - alphaCODATA2022 / (2 * Real.pi)| := by
    rw [abs_sub_comm]
    exact lt_of_lt_of_le h1.2.2.1 (le_abs_self _)
  refine ⟨by unfold eg2_electronGFactor; ring,
    by unfold eg2_electronGFactor; ring,
    by linarith [h3.2.1],
    h1.1,
    by linarith [h3.2.2.1, habs2],
    by linarith [h2, habs1]⟩

/-- **Derived `(3σ, 4σ)` quadrature significance bracket, 2σ disjointness / 3σ overlap, and Dirac falsification lock.**
    Proves that the squared difference between `electron_ae_qed` and `electron_ae_measured`
    is strictly greater than `9 (σ_meas² + σ_qed²)` (`> 3σ` in quadrature) and strictly
    less than `16 (σ_meas² + σ_qed²)` (`< 4σ` in quadrature), that the intervals are
    disjoint at 2σ (`electron_ae_qed_tension_2sigma`) yet overlap at 3σ, and that both
    sit inside `ElectronGMinus2Test.theoreticalBound` while `electron_ae_measured`
    falsifies the tree-level Dirac prediction `[0, 0]`. -/
theorem eg2_quadrature_tension_window_and_falsification_matches_derived :
    9 * ((electron_ae_measured.uncertainty : ℝ) ^ 2 +
      (electron_ae_qed.uncertainty : ℝ) ^ 2) <
      ((electron_ae_qed.value : ℝ) - (electron_ae_measured.value : ℝ)) ^ 2 ∧
    ((electron_ae_qed.value : ℝ) - (electron_ae_measured.value : ℝ)) ^ 2 <
      16 * ((electron_ae_measured.uncertainty : ℝ) ^ 2 +
        (electron_ae_qed.uncertainty : ℝ) ^ 2) ∧
    (electron_ae_measured.value : ℝ) + 2 * electron_ae_measured.uncertainty <
      (electron_ae_qed.value : ℝ) - 2 * electron_ae_qed.uncertainty ∧
    (electron_ae_qed.value : ℝ) - 3 * electron_ae_qed.uncertainty <
      (electron_ae_measured.value : ℝ) + 3 * electron_ae_measured.uncertainty ∧
    TestablePrediction.isConsistent (alpha := ElectronGMinus2Test) ∧
    electron_ae_qed.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) ∧
    ¬ electron_ae_measured.consistentWith (Set.Icc (0 : ℝ) 0) := by
  refine ⟨electron_ae_tension_exceeds_3sigma, ?_,
    electron_ae_qed_tension_2sigma, ?_,
    electronGMinus2Test_consistent,
    electron_ae_qed_in_bound,
    electron_ae_falsifies_classical⟩
  · simp only [electron_ae_measured, electron_ae_qed]
    push_cast; norm_num
  · simp only [electron_ae_measured, electron_ae_qed]
    push_cast; norm_num

/-- **Derived gyromagnetic difference linearity `g(a) - g(b) = 2(a - b)`, 5-loop vs Fan 2023 `g`-shift `204 × 10⁻¹⁴`, and `10⁻¹²` `g`-factor enclosures.**
    Proves that `eg2_electronGFactor a - eg2_electronGFactor b = 2 * (a - b)`, that the
    5-loop QED vs Fan 2023 gyromagnetic discrepancy is `204 / 10 ^ 14`, and that
    `g_meas` and `g_qed` lie in adjacent bilateral rational intervals of width `10⁻¹²`
    alongside `ElectronGMinus2Test` consistency. -/
theorem eg2_w14_gyromagnetic_factor_window_and_shift_matches_derived :
    (∀ a b : ℝ, eg2_electronGFactor a - eg2_electronGFactor b = 2 * (a - b)) ∧
    eg2_electronGFactor electron_ae_qed.value -
      eg2_electronGFactor electron_ae_measured.value = 204 / 10 ^ 14 ∧
    eg2_electronGFactor electron_ae_measured.value ∈
      Set.Icc (2002319304361 / 10 ^ 12 : ℝ) (2002319304362 / 10 ^ 12) ∧
    eg2_electronGFactor electron_ae_qed.value ∈
      Set.Icc (2002319304363 / 10 ^ 12 : ℝ) (2002319304364 / 10 ^ 12) ∧
    TestablePrediction.isConsistent (alpha := ElectronGMinus2Test) := by
  refine ⟨fun a b => by unfold eg2_electronGFactor; ring,
    by unfold eg2_electronGFactor; simp [electron_ae_qed, electron_ae_measured]; norm_num,
    by unfold eg2_electronGFactor; rw [Set.mem_Icc]; simp [electron_ae_measured]; norm_num,
    by unfold eg2_electronGFactor; rw [Set.mem_Icc]; simp [electron_ae_qed]; norm_num,
    electronGMinus2Test_consistent⟩

/-- **Derived pure 3-loop Laporta–Remiddi increment `[147 × 10⁻¹⁰, 149 × 10⁻¹⁰]`, CODATA `α⁻¹` shift `93 × 10⁻⁹`, and 1σ span lock.**
    Proves the algebraic isolation of the 3-loop QED term `C₃ (α/π)³` from `eg2_w6_threeLoopSum`,
    brackets that increment in `[147 / 10 ^ 10, 149 / 10 ^ 10]`, and links the exact
    CODATA 2022 vs 2018 inverse fine-structure shift `93 / 10 ^ 9` and combined 1σ
    uncertainty span `36 / 10 ^ 14` to the `electron_ae_qed` consistency witness. -/
theorem eg2_w14_three_loop_increment_and_fine_structure_ratio_matches_derived :
    eg2_w6_threeLoopSum -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 ∧
    eg2_w6_threeLoopSum -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (147 / 10 ^ 10 : ℝ) (149 / 10 ^ 10) ∧
    (alpha_inverse_codata2022.value : ℝ) - alpha_inverse_codata2018.value = 93 / 10 ^ 9 ∧
    (electron_ae_measured.uncertainty : ℝ) + electron_ae_qed.uncertainty = 36 / 10 ^ 14 ∧
    electron_ae_qed.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) := by
  have hinc : eg2_w6_threeLoopSum -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 := by
    unfold eg2_w6_threeLoopSum; ring
  have hα : alphaCODATA2022 = 10 ^ 9 / 137035999177 := by
    unfold alphaCODATA2022
    simp only [alpha_inverse_codata2022]
    push_cast
    norm_num
  have hπpos : (0 : ℝ) < Real.pi := Real.pi_pos
  have hπ3pos : (0 : ℝ) < Real.pi ^ 3 := by positivity
  have h3_lo : (147 / 10 ^ 10 : ℝ) ≤
      (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 := by
    rw [div_pow, ← mul_div_assoc, le_div_iff₀ hπ3pos, hα]
    simp only [eg2_w6_qedThreeLoopCoeff]
    push_cast
    have hπu := Real.pi_lt_d6
    have hπ_nonneg : (0 : ℝ) ≤ Real.pi := Real.pi_pos.le
    have hπ3_bound := pow_le_pow_left₀ hπ_nonneg hπu.le 3
    linarith
  have h3_hi : (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 ≤
      149 / 10 ^ 10 := by
    rw [div_pow, ← mul_div_assoc, div_le_iff₀ hπ3pos, hα]
    simp only [eg2_w6_qedThreeLoopCoeff]
    push_cast
    have hπl := Real.pi_gt_d6
    have hπ3_bound := pow_le_pow_left₀ (by norm_num) hπl.le 3
    linarith
  refine ⟨hinc, ?_,
    by simp [alpha_inverse_codata2022, alpha_inverse_codata2018]; norm_num,
    by simp [electron_ae_measured, electron_ae_qed]; norm_num,
    electron_ae_qed_in_bound⟩
  rw [hinc, Set.mem_Icc]
  exact ⟨h3_lo, h3_hi⟩

/-- **Derived 3-loop QED window `[11596519 × 10⁻¹⁰, 11596526 × 10⁻¹⁰]` and net post-Schwinger
    2+3-loop radiative shift `[-18481 × 10⁻¹⁰, -17474 × 10⁻¹⁰]`.**
    Proves the algebraic decomposition of `eg2_w6_threeLoopSum - α/(2π)` into the sum of
    the 2-loop Sommerfield–Petermann and 3-loop Laporta–Remiddi terms, encloses
    `eg2_w6_threeLoopSum` in `[11596519 / 10 ^ 10, 11596526 / 10 ^ 10]`, encloses the
    net post-Schwinger shift in `[-18481 / 10 ^ 10, -17474 / 10 ^ 10]`, and conjoins
    `ElectronGMinus2Test` consistency. -/
theorem eg2_w18_three_loop_window_and_post_schwinger_shift_matches_derived :
    eg2_w6_threeLoopSum - alphaCODATA2022 / (2 * Real.pi) =
      (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2 +
        (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 ∧
    eg2_w6_threeLoopSum ∈
      Set.Icc (11596519 / 10 ^ 10 : ℝ) (11596526 / 10 ^ 10) ∧
    eg2_w6_threeLoopSum - alphaCODATA2022 / (2 * Real.pi) ∈
      Set.Icc (-18481 / 10 ^ 10 : ℝ) (-17474 / 10 ^ 10) ∧
    TestablePrediction.isConsistent (alpha := ElectronGMinus2Test) := by
  have h1 := schwinger_term_in_band
  have h2 := two_loop_sum_in_band
  have h3 := (Set.mem_Icc.mp
    eg2_w14_three_loop_increment_and_fine_structure_ratio_matches_derived.2.1)
  have hsum : eg2_w6_threeLoopSum =
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) +
      (eg2_w6_threeLoopSum -
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)) := by ring
  refine ⟨by unfold eg2_w6_threeLoopSum; ring, ?_, ?_, electronGMinus2Test_consistent⟩
  · rw [Set.mem_Icc]
    constructor <;> linarith [hsum, h2.1, h2.2, h3.1, h3.2]
  · rw [Set.mem_Icc]
    constructor <;> linarith [hsum, h1.1, h1.2, h2.1, h2.2, h3.1, h3.2]

/-- **Derived 3-loop gyromagnetic factor enclosure and sub-ppt relative uncertainties
    of Fan 2023 (`0.112` ppt) and 5-loop QED (`0.198` ppt).**
    Proves `g(a_e^{(3)}) - 2 = 2 a_e^{(3)}`, encloses `eg2_electronGFactor eg2_w6_threeLoopSum`
    in `[20023193038 / 10 ^ 10, 20023193052 / 10 ^ 10]`, brackets the relative uncertainty
    `σ_meas / a_e^meas` in `[112 / 10 ^ 12, 113 / 10 ^ 12]` and `σ_QED / a_e^QED` in
    `[198 / 10 ^ 12, 199 / 10 ^ 12]`, and conjoins `electron_ae_qed_in_bound`. -/
theorem eg2_w18_gyromagnetic_three_loop_and_sub_ppt_precision_matches_derived :
    eg2_electronGFactor eg2_w6_threeLoopSum - 2 = 2 * eg2_w6_threeLoopSum ∧
    eg2_electronGFactor eg2_w6_threeLoopSum ∈
      Set.Icc (20023193038 / 10 ^ 10 : ℝ) (20023193052 / 10 ^ 10) ∧
    (electron_ae_measured.uncertainty : ℝ) / electron_ae_measured.value ∈
      Set.Icc (112 / 10 ^ 12 : ℝ) (113 / 10 ^ 12) ∧
    (electron_ae_qed.uncertainty : ℝ) / electron_ae_qed.value ∈
      Set.Icc (198 / 10 ^ 12 : ℝ) (199 / 10 ^ 12) ∧
    electron_ae_qed.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) := by
  have h3 := (Set.mem_Icc.mp
    eg2_w18_three_loop_window_and_post_schwinger_shift_matches_derived.2.1)
  refine ⟨by unfold eg2_electronGFactor; ring, ?_, ?_, ?_, electron_ae_qed_in_bound⟩
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc]
    constructor <;> linarith [h3.1, h3.2]
  · rw [Set.mem_Icc]
    simp only [electron_ae_measured]
    norm_num
  · rw [Set.mem_Icc]
    simp only [electron_ae_qed]
    norm_num

/-- **Derived Fan 2023 residual above the 3-loop QED sum and gyromagnetic factor gap.**
    Proves the additive residual split
    `a_e^meas - a_e^{(3)} = (a_e^meas - a_e^QED) + (a_e^QED - a_e^{(3)})` and the
    gyromagnetic difference identity `g(a_e^meas) - g(a_e^{(3)}) = 2 (a_e^meas - a_e^{(3)})`,
    encloses `a_e^meas - a_e^{(3)}` in `[-41941 / 10 ^ 14, 28059 / 10 ^ 14]` and
    `g(a_e^meas) - g(a_e^{(3)})` in `[-83882 / 10 ^ 14, 56118 / 10 ^ 14]`, and conjoins
    `ElectronGMinus2Test` consistency. -/
theorem eg2_w22_measured_three_loop_residual_and_gyromagnetic_gap_matches_derived :
    (electron_ae_measured.value : ℝ) - eg2_w6_threeLoopSum =
      ((electron_ae_measured.value : ℝ) - electron_ae_qed.value) +
        ((electron_ae_qed.value : ℝ) - eg2_w6_threeLoopSum) ∧
    eg2_electronGFactor electron_ae_measured.value -
      eg2_electronGFactor eg2_w6_threeLoopSum =
      2 * ((electron_ae_measured.value : ℝ) - eg2_w6_threeLoopSum) ∧
    (electron_ae_measured.value : ℝ) - eg2_w6_threeLoopSum ∈
      Set.Icc (-41941 / 10 ^ 14 : ℝ) (28059 / 10 ^ 14) ∧
    eg2_electronGFactor electron_ae_measured.value -
      eg2_electronGFactor eg2_w6_threeLoopSum ∈
      Set.Icc (-83882 / 10 ^ 14 : ℝ) (56118 / 10 ^ 14) ∧
    TestablePrediction.isConsistent (alpha := ElectronGMinus2Test) := by
  have h3 := (Set.mem_Icc.mp
    eg2_w18_three_loop_window_and_post_schwinger_shift_matches_derived.2.1)
  have hm : (electron_ae_measured.value : ℝ) = 115965218059 / 10 ^ 14 := by
    simp [electron_ae_measured]; norm_num
  refine ⟨by ring, by unfold eg2_electronGFactor; ring, ?_, ?_, electronGMinus2Test_consistent⟩
  · rw [Set.mem_Icc, hm]
    constructor <;> linarith [h3.1, h3.2]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc, hm]
    constructor <;> linarith [h3.1, h3.2]

/-- **Derived `30 × 10⁻¹⁴` 2σ separation, `6 × 10⁻¹⁴` 3σ overlap between Fan 2023 and
    5-loop QED, and 3-loop Laporta–Remiddi excess over the QED–experiment discrepancy.**
    Proves that the 2σ intervals of `electron_ae_qed` and `electron_ae_measured` remain
    separated by `30 / 10 ^ 14` while their 3σ intervals overlap by `6 / 10 ^ 14`,
    encloses the excess of the 3-loop Laporta–Remiddi term over `a_e^QED - a_e^meas`
    in `[1469898 / 10 ^ 14, 1489898 / 10 ^ 14]`, and conjoins `electron_ae_consistent_with_qed_bound`. -/
theorem eg2_w22_two_sigma_gap_three_sigma_overlap_and_laporta_excess_matches_derived :
    ((electron_ae_qed.value : ℝ) - 2 * electron_ae_qed.uncertainty) -
      ((electron_ae_measured.value : ℝ) + 2 * electron_ae_measured.uncertainty) =
      30 / 10 ^ 14 ∧
    ((electron_ae_measured.value : ℝ) + 3 * electron_ae_measured.uncertainty) -
      ((electron_ae_qed.value : ℝ) - 3 * electron_ae_qed.uncertainty) =
      6 / 10 ^ 14 ∧
    (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 -
      ((electron_ae_qed.value : ℝ) - electron_ae_measured.value) ∈
      Set.Icc (1469898 / 10 ^ 14 : ℝ) (1489898 / 10 ^ 14) ∧
    electron_ae_measured.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) := by
  have h14 := eg2_w14_three_loop_increment_and_fine_structure_ratio_matches_derived
  have h3 := Set.mem_Icc.mp h14.2.1
  have hdiff : (electron_ae_qed.value : ℝ) - electron_ae_measured.value = 102 / 10 ^ 14 := by
    simp [electron_ae_qed, electron_ae_measured]; norm_num
  refine ⟨by simp [electron_ae_qed, electron_ae_measured]; norm_num,
    by simp [electron_ae_qed, electron_ae_measured]; norm_num,
    ?_, electron_ae_consistent_with_qed_bound⟩
  rw [Set.mem_Icc, ← h14.1, hdiff]
  constructor <;> linarith [h3.1, h3.2]

/-- **Derived 5-loop QED residual above the 3-loop QED sum and gyromagnetic factor gap.**
    Proves the additive residual split
    `a_e^QED - a_e^{(3)} = (a_e^QED - a_e^meas) + (a_e^meas - a_e^{(3)})` and the
    gyromagnetic difference identity `g(a_e^QED) - g(a_e^{(3)}) = 2 (a_e^QED - a_e^{(3)})`,
    encloses `a_e^QED - a_e^{(3)}` in `[-41839 / 10 ^ 14, 28161 / 10 ^ 14]` and
    `g(a_e^QED) - g(a_e^{(3)})` in `[-83678 / 10 ^ 14, 56322 / 10 ^ 14]`, and conjoins
    `electron_ae_qed_in_bound`. -/
theorem eg2_w26_five_loop_post_three_loop_residual_and_gyromagnetic_gap_matches_derived :
    (electron_ae_qed.value : ℝ) - eg2_w6_threeLoopSum =
      ((electron_ae_qed.value : ℝ) - electron_ae_measured.value) +
        ((electron_ae_measured.value : ℝ) - eg2_w6_threeLoopSum) ∧
    eg2_electronGFactor electron_ae_qed.value -
      eg2_electronGFactor eg2_w6_threeLoopSum =
      2 * ((electron_ae_qed.value : ℝ) - eg2_w6_threeLoopSum) ∧
    (electron_ae_qed.value : ℝ) - eg2_w6_threeLoopSum ∈
      Set.Icc (-41839 / 10 ^ 14 : ℝ) (28161 / 10 ^ 14) ∧
    eg2_electronGFactor electron_ae_qed.value -
      eg2_electronGFactor eg2_w6_threeLoopSum ∈
      Set.Icc (-83678 / 10 ^ 14 : ℝ) (56322 / 10 ^ 14) ∧
    electron_ae_qed.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) := by
  have h3 := (Set.mem_Icc.mp
    eg2_w18_three_loop_window_and_post_schwinger_shift_matches_derived.2.1)
  have hq : (electron_ae_qed.value : ℝ) = 115965218161 / 10 ^ 14 := by
    simp [electron_ae_qed]; norm_num
  refine ⟨by ring, by unfold eg2_electronGFactor; ring, ?_, ?_, electron_ae_qed_in_bound⟩
  · rw [Set.mem_Icc, hq]
    constructor <;> linarith [h3.1, h3.2]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc, hq]
    constructor <;> linarith [h3.1, h3.2]

/-- **Derived 2-loop gyromagnetic factor shift from the Schwinger term, 2-loop `g`-factor
    window `[20023192744 × 10⁻¹⁰, 20023192754 × 10⁻¹⁰]`, and Fan 2023 / 5-loop QED midpoint.**
    Proves `g(a_e^{(2)}) - g(α/(2π)) = 2 C₂ (α/π)²`, encloses `g(a_e^{(2)})` in
    `[20023192744 / 10 ^ 10, 20023192754 / 10 ^ 10]`, evaluates the exact midpoint
    `(a_e^meas + a_e^QED) / 2 = 11596521811 / 10 ^ 13` and its `g`-factor
    `20023193043622 / 10 ^ 13`, and conjoins `ElectronGMinus2Test` consistency. -/
theorem eg2_w26_schwinger_vs_two_loop_gyromagnetic_shift_and_midpoint_matches_derived :
    eg2_electronGFactor
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) =
      2 * ((qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∧
    eg2_electronGFactor
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (20023192744 / 10 ^ 10 : ℝ) (20023192754 / 10 ^ 10) ∧
    ((electron_ae_measured.value : ℝ) + electron_ae_qed.value) / 2 =
      11596521811 / 10 ^ 13 ∧
    eg2_electronGFactor (((electron_ae_measured.value : ℝ) + electron_ae_qed.value) / 2) =
      20023193043622 / 10 ^ 13 ∧
    TestablePrediction.isConsistent (alpha := ElectronGMinus2Test) := by
  have h2 := two_loop_sum_in_band
  refine ⟨by unfold eg2_electronGFactor; ring, ?_,
    by simp [electron_ae_measured, electron_ae_qed]; norm_num,
    by unfold eg2_electronGFactor; simp [electron_ae_measured, electron_ae_qed]; norm_num,
    electronGMinus2Test_consistent⟩
  unfold eg2_electronGFactor
  rw [Set.mem_Icc]
  constructor <;> linarith [h2.1, h2.2]

/-- **Derived 3-loop gyromagnetic increment `[294 × 10⁻¹⁰, 298 × 10⁻¹⁰]`, 1-loop
    Schwinger `g`-factor window, and 3-loop post-Schwinger gyromagnetic shift.**
    Proves `g(a_e^{(3)}) - g(a_e^{(2)}) = 2 C₃ (α/π)³`, encloses this 3-loop `g`-factor
    increment in `[294 / 10 ^ 10, 298 / 10 ^ 10]`, encloses `g(α/(2π))` in
    `[20023228 / 10 ^ 7, 20023230 / 10 ^ 7]`, proves `g(a_e^{(3)}) - g(α/(2π)) = 2 (a_e^{(3)} - α/(2π))`
    with enclosure `[-36962 / 10 ^ 10, -34948 / 10 ^ 10]`, and conjoins
    `ElectronGMinus2Test` consistency. -/
theorem eg2_w30_three_loop_gyromagnetic_increment_and_schwinger_g_window_matches_derived :
    eg2_electronGFactor eg2_w6_threeLoopSum -
      eg2_electronGFactor
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      2 * ((eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3) ∧
    eg2_electronGFactor eg2_w6_threeLoopSum -
      eg2_electronGFactor
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (294 / 10 ^ 10 : ℝ) (298 / 10 ^ 10) ∧
    eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) ∈
      Set.Icc (20023228 / 10 ^ 7 : ℝ) (20023230 / 10 ^ 7) ∧
    eg2_electronGFactor eg2_w6_threeLoopSum -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) =
      2 * (eg2_w6_threeLoopSum - alphaCODATA2022 / (2 * Real.pi)) ∧
    eg2_electronGFactor eg2_w6_threeLoopSum -
      eg2_electronGFactor (alphaCODATA2022 / (2 * Real.pi)) ∈
      Set.Icc (-36962 / 10 ^ 10 : ℝ) (-34948 / 10 ^ 10) ∧
    TestablePrediction.isConsistent (alpha := ElectronGMinus2Test) := by
  have hc3_eq :=
    eg2_w14_three_loop_increment_and_fine_structure_ratio_matches_derived.1
  have hc3 := Set.mem_Icc.mp
    eg2_w14_three_loop_increment_and_fine_structure_ratio_matches_derived.2.1
  have h1 := schwinger_term_in_band
  have h3 := Set.mem_Icc.mp
    eg2_w18_three_loop_window_and_post_schwinger_shift_matches_derived.2.1
  have hinc :
      eg2_electronGFactor eg2_w6_threeLoopSum -
        eg2_electronGFactor
          (alphaCODATA2022 / (2 * Real.pi) +
            (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
        2 * ((eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3) := by
    unfold eg2_electronGFactor eg2_w6_threeLoopSum; ring
  refine ⟨hinc, ?_, ?_, by unfold eg2_electronGFactor; ring, ?_,
    electronGMinus2Test_consistent⟩
  · rw [Set.mem_Icc, hinc]
    constructor <;> linarith [hc3.1, hc3.2, hc3_eq]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc]
    constructor <;> linarith [h1.1, h1.2]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc]
    constructor <;> linarith [h3.1, h3.2, h1.1, h1.2]

/-- **Derived 5-loop QED post-2-loop residual `[1448161 × 10⁻¹⁴, 1498161 × 10⁻¹⁴]`,
    additive 3-loop + post-3-loop decomposition, and 1σ / 4σ separation-overlap identities.**
    Proves `a_e^QED - a_e^{(2)} = C₃ (α/π)³ + (a_e^QED - a_e^{(3)})`, encloses
    `a_e^QED - a_e^{(2)}` in `[1448161 / 10 ^ 14, 1498161 / 10 ^ 14]`, evaluates the
    exact 1σ gap `66 / 10 ^ 14` and 4σ overlap width `42 / 10 ^ 14` between Fan 2023
    and 5-loop QED, and conjoins `electron_ae_consistent_with_qed_bound`. -/
theorem eg2_w30_five_loop_post_two_loop_residual_and_four_sigma_overlap_matches_derived :
    (electron_ae_qed.value : ℝ) -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 +
        ((electron_ae_qed.value : ℝ) - eg2_w6_threeLoopSum) ∧
    (electron_ae_qed.value : ℝ) -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (1448161 / 10 ^ 14 : ℝ) (1498161 / 10 ^ 14) ∧
    ((electron_ae_qed.value : ℝ) - electron_ae_qed.uncertainty) -
      ((electron_ae_measured.value : ℝ) + electron_ae_measured.uncertainty) =
      66 / 10 ^ 14 ∧
    ((electron_ae_measured.value : ℝ) + 4 * electron_ae_measured.uncertainty) -
      ((electron_ae_qed.value : ℝ) - 4 * electron_ae_qed.uncertainty) =
      42 / 10 ^ 14 ∧
    electron_ae_measured.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) := by
  have h2 := two_loop_sum_in_band
  have hq : (electron_ae_qed.value : ℝ) = 115965218161 / 10 ^ 14 := by
    simp [electron_ae_qed]; norm_num
  refine ⟨by unfold eg2_w6_threeLoopSum; ring, ?_,
    by simp [electron_ae_qed, electron_ae_measured]; norm_num,
    by simp [electron_ae_qed, electron_ae_measured]; norm_num,
    electron_ae_consistent_with_qed_bound⟩
  rw [Set.mem_Icc, hq]
  constructor <;> linarith [h2.1, h2.2]

/-- **Derived Fan 2023 post-2-loop residual `[1448059 × 10⁻¹⁴, 1498059 × 10⁻¹⁴]` and
    gyromagnetic gap `[2896118 × 10⁻¹⁴, 2996118 × 10⁻¹⁴]`.**
    Proves `a_e^meas - a_e^{(2)} = C₃ (α/π)³ + (a_e^meas - a_e^{(3)})` and
    `g(a_e^meas) - g(a_e^{(2)}) = 2 (a_e^meas - a_e^{(2)})`, encloses both in explicit
    width-`5 × 10⁻¹⁰` and width-`10⁻⁹` intervals, and conjoins `ElectronGMinus2Test` consistency. -/
theorem eg2_w34_meas_2loop_matches_derived :
    (electron_ae_measured.value : ℝ) -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      (eg2_w6_qedThreeLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 3 +
        ((electron_ae_measured.value : ℝ) - eg2_w6_threeLoopSum) ∧
    eg2_electronGFactor electron_ae_measured.value -
      eg2_electronGFactor
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      2 * ((electron_ae_measured.value : ℝ) -
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)) ∧
    (electron_ae_measured.value : ℝ) -
      (alphaCODATA2022 / (2 * Real.pi) +
        (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (1448059 / 10 ^ 14 : ℝ) (1498059 / 10 ^ 14) ∧
    eg2_electronGFactor electron_ae_measured.value -
      eg2_electronGFactor
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (2896118 / 10 ^ 14 : ℝ) (2996118 / 10 ^ 14) ∧
    TestablePrediction.isConsistent (alpha := ElectronGMinus2Test) := by
  have h2 := two_loop_sum_in_band
  have hm : (electron_ae_measured.value : ℝ) = 115965218059 / 10 ^ 14 := by
    simp [electron_ae_measured]; norm_num
  refine ⟨by unfold eg2_w6_threeLoopSum; ring, by unfold eg2_electronGFactor; ring, ?_, ?_,
    electronGMinus2Test_consistent⟩
  · rw [Set.mem_Icc, hm]
    constructor <;> linarith [h2.1, h2.2]
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc, hm]
    constructor <;> linarith [h2.1, h2.2]

/-- **Derived 5-loop QED vs 2-loop QED gyromagnetic gap `[2896322 × 10⁻¹⁴, 2996322 × 10⁻¹⁴]`
    and experiment–theory midpoint post-3-loop residual.**
    Proves `g(a_e^QED) - g(a_e^{(2)}) = 2 (a_e^QED - a_e^{(2)})` and encloses it in
    `[2896322 / 10 ^ 14, 2996322 / 10 ^ 14]`, proves that the midpoint post-3-loop
    residual equals the average of the individual residuals and lies in
    `[-4189 / 10 ^ 13, 2811 / 10 ^ 13]`, and conjoins `electron_ae_qed_in_bound`. -/
theorem eg2_w34_qed_2loop_g_matches_derived :
    eg2_electronGFactor electron_ae_qed.value -
      eg2_electronGFactor
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) =
      2 * ((electron_ae_qed.value : ℝ) -
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2)) ∧
    eg2_electronGFactor electron_ae_qed.value -
      eg2_electronGFactor
        (alphaCODATA2022 / (2 * Real.pi) +
          (qedTwoLoopCoeff : ℝ) * (alphaCODATA2022 / Real.pi) ^ 2) ∈
      Set.Icc (2896322 / 10 ^ 14 : ℝ) (2996322 / 10 ^ 14) ∧
    (((electron_ae_measured.value : ℝ) + electron_ae_qed.value) / 2) - eg2_w6_threeLoopSum =
      (((electron_ae_measured.value : ℝ) - eg2_w6_threeLoopSum) +
        ((electron_ae_qed.value : ℝ) - eg2_w6_threeLoopSum)) / 2 ∧
    (((electron_ae_measured.value : ℝ) + electron_ae_qed.value) / 2) - eg2_w6_threeLoopSum ∈
      Set.Icc (-4189 / 10 ^ 13 : ℝ) (2811 / 10 ^ 13) ∧
    electron_ae_qed.consistentWith (Set.Icc (1159 / 1000000) (1160 / 1000000)) := by
  have h2 := two_loop_sum_in_band
  have h3 := (Set.mem_Icc.mp
    eg2_w18_three_loop_window_and_post_schwinger_shift_matches_derived.2.1)
  have hq : (electron_ae_qed.value : ℝ) = 115965218161 / 10 ^ 14 := by
    simp [electron_ae_qed]; norm_num
  have hm : (electron_ae_measured.value : ℝ) = 115965218059 / 10 ^ 14 := by
    simp [electron_ae_measured]; norm_num
  refine ⟨by unfold eg2_electronGFactor; ring, ?_, by ring, ?_, electron_ae_qed_in_bound⟩
  · unfold eg2_electronGFactor
    rw [Set.mem_Icc, hq]
    constructor <;> linarith [h2.1, h2.2]
  · rw [Set.mem_Icc, hm, hq]
    constructor <;> linarith [h3.1, h3.2]

#check alphaCODATA2022
#check schwinger_term_in_band
#check schwinger_term_matches_measured
#check schwinger_one_loop_overshoots
#check qedTwoLoopCoeff
#check two_loop_sum_in_band
#check two_loop_qed_residual_derived
#check electron_ae_two_loop_band_matches_derived
#check electron_ae_schwinger_shift_matches_derived
#check eg2_w6_qedThreeLoopCoeff
#check eg2_w6_threeLoopSum
#check eg2_w6_alphaCODATA2018
#check eg2_w6_three_loop_qed_matches_derived
#check eg2_w6_alpha_shift_tension_matches_derived
#check eg2_electronGFactor
#check eg2_dirac_gyromagnetic_and_loop_hierarchy_matches_derived
#check eg2_quadrature_tension_window_and_falsification_matches_derived
#check eg2_w14_gyromagnetic_factor_window_and_shift_matches_derived
#check eg2_w14_three_loop_increment_and_fine_structure_ratio_matches_derived
#check eg2_w18_three_loop_window_and_post_schwinger_shift_matches_derived
#check eg2_w18_gyromagnetic_three_loop_and_sub_ppt_precision_matches_derived
#check eg2_w22_measured_three_loop_residual_and_gyromagnetic_gap_matches_derived
#check eg2_w22_two_sigma_gap_three_sigma_overlap_and_laporta_excess_matches_derived
#check eg2_w26_five_loop_post_three_loop_residual_and_gyromagnetic_gap_matches_derived
#check eg2_w26_schwinger_vs_two_loop_gyromagnetic_shift_and_midpoint_matches_derived
#check eg2_w30_three_loop_gyromagnetic_increment_and_schwinger_g_window_matches_derived
#check eg2_w30_five_loop_post_two_loop_residual_and_four_sigma_overlap_matches_derived
#check eg2_w34_meas_2loop_matches_derived
#check eg2_w34_qed_2loop_g_matches_derived

assert_pure_kernel electron_ae_two_loop_band_matches_derived
assert_pure_kernel electron_ae_schwinger_shift_matches_derived
assert_pure_kernel eg2_w6_three_loop_qed_matches_derived
assert_pure_kernel eg2_w6_alpha_shift_tension_matches_derived
assert_pure_kernel eg2_dirac_gyromagnetic_and_loop_hierarchy_matches_derived
assert_pure_kernel eg2_quadrature_tension_window_and_falsification_matches_derived
assert_pure_kernel eg2_w14_gyromagnetic_factor_window_and_shift_matches_derived
assert_pure_kernel eg2_w14_three_loop_increment_and_fine_structure_ratio_matches_derived
assert_pure_kernel eg2_w18_three_loop_window_and_post_schwinger_shift_matches_derived
assert_pure_kernel eg2_w18_gyromagnetic_three_loop_and_sub_ppt_precision_matches_derived
assert_pure_kernel eg2_w22_measured_three_loop_residual_and_gyromagnetic_gap_matches_derived
assert_pure_kernel eg2_w22_two_sigma_gap_three_sigma_overlap_and_laporta_excess_matches_derived
assert_pure_kernel eg2_w26_five_loop_post_three_loop_residual_and_gyromagnetic_gap_matches_derived
assert_pure_kernel eg2_w26_schwinger_vs_two_loop_gyromagnetic_shift_and_midpoint_matches_derived
assert_pure_kernel eg2_w30_three_loop_gyromagnetic_increment_and_schwinger_g_window_matches_derived
assert_pure_kernel eg2_w30_five_loop_post_two_loop_residual_and_four_sigma_overlap_matches_derived
assert_pure_kernel eg2_w34_meas_2loop_matches_derived
assert_pure_kernel eg2_w34_qed_2loop_g_matches_derived

end PhysProof


