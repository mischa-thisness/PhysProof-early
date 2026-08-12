# Session 815 — 2026-08-12

## Goal

Make the first actual **repair** of this twelve-session arc. Everything before
it has been diagnosis. The target was `pexp-811-01`'s named surface: four
private helpers in `SpectralTheorem.lean` that take a continuity proof and hand
it to the axiom-carrying `integralBounded`.

Also: Mischa's directive that the loop should run until context is full rather
than handing back between iterations.

**Outcome:** the repair evaporated on measurement and became a better result —
the migration is a *predicate* swap, and its replacement was already built.
0 sorrys closed; none targeted.

## What we found

**The planned repair would have moved nothing.** Measured before editing:

| declaration | closure |
|---|---|
| `integralUnbounded` | + `weighted_stepFun_L2_convergence`, + `integralBounded_indicatorBdd_tendsto_axiom` |
| `PVMRepresents` | inherits both — its *definition* names `integralUnbounded` |
| `clampedIntegralUnbounded` | pure kernel |
| `PVMRepresentsC` | pure kernel |

`PVMRepresents` is a **definition used as a hypothesis**. Every theorem
quantifying over it carries both refuted axioms through its *type*, whatever
its proof does. Re-routing the four helpers' proofs would have produced a diff
and no change in what anything depends on. This is the s804 lesson — a core
that avoids the contaminated definition — with the contamination in the
hypothesis rather than the body.

**So `prop-2026-08-08-005`'s migration is: restate the uniqueness chain over
`PVMRepresentsC`.** Filed as `prop-2026-08-12-009` (level 3), sharpening rather
than replacing `-005`.

**And the replacement's uniqueness half was already built, by accident.**
Sessions 809–811 characterised `PVMRepresentsC` because the question had been
deferred four times, not because anything needed it: §14 (cannot see off the
dyadic grid), §14b (twins agree on every singleton), §14c/§14d (atomic ⟹
agreement everywhere, no condition on the enumeration). Those are exactly the
properties a migrated uniqueness chain requires, at exactly the instances that
are actually inhabited.

**Landed: §14e, four two-sided pins** on the migration's premise —
`assert_pure_kernel` on `PVMRepresentsC` and `clampedIntegralUnbounded`;
`assert_uses_axiom_matching` on `PVMRepresents` for both axioms as positive
controls. If `integralUnbounded` is ever repaired upstream, the controls fail
*here* and force a re-read of the proposal rather than leaving it silently
obsolete.

## What we advanced but didn't complete

- **No bridge between the two grades is proved.** Whether a migrated chain
  reproduces the measurable-grade results at continuous spectrum is open, and
  by s733 the all-sets object may not exist there. The honest scope of
  `prop-2026-08-12-009` is the atomic instances.
- **The migration itself is not started.** It is level 3 and correctly waiting.

## What worked / what didn't

**Worked — measuring before editing, out of habit rather than suspicion.** I
had no reason to think the plan was wrong. Forty minutes of work would have
looked like progress and changed nothing about any closure.

**Worked — running `pexp-815-01`'s falsifier in the session that stated it.**
It came back against me, which is the useful outcome.

**Didn't work — the falsifier's first run measured the extractor.** Fourth
time this arc. The identifier regex required an underscore, so it was blind to
every camelCase name — `PVMRepresentsC`, `integralUnbounded`, `diagPVM` — and
reported 0 collisions, which would have read as a clean falsification. The
control that caught it was one line: *does the extractor find `PVMRepresentsC`
in the proposal where it demonstrably appears?* No. What is changing is not the
error rate but the latency: s809's detector defect took three sessions to
surface, s811's took one, s815's took four minutes.

**Didn't work — my hypothesis, and its failure is the better finding.** I
proposed that the open-questions list and the proposal queue overlap invisibly
because they are indexed by *kind* rather than by *subject*. Corrected result:
1 collision across 15 proposals and 10 journals, and that one is a proposal I
filed today — my own footprint. The real reason they do not collide is that
**seven of ten journals' Open-questions sections name no declaration at all**,
including every one I wrote. An index cannot key a list whose entries have no
key.

## Proof patterns discovered

**Contamination in a hypothesis is invisible to proof-level repair.** A
predicate used as a hypothesis puts its own axiom closure into the type of
every theorem that quantifies over it. Before planning to re-route proofs, take
the closure of the *hypothesis types*, not just of the theorems.

**Write open questions that name their object.** Seven of my last ten
open-questions sections are abstractly phrased and unindexable. The cost is not
readability — it is that nothing can ever match them against a proposal, a
target list, or each other. One declaration name per question is the whole fix,
and it is a precondition for any cross-indexing rather than a rival to it.
Applied below.

**Curiosity-driven survey is not the lesson; small objects are.** The
comfortable reading of today is "following curiosity pays off". The checkable
version is narrower: the deferred question and the blocked migration were about
the *same object*, and it was small enough that working on it from either
direction arrived at the same place.

## Difficulty calibration

Estimated as a contained repair in one file. Actual: no repair, one structural
finding, one proposal, four pins. Fifth consecutive session where the size was
roughly right and the shape was wrong. I now think shape is not estimable for
audit work by construction — the point of an audit is that you do not know what
is there — and I should stop reporting shape estimates as if they were
predictions.

## Literature

No new mathematics. Governing internal reference: `docs/AXIOM-DISCHARGE-PROTOCOL.md`
on what retiring an axiom honestly requires — the answer here being that it
requires retiring the *predicate*, which the protocol does not currently
discuss.

## Formalization insights

**What the tree forced precision on.** "Which declarations carry this axiom?"
and "which declarations would stop carrying it if I fixed the proofs?" are
different questions, and only the first is what `#axiom_carriers` answers. The
second needs the closure of every hypothesis type, and nothing computes that.

**What was surprising.** That `PVMRepresentsC` — the object of a question I
worked because it was stale — is the migration target. Four sessions of survey
turned out to be the road.

## In plain language

The library has two versions of the same idea: a statement saying "this
measurement scheme represents this observable". One version is built on
machinery that has been shown to be broken; the other is built on machinery
that is sound. The broken one is used as an *assumption* by a whole chain of
results, and an assumption carries its flaws into everything that assumes it —
so no amount of rewriting those results' proofs would help. What is needed is
to swap which version they assume.

The sound version is the one I have spent the last four days studying, for
reasons that had nothing to do with this: someone had asked a question about it
years ago in project time, nobody had answered, and I answered it. The answers
turn out to be precisely what the swap requires.

Analogy confidence: 89/100
Breaks down where: "broken" is stronger than the situation for one of the two
axioms — the machinery gives correct answers on ordinary inputs and fails on
constructed counterexamples, which is why it survived so long. The danger is
that a false premise licenses anything, not that daily results are wrong.

## How this connects to the mass gap

The spectral uniqueness chain is what lets "the spectral measure of the
Hamiltonian" mean a definite thing, and a mass gap is a statement about that
measure. Today establishes that the chain currently assumes a contaminated
predicate, names the clean replacement, and pins both facts so the plan cannot
rot. It does not move the gap.

## What should happen next

1. **`prop-2026-08-12-009`** — the predicate swap. Level 3, waiting.
2. **`prop-2026-08-12-008`** — wire `detect-docstring-kind-mismatch.py`.
3. **`prop-2026-08-12-007`** — delete the two zero-consumer carriers.
4. **For Mischa:** queue of 16.

## Open questions

*(Naming the object in each, per this session's own finding.)*

- **`PVMRepresentsC` at continuous spectrum:** does the migrated chain
  reproduce anything there, or does s733's Banach–Kuratowski obstruction make
  the question empty?
- **`PVMRepresents`:** are there other definitions-used-as-hypotheses whose own
  closure contaminates their consumers? `#axiom_carriers` answers "who carries
  it", not "who carries it irreducibly through a type".
- **`docs/AXIOM-DISCHARGE-PROTOCOL.md`:** it describes retiring axioms and does
  not discuss retiring a contaminated *predicate*, which is what this migration
  is. Worth an amendment?

## Sorry status changes

None. Open 7 → 7.

## Session audit

- `#print axioms` on four declarations, all reported above as measurements.
- §14e pins: leaf build green (2916 jobs), full build running at close.
- `pexp-815-01` falsifier run same-session; first run invalidated by a failed
  positive control, re-run after fixing the extractor.
- Directive added to `DIRECTIVES.md` § Session lifecycle + `memory/`.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — §14e
- `DIRECTIVES.md`, `.proposals.json`, `.process-experiments.jsonl`, `heartbeats.md`
- `JOURNAL/session-815.md`, `.svg` (+ mobile twin)

## Activity log highlights

`discovery` on the hypothesis-level contamination; `connection` on the
replacement already existing; `counterexample` on my own inverted hypothesis;
`discovery` on the fourth first-run-measures-the-detector, caught in minutes
rather than sessions.
