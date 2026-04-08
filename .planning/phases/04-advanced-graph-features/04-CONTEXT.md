# Phase 4: Advanced Graph Features - Context

**Gathered:** 2026-04-08
**Status:** Ready for planning

<domain>
## Phase Boundary

3D force-directed graph view (3d-force-graph via JS Island), Mathlib dependency chaining (direct imports only), always-on critical path layer to Yang-Mills targets, always-visible contagion badges with click-to-highlight infection chains, and WebGL performance via hierarchical clustering. Builds on Phase 3's 2D DAG, search/filter, and detail panel.

</domain>

<decisions>
## Implementation Decisions

### 3D View
- **D-01:** 2D/3D toggle button in the graph toolbar. Same data, different renderers. 2D is default (structured planning). 3D for exploration/discovery. Toggle preserves current selection and active filters.
- **D-02:** 3D uses 3d-force-graph (vasturiano) via the same JS Island pattern as Phase 3's d3-dag. Separate JS file (`graph-3d-island.js`), same wasm-bindgen interop contract.
- **D-03:** Orbit + fly-through camera controls:
  - Orbit (default): left-drag rotate, scroll zoom, right-drag pan, double-click node to fly to it
  - Fly-through (hold Shift): WASD movement, mouse look, Space up, Ctrl down
- **D-04:** Node rendering in 3D carries over Phase 3 visual encoding: 4 shapes as 3D primitives (sphere=theorem, cube=def, octahedron=instance, dodecahedron=axiom), 5 status colors, size by dependent count.

### Mathlib Dependency Chaining
- **D-05:** Direct imports only — show Mathlib lemmas/theorems that PhysProof files directly reference. NOT transitive Mathlib deps. Adds ~200-500 Mathlib nodes.
- **D-06:** Mathlib nodes visually muted: smaller, 40% opacity, no shape encoding (all circles), labeled with `Mathlib.` prefix.
- **D-07:** Toolbar toggle to show/hide all Mathlib nodes. When hidden, edges to Mathlib not shown — cleaner graph. Default: hidden.
- **D-08:** Mathlib data extracted by extending Phase 3's Rust scanner to also parse `import Mathlib.*` lines. Served via the same `/api/graph` endpoint.

### Critical Path
- **D-09:** Always-on critical path layer (toggle). When enabled, highlights the shortest dependency chain from every open sorry to YangMillsMassGap. Shows "what matters most" at a glance.
- **D-10:** Critical path edges in magenta accent. Path nodes get a magenta border ring. Rest of graph at normal opacity (not dimmed — this is a layer, not a filter). Combines with search/filter.
- **D-11:** BFS traversal computed server-side. Served as a separate field in the `/api/graph` response: `critical_paths: Vec<Vec<String>>`.

### Contagion Overlay
- **D-12:** Always-visible contagion badges — contagion-poisoned nodes always have a small warning icon (⚠) badge. No toggle needed for basic visibility.
- **D-13:** Click a sorry'd def → highlight ONLY its infection chain (downstream poisoned nodes). Uses .contagion-db data. Orange highlight for infected nodes, red glow for the source.
- **D-14:** Contagion data already parsed in Phase 3 (contagion-db merge in graph_builder.rs). Phase 4 adds the visual overlay using the existing `contagion_poisoned` tag on GraphNode.

### Performance
- **D-15:** Hierarchical clustering for 3D view: cluster nearby nodes into module-level groups at overview zoom. ~50 clusters at overview (60fps), expand to 650 nodes on zoom-in (30fps target).
- **D-16:** Camera-distance-based hierarchical clustering: collapse nodes into ~50 module groups at overview zoom (camera distance > 500 units), expand on zoom-in (< 200 units). Use `d3-force-clustering` for cluster attraction forces. Do NOT use `.nodeAutoColorBy()` -- research confirmed it overrides status colors (RESEARCH.md anti-patterns). Smooth expand/collapse animation when zooming in/out of clusters.
- **D-17:** 2D view keeps Phase 3's existing performance (d3-dag Sugiyama with coordGreedy — already handles 650 nodes in <1s).

### Claude's Discretion
- 3D node geometry details (Three.js primitives or custom geometry)
- Force simulation parameters (charge, link distance, cluster strength)
- Cluster expand/collapse zoom threshold
- Critical path BFS algorithm details
- Contagion badge icon size and positioning
- 3D edge rendering style (lines vs. tubes)
- Fly-through movement speed and sensitivity

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 3 Assets (build on these)
- `dashboard/.planning/physproof-studio/js/graph-island.js` — 1182-line d3-dag engine (extend with 3D support)
- `dashboard/.planning/physproof-studio/src/data/graph_data.rs` — DependencyGraph struct (extend with Mathlib nodes + critical paths)
- `dashboard/.planning/physproof-studio/src/server/graph_builder.rs` — Rust scanner (extend to parse Mathlib imports + compute BFS paths)
- `dashboard/.planning/physproof-studio/src/server/api.rs` — REST endpoint (extend response with critical_paths field)
- `dashboard/.planning/physproof-studio/src/client/components/graph/` — Leptos graph components (add 2D/3D toggle, overlays)
- `dashboard/.planning/physproof-studio/src/client/store.rs` — Graph signals (add view mode, overlay state)

### Phase 3 Context (decisions to honor)
- `.planning/phases/03-core-dependency-graph/03-CONTEXT.md` — D-01 through D-20 (node granularity, search, detail panel, zoom levels, visual encoding, accessibility)

### Phase 1 Design System
- `.planning/phases/01-foundation-data-layer/01-UI-SPEC.md` — Color tokens, spacing, typography

### Research
- `.planning/research/STACK.md` — 3d-force-graph library details, JS Island pattern
- `.planning/research/ARCHITECTURE.md` — Component architecture, JS interop pattern
- `.planning/research/PITFALLS.md` — Pitfall 5 (3D force-graph scaling at 500+ nodes), hierarchical clustering strategy

### Data
- `.contagion-db` — Contagion graph data for overlay (already parsed by Phase 3)
- `.sorry-db` — Sorry data for critical path computation (open sorrys → targets)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `graph-island.js` (1182 lines) — d3-dag engine has the full interop API. 3D engine follows same pattern with a parallel `graph-3d-island.js`
- `graph_builder.rs` already parses imports and merges sorry-db/contagion-db — extend for Mathlib imports and BFS paths
- `graph_data.rs` `GraphNode` already has `contagion_poisoned` field — contagion overlay reads this directly
- `search_bar.rs` filter chips and `graph_detail.rs` detail panel work with any graph view — shared between 2D and 3D

### Established Patterns
- JS Island: Leptos NodeRef → JS engine via wasm-bindgen (proven in Phase 3)
- Toolbar controls: search bar + filter chips (Phase 3) — extend with 2D/3D toggle, Mathlib toggle, critical path toggle
- Reactive signals: `RwSignal<Option<DependencyGraph>>` pattern from store.rs

### Integration Points
- 2D/3D toggle: GraphIsland component switches between d3-dag and 3d-force-graph renderers
- Mathlib nodes: graph_builder.rs adds them to the same DependencyGraph struct
- Critical path: new field on API response, JS engine highlights matching edges
- Contagion: existing `contagion_poisoned` field, JS adds badge + click-to-highlight

</code_context>

<specifics>
## Specific Ideas

- The 3D view should feel like flying through the proof universe — clusters of theorems orbiting their dependencies, with the Yang-Mills target as a distant bright star you're navigating toward
- Critical path as an always-on layer (not just on-demand) reinforces the "what matters" narrative constantly
- Contagion badges as persistent warnings create urgency — you can't ignore sorry'd defs that poison downstream proofs
- Hierarchical clustering at overview zoom gives the 3D view a galaxy-like feel (clusters = star systems, zoom in = individual stars)

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 04-advanced-graph-features*
*Context gathered: 2026-04-08*
