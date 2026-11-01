# Completeness critic, round two (scratch clone, 2026-10-31)

PROBLEMS (fix before landing)

1. Makefile:637 still runs `scripts/tests/test_atlas_legacy_retention.py`, which the deploy package deleted. Once the deletion lands, `make test-dashboard` and `make test` fail at that line. The Makefile edit must ship in the same commit as the deletion.

2. `make test-dashboard` is already red at the integration head, so new tests placed after the failure never run. `tests/validation-report-test.mjs` fails on 0b3834b76 (at the ClassicalTeleportationBound assertion) and on 712fecd3b (at "Reviewed derivation trail"). It fails the same way on the combined clone; round 2 did not cause it. The packages proposed adding their tests just before `@echo "Dashboard tests green"`, which is after the failing line, so make would never reach them. `make test` calls test-dashboard at line 558, so none of the new `make test` lines run either. The merged list below puts the offline tests ahead of the failure. The `make test` additions stay unreachable until the owner fixes validation-report-test (and `test-unified-validation.py` at line 582, reported red since 559612853). Until then, "make is green" cannot be the landing check; run the tests one by one, as I did.

3. Merged Makefile changes (exact lines):
   - test-dashboard: replace `\t@python3 scripts/tests/test_atlas_legacy_retention.py` (line 637) with these six lines, so they run before the red test:
     ```
     	@node tests/dashboard-etag-revalidation.mjs
     	@node tests/dashboard-write-guards.mjs
     	@node tests/dashboard-api-headers.mjs
     	@node tests/heartbeats-post-cap.mjs
     	@python3 tests/push-dashboard-doc-cuts.py
     	@python3 tests/push-sync-key-stdin.py
     ```
   - test-dashboard: after `\t@node tests/atlas-state.mjs` add `\t@node tests/atlas-gloss-terms.mjs`.
   - test-dashboard: after `\t@node tests/heartbeat-loading.mjs` add `\t@node tests/spa-client-regressions.mjs`.
     All eight test-dashboard additions are offline, bind no ports and take about 1.8 s together (measured).
   - test: after `\t@python3 tests/deploy-browser-gate.py` add `\t@python3 tests/deploy-smoke-teardown.py` (about 7 s, stub wrangler and curl, no port).
   - test: after `\t@node tests/svg-style-isolation.js` add `\t@node tests/spa-header-browser.mjs`, then `\t@node tests/spa-a11y-browser.mjs` (puppeteer with request interception, no port; about 2 s and 4 s).
   - test: after `\t@python3 tests/push-dashboard-prerequisites.py` add `\t@python3 tests/push-dashboard-journals.py` (loopback only, about 12 s).
   - test: after `\t@node tests/session-continuity-browser.js` add `\t@node tests/dashboard-worker-memos.mjs`. It needs the dist that step builds.
   - Optional (deploy package): move `@python3 tests/test-deploy-ordering-guard.py` (line 584) above line 582 or into test-dashboard, because it sits after a red test.
   - Nothing to remove for `tests/paper-feature.mjs` or `tests/data-pipeline-smoke.sh`; neither was in the Makefile.

4. Bookkeeping the integrator must do, because the clone has no git writes:
   - `git tag -a archive/physproof-studio 2d86159fa` before deleting the studio. That commit holds the final tree 9de251a25; the existing tag v1.0-studio holds an older tree.
   - Stage 141 deletions: 132 studio files, `dashboard/src/api/data.js`, `atlas/data/gloss.gen.js`, `dashboard/src/data/universe.json`, `html/paper-feature.js`, `scripts/atlas-gloss-gen.mjs`, `scripts/atlas_legacy_retention.py`, `scripts/tests/test_atlas_legacy_retention.py`, `tests/data-pipeline-smoke.sh` and `tests/paper-feature.mjs`.
   - `git add` 14 untracked files: `dashboard/src/lib/http.js` plus 13 tests (atlas-gloss-terms, dashboard-api-headers, dashboard-etag-revalidation, dashboard-worker-memos, dashboard-write-guards, deploy-smoke-teardown, heartbeats-post-cap, push-dashboard-doc-cuts, push-dashboard-journals, push-sync-key-stdin, spa-a11y-browser, spa-client-regressions, spa-header-browser).
   - `lib/http.js` must land with or before `index.js`, `routes.js` and `api/atlas.js`, which all import it. The docs also assume every package lands. Land all six packages as one set.

5. Edits outside a package's listed ownership. All are consistent; confirm them:
   - client deleted `tests/paper-feature.mjs` (it imported the deleted module);
   - cleanup edited `tests/glossary-generation.mjs` (import and loop only);
   - hygiene raised the README cut in `push-dashboard.sh` from 50,000 to 100,000;
   - docs edited `dashboard/src/atlas/README.md`, which nobody owned.

   No file was edited by two packages. The interfaces between packages all check out: http.js exports used by deploy; the push-dashboard.sh cap read by the worker's test; the session 404 body used by hygiene's identity probe; the JSON shape of `/api/session/:id` used by the client's gallery fetch; the README cut stated in the docs.

6. Not verified end to end; the integrator's runs are the first real check:
   - `tests/dashboard-smoke.js` has a new identity probe and starts wrangler with `--var SYNC_KEY`. It was validated only through extracted functions.
   - `glossary-tooltips-pages.mjs`.
   - The changes to `deploy-dashboard.sh` (port probe, third ordering check, Layer 4 readback). They were exercised only in stubbed harnesses, plus one read-only live readback (verified, 16 assets).

7. A one-line fix worth landing with this set: `Papers/heritable-whole/README.md:34` tells readers to run `node tests/paper-feature.mjs`, which is now deleted. Nobody owns that file.

UNADDRESSED

Not taken by any round-2 package:
- **atlas-02, high, the report's "Fix first #1"**: Argon still counts `status >= 4` as a sorry at `dashboard/src/argon/app.js:660`. STATUS values 4 to 14 run from VACUOUS through OTHER. It also treats `status === 3` (SORRY_TAINTED) as a headline. The live /argon still shows about 99.7% of declarations as sorrys. This is the most visible defect left and needs a small follow-up package.
- **atlas-01 and perf-02 (Atlas budget)**: fixed at the head by 60c551d1f (1 MiB). The ledger's "open" is stale. Still open from those findings: the report's bytes-per-declaration gate and the v3 manifest (atlas-04).
- **29 other open ledger items** were blocked by the 10-25 reservation, which has since landed (62bf12582). No package took them: worker-04, 06, 07, 12; dsrc-14; atlas-04, 09, 10; deploy-03 to 08, 11 to 13; vfresh-06, 07; perf-05, 11; a11y-11; tests-03. worker-05/perf-06, tests-08, atlas-14 and dsrc-13 are deliberately left alone per the report.
- **Open owner calls**: a paged archive for `/api/heartbeats`; the 24 unused theme tokens; NOTICE.md:33 (Scrollama) and :68-69 (provenance of the removed flag image); OPERATIONS.md:63 and :115; DIRECTIVES.md:336 and session-loop.sh:271 ("full journal push").

Items in the package files left undone:
- **worker-02, sessions half**: every 5 s lite poll still reads the ~2.3 MB sessions blob. The propagation race the worker cites is real but lasts only as long as KV propagation. The finding's suggested alternative (fold the count into last-activity) was not evaluated. The reason partly holds; it needs an owner decision.
- **perf-07, /api/intelligence**: the reason holds; the overlay forces a parse and the ETag would have to cover two keys. References and narratives are still fetched on every SPA visit, but now come back as 304s.
- **The ~3 ms hash per request on /api/decl-index**: documented. Removing it needs a decl-index-meta key in `deploy-dashboard.sh`. The deploy package owned that script this round, but the change was never coordinated. Minor.
- **worker-09, rest**: `api/atlas.js` keeps its lossy `hashString`. The deploy package edited that file and could have switched it; switching changes the ETag once. The `satellite-chrome`/`render-md` esc helpers have no owner. Minor; the reason holds.
- **spa-core-04**: `renderJournalHeaderVitals` is kept because `tests/session-vitals-ui.mjs` pins it; the reason holds. Orphans this round created, all harmless: `dashboard/src/assets/claim-icons.js` (now imported by nothing, not bundled); the TIMELINE markers at `validate-dashboard-js.js:232-233`; vm stubs in four tests and scripts; stale comments in `base.js:60`, `components.js:265` and `banddot.js`; the dead `#atlas-glosspop` selector at `glossary-tooltips.js:71`.
- **dsrc-03**: the 8 duplicate report shells in `shell.js` remain; the finding marks this optional, so the reason holds. The Worker routes `/api/fun100` through `/api/building800`, `/api/statement-audit` and `/api/telescope` now have no SPA consumer.
- **a11y-05**: two labels under the All lens (dimmed by `base.js` opacity) and theme.js tokens used elsewhere still fall below 4.5:1. Those files had no owner, so the reason holds. The `.event-type` override in `design-system.js` copies theme.js values and will drift; the clean fix is the theme.js change, after which the override can go.
- **a11y-08 side effect**: the page heading's accessible name is now "PhysProof alffa video". Accepted, because moving the control is tied to the header layout. The reason holds.
- **a11y-09**: no replacement announcement for metric changes; an owner call. Holds.
- **atlas-08**: about 16.3 MB of v1 keys stay in production KV, unread. Deleting them is Mischa's call. v1 PATL decoding stays because a test fixture depends on it. Holds.
- **deploy-10**: the duplicate hash curl is kept on purpose. Holds.
- **Seen by deploy but not fixed**: in `deploy-dashboard.sh`, `LATEST_SESSION` dies under pipefail when JOURNAL is empty. One-line fix: `|| true`.
- **tests-09, rest**: other browser tests keep fixed ports (no owner). `dashboard-smoke.js` still uses 8787, but a collision now fails loudly. Holds.
- **Hygiene follow-ups**:
  - `superend-session.sh` reports a journal-upload failure as a freshness failure and does not retry.
  - `compute-universe-metrics.py:947` and `sync-annotations.py:166` still put the sync key in argv; the new test lists them as known holdouts.
  - `generate-research-report.py` times out at 30 s, before curl's new 60 s `--max-time`.
  - `scripts/smoke-session-svg.py:684` still says 4 MiB.
- **Docs**: the guide is 99,280 of its 100,000-character cut. Once the doc-cut test is wired in, the next addition of about 720 characters turns test-dashboard red.

VISIBLE CHANGES (consolidated, for Mischa)

Visitors:
- **Artwork Gallery works.** All five entry points show the artworks: 204 heartbeat artworks today, plus session artwork. A session or journal opens on its own artwork, including journals older than the last 30, fetched once on demand. The gallery works fully from the keyboard: focus moves inside, Tab stays inside, Escape returns focus to the button that opened it.
- **Header extras.** The Strachey "···" quote closes on a click elsewhere or on Escape. The Wheeler quote toggles its video correctly after header or footer refreshes. The alffa mark, the Strachey "···" and the Wheeler quote can be reached with Tab and opened with Enter or Space.
- **Escape and focus.** Escape closes one layer at a time, including the palette over a modal, and focus stays in the modal left open. Keyboard focus survives the 5 s data refreshes, back/forward and resizes, and an open phone "more" stats panel stays open.
- **Screen readers.** The stats row is no longer re-announced on every refresh. Cmd-K results are read as you arrow through them. Explore and the phone sheet are labelled groups of links, not a menu. The page heading's accessible name now ends "alffa video".
- **Contrast.** The footer attribution and the Analytics/Privacy links are darker. The feed separator and the phone list counts are no longer faded. Some event-type label colours shift, and all reach 4.5:1 under the default lens.
- **Document modals.** CLAUDE.md, README and Claude.Nature show "Could not load X…" on failure and retry when reopened.
- **Lighter SPA.** 3,119,310 → 2,280,172 B raw (−26.9%); gzip-9 945,647 → 649,256 (−31.3%); brotli about −34%. This comes from removing the hidden 191 KB JPEG, the slimmed palette glossary, 99 dead declarations and the inactive paper promotion.
- **Full README.** After the next sync, Explore > Docs > README shows the whole file (67,837 characters). Today it is cut at 50,000, mid-table.
- **/atlas.** The Atlas's own glossary popover is gone; terms open the shared reader, which is what visitors already saw. If `/glossary-tooltips.js` fails to load, terms now open nothing. /atlas HTML is 1,026 B smaller; the Atlas client goes from 272,142 to 249,490 B.

Public API changes:
- `/api/data/*` and `/api/atlas/manifest` (v1) now return 404.
- `/api/paper` HTML now carries CSP and X-Frame-Options, so cross-origin framing is blocked. Rendering is identical across all 470 documents.
- JSON errors are sent as `application/json`. The four plain-text 413s now return `{"error":"Request too large"}`.
- `/api/state`, heartbeats, lessons, references, narratives and decl-index answer 304 to a matching If-None-Match.
  - The ETag values change once at deploy.
  - For 5 minutes after each sync or activity write, `/api/state` tags carry a settling mark.
  - An open Live tab gets a 304 for heartbeats instead of about 1 MB a minute.

Operators:
- Heartbeats POST cap is now 16 MiB, with a warning past 85%.
- Journal uploads are incremental: after the first push, about 1 POST instead of 65. A failed chunk, or a newest journal the dashboard does not serve, now exits 1. superend then shows a misleading freshness message.
- `push-reports.sh` and `push-annotations.sh` exit 1 when the push fails. `push-diagrams.sh` prints "✗ N of M diagrams were not uploaded" and exits 1. The sync key is no longer in argv, there are 60 s timeouts, and reports over 128 KiB now upload.
- `make deploy`:
  - the smoke port (8788) must be free;
  - a wrangler that dies mid-test fails the smoke;
  - a failed `/argon.js` fetch prints a FAIL line;
  - there are three ordering checks;
  - Layer 4 adds an Atlas readback (about 10 s, retried once on exit 3);
  - the 16.3 MB v1 Atlas is no longer re-uploaded;
  - wrangler is always killed on exit.
- The local smoke runner passes `--config` and confirms it is talking to its own server.
- The repo loses the studio prototype (132 files, 1.48 MB) and `universe.json` (now gitignored). The build now fails if an Atlas term has no shared glossary definition.
- Worker bundle: 18,994,758 → 18,563,462 B (gzip-9: 6,145,616 → 5,905,869).

VERIFICATION (re-run by me on the combined clone)

- `git status` and `git diff` of all 192 entries. My runs left the clone's status unchanged; dist was untouched (still 15:40).
- The 29 proposed test-dashboard steps, one by one: 28 pass. `validation-report-test.mjs` fails identically on the HEAD exports at 0b3834b76 and 712fecd3b.
- Related tests from `make test`, all passing:
  - header-stats-regression (the C1 failure the worker saw was transient), session-vitals-ui, import-overlay-regression;
  - the progress, roadmap and session-continuity rendering and API tests, sync-universe-metrics;
  - glossary-generation, glossary-tooltips;
  - dashboard-browser-selection, search-index-upload, test-repository-maintenance;
  - push-dashboard-prerequisites, push-dashboard-journals (9 OK);
  - test-deploy-ordering-guard, deploy-atlas-freshness, deploy-browser-gate, deploy-smoke-teardown (9 OK);
  - spa-header-browser, spa-a11y-browser, svg-style-isolation;
  - dashboard-freshness-check (59 OK in 103 s);
  - atlas-render on the v2 fixture (62/64; the 2 soft checks predate this round).
- A Worker bundle built from the whole clone (esbuild stages 1-2 only, written under agents/critic). `dashboard-worker-memos.mjs` passes on it.
- Route snapshot against `routes-base.json`: 190 routes, 14 changed, 4 time-stamped. The 14 are exactly the union of the package claims:
  - the 7 SPA shells at 2,280,172 B, the client's own figure;
  - `/api/data/` gone;
  - references and narratives: cache header only, same sha256;
  - `/api/session/`: content type only;
  - `/argon.js` 37 B smaller;
  - `/atlas` and `/atlas/` at 105,935 B.

  Status codes and cache headers are unchanged elsewhere. `ppPaperFeatureIsActive` no longer appears in the bundle, so the worker's note about a minifier rename is moot.
- Grep for references to removed files and names: only the expected leftovers listed above.
- Confirmed by reading the code that the Argon bug is still present and the Atlas budget is already raised at the head.
- Not run, per the rules: `dashboard-smoke.js`, `glossary-tooltips-pages.mjs`, anything on ports 8787, 8788 or 18936, any deploy. I did not re-plant mutants; that rests on the package and reviewer logs.
- Evidence: `scratch:round2/agents/critic/` holds `td.tsv`, `compare-tree.txt`, `routes-tree.json`, `freshness.log`, `atlas-render.log`, `vrt-head.log`, `vrt-0b38.log` and `tree.bundle.js`.
