---
phase: 03-core-dependency-graph
plan: 03
subsystem: ui
tags: [leptos, wasm-bindgen, d3-dag, js-island, search, filter-chips, detail-panel]

# Dependency graph
requires:
  - phase: 01-foundation-data-layer
    provides: "IDE panel layout, tab system, SelectedItem store, tailwind color tokens"
  - phase: 03-core-dependency-graph
    plan: 01
    provides: "DependencyGraph, GraphNode, GraphEdge data model, GET /api/graph endpoint"
  - phase: 03-core-dependency-graph
    plan: 02
    provides: "d3-dag rendering engine with 8 interop functions, IIFE bundle"
provides:
  - "GraphIsland Leptos component wrapping d3-dag via wasm-bindgen"
  - "GraphSearchBar with 150ms debounce, status/module/type filter chips"
  - "GraphNodeDetail right panel with click-through navigation"
  - "SelectedItem::GraphNode variant connecting graph to right panel"
  - "CSS visibility toggle for d3 state persistence across tab switches"
  - "Graph data fetch from /api/graph on mount"
affects: [03-core-dependency-graph, 04-contagion-overlay, 05-lean4-editor]

# Tech tracking
tech-stack:
  added: []
  patterns: [wasm-bindgen js_namespace for IIFE bridge, Signal::derive for non-PartialEq types, CSS display toggle for JS island state persistence, newtype wrapper signals for Leptos context disambiguation]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/client/components/graph/mod.rs
    - dashboard/.planning/physproof-studio/src/client/components/graph/graph_island.rs
    - dashboard/.planning/physproof-studio/src/client/components/graph/search_bar.rs
    - dashboard/.planning/physproof-studio/src/client/components/graph/graph_detail.rs
  modified:
    - dashboard/.planning/physproof-studio/src/client/store.rs
    - dashboard/.planning/physproof-studio/src/client/components/mod.rs
    - dashboard/.planning/physproof-studio/src/client/components/layout.rs

key-decisions:
  - "wasm_bindgen(js_namespace = GraphIsland) for IIFE bundle access instead of module import"
  - "Signal::derive instead of Memo for GraphNode and SorryEntry lookups (neither implements PartialEq)"
  - "Newtype wrapper signals (GraphSearchQuery, GraphStatusFilter, etc.) for Leptos context disambiguation"
  - "CSS display toggle (not conditional rendering) for Graph tab to preserve d3 zoom/pan state"
  - "Closure::forget for JS callbacks (leaked intentionally for app-lifetime persistence)"

patterns-established:
  - "JS Island bridge: wasm_bindgen(js_namespace = X) for IIFE globals"
  - "Non-PartialEq signal: Signal::derive instead of Memo when type lacks PartialEq"
  - "Tab persistence: CSS display toggle wrapping always-mounted JS island components"
  - "Click-through navigation: select_node() JS call triggers callback chain back into Leptos store"

requirements-completed: [GRAPH-01, GRAPH-02]

# Metrics
duration: 10min
completed: 2026-04-08
---

# Phase 3 Plan 03: Leptos Graph Components Summary

**Leptos graph tab with JS island d3-dag wrapper, search bar with 150ms debounce and 3 filter chip groups, node detail panel with 6 sections and click-through navigation, CSS visibility toggle for tab persistence**

## Performance

- **Duration:** 10 min
- **Started:** 2026-04-08T15:11:35Z
- **Completed:** 2026-04-08T15:22:28Z
- **Tasks:** 2
- **Files modified:** 7

## Accomplishments
- Graph tab replaces GraphPlaceholder with real d3-dag visualization via wasm-bindgen JS island bridge
- Search bar with 150ms debounce, status/module/type filter chips AND-combining with text search
- Node detail panel with all 6 UI-SPEC C-08 sections: header, type signature, dependencies, dependents, attempt history, blocker classification
- Click-through navigation: clicking dependency/dependent name pans graph and updates detail panel
- CSS visibility toggle preserves d3 zoom/pan state across tab switches (Pitfall 4)
- SelectedItem::GraphNode variant connects graph clicks to right panel

## Task Commits

Each task was committed atomically:

1. **Task 1: Create graph components and wire into layout** - `80ce45a4` (feat)
2. **Task 2: Create graph node detail panel with click-through navigation** - `93694312` (feat)

## Files Created/Modified
- `src/client/components/graph/mod.rs` (124 lines) - Graph root component with /api/graph fetch, loading/error states
- `src/client/components/graph/graph_island.rs` (134 lines) - JS Island wrapper with 8 wasm-bindgen extern declarations, callback registration
- `src/client/components/graph/search_bar.rs` (324 lines) - Search input with 150ms debounce, FilterChipGroup for status/module/type
- `src/client/components/graph/graph_detail.rs` (371 lines) - 6-section detail panel with click-through navigation and AttemptTimeline reuse
- `src/client/store.rs` - Added GraphNode variant, 4 newtype signal wrappers, 5 graph context signals
- `src/client/components/mod.rs` - Added `pub mod graph;`
- `src/client/components/layout.rs` - CSS visibility toggle, Graph import, GraphNode right panel match

## Decisions Made
- **wasm_bindgen js_namespace for IIFE:** The d3-dag bundle is an IIFE with `globalName: "GraphIsland"`, so functions are on `window.GraphIsland`. Used `#[wasm_bindgen(js_namespace = GraphIsland)]` for clean interop instead of module import.
- **Signal::derive for non-PartialEq types:** GraphNode and SorryEntry don't implement PartialEq, which Memo requires. Used Signal::derive (no equality check needed) for those lookups.
- **Newtype wrappers for graph signals:** Leptos context uses type identity. Created GraphSearchQuery, GraphStatusFilter, GraphTypeFilter, GraphModuleFilter newtypes to disambiguate Option<String> signals.
- **Closure::forget for JS callbacks:** The 3 callbacks registered with the JS graph engine must live for the entire app session. Intentionally leaked via .forget() rather than storing in a signal.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Fixed deprecated web_sys API methods**
- **Found during:** Task 1 (cargo check)
- **Issue:** `RequestInit::method()` and `RequestInit::mode()` deprecated in web-sys 0.3; replaced with `set_method()` and `set_mode()`
- **Fix:** Updated to non-deprecated setter methods
- **Files modified:** src/client/components/graph/mod.rs
- **Committed in:** 80ce45a4

**2. [Rule 3 - Blocking] Fixed ownership error in FilterChipGroup**
- **Found during:** Task 1 (cargo check)
- **Issue:** `opt_display` String moved by `format!()` macro before being used as button text content
- **Fix:** Pre-computed `opt_label` and `opt_text` variables before the view! macro
- **Files modified:** src/client/components/graph/search_bar.rs
- **Committed in:** 80ce45a4

**3. [Rule 3 - Blocking] Fixed Memo PartialEq requirement for GraphNode and SorryEntry**
- **Found during:** Task 2 (cargo check)
- **Issue:** Memo::new requires T: PartialEq, but GraphNode and SorryEntry don't implement it
- **Fix:** Replaced Memo with Signal::derive for those two lookups
- **Files modified:** src/client/components/graph/graph_detail.rs
- **Committed in:** 93694312

---

**Total deviations:** 3 auto-fixed (3 blocking issues)
**Impact on plan:** All auto-fixes necessary for compilation. No scope creep.

## Issues Encountered
- Git worktree was removed during rebase; work had to be redone in the main repo on a new branch. No code was lost since changes hadn't been committed yet.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- All Leptos graph components complete and WASM-compiled
- Graph tab fully wired: data fetch -> d3-dag render -> search/filter -> detail panel -> click-through navigation
- Ready for Plan 04 (if any remaining graph polish) or Phase 4 contagion overlay integration
- The `setHighlightedNodes` and `selectNode` APIs are exercised from both search_bar.rs and graph_detail.rs

## Self-Check: PASSED

- [x] graph/mod.rs exists (124 lines)
- [x] graph/graph_island.rs exists (134 lines)
- [x] graph/search_bar.rs exists (324 lines)
- [x] graph/graph_detail.rs exists (371 lines)
- [x] Commit 80ce45a4 verified in git log
- [x] Commit 93694312 verified in git log
- [x] WASM compilation succeeds with no errors

---
*Phase: 03-core-dependency-graph*
*Completed: 2026-04-08*
