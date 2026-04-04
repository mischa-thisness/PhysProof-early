# Phase 8: Empirical Coverage Map - Research

**Researched:** 2026-04-04
**Domain:** D3 force-directed graph rendering within Cloudflare Worker dashboard
**Confidence:** HIGH

## Summary

Phase 8 renders the Empirical Coverage Map section on the `/paradigm` page. The section replaces the current placeholder text ("Phase 7 renders coverage map here") inside the `#empirical-coverage` container with a mini D3 force-directed graph of all 150 physics nodes, colored by grounding status (green/amber/grey). Click interactions highlight axiom-to-experiment paths or show tooltips for ungrounded nodes.

The codebase already has two working D3 forceSimulation implementations: `renderSubgraph` (line ~8789 in shell.js, used for claim dependency graphs) and `renderCascade` (line ~9213, used for contradiction cascade in axiom health). Both follow the identical pattern: create SVG with viewBox, build simulation with forces, draw links/nodes/labels, run tick loop, attach tooltip via `ensureTooltip()`. The coverage map will be a third instance of this same pattern, with the addition of three-state coloring and click-to-highlight path tracing.

**Primary recommendation:** Follow the `renderSubgraph` pattern exactly (same force parameters, SVG setup, reduced-motion handling), add grounding-based coloring using `empirical_coverage.directly_validated`/`transitively_grounded`/`ungrounded` ID sets, and implement click path highlighting via CSS class toggling on SVG elements. Client-side BFS for all paths (no pre-computed paths exist in the data).

<user_constraints>

## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Mini force-directed graph using D3's forceSimulation -- like the main dashboard graph but filtered to show empirical connections. 150 nodes colored by grounding status: green (directly validated), amber (transitively grounded), grey (ungrounded).
- **D-02:** Graph rendered as SVG within the coverage map section container. Constrained to section width, responsive.
- **D-03:** Click a grounded node -- the axiom-to-experiment path highlights IN the graph. Nodes along the path glow while others dim. Shows the connection in context.
- **D-04:** For directly validated nodes, paths are pre-computed in paradigm-data.json (per Phase 1 D-10). For transitively grounded nodes, client-side BFS traces through the edges array.
- **D-05:** Click an ungrounded node -- tooltip shows what would be needed to ground it.

### Claude's Discretion
- Force simulation parameters (charge, link distance, center force)
- Node size (uniform or proportional to declaration count)
- Path highlight animation (instant vs. sequential glow)
- Ungrounded node tooltip content
- Mobile behavior (touch interactions, zoom)

### Deferred Ideas (OUT OF SCOPE)
None

</user_constraints>

<phase_requirements>

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| EMP-03 | Empirical coverage map showing which physics nodes connect to TestablePrediction instances and which are UNGROUNDED | Data shape verified: `empirical_coverage` has `directly_validated[]`, `transitively_grounded[]`, `ungrounded[]` ID lists + `edges[]` for graph connectivity. `nodes[]` (150 entries) has `id`, `label`, `status`, `blocks`, `blockedBy`, `phase`, `file`. D3 7.9.0 already loaded. Two existing forceSimulation patterns to follow. |
| EMP-04 | Clickable coverage map nodes -- connected nodes trace axiom-to-experiment path, ungrounded nodes show what's needed | BFS path tracing implementable client-side using `edges[]` (196 edges). `renderCascade` already demonstrates BFS ripple animation with depth-based highlighting. `ensureTooltip()` exists for hover/click tooltips. Grounded nodes need BFS backward to find experiment path; ungrounded nodes need BFS forward to find nearest grounded ancestor. |

</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| D3.js | 7.9.0 | Force simulation, SVG rendering | Already loaded via CDN in shell.js line 40 |

### Supporting
No additional libraries needed. Everything required is already available.

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| D3 forceSimulation | Static pre-laid graph | Loses interactive feel, but would load faster; not worth it for 150 nodes |
| Client BFS | Pre-computed paths in JSON | D-04 says pre-computed for direct, but data pipeline did NOT implement this; client BFS for all is simpler and the 150-node graph is trivially fast |

**Installation:**
No installation needed. D3 7.9.0 is already loaded.

## Architecture Patterns

### Integration Point

The coverage map renders inside the existing `#empirical-coverage` section container. The current code at line 7008 of shell.js:

```javascript
buildContentSection('Empirical Coverage', 'trust-mathlib', 'Loaded \u2014 Phase 7 renders coverage map here', 'empirical-coverage')
```

Replace the placeholder string with a call to `renderCoverageMap(data)` which returns the HTML shell (hero stats + SVG container div), then post-render, call `initCoverageGraph(containerEl, data)` to mount the D3 simulation into the container div.

### Pattern 1: Two-Phase Rendering (HTML shell + D3 mount)

**What:** Return static HTML from the render function (hero number, legend, empty container div), then after `innerHTML` assignment, query the container and mount D3 into it.

**When to use:** Always when D3 needs a real DOM element to measure width and append SVG.

**Why:** The existing `renderParadigmContent` builds all sections as a single `innerHTML` string. D3 cannot operate on string HTML -- it needs a mounted DOM element. The pattern used by the sparkline tooltip (lines 7037-7058) demonstrates this: first `content.innerHTML = ...`, then query elements and attach behavior.

```javascript
// In renderParadigmContent, after content.innerHTML = '...'
var coverageContainer = content.querySelector('#empirical-coverage .coverage-graph-container');
if (coverageContainer && data.empirical_coverage && data.nodes) {
  initCoverageGraph(coverageContainer, data);
}
```

### Pattern 2: Grounding Status Lookup (Set-based O(1))

**What:** Build `Set` objects from `empirical_coverage.directly_validated` and `empirical_coverage.transitively_grounded` arrays at init time. Use for O(1) coloring lookups.

**When to use:** During node color assignment and click handling.

```javascript
var directSet = {};
var transitiveSet = {};
(ec.directly_validated || []).forEach(function(id) { directSet[id] = true; });
(ec.transitively_grounded || []).forEach(function(id) { transitiveSet[id] = true; });

function groundingColor(nodeId) {
  if (directSet[nodeId]) return 'var(--trust-proved)';  // green
  if (transitiveSet[nodeId]) return 'var(--amber)';      // amber
  return 'var(--text-muted)';                            // grey
}
```

### Pattern 3: Client BFS Path Tracing

**What:** Build adjacency list from `edges[]`, run BFS from clicked node backward (toward dependencies) until reaching a directly-validated node.

**When to use:** On click of any grounded node (directly validated or transitively grounded).

**Key detail:** Edges in the data are `{from, to}` where `from` blocks `to`. A directly validated node is an endpoint (like `bell_test`). To trace the path FROM a transitively grounded node TO a directly validated node, BFS follows `blockedBy` direction (backward through the `from` direction of edges).

```javascript
function bfsPath(startId, targetSet, adjReverse) {
  // adjReverse[nodeId] = [nodes that startId depends on]
  var visited = {};
  var parent = {};
  var queue = [startId];
  visited[startId] = true;
  
  while (queue.length > 0) {
    var current = queue.shift();
    if (current !== startId && targetSet[current]) {
      // Reconstruct path
      var path = [];
      var c = current;
      while (c) { path.push(c); c = parent[c]; }
      return path.reverse();
    }
    (adjReverse[current] || []).forEach(function(neighbor) {
      if (!visited[neighbor]) {
        visited[neighbor] = true;
        parent[neighbor] = current;
        queue.push(neighbor);
      }
    });
  }
  return null; // no path found
}
```

### Pattern 4: Path Highlight via Opacity Toggle

**What:** On click, set all nodes/links to dim opacity, then set path nodes/links to full opacity with glow.

**When to use:** When a grounded node is clicked (D-03).

**Precedent:** The `renderCascade` function (line 9263-9286) starts all nodes at `opacity: 0.2` and transitions them to `opacity: 1` during the BFS ripple. Same approach, but triggered by click instead of automatic.

```javascript
// Dim everything
node.attr('opacity', 0.15);
link.attr('stroke-opacity', 0.05);
labels.attr('opacity', 0.1);

// Highlight path
var pathSet = {};
pathIds.forEach(function(id) { pathSet[id] = true; });

node.filter(function(d) { return pathSet[d.id]; })
  .transition().duration(300)
  .attr('opacity', 1)
  .attr('r', 10);

link.filter(function(d) {
  var sId = typeof d.source === 'object' ? d.source.id : d.source;
  var tId = typeof d.target === 'object' ? d.target.id : d.target;
  return pathSet[sId] && pathSet[tId];
})
  .transition().duration(300)
  .attr('stroke-opacity', 0.8)
  .attr('stroke', 'var(--trust-proved)');
```

### Pattern 5: Click-Away Reset

**What:** Clicking the SVG background (not a node) resets all nodes to their default grounding-colored state.

**When to use:** After any path highlight, user clicks empty space to deselect.

```javascript
svg.on('click', function(event) {
  if (event.target.tagName === 'circle') return;
  // Reset all to grounding colors
  node.transition().duration(200)
    .attr('opacity', 1)
    .attr('r', defaultRadius)
    .attr('fill', function(d) { return groundingColor(d.id); });
  link.transition().duration(200)
    .attr('stroke-opacity', 0.3)
    .attr('stroke', 'var(--edge-default)');
  labels.transition().duration(200).attr('opacity', 0.7);
});
```

### Anti-Patterns to Avoid

- **Do NOT use `innerHTML` to inject SVG:** D3 must create the SVG via `d3.select().append('svg')`. String-based SVG in innerHTML breaks event listeners and D3 data binding.
- **Do NOT use `'` (backslash-apostrophe) in template literals:** Use `\u0027` instead. This is a known project pitfall (shell.js template literal escaping).
- **Do NOT deep-copy the full `data.nodes` array for D3 mutation:** D3 forceSimulation mutates node objects (adds `x`, `y`, `vx`, `vy`). Make shallow copies of each node object before passing to simulation, as done in `renderCascade` line 9241.
- **Do NOT add a new CDN script tag:** D3 7.9.0 is already loaded.
- **Do NOT create a new tooltip element:** Use `ensureTooltip()` which reuses the singleton `vizTooltip`.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Force-directed layout | Custom force calculations | `d3.forceSimulation` with forceLink, forceManyBody, forceCenter, forceCollide | Already proven in codebase with these exact forces |
| Tooltip positioning | Custom tooltip div | `ensureTooltip()` (line 8707) | Singleton pattern, handles positioning, already styled |
| Node status coloring | New color scheme | `var(--trust-proved)`, `var(--amber)`, `var(--text-muted)` | Matches existing trust hierarchy colors |
| Reduced motion check | Custom media query | `window.matchMedia('(prefers-reduced-motion: reduce)').matches` | Pattern used in both existing simulations |
| HTML escaping | Custom escaper | `esc()` function (line 532) | Already handles &, <, >, ", ' |
| Label truncation | Custom truncator | `truncateLabel(text, maxLen)` (line 8719) | Already handles ellipsis |

## Common Pitfalls

### Pitfall 1: D-04 Says Pre-Computed Paths But Data Has None

**What goes wrong:** D-04 references "pre-computed paths in paradigm-data.json (per Phase 1 D-10)" but the extraction script (`extract_coverage()`) does NOT generate a `paths` field. The data only has `directly_validated[]` (list of IDs), `transitively_grounded[]` (list of IDs), `ungrounded[]` (list of IDs), and `edges[]` (list of `{from, to}` pairs).

**Why it happens:** Phase 1 D-10 planned hybrid paths but the implementation only computed the coverage sets, not the actual path traces.

**How to avoid:** Use client-side BFS for ALL path tracing (both direct and transitive). The graph is only 150 nodes and 196 edges -- BFS is instantaneous. This is simpler and avoids needing a data pipeline change.

**Warning signs:** If someone tries to access `data.empirical_coverage.paths` it will be `undefined`.

### Pitfall 2: D3 Mutates Node Objects In-Place

**What goes wrong:** `d3.forceSimulation(nodes)` adds `x`, `y`, `vx`, `vy`, `index` properties directly onto the node objects. If you pass `data.nodes` directly, these properties persist and corrupt the data for other uses.

**Why it happens:** D3 force simulation is designed to mutate the input array for performance.

**How to avoid:** Shallow-copy each node before passing to simulation, exactly as `renderCascade` does:
```javascript
var simNodes = nodesArray.map(function(n) {
  return { id: n.id, label: n.label, status: n.status, phase: n.phase, ... };
});
```

### Pitfall 3: Template Literal Apostrophe Escaping

**What goes wrong:** Using `\'` in shell.js template literal strings causes a blank page regression.

**Why it happens:** The shell.js content goes through string interpolation during the Cloudflare Worker build. Backslash-apostrophe breaks the template literal parsing.

**How to avoid:** Always use `\u0027` for apostrophes in strings. Example from line 6705: `'Sorry\u0027d definitions...'`

### Pitfall 4: SVG Container Must Be In DOM Before D3 Mounts

**What goes wrong:** Calling D3's `d3.select(containerEl).append('svg')` on an element not yet in the DOM results in zero width/height, breaking the viewBox calculation.

**Why it happens:** `renderParadigmContent` builds HTML as a string and assigns to `content.innerHTML`. The DOM elements don't exist until after this assignment.

**How to avoid:** Split into two phases: (1) return HTML string with an empty container div, (2) after innerHTML assignment, query the container and mount D3. The sparkline tooltip pattern (lines 7037-7058) demonstrates this exact flow.

### Pitfall 5: Edge Direction Ambiguity

**What goes wrong:** BFS traces the wrong direction and never reaches a validated node.

**Why it happens:** Edges are `{from, to}` where `from` is the blocker and `to` is the blocked node. To trace from a transitively grounded node to a directly validated node, you must follow the `from` direction (go toward what it depends on / is blocked by). But to trace from a directly validated node showing what it grounds, you follow the `to` direction.

**How to avoid:** Build TWO adjacency lists:
- `adjForward[id]`: nodes that `id` blocks (for "what does this ground?")
- `adjReverse[id]`: nodes that block `id` (for "trace to experiment")

For grounded node click: BFS using `adjForward` from the grounded node to find which validated nodes it connects to, OR BFS using `adjReverse` from the clicked node backward to reach the experiment.

### Pitfall 6: Section Container Width Is Zero During Tab Switch

**What goes wrong:** If the paradigm view is rendered while another tab is active, `containerEl.clientWidth` returns 0, resulting in a broken SVG viewBox.

**Why it happens:** Hidden elements have zero computed dimensions.

**How to avoid:** Use a fallback width: `var w = containerEl.clientWidth || 600;` -- same pattern as `renderSubgraph` (line 8790).

## Code Examples

Verified patterns from the existing codebase:

### SVG Setup (from renderSubgraph, line 8797)
```javascript
var svg = d3.select(containerEl).append('svg')
  .attr('class', 'coverage-graph')
  .attr('viewBox', '0 0 ' + w + ' ' + h)
  .attr('role', 'img')
  .attr('aria-label', 'Empirical coverage map: physics nodes colored by experimental grounding')
  .attr('preserveAspectRatio', 'xMidYMid meet')
  .style('width', '100%')
  .style('max-height', h + 'px');
```

### Force Simulation Setup (from renderSubgraph, line 8808)
```javascript
var simulation = d3.forceSimulation(simNodes)
  .force('link', d3.forceLink(simLinks).id(function(d) { return d.id; }).distance(60))
  .force('charge', d3.forceManyBody().strength(-150))
  .force('center', d3.forceCenter(w / 2, h / 2))
  .force('collide', d3.forceCollide(20));
```

### Reduced Motion Handling (from renderSubgraph, line 8848)
```javascript
var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
if (reducedMotion) {
  for (var i = 0; i < 120; i++) simulation.tick();
  simulation.stop();
  // Position everything at final state
} else {
  simulation.on('tick', function() { /* update positions */ });
}
```

### Tooltip Pattern (from renderSubgraph, line 8880)
```javascript
var tip = ensureTooltip();
node.on('mouseover', function(event, d) {
  tip.innerHTML = '<strong>' + esc(d.label) + '</strong><br>'
    + 'Status: ' + esc(d.status);
  tip.style.left = (event.clientX + 12) + 'px';
  tip.style.top = (event.clientY - 10) + 'px';
  tip.style.opacity = '1';
});
node.on('mouseout', function() { tip.style.opacity = '0'; });
```

### BFS Ripple Animation (from renderCascade, line 9328)
```javascript
for (var depth = 0; depth <= maxVisibleDepth; depth++) {
  (function(d) {
    setTimeout(function() {
      node.filter(function(n) { return n.depth === d; })
        .transition().duration(200)
        .attr('fill', 'var(--red)')
        .attr('opacity', 1);
    }, d * 150);
  })(depth);
}
```

## Data Shape Reference

### empirical_coverage (from paradigm-data.json)
```json
{
  "coverage_pct": 25.3,
  "total_nodes": 150,
  "directly_validated": ["bell_test", "spectral_test", ...],   // 16 IDs
  "directly_validated_count": 16,
  "transitively_grounded": ["bekenstein_bound", "bell_theorem", ...],  // 22 IDs
  "transitively_grounded_count": 22,
  "ungrounded": ["adjoint", "algorithmic_probability", ...],   // 112 IDs
  "ungrounded_count": 112,
  "edges": [{"from": "compact_simple", "to": "principal_bundle"}, ...]  // 196 edges
}
```

### nodes[] (from paradigm-data.json, 150 entries)
```json
{
  "id": "compact_simple",
  "label": "Compact Simple Groups",
  "phase": 2,
  "status": "blocked",
  "difficulty": "medium",
  "file": "PhysProof/Algebra/LieGroup/CompactSimple.lean",
  "blocks": ["principal_bundle", "ym_mass_gap"],
  "blockedBy": ["matrix_lie"],
  "sorry_count": 5,
  "contagion": "3",
  "integrity": "48"
}
```

**Key facts about the data:**
- Nodes do NOT have a `grounding_status` field. Grounding must be determined client-side by checking membership in `directly_validated`/`transitively_grounded`/`ungrounded` arrays.
- No `paths` field exists. All path tracing is client-side BFS.
- Edges use `{from, to}` where `from` blocks `to` (the `from` node is a dependency of the `to` node).
- Edge count (196) is manageable for client-side BFS.

## CSS Additions Needed

New CSS classes for the coverage map, following the existing paradigm.js patterns:

| Class | Purpose | Pattern Follows |
|-------|---------|-----------------|
| `.coverage-graph-container` | Holds the SVG, provides min-height | `.health-sparkline-wrap` |
| `.coverage-hero` | Coverage percentage display above graph | `.val-hero` |
| `.coverage-legend` | Color legend (green/amber/grey) | Inline flexbox, minimal |
| `.coverage-graph` | SVG element class | `.claim-subgraph`, `.cascade-svg` |

**Colors to use (from existing CSS variables):**
- Directly validated (green): `var(--trust-proved)` = `light-dark(#177a5b, #1D9E75)`
- Transitively grounded (amber): `var(--amber)` = `light-dark(#9a6213, #BA7517)`
- Ungrounded (grey): `var(--text-muted)` (or `var(--node-stroke-default)`)
- Path highlight glow: `var(--trust-proved)` with increased stroke-width
- Dimmed state: `opacity: 0.15`

## Recommended Force Parameters

For 150 nodes in a constrained section container:

| Parameter | Value | Rationale |
|-----------|-------|-----------|
| `forceLink.distance` | 45 | Tighter than subgraph (60) because 150 nodes need to fit in smaller area |
| `forceManyBody.strength` | -80 | Weaker repulsion than subgraph (-150) to keep graph compact |
| `forceCenter` | `(w/2, h/2)` | Standard centering |
| `forceCollide` | 14 | Smaller than subgraph (20) to allow tighter packing |
| Node radius | 5 | Smaller than subgraph (8) -- 150 nodes need smaller dots |
| SVG height | 450 | Taller than subgraph (400) to give vertical breathing room |
| Convergence ticks | 200 | More ticks than subgraph (120) because larger graph needs more settling |

These are discretionary and should be tuned visually during implementation.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer (dashboard smoke test) |
| Config file | `tests/dashboard-smoke.js` |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| EMP-03 | Coverage map renders with colored nodes | smoke | `node tests/dashboard-smoke.js` (check SVG present in `#empirical-coverage`) | Needs extension |
| EMP-04 | Clicking a node highlights path or shows tooltip | manual | Manual browser test (click interactions) | N/A |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js`
- **Per wave merge:** `node tests/dashboard-smoke.js` + visual inspection of `/paradigm` page
- **Phase gate:** Smoke test green + manual click-through of green/amber/grey nodes

### Wave 0 Gaps
- [ ] Extend `tests/dashboard-smoke.js` to navigate to `/paradigm` and verify `#empirical-coverage` contains an SVG with circles
- [ ] No framework install needed (Puppeteer already installed in `tests/`)

## Function Inventory

Functions to create (new):

| Function | Purpose | Lines (est.) |
|----------|---------|-------------|
| `renderCoverageMap(data)` | Returns HTML string: hero stat + legend + empty container div | ~30 |
| `initCoverageGraph(containerEl, data)` | Mounts D3 simulation, colors nodes, attaches click handlers | ~120 |
| `bfsCoveragePath(startId, targetSet, adj)` | BFS from node to nearest validated node, returns path array | ~25 |
| `highlightCoveragePath(pathIds, node, link, labels)` | Dims non-path, highlights path nodes/links | ~30 |
| `resetCoverageHighlight(node, link, labels, groundingColor)` | Restores default grounding colors | ~15 |
| `buildCoverageTooltip(nodeId, groundingStatus, data)` | Builds tooltip HTML for clicked node | ~25 |

Functions to modify (existing):

| Function | Change | Location |
|----------|--------|----------|
| `renderParadigmContent` | Replace placeholder with `renderCoverageMap(data)` call + post-render D3 mount | Line 7008 |

## Project Constraints (from CLAUDE.md)

- Template literal escaping: Use `\u0027` not `\'` for apostrophes in shell.js strings
- Dashboard smoke test: Run `node tests/dashboard-smoke.js` before and after every edit
- Never overwrite hand-crafted SVG files with auto-generated ones
- When editing HTML/JS template literals, never use regex-based string replacement
- D3 is already loaded (7.9.0) -- do NOT add another script tag
- CSS uses `light-dark()` function for theme support (existing pattern)
- CSS uses `color-mix(in srgb, ...)` for tinted backgrounds (existing pattern)
- All CSS additions go into `dashboard/src/styles/paradigm.js` as string concatenation to the existing `PARADIGM_CSS` template literal

## Sources

### Primary (HIGH confidence)
- `dashboard/src/html/shell.js` lines 8789-8895 -- `renderSubgraph` function, verified D3 forceSimulation pattern
- `dashboard/src/html/shell.js` lines 9213-9374 -- `renderCascade` function, verified BFS ripple animation pattern
- `dashboard/src/html/shell.js` lines 6970-7060 -- `renderParadigmContent` function, verified section rendering pattern
- `dashboard/src/styles/paradigm.js` -- Full paradigm CSS, verified section container and trust color classes
- `dashboard/src/styles/theme.js` lines 31-32, 87-100 -- CSS variable definitions for colors
- `scripts/extract-paradigm-data.py` lines 613-732 -- `extract_coverage()` function, verified data shape
- `scripts/extract-paradigm-data.py` lines 791-824 -- `build_nodes_array()` function, verified node fields
- `.paradigm-data.json` -- Live data verified: 150 nodes, 196 edges, no `paths` field, no `grounding_status` on nodes

### Secondary (MEDIUM confidence)
- `.planning/phases/01-data-extraction-pipeline/01-CONTEXT.md` D-10 -- Planned pre-computed paths, but verified NOT implemented in extraction script

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- D3 7.9.0 confirmed loaded, two existing forceSimulation patterns verified in source
- Architecture: HIGH -- All integration points, data shapes, and function signatures verified by reading source code
- Pitfalls: HIGH -- All pitfalls derived from actual code inspection (missing paths field, mutation behavior, escaping rules)

**Research date:** 2026-04-04
**Valid until:** 2026-05-04 (stable -- dashboard code changes infrequently)
