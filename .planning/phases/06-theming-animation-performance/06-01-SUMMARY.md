---
phase: 06-theming-animation-performance
plan: 01
subsystem: ui
tags: [css-theming, light-dark, color-scheme, fouc-prevention, async-fonts, toggle-button]

# Dependency graph
requires:
  - phase: 05-architecture-performance-foundation
    provides: 78 CSS custom properties in theme.js, modular build pipeline
provides:
  - light-dark() dual-value CSS custom properties for all 67 color tokens
  - Manual theme override via data-theme attribute on html element
  - FOUC prevention inline script reading localStorage before first paint
  - 3-state theme toggle FAB (dark/light/auto) with localStorage persistence
  - Async font loading (non-blocking first paint)
  - Deferred DOMPurify script
  - 200ms theme transition CSS (respects prefers-reduced-motion)
affects: [06-02-PLAN, 07-mobile-responsiveness, 08-accessibility-seo]

# Tech tracking
tech-stack:
  added: [light-dark(), color-scheme, color-mix()]
  patterns: [FOUC prevention via inline head script, async font loading via media print trick, theme toggle 3-state cycle]

key-files:
  created: []
  modified:
    - dashboard/src/styles/theme.js
    - dashboard/src/html/shell.js
    - dashboard/src/styles/animations.js

key-decisions:
  - "Used light-dark() CSS function for single-declaration dual-value color tokens (no duplicate :root blocks)"
  - "FOUC prevention via inline synchronous script before any link/style tags"
  - "Theme transition applied via temporary class (300ms timeout) to avoid permanent transition overhead"
  - "Non-color overrides (modal-shadow, overlay-bg) use both data-theme selector and prefers-color-scheme media query for auto mode"

patterns-established:
  - "light-dark(lightVal, darkVal) for all color custom properties"
  - "data-theme attribute on html element for manual theme override"
  - "3-state theme cycle: dark -> light -> auto (auto removes attribute and localStorage)"
  - "Async font loading via media=print onload trick with noscript fallback"

requirements-completed: [THEME-01, THEME-02, THEME-03, PERF-03]

# Metrics
duration: 4min
completed: 2026-03-20
---

# Phase 06 Plan 01: Theme Infrastructure Summary

**light-dark() CSS theming with FOUC prevention, 3-state toggle FAB, async fonts, and deferred scripts**

## Performance

- **Duration:** 4 min
- **Started:** 2026-03-20T02:59:09Z
- **Completed:** 2026-03-20T03:03:52Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- Converted all 67 color CSS custom properties to light-dark() dual values with correct light/dark hex pairs
- Added FOUC prevention inline script that reads localStorage before first paint
- Created 3-state theme toggle FAB (40px fixed circle, bottom-right) with dark/light/auto cycle
- Made Google Fonts load async (non-blocking first paint) and deferred DOMPurify
- Added 200ms theme transition CSS that respects prefers-reduced-motion
- Removed font-weight 500 from load URL and migrated 2 usages to weight 400

## Task Commits

Each task was committed atomically:

1. **Task 1: Convert theme.js to light-dark() dual values** - `c20f427` (feat)
2. **Task 2: Add FOUC prevention, async fonts, toggle button, transition CSS** - `c662eb5` (feat)

## Files Created/Modified
- `dashboard/src/styles/theme.js` - All 67 color vars converted to light-dark() with manual override selectors and non-color overrides
- `dashboard/src/html/shell.js` - FOUC prevention inline script, async Google Fonts, deferred DOMPurify, theme toggle button DOM and JS functions, font-weight 500 migrated to 400
- `dashboard/src/styles/animations.js` - Theme toggle FAB CSS, theme transition CSS with 200ms cross-fade

## Decisions Made
- Used light-dark() CSS function instead of duplicate :root blocks -- single source of truth, no sync maintenance
- FOUC prevention script placed as first element in head after meta charset/viewport, before any link/style tags
- Theme transition applied via temporary CSS class (added on toggle, removed after 300ms) to avoid permanent transition overhead on all elements
- Non-color overrides (modal-shadow, overlay-bg) use both data-theme="light" selector AND prefers-color-scheme: light media query to cover both manual and auto modes
- Critical path edge/node stroke colors updated from #7ba2d8 to #3B82F6 (dark) / #2563eb (light) per plan specification

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Theme infrastructure is complete: all CSS custom properties support light and dark values
- Plan 06-02 can now migrate remaining hardcoded hex colors in base.js and shell.js to var() references
- Toggle button is functional and will correctly flip all light-dark() based colors
- Hardcoded hex colors in base.js (~119) and shell.js (~122) still need migration to var() for full theme coverage (Plan 02 scope)

## Self-Check: PASSED

All files exist. All commits verified (c20f427, c662eb5). Build succeeds.

---
*Phase: 06-theming-animation-performance*
*Completed: 2026-03-20*
