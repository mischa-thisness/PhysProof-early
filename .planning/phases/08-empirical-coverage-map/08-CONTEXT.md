# Phase 8: Empirical Coverage Map - Context

**Gathered:** 2026-04-04
**Status:** Ready for planning

<domain>
## Phase Boundary

Render the Empirical Coverage Map section — a mini force-directed graph of 150 physics nodes colored by grounding status, with click-to-highlight paths from axiom to experiment. Shows which physics claims are empirically validated and which are ungrounded.

</domain>

<decisions>
## Implementation Decisions

### Node Visualization
- **D-01:** Mini force-directed graph using D3's forceSimulation — like the main dashboard graph but filtered to show empirical connections. 150 nodes colored by grounding status: green (directly validated), amber (transitively grounded), grey (ungrounded).
- **D-02:** Graph rendered as SVG within the coverage map section container. Constrained to section width, responsive.

### Path Tracing
- **D-03:** Click a grounded node → the axiom-to-experiment path highlights IN the graph. Nodes along the path glow while others dim. Shows the connection in context.
- **D-04:** For directly validated nodes, paths are pre-computed in paradigm-data.json (per Phase 1 D-10). For transitively grounded nodes, client-side BFS traces through the edges array.
- **D-05:** Click an ungrounded node → tooltip shows what would be needed to ground it (per EMP-04).

### Claude's Discretion
- Force simulation parameters (charge, link distance, center force)
- Node size (uniform or proportional to declaration count)
- Path highlight animation (instant vs. sequential glow)
- Ungrounded node tooltip content
- Mobile behavior (touch interactions, zoom)

</decisions>

<canonical_refs>
## Canonical References

### Dashboard Code
- `dashboard/src/html/shell.js` — main graph view uses D3 forceSimulation (search for `d3.forceSimulation` for the pattern)
- `dashboard/src/styles/paradigm.js` — paradigm CSS

### Data Source
- `.paradigm-data.json` — `nodes[]` (150 entries with id, status, grounding, edges), `empirical_coverage` section (coverage_pct, direct_count, transitive_count), pre-computed `paths[]` for directly validated nodes
- `scripts/extract-paradigm-data.py` — `extract_coverage()` and `build_nodes_array()` functions

### Prior Decisions
- `.planning/phases/01-data-extraction-pipeline/01-CONTEXT.md` — D-08 (three-tier grounding), D-10 (hybrid paths)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- D3 forceSimulation in main graph view — exact pattern to follow (smaller scale)
- `buildContentSection()` — section container
- Event delegation pattern from Phase 4-7

### Established Patterns
- D3 is already loaded via CDN (7.9.0)
- SVG rendering for graphs is the established pattern
- Existing graph view has node click → detail panel

### Integration Points
- `renderParadigmContent(data)` — add coverage map section call
- Coverage Map section placeholder in skeleton

</code_context>

<specifics>
## Specific Ideas

- The graph should visually show the "empirical frontier" — the boundary between grounded and ungrounded physics
- Green nodes clustered near validation files, grey nodes at the periphery — the force layout should naturally separate them
- The coverage percentage (25.3%) should be shown prominently above the graph

</specifics>

<deferred>
## Deferred Ideas

None

</deferred>

---

*Phase: 08-empirical-coverage-map*
*Context gathered: 2026-04-04*
