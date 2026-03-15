# Phase 2: Dependency Graph - Context

**Gathered:** 2026-03-14
**Status:** Ready for planning

<domain>
## Phase Boundary

Interactive D3 force-directed graph of all sorry/proof nodes with color-coded status, smooth animations on state changes, click-to-inspect detail sidebar, and real-time updates via WebSocket. Graph renders in the existing SPA at gsd.physproof.thisness.us using data from `/api/state`.

</domain>

<decisions>
## Implementation Decisions

### Node granularity
- Hybrid model: file-level nodes by default (42 nodes), click to expand into declaration-level nodes
- When a file node is clicked-to-expand, declaration nodes form a tight cluster that replaces the file node at the same position
- File-level edges (58 import edges) shown by default, with option to toggle declaration-level dependency edges
- File nodes show fill percentage — circle fills proportionally based on proved/total ratio (e.g. 60% proved = 60% green fill)

### Graph layout & grouping
- Force-directed layout with phase clustering — nodes naturally group by phase (Analysis, Geometry, Algebra, Foundations, Classical Physics, Quantum, QFT, Targets)
- Phase groupings visualized with convex hull outlines around each cluster
- Node labels show short filename only (e.g. "Spectrum.lean", not "PhysProof/Analysis/UnboundedOperator/Spectrum.lean")
- Node sizing varies by total declarations — more content = bigger node (shows complexity)

### Node detail sidebar
- Overlay panel on the right side of the graph (graph stays full width underneath)
- Shows full detail: sorry list (each declaration with status, name, line number), strategy + difficulty metadata, Lean source snippet (first 10-20 lines)
- Clicking a sorry in the sidebar expands inline to show full details (strategy, difficulty, Lean code)
- Dismiss via: click outside the panel, X button, or Escape key — all three work

### Animation choreography
- Sorry resolution fill transition: 1.5 seconds (medium timing — noticeable, gives time to watch)
- Ripple propagates through ALL downstream dependents (full cascade to leaf nodes)
- Ripple effect combines all three visual treatments simultaneously:
  - Edge briefly brightens/glows as ripple passes
  - Green color wave travels along the edge from source to target
  - Edge temporarily thickens during ripple, then returns to normal
- In-progress (amber) nodes: gentle pulse animation (opacity/size) while sorry is being actively attempted
- Color scheme: red fill = sorry, green fill = proved, amber fill = in-progress (with pulse), dashed border = planned

### Claude's Discretion
- D3 force simulation parameters (charge, link distance, collision radius)
- Zoom/pan implementation details
- Mobile touch interaction handling
- Convex hull algorithm and padding
- Declaration-level edge visualization approach when toggled on
- Loading state while initial graph renders

</decisions>

<specifics>
## Specific Ideas

- The scanner data at `/api/state` has `by_phase` groupings (8 phases with open/proved counts) and `edges` array (58 file-level import edges) — use these directly for force layout clustering and edge rendering
- Each sorry entry has `name`, `file`, `line`, `kind`, `sorry_count`, `description`, `strategy`, `difficulty`, `status` — sidebar can show all of these
- The v1 dashboard had a static SVG graph — v2 should feel dramatically more alive and interactive in comparison
- Ripple effect should feel like "intelligence propagating" through the proof tree

</specifics>

<code_context>
## Existing Code Insights

### Reusable Assets
- `dashboard-v2/src/html/spa.ts`: Existing SPA template with WebSocket client, live feed, stats. Graph will be added to this same page.
- `dashboard-v2/src/api/state.ts`: `/api/state` endpoint already serves sorry-db with sorrys, edges, stats, by_phase data.
- `dashboard-v2/src/types.ts`: `SorryEntry` and `SorryDBState` types already defined for the data shape.
- D3.js v7.9.0 from CDN (decided in research) — no build step needed.

### Established Patterns
- SPA inlined in Worker response via TypeScript template literal (`SPA_HTML`)
- WebSocket messages arrive as JSON with `type` field — graph listens for `sorry_resolved` events
- Academic styling (Georgia serif, cream paper palette) — graph should be compatible with Phase 3 design system

### Integration Points
- Graph renders in the existing SPA page (add to `SPA_HTML` in `spa.ts`)
- WebSocket `onmessage` handler already processes events — add graph update logic alongside feed rendering
- `/api/state` provides all node/edge data on page load
- ResizeObserver for graph container sizing (per GRAPH requirement VIS-04)

</code_context>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 02-dependency-graph*
*Context gathered: 2026-03-14*
