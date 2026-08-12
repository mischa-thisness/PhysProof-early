# Session 818 — 2026-08-12

## Goal

Codify the s815–s817 finding into `docs/AUDIT-PROTOCOL.md` so it stops living
only in journals. Named as a next step in two consecutive sessions.

**Outcome:** documented as Manual Audit Dimension #4. 0 sorrys closed; none
targeted.

## What we found

Nothing new — this session converts a finding into a reference. The finding:
`#axiom_carriers` answers *which declarations transitively use axiom A* and
cannot answer *which would still use A after their proofs were repaired*,
because that depends on the closure of their **hypothesis types**. A
`Prop`-valued definition used as a hypothesis binder injects its own closure
into the type of every theorem quantifying over it.

Recorded with the complete measurement (251 `Prop`-valued defs · 90 used as
hypothesis binders · 88 clean · `PVMRepresents` two refuted axioms ·
`GaugeEquivalent` a disclosed placeholder), the recipe for re-running it, and
both instrument traps that cost s816–s817.

**Deliberately not a 23rd automated dimension.** The doc warns twice that the
table's 22 rows must keep exact alignment with `integrity-summary.py`'s
`CHECKS`, and records that "23-dimension" branding was retired project-wide.
`name-exists-lint` got the same treatment as standalone-only #13. Following an
existing convention rather than inventing a slot for my own finding is the
whole of the discipline here.

## What we advanced but didn't complete

The dimension is documented and manual. Automating it would need a new
Lean-side command (closure of a declaration's hypothesis types) — plausible,
not scoped, and it would be a level-2 proposal.

## What worked / what didn't

**Worked — reading the document's own warnings before editing it.** My first
instinct was "add a 23rd dimension". The doc says, twice and emphatically, not
to; the count is load-bearing and has drifted before. The Manual Audit
Dimensions list is the sanctioned home and it cost nothing to use.

**Nothing failed.** Third consecutive session with no self-inflicted break,
after three that opened red or wrong.

## Proof patterns discovered

**A finding earns a row in a reference only when it also earns a recipe.** The
row is not "hypothesis types can be contaminated" but how to enumerate them,
what the complete measurement was, and the two ways the instrument lies. A
dimension without a procedure is a note.

**When a document warns about a specific drift, that warning is a constraint
on you.** `AUDIT-PROTOCOL.md` carries a paragraph about the count drifting and
a self-referential note that the same sentence had itself been stale. Adding a
23rd row would have been the exact failure it documents.

## Difficulty calibration

Estimated fifteen minutes; took fifteen. First accurate estimate in seven
sessions — and it is the first item that was purely writing with no
measurement attached, which is consistent with the s815/s816 suspicion that
shape is unpredictable exactly when work might turn into a repair.

## Literature

None earned. Internal only: `docs/AUDIT-PROTOCOL.md`.

## Formalization insights

The distinction the new row rests on is a Lean-specific one and has no
informal counterpart: on paper, "this theorem assumes P" carries no commitment
about P's own provenance, because a paper hypothesis is a sentence rather than
a term with a dependency graph. In Lean the hypothesis is a term, and its
provenance is inherited. That is why the axis exists here and is not a standard
item on anyone's audit checklist.

## In plain language

The library has a tool that answers "which results rely on this questionable
assumption?" It turns out that question has a second half nobody had asked:
some results rely on it not through their reasoning but through what they take
as *given* — and you cannot fix that by rewriting the reasoning. Three sessions
ago that distinction cost a planned repair; today it became a documented entry
in the audit manual, with the recipe and the complete count, so the next person
does not have to rediscover it.

Analogy confidence: 92/100
Breaks down where: "what they take as given" is ordinary enough in English that
the finding sounds obvious; the non-obvious part is that a *definition* used as
a hypothesis smuggles its whole dependency graph in, which has no informal
analogue.

## How this connects to the mass gap

Only through documentation. The measurement it records already bounded the
blast radius: `HasMassGap` is among the clean predicates, so the mass-gap
statement does not inherit the refuted axioms through its own hypothesis type.

## What should happen next

1. **`prop-2026-08-12-009`, `-008`, `-007`** — all waiting on Mischa; `-009`
   is the one that unblocks the spectral repair.
2. **Automating the dimension** — a Lean command for hypothesis-type closure
   would make it a real gate. Level 2.

## Open questions

- **`integrity-summary.py`:** should the manual dimensions be surfaced in the
  briefing at all? They are documented and invisible, which is one step better
  than undocumented and invisible, and one step worse than checked.
- **`GaugeEquivalent`:** still unexamined downstream — does anything treat
  gauge equivalence as established rather than assumed?

## Sorry status changes

None. Open 7 → 7.

## Session audit

- `docs/AUDIT-PROTOCOL.md` +35 lines; the "22 dimensions" count is unchanged
  in all three places it appears, verified after the edit.
- No Lean changes; build unchanged and green.

## Files modified

- `docs/AUDIT-PROTOCOL.md`
- `JOURNAL/session-818.md`, `.svg` (+ mobile twin)

## Activity log highlights

No new emissions beyond the lifecycle — this session converted an existing
finding into a reference rather than producing one.
