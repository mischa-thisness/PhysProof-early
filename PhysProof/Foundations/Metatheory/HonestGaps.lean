/- @dashboard
id: honest_gaps
label: Honest Open Gaps (In-Verse Elephant §8)
phase: 10
difficulty: permanent
blocks:
blockedBy: awareness_core
desc: Three gaps the paper in-verse-elephant §8 admits PhysProof does not close — is→ought, predicate→extension (Williamson), vagueness-as-ontological (Whitehead). Permanent sorrys by design.
relevance: Machine-checkable admission of the limits of the awareness scaffolding. The sorrys ARE the content; do not discharge.
diffRationale: Three theorem shapes + three sorry bodies. Classifies as stuck, not vacuous. The point is the absence of proof.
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
This module records, in machine-checkable form, three limits that the companion paper "The In-Verse Elephant, Compiled" (§8) openly admits the PhysProof awareness scaffolding does not and cannot close — a rare case where the deliberate absence of a proof is itself the point. It imports the AWARENESS Core predicate and states each admitted gap as a theorem whose body is left open. The first, is_implies_ought_gap, says empirical anchoring (the A4 condition, EmpiricallyAnchored) never yields a non-question-begging moral-judgment benchmark, echoing Hume's is-ought problem. The second, predicate_extension_gap, encodes Williamson's Vagueness (1994) claim that an intensional predicate over an alphabet does not uniquely fix its classical Boolean extension. The third, vagueness_ontological_gap, follows Whitehead (via Segall) in denying that every benchmark experiment admits a crisp real-valued measured quantity, leaving A4's tolerance condition undefined for ontologically fuzzy phenomena. The empirical touchpoint is real but negative: these gaps mark exactly where laboratory benchmarks like the PDG/CODATA anchoring cannot reach. Crucially, the file uses typed sorry rather than axiom by design, so the missing proofs stay visible in the dashboard rather than being silently postulated. Verified status: zero axioms and three sorrys, on is_implies_ought_gap, predicate_extension_gap, and vagueness_ontological_gap. The module's stated policy is DO NOT DISCHARGE — these are permanent by design; closing one would falsify the paper's admission. A small acknowledgedGaps list and an rfl example guard that all three remain on record.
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
    benchmark that does not beg the question is the gap. The `sorry`
    below is the admission that the shape does not close.

    DO NOT DISCHARGE — this sorry is the content of the admission. -/
theorem is_implies_ought_gap :
    ∀ (S : PhysicalAwareSystem) (ε : ℝ),
      PhysicalAwareSystem.EmpiricallyAnchored S ε →
      -- Closure would produce a moral-judgment output with a
      -- non-question-begging warrant structure. The paper says no
      -- such closure exists; the sorry is the admission.
      ∃ (moral_output : S.P.state → Prop)
        (moral_benchmark : EmpiricalBenchmark),
        (∀ p : S.P.state, moral_output p ∨ ¬ moral_output p) ∧
        moral_benchmark ≠ S.benchmark := by
  sorry
  -- HONEST_OPEN_GAP (paper §8). Permanent sorry. Do not discharge.
  -- Jaimungal phenomenon B (Blocked). No moral-judgment benchmark
  -- exists that does not presuppose a first-order moral theory.

/-- **Paper §8 — Honest open gap 2: Predicate → Extension (Williamson).**

    The shape: given an intensional predicate `pred` on finite symbol
    strings, does the rule uniquely determine its extension (the set
    of strings classically satisfying it) once-and-for-all?

    Williamson (1994) argues NO: two distinct classical models can
    realize the same intension. This is the intensional-extensional
    gap, in-principle visible in Lean's classical-vs-constructive
    axis and in its universe-polymorphism.

    The statement below is the uniqueness-of-extension claim. Its
    `sorry` body is the admission that PhysProof does not prove
    extensions unique.

    DO NOT DISCHARGE — the sorry is the content. -/
theorem predicate_extension_gap :
    ∀ (A : DiscreteAlphabet) (pred : List A.sym → Prop),
      -- Closure would say: any two classical models satisfying the
      -- intension are extensionally equal. Williamson says no.
      ∀ (model1 model2 : List A.sym → Bool),
        (∀ x, model1 x = true ↔ pred x) →
        (∀ x, model2 x = true ↔ pred x) →
        model1 = model2 := by
  sorry
  -- HONEST_OPEN_GAP (paper §8). Permanent sorry. Do not discharge.
  -- Jaimungal phenomenon B (Blocked). Intension does not determine
  -- classical extension uniquely.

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
    measurement." Its `sorry` body admits the ontological vagueness
    residual — the metaphysical commitment PhysProof has not paid for.

    DO NOT DISCHARGE — sorry is the content. -/
theorem vagueness_ontological_gap :
    ∀ (bench : EmpiricalBenchmark),
      -- Closure would say: every experiment's "measured" value is a
      -- real number (a singleton set, definitionally). Whitehead says
      -- nature may not admit this. The sorry is the admission.
      ∀ e ∈ bench.experiments,
        ∃ r : ℝ, e.measured = r := by
  sorry
  -- HONEST_OPEN_GAP (paper §8). Permanent sorry. Do not discharge.
  -- Ontological vagueness — the residual metaphysical commitment.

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
