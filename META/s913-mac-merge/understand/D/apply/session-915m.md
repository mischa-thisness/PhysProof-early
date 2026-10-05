---
sorrys_proved: 0
---
> **Provenance (merged s913, 2026-10-04).** This is the *Mac seat* line's session 915 (ChatGPT Atlas / Codex on a MacBook, 2026-10-04), which pushed only to sourcehut. In the merged history the Mac line's sessions carry an `m` suffix (this file was `JOURNAL/session-915.md` on sourcehut/main at 5d489f720..bcf4c0c76); the Linux line has not yet numbered a session 915. The text below is unaltered. Read it with these dated corrections: (1) "the Stone correspondence from sessions 913–914", "yesterday's Stone retirement" and "one retired axiom and two existing declarations made kernel-pure" describe the Mac line's revisions 261de203b -> 3af4a3c40 (its sessions 913m–914m). The same axiom had been retired on the Linux line on 2026-09-29 (b17079352); the `/progress` comparison `stone-914` in `data/progress-evidence.json` is pinned to the Mac revisions and stays a true statement about them, but it is not the date the merged tree's canonical proof landed. (2) Line numbers and source hashes quoted for `StonesTheorem.lean` are the Mac tree's. (3) **Heartbeat** "678" below is this line's label; in the merged `heartbeats.md` it is 680. (4) The publication described (application revision b40deb8b3, state revision 62f7ae6e9) was deployed from the Mac tree; it is what the live site served at the time of the merge.

# Session 915 — 2026-10-04 (progress has more than one coordinate)

## Goal

Make mathematical progress visible when the historical proof total does not
move. The user approved all six proposed dashboard statistics and asked to
move the prominent Explainer link into More. The implementation adds a Progress
view, a small stats link, and a separate evidence API. Its six coordinates are
assumptions retired, landmark assumptions remaining, mathematical scope gained,
compiler-observed reuse, recorded frontier movement, and verified dead ends.
The source, build, kernel replay, and publication receipts remain distinct.

## What we proved

No new Lean theorem was proved in this session. The mathematical results
below belong to their recorded earlier revisions. This session implements
and tests how their progress is displayed, without claiming their proofs
again or changing the historical completion total.

## What we advanced

The first reviewed comparison covers the Stone correspondence from sessions
913–914. It records one retired axiom and two existing declarations made
kernel-pure: the same-name axiom-to-theorem replacement and the dependent
`stones_theorem_unconditional`. New helpers remain additions. Deleted names
remain removals. Neither is quietly counted as an existing proof strengthened.
The dashboard now has a place to show this change even though the old done
total did not increase. This session changes no Lean declaration.

Seven landmarks expose their remaining transitive assumptions. Stone, the
finite It-from-Bit theorem, the Borel spectral theorem, and rich structural
AWARENESS provide pure-kernel examples. The Yang–Mills target retains two
nonstandard assumptions; free scalar Wightman theory retains sixteen. The
permanent is–ought marker is labeled an intentional admission, with the source's
disclosure about its literal proposition retained. These are different kinds
of evidence, not positions on a universal scale of scientific accomplishment.

## What worked / what didn't

- Separate reviewed annotations from computed evidence. The prose in
  `data/progress-evidence.json` cannot override a missing census or compiler
  artifact; the builder has to establish the relevant source binding.
- Compare matching authored declarations with stable statement context. A
  synthetic changed `include` hypothesis exposed why a header-only text
  comparison would be too weak, despite identical printed declaration names.
- Use compiler uses for reuse. An import edge says a module is available;
  an enclosing-declaration use edge identifies a concrete consumer. Generated
  or unresolved consumers are excluded and their loss is disclosed.
- Test controls in the rendered page. The first source-link test caught a
  fallback to the lightweight overlay because the shared reference helper
  could not see a lexical function inside the dashboard bundle.
- Preserve historical provenance limits. The older census format did not
  carry an original source hash receipt. A retrospective review can bind the
  known archived pair, but it cannot become a receipt recorded at generation.

## Proof patterns discovered

The mathematical pattern illustrated here comes from the previous session:
construct the Borel evolution, identify the full generator domain, then use
uniqueness to close the correspondence. The observatory does not claim this
pattern as a new proof. Its contribution is a measurement pattern: compare
the same declarations before and after an assumption is discharged, then
follow actual consumers independently. A reuse count and an assumption
retirement count answer different questions even when they refer to the same
theorem. The former describes use; the latter describes a changed trust basis.

## Difficulty calibration

The dashboard integration was expected to be mostly presentation work; actual
effort concentrated on evidence identity. Same-name Lean declarations can have
changed implicit premises, private compiler names need careful source mapping,
and fresh worktree timestamps do not by themselves make unchanged compiler
artifacts stale. These are correctness issues, not cosmetic edge cases.

The source-viewer interaction was expected to be a direct helper call; actual
browser behavior exposed the difference between a lexical dashboard function
and a property of `window`. The existing baseline browser suite passed, so the
new interaction test added information that generic page-load checks lacked.
The historical comparison was expected to use a ready-made revision receipt;
actual archives require an explicitly labeled retrospective pairing review.

## Literature

The primary references for this change are the formal source and its archived
revisions, not a new external survey. The
[before Stone source](https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/261de203baf0352b53f66c94d376b93de72cc9f9/item/PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean)
and [after Stone source](https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/3af4a3c40bbbaaaa79bd18064ebd139b52f82dbe/item/PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean)
supply the before/after statements. `BorelGradeUnbounded.lean`
supplies the native spectral construction, and the checked counterexamples
under Analysis supply refutation witnesses. The reviewed evidence file records
exact file, line, and revision references. The conceptual discipline follows
the project's `docs/WITNESS-DEPTH.md` and `docs/AXIOM-DISCHARGE-PROTOCOL.md`:
statement strength, witness richness, and axiom closure are separate questions.

## Formalization insights

A displayed full name is a useful identifier but not a complete proof object.
The existing declaration index mishandles some section endings as namespace
endings, shortening names that the compiler records correctly. The progress
builder therefore resolves source inventory separately and checks compiled
evidence. Private names need their defining module as well as a suffix; blindly
matching a basename could attach an assumption to the wrong declaration.

There is also a useful limit on historical claims. The census includes
generated constants, while the progress comparison uses authored declarations.
The denominator must be explicit. A change in the total census population is
not itself the number of existing theorems strengthened by an axiom retirement.

## In plain language

Imagine a library of bridges. Counting bridges misses the day a borrowed
support is replaced by a proved design: the same crossings now rely on fewer
external promises. Counting roads that merely pass near a bridge also differs
from counting routes that actually cross it. And a checked counterexample is
the survey showing that one proposed crossing cannot carry the intended load.
The observatory keeps those stories separate while giving each a visible place.

The analogy is structural: assumptions are logical dependencies, not physical
supports that can be assigned a load rating. Kernel purity does not decide
whether the chosen model accurately represents physics.

Analogy confidence: 87/100

## How this connects to the mass gap

The Yang–Mills capstone must remain visibly conditional on its constructive
existence axiom. Removing an unrelated analytic assumption elsewhere does not
settle that target. The new landmark stack makes its two remaining dependencies
inspectable and explains that the existence axiom contains the desired
existence-and-gap conclusion. The Wilson frontier card likewise reports only
its listed prerequisites; an unresolved interface choice remains a separate
limit. This view helps choose honest next work without treating a readiness
indicator as a theorem or a probability that a proof will succeed.

## What should happen next

Keep adding historical comparisons only when the source inventory, statement
context, and census pairing have been checked. A future census format should
record its source fingerprint at generation so retrospective review is not the
default. Repairing the older declaration index's section/namespace handling
would improve other dashboard surfaces, but that broader change is outside
this feature. The current view has its own conservative resolution path.

### Previous predictions

Session 914 predicted that downstream closure inspection would be metadata
work rather than new mathematics. That is what happened: two existing
declarations become pure in the reviewed pair, while unrelated downstream
assumptions remain. The original concern about counting every consumer as
newly pure was justified; reuse is displayed on a separate panel.

### Predictions for next session

Further historical retirement comparisons will be MEDIUM difficulty because
the evidence format predates source fingerprints. Adding another current
landmark is EASY only after its compiled full name and closure are checked.
Neither estimate includes proving a new mathematical result.

## Open questions

How much authored reuse is hidden by unresolved generated enclosing names?
The builder reports excluded observations rather than guessing their source
owners. How many useful scope changes remain undocumented? Five reviewed
examples are an inventory, not an exhaustive survey. The same constraint
applies to verified dead ends: five refutations and one model separation do
not measure every unsuccessful approach in the project's history.

## Session audit

Work is isolated in a managed checkout. Independent evidence review checked
28 current compiled references and nine historical references, then challenged
the census comparison and rendered classifications. The pre-existing dirty
`META/s912-unbounded-scope/PLAN.md` and preservation branch are outside scope.
The API regression covers missing evidence, authorization, schema rejection,
exact data preservation, and compatibility with older sync payloads.

Final validation and publication evidence is recorded in
`META/dashboard-progress-2026-10-04/VALIDATION.md`. This journal does not infer
a new full kernel replay from the prior clean build. Session-start ordering
again preceded completion of a fresh full briefing reread; no synthetic read
receipt or perfect-compliance claim is made. Some prior operating-document
reads were inherited from this continuing conversation.

## Sorry status changes

Zero tracked `sorry` closures, zero axiom retirements performed this session,
and no Lean statement edits. The Stone retirement displayed by the new view
belongs to session 914. Permanent admissions retain their policy and source.
The new report is a separately versioned dashboard input; it does not rewrite
the historical proof totals to make the session look more productive.

## Files modified

The builder and reviewed evidence live in `scripts/build-progress-observatory.py`
and `data/progress-evidence.json`. The isolated UI module is
`dashboard/src/html/progress.js`; routing, navigation, API, sync, and refresh
integration use the existing dashboard files. Focused Python, API, rendering,
and browser tests exercise the new behavior. Documentation, this journal,
heartbeat 678, the desktop/mobile artwork, and the validation record preserve
the interpretation and release evidence.

## What was strange or interesting

The user asked for clever statistics, but the most useful improvements came
from refusing to compress distinct meanings into one number. A missing replay
receipt is different from a failed replay; a closed prerequisite is different
from a feasible target; a model separation is different from a refutation of
an arbitrary research route. The dashboard becomes more illustrative when
those distinctions are visible beside the numbers.
