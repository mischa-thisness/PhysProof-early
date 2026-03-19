# Architecture Patterns: Dashboard Overhaul

**Domain:** Cloudflare Worker single-page application restructuring
**Researched:** 2026-03-19

## Current Architecture Analysis

The dashboard is a single 5367-line `dashboard/src/index.js` Cloudflare Worker deployed as an ES module via `make deploy` (Cloudflare API + 1Password, NOT wrangler). It contains:

| Section | Lines | Content |
|---------|-------|---------|
| Embedded essays | 1-361 | `FUN100_MD`, `CRAZY200_MD` template literals (~500 lines of prose) |
| Worker fetch handler | 362-834 | API routes, CORS, KV reads/writes, RSS, analytics GQL |
| `defaultState()` + SVG constants | 836-873 | Logo SVG, Alffa SVG as string concatenation |
| SPA HTML `<head>` + CSS | 878-1549 | All styles inline in a template literal (~670 lines CSS) |
| HTML body + modals | 1550-1715 | 10 modal definitions, video popups, privacy policy |
| Client-side JS | 1716-5210 | ~3500 lines: state management, graph rendering, markdown parser, search, analytics |
| Deploy | via `scripts/deploy-dashboard.sh` | curl to CF API, also syncs CLAUDE.md + Lean files + blueprints to KV |

### Current Data Flow

```
Client loads / or /live or /learn
  |
  +--> Worker serves SPA_HTML (single HTML string with all CSS+JS inline)
  |
  +--> Client JS calls /api/state?include=sessions,events,sysmetrics
  |     |
  |     +--> Worker reads KV keys: current-state, sessions, history, events, etc.
  |     +--> Returns aggregated JSON
  |
  +--> Client renders view (graph/live/learn) into #content div
  |
  +--> Polls /api/state every 15-60s (adaptive: faster when active)
  |
  +--> Client calls /api/references, /api/fun100, etc. on demand

Sync scripts (server-side):
  push-dashboard.sh --> POST /api/sync (sorry-db, audit, build status)
  push-dashboard.sh --> POST /api/session (journal entries)
  emit.sh           --> POST /api/event (live activity events)
```

### Key Constraints (Non-Negotiable)

1. **Single deployed file.** Cloudflare Worker deploys a single JS file. Multi-file source is fine, but it must bundle to one output.
2. **No framework.** Vanilla JS, no React/Vue/Svelte. PROJECT.md explicitly scopes this out.
3. **`make deploy` unchanged.** The deploy script reads `dashboard/src/index.js` and uploads it via curl. If we use a build step, the output must land at that path (or the deploy script must be updated to read from `dist/`).
4. **ES module format.** Worker uses `export default { async fetch() {} }` syntax.
5. **Size limit.** Free plan: 3 MB compressed, 64 MB uncompressed. Current file is ~250KB uncompressed -- well within limits even after restructuring.
6. **KV bindings.** The Worker accesses `env.PHYSPROOF` KV namespace and `env.SYNC_KEY`, `env.CF_ANALYTICS_TOKEN` secrets.

## Recommended Architecture

### Build Pipeline: esbuild Concatenation

Introduce `esbuild` as a zero-config bundler that concatenates multiple source files into a single Worker output. This is the standard approach for Cloudflare Workers with multi-file source.

```
dashboard/
  src/
    index.js              <-- entry point (Worker fetch handler only)
    content/
      essays.js           <-- FUN100_MD, CRAZY200_MD exports
    styles/
      theme.js            <-- CSS custom properties, theme logic
      base.js             <-- Reset, typography, layout
      graph.js            <-- Graph view styles
      live.js             <-- Live view styles
      learn.js            <-- Learn view styles
      components.js       <-- Modals, tooltips, search, detail panel
      animations.js       <-- Ant swarm, spinners, rainbow effects
      responsive.js       <-- All @media queries consolidated
    views/
      graph.js            <-- renderGraphView, renderGraph, renderDetail, renderLegend
      live.js             <-- renderLiveView, event rendering, sysmetrics widget
      learn.js            <-- renderLearnView, document loading
    lib/
      markdown.js         <-- renderMd, inlineMd, renderMarkdownToHtml, inlineMarkdown
      search.js           <-- performSearch, showSearchResults, clearSearch
      analytics.js        <-- showAnalytics, loadAnalytics, renderAnalytics, drawAnalyticsChart
      state.js            <-- Global state (appData, NODES, selectedNode, etc.)
      helpers.js          <-- relTime, esc, escHtml, trunc, fmtDuration
      graph-layout.js     <-- buildNodes, mergeApiData, getNodeStyle, layout algorithm
      svg-assets.js       <-- LOGO_SVG, ALFFA_SVG, stonesRockSVG
    api/
      routes.js           <-- All API route handlers extracted from fetch()
      cors.js             <-- CORS headers, auth helper
    html/
      shell.js            <-- SPA_HTML skeleton (head, body shell, modal containers)
      privacy.js          <-- PRIVACY_HTML
  dist/
    index.js              <-- esbuild output (what gets deployed)
  esbuild.config.js       <-- Build config
  package.json            <-- Add esbuild dev dependency + build script
```

**Why esbuild:** It is what Wrangler uses internally. Sub-millisecond bundling. Zero config for this use case. Produces a single ES module output. No runtime overhead -- it just concatenates and tree-shakes at build time.

**Build command:**
```bash
npx esbuild src/index.js --bundle --format=esm --outfile=dist/index.js --minify-syntax
```

**Deploy script change:** Update `WORKER_FILE` from `dashboard/src/index.js` to `dashboard/dist/index.js`, and run the build command first. Or add a `prebuild` step to `make deploy`.

### Component Boundaries

| Component | Responsibility | Communicates With |
|-----------|---------------|-------------------|
| `src/index.js` | Worker entry point, route dispatch | `api/routes.js`, `html/shell.js` |
| `api/routes.js` | All `/api/*` handlers, KV reads/writes | `env.PHYSPROOF` KV, `api/cors.js` |
| `html/shell.js` | Generates the full SPA HTML string | All `styles/*.js`, `content/essays.js` |
| `styles/theme.js` | CSS custom property definitions for both themes | Consumed by `html/shell.js` |
| `views/graph.js` | Graph rendering, node interaction, detail panel | `lib/state.js`, `lib/graph-layout.js` |
| `views/live.js` | Live feed, journals, sysmetrics | `lib/state.js`, `lib/helpers.js` |
| `views/learn.js` | Learn page, report viewer | `lib/state.js`, `lib/markdown.js` |
| `lib/state.js` | Centralized mutable state + data fetching | All views read/write through it |
| `lib/markdown.js` | Two markdown renderers (full + inline) | Used by views and modals |
| `lib/search.js` | Semantic search across sorry-db | `lib/state.js`, DOM |
| `lib/analytics.js` | Analytics modal + chart drawing | `/api/analytics`, DOM |

### Data Flow (Unchanged)

The data flow between server and client remains identical. The restructuring is purely organizational -- the Worker still serves SPA_HTML as a single response, and the client JS still polls `/api/state`. No new endpoints, no new data sources.

```
[esbuild bundles src/**/*.js] --> dist/index.js --> deploy-dashboard.sh --> CF API

Client request --> Worker.fetch()
  |
  +--> /api/* --> api/routes.js handlers --> KV reads/writes --> JSON response
  |
  +--> / | /live | /learn --> html/shell.js builds SPA_HTML --> HTML response
       (SPA_HTML contains all CSS from styles/*.js and all JS from views/*.js + lib/*.js)
```

## Integration Points: New vs Modified

### New Files (Create)

| File | Purpose | Dependencies |
|------|---------|-------------|
| `esbuild.config.js` | Build configuration | None (standalone) |
| `src/styles/theme.js` | CSS custom properties + theme toggle | None |
| `src/styles/responsive.js` | Consolidated media queries | `theme.js` (uses CSS vars) |
| Every other `src/**/*.js` | Extracted from current monolith | Interdependent |

### Modified Files

| File | Change | Risk |
|------|--------|------|
| `scripts/deploy-dashboard.sh` | Change `WORKER_FILE` path to `dist/index.js`, add build step | LOW -- one line change + one added line |
| `Makefile` | Add `build-dashboard` target, update `deploy` to depend on it | LOW |
| `dashboard/package.json` | Add `esbuild` devDependency, add `build` script | LOW |
| `dashboard/wrangler.toml` | Update `main` to `dist/index.js` (for `wrangler dev`) | LOW |

### Unchanged (Must Preserve)

- All `/api/*` endpoint signatures and behavior
- KV key names and data schemas
- `push-dashboard.sh`, `emit.sh`, and other sync scripts
- Authentication via `X-Sync-Key` header
- RSS feed at `/feed.xml`
- Client-side SPA routing (popstate, VIEW_IDS)

## Patterns to Follow

### Pattern 1: CSS Custom Properties for Theming

**What:** Define all colors as CSS custom properties on `:root` (light) and `[data-theme="dark"]` (or `@media (prefers-color-scheme: dark)`), with a JS toggle that persists to `localStorage`.

**When:** Every color reference in the CSS.

**Current state:** The dashboard already uses CSS custom properties (`--bg`, `--text`, `--green`, etc.) but only defines dark values. This is the perfect foundation -- extend it, don't replace it.

**Implementation:**
```css
/* Default: light theme */
:root {
  --bg: #fafafa; --bg1: #ffffff; --bg2: #f5f5f5;
  --border: #e0e0e0; --text: #333; --text2: #666; --text3: #999;
  --green: #1D9E75; --amber: #BA7517; --red: #E24B4A;
  --blue: #185FA5; --purple: #534AB7; --coral: #D85A30;
  --pink: #993556; --gray: #5F5E5A; --cyan: #0891b2;
}

/* Dark theme override */
[data-theme="dark"] {
  --bg: #0d0d0d; --bg1: #111; --bg2: #1a1a1a;
  --border: #222; --text: #ccc; --text2: #888; --text3: #666;
  /* Accent colors stay the same or get slight brightness bumps */
}

/* System preference fallback (when no explicit choice) */
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --bg: #0d0d0d; --bg1: #111; --bg2: #1a1a1a;
    --border: #222; --text: #ccc; --text2: #888; --text3: #666;
  }
}
```

**JS toggle (inline in `<head>` to prevent FOUC):**
```javascript
// In <head> before any CSS loads:
(function() {
  var saved = localStorage.getItem('theme');
  if (saved) {
    document.documentElement.setAttribute('data-theme', saved);
  } else if (window.matchMedia('(prefers-color-scheme: light)').matches) {
    document.documentElement.setAttribute('data-theme', 'light');
  } else {
    document.documentElement.setAttribute('data-theme', 'dark');
  }
})();
```

**Priority cascade:** `localStorage` > system preference > dark (default).

**Why dark default:** The existing dashboard is dark-themed. All users have seen it dark. Making dark the default preserves the existing experience while adding light as an option.

### Pattern 2: Progressive Mobile Layout Collapse

**What:** Use CSS Grid with named areas that reflow at breakpoints. The graph view's 2-column layout (`graph-wrap` + `right-sidebar`) becomes a stacked layout on mobile with the detail panel as a bottom drawer.

**Breakpoints (consolidated from current inconsistent set):**

| Breakpoint | Layout | Rationale |
|------------|--------|-----------|
| >= 1200px | Full: graph + sidebar (detail + lessons) | Desktop, current default |
| 900-1199px | Compact: graph + narrower sidebar | Tablet landscape |
| 600-899px | Stacked: graph on top, sidebar below | Tablet portrait |
| < 600px | Single column, bottom drawer for detail | Phone |

**Current problems:**
- 9 different `@media` queries at inconsistent breakpoints (600, 640, 700, 800, 900)
- Mobile queries use `!important` extensively to override inline styles
- Graph view blank space on left due to hardcoded layout coordinates
- Detail panel has no mobile-optimized interaction pattern

**Solution:**
```css
.main-layout {
  display: grid;
  grid-template-columns: 1fr;
  grid-template-areas: "graph" "detail";
  height: 100%;
  overflow: hidden;
}

@media (min-width: 900px) {
  .main-layout {
    grid-template-columns: 1fr 380px;
    grid-template-areas: "graph detail";
  }
}
```

**Mobile detail panel as bottom drawer:**
On mobile, clicking a graph node slides up a bottom sheet (40vh max) rather than scrolling to a separate section. This preserves the graph context while showing details. Implementation: `position: fixed; bottom: 0; transform: translateY(100%); transition: transform 0.3s;` with a class toggle.

### Pattern 3: Animation Performance Budget

**What:** Audit every CSS animation and apply a strict performance budget: GPU-composited properties only (transform, opacity), no continuous animations on hidden elements, `will-change` only on actively animating elements.

**Current offenders:**

| Animation | Issue | Fix |
|-----------|-------|-----|
| `rainbow-flow` | Animates `stroke-dashoffset` continuously on ALL SVG edge paths | Only animate on hover or for critical-path edges |
| `node-spin-color` | Cycles `fill` on nodes (triggers repaint per frame) | Replace with `filter: hue-rotate()` (composited) or remove |
| 3 ant swarm keyframes | 120s+ durations, `will-change` on 3 elements permanently | Use `requestAnimationFrame` + `IntersectionObserver` to pause when off-screen, remove `will-change` when idle |
| `proven-glow` | Animates `stroke-width` (geometry change, triggers layout) | Replace with `filter: drop-shadow()` or `opacity` animation |
| `node-pulse` | Opacity animation on planned nodes | Fine (GPU composited) -- keep |
| `pulse-dot` | Opacity animation on sysmetrics dots | Fine -- keep |
| Logo sparks | One-shot animation on click | Fine -- keep |
| Stones Rock SVG | 40+ animated SVG circles with `<animate>` | Only render when learn view is active; remove from DOM otherwise |

**Performance budget rule:** No more than 5 continuously-running CSS animations at any time. All others must be triggered by interaction or visibility.

**Reduced-motion support:**
```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}
```

### Pattern 4: Extracting CSS as JS String Modules

**What:** Since the Worker must serve CSS inline in the HTML response, CSS cannot be separate files at runtime. Instead, extract CSS into JS modules that export template literal strings, which get concatenated into `SPA_HTML` at build time.

**Example:**
```javascript
// src/styles/base.js
export const BASE_CSS = `
* { margin: 0; padding: 0; box-sizing: border-box; }
html { height: 100%; overflow: hidden; }
body {
  background: var(--bg); color: var(--text);
  font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace;
  height: 100vh; overflow: hidden;
  display: flex; flex-direction: column;
}
`;

// src/styles/theme.js
export const THEME_CSS = `
:root { --bg: #fafafa; --bg1: #fff; ... }
[data-theme="dark"] { --bg: #0d0d0d; --bg1: #111; ... }
@media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) { ... } }
`;

// src/html/shell.js
import { BASE_CSS } from '../styles/base.js';
import { THEME_CSS } from '../styles/theme.js';
// ...
export const SPA_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<style>${THEME_CSS}${BASE_CSS}${GRAPH_CSS}${LIVE_CSS}${COMPONENT_CSS}${RESPONSIVE_CSS}</style>
...`;
```

esbuild inlines all of this at build time. The deployed Worker is still a single file with all CSS as template literals -- exactly like today, but the source is organized.

### Pattern 5: Accessibility Layer

**What:** Add ARIA attributes, keyboard navigation, and focus management systematically.

**Critical gaps:**
- Graph nodes have no `role`, `aria-label`, or keyboard focus
- Modals lack `aria-labelledby`, focus trapping
- Navigation links have no `aria-current`
- No skip-to-content link
- Search results have no live region announcements

**Implementation approach:** Add `role="button" tabindex="0" aria-label="${node.label}"` to graph node SVG elements. Add `aria-labelledby` to all modals (already have `role="dialog"`). Add `role="navigation"` to nav bar. Add `aria-live="polite"` to search results container.

## Anti-Patterns to Avoid

### Anti-Pattern 1: Runtime Module Loading

**What:** Using dynamic `import()` or fetch-based code splitting in the Worker.

**Why bad:** Cloudflare Workers execute in a single-file context. There is no filesystem to load from at runtime. The bundler must resolve all imports at build time.

**Instead:** Static imports only. esbuild resolves everything to a single output file.

### Anti-Pattern 2: Separate CSS Files

**What:** Trying to serve CSS as a separate HTTP response (e.g., `/styles.css`).

**Why bad:** The Worker serves HTML for all non-API routes. Adding CSS routes means adding route handlers, cache headers, and an extra HTTP round-trip. The current inline approach is actually correct for this architecture -- it means zero additional requests.

**Instead:** Keep CSS inline in the HTML template literal. Organize it as separate JS modules that export strings. esbuild concatenates them at build time.

### Anti-Pattern 3: Heavy Client-Side Theme Switching

**What:** Rewriting DOM styles or toggling classes on hundreds of elements when the theme changes.

**Why bad:** Causes layout thrashing and visible flicker. CSS custom properties cascade automatically.

**Instead:** Toggle a single `data-theme` attribute on `<html>`. All styles that reference `var(--bg)` etc. update automatically via the cascade. Zero DOM manipulation needed beyond the one attribute change.

### Anti-Pattern 4: Generating SVG Graph Server-Side

**What:** Moving graph rendering to the Worker (server-side rendering).

**Why bad:** The Worker has 10ms CPU time on the free plan (though we may be on paid). Graph layout with 57+ nodes, edge routing, and responsive reflow is compute-intensive. It also prevents interactive features (hover, click, zoom).

**Instead:** Keep graph rendering client-side. The Worker sends data (sorry-db), the client renders the SVG.

### Anti-Pattern 5: Breaking the Extract into Too Many Files

**What:** Creating 50+ tiny files with 20 lines each for maximum granularity.

**Why bad:** Navigation overhead during development. Import graphs become complex. Each file has boilerplate. The cognitive load of finding code increases.

**Instead:** Target 15-20 files, each 150-400 lines. Group by functional area, not by individual function. The graph view is one file. The live view is one file. All helpers are one file.

## Suggested Build Order

The restructuring has internal dependencies. This is the recommended order:

### Phase 1: Build Pipeline + File Extraction (No behavior changes)

**Goal:** Split the monolith into files, add esbuild, verify the output is byte-identical (or functionally identical) to the current single file.

1. **Add esbuild** to `package.json`, create `esbuild.config.js`
2. **Extract `api/routes.js`** -- the Worker's server-side handlers. This is the cleanest cut: they have no dependencies on client-side code.
3. **Extract `content/essays.js`** -- the two essay constants. Trivial cut.
4. **Extract `lib/svg-assets.js`** -- logo, alffa, stones rock SVGs. Trivial cut.
5. **Extract `html/shell.js`** and `html/privacy.js` -- the HTML template generators.
6. **Extract `lib/helpers.js`** -- utility functions.
7. **Extract all CSS into `styles/*.js`** -- one file per view + shared.
8. **Extract `lib/state.js`** -- global state variables.
9. **Extract remaining client JS** into `views/` and `lib/` modules.
10. **Update deploy script** to build first, deploy from `dist/`.
11. **Verify:** Deploy, confirm all views work, compare API responses.

**Dependency:** None. This is the foundation.
**Risk:** LOW. Pure refactoring with no behavior change.

### Phase 2: Dark/Light Theming

**Goal:** Add `data-theme` toggling with CSS custom properties. Existing dark theme becomes `[data-theme="dark"]`, new light values added to `:root`.

1. **Audit all color references** in CSS. Replace any remaining hardcoded colors (e.g., `#0d0d0d` in inline styles) with `var()` references.
2. **Define light theme values** for every custom property.
3. **Add system preference detection** (`prefers-color-scheme` media query).
4. **Add toggle button** in header nav.
5. **Add FOUC prevention script** in `<head>`.
6. **Handle SVG graph colors** -- node fills, edge strokes, phase colors all need to be theme-aware.
7. **Test:** Both themes on all three views.

**Dependency:** Phase 1 (files must be split to work on CSS modules independently).
**Risk:** MEDIUM. SVG graph colors and inline styles are the tricky parts. The graph rendering functions hardcode colors like `#222`, `#191919` etc. These must all route through CSS custom properties or theme-aware JS constants.

### Phase 3: Mobile Responsiveness

**Goal:** Consolidate media queries, add bottom-drawer detail panel, fix graph layout blank space.

1. **Consolidate breakpoints** to 4 clean tiers (600/900/1200).
2. **Remove all `!important`** overrides by restructuring CSS specificity.
3. **Implement bottom drawer** for mobile detail panel.
4. **Fix graph viewBox** -- the blank space on the left comes from hardcoded `offX` and node positions that don't account for the container width properly.
5. **Test on real devices** (or responsive mode in dev tools).

**Dependency:** Phase 1 (responsive CSS is in its own module). Benefits from Phase 2 (theme variables simplify responsive overrides).
**Risk:** MEDIUM. Graph layout reflow is the most complex part -- the existing responsive graph code (lines 2731-2800) already handles reflow but has edge cases.

### Phase 4: Animation Performance

**Goal:** Reduce CPU usage from continuous animations. Add `prefers-reduced-motion` support.

1. **Replace `node-spin-color`** (fill cycling) with `filter: hue-rotate()` or remove entirely.
2. **Throttle `rainbow-flow`** -- only animate visible/hovered edges.
3. **Gate ant swarm** behind visibility check + reduced-motion.
4. **Remove `will-change`** from idle elements.
5. **Add `prefers-reduced-motion` media query** to disable all non-essential animations.
6. **Lazy-render Stones Rock SVG** -- only create the DOM when learn view is active.

**Dependency:** Phase 1 (animations are in their own CSS module).
**Risk:** LOW-MEDIUM. Removing animations might affect the visual identity. The ant swarm in particular is a beloved feature -- throttle, don't remove.

### Phase 5: Accessibility

**Goal:** ARIA attributes, keyboard navigation, focus management.

1. **Add ARIA labels** to all interactive SVG elements.
2. **Add keyboard navigation** to graph nodes (arrow keys, Enter to select).
3. **Add focus trapping** to modals.
4. **Add skip-to-content link**.
5. **Add `aria-live` regions** for dynamic content (search results, live feed).
6. **Add `aria-current="page"`** to active nav link.

**Dependency:** Phase 3 (mobile drawer needs focus management too). Phase 2 (theme toggle needs ARIA).
**Risk:** LOW. Additive changes, no existing behavior modified.

### Phase 6: SEO + Polish

**Goal:** OpenGraph tags, font loading optimization, final cleanup.

1. **Add OG meta tags** -- title, description, image (static screenshot or generated).
2. **Optimize font loading** -- `font-display: swap` is already set via Google Fonts URL, but consider self-hosting JetBrains Mono subset.
3. **Self-host DOMPurify + KaTeX** -- inline them or load from the Worker itself (eliminate CDN dependencies for privacy and reliability).
4. **Cache headers** for HTML response.

**Dependency:** All previous phases complete.
**Risk:** LOW.

### Phase Dependency Graph

```
Phase 1 (Build Pipeline + Split)
  |
  +---> Phase 2 (Theming)
  |       |
  |       +---> Phase 5 (Accessibility)
  |
  +---> Phase 3 (Mobile)
  |       |
  |       +---> Phase 5 (Accessibility)
  |
  +---> Phase 4 (Animation Perf)
  |
  +---> Phase 6 (SEO + Polish) [depends on all above]
```

Phases 2, 3, and 4 can be worked in parallel after Phase 1 is complete. Phase 5 should follow 2 and 3. Phase 6 is cleanup.

## Scalability Considerations

| Concern | Current (5.4K lines) | After split (15-20 files) | If dashboard grows to 10K+ lines |
|---------|---------------------|---------------------------|-----------------------------------|
| Build time | N/A (no build) | <100ms (esbuild) | <200ms |
| Deploy size | ~250KB | ~250KB (esbuild produces same output) | Watch 3MB free limit |
| Dev experience | Scroll to find code | Navigate by file | Consider view-per-directory |
| CSS conflicts | All in one scope | Still global (template literals) | Consider BEM or data- scoping |
| Graph rendering | ~60 nodes, fast | Same | If >200 nodes, consider virtual viewport |
| Theme flicker | N/A | FOUC prevention in `<head>` | None if script stays inline |

## Sources

- [Cloudflare Workers Limits](https://developers.cloudflare.com/workers/platform/limits/) -- 3MB free, 10MB paid, 10ms/5min CPU
- [Cloudflare Workers Bundling](https://developers.cloudflare.com/workers/wrangler/bundling/) -- esbuild is the default bundler
- [Cloudflare Workers Custom Builds](https://developers.cloudflare.com/workers/wrangler/custom-builds/) -- custom build step configuration
- [CSS-Tricks Dark Mode Guide](https://css-tricks.com/a-complete-guide-to-dark-mode-on-the-web/) -- custom properties + system preference + localStorage cascade
- [MDN prefers-color-scheme](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-color-scheme) -- system theme detection
- [whitep4nth3r: Best theme toggle](https://whitep4nth3r.com/blog/best-light-dark-mode-theme-toggle-javascript/) -- localStorage > system > default cascade
- [MDN CSS Grid Common Layouts](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_grid_layout/Realizing_common_layouts_using_grids) -- responsive grid patterns
- [O'Reilly SVG Performance](https://oreillymedia.github.io/Using_SVG/extras/ch19-performance.html) -- GPU-composited properties, animation budgets
- [Chrome Hardware-Accelerated Animations](https://developer.chrome.com/blog/hardware-accelerated-animations) -- transform/opacity are composited, fill/stroke trigger repaint
- PhysProof `dashboard/src/index.js` -- current source (5367 lines)
- PhysProof `scripts/deploy-dashboard.sh` -- current deploy pipeline
- PhysProof `.planning/PROJECT.md` -- project constraints and requirements
