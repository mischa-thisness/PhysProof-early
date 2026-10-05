# UNIT R2 — history-bearing stores, runtime files, session number (policy: "Mac numbers stand"; the Linux seat's open session is recorded as 917)

Refs: BASE=93871365e  OURS=fa82c1040 (main)  THEIRS2=39e63df19 (sourcehut/main)  CODEX=d9a7e1e9b
MAIN = working tree of /home/mischa/projects/PhysProof (live; read only, never written by this unit).
Author: Claude Fable (Linux seat). First run 2026-10-04 (cut off ~19:00 MDT); resumed and finished 2026-10-05 (local, -0600).
Unit dir U = /home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R2/

Legend: MEASURED = I ran the command and read the output. INFERRED = derived by reading code or from another unit's report, not executed here.

## Deliverables

| file | what |
|---|---|
| `apply.py` | builds every merged file from BASE/OURS/THEIRS2/CODEX blobs + MAIN's files read at run time; dry run by default (`--out`), writes the worktree only with `--apply --worktree`; modes `--verify-snapshot`, `--tail-since [--log-file]` |
| `TABLE.tsv` | all 88 in-scope paths: class, blob ids compared, merged-content rule, record counts before -> after, who regenerates it and when |
| `CHECK.out` | (1) apply.py's dry-run checks, 173 OK / 0 FAIL; (2) `independent_check.py`, ALL OK; (3) `shell_activity_check.sh`; (4) apply-mode test against a fake worktree in the scratchpad |
| `REGENERATE.md` | the exception list: 22 stores with exact commands and evidence; and what is deliberately not on it |
| `LANDING.md` | the post-merge steps for the main checkout: 41 dirty paths to set aside, the activity-log tail, **writing 917 into `.session-number`**, what reads that file |
| `dryrun/` | the last dry run's outputs: `CHECK.out`, `MANIFEST.tsv` (sha256 of all 85 merged files), `COUNTS.tsv`, `landing-notes.tsv`, `activity-rewrites.tsv`, `snapshot-main.json`, `tree/` (the 6 built files) |
| `independent_check.py`, `shell_activity_check.sh`, `regen_audit.py` + `.out`, `make_table.py`, `versions.py` + `.tsv`, `probe_stores.py`, `writers-scan.txt` | supporting read-only tools and their outputs |
| `apply.py.run1-partial` | the first run's apply.py as I found it, kept for comparison |

## 0. What the first run left, and what I did with it (MEASURED)

Found: `apply.py` (1197 lines; its directory held no CHECK.out and no dry-run output), `versions.py/.tsv`, `probe_stores.py`, `writers-scan.txt`, a 17-line `REPORT.md`. No TABLE.tsv, REGENERATE.md, LANDING.md.

Checked rather than trusted:
- Ran it as found: exit 0, 171 checks OK. Then verified its two central claims with code that shares nothing with it (`independent_check.py` for the unions; `shell_activity_check.sh` with git/head/tail/cmp/diff/sed for the log). Both agree.
- **Defect fixed:** it built `.session-number` = `917\n` and would have written it into the worktree. That contradicts decision (b). Now the file is in a check-only list, apply.py asserts the worktree copy is THEIRS2's blob (`916\n`) and has a hard refusal in the write loop; the fake-worktree test shows the file untouched.
- **Defect fixed:** the "MAIN line numbers" of the leaked lines were printed one short at the upper end (7131..7149 for 20 lines); now 7131..7150.
- **Wording fixed:** "identical in MERGED" for `.proof-kind-history.jsonl` rows was computed after stripping the fields the merge adds. The label now says so, and a new check counts byte-identical rows (335 of 336 THEIRS2 rows; the 912 row gained `merge_variants`).
- The docstring promised `landing-notes.tsv`, which the code never wrote; now written, with `COUNTS.tsv`.
- Added: `--log-file` for `--tail-since`; `--verify-snapshot` no longer counts daemon-rewritten runtime files as changed inputs and exits 1 when a real input changed; a report line for the attribution defect in section 3.
- Kept: its plan lists (classes re-derived below), the marker-rewrite rule, the union builders, the guards.

## 1. Scope (MEASURED)

`versions.py`: 88 paths = (diff OURS..THEIRS2) ∪ (diff BASE..OURS) ∪ (diff BASE..CODEX) ∪ (main checkout dirty tracked files) minus the brief's exclusions. apply.py re-enumerates this at every run and refuses (exit 2) if a path appears that is not in its plan. Main checkout dirty tracked paths: 55 (48 in R2's scope; the other 7 are README.md, ROADMAP.md, four docs/ files, .heartbeat-signals.json).

| rule | n | paths |
|---|---|---|
| BUILT (union) | 6 | `JOURNAL/activity.log`, `.proof-kind-history.jsonl`, `.retrospective.json`, `.proof-metrics-db`, `.process-experiments.jsonl`, `.sorry-db` |
| THEIRS2 blob, check only, never written | 1 | `.session-number` |
| OURS blob — RUNTIME | 5 | `.sysmetrics.lock`, `.daemon-registry.json`, `.auto-emit-state.json`, `.emit-stats-done`, `.last-build-emit` |
| OURS blob — only OURS changed it | 12 | `.papers-db`, `.claude/skills/papers-index/SKILL.md`, 10 `Papers/` files (apply.py checks THEIRS2 == BASE for each) |
| THEIRS2 blob — union equals THEIRS2 (guarded) | 7 | `.journal-quality.json`, `.emission-compliance.json`, `.proposals.json`, `.mathlib-contributions.json`, `.architecture-layers-baseline.json`, `data/progress-evidence.json`, `JOURNAL/TEMPLATE.md` |
| THEIRS2 blob — REGENERABLE | 54 | see TABLE.tsv |
| not R2's | 3 | `Makefile`, `.gitignore`, `JOURNAL/mac-continuation-912-2026-09-28.md` |

`.roads.json` is identical at BASE, OURS and THEIRS2 and clean in main: not in scope, nothing to do.

**Where I depart from the brief's example list** (it names `.audit-db` and `.effort-summary.json` as history-bearing): I classed both REGENERABLE after reading their writers and measuring their content. `.audit-db` is rewritten whole by `scripts/audit-scan.sh` from `@audit` tags; main's dirty copy holds 4 values neither BASE nor THEIRS2 holds — `generated`, one `auditDate`, `files_audited` 448, `files_clean` 435 — all scan output. `.effort-summary.json` is rewritten whole by `effort-check.py --write-json`; main's only unique value is `generated_at`. (`regen_audit.out` has this measurement for all 54 regenerable files and the 5 runtime files.) There is no record in either to union.

Runtime class verified by reading the writer of each (TABLE.tsv column 6): `emit-sysmetrics.py:35` (pid lock; OURS `211991`, THEIRS2 empty, MAIN `7194` = the running daemon), `emit-sysmetrics.py:33` + `daemon-supervisor.py:49` (registry, rewritten every 30-60 s), `auto-emit-thinking.py:43`, `emit.sh:492-497` (`date -Iseconds >`), `lake-build.sh:235`. With OURS' blob the merge commit does not change these paths, so landing leaves the live copies alone.

## 2. Union stores — counts and proofs (MEASURED; `CHECK.out` parts 1 and 2, `dryrun/COUNTS.tsv`)

Counts are of the last dry run (2026-10-05 ~08:45 MDT); apply.py recomputes them from the live main checkout at every run.

| store | unit | BASE | OURS | MAIN-DIRTY | THEIRS2 | CODEX | MERGED |
|---|---|---|---|---|---|---|---|
| `JOURNAL/activity.log` | lines | 3221 | 3221 | 7371 | 3637 | 3222 | 7787 |
| `.proof-kind-history.jsonl` | rows, key session | 332 | 332 | 333 | 336 | 332 | 337 |
| `.retrospective.json` | sessions[], key session | 100 | 100 | 100 | 100 | 100 | 105 |
| `.proof-metrics-db` | records, key timestamp | 100 | 100 | 100 | 100 | 100 | 107 |
| `.process-experiments.jsonl` | rows, key id | 95 | 97 | 97 | 95 | 95 | 97 |
| `.sorry-db` | sorrys[], key (file, name) | 864 | 864 | 864 | 864 | 864 | 864 |
| `.journal-quality.json` | entries | 813 | 813 | 813 | 816 | — | 816 (= THEIRS2 blob) |
| `.emission-compliance.json` | sessions[] | 50 | 50 | 50 | 50 | — | 50 (= THEIRS2 blob) |
| `.proposals.json` | proposals | 146 | 146 | 146 | 146 | — | 146 (= THEIRS2 blob) |

Set comparison, both by apply.py and by `independent_check.py`: every record of every input is in MERGED exactly once, modulo the transforms listed here; MERGED has no record that comes from no input.

**`.proof-kind-history.jsonl`** (writer `push-dashboard.sh:995-1040`, upsert by `.session-number`; readers use named fields only — `client-app.js:3451-3470` and the history chart around 17996-18120 — and the writer re-serialises whole rows, so an extra field survives; MEASURED by reading those lines).
- The Mac's rows 913, 914, 915, 916: byte-identical to THEIRS2.
- Main's local row `{"session": 913, "date": "2026-09-29T16:21:45.700280+00:00", …}` becomes `"session": 917` plus `"merge_rekey": {"was_session": 913, "by": "Claude Fable", "on": "<run date>", "note": …}`. Both 913 facts are present once each.
- Row 912: BASE and THEIRS2 agree (date `2026-09-26T00:33:26`); main's uncommitted copy has date `2026-09-26T01:39:56` and CODEX `2026-09-28T18:34:35`, all other fields equal. Kept: the committed row, with the two other dates recorded in `"merge_variants"` inside it. This is the one THEIRS2 row that is not byte-identical in MERGED.
- Order: the 917 row comes last but carries an earlier date than rows 913-916. The first push of session 917 replaces it.

**`.retrospective.json`**: union of BASE ∪ MAIN ∪ THEIRS2 by session: main contributes its 912 record (written after BASE, absent from THEIRS2), the Mac 913-916. No key has two different records; no local record is keyed 913, so nothing is re-keyed. 105 exceeds the writer's 100-record window, as precedent 8b0a50c80 (102) did; the next write trims the 5 oldest.

**`.proof-metrics-db`**: union by timestamp; +2 from main (`2026-09-25T19:43:16`, `2026-09-29T10:19:01`), +5 from THEIRS2 (one of them also in CODEX). No session key in this store. Last entry `theorems_with_sorry` 39 == `.sorry-db` `stats.open + stats.permanent` (the proof-metrics gate's invariant holds on the merged pair).

**`.process-experiments.jsonl`** (only writer/reader `scripts/process-experiment.py`: loads rows as dicts, rewrites all, uses `.get`; a provenance field `merge_provenance` already exists on 5 rows from the s905 merge). THEIRS2 == BASE == CODEX, so MERGED = main's 97 rows with:
- `pexp-913-01`: `created_session` 913 -> 917, `heartbeat` 672 -> 680
- `pexp-913-02`: `created_session` 913 -> 917, `heartbeat` 673 -> 681
- `pexp-905m-03`: `measured_session` 913 -> 917 (a BASE record the local seat measured in place in commit fa82c1040; BASE's pending version of it is superseded, not kept twice)
each with a `merge_rekey` dict listing was/now per field. Ids unchanged; the wording inside `change`/`note` keeps `s913`. The heartbeat mapping is the default `672=680,673=681`; if the heartbeat unit decides otherwise, pass `--heartbeat-map`. Side effect, intended: `created_session + horizon_sessions` now counts from 917.

**`.sorry-db`**: 864 records on every side with identical history fields (status, attempts, attempt_history, last_attempt*, difficulty, proof_kind, provenance — checked). MERGED = THEIRS2's file with the two fields only main changed: `blocks: [] -> ['borel_grade_unbounded']` on `spectral_existsBW` and `spectral_uniqueBW`. THEIRS2's 18 `line` changes kept. `nodes[]` (459) and `stats` are THEIRS2's scan; node `borel_grade_unbounded` exists on both sides with different text (each side's Lean header) — MERGED has THEIRS2's text until `sorry-scan.sh` runs on the merged tree (REGENERATE.md #1).

**Stores equal to THEIRS2's blob**, each with a guard that stops apply.py if main ever holds something THEIRS2 lacks: `.journal-quality.json` (main == BASE byte-identical; Mac added entries `913`, `914`, `915`); `.emission-compliance.json` (sessions[] identical on all sides; main's dirt is the `updated` stamp only); `.proposals.json` (main == BASE). **The three proposals the Mac governance run expired, statuses kept:** `prop-2026-08-30-001` (LEI audit package), `prop-2026-08-31-001` (road-003 U4b-iii), `prop-2026-09-01-001` (`_sorry_classify` UNDERDETERMINED class) — each `status` open -> expired, `resolved_at` `2026-10-04T00:32:05Z`, `resolution_note` "auto-expired after 30 days of silence (= rejection per AUTONOMY.md)".

Re-keyed without a provenance field: `JOURNAL/activity.log` only (plain text lines; the rewrites are listed in `activity-rewrites.tsv` instead).

## 3. JOURNAL/activity.log (MEASURED; CHECK.out parts 1 and 3)

MERGED = THEIRS2's 3637 lines (BASE's 3221 + the Mac's 416) + the local block (main's lines 3222..end, 4150 at the last run), in order. Proved three ways: apply.py's byte checks; `cmp` of the first 3637 merged lines against the THEIRS2 blob; `diff` of the local block against the merged tail.

**Rewritten: 40 lines, 49 tokens, each `913` -> `917` in place (one byte, `3` -> `7`).** Only event-opener lines `[HH:MM:SS] type | …`, only these forms: `session_913` (28), `session 913` in any case (15), target field exactly `913` (4), target `axle:session/913` (2). By event type: briefing 20, pipeline_step 8, session_start 6, build 2, strategy 2, figure 2. They are the two start-ups of the local session (2026-09-25 19:42-19:47 and 2026-09-29 10:16-10:22): merged lines 3702-3741 and 6873-6915; every line with before/after text and byte spans is in `dryrun/activity-rewrites.tsv`. Proof that nothing else changes: the set of differing line numbers equals the listed set (cmp of the two lists); in each differing line the only changed bytes are the last digit of a listed token; block and tail have equal byte length (793634); the shell check masks 913/917 and finds all 40 old/new pairs equal.

Not rewritten, on purpose: 24 local lines still contain `913` — 15 telemetry lines where it is part of a number, and 9 authored lines that use the working label (`s913`, `META/s913-…`), which decision 1 says is not relabelled. One judgment call inside the rewritten set: line 6915 reads, after the rewrite, "session_start | 917 | Session 917 resumed after an unclosed s913 conversation …" — "Session 913" inside an authored message was treated as a marker because the project's reader (`scripts/activity_log.py`, regex `session[_\s]+(\d+)` over target then message) parses it as one; "s913" in the same line stays.

**The leaked test lines** (kept verbatim; equality with fleet-2's copy `understand2/X1a/incident/main-activity-log-lines.txt` checked): **merged lines 7547-7566** (20 contiguous: 10 `note | observed | This is an actual test observation`, 8 `emit_queued | note | dashboard unreachable`, 2 `queue_flush`; stamps 18:03:50 and 18:04:03) **and merged line 7568** (`[18:04:41] queue_flush | 8 sent, 0 failed, 0 deferred, 0 archived (>24h old)`). Line 7567 between them is an unrelated `context` telemetry line. In the main checkout's file they are lines 7131-7150 and 7152. The numbers are stable: the lines lie before the snapshot offset and everything before them is fixed. None of them is a rewritten line.

**Defect I did not repair:** the first 64 lines of the local block (merged 3638-3701) were written before the local block's first `session_start`; they are the Linux seat's session-912 close-out tail. A reader that carries the session id forward now attributes them to the Mac block's last session, 916 (my re-implementation of the reader gives, for the local block, 64 lines at 916 and the rest at 917). Repairing it needs an inserted or edited line, which "THEIRS2 + local block, only marker rewrites" excludes. Consequence: per-session event counts for 916 computed from this log include 64 local lines.

## 4. .session-number (MEASURED unless marked)

BASE `912`, OURS `912`, MAIN `913` (dirty), THEIRS2 `916`, CODEX `912`. The merge worktree holds `916`; apply.py checks that and never writes the file. 917 is free and is what allocation would give: the highest plain-numeric journal at THEIRS2 is 916; no `JOURNAL/session-917.md` at THEIRS2, OURS or CODEX. The post-landing step and the readers are in LANDING.md section 4. The dangerous reader is the close-out gate (`end-session.sh:103-118`): fleet-2 X1a's simulation (INFERRED here, not re-run) says it passes on the Mac's records while the file says 913 or 916.

## 5. Checks run (all on dry runs; nothing written to either checkout)

| check | command | result |
|---|---|---|
| dry run | `python3 apply.py --out SCRATCH/final --worktree /home/mischa/projects/.physproof-merge-s913` | exit 0; 173 OK, 0 FAIL |
| independent union proof | `python3 independent_check.py SCRATCH/final` | exit 0, ALL OK |
| activity log, shell tools | `bash shell_activity_check.sh dryrun SCRATCH` | every line OK; 40 differing lines == the listed 40 |
| write path | `python3 apply.py --apply --worktree SCRATCH/fakewt2 --out …` (a fake worktree in the scratchpad) | wrote 84 files; all sha256 == MANIFEST; `.session-number` untouched; without that file: exit 1, 0 files written; second apply wrote 0 |
| snapshot modes | `--verify-snapshot`, `--tail-since … --log-file COPY` | 0 inputs changed; a 3-line tail produced |
| regenerable copies hold no history | `python3 regen_audit.py` | `regen_audit.out` |

Worktree files that apply will write (they differ from the merged content now): `.auto-emit-state.json`, `.daemon-registry.json`, `.emit-stats-done`, `.sysmetrics.lock` (THEIRS2's blobs there now; become OURS'), `.process-experiments.jsonl`, `.proof-kind-history.jsonl`, `.proof-metrics-db`, `.retrospective.json`, `.sorry-db`, `JOURNAL/activity.log`. The other 74 already hold the merged content.

## 6. NOT done, NOT verified

- apply.py was never run with `--apply` against the real merge worktree, and never with `--stage`.
- No regenerator was run (REGENERATE.md); I did not read every line of the 21 generators — the evidence per generator is stated there.
- The landing commands in LANDING.md are untested; that git updates a path whose working file is missing is from knowledge of git, not from a test.
- X1a's gate simulation and S1's expected post-scan numbers are quoted, not re-measured.
- Whether the merged Lean tree's `BorelGradeUnbounded.lean` header is OURS' or THEIRS2's was not checked (Lean unit); it decides the `borel_grade_unbounded` node text only after a `sorry-scan.sh` run.
- No lake, no lean, no network, no repository script executed.

## 7. Risks

1. Until the session-917 close-out, 54 committed stores describe the Mac tree at 39e63df19, not the merged tree (axiom counts, signature baseline, import graph, name-existence, census). Anything that publishes from the tracked copies before then publishes Mac-tree numbers under the merged revision (fleet-2 X1b measured that `make end` publishes `.session-continuity.json` without rebuilding it). REGENERATE.md narrows this for 22 static stores only.
2. `.session-number` in main must say 917 before any local close-out, or the gate passes on the Mac's records (LANDING.md section 4). Until then the daemons' events are attributed to 913 or 916.
3. The activity-log tail: lines the daemons write after apply.py's snapshot are not in the merge commit; they survive only if the landing step appends them (LANDING.md section 3).
4. The 64 mis-attributed lines (section 3).
5. `merge_rekey.on` and the snapshot are stamped with the run date; a run on a later day stamps that day (nothing is backdated; `--date` overrides).
6. If the main checkout gains a new dirty tracked file or a local record this plan does not expect (a retrospective record keyed 913, a changed proposal, a two-sided `.sorry-db` field), apply.py stops with exit 2 and writes nothing. That is by design; it then needs a new analysis.
