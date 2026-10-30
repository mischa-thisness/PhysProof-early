/- @dashboard
id: living_network
label: Living Network (add, retract, no circular support)
phase: 10
difficulty: easy
blocks: tao_math2_compiled
blockedBy:
witness_level: intended
domain: metamathematics
desc: Slide 24 of Terence Tao's Math 2.0 lecture (Caltech, 2026-10-09) describes the Integrated Explicit Analytic Number Theory Network as a living "spreadsheet" combining interconnected results "that can be updated in real time by adding results to, or removing from, the network". This module models such a network as results with one premise set each: a result is supported when it is present and all its premises are supported (least fixed point, an inductive predicate). Three properties are proved for this model; Tao states no closure property, so they belong to the model, not to the slide. Adding results never invalidates anything (monotonicity; it holds by construction, because no result in the model refutes or conflicts with another). Removing a result invalidates exactly the supported results that depend on it, transitively (retraction_local and its converse retraction_kills_dependents, combined in retraction_iff and supported_diff_iff). And no result on a cycle of premises is supported: a self-justifying loop is never certified (support implies accessibility, and accessibility forbids cycles). Because each result has one premise set, this holds even when the result's other premises are grounded; with alternative derivations, only support derived through the cycle would be excluded. PhysProof's warrant-empty bucket is an analogue of retraction for axioms: it holds out the declarations whose transitive axiom closure contains a currently declared kernel-refuted axiom (refutation artifacts excluded).
relevance: Slide 22 lists collating many research papers into a larger living network among Tao's examples of Math 2.0 usage of AI, with the IEANTN as an initial attempt. In this model three closure properties make the support relation predictable under adding and removing: adding cannot remove support, removing affects exactly the dependents, and loops support nothing. The third (no circular support) is the formal counterpart of the statement-verification protocol's circularity check (AGENTS.md cites session 151, where a strategy for cpt_implies_equal_masses assumed its own conclusion), with one seam: the check rejects a proof strategy and session 151 left the statement open, while in the model a result has a single premise set, so a circular one leaves the result itself unsupported.
diffRationale: An inductive Supported predicate; monotonicity and retraction locality by induction on it (Relation.ReflTransGen.head for the dependency path); the converse (removal invalidates every dependent) by Relation.ReflTransGen.head_induction_on, giving retraction_iff and supported_diff_iff; no circular support through Acc and core's Acc.transGen. Zero sorrys, zero axioms.
ref: Tao, "Math 2.0", Caltech (2026-10-09), slides 22 and 24; Tao, ICERM talk "The Integrated Explicit Analytic Number Theory Network" (2026-05-15), as summarized on his AI-views page
url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
links:
  - Math 2.0, Compiled (companion paper) | https://physproof.thisness.us/math-2-0 | paper
  - Tao, Math 2.0 (Caltech 2026 slides) | https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf | paper
  - Terence Tao on AI (living summary) | https://teorth.github.io/tao-web/ai-views.html | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-11
-/

/- NARRATIVE
Slide 22 lists, among Tao's examples of "Math 2.0" usage of AI, "Collating many
research papers into a larger living network", adding that the Integrated
Explicit Analytic Number Theory Network "is an initial attempt at such a
network". Slide 24 describes that network as a living "spreadsheet" combining
interconnected results "that can be updated in real time by adding results to,
or removing from, the network."

Make that literal. Each result has one set of premises. A result is SUPPORTED
in a network when it is present and every premise is supported: the least
fixed point of that rule, written as an inductive predicate so that support
must be built up from results with no outstanding premises. Three properties
follow in this model. Tao states none of them; they make the support relation
predictable under adding and removing, in a model with no negative
information.

Adding never invalidates (`Supported.mono`): a result supported in a network
stays supported in any larger one. This is the ordinary monotonicity of
derivation, and here it holds by construction: no result in the model refutes
or conflicts with another, so the model cannot express an addition that ought
to invalidate something. It also means that adding a mis-stated result makes
its consequences supported, and nothing in the model detects that. The summary
page's account of Tao's May 2026 ICERM report on this network names that
hazard: models "will cheerfully prove spectacular results from a subtly
mis-stated hypothesis" (the page's paraphrase, from auto-generated captions).

Removing is local, and in this model exact. If removing `x` costs the network
a result `r`, then `r` depends on `x` through a chain of premises
(`retraction_local`); results that do not depend on `x` survive
(`supported_after_retraction`). Conversely, every result that depends on `x`
is lost (`retraction_kills_dependents`), so for a supported result, being lost
and depending on `x` are equivalent (`retraction_iff`), and the results
supported after the removal are exactly those supported before that do not
depend on `x` (`supported_diff_iff`). The converse is one of two places where
one premise set per result does the work (the other is no circular support,
below): a real result with a second, independent proof would survive the loss
of a premise that only one of its proofs uses.

No result on a cycle of premises is ever supported (`no_circular_support`):
support implies accessibility in the premise relation, and an accessible
element cannot reach itself. With one premise set per result this is strong:
a result on a cycle is unsupported even when its other premises are grounded
(the inline test on `groundedLoopDeps` checks one such case). With
alternative derivations, only support derived through the cycle would be
excluded; a result could sit on a cycle and still be supported through
another derivation.

Two of these properties have counterparts in this repository's own
procedures. No circular support is the formal counterpart of the
statement-verification protocol's circularity check (AGENTS.md cites session
151, where a strategy for cpt_implies_equal_masses assumed its own
conclusion). That counterpart has a seam: the check rejects a proof strategy,
not the statement, and session 151 left cpt_implies_equal_masses open and
planned a new strategy. The model gives each result a single premise set, so
there a circular premise set leaves the result itself unsupported, with no
other strategy to try.

The warrant-empty bucket of the honest-count framework is an analogue of
retraction for axioms: it holds out the declarations whose transitive axiom
closure contains a currently declared kernel-refuted axiom (refutation
artifacts excluded). The analogy has two seams. A refutation is
an addition (a kernel proof against the axiom), which this model can
represent only as removing the axiom from the network. And the bucket's
membership is fixed by its own definition, not by the theorems here.

The model has one premise set per result, no notion of proof strength
(support is yes or no), no negative information, and reads support as
derivability from what is present, not truth; all four choices are named in
the module docstring.
-/

/- PLAIN
Picture a spreadsheet where every cell is a mathematical result and some cells are computed from others. Put in a new result and nothing that already worked breaks. Delete a result and the cells that go red are exactly the ones that were, directly or through a chain, computed from it; everything else stays green. And a cell whose formula leads, directly or through a chain, back to itself is never green, even if the formula also uses solid cells (each cell has a single formula here). Those three rules make it predictable what an edit does to the rest of the network. They are proved for this model of a network; Tao's slide describes the network but states no such rules.
confidence: 83
breaks: each result here has exactly one list of premises; a real result can have several independent proofs, so deleting one premise need not kill it, and a result with one circular proof and one sound proof is fine, while here any loop through its premises leaves it unsupported. A new result here can only add support, never refute an old one; a counterexample has to be entered as deleting the result it refutes. And the spreadsheet picture hides that "supported" means only "derivable from what is present", not "true": adding a mis-stated result turns everything built on it green.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="60" r="5" stroke="var(--green)"/>
  <circle cx="40" cy="60" r="5" stroke="var(--red)" stroke-dasharray="2 2"/>
  <circle cx="28" cy="36" r="5" stroke="var(--red)"/>
  <circle cx="56" cy="36" r="5" stroke="var(--green)"/>
  <circle cx="40" cy="14" r="5" stroke="var(--red)"/>
  <path d="M19 56 L 25 40" stroke="var(--text2)"/>
  <path d="M37 56 L 31 40" stroke="var(--red)"/>
  <path d="M31 32 L 37 18" stroke="var(--red)"/>
  <path d="M53 32 L 43 18" stroke="var(--text2)"/>
  <path d="M20 60 L 52 38" stroke="var(--text3)" stroke-dasharray="1.5 3"/>
</svg>
-/

/- REFERENCES
PAPER: Tao, "Math 2.0", AIM Public Lecture Series, Caltech (2026-10-09)
  url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
  "Slide 22: 'Collating many research papers into a larger living network. (The Integrated Explicit Analytic Number Theory Network is an initial attempt at such a network.)' Slide 24: the IEANTN as a living 'spreadsheet' combining interconnected results 'that can be updated in real time by adding results to, or removing from, the network'."

PAPER: Tao, "Terence Tao on AI in mathematics (and beyond)", living summary, last updated 2026-10-09
  url: https://teorth.github.io/tao-web/ai-views.html
  "Part III: the May 2026 ICERM progress report on the IEANTN (formalization as a spectrum of quality tiers; autoformalization as an error-detector, since models 'will cheerfully prove spectacular results from a subtly mis-stated hypothesis', the page's paraphrase from auto-generated captions) and the September 2026 IPAM report. The page was compiled and drafted by an AI assistant, then reviewed and corrected by Tao; only its quoted text is treated here as Tao's wording. Cited through the summary; the talks were not watched for this module."
-/

import Mathlib.Data.Set.Insert
import Mathlib.Logic.Relation
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.LivingNetwork

Slide 24 of Tao's *Math 2.0* lecture: a network of results that can be updated
by adding or removing results. Companion paper: *Math 2.0, Compiled*
(`Papers/math-2-0/`, V1.0, `/math-2-0`). The closure properties below are proved for the
model set up here; the slide describes the network and states none of them.

## The setting

`deps : R → Set R` gives each result its premises; `A : Set R` is the set of
results currently in the network. `Supported deps A r` is the least predicate
with: `r ∈ A` and every premise of `r` supported ⇒ `r` supported.

## Main results

| Theorem | Reading |
|---|---|
| `Supported.mono` | adding results never invalidates anything (by construction: no negative information) |
| `retraction_local` | removing `x` invalidates only results that depend on `x` |
| `supported_after_retraction` | results independent of `x` survive its removal |
| `retraction_kills_dependents` | removing `x` invalidates every result that depends on `x` |
| `retraction_iff` | a supported result is lost on removing `x` iff it depends on `x` |
| `supported_diff_iff` | support after removing `x` = support before, minus the dependents of `x` |
| `no_circular_support` | no result on a cycle of premises is supported, whatever its other premises |

## Modelling choices, named

* One premise set per result: no alternative derivations. This is what makes
  removal invalidate every dependent (`retraction_kills_dependents`); a real
  result with two independent proofs survives the loss of a premise that
  only one of its proofs uses. The same choice makes cycle membership fatal:
  a result whose premises lead back to itself is unsupported even when its
  other premises are grounded, which is why `no_circular_support` holds for
  any cycle in the premise relation and whatever is present. With
  alternative derivations, only support derived through the cycle would be
  excluded.
* No negative information: no result refutes, conflicts with or defeats
  another. The rule mentions the network only positively, so
  `Supported.mono` holds by construction (the ordinary monotonicity of
  derivation), and the model cannot express an addition that ought to
  invalidate something. A refutation, such as a kernel refutation of an
  axiom, has to be modelled as removing the refuted result, which
  `retraction_iff` then covers.
* No notion of proof strength: support is yes or no.
* Support is derivability from what is present, not truth: adding a
  mis-stated result makes its consequences supported, and nothing in the
  model detects it.
-/

namespace PhysProof.ProofEconomy

variable {R : Type*}

/-- `Supported deps A r`: `r` is present in `A` and all its premises are
    supported, built up from results with no outstanding premises. -/
inductive Supported (deps : R → Set R) (A : Set R) : R → Prop
  | intro {r : R} : r ∈ A → (∀ d ∈ deps r, Supported deps A d) → Supported deps A r

/-- `DependsOn deps r d`: `d` is a direct premise of `r`. -/
def DependsOn (deps : R → Set R) (r d : R) : Prop := d ∈ deps r

/-- **Adding results never invalidates anything.** A result supported in `A`
    stays supported in any `A' ⊇ A`. This holds by construction: `A` occurs
    only positively in the rule defining `Supported`, because the model has no
    result that refutes or conflicts with another. -/
theorem Supported.mono {deps : R → Set R} {A A' : Set R} (h : A ⊆ A') {r : R}
    (hs : Supported deps A r) : Supported deps A' r := by
  induction hs with
  | intro hr _ ih => exact .intro (h hr) ih

/-- **Retraction is local.** If removing `x` costs the network the result `r`,
    then `r` depends on `x` through a (possibly empty) chain of premises. -/
theorem retraction_local {deps : R → Set R} {A : Set R} {x r : R}
    (hs : Supported deps A r) :
    ¬ Supported deps (A \ {x}) r → Relation.ReflTransGen (DependsOn deps) r x := by
  induction hs with
  | @intro r hr _ ih =>
    intro hn
    by_cases hrx : r = x
    · rw [hrx]
    · have hbad : ∃ d ∈ deps r, ¬ Supported deps (A \ {x}) d := by
        by_contra hall
        apply hn
        refine .intro ⟨hr, hrx⟩ ?_
        intro d hd
        by_contra hnd
        exact hall ⟨d, hd, hnd⟩
      obtain ⟨d, hd, hnd⟩ := hbad
      exact Relation.ReflTransGen.head hd (ih d hd hnd)

/-- **Results independent of `x` survive its removal.** -/
theorem supported_after_retraction {deps : R → Set R} {A : Set R} {x r : R}
    (hs : Supported deps A r) (hind : ¬ Relation.ReflTransGen (DependsOn deps) r x) :
    Supported deps (A \ {x}) r := by
  by_contra hn
  exact hind (retraction_local hs hn)

/-- **Removal invalidates every dependent.** If `r` depends on `x` through a
    (possibly empty) chain of premises, then `r` is not supported once `x` is
    removed, whatever else is present. This is the converse of
    `retraction_local`. It rests on one premise set per result: a result has
    no second route around a missing premise. -/
theorem retraction_kills_dependents {deps : R → Set R} {A : Set R} {x r : R}
    (hdep : Relation.ReflTransGen (DependsOn deps) r x) :
    ¬ Supported deps (A \ {x}) r := by
  induction hdep using Relation.ReflTransGen.head_induction_on with
  | refl =>
    intro hs
    cases hs with
    | intro hx _ => exact hx.2 (Set.mem_singleton x)
  | head hrd _ ih =>
    intro hs
    cases hs with
    | intro _ hall => exact ih (hall _ hrd)

/-- **Retraction, both directions.** For a result supported in `A`, removing
    `x` costs the network that result exactly when it depends on `x` through a
    (possibly empty) chain of premises. -/
theorem retraction_iff {deps : R → Set R} {A : Set R} {x r : R}
    (hs : Supported deps A r) :
    ¬ Supported deps (A \ {x}) r ↔ Relation.ReflTransGen (DependsOn deps) r x :=
  ⟨retraction_local hs, retraction_kills_dependents⟩

/-- **What survives a removal, exactly.** A result is supported after `x` is
    removed iff it was supported before and does not depend on `x`. -/
theorem supported_diff_iff {deps : R → Set R} {A : Set R} {x r : R} :
    Supported deps (A \ {x}) r ↔
      Supported deps A r ∧ ¬ Relation.ReflTransGen (DependsOn deps) r x :=
  ⟨fun h => ⟨h.mono (fun y (hy : y ∈ A \ {x}) => hy.1),
      fun hdep => retraction_kills_dependents hdep h⟩,
   fun h => supported_after_retraction h.1 h.2⟩

/-- Support implies accessibility: there is no infinite descending chain of
    premises below a supported result. -/
theorem Supported.acc {deps : R → Set R} {A : Set R} {r : R} (hs : Supported deps A r) :
    Acc (fun d r => DependsOn deps r d) r := by
  induction hs with
  | intro _ _ ih => exact Acc.intro _ (fun d hd => ih d hd)

/-- An accessible element is not related to itself. -/
theorem acc_not_self {β : Type*} {rel : β → β → Prop} {a : β} (h : Acc rel a) : ¬ rel a a := by
  induction h with
  | intro x _ ih => exact fun hxx => ih x hxx hxx

/-- **No circular support.** A result that reaches itself through a nonempty
    chain of premises is never supported, whatever is present. Its other
    premises being grounded does not help: it rests on one premise set per
    result, so no derivation of the result avoids the cycle. -/
theorem no_circular_support {deps : R → Set R} {A : Set R} {r : R}
    (hcyc : Relation.TransGen (fun d r => DependsOn deps r d) r r) : ¬ Supported deps A r :=
  fun hs => acc_not_self hs.acc.transGen hcyc

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (Supported.mono)
#check (retraction_local)
#check (retraction_iff)
#check (supported_diff_iff)
#check (no_circular_support)

/-- A two-result loop: each is the other's only premise. -/
def loopDeps : Bool → Set Bool := fun b => {!b}

/-- **Non-vacuity.** Both results present, neither supported: the loop
    justifies nothing. -/
example : ∀ b, ¬ Supported loopDeps Set.univ b := by
  intro b
  apply no_circular_support
  exact Relation.TransGen.tail
    (Relation.TransGen.single (show DependsOn loopDeps (!b) b by simp [DependsOn, loopDeps]))
    (show DependsOn loopDeps b (!b) by simp [DependsOn, loopDeps])

/-- A loop with a grounded base underneath: `0` and `1` each have premises
    `{the other, 2}`, and `2` has no premises. -/
def groundedLoopDeps : Fin 3 → Set (Fin 3) := fun i =>
  if i = 0 then {1, 2} else if i = 1 then {0, 2} else ∅

/-- **Cycle membership is fatal, even over a grounded base.** All three results
    present: the base `2` is supported, yet `0` and `1`, which also rest on
    `2`, are not, because each lies on the cycle `0 → 1 → 0`. -/
example : Supported groundedLoopDeps Set.univ 2 ∧
    ¬ Supported groundedLoopDeps Set.univ 0 ∧ ¬ Supported groundedLoopDeps Set.univ 1 := by
  have h01 : DependsOn groundedLoopDeps 0 1 := by simp [DependsOn, groundedLoopDeps]
  have h10 : DependsOn groundedLoopDeps 1 0 := by simp [DependsOn, groundedLoopDeps]
  refine ⟨.intro trivial (fun d hd => by simp [groundedLoopDeps] at hd), ?_, ?_⟩
  · exact no_circular_support (Relation.TransGen.tail (Relation.TransGen.single h10) h01)
  · exact no_circular_support (Relation.TransGen.tail (Relation.TransGen.single h01) h10)

/-- A chain `true ← false` with `false` an axiom-like base: `true` is supported
    when both are present. -/
def chainDeps : Bool → Set Bool := fun b => if b then {false} else ∅

example : Supported chainDeps Set.univ true := by
  refine .intro trivial (fun d hd => ?_)
  have hd' : d = false := by simpa [chainDeps] using hd
  rw [hd']
  exact .intro trivial (fun e he => by simp [chainDeps] at he)

/-- **Non-vacuity of the converse.** Removing the base `false` invalidates its
    dependent `true`. -/
example : ¬ Supported chainDeps (Set.univ \ {false}) true :=
  retraction_kills_dependents
    (Relation.ReflTransGen.single (show DependsOn chainDeps true false by simp [DependsOn, chainDeps]))

/-- **Non-vacuity of locality.** Removing the top result `true` leaves the base
    `false`, which does not depend on it, supported. -/
example : Supported chainDeps (Set.univ \ {true}) false := by
  refine supported_diff_iff.2 ⟨.intro trivial (fun e he => by simp [chainDeps] at he), ?_⟩
  intro hdep
  rcases Relation.ReflTransGen.cases_head hdep with h | ⟨c, hc, _⟩
  · exact Bool.false_ne_true h
  · simp [DependsOn, chainDeps] at hc

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ProofEconomy
assert_no_sorry Supported.mono
assert_no_sorry retraction_local
assert_no_sorry supported_after_retraction
assert_no_sorry retraction_kills_dependents
assert_no_sorry retraction_iff
assert_no_sorry supported_diff_iff
assert_no_sorry Supported.acc
assert_no_sorry acc_not_self
assert_no_sorry no_circular_support
assert_pure_kernel Supported.mono
assert_pure_kernel retraction_local
assert_pure_kernel supported_after_retraction
assert_pure_kernel retraction_kills_dependents
assert_pure_kernel retraction_iff
assert_pure_kernel supported_diff_iff
assert_pure_kernel Supported.acc
assert_pure_kernel acc_not_self
assert_pure_kernel no_circular_support
end PhysProof.ProofEconomy
-- ============================================================
