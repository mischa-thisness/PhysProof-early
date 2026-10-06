# Merge record — the two-seat merge of 2026-10-05

Author: Claude Fable (Linux seat), for Mischa. This file is the evidence
anchor cited by the continuity records of this merge. It states what was
merged, the three owner decisions it follows, how each collision was resolved,
what was measured, and what was not done. The merge work ran from
2026-10-04 into 2026-10-05 (local MDT); the merge commit is dated 2026-10-05.

## What was merged

| Line | Ref at merge | What it carried since the fork |
|---|---|---|
| Linux seat (`main`) | `fa82c1040` | 17 commits, 2026-09-25 .. 09-29, working label `s913`: the Borel-grade unbounded calculus, `supp E ⊆ σ(T)` (support axiom retired), Stone's theorem pure kernel (bijection axiom retired). Session never closed out. |
| Mac seat (`sourcehut/main`, Codex) | `39e63df19` | 19 commits, 2026-09-27 .. 10-04 — its 2026-09-27 continuation of session 912 (7 commits) and its sessions 913–916 (12 commits): the same three results proved separately from the shared s912 plan, a spectral-gap explainer, the `/progress` view, release-gate repairs, and the connected session records system (`docs/SESSION-CONTINUITY.md`). Deployed live. |
| Codex branch (`sourcehut/codex/session-replay-strong-convergence`) | `d9a7e1e9b` | 6 commits, 2026-09-28, never merged into the Mac's main: `BorelPVM.offDiagOpB_tendsto_strong`, a macOS `envcheck` launch fix, a continuation journal, four heartbeats. |

Fork point: `93871365e` (local session 912's last commit, 2026-09-25). Neither
seat had the other's commits while it worked: the Mac seat pushes only to
`sourcehut`, the Linux seat pushed nothing there after the fork point, and its
first fetch of the Mac line (`sourcehut/main` reflog of the main checkout,
2026-09-29 11:34:20 −06:00) came 16 seconds after its last commit. Both lines
worked from `META/s912-unbounded-scope/PLAN.md`, committed at the fork point,
which names all three targets; "independent" in this record and in the merged
docstrings means that and no more.

## Owner decisions (Mischa, 2026-10-04, asked and answered in the merge session)

1. **Numbering — "Mac numbers stand."** The Mac line's sessions 913–916, its
   heartbeats 672–679, its continuity records, event archive and journals stay
   exactly as published. This reverses, for this merge, the direction of the
   session-905 rule (which suffixed the Mac line's numbers with `m`); the
   reason is that the Mac line's new records are create-only and keyed by
   those numbers, and its tests and live site depend on them.
2. **The Codex branch is brought in**, with history.
3. **After verification: land on local `main` and push to `origin` and
   `sourcehut`; no dashboard deploy.**

## Numbering map

| Was | Is | Note |
|---|---|---|
| Linux seat working label `s913` (`93871365e..fa82c1040`: 17 commits, `000be0c94` through `fa82c1040`; `META/s913-*` directories; `pexp-913-01`, `pexp-913-02`) | **session 917** | Recorded as 917 at its close-out. Commit subjects, META directory names, experiment ids and existing `s913` mentions in Lean comments, docs and paper sources are **not** rewritten; where they say `s913` they mean this work, not the Mac seat's session 913. |
| Linux seat heartbeats 672, 673 (2026-09-29) | **680, 681** | Bodies unchanged; provenance line on each. |
| Codex branch heartbeats 674–677 (2026-09-28, session label 912) | **682–685** | The Mac main line later reused 674–677 for different entries. |
| Mac seat sessions 913–916, heartbeats 672–679 | unchanged | |

`.session-number` is 916 in the merge commit (the last closed session of the
merged history) and becomes 917 in the Linux seat's working tree when the merge
lands there (`resolve/LAND.sh`).

## Lean

Both seats built the same three bricks from the same plan
(`META/s912-unbounded-scope/PLAN.md`). Resolution: `main`'s declarations are
canonical; every declaration of the Mac line and of the Codex branch that
`main` lacked is kept under its own name; where both lines proved one
statement under one name, `main`'s proof is the declaration and the Mac
line's proof is kept beside it as a kernel-checked `example`.

- `BorelGradeUnbounded.lean`: `main`'s file (the 54 declarations both lines
  share have identical statements; 52 identical proofs) plus the Mac line's
  proper-domain control example and the alias `diag_representsBW` (the Mac
  line's name for `diagOpMax_representsBW`, same statement and proof term).
- `DiagonalRepresents.lean`: `main`'s file. The Mac version imported
  `BorelGradeUnbounded`, which imports it here: an import cycle that git
  merged without a conflict marker.
- `BorelGradeCalculus.lean`: `main`'s file plus the Codex branch's
  `offDiagOpB_tendsto_strong` (two docstring sentences reworded: they called
  the Borel-grade Stone group "future").
- `StonesTheorem.lean`: `main`'s file plus section `StoneNativeBorelMac`
  (27 Mac declarations under their names; `expOp_eq_stoneOpB` and
  `unitaryGroup_eq_stoneGroupB`, both `rfl`, identify the Mac line's operator
  and group with `main`'s; the Mac line's proofs of group-from-generator
  uniqueness and of the bijection as `example`s). One call re-ordered to
  `main`'s argument order of `norm_offDiagOpB_sub_unbOpB_sq`. Nine header and
  docstring corrections, including the Mac line's fix of a false physics
  sentence (real-time unitary evolution does not decay like `e^{-Δ|t|}`).
- `BorelSpectralSupport.lean`: the Mac line's module, kept whole as the
  independent second proof of `supp E ⊆ σ(T)`, with a provenance section.
- `ItFromBitBridge.lean`, `MathLibDebt.lean`, `SpectralTheorem.lean`,
  `PhysProof.lean`: `main`'s files plus the Mac line's scope caveat, ledger
  notes, one docstring line, the Mac module's import and its root pins. Not
  carried: the Mac line's `assert_not_axiom … uses …` guard, whose second
  argument is a theorem on both lines, so it could not fail.
- Both retired axioms are theorems of the same name at the base statement on
  both seats; `MathLibDebt` ledger follows `main` (54 entries).

## Fixes carried with the merge (found by verification on Linux)

- `scripts/emit.sh`: a copy of the script inside any worktree resolved the
  canonical checkout as its project root (new in the Mac line's session 916).
  Fenced; `tests/test-emission-identity.py` made hermetic. See "Incident".
- `scripts/emit.sh`: gauge telemetry (`context`, `limits`, `vitals`,
  `sysmetrics`, `inverter`) is no longer written to the tracked event archive
  `JOURNAL/events/`. The Linux seat's daemons emit it about four times a
  minute; archived, that is thousands of tracked files a day.
- `tests/session-continuity-browser.js`, `tests/progress-browser.js`: the
  Linux Chrome launch flags (the first is in `make test` and hangs on this
  machine without them).
- `scripts/envcheck.sh` and its test: the Codex branch's portable launch, with
  the worker default kept per seat (8 on Linux, 1 elsewhere).
- Prose made true of the merged tree: the Stone entries of
  `dashboard/src/html/glossary.js` and `docs/AXIOM-LEDGER.md` (both seats
  credited by date), a Linux-seat note in `docs/DISASTER-RECOVERY.md`.

## Incident — test events leaked to the live feed

On 2026-10-04 at 18:03:50–18:04:03 MDT (2026-10-05T00:03:50Z–00:04:03Z) a
verification agent of this merge re-ran the Mac line's
`tests/test-emission-identity.py` with its temporary directory inside the
merge worktree. Through the `emit.sh` project-root redirect described above,
the test's copy of the script wrote into the main checkout: 8 event files
(moved out again; kept under `understand2/X1a/incident/`), 21 lines in
`JOURNAL/activity.log` (kept: the log records what happened), and 8 queued
payloads, which the next real emit flushed to the live dashboard. Six are
visible at `/api/events`: type `note`, target `observed`, message "This is an
actual test observation", session ids 913, 916 and 917. They are test payloads
and record no observation. A correction followup record is filed with this
merge; nothing was deleted from the live store.

A second side effect, on 2026-10-05 between 09:39 and 09:45 MDT: this
session's Stop hook (`.claude/hooks/ensure-daemons.sh`, which changes to the
top level of whatever checkout the session works in) ran the daemon watchdog
from the merge worktree, which stopped the main checkout's two metrics daemons
and started `emit-sysmetrics.py` from the worktree; the main checkout's own
watchdog timer switched it back within minutes. Only gauge telemetry was
emitted meanwhile. The hook is throttled off in the worktree since. The hook's
`cd` is the defect; it is not changed by this merge.

## Evidence

- `understand/ALL-RESULTS.json`, `understand2/ALL-RESULTS.json`: the structured
  results of the 14 + 6 read-only analysis units; per-unit `REPORT.md` files.
- `resolve/`: the assembly scripts, the declaration ledger, the resolution
  ledger, the record-resolution units with their independent verifiers, the
  orchestrator-seat checks.
- Verification results, open items and what was not done: the sections below.
- Paths under `/tmp/claude-1000/…` in the unit reports are session scratch and
  were not kept; everything cited as evidence is under `META/s913-mac-merge/`.
  The full build logs (`resolve/build-*.log`, about 4.5 MB each) are not
  committed; `resolve/build-final.tail.txt` holds the end of the last one.

## Records, journals, heartbeats and state

- **Heartbeats** (`heartbeats.md`): the Mac line's file byte for byte, plus six
  entries inserted above 679. Introducing commits of the renumbered entries:
  Linux 672 `a0d7bbc2f`, 673 `fa82c1040` (both 2026-09-29); Codex 674 and 675
  `c3890f003`, 676 `c7aa7663b`, 677 `d9a7e1e9b` (all 2026-09-28). Each carries
  one provenance line; 680 and 681 carry the session label 917. Bodies are
  untouched, so the text of 680 still says "session 913" and that of 681 counts
  sessions up to 913: that is the working label. The Linux seat's local sync log
  (`.sync-heartbeats.log`, untracked, last 200 lines only) held at the merge:
  `2026-09-29T16:52:11Z OK http=200 bytes=2666657`, `2026-09-29T16:52:22Z OK
  http=200 bytes=2666657`, `2026-09-29T17:33:57Z OK http=200 bytes=2670398`,
  `2026-09-29T17:34:07Z OK http=200 bytes=2670398`. Each of
  those is a POST of the heartbeats payload to `/api/heartbeats` that the
  dashboard accepted, within a minute of the Linux seat's 672 and 673, so the
  two were in all likelihood served under those numbers from 2026-09-29 until
  the Mac seat's next heartbeat sync (2026-10-03); no read-back was taken then
  and none is possible now. The Mac seat's published feed at the merge held its
  own 672–679.
  `.heartbeat-signals.json` is regenerated from the merged file. 81 checks pass
  (`resolve/R1/CHECK.final-2026-10-05.out`); an independent verifier found no
  byte-level defect (`resolve/R1-verify/`). The strict heartbeat lint exits 1 on
  the merged file for entry 666, as it does on both parents.
- **Journals**: the Mac line's journals 913–916, their artwork, its twelve
  continuity records, its session-916 event archive and `JOURNAL/TEMPLATE.md`
  are byte-identical to `39e63df19`. `JOURNAL/session-912.md` is the Mac line's
  published file plus the Codex branch's 30 appended lines plus a dated note by
  this seat that quotes the original "What should happen next" list, which two
  Mac commits had rewritten in the closed journal. The Codex continuation
  journal is added with a provenance banner.
- **History stores** (unions, zero record loss, independently re-derived in
  `resolve/R2-verify/`): `JOURNAL/activity.log` 7,937 lines (BASE 3,221; the 64
  lines that finish the Linux seat's session-912 close-out; the Mac block 416,
  byte-identical; the Linux seat's uncommitted block 4,236 with 40 marker lines
  re-keyed 913 → 917), `.proof-kind-history.jsonl` 337 rows,
  `.retrospective.json` 105, `.proof-metrics-db` 107,
  `.process-experiments.jsonl` 97, `.sorry-db` 864 records. No key of the Mac
  line was changed. `.proposals.json` keeps the Mac line's three expirations
  (resolved_at 2026-10-04T00:32:05Z, 2026-10-03 local: prop-2026-08-30-001,
  prop-2026-08-31-001, prop-2026-09-01-001). `.retrospective.json` and
  `.proof-metrics-db` are above their writers' cap of 100 records; the next
  close-out trims the oldest, as after the s905 merge.
- **Regenerated on the merged tree** (21 static report stores plus
  `.honesty-self-test.json`): values in "Verification" below.
- **Still the Mac line's last committed value** until the Linux seat's
  session-917 close-out regenerates them (they describe the Mac tree, not the
  merged tree): `.axiom-closure-census.json`, `.blocker-reverify-report.json`, `.briefing-section-manifest.json`, `.calibration-delta.json`, `.contagion-db`, `.contagion-heatmap.json`, `.directive-audit.json`, `.emission-analytics.json`, `.genuine-closure-report.json`, `.governance-state.json`, `.kernel-sorry-db`, `.kernel-trust-report.json`, `.modesty-audit-report.json`, `.name-claim-report.json`, `.name-existence-report.json`, `.plg-confidence.json`, `.priority-ranking.json`, `.progress-observatory.json`, `.proof-kind-summary.json`, `.proof-kind-summary.prev.json`, `.rigor-suite.json`, `.session-continuity.json`, `.signature-drift.json`, `.signature-registry`, `.sorry-db.prev-briefing`, `.strategy-index.json`, `.temporal-state.json`, `.trust-factors.json`, `.trust-factors.prev.json`, `.trust-weighted.json`, `.warrant-empty-report.json`, `.witness-depth-report.json`. Also at the Mac line's value, as one-sided histories: `.emission-compliance.json`, `.journal-quality.json`, `.mathlib-contributions.json`.
- **Continuity records by this seat** (author "Claude Fable · merge of
  2026-10-05", session 917; inputs in `continuity-inputs/`): the two-seat merge
  investigation and its numbering-map followup; a followup to the
  `stone-correspondence` investigation and one to heartbeat 678 placing both
  seats' Stone proofs by date; six corrections, one per leaked test event, by
  event id; and an open decision, `session-917-allocation`.

## Verification (measured on the merged tree in the worktree; final values of 2026-10-05)

- **Build** (the fourth and last full build, after the final review's
  comment fixes; `resolve/build-final.tail.txt`): `scripts/lake-build.sh`,
  "Build completed successfully (8760 jobs)", 0 errors; root lint "Found 0 errors in 13168 declarations … with 6
  linters"; every root pin passes inside that build.
- **Declarations**: in the 14 Lean files changed on any side, 842 names on
  `main`, 704 on the Mac line, 675 on the Codex branch, 880 in the merged tree;
  0 names of any side missing, 0 declared in two merged files; the two names new
  at the merge are the `rfl` identifications (`resolve/decl-ledger.json`).
- **Axioms**: 147 by the stratification on the merged tree (L2 55 · L3 22 ·
  L4 69 · L5 1). No axiom was added: comment-stripped `axiom` declarations are
  the same set as on `main`; the two retired since the fork are
  `stones_theorem_bijection_nontrivial_axiom` and
  `mathlib_debt_spectralMeasure_vanishes_off_spectrum`.
- **Axiom closures** (`resolve/orchestrator-checks/headline_axioms.lean` and
  `.out`, compiled against the merged root module of the last build): 18 headline declarations of both
  seats and of the Codex branch depend only on `propext`, `Classical.choice`,
  `Quot.sound`.
- **Controls of the other seat, re-run here on the last build** (outputs in
  `resolve/orchestrator-checks/codex-strong-convergence-controls.out` and
  `mac-spectral-support-controls.out`): the Codex strong-convergence runner
  (positive and concrete controls pass, sign-flipped limit rejected at the
  final step) and the Mac spectral-support runner (positive passes,
  half-radius mutant rejected) both report `passed: true`. Unit H re-ran the
  Mac line's eight landing controls before the merge, against `main`'s build
  (4 positives pass, 4 mutants fail at the claimed step), and found nothing
  vacuous, conditional-form or weakened in the Mac line's Lean.
- **Detectors regenerated on the merged tree**, beside the report files each
  parent has committed (the Mac line's regenerate identically on its own tree,
  `resolve/R2-verify/regen_control_diff.out`; `main`'s are the fork point's,
  generated before its 17 commits, and no detector was run on `main`'s tree):
  conditional-form 24 (24 / 24), undisclosed 0; axiom-discharge findings 65
  (65 / 65); exfalso 1 (1 / 1), high severity 0; conclusion-defeq high 9
  (9 / 9); unused-hypothesis 202 (200 / 200); degenerate-witness mode A 5,
  mode B 25, critical 0 (same); audit findings 36 (same); import graph 449
  modules, 1,078 internal edges.
- **Tests** (on the complete staged tree, the eleven new records included;
  outputs in `resolve/orchestrator-checks/`): `make test` ends "Test umbrella
  green"; `tests/emit-flush-selftest.sh` and `tests/sourcehut-sync-selftest.sh`
  pass; `tests/envcheck-wrapper-regression.sh` 37 checks;
  `tests/test-emission-identity.py` with its temporary directory inside the
  worktree (the condition of the incident) passes 6 tests and writes nothing
  into the main checkout.
- **Dashboard**: bundle builds (esbuild exit 0) and
  `scripts/validate-dashboard-js.js` passes.
- **Docs**: 17 AUTO-STATE markers refilled; `scripts/check-doc-freshness.py`
  passes.
- **Resolution ledger** (`resolve/RESOLUTION-LEDGER.tsv`): 889 paths differ
  between the fork point and one of the three lines; 617 changed only by `main`
  and 190 only by the Mac line are taken as they are; every other path (58
  hand-resolved, 12 from the Codex branch, 6 kept as `main`'s, 6 Codex values
  superseded) has a stated reason. The ledger file has 1,682
  rows: these 889 and the 793 files the merge itself adds (782 evidence files,
  11 continuity records), which it also classes `hand`.
- **The Mac seat's deployment** (unit V, read-only GETs on 2026-10-04): every
  live surface that could be compared matched what the Mac seat pushed; no
  false publication claim was found. The live Lean file set equals the merged
  tree's (450 files).

**Not run for this merge:** the kernel replay (`envcheck`), `make integrity`,
the browser smoke tests that need the live site (`tests/dashboard-smoke.js`,
`tests/progress-browser.js`), a deploy or any data sync, and a `make end`.

## Open at the merge (for the owner)

1. **Session 917 is open and nothing mechanical reserves it.** The allocator
   (`scripts/start-session.sh`) takes the highest `JOURNAL/session-N.md` plus
   one, which is 917 on either seat until `JOURNAL/session-917.md` exists. No
   `make session` on the Mac seat until the Linux seat's session-917 close-out
   (journal and capsule) has been pushed and pulled there, or it takes 918 by
   hand. The open decision record `session-917-allocation` says the same.
2. **Off-site backup stops on the Linux seat** once the merged tree is its
   checkout: the rewritten `scripts/backup-offsite.sh` exits 1 without
   `~/.claude/projects/-home-mischa-projects-PhysProof/backup-plans.list`
   (one file name per line from `~/.claude/plans`). Which plans to list is the
   owner's choice; the nightly `physproof-backup.timer` and the close-out's
   `--light` call back up nothing until it exists.
3. **The six test events in the public feed**: corrected by record, not
   deleted. The ten `note` lines of the leak in `JOURNAL/activity.log` (merged
   lines 7547–7566; the leak's 21 lines, 7547–7566 and 7568, are kept verbatim) fall inside session
   917's window and will be counted as manual activity by the close-out's
   emission compliance.
4. **`s913` in living text** (everything except `META/`, `JOURNAL/` and
   `heartbeats.md`) means the Linux seat's work that is session 917, except in
   the Mac line's record ids. `git grep -o s913` counts 140 in the merged tree:
   116 from `main` (Lean 92, of which 5 in the root module; scripts 12; docs 8;
   others 4), 6 in the Mac
   line's own files (ids such as `s913-outcome-retrospective-s916`, which mean
   the Mac seat's session 913), and 18 written at this merge, all as the
   working label (Stone header and docstrings 8, debt-ledger notes 2,
   `scripts/emit.sh` 2, re-key provenance in `.process-experiments.jsonl` 3,
   derived `.references-db` 3). Spelled out, "session 913" occurs 39 times in
   `main`'s living files (seven of them in two paper assets) with the Linux
   meaning and 7 times in the Mac line's with its own. None was rewritten; a
   relabel pass is a separate, reviewable change.
5. **Emission targets.** `OPERATIONS.md` and `DIRECTIVES.md` still state "15
   manual activity + 3 thinking + 1 SVG per session" and
   `scripts/emission-compliance.py` still scores against 15, while
   `docs/SESSION-CONTINUITY.md` says "Frequency is not an event quota".
6. **`data/progress-evidence.json`** is the Mac line's hand-reviewed file; its
   label "Session 914 · Stone correspondence" and two unpinned line numbers
   need a reviewed edit before `/progress` is published from the merged tree
   (the generator shows its panels "stale" until then).
7. **Close-out on the Linux seat under the new lifecycle**: the journal gate
   rejects the old template tail "(Auto-generated by stub script …)" and prose
   that quotes its own markers; `push-dashboard.sh` publishes the tracked
   `.session-continuity.json` without rebuilding it (run
   `python3 scripts/build-session-continuity.py --output .session-continuity.json`
   first); five selectors in `end-session.sh` still pick the most recently
   modified journal.
8. **Work that exists only on the MacBook** (not reachable from here): the
   preservation branch `preserve-offdiag-299cd7a2` at `299cd7a2a…`, which the
   Mac line says "retains an unrelated commit"
   (`META/stone-uniqueness-2026-10-03/TODO.md`,
   `META/stone-borel-2026-10-04/VALIDATION.md`), and a dirty, deliberately
   uncommitted `META/s912-unbounded-scope/PLAN.md` it tracks by hash
   (`META/dashboard-progress-2026-10-04/VALIDATION.md`).
9. **Taken as the Mac line left them**: the registration of the upward import
   edge `Foundations.QuantumDarwinism.RegionCapacity → Physics.Quantum.DirichletBox`
   in `.architecture-layers-baseline.json` (registered with a written reason as
   accepted debt; corrected 2026-10-05, an earlier wording here said the file asks
   for a human decision, which it does not), and the three proposal expirations.
10. **The next heartbeat is 686.** The first commit that touches
    `heartbeats.md` in the main checkout publishes the whole merged list.

## After the merge commit (follow-up commit on the same branch, 2026-10-05)

- `.session-continuity.json` and `.progress-observatory.json` rebuilt at the
  merge commit (`scripts/build-session-continuity.py`,
  `scripts/build-progress-observatory.py`; both bind `source_revision` to it).
  The continuity report now carries this seat's eleven records: 4 session
  capsules, 3 investigations, 13 follow-ups, 3 decisions, 12 archived events,
  0 warnings. The six test-event corrections are `unresolved` in it by design:
  the events they name are in the public feed, not in `JOURNAL/events/`.
- **A layout defect in the Mac line's `/live` reader, exposed by those records.**
  With the rebuilt report, `tests/session-continuity-browser.js` failed
  deterministically (two runs) and passed with the Mac line's report. Measured
  in the browser: the continuity panel `#sc-current` grew to 718 px with no
  height bound, the controls section does not shrink (`flex: none`), so the
  live event feed below it was squeezed to 0 px inside a container with
  `overflow: hidden`; the "Earlier linked steps" control sat under the footer
  and could not be clicked. One more dated follow-up on an investigation was
  enough. Fix in `dashboard/src/html/session-continuity.js`: the panel is
  bounded (`max-height: 38vh; overflow-y: auto; overscroll-behavior: contain`).
  The test is unchanged; it passes twice with the rebuilt report and once with
  the Mac line's, `tests/session-continuity-rendering.js` passes, `make test`
  is green, the bundle builds and validates. Evidence:
  `resolve/orchestrator-checks/browser-diag*.out`, `browser-run-*.out`.
