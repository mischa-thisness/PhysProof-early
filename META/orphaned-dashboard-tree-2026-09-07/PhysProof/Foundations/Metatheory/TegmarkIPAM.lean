/- @dashboard
id: tegmark_ipam_compiled
label: Tegmark IPAM 2026 (The Extractable Fraction, compiled)
phase: 10
difficulty: medium
blocks:
blockedBy: clock_representation, starvation_bound, modularity_signature, pareto_mdl, hidden_symmetry, verification_asymmetry, vericoding_test, awareness_alphabet_relativity, honest_gaps
witness_level: intended
domain: metamathematics
desc: Max Tegmark's IPAM lecture "Neural network interpretability: symmetry, geometry and formal verification" (Foundations of Interpretability workshop, recorded 2026-09-01) compiled into a machine-checkable register-sort of twenty-five claims across seven verdicts — 7 provenInHouse · 2 partialAnalogy · 3 empiricallyAnchored · 1 selfApplied · 2 correctedInHouse · 3 permanentGap · 7 outOfScope (tegmark_claims_audit). Headline: the lecture's trust argument — "you only need to trust the spec and the 300-line checker" — certifies exactly one member of that two-member trusted base. Mathlib computability certifies the checker (checking a step-bounded certificate is primitive recursive; finding one is the halting problem); nothing certifies the spec, and PhysProof's own honest-count instrument measures the spec-level failure rate of its kernel-accepted closures at 123 of 680 (≈18 %), beside the vericoding benchmark's own audit of its successes (≈24 %). Three permanent sorrys by design (the Asymptotic Internal Transparency Conjecture, the unmeasured denominator of the extractable fraction, and deploy-tools-not-minds as an is→ought step), tagged extractable-fraction / permanent-by-design, DO NOT DISCHARGE.
relevance: The lecture's fifth act describes, as a programme, what this repository already is — a neural network exporting learned physics into kernel-checked Lean (it_from_bit is a 102-instruction program with a pure-kernel correctness theorem). The compiled verdicts therefore cut both ways: the geometry claims of the first four acts become elementary theorems (a clock is an additive character; a torus of clocks cannot carry magnitude; the additive-symmetry gradient test is sound and complete; MDL minimizers are Pareto points; the Gullstrand–Painlevé slice is flat), while the trust argument of the fifth act is corrected on the one point the honest-count framework exists to see. Self-applied, unflatteringly: this project's extractable fraction, measured with its own instrument, is 557 of 657, not 1.
diffRationale: inductive TegmarkClaim (25) + TegmarkVerdict (7) + total classifier + 25 rfl-exhibits + 9 proved-by-reuse bridge theorems (six Interpretability modules, it_from_bit, AlphabetRelativity, VerificationAsymmetry) + omnibus distribution by decide + 3 permanent honest-gap sorrys with CANDOR paragraphs. Zero axioms; three permanent sorrys by design; no native_decide. The classifier is a tautology of construction and says so in-module, per heartbeat 85.
ref: M. Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM Foundations of Interpretability workshop, UCLA, 2026-09-01 (YouTube nRrt7AczYV4, CC-BY); Bursuc et al., "A benchmark for vericoding", arXiv:2509.22908 (2025); Tegmark & Omohundro, "Provably safe systems", arXiv:2309.01933 (2023); Dalrymple et al., "Towards Guaranteed Safe AI", arXiv:2405.06624 (2024); Liu & Tegmark, PRL 128, 180201 (2022); Udrescu et al., NeurIPS 2020, arXiv:2006.10782; Liu et al., NeurIPS 2022, arXiv:2205.10343; Kantamneni & Tegmark, arXiv:2502.00873 (2025)
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Tegmark, IPAM Foundations of Interpretability lecture (video) | https://www.youtube.com/watch?v=nRrt7AczYV4 | paper
  - IPAM Foundations of Interpretability workshop (programme) | https://www.ipam.ucla.edu/programs/workshops/foundations-of-interpretability/ | node
  - A benchmark for vericoding (arXiv:2509.22908) | https://arxiv.org/abs/2509.22908 | paper
  - Towards Guaranteed Safe AI (arXiv:2405.06624) | https://arxiv.org/abs/2405.06624 | paper
  - Provably safe systems (arXiv:2309.01933) | https://arxiv.org/abs/2309.01933 | paper
  - Proof Indigestion, Compiled (the Goodhart and is→ought precedents) | https://physproof.thisness.us/proof-indigestion | paper
  - The In-Verse Elephant, Compiled (the is→ought admission) | https://physproof.thisness.us/in-verse-elephant | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-03
-/

/- NARRATIVE
On 1 September 2026 Max Tegmark gave the second-morning lecture at IPAM's
*Foundations of Interpretability* workshop. The first four of its five acts are
a survey of his group's geometric interpretability results — modular addition
learned as a circle, the grokking phase diagram and "intelligence through
starvation", numbers on a helix, a hidden Schwarzschild symmetry rediscovered
"in an hour, not seventeen years", brain-inspired modular training, concept
crystals, latent types, program synthesis from recurrent networks, and the
AI Feynman symbolic-regression engine. The fifth act is a programme:
"vericoding". A human writes only a formal specification; an untrusted neural
network writes code and a proof; a small proof checker accepts or rejects; and
the deployed artefact is the verified tool, never the network. The talk's most
optimistic sentence is that one need trust only two things — the statement of
the spec and "the 300-line little proof checker" — because finding a proof is a
search problem and checking one is easy. Behind it sits a conjecture the slide
names the *Asymptotic Internal Transparency Conjecture*: as intelligence rises,
the fraction of a network's knowledge and algorithms that it can export into
code tends to one.

This module compiles the lecture into a register-sort of twenty-five claims
across seven verdicts, in the idiom of `RevElephantTaxonomy`, `ChiangTest`,
`CompressionIntelligence`, `TaoICM`, `LanguageOfThought` and
`CommonModelCompiled`. As in those modules, the CLASSIFIER IS A TAUTOLOGY OF
CONSTRUCTION: `classifyTegmarkClaim` is *defined* to return these verdicts, so
the twenty-five `rfl`-exhibits carry no surprise whatever. The load-bearing
content is (a) the per-claim docstring citations with lecture timestamps, (b)
the nine bridge theorems whose bodies are genuine proofs imported by reuse from
the six `Foundations/Interpretability/` modules, from `it_from_bit`, and from
`Awareness/AlphabetRelativity.lean`, and (c) the three permanent sorrys read
together with their CANDOR paragraphs.

THE HEADLINE FINDING is about the fifth act and is not in the lecture. The
trusted base of vericoding has two members, and the talk's argument certifies
exactly one of them. The checker is certified by Mathlib's computability
library: checking a step-bounded certificate (`Nat.Partrec.Code.evaln`) is
primitive recursive, while deciding whether any certificate exists is the
halting problem (`certificate_check_computable`,
`certificate_search_uncomputable`, `certificate_iff_halts` in
`Interpretability/VerificationAsymmetry.lean`) — that IS the needle-in-a-
haystack asymmetry, as a theorem. Nothing certifies the spec. A kernel accepts
a proof of whatever proposition was written; whether that proposition says what
was meant is exactly what the honest-count framework was built to audit —
conditional form, axiom discharge, vacuity, warrant-empty binders,
inhabitation-only closures, witness depth. Turned on this repository at commit
2a36cb2d5, the instrument classifies 123 of the 680 kernel-accepted closures
(≈18 %) as not establishing their intended claim; the vericoding benchmark's
own manual audit of its *successful* outputs found ≈9 % of specs too weak and
≈15 % poorly translated (≈24 % together). Two independent corpora agree that
trusting the checker alone over-counts by roughly one theorem in five
(`Validation/VericodingTest.lean`).

A second finding, also not in the lecture: the conjecture's own clause
"possible to architect it in such a way" is load-bearing. Whether an exported
program computes the same function as a fixed network is undecidable in
general — Rice's theorem, `export_equivalence_undecidable` — so self-export
cannot be self-verified by any uniform procedure. What IS decidable is
fuel-bounded agreement on a finite input set, which is precisely why
`it_from_bit` closes by pure-kernel `decide` and why `docs/AXIOM-LEDGER.md`
measures the kernel's practical ceiling at 10³–10⁶ interpreter steps. The
existence proof the fifth act asks for already sits in this tree: a physics
algorithm (gap detection) exported as a 102-instruction Brainfuck program with
a correctness theorem whose axiom closure is the standard three
(`a_self_exported_algorithm_exists`).

The first four acts compile to elementary but genuine mathematics. Modular
addition on a circle is the additive character `ZMod.toCircle`, injective and
multiplicative (`clock_is_a_character`); a finite torus of clocks has a common
kernel, so it cannot carry magnitude, which is why the representation is a
helix (`helix_not_torus`); the description-length prediction of the Eureka
point is a pigeonhole bound (`starvation_is_counting`); the additive-symmetry
gradient test of AI Feynman 2.0 is sound AND complete for differentiable
functions on the plane (`gradient_signature_complete`); every minimum-
description-length minimizer is Pareto-optimal (`mdl_is_pareto`); and the
Gullstrand–Painlevé chart is the exact pullback of Schwarzschild by a
unimodular Jacobian, with a Euclidean spatial slice
(`painleve_symmetry_exists`). Each is stated at the grade it deserves: these
are theorems about the mathematics the claims rest on, not theorems that any
network finds it.

SELF-APPLIED, UNFLATTERINGLY. The lecture's y-axis — the extractable fraction —
has a measurable proxy here: the share of this project's attempted exports the
honest-count instrument accepts as genuine, 557 of 657 at the pinned commit
(`physproof_extractable_fraction` in `Validation/VericodingTest.lean`). It is
not 1, and the shortfall is exactly the six honest-count buckets. The
denominator the lecture draws — what the network *knows* — has no measurement
at all, and that is the second permanent admission below.

WHAT THE ANALOGY DOES NOT SURVIVE. The "300-line checker" is Metamath's
verifier (Tegmark & Omohundro 2023 §3); Lean's C++ kernel is thousands of
lines, and the external checker is Lean4Lean; `native_decide` enlarges the
trusted base to the compiler; a verified-runtime bug was found in lean-zip
after its proofs closed. The talk's "95 %" for Lean vericoding is Yao (2026) on
a 423-specification subset at fifty calls per problem. All of this is recorded
in the paper, not smoothed over.

Status: zero axioms; three permanent sorrys by design; every substantive
sorry-free declaration is `assert_no_sorry` and `assert_pure_kernel` guarded.
The paper takes no position that any network is interpretable, aware or safe,
no position that the conjecture is false, and no position on Beneficial AI
Foundation's tools; it takes one position, that the spec is the uncertified
member of the trusted base, and measures it.
-/

/- PLAIN
Imagine a customs desk for twenty-five claims arriving from a lecture. Seven go
through the "we already proved this ourselves" lane, with the proof stapled to
the form — a clock is a rotation, a torus cannot count, a smoking gun really is
a chain rule. Three go through "we have the receipts" — counts copied from the
papers. Two get a courteous correction stamped on them: the numbers are real
but the fine print says what they are numbers *of*. One is turned around and
pointed at the desk itself: the lecture asks what fraction of what a mind knows
it can write down, and this desk's own ledger says 557 of 657. Seven are waved
through as not ours to judge. And three are put in a locked drawer with a note
on the front: the drawer is the answer, and the note says why it must stay
locked. The desk's one strong opinion is about the lecture's trust argument.
The lecture says you need trust only two things, the rulebook and the
inspector. The desk agrees about the inspector — Mathlib certifies it — and
points out that nobody has ever certified the rulebook, then measures how often
its own rulebook was empty.
confidence: 74
breaks: A customs desk implies an external authority applying independent rules, whereas this classifier is written by the same author as the claims it sorts — the tautology-of-construction problem the module discloses in its own text. The "locked drawer" also flatters the three sorrys: each is a symbolic marker whose literal typed statement is provable with a degenerate witness, not an open formal problem; and the "rulebook" metaphor hides that the spec is not one document but every theorem statement in the tree.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="14" width="40" height="52" rx="2" stroke="var(--text2)"/>
  <line x1="12" y1="24" x2="40" y2="24" stroke="var(--text3)"/>
  <line x1="12" y1="32" x2="40" y2="32" stroke="var(--text3)"/>
  <line x1="12" y1="40" x2="34" y2="40" stroke="var(--text3)"/>
  <polyline points="12,52 17,57 26,48" stroke="var(--green)"/>
  <circle cx="62" cy="26" r="10" stroke="var(--green)"/>
  <polyline points="56,26 61,31 69,22" stroke="var(--green)"/>
  <rect x="52" y="44" width="22" height="22" rx="2" stroke="var(--red)" stroke-dasharray="3 2"/>
  <text x="56" y="60" font-size="9" fill="var(--red)" stroke="none">spec?</text>
</svg>
-/

/- REFERENCES
PAPER: Tegmark, M., "Neural network interpretability: symmetry, geometry and formal verification", IPAM Foundations of Interpretability workshop, UCLA (2026-09-01)
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  "The compiled source. Fifty-two minutes; every claim below cites a timestamp. The auto-caption transcript and thirty-four slide frames were read; the Asymptotic Internal Transparency Conjecture and the VeriLib tool are named only on the slides, not in any written source."

PAPER: Bursuc, S., Ehrenborg, T., Lin, S., Astefanoaei, L., Chiosa, I. E., Kukovec, J., Singh, A., Butterley, O., Bizid, A., Dougherty, Q., Zhao, M., Tan, M., Tegmark, M., "A benchmark for vericoding: formally verified program synthesis", arXiv:2509.22908 (2025)
  url: https://arxiv.org/abs/2509.22908
  doi: 10.48550/arXiv.2509.22908
  "12,504 specifications (Dafny 3,029 · Verus 2,334 · Lean 7,141); the source of the lecture's '96 % now' (model union on DafnyBench) and of the ≈9 % too-weak / ≈15 % poorly-translated audit of successful outputs — the external half of the spec-failure measurement."

PAPER: Tegmark, M., Omohundro, S., "Provably safe systems: the only path to controllable AGI", arXiv:2309.01933 (2023)
  url: https://arxiv.org/abs/2309.01933
  doi: 10.48550/arXiv.2309.01933
  "Origin of the '300 lines of Python' figure (Metamath's verifier) and of 'humans merely need to understand the simple verifier code'."

PAPER: Dalrymple, D., Skalse, J., Bengio, Y., Russell, S., Tegmark, M., Seshia, S., Omohundro, S., Szegedy, C., Goldhaber, B., Ammann, N., Abate, A., Halpern, J., Barrett, C., Zhao, D., Zhi-Xuan, T., Wing, J., Tenenbaum, J., "Towards Guaranteed Safe AI", arXiv:2405.06624 (2024)
  url: https://arxiv.org/abs/2405.06624
  doi: 10.48550/arXiv.2405.06624
  "The needle-in-a-haystack framing and the admission this module builds on: specifications are hard to write 'without leaving a substantial gap between what was specified and what was intended'."

PAPER: Yao, L., "Automating Formal Verification with Agent-Guided Tree Search", arXiv:2605.27485 (2026)
  url: https://arxiv.org/abs/2605.27485
  doi: 10.48550/arXiv.2605.27485
  "The lecture's '95 %' for Lean vericoding: 95.0 % on a 423-specification subset at K = 50 calls, single-call baseline 24.6 %."

PAPER: Ammanamanchi, S., Bhat, S., Biderman, S., "Faults in Our Formal Benchmarking: Dataset Defects and Evaluation Failures in Lean Theorem Proving", arXiv:2606.29493 (2026)
  url: https://arxiv.org/abs/2606.29493
  doi: 10.48550/arXiv.2606.29493
  "4,833 findings, 398 mechanically certified, across five Lean benchmarks: the kernel 'does not verify that the statement faithfully encodes the intended informal problem' — the spec gap, measured elsewhere."

PAPER: Liu, Z., Tegmark, M., "Machine-learning hidden symmetries", Phys. Rev. Lett. 128, 180201 (2022)
  url: https://arxiv.org/abs/2109.09721
  doi: 10.1103/PhysRevLett.128.180201
  "The Schwarzschild → Gullstrand–Painlevé rediscovery; the identity is proved exactly in Interpretability/HiddenSymmetry.lean."

PAPER: Udrescu, S.-M., Tan, A., Feng, J., Neto, O., Wu, T., Tegmark, M., "AI Feynman 2.0: Pareto-optimal symbolic regression exploiting graph modularity", NeurIPS 2020, arXiv:2006.10782
  url: https://arxiv.org/abs/2006.10782
  doi: 10.48550/arXiv.2006.10782
  "The gradient signatures of modularity and the description-length Pareto frontier; both compiled in Interpretability/{ModularitySignature,ParetoMDL}.lean."

PAPER: Liu, Z., Kitouni, O., Nolte, N., Michaud, E. J., Tegmark, M., Williams, M., "Towards Understanding Grokking: An Effective Theory of Representation Learning", NeurIPS 2022, arXiv:2205.10343
  url: https://arxiv.org/abs/2205.10343
  doi: 10.48550/arXiv.2205.10343
  "The circle, the parallelogram lemma, and the phase diagram with its Goldilocks zone."

PAPER: Kantamneni, S., Tegmark, M., "Language Models Use Trigonometry to Do Addition", arXiv:2502.00873 (2025)
  url: https://arxiv.org/abs/2502.00873
  doi: 10.48550/arXiv.2502.00873
  "The helix with periods 2, 5, 10, 100; why a torus of circles would not do is `helix_not_torus`."

PAPER: Michaud, E. J., Liao, I., Lad, V., Liu, Z., Mudide, A., Loughridge, C., Guo, Z. C., Rezaei Kheirkhah, T., Vukelić, M., Tegmark, M., "Opening the AI black box: program synthesis via mechanistic interpretability", arXiv:2402.05110 (2024)
  url: https://arxiv.org/abs/2402.05110
  doi: 10.48550/arXiv.2402.05110
  "MIPS: 32 of 62 tasks distilled to Python, 13 of them unsolved by GPT-4; the exact counts are Measurements in Validation/VericodingTest.lean."

TEXTBOOK: Rice, H. G., "Classes of recursively enumerable sets and their decision problems", Trans. AMS 74 (1953), 358–366
  "The undecidability behind `export_equivalence_undecidable`: no uniform procedure decides whether an exported program computes a fixed network's function."
-/

import PhysProof.Foundations.Interpretability.ClockRepresentation
import PhysProof.Foundations.Interpretability.StarvationBound
import PhysProof.Foundations.Interpretability.ModularitySignature
import PhysProof.Foundations.Interpretability.ParetoMDL
import PhysProof.Foundations.Interpretability.HiddenSymmetry
import PhysProof.Foundations.Interpretability.VerificationAsymmetry
import PhysProof.Foundations.Awareness.AlphabetRelativity
import PhysProof.Foundations.ItFromBit.ItFromBit
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.TegmarkIPAM

Max Tegmark's IPAM lecture *Neural network interpretability: symmetry, geometry
and formal verification* (Foundations of Interpretability workshop, 2026-09-01)
compiled into a machine-checkable register-sort. Companion paper:
*The Extractable Fraction, Compiled* (`Papers/extractable-fraction/`).

## The twenty-five claims and their verdicts

| # | Claim | Time | Verdict | Anchor |
|---|-------|------|---------|--------|
| 1 | modular addition is learned as a circle; associativity comes free | 2:32–4:37, 10:49 | `provenInHouse` | `clock_is_a_character` |
| 2 | the phase diagram has a Goldilocks zone between confusion and memorization | 5:08–7:16 | `partialAnalogy` | `Interpretability.goldilocks_window` |
| 3 | description length predicts the Eureka point | 7:16–8:17 | `provenInHouse` | `starvation_is_counting` |
| 4 | not all features are linear: days and months are circles | 8:17–9:18 | `empiricallyAnchored` | Engels et al. counts, `Validation/VericodingTest.lean` |
| 5 | numbers live on a helix | 9:18–10:18 | `provenInHouse` | `helix_not_torus` |
| 6 | family trees embed as cones, universally | 10:18–12:26 | `outOfScope` | cited |
| 7 | a hidden Schwarzschild symmetry rediscovered in an hour | 12:26–14:33 | `provenInHouse` | `painleve_symmetry_exists` |
| 8 | modular training makes the structure manifest | 14:33–17:38 | `outOfScope` | cited |
| 9 | concepts form crystals and lobes | 17:38–21:49 | `outOfScope` | cited; cf. `InformationTheory/SparseSubframe.lean` |
| 10 | latent spaces have types: booleans, integers, floats, a map, a truth plane | 21:49–24:57 | `outOfScope` | cited |
| 11 | generalization from starvation | 24:57–26:29 | `partialAnalogy` | `goldilocks_window`, `revealedFraction_tendsto_one` |
| 12 | learned algorithms can be distilled to code | 26:29–29:07 | `empiricallyAnchored` | MIPS 32/62 |
| 13 | interpretability will not scale in time | 28:36–29:07 | `outOfScope` | opinion |
| 14 | modularity has a gradient signature | 31:16–33:23 | `provenInHouse` | `gradient_signature_complete` |
| 15 | the useful formulas sit at convex corners of the Pareto frontier | 34:30–36:01 | `provenInHouse` | `mdl_is_pareto` |
| 16 | AI Feynman rediscovers the Feynman Lectures' equations | 30:10, 36:01 | `empiricallyAnchored` | 100/100 vs 71/100 |
| 17 | the extractable fraction rises with intelligence | 37:03–38:05 | `selfApplied` | 557/657 |
| 18 | the extractable fraction has a measurable denominator | 37:03 | `permanentGap` | permanent sorry |
| 19 | the Asymptotic Internal Transparency Conjecture | 38:05–38:36 | `permanentGap` | permanent sorry |
| 20 | formal autoverification 68 % → 96 %; Lean vericoding 95 % | 40:10–41:14 | `correctedInHouse` | denominators named |
| 21 | verification is easy, search is hard | 42:14–42:45 | `provenInHouse` | `needle_and_haystack` |
| 22 | trust only the spec and the 300-line checker | 42:45–43:15 | `correctedInHouse` | the spec is uncertified: 123/680, 24 % |
| 23 | the untrusted AI can be air-gapped | 43:00 | `outOfScope` | policy |
| 24 | verified tools are arriving (VeriLib, gzip, Signal) | 43:46–46:26 | `outOfScope` | uncorroborated counts stay prose |
| 25 | deploy the tool, not the mind | 46:26–51:39 | `permanentGap` | permanent sorry; `HonestGaps.is_implies_ought_gap` |

Distribution: **7 provenInHouse · 2 partialAnalogy · 3 empiricallyAnchored ·
1 selfApplied · 2 correctedInHouse · 3 permanentGap · 7 outOfScope**
(`tegmark_claims_audit`).

## Reading guide — what "theorem" means here

**Every `*_verdict` theorem below is a tautology of construction.**
`classifyTegmarkClaim` is *defined* to produce these verdicts; the twenty-five
exhibits reduce to `rfl` because each unfolds one step. See **heartbeat 85** for
the extended reflection on this risk.

The exceptions are the nine bridge theorems, whose bodies are genuine proofs
imported by reuse: `clock_is_a_character`, `helix_not_torus`,
`starvation_is_counting`, `gradient_signature_complete`, `mdl_is_pareto`,
`painleve_symmetry_exists`, `needle_and_haystack`,
`self_export_must_be_architected`, `a_self_exported_algorithm_exists`, and
`execution_not_expression`. Read those, the per-claim docstrings, and the three
sorrys — then decide how much this module is worth.

## Policy: the three sorrys are PERMANENT (HonestGaps.lean idiom)

Typed `sorry`, not `axiom`, so they stay visible in `.sorry-db` and land in the
`permanent` bucket. Tagged `extractable-fraction` / `permanent-by-design` /
`DO NOT DISCHARGE`.

CANDOR, per the s646 convention: each literal Prop below is provable with a
degenerate witness, named explicitly in its docstring. The typed vocabulary
cannot express "what a network knows", "architected transparency", or "ought to
be deployed"; any Prop written in it is either provable or refutable. The
admissions live in the prose and in the paper; the sorrys are their visible
markers. Discharging one with its named degenerate witness would remove the
marker without closing anything.
-/

namespace PhysProof.Metatheory.TegmarkIPAM

open PhysProof.Interpretability
open PhysProof.Awareness
open PhysProof.Awareness.AlphabetRelativity
open Matrix

/-! ## The twenty-five claims and the seven verdicts -/

/-- Claims drawn from the lecture, in order of presentation. Each carries no
    payload; the content is the constructor docstring and the corresponding
    exhibit below. Timestamps refer to the IPAM recording (YouTube
    nRrt7AczYV4). -/
inductive TegmarkClaim
  /-- C1 (2:32–4:37, 10:49): modular addition on 59 abstract symbols is learned
      as a circle; adding angles gives associativity and commutativity "for free". -/
  | modularAdditionIsACircle
  /-- C2 (5:08–7:16): the decoder-lr × weight-decay phase diagram has a
      Goldilocks zone (comprehension, grokking) between memorization and
      confusion; "a little starvation incentivizes elegance". -/
  | phaseDiagramHasAGoldilocksZone
  /-- C3 (7:16–8:17): the description length of the relation predicts how many
      training bits are needed before generalization. -/
  | descriptionLengthPredictsTheEurekaPoint
  /-- C4 (8:17–9:18): the linear representation hypothesis is false in general;
      days of the week and months are represented on circles. -/
  | notAllFeaturesAreLinear
  /-- C5 (9:18–10:18): numbers 0–99 are represented on a helix, carrying both
      magnitude and base-10 residues. -/
  | numbersLiveOnAHelix
  /-- C6 (10:18–12:26): family trees embed as cones, and the same embedding
      appears in weights, in-context learning and feed-forward nets. -/
  | familyTreesEmbedAsCones
  /-- C7 (12:26–14:33): a Lie-generator PDE loss rediscovers the Gullstrand–
      Painlevé form of Schwarzschild "in an hour, not 17 years". -/
  | hiddenSymmetryRediscovered
  /-- C8 (14:33–17:38): brain-inspired modular training (distance-weighted L1)
      makes the learned structure manifest — three redundant clocks, a parity
      neuron for S₄. -/
  | modularTrainingRevealsStructure
  /-- C9 (17:38–21:49): sparse-autoencoder features form crystals
      (parallelograms, trapezoids) and lobes; capital-of is a direction. -/
  | conceptsFormCrystalsAndLobes
  /-- C10 (21:49–24:57): latent spaces carry types — boolean pairs, integer
      lattices, floats, a literal world map, a true/false plane. -/
  | latentSpacesHaveTypes
  /-- C11 (24:57–26:29): the summary thesis — geometry and symmetry emerge
      because they let a network implement simpler algorithms with fewer
      resources, and their formation coincides with generalization. -/
  | generalizationFromStarvation
  /-- C12 (26:29–29:07): a learned algorithm (binary addition) can be distilled
      from an RNN into Python with no human intervention (MIPS). -/
  | algorithmsCanBeDistilledToCode
  /-- C13 (28:36–29:07): "I do not see any path to scaling this" — interpretability
      of frontier systems will arrive too little, too late. -/
  | interpretabilityWillNotScale
  /-- C14 (31:16–33:23): a black-box fit reveals modularity through algebraic
      identities among its gradient components. -/
  | modularityHasAGradientSignature
  /-- C15 (34:30–36:01): plotting inaccuracy against description length, the
      useful formulas sit at convex corners of the Pareto frontier. -/
  | simplicityIsAScalarization
  /-- C16 (30:10, 36:01): AI Feynman rediscovers all 100 Feynman Lectures
      equations, and Kepler's ellipse in an hour. -/
  | aiFeynmanRediscoversPhysics
  /-- C17 (37:03–38:05): the fraction of its knowledge a network can export
      rises with intelligence — a cat exports nothing, a human a great deal. -/
  | extractableFractionRisesWithIntelligence
  /-- C18 (37:03): the y-axis of that plot — what the network knows — is a
      measurable quantity. -/
  | extractableDenominatorIsMeasurable
  /-- C19 (38:05–38:36): the Asymptotic Internal Transparency Conjecture — it is
      possible to architect AI so that, as it gets smarter, the extractable
      fraction tends to one. -/
  | asymptoticInternalTransparency
  /-- C20 (40:10–41:14): formal autoverification rose from 68 % to 96 % in two
      years; Lean vericoding reached 95 % with a better harness. -/
  | autoverificationNearsSaturation
  /-- C21 (42:14–42:45): discovering a proof is a search problem; verifying it
      is easy — the needle and the haystack. -/
  | verificationIsEasierThanSearch
  /-- C22 (42:45–43:15): the only things one must trust are the statement of
      the spec and the 300-line proof checker. -/
  | trustOnlyTheSpecAndTheChecker
  /-- C23 (43:00): the untrusted AI can be left in an air-gapped room. -/
  | untrustedAiCanBeAirGapped
  /-- C24 (43:46–46:26): verified tools are arriving — VeriLib, a verified gzip
      round-trip, Signal's elliptic-curve package. -/
  | verifiedToolsAreArriving
  /-- C25 (46:26–51:39): let networks learn and vericode; deploy the verified
      tool, not the network. -/
  | deployTheToolNotTheMind
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The seven dispositions this framework can take toward a claim. -/
inductive TegmarkVerdict
  /-- A genuine in-house Lean theorem establishes the mathematics the claim rests on. -/
  | provenInHouse
  /-- An in-house theorem captures the mechanism at toy grade; the empirical
      claim about networks is not what was proved. -/
  | partialAnalogy
  /-- A `Validation/` Measurement anchors it against a published exact count. -/
  | empiricallyAnchored
  /-- PhysProof already runs this discipline on its own corpus, and reports the number. -/
  | selfApplied
  /-- The numbers are real, but recomputing what they are numbers OF corrects the claim. -/
  | correctedInHouse
  /-- Genuinely open; recorded as a permanent honest-gap sorry. -/
  | permanentGap
  /-- Cited, not formalized: an empirical, policy or engineering claim this repository does not adjudicate. -/
  | outOfScope
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The register-sort. TAUTOLOGY OF CONSTRUCTION: this `def` is the audit's
    content-free skeleton; the weight is in the exhibit docstrings, the nine
    bridge theorems, and the three permanent sorrys. -/
def classifyTegmarkClaim : TegmarkClaim → TegmarkVerdict
  | .modularAdditionIsACircle                => .provenInHouse
  | .phaseDiagramHasAGoldilocksZone          => .partialAnalogy
  | .descriptionLengthPredictsTheEurekaPoint => .provenInHouse
  | .notAllFeaturesAreLinear                 => .empiricallyAnchored
  | .numbersLiveOnAHelix                     => .provenInHouse
  | .familyTreesEmbedAsCones                 => .outOfScope
  | .hiddenSymmetryRediscovered              => .provenInHouse
  | .modularTrainingRevealsStructure         => .outOfScope
  | .conceptsFormCrystalsAndLobes            => .outOfScope
  | .latentSpacesHaveTypes                   => .outOfScope
  | .generalizationFromStarvation            => .partialAnalogy
  | .algorithmsCanBeDistilledToCode          => .empiricallyAnchored
  | .interpretabilityWillNotScale            => .outOfScope
  | .modularityHasAGradientSignature         => .provenInHouse
  | .simplicityIsAScalarization              => .provenInHouse
  | .aiFeynmanRediscoversPhysics             => .empiricallyAnchored
  | .extractableFractionRisesWithIntelligence => .selfApplied
  | .extractableDenominatorIsMeasurable      => .permanentGap
  | .asymptoticInternalTransparency          => .permanentGap
  | .autoverificationNearsSaturation         => .correctedInHouse
  | .verificationIsEasierThanSearch          => .provenInHouse
  | .trustOnlyTheSpecAndTheChecker           => .correctedInHouse
  | .untrustedAiCanBeAirGapped               => .outOfScope
  | .verifiedToolsAreArriving                => .outOfScope
  | .deployTheToolNotTheMind                 => .permanentGap

/-! ## The exhibits — one per claim, each a `rfl`, each carrying its citation -/

/-- **C1 — modular addition is a circle → proven in house.**
    Tegmark (3:34–4:37): "boom, a circle shows up … exactly when the test loss
    crashes"; (10:49) "you embed them in a circle and you implement modular
    addition as adding the angles … and you get associativity and transitivity
    for free". The circle is the additive character `ZMod.toCircle`:
    `clock_hom` says adding residues multiplies unit complex numbers (rotation),
    `clock_faithful` says distinct residues get distinct angles. Bridge:
    `clock_is_a_character`. -/
theorem modularAdditionIsACircle_verdict :
    classifyTegmarkClaim .modularAdditionIsACircle = .provenInHouse := rfl

/-- **C2 — the Goldilocks zone → partial analogy.**
    Tegmark (5:08–7:16): decoder too dumb → confusion, too smart → memorization,
    in between "a goldilocks zone where it's just smart enough". The counting
    shadow is `Interpretability.goldilocks_window`: the capacity band
    `[circleBits n, tableBits n)` in which the clock fits and the lookup table
    does not is nonempty for every `n ≥ 2`. That is a statement about
    description lengths, not about gradient descent — hence partial analogy,
    not proof. -/
theorem phaseDiagramHasAGoldilocksZone_verdict :
    classifyTegmarkClaim .phaseDiagramHasAGoldilocksZone = .partialAnalogy := rfl

/-- **C3 — description length predicts the Eureka point → proven in house.**
    Tegmark (7:47–8:17), slide table of description lengths (n², n(n+1)/2,
    n log₂ k, log₂ n!, …): "you would expect that you kind of need to train on
    that many bits". `Interpretability.identification_lower_bound` is the
    pigeonhole content: a learner identifying every one of N hypotheses from
    k bits needs 2^k ≥ N; `revealedFraction_tendsto_one` is GenEFT's Eq. (3).
    Bridge: `starvation_is_counting`. -/
theorem descriptionLengthPredictsTheEurekaPoint_verdict :
    classifyTegmarkClaim .descriptionLengthPredictsTheEurekaPoint = .provenInHouse := rfl

/-- **C4 — not all features are linear → empirically anchored.**
    Tegmark (8:17–9:18): "turns out we found it's false … days of the week and
    months of the year are both represented on circles". Engels et al. (ICLR
    2025) Table 1 gives exact task counts (Llama 3 8B: 143 of 144 months, 29 of
    49 weekdays), recorded as Measurements in `Validation/VericodingTest.lean`. -/
theorem notAllFeaturesAreLinear_verdict :
    classifyTegmarkClaim .notAllFeaturesAreLinear = .empiricallyAnchored := rfl

/-- **C5 — numbers live on a helix → proven in house.**
    Tegmark (9:18–10:18): magnitude "embedded already as a z-axis of the helix"
    plus "this circle for modular arithmetic base 10. So you get a helix".
    Kantamneni & Tegmark use periods 2, 5, 10, 100. Why not a torus of circles?
    `Interpretability.circles_forget_magnitude_general`: every finite family
    of clocks kills the product of its periods, so no torus is injective on ℕ;
    the linear coordinate restores injectivity (`helix_injective`). Bridge:
    `helix_not_torus`. -/
theorem numbersLiveOnAHelix_verdict :
    classifyTegmarkClaim .numbersLiveOnAHelix = .provenInHouse := rfl

/-- **C6 — family trees as cones, universally → out of scope.**
    Tegmark (10:18–12:26). Baek, Li & Tegmark (arXiv:2410.08255v1) report the
    cone embedding of the Kennedy tree across 10²–10⁹ parameters. Cited; the
    universality claim is an empirical stitching result this repository does
    not adjudicate. -/
theorem familyTreesEmbedAsCones_verdict :
    classifyTegmarkClaim .familyTreesEmbedAsCones = .outOfScope := rfl

/-- **C7 — a hidden symmetry rediscovered → proven in house.**
    Tegmark (13:28–14:33): Schwarzschild 1915, "you're going to die at the
    short radius"; Gullstrand & Painlevé, seventeen years later, a chart with
    "translational symmetry in space except at the origin"; the PDE loss found
    it "in about an hour". What is proved: the Gullstrand–Painlevé (T, r) block
    is the exact pullback of Schwarzschild's by the unimodular Jacobian of
    t = T − f(r), f' = √(2M/r)/(1 − 2M/r), and its T = const slice is
    Euclidean (`gp_pullback`, `gp_slice_flat`). Not proved, and not claimed:
    that any network finds it. Bridge: `painleve_symmetry_exists`. -/
theorem hiddenSymmetryRediscovered_verdict :
    classifyTegmarkClaim .hiddenSymmetryRediscovered = .provenInHouse := rfl

/-- **C8 — modular training reveals structure → out of scope.**
    Tegmark (14:33–17:38): BIMT (Liu, Gan & Tegmark 2023) — the modular-59
    network "rediscovered this clock algorithm … three times" with majority
    voting; a parity neuron for S₄. Cited; a training-method claim. -/
theorem modularTrainingRevealsStructure_verdict :
    classifyTegmarkClaim .modularTrainingRevealsStructure = .outOfScope := rfl

/-- **C9 — crystals and lobes → out of scope.**
    Tegmark (17:38–21:49): Li et al. (Entropy 27, 344 (2025)) — parallelograms
    and trapezoids after an LDA projection removes the word-length confounder;
    "capital of" is a direction, not a vector. Cited. The tree's own sparse-
    feature geometry lives in `InformationTheory/SparseSubframe.lean` and is not
    the same object. -/
theorem conceptsFormCrystalsAndLobes_verdict :
    classifyTegmarkClaim .conceptsFormCrystalsAndLobes = .outOfScope := rfl

/-- **C10 — latent types → out of scope.**
    Tegmark (21:49–24:57): boolean pairs (Michaud et al. 2024), integer
    lattices, floats, the Llama-2-70B world map (the slide says layer 25, the
    audio "layer 53", Gurnee & Tegmark's Fig. 1 layer 50), the true/false plane
    (Marks & Tegmark 2023). Cited, with the discrepancy recorded in the paper. -/
theorem latentSpacesHaveTypes_verdict :
    classifyTegmarkClaim .latentSpacesHaveTypes = .outOfScope := rfl

/-- **C11 — generalization from starvation → partial analogy.**
    Tegmark (24:57–26:29): geometry reflects structure in the data, its
    formation "coincides with generalization", and starvation comes from
    "overall resource limits or … competition for other demands". The counting
    model (`goldilocks_window`, `identification_lower_bound`,
    `revealedFraction_tendsto_one`) captures the resource half; the dynamics —
    that formation coincides with generalization — is not a theorem here. -/
theorem generalizationFromStarvation_verdict :
    classifyTegmarkClaim .generalizationFromStarvation = .partialAnalogy := rfl

/-- **C12 — algorithms distilled to code → empirically anchored.**
    Tegmark (27:00–29:07): the ripple adder rediscovered "exactly … about a
    100 simple algorithms. It was able to solve maybe about half of them".
    Michaud et al. (arXiv:2402.05110): 32 of 62 tasks, 13 unsolved by GPT-4,
    which solves 30. Exact counts are Measurements in
    `Validation/VericodingTest.lean`. -/
theorem algorithmsCanBeDistilledToCode_verdict :
    classifyTegmarkClaim .algorithmsCanBeDistilledToCode = .empiricallyAnchored := rfl

/-- **C13 — interpretability will not scale → out of scope.**
    Tegmark (28:36): "I do not see any path to scaling this to the sort of
    really massive systems we have other than like too little too late." An
    opinion about the field's trajectory; recorded, not adjudicated. -/
theorem interpretabilityWillNotScale_verdict :
    classifyTegmarkClaim .interpretabilityWillNotScale = .outOfScope := rfl

/-- **C14 — modularity has a gradient signature → proven in house.**
    Tegmark (31:47–33:23): "certain algebraic identities between its gradient
    components that reveal modularity … a telltale smoking gun". For the
    additive symmetry f(x, y) = F(x + y) the signature is ∂₁f = ∂₂f, and
    `Interpretability.separable_necessary` / `separable_sufficient` prove the
    test is sound AND complete on the plane; `compositional_gradient_parallel`
    is the chain-rule half of the general compositionality test. Bridge:
    `gradient_signature_complete`. -/
theorem modularityHasAGradientSignature_verdict :
    classifyTegmarkClaim .modularityHasAGradientSignature = .provenInHouse := rfl

/-- **C15 — convex corners → proven in house.**
    Tegmark (34:30–36:01): inaccuracy against complexity in bits, "we humans
    like things to be both accurate and simple … convex corners", the
    relativistic kinetic energy and mv²/2 as the two corners. Every minimizer
    of complexity + inaccuracy over a candidate set is Pareto-minimal, for
    every positive weighting (`mdl_minimizer_pareto`,
    `weighted_mdl_minimizer_pareto`); the Pareto frontier therefore contains
    every minimum-description-length solution. Bridge: `mdl_is_pareto`. -/
theorem simplicityIsAScalarization_verdict :
    classifyTegmarkClaim .simplicityIsAScalarization = .provenInHouse := rfl

/-- **C16 — AI Feynman rediscovers physics → empirically anchored.**
    Tegmark (36:01): "the 100 most famous formulas from the Feynman lectures …
    was able to rediscover all of them". Udrescu & Tegmark (Sci. Adv. 2020):
    100 of 100 (Eureqa 71), bonus 18 of 20 (Eureqa 3) — Measurements. The
    Kepler-from-Brahe example (30:10) appears in no paper; it stays in prose. -/
theorem aiFeynmanRediscoversPhysics_verdict :
    classifyTegmarkClaim .aiFeynmanRediscoversPhysics = .empiricallyAnchored := rfl

/-- **C17 — the extractable fraction rises with intelligence → self-applied.**
    Tegmark (37:03–38:05): "a cat … cannot code it up in Python. So 0 % … a
    human can export quite a bit". The y-axis has a proxy on this repository:
    the share of attempted exports the honest-count instrument accepts as
    genuine, 557 of 657 at commit 2a36cb2d5
    (`physproof_extractable_fraction`). It is not 1; the shortfall is exactly
    the honest-count buckets. -/
theorem extractableFractionRisesWithIntelligence_verdict :
    classifyTegmarkClaim .extractableFractionRisesWithIntelligence = .selfApplied := rfl

/-- **C18 — the denominator is measurable → permanent gap.**
    The plot's y-axis divides by what the network *knows*. No measurement of
    that quantity exists, here or in the literature we could find; our proxy
    counts attempted exports only. Permanent sorry
    `extractable_denominator_unmeasurable`. -/
theorem extractableDenominatorIsMeasurable_verdict :
    classifyTegmarkClaim .extractableDenominatorIsMeasurable = .permanentGap := rfl

/-- **C19 — the Asymptotic Internal Transparency Conjecture → permanent gap.**
    Tegmark (38:05–38:36), slide "AITC: f → 1": "it's possible to architect it
    in such a way that it has asymptotically as much internal transparency as it
    needs to be able to export everything". An external conjecture, not ours to
    close; what we can say is that the clause "architect it" is necessary,
    because unrestricted export-equivalence is undecidable
    (`self_export_must_be_architected`). Permanent sorry
    `asymptotic_internal_transparency_open`. -/
theorem asymptoticInternalTransparency_verdict :
    classifyTegmarkClaim .asymptoticInternalTransparency = .permanentGap := rfl

/-- **C20 — 68 % → 96 %, 95 % → corrected in house.**
    Tegmark (40:10–41:14). The numbers are real and their denominators are
    named in `Validation/VericodingTest.lean`: 68 % is Claude 3 Opus on
    DafnyBench's 782 programs (2024); 96 % is the model union of nine LLMs on
    the same benchmark (Bursuc et al. 2025); 95.0 % is Yao (2026) on a
    423-specification Lean subset at K = 50 calls, against a 24.6 % single-call
    baseline — not 95 % of the benchmark's 7,141 Lean tasks. -/
theorem autoverificationNearsSaturation_verdict :
    classifyTegmarkClaim .autoverificationNearsSaturation = .correctedInHouse := rfl

/-- **C21 — verification is easy, search is hard → proven in house.**
    Tegmark (42:14–42:45): "much harder to find a needle in a haystack than to
    verify that it's a needle once you found it". Mathlib: checking a step-
    bounded certificate is primitive recursive (`primrec_evaln`), deciding
    whether one exists is the halting problem (`halting_problem`), and the two
    are about the same object (`certificate_iff_halts`). Bridge:
    `needle_and_haystack`. -/
theorem verificationIsEasierThanSearch_verdict :
    classifyTegmarkClaim .verificationIsEasierThanSearch = .provenInHouse := rfl

/-- **C22 — trust only the spec and the checker → corrected in house.**
    Tegmark (42:45–43:15): "the only thing you have to understand is the
    statement of the theorem or the spec and the 300 line little proof
    checker". The checker half is certified (C21). The spec half is not, and
    is measurable: 123 of this repository's 680 kernel-accepted closures
    (≈18 %) do not establish their intended claim by the honest-count
    instrument; the vericoding benchmark's own audit of successful outputs
    found ≈24 % defective specs. And the checker is not 300 lines: that figure
    is Metamath's verifier, Lean's kernel is thousands of lines, Lean4Lean is
    the external check. -/
theorem trustOnlyTheSpecAndTheChecker_verdict :
    classifyTegmarkClaim .trustOnlyTheSpecAndTheChecker = .correctedInHouse := rfl

/-- **C23 — air-gap the untrusted AI → out of scope.** A deployment policy;
    nothing here adjudicates it. -/
theorem untrustedAiCanBeAirGapped_verdict :
    classifyTegmarkClaim .untrustedAiCanBeAirGapped = .outOfScope := rfl

/-- **C24 — verified tools are arriving → out of scope.**
    Tegmark (43:46–46:26): VeriLib (named only on the slides), Kim Morrison's
    lean-zip round-trip (the slide's node reads 773), Signal's elliptic-curve
    package. The projects are real and cited in the paper; "one week", "five
    months" and "about 30 people" have no written source and stay in prose. -/
theorem verifiedToolsAreArriving_verdict :
    classifyTegmarkClaim .verifiedToolsAreArriving = .outOfScope := rfl

/-- **C25 — deploy the tool, not the mind → permanent gap.**
    Tegmark (46:26–51:39): "let's use neural networks to learn all the
    algorithms … and then tell those neural networks to vericode them into
    trustworthy tools". A recommendation about what ought to be deployed; a
    verification fact does not fix a deployment norm. This is the is→ought gap
    arriving again — `HonestGaps.is_implies_ought_gap`,
    `TaoICM.values_codification_meets_is_ought`. Permanent sorry
    `deploy_tools_not_minds_is_ought`. The "a program is a point in a
    continuous space" half of the same act has an in-house echo in
    `Targets/ItFromBitUAT.lean` (every continuous observable is the uniform
    limit of finite bit packages), cited in the paper, not claimed here. -/
theorem deployTheToolNotTheMind_verdict :
    classifyTegmarkClaim .deployTheToolNotTheMind = .permanentGap := rfl

/-! ## The bridges whose bodies are real proofs (imported by reuse) -/

/-- **Bridge C1.** Modular addition IS a circle: `ZMod.toCircle` is an
    injective additive-to-multiplicative character, so residues add by
    rotation. Body: `Interpretability.clock_hom` and `clock_faithful`. -/
theorem clock_is_a_character (n : ℕ) [NeZero n] :
    (∀ a b : ZMod n, ZMod.toCircle (a + b) = ZMod.toCircle a * ZMod.toCircle b) ∧
      Function.Injective (ZMod.toCircle : ZMod n → Circle) :=
  ⟨clock_hom n, clock_faithful n⟩

/-- **Bridge C5.** A torus of finitely many clocks kills the product of its
    periods, while the helix (line × circles) is injective on ℕ. Body:
    `circles_forget_magnitude_general` and `helix_injective`. -/
theorem helix_not_torus {m : ℕ} (T : Fin m → ℕ) :
    (∀ i : Fin m, ((∏ j, T j : ℕ) : ZMod (T i)) = 0) ∧ Function.Injective (helix T) :=
  ⟨fun i => circles_forget_magnitude_general T i, helix_injective T⟩

/-- **Bridge C3.** Identifying every one of N hypotheses from k bits needs
    2^k ≥ N. Body: `identification_lower_bound`. -/
theorem starvation_is_counting {H : Type} [Fintype H] (k : ℕ)
    (learn : (Fin k → Bool) → H) (hs : Function.Surjective learn) :
    Fintype.card H ≤ 2 ^ k :=
  identification_lower_bound k learn hs

/-- **Bridge C14.** The additive-symmetry gradient test is complete: if the
    (1, −1)-directional derivative of a differentiable f vanishes everywhere,
    f factors through x + y. Body: `separable_sufficient`. -/
theorem gradient_signature_complete (f : ℝ × ℝ → ℝ) (hf : Differentiable ℝ f)
    (h : ∀ p, fderiv ℝ f p (1, -1) = 0) :
    ∃ F : ℝ → ℝ, ∀ x y, f (x, y) = F (x + y) :=
  separable_sufficient f hf h

/-- **Bridge C15.** Every minimum-description-length minimizer is Pareto-
    minimal in the (complexity, inaccuracy) order. Body: `mdl_minimizer_pareto`. -/
theorem mdl_is_pareto (S : Set (ℝ × ℝ)) (x : ℝ × ℝ) (h : MinimalFor (· ∈ S) mdl x) :
    Minimal (· ∈ S) x :=
  mdl_minimizer_pareto S x h

/-- **Bridge C7.** The Gullstrand–Painlevé (T, r) block is the exact pullback
    of Schwarzschild's, and its constant-T slice is Euclidean. Body:
    `gp_pullback` and `gp_slice_flat`. -/
theorem painleve_symmetry_exists (M r : ℝ) (hM : 0 < M) (hr : 2 * M < r) :
    (gpJacobian M r)ᵀ * schwarzschildTR M r * gpJacobian M r = gpTR M r ∧
      gpTR M r 1 1 = 1 :=
  ⟨gp_pullback M r hM hr, gp_slice_flat M r⟩

/-- **Bridge C21.** Checking a step-bounded certificate is computable; deciding
    whether any exists is not. Body: `verification_asymmetry`. -/
theorem needle_and_haystack :
    Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ =>
        Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2) ∧
      ∀ n, ¬ ComputablePred (fun c : Nat.Partrec.Code => (Nat.Partrec.Code.eval c n).Dom) :=
  verification_asymmetry

/-- **Bridge C19 (the necessary clause).** Whether an exported program computes
    the same function as a fixed network is undecidable, so self-export cannot
    be self-verified uniformly — transparency must be architected. Body:
    `export_equivalence_undecidable` (Rice). -/
theorem self_export_must_be_architected (c₀ : Nat.Partrec.Code)
    (hne : ∃ c, Nat.Partrec.Code.eval c ≠ Nat.Partrec.Code.eval c₀) :
    ¬ ComputablePred (fun c : Nat.Partrec.Code =>
        Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c₀) :=
  export_equivalence_undecidable c₀ hne

/-- **Bridge C25 (the existence proof the fifth act asks for).** A physics
    algorithm — gap detection on a finite spectrum — already exists in this tree
    as a 102-instruction Brainfuck program with a kernel-checked correctness
    theorem: the vericoded tool, not the network, is what is deployed. Body:
    `PhysProof.it_from_bit` (axiom closure: the standard three, s787). -/
theorem a_self_exported_algorithm_exists :
    ∀ (spec : FiniteSpectrum) (fuel : Nat),
      (encodeUnary spec).length * 25 + 1200 ≤ fuel →
        ((∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
          bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1]) :=
  fun spec fuel hfuel => PhysProof.it_from_bit spec fuel hfuel

/-- **Bridge (A1 reading).** Self-export in the AWARENESS sense is execution,
    not expression: two systems agreeing on substrate, alphabet, encoder,
    target, classifier and benchmark, differing only in the interpreter, split
    on `IsAware`. The lecture's "export into code" is the interpreter half.
    Body: `AlphabetRelativity.isAware_not_determined_by_expressive_data`. -/
theorem execution_not_expression :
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

/-- All twenty-five claims, in lecture order. -/
def allTegmarkClaims : List TegmarkClaim :=
  [ .modularAdditionIsACircle
  , .phaseDiagramHasAGoldilocksZone
  , .descriptionLengthPredictsTheEurekaPoint
  , .notAllFeaturesAreLinear
  , .numbersLiveOnAHelix
  , .familyTreesEmbedAsCones
  , .hiddenSymmetryRediscovered
  , .modularTrainingRevealsStructure
  , .conceptsFormCrystalsAndLobes
  , .latentSpacesHaveTypes
  , .generalizationFromStarvation
  , .algorithmsCanBeDistilledToCode
  , .interpretabilityWillNotScale
  , .modularityHasAGradientSignature
  , .simplicityIsAScalarization
  , .aiFeynmanRediscoversPhysics
  , .extractableFractionRisesWithIntelligence
  , .extractableDenominatorIsMeasurable
  , .asymptoticInternalTransparency
  , .autoverificationNearsSaturation
  , .verificationIsEasierThanSearch
  , .trustOnlyTheSpecAndTheChecker
  , .untrustedAiCanBeAirGapped
  , .verifiedToolsAreArriving
  , .deployTheToolNotTheMind ]

/-- **The register-sort audit.** 7 provenInHouse · 2 partialAnalogy ·
    3 empiricallyAnchored · 1 selfApplied · 2 correctedInHouse ·
    3 permanentGap · 7 outOfScope, closed by `decide` (kernel, no
    `native_decide`). -/
theorem tegmark_claims_audit :
    (allTegmarkClaims.filter (fun c => classifyTegmarkClaim c == .provenInHouse)).length = 7 ∧
    (allTegmarkClaims.filter (fun c => classifyTegmarkClaim c == .partialAnalogy)).length = 2 ∧
    (allTegmarkClaims.filter (fun c => classifyTegmarkClaim c == .empiricallyAnchored)).length = 3 ∧
    (allTegmarkClaims.filter (fun c => classifyTegmarkClaim c == .selfApplied)).length = 1 ∧
    (allTegmarkClaims.filter (fun c => classifyTegmarkClaim c == .correctedInHouse)).length = 2 ∧
    (allTegmarkClaims.filter (fun c => classifyTegmarkClaim c == .permanentGap)).length = 3 ∧
    (allTegmarkClaims.filter (fun c => classifyTegmarkClaim c == .outOfScope)).length = 7 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-! ## The three permanent honest-gap sorrys (HonestGaps.lean idiom)

**They are three faces of one shortfall: the lecture's y-axis.** The extractable
fraction divides exported knowledge by known knowledge; the conjecture says the
quotient tends to one; the deployment advice says act on the quotient. The
denominator is unmeasured (C18), the limit is an external conjecture whose
"architect it" clause is necessary by Rice's theorem (C19), and the step from
the quotient to a deployment norm is an is→ought step (C25).

**CANDOR (stated once, repeated per theorem).** All three literal Props are TRUE
and provable with degenerate witnesses named in their docstrings. The typed
vocabulary cannot express "what a network knows", "architected transparency" or
"ought to be deployed". Each `sorry` is the permanent symbolic marker of the
intended claim being open, not of the literal one. -/

/-- **Gap 1 — the denominator of the extractable fraction is unmeasured.
    PERMANENT honest-gap sorry.**

    Tegmark (37:03): "the fraction of its learned knowledge and algorithms that
    it can export into Python or Lean". The numerator is countable (exports
    attempted, exports accepted — 557 of 657 here). The denominator, what the
    network knows, has no measurement: any proxy that counts only attempted
    exports is blind to knowledge never attempted.

    The shape: two "knowledge" predicates that agree on everything attempted
    can still differ, so the attempted-export proxy does not determine the
    fraction.

    CANDOR: the literal Prop closes with `known₁ := attempted` and
    `known₂ := fun _ => True`, which differ at the unattempted element the
    hypothesis supplies. What the vocabulary cannot express is *knowledge* — a
    property of the network, not a predicate definable from its exports. The
    admission lives in this prose; the `sorry` is its marker.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem extractable_denominator_unmeasurable :
    ∀ (Knowledge : Type) (attempted : Knowledge → Prop),
      (∃ k, ¬ attempted k) →
      -- Weak shadow: "what the network knows" is not formalizable here
      -- (see CANDOR in the docstring — the Prop closes degenerately).
      ∃ (known₁ known₂ : Knowledge → Prop),
        (∀ k, attempted k → (known₁ k ↔ known₂ k)) ∧ known₁ ≠ known₂ := by
  sorry
  -- HONEST_OPEN_GAP (extractable-fraction). Permanent sorry. Do not discharge.
  -- 37:03: the y-axis divides by what the network knows; nothing measures that.
  -- REFERENCE: Tegmark, IPAM Foundations of Interpretability lecture, 2026-09-01,
  -- 37:03–38:05 (YouTube nRrt7AczYV4); Validation/VericodingTest.lean records the proxy.
  -- NOTE: literal Prop provable with degenerate witnesses; the sorry is
  -- symbolic — see the docstring CANDOR.

/-- **Gap 2 — the Asymptotic Internal Transparency Conjecture. PERMANENT
    honest-gap sorry.**

    Tegmark (38:05–38:36), slide "Asymptotic Internal Transparency Conjecture
    (AITC): f → 1": "it's possible to architect it in such a way that it has
    asymptotically as much internal transparency as it needs to be able to
    export everything that it understands".

    The shape: for any bounded extractable-fraction curve there is an
    architected curve above it tending to one. The conjecture is external and
    empirical; what this module adds is that "architect" is a necessary
    clause, because unrestricted export-equivalence is undecidable
    (`self_export_must_be_architected`).

    CANDOR: the literal Prop closes with `architected := fun _ => 1`. What the
    vocabulary cannot express is that the architected curve is realised by any
    actual system. The admission lives in this prose; the `sorry` is its marker.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem asymptotic_internal_transparency_open :
    ∀ (extractable : ℝ → ℝ), (∀ x, 0 ≤ extractable x ∧ extractable x ≤ 1) →
      -- Weak shadow: "architected transparency" is not formalizable here
      -- (see CANDOR in the docstring — the Prop closes degenerately).
      ∃ (architected : ℝ → ℝ),
        (∀ x, extractable x ≤ architected x ∧ architected x ≤ 1) ∧
        Filter.Tendsto architected Filter.atTop (nhds 1) := by
  sorry
  -- HONEST_OPEN_GAP (extractable-fraction). Permanent sorry. Do not discharge.
  -- 38:05: an external conjecture; not ours to close.
  -- REFERENCE: Tegmark, IPAM Foundations of Interpretability lecture, 2026-09-01,
  -- 38:05–38:36 and the AITC slide (YouTube nRrt7AczYV4).
  -- NOTE: literal Prop provable with degenerate witnesses; the sorry is
  -- symbolic — see the docstring CANDOR.

/-- **Gap 3 — deploy the tool, not the mind, is an is→ought step. PERMANENT
    honest-gap sorry.**

    Tegmark (48:29–51:39): "we don't really lose much at all by deploying these
    tools built by the AI instead of deploying the AI itself … let's use neural
    networks to learn … and then tell those neural networks to vericode them
    into trustworthy tools."

    The shape: a verification fact separating two artefacts is consistent with
    both deployment norms — the one that deploys the verified artefact and the
    one that does not — so the fact does not fix the norm. Same gap as
    `HonestGaps.is_implies_ought_gap` and
    `TaoICM.values_codification_meets_is_ought`, reached from vericoding.

    CANDOR: the literal Prop closes with `shouldDeploy := (· = a₀)` and
    `shouldDeploy' := (· = a₁)`. What the vocabulary cannot express is *ought*.
    The admission lives in this prose; the `sorry` is its marker.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem deploy_tools_not_minds_is_ought :
    ∀ (Artifact : Type) (a₀ a₁ : Artifact), a₀ ≠ a₁ →
      ∀ (verified : Artifact → Prop), verified a₀ → ¬ verified a₁ →
      -- Weak shadow: "ought to be deployed" is not formalizable here
      -- (see CANDOR in the docstring — the Prop closes degenerately).
      ∃ (shouldDeploy shouldDeploy' : Artifact → Prop),
        (shouldDeploy a₀ ∧ ¬ shouldDeploy a₁) ∧
        (shouldDeploy' a₁ ∧ ¬ shouldDeploy' a₀) := by
  sorry
  -- HONEST_OPEN_GAP (extractable-fraction). Permanent sorry. Do not discharge.
  -- 48:29: a deployment norm is not fixed by a verification fact.
  -- REFERENCE: Tegmark, IPAM Foundations of Interpretability lecture, 2026-09-01,
  -- 46:26–51:39 (YouTube nRrt7AczYV4); HonestGaps.is_implies_ought_gap.
  -- NOTE: literal Prop provable with degenerate witnesses; the sorry is
  -- symbolic — see the docstring CANDOR.

/-- The three permanent gaps, by name — kept in lockstep with the classifier by
    the inline test below. -/
def tegmarkPermanentGaps : List String :=
  [ "extractable_denominator_unmeasurable"      -- C18 (the y-axis has no denominator)
  , "asymptotic_internal_transparency_open"     -- C19 (AITC: f → 1)
  , "deploy_tools_not_minds_is_ought" ]         -- C25 (is → ought, again)

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifyTegmarkClaim)
#check (tegmark_claims_audit)
#check (clock_is_a_character)
#check (helix_not_torus)
#check (starvation_is_counting)
#check (gradient_signature_complete)
#check (mdl_is_pareto)
#check (painleve_symmetry_exists)
#check (needle_and_haystack)
#check (self_export_must_be_architected)
#check (a_self_exported_algorithm_exists)
#check (execution_not_expression)
#check PhysProof.it_from_bit

/-- Regression: the classifier is total on all twenty-five claims. -/
example : ∀ c : TegmarkClaim, ∃ v : TegmarkVerdict, classifyTegmarkClaim c = v :=
  fun c => ⟨classifyTegmarkClaim c, rfl⟩

/-- Regression: all twenty-five claims are registered. -/
example : allTegmarkClaims.length = 25 := rfl

/-- Regression: the permanent-gap count matches the recorded gap list — the
    classifier and the sorry inventory cannot drift apart silently. -/
example :
    (allTegmarkClaims.filter (fun c => classifyTegmarkClaim c == .permanentGap)).length =
      tegmarkPermanentGaps.length := by decide

/-- Regression: the seven verdict counts sum to twenty-five. -/
example : 7 + 2 + 3 + 1 + 2 + 3 + 7 = 25 := by decide

/-- Regression: exactly ten claims have machine-checkable standing here
    (seven theorems plus three measurements). -/
example :
    (allTegmarkClaims.filter (fun c =>
      (classifyTegmarkClaim c == .provenInHouse) ||
      (classifyTegmarkClaim c == .empiricallyAnchored))).length = 10 := by decide

-- If TegmarkClaim gains a 26th constructor, `classifyTegmarkClaim` will not
-- typecheck until a 26th arm is added — a deliberate regression fence.

end PhysProof.Metatheory.TegmarkIPAM

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (applied ONLY to the sorry-free declarations; the three permanent
--  sorrys are deliberately UNguarded)
namespace PhysProof.Metatheory.TegmarkIPAM
assert_no_sorry classifyTegmarkClaim
assert_no_sorry tegmark_claims_audit
assert_no_sorry clock_is_a_character
assert_no_sorry helix_not_torus
assert_no_sorry starvation_is_counting
assert_no_sorry gradient_signature_complete
assert_no_sorry mdl_is_pareto
assert_no_sorry painleve_symmetry_exists
assert_no_sorry needle_and_haystack
assert_no_sorry self_export_must_be_architected
assert_no_sorry a_self_exported_algorithm_exists
assert_no_sorry execution_not_expression
assert_pure_kernel classifyTegmarkClaim
assert_pure_kernel tegmark_claims_audit
assert_pure_kernel clock_is_a_character
assert_pure_kernel helix_not_torus
assert_pure_kernel starvation_is_counting
assert_pure_kernel gradient_signature_complete
assert_pure_kernel mdl_is_pareto
assert_pure_kernel painleve_symmetry_exists
assert_pure_kernel needle_and_haystack
assert_pure_kernel self_export_must_be_architected
assert_pure_kernel a_self_exported_algorithm_exists
assert_pure_kernel execution_not_expression
end PhysProof.Metatheory.TegmarkIPAM
-- ============================================================
