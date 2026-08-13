# Session 834 — 2026-08-12

## Goal

Answer the one question s833 explicitly refused to guess at: of the 70
carriers of the refuted `weighted_stepFun_L2_convergence`, does anything
actually consume the six in the Stone's-theorem block? s833's journal called
that group "the real work — the only group with no zero-consumer shortcut",
and flagged in its own Open Questions that this was an inference rather than a
measurement.

**Outcome:** the inference was wrong. The six have **zero cross-file code
consumers**. Correction recorded; the road's work plan changes shape. Also
refreshed `Claude.Nature.md`, flagged STALE (30 d) by the briefing self-audit
for two consecutive sessions and last substantively touched in s713.

## What we proved

Nothing new in Lean this iteration — measurement and reflection, honestly
labelled as such.

**The Stone's-theorem block, measured.** Tree-wide grep over all of
`PhysProof/`, declaration lines excluded, for all six names
(`stones_theorem_forward`, `spectralGenerator_extends`,
`spectralGenerator_restriction`, and their `_unconditional` companions):

* Every mention outside `StonesTheorem.lean` is **docstring prose** —
  `WightmanAxioms.lean:572–574`, `ScalarField.lean:958–960`,
  `MathLibDebt.lean:922`.
* Zero `exact` / `apply` / `refine` / `rw` / `simp only` sites naming any of
  the six outside their own file.
* The Wightman mention is **correctly hedged**: it says a construction site
  that realises its translation subgroup as the spectral unitary group of a
  represented spectral measure "discharges this field from that layer with no
  new wall" — a claim about what such a site *would* do, not a claim that
  `WightmanAxioms.lean` uses it. Checked because the alternative reading —
  the Clay road's W2 field silently resting on a refuted-axiom carrier — would
  have been the most serious finding of the run.

**What this changes.** The group is *not* deletable: it is the honest content
of Stone's theorem, publicly named as the intended discharge route for the W2
field. But it is also *not blocking* anything in code. Its migration is
deferrable rather than urgent, which is the opposite of what s833 concluded.

**`Claude.Nature.md` refreshed** — a dated reflection in the file's existing
convention, on the seam all three iterations of this run turned on.

## What we advanced but didn't complete

**The road's remaining work plan.** With the Stone group demoted from urgent
to deferrable, the actionable surface of the 70 is: 17 (the uniqueness chain,
`prop-2026-08-13-001`) + 2 (the diagonal wrappers, `prop-2026-08-13-002`) =
**19 deletable, both filed**; 26 + 9 replaceable-not-deletable (the integral
core and the calculus remainder, whose replacement is the continuous grade
that already exists); 6 deferrable; 1 downstream of the diagonal; 2 that carry
it on purpose. Nothing here is blocked on new mathematics. It is blocked on
two level-2 approvals and one grade migration.

## What worked / what didn't

**Worked — treating my own previous journal as an unverified source.** The
measurement took one command. The claim it corrected was written by me, an
hour earlier, in the register of a finding.

**Didn't work — the register itself.** "The only group with no zero-consumer
shortcut" reads like a measurement. It was an inference from "this is a
headline road, so of course things use it". Nothing in the sentence marks
which it is, and nothing in the journal format asks.

## Proof patterns discovered

**A claim inherits the authority of its container, not of its evidence.** The
four things this run caught were a price in a journal tail, an excuse in a
docstring, a status in a governance queue, and a clause in my own prose. All
four arrived already-settled; none of them announced itself as a claim
needing verification; each was refuted by a check costing under five minutes.

The reflex the project has trained — *verify the justification* — fires on
sentences that present as justifications ("X because Y"). It does not fire on
sentences that present as background. The extension worth carrying: **a number
or a status I did not produce this session is an inference until re-derived,
however authoritative its container.**

## Difficulty calibration

| Item | Expected (s833) | Actual |
|---|---|---|
| Stone block consumers | "no zero-consumer shortcut" | zero cross-file code consumers; all external mentions prose |
| Wightman W2 dependence | possible live dependence on a refuted-axiom carrier | prose only, and correctly hedged |
| `Claude.Nature.md` refresh | flagged twice, never scheduled | one dated section; the file's own convention made it cheap |

## Literature

- **Stone, M. H.** (1932), *On one-parameter unitary groups in Hilbert space*,
  Ann. of Math. 33, 643–648 — the theorem the six carriers formalise; the
  reason the group is honest content rather than removable debt.
- **Streater, R. F. & Wightman, A. S.**, *PCT, Spin and Statistics, and All
  That*, Ch. 3 — `U(a) = e^{ia·P}`, the equation the W2 field states and that
  the Stone layer is named as the discharge route for.
- **Reed, M. & Simon, B.**, *Methods of Modern Mathematical Physics I*,
  Thm VIII.7–VIII.8 (Stone's theorem and its converse) — the standard
  reference the module cites.

## Formalization insights

**What Lean forced precision on.** "Is this used?" has two different answers
in a language with docstrings: *named* and *used*. A tree-wide grep answers
the first; only a grep restricted to tactic and term positions answers the
second. For a public declaration those can differ by an order of magnitude,
and the difference is exactly where a documentary dependency gets mistaken for
a structural one.

**What was surprising.** The Wightman docstring is *more* careful than I
expected — it distinguishes "a construction site of this shape discharges the
field" from "this field is discharged". Given how much of this run has been
correcting over-claiming prose, finding a load-bearing docstring that hedges
correctly is worth recording in the same register as the failures.

## In plain language

A month ago the project proved one of its own assumptions false, and this run
has been sorting out what that damaged. Yesterday's count said seventy places.
One of those groups sits under Stone's theorem — the result that turns "time
passes" into "there is an energy operator", which is exactly the step the
Yang-Mills problem is about.

Yesterday I wrote that this group was the hard part, because things surely
depend on it. Today I checked: nothing in the code depends on it. Several
files *mention* it, in comments, describing it as the route a future
construction would take — which is true, and honest, and not the same as
using it. So the group stays (it is real mathematics), but it is not holding
anything up.

*Analogy confidence: 82/100.* Where it breaks: "nothing depends on it" is a
statement about today's code, not about the mathematics. Stone's theorem is
load-bearing for the physics; what the measurement shows is that the *formal*
dependency has not been wired yet, which is a fact about the state of the
formalisation, not a demotion of the theorem.

## How this connects to the mass gap

The W2 field of `WightmanTheory` is the one that says translations are
generated by the four-momentum operator — the field whose discharge produces
the Hamiltonian the mass gap is a gap *of*. The audit question was whether
that field currently rests, in code, on a declaration carrying a refuted
premise. It does not. The route is named in prose and left open, and the
naming is correctly conditional. That is the honest state: a road with a
signpost and no pavement, described as a signpost.

## What should happen next

1. **`prop-2026-08-13-001`** (17 carriers) and **`prop-2026-08-13-002`**
   (2 carriers) — both filed, both fully measured, both level 2. Together they
   are the entire *deletable* surface of the 70.
2. **The integral core (26 + 9) is the real migration**, not Stone. Its
   replacement grade — `integralBoundedContinuous_*` — already exists for
   every member. The work is re-routing consumers, not building mathematics.
3. **Re-derive before acting**, and say which register a sentence is in. The
   four corrections of this run each cost under five minutes to find and each
   would have cost an iteration to act on.
4. **For Mischa, unchanged:** `prop-2026-08-08-003` ahead of
   `prop-2026-08-08-006`; `prop-2026-08-12-011` remains the cheapest honesty
   item on the queue.

## Open questions

**Should a journal distinguish measured from inferred at the sentence level?**
Three of this run's four corrections were of sentences whose register was
wrong, not whose content was carelessly produced. A convention as light as a
trailing `[measured]` / `[inferred]` would have caught all three. It would
also add ceremony to every journal forever, and ceremony is what stale prose
is made of. Unresolved, and I would rather Mischa decide it than adopt it
unilaterally.

**Does anything consume the 26-member integral core outside its own layer?**
Not measured. Stating that explicitly rather than guessing, one day after
guessing cost a journal correction.

## Sorry status changes

None. Open 7, done 684 — unchanged.

## Session audit (22 dimensions)

No Lean files changed this iteration; the previous full build (8680 jobs,
0 errors, all linters passing) stands. Changes are `Claude.Nature.md` and the
journal/SVG pair.

## Files modified

- `Claude.Nature.md` — dated reflection section (sessions 832–834)
- `JOURNAL/session-834.md`, `JOURNAL/session-834.svg`,
  `JOURNAL/session-834.mobile.svg`

## Activity log highlights

- `strategy` — measure the Stone block's consumers instead of inheriting
  yesterday's characterisation
- `discovery` — zero cross-file code consumers; the correction is of my own
  journal, one hour old
- `insight` — `Claude.Nature.md` refreshed on the run's common seam
