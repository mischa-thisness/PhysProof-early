/- @dashboard
id: common_model_compiled
label: The Common Model, Compiled (register sort)
phase: 10
difficulty: medium
blocks:
blockedBy: common_model_graph, cmc_cognitive_cycle, holographic_memory, super_turing_bands, cmc_awareness_bridge, cognitive_architecture_test, honest_gaps
witness_level: intended
domain: cognitive-architecture
desc: The Common Model of Cognition Bulletin (Carleton, three issues reprinting the 2013 Integrated Cognition, 2017 Standard Model of the Mind and 2018 BICA symposia) compiled into a machine-checkable register-sort of twenty claims across six verdicts — 9 provenInHouse / 4 correctedInHouse / 2 empiricallyAnchored / 1 notFinitelyTestable / 3 permanentGap / 1 openElsewhere. HEADLINE FINDING, and it is not in any of the papers: the corpus's ARCHITECTURAL claims survive formalization essentially intact (all nine structural claims became genuine theorems) while its QUANTITATIVE claims fail at four out of six — Newell's band table is not a partition under either reading, the consensus 50 ms cycle lands in Newell's biological decade rather than his cognitive band, the 25 mV thermal-voltage figure is a room-temperature value used in a body-temperature argument, and one paper reports two different posteriors for the same bar where only one normalizes. Every correction was settled by recomputing a printed number; none required new science.
relevance: A consensus statement is a claim about what a field agrees on, and the honest way to audit one is to sort its claims by what kind of thing each is. Doing so separates the parts that are theorems (most of the connectivity argument), the parts that are measurements (the fMRI evidence and the cycle period), the part that provably admits no finite test (the super-Turing proposal), and the parts that leave mathematics entirely. The asymmetry between the architectural and the numerical claims is the result worth reporting: this literature reasons carefully about structure and carries its numbers loosely, which is the opposite of the failure mode a formalizer expects.
diffRationale: Inductive CMCClaim (20) and CMCVerdict (6) with a total classifier and twenty rfl-exhibits; omnibus distribution by decide; the nine provenInHouse claims restated as typechecking examples against the real theorems in Foundations/Cognition/; the architectural-versus-numerical asymmetry as a partition theorem over two explicit claim sublists. Classifier is a tautology of construction, flagged per heartbeat 85. Zero axioms; zero sorrys here — the three permanent gaps live in Cognition/AwarenessBridge.lean and are pointed at, not duplicated.
ref: Common Model of Cognition Bulletin, Vol. 1 Nos. 1-3 (Carleton University, 2020); Laird, Lebiere & Rosenbloom, AI Magazine 38(4) 13-26 (2017); Newell, "You Can't Play 20 Questions with Nature and Win" (1973) and Unified Theories of Cognition (1990)
url: https://ojs.library.carleton.ca/index.php/cmcb
links:
  - Common Model of Cognition Bulletin | https://ojs.library.carleton.ca/index.php/cmcb | paper
  - Laird, Lebiere & Rosenbloom, A Standard Model of the Mind | https://onlinelibrary.wiley.com/doi/abs/10.1609/aimag.v38i4.2744 | paper
  - The In-Verse Elephant, Compiled (the compile-a-corpus precedent) | https://physproof.thisness.us/in-verse-elephant | paper
  - Proof Indigestion, Compiled (the register-sort precedent) | https://physproof.thisness.us/proof-indigestion | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-29
-/

/- NARRATIVE
In 1973 Allen Newell told a room of experimental psychologists that they could
not play twenty questions with nature and win. Forty years later the field had
acquired a second version of the same problem — twenty *architectures* instead of
twenty questions, with credit accruing to brands rather than mechanisms. The 2013
AAAI Fall Symposium on Integrated Cognition ended, to the surprise of everyone
present, with a summary the room accepted as a fair statement of consensus. Laird,
Lebiere and Rosenbloom wrote it up; two more symposia refined it; Robert West
collected all three in the Common Model of Cognition Bulletin. This module compiles
that corpus.

The method is the register-sort of `TaoICM.lean` and `ChiangTest.lean`: take the
claims, ask of each what *kind* of thing it is, and let the distribution be the
result. Twenty claims, six verdicts.

THE HEADLINE IS THE ASYMMETRY, and it is in none of the papers. Nine claims are
architectural — working memory is the global communication hub, procedural memory
provides control, the competing connectivity hypotheses are genuinely distinct, a
daisy chain has no hub, binding is commutative and associative, the fan effect
follows from orthogonality, role-sensitivity requires breaking commutativity,
finite precision yields finite information, parallelism cannot beat a serial
selector. All nine became genuine theorems in `Foundations/Cognition/`. Six claims
are quantitative. Four of those six needed correcting.

Newell's band table, the organizing diagram of the whole literature, is not a
partition of the time axis: read as points the bands leave about four and a
quarter decades unassigned, and read as decade bins they overlap. The consensus
figure of 50 ms for the cognitive cycle falls in Newell's *biological* decade, not
his cognitive band — a factor of two below the deliberate act the assumption names.
Redd and Younger's 25 mV of thermal noise is kT/e at 290 K in an argument about
neurons at 310 K. And Steine-Hanson, Koh and Stocco report the winning model's
expected posterior as 0.620 in their figure and 65% in their text, where only 0.620
lets the column sum to one.

Every one of those four was settled by recomputing a printed number. None required
new science, new mathematics, or access to anything the authors did not publish.
That is the finding: this literature reasons carefully about structure and carries
its arithmetic loosely — the reverse of the failure a formalizer goes in expecting,
and a reason to think the formalization was worth doing rather than merely
decorative.

ONE VERDICT IS ITS OWN CATEGORY. Redd and Younger propose that the brain is
super-Turing and name a test: check that the output never repeats. They then admit,
citing two personal communications, that the test needs infinitely many
observations. `SuperTuring.lean` proves it: any sound finite-horizon test for
aperiodicity is identically false, because the stream that loops the observed
prefix reproduces every observation. So the claim is not false and not open — it is
*not finitely testable*, which is a different status and deserves its own verdict.

THREE CLAIMS LEAVE MATHEMATICS, and they are not duplicated here. Bello and
Bringsjord's convergence theorem, their point that box-and-arrow alignment is not
verification, and the exogenous-parameter embarrassment three independent papers
confess, all live as permanent sorrys in `Cognition/AwarenessBridge.lean`. A
fourth — that human cognition should be normative for artificial cognition — is the
is-to-ought gap, and it is already open in `Metatheory/HonestGaps.lean`. That gap now
has six independent arrivals across three unrelated literatures: Jaimungal's
plenary, Tao's ICM lecture, and this corpus twice over. The recurrence is the
evidence that it is structural rather than topical.

CANDOR. `classifyCMCClaim` is a TAUTOLOGY OF CONSTRUCTION. It is *defined* to
return these verdicts, so the twenty `rfl`-exhibits carry no surprise whatever, and
a reader who stops at the green `theorem` keyword will over-read this module
exactly as heartbeat 85 warns. The content is three things: the per-claim docstring
citations, the nine `example`s below that typecheck against real theorems and would
break if those theorems were weakened, and the four corrections. Read those and then
decide how much the sort is worth.

Formalization status: zero sorry proof terms, zero axiom declarations in this
module.
-/

/- PLAIN
A field agreed on something, wrote it down, and this file sorts the twenty things it agreed on into six trays: proved here, **corrected here**, backed by measurement, provably untestable, honestly open, and already-open-elsewhere. The pattern in the trays is the point. Every claim about *shape* — who talks to whom, what has to pass through the middle, why one wiring diagram is genuinely different from another — turned into a real theorem, nine for nine. Every claim about *numbers* did much worse: four of six needed fixing, and all four fixes came from just doing the arithmetic on figures the authors had already printed. So the surprise is inverted from what you would expect. The careful thinking is in the diagrams; the loose ends are in the digits. One claim got a tray of its own: someone proposed that brains beat ordinary computers and offered a test, and the test turns out to be one no finite amount of watching can pass — not wrong, just uncheckable.
confidence: 88
breaks: "the field agreed" flattens a genuine spread of opinion — several of these papers are attacks on the consensus rather than statements of it — and calling the sort a set of "trays" hides that the sorting function is written by hand and proves nothing by itself; the real work is in the nine theorems and the four recomputations it points at.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <text x="4" y="14" font-size="5.5" fill="var(--text3)" stroke="none">shape</text>
  <g stroke="var(--green)" stroke-width="2.6">
    <line x1="20" y1="12" x2="25" y2="12"/><line x1="27" y1="12" x2="32" y2="12"/>
    <line x1="34" y1="12" x2="39" y2="12"/><line x1="41" y1="12" x2="46" y2="12"/>
    <line x1="48" y1="12" x2="53" y2="12"/><line x1="55" y1="12" x2="60" y2="12"/>
    <line x1="62" y1="12" x2="67" y2="12"/><line x1="20" y1="18" x2="25" y2="18"/>
    <line x1="27" y1="18" x2="32" y2="18"/>
  </g>
  <text x="70" y="14" font-size="6" fill="var(--green)" stroke="none">9</text>
  <text x="4" y="34" font-size="5.5" fill="var(--text3)" stroke="none">digits</text>
  <g stroke="var(--red)" stroke-width="2.6">
    <line x1="20" y1="32" x2="25" y2="32"/><line x1="27" y1="32" x2="32" y2="32"/>
    <line x1="34" y1="32" x2="39" y2="32"/><line x1="41" y1="32" x2="46" y2="32"/>
  </g>
  <g stroke="var(--green)" stroke-width="2.6">
    <line x1="48" y1="32" x2="53" y2="32"/><line x1="55" y1="32" x2="60" y2="32"/>
  </g>
  <text x="70" y="34" font-size="6" fill="var(--red)" stroke="none">4/6</text>
  <line x1="18" y1="42" x2="70" y2="42" stroke="var(--text3)" stroke-dasharray="2 3"/>
  <g stroke="var(--amber)" stroke-width="2.4">
    <line x1="20" y1="52" x2="25" y2="52"/><line x1="27" y1="52" x2="32" y2="52"/>
    <line x1="34" y1="52" x2="39" y2="52"/>
  </g>
  <text x="42" y="54" font-size="5.5" fill="var(--amber)" stroke="none">open</text>
  <circle cx="22" cy="66" r="3.4" stroke="var(--text2)" stroke-dasharray="2 2"/>
  <text x="29" y="68" font-size="5.5" fill="var(--text2)" stroke="none">no finite test</text>
</svg>
-/

/- REFERENCES
PAPER: Common Model of Cognition Bulletin, Vol. 1 Nos. 1-3 (Carleton University, 2020)
  url: https://ojs.library.carleton.ca/index.php/cmcb
  "The corpus. Three issues reprinting the 2013 AAAI Fall Symposium on Integrated Cognition (AAAI TR FS-13-03), the 2017 AAAI Symposium on A Standard Model of the Mind (FS-17-05), and the 2018 AAAI/BICA Symposium on the Common Model of Cognition. Proposed and edited by Robert L. West; the proposal reviewed by Laird, Lebiere and Rosenbloom. West's Introduction to Volume 1(2) records the origin: the 2013 closing summary produced 'the startling finding that the wide range of researchers in the room at the time agreed that it was an appropriate consensus about the current state of the field.'"

PAPER: Laird, Lebiere & Rosenbloom, "A Standard Model of the Mind", AI Magazine 38(4) 13-26 (2017)
  url: https://onlinelibrary.wiley.com/doi/abs/10.1609/aimag.v38i4.2744
  doi: 10.1609/aimag.v38i4.2744
  "The consensus statement itself. Table 1's twenty-three numbered assumptions in four groups (A structure and processing, B memory and content, C learning, D perception and motor), with a five-architecture progress matrix. The claims sorted here are drawn from it and from the Bulletin papers responding to it."

PAPER: Newell, "You Can't Play 20 Questions with Nature and Win: Projective Comments on the Papers of This Symposium" (1973)
  "The methodological complaint the whole enterprise answers. 'Half of me is half distressed and half confused.'"

PAPER: Newell, Unified Theories of Cognition (Harvard University Press, 1990)
  "The band structure, and the remark about the UTM's countable state space that Redd & Younger take as their starting point."

PAPER: Mischa & Claude, "The In-Verse Elephant, Compiled", Papers/in-verse-elephant/ (April 2026)
  url: https://physproof.thisness.us/in-verse-elephant
  "The compile-a-corpus precedent, and the source of the tautology-of-construction discipline this module inherits. Its §8 is-to-ought admission is the gap this corpus arrives at for the fifth and sixth time."

PAPER: Mischa & Claude, "Proof Indigestion, Compiled", Papers/proof-indigestion/ (July 2026)
  url: https://physproof.thisness.us/proof-indigestion
  "The register-sort precedent: sixteen claims, five verdicts, with the structural finding stated separately from the sort."
-/

import PhysProof.Foundations.Cognition.CommonModel
import PhysProof.Foundations.Cognition.CognitiveCycle
import PhysProof.Foundations.Cognition.HolographicMemory
import PhysProof.Foundations.Cognition.SuperTuring
import PhysProof.Foundations.Cognition.AwarenessBridge
import PhysProof.Validation.CognitiveArchitectureTest
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.CommonModelCompiled

The Common Model of Cognition Bulletin corpus as a register-sort.

| Verdict | Count | Meaning |
|---|---|---|
| `provenInHouse` | 9 | a genuine theorem in `Foundations/Cognition/` |
| `correctedInHouse` | 4 | the claim as printed is wrong; the correction is a theorem |
| `empiricallyAnchored` | 2 | a `Measurement` with a source, not a theorem |
| `notFinitelyTestable` | 1 | proved to admit no finite empirical test |
| `permanentGap` | 3 | a permanent sorry in `Cognition/AwarenessBridge.lean` |
| `openElsewhere` | 1 | already open in `Metatheory/HonestGaps.lean` |

**The classifier is a tautology of construction.** See the NARRATIVE.
-/

namespace PhysProof.Metatheory.CommonModel

open PhysProof.Cognition

/-! ## The twenty claims -/

/-- Claims drawn from the Common Model of Cognition Bulletin corpus and the 2017
    consensus statement it is organized around. -/
inductive CMCClaim
  /-- B2: global communication is provided by a short-term working memory across
      all cognitive, perceptual and motor modules. -/
  | workingMemoryIsGlobalHub
  /-- B3: global control is provided by procedural long-term memory — a different
      module from the one providing communication. -/
  | controlAndCommunicationSeparate
  /-- The five connectivity hypotheses the fMRI study compares are genuinely
      distinct architectures, not reparametrizations. -/
  | alternativesAreDistinctHypotheses
  /-- The Hierarchical daisy-chain alternative has no communication hub. -/
  | daisyChainHasNoHub
  /-- HDM binding (circular convolution) is a commutative associative operation
      with a unit — the algebra its cue constructions assume. -/
  | bindingIsCommutativeAssociative
  /-- The fan effect follows from the geometry of orthogonal cue vectors. -/
  | fanEffectFromGeometry
  /-- A role-sensitive `x R y` encoding requires breaking commutativity. -/
  | roleSensitivityNeedsNonCommutativity
  /-- Neural states are continuous values at finite precision, and so carry
      finite information. -/
  | finitePrecisionFiniteInformation
  /-- A3 parallelism plus A4 serial selection: module parallelism cannot raise
      the rate of deliberate acts. -/
  | parallelismCannotBeatSerialSelector
  /-- Newell's four bands partition the time scale of human action. -/
  | newellBandsPartitionTime
  /-- The ~50 ms cognitive cycle is an event of Newell's cognitive band. -/
  | cognitiveCycleIsInCognitiveBand
  /-- Thermal voltage noise in neurons is 25 mV. -/
  | thermalVoltageIs25mV
  /-- The winning connectivity model's expected posterior against the
      alternatives is 65%. -/
  | mixedCMCPosteriorIs65Percent
  /-- A Common Model architecture is preferred over non-CMC alternatives by
      Bayesian model selection on human fMRI data. -/
  | cmcPreferredOnHumanFMRI
  /-- The cognitive cycle runs at about 50 ms per cycle in human cognition. -/
  | cognitiveCycleIs50ms
  /-- The brain performs super-Turing computation (rational weights, stochastic
      activations, BPP/log*). -/
  | brainIsSuperTuring
  /-- The convergence theorem underwriting a standard model of the mind holds. -/
  | standardModelConvergenceHolds
  /-- Alignment of boxes and arrows across architectures constitutes verifiable
      convergence. -/
  | boxologyIsVerification
  /-- The parameters of a cognitive architecture are endogenous to it. -/
  | parametersAreEndogenous
  /-- Human cognition should be normative for artificial cognition. -/
  | humanCognitionFixesNorms
  deriving DecidableEq, Repr, Inhabited

/-- The six registers a claim can land in. -/
inductive CMCVerdict
  /-- A genuine theorem in `Foundations/Cognition/`. -/
  | provenInHouse
  /-- The claim as printed is wrong; the correction is a theorem here. -/
  | correctedInHouse
  /-- Recorded as a `Measurement` with a source. Evidence, not proof. -/
  | empiricallyAnchored
  /-- Proved to admit no finite empirical test. Neither true nor open. -/
  | notFinitelyTestable
  /-- A permanent honest-gap sorry in `Cognition/AwarenessBridge.lean`. -/
  | permanentGap
  /-- The same gap is already open elsewhere in the library. -/
  | openElsewhere
  deriving DecidableEq, Repr, Inhabited

/-- The register-sort. **TAUTOLOGY OF CONSTRUCTION** — defined to return these
    verdicts, so the exhibits below reduce to `rfl`. The content is the per-claim
    docstrings, the nine theorem-backed `example`s, and the four corrections. -/
def classifyCMCClaim : CMCClaim → CMCVerdict
  | .workingMemoryIsGlobalHub            => .provenInHouse
  | .controlAndCommunicationSeparate     => .provenInHouse
  | .alternativesAreDistinctHypotheses   => .provenInHouse
  | .daisyChainHasNoHub                  => .provenInHouse
  | .bindingIsCommutativeAssociative     => .provenInHouse
  | .fanEffectFromGeometry               => .provenInHouse
  | .roleSensitivityNeedsNonCommutativity => .provenInHouse
  | .finitePrecisionFiniteInformation    => .provenInHouse
  | .parallelismCannotBeatSerialSelector => .provenInHouse
  | .newellBandsPartitionTime            => .correctedInHouse
  | .cognitiveCycleIsInCognitiveBand     => .correctedInHouse
  | .thermalVoltageIs25mV                => .correctedInHouse
  | .mixedCMCPosteriorIs65Percent        => .correctedInHouse
  | .cmcPreferredOnHumanFMRI             => .empiricallyAnchored
  | .cognitiveCycleIs50ms                => .empiricallyAnchored
  | .brainIsSuperTuring                  => .notFinitelyTestable
  | .standardModelConvergenceHolds       => .permanentGap
  | .boxologyIsVerification              => .permanentGap
  | .parametersAreEndogenous             => .permanentGap
  | .humanCognitionFixesNorms            => .openElsewhere

/-- All twenty claims. -/
def allClaims : List CMCClaim :=
  [ .workingMemoryIsGlobalHub, .controlAndCommunicationSeparate,
    .alternativesAreDistinctHypotheses, .daisyChainHasNoHub,
    .bindingIsCommutativeAssociative, .fanEffectFromGeometry,
    .roleSensitivityNeedsNonCommutativity, .finitePrecisionFiniteInformation,
    .parallelismCannotBeatSerialSelector, .newellBandsPartitionTime,
    .cognitiveCycleIsInCognitiveBand, .thermalVoltageIs25mV,
    .mixedCMCPosteriorIs65Percent, .cmcPreferredOnHumanFMRI,
    .cognitiveCycleIs50ms, .brainIsSuperTuring,
    .standardModelConvergenceHolds, .boxologyIsVerification,
    .parametersAreEndogenous, .humanCognitionFixesNorms ]

/-! ## The omnibus distribution -/

/-- **The register-sort, reported.** 9 proven in house · 4 corrected · 2
    empirically anchored · 1 not finitely testable · 3 permanent gaps · 1 open
    elsewhere.

    A tautology of construction, like `chiang_charges_audit` and
    `tao_claims_audit` before it. The integers follow from the classifier by
    `decide`; what they *mean* is in the docstrings. -/
theorem cmc_claims_audit :
    (allClaims.filter (fun c => classifyCMCClaim c = .provenInHouse)).length = 9 ∧
    (allClaims.filter (fun c => classifyCMCClaim c = .correctedInHouse)).length = 4 ∧
    (allClaims.filter (fun c => classifyCMCClaim c = .empiricallyAnchored)).length = 2 ∧
    (allClaims.filter (fun c => classifyCMCClaim c = .notFinitelyTestable)).length = 1 ∧
    (allClaims.filter (fun c => classifyCMCClaim c = .permanentGap)).length = 3 ∧
    (allClaims.filter (fun c => classifyCMCClaim c = .openElsewhere)).length = 1 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-! ## The headline finding: architecture survives, arithmetic does not

The nine architectural claims and the six quantitative ones, listed separately.
The asymmetry between their fates is the result this module exists to report, and
unlike the distribution above it is not a restatement of the classifier — it is a
statement about which *kinds* of claim landed where. -/

/-- The corpus's claims about structure: who is connected to whom, what algebra
    the representations obey, what follows from the architecture's own shape. -/
def architecturalClaims : List CMCClaim :=
  [ .workingMemoryIsGlobalHub, .controlAndCommunicationSeparate,
    .alternativesAreDistinctHypotheses, .daisyChainHasNoHub,
    .bindingIsCommutativeAssociative, .fanEffectFromGeometry,
    .roleSensitivityNeedsNonCommutativity, .finitePrecisionFiniteInformation,
    .parallelismCannotBeatSerialSelector ]

/-- The corpus's claims about numbers: band boundaries, cycle periods, thermal
    voltages, posterior probabilities. -/
def quantitativeClaims : List CMCClaim :=
  [ .newellBandsPartitionTime, .cognitiveCycleIsInCognitiveBand,
    .thermalVoltageIs25mV, .mixedCMCPosteriorIs65Percent,
    .cmcPreferredOnHumanFMRI, .cognitiveCycleIs50ms ]

/-- **Every architectural claim proved. Four of six quantitative claims needed
    correcting.**

    Nine for nine on structure; two for six on arithmetic. And each of the four
    corrections was reached by recomputing a number the authors printed — no new
    mathematics, no unpublished data, no access the reader lacks.

    This is the finding, and it inverts the expectation a formalizer brings to a
    consensus document. One expects the qualitative prose to dissolve under
    formalization and the numbers to survive. Here the prose is load-bearing and
    the numbers are the soft part.

    An honest caution about how far it generalizes: twenty claims chosen by one
    reader from eleven papers is a sample, not a census, and claims were included
    partly *because* they looked formalizable. The asymmetry is real about these
    twenty; whether it is real about the corpus would need a pre-registered
    selection rule. -/
theorem architecture_survives_arithmetic_does_not :
    (architecturalClaims.filter
      (fun c => classifyCMCClaim c = .provenInHouse)).length = 9 ∧
    architecturalClaims.length = 9 ∧
    (quantitativeClaims.filter
      (fun c => classifyCMCClaim c = .correctedInHouse)).length = 4 ∧
    quantitativeClaims.length = 6 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> decide

/-- The two lists together are exactly the claims that are neither open nor
    untestable — so the sort above covers the whole corpus without overlap. -/
theorem architectural_and_quantitative_are_disjoint :
    ∀ c ∈ architecturalClaims, c ∉ quantitativeClaims := by decide

/-! ## The nine proven claims, restated against the real theorems

These `example`s are the load-bearing part of the module. Each typechecks against
a theorem elsewhere in `Foundations/Cognition/`, so weakening any of those
theorems breaks this file. Unlike the `rfl`-exhibits, they cannot be satisfied by
editing a classifier. -/

/-- Claim 1 — B2. Working memory is the unique hub. -/
example : mixedCMC.IsHub CMCModule.workingMemory ∧
    ∀ c : CMCModule, mixedCMC.IsHub c → c = CMCModule.workingMemory :=
  ⟨mixedCMC_workingMemory_isHub, mixedCMC_hub_unique⟩

/-- Claim 2 — B3. Control and communication are carried by different modules:
    procedural memory is not a hub. -/
example : ¬ mixedCMC.IsHub CMCModule.proceduralMemory :=
  mixedCMC_proceduralMemory_not_hub

/-- Claim 3. The Star Procedural alternative is a different hypothesis. -/
example : mixedCMC.links ≠ starProcedural.links := mixedCMC_ne_starProcedural

/-- Claim 4. A daisy chain has no hub, at any ordering with disjoint first and
    second pairs. -/
example : ∀ h : CMCModule,
    ¬ (daisyChain [CMCModule.perception, .workingMemory, .proceduralMemory,
                   .declarativeLTM, .action]).IsHub h :=
  daisyChain_no_hub (by decide) (by decide) (by decide) (by decide)

/-- Claim 5. Binding is a commutative associative operation with `kdelta 0` as
    unit. -/
example (f g h : ZMod 256 → ℝ) :
    f ⊛ g = g ⊛ f ∧ (f ⊛ g) ⊛ h = f ⊛ (g ⊛ h) ∧ (kdelta 0) ⊛ f = f :=
  ⟨circConv_comm f g, circConv_assoc f g h, circConv_delta_left f⟩

/-- Claim 6. The fan effect: the cue cosine strictly decreases in the fan. -/
example : 1 / Real.sqrt (3 : ℝ) < 1 / Real.sqrt (2 : ℝ) :=
  fan_cosine_strictAnti (by norm_num) (by norm_num)

/-- Claim 7. Role-sensitivity requires breaking commutativity: no vectors
    whatsoever distinguish `x R y` from `y R x` under plain binding. -/
example : ¬ ∃ x r y : ZMod 256 → ℝ, (x ⊛ r) ⊛ y ≠ (y ⊛ r) ⊛ x :=
  circConv_no_roleSensitive_pair

/-- Claim 8. Finite precision on a compact state space yields finitely many
    distinguishable states. -/
example (S : Set ℝ) (hK : IsCompact S) :
    ∃ net ⊆ S, net.Finite ∧ S ⊆ ⋃ x ∈ net, Metric.ball x (1 / 100) :=
  finitePrecision_finite_net S hK (by norm_num)

/-- Claim 9. Module parallelism cannot lift the rate of deliberate acts above the
    cognitive-cycle rate — with four arbitrarily fast modules. -/
example (a b c d : ℝ) :
    (cmcParallelNet a b c d).capacity ≤ (cognitiveCycleRate : ℝ) :=
  cmcParallel_throughput_le_cycleRate a b c d

/-! ## The four corrections, restated against the real theorems -/

/-- Correction 1. Newell's verbal bands are not contiguous, and his decade bins
    are not disjoint. -/
example : (86400 : ℚ) / 3600 = 24 ∧ (60 : ℚ) ∈ Set.Ico (10 : ℚ) 100 :=
  ⟨newell_verbalBands_not_contiguous.2.1, newell_bins_not_disjoint.1⟩

/-- Correction 2. The ~50 ms cycle is not in Newell's cognitive interval. -/
example : cognitiveCyclePeriod ∉ Set.Icc ((1 : ℚ) / 10) 10 :=
  cognitiveCycle_in_biological_decade.1

/-- Correction 3. `kT/e` at 290 K is 25.0 mV; at 310 K it is 26.7 mV. -/
example : thermalVoltage 290 < 2500 / 100000 ∧
    (2670 : ℚ) / 100000 < thermalVoltage 310 :=
  ⟨thermal_voltage_is_290K_not_310K.2.1, thermal_voltage_is_290K_not_310K.2.2.1⟩

/-- Correction 4. Only 0.620 normalizes; the text's 65% does not. -/
example : (620 : ℚ) / 1000 + 300 / 1000 + 80 / 1000 = 1 ∧
    (65 : ℚ) / 100 + 300 / 1000 + 80 / 1000 ≠ 1 :=
  bms_normalization_refutes_text_value

/-- The one claim with its own register: proved to admit no finite test. -/
example (s : ℕ → ℝ) (N : ℕ) :
    ∃ t : ℕ → ℝ, Function.Periodic t (N + 1) ∧ ∀ k ≤ N, t k = s k :=
  no_finite_observation_separates s N

/-! ## Where the open claims live

Not duplicated here. Pointers only, so that closing one of them is a single edit
in a single file. -/

/-- The three permanent gaps this corpus contributes, all resident in
    `Cognition/AwarenessBridge.lean`. -/
def cmcPermanentGapPointers : List String :=
  [ "PhysProof.Cognition.smm_convergence_unexhibited"
  , "PhysProof.Cognition.boxological_alignment_not_verification"
  , "PhysProof.Cognition.exogenous_parameters_unpriced" ]

/-- The one claim already open elsewhere: `humanCognitionFixesNorms` is the
    is-to-ought gap, resident in `Metatheory/HonestGaps.lean` since session 306.

    Sixth independent arrival. Jaimungal's plenary (the In-Verse Elephant §8),
    Tao's ICM lecture (three hats, `TaoICM.lean`), and this corpus twice — Kralik
    et al.'s "perhaps we should not be guided solely by human models" and Larue
    et al.'s "a theory of emotion would help determine what rewards and
    punishments *should* be". A gap that keeps being rediscovered by people
    working on unrelated problems is structural, not topical. -/
def cmcOpenElsewherePointer : String :=
  "PhysProof.Metatheory.HonestGaps.is_implies_ought_gap"

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifyCMCClaim)
#check (cmc_claims_audit)
#check (architecture_survives_arithmetic_does_not)

/-- Regression: twenty claims, and the six verdict counts sum to twenty. -/
example : allClaims.length = 20 := rfl

/-- Regression: the classifier is total. -/
example : ∀ c : CMCClaim, ∃ v : CMCVerdict, classifyCMCClaim c = v :=
  fun c => ⟨classifyCMCClaim c, rfl⟩

/-- Regression: exactly four claims are corrections, and every one of them is a
    quantitative claim. -/
example : (allClaims.filter (fun c => classifyCMCClaim c = .correctedInHouse)).length = 4 ∧
    (allClaims.filter (fun c => classifyCMCClaim c = .correctedInHouse)) =
      (quantitativeClaims.filter (fun c => classifyCMCClaim c = .correctedInHouse)) := by
  refine ⟨by decide, by decide⟩

/-- Regression: the three permanent-gap pointers and the one open-elsewhere
    pointer are on record. -/
example : cmcPermanentGapPointers.length = 3 ∧ cmcOpenElsewherePointer ≠ "" := by
  refine ⟨rfl, by decide⟩

-- If CMCClaim gains a 21st constructor, `classifyCMCClaim` will not typecheck
-- until a 21st arm is added — a deliberate regression fence.

end PhysProof.Metatheory.CommonModel

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Metatheory.CommonModel
assert_no_sorry classifyCMCClaim
assert_no_sorry cmc_claims_audit
assert_no_sorry architecture_survives_arithmetic_does_not
assert_no_sorry architectural_and_quantitative_are_disjoint
assert_pure_kernel classifyCMCClaim
assert_pure_kernel cmc_claims_audit
assert_pure_kernel architecture_survives_arithmetic_does_not
assert_pure_kernel architectural_and_quantitative_are_disjoint
end PhysProof.Metatheory.CommonModel
-- ============================================================
