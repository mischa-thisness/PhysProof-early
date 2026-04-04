# Phase 7: Axiom Health Dashboard - Context

**Gathered:** 2026-04-04
**Status:** Ready for planning

<domain>
## Phase Boundary

Render the Axiom Health section — live integrity metrics (sorry count, contagion chains, True placeholders, sorry'd instances) as stacked cards with expandable declarations, plus a full-width SVG sparkline showing sorry elimination trajectory over time. Fills the "Axiom Health" section placeholder.

</domain>

<decisions>
## Implementation Decisions

### Card Layout
- **D-01:** Stacked vertical list — each card shows count, metric label, one-line explanation of what it means, and expand arrow. More informative than a grid, takes more vertical space but fits the two-column layout well.
- **D-02:** Each card expandable to show actual declarations with status and context (per HEALTH-02). Follows Phase 4/5 expand pattern.

### Sparkline
- **D-03:** Full-width SVG spanning the section width. Two lines: open sorrys (decreasing over time, amber) and done proofs (increasing, green). 67 data points from sessions 68-145.
- **D-04:** Hover shows tooltip with session number + sorry/done counts at that point.
- **D-05:** Sparkline tells the progress story — the visual narrative of PhysProof's proof campaign.

### Claude's Discretion
- Exact SVG dimensions, padding, axis labels
- Tooltip styling and positioning
- Card explanation text
- Mobile sparkline sizing

</decisions>

<canonical_refs>
## Canonical References

### Dashboard Code
- `dashboard/src/html/shell.js` — `renderParadigmContent()`, existing trust/validation renderers
- `dashboard/src/styles/paradigm.js` — paradigm CSS

### Data Source
- `.paradigm-data.json` — `axiom_health` section (done_count, sorry_count, contagion_chain_count, true_placeholder_count, instance_sorry_count, declarations), `sparkline` section (67 data points with session, open, done)
- `scripts/extract-paradigm-data.py` — `extract_axiom_health()` and `extract_sparkline()` functions

### Prior Patterns
- Phase 4 expand/collapse + event delegation pattern
- Phase 5 validation cards pattern

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `buildContentSection()` — section container
- Event delegation handler in paradigm view
- Expand/collapse CSS transitions from Phase 4

### Integration Points
- `renderParadigmContent(data)` — add axiom health section call
- Axiom Health section placeholder in skeleton

</code_context>

<specifics>
## Specific Ideas

- The sorry count should feel like a countdown — "120 remaining" with the sparkline showing the trajectory toward zero
- Contagion chains are the scariest metric — the card explanation should convey why silent axiom poisoning matters

</specifics>

<deferred>
## Deferred Ideas

None

</deferred>

---

*Phase: 07-axiom-health-dashboard*
*Context gathered: 2026-04-04*
