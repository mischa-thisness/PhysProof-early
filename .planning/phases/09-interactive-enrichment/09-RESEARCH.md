# Phase 9: Interactive Enrichment - Research

**Researched:** 2026-04-04
**Domain:** Browser-side interactivity: Scrollama scrollytelling, D3 transition chaining, HTML range input + animated counters
**Confidence:** HIGH

## Summary

Phase 9 adds three flagship interactive features to the paradigm page: (1) a "Place your bets" prediction widget with slider and animated counter reveal before the validation section, (2) a contagion chain explorer with BFS ripple animation on the full 150-node D3 force graph, and (3) a scrollytelling trust hierarchy using Scrollama where pyramid levels solidify from L5 down to L0 as the reader scrolls.

The codebase already has every required library loaded via CDN (Scrollama 3.2.0, D3 7.9.0), established patterns for D3 force graphs (Phase 8 coverage map with BFS path tracing), and working Scrollama integration (Phase 6 narrative claims). The trust pyramid rendering code was built in Phase 4 (commit ada8fc1c) but lost during the Phase 7 shell.js rewrite -- it must be restored from git history and upgraded with Scrollama integration. The contagion explorer can reuse the Phase 8 `initCoverageGraph` pattern but with red-to-downstream BFS ripple instead of green path highlighting.

**Primary recommendation:** Restore the Phase 4 trust pyramid code from commit `dcd16b36`, then layer Scrollama on top. Build the prediction widget as a new section inserted before `#validation-results`. Build the contagion explorer as a separate D3 force graph in the axiom health section, reusing the coverage graph's established `forceSimulation` + adjacency + BFS pattern.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Slider from 0 to 51 (total experiments). "How many pass?" Submit locks guess in sessionStorage, then animated counter reveals actual count. Delta shown.
- **D-02:** Appears BEFORE the validation results section. Guess, then scroll down to see the answer. Maximum tension.
- **D-03:** sessionStorage for persistence (no backend needed). If already guessed, show the result directly.
- **D-04:** Ripple from source -- click a sorry'd def -> source pulses red -> poison ripples outward through edges one hop at a time -> downstream nodes turn red sequentially. Shows the cascade.
- **D-05:** Full 150-node graph with contagion overlay. Click ANY sorry'd node to see its downstream impact. More complete than just top-5 sources.
- **D-06:** Reuse D3 force graph from Phase 8 coverage map pattern but with different coloring (contagion = red ripple overlay on the existing graph).
- **D-07:** Peel from top -- full pyramid visible but translucent. As you scroll, each level solidifies from L5 (top) down to L0 (bottom). Reveals the foundation depth.
- **D-08:** Uses Scrollama 3.2.0 (already loaded via CDN) for scroll-triggered transitions.
- **D-09:** Mobile (< 768px): simplified scrollytelling -- keep scroll triggers but use opacity-only transitions (no position changes). Reduces motion sickness risk.
- **D-10:** Replaces the static Phase 4 pyramid with the scrollytelling version. Phase 4's pyramid JS is the base; this phase adds Scrollama integration.

### Claude's Discretion
- Slider styling and animation easing
- Ripple timing (ms per hop)
- Scrollama offset configuration
- Whether contagion explorer reuses Phase 8's SVG or creates a new one
- Reveal animation (counter spin vs. fade vs. slide)

### Deferred Ideas (OUT OF SCOPE)
None
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| EMP-05 | "Place your bets" prediction widget -- reader guesses how many of N predictions pass before validation results are revealed | Slider styling patterns, sessionStorage API, requestAnimationFrame counter animation, insertion point before `#validation-results` |
| HEALTH-03 | Contagion chain explorer -- click a sorry'd definition and watch the "poison" spread through an animated mini dependency graph | D3 transition chaining with per-element delay for BFS ripple, adjacency list from `blocks/blockedBy` on nodes[], SVG glow filter pattern |
| TRUST-03 | Scrollytelling sticky pyramid that builds layer-by-layer as reader scrolls through each level's narrative explanation | Scrollama 3.2.0 API, restored Phase 4 pyramid code, CSS opacity/transform transitions, mobile reduced-motion fallback |
</phase_requirements>

## Standard Stack

### Core (already loaded)
| Library | Version | Purpose | Already in CDN |
|---------|---------|---------|----------------|
| Scrollama | 3.2.0 | Scroll-triggered transitions via IntersectionObserver | Yes (line 39 of shell.js) |
| D3 | 7.9.0 | Force graph, transitions, SVG manipulation | Yes (line 40 of shell.js) |
| DOMPurify | 3.2.4 | HTML sanitization | Yes (line 38 of shell.js) |

### Supporting (browser-native, no library needed)
| API | Purpose | When to Use |
|-----|---------|-------------|
| `sessionStorage` | Persist prediction guess across page navigation | Prediction widget state |
| `requestAnimationFrame` | Smooth animated counter (0 -> actual count) | Counter reveal animation |
| `CSS custom properties` | Existing `--trust-*` color system | All three features |
| `prefers-reduced-motion` | Reduce/disable animations for accessibility | All three features (already checked in existing Scrollama code) |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| sessionStorage | localStorage | sessionStorage is correct -- guess should reset per browser session, not persist forever |
| requestAnimationFrame counter | CSS counter-increment animation | rAF gives finer control over easing and intermediate display values |
| Separate contagion SVG | Overlay on coverage graph | Separate SVG is cleaner -- coverage graph has different node coloring semantics and click handlers that would conflict. Discretion area: recommend separate. |

**Installation:** None required. All libraries already loaded via CDN.

## Architecture Patterns

### Current renderParadigmContent Layout (line 7317-7332)
```
paradigm-view (grid: 2fr 3fr)
  paradigm-narrative (sticky left column)
  paradigm-data-panels (right column, flex column)
    Validation Results (#validation-results) <-- prediction widget goes BEFORE this
    Trust Hierarchy (#trust-hierarchy)        <-- scrollytelling replaces placeholder
    Empirical Coverage (#empirical-coverage)
    Axiom Health (#axiom-health)              <-- contagion explorer added inside
    [duplicate sections from legacy -- need cleanup]
```

### Pattern 1: Prediction Widget Insertion
**What:** New `buildContentSection` call inserted BEFORE the validation results section in `renderParadigmContent`.
**When to use:** D-02 requires it appears before validation results for maximum tension.
**Implementation:**
```javascript
// In renderParadigmContent, data-panels order becomes:
+ buildPredictionWidget(data)              // NEW: EMP-05
+ buildContentSection('Validation Results', ...)  // existing
+ buildContentSection('Trust Hierarchy', ...)     // upgraded: TRUST-03
+ buildContentSection('Empirical Coverage', ...)  // existing
+ buildContentSection('Axiom Health', ...)        // upgraded: HEALTH-03
```

### Pattern 2: Trust Pyramid Restoration + Scrollama Upgrade
**What:** Restore 328 lines of trust hierarchy JS from commit `dcd16b36` (renderTrustHierarchy, buildPyramidLevel, openTrustPanel, closeTrustPanel, etc.), then wrap the pyramid levels in Scrollama step containers.
**When to use:** D-10 explicitly says Phase 4's pyramid JS is the base.
**Critical finding:** The trust hierarchy code was built in Phase 4 (ada8fc1c), restored in Phase 6 (dcd16b36), but **lost during the Phase 7 rewrite** (3b3148bc). Currently `renderParadigmContent` shows a placeholder string `'Loaded -- Phase 6 renders trust pyramid here'`. The code must be extracted from `git show dcd16b36:dashboard/src/html/shell.js` lines 6554-6890.

**Scrollama integration approach:**
```javascript
// Each pyramid level becomes a Scrollama step
// Pyramid starts fully translucent, each level solidifies on scroll
var scroller = scrollama();
scroller.setup({
  step: '.trust-pyramid-level',
  offset: 0.6  // fire slightly past center
}).onStepEnter(function(response) {
  response.element.style.opacity = '1';
  response.element.style.filter = 'none';
});
```

### Pattern 3: Contagion BFS Ripple (reusing coverage graph pattern)
**What:** Clone the `initCoverageGraph` pattern (lines 6981-7207) but with contagion coloring: nodes start at their trust color, clicked sorry'd node pulses red, then poison ripples outward through `blocks` edges with staggered delay.
**When to use:** HEALTH-03 requires animated dependency traversal.
**Key difference from coverage graph:** Coverage uses static BFS path highlighting (all nodes glow at once). Contagion uses **sequential ripple** (each hop animates after a delay).

```javascript
// Sequential ripple via D3 transition chaining with per-hop delay
function rippleContagion(startId, adjForward, node, link) {
  var visited = {};
  var queue = [{id: startId, depth: 0}];
  visited[startId] = true;
  var hops = [];  // [{id, depth}, ...]

  // BFS to collect all reachable nodes with depth
  while (queue.length > 0) {
    var current = queue.shift();
    hops.push(current);
    var neighbors = adjForward[current.id] || [];
    for (var i = 0; i < neighbors.length; i++) {
      if (!visited[neighbors[i]]) {
        visited[neighbors[i]] = true;
        queue.push({id: neighbors[i], depth: current.depth + 1});
      }
    }
  }

  // Animate each depth level with staggered delay
  var msPerHop = 200;  // Claude's discretion
  hops.forEach(function(h) {
    node.filter(function(d) { return d.id === h.id; })
      .transition()
      .delay(h.depth * msPerHop)
      .duration(300)
      .attr('fill', 'var(--trust-poisoned)')
      .attr('r', h.depth === 0 ? 10 : 7);
  });
}
```

### Anti-Patterns to Avoid
- **Do NOT use apostrophe (') in template literal strings.** Use `\\u0027` instead. This is a known project pitfall (feedback_template_literal_escaping.md) -- unescaped apostrophes in shell.js template literals cause blank page regressions.
- **Do NOT use `localStorage` for prediction widget.** sessionStorage is the correct choice per D-03.
- **Do NOT animate position on mobile for scrollytelling.** D-09 requires opacity-only transitions below 768px to prevent motion sickness.
- **Do NOT duplicate the D3 force simulation for contagion on the SAME SVG as the coverage map.** Two force simulations fighting over the same nodes causes layout thrashing. Use a separate SVG container.
- **Do NOT render 587 DOM nodes on page load.** The Phase 4 established lazy rendering for trust pyramid drill-down. Preserve this pattern.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Scroll position detection | Manual scroll event + getBoundingClientRect | Scrollama 3.2.0 (already loaded) | IntersectionObserver is more performant; handles resize automatically in v3 |
| Force-directed graph layout | Manual node positioning | D3 forceSimulation (already loaded, pattern in coverage graph) | Collision, charge, and link forces are complex -- D3 handles them |
| BFS traversal | Custom graph library | Plain JS BFS (pattern in `bfsCoveragePath`, line 7210) | BFS is simple enough; the existing codebase already implements it |
| HTML sanitization | Manual escaping | `esc()` / `escHtml()` helpers (already in codebase) | Consistent with existing code |

**Key insight:** Every building block already exists in the codebase. Phase 9 is an integration and enhancement phase, not a greenfield build.

## Common Pitfalls

### Pitfall 1: Template Literal Apostrophe Escaping
**What goes wrong:** Using `'` (apostrophe) in shell.js template literal strings causes the entire page to go blank.
**Why it happens:** shell.js is a JavaScript template literal. Unescaped `'` characters break the string boundary.
**How to avoid:** Always use `\\u0027` for apostrophes in shell.js. The codebase already does this consistently (e.g., `Sorry\\u0027d` on line 6692).
**Warning signs:** Blank page after deployment. Dashboard smoke test fails.

### Pitfall 2: Lost Trust Hierarchy Code
**What goes wrong:** The trust pyramid functions (renderTrustHierarchy, buildPyramidLevel, openTrustPanel, etc.) do not exist in current shell.js. Building scrollytelling on top of a non-existent pyramid will fail.
**Why it happens:** Phase 7 (commit 3b3148bc) did a full rewrite of shell.js that lost the 328 lines of trust hierarchy code restored in Phase 6 (commit dcd16b36).
**How to avoid:** Extract the trust hierarchy code from `git show dcd16b36:dashboard/src/html/shell.js` (lines 6554-6890) and re-integrate it BEFORE adding Scrollama. Verify the pyramid renders before adding scroll triggers.
**Warning signs:** `renderParadigmContent` still contains the placeholder string `'Loaded -- Phase 6 renders trust pyramid here'`.

### Pitfall 3: Duplicate Data Panel Sections
**What goes wrong:** `renderParadigmContent` (lines 7325-7336) currently has DUPLICATE sections: two "Empirical Coverage" and two "Axiom Health" entries. One set has real renderers; the other has placeholder text.
**Why it happens:** Phases 7 and 8 each added their section but didn't remove the placeholder version.
**How to avoid:** Clean up `renderParadigmContent` to have exactly one of each section in the correct order. The correct sections are:
  - Validation Results: `renderValidationResults(data)` (real)
  - Trust Hierarchy: needs restoration (currently placeholder)
  - Empirical Coverage: `renderCoverageMap(data)` (real, with `initCoverageGraph` post-render)
  - Axiom Health: `renderAxiomHealth(data)` (real)

### Pitfall 4: D3 Force Simulation Cleanup on SPA Re-render
**What goes wrong:** If the user navigates away from the paradigm page and back, old D3 force simulations keep running in the background, consuming CPU and causing ghost node updates.
**Why it happens:** D3 force simulations run indefinitely unless stopped.
**How to avoid:** Use the existing `narrativeSimulations` array (line 8954) to track all force simulations. Push the contagion graph simulation into this array. The existing `initScrollama()` cleanup (line 8963) already stops all simulations on re-render.
**Warning signs:** Increasing CPU usage on page navigation; nodes "jumping" on revisit.

### Pitfall 5: Prediction Widget Total Count Mismatch
**What goes wrong:** The slider max is hardcoded to 51 but the actual experiment count is computed dynamically from `data.validation_results`.
**Why it happens:** The total experiment count is a sum of all `experiment_count` fields across validation files (computed in `buildValidationHero`, line 6309-6314). It may change as validations are added.
**How to avoid:** Compute `totalExperiments` from data at render time and set the slider max dynamically. Store the actual count alongside the guess in sessionStorage so the reveal works correctly even if experiments are added between sessions.

### Pitfall 6: Scrollama Firing Before Pyramid DOM Exists
**What goes wrong:** Scrollama setup with `.trust-pyramid-level` selector finds zero elements because the pyramid hasn't been rendered yet.
**Why it happens:** `initScrollama()` is called before `renderTrustHierarchy` populates the DOM, or the pyramid is inside a collapsed section.
**How to avoid:** Call Scrollama setup AFTER the trust hierarchy section is rendered and visible. Add a guard: `if (typeof scrollama !== 'function') return;` (already exists in initScrollama pattern, line 8967).

### Pitfall 7: Contagion BFS Uses Wrong Adjacency Direction
**What goes wrong:** Ripple animates upstream (toward dependencies) instead of downstream (toward poisoned theorems).
**Why it happens:** `blocks` and `blockedBy` are asymmetric. `blocks[A] = [B, C]` means A blocks B and C (forward). For contagion ripple, we need to follow `blocks` (forward direction: from sorry'd source to poisoned consumers).
**How to avoid:** Build `adjForward` from `blocks` arrays on each node. The coverage graph already builds both `adjForward` and `adjReverse` (lines 7017-7024) -- use the same pattern.

## Code Examples

Verified patterns from existing codebase:

### Existing Scrollama Setup (Phase 6 narrative, line 8958)
```javascript
// Source: dashboard/src/html/shell.js:8958-9005
function initScrollama() {
  narrativeScrollers.forEach(function(s) { s.destroy(); });
  narrativeScrollers = [];
  narrativeSimulations.forEach(function(sim) { sim.stop(); });
  narrativeSimulations = [];
  if (typeof scrollama !== 'function') return;

  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  document.querySelectorAll('.narrative-claim').forEach(function(claimEl) {
    claimEl.classList.add('scrollama-initialized');
    var scroller = scrollama();
    scroller
      .setup({
        step: claimEl.querySelectorAll('.narrative-step'),
        offset: 0.5,
        progress: false
      })
      .onStepEnter(function(response) {
        claimEl.querySelectorAll('.narrative-step').forEach(function(s) {
          s.classList.remove('is-active');
        });
        response.element.classList.add('is-active');
        var stage = response.element.getAttribute('data-stage');
        updateNarrativeGraphic(claimEl, stage);
      });
    narrativeScrollers.push(scroller);
  });
}
```

### Existing D3 Force Graph Pattern (Phase 8 coverage, line 6981)
```javascript
// Source: dashboard/src/html/shell.js:6981-7139
function initCoverageGraph(containerEl, data) {
  // Shallow-copy nodes to avoid D3 mutation
  var simNodes = data.nodes.map(function(n) { return { id: n.id, ... }; });
  var simLinks = (ec.edges || []).map(function(e) { return { source: e.from, target: e.to }; });

  // Build adjacency lists
  var adjForward = {};
  var adjReverse = {};
  (ec.edges || []).forEach(function(e) {
    if (!adjForward[e.from]) adjForward[e.from] = [];
    adjForward[e.from].push(e.to);
    if (!adjReverse[e.to]) adjReverse[e.to] = [];
    adjReverse[e.to].push(e.from);
  });

  // SVG + force simulation + glow filter
  var svg = d3.select(containerEl).append('svg')...;
  var simulation = d3.forceSimulation(simNodes)
    .force('link', d3.forceLink(simLinks).id(function(d) { return d.id; }).distance(45))
    .force('charge', d3.forceManyBody().strength(-80))
    .force('center', d3.forceCenter(w / 2, h / 2))
    .force('collide', d3.forceCollide(14));

  // Reduced motion: compute layout synchronously
  if (reducedMotion) {
    for (var i = 0; i < 200; i++) simulation.tick();
    simulation.stop();
    tickUpdate();
  }
}
```

### Existing BFS + Path Highlight Pattern (line 7210)
```javascript
// Source: dashboard/src/html/shell.js:7210-7277
function bfsCoveragePath(startId, targetSet, adj) {
  var visited = {};
  var parent = {};
  var queue = [startId];
  visited[startId] = true;
  while (queue.length > 0) {
    var current = queue.shift();
    if (current !== startId && targetSet[current]) {
      var path = [];
      var c = current;
      while (c) { path.push(c); c = parent[c]; }
      return path.reverse();
    }
    var neighbors = adj[current] || [];
    for (var i = 0; i < neighbors.length; i++) {
      if (!visited[neighbors[i]]) {
        visited[neighbors[i]] = true;
        parent[neighbors[i]] = current;
        queue.push(neighbors[i]);
      }
    }
  }
  return null;
}
```

### Existing Apostrophe Escaping Pattern
```javascript
// Source: dashboard/src/html/shell.js:6692
desc: 'Sorry\\u0027d definitions whose values silently poison downstream theorems'
// NEVER use: desc: "Sorry'd definitions..."  <-- causes blank page
```

### Animated Counter via requestAnimationFrame
```javascript
// Recommended pattern (browser-native)
function animateCounter(el, target, durationMs) {
  var start = null;
  var current = 0;
  function step(timestamp) {
    if (!start) start = timestamp;
    var progress = Math.min((timestamp - start) / durationMs, 1);
    current = Math.round(progress * target);
    el.textContent = current;
    if (progress < 1) requestAnimationFrame(step);
  }
  requestAnimationFrame(step);
}
```

### Scrollama API for Trust Pyramid
```javascript
// Scrollama 3.2.0 setup for trust hierarchy
// Source: Scrollama README (https://github.com/russellsamora/scrollama)
var scroller = scrollama();
scroller.setup({
  step: '.trust-pyramid-level',  // each pyramid level is a step
  offset: 0.6,                   // trigger slightly past midpoint
  progress: false,               // only need enter/exit, not continuous
  once: false                    // allow re-triggering on scroll up
}).onStepEnter(function(response) {
  // response: { element, index, direction }
  // direction: 'up' or 'down'
  response.element.classList.add('trust-level-active');
}).onStepExit(function(response) {
  if (response.direction === 'up') {
    response.element.classList.remove('trust-level-active');
  }
});
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Static pyramid (Phase 4) | Lost in Phase 7 rewrite | 2026-04-03 | Must restore from git before upgrading |
| Placeholder trust hierarchy | renderTrustHierarchy with data | Phase 4/6 | 328 lines of working code available in git history |
| Coverage map instant highlight | BFS path tracing with glow | Phase 8 | Pattern directly reusable for contagion ripple |
| narrative scrollama (Phase 6) | Working Scrollama 3.2.0 | 2026-04-03 | Pattern directly reusable for trust pyramid |

**Deprecated/outdated:**
- The `buildContentSection` in `renderParadigmContent` has duplicate Empirical Coverage and Axiom Health sections (lines 7327-7331). The duplicates with placeholder text should be removed.

## Open Questions

1. **Contagion edge data completeness**
   - What we know: `data.nodes[]` has `blocks` and `blockedBy` arrays on each node (150 nodes). The `axiom_health.top_contagion_sources` has the top 5 sources with `downstream_poisoned` counts.
   - What's unclear: Whether `blocks/blockedBy` arrays on nodes capture ALL contagion edges or only sorry-db dependency edges. The contagion-db (`contagion_chains`) may have additional edges not in sorry-db's `blocks` fields.
   - Recommendation: Use `data.nodes[].blocks` for forward adjacency (these ARE the dependency edges). If richer contagion data is needed, the extraction script could be extended to include contagion chains in paradigm-data.json. For v1, `blocks` edges are sufficient.

2. **Prediction widget slider max**
   - What we know: CONTEXT says 0-51. The actual count is computed dynamically from `validation_results` at render time.
   - What's unclear: Will the count always be 51? It could change as validation files are added.
   - Recommendation: Compute max dynamically from data. Use 51 as a fallback default if data is unavailable.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer (headless Chrome) |
| Config file | `tests/package.json` |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js` (single test file) |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| EMP-05 | Prediction widget renders slider, submit locks, counter animates | smoke | `node tests/dashboard-smoke.js` | Yes (extends existing) |
| HEALTH-03 | Contagion graph renders, click triggers ripple animation | smoke | `node tests/dashboard-smoke.js` | Yes (extends existing) |
| TRUST-03 | Trust pyramid renders with Scrollama scroll triggers | smoke | `node tests/dashboard-smoke.js` | Yes (extends existing) |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js`
- **Per wave merge:** `node tests/dashboard-smoke.js` + visual inspection of screenshot
- **Phase gate:** Smoke test green + all three features visually verified in screenshot

### Wave 0 Gaps
- None -- existing test infrastructure (Puppeteer smoke test) covers all phase requirements. The smoke test verifies page is not blank and key selectors exist. Feature-specific assertions (slider exists, contagion graph SVG exists, pyramid levels exist) should be added within each task.

## Project Constraints (from CLAUDE.md)

- **Template literal escaping:** In shell.js, use `\\u0027` not `\\'` for apostrophes (causes blank page).
- **SVG safety:** Never overwrite hand-crafted SVG files with auto-generated ones.
- **Dashboard smoke test:** Run `node tests/dashboard-smoke.js` before AND after every dashboard edit.
- **CSS precision:** When user provides exact CSS properties, apply them precisely.
- **Build validation:** Run smoke test and show output before marking any task complete.

## Sources

### Primary (HIGH confidence)
- `dashboard/src/html/shell.js` -- existing Scrollama pattern (lines 8958-9005), D3 force graph (lines 6981-7207), BFS (lines 7210-7236), renderParadigmContent (lines 7289-7388)
- `dashboard/src/styles/paradigm.js` -- existing trust pyramid CSS (section P, lines 556-719), coverage map CSS (section R, lines 915-974)
- `git show dcd16b36:dashboard/src/html/shell.js` -- lost trust hierarchy code (lines 6554-6890) that must be restored
- [Scrollama GitHub README](https://github.com/russellsamora/scrollama/blob/main/README.md) -- API reference: setup options, callback signatures, methods
- [D3 Transition Timing](https://d3js.org/d3-transition/timing) -- delay(), duration(), ease(), per-element staggering

### Secondary (MEDIUM confidence)
- [CSS-Tricks Range Input Styling](https://css-tricks.com/styling-cross-browser-compatible-range-inputs-css/) -- cross-browser pseudo-elements for range input
- [Smashing Magazine Range Input](https://www.smashingmagazine.com/2021/12/create-custom-range-input-consistent-browsers/) -- appearance reset, track/thumb styling
- [D3 Transition Control Flow](https://d3js.org/d3-transition/control-flow) -- chaining transitions with .transition().transition()

### Tertiary (LOW confidence)
- None

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all libraries already loaded and used in codebase
- Architecture: HIGH -- all three features follow established patterns in existing code
- Pitfalls: HIGH -- identified from direct code inspection and git history analysis

**Research date:** 2026-04-04
**Valid until:** 2026-05-04 (stable -- browser APIs and existing codebase patterns)
