# Phase 10: Contradiction Detector - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning
**Mode:** Auto-generated (autonomous)

<domain>
## Phase Boundary

"What if this measurement violated the bound?" — show cascading theorem failures via D3.js BFS ripple animation through the dependency graph. User can interactively adjust measurement values with a slider and see what breaks. Ends with human-impact summary.

</domain>

<decisions>
## Implementation Decisions

- **D-01:** "What if?" button on each claim card launches the contradiction detector for that claim.
- **D-02:** D3.js dependency graph (reuse Phase 7 subgraph infrastructure) shows theorems lighting up in BFS order with 100-200ms delay between hops.
- **D-03:** Human-impact summary at end of cascade: "the mass of your body depends on this gap existing" for mass gap, similar for other claims.
- **D-04:** Interactive slider lets users hypothetically adjust a measurement value. Cascade updates in real time as they drag.
- **D-05:** Cascade data derived from sorry-db NODES array (blocks/blockedBy fields) — same data as Phase 7 subgraphs.

### Claude's Discretion
- Slider range and default values
- Cascade animation timing (100-200ms per hop as specified)
- Modal vs inline display for the cascade visualization
- Human-impact text for each claim
- How many hops deep to show (cap at reasonable depth)

</decisions>

<canonical_refs>
## Canonical References

- `dashboard/src/html/shell.js` — D3 subgraph infrastructure (Phase 7), NODES array, narrative claims
- `dashboard/src/styles/data.js` — D3 visualization CSS
- `.planning/research/interactive-science-viz.md` — BFS ripple animation pattern

</canonical_refs>

<code_context>
## Existing Code Insights

- Phase 7 D3 infrastructure: renderSubgraph, ensureTooltip, statusColor, getClaimSubgraph
- NODES array has blocks/blockedBy for graph edges
- Scrollama triggers from Phase 6 can activate the detector

</code_context>

<deferred>
## Deferred Ideas
None
</deferred>
