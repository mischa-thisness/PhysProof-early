# Technology Stack: Dashboard Overhaul

**Project:** PhysProof Dashboard v2.0 — Responsive, Themed, Performant
**Researched:** 2026-03-19
**Overall confidence:** HIGH (verified against Cloudflare docs, MDN, caniuse, and source analysis of `dashboard/src/index.js`)

## Current State Analysis

The dashboard is a **single 5367-line ES module** (`dashboard/src/index.js`) deployed as a Cloudflare Worker via `make deploy` (Cloudflare API + 1Password). Key metrics:

| Metric | Value | Limit | Headroom |
|--------|-------|-------|----------|
| Raw size | 615 KB | 64 MB | Abundant |
| Gzipped size | 290 KB | 3 MB (free) / 10 MB (paid) | Abundant |
| Startup time | < 1s (estimated) | 1s | Acceptable |
| CSS custom properties | 14 defined in `:root` | n/a | Good foundation |
| `@media` queries | 7 total, fragmented | n/a | Needs consolidation |
| `@keyframes` animations | 15+ (including 3 ant swarm, rainbow, spinner) | n/a | Performance concern |
| ARIA attributes | 8 total (modals + search + 1 graph node) | n/a | Minimal, needs expansion |
| `Cache-Control` headers | 3 routes (RSS, reports, diagrams) | n/a | SPA HTML has no caching |

**Bundle size is not the constraint.** At 290 KB gzipped against a 3 MB limit, there is ample room. The real constraints are: no build step, no bundler, single-file deployment via `make deploy`, and the Worker 1-second startup limit.

## Recommended Stack

No new dependencies. No frameworks. No build tools. Every recommendation below uses **native browser APIs and CSS features** that work within the existing vanilla JS + Cloudflare Worker architecture.

### Theming: CSS Custom Properties + `light-dark()` + `color-scheme`

| Technology | Browser Support | Purpose | Why |
|------------|----------------|---------|-----|
| CSS Custom Properties (`:root` vars) | 97%+ (Baseline 2017) | Theme token layer: `--bg`, `--text`, `--accent`, etc. | Already in use (14 vars). Extend to full semantic token set covering all hardcoded colors. |
| `color-scheme` property | 96%+ (Baseline 2020) | Declare supported color schemes on `:root` | Tells the browser "this page supports light and dark" -- browser automatically adjusts scrollbars, form controls, default colors. |
| `light-dark()` CSS function | 96%+ (Chrome 123, Firefox 120, Safari 17.5) | Inline light/dark values without media queries | Eliminates duplicate rulesets. Write `color: light-dark(#222, #ccc)` instead of two `@media (prefers-color-scheme)` blocks. Baseline Widely Available Nov 2026. |
| `prefers-color-scheme` media query | 97%+ | System preference detection | Respects OS-level dark/light choice. Already works as the default path; manual toggle overrides via `data-theme` attribute on `<html>`. |
| `localStorage` | Universal | Persist user's manual theme choice | Tiny (~10 bytes). Read synchronously before first paint to prevent FOUC (flash of unstyled content). |

**Confidence:** HIGH -- `light-dark()` verified on caniuse at 96%+ global support as of March 2026. The `color-scheme` property is confirmed on MDN as Baseline 2020.

**Architecture:**

```css
:root {
  color-scheme: light dark;
  /* Semantic tokens -- light-dark() picks automatically */
  --bg:      light-dark(#fafafa, #0d0d0d);
  --bg1:     light-dark(#f0f0f0, #111);
  --bg2:     light-dark(#e8e8e8, #1a1a1a);
  --border:  light-dark(#ddd, #222);
  --text:    light-dark(#222, #ccc);
  --text2:   light-dark(#555, #888);
  --text3:   light-dark(#777, #666);
  /* Accent colors stay the same in both themes */
  --green:   #1D9E75;
  --amber:   #BA7517;
  --red:     #E24B4A;
  --blue:    #185FA5;
}
/* Manual override via toggle */
html[data-theme="dark"]  { color-scheme: dark; }
html[data-theme="light"] { color-scheme: light; }
```

**Why not a CSS class toggle with duplicate rulesets?** Because `light-dark()` eliminates the need for any `@media (prefers-color-scheme)` blocks or `.dark-mode` class overrides for colors. A single declaration per property. The manual toggle sets `color-scheme: dark` or `color-scheme: light` on `<html>`, which flips all `light-dark()` values.

**SVG theming caveat:** SVG elements in the graph use hardcoded hex fills (e.g., `fill="#0c0c0c"`, `fill="#eee"`). These must be changed to use CSS custom properties via `fill="var(--bg)"` where SVG is inline HTML, or by passing theme-aware color values from the JS `renderGraph()` function for string-built SVG.

### Responsive Layout: CSS Grid + Container Queries + Consolidated Breakpoints

| Technology | Browser Support | Purpose | Why |
|------------|----------------|---------|-----|
| CSS Grid (existing) | 97%+ | Page-level layout scaffolding | Already used (`.main` grid). Extend to handle graph/live/learn view responsive reflow. |
| CSS Container Queries (`@container`) | 96%+ (Chrome 105+, Firefox 110+, Safari 16+) | Component-level responsive adaptation | The graph panel, detail panel, live feed, and session list should adapt to *their container's width*, not the viewport. This makes the components work correctly whether in a 2-column or 1-column layout. |
| Consolidated media query breakpoints | Universal | 3-tier layout (mobile/tablet/desktop) | Replace the current 7 fragmented `@media` queries with 3 clear tiers. |

**Confidence:** HIGH -- Container queries verified on caniuse at 96%+ global coverage. CSS Grid already in production use.

**Breakpoint strategy:**

| Tier | Breakpoint | Layout | Graph Behavior |
|------|-----------|--------|----------------|
| Mobile | `< 640px` | Single column, stacked panels | Compact graph (smaller nodes, no labels), swipe-scrollable |
| Tablet | `640px - 1024px` | 2-column: graph + detail OR live split | Medium graph, detail as overlay/drawer |
| Desktop | `> 1024px` | Full 3-column for graph view; 2-column for live view | Full graph with all labels, persistent detail panel |

**Current problem:** The graph view uses `.main-3col { grid-template-columns: 220px 1fr 280px }` which collapses badly. The live view uses `.main { grid-template-columns: 1fr 1fr }`. Neither adapts well below 800px. The fix is:

```css
/* Graph view */
.main-3col {
  display: grid;
  grid-template-columns: 1fr;  /* Mobile: stack everything */
}
@media (min-width: 640px) {
  .main-3col { grid-template-columns: 1fr 280px; }  /* Tablet: graph + detail */
}
@media (min-width: 1024px) {
  .main-3col { grid-template-columns: 220px 1fr 280px; }  /* Desktop: full 3-col */
}
```

**Container queries for detail panel:**

```css
.detail-panel { container-type: inline-size; }
@container (max-width: 250px) {
  .detail-grid { grid-template-columns: 1fr; }  /* Stack key/value pairs */
}
```

### SVG Animation Performance: GPU-Compositable Properties + `prefers-reduced-motion`

| Technology | Browser Support | Purpose | Why |
|------------|----------------|---------|-----|
| CSS `transform` + `opacity` animations | Universal | GPU-composited SVG animation | These two properties are the only ones reliably promoted to GPU compositor layers. Chrome 89+ hardware-accelerates SVG `transform`/`opacity` animations by default. |
| `prefers-reduced-motion` media query | 97%+ | Disable or reduce animations for vestibular disorder users | WCAG 2.1 requirement (SC 2.3.3). Over 70 million people worldwide have vestibular disorders. |
| `will-change: transform` (targeted) | Universal | Hint GPU layer promotion | Currently applied to ant elements. Must be applied sparingly -- each `will-change` creates a new compositor layer consuming GPU memory. |

**Confidence:** HIGH -- GPU compositing behavior verified via Chrome developer documentation and MDN.

**Current performance problems and fixes:**

1. **`rainbow-flow` animation** (line 968): Animates `stroke-dashoffset` continuously on SVG paths. `stroke-dashoffset` triggers **repaint** on every frame, not GPU compositing. However, Chromium 89+ hardware-accelerates most SVG CSS animations. The real concern is that the animation runs on *all* rainbow edges simultaneously, even when they are `display: none`.
   - **Fix:** Use `animation-play-state: paused` instead of `display: none` for hidden edges. When an edge is shown, set `animation-play-state: running`. This avoids the browser recalculating animation state when toggling visibility.

2. **`node-spin-color` animation** (line 967): Cycles through 6 `fill` colors via `steps(1)`. Color changes trigger repaint.
   - **Fix:** Replace with `opacity` pulsing on a pre-colored element, or use a rotating SVG element (`transform: rotate()`) instead. Both are GPU-compositable.

3. **Ant swarm animations** (lines 1203-1340): Three 115-130 second animations with `will-change: left, opacity, transform`. Animating `left` triggers **layout** recalculation every frame (the most expensive operation).
   - **Fix:** Replace `left: X%` with `transform: translateX(X%)`. The ant position can be expressed entirely in transforms. This moves the animation off the main thread onto the GPU compositor. Remove `will-change: left` and keep only `will-change: transform, opacity`.

4. **`proven-glow` animation** (line 966): Animates `stroke-width` -- triggers layout.
   - **Fix:** Use `opacity` pulsing on a pre-sized glow element instead, or accept the repaint cost (this animation runs on few elements).

5. **Reduced motion support:**
```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}
```

### Code Architecture: Logical Module Separation (No Bundler)

| Technology | Purpose | Why |
|------------|---------|-----|
| ES module `import` within Worker | Split into logical files | Workers support ES module format natively. The deploy script uploads a single file, but development can use multiple files concatenated or using Wrangler's module bundling. |
| Wrangler module bundling | Bundle multiple JS files into single Worker at deploy time | Wrangler 4.x automatically bundles `import`/`export` statements. No separate build tool needed. |
| KV-stored templates | Move large inline content (essays, SVG templates) to KV | The FUN100_MD and CRAZY200_MD essays are 360 lines of template literal taking ~25 KB. Store in KV, fetch on demand. |

**Confidence:** HIGH for module separation; MEDIUM for KV template storage (adds latency for first load).

**Recommended file structure:**

```
dashboard/src/
  index.js          # Entry point: route dispatch, auth, API handlers
  html.js           # SPA HTML shell, CSS, meta tags
  graph.js           # Graph rendering (SVG generation, layout, interaction)
  live.js            # Live feed view rendering
  learn.js           # Learn view rendering
  theme.js           # Theme tokens, toggle logic
  cache.js           # Cache-Control helpers, Cache API usage
  utils.js           # Shared utilities (markdown renderer, escape, etc.)
```

**Deploy mechanism change:** The current `deploy-dashboard.sh` uploads `index.js` as a single `-F "index.js=@$WORKER_FILE"` form part. With Wrangler module bundling, this must change to either:
- (a) Let Wrangler bundle the modules and upload the resulting single file, OR
- (b) Use the multi-part upload API to send multiple module files

**Recommendation:** Use Wrangler's built-in bundling via `npx wrangler deploy` for local development, but keep the `make deploy` script working by having it upload the Wrangler-bundled output. Alternative: concatenate files with a simple shell script if avoiding Wrangler for deploy.

**IMPORTANT: Do NOT use Workers Static Assets** for the SPA HTML. Static Assets require a directory-based deployment model that conflicts with the current single-file API upload via `make deploy`. The HTML must remain inline in the Worker to support dynamic server-side rendering (injecting KV data, generating RSS, etc.).

### Accessibility: ARIA Patterns for Interactive SVG Graph

| Technology | Browser Support | Purpose | Why |
|------------|----------------|---------|-----|
| `role="img"` on `<svg>` | Universal | Declare the graph SVG as an image to screen readers | The graph SVG is informational, not a standalone document. |
| `<title>` + `<desc>` in SVG | Universal | Provide accessible name and description | Screen readers announce the SVG's title when focused. |
| `role="button"` + `tabindex="0"` on nodes | Universal | Make graph nodes keyboard-focusable and interactive | Already partially implemented on line 3107. Extend to all interactive elements. |
| `aria-label` on nodes | Universal | Provide node name to screen readers | Already partially implemented. Extend with status info: "Fock Space - 3 sorries remaining". |
| `aria-live="polite"` on detail panel | Universal | Announce detail panel updates when node selected | When a user selects a node, the detail panel updates. Screen readers need to be told. |
| `aria-expanded` on collapsible sections | Universal | Indicate open/closed state of expandable UI elements | Session list items, modal triggers. |
| `:focus-visible` styling | 96%+ | Show focus ring only for keyboard navigation, not mouse clicks | Prevents visual clutter for mouse users while maintaining keyboard accessibility. |
| Skip link | Universal | Bypass navigation and jump to main content | Standard a11y pattern for keyboard users. |

**Confidence:** HIGH -- ARIA patterns verified via W3C WAI-ARIA 1.3 (March 2026 Editor's Draft) and MDN.

**Keyboard navigation for the graph:**

```javascript
// On the SVG container, handle arrow keys to navigate between nodes
svgEl.addEventListener('keydown', function(e) {
  if (e.key === 'ArrowRight' || e.key === 'ArrowLeft' ||
      e.key === 'ArrowUp' || e.key === 'ArrowDown') {
    e.preventDefault();
    // Navigate to spatially adjacent node
    navigateToAdjacentNode(e.key);
  }
  if (e.key === 'Enter' || e.key === ' ') {
    e.preventDefault();
    // Select/activate the focused node
    selectNode(focusedNodeId);
  }
});
```

### Caching: Worker Cache API + Cache-Control Headers

| Technology | Purpose | Why |
|------------|---------|-----|
| `Cache-Control` response headers | Browser and CDN caching for SPA HTML and API responses | Currently only 3 routes have `Cache-Control`. The SPA HTML response (the biggest payload) has no caching at all. |
| Workers Cache API (`caches.default`) | Edge-level caching within Cloudflare's network | Cache expensive KV reads (state, sessions, blueprints) at the edge. Reduces KV read operations and latency. |
| `stale-while-revalidate` pattern (manual) | Serve stale content while fetching fresh in background | Workers Cache API doesn't natively support `stale-while-revalidate` directive, but the pattern can be implemented manually. |
| `ETag` / `If-None-Match` | Conditional requests for API state | The sorry-db state changes infrequently (once per session ~30min). Return 304 Not Modified when nothing changed. |

**Confidence:** HIGH -- Cache API limits and behavior verified via Cloudflare official docs.

**Recommended caching strategy:**

| Route | Current | Recommended | Rationale |
|-------|---------|-------------|-----------|
| `GET /` (SPA HTML) | No caching | `Cache-Control: public, max-age=60, stale-while-revalidate=300` | HTML is static between deploys. 60s freshness with 5-min stale grace. |
| `GET /api/state` | No caching | Edge cache 30s via Cache API + `ETag` | State changes only when sessions sync. Edge cache avoids KV reads. |
| `GET /api/events` | No caching | `Cache-Control: public, max-age=10` | Events change more frequently during active sessions. |
| `GET /rss` | `max-age=300` | Keep as-is | Already reasonable. |
| `GET /api/reports/*` | `max-age=300` | `max-age=3600` (1 hour) | Reports are static audit results. |
| `GET /api/diagrams/*` | `max-age=3600` | Keep as-is | Already reasonable. |
| CDN font (Google Fonts) | Controlled by Google | Add `font-display: swap` to CSS import | Already using `display=swap` in URL. Verify it's working. |

**Edge caching implementation:**

```javascript
// In the Worker fetch handler, for GET /api/state:
const cache = caches.default;
const cacheKey = new Request(request.url, { method: 'GET' });
let response = await cache.match(cacheKey);
if (response) return response;

// ... fetch from KV, build response ...
response = new Response(body, {
  headers: {
    'Content-Type': 'application/json',
    'Cache-Control': 'public, max-age=30',
    'ETag': `"${computeHash(body)}"`,
  }
});
// Cache at the edge (non-blocking)
ctx.waitUntil(cache.put(cacheKey, response.clone()));
return response;
```

### Font Loading Optimization

| Technology | Purpose | Why |
|------------|---------|-----|
| `font-display: swap` | Show fallback font immediately, swap when loaded | Already implied by the Google Fonts `display=swap` URL parameter. Prevents invisible text. |
| `<link rel="preconnect">` | Early connection to Google Fonts servers | Already present (line 887). Good. |
| System font stack fallback | Ensure readable text before web font loads | Already configured: `'JetBrains Mono', 'SF Mono', 'Fira Code', monospace`. The fallback chain is good. |
| Consider self-hosting JetBrains Mono | Eliminate third-party dependency on Google Fonts | OPTIONAL. Would remove the Google Fonts request entirely, but adds ~100-200 KB to the Worker or requires KV storage. Not worth it unless Google Fonts latency becomes a measured problem. |

**Confidence:** HIGH -- Font loading best practices verified via web.dev and MDN.

### OpenGraph Meta Tags

| Technology | Purpose | Why |
|------------|---------|-----|
| `<meta property="og:*">` tags | Rich link previews on social platforms (Twitter, Slack, Discord) | Currently no OG tags. Links to physproof.thisness.us show as plain URLs with no preview. |
| `<meta name="twitter:*">` tags | Twitter/X-specific card format | Twitter uses its own meta tags alongside OG. |

**Implementation:**

```html
<meta property="og:title" content="PhysProof: Yang-Mills Mass Gap">
<meta property="og:description" content="Live dashboard tracking formal proof progress toward the Yang-Mills existence and mass gap problem in Lean 4. 202 theorems proved, 122 remaining.">
<meta property="og:type" content="website">
<meta property="og:url" content="https://physproof.thisness.us/">
<meta property="og:image" content="https://physproof.thisness.us/api/diagrams/dependency-graph">
<meta name="twitter:card" content="summary_large_image">
```

**Dynamic counts:** The `og:description` should include current sorry/proved counts. Since the Worker renders HTML server-side, it can inject live counts from KV into the meta tags. This is a significant advantage of the Worker architecture over static hosting.

**Confidence:** HIGH -- OG meta tag format is well-established and universal.

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Theming | `light-dark()` + `color-scheme` | CSS class toggle (`.dark-mode`) with duplicate rulesets | `light-dark()` is a single declaration per property. Class toggle requires every color to be defined twice. More code, more maintenance, more bugs. |
| Responsive | Container queries + consolidated media queries | Media queries only | Container queries make components self-contained. The detail panel should adapt to its own width, not the viewport. Media queries still needed for page-level layout. |
| SVG animation | CSS `transform` + `opacity` only | SMIL animation / Web Animations API / JS `requestAnimationFrame` | CSS animations on `transform`/`opacity` are GPU-composited automatically. SMIL is deprecated. Web Animations API adds complexity for no benefit. rAF is needed only for dynamic/interactive animations (already used for the stickbug). |
| Code splitting | Wrangler module bundling | Workers Service Bindings (multiple Workers) | Over-engineered. Service Bindings are for microservice architectures. This is a single dashboard that should stay as one Worker. Module bundling gives code organization without operational complexity. |
| Code splitting | Wrangler module bundling | Workers Static Assets | Static Assets require directory-based deployment and don't support dynamic HTML rendering. The SPA HTML is dynamically generated with KV data injection. |
| Caching | Workers Cache API (`caches.default`) | Cloudflare Cache Rules / Page Rules | Page Rules are deprecated (2026). Cache Rules work but can't do per-route logic as flexibly as the Cache API within the Worker itself. |
| Build tool | None (Wrangler handles bundling) | esbuild / Rollup / Vite | Adding a build tool contradicts the "no build step" constraint. Wrangler 4.x uses esbuild internally for module resolution. No separate tool needed. |
| Framework | None (vanilla JS) | Preact / Lit / Alpine.js | Project constraint: "No framework". The dashboard is already working. Adding a framework would require a full rewrite for no proportional benefit. |

## Anti-Recommendations (What NOT to Add)

| Do NOT Add | Why |
|------------|-----|
| React / Svelte / Vue | Project constraint. The vanilla JS architecture is fine for this complexity level. |
| Tailwind CSS | Requires a build step. The existing CSS custom properties approach is sufficient. |
| PostCSS / Sass | Requires a build step. CSS nesting is now natively supported (96%+ browsers). |
| esbuild / Rollup / Vite as separate tools | Wrangler's built-in bundler handles module resolution. Adding another tool adds complexity. |
| GSAP / Framer Motion / anime.js | Animation library overhead for simple CSS animations. The fix is to use GPU-friendly CSS properties, not to add a library. |
| Polyfills for `light-dark()` or container queries | 96%+ browser support means polyfills aren't needed. The fallback path (dark theme only, as today) is acceptable for the <4% of browsers that don't support these features. |
| Workers Static Assets | Incompatible with the existing `make deploy` API upload pattern and dynamic HTML rendering. |
| Self-hosted fonts (as default approach) | Google Fonts CDN is faster (globally distributed, likely already cached in user's browser from other sites). Only self-host if measured latency is a problem. |

## Installation

No new packages to install. All changes are to `dashboard/src/index.js` (or the split module files) using native browser APIs and CSS features.

```bash
# Development (unchanged)
cd dashboard && npx wrangler dev

# Deployment (unchanged)
make deploy

# If adopting module splitting with Wrangler bundling:
cd dashboard && npx wrangler deploy --dry-run --outdir bundled/
# Then update deploy-dashboard.sh to upload bundled/index.js instead
```

## Sources

### Official Documentation (HIGH confidence)
- [Cloudflare Workers Limits](https://developers.cloudflare.com/workers/platform/limits/) -- 3 MB gzip (free), 10 MB gzip (paid), 1s startup
- [Cloudflare Workers Cache API](https://developers.cloudflare.com/workers/runtime-apis/cache/) -- `caches.default`, `put`/`match`/`delete`
- [Cloudflare Workers Static Assets](https://developers.cloudflare.com/workers/static-assets/) -- directory-based asset serving
- [Cloudflare Workers Best Practices](https://developers.cloudflare.com/workers/best-practices/workers-best-practices/) -- module splitting, service bindings
- [MDN: prefers-color-scheme](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-color-scheme)
- [MDN: light-dark()](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/color_value/light-dark)
- [MDN: CSS Container Queries](https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Containment/Container_queries)
- [MDN: prefers-reduced-motion](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion)
- [MDN: CSS and JavaScript animation performance](https://developer.mozilla.org/en-US/docs/Web/Performance/Guides/CSS_JavaScript_animation_performance)
- [Chrome: Hardware-accelerated animation capabilities](https://developer.chrome.com/blog/hardware-accelerated-animations) -- SVG GPU compositing since Chromium 89
- [W3C: WAI-ARIA 1.3](https://w3c.github.io/aria/) -- March 2026 Editor's Draft
- [W3C: SVG Accessibility/ARIA roles for charts](https://www.w3.org/wiki/SVG_Accessibility/ARIA_roles_for_charts)
- [web.dev: CSS color-scheme-dependent colors with light-dark()](https://web.dev/articles/light-dark)
- [web.dev: Optimize web fonts](https://web.dev/learn/performance/optimize-web-fonts)
- [web.dev: Best practices for fonts](https://web.dev/articles/font-best-practices)

### Browser Support Data (HIGH confidence)
- [caniuse: light-dark()](https://caniuse.com/mdn-css_types_color_light-dark) -- 96%+ global
- [caniuse: CSS Container Queries](https://caniuse.com/css-container-queries) -- 96%+ global
- [web-platform-dx: light-dark() feature explorer](https://web-platform-dx.github.io/web-features-explorer/features/light-dark/)

### Architecture and Performance (MEDIUM confidence)
- [Smashing Magazine: CSS GPU Animation](https://www.smashingmagazine.com/2016/12/gpu-animation-doing-it-right/) -- `transform`/`opacity` are the safe GPU properties
- [CSS-Tricks: Dark Mode Complete Guide](https://css-tricks.com/a-complete-guide-to-dark-mode-on-the-web/)
- [A11Y Collective: Implementing Accessible SVG Elements](https://www.a11y-collective.com/blog/svg-accessibility/)
- [LogRocket: Container queries in 2026](https://blog.logrocket.com/container-queries-2026/)
- [W3C: WCAG 2.1 SC 2.3.3 Animation from Interactions](https://www.w3.org/WAI/WCAG21/Understanding/animation-from-interactions.html)

### Source Code Analysis (HIGH confidence)
- `dashboard/src/index.js` -- 5367 lines, 615 KB raw, 290 KB gzipped
- `dashboard/wrangler.toml` -- ES module format, single KV binding
- `scripts/deploy-dashboard.sh` -- Cloudflare API upload, single-file deployment
