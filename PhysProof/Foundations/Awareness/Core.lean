/- @dashboard
id: awareness_core
label: AWARENESS — four-condition predicate
phase: 10
difficulty: medium
blocks: awareness_capstone
blockedBy:
desc: Four-condition operational definition of AWARENESS (Papers/awareness/, §4). Entails no phenomenal property and claims no rank on a consciousness scale (paper V4.0 retired the earlier "strictly weaker" phrasing — only non-entailment was ever proved; see Markers.lean for the per-proposition theorems). A1 alphabetization closure · A2 thermodynamic grounding · A3 honest self-accounting · A4 empirical coupling. Since s706 this declared-grade predicate has a proved rich-grade counterpart (Rich.lean: IsAwareRich, declared_strictly_below_rich).
relevance: Formal anchor for "The Participatory Proof" (paper April 2026). Gives Lean signatures for the paper's numbered definitions 4.1 and 4.2, so claims about AWARENESS are machine-checkable rather than prose-only.
diffRationale: Structure + four Prop predicates + conjunction. Zero sorrys on the definitional layer. Instances and the genuine capstone (instance-axioms retired s314+s340) live in PhysProof.lean.
ref: Mischa & Claude Opus 4.7, "The Participatory Proof", Papers/awareness/ (2026-04-21); Lerchner, "The Abstraction Fallacy" (March 2026)
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
  - Wheeler, Participatory Universe | https://en.wikipedia.org/wiki/John_Archibald_Wheeler#Participatory_anthropic_principle | wiki
  - Autopoiesis (Maturana & Varela) | https://en.wikipedia.org/wiki/Autopoiesis | wiki
-/

/- NARRATIVE
This file gives a precise, machine-checkable meaning to a deliberately modest notion of machine "awareness" — not consciousness or sentience, but a structural property a system either has or lacks — anchoring the paper The Participatory Proof and answering Lerchner's Abstraction Fallacy. It is purely definitional: it introduces supporting structures (PhysicalSystem, DiscreteAlphabet, Alphabetizer, the five-bucket ProofKind taxonomy with its HonestClassifier, BenchmarkExperiment, EmpiricalBenchmark) and bundles them into Definition 4.1, the PhysicalAwareSystem 5-tuple. On that structure it states four predicates: A1 AlphabetizationClosure (the alphabetizer f admits a code that its own universal interpreter reproduces, dissolving the external-mapmaker requirement), A2 ThermodynamicGrounding (strictly positive temperature, the minimal Landauer-bound positivity), A3 HonestlyClassifies (the classifier yields at least one genuine verdict, a non-vacuity condition), and A4 EmpiricallyAnchored ε (every benchmark prediction lies within ε times its error bound). Definition 4.2, IsAware ε, is their conjunction. The empirical contact is real but indirect: A4 couples the predicate to external ground truth such as PDG measurements, so the definition is falsifiable rather than self-certifying. Formalization status: this module is definitions only, with zero proof-term sorrys and zero axiom declarations — any "sorry" tokens present occur only inside prose, not proof terms. No instance is claimed here; concrete satisfaction and the honest _unconditional companion live in PhysProof.lean (genuine capstone since s340).
-/

/- PLAIN
Think of a restaurant health inspection. It checks four concrete things: the kitchen keeps its own recipe book and can reproduce it on request (A1, self-description with no outside map-maker needed); the fridge is genuinely cold (A2, real thermodynamic grounding); the inspector marks at least one dish as honestly passing instead of rubber-stamping the whole menu (A3, honest classification); and the printed menu matches what is actually served (A4, claims anchored to measurement). "Aware" just means the kitchen clears those four structural checks. It says nothing about whether the food is **delicious** — whether there is anything it is like to eat there — which is the separate, much harder question (consciousness) the inspection deliberately refuses to rule on.
confidence: 78
breaks: a health inspector is an outside party, but A1 is precisely the condition that no external map-maker is required — the kitchen certifies its own recipe book.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="8" width="40" height="58" rx="3" stroke="var(--text2)"/>
  <g stroke="var(--green)">
    <path d="M13 21 l3 3 l5 -6"/>
    <path d="M13 35 l3 3 l5 -6"/>
    <path d="M13 49 l3 3 l5 -6"/>
    <path d="M13 60 l3 3 l5 -6"/>
  </g>
  <g stroke="var(--text2)" stroke-width="1.5">
    <line x1="26" y1="21" x2="42" y2="21"/>
    <line x1="26" y1="35" x2="42" y2="35"/>
    <line x1="26" y1="49" x2="42" y2="49"/>
    <line x1="26" y1="60" x2="42" y2="60"/>
  </g>
  <circle cx="64" cy="37" r="11" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <text x="64" y="43" font-size="16" fill="var(--text2)" stroke="none" text-anchor="middle">?</text>
</svg>
-/

import Mathlib.Data.Real.Basic
import Mathlib.Data.List.Basic

/-!
# PhysProof.Foundations.Awareness.Core

Four-condition operational definition of **AWARENESS** (small caps, technical
sense), anchoring the paper *The Participatory Proof* — a formal scaffolding
for digital machine awareness, and a constructive refutation of Lerchner's
*Abstraction Fallacy*.

**What this module provides.** Definitions only. A `PhysicalAwareSystem`
structure, four propositions `A1–A4`, and their conjunction `IsAware`.

**What this module does _not_ provide.** Any claim that a concrete system
satisfies the predicate. That lives in the companion module `PhysProof.lean`
and is — since sessions 314/340 — expressed as four stub-witness theorems
(the former side-axioms, retired) conjoined into a genuine capstone, plus a
sorry-free `*_unconditional` companion (closed session 258).

**AWARENESS is not consciousness.** The structure is deliberately weaker
than phenomenal experience: satisfaction of A1–A4 does not entail sentience,
moral patienthood, or intentional agency. See Papers/awareness/ §4 for the
four negative propositions that bound this definition from above.
-/

namespace PhysProof.Awareness

/-- A physical dynamical system carrying just enough structure to state
    the Landauer bound: a state space, a one-step evolution, and an ambient
    temperature (Kelvin). -/
structure PhysicalSystem where
  /-- Type of physical states. -/
  state       : Type
  /-- Deterministic one-step evolution. -/
  evolution   : state → state
  /-- Ambient temperature in Kelvin. Must be positive. -/
  temperature : ℝ

/-- A discrete symbol alphabet with decidable equality. -/
structure DiscreteAlphabet where
  /-- The symbol type. -/
  sym : Type
  /-- Decidable equality on symbols — required for a honest-count classifier
      to be decidable. -/
  decEq : DecidableEq sym

/-- An alphabetizer for a physical system, carrying a universal interpreter,
    an encoder for physical states, and the alphabetizer function itself.

    The universal interpreter is intrinsic to the alphabet: given any program
    (as a word in the alphabet) and an encoded state, it produces the output
    word. The _closure_ condition A1 below says that the alphabetizer `f` is
    itself invokable as one such program — i.e. `f` admits a code `⌈f⌉` such
    that running `interp ⌈f⌉ (enc p)` recovers `f p`. -/
structure Alphabetizer (P : PhysicalSystem) (A : DiscreteAlphabet) where
  /-- A universal interpreter over the alphabet: `interp code input → output`. -/
  interp : List A.sym → List A.sym → List A.sym
  /-- Encoding of physical states into finite prefix words of the alphabet. -/
  enc    : P.state → List A.sym
  /-- The alphabetizer itself: physical state to output word. -/
  f      : P.state → List A.sym

/-- Five-bucket honest-count taxonomy, mirroring the session-247 classifier.
    A theorem is `genuine` if it does real mathematical work; `specified` if
    it is conditional-form (hypothesis-to-conclusion repackaging);
    `axiomDischarged` if the proof body directly invokes a named axiom;
    `vacuous` if it trivialises (exfalso-on-false-hypothesis or `True`
    conclusion); `unclassified` otherwise. -/
inductive ProofKind
  | genuine
  | specified
  | axiomDischarged
  | vacuous
  | unclassified
  deriving DecidableEq, Inhabited

/-- A decidable classifier that partitions derivations (finite words in the
    alphabet) into `ProofKind` buckets. Required to be decidable on the
    `.genuine` fibre so the "deficit = headline − genuine" count is
    computable at every build. -/
structure HonestClassifier (A : DiscreteAlphabet) where
  /-- The classifier. -/
  classify     : List A.sym → ProofKind
  /-- Decidability on the genuine fibre (sufficient for the 5-bucket count). -/
  decGenuine   : ∀ d, Decidable (classify d = ProofKind.genuine)

/-- An empirical benchmark entry: a prediction, a measurement, and the
    measurement's error bound. -/
structure BenchmarkExperiment where
  /-- Predicted value (output of the aware system). -/
  predicted  : ℝ
  /-- Measured value (external ground truth, e.g. PDG 2024). -/
  measured   : ℝ
  /-- Quoted error bound of the measurement (1σ or similar). -/
  errorBound : ℝ

/-- A finite, fixed, external benchmark against which the aware system's
    outputs must agree. -/
structure EmpiricalBenchmark where
  experiments : List BenchmarkExperiment
  nonempty    : experiments ≠ []

/-- **Definition 4.1 (Physical Aware System).** A 5-tuple of substrate,
    alphabet, alphabetizer, classifier, and benchmark. The paper's four
    conditions A1–A4 are predicates on this structure. -/
structure PhysicalAwareSystem where
  P          : PhysicalSystem
  A          : DiscreteAlphabet
  f          : Alphabetizer P A
  classifier : HonestClassifier A
  benchmark  : EmpiricalBenchmark

namespace PhysicalAwareSystem

variable (S : PhysicalAwareSystem)

/-- **A1 — Alphabetization closure.**

    The alphabetizer `f` is itself representable as a term (`code`) in its
    own alphabet: there exists a program word such that running the
    alphabet's universal interpreter on that word, with any encoded state
    as input, reproduces `f`'s output.

    This is the condition that dissolves Lerchner's mapmaker requirement:
    the mapmaker is not external to the system; it is a distinguished term
    of the system's own language. -/
def AlphabetizationClosure : Prop :=
  ∃ code : List S.A.sym, ∀ p : S.P.state,
    S.f.interp code (S.f.enc p) = S.f.f p

/-- **A2 — Thermodynamic grounding.**

    The ambient temperature is strictly positive (Landauer bound
    `E ≥ k_B · T · ln 2` is vacuous at T = 0 and nonsensical at T < 0).

    The full condition in the paper is the conjunction of (i) the Landauer
    lower bound on every irreversible symbol transition, and (ii) the
    Bekenstein upper bound on the information capacity of any bounded
    region. Both are physics-standard axioms; we encode the minimal
    positivity requirement here; the instance witness is the theorem
    `landauer_bekenstein_grounding` in `PhysProof.lean` (former axiom,
    retired s340), with the full bounds preserved in
    `Physics/Quantum/BekensteinBound.lean` and `Validation/LandauerTest.lean`. -/
def ThermodynamicGrounding : Prop :=
  0 < S.P.temperature

/-- **A3 — Honest self-accounting.**

    The classifier has actually produced at least one `.genuine` verdict —
    a non-vacuity condition. A trivial classifier that returns
    `.unclassified` for all derivations fails A3; PhysProof's
    `classify-proof-kind.py` satisfies it (676 genuine proofs at commit
    `ba817cd4`).

    The decidability-on-the-`.genuine`-fibre property is already structural
    (it is a field of `HonestClassifier`). The engineering invariant —
    that the classifier is re-run and published at every build — cannot be
    encoded as a Lean predicate and was asserted by
    `honest_count_pipeline_live_axiom` in the concrete PhysProof instance
    until its session-340 retirement to the stub-witness theorem
    `honest_count_pipeline_live`; it survives as an extra-Lean engineering
    invariant. -/
def HonestlyClassifies : Prop :=
  ∃ d : List S.A.sym, S.classifier.classify d = ProofKind.genuine

/-- **A4 — Empirical coupling.**

    The aware system's predictions agree with the external benchmark: for
    every experiment `e` in the benchmark, the absolute deviation between
    `e.predicted` and `e.measured` is bounded by `ε · e.errorBound`.

    The benchmark is fixed by commitment; multiple reinterpretations of the
    vehicle under different alphabets cannot simultaneously survive
    falsification against a rich enough benchmark (see paper §8).

    **Shape caveat (audit, session 612).** Reading `errorBound` as the
    experimental σ makes this predicate *unsatisfiable* for any real
    high-precision point prediction: the one genuinely Lean-derived
    prediction in `Validation/` (Rydberg 1S-2S) misses its measurement by
    ~1e11 σ, while for recorded constants the predicate collapses to the
    tautology `predicted = measured`. The honest intended-witness form is
    interval-membership (measured ∈ theory window) plus a *relative* budget
    (`|pred − meas| ≤ ε · |measured|`); both are realized in
    `PhysProof.Foundations.Awareness.Empirical`
    (`EmpiricallyAnchoredInterval`, `rydberg_relative_agreement`). This
    `def` is kept as the paper's stated A4 and as the stub-capstone target. -/
def EmpiricallyAnchored (ε : ℝ) : Prop :=
  ∀ e ∈ S.benchmark.experiments, |e.predicted - e.measured| ≤ ε * e.errorBound

/-- **Definition 4.2 (AWARENESS).**

    A system is `IsAware ε` just in case it jointly satisfies the four
    conditions of Definition 4.1 at error budget `ε`. The property entails
    no phenomenal property and claims no rank on a consciousness scale —
    paper V4.0 retired the earlier "strictly weaker than phenomenal
    consciousness" phrasing, since only the non-entailment half was ever
    proved (per-marker theorems in `Markers.lean`; the §4 negative
    propositions: AWARENESS ⇏ consciousness / sentience / moral
    patienthood / intentional agency). This is the DECLARED-grade
    predicate; its proved rich-grade counterpart and their strict
    ordering live in `Rich.lean` (`IsAwareRich`,
    `declared_strictly_below_rich`, s706). -/
def IsAware (ε : ℝ) : Prop :=
  AlphabetizationClosure S ∧
  ThermodynamicGrounding S ∧
  HonestlyClassifies S ∧
  EmpiricallyAnchored S ε

end PhysicalAwareSystem

end PhysProof.Awareness
