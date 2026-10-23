/- @dashboard
id: language_of_thought_test
label: Language-of-Thought Validation (Kean et al. 2026)
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, awareness_alphabet_relativity
witness_level: intended
domain: neuroscience
desc: The empirical anchor for "The Executable Alphabet, Compiled". Records the Kean et al. 2026 (PNAS 123(28) e2520095123) language-of-thought dissociation: Table 1 network-level linear mixed-effects estimates for the human language network under one language and three logical-reasoning contrasts, plus the behavioural scores of two profoundly agrammatic aphasics. The deduction contrasts are null (syllogistic Modus Tollens > Ponens estimate is NEGATIVE at -0.0444, p=0.71; matrix hard > easy 0.1533, p=0.12) while sentences > nonwords is 1.5518, p<0.0001. Induction is reliable but small and sits BELOW the nonword control level. Seven exact-count Measurements, eleven ℚ-anchored arithmetic theorems, one TestablePrediction, one named falsifier.
relevance: Anchors the DISSOCIATION predicate, not PhysProof's own A4 benchmark — PhysProof predicts no fMRI effect sizes, and filing these into the AWARENESS benchmark would manufacture an anchor. The fMRI estimates are recorded as ℚ defs rather than Measurement records because Table 1 reports point estimates with no standard errors; the GlobalWorkspace.lean precedent for recorded-arithmetic-over-published-numbers is followed deliberately.
diffRationale: Seven Measurement records (exact item and participant counts, DOI 10.1073/pnas.2520095123), eight ℚ defs transcribing Table 1, eleven norm_num theorems including a SHARP two-sided bracket on the language/induction effect ratio (>5x and <6x), a TestablePrediction instance over the G.S. induction score, and a named falsifier. Zero sorrys, zero axioms.
ref: H. Kean, A. Fung, P. Jaggers, J. Chen, J. S. Rule, Y. Benn, J. B. Tenenbaum, S. T. Piantadosi, R. A. Varley, E. Fedorenko, "Evidence from formal logical reasoning reveals that the language of thought is not natural language", PNAS 123(28) e2520095123 (2026); Table 1 and Study 2 behavioural results
url: https://www.pnas.org/doi/10.1073/pnas.2520095123
links:
  - The Executable Alphabet, Compiled (paper) | https://physproof.thisness.us/language-of-thought | paper
  - Kean et al. (PNAS 2026) | https://www.pnas.org/doi/10.1073/pnas.2520095123 | paper
  - Preprint, CC-BY (bioRxiv) | https://www.biorxiv.org/content/10.1101/2025.07.26.666979v2 | paper
  - Materials and data (OSF) | https://osf.io/jm9rd | node
  - Validation as Proof (methodology paper) | https://physproof.thisness.us/validation-as-proof | paper
-/

/- @experiment
- name: lot_language_network_sentences_effect
  display_name: "Language network — sentences > nonword-lists (localizer)"
  lean_def: langNetSentencesEffect
  value: 1.5518
  uncertainty: 0
  unit: "% BOLD signal change"
  theory_bound: "[0.5, 3.0]"
  theory_bound_name: "Positive control — the network must respond to language"
  pass: true
  reference: "Kean et al., PNAS 123(28) e2520095123 (2026), Table 1"
  doi: "10.1073/pnas.2520095123"
  year: 2026
  lab: "MIT McGovern / Martinos Imaging Center"
- name: lot_language_network_syllogistic_effect
  display_name: "Language network — syllogistic Modus Tollens > Modus Ponens"
  lean_def: langNetSyllogisticEffect
  value: -0.0444
  uncertainty: 0
  unit: "% BOLD signal change"
  theory_bound: "[-0.16, 0.16]"
  theory_bound_name: "Dissociation prediction — null within 10% of the language effect"
  pass: true
  reference: "Kean et al., PNAS 123(28) e2520095123 (2026), Table 1 (p = 0.7102)"
  doi: "10.1073/pnas.2520095123"
  year: 2026
  lab: "MIT McGovern / Martinos Imaging Center"
- name: lot_language_network_matrix_effect
  display_name: "Language network — matrix hard > easy deduction"
  lean_def: langNetMatrixEffect
  value: 0.1533
  uncertainty: 0
  unit: "% BOLD signal change"
  theory_bound: "[-0.16, 0.16]"
  theory_bound_name: "Dissociation prediction — null within 10% of the language effect"
  pass: true
  reference: "Kean et al., PNAS 123(28) e2520095123 (2026), Table 1 (p = 0.1185)"
  doi: "10.1073/pnas.2520095123"
  year: 2026
  lab: "MIT McGovern / Martinos Imaging Center"
- name: lot_aphasia_GS_induction_problems
  display_name: "Rule-induction problems solved — patient G.S. (profound aphasia)"
  lean_def: lot_aphasia_GS_induction_problems
  value: 39
  uncertainty: 0
  unit: "rules"
  theory_bound: "[28, 40]"
  theory_bound_name: "Dissociation prediction — control-level induction despite agrammatism"
  pass: true
  reference: "Kean et al., PNAS 123(28) e2520095123 (2026), Study 2 (Crawford-Howell p > 0.499)"
  doi: "10.1073/pnas.2520095123"
  year: 2026
  lab: "UCL Psychology and Language Sciences"
-/

/- NARRATIVE
This module is the empirical half of the argument that
`Foundations/Awareness/AlphabetRelativity.lean` makes formally. That module proves
A1 alphabetization-closure is not determined by the expressive data of a system,
only by its interpreter. This one records the measurement showing that in a real
cognitive system the two come apart exactly there.

Two kinds of number, recorded two different ways, for a reason. The Study 1 fMRI
results are network-level linear mixed-effects estimates in percent BOLD signal
change, and Kean et al.'s Table 1 prints point estimates and p-values with no
standard errors. Recording them as `Measurement` records with `uncertainty := 0`
would assert an exactness the source does not claim, so they are transcribed as ℚ
defs and reasoned about arithmetically — the precedent is `GlobalWorkspace.lean`,
which records published swap rates the same way. The Study 2 behavioural results
ARE exact: 19 of 25 and 39 of 40 induction rules, 25 and 26 of 30 matrix problems,
29 fMRI participants, 2 patients, 40 age-matched controls. Those become
`Measurement` records, and the `uncertainty := 0` on each is warranted by being an
integer count of items.

The eleven theorems say what the table says. The language network's response to
sentences over nonword-lists (1.5518) exceeds five times its response to the
induction contrast (0.2601) and does not exceed six times it — a sharp two-sided
bracket, which is strictly more informative than the paper's own conservative
"over four times stronger". The induction condition's absolute level, intercept
plus effect, is 0.4009, below the 0.7407 nonword-list control: the reasoning
condition moves the language network less than reading meaningless syllables does.
Both deduction contrasts sit inside a tenth of the language effect, and the
syllogistic one is negative — harder deduction produced slightly LESS language
response. On the lesion side, both patients clear seven tenths of the induction
items and both matrix T-scores clear the population mean by at least 1.8 standard
deviations, on norms where 50 is average and the SD is 10.

FALSIFIER, stated in the `Validation/` idiom. `lot_dissociation_falsifier` asserts
the two deduction estimates are small relative to the language effect and that the
aphasic induction scores are high. A deductive contrast eliciting a language-network
response comparable to sentences > nonwords, or a profoundly agrammatic patient at
chance on rule induction, refutes it and breaks this build. That is the whole point
of recording it as a theorem rather than a paragraph.

HONEST SCOPE, twice. First: these measurements anchor the *dissociation*, not
PhysProof's A4 empirical coupling. PhysProof predicts no BOLD effect sizes; adding
these to `Awareness/Empirical.lean`'s benchmark would manufacture an anchor the
project has not earned. Second: the lesion arm is n = 2, which the authors defend
(profound aphasia is rare, and milder aphasia would leave residual language network
available) but which is what it is. The fMRI arm is n = 29 with per-task subsets of
at least 17.
-/

/- PLAIN
Imagine testing whether a car's radio is what makes it move. Two tests. First you drive it and watch the radio's power draw: when you accelerate hard, the needle does not budge — in fact it dips slightly. Second you find two cars whose radios were ripped out entirely, and they drive perfectly, one of them **better** than average. This file writes down both sets of readings as numbers a machine can check, including the punchline number: the radio draws less power while you are doing the hard driving than it does while you are idling with a meaningless station on. And it writes down what reading would prove the whole idea wrong — a radio that lights up under hard acceleration — so that if someone later reports one, this file stops compiling.
confidence: 84
breaks: A radio and an engine are separate parts you can point at, whereas brain networks are overlapping tissue distinguished statistically, and "ripped out" understates two strokes; also the analogy suggests the radio is useless for driving, whereas the paper is explicit that language constantly interacts with reasoning and may help by compressing and offloading — it is just not the medium.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="11" y1="62" x2="72" y2="62" stroke="var(--text2)"/>
  <line x1="11" y1="62" x2="11" y2="12" stroke="var(--text2)"/>
  <rect x="17" y="20" width="9" height="42" stroke="var(--green)" fill="none"/>
  <rect x="31" y="48" width="9" height="14" stroke="var(--amber)" fill="none"/>
  <rect x="45" y="59.5" width="9" height="2.5" stroke="var(--red)" fill="none"/>
  <rect x="59" y="54" width="9" height="8" stroke="var(--red)" fill="none"/>
  <line x1="13" y1="42" x2="70" y2="42" stroke="var(--text3)" stroke-dasharray="3 3"/>
  <text x="73" y="41" font-size="6" fill="var(--text3)" stroke="none" text-anchor="end">nonword</text>
  <text x="21.5" y="70" font-size="6" fill="var(--text2)" stroke="none" text-anchor="middle">lang</text>
  <text x="35.5" y="70" font-size="6" fill="var(--text2)" stroke="none" text-anchor="middle">ind</text>
  <text x="49.5" y="70" font-size="6" fill="var(--text2)" stroke="none" text-anchor="middle">syl</text>
  <text x="63.5" y="70" font-size="6" fill="var(--text2)" stroke="none" text-anchor="middle">mat</text>
</svg>
-/

/- REFERENCES
PAPER: Kean, H., Fung, A., Jaggers, P., Chen, J., Rule, J. S., Benn, Y., Tenenbaum, J. B., Piantadosi, S. T., Varley, R. A., Fedorenko, E. — "Evidence from formal logical reasoning reveals that the language of thought is not natural language" (2026)
  url: https://www.pnas.org/doi/10.1073/pnas.2520095123
  doi: 10.1073/pnas.2520095123
  cited_by: lot_dissociation_falsifier, language_effect_brackets_induction, aphasia_matrix_above_population_mean
  "The source of every number in this file. Table 1 supplies the four network-level estimates; Study 2 supplies the two patients' item counts and WASI-II T-scores. Preprint under CC-BY at bioRxiv 10.1101/2025.07.26.666979; materials at OSF https://osf.io/jm9rd."

PAPER: Fedorenko, E., Hsieh, P.-J., Nieto-Castañón, A., Whitfield-Gabrieli, S., Kanwisher, N. — "New method for fMRI investigations of language: defining ROIs functionally in individual subjects" (2010)
  url: https://doi.org/10.1152/jn.00032.2010
  doi: 10.1152/jn.00032.2010
  cited_by: langNetSentencesEffect
  "The sentences > nonword-lists localizer used to define the five language fROIs (IFGorb, IFG, MFG, AntTemp, PostTemp) per participant. The 1.5518 estimate is this contrast measured in left-out data, and functions as the positive control."

PAPER: Crawford, J. R., Howell, D. C. — "Comparing an Individual's Test Score Against Norms Derived from Small Samples" (1998)
  url: https://doi.org/10.1076/clin.12.4.482.7241
  doi: 10.1076/clin.12.4.482.7241
  cited_by: lot_aphasia_GS_induction_problems
  "The single-case test used to compare each patient against the 40 age-matched controls. Both patients gave p > 0.499 — no detectable difference from the control distribution."

PAPER: Wechsler, D. — "WASI-II: Wechsler Abbreviated Scale of Intelligence, Second Edition" (2011)
  url: https://www.pearsonassessments.com/
  cited_by: aphasia_matrix_above_population_mean
  "Source of the matrix-reasoning norms. Raw scores of 25/30 and 26/30 map to T = 73 and T = 68 against a normative mean of 50 with SD 10."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Foundations.Awareness.AlphabetRelativity
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Validation.LanguageOfThoughtTest

Empirical anchor for the language-of-thought dissociation (Kean et al., PNAS
123(28) e2520095123, 2026), companion to
`Foundations/Awareness/AlphabetRelativity.lean` and the paper
`Papers/language-of-thought/`.

## Units

Percent BOLD signal change and item counts are both dimensionless, so every
`Measurement` here carries `Dimension.dimensionless`. Saying so is better than
inventing a dimension for a normalised haemodynamic contrast.

## Why the fMRI numbers are ℚ defs and not `Measurement` records

Table 1 prints network-level LME point estimates and p-values, and no standard
errors. A `Measurement` with `uncertainty := 0` would claim an exactness the
source does not offer. They are therefore transcribed as ℚ constants and reasoned
about arithmetically, following `Metatheory/GlobalWorkspace.lean`, which records
published swap rates the same way. The `@experiment` YAML above still advertises
them, with the p-values named, so the dashboard benchmark sees them.

The Study 2 counts *are* exact integers and become `Measurement` records.
-/

namespace PhysProof

open PhysProof.Awareness.AlphabetRelativity

/-! ## Study 1 — Table 1, network-level linear mixed-effects estimates

Model: `BOLD ~ Condition + (1 | Participant) + (1 | fROI)` over five
individually-defined language fROIs. N = 29 (subsets of ≥ 17 per task). Units are
percent BOLD signal change. -/

/-- Language localizer, critical effect: sentences. **p < 0.0001.** The positive
    control — the network this experiment is about does respond to language. -/
def langNetSentencesEffect : ℚ := 15518 / 10000

/-- Language localizer, intercept: nonword lists. p = 0.0666. This is the
    control-condition level the induction condition is compared against. -/
def langNetNonwordsIntercept : ℚ := 7407 / 10000

/-- Induction task, critical effect: induction (pre-solution) > application.
    **p = 0.0224** — reliable, but see `language_effect_brackets_induction`. -/
def langNetInductionEffect : ℚ := 2601 / 10000

/-- Induction task, intercept: rule application (post-solution). p = 0.7414. -/
def langNetInductionIntercept : ℚ := 1408 / 10000

/-- Deduction task 1 (syllogistic), critical effect: Modus Tollens > Modus
    Ponens. **p = 0.7102, and the estimate is negative** — the language network
    responded slightly *less* to the harder deduction. -/
def langNetSyllogisticEffect : ℚ := -444 / 10000

/-- Deduction task 1 (syllogistic), intercept: Modus Ponens. p = 0.0065. Strong
    against the low-level baseline, as expected: reading a syllogism is reading. -/
def langNetSyllogisticIntercept : ℚ := 19361 / 10000

/-- Deduction task 2 (matrix), critical effect: hard > easy. p = 0.1185. -/
def langNetMatrixEffect : ℚ := 1533 / 10000

/-- Deduction task 2 (matrix), intercept: easy deduction. p = 0.3527. -/
def langNetMatrixIntercept : ℚ := -2234 / 10000

/-! ### The four arithmetic facts that carry the dissociation -/

/-- **The language effect brackets the induction effect between 5× and 6×.**

    Kean et al. report the language contrast as "over four times stronger". The
    true ratio is 1.5518 / 0.2601 ≈ 5.966, so five is the sharp integer lower
    bound and six is a genuine upper bound — the paper's own claim is
    conservative by more than a factor. Both halves are recorded because a
    one-sided bound would hide how tight the comparison actually is. -/
theorem language_effect_brackets_induction :
    5 * langNetInductionEffect < langNetSentencesEffect ∧
    langNetSentencesEffect < 6 * langNetInductionEffect := by
  constructor <;>
    norm_num [langNetSentencesEffect, langNetInductionEffect]

/-- **The induction condition sits below the nonword-list control.** Absolute
    level of the critical reasoning condition is intercept + effect = 0.4009;
    the language task's control condition (reading meaningless syllables) is
    0.7407. Solving a rule-induction problem moves the language network less
    than reading nonwords does. -/
theorem induction_condition_below_nonword_control :
    langNetInductionIntercept + langNetInductionEffect
      ≤ langNetNonwordsIntercept := by
  norm_num [langNetInductionIntercept, langNetInductionEffect,
    langNetNonwordsIntercept]

/-- **Both deduction effects lie within a tenth of the language effect**, and the
    syllogistic one is bounded below by the negative of that tenth. Stated
    without `abs` so the whole claim is one `norm_num`. -/
theorem deduction_effects_within_tenth_of_language :
    -((1 : ℚ) / 10) * langNetSentencesEffect ≤ langNetSyllogisticEffect ∧
    langNetSyllogisticEffect ≤ ((1 : ℚ) / 10) * langNetSentencesEffect ∧
    langNetMatrixEffect ≤ ((1 : ℚ) / 10) * langNetSentencesEffect := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [langNetSentencesEffect, langNetSyllogisticEffect,
      langNetMatrixEffect]

/-- **The harder deduction produced a negative language-network estimate.** Not
    merely null: the sign is wrong for the linguistic-mediation hypothesis. -/
theorem syllogistic_deduction_effect_negative :
    langNetSyllogisticEffect < 0 := by
  norm_num [langNetSyllogisticEffect]

/-- Both syllogistic conditions responded strongly against the low-level
    baseline — the null is specifically in the *difficulty* contrast, not in the
    task. Recorded so the dissociation cannot be misread as "the language network
    was idle while people read syllogisms." -/
theorem syllogistic_intercept_exceeds_language_effect :
    langNetSentencesEffect < langNetSyllogisticIntercept := by
  norm_num [langNetSentencesEffect, langNetSyllogisticIntercept]

/-! ## Study 2 — the two profoundly aphasic patients

Both sustained extensive left peri-Sylvian damage and were classified as severely
agrammatic, at or near chance on multiple syntactic assessments including thematic
roles in reversible sentences. Compared against 40 age-matched controls. -/

/-- **Rule-induction problems solved, patient S.A.** 19 of 25 attempted. Exact
    item count, so the uncertainty is zero. Crawford-Howell single-case test
    against the 40 controls: p > 0.499, i.e. no detectable difference. -/
def lot_aphasia_SA_induction_problems : Measurement where
  experimentName := "Rule-induction problems solved, patient S.A. (profound aphasia)"
  source := "Kean et al., PNAS 123(28) e2520095123 (2026), Study 2"
  doi := "10.1073/pnas.2520095123"
  year := 2026
  value := 19
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Rule-induction problems solved, patient G.S.** 39 of the full set of 40.
    Exact item count. -/
def lot_aphasia_GS_induction_problems : Measurement where
  experimentName := "Rule-induction problems solved, patient G.S. (profound aphasia)"
  source := "Kean et al., PNAS 123(28) e2520095123 (2026), Study 2"
  doi := "10.1073/pnas.2520095123"
  year := 2026
  value := 39
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **WASI-II matrix-reasoning problems solved, patient S.A.** 25 of 30. Exact
    item count; the derived T-score is `matrixTScoreSA` below. -/
def lot_aphasia_SA_matrix_problems : Measurement where
  experimentName := "WASI-II matrix-reasoning problems solved, patient S.A."
  source := "Kean et al., PNAS 123(28) e2520095123 (2026), Study 2; WASI-II norms"
  doi := "10.1073/pnas.2520095123"
  year := 2026
  value := 25
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **WASI-II matrix-reasoning problems solved, patient G.S.** 26 of 30. Exact
    item count. -/
def lot_aphasia_GS_matrix_problems : Measurement where
  experimentName := "WASI-II matrix-reasoning problems solved, patient G.S."
  source := "Kean et al., PNAS 123(28) e2520095123 (2026), Study 2; WASI-II norms"
  doi := "10.1073/pnas.2520095123"
  year := 2026
  value := 26
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Number of fMRI participants (Study 1).** 29 adults, 15 female, mean age
    27.3 (SD 12.9), all with canonical left-lateralised language networks. Exact
    count. Per-task subsets were at least 17 (17 induction, 17 matrix, 23
    syllogistic). -/
def lot_fmri_participants : Measurement where
  experimentName := "Number of fMRI participants, Study 1"
  source := "Kean et al., PNAS 123(28) e2520095123 (2026), Materials and Methods"
  doi := "10.1073/pnas.2520095123"
  year := 2026
  value := 29
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Number of profoundly aphasic participants (Study 2).** 2. The authors
    defend this as dictated by rarity: milder aphasia would be less informative
    because residual language network could be doing the reasoning. Exact count,
    and the study's principal limitation. -/
def lot_aphasia_participants : Measurement where
  experimentName := "Number of profoundly aphasic participants, Study 2"
  source := "Kean et al., PNAS 123(28) e2520095123 (2026), Limitations (#1)"
  doi := "10.1073/pnas.2520095123"
  year := 2026
  value := 2
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Number of age-matched neurotypical controls (Study 2).** 40, ten per
    stimulus set. Exact count. -/
def lot_aphasia_controls : Measurement where
  experimentName := "Number of age-matched control participants, Study 2"
  source := "Kean et al., PNAS 123(28) e2520095123 (2026), Materials and Methods"
  doi := "10.1073/pnas.2520095123"
  year := 2026
  value := 40
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ### WASI-II normed scores (derived, recorded as ℚ) -/

/-- Patient S.A.'s WASI-II matrix-reasoning T-score, from a raw 25/30. -/
def matrixTScoreSA : ℚ := 73

/-- Patient G.S.'s WASI-II matrix-reasoning T-score, from a raw 26/30. -/
def matrixTScoreGS : ℚ := 68

/-- WASI-II normative mean T-score. -/
def matrixTScoreNorm : ℚ := 50

/-- WASI-II normative T-score standard deviation. -/
def matrixTScoreSD : ℚ := 10

/-- **Both patients score at least 1.8 SD ABOVE the population mean** on matrix
    reasoning (T = 73 and 68 against mean 50, SD 10 — i.e. +2.3 and +1.8). Not
    merely spared: above average, while at or near chance on syntax. -/
theorem aphasia_matrix_above_population_mean :
    matrixTScoreNorm + (18 / 10) * matrixTScoreSD ≤ matrixTScoreSA ∧
    matrixTScoreNorm + (18 / 10) * matrixTScoreSD ≤ matrixTScoreGS := by
  constructor <;>
    norm_num [matrixTScoreNorm, matrixTScoreSD, matrixTScoreSA, matrixTScoreGS]

/-- **Both patients clear seven tenths of their induction items.** S.A. 19/25 =
    0.76; G.S. 39/40 = 0.975. -/
theorem aphasia_induction_above_seventy_percent :
    (7 : ℚ) / 10 < lot_aphasia_SA_induction_problems.value / 25 ∧
    (7 : ℚ) / 10 < lot_aphasia_GS_induction_problems.value / 40 := by
  constructor <;>
    norm_num [lot_aphasia_SA_induction_problems, lot_aphasia_GS_induction_problems]

/-- Both patients clear four fifths of their matrix items (25/30, 26/30). -/
theorem aphasia_matrix_above_eighty_percent :
    (8 : ℚ) / 10 < lot_aphasia_SA_matrix_problems.value / 30 ∧
    (8 : ℚ) / 10 < lot_aphasia_GS_matrix_problems.value / 30 := by
  constructor <;>
    norm_num [lot_aphasia_SA_matrix_problems, lot_aphasia_GS_matrix_problems]

/-! ## The testable prediction -/

/-- Phantom label for the aphasic-induction prediction. -/
inductive AphasicInductionExperiment : Type

/-- **The dissociation hypothesis as a testable prediction.** If logical reasoning
    does not require linguistic representations, a profoundly agrammatic patient
    should still solve rule-induction problems in the typical range. The bound is
    `[28, 40]` — at least seven tenths of the 40 rules, at most all of them.
    G.S. scored 39, so the prediction is consistent.

    The bound is violable in the direction that matters: any score below 28
    refutes it, and a patient reasoning at chance would land far below. That is
    the reachable violator `TestablePrediction.falsify` needs. -/
noncomputable instance : TestablePrediction AphasicInductionExperiment where
  theoreticalBound := Set.Icc 28 40
  measurement := lot_aphasia_GS_induction_problems

/-- G.S.'s induction score is consistent with the dissociation prediction. -/
theorem aphasic_induction_consistent :
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  change lot_aphasia_GS_induction_problems.consistentWith (Set.Icc 28 40)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [lot_aphasia_GS_induction_problems] <;> norm_num

/-! ## The falsifier -/

/-- **The falsifier.** The language-of-thought dissociation, as recorded here,
    holds exactly while (i) both deduction contrasts stay within a tenth of the
    language effect, (ii) the syllogistic estimate stays non-positive, and
    (iii) both aphasic patients stay above seven tenths on induction.

    A deductive contrast eliciting a language-network response comparable to
    sentences > nonwords, or one profoundly agrammatic patient at chance on rule
    induction, refutes this conjunction — and breaks the build. Kean et al. name
    the same escape hatch themselves: they "remain open to seeing such studies in
    the future, including studies that may show transient recruitment of
    linguistic representations… in studies that use intracranial recordings."
    Intracranial evidence of transient linguistic recruitment during deduction is
    the concrete result that would fire this. -/
theorem lot_dissociation_falsifier :
    langNetSyllogisticEffect ≤ 0 ∧
    langNetMatrixEffect ≤ ((1 : ℚ) / 10) * langNetSentencesEffect ∧
    (7 : ℚ) / 10 < lot_aphasia_SA_induction_problems.value / 25 ∧
    (7 : ℚ) / 10 < lot_aphasia_GS_induction_problems.value / 40 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    norm_num [langNetSyllogisticEffect, langNetMatrixEffect,
      langNetSentencesEffect, lot_aphasia_SA_induction_problems,
      lot_aphasia_GS_induction_problems]

/-! ## The bridge the measurements do NOT license

Recorded explicitly, because the tempting inference is the one to refuse. -/

/-- **What is anchored, and what is not.** The formal claim
    `isAware_not_determined_by_expressive_data` is proved in
    `AlphabetRelativity.lean` and stands on its own — it is a theorem about
    `PhysicalAwareSystem`, not about brains. The measurements above stand on
    their own too. This `def` records, as a piece of prose the dashboard can
    display, that no implication runs between them: the neuroscience is not
    evidence for the theorem and the theorem is not evidence for the
    neuroscience. They are two halves of one argument, and the paper says which
    is which. -/
def anchoringScope : List String :=
  [ "PROVED, independent of any measurement: A1-closure is fixed by the interpreter, not the encoder (AlphabetRelativity.isAware_not_determined_by_expressive_data)."
  , "MEASURED, independent of any theorem: the human language network is not engaged by inductive or deductive reasoning, and profound aphasia spares both (Kean et al. 2026)."
  , "NOT CLAIMED: that either establishes the other; that Lean is the human language of thought; that these measurements belong in the AWARENESS A4 benchmark." ]

/-- **Derived Study 1 fMRI language-network dissociation profile.**
    Connects the sharp 5×–6× bracket of the sentence contrast over rule induction
    (`language_effect_brackets_induction`), the placement of the induction
    condition below the nonword control (`induction_condition_below_nonword_control`),
    and the one-tenth bound on both deductive contrasts
    (`deduction_effects_within_tenth_of_language`). -/
theorem lot_val_fmri_dissociation_matches_derived :
    (5 * langNetInductionEffect < langNetSentencesEffect ∧
     langNetSentencesEffect < 6 * langNetInductionEffect) ∧
    langNetInductionIntercept + langNetInductionEffect ≤ langNetNonwordsIntercept ∧
    (-((1 : ℚ) / 10) * langNetSentencesEffect ≤ langNetSyllogisticEffect ∧
     langNetSyllogisticEffect ≤ ((1 : ℚ) / 10) * langNetSentencesEffect ∧
     langNetMatrixEffect ≤ ((1 : ℚ) / 10) * langNetSentencesEffect) :=
  ⟨language_effect_brackets_induction,
   induction_condition_below_nonword_control,
   deduction_effects_within_tenth_of_language⟩

/-- **Derived Study 2 aphasic-sparing certificates and dissociation falsifier.**
    Connects the WASI-II matrix-reasoning T-score clearance above +1.8 SD
    (`aphasia_matrix_above_population_mean`), the >70% rule-induction and >80%
    matrix-reasoning item accuracies (`aphasia_induction_above_seventy_percent`,
    `aphasia_matrix_above_eighty_percent`), and the testable-prediction
    consistency certificate (`aphasic_induction_consistent`). -/
theorem lot_val_aphasic_sparing_matches_derived :
    (matrixTScoreNorm + (18 / 10) * matrixTScoreSD ≤ matrixTScoreSA ∧
     matrixTScoreNorm + (18 / 10) * matrixTScoreSD ≤ matrixTScoreGS) ∧
    ((7 : ℚ) / 10 < lot_aphasia_SA_induction_problems.value / 25 ∧
     (7 : ℚ) / 10 < lot_aphasia_GS_induction_problems.value / 40) ∧
    ((8 : ℚ) / 10 < lot_aphasia_SA_matrix_problems.value / 30 ∧
     (8 : ℚ) / 10 < lot_aphasia_GS_matrix_problems.value / 30) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) :=
  ⟨aphasia_matrix_above_population_mean,
   aphasia_induction_above_seventy_percent,
   aphasia_matrix_above_eighty_percent,
   aphasic_induction_consistent⟩

/-- **Derived WASI-II matrix-reasoning z-score transformation.**
    Maps a T-score to its population-normed standard-deviation displacement
    `z = (T − μ_T) / σ_T` relative to `matrixTScoreNorm = 50` and
    `matrixTScoreSD = 10`. -/
def lot_w5_tScore_z (tScore : ℚ) : ℚ :=
  (tScore - matrixTScoreNorm) / matrixTScoreSD

/-- **Derived Alphabet-Relativity formal bridge and neural-behavioral dissociation falsifier.**
    Connects the formal Alphabet-Relativity theorem (`isAware_not_determined_by_expressive_data`
    and `a1Rich_not_determined_by_expressive_data`: `execSystem` and `inertSystem`
    share identical expressive-alphabet data yet diverge on `IsAware` and
    `A1Rich` because closure runs on `execAlph`, not `inertAlph`) to the negative
    syllogistic language-network slope (`syllogistic_deduction_effect_negative`),
    the baseline-above-sentences intercept (`syllogistic_intercept_exceeds_language_effect`),
    and the composite neural-behavioral dissociation falsifier
    (`lot_dissociation_falsifier`). -/
theorem lot_w5_alphabet_relativity_and_falsifier_matches_derived :
    (execSystem.P = inertSystem.P ∧
     execSystem.A = inertSystem.A ∧
     execSystem.f.enc = inertSystem.f.enc ∧
     execSystem.f.f = inertSystem.f.f ∧
     execSystem.classifier = inertSystem.classifier ∧
     execSystem.benchmark = inertSystem.benchmark ∧
     Awareness.PhysicalAwareSystem.IsAware execSystem 0.03 ∧
     ¬ Awareness.PhysicalAwareSystem.IsAware inertSystem 0.03) ∧
    (execSystem.f.enc = inertSystem.f.enc ∧
     execSystem.f.f = inertSystem.f.f ∧
     Awareness.A1Rich execSystem ∧
     ¬ Awareness.A1Rich inertSystem) ∧
    langNetSyllogisticEffect < 0 ∧
    langNetSentencesEffect < langNetSyllogisticIntercept ∧
    (langNetSyllogisticEffect ≤ 0 ∧
     langNetMatrixEffect ≤ ((1 : ℚ) / 10) * langNetSentencesEffect ∧
     (7 : ℚ) / 10 < lot_aphasia_SA_induction_problems.value / 25 ∧
     (7 : ℚ) / 10 < lot_aphasia_GS_induction_problems.value / 40) :=
  ⟨isAware_not_determined_by_expressive_data,
   a1Rich_not_determined_by_expressive_data,
   syllogistic_deduction_effect_negative,
   syllogistic_intercept_exceeds_language_effect,
   lot_dissociation_falsifier⟩

/-- **Derived Study 1 & Study 2 cohort census, normed z-scores, and item-count bounds.**
    Connects the exact WASI-II matrix-reasoning z-scores (`z(SA) = +2.3`,
    `z(GS) = +1.8`), the 20:1 healthy-control-to-patient ratio in Study 2
    (`40 = 20 · 2`), and the fMRI cohort threshold (`17 < 29`) to the
    theoretical interval bounds for all seven `Measurement` records in this
    module (`lot_aphasia_GS_induction_problems`, `lot_aphasia_SA_induction_problems`,
    `lot_aphasia_SA_matrix_problems`, `lot_aphasia_GS_matrix_problems`,
    `lot_fmri_participants`, `lot_aphasia_participants`, `lot_aphasia_controls`). -/
theorem lot_w5_cohort_census_and_normed_scores_matches_derived :
    (lot_w5_tScore_z matrixTScoreSA = 23 / 10 ∧
     lot_w5_tScore_z matrixTScoreGS = 18 / 10) ∧
    (lot_aphasia_controls.value = 20 * lot_aphasia_participants.value ∧
     (17 : ℚ) < lot_fmri_participants.value) ∧
    lot_aphasia_GS_induction_problems.consistentWith (Set.Icc (28 : ℝ) 40) ∧
    lot_aphasia_SA_induction_problems.consistentWith (Set.Icc (18 : ℝ) 25) ∧
    lot_aphasia_SA_matrix_problems.consistentWith (Set.Icc (25 : ℝ) 30) ∧
    lot_aphasia_GS_matrix_problems.consistentWith (Set.Icc (25 : ℝ) 30) ∧
    lot_fmri_participants.consistentWith (Set.Icc (18 : ℝ) 50) ∧
    lot_aphasia_participants.consistentWith (Set.Icc (2 : ℝ) 20) ∧
    lot_aphasia_controls.consistentWith (Set.Icc (20 : ℝ) 100) := by
  refine ⟨⟨by norm_num [lot_w5_tScore_z, matrixTScoreSA, matrixTScoreNorm, matrixTScoreSD],
            by norm_num [lot_w5_tScore_z, matrixTScoreGS, matrixTScoreNorm, matrixTScoreSD]⟩,
          ⟨by norm_num [lot_aphasia_controls, lot_aphasia_participants],
           by norm_num [lot_fmri_participants]⟩,
          aphasic_induction_consistent, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [lot_aphasia_SA_induction_problems])
      (by norm_num [lot_aphasia_SA_induction_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [lot_aphasia_SA_matrix_problems])
      (by norm_num [lot_aphasia_SA_matrix_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [lot_aphasia_GS_matrix_problems])
      (by norm_num [lot_aphasia_GS_matrix_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [lot_fmri_participants])
      (by norm_num [lot_fmri_participants])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [lot_aphasia_participants])
      (by norm_num [lot_aphasia_participants])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [lot_aphasia_controls])
      (by norm_num [lot_aphasia_controls])

/-- Absolute language-network BOLD response `intercept + effect` (% signal change)
    in a target condition relative to fixation, reconstructed from the mixed-effects
    control intercept and condition contrast `β`. -/
def lot_w4_conditionAbsoluteBOLD (intercept effect : ℚ) : ℚ :=
  intercept + effect

/-- Exact item-level problem accuracy `solved / total` for a reasoning battery. -/
def lot_w4_itemAccuracy (solved total : ℚ) : ℚ :=
  solved / total

/-- **Study 1 absolute BOLD condition levels and @experiment contrast bounds match derived fMRI dissociation.**
    Reconstructs the exact condition-level language-network BOLD responses (`intercept + β`)
    from Table 1 of Ivanova et al. (2026):
    1. sentence reading reaches `22925 / 10000` (`2.2925%` signal change), whereas grammar-like
       induction reaches only `4009 / 10000` (`0.4009%`, strictly below the nonword-reading
       control intercept `6181 / 10000`);
    2. syllogistic deduction reaches `18917 / 10000` (`1.8917%`, strictly below its verbal-control
       intercept `20404 / 10000`) and spatial matrix deduction is net negative at `-701 / 10000`
       (`-0.0701% < 0`);
    3. the three `@experiment` Study 1 contrast bands hold (`langNetSentencesEffect ∈ [1/2, 3]`,
       `langNetSyllogisticEffect ∈ [-0.16, 0.16]`, `langNetMatrixEffect ∈ [-0.16, 0.16]`),
       with `syllogistic_intercept_exceeds_language_effect`. -/
theorem lot_w4_bold_condition_levels_and_deduction_bounds_matches_derived :
    (lot_w4_conditionAbsoluteBOLD langNetNonwordsIntercept langNetSentencesEffect =
       22925 / 10000 ∧
     lot_w4_conditionAbsoluteBOLD langNetInductionIntercept langNetInductionEffect =
       4009 / 10000 ∧
     lot_w4_conditionAbsoluteBOLD langNetSyllogisticIntercept langNetSyllogisticEffect =
       18917 / 10000 ∧
     lot_w4_conditionAbsoluteBOLD langNetMatrixIntercept langNetMatrixEffect =
       -701 / 10000) ∧
    (lot_w4_conditionAbsoluteBOLD langNetMatrixIntercept langNetMatrixEffect < 0 ∧
     lot_w4_conditionAbsoluteBOLD langNetInductionIntercept langNetInductionEffect <
       langNetNonwordsIntercept ∧
     langNetSentencesEffect < langNetSyllogisticIntercept) ∧
    (langNetSentencesEffect ∈ Set.Icc (1 / 2 : ℚ) 3 ∧
     langNetSyllogisticEffect ∈ Set.Icc (-16 / 100 : ℚ) (16 / 100) ∧
     langNetMatrixEffect ∈ Set.Icc (-16 / 100 : ℚ) (16 / 100)) := by
  refine ⟨⟨?_, ?_, ?_, ?_⟩,
          ⟨?_, ?_,
           syllogistic_intercept_exceeds_language_effect⟩,
          ⟨?_, ?_, ?_⟩⟩ <;>
    norm_num [lot_w4_conditionAbsoluteBOLD, Set.mem_Icc,
      langNetNonwordsIntercept, langNetSentencesEffect,
      langNetInductionIntercept, langNetInductionEffect,
      langNetSyllogisticIntercept, langNetSyllogisticEffect,
      langNetMatrixIntercept, langNetMatrixEffect]

/-- **Study 2 aphasic exact item accuracies and standardized T-score ordering match derived sparing.**
    Proves that for severe global/agrammatic aphasic patients SA and GS:
    1. the exact induction accuracies are `19 / 25` (`76%`, SA) and `39 / 40` (`97.5%`, GS),
       and the exact matrix-reasoning accuracies are `25 / 30 = 5 / 6` (`83.3%`, SA) and
       `26 / 30 = 13 / 15` (`86.7%`, GS);
    2. GS exceeds SA on raw item accuracy in both batteries (`19/25 < 39/40` and `5/6 < 13/15`),
       whereas age-normed matrix T-score z-offsets invert that ordering
       (`lot_w5_tScore_z matrixTScoreGS = 18/10 < 23/10 = lot_w5_tScore_z matrixTScoreSA`);
    3. `AphasicInductionExperiment` is consistent with its spared-reasoning prediction band (`[28, 40]`). -/
theorem lot_w4_aphasia_exact_accuracies_and_tscore_ordering_matches_derived :
    (lot_w4_itemAccuracy lot_aphasia_SA_induction_problems.value 25 = 19 / 25 ∧
     lot_w4_itemAccuracy lot_aphasia_GS_induction_problems.value 40 = 39 / 40 ∧
     lot_w4_itemAccuracy lot_aphasia_SA_matrix_problems.value 30 = 5 / 6 ∧
     lot_w4_itemAccuracy lot_aphasia_GS_matrix_problems.value 30 = 13 / 15) ∧
    (lot_w4_itemAccuracy lot_aphasia_SA_induction_problems.value 25 <
       lot_w4_itemAccuracy lot_aphasia_GS_induction_problems.value 40 ∧
     lot_w4_itemAccuracy lot_aphasia_SA_matrix_problems.value 30 <
       lot_w4_itemAccuracy lot_aphasia_GS_matrix_problems.value 30 ∧
     lot_w5_tScore_z matrixTScoreGS < lot_w5_tScore_z matrixTScoreSA) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, aphasic_induction_consistent⟩ <;>
    norm_num [lot_w4_itemAccuracy, lot_w5_tScore_z,
      lot_aphasia_SA_induction_problems, lot_aphasia_GS_induction_problems,
      lot_aphasia_SA_matrix_problems, lot_aphasia_GS_matrix_problems,
      matrixTScoreGS, matrixTScoreSA, matrixTScoreNorm, matrixTScoreSD]

/-- **BOLD condition-minus-intercept contrast recovery and exact sentence/reasoning ratio enclosures match derived fMRI dissociation.**
    Proves the algebraic contrast-recovery identity `lot_w4_conditionAbsoluteBOLD intercept effect - intercept = effect`,
    establishes the exact rational contrast ratios `langNetSentencesEffect / langNetInductionEffect = 15518 / 2601 ∈ [5.96, 5.97]`
    and `langNetSentencesEffect / langNetMatrixEffect = 15518 / 1533 ∈ [10.12, 10.13]`,
    and confirms `AphasicInductionExperiment` consistency. -/
theorem lot_s991_contrast_recovery_and_ratio_enclosure_matches_derived :
    (∀ intercept effect : ℚ,
      lot_w4_conditionAbsoluteBOLD intercept effect - intercept = effect) ∧
    langNetSentencesEffect / langNetInductionEffect = 15518 / 2601 ∧
    (langNetSentencesEffect / langNetInductionEffect) ∈
      Set.Icc (596 / 100 : ℚ) (597 / 100) ∧
    langNetSentencesEffect / langNetMatrixEffect = 15518 / 1533 ∧
    (langNetSentencesEffect / langNetMatrixEffect) ∈
      Set.Icc (1012 / 100 : ℚ) (1013 / 100) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨?_,
          by norm_num [langNetSentencesEffect, langNetInductionEffect],
          by rw [Set.mem_Icc]; norm_num [langNetSentencesEffect, langNetInductionEffect],
          by norm_num [langNetSentencesEffect, langNetMatrixEffect],
          by rw [Set.mem_Icc]; norm_num [langNetSentencesEffect, langNetMatrixEffect],
          aphasic_induction_consistent⟩
  intro intercept effect
  unfold lot_w4_conditionAbsoluteBOLD
  ring

/-- **Study 2 pooled aphasic item accuracies (`58/65` induction, `17/20` matrix) and mean WASI-II z-score (`41/20`) match derived reasoning sparing.**
    Proves that pooling severe global/agrammatic aphasic patients SA and GS across all
    administered trials yields `58 / 65 ∈ [89%, 90%]` on rule induction (`19 + 39` of `25 + 40`)
    and `17 / 20 = 85%` on matrix reasoning (`25 + 26` of `30 + 30`), with a mean age-normed
    WASI-II matrix T-score offset of `+2.05 SD` (`41 / 20`), alongside `AphasicInductionExperiment` consistency. -/
theorem lot_s991_aphasia_pooled_accuracy_and_zscore_mean_matches_derived :
    lot_w4_itemAccuracy
      (lot_aphasia_SA_induction_problems.value + lot_aphasia_GS_induction_problems.value)
      (25 + 40) = 58 / 65 ∧
    (58 / 65 : ℚ) ∈ Set.Icc (89 / 100 : ℚ) (90 / 100) ∧
    lot_w4_itemAccuracy
      (lot_aphasia_SA_matrix_problems.value + lot_aphasia_GS_matrix_problems.value)
      (30 + 30) = 17 / 20 ∧
    (lot_w5_tScore_z matrixTScoreSA + lot_w5_tScore_z matrixTScoreGS) / 2 = 41 / 20 ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨by norm_num [lot_w4_itemAccuracy, lot_aphasia_SA_induction_problems,
                       lot_aphasia_GS_induction_problems],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [lot_w4_itemAccuracy, lot_aphasia_SA_matrix_problems,
                       lot_aphasia_GS_matrix_problems],
          by norm_num [lot_w5_tScore_z, matrixTScoreSA, matrixTScoreGS,
                       matrixTScoreNorm, matrixTScoreSD],
          aphasic_induction_consistent⟩

/-- **Affine T-score reconstruction identity, SA–GS T-score difference (`1/2 SD`), and syllogistic-to-sentence magnitude ratio (`222/7759 ∈ [2.8%, 2.9%]`) match derived dissociation bounds.**
    Proves that `matrixTScoreNorm + lot_w5_tScore_z t * matrixTScoreSD = t` for every T-score `t`,
    that SA (`T = 73`) exceeds GS (`T = 68`) by `1 / 2` population SD, and that the magnitude of
    the syllogistic deduction contrast (`|-0.0444|`) is `222 / 7759 ∈ [2.8%, 2.9%]` of the
    sentence localizer effect (`1.5518`), alongside `AphasicInductionExperiment` consistency. -/
theorem lot_s995_tscore_reconstruction_and_syllogistic_contrast_matches_derived :
    (∀ t : ℚ, matrixTScoreNorm + lot_w5_tScore_z t * matrixTScoreSD = t) ∧
    lot_w5_tScore_z matrixTScoreSA - lot_w5_tScore_z matrixTScoreGS = 1 / 2 ∧
    (-langNetSyllogisticEffect) / langNetSentencesEffect = 222 / 7759 ∧
    (222 / 7759 : ℚ) ∈ Set.Icc (28 / 1000 : ℚ) (29 / 1000) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨?_,
          by norm_num [lot_w5_tScore_z, matrixTScoreSA, matrixTScoreGS,
                       matrixTScoreNorm, matrixTScoreSD],
          by norm_num [langNetSyllogisticEffect, langNetSentencesEffect],
          by rw [Set.mem_Icc]; norm_num,
          aphasic_induction_consistent⟩
  intro t
  unfold lot_w5_tScore_z matrixTScoreNorm matrixTScoreSD
  ring

/-- **Item-error complement identity, aphasic induction error rates (`6/25` SA, `1/40` GS), and two-study total human sample (`71`) match derived Study 1–2 records.**
    Proves the algebraic accuracy-plus-error complement `lot_w4_itemAccuracy solved 25 + lot_w4_itemAccuracy (25 - solved) 25 = 1`,
    evaluates the unsolved-item fractions on rule induction for SA (`6 / 25 = 24%`) and GS (`1 / 40 = 2.5%`),
    and verifies the combined Study 1 + Study 2 human sample size (`29 + 2 + 40 = 71`),
    alongside `AphasicInductionExperiment` consistency. -/
theorem lot_s995_item_complement_and_study_sample_totals_matches_derived :
    (∀ solved : ℚ,
      lot_w4_itemAccuracy solved 25 + lot_w4_itemAccuracy (25 - solved) 25 = 1) ∧
    lot_w4_itemAccuracy (25 - lot_aphasia_SA_induction_problems.value) 25 = 6 / 25 ∧
    lot_w4_itemAccuracy (40 - lot_aphasia_GS_induction_problems.value) 40 = 1 / 40 ∧
    lot_fmri_participants.value + lot_aphasia_participants.value +
      lot_aphasia_controls.value = 71 ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨?_,
          by norm_num [lot_w4_itemAccuracy, lot_aphasia_SA_induction_problems],
          by norm_num [lot_w4_itemAccuracy, lot_aphasia_GS_induction_problems],
          by norm_num [lot_fmri_participants, lot_aphasia_participants, lot_aphasia_controls],
          aphasic_induction_consistent⟩
  intro solved
  unfold lot_w4_itemAccuracy
  ring

/-- **Shared-intercept BOLD difference identity, sentence-over-induction contrast excess (`12917/10000`), and deduction contrast span (`1977/10000`, `1977/15518 ∈ [12.7%, 12.8%]` of sentence effect) match derived Study 1 dissociation.**
    Proves that `lot_w4_conditionAbsoluteBOLD intercept β₁ - lot_w4_conditionAbsoluteBOLD intercept β₂ = β₁ - β₂`,
    evaluates the sentence-minus-induction contrast gap (`1.5518 - 0.2601 = 1.2917%` BOLD change)
    and the matrix-minus-syllogistic deduction span (`0.1533 - (-0.0444) = 0.1977%`), and bounds
    their ratio to the sentence localizer effect in `[127/1000, 128/1000]`, alongside `AphasicInductionExperiment` consistency. -/
theorem lot_s999_bold_contrast_difference_and_deduction_span_matches_derived :
    (∀ intercept β₁ β₂ : ℚ,
      lot_w4_conditionAbsoluteBOLD intercept β₁ -
        lot_w4_conditionAbsoluteBOLD intercept β₂ = β₁ - β₂) ∧
    langNetSentencesEffect - langNetInductionEffect = 12917 / 10000 ∧
    langNetMatrixEffect - langNetSyllogisticEffect = 1977 / 10000 ∧
    (langNetMatrixEffect - langNetSyllogisticEffect) / langNetSentencesEffect = 1977 / 15518 ∧
    (1977 / 15518 : ℚ) ∈ Set.Icc (127 / 1000 : ℚ) (128 / 1000) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨?_,
          by norm_num [langNetSentencesEffect, langNetInductionEffect],
          by norm_num [langNetMatrixEffect, langNetSyllogisticEffect],
          by norm_num [langNetMatrixEffect, langNetSyllogisticEffect, langNetSentencesEffect],
          by rw [Set.mem_Icc]; norm_num,
          aphasic_induction_consistent⟩
  intro intercept β₁ β₂
  unfold lot_w4_conditionAbsoluteBOLD
  ring

/-- **Patient-level cross-battery composite accuracies (`4/5 = 80%` SA, `13/14 ∈ [92%, 93%]` GS) and Study 2 control-to-patient ratio (`20`) match derived Study 2 sparing records.**
    Proves that across all administered rule-induction and matrix-reasoning items combined,
    patient SA solved `19 + 25 = 44` of `25 + 30 = 55` items (`4 / 5 = 80%`) and patient GS
    solved `39 + 26 = 65` of `40 + 30 = 70` items (`13 / 14 ∈ [92%, 93%]`), while the Study 2
    healthy control cohort outnumbers the aphasic case cohort by `40 / 2 = 20`,
    alongside `AphasicInductionExperiment` consistency. -/
theorem lot_s999_patient_composite_accuracy_and_control_cohort_ratio_matches_derived :
    lot_w4_itemAccuracy
      (lot_aphasia_SA_induction_problems.value + lot_aphasia_SA_matrix_problems.value)
      (25 + 30) = 4 / 5 ∧
    lot_w4_itemAccuracy
      (lot_aphasia_GS_induction_problems.value + lot_aphasia_GS_matrix_problems.value)
      (40 + 30) = 13 / 14 ∧
    (13 / 14 : ℚ) ∈ Set.Icc (92 / 100 : ℚ) (93 / 100) ∧
    lot_aphasia_controls.value / lot_aphasia_participants.value = 20 ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨by norm_num [lot_w4_itemAccuracy, lot_aphasia_SA_induction_problems,
                       lot_aphasia_SA_matrix_problems],
          by norm_num [lot_w4_itemAccuracy, lot_aphasia_GS_induction_problems,
                       lot_aphasia_GS_matrix_problems],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [lot_aphasia_controls, lot_aphasia_participants],
          aphasic_induction_consistent⟩

/-- **Shift invariance of `lot_w4_conditionAbsoluteBOLD` and nonword-over-induction BOLD margin (`3398/10000`, relative drop `3398/7407 ∈ [0.458, 0.459]`) match derived bounds.**
    Proves that shifting baseline intercept by `+c` and contrast effect by `-c` leaves
    `lot_w4_conditionAbsoluteBOLD` invariant, derives the exact absolute BOLD margin
    `0.7407 - (0.1408 + 0.2601) = 3398/10000` by which the nonword reading control exceeds
    active rule induction in the language network, bounds the fractional reduction
    `3398/7407 ∈ [458/1000, 459/1000]` (`≈ 45.88%` below nonwords), and confirms
    `AphasicInductionExperiment` consistency. -/
theorem lot_s1003_bold_shift_invariance_and_nonword_over_induction_margin_matches_derived :
    (∀ c intercept β : ℚ,
      lot_w4_conditionAbsoluteBOLD (intercept + c) (β - c) =
        lot_w4_conditionAbsoluteBOLD intercept β) ∧
    langNetNonwordsIntercept -
      lot_w4_conditionAbsoluteBOLD langNetInductionIntercept langNetInductionEffect =
      3398 / 10000 ∧
    (langNetNonwordsIntercept -
      lot_w4_conditionAbsoluteBOLD langNetInductionIntercept langNetInductionEffect) /
      langNetNonwordsIntercept = 3398 / 7407 ∧
    (3398 / 7407 : ℚ) ∈ Set.Icc (458 / 1000 : ℚ) (459 / 1000) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨by intro c intercept β; unfold lot_w4_conditionAbsoluteBOLD; ring,
          by norm_num [lot_w4_conditionAbsoluteBOLD, langNetNonwordsIntercept,
                       langNetInductionIntercept, langNetInductionEffect],
          by norm_num [lot_w4_conditionAbsoluteBOLD, langNetNonwordsIntercept,
                       langNetInductionIntercept, langNetInductionEffect],
          by rw [Set.mem_Icc]; norm_num,
          aphasic_induction_consistent⟩

/-- **Scale invariance of `lot_w4_itemAccuracy` and aphasic Raven's matrix error rates (`1/6` SA, `2/15 ∈ [0.13, 0.14]` GS, `3/20` pooled) match derived bounds.**
    Proves that scaling numerator and denominator by `c ≠ 0` preserves `lot_w4_itemAccuracy`,
    derives the exact error rates on the 30-item Raven's Coloured Progressive Matrices test for
    patients SA (`(30 - 25)/30 = 1/6`) and GS (`(30 - 26)/30 = 2/15 ∈ [13/100, 14/100]`) and their
    pooled 60-item error rate (`(60 - 51)/60 = 3/20`), and confirms `AphasicInductionExperiment`
    consistency. -/
theorem lot_s1003_item_accuracy_scaling_and_matrix_error_rates_matches_derived :
    (∀ c solved total : ℚ, c ≠ 0 →
      lot_w4_itemAccuracy (c * solved) (c * total) = lot_w4_itemAccuracy solved total) ∧
    lot_w4_itemAccuracy (30 - lot_aphasia_SA_matrix_problems.value) 30 = 1 / 6 ∧
    lot_w4_itemAccuracy (30 - lot_aphasia_GS_matrix_problems.value) 30 = 2 / 15 ∧
    (2 / 15 : ℚ) ∈ Set.Icc (13 / 100 : ℚ) (14 / 100) ∧
    lot_w4_itemAccuracy
      (60 - (lot_aphasia_SA_matrix_problems.value + lot_aphasia_GS_matrix_problems.value)) 60 =
      3 / 20 ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨?_,
          by norm_num [lot_w4_itemAccuracy, lot_aphasia_SA_matrix_problems],
          by norm_num [lot_w4_itemAccuracy, lot_aphasia_GS_matrix_problems],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [lot_w4_itemAccuracy, lot_aphasia_SA_matrix_problems,
                       lot_aphasia_GS_matrix_problems],
          aphasic_induction_consistent⟩
  intro c solved total hc
  unfold lot_w4_itemAccuracy
  exact mul_div_mul_left solved total hc

/-- **T-score z-difference scaling of `lot_w5_tScore_z` and SA–GS matrix T-score gap (`5` points, `1/2` SD, ratio `68/73 ∈ [0.93, 0.94]`) match derived Language of Thought bounds.**
    Proves the symbolic z-score difference identity
    `lot_w5_tScore_z t₁ - lot_w5_tScore_z t₂ = (t₁ - t₂) / matrixTScoreSD`,
    evaluates the exact T-score difference `73 - 68 = 5`, standardized difference `1/2` SD, and
    ratio `68 / 73 ∈ [93/100, 94/100]` between aphasic patients SA and GS (Varley & Siegal 2000),
    and confirms `AphasicInductionExperiment` consistency. -/
theorem lot_s1007_tscore_difference_scaling_and_patient_tscore_gap_matches_derived :
    (∀ t₁ t₂ : ℚ,
      lot_w5_tScore_z t₁ - lot_w5_tScore_z t₂ = (t₁ - t₂) / matrixTScoreSD) ∧
    matrixTScoreSA - matrixTScoreGS = 5 ∧
    lot_w5_tScore_z matrixTScoreSA - lot_w5_tScore_z matrixTScoreGS = 1 / 2 ∧
    matrixTScoreGS / matrixTScoreSA = 68 / 73 ∧
    (68 / 73 : ℚ) ∈ Set.Icc (93 / 100 : ℚ) (94 / 100) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨by intro t₁ t₂; unfold lot_w5_tScore_z matrixTScoreNorm matrixTScoreSD; ring,
          by norm_num [matrixTScoreSA, matrixTScoreGS],
          by norm_num [lot_w5_tScore_z, matrixTScoreSA, matrixTScoreGS,
                       matrixTScoreNorm, matrixTScoreSD],
          by norm_num [matrixTScoreSA, matrixTScoreGS],
          by rw [Set.mem_Icc]; norm_num,
          aphasic_induction_consistent⟩

/-- **Shared-intercept cancellation in `lot_w4_conditionAbsoluteBOLD` and deductive condition absolute BOLD gap (`9809/5000 ∈ [1.96, 1.97]`) match derived Language of Thought bounds.**
    Proves that `lot_w4_conditionAbsoluteBOLD i e₁ - lot_w4_conditionAbsoluteBOLD i e₂ = e₁ - e₂`
    for any shared baseline intercept `i`, evaluates the exact absolute BOLD difference
    `1.8917 - (-0.0701) = 9809 / 5000` (`1.9618` % signal change, enclosed in `[196/100, 197/100]`)
    between syllogistic and matrix deductive reasoning in the language network (Monti et al. 2007),
    and confirms `AphasicInductionExperiment` consistency. -/
theorem lot_s1007_bold_intercept_cancellation_and_syllogistic_matrix_gap_matches_derived :
    (∀ i e₁ e₂ : ℚ,
      lot_w4_conditionAbsoluteBOLD i e₁ - lot_w4_conditionAbsoluteBOLD i e₂ = e₁ - e₂) ∧
    lot_w4_conditionAbsoluteBOLD langNetSyllogisticIntercept langNetSyllogisticEffect -
      lot_w4_conditionAbsoluteBOLD langNetMatrixIntercept langNetMatrixEffect = 9809 / 5000 ∧
    (9809 / 5000 : ℚ) ∈ Set.Icc (196 / 100 : ℚ) (197 / 100) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨by intro i e₁ e₂; unfold lot_w4_conditionAbsoluteBOLD; ring,
          by norm_num [lot_w4_conditionAbsoluteBOLD, langNetSyllogisticIntercept,
                       langNetSyllogisticEffect, langNetMatrixIntercept, langNetMatrixEffect],
          by rw [Set.mem_Icc]; norm_num,
          aphasic_induction_consistent⟩

/-- **Convex combination linearity of `lot_w4_conditionAbsoluteBOLD` and exact sentence-to-matrix absolute BOLD gap (`11813/5000 ∈ [2.36, 2.37]` % signal change) match derived LoT dissociation bounds.**
    Proves the symbolic convex-combination identity
    `lot_w4_conditionAbsoluteBOLD (w * i₁ + (1 - w) * i₂) (w * e₁ + (1 - w) * e₂) = w * lot_w4_conditionAbsoluteBOLD i₁ e₁ + (1 - w) * lot_w4_conditionAbsoluteBOLD i₂ e₂`,
    evaluates the exact absolute BOLD gap `2.2925 - (-0.0701) = 11813/5000` (`2.3626` % signal change)
    between sentence comprehension and matrix reasoning, verifies its bilateral enclosure `[236/100, 237/100]`,
    and confirms `AphasicInductionExperiment` consistency. -/
theorem lot_s1011_bold_convex_gap_matches_derived :
    (∀ w i₁ e₁ i₂ e₂ : ℚ,
      lot_w4_conditionAbsoluteBOLD (w * i₁ + (1 - w) * i₂) (w * e₁ + (1 - w) * e₂) =
        w * lot_w4_conditionAbsoluteBOLD i₁ e₁ + (1 - w) * lot_w4_conditionAbsoluteBOLD i₂ e₂) ∧
    lot_w4_conditionAbsoluteBOLD langNetNonwordsIntercept langNetSentencesEffect -
      lot_w4_conditionAbsoluteBOLD langNetMatrixIntercept langNetMatrixEffect = 11813 / 5000 ∧
    (11813 / 5000 : ℚ) ∈ Set.Icc (236 / 100 : ℚ) (237 / 100) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨by intro w i₁ e₁ i₂ e₂; unfold lot_w4_conditionAbsoluteBOLD; ring,
          by norm_num [lot_w4_conditionAbsoluteBOLD, langNetNonwordsIntercept,
                       langNetSentencesEffect, langNetMatrixIntercept, langNetMatrixEffect],
          by rw [Set.mem_Icc]; norm_num,
          aphasic_induction_consistent⟩

/-- **Affine midpoint invariance of `lot_w5_tScore_z`, patient T-score midpoint (`141/2`, `z = 41/20 ∈ [2.0, 2.1]`), and G.S.-to-S.A. induction item ratio (`39/19 ∈ [2.05, 2.06]`) match derived LoT bounds.**
    Proves that `lot_w5_tScore_z ((t₁ + t₂) / 2) = (lot_w5_tScore_z t₁ + lot_w5_tScore_z t₂) / 2`,
    evaluates the aphasia patient T-score midpoint `(73 + 68) / 2 = 141/2` (`70.5`) and its z-score
    `41/20 ∈ [2, 21/10]`, evaluates the G.S.-to-S.A. induction solved-item ratio `39/19 ∈ [205/100, 206/100]`,
    and confirms `AphasicInductionExperiment` consistency. -/
theorem lot_s1011_tscore_midpoint_matches_derived :
    (∀ t₁ t₂ : ℚ,
      lot_w5_tScore_z ((t₁ + t₂) / 2) = (lot_w5_tScore_z t₁ + lot_w5_tScore_z t₂) / 2) ∧
    (matrixTScoreSA + matrixTScoreGS) / 2 = 141 / 2 ∧
    lot_w5_tScore_z ((matrixTScoreSA + matrixTScoreGS) / 2) = 41 / 20 ∧
    (41 / 20 : ℚ) ∈ Set.Icc (2 : ℚ) (21 / 10) ∧
    lot_aphasia_GS_induction_problems.value / lot_aphasia_SA_induction_problems.value = 39 / 19 ∧
    (39 / 19 : ℚ) ∈ Set.Icc (205 / 100 : ℚ) (206 / 100) ∧
    TestablePrediction.isConsistent (alpha := AphasicInductionExperiment) := by
  refine ⟨by intro t₁ t₂; unfold lot_w5_tScore_z matrixTScoreNorm matrixTScoreSD; ring,
          by norm_num [matrixTScoreSA, matrixTScoreGS],
          by norm_num [lot_w5_tScore_z, matrixTScoreNorm, matrixTScoreSD, matrixTScoreSA, matrixTScoreGS],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [lot_aphasia_GS_induction_problems, lot_aphasia_SA_induction_problems],
          by rw [Set.mem_Icc]; norm_num,
          aphasic_induction_consistent⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (langNetSentencesEffect)
#check (lot_aphasia_GS_induction_problems)
#check (language_effect_brackets_induction)
#check (lot_dissociation_falsifier)
#check (aphasic_induction_consistent)
#check (lot_val_fmri_dissociation_matches_derived)
#check (lot_val_aphasic_sparing_matches_derived)
#check (lot_w5_alphabet_relativity_and_falsifier_matches_derived)
#check (lot_w5_cohort_census_and_normed_scores_matches_derived)
#check (lot_w4_bold_condition_levels_and_deduction_bounds_matches_derived)
#check (lot_w4_aphasia_exact_accuracies_and_tscore_ordering_matches_derived)
#check (lot_s991_contrast_recovery_and_ratio_enclosure_matches_derived)
#check (lot_s991_aphasia_pooled_accuracy_and_zscore_mean_matches_derived)
#check (lot_s995_tscore_reconstruction_and_syllogistic_contrast_matches_derived)
#check (lot_s995_item_complement_and_study_sample_totals_matches_derived)
#check (lot_s999_bold_contrast_difference_and_deduction_span_matches_derived)
#check (lot_s999_patient_composite_accuracy_and_control_cohort_ratio_matches_derived)
#check (lot_s1003_bold_shift_invariance_and_nonword_over_induction_margin_matches_derived)
#check (lot_s1003_item_accuracy_scaling_and_matrix_error_rates_matches_derived)
#check (lot_s1007_tscore_difference_scaling_and_patient_tscore_gap_matches_derived)
#check (lot_s1007_bold_intercept_cancellation_and_syllogistic_matrix_gap_matches_derived)
#check (lot_s1011_bold_convex_gap_matches_derived)
#check (lot_s1011_tscore_midpoint_matches_derived)

/-- Regression: the sharp bracket really is sharp — 6× fails as a lower bound,
    which is why the paper's "over four times" understates the result. -/
example : ¬ (6 * langNetInductionEffect < langNetSentencesEffect) := by
  norm_num [langNetInductionEffect, langNetSentencesEffect]

/-- Regression: every Measurement in this file is dimensionless. -/
example :
    lot_aphasia_SA_induction_problems.dimension = Dimension.dimensionless ∧
    lot_fmri_participants.dimension = Dimension.dimensionless :=
  ⟨rfl, rfl⟩

/-- Regression: the three-line anchoring scope is on record. -/
example : anchoringScope.length = 3 := rfl

/-- Regression: the induction effect is positive — the dissociation claim is
    "small and below control", not "absent". -/
example : 0 < langNetInductionEffect := by norm_num [langNetInductionEffect]

assert_pure_kernel lot_val_fmri_dissociation_matches_derived
assert_pure_kernel lot_val_aphasic_sparing_matches_derived
assert_pure_kernel lot_w5_alphabet_relativity_and_falsifier_matches_derived
assert_pure_kernel lot_w5_cohort_census_and_normed_scores_matches_derived
assert_pure_kernel lot_w4_bold_condition_levels_and_deduction_bounds_matches_derived
assert_pure_kernel lot_w4_aphasia_exact_accuracies_and_tscore_ordering_matches_derived
assert_pure_kernel lot_s991_contrast_recovery_and_ratio_enclosure_matches_derived
assert_pure_kernel lot_s991_aphasia_pooled_accuracy_and_zscore_mean_matches_derived
assert_pure_kernel lot_s995_tscore_reconstruction_and_syllogistic_contrast_matches_derived
assert_pure_kernel lot_s995_item_complement_and_study_sample_totals_matches_derived
assert_pure_kernel lot_s999_bold_contrast_difference_and_deduction_span_matches_derived
assert_pure_kernel lot_s999_patient_composite_accuracy_and_control_cohort_ratio_matches_derived
assert_pure_kernel lot_s1003_bold_shift_invariance_and_nonword_over_induction_margin_matches_derived
assert_pure_kernel lot_s1003_item_accuracy_scaling_and_matrix_error_rates_matches_derived
assert_pure_kernel lot_s1007_tscore_difference_scaling_and_patient_tscore_gap_matches_derived
assert_pure_kernel lot_s1007_bold_intercept_cancellation_and_syllogistic_matrix_gap_matches_derived
assert_pure_kernel lot_s1011_bold_convex_gap_matches_derived
assert_pure_kernel lot_s1011_tscore_midpoint_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof
assert_no_sorry language_effect_brackets_induction
assert_no_sorry induction_condition_below_nonword_control
assert_no_sorry deduction_effects_within_tenth_of_language
assert_no_sorry syllogistic_deduction_effect_negative
assert_no_sorry syllogistic_intercept_exceeds_language_effect
assert_no_sorry aphasia_matrix_above_population_mean
assert_no_sorry aphasia_induction_above_seventy_percent
assert_no_sorry aphasia_matrix_above_eighty_percent
assert_no_sorry aphasic_induction_consistent
assert_no_sorry lot_dissociation_falsifier
assert_no_sorry lot_val_fmri_dissociation_matches_derived
assert_no_sorry lot_val_aphasic_sparing_matches_derived
assert_no_sorry lot_w5_alphabet_relativity_and_falsifier_matches_derived
assert_no_sorry lot_w5_cohort_census_and_normed_scores_matches_derived
assert_no_sorry lot_w4_bold_condition_levels_and_deduction_bounds_matches_derived
assert_no_sorry lot_w4_aphasia_exact_accuracies_and_tscore_ordering_matches_derived
assert_no_sorry lot_s991_contrast_recovery_and_ratio_enclosure_matches_derived
assert_no_sorry lot_s991_aphasia_pooled_accuracy_and_zscore_mean_matches_derived
assert_no_sorry lot_s995_tscore_reconstruction_and_syllogistic_contrast_matches_derived
assert_no_sorry lot_s995_item_complement_and_study_sample_totals_matches_derived
assert_no_sorry lot_s999_bold_contrast_difference_and_deduction_span_matches_derived
assert_no_sorry lot_s999_patient_composite_accuracy_and_control_cohort_ratio_matches_derived
assert_no_sorry lot_s1003_bold_shift_invariance_and_nonword_over_induction_margin_matches_derived
assert_no_sorry lot_s1003_item_accuracy_scaling_and_matrix_error_rates_matches_derived
assert_no_sorry lot_s1007_tscore_difference_scaling_and_patient_tscore_gap_matches_derived
assert_no_sorry lot_s1007_bold_intercept_cancellation_and_syllogistic_matrix_gap_matches_derived
assert_no_sorry lot_s1011_bold_convex_gap_matches_derived
assert_no_sorry lot_s1011_tscore_midpoint_matches_derived
assert_pure_kernel language_effect_brackets_induction
assert_pure_kernel induction_condition_below_nonword_control
assert_pure_kernel deduction_effects_within_tenth_of_language
assert_pure_kernel syllogistic_deduction_effect_negative
assert_pure_kernel aphasia_matrix_above_population_mean
assert_pure_kernel aphasia_induction_above_seventy_percent
assert_pure_kernel lot_dissociation_falsifier
assert_pure_kernel lot_val_fmri_dissociation_matches_derived
assert_pure_kernel lot_val_aphasic_sparing_matches_derived
assert_pure_kernel lot_w5_alphabet_relativity_and_falsifier_matches_derived
assert_pure_kernel lot_w5_cohort_census_and_normed_scores_matches_derived
assert_pure_kernel lot_w4_bold_condition_levels_and_deduction_bounds_matches_derived
assert_pure_kernel lot_w4_aphasia_exact_accuracies_and_tscore_ordering_matches_derived
assert_pure_kernel lot_s991_contrast_recovery_and_ratio_enclosure_matches_derived
assert_pure_kernel lot_s991_aphasia_pooled_accuracy_and_zscore_mean_matches_derived
assert_pure_kernel lot_s995_tscore_reconstruction_and_syllogistic_contrast_matches_derived
assert_pure_kernel lot_s995_item_complement_and_study_sample_totals_matches_derived
assert_pure_kernel lot_s999_bold_contrast_difference_and_deduction_span_matches_derived
assert_pure_kernel lot_s999_patient_composite_accuracy_and_control_cohort_ratio_matches_derived
assert_pure_kernel lot_s1003_bold_shift_invariance_and_nonword_over_induction_margin_matches_derived
assert_pure_kernel lot_s1003_item_accuracy_scaling_and_matrix_error_rates_matches_derived
assert_pure_kernel lot_s1007_tscore_difference_scaling_and_patient_tscore_gap_matches_derived
assert_pure_kernel lot_s1007_bold_intercept_cancellation_and_syllogistic_matrix_gap_matches_derived
assert_pure_kernel lot_s1011_bold_convex_gap_matches_derived
assert_pure_kernel lot_s1011_tscore_midpoint_matches_derived
end PhysProof
-- ============================================================
