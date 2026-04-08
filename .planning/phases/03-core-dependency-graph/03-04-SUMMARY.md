---
phase: 03-core-dependency-graph
plan: 04
subsystem: ui
tags: [websocket, d3-dag, animation, live-update, leptos]

# Dependency graph
requires:
  - phase: 01-foundation-data-layer
    provides: "WebSocket broadcaster, file watcher, ProjectData state"
  - phase: 03-core-dependency-graph
    plan: 01
    provides: "DependencyGraph data model, graph_builder::build_dependency_graph"
  - phase: 03-core-dependency-graph
    plan: 02
    provides: "d3-dag rendering engine with updateGraphData interop"
  - phase: 03-core-dependency-graph
    plan: 03
    provides: "Leptos GraphIsland component with graph_data signal Effect"
provides:
  - "Server-side graph rebuild and broadcast on DB/Lean file changes"
  - "Client-side graph_update WebSocket message handling"
  - "Status-only animation: 500ms color transition + pulse (scale 1->1.3->1)"
  - "Structural change animation: 400ms position, 300ms fade-in for new nodes/edges"
  - "Rate-limited graph broadcasts (200ms debounce, T-03-08)"
affects: [04-contagion-overlay]

# Tech tracking
tech-stack:
  added: [d3-ease 3.0.1, d3-transition 3.0.1]
  patterns: [incremental graph update via diff detection, two-phase pulse animation via chained d3 transitions, graph rebuild helper shared between REST and WebSocket paths]

key-files:
  created: []
  modified:
    - dashboard/.planning/physproof-studio/src/server/ws.rs
    - dashboard/.planning/physproof-studio/src/client/ws_client.rs
    - dashboard/.planning/physproof-studio/js/graph-island.js
    - dashboard/.planning/physproof-studio/js/package.json

key-decisions:
  - "Split updateGraphData into 3 paths: status-only (no re-layout), structural (animated re-layout), initial (full render+fitToView)"
  - "d3-ease explicit imports for animation curves instead of relying on default linear"
  - "rebuild_graph helper in ws.rs duplicates DoS cap logic from api.rs to avoid coupling update loop to HTTP handler"

patterns-established:
  - "Incremental graph update: detect change type via node-set diff, apply minimal animation"
  - "Pulse animation: chained two-phase d3 transitions (scale up then down) for celebratory effect"

requirements-completed: [GRAPH-01]

# Metrics
duration: 4min
completed: 2026-04-08
---

# Phase 3 Plan 04: Live WebSocket Graph Updates Summary

**WebSocket-driven live graph updates with 3-path incremental rendering: status-only pulse animation (500ms), structural re-layout (400ms), and initial full render -- completing the "alive graph" experience per D-18/D-19**

## Performance

- **Duration:** 4 min
- **Started:** 2026-04-08T15:26:54Z
- **Completed:** 2026-04-08T15:30:45Z
- **Tasks:** 1/2 (Task 2 is human-verify checkpoint)
- **Files modified:** 5

## Accomplishments
- Server pushes graph_update messages on .sorry-db, .contagion-db, and .lean file changes with 200ms rate limiting
- Client receives graph updates via WebSocket, updates graph_data signal which triggers d3 re-render via Effect chain
- Three-path incremental update: status-only changes animate color+pulse without re-layout, structural changes animate positions, initial renders do full layout
- Status pulse animation: node scales 1.0->1.3->1.0 over 500ms with color transition (the "celebratory pulse" for proved sorrys)
- Structural animation: existing nodes glide to new positions (400ms ease-out), new nodes fade in (300ms), new edges fade in after nodes settle (300ms delay+300ms)

## Task Commits

Each task was committed atomically:

1. **Task 1: Wire WebSocket graph updates and add animation logic** - `ffccd08a` (feat)
2. **Task 2: Visual verification of complete graph functionality** - CHECKPOINT (human-verify, pending)

## Files Created/Modified
- `src/server/ws.rs` - Added GraphUpdate WsMessage variant, broadcast_graph_update(), rebuild_graph() helper, graph rebuild on all file change events
- `src/client/ws_client.rs` - Added graph_update match arm in onmessage handler, DependencyGraph import, graph_data_signal context
- `js/graph-island.js` - Replaced monolithic updateGraphData with detectStatusChanges, applyStatusUpdate (color+pulse), applyFullLayout (animated positions), renderGraphAnimated
- `js/package.json` - Added d3-ease 3.0.1, d3-transition 3.0.1 dependencies

## Decisions Made
- **3-path update detection:** Compare old vs new node name sets. Same set = status-only (no layout). Different set = structural (re-layout with animation). No previous data = initial (full render + fit-to-view). This avoids expensive Sugiyama re-computation on simple status changes.
- **Explicit d3-ease imports:** Used easeCubicInOut for pulse and easeCubicOut for position transitions rather than relying on default linear easing. Matches UI-SPEC C-10 animation budget.
- **rebuild_graph helper in ws.rs:** Duplicates the empty-DB fallback and DoS cap from api.rs get_graph rather than making get_graph public. Keeps the HTTP handler and WebSocket path decoupled.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Added d3-ease and d3-transition dependencies**
- **Found during:** Task 1 (JS animation implementation)
- **Issue:** The `.ease(easeInOut)` calls require explicit d3-ease imports; d3-selection alone does not export easing functions
- **Fix:** Installed d3-ease 3.0.1 and d3-transition 3.0.1, added imports
- **Files modified:** js/package.json, js/package-lock.json, js/graph-island.js
- **Committed in:** ffccd08a

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Required dependency for animation easing. No scope creep.

## Issues Encountered
None.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Live graph updates complete and wired end-to-end (server -> WebSocket -> client signal -> JS animation)
- Task 2 (human visual verification of all 13 checklist items) is pending as a checkpoint
- Phase 4 contagion overlay can build on the graph_update infrastructure for live contagion visualization

## Self-Check: PENDING

Task 2 (human-verify checkpoint) not yet completed. Self-check will be finalized after verification.
