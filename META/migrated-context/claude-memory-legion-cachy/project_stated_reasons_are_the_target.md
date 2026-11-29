---
name: stated_reasons_are_the_target
description: "s787/s788 — in-file \"X because Y\" justifications are the highest-yield audit target (4 false on execution, 1 wearing the word 'checked'); s820 adds the complementary half — a stated reason that is TRUE is a specification of its own repair"
metadata: 
  node_type: memory
  type: project
  originSessionId: 2cddd38e-7be1-4d47-a9f6-0f9c8f275be3
  modified: 2026-08-05T19:55:52.970Z
---

Session 787 set out to count uncounted axioms and instead refuted **four
technical justifications written in the source**, none of which had ever been
executed by anyone, including their authors.

| Stated reason, verbatim from source | Verdict on execution |
|---|---|
| "`bfParse` is well-founded-recursive, so the kernel cannot reduce it" (RichClassifier, RichWitness) | Half true. Blocks the *elaborator's* `whnf`, so plain `decide` fails — but `decide +kernel` closes all 7 sites in ~1s. |
| BF runs at 1200–1250 fuel are past kernel reach (GapCorrectnessComputation) | False. **Fuel is an upper bound, not a step count.** Plain `decide` + `maxRecDepth`, ~1s, zero axioms. |
| Gribov holds "for any topology τ (representing Sobolev)" | **False, and the axiom was inconsistent** — `False` derivable. Live 548 sessions. |
| `Nat.choose 5 2 = 10` needs `native_decide` | False; `decide` and `rfl` both work. |

**Why:** a docstring is a proposition and *nothing in the build checks it*. A
justification written once at the moment of difficulty hardens into a fact that
every later reader inherits instead of tests. I repeated the fuel error myself in
a commit message one hour before measuring that it was wrong — inheriting the
file's own prose rather than running the test.

**How to apply:** when auditing, grep for in-file sentences of the form "X
because Y" where Y is a technical claim and no test in the tree exercises Y —
"the kernel cannot", "requires", "is not possible", "would time out", "blocked
by". Spend the five minutes to *run* Y. Prefer a build-enforced guard
(`assert_pure_kernel`, `assert_no_sorry`, `assert_not_axiom`) over any sentence:
that is the only kind of claim that cannot go stale silently. Logged as process
experiment `pexp-787-01`, metric `stated_reason_refutation_rate`, direction
**higher**, recheck s790 — falsifier: if 4+ of the next 5 such sentences hold up,
this was one lucky afternoon, not a property of the codebase.

**s788 — fifth sighting, and the pattern's worst form: the parenthetical
"(checked: …)".** s787's own containment report claimed "no live declaration's
closure contains BOTH axioms **(checked**: …)". A whole-environment
`collectAxioms` sweep found **two** — `parallelTransport_const_loop` and
`holonomyGroup_one_mem` — so two theorems were vacuous while the record said the
blast radius was zero. Three things make this the sharpest instance yet:

1. **The word "checked" did the damage.** An unqualified claim invites a check; a
   claim wearing the word *checked* forecloses it. Treat "(checked: …)",
   "verified", "confirmed" in prose as **higher**-priority audit targets than
   bare claims, not lower.
2. **The refuting sentence was already in the same repository**, 300 lines below
   — the theorem's own docstring says "applies `horizontalLift_unique` to show
   the chosen lift from `horizontalLift_exists` agrees", i.e. it names both
   axiom carriers in English. The claim was written from the *design* (the call
   graph as imagined) instead of the *code*.
3. **Its home was an open governance proposal**, not a docstring — the document
   the decision would be made from. Audit stated reasons in `.proposals.json`
   and commit messages, not only in `.lean` prose.

**s820 — the complementary half: a stated reason that is TRUE is a specification
of its own repair.** s787/s788 trained the reflex "verify the justification".
s820 found that stopping at verification leaves most of the value on the table.
`spectralLaplace`'s docstring (WickRotation.lean) says the kernel routes through
the expensive *measurable* functional calculus **"because the indicator cutoff
makes the kernel discontinuous at 0"**. That claim is **true**. Read as an
excuse it is a dead end; read as a spec it says *supply a bounded CONTINUOUS
symbol agreeing with `e^{-τλ}` on `[0,∞)` and the expensive route is
unnecessary.* Clamping instead of cutting — `laplaceKernelC τ λ = exp(-τ·max(λ,0))`
— did exactly that, and dropped the **refuted** axiom
`weighted_stepFun_L2_convergence` (s800/s801: entails `False`) out of the closure
of the entire Wightman→Euclidean decay chain, which is the named referent road
for the #1 Clay target. 13 declarations, all pure kernel, one sitting.

Two riders worth keeping:

1. **Same three words, two different walls.** The s797 audit note 400 lines below
   gives *"the Laplace kernel's indicator cutoff is discontinuous"* as the reason
   the **Borel-grade port** is blocked — the port that would retire the all-sets
   `Eall` hypothesis and its CH vacuity (s733). Two audits two sessions apart
   filed one lock as two problems. When a stated reason recurs verbatim in an
   unrelated context, that is a hint it is a *shared cause*, not a coincidence.
2. **The staleness direction s787 missed.** Both in-file sentences called the
   dependency "the documented **Mathlib-debt** axiom". True when written;
   s800 refuted the axiom and the prose never moved. **Refuted ≠ open**, and
   nothing distinguishes them in any report — a theorem carrying a refuted axiom
   is warrant-empty, not merely unproved. Grep candidate: any declaration whose
   closure holds a refuted axiom while its docstring says "debt".

Logged as `pexp-820-01`, metric `stated_reason_as_specification`, recheck ~s823.
Falsifier: sweep in-file "because" justifications on axiom-carrying declarations;
if the fraction naming a *removable* obstruction is near chance, s820 was one
lucky sentence, not a class.

Practical notes: `decide +kernel` beats plain `decide` when well-founded
recursion blocks definitional unfolding; `set_option maxRecDepth` is **trust-free**
(unlike `native_decide` it adds no axiom); `norm_num` has no `Nat.choose`
extension. Related: [[axiom_set_consistency_is_unchecked]],
[[native_decide_axioms_uncounted]], [[false_axiom_class]],
[[docstring_is_a_proposition]], [[statement_bugs]].
