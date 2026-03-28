# Phase 7: Core Scientific Visualizations - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning
**Mode:** Auto-generated (autonomous smart discuss)

<domain>
## Phase Boundary

Add three interactive D3.js visualizations to the narrative journey: (1) force-directed theorem dependency subgraphs within each claim card, (2) animated 4-stage proof-to-data pipeline (Theorem → Prediction → Measurement → Verdict), and (3) uncertainty error bars on measurement data points. All visualizations are interactive (hover, click) and integrate with the Scrollama-driven narrative from Phase 6.

</domain>

<decisions>
## Implementation Decisions

### D3.js Integration
- **D-01:** D3.js v7 loaded from CDN (~85KB gzipped). No npm bundling — consistent with Worker architecture.
- **D-02:** SVG rendering (not Canvas) — sufficient for the data page scale (under 100 nodes per subgraph) and supports CSS styling + interaction.

### Theorem Dependency Subgraphs
- **D-03:** Each claim card embeds a small force-directed graph showing the theorems that support it. Nodes = theorems, edges = dependencies. Node color = proof status (proved/sorry/planned).
- **D-04:** Graph data sourced from the existing sorry-db dependency graph or hardcoded per claim. Interactive: hover shows theorem name + status, click links to Lean source.

### Proof-to-Data Pipeline Animation
- **D-05:** 4-stage horizontal pipeline: Theorem → Prediction → Measurement → Verdict. Each stage lights up in sequence (600-800ms per stage) when the user scrolls to the proof-to-data section.
- **D-06:** Animation triggered by Scrollama step enter, not autoplay. Respects prefers-reduced-motion.

### Uncertainty Error Bars
- **D-07:** Measurement data points rendered as SVG circles with vertical error bars showing the uncertainty interval. Central value = circle, ± uncertainty = bar endpoints.
- **D-08:** Error bars are interactive — hover shows exact value ± uncertainty text.

### Claude's Discretion
- D3 force simulation parameters (charge, link distance, collision)
- SVG dimensions and viewport sizing
- Color palette for node status (use existing dashboard theme variables)
- Exact animation timing and easing functions
- Whether to use D3 transitions or CSS animations for the pipeline
- Mobile responsive behavior for SVG visualizations

</decisions>

<canonical_refs>
## Canonical References

### Phase 6 Output (narrative structure)
- `dashboard/src/html/shell.js` — Narrative claim cards, Scrollama integration, stage structure
- `dashboard/src/styles/data.js` — Narrative CSS classes

### Research
- `.planning/research/interactive-science-viz.md` — D3 patterns, force-directed graphs, animation
- `.planning/research/proof-visualization.md` — Theorem dependency visualization, leanblueprint color system

### Dashboard
- `dashboard/src/index.js` — Worker entry, HTML_HEAD for CDN script tags

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- The main graph view (`/` route) already uses SVG for the sorry-db dependency graph — reuse SVG patterns
- Scrollama step-enter callbacks from Phase 6 can trigger D3 animations
- Dashboard CSS variables define the color palette (proved=green, sorry=amber, planned=gray)
- PHYS_DATASETS has measurement values with uncertainties — use for error bar data

### Integration Points
- D3 SVG containers embed inside narrative claim cards (within the `.narrative-graphic` sticky panel)
- Pipeline animation triggers on Scrollama step 3 (prediction stage)
- Error bars appear on the experiment stage (Scrollama step 4)

</code_context>

<specifics>
## Specific Ideas

- The dependency subgraphs should be small and focused (5-15 nodes per claim, not the full 88-node graph)
- The pipeline animation should feel like "information flowing" from abstract math to concrete reality
- Error bars should make uncertainty VISIBLE — a curious person should understand what ±0.20 means by looking at the bar

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 07-core-scientific-visualizations*
*Context gathered: 2026-03-27 via autonomous smart discuss*
