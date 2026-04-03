# Technology Stack: Paradigm Page

**Project:** PhysProof Paradigm Page (Interactive Data-Driven Visualization)
**Researched:** 2026-04-03
**Context:** New `/paradigm` route within an existing Cloudflare Worker dashboard

## Existing Stack (Constraints)

The paradigm page lives inside an existing Worker. These are fixed:

| Technology | Version | Role | Constraint Level |
|------------|---------|------|-----------------|
| Cloudflare Workers | ES2022 target | Server runtime | HARD -- cannot change |
| Cloudflare KV | current | Data store | HARD -- all data flows through KV |
| esbuild | ^0.25.12 | Bundle step | HARD -- `src/index.js` -> `dist/index.js` |
| D3 | 7.9.0 | Visualization (CDN) | HARD -- already loaded globally via `<script>` tag |
| Scrollama | 3.2.0 | Scrollytelling (CDN) | HARD -- already loaded globally |
| DOMPurify | 3.2.4 | HTML sanitization (CDN) | HARD -- already loaded globally |
| KaTeX | 0.16.21 | Math rendering (CDN) | HARD -- already loaded, needed for equations |
| JetBrains Mono | self-hosted woff2 | Monospace font | HARD -- dashboard identity |
| Vanilla JS | ES2017 compat | Client-side code | HARD -- no module imports in inline `<script>` |

**Confidence: HIGH** -- all verified by reading `dashboard/src/html/shell.js` lines 37-41 and `dashboard/esbuild.config.mjs`.

## Architecture Decision: No New Libraries

**Recommendation: Use D3 7.9.0 + custom SVG/CSS. Do NOT add Observable Plot or any other visualization library.**

Rationale:

1. **D3 is already loaded.** The full `d3.min.js` bundle (~280KB gzipped) is already on every page via CDN. Adding Observable Plot would add ~90KB more for a higher-level API that the codebase does not use anywhere. Every existing visualization (force graphs, timelines, error bars, subgraphs, pipeline animations) uses D3 directly. Mixing two APIs creates cognitive overhead for zero benefit.

2. **Observable Plot requires ESM imports.** The recommended CDN usage is `<script type="module">` with `import * as Plot from "..."`. The existing dashboard uses traditional `<script defer>` tags and exposes globals (`d3`, `scrollama`, `DOMPurify`). Observable Plot's UMD build exists but requires loading D3 separately (already done) AND does not match the dashboard's established pattern. Using it would mean either converting to ESM (breaking change for the entire 10K-line shell.js) or adding a second script tag for a library used on one page.

3. **The existing D3 patterns are battle-tested.** The codebase already has: `d3.forceSimulation` for dependency graphs, `d3.scaleLinear` + `d3.axisBottom` for timelines, `d3.select().append('svg')` for all charts, tooltip hover patterns, and `d3.transition` for animations. The paradigm page needs the same primitives.

4. **The paradigm page's visualizations are bespoke, not charting.** Trust hierarchies, contagion graphs, coverage maps, and axiom health dashboards are not standard chart types. Observable Plot excels at standard statistical charts (histograms, scatter plots, line charts). D3 excels at custom, data-driven SVG -- which is exactly what this page needs.

**Confidence: HIGH** -- verified by reading Observable Plot's Getting Started docs and the existing dashboard code patterns.

## Recommended Stack (Paradigm Page Additions)

### New Client-Side Code (All Inline in shell.js)

| Component | Implementation | Why |
|-----------|---------------|-----|
| Trust hierarchy visualization | D3 `d3.hierarchy` + `d3.treemap` or nested SVG rects | Treemap shows proportional size of each trust level. D3's hierarchy module is already in the d3.min.js bundle. |
| Empirical coverage map | D3 `d3.forceSimulation` with node coloring | Reuses the exact same pattern as the main graph view. Coverage = node color (grounded vs ungrounded). |
| Validation results panel | Pure HTML/CSS with conditional styling | Tabular data. No chart library needed. CSS `var(--green)` / `var(--red)` for pass/fail. |
| Axiom health dashboard | D3 SVG with `d3.arc` for gauges + custom contagion graph | D3 arc generator is in the bundle. Contagion paths render as directed edges. |
| Drill-down interactions | Event delegation on SVG elements | Existing pattern: click node -> render detail panel. Same approach. |
| Progressive data loading | `fetch('/api/paradigm')` with skeleton UI | Same pattern as `/api/state`. KV read on Worker side, JSON response, client renders. |
| Scrollytelling narrative | Scrollama 3.2.0 (already loaded) | Same pattern as the data view's narrative claims. |
| Math equations | KaTeX 0.16.21 (already loaded) | Same pattern as paper view. `renderMathInElement()` after DOM insertion. |

**Confidence: HIGH** -- every component uses a pattern already proven in the codebase.

### New Server-Side Code (Worker Routes)

| Component | Implementation | Why |
|-----------|---------------|-----|
| `/paradigm` route | Add to SPA route list in `index.js` line 166 | Same as `/`, `/live`, `/learn`, `/data` -- returns `buildSpaHtml()` |
| `/api/paradigm` route | New API handler in `api/routes.js` | Returns paradigm-specific KV data (trust hierarchy, coverage, validation results, axiom health) |
| `paradigm` KV key | JSON blob pushed by data pipeline script | Same pattern as `current-state`, `sessions`, `events` |

### New Data Pipeline (Scripts)

| Script | Purpose | Output KV Key |
|--------|---------|---------------|
| `scripts/extract-paradigm-data.py` | Extracts trust hierarchy, coverage, validation, axiom health from Lean source + `.sorry-db` + `.contagion-db` | `paradigm` |
| Integration into `push-dashboard.sh` | Runs extract script and pushes to KV alongside existing data | (updates existing key) |

### New CSS (in `styles/`)

| File | Purpose |
|------|---------|
| `styles/paradigm.js` | Paradigm-specific styles: trust level colors, coverage map layout, validation table, health gauges |

## D3 Modules Used (Already in Bundle)

These are the specific D3 sub-modules the paradigm page will use. All are part of the `d3@7.9.0` CDN bundle already loaded:

| D3 Module | Usage | Existing Precedent |
|-----------|-------|-------------------|
| `d3-hierarchy` | `d3.hierarchy()`, `d3.treemap()` for trust level proportional visualization | New usage, but module is in bundle |
| `d3-force` | `d3.forceSimulation()` for coverage/contagion graphs | Used by data view claim subgraphs (line 7806) |
| `d3-scale` | `d3.scaleLinear()`, `d3.scaleOrdinal()` for axes and coloring | Used by timeline, error bars (lines 7468, 8062) |
| `d3-selection` | `d3.select()`, `.append()`, `.attr()`, `.on()` | Used everywhere |
| `d3-transition` | `.transition().duration()` for hover/drill-down animations | Used by timeline markers (line 7547) |
| `d3-shape` | `d3.arc()` for health gauge arcs | New usage, but module is in bundle |
| `d3-axis` | `d3.axisBottom()` for any linear scales | Used by timeline (line 7473) |
| `d3-color` | Color interpolation for coverage heatmaps | Available in bundle |

**Confidence: HIGH** -- verified d3@7.9.0 includes all of these (they are standard D3 modules bundled into the monolithic distribution).

## Interactive Drill-Down Pattern

The paradigm page needs click-to-explore interactions. Use the existing dashboard pattern:

```
User clicks SVG element
  -> Event listener on parent container (delegation)
    -> Read data-* attribute from clicked element
      -> Render detail panel in a designated div
        -> Animate panel open with CSS transition
```

This is exactly how the graph view works: clicking a node renders `renderDetail(node)` in a side panel. For the paradigm page:

- **Trust level click**: Expand to show declaration list, filterable by level
- **Coverage node click**: Show axiom chain from definition to experiment (or show "UNGROUNDED" path)
- **Validation row click**: Expand to show full measurement details, Lean source link, paper reference
- **Contagion node click**: Show sorry chain with affected downstream declarations

No new interaction library needed. CSS `details`/`summary` for simple expand/collapse. D3 event handlers for SVG interactions.

## Progressive Data Loading from KV

**Pattern: Single initial fetch + lazy detail fetches.**

The paradigm page data has two tiers:

1. **Summary data** (~20KB): Trust level counts, coverage percentage, validation pass/fail summary, top-level health scores. Loaded with initial `fetch('/api/paradigm')`. Renders the full page skeleton with real numbers.

2. **Detail data** (~100-200KB): Full declaration lists per trust level, complete contagion chains, individual validation measurement objects. Loaded on-demand when user drills down into a section.

Implementation:

```
// Initial load (runs on navigateTo('paradigm'))
fetch('/api/paradigm').then(renderParadigmView);

// Detail load (runs on user interaction)
function loadTrustLevelDetail(level) {
  fetch('/api/paradigm/trust/' + level).then(renderTrustDetail);
}
```

Worker side: the `/api/paradigm` route reads from a single `paradigm` KV key (populated by `extract-paradigm-data.py`). Detail routes can either:
- Read the same key and filter server-side (simpler, one KV read)
- Use separate KV keys for each detail level (more granular caching)

**Recommendation: Single KV key, server-side filtering.** The total paradigm data will be well under KV's 25MB value limit. One key means one script to maintain and one cache to invalidate.

**Confidence: HIGH** -- this matches the existing `current-state` pattern exactly.

## What NOT To Use

| Technology | Why Not |
|------------|---------|
| **Observable Plot** | Adds 90KB+ for a higher-level API the page doesn't need. The page's visualizations are bespoke (trust trees, contagion graphs), not standard charts. Would be the only ESM import in a traditional-script codebase. |
| **React / Vue / Svelte** | The dashboard is 10K lines of vanilla JS. Introducing a framework for one page creates a split-brain architecture. The paradigm page's interactivity (click, expand, hover) is trivially handled by event delegation + DOM manipulation. |
| **Chart.js** | Canvas-based. The dashboard is SVG-based (D3). Mixing Canvas charts with SVG visualizations creates visual inconsistency and two rendering paradigms. Also, Chart.js excels at standard charts, not bespoke visualizations. |
| **Plotly.js** | 3.5MB+ bundle. Absurdly heavy for a page served from a Cloudflare Worker. |
| **Vega-Lite** | Declarative grammar over D3. Adds indirection without benefit when you already know D3 and need custom layouts (treemaps with click-to-drill, contagion DAGs). |
| **Canvas API** | SVG is correct for this use case: the paradigm page has <500 visual elements, needs click handlers on individual elements, needs accessible text labels, and needs to match the existing SVG-based graph view. Canvas is for >10K elements or pixel-level control. |
| **Web Components** | Adds complexity (shadow DOM, custom element registration) for components that will only ever be used on this one page. Plain functions (`renderTrustHierarchy(container, data)`) are simpler and match the existing pattern. |
| **Tailwind / CSS framework** | The dashboard has its own CSS custom property system (`var(--green)`, `var(--bg2)`, `var(--text-dim)`, etc.) defined in `styles/theme.js`. Adding Tailwind would conflict with this system and add a build step. |
| **Markdown rendering** | The paradigm page is not a document -- it is a data-driven interactive visualization. Narrative text is authored directly in JS template literals (same as the data view's hero text, claim descriptions, etc.). |

## Version Pins (CDN URLs -- No Changes)

All CDN dependencies are already pinned in `shell.js`. No version changes needed:

```html
<script defer src="https://cdn.jsdelivr.net/npm/dompurify@3.2.4/dist/purify.min.js"></script>
<script defer src="https://cdn.jsdelivr.net/npm/scrollama@3.2.0/build/scrollama.min.js"></script>
<script defer src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js"></script>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css">
```

**Note on currency:** D3 7.9.0 was released March 2024 and is the latest v7 release. There is no v8. Scrollama 3.2.0 is the latest release (stable, uses IntersectionObserver). DOMPurify 3.2.4 is behind the latest (3.3.3) but the update is non-breaking and not security-critical for this milestone. KaTeX 0.16.21 is behind 0.16.44 but the difference is minor rendering fixes.

**Recommendation: Do NOT update CDN versions during this milestone.** The paradigm page should ship on the proven stack. Version bumps are a separate maintenance task.

## Sources

- [D3.js v7.9.0 releases](https://github.com/d3/d3/releases) -- confirmed latest v7, released March 2024
- [D3 hierarchy module docs](https://d3js.org/d3-hierarchy) -- treemap, partition, hierarchy layouts
- [Observable Plot Getting Started](https://observablehq.com/plot/getting-started) -- ESM/UMD CDN patterns
- [Observable Plot CDN on jsDelivr](https://www.jsdelivr.com/package/npm/@observablehq/plot) -- version 0.6.17
- [Scrollama GitHub](https://github.com/russellsamora/scrollama) -- v3.2.0, IntersectionObserver-based
- [DOMPurify releases](https://github.com/cure53/DOMPurify/releases) -- latest is 3.3.3
- [KaTeX npm](https://www.npmjs.com/package/katex) -- latest is 0.16.44
- [Cloudflare KV docs](https://developers.cloudflare.com/kv/) -- pagination, value limits
- [Cloudflare Workers Best Practices](https://developers.cloudflare.com/workers/best-practices/workers-best-practices/) -- 2026 guide
- Dashboard source: `dashboard/src/html/shell.js` (10,063 lines, directly read)
- Dashboard source: `dashboard/src/index.js` (192 lines, directly read)
- Dashboard source: `dashboard/src/api/routes.js` (120+ lines, directly read)
- Dashboard source: `dashboard/esbuild.config.mjs` (directly read)

---

*Stack analysis: 2026-04-03*
