# Phase 9: Interactive Enrichment - Context

**Gathered:** 2026-04-04
**Status:** Ready for planning

<domain>
## Phase Boundary

Three flagship interactive features that make the paradigm page genuinely novel: (1) "Place your bets" prediction widget with slider and animated reveal, (2) contagion chain explorer with ripple animation on a full 150-node graph, (3) scrollytelling trust hierarchy using Scrollama where the pyramid solidifies from top to bottom as you scroll.

</domain>

<decisions>
## Implementation Decisions

### Prediction Widget (EMP-05)
- **D-01:** Slider from 0 to 51 (total experiments). "How many pass?" Submit locks guess in sessionStorage, then animated counter reveals actual count. Delta shown.
- **D-02:** Appears BEFORE the validation results section. Guess, then scroll down to see the answer. Maximum tension.
- **D-03:** sessionStorage for persistence (no backend needed). If already guessed, show the result directly.

### Contagion Explorer (HEALTH-03)
- **D-04:** Ripple from source — click a sorry'd def → source pulses red → poison ripples outward through edges one hop at a time → downstream nodes turn red sequentially. Shows the cascade.
- **D-05:** Full 150-node graph with contagion overlay. Click ANY sorry'd node to see its downstream impact. More complete than just top-5 sources.
- **D-06:** Reuse D3 force graph from Phase 8 coverage map pattern but with different coloring (contagion = red ripple overlay on the existing graph).

### Scrollytelling Trust Hierarchy (TRUST-03)
- **D-07:** Peel from top — full pyramid visible but translucent. As you scroll, each level solidifies from L5 (top) down to L0 (bottom). Reveals the foundation depth.
- **D-08:** Uses Scrollama 3.2.0 (already loaded via CDN) for scroll-triggered transitions.
- **D-09:** Mobile (< 768px): simplified scrollytelling — keep scroll triggers but use opacity-only transitions (no position changes). Reduces motion sickness risk.
- **D-10:** Replaces the static Phase 4 pyramid with the scrollytelling version. Phase 4's pyramid JS is the base; this phase adds Scrollama integration.

### Claude's Discretion
- Slider styling and animation easing
- Ripple timing (ms per hop)
- Scrollama offset configuration
- Whether contagion explorer reuses Phase 8's SVG or creates a new one
- Reveal animation (counter spin vs. fade vs. slide)

</decisions>

<canonical_refs>
## Canonical References

### Dashboard Code
- `dashboard/src/html/shell.js` — renderTrustHierarchy (Phase 4), renderValidationResults (Phase 5), renderAxiomHealth (Phase 7), renderCoverageMap (Phase 8), existing D3 patterns
- `dashboard/src/styles/paradigm.js` — all paradigm CSS
- Scrollama 3.2.0 loaded via CDN in shell.js `<script>` tags

### Data Source
- `.paradigm-data.json` — `validation_results` (51 experiments, all pass), `axiom_health` (contagion sources), `nodes[]` (150 nodes with edges for contagion traversal), `trust_hierarchy` (L0-L5 for scrollytelling)

### Prior Phase Code
- Phase 4: trust pyramid (renderTrustHierarchy) — base for scrollytelling upgrade
- Phase 5: validation results — prediction widget reveals this section
- Phase 7: axiom health — contagion explorer extends this
- Phase 8: D3 force graph — pattern for contagion graph

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- D3 forceSimulation pattern (Phase 8 coverage map)
- Scrollama 3.2.0 already loaded
- Event delegation handler (Phases 4-8)
- Trust pyramid CSS and rendering (Phase 4)

### Integration Points
- Prediction widget: insert new section BEFORE validation results in renderParadigmContent
- Contagion explorer: add to or replace axiom health section
- Scrollytelling: upgrade renderTrustHierarchy to use Scrollama

</code_context>

<specifics>
## Specific Ideas

- The prediction widget slider should feel playful — "Before you scroll further, make a prediction"
- The contagion ripple should feel alarming — the visual metaphor of contamination spreading through the proof graph
- The scrollytelling should feel like geological layers being revealed — "dig deeper" into the foundation of trust

</specifics>

<deferred>
## Deferred Ideas

None

</deferred>

---

*Phase: 09-interactive-enrichment*
*Context gathered: 2026-04-04*
