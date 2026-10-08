# Implementation log — client area (s920 header freshness)

Owner files: `dashboard/src/html/client-app.js`, `dashboard/src/html/progress.js`,
`dashboard/src/html/roadmap.js`, `dashboard/src/api/routes.js`, `dashboard/src/index.js`
(C14 revert only), `scripts/deploy-dashboard.sh` (L2 only), `tests/header-stats-regression.mjs`,
`tests/progress-rendering.js`, `tests/roadmap-rendering.js`, `tests/sync-universe-metrics.mjs`,
`tests/heartbeats-summary.mjs` (new, W2).
Design: `DESIGN.md` §2.5 W1-W2, §2.6 C1-C13, §2.4 L2, R9 interim. Out of scope: C10, C14, W3.
Orchestrator decisions: W1 enforced only when the body carries `expected_git_hash`;
`force: true` bypasses.

This run (second implementation run) resumes a stopped run that left unverified edits in the
working tree and no log. Every entry below says what was kept, fixed or removed from that run.

## C14 — REVERTED (out of scope)

- File: `dashboard/src/index.js`. The stopped run had changed the SPA shell
  `stale-while-revalidate=3600` to `300` with a comment. Reverted by hand to the HEAD text.
- Validation: `git diff --stat -- dashboard/src/index.js` → empty (no diff against HEAD).

## C6 — DONE (progress.js + client-app.js heavyStale)

- (i) `client-app.js` fetchData heavyStale branch: `poLoad(true)` beside `loadIntelData(true)`
  (kept from the stopped run; re-read in context, it sits inside `if (heavyStale)`).
- (ii) `progress.js` poLoad: refetch when `phase === 'failed'` (kept).
- (iii) `progress.js` renderProgressSummary: "source changed since this review" (+ "N commits since
  review" from `methodology.review_lag_commits`) and "review status unknown". FIXED: the stopped run
  chained it as `else if` after the panel-status suffix, so a `partial` dividends panel hid the
  review lag; it is now an independent clause. Producer fields checked in
  `scripts/build-progress-observatory.py:445-459,632-633` (live store: stale, 65).
- Tests added to `tests/progress-rendering.js`: lag (63 / 1 / null), partial + lag, unavailable,
  available, failed-load retry on the next `initProgressView`, no refetch after recovery.
- Validation: `node tests/progress-rendering.js` → PASS, exit 0.
  Mutants (sandbox copy, scratchpad `sandbox-client-1`): HEAD progress.js → fails "stale review
  with its commit lag"; old poLoad guard → fails "a stats redraw after a failure refetches".

## C7 — DONE (roadmap.js)

- Kept from the stopped run (re-read): `PP_ROADMAP.loadedSync` captured when the fetch STARTS
  (so a sync landing mid-fetch still triggers a reload); `initRoadmapView` soft-reloads when
  `appData.lastSync !== loadedSync`; a soft failure keeps both previous copies (only the Refresh
  button's hard reload clears unreadable records) and the records receipt says the refresh
  failed; `unverified` in `RM_LABELS`, tally order and CSS with its own tooltip; an unrecognised
  status with records available no longer says "records are not available"; the text receipt
  names the tree the latest data sync published (`sorry_db.publish.git_hash_full`, else
  `state.git_hash`; dirty flag from P5) and says "the same sync" only when the stamps match.
- FIXED: removed the unused `softError` field the stopped run had declared.
- Tests added to `tests/roadmap-rendering.js`: unverified badge/label/tally/CSS, unrecognised
  status title, published-tree receipt (same sync, later sync, invalid hash), soft reload on a
  new sync, failed soft reload keeps copies and discloses, no retry until next sync, hard
  refresh still clears.
- Validation: `node tests/roadmap-rendering.js` → PASS, exit 0. Mutants: HEAD roadmap.js →
  fails "unverified keeps its own status"; soft-reload line deleted → fails "a new sync triggers
  one soft reload of both reports" (0 !== 2).

## W2 — DONE (routes.js), W3 — REMOVED (out of scope)

- Kept from the stopped run (re-read): `heartbeatsSummaryFrom` (same rule as push-dashboard.sh
  :1276-1281, count defaults to the entry count, svg_count counts non-blank svg); POST
  /api/heartbeats parses once and writes the small `heartbeats-summary` key beside the verbatim
  body (unparseable body: stored as before, no summary); /api/sync writes the key from
  `intelligence.heartbeats_summary`, else derived from `body.heartbeats`; GET /api/intelligence
  overlays the key only when its `generated` is strictly newer (never writes KV; `{}` stays `{}`;
  malformed key ignored).
- REMOVED (W3 is out of scope): the stopped run had added `heartbeatsSummary` and `syncMeta` to
  both the lite and full GET /api/state bodies, a `last-activity` bump in POST /api/heartbeats
  (justified only by W3's ETag), and the client reads of `appData.heartbeatsSummary` /
  `appData.syncMeta` (fetchData, ppHeartbeatsSummary, last-activity modal).
- New test `tests/heartbeats-summary.mjs` (9 cases: auth, write + shape, count fallback,
  unparseable body, overlay newer / older / equal / absent, empty blob, malformed key, /api/sync
  writes).
- Validation: `node tests/heartbeats-summary.mjs` → 9 PASS, exit 0. Mutants: HEAD routes.js →
  fails at the first summary assertion; overlay condition forced `true` → fails "an older key
  does not override newer intel" (4 !== 5).
- NOT WIRED: `tests/heartbeats-summary.mjs` is not yet in the Makefile `test:` umbrella
  (Makefile is not in this area's ownership). Needed line: `@node tests/heartbeats-summary.mjs`
  next to `@node tests/sync-universe-metrics.mjs`.

## W1 — DONE (routes.js, per orchestrator decision)

- Kept from the stopped run (re-read): CAS before any write, enforced only when
  `typeof body.expected_git_hash === "string"` and `body.force !== true`; stored revision from
  KV `sync-meta`, falling back to the newest `history` row before the first sync-meta exists;
  409 `{code: "revision_conflict", live_git_hash, expected_git_hash, git_hash}` when neither the
  expected nor the incoming hash names the stored revision (exact, or a >= 7-hex-digit prefix
  either way, since seats abbreviate differently); `sync-meta = {git_hash, synced_at, nonce}`
  written beside `last-sync`; one `syncedAt` stamp shared by state, last-sync, sync-meta, roadmap,
  briefing meta and the history row. Pusher side checked: push-dashboard.sh:1594 sends
  `expected_git_hash` only when the live revision is non-empty.
- Tests appended to `tests/sync-universe-metrics.mjs` (in `make test`): first sync, nonce +
  single stamp, expected == stored, stale expected → 409 with no key changed, force, re-push of
  the stored revision, old pusher without the field, abbreviation rules (extension matches,
  7-digit prefix matches, 6-digit prefix does not), history fallback.
- Validation: `node tests/sync-universe-metrics.mjs` → 8 PASS, exit 0. Mutants: prefix floor
  lowered to 1 → fails "fewer than 7 digits never matches by prefix"; HEAD routes.js → fails
  (no sync-meta written).

## L2 — DONE (scripts/deploy-dashboard.sh)

- Layer 4: added `/api/intelligence`, `/api/progress`, `/api/roadmap`, `/api/session-continuity`
  and `/api/universe-metrics` to the probe list with a new `jsonobj` kind (HTTP 200 and a
  non-empty JSON object; `/api/intelligence` answers `{}` when its key was never written, which
  plain `json` would pass). Live GET of all five today: 200 and a non-empty object.
- Layer 5 (between `# BEGIN/END HEADER FRESHNESS GATE` markers, after Layer 4, before the
  verdict): `python3 scripts/check-dashboard-freshness.py --tier full --url https://$DOMAIN
  --root $PROJECT_DIR --json $PROJECT_DIR/.dashboard-freshness.json`; any non-zero exit (1, 2,
  3, other) or a missing checker sets `PROD_OK=false` (exit 2 at the verdict), each with its
  own message, per design §3.6 ("non-zero result sets PROD_OK=false").
- Validation: `bash -n scripts/deploy-dashboard.sh` → rc 0. Gate block extracted and run under
  `set -euo pipefail` with a stub checker (scratchpad `sandbox-client-deploy-1`): rc 0 → PROD_OK
  true; rc 1/2/3/7 → false; checker missing → false; argv passed as above. jsonobj predicate:
  `{}`→1, `{"a":1}`→0, `[]`→1, `[1]`→1, junk→1. Existing gates still green:
  `python3 tests/deploy-browser-gate.py` → 15 tests OK; `bash tests/deploy-atlas-freshness.sh`
  → both checks pass.
- The checker (`scripts/check-dashboard-freshness.py`, checker area) did not exist in the tree
  when this was written; the gate fails closed until it lands.

## C10 — RESTORED (out of scope)

- The stopped run had deleted the dead `syncHtml` / `bsColor` block in `renderHeader`. That is
  design item C10 (optional, out of scope), so the block is restored verbatim from HEAD. Only
  the C3 part stays: the live dot is drawn inside a `.pp-live-dot` holder via `ppLiveDotHtml`.

## Client items in client-app.js — DONE (kept, re-read, fixed where noted)

All re-read in context against the design and the verifier records (verify-core-counts LA-1..4,
V-sync-1..6, V2; verify-honesty-axioms F6, HB-5, PL-4/5, R5; verify-roadmap B3/B4).
- C1: `loadIntelData` success repaints the stats row through `ppRerenderStatsRow` (renderStats,
  then restores an open phone "more" panel and the focused pill); chip-only before the first
  state render. False comments corrected (loadIntelData, graph-view idle fetch, live-view warm,
  boot).
- C2: boot `requestIdleCallback` gets `{ timeout: 1500 }`; one retry 5 s after an empty or failed
  fetch, re-armed only by a success.
- C3: the ⧖ age is `<span data-reltime=ISO data-age-band>`, amber >= 30 min, red >= 360 min;
  `updateRelativeTimes` has a `[data-reltime]` pass and recomputes the nav live dot in place
  (`refreshLiveDot`, spinner started/stopped); the lite early return calls it.
- C4: the last-sync report bands on `lastSync` only; feed events and telemetry are separate
  glances; revision, dirty flag and seat from `state.git_hash` / `sorry_db.publish`; formula
  text says the worker stamps `synced_at`.
- C5: `session_start` targets (`session_N` / `N`) raise the odometer, capped at
  max(journal id, db.session) + 2.
- C8: `ppHeartbeatsSummary` = newer by `generated` of intel's summary (which carries the W2
  overlay) and the loaded heartbeats payload; `refreshHeartbeatsPill` re-renders the row only
  when the pill's `data-hb-key` differs. FIXED: removed the W3 candidate
  (`appData.heartbeatsSummary`) and the lite-tick call that only W3 fed; moved the
  `fetchHeartbeats` repaint before the panel callback so a throwing callback cannot skip it.
- C9: pill and modal read `intelData.plg_summary` (P4 shape) first; the in-browser mean is the
  labelled fallback; the modal's distribution says how many glosses this browser loaded.
- C11: rigor title and modal give `inputs.oldest_generated` / `newest_generated` and
  `inputs.stale_detectors.length` (fields checked in `scripts/rigor-summary.py:403-410`,
  forwarded at push-dashboard.sh:1004), not `relTime(generated)` labelled "updated".
- C12: strict-bound clause labelled "code-bundled dataset, not the Lean benchmark rows".
- C13: "(census stale)" with a tooltip when `trust_weighted.census_current === false`.
- R9 interim: blocked pill tooltip and modal (definition, significance, subtitle, hook,
  mission note, refs) say the mark is set by hand and carried forward, not re-derived; the
  false "reclassify-unblocked.py flips this sorry's status to ready" claim is gone (checked
  against update-sorry.py:120-121,160-171 and reclassify-unblocked.py, which edits only
  blocked_by).
- Tests: `tests/header-stats-regression.mjs` (stopped run's cases kept; C8 case rewritten
  without W3; new case: a successful `fetchHeartbeats` repaints the pill).
- Validation: `node tests/header-stats-regression.mjs` → 21 PASS, 0 FAIL. Mutation run
  (scratchpad `sandbox-client-1/mutate.py`, one mutant per item, each must turn its own case
  red): C1 chip-only → C1 x2 + C2 fail; C2 no retry → C2; C3 no reltime pass → C3; C5 no
  events → C5; C8 intel only → C8 x2; C9 ignore summary → C9; C11 old title → C11; C13 no
  tag → C13; C4 band on telemetry → C4. All nine mutants caught.

## Bundle, JS validator, smoke test, browser probe

- Bundle built the repo's way (`npm run build` = `node esbuild.config.mjs`) in a sandbox copy
  (scratchpad `sandbox-client-build-2`: `dashboard/` rsynced without node_modules/dist/.wrangler,
  node_modules symlinked, plus `scripts/atlas-gloss-gen.mjs`, `scripts/validate-dashboard-js.js`,
  `ROADMAP.md`, `tests/dashboard-smoke.js`), so the real tree's `dist/` and generated
  `gloss.gen.js` were not touched. Build OK (7,858,001 B worker).
- `node scripts/validate-dashboard-js.js dashboard/dist/index.js` (sandbox) → "All pre-deploy
  validation checks passed", exit 0 (source checks on shell.js and client-app.js, minify true,
  V8 syntax OK on 1,938,176 chars of client JS, no known bad patterns).
- `node tests/dashboard-smoke.js` (sandbox; starts wrangler dev on :8787, stops it) → "All hard
  assertions passed (1 soft warning)", exit 0. Port 8787 confirmed free afterwards.
- Browser probe (scratchpad `sandbox-client-build-2/tests/c1-probe.js`): the sandbox worker
  under wrangler dev, `/api/state` and `/api/intelligence` answered from live JSON captured by
  GET, intel delayed 3 s so state renders first, CPU throttled 6x, `plg_summary` and
  `census_current=false` injected into the intel copy (the live payload predates P4/R2).
  - HEAD build (control, `sandbox-client-build-head`): intel landed at 8.2 s; at 16.5 s the row
    still read "closed (tracked)", "7/7 the work", "18/22 empirical" (the C1 race reproduced).
  - New build: intel landed at 7.06 s and the same sample read "650→599.8 closed
    (trust-weighted) (census stale)", the work 0/7 (live intel), pillars 2/6, plain-lang from
    the published 583-gloss mean, rigor title with inputs age, the ⧖ data-reltime span and the
    live-dot holder; no page errors. PROBE PASS.

## Final validation (this run, all from the real tree unless noted)

- `node tests/header-stats-regression.mjs` rc 0 (21 PASS) · `node tests/progress-rendering.js`
  rc 0 · `node tests/roadmap-rendering.js` rc 0 · `node tests/sync-universe-metrics.mjs` rc 0
  (8 PASS) · `node tests/heartbeats-summary.mjs` rc 0 (9 cases) · regression neighbours
  `progress-api.mjs`, `roadmap-api.mjs`, `session-continuity-api.mjs`,
  `session-continuity-rendering.js`, `import-overlay-regression.js` all rc 0.
- `bash -n scripts/deploy-dashboard.sh` OK; `git diff -- dashboard/src/index.js` empty.
- Interface check with the checker area's harness:
  `node scripts/dashboard-freshness/render_header.mjs stats --variants all` over live-captured
  state + intel (+ a P4 `plg_summary`) renders 19/21/21 pills with `missing = []` in every variant.
- Open item for the Makefile owner: add `@node tests/heartbeats-summary.mjs` to `test:`.


## Fix pass (third run, after review-client.md)

Review findings addressed one at a time below. `dashboard/src/index.js` now carries a diff
from a concurrent, unrelated process (the `/openai-math` route and API, mtime 22:06:59);
it is not C14 and is left alone (SPA shell still `stale-while-revalidate=3600`).
`client-app.js` also carries that process's `/openai-math` nav hunks; kept untouched.

### Finding 5 (W2 overlay ordered by extraction time) — FIXED

- Files: `dashboard/src/api/routes.js` (new `heartbeatsSummaryNewer`: higher count wins,
  the `generated` stamp only breaks a tie; GET /api/intelligence overlays on it),
  `dashboard/src/html/client-app.js` (new `ppHbNewer`, same rule, used by
  `ppHeartbeatsSummary`). Heartbeats are append-only, so count is the content version.
- Finding 6 fixed in the same edit: the /api/sync comment no longer claims `/api/state`
  agreement (W3 is out); it says the overlay in GET /api/intelligence agrees with
  /api/heartbeats.
- Tests: `tests/heartbeats-summary.mjs` gains case "the overlay orders by count first and by
  the generated stamp only on a tie" (newer stamp + lower count keeps the blob; higher count
  with an older stamp overlays; equal counts newer stamp overlays; equal both keeps blob).
- Validation: `node tests/heartbeats-summary.mjs` → 10 PASS, rc 0.

### Finding 7 (a missing sync read "fresh") — FIXED

- File: `client-app.js` last-activity report. A missing stamp now reads "never synced", an
  unparseable one "unreadable sync stamp"; neither is banded (minutesStale is null, colour red).
- Test: `tests/header-stats-regression.mjs` "C4: with no data sync on record the report says
  "never synced", not "fresh"".

### Finding 1 (major, plausible: Layer 5 on a seat whose cp is not GNU) — MITIGATED in my file

- Root cause is outside this area: `scripts/dashboard-freshness/sandbox.py:57,117` call
  `cp -a --reflink=...` (GNU only). Not edited (checker area).
- `scripts/deploy-dashboard.sh` Layer 5 now probes `cp -a --reflink=auto` on a temp file
  first. If it fails and GNU cp is installed as `gcp` (Homebrew coreutils), the check runs with
  a temp `cp -> gcp` symlink first on PATH; otherwise it prints the cause (install coreutils)
  and runs the check unchanged. The verdict mapping is unchanged (any non-zero exit or a
  missing checker still sets PROD_OK=false); the temp dir is removed; a failed mktemp skips
  the probe instead of aborting under `set -e`.
- Still open for the checker owner: make `sandbox.py` portable (e.g. `cp -c` on Darwin, or a
  Python copy fallback when `cp --reflink` is rejected).
- Validation: `bash -n scripts/deploy-dashboard.sh` → rc 0.

### Findings 3 and 4 (untested branches) — FIXED (tests)

- `tests/header-stats-regression.mjs` (in `make test`) gains:
  - "C2: the boot idle callback ... timeout of at most 1.5 s" (runs the shipped boot block in a vm);
  - "C3: an idle lite poll keeps the header ages ticking" and "C6 (i): a lite poll that sees a
    new sync refetches the Progress report" (run the shipped `fetchData` in a vm with stubs);
  - "C8: a payload with a newer stamp but fewer heartbeats does not roll the pill back";
  - "L2: Layer 4 probes the header routes as non-empty JSON objects" (probe list + the jsonobj
    predicate on `{}`, `{"a":1}`, `[]`, `[1]`, junk, `null`);
  - "L2: Layer 5 sits after Layer 4 and before the verdict, and only exit 0 keeps the deploy
    verified" (extracts the block between its markers, runs it under bash with a stub checker:
    missing → false; 0 → true with the designed argv; 1/2/3/7 → false; a fake BSD cp plus a
    fake gcp → the check sees gcp as cp, verdict unchanged; fake BSD cp, no gcp → cause named,
    check still runs; probe dir always removed). Temp files only under os.tmpdir().
- Validation: `node tests/header-stats-regression.mjs` → 28 PASS, rc 0.
- Mutation run (sandbox copy `scratchpad/sandbox-client-fix-1`, script
  `scratchpad/mutate-client-fix.py`): 19/19 mutants caught (C6 i poLoad removed; C3 lite
  reltime removed; C2 no timeout / timeout 6000; F7 old default; F5 client stamp-only; F5
  worker stamp-only / tie ignores stamp; Layer 5 emptied / removed; exit 1, 3, 7 pass;
  missing checker passes; /api/intelligence:json; jsonobj accepts {}; shim not applied; probe
  dir leaked; --tier fidelity).

### Findings 2 and 8 — NOT IN THIS AREA

- 2: `Makefile` `test:` still needs `@node tests/heartbeats-summary.mjs` (next to
  `@node tests/sync-universe-metrics.mjs`). Makefile owner.
- 8: superend `retry_cmd "deploy"` reruns the whole deploy on any non-zero exit, including a
  Layer 5 STALE/INCONCLUSIVE. A retry does re-run the helper, so it is not pure waste; a cheaper
  policy would live in superend-session.sh. Not changed.

### Fix pass — final validation (real tree unless noted)

- `node tests/header-stats-regression.mjs` rc 0 (28 PASS) · `tests/progress-rendering.js` rc 0 ·
  `tests/roadmap-rendering.js` rc 0 · `tests/sync-universe-metrics.mjs` rc 0 (8 PASS) ·
  `tests/heartbeats-summary.mjs` rc 0 (10 cases) · neighbours `progress-api.mjs`,
  `roadmap-api.mjs`, `session-continuity-api.mjs`, `session-continuity-rendering.js`,
  `import-overlay-regression.js` all rc 0 · `python3 tests/deploy-browser-gate.py` rc 0 ·
  `bash tests/deploy-atlas-freshness.sh` rc 0 · `python3 tests/push-dashboard-prerequisites.py`
  rc 0 · `bash -n scripts/deploy-dashboard.sh` rc 0.
- Shipped strings parse (`vm.Script`): CLIENT_APP_JS 1,939,158 chars, PROGRESS_JS, ROADMAP_JS OK.
- Sandbox `scratchpad/sandbox-client-fix-build-1` (dashboard rsynced without node_modules/dist/
  .wrangler, node_modules symlinked, plus the build-time scripts, ROADMAP.md, the openai-math
  META inputs, tests/dashboard-smoke.js): `node esbuild.config.mjs` rc 0;
  `node scripts/validate-dashboard-js.js dashboard/dist/index.js` rc 0 ("All pre-deploy
  validation checks passed"); `node tests/dashboard-smoke.js` rc 0 ("All hard assertions passed
  (1 soft warning)"); port 8787 free afterwards, no sandbox wrangler left.
- Observed, not mine: a `make deploy` from the Codex openai-math session (PID 1170500, started
  22:20:44, log /tmp/openai-math-deploy.log) bundled the real working tree at 22:23:50, after
  this pass's client-app.js (22:19:56) and routes.js (22:20:13) edits, so it ships them along
  with every other area's uncommitted s920 edits. Its bash holds the pre-pass
  deploy-dashboard.sh inode (the edit replaced the file), so it runs the reviewed Layer 5
  without the cp probe; on this GNU seat that makes no difference.
