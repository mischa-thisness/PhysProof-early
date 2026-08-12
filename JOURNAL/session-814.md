# Session 814 — 2026-08-12

## Goal

Three items from s813's next-list: make `silent_findings` name its instances;
sweep for the classifier-evasion shape it had turned up (four known instances,
no sweep); and the two process metrics that came due.

**Outcome:** all three, and the sweep found the shape on the **Clay Millennium
headline declaration**. 0 sorrys closed; none targeted.

## What we found

**`silent_findings` now names its instances.** s813 spent an hour answering
"which declaration?" for a metric that had read `silent: 1 ⚠` in every briefing
for fifteen sessions. It carries a `detail` block now.

**And the Clay headline's docstring said `genuine` above a comment saying
otherwise.** s813 found `jost_cpt_theorem` with a docstring claiming `genuine`
proof-kind over an in-body `CLASSIFICATION` comment — written by the s797
audit — saying `axiom_discharged`. Three more, all the same shape, all on the
millennium road:

| declaration | docstring claimed | ledger |
|---|---|---|
| `yang_mills_existence_and_mass_gap_unconditional` | "**STATUS: `genuine` proof-kind**" | axiom_discharged |
| `lattice_to_wightman_unconditional` | "The proof does genuine composition" | axiom_discharged |
| `os_reconstruction_with_mass_gap_unconditional` | "genuine logical work beyond \"first token is axiom\"" | axiom_discharged |

The last is both defects at once — a genuineness claim *warranted by what a
detector's rule does not match*. The Clay one also still carried an inline
comment in its proof repeating the retracted argument ("a genuine structural
reconstruction … not naked axiom dispatch").

**One cause.** s797's audit corrected the *comment* layer on all four and left
the *docstring* layer standing. The ledger was right the whole time; the prose
a reader meets was not.

All four corrected in place — claim replaced, not annotated underneath — and
the honest content preserved (the Clay docstring still says in terms that this
is not a proof of the Millennium Prize, and now points at s801 and
`prop-2026-08-08-006`).

**And the class is now checkable.** `scripts/detect-docstring-kind-mismatch.py`:
an assertive docstring claim about a declaration's own proof-kind must agree
with the ledger. Filed `prop-2026-08-12-008` to wire it into `INTEGRITY_CHECKS`
rather than wiring it myself (level 2).

## What we advanced but didn't complete

- **The detector is runnable, not wired.** Deliberate — adding a script that
  lifecycle commands call is level 2. Until the proposal lands, it is a
  detector nobody runs, which is the s813 finding about itself.
- **The four private helpers** (`pexp-811-01`) are still the honest migration
  surface at the `hfc.measurable` seam, and would be the first *repair* in this
  arc rather than another diagnosis.

## What worked / what didn't

**Worked — the procedure step, on its first real test.** `pexp-813-01` says:
report the members, never only the count. The sweep returned 11 + 8 hits; had
I reported those numbers, both would have been wrong. Reading them: Shape A had
**zero** new defects (dominated by s797's own correction language, which quotes
the defect to reject it, plus two artifacts — a "dodge the Pattern 5 tax"
elaboration note and a disclosure in `SU2Irreps` that uses detector-silence as
a reason to *distrust* its own pin). Shape B had 8 hits of which 3 were real,
six being the `_unconditional`-companion idiom naming its sibling. Enumerating
caught the imprecision in the same hour instead of three sessions later.

**Worked — controlling the new detector against real pre-fix text.** Not
fixtures: the actual old docstrings, fetched from git. 4/4 caught. A fixture
control would have proved only that I can write a regex that matches a string I
wrote.

**Didn't work — my first control run reported jost as MISSED.** It was
revision arithmetic (HEAD~4, not HEAD~3), and I checked before recording it as
a detector limitation. The near-miss is the point: a control that fails for a
reason *outside* the thing under test is how false limitations get written down
as facts.

**Didn't work — the detector's first draft failed its own self-test**, because
I suppressed a claim whenever retraction language appeared anywhere in the
docstring. A correction states the true kind first and quotes the retracted one
second, so that rule silenced exactly the corrected docstrings it should read
as correct. Retraction language is now checked only *before* a match.

## Proof patterns discovered

**Suppression rules need a direction.** "Ignore this claim if retraction
language is nearby" is wrong; "ignore it if the retraction *precedes* it" is
right, because corrections are written claim-first. A symmetric window makes a
detector blind to the population that has already been fixed — which is the
population you most want it to read correctly, since that is what proves the
fix held.

**Control a detector against the real prior text, not a fixture.** Git has the
defect verbatim. A fixture proves your regex matches your own prose.

**Build the index from the reports, not the summary.** The summary carries
counts; the reports carry members. Reading the reports also means the index
cannot drift from the union the classifier actually uses — the exact s813
one-sided-wiring failure, avoided by construction rather than by remembering.

## Difficulty calibration

Estimated as three small items. Two were; the sweep was not — it turned into a
finding on the Clay headline plus a new detector. Fourth consecutive session
where the size estimate was roughly right and the *shape* was wrong. I am
starting to think the shape is not estimable in advance for audit work,
because the whole point of an audit is that you do not know what is there.

## Literature

No new mathematics. The governing internal references are
`docs/AUDIT-PROTOCOL.md` (fabrication vs staleness — these docstrings were
*stale corrections*, a third category: true when written, falsified by a later
audit that did not reach them) and Core Principle 5, which the corrected
comments cite verbatim.

## Formalization insights

**What the tree forced precision on.** "Which claim does a reader meet?" is not
a question Lean has an opinion about, and it turns out to decide the honesty of
four headline declarations. The kernel checks the proof; the classifier checks
the proof-kind; nothing checked which of two contradictory sentences appears
first. That gap is now a script.

**What was surprising.** That the ledger had been correct throughout. My
instinct on finding "docstring says genuine" was that the count must be
inflated. It was not — `classify-proof-kind.py` counted all four as
axiom-discharged from s797 onward. The defect was entirely in what a human
reads, which is exactly the surface the honest-count framework does not cover
and never claimed to.

## In plain language

The library's central claim — the Yang–Mills mass gap, the Clay Millennium
problem — is formalised as a theorem whose proof is, honestly, "an axiom says
so". The bookkeeping has recorded that correctly since last August. But the
explanatory note attached to the theorem, the paragraph a person actually
reads, said the proof was genuine work. An audit had already written the
correction — underneath, in a code comment — and a reader meets the note
first, so the correction never arrived.

Three more theorems on the same road had the same arrangement, from the same
audit. All four now say what they are, in the place a reader looks. And because
fixing prose with prose is how this recurs, there is now a program that
compares what a docstring claims against what the ledger says, tested by
running it on the four old versions retrieved from version control — it catches
all four.

Analogy confidence: 93/100
Breaks down where: "an axiom says so" undersells the axiom, which encodes a
named body of constructive QFT that people are genuinely trying to formalise;
the theorem is honest scaffolding, not a pretence. What was dishonest was only
the label on it.

## How this connects to the mass gap

Directly, and it is a correction to the project's own storefront rather than to
its mathematics. `yang_mills_existence_and_mass_gap_unconditional` is the
declaration the whole Yang-Mills anchor points at. Its status is unchanged —
axiom-discharged, resting on `constructive_yang_mills_existence_axiom`, which
s801 additionally showed is FALSE as quantified. What changed is that its
docstring now says so, where before it said `genuine` proof-kind.

## What should happen next

1. **`prop-2026-08-12-008`** — wire the detector. Until then it is a check
   nobody runs.
2. **`prop-2026-08-12-007`** — the two zero-consumer carriers.
3. **The four private helpers** (`pexp-811-01`) — the first actual repair.
4. **`pexp-813-01` (~s817)**, **`pexp-811-01` recorded**, **`pexp-809-01`
   2.0**, **`pexp-810-01` flat at 1.0 with the reason stated**.
5. **For Mischa:** queue of 14 — `prop-2026-08-08-006`, `-005`, `-003`, `-001`,
   `-002`, `prop-2026-08-09-001`, `-08-10-001`, `-08-12-001`, `-002`, `-004`,
   `-005`, `-006`, `-007`, `-008`.

## Open questions

- Are there stale *corrections* elsewhere — claims true when written and
  falsified by a later audit that reached the ledger but not the prose? This
  session found a class of four from one audit. The 2026-08-06 audit touched
  many more declarations than four.
- The detector checks docstring-vs-ledger. It cannot check docstring-vs-truth,
  and the ledger is itself a detector's output. What checks the ledger when the
  detectors are the thing that is wrong?

## Sorry status changes

None. Open 7 → 7. Counts unchanged: genuine 580, axiom_discharged 81, headline
682, silent 0/0/0.

## Session audit

- Full build green: 8680 jobs, exit 0.
- `detect-docstring-kind-mismatch.py --self-test`: PASS (3 fixture shapes).
- Control against pre-fix text from git: **4/4 caught**; live tree 0 hits.
- `silent_findings.detail` verified by disabling the auto-registrar and
  removing an entry — control fired, `detail` named `jost_cpt_theorem`.
- Caught myself dropping `meta.vacuous_count` via an ad-hoc `json.dump` on
  `.sorry-db` (the `sorrydb_guard_erases_permanent` hazard); restored from git
  and regenerated through the sanctioned writers.
- `pexp-809-01` 1.0 → 2.0; `pexp-810-01` flat at 1.0 with reason;
  `prop-2026-08-12-008` filed.

## Files modified

- `scripts/classify-proof-kind.py` — `silent_findings.detail`
- `scripts/detect-docstring-kind-mismatch.py` — new
- `PhysProof/Targets/YangMillsMassGap.lean`, `MassGapFromLattice.lean`,
  `MassGapFromOS.lean` — the three corrected docstrings
- `.proof-kind-summary.json`, `.process-experiments.jsonl`, `.proposals.json`
- `JOURNAL/session-814.md`, `.svg` (+ mobile twin)

## Activity log highlights

`counterexample` on the Clay headline's docstring; `pattern` on the sweep as
the first test of `pexp-813-01` (11 + 8 hits, 3 real — enumeration caught it in
the same hour).
