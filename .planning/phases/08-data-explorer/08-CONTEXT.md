# Phase 8: Data Explorer - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning
**Mode:** Auto-generated (autonomous smart discuss)

<domain>
## Phase Boundary

Add an explorer mode toggle to the `/data` view. When toggled, the narrative scrollytelling is replaced by a full dataset browser showing all measurements linked to Lean proofs. Each measurement shows its formal status (proved/sorry), links to the Lean source module, and has a cross-reference panel showing which theorems it validates. Each dataset section has a refresh button wired to the Phase 5 data pipeline.

</domain>

<decisions>
## Implementation Decisions

### Mode Toggle
- **D-01:** Visible toggle button at the top of the data view: "Narrative" / "Explorer". Default is Narrative (Phase 6). Toggle switches DOM content, preserving scroll position is nice-to-have.
- **D-02:** URL fragment reflects mode: `/data#explorer` for bookmarkability. Direct navigation to `#explorer` loads explorer mode.

### Dataset Browser
- **D-03:** Reuse existing `renderDatasetSection()` and `renderDataEntry()` functions from the current data view (these predate Phase 6 and render the measurement tables).
- **D-04:** Show all 5 datasets: PDG, Bell Tests, Lattice QCD, Bekenstein/BH, Hydrogen Spectral. Collapsible sections.

### Lean Proof Links
- **D-05:** Each measurement entry links to its Lean proof module via the `physproofRef` field in `PHYS_DATASETS`. Status badge shows formalized/proved/validated/referenced/target/planned.

### Cross-Reference Panel
- **D-06:** Clicking a measurement opens a cross-reference panel showing which theorems it validates (from the sorry-db dependency graph). Panel appears inline or as a side panel.

### Refresh Integration
- **D-07:** Each dataset section has a refresh button that calls POST `/api/data/:dataset/refresh` (from Phase 5). Uses the same loading/success/error state machine from the Phase 5 client wiring.

### Claude's Discretion
- Toggle button styling and positioning
- Cross-reference panel layout (inline vs sidebar)
- Dataset section expand/collapse animation
- Whether to show measurement count per dataset
- Mobile responsive behavior for explorer mode

</decisions>

<canonical_refs>
## Canonical References

- `dashboard/src/html/shell.js` — renderDatasetSection, renderDataEntry, renderDataView, PHYS_DATASETS
- `dashboard/src/styles/data.js` — dataset entry CSS
- `dashboard/src/api/data.js` — Phase 5 data pipeline
- `.planning/research/interactive-science-viz.md` — Explorer patterns

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `renderDatasetSection(key, ds, sorryDb)` — already renders dataset cards
- `renderDataEntry(entry, sorryDb)` — already renders individual measurements with status badges
- `refreshFromAPI()` — already wired to POST /api/data/:dataset/refresh (Phase 5)
- All dataset CSS classes exist in data.js styles

### Integration Points
- Mode toggle integrates into renderDataView() — either render narrative (Phase 6) or explorer
- URL hash detection in the SPA router

</code_context>

<deferred>
## Deferred Ideas

None

</deferred>

---

*Phase: 08-data-explorer*
*Context gathered: 2026-03-27 via autonomous smart discuss*
