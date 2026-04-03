# Feature Landscape: Paradigm Page

**Domain:** Interactive data-driven explanatory page within a Cloudflare Worker dashboard
**Researched:** 2026-04-03

## Table Stakes

Features users expect on a data-driven explanatory page. Missing = page feels incomplete.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Trust hierarchy with real counts | The page's premise is "the page IS the evidence" -- must show actual declaration counts per level | Medium | D3 treemap or nested rects. Data from `.sorry-db` + Lean source analysis. |
| Validation results with pass/fail | Visitors need to see that experiments match formal proofs | Low | HTML table with conditional styling. Data from `Validation/*.lean` files. |
| Responsive layout | Mobile visitors exist; dashboard already responsive | Low | Follow existing `@media` patterns from `styles/base.js` |
| Match dashboard aesthetic | Visual coherence across views | Low | Use existing CSS custom properties (`var(--green)`, `var(--bg2)`, etc.) |
| Navigation integration | Must be reachable from nav bar and bottom tab bar | Low | Add to SPA route list, nav items, `pathMap`, `VIEW_TITLES` |
| Loading state / skeleton UI | KV fetch takes 50-200ms; blank page during load is unacceptable | Low | Show structure with placeholder bars, swap in data. Same pattern as graph view. |
| Narrative thread | Without story, data is a wall of numbers | Medium | Scrollama-driven narrative woven through data sections. Six traditions table. |
| Accessible | Screen readers, keyboard navigation, reduced-motion respect | Low | `role`, `aria-label`, `prefers-reduced-motion` checks. Existing patterns throughout. |

## Differentiators

Features that make this page genuinely novel. Not expected, but create engagement.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Click-to-drill trust levels | Shows individual declarations at each trust level -- not just counts | Medium | Lazy-load detail data. Render as expandable list. |
| Contagion chain visualization | Shows which sorry'd definitions poison which milestone theorems | High | D3 directed graph. Data from `.contagion-db`. Most visually dramatic feature. |
| Empirical coverage paths | Click an axiom, see the chain from definition to experimental validation (or "UNGROUNDED") | High | Traces `TestablePrediction` -> `Measurement` -> experiment. Novel -- no other project has this. |
| Live sorry counts in trust hierarchy | Numbers update every session via `push-dashboard.sh` | Low | Already synced. Just read from `paradigm` KV key. |
| Axiom health gauges | Arc/donut charts showing per-module axiom health (contagion-free %, sorry-free %) | Medium | D3 `d3.arc()`. Visually compelling, summarizes 21-dimension integrity. |
| Deep-link to Lean source | Click any declaration to open the Lean file modal (existing feature) | Low | Reuse `openLeanFile(filePath)` already in shell.js. |
| Six traditions table with live evidence | Each tradition (Popper, van Fraassen, etc.) linked to a specific PhysProof mechanism with live data | Medium | Not just a static table -- each row links to the data that proves PhysProof implements that tradition. |
| Smooth section transitions | Sections fade in as user scrolls, sticky graphics update | Medium | Scrollama + CSS transitions. Already proven in data view. |

## Anti-Features

Features to explicitly NOT build for this page.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| Real-time WebSocket updates | KV data updates per-session (every few hours), not per-second. WebSocket adds server complexity for no user value. | Polling on page load is sufficient. Add a "last synced" timestamp. |
| Editable data | The page shows computed truth from the codebase. Editing breaks the "page IS evidence" principle. | Read-only. Data changes by running the pipeline. |
| 3D visualizations | WebGL/Three.js adds massive weight, accessibility problems, and mobile perf issues. The data is inherently 2D (hierarchies, graphs, tables). | 2D SVG with D3. |
| PDF export | The page is interactive; a PDF loses the drill-down. | Link to the codebase (GitHub) for archival purposes. |
| User accounts / saved state | Zero authentication infrastructure. The page is public and stateless. | Use URL hash params for deep-linking to specific sections/levels. |
| Animated page transitions | The dashboard uses instant view switches (`navigateTo` swaps innerHTML). Adding route transitions is a major architectural change. | Instant switch, same as other views. Animations within the page only. |
| Observable Plot charts | Adds a new dependency for standard chart types the page does not need. See STACK.md. | D3 for bespoke visualizations. Plain HTML for tabular data. |
| Search within paradigm page | The page has ~4 sections, not hundreds of items. Search is unnecessary. | Clear section nav with anchor links (same as data view's `data-section-nav`). |

## Feature Dependencies

```
Navigation integration -> (enables) All other features
  (must route to /paradigm before anything renders)

Data pipeline script -> Trust hierarchy visualization
Data pipeline script -> Empirical coverage map
Data pipeline script -> Validation results panel
Data pipeline script -> Axiom health dashboard

Trust hierarchy visualization -> Click-to-drill trust levels
  (drill-down needs the hierarchy to exist first)

Empirical coverage map -> Coverage path click-through
  (paths need the map to exist first)

Narrative thread -> Six traditions table with live evidence
  (traditions table is embedded in the narrative)

Scrollama narrative -> Smooth section transitions
  (transitions are driven by Scrollama step events)
```

## MVP Recommendation

**Phase 1 (ship first):**
1. Navigation integration (gate for everything else)
2. Data pipeline script (gate for all data-driven features)
3. Trust hierarchy visualization with real counts
4. Validation results panel with pass/fail
5. Narrative thread (six traditions table, paradigm explanation)
6. Loading skeleton

**Phase 2 (enrich):**
7. Click-to-drill trust levels
8. Axiom health gauges
9. Scrollama-driven transitions
10. Deep-link to Lean source

**Phase 3 (differentiate):**
11. Contagion chain visualization
12. Empirical coverage paths with click-through

**Rationale:** Phase 1 delivers a complete, informative page. Phase 2 makes it interactive. Phase 3 adds the genuinely novel features that require the most complex data pipelines.

**Defer:** Contagion visualization is the hardest feature (directed graph with edge routing, multiple poison chains). It needs the most data pipeline work AND the most complex D3 code. Build it after the simpler visualizations prove the pattern works.

## Sources

- Dashboard source: `shell.js` lines 6550-6650 (renderDataView pattern), 7640-7685 (Scrollama pattern), 7793-7850 (D3 force simulation pattern)
- Dashboard source: `index.js` line 166 (SPA route list)
- Project context: `.planning/PROJECT.md` (requirements)
- [D3 hierarchy docs](https://d3js.org/d3-hierarchy) -- treemap, partition layouts
- [Scrollama GitHub](https://github.com/russellsamora/scrollama) -- IntersectionObserver scrollytelling

---

*Feature analysis: 2026-04-03*
