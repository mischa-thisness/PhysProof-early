/- @dashboard
id: awareness_rich_classifier
label: AWARENESS · rich A3 — behaviourally surjective five-bucket classifier
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_capstone, awareness_rich_witness
witness_level: intended
desc: A3 at the rich witness grade — a REAL in-Lean classifier (bfClassify) that sorts BF programs into the five ProofKind buckets by their observed behaviour, proved surjective onto ALL five buckets with concrete program witnesses. The stub classifier's range is {genuine, unclassified}; stub_classifier_not_surjective proves it fails the rich grade.
relevance: Core A3 is one .genuine fibre — satisfiable by a classifier that says "genuine" once and nothing else. A3Rich demands full range: every honest-count bucket is REACHABLE, so the classifier is a real partition, not a rubber stamp. The Python pipeline's runtime semantics stays the disclosed extra-Lean boundary (Searle boundary, per the s340 note); what moves in-kernel is that the rich system's classifier demonstrably distinguishes all five verdict classes on real programs.
diffRationale: One behavioural classifier over decodeProgram + bfRunOnInput, the A3Rich predicate, five witness lemmas (decide +kernel since s787 — they were native_decide on the false premise that WF-recursive bfParse is kernel-irreducible; it blocks the elaborator's whnf, not the kernel's evaluator), the generic A3Rich→A3 bridge, and the stub-exclusion theorem. All pure-kernel. NOTE: the planned generated live-count drift-lock file was deliberately NOT built — locking live JSON counts into Lean breaks the build on every session's recount; the honest lock is the classifier's own surjectivity, which is drift-proof.
ref: PROTOCOLS.md § Honest-Count Framework (session 247); PhysProof.lean A3 permanent-boundary note; docs/WITNESS-DEPTH.md
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
-/

/- NARRATIVE
Core A3 (HonestlyClassifies) asks for one .genuine verdict — the stub passes with
a classifier defined to answer .genuine on [] and .unclassified elsewhere, a
two-bucket rubber stamp. This module states what a classifier must do to deserve
the name at the rich grade: realize EVERY bucket of the five-bucket honest-count
taxonomy on real inputs. bfClassify is a genuine behavioural classifier over the
rich alphabet: decode the word as a BF program (through the verified bfParse),
run it through the fuel-bounded interpreter on two probe inputs, and sort by
observed behaviour — empty program → vacuous (no content); halts silently →
axiomDischarged (asserts, exhibits nothing); output tracks input → genuine (does
work responsive to premises); halts with input-independent output → specified
(fixed conclusion regardless of premises); unparseable or fuel-exhausted →
unclassified. The mapping of behaviour classes to bucket NAMES is an analogy of
the session-247 taxonomy, stated as such in every docstring — the load-bearing
theorem is bfClassify_surjective: all five buckets are inhabited by concrete
programs ([], '+', '.', ',.', '+[]'), so the classifier is a real partition with
full range. The mirror theorem stub_classifier_not_surjective proves the declared
capstone's classifier CANNOT reach .vacuous — the stub fails the rich A3, so
A3Rich (like A1Rich) is a type-level stub/rich separation, not a docstring one.
Honest boundaries, restated: (1) the Python pipeline's runtime semantics
(classify-proof-kind.py actually running at every build) remains the disclosed
permanent extra-Lean boundary — no Lean predicate reaches it; (2) the five
witness lemmas were native_decide, justified in-file by the claim that
well-founded-recursive bfParse is kernel-irreducible — session 787 measured that
claim and it is false: decide +kernel closes all five with axiom traces reading
exactly propext, Classical.choice, Quot.sound. WF recursion blocks the
elaborator's definitional unfolding (so plain decide fails) but not the kernel's
own evaluator. All five now carry assert_pure_kernel, so A3's surjectivity lock
no longer places the Lean compiler inside the trusted base; (3) the planned
"generated drift-lock file binding live .proof-kind-summary.json counts" from
the design was REJECTED during implementation: hard-coding live counts into a
Lean file breaks the build at every recount — a lock that fires on honest
drift is a false alarm, not a falsifier. The drift-proof lock is surjectivity.
-/

/- PLAIN
The old inspector's report card had two possible grades and one of them was
never used: "pass" for the empty page, "shrug" for everything else. The new
inspector actually runs each kitchen and hands out all five grades the rulebook
defines: an empty kitchen (no dish at all), a kitchen that claims a dish but
serves nothing, one that serves the same plate no matter what you order, one
that genuinely cooks what you ask for, and one that never finishes. We prove
there is a real kitchen behind **every** grade — the report card uses its whole
alphabet — and that the old inspector provably could not hand out the "empty
kitchen" grade at all.
confidence: 80
breaks: the five grades are named after the honest-count buckets by analogy of behaviour, not by a proof that program behaviour and proof-classification coincide; and the real production inspector (the Python pipeline) still lives outside the kernel — that boundary is disclosed, not closed.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="10" width="20" height="26" rx="2" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <text x="18" y="26" font-size="9" fill="var(--text2)" stroke="none" text-anchor="middle">2</text>
  <rect x="42" y="8" width="30" height="62" rx="2" stroke="var(--green)"/>
  <g stroke="none" fill="var(--green)">
    <circle cx="49" cy="17" r="2.6"/>
    <circle cx="49" cy="29" r="2.6"/>
    <circle cx="49" cy="41" r="2.6"/>
  </g>
  <g stroke="none" fill="var(--amber)">
    <circle cx="49" cy="53" r="2.6"/>
    <circle cx="49" cy="63" r="2.6"/>
  </g>
  <g stroke="var(--text2)" stroke-width="1.4">
    <line x1="55" y1="17" x2="67" y2="17"/>
    <line x1="55" y1="29" x2="67" y2="29"/>
    <line x1="55" y1="41" x2="67" y2="41"/>
    <line x1="55" y1="53" x2="67" y2="53"/>
    <line x1="55" y1="63" x2="67" y2="63"/>
  </g>
  <path d="M28 23 q8 0 12 8" stroke="var(--red)"/>
  <line x1="36" y1="27" x2="40" y2="31" stroke="var(--red)"/>
  <line x1="40" y1="27" x2="36" y2="31" stroke="var(--red)"/>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import PhysProof.Foundations.Awareness.RichWitness
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.RichClassifier

**Rich A3 — full-range honest classification.** Core A3 asks for one `.genuine`
verdict; `A3Rich` asks the classifier to realise **all five** `ProofKind`
buckets on real inputs.

**The behavioural taxonomy** (an analogy of the session-247 buckets, named as
such): for a decoded BF program run on the probe inputs `[]` and `[7]`,

| behaviour | bucket |
|---|---|
| empty program | `vacuous` — no content |
| halts, no output | `axiomDischarged` — asserts, exhibits nothing |
| halts, output tracks input | `genuine` — work responsive to premises |
| halts, input-independent output | `specified` — fixed conclusion |
| unparseable / fuel-exhausted | `unclassified` |

**What separates stub from rich.** The stub classifier's range is
`{genuine, unclassified}` (two buckets, one of them by fiat on `[]`);
`stub_classifier_not_surjective` proves `.vacuous` is unreachable for it.
`bfClassify_surjective` exhibits all five buckets. As with `A1Rich`, the
stub/rich distinction is now a difference of *provable propositions*.

**Boundary unchanged.** The live Python pipeline's runtime semantics remains
the disclosed permanent extra-Lean boundary (PhysProof.lean:299-307).
-/

namespace PhysProof.Awareness

open PhysicalAwareSystem

/-- Fuel policy for classification probes: linear in program length, constant
    base — enough for the tiny probe inputs; a loop that survives it is
    classified `unclassified` (fuel-exhaustion is an observed behaviour, not
    an error). Design commitment, named openly like the `bfFuelPolicy`. -/
def bfClassifyFuel (prog : List BFInstruction) : Nat := prog.length * 25 + 300

/-- **The behavioural five-bucket classifier** over the rich byte alphabet.
    Decodes through the verified `bfParse` and sorts by observed behaviour on
    the probe inputs `[]` and `[7]`. See the module docstring for the
    behaviour↔bucket table and its (openly analogical) relation to the
    session-247 honest-count taxonomy. -/
def bfClassify (d : List UInt8) : ProofKind :=
  match decodeProgram d with
  | none => ProofKind.unclassified
  | some prog =>
    if prog = [] then ProofKind.vacuous
    else
      match bfRunOnInput prog [] (bfClassifyFuel prog),
            bfRunOnInput prog [7] (bfClassifyFuel prog) with
      | some o₀, some o₁ =>
        if o₀ = [] then ProofKind.axiomDischarged
        else if o₀ ≠ o₁ then ProofKind.genuine
        else ProofKind.specified
      | _, _ => ProofKind.unclassified

/-- The rich classifier, packaged for the `PhysicalAwareSystem` assembly.
    Decidability on the `.genuine` fibre is inherited from `ProofKind`'s
    derived `DecidableEq` — genuinely computable, unlike the ℝ-comparison
    classical instances in `Separation.lean`. -/
def bfClassifier : HonestClassifier bfAlphabet where
  classify := bfClassify
  decGenuine := fun _ => inferInstance

/-! ## The rich A3 predicate -/

/-- **A3 at the rich witness grade**: the classifier realises every bucket of
    the five-bucket taxonomy — a real partition with full range, not a
    rubber stamp. Strictly stronger than Core A3 (`HonestlyClassifies`),
    which asks only for the `.genuine` fibre to be inhabited. -/
def A3Rich (S : PhysicalAwareSystem) : Prop :=
  ∀ k : ProofKind, ∃ d : List S.A.sym, S.classifier.classify d = k

/-- Rich A3 implies Core A3 — instantiate at `.genuine`. -/
theorem A3Rich.toHonestlyClassifies {S : PhysicalAwareSystem} (h : A3Rich S) :
    PhysicalAwareSystem.HonestlyClassifies S :=
  h ProofKind.genuine

/-! ## Surjectivity: all five buckets are inhabited by concrete programs

Witness programs (as byte words of their BF source):
`[]` (empty), `","` `"."` = `[44, 46]` (echo one byte), `"."` = `[46]`
(constant output), `"+"` = `[43]` (halt silently), `"+[]"` = `[43, 91, 93]`
(diverge).

Trust base, corrected in session 787. These five were `native_decide`, and this
paragraph used to justify that by asserting "`bfParse` is well-founded-recursive,
so the kernel CANNOT reduce it". That justification was false, and the five
witnesses are the proof: `decide +kernel` closes every one of them, and the
re-proved axiom traces read exactly `[propext, Classical.choice, Quot.sound]`.
Well-founded recursion blocks *definitional* unfolding in the elaborator's
`whnf`, which is why plain `decide` is not enough — but `decide +kernel` hands
the `Decidable` instance to the kernel's own evaluator, which gets there. So the
five below are now kernel-checked, and A3's surjectivity lock no longer puts the
Lean compiler inside the trusted base. The genuinely compiler-trusted material
in this project's BF subtree is the *fuelled interpreter* runs (thousands of
steps), not these short parses. -/

/-- The empty word classifies `vacuous`. -/
theorem bfClassify_vacuous : bfClassify [] = ProofKind.vacuous := by
  decide +kernel

/-- The echo program `,.` classifies `genuine` — its output tracks its input. -/
theorem bfClassify_genuine : bfClassify [44, 46] = ProofKind.genuine := by
  decide +kernel

/-- The constant program `.` classifies `specified` — same output either way. -/
theorem bfClassify_specified : bfClassify [46] = ProofKind.specified := by
  decide +kernel

/-- The silent program `+` classifies `axiomDischarged` — halts, shows nothing. -/
theorem bfClassify_axiomDischarged : bfClassify [43] = ProofKind.axiomDischarged := by
  decide +kernel

/-- The divergent program `+[]` classifies `unclassified` — outlives its fuel. -/
theorem bfClassify_unclassified : bfClassify [43, 91, 93] = ProofKind.unclassified := by
  decide +kernel

/-- **Full range.** Every `ProofKind` bucket is realised by a concrete
    program — the rich classifier's five-bucket taxonomy is genuinely
    five-bucket. This is the drift-proof A3 lock: it binds the classifier's
    range to the taxonomy by kernel-checkable behaviour, not by live counts. -/
theorem bfClassify_surjective :
    ∀ k : ProofKind, ∃ d : List UInt8, bfClassify d = k := by
  intro k
  cases k with
  | genuine => exact ⟨[44, 46], bfClassify_genuine⟩
  | specified => exact ⟨[46], bfClassify_specified⟩
  | axiomDischarged => exact ⟨[43], bfClassify_axiomDischarged⟩
  | vacuous => exact ⟨[], bfClassify_vacuous⟩
  | unclassified => exact ⟨[43, 91, 93], bfClassify_unclassified⟩

/-! ## The stub fails the rich grade (pure-kernel) -/

/-- **The declared capstone's classifier is not surjective**: its range is
    `{genuine, unclassified}` by construction (`[] ↦ genuine`, else
    `unclassified`), so `.vacuous` is unreachable. Together with
    `stub_fails_A1Rich` (RichWitness.lean), the stub now provably fails TWO
    of the rich conditions — the witness-depth gap widens as a theorem. -/
theorem stub_classifier_not_surjective :
    ¬ ∀ k : ProofKind, ∃ d : List physproofSystem.A.sym,
        physproofSystem.classifier.classify d = k := by
  intro h
  obtain ⟨d, hd⟩ := h ProofKind.vacuous
  cases d with
  | nil => exact ProofKind.noConfusion hd
  | cons a l => exact ProofKind.noConfusion hd

/-- The stub therefore fails `A3Rich` outright. -/
theorem stub_fails_A3Rich : ¬ A3Rich physproofSystem :=
  stub_classifier_not_surjective

-- Inline probes (CLAUDE.md Core Principle 6).
#check bfClassify_surjective
#check stub_fails_A3Rich
example : PhysicalAwareSystem.HonestlyClassifies physproofSystem := ⟨[], rfl⟩
example : bfClassifier.classify ([44, 46] : List UInt8) = ProofKind.genuine :=
  bfClassify_genuine

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards.
-- The five witness lemmas + surjectivity ride native_decide
-- (bfParse is WF-recursive; parse_unary's own idiom, disclosed).
-- The stub-exclusion pair avoids the parser and is pure-kernel.
namespace PhysProof.Awareness
assert_no_sorry bfClassify_vacuous
assert_no_sorry bfClassify_genuine
assert_no_sorry bfClassify_specified
assert_no_sorry bfClassify_axiomDischarged
assert_no_sorry bfClassify_unclassified
assert_no_sorry bfClassify_surjective
assert_no_sorry A3Rich.toHonestlyClassifies
assert_no_sorry stub_classifier_not_surjective
assert_no_sorry stub_fails_A3Rich
assert_pure_kernel A3Rich.toHonestlyClassifies
assert_pure_kernel stub_classifier_not_surjective
assert_pure_kernel stub_fails_A3Rich
-- s787: kernel-checked via `decide +kernel`; purity now build-enforced.
assert_pure_kernel bfClassify_vacuous
assert_pure_kernel bfClassify_genuine
assert_pure_kernel bfClassify_specified
assert_pure_kernel bfClassify_axiomDischarged
assert_pure_kernel bfClassify_unclassified
end PhysProof.Awareness
-- ============================================================
