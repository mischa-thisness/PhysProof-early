# Phase 9: Live Computation - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning
**Mode:** Auto-generated (autonomous)

<domain>
## Phase Boundary

Fetch latest PDG values in real time via the Phase 5 data pipeline, compute whether they fall within Lean-proved bounds, and show the result with pass/fail indicators and data provenance timestamps.

</domain>

<decisions>
## Implementation Decisions

- **D-01:** Live validation section in the data view — shows formal bound (from Lean) vs live measurement (from API) side by side with green/red pass/fail indicator.
- **D-02:** Timestamp shows "Last fetched: [date] from [source]" using the meta.source field from the data pipeline.
- **D-03:** Bounds are hardcoded from the Lean proofs (e.g., Tsirelson bound = 2√2, CHSH bound = 2). These are mathematical constants, not dynamic.
- **D-04:** Comparison logic runs client-side: parse measurement value and uncertainty from API response, check if interval falls within bound.

### Claude's Discretion
- Visual layout of the live validation panel
- Which measurements to validate (start with Bell test S values, expand to others)
- How to handle measurements without a formal bound (show "no formal bound" status)
- Animation for the pass/fail indicator

</decisions>

<canonical_refs>
## Canonical References

- `dashboard/src/html/shell.js` — narrative claim cards, data pipeline integration
- `dashboard/src/api/data.js` — /api/data/:dataset endpoints with meta.source
- `PhysProof/Validation/BellTest.lean` — formal bounds (Tsirelson = 2√2, CHSH = 2)

</canonical_refs>

<code_context>
## Existing Code Insights

- Data pipeline (Phase 5) returns structured JSON with meta.source ("live"/"cached"/"bundled")
- PHYS_DATASETS has all measurement values
- Narrative claims already reference formal bounds

</code_context>

<deferred>
## Deferred Ideas
None
</deferred>
