# Phase 13: Accessibility & Polish - Context

**Gathered:** 2026-03-27 | **Mode:** Auto

<domain>
## Phase Boundary
Final accessibility pass over all data view features: ARIA roles, keyboard navigation, screen reader data table fallbacks, prefers-reduced-motion enforcement, responsive layout verification.
</domain>

<decisions>
## Implementation Decisions
- **D-01:** Add ARIA roles and labels to all interactive elements (toggle, sliders, expand/collapse, D3 graphs).
- **D-02:** Full keyboard navigation: Tab to navigate, Enter to activate, Escape to close overlays.
- **D-03:** Data table fallbacks for screen readers — every D3 visualization has an accessible table alternative.
- **D-04:** Verify prefers-reduced-motion disables ALL animations (Scrollama, D3, pipeline, cascade).
- **D-05:** Verify responsive layout: 3-col → 2-col → 1-col at 1200px and 768px breakpoints.

### Claude's Discretion
- ARIA landmark structure
- Focus trap implementation for modals
- Skip navigation links
- Color contrast verification
</decisions>

<canonical_refs>
- `dashboard/src/html/shell.js` — all interactive elements
- `dashboard/src/styles/data.js` — all CSS
- `.planning/research/interactive-science-viz.md` — accessibility section
</canonical_refs>

<deferred>None</deferred>
