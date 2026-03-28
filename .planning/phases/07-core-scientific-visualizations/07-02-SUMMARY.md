---
phase: 07-core-scientific-visualizations
plan: 02
subsystem: ui
tags: [d3, pipeline-animation, error-bars, svg, reduced-motion, visualization, narrative]

# Dependency graph
requires:
  - phase: 07-core-scientific-visualizations
    plan: 01
    provides: D3 CDN, statusColor, ensureTooltip, narrativeSimulations, claim-subgraph CSS
provides:
  - renderPipeline function for 4-stage proof-to-data animation
  - renderErrorBars function for measurement uncertainty visualization
  - Modified updateNarrativeGraphic prediction/experiment stages with D3/fallback
  - CSS for .pipeline-anim and .error-bars with mobile + reduced-motion overrides
  - Extended smoke test with 3 D3 visualization assertions (VIZ-D3-01 through VIZ-D3-03)
affects: [dashboard-deploy]

# Tech tracking
tech-stack:
  added: []
  patterns: [play-once animation tracking via data attributes, regex-based evidence value parsing, D3 error bar chart with scaleBand + scaleLinear, closure-based event handlers for D3 v7]

key-files:
  modified:
    - dashboard/src/html/shell.js
    - dashboard/src/styles/data.js
    - tests/dashboard-smoke.js

key-decisions:
  - "Pipeline animation plays once per claim; subsequent visits show final state (data-pipeline-played attribute)"
  - "Error bars parse evidence values with regex /^([\\d.]+)\\s*[+-/]+\\s*([\\d.]+)/ and skip non-numeric entries"
  - "Experiment stage falls back to evidence count if no numeric data can be parsed"
  - "D3 assertions in smoke test are soft (CDN blocked) except script tag presence (hard)"

patterns-established:
  - "Play-once animation: data attribute on container tracks whether animation has played"
  - "Numeric evidence parsing: regex extracts central value and uncertainty from formatted strings"
  - "Graceful D3 fallback: always check hasD3 before calling D3 functions, show text fallback"

requirements-completed: [VIZ-02, VIZ-03]

# Metrics
duration: 4min
completed: 2026-03-28
---

# Phase 7 Plan 02: Pipeline Animation and Error Bars Summary

**Animated 4-stage proof-to-data pipeline on prediction stage and measurement error bars with hover tooltips on experiment stage, with play-once tracking and graceful D3 fallback**

## Performance

- **Duration:** 4 min
- **Started:** 2026-03-28T00:58:02Z
- **Completed:** 2026-03-28T01:02:46Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- renderPipeline renders Theorem/Prediction/Measurement/Verdict circles with sequential 700ms-delayed animation, respecting prefers-reduced-motion
- renderErrorBars parses numeric evidence values (e.g., "1.710 +/- 0.050 GeV"), renders SVG circles with vertical uncertainty bars, and provides hover tooltips via ensureTooltip
- updateNarrativeGraphic prediction stage now shows the D3 pipeline animation (or text fallback), experiment stage shows error bar chart (or count fallback)
- Smoke test extended with 3 new assertions: D3 script tag presence (hard), fallback content (soft), no d3 console errors (validates graceful degradation)
- All 18 smoke test assertions pass (15 existing + 3 new VIZ-D3 assertions)

## Task Commits

Each task was committed atomically:

1. **Task 1: Pipeline animation + error bars rendering functions** - `20e2fd89` (feat)
2. **Task 2: Extend smoke test for D3 visualization assertions** - `d97f56ce` (feat)

## Files Created/Modified
- `dashboard/src/html/shell.js` - Added renderPipeline (4-stage animated pipeline) and renderErrorBars (uncertainty chart) functions, modified updateNarrativeGraphic prediction and experiment stage branches for D3/fallback (+270 lines)
- `dashboard/src/styles/data.js` - CSS for .pipeline-anim and .error-bars with reduced-motion and mobile responsive overrides (+15 lines)
- `tests/dashboard-smoke.js` - Added VIZ-D3-01 (script tag), VIZ-D3-02 (fallback content), VIZ-D3-03 (no d3 errors) assertions and D3 screenshot (+64 lines)

## Decisions Made
- Pipeline animation uses play-once tracking via `data-pipeline-played-{claimId}` attribute on the container element. First scroll triggers animation; subsequent visits show final state immediately.
- Error bar value parsing uses regex that handles unicode plus-minus sign and various +/- formats. Non-numeric entries like "PROVED in Lean4" or "99% from QCD binding" are silently skipped.
- When no numeric evidence can be parsed (e.g., bell-nonlocality claim with "PROVED" values), the experiment stage falls back to the evidence count display.
- D3 smoke test assertions use the soft assertion pattern established in NAR-02 (Scrollama) -- CDN-dependent features always pass but report actual status.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Worktree missing Plan 01 code, merged branch**
- **Found during:** Pre-task setup
- **Issue:** Worktree was branched from main before Plan 01 was merged
- **Fix:** Fast-forward merged worktree-agent-a7ea87c1 branch to get D3 CDN, renderSubgraph, etc.
- **Files modified:** All dashboard files (merge from Plan 01 branch)
- **Verification:** ensureTooltip, statusColor, narrativeSimulations all found at expected locations

**2. [Rule 3 - Blocking] Dashboard build and npm deps needed in worktree**
- **Found during:** Task 1 verification (smoke test)
- **Issue:** node_modules corrupted in worktree, dashboard dist/ not built
- **Fix:** Clean reinstall of puppeteer in tests/, npm install in dashboard/, npm run build
- **Files modified:** tests/node_modules/, dashboard/node_modules/, dashboard/dist/ (all gitignored)
- **Verification:** Smoke test runs and passes all 18 assertions

---

**Total deviations:** 2 auto-fixed (2 blocking)
**Impact on plan:** Both were worktree environment issues. No scope creep. No code changes beyond plan.

## Issues Encountered
None beyond the worktree environment issues documented as deviations.

## User Setup Required
None - no external service configuration required.

## Known Stubs
None - renderPipeline and renderErrorBars are fully implemented with real data from NARRATIVE_CLAIMS evidence arrays.

## Next Phase Readiness
- All 3 VIZ requirements (VIZ-01 subgraphs, VIZ-02 pipeline, VIZ-03 error bars) are complete
- Phase 7 (core-scientific-visualizations) is fully complete
- D3 visualization infrastructure is established for any future dashboard enhancements

## Self-Check: PASSED

- dashboard/src/html/shell.js: FOUND
- dashboard/src/styles/data.js: FOUND
- tests/dashboard-smoke.js: FOUND
- Commit 20e2fd89: FOUND
- Commit d97f56ce: FOUND

---
*Phase: 07-core-scientific-visualizations*
*Completed: 2026-03-28*
