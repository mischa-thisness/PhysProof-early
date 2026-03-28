---
phase: 07-core-scientific-visualizations
plan: 01
subsystem: ui
tags: [d3, force-directed-graph, svg, scrollama, visualization, narrative]

# Dependency graph
requires:
  - phase: 06-narrative-journey
    provides: NARRATIVE_CLAIMS array, updateNarrativeGraphic, initScrollama, Scrollama CDN
provides:
  - D3.js v7.9.0 CDN integration in HTML_HEAD
  - Force-directed theorem dependency subgraph rendering (getClaimSubgraph, renderSubgraph)
  - Status-to-color mapping functions (statusColor, statusStroke)
  - Tooltip infrastructure (ensureTooltip, vizTooltip)
  - Simulation cleanup pattern (narrativeSimulations array)
  - D3 visualization CSS (claim-subgraph, viz-tooltip)
affects: [07-02-PLAN, dashboard-deploy]

# Tech tracking
tech-stack:
  added: [D3.js v7.9.0]
  patterns: [CDN guard pattern (typeof d3 !== 'undefined'), SPA simulation cleanup, D3 v7 .join() API]

key-files:
  modified:
    - dashboard/src/html/shell.js
    - dashboard/src/styles/data.js

key-decisions:
  - "D3 CDN loaded alongside existing Scrollama with defer attribute"
  - "Force simulations stored in narrativeSimulations array for SPA cleanup on re-render"
  - "Subgraph capped at 15 nodes: milestones + 1-hop neighbors sorted by blocks count"
  - "Graceful degradation: if D3 CDN fails, Phase 6 plain text content remains visible"

patterns-established:
  - "CDN guard: typeof d3 !== 'undefined' before any D3 usage"
  - "Simulation cleanup: push to narrativeSimulations, stop+clear in initScrollama"
  - "Tooltip singleton: ensureTooltip() creates/reuses fixed-position div"

requirements-completed: [VIZ-01]

# Metrics
duration: 4min
completed: 2026-03-28
---

# Phase 7 Plan 01: D3 Force-Directed Theorem Dependency Subgraphs Summary

**D3.js v7.9.0 force-directed subgraphs render interactively in all 4 narrative claim cards' theorem stage, with status-colored nodes, hover tooltips, and SPA-safe simulation cleanup**

## Performance

- **Duration:** 4 min
- **Started:** 2026-03-28T00:49:06Z
- **Completed:** 2026-03-28T00:53:44Z
- **Tasks:** 1
- **Files modified:** 2

## Accomplishments
- D3.js v7.9.0 CDN integrated into dashboard HTML_HEAD alongside Scrollama
- Six helper functions added: statusColor, statusStroke, ensureTooltip, truncateLabel, getClaimSubgraph, renderSubgraph
- Force-directed subgraph renders in the theorem stage of all 4 narrative claim cards (mass-gap, bell-nonlocality, bekenstein-info, spectral-prediction)
- Nodes colored by proof status (done=green, open=amber, planned=gray, stuck=red, in-progress=purple)
- Hover tooltip shows theorem name, status, and sorry count
- Click handler opens GitHub source for the Lean file
- Reduced-motion support: ticks simulation 120 times without animation
- SPA cleanup: narrativeSimulations array cleared in initScrollama prevents zombie simulations
- CSS for .claim-subgraph and .viz-tooltip with reduced-motion override
- Dashboard smoke test passes: all 15 assertions including 4 narrative claim blocks, 5 stages each

## Task Commits

Each task was committed atomically:

1. **Task 1: D3 CDN + force-directed subgraph rendering functions + CSS** - `0c969ace` (feat)

## Files Created/Modified
- `dashboard/src/html/shell.js` - D3 CDN script tag, 6 helper functions (statusColor, statusStroke, ensureTooltip, truncateLabel, getClaimSubgraph, renderSubgraph), simulation cleanup in initScrollama, modified updateNarrativeGraphic theorem stage (+258 lines)
- `dashboard/src/styles/data.js` - CSS for .claim-subgraph, .viz-tooltip, reduced-motion override (+18 lines)

## Decisions Made
- Used D3 v7 `.join()` API (not deprecated `.enter().append()`) per plan instructions
- Force simulation parameters: forceLink distance 60, forceManyBody strength -150, forceCollide radius 20
- Node cap at 15: filters to milestones + 1-hop neighbors, sorted by blocks count descending
- Tooltip positioned at mouse coordinates (clientX/clientY) with 12px offset
- GitHub source link uses `mischa-robots/PhysProof` repo path

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Worktree missing Phase 6 code, merged main**
- **Found during:** Task 1 (reading shell.js)
- **Issue:** Worktree was created from older commit without NARRATIVE_CLAIMS, initScrollama, updateNarrativeGraphic
- **Fix:** Merged main branch into worktree to get Phase 6 narrative code
- **Files modified:** All dashboard files (merge from main)
- **Verification:** NARRATIVE_CLAIMS found at expected location after merge
- **Committed in:** merge commit (pre-task)

**2. [Rule 3 - Blocking] Dashboard build dependencies missing in worktree**
- **Found during:** Task 1 (smoke test)
- **Issue:** `npm install` needed for both tests/puppeteer and dashboard/esbuild to run smoke test
- **Fix:** Ran `npm install` in both tests/ and dashboard/ directories
- **Files modified:** tests/node_modules/, dashboard/node_modules/ (gitignored)
- **Verification:** `npm run build` succeeds, smoke test passes all 15 assertions
- **Committed in:** not committed (node_modules are gitignored)

---

**Total deviations:** 2 auto-fixed (2 blocking)
**Impact on plan:** Both were environment setup issues in the worktree, not code changes. No scope creep.

## Issues Encountered
None beyond the worktree environment issues documented as deviations.

## User Setup Required
None - no external service configuration required.

## Known Stubs
None - all functions are fully implemented with real data from the NODES array.

## Next Phase Readiness
- D3 CDN and tooltip infrastructure are ready for Plan 02 (proof-to-data pipeline animation and error bars)
- The `narrativeSimulations` cleanup pattern is established for any future D3 simulations
- The `hasD3` guard pattern is ready for reuse in the prediction and experiment stages

## Self-Check: PASSED

- dashboard/src/html/shell.js: FOUND
- dashboard/src/styles/data.js: FOUND
- 07-01-SUMMARY.md: FOUND
- Commit 0c969ace: FOUND

---
*Phase: 07-core-scientific-visualizations*
*Completed: 2026-03-28*
