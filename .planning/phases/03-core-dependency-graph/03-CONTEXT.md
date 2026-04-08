# Phase 3: Core Dependency Graph - Context

**Gathered:** 2026-04-07
**Status:** Ready for planning

<domain>
## Phase Boundary

Interactive 2D layered DAG of all project declarations with proof-state coloring, click-to-inspect detail panel, search/filter navigation, and accessibility-safe visual encoding. Replaces `GraphPlaceholder` from Phase 1 with a real d3-dag powered graph in the main tab area.

</domain>

<decisions>
## Implementation Decisions

### Node Granularity
- **D-01:** Declaration-level nodes — every theorem, def, lemma, instance is its own node (~650 nodes for PhysProof). Matches sorry-db granularity exactly.
- **D-02:** Full declaration-level dependency edges — edges represent actual usage (theorem A references lemma B), not just file-level imports. Data comes from sorry-db's `blocks`/`blockedBy` fields merged with import analysis.

### Data Pipeline
- **D-03:** Self-contained Rust parser — scan .lean files for declarations + imports, merge with .sorry-db for proof status per declaration, merge with .contagion-db for poison graph. No dependency on `lake` or Lean toolchain for graph generation.
- **D-04:** Data served via Axum REST endpoint. d3-dag renders client-side from the served JSON.

### Graph Navigation
- **D-05:** Search bar at top with fuzzy match on declaration names. Filter chips below for module, proof status, blocker type, difficulty. Same filter chip pattern as Phase 2's sorry table for visual consistency.
- **D-06:** Search/filter highlights matching nodes, dims non-matching to ~20% opacity.
- **D-07:** Click a node → neighborhood highlighting: selected node + direct dependencies and dependents highlighted, rest dimmed to ~20%. Click empty space to deselect.
- **D-08:** Corner minimap in bottom-right showing full graph thumbnail with viewport indicator. Click/drag on minimap to navigate.
- **D-09:** Mouse + keyboard controls: scroll to zoom, drag to pan, +/- for zoom, arrow keys for pan, Home to fit-all, F to focus selected node.

### Node Inspect Panel
- **D-10:** Unified detail panel — same right panel component shared between graph and sorry table (Phase 2). Click a node in the graph OR a row in the sorry table → same panel appears. Sections: type signature, status badge, dependency/dependent lists, attempt history timeline, blocker classification.
- **D-11:** Click-through navigation — clicking a dependency/dependent name in the detail panel pans the graph to that node, selects it, and updates the detail panel. Enables walking the dependency chain.

### Initial View
- **D-12:** Full project fit-to-screen on first load. All 650 nodes rendered and zoomed to fit the viewport. Color-coded by proof state for immediate health overview.
- **D-13:** Three zoom levels with progressive disclosure:
  - Overview: colored dots only, no labels, no edges
  - Mid-zoom: truncated labels appear, edges fade in
  - Detail: full labels, full edges, shapes visible

### Edge Rendering
- **D-14:** Smooth curved bezier edges (d3-dag Sugiyama layout natural output). Edge color: subtle gray, not competing with node colors. Selected path edges: cyan accent.
- **D-15:** Edges hidden at overview zoom, fade in at mid-zoom threshold. Dots-only overview keeps the mission control view clean.

### Node Visual Encoding
- **D-16:** Shape encodes declaration type: circle = theorem/lemma, rectangle = def, diamond = instance, hexagon = axiom. Shapes collapse to dots at overview zoom, distinctive at mid-zoom.
- **D-17:** Size encodes importance (dependent count). Nodes with more dependents are larger — YangMillsMassGap and GrandUnification would be the largest nodes.

### Live Updates
- **D-18:** Status changes (sorry proved) animate color transition only — node pulses, color fades from old to new state over ~0.5s. No re-layout. Position and edges unchanged.
- **D-19:** Structural changes (new declaration added) trigger incremental re-layout with smooth position animation.

### Accessibility
- **D-20:** Dual encoding for all 5 proof states — color AND pattern/border:
  - proved = green + solid fill
  - ready = blue + dashed border
  - blocked = red + crosshatch
  - stuck = yellow + diagonal stripes
  - sorry = gray + dotted border
  All distinguishable in grayscale. Color-blind safe palette.

### Claude's Discretion
- d3-dag Sugiyama layout parameters (layer spacing, node spacing)
- Exact zoom thresholds for label/edge appearance
- Minimap rendering implementation (canvas vs. SVG)
- Edge animation easing curves
- Tooltip styling and hover delay
- Node pulse animation timing and intensity
- Search debounce timing
- Filter chip color scheme

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 1 Assets (reuse these)
- `dashboard/.planning/physproof-studio/src/client/components/placeholder.rs` — `GraphPlaceholder` component to replace with real graph
- `dashboard/.planning/physproof-studio/src/client/components/layout.rs` — IDE panel layout (graph renders in main tab area, detail in right panel)
- `dashboard/.planning/physproof-studio/src/client/store.rs` — Reactive signals to extend with graph data signals
- `dashboard/.planning/physproof-studio/src/data/sorry_db.rs` — SorryDb, SorryEntry structs (data contract for node metadata)
- `dashboard/.planning/physproof-studio/src/data/contagion_db.rs` — ContagionDb (contagion depth, poison graph)

### Phase 2 Assets (integrate with)
- Phase 2's unified detail panel — graph click and sorry table click share the same right-panel component. Phase 3 extends it with dependency/dependent lists and graph navigation links.

### Design Contract
- `.planning/phases/01-foundation-data-layer/01-UI-SPEC.md` — Color tokens, spacing, typography, panel dimensions. All Phase 3 UI must follow this spec.

### Phase 1 Context (decisions to honor)
- `.planning/phases/01-foundation-data-layer/01-CONTEXT.md` — D-01 (IDE-style panels), D-02 (landing split), D-04 (tabbed workspace), D-08/D-09 (deep space palette, 5-state colors)

### Phase 2 Context (decisions to honor)
- `.planning/phases/02-proof-dashboard/02-CONTEXT.md` — D-04 (filter chips pattern), D-08 (side panel display)

### Research
- `.planning/research/STACK.md` — d3-dag for 2D Sugiyama layout, wasm-bindgen JS interop pattern
- `.planning/research/ARCHITECTURE.md` — JS Island pattern for d3-dag (Leptos NodeRef container, JS library owns contents)
- `.planning/research/PITFALLS.md` — Pitfall 5 (force-graph scaling): start with 2D DAG (deterministic O(n), not iterative O(n^2))
- `.planning/research/FEATURES.md` — Feature landscape: 2D DAG is more useful for planning than 3D

### Data Formats
- `.sorry-db` — Per-sorry entries with `blocks`/`blockedBy` fields for dependency edges, plus status, difficulty, attempts
- `.contagion-db` — `sorry_definitions` + `downstream_poisoned` graph for contagion overlay data

### Existing Graph Reference
- `dashboard/src/views/graph.js` — Existing Cloudflare Worker graph rendering (different stack but same data concepts)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `GraphPlaceholder` in `placeholder.rs` — direct replacement target; already wired into the tab system
- `store.rs` reactive signals — extend with `RwSignal<Option<DependencyGraph>>` for graph data
- Phase 2's detail panel component — extend with dependency/dependent list sections and click-to-navigate links
- `ws_client.rs` WebSocket handler — extends to push graph data updates
- `api.rs` REST endpoints — add `/api/graph` endpoint for full dependency graph JSON

### Established Patterns
- JS Island pattern from research: Leptos owns container div via NodeRef, d3-dag owns rendering inside it, communication via wasm-bindgen
- Filter chip pattern from Phase 2's sorry table — reuse for graph search/filter UI
- Deep space color tokens from `tailwind.css` — 25 color tokens for consistent theming

### Integration Points
- Graph replaces `GraphPlaceholder` in the tab content area (layout.rs `TabId::Graph`)
- Detail panel renders in existing right panel slot (shared with Phase 2's attempt history)
- Graph data pipeline: Rust parser → Axum REST → d3-dag client render
- File watcher from Phase 1 triggers graph data refresh on .lean or .sorry-db changes

</code_context>

<specifics>
## Specific Ideas

- Mission control overview: seeing all 650 nodes color-coded at a glance should answer "how healthy is my project?" instantly
- Walking the dependency chain via click-through navigation is the key exploration workflow — click a node, see what it depends on, click through to trace the full chain to YangMillsMassGap
- Dual encoding (color + pattern) ensures the graph is usable for everyone, not just people who can distinguish red from green
- The graph should feel alive — when a sorry gets proved during a session, the node smoothly transitions to green with a celebratory pulse

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 03-core-dependency-graph*
*Context gathered: 2026-04-07*
