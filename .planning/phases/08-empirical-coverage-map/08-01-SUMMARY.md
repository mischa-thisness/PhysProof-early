---
phase: 08-empirical-coverage-map
plan: 01
subsystem: ui
tags: [d3, force-graph, svg, coverage-map, paradigm-page]

# Dependency graph
requires:
  - phase: 01-data-extraction-pipeline
    provides: "paradigm-data.json with empirical_coverage, nodes, edges"
  - phase: 03-page-skeleton-and-design-system
    provides: "paradigm page skeleton, buildContentSection, CSS variables"
provides:
  - "Interactive D3 force-directed coverage map in #empirical-coverage section"
  - "renderCoverageMap(data), initCoverageGraph(containerEl, data), bfsCoveragePath functions"
  - "Coverage hero stat (25.3% empirical coverage) with breakdown counts"
  - "Click-to-highlight axiom-to-experiment path tracing via BFS"
  - "Ungrounded node tooltips showing what is needed"
  - "SVG glow filter for highlighted nodes"
affects: [09-axiom-health-dashboard]

# Tech tracking
tech-stack:
  added: []
  patterns: ["D3 forceSimulation for coverage map (third instance)", "BFS path tracing on click", "SVG glow filter for highlights", "Two-phase render: HTML string then D3 mount"]

key-files:
  created: []
  modified:
    - dashboard/src/html/shell.js
    - dashboard/src/styles/paradigm.js

key-decisions:
  - "Client-side BFS for all path tracing (no pre-computed paths in data)"
  - "Labels only on grounded nodes to avoid cluttering 112 grey nodes"
  - "SVG glow filter via feGaussianBlur for highlighted path nodes"
  - "Adjacency lists built both forward and reverse for flexible BFS direction"

patterns-established:
  - "Coverage graph two-phase render: renderCoverageMap returns HTML shell, initCoverageGraph mounts D3 post-innerHTML"
  - "Grounding status lookup via plain object sets (directSet/transitiveSet) for O(1) color resolution"
  - "BFS with parent chain reconstruction for path visualization"

requirements-completed: [EMP-03, EMP-04]

# Metrics
duration: 6min
completed: 2026-04-04
---

# Phase 8 Plan 01: Empirical Coverage Map Summary

**D3 force-directed graph of 150 physics nodes colored green/amber/grey by grounding status, with BFS path tracing on click and SVG glow highlights**

## Performance

- **Duration:** 6 min
- **Started:** 2026-04-04T16:34:35Z
- **Completed:** 2026-04-04T16:40:32Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- Interactive D3 force-directed graph rendering 150 physics nodes colored by empirical grounding status (green = directly validated, amber = transitively grounded, grey = ungrounded)
- Click-to-highlight path tracing: clicking a grounded node runs BFS to find the axiom-to-experiment path, dims all other nodes, and highlights the path with SVG glow
- Ungrounded node tooltips showing "Needs: TestablePrediction instance" with blocked-by list
- Coverage hero stat showing 25.3% coverage with breakdown (16 direct, 22 transitive, 112 ungrounded)
- Click-away reset restoring all nodes to default grounding colors

## Task Commits

Each task was committed atomically:

1. **Task 1: Coverage map rendering + CSS + D3 force graph** - `71455b1e` (feat)
2. **Task 2: Click path tracing with glow filter + tooltips + reset** - `717a7709` (feat)

## Files Created/Modified
- `dashboard/src/html/shell.js` - Added renderCoverageMap, initCoverageGraph, bfsCoveragePath, highlightCoveragePath, resetCoverageHighlight functions; wired into renderParadigmContent
- `dashboard/src/styles/paradigm.js` - Added coverage-hero, coverage-legend, coverage-graph-container CSS classes with mobile overrides

## Decisions Made
- Used client-side BFS for all path tracing rather than pre-computed paths (D-04 planned pre-computed but extraction script never implemented them; 150 nodes/196 edges makes BFS instantaneous)
- Labels shown only for grounded nodes (38 of 150) to prevent visual clutter
- SVG glow filter (feGaussianBlur stdDeviation=3) applied to highlighted path nodes for the "glow while others dim" effect from D-03
- Both forward and reverse adjacency lists built for flexible BFS direction

## Deviations from Plan

None - plan executed exactly as written. Both tasks implemented cohesively since the click handlers, BFS, and adjacency lists are structurally inseparable from the graph initialization.

## Issues Encountered
- Puppeteer installation in worktree had corrupt yargs dependency; resolved by symlinking node_modules from main project
- Pre-existing smoke test failures on /data page are unrelated to this plan (CARD-01 through CTR-01 assertions about data page structure)

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- The #empirical-coverage section now has a fully interactive coverage map
- The #axiom-health section placeholder remains ("Phase 8 renders axiom health here") for the next plan
- Coverage map integrates cleanly with existing paradigm page layout

## Self-Check: PASSED

---
*Phase: 08-empirical-coverage-map*
*Completed: 2026-04-04*
