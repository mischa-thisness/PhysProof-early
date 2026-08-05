# Session 796 — the fault report nobody updated

## Goal

Falsifier run 2 of 3. Heartbeat 521 claimed that on a many-attempt target, work on the layer
below beats work on the target; the falsifier was to attack three FATIGUED walls directly.
Session 795 took `uv_stability`. This session took **`cpt_preserves_mass_gap`** — 31 logged
attempts, the most-attempted target in the project.

Its tracked blocker is a *structural* claim about `WightmanTheory`'s fields, and structural
claims can be read.

## What we advanced

**The blocker description has been stale for 116 sessions, and its replacement is one link
instead of three.**

The record, written at s655 and carried into every briefing since:

> `poincareRep`, `energyMomentumOp` and `spectralMeasureH` are independent fields with NO
> Stone-theorem bridge. The intertwining hypothesis is about `poincareRep`; the goal is about
> `spectralMeasureH.pvm`; no data path connects them.

**Half of that is now false.** Since **s771** (`prop-2026-07-27-001`, approved),
`SpectralMeasure` carries a clamp-grade `represents` field, so `spectralMeasureH` **is** tied
to `energyMomentumOp 0` by the type. Confirmed by reading `WightmanAxioms.lean`'s field list
at source, not inferred.

**What survives is sharper and is a single missing link.** `poincareRep` and
`energyMomentumOp` are still independent fields, and the claim that `P` generates
translations — `U(a,1) = e^{iP·a}` — appears **only in the docstring**, at
`WightmanAxioms.lean:533`. No field asserts it. So the honest blocker is: *`WightmanTheory`
has no Stone-theorem field.*

With s711 having already landed `cpt_preserves_mass_gap_of_pvm_commutes` — the reduction from
the antiunitary-PVM-conjugation layer's output to this conjunct — the remaining distance is
that one field plus the antiunitary-`ProjectionValuedMeasure` conjugation layer, not the three-link chasm the record describes.

## What worked

- **Reading the structure instead of the fault report.** Two `grep`s and an `awk` over the
  `structure WightmanTheory` field list. The
  claim had been inherited across 31 attempts and eight briefings; checking it cost minutes.
  Same move that paid on `uv_stability` last session and on `GlobHypSpacetime` in s791 —
  three for three.
- **Noticing that a governance decision had silently repaired part of it.**
  `prop-2026-07-27-001` was approved and executed for its own reasons in s771; nothing
  connected that to this target's blocker, because blockers live in `.sorry-db` attempt
  history and approvals live in `.proposals.json`. The two records do not talk.
- **Correcting the source rather than only the log.** The attempt-log entry supersedes the
  stale description for the briefing composer, but the docstring is what a human reads. Both
  now carry the correction and the route to re-confirm it.
- **Checking the sibling target's record while I was in there.** `spectralMeasureH`'s tie
  also matters to `Wightman_massGap_implies_OS_massGap` and to `stones_theorem_forward`; the
  s771 strengthening is load-bearing for more than one blocker, and none of their records
  mention it. Naming that here is cheaper than three more re-verifications later.
- **Not overclaiming the consequence.** The target is still open, still needs a structure
  change with live consumers, and this session did not make it attackable — it made it
  *correctly described*. Those are different, and the commit says so.

## What didn't work

No proof was attempted and none was available: closing `cpt_preserves_mass_gap` needs a field
`WightmanTheory` does not have, and adding it is a level-2 structure change. The falsifier
run therefore produced, again, **no movement on the target itself** — the second consecutive
data point in that direction.

The uncomfortable part is that both attack-sessions produced something valuable *other* than
progress on the target, which makes the hypothesis harder rather than easier to settle. I
would have preferred a clean result.

## Proof patterns discovered

1. **A stale blocker costs what a false one costs.** This record told eight briefings' worth
   of readers that the gap was three links wide when it is one. Nothing was ever wrong when
   written; it simply stopped being true and nothing re-checked it. Blockers are claims about
   the current tree and should be re-verified on the same schedule as any other claim.
2. **Approvals repair blockers silently.** `prop-2026-07-27-001` fixed half of this without
   anyone noticing, because the proposal queue and the attempt history are separate files
   with no cross-reference. Any structure-strengthening approval should trigger a re-read of
   every blocker that names the strengthened type.
3. **The defect direction can invert.** Four findings this run had wrong prose over right
   code. Here the *source docstring was accurate* and the *derived tracking record* had gone
   stale. Deriving a record from source does not protect it — it just moves where the rot
   happens.

## Difficulty calibration

- `cpt_preserves_mass_gap`: rated medium in the triage, actually blocked-on-a-structure-field.
  Unchanged as a target; sharply changed as a description. `medium → hard`, where the hardness
  is governance rather than mathematics.
- The re-verification itself: rated easy, actually easy — two greps and a field list, which
  is the third session running that the cheapest possible check produced the session's
  finding.
- I predicted the s655 claim would hold as written; expected confirmation, actual result was
  half-refutation. Sixth consecutive iteration where the first thing I believed was wrong.
- The Stone-bridge field as a repair: rated unknown, still unknown — I did not scope it, and
  saying so is better than guessing at it.

## Literature

- **Streater, R. F. & Wightman, A. S.**, *PCT, Spin and Statistics, and All That* (Princeton,
  1964), Thm 4-4 — the CPT invariance of the mass spectrum this target formalizes.
- **Stone, M. H.**, *On one-parameter unitary groups in Hilbert space*, Ann. Math. **33**
  (1932) 643, DOI 10.2307/1968538 — the theorem whose *statement* `WightmanAxioms.lean:533`
  asserts in prose and whose *content* no field carries. `PhysProof/Analysis/
  UnboundedOperator/StonesTheorem.lean` is the in-house road for it.
- **Reed & Simon**, *Methods of Modern Mathematical Physics* Vol. I, Thm VIII.6 — the
  multi-dimensional spectral theorem `jointSpectralMeasure` cites.
- `META/stone-bridge-plan-2026-06-14.md` and `prop-2026-06-15-002` — the standing plan and
  decision this target has been waiting on since June.

## Formalization insights

**A derived record decays differently from source prose, and the difference matters.** Source
docstrings rot when the code beneath them changes and nobody re-reads. Derived records —
attempt histories, triage verdicts, briefing sections — rot when a *different* file changes,
because nothing links the two. The first kind is caught by anyone reading the file. The
second is caught by nobody, because the file that would refute it is not the file anyone is
looking at.

That suggests the two need different instruments. Source prose wants a reader; derived
records want an *invalidation trigger* — when a structure gains a field, every blocker naming
that structure should be flagged for re-read. `prop-2026-07-27-001` strengthened
`SpectralMeasure` and silently made a tracked blocker half-wrong, and there was no mechanism
by which anyone would find out.

## In plain language

A machine has been marked out of order for a long time, with a note saying three wires are
disconnected. Thirty-one people have read the note and walked away.

Reading the machine instead of the note: someone soldered one of the wires two months ago,
for unrelated reasons, and never updated the note. A second wire turns out to have been fine
all along. Exactly one wire is genuinely missing — and the wiring diagram on the wall says it
should be there, which is why everyone assumed it was.

The machine still does not run. What changed is that the next person to look now knows it is
one wire and which one, instead of three and vague.

Analogy confidence: 91/100

## How this connects to the mass gap

CPT invariance of the mass spectrum is a consistency requirement on any Wightman theory, and
`cpt_preserves_mass_gap` is where this project states it. It sits on the Stone/PVM road —
the same road `spectralGenerator_extends` and `stones_theorem_forward` sit on, and the same
road the spectral programme of sessions 733–781 was building toward.

The re-priced blocker matters for sequencing. "Three independent fields, no data path" reads
as a deep architectural problem. "`WightmanTheory` lacks one field, and the reduction from
the layer above it already landed in s711" reads as a decision plus a bounded construction —
which is the same shape `prop-2026-08-05-005` has on the `HasCausalOrder` road, and the same
answer: the mathematics is closer than the record says.

## Sorry status changes

**None.** `cpt_preserves_mass_gap` keeps its `sorry` and this session did not make it
attackable — it made it correctly described. Open `8`, permanent `26`, done `684`, genuine `591`, vacuous `1`. No new declarations; the deliverable is a corrected blocker at source and in the
attempt history.

## What should happen next

1. **`prop-2026-06-15-002` (the Stone bridge) is smaller than its record implied.** It is one
   field on `WightmanTheory` plus the antiunitary-PVM conjugation layer; the reduction from
   that layer to this target already exists.
2. **Third falsifier run** — one more FATIGUED wall attacked directly, then heartbeat 521's
   hypothesis resolves. Two runs in, both produced findings but no target movement.
3. **Consider an invalidation trigger for blockers naming a strengthened structure.** This
   session's finding was only findable by accident; `prop-2026-07-27-001` silently repaired
   half a blocker in a file nobody re-read.
4. **Mischa's queue is ten**, `prop-2026-08-04-007` first.

## Session audit

- **`CPTTheorem.lean` builds clean**, 8279 jobs; documentation-only change, no declaration
  text altered.
- **Verified at source**: `WightmanAxioms.lean` field list read directly to confirm both the
  s771 tie and the absent Stone field before any claim was written.
- **One commit**, `e15df1d83`, pushed. Staged file-by-file.
- **Attempt logged** as `direct:`, explicitly superseding the s655 description that the
  briefing composer reads.
- **Nothing proved, and that is the correct outcome** — the deliverable is a blocker that is
  now true.
