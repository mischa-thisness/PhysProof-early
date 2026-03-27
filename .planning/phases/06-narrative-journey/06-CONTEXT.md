# Phase 6: Narrative Journey - Context

**Gathered:** 2026-03-27
**Status:** Ready for planning
**Mode:** Auto-generated (autonomous smart discuss)

<domain>
## Phase Boundary

Redesign the `/data` view as a guided narrative experience. A curious non-physicist walks through 4+ physics claims, each progressing through 5 stages: theorem statement → proof sketch → testable prediction → experimental data → verdict. Uses Scrollama.js for scroll-driven progression, KaTeX for math rendering, and animated transitions for data points. The existing data view content (claims, datasets, mass gap pipeline) is reorganized into this narrative flow.

</domain>

<decisions>
## Implementation Decisions

### Narrative Structure
- **D-01:** 4 claim cards as the default view: Mass Gap, Bell Nonlocality, Bekenstein Bound, Spectral Theory. Each is a self-contained story.
- **D-02:** Each claim progresses through 5 stages on scroll: (1) Theorem statement in plain language, (2) Expandable Lean proof snippet with KaTeX, (3) Testable prediction derived from the theorem, (4) Experimental data appearing with animations, (5) Verdict with pass/fail indicator and accessible explanation.
- **D-03:** Scrollama.js (5KB from CDN) drives the scroll-triggered progression. Each stage is a "step" in the Scrollama sense.

### Math Rendering
- **D-04:** KaTeX loaded from CDN for math rendering. Lean proof snippets are pre-formatted HTML with KaTeX-rendered formulas. No live Lean server.
- **D-05:** Proof snippets are expandable (click to toggle) — collapsed by default to keep the narrative flowing for non-physicists.

### Animations
- **D-06:** Data points appear with CSS transitions (fade-in + slide-up) as the user scrolls into the experiment section. Use `IntersectionObserver` or Scrollama triggers.
- **D-07:** Respect `prefers-reduced-motion` — disable animations when OS preference is set.

### Data Integration
- **D-08:** Claim cards pull data from the bundled `PHYS_DATASETS` (Phase 5 fallback data). Live data from `/api/data/` endpoints enhances freshness when available.
- **D-09:** The existing `renderDataView()` function is refactored — the narrative becomes the default view, with the existing dataset browser becoming the "explorer mode" (Phase 8).

### Verdicts
- **D-10:** Each verdict shows: green checkmark + "Nature obeys the bound. Lean proved it. Experiments confirm it." for passing claims. Red X + specific explanation for any future claims that don't pass. Plain language for non-physicists.

### Claude's Discretion
- Exact Scrollama configuration (offset, step selectors, debug mode)
- KaTeX CDN URL and version
- CSS animation timing and easing
- How to structure the HTML for each claim card
- Whether to lazy-load KaTeX only when proof snippets are expanded
- Transition between narrative mode and existing data view

</decisions>

<canonical_refs>
## Canonical References

### Existing Dashboard
- `dashboard/src/html/shell.js` — Current `renderDataView()`, `renderProofProgress()`, `renderMassGapPipeline()`, `PHYS_DATASETS`, `MASSGAP_PIPELINE`
- `dashboard/src/styles/data.js` — 1,159 lines of existing data view CSS
- `dashboard/src/index.js` — Worker entry point
- `dashboard/src/api/data.js` — Phase 5 data pipeline (just created)

### Research
- `.planning/research/interactive-science-viz.md` — Scrollama patterns, Nicky Case explorable explanations, D3 animation patterns
- `.planning/research/proof-visualization.md` — KaTeX rendering, Alectryon-style progressive disclosure

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `renderProofProgress()` — 4 claim cards already exist (mass gap, Bell, Bekenstein, spectral) with evidence items
- `renderMassGapPipeline()` — 7-step pipeline visualization
- `PHYS_DATASETS` — Bundled physics data with status badges
- `data.js` styles — Full CSS for data view layout, cards, badges, responsive

### Established Patterns
- Client-side rendering in shell.js (no SSR)
- View routing via `VIEW_IDS` map
- Event delegation for interactive elements
- CDN loading for external libraries (no npm)

### Integration Points
- `renderDataView()` is the entry point — refactor this
- Navigation already has Data tab wired
- Styles in `data.js` are loaded inline

</code_context>

<specifics>
## Specific Ideas

- The narrative should feel like walking through a museum exhibit — each claim is a room
- Non-physicists should understand every verdict without prior physics knowledge
- The proof snippets are there for the Lean-curious — expandable, not forced
- Research paper tone for the formal content (per Phase 2 decision D-03), but plain language for the verdict summaries

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 06-narrative-journey*
*Context gathered: 2026-03-27 via autonomous smart discuss*
