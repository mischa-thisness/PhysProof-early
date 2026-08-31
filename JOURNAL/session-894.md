# Session 894 — 2026-08-30 (an erasure filed as an error)

## Goal

Decline the ranked #1 for the eighth consecutive session and work the durable
queue instead: the ~13 remaining must-fixes in
`META/lei-b-verification-2026-08-30.md`, the `lei_lib` blank-line decision the
last two sessions left open, the papers render-audit (A9) that starts from zero,
the twenty-one abandoned-briefing episodes, and A12's content half.

`horizontalLift_unique` declined on the standing warrant: s887 measured
`target_hit_rate = 0.0` across 100 tracked sessions with both extractors
verified, and s887–s893 each declined it on exactly that. Not re-litigated, not
swung at.

**Outcome:** 13 commits. The LEI-B verification list is **code-complete** — all
32 must-fixes across its three scripts are landed (6 in s892, 3 in s893, 12
today), and what remains is one decision for Mischa rather than one edit. The
insider-density headline moved **1156 → 1125**, which is 31 of the ≥34 false
rows the s891 adversarial verification measured, with all four of its named
causes retired. A9 was answered and inverted: 20 of its 25 "render failures"
were the harness, and the harness fault was *hiding* three live KaTeX errors.
The twenty-one abandoned briefings were answered with a verdict — no work was
lost — plus a retraction mechanism and the watchdog's first self-test. A12's
Information Bridge tour is authored end to end.

Zero Lean statements touched. Seventh consecutive session; see *Open questions*.

## What we proved

Nothing in Lean. Everything below is instrument work, and the honest unit is a
measurement or a control, not a theorem.

**The insider-density arc, 1156 → 1125, every removal read at source.**

| fix | rows | mechanism |
|---|---:|---|
| foreign-literature `bucket_code` | 1 | `D1a`/`D2a` at `CommonModel.lean:200` are the Common Model of Cognition's own assumption labels, quoted from Steine-Hanson, Koh & Stocco (2018) |
| `lei_lib` blank-line erasure | 19 | fixed in the **shared library**, not the consumer |
| sentence splitter's uppercase-only opener | 8 | a backticked lowercase identifier or a bare session id also ends a sentence |

The `bucket_code` fix is the one I am most confident about, because the file
already contained its own argument. `PROJECT_ACRONYMS` is a curated exact-match
list, explicitly chosen because "a generic all-caps heuristic drowns in SU, QED,
QCD". `bucket_code` was the one place the file departed from that, and the
departure is what produced the false row. Measured the whole tree first: fifteen
distinct shape-matching tokens exist, **nine** are
`detect-unfalsifiable-prediction.py`'s own finding-class codes in a different
script, two live only inside this file's comment, two are the foreign labels —
and exactly two, `D3a`/`D3b`, are live PhysProof referents.

**Eleven rules that scored identically to an always-false constant, now pinned.**
`template_literal_ok`, `title_is_module_path`, the `untitled` branch,
`PROVENANCE_RE`'s negative side, `EXPANSIONS`, `is_reader_prose`,
`UI_EXCLUDE_RE`, the base64 lookarounds, the `over-limit` gloss, mirror-mode
placement, and the no-imports position branch. Four new fixtures, and every
control mutation-proved to name its own case.

The one that matters beyond its own script: `template_literal_ok = 0` is the
`IMPOSSIBLE-AS-WRITTEN` row — the finding that a Lean `/-!` is a command and
cannot precede an `import`, which is why `prop-2026-08-30-001`'s A5 needs an
amendment before anyone applies it. Three sessions of journals quoted that
number. Nothing checked it.

**A9, and it inverts the package's framing.** All 25 of the s848 run's failures
sit at node indices 0–22 of 235; from index 23 on there are 210 passes and 2
failures in 212 audits. Three probes: the first failing file populates cleanly
now (exit 0); warm calls take ~900 ms against a 15 000 ms budget; failing and
passing static-HTML sizes are indistinguishable (median 25 768 vs 24 671).
Re-audited that exact window: **22 of 25 pass**.

And the three that still fail carry real KaTeX errors nobody could see, in two
classes, both in the **generated** HTML rather than Lean source.

**Then the full cold run settled it, and settled the retry too.** I had recorded
the retry as an unproved mechanism fix "because reproducing those conditions
means reproducing the run" — and then reproduced the run, in the background,
while four other units landed. 245 node audits from cold:

| | s848 published | honest recount of the same data | after the harness fix |
|---|---|---|---|
| pass / total | 225 / 250 | 215 / 240 | **236 / 240** |
| distinct files | (not reported) | 235 | 235 |
| harness faults | (not separated) | 21 | **0** |
| render failures | (not separated) | 4 | 4 |

**Twenty-one harness faults to zero.** And the four survivors are exactly the
ones predicted: `CompactSimple`, `MatrixLieGroup`, `SOConnectivity`,
`CouplingUnification`. `HBTCoherenceTest`, the s848 `no_katex` outside the
window, passes with 120 KaTeX elements.

Two of those four were audited at node indices 1 and 4 — *before* the
`psmallmatrix` export landed mid-run — so the committed artifact does not
reflect their fix. A targeted re-audit does: `compact_simple` 229 KaTeX / 3
errors → **232 / 0**, `so_connectivity` 214 / 1 → **215 / 0**. The live
render-failure set is therefore **two**: `MatrixLieGroup` (the unescaped `<`,
deliberately not fixed) and `CouplingUnification` (unexamined).

**The twenty-one abandoned briefings: no work was lost.** 21 of 23 flagged
sessions wrote a real journal (8.8–46 KB) and authored commits. s819 orphaned 93
lines and s820 rescued them. s827 is the only session with no commits at all,
and s826's own journal, written that hour, says why: a warm start minted the
number while a detached replay held the loop lock, and the phantom guard rewound
it. Its one artifact, heartbeat 548, survives.

## What we advanced but didn't complete

- **The A5 lift stays unapplied, and now for a second reason.** The ordering
  defect (s891) is joined by the blind spot the verification names as its
  largest item: 93 of 207 planned lifts move the *smaller* of two invisible
  prose blocks, because `header_zone_has_moduledoc` only scans after the last
  import. That is a decision for Mischa, not a commit.
- **The two KaTeX defect classes are named and localized, one fixed.**
  `psmallmatrix` is retired at the exporter. The raw `<` inside math is not:
  measured at 33 instances across 16 files, but at least one class of those is
  *deliberate* markup (`\text{<code>…</code>}`), so a blanket escape would break
  it and I left it named rather than guessed at.
- **Two render failures outside the startup window** — `CouplingUnification`
  (reproduced in this session's full run) and `HBTCoherenceTest` — are
  unexamined.
- **A12 is one pathway of nine.** `information-bridge` 0/6 → 6/6; four of those
  six entries are shared with `it-from-bit`, so it went 0/9 → 4/9 free.
  Coverage 26/75 → 36/75.

## What worked / what didn't

**Worked: measuring the thing before deciding whether to touch it.** The
`lei_lib` question had been open two sessions on one unmeasured axis. It took
one script: every scalar `lean_prose_regions` returns is invariant across all
405 files — `first_exposition_line` 0 changes — because the scalars come from
line indices and the fix only appends to a text blob. The lifter's header-zone
scan never calls the function at all. Two sessions of hesitation, ten minutes of
measurement.

**Worked: letting an oracle do its job.** s892 refused to weaken the
cross-instrument segmentation oracle and left the fix reverted. Fixing `lei_lib`
turned that oracle red immediately and named the second place the same bug
lived, forcing both into one commit. That is exactly what an oracle across two
instruments is for, and s892 was right not to touch it.

**Didn't work, three times, same shape.** A cross-file coupling guard I wrote
passed on the explanatory comment I had written three lines above the code. An
`i.e.` fixture fired whether or not the rule existed, because the id was on the
wrong side of the abbreviation. And a mutant that was supposed to empty a table
— `EXPANSIONS = {} or {...}` — returns the original dict, because `{}` is falsy,
so a good control looked decorative. In all three the check returned a confident
verdict about something it had never reached.

**Didn't work: a probe run from the wrong place.** To reproduce the reported
`--dir` crash I ran a copy of the script from the scratchpad. It did not
reproduce — because the script computes `ROOT` as
`Path(__file__).resolve().parent.parent`, so the *copy's* root swallowed my test
directory and `relative_to` succeeded. Re-run in place, it exits 1 on an
unhandled `ValueError`. Where you run the probe is part of the probe.

**Nearly shipped: a regression, caught by counting.** The re-export that fixes
`psmallmatrix` changed **four** files when two were expected. The other two are
`.papers-db` sitting behind the on-disk HTML: it carries the pre-rename
`kerr_shadow_diameter_coefficient_value` where the Lean has said `radius` since
s704/s709, and states the α⁻¹ band as `[137, 137.04]` where the Lean says
`Set.Icc (13703/100) (13704/100)`. Both reverted. Two is not four was the whole
of the catch.

## Proof patterns discovered

**AN ERASURE FILED AS AN ERROR.** This is the session's shape and it has a
precise name in information theory. In Elias's binary erasure channel (1955) the
receiver knows *which* symbols were lost but not their values; in the binary
symmetric channel it does not know which are wrong. The two failure modes are
different objects and coding theory treats them differently — an erasure is
cheaper to correct precisely because its position is known.

`kv_populate_failed` was an **erasure** — the instrument knew exactly which
papers it had failed to load — filed in the **error** bucket, where it read as a
statement about those papers. Twenty-one erasures and four errors were one
block, so the block read as plumbing, and three live KaTeX defects sat behind it
for three sessions.

The rule that follows: **a failure reason naming the instrument's own state
("could not load", "timed out", "no data") must never share a bucket with a
reason naming the subject's.** Logged as `pexp-894-02` with its falsifier. The
harness now carries `harness_fault` and reports `render_fail` and
`harness_faults` separately.

**A COUPLING GUARD ANCHORS ON THE CODE CONSTRUCT, NOT THE NAME.** Two scripts
joined only by a sentinel's filename need a guard that the other still names it
— and that guard must match the *assignment*, because the bare string also
appears in the comment explaining why the guard exists. `pexp-894-01`.

**A SCAN MUST ASSERT IT FOUND SOMETHING.** The new glossary-completeness check
enumerates every skip code the source emits and requires each to have a gloss.
If the scanning regex drifts it finds zero codes and passes vacuously, so it
ships with a second assertion that the scan found at least ten. Guarded up front
this time instead of discovered later — the first application of the session's
own lesson.

**MEASURE THE WIDENING IN BOTH DIRECTIONS.** Letting a colon count as a sentence
terminator cleared 15 rows and **nine were true positives**. Restricted to real
terminators it clears 8, all genuine. A rule change that only removes findings
still needs the removed set read.

The five carried forward as rules, each earned by a defect this session found:

- An erasure filed as an error hides whatever is behind it — a failure reason naming the instrument's own state must never share a bucket with one naming the subject's, because the mixed bucket gets triaged as infrastructure and left unopened.
- A cross-file coupling guard must match the code construct, never the bare shared name, because the bare name also appears in the comment written beside the guard to explain why it exists.
- A scan-based check must additionally assert that its scan found something, or a drifted regex makes it pass vacuously while reporting full compliance over an empty population.
- A mutant must be checked for what it actually evaluates to before its result is believed — `EXPANSIONS = {} or {...}` returns the original dict, and a mutation that does not mutate makes a sound control look decorative.
- A fixture must reproduce the real geometry of the defect, not merely its vocabulary: the `i.e.` control put the session id before the abbreviation, where the row fires either way, and the live finding has it after.

## Difficulty calibration

- `lean_prose_regions`: rated multi-session judgement call, actually ~15 minutes — the open axis was measurable in one script and the two-session hesitation was the whole cost
- `papers-render-audit`: rated "starts from zero, scout failed", actually four probes and a 125-second re-audit — the framing ("25 broken papers") was the obstacle, not the work
- `template_literal_ok`: rated mechanical fixture-writing, actually mechanical — but `untitled-header` needed a second draft because a single `##` sends `first_heading` down the `section` arm and the fixture would have certified the wrong branch
- `atlas-tour-narration`: rated six entries, actually ten stops — four ids are shared with the `it-from-bit` pathway, so the coverage gain was 67% larger than the work
- `f_closer_inline`: rated a one-line fixture edit, actually a fixture edit plus a new line-level assertion — a reason-code assertion cannot see a fixture passing for the wrong reason, so the repair needed a different kind of check than the defect suggested

## Literature

- **Elias, P. (1955).** "Coding for two noisy channels" — the binary erasure
  channel. The receiver knows *which* symbols were erased but not their values,
  which is the exact distinction between this session's harness faults and its
  render failures. Background:
  [Peter Elias](https://en.wikipedia.org/wiki/Peter_Elias);
  a modern treatment of the erasure-vs-error decoding distinction in
  [Designs, Codes and Cryptography (2024)](https://link.springer.com/article/10.1007/s10623-024-01516-5)
  and [arXiv:2108.09989](https://arxiv.org/pdf/2108.09989).
- **KaTeX supported functions** —
  [katex.org/docs/supported.html](https://katex.org/docs/supported.html). KaTeX
  documents no `mathtools` support, and `psmallmatrix` is a `mathtools`
  environment. **MathJax does implement it**, non-autoloaded
  ([MathJax mathtools extension](https://docs.mathjax.org/en/latest/input/tex/extensions/mathtools.html)),
  and this repository's bespoke pillar papers render with MathJax while the
  per-module papers render with KaTeX — verified in source (6 `katex`
  occurrences in a module page, 3 `MathJax` in `Papers/awareness/index.html`).
  So the generator reached for an environment that is valid LaTeX and valid in
  the *other* renderer this project uses. That is the mechanism, not
  carelessness.
- **Steine-Hanson, Z., Koh, N. & Stocco, A. (2018)** — the Common Model of
  Cognition's assumption labels `D1a`, `D2a`, quoted in
  `Foundations/Cognition/CommonModel.lean:200` and misread as project jargon.
- **mathtools / `psmallmatrix` as the parenthesised small matrix** — the
  rewrite shipped, `\left(\begin{smallmatrix}…\end{smallmatrix}\right)`, is the
  package's own definition
  ([Overleaf, Matrices](https://www.overleaf.com/learn/latex/Matrices)).

## Formalization insights

What Lean forced precision on today was not a proof but a **grammar**: a `/-!`
is a Lean *command*, so the language forbids it above an `import`. That single
grammatical fact is why the A5 template is unsatisfiable in 405 of 405 files,
why `template_literal_ok` is 0, and why the whole lift is blocked. A style rule
was written as though `/-!` were a comment, and it is not.

The surprising part is where the check for that fact lived: in a rule that no
fixture reached, producing a number three sessions quoted as settled. A
grammatical impossibility, correctly detected, by an undetected detector.

Second insight, from the other end of the pipeline: `.papers-db` has drifted
*behind* the HTML generated from it, so the generator is no longer idempotent
against the tree. A corrected identifier and a corrected numeric band both live
only in the output. Any regeneration silently reverts them. That is the same
shape as a stale `.sorry-db` record — a derived artifact that has been hand-
corrected downstream and whose source no longer agrees.

## In plain language

Imagine a quality inspector walking a factory floor with a clipboard. Twenty-one
times she writes "could not open the crate" and four times she writes "the
contents are damaged" — and both go in the same column, headed *failures*. Read
back a week later, the column says twenty-five damaged crates, so the whole
batch gets filed as a warehouse problem: the crates were hard to open, someone
should fix the crowbar. Nobody goes back.

Except "could not open" and "damaged" are not the same kind of sentence. The
first is about the inspector; the second is about the crate. And behind three of
the crates she never opened, something really was broken.

That is this session in one picture. An audit had recorded twenty-five papers as
failing to display their mathematics. Twenty of those were the audit's own
loading step failing during startup — it never saw the papers at all — and the
report had no way to say so, because a single line of code threw the real error
message away and wrote one uninterpretable word instead. Re-running it found
that twenty-two of twenty-five are fine. But three genuinely are broken, in a
way that has been visible on published pages for months, and the reason nobody
looked is that their failure wore the same label as the crowbar problem.

Information theory has the exact distinction: a lost symbol whose *position* you
know is an erasure, and a symbol that arrived wrong without announcing itself is
an error. They are different objects and you fix them differently. This audit
was recording erasures in the error column.

Analogy confidence: 88/100

## How this connects to the mass gap

Obliquely and honestly: it does not advance the mathematics. It advances the
*readability of the road*, which is the LEI programme's whole claim, and it
removes a specific obstacle on the Yang-Mills road's paperwork — the A5 lift
that would rewrite 207 module headers, including every file in
`Physics/QFT/Constructive/`, is now blocked for two measured reasons rather than
one argued one.

The nearest genuine contact: three of the papers whose formulas have been
rendering as errors are `Algebra/LieGroup/` — `CompactSimple`, `MatrixLieGroup`,
`SOConnectivity`. That is charter Layer 6, the Killing–Cartan layer that
`docs/AXIOM-LEDGER.md` measures as gating **every** Yang-Mills headline result.
The published exposition of the most load-bearing axiom layer in the repository
has been showing broken matrices, and the reason nobody noticed is the subject
of this session.

## What should happen next

1. **Take a Lean seat.** Seven consecutive sessions with zero statements
   touched. The instrument layer is genuinely productive and it is also the only
   thing being produced. `road-003 U4b` still says "split further when picked
   up" and nobody has picked it up to split it — that remains the cheapest way
   back onto the mathematics.
2. **The `<`-in-math class.** 33 instances across 16 files, at least one
   deliberate. The rule that separates an unescaped comparison operator from
   intentional `\text{<code>…</code>}` markup is a small piece of real work and
   would finish the A9 defect set.
3. **`.papers-db` is behind the tree on at least two files.** Found by
   accident. Nobody has asked how many more — a diff of a full re-export against
   the committed HTML answers it in one run, and it should be run before anyone
   regenerates papers for any reason.
4. **`prop-2026-08-30-001` still needs Mischa's per-item pass**, and A5 now
   needs *three* things said about it, not two: the ungrammatical ordering, the
   `node.body` coupling, and the 93-of-207 smaller-block blind spot.
5. **A12: one more pathway.** `gut-ladder` (8 stops) or `empirical-anchor` (11)
   are the fully-unauthored ones left.

## Open questions

**Is "seven sessions without a Lean statement" a phase or a shape?** s893's
narrative called six a shape. I have now made it seven, and I did so with a
queue that was genuinely worth finishing — the verification list is
code-complete and it was not before. But the queue is finished. There is no
longer a durable instrument backlog to point at, which removes the honest excuse
and leaves the question bare.

**What is the general form of today's recurring failure?** Five instances at
five scales: an audit scoring papers it never loaded, a guard reading its own
comment, a fixture firing regardless of its rule, a mutant that did not mutate,
a probe whose root swallowed its subject. Each is "a verdict about a subject
never reached". The erasure/error distinction names the *reporting* half. I do
not have a name for the *checking* half, and I suspect it is the same object
seen from the other side: a control is an erasure channel too, and a control
that cannot fail is one whose position is unknown.

## Sorry status changes

- Open: 8 → 8 (7 open + 1 orphaned DB record)
- Done: 657 → 657
- Stuck: 0 → 0
- No Lean file was touched this session.

## Session audit

- Insider-density violations: 1156 → **1125** (−31; −3 s893, −1 −19 −8 s894)
- `check-insider-density` self-test: 61 → **78** checks
- `lift-module-header` self-test: 97 → **101** checks
- `check-module-header`: 10 → **12** fixtures, PASS
- `driverless-watchdog`: **0 → 8** checks (its first self-test ever)
- Mutants run: **22**, all naming their own control; 3 controls found decorative
  and repaired, 1 mutant found defective and repaired
- Atlas tour narration: 26/75 → **36/75** stops
- Papers render audit: full cold re-run with the fixed harness — **21 harness
  faults → 0**, 236/240 distinct subjects pass, 4 render failures of which 2 are
  fixed and verified by a targeted re-audit; live set is 2

## Files modified

```
 scripts/check-insider-density.py                   |  278 +-
 scripts/check-module-header.py                     |  109 +-
 scripts/lift-module-header.py                      |   80 +-
 scripts/lei_lib.py                                 |   26 +
 scripts/export-papers-html.py                      |   39 +-
 scripts/atlas-tour-narration.json                  |   14 +-
 scripts/driverless-watchdog.sh                     |  (self-test + wording)
 scripts/mark-briefing-ingested.sh                  |  (retraction)
 tests/papers-render-audit.js                       |   94 +-
 tests/fixtures/module-header/{template-literal,untitled-header,no-imports}.lean
 Papers/modules/PhysProof_Algebra_LieGroup_{CompactSimple,SOConnectivity}.html
 META/{driverless-audit,papers-render-audit}-2026-08-30.md   (new)
 META/lei-b-verification-2026-08-30.md              |   77 +-
```

## Activity log highlights

- `discovery check-insider-density` — a shape pattern in a file whose own
  philosophy is curation
- `calibration check-module-header` — the probe whose ROOT swallowed its subject
- `discovery driverless_session` — 22 of 23 flagged sessions authored commits
- `pattern coupling_guard_anchors_on_the_assignment` — the guard that passed on
  my own comment
- `proved lei_lib.lean_prose_regions` — 19 rows, predicted and observed exactly
- `discovery papers-render-audit` — 20 harness faults hiding 3 real errors
- `counterexample export-papers-html` — the re-export that reverts corrections
- `milestone lei-b-verification` — code-complete; what remains is a decision
