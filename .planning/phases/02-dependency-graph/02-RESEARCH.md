# Phase 2: Dependency Graph - Research

**Researched:** 2026-03-14
**Domain:** D3.js force-directed graph visualization, SVG animation, WebSocket-driven real-time updates
**Confidence:** HIGH

## Summary

This phase adds an interactive D3 force-directed graph to the existing SPA at gsd.physproof.thisness.us. The graph visualizes ~42 file-level nodes with 58 import edges, grouped by phase (8 clusters), with convex hull outlines. Nodes show fill-percentage based on proved/total ratio and are color-coded by status (red/green/amber/dashed). A right-side overlay sidebar shows sorry details on click. Real-time updates arrive via the existing WebSocket connection, triggering fill transitions and ripple cascade animations.

D3.js v7.9.0 loaded from CDN provides the full stack: `d3-force` for layout, `d3-zoom` for pan/zoom, `d3-drag` for node interaction, `d3-polygon` for convex hulls, `d3-transition` for animations, and `d3-selection` for DOM manipulation. All code lives inline in the `SPA_HTML` template literal in `spa.ts` -- no build step, no framework.

**Primary recommendation:** Use D3.js v7.9.0 from jsDelivr CDN, render to SVG (not Canvas -- 42 nodes is well within SVG performance limits), use `forceX`/`forceY` with phase-based focal points for clustering, `d3.polygonHull` for phase outlines, clipPath-based fill percentage for nodes, and SVG filter-based glow for ripple effects.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Hybrid granularity: file-level nodes by default (42 nodes), click to expand into declaration-level nodes
- Force-directed layout with phase clustering -- nodes naturally group by phase (Analysis, Geometry, Algebra, Foundations, Classical Physics, Quantum, QFT, Targets)
- Phase groupings visualized with convex hull outlines around each cluster
- Node labels show short filename only (e.g. "Spectrum.lean")
- Node sizing varies by total declarations -- more content = bigger node
- Fill percentage -- circle fills proportionally based on proved/total ratio
- Right overlay sidebar with sorry list, strategy, difficulty, Lean source snippet
- Click sorry in sidebar expands inline for full details
- 1.5s fill transition on resolution
- Full cascade ripple (glow + color wave + thickness pulse all at once) to ALL downstream dependents
- Amber nodes pulse gently while in-progress
- Color scheme: red fill = sorry, green fill = proved, amber fill = in-progress (with pulse), dashed border = planned
- ResizeObserver for graph container sizing
- D3.js v7.9.0 from CDN, inline in Worker SPA
- Dismiss sidebar via: click outside, X button, or Escape key

### Claude's Discretion
- D3 force simulation parameters (charge, link distance, collision radius)
- Zoom/pan implementation details
- Mobile touch interaction handling
- Convex hull algorithm and padding
- Declaration-level edge visualization approach when toggled on
- Loading state while initial graph renders

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| GRAPH-01 | D3 force-layout graph renders all sorry-db nodes (~55-100) with zoom, pan, and drag | D3 forceSimulation + d3-zoom + d3-drag; SVG rendering handles this scale easily |
| GRAPH-02 | Nodes color-coded by status: red (sorry), green (proved), amber (in-progress), dashed border (planned) | SVG fill + stroke + stroke-dasharray; CSS classes per status |
| GRAPH-03 | Nodes transition from hollow to filled when sorry resolves, with smooth animation | clipPath-based fill + d3.transition with 1.5s duration |
| GRAPH-04 | Resolution triggers ripple animation propagating along outgoing edges to dependent nodes | SVG filter glow + animated gradient + stroke-width transition, chained with setTimeout per depth |
| GRAPH-05 | Click any node to open detail sidebar showing sorry metadata, strategy, difficulty, Lean4 source | HTML overlay panel with CSS transition, populated from sorry data |
| GRAPH-06 | Graph updates in real-time when WebSocket events arrive (node status changes, new nodes) | Existing WebSocket onmessage handler extended; D3 data join for add/update |
| VIS-04 | Graph uses ResizeObserver for dynamic sizing (not viewBox scaling) | ResizeObserver on container div, simulation dimensions update on resize |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| D3.js | 7.9.0 | Force layout, zoom, drag, transitions, polygons, selections | Industry standard for data visualization; bundled build includes all sub-modules |

### CDN Source
```html
<script src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js"></script>
```

**Size:** ~280KB minified (~90KB gzipped). Single script tag loads the full D3 bundle including d3-force, d3-zoom, d3-drag, d3-polygon, d3-transition, d3-selection, d3-shape, d3-interpolate.

### Sub-modules Used
| Module | Purpose | Key APIs |
|--------|---------|----------|
| d3-force | Force-directed layout simulation | `forceSimulation`, `forceLink`, `forceManyBody`, `forceCenter`, `forceCollide`, `forceX`, `forceY` |
| d3-zoom | Pan and zoom with mouse/touch | `d3.zoom()`, `zoom.scaleExtent()`, `zoom.on("zoom")` |
| d3-drag | Node dragging with force reheat | `d3.drag()`, drag events (start/drag/end), `simulation.alphaTarget()` |
| d3-polygon | Convex hull computation | `d3.polygonHull(points)` |
| d3-selection | DOM manipulation | `d3.select()`, `d3.selectAll()`, `.join()`, `.data()` |
| d3-transition | Smooth animations | `.transition().duration().attr()`, `.attrTween()` |
| d3-shape | Line generators for hulls | `d3.line()`, `d3.curveLinearClosed`, `d3.curveCatmullRomClosed` |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| D3 full bundle | Individual d3-force + d3-zoom etc. | Smaller bundle but multiple script tags; not worth complexity for inline SPA |
| SVG rendering | Canvas rendering | Canvas better for 1000+ nodes; SVG better for <100 nodes with CSS styling, DOM events, and transitions |
| D3 force layout | dagre/ELK for DAG layout | Force layout matches user decision; DAG layout is Phase 5 (proof tree) |

## Architecture Patterns

### SPA Integration Pattern

The graph code will be added inline to the existing `SPA_HTML` template literal in `dashboard-v2/src/html/spa.ts`. This is the established pattern from Phase 1.

```
dashboard-v2/src/html/spa.ts    # Template literal contains ALL frontend code
  - <style> section             # Add graph CSS
  - <div id="graph-container">  # Add graph HTML container
  - <script>                    # Add D3 initialization + graph logic
```

### Data Flow Pattern

```
/api/state (initial load)
    |
    v
loadState() --> parse sorrys[], edges[], stats.by_phase
    |
    v
buildGraphData() --> compute file-level nodes, phase groups, sizes
    |
    v
initSimulation() --> D3 force simulation with phase clustering
    |
    v
renderGraph() --> SVG nodes, edges, hulls, labels
    |
    v
WebSocket onmessage --> updateGraph() --> modify node data, trigger animations
```

### Node Data Shape (computed from API response)

```javascript
// File-level node (computed from sorrys[] grouped by file)
{
  id: 'PhysProof.Analysis.UnboundedOperator.Spectrum',  // module path
  file: 'PhysProof/Analysis/UnboundedOperator/Spectrum.lean',
  label: 'Spectrum.lean',           // short name for display
  phase: 'Analysis',                // for clustering
  totalDeclarations: 12,            // for node sizing
  sorryCount: 5,                    // open sorrys
  provedCount: 7,                   // proved declarations
  fillRatio: 0.583,                 // proved/total for fill percentage
  status: 'partial',                // 'sorry' | 'proved' | 'in-progress' | 'planned'
  sorrys: [...],                    // array of SorryEntry for sidebar
  // D3 will add: x, y, vx, vy, index
}
```

### Phase Clustering with forceX/forceY

Use focal points for each of the 8 phases, arranged in a circle or grid pattern. `forceX` and `forceY` with moderate strength (~0.15) pull nodes toward their phase centroid, while `forceManyBody` repulsion and `forceLink` keep nodes from overlapping.

```javascript
// Phase focal points (arranged in a circular layout)
const phasePositions = {
  'Analysis':        { x: 0.5, y: 0.2 },
  'Geometry':        { x: 0.85, y: 0.35 },
  'Algebra':         { x: 0.85, y: 0.65 },
  'Foundations':     { x: 0.15, y: 0.35 },
  'Physics/Classical': { x: 0.15, y: 0.65 },
  'Physics/Quantum': { x: 0.35, y: 0.8 },
  'Physics/QFT':     { x: 0.65, y: 0.8 },
  'Targets':         { x: 0.5, y: 0.95 },
};

// Applied as forces
simulation
  .force('x', d3.forceX(d => phasePositions[d.phase].x * width).strength(0.15))
  .force('y', d3.forceY(d => phasePositions[d.phase].y * height).strength(0.15))
```

### Recommended Force Simulation Parameters

```javascript
const simulation = d3.forceSimulation(nodes)
  .force('link', d3.forceLink(links).id(d => d.id).distance(80).strength(0.4))
  .force('charge', d3.forceManyBody().strength(-200).distanceMax(400))
  .force('collide', d3.forceCollide().radius(d => nodeRadius(d) + 5))
  .force('center', d3.forceCenter(width / 2, height / 2))
  .force('x', d3.forceX(d => phasePositions[d.phase].x * width).strength(0.15))
  .force('y', d3.forceY(d => phasePositions[d.phase].y * height).strength(0.15))
  .alphaDecay(0.02)       // slightly slower decay for better convergence
  .velocityDecay(0.4)     // default friction
  .on('tick', ticked);
```

**Parameter rationale:**
- `charge strength -200`: Moderate repulsion for 42 nodes; -30 default is too weak, -500 too spread
- `link distance 80`: Short enough to cluster connected nodes, long enough for readability
- `collide radius`: nodeRadius + 5px padding prevents overlap
- `forceX/forceY strength 0.15`: Gentle pull toward phase center, doesn't fight link forces
- `alphaDecay 0.02`: ~350 iterations to settle (vs default 300), gives slightly better layout

### Convex Hull Rendering

```javascript
function updateHulls() {
  const phaseGroups = d3.group(nodes, d => d.phase);

  const hullData = Array.from(phaseGroups, ([phase, phaseNodes]) => {
    if (phaseNodes.length < 3) return null;  // Need 3+ points for hull
    const points = phaseNodes.map(d => [d.x, d.y]);
    const hull = d3.polygonHull(points);
    return hull ? { phase, hull } : null;
  }).filter(Boolean);

  // Add padding by expanding hull outward from centroid
  hullData.forEach(d => {
    const cx = d3.mean(d.hull, p => p[0]);
    const cy = d3.mean(d.hull, p => p[1]);
    d.hull = d.hull.map(([x, y]) => {
      const dx = x - cx, dy = y - cy;
      const dist = Math.sqrt(dx * dx + dy * dy);
      const pad = 25;  // pixels of padding
      return [x + (dx / dist) * pad, y + (dy / dist) * pad];
    });
  });

  // Render as smooth closed paths
  const line = d3.line().curve(d3.curveCatmullRomClosed);

  hullGroup.selectAll('path')
    .data(hullData, d => d.phase)
    .join('path')
    .attr('d', d => line(d.hull))
    .attr('fill', d => phaseColor(d.phase))
    .attr('fill-opacity', 0.06)
    .attr('stroke', d => phaseColor(d.phase))
    .attr('stroke-opacity', 0.3)
    .attr('stroke-width', 1.5);
}
```

**Key detail:** Use `d3.curveCatmullRomClosed` instead of `d3.curveLinearClosed` for smooth, organic hull outlines. The padding expansion pushes hull vertices outward from the centroid so nodes don't sit on the boundary.

### Fill Percentage Circle Pattern

Use a clipPath with a rect that rises from the bottom to show fill percentage:

```javascript
// In <defs>:
// For each node, define a clipPath with a rect at appropriate height
// <clipPath id="fill-{nodeId}">
//   <rect x="-r" y="{r - 2r*fillRatio}" width="2r" height="2r"/>
// </clipPath>

// Node rendering:
// 1. Background circle (unfilled) -- shows the "empty" part
// 2. Filled circle with clipPath -- shows the "filled" part

// SVG structure per node:
// <g class="node" transform="translate(x,y)">
//   <circle r="R" fill="none" stroke="#c62828" stroke-width="2"/>  <!-- outline -->
//   <clipPath id="fill-nodeId">
//     <rect x="-R" y="{R*(1-2*fillRatio)}" width="{2*R}" height="{2*R}"/>
//   </clipPath>
//   <circle r="R" fill="#c62828" clip-path="url(#fill-nodeId)" opacity="0.7"/>
// </g>
```

Animate fill changes by transitioning the clipPath rect's `y` attribute over 1.5s.

### Ripple Cascade Animation

When a sorry resolves, the ripple propagates through all downstream edges using BFS from the resolved node:

```javascript
function triggerRipple(sourceNodeId) {
  // BFS to find all downstream dependents and their depth
  const depths = new Map();
  const queue = [{ id: sourceNodeId, depth: 0 }];
  depths.set(sourceNodeId, 0);

  while (queue.length > 0) {
    const { id, depth } = queue.shift();
    // Find edges where this node is the source (target depends on source)
    const outEdges = links.filter(l => l.source.id === id);
    for (const edge of outEdges) {
      const targetId = edge.target.id;
      if (!depths.has(targetId)) {
        depths.set(targetId, depth + 1);
        queue.push({ id: targetId, depth: depth + 1 });
      }
    }
  }

  // Animate each edge at staggered delay based on depth
  const delayPerDepth = 300;  // ms between depth levels

  depths.forEach((depth, nodeId) => {
    if (depth === 0) return;  // skip source node

    setTimeout(() => {
      // Find the edge leading to this node
      const edge = links.find(l => l.target.id === nodeId);
      if (!edge) return;

      // 1. Edge glow: apply SVG filter briefly
      d3.select(`#edge-${edge.index}`)
        .style('filter', 'url(#glow)')
        .transition().duration(600)
        .style('filter', null);

      // 2. Edge thickness pulse
      d3.select(`#edge-${edge.index}`)
        .transition().duration(300)
        .attr('stroke-width', 4)
        .transition().duration(300)
        .attr('stroke-width', 1.5);

      // 3. Green color wave (animated gradient)
      // Use a temporary gradient overlay or stroke-color transition
      d3.select(`#edge-${edge.index}`)
        .attr('stroke', '#4caf50')
        .transition().duration(600)
        .attr('stroke', '#555');
    }, depth * delayPerDepth);
  });
}
```

### Zoom/Pan Setup

```javascript
const zoom = d3.zoom()
  .scaleExtent([0.3, 4])      // allow 0.3x to 4x zoom
  .on('zoom', (event) => {
    graphGroup.attr('transform', event.transform);
  });

svg.call(zoom);

// Disable double-click zoom (conflicts with node click-to-expand)
svg.on('dblclick.zoom', null);
```

### Drag + Force Reheat Integration

```javascript
function dragStarted(event, d) {
  if (!event.active) simulation.alphaTarget(0.3).restart();
  d.fx = d.x;
  d.fy = d.y;
}

function dragged(event, d) {
  d.fx = event.x;
  d.fy = event.y;
}

function dragEnded(event, d) {
  if (!event.active) simulation.alphaTarget(0);
  d.fx = null;
  d.fy = null;
}

nodeGroup.call(d3.drag()
  .on('start', dragStarted)
  .on('drag', dragged)
  .on('end', dragEnded));
```

### SVG Layer Order

SVG renders back-to-front. Layer ordering matters:

```javascript
const svg = d3.select('#graph-container').append('svg');
const defs = svg.append('defs');        // filters, clipPaths, gradients
const graphGroup = svg.append('g');      // transformed by zoom
const hullGroup = graphGroup.append('g');  // phase hull outlines (bottom)
const linkGroup = graphGroup.append('g');  // edges (middle)
const nodeGroup = graphGroup.append('g');  // nodes + labels (top)
```

### Click-to-Expand (File -> Declarations)

When a file node is clicked to expand:

1. Remove the file node from the simulation
2. Add declaration-level nodes at the same position (x, y from the file node)
3. Add declaration-level edges (if toggled on)
4. Apply a tight `forceCollide` and strong `forceLink` to keep the cluster compact
5. On collapse (click hull or dedicated button), reverse the process

```javascript
function expandNode(fileNode) {
  // Get declarations for this file from the sorry data
  const fileSorrys = state.sorrys.filter(s => s.file === fileNode.file);

  // Create declaration nodes at file node's position
  const declNodes = fileSorrys.map(s => ({
    id: `${fileNode.id}::${s.name}`,
    parentFile: fileNode.id,
    label: s.name,
    x: fileNode.x + (Math.random() - 0.5) * 20,
    y: fileNode.y + (Math.random() - 0.5) * 20,
    status: s.status === 'open' ? 'sorry' : 'proved',
    sorry: s,
  }));

  // Replace file node with declaration nodes in simulation
  // ... update nodes array, restart simulation
}
```

### Sidebar Pattern

An HTML overlay panel positioned with CSS, not SVG. This avoids zoom-transform issues and allows rich HTML content (scrollable lists, code snippets).

```html
<div id="detail-sidebar" class="sidebar hidden">
  <button class="sidebar-close">&times;</button>
  <h2 id="sidebar-title"></h2>
  <div id="sidebar-content"></div>
</div>
```

```css
.sidebar {
  position: fixed;
  top: 0;
  right: 0;
  width: 380px;
  max-width: 90vw;
  height: 100vh;
  background: #faf8f5;
  border-left: 1px solid #d4c9b8;
  padding: 1.5rem;
  overflow-y: auto;
  transform: translateX(100%);
  transition: transform 0.3s ease;
  z-index: 100;
}

.sidebar.visible {
  transform: translateX(0);
}
```

Dismiss logic: click outside (on SVG background), X button click, Escape keydown.

### Anti-Patterns to Avoid

- **Recomputing layout on every WebSocket message:** Only update the affected node's data and re-render that node. Do NOT restart the full simulation unless nodes are added/removed.
- **Using viewBox for responsive sizing:** The requirement explicitly says ResizeObserver, not viewBox scaling. ViewBox causes font/label scaling issues.
- **Putting sidebar inside SVG:** HTML overlay is better for scrollable content, text selection, and accessibility.
- **Recreating the entire SVG on data update:** Use D3's data join pattern (`.data().join()`) for efficient enter/update/exit.
- **Animating with requestAnimationFrame manually:** D3 transitions handle timing, easing, and cleanup. Use `d3.transition()`.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Force-directed layout | Custom physics engine | `d3.forceSimulation` | Velocity Verlet integrator with Barnes-Hut optimization; handles collision, charge, links, centering |
| Convex hull computation | Graham scan or custom algo | `d3.polygonHull` | Andrew's monotone chain algorithm, O(n log n), handles edge cases |
| Zoom/pan with transforms | Manual mouse/touch tracking | `d3.zoom()` | Handles mouse wheel, pinch zoom, inertia, double-click, transform composition |
| Node dragging | mousedown/mousemove handlers | `d3.drag()` | Touch support, click distance threshold, integration with force simulation |
| Smooth animations | setInterval/requestAnimationFrame | `d3.transition()` | Easing, duration, delay, chaining, interrupt handling, attribute tweening |
| BFS for ripple propagation | Recursive DFS | Iterative BFS with depth tracking | BFS gives correct depth-first cascade timing; DFS would animate wrong order |

**Key insight:** D3 v7 provides composable forces, zoom behavior, drag behavior, polygon operations, and transition management as a unified system. The entire interactive graph can be built using D3 APIs exclusively -- no need for additional libraries.

## Common Pitfalls

### Pitfall 1: Force Simulation Never Settling
**What goes wrong:** Graph oscillates forever, nodes jitter, or layout is chaotic.
**Why it happens:** Alpha decay too slow, or forces fighting each other (e.g., link distance conflicts with charge repulsion at the given node count).
**How to avoid:** Set `alphaDecay(0.02)` (slightly slower than default 0.0228), use moderate `forceManyBody` strength (-200, not -500), keep `forceX`/`forceY` strength low (0.15). Test with actual 42-node dataset.
**Warning signs:** Console shows tick events long after page load; high CPU usage.

### Pitfall 2: Zoom Transform + Drag Interference
**What goes wrong:** Dragging a node also pans the graph, or zoom gestures interfere with drag.
**Why it happens:** Both zoom and drag listen to mousedown/mousemove. They need to be on different targets.
**How to avoid:** Apply `zoom` to the SVG element, apply `drag` to the node `g` elements. D3 handles event propagation -- the drag on the node stops the zoom from also triggering. Also set `zoom.filter()` to exclude drags if needed.
**Warning signs:** Dragging a node moves the entire graph, or clicking a node triggers a zoom.

### Pitfall 3: ClipPath IDs Colliding
**What goes wrong:** All nodes show the same fill percentage, or fills flicker.
**Why it happens:** clipPath `id` attributes must be unique per node. If they collide (e.g., all called "fill-clip"), all nodes reference the same clip.
**How to avoid:** Use `id="fill-{nodeIndex}"` or `id="fill-{sanitizedNodeId}"`. Sanitize module paths to be valid XML IDs (replace dots with dashes).
**Warning signs:** All nodes appear fully filled or fully empty.

### Pitfall 4: Convex Hull with < 3 Points
**What goes wrong:** `d3.polygonHull` returns `null` for fewer than 3 points.
**Why it happens:** Some phases may have only 1-2 files (e.g., Targets has 4 files but Foundations may have fewer in some states).
**How to avoid:** Check `phaseNodes.length < 3` before computing hull. For 1-2 nodes, skip hull or draw a rounded rect around them instead.
**Warning signs:** "Cannot read property of null" errors in console during hull rendering.

### Pitfall 5: SVG Filter Performance on Many Elements
**What goes wrong:** Glow filter applied to many edges simultaneously causes frame drops.
**Why it happens:** `feGaussianBlur` is computationally expensive; applying it to 58 edges at once degrades performance.
**How to avoid:** Only apply glow filter to edges currently being animated (the ripple), not all edges. Remove filter after animation completes. Use low `stdDeviation` (2-3).
**Warning signs:** Animation stutters or browser freezes during ripple.

### Pitfall 6: ResizeObserver Infinite Loop
**What goes wrong:** ResizeObserver callback triggers a layout change that triggers another resize, creating an infinite loop.
**Why it happens:** If the callback modifies the observed element's dimensions (e.g., setting SVG width/height triggers another observation).
**How to avoid:** Use `requestAnimationFrame` to debounce the resize callback. Only update simulation dimensions, not the container itself. Or observe a wrapper div, not the SVG directly.
**Warning signs:** "ResizeObserver loop completed with undelivered notifications" warning in console.

### Pitfall 7: Template Literal Escaping
**What goes wrong:** D3 code using template literals inside the SPA_HTML template literal causes syntax errors.
**Why it happens:** The SPA_HTML is itself a template literal (backtick string). Nested backticks in D3 code will break it.
**How to avoid:** Use string concatenation (`+`) or single/double quotes for strings inside the inline script. Avoid ES6 template literals in the D3 code. Alternatively, escape inner backticks with `\``.
**Warning signs:** TypeScript compilation errors in `spa.ts`, or "unterminated template literal" errors.

### Pitfall 8: WebSocket Event Missing Node
**What goes wrong:** A `sorry_resolved` event arrives for a sorry that doesn't match any graph node.
**Why it happens:** The event references a declaration name but the graph shows file-level nodes. Need to map sorry name -> parent file -> graph node.
**How to avoid:** Build a lookup map from sorry name to file-level node ID during initialization. When a resolution event arrives, look up the file node, update its sorry count, and recalculate fill ratio.
**Warning signs:** WebSocket events arrive but graph doesn't update.

## Code Examples

### SVG Glow Filter Definition (for ripple effect)

```javascript
// Source: Visual Cinnamon / d3js.org SVG filters
const defs = svg.append('defs');
const filter = defs.append('filter')
  .attr('id', 'glow')
  .attr('x', '-50%').attr('y', '-50%')
  .attr('width', '200%').attr('height', '200%');
filter.append('feGaussianBlur')
  .attr('stdDeviation', '3')
  .attr('result', 'coloredBlur');
const feMerge = filter.append('feMerge');
feMerge.append('feMergeNode').attr('in', 'coloredBlur');
feMerge.append('feMergeNode').attr('in', 'SourceGraphic');
```

### Amber Pulse CSS Animation (for in-progress nodes)

```css
@keyframes pulse {
  0%, 100% { opacity: 0.7; }
  50% { opacity: 1; }
}

.node-in-progress circle {
  animation: pulse 2s ease-in-out infinite;
}
```

### D3 Data Join for Nodes (enter/update/exit)

```javascript
// Source: d3js.org d3-selection join pattern
function updateNodes() {
  const nodeElements = nodeGroup.selectAll('.node')
    .data(nodes, d => d.id)
    .join(
      enter => {
        const g = enter.append('g').attr('class', 'node');
        g.append('circle')  // outline
          .attr('r', d => nodeRadius(d))
          .attr('fill', 'none')
          .attr('stroke', d => statusColor(d))
          .attr('stroke-width', 2)
          .attr('stroke-dasharray', d => d.status === 'planned' ? '4 3' : null);
        g.append('circle')  // fill layer
          .attr('class', 'fill-circle')
          .attr('r', d => nodeRadius(d))
          .attr('fill', d => statusColor(d))
          .attr('opacity', 0.7)
          .attr('clip-path', d => 'url(#fill-' + d.index + ')');
        g.append('text')    // label
          .attr('dy', d => nodeRadius(d) + 14)
          .attr('text-anchor', 'middle')
          .attr('font-size', '10px')
          .text(d => d.label);
        return g;
      },
      update => update,
      exit => exit.transition().duration(300).attr('opacity', 0).remove()
    );
}
```

### ResizeObserver Setup

```javascript
// Source: MDN ResizeObserver API
const container = document.getElementById('graph-container');
let width = container.clientWidth;
let height = container.clientHeight;

const resizeObserver = new ResizeObserver(entries => {
  for (const entry of entries) {
    const { width: w, height: h } = entry.contentRect;
    if (w !== width || h !== height) {
      width = w;
      height = h;
      requestAnimationFrame(() => {
        svg.attr('width', width).attr('height', height);
        simulation
          .force('center', d3.forceCenter(width / 2, height / 2))
          .force('x', d3.forceX(d => phasePositions[d.phase].x * width).strength(0.15))
          .force('y', d3.forceY(d => phasePositions[d.phase].y * height).strength(0.15))
          .alpha(0.3)
          .restart();
      });
    }
  }
});

resizeObserver.observe(container);
```

### WebSocket-Driven Graph Update

```javascript
// Extend existing DashboardWS.addEvent to update graph
addEvent(event) {
  // ... existing feed logic ...

  if (event.type === 'sorry_resolved' && event.target) {
    // Find which file-level node contains this sorry
    const fileNode = nodes.find(n =>
      n.sorrys.some(s => s.name === event.target)
    );
    if (fileNode) {
      // Update the sorry status
      const sorry = fileNode.sorrys.find(s => s.name === event.target);
      if (sorry) sorry.status = 'done';

      // Recalculate fill ratio
      const proved = fileNode.sorrys.filter(s => s.status !== 'open').length;
      fileNode.fillRatio = proved / fileNode.totalDeclarations;
      fileNode.sorryCount--;
      fileNode.provedCount++;

      // Animate the fill transition (1.5s)
      animateFillTransition(fileNode, 1500);

      // Trigger ripple to downstream dependents
      triggerRipple(fileNode.id);
    }
  }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| D3 v3/v4 enter().append() | D3 v7 `.join()` pattern | D3 v5+ (2018) | Simpler enter/update/exit in one call |
| Manual mouse handlers for zoom | `d3.zoom()` with `event.transform` | D3 v4+ (2016) | Built-in inertia, touch, pinch zoom |
| viewBox for responsive SVG | ResizeObserver + explicit resize | 2020+ | Better font scaling, explicit control |
| Static SVG graph (v1 dashboard) | Force-directed interactive graph | This phase | Drag, zoom, real-time updates, animations |

**Deprecated/outdated:**
- D3 v3's `d3.layout.force()`: Replaced by `d3.forceSimulation()` in v4+
- `d3.behavior.zoom()`: Replaced by `d3.zoom()` in v4+
- `selection.enter().append()` alone: Use `.join()` for cleaner enter/update/exit
- `d3.event` global: Replaced by event parameter in callback in D3 v6+

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual browser testing + wrangler dev |
| Config file | none -- no test runner configured in dashboard-v2 |
| Quick run command | `cd dashboard-v2 && npx wrangler dev` then browser verification |
| Full suite command | Manual: load page, interact with graph, verify animations |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| GRAPH-01 | Force layout renders 42+ nodes with zoom/pan/drag | manual | Load page, count nodes, test mouse/touch | N/A |
| GRAPH-02 | Nodes color-coded by status | manual | Visual inspection of node colors | N/A |
| GRAPH-03 | Fill transition on resolution | manual | POST sorry_resolved event, watch animation | N/A |
| GRAPH-04 | Ripple cascade along edges | manual | POST sorry_resolved event, watch edge animation | N/A |
| GRAPH-05 | Click node opens sidebar | manual | Click node, verify sidebar content | N/A |
| GRAPH-06 | Real-time updates via WebSocket | manual | POST event via API, verify graph updates | N/A |
| VIS-04 | ResizeObserver sizing | manual | Resize browser window, verify graph reflows | N/A |

### Sampling Rate
- **Per task commit:** `cd dashboard-v2 && npx wrangler dev` + manual browser check
- **Per wave merge:** Full manual walkthrough of all 7 requirements
- **Phase gate:** Deploy to production, verify at gsd.physproof.thisness.us

### Wave 0 Gaps
- This is a frontend visualization phase with all code inline in a template literal. Automated testing would require Playwright/Puppeteer which is out of scope for this project's approach. Manual verification via wrangler dev is the established pattern from Phase 1.

## Open Questions

1. **Edge direction in the dependency graph**
   - What we know: Edges in the sorry-db are `{ source, target }` where source imports target (source depends on target). In the force layout, edges should show dependency direction.
   - What's unclear: Should arrows point from importer to importee (dependency direction) or from importee to importer (data flow direction)? The ripple goes from resolved sorry outward to dependents, which means ripple flows from target to source (the resolved file enables its importers).
   - Recommendation: Draw edges with arrows pointing from source to target (importer -> dependency), but ripple propagation goes the reverse direction (from resolved node outward to its importers/dependents). Build a reverse adjacency list for ripple BFS.

2. **Declaration-level node count when expanded**
   - What we know: Some files have 15+ declarations. Expanding a node with 15 children in the force layout could create clutter.
   - What's unclear: Maximum declaration count per file in current codebase.
   - Recommendation: Cap visible declarations at ~12 with a "show N more" affordance. Use tight clustering force to keep expanded declarations compact.

3. **Phase color palette**
   - What we know: 8 phases need distinct colors for hull outlines and labels. Phase 3 will establish the full design system.
   - What's unclear: Whether to use the v1 dashboard's phase colors or design new ones.
   - Recommendation: Use muted, academically-appropriate colors that won't clash with Phase 3's design system. Keep saturation low. Phase 3 can refine.

## Sources

### Primary (HIGH confidence)
- [d3js.org/d3-force](https://d3js.org/d3-force) - Force simulation API, all force types and parameters
- [d3js.org/d3-force/simulation](https://d3js.org/d3-force/simulation) - Simulation lifecycle, alpha, tick events
- [d3js.org/d3-force/link](https://d3js.org/d3-force/link) - Link force: distance, strength, id, iterations
- [d3js.org/d3-force/many-body](https://d3js.org/d3-force/many-body) - Many-body force: strength, theta, distanceMin/Max
- [d3js.org/d3-polygon](https://d3js.org/d3-polygon) - polygonHull, polygonContains, polygonArea, polygonCentroid
- [d3js.org/d3-zoom](https://d3js.org/d3-zoom) - Zoom behavior: scaleExtent, translateExtent, transform, events
- [d3js.org/d3-drag](https://d3js.org/d3-drag) - Drag behavior: events, subject, force simulation integration
- [jsdelivr.com/package/npm/d3](https://www.jsdelivr.com/package/npm/d3) - D3 v7.9.0 CDN distribution

### Secondary (MEDIUM confidence)
- [Visual Cinnamon - Glow filter](https://www.visualcinnamon.com/2016/06/glow-filter-d3-visualization/) - SVG feGaussianBlur glow pattern for D3
- [Visual Cinnamon - Animated gradient flow](https://www.visualcinnamon.com/2016/05/animate-gradient-imitate-flow-d3/) - SVG animated gradient for edge flow effect
- [CodePen - Force network group hull](https://codepen.io/hadis-kia/pen/RwNWXje) - Expand/collapse nodes with convex hull grouping
- [D3 in Depth - Force layout](https://www.d3indepth.com/force-layout/) - Force simulation parameter tuning guide
- [D3 in Depth - Transitions](https://www.d3indepth.com/transitions/) - Transition API patterns

### Tertiary (LOW confidence)
- Force simulation parameter values (charge=-200, link distance=80, etc.) are recommendations based on similar graph sizes; will need tuning with actual data

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - D3.js v7 is the definitive library for this; all APIs verified against official docs
- Architecture: HIGH - SPA pattern established in Phase 1; force layout + zoom + drag is well-documented D3 territory
- Pitfalls: HIGH - All pitfalls are well-known D3 gotchas documented across multiple sources
- Animation patterns: MEDIUM - Fill percentage via clipPath and ripple cascade are composable from verified primitives but the specific choreography is novel
- Force parameters: LOW - Specific numbers (charge=-200, etc.) are educated guesses for 42 nodes; will need empirical tuning

**Research date:** 2026-03-14
**Valid until:** 2026-04-14 (D3.js v7 is stable, unlikely to change)
