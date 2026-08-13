# Session 833 — 2026-08-12

## Goal

Execute the next item on the s826 refuted-axiom road. Its ordered first item,
`prop-2026-08-12-013`, showed `approved` in the queue and `laplaceKernel` was
still live in `WickRotation.lean`, so it read as outstanding.

**Outcome:** it was executed five sessions ago and the queue never said so.
Re-measuring member-level before touching anything — the discipline
`narrative_unit_is_not_closure_unit` exists for — found that the seven
declarations still bearing its name are *all pure kernel*, so its own stated
rationale is false for every remaining member. Recorded rather than executed.
The session then measured the road's actual size for the first time since
s803, landed the partition and a two-sided nesting pin as §14h, and filed the
cheapest two carriers as `prop-2026-08-13-002`.

## What we proved

**`SpectralGeneralCaseAudit.lean` §14h** — the road's size, its partition, and
a genuinely new invariant pinned two-sided:

```
assert_uses_axiom_matching  integralBounded_one uses "…weighted_stepFun_L2_convergence"
assert_not_axiom_matching   integralBounded_one uses "…integralBounded_indicatorBdd_tendsto_axiom"
```

Together with §14e's pin that `PVMRepresents` carries **both**, this pins the
claim that the two refuted axioms' carrier sets are **nested and unequal**:
they meet (at `PVMRepresents`) and they differ (at `integralBounded_one`).
Prose would have gone stale; these fail the build if either half stops holding.

**The measurement itself** (whole environment, 774,662 declarations):

| refuted axiom | reportable carriers |
|---|---|
| `weighted_stepFun_L2_convergence` (s800/s801) | **70** |
| `integralBounded_indicatorBdd_tendsto_axiom` (s803) | **34** |

Every one of the 34 is inside the 70, and structurally so: the second axiom's
own *statement* names `integralBounded`, so its type already carries the
first. **They are one repair, not two** — `prop-2026-08-08-005` asserted that
in prose without measuring it.

Partition of the 70 — recounted name by name, summing exactly:

| group | n | disposition |
|---|---:|---|
| `SpectralTheorem` uniqueness chain | 17 | deletable (`prop-2026-08-13-001`) |
| integral core (11 private + 15 public) | 26 | replaceable, not deletable |
| diagonal witnesses | 9 | 2 deletable (`prop-2026-08-13-002`), 7 have call sites |
| functional-calculus remainder + 2 predicates | 9 | follows the core |
| Stone's-theorem block | 6 | **construction, not deletion** |
| Riemann (`diagonalBKSpectralMeasure_represents`) | 1 | follows the diagonal |
| the refutations themselves | 2 | carry it *on purpose* — never debt |
| **total** | **70** | |

## What we advanced but didn't complete

**`prop-2026-08-12-013` — recorded, not executed, because there is nothing
left to execute.** Commit `92936be67` ("s828: execute prop-2026-08-12-013 —
retire the 7 measured carriers, keep the 8 pure ones") did the work. The queue
entry kept `status: approved` with only the standing-authorization note, so the
road's first item looked undone. Its resolution note now records the execution
and the re-measurement.

**`prop-2026-08-13-002` filed, not executed.** Two zero-consumer
measurable-grade wrappers in the diagonal functional calculus
(`integralBounded_diagPVM_of_continuous`, `_of_continuousAt`) — the
`prop-2026-08-12-007` shape, second sighting. Filed rather than executed
because deleting public declarations is level 2 and the standing authorization
names specific proposals; and because there is one real reason to hesitate,
which the proposal states rather than suppresses (the file's header uses the
measurable variants to document the honest maximal reach of dyadic sampling).

## What worked / what didn't

**Worked — re-measuring an approved proposal before executing it.** The
memory said measure member-level; it was written for the case where a
narrative chain is not a contamination unit. It caught a different failure:
the proposal was *already done*. One `collectAxioms` probe over its 14 names
returned seven `NOT FOUND` and seven `PURE KERNEL`, which is the whole story.
Then `git log -S "def spectralLaplace "` named the commit and the session.

**Worked — measuring the road instead of estimating it.** Nobody had run
`#axiom_carriers` on the refuted axiom since s803. The number moved (82 → 70),
and more usefully the *shape* is now known: three of the six groups are not
migration work at all (the two refutations carry it deliberately, and the
definitional core cannot be deleted, only replaced).

**Didn't work — reading the queue as a source of truth about the code.** My
first action this iteration was to pick the road's ordered first item from the
queue and start planning its execution. The queue is a record of *decisions*,
not of *state*, and nothing in the build checks it. This is the
`docstring_is_a_proposition` class one layer up, in the governance stack rather
than the source.

## Proof patterns discovered

**An approved proposal can go stale in both directions, and the queue records
neither.** Forward: it can be executed and still read as outstanding
(`prop-2026-08-12-013`, five sessions). Backward: its stated rationale can stop
holding for its remaining members (the seven survivors are pure kernel, so
"every one of them is warrant-empty" is now false of all of them). Executing it
verbatim today would have deleted pure-kernel code on a retired warrant.

**The check is two commands.** Before executing any approved proposal:
re-measure its member list with `collectAxioms`, and run
`git log -S "<a distinctive string from the proposal>"` — the execution commit
usually quotes the proposal's own id in its subject.

## Difficulty calibration

| Item | Expected | Actual |
|---|---|---|
| Execute prop-013 | ~150 LOC deletion, one iteration | 0 LOC — already done in s828; the work was the measurement that found that out |
| Road size | unknown; last figure 82 (s803) | 70, and the second axiom's 34 are a strict subset |
| Diagonal block deletability | unknown | 2 of 6 are zero-consumer; 4 have live call sites, one on the Riemann road |

## Literature

- **Ulam, S.** (1930), *Zur Masstheorie in der allgemeinen Mengenlehre*,
  Fund. Math. 16, 140–150 — the measurable-cardinal result behind
  `proj_inner_diag_of_measurable_agreement`'s independence, and the reason the
  all-sets grade is a set-theoretic rather than an analytic problem.
- **Banach, S. & Kuratowski, C.** (1929), Fund. Math. 14, 127–131 — the s733
  obstruction that makes the all-sets carriers uninstantiable at continuous
  spectrum, i.e. the reason most of the 70 have no future even if repaired.
- **Reed, M. & Simon, B.**, *Methods of Modern Mathematical Physics I*,
  Thm VIII.4 (domain density) and Thm VIII.6 — the two results the refuted
  axioms were introduced to stand in for.
- **Birman, M. & Solomyak, M.**, *Spectral Theory of Self-Adjoint Operators in
  Hilbert Space* (Reidel 1987), §5.1 — the dyadic-vs-Borel reading distinction
  that s803's countermodel turns on.

## Formalization insights

**What Lean forced precision on.** "Which declarations rest on axiom X" is a
question only `collectAxioms` can answer, and it answers it about *types* as
well as proofs. That is why the 34 nest inside the 70 rather than merely
overlapping: `integralBounded_indicatorBdd_tendsto_axiom`'s statement mentions
`integralBounded`, so the axiom itself is a carrier of the other axiom. An
axiom with no proof can still be contaminated.

**What was surprising.** Two of the 70 are the refutations. A census that
reports "70 declarations rest on a false premise" is, read naively, 70 things
wrong; two of them are the instruments that establish the premise is false and
are *supposed* to name it. Any future gate on this number has to exclude them
by name or it will punish the only declarations doing the right thing.

## In plain language

A month ago the project proved that one of its own assumptions is false — not
unproved, *false*: you can derive a contradiction from it. Everything built on
top of it is therefore not wrong-in-detail but empty: it establishes nothing,
however clean the proof looks.

The obvious next question is how much of the library that is. Nobody had
counted since the assumption was refuted. Today's count is seventy places, and
the useful part is not the number but the sorting: seventeen of them are a
sealed room nothing else opens onto and can simply come down; about fourteen
are the foundations, which have to be rebuilt rather than removed; six sit
under a headline result; and two are the very instruments that proved the
assumption false, which mention it on purpose and should never be counted as
damage.

*Analogy confidence: 84/100.* Where it breaks: "empty" is stronger than most
readers will hear. A theorem resting on a refuted premise is not merely
unsupported — anything at all follows from the premise, so the theorem carries
no information even when its statement happens to be true.

## How this connects to the mass gap

Six of the seventy are the Stone's-theorem block —
`stones_theorem_forward` and its `_unconditional` companion, plus the two
`spectralGenerator` results. Stone's theorem is how a Wightman theory gets a
self-adjoint Hamiltonian out of its time-translation group, so it is not
optional scaffolding on the Clay road; it is the step that produces the
operator whose gap the Clay statement is about. Knowing that exactly six
declarations there rest on a refuted premise — and that they are the group whose
migration actually costs something, as against the seventeen that can simply be
deleted — is the difference between "the spectral layer is contaminated" and a
work plan.

## What should happen next

1. **`prop-2026-08-13-001`** (17 carriers, the uniqueness chain) — largest
   single group, fully measured, replacement built and named in s832.
2. **`prop-2026-08-13-002`** (2 carriers, the diagonal wrappers) — cheapest,
   same shape as the executed `prop-2026-08-12-007`.
3. **The Stone's-theorem block is the real work.** Six declarations, no
   zero-consumer shortcut, and the only group on the list whose migration is a
   construction rather than a deletion. Nothing in the queue names it yet.
4. **Before executing any approved proposal**, re-measure its members and
   `git log -S` its id. Two commands; today they were worth a session.
5. **For Mischa, unchanged:** `prop-2026-08-08-003` ahead of
   `prop-2026-08-08-006` (the s826 ordering); `prop-2026-08-12-011` remains the
   cheapest honesty item on the queue.

## Open questions

**Should the two refutations be excluded from the carrier count by name?**
They carry the refuted axiom deliberately and correctly. Leaving them in makes
the headline number two too high and guarantees the count can never reach the
zero the standing directive retires itself at. Excluding them requires a
by-name allowlist, which is the suppression-roster shape `assert_axiom_carriers_confined`
was explicitly designed to avoid. There is a real tension here and it is not
resolved.

**Does anything actually consume the six Stone's-theorem carriers?** Not
measured this session. If the `_unconditional` companions are the only live
consumers, the group may be smaller than it looks — but that guess is exactly
the kind this session spent its time refuting, so it stays a question.

## Sorry status changes

None. Open 7, done 684 — unchanged. Session work was census, governance and
pin-side.

## Session audit (22 dimensions)

Targeted build clean (`SpectralGeneralCaseAudit`, with `SpectralUniqueness`
replayed); both new assertions pass. Full build run at close-out. The
two-sided carrier gate in `PhysProof.lean` is untouched — no declaration was
added or removed this iteration.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — §14h
  (road size, partition, nesting pin)
- `.proposals.json` — `prop-2026-08-12-013` resolution note corrected;
  `prop-2026-08-13-002` filed
- `JOURNAL/session-833.md`, `JOURNAL/session-833.svg`,
  `JOURNAL/session-833.mobile.svg`

## Activity log highlights

- `strategy` — re-measure prop-013 member-level before deleting anything
- `discovery` — the proposal was already executed and the ledger said otherwise
- `discovery` — the road has a size: 70 and 34, nested
- `pattern` — an approved proposal can go stale in both directions
- `insight` — the diagonal block is not a deletion unit: 2 of 6
