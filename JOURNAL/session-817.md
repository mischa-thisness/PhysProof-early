# Session 817 — 2026-08-12

## Goal

Close s816's named residue: 14 of the 90 `Prop`-valued defs used as hypothesis
binders had not resolved to a closure, and s816's claim was therefore "one of
77", not "one of 90".

**Outcome:** closed. 90 of 90, all 14 clean. 0 sorrys closed; none targeted.

## What we found

**The 14 were never unmeasurable.** Two instrument bugs stacked:

1. The namespace-stack reconstruction did not tolerate `section`/`end`
   interleaving, so it emitted wrong qualified names —
   `PhysProof.Bisimilar` where the truth is `PhysProof.Cognition.Bisimilar`.
2. The output parser recognised only `depends on axioms: [...]` and silently
   dropped every `does not depend on any axioms` line — which is exactly what
   a pure definition emits. **The instrument was blind to the cleanest
   possible result.**

Fixing (1) made them resolve; fixing (2) made the resolution visible. All 14
are clean; 12 depend on no axioms at all.

**Final population, complete:** 88 clean · `PVMRepresents` (both refuted
axioms) · `GaugeEquivalent` (disclosed smoothness placeholder). The class is
one over the whole population, not over a sample. §14f updated from "77 of 90"
to the complete measurement — an in-tree certificate should state the current
best measurement, not the one that happened to be available when it was
written.

## What we advanced but didn't complete

Nothing outstanding from this session. The three proposals
(`prop-2026-08-12-007`, `-008`, `-009`) remain the blocked items, all on
Mischa.

## What worked / what didn't

**Worked — s816 enumerating what it could not measure.** Because the 14 were
named, closing them was a bounded task. Had s816 reported "one of 90" the
residue would have been invisible and the claim would have been wrong.

**Didn't work — the parser, and it is the sharper of the two bugs.** A
detector that drops the *clean* result is worse than one that drops a dirty
one: it under-reports safety as absence of data, which reads like caution and
is actually blindness. Five first-run-measures-the-instrument findings in this
arc; latency three sessions → one session → four minutes → seconds.

## Proof patterns discovered

**Parse both polarities of an instrument's output.** `#print axioms` has two
shapes — `depends on axioms: [...]` and `does not depend on any axioms` — and
a regex written against the first is blind to every perfectly clean
declaration. The general form: when a tool has a distinguished "all clear"
message, that message is a *result*, and a parser that only matches the
verbose case discards exactly the outcomes you most want to count.

**Enumerate what you could not measure, by name.** The whole reason this
session was possible.

## Difficulty calibration

Estimated ten minutes; took about twenty-five, all of it in the two instrument
bugs rather than in the mathematics (of which there was none). Consistent with
the last six sessions: size right, shape wrong.

## Literature

None earned — no new mathematics. Internal: `docs/AUDIT-PROTOCOL.md`, which
does not yet document hypothesis-type closure as an audit dimension.

## Formalization insights

`#print axioms` distinguishes "uses only the kernel axioms" from "uses no
axioms at all", and the second is strictly stronger. Twelve of these
definitions are in the second class — pure computation with no classical
reasoning anywhere in their unfolding. That distinction is invisible to every
report in this repository, which folds both into "pure kernel".

## In plain language

Yesterday's count said one bad assumption out of seventy-seven checked, with
thirteen unchecked and listed by name. Today the thirteen were checked: all
fine. So the answer is one out of ninety, and the population is now complete
rather than sampled.

The reason they had gone unchecked was not that they were hard to check. The
measuring script was looking up the wrong names, and — more interestingly — it
only understood the reply "this depends on the following assumptions" and not
the reply "this depends on nothing at all". So the cleanest possible answer
looked, to the instrument, like silence.

Analogy confidence: 94/100
Breaks down where: nothing substantive; the metaphor is nearly literal, which
is what happens when the subject is a parser rather than physics.

## How this connects to the mass gap

Only through the blast-radius bound established in s815–s816: `HasMassGap` is
among the clean predicates, so the mass-gap statement does not inherit the
refuted axioms through its own hypothesis type. That bound is now over the
complete population.

## What should happen next

1. **`prop-2026-08-12-009`, `-008`, `-007`** — all waiting on Mischa.
2. **`docs/AUDIT-PROTOCOL.md`** — hypothesis-type closure as a documented
   dimension; now supported by a complete measurement rather than a sample.
3. **`#print axioms` polarity** — worth checking whether other consumers of
   that output in `scripts/` share the parser bug.

## Open questions

- ~~**`scripts/` consumers of `#print axioms`:** does any other script parse
  only the `depends on axioms:` form?~~ **ANSWERED, same session: no script
  parses that output at all.** Every honesty instrument in the tree
  (`assert_pure_kernel`, `assert_not_axiom`, `#axiom_carriers`,
  `#axiom_pair_census`) is a Lean elaborator command working on `collectAxioms`
  directly rather than on text. The parser bug was in my ad-hoc scratch probe
  alone, and the architecture is the reason it could not spread. Worth
  recording as a positive: the instruments do not read output, they read the
  environment.
- **`docs/AUDIT-PROTOCOL.md`:** twelve declarations use *no* axioms, not even
  the kernel three. Is that distinction worth surfacing, or is "pure kernel"
  the right granularity for the honest count?

## Sorry status changes

None. Open 7 → 7.

## Session audit

- 14 closures resolved and measured; §14f updated to 90 of 90.
- Leaf build green (2916 jobs); full build running at close.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — §14f
- `JOURNAL/session-817.md`, `.svg` (+ mobile twin)

## Activity log highlights

`discovery` on the two stacked instrument bugs, with the parser blindness named
as the sharper one.
