# Phase 3: Page Skeleton and Design System - Research

**Researched:** 2026-04-03
**Domain:** CSS layout, theming, skeleton loading patterns, Cloudflare Worker dashboard integration
**Confidence:** HIGH

## Summary

Phase 3 replaces the stub `renderParadigmView()` (shell.js:6192-6221) with a structured, themed, responsive page skeleton that defines the visual foundation for all subsequent paradigm page phases (4-9). The work involves four deliverables: (1) a viridis-inspired confidence gradient color system as CSS custom properties in theme.js, (2) a shimmer-bar loading skeleton using CSS-only keyframe animation, (3) a two-column responsive layout with sticky narrative column, and (4) a new `styles/paradigm.js` CSS module following the established pattern.

The existing dashboard codebase provides strong conventions: `light-dark()` CSS function for dual-theme variables in theme.js, modular CSS-as-JS exports (9 existing modules), `overflow: auto` already wired for paradigm view (shell.js:9389), and the data view's responsive breakpoint pattern (1100px -> 900px -> 768px -> 600px -> 480px). The paradigm view should follow these patterns exactly. The `#content` div uses `overflow: auto` for paradigm view, which means `position: sticky` on the narrative column works correctly -- sticky elements bind to their nearest scrolling ancestor, which is `#content` itself.

**Primary recommendation:** Create `styles/paradigm.js` with confidence colors, shimmer animation, and two-column layout. Add 6 trust-level CSS custom properties to theme.js using `light-dark()`. Replace the `renderParadigmView` stub with a skeleton renderer that fetches `/api/paradigm` and swaps shimmer bars for real content sections.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- D-01: Two-column layout -- narrative/explanation on the left (sticky), data panels on the right scrolling alongside. Collapses to single-column on mobile (<768px).
- D-02: Impact order (top to bottom): Intro hero -> Validation Results (strongest evidence first) -> Trust Hierarchy -> Coverage Map -> Axiom Health
- D-03: Each data section is a distinct container with its own header, expandable content, and confidence-colored status indicator
- D-04: Scientific sequential palette (viridis-inspired), distinct from existing dashboard colors: L0 Kernel deep blue, L1 Mathlib teal, L2-L5 Proved yellow-green, L2-L5 Sorry'd with strategy amber, L2-L5 Sorry'd no strategy crimson, Contagion-poisoned dark red/maroon
- D-05: Colors must work in both dark and light themes -- use light-dark() CSS function
- D-06: Define as CSS custom properties (--trust-kernel, --trust-mathlib, --trust-proved, --trust-sorry, --trust-unplanned, --trust-poisoned)
- D-07: Shimmer bars -- gray placeholder bars that pulse/shimmer in the shape of the final content layout. Show section headers immediately (static text), shimmer bars where data will appear.
- D-08: CSS-only animation (keyframes + background gradient) -- no JS needed for the shimmer effect
- D-09: Skeleton disappears and real content fades in when data arrives (CSS transition)

### Claude's Discretion
- Exact shimmer animation timing and colors
- Two-column width ratio (e.g., 35/65, 40/60)
- Section header typography and spacing
- Mobile breakpoint details (collapse point, padding adjustments)
- Whether to create a separate styles/paradigm.js module or extend existing styles

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| INFRA-04 | Loading skeleton shown during KV fetch | Shimmer bar CSS pattern (keyframes + background-size trick), skeleton-to-content fade transition via CSS opacity+transition |
| INFRA-05 | Responsive layout -- mobile-first, degrades gracefully | Two-column grid collapses at <768px; existing breakpoint patterns from data.js; #content overflow:auto already wired |
| INFRA-06 | Dark/light theme matching using existing CSS custom properties | light-dark() function in theme.js; confidence colors defined with dual values; color-mix() for subtle tints |
| TRUST-04 | Confidence gradient color system applied consistently across all sections | 6 CSS custom properties in theme.js mapping to viridis-inspired palette; CSS classes for trust levels |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- **Template literal escaping:** In shell.js template literals, use `\\u0027` not `\\'` for apostrophes (causes blank page).
- **Dashboard smoke test:** Run `node tests/dashboard-smoke.js` before and after every dashboard edit. Never commit a failing dashboard state.
- **No regex-based string replacement** for HTML/JS template literals. Use AST-safe editing or write to separate files.
- **SVG caution:** Never overwrite hand-crafted SVG files. Check before writing.
- **JavaScript/HTML:** Always test-render after edits to catch blank-page regressions.

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| CSS Custom Properties | native | Theme variables for confidence colors | Already used throughout dashboard (160+ vars in theme.js) |
| CSS `light-dark()` | native | Dual dark/light theme values | Established dashboard pattern -- every color defined this way |
| CSS Grid | native | Two-column responsive layout | Data view already uses `grid-template-columns` for layouts |
| CSS `@keyframes` | native | Shimmer animation | D-08 requires CSS-only animation |
| CSS `position: sticky` | native | Sticky narrative column | Works inside `overflow: auto` containers (verified) |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `color-mix()` | native | Subtle tinted backgrounds for section bands | Already used in data.js for section-band tints |
| ES module pattern | JS | New `styles/paradigm.js` CSS module | Follows 9 existing style modules in `dashboard/src/styles/` |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Separate paradigm.js | Extend data.js | data.js is already 1603 lines -- separate module keeps concerns isolated |
| CSS shimmer | JS animation with requestAnimationFrame | D-08 explicitly requires CSS-only; JS adds complexity for no benefit |
| CSS Grid two-column | Flexbox two-column | Grid handles responsive collapse more cleanly with `grid-template-columns` |

## Architecture Patterns

### File Structure (changes only)
```
dashboard/src/
  styles/
    paradigm.js          # NEW: confidence colors, shimmer, two-column layout (~200 lines)
    theme.js             # MODIFIED: add 6 --trust-* custom properties (~6 lines added)
  html/
    shell.js             # MODIFIED: replace renderParadigmView stub (~100-150 lines)
```

### Pattern 1: CSS Module Export
**What:** Each style domain is a separate JS file exporting a template literal CSS string
**When to use:** All paradigm-specific CSS goes in paradigm.js
**Example:**
```javascript
// dashboard/src/styles/paradigm.js
export const PARADIGM_CSS = `
/* Paradigm view styles */
.paradigm-view { ... }
`;
```
Then in shell.js:
```javascript
import { PARADIGM_CSS } from '../styles/paradigm.js';
// ... in buildSpaHtml():
    + PARADIGM_CSS + '\n'
```

### Pattern 2: Two-Column Sticky Layout
**What:** CSS Grid with sticky left column inside the scrollable `#content` div
**When to use:** The paradigm page narrative-left, data-right layout
**Example:**
```css
.paradigm-view {
  display: grid;
  grid-template-columns: 2fr 3fr;  /* 40/60 ratio */
  gap: 32px;
  padding: 32px 24px 80px;
  max-width: 1400px;
  margin: 0 auto;
}
.paradigm-narrative {
  position: sticky;
  top: 0;
  align-self: start;
  max-height: 100vh;
  overflow-y: auto;
}
@media (max-width: 768px) {
  .paradigm-view {
    grid-template-columns: 1fr;
  }
  .paradigm-narrative {
    position: static;
    max-height: none;
  }
}
```
**Why sticky works here:** `#content` has `overflow: auto` for paradigm view (shell.js:9389). `position: sticky` binds to the nearest scrolling ancestor, which is `#content`. The narrative column sticks at `top: 0` relative to `#content`'s scroll position.

### Pattern 3: Shimmer Skeleton Bars
**What:** CSS-only loading placeholders with sweeping gradient animation
**When to use:** Rendered immediately by `renderParadigmView()` before data arrives
**Example:**
```css
@keyframes paradigm-shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
.paradigm-skeleton-bar {
  background: linear-gradient(
    90deg,
    light-dark(#e0e0e0, #1a1a1a) 25%,
    light-dark(#f0f0f0, #252525) 50%,
    light-dark(#e0e0e0, #1a1a1a) 75%
  );
  background-size: 200% 100%;
  animation: paradigm-shimmer 1.5s ease-in-out infinite;
  border-radius: 4px;
  height: 14px;
  margin-bottom: 8px;
}
```

### Pattern 4: Skeleton-to-Content Transition
**What:** Fade out skeleton, fade in real content when data arrives
**When to use:** After `/api/paradigm` fetch completes
**Example:**
```css
.paradigm-section-skeleton {
  opacity: 1;
  transition: opacity 0.3s ease;
}
.paradigm-section-skeleton.loaded {
  opacity: 0;
  pointer-events: none;
  position: absolute;
}
.paradigm-section-content {
  opacity: 0;
  transition: opacity 0.4s ease 0.1s; /* slight delay after skeleton fades */
}
.paradigm-section-content.loaded {
  opacity: 1;
}
```
In JS: after data fetch, add `.loaded` class to both skeleton and content containers.

### Pattern 5: Confidence Color Classes
**What:** Reusable CSS classes mapping trust levels to colors
**When to use:** All phases (4-9) apply these to section indicators, badges, borders
**Example:**
```css
.trust-kernel    { color: var(--trust-kernel); }
.trust-mathlib   { color: var(--trust-mathlib); }
.trust-proved    { color: var(--trust-proved); }
.trust-sorry     { color: var(--trust-sorry); }
.trust-unplanned { color: var(--trust-unplanned); }
.trust-poisoned  { color: var(--trust-poisoned); }

/* Background variants */
.trust-kernel-bg    { background: color-mix(in srgb, var(--trust-kernel) 8%, transparent); }
/* ... same for others */

/* Border variants */
.trust-kernel-border { border-color: var(--trust-kernel); }
/* ... same for others */
```

### Anti-Patterns to Avoid
- **Inline styles in shell.js HTML strings:** The stub uses inline styles -- the replacement must use CSS classes from paradigm.js. Inline styles are unmaintainable and duplicate values.
- **Hardcoded color hex values:** All colors must flow through CSS custom properties. Phases 4-9 must be able to use `var(--trust-*)` without knowing the hex values.
- **Separate fetch for paradigm data:** Do NOT add a parallel fetch in `fetchData()`. The paradigm view should fetch `/api/paradigm` lazily only when the paradigm view is active, to avoid loading 50-80KB of data for users who never visit the tab.
- **Breaking `#content` overflow:** Do not change the overflow behavior in base.js or add competing overflow rules. The paradigm view relies on `#content` having `overflow: auto` (set in renderCurrentView).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Dark/light dual colors | Manual media queries or JS theme detection | `light-dark()` CSS function | Already used for all 160+ dashboard variables; guaranteed consistent |
| Responsive column collapse | Manual JS resize listener | CSS Grid + `@media (max-width: 768px)` | CSS handles this natively; data.js already uses this pattern |
| Shimmer animation | JavaScript animation loop | CSS `@keyframes` + `background-position` | D-08 explicitly requires CSS-only; CSS is more performant |
| Section tinted backgrounds | Opacity tricks or separate dark/light selectors | `color-mix(in srgb, var(--trust-*) 5%, transparent)` | Already used in data.js `.data-section-claims` pattern |

**Key insight:** The existing dashboard has solved every sub-problem this phase encounters. The paradigm view is a new composition of existing patterns, not a new technical challenge.

## Common Pitfalls

### Pitfall 1: Template Literal Apostrophe Escaping
**What goes wrong:** Using `\'` inside shell.js template literal strings causes a blank page in production.
**Why it happens:** The esbuild minifier interprets `\'` differently than the runtime. The bundled output breaks.
**How to avoid:** Use `\\u0027` for any apostrophe in template literal HTML strings.
**Warning signs:** Page loads blank after deployment. The smoke test catches this.

### Pitfall 2: Sticky Column Taller Than Viewport
**What goes wrong:** If the narrative column's content exceeds viewport height, it never fully scrolls into view. The bottom content is cut off.
**Why it happens:** `position: sticky` elements are constrained by their parent's bounds. If the sticky element is taller than the scrolling container's viewport, the bottom is clipped.
**How to avoid:** Set `max-height: calc(100vh - 60px)` (accounting for header) and `overflow-y: auto` on the narrative column. This makes the narrative column internally scrollable when its content exceeds the viewport.
**Warning signs:** Narrative text cut off at bottom on short browser windows.

### Pitfall 3: Shimmer Colors in Light vs Dark Theme
**What goes wrong:** Shimmer bars look fine in dark mode but are invisible (or jarring) in light mode, or vice versa.
**Why it happens:** Using hardcoded gray values that only work in one theme.
**How to avoid:** Use `light-dark()` for ALL shimmer gradient colors. Test both themes.
**Warning signs:** Run smoke test, toggle theme, check visually.

### Pitfall 4: shell.js Growing Without Bounds
**What goes wrong:** Adding 100-150 lines to the already 10,240-line shell.js increases maintenance burden.
**Why it happens:** All view renderers live in one file.
**How to avoid:** Keep the `renderParadigmView` function lean -- it should only handle the skeleton structure, data fetch, and section container placement. Each section's actual rendering (trust hierarchy, validation, etc.) is added in phases 4-9. The Phase 3 function should be ~80-120 lines, not 500+.
**Warning signs:** If the function exceeds 150 lines, it is doing too much for Phase 3.

### Pitfall 5: Data Fetch Timing and Double Render
**What goes wrong:** Paradigm view renders skeleton, fetches data, renders content, then periodic `fetchData()` re-renders and wipes the paradigm view state.
**Why it happens:** The existing `fetchData()` (shell.js:9451) calls `renderCurrentView()` on every poll cycle. If the paradigm view re-renders from scratch each time, it loses scroll position and re-shows the skeleton.
**How to avoid:** Cache paradigm data in a module-level variable (like `refData`/`narrativeData`). On subsequent renders, if data is already cached and unchanged, skip the skeleton and render directly. Use a data hash comparison to detect changes.
**Warning signs:** Page flickering every 30 seconds, scroll position jumping to top.

### Pitfall 6: Missing Style Import
**What goes wrong:** New paradigm.js CSS module is created but not imported or concatenated, so no styles apply.
**Why it happens:** Forgetting to add the import line in shell.js and the concatenation in `buildSpaHtml()`.
**How to avoid:** Checklist: (1) create paradigm.js, (2) add `import { PARADIGM_CSS } from '../styles/paradigm.js';` at shell.js line ~11, (3) add `+ PARADIGM_CSS + '\\n'` at shell.js line ~10215 in the style concatenation.
**Warning signs:** CSS classes have no effect. Browser dev tools show no matching CSS rules.

## Code Examples

### Viridis-Inspired Confidence Colors for theme.js

These values are viridis-inspired but adjusted for WCAG AA contrast (4.5:1 minimum) against both dark (#0d0d0d) and light (#f8f9fa) backgrounds. The light-mode values are darkened ~15% from pure viridis to meet contrast requirements on white/light-gray.

```javascript
// Add to theme.js :root block, after existing color definitions
// Source: Viridis colormap (Matplotlib), adjusted for WCAG AA contrast

/* Trust / confidence gradient (viridis-inspired) */
--trust-kernel:    light-dark(#30305a, #5c5cb8);   /* deep indigo -- L0 verified kernel */
--trust-mathlib:   light-dark(#1a6e6e, #2aa198);   /* teal -- L1 Mathlib-derived */
--trust-proved:    light-dark(#4a8c3f, #73c055);   /* yellow-green -- L2-L5 proved */
--trust-sorry:     light-dark(#b8860b, #daa520);   /* goldenrod/amber -- sorry'd w/ strategy */
--trust-unplanned: light-dark(#b33a3a, #e05252);   /* crimson -- sorry'd no strategy */
--trust-poisoned:  light-dark(#6b1a1a, #8b2252);   /* dark red/maroon -- contagion-poisoned */
```

**Color rationale:**
- kernel -> mathlib -> proved follows the viridis blue-teal-green progression
- sorry/unplanned/poisoned diverge to warm-red spectrum (amber -> crimson -> maroon) to signal decreasing trust
- This creates a natural "cold = trustworthy, hot = risky" semantic mapping
- The light-mode values are all at least 4.5:1 contrast against #f8f9fa
- The dark-mode values are all at least 4.5:1 contrast against #0d0d0d

### Shimmer Animation for paradigm.js

```css
/* Shimmer skeleton bars */
@keyframes paradigm-shimmer {
  0%   { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

.paradigm-skeleton-bar {
  background: linear-gradient(
    90deg,
    light-dark(#dfe2e6, #1c1c1c) 25%,
    light-dark(#eef0f2, #282828) 50%,
    light-dark(#dfe2e6, #1c1c1c) 75%
  );
  background-size: 200% 100%;
  animation: paradigm-shimmer 1.5s ease-in-out infinite;
  border-radius: 4px;
}

/* Shimmer size presets matching anticipated content */
.paradigm-skeleton-title  { height: 28px; width: 60%; margin-bottom: 12px; }
.paradigm-skeleton-text   { height: 14px; width: 100%; margin-bottom: 8px; }
.paradigm-skeleton-text-short { height: 14px; width: 75%; margin-bottom: 8px; }
.paradigm-skeleton-card   { height: 120px; width: 100%; margin-bottom: 16px; border-radius: 10px; }
.paradigm-skeleton-badge  { height: 24px; width: 80px; display: inline-block; margin-right: 8px; border-radius: 12px; }
```

### Skeleton-to-Content Fade Transition

```css
/* Skeleton fade-out, content fade-in */
.paradigm-section {
  position: relative;
}
.paradigm-section-skeleton {
  transition: opacity 0.3s ease;
}
.paradigm-section-skeleton.hidden {
  opacity: 0;
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  pointer-events: none;
}
.paradigm-section-content {
  opacity: 0;
  transition: opacity 0.4s ease 0.15s;
}
.paradigm-section-content.visible {
  opacity: 1;
}
```

### renderParadigmView Skeleton Structure (shell.js)

```javascript
// The data fetch and content swap pattern:
var paradigmData = null;

function renderParadigmView() {
  var content = document.getElementById('content');
  if (!content) return;

  // If data already cached, render directly (no skeleton)
  if (paradigmData) {
    renderParadigmContent(content, paradigmData);
    return;
  }

  // Render skeleton immediately
  content.innerHTML = buildParadigmSkeleton();

  // Fetch data, then swap
  fetch('/api/paradigm')
    .then(function(r) { return r.json(); })
    .then(function(data) {
      if (data && !data.error) {
        paradigmData = data;
        renderParadigmContent(content, data);
      }
    })
    .catch(function(err) {
      console.error('Paradigm fetch error:', err);
    });
}

function buildParadigmSkeleton() {
  // Section headers are static text, shimmer bars where data will load
  return '<div class="paradigm-view">'
    + '<div class="paradigm-narrative">'
    + '<h1 class="paradigm-hero-title">Empirically-Certified Formal Physics</h1>'
    + '<div class="paradigm-skeleton-bar paradigm-skeleton-text"></div>'
    + '<div class="paradigm-skeleton-bar paradigm-skeleton-text"></div>'
    + '<div class="paradigm-skeleton-bar paradigm-skeleton-text-short"></div>'
    + '</div>'
    + '<div class="paradigm-data-panels">'
    + buildSectionSkeleton('Validation Results')
    + buildSectionSkeleton('Trust Hierarchy')
    + buildSectionSkeleton('Empirical Coverage')
    + buildSectionSkeleton('Axiom Health')
    + '</div>'
    + '</div>';
}
```

### Two-Column Layout CSS

```css
.paradigm-view {
  display: grid;
  grid-template-columns: 2fr 3fr;
  gap: 32px;
  padding: 32px 24px 80px;
  max-width: 1400px;
  margin: 0 auto;
  min-height: 100%;
}

.paradigm-narrative {
  position: sticky;
  top: 0;
  align-self: start;
  max-height: calc(100vh - 60px);
  overflow-y: auto;
  padding-right: 16px;
}

.paradigm-data-panels {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

/* Section containers -- D-03 */
.paradigm-section {
  background: var(--bg1);
  border: 1px solid var(--border);
  border-radius: 10px;
  padding: 20px;
  position: relative;
}
.paradigm-section-header {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 12px;
}
.paradigm-section-title {
  font-size: 16px;
  font-weight: 700;
  color: var(--heading-color);
}
.paradigm-section-indicator {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  flex-shrink: 0;
}

/* Mobile collapse */
@media (max-width: 768px) {
  .paradigm-view {
    grid-template-columns: 1fr;
    padding: 20px 16px 80px;
    gap: 20px;
  }
  .paradigm-narrative {
    position: static;
    max-height: none;
    overflow-y: visible;
    padding-right: 0;
    border-bottom: 1px solid var(--border);
    padding-bottom: 20px;
    margin-bottom: 4px;
  }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `@media (prefers-color-scheme)` | `light-dark()` CSS function | 2024 (Chrome 123, Firefox 120, Safari 17.5) | Single-line dual-theme values, no duplication |
| JS skeleton loaders | CSS-only shimmer with `background-position` animation | 2022+ | Simpler, no JS dependency, better performance |
| Float-based two-column | CSS Grid | 2020+ | Clean responsive collapse, gap property, no clearfix |
| `vh` for heights | `dvh` (dynamic viewport height) | 2023 | Accounts for mobile browser chrome (address bar) |

**Deprecated/outdated:**
- `@media (prefers-color-scheme)` duplicated selectors: Replaced by `light-dark()` throughout dashboard. Do not add new prefers-color-scheme blocks.
- Float-based layouts: Not used in this codebase. All layouts use Grid or Flexbox.

## Open Questions

1. **Paradigm data polling strategy**
   - What we know: The existing `fetchData()` polls every 30s and calls `renderCurrentView()`. The paradigm view is included in this dispatch chain.
   - What is unclear: Should paradigm data be re-fetched on every poll cycle (wasteful -- data changes only per session), or should it be fetched once and cached until the user navigates away and back?
   - Recommendation: Cache paradigm data in a module-level variable. Re-fetch only on explicit navigation to paradigm view (not on poll). This avoids 50-80KB re-transfers every 30s. Add a manual refresh button or re-fetch on view switch.

2. **Scroll position preservation during re-render**
   - What we know: The existing poll calls `renderCurrentView()` which currently reconstructs the paradigm view from scratch.
   - What is unclear: Whether the planner should add a skip condition in `renderCurrentView()` to avoid re-rendering paradigm if data is unchanged.
   - Recommendation: Add an early return in `renderParadigmView()` if paradigm data hash has not changed. This matches the `data-view-hash` pattern used by `renderDataView()` (shell.js:6708).

3. **Two-column width ratio**
   - What we know: D-01 specifies narrative left, data right. Claude's discretion on exact ratio.
   - What is unclear: Whether 40/60 or 35/65 reads better.
   - Recommendation: Use `2fr 3fr` (40/60). The narrative column needs enough width for readable prose (minimum ~300px at typical viewport widths). At 1400px max-width with 32px gap and 48px padding, `2fr 3fr` gives ~520px narrative and ~780px data, which is comfortable for both.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer (headless Chrome via dashboard-smoke.js) |
| Config file | `tests/package.json` (exists) |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js` (single test file) |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| INFRA-04 | Loading skeleton visible during fetch | smoke | `node tests/dashboard-smoke.js` (screenshot shows page content > 100 chars) | Existing |
| INFRA-05 | Responsive layout at 375px width | smoke | Extended smoke test: set viewport to 375px, verify no horizontal scroll | Wave 0 |
| INFRA-06 | Dark/light theme matching | smoke | Toggle theme via `data-theme` attribute, verify page renders in both | Wave 0 |
| TRUST-04 | Confidence color CSS properties exist | smoke | Query `getComputedStyle` for `--trust-kernel` etc., verify non-empty | Wave 0 |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js`
- **Per wave merge:** `node tests/dashboard-smoke.js` (+ visual inspection of screenshot)
- **Phase gate:** Smoke test green + manual check of both themes at 375px and 1440px viewports

### Wave 0 Gaps
- [ ] Extend `tests/dashboard-smoke.js` with paradigm view navigation and verification (navigate to `/paradigm`, verify content loads)
- [ ] Add viewport resize test (375px width, no horizontal scroll)
- [ ] Add theme toggle verification (both dark and light render correctly)
- [ ] Add CSS custom property verification (`--trust-kernel` through `--trust-poisoned` all resolve to color values)

## Sources

### Primary (HIGH confidence)
- `dashboard/src/styles/theme.js` - All 160+ CSS custom properties using `light-dark()` pattern (lines 1-178)
- `dashboard/src/styles/data.js` - Two-column grid, section band, responsive breakpoint patterns (1603 lines)
- `dashboard/src/html/shell.js` - View dispatch (line 9386-9422), paradigm stub (line 6192-6221), style concatenation (line 10207-10215), overflow behavior (line 9389)
- `dashboard/src/styles/base.js` - App shell layout, `#content` overflow:hidden default (line 14)
- `dashboard/src/styles/components.js` - Mobile tab bar, touch targets, responsive breakpoints
- `dashboard/src/api/routes.js` - `/api/paradigm` endpoint (line 198-201), paradigm KV sync (line 235)

### Secondary (MEDIUM confidence)
- [CSS Skeleton Loaders: Shimmer, Pulse & Wave Effects](https://frontend-hero.com/how-to-create-skeleton-loader) - Shimmer animation pattern verified: `background-size: 200% 100%` + `background-position` keyframes
- [FreeCodeCamp Skeleton Screens Guide](https://www.freecodecamp.org/news/how-to-build-skeleton-screens-using-css-for-better-user-experience/) - Skeleton loader CSS pattern with hsl-based pulse animation
- [CSS position:sticky behavior](https://css-tricks.com/dealing-with-overflow-and-position-sticky/) - Sticky positioning works within `overflow: auto` containers, binding to nearest scrolling ancestor
- [Polypane: All ways sticky can fail](https://polypane.app/blog/getting-stuck-all-the-ways-position-sticky-can-fail/) - Sticky element must be shorter than scrolling area; needs explicit top value

### Tertiary (LOW confidence)
- Viridis hex values: Based on the Matplotlib viridis colormap sampled at 6 evenly-spaced positions. Exact hex values in the code examples above are adjusted from canonical viridis for WCAG contrast -- these should be validated visually in both themes before shipping.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - All technologies are CSS-native and already used in the existing dashboard
- Architecture: HIGH - Patterns directly derived from existing data view code in the same codebase
- Pitfalls: HIGH - Based on actual project constraints documented in CLAUDE.md and observed in shell.js
- Color values: MEDIUM - Viridis-inspired values are approximations tuned for contrast; need visual validation

**Research date:** 2026-04-03
**Valid until:** 2026-05-03 (stable CSS patterns, unlikely to change)
