# Dashboard audit, 2026-10-31

Branch `claude/friendly-robinson-2ad4d3`, worktree
`.claude/worktrees/friendly-robinson-2ad4d3`, base `52e2b9550`. Seven signed
commits, `629e28b2e..` plus the evidence commit. Main has moved 184 commits since
the base, but it touched none of the files this branch changes, so it should
merge cleanly. Nothing was deployed and main was not touched. Registry tasks:
`claude-dashboard-audit-2026-10-31`, `claude-dashboard-cleanup-2026-10-31`,
`claude-dashboard-roundtrip-tmp-2026-10-31`.

## Verdict

The audit produced 141 findings. Adversarial verification confirmed 118, left 14
as plausible and rejected 9. This branch fixes 53 of them outright and 7 in
part, and keeps one target on purpose. That leaves 71 open: 55 sit in files
another task has reserved, and 16 are owner calls or deliberate leave-alones.
The live site works. The worst open problems are:

- one public page that shows wrong numbers (Argon);
- an Atlas budget that is nearly spent;
- two deploy-script safety bugs;
- the heartbeat feed nearing its POST cap.

All four sit in files reserved by the unintegrated `claude/updates-2026-10-25`
branch (`0b4056043`). Landing that branch first unblocks most of what is left.
The full ledger, with a disposition for each finding, is in
`META/claude-dashboard-audit-2026-10-31/findings-ledger.json`.

## What this branch changes

| Commit | What |
|---|---|
| `629e28b2e` | The validator V8-parses all four SPA inline scripts in-process and checks every `*_CSS` / `*_JS` export. `make test` is green again at header-stats L2. Ten dead modules and two duplicate font files are removed. Adds the 189-route snapshot harness. |
| `9de17582e` | A glossary term is linked once per reading scope (article, aside, named section, disclosure, dialog, log, main) and never inside a control. `/live` drops from 1,505 term buttons to 751, `/yang-mills` from 1,447 to 119. Closed panels link each term once. |
| `c2f55fa02` | 177 dead CSS rules, 13 keyframes and 32 unused tokens are removed. All style modules use `String.raw`. 17 unopenable dialog shells and the unused Scrollama CDN script are gone. Accessibility: the desktop Claude.Nature chip no longer covers the wordmark, touch targets reach 44px, header pills show a focus ring, and the closed annotation panel leaves the tab order. |
| `3c47ce9a5` | The Atlas manifest returns 304 for Cloudflare's weak ETags. The Atlas fetch preloads carry `crossorigin`, so they are no longer fetched twice. renderMd escapes links once and closes a latent nested image-link attribute breakout. |
| `d8b8d56ca` | New `make test-dashboard` target: 22 offline checks, also run by `make test`. New Atlas budget agreement test. `atlas-check` and `dashboard-yaml-lint` can now fail. PAGE-ERR in the smoke test is hard. The ungated `npm run deploy` is removed, along with 13 stray probe and test files. |
| `0dc37182f` | The dashboard docs are re-derived from the code. The guide is 96,487 characters, under the 100,000-character sync cut that truncates the live `/api/doc` copy today. |

What a visitor will notice:

- On desktop, the Claude.Nature chip is gone from the wordmark. Claude.Nature is still in Explore > Docs.
- Phone and tablet controls are 44px tall, and the header is 8px taller.
- Far fewer dotted glossary underlines appear.
- Keyboard focus rings show on the extra header pills.

Every page is lighter: the SPA by 35,472 B, the Atlas by 1,961 B, 84 pages in all.

## Evidence

All of it is in `META/claude-dashboard-audit-2026-10-31/`.

- **Route snapshots.** 189 routes compared: baseline, round 1 and final. Baseline to final: 85 routes change. Of those, 84 pages shrink and the glossary script grows 1,433 B. Status, content type and cache headers are unchanged on every route.
- **Bundle size.** The Worker bundle goes from 19,110,339 B to 18,992,304 B (gzip-9: 6,214,228 B to 6,142,931 B).
- **Smoke test.** `node tests/dashboard-smoke.js` on the final build: all assertions pass, with no warnings.
- **Other checks.** `make test-dashboard` and the validator are green. `glossary-tooltips`, `glossary-tooltips-pages`, `header-stats-regression`, `svg-style-isolation`, `deploy-browser-gate.py` and `dashboard-yaml-lint` all pass.
- **Mutation tests.** Every new guard was checked with a mutant: the glossary hidden-part rule and the handoff, the renderMd quote guard (both too loose and too strict), the budget agreement test and the round-trip filter.
- **Failures that predate this branch.** These fail the same way on the baseline:
  - `unified-validation-render` (`review and observation limits visible`);
  - `test-unified-validation.py` (15 assertions, since `559612853`);
  - `glossary-generation` (stale generated `glossary.js`);
  - the glossary coverage gate (190 hard findings, before and after);
  - `emission-compliance-record-guard.sh`.

## Fix first (still open)

1. **Argon shows 99.7% of declarations as open sorrys** (reserved `argon/app.js:623`). It tests `status >= 4`, but statuses 4 to 10 run from VACUOUS through KERNEL_PURE. Count only SORRY_OPEN, SORRY_PERMANENT and SORRY_TAINTED, using the STATUS and KIND enums from `atlas/data/format.js`.
2. **The Atlas budget is nearly spent** (decision 1 below). The live bin is 783,598 B gzip against a hard 786,432 B. A breach aborts the whole deploy in preflight, as it did on 2026-10-23.
3. **The deploy script can publish half a deploy** (reserved `deploy-dashboard.sh`).
   - The second ordering check runs after `atlas:manifest:v2` is written.
   - A failed `/argon.js` fetch exits under `set -e` with no FAIL line and leaves wrangler dev running.
4. **Heartbeats reach the 4 MiB POST cap in about 5 to 8 weeks** (reserved `routes.js:670`). The payload is at 79.4% of the cap and grows 15 to 24 KB a day.
5. **No 304s outside the Atlas** (reserved `routes.js:365, :703, :725`). Move `etagMatches` into a shared module. For `/api/state`, add a sysmetrics timestamp to the ETag first. `client-app.js:15556` fetches heartbeats with `cache:'no-store'` every 60 s, about 1 MB a minute on an open Live tab.
6. **Two SPA features are broken** (reserved `client-app.js`).
   - The Artwork Gallery reads `svg_art`, but the data carries `svg`.
   - `renderHeader` re-adds its document listeners on every run (12 grow to 54 after 20 navigations).
7. **Dead weight in every SPA load** (reserved `client-app.js`): a CSS-hidden 191 KB base64 JPEG, the full 719 KB glossary index, and 79 unreachable declarations. Keep `base.js` `.hyper-flag { display:none }` until the image is removed.

## Decisions for Mischa

1. **Atlas budget.** Recommend raising it to 1 MiB now, defined once in `scripts/atlas_format.py`. The four copies are in the builder, graph-audit, deploy and `test_atlas_compression.py`; the new agreement test checks three of them. Then gate on bytes per declaration. About 37.5 KB more is recoverable losslessly with a v3 manifest.
2. **Heartbeats.** Recommend approving a 16 MiB cap (invisible to visitors) and an 85% warning in `sync-heartbeats.sh`. Separately, decide whether `/api/heartbeats` serves only recent entries plus a paged archive.
3. **The Claude.Nature chip.** I hid it on desktop. It covered "PhysP", took 60 to 68% of clicks on the title, and had 1.03 to 1.67:1 contrast in light mode. It was added deliberately on 2026-10-14 (`023989c06`). Recommend keeping it hidden. If you want it visible, the better form is a line under the title.
4. **`dashboard/.planning/physproof-studio`** (132 files, 1.48 MB, a Rust/Leptos prototype that nothing builds). Recommend deleting it, tagged first.
5. **`dashboard/src/data/universe.json`** (487 KB; nothing reads it). Recommend deleting it and adding it to `.gitignore`.
6. **The Atlas's own glossary popover** (22 KB, 7.8% of the Atlas bundle; the shared reader supersedes it). Recommend trimming its 10 unused ids, then removing it.
7. **The v1 Atlas.** Recommend retiring `/api/atlas/manifest` and the 16.3 MB v1 re-upload that runs on every deploy.
8. **Header pills.** Recommend keeping the full desktop set, per your June revert (`141cf9653`), unless "clean and simple" was meant to reverse it.
9. **Small calls.**
   - 24 theme tokens DESIGN.md names as vocabulary but nothing uses.
   - Two unused curated exports in `bundled-data.js`.
   - The unbuilt planted-stale freshness drill. Its target stays as an admission.

## Follow-ups for other owners

- `NOTICE.md:33` still lists Scrollama 3.2.0 (reserved by `claude-rc2-version-docs-b`).
- `client-app.js` still holds dead modal loaders (`loadFun100`…`loadBuilding800`, the effort branch) and an "all 39 modals" comment.
- `OPERATIONS.md:63` says 11 primary event types (the guide has 13). Line 115 lists removed modals.
- `scripts/push-dashboard.sh:669` cuts synced docs at 100,000 characters with no guard. A size test belongs in `test-dashboard`.
- `tests/dashboard-smoke.js` and `tests/data-pipeline-smoke.sh` start `wrangler dev` without `--config`.
- `make test` still builds, rewrites tracked files and binds fixed ports (tests-03, tests-09). This is the largest remaining test redesign.

## Deliberately left alone

- PDFs and the ZIP stay bundled in the Worker; `index.js` says so on purpose.
- The s920 freshness design (`DIRECTIVES.md:407-419`).
- Caching sync payloads: three of the six routes are written outside sync.
- Refactors with no defect (tests-08, atlas-14, dsrc-13).
- The ~430 CSS declarations that never win. Removing them needs a computed-style pass across 8 widths and both themes.
