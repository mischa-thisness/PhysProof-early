---
phase: 06-narrative-journey
plan: 01
subsystem: ui
tags: [scrollama, scrollytelling, katex, narrative, dashboard, css, cloudflare-worker]

# Dependency graph
requires:
  - phase: 05-data-pipeline
    provides: PHYS_DATASETS bundled data, renderProofProgress claims array, data.js CSS
provides:
  - Narrative scrollytelling layout for /data view with 4 claims x 5 stages
  - Scrollama CDN integration for scroll-driven step activation
  - Lazy KaTeX rendering for proof snippets
  - Re-render guard preserving Scrollama state during 30s poll cycle
  - NARRATIVE_CLAIMS module-level array for reuse by future explorer mode
affects: [06-02, data-view, explorer-mode]

# Tech tracking
tech-stack:
  added: [scrollama@3.2.0]
  patterns: [scrollytelling-layout, sticky-graphic-panel, graceful-degradation, spa-re-render-guard]

key-files:
  created:
    - dashboard/src/styles/data.js (narrative CSS classes added)
  modified:
    - dashboard/src/html/shell.js (Scrollama CDN, refactored renderProofProgress, initScrollama, updateNarrativeGraphic, re-render guard)

key-decisions:
  - "Extracted claims array to module-level NARRATIVE_CLAIMS for reuse by future explorer mode (Phase 8)"
  - "Used toggle event with useCapture for lazy KaTeX on proof expand (details element toggle not click)"
  - "Re-render guard uses data-view-hash attribute comparing done-total counts"
  - "Stage content stored in NARRATIVE_STAGE_CONTENT object keyed by claim ID"

patterns-established:
  - "Scrollama SPA pattern: destroy previous instances before creating new ones in initScrollama()"
  - "Graceful degradation: default opacity 1, scrollama-initialized class enables dimming"
  - "Data view hash guard: skip renderCurrentView when data-view-hash unchanged"

requirements-completed: [NAR-01, NAR-02, NAR-03, NAR-04, NAR-05, NAR-06]

# Metrics
duration: 5min
completed: 2026-03-28
---

# Phase 06 Plan 01: Narrative Journey Summary

**Scrollytelling narrative with 4 physics claims x 5 stages (theorem/proof/prediction/experiment/verdict) using Scrollama, sticky graphic panels, and lazy KaTeX proof expand**

## Performance

- **Duration:** 5 min
- **Started:** 2026-03-27T23:55:34Z
- **Completed:** 2026-03-28T00:00:27Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- Transformed /data view from flat card grid into guided museum-like narrative experience
- Each of 4 physics claims (Mass Gap, Bell Nonlocality, Bekenstein Bound, Spectral Theory) tells a story through 5 scrollytelling stages
- Scrollama drives scroll-activated step transitions with sticky graphic panel updating per stage
- All existing /data sections (summary cards, pipeline, validation engine, API panel, methodology) preserved below narrative
- Graceful degradation: all content fully visible without JavaScript; prefers-reduced-motion disables animations

## Task Commits

Each task was committed atomically:

1. **Task 1: Add narrative CSS classes to data.js** - `4fa2cf8` (feat)
2. **Task 2: Refactor renderDataView + renderProofProgress + add Scrollama init and interactivity** - `eca38dc` (feat)

## Files Created/Modified
- `dashboard/src/styles/data.js` - Added ~250 lines of narrative CSS (14 class groups: layout, sticky panel, steps, stage labels, proof expand, evidence items, verdict, progress, mobile responsive, reduced motion)
- `dashboard/src/html/shell.js` - Added Scrollama CDN, extracted NARRATIVE_CLAIMS to module level, added NARRATIVE_STAGE_CONTENT with plain-language text per claim, refactored renderProofProgress for narrative HTML, added initScrollama/updateNarrativeGraphic functions, wired proof expand with lazy KaTeX, added re-render guard in fetchData

## Decisions Made
- Extracted claims array to module-level `NARRATIVE_CLAIMS` variable instead of keeping inside renderProofProgress -- enables reuse by future explorer mode (Phase 8 per D-09)
- Created `NARRATIVE_STAGE_CONTENT` as a separate lookup object keyed by claim ID -- keeps stage text organized separately from the data structure
- Used `toggle` event with `useCapture: true` for proof expand KaTeX loading -- the `toggle` event fires on `<details>` elements when opened/closed, more reliable than click
- Re-render guard in fetchData uses `data-view-hash` attribute comparing `done-total` sorry-db counts -- only skips re-render for data view, other views proceed normally

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Known Stubs
None - all narrative content is wired to existing claims data and stage content strings.

## Next Phase Readiness
- Narrative structure complete, ready for Phase 06 Plan 02 (if it exists -- smoke test verification, accessibility, polish)
- NARRATIVE_CLAIMS module-level variable ready for explorer mode (Phase 8)
- Scrollama CDN loaded, initScrollama pattern established for any future scroll-driven features

## Self-Check: PASSED

- All files exist (data.js, shell.js, SUMMARY.md)
- Both task commits found (4fa2cf8, eca38dc)
- Scrollama CDN present in HTML_HEAD
- NARRATIVE_CLAIMS extracted to module level (6 references)
- initScrollama function present (2 references)
- data-view-hash re-render guard present (2 references)
- prefers-reduced-motion media query present

---
*Phase: 06-narrative-journey*
*Completed: 2026-03-28*
