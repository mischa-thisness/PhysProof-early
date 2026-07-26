/- @dashboard
id: tao_icm_compiled
label: Tao ICM 2026 (Proof Indigestion, compiled)
phase: 10
difficulty: medium
blocks:
blockedBy: proof_pipeline, goodhart_divergence, exposition_channel, honest_gaps, shannon_entropy, cross_entropy_kl
witness_level: intended
domain: metamathematics
desc: Terence Tao's ICM 2026 public lecture "Mathematics in the age of AI" (2026-07-24) compiled into a machine-checkable register-sort of sixteen claims across five verdicts. Distribution 9 provenInHouse / 1 partialAnalogy / 1 empiricallyAnchored / 2 selfApplied / 3 permanentGap. The nine proved claims are backed by genuine theorems in Foundations/ProofEconomy/ (min-cut for a chain, saturation, unbounded backlog, bottleneck migration, Goodhart decoupling and immunity, no-faithful-proxy, and the exposition-channel results) and are restated here as typechecking examples. The headline structural finding is the CONDITIONAL/UNCONDITIONAL pair: Tao's Working Hypothesis supplies the ANTECEDENT of the indigestion argument, never the implication — the pipeline theorems hold whether or not AI capability advances.
relevance: The lecture is a metamathematical argument about how the mathematical community should respond to AI, delivered as a conditional analysis. Compiling it separates the parts that are theorems (most of the network argument) from the parts that are empirical (the First Proof data), the parts that are self-applications (PhysProof is itself an instance of the phenomenon), and the three parts that leave mathematics entirely — which turn out to be the same is→ought step three times over, the gap Papers/in-verse-elephant §8 already declares permanently open.
diffRationale: Inductive TaoClaim (16) + Verdict (5) + total classifier + 16 rfl-exhibits + omnibus distribution by decide; CapabilitySpec structure with a partial-order strength relation and a non-totality witness; WorkingHypothesis as an eventually-exceeds predicate with a genuinely-uses-it conditional theorem beside its unconditional companion; three permanent honest-gap sorrys with CANDOR disclosure per the HonestGaps idiom. Zero axioms; three permanent sorrys by design.
ref: Tao, "Mathematics in the age of AI", ICM 2026 public lecture, 2026-07-24; Leiden Declaration on AI and Mathematics (2026-06-02); Abouzaid, Srivastava, Ward & Williams, First Proof Second Batch, arXiv:2606.18119; Thurston, Bull. AMS 30 (1994) 161–177; Goodhart (1975); Strathern (1997)
url: https://physproof.thisness.us/proof-indigestion
links:
  - Proof Indigestion, Compiled (paper) | https://physproof.thisness.us/proof-indigestion | paper
  - Tao, Mathematics in the age of AI (ICM 2026 slides) | https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf | paper
  - Leiden Declaration on Artificial Intelligence and Mathematics | https://leidendeclaration.ai/ | paper
  - First Proof Second Batch (arXiv:2606.18119) | https://arxiv.org/abs/2606.18119 | paper
  - The In-Verse Elephant, Compiled (the is→ought admission) | https://physproof.thisness.us/in-verse-elephant | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-26
-/

/- NARRATIVE
On 24 July 2026 Terence Tao gave the public lecture at the International
Congress of Mathematicians. The talk opens with the crisis in foundations
(~1900–1930) and argues that we are entering "a similarly turbulent period — a
crisis in the foundations of mathematical values and practices". It then does
something unusual: it sets the AI-capability question aside as an "orthogonal
complement", assumes a Working Hypothesis for the sake of argument, and spends
the rest of its time on the Goals and Values Question — what mathematics is
actually FOR.

This module compiles the lecture into a register-sort of sixteen claims across
five verdicts, in the idiom of `RevElephantTaxonomy`, `ChiangTest` and
`CompressionIntelligence`. As in those modules, the CLASSIFIER IS A TAUTOLOGY OF
CONSTRUCTION: `classifyTaoClaim` is *defined* to return these verdicts, so the
sixteen `rfl`-exhibits carry no surprise. The content is (a) the exhibit
docstrings, which cite slide numbers and concrete anchors, (b) the nine
`provenInHouse` claims, which are restated below as `example`s typechecking
against real theorems in `Foundations/ProofEconomy/`, and (c) the three
permanent `sorry`s.

THE HEADLINE FINDING is structural and not in the lecture. Tao is scrupulous
about his conditionality — "I am not asking you to want, believe, or accept that
this hypothesis is true — this will be a conditional analysis." Compiling the
argument shows that the conditionality is narrower than the framing suggests.
The Working Hypothesis is doing exactly one job: supplying the ANTECEDENT. That
a chain runs at its bottleneck, that accelerating a non-binding stage changes
nothing, that an over-fed stage backlogs without bound, that the binding
constraint migrates downstream as upstream capacity grows — none of these needs
any hypothesis about AI. They are theorems about series capacity. What the
Working Hypothesis asserts is that the generation rate is in fact rising; the
consequences then follow by mathematics that was already true. `indigestion_under_WH`
and `indigestion_unconditional` make this mechanical: the first genuinely uses
the hypothesis (to produce a time at which the stage is over-fed), the second
does not exist to use it at all.

The second finding is about the three places where the argument leaves
mathematics. Community acceptance "cannot be optimized purely by the authors and
their AI tools" (slide 38). The publication rule of thumb — publish only if the
authors can give a clear, correct, properly attributed expert talk (slide 48) —
has no decision procedure. And the codification of values that the historical
prologue holds out as the happy ending (slide 5) is not a codification of facts.
All three are the SAME STEP: a descriptive property (author effort, verification
status, an accurate description of practice) failing to determine a normative one
(accepted, publishable, endorsed). That is the is→ought gap, which
`Papers/in-verse-elephant/` §8 and `Metatheory/HonestGaps.lean` already declare
permanently open. This paper's three permanent sorrys are that gap wearing three
hats, and the uniformity of their shape is the point rather than an artifact.

Two claims are SELF-APPLIED, and both go against this project. Tao asks (slide
28) whether we could have "a verified proof of a major result that no human
understands enough to explain it". PhysProof is 682 machine-checked proofs that
no external expert has refereed. Tao recommends (slide 47) decreasing the
emphasis on generation and increasing it on digestion — exposition, publication,
canonicalization. PhysProof's own stage profile, recorded with sources in
`Validation/ProofEconomyTest.lean`, is the opposite shape: strong generation,
perfect verification, zero external digestion, zero canonicalization. The honest
verdict is that this repository is a worked instance of the phenomenon the
lecture warns about, not a counterexample to it.

One claim is EMPIRICALLY ANCHORED rather than proved: that AI exposition inverts
emphasis, lingering on the routine and hurrying past the hard step. The First
Proof second batch (arXiv:2606.18119, §1.3) records exactly this in its referee
reports. The *consequence* of that inversion — that it costs the reader strictly
more than saying nothing — is a theorem
(`ExpositionChannel.misleading_worse_than_flat`); the claim that AI systems
actually do it is evidence.

One claim is a PARTIAL ANALOGY with a named break: the historical prologue. The
1900–1930 crisis was resolved by writing down an explicit, standardized, and
descriptive foundation. A crisis of values cannot be resolved the same way, for
the reason given above. The analogy holds for the shape of the process — a
turbulent period ending in explicitness — and breaks at what is being made
explicit.
-/

/- PLAIN
A famous mathematician gave a public lecture arguing that if machines get good at proving things, the real bottleneck stops being **finding proofs** and becomes **digesting them** — checking, explaining, publishing, and eventually turning them into the version that goes in textbooks. This file sorts his sixteen main claims into five trays: proved here, partly-true-by-analogy, supported by data, true-of-us-uncomfortably, and honestly open. Nine land in the proved tray, and the surprise is that they did not need his "suppose AI gets good" assumption at all — a queue in front of a slow desk piles up whether or not the desk upstream speeds up; the assumption only says the upstream desk *is* speeding up. Two land in the uncomfortable tray, because this very project is an example of the problem: lots of machine-checked results, and nobody outside has read them. Three stay open, and they are all the same old crack — no list of facts, however complete, tells you what *ought* to be valued.
confidence: 87
breaks: the tray picture makes the sixteen claims look like independent items to be filed, but the nine proved ones are about an idealized model of the pipeline (no latency, no volunteer fatigue), and the classifier itself is defined to give these verdicts — the real content is in the citations and in the three that stay open.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="8" width="30" height="9" rx="1.5" stroke="var(--text2)"/>
  <rect x="6" y="20" width="30" height="9" rx="1.5" stroke="var(--text2)"/>
  <rect x="6" y="32" width="30" height="9" rx="1.5" stroke="var(--text2)"/>
  <path d="M36 12.5 L 50 12.5" stroke="var(--green)"/>
  <path d="M36 24.5 L 50 30" stroke="var(--amber)"/>
  <path d="M36 36.5 L 50 47" stroke="var(--red)" stroke-dasharray="2.5 2"/>
  <polyline points="52,6 52,19 70,19 70,6" stroke="var(--green)" stroke-width="2"/>
  <polyline points="52,24 52,37 70,37 70,24" stroke="var(--amber)"/>
  <polyline points="52,42 52,55 70,55 70,42" stroke="var(--red)"/>
  <text x="55" y="15.5" font-size="8" fill="var(--green)" stroke="none">9</text>
  <text x="55" y="33.5" font-size="8" fill="var(--amber)" stroke="none">4</text>
  <text x="55" y="51.5" font-size="8" fill="var(--red)" stroke="none">3</text>
  <path d="M14 62 L 66 62" stroke="var(--text3)"/>
  <path d="M20 68 L 60 68" stroke="var(--text3)" stroke-dasharray="2 3"/>
  <circle cx="40" cy="74" r="2.4" stroke="var(--red)" stroke-dasharray="1.6 1.6"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Mathematics in the age of AI", ICM 2026 public lecture (2026-07-24)
  url: https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf
  "The compiled source. 52 slides; every claim below cites its slide number. PDF metadata records compilation 2026-06-18; the lecture was delivered 2026-07-24."

PAPER: Leiden Declaration on Artificial Intelligence and Mathematics (2026-06-02)
  url: https://leidendeclaration.ai/
  "Endorsed by the International Mathematical Union; written by a 15-16 member working group led by Jim Portegies. Tao calls it 'an excellent starting point' (slide 45) and pairs three of his commentaries with its recommendations 1 (Disclose tool use), 2 (Support the needs of reviewing), 4 (Retain the responsibility for correctness) and 6 (Put effort into proper attribution); recommendation 7 (Participate in public discourse) appears on slide 51. Section 11 of the companion paper argues the Declaration's COMMITMENT form is the right shape for the normative half that no codification can derive."

PAPER: Abouzaid, Srivastava, Ward & Williams, "First Proof Second Batch", arXiv:2606.18119 (2026)
  url: https://arxiv.org/abs/2606.18119
  "The single capability data point Tao is willing to lean on (slide 14). Numbers recorded with sources in PhysProof/Validation/ProofEconomyTest.lean."

TEXTBOOK: Hume, A Treatise of Human Nature, Book III, Part I, Section I (1739-40)
  "The is/ought gap. The three permanent sorrys below are one instance of it, three times: a descriptive property (author effort, verification status, an accurate description of practice) failing to fix a normative one (accepted, publishable, endorsed). Same admission as HonestGaps.is_implies_ought_gap, reached from a different direction."

PAPER: Goedel, 'Ueber formal unentscheidbare Saetze der Principia Mathematica und verwandter Systeme I', Monatsh. Math. Phys. 38 (1931), 173-198
  url: https://doi.org/10.1007/BF01700692
  doi: 10.1007/BF01700692
  "Slide 3's second shock, with Russell's paradox (1901). The historical prologue whose analogy claim 1 sorts as PARTIAL — the process transfers, the terminus does not."
-/

import PhysProof.Foundations.ProofEconomy.Pipeline
import PhysProof.Foundations.ProofEconomy.Goodhart
import PhysProof.Foundations.ProofEconomy.ExpositionChannel
import PhysProof.Foundations.Metatheory.HonestGaps
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.TaoICM

Terence Tao's ICM 2026 public lecture *Mathematics in the age of AI*
(2026-07-24) compiled into a machine-checkable register-sort. Companion paper:
*Proof Indigestion, Compiled* (`Papers/proof-indigestion/`).

## The sixteen claims and their verdicts

| # | Claim | Slides | Verdict | Anchor |
|---|-------|--------|---------|--------|
| 1 | crisis in values mirrors the crisis in foundations | 2–5 | `partialAnalogy` | break named: is→ought |
| 2 | the AI Capability Conjecture is a *family* | 8–9 | `provenInHouse` | `capability_order_not_total` |
| 3 | the goals analysis is orthogonal to capability | 15–16 | `provenInHouse` | `indigestion_under_WH` / `_unconditional` |
| 4 | goals were correlated and can diverge | 20, 22 | `provenInHouse` | `Goodhart.tao_divergence` |
| 5 | Goodhart's law applies to proof metrics | 21 | `provenInHouse` | `goodhart_decoupling`, `isMaxOn_iff_of_alignedOn` |
| 6 | problem solving is a flow network | 24–43 | `provenInHouse` | `Net.chain_capacity_isLeast` |
| 7 | acceleration saturates at the bottleneck | 44 | `provenInHouse` | `Net.saturation`, `taoChain_generation_saturates` |
| 8 | backlogs accumulate at over-fed stages | 44 | `provenInHouse` | `backlog_unbounded` |
| 9 | scarcity → abundance is a regime change | 44 | `provenInHouse` | `bottleneck_migrates` |
| 10 | AI exposition inverts emphasis | 30 | `empiricallyAnchored` | First Proof §1.3 referee reports |
| 11 | friction is information, not noise | 31–32 | `provenInHouse` | `friction_value_eq_klDiv`, `misleading_worse_than_flat` |
| 12 | verification can outrun understanding | 27–28 | `selfApplied` | PhysProof: 682 proved, 0 externally refereed |
| 13 | digestion is underweighted vs generation | 47 | `selfApplied` | `Validation/ProofEconomyTest.lean` |
| 14 | community acceptance is external | 38–39 | `permanentGap` | permanent sorry |
| 15 | the expert-talk gate is the right rule | 48 | `permanentGap` | permanent sorry |
| 16 | values must be codified | 5 | `permanentGap` | permanent sorry; `HonestGaps.is_implies_ought_gap` |

Distribution: **9 provenInHouse · 1 partialAnalogy · 1 empiricallyAnchored ·
2 selfApplied · 3 permanentGap** (`tao_claims_audit`).

## Reading guide — what "theorem" means here

**Every `*_exhibit` is a tautology of construction**, exactly as in
`RevElephantTaxonomy` / `ChiangTest` / `CompressionIntelligence` (heartbeat 85).
`classifyTaoClaim` is *defined* to produce these verdicts. What is NOT a
tautology: the nine `provenInHouse` claims are backed by real theorems in
`Foundations/ProofEconomy/`, restated below as typechecking `example`s; and the
three permanent `sorry`s mark what this paper does not close.

## Policy: the three sorrys are PERMANENT (HonestGaps.lean idiom)

Typed `sorry`, not `axiom`, so they stay visible in `.sorry-db`. Tagged
`tao-icm-2026` / `permanent-by-design` / `DO NOT DISCHARGE`.

**CANDOR.** All three literal Props below are TRUE and are provable with
degenerate witnesses (each named in its own docstring: the predicate `(· = x₀)`
separates any two distinct inhabitants). The typed vocabulary here cannot
express "accepted by a community", "gives a clear expert-level talk", or
"endorsed" — those live in the prose. Each `sorry` is the permanent symbolic
marker of the *intended* claim being open, not of the literal one. Discharging
one with the degenerate witness would delete the marker without closing
anything. This is the s573 vacuous-existential-sorry pattern, disclosed
in-module by design.
-/

namespace PhysProof.Metatheory.TaoICM

open PhysProof.ProofEconomy
open PhysProof.InformationTheory

/-! ## The sixteen claims and the five verdicts -/

/-- The claims the lecture makes, in slide order. Constructor docstrings carry
    the claim; the exhibits carry the citations. -/
inductive TaoClaim
  /-- We are entering "a crisis in the foundations of mathematical values and
      practices" analogous to the 1900–1930 crisis in foundations, and will
      "emerge stronger and more resilient" once the foundations are codified
      (slides 2–5). -/
  | crisisInValuesMirrorsFoundations
  /-- The AI Capability Conjecture is a *template* with placeholders, admitting
      many formulations of differing strength; the talk makes "only a coarse
      distinction between weak and strong forms" (slides 8–9). -/
  | capabilityConjectureIsAFamily
  /-- "Evidence for or against the Working Hypothesis is orthogonal to the rest
      of my talk" — the goals-and-values analysis does not depend on the
      capability question (slides 15–16). -/
  | analysisIsOrthogonalToCapability
  /-- The goals of mathematics "have been largely positively correlated", so one
      could proxy the others; excessive AI optimization "may in fact cause the
      many (previously largely aligned) goals of mathematics to diverge"
      (slides 20, 22). -/
  | goalsWereCorrelatedThenDiverge
  /-- Goodhart's law: "when a measure becomes a target, it ceases to be a good
      measure", and generative AI is "particularly vulnerable to this law"
      (slide 21). -/
  | goodhartAppliesToProofMetrics
  /-- "We are now trying to optimize the flow in the following network":
      open problems → generation → verification → exposition → publication →
      canonicalization, with a dotted digestion bypass (slides 24–43). -/
  | problemSolvingIsAFlowNetwork
  /-- Canonicalization "is the slowest stage of all … the stage least amenable
      to optimization by AI tools", so accelerating generation cannot lift the
      end-to-end rate past it (slides 42, 44). -/
  | accelerationSaturatesAtTheBottleneck
  /-- "AI-generated proofs will accumulate waiting to be verified. Many verified
      AI-generated proofs will await a readable writeup" — impedance mismatches
      throughout the process (slide 44). -/
  | backlogsAccumulateAtOverfedStages
  /-- "We will transition from an era of proof scarcity to an era of proof
      abundance" — the binding constraint moves downstream (slide 44). -/
  | scarcityToAbundanceIsARegimeChange
  /-- AI writing "often dwells at length on trivialities, while passing very
      briefly through (or even obscuring) the most interesting and novel
      portions of the argument" (slide 30). -/
  | aiExpositionInvertsEmphasis
  /-- "In a human-written proof, the parts of the argument that the author found
      difficult will typically retain some natural friction"; an
      excessively-polished proof removes it, and "paradoxically, 'mistakes' in
      human exposition can ultimately be helpful to the reader" (slides 31–32). -/
  | frictionIsInformationNotNoise
  /-- "Could we have a verified proof of a major result that no human
      understands enough to explain it?" (slides 27–28). -/
  | verificationCanOutrunUnderstanding
  /-- "We need to decrease the emphasis on proof generation, and of being the
      'first' to solve a problem; and increase the emphasis on 'proof
      digestion': exposition, publication, and canonicalization" (slide 47,
      paired with Leiden recommendation 2). -/
  | digestionIsUnderweightedVsGeneration
  /-- "Community acceptance of a result, by its nature, is slow and human … it
      is ultimately an external process that cannot be optimized purely by the
      authors and their AI tools" (slides 38–39). -/
  | communityAcceptanceIsExternal
  /-- "My suggested rule of thumb: if the authors cannot convincingly
      demonstrate that they can give a clear, expert-level talk on their
      results, that is correct and properly attributed, then the result should
      not be published" (slide 48, paired with Leiden recommendations 4 and 6). -/
  | expertTalkGateIsTheRightRule
  /-- "Once we thoroughly examine and codify these foundations, our community
      will emerge stronger and more resilient than before" — the values
      codification programme (slide 5). -/
  | valuesMustBeCodified
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The five registers a claim can land in under honest scrutiny. -/
inductive Verdict
  /-- A genuine, sorry-free in-house theorem in `Foundations/ProofEconomy/`. -/
  | provenInHouse
  /-- The analogy holds in part; this module names where it breaks. -/
  | partialAnalogy
  /-- Supported by external measurement, not proved here. -/
  | empiricallyAnchored
  /-- True, and true *of this repository* — recorded against PhysProof's own
      numbers rather than argued about in general. -/
  | selfApplied
  /-- Genuinely open; recorded as a permanent honest-gap sorry below. -/
  | permanentGap
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The audit classifier. TAUTOLOGY OF CONSTRUCTION: the weight is in the
    exhibits, in the `provenInHouse` examples, and in the three permanent
    sorrys. -/
def classifyTaoClaim : TaoClaim → Verdict
  | .crisisInValuesMirrorsFoundations   => .partialAnalogy
  | .capabilityConjectureIsAFamily      => .provenInHouse
  | .analysisIsOrthogonalToCapability   => .provenInHouse
  | .goalsWereCorrelatedThenDiverge     => .provenInHouse
  | .goodhartAppliesToProofMetrics      => .provenInHouse
  | .problemSolvingIsAFlowNetwork       => .provenInHouse
  | .accelerationSaturatesAtTheBottleneck => .provenInHouse
  | .backlogsAccumulateAtOverfedStages  => .provenInHouse
  | .scarcityToAbundanceIsARegimeChange => .provenInHouse
  | .aiExpositionInvertsEmphasis        => .empiricallyAnchored
  | .frictionIsInformationNotNoise      => .provenInHouse
  | .verificationCanOutrunUnderstanding => .selfApplied
  | .digestionIsUnderweightedVsGeneration => .selfApplied
  | .communityAcceptanceIsExternal      => .permanentGap
  | .expertTalkGateIsTheRightRule       => .permanentGap
  | .valuesMustBeCodified               => .permanentGap

/-! ## The capability template (slide 9) as a partial order -/

/-- The placeholders of Tao's conjecture template: "At some point in the near
    future, some AI tools will, at some expense, and with some level of human
    supervision, be able to accomplish some research-level mathematical tasks
    in some fields of mathematics, with some non-trivial success rate, and at
    some level of correctness and quality."

    Seven slots, seven real parameters. Smaller is stronger for the first
    three (sooner, cheaper, less supervised); larger is stronger for the last
    four (broader, broader, more often, better). -/
structure CapabilitySpec where
  /-- "At some point in the near future" — years from now. -/
  horizonYears : ℝ
  /-- "At some expense" — dollars per research-level task. -/
  costUSD : ℝ
  /-- "With some level of human supervision" — `0` is fully autonomous. -/
  supervision : ℝ
  /-- "Some research-level mathematical tasks" — fraction of task types. -/
  taskBreadth : ℝ
  /-- "In some fields of mathematics" — fraction of fields. -/
  fieldBreadth : ℝ
  /-- "With some non-trivial success rate". -/
  successRate : ℝ
  /-- "At some level of correctness and quality". -/
  quality : ℝ

/-- `s` claims **at least as much** as `t`: sooner, cheaper, less supervised,
    and at least as broad, as reliable, and as good. -/
def CapabilitySpec.atLeastAsStrong (s t : CapabilitySpec) : Prop :=
  s.horizonYears ≤ t.horizonYears ∧ s.costUSD ≤ t.costUSD ∧
  s.supervision ≤ t.supervision ∧ t.taskBreadth ≤ s.taskBreadth ∧
  t.fieldBreadth ≤ s.fieldBreadth ∧ t.successRate ≤ s.successRate ∧
  t.quality ≤ s.quality

/-- Strength is reflexive. -/
theorem CapabilitySpec.atLeastAsStrong_refl (s : CapabilitySpec) : s.atLeastAsStrong s :=
  ⟨le_rfl, le_rfl, le_rfl, le_rfl, le_rfl, le_rfl, le_rfl⟩

/-- Strength is transitive. -/
theorem CapabilitySpec.atLeastAsStrong_trans {s t u : CapabilitySpec}
    (h₁ : s.atLeastAsStrong t) (h₂ : t.atLeastAsStrong u) : s.atLeastAsStrong u :=
  ⟨h₁.1.trans h₂.1, h₁.2.1.trans h₂.2.1, h₁.2.2.1.trans h₂.2.2.1,
   h₂.2.2.2.1.trans h₁.2.2.2.1, h₂.2.2.2.2.1.trans h₁.2.2.2.2.1,
   h₂.2.2.2.2.2.1.trans h₁.2.2.2.2.2.1, h₂.2.2.2.2.2.2.trans h₁.2.2.2.2.2.2⟩

/-- **The capability conjectures form a partial order, not a scale.** Two
    formulations can be incomparable: one sooner but more expensive, the other
    cheaper but later. Neither is "stronger".

    This is why Tao's "coarse distinction between weak and strong forms" is a
    *coarsening* and not a simplification of something linear — and why "is the
    AI Capability Conjecture true?" has no single answer to argue about. -/
theorem capability_order_not_total :
    ∃ s t : CapabilitySpec, ¬ s.atLeastAsStrong t ∧ ¬ t.atLeastAsStrong s := by
  refine ⟨⟨1, 1000, 0, 1, 1, 1, 1⟩, ⟨5, 10, 0, 1, 1, 1, 1⟩, ?_, ?_⟩
  · intro h
    have hc := h.2.1
    simp only [CapabilitySpec.atLeastAsStrong] at hc
    norm_num at hc
  · intro h
    have hh := h.1
    simp only [CapabilitySpec.atLeastAsStrong] at hh
    norm_num at hh

/-! ## The Working Hypothesis: antecedent, not implication (slides 15–16)

Tao: "AI tools will, reasonably soon, become capable of performing a reasonable
fraction of research-level mathematical tasks … For the rest of this talk, I
will ask you to assume that the Working Hypothesis holds." The pair below shows
exactly what that assumption buys. -/

/-- Tao's Working Hypothesis, in the form the pipeline argument actually
    consumes: the proof-generation rate eventually exceeds any bound. -/
def WorkingHypothesis (gen : ℕ → ℝ) : Prop := ∀ B : ℝ, ∃ t : ℕ, B < gen t

/-- **CONDITIONAL.** Under the Working Hypothesis, every downstream stage is
    eventually over-fed, whatever its service rate — and from that moment its
    backlog grows without bound.

    This theorem genuinely uses the hypothesis: `hWH` supplies the time `t`. -/
theorem indigestion_under_WH {gen : ℕ → ℝ} (hWH : WorkingHypothesis gen)
    (service B : ℝ) :
    ∃ t : ℕ, service < gen t ∧ ∃ k : ℕ, B < backlog (gen t) service k := by
  obtain ⟨t, ht⟩ := hWH service
  exact ⟨t, ht, backlog_unbounded ht B⟩

/-- **UNCONDITIONAL companion.** A stage that *is* over-fed backlogs without
    bound, whether or not AI capability ever advances.

    Put beside `indigestion_under_WH`, this is the module's headline structural
    finding: the Working Hypothesis supplies the ANTECEDENT of Tao's argument,
    never the implication. The impedance mismatch is a fact about series
    capacity; the lecture's conditionality attaches only to the claim that we
    are entering the regime. -/
theorem indigestion_unconditional {arrival service : ℝ} (h : service < arrival) (B : ℝ) :
    ∃ k : ℕ, B < backlog arrival service k :=
  backlog_unbounded h B

/-- The orthogonality claim, stated as the pair. Both halves hold; only the
    first mentions the hypothesis. -/
theorem analysis_orthogonal_to_capability :
    (∀ (gen : ℕ → ℝ), WorkingHypothesis gen → ∀ service B : ℝ,
        ∃ t : ℕ, service < gen t ∧ ∃ k : ℕ, B < backlog (gen t) service k) ∧
    (∀ arrival service : ℝ, service < arrival → ∀ B : ℝ,
        ∃ k : ℕ, B < backlog arrival service k) :=
  ⟨fun _gen hWH service B => indigestion_under_WH hWH service B,
   fun _ _ h B => indigestion_unconditional h B⟩

/-! ## The nine `provenInHouse` claims, restated as genuine theorems

These `example`s typecheck against the actual theorems in
`Foundations/ProofEconomy/`, so the nine verdicts are backed by mathematics and
not only by docstrings. -/

/-- Claim 2 backing: the capability template is partially, not totally, ordered. -/
example : ∃ s t : CapabilitySpec, ¬ s.atLeastAsStrong t ∧ ¬ t.atLeastAsStrong s :=
  capability_order_not_total

/-- Claim 3 backing: the conditional/unconditional pair. -/
example :
    (∀ (gen : ℕ → ℝ), WorkingHypothesis gen → ∀ service B : ℝ,
        ∃ t : ℕ, service < gen t ∧ ∃ k : ℕ, B < backlog (gen t) service k) ∧
    (∀ arrival service : ℝ, service < arrival → ∀ B : ℝ,
        ∃ k : ℕ, B < backlog arrival service k) :=
  analysis_orthogonal_to_capability

/-- Claim 4 backing: goals share a maximizer on the historical regime and have
    none on the extended one, so no faithful scalar proxy is attained there. -/
example :
    (∀ i, IsMaxOn (twoGoals i) naturalRegime 1) ∧
    (∀ p : ℝ → ℝ, FaithfulProxy p twoGoals extendedRegime →
      ¬ ∃ x ∈ extendedRegime, IsMaxOn p extendedRegime x) :=
  tao_divergence

/-- Claim 5 backing: Goodhart decoupling (unbounded, both directions) and the
    immunity criterion that would have prevented it. -/
example (B : ℝ) : ∃ x : ℝ, B < countProxy x ∧ regimeValue x < -B :=
  goodhart_decoupling B

example {p v : ℝ → ℝ} {A : Set ℝ} (h : AlignedOn p v A) {x : ℝ} (hx : x ∈ A) :
    IsMaxOn p A x ↔ IsMaxOn v A x :=
  isMaxOn_iff_of_alignedOn h hx

/-- Claim 6 backing: min-cut for a chain — the pipeline's throughput IS one
    stage's capacity, and no stage lies below it. -/
example {n : Net} (h : n.IsChain) :
    IsLeast {c : ℝ | c ∈ n.stageCaps} n.capacity :=
  Net.chain_capacity_isLeast h

/-- Claim 7 backing: saturation, both abstractly and on Tao's own five-stage
    chain. -/
example (b a : Net) : (Net.series a b).capacity ≤ b.capacity := Net.saturation b a

example (ver expo pub canon : ℝ) :
    ∀ gen' : ℝ, (taoChain gen' ver expo pub canon).capacity
      ≤ min ver (min expo (min pub canon)) :=
  taoChain_generation_saturates ver expo pub canon

/-- Claim 8 backing: the sharp dichotomy — an adequately-fed stage never
    accumulates, an over-fed one accumulates without bound. -/
example {arrival service : ℝ} (h : arrival ≤ service) (k : ℕ) :
    backlog arrival service k = 0 :=
  backlog_eq_zero_of_le h k

example {arrival service : ℝ} (h : service < arrival) (B : ℝ) :
    ∃ k : ℕ, B < backlog arrival service k :=
  backlog_unbounded h B

/-- Claim 9 backing: bottleneck migration. -/
example (g d : ℝ) :
    (g ≤ d → (Net.series (.stage "generation" g) (.stage "downstream" d)).capacity = g) ∧
    (d ≤ g → (Net.series (.stage "generation" g) (.stage "downstream" d)).capacity = d) ∧
    (∀ g' : ℝ, d ≤ g' →
      (Net.series (.stage "generation" g') (.stage "downstream" d)).capacity = d) :=
  bottleneck_migrates g d

/-- Claim 11 backing: friction is worth exactly `D_KL` nats; flattening carries
    no signal; misleading emphasis is strictly worse than flat. -/
example {α : Type} [Fintype α] (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) :
    readingCost d a - H d = klDivD d a :=
  friction_value_eq_klDiv d a ha

example {α : Type} [Fintype α] [Nonempty α] (d d' : FinDist α) :
    readingCost d (uniformDist α) = readingCost d' (uniformDist α) :=
  flattening_carries_no_signal d d'

example :
    readingCost (uniformDist (Fin 2)) (uniformDist (Fin 2))
      < readingCost (uniformDist (Fin 2)) skewCoin :=
  misleading_worse_than_flat

/-! ## The sixteen exhibits (one `rfl` per claim; content in the docstrings) -/

/-- **Claim 1 — the values crisis mirrors the foundations crisis → partial
    analogy.** The shape holds: a turbulent period ending in an explicit,
    standardized, communally-trusted framework. The break is what gets made
    explicit. ZFC is a description of what mathematical objects *are*; a
    codification of values is a statement of what mathematics *ought* to
    pursue, and no amount of accurate description delivers one (claim 16's
    permanent sorry, and `HonestGaps.is_implies_ought_gap`). The analogy is
    therefore load-bearing for the *process* Tao recommends and silent about
    its terminus. -/
theorem crisisInValuesMirrorsFoundations_exhibit :
    classifyTaoClaim .crisisInValuesMirrorsFoundations = .partialAnalogy := rfl

/-- **Claim 2 — the capability conjecture is a family → proven in house.**
    `capability_order_not_total`: the seven-placeholder template is partially
    ordered by strength and the order is not total, so "weak" and "strong" are a
    coarsening of an antichain-bearing poset rather than points on a line. A
    corollary Tao states informally: two people can disagree about "the"
    conjecture while asserting incomparable things. -/
theorem capabilityConjectureIsAFamily_exhibit :
    classifyTaoClaim .capabilityConjectureIsAFamily = .provenInHouse := rfl

/-- **Claim 3 — the analysis is orthogonal to capability → proven in house, and
    more strongly than claimed.** `analysis_orthogonal_to_capability` exhibits
    the pair: `indigestion_under_WH` genuinely consumes the hypothesis (it
    supplies the time at which the downstream stage becomes over-fed), while
    `indigestion_unconditional` never mentions it. Tao says evidence about the
    hypothesis is orthogonal to his argument; the compiled form says something
    sharper — the hypothesis is the *antecedent*, and every implication in the
    network argument is already a theorem. -/
theorem analysisIsOrthogonalToCapability_exhibit :
    classifyTaoClaim .analysisIsOrthogonalToCapability = .provenInHouse := rfl

/-- **Claim 4 — goals were correlated and can diverge → proven in house.**
    `Goodhart.tao_divergence`: on the natural regime the two goals share the
    maximizer `x = 1` (slide 20's "one could use one or two of these goals as
    proxies for the others"); on the extended regime they have no common
    maximizer, so by `no_faithful_proxy_of_no_common_optimum` no faithful
    scalar proxy attains a maximum there at all (slide 22). Nothing about the
    goals changed — the operating range did. -/
theorem goalsWereCorrelatedThenDiverge_exhibit :
    classifyTaoClaim .goalsWereCorrelatedThenDiverge = .provenInHouse := rfl

/-- **Claim 5 — Goodhart applies to proof metrics → proven in house.**
    `goodhart_decoupling` exhibits a proxy identical to the goal on the whole
    natural regime whose divergence off it is unbounded in both directions
    simultaneously; `isMaxOn_iff_of_alignedOn` gives the exact condition under
    which this cannot happen (global order-alignment, not observed
    correlation). Attribution note: the 1975 Goodhart statement is about
    statistical regularities collapsing under control; the slogan Tao quotes is
    Strathern's 1997 generalization. -/
theorem goodhartAppliesToProofMetrics_exhibit :
    classifyTaoClaim .goodhartAppliesToProofMetrics = .provenInHouse := rfl

/-- **Claim 6 — problem solving is a flow network → proven in house.**
    `Net` + `Net.chain_capacity_isLeast`: the slide-43 topology is a
    series-parallel network (five solid stages, one dotted digestion bypass),
    and for the solid chain the throughput is the least stage capacity and is
    attained at a stage. "We are now trying to optimize the flow in the
    following network" is, as stated, a max-flow problem, and for this shape
    every cut is a single stage. -/
theorem problemSolvingIsAFlowNetwork_exhibit :
    classifyTaoClaim .problemSolvingIsAFlowNetwork = .provenInHouse := rfl

/-- **Claim 7 — acceleration saturates at the bottleneck → proven in house.**
    `Net.saturation` (`(series a b).capacity ≤ b.capacity` for EVERY `a`) and
    `taoChain_generation_saturates`. Also `Net.nonbottleneck_speedup_useless`:
    improving a non-binding stage changes the throughput by exactly zero, not
    by a little; and `Net.speedup_le_amdahl`, which bounds the best available
    speedup from accelerating generation alone by `downstream / generation`. -/
theorem accelerationSaturatesAtTheBottleneck_exhibit :
    classifyTaoClaim .accelerationSaturatesAtTheBottleneck = .provenInHouse := rfl

/-- **Claim 8 — backlogs accumulate → proven in house.** `backlog_ge_linear`
    and `backlog_unbounded`, against `backlog_eq_zero_of_le`: the dichotomy is
    sharp at equality of rates. Below it nothing accumulates ever; above it the
    queue passes every bound. "Proof indigestion" names the second branch. -/
theorem backlogsAccumulateAtOverfedStages_exhibit :
    classifyTaoClaim .backlogsAccumulateAtOverfedStages = .provenInHouse := rfl

/-- **Claim 9 — scarcity → abundance is a regime change → proven in house.**
    `bottleneck_migrates`: with the downstream capacity fixed, the throughput
    tracks generation while generation is slower and equals the downstream
    capacity from the crossing point on, after which further generation gains
    are absorbed entirely. The constraint does not vanish when proofs become
    cheap; it relocates to the stage that is hardest to staff. -/
theorem scarcityToAbundanceIsARegimeChange_exhibit :
    classifyTaoClaim .scarcityToAbundanceIsARegimeChange = .provenInHouse := rfl

/-- **Claim 10 — AI exposition inverts emphasis → empirically anchored.** Not
    proved here, and it is not the kind of claim a proof would settle. The
    evidence is the First Proof second batch (arXiv:2606.18119, §1.3), whose
    referees reported that "AI solutions tended to handle routine parts of an
    argument in meticulous detail while glossing over the most difficult steps,
    sometimes asserting that a key claim follows from 'standard arguments'
    without justification, or citing papers that do not actually contain the
    claimed results", and that several solutions reused a prior paper's
    phrasing and labels uncited — "if a human had submitted such a solution it
    would have been flagged for plagiarism." Recorded with sources in
    `Validation/ProofEconomyTest.lean`. What IS proved is the consequence:
    inverted emphasis costs the reader strictly more than saying nothing
    (`misleading_worse_than_flat`). -/
theorem aiExpositionInvertsEmphasis_exhibit :
    classifyTaoClaim .aiExpositionInvertsEmphasis = .empiricallyAnchored := rfl

/-- **Claim 11 — friction is information, not noise → proven in house.** The
    paradox on slide 32 becomes three theorems in `ExpositionChannel.lean`.
    `friction_value_eq_klDiv`: the excess attention a reader pays for emphasis
    `a` when the difficulty is `d` is exactly `D_KL(d‖a)` nats — so friction has
    a price, and removing it is not free polish. `flattening_carries_no_signal`:
    a writeup presenting everything as equally easy costs `log n` for EVERY
    difficulty profile, hence carries no information about the proof at all.
    `misleading_worse_than_flat` and `slick_exposition_unbounded`: emphasis
    pointed the wrong way is strictly worse than silence, and unboundedly so as
    the hard step's mention vanishes. -/
theorem frictionIsInformationNotNoise_exhibit :
    classifyTaoClaim .frictionIsInformationNotNoise = .provenInHouse := rfl

/-- **Claim 12 — verification can outrun understanding → self-applied.** Tao
    asks whether we could have "a verified proof of a major result that no human
    understands enough to explain it". This repository is a small, honest
    instance of the affirmative: 682 machine-checked proofs, every one replayed
    by the Lean kernel, and not one of them refereed by an external expert. The
    project's own mitigations — docstrings, the Plain-Language Gloss with its
    self-rated confidence, node-inspect narratives — are author-side artifacts,
    which is precisely the category slide 38 says cannot substitute for
    community acceptance. Numbers and sources: `Validation/ProofEconomyTest.lean`. -/
theorem verificationCanOutrunUnderstanding_exhibit :
    classifyTaoClaim .verificationCanOutrunUnderstanding = .selfApplied := rfl

/-- **Claim 13 — digestion is underweighted vs generation → self-applied, and
    the verdict goes against us.** Slide 47 recommends decreasing the emphasis
    on generation and increasing it on exposition, publication and
    canonicalization. PhysProof's measured stage profile is the opposite shape:
    high generation, complete verification, substantial author-side exposition,
    nine published papers, zero external referee reports, zero results
    upstreamed into anyone else's definitive theory. By the module's own
    saturation theorem, the rate at which this project contributes *definitive*
    mathematics is bounded by its canonicalization capacity, which is currently
    zero. Recording that is the point of sorting this claim as self-applied
    rather than arguing about it in general. -/
theorem digestionIsUnderweightedVsGeneration_exhibit :
    classifyTaoClaim .digestionIsUnderweightedVsGeneration = .selfApplied := rfl

/-- **Claim 14 — community acceptance is external → permanent gap.** Recorded
    as the permanent sorry `community_acceptance_not_author_optimizable`
    below. -/
theorem communityAcceptanceIsExternal_exhibit :
    classifyTaoClaim .communityAcceptanceIsExternal = .permanentGap := rfl

/-- **Claim 15 — the expert-talk gate is the right rule → permanent gap.**
    Recorded as the permanent sorry `expert_talk_gate_has_no_verifier` below.
    Note the shape of the difficulty: this is the sharpest and most actionable
    recommendation in the lecture, and it is exactly the one no verifier can
    implement. -/
theorem expertTalkGateIsTheRightRule_exhibit :
    classifyTaoClaim .expertTalkGateIsTheRightRule = .permanentGap := rfl

/-- **Claim 16 — values must be codified → permanent gap.** Recorded as the
    permanent sorry `values_codification_meets_is_ought` below, which is the
    same admission as `HonestGaps.is_implies_ought_gap` (*The In-Verse
    Elephant, Compiled* §8) arriving from a different direction. -/
theorem valuesMustBeCodified_exhibit :
    classifyTaoClaim .valuesMustBeCodified = .permanentGap := rfl

/-! ## Omnibus distribution (the paper's thesis) -/

/-- All sixteen claims, in slide order. -/
def allTaoClaims : List TaoClaim :=
  [ .crisisInValuesMirrorsFoundations, .capabilityConjectureIsAFamily,
    .analysisIsOrthogonalToCapability, .goalsWereCorrelatedThenDiverge,
    .goodhartAppliesToProofMetrics, .problemSolvingIsAFlowNetwork,
    .accelerationSaturatesAtTheBottleneck, .backlogsAccumulateAtOverfedStages,
    .scarcityToAbundanceIsARegimeChange, .aiExpositionInvertsEmphasis,
    .frictionIsInformationNotNoise, .verificationCanOutrunUnderstanding,
    .digestionIsUnderweightedVsGeneration, .communityAcceptanceIsExternal,
    .expertTalkGateIsTheRightRule, .valuesMustBeCodified ]

/-- **The register-sort distribution IS the paper's thesis.**
    9 provenInHouse · 1 partialAnalogy · 1 empiricallyAnchored ·
    2 selfApplied · 3 permanentGap.

    Read: most of what the lecture asserts about the structure of mathematical
    production is a theorem; the theorems do not need the Working Hypothesis;
    two of the claims are true of this repository in a way that is not
    flattering; and the three that stay open are one gap wearing three hats. -/
theorem tao_claims_audit :
    (allTaoClaims.filter (fun c => classifyTaoClaim c == .provenInHouse)).length = 9 ∧
    (allTaoClaims.filter (fun c => classifyTaoClaim c == .partialAnalogy)).length = 1 ∧
    (allTaoClaims.filter (fun c => classifyTaoClaim c == .empiricallyAnchored)).length = 1 ∧
    (allTaoClaims.filter (fun c => classifyTaoClaim c == .selfApplied)).length = 2 ∧
    (allTaoClaims.filter (fun c => classifyTaoClaim c == .permanentGap)).length = 3 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-! ## The three permanent honest-gap sorrys (HonestGaps.lean idiom)

**They are the same gap three times.** In each, a *descriptive* property fails
to determine a *normative* one: author-side effort does not determine
acceptance; verification status does not determine publishability; an accurate
description of practice does not determine endorsement. That uniformity is the
finding, not an artifact of lazy statement-writing — the three places where
Tao's argument leaves mathematics are one place.

**CANDOR (stated once, repeated per theorem).** All three literal Props are TRUE
and provable with the degenerate witness `(· = x₀)`, which separates any two
distinct inhabitants of any type. The typed vocabulary cannot express "accepted
by a community", "can give a clear expert-level talk", or "endorsed". Each
`sorry` is the permanent symbolic marker of the intended claim being open, not
of the literal one. -/

/-- **Gap 1 — community acceptance is not author-optimizable. PERMANENT
    honest-gap sorry.**

    Tao, slides 38–39: "Community acceptance of a result, by its nature, is slow
    and human. It can be encouraged with good exposition and careful writing.
    But it is ultimately an external process that cannot be optimized purely by
    the authors and their AI tools."

    The shape: two results carrying identical author-side effort can differ in
    acceptance, so acceptance is not a function of anything the authors control.

    CANDOR: the literal Prop closes with `authorEffort := fun _ => 0` and
    `accepted := (· = a₀)`. What the vocabulary cannot express is *acceptance by
    a community* — a social fact about readers, not a predicate definable from
    the artifact. The admission lives in this prose; the `sorry` is its marker.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem community_acceptance_not_author_optimizable :
    ∀ (Artifact : Type) (a₀ a₁ : Artifact), a₀ ≠ a₁ →
      -- Weak shadow: "acceptance by a community" is not formalizable here
      -- (see CANDOR in the docstring — the Prop closes degenerately).
      ∃ (authorEffort : Artifact → ℝ) (accepted : Artifact → Prop),
        authorEffort a₀ = authorEffort a₁ ∧ accepted a₀ ∧ ¬ accepted a₁ := by
  sorry
  -- HONEST_OPEN_GAP (tao-icm-2026). Permanent sorry. Do not discharge.
  -- Slide 38: acceptance is an external process, not an author-side objective.
  -- REFERENCE: Tao, ICM 2026 public lecture, slides 38-39 ("it is ultimately an
  -- external process that cannot be optimized purely by the authors and their AI tools").
  -- NOTE: literal Prop provable with degenerate witnesses; the sorry is
  -- symbolic — see the docstring CANDOR.

/-- **Gap 2 — the expert-talk gate has no verifier. PERMANENT honest-gap
    sorry.**

    Tao, slide 48: "my suggested rule of thumb: if the authors cannot
    convincingly demonstrate that they can give a clear, expert-level talk on
    their results, that is correct and properly attributed, then the result
    should not be published."

    The shape: two equally-verified results can differ on the gate, so no
    procedure reading only the verification status implements the rule. The
    sharpest recommendation in the lecture is precisely the one that cannot be
    automated — which is, on Tao's own argument, why it is worth making.

    CANDOR: the literal Prop closes with `passesTalkGate := (· = r₀)`. What the
    vocabulary cannot express is "can give a clear, expert-level talk that is
    correct and properly attributed" — a judgment made by an audience of
    experts. The admission lives in this prose; the `sorry` is its marker.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem expert_talk_gate_has_no_verifier :
    ∀ (Result : Type) (verified : Result → Prop) (r₀ r₁ : Result),
      verified r₀ → verified r₁ → r₀ ≠ r₁ →
      -- Weak shadow: "gives a clear expert-level talk" is not formalizable
      -- here (see CANDOR in the docstring — the Prop closes degenerately).
      ∃ passesTalkGate : Result → Prop,
        passesTalkGate r₀ ∧ ¬ passesTalkGate r₁ := by
  sorry
  -- HONEST_OPEN_GAP (tao-icm-2026). Permanent sorry. Do not discharge.
  -- Slide 48: the publication gate is a human judgment, not a decision procedure.
  -- REFERENCE: Tao, ICM 2026 public lecture, slide 48, paired with Leiden Declaration
  -- recommendations 4 (retain responsibility for correctness) and 6 (proper attribution).
  -- NOTE: literal Prop provable with degenerate witnesses; the sorry is
  -- symbolic — see the docstring CANDOR.

/-- **Gap 3 — values codification meets is → ought. PERMANENT honest-gap
    sorry.**

    Tao, slide 5: "once we thoroughly examine and codify these foundations, our
    community will emerge stronger and more resilient than before." The
    historical prologue's model for this is ZFC — but ZFC codifies what
    mathematical objects *are*, and the Goals and Values Question asks what
    mathematics *ought* to pursue.

    The shape: two practices that a codification describes identically can
    differ in endorsement, so no descriptive codification determines the
    normative content.

    This is the same admission as `HonestGaps.is_implies_ought_gap` (*The
    In-Verse Elephant, Compiled* §8, "no moral-judgment benchmark exists that
    does not presuppose a first-order moral theory"), arriving from a different
    direction: there from a benchmark, here from a codification of practice.
    Closing either without a corresponding paper revision would falsify both
    frameworks.

    CANDOR: the literal Prop closes with `endorsed := (· = p₀)`. What the
    vocabulary cannot express is "ought". The admission lives in this prose; the
    `sorry` is its marker.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem values_codification_meets_is_ought :
    ∀ (Practice : Type) (describes : Practice → Prop) (p₀ p₁ : Practice),
      describes p₀ → describes p₁ → p₀ ≠ p₁ →
      -- Weak shadow: "ought" is not formalizable here (see CANDOR in the
      -- docstring — the Prop closes degenerately).
      ∃ endorsed : Practice → Prop,
        endorsed p₀ ∧ ¬ endorsed p₁ := by
  sorry
  -- HONEST_OPEN_GAP (tao-icm-2026). Permanent sorry. Do not discharge.
  -- Slide 5: a codification of values is not a codification of facts.
  -- REFERENCE: Hume, Treatise of Human Nature III.i.i (1739-40); and the same admission
  -- in Metatheory/HonestGaps.lean (is_implies_ought_gap, In-Verse Elephant paper S8).
  -- Same gap as HonestGaps.is_implies_ought_gap, from a different direction.
  -- NOTE: literal Prop provable with degenerate witnesses; the sorry is
  -- symbolic — see the docstring CANDOR.

/-- Aggregate: the three permanent admissions of this module, on record. -/
def taoPermanentGaps : List String :=
  [ "community_acceptance_not_author_optimizable"  -- slide 38: acceptance is external
  , "expert_talk_gate_has_no_verifier"             -- slide 48: the gate is a judgment
  , "values_codification_meets_is_ought" ]         -- slide 5: is ⇏ ought

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifyTaoClaim)
#check (tao_claims_audit)
#check (analysis_orthogonal_to_capability)
#check (capability_order_not_total)

/-- Regression: the classifier is total on all sixteen claims. -/
example : ∀ c : TaoClaim, ∃ v : Verdict, classifyTaoClaim c = v :=
  fun c => ⟨classifyTaoClaim c, rfl⟩

/-- Regression: all sixteen claims are registered. -/
example : allTaoClaims.length = 16 := rfl

/-- Regression: exactly seven claims are NOT provenInHouse. -/
example : (allTaoClaims.filter (fun c => classifyTaoClaim c != .provenInHouse)).length = 7 := by
  decide

/-- Regression: the three permanent gaps are on record. -/
example : taoPermanentGaps.length = 3 := rfl

/-- Regression: strength really is a preorder on the capability template. -/
example (s : CapabilitySpec) : s.atLeastAsStrong s := CapabilitySpec.atLeastAsStrong_refl s

-- If TaoClaim gains a 17th constructor, `classifyTaoClaim` will not typecheck
-- until a 17th arm is added — a deliberate regression fence.

end PhysProof.Metatheory.TaoICM

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (applied ONLY to the substantive sorry-free declarations;
--  the three permanent sorrys are deliberately UNguarded)
namespace PhysProof.Metatheory.TaoICM
assert_no_sorry classifyTaoClaim
assert_no_sorry tao_claims_audit
assert_no_sorry capability_order_not_total
assert_no_sorry indigestion_under_WH
assert_no_sorry indigestion_unconditional
assert_no_sorry analysis_orthogonal_to_capability
assert_pure_kernel classifyTaoClaim
assert_pure_kernel tao_claims_audit
assert_pure_kernel capability_order_not_total
assert_pure_kernel indigestion_under_WH
assert_pure_kernel indigestion_unconditional
end PhysProof.Metatheory.TaoICM
-- ============================================================
