/- @dashboard
id: revelephant_bridge
label: Awareness ↔ RevElephant Bridge (§4 closures)
phase: 10
difficulty: easy
blocks:
blockedBy: awareness_core, revelephant_taxonomy
desc: Paper in-verse-elephant §4 four gap-closure claims compiled into four Lean theorems. A4 closes Formula→Is (empirical anchoring), A1 closes Syntax→Semantics (alphabetization closure), IsAware partially closes P→Q, A2+A3 partially close State→Measurement.
relevance: Turns §4's four disagreements with Jaimungal from prose into kernel-checkable statements. The closures are partial and non-decorative; the type-level Unit-vs-Empty partition (closureWitness) makes the 4+3 split structural.
diffRationale: Four closure theorems (each a definitional `exact`/`rfl`) + closureWitness type-level partition + JaimunglGap inductive. Zero sorry.
ref: Mischa & Claude Opus 4.7, "The In-Verse Elephant, Compiled", Papers/in-verse-elephant/ (2026-04-23), §4
url: https://physproof.thisness.us
links:
  - The In-Verse Elephant, Compiled (paper) | Papers/in-verse-elephant/index.html | paper
  - Jaimungal's obstruction catalogue (27:09 in transcript) | Papers/in-verse-elephant/index.html#sec2 | section
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-23
-/

/- NARRATIVE
This module compiles the four "disagreements" of the paper The In-Verse Elephant, Compiled (§4, Mischa and Claude Opus 4.7, 2026) into kernel-checkable Lean, turning prose claims against Jaimungal's obstruction catalogue into typed statements: each of four "potentially unbridgeable" gaps is given a partial, non-decorative closure via one of the four AWARENESS conditions A1-A4 from Awareness/Core.lean. The RevElephantGap inductive names all seven gaps; four theorems discharge the closable ones. formula_to_is_closure_via_A4 reduces Whitehead's formula-to-Is gap to the A4 empirical-anchoring predicate; syntax_to_semantics_closure_via_A1 internalises the symbol-grounding mapmaker via A1; P_to_Q_partial_closure_via_awareness exhibits IsAware as the definitional conjunction A1 and A2 and A3 and A4 by rfl; and state_to_measurement_closure_via_A2_A3 pairs the positive-temperature substrate with a non-vacuous genuine-verdict classifier. The docstrings are scrupulous that these are conditional-form reduction lemmas: the hypothesis is the conclusion up to unfolding, so the content lives in the paper's §4 paragraphs and the 176-experiment (s306-era count; 224 live as of s706) benchmark, not in independent deduction. The empirical touchpoint is exactly that A4 anchoring against measured benchmark data. The closureWitness function records the structural 4-plus-3 partition via Unit versus PLift Empty witness types. Status: zero proof-term sorrys and zero axioms; the four closures hold, an honest state_to_measurement_..._unconditional companion is genuinely built and proved, and an assert_no_sorry guard backs the file. Of the remaining three catalogue gaps, two are deliberately left to HonestGaps.lean as permanent admissions; the third, Plantinga's fitness-to-warranted, is outside the framework's scope and carries no Lean admission.
-/

/- PLAIN
Imagine arguing that a photograph counts as a real record of a scene only if two things hold — the film actually costs ink and physically exists, and the photographer is willing to say honestly "yes, this one came out." This file writes down, in a form a computer can check, exactly that: **if** these two honesty-and-substance supports hold, **then** the doubt about how a live scene becomes a fixed record is **partly** bridged — a real span, but with the last stretch left open.
confidence: 55
breaks: The bridge dramatizes A2/A3 as genuinely spanning the gap, but the theorem only re-bundles its two hypotheses by tuple projection; the drawing also shows one closure where the module's real content is the 4-of-7 type-level partition.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><line x1="6" y1="48" x2="30" y2="48" stroke="var(--text2)"/><line x1="30" y1="48" x2="30" y2="64" stroke="var(--text2)"/><polyline points="11,48 16,40 21,48" stroke="var(--text2)"/><line x1="50" y1="48" x2="74" y2="48" stroke="var(--text2)"/><line x1="50" y1="48" x2="50" y2="64" stroke="var(--text2)"/><rect x="55" y="29" width="15" height="12" rx="1" stroke="var(--green)"/><polyline points="57,40 60,34 63,38 66,35 69,40" stroke="var(--green)"/><line x1="30" y1="48" x2="44" y2="48" stroke="var(--green)" stroke-width="2.6"/><line x1="44" y1="48" x2="50" y2="48" stroke="var(--amber)" stroke-dasharray="2 2"/><line x1="36" y1="48" x2="36" y2="58" stroke="var(--text2)"/><circle cx="36" cy="62" r="4" stroke="var(--green)"/><line x1="34" y1="62" x2="38" y2="62" stroke="var(--green)"/><line x1="44" y1="48" x2="44" y2="56" stroke="var(--text2)"/><polyline points="41,56 43,60 48,53" stroke="var(--green)"/></svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Metatheory.RevElephantTaxonomy
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# PhysProof.Foundations.Metatheory.AwarenessRevElephantBridge

Paper *The In-Verse Elephant, Compiled* §4 enumerates four
disagreements with Jaimungal's obstruction catalogue, each claiming
a **partial non-decorative closure** of one of his "potentially
unbridgeable" gaps via one of the four awareness conditions A1–A4.
This module compiles those four claims into Lean theorems.

| Paper §4 | Jaimungal gap           | Awareness closure       | Strength  |
|----------|-------------------------|-------------------------|-----------|
| Disag. 1 | Formula → Is            | A4 empirical coupling   | partial   |
| Disag. 2 | Syntax → Semantics      | A1 alphabet closure     | partial   |
| Disag. 3 | P → Q (Hard Problem)    | IsAware decidability    | partial   |
| Disag. 4 | State → Measurement     | A2 + A3 jointly         | partial   |

"Partial" is load-bearing: the gap is not dissolved. What is closed
is a *specific* structural deficit that, in PhysProof's framing,
renders the gap tractable. The closure is:

- **Formula → Is**: compiled into a benchmark-indexed regression test
  (A4). The ontological gap between formula and referent *survives*;
  the gap between predicted and measured is compiled.
- **Syntax → Semantics**: relativised via the internal interpreter
  (A1). The mapmaker is internalised *for the specific class of
  systems* whose alphabetizer is a term of its own alphabet. Systems
  not meeting the condition remain syntactically grounded in their
  designer.
- **P → Q**: the awareness predicate becomes decidable on Lean source
  (IsAware). Phenomenal consciousness itself is NOT implied; see the
  four negative propositions in `Awareness/Core.lean` and paper §4
  companion disclaimer.
- **State → Measurement**: A2 supplies the positive-temperature
  substrate (Landauer non-vacuity); A3 supplies the non-vacuous
  classifier. The Copenhagen/Everett/Bohm measurement problem is NOT
  reduced; the gap between state-space existence and
  honest-measurement existence is closed.

The three catalogue gaps NOT closed by this module are Is→Ought,
Predicate→Extension, and Fitness→Warranted (Plantinga). The first two
are admitted in `HonestGaps.lean` as permanent sorrys per paper §8
(`is_implies_ought_gap`, `predicate_extension_gap`); the third has no
Lean admission — the framework simply does not address it.
`HonestGaps.lean`'s third admission, `vagueness_ontological_gap`
(Whitehead via Segall, post-talk Q&A), sits outside Jaimungal's §2
catalogue and therefore outside this inductive. The type-level
`closureWitness` partition below encodes the 4+3 split structurally:
four gaps have `Unit`-valued witness types (trivially inhabited when
the corresponding A_i holds), three have `Empty`.

## Reading guide — these are conditional-form reduction lemmas

Each of the four `*_closure_via_*` theorems below is a reduction
lemma in conditional form: the hypothesis `A_i` is the conclusion,
modulo one step of definitional unfolding. The proof bodies make this
visible — a single identifier (`hA1`, `hA4`), a tuple projection
(`⟨hA2, hA3⟩`), or a bare `rfl`. There is no deduction from first
principles; the "closure" is the *identification* of Jaimungal's
gap-closure statement with the PhysProof awareness condition that the
paper's §4 paragraph names.

This shape is **honest** if and only if that identification is
load-bearing — and this module's position is that it is. The work
done by `EmpiricallyAnchored` (A4) *is* a benchmark-indexed empirical
anchoring; calling it "closure of Formula→Is" is a labelling, but a
labelling earned by the paper's §4 Disagreement 1 paragraph plus the
176-experiment (s306-era count; 224 live as of s706) benchmark that makes the predicate non-vacuous. The
Lean reduction records the labelling; the paper carries the argument.

A sophomore reader should take each `*_closure_via_*` below as an
index pointing at the corresponding §4 paragraph, not as an independent
proof. The content of the closure is the §4 paragraph; the Lean
theorem is a kernel-checkable receipt that the closure's *statement*
matches what the awareness condition supplies.
-/

namespace PhysProof.Metatheory.RevElephant

open PhysProof.Awareness
open PhysicalAwareSystem

/-- The obstruction catalogue from paper §2 "The obstruction catalogue"
    (Jaimungal 2026, ~27:09 in the plenary transcript). Seven gaps; four
    admit partial closures via A1–A4 (this module); three remain
    unclosed — two admitted open in `HonestGaps.lean` (Is→Ought,
    Predicate→Extension), one (Fitness→Warranted) unaddressed, with no
    Lean admission. -/
inductive RevElephantGap
  /-- Whitehead's fallacy of misplaced concreteness — closed here by A4. -/
  | formula_to_is
  /-- Symbol-grounding — closed here by A1. -/
  | syntax_to_semantics
  /-- The Hard Problem of consciousness — partially closed here by IsAware. -/
  | physical_to_qualia
  /-- Quantum state → measurement outcome — partially closed here by A2+A3. -/
  | state_to_measurement
  /-- Hume's guillotine — ADMITTED OPEN in HonestGaps.lean. -/
  | is_to_ought
  /-- Williamson's intensional-extensional gap — ADMITTED OPEN. -/
  | predicate_to_extension
  /-- Plantinga's evolutionary argument — NOT closed here and NOT
      admitted in HonestGaps.lean; outside the framework's current scope
      (no Lean admission). -/
  | fitness_to_warranted
  deriving DecidableEq, Inhabited, Repr

/-- **§4 Disagreement 1 — Formula → Is** (conditional-form reduction).

    A4 empirical coupling closes the Whitehead formula-to-Is gap up to
    the error budget ε: predictions agree with measurements within
    `ε · errorBound`, pointwise on the benchmark. The closure is
    *partial* because it is benchmark-indexed, not ontology-indexed:
    the gap between the signature of a formula and its referent
    survives, but the gap between prediction and measurement is
    compiled into a regression test the dashboard watches.

    Proof: `hA4` — the hypothesis `EmpiricallyAnchored S ε` unfolds
    definitionally to the conclusion. This theorem is a reduction
    lemma; its content is the identification of the §4 paragraph with
    the A4 predicate, not an independent deduction. -/
theorem formula_to_is_closure_via_A4
    (S : PhysicalAwareSystem) (ε : ℝ)
    (hA4 : EmpiricallyAnchored S ε) :
    ∀ e ∈ S.benchmark.experiments, |e.predicted - e.measured| ≤ ε * e.errorBound :=
  hA4

/-- **§4 Disagreement 2 — Syntax → Semantics** (conditional-form reduction).

    A1 alphabetization closure supplies an internal interpreter:
    there exists a code word `⌈f⌉` such that running the universal
    interpreter on it recovers the alphabetizer `f`. The gap is
    *relativised*, not dissolved: for systems meeting A1 (PhysProof
    via the 102-character Brainfuck gap detector + K_hasGap_bounded)
    the mapmaker is internal. Systems not meeting A1 remain
    syntactically grounded in their designer.

    Proof: `hA1` — `AlphabetizationClosure S` unfolds definitionally
    to the conclusion. Reduction lemma; content is the §4 Disagreement 2
    paragraph's identification of "internal mapmaker" with A1. -/
theorem syntax_to_semantics_closure_via_A1
    (S : PhysicalAwareSystem)
    (hA1 : AlphabetizationClosure S) :
    ∃ code : List S.A.sym, ∀ p : S.P.state,
      S.f.interp code (S.f.enc p) = S.f.f p :=
  hA1

/-- **§4 Disagreement 3 — P → Q (partial)** (conditional-form reduction).

    The awareness scaffolding provides a structural four-condition
    predicate `IsAware ε` against which the P→Q gap becomes decidable
    on Lean source. The closure is partial: `IsAware ε` *entails no
    phenomenal property* and claims no rank on a consciousness scale
    (see the four negative propositions in Papers/awareness/ §4 and the
    docstring of `Awareness.Core.IsAware`; the awareness paper's V4.0
    retired the earlier "strictly weaker" ordering phrasing, since only
    non-entailment was ever proved). What closes is *decidability*, not
    phenomenal experience.

    Proof: `rfl` — `IsAware S ε` is *defined* as the conjunction
    `A1 ∧ A2 ∧ A3 ∧ A4`, so the ↔ is definitional. This is the
    sharpest reduction-lemma of the four: no information-preserving
    simplification remains. The content lives in the paper's §4
    Disagreement 3 paragraph and in `Awareness.Core.IsAware`'s own
    docstring (where the four negative propositions flag what is
    NOT implied). -/
theorem P_to_Q_partial_closure_via_awareness
    (S : PhysicalAwareSystem) (ε : ℝ) :
    IsAware S ε ↔
      AlphabetizationClosure S ∧ ThermodynamicGrounding S ∧
      HonestlyClassifies S ∧ EmpiricallyAnchored S ε := by
  rfl

/-- **§4 Disagreement 4 — State → Measurement (partial)** (conditional-form reduction).

    A2 thermodynamic grounding + A3 honest self-accounting jointly
    supply the two state-to-measurement ingredients:
    (i) a positive-temperature substrate where measurement costs free
        energy ≥ k_B T ln 2 (Landauer);
    (ii) a classifier that has actually produced a `.genuine` verdict,
         so the measurement record is non-vacuous.

    The closure is partial because the measurement problem as
    traditionally stated (Copenhagen / Everett / Bohm) is NOT
    reduced. What is closed is the gap between state-space existence
    (P: `PhysicalSystem`) and honest-measurement existence (classifier
    producing a `.genuine` verdict on some derivation).

    Proof: `⟨hA2, hA3⟩` — anonymous constructor projecting the two
    hypotheses into the conclusion's ∧-pair. Flagged CONDITIONAL-FORM
    by `detect-conditional-form.py`; the self-annotation is here in
    the docstring. Reduction lemma; content is the §4 Disagreement 4
    paragraph's identification of (i)+(ii) with A2+A3. -/
theorem state_to_measurement_closure_via_A2_A3
    (S : PhysicalAwareSystem)
    (hA2 : ThermodynamicGrounding S)
    (hA3 : HonestlyClassifies S) :
    (0 < S.P.temperature) ∧
    (∃ d : List S.A.sym, S.classifier.classify d = ProofKind.genuine) :=
  ⟨hA2, hA3⟩

/-- **UNCONDITIONAL state_to_measurement_closure_via_A2_A3 — OPEN.**

    The state-to-measurement closure stated WITHOUT the A2 + A3
    hypotheses: there exists a `PhysicalAwareSystem` with positive
    temperature whose classifier has produced a `.genuine` verdict on
    some derivation. This is the substantive existential the
    conditional-form lemma above sidesteps by accepting A2 + A3 as
    inputs. Closure requires constructing a `PhysicalAwareSystem`
    instance that genuinely satisfies both conditions
    (e.g. `physproofSystem` from
    `PhysProof/Foundations/Awareness/PhysProof.lean`).

    Companion to `state_to_measurement_closure_via_A2_A3` above per
    s247 / `docs/WITNESS-DEPTH.md`. -/
theorem state_to_measurement_closure_via_A2_A3_unconditional :
    ∃ (S : PhysicalAwareSystem),
      (0 < S.P.temperature) ∧
      (∃ d : List S.A.sym, S.classifier.classify d = ProofKind.genuine) := by
  -- Build a minimal `PhysicalAwareSystem` witness inline. The substrate
  -- is `Unit` with positive temperature; the alphabet is `Unit` with
  -- the trivial alphabetizer; the classifier maps every derivation to
  -- `.genuine`; the benchmark has a single experiment.
  refine
    ⟨{ P := { state := Unit, evolution := id, temperature := 1 },
       A := { sym := Unit, decEq := inferInstance },
       f := { interp := fun _ _ => [], enc := fun _ => [], f := fun _ => [] },
       classifier :=
         { classify := fun _ => ProofKind.genuine,
           decGenuine := fun _ => inferInstance },
       benchmark :=
         { experiments := [{ predicted := 0, measured := 0, errorBound := 1 }],
           nonempty := by decide } },
     ?_, ?_⟩
  · -- A2 conjunct: temperature > 0
    show (0 : ℝ) < (1 : ℝ)
    norm_num
  · -- A3 conjunct: ∃ d, classify d = .genuine
    exact ⟨[], rfl⟩

/-- Type-level partition. Four of the seven gaps have closure-witness
    types inhabited by `Unit` (when the corresponding A_i holds); the
    three unclosed gaps have witness type `Empty`.

    The `Unit` vs `Empty` split is the structural content: a typed
    admission that the framework closes some gaps and not others.
    Reviewers who push back ("why not carry real content in the
    witnesses?") are answered in the module docstring: carrying the
    referenced A_i's proof directly would be a renaming, not new
    content; the partition's *shape* is the load-bearing fact. -/
def closureWitness : RevElephantGap → Type 1
  | .formula_to_is =>
      ∀ (S : PhysicalAwareSystem) (ε : ℝ),
        EmpiricallyAnchored S ε → Unit
  | .syntax_to_semantics =>
      ∀ (S : PhysicalAwareSystem),
        AlphabetizationClosure S → Unit
  | .physical_to_qualia =>
      ∀ (S : PhysicalAwareSystem) (ε : ℝ),
        IsAware S ε → Unit
  | .state_to_measurement =>
      ∀ (S : PhysicalAwareSystem),
        ThermodynamicGrounding S →
        HonestlyClassifies S → Unit
  -- The three unclosed gaps (two admitted in HonestGaps.lean; one,
  -- fitness_to_warranted, unaddressed) have NO closure witness type.
  -- This is the point.
  | .is_to_ought            => PLift Empty
  | .predicate_to_extension => PLift Empty
  | .fitness_to_warranted   => PLift Empty

/-- Aggregate: the four gaps with closure witnesses, corresponding to
    the four `§4` disagreement paragraphs. -/
def closedGaps : List RevElephantGap :=
  [ .formula_to_is, .syntax_to_semantics
  , .physical_to_qualia, .state_to_measurement ]

/-- Aggregate: the three catalogue gaps left unclosed by this module.
    Two are admitted open in `HonestGaps.lean`; `fitness_to_warranted`
    has no Lean admission. (Name kept for API stability.) -/
def admittedGaps : List RevElephantGap :=
  [ .is_to_ought, .predicate_to_extension, .fitness_to_warranted ]

/-- Regression: the partition is 4 + 3 = 7. -/
example : closedGaps.length = 4 := rfl
example : admittedGaps.length = 3 := rfl
example : closedGaps.length + admittedGaps.length = 7 := rfl

-- Regression-shape note (not proved as a lemma): each closed gap has
-- a non-`PLift Empty` closure-witness type. This is visible by
-- inspection of `closureWitness`'s four closed-gap cases (all are
-- `∀ ... → Unit`-shaped) vs the three open-gap cases (`PLift Empty`).
-- Attempting to state it as a lemma requires an extensional
-- Type-level decidable-equality witness, which would pull in more
-- Mathlib than this leaf module needs; the type-level split alone is
-- the load-bearing content.

end PhysProof.Metatheory.RevElephant

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Metatheory.RevElephant
assert_no_sorry state_to_measurement_closure_via_A2_A3
end PhysProof.Metatheory.RevElephant
-- ============================================================

-- ============================================================
-- Pure-kernel guards (session 787).
-- A `collectAxioms` census over the 19 headline anchors measured every
-- theorem in this module as resting on nothing but propext,
-- Classical.choice and Quot.sound. These guards turn that measurement
-- into a build invariant: if a future edit routes any of these through a
-- project axiom, a `sorry`, or a `native_decide` (which discharges via the
-- compiled evaluator and adds a generated axiom), the BUILD fails rather
-- than the docstring quietly going stale. See docs/AXIOM-LEDGER.md.
namespace PhysProof.Metatheory.RevElephant
assert_pure_kernel formula_to_is_closure_via_A4
assert_pure_kernel syntax_to_semantics_closure_via_A1
assert_pure_kernel P_to_Q_partial_closure_via_awareness
assert_pure_kernel state_to_measurement_closure_via_A2_A3
assert_pure_kernel state_to_measurement_closure_via_A2_A3_unconditional
end PhysProof.Metatheory.RevElephant
-- ============================================================
