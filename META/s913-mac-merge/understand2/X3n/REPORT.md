# X3n — Mac test suite at THEIRS2 (39e63df19), run on Linux

Scratch: `$U/tree` = `git archive 39e63df19` (full), made its OWN git repo (`git init` + one commit) so no git call can climb into the merge worktree; `$U/tmp` = TMPDIR, also its own (lakefile-less) git repo. node_modules symlinked from the main checkout. Runner: `run-hermetic.sh`; outputs `runs/*.out`, summary `hermetic-runs.txt`.

## F1 (MEASURED) Inventory BASE..THEIRS2
`git diff --name-status 93871365e 39e63df19 -- tests`: 20 files (16 A, 4 M). DELTA (bcf4c0c76..39e63df19): 8 A + push-dashboard-prerequisites.py M (+24: new test_session_continuity_requires_a_complete_report_before_sync; +1 command 'build-session-continuity.py'). OURS changed no test (`git diff 93871365e main -- tests` empty). tests/envcheck-wrapper-regression.sh is ALREADY on Mac main (A in BASE..THEIRS2), 30 checks; the CODEX branch carries a larger version (fleet-1 C: 37).
THEIRS2 Makefile `test:` (lines 507-548) adds 8 DELTA lines 537-544: test-session-continuity.py, test-emission-identity.py, test-heartbeat-publication.py, test-continuity-staging.py, test-session-workflow.py, session-continuity-api.mjs, session-continuity-rendering.js, session-continuity-browser.js. Worktree Makefile = THEIRS2 + OURS' one line (`@python3 scripts/_ledger_lists.py --self-test`, after signature-registry) — `git diff 39e63df19 -- Makefile` in the worktree shows only that hunk.

## F2 (MEASURED) 17 non-browser Mac tests: all rc=0 on Linux, each <= 1.0 s
See hermetic-runs.txt. deploy-browser-gate, dashboard-browser-selection (9 checks), test-backup-offsite, session-vitals-regression, envcheck-wrapper-regression (30 checks), push-dashboard-prerequisites, progress-api, progress-rendering, test-progress-observatory, test-session-continuity, test-emission-identity, test-heartbeat-publication, test-continuity-staging, test-session-workflow, session-continuity-api, session-continuity-rendering, header-stats-regression.
After the run: scratch repo `git status` clean; main checkout untracked list unchanged.

## F3 (MEASURED by reading) emit.sh at THEIRS2 redirects out of ANY git worktree to the canonical checkout
scripts/emit.sh@39e63df19 lines 51-60: `COMMON_GIT_DIR=$(git -C "$PROJECT_DIR" rev-parse --git-common-dir ...)` ... `if [ -n "$CANONICAL_GIT_PARENT" ] && { [ -f "$CANONICAL_GIT_PARENT/lakefile.lean" ] ...; then PROJECT_DIR="$CANONICAL_GIT_PARENT"`. Consequence: any emit.sh executed from the merge worktree (/home/mischa/projects/.physproof-merge-s913) writes .emit-queue, JOURNAL/activity.log, JOURNAL/events/ into /home/mischa/projects/PhysProof and reads ITS .env (live credentials). Also: tests/test-emission-identity.py copies emit.sh into a tempfile dir; if TMPDIR points inside a PhysProof checkout/worktree the copy resolves to that checkout (curl is stubbed, but the archive/queue writes would land in the real tree). With default TMPDIR=/tmp (not a git repo) it is hermetic. Never set TMPDIR inside a checkout when running make test.

## F4 (MEASURED) tests/session-continuity-browser.js — wired into `make test` (Makefile:544) — FAILS on Linux as written; passes with the standard launch flags
Line 53 @39e63df19: `const launch = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox'] };` (same line as progress-browser.js:33 flagged by fleet-1 X3 F5; missing --disable-dev-shm-usage --disable-gpu --use-gl=swiftshader, docs/DASHBOARD-GUIDE.md).
- As written, 2 runs (runs/browser-asis-run1.out, run2.out): `TimeoutError: Navigation timeout of 30000 ms exceeded ... at main (tests/session-continuity-browser.js:90:16)`, then the process did NOT exit; killed by my `timeout 240` (rc=124) both times. So in `make test` this step fails AND hangs for at least 210 s after printing the error (whether it ever exits: not measured).
- With the one-line patch (patch-session-continuity-browser-launch-flags.patch): rc=0 in 3.4 s, "PASS session continuity browser: direct link, three coordinated collections, ...". Same defect class and same fix as precedent 3e520c71e (tests/import-overlay-regression.js).
- Verdict: Linux-portability defect in the TEST, not in the dashboard code.
- What the test does (read in full): runs `node esbuild.config.mjs` in dashboard/ (writes dashboard/dist/, gitignored, and regenerates dashboard/src/atlas/data/gloss.gen.js via scripts/atlas-gloss-gen.mjs), spawns `wrangler dev --port 18791` (local miniflare; override CONTINUITY_TEST_PORT), real headless Chrome with request interception: every non-localhost request is aborted or stubbed, every /api/* answered from fixtures. Reads tracked .session-continuity.json, JOURNAL/session-913.md..915.md, heartbeats.md (via scripts/extract-heartbeats.py --json), PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean (expects the text `stones_theorem_unconditional`). Writes PNGs to /tmp/physproof-session-continuity (override CONTINUITY_SCREENSHOT_DIR) and dashboard/.wrangler/. I ran it with WRANGLER_SEND_METRICS=false, XDG_CONFIG_HOME + WRANGLER_LOG_PATH redirected into the unit dir.
- Artefact (mine, not the test's): with TMPDIR set to the long unit-dir path Chrome fails to launch at all ("Failed to launch the browser process!", launch-probe.js cases B/C/D, with either flag set); with default TMPDIR it launches (case A). So the browser runs used /tmp for Chrome's throwaway profile (auto-removed) — the one place I wrote outside the unit dir.

## F5 (MEASURED) OURS tests that reference Mac-changed scripts
25 Mac-changed scripts (mac-changed-code.txt). `git grep -l -F -f` their basenames in main:tests -> 10 files (ours-tests-touching-mac-scripts.txt). In `make test`: deploy-atlas-freshness.sh, end-session-deploy-notice.sh, end-session-proof-delta.sh, push-dashboard-prerequisites.py, session-vitals-regression.py (covered by the full run, F6). NOT in make test:
- tests/emit-flush-selftest.sh (copies scripts/emit.sh, stub curl): rc=0, 19 ok, "all cases pass" against THEIRS2's rewritten emit.sh.
- tests/sourcehut-sync-selftest.sh (sed-extracts from end-session.sh / superend-session.sh): rc=0, 121 ok.
- tests/test-briefing-composition.py: NOT RUN — runs the real scripts/compose-briefing.py, which Popens scripts/emit.sh in the background (compose-briefing.py:376-391) and runs llm-narrative-synthesis.py (`claude -p`, network, token spend), and writes .session-briefing.md into the project root. Not hermetic.
- tests/dashboard-smoke.js, tests/dashboard-mobile-audit.js: not run (wrangler :8787 + full bundle; deploy-pipeline tests; fleet-1 X3 F5 found smoke's flags compliant).

## F6 (MEASURED) Full `make test` on a copy of the MERGE WORKTREE (merged scratch), lake/lean/curl replaced by logging stubs
Merged scratch = rsync of /home/mischa/projects/.physproof-merge-s913 (minus .lake, .git, META/s913-mac-merge), own git repo, node_modules symlinked, browser patch applied. The four conflicted files were substituted two ways.
- no heartbeats.json (fresh-worktree state): rc=2 after 1.1 s at Makefile:509 `check-doc-freshness.py --self-test` -> "heartbeats-stale: assertion failed. findings=0" (same fresh-worktree artefact fleet-1 X3 F4 found; heartbeats.json is gitignored). Fix: `python3 scripts/extract-heartbeats.py` (writes only heartbeats.json).
- Variant T (4 conflicted files := THEIRS2 blobs): rc=0, 13.7 s, "Test umbrella green (gate, lifecycle and release-planning checks)". Output make-test-merged-variantT.out. OURS' extra step `_ledger_lists.py --self-test` passes in the merged tree.
- Variant O (4 conflicted files := OURS blobs): rc=2 at Makefile:545 (session-continuity-browser.js): `AssertionError ... did not match /yesterday/i ... actual: 'No heartbeat is linked to this selection ...'` (test line 115). Cause: the test needs, in heartbeats.md, the Mac heartbeat tagged session 915 (number 678 at THEIRS2, "The count can stay still") joined to the immutable record JOURNAL/continuity/heartbeat-678-publication-followup-s916.json (`subject: {kind: heartbeat, id: '678'}`). Everything before that step passed. Output make-test-merged-variantO.out.
- Stubs: fakebin/CALLS.log was never created in any run => `make test` invokes neither lake, nor lean, nor curl from PATH (tests that need curl install their own stub). No .emit-queue, no JOURNAL/activity.log change, no JOURNAL/events change in the scratch tree => no step runs the real emit.sh against the tree.
- Tracked files modified by `make test`: ONLY .honesty-self-test.json (git status after each run). Ignored/untracked writes: heartbeats.json (precondition), dashboard/dist/, dashboard/.wrangler/, PNGs in $CONTINUITY_SCREENSHOT_DIR (default /tmp/physproof-session-continuity).
- No stray wrangler/workerd process after any run (pgrep).

## F7 (MEASURED) The DELTA tests hardcode the Mac line's session numbers and journals — policy (A) breaks them
Hardcoded inputs: tests/test-session-workflow.py reads `JOURNAL/session-913.md` (lines 110,119,125,131,135,187 incl. the literal 'Analogy confidence: 87/100'), `session-914.md` (37), `session-915.md` (42); tests/session-continuity-browser.js reads JOURNAL/session-913..915.md (22-23), `report.sessions['914']` (19), heartbeats filtered to sessions 913/914/915 (21).
Simulation in the merged scratch (variant T), journals session-913..916.* renamed to session-91Xm.*: test-session-workflow.py rc=1, "Ran 23 tests ... FAILED (errors=8)"; session-continuity-browser.js rc=1 `ENOENT ... JOURNAL/session-913.md`; the other six DELTA tests still pass (policyA-journal-rename-runs.txt, runs-policyA-journal-rename/).
INFERRED: if under (A) the Linux seat later writes its OWN JOURNAL/session-913.md, the files exist again but the content assertions (87/100 gloss, carry-forward phrases in 914/915, 'Date correction' on heartbeat 678) are about the Mac's texts and will fail or pass by accident.
Probe: scripts/_session_continuity.py accepts session_id '913m' (SAFE_ID regex line 16; add_record + check_session OK), so (A) is not rejected by the backend; but line 336 `legacy=session_id.isdigit() and int(session_id)<916` means an m-suffixed pre-916 session without a capsule is not treated as legacy (INFERRED from the line, not exercised).
Under policy (B) none of this arises: the journals, heartbeat 678 and the records keep their names, and variant T is the measured result.

## F8 (MEASURED) CODEX envcheck test matrix (envcheck-matrix.txt)
- test@CODEX + script@CODEX: rc=0, "37 checks passed".
- test@CODEX + script@THEIRS2: rc=1, "FAIL: async replay did not complete".
- test@THEIRS2 + script@CODEX: rc=0, 30 checks. test@THEIRS2 + script@THEIRS2: rc=0, 30 checks.
THEIRS2 has not touched either file since the CODEX merge base b5dbc9c23 (`git diff b5dbc9c23 39e63df19 -- scripts/envcheck.sh tests/envcheck-wrapper-regression.sh` empty), so bringing CODEX in moves both together; never take CODEX's test without CODEX's scripts/envcheck.sh (18dee3a11).

## RESULTS TABLE (Linux, THEIRS2 scratch unless noted)
| test | status vs BASE | in make test | ran | rc | s | verdict |
|---|---|---|---|---|---|---|
| tests/deploy-browser-gate.py | new | yes | yes | 0 | 0.2 | PASS |
| tests/dashboard-browser-selection.js | new | yes | yes | 0 | 0.9 | PASS (9 checks; no browser) |
| tests/test-backup-offsite.py | new | yes | yes | 0 | 0.9 | PASS (local rclone backend) |
| tests/session-vitals-regression.py | mod | yes | yes | 0 | 0.1 | PASS |
| tests/envcheck-wrapper-regression.sh | new | yes | yes | 0 | 1.0 | PASS (30 checks; CODEX version 37, F8) |
| tests/push-dashboard-prerequisites.py | mod (+DELTA) | yes | yes | 0 | 0.1 | PASS |
| tests/progress-api.mjs | new | yes | yes | 0 | 0.0 | PASS |
| tests/progress-rendering.js | new | yes | yes | 0 | 0.0 | PASS |
| tests/test-progress-observatory.py | new | yes | yes | 0 | 0.2 | PASS |
| tests/header-stats-regression.mjs | mod | yes | yes | 0 | 0.1 | PASS |
| tests/test-session-continuity.py | DELTA new | yes | yes | 0 | 0.3 | PASS |
| tests/test-emission-identity.py | DELTA new | yes | yes | 0 | 0.4 | PASS (hermetic only if TMPDIR is outside any PhysProof checkout, F3) |
| tests/test-heartbeat-publication.py | DELTA new | yes | yes | 0 | 0.7 | PASS |
| tests/test-continuity-staging.py | DELTA new | yes | yes | 0 | 0.1 | PASS |
| tests/test-session-workflow.py | DELTA new | yes | yes | 0 | 0.4 | PASS; policy (A) rename -> 8 errors (F7) |
| tests/session-continuity-api.mjs | DELTA new | yes | yes | 0 | 0.1 | PASS |
| tests/session-continuity-rendering.js | DELTA new | yes | yes | 0 | 0.0 | PASS |
| tests/session-continuity-browser.js | DELTA new | YES (Makefile:544) | yes | as written: 124 (30 s nav timeout, then hang, x2); patched: 0 | 240 / 3.4 | FAIL on Linux as written = test portability defect; PASS with patch |
| tests/progress-browser.js | new | no | NO | - | - | not hermetic (live GET of /api/atlas, wrangler :18789, needs .decl-index.json); same flag defect, patch supplied, unverified |
| tests/dashboard-smoke.js | mod | no (deploy Layer 3) | NO | - | - | needs bundle + wrangler :8787; flags compliant (fleet-1) |
| OURS tests/emit-flush-selftest.sh vs THEIRS2 emit.sh | unchanged | no | yes | 0 | 0.3 | PASS (19 ok) |
| OURS tests/sourcehut-sync-selftest.sh vs THEIRS2 end-session.sh | unchanged | no | yes | 0 | 1.6 | PASS (121 ok) |
| OURS tests/test-briefing-composition.py | unchanged | no | NO | - | - | not hermetic: background emit.sh + `claude -p` |
| `make test` merged scratch, variant T + patch | - | - | yes | 0 | 13.7 | GREEN |
| `make test` merged scratch, variant O + patch | - | - | yes | 2 | 11.5 | RED at browser test (Mac heartbeat 678/session 915 absent) |
| `make test` merged scratch, no heartbeats.json | - | - | yes | 2 | 1.1 | RED at check-doc-freshness (fresh-worktree artefact) |

## FINAL COMMAND LIST (post-merge, from /home/mischa/projects/.physproof-merge-s913, after conflicts are resolved)
1. `git apply META/s913-mac-merge/understand2/X3n/patch-linux-launch-flags-both.patch`  [WRITES TRACKED: tests/session-continuity-browser.js, tests/progress-browser.js — part of the merge resolution; `git apply --check` passes against the worktree today]
2. `ln -s /home/mischa/projects/PhysProof/tests/node_modules tests/node_modules`  [untracked symlink, NOT ignored (pattern has trailing slash) — never `git add -A`]
3. `python3 scripts/extract-heartbeats.py`  [writes gitignored heartbeats.json only; needs heartbeats.md resolved]
4. `ss -ltn | grep -E ':18791\b'` must print nothing (wrangler port of the browser test).
5. `env -u PHYSPROOF_DASH_URL -u PHYSPROOF_SYNC_KEY -u TMPDIR WRANGLER_SEND_METRICS=false make test`  [WRITES TRACKED: .honesty-self-test.json; ignored: dashboard/dist, dashboard/.wrangler; /tmp PNGs. No lake, no curl, no emit. Starts local wrangler dev + headless Chrome twice. Expect rc=0 in ~15 s, last line "Test umbrella green (gate, lifecycle and release-planning checks)".]
6. `bash tests/emit-flush-selftest.sh && bash tests/sourcehut-sync-selftest.sh`  [temp dirs only; expect "all cases pass" / "all checks pass"]
7. Only if CODEX is brought in: `bash tests/envcheck-wrapper-regression.sh` expect "37 checks passed" (30 without CODEX).
8. `git status --short` -> decide .honesty-self-test.json (commit regenerated, or `git checkout` it) and remove the tests/node_modules symlink before any broad add.
DO NOT RUN in this phase: tests/test-briefing-composition.py (emits to the live feed via the canonical checkout's .env, spends claude tokens), tests/progress-browser.js (live site GET), tests/dashboard-smoke.js --url ..., anything from a shell whose TMPDIR is inside a checkout.

Cleanup: scratch trees tree/, merged/, tmp/, xdg/ deleted at the end (they held nested .git dirs); outputs, patches and runners kept.
DONE.
