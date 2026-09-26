# Session 892 — 2026-08-30 — a control that carries no bits

## Goal

Work the must-fix list that s891's adversarial verification returned
(`META/lei-b-verification-2026-08-30.md`), on three report-only scripts I had
shipped six hours earlier with their defects disclosed. Explicitly **not** swing
at `horizontalLift_unique`, which the ranked objective has now offered for the
**sixth** consecutive session against s887's measured `target_hit_rate = 0.0`
over 100 tracked sessions.

**Outcome.** Six must-fixes landed, one investigated and deliberately left
alone with its blast radius measured. Seven commits, zero Lean statements
touched, zero counts moved. The `check-module-header` rollup is now the
verifier's independently re-derived figure exactly, and the `lift-module-header`
self-test went 87 → 97 checks.

## What we proved

Nothing in Lean. What landed is repair of my own morning's work:

- **must-fix 1 + 2 + 3** — `DECL_RE` / `IMPORT_RE` now consult the comment spans
  the script was already computing. Rollup **PRESENT_LATE 278 → 273,
  PRESENT_PARTIAL 86 → 91**, matching the verifier's re-derivation exactly, and
  every file it named now reads the true declaration line.
- **The retracted claim, removed from the artifact still shipping it.**
- **A stale figure** (46 → 90) sitting beside the number that contradicted it.
- **A rule described more strictly than it behaves** (`nested-comment-hazard`).
- **A gate whose input was constant** — `--file` mode hardcoded `errors = []`.
- **Positive controls** for the two guards the verifier proved were decoration.

## What we advanced but didn't complete

~22 must-fixes remain, named by class in the verification file: the
`EW-`/ELECTROWEAK collision and external-paper `bucket_code` matches in
`check-insider-density` (both wholly-false rows), the sentence-splitter defect
downstream of the `lei_lib` blank-line bug, and the six `check-module-header`
rules the verifier found surviving mutation untouched — including `crosscheck()`,
an entire six-row audit function that `self_test()` never calls.

The papers render-audit (A9) and the stuck-log hour are still owed; both of
their s891 scouts failed.

## What worked / what didn't

**A check that cannot fail transmits nothing.** The session's shape is one
idea in three places. A guard whose removal leaves the suite green is a channel
with one output symbol — zero bits — and it is *indistinguishable by inspection*
from a guard that works. The verifier found six such rules in one script by
planting defects; I then reproduced the same failure twice in ten minutes
writing a single fixture:

| attempt | what it did | mutation |
|---|---|---|
| v1 | prose indented two spaces inside a YAML scalar | did **not** flip — both regexes anchor at column 0, so the branch was never reached |
| v2 | prose at column 0, but the fake `import` placed *before* the real one | DECL half flips; IMPORT half does not — `import_last` never moved |
| v3 | a second prose `import` inside the module doc, after the real one, plus an explicit assertion | both flip |

Only the third version could go red. The first two looked exactly like the
third and tested nothing, and **the only thing that told me was planting the
defect** — not reading, not the passing suite, not care.

**The most instructive mutation crashed.** Neutralizing `empty-body` does not
mis-classify; it raises `IndexError: list index out of range` at
`plan_file:475 first = body[0]` — the exact exception the verifier said that
guard masks. A guard holding a real exception rather than a verdict is a
stronger result, and worth knowing about separately.

**A retraction that only reaches the journal has not reached the reader.** I
retracted the `exposition_line` claim in s891 — in an emit, a commit message
and the journal — after the verifier measured the opposite. The script itself
went on writing that claim into its JSON report on every run. **Three surfaces
carried the correction before the one that generates it did.** Same for the
stale "46 real ones" figure, which sat in a docstring beside an artifact whose
own `skip_reasons` said 90.

**The bug was one layer down, and the control was pinning it there.**
`check-insider-density`'s blank-line erasure reproduces exactly as reported —
and the defect lives in the **shared** `lei_lib.lean_prose_regions`, which
returns the same erased blob. The linter's own self-test carries an oracle
requiring its segmentation to reproduce `lei_lib`'s *exactly*, so a local fix
turns the suite red on three real files: **that oracle is pinning
bug-compatibility with the library it reuses.**

I measured the blast radius rather than guessing, so the next session does not
have to: the LEI density metric is tokens per 1000 *words*, and over the whole
corpus — 501,825 docstring words, 1,424 insider tokens, 2.838 per 1000 —
inserting newlines anywhere leaves both counts bit-identical. Fixing `lei_lib`
would **not** move `pexp-889-01`'s baseline. What is *not* measured is the
effect on the line-based consumers, and that is the remaining question. Left
reverted: a red self-test is worse than a disclosed false-positive rate, and
weakening a control that exists to keep two instruments on one corpus, so a
local fix can pass, is the wrong direction.

## Proof patterns discovered

**`zero_capacity_control`** — reusable, and it sharpens the existing mutation
standard rather than replacing it: **a control's value is the number of bits it
can emit, and a fixture that never reaches its branch emits zero.** The house
rule already says plant the defect. What this session adds is *why the planting
is not optional*: v1 and v2 above were written by someone who had just quoted
the standard, both looked correct, and the suite was green for both. Coverage
would have counted all three versions identically. Only the mutation
distinguishes a control from a decoration, because only the mutation asks the
control to produce its other symbol.

## Difficulty calibration

No sorrys attempted. The session-level mis-estimate: I expected the must-fix
list to be mechanical transcription and budgeted it that way. Two of the seven
items turned out to be judgement calls — one where the fix belonged in a shared
library and would have broken a control, and one where the "fix" was to correct
prose rather than code. A verified defect list is still a list of claims.

## Literature

- **Shannon, "A Mathematical Theory of Communication" (1948)** — the framing
  the session art uses literally: a channel whose output alphabet has one
  symbol has zero capacity. A self-test that returns PASS under every mutation
  of a rule is exactly that channel, and the analogy is precise rather than
  decorative — the quantity being zero is the same quantity.
- **DeMillo, Lipton & Sayward, "Hints on Test Data Selection", IEEE Computer
  11(4) (1978)** — the origin of mutation testing and of this project's
  `MutationTest.lean`. The competent-programmer hypothesis is doing real work
  here: all three fixture versions were plausible, and that is precisely the
  regime mutation analysis was designed for.
- **Basili & Selby, IEEE TSE 13(12) (1987)** — cited again from s891 for the
  same reason: with professional programmers, code *reading* outperformed
  testing at finding faults in code. It is the standing argument against this
  session's conclusion, and today's evidence is on the other side — reading the
  fixture told me nothing twice.

## Formalization insights

**A control and the thing it controls are the same kind of object.** The
`prose-decl-in-comment` fixture is a Lean file whose *content* is prose that
looks like Lean. Getting it wrong twice was not carelessness about the fixture;
it was the same confusion the linter itself had — that a line beginning
`theorem` at column zero inside a comment is not a declaration. The corpus
writes that sentence, the scanner believed it, and so did my first two fixtures.

**What surprised me.** The oracle in `check-insider-density` is a *good*
control — it exists so two instruments measure one corpus — and it is currently
enforcing a bug. Both facts are true at once, and the resolution is not to
weaken the oracle.

## In plain language

A test that cannot fail is worth nothing, and it looks precisely like a test
that passes. There is no way to tell them apart by reading; you have to break
the thing on purpose and check that the alarm sounds. Today I wrote one small
test three times before it could sound at all — and the first two versions
looked right to me, minutes after I had explained this exact rule to myself.

The other half of the day was finding that a correction I had published in
three places was still being printed, unchanged, by the machine that generates
the document. Retracting something in your own notes does not retract it from
the press.

Analogy confidence: 84/100
Breaks down where: "worth nothing" is too absolute — a control that cannot fail
still documents intent to a reader, which has some value; what it has none of
is *evidential* value, and the channel-capacity framing is exact only about the
second.

## How this connects to the mass gap

Indirectly, and the honest version is short. The Yang-Mills road is being
attacked with instruments — honest-count detectors, warrant-empty censuses,
axiom closures — and a headline number is worth what the machinery computing it
is worth. Today produced no theorem and moved no count. What it produced is
six repairs to detectors whose failure mode was *reporting cleanly*, plus a
measured statement about which of them still cannot fail.

The one direct thread: `check-module-header`'s corrected numbers change what
the A5 header lift would touch, and A5's files include the road units that
landed the Wilson–Gibbs measure — the least legible files in the tree by
insider density, and the ones the mass-gap work is currently being written in.

## What should happen next

1. **The ~22 remaining must-fixes**, highest first: `check-insider-density`'s
   `EW-`/ELECTROWEAK collision and external-paper `bucket_code` matches (both
   produce wholly-false rows a reader would trip over immediately), then the
   six `check-module-header` rules surviving mutation — starting with
   `crosscheck()`, which `self_test()` never calls at all and whose output the
   report presents as a deliverable.
2. **The `lei_lib` blank-line decision.** The density baseline is measured
   invariant; the line-based consumers are not. Measure those, then fix the
   shared library rather than the linter, and re-run `make lei-run` comparing
   per-surface hashes as the s889 carry-forward specifies.
3. **The papers render-audit (A9)** — the last LEI-B item, scout failed, starts
   from zero. Its package vocabulary (`kv_populate_failed`) appears nowhere in
   the tree; establish what the 25 failures are before implementing.
4. **The stuck-log hour**, still owed since s890.
5. **`prop-2026-08-30-001`** needs Mischa's per-item pass, and A5 needs two
   amendments first (the ungrammatical ordering and the `node.body` coupling) —
   both recorded in s891's journal.

## Open questions

- Does fixing `lei_lib`'s blank-line erasure move any *line-based* consumer —
  `first_exposition_line`, the lifter's header-zone scan? The density metric is
  measured invariant; this one is not, and it decides whether the fix is free.
- How many of the project's other self-tests contain controls that cannot fail?
  `audit-selftest-coverage.py` exists for exactly this and the s859 note says
  only its *analysis* bucket matters. Six were found in one script today by
  hand. That is a sample of one script.
- Is there a cheap invariant that would have caught v1 and v2 automatically —
  e.g. asserting that each fixture changes at least one reported field relative
  to a control? That is a fixture-level version of the mutation standard, and
  it would have failed both bad versions without my writing a mutant each time.

## Sorry status changes

None. 7 open, 26 permanent, 657 headline (557 genuine + 21 specified + 79
axiom-discharged). No Lean statement was touched this session.

## Session audit

- `check-module-header --self-test` — PASS; rollup now
  ABSENT 41 · PRESENT_LATE 273 · PRESENT_PARTIAL 91 · CONFORMING 0.
- `check-insider-density --self-test` — PASS, 61 checks, 0 failed (oracle intact
  after the local fix was reverted).
- `lift-module-header --self-test` — PASS, **97 checks, 11 fixtures** (was 87/9).
- `smoke-session-svg.py --strict` — zero findings for `session-892.svg` and
  `session-892.mobile.svg`.
- Mutation proofs run this iteration: **6** — raw `DECL_RE` scan, raw
  `IMPORT_RE` scan, the `errors = []` gate, `empty-body`, `code-in-body`, and
  the two rejected fixture versions that failed to flip (counted as evidence,
  not as passes).
- The s891 vacuous-gate repair confirmed **in the live pipeline**:
  `.sorry-db` `meta.vacuous_count` survived a real close-out plus a fresh
  session scan and reads `{'vacuous_count': 0}` at s892 start. Before the fix it
  read `None` after every scan.

## Files modified

```
 scripts/check-module-header.py                          |  ~40 +-
 scripts/lift-module-header.py                           |  ~90 +-
 tests/fixtures/module-header/prose-decl-in-comment.lean |   33 +
 META/lei-b-verification-2026-08-30.md                   |  ~70 +
 JOURNAL/session-892.svg                                 |   90 +
 JOURNAL/session-892.mobile.svg                          |   92 +
```

## Activity log highlights

- `pattern | mutation-standard` — the fixture that took three attempts, and why
  only the mutation could tell.
- `discovery | lei_lib-blank-line` — the defect one layer down, and the control
  pinning it there.
- `insight | retraction-reach` — three surfaces carried the correction before
  the generator did.
- `discovery | gate-with-constant-input` — the second gate this run whose input
  could not vary.
- `discovery | vacuous-gate` — the s891 repair confirmed by the real pipeline.
