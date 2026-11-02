# More room for the proof and the machine doing the work

Author: Codex dashboard observatory worker. Investigation: `codex-dashboard-observatory-2026-11-02`.
Worker branch: `codex/dashboard-observatory-2026-11-02`.
Base: fetched `origin/main` at `2cb0de8a1f2fc27161648c3535d7a540ce60d19c`.
No coordinator session assigned. No global lifecycle, canonical regeneration, collector restart, main push, or deployment was performed by this worker.

## Result

The user's nine browser comments are addressed together:

1. The shared header uses two metric lines, 56px on desktop and 58px on phones in the fixtures. The complete header is 113px on desktop, 119px on phones and 161px on tablets. Secondary figures disappear as space narrows. **All stats** opens a bounded, scrollable popover without moving the workspace, including primary metrics hidden on small screens. Its visible/clickable bounds were checked, not only its DOM presence.
2. The graph inspector has a vertical introduction and readable connection buttons. The fox/hedgehog SVG and Stickbug launcher are removed. **Surprise Me** remains. Stickbug was a decorative dancing canvas companion, unrelated to proof inspection.
3. Group and Color are labelled selectors beside search. Filters, connection overlays, story and exploration actions live in **Options**, which reports active settings. Filters intersect; SVG/list membership and frontier context share the same predicates. Search/filter/Timeline settings survive copied URLs. Lens/color changes retain source-coverage notices. Graph-only options stay hidden in compact List mode. Trust, recency and grounding descriptions now agree with their actual buckets and evidence limits.
4. Live begins with a full-width four-instrument telemetry strip: Lean, CPU, available RAM and drive read/write traffic. It shows job counts when actually reported, observed compiler memory/targets, and trends over the actual observation window. **Details & history** exposes process details and larger historical charts. Missing readings and collection gaps are preserved, and stale samples cannot assert a current build.
5. **Progress latest** is between the PhysProof/alffa identity and navigation. It includes an event type, recorded timestamp, concise headline and visible evidence-status badge. The full text remains available through the link's accessible label/title and Progress page.
6. The newest eligible prose Pulse event joins that summary. A newer authored outcome takes precedence over an older event; figure-only SVG messages are excluded. The separate Pulse banner is removed.
7. The Connected research records toolbar is removed. Existing session/investigation/reader URLs still scope the records, with a small **Show all activity** reset. Retry and record notes remain available. Removing the toolbar also required fixing a poller guard that otherwise would have bypassed grouped/scoped activity rendering.
8. The journal and heartbeat Art Gallery buttons are removed from Live. Inline research artwork, RSS and the graph's existing gallery remain.
9. The journal's ambiguous focus badge is removed. It previously locked all Live frames to one session. Existing reader links retain a collapsed Context and record notes disclosure.

The work also fixes a numeric heartbeat-label fallback exposed by the fixture. No Lean theorem, proof statement, admission, benchmark result or source-data count was changed.

## Validation and review

- `npm run build` in `dashboard`: passed. This bundles the website; it is not a Lean build or kernel certificate. The existing trust-receipt generator honestly reported that the private worker checkout has no receipt covering its full Lean source/configuration.
- `node scripts/validate-dashboard-js.js`: passed source checks, V8 parsing of all four SPA scripts, 21 stylesheet/12 script exports and built-worker checks.
- `node tests/dashboard-smoke.js`: all dashboard and Atlas assertions passed against this worker's locally started/stopped Wrangler. This smoke uses controlled API responses and is not a public-data freshness verdict.
- `node tests/dashboard-observatory.mjs`: twelve Graph/Live responsive layouts from 320px to 1527px; no page errors/overflow; timestamp placement, two-line stats, full-width telemetry, removed controls, primary-stat disclosure visibility, chronology/evidence warnings, event-only refresh and selected-session reset passed.
- `node tests/graph-controls-audit.mjs --integrated`: 11 checks passed.
- `node tests/header-stats-regression.mjs`, `node tests/progress-rendering.js`, `node tests/dashboard-reader-freshness.mjs`, `node tests/session-continuity-rendering.js`: passed.
- `python3 tests/dashboard-freshness-check.py CoverageMarkup`: eight checks passed after adapting the instrument to the actual masthead and Live refresh slot. Progress/Roadmap links remain covered; duplicate/missing/misplaced links are errors.
- Updated continuity, header/gallery, accessibility and design browser suites passed. These broad runs precede the final header overflow/z-index, heartbeat-number fallback and fractional chart-caption corrections; the targeted observatory, telemetry unit and modal probes cover those final corrections. The design matrix covers 90 route/theme/viewport combinations plus interactions, with zero failures. The continuity suite and shared-capsule variant preserve URL/history, scoped records, reader context, retry and legacy fallback coverage.
- Graph worker browser review: 36 permalink and 23 runtime/performance checks passed. Its receipt explicitly identifies the then-uncommitted combined input; later edits retained the same semantics and passed the integrated unit/new browser checks.
- Telemetry history regression passed. A separate combined-source modal probe passed at 1440, 390 and 320px: historical charts, process detail, units focus, Escape restoration, no overflow/page errors, and a modal above the header.
- Desktop/phone screenshots were inspected. This caught the inherited `#header` overflow clipping the stats popover; the fix and an occlusion-sensitive assertion are included.

`validation.json` records source hashes and the final bundle hash. Logs, responsive measurements and selected screenshots live alongside this report. Screenshots use explicit fixtures: their displayed values are not measurements of the current public site. A production baseline smoke also passed before implementation, but does not validate this branch's deployment.

## Integration handoff

This branch combines the separately submitted graph and telemetry worker changes with the shared header/Live integration. Dependency receipts are in `META/codex-graph-controls-audit-2026-11-02/` and `META/codex-host-telemetry-2026-11-02/`. Their original submitted SHAs and the combined exact SHA are identified in the registry and mailbox handoff. Do not apply the dependency implementation a second time after merging this combined branch.

Parent claims are `codex-dashboard-observatory-2026-11-02`, `codex-dashboard-observatory-gates-2026-11-02` and `codex-dashboard-observatory-regressions-2026-11-02`. The two child claims remain separate registry submissions and need their normal integrator disposition after the combined result lands.

Gemini/Antigravity owns canonical integration/publication. Merge or cherry-pick the fixed submitted result using the project gates, preserve unrelated canonical generated data, regenerate against the integrated source, and run normal smoke/freshness/public readback. Worker `unified-validation.json` regeneration is intentionally excluded from the submission.

The collector now optionally records capacity for the filesystem containing the project, distinct from host-wide drive I/O. Adopt/reload it through the normal integrator process after landing. Until then the UI says capacity was not reported. Existing history retains at most 60 observations; there is no new multiday archive, invented historical backfill or API/schema requirement.

Local implementation, signed submission, canonical integration, collector adoption, deployment and public readback remain distinct evidence states.
