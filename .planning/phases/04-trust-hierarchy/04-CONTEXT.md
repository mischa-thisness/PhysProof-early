# Phase 4: Trust Hierarchy - Context

**Gathered:** 2026-04-03
**Status:** Ready for planning

<domain>
## Phase Boundary

Render the Trust Hierarchy section of the paradigm page — an inverted pyramid showing L0-L5 trust levels with live declaration counts, mini health bars, and three-level drill-down via a slide panel. Fills the "Trust Hierarchy" section placeholder created by Phase 3.

</domain>

<decisions>
## Implementation Decisions

### Level Display
- **D-01:** Vertical inverted pyramid/funnel visualization — L0 (Lean kernel) at the narrow bottom, widening up to L5 (Validation). Communicates the trust foundation metaphor visually.
- **D-02:** Each level shows: count plus a tiny inline progress bar (mini bar) showing proved/open/poisoned ratio. Visual at-a-glance health without clicking.
- **D-03:** Pyramid levels colored using the `--trust-*` CSS custom properties from Phase 3 (kernel indigo, Mathlib teal, proved green, sorry amber, unplanned crimson, poisoned maroon).

### Drill-Down UX
- **D-04:** Slide panel — clicking a trust level slides in a detail panel from the right. The pyramid remains visible while browsing declarations.
- **D-05:** Three-level depth: Level → phase groups → individual declarations. Per Phase 1 D-03 (grouped by phase, then status within each phase).
- **D-06:** Individual declarations show tiered detail: summary (name + status + description) visible by default, full sorry-db entry (difficulty, strategy, reference, blocks/blockedBy) on second click/expand. Per Phase 1 D-04.

### Claude's Discretion
- Pyramid CSS implementation (SVG vs CSS shapes vs clip-path)
- Slide panel animation timing and width
- Phase group collapse/expand behavior within the slide panel
- Mini bar colors and dimensions

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard Code
- `dashboard/src/html/shell.js` — `renderParadigmContent()` and `buildContentSection()` (Phase 3 output, search for these functions)
- `dashboard/src/styles/paradigm.js` — existing paradigm CSS (215 lines, shimmer, two-column, sections)
- `dashboard/src/styles/theme.js` — `--trust-*` CSS custom properties (6 colors)

### Data Source
- `.paradigm-data.json` — `trust_hierarchy.levels[]` with L0-L5 data (counts, declarations, phase groupings)
- `scripts/extract-paradigm-data.py` — schema documentation for trust hierarchy section

### Prior Phase Decisions
- `.planning/phases/01-data-extraction-pipeline/01-CONTEXT.md` — D-01 (hybrid classification), D-03 (phase+status grouping), D-04 (tiered detail)
- `.planning/phases/03-page-skeleton-and-design-system/03-CONTEXT.md` — D-01 (two-column layout), D-04 (viridis colors)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `buildContentSection(title, id, content)` — Phase 3 helper for creating section containers
- `--trust-*` CSS properties — 6 viridis colors ready to use
- `.pdg-section` CSS class — section container with border, padding, expand/collapse

### Established Patterns
- Data panels render into the right column of the two-column layout
- Sections use expand/collapse with CSS transitions
- Existing graph view has node detail panels that slide — similar pattern

### Integration Points
- `renderParadigmContent(data)` — receives paradigm-data JSON, calls section renderers
- Trust hierarchy section placeholder — "Loaded — Phase 4 renders trust hierarchy here"
- Fetch chain: `/api/paradigm` → JSON → `renderParadigmContent(data)` → trust hierarchy renderer

</code_context>

<specifics>
## Specific Ideas

- The pyramid should feel like a geological cross-section — bedrock (kernel) at the bottom, layers building up
- The slide panel should not cover the full page — maybe 60% width, with the pyramid still partially visible
- On mobile, the slide panel becomes full-width (no pyramid visible while browsing declarations)

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 04-trust-hierarchy*
*Context gathered: 2026-04-03*
