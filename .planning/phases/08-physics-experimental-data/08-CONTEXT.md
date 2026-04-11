# Phase 8: Physics & Experimental Data - Context

**Gathered:** 2026-04-10
**Status:** Ready for planning

<domain>
## Phase Boundary

Connect formal theorems to real-world physics measurements, render literate proof narratives from Lean source, and display information-theoretic (Kolmogorov) density metrics on dependency graph nodes. Four distinct features: experimental data panel with PASS/FAIL verification, citation tracking with DOI/arXiv links, literate proof browsing, and compression-based density badges.

</domain>

<decisions>
## Implementation Decisions

### Experimental Data Sources (PHYS-01, PHYS-02)
- **D-01:** Hybrid data architecture. Static JSON files in repo for reference data (PDG particle masses, CODATA constants, LHC cross-sections). Lean source annotations for linking theorems to specific measurements.
- **D-02:** PASS/FAIL verification uses both approaches: automated numeric comparison where theorem implies a bound (check against PDG value), plus manual curation tags for qualitative links (e.g., "this theorem supports confinement, consistent with PDG data").
- **D-03:** Experimental data panel appears in two places: Dashboard section for browsing all data, plus graph detail panel shows per-node experimental links when clicking a theorem node.

### Literate Proof Rendering (PHYS-03)
- **D-04:** NARRATIVE blocks use Lean4 doc comment syntax: `/-- NARRATIVE ... -/` with markdown inside. Parser extracts blocks between NARRATIVE markers. Standard Lean4 doc comment format.
- **D-05:** Literate proof documents appear as a Dashboard section (not a separate tab). Integrated with proof metrics and experimental data.

### Kolmogorov Density Metrics (PHYS-04)
- **D-06:** Compression approach is Claude's discretion — pick the best method (gzip ratio, zstd with dictionary, or other) for approximating bits-per-declaration.
- **D-07:** Density visualization uses both color gradient (green=elegant to red=verbose on node borders) and numeric badge (bits/line), with numeric badge toggled via toolbar button. Default: color gradient only.

### Citation Tracking (PHYS-02)
- **D-08:** Each experimental data entry includes DOI and/or arXiv links rendered as clickable external links. Measurement uncertainty shown as error bars or ±range.

### Claude's Discretion
- Compression algorithm choice for Kolmogorov density (D-06)
- Lean annotation format for linking theorems to measurements (attribute vs doc comment tag)
- NARRATIVE block parsing implementation details
- Uncertainty bar rendering approach (SVG vs CSS)
- Dashboard section layout and ordering (experimental data vs narratives)
- Citation link formatting and grouping

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 1 Assets (data layer)
- `dashboard/.planning/physproof-studio/src/data/mod.rs` — Data parsers (extend with experimental data + narrative parsers)
- `dashboard/.planning/physproof-studio/src/server/api.rs` — REST API (extend with experimental data + narrative endpoints)
- `dashboard/.planning/physproof-studio/src/client/ws_client.rs` — WebSocket client (extend with new message types)

### Phase 3-4 Assets (graph)
- `dashboard/.planning/physproof-studio/src/client/components/graph/graph_detail.rs` — Graph detail panel (extend with experimental data per-node)
- `dashboard/.planning/physproof-studio/js/graph-island.js` — Graph rendering (extend with density badges)

### Phase 7 Assets (KaTeX)
- `dashboard/.planning/physproof-studio/js/agent-island.js` — KaTeX rendering (reuse for narrative math)

### Design System
- `.planning/phases/01-foundation-data-layer/01-UI-SPEC.md` — Color tokens, spacing, typography

### Project Documentation
- `CLAUDE.md` — Project architecture, Kolmogorov complexity references
- `docs/STRATEGY.md` — "The Living Proof" vision, self-referential metrics
- `docs/ARCHITECTURE.md` — Module structure for Physics layer

### External References
- PDG (Particle Data Group) — https://pdg.lbl.gov/ — particle masses, coupling constants
- CODATA — https://physics.nist.gov/cuu/Constants/ — fundamental physical constants
- arXiv — https://arxiv.org/ — preprint citations

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `agent-island.js` — KaTeX rendering with `throwOnError: false` (reuse for NARRATIVE math blocks)
- `graph_detail.rs` — Graph node detail panel (extend with experimental data section)
- `graph-island.js` — Graph node decorations (extend with density color gradient + badges)
- Data parser pattern in `mod.rs` — extend for experimental JSON and NARRATIVE blocks
- `store.rs` signal wrapper pattern — add ExperimentalData, NarrativeDocuments, KolmogorovMetrics

### Established Patterns
- Dashboard section components (sorry_table, summary_strip, health_grade) — follow for new sections
- Graph overlay toggles (contagion, critical path) — follow for density overlay toggle
- Tagged WebSocket protocol — extend with experimental/narrative/density message types

### Integration Points
- Dashboard tab: add Experimental Data section and Narratives section
- Graph detail panel: add experimental data per-node
- Graph toolbar: add density overlay toggle
- Server: new parsers for experimental JSON and NARRATIVE blocks from Lean source
- Graph rendering: density color gradient on node borders

</code_context>

<specifics>
## Specific Ideas

- The experimental data panel is the "empirically-certified formal physics" feature — it's what makes PhysProof more than just a proof library. Every theorem should eventually link to real measurements.
- NARRATIVE blocks should feel like reading a math paper, not like reading code. KaTeX math, embedded goal states, and citation links should create a literate programming experience.
- Kolmogorov density is a self-referential metric — the project measures its own information density. This connects to the "Living Proof" vision in docs/STRATEGY.md.
- PDG data changes annually (new Review of Particle Physics). The static JSON should include a version/year field so users know which edition they're comparing against.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 08-physics-experimental-data*
*Context gathered: 2026-04-10*
