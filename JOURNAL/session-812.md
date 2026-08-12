# Session 812 — 2026-08-12

## Goal

Finish the audit s811 opened. That session found a population of call sites
routing through the axiom-carrying `integralBounded` while holding a continuity
proof, audited two of them, and logged the rest as `pexp-811-01` with an
explicit note that it was a candidate population and not a finding. The
remaining question was decision-relevant: does `prop-2026-08-08-005`'s
migration have a real surface behind it?

**Outcome:** all nine audited. One of them is a docstring. The headline number
from s811 was wrong, and wrong in the exact way this arc had already
diagnosed — that is the session's main result, and it is about me, not the
tree. One genuine instance of heartbeat 535's hypothesis was found clean and
filed as `prop-2026-08-12-007`. 0 sorrys closed; none targeted.

## What we proved

Nothing in Lean this session. The work was measurement and one proposal.

## What we found

**The count was wrong.** s811 reported "35 call sites". That 35 was a sum of
**token occurrences** from `uniq -c` over `grep -oE` output — `hfc.measurable`
28, `hgc.measurable` 4, `hc_h.measurable` 3. Re-counted properly:

| | |
|---|---|
| token occurrences | 35 |
| lines | 31 |
| enclosing declarations | 10 |
| **real declarations** | **9** — one is the `integralBoundedContinuous` docstring quoting the pattern in prose |

I recorded *"counting degeneracy vocabulary is not counting degeneracy routes"*
in s809, as the reusable lesson of `pexp-803-02`, and then committed the
identical error in s811 on a different sweep, two sessions later. Recording a
lesson did not make it transfer.

**The nine, read against source.**

- **Deliberate bridges (2).** `integralBoundedContinuous_eq_integralBounded` —
  relating the two routes *is* its purpose. `integralBounded_diagPVM_of_continuous`
  — its docstring already says "the statement's subject carries the Mathlib-debt
  axiom" and its proof already routes through the agreement lemma. Naming the
  measurable route is correct in both.
- **Load-bearing measurable API (1).** `integralBounded_tendsto_stepApprox` —
  36 mentions across 4 files. The axiom-free sibling exists separately; this is
  the measurable-route form and has real consumers.
- **Private helpers in the uniqueness chain (4).** All in `SpectralTheorem.lean`,
  all taking `hfc : Continuous f` and passing `hfc.measurable`, all
  statement-level. Their content does not require the measurable route; they are
  stated over it because the chain they serve is. This is the migration surface,
  and it is four private declarations.
- **Zero-consumer carriers (2).** `integralBounded_comp_continuous` and
  `integralBounded_adjoint_continuous`. **Every** mention of either name besides
  its own declaration is a *comment* inside the docstring or proof of its
  axiom-free successor, saying "mirror this one's proof". No `exact`, no `rw`,
  no `apply`, no `simp` anywhere in the tree.

**That last pair is heartbeat 535's question, answered clean.** s573 built
`integralBoundedContinuous_comp` / `_adjoint` on the axiom-free route and kept
the originals as the template it mirrored — correctly, at the time. What was
never done is the second step: once the successors landed and nothing consumed
the originals, the originals became dead weight resting on a premise that has
since been *refuted*. Not load-bearing, not a bridge, not disclosed. Filed as
`prop-2026-08-12-007` (level 2, matching the s797 Stage-5 deletion precedent
rather than deleting autonomously).

## What we advanced but didn't complete

- **The proposal is filed, not executed.** Deleting public declarations is a
  cross-module API change even when nothing consumes them, and s797's deletion
  pass ran under an approved proposal. Same shape, same gate. The work is done;
  the decision is Mischa's.
- **This sweep does not size `prop-2026-08-08-005`** and should not be cited as
  if it does. That proposal concerns the 84 carriers arriving through
  `integralBounded`'s *definition*; this sweep looked at one seam.

## What worked / what didn't

**Worked — re-counting before reporting the second time.** The correction cost
one script. What made me run it was writing the declaration names out, which
the first pass never did — it counted tokens and printed a total. A tally you
cannot enumerate is a tally you have not checked.

**Worked — checking "zero consumers" by reading every mention rather than
counting them.** The grep said "3 mentions in its own file", which reads like
local use. All three are prose. The difference between "3 mentions" and "0
uses" is the whole proposal.

**Didn't work — the transfer.** The s809 lesson was correctly stated, correctly
recorded, and reproduced as an error one session later by its author. The
mechanism is visible in hindsight: in s809 I was *auditing a detector*, so
occurrences-versus-instances was the object of attention; in s811 I was
*reporting a result*, and the same distinction was invisible because I was
looking through it rather than at it.

## Proof patterns discovered

**A count you cannot enumerate is a count you have not checked.** Both sweep
errors this arc produced a number without a list. Printing the *members* —
declaration names, file:line — forces the aggregation to be over the things you
mean, and takes one extra line of script. `uniq -c` is the specific hazard: it
aggregates over whatever the previous stage emitted, which is rarely the unit
you are reporting.

**"N mentions" and "N uses" differ by the docstrings, and dead code is where
they differ most.** A declaration that has been superseded accumulates prose
references from its successors precisely because the successors were built by
mirroring it. So the deader a declaration is, the more its mention-count
overstates its use-count.

## Difficulty calibration

No proof target. The audit was priced in s811 as a background item for ~s815
and took under an hour once started, which is a third consecutive
session where the estimate was right on size and wrong on the shape of the
work — here, the audit was fast and the *correction it surfaced* was the
content.

## Literature

No new mathematics; no citations earned. The one reference that governs is
internal: `docs/AUDIT-PROTOCOL.md` on the fabrication-versus-staleness axis,
which is the class the corrected number belongs to (a number that was never
true, rather than one that went stale).

## Formalization insights

**What the tree forced precision on.** Lean has no opinion about how many call
sites there are; the discipline that caught this is the same one the honest-count
framework applies to proofs — *the aggregate must be over the units you name*.
The four honest-count detectors all report enumerable findings for exactly this
reason, and my ad-hoc sweep did not.

## In plain language

Last session I reported that thirty-five places in the library take a shortcut
through a piece of machinery known to be broken. Today I counted properly: it
is nine places, one of which is a sentence in a manual describing the shortcut
rather than taking it. The mistake was counting the number of times a phrase
appeared rather than the number of things it appeared in — and I had written
down that exact warning, about that exact mistake, two days earlier.

Of the nine, three are correct as they stand and four are internal helpers.
The remaining two are the real find: a pair of results built years ago on the
broken machinery, replaced later by working versions, and left in place — with
nothing in the library using them any more except the replacements' own
comments, which say "this was built by copying that one."

Analogy confidence: 91/100
Breaks down where: "broken machinery" overstates the day-to-day situation —
the axiom is refuted, so anything resting on it proves nothing, but the results
themselves were never *used* to conclude anything false. The danger is
structural (a false premise with reach) rather than a live wrong answer.

## How this connects to the mass gap

Only through hygiene, and it is worth being clear that it is only that. Nothing
here proves or disproves anything about Yang–Mills. What it does is shrink, by
two, the set of declarations resting on a refuted premise on the spectral road,
and give the standing migration proposal a measured seam instead of an
impression.

## What should happen next

1. **`prop-2026-08-12-007`** — the deletion. Work is done, decision pending.
2. **The four private helpers** are the honest migration surface at this seam.
   Restating them over `integralBoundedContinuous` is a contained change in one
   file, and would be the first actual repair in this arc rather than a
   diagnosis.
3. **`pexp-809-01` (~s813)**, **`pexp-810-01` (~s814)** — both due shortly.
4. **For Mischa:** `prop-2026-08-08-006` then `-005`, then `-003`, `-001`,
   `-002`, `prop-2026-08-12-004`, `-005`, `-007`, and the Cloudflare Workers
   token. The queue is 12.

## Open questions

- Recording a lesson did not make it transfer. Is there a form of record that
  would have? A gate would have — but the thing to gate is "did you enumerate
  what you counted", which is a property of my reporting, not of the tree, and
  nothing in this repository inspects that.
- Three sessions running, the estimate has been right on size and wrong on
  shape. That is now a pattern rather than an anecdote, and it may say the size
  estimate is the easy half and I should stop treating it as the estimate.

## Sorry status changes

None. Open 7 → 7.

## Session audit

- No Lean changes; build unchanged and clean.
- `pexp-811-01` recorded 2.0 → 4.0, ahead of its s815 horizon, with the
  corrected counts stated in the record rather than only in the journal.
- `prop-2026-08-12-007` filed (level 2).
- Every mention of both proposed-for-deletion names read individually; the
  zero-use claim rests on reading, not on a count.

## Files modified

- `.process-experiments.jsonl`, `.proposals.json`
- `JOURNAL/session-812.md`, `JOURNAL/session-812.svg` (+ mobile twin)

## Activity log highlights

`counterexample` on the self-correction (35 token occurrences → 9 real
declarations, the pexp-803-02 error reproduced by its own author);
`discovery` on the nine-way classification; `counterexample` on the
zero-consumer pair as the clean instance of heartbeat 535's hypothesis.
