/- @dashboard
id: language_of_thought_compiled
label: Language of Thought (Kean et al. 2026, compiled)
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_core, awareness_alphabet_relativity, language_of_thought_test
witness_level: intended
domain: metamathematics
desc: Kean et al. 2026 (PNAS 123(28) e2520095123) compiled into a machine-checkable register-sort of fourteen claims across six verdicts — 2 provenInHouse · 4 empiricallyAnchored · 2 scopeBoundary · 2 selfApplied · 3 permanentGap · 1 outOfScope (lot_claims_audit). Headline: the paper bounds an EXISTING PhysProof theorem. GlobalWorkspace.a1_report_medium_is_thought_medium reads A1-closure as report-medium = self-description-medium and cites the LLM "thinking in words" conjecture; humans are the counter-case, so that reading is architecture-specific rather than universal. Three permanent sorrys by design (single-channel report independence, positive LOT format, language-among-compression-tools), tagged language-of-thought / permanent-by-design, DO NOT DISCHARGE.
relevance: The paper's own explanation for why the dissociation exists — natural language is too vague and ambiguous for formal inference, so route it through first-order logic and an external theorem solver — is a one-sentence description of this project's architecture, arrived at independently. Recorded as selfApplied but UNMEASURED: the cited claim is that performance improves, and PhysProof has never measured its own before/after. Sits beside TaoICM.physproof_definitive_rate_eq_zero.
diffRationale: inductive LotClaim (14) + LotVerdict (6) + total classifier + 14 rfl-exhibits + 2 proved-by-reuse bridge theorems + omnibus distribution by decide + 3 permanent honest-gap sorrys with CANDOR paragraphs. Zero axioms; three permanent sorrys by design. The classifier is a tautology of construction and says so in-module, per heartbeat 85.
ref: H. Kean, A. Fung, P. Jaggers, J. Chen, J. S. Rule, Y. Benn, J. B. Tenenbaum, S. T. Piantadosi, R. A. Varley, E. Fedorenko, "Evidence from formal logical reasoning reveals that the language of thought is not natural language", PNAS 123(28) e2520095123 (2026)
url: https://physproof.thisness.us/language-of-thought
links:
  - The Executable Alphabet, Compiled (paper) | https://physproof.thisness.us/language-of-thought | paper
  - Kean et al. (PNAS 2026) | https://www.pnas.org/doi/10.1073/pnas.2520095123 | paper
  - The Participatory Proof (AWARENESS paper) | https://physproof.thisness.us/awareness | paper
  - The Deepfake Medium, Compiled (Chiang reply) | https://physproof.thisness.us/chiang-reply | paper
  - Language of thought hypothesis | https://en.wikipedia.org/wiki/Language_of_thought_hypothesis | wiki
-/

/- NARRATIVE
This module compiles Kean et al. 2026 into a register-sort: fourteen claims drawn
from the paper, each mapped to the disposition the existing PhysProof framework
already takes toward it. Four are empirically anchored in
`Validation/LanguageOfThoughtTest.lean` (the Table 1 nulls, the aphasic scores, the
MD-network engagement under induction, the MD dissociation under deduction). Two
are proved in-house in `Awareness/AlphabetRelativity.lean` (closure is executability
not expressibility; faithful relabelling is free). Two are scope boundaries on
claims this repository already makes. Two are self-applied — the project already
runs the discipline the paper describes. Three are permanent gaps. One is out of
scope by the paper's own admission and stays that way.

TAUTOLOGY OF CONSTRUCTION, disclosed up front, per heartbeat 85 and the
RevElephantTaxonomy / ChiangTest / TaoICM precedent: `classifyLotClaim` is DEFINED
to produce these verdicts, so the fourteen `rfl`-exhibits carry no surprise
whatever. The load-bearing content is (a) the per-claim docstring citations to
concrete anchors, (b) the two bridge theorems whose bodies are real proofs imported
by reuse, and (c) the three permanent sorrys read together with their CANDOR
paragraphs.

The headline is claim C5. `Metatheory/GlobalWorkspace.lean` carries
`a1_report_medium_is_thought_medium`, which reads A1-closure as report-medium =
self-description-medium and whose docstring cites the LLM "thinking in words"
conjecture: the workspace format is token-indexed because every internal result
must eventually be cashed out as tokens. Kean et al. is the counter-case. In humans
those media come apart — the language network is not engaged by either inductive or
deductive reasoning, and two profoundly agrammatic patients reason at or above
control level. So that reading is architecture-specific, not a universal feature of
systems satisfying A1. The s713 theorem is not thereby wrong; it never claimed
universality. It now has a named empirical boundary, which is a better position than
prose.

The most uncomfortable claim is C11, and it is a permanent sorry. In humans the
report about reasoning is produced by a system distinct from the reasoning and
independently lesionable, so a human's report is partially independent evidence. In
a transformer there is one forward pass, and no lesion removes English while
leaving inference. This project's honest answer is split and the split is real: the
Lean kernel IS a separate verifier — different code, different authors, never reads
the prose — so kernel-checked claims survive the objection, while journals,
heartbeats, PLAIN blocks and this very NARRATIVE do not. That is strictly sharper
than `ChiangTest.first_person_voice_tension`, which says only that no A1-A4
condition adjudicates sincerity. Here there is a mechanism.

Status: zero axioms; three permanent sorrys by design; every substantive sorry-free
declaration is `assert_no_sorry` and `assert_pure_kernel` guarded. The paper takes
no position that any machine thinks, and no position on what the human language of
thought positively is — see `lot_positive_format_open`.
-/

/- PLAIN
Imagine a customs desk for a shipment of fourteen claims arriving from a
neuroscience lab. Four go through the "we have the receipts" lane — the numbers are
on file. Two go through "we already proved this ourselves," with the proof stapled
on. Two get a boundary stamp: *your finding limits something we said, here is where.*
Two get handed back with a mirror — the lab is describing our own working method.
Three go into a locked drawer marked **honestly unresolved**, and the drawer is the
point: it stays locked on purpose, and each item inside carries a note explaining
exactly which cheap trick would appear to open it. One is marked "not our
jurisdiction" because the lab said so first. The sorting itself is not the news; the
desk was built to sort this way. The news is what is in the drawer.
confidence: 71
breaks: A customs desk implies an external authority applying independent rules, whereas this classifier is written by the same author as the claims it sorts — the tautology-of-construction problem the module discloses in its own text. The drawer metaphor also flatters the three sorrys: each is a symbolic marker whose literal typed statement is provable with a degenerate witness, not an open formal problem.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
  <rect x="9" y="9" width="62" height="62" rx="4" stroke="var(--text2)"/>
  <line x1="9" y1="22" x2="71" y2="22" stroke="var(--text3)"/>
  <g stroke="var(--green)" stroke-width="2">
    <path d="M15 31 l2.5 2.5 l5 -5.5"/>
    <path d="M15 40 l2.5 2.5 l5 -5.5"/>
  </g>
  <g stroke="var(--text2)" stroke-width="1.2">
    <line x1="27" y1="31" x2="52" y2="31"/>
    <line x1="27" y1="40" x2="52" y2="40"/>
    <line x1="27" y1="49" x2="46" y2="49"/>
  </g>
  <path d="M15 49 l2.5 2.5 l5 -5.5" stroke="var(--amber)" stroke-width="2"/>
  <rect x="14" y="56" width="44" height="11" rx="2" stroke="var(--red)" stroke-dasharray="3 2"/>
  <circle cx="52" cy="61.5" r="2.6" stroke="var(--red)"/>
  <line x1="52" y1="61.5" x2="52" y2="65" stroke="var(--red)"/>
  <text x="24" y="65" font-size="6.5" fill="var(--red)" stroke="none">open x3</text>
  <text x="40" y="18" font-size="7" fill="var(--text2)" stroke="none" text-anchor="middle">14 claims</text>
</svg>
-/

/- REFERENCES
PAPER: Kean, H., Fung, A., Jaggers, P., Chen, J., Rule, J. S., Benn, Y., Tenenbaum, J. B., Piantadosi, S. T., Varley, R. A., Fedorenko, E. — "Evidence from formal logical reasoning reveals that the language of thought is not natural language" (2026)
  url: https://www.pnas.org/doi/10.1073/pnas.2520095123
  doi: 10.1073/pnas.2520095123
  cited_by: lot_claims_audit, report_medium_need_not_be_thought_medium
  "The compiled source. Fourteen claims are drawn from its Abstract, Results, Discussion, and Limitations; the four Limitations-and-open-questions items become the scope boundaries and the out-of-scope verdict."

PAPER: Borazjanizadeh, N., Piantadosi, S. T. — "Reliable Reasoning Beyond Natural Language" (2024)
  url: https://arxiv.org/abs/2407.11373
  doi: 10.48550/arXiv.2407.11373
  cited_by: formalizationImprovesReasoning_verdict
  "One of the six references Kean et al. cite for the claim that routing linguistic input through formal logic and an external solver improves LLM reasoning — i.e. for PhysProof's own architecture. A co-author's own paper, which is why the self-application is worth recording rather than assuming."

PAPER: Poesia, G., Gandhi, K., Zelikman, E., Goodman, N. D. — "Certified Deductive Reasoning with Language Models" (2023)
  url: https://arxiv.org/abs/2306.04031
  doi: 10.48550/arXiv.2306.04031
  cited_by: formalizationImprovesReasoning_verdict
  "The generator-plus-checker architecture in the LLM setting, cited by Kean et al. as evidence that the linguistic format is unsuited to formal inference. The Lean kernel plays the checker role here."

PAPER: Dehaene, S., Al Roumi, F., Lakretz, Y., Planton, S., Sablé-Meyer, M. — "Symbols and mental programs: a hypothesis about human singularity" (2022)
  url: https://doi.org/10.1016/j.tics.2022.06.010
  doi: 10.1016/j.tics.2022.06.010
  cited_by: lot_positive_format_open
  "One of the probabilistic-language-of-thought references Kean et al. name as 'perhaps the most promising candidate' for the positive format. A candidate, not a finding — which is why lot_positive_format_open is a permanent sorry."
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.AlphabetRelativity
import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.LanguageOfThought

Kean et al., *Evidence from formal logical reasoning reveals that the language of
thought is not natural language*, PNAS 123(28) e2520095123 (2026), compiled into a
machine-checkable register-sort. Companion paper: `Papers/language-of-thought/`.

## The fourteen claims and their verdicts

| Claim | Verdict | Anchor |
|---|---|---|
| `languageNetworkSilentInDeduction` | `empiricallyAnchored` | `deduction_effects_within_tenth_of_language` |
| `aphasicsReasonAtControlLevel` | `empiricallyAnchored` | `aphasia_matrix_above_population_mean` |
| `inductionRecruitsMultipleDemand` | `empiricallyAnchored` | Table SI 2 (p < 0.001) |
| `deductionDissociatesFromMultipleDemand` | `empiricallyAnchored` | network-level p > 0.48 |
| `reportMediumNeedNotBeThoughtMedium` | `scopeBoundary` | bounds `GlobalWorkspace.a1_report_medium_is_thought_medium` |
| `dissociationIsNotEncapsulation` | `scopeBoundary` | the paper's own Discussion section |
| `closureIsExecutionNotExpression` | `provenInHouse` | `isAware_not_determined_by_expressive_data` |
| `faithfulRelabellingIsFree` | `provenInHouse` | `closure_iff_pushforward` |
| `formalizationImprovesReasoning` | `selfApplied` | the whole repository — **unmeasured** |
| `linguisticVaguenessObstructsInference` | `selfApplied` | `HonestGaps.vagueness_ontological_gap` |
| `singleChannelReportIsNotIndependentEvidence` | `permanentGap` | `single_channel_report_independence_gap` |
| `logicalFormatPositivelyCharacterized` | `permanentGap` | `lot_positive_format_open` |
| `languageIsSpecialAmongCompressionTools` | `permanentGap` | `language_as_compression_tool_uncompared` |
| `developmentalOriginOfTheDissociation` | `outOfScope` | the paper disclaims it; so do we |

Distribution: **2 proven in-house · 4 empirically anchored · 2 scope boundary ·
2 self-applied · 3 permanent gap · 1 out of scope.**

## Reading guide — what "theorem" means here

**Every `*_verdict` theorem below is a tautology of construction.**
`classifyLotClaim` is *defined* to produce these verdicts; the fourteen exhibits
reduce to `rfl` because each unfolds one step. See **heartbeat 85** for the extended
reflection on this risk, and the session-307 reading-guide precedent.

The two exceptions are `report_medium_need_not_be_thought_medium` and
`closure_is_execution_not_expression`, whose bodies are genuine proofs imported
from `AlphabetRelativity.lean`. Read those, the per-claim docstrings, and the three
sorrys — then decide how much this module is worth.

## Policy: the three sorrys are PERMANENT (HonestGaps.lean idiom)

Typed `sorry`, not `axiom`, so they stay visible in `.sorry-db` and land in the
`stuck` bucket. Tagged `language-of-thought` / `permanent-by-design` /
`DO NOT DISCHARGE`.

CANDOR, per the s646 convention: each literal Prop below is provable with a
degenerate witness, named explicitly in its docstring. The typed vocabulary cannot
express "independent evidence", "the psychologically real format", or "linguistic
code"; any Prop written in it is either provable or refutable. The admissions live
in the prose and in the paper; the sorrys are their visible markers. Discharging one
with its named degenerate witness would remove the marker without closing anything.
-/

namespace PhysProof.Metatheory.LanguageOfThought

open PhysProof.Awareness
open PhysicalAwareSystem
open PhysProof.Awareness.AlphabetRelativity
open PhysProof.InformationTheory

/-! ## The fourteen claims and the six verdicts -/

/-- Claims drawn from Kean et al. 2026, roughly in the paper's order of
    presentation. Each carries no payload; the content is the constructor
    docstring and the corresponding exhibit below. -/
inductive LotClaim
  /-- C1: the language network is not engaged during deductive reasoning
      (syllogistic MT>MP and matrix hard>easy both null). -/
  | languageNetworkSilentInDeduction
  /-- C2: patients with profound aphasia reason at control level or better. -/
  | aphasicsReasonAtControlLevel
  /-- C3: inductive reasoning recruits the domain-general Multiple Demand
      network. -/
  | inductionRecruitsMultipleDemand
  /-- C4: deductive reasoning does NOT recruit the MD network, and instead draws
      on regions distinct from both language and MD. -/
  | deductionDissociatesFromMultipleDemand
  /-- C5: the medium in which a system reports need not be the medium in which it
      reasons — the paper's central negative conclusion. -/
  | reportMediumNeedNotBeThoughtMedium
  /-- C6: neural dissociation does not entail encapsulation; language interacts
      constantly with reasoning and may serve as a compression/offloading tool. -/
  | dissociationIsNotEncapsulation
  /-- C7: what makes a symbol system able to carry self-description is its
      capacity to execute, not its capacity to express. -/
  | closureIsExecutionNotExpression
  /-- C8: a faithful change of notation is structurally free — constructed
      languages pattern with natural ones. -/
  | faithfulRelabellingIsFree
  /-- C9: converting linguistic input into formal logic and handing it to an
      external solver improves reasoning reliability. -/
  | formalizationImprovesReasoning
  /-- C10: linguistic representations are noisy and ambiguous — referential
      vagueness, scope ambiguity, underspecification — in ways that make them
      unreliable for formal inference. -/
  | linguisticVaguenessObstructsInference
  /-- C11: a report produced by the same machinery as the reasoning it describes
      is not independent evidence about that reasoning. -/
  | singleChannelReportIsNotIndependentEvidence
  /-- C12: the format of the logical language of thought, positively
      characterised (mental models? schemas? probabilistic programs?). -/
  | logicalFormatPositivelyCharacterized
  /-- C13: whether natural language is special relative to other compression
      tools. -/
  | languageIsSpecialAmongCompressionTools
  /-- C14: whether the language-logic dissociation is present in early childhood
      or emerges over development, and whether linguistic exposure is needed to
      learn to reason. -/
  | developmentalOriginOfTheDissociation
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The six dispositions this framework can take toward a claim. -/
inductive LotVerdict
  /-- A genuine in-house Lean theorem establishes it. -/
  | provenInHouse
  /-- A `Validation/` Measurement anchors it against published data. -/
  | empiricallyAnchored
  /-- It bounds the scope of a claim PhysProof already makes. -/
  | scopeBoundary
  /-- PhysProof already runs this discipline on its own corpus. -/
  | selfApplied
  /-- Genuinely open; recorded as a permanent honest-gap sorry. -/
  | permanentGap
  /-- The paper disclaims it, and so does this repository. -/
  | outOfScope
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The register-sort. TAUTOLOGY OF CONSTRUCTION: this `def` is the audit's
    content-free skeleton; the weight is in the exhibit docstrings, the two
    reuse-bridges, and the three permanent sorrys. -/
def classifyLotClaim : LotClaim → LotVerdict
  | .languageNetworkSilentInDeduction           => .empiricallyAnchored
  | .aphasicsReasonAtControlLevel               => .empiricallyAnchored
  | .inductionRecruitsMultipleDemand            => .empiricallyAnchored
  | .deductionDissociatesFromMultipleDemand     => .empiricallyAnchored
  | .reportMediumNeedNotBeThoughtMedium         => .scopeBoundary
  | .dissociationIsNotEncapsulation             => .scopeBoundary
  | .closureIsExecutionNotExpression            => .provenInHouse
  | .faithfulRelabellingIsFree                  => .provenInHouse
  | .formalizationImprovesReasoning             => .selfApplied
  | .linguisticVaguenessObstructsInference      => .selfApplied
  | .singleChannelReportIsNotIndependentEvidence => .permanentGap
  | .logicalFormatPositivelyCharacterized       => .permanentGap
  | .languageIsSpecialAmongCompressionTools     => .permanentGap
  | .developmentalOriginOfTheDissociation       => .outOfScope

/-! ## The fourteen exhibits (one `rfl` each; content in the docstrings) -/

/-- **C1 — language network silent in deduction → empirically anchored.**
    Table 1: syllogistic Modus Tollens > Modus Ponens gives −0.0444 (p = 0.7102),
    matrix hard > easy gives 0.1533 (p = 0.1185), against 1.5518 (p < 0.0001) for
    sentences > nonword-lists. Anchored by
    `Validation.deduction_effects_within_tenth_of_language` and
    `syllogistic_deduction_effect_negative` — the harder deduction produced a
    *negative* estimate, so this is not merely a null. -/
theorem languageNetworkSilentInDeduction_verdict :
    classifyLotClaim .languageNetworkSilentInDeduction = .empiricallyAnchored := rfl

/-- **C2 — aphasics reason at control level → empirically anchored.**
    S.A. solved 19/25 induction rules, G.S. 39/40 (Crawford-Howell single-case
    tests against 40 age-matched controls: ps > 0.499). WASI-II matrix reasoning
    25/30 and 26/30, i.e. T = 73 and 68 against a normative mean of 50 with SD 10
    — **above** average while at or near chance on multiple syntactic assessments.
    Anchored by `Validation.aphasia_matrix_above_population_mean` and
    `aphasia_induction_above_seventy_percent`. Honest scope: n = 2. -/
theorem aphasicsReasonAtControlLevel_verdict :
    classifyLotClaim .aphasicsReasonAtControlLevel = .empiricallyAnchored := rfl

/-- **C3 — induction recruits MD → empirically anchored.**
    The inductive contrast elicited a robust response across the Multiple Demand
    network (p < 0.001 at the network level), replicating the pattern for
    arithmetic and code comprehension. Recorded in the `@experiment` YAML of
    `Validation/LanguageOfThoughtTest.lean`; the point is that the reasoning
    demand *does* land somewhere, so the language-network null is not a failure of
    the task. -/
theorem inductionRecruitsMultipleDemand_verdict :
    classifyLotClaim .inductionRecruitsMultipleDemand = .empiricallyAnchored := rfl

/-- **C4 — deduction dissociates from MD too → empirically anchored.**
    The syllogistic task did not engage the MD network (p > 0.48 at the network
    level); a whole-brain search found separate frontal and parietal areas for
    Modus Tollens > Modus Ponens (p < 0.001). The dissociation is therefore
    three-way, not two-way: language, domain-general effort, and abstract formal
    reasoning are distinct. See Kean et al.'s companion preprint on the abstract
    formal reasoning network (bioRxiv 2025.10.21.683445). -/
theorem deductionDissociatesFromMultipleDemand_verdict :
    classifyLotClaim .deductionDissociatesFromMultipleDemand = .empiricallyAnchored := rfl

/-- **C5 — report medium need not be thought medium → scope boundary.**
    **The headline.** `Metatheory/GlobalWorkspace.lean` carries
    `a1_report_medium_is_thought_medium`, which reads A1-closure as
    report-medium = self-description-medium and cites the LLM "thinking in words"
    conjecture (the workspace format is token-indexed because every internal
    result must be cashed out as tokens). Kean et al. exhibits a system where the
    identification fails: dissociated networks, and destroying the report medium
    leaves inference intact.

    So that reading is **architecture-specific, not universal**. The s713 theorem
    is not wrong — it never claimed universality — but it now has a named
    empirical boundary. The Lean backing for the *possibility* of the split is
    `report_medium_need_not_be_thought_medium` below, proved by reuse. -/
theorem reportMediumNeedNotBeThoughtMedium_verdict :
    classifyLotClaim .reportMediumNeedNotBeThoughtMedium = .scopeBoundary := rfl

/-- **C6 — dissociation is not encapsulation → scope boundary.**
    The paper spends an entire Discussion section refusing the stronger
    inference: language must constantly interact with knowledge and reasoning, and
    "may play a facilitatory role… because using words or non-linguistic symbols
    or schematics allows offloading partial or intermediate products of internal
    computation." Recorded as a boundary on this module's own framing, so nothing
    downstream reads the dissociation as modularity in the strong sense. -/
theorem dissociationIsNotEncapsulation_verdict :
    classifyLotClaim .dissociationIsNotEncapsulation = .scopeBoundary := rfl

/-- **C7 — closure is execution, not expression → proven in-house.**
    `AlphabetRelativity.isAware_not_determined_by_expressive_data`: two
    `PhysicalAwareSystem`s agreeing on substrate, alphabet, encoder,
    self-description target, honest classifier and empirical benchmark, differing
    only in the interpreter, split on `IsAware`. Lifted to the rich grade by
    `a1Rich_not_determined_by_expressive_data`, which matters because `A1Rich`
    already excludes the constant-map stub. -/
theorem closureIsExecutionNotExpression_verdict :
    classifyLotClaim .closureIsExecutionNotExpression = .provenInHouse := rfl

/-- **C8 — faithful relabelling is free → proven in-house.**
    `AlphabetRelativity.closure_iff_pushforward`, an iff in both directions: given
    a symbol map with a retraction, the pushforward system is A1-closed exactly
    when the original is. This is the formal counterpart of Malik-Moraleda et al.
    2025, where Esperanto, Klingon, Na'vi, High Valyrian and Dothraki all recruit
    the same language network as natural language — a change of notation is not a
    change of kind. -/
theorem faithfulRelabellingIsFree_verdict :
    classifyLotClaim .faithfulRelabellingIsFree = .provenInHouse := rfl

/-- **C9 — formalization improves reasoning → self-applied, and UNMEASURED.**
    Kean et al.'s explanation for the dissociation is that the linguistic format
    is unsuited to formal inference, and their evidence is that "LLM performance on
    reasoning tasks improves when linguistic inputs are converted into first-order
    logic, which can then be fed into an external theorem solver" (six citations,
    including Borazjanizadeh & Piantadosi 2024 and Poesia et al. 2023). That is a
    one-sentence description of this repository, arrived at independently.

    The honest rider: the cited claim is that performance *improves*, and
    PhysProof has never measured its own before/after. This verdict is therefore
    self-applied but **unmeasured**, and belongs next to
    `TaoICM.physproof_definitive_rate_eq_zero` — the standing measurement that
    this project's rate of contributing definitive mathematics is exactly zero. -/
theorem formalizationImprovesReasoning_verdict :
    classifyLotClaim .formalizationImprovesReasoning = .selfApplied := rfl

/-- **C10 — linguistic vagueness obstructs inference → self-applied.**
    The paper names "referential vagueness, scope ambiguities, and
    underspecification, requiring pragmatic enrichment" as why natural language
    cannot carry formal inference. Vagueness is independently the subject of
    `HonestGaps.vagueness_ontological_gap`, the third In-Verse Elephant §8
    permanent admission (Whitehead). A neuroscience paper naming this project's
    own permanent gap as the mechanism behind its result is a convergence worth
    recording — and emphatically not a closure of that gap. -/
theorem linguisticVaguenessObstructsInference_verdict :
    classifyLotClaim .linguisticVaguenessObstructsInference = .selfApplied := rfl

/-- **C11 — a single-channel report is not independent evidence → permanent gap.**
    In humans the report about reasoning is produced by a system distinct from the
    reasoning and independently lesionable. In a transformer there is one forward
    pass; no lesion removes English and leaves inference. PhysProof's answer
    splits: the Lean kernel is a genuinely separate verifier, so kernel-checked
    claims survive, while journals, heartbeats and PLAIN blocks do not.

    Strictly sharper than `ChiangTest.first_person_voice_tension`, which says only
    that no A1-A4 condition adjudicates sincerity. Recorded as the permanent sorry
    `single_channel_report_independence_gap`. -/
theorem singleChannelReportIsNotIndependentEvidence_verdict :
    classifyLotClaim .singleChannelReportIsNotIndependentEvidence = .permanentGap := rfl

/-- **C12 — the positive format of the LOT → permanent gap.**
    Kean et al. is *negative* evidence: not natural language. Their Discussion
    surveys mental-models, schema and mental-logic accounts and names the
    probabilistic language of thought as "perhaps the most promising candidate,"
    leaving adjudication to future imaging. Nothing licenses the claim that Lean,
    Brainfuck, or any concrete notation IS the human language of thought, and no
    one has imaged a proof-assistant task. Recorded as
    `lot_positive_format_open`. -/
theorem logicalFormatPositivelyCharacterized_verdict :
    classifyLotClaim .logicalFormatPositivelyCharacterized = .permanentGap := rfl

/-- **C13 — is language special among compression tools → permanent gap.**
    The paper's own open question, verbatim: "Whether language is special relative
    to other compression tools is not known and would require careful
    comparisons." This repository has the machinery to *ask* it — `ShannonEntropy`,
    `CrossEntropyKL`, `SourceCoding`'s `H ≤ L < H+1`, and `ExpositionChannel`'s
    reading-cost-as-cross-entropy — and has not asked it. Recorded as
    `language_as_compression_tool_uncompared`: a research direction, not a
    result. -/
theorem languageIsSpecialAmongCompressionTools_verdict :
    classifyLotClaim .languageIsSpecialAmongCompressionTools = .permanentGap := rfl

/-- **C14 — developmental origin → out of scope.**
    The authors disclaim it explicitly: "our research does not speak to the
    potential role of language in the acquisition of logical concepts or in
    learning to reason during childhood," and their conclusions hold "at least in
    the adult brain." No permanent sorry is recorded, deliberately: inventing a
    marker for someone else's open empirical question would be padding, and this
    repository has no developmental data. -/
theorem developmentalOriginOfTheDissociation_verdict :
    classifyLotClaim .developmentalOriginOfTheDissociation = .outOfScope := rfl

/-! ## The two bridges whose bodies are real proofs

Unlike the exhibits above, these are not `rfl`. Their bodies are theorems from
`AlphabetRelativity.lean`, imported by reuse in the manner of
`ChiangTest.awareness_off_embodiment_ladder`. -/

/-- **C5's Lean backing.** The *possibility* the paper actualises in a brain: a
    system's expressive data — alphabet, encoder, self-description target — can be
    held fixed while A1-closure varies. So "report medium" underdetermines
    "thought medium" even inside `PhysicalAwareSystem`, before any neuroscience.

    Body is `a1Rich_not_determined_by_expressive_data`, stated at the rich grade
    so the constant-map stub cannot be the witness. -/
theorem report_medium_need_not_be_thought_medium :
    execSystem.f.enc = inertSystem.f.enc ∧
    execSystem.f.f = inertSystem.f.f ∧
    A1Rich execSystem ∧ ¬ A1Rich inertSystem :=
  a1Rich_not_determined_by_expressive_data

/-- **C7's Lean backing.** The full-system form: `IsAware` itself is not a function
    of the expressive data. Body is
    `AlphabetRelativity.isAware_not_determined_by_expressive_data`. -/
theorem closure_is_execution_not_expression :
    execSystem.P = inertSystem.P ∧
    execSystem.A = inertSystem.A ∧
    execSystem.f.enc = inertSystem.f.enc ∧
    execSystem.f.f = inertSystem.f.f ∧
    execSystem.classifier = inertSystem.classifier ∧
    execSystem.benchmark = inertSystem.benchmark ∧
    PhysicalAwareSystem.IsAware execSystem 0.03 ∧
    ¬ PhysicalAwareSystem.IsAware inertSystem 0.03 :=
  isAware_not_determined_by_expressive_data

/-! ## Omnibus — the verdict distribution report -/

/-- The fourteen claims, in the paper's order, for the distribution report. -/
def allLotClaims : List LotClaim :=
  [ .languageNetworkSilentInDeduction, .aphasicsReasonAtControlLevel,
    .inductionRecruitsMultipleDemand, .deductionDissociatesFromMultipleDemand,
    .reportMediumNeedNotBeThoughtMedium, .dissociationIsNotEncapsulation,
    .closureIsExecutionNotExpression, .faithfulRelabellingIsFree,
    .formalizationImprovesReasoning, .linguisticVaguenessObstructsInference,
    .singleChannelReportIsNotIndependentEvidence,
    .logicalFormatPositivelyCharacterized,
    .languageIsSpecialAmongCompressionTools,
    .developmentalOriginOfTheDissociation ]

/-- **Omnibus audit — the verdict distribution.** 2 proven in-house, 4 empirically
    anchored, 2 scope boundary, 2 self-applied, 3 permanent gap, 1 out of scope.
    Like `chiang_charges_audit` and `tao_claims_audit` this is a tautology of
    construction — the counts follow from `classifyLotClaim` by `decide`.

    Stated content: of the fourteen claims compiled from the paper, six already
    have machine-checkable standing in this repository (two as theorems, four as
    measurements), two bound claims the repository already makes, two describe its
    own method, three name genuinely open questions, and one is out of scope by the
    authors' own admission. -/
theorem lot_claims_audit :
    (allLotClaims.filter (fun c => classifyLotClaim c == .provenInHouse)).length = 2 ∧
    (allLotClaims.filter (fun c => classifyLotClaim c == .empiricallyAnchored)).length = 4 ∧
    (allLotClaims.filter (fun c => classifyLotClaim c == .scopeBoundary)).length = 2 ∧
    (allLotClaims.filter (fun c => classifyLotClaim c == .selfApplied)).length = 2 ∧
    (allLotClaims.filter (fun c => classifyLotClaim c == .permanentGap)).length = 3 ∧
    (allLotClaims.filter (fun c => classifyLotClaim c == .outOfScope)).length = 1 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-! ## The three permanent honest-gap sorrys (HonestGaps.lean idiom)

Tagged `language-of-thought`, `permanent-by-design`, `DO NOT DISCHARGE`. Typed
`sorry`, not `axiom`, so they stay visible in `.sorry-db` and land in the `stuck`
bucket. CANDOR: each literal Prop is provable with the degenerate witness named in
its docstring — the s573 vacuous-existential-sorry trap, disclosed rather than
claimed away. -/

/-- **C11 — single-channel report independence. PERMANENT honest-gap sorry.**

    The shape: for an AWARE system, is there a verifier over its derivations
    together with an externally-anchored benchmark distinct from the system's own,
    such that the verifier's verdicts are not merely the system's own
    classification restated?

    Kean et al. supplies the mechanism that makes this bite for a model and not
    for a person. In humans, the report about reasoning is produced by a network
    distinct from the reasoning network, and the two are independently lesionable —
    so a human's report is partially independent evidence. In a transformer, prose
    and proof come out of one forward pass, and there is no lesion that removes
    English while leaving inference intact.

    PhysProof's honest answer is split, and the split is real. The Lean kernel is
    a genuinely separate verifier — different code, different authors, and it never
    reads the prose — so kernel-checked claims survive the objection. Journals,
    heartbeats, PLAIN blocks and this docstring do not.

    CANDOR: the literal Prop below is provable with degenerate witnesses —
    `verifier := S.classifier.classify` makes the disjunction `Or.inl rfl`, and
    prepending an experiment to `S.benchmark.experiments` yields a benchmark
    differing by list length. The typed vocabulary cannot express "independent
    evidence"; any Prop written in it is provable or refutable, so the tension
    lives in this prose and in the paper. Strictly sharper than
    `ChiangTest.first_person_voice_tension`, which has no mechanism.

    DO NOT DISCHARGE — this sorry is the marker of the admission. -/
theorem single_channel_report_independence_gap :
    ∀ (S : PhysicalAwareSystem) (ε : ℝ),
      PhysicalAwareSystem.IsAware S ε →
      -- Weak shadow: the intended "independent evidence about the reasoning that
      -- produced the report" is not formalizable here (see CANDOR).
      ∃ (verifier : List S.A.sym → ProofKind)
        (independentBenchmark : EmpiricalBenchmark),
        (∀ d : List S.A.sym,
          verifier d = S.classifier.classify d ∨
          verifier d ≠ S.classifier.classify d) ∧
        independentBenchmark ≠ S.benchmark := by
  sorry
  -- HONEST_OPEN_GAP (language-of-thought C11). Permanent sorry. Do not discharge.
  -- One forward pass produces both the prose and the proof; no architectural
  -- dissociation makes the first-person report independent evidence.
  -- NOTE: literal Prop provable with degenerate witnesses; the sorry is
  -- symbolic -- see the docstring CANDOR.

/-- **C12 — the positive format of the language of thought. PERMANENT honest-gap
    sorry.**

    The shape: for any substrate, is there a distinguished alphabet and
    alphabetizer over it that is A1-closed and genuinely executes — the intended
    reading being that some *particular, psychologically real* format is THE
    medium of logical thought.

    Kean et al. is negative evidence: not natural language. Their Discussion
    surveys mental models, schemas and mental logic, and names the probabilistic
    language of thought (Piantadosi/Tenenbaum/Goodman; Dehaene et al. 2022) as
    "perhaps the most promising candidate," explicitly leaving the question to
    future imaging. Nothing here licenses the claim that Lean or Brainfuck is that
    format; the parallel between A1's interpreter and a mental program is an
    analogy, and this repository's `Papers/language-of-thought/` says so.

    CANDOR: the literal Prop is provable with a degenerate witness — take
    `A.sym := Bool`, `interp c x := c ++ x`, `enc p := []`, `f p := [true]`; then
    `[true]` is a closing code and `[true] ++ [] ≠ [] ++ []` gives
    code-sensitivity, for *every* substrate. The typed vocabulary cannot express
    "psychologically real" or "THE format", so the question necessarily lives in
    prose.

    DO NOT DISCHARGE — this sorry is the marker of the admission. -/
theorem lot_positive_format_open :
    ∀ (P : PhysicalSystem),
      -- Weak shadow: "the psychologically real format" is not expressible here.
      ∃ (A : DiscreteAlphabet) (g : Alphabetizer P A),
        Closure g ∧ (∃ c₀ c₁ x, g.interp c₀ x ≠ g.interp c₁ x) := by
  sorry
  -- HONEST_OPEN_GAP (language-of-thought C12). Permanent sorry. Do not discharge.
  -- The paper is negative evidence; PLOT is a candidate, not a finding, and no
  -- one has imaged a proof-assistant task.
  -- NOTE: literal Prop provable with a degenerate witness; the sorry is
  -- symbolic -- see the docstring CANDOR.

/-- **C13 — language among compression tools. PERMANENT honest-gap sorry.**

    The shape: for a source distribution, are there two emphasis distributions —
    read as a linguistic and a non-linguistic coding scheme — whose reading costs
    over that source can be compared?

    This is the paper's own open question, verbatim: "language is a powerful
    information compression tool… Whether language is special relative to other
    compression tools is not known and would require careful comparisons." The
    machinery to ask it is already in this repository — `crossEntropy`, `klDivD`,
    `SourceCoding`'s `H ≤ L < H+1`, and `ExpositionChannel`'s
    reading-cost-as-cross-entropy — and the comparison has not been made.

    CANDOR: the literal Prop is provable with the degenerate witness
    `a_ling := a_nonling := d`, which makes both cross-entropies equal by `rfl`.
    Nothing in `FinDist` marks a distribution as linguistic, so the question
    cannot be posed in this vocabulary; it is a research direction, recorded as a
    pointer rather than a claim.

    DO NOT DISCHARGE — this sorry is the marker of the admission. -/
theorem language_as_compression_tool_uncompared
    {α : Type} [Fintype α] (d : FinDist α) :
    -- Weak shadow: "linguistic vs non-linguistic coding scheme" is not
    -- expressible here (see CANDOR).
    ∃ a_ling a_nonling : FinDist α,
      crossEntropy d a_ling = crossEntropy d a_nonling := by
  sorry
  -- HONEST_OPEN_GAP (language-of-thought C13). Permanent sorry. Do not discharge.
  -- "Whether language is special relative to other compression tools is not
  -- known and would require careful comparisons" (Kean et al., Discussion).
  -- NOTE: literal Prop provable with a degenerate witness; the sorry is
  -- symbolic -- see the docstring CANDOR.

/-- Aggregate: the three permanent admissions of this module, on record. -/
def lotPermanentGaps : List String :=
  [ "single_channel_report_independence_gap"   -- C11 (one forward pass)
  , "lot_positive_format_open"                 -- C12 (negative evidence only)
  , "language_as_compression_tool_uncompared" ] -- C13 (the paper's own question)

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifyLotClaim)
#check (lot_claims_audit)
#check (report_medium_need_not_be_thought_medium)
#check (closure_is_execution_not_expression)

/-- Regression: the classifier is total on all fourteen claims. -/
example : ∀ c : LotClaim, ∃ v : LotVerdict, classifyLotClaim c = v :=
  fun c => ⟨classifyLotClaim c, rfl⟩

/-- Regression: all fourteen claims are registered. -/
example : allLotClaims.length = 14 := rfl

/-- Regression: the permanent-gap count matches the recorded gap list — the
    classifier and the sorry inventory cannot drift apart silently. -/
example :
    (allLotClaims.filter (fun c => classifyLotClaim c == .permanentGap)).length =
      lotPermanentGaps.length := by decide

/-- Regression: exactly six of the fourteen claims already have machine-checkable
    standing here (two theorems plus four measurements). -/
example :
    (allLotClaims.filter (fun c =>
      (classifyLotClaim c == .provenInHouse) ||
      (classifyLotClaim c == .empiricallyAnchored))).length = 6 := by decide

-- If LotClaim gains a 15th constructor, `classifyLotClaim` will not typecheck
-- until a 15th arm is added — a deliberate regression fence.

end PhysProof.Metatheory.LanguageOfThought

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (applied ONLY to the sorry-free declarations; the three permanent
--  sorrys are deliberately UNguarded)
namespace PhysProof.Metatheory.LanguageOfThought
assert_no_sorry classifyLotClaim
assert_no_sorry lot_claims_audit
assert_no_sorry report_medium_need_not_be_thought_medium
assert_no_sorry closure_is_execution_not_expression
assert_pure_kernel classifyLotClaim
assert_pure_kernel lot_claims_audit
assert_pure_kernel report_medium_need_not_be_thought_medium
assert_pure_kernel closure_is_execution_not_expression
end PhysProof.Metatheory.LanguageOfThought
-- ============================================================
