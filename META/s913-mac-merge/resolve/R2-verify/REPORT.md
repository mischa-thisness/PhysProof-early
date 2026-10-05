# R2-verify — independent skeptic for unit R2 (history stores, runtime files, session number)

Author: Claude Fable (Linux seat), verifier. Started 2026-10-05 (local MDT).
Refs: BASE=93871365e OURS=fa82c1040 THEIRS2=39e63df19 CODEX=d9a7e1e9b. MAIN = /home/mischa/projects/PhysProof (read only). WT = /home/mischa/projects/.physproof-merge-s913 (read only outside this dir).
Legend: MEASURED = I ran it and read the output. INFERRED = from reading code/text, not executed.

## Log (appended as I go)

- Read R2's REPORT.md, TABLE.tsv, apply.py (all 1285 lines), REGENERATE.md, LANDING.md.
- apply.py dry-run write analysis (INFERRED from reading every `open(..., "w"/"wb")`, `os.makedirs`, and `git(` call): in a run without `--apply`, the only writes are under `--out` (tree/, MANIFEST.tsv, landing-notes.tsv, COUNTS.tsv, activity-rewrites.tsv, snapshot-main.json, CHECK.out); `--out` inside MAIN is refused; git calls are rev-parse / cat-file -e / merge-base / diff --name-only / show / ls-tree with GIT_OPTIONAL_LOCKS=0; `git add` only under `--apply --stage`. Dry run judged safe to run.
- NOTE (honesty): my first `git -C WT status --porcelain | head` was run without GIT_OPTIONAL_LOCKS=0; `git status` may refresh the worktree index's stat cache (no content change). All later git reads set GIT_OPTIONAL_LOCKS=0.
- Ran R2's apply.py dry run: `python3 R2/apply.py --out R2-verify/dryrun --worktree WT --full-tree` -> exit 0, 173 OK / 0 FAIL (dryrun.stdout, dryrun/). apply.py sha256 in apply.py.sha256. MAIN log had 7404 lines at that read (snapshot 2026-10-05T08:43:32-06:00).
- (1) completeness: enum/*.namestatus + enum/scope.py (my own enumeration with --no-renames: OURS..THEIRS2, BASE..OURS, BASE..THEIRS2, BASE..CODEX, main dirty vs HEAD, staged, untracked). 892 paths; TABLE.tsv 88; none outside TABLE that is not matched by R2's exclusion regex. Excluded non-Lean paths listed in enum/excluded-nonlean.tsv (119), all owned by other units (heartbeats, journals, continuity, events, docs, dashboard, tests, scripts, root .md). Untracked-in-main vs added-at-THEIRS2/CODEX: only JOURNAL/session-913.svg and .mobile.svg (R3 handles them in LANDING-STEPS.md).
- (2) record sets: verify_unions.py -> verify_unions.out (two FAIL lines there are a bug in MY script's reading of the incident copy's `N:` prefixes as MAIN line numbers; re-done correctly by content, result OK, see below).
- (4) leaked lines located by content: MAIN 7131..7150 and 7152 -> MERGED 7547..7566 and 7568, byte-identical, none rewritten; 10 `note`, 8 `emit_queued`, 3 `queue_flush` (two inside the run of 20, plus the 18:04:41 one).
- (5)/(6) regen_leafdiff.py/.out (what main's dirty copies and CODEX hold that BASE and THEIRS2 do not), regen_static_scan.py/.out and regen_io_sites.out (22 generators + 5 imported modules + the dynamically exec'd detect-kernel-trust-extension.py).

---

# FINDINGS (final; written 2026-10-05 ~09:30 MDT)

## Verdict: sound-with-fixes

The six stores apply.py builds are correct: every record of BASE / OURS / THEIRS2 / CODEX / main's working files is in the dry-run output exactly once, no Mac key is changed, no Mac or BASE line of the activity log is altered or moved, no local line is dropped, the 21 leaked test lines are byte-identical. I found no defect in what apply.py writes. The defects are in the two runbooks that go with it (REGENERATE.md row 1; LANDING.md step 3), in one cross-seat gap around the number 917, and in disclosure.

## What I ran (all read-only on both checkouts; outputs in this directory)

| check | file | result |
|---|---|---|
| R2's apply.py, dry run | `dryrun.stdout`, `dryrun/` (tree removed after use; `dryrun/tree.sha256` lists the 85 files) | exit 0; 173 OK, 0 FAIL |
| own scope enumeration | `enum/` | 892 paths; none in R2's remit missing from TABLE.tsv |
| own record-set proof | `verify_unions.py` -> `.out` | every input record present once; 2 FAIL lines are a bug in my reading of the incident file's `N:` prefixes, redone by content: OK |
| record order, TABLE blob ids, blob copies | `verify_order_table.py` -> `.out` | each input's sequence is a subsequence of MERGED; 88/88 rows' committed blob ids and dirty flags correct; 79/79 blob copies equal the named blob |
| what the session readers see | `verify_attribution.py` -> `.out` | Mac part attributed identically in THEIRS2 and MERGED; local block 64 lines -> 916, 4119 -> 917 |
| regenerable/runtime copies hold no history | `regen_leafdiff.py` -> `.out` | main's dirty copies and CODEX hold only scan-derived values |
| static scan of the 22 generators + 6 loaded modules | `regen_static_scan.py` -> `.out`, `regen_io_sites.out` | no process spawn, no network, no emit/lake/git; one write site each |
| CONTROL: the 22 commands on a scratch export of 39e63df19 (outside every worktree, `unshare -r -n`, git/curl/lake/lean stubbed) | `regen_control_run.sh` -> `.out`, `regen_control_diff.out`, `sorry-scan-alone-on-THEIRS2.out` | all exit 0; stubs never called; 17 reproduce the committed file modulo timestamps; `.sorry-db` does not (D1) |
| REHEARSAL: the same on a copy of the merged tree with apply.py's merged stores, with and without row 1 | `regen_rehearsal_run*.sh` -> `.out`, `regen_rehearsal_diff*.out`, `sandbox-evidence/` | all exit 0; each writes its stated file plus `scripts/__pycache__/*.pyc`, `.sorry-db.lock`, `.sorry-db.bak` |
| patched apply.py, dry run | `fix/dryrun-patched.stdout` | exit 0; 174 OK, 0 FAIL |

Sandbox note (hard rule 2): the scratch trees were under `/tmp/claude-1000/…/scratchpad/` with `GIT_CEILING_DIRECTORIES` set; only the 22 generators and the modules they load were present (no `emit.sh`); I had read each script's shell skeleton, imports, module-level statements and every file-I/O site before running it, not every line of every detector.

## Defects

### D1 — MAJOR — REGENERATE.md row 1 (`bash scripts/sorry-scan.sh` alone) damages `.sorry-db`
MEASURED twice. On 39e63df19's tree with its committed `.sorry-db` and on a copy of the merged tree with apply.py's merged `.sorry-db`, the scan alone: removes `proof_kind` from 39 records (`{('proof_kind','permanent'): 32, ('proof_kind','open'): 7}`), sets `stats.done` 649 -> 663, removes `stats.done_source` ("classify-proof-kind.py (s837, prop-2026-08-12-011)") and `stats.done_scanner_raw`. The script never mentions `proof_kind` (`grep` of `scripts/sorry-scan.sh`: 0 hits); `scripts/sorry-db-guard.sh` states it: "NEVER the scan alone, which strips the 26 permanent-by-design proof_kind tags". REGENERATE.md's own "Expected values … done 649" cannot hold after the command it gives (the scan prints "published done=663"). A merge commit built that way would carry an honest count inflated by 14 and 32 untagged permanent admissions.
Fix: `fix/REGENERATE.fix.md` F1 (delete row 1; keep apply.py's file until the close-out runs scan + classifier). The other 21 rows give the same output with or without a preceding scan (`regen_rehearsal_diff_B.out`).

### D2 — MAJOR — LANDING.md step 3 cannot run as written
The block runs `git -C $MAIN merge --ff-only MERGE` while `.session-number` is still dirty (`913`; step 2's `static.txt` excludes it by `grep -v -x … -e '.session-number'`; the `mv` is only in step 4's prose after the block). The merge changes that path (912 -> 916), so git refuses (INFERRED, not tested: see fix file) — after the block has already renamed `JOURNAL/activity.log` away, and the following lines would then leave a log holding the tail only. Other units' dirty paths (7) and the two untracked `JOURNAL/session-913*.svg` stop it the same way.
Fix: `fix/LANDING.fix.md` L1 (replacement block: pre-check against MERGE, both moves before the merge, restore on refusal, `printf '917\n'` directly after it). UNTESTED.

### D3 — MAJOR (cross-unit) — nothing a script reads reserves 917
`scripts/start-session.sh:66-72` allocates "highest plain-numeric `JOURNAL/session-*.md` + 1"; it reads neither `.session-number` nor `JOURNAL/continuity/`. The merge commit has journals to 916, `.session-number` 916, no `JOURNAL/session-917.md`. After the push a `make session` on the Mac seat allocates 917, the Linux seat's open number; its push would replace the re-keyed 917 row (`push-dashboard.sh:1001-1029`: the row key is read from `.session-number`, then `_hist_by_sess[_sess] = _row`). LANDING.md section 4 says "NOT a reader: session allocation" and stops there; REPORT.md section 4 says "917 is free and is what allocation would give" — which is the problem, not the reassurance.
Fix: `fix/LANDING.fix.md` L2 (one sentence for LANDING.md and the merge record: no `make session` on the Mac seat before the Linux session-917 close-out commit with `JOURNAL/session-917.md` is pushed and pulled). Owner / journals unit decide on the placeholder alternative.

### D4 — minor — two rewritten tokens are inside an SVG, not in a marker field
Merged lines 3737 and 6914 (`figure | session_913_briefing | <svg …`): besides the target, the caption inside the SVG `<text …>session 913 · build CLEAN · 99% proved</text>` becomes "session 917 …". The readers take the id from the target first (`activity_log.py:92-96`), so that rewrite is not needed for attribution; it changes drawn content, and R3 leaves the session SVGs' "Session 913" as drawn. REPORT.md lists "figure 2" among the types but names only line 6915 as a judgment call.
Fix (choose): apply `fix/apply.figure-payload.patch` (40 lines, 47 tokens; tested in `fix/dryrun-patched.stdout`: F1 28, F2 13, F3 4, F4 2) — or keep and disclose in REPORT.md section 3.

### D5 — minor — the seam: what exactly lands in session 916's window
R2 disclosed that merged lines 3638-3701 are attributed to 916. Not said: they include session 912's own `session_end` (line 3639, `session_end | 912 | Loop iteration 2. …`) and one `calibration` event (3700), so a reader gives session 916 a second `session_end` at 19:24:20 (`iter_sessions`: `end_time` is the last one) and one more cognitive event. No fix inside "THEIRS2 + local block, only marker rewrites".
Fix: add `fix/LANDING.fix.md` L3 first bullet. Option for the orchestrator, not required: place those 64 lines between BASE and the Mac block (their true time, 2026-09-25 19:24-19:42, and their true session, 912); no Mac or BASE line changes, but THEIRS2 is then no longer a byte prefix.

### D6 — minor — the leaked test events will be scored as session-917 cognition
The 10 `note | observed | This is an actual test observation` lines (merged 7547-7566) lie after the last `session_start` (6915); `note` is "Deprecated but still counted" (`emission-compliance.py:77-83`). At the snapshot: 10 of 21 counted manual-activity events in that window, none with a gloss. Keeping them verbatim is right; the consequence is nowhere stated.
Fix: `fix/LANDING.fix.md` L3 second bullet; the test-event correction record should carry the sentence.

### D7 — minor — one published row is no longer byte-identical; one row is out of date order
`.proof-kind-history.jsonl` row 912 (identical at BASE and THEIRS2) gains `merge_variants`: 335 of 336 THEIRS2 rows byte-identical (R2 says so). The re-keyed 917 row is dated 2026-09-29 and stands after rows dated 2026-10-04; the dashboard labels the chart's right end with the last row's date (`client-app.js` `renderHonestHistoryView`, `lastDate`) and treats the last row as current (`recentProofTrend`, `_moreStat`). No number changes today: rows 911-917 all read raw 649 / trust 597.5 / ratio 0.9206 (MEASURED). Readers use named fields only; the added dict fields break nothing (push-dashboard.sh:1017-1040, client-app.js:557-580, 3451-3470, 6254-6256, 17962-18030; process-experiment.py throughout).
Fix (optional): keep the two variant dates in CHECK.out only (delete apply.py lines 546-552) so 336/336 rows stay byte-identical.

### D8 — minor — a second apply.py run undoes REGENERATE.md, and staging is not checked
LANDING.md step 1 says to re-run apply when `--verify-snapshot` exits 1. apply.py writes every planned path whose worktree file differs from its content, so it puts THEIRS2's blobs back over all regenerated stores; and it compares working files, not the index.
Fix: `fix/apply.guards.patch` (`--only-built`; prints planned paths that differ from the index), `fix/LANDING.fix.md` L4.

### D9 — minor — `--tail-since` trusts whichever snapshot it is given
It checks only that the set-aside log starts with the snapshotted bytes. With the snapshot of another run the tail is cut at the wrong offset: local lines lost or repeated, silently.
Fix: `fix/apply.guards.patch` (`--merge-ref MERGE`: refuses unless size(MERGE's log) == size(THEIRS2's log) + bytes_used − base_prefix_bytes; tested against 39e63df19: "REFUSED … lose or repeat 815708 bytes").

### D10 — minor — REGENERATE.md: evidence not stated, one wrong mechanism, one unusable check, one overclaim
(a) rows 8, 14, 15 execute `detect-kernel-trust-extension.py` at import (`importlib … exec_module`), a script R2 lists as not read through; I read its module level by AST: clean. (b) `scripts/__pycache__/` (six .pyc) is written and not stated. (c) "blocks … re-derived anyway" is not how `sorry-scan.sh:467-474, 813` works (kept when non-empty); the values are right because the merged `BorelGradeUnbounded.lean` header says `blockedBy: borel_grade_calculus, spectral_measure_uniqueness`. (d) the `git status --porcelain` post-check cannot isolate the run's changes in a mid-merge worktree. (e) "THEIRS2's blob = the Mac line's published session-916 close-out value; it describes the Mac tree at 39e63df19" is false for at least four files (control run: e.g. `.totalised-operator-axiom-report.json` `total_axioms` 151 committed, 149 regenerated on that tree); nine REGENERABLE blobs equal CODEX's, two equal BASE's.
Fix: `fix/REGENERATE.fix.md` F2-F5.

### D11 — minor — apply.py's `.sorry-db` proof leaves out the third parent
`build_sorry_db` reads BASE / OURS / THEIRS2 / MAIN; CODEX (a parent of the merge) is not compared (COUNTS.tsv CODEX column empty). I compared it: same 864 keys; the only fields CODEX changed are 11 `line` values (scanner-derived) — nothing lost.
Fix: `fix/apply.guards.patch` adds the two checks (both OK in `fix/dryrun-patched.stdout` lines 192-193).

## Checked and found right (the eight questions)

1. Completeness: no non-code tracked path that differs between fa82c1040 and 39e63df19 (or d9a7e1e9b), or is dirty in main, is outside TABLE.tsv and outside the stated exclusions. Renames/deletions checked with `--no-renames`. apply.py re-enumerates and refuses on a new path.
2. Record loss: none. Main-only records kept: proof-kind row (-> 917), retrospective 912, two proof-metrics entries, two `.sorry-db` `blocks` fields, the whole local log block. THEIRS2-only records kept verbatim. Same-key collisions: proof-kind 912 (date only; D7), 913 (re-keyed), pexp-905m-03 (BASE pending vs local measured; THEIRS2 == BASE).
3. Re-keys: no Mac key changed; no reader regex resolves any local-block line to 913-916 (`verify_attribution.out`); ids `pexp-913-01/02` unchanged; `created_session`/`measured_session` 913 -> 917 and heartbeat 672/673 -> 680/681 on exactly three rows. R1's `--xrefs` edits the same two heartbeat fields to the same values; either order ends with R2's file.
4. Activity log: MERGED[:len(THEIRS2)] == THEIRS2; local block and merged tail have equal byte length (799860 at my snapshot); 40 lines differ, each differing byte is the last digit of a `913` (contexts: `| session_913` 28, `| session 913` 10, `— session 913` 2, `">session 913` 2, `| Session 913` 1, `] build | 913` 2, `n_start | 913` 2, `e:session/913` 2 = 49). Leaked lines: MAIN 7131-7150 and 7152 = MERGED 7547-7566 and 7568.
5. Runtime class: right for all five (writers read: `emit-sysmetrics.py:33-35, 462-476`; `daemon-supervisor.py:49`; `auto-emit-thinking.py:43-57`; `emit.sh:488-498`; `lake-build.sh:235`); live mtimes agree (only `.daemon-registry.json`, `.emit-stats-done`, the log move; `.sysmetrics.lock` is held open). No REGENERABLE file is history: `.audit-db` `auditDate` is the scan date for undated nodes (`audit-scan.sh:310-311`), `.effort-summary.json`, `.emission-analytics.json`, `.strategy-index.json`, `.references-db` are rebuilt from the corpus. Note, not a defect: OURS' runtime blobs put the Linux seat's stale pids and BASE's `emitted` list back into the committed tree; a Mac checkout that pulls loses its 913-916 dedup keys in `.auto-emit-state.json` (effect: a repeated `retro:` event at most).
6. REGENERATE.md: no listed generator emits, publishes, calls lake or touches the network (static scan + two sandboxed executions with stubs that were never called). D1 and D10 are the exceptions to "writes only what is stated / safe to run".
7. Schema: no reader chokes (see D7).
8. `.session-number`: 916 in the merge commit matches the Mac line's own practice (the value N first appears in session N's close-out commit: 68b72f3cb 913, 3af4a3c40 914, 5d489f720 915, 3a630b6bc 916) and the merged close-out gate, stub gate (`end-session.sh:1333-1345`: `.session-number` is "the authoritative allocation record") and emit fallback (`_session_continuity.py:182-191`). D2 and D3 are the gaps.

## NOT done, NOT verified

- apply.py was never run with `--apply` by me (instructed); its write loop was read, not executed.
- No git write command, in either checkout or in a scratch repository: every statement about what `git merge --ff-only` does is INFERRED.
- The rehearsal used the merge worktree's Lean tree as it stood at ~09:10 MDT (`sandbox-evidence/worktree-lean-tree.fingerprint`); other units may still change it.
- I did not read every line of the 20 Python generators (see sandbox note), nor `backfill-compliance.py`, nor `session_helpers.py continuity-check` (X1a's simulation is quoted by R2 and not re-run by me).
- Whether the Mac seat's working copies of the five runtime files are clean (decides what its pull does) is unknown here.
- `.construction-tautology-report.json` is not reproducible run to run (181 `owner` values differed between two runs on identical input): observed, cause not investigated.
- The PostToolUse hook in this checkout still advises "Heartbeat 674 (the next global monotonic number)"; after the merge the next free number is 686. Not R2's; noted for the heartbeat unit.
