# Phase 12: Mass Gap Pipeline Visualization - Context

**Gathered:** 2026-03-27 | **Mode:** Auto

<domain>
## Phase Boundary
Interactive 7-step lattice QCD to continuum limit pipeline visualization. Each step clickable, expanding to show Lean module, sorry status, and plain-language explanation. Flow animates forward.
</domain>

<decisions>
## Implementation Decisions
- **D-01:** Enhance existing `renderMassGapPipeline()` (already has MASSGAP_PIPELINE data + basic rendering).
- **D-02:** Make each step clickable → expand to show Lean module link, sorry status, data table, validation note.
- **D-03:** Animate flow forward — steps light up sequentially showing information flowing from lattice to continuum.
- **D-04:** Reuse D3 for animation, CSS for expand/collapse.

### Claude's Discretion
- Animation timing and direction
- Expand/collapse animation
- Mobile layout for pipeline steps
</decisions>

<canonical_refs>
- `dashboard/src/html/shell.js` — MASSGAP_PIPELINE, renderMassGapPipeline
</canonical_refs>

<deferred>None</deferred>
