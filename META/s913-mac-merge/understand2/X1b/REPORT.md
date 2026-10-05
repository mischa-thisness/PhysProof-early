# X1b — Mac line emission / briefing / publication / operations scripts, BASE..THEIRS2 (READ-ONLY)

Refs: BASE 93871365e, OURS fa82c1040, THEIRS1 bcf4c0c76, THEIRS2 39e63df19, CODEX d9a7e1e9b.
Scratch tree (git archive of THEIRS2): X1b/tree/. All runs there with GIT_CEILING_DIRECTORIES=X1b (see G2 for why that is mandatory).

## G0 scope table (MEASURED, X1b/file-table.out)
- None of the 17 unit files was changed by OURS since BASE (BASE..OURS numstat empty for all) -> no textual conflict; the worktree blob equals THEIRS2's blob for all 17 (git hash-object == rev-parse 39e63df19:FILE).
- DELTA (THEIRS1..THEIRS2) touched 10 of them: emit.sh +44/-13, emit-heartbeat.sh +28/-9, emission-schema.py +10/-1, compose-briefing.py +14/-3, journal-quality.py +62/-121, retrospective.py +20/-7, generate-auto-journal.py +35/-1, extract-carryforward.py +70/-22, push-dashboard.sh +19/-0, refresh-dashboard-metrics.sh +1/-0.
- DELTA did NOT touch: sync-heartbeats.sh, deploy-dashboard.sh, envcheck.sh, backup-offsite.sh, session-vitals.py, axiom-dependency-matrix.py, build-progress-observatory.py, .gitignore, tests/envcheck-wrapper-regression.sh, .githooks/post-commit. Fleet-1 X1 verdicts F1,F2,F6,F7,F8,F9,F10 therefore carry over byte-for-byte (same blobs).
- Fleet-1 C2 preconditions re-measured in the worktree: envcheck.sh 13414fafd21417044de475a4acac178f75c6b30e, test e2c69ca77db46e96397bf851eedad278c8720fab, .gitignore e9e932930844e51ba6362b5ca9d35d09827e5381 — all three MATCH C2's stated precondition hashes. C2 is still mechanically applicable at THEIRS2.

## G1 emit.sh — every emit now writes a tracked-directory file; TELEMETRY INCLUDED (MEASURED, X1b/probe-emit.sh + .out)
THEIRS2 emit.sh:701-737: payload is built, then piped through `session-record.py --root "$PROJECT_DIR" archive-event` BEFORE the "no DASH_URL -> exit 0" test. So an archive file JOURNAL/events/<session>/<uuid>.json is created by EVERY non-subcommand emit, online or offline, for every channel.
Probe (offline, scratch): `context`, `limits`, `inverter` each produced a file under JOURNAL/events/913/ with channel 'metrics'. THEIRS2's own tracked archive confirms no exclusion: its 12 files in JOURNAL/events/916/ include 1 `context` and 1 `vitals`.
LINUX CONSEQUENCE (MEASURED process list, INFERRED rate): this machine is running `emit-sysmetrics.py --interval 30` (pid 7194; calls `emit.sh --stats` every 60 s = context + limits + vitals, emit-sysmetrics.py:455-457) and `push-inverter.sh --loop 60` (pid 7214; push-inverter.sh:221 `emit.sh inverter`). Both invoke /home/mischa/projects/PhysProof/scripts/emit.sh from disk on each cycle. The moment the merged emit.sh lands in the main checkout they start creating about 4 files per minute (~5,700/day) of untracked JSON under JOURNAL/events/<.session-number>/, a directory that is tracked and NOT gitignored on THEIRS2. The Mac seat has no such daemons, which is why its archive has 12 files.
Second-order: _session_continuity.build_report publishes only the newest 4000 events / 2 MiB ("events_omitted" warning beyond that). Telemetry would evict every authored event from the published window in well under a day.
FIX: X1b/patches/emit-no-archive-for-telemetry.patch (see G1-fix below).

## G2 emit.sh — PROJECT_DIR now follows git-common-dir: an emit from ANY linked worktree acts on the MAIN checkout (MEASURED by reading; scratch behaviour measured)
THEIRS2 emit.sh:51-60: `COMMON_GIT_DIR=$(git -C "$PROJECT_DIR" rev-parse --git-common-dir)`; if its parent has a lakefile, `PROJECT_DIR="$CANONICAL_GIT_PARENT"`.
For the merge worktree /home/mischa/projects/.physproof-merge-s913 the common dir is /home/mischa/projects/PhysProof/.git, so an emit run there (or in any directory below it, including this fleet's scratch trees) uses the MAIN checkout's .env (live credentials), .session-number (913), JOURNAL/activity.log, .emit-queue and JOURNAL/events/. BASE redirected only `.claude/worktrees/*` paths.
This is why every scratch run in this unit sets GIT_CEILING_DIRECTORIES: without it a "scratch" emit would have POSTed to https://physproof.thisness.us/api/event with the real sync key.

## G3 emit.sh identity (MEASURED, probe-emit.out)
| invocation | archive dir | session_id | agent | attribution |
|---|---|---|---|---|
| no .session-number, no vars | events/_unassigned/ | absent | absent | 'unassigned' |
| .session-number=913, no vars (THIS SEAT TODAY) | events/913/ | '913' | absent | 'explicit' |
| PHYSPROOF_AGENT/SESSION_ID=917/INVESTIGATION_ID env | events/917/ | '917' | 'Claude Fable' | 'explicit' |
| flags `--session 913m --agent "Claude Fable"` after depth | events/913m/ | '913m' | 'Claude Fable' | 'explicit' |
- event_id: uuid4 minted by _session_continuity.prepare_event:181; a payload that already has event_id is passed through unchanged (queue retries keep identity).
- 'explicit' is recorded even when the session came from the `.session-number` file fallback (prepare_event:183-190: `event['attribution']='explicit' if sid else 'unassigned'`). The label overstates: a file fallback is not an explicit author statement. The agent is simply absent; nothing is invented.
- Timestamps are now UTC with offset (`datetime.now(timezone.utc).isoformat()`), were local naive. flush_queue compares each queued line against the cutoff of its own clock basis (lines 233-256), so a queue holding old local-naive lines from this seat is still handled.
- Under BOTH policies an emit from this seat without PHYSPROOF_SESSION_ID files its event under the bare number in the main checkout's .session-number (913 today): under Policy B that is the Mac's published session 913; under Policy A it is a number that then denotes the Linux session, while the Mac's events live in events/916 (to be re-keyed or not — policy). Either way: merge-time emits must pass identity explicitly.

## G4 emit.sh new hard failures (MEASURED, probe-emit.out cases 6-8)
Old emit.sh exited 0 on everything. THEIRS2 exits 1 ("event archive failed; no network delivery attempted") when: message is empty; message contains a control char other than \n \t \r (probe: ESC); session id is not [A-Za-z0-9][A-Za-z0-9._-]{0,127}; JOURNAL or JOURNAL/events is a symlink. The activity.log line is still written first, so the local log then shows an event the dashboard never got.
Callers: no literal empty-message emit call found (grep over scripts/.githooks/Makefile/.claude/hooks); the build/error callers I sampled end in `2>/dev/null || true` (watch-build.sh:214, start-session.sh:1119/1122). INFERRED residual risk: a caller that interpolates raw tool output containing ANSI escapes now loses that event's delivery silently behind `|| true`.

## G5 hard-coded session number 916 in the unit's files (MEASURED by reading)
- generate-auto-journal.py:394 `if session_num >= 916:` -> writes an "Unreviewed automatic draft" (create-only, `open(path,'x')`), else the old full auto-journal.
- retrospective.py:275 `if session_num < 916: journal_score = ...` -> no journal_score recorded for >=916.
- extract-carryforward.py:225 `if session >= 916: continue` -> a journal numbered >=916 contributes NO "What should happen next" items to the briefing; only JOURNAL/continuity decision records do.
- _session_continuity.check_session: `legacy = session_id.isdigit() and int(session_id) < 916`.
- session_helpers.continuity_check: `session = int(session)` (a suffixed id such as 916m raises ValueError).
POLICY CONSEQUENCE. Policy B: the Linux work closes as 917 -> new regime applies; its next-steps reach the next briefing ONLY if authored as `decision` records, and closeout exits 1 until a capsule for 917 exists (probe: `check --session 917` -> "Missing authored session capsule for 917", rc=1). Policy A: Linux sessions 913, 914, 915 are < 916 and would run under the OLD regime (full auto-journal, legacy score, no capsule), which contradicts the DIRECTIVES text "all future session work"; the four thresholds would need changing to the first post-merge Linux number, or numbering must jump to >= 917.

## G6 Policy A vs the continuity records and tests (MEASURED, X1b/run-policyA-shape.out, run-T2-shape.out)
THEIRS2's 12 tracked records in JOURNAL/continuity/ are keyed session_id 913/914/915/916 and cite evidence paths JOURNAL/session-913.md .. session-916.md; its 12 tracked events are in JOURNAL/events/916/ with session_id '916', agent 'codex'.
Scratch copy shaped like Policy A's journal rename (Mac journals -> session-91Xm.md, a Linux JOURNAL/session-913.md present, records NOT re-keyed):
- `session-record.py check --session 913` -> {"ok": true, "legacy": false}: the LINUX session 913 closeout check is satisfied by the MAC's retrospective capsule (id s913-outcome-retrospective-s916), whose evidence path JOURNAL/session-913.md now resolves to the Linux journal. Silent misattribution, published by push-dashboard as `session_continuity`.
- check 914/915/916 -> ok:false "Recorded local evidence is now missing"; build-session-continuity -> 6 `missing_evidence` warnings (0 on the unrenamed tree).
- tests/test-session-workflow.py (part of `make test`): FAILED (failures=1, errors=2) — it opens JOURNAL/session-914.md and session-915.md by name and reads JOURNAL/session-913.md expecting the Mac text ("Analogy confidence: 87/100").
So Policy A is not a rename: it needs the 12 records and 12 events rewritten (file content AND, for events, directory name — build_report rejects an event whose session_id differs from its folder), which the contract forbids ("Never edit or delete stored records", docs/SESSION-CONTINUITY.md), plus edits to the test. Policy B: unrenamed tree gives 0 warnings, all five new Python tests pass on Linux (19+6+4+2+23 tests, X1b/run-python-tests-policyB-shape.out).

## G7 post-commit hook and the merge commit (MEASURED) — CORRECTS fleet-1 X1 F9
Hook (.githooks/post-commit, identical on BASE/OURS/THEIRS2; core.hooksPath=.githooks in both checkouts) computes `CHANGED="$(git diff-tree --no-commit-id --name-only -r HEAD)"`.
For a two-parent merge commit that command prints NOTHING: measured on both precedent merges (3e520c71e -> 0 lines, 8b0a50c80 -> 0 lines; with `-m` heartbeats.md is listed). So creating the merge commit — in the worktree or anywhere — does not enter the heartbeats branch: no extractor run, no sync, no publish. Fleet-1's "The merge commit WILL ... fire" is wrong for a true merge commit. The same holds for unit C's `merge -s ours` second merge commit.
It DOES fire on the first ORDINARY commit after it that touches heartbeats.md:
- in the WORKTREE: REPO_ROOT=/home/mischa/projects/.physproof-merge-s913 (`git rev-parse --show-toplevel`); runs that tree's extract-heartbeats.py and extract-heartbeat-signals.py (rewrites heartbeats.json — gitignored — and .heartbeat-signals.json — TRACKED, so the worktree goes dirty), then that tree's sync-heartbeats.sh, whose PROJECT_DIR is the script's own parent (it has NO git-common-dir redirect, unlike emit.sh). The worktree has no .env (measured) and this shell exports no PHYSPROOF_* variable (measured) -> log "SKIP missing-creds", exit 0, nothing sent. Side effect: because SKIP exits 0 the hook writes the hash to the worktree's .sync-heartbeats.last-hash (gitignored) as if synced. Harmless there.
  If the committing shell DOES export PHYSPROOF_DASH_URL and PHYSPROOF_SYNC_KEY, the same commit POSTs the worktree's heartbeats.json to ${DASH_URL}/api/heartbeats (KV key "heartbeats", whole-document replace).
- in the MAIN checkout (has .env with PHYSPROOF_DASH_URL and PHYSPROOF_SYNC_KEY; .sync-heartbeats.last-hash is from 2026-09-29): a fast-forward fires no post-commit hook; the first later commit touching heartbeats.md POSTs the full merged heartbeats.json (about 2.7 MB) to /api/heartbeats with the sync key, replacing what the Mac seat published. `make heartbeat` / emit-heartbeat.sh does the same immediately and synchronously (G8), before any commit.
Correct or harmful? Policy B: Mac labels 672..679 unchanged, main's two entries appended as 680/681 -> the live document gains two entries, nothing already public is relabelled; correct. Policy A: every already-published Mac heartbeat is relabelled (+2), while the tracked followup records keep `subject: {kind: heartbeat, id: '678'}` and `'679'` (heartbeat-678/679-publication-followup-s916.json) -> on the live reader those followups attach to different heartbeats than the ones they were written about. Harmful unless those records are rewritten too.

## G1-fix patches (MEASURED)
- X1b/patches/emit-no-archive-for-telemetry.patch — wraps the archive step in `if [ "$CHANNEL" != "metrics" ]`. `git apply --check -p1` OK on the merge worktree; bash -n OK; offline probe with the patched emitter (X1b/probe-emit.PATCHED.out): context/limits/inverter leave NO file, authored events archive exactly as before; tests/test-emission-identity.py 6/6 against the patched copy. This changes the Mac seat's design ("new events are archived") for one channel; the Mac's two already-archived metrics events (1 context, 1 vitals in events/916) stay untouched.
- X1b/patches/push-dashboard-rebuild-continuity.OPTIONAL.patch — see G9.
- X1b/patches/envcheck-workers-linux.on-CODEX-blobs.patch — fleet-1's worker-default patch regenerated against the CODEX blobs (see G11).

## G8 emit-heartbeat.sh (MEASURED by reading + test)
DELTA: the sync is no longer backgrounded. It runs sync-heartbeats.sh synchronously and exits 0 only if the output contains "heartbeats.json synced to dashboard ("; otherwise exit = sync's status, or 9 ("publication unconfirmed") when sync exited 0 without acknowledging (offline / missing creds / SKIP). The heartbeat is already written to heartbeats.md at that point and is retained. STRICTER reporting; no gate removed. The monotonic-label check (exit 7) is unchanged. Session in the date-line: `--session` flag, else digits of $PROJECT_DIR/.session-number (PROJECT_DIR = the script's own checkout; no common-dir redirect). Publish surface: POST ${DASH_URL}/api/heartbeats immediately on every `make heartbeat`, before any commit. tests/test-heartbeat-publication.py 4/4 on Linux. Linux-safe (no BSD idiom). TAKE-THEIRS.
Caller note: a wrapper that treated emit-heartbeat's exit code as "heartbeat written" now sees 9 when offline; re-running it would then hit exit 7 (label <= max). The script's own message says to retry `bash scripts/sync-heartbeats.sh` instead.

## G9 push-dashboard.sh / refresh-dashboard-metrics.sh (MEASURED by reading)
DELTA: refresh-dashboard-metrics.sh:39 adds `python3 scripts/build-session-continuity.py --output .session-continuity.json || exit $?`; push-dashboard.sh:1168-1185 loads `.session-continuity.json` (hard error if absent, schema_version != 1, or a required field missing) and adds payload key `session_continuity` -> worker routes.js:703 KV key "session-continuity", served at GET /api/session-continuity. Cumulative with fleet-1 F5 (`progress` -> KV "progress-observatory"). Destination and credentials unchanged: POST ${DASH_URL}/api/sync with X-Sync-Key from ./.env; POST /api/session per journal; GET /api/session/<latest> readback. Fail-closed on a malformed report. No git push, no rclone.
DEFECT (seat-independent): refresh-dashboard-metrics.sh is called ONLY from deploy-dashboard.sh:51. end-session.sh:1744 calls push-dashboard.sh directly and nothing in end-session.sh / superend-session.sh / session-loop.sh runs build-session-continuity.py (grep). `.session-continuity.json` is a TRACKED generated file (THEIRS2's copy: source_revision 89dc79c94, 12 events, sessions 913-916). So a close-out data sync from this seat publishes the Mac-generated report and omits the capsule the close-out gate just required; push-dashboard does not compare source_revision with HEAD. Same pattern as `.progress-observatory.json` (fleet-1 F5). Optional patch rebuilds the continuity report at the top of push-dashboard.sh (source-only, set -e): `git apply --check` OK, bash -n OK. NOT run end-to-end (push-dashboard publishes).
Verdict: TAKE-THEIRS; optional patch recommended.

## G10 briefing / journal scripts (MEASURED by reading + tests; gate comparison against BASE)
Owner instruction as recorded by the Mac seat, DIRECTIVES.md at THEIRS2: `[2026-10-04 s916, direct user instruction] “do all of this and ensure that all future session work carries this forward(Claude Fable will also be working)”`, followed by the seat's own list of "approved improvements", item 7: "Content diagnostics instead of length, bullet, or prediction quotas; documentation warnings never imply a stuck proof." The quoted sentence itself names no quota; what "all of this" covered is known to me only through the Mac seat's list (UNCHECKABLE from here).
- journal-quality.py: the numeric score is kept but relabelled `legacy_quantity_report_only`; `format_score` prints defects instead of N/100; `--threshold` is inert; `.journal-quality.json` is written only with the new `--record` flag (was: every single-file run); `--top` sorts by recency. NEW hard gate `--content-gate` (exit 1 on a `\(`-style template placeholder, an "Auto-generated: yes" / "Unreviewed automatic draft" marker, or an invalid plain-language gloss). `plg_check` with plg_lib unavailable now returns FAIL (was PASS): stricter.
  Removed advice: density (length), strategy bullets, calibration (predictions) — the three quota kinds the list names — AND two it does not name: `coverage` (the 13 required journal section headers) and `literature` (at least one citation). session_helpers.validate_journal likewise no longer reports MISSING sections ("optional sections do not create defects").
  Were they gates? No: at BASE validate_journal only printed, the 95-point floor was a console box plus a `stuck journal_quality` emit, never an exit code. No fail-closed gate was removed; closeout is now stricter where it blocks (end-session.sh:118 `continuity-check --phase close` exits 1 on those defects or, for >= 916, a missing capsule). What is lost is the standing report that a journal lacks a Literature or Sorry-status section.
- retrospective.py: `journal_score` only for sessions < 916; new keys journal_diagnostics, journal_measurement, journal_quality_sample_count, journal_quality_role. Consumer check: dashboard client-app.js:3387 filters `typeof s.journal_score === 'number'`; no script in the merged tree parses the old "Journal quality: N/100" line.
- generate-auto-journal.py: for >= 916 writes a short "Unreviewed automatic draft" with create-only open (never overwrites an authored journal) — which the content gate then rejects until an author replaces it. Fail-closed by construction.
- extract-carryforward.py: parser rewrite (fences, heading levels, excludes "Previous predictions"); prints authored decisions first; skips journals >= 916; `--min-chars` default 15 -> 1. compose-briefing.py still calls it with `--last 20 --top 24` (both flags still accepted). Session regex `session-(\d+)\.md$` ignores m-suffixed journals (already true at BASE for 905m).
- compose-briefing.py: one new block (static contract text + `session-record.py check --session N` instruction), carry-forward block retitled. No gate.
- emission-schema.py: validates explicit identity fields; unknown event type with a bad identity now returns invalid (was always valid). Used advisory-only by emit.sh. Stricter.
OURS-side callers: OURS changed 5 scripts since BASE (_ledger_lists.py, axiom-stratification.py, detect-allsets-quantification.py, llm-narrative-synthesis.py, verify-docs-read.py); none of the 17 unit files. The only cross-call is llm-narrative-synthesis.py:954 `emit.sh stuck llm_narrative "<msg>" 2` — positional form unchanged, non-empty message. No semantic conflict found.
Tests on Linux (scratch, THEIRS2 shape): test-session-continuity 19, test-emission-identity 6, test-heartbeat-publication 4, test-continuity-staging 2, test-session-workflow 23 — all OK. The three node tests (session-continuity-api.mjs, -rendering.js, -browser.js) NOT run (dashboard unit).

## G11 envcheck.sh / CODEX recommendation re-validated (MEASURED)
`git diff bcf4c0c76 39e63df19 -- scripts/envcheck.sh tests/envcheck-wrapper-regression.sh .gitignore` is empty; `git diff b5dbc9c23 39e63df19` on the same three paths is empty too, so THEIRS2's blobs are still exactly the parents of CODEX's. CODEX adds only: python `Popen(start_new_session=True)` detach, `.envcheck.log`, 7 more checks, one `.gitignore` line (`.envcheck.log`). DELTA added no caller of envcheck and no reference to `.envcheck.log`.
Re-run on Linux (fake lake only): CODEX pair 37 checks passed; THEIRS2 pair 30 checks passed. Fleet-1 C2 stands unchanged, preconditions met.
Fleet-1 X1-A4 (Linux default 8 workers): its patch still passes `git apply --check` on the worktree (THEIRS2 blobs). It does NOT apply with git to the CODEX blobs (context moved); X1b/patches/envcheck-workers-linux.on-CODEX-blobs.patch is the same change regenerated on them (37/37 checks after patching, bash -n OK). Use exactly one of the two, depending on whether C2 ran first.

## G12 backup-offsite.sh and docs/DISASTER-RECOVERY.md (MEASURED by reading; no backup run)
Not touched by DELTA; fleet-1 F1 confirmed line by line on THEIRS2: backup-offsite.sh:44-53 — with no PHYSPROOF_BACKUP_PLANS_DIR and no $PROJECT_DIR/.claude/plans, PLANS_FILES defaults to ~/.claude/projects/-home-mischa-projects-PhysProof/backup-plans.list; preflight_light:75-80 returns 1 when it is missing; light_backup calls preflight before any rclone (line 114) under `set -euo pipefail`. On this machine (ls): the manifest is absent, PhysProof/.claude/plans is absent, ~/.claude/plans holds 4 files (cylindrical-merged-verified.lean, cylindrical-skeleton-condensed.lean, cylindrical-skeleton-final.lean, secuirity-and-perfomance-audit-precious-wave.md) plus .git. So --light, --full and --auto exit 1 before copying anything. Fleet-1 D's inference is CORRECT.
Triggers here: `physproof-backup.timer` is live (last ran Sun 2026-10-04 10:18 MDT, next Mon 2026-10-05 00:10 MDT) with ExecStart `bash /home/mischa/projects/PhysProof/scripts/backup-offsite.sh --auto`; end-session.sh `timeout 180 bash scripts/backup-offsite.sh --light` (non-blocking, prints FAILED and emits `error`).
Other behaviour changes once it runs: destinations become memory/-home-mischa-projects-PhysProof and plans/-home-mischa-projects-PhysProof (the old flat memory/ and plans/ stop being updated); sync -> copy (nothing is deleted remotely); the script no longer commits the memory/plans git repos.
MINIMAL HANDLING (no repo edit; keeps the gate fail-closed): create the manifest the script asks for, outside the repo:
  ~/.claude/projects/-home-mischa-projects-PhysProof/backup-plans.list  — one relative filename per line, chosen by the owner from the 4 above.
It serves both the timer and end-session. Alternative: a systemd drop-in `Environment=PHYSPROOF_BACKUP_PLANS_DIR=%h/.claude/plans` restores "copy the whole directory" for the timer only; end-session would still fail unless the variable is also exported in the session shell.
docs/DISASTER-RECOVERY.md (THEIRS2 lines 9-13): "On `/Users/m/projects/PhysProof-alpha`, `git remote -v` identifies both `origin` and `sourcehut` as `git@git.sr.ht:~thisness-us/PhysProof-alpha` ... The Zima/Proxmox homelab is decommissioned; it is not a recovery target." and line 56: "Historical Linux automation used `physproof-backup.timer`." On THIS machine `origin` is `git@forgejo:mischa/PhysProof.git` (git remote get-url) and the timer is active, so both statements are false as descriptions of the Linux seat. The doc scopes itself to "this Mac", so it is seat-specific rather than wrong, but after the merge it is the only DR doc on Linux. Whether the Forgejo host is really gone is UNCHECKABLE here (no network test made).

## Fleet-1 X1 verdicts re-checked against THEIRS2
| X1 item | status at THEIRS2 |
|---|---|
| F1 backup-offsite fails closed here | CONFIRMED (same blob; G12) |
| F2 envcheck stricter; 1 worker default | CONFIRMED (same blob; G11) |
| F5 push-dashboard/refresh/progress | CONFIRMED; DELTA adds `session_continuity` and one more refresh step (G9) |
| F6 session-vitals, F7 axiom-dependency-matrix, F8 deploy-dashboard, build-progress-observatory | CONFIRMED (same blobs) |
| F9 sync-heartbeats change | CONFIRMED (same blob). Its publish-surface NOTE is CORRECTED: the merge commit itself does not trigger the hook (G7) |
| F10 CODEX envcheck | CONFIRMED (G11) |
| F3 detect-allsets, F4 Makefile | outside this unit (Makefile: DELTA adds 8 more test lines) |

## Per-file verdict (BASE..THEIRS2)
| file | changed in | Linux-safe | gates | verdict |
|---|---|---|---|---|
| scripts/emit.sh | DELTA | yes (python replaces `date -d`) | new exit 1 on archive failure | TAKE-THEIRS + REQUIRED patch emit-no-archive-for-telemetry.patch; merge-time emits need explicit identity (G2, G3) |
| scripts/emit-heartbeat.sh | DELTA | yes | stricter (exit 9 unconfirmed) | TAKE-THEIRS |
| scripts/emission-schema.py | DELTA | yes | stricter | TAKE-THEIRS |
| scripts/compose-briefing.py | DELTA | yes | none | TAKE-THEIRS |
| scripts/journal-quality.py | DELTA | yes | new hard content gate; two unnamed advisories dropped | TAKE-THEIRS; owner note (G10) |
| scripts/retrospective.py | DELTA | yes | n/a | TAKE-THEIRS; 916 threshold is policy-dependent (G5) |
| scripts/generate-auto-journal.py | DELTA | yes | create-only draft | TAKE-THEIRS; 916 threshold (G5) |
| scripts/extract-carryforward.py | DELTA | yes (py>=3.9; here 3.14) | n/a | TAKE-THEIRS; 916 threshold (G5) |
| scripts/push-dashboard.sh | T1 + DELTA | yes | fail-closed on bad report; publishes stale report at close-out | TAKE-THEIRS + optional patch (G9) |
| scripts/refresh-dashboard-metrics.sh | T1 + DELTA | yes | `|| exit $?` each step | TAKE-THEIRS |
| scripts/sync-heartbeats.sh | T1 | yes | stricter | TAKE-THEIRS |
| scripts/deploy-dashboard.sh | T1 | yes | stricter (fleet-1 F8) | TAKE-THEIRS |
| scripts/envcheck.sh | T1 | yes | stricter | take CODEX blob (C2) + workers patch (G11) |
| scripts/backup-offsite.sh | T1 | yes, but exits 1 here until the manifest exists | fail-closed | TAKE-THEIRS + manifest outside the repo (G12) |
| scripts/session-vitals.py | T1 | yes | stricter | TAKE-THEIRS |
| scripts/axiom-dependency-matrix.py | T1 | yes | n/a | TAKE-THEIRS |
| scripts/build-progress-observatory.py | T1 (new) | yes | reports stale, not error | TAKE-THEIRS |

## UNCHECKABLE
- What the live site currently serves at /api/heartbeats and /api/session-continuity (this unit was not granted HTTP GETs).
- What the owner actually approved under "do all of this" (only the Mac seat's list is in the tree).
- End-to-end push-dashboard / deploy / backup behaviour (publishing; forbidden).
- envcheck wall-time at 1 worker on this machine (replay forbidden).
- Whether the Forgejo/homelab remote is really decommissioned.
- The three node continuity tests (not run in this unit).
