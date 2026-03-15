---
phase: 02-dependency-graph
plan: 02
subsystem: ui
tags: [d3, sidebar, animations, expand-collapse, svg, interactive-graph]

# Dependency graph
requires:
  - phase: 02-dependency-graph
    plan: 01
    provides: "D3 force-directed graph with file-level nodes, phase clustering, zoom/pan/drag"
provides:
  - "Detail sidebar with sorry list and inline expansion for metadata"
  - "Click-to-expand file nodes into declaration-level clustered nodes"
  - "Collapse clusters back to file nodes via double-click or sidebar button"
  - "animateFillTransition for smooth fill percentage changes over 1.5s"
  - "triggerRipple for BFS-based edge cascade with glow + color wave + thickness pulse"
  - "updateNodeStatus for amber pulse toggle on in-progress nodes"
affects: [02-dependency-graph, 03-visual-design]

# Tech tracking
tech-stack:
  added: []
  patterns: [D3 data join rerender for dynamic node add/remove, BFS ripple cascade through reverse adjacency, clipPath animation for fill transitions, CSS class toggle for amber pulse]

key-files:
  created: []
  modified:
    - dashboard-v2/src/html/spa.ts

key-decisions:
  - "Sidebar is pure HTML/CSS (position: fixed) outside SVG -- avoids zoom-transform issues, enables scrollable content"
  - "rerenderNodes() function handles full D3 enter/exit/merge join for dynamic node add/remove"
  - "nodeElements and linkElements promoted to module-level globals for rerender access"
  - "Intra-cluster links (distance 15, strength 0.8) keep declaration nodes tightly grouped"
  - "Declaration nodes capped at 12 visible with summary node for large files"
  - "Ripple cascade uses reverse adjacency (target -> importers) matching edge semantics"
  - "Animation functions exposed globally (window._*) for WebSocket integration and console testing"

patterns-established:
  - "renderSorryItem() builds interactive sorry entries with togglable detail panels"
  - "showSidebar(node, mode) supports both 'file' and 'declaration' modes"
  - "expandNode/collapseNode create/remove declaration nodes with proper clipPath management"
  - "createClipForNode() with _nextClipIndex for dynamic clipPath allocation"

requirements-completed: [GRAPH-03, GRAPH-04, GRAPH-05]

# Metrics
duration: 6min
completed: 2026-03-15
---

# Phase 2 Plan 2: Detail Sidebar, Expand/Collapse, and Animation Choreography Summary

**Interactive click-to-expand file nodes into declaration clusters, detail sidebar with sorry metadata and inline expansion, and animation choreography (fill transitions, ripple cascade, amber pulse)**

## Performance

- **Duration:** 6 min
- **Started:** 2026-03-15T04:10:43Z
- **Completed:** 2026-03-15T04:16:45Z
- **Tasks:** 3
- **Files modified:** 1

## Accomplishments
- Detail sidebar opens on node click showing file overview (phase, declarations, fill ratio) or declaration-specific details with pre-expanded sorry metadata
- Click-to-expand replaces file nodes with clustered declaration-level nodes showing individual sorry status (red/green dots)
- Three animation functions ready for WebSocket integration: fill transition (1.5s clipPath animation), ripple cascade (BFS edge glow+color+thickness), and amber pulse for in-progress nodes
- Full dismiss support: X button, Escape key, SVG background click
- Expand/collapse with proper simulation restart and force reconfiguration

## Task Commits

Each task was committed atomically:

1. **Task 1: Click-to-inspect detail sidebar with sorry list and inline expansion** - `047c54c` (feat)
2. **Task 2: Animation choreography -- fill transitions, ripple cascade, amber pulse** - `da7f89f` (feat)
3. **Task 3: Click-to-expand -- file nodes expand into declaration-level node clusters** - `bb5a567` (feat)

## Files Created/Modified
- `dashboard-v2/src/html/spa.ts` - Added sidebar HTML/CSS, showSidebar/hideSidebar functions, renderSorryItem, expandNode/collapseNode, rerenderNodes, animateFillTransition, triggerRipple, updateNodeStatus, double-click handler, SVG background click dismiss

## Decisions Made
- Sidebar positioned with CSS `position: fixed` outside the SVG rather than as SVG foreignObject -- this avoids zoom-transform issues and provides native scrolling for long sorry lists
- Promoted `nodeElements` and `linkElements` from `initGraph`-local variables to module-level globals so that `rerenderNodes()` can update D3 selections after expand/collapse
- Added `_nextClipIndex` counter for dynamic clipPath allocation when creating declaration nodes
- Intra-cluster links with `distance(15).strength(0.8)` keep declaration nodes tightly grouped at the original file node position
- Ripple cascade traverses reverse adjacency (target -> source/importers) matching the edge semantics where source depends on target
- All functions exposed on `window` object for both WebSocket handler integration (Plan 02-03) and interactive console testing

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Promoted local variables to globals for rerender access**
- **Found during:** Task 3 (expand/collapse implementation)
- **Issue:** `nodeElements` and `linkElements` were local to `initGraph()`, making it impossible for `rerenderNodes()` to update them
- **Fix:** Moved declarations to module-level scope and changed `var` to direct assignment inside `initGraph()`
- **Files modified:** dashboard-v2/src/html/spa.ts
- **Verification:** TypeScript compiles clean, expand/collapse can update node selections
- **Committed in:** bb5a567 (Task 3 commit)

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Necessary architectural adjustment for dynamic node management. No scope creep.

## Issues Encountered
None -- template literal escaping continued to work correctly with `var`/function syntax and string concatenation.

## User Setup Required
None -- no external service configuration required.

## Next Phase Readiness
- Graph now supports click-to-expand, sidebar inspection, and animation functions
- Ready for Plan 02-03 (WebSocket real-time updates) to connect events to animation functions
- All animation functions callable from browser console for immediate testing:
  - `window._expandNode(window._graphNodes[0])` -- expand first file node
  - `window._collapseNode(window._graphNodes[0].id)` -- collapse it back
  - `window._animateFillTransition(window._graphNodes[0], 1500)` -- test fill transition
  - `window._triggerRipple(window._graphNodes[0].id)` -- test ripple cascade

## Self-Check: PASSED

- [x] dashboard-v2/src/html/spa.ts exists
- [x] 02-02-SUMMARY.md exists
- [x] Commit 047c54c exists (Task 1: sidebar)
- [x] Commit da7f89f exists (Task 2: animations)
- [x] Commit bb5a567 exists (Task 3: expand/collapse)
- [x] TypeScript compiles clean (npx tsc --noEmit)

---
*Phase: 02-dependency-graph*
*Completed: 2026-03-15*
