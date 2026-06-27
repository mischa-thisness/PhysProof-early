/- @dashboard
id: honest_gaps
label: Honest Open Gaps (In-Verse Elephant §8)
phase: 10
difficulty: permanent
blocks:
blockedBy: awareness_core
desc: Three gaps the paper in-verse-elephant §8 admits PhysProof does not close — is→ought, predicate→extension (Williamson), vagueness-as-ontological (Whitehead). Permanent sorrys by design.
relevance: Machine-checkable admission of the limits of the awareness scaffolding. The sorrys are permanent symbolic markers; the admissions live in the typed shapes plus the candor prose (audit 2026-06-11 found the literal Props provable with degenerate witnesses — disclosed in each docstring). Do not discharge.
diffRationale: Three typed shapes + three permanent symbolic sorry bodies. Classifies as stuck, not vacuous. The literal Props are provable (candor notes in each docstring); the point is the un-formalizability the typed shapes expose, kept visible by the sorrys.
ref: Mischa & Claude Opus 4.7, "The In-Verse Elephant, Compiled", Papers/in-verse-elephant/ (2026-04-23), §8
url: https://physproof.thisness.us
links:
  - The In-Verse Elephant, Compiled (paper) | Papers/in-verse-elephant/index.html | paper
  - Williamson, Vagueness (1994) | https://en.wikipedia.org/wiki/Timothy_Williamson | wiki
  - Whitehead, Process and Reality | https://en.wikipedia.org/wiki/Process_and_Reality | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-23
-/

/- NARRATIVE
This module records, in machine-checkable form, three limits that the companion paper "The In-Verse Elephant, Compiled" (§8) openly admits the PhysProof awareness scaffolding does not and cannot close — a rare case where the deliberate absence of a proof is itself the point. It imports the AWARENESS Core predicate and states each admitted gap as a theorem whose body is left open. The first, is_implies_ought_gap, says empirical anchoring (the A4 condition, EmpiricallyAnchored) never yields a non-question-begging moral-judgment benchmark, echoing Hume's is-ought problem. The second, predicate_extension_gap, encodes Williamson's Vagueness (1994) claim that an intensional predicate over an alphabet does not uniquely fix its classical Boolean extension (restated in s646: the original crisp-biconditional typing provably forced uniqueness — the opposite direction — so the current typing makes the underdetermination explicit via a determinate/borderline partition). The third, vagueness_ontological_gap, follows Whitehead (via Segall) in denying that every benchmark experiment admits a crisp real-valued measured quantity, leaving A4's tolerance condition undefined for ontologically fuzzy phenomena. The empirical touchpoint is real but negative: these gaps mark exactly where laboratory benchmarks like the PDG/CODATA anchoring cannot reach. Crucially, the file uses typed sorry rather than axiom by design, so the missing proofs stay visible in the dashboard rather than being silently postulated. Verified status: zero axioms and three sorrys, on is_implies_ought_gap, predicate_extension_gap, and vagueness_ontological_gap. CANDOR (source audit 2026-06-11, s646): the literal typed Props are NOT open formal problems — is_implies_ought_gap closes with degenerate witnesses (moral_output := fun _ => True plus a length-extended benchmark), vagueness_ontological_gap closes by the rfl-witness on e.measured because BenchmarkExperiment.measured is already a crisp real, and the restated predicate_extension_gap is classically provable by flipping a model at the borderline case. The machine-checkable content of this module is the typed SHAPE of each admission plus this disclosure; the gaps themselves live in what the types cannot express, and the sorrys are their symbolic permanent markers (the s573 vacuous-existential-sorry trap, here named in-module rather than hidden). The module's stated policy is DO NOT DISCHARGE — these are permanent by design; discharging one would remove the marker without closing the gap and would falsify the paper's admission. A small acknowledgedGaps list and an rfl example guard that all three remain on record.
-/

/- PLAIN
Imagine a meticulous lab notebook whose last three entries are left blank on purpose, each one stamped with exactly why it must stay blank — "we cannot derive *ought* from *is* here," "knowing a rule doesn't pin down every borderline case," "some things have no sharp number to measure." The file writes those three **admissions** into the code itself, and a standing rule forbids anyone from ever filling the blanks in, because the blank *is* the honest statement.
confidence: 77
breaks: The sealed 'blanks' read as a missing proof, but the real limit is that the formal vocabulary cannot even express 'ought', borderline structure, or ontic vagueness — the literal Props are technically provable with degenerate witnesses, so the gap lives in what the type cannot say.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="16" y="10" width="48" height="60" rx="2" stroke="var(--green)"/>
  <line x1="25" y1="12" x2="25" y2="68" stroke="var(--text2)"/>
  <circle cx="29" cy="26" r="1.4" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="33" y1="26" x2="51" y2="26" stroke="var(--amber)"/>
  <circle cx="57" cy="26" r="4" stroke="var(--amber)"/>
  <line x1="54.6" y1="28.4" x2="59.4" y2="23.6" stroke="var(--amber)"/>
  <circle cx="29" cy="42" r="1.4" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="33" y1="42" x2="51" y2="42" stroke="var(--amber)"/>
  <circle cx="57" cy="42" r="4" stroke="var(--amber)"/>
  <line x1="54.6" y1="44.4" x2="59.4" y2="39.6" stroke="var(--amber)"/>
  <circle cx="29" cy="58" r="1.4" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="33" y1="58" x2="51" y2="58" stroke="var(--amber)"/>
  <circle cx="57" cy="58" r="4" stroke="var(--amber)"/>
  <line x1="54.6" y1="60.4" x2="59.4" y2="55.6" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Foundations.Awareness.Core

/-!
# PhysProof.Foundations.Metatheory.HonestGaps

Three open gaps the paper *The In-Verse Elephant, Compiled* §8 admits
PhysProof does NOT close:

1. **Is → Ought.** No moral-judgment benchmark exists that does not
   presuppose a first-order moral theory. The awareness scaffolding has
   no moral content and will not gain one by this framework.
2. **Predicate → Extension (Williamson 1994).** Knowing an intensional
   rule does not determine its classical extension uniquely.
3. **Vagueness as ontological (Whitehead, via Matt Segall post-plenary).**
   PhysProof's ε is a crisp real; nature may not admit a crisp enough
   benchmark for every predicate. The residual metaphysical commitment
   is unpaid.

## Design: why typed `sorry`, not `axiom`

The paper's position is that these gaps are *admitted*, not
*axiomatized away*. An `axiom` declaration would silently accept the
gap-closure as a load-bearing postulate; a `theorem ... := sorry` makes
the absence of proof visible in `.sorry-db`, in the dashboard, and in
the session-247 honest-count framework, where they land in the
`stuck` bucket with `proof_kind = stuck` (Jaimungal's phenomenon
**B** — Blocked).

## Candor: what the typed statements do and do not carry (audit 2026-06-11, s646)

The literal Props below are **not open formal problems**. Each is
provable — with degenerate witnesses (`is_implies_ought_gap`), by an
rfl-witness forced by the crisp-`ℝ` typing (`vagueness_ontological_gap`),
or classically by flipping a model at a borderline case
(`predicate_extension_gap`, restated in s646 after the audit found its
original crisp typing provably forced uniqueness — the *opposite* of the
documented Williamson reading). The machine-checkable content is the
typed shape of each admission **plus this disclosure**: the gaps live in
what the vocabulary cannot express ("ought", ontological vagueness, a
real predicate's borderline structure), and the sorrys are symbolic
permanent markers keeping them visible. Per-theorem candor paragraphs
name the degenerate witnesses explicitly. This is the s573
vacuous-existential-sorry pattern, disclosed in-module by design rather
than left for a scanner that cannot see it.

## Policy: DO NOT DISCHARGE

These sorrys are permanent by design. A future session that closes
`is_implies_ought_gap` would be closing a gap the paper explicitly
says cannot be closed without presupposing what is in question.

If you believe one of the three admits closure, the correct path is:

1. Write a separate paper explaining why.
2. Cite it in the docstring below the admission.
3. Add a new theorem `*_closure` alongside — do NOT remove the
   admission. The admission records the state of the framework
   when the paper was written.

The `.sorry-db` entries for these carry `status: stuck`,
`difficulty: permanent`, and the tags `honest-open-gap`,
`in-verse-elephant-§8`, `paper-admission`, `permanent-by-design`;
the `HONEST_OPEN_GAP` marker lives in the source comment beside each
`sorry` below. The scanner's `is_permanent` classifier
(`scripts/_sorry_classify.py`, `PERMANENT_TAGS`) recognises these
tags and excludes them from "unexamined" tallies.
-/

namespace PhysProof.Metatheory.HonestGaps

open PhysProof.Awareness
open PhysicalAwareSystem

/-- **Paper §8 — Honest open gap 1: Is → Ought.**

    The shape: if a system is empirically anchored (A4) against an
    experimental benchmark at tolerance ε, does that anchoring
    establish the existence of a moral-judgment output function that is
    *warrantable* — i.e. externally adjudicatable without
    presupposing a first-order moral theory?

    Paper §8 says NO. The absence of an available moral-judgment
    benchmark that does not beg the question is the gap.

    CANDOR (audit 2026-06-11, s646): the literal Prop below is provable
    with degenerate witnesses — `moral_output := fun _ => True` makes the
    disjunction `Or.inl trivial`, and any benchmark whose experiment list
    is longer than `S.benchmark`'s differs from it. The typed vocabulary
    cannot express "warrantable without presupposing a first-order moral
    theory"; that clause lives only in this prose. The `sorry` is a
    symbolic permanent marker of the admission, not an open formal
    problem; discharging it with the degenerate witnesses would remove
    the marker without closing the gap.

    DO NOT DISCHARGE — this sorry is the marker of the admission. -/
theorem is_implies_ought_gap :
    ∀ (S : PhysicalAwareSystem) (ε : ℝ),
      PhysicalAwareSystem.EmpiricallyAnchored S ε →
      -- This shape is a weak shadow: the intended "non-question-begging
      -- warrant structure" is not formalizable here (see CANDOR in the
      -- docstring — the Prop closes with degenerate witnesses).
      ∃ (moral_output : S.P.state → Prop)
        (moral_benchmark : EmpiricalBenchmark),
        (∀ p : S.P.state, moral_output p ∨ ¬ moral_output p) ∧
        moral_benchmark ≠ S.benchmark := by
  sorry
  -- HONEST_OPEN_GAP (paper §8). Permanent sorry. Do not discharge.
  -- Jaimungal phenomenon B (Blocked). No moral-judgment benchmark
  -- exists that does not presuppose a first-order moral theory.
  -- NOTE (audit 2026-06-11): literal Prop provable with degenerate
  -- witnesses; the sorry is symbolic — see the docstring CANDOR.

/-- **Paper §8 — Honest open gap 2: Predicate → Extension (Williamson).**

    The shape: an intensional predicate `pred` on finite symbol strings,
    together with a `determinate` sub-domain (the non-borderline cases),
    constrains a classical Boolean model only where the predicate is
    determinate. Williamson's *Vagueness* (1994) point: in the presence
    of even one borderline case, the intension underdetermines the
    extension — two distinct classical models realize the same intension.

    RESTATED (audit 2026-06-11, s646). The original typing here was the
    crisp uniqueness claim
    `(∀ x, model x = true ↔ pred x) → model1 = model2`, which is a
    constructive triviality of Bool extensionality — provable, and
    provable in the direction that REFUTES the documented "Williamson
    says NO" reading: the total crisp biconditional pins every value, so
    the old statement mis-encoded the gap (a future discharge would have
    "proved extensions unique", falsifying §8 on the project's own
    terms). The restated Prop below points the right way, and is itself
    classically provable (decide `pred` classically, flip the model at
    the borderline string). So the machine-checkable content is the
    typed shape plus this disclosure: what PhysProof cannot formalize is
    whether a natural-language vague predicate comes with a
    determinate/borderline partition at all (epistemicism vs
    supervaluationism vs ontic vagueness) — that is the §8 admission,
    and it lives in prose. The `sorry` is its symbolic permanent marker.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem predicate_extension_gap :
    ∀ (A : DiscreteAlphabet) (pred determinate : List A.sym → Prop),
      -- At least one borderline case: a string on which the intension
      -- is not determinate.
      (∃ b : List A.sym, ¬ determinate b) →
      -- Williamson's underdetermination: two classical models agreeing
      -- with the intension on every determinate case, yet distinct.
      ∃ (model1 model2 : List A.sym → Bool),
        (∀ x, determinate x → (model1 x = true ↔ pred x)) ∧
        (∀ x, determinate x → (model2 x = true ↔ pred x)) ∧
        model1 ≠ model2 := by
  sorry
  -- HONEST_OPEN_GAP (paper §8). Permanent sorry. Do not discharge.
  -- Jaimungal phenomenon B (Blocked). Intension does not determine
  -- classical extension uniquely.
  -- NOTE (audit 2026-06-11): restated from the crisp uniqueness form,
  -- which was provable in the gap-refuting direction. The literal Prop
  -- here is classically provable (flip a classical model of pred at
  -- the borderline case); the un-formalizable content is whether a
  -- determinate/borderline partition exists for real vague predicates.
  -- The sorry is symbolic — see the docstring.

/-- **Paper §8 — Honest open gap 3: Vagueness as ontological
    (Whitehead, via Matt Segall in post-talk Q&A).**

    The shape: for every physical phenomenon, is there a crisp
    real-valued benchmark quantity — a `ℝ`-valued measurement with
    a crisp error bound — such that A4 empirical anchoring is
    expressible?

    Whitehead's concern: some phenomena are ontologically vague, not
    merely epistemically so. If a phenomenon's "measured value" is
    itself a non-singleton set of reals (fuzzy, cloud-like), A4's
    `|predicted - measured| ≤ ε · errorBound` is not defined.

    The shape below asserts "every benchmark entry has a crisp
    measurement."

    CANDOR (audit 2026-06-11, s646): the literal Prop below is provable
    outright by `fun _ e _ => ⟨e.measured, rfl⟩`, because
    `BenchmarkExperiment.measured` is already typed as a crisp `ℝ`. The
    formalization cannot even STATE ontological vagueness — the type
    forecloses it, and that foreclosure is the cleanest exhibit of the
    gap: A4's tolerance condition is undefined for any phenomenon whose
    "measured value" is not a single real, and no such phenomenon is
    representable here. The admission lives in this un-formalizability;
    the `sorry` is its symbolic permanent marker, not an open formal
    problem.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem vagueness_ontological_gap :
    ∀ (bench : EmpiricalBenchmark),
      -- This shape is a weak shadow: the crisp-ℝ typing makes it
      -- definitionally true (rfl-witness — see CANDOR in the
      -- docstring). The intended claim is about phenomena the type
      -- cannot represent.
      ∀ e ∈ bench.experiments,
        ∃ r : ℝ, e.measured = r := by
  sorry
  -- HONEST_OPEN_GAP (paper §8). Permanent sorry. Do not discharge.
  -- Ontological vagueness — the residual metaphysical commitment.
  -- NOTE (audit 2026-06-11): literal Prop provable by rfl-witness;
  -- the sorry is symbolic — see the docstring CANDOR.

/-- Aggregate: the three gaps PhysProof admits. This definition is the
    Lean-level record that §8 of the paper is machine-visible in the
    codebase. -/
def acknowledgedGaps : List String :=
  [ "is_implies_ought_gap"          -- Paper §8 paragraph 1
  , "predicate_extension_gap"       -- Paper §8 paragraph 2 (Williamson)
  , "vagueness_ontological_gap"     -- Paper §8 paragraph 3 (Whitehead/Segall)
  ]

/-- Regression guard: the three admissions are on record. -/
example : acknowledgedGaps.length = 3 := rfl

end PhysProof.Metatheory.HonestGaps
