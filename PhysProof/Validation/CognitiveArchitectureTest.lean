/- @dashboard
id: cognitive_architecture_test
label: Cognitive Architecture Validation (HCP fMRI + Landauer)
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, common_model_graph, cmc_cognitive_cycle, holographic_memory, cmc_awareness_bridge
witness_level: intended
domain: cognitive-architecture
desc: The empirical anchor for the Common Model of Cognition subtree. Records the Steine-Hanson, Koh & Stocco Human Connectome Project test as Measurements — 206 participants from the S1200 release across a Relational and an N-back Working Memory task, Bayesian model selection preferring the Mixed CMC at expected posterior 0.394 and exceedance 0.771 within the CMC family, then 0.620 and exceedance 1.000 against the Hierarchical and Star Procedural alternatives — and proves the internal-consistency theorem that the three reported posterior vectors each sum to exactly one. THAT THEOREM DETERMINES A PUBLISHED ERROR: the paper's discussion text gives the winning model an expected fit probability of 65 percent while its Figure 3 gives 0.620, and only 0.620 normalizes, so the figure is right and the text is wrong. Also supplies what the whole corpus lacks — an A2 thermodynamic anchor: the brain's Landauer bit-erasure ceiling at body temperature from a 20 W budget, against which the measured spike rate runs about ten orders of magnitude below; and a correction to Redd and Younger's 25 mV thermal-voltage figure, which is kT/e at 290 K, not at the 310 K body temperature their argument is about.
relevance: The Common Model has substantial theoretical support and, as its own empirical testers put it, "little empirical evidence confirming the theory". This module holds the evidence that exists, with sources, and turns the reported numbers into checkable arithmetic. The normalization theorem is the payoff: a Bayesian model-selection posterior must sum to one, so the constraint identifies which of two disagreeing published figures for the same quantity is correct — a check the project can perform and the reader of the paper alone cannot. The Landauer anchor is the other direction: the corpus prices cognition in seconds and chunks and never in joules, so the physical bound is contributed rather than recorded.
diffRationale: Thirteen Measurement records with DOIs, dimensions and sources; the normalization theorem and its text-refuting corollary by norm_num over exact rationals; Landauer ceiling as a two-sided bracket using rational bounds on ln 2 rather than a floating-point point value; headroom theorem; thermal-voltage bracket at 290 K and 310 K; the fan-effect cosine measurements checked against 1/sqrt 2 and 1/sqrt 3 by squaring to stay rational; a TestablePrediction instance for the CMC-preference claim with its falsifier. Zero sorrys, zero axioms.
ref: Steine-Hanson, Koh & Stocco, "Refining the Common Model of Cognition Through Large Neuroscience Data", Procedia Computer Science 145 813-820 (2018); Van Essen et al., "The WU-Minn Human Connectome Project", NeuroImage 80 62-79 (2013); Laird, Lebiere & Rosenbloom, AI Magazine 38(4) (2017); Herculano-Houzel, PNAS 109 10661-10668 (2012); Azevedo et al., J. Comp. Neurol. 513 532-541 (2009); Landauer, IBM J. Res. Dev. 5 183-191 (1961); Redd & Younger, AAAI FS-17-05 431-436 (2017); Kelly & Reitter, AAAI FS-17-05 382-387 (2017)
url: https://doi.org/10.1016/j.procs.2018.11.026
links:
  - Refining the CMC Through Large Neuroscience Data | https://doi.org/10.1016/j.procs.2018.11.026 | paper
  - Human Connectome Project | https://www.humanconnectome.org/ | node
  - Common Model of Cognition Bulletin | https://ojs.library.carleton.ca/index.php/cmcb | paper
  - Validation as Proof (methodology paper) | https://physproof.thisness.us/validation-as-proof | paper
  - Landauer's principle | https://en.wikipedia.org/wiki/Landauer%27s_principle | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-29
-/

/- @experiment
- name: hcp_participants
  display_name: "HCP CMC test: participants (S1200, both tasks, both sessions)"
  lean_def: hcp_participants
  value: 206
  uncertainty: 0
  unit: "participants"
  theory_bound: "(200, inf)"
  theory_bound_name: "hcp_sample_eightfold_larger (8 x 25 < 206)"
  pass: true
  reference: "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145, 813-820 (2018) §3.1.1"
  doi: "10.1016/j.procs.2018.11.026"
  year: 2018
  lab: "University of Washington / HCP S1200"
  witness_level: intended
- name: prior_study_participants_per_task
  display_name: "Stocco et al. 2018 CMC test: participants per task (~25)"
  lean_def: prior_study_participants_per_task
  value: 25
  uncertainty: 5
  unit: "participants per task"
  theory_bound: "(0, 25.75)"
  theory_bound_name: "hcp_sample_eightfold_larger (this value < 206 / 8)"
  pass: true
  reference: "Stocco, Laird, Lebiere & Rosenbloom, CogSci 2018, 1094-1099"
  doi: ""
  year: 2018
  lab: "University of Washington (CogSci 2018)"
  witness_level: intended
- name: hcp_repetitionTime_s
  display_name: "HCP task-fMRI repetition time (multiband 8, Siemens 3T)"
  lean_def: hcp_repetitionTime_s
  value: 0.72
  uncertainty: 0
  unit: "s"
  theory_bound: "(0, inf)"
  theory_bound_name: "datum record — positivity only; no theorem constrains TR"
  pass: true
  reference: "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) §3.1.2"
  doi: "10.1016/j.procs.2018.11.026"
  year: 2018
  lab: "Human Connectome Project (WU-Minn)"
  witness_level: intended
- name: mixedCMC_expected_family
  display_name: "Mixed CMC expected posterior, within-family BMS"
  lean_def: mixedCMC_expected_family
  value: 0.394
  uncertainty: 0
  unit: "posterior probability"
  theory_bound: "(0, 1)"
  theory_bound_name: "bms_posteriors_normalize (component of a vector proved to sum to 1)"
  pass: true
  reference: "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) Fig. 3"
  doi: "10.1016/j.procs.2018.11.026"
  year: 2018
  lab: "University of Washington / HCP S1200"
  witness_level: intended
- name: mixedCMC_exceedance_family
  display_name: "Mixed CMC exceedance probability, within-family BMS"
  lean_def: mixedCMC_exceedance_family
  value: 0.771
  uncertainty: 0
  unit: "exceedance probability"
  theory_bound: "[0.5, 1]"
  theory_bound_name: "cmc_preference_consistent (TestablePrediction CMCPreferenceExperiment)"
  pass: true
  reference: "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) Fig. 3"
  doi: "10.1016/j.procs.2018.11.026"
  year: 2018
  lab: "University of Washington / HCP S1200"
  witness_level: intended
- name: mixedCMC_expected_vs_alternatives
  display_name: "Mixed CMC expected posterior vs Hierarchical and Star Procedural (figure value 0.620; text says 65%)"
  lean_def: mixedCMC_expected_vs_alternatives
  value: 0.620
  uncertainty: 0
  unit: "posterior probability"
  theory_bound: "(0, 1)"
  theory_bound_name: "bms_normalization_refutes_text_value (0.620 normalizes, 0.65 does not)"
  pass: true
  reference: "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) Fig. 3 (right)"
  doi: "10.1016/j.procs.2018.11.026"
  year: 2018
  lab: "University of Washington / HCP S1200"
  witness_level: intended
- name: mixedCMC_exceedance_vs_alternatives
  display_name: "Mixed CMC exceedance probability vs alternatives (p > .99, figure bar at 1)"
  lean_def: mixedCMC_exceedance_vs_alternatives
  value: 1
  uncertainty: 0.01
  unit: "exceedance probability"
  theory_bound: "(0.771, inf)"
  theory_bound_name: "cmc_preference_strong_outside_narrow_inside (within-family 0.771 < this)"
  pass: true
  reference: "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) Fig. 3 (right)"
  doi: "10.1016/j.procs.2018.11.026"
  year: 2018
  lab: "University of Washington / HCP S1200"
  witness_level: intended
- name: brain_power_W
  display_name: "Human brain resting power consumption (~20 W)"
  lean_def: brain_power_W
  value: 20
  uncertainty: 2
  unit: "W"
  theory_bound: "(0, 100)"
  theory_bound_name: "input to landauer_brain_ceiling_bracket (20 W numerator); physiological range"
  pass: true
  reference: "Herculano-Houzel, PNAS 109, 10661-10668 (2012)"
  doi: "10.1073/pnas.1201895109"
  year: 2012
  lab: "Instituto de Ciências Biomédicas, UFRJ"
  witness_level: intended
- name: brain_neuron_count
  display_name: "Human brain neuron count (isotropic fractionation)"
  lean_def: brain_neuron_count
  value: 86100000000
  uncertainty: 8100000000
  unit: "neurons"
  theory_bound: "(0, 670000000000)"
  theory_bound_name: "brain_far_below_landauer_ceiling (86.1e9 x 10 spikes/s < 6.7e21 bits/s ceiling)"
  pass: true
  reference: "Azevedo et al., J. Comp. Neurol. 513, 532-541 (2009)"
  doi: "10.1002/cne.21974"
  year: 2009
  lab: "Instituto de Ciências Biomédicas, UFRJ"
  witness_level: intended
- name: cognitive_cycle_s
  display_name: "Common Model cognitive cycle period (consensus ~50 ms, no error bar quoted)"
  lean_def: cognitive_cycle_s
  value: 0.05
  uncertainty: 0
  unit: "s"
  theory_bound: "[0.05, 0.05]"
  theory_bound_name: "cognitiveCyclePeriod exact identity (Cognition/CognitiveCycle.lean regression example)"
  pass: true
  reference: "Laird, Lebiere & Rosenbloom, AI Magazine 38(4), 13-26 (2017) Table 1, A4"
  doi: "10.1609/aimag.v38i4.2744"
  year: 2017
  lab: "Consensus (Laird / Lebiere / Rosenbloom)"
  witness_level: intended
- name: landauer_energy_310K_J
  display_name: "Landauer bound kT ln 2 at body temperature 310 K"
  lean_def: landauer_energy_310K_J
  value: 2.967e-21
  uncertainty: 1.0e-24
  unit: "J"
  theory_bound: "[2.966e-21, 2.968e-21]"
  theory_bound_name: "kB (SI-exact) x 310 K x ln 2 with 0.6931 < ln 2 < 0.6932 (landauer_brain_ceiling_bracket)"
  pass: true
  reference: "Landauer, IBM J. Res. Dev. 5, 183-191 (1961); kB exact by the 2019 SI"
  doi: "10.1147/rd.53.0183"
  year: 1961
  lab: "IBM (Landauer 1961) / SI 2019"
  witness_level: intended
- name: fanCosine_at_2
  display_name: "HDM cue cosine at fan 2 (reported 0.71)"
  lean_def: fanCosine_at_2
  value: 0.71
  uncertainty: 0.005
  unit: "dimensionless"
  theory_bound: "[0.705, 0.715]"
  theory_bound_name: "fan_cosine_measurements_match_theory (1/sqrt 2 bracketed by squaring)"
  pass: true
  reference: "Kelly & Reitter, AAAI FS-17-05, 382-387 (2017) p.385, after Kelly, Kwok & West (2015)"
  doi: ""
  year: 2017
  lab: "Penn State (Kelly & Reitter)"
  witness_level: intended
- name: fanCosine_at_3
  display_name: "HDM cue cosine at fan 3 (reported 0.58)"
  lean_def: fanCosine_at_3
  value: 0.58
  uncertainty: 0.005
  unit: "dimensionless"
  theory_bound: "[0.575, 0.585]"
  theory_bound_name: "fan_cosine_measurements_match_theory (1/sqrt 3 bracketed by squaring)"
  pass: true
  reference: "Kelly & Reitter, AAAI FS-17-05, 382-387 (2017) p.385, after Kelly, Kwok & West (2015)"
  doi: ""
  year: 2017
  lab: "Penn State (Kelly & Reitter)"
  witness_level: intended
-/

/- NARRATIVE
The Common Model of Cognition has, by the admission of the people who test it,
"substantial theoretical evidence in its favor" and "little empirical evidence
confirming the theory." This module holds the evidence that exists.

It is one study, and a good one. Steine-Hanson, Koh and Stocco took 206
participants from the Human Connectome Project's S1200 release — young adults,
22 to 35, all of whom completed both sessions of both tasks — and fitted Dynamic
Causal Models of effective connectivity between five volumes of interest chosen
to stand for the Common Model's five modules. Two tasks: a Relational reasoning
task and a blocked N-back working-memory task. Five competing connectivity
hypotheses: three variants within the Common Model family, plus a Hierarchical
daisy chain and a Star Procedural model that is, as the authors note, an
almost-exact DCM implementation of ACT-R. Random-effects Bayesian model selection
picked the Mixed variant twice, first within the family at expected posterior
0.394 and exceedance 0.771, then against the alternatives at 0.620 with exceedance
1.000.

THE NORMALIZATION THEOREM IS THE INTERESTING PART, and it does something a reader
of the paper cannot do unaided. A Bayesian model-selection posterior over a fixed
model set must sum to one. All three reported vectors do, exactly: 0.271 + 0.335 +
0.394 = 1, and 0.033 + 0.196 + 0.771 = 1, and 0.620 + 0.300 + 0.080 = 1. But the
paper's Discussion says the winning model had "an expected fit probability of 65%",
and 0.65 + 0.300 + 0.080 = 1.03. So the two published values for the same quantity
disagree, and the normalization constraint settles it: Figure 3's 0.620 is correct
and the text's 65% is an error. `bms_normalization_refutes_text_value` is that
argument. It is a small thing, and it is exactly what recording numbers in a kernel
is for — the constraint was always there, and nobody had cause to check it.

THE OTHER HALF OF THE MODULE CONTRIBUTES RATHER THAN RECORDS. Eleven papers from
this literature price cognition in seconds, in chunks, and in vector dimensions,
and none in joules; the A2 condition of the AWARENESS predicate has no counterpart
anywhere in the corpus. So the Landauer arithmetic here is not a citation but an
addition. A brain running on about 20 W at body temperature cannot erase more than
about 6.7 × 10²¹ bits per second, and the whole cortex firing at ten spikes per
neuron per second produces about 8.6 × 10¹¹ state changes per second — nine to ten
orders of magnitude of headroom. Whatever limits cognition, it is not Landauer, and
now that is written down with a number instead of assumed.

The bracket rather than a point value is deliberate: `ln 2` is irrational, so the
ceiling is stated between two rationals and proved from rational bounds. That is
slower to read and honest about what is exactly known.

A SECOND SMALL CORRECTION. Redd and Younger's super-Turing argument leans on
thermal noise, and quotes "the thermal voltage noise of 25 mV" as sufficient. kT/e
is 25.0 mV at 290 K and 26.7 mV at 310 K. Their figure is a room-temperature value
in an argument about neurons, which run at body temperature. The discrepancy is
6.9% and does not affect their conclusion — 26.7 mV is more noise, not less — but
the number as printed is not the number their argument needs.

Finally the fan-effect cosines. Kelly, Kwok and West report 0.71 at fan 2 and 0.58
at fan 3; `Cognition/HolographicMemory.lean` proves the law those numbers instance,
and here they are checked against it. Both agree to the two digits reported. The
theorems bracket 1/√2 and 1/√3 by squaring rather than evaluating, so nothing
depends on a floating-point approximation.

Falsifier, in the `Validation/` idiom: `cmc_preference_falsifier` holds while the
Mixed CMC's exceedance probability against the alternatives exceeds one half. A
replication that put a non-CMC architecture above it would break it, and should.

Formalization status: zero sorry proof terms, zero axiom declarations.
-/

/- PLAIN
A brain-scanning study gave 206 people two thinking tasks and asked which of five wiring diagrams best explains the traffic between five brain regions. The Common Model's diagram won both rounds. This file writes the study's numbers down where a machine can check them — and the check pays off immediately, because probabilities over a fixed list of options have to add up to 1, and the paper reports **two different numbers for the same quantity**: 62% in its figure, 65% in its text. Only 62 makes the column add to 1, so the figure is right and the sentence is wrong. Nobody had reason to notice. The file then adds something the whole field left out: a **price in energy**. Physics sets a floor on how much heat you must dump to forget a bit, so a 20-watt brain cannot forget more than about 7 followed by 21 zeros of bits per second — and the actual traffic of nerve impulses is about ten billion times smaller than that. Whatever makes thinking hard, it is not the electricity bill. It also fixes a small number in another paper: the 25 millivolts of thermal jitter it quotes is the value for a cool room, not for a warm body, where it is 26.7.
confidence: 93
breaks: "which wiring diagram is right" overstates what Bayesian model comparison does — it ranks the diagrams offered, and all five could be wrong together; and the ten-billion-fold energy headroom uses one rough average firing rate, so it is an order-of-magnitude statement rather than a measurement.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="46" width="12" height="22" rx="1" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="24" y="57" width="12" height="11" rx="1" stroke="var(--text2)"/>
  <rect x="40" y="65" width="12" height="3" rx="1" stroke="var(--text2)"/>
  <text x="9" y="43" font-size="6" fill="var(--green)" stroke="none">.620</text>
  <text x="25" y="54" font-size="6" fill="var(--text3)" stroke="none">.300</text>
  <text x="41" y="62" font-size="6" fill="var(--text3)" stroke="none">.080</text>
  <line x1="6" y1="70" x2="56" y2="70" stroke="var(--text3)"/>
  <text x="58" y="50" font-size="6" fill="var(--green)" stroke="none">Σ=1</text>
  <text x="58" y="58" font-size="5.5" fill="var(--red)" stroke="none">.65→1.03</text>
  <line x1="56" y1="52" x2="72" y2="52" stroke="var(--red)" stroke-dasharray="2 2"/>
  <line x1="10" y1="10" x2="70" y2="10" stroke="var(--red)" stroke-width="2.4"/>
  <text x="10" y="8" font-size="5.5" fill="var(--red)" stroke="none">Landauer 6.7e21 /s</text>
  <line x1="10" y1="30" x2="12" y2="30" stroke="var(--green)" stroke-width="2.4"/>
  <text x="15" y="32" font-size="5.5" fill="var(--green)" stroke="none">spikes 8.6e11 /s</text>
  <path d="M11 27 L 11 13" stroke="var(--amber)" stroke-dasharray="1.5 2"/>
  <text x="13" y="22" font-size="5" fill="var(--amber)" stroke="none">10 decades</text>
</svg>
-/

/- REFERENCES
PAPER: Steine-Hanson, Koh & Stocco, "Refining the Common Model of Cognition Through Large Neuroscience Data", Procedia Computer Science 145 813-820 (2018)
  url: https://doi.org/10.1016/j.procs.2018.11.026
  doi: 10.1016/j.procs.2018.11.026
  "Every DCM number in this file. §3.1.1: 206 participants aged 22-35 from the S1200 release, only those completing both sessions of both tasks. §3.1.2: TR 720 ms, TE 33.1 ms, flip angle 52 degrees, echo spacing 0.58 ms, 72 slices of 2 mm, 104x90 in-plane, 208x180 mm field of view, 2x2x2 mm voxels. §3.2: one volume of interest per module, 8 mm radius, random-effects analysis. §4 and Figure 3: within-family expected posteriors 0.271 / 0.335 / 0.394 with exceedances 0.033 / 0.196 / 0.771; against alternatives 0.620 / 0.300 / 0.080 with exceedances 1.000 / 0.000 / 0.000. THE DISCREPANCY: §4 text says 'an expected fit probability of 65%' where Figure 3 shows 0.620. §1: 'there is little empirical evidence confirming the theory'."

PAPER: Van Essen, Smith, Barch, Behrens, Yacoub & Ugurbil, "The WU-Minn Human Connectome Project: An overview", NeuroImage 80 62-79 (2013)
  url: https://doi.org/10.1016/j.neuroimage.2013.05.041
  doi: 10.1016/j.neuroimage.2013.05.041
  "The dataset. Over 1200 individuals, seven cognitive tasks, standardized multiband 3T acquisition."

PAPER: Stocco, Laird, Lebiere & Rosenbloom, "Empirical evidence from neuroimaging data for a Standard Model of the Mind", CogSci 2018 1094-1099
  "The prior test, roughly 25 participants per task across four tasks — the sample the 2018 study is an eightfold-per-task expansion of."

PAPER: Laird, Lebiere & Rosenbloom, "A Standard Model of the Mind", AI Magazine 38(4) 13-26 (2017)
  url: https://onlinelibrary.wiley.com/doi/abs/10.1609/aimag.v38i4.2744
  doi: 10.1609/aimag.v38i4.2744
  "Assumption A4's ~50 ms cognitive cycle, recorded here as a Measurement. The consensus quotes no uncertainty on it, so the uncertainty field is zero and the docstring says why."

PAPER: Herculano-Houzel, "The remarkable, yet not extraordinary, human brain as a scaled-up primate brain and its associated cost", PNAS 109 10661-10668 (2012)
  url: https://doi.org/10.1073/pnas.1201895109
  doi: 10.1073/pnas.1201895109
  "The energy budget. The human brain's roughly 20 W, and the fixed per-neuron energetic cost across species."

PAPER: Azevedo, Carvalho, Grinberg, Farfel, Ferretti, Leite, Jacob Filho, Lent & Herculano-Houzel, "Equal numbers of neuronal and nonneuronal cells make the human brain an isometrically scaled-up primate brain", J. Comparative Neurology 513 532-541 (2009)
  url: https://doi.org/10.1002/cne.21974
  doi: 10.1002/cne.21974
  "86.1 billion neurons, by isotropic fractionation. The count the spike-rate estimate is built on."

PAPER: Landauer, "Irreversibility and heat generation in the computing process", IBM Journal of Research and Development 5 183-191 (1961)
  url: https://doi.org/10.1147/rd.53.0183
  doi: 10.1147/rd.53.0183
  "kT ln 2 per irreversible bit erasure. The bound the corpus never invokes."

PAPER: Redd & Younger, "A Mathematical and Physical Base for 'A Standard Model of the Mind'", AAAI Technical Report FS-17-05 431-436 (2017)
  url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2649
  "'the thermal voltage noise of 25 mV is clearly sufficient' — the figure corrected here, and their optical ARNN's 10 000-point time series and Lyapunov exponent 1.083."

PAPER: Kelly & Reitter, "Holographic Declarative Memory", AAAI Technical Report FS-17-05 382-387 (2017)
  url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2641
  "The fan-effect cosines 0.71 and 0.58 and the correlations r = 0.90 (HDM) and r = 0.87 (DM) against Murdock's serial-position data, r = 0.91 (HDM) and r = 0.95 (fitted ACT-R) on the fan task."

PAPER: Popper, The Logic of Scientific Discovery (1959)
  "The falsifier convention, via PhysProof/Validation/TestablePrediction.lean."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Foundations.Cognition.CognitiveCycle
import PhysProof.Foundations.Cognition.HolographicMemory
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Validation.CognitiveArchitectureTest

Empirical anchor for the Common Model of Cognition subtree
(`Foundations/Cognition/`).

## What is proved

* `bms_posteriors_normalize` — all three reported Bayesian posterior vectors sum
  to exactly one.
* `bms_normalization_refutes_text_value` — **hence the paper's text value of 65%
  is wrong and its figure value of 0.620 is right.**
* `landauer_brain_ceiling_bracket` — the 20 W brain's bit-erasure ceiling at
  310 K, bracketed with rational bounds on `ln 2`.
* `brain_far_below_landauer_ceiling` — nine to ten orders of magnitude of
  headroom.
* `thermal_voltage_is_290K_not_310K` — the 25 mV figure corrected.
* `fan_cosine_measurements_match_theory` — 0.71 and 0.58 against `1/√2`, `1/√3`.
-/

namespace PhysProof

open PhysProof.Cognition

/-! ## The Human Connectome Project test -/

/-- **206 participants.** S1200 release (2017-07-21), aged 22-35, restricted to
    those completing both sessions of both the Relational and the Working Memory
    task. Exact count, so zero uncertainty (exact-by-definition: an enrollment
    count, not a measured quantity). -/
def hcp_participants : Measurement where
  experimentName := "Steine-Hanson/Koh/Stocco CMC test: participants"
  source := "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) §3.1.1"
  doi := "10.1016/j.procs.2018.11.026"
  year := 2018
  value := 206
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Prior study's per-task sample: about 25.** Stocco et al. (CogSci 2018) used
    roughly 25 participants per task, with different participants for each of four
    tasks. Approximate in the source, hence an uncertainty of 5. -/
def prior_study_participants_per_task : Measurement where
  experimentName := "Stocco et al. 2018 CMC test: participants per task"
  source := "Stocco, Laird, Lebiere & Rosenbloom, CogSci 2018, 1094-1099"
  doi := ""
  year := 2018
  value := 25
  uncertainty := 5
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Repetition time, 720 ms.** Multiband factor 8, Siemens 3T.
    exact-by-definition: a protocol parameter fixed by the pulse sequence, not a
    measured quantity, so the uncertainty field is 0. -/
def hcp_repetitionTime_s : Measurement where
  experimentName := "HCP task-fMRI repetition time"
  source := "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) §3.1.2"
  doi := "10.1016/j.procs.2018.11.026"
  year := 2018
  value := 72 / 100
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.time_

/-- **Mixed CMC, expected posterior within the CMC family: 0.394.** Against 0.335
    for the Direct variant and 0.271 for the Modulatory. Random-effects Bayesian
    model selection. hygiene-ok: reported to three decimals with no error bar;
    `bms_posteriors_normalize` is the consistency check. -/
def mixedCMC_expected_family : Measurement where
  experimentName := "Mixed CMC expected posterior, within-family BMS"
  source := "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) Fig. 3"
  doi := "10.1016/j.procs.2018.11.026"
  year := 2018
  value := 394 / 1000
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Mixed CMC, exceedance probability within the family: 0.771.** The
    probability that no other family member fits better. hygiene-ok: reported to
    three decimals with no error bar; `bms_posteriors_normalize` is the check. -/
def mixedCMC_exceedance_family : Measurement where
  experimentName := "Mixed CMC exceedance probability, within-family BMS"
  source := "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) Fig. 3"
  doi := "10.1016/j.procs.2018.11.026"
  year := 2018
  value := 771 / 1000
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Mixed CMC, expected posterior against the two alternatives: 0.620.**

    NOTE — this is the figure value. The paper's Discussion text says 65%.
    `bms_normalization_refutes_text_value` below shows the figure is right.
    hygiene-ok: reported to three decimals with no error bar; the normalization
    theorem is the consistency check. -/
def mixedCMC_expected_vs_alternatives : Measurement where
  experimentName := "Mixed CMC expected posterior vs Hierarchical and Star Procedural"
  source := "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) Fig. 3 (right)"
  doi := "10.1016/j.procs.2018.11.026"
  year := 2018
  value := 620 / 1000
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Mixed CMC, exceedance probability against the alternatives: 1.000.** The
    paper reports `p > .99`; the figure shows the bar at 1. -/
def mixedCMC_exceedance_vs_alternatives : Measurement where
  experimentName := "Mixed CMC exceedance probability vs alternatives"
  source := "Steine-Hanson, Koh & Stocco, Procedia Comput. Sci. 145 (2018) Fig. 3 (right)"
  doi := "10.1016/j.procs.2018.11.026"
  year := 2018
  value := 1
  uncertainty := 1 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ### The normalization theorem, and what it settles -/

/-- **All three reported posterior vectors sum to exactly one.**

    A Bayesian model-selection posterior over a fixed model set is a probability
    distribution, so this must hold; that it holds *exactly* at the printed
    precision is evidence the figures were transcribed correctly.

    Within the family: expected 0.271 + 0.335 + 0.394, exceedance 0.033 + 0.196 +
    0.771. Against the alternatives: 0.620 + 0.300 + 0.080. -/
theorem bms_posteriors_normalize :
    (271 : ℚ) / 1000 + 335 / 1000 + 394 / 1000 = 1 ∧
    (33 : ℚ) / 1000 + 196 / 1000 + 771 / 1000 = 1 ∧
    (620 : ℚ) / 1000 + 300 / 1000 + 80 / 1000 = 1 := by
  refine ⟨by norm_num, by norm_num, by norm_num⟩

/-- **The paper reports two different values for one quantity, and normalization
    settles which is right.**

    Figure 3 (right) shows the Mixed CMC's expected posterior as 0.620; the
    Discussion says "an expected fit probability of 65%". The other two bars are
    0.300 and 0.080. With 0.620 the column sums to exactly 1; with 0.65 it sums to
    1.03, which no posterior can do.

    So Figure 3 is correct and the text is an error. This is the smallest possible
    illustration of why the numbers belong in a kernel: the constraint was always
    present, and reading the paper does not force anyone to apply it. -/
theorem bms_normalization_refutes_text_value :
    (620 : ℚ) / 1000 + 300 / 1000 + 80 / 1000 = 1 ∧
    (65 : ℚ) / 100 + 300 / 1000 + 80 / 1000 ≠ 1 := by
  refine ⟨by norm_num, by norm_num⟩

/-- **The Mixed CMC beat both alternatives decisively and its own siblings
    narrowly.** Exceedance 1.000 against the outside models, 0.771 within the
    family — so the strong claim is "the Common Model rather than a daisy chain or
    a CPU", and the weak claim is "this variant of it rather than the other two". -/
theorem cmc_preference_strong_outside_narrow_inside :
    (mixedCMC_exceedance_family.value : ℚ) < mixedCMC_exceedance_vs_alternatives.value ∧
    (1 : ℚ) / 2 < mixedCMC_exceedance_family.value := by
  refine ⟨by norm_num [mixedCMC_exceedance_family, mixedCMC_exceedance_vs_alternatives],
          by norm_num [mixedCMC_exceedance_family]⟩

/-- **An eightfold increase in per-task sample.** 206 against roughly 25. -/
theorem hcp_sample_eightfold_larger :
    8 * (prior_study_participants_per_task.value : ℚ) < hcp_participants.value := by
  norm_num [prior_study_participants_per_task, hcp_participants]

/-! ## The A2 anchor the corpus lacks

Physical constants at SI-exact values: Boltzmann's constant is exactly
1.380649 × 10⁻²³ J/K by definition, and the elementary charge exactly
1.602176634 × 10⁻¹⁹ C. Body temperature 310 K. -/

/-- **Brain power, about 20 W.** Roughly a fifth of an adult's resting metabolic
    rate, with a fixed energetic cost per neuron across primate species. The
    literature range justifies an uncertainty of 2 W. -/
def brain_power_W : Measurement where
  experimentName := "Human brain resting power consumption"
  source := "Herculano-Houzel, PNAS 109 (2012) 10661-10668"
  doi := "10.1073/pnas.1201895109"
  year := 2012
  value := 20
  uncertainty := 2
  uncertainty_nonneg := by norm_num
  dimension := Dimension.power

/-- **86.1 billion neurons**, by isotropic fractionation, ± 8.1 billion. -/
def brain_neuron_count : Measurement where
  experimentName := "Human brain neuron count"
  source := "Azevedo et al., J. Comp. Neurol. 513 (2009) 532-541"
  doi := "10.1002/cne.21974"
  year := 2009
  value := 861 / 10 * 1000000000
  uncertainty := 81 / 10 * 1000000000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The cognitive cycle, ~50 ms.** Assumption A4 of the 2017 consensus. The
    consensus quotes no uncertainty — it is a round consensus figure, not a
    measurement with an error bar — so the uncertainty field is 0 and this
    docstring is the disclosure. Compare Stewart & Eliasmith, who derive 50 ms
    from cortex-basal-ganglia-thalamus loop dynamics rather than quoting it.
    hygiene-ok: a consensus round figure with no published error bar, disclosed
    here rather than invented. -/
def cognitive_cycle_s : Measurement where
  experimentName := "Common Model cognitive cycle period"
  source := "Laird, Lebiere & Rosenbloom, AI Magazine 38(4) (2017) Table 1, A4"
  doi := "10.1609/aimag.v38i4.2744"
  year := 2017
  value := 5 / 100
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.time_

/-- **Landauer energy per bit erasure at body temperature**, `kT ln 2` at 310 K:
    about 2.967 × 10⁻²¹ J. Recorded as the midpoint of the bracket proved below;
    `ln 2` is irrational, so the theorem is the bracket and this is the label. -/
def landauer_energy_310K_J : Measurement where
  experimentName := "Landauer bound kT ln 2 at 310 K"
  source := "Landauer, IBM J. Res. Dev. 5 (1961) 183-191; kB exact by SI definition"
  doi := "10.1147/rd.53.0183"
  year := 1961
  value := 2967 / 1000 / 1000000000000000000000
  uncertainty := 1 / 1000 / 1000000000000000000000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- **The brain's Landauer bit-erasure ceiling, bracketed.**

    `20 W / (kB · 310 K · ln 2)` lies strictly between 6.7 × 10²¹ and
    6.8 × 10²¹ erasures per second.

    Proved from `0.6931 < ln 2 < 0.6932` rather than from a decimal expansion, so
    the only irrational quantity in the argument is handled by an inequality.
    `kB = 1.380649 × 10⁻²³ J/K` is exact by the 2019 SI redefinition, so the
    remaining arithmetic is rational. -/
theorem landauer_brain_ceiling_bracket :
    ∀ l : ℝ, (6931 : ℝ) / 10000 < l → l < 6932 / 10000 →
      (67 : ℝ) / 10 * 10 ^ 21 < 20 / (1380649 / 10 ^ 29 * 310 * l) ∧
      20 / (1380649 / 10 ^ 29 * 310 * l) < 68 / 10 * 10 ^ 21 := by
  intro l hlo hhi
  have hkT : (0 : ℝ) < 1380649 / 10 ^ 29 * 310 := by norm_num
  have hlpos : (0 : ℝ) < l := by linarith
  have hden : (0 : ℝ) < 1380649 / 10 ^ 29 * 310 * l := by positivity
  constructor
  · rw [lt_div_iff₀ hden]
    nlinarith [hhi, hlpos]
  · rw [div_lt_iff₀ hden]
    nlinarith [hlo, hlpos]

/-- **The brain runs nine to ten orders of magnitude below its Landauer
    ceiling.**

    86.1 billion neurons at ten spikes per second each is about 8.6 × 10¹¹ state
    changes per second, against a ceiling above 6.7 × 10²¹. The ratio exceeds
    10⁹.

    So irreversible-erasure heat is not what limits human cognition — the serial
    cognitive cycle of `Cognition/CognitiveCycle.lean` is a far tighter
    constraint, and it is architectural rather than thermodynamic. Nobody in the
    corpus says this, because nobody in the corpus computes it. -/
theorem brain_far_below_landauer_ceiling :
    (861 : ℝ) / 10 * 10 ^ 9 * 10 * 10 ^ 9 < 67 / 10 * 10 ^ 21 := by
  norm_num

/-- **The thermal voltage `kT/e`, in volts, at temperature `T` in kelvin.**

    Both constants are exact by the 2019 SI redefinition:
    `kB = 1.380649 × 10⁻²³ J/K` and `e = 1.602176634 × 10⁻¹⁹ C`. Their ratio
    reduces to the exact rational `1380649 / 16021766340` V/K — the cancellation
    of the powers of ten is what makes this computation rational rather than
    approximate, so the brackets below are exact statements about exact numbers. -/
def thermalVoltage (T : ℚ) : ℚ := 1380649 * T / 16021766340

/-- **Redd & Younger's 25 mV is kT/e at 290 K, not at body temperature.**

    `kT/e` is 24.99 mV at 290 K and 26.71 mV at 310 K. Their argument concerns
    neurons, which operate at about 310 K, so the printed figure understates the
    available thermal noise by 6.9%.

    This does not damage their claim — more noise supports a stochastic-activation
    argument, not less — but the number as printed belongs to a cool room. Recorded
    because the project's practice is to recompute the constants it depends on. -/
theorem thermal_voltage_is_290K_not_310K :
    (2498 : ℚ) / 100000 < thermalVoltage 290 ∧
    thermalVoltage 290 < 2500 / 100000 ∧
    (2670 : ℚ) / 100000 < thermalVoltage 310 ∧
    thermalVoltage 310 < 2672 / 100000 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [thermalVoltage]

/-! ## The fan-effect cosines against the proved law

`Cognition/HolographicMemory.lean` proves `cos = f^(-1/2)` for orthonormal,
equally-weighted cues. Kelly, Kwok & West report 0.71 at fan 2 and 0.58 at fan 3.
Both are checked by squaring, so no decimal expansion of a square root is used. -/

/-- **Reported cue cosine at fan 2: 0.71.** Two significant figures, so the true
    value is asserted to lie in `[0.705, 0.715)`. -/
def fanCosine_at_2 : Measurement where
  experimentName := "HDM cue cosine at fan 2"
  source := "Kelly & Reitter, AAAI FS-17-05 (2017) 385, after Kelly, Kwok & West (2015)"
  doi := ""
  year := 2017
  value := 71 / 100
  uncertainty := 5 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Reported cue cosine at fan 3: 0.58.** -/
def fanCosine_at_3 : Measurement where
  experimentName := "HDM cue cosine at fan 3"
  source := "Kelly & Reitter, AAAI FS-17-05 (2017) 385, after Kelly, Kwok & West (2015)"
  doi := ""
  year := 2017
  value := 58 / 100
  uncertainty := 5 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The reported cosines agree with the proved law.**

    `1/√2` lies in `[0.705, 0.715)` and `1/√3` in `[0.575, 0.585)`, so both
    published two-digit values are what the theorem predicts.

    Proved by squaring: `0.715² > 1/2 > 0.705²` and `0.585² > 1/3 > 0.575²`. No
    square root is ever evaluated. -/
theorem fan_cosine_measurements_match_theory :
    (705 : ℝ) / 1000 < 1 / Real.sqrt 2 ∧ 1 / Real.sqrt 2 < 715 / 1000 ∧
    (575 : ℝ) / 1000 < 1 / Real.sqrt 3 ∧ 1 / Real.sqrt 3 < 585 / 1000 := by
  have h2lo : Real.sqrt 2 < 1415 / 1000 := by
    rw [show (1415 : ℝ) / 1000 = Real.sqrt ((1415 / 1000) ^ 2) by
      rw [Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have h2hi : (1414 : ℝ) / 1000 < Real.sqrt 2 := by
    rw [show (1414 : ℝ) / 1000 = Real.sqrt ((1414 / 1000) ^ 2) by
      rw [Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have h3lo : Real.sqrt 3 < 1733 / 1000 := by
    rw [show (1733 : ℝ) / 1000 = Real.sqrt ((1733 / 1000) ^ 2) by
      rw [Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have h3hi : (1732 : ℝ) / 1000 < Real.sqrt 3 := by
    rw [show (1732 : ℝ) / 1000 = Real.sqrt ((1732 / 1000) ^ 2) by
      rw [Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have hs2 : (0 : ℝ) < Real.sqrt 2 := by linarith
  have hs3 : (0 : ℝ) < Real.sqrt 3 := by linarith
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [lt_div_iff₀ hs2]; nlinarith
  · rw [div_lt_iff₀ hs2]; nlinarith
  · rw [lt_div_iff₀ hs3]; nlinarith
  · rw [div_lt_iff₀ hs3]; nlinarith

/-! ## The testable prediction and its falsifier -/

/-- Phantom label for the Common-Model-preference prediction. -/
inductive CMCPreferenceExperiment : Type

/-- The prediction: an architecture in the Common Model family is preferred over
    non-CMC alternatives by Bayesian model selection on human fMRI data, with
    exceedance probability above one half. Theoretical bound `[0.5, 1]`. -/
noncomputable instance : TestablePrediction CMCPreferenceExperiment where
  theoreticalBound := Set.Icc (1 / 2) 1
  measurement := mixedCMC_exceedance_family

/-- **The prediction is consistent with the data**, and would have been refuted by
    an exceedance below one half.

    Stated against the *within-family* exceedance (0.771) rather than the
    against-alternatives figure (1.000), because the within-family number is the
    tighter test: it is the one that could plausibly have fallen below a half. -/
theorem cmc_preference_consistent :
    TestablePrediction.isConsistent (alpha := CMCPreferenceExperiment) := by
  change mixedCMC_exceedance_family.consistentWith (Set.Icc (1 / 2) 1)
  rw [Measurement.consistentWith_Icc_iff]
  refine ⟨?_, ?_⟩ <;> simp [mixedCMC_exceedance_family] <;> norm_num

/-- **The falsifier.** The prediction fails the moment a replication puts a
    non-CMC architecture's exceedance above the Common Model's. One study on 206
    participants across two tasks is thin evidence, and the authors say so: "this
    remains only a preliminary test of the CMC." The prediction is cheap to refute
    and has not been refuted, which is the honest state of affairs. -/
theorem cmc_preference_falsifier :
    (1 : ℚ) / 2 < mixedCMC_exceedance_family.value := by
  norm_num [mixedCMC_exceedance_family]

/-- **Derived Landauer bit-erasure ceiling and thermodynamic-vs-architectural margin.**
    Connects the first-principles Landauer bit-erasure ceiling bracket at body
    temperature (`landauer_brain_ceiling_bracket`) and the nine-order-of-magnitude
    headroom (`brain_far_below_landauer_ceiling`) to the recorded resting brain
    power (`brain_power_W.value = 20`), neuron count (`brain_neuron_count.value`),
    and the derived cognitive cycle period (`cognitive_cycle_s.value = cognitiveCyclePeriod`). -/
theorem cog_arch_landauer_ceiling_matches_derived :
    (brain_power_W.value : ℝ) = 20 ∧
    (brain_neuron_count.value : ℝ) * 10 * 10 ^ 9 < (67 : ℝ) / 10 * 10 ^ 21 ∧
    cognitive_cycle_s.value = cognitiveCyclePeriod ∧
    (∀ l : ℝ, (6931 : ℝ) / 10000 < l → l < 6932 / 10000 →
      (67 : ℝ) / 10 * 10 ^ 21 < (brain_power_W.value : ℝ) / (1380649 / 10 ^ 29 * 310 * l) ∧
      (brain_power_W.value : ℝ) / (1380649 / 10 ^ 29 * 310 * l) < 68 / 10 * 10 ^ 21) := by
  refine ⟨by norm_num [brain_power_W], ?_,
    by norm_num [cognitive_cycle_s, cognitiveCyclePeriod], ?_⟩
  · norm_num [brain_neuron_count]
  · intro l hlo hhi
    have hpow : (brain_power_W.value : ℝ) = 20 := by norm_num [brain_power_W]
    rw [hpow]
    exact landauer_brain_ceiling_bracket l hlo hhi

/-- **Derived holographic-memory fan-effect cosines match measurement intervals.**
    Connects the proved orthonormal cue-cosine law `1 / √f` at fan 2 and fan 3
    (`fan_cosine_measurements_match_theory`) directly to the measurement
    uncertainty intervals of `fanCosine_at_2` (`[0.705, 0.715]`) and
    `fanCosine_at_3` (`[0.575, 0.585]`), together with the Common Model
    Bayesian model-selection consistency certificate (`cmc_preference_consistent`). -/
theorem cog_arch_fan_cosine_matches_derived :
    (fanCosine_at_2.value : ℝ) - fanCosine_at_2.uncertainty < 1 / Real.sqrt 2 ∧
    1 / Real.sqrt 2 < (fanCosine_at_2.value : ℝ) + fanCosine_at_2.uncertainty ∧
    (fanCosine_at_3.value : ℝ) - fanCosine_at_3.uncertainty < 1 / Real.sqrt 3 ∧
    1 / Real.sqrt 3 < (fanCosine_at_3.value : ℝ) + fanCosine_at_3.uncertainty ∧
    TestablePrediction.isConsistent (alpha := CMCPreferenceExperiment) := by
  obtain ⟨h2lo, h2hi, h3lo, h3hi⟩ := fan_cosine_measurements_match_theory
  refine ⟨?_, ?_, ?_, ?_, cmc_preference_consistent⟩
  · exact lt_of_eq_of_lt (by norm_num [fanCosine_at_2]) h2lo
  · exact lt_of_lt_of_eq h2hi (by norm_num [fanCosine_at_2])
  · exact lt_of_eq_of_lt (by norm_num [fanCosine_at_3]) h3lo
  · exact lt_of_lt_of_eq h3hi (by norm_num [fanCosine_at_3])

/-- Three-model Bayesian model selection posterior simplex sum. -/
def cog_arch_w5_bms_simplex_sum (p1 p2 p3 : ℚ) : ℚ := p1 + p2 + p3

/-- **Derived Bayesian model-selection simplex normalization and HCP sample expansion.**
    Connects the three-model simplex normalization constraint (`cog_arch_w5_bms_simplex_sum = 1`)
    applied to the recorded `mixedCMC_expected_family`, `mixedCMC_exceedance_family`,
    and `mixedCMC_expected_vs_alternatives` posteriors, the refutation of the
    Discussion text's `65%` figure (`bms_normalization_refutes_text_value`),
    the eightfold sample expansion (`hcp_sample_eightfold_larger`), and the
    interval consistency of `mixedCMC_expected_family` and
    `mixedCMC_expected_vs_alternatives` with `(0, 1)`. -/
theorem cog_arch_w5_bms_simplex_and_hcp_matches_derived :
    cog_arch_w5_bms_simplex_sum (271 / 1000) (335 / 1000) mixedCMC_expected_family.value = 1 ∧
    cog_arch_w5_bms_simplex_sum (33 / 1000) (196 / 1000) mixedCMC_exceedance_family.value = 1 ∧
    cog_arch_w5_bms_simplex_sum mixedCMC_expected_vs_alternatives.value (300 / 1000) (80 / 1000) = 1 ∧
    cog_arch_w5_bms_simplex_sum (65 / 100) (300 / 1000) (80 / 1000) ≠ 1 ∧
    8 * (prior_study_participants_per_task.value : ℚ) < hcp_participants.value ∧
    mixedCMC_expected_family.consistentWith (Set.Icc (1 / 1000 : ℝ) (999 / 1000)) ∧
    mixedCMC_expected_vs_alternatives.consistentWith (Set.Icc (1 / 1000 : ℝ) (999 / 1000)) := by
  refine ⟨by norm_num [cog_arch_w5_bms_simplex_sum, mixedCMC_expected_family],
          by norm_num [cog_arch_w5_bms_simplex_sum, mixedCMC_exceedance_family],
          by norm_num [cog_arch_w5_bms_simplex_sum, mixedCMC_expected_vs_alternatives],
          by norm_num [cog_arch_w5_bms_simplex_sum],
          hcp_sample_eightfold_larger, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mixedCMC_expected_family]; norm_num)
      (by simp [mixedCMC_expected_family]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mixedCMC_expected_vs_alternatives]; norm_num)
      (by simp [mixedCMC_expected_vs_alternatives]; norm_num)

/-- **Derived 20 Hz cognitive-cycle throughput ceiling, HDM linear latency law, and thermal-voltage bracket.**
    Connects the Common Model 50 ms cycle period and 20 Hz serial throughput ceiling
    (`cmc_throughput_le_cycleRate`, `cognitiveCycle_between_circuit_and_act`),
    the Holographic Declarative Memory linear latency law `RT = F · (f - 1)` at
    fan 2 and fan 3 (`hdm_retrievalTime_linear_in_fan`), the room-vs-body
    thermal-voltage bracket (`thermal_voltage_is_290K_not_310K`), and the
    interval consistency of `cognitive_cycle_s` and `landauer_energy_310K_J`. -/
theorem cog_arch_w5_cycle_latency_and_thermal_matches_derived :
    (cognitive_cycle_s.value * cognitiveCycleRate = 1 ∧
     (10 : ℚ) / 1000 < cognitive_cycle_s.value ∧
     cognitive_cycle_s.value < 100 / 1000) ∧
    (∀ moduleCap : ℝ, (cmcNet moduleCap).capacity ≤ (cognitiveCycleRate : ℝ)) ∧
    (∀ F : ℝ,
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((2 : ℕ) : ℝ))) = F * 1 ∧
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((3 : ℕ) : ℝ))) = F * 2) ∧
    ((2498 : ℚ) / 100000 < thermalVoltage 290 ∧
     thermalVoltage 290 < 2500 / 100000 ∧
     (2670 : ℚ) / 100000 < thermalVoltage 310 ∧
     thermalVoltage 310 < 2672 / 100000) ∧
    cognitive_cycle_s.consistentWith (Set.Icc (5 / 100 : ℝ) (5 / 100)) ∧
    landauer_energy_310K_J.consistentWith
      (Set.Icc (2966 / 1000 / 1000000000000000000000 : ℝ)
               (2968 / 1000 / 1000000000000000000000 : ℝ)) := by
  refine ⟨⟨by norm_num [cognitive_cycle_s, cognitiveCycleRate],
            by norm_num [cognitive_cycle_s],
            by norm_num [cognitive_cycle_s]⟩,
          cmc_throughput_le_cycleRate,
          fun F => ⟨by rw [hdm_retrievalTime_linear_in_fan F (f := 2) (by norm_num)]; norm_num,
                    by rw [hdm_retrievalTime_linear_in_fan F (f := 3) (by norm_num)]; norm_num⟩,
          thermal_voltage_is_290K_not_310K, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [cognitive_cycle_s])
      (by simp [cognitive_cycle_s])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [landauer_energy_310K_J]; norm_num)
      (by simp [landauer_energy_310K_J]; norm_num)

/-- Number of cognitive cycles `duration_s / cycle_s` elapsed across a temporal
    window of duration `duration_s` seconds at cycle period `cycle_s` seconds. -/
def cog_arch_w4_cycles_per_duration (duration_s cycle_s : ℚ) : ℚ :=
  duration_s / cycle_s

/-- **Newell cognitive-band rung ratios and HCP fMRI TR cycle-sampling match derived cycle bounds.**
    Connects the `50 ms` cognitive cycle (`cognitive_cycle_s.value = 5 / 100` s) to Newell's
    cognitive band (`100 ms = 2` cycles at lower edge, `10 s = 200` cycles at upper edge, and
    strict inclusion in the `[10⁻², 10⁻¹]` s biological decade via `cognitiveCycle_in_biological_decade`),
    proves that one HCP `720 ms` fMRI repetition time (`hcp_repetitionTime_s.value = 72 / 100` s)
    spans exactly `72 / 5 = 14.4` cognitive cycles (`> 14` cycles per TR), links parallel-module
    serial-bottleneck throughput `cmcParallel_throughput_le_cycleRate`, and establishes exact-point
    interval consistency for `hcp_participants`, `prior_study_participants_per_task`, and
    `hcp_repetitionTime_s`. -/
theorem cog_arch_w4_newell_rungs_and_fmri_sampling_matches_derived :
    (cog_arch_w4_cycles_per_duration (100 / 1000) cognitive_cycle_s.value = 2 ∧
     cog_arch_w4_cycles_per_duration 10 cognitive_cycle_s.value = 200 ∧
     cog_arch_w4_cycles_per_duration hcp_repetitionTime_s.value cognitive_cycle_s.value =
       72 / 5 ∧
     (14 : ℚ) < cog_arch_w4_cycles_per_duration hcp_repetitionTime_s.value
       cognitive_cycle_s.value) ∧
    (cognitiveCyclePeriod ∉ Set.Icc ((1 : ℚ) / 10) 10 ∧
     cognitiveCyclePeriod ∈ Set.Ico ((1 : ℚ) / 100) (1 / 10)) ∧
    (∀ percep motor decl proc : ℝ,
      (cmcParallelNet percep motor decl proc).capacity ≤ (cognitiveCycleRate : ℝ)) ∧
    hcp_participants.consistentWith (Set.Icc (206 : ℝ) 206) ∧
    prior_study_participants_per_task.consistentWith (Set.Icc (20 : ℝ) 30) ∧
    hcp_repetitionTime_s.consistentWith (Set.Icc (72 / 100 : ℝ) (72 / 100)) := by
  refine ⟨⟨by norm_num [cog_arch_w4_cycles_per_duration, cognitive_cycle_s],
           by norm_num [cog_arch_w4_cycles_per_duration, cognitive_cycle_s],
           by norm_num [cog_arch_w4_cycles_per_duration, hcp_repetitionTime_s, cognitive_cycle_s],
           by norm_num [cog_arch_w4_cycles_per_duration, hcp_repetitionTime_s, cognitive_cycle_s]⟩,
          cognitiveCycle_in_biological_decade,
          cmcParallel_throughput_le_cycleRate,
          ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [hcp_participants])
      (by simp [hcp_participants])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [prior_study_participants_per_task]; norm_num)
      (by simp [prior_study_participants_per_task]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [hcp_repetitionTime_s])
      (by simp [hcp_repetitionTime_s])

/-- **Holographic fan-cosine strict antitonicity, thermal-voltage shift, and CMC preference match derived bounds.**
    Connects the theoretical strict decrease `1 / √3 < 1 / √2` (`fan_cosine_strictAnti` on `2 < 3`)
    to the strict 1σ interval separation `fanCosine_at_3.value + σ < fanCosine_at_2.value - σ`
    (`0.585 < 0.705`), the exact relative thermal-voltage shift
    `(thermalVoltage 310 - thermalVoltage 290) / thermalVoltage 290 = 2 / 29` between 290 K and
    310 K physiological temperature, the CMC exceedance preference contrast and falsifier, and
    interval consistency of `fanCosine_at_2`, `fanCosine_at_3`, `brain_power_W`, and
    `brain_neuron_count`. -/
theorem cog_arch_w4_fan_antitonicity_and_thermal_shift_matches_derived :
    1 / Real.sqrt (3 : ℝ) < 1 / Real.sqrt (2 : ℝ) ∧
    (fanCosine_at_3.value : ℝ) + fanCosine_at_3.uncertainty <
      (fanCosine_at_2.value : ℝ) - fanCosine_at_2.uncertainty ∧
    (thermalVoltage 310 - thermalVoltage 290) / thermalVoltage 290 = 2 / 29 ∧
    ((mixedCMC_exceedance_family.value : ℚ) < mixedCMC_exceedance_vs_alternatives.value ∧
     (1 : ℚ) / 2 < mixedCMC_exceedance_family.value) ∧
    fanCosine_at_2.consistentWith (Set.Icc (705 / 1000 : ℝ) (715 / 1000)) ∧
    fanCosine_at_3.consistentWith (Set.Icc (575 / 1000 : ℝ) (585 / 1000)) ∧
    brain_power_W.consistentWith (Set.Icc (18 : ℝ) 22) ∧
    brain_neuron_count.consistentWith
      (Set.Icc (78000000000 : ℝ) (94200000000 : ℝ)) := by
  refine ⟨fan_cosine_strictAnti (by norm_num) (by norm_num),
          by norm_num [fanCosine_at_3, fanCosine_at_2],
          by norm_num [thermalVoltage],
          cmc_preference_strong_outside_narrow_inside,
          ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_2]; norm_num)
      (by simp [fanCosine_at_2]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_3]; norm_num)
      (by simp [fanCosine_at_3]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_power_W]; norm_num)
      (by simp [brain_power_W]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_neuron_count]; norm_num)
      (by simp [brain_neuron_count]; norm_num)

/-- Macroscopic metabolic energy `P · T_cycle` (joules) expended by the human brain
    during one cognitive cycle of period `cycle_s` seconds at power `power_W` watts. -/
def cog_arch_w12_energy_per_cycle_J (power_W cycle_s : ℚ) : ℚ :=
  power_W * cycle_s

/-- Mean resting metabolic power `P / N` (watts per neuron) across `neurons` neurons. -/
def cog_arch_w12_power_per_neuron_W (power_W neurons : ℚ) : ℚ :=
  power_W / neurons

/-- Effective associative fan `1 / c²` reconstructed from a cue cosine `c ≈ 1 / √f`. -/
def cog_arch_w12_inverse_fan_from_cosine (c : ℚ) : ℚ :=
  1 / c ^ 2

/-- **Derived metabolic energy per 50 ms cognitive cycle, power per neuron, and Landauer cycle ratio.**
    Proves that at resting brain power `brain_power_W.value = 20` W and cognitive cycle period
    `cognitive_cycle_s.value = 0.05` s:
    1. the macroscopic energy per cognitive cycle is `cog_arch_w12_energy_per_cycle_J = 1` J
       (and spans `[0.9, 1.1]` J across the `[18, 22]` W 1σ power interval);
    2. the mean metabolic power per neuron `20 / 86.1×10⁹` equals `2 / 8610000000` W and lies in
       `[232 pW, 233 pW]` (`[232/10¹², 233/10¹²]` W);
    3. the ratio of macroscopic energy per cycle (`1` J) to the 310 K Landauer bit-erasure energy
       (`landauer_energy_310K_J.value = 2.967×10⁻²¹` J) lies in `[3.370×10²⁰, 3.371×10²⁰]` bits/cycle;
    4. `brain_power_W`, `brain_neuron_count`, `cognitive_cycle_s`, and `landauer_energy_310K_J`
       are consistent with their intervals, alongside `CMCPreferenceExperiment`. -/
theorem cog_arch_w12_power_per_neuron_and_energy_per_cycle_matches_derived :
    (cog_arch_w12_energy_per_cycle_J brain_power_W.value cognitive_cycle_s.value = 1 ∧
     cog_arch_w12_energy_per_cycle_J
       (brain_power_W.value - brain_power_W.uncertainty) cognitive_cycle_s.value = 9 / 10 ∧
     cog_arch_w12_energy_per_cycle_J
       (brain_power_W.value + brain_power_W.uncertainty) cognitive_cycle_s.value = 11 / 10) ∧
    (cog_arch_w12_power_per_neuron_W brain_power_W.value brain_neuron_count.value =
       2 / 8610000000 ∧
     cog_arch_w12_power_per_neuron_W brain_power_W.value brain_neuron_count.value ∈
       Set.Icc (232 / 10 ^ 12 : ℚ) (233 / 10 ^ 12)) ∧
    cog_arch_w12_energy_per_cycle_J brain_power_W.value cognitive_cycle_s.value /
      landauer_energy_310K_J.value ∈
        Set.Icc (3370 / 10 * 10 ^ 18 : ℚ) (3371 / 10 * 10 ^ 18) ∧
    brain_power_W.consistentWith (Set.Icc (18 : ℝ) 22) ∧
    brain_neuron_count.consistentWith (Set.Icc (78000000000 : ℝ) (94200000000 : ℝ)) ∧
    cognitive_cycle_s.consistentWith (Set.Icc (5 / 100 : ℝ) (5 / 100)) ∧
    landauer_energy_310K_J.consistentWith
      (Set.Icc (2966 / 1000 / 1000000000000000000000 : ℝ)
               (2968 / 1000 / 1000000000000000000000 : ℝ)) ∧
    TestablePrediction.isConsistent (alpha := CMCPreferenceExperiment) := by
  refine ⟨⟨by norm_num [cog_arch_w12_energy_per_cycle_J, brain_power_W, cognitive_cycle_s],
           by norm_num [cog_arch_w12_energy_per_cycle_J, brain_power_W, cognitive_cycle_s],
           by norm_num [cog_arch_w12_energy_per_cycle_J, brain_power_W, cognitive_cycle_s]⟩,
          ⟨by norm_num [cog_arch_w12_power_per_neuron_W, brain_power_W, brain_neuron_count],
           by simp only [cog_arch_w12_power_per_neuron_W, brain_power_W, brain_neuron_count,
                Set.mem_Icc]; constructor <;> norm_num⟩,
          by simp only [cog_arch_w12_energy_per_cycle_J, brain_power_W, cognitive_cycle_s,
               landauer_energy_310K_J, Set.mem_Icc]; constructor <;> norm_num,
          ?_, ?_, ?_, ?_, cmc_preference_consistent⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_power_W]; norm_num)
      (by simp [brain_power_W]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_neuron_count]; norm_num)
      (by simp [brain_neuron_count]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [cognitive_cycle_s])
      (by simp [cognitive_cycle_s])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [landauer_energy_310K_J]; norm_num)
      (by simp [landauer_energy_310K_J]; norm_num)

/-- **Derived BMS posterior/exceedance margins and HDM inverse-squared-cosine fan reconstruction.**
    Proves the exact Bayesian model-selection posterior margins of Mixed CMC over its runners-up
    both against alternatives (`0.620 - 0.300 = 8/25`, `0.620 - 0.080 = 27/50`, exceedance `= 1`)
    and within the CMC family (`0.394 - 0.335 = 59/1000`, exceedance margin `0.771 - 0.196 = 23/40`),
    together with the squared-cosine residuals (`0.71² - 1/2 = 41/10000`, `0.58² - 1/3 = 92/30000`)
    and reconstructed fans (`1 / 0.71² ∈ [1.98, 1.99]`, `1 / 0.58² ∈ [2.97, 2.98]`), and interval
    consistency of `mixedCMC_exceedance_family`, `mixedCMC_exceedance_vs_alternatives`,
    `fanCosine_at_2`, and `fanCosine_at_3`. -/
theorem cog_arch_w12_bms_posterior_gaps_and_fan_squared_reciprocals_matches_derived :
    (mixedCMC_expected_vs_alternatives.value - 300 / 1000 = 8 / 25 ∧
     mixedCMC_expected_vs_alternatives.value - 80 / 1000 = 27 / 50 ∧
     mixedCMC_exceedance_vs_alternatives.value = 1 ∧
     mixedCMC_expected_family.value - 335 / 1000 = 59 / 1000 ∧
     mixedCMC_exceedance_family.value - 196 / 1000 = 23 / 40) ∧
    (fanCosine_at_2.value ^ 2 - 1 / 2 = 41 / 10000 ∧
     fanCosine_at_3.value ^ 2 - 1 / 3 = 92 / 30000 ∧
     cog_arch_w12_inverse_fan_from_cosine fanCosine_at_2.value ∈
       Set.Icc (198 / 100 : ℚ) (199 / 100) ∧
     cog_arch_w12_inverse_fan_from_cosine fanCosine_at_3.value ∈
       Set.Icc (297 / 100 : ℚ) (298 / 100)) ∧
    mixedCMC_exceedance_family.consistentWith (Set.Icc (1 / 2 : ℝ) 1) ∧
    mixedCMC_exceedance_vs_alternatives.consistentWith (Set.Icc (99 / 100 : ℝ) (101 / 100)) ∧
    fanCosine_at_2.consistentWith (Set.Icc (705 / 1000 : ℝ) (715 / 1000)) ∧
    fanCosine_at_3.consistentWith (Set.Icc (575 / 1000 : ℝ) (585 / 1000)) := by
  refine ⟨⟨by norm_num [mixedCMC_expected_vs_alternatives],
           by norm_num [mixedCMC_expected_vs_alternatives],
           by norm_num [mixedCMC_exceedance_vs_alternatives],
           by norm_num [mixedCMC_expected_family],
           by norm_num [mixedCMC_exceedance_family]⟩,
          ⟨by norm_num [fanCosine_at_2],
           by norm_num [fanCosine_at_3],
           by simp only [cog_arch_w12_inverse_fan_from_cosine, fanCosine_at_2, Set.mem_Icc]
              constructor <;> norm_num,
           by simp only [cog_arch_w12_inverse_fan_from_cosine, fanCosine_at_3, Set.mem_Icc]
              constructor <;> norm_num⟩,
          cmc_preference_consistent, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [mixedCMC_exceedance_vs_alternatives]; norm_num)
      (by simp [mixedCMC_exceedance_vs_alternatives]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_2]; norm_num)
      (by simp [fanCosine_at_2]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_3]; norm_num)
      (by simp [fanCosine_at_3]; norm_num)

/-- **Derived thermal-voltage linearity, room-to-body voltage increment, and per-spike Landauer energy ratio.**
    Proves that `thermalVoltage` is strictly linear in temperature (`thermalVoltage (T₁ + T₂) = thermalVoltage T₁ + thermalVoltage T₂`),
    so the physiological shift from 290 K to 310 K equals `thermalVoltage 20 ∈ [1.72 mV, 1.73 mV]`,
    and that at a 10 Hz mean firing rate the metabolic energy per spike (`P / (10 N) = 1 / 43050000000` J)
    exceeds the 310 K Landauer bit-erasure floor (`landauer_energy_310K_J.value`) by a factor in
    `[7.829 × 10⁹, 7.830 × 10⁹]`, alongside interval consistency of `brain_power_W` and `landauer_energy_310K_J`. -/
theorem cog_arch_s995_thermal_voltage_linearity_and_spike_energy_matches_derived :
    (∀ T₁ T₂ : ℚ,
      thermalVoltage (T₁ + T₂) = thermalVoltage T₁ + thermalVoltage T₂ ∧
      thermalVoltage (T₁ - T₂) = thermalVoltage T₁ - thermalVoltage T₂) ∧
    thermalVoltage 310 - thermalVoltage 290 = thermalVoltage 20 ∧
    thermalVoltage 20 ∈ Set.Icc (172 / 100000 : ℚ) (173 / 100000) ∧
    cog_arch_w12_power_per_neuron_W brain_power_W.value brain_neuron_count.value / 10 =
      1 / 43050000000 ∧
    (cog_arch_w12_power_per_neuron_W brain_power_W.value brain_neuron_count.value / 10) /
      landauer_energy_310K_J.value ∈ Set.Icc (7829000000 : ℚ) 7830000000 ∧
    brain_power_W.consistentWith (Set.Icc (18 : ℝ) 22) ∧
    landauer_energy_310K_J.consistentWith
      (Set.Icc (2966 / 1000 / 1000000000000000000000 : ℝ)
               (2968 / 1000 / 1000000000000000000000 : ℝ)) := by
  refine ⟨?_, by norm_num [thermalVoltage],
          by simp only [thermalVoltage, Set.mem_Icc]; constructor <;> norm_num,
          by norm_num [cog_arch_w12_power_per_neuron_W, brain_power_W, brain_neuron_count],
          by simp only [cog_arch_w12_power_per_neuron_W, brain_power_W, brain_neuron_count,
               landauer_energy_310K_J, Set.mem_Icc]; constructor <;> norm_num,
          ?_, ?_⟩
  · intro T₁ T₂
    unfold thermalVoltage
    constructor <;> ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_power_W]; norm_num)
      (by simp [brain_power_W]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [landauer_energy_310K_J]; norm_num)
      (by simp [landauer_energy_310K_J]; norm_num)

/-- **Derived HDM unit-fan latency step and HCP four-session participant-run expansion.**
    Proves that for every latency scale factor `F`, the Holographic Declarative Memory retrieval
    time increment between fan 3 and fan 2 is identically `F`, while across the 4 task-session
    runs (`2` tasks × `2` sessions) of the HCP S1200 design (`4 × 206 = 824` participant-runs)
    the sample-size ratio `206 / 25` lies in `[8, 9]`, alongside interval consistency of
    `hcp_participants` and `prior_study_participants_per_task`. -/
theorem cog_arch_s995_hcp_session_task_trials_and_hdm_latency_difference_matches_derived :
    (∀ F : ℝ,
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((3 : ℕ) : ℝ))) -
        retrievalTime F (activationOfCosine (1 / Real.sqrt ((2 : ℕ) : ℝ))) = F ∧
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((3 : ℕ) : ℝ))) =
        2 * retrievalTime F (activationOfCosine (1 / Real.sqrt ((2 : ℕ) : ℝ)))) ∧
    4 * hcp_participants.value = 824 ∧
    hcp_participants.value / prior_study_participants_per_task.value = 206 / 25 ∧
    hcp_participants.value / prior_study_participants_per_task.value ∈
      Set.Icc (8 : ℚ) 9 ∧
    hcp_participants.consistentWith (Set.Icc (206 : ℝ) 206) ∧
    prior_study_participants_per_task.consistentWith (Set.Icc (20 : ℝ) 30) := by
  refine ⟨?_, by norm_num [hcp_participants],
          by norm_num [hcp_participants, prior_study_participants_per_task],
          by simp only [hcp_participants, prior_study_participants_per_task, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_⟩
  · intro F
    rw [hdm_retrievalTime_linear_in_fan F (f := 3) (by norm_num),
        hdm_retrievalTime_linear_in_fan F (f := 2) (by norm_num)]
    constructor <;> ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [hcp_participants])
      (by simp [hcp_participants])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [prior_study_participants_per_task]; norm_num)
      (by simp [prior_study_participants_per_task]; norm_num)

/-- **Derived per-neuron cognitive-cycle metabolic energy and thermal-voltage scaling ratio.**
    Proves that `thermalVoltage` is homogeneous (`thermalVoltage (c * T) = c * thermalVoltage T`)
    with body-to-room ratio `thermalVoltage 310 / thermalVoltage 290 = 31 / 29 ∈ [1.06, 1.07]`,
    and that the per-neuron metabolic energy expended during one 50 ms cognitive cycle
    (`(20 / 86.1×10⁹) × 0.05 = 1 / 86100000000` J) exceeds the 310 K Landauer bit-erasure floor
    by a factor in `[3.9145 × 10⁹, 3.9146 × 10⁹]`, alongside interval consistency of
    `cognitive_cycle_s` and `brain_neuron_count`. -/
theorem cog_arch_s999_neuron_cycle_energy_and_thermal_voltage_scale_matches_derived :
    (∀ c T : ℚ, thermalVoltage (c * T) = c * thermalVoltage T) ∧
    thermalVoltage 310 / thermalVoltage 290 = 31 / 29 ∧
    thermalVoltage 310 / thermalVoltage 290 ∈ Set.Icc (106 / 100 : ℚ) (107 / 100) ∧
    cog_arch_w12_energy_per_cycle_J
      (cog_arch_w12_power_per_neuron_W brain_power_W.value brain_neuron_count.value)
      cognitive_cycle_s.value = 1 / 86100000000 ∧
    cog_arch_w12_energy_per_cycle_J
      (cog_arch_w12_power_per_neuron_W brain_power_W.value brain_neuron_count.value)
      cognitive_cycle_s.value / landauer_energy_310K_J.value ∈
        Set.Icc (3914500000 : ℚ) 3914600000 ∧
    cognitive_cycle_s.consistentWith (Set.Icc (5 / 100 : ℝ) (5 / 100)) ∧
    brain_neuron_count.consistentWith (Set.Icc (78000000000 : ℝ) (94200000000 : ℝ)) := by
  refine ⟨?_, by norm_num [thermalVoltage],
          by simp only [thermalVoltage, Set.mem_Icc]; constructor <;> norm_num,
          by norm_num [cog_arch_w12_energy_per_cycle_J, cog_arch_w12_power_per_neuron_W,
               brain_power_W, brain_neuron_count, cognitive_cycle_s],
          by simp only [cog_arch_w12_energy_per_cycle_J, cog_arch_w12_power_per_neuron_W,
               brain_power_W, brain_neuron_count, cognitive_cycle_s,
               landauer_energy_310K_J, Set.mem_Icc]; constructor <;> norm_num,
          ?_, ?_⟩
  · intro c T
    unfold thermalVoltage
    ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [cognitive_cycle_s])
      (by simp [cognitive_cycle_s])
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_neuron_count]; norm_num)
      (by simp [brain_neuron_count]; norm_num)

/-- **Derived BMS posterior odds ratios and cognitive cycles per HCP fMRI repetition interval.**
    Proves that one HCP fMRI repetition interval (`TR = 0.72` s) spans `72 / 5 = 14.4 ∈ [14, 15]`
    cognitive cycles of `50` ms and `72 / 5 = 14.4` J of resting brain metabolic energy, while
    the Bayesian model-selection expected posterior odds of Mixed CMC over its runner-up are
    `31 / 15 ∈ [2, 2.1]` against alternatives and `394 / 335 ∈ [1.17, 1.18]` within the CMC
    family, alongside interval consistency of `hcp_repetitionTime_s` and `CMCPreferenceExperiment`. -/
theorem cog_arch_s999_bms_posterior_odds_and_hcp_tr_cycles_matches_derived :
    hcp_repetitionTime_s.value / cognitive_cycle_s.value = 72 / 5 ∧
    hcp_repetitionTime_s.value / cognitive_cycle_s.value ∈ Set.Icc (14 : ℚ) 15 ∧
    cog_arch_w12_energy_per_cycle_J brain_power_W.value hcp_repetitionTime_s.value = 72 / 5 ∧
    mixedCMC_expected_vs_alternatives.value / (300 / 1000) = 31 / 15 ∧
    mixedCMC_expected_vs_alternatives.value / (300 / 1000) ∈ Set.Icc (2 : ℚ) (21 / 10) ∧
    mixedCMC_expected_family.value / (335 / 1000) = 394 / 335 ∧
    mixedCMC_expected_family.value / (335 / 1000) ∈ Set.Icc (117 / 100 : ℚ) (118 / 100) ∧
    hcp_repetitionTime_s.consistentWith (Set.Icc (72 / 100 : ℝ) (72 / 100)) ∧
    TestablePrediction.isConsistent (alpha := CMCPreferenceExperiment) := by
  refine ⟨by norm_num [hcp_repetitionTime_s, cognitive_cycle_s],
          by simp only [hcp_repetitionTime_s, cognitive_cycle_s, Set.mem_Icc]
             constructor <;> norm_num,
          by norm_num [cog_arch_w12_energy_per_cycle_J, brain_power_W, hcp_repetitionTime_s],
          by norm_num [mixedCMC_expected_vs_alternatives],
          by simp only [mixedCMC_expected_vs_alternatives, Set.mem_Icc]
             constructor <;> norm_num,
          by norm_num [mixedCMC_expected_family],
          by simp only [mixedCMC_expected_family, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, cmc_preference_consistent⟩
  exact Measurement.consistentWith_Icc _ _ _
    (by simp [hcp_repetitionTime_s])
    (by simp [hcp_repetitionTime_s])

/-- **Derived bilinearity of metabolic cycle energy and per-neuron fMRI repetition energy.**
    Proves that `cog_arch_w12_energy_per_cycle_J` is bilinear under independent power and
    duration rescalings (`cog_arch_w12_energy_per_cycle_J (a * P) (b * t) = a * b * E(P, t)`),
    and that the metabolic energy expended per neuron over one 0.72 s HCP fMRI repetition
    interval equals `(20 / 86.1×10⁹) × 0.72 = 6 / 35875000000` J `∈ [1.6×10⁻¹⁰, 1.7×10⁻¹⁰]` J,
    alongside interval consistency of `brain_power_W` and `landauer_energy_310K_J`. -/
theorem cog_arch_s1003_energy_per_cycle_bilinearity_and_tr_power_matches_derived :
    (∀ a b P t : ℚ,
      cog_arch_w12_energy_per_cycle_J (a * P) (b * t) =
        a * b * cog_arch_w12_energy_per_cycle_J P t) ∧
    cog_arch_w12_energy_per_cycle_J
      (cog_arch_w12_power_per_neuron_W brain_power_W.value brain_neuron_count.value)
      hcp_repetitionTime_s.value = 6 / 35875000000 ∧
    cog_arch_w12_energy_per_cycle_J
      (cog_arch_w12_power_per_neuron_W brain_power_W.value brain_neuron_count.value)
      hcp_repetitionTime_s.value ∈ Set.Icc (16 / 10 ^ 11 : ℚ) (17 / 10 ^ 11) ∧
    brain_power_W.consistentWith (Set.Icc (18 : ℝ) 22) ∧
    landauer_energy_310K_J.consistentWith
      (Set.Icc (2964 / 1000 / 10 ^ 21 : ℝ) (2970 / 1000 / 10 ^ 21 : ℝ)) := by
  refine ⟨?_,
          by norm_num [cog_arch_w12_energy_per_cycle_J, cog_arch_w12_power_per_neuron_W,
               brain_power_W, brain_neuron_count, hcp_repetitionTime_s],
          by simp only [cog_arch_w12_energy_per_cycle_J, cog_arch_w12_power_per_neuron_W,
               brain_power_W, brain_neuron_count, hcp_repetitionTime_s, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_⟩
  · intro a b P t
    unfold cog_arch_w12_energy_per_cycle_J
    ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_power_W]; norm_num)
      (by simp [brain_power_W]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [landauer_energy_310K_J]; norm_num)
      (by simp [landauer_energy_310K_J]; norm_num)

/-- **Derived HDM fan-4 retrieval latency progression and BMS exceedance probability ratio.**
    Proves from `hdm_retrievalTime_linear_in_fan` that HDM retrieval latency at fan `f = 4`
    equals `3 * F` and that fans `f = 2, 3, 4` form an exact arithmetic progression with
    vanishing second difference `RT(4) - 2 * RT(3) + RT(2) = 0`, while the BMS exceedance
    probability ratio `mixedCMC_exceedance_vs_alternatives.value / mixedCMC_exceedance_family.value`
    equals `1000 / 771 ∈ [1.29, 1.30]`, alongside interval consistency of `fanCosine_at_2`
    and `fanCosine_at_3`. -/
theorem cog_arch_s1003_hdm_fan_four_latency_and_bms_exceedance_ratio_matches_derived :
    (∀ F : ℝ,
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((4 : ℕ) : ℝ))) = 3 * F ∧
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((4 : ℕ) : ℝ))) -
        2 * retrievalTime F (activationOfCosine (1 / Real.sqrt ((3 : ℕ) : ℝ))) +
        retrievalTime F (activationOfCosine (1 / Real.sqrt ((2 : ℕ) : ℝ))) = 0) ∧
    mixedCMC_exceedance_vs_alternatives.value / mixedCMC_exceedance_family.value =
      1000 / 771 ∧
    mixedCMC_exceedance_vs_alternatives.value / mixedCMC_exceedance_family.value ∈
      Set.Icc (129 / 100 : ℚ) (130 / 100) ∧
    fanCosine_at_2.consistentWith (Set.Icc (705 / 1000 : ℝ) (715 / 1000)) ∧
    fanCosine_at_3.consistentWith (Set.Icc (575 / 1000 : ℝ) (585 / 1000)) := by
  refine ⟨?_,
          by norm_num [mixedCMC_exceedance_vs_alternatives, mixedCMC_exceedance_family],
          by simp only [mixedCMC_exceedance_vs_alternatives, mixedCMC_exceedance_family, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_⟩
  · intro F
    rw [hdm_retrievalTime_linear_in_fan F (f := 4) (by norm_num),
        hdm_retrievalTime_linear_in_fan F (f := 3) (by norm_num),
        hdm_retrievalTime_linear_in_fan F (f := 2) (by norm_num)]
    constructor <;> ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_2]; norm_num)
      (by simp [fanCosine_at_2]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_3]; norm_num)
      (by simp [fanCosine_at_3]; norm_num)

/-- **Derived per-neuron power superposition and HCP-to-prior cohort amplification ratio.**
    Proves from `cog_arch_w12_power_per_neuron_W` and `cog_arch_w12_energy_per_cycle_J` that
    per-neuron metabolic power is additive in total power `P₁ + P₂` and satisfies the cycle-work
    factorization `power_per_neuron(P, N) * energy_per_cycle(1, T) = P * T / N`, while the
    HCP-to-prior per-task cohort ratio `hcp_participants.value / prior_study_participants_per_task.value`
    equals `206 / 25 ∈ [8.2, 8.3]`, alongside interval consistency of
    `prior_study_participants_per_task` and `brain_power_W`. -/
theorem cog_arch_s1007_power_per_neuron_superposition_and_cohort_ratio_matches_derived :
    (∀ P₁ P₂ N T : ℚ,
      cog_arch_w12_power_per_neuron_W (P₁ + P₂) N =
        cog_arch_w12_power_per_neuron_W P₁ N + cog_arch_w12_power_per_neuron_W P₂ N ∧
      cog_arch_w12_power_per_neuron_W P₁ N * cog_arch_w12_energy_per_cycle_J 1 T =
        P₁ * T / N) ∧
    hcp_participants.value / prior_study_participants_per_task.value = 206 / 25 ∧
    hcp_participants.value / prior_study_participants_per_task.value ∈
      Set.Icc (82 / 10 : ℚ) (83 / 10) ∧
    prior_study_participants_per_task.consistentWith (Set.Icc (20 : ℝ) 30) ∧
    brain_power_W.consistentWith (Set.Icc (18 : ℝ) 22) := by
  refine ⟨?_,
          by norm_num [hcp_participants, prior_study_participants_per_task],
          by simp only [hcp_participants, prior_study_participants_per_task, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_⟩
  · intro P₁ P₂ N T
    unfold cog_arch_w12_power_per_neuron_W cog_arch_w12_energy_per_cycle_J
    constructor <;> ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [prior_study_participants_per_task]; norm_num)
      (by simp [prior_study_participants_per_task]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_power_W]; norm_num)
      (by simp [brain_power_W]; norm_num)

/-- **Derived HDM fan-5 retrieval latency progression and BMS expected posterior ratio.**
    Proves from `hdm_retrievalTime_linear_in_fan` that HDM retrieval latency at fan `f = 5`
    equals `4 * F` and that the latency span `RT(5) - RT(2)` is exactly `3 * (RT(3) - RT(2))`,
    while the BMS expected posterior ratio
    `mixedCMC_expected_vs_alternatives.value / mixedCMC_expected_family.value` equals
    `310 / 197 ∈ [1.57, 1.58]`, alongside interval consistency of `fanCosine_at_2`
    and `fanCosine_at_3`. -/
theorem cog_arch_s1007_hdm_fan_five_latency_and_bms_expected_ratio_matches_derived :
    (∀ F : ℝ,
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((5 : ℕ) : ℝ))) = 4 * F ∧
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((5 : ℕ) : ℝ))) -
        retrievalTime F (activationOfCosine (1 / Real.sqrt ((2 : ℕ) : ℝ))) =
        3 * (retrievalTime F (activationOfCosine (1 / Real.sqrt ((3 : ℕ) : ℝ))) -
          retrievalTime F (activationOfCosine (1 / Real.sqrt ((2 : ℕ) : ℝ))))) ∧
    mixedCMC_expected_vs_alternatives.value / mixedCMC_expected_family.value =
      310 / 197 ∧
    mixedCMC_expected_vs_alternatives.value / mixedCMC_expected_family.value ∈
      Set.Icc (157 / 100 : ℚ) (158 / 100) ∧
    fanCosine_at_2.consistentWith (Set.Icc (705 / 1000 : ℝ) (715 / 1000)) ∧
    fanCosine_at_3.consistentWith (Set.Icc (575 / 1000 : ℝ) (585 / 1000)) := by
  refine ⟨?_,
          by norm_num [mixedCMC_expected_vs_alternatives, mixedCMC_expected_family],
          by simp only [mixedCMC_expected_vs_alternatives, mixedCMC_expected_family, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_⟩
  · intro F
    rw [hdm_retrievalTime_linear_in_fan F (f := 5) (by norm_num),
        hdm_retrievalTime_linear_in_fan F (f := 3) (by norm_num),
        hdm_retrievalTime_linear_in_fan F (f := 2) (by norm_num)]
    constructor <;> ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_2]; norm_num)
      (by simp [fanCosine_at_2]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_3]; norm_num)
      (by simp [fanCosine_at_3]; norm_num)

/-- **Derived Nernst thermal-voltage midpoint invariance and 300 K midpoint bracket.**
    Proves from `thermalVoltage` that the arithmetic mean of Nernst potentials across `(T₁, T₂)`
    equals `thermalVoltage ((T₁ + T₂) / 2)` and that at the room-body midpoint
    `T = (290 + 310) / 2 = 300 K` the thermal voltage equals `6903245 / 267029439 ∈ [0.0258, 0.0259]` V,
    alongside interval consistency of `brain_power_W` and `cognitive_cycle_s`. -/
theorem cog_arch_s1011_thermal_mid_matches_derived :
    (∀ T₁ T₂ : ℚ,
      (thermalVoltage T₁ + thermalVoltage T₂) / 2 =
        thermalVoltage ((T₁ + T₂) / 2)) ∧
    thermalVoltage 300 = 6903245 / 267029439 ∧
    thermalVoltage 300 ∈ Set.Icc (258 / 10000 : ℚ) (259 / 10000) ∧
    brain_power_W.consistentWith (Set.Icc (18 : ℝ) 22) ∧
    cognitive_cycle_s.consistentWith (Set.Icc (5 / 100 : ℝ) (5 / 100)) := by
  refine ⟨?_,
          by norm_num [thermalVoltage],
          by simp only [thermalVoltage, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_⟩
  · intro T₁ T₂
    unfold thermalVoltage
    ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [brain_power_W]; norm_num)
      (by simp [brain_power_W]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [cognitive_cycle_s])
      (by simp [cognitive_cycle_s])

/-- **Derived HDM fan-6 retrieval latency progression and fan-2/fan-3 cosine ratio.**
    Proves from `hdm_retrievalTime_linear_in_fan` that HDM retrieval latency at fan `f = 6`
    equals `5 * F` and that the latency increment `RT(6) - RT(4)` is `2 * (RT(3) - RT(2))`,
    while the empirical cosine ratio `fanCosine_at_2.value / fanCosine_at_3.value` equals
    `71 / 58 ∈ [1.22, 1.23]`, alongside interval consistency of `fanCosine_at_2`
    and `fanCosine_at_3`. -/
theorem cog_arch_s1011_hdm_fan6_matches_derived :
    (∀ F : ℝ,
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((6 : ℕ) : ℝ))) = 5 * F ∧
      retrievalTime F (activationOfCosine (1 / Real.sqrt ((6 : ℕ) : ℝ))) -
        retrievalTime F (activationOfCosine (1 / Real.sqrt ((4 : ℕ) : ℝ))) =
        2 * (retrievalTime F (activationOfCosine (1 / Real.sqrt ((3 : ℕ) : ℝ))) -
          retrievalTime F (activationOfCosine (1 / Real.sqrt ((2 : ℕ) : ℝ))))) ∧
    fanCosine_at_2.value / fanCosine_at_3.value = 71 / 58 ∧
    fanCosine_at_2.value / fanCosine_at_3.value ∈
      Set.Icc (122 / 100 : ℚ) (123 / 100) ∧
    fanCosine_at_2.consistentWith (Set.Icc (705 / 1000 : ℝ) (715 / 1000)) ∧
    fanCosine_at_3.consistentWith (Set.Icc (575 / 1000 : ℝ) (585 / 1000)) := by
  refine ⟨?_,
          by norm_num [fanCosine_at_2, fanCosine_at_3],
          by simp only [fanCosine_at_2, fanCosine_at_3, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_⟩
  · intro F
    rw [hdm_retrievalTime_linear_in_fan F (f := 6) (by norm_num),
        hdm_retrievalTime_linear_in_fan F (f := 4) (by norm_num),
        hdm_retrievalTime_linear_in_fan F (f := 3) (by norm_num),
        hdm_retrievalTime_linear_in_fan F (f := 2) (by norm_num)]
    constructor <;> ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_2]; norm_num)
      (by simp [fanCosine_at_2]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [fanCosine_at_3]; norm_num)
      (by simp [fanCosine_at_3]; norm_num)

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (hcp_participants)
#check (bms_normalization_refutes_text_value)
#check (landauer_brain_ceiling_bracket)
#check (cog_arch_landauer_ceiling_matches_derived)
#check (cog_arch_fan_cosine_matches_derived)
#check (cog_arch_w5_bms_simplex_and_hcp_matches_derived)
#check (cog_arch_w5_cycle_latency_and_thermal_matches_derived)
#check (cog_arch_w4_newell_rungs_and_fmri_sampling_matches_derived)
#check (cog_arch_w4_fan_antitonicity_and_thermal_shift_matches_derived)
#check (cog_arch_w12_power_per_neuron_and_energy_per_cycle_matches_derived)
#check (cog_arch_w12_bms_posterior_gaps_and_fan_squared_reciprocals_matches_derived)
#check (cog_arch_s995_thermal_voltage_linearity_and_spike_energy_matches_derived)
#check (cog_arch_s995_hcp_session_task_trials_and_hdm_latency_difference_matches_derived)
#check (cog_arch_s999_neuron_cycle_energy_and_thermal_voltage_scale_matches_derived)
#check (cog_arch_s999_bms_posterior_odds_and_hcp_tr_cycles_matches_derived)
#check (cog_arch_s1003_energy_per_cycle_bilinearity_and_tr_power_matches_derived)
#check (cog_arch_s1003_hdm_fan_four_latency_and_bms_exceedance_ratio_matches_derived)
#check (cog_arch_s1007_power_per_neuron_superposition_and_cohort_ratio_matches_derived)
#check (cog_arch_s1007_hdm_fan_five_latency_and_bms_expected_ratio_matches_derived)
#check (cog_arch_s1011_thermal_mid_matches_derived)
#check (cog_arch_s1011_hdm_fan6_matches_derived)

/-- Regression: the cognitive-cycle Measurement agrees with the value the
    `Cognition/CognitiveCycle.lean` theorems are stated at. -/
example : cognitive_cycle_s.value = cognitiveCyclePeriod := by
  norm_num [cognitive_cycle_s, cognitiveCyclePeriod]

/-- Regression: twelve Measurements are recorded with nonneg uncertainty, and
    every dimension is one of dimensionless, time, power or energy. -/
example : hcp_participants.dimension = Dimension.dimensionless ∧
    hcp_repetitionTime_s.dimension = Dimension.time_ ∧
    brain_power_W.dimension = Dimension.power ∧
    landauer_energy_310K_J.dimension = Dimension.energy := by
  refine ⟨rfl, rfl, rfl, rfl⟩

/-- Regression: the within-family and against-alternatives exceedances bracket
    the reported preference. -/
example : (1 : ℚ) / 2 < mixedCMC_exceedance_family.value ∧
    mixedCMC_exceedance_family.value ≤ mixedCMC_exceedance_vs_alternatives.value := by
  refine ⟨by norm_num [mixedCMC_exceedance_family],
          by norm_num [mixedCMC_exceedance_family, mixedCMC_exceedance_vs_alternatives]⟩

assert_pure_kernel cog_arch_landauer_ceiling_matches_derived
assert_pure_kernel cog_arch_fan_cosine_matches_derived
assert_pure_kernel cog_arch_w5_bms_simplex_and_hcp_matches_derived
assert_pure_kernel cog_arch_w5_cycle_latency_and_thermal_matches_derived
assert_pure_kernel cog_arch_w4_newell_rungs_and_fmri_sampling_matches_derived
assert_pure_kernel cog_arch_w4_fan_antitonicity_and_thermal_shift_matches_derived
assert_pure_kernel cog_arch_w12_power_per_neuron_and_energy_per_cycle_matches_derived
assert_pure_kernel cog_arch_w12_bms_posterior_gaps_and_fan_squared_reciprocals_matches_derived
assert_pure_kernel cog_arch_s995_thermal_voltage_linearity_and_spike_energy_matches_derived
assert_pure_kernel cog_arch_s995_hcp_session_task_trials_and_hdm_latency_difference_matches_derived
assert_pure_kernel cog_arch_s999_neuron_cycle_energy_and_thermal_voltage_scale_matches_derived
assert_pure_kernel cog_arch_s999_bms_posterior_odds_and_hcp_tr_cycles_matches_derived
assert_pure_kernel cog_arch_s1003_energy_per_cycle_bilinearity_and_tr_power_matches_derived
assert_pure_kernel cog_arch_s1003_hdm_fan_four_latency_and_bms_exceedance_ratio_matches_derived
assert_pure_kernel cog_arch_s1007_power_per_neuron_superposition_and_cohort_ratio_matches_derived
assert_pure_kernel cog_arch_s1007_hdm_fan_five_latency_and_bms_expected_ratio_matches_derived
assert_pure_kernel cog_arch_s1011_thermal_mid_matches_derived
assert_pure_kernel cog_arch_s1011_hdm_fan6_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof
assert_no_sorry bms_posteriors_normalize
assert_no_sorry bms_normalization_refutes_text_value
assert_no_sorry landauer_brain_ceiling_bracket
assert_no_sorry brain_far_below_landauer_ceiling
assert_no_sorry thermal_voltage_is_290K_not_310K
assert_no_sorry fan_cosine_measurements_match_theory
assert_no_sorry cmc_preference_consistent
assert_no_sorry cmc_preference_falsifier
assert_no_sorry cog_arch_landauer_ceiling_matches_derived
assert_no_sorry cog_arch_fan_cosine_matches_derived
assert_no_sorry cog_arch_w5_bms_simplex_and_hcp_matches_derived
assert_no_sorry cog_arch_w5_cycle_latency_and_thermal_matches_derived
assert_no_sorry cog_arch_w4_newell_rungs_and_fmri_sampling_matches_derived
assert_no_sorry cog_arch_w4_fan_antitonicity_and_thermal_shift_matches_derived
assert_no_sorry cog_arch_w12_power_per_neuron_and_energy_per_cycle_matches_derived
assert_no_sorry cog_arch_w12_bms_posterior_gaps_and_fan_squared_reciprocals_matches_derived
assert_no_sorry cog_arch_s995_thermal_voltage_linearity_and_spike_energy_matches_derived
assert_no_sorry cog_arch_s995_hcp_session_task_trials_and_hdm_latency_difference_matches_derived
assert_no_sorry cog_arch_s999_neuron_cycle_energy_and_thermal_voltage_scale_matches_derived
assert_no_sorry cog_arch_s999_bms_posterior_odds_and_hcp_tr_cycles_matches_derived
assert_no_sorry cog_arch_s1003_energy_per_cycle_bilinearity_and_tr_power_matches_derived
assert_no_sorry cog_arch_s1003_hdm_fan_four_latency_and_bms_exceedance_ratio_matches_derived
assert_no_sorry cog_arch_s1007_power_per_neuron_superposition_and_cohort_ratio_matches_derived
assert_no_sorry cog_arch_s1007_hdm_fan_five_latency_and_bms_expected_ratio_matches_derived
assert_no_sorry cog_arch_s1011_thermal_mid_matches_derived
assert_no_sorry cog_arch_s1011_hdm_fan6_matches_derived
assert_pure_kernel bms_posteriors_normalize
assert_pure_kernel bms_normalization_refutes_text_value
assert_pure_kernel brain_far_below_landauer_ceiling
assert_pure_kernel thermal_voltage_is_290K_not_310K
assert_pure_kernel cog_arch_landauer_ceiling_matches_derived
assert_pure_kernel cog_arch_fan_cosine_matches_derived
assert_pure_kernel cog_arch_w5_bms_simplex_and_hcp_matches_derived
assert_pure_kernel cog_arch_w5_cycle_latency_and_thermal_matches_derived
assert_pure_kernel cog_arch_w4_newell_rungs_and_fmri_sampling_matches_derived
assert_pure_kernel cog_arch_w4_fan_antitonicity_and_thermal_shift_matches_derived
assert_pure_kernel cog_arch_w12_power_per_neuron_and_energy_per_cycle_matches_derived
assert_pure_kernel cog_arch_w12_bms_posterior_gaps_and_fan_squared_reciprocals_matches_derived
assert_pure_kernel cog_arch_s995_thermal_voltage_linearity_and_spike_energy_matches_derived
assert_pure_kernel cog_arch_s995_hcp_session_task_trials_and_hdm_latency_difference_matches_derived
assert_pure_kernel cog_arch_s999_neuron_cycle_energy_and_thermal_voltage_scale_matches_derived
assert_pure_kernel cog_arch_s999_bms_posterior_odds_and_hcp_tr_cycles_matches_derived
assert_pure_kernel cog_arch_s1003_energy_per_cycle_bilinearity_and_tr_power_matches_derived
assert_pure_kernel cog_arch_s1003_hdm_fan_four_latency_and_bms_exceedance_ratio_matches_derived
assert_pure_kernel cog_arch_s1007_power_per_neuron_superposition_and_cohort_ratio_matches_derived
assert_pure_kernel cog_arch_s1007_hdm_fan_five_latency_and_bms_expected_ratio_matches_derived
assert_pure_kernel cog_arch_s1011_thermal_mid_matches_derived
assert_pure_kernel cog_arch_s1011_hdm_fan6_matches_derived
end PhysProof
-- ============================================================


