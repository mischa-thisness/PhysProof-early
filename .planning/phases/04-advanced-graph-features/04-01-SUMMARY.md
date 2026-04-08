---
phase: 04-advanced-graph-features
plan: 01
subsystem: api
tags: [rust, serde, bfs, regex, graph, contagion, mathlib]

requires:
  - phase: 03-core-dependency-graph
    provides: "graph_builder.rs scanner, graph_data.rs model, api.rs endpoint, ws.rs broadcast"
provides:
  - "scan_mathlib_imports() extracts Mathlib.* imports from .lean files"
  - "compute_critical_paths() BFS from mass gap targets to open sorrys"
  - "resolve_transitive_contagion() full transitive infection chain resolution"
  - "Extended DependencyGraph with critical_paths, is_mathlib, contagion_source fields"
affects: [04-02, 04-03, 04-04]

tech-stack:
  added: []
  patterns: ["BFS reverse traversal for critical paths", "Forward edge traversal for contagion resolution", "serde(default) backward-compatible struct extension"]

key-files:
  created: []
  modified:
    - "dashboard/.planning/physproof-studio/src/data/graph_data.rs"
    - "dashboard/.planning/physproof-studio/src/server/graph_builder.rs"

key-decisions:
  - "No changes needed to api.rs or ws.rs -- extended DependencyGraph flows through serde automatically"
  - "Contagion resolution uses forward edge traversal when direct_user_names is truncated"
  - "BFS critical paths use case-insensitive substring matching for target identification"
  - "WASM client target has pre-existing compilation errors (search_bar.rs Send trait) unrelated to Phase 4 changes"

patterns-established:
  - "serde(default) for backward-compatible struct field additions"
  - "Separate scanner functions (scan_mathlib_imports) alongside existing scan_imports"
  - "resolve_transitive_contagion returns (source_map, count_map) tuple for enrichment"

requirements-completed: [GRAPH-04, GRAPH-05, GRAPH-06]

duration: 5min
completed: 2026-04-08
---

# Phase 4 Plan 01: Server-Side Data Pipeline Summary

**Extended graph_data.rs and graph_builder.rs with Mathlib import scanner, BFS critical paths to mass gap targets, and full transitive contagion chain resolution**

## Performance

- **Duration:** 5 min
- **Started:** 2026-04-08T19:30:55Z
- **Completed:** 2026-04-08T19:36:09Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- Extended DependencyGraph and GraphNode with Phase 4 fields (critical_paths, is_mathlib, mathlib_module, contagion_source, contagion_downstream_count) using #[serde(default)] for backward compatibility
- Implemented scan_mathlib_imports() with regex extraction, bare Mathlib filtering, and utility module exclusion
- Implemented compute_critical_paths() using reverse BFS from mass gap targets through dependency edges to open sorrys
- Implemented resolve_transitive_contagion() handling truncated direct_user_names via forward edge traversal and recursive transitive chain resolution
- Extended build_dependency_graph() to create deduplicated Mathlib nodes, Mathlib edges, and enriched contagion metadata
- Verified API and WebSocket paths serve extended data without code changes (serde serialization handles new fields automatically)
- All 29 library tests pass (8 new Phase 4 tests), full 43-test suite green

## Task Commits

Each task was committed atomically:

1. **Task 1: Extend data model and add Mathlib scanner + BFS critical paths** (TDD)
   - `3cdd556e` (test: failing tests for Phase 4 features -- RED)
   - `17e2af52` (feat: implement Mathlib scanner, BFS critical paths, transitive contagion -- GREEN)
2. **Task 2: Wire extended graph data through API and WebSocket** - No code changes needed; verified api.rs and ws.rs compile and serve extended DependencyGraph via serde

## Files Created/Modified
- `dashboard/.planning/physproof-studio/src/data/graph_data.rs` - Extended DependencyGraph with critical_paths field, GraphNode with is_mathlib, mathlib_module, contagion_source, contagion_downstream_count
- `dashboard/.planning/physproof-studio/src/server/graph_builder.rs` - Added scan_mathlib_imports(), compute_critical_paths(), resolve_transitive_contagion(); extended build_dependency_graph() with Mathlib nodes, edges, and contagion enrichment; 8 new tests

## Decisions Made
- No changes needed to api.rs or ws.rs: the extended DependencyGraph struct with #[serde(default)] fields flows through serde serialization automatically in both the REST endpoint and WebSocket broadcast paths
- Contagion resolution uses forward edge traversal as fallback when direct_user_names.len() < direct_users (truncation detected)
- BFS target identification uses case-insensitive substring matching on ["massgap", "mass_gap", "grandunification"] per Pitfall 6
- WASM client target has pre-existing compilation errors in search_bar.rs (Closure<dyn Fn()> Send trait bound) unrelated to Phase 4 changes -- documented as out of scope

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
- WASM compilation check (cargo check --features client --target wasm32-unknown-unknown) fails with pre-existing errors in search_bar.rs related to Send trait bounds on Closure<dyn Fn()>. These errors are in Phase 3 code and are unrelated to the Phase 4 #[serde(default)] field additions. Server target compiles cleanly.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Extended data model ready for Wave 2 integration (plans 02-04)
- scan_mathlib_imports available for graph_builder to create Mathlib nodes
- compute_critical_paths available for critical path overlay rendering
- resolve_transitive_contagion available for contagion overlay click-to-highlight
- All new fields flow through API and WebSocket automatically

## Self-Check: PASSED

All files exist, all commits verified.

---
*Phase: 04-advanced-graph-features*
*Completed: 2026-04-08*
