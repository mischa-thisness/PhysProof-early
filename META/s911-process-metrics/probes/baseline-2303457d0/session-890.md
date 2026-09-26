# Session 890 — 2026-08-30 — LEI-B: five instruments, and what they said about themselves

## Goal

Execute the LEI-B tooling batch (`prop-2026-08-30-002`, pre-authorized under the
s837 blanket) in the package order the s889 journal set: **A1, A16, A15, A13,
A12**. Explicitly *not* swing at `horizontalLift_unique`, which the ranked
objective offered for the third consecutive session — s887 measured
`target_hit_rate = 0.0` across 100 tracked sessions with both extractors
verified working, and the briefing's own narrative says the ranking is wrong
about attackability, not about existence.

**Outcome:** all five landed and pushed. Every one of them turned out to be
partly misdiagnosed by the package, and in four cases the correction was more
interesting than the fix. Zero Lean edits by design — this is the report-only
tooling half; the honest-count ledger is untouched at 7 open / 26 permanent.

Before any of it: the mandatory-docs contract, **40/40 read, 0 partial, 0
unread**, verified by `verify-docs-read.py`. That is the first datapoint for
A14 from a session that actually paid the ~203 k-token cost rather than
estimating it. See *Open questions*.

## What we proved

Nothing in Lean, and that is the correct shape for this session. What landed is
five instrument repairs, each verified by planting the defect it exists to catch:

- **A1 — the counts that rot.** Six AUTO-STATE renderers (25 → 31 keys):
  `journals`, `papers`, `docs-mandated`, `docs-files`, `glossary-entries`,
  `proof-kinds`. QUICKSTART's door said *176 benchmark theorems / 20 focused
  reference docs / 306 session journals / Two paper sources* against a live
  282 / 36 / 816 / 12. Self-healing proved by planting those exact literals.
- **A16 — the PLG confidence number.** `.plg-confidence.json` fixed by deleting
  one flag. See *What worked / what didn't*.
- **A15 — explain depth.** `explain` events now default to depth 1, the rung
  the docs already specified for them and the code never delivered.
- **A13 — the journal scorer.** Persistence, a demoted metric, and a measured
  finding that the score has stopped working.
- **A12 (mechanism) — tour narration.** Authored prose can now reach a guided
  tour, with a guard against the exact mistake I made writing it.

## What we advanced but didn't complete

- **`prop-2026-08-30-002` is partly executed.** Landed: A1, A16, A15, A13, A12
  (mechanism). Remaining: the three report-only linters, `lift-module-header.py`
  (written-and-self-tested but deliberately not applied), the papers
  render-audit plumbing. The proposal stays open.
- **A12's content half.** 26 of 75 tour stops are authored (`constructive-qft`
  complete at 9/9). The other 49 fall back to the node `desc`, which is what
  they had before. Filler would have scored as coverage and read as padding;
  the unauthored pathways are named in the file so the gap is visible.
- **A13 did not fix saturation, and says so.** Measured 14 of 18 journals at
  the 100/100 ceiling both before and after demoting `specificity`.

## What worked / what didn't

**The package's diagnosis was wrong in four of five items, and checking each at
source was the whole value of the session.**

- **A16 was called a "parse default" bug.** There is no parse bug.
  `plg-confidence-metric.py` has been correct since it shipped; its only caller
  (`Makefile` `plg-coverage`) passed `--summary`, which computes and prints but
  does **not** write. The file was last written 2026-06-23 — the day it was
  created — and it rides the dashboard sync, so the public stat showed mean
  45.2 with 619 of 623 analogies "lossy" against a live 78.9 with 21. One word
  fixed it. Proved by reverting the file to its stale content and watching the
  lifecycle heal it. This is s889's `hydrogenTransition` lesson with the sign
  flipped: a number nobody *consumes* can be wrong for years; so can a number
  nobody **writes**.
- **A15 asked for the global depth default to flip 2 → 1.** That is broader
  than its own evidence: it would re-rung every `strategy`/`discovery`/`proved`
  event and contradict the same file's documented "2 = math-literate
  (default)". The narrow fix is per-type. Then the second-order trap that would
  have made it cosmetic: the PLG flag-scan branch hardcoded `DEPTH=2` whenever
  `$4` is a flag — i.e. exactly how a cognitive event with a gloss is
  authored — so the bare form would land at 1 and the protocol-compliant form
  at 2. Both derive from the event type now.
- **A13's premise was half right.** `specificity` (backtick density) genuinely
  rewards jargon and penalises prose — before the change the four journals with
  the *lowest* specificity were the four longest and most substantive, with
  s888's ten-road-unit journal at 87 and a 9 KB session at 100. Removing it
  from the total is right on its own merits. It is **not** the cause of
  saturation, and I measured that rather than assuming it.
- **A1's renderers alone would have been half a fix.** `check-doc-staleness`
  compares with `diff > 5 AND rel > 5%`; at `papers` = 12 that let a doc claim
  7 — a 42 % error — because `5 > 5` is false. Every new small count would have
  self-healed *inside* a marker and stayed undetectable *outside* one. The
  absolute floor now scales as `min(5, ¼·live)`; every pre-existing kind sits
  above 20 where it is unchanged, verified by the corpus staying clean.

**What didn't work — my own first drafts, three times:**

1. The `papers` staleness pattern's first run returned six findings and **all
   six were false positives** from one loose alternative: bare `(\d+) papers?`
   matched "3 paper-§8 admissions" (a sorry class), the year "2022 papers", and
   Eriksson's "68 papers" (someone else's corpus).
2. The calibration-regex fix used a plain 200-character window and its own
   negative control caught it pairing *"We predicted rain"* with *"the actual
   build was clean"* three lines later.
3. The tour-narration file's first draft invented plausible step ids and **9 of
   10 matched nothing**. That failure is invisible — an unmatched key falls
   back to the desc, so a completely inert narration file reads exactly like a
   working one.

## Proof patterns discovered

- **Plant the pre-fix literal.** For any self-healing marker, the test is not
  "does the renderer return the right number" but "does the exact stale value
  that motivated the work heal". Used on all six A1 keys.
- **A taxonomy mirror should verify, not assert.** `render_proof_kinds` carries
  the six-kind list and checks it against the live summary, returning
  `(proof-kind taxonomy drift: …)` when a kind is absent. Mutation-tested by
  removing `inhabitation_only`. A literal `6` would have been silently wrong
  the next time the taxonomy moved — which it did at s888, 4 → 6.
- **An invisible failure earns an error, not a warning.** The tour-narration
  guard is `error` severity precisely because the fallback makes a broken
  narration file indistinguishable from a working one on the drawing.
- **Read the JSON keys before querying them.** Cost me a crash on
  `.lei-audit.json` (`items` is a dict keyed by path, and the axes are
  `educational`/`interestingness`, not `education`/`interest`) and, earlier,
  a near-false alarm on `/api/heartbeats` where I guessed `heartbeats` instead
  of `entries`, got `count: 0`, and almost reported a sync outage.

## Difficulty calibration

- Predicted easy, actually easy: A1 and A15 were both mechanical once the data
  source was pinned. The cost was not the edit but *deciding what the number
  means* — `papers` alone had five defensible values in the tree (7/11/12/13/17).
- Predicted medium, actually trivial: A16. Estimated an afternoon of parser
  archaeology; it was one flag, and finding that out took longer than fixing it.
- Predicted medium, actually medium-hard: A13. The scoring change was small;
  the honest part — backfilling 790 journals and reporting that saturation did
  **not** improve — was the work.
- Under-predicted: how often the package's stated cause would be wrong. I
  expected one misdiagnosis and hit four.

## Literature

- Kotecký, R. & Preiss, D., *Cluster expansion for abstract polymer models*,
  Comm. Math. Phys. 103 (1986) 491–498 — the convergence criterion narrated at
  the `cluster_expansion` tour stop.
- Osterwalder, K. & Schrader, R., *Axioms for Euclidean Green's functions*,
  Comm. Math. Phys. 31 (1973) 83–112 — the `wick_rotation` stop's return trip.
- Landauer, R., *Irreversibility and heat generation in the computing process*,
  IBM J. Res. Dev. 5 (1961) 183–191 — the `kT ln 2` floor the PLG confidence
  work sits beside conceptually (A16 measures analogy fidelity, not physics).
- Goodhart's law as formalized in `Foundations/ProofEconomy/Goodhart.lean`
  (proxy/goal decoupling) is the in-tree statement of what A13 measured
  empirically: a proxy optimised against stops tracking its goal.

## Formalization insights

The session's recurring shape is that **an instrument's failure mode is usually
invisible in the direction it was built to look.** Four of the five items were
not broken in the way they appeared:

- a metric that was correct but never written down (A16),
- a default that was documented but never delivered (A15),
- a score that was computed but never remembered, so its decay could not be
  seen (A13),
- an authored layer that would have applied cleanly to keys that did not exist
  (A12).

In each case the artifact *looked* healthy from its own surface. What exposed
them was comparing two surfaces that should agree: the live computation against
the stored file; the docs' event table against the code's default; the quality
score against the LEI legibility of the same journals; the narration keys
against the pathway extractor's own output.

## In plain language

Imagine a workshop full of gauges. One reads the pressure correctly but its
needle was never connected to the dial on the wall, so the wall has shown the
same number since June. Another is calibrated for a boiler and has been moved
to a teacup, where it reports "normal" for anything between empty and
overflowing. A third has been quietly drifting toward "perfect" for two years
and nobody kept a chart, so nobody noticed. A fourth is wired to sensors whose
labels were made up, so it reports the room is fine no matter what happens in it.

None of these gauges is *broken* in the way you would notice by looking at it.
Each looks plausible on its own face. You only catch them by holding two gauges
next to each other and asking why they disagree — which is what this session
did five times, and why the interesting output is not the repairs but the
disagreements they exposed.

Analogy confidence: 88/100
Breaks down where: gauges measure one physical quantity each, so "hold two next
to each other" is unambiguous. Here the two surfaces often measure genuinely
*different* things — the journal-quality score and LEI legibility are not two
readings of one property — so a disagreement is sometimes information rather
than a fault, and telling those two cases apart is the actual judgement the
analogy hides.

## How this connects to the mass gap

Indirectly and honestly: not at all in the kernel, and materially in whether the
Yang-Mills road stays legible enough to walk. The concrete link this session is
`constructive-qft` — the nine-stop tour from the lattice through the Wilson
action, transfer matrix, cluster expansion, Wick rotation, RG and the continuum
limit — now narrated for a reader rather than labelled for a graph. Two of those
nine narrations say plainly that the step they describe is an open hole
(`continuum`, `lattice_limit` — the latter's unconditional form carries a sorry
and a kernel-registered statement bug). A road whose signposts admit where the
bridge is out is more useful to the next session than one that reads as finished.

The charter's honest position stands unchanged: the summit is `sorry`, the
conditional form rests on a named axiom, and nothing here moved either.

## What should happen next

1. **`prop-2026-08-30-001` still needs Mischa's per-item pass.** A14 (the
   always-load contract) is the load-bearing item and this session produced its
   first real measurement — see *Open questions*.
2. **Finish LEI-B**: the three report-only linters, `lift-module-header.py`
   (write and self-test; do **not** apply), the papers render-audit plumbing.
   `prop-2026-08-30-002` stays open until then.
3. **A12's content half** — 49 unauthored tour stops. One pathway per session,
   written properly, beats all of them written thinly.
4. **`prop-2026-08-30-003`** (published pass/fail conflates negative controls
   with honest misses) and **`prop-2026-08-30-004`** (`make end` rewrites
   `glossary.js` but never deploys it) are both filed and unexecuted.
5. **The journal scorer needs a harder rubric**, which A13 did not authorize.
   The saturation is in the remaining six dimensions, not in the one removed.
6. **Do not swing at `horizontalLift_unique`.** Fourth session running that the
   ranked objective has offered it; s887's measurement stands.

## Open questions

- **A14, with a number attached at last.** This session honored the contract in
  full — 40/40 docs, verified — and the cost was roughly a fifth of the context
  window before any work began. Two things I could not have said without paying
  it: three mandated docs openly declare themselves stale in their own first
  lines (`ARC-289-299-RETROSPECTIVE` "historical record, not maintained";
  `MATHLIB-BLOCKERS-REPORT` a session-234 snapshot; `DASHBOARD-GLOSSARY` "the
  live glossary wins"), and the corpus is genuinely load-bearing elsewhere —
  `GOTCHAS`, `EFFORT-PROTOCOL`, `AUDIT-PROTOCOL` and `PLAIN-LANGUAGE-PROTOCOL`
  each changed a decision I made today. So the honest answer to A14 is not
  "cheaper" or "keep it": it is that the tier is real but carries archived
  material, which is exactly what A14's option (c) proposes retiring.
- **Does a quality score survive being persisted?** A13's series shows the
  ceiling rate going 2 % → 30 % → 60 % → 78 % across eras while LEI legibility
  of the same journals fell 82.6 → 64.7. Is that the scorer decaying, the
  journals genuinely converging on a house style, or the rubric being learned
  and satisfied? The three have different fixes and I cannot separate them from
  one series.
- **What else is written by nobody?** A16's defect was a file whose only caller
  used the read-only flag. That is a mechanically detectable shape — a state
  file whose git history has one commit and whose writer is never invoked by
  the lifecycle. Worth a sweep.

## Sorry status changes

**None, by design.** 7 open, 26 permanent, 657 honest-done — untouched. No
`.lean` file was edited this session; LEI-B is the report-only tooling half of
the package, and `prop-2026-08-30-002`'s own scope note keeps Lean statements,
public counts and the honest-count taxonomy out of the blanket authorization.

## Session audit

Filled at close-out. **`make integrity` green — 47 standalone checks, exit 0**
(the one `make[2]` line is `rigor-gate`, the documented advisory wrapper that
reports red by design and is swallowed by `rigor-gate-advisory`).
`make doc-stale`: clean, and now watching seven count classes it could not see
this morning. `make doc-freshness`: 22 of 22 pass. `make glossary-coverage`:
HARD gate clean, 531 entries. `make graph-audit`: 0 errors, and carries the new
line *"tour narration authored for 26 of 75 stops"*.
`smoke-session-svg.py --strict --require-twin --require-sketch`: **1 SVG clean**
— no overlap, band straddle, font violation, contrast or duplication finding,
and the LAYOUT sketch matched every rendered text run.
Journal `--plg-gate`: pass; journal quality **99/100** (and `cal=9/10`, which
is this session's own calibration-regex fix scoring this session's own journal
— it would have read lower this morning).

Emission: 11 activity + 6 thinking + 1 SVG, cognitive ratio 100%. Below the
15-activity target and deliberately not padded: every event this session names
a specific finding, and the protocol's own rule is quality over quota.

Proposals: `prop-2026-08-30-001` (L3, awaiting Mischa — A14 now has a
measurement, see *Open questions*), `-002` (L2, **partly executed** — five of
its items landed, four remain, stays open), `-003` and `-004` (L2, filed
during the s889 close-out, unexecuted).

Process experiments: `pexp-890-01` (`guard_mutation_tests_that_found_a_bug`,
baseline 3, higher-is-better, recheck s900). Heartbeat 628 published.

## Files modified

New: `scripts/atlas-tour-narration.json`, `.journal-quality.json` (790-entry
backfill). Modified: `scripts/update-doc-state.py` (+6 renderers),
`scripts/check-doc-staleness.py` (7 patterns + scale-aware tolerance +
renderer reuse), `scripts/journal-quality.py` (persistence, specificity
demotion, calibration regex), `scripts/emit.sh` (per-type depth, both
authoring forms), `scripts/emit-heartbeat.sh` (PLG-missing warning),
`scripts/end-session.sh` (PLG verdict at close-out),
`scripts/build-proof-atlas.py` (narration preference),
`scripts/graph-audit.py` (orphan-key guard), `Makefile` (`plg-coverage`
writes), `docs/QUICKSTART.md`, `docs/DASHBOARD-GUIDE.md`,
`docs/DASHBOARD-GLOSSARY.md`. **Zero** `.lean`, `Papers/` or `dashboard/src/`
changes.

## Activity log highlights

- `strategy s890-lei-b` — the session's shape, with the docs contract paid first.
- `calibration lei-b-a16-misdiagnosis` — "there is no parse bug".
- `discovery lei-b-a1-tolerance-blindness` — the renderers were half a fix.
- `calibration lei-b-a1-first-run` — six findings, six false positives.
- `discovery journal-scorer-diverges-from-legibility` — 2 % → 78 % at ceiling
  while legibility fell 82.6 → 64.7.
