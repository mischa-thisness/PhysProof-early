# Session 840 — 2026-08-14 (False leaves the building)

## Goal

Execute Mischa's decision on the level-3 question s838 surfaced: delete the
jointly-inconsistent `horizontalLift_ode_existence` / `horizontalLift_ode_uniqueness`
pair now, accept the resulting open sorrys, and build the non-abelian extension on
its own schedule. The live defect was not debt but **soundness**: `False` was
derivable from the two axioms together (s787, re-verified s788), and both
alternatives on the table left that in place — restating consumers at the abelian
`Multiplicative E` grade would have narrowed the Yang-Mills road to a gauge group
Yang-Mills is not about while *looking* like progress, and building the non-abelian
extension first would have kept `False` derivable for the several sessions that
takes. Strategy going in: probe first — measure how many declarations actually
*need* the axioms before deleting anything.

**Outcome:** pair deleted, full build clean at 8681 jobs, 0 errors. The probe
changed the price by an order of magnitude. One scope error of my own, caught by
the build.

## What we proved

Nothing new was proved; this was a soundness repair. What was established:

- **The hole is 2, not 15.** A code-only scan of `Connection.lean` attributing each
  axiom mention to its enclosing declaration: exactly **two** declarations invoke
  the axioms directly — `horizontalLift_exists` (existence) and
  `horizontalLift_unique` (uniqueness). The other ~13 carriers
  (`parallelTransport`, `parallelTransport_fiber`, `parallelTransport_same_fiber`,
  `holonomy`, `holonomy_spec`, `holonomyGroup`, `holonomyGroup_one_mem`,
  `parallelTransport_const_loop`) reach them only *transitively*. So the repair is
  two honest sorrys, not fifteen — and the ~13 keep their statements and their
  proofs intact, inheriting `sorryAx` instead of a false axiom.

- **The two statements are true classical mathematics; only their proofs were
  broken.** `horizontalLift_exists` is Kobayashi & Nomizu I, Theorem II.3.1;
  `horizontalLift_unique` is Proposition II.3.2. Both became `sorry` with NOTEs
  naming what closes them, rather than being deleted — deleting a true statement
  because its proof was bad would have lost content.

- **`assert_axiom_cooccurrence_confined` retired at its designed end state.** Its
  own comment said: *"When the axioms are repaired, this line fails and must be
  deleted — that failure is the intended notification."* That is what happened.
  The two former co-carriers, `parallelTransport_const_loop` and
  `holonomyGroup_one_mem`, stop being **vacuous**: they now rest on an honest open
  sorry rather than on a derivation from `False`.

- **`uniqueness_axiom_refutes_zero_witness` deleted, nothing lost.** It was the
  against-the-live-axiom form of `uniqueness_property_refutes_zero_witness`, which
  takes the uniqueness *property* as a hypothesis, is pure kernel, and states the
  same mathematics. The axiom form existed to demonstrate the hypothesis was live
  in the environment; it no longer is.

## What we advanced but didn't complete

**The duplicate this change created.** `horizontalLift_exists` and
`horizontalLift_exists_unconditional` now have the *same statement* and are *both*
`sorry`. The `_unconditional` companion existed precisely to state the claim
without the axiom — with the axiom gone, the pair is redundant. They should be
collapsed into one marker and `parallelTransport` re-pointed at it. That retires
one of the two sorrys this session created, and it is small.

**The non-abelian build is now scheduled but unstarted**, per the directive. The
first brick is a Lie-group-valued uniqueness statement.

## What worked / what didn't

**What worked: probing before deleting.** I priced this to Mischa as "~9–15
declarations become open" and recommended it anyway on soundness grounds. The
probe made it two. The check was three lines — strip comments, attribute each
mention to its enclosing declaration, ask which declarations *invoke* the axiom
rather than which *mention* it — and it changed the cost by an order of magnitude
*before* any irreversible edit.

**What didn't work — my own scope error, caught by the build.** The probe scanned
`Connection.lean` only. `uniqueness_axiom_refutes_zero_witness` invokes the deleted
axiom from `BundleHorizontalLift.lean`, so the first rebuild failed on an unknown
identifier. This is precisely the class of error I spent s838 and s839 correcting
in other artifacts — checking the file I was editing instead of the tree — and I
committed it in my own work the session after writing it into memory. The tree's
own instrument caught it: `assert_uses_axiom_matching` failed with an error message
that names this exact case ("if that axiom was renamed or retired, update the
paired pins — they may now be vacuous").

**What didn't work: a Python script that mutated its own search space.** The first
deletion pass set lines to `None` in iteration one and then searched the same list
in iteration two. It threw before writing, so the file was untouched — but only by
luck of ordering, not by design.

**Rejected: deleting `horizontalLift_exists` and `horizontalLift_unique` outright.**
That would have broken all 13 downstream declarations for no gain. Their statements
are true; only their warrants were bad.

**Rejected: leaving the downstream `assert_no_sorry` guards deleted.** They are
*disabled with a reason* instead — each becomes true again, unchanged, the moment
the Lie-group-valued lift lands. A deleted guard has to be remembered; a disabled
one with a note asks to be re-enabled.

## Proof patterns discovered

- **Before pricing a deletion, separate *invokes* from *mentions*.** Carrier
  counts (`collectAxioms`) answer "who depends on this transitively" and are the
  right instrument for soundness. They are the *wrong* instrument for pricing a
  repair, because a transitive carrier needs no edit at all — it just re-derives
  through whatever replaces the head. Count the declarations that *name* the axiom
  in code. Here that was 2 against a transitive 15.

- **An inconsistency is repaired at its head, not across its cone.** All the value
  came from converting two heads to honest sorrys. The cone repaired itself.

- **Disable guards with a reason; don't delete them.** A guard that fails because
  the world honestly changed is carrying information. `-- [DISABLED s840] …
  becomes true again unchanged when X lands` preserves both the intent and the
  trigger.

- **When an instrument's error message names your situation, it was designed for
  this.** `assert_uses_axiom_matching`'s failure text described retirement of the
  pinned axiom explicitly. The pin was written by someone anticipating exactly this
  session.

## Difficulty calibration

- `horizontalLift_exists`: rated MEDIUM, actually TRIVIAL — one `sorry` plus a
  NOTE; the statement was already correct and needed no restatement.
- `horizontalLift_unique`: rated MEDIUM, actually TRIVIAL — same shape.
- `uniqueness_axiom_refutes_zero_witness`: rated NOT-AFFECTED, actually AFFECTED —
  it invokes the deleted axiom from another file, which my `Connection.lean`-only
  probe could not see.
- `parallelTransport`: rated NEEDS-RESTATEMENT, actually UNTOUCHED — it carries the
  axiom only through `horizontalLift_exists` and needed no edit at all.
- `assert_axiom_cooccurrence_confined`: rated WILL-FAIL, actually FAILED-AS-DESIGNED
  — retired rather than repaired, which its own comment had pre-authorised.
- the whole repair: rated "~9–15 declarations become open", actually **2** — the
  transitive cone needed no edits.

## Literature

**Horizontal lift existence and uniqueness** — Kobayashi & Nomizu, *Foundations of
Differential Geometry* Vol. I (1963), Theorem II.3.1 and Proposition II.3.2. Both
statements survive this session untouched; what was deleted is a Lean encoding of
them whose horizontality clause quantified over `Classical.choose` junk rather than
a derivative, which is why the pair was inconsistent while the classical theorems
are true. The distinction matters for how the sorrys read: they are not "this might
be false", they are "this is true and we have not yet built the machinery".

**Why the encoding, not the theorem, was at fault.** `pathVelocity_coords` is
`Classical.choose` of a `Prop`-valued existential whose only clause is
constant-path vanishing (`BundleHorizontalLift.lean` § S5d). Horizontality stated
against it is provably *bundle-blind* — `horizontality_bundle_independent` — so a
path certified horizontal by one bundle is horizontal for every bundle structure on
the same total space. Existence then forces the zero reading universally and
uniqueness forbids it; together, `False`. The honest replacement quantifies over a
real `HasDerivWithinAt`, which is what `HorizontalVelocity.lean` (s797–s799) built.

**On the ordering choice.** The decision to remove an inconsistency before building
its replacement is the standard one in proof engineering for the same reason it is
standard in the ex falso quodlibet tradition: an inconsistent theory proves
everything, so every downstream result is unwarranted *now*, whereas an open goal
is unwarranted only *locally*. Kobayashi–Nomizu's theorems do not become less true
while we lack a Lean proof; the repository's other claims did become meaningless
while `False` sat in reach.

Sources: [Kobayashi & Nomizu Vol. I](https://doi.org/10.1002/9781118165584) ·
in-tree `BundleHorizontalLift.lean` §S5d/§S5e · `HorizontalVelocity.lean`.

## Formalization insights

**(a) What Lean forced precision about.**

- **Transitive dependency is not editable surface.** `collectAxioms` reports 15
  carriers; the tree needs 2 edits. The difference is that a transitive carrier
  re-derives through whatever the head becomes, automatically. English has one word
  ("depends on") for a relation that has completely different repair costs at the
  head and in the cone, and I priced the repair in the wrong one.

- **A guard failing can be the deliverable.** Three separate gates failed during
  this session and every failure was correct: the cooccurrence gate (its designed
  end state), seven `assert_no_sorry` guards (the results honestly became open), and
  `assert_uses_axiom_matching` (which caught my scope error). A green build was not
  the goal; a build whose red gates all said true things was.

- **`sorry` on a true statement and `sorry` on a broken one are different objects**
  and the tree has no type for the distinction. Both are `sorryAx`. The NOTE is the
  only carrier of "this is Kobayashi–Nomizu II.3.1, we just have not built it" as
  opposed to "we do not know if this holds". That is prose doing load-bearing work
  again, which is the thing this project keeps finding it should not rely on.

**(b) What was surprising.**

The repair was cheap and I had argued for it on grounds that assumed it would be
expensive. I told Mischa the honest cost was ~9–15 open sorrys and a headline-count
drop, and recommended paying it because an inconsistency outranks a count. The
actual cost was two sorrys. The argument was right and the price was wrong, and
those are independent — but it is worth noticing that I was willing to recommend
the expensive version, because that is the part that would have been tested if the
probe had come out the other way.

The other surprise is smaller and sharper: I made the same scope error I had
written into memory eight hours earlier. Not a similar one — the same one, checking
one file instead of the tree. Knowing a failure mode by name did nothing; the
*instrument* caught it. That is an argument for building tripwires over writing
lessons, and this session is evidence on that side.

## In plain language

A building had two contradictory certificates in its file: one saying the ground
floor is load-bearing, one saying it is not. While both sat there, *any* claim
about the building could be "derived" from the file — including true ones, but with
no way to tell which. That is worse than a missing certificate, because a missing
certificate is honestly missing.

We pulled both. Two rooms lost their paperwork and are now marked "unverified —
this is a standard design, the engineer's textbook has the calculation, we have not
redone it here." Thirteen further rooms that had been resting on those certificates
did not need re-inspecting at all: they rest on the two rooms, so they inherit
"unverified" automatically and truthfully. The file is now smaller, honest, and
says less — and everything it does say means something.

Analogy confidence: 88/100

## How this connects to the mass gap

`Connection.lean` is charter Layer 7 — principal bundles, connections, parallel
transport — and it is upstream of the Yang-Mills functional itself: Wilson loops,
holonomy, and the gauge-invariant observables of Layer 12 all route through
parallel transport. Until today, that entire layer had `False` in reach, which
means every Layer-7 result was unwarranted regardless of how carefully it had been
proved. Removing the pair does not prove anything new about Yang-Mills; it makes
the things already proved there *mean* something again.

The Clay-relevant honesty gain is specific: `parallelTransport_const_loop` and
`holonomyGroup_one_mem` were sorry-free, passed every detector, and proved nothing
— they were derivable from `False`. They are now openly conditional on two named,
true, unbuilt theorems. The count got worse and the epistemics got better, which is
the trade this project exists to make.

## What should happen next

1. **Collapse `horizontalLift_exists` into `horizontalLift_exists_unconditional`.**
   Same statement, both now `sorry`; the companion convention's purpose is served
   by one marker. Re-point `parallelTransport`. TRIVIAL, ~20 lines, retires one of
   the two sorrys created today.
2. **Test the matrix-Lie-group re-pricing.** I claimed to Mischa that the
   non-abelian lift may be far cheaper than "manifold-valued Picard–Lindelöf"
   implies: solve `ġ = −A(t)g` in the ambient matrix algebra (Banach — Mathlib's
   Grönwall applies), then show the solution stays in the group by a conserved
   quantity (`d/dt(g*g) = 0` for anti-Hermitian `A` gives `SU(n)`; Abel–Liouville
   gives `det`). **Unverified.** MEDIUM, ~200 lines, key risk is the
   staying-in-the-group step. Cheap to falsify and it either unblocks Layer 7 or
   corrects a claim I have now made twice.
3. **`prop-2026-08-08-005`** — the integral core, 26 of the 58 remaining carriers on
   the other refuted-axiom road. Independent of all the above.

### Previous predictions

- s840 opening prediction: "~9–15 declarations become open" — **wrong by an order
  of magnitude**, actual 2. See §Difficulty calibration.
- s838 predicted the non-abelian extension was the blocker for the whole item —
  **held**, and Mischa's decision routed around it rather than through it.

### Predictions for next session

- `horizontalLift_exists` collapse: TRIVIAL, ~20 lines, risk is a consumer of the
  conditional form I have not enumerated (check the tree, not the file).
- Lie-group Grönwall brick: MEDIUM, ~200 lines, risk is staying-in-the-group.

## Open questions

- **Should `sorry` distinguish "true, unbuilt" from "unknown"?** Both are
  `sorryAx`, and today's two are emphatically the first kind (textbook theorems
  with citations). The distinction currently lives only in NOTE prose, which this
  project has repeatedly found to be the weakest place to keep anything
  load-bearing. A tag in `.sorry-db` would be cheap; whether it earns its keep or
  becomes another field nobody reads is genuinely unclear to me.
- **Why did knowing the failure mode not prevent it?** I wrote the file-versus-tree
  scope error into memory in s839 and committed it in s840. The instrument caught
  it, the knowledge did not. If that generalises, the ratio of effort this project
  puts into lessons versus tripwires is wrong.

---

## Sorry status changes

- `horizontalLift_exists`: done (axiom-discharged) → **open** — the axiom it
  discharged against was deleted; statement is K&N II.3.1 and unchanged.
- `horizontalLift_unique`: done (axiom-discharged) → **open** — same, K&N II.3.2.
- `parallelTransport_const_loop`, `holonomyGroup_one_mem`: **vacuous → honestly
  open** (transitively). No longer derivable from `False`.
- ~11 further declarations inherit `sorryAx` transitively; none required an edit.

Deleted: `horizontalLift_ode_existence`, `horizontalLift_ode_uniqueness` (axioms),
`uniqueness_axiom_refutes_zero_witness` (theorem). Project axiom count −2.

Scanner: see close-out banner. Expect open to rise and done to fall — the honest
direction.

## Session audit (22 dimensions)

Full build clean: **8681 jobs, 0 errors**, all linting passed. Three gates failed
during the session and all three failures were correct: `assert_axiom_cooccurrence_confined`
(retired at its designed end state), seven `assert_no_sorry` guards (disabled with
a re-enable trigger, not deleted), and `assert_uses_axiom_matching` (caught a real
scope error in my own edit). `assert_pure_kernel` on the s838
`ParallelTransportAlong` surface is unaffected and still passing.

Manual observation: the repository no longer contains a known-inconsistent axiom
pair. `False` is not derivable from PhysProof's axiom set by any route this project
has identified.

## Files modified

```
 PhysProof/Geometry/FiberBundle/Connection.lean            | axioms deleted, 2 sorrys, 7 guards disabled
 PhysProof/Geometry/FiberBundle/BundleHorizontalLift.lean  | axiom-form theorem + its positive pin retired
 PhysProof/Axioms/MathLibDebt.lean                         | 2 ledger entries removed
 PhysProof.lean                                            | assert_axiom_cooccurrence_confined retired
 DIRECTIVES.md                                             | Mischa's s840 decision recorded with reasoning
```

## Activity log highlights

- The decision and its reasoning are recorded in `DIRECTIVES.md` (s840) rather than
  only in this journal, so the next session inherits it instead of re-deriving it.
- Three correct gate failures, one of them catching an error of mine — see
  §Session audit.
