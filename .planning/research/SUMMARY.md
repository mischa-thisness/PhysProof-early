# Research Summary: Paradigm Page Stack

**Domain:** Interactive data-driven explanatory page within a Cloudflare Worker dashboard
**Researched:** 2026-04-03
**Overall confidence:** HIGH

## Executive Summary

The paradigm page at `physproof.thisness.us/paradigm` requires zero new libraries. The existing dashboard stack -- D3 7.9.0, Scrollama 3.2.0, DOMPurify 3.2.4, KaTeX 0.16.21, all loaded from CDN -- provides everything needed for the page's four interactive sections (trust hierarchy, empirical coverage map, validation results, axiom health dashboard) plus its scrollytelling narrative.

The strongest finding is that the codebase already contains battle-tested patterns for every visualization type the paradigm page needs. The graph view uses D3 force simulations. The data view uses Scrollama for scrollytelling narratives, D3 for timelines and error bars, and HTML string construction for tabular data. The paper view uses KaTeX for math rendering. The paradigm page combines these existing patterns -- it does not require anything new.

Observable Plot was the most tempting addition and was explicitly rejected. It adds ~90KB for a higher-level chart API that the page does not need (the visualizations are bespoke -- treemaps, contagion DAGs, coverage maps -- not standard charts). Its recommended CDN pattern uses ESM imports, which conflicts with the dashboard's traditional `<script defer>` loading. Every existing visualization uses D3 directly, and mixing two APIs creates cognitive overhead.

The primary technical risks are: (1) shell.js reaching 12-14K lines as the paradigm view adds ~2-4K lines of rendering logic, (2) KV read latency if data is spread across multiple keys instead of pre-computed into a single `paradigm-data` key, and (3) the sorry-db at 1.4MB being too large to ship to the client -- requiring a pre-computed summary (~50-80KB) for the paradigm page.

## Key Findings

**Stack:** D3 7.9.0 + Scrollama 3.2.0 + vanilla JS. No new dependencies. D3's `d3-hierarchy` (treemap), `d3-force` (graphs), `d3-shape` (arc gauges) modules are already in the loaded CDN bundle.

**Architecture:** Single `paradigm-data` KV key populated by a Python extraction script during `make end`. One `/api/paradigm` Worker endpoint. Client renders from pre-computed JSON.

**Critical pitfall:** Never ship the full sorry-db to the client (1.4MB). Pre-compute a paradigm-specific summary (~50-80KB) containing only the fields needed for visualization.

## Implications for Roadmap

Based on research, suggested phase structure:

1. **Data Pipeline** - Extract paradigm data from codebase, push to KV
   - Addresses: Trust hierarchy counts, validation results, axiom health scores, coverage analysis
   - Avoids: Having to redesign the data format after building the UI
   - Key script: `scripts/extract-paradigm-data.py`

2. **Worker Integration + Page Skeleton** - Route, API endpoint, skeleton UI, navigation
   - Addresses: Navigation integration, loading states, basic page structure
   - Avoids: Building complex visualizations before the data pipeline works
   - Key files: `index.js` (route), `routes.js` (API), `shell.js` (renderParadigmView), `styles/paradigm.js`

3. **Core Sections** - Trust hierarchy, validation results panel, narrative thread
   - Addresses: The most informative sections (table stakes)
   - Avoids: Starting with the hardest visualizations (contagion DAGs, coverage maps)
   - Uses: D3 treemap for trust hierarchy, plain HTML for validation table, Scrollama for narrative

4. **Interactive Enrichment** - Drill-down, axiom health gauges, coverage paths
   - Addresses: Differentiator features that make the page genuinely novel
   - Avoids: Premature optimization of interactions before the data is validated
   - Uses: D3 arc for gauges, D3 force for contagion graph, event delegation for drill-down

**Phase ordering rationale:**
- Phase 1 before 2: the Worker integration needs data to serve. Building the pipeline first means Phase 2 can be tested immediately.
- Phase 2 before 3: the page skeleton and navigation must exist before sections can be rendered into it.
- Phase 3 before 4: core sections deliver a complete page. Interactive features enrich what exists.
- Phase 3 includes narrative because data panels without narrative explanation are meaningless to outsiders.

**Research flags for phases:**
- Phase 1: May need research on parsing `Validation/*.lean` files for structured metadata
- Phase 2: Standard patterns, unlikely to need research (just following existing view registration pattern)
- Phase 3: D3 treemap is a well-documented pattern. No research needed.
- Phase 4: Contagion graph visualization may need research on DAG layout algorithms (D3's force layout may not be ideal for directed acyclic graphs with clear hierarchy)

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | All libraries verified by reading actual CDN URLs in shell.js. No new dependencies needed. |
| Features | HIGH | Feature set derived from PROJECT.md requirements + existing dashboard patterns. |
| Architecture | HIGH | Single KV key + single API endpoint + pre-computed data. Matches existing dashboard architecture exactly. |
| Pitfalls | HIGH | Bundle size, shell.js monolith size, and KV data shape are the real risks, all measurable. |

## Gaps to Address

- Exact format for structured metadata in `Validation/*.lean` files (structured comment blocks vs. @dashboard YAML)
- Whether the paradigm extraction script should be Python (like most scripts) or a Lean metaprogram (for type-safe access to sorry-db data)
- DAG layout algorithm for contagion chain visualization (D3 force layout works but produces non-hierarchical results; `d3.tree` or `d3.cluster` may be better)
- How to handle the `paradigm` view in the mobile tab bar (currently 4 tabs: graph, live, journals, data -- adding a 5th may require redesign)

## Sources

- [D3.js v7.9.0 releases](https://github.com/d3/d3/releases)
- [D3 hierarchy module](https://d3js.org/d3-hierarchy)
- [Observable Plot Getting Started](https://observablehq.com/plot/getting-started)
- [Observable Plot CDN](https://www.jsdelivr.com/package/npm/@observablehq/plot)
- [Scrollama GitHub](https://github.com/russellsamora/scrollama)
- [DOMPurify releases](https://github.com/cure53/DOMPurify/releases)
- [KaTeX npm](https://www.npmjs.com/package/katex)
- [Cloudflare KV docs](https://developers.cloudflare.com/kv/)
- [Cloudflare Workers limits](https://developers.cloudflare.com/workers/platform/limits/)
- [Cloudflare Workers Best Practices (2026)](https://developers.cloudflare.com/workers/best-practices/workers-best-practices/)
- Dashboard source files: `shell.js` (10,063 lines), `index.js` (192 lines), `routes.js`, `esbuild.config.mjs`, `package.json`, `wrangler.toml` -- all directly read

---

*Research summary: 2026-04-03*
