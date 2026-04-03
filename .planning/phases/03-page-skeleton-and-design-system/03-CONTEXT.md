# Phase 3: Page Skeleton and Design System - Context

**Gathered:** 2026-04-03
**Status:** Ready for planning

<domain>
## Phase Boundary

Replace the stub `renderParadigmView()` with a structured, themed, responsive page skeleton. Define the confidence gradient color system and loading skeleton pattern. This is the visual foundation — all subsequent phases (4-9) render their sections into this skeleton.

</domain>

<decisions>
## Implementation Decisions

### Section Layout
- **D-01:** Two-column layout — narrative/explanation on the left (sticky), data panels on the right scrolling alongside. Collapses to single-column on mobile (<768px).
- **D-02:** Impact order (top to bottom): Intro hero → Validation Results (strongest evidence first) → Trust Hierarchy → Coverage Map → Axiom Health
- **D-03:** Each data section is a distinct container with its own header, expandable content, and confidence-colored status indicator

### Color Palette — Confidence Gradient
- **D-04:** Scientific sequential palette (viridis-inspired), distinct from existing dashboard colors:
  - L0 Kernel (verified): deep blue — highest trust, the bedrock
  - L1 Mathlib (derived): teal — mathematical foundation
  - L2-L5 Proved: yellow-green — verified by Lean
  - L2-L5 Sorry'd with strategy: amber — work in progress, path known
  - L2-L5 Sorry'd no strategy: crimson — no known approach
  - Contagion-poisoned: dark red/maroon — silently infected by sorry'd dependencies
- **D-05:** Colors must work in both dark and light themes — use `light-dark()` CSS function (already used in dashboard) or ensure sufficient contrast in both modes
- **D-06:** Define as CSS custom properties (e.g., `--trust-kernel`, `--trust-mathlib`, `--trust-proved`, `--trust-sorry`, `--trust-unplanned`, `--trust-poisoned`) so all phases use the same values

### Loading Skeleton
- **D-07:** Shimmer bars — gray placeholder bars that pulse/shimmer in the shape of the final content layout. Show section headers immediately (static text), shimmer bars where data will appear.
- **D-08:** CSS-only animation (keyframes + background gradient) — no JS needed for the shimmer effect
- **D-09:** Skeleton disappears and real content fades in when data arrives (CSS transition)

### Claude's Discretion
- Exact shimmer animation timing and colors
- Two-column width ratio (e.g., 35/65, 40/60)
- Section header typography and spacing
- Mobile breakpoint details (collapse point, padding adjustments)
- Whether to create a separate `styles/paradigm.js` module or extend existing styles

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard Code
- `dashboard/src/html/shell.js` — `renderParadigmView()` stub to replace (search for "renderParadigmView")
- `dashboard/src/styles/base.js` — existing CSS custom properties (--bg, --text, --amber, --green, --border, --bg2)
- `dashboard/src/styles/data.js` — data view styling (1159 lines, reference for section/card patterns)

### Prior Phase Decisions
- `.planning/phases/01-data-extraction-pipeline/01-CONTEXT.md` — D-04: tiered detail (summary + drill-down)
- `.planning/phases/02-worker-integration/02-CONTEXT.md` — D-08: stub renderParadigmView exists

### Theme System
- `dashboard/src/html/shell.js` — search for `light-dark(` to see existing dual-theme pattern
- `dashboard/src/styles/base.js` — `:root` and theme variables

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `PAPER_CSS` module in styles — prose styling for readable text (used by learn view)
- `renderDataView()` at shell.js:6555 — closest template for a data-heavy view with sections
- `light-dark()` CSS function already used throughout — paradigm colors should follow this pattern
- Existing `--bg`, `--bg2`, `--text`, `--text2`, `--border` variables for structural colors

### Established Patterns
- Views render into `#content` div via `innerHTML =` string construction
- Each view function fetches data, builds HTML string, sets innerHTML
- Styles are JS template literal modules imported and injected into `<style>` tags
- Loading states: currently just text ("Loading..."), shimmer would be new but welcome

### Integration Points
- `renderParadigmView()` in shell.js — replace stub with skeleton renderer
- New `styles/paradigm.js` — paradigm-specific CSS (confidence colors, shimmer, two-column layout)
- `esbuild.config.mjs` — may need to import new style module

</code_context>

<specifics>
## Specific Ideas

- The two-column layout should feel like reading a research paper with an interactive sidebar — narrative flows on the left, data panels on the right respond to scroll position
- Section containers should have subtle borders using the confidence color of their primary content (e.g., validation section border uses --trust-proved green)
- The shimmer bars should match the approximate dimensions of the final content (headers, cards, tables)

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 03-page-skeleton-and-design-system*
*Context gathered: 2026-04-03*
