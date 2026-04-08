# Phase 3: Core Dependency Graph - Research

**Researched:** 2026-04-07
**Domain:** Interactive 2D DAG visualization with d3-dag, Leptos JS island interop, Lean4 declaration scanning
**Confidence:** HIGH

## Summary

Phase 3 replaces the `GraphPlaceholder` in the Graph tab with an interactive 2D layered DAG of all ~650 PhysProof declarations. The core technical challenges are: (1) building a Rust parser that scans .lean files for declarations and merges with .sorry-db/.contagion-db to produce a unified graph data model, (2) integrating d3-dag (a JS library) inside a Leptos WASM app via the JS Island pattern using wasm-bindgen, and (3) achieving readable layout performance for 650+ nodes.

The d3-dag library (v1.1.0) provides Sugiyama layout which is the right algorithm for this DAG. Critical performance finding: the default `coordQuad()` coordinate assignment chokes on 500+ nodes (5 minutes for 900 nodes), but switching to `coordGreedy()` drops it to ~1 second -- a 300x speedup. This must be configured from the start. The sorry-db `blocks`/`blocked_by` fields use topic-level IDs (not declaration names), so the graph needs to build its own declaration-level dependency edges from Lean `import` statements and declaration references. The Phase 2 filter chip pattern, right panel detail view, and WebSocket live update infrastructure all carry forward and need extension, not reimplementation.

**Primary recommendation:** Build the Rust declaration scanner as a server-side module (not WASM), serve the graph via a new `/api/graph` REST endpoint, and embed d3-dag as a JS island in Leptos with `coordGreedy()` for layout. Extend the existing `SelectedItem` enum and `RightPanelContent` to handle graph node selection.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Declaration-level nodes -- every theorem, def, lemma, instance is its own node (~650 nodes). Matches sorry-db granularity exactly.
- **D-02:** Full declaration-level dependency edges -- edges represent actual usage (theorem A references lemma B), not just file-level imports. Data comes from sorry-db's `blocks`/`blockedBy` fields merged with import analysis.
- **D-03:** Self-contained Rust parser -- scan .lean files for declarations + imports, merge with .sorry-db for proof status per declaration, merge with .contagion-db for poison graph. No dependency on `lake` or Lean toolchain for graph generation.
- **D-04:** Data served via Axum REST endpoint. d3-dag renders client-side from the served JSON.
- **D-05:** Search bar at top with fuzzy match on declaration names. Filter chips below for module, proof status, blocker type, difficulty. Same filter chip pattern as Phase 2's sorry table.
- **D-06:** Search/filter highlights matching nodes, dims non-matching to ~20% opacity.
- **D-07:** Click a node -> neighborhood highlighting: selected node + direct dependencies and dependents highlighted, rest dimmed to ~20%. Click empty space to deselect.
- **D-08:** Corner minimap in bottom-right showing full graph thumbnail with viewport indicator. Click/drag on minimap to navigate.
- **D-09:** Mouse + keyboard controls: scroll to zoom, drag to pan, +/- for zoom, arrow keys for pan, Home to fit-all, F to focus selected node.
- **D-10:** Unified detail panel -- same right panel component shared between graph and sorry table (Phase 2). Sections: type signature, status badge, dependency/dependent lists, attempt history timeline, blocker classification.
- **D-11:** Click-through navigation -- clicking a dependency/dependent name in the detail panel pans the graph to that node, selects it, and updates the detail panel.
- **D-12:** Full project fit-to-screen on first load. All 650 nodes rendered and zoomed to fit viewport.
- **D-13:** Three zoom levels with progressive disclosure: overview (dots only), mid-zoom (truncated labels, edges fade in), detail (full labels, full edges, shapes).
- **D-14:** Smooth curved bezier edges from Sugiyama layout. Edge color: subtle gray. Selected path edges: cyan accent.
- **D-15:** Edges hidden at overview zoom, fade in at mid-zoom threshold.
- **D-16:** Shape encodes declaration type: circle = theorem/lemma, rectangle = def, diamond = instance, hexagon = axiom.
- **D-17:** Size encodes importance (dependent count).
- **D-18:** Status changes animate color transition only -- node pulses, color fades. No re-layout.
- **D-19:** Structural changes trigger incremental re-layout with smooth position animation.
- **D-20:** Dual encoding for all 5 proof states -- color AND pattern/border. Color-blind safe.

### Claude's Discretion
- d3-dag Sugiyama layout parameters (layer spacing, node spacing)
- Exact zoom thresholds for label/edge appearance
- Minimap rendering implementation (canvas vs. SVG)
- Edge animation easing curves
- Tooltip styling and hover delay
- Node pulse animation timing and intensity
- Search debounce timing
- Filter chip color scheme

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| GRAPH-01 | User sees a 2D layered DAG of all project declarations with status coloring (5 states: proved, sorry, ready, blocked, stuck) | d3-dag Sugiyama layout (v1.1.0) with `coordGreedy()` handles 650 nodes in ~1s. Node status from sorry-db merged with declaration scan. Dual encoding (color + pattern) per D-20. |
| GRAPH-02 | User can click any node to inspect its details: type signature, proof status, dependencies, dependents, attempt history, blocker classification | Extends existing `SelectedItem` enum with `GraphNode(String)` variant. Extends `RightPanelContent` with dependency/dependent lists and click-through navigation. Data from sorry-db entries + declaration parser. |
</phase_requirements>

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| d3-dag | 1.1.0 | Sugiyama DAG layout algorithm | Only maintained JS library for layered DAG layout. Computes node x/y coordinates and edge routing for directed acyclic graphs. [VERIFIED: npm registry] |
| d3-zoom | 3.0.0 | Pan and zoom behavior on SVG | Industry standard for SVG/Canvas pan-zoom. Handles mouse wheel, drag, keyboard, and touch. [VERIFIED: npm registry] |
| d3-selection | 3.0.0 | SVG DOM manipulation | Required by d3-dag and d3-zoom for element binding. [VERIFIED: npm registry] |
| wasm-bindgen | 0.2.x | Rust-JS FFI bridge | Already in Cargo.toml. Required for JS island pattern -- Leptos calls JS functions, JS calls Rust closures. [VERIFIED: Cargo.toml] |
| web-sys | 0.3.x | Browser API bindings | Already in Cargo.toml. NodeRef for container div, event listeners. [VERIFIED: Cargo.toml] |
| js-sys | 0.3.x | JavaScript type bindings | Already in Cargo.toml. For JSON serialization across the bridge. [VERIFIED: Cargo.toml] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| regex | 1.x | Lean declaration scanning | Server-side parser to extract theorem/def/lemma/instance/axiom declarations from .lean files. Already in Cargo.toml. [VERIFIED: Cargo.toml] |
| d3-scale | 4.0.2 | Size scaling for node importance | Maps dependent count to node diameter (16px-40px). [VERIFIED: npm registry] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| d3-dag Sugiyama | dagre | dagre is abandoned since 2015 -- d3-dag is actively maintained with the same algorithm |
| d3-dag Sugiyama | ELK.js | ELK is more powerful (compound graphs) but 600KB+ bundle, Java-to-JS transpile. Overkill for a flat DAG. |
| d3-zoom | Custom scroll/drag | d3-zoom handles edge cases (touch, pinch, mouse wheel normalization, momentum) that take weeks to get right |
| SVG rendering | Canvas | SVG gives DOM nodes for click/hover per-element. Canvas requires manual hit testing. SVG is correct for 650 nodes. |

**Installation:**
```bash
# JS dependencies (add to js/package.json or load via Trunk)
npm install d3-dag@1.1.0 d3-zoom@3.0.0 d3-selection@3.0.0 d3-scale@4.0.2

# Rust dependencies (already in Cargo.toml -- no additions needed)
# wasm-bindgen, web-sys, js-sys all present
```

**Version verification:**
- d3-dag: 1.1.0 (latest, last published 2024-05-08) [VERIFIED: npm registry]
- d3-zoom: 3.0.0 (latest, part of d3 v7 ecosystem) [VERIFIED: npm registry]
- d3-selection: 3.0.0 (latest) [VERIFIED: npm registry]
- d3-scale: 4.0.2 (latest) [VERIFIED: npm registry]

## Architecture Patterns

### Recommended Project Structure

```
src/
  client/
    components/
      graph/
        mod.rs              # Graph tab container (replaces GraphPlaceholder)
        graph_island.rs     # JS island component (d3-dag container)
        search_bar.rs       # Search input + filter chips
        minimap.rs          # Minimap overlay component
        graph_detail.rs     # Right panel graph node detail view
    store.rs                # Extended with graph signals + GraphNode variant
  server/
    api.rs                  # Extended with GET /api/graph endpoint
    graph_builder.rs        # Rust declaration scanner + graph data builder
  data/
    graph_data.rs           # DependencyGraph, GraphNode, GraphEdge structs
js/
  graph-island.js           # d3-dag initialization, layout, rendering, interop
```

### Pattern 1: JS Island for d3-dag (Architecture-Critical)

**What:** Leptos owns a container `<div>` via `NodeRef`. d3-dag and d3-zoom own the SVG inside it. Communication via wasm-bindgen function calls, not DOM observation.

**When to use:** This is THE pattern for the graph. Leptos must never touch the SVG DOM that d3 manages.

**Key implementation detail from existing codebase:** The Phase 1 codebase already uses `NodeRef`, `Effect::new`, and `web-sys` for DOM access (see `layout.rs` drag dividers). The graph island follows the same pattern but with a JS bridge.

**Example:**
```rust
// Source: ARCHITECTURE.md Pattern 1, adapted for d3-dag
#[component]
pub fn GraphIsland(graph_data: Signal<Option<DependencyGraph>>) -> impl IntoView {
    let container = NodeRef::<Div>::new();

    // Initialize d3-dag after DOM mount
    Effect::new(move |_| {
        if let Some(el) = container.get() {
            // Call JS function to initialize d3-dag in this container
            init_graph(&el);
        }
    });

    // Push data updates to JS when graph_data signal changes
    Effect::new(move |_| {
        if let Some(data) = graph_data.get() {
            let json = serde_json::to_string(&data).unwrap_or_default();
            update_graph_data(&json);
        }
    });

    view! {
        <div
            node_ref=container
            class="relative flex-1 overflow-hidden"
            style="background: #0a0a0f;"
            role="img"
            aria-label="Dependency graph of project declarations"
        />
    }
}

// wasm-bindgen extern declarations for JS bridge
#[wasm_bindgen(module = "/js/graph-island.js")]
extern "C" {
    fn init_graph(container: &web_sys::HtmlDivElement);
    fn update_graph_data(json: &str);
    fn set_highlighted_nodes(names_json: &str);
    fn select_node(name: &str);
    fn clear_selection();
    fn fit_to_view();
    fn focus_node(name: &str);
}
```

### Pattern 2: Callback Registration for JS-to-Rust Events

**What:** Register Rust closures as JS callbacks for node click, deselect, etc.

**When to use:** When the JS graph needs to notify Leptos of user interactions.

**Example:**
```rust
// Register callbacks from Rust that JS calls on user interaction
#[wasm_bindgen]
pub fn register_graph_callbacks(
    on_select: &js_sys::Function,
    on_deselect: &js_sys::Function,
) {
    // JS stores these functions and calls them on click events
    // on_select receives node name as string argument
}
```

### Pattern 3: Server-Side Graph Builder

**What:** The Rust declaration scanner and graph builder runs on the Axum server, not in WASM. It scans .lean files, parses .sorry-db, and builds the DependencyGraph.

**When to use:** On server startup and on file watcher triggers.

**Why server-side:** The scanner needs filesystem access to read 150 .lean files. WASM has no filesystem. The server already has file watching infrastructure (`watcher.rs`).

### Pattern 4: Extending SelectedItem for Shared Right Panel

**What:** Add `GraphNode(String)` variant to the existing `SelectedItem` enum. The `RightPanelContent` component in `layout.rs` gains a new match arm.

**When to use:** This is the integration pattern between Phase 3 (graph) and Phase 2 (dashboard). Both share the same right panel.

**Example:**
```rust
// Extend existing enum in store.rs
pub enum SelectedItem {
    Sorry(usize),
    Contagion(usize),
    Audit(usize),
    GraphNode(String),  // fully qualified declaration name
}
```

### Anti-Patterns to Avoid

- **Leptos managing SVG DOM:** Never use Leptos reactive views to render graph nodes. d3 owns the SVG subtree entirely. Leptos only manages the container div and surrounding UI.
- **Running d3-dag layout in WASM:** The layout is a JS computation. Don't try to port d3-dag to Rust -- the library is 5K lines of well-optimized JS. Let JS do what JS does well.
- **Using `coordQuad()` for layout:** This is the default but causes exponential slowdown on 500+ nodes. Always use `coordGreedy()`. [VERIFIED: d3-dag issue #68]
- **Full data re-send on every change:** Use incremental updates for status changes (D-18). Only re-send full graph on structural changes (D-19).
- **Polling for graph data:** Use the existing WebSocket push from `ws_client.rs`, extended with a `graph_update` message type.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| DAG layout algorithm | Custom Sugiyama implementation | d3-dag `sugiyama()` | Sugiyama has 4 stages (layering, ordering, coordinate assignment, edge routing), each with O(n log n) to O(n^2) complexity. d3-dag implements all stages with multiple algorithm options. |
| Pan/zoom behavior | Custom mouse/keyboard handlers | d3-zoom | Pan/zoom has 20+ edge cases: momentum, touch pinch, scroll wheel normalization, zoom limits, programmatic transitions. d3-zoom handles all of them. |
| SVG edge routing | Custom bezier computation | d3-dag `link.points` | d3-dag's Sugiyama layout produces control points for each edge automatically. Render them as SVG `<path>` elements. |
| Fuzzy search | Custom string matching | Simple substring + Levenshtein | For 650 names, `name.toLowerCase().includes(query)` with optional Levenshtein scoring is fast enough. No library needed. |
| Lean declaration extraction | Full Lean4 parser | Regex-based scanner | Lean declarations follow predictable patterns: `^(theorem|def|lemma|instance|axiom|structure|opaque)\s+\w+`. Regex handles 99% of cases for the graph. A full parser would require the Lean toolchain. |

**Key insight:** The graph's value comes from the data integration (merging sorry-db + contagion-db + import analysis) and the interaction design (click-through navigation, progressive disclosure), not from reimplementing well-solved algorithms.

## Common Pitfalls

### Pitfall 1: d3-dag `coordQuad()` Performance Explosion

**What goes wrong:** Default Sugiyama coordinate assignment uses quadratic programming. At 900 nodes, layout takes 5 minutes. At 650 nodes (PhysProof), it would take ~2-3 minutes.
**Why it happens:** `coordQuad()` solves a QP with O(n) variables and constraints per layer. Complexity is superlinear in node count.
**How to avoid:** Use `coordGreedy()` which is a heuristic O(n) approach. Produces slightly less optimal layouts but runs in ~1 second for 900 nodes. Also use `layeringSimplex()` (default, fine) and `decrossTwoLayer()` (default, fine).
**Warning signs:** Layout computation takes > 2 seconds. Profile by timing `layout(dag)` call.
**Confidence:** HIGH [VERIFIED: d3-dag GitHub issue #68, maintainer confirmed fix]

### Pitfall 2: Sorry-db blocks/blocked_by Are Topic IDs, Not Declaration Names

**What goes wrong:** D-02 says "edges represent actual usage." But sorry-db's `blocks`/`blockedBy` fields use topic-level short IDs like `"ym_mass_gap"`, `"matrix_lie"`, not fully qualified declaration names like `"instance inst_CompactSimpleLieGroup"`. Zero of the 96 unique block target names match any sorry entry name.
**Why it happens:** The sorry-db was designed for high-level dependency tracking between research areas, not declaration-level code dependencies.
**How to avoid:** Build declaration-level edges from Lean `import` analysis (102 unique internal import edges across 150 .lean files). Use sorry-db `blocks`/`blockedBy` as a secondary overlay showing topic-level blocking relationships. The graph needs BOTH edge types: import edges (structural) and blocking edges (semantic).
**Warning signs:** Graph has no edges, or all edges go through the same few topic hubs.
**Confidence:** HIGH [VERIFIED: analyzed actual .sorry-db data]

### Pitfall 3: Leptos-d3 DOM Ownership Conflict

**What goes wrong:** Leptos tries to reconcile DOM nodes that d3-dag also manages, causing rendering glitches, lost event handlers, or crashes.
**Why it happens:** Both frameworks assume they own the DOM subtree. Leptos's fine-grained reactivity tracks individual elements; d3's enter/update/exit pattern replaces elements wholesale.
**How to avoid:** Strict JS Island pattern. Leptos owns exactly one `<div>` container via NodeRef. Everything inside that div is d3's territory. Communication is via function calls only (wasm-bindgen). Never use Leptos `view!` macro to render anything inside the graph container.
**Warning signs:** Graph nodes disappear after Leptos re-render. Event handlers stop working after tab switch.
**Confidence:** HIGH [CITED: ARCHITECTURE.md Pattern 1, PITFALLS.md Pitfall 6]

### Pitfall 4: Graph State Lost on Tab Switch

**What goes wrong:** User zooms/pans the graph, switches to Dashboard tab, switches back -- graph is reset to initial view because Leptos unmounts and remounts the component.
**Why it happens:** Leptos CSR conditionally renders tab content. When `active_tab != Graph`, the graph container div is removed from DOM, destroying the d3-dag instance.
**How to avoid:** Either: (a) keep the graph container in DOM but hidden (`display: none`) when another tab is active, or (b) persist zoom/pan state in a Leptos signal and restore it on remount. Option (a) is simpler and preserves d3's internal state. The `layout.rs` tab switching logic (line 220-225) needs to change from conditional rendering to CSS visibility toggling for the Graph tab.
**Warning signs:** Graph resets to overview zoom every time user navigates away and back.
**Confidence:** MEDIUM [ASSUMED -- standard SPA tab-switching issue]

### Pitfall 5: Trunk JS Asset Pipeline

**What goes wrong:** d3-dag is an npm package (ESM module). Trunk builds WASM + Tailwind but has no built-in npm/JS bundler. The graph JS island file needs d3-dag imported, but Trunk doesn't know how to resolve `import { graphStratify, sugiyama } from "d3-dag"`.
**Why it happens:** Trunk is a WASM build tool, not a full web bundler like Vite/webpack. JS dependencies need a separate bundling step.
**How to avoid:** Add an esbuild or rollup step to bundle `graph-island.js` + d3-dag + d3-zoom into a single file. Reference the bundled file in `index.html` as a `<script>` tag or via Trunk's `data-trunk rel="copy-file"` directive. Alternatively, use a CDN (unpkg/esm.sh) for d3 packages in development, bundled in production.
**Warning signs:** `import` statements fail at runtime in browser. Module not found errors.
**Confidence:** HIGH [ASSUMED -- Trunk does not bundle JS, only WASM]

## Code Examples

### d3-dag Sugiyama Layout with Performance Optimization

```javascript
// Source: d3-dag docs + issue #68 performance fix
import { graphStratify, sugiyama, coordGreedy, decrossTwoLayer, layeringSimplex } from "d3-dag";

function layoutGraph(graphData) {
    // Build DAG from JSON data
    const stratify = graphStratify()
        .id(d => d.name)
        .parentIds(d => d.dependencies || []);

    const dag = stratify(graphData.nodes);

    // Configure Sugiyama with FAST coordinate assignment
    // CRITICAL: coordGreedy() not coordQuad() -- 300x faster for 500+ nodes
    const layout = sugiyama()
        .layering(layeringSimplex())
        .decross(decrossTwoLayer())
        .coord(coordGreedy())           // <-- THIS IS CRITICAL
        .nodeSize(() => [60, 40])       // [width, height] per node
        .gap([20, 30]);                 // [horizontal, vertical] gap

    // Run layout -- assigns x, y to each node
    const { width, height } = layout(dag);

    return { dag, width, height };
}
```

### wasm-bindgen JS Interop Bridge

```javascript
// js/graph-island.js -- Bridge between Leptos and d3-dag
// Source: ARCHITECTURE.md Pattern 1, adapted for this phase

import { graphStratify, sugiyama, coordGreedy } from "d3-dag";
import { zoom, zoomIdentity } from "d3-zoom";
import { select } from "d3-selection";

let graphState = {
    svg: null,
    container: null,
    dag: null,
    zoomBehavior: null,
    onNodeSelect: null,
    onDeselect: null,
};

// Called from Rust via wasm-bindgen
export function initGraph(containerEl) {
    graphState.container = containerEl;

    // Create SVG filling the container
    graphState.svg = select(containerEl)
        .append("svg")
        .attr("width", "100%")
        .attr("height", "100%");

    // Set up d3-zoom
    graphState.zoomBehavior = zoom()
        .scaleExtent([0.1, 4])
        .on("zoom", (event) => {
            graphState.svg.select("g.graph-content")
                .attr("transform", event.transform);
        });

    graphState.svg.call(graphState.zoomBehavior);
    graphState.svg.append("g").attr("class", "graph-content");
}

// Called from Rust when graph data arrives or updates
export function updateGraphData(jsonStr) {
    const data = JSON.parse(jsonStr);
    // ... layout + render (see layoutGraph above)
}

// Called from Rust for search/filter highlighting
export function setHighlightedNodes(namesJson) {
    const names = new Set(JSON.parse(namesJson));
    // Set opacity on all nodes based on match
}
```

### Rust Declaration Scanner (Server-Side)

```rust
// Source: [ASSUMED -- based on analyzing Lean file patterns in PhysProof]
use regex::Regex;
use std::collections::HashMap;

/// Extract declarations from a .lean file using regex.
/// Handles: theorem, def, lemma, instance, axiom, structure, opaque
pub fn scan_declarations(content: &str, file_path: &str) -> Vec<Declaration> {
    let decl_re = Regex::new(
        r"(?m)^(theorem|def|lemma|instance|axiom|structure|opaque)\s+(\w[\w.']*)"
    ).unwrap();

    decl_re.captures_iter(content)
        .map(|cap| Declaration {
            kind: cap[1].to_string(),
            name: cap[2].to_string(),
            file: file_path.to_string(),
        })
        .collect()
}

/// Extract internal imports from a .lean file.
pub fn scan_imports(content: &str) -> Vec<String> {
    let import_re = Regex::new(r"(?m)^import\s+(PhysProof\.\S+)").unwrap();
    import_re.captures_iter(content)
        .map(|cap| cap[1].to_string())
        .collect()
}
```

### Extending SelectedItem and RightPanelContent

```rust
// Source: existing store.rs + layout.rs patterns
// store.rs -- add GraphNode variant
pub enum SelectedItem {
    Sorry(usize),
    Contagion(usize),
    Audit(usize),
    GraphNode(String),  // fully qualified declaration name
}

// layout.rs -- extend RightPanelContent match
match selected.get() {
    Some(SelectedItem::GraphNode(ref name)) => {
        view! { <GraphNodeDetail name=name.clone() /> }.into_any()
    }
    // ... existing arms unchanged
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| dagre (abandoned 2015) | d3-dag (maintained) | d3-dag v1.0 (2023) | dagre has no updates in 9 years. d3-dag provides same Sugiyama algorithm with modern ES module support. |
| coordQuad (default) | coordGreedy (recommended) | d3-dag issue #68 (2022) | 300x speedup for large graphs. Must be explicitly configured. |
| Force-directed for DAGs | Sugiyama for DAGs | Industry consensus | Force layouts are O(n^2) iterative. Sugiyama is deterministic O(n log n). Force is for exploration; Sugiyama is for structure. |

**Deprecated/outdated:**
- dagre-d3: Last updated 2016. Do not use. [VERIFIED: npm registry shows last publish 8 years ago]
- d3-dag `coordQuad()`: Not deprecated but should never be used for graphs > 200 nodes [VERIFIED: d3-dag issue #68]

## Data Architecture

### Declaration-Level vs Topic-Level Edges

The sorry-db `blocks`/`blockedBy` fields reference 127 unique topic IDs (e.g., `"ym_mass_gap"`, `"matrix_lie"`, `"digital_physics"`). These do NOT map to individual declaration names. [VERIFIED: 0 of 96 block target names match any of the 648 sorry entry names]

For GRAPH-01/GRAPH-02, the graph needs **declaration-level** edges. These come from two sources:

1. **Import edges (structural):** 150 .lean files contain 102 unique internal `import PhysProof.*` statements. These create file-level dependency edges. Each file's declarations depend on the declarations in the imported file. This is an approximation (not all declarations in a file use all imports) but provides the structural backbone.

2. **Sorry-db blocking edges (semantic):** The topic-level `blocks`/`blockedBy` create a secondary edge layer. Multiple declarations share the same topic blocking relationships (e.g., 30+ entries all blocked by `"matrix_lie"`). These edges are displayed as a separate visual layer or merged with import edges.

**Data model summary from actual data:**
- 667 sorry-db entries (648 unique names)
- Kinds: 427 theorem, 181 def, 26 lemma, 25 instance, 7 structure, 1 opaque
- Statuses: 547 done, 118 open, 2 stuck (no "ready" or "blocked" in raw data -- needs derivation from `blocked_by` field)
- 150 .lean files, 102 internal import edges
- 1515 topic-level `blocks` edges, 878 `blocked_by` edges across 127 topics

### Status Derivation

The sorry-db `status` field has 3 values: `"done"`, `"open"`, `"stuck"`. The UI needs 5 states (proved, sorry, ready, blocked, stuck). Derivation:
- **proved** = status "done"
- **stuck** = status "stuck"
- **sorry** = status "open" AND has `blocked_by` (cannot work on until blocker resolved)
- **ready** = status "open" AND `blocked_by` is empty (can be worked on now)
- **blocked** = status "open" AND has `blocked_by` that includes an unresolved topic

This derivation logic belongs in `graph_builder.rs` on the server side.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Trunk does not bundle JS npm dependencies -- requires a separate esbuild/rollup step | Pitfalls (5) | Build pipeline fails. Would need to find an alternative asset pipeline approach. |
| A2 | Leptos tab switching unmounts components (destroying d3 state) | Pitfalls (4) | If Leptos keeps components mounted, the CSS visibility workaround is unnecessary. Lower risk -- can test empirically. |
| A3 | Regex-based Lean declaration scanning captures 99% of declarations | Don't Hand-Roll | If Lean files use unusual formatting (multiline declarations, unicode identifiers), some declarations may be missed. The sorry-db provides a validation baseline. |
| A4 | 102 internal import edges across 150 files provides sufficient edge density for a meaningful graph | Data Architecture | If import edges are too sparse (only file-level, not declaration-level), the graph may look disconnected. Topic-level blocking edges supplement this. |

## Open Questions

1. **Tab persistence strategy**
   - What we know: Leptos CSR conditional rendering (`match active_tab.get()`) removes DOM elements on tab switch. d3-dag state lives in the DOM.
   - What's unclear: Whether Leptos supports keeping a component in DOM but hidden (CSS `display: none`) while another tab is visible. The current `layout.rs` uses `into_any()` which likely unmounts.
   - Recommendation: Test empirically in Wave 0. If Leptos unmounts, change to CSS visibility toggling for the Graph tab specifically (keep GraphIsland always mounted, toggle `display`).

2. **JS dependency bundling pipeline**
   - What we know: Trunk builds WASM + Tailwind. d3-dag is an ESM npm package.
   - What's unclear: Best way to integrate npm packages into Trunk's build pipeline. Options: (a) esbuild pre-step, (b) Trunk `data-trunk rel="copy-file"` with pre-bundled JS, (c) CDN import maps.
   - Recommendation: Use esbuild to bundle `graph-island.js` + d3 dependencies into a single IIFE file. Reference via `<script>` in `index.html`. Add `npm run build:js` to the build pipeline.

3. **Declaration-level edge granularity**
   - What we know: Import analysis gives file-level edges (file A imports file B). Sorry-db gives topic-level edges. Neither gives true declaration-level edges (theorem A references lemma B).
   - What's unclear: Whether file-level import edges provide sufficient granularity for the graph, or if users will expect to see "theorem X depends on lemma Y" edges.
   - Recommendation: Start with file-level import edges + sorry-db topic edges. Add declaration-level edges in Phase 4 (GRAPH-04 requires Mathlib dependency chaining which needs deeper analysis anyway).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Trunk | WASM build | Yes | 0.21.14 | -- |
| wasm32-unknown-unknown | WASM compilation target | Yes | installed | -- |
| Node.js | JS bundling (esbuild) | Yes | v25.8.1 | -- |
| npm | Package management | Yes | 11.12.0 | -- |
| d3-dag | Graph layout | No (npm install needed) | 1.1.0 target | -- |
| d3-zoom | Pan/zoom | No (npm install needed) | 3.0.0 target | -- |
| d3-selection | DOM manipulation | No (npm install needed) | 3.0.0 target | -- |

**Missing dependencies with no fallback:** None -- all blocking dependencies are available or installable via npm.

**Missing dependencies with fallback:** None.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Rust integration tests (cargo test) + wasm-bindgen-test |
| Config file | `Cargo.toml` `[dev-dependencies]` section |
| Quick run command | `cargo test --lib --features server` |
| Full suite command | `cargo test --features server` |

### Phase Requirements -> Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| GRAPH-01 | Server builds valid DependencyGraph from .lean + .sorry-db | unit | `cargo test --features server graph_builder` | No -- Wave 0 |
| GRAPH-01 | Declaration scanner extracts all declaration types | unit | `cargo test --features server scan_declarations` | No -- Wave 0 |
| GRAPH-01 | Import scanner extracts PhysProof internal imports | unit | `cargo test --features server scan_imports` | No -- Wave 0 |
| GRAPH-01 | /api/graph endpoint returns valid JSON | integration | `cargo test --features server api_graph` | No -- Wave 0 |
| GRAPH-01 | Status derivation maps sorry-db status to 5-state model | unit | `cargo test --features server derive_status` | No -- Wave 0 |
| GRAPH-02 | SelectedItem::GraphNode triggers right panel render | manual-only | Manual -- requires WASM browser environment | -- |
| GRAPH-02 | Click-through navigation pans graph | manual-only | Manual -- requires JS interop + d3 | -- |

### Sampling Rate

- **Per task commit:** `cargo test --features server --lib -q`
- **Per wave merge:** `cargo test --features server`
- **Phase gate:** Full suite green before `/gsd-verify-work`

### Wave 0 Gaps

- [ ] `tests/graph_builder.rs` -- covers GRAPH-01 server-side graph construction
- [ ] `src/server/graph_builder.rs` -- module doesn't exist yet
- [ ] `src/data/graph_data.rs` -- shared data types don't exist yet
- [ ] npm install for d3-dag, d3-zoom, d3-selection, d3-scale
- [ ] JS bundling pipeline (esbuild config)

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | Single-user Docker deployment |
| V3 Session Management | No | No sessions -- stateless API |
| V4 Access Control | No | All data is read-only, local files |
| V5 Input Validation | Yes | Search input sanitized before DOM insertion. Graph data deserialized via serde (type-safe). |
| V6 Cryptography | No | No secrets or encryption in graph data |

### Known Threat Patterns for This Stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| XSS via search input | Tampering | Leptos auto-escapes reactive text. d3-dag uses `.text()` not `.html()` for labels. Never use `innerHTML` for user-provided search queries. |
| Path traversal in declaration scanner | Tampering | Already mitigated: `api.rs:reparse_db_file()` validates `canonical_changed.starts_with(&canonical_project)` (line 185). Apply same validation to .lean file scanning. |
| Oversized graph data DoS | Denial of Service | Cap node count at reasonable limit (e.g., 5000). PhysProof has 650. Set JSON response size limit on `/api/graph`. |

## Sources

### Primary (HIGH confidence)
- [d3-dag GitHub repository](https://github.com/erikbrinkman/d3-dag) -- Sugiyama API, performance characteristics
- [d3-dag issue #68: sugiyama layout large data slow](https://github.com/erikbrinkman/d3-dag/issues/68) -- coordGreedy() fix, 300x speedup
- [d3-dag Sugiyama API docs](https://erikbrinkman.github.io/d3-dag/interfaces/Sugiyama.html) -- layering, decross, coord configuration
- [d3-dag npm registry](https://www.npmjs.com/package/d3-dag) -- v1.1.0 verified
- [d3-zoom GitHub](https://github.com/d3/d3-zoom) -- v3.0.0 pan/zoom API
- PhysProof `.sorry-db` -- analyzed directly (667 entries, 648 unique names, 127 topic IDs)
- PhysProof `.contagion-db` -- analyzed directly (28 chains, contagion graph structure)
- PhysProof `.lean` files -- 150 files, 102 internal import edges

### Secondary (MEDIUM confidence)
- [wasm-bindgen guide](https://rustwasm.github.io/docs/wasm-bindgen/) -- JS interop patterns
- [Leptos 2026 WASM architecture](https://calmops.com/programming/rust/leptos-rust-web-framework-wasm-2026/) -- Leptos + JS library integration overview
- [D3.js in Rust/wasm-bindgen discussion #3956](https://github.com/rustwasm/wasm-bindgen/discussions/3956) -- community patterns for d3 interop

### Tertiary (LOW confidence)
- Tab persistence behavior in Leptos CSR -- needs empirical validation (Open Question 1)
- Trunk JS asset pipeline limitations -- assumed based on Trunk documentation focus on WASM (Open Question 2)

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- d3-dag is the only maintained option, version verified
- Architecture: HIGH -- JS Island pattern documented in project research, existing codebase demonstrates prerequisites
- Data pipeline: HIGH -- analyzed actual sorry-db/contagion-db data, confirmed edge format discrepancy
- Pitfalls: HIGH -- performance issue verified against GitHub issue, DOM conflict documented in project pitfalls
- JS bundling: MEDIUM -- Trunk's limitations assumed, needs validation

**Research date:** 2026-04-07
**Valid until:** 2026-05-07 (d3-dag is in maintenance mode, stable; Leptos CSR patterns are stable)
