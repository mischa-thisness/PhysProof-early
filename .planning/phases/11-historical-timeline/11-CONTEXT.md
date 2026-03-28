# Phase 11: Historical Timeline - Context

**Gathered:** 2026-03-27 | **Mode:** Auto

<domain>
## Phase Boundary
Horizontal timeline showing when theorems were proved vs experiments confirmed them. Decades-early predictions highlighted. PhysProof formalization dates overlaid.
</domain>

<decisions>
## Implementation Decisions
- **D-01:** D3.js horizontal timeline (reuse Phase 7 CDN). Theorem dates = blue markers, experiment dates = green markers, PhysProof dates = purple markers.
- **D-02:** Highlight predictions that came decades before confirmation (e.g., Dirac 1928 → positron 1932, Bell 1964 → Aspect 1982).
- **D-03:** PhysProof formalization dates overlaid with distinct marker style.
- **D-04:** Timeline data hardcoded (historical dates are static, not API-fetched).

### Claude's Discretion
- Timeline layout (horizontal scroll vs zoom)
- Marker shapes and sizes
- Tooltip content on hover
- Mobile behavior
</decisions>

<canonical_refs>
- `dashboard/src/html/shell.js` — D3 CDN, narrative claims, NODES
- `.planning/research/interactive-science-viz.md` — Timeline patterns
</canonical_refs>

<deferred>None</deferred>
