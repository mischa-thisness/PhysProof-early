# Phase 7: Core Scientific Visualizations - Research

**Researched:** 2026-03-27
**Domain:** D3.js force-directed graphs, SVG animation, scientific data visualization within Cloudflare Worker
**Confidence:** HIGH

## Summary

Phase 7 adds three interactive D3.js visualizations to the narrative journey built in Phase 6: (1) force-directed theorem dependency subgraphs embedded in each claim card's sticky graphic panel, (2) an animated 4-stage proof-to-data pipeline triggered by Scrollama scroll events, and (3) uncertainty error bars on measurement data points rendered as SVG with interactive hover tooltips.

The existing codebase uses hand-rolled SVG string concatenation for the main graph view (the `_renderGraphInner` function builds SVG strings directly -- no D3 involved anywhere in the current dashboard). D3.js will be entirely new to the codebase. However, the architecture is ready: Scrollama is already loaded from CDN, the narrative claim structure (`NARRATIVE_CLAIMS`, `NARRATIVE_STAGE_CONTENT`, `updateNarrativeGraphic`) provides clean integration points, and all needed data (NODES with blocks/blockedBy, PHYS_DATASETS with value/uncertainty) is already available client-side.

**Primary recommendation:** Load D3.js v7.9.0 from jsDelivr CDN alongside existing Scrollama. Build all three visualizations as functions called from `updateNarrativeGraphic` and `initScrollama`, rendering into the `.narrative-graphic-content` div of each claim's sticky panel. Use the existing theme CSS variables (--green, --amber, --red, --cyan, --purple) for all colors. Respect `prefers-reduced-motion` by skipping force simulation ticks and showing final-state layout directly.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** D3.js v7 loaded from CDN (~85KB gzipped). No npm bundling -- consistent with Worker architecture.
- **D-02:** SVG rendering (not Canvas) -- sufficient for the data page scale (under 100 nodes per subgraph) and supports CSS styling + interaction.
- **D-03:** Each claim card embeds a small force-directed graph showing the theorems that support it. Nodes = theorems, edges = dependencies. Node color = proof status (proved/sorry/planned).
- **D-04:** Graph data sourced from the existing sorry-db dependency graph or hardcoded per claim. Interactive: hover shows theorem name + status, click links to Lean source.
- **D-05:** 4-stage horizontal pipeline: Theorem -> Prediction -> Measurement -> Verdict. Each stage lights up in sequence (600-800ms per stage) when the user scrolls to the proof-to-data section.
- **D-06:** Animation triggered by Scrollama step enter, not autoplay. Respects prefers-reduced-motion.
- **D-07:** Measurement data points rendered as SVG circles with vertical error bars showing the uncertainty interval. Central value = circle, ± uncertainty = bar endpoints.
- **D-08:** Error bars are interactive -- hover shows exact value +/- uncertainty text.

### Claude's Discretion
- D3 force simulation parameters (charge, link distance, collision)
- SVG dimensions and viewport sizing
- Color palette for node status (use existing dashboard theme variables)
- Exact animation timing and easing functions
- Whether to use D3 transitions or CSS animations for the pipeline
- Mobile responsive behavior for SVG visualizations

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| VIZ-01 | D3.js force-directed subgraph for theorem dependencies within each claim | NODES array has blocks/blockedBy edges; filter by claim's phaseKeys to get subgraph nodes; D3 forceSimulation renders in `.narrative-graphic-content` div |
| VIZ-02 | Animated proof-to-data pipeline flow (4-stage: Theorem -> Prediction -> Measurement -> Verdict) | Scrollama onStepEnter already triggers `updateNarrativeGraphic`; pipeline SVG rendered with D3 transitions (600-800ms per stage); reduced-motion shows final state |
| VIZ-03 | Uncertainty visualization -- error bars, confidence intervals on measurement points | BUNDLED_DATA entries have `value` and `uncertainty` fields; SVG circles + vertical bars; hover tooltip shows exact text |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| D3.js | 7.9.0 | Force layout, scales, axes, transitions, selections | The standard for custom scientific visualization on the web; nothing else offers force-directed + scales + transitions in one package |
| Scrollama | 3.2.0 | Scroll-triggered animation events | Already loaded in the dashboard; 5KB, zero dependencies, uses IntersectionObserver |

### Supporting (already in codebase)
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| KaTeX | 0.16.21 | Math rendering in tooltips/labels | Already loaded; use for rendering formulas in pipeline stage labels |
| DOMPurify | 3.2.4 | Sanitize any user-facing HTML | Already loaded; use for tooltip content if derived from data |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| D3 full bundle (85KB gz) | D3 individual ESM modules (~30KB gz) | Smaller payload but multiple HTTP requests; optimize later if needed |
| D3 transitions for pipeline | CSS @keyframes animations | CSS animations are simpler but harder to synchronize with Scrollama step callbacks; D3 transitions integrate better with the existing JS architecture |
| SVG error bars | HTML/CSS divs with borders | SVG keeps everything in one coordinate system with the subgraph; mixing DOM and SVG adds complexity |

**CDN script tag (add to HTML_HEAD in shell.js):**
```html
<script defer src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js"></script>
```

**Version verification:**
- D3.js: 7.9.0 (verified via `npm view d3 version`, 2026-03-27)
- Scrollama: 3.2.0 (already in HTML_HEAD, verified current)

## Architecture Patterns

### Integration Points in Existing Code

The critical architectural insight: **all three visualizations render into the existing `.narrative-graphic-content` div** inside each claim's sticky panel. The `updateNarrativeGraphic(claimEl, stage)` function already switches content based on the active Scrollama stage. Phase 7 enhances this function with D3-rendered SVG instead of the current simple text/number displays.

```
Existing flow (Phase 6):
  initScrollama() -> onStepEnter -> updateNarrativeGraphic(claimEl, stage)
    stage === 'theorem'    -> shows claim text (plain <p>)
    stage === 'proof'      -> shows percentage + progress bar
    stage === 'prediction' -> shows "Testable prediction" text
    stage === 'experiment' -> shows evidence count number
    stage === 'verdict'    -> shows checkmark

Phase 7 enhanced flow:
  initScrollama() -> onStepEnter -> updateNarrativeGraphic(claimEl, stage)
    stage === 'theorem'    -> D3 FORCE-DIRECTED SUBGRAPH (VIZ-01)
    stage === 'proof'      -> shows percentage + progress bar (unchanged)
    stage === 'prediction' -> D3 PIPELINE ANIMATION (VIZ-02)
    stage === 'experiment' -> D3 ERROR BARS CHART (VIZ-03)
    stage === 'verdict'    -> shows checkmark (unchanged)
```

### File Structure (within existing codebase)

All code lives in existing files -- no new files needed:

```
dashboard/src/
├── html/shell.js          # Add D3 rendering functions, modify updateNarrativeGraphic
├── styles/data.js         # Add CSS for D3 SVG elements, tooltips, error bars
└── (HTML_HEAD in shell.js) # Add D3 CDN script tag
```

### Pattern 1: Subgraph Data Extraction from NODES
**What:** Filter the global NODES array (populated from sorry-db via buildNodes) to extract a claim-specific subgraph.
**When to use:** When rendering the theorem dependency graph for a specific claim card.
**Implementation:**

```javascript
function getClaimSubgraph(claimId) {
  var claim = NARRATIVE_CLAIMS.find(function(c) { return c.id === claimId; });
  if (!claim) return { nodes: [], links: [] };

  // Get phase numbers for this claim
  var phases = claim.proofStatus.phaseKeys.map(Number);

  // Filter NODES to those in this claim's phases
  var subNodes = NODES.filter(function(n) {
    return phases.indexOf(n.phase) >= 0;
  });

  // Build node ID set for edge filtering
  var nodeIds = {};
  subNodes.forEach(function(n) { nodeIds[n.id] = true; });

  // Extract edges from blocks/blockedBy
  var links = [];
  subNodes.forEach(function(n) {
    (n.blocks || []).forEach(function(targetId) {
      if (nodeIds[targetId]) {
        links.push({ source: n.id, target: targetId });
      }
    });
  });

  return {
    nodes: subNodes.map(function(n) {
      return {
        id: n.id,
        label: n.label || n.id,
        status: n.status,
        phase: n.phase,
        file: n.file,
        sorry: n.sorry || 0
      };
    }),
    links: links
  };
}
```

**Key data facts (from codebase analysis):**
- `NODES` is built from API response (`appData.state.sorry_db.nodes`) merged with `FALLBACK_NODES`
- Each node has: `id`, `label`, `phase`, `status` (done/open/planned), `blocks[]`, `blockedBy[]`, `file`, `sorry` count
- The mass-gap claim spans phases 0-5 (~60 nodes), bell-nonlocality phases 6-7 (~20 nodes), bekenstein phases 7-8 (~15 nodes), spectral-prediction phase 1 (~15 nodes)
- Some claims will have 15-60 nodes, which is within SVG performance range

### Pattern 2: Force-Directed Graph Rendering
**What:** Render a D3 force simulation into an SVG container.
**When to use:** When the theorem stage is active for a claim.

```javascript
function renderSubgraph(containerEl, graphData) {
  var w = containerEl.clientWidth;
  var h = Math.min(containerEl.clientHeight - 80, 400);

  // Clear previous
  d3.select(containerEl).select('svg.claim-subgraph').remove();

  var svg = d3.select(containerEl)
    .append('svg')
    .attr('class', 'claim-subgraph')
    .attr('viewBox', '0 0 ' + w + ' ' + h)
    .attr('role', 'img')
    .attr('aria-label', 'Theorem dependency graph');

  var simulation = d3.forceSimulation(graphData.nodes)
    .force('link', d3.forceLink(graphData.links).id(function(d) { return d.id; }).distance(60))
    .force('charge', d3.forceManyBody().strength(-150))
    .force('center', d3.forceCenter(w / 2, h / 2))
    .force('collision', d3.forceCollide().radius(20));

  // Reduced motion: skip animation, run to convergence
  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reducedMotion) {
    simulation.tick(120);
    simulation.stop();
  }

  // Draw links
  var link = svg.append('g')
    .selectAll('line')
    .data(graphData.links)
    .join('line')
    .attr('stroke', 'var(--edge-default)')
    .attr('stroke-width', 1.5)
    .attr('stroke-opacity', 0.6);

  // Draw nodes
  var node = svg.append('g')
    .selectAll('circle')
    .data(graphData.nodes)
    .join('circle')
    .attr('r', 8)
    .attr('fill', function(d) { return statusColor(d.status); })
    .attr('stroke', function(d) { return statusStroke(d.status); })
    .attr('stroke-width', 1.5)
    .style('cursor', 'pointer');

  // Labels
  var label = svg.append('g')
    .selectAll('text')
    .data(graphData.nodes)
    .join('text')
    .text(function(d) { return truncate(d.label, 12); })
    .attr('font-size', '9px')
    .attr('fill', 'var(--text-dim)')
    .attr('text-anchor', 'middle')
    .attr('dy', 20);

  // Tick handler
  if (!reducedMotion) {
    simulation.on('tick', function() {
      link.attr('x1', function(d) { return d.source.x; })
          .attr('y1', function(d) { return d.source.y; })
          .attr('x2', function(d) { return d.target.x; })
          .attr('y2', function(d) { return d.target.y; });
      node.attr('cx', function(d) { return d.x; })
          .attr('cy', function(d) { return d.y; });
      label.attr('x', function(d) { return d.x; })
           .attr('y', function(d) { return d.y; });
    });
  } else {
    // Set positions from converged simulation
    link.attr('x1', function(d) { return d.source.x; })
        .attr('y1', function(d) { return d.source.y; })
        .attr('x2', function(d) { return d.target.x; })
        .attr('y2', function(d) { return d.target.y; });
    node.attr('cx', function(d) { return d.x; })
        .attr('cy', function(d) { return d.y; });
    label.attr('x', function(d) { return d.x; })
         .attr('y', function(d) { return d.y; });
  }

  return simulation;
}
```

### Pattern 3: Status Color Mapping
**What:** Map sorry-db node status to existing theme CSS variables.
**When to use:** All D3 visualizations use this for consistent coloring.

```javascript
function statusColor(status) {
  switch (status) {
    case 'done': return 'var(--green)';
    case 'open': return 'var(--amber)';
    case 'planned': return 'var(--text-muted)';
    case 'stuck': return 'var(--red)';
    case 'in-progress': return 'var(--purple)';
    default: return 'var(--text-muted)';
  }
}
function statusStroke(status) {
  switch (status) {
    case 'done': return 'var(--node-stroke-proven)';
    case 'open': return 'var(--node-stroke-default)';
    case 'planned': return 'var(--node-stroke-planned)';
    default: return 'var(--node-stroke-default)';
  }
}
```

### Pattern 4: Pipeline Animation
**What:** 4-stage horizontal pipeline with sequential activation.
**When to use:** When the prediction stage is active for a claim.

```javascript
function renderPipeline(containerEl, claimId, animateNow) {
  var w = containerEl.clientWidth;
  var h = 120;
  var stages = [
    { label: 'Theorem', icon: '\u{1f4d0}', color: 'var(--purple)' },
    { label: 'Prediction', icon: '\u{1f52e}', color: 'var(--cyan)' },
    { label: 'Measurement', icon: '\u{1f52c}', color: 'var(--amber)' },
    { label: 'Verdict', icon: '\u2713', color: 'var(--green)' }
  ];
  var stageW = w / stages.length;
  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  d3.select(containerEl).select('svg.pipeline-anim').remove();

  var svg = d3.select(containerEl)
    .append('svg')
    .attr('class', 'pipeline-anim')
    .attr('viewBox', '0 0 ' + w + ' ' + h)
    .attr('role', 'img')
    .attr('aria-label', 'Proof to data pipeline: Theorem, Prediction, Measurement, Verdict');

  stages.forEach(function(stage, i) {
    var cx = stageW * i + stageW / 2;
    var cy = h / 2;
    var g = svg.append('g').attr('class', 'pipeline-stage-' + i);

    // Connection line (not for first stage)
    if (i > 0) {
      g.append('line')
        .attr('x1', stageW * (i - 1) + stageW / 2 + 20)
        .attr('y1', cy)
        .attr('x2', cx - 20)
        .attr('y2', cy)
        .attr('stroke', 'var(--border)')
        .attr('stroke-width', 2)
        .attr('stroke-dasharray', '4 3');
    }

    // Circle
    g.append('circle')
      .attr('cx', cx)
      .attr('cy', cy)
      .attr('r', 18)
      .attr('fill', 'var(--bg2)')
      .attr('stroke', 'var(--border)')
      .attr('stroke-width', 2);

    // Label
    g.append('text')
      .attr('x', cx)
      .attr('y', cy + 36)
      .attr('text-anchor', 'middle')
      .attr('font-size', '11px')
      .attr('fill', 'var(--text-dim)')
      .text(stage.label);

    // Initial state: dimmed
    g.style('opacity', reducedMotion || !animateNow ? 1 : 0.2);
  });

  // Animate stages sequentially
  if (animateNow && !reducedMotion) {
    stages.forEach(function(stage, i) {
      svg.select('.pipeline-stage-' + i)
        .transition()
        .delay(i * 700)
        .duration(500)
        .ease(d3.easeCubicOut)
        .style('opacity', 1);

      svg.select('.pipeline-stage-' + i + ' circle')
        .transition()
        .delay(i * 700)
        .duration(500)
        .attr('fill', stage.color)
        .attr('stroke', stage.color);

      // Activate connection line
      if (i > 0) {
        svg.select('.pipeline-stage-' + i + ' line')
          .transition()
          .delay(i * 700)
          .duration(300)
          .attr('stroke', stage.color)
          .attr('stroke-dasharray', 'none');
      }
    });
  } else {
    // Reduced motion or no animation: show final state
    stages.forEach(function(stage, i) {
      svg.select('.pipeline-stage-' + i + ' circle')
        .attr('fill', stage.color)
        .attr('stroke', stage.color);
      if (i > 0) {
        svg.select('.pipeline-stage-' + i + ' line')
          .attr('stroke', stage.color)
          .attr('stroke-dasharray', 'none');
      }
    });
  }
}
```

### Pattern 5: Error Bars
**What:** SVG circles with vertical bars for uncertainty visualization.
**When to use:** When the experiment stage is active for a claim.

```javascript
function renderErrorBars(containerEl, evidence) {
  var numericEvidence = evidence.filter(function(ev) {
    return ev.value && typeof parseFloat(ev.value) === 'number' && !isNaN(parseFloat(ev.value));
  });
  if (numericEvidence.length === 0) return;

  var w = containerEl.clientWidth;
  var h = Math.min(300, containerEl.clientHeight - 60);
  var margin = { top: 20, right: 20, bottom: 40, left: 40 };

  d3.select(containerEl).select('svg.error-bars').remove();

  var svg = d3.select(containerEl)
    .append('svg')
    .attr('class', 'error-bars')
    .attr('viewBox', '0 0 ' + w + ' ' + h)
    .attr('role', 'img')
    .attr('aria-label', 'Measurement values with error bars');

  // Parse numeric data
  var data = numericEvidence.map(function(ev, i) {
    var val = parseFloat(ev.value);
    var unc = ev.uncertainty ? parseFloat(ev.uncertainty) : 0;
    return { label: ev.measurement, value: val, uncertainty: unc, idx: i, source: ev.source };
  });

  // Scales
  var xScale = d3.scaleBand()
    .domain(data.map(function(d) { return d.label; }))
    .range([margin.left, w - margin.right])
    .padding(0.3);

  var allVals = [];
  data.forEach(function(d) {
    allVals.push(d.value - d.uncertainty);
    allVals.push(d.value + d.uncertainty);
  });
  var yScale = d3.scaleLinear()
    .domain([d3.min(allVals) * 0.95, d3.max(allVals) * 1.05])
    .range([h - margin.bottom, margin.top]);

  // Draw error bars (vertical lines + caps)
  data.forEach(function(d) {
    var cx = xScale(d.label) + xScale.bandwidth() / 2;
    var yHi = yScale(d.value + d.uncertainty);
    var yLo = yScale(d.value - d.uncertainty);
    var yMid = yScale(d.value);

    // Vertical bar
    svg.append('line')
      .attr('x1', cx).attr('y1', yHi)
      .attr('x2', cx).attr('y2', yLo)
      .attr('stroke', 'var(--cyan)')
      .attr('stroke-width', 2);

    // Top cap
    svg.append('line')
      .attr('x1', cx - 4).attr('y1', yHi)
      .attr('x2', cx + 4).attr('y2', yHi)
      .attr('stroke', 'var(--cyan)')
      .attr('stroke-width', 2);

    // Bottom cap
    svg.append('line')
      .attr('x1', cx - 4).attr('y1', yLo)
      .attr('x2', cx + 4).attr('y2', yLo)
      .attr('stroke', 'var(--cyan)')
      .attr('stroke-width', 2);

    // Central circle
    svg.append('circle')
      .attr('cx', cx).attr('cy', yMid)
      .attr('r', 5)
      .attr('fill', 'var(--cyan)')
      .attr('stroke', 'var(--bg1)')
      .attr('stroke-width', 1.5)
      .style('cursor', 'pointer')
      .attr('aria-label', d.label + ': ' + d.value + ' plus or minus ' + d.uncertainty);
  });
}
```

### Anti-Patterns to Avoid

- **Do NOT use Canvas rendering.** SVG is specified in D-02 and is correct for the scale (under 100 nodes). Canvas would lose CSS variable theming, ARIA accessibility, and click targeting.
- **Do NOT add a build step for D3.** Load from CDN like Scrollama. The Worker architecture has no bundler.
- **Do NOT create new .js files.** The Worker bundles shell.js via esbuild import. Adding new files requires updating the esbuild config. Instead, add D3 rendering functions directly in shell.js.
- **Do NOT modify the main graph view (`renderGraph`/`_renderGraphInner`).** That uses hand-rolled SVG and works well. D3 is only for the narrative view visualizations.
- **Do NOT use D3's data join pattern for the pipeline animation.** The pipeline has exactly 4 fixed stages -- just render them directly. Data join is for dynamic/changing datasets.
- **Do NOT store D3 simulation references globally.** Clean up simulations in the `narrativeScrollers` cleanup loop to prevent memory leaks on SPA re-render.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Force-directed layout | Custom spring-physics loop | `d3.forceSimulation` | Barnes-Hut n-body algorithm, configurable forces, tick-based rendering |
| Scale mapping (data -> pixels) | Manual linear interpolation | `d3.scaleLinear`, `d3.scaleBand` | Handles domain/range, clamping, nice ticks, inversion |
| SVG transitions | `setTimeout` chains with manual attr setting | `d3.transition` | Easing, duration, delay, chaining, interrupt handling built in |
| Tooltip positioning | Fixed offset from cursor | CSS tooltip with `transform` based on element bbox | Avoids overflow, handles edge cases automatically |
| Tick formatting | `toFixed` / `toExponential` manually | `d3.format` | SI prefixes, significant digits, localized formatting |

**Key insight:** D3's power is in the composition of scales + selections + transitions. Using D3 just for force layout while hand-rolling everything else misses the point. Use D3 selections throughout the visualization code for consistency.

## Common Pitfalls

### Pitfall 1: D3 CDN Not Loaded When Narrative Renders
**What goes wrong:** `updateNarrativeGraphic` is called before the D3 CDN script finishes loading, causing `d3 is not defined` errors.
**Why it happens:** The D3 script tag has `defer`, so it loads after HTML parsing but may not be ready when `initScrollama` fires (which also depends on `defer`ed Scrollama).
**How to avoid:** Guard all D3 calls with `if (typeof d3 === 'undefined') return;` -- exactly the same pattern used for Scrollama: `if (typeof scrollama !== 'function') return;` on line 5088.
**Warning signs:** Console errors about `d3` being undefined, blank graphic panels.

### Pitfall 2: Force Simulation Memory Leaks on SPA Re-render
**What goes wrong:** Each time the user navigates away from data view and back, new D3 force simulations are created without stopping the old ones. After several navigations, dozens of simulations are ticking in the background.
**Why it happens:** The existing `narrativeScrollers` cleanup destroys Scrollama instances but doesn't know about D3 simulations.
**How to avoid:** Store simulation references in an array (e.g., `narrativeSimulations`). In the cleanup section at the top of `initScrollama`, call `.stop()` on each simulation and clear the array.
**Warning signs:** Increasing CPU usage after repeated SPA navigation, janky animations.

### Pitfall 3: SVG viewBox Not Matching Container Size
**What goes wrong:** The D3 SVG renders at the wrong size or with distorted aspect ratio inside the `.narrative-graphic-content` div.
**Why it happens:** The `.narrative-graphic` panel uses `position: sticky` with `height: calc(100vh - 120px)` and `width: 40%`. The inner `.narrative-graphic-content` div has no explicit dimensions -- it flexes.
**How to avoid:** Read `containerEl.clientWidth` and `containerEl.clientHeight` at render time. Use `viewBox` (not explicit width/height attributes) so SVG scales responsively. Add `preserveAspectRatio="xMidYMid meet"` for correct centering.
**Warning signs:** SVG appearing too small, cut off, or stretched.

### Pitfall 4: Error Bars With Non-Numeric Evidence
**What goes wrong:** Trying to render error bars for evidence entries like "PROVED in Lean4" (which has no numeric value) crashes the scale computation.
**Why it happens:** Not all evidence entries in NARRATIVE_CLAIMS have numeric `value` fields. The Bell nonlocality claim has 2 "proved" entries with text values and 4 with numeric S values.
**How to avoid:** Filter evidence entries to only those with parseable numeric values before building scales. The `renderErrorBars` function above includes this filter.
**Warning signs:** NaN positions in SVG, missing or misplaced circles.

### Pitfall 5: Mobile Layout Breaks Sticky Panel
**What goes wrong:** On mobile (< 768px), the narrative layout switches to column mode. The sticky graphic panel becomes static and much shorter. D3 visualizations rendered for desktop dimensions don't fit.
**Why it happens:** CSS media query changes `.narrative-graphic` from `sticky` to `relative` and `width: 40%` to `width: 100%` at 768px.
**How to avoid:** Use `viewBox` for all SVGs (scales automatically). For the subgraph, reduce force strength and node count on mobile. For the pipeline, switch to vertical layout. Check `containerEl.clientWidth < 400` to toggle layout.
**Warning signs:** Overlapping nodes on mobile, pipeline stages stacking vertically but still laid out horizontally.

### Pitfall 6: Claim Subgraph Too Large (Mass Gap Has ~60 Nodes)
**What goes wrong:** The mass gap claim spans phases 0-5, which includes ~60 nodes. A force-directed graph with 60 nodes in a 300px-wide sticky panel becomes an unreadable hairball.
**Why it happens:** Naive filtering by phase gives too many nodes for the viewport.
**How to avoid:** For claims with >15 nodes, show only milestone nodes and their immediate dependencies (1-hop subgraph from milestones). Each claim's `proofStatus.phaseKeys` maps to phases; filter to milestone nodes (`n.milestone === true`) plus their direct blockers/blockees. Cap at 15 nodes. Alternatively, hardcode a curated subset per claim.
**Warning signs:** Overlapping labels, indistinguishable node clusters, slow force convergence.

## Code Examples

### Integration Point: Modified updateNarrativeGraphic

The key modification is to the existing `updateNarrativeGraphic` function (currently at line 5129 of shell.js). The function already receives `claimEl` and `stage` parameters.

```javascript
// Source: dashboard/src/html/shell.js (modified)
function updateNarrativeGraphic(claimEl, stage) {
  var stageLabel = claimEl.querySelector('.narrative-graphic-stage');
  if (stageLabel) {
    var labels = { theorem: 'The Claim', proof: 'The Proof', prediction: 'The Prediction', experiment: 'The Evidence', verdict: 'The Verdict' };
    stageLabel.textContent = labels[stage] || stage;
  }

  var contentEl = claimEl.querySelector('.narrative-graphic-content');
  if (!contentEl) return;
  var claimId = claimEl.getAttribute('data-claim');

  // D3 guard (same pattern as Scrollama guard on line 5088)
  var hasD3 = typeof d3 !== 'undefined';

  if (stage === 'theorem' && hasD3) {
    // VIZ-01: Force-directed subgraph
    var graphData = getClaimSubgraph(claimId);
    if (graphData.nodes.length > 0) {
      contentEl.innerHTML = '';
      renderSubgraph(contentEl, graphData);
    } else {
      // Fallback to text if no graph data
      contentEl.innerHTML = '<p style="color:var(--text-dim);font-size:14px;text-align:center;">...</p>';
    }
  } else if (stage === 'prediction' && hasD3) {
    // VIZ-02: Pipeline animation
    contentEl.innerHTML = '';
    renderPipeline(contentEl, claimId, true);
  } else if (stage === 'experiment' && hasD3) {
    // VIZ-03: Error bars
    var claimData = NARRATIVE_CLAIMS.find(function(c) { return c.id === claimId; });
    if (claimData && claimData.evidence) {
      contentEl.innerHTML = '';
      renderErrorBars(contentEl, claimData.evidence);
    }
  }
  // ... existing cases for proof, verdict unchanged
}
```

### Hover Tooltip Pattern

```javascript
// Tooltip element (create once, reuse)
var vizTooltip = null;
function ensureTooltip() {
  if (!vizTooltip) {
    vizTooltip = d3.select('body').append('div')
      .attr('class', 'viz-tooltip')
      .style('position', 'fixed')
      .style('pointer-events', 'none')
      .style('opacity', 0);
  }
  return vizTooltip;
}

// Usage on nodes:
node.on('mouseover', function(event, d) {
  var tip = ensureTooltip();
  tip.html('<strong>' + esc(d.label) + '</strong><br>'
    + '<span style="color:' + statusColor(d.status) + '">' + d.status + '</span>'
    + (d.sorry > 0 ? '<br>' + d.sorry + ' sorry' : ''))
    .style('left', (event.clientX + 12) + 'px')
    .style('top', (event.clientY - 10) + 'px')
    .transition().duration(150).style('opacity', 1);
})
.on('mouseout', function() {
  ensureTooltip().transition().duration(150).style('opacity', 0);
});
```

### CSS for D3 Visualizations (add to data.js)

```css
/* D3 visualization styles (Phase 7) */
.claim-subgraph {
  width: 100%;
  max-height: 400px;
}
.pipeline-anim {
  width: 100%;
  max-height: 140px;
}
.error-bars {
  width: 100%;
  max-height: 300px;
}

/* Tooltip */
.viz-tooltip {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 8px 12px;
  font-size: 12px;
  color: var(--text);
  z-index: 1000;
  box-shadow: 0 4px 12px rgba(0,0,0,0.3);
  max-width: 240px;
  line-height: 1.4;
}

/* Reduced motion for D3 visualizations */
@media (prefers-reduced-motion: reduce) {
  .claim-subgraph circle,
  .pipeline-anim circle,
  .error-bars circle {
    transition: none !important;
  }
}

/* Mobile: stack pipeline vertically */
@media (max-width: 768px) {
  .pipeline-anim {
    max-height: 280px;
  }
}
```

### Simulation Cleanup Pattern

```javascript
// Store active simulations for cleanup
var narrativeSimulations = [];

function initScrollama() {
  // Clean up D3 simulations from previous render
  narrativeSimulations.forEach(function(sim) { sim.stop(); });
  narrativeSimulations = [];

  // Clean up tooltip
  if (vizTooltip) { vizTooltip.remove(); vizTooltip = null; }

  // ... existing Scrollama cleanup and setup ...
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Hand-rolled SVG strings | D3.js declarative selections | D3 v4 (2016) for data join, D3 v7 for ESM | D3 handles enter/update/exit automatically; no manual string concatenation needed |
| Separate d3-force, d3-selection packages | Full D3 bundle from CDN | D3 v7 (2021) unified ESM | Single import, tree-shakeable if using ESM modules |
| jQuery-based tooltip positioning | CSS/D3 with event.clientX | N/A | No jQuery dependency, works with pointer events |
| Canvas for force graphs | SVG for <1000 nodes | Always | SVG gives ARIA, CSS variables, per-element events |

**Deprecated/outdated:**
- D3 v3/v4 selection patterns (`.enter().append()`) still work but D3 v7's `.join()` is cleaner and preferred
- `d3.event` was removed in D3 v7 -- use the event parameter passed to handler functions directly

## Open Questions

1. **Mass gap subgraph size**
   - What we know: The mass gap claim spans phases 0-5 with ~60 nodes. This is too many for a small sticky panel.
   - What's unclear: The exact node count and optimal subset. Should we show only milestones? Top-N by dependency score?
   - Recommendation: Filter to milestone nodes plus 1-hop neighbors. If still >15, hardcode a curated list per claim. The planner should define specific node subsets per claim.

2. **Error bar data parsing from evidence strings**
   - What we know: Some evidence entries have numeric values directly (e.g., Bell test S values: "2.42"), others have text (e.g., "PROVED in Lean4", "99% from QCD binding").
   - What's unclear: Whether the NARRATIVE_CLAIMS evidence structure needs modification to separate numeric from text values.
   - Recommendation: Parse with a regex or parseFloat; filter out entries where parsing fails. No schema change needed.

3. **Pipeline animation replay**
   - What we know: The pipeline animation triggers on Scrollama step enter. Users can scroll back and forth.
   - What's unclear: Should the animation replay every time the user scrolls back to the prediction stage? Or play once and show final state on subsequent visits?
   - Recommendation: Track a "has-played" flag per claim. First visit: animate. Subsequent: show final state. Add a "replay" button for manual re-trigger.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| D3.js (CDN) | VIZ-01, VIZ-02, VIZ-03 | N/A (client-side CDN) | 7.9.0 | Graceful degradation: show existing text content from Phase 6 |
| Scrollama (CDN) | VIZ-02 (trigger) | Already loaded | 3.2.0 | -- |
| esbuild | Bundling shell.js changes | Checked at deploy time | -- | -- |
| wrangler | Local dev testing | Checked at deploy time | -- | -- |

**Missing dependencies with no fallback:** None. D3 loads from CDN; if CDN is down, existing Phase 6 content renders as fallback.

**Missing dependencies with fallback:** D3 from CDN. If CDN load fails, the `if (typeof d3 === 'undefined') return;` guard ensures the existing narrative content (text, percentages, checkmarks from Phase 6) remains visible. The visualizations are progressive enhancement, not required for the page to function.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer (existing in `tests/`) |
| Config file | `tests/package.json` |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js` (same -- single test file) |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| VIZ-01 | Force-directed subgraph renders in narrative graphic panel | smoke | `node tests/dashboard-smoke.js` + manual visual check of screenshot | Exists (extend) |
| VIZ-02 | Pipeline animation triggers on scroll to prediction stage | manual | Scroll interaction in browser, check screenshot | Manual only -- Scrollama triggers require real scroll events |
| VIZ-03 | Error bars render with correct values and interactive hover | smoke | `node tests/dashboard-smoke.js` + check for SVG elements | Exists (extend) |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js` (screenshot visual check)
- **Per wave merge:** Full smoke test + manual scroll-through in browser
- **Phase gate:** Smoke test passes + manual visual verification of all 4 claim cards in narrative view

### Wave 0 Gaps
- [ ] Extend `tests/dashboard-smoke.js` to navigate to data view and check for D3 SVG elements (`.claim-subgraph`, `.pipeline-anim`, `.error-bars`)
- [ ] Add assertion: `document.querySelectorAll('.claim-subgraph').length >= 1` after navigating to data view

## Sources

### Primary (HIGH confidence)
- D3.js v7.9.0 -- verified via `npm view d3 version` on 2026-03-27
- Scrollama v3.2.0 -- verified current, already in codebase
- `.planning/research/interactive-science-viz.md` -- comprehensive D3 patterns, force layout, error bars, pipeline animation
- `.planning/research/proof-visualization.md` -- proof dependency visualization patterns, leanblueprint color system
- `dashboard/src/html/shell.js` -- actual codebase analysis of NODES structure, updateNarrativeGraphic integration point, Scrollama setup, CDN loading pattern
- `dashboard/src/styles/data.js` -- narrative CSS classes, responsive breakpoints
- `dashboard/src/styles/theme.js` -- all CSS custom property definitions (colors, status, phases)
- `dashboard/src/lib/bundled-data.js` -- BUNDLED_DATA structure with value/uncertainty fields

### Secondary (MEDIUM confidence)
- `.planning/research/interactive-science-viz.md` Section 2 -- D3 force simulation parameters (charge, link distance values are recommendations, need tuning)
- D3 v7 API changes (removal of `d3.event`) -- verified in D3 docs

### Tertiary (LOW confidence)
- Optimal node count threshold (15 nodes) for small subgraphs -- based on visual density estimation, needs empirical testing

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- D3.js v7 from CDN is the only viable option given Worker architecture and requirements
- Architecture: HIGH -- integration points are precisely identified in existing codebase; the updateNarrativeGraphic function is the single modification point
- Pitfalls: HIGH -- all pitfalls identified from actual codebase patterns (SPA re-render, CDN loading, container sizing, data filtering)

**Research date:** 2026-03-27
**Valid until:** 2026-04-27 (D3 v7 is stable; Scrollama 3.x is stable; dashboard architecture is unlikely to change)
