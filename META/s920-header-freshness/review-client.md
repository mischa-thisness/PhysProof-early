# Adversarial review — client area (s920 header freshness)

Reviewer run, 2026-10-06 ~22:00-22:15 local. Read-only on every owned file; this file is
the only edit. Design: `DESIGN.md` §2.4 L2, §2.5 W1-W2, §2.6 C1-C13, R9 interim; C10, C14,
W3 out of scope. Orchestrator decisions applied (W1 enforced only with
`expected_git_hash`, `force: true` bypasses).

## What was checked

- Full `git diff` of client-app.js, progress.js, roadmap.js, routes.js, deploy-dashboard.sh
  and the four modified tests, plus the new `tests/heartbeats-summary.mjs`, against the design.
- `dashboard/src/index.js`: no diff (C14 reverted). No W3 remnant (`heartbeatsSummary`,
  `syncMeta` client reads, `/api/state` additions, `last-activity` bump): none found.
- Shipped JS strings syntax-checked with `vm.Script` (CLIENT_APP_JS, PROGRESS_JS, ROADMAP_JS:
  OK). The shipped C5 regex is `/^(?:session[_-]?)?0*(\d+)$/i` (template escaping correct).
  No new backticks or `${` in the template; `\\n` only in the formula code string (existing
  pattern); apostrophes as `&apos;`.
- Interfaces consumed: `sorry_db.publish` (P5), `plg_summary` (P4), `census_current` and
  `census_generated` (R2), `rigor_suite.inputs`: all forwarded by push-dashboard.sh
  (:1046-1047, :1326, :1476-1477, :1007). Helper regenerates the stores the C4 modal
  prose says it does (refresh-dashboard-metrics.sh :34-129).
- R9 wording checked against update-sorry.py (`--blocked-by` on an open entry sets
  `blocked`), reclassify-unblocked.py (status never changed) and _sorry_stats.py (`ready`
  counts status open|ready): accurate.
- Concurrent edit noticed: client-app.js was rewritten at 22:06:46 by another process with
  an unrelated `/openai-math` nav entry and stickbug link (2 hunks, not in the design). The
  working-tree diff of this owned file now carries that work too; a commit by pathspec
  sweeps it in.

## Validation re-run (reviewer)

| Command | Result |
|---|---|
| `node tests/header-stats-regression.mjs` | rc 0 (21 PASS), before and after the 22:06 concurrent edit |
| `node tests/progress-rendering.js` | rc 0 |
| `node tests/roadmap-rendering.js` | rc 0 |
| `node tests/sync-universe-metrics.mjs` | rc 0 (8 PASS) |
| `node tests/heartbeats-summary.mjs` | rc 0 (9 cases) |
| `progress-api.mjs`, `roadmap-api.mjs`, `session-continuity-api.mjs`, `session-continuity-rendering.js`, `import-overlay-regression.js` | all rc 0 |
| `python3 tests/deploy-browser-gate.py` / `bash tests/deploy-atlas-freshness.sh` / `python3 tests/push-dashboard-prerequisites.py` | rc 0 / rc 0 / rc 0 |
| `bash -n scripts/deploy-dashboard.sh` | rc 0 |
| sandbox bundle (`node esbuild.config.mjs` in scratchpad `sandbox-client-review-build-1`) + `node scripts/validate-dashboard-js.js dashboard/dist/index.js` | build rc 0; "All pre-deploy validation checks passed" |
| `node tests/dashboard-smoke.js` (same sandbox, wrangler dev :8787) | rc 0, "All hard assertions passed (1 soft warning)"; port 8787 free afterwards |
| Layer 5 block extracted, stub checker exit 0/1/2/3/7/missing | PROD_OK true / false / false / false / false / false; argv as designed |
| jsonobj predicate on `{}`, `{"a":1}`, `[]`, `[1]`, junk, `null` | 1, 0, 1, 1, 1, 1 |
| No real-tree file written by any test run | `find -newermt` after each run: empty |

Sandboxes are plain copies (`cp -a`; scratchpad /tmp is tmpfs, so `--reflink=always`
fails cross-device). The build sandbox wrote only its own copies.

## Mutation run (reviewer's own mutants, scratchpad `review-mutate.py`)

29 of 33 mutants caught (C1 chip-only, C2 retry in catch / empty / re-arm, C3 reltime pass,
live dot, amber band, C4 band on telemetry, C5 no cap, C5 unescaped regex, C6 ii old guard,
C7 loadedSync / soft clears / no unverified label, C8 intel-only / payload-only / no fetch
repaint, C9, C11, C13, W1 incoming match / force / always-enforce / history fallback, W2 `>=`,
empty-blob overlay, sync ignores intel, POST no summary). Survivors are findings 3 and 4
below. Two mutants were invalid and are not counted (C6 iii `else if` was a syntax error;
first W1 write-order mutant wrote after the CAS).

## Findings

1. **major (PLAUSIBLE, other seat): Layer 5 fails every deploy on a seat whose `cp` is not GNU.**
   `scripts/dashboard-freshness/sandbox.py:57` and `:117` call `cp -a --reflink=...`, a GNU-only
   option. BSD `cp` (the macOS seat's default) rejects it, so `SandboxError` leads to exit 2.
   Then `scripts/deploy-dashboard.sh:1007-1008` sets PROD_OK=false and every `make deploy` there
   exits 2. superend-session.sh:937 re-runs the whole deploy up to `MAX_RETRIES=2` more times.
   Layer 5's wiring is correct per design (fail closed). The defect is portability in the
   checker area, and it shows up through this gate. UNCHECKED: whether the Mac has GNU
   coreutils as `cp`.
2. **minor: `tests/heartbeats-summary.mjs` gates nothing.** It is not in the Makefile `test:`
   target (next to `@node tests/sync-universe-metrics.mjs`, Makefile:534). The implementer
   flagged this; the Makefile owner must add `@node tests/heartbeats-summary.mjs`.
3. **minor (test coverage): three required client branches are untested.** Their mutants
   survive every suite:
   - C6 (i) `poLoad(true)` in the heavyStale branch (client-app.js:21811);
   - C3 `updateRelativeTimes()` in the lite early return (client-app.js:21938);
   - C2 boot `requestIdleCallback(..., { timeout: 1500 })` (client-app.js:22938).
4. **minor (test coverage): the L2 deploy changes are untested in the suite.** Mutants that
   remove Layer 5, let exit 3 pass, let a missing checker pass, or downgrade
   `/api/intelligence:jsonobj` to `json` (deploy-dashboard.sh:892, :905-908, :996-1019) all
   pass `deploy-browser-gate.py` and `deploy-atlas-freshness.sh`. The stub-checker harness the
   implementer used lives only in scratchpad.
5. **minor (PLAUSIBLE): the W2 overlay orders by `generated`, which is extraction time, not
   content.**
   - routes.js:606 (and client `ppHeartbeatsSummary`, client-app.js:16479) prefer the summary
     with the newer `generated`. sync-heartbeats.sh re-extracts heartbeats.json (generated = now)
     before every POST.
   - So a POST from a stale checkout overrides a fuller summary in the header pill. This needs
     a heartbeats.md-touching commit in a linked worktree (shared `.githooks`, `.env` symlinked
     to main's, design §2.5 W1) or on a seat that is behind.
   - Before W2 that rolled back only the heartbeats frame; now the pill follows. This is
     design-level, since W2 specifies "generated is newer". A guard would be to overlay only
     when `count` is not lower.
6. **minor: false comment.** routes.js:859-862 says the sync's heartbeats-summary write makes
   "GET /api/intelligence and /api/state agree with /api/heartbeats". /api/state carries no
   heartbeats summary now that W3 is out.
7. **minor (display fails open): a missing sync reads "fresh".** In the last-sync report,
   with no sync stamp `minutesStale` defaults to 0 (client-app.js:5199). The "Last data sync"
   glance then reads "fresh" in red (client-app.js:5224). Its sub should say "never synced".
   The old Staleness glance had the same default.
8. **minor (cost): a Layer 5 failure now costs a superend two extra full deploys.** Layer 5
   adds STALE/INCONCLUSIVE outcomes to deploy exit 2. superend's `retry_cmd "deploy"` then
   repeats the whole deploy (bundle, wrangler deploy, push, full tier), about 3x the time for
   a stale-stat verdict. The design checked only loop_publish's handling. Not a correctness
   defect.

No blocker found. Everything else in the area matches the design, and the C1-C13, R9,
W1, W2 and L2 items are implemented as the implementer reported. Interfaces are honoured.
