# Session 903 — 2026-09-08 — resuming the run a dead battery interrupted

## Goal

Resume the session a power loss cut off, and finish what it was doing.

The interrupted run was executing `META/audit-2026-09-03/INTEGRATION-PROMPT.md`,
which decomposes the 2026-09-01→09-08 papers-and-source audit into eleven
batches. It had landed the first two items of Batch 1 — the soundness batch — in
commit `d00cc333b` on 2026-09-07 and stopped there. Batch 1's remaining six
items, S3 through S8 of the audit's §1.1 table, were untouched.

**Outcome: 3 of 6 repaired and green, 3 filed as decisions with kernel-checked
evidence.** Two axioms retired, two unsatisfiable premises removed, eleven
theorems that were vacuously true made contentful. And a finding about the
audit itself: it identified every defect correctly and prescribed a repair that
does not work in four cases out of six.

## Where the interrupted session stopped

Nothing recorded this, so it had to be reconstructed. `git log` ended at
`a1d69174e`; `activity.log` showed daemon telemetry resuming after the reboot
and no cognitive events since; `.session-loop-state.json` said 902.

The signal that mattered was `.proposals.json`: `prop-2026-09-04-001` and
`-09-05-001` both still read `open`, three days after their work landed. So the
queue could not be trusted to say what had shipped — only the tree could.
Grepping for live `axiom` declarations settled it: two gone, three still
standing, and the `@[implemented_by]` pair still attached. That is the resume
point.

Both proposals are now marked approved with notes naming the authorising
directive and the commit that executed them.

## Method: re-verify before repairing

The integration prompt's own per-batch protocol opens with *"re-verify before
editing — the tree moved during and after the audit."* Six units, one agent
each, read-only on the repository, every claim required to be a compiled Lean
probe rather than a re-reading of the report. Each unit then went to an
independent adversary whose brief was to refute both the finding and the
proposed repair.

That second stage is the reason this session is worth reading.

## What we proved

**S3 — both bisection axioms were FALSE, not debt.** `bisectLimit_is_eigenvalue_axiom`
and `bisectNth_converges_to_ith_axiom` stood since session 236. s802 had
established that the *reason* both docstrings gave was gone and stopped there:
*"what this axiom asserts may still be true … kernel-refuting it needs
`computableEigenvalues` evaluated to its limit."* That evaluation is now done.
Each is false on its own — `False` from each alone, no other project axiom in
either closure — at the file's own countermodel `!![-1,0,-2; 0,-2,0; -2,0,1]`,
where the bisection at index 1 converges to `−1` and the spectrum is
`{−2, ±√5}`.

Both deleted. The refutations survive the deletion because they take each
axiom's statement as a *hypothesis*: `bisectLimit_is_eigenvalue_hypothesis_yields_false`
and its sibling, both `assert_pure_kernel`, verified in the built tree at
`[propext, Classical.choice, Quot.sound]`.

**S5 — `hWfPC` held for no register machine.** The binder
`∀ s, rmStep rm s = none → s.pc < rm.instructions.length` is unsatisfiable: take
`s := ⟨rm.instructions.length, 0⟩` and `rmStep` returns `none` through its
invalid-PC branch while `length < length` is false. Both `multiStepSimulation`
and the Turing-completeness headline were vacuous. The docstring beside it said
the condition "is always satisfied"; that sentence is now the theorem
`hWfPC_unsatisfiable`, `assert_pure_kernel`, closure `[propext]`.

**S6 — `FiniteVolumeSchwingerFamily` was empty.** `volume_pos : ∀ L, 0 < L` —
the binder carries no type ascription, so Lean defaulted it to `ℕ` and the field
asserted a false arithmetic fact. Nine of the ten `.sorry-db` entries for that
module quantify over the structure and are all recorded `done`/`genuine`; every
one was vacuously true.

**S8 — the refutation the audit could not close, closed.** The audit filed S8 as
*"not kernel-checked by me."* `freeScalarField_fieldMap_map_add_yields_false`
now takes the axiom's exact statement as a hypothesis and derives `False`, with
the axiom itself absent from the closure. The escaper is constructed rather than
asserted: `esc f n` of norm `1/(n+1)`, so in ℓ², whose creation image has norm
`‖f‖/√(n+1)`, whose squares sum to a divergent harmonic series — so the image
leaves ℓ² and the `dite` takes its other branch.

## What we advanced but didn't complete

Three units are filed as level-3 decisions rather than landed, each with the
evidence and the exact landing plan:

- **`prop-2026-09-09-001`** (S7, `schwingerDysonCondition`) — the condition
  demands the *time-ordered* identity of the *Wightman* two-point function, and
  the conjunct sits inside `constructive_yang_mills_existence_axiom`'s
  conclusion, whose hypotheses are already discharged in-tree.
- **`prop-2026-09-09-002`** (S8) — refutation closed; 9 carriers including
  `free_scalar_has_mass_gap`; a published paper states the refuted claim as
  true, which is what makes it a decision.
- **`prop-2026-09-09-003`** (S4, `@[implemented_by]`) — unsound, and the repair
  costs about 15 minutes of build.

## What worked / what didn't

**The adversarial stage earned its cost four times over.** It caught a
build-breaking name collision in the S6 extended plan (`hrep`, already bound in
that proof); a build-breaking guard in the S8 plan that named the constant the
same plan deletes; a missing `assert_no_sorry` breaking with every precedent in
the tree; and — the one that matters most — it refuted a recommendation *I had
filed ninety minutes earlier*.

**What didn't work: trusting the audit's Action column.** I read §1.1 for an
hour as though the Action column carried the same warrant as the Reproduction
column. It does not. Reproduction had been executed; Action had been thought.

- S5's `pc = length` breaks `haltSimulation_of_halt`, which needs `pc < length`.
- S6's two suggestions both name a `volume` field that does not exist.
- S3's `hminors` lift is **vacuous for every rational Hermitian matrix of
  positive dimension** — the first leading minor is `H₀₀ − t`, zero at the
  rational `t = H₀₀`. Following it would have put a `sorry` under `False` with a
  green build. That is now the theorem `hminors_forall_threshold_unsatisfiable`.
- S4's stated reason for the fast interpreter is refuted by a 1.1-second
  measurement.

**And my own first measurement was wrong in the same way.** I emitted that
dropping `@[implemented_by]` "costs essentially nothing", on three sites of
forty-two. The adversary measured the one I skipped: `scanBody_wideTapeCheck` on
the spec evaluator, 7046 ms for one thirty-first of one theorem, linear, four
theorems — about fifteen minutes. The cause is the tape representation, not the
interpreter: a closure chain costing O(writes) per lookup against an O(1) array,
1193 lookups on each of 15872 runs.

## Proof patterns discovered

**Hypothesis-form refutation as the retirement artefact.** Stating a refutation
as `theorem foo_yields_false (h : <the axiom, verbatim>) : False` means the
evidence survives the axiom's deletion and cannot be parasitic on it — the axiom
is absent from its own refutation's closure, so there is no joint-inconsistency
ambiguity. Used three times today.

**Pin a replacement hypothesis from both sides.** A restatement is only honest
if the new hypothesis (a) excludes the countermodel and (b) is satisfiable. Both
are `decide`-able and both are now theorems:
`sturmCounterexample_not_unreducedTridiagonal` and
`pathTridiag3_isUnreducedTridiagonal`. Without (b) the restatement is a `sorry`
under an unsatisfiable premise — which is exactly the trap the audit's own
prescription fell into.

**A guard, not a sentence.** Three defects today were docstrings asserting
something false: "always satisfied", "may still be true", "TRUE on the natural
domain". Each is replaced by a theorem the build checks.

## Difficulty calibration

| Unit | Expected | Actual |
|---|---|---|
| S3 | restate two wrappers | the obvious restatement is vacuous; needed a different hypothesis, found and pinned |
| S5 | one-line binder swap | correct, and the audit's prescribed swap was the wrong one |
| S6 | delete a field | correct; the surprise was the census having already ranked it #1 |
| S4 | drop an attribute, free | ~15 min of build; the audit's framing and mine were both under-measured |
| S7 | restate a conjunct | the restatement reopens the s799 hole; needs a design decision |
| S8 | not kernel-checkable this session | closed, with a constructed escaper |

## Literature

- Parlett, *The Symmetric Eigenvalue Problem* (1998), §8.4 — the Sturm-sequence
  hypothesis is unreduced tridiagonality; the leading minors then satisfy a
  three-term recurrence forbidding consecutive zeros. This is the hypothesis the
  restated wrappers now carry, and the reason the sign-change convention in
  `countEigsBelow` is correct exactly there.
- Golub & Van Loan, *Matrix Computations*, §8.4.1 — same, algorithmic side.
- Horn & Johnson, *Matrix Analysis*, Thm 4.5.7 — Sylvester's law of inertia, the
  parent result `countEigsBelow_eq_spectrum_count` still names.
- Marcus & Minc, *A Survey of Matrix Theory and Matrix Inequalities*, §II.2 —
  the permanent's Laplace expansion, the axiom that necessarily sits in any
  statement about this Fock space and is why S8's refutation is guarded with
  `assert_no_sorry` rather than `assert_pure_kernel`.
- Reed & Simon II, §X.7 — the Segal field on the finite-particle domain, the
  domain S8's repair would narrow to.
- Streater & Wightman, *PCT, Spin and Statistics, and All That* — W4's linearity,
  continuity and hermiticity of `f ↦ φ(f)`, none of which `WightmanTheory`'s 23
  fields actually carry.

## Formalization insights

Lean defaulted an unascribed binder to `ℕ`, and that one elaboration choice made
a structure uninhabited and nine theorems vacuous for the structure's whole life.
`#print` shows it immediately — `volume_pos : ∀ (L : ℕ), 0 < L` — and nothing
else does.

The `assert_axiom_carriers_confined_matching` rot guard worked exactly as its
own comment predicted: retiring either target breaks the build there rather than
letting the assertion go silently vacuous. Both blocks had to be **deleted**, not
edited, and that is the guard succeeding rather than failing.

## In plain language

A workshop kept a list of tools nobody had been seen using. One of them turned
out not to be a tool at all — a drawer painted to look like one, which is why no
use was ever recorded. The list had said so, at the top, for fifty-seven weeks.
Nobody read the list because nothing made them.

Elsewhere in the shop, an inspector wrote down that a beam was cracked and then
downgraded the citation, because a sign in the lobby mentions the building is
old.

Analogy confidence: 84/100. It carries the two structural facts — a report-form
detector that fired and gated nothing, and a gate that reasoned correctly and
then excused itself — but it drops the mathematics entirely. The bisection
result has no everyday analogue: the honest content is that a counting function
returned a *larger* number at a *smaller* threshold, which no physical counter
does, and that is what settles the matter.

## How this connects to the mass gap

Directly, twice. `free_scalar_has_mass_gap` is one of the nine carriers of the
axiom S8 refuted — so it is warrant-empty rather than merely unproved, pending
`prop-2026-09-09-002`. And `schwingerDysonCondition` sits inside
`constructive_yang_mills_existence_axiom`'s conclusion, whose hypotheses are
satisfiable and already discharged in-tree by `mass_gap_universality_unconditional`;
if the conjunct is genuinely unsatisfiable, the Clay axiom entails `False`.

Neither is a step toward the proof. Both are the same discipline the charter
demands: an axiom that is false is worse than an axiom that is open, because
everything downstream is unsound rather than unfinished.

## What should happen next

1. **Answer `prop-2026-09-09-002`.** The refutation is closed and a published
   paper states the refuted claim as true. Option (a), narrowing to the
   finite-particle domain, is the one I would take: 2 false axioms out, 1 true
   axiom in.
2. **Answer `prop-2026-09-09-003`.** Fifteen minutes of build against an
   inconsistency derivable in three BF instructions. Five of the 23 load-bearing
   axioms close by plain kernel `decide` in under a second and are free to
   retire whatever is decided.
3. **`prop-2026-09-09-001`** is the hardest and least urgent; option (D) —
   variational tie in the *hypotheses* — appeared only after the adversary
   refuted (B).
4. **Wire the witness census, or work its queue.** Forty-four rows, top-5
   unchanged since 2026-08-31. Distinguishing "no named producer" from "provably
   uninhabited" is four lines of Lean per row.
5. Batch 1 is then closed and Batch 2 (the rest of the Lean statement work)
   begins.

## Open questions

Every one of today's six defects was findable by execution and none by reading.
The witness census is the right shape — it executes — and it gates nothing. Is
the reason the queue never gets worked that a report-form finding has no verdict
attached, so it decays at the same rate whether or not it is true? Heartbeat 655
states that as a hypothesis with a falsifier: if the census's top five are
unchanged twenty sessions from now, the problem is the gating.

## Sorry status changes

- `bisectLimit_is_eigenvalue`: done/axiom-discharged → **open** (restated under
  `IsUnreducedTridiagonal`)
- `bisectNth_converges_to_ith`: done/axiom-discharged → **open** (same)
- New sorry-free: `bisectLimit_is_eigenvalue_hypothesis_yields_false`,
  `bisectNth_converges_to_ith_hypothesis_yields_false`,
  `hminors_forall_threshold_unsatisfiable`,
  `sturmCounterexample_not_unreducedTridiagonal`,
  `pathTridiag3_isUnreducedTridiagonal`, `hWfPC_unsatisfiable`,
  `finiteVolumeSchwingerFamily_nonempty`

Scanner: open 10 → 12, done 647 → 645, axiom-discharged 77 → 75, genuine 549
unchanged, axioms 156 → 154. Nothing became warrant-empty: the axioms are
deleted rather than registered live.

## Session audit

Build clean at every landing: 8300 jobs (S6), 8740 jobs (S3), 8740 jobs (S5),
0 errors in 11963 declarations, all 6 linters passing. Honesty machinery
self-test: all detectors pass the planted-fraud corpus. Witness census 45 → 44
findings. Signature drift will fire on both bisection wrappers — that is correct
and is not suppressed.

## Files modified

`PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` (+384/−90),
`PhysProof/Foundations/ItFromBit/TuringComplete.lean`,
`PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean`, `PhysProof.lean`,
`PhysProof/Axioms/MathLibDebt.lean`,
`PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean`,
`dashboard/src/html/glossary.js`, `META/audit-papers-source-2026-09-05.md`,
`.refuted-axioms.json`, `.proposals.json`, plus regenerated state and 60+ probes
persisted under `META/batch1-soundness-2026-09-08/`.

## Activity log highlights

The emissions that carry the session: the witness-census calibration, the
`kernel-trust-gate` discovery, the `implemented_by` cost correction, the
`prop-2026-09-09-001` self-correction, and the dead-end on the homogeneous
Schwinger-Dyson restatement.
