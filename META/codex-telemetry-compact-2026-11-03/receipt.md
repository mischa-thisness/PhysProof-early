# Compact live telemetry

Owner: Codex compact telemetry worker. Unassigned worker investigation
`codex-telemetry-compact-2026-11-03`; no session or lifecycle ownership.
Base: `f912a04419f04e6e2a4f6e5d3e531a67b919224a` (fresh origin/main).
Final submitted commit is bound by the coordination registry evidence receipt.

## Change and boundaries

The live machine strip now uses one compact heading and four instruments with
primary Lean compiler, CPU, available RAM and drive I/O values. The strip keeps
16 px time-scaled traces and the observed Lake job bar; missing measurements
remain unavailable. Secondary readings and detailed history remain in the
existing Details & history dialog, and the build progress hover retains exact
reported jobs and elapsed time. Small screens retain two columns and a 44 px
Details target. Large I/O values wrap instead of overflowing.

Only `dashboard/src/html/surface-refresh.js`,
`tests/host-telemetry-history.mjs` and this task's META directory changed.
No design-system, collector, API, Lean declarations or dashboard data changes.
No daemon, mailbox, global lifecycle, main, deployment or public state writes.
No theorem statements were touched. This is worker-local fixture validation,
not an integration, public-readback or live telemetry accuracy receipt.

## Measured height

Same fixture and viewport before and after, using the source-rendered SPA.

| Viewport width | Before px | After px | Reduction |
| --- | ---: | ---: | ---: |
| 1527 | 153.08 | 75 | 51% |
| 1287 | 153.08 | 75 | 51% |
| 1024 | 153.08 | 75 | 51% |
| 768 | 295.95 | 140 | 53% |
| 390 | 308.14 | 168 | 45% |
| 320 | 324.95 | 168 | 48% |

`before-metrics.json` and `after-metrics.json` record full geometry; the sibling
PNGs show actual screenshots at 1287, 390 and 320 px, plus missing/stale/large
readings at 320 px. Primary text remains 16 px except phone I/O at 14 px.

## Validation

- Before edits: `node tests/host-telemetry-history.mjs` and
  `node tests/dashboard-surfaces.mjs` passed.
- After edits: both unit suites passed; targeted assertions cover exact job
  hover text, valid zero, unavailable I/O and compact missing-value labels.
  Timestamp, stale-progress boundaries, null gaps and x-axis logic stay intact.
- `node --check dashboard/src/html/surface-refresh.js` passed.
- `node scripts/validate-dashboard-js.js` passed all source, rendered inline
  V8 and template checks; the optional built-worker scan was initially
  inconclusive because no dist bundle existed before the normal commit hook.
- `node META/codex-telemetry-compact-2026-11-03/browser.mjs --compact` passed
  six responsive widths, no primary-value/page overflow, real visible traces,
  and 320 px missing/stale/large-value cases. Modal history, modal-above-header
  hit testing, unit-toggle focus and Escape return passed at 1287, 390 and 320.
  No browser page errors occurred. Visual screenshots were inspected.
- `git diff --check` passed. Normal signing and commit hooks are required and
  retained. Parent performs combined build/smoke after cherry-pick.

Source SHA-256 (`surface-refresh.js`): `527cf478c907204266ed08afd72bcf1cef3e3d2b9970d9d63c22f8a479098879`.
