# Interactive Scientific Visualization & Educational UX Research

**Domain:** Interactive science communication for a formal physics verification dashboard
**Researched:** 2026-03-26
**Overall confidence:** HIGH (grounded in established exemplar analysis + current D3/web standards)

---

## 1. Science Communication Exemplars: What Makes Complex Science Accessible

### Tier 1: The Gold Standard

**Nicky Case (ncase.me)** -- The single best reference for interactive science pedagogy on the web. Case documented 8 design patterns for "explorable explanations" that directly apply to PhysProof:

1. **Do & Show & Tell**: Combine text (abstract concepts), graphs (relationships), animations (temporal progression), and interactives (processes/systems). Never rely on interactivity alone.
2. **Interest Curves**: Hook with minimal prerequisites, build complexity gradually, conclude with applications.
3. **Author-guided & Player-driven**: "A sailboat can sail anywhere, but still follows the wind and the river." Guide exploration through implicit structure while permitting user agency.
4. **Start Small, Build Big**: Decompose complex systems into isolated mechanics taught sequentially before combining.
5. **Place Your Bets**: Ask users to make predictions before revealing answers. The NYT "You Draw It" pattern -- users draw expected data, then see actual results.
6. **Content Gating**: Withhold information to motivate self-discovery. Don't dump everything at once.
7. **See, Model, Apply**: Let learners generate their own data, recognize patterns, then apply knowledge.
8. **Sandbox Mode**: Provide open-ended simulations with minimal guidance after teaching fundamentals.

**Recommendation for PhysProof:** Use patterns 1-4 and 5 heavily. The "Place Your Bets" pattern is a perfect fit for the contradiction detector ("What if this measurement were different?"). The data page should guide a narrative journey (patterns 2-3) while allowing drill-down (pattern 7).

**Distill.pub** -- Though defunct since 2021, Distill established the standard for interactive academic articles. Their key contribution, documented in "Communicating with Interactive Articles" (2020), identified five core affordances:

1. **Connecting People and Data**: Unit visualizations using individual glyphs (not abstract bars) help readers connect to reality.
2. **Making Systems Playful**: Interactive sandboxes for parameter exploration without technical overhead.
3. **Prompting Self-Reflection**: Prediction prompts and low-stakes quizzes activate self-explanation.
4. **Personalizing Reading**: Content adapting to reader context.
5. **Reducing Cognitive Load**: Details-on-demand is the dominant pattern -- tooltips, expandable sections, hover-based revelations.

**Critical insight from Distill:** "Not everything requires interactivity." Static visualizations with good annotation often outperform poorly-designed interactions. Use interactivity only where it genuinely aids understanding -- not as decoration.

**3Blue1Brown (Grant Sanderson)** -- Not directly web-based (Manim generates video), but the pedagogical principles are essential:

- **Concrete before abstract**: Put specific examples before general frameworks.
- **Visual intuition first, rigor second**: Build understanding through geometry before notation.
- **Definitions should be endpoints, not starting points**: Motivate why a definition exists before stating it.
- **Manim-Web exists**: A JavaScript port of Manim enables building 3Blue1Brown-style animations for the web. Could be used for proof-to-data animations but adds significant complexity.

**Recommendation:** Don't use Manim-Web. The overhead is too high for a Cloudflare Worker. Instead, adopt Grant Sanderson's *pedagogical principles* with simpler SVG/D3 animations.

### Tier 2: Domain-Specific Exemplars

**CERN Open Data Portal** -- CERN provides interactive histogram analysers, event display visualizations (Phoenix -- browser-based 3D event displays), and Jupyter-based analysis tools. Key UX insight: they built for multiple audiences simultaneously (high school students, university professors, professional physicists) using layered depth -- same data, different entry points.

**Quanta Magazine** -- Their "Unraveling of Space-Time" series (designed with HLabs) is the best example of long-form interactive scientific storytelling. Key techniques:
- Rich scrollytelling with sticky visualizations
- 3D embeds via Sketchfab (lightweight -- comparable to a JPG in size)
- Multiple artists for visual variety
- Cross-linked multi-article series with shared visual language

**The Pudding (pudding.cool)** -- The reference implementation for scrollytelling. Their process documentation is invaluable:
- Use D3.js + Svelte for visual essays
- Scrollama.js (5KB, zero dependencies) for scroll triggers
- Don't use CSS `vh` units for scroll-triggered content (mobile browser navbars change viewport height)
- Use `window.innerHeight` in JS calculated on load/resize instead
- Be "highly explicit about the state of visuals at each step in code"

**NASA Eyes on Asteroids** -- Deliberately chose interaction patterns millions know from video games. Key insight: leverage existing mental models (drag to rotate, scroll to zoom, click for details) rather than inventing novel interactions.

### Key UX Patterns That Make Science Accessible

| Pattern | What It Does | When to Use | PhysProof Application |
|---------|-------------|-------------|----------------------|
| Scrollytelling | Narrative unfolds on scroll | Linear stories, progressive reveal | Claim narrative journey |
| Details-on-demand | Hover/click reveals depth | Dense data, multiple audiences | Dataset explorer |
| Place Your Bets | User predicts, then sees reality | Surprising data, misconceptions | Contradiction detector |
| Annotation + Highlight | Connect visual to explanation | Math notation, formulas | Lean proof display |
| Animated State Transition | Smooth morphing between states | Before/after, cause/effect | Proof-to-data flow |
| Content Gating | Reveal complexity gradually | Multi-layered topics | Audience-aware depth |

---

## 2. D3.js Patterns for Physics Data

### Force-Directed Graphs for Theorem Dependencies

The existing PhysProof graph view already uses a force-directed layout. For the data page, a smaller, focused dependency subgraph would show how a specific claim connects to its proof chain.

**Implementation pattern:**
```javascript
const simulation = d3.forceSimulation(nodes)
  .force("link", d3.forceLink(links).id(d => d.id).distance(80))
  .force("charge", d3.forceManyBody().strength(-200))
  .force("center", d3.forceCenter(width / 2, height / 2))
  .force("collision", d3.forceCollide().radius(30));
```

**Performance guidance (2025 benchmarks):**
- SVG: performant up to ~1,000 nodes at 60fps
- Canvas: performant up to ~10,000 nodes at 60fps
- WebGL: 100K+ nodes

**Recommendation for PhysProof:** SVG is the right choice. The data page won't show more than 50-100 nodes per subgraph. SVG gives us individual element selection, ARIA labeling, and CSS styling -- all critical for accessibility and the existing dark theme.

### Timeline Visualizations (Prediction to Confirmation)

**Best library:** Build custom with D3 scales and axes. Avoid pre-built timeline libraries (d3-milestones, d3-timeline) -- they're opinionated about layout and hard to customize for a prediction-vs-confirmation dual-track design.

**Recommended pattern -- dual-track timeline:**
```
1928  Dirac equation predicts antimatter  -----> [theory track]
                                                    |
1932  Anderson discovers positron         -----> [experiment track]
                                                    |
                                            [connection line with delay annotation: "4 years"]
```

Use D3 `scaleTime` for the x-axis, two y-tracks (theory/experiment), and animated connection lines that draw between prediction and confirmation events.

### Uncertainty Visualization

**Error bars are not enough.** Scientific audiences expect them, but general audiences don't understand them. Use a layered approach:

1. **For physicists:** Standard error bars with numerical values. Use D3 line + area for confidence bands.
2. **For general audience:** "Gradient clouds" -- horizontal bars shaded by probability density. More intuitive than abstract error bars.
3. **For both:** Violin plots for distributions with many measurements.

**D3 pattern for confidence intervals:**
```javascript
// Area generator for confidence band
const area = d3.area()
  .x(d => xScale(d.x))
  .y0(d => yScale(d.lower))
  .y1(d => yScale(d.upper))
  .curve(d3.curveMonotoneX);
```

**Recommendation:** Use error bars with a toggle to show/hide the full distribution. Default to a clean "value +/- uncertainty" display with an expand icon for the full distribution view. This serves all three audiences.

### Animated Transitions Between States

D3's transition system is the right tool. Key patterns:

- **Enter/Update/Exit**: Use D3's data join for adding/removing/updating elements.
- **Interpolation**: D3 provides built-in interpolators for numbers, colors, paths, and transforms.
- **Staggered delays**: `transition.delay((d, i) => i * 50)` creates a cascade effect.
- **Duration**: 300-500ms for micro-interactions, 800-1200ms for major state transitions.

```javascript
selection.transition()
  .duration(750)
  .ease(d3.easeCubicInOut)
  .attr("transform", d => `translate(${x(d)}, ${y(d)})`)
  .style("opacity", 1);
```

---

## 3. Contradiction/Cascade Visualization

This is the most novel feature of the PhysProof data page and the one with the least prior art to draw from. Here is a synthesis of techniques from multiple domains.

### The Core Concept

"If measurement X violated bound Y, here's what collapses." This is a **failure cascade visualization** -- showing how a hypothetical violation propagates through a dependency graph.

### Recommended Approach: Progressive Graph Coloring

Based on research in cascading failure visualization (Nature Communications Physics, 2025):

1. **Initial state:** All nodes in the dependency graph are green/neutral.
2. **User triggers violation:** Click a measurement or drag a slider to hypothetically change a value.
3. **Propagation wave:** Nodes turn red in topological order, with animated ripples spreading from the violated node.
4. **Color coding:**
   - Green: Unaffected
   - Amber: Indirectly threatened (depends on something that depends on the violation)
   - Red: Directly invalidated
   - Blue: The trigger node
5. **Timing:** Use staggered delays (100-200ms per hop) to create a visible domino/ripple effect.

### Visual Metaphor: The Domino Chain

Rather than showing everything at once, animate the cascade step by step:

```
[Bell theorem CHSH bound: S <= 2sqrt(2)]
     |
     v  (200ms delay)
[Quantum mechanics: Born rule consistency]
     |
     v  (400ms delay)
[47 theorems in PhysProof that depend on QM foundations]
     |
     v  (600ms delay)
[Mass of your body: 99% from QCD binding energy]
```

Each step reveals a card or node with a brief explanation of WHY it breaks.

### Implementation Architecture

```javascript
function triggerCascade(violatedNodeId) {
  const graph = buildDependencyGraph(nodes, edges);
  const affected = bfs(graph, violatedNodeId); // breadth-first propagation

  affected.forEach((node, depth) => {
    d3.select(`#node-${node.id}`)
      .transition()
      .delay(depth * 150)
      .duration(400)
      .style("fill", depthToColor(depth))
      .style("stroke", "#ff4444")
      .style("stroke-width", 2);
  });

  // Show summary card
  showCascadeSummary(affected.length, getHumanImpact(affected));
}
```

### The "What Breaks" Panel

Below the graph, show a human-readable summary:

> "If the CHSH bound were violated at S = 2.9 (above Tsirelson's 2.83), it would invalidate:
> - The Born rule (probability interpretation of quantum mechanics)
> - Bell's theorem (no local hidden variables)
> - 47 theorems in PhysProof's formal proof chain
> - Ultimately: the mass of your body (99% from QCD binding energy, which requires quantum mechanics)"

This is the "whoa" moment. The cascade from abstract math to "the mass of your body" is the emotional payload.

### Prior Art Worth Studying

- **Tom Sawyer Software dependency graph visualization** -- commercial tool for impact analysis in dependency graphs
- **REM (Ripple Effect of Metrics)** -- academic tool that visualizes how risky dependencies propagate through hierarchical layouts
- **Power grid cascade visualizations** -- color-coded progression where edges far from the trigger are brighter

---

## 4. Proof-to-Data Animation: The Visual Flow

### The Right Visual Metaphor: A Pipeline

The proof-to-data flow is a pipeline with four stages. The visual metaphor should be a **horizontal or vertical flow diagram** where data transforms as it moves between stages.

```
[Formal Theorem]  -->  [Numerical Prediction]  -->  [Experimental Measurement]  -->  [Verdict]
     (Lean4)              (Computation)               (Real world)               (Match?)
```

### Animation Sequence (800ms per stage, 3.2s total)

**Stage 1 -- The Theorem (0-800ms):**
- Lean4 source code appears with syntax highlighting
- Key type signature pulses/highlights
- A "badge" slides in: "Proved in Lean4" or "Contains sorry"

**Stage 2 -- The Prediction (800-1600ms):**
- The theorem "condenses" into a numerical bound
- Numbers emerge from the code, animated: e.g., `S <= 2*sqrt(2)` transforms into `S <= 2.828...`
- Uncertainty range appears as an expanding band

**Stage 3 -- The Measurement (1600-2400ms):**
- A data point appears, positioned against the prediction band
- The data point has error bars that animate outward
- Source annotation appears: "Delft 2015, S = 2.42 +/- 0.09"

**Stage 4 -- The Verdict (2400-3200ms):**
- If consistent: green glow expands from the data point, checkmark appears
- If inconsistent (hypothetical): red flash, exclamation mark, cascade trigger
- Summary text: "Measurement consistent with formal bound (97.3% confidence)"

### Implementation Approach

Use a **stepper** pattern rather than a continuous animation. Each stage is a discrete state. The animation between states uses D3 transitions.

```javascript
const stages = ['theorem', 'prediction', 'measurement', 'verdict'];
let currentStage = 0;

function advanceStage() {
  if (currentStage >= stages.length) return;

  const stage = stages[currentStage];

  // Exit previous stage elements
  d3.selectAll(`.stage-${stages[currentStage - 1]}`)
    .transition().duration(300).style("opacity", 0.4);

  // Enter current stage
  d3.selectAll(`.stage-${stage}`)
    .transition().duration(600).style("opacity", 1)
    .attr("transform", "translate(0, 0)");

  currentStage++;
}
```

### Auto-Play vs Manual

**Recommendation:** Default to auto-play on first visit (the animation tells the story). Show a "replay" button and step-through controls for subsequent interactions. Scrollytelling is the ideal trigger -- as the user scrolls past the claim section, the animation plays.

### Alternative: Scrollytelling-Triggered Flow

Using Scrollama.js (5KB, no dependencies), trigger each stage as the user scrolls:

```javascript
scrollama()
  .setup({ step: '.proof-flow-step', offset: 0.5, progress: true })
  .onStepEnter(response => advanceToStage(response.index))
  .onStepProgress(response => updateStageProgress(response.index, response.progress));
```

This is the **recommended approach** for the narrative journey. The flow diagram sticks to the viewport (position: sticky) while explanatory text scrolls past, triggering each animation stage.

---

## 5. Cloudflare Worker Constraints

### Architecture Reality

The PhysProof dashboard is a Cloudflare Worker that serves HTML/JS as a string template. All rendering is client-side. The Worker's role is:
1. Serve the HTML shell with inlined CSS and JS
2. Serve API responses from KV store
3. No server-side rendering, no bundler output

### D3.js from CDN: Fully Viable

**Yes, D3.js can and should be loaded from CDN.** Two approaches:

**Option A -- Full D3 via CDN (recommended for simplicity):**
```html
<script src="https://cdn.jsdelivr.net/npm/d3@7/dist/d3.min.js"></script>
```
- Full bundle: ~280KB minified, ~85KB gzipped
- One request, fully cached by browser and CDN edge
- Available on jsDelivr, cdnjs, unpkg

**Option B -- Individual modules via ESM CDN (recommended for minimal size):**
```html
<script type="module">
import { forceSimulation, forceLink, forceManyBody } from "https://cdn.jsdelivr.net/npm/d3-force@3/+esm";
import { scaleLinear, scaleTime } from "https://cdn.jsdelivr.net/npm/d3-scale@4/+esm";
import { select, selectAll } from "https://cdn.jsdelivr.net/npm/d3-selection@3/+esm";
import { transition } from "https://cdn.jsdelivr.net/npm/d3-transition@3/+esm";
</script>
```
- Individual modules: d3-force (~15KB), d3-scale (~20KB), d3-selection (~10KB), d3-transition (~8KB), d3-shape (~15KB), d3-axis (~5KB), d3-interpolate (~10KB)
- Total for needed modules: ~80-100KB minified, ~25-35KB gzipped
- Tree-shaking at the module level

**Recommendation:** Use Option A (full bundle from CDN) for initial development. The 85KB gzipped overhead is negligible -- it's cached after first load and served from edge. Switching to individual modules is an optimization that can be done later if needed.

### Worker Size Constraints

- Free plan: 3 MiB per Worker
- Paid plan: 10 MiB per Worker
- D3 is loaded from CDN, not bundled into the Worker. No impact on Worker size.
- The current PhysProof Worker bundles all view code as string templates. Adding D3-dependent code as inline JS in the HTML template is fine -- the additional JS strings add maybe 20-30KB to the Worker bundle.

### Scrollama.js from CDN

```html
<script src="https://cdn.jsdelivr.net/npm/scrollama@3.2.0/build/scrollama.min.js"></script>
```
- 5KB minified, ~2KB gzipped
- Zero dependencies
- Uses IntersectionObserver (built into all modern browsers)

### Performance Considerations

1. **First paint:** The Worker serves HTML immediately. D3 + Scrollama load asynchronously from CDN. Use CSS-only animations for the initial hero section so content is visible before JS loads.
2. **Parse time:** D3.js parses in <100ms on modern hardware. The 1-second global scope execution limit for Workers is irrelevant since D3 runs client-side.
3. **KV latency:** Physics data fetched from KV has ~10ms latency at edge. Pre-fetch datasets in the initial HTML or a single API call.
4. **Mobile:** Force-directed graph simulations can be CPU-intensive on mobile. Cap the number of nodes or skip animation on mobile. Use `matchMedia('(max-width: 768px)')` to detect.

### CDN Strategy

Load order in the HTML template:
```html
<!-- Critical: inline CSS in <style> for instant rendering -->
<!-- Deferred: D3 from CDN -->
<script defer src="https://cdn.jsdelivr.net/npm/d3@7/dist/d3.min.js"></script>
<!-- Deferred: Scrollama from CDN -->
<script defer src="https://cdn.jsdelivr.net/npm/scrollama@3.2.0/build/scrollama.min.js"></script>
<!-- Inline: Application JS (renders after D3 loads) -->
<script>
  window.addEventListener('DOMContentLoaded', function() { /* init */ });
</script>
```

---

## 6. Accessibility

### The Challenge

Rich scientific visualizations are inherently visual. Making them accessible requires deliberate architectural choices, not afterthoughts.

### Layered Accessibility Strategy

**Layer 1: Semantic HTML Foundation**
- Every visualization section has a descriptive `<h2>` or `<h3>` heading
- Data tables exist as fallbacks (hidden visually, available to screen readers)
- All content follows logical reading order in DOM

**Layer 2: ARIA for Interactive Elements**
```html
<svg role="img" aria-labelledby="chart-title chart-desc">
  <title id="chart-title">Bell Test CHSH Measurements</title>
  <desc id="chart-desc">
    Scatter plot showing 5 Bell test measurements from 2015-2018.
    All measurements fall below the Tsirelson bound of 2.83,
    confirming quantum mechanics.
  </desc>
  <g role="list" aria-label="Data points">
    <circle role="listitem" tabindex="0"
            aria-label="Delft 2015: S = 2.42 plus or minus 0.09" />
    <circle role="listitem" tabindex="0"
            aria-label="Vienna 2015: S = 2.36 plus or minus 0.11" />
  </g>
</svg>
```

**Layer 3: Keyboard Navigation**
- `Tab` to enter chart, `Arrow keys` to move between data points
- `Enter` or `Space` to expand details
- `Escape` to exit chart focus
- Visible focus indicators with sufficient contrast (not just color change)

**Layer 4: Data Table Fallback**
For every visualization, include a `<table>` with `aria-describedby` linking to the chart:
```html
<table class="sr-only" aria-label="Bell test measurements data">
  <caption>CHSH inequality measurements from loophole-free Bell tests</caption>
  <thead>
    <tr><th>Experiment</th><th>Year</th><th>S value</th><th>Uncertainty</th><th>Consistent?</th></tr>
  </thead>
  <tbody>
    <tr><td>Delft (Hensen et al.)</td><td>2015</td><td>2.42</td><td>+/- 0.09</td><td>Yes</td></tr>
    ...
  </tbody>
</table>
```

**Layer 5: Reduced Motion**
```css
@media (prefers-reduced-motion: reduce) {
  .animated-flow, .cascade-ripple, .proof-step-transition {
    animation: none !important;
    transition-duration: 0.01ms !important;
  }
  /* Show final state immediately instead of animating */
  .proof-flow-step { opacity: 1 !important; }
}
```

**Layer 6: Color Independence**
- Never use color alone to convey information
- Add patterns, shapes, or labels alongside color coding
- Status indicators: green checkmark (not just green), red X (not just red), amber warning triangle
- Test with a color blindness simulator (Sim Daltonism, Chrome DevTools)

### Specific Patterns for PhysProof

| Component | Accessibility Pattern |
|-----------|----------------------|
| Force graph | `role="img"` with detailed `<desc>`, plus data table fallback. Not keyboard-navigable (too complex). |
| Cascade animation | `aria-live="polite"` region announces cascade steps. Reduced motion shows final state. |
| Timeline | `role="list"` with `role="listitem"` for events. Arrow key navigation. |
| Error bars | Numeric values in `aria-label` on each data point. |
| Proof flow | Step indicators with `aria-current="step"`. Progress announced via `aria-live`. |
| Contradiction slider | `role="slider"` with `aria-valuemin`, `aria-valuemax`, `aria-valuenow`, `aria-valuetext`. |

### MIT CSAIL Research on Screen Reader Experiences (2023)

Key finding: hierarchical tree structures with multiple navigation modes significantly outperform flat data tables for screen reader users exploring complex data. Nine of thirteen participants engaged in "constant hypothesis testing" -- building mental models incrementally.

**Recommendation:** For the dependency graph specifically, provide a tree-structured text description that screen reader users can navigate hierarchically:

```
Claim: Bell nonlocality (CHSH S <= 2.83)
  Theorem: BellTheorem.lean (sorry-free)
    Depends on: Inner product space axioms (proved)
    Depends on: Tensor product construction (proved)
  Prediction: S <= 2*sqrt(2) = 2.828...
  Experiments:
    Delft 2015: S = 2.42 +/- 0.09 (CONSISTENT)
    Vienna 2015: S = 2.36 +/- 0.11 (CONSISTENT)
```

---

## 7. Recommended Technical Stack

### Core Libraries (all from CDN)

| Library | Version | Size (gzipped) | Purpose |
|---------|---------|----------------|---------|
| D3.js | 7.x | ~85KB | Scales, axes, transitions, force layout, shapes |
| Scrollama | 3.2.0 | ~2KB | Scroll-triggered animations |

**Total additional JS payload: ~87KB gzipped, fully cached after first visit.**

### Do Not Use

| Library | Reason |
|---------|--------|
| Manim-Web | Too heavy, complex API, better suited for video generation |
| Chart.js | Opinionated chart types, doesn't support the custom visualizations needed |
| Highcharts | Commercial license, too heavy |
| Three.js | 3D is not needed; adds ~150KB for no benefit |
| React/Vue/Svelte | Already have vanilla JS architecture; adding a framework would require rewriting the Worker |
| GSAP | Powerful but 25KB additional for animations D3 transitions can handle |

### Architecture Pattern

```
Cloudflare Worker (server-side)
  |
  +--> Serves HTML shell with inline CSS + deferred JS
  |
  +--> /api/data endpoint returns physics datasets from KV
  |
  +--> /api/sorry-db endpoint returns proof status

Client-side (browser)
  |
  +--> D3.js (from CDN, cached)
  +--> Scrollama (from CDN, cached)
  +--> Application JS (inline in HTML template)
        |
        +--> Narrative scrollytelling engine
        +--> Proof-to-data animation stepper
        +--> Cascade/contradiction visualizer
        +--> Dataset explorer with drill-down
        +--> Timeline renderer
        +--> Accessibility layer (ARIA, keyboard, data tables)
```

---

## 8. Design Recommendations Summary

### For the Narrative Journey (Default Mode)

1. **Hero section:** Static (CSS-only), loads instantly. Title, subtitle, summary cards.
2. **Scrollytelling claims:** Each claim (Bell nonlocality, mass gap, Bekenstein bound, spectral theory) gets a scrollytelling section with sticky visualization + scrolling text.
3. **Proof-to-data animation:** Triggered on scroll for each claim. Four-stage pipeline animation.
4. **Contradiction detector:** Interactive slider/button at the end of each claim section. "What if this measurement were different?"
5. **Historical timeline:** After all claims, a full timeline showing when theorems were proved vs when experiments confirmed them.
6. **Mass gap connection:** The punchline section, already implemented. Enhance with animation.

### For the Explorer (Drill-Down Mode)

1. **Dataset tables:** Expandable sections for each dataset (already implemented). Enhance with sorting, filtering.
2. **Proof chain viewer:** Click a claim to see its full dependency chain as a focused force graph.
3. **Live API refresh:** Already implemented. Add visual feedback (loading spinners, diff highlighting for updated values).
4. **Lean source viewer:** Show the actual theorem statement with syntax highlighting. Link to GitHub.

### For the Contradiction Detector (The "Whoa" Moment)

1. **Trigger:** Slider or "What if?" button on any measurement.
2. **Animation:** Progressive graph coloring cascade (see Section 3).
3. **Human impact summary:** "If X, then: [list of consequences ending with something visceral]."
4. **Reset:** Clear button to restore normal state.

### Visual Language

- **Consistent color palette:** Inherit from existing theme (`--green`, `--purple`, `--cyan`, `--amber`, `--red`).
- **Typography:** Use existing monospace font for code/data, proportional for narrative text.
- **Motion:** 300ms for micro-interactions, 750ms for stage transitions, 150ms stagger for cascades.
- **Dark mode first:** Already the default. Ensure all visualizations work in both themes.

---

## Sources

### Science Communication & Design Patterns
- [Nicky Case: Explorable Explanations Design Patterns](https://blog.ncase.me/explorable-explanations/)
- [Nicky Case: 4 More Design Patterns](https://blog.ncase.me/explorable-explanations-4-more-design-patterns/)
- [Distill.pub: Communicating with Interactive Articles](https://distill.pub/2020/communicating-with-interactive-articles/)
- [3Blue1Brown / Manim](https://github.com/3b1b/manim)
- [Quanta Magazine: Unraveling Space-Time](https://www.simonsfoundation.org/2024/09/25/quanta-magazine-unravels-space-and-time-in-ambitious-new-series/)
- [The Pudding: How to Implement Scrollytelling](https://pudding.cool/process/how-to-implement-scrollytelling/)
- [The Pudding: Responsive Scrollytelling](https://pudding.cool/process/responsive-scrollytelling/)

### D3.js & Visualization Libraries
- [D3.js Getting Started](https://d3js.org/getting-started)
- [D3 Force Module](https://d3js.org/d3-force)
- [D3 Graph Gallery: Confidence Intervals](https://d3-graph-gallery.com/graph/line_confidence_interval.html)
- [D3 Uncertainty Visualization](https://www.velir.com/ideas/2013/07/11/visualizing-data-uncertainty-an-experiment-with-d3js)
- [D3 Bundle Size (Bundlephobia)](https://bundlephobia.com/package/d3)
- [Scrollama.js](https://github.com/russellsamora/scrollama)
- [SVG vs Canvas Performance (2025)](https://vciba.springeropen.com/articles/10.1186/s42492-025-00193-y)

### Cascade/Failure Visualization
- [Graph Coloring for Cascading Failure (Nature, 2025)](https://www.nature.com/articles/s42005-025-02089-y)
- [Tom Sawyer: Dependency Graph Visualization](https://blog.tomsawyer.com/dependency-graph-visualization)
- [REM: Visualizing Ripple Effect on Dependencies](https://ieeexplore.ieee.org/abstract/document/9240500/)

### CERN & Physics Data
- [CERN Open Data Portal](https://opendata.cern.ch/)
- [ATLAS Open Data](https://opendata.atlas.cern/)
- [Phoenix Event Display](https://cerncourier.com/a/event-displays-in-motion/)

### Accessibility
- [MIT CSAIL: Rich Screen Reader Experiences for Data Visualization](https://vis.csail.mit.edu/pubs/rich-screen-reader-vis-experiences/)
- [A11Y Collective: Accessible Data Visualizations Checklist](https://www.a11y-collective.com/blog/accessible-charts/)
- [TPGI: ARIA for SVG Accessibility](https://www.tpgi.com/using-aria-enhance-svg-accessibility/)
- [MDN: prefers-reduced-motion](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion)
- [Accessible SVG Charts](https://accessibility-test.org/blog/compliance/creating-accessible-svg-charts-and-infographics/)
- [Data.europa: Accessible SVG and ARIA](https://data.europa.eu/apps/data-visualisation-guide/accessible-svg-and-aria)

### Cloudflare Workers
- [Cloudflare Workers Limits](https://developers.cloudflare.com/workers/platform/limits/)
- [Cloudflare Workers SPA Routing](https://developers.cloudflare.com/workers/static-assets/routing/single-page-application/)
- [Cloudflare Workers KV Docs](https://developers.cloudflare.com/kv/)

### Animation Techniques
- [CSS FLIP Technique (CSS-Tricks)](https://css-tricks.com/animating-layouts-with-the-flip-technique/)
- [D3 Transitions (Mike Bostock)](https://bost.ocks.org/mike/transition/)
- [D3 Transition Module](https://github.com/d3/d3-transition)
