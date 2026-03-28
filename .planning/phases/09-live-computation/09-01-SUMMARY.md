---
phase: 09-live-computation
plan: 01
subsystem: ui
tags: [dashboard, live-data, validation, bell-theorem, formal-bounds, cloudflare-worker]

# Dependency graph
requires:
  - phase: 05-data-pipeline
    provides: /api/data/:dataset endpoints with meta.source field
  - phase: 06-narrative
    provides: NARRATIVE_CLAIMS, renderDataView narrative mode, PHYS_DATASETS
  - phase: 08-data-explorer
    provides: Explorer mode toggle, cross-reference panels
provides:
  - FORMAL_BOUNDS constant mapping Lean-proved bounds to dataset measurements
  - checkBound() client-side validation function for Bell CHSH and Tsirelson bounds
  - fetchAndValidate() data pipeline fetcher with bound matching
  - renderLiveValidation() panel rendering with pass/fail badges and timestamps
  - Live validation CSS with responsive layout
affects: [10-contradiction-detector, future-validation-phases]

# Tech tracking
tech-stack:
  added: []
  patterns: [client-side-bound-validation, fetch-then-render-results-pattern]

key-files:
  modified:
    - dashboard/src/html/shell.js
    - dashboard/src/styles/data.js

key-decisions:
  - "Bell CHSH is the primary pass/fail validation case; other constants show formalized status without inequality checking"
  - "Validation runs client-side per D-04; fetchAndValidate reads from data pipeline GET endpoints, not refresh POSTs, on initial load"
  - "Auto-fetch on first narrative mode render with flag guard to prevent re-fetch on re-renders"

patterns-established:
  - "Bound validation pattern: FORMAL_BOUNDS array with matchSymbols, checkBound returns {status, details}"
  - "Fetch-then-render: fetchAndValidate populates _liveValidationResults, calls renderLiveValidationResults to update DOM"

requirements-completed: [LIVE-01, LIVE-02, LIVE-03]

# Metrics
duration: 3min
completed: 2026-03-28
---

# Phase 9 Plan 1: Live Computation Summary

**Client-side live validation panel comparing Bell test measurements against Lean-proved CHSH (S > 2) and Tsirelson (S <= 2*sqrt(2)) bounds with green/red pass/fail badges and data provenance timestamps**

## Performance

- **Duration:** 3 min
- **Started:** 2026-03-28T01:32:10Z
- **Completed:** 2026-03-28T01:35:00Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- FORMAL_BOUNDS array with Bell CHSH violation (proved, pass/fail) and 4 formalized physical constants (fine structure, proton mass, Planck constant, speed of light)
- checkBound function validates Bell experiments against both CHSH lower bound (S > 2) and Tsirelson upper bound (S <= 2*sqrt(2))
- fetchAndValidate fetches from all LIVE_DATA_APIS endpoints, matches measurements by symbol, and auto-populates on first render
- Full CSS styling with green pass badges, red fail badges, muted formalized indicators, JetBrains Mono measurement values, and responsive layout at 768px

## Task Commits

Each task was committed atomically:

1. **Task 1: Define formal bounds, validation logic, and render live validation panel** - `f21788b6` (feat)
2. **Task 2: Live validation panel CSS and visual polish** - `3994dd1f` (feat)

## Files Created/Modified
- `dashboard/src/html/shell.js` - FORMAL_BOUNDS, checkBound, fetchAndValidate, renderLiveValidation, renderLiveValidationResults, event delegation for Fetch Latest button, integration into narrative mode
- `dashboard/src/styles/data.js` - 196 lines of CSS for live validation panel: container, header, bound cards, measurement rows, pass/fail/formalized badges, lean status badges, timestamp, responsive layout

## Decisions Made
- Bell CHSH violation is the only bound with actual pass/fail inequality checking; other constants show "Formalized" status since they lack inequality bounds in Lean
- Validation against both CHSH (lower) and Tsirelson (upper) bounds simultaneously -- both must pass for overall pass
- Auto-fetch on initial narrative mode render with `_liveValidationFetched` flag to prevent duplicate fetches on re-renders
- Fetch Latest button has 3-second cooldown matching existing refreshFromAPI pattern
- Formalized badge uses purple (matching existing proved status color), proved badge uses green

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Known Stubs
None - all functions are fully wired to data sources and render real validation results.

## Next Phase Readiness
- Live validation panel is rendering in narrative mode between summary cards and proof progress
- Ready for Phase 10 (contradiction detector) which could extend FORMAL_BOUNDS with hypothetical violation scenarios
- Additional formal bounds can be added to FORMAL_BOUNDS array as more Lean theorems are proved with inequality statements

---
*Phase: 09-live-computation*
*Completed: 2026-03-28*
