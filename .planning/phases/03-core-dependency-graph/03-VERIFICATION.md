---
phase: 03-core-dependency-graph
verified: 2026-04-07T00:00:00Z
status: human_needed
score: 2/3 must-haves verified (SC3 requires human)
human_verification:
  - test: "Navigate to the Graph tab in a running Studio instance (docker compose up or trunk serve), zoom in from overview, verify 650+ nodes render with 5 status colors and 4 shapes, edges route correctly"
    expected: "All nodes visible as colored dots at overview zoom; at mid-zoom, shapes (circle=theorem, rect=def, diamond=instance, hexagon=axiom) and truncated labels appear; at detail zoom, full labels, bezier edges, and dual-encoding patterns (dashed/crosshatch/stripes/dotted) are readable"
    why_human: "Graph layout correctness at scale, readability of labels at each zoom level, and edge routing quality cannot be verified programmatically -- requires visual inspection in a running browser"
  - test: "Click any node in the graph, confirm the right panel shows all 6 sections per UI-SPEC C-08"
    expected: "Header with name/type/status badges, type signature (if available), dependencies list with cyan clickable links, dependents list, attempt history (if sorry-db entry exists), blocker classification (if tagged)"
    why_human: "Detail panel section rendering and click-through navigation chain (click dep -> graph pans -> panel updates) requires a running browser with live data"
  - test: "Verify live update: make a change to .sorry-db or a .lean file, confirm graph node animates"
    expected: "Status-only change produces 500ms color transition + 1.0->1.3->1.0 scale pulse; structural change produces incremental re-layout with 400ms position animation and 300ms node fade-in"
    why_human: "WebSocket animation behavior requires a running server pushing file change events to a live browser"
---

# Phase 3: Core Dependency Graph Verification Report

**Phase Goal:** Users can navigate the project's declaration structure through an interactive 2D dependency graph with proof-state coloring
**Verified:** 2026-04-07
**Status:** human_needed
**Re-verification:** No -- initial verification

## Goal Achievement

### Observable Truths (Roadmap Success Criteria)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| SC1 | User sees a 2D layered DAG of all project declarations with status coloring (5 states: proved, sorry, ready, blocked, stuck) | ? HUMAN_NEEDED | All infrastructure verified: graph_data.rs structs, graph_builder.rs scanner, GET /api/graph, graph-island.js with 5 colors (#22c55e/#3b82f6/#ef4444/#eab308/#6b7280), dual-encoding SVG patterns, Leptos GraphIsland wired to signal; requires browser to confirm actual render |
| SC2 | User can click any node to see its type signature, proof status, dependencies, dependents, attempt history, and blocker classification in a detail panel | ? HUMAN_NEEDED | GraphNodeDetail (371 lines) implements all 6 sections; click-through via select_node(); SelectedItem::GraphNode variant in store; layout.rs routes to GraphNodeDetail on graph click; requires browser to confirm interaction chain |
| SC3 | Graph layout renders correctly for PhysProof's 650+ declaration set with readable node labels and edge routing | ? HUMAN_NEEDED | coordGreedy layout used (not coordQuad); 3 progressive disclosure zoom levels implemented; esbuild bundle builds cleanly at 160KB; 03-04 Plan 04 Task 2 (human visual verification) explicitly flagged as pending |

**Score:** Automated checks 3/3 passed; all 3 truths require human visual confirmation

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `src/data/graph_data.rs` | DependencyGraph, GraphNode, GraphEdge structs with Serialize/Deserialize | VERIFIED | 58 lines; all 3 structs present with correct fields |
| `src/server/graph_builder.rs` | Declaration scanner, import scanner, graph builder, status derivation, inline tests | VERIFIED | 388 lines; all 4 public functions present; 9 inline tests all pass |
| `src/server/api.rs` | GET /api/graph endpoint | VERIFIED | `/api/graph` route registered; `get_graph` handler with 5000-node DoS cap |
| `src/data/mod.rs` | `pub mod graph_data;` | VERIFIED | Line 5 |
| `src/server/mod.rs` | `pub mod graph_builder;` | VERIFIED | Line 3 |
| `js/graph-island.js` | d3-dag rendering engine with 8 interop functions | VERIFIED | 1521 lines; all 8 functions exported: initGraph, updateGraphData, setHighlightedNodes, selectNode, clearSelection, fitToView, focusNode, registerCallbacks |
| `js/package.json` | npm dependencies d3-dag, d3-zoom, d3-selection, d3-scale, d3-ease, d3-transition | VERIFIED | All dependencies at specified versions |
| `js/esbuild.config.mjs` | JS bundler configuration | VERIFIED | IIFE format with globalName "GraphIsland" |
| `js/dist/graph-island.bundle.js` | Built bundle | VERIFIED (build-time) | Gitignored (expected); `npm install && node esbuild.config.mjs` produces 160KB bundle with no errors |
| `src/client/components/graph/mod.rs` | Graph root component | VERIFIED | 124 lines; `pub fn Graph`; fetches `/api/graph` on mount via spawn_local |
| `src/client/components/graph/graph_island.rs` | JS Island wrapper | VERIFIED | 134 lines; `wasm_bindgen(js_namespace = GraphIsland)` for all 8 functions; NodeRef; Effect chain to updateGraphData |
| `src/client/components/graph/search_bar.rs` | Search input + filter chips | VERIFIED | 324 lines; 150ms debounce; setHighlightedNodes call; status/module/type filter chip groups |
| `src/client/components/graph/graph_detail.rs` | Right panel detail view | VERIFIED | 371 lines; all 6 sections; click-through via select_node(); aria-live; AttemptTimeline reuse |
| `src/client/store.rs` | GraphNode variant, graph_data signal | VERIFIED | `GraphNode(String)` in SelectedItem; 4 newtype signal wrappers; DependencyGraph signal in provide_app_store |
| `src/server/ws.rs` | Server pushes graph_update on file change | VERIFIED | `broadcast_graph_update`; `rebuild_graph` helper; file change handlers call it for .sorry-db, .contagion-db, .lean events |
| `src/client/ws_client.rs` | WebSocket handler for graph_update | VERIFIED | `graph_update` match arm; DependencyGraph import; graph_data signal update |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `src/server/graph_builder.rs` | `src/data/graph_data.rs` | uses DependencyGraph struct | WIRED | `use crate::data::graph_data::{DependencyGraph, GraphEdge, GraphNode}` |
| `src/server/api.rs` | `src/server/graph_builder.rs` | calls build_dependency_graph | WIRED | `graph_builder::build_dependency_graph` at api.rs line 134 |
| `js/graph-island.js` | d3-dag | `import { graphStratify, sugiyama, coordGreedy... }` | WIRED | coordGreedy confirmed at line 6 and used at line 782 |
| `js/graph-island.js` | d3-zoom | `import { zoom, zoomIdentity }` | WIRED | Line 7 |
| `src/client/components/graph/graph_island.rs` | `js/graph-island.js` | wasm_bindgen extern C functions | WIRED | `#[wasm_bindgen(js_namespace = GraphIsland)]` for all 8 functions |
| `src/client/components/graph/graph_detail.rs` | `js/graph-island.js` | selectNode call on click-through | WIRED | `use super::graph_island::select_node; ... select_node(&click_name)` |
| `src/client/components/layout.rs` | `src/client/components/graph/mod.rs` | TabId::Graph renders Graph component | WIRED | CSS display toggle at line 227; `graph::Graph` imported at line 36 |
| `src/client/components/layout.rs` | `graph/graph_detail.rs` | SelectedItem::GraphNode match | WIRED | Line 345: `Some(SelectedItem::GraphNode(ref name)) => view! { <GraphNodeDetail ... /> }` |
| `src/server/ws.rs` | `src/server/graph_builder.rs` | rebuild graph on file change | WIRED | `build_dependency_graph` in `rebuild_graph` helper |
| `src/client/ws_client.rs` | `js/graph-island.js` | updateGraphData call via signal Effect | WIRED | graph_update arm sets graph_data signal; GraphIsland Effect calls update_graph_data |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `graph/mod.rs` (Graph component) | `graph_data: RwSignal<Option<DependencyGraph>>` | `fetch_graph_data()` -> `GET /api/graph` -> `graph_builder::build_dependency_graph` -> walks .lean files + merges sorry_db + contagion_db | Yes -- filesystem scan with sorry-db merge | FLOWING |
| `graph/graph_island.rs` (GraphIsland) | `graph_data: Signal<Option<DependencyGraph>>` | Passed from Graph parent; Effect calls `update_graph_data(json)` | Yes -- JSON serialized from real DependencyGraph | FLOWING |
| `graph/graph_detail.rs` (GraphNodeDetail) | `node: Signal<Option<GraphNode>>` | Derived from graph_data signal via node name lookup | Yes -- from real DependencyGraph.nodes | FLOWING |
| `ws_client.rs` live update | `graph_data_signal` | WebSocket `graph_update` message -> rebuild_graph -> real filesystem + db scan | Yes -- same build_dependency_graph as REST | FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| All graph inline tests pass | `cargo test --features server` | 20/20 pass (9 graph-specific: scan_declarations x4, scan_imports x2, derive_proof_status x2, dependent_count x1) | PASS |
| Server compiles with graph endpoint | `cargo check --features server` | Clean (0 errors) | PASS |
| WASM client compiles with graph components | `cargo check --features client --target wasm32-unknown-unknown` | Clean (1 unused import warning, no errors) | PASS |
| JS bundle builds from graph-island.js | `cd js && npm install && node esbuild.config.mjs` | 160KB bundle, no errors | PASS |
| 8 interop functions exported | `grep "export function"` | initGraph, updateGraphData, setHighlightedNodes, selectNode, clearSelection, fitToView, focusNode, registerCallbacks all present | PASS |
| coordGreedy used (not coordQuad) | `grep "coordGreedy" graph-island.js` | Present at import (line 6) and layout (line 782) | PASS |
| Bundle is non-empty | file size check | 160,322 bytes | PASS |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|------------|-------------|--------|----------|
| GRAPH-01 | 03-01, 03-02, 03-03, 03-04 | User sees a 2D layered DAG with 5-state status coloring | AUTOMATED_VERIFIED / HUMAN_NEEDED_FOR_VISUAL | All infrastructure wired; visual confirmation pending |
| GRAPH-02 | 03-01, 03-03 | User can click any node to inspect its details | AUTOMATED_VERIFIED / HUMAN_NEEDED_FOR_VISUAL | GraphNodeDetail implements all 6 required sections; wired into layout |

**Orphaned requirements check:** REQUIREMENTS.md maps GRAPH-03 through GRAPH-07 to Phase 4, not Phase 3. No orphaned requirements for this phase.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `graph/search_bar.rs` | 201-202 | `placeholder=` attribute | Info | HTML input placeholder attribute -- not a stub, correct usage |
| `js/graph-island.js` | 1362, 1385 | `return null` | Info | Early returns in d3 accessor functions (filter + datum null-checks) -- not stubs, intentional |

No blocker anti-patterns found. No TODO/FIXME/stub patterns in any phase 3 files.

### Human Verification Required

#### 1. Graph Renders Correctly at 650+ Nodes

**Test:** Start Studio (`docker compose up` or `trunk serve`), navigate to the Graph tab, verify the initial view shows all ~650 nodes color-coded (green majority for proved, blue/red/yellow/gray for others). Scroll to zoom in through the 3 progressive disclosure levels.
**Expected:**
- Overview zoom: colored 6px dots, no labels, no edges
- Mid-zoom: shapes appear (circles for theorems/lemmas, rects for defs, diamonds for instances, hexagons for axioms), truncated labels visible at 11px, edges fade in at 60% opacity
- Detail zoom: full labels at 13px, full edges, dual-encoding patterns visible (dashed border on ready nodes, crosshatch on blocked, diagonal stripes on stuck, dotted on sorry)
- Total render time under 2 seconds from tab switch
**Why human:** Graph layout correctness, label readability, edge routing quality, and performance at scale cannot be verified programmatically.

#### 2. Node Click and Detail Panel

**Test:** Click any node in the graph. Verify the right panel updates with all 6 sections. Then click a dependency name in the panel.
**Expected:**
- Selection: cyan (#00d4ff) accent ring on clicked node; direct dependencies and dependents at full opacity; all others dimmed to 20%
- Right panel: header (name + kind badge + status badge), type signature section (if applicable), Dependencies (N) with cyan clickable names, Dependents (N) with cyan clickable names, Attempt History (if sorry-db entry exists), Blocker section (if tagged)
- Click-through: clicking a dependency name pans the graph to that node, selects it, and updates the detail panel
**Why human:** The full interaction chain (JS click callback -> Leptos SelectedItem signal -> GraphNodeDetail render -> select_node JS call -> graph pan) requires a running browser.

#### 3. Live WebSocket Graph Updates with Animation

**Test:** With Studio running, make a status change in the .sorry-db file (e.g., change a `status: open` to `status: done`). Watch the graph for the animation.
**Expected:**
- Status-only change: affected node color transitions over 500ms ease; node pulses from scale 1.0 to 1.3 and back to 1.0 over 500ms
- No re-layout occurs for status-only changes
**Why human:** WebSocket animation requires a live server with file watcher running and a browser to observe the 500ms transition.

#### 4. Minimap, Keyboard Navigation, Tab Persistence

**Test:** (a) Check minimap in bottom-right corner. (b) Press Home key to fit all. (c) Switch to Dashboard tab and back to Graph.
**Expected:**
- Minimap: 160x120px panel with 2px colored dots for all nodes; cyan rectangle showing current viewport; click navigates main canvas
- Home key: graph fits to viewport with 20px padding and 200ms smooth transition
- Tab switch and back: zoom/pan state preserved (not reset to fit-all)
**Why human:** CSS layout, keyboard event handling, and preserved JS state across Leptos tab switches require visual inspection.

### Gaps Summary

No functional gaps found. All artifacts exist, are substantive (non-stub), are wired into the component tree, and data flows from real sources (filesystem scan + sorry-db merge).

The phase 04 SUMMARY explicitly documented Task 2 (human visual verification, 13-item checklist) as "CHECKPOINT (human-verify, pending)." This is the only item blocking a full `passed` status. All automated checks pass cleanly.

---

_Verified: 2026-04-07_
_Verifier: Claude (gsd-verifier)_
