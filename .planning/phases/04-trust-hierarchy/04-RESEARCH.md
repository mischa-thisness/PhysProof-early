# Phase 4: Trust Hierarchy - Research

**Researched:** 2026-04-03
**Domain:** CSS visualization (pyramid/funnel), slide panel UX, data-driven rendering in Cloudflare Worker JS
**Confidence:** HIGH

## Summary

Phase 4 renders the Trust Hierarchy section into the paradigm page skeleton established by Phase 3. The main visualization is an inverted pyramid (L0 at narrow bottom, widening to L5) with per-level health bars showing proved/open/poisoned ratios. Clicking a level opens a right-sliding detail panel with three-level drill-down: level > phase groups > individual declarations.

The primary technical challenge is the data gap: the current `paradigm-data.json` only ships `declarations` arrays for L3 (49 entries). L2 (586 entries) has `by_phase` and `by_status` aggregates but no individual declaration list. The extraction script MUST be extended to include declaration arrays for L2 (and L4/L5 when populated). This adds ~25-35KB to the JSON payload (within budget -- currently 129KB of a soft ~200KB limit).

**Primary recommendation:** Use CSS `clip-path: polygon()` for the pyramid trapezoids (no SVG needed), `position: fixed` + `transform: translateX(100%)` for the slide panel (matching the existing drawer pattern), and extend `extract-paradigm-data.py` to ship declaration arrays for all levels. Keep everything in vanilla JS string concatenation -- no template literals, no frameworks -- matching the codebase convention.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Vertical inverted pyramid/funnel visualization -- L0 (Lean kernel) at the narrow bottom, widening up to L5 (Validation). Communicates the trust foundation metaphor visually.
- **D-02:** Each level shows: count plus a tiny inline progress bar (mini bar) showing proved/open/poisoned ratio. Visual at-a-glance health without clicking.
- **D-03:** Pyramid levels colored using the `--trust-*` CSS custom properties from Phase 3 (kernel indigo, Mathlib teal, proved green, sorry amber, unplanned crimson, poisoned maroon).
- **D-04:** Slide panel -- clicking a trust level slides in a detail panel from the right. The pyramid remains visible while browsing declarations.
- **D-05:** Three-level depth: Level > phase groups > individual declarations. Per Phase 1 D-03 (grouped by phase, then status within each phase).
- **D-06:** Individual declarations show tiered detail: summary (name + status + description) visible by default, full sorry-db entry (difficulty, strategy, reference, blocks/blockedBy) on second click/expand. Per Phase 1 D-04.

### Claude's Discretion
- Pyramid CSS implementation (SVG vs CSS shapes vs clip-path)
- Slide panel animation timing and width
- Phase group collapse/expand behavior within the slide panel
- Mini bar colors and dimensions

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| TRUST-01 | Visual L0-L5 trust hierarchy showing Lean kernel, Mathlib, physics hypotheses, theorems, experimental data, validation levels | CSS pyramid via clip-path polygon, trust color system from --trust-* vars, data from trust_hierarchy.levels[] |
| TRUST-02 | Each trust level shows declaration count and can be drilled down to list actual declarations | Requires extending extraction script to add declarations arrays for L2/L4/L5 (currently only L3 has them). Slide panel with three-level accordion. |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Vanilla JS (ES5) | n/a | All rendering logic | Codebase convention -- shell.js is 10K+ lines of string-concatenated vanilla JS. No framework. |
| CSS custom properties | n/a | Trust colors, theming | Already defined in theme.js as --trust-* variables |
| CSS clip-path | n/a | Pyramid trapezoid shapes | Supported in all modern browsers, no SVG overhead |
| CSS transform | n/a | Slide panel animation | translateX for GPU-accelerated slide, matching existing drawer pattern |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Python 3 | System | Extending extraction script | Add declarations arrays to paradigm-data.json for drill-down |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| CSS clip-path | SVG polygon | SVG gives more control over complex shapes but adds DOM complexity. clip-path is sufficient for simple trapezoids. |
| CSS clip-path | CSS border trick | Border triangles are hacky, hard to maintain, and don't work with background colors on the clipped area. |
| Inline declarations | Lazy-load via API | Would reduce initial payload but adds latency on click. Given 586 entries at ~50 bytes each = ~29KB, inline is acceptable. |

## Architecture Patterns

### Recommended Code Structure

All new code goes into existing files (no new files):

```
dashboard/src/html/shell.js     # Add renderTrustHierarchy(data), renderTrustPanel(), etc.
dashboard/src/styles/paradigm.js # Add pyramid CSS, slide panel CSS, mini bar CSS
scripts/extract-paradigm-data.py # Extend to include declarations[] for all levels
```

### Pattern 1: Pyramid via CSS clip-path

**What:** Each trust level is a `<div>` with `clip-path: polygon(...)` creating a trapezoid. Stacked vertically with the widest (L5) at top and narrowest (L0) at bottom. No SVG element needed.

**When to use:** When the shape is a simple convex polygon (trapezoid) and the content inside is HTML (text, bars).

**Implementation approach:**

Each level is a clickable div. The pyramid effect comes from varying the horizontal inset. L0 (bottom, most trusted) is the narrowest; L5 (top, least trusted) is the widest. The inset values create the funnel shape.

```
Level 5 (Validation):     inset 2%   -> width ~96%
Level 4 (Experimental):   inset 10%  -> width ~80%
Level 3 (Physics Hyp):    inset 18%  -> width ~64%
Level 2 (PhysProof Defs): inset 26%  -> width ~48%
Level 1 (Mathlib):        inset 34%  -> width ~32%
Level 0 (Lean Kernel):    inset 40%  -> width ~20%
```

Each trapezoid div uses:
- `clip-path: polygon(INSET 0%, (100%-INSET) 0%, (100%-NEXT_INSET) 100%, NEXT_INSET 100%)` to form the angled sides
- Background color from the `--trust-*` variables (with opacity via `color-mix`)
- Text centered inside: level name, count, mini health bar

**Key insight:** The clip-path approach means the div is still rectangular in the DOM (for layout purposes) but visually appears as a trapezoid. Click handlers work on the full rectangular area, not just the visible clipped region. This is fine for UX -- the visual tapering is the metaphor, not a precise hit target.

### Pattern 2: Slide Panel (Right-side)

**What:** A fixed-position panel that slides in from the right edge when a trust level is clicked. The pyramid remains visible (panel is ~55-60% width on desktop, 100% on mobile).

**When to use:** When drilling into detail without losing the parent context.

**Implementation approach (matching existing drawer pattern):**

The codebase already has a drawer pattern for graph node details (see `detail-drawer` in components.js). The trust panel follows the same structure:

1. Scrim overlay (semi-transparent, click to close)
2. Panel container: `position: fixed; top: 0; right: 0; bottom: 0; width: 55%; transform: translateX(100%); transition: transform 300ms ease;`
3. When active: `transform: translateX(0);`
4. Close button in header
5. Escape key closes panel

On mobile (<768px): panel goes full-width, pyramid is hidden behind it.

### Pattern 3: Three-Level Accordion (inside slide panel)

**What:** The slide panel content has three levels of disclosure: (1) selected trust level header with stats, (2) phase groups (collapsible), (3) individual declarations within each phase group (collapsible).

**Implementation approach:**

```
Panel Header: "L2: PhysProof Definitions" (586 declarations)
  [=== proved 476 ======] [== open 110 ==] [poisoned 3]  <- full-width bar

  > Phase 1: Analysis (103)
    - spectrum_real          done    "Spectrum of self-adjoint is real"
    - stones_theorem         open    "U(t) = e^{-iHt}"
      [expanded: difficulty: hard, strategy: "...", reference: "...", blocks: [...]]
    - ...

  > Phase 3: Wightman (16)
    ...

  v Phase 5: Yang-Mills (85)  [expanded]
    ...
```

Phase groups use a toggle (click header to expand/collapse). Declarations within a group show summary by default (name + status badge + description). Clicking a declaration expands to show full detail (difficulty, strategy, reference, blocks/blockedBy) per D-06.

### Pattern 4: Mini Health Bar (inline with pyramid level)

**What:** A tiny horizontal stacked bar showing proved/open/poisoned ratio, rendered as a single `<div>` with CSS `linear-gradient` segments.

**Implementation approach:**

The bar is a single div, ~100px wide, 6px tall, with border-radius. The gradient is computed from the `by_status` data:

```
proved%  = done_count / total * 100
open%    = open_count / total * 100
poisoned% = (contagion or stuck) / total * 100
```

Colors: `--trust-proved` for done, `--trust-sorry` for open, `--trust-poisoned` for poisoned/stuck.

The bar is rendered inline next to the count in each pyramid level.

### Anti-Patterns to Avoid

- **Do not use template literals in shell.js.** The file uses ES5 string concatenation throughout. Template literals would be inconsistent and could cause issues with the build toolchain.
- **Do not use `\'` (backslash-apostrophe) in string literals.** Use `\\u0027` for apostrophes inside strings that will be rendered as HTML. This is a known project convention that prevents blank-page regressions.
- **Do not add new `.js` files for the pyramid.** All paradigm rendering logic goes in `shell.js`; all paradigm CSS goes in `paradigm.js`.
- **Do not lazy-load declaration data via separate API call.** The ~29KB of L2 declarations is well within the payload budget. Ship it inline in paradigm-data.json.
- **Do not use `addEventListener` without cleanup.** The codebase already has 81 adds vs 5 removes (noted in STATE.md blockers). Use event delegation where possible (single click handler on parent, match via `closest()` or `dataset`).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Trapezoid shapes | Custom SVG path generation | CSS `clip-path: polygon()` | 6 lines of CSS vs 30+ lines of SVG generation. Clip-path is GPU-accelerated. |
| Slide animation | Manual JS animation with requestAnimationFrame | CSS `transform` + `transition` | GPU-composited, no JS frame loop, 3 lines of CSS. |
| Stacked bar chart | Canvas or SVG bar chart | Single div with `background: linear-gradient()` | The mini bar is 6px tall with 2-3 segments. A full charting approach is overkill. |
| Accordion collapse | Custom height animation JS | CSS `max-height` transition + `overflow: hidden` | Standard accordion pattern. The existing `.paradigm-section` already uses opacity transitions. |
| Click delegation | Per-element addEventListener | Single parent handler with `event.target.closest()` | Prevents event listener leaks on view re-renders. |

**Key insight:** This phase is almost entirely CSS + HTML string building. The only "logic" is computing bar percentages and toggling CSS classes. No libraries needed.

## Common Pitfalls

### Pitfall 1: Declaration Data Missing from JSON
**What goes wrong:** The planner assumes paradigm-data.json has declaration arrays for all trust levels. It does not -- only L3 has `declarations`. Building the drill-down UI without fixing this results in empty panels for L0, L1, L2, L4, L5.
**Why it happens:** The extraction script was built to minimum spec for Phase 1. L3 happened to get declarations because it was the example case.
**How to avoid:** First task of the plan MUST extend `extract-paradigm-data.py` to add `declarations` arrays for L2 (586 entries), L4, and L5. L0 already has `axioms` array (3 entries). L1 has only a count (326 Mathlib imports) -- no per-declaration drill-down is meaningful here (just show the count and a note).
**Warning signs:** If the slide panel shows "0 declarations" for L2 (which has 586), the data extension was missed.

### Pitfall 2: clip-path Click Area vs Visual Area
**What goes wrong:** The clip-path makes the div appear as a trapezoid, but the click target is still the full rectangular div. Users may click "outside" the visible trapezoid and trigger the level.
**Why it happens:** `clip-path` is purely visual; it does not affect layout or pointer events.
**How to avoid:** Accept this -- the click target being slightly larger than the visual is fine for this use case. The alternative (SVG with precise hit areas) adds significant complexity for negligible UX benefit. If needed later, add `pointer-events: none` to the clipped-away regions using an overlay.
**Warning signs:** User reports of "clicking in empty space" triggering a level.

### Pitfall 3: Slide Panel z-index Conflicts
**What goes wrong:** The slide panel appears behind the header, or the scrim doesn't cover the right elements.
**Why it happens:** The existing dashboard has a complex z-index hierarchy: header (z-index varies), graph overlays, bottom tab bar (phone), detail drawer (z: 95), scrim (z: 90).
**How to avoid:** Use z-index values consistent with the existing scheme: scrim at z: 200, panel at z: 210 (above everything). The paradigm view doesn't have the graph overlays, so conflicts are unlikely, but the header and tab bar are shared.
**Warning signs:** Panel appears behind the header bar or behind the mobile tab bar.

### Pitfall 4: Template Literal Escaping
**What goes wrong:** Using `'` (single quote) inside string-concatenated HTML causes JavaScript syntax errors or blank page.
**Why it happens:** shell.js uses `'...'` for string delimiters. An unescaped apostrophe in content (like "Lean's kernel") breaks the string.
**How to avoid:** Always use `\\u0027` for apostrophes in HTML content strings. Grep for `'` before committing. This is documented in CLAUDE.md feedback memory.
**Warning signs:** Blank paradigm page after adding new text content.

### Pitfall 5: Mobile Layout Collision
**What goes wrong:** On mobile, the slide panel and the pyramid fight for space, or the bottom tab bar covers the panel content.
**Why it happens:** The paradigm view collapses to single-column at <768px. The slide panel needs special mobile handling.
**How to avoid:** On mobile (<768px), the slide panel should be full-width and full-height (below the header). Add `bottom: 52px` on small screens (<600px) to clear the bottom tab bar, matching the existing `detail-drawer` pattern.
**Warning signs:** Content cut off at bottom of screen on mobile, or tap targets under the tab bar.

### Pitfall 6: Large L2 Declarations Causing Scroll Performance Issues
**What goes wrong:** Rendering 586 declaration entries at once in the slide panel causes jank.
**Why it happens:** DOM nodes are expensive. 586 items with name + status + description = ~1700 DOM elements.
**How to avoid:** Only render the expanded phase group's declarations. Phase groups start collapsed; expanding renders that group's entries. Since the largest phase group in L2 is Phase 2 (149 entries), the maximum rendered at once is ~450 DOM elements -- acceptable. If needed, add virtual scrolling later (Phase 9 scope).
**Warning signs:** Noticeable lag when expanding L2 in the slide panel.

## Code Examples

### Pyramid Level HTML (verified pattern from codebase)

The pyramid levels render as stacked divs inside the Trust Hierarchy section. Each level is a row with clip-path for the funnel shape.

```javascript
// Source: Derived from existing buildContentSection pattern in shell.js
// Each pyramid level: name, count, mini bar, click to drill down
function buildPyramidLevel(level, insetPct, nextInsetPct) {
  var total = level.count || 0;
  var doneCount = (level.by_status && level.by_status.done) || 0;
  var openCount = (level.by_status && level.by_status.open) || 0;
  var stuckCount = (level.by_status && level.by_status.stuck) || 0;

  // Mini bar percentages
  var donePct = total > 0 ? (doneCount / total * 100) : 0;
  var openPct = total > 0 ? (openCount / total * 100) : 0;

  // clip-path polygon: top-left, top-right, bottom-right, bottom-left
  var clipPath = 'polygon('
    + insetPct + '% 0%, '
    + (100 - insetPct) + '% 0%, '
    + (100 - nextInsetPct) + '% 100%, '
    + nextInsetPct + '% 100%)';

  return '<div class="trust-pyramid-level" data-level="' + level.level + '"'
    + ' style="clip-path:' + clipPath + '">'
    + '<div class="trust-pyramid-level-inner">'
    + '<span class="trust-pyramid-name">L' + level.level + ': ' + esc(level.name) + '</span>'
    + '<span class="trust-pyramid-count">' + total + '</span>'
    + buildMiniBar(donePct, openPct)
    + '</div>'
    + '</div>';
}
```

### Mini Health Bar (CSS linear-gradient approach)

```javascript
// Source: Derived from stacked bar patterns in data view
function buildMiniBar(donePct, openPct) {
  var poisonedPct = Math.max(0, 100 - donePct - openPct);
  var gradient = 'linear-gradient(to right,'
    + ' var(--trust-proved) 0% ' + donePct.toFixed(1) + '%,'
    + ' var(--trust-sorry) ' + donePct.toFixed(1) + '% ' + (donePct + openPct).toFixed(1) + '%,'
    + ' var(--trust-poisoned) ' + (donePct + openPct).toFixed(1) + '% 100%)';

  return '<div class="trust-mini-bar" style="background:' + gradient + '"></div>';
}
```

### Slide Panel CSS (matching existing drawer pattern)

```css
/* Source: Derived from .detail-drawer in components.js */
.trust-slide-scrim {
  display: none;
  position: fixed;
  top: 0; left: 0; right: 0; bottom: 0;
  background: var(--overlay-bg);
  z-index: 200;
}
.trust-slide-scrim.visible {
  display: block;
}
.trust-slide-panel {
  position: fixed;
  top: 0;
  right: 0;
  bottom: 0;
  width: 55%;
  background: var(--bg1);
  border-left: 1px solid var(--border);
  z-index: 210;
  transform: translateX(100%);
  transition: transform 300ms ease;
  overflow-y: auto;
  box-shadow: -4px 0 20px rgba(0,0,0,0.2);
}
.trust-slide-panel.open {
  transform: translateX(0);
}
```

### Event Delegation Pattern (avoiding listener leaks)

```javascript
// Source: Matches codebase event handling convention
// Single handler on the paradigm section container
document.getElementById('trust-hierarchy-section').addEventListener('click', function(e) {
  var levelEl = e.target.closest('.trust-pyramid-level');
  if (levelEl) {
    openTrustPanel(parseInt(levelEl.dataset.level, 10));
    return;
  }
  var phaseGroup = e.target.closest('.trust-phase-group-header');
  if (phaseGroup) {
    togglePhaseGroup(phaseGroup);
    return;
  }
  var declEntry = e.target.closest('.trust-decl-summary');
  if (declEntry) {
    toggleDeclDetail(declEntry);
    return;
  }
});
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| SVG-based funnel charts (D3-funnel, FunnelGraph.js) | CSS clip-path polygons | 2023+ (clip-path full support) | No SVG DOM overhead, simpler code, GPU-composited |
| JS-animated slide panels | CSS transform + transition | 2020+ | 60fps animation with no JS frame management |
| Per-element event listeners | Event delegation with closest() | Always best practice | Prevents memory leaks on dynamic content |

**Deprecated/outdated:**
- CSS border-trick triangles: Replaced by clip-path in all modern browsers. Do not use.
- jQuery slideToggle: Not applicable -- codebase is vanilla JS.

## Data Extension Requirement

### Current State of paradigm-data.json trust_hierarchy

| Level | count | has declarations[] | has by_phase | has by_status |
|-------|-------|--------------------|-------------|---------------|
| L0 | 3 | No (has `axioms[]` instead) | No | No |
| L1 | 326 | No | No | No |
| L2 | 586 | **No** -- MUST ADD | Yes | Yes |
| L3 | 49 | Yes (49 entries) | Yes | Yes |
| L4 | 0 | No | No | No |
| L5 | 2 | No | No | No |

### Required Extension to extract-paradigm-data.py

Add `declarations` arrays for L2, L4, and L5 (matching the existing L3 format: `{name, status, description}`). For L2, also include `difficulty` in the declaration entry since it is used in the three-level drill-down.

Estimated payload increase: L2 adds ~586 entries at ~60 bytes each = ~35KB. Total JSON grows from ~130KB to ~165KB -- well within budget.

For L0, rename `axioms` to `declarations` for consistency (or alias it in the renderer).

For L1 (Mathlib imports), no per-declaration drill-down is meaningful. Show the count and a descriptive note. The slide panel for L1 can list the Mathlib module imports if desired (already computed by `count_mathlib_imports()`).

### Declaration Entry Schema (for drill-down)

```json
{
  "name": "stones_theorem",
  "status": "open",
  "description": "Strongly continuous unitary group iff self-adjoint generator",
  "difficulty": "hard",
  "phase": "1"
}
```

Adding `difficulty` and `phase` to each entry enables sorting/filtering in the slide panel. `strategy`, `reference`, `blocks`, `blockedBy` are available in sorry-db but should NOT be shipped for all 586 entries (too large). Instead, the expanded detail view can cross-reference with `nodes[]` (150 entries already shipped) for the subset that has that metadata.

### Alternative: Use nodes[] for Drill-Down

The `nodes[]` array (150 graph-level entries) has richer metadata per node (blocks, blockedBy, contagion, integrity score). These are NOT individual declarations but file-level aggregates. They could serve as the "phase group" level in the three-level drill-down:

- Level header (from trust_hierarchy.levels[])
- Phase groups = nodes[] filtered by phase and grouped
- Individual declarations = declarations[] within the level

This gives the best of both worlds: nodes for the phase-group summaries, declarations for the individual items.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer (headless Chrome) + Node.js test runner |
| Config file | `tests/package.json` (Puppeteer already installed) |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js && python3 tests/test_paradigm_data.py` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| TRUST-01 | 6 trust levels render as pyramid with counts and color badges | smoke (DOM check) | `node tests/dashboard-smoke.js` (extend with paradigm-specific assertions) | Partial -- smoke test exists but lacks paradigm checks |
| TRUST-02 | Clicking a level shows declarations in slide panel | smoke (click + DOM check) | Same -- extend smoke test to click a pyramid level and verify panel opens | No -- needs new assertions |
| DATA-EXT | paradigm-data.json has declarations[] for L2 | unit | `python3 tests/test_paradigm_data.py` (extend with declarations check) | Partial -- test exists but may not check declarations |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js`
- **Per wave merge:** `node tests/dashboard-smoke.js && python3 tests/test_paradigm_data.py`
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] Extend `tests/dashboard-smoke.js` with paradigm-specific assertions: verify `.trust-pyramid-level` elements exist (6), verify click opens `.trust-slide-panel`
- [ ] Extend `tests/test_paradigm_data.py` with declarations check: verify L2 and L3 have `declarations` arrays with expected counts
- [ ] No new test files needed -- extend existing infrastructure

## Project Constraints (from CLAUDE.md)

- **Template literal escaping:** Use `\\u0027` not `\\'` for apostrophes in shell.js string literals. Failure causes blank page.
- **ES5 convention:** shell.js uses `var`, string concatenation with `+`, no arrow functions, no template literals.
- **File modification discipline:** All paradigm rendering goes in `shell.js`, all paradigm CSS goes in `paradigm.js`. No new files.
- **Dashboard smoke test:** Run `node tests/dashboard-smoke.js` before and after every dashboard edit.
- **SVG safety:** Never overwrite hand-crafted SVG files.
- **Event listener discipline:** 81 addEventListener vs 5 removeEventListener -- use event delegation to avoid making this worse.

## Open Questions

1. **L1 Mathlib drill-down: how granular?**
   - What we know: L1 count is 326 unique Mathlib imports. The extraction script counts them via grep.
   - What is unclear: Should the slide panel list all 326 import module names? Or just show the count with a note?
   - Recommendation: Show the count and a note ("326 unique Mathlib module imports"). Listing 326 module names adds clutter without insight. If desired later, the extraction script already has the data.

2. **"Poisoned" count per level -- where does it come from?**
   - What we know: The `by_status` field tracks `done`, `open`, `stuck`. Contagion data is in `axiom_health`, not in `trust_hierarchy.levels[].by_status`.
   - What is unclear: Whether the mini bar should show "poisoned" as a third segment derived from contagion-db cross-reference.
   - Recommendation: For the mini bar, use the three statuses available in `by_status`: done (green), open (amber), stuck (red). "Poisoned" (from contagion) is a separate concern addressed in Phase 7 (Axiom Health). Adding contagion cross-referencing here would require extending the extraction script further and mixing two data dimensions.

3. **How to indicate the currently-selected pyramid level?**
   - What we know: The slide panel opens for a specific level. The pyramid should visually indicate which level is active.
   - What is unclear: Border highlight? Brightness increase? Arrow indicator?
   - Recommendation: Add a CSS class `.trust-pyramid-level.active` with a brighter background (remove the `color-mix` transparency) and a subtle left-border or outline. Keep it simple.

## Sources

### Primary (HIGH confidence)
- `dashboard/src/html/shell.js` lines 6295-6346 -- renderParadigmContent, buildContentSection (Phase 3 output)
- `dashboard/src/styles/paradigm.js` -- full 215-line paradigm CSS (sections, skeleton, grid, trust colors)
- `dashboard/src/styles/theme.js` lines 158-164 -- `--trust-*` CSS custom properties (6 viridis colors)
- `dashboard/src/styles/components.js` lines 120-183 -- existing drawer/slide pattern
- `scripts/extract-paradigm-data.py` lines 234-350 -- classify_trust_level, extract_trust_hierarchy
- `.paradigm-data.json` -- actual data inspection (130KB, trust_hierarchy.levels[] structure)

### Secondary (MEDIUM confidence)
- [CSS clip-path on CSS-Tricks](https://css-tricks.com/almanac/properties/c/clip-path/) -- clip-path polygon syntax and browser support
- [CSS Slide Panel by CodyHouse](https://codyhouse.co/gem/css-slide-in-panel/) -- slide panel implementation pattern
- [MDN CSS transform](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/transform) -- translateX performance characteristics

### Tertiary (LOW confidence)
- None -- all findings verified against codebase or official docs.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all patterns verified against existing codebase code
- Architecture: HIGH -- pyramid (clip-path), slide panel (fixed + translateX), accordion (max-height) are all standard CSS patterns with codebase precedent
- Pitfalls: HIGH -- all 6 pitfalls derived from actual codebase issues (escaping, z-index, data gaps, mobile layout) documented in CLAUDE.md and STATE.md
- Data extension: HIGH -- verified exact JSON structure, counted entries, calculated payload increase

**Research date:** 2026-04-03
**Valid until:** 2026-05-03 (stable -- CSS patterns and codebase conventions unlikely to change)
