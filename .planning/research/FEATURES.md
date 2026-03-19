# Feature Research: Dashboard Overhaul

**Domain:** Responsive data dashboard for a Lean4 formal proof project (Cloudflare Worker, vanilla JS, ~5400 lines)
**Researched:** 2026-03-19
**Confidence:** HIGH (standard web platform features; all recommendations verified against MDN docs, Cloudflare official docs, and W3C specs)

## Feature Landscape

### Table Stakes (Users Expect These)

Features users assume exist. Missing these = dashboard feels broken or dated.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| **Mobile-responsive layout** | Over 50% of web traffic is mobile. A dashboard that requires horizontal scrolling or hides content on phones is unusable. The graph view currently collapses to single-column at 800px but the SVG graph itself does not resize or become touch-navigable. | MEDIUM | Three views to handle (graph, live, learn). Graph view is the hardest -- an SVG with 57 nodes needs pan/zoom on touch screens. Live and learn views are text-heavy and respond well to simple column stacking. Currently 9 `@media` queries exist but they mostly hide elements (`display: none`) rather than reflowing content. |
| **`prefers-reduced-motion` support** | WCAG 2.1 SC 2.3.3 requires respecting motion preferences. Currently 14+ `@keyframes` animations run continuously (rainbow-flow, node-spin-color, 3 ant swarm animations with 120s+ durations, pulse-dot, proven-glow, node-pulse). Users with vestibular disorders or on battery-constrained devices are harmed. | LOW | A single `@media (prefers-reduced-motion: reduce) { *, *::before, *::after { animation-duration: 0.01ms !important; animation-iteration-count: 1 !important; transition-duration: 0.01ms !important; } }` block covers the nuclear case. Finer-grained: keep functional animations (loading spinners) but disable decorative ones (ants, rainbow). |
| **Dark/light theme toggle** | Dark mode is the default (hardcoded `#0d0d0d`). Users in bright environments or with certain visual impairments need a light option. System preference detection (`prefers-color-scheme`) is baseline; a manual toggle with persistence is expected. | MEDIUM | CSS custom properties already exist (`:root { --bg: #0d0d0d; --bg1: #111; --text: #ccc; ... }`) -- 20+ variables defined. Adding a light theme means defining a second set of values and toggling via `[data-theme="light"]` on `:root`. Manual toggle state persists in `localStorage`. The SVG graph colors (hardcoded hex in JS-generated SVG strings) are the hard part -- they bypass CSS variables. |
| **OpenGraph meta tags** | Links shared on Slack, Discord, Twitter, or Mastodon currently show no preview image, title, or description. For a public-facing project dashboard, this is a missed opportunity every time someone shares the URL. | LOW | Four required tags: `og:title`, `og:type`, `og:url`, `og:image`. Plus `og:description`, `twitter:card`, `twitter:title`, `twitter:description`. The `og:image` should be a 1200x628 static image (can be stored in KV or served as a static route). Implementation is 10-15 lines of HTML in the `<head>`. Per-route OG tags (different for `/`, `/live`, `/learn`) add modest complexity. |
| **Keyboard navigation for graph nodes** | Interactive SVG nodes already have `role="button"` and `tabindex="0"` (found in the code), but there is no `keydown` event handler for Enter/Space activation or arrow-key traversal between nodes. Screen reader users can tab to nodes but cannot activate them. | LOW-MEDIUM | Add `keydown` listener on SVG nodes: Enter/Space triggers the same click handler. Arrow keys for spatial navigation within the graph require a neighbor map (which already exists as edge data). Focus indicator styling (`:focus-visible` outline on nodes). |
| **ARIA labels on interactive elements** | Only 3 elements have ARIA attributes: the search input (`aria-label`), SVG nodes (`aria-label`, `role="button"`), and modal overlays (`role="dialog"`, `aria-modal`). Navigation links, stat widgets, event feed items, and panel controls have no ARIA roles or labels. | LOW | Systematic pass: `role="navigation"` on nav, `aria-label` on icon-only buttons, `role="status"` on live-updating stats, `aria-live="polite"` on the event feed for screen reader announcements, `role="tabpanel"` on view containers. |
| **Fix SVG animation CPU spike** | `rainbow-flow` animates `stroke-dashoffset` continuously on SVG paths. `node-spin-color` cycles fill colors via keyframes. Three ant animations use `will-change` with 120s+ durations. On devices with limited CPU (phones, older laptops), this causes visible jank and battery drain. Users expect a smooth, responsive dashboard. | MEDIUM | Multiple strategies: (1) `prefers-reduced-motion` (see above) eliminates the problem for users who opt in. (2) Pause animations when the tab is not visible (`document.visibilitychange`). (3) Replace `stroke-dashoffset` animation with `transform: translateX()` which is GPU-composited. (4) Reduce ant animation complexity -- 3 ants with 50+ keyframe steps each is excessive. (5) Use `requestAnimationFrame` for JS-driven animations instead of CSS infinite loops. |

### Differentiators (Competitive Advantage)

Features that set this dashboard apart from a typical project status page. Not required, but demonstrate craft.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| **Touch-optimized graph interaction** | Pan and pinch-to-zoom on the SVG dependency graph on mobile. Most project dashboards either disable the graph on mobile or show a static image. An interactive touch graph is distinctive. | MEDIUM-HIGH | Requires implementing touch event handlers for pan (single finger drag) and zoom (pinch gesture via touch distance delta). The SVG `viewBox` attribute controls the visible region. Current graph uses absolute pixel coordinates for nodes; a `viewBox` transform layer enables pan/zoom without changing node positions. Libraries like `panzoom` exist but add ~5KB; vanilla implementation is ~100 lines. |
| **Smooth theme transition** | Instead of a hard swap between dark/light, CSS transitions on `background-color` and `color` properties (200-300ms) create a polished feel. Most dashboards snap between themes. | LOW | Add `transition: background-color 0.3s, color 0.3s, border-color 0.3s` to key elements. Must exclude SVG elements (SVG fill/stroke transitions can cause repaint storms on large graphs). |
| **View-specific caching headers** | Currently only RSS, reports, and diagrams have `Cache-Control` headers. The main SPA HTML response has none, meaning every page load hits the Worker cold. Adding `Cache-Control: public, s-maxage=60, stale-while-revalidate=300` on the HTML response means CDN-edge caching with background revalidation. | LOW | 1-2 lines per route. Data API endpoints (`/api/state`, `/api/events`) should have shorter TTLs (10-30s) since they carry live data. Static assets (font CSS, KaTeX CSS) should have long TTLs (1 day+). The SPA itself changes only on deploy, so moderate caching is safe. |
| **Font loading optimization** | Currently loads JetBrains Mono (4 weights: 400, 500, 600, 700) from Google Fonts, plus KaTeX CSS and DOMPurify from jsDelivr CDN. Three external origins means three DNS lookups + three TLS handshakes before first meaningful paint. `preconnect` hints exist but the font itself blocks rendering. | LOW-MEDIUM | (1) Add `&display=swap` to the Google Fonts URL (already present via `display=swap` param). (2) Subset to only the weights actually used (400 and 600 cover 95% of usage). (3) Consider self-hosting the font WOFF2 file via Cloudflare KV or R2 to eliminate the Google Fonts round-trip. (4) Add `<link rel="preload">` for the critical font file. |
| **Per-route OpenGraph tags** | Different OG tags for `/` (graph -- "57 modules, 202 proved"), `/live` (activity -- "live proof session feed"), `/learn` (education -- "learn formal verification"). Most dashboards use a single global OG tag set. | LOW | The Worker already routes by pathname. Add a small lookup table mapping paths to OG metadata. The `og:image` can be a single shared image or per-view screenshots stored in KV. |
| **Responsive typography with `clamp()`** | Use `font-size: clamp(10px, 1.2vw, 13px)` for body text so font sizes scale smoothly between mobile and desktop without discrete breakpoint jumps. The current fixed 11px body font is too small on large screens and about right on mobile. | LOW | Pure CSS, no JS. Apply to body font-size, heading sizes, and stat numbers. The graph SVG text sizes are set in JS and need separate handling (scale with viewBox zoom rather than CSS). |
| **Code splitting via ES modules** | The 5367-line, 600KB single file is difficult to maintain and review. Splitting into logical modules (routes, graph renderer, live view, learn view, theme, analytics) improves developer experience. Cloudflare Workers support ES module format and Wrangler bundles automatically via esbuild. | HIGH | This is the most impactful architectural change. Wrangler's default bundling via esbuild supports `import`/`export` natively. Split into: `index.js` (router + fetch handler), `html.js` (SPA shell + CSS), `graph.js` (SVG generation), `live.js` (event feed), `learn.js` (educational content), `theme.js` (dark/light), `essays.js` (Fun-100-Done, Crazy-200-Done -- 160+ lines of embedded prose). The Worker stays as one deployment unit; it is just organized across files. **Risk:** Existing deploy via `make deploy` (direct Cloudflare API, not `wrangler deploy`) needs updating to handle multi-file or pre-bundle step. |

### Anti-Features (Commonly Requested, Often Problematic)

Features that seem good but create problems in this context.

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| **Framework migration (React/Svelte/Vue)** | "5400 lines of vanilla JS is unmaintainable" | Introduces a build step, node_modules, bundler config, framework runtime overhead, and framework-version churn. The current vanilla JS is actually well-structured (clear function boundaries, consistent patterns). The real problem is that it is in one file, not that it lacks a framework. Cloudflare Workers have a 3MB compressed limit (free plan) -- frameworks eat into this budget. | Split into ES modules (code splitting). Keep vanilla JS. The Worker size limit and no-build-step constraint make frameworks a poor fit. |
| **Client-side routing library** | "Add proper SPA routing" | The current `navigateTo()` + `history.pushState` + `popstate` listener is already a fully functional client-side router in ~30 lines. Adding a library (page.js, navaid, etc.) adds bytes for no capability gain. | Keep the existing router. It handles 3 views, URL sync, and back/forward navigation correctly. |
| **Service Worker for offline** | "Make it work offline" | The dashboard displays live data (sorry counts, active sessions, event feed). Offline access to stale data is misleading -- a user might see "202 proved" when the real count is 210. The graph layout is also fetched from KV, not embedded. | Use caching headers for fast repeat loads. Accept that this is a live dashboard, not an offline-first app. |
| **WebSocket for real-time updates** | "Replace polling with WebSocket" | Cloudflare Workers Durable Objects support WebSockets, but the current polling (`setInterval` at 5s on live view, 30s elsewhere) is adequate for the update frequency (events arrive every few minutes during active sessions, not per-second). WebSockets add connection management complexity, reconnection logic, and Durable Object costs. | Keep polling. Tune intervals: 5s on `/live` during active sessions (detected via recent event timestamps), 60s otherwise. |
| **Animated page transitions** | "Slide/fade between views" | View switching is currently instant (innerHTML replacement). Adding transitions means managing intermediate DOM states, animation completion callbacks, and potential layout thrashing. The three views have very different DOM structures (graph = SVG + panels, live = feed list, learn = card grid), making cross-fade awkward. | Keep instant view switching. Use subtle CSS transitions on individual elements appearing (opacity fade-in on cards, event items). |
| **Full i18n / localization** | "Support multiple languages" | The audience is mathematicians and Lean developers -- an English-fluent community. The content is deeply technical (Lean syntax, physics terminology). Translation would require domain expertise. The dashboard has ~50 user-facing strings, not enough to justify an i18n framework. | Keep English. Ensure unicode support for mathematical symbols (already handled). |
| **Custom color theme picker** | "Let users choose any colors" | Creates an exponential testing surface. Every color combination must be checked for contrast ratios, readability on graph nodes, and visual coherence. Two themes (dark + light) are manageable; an HSL picker is not. | Offer exactly two themes: dark (current) and light (new). Both designed for WCAG AA contrast. |

## Feature Dependencies

```
prefers-reduced-motion
    (independent -- no dependencies, highest ROI per line of code)

CSS custom properties refactor
    |
    +---> Dark/light theme toggle
    |         |
    |         +---> Smooth theme transition (enhances toggle)
    |         |
    |         +---> SVG graph theme colors (requires graph color extraction from JS to CSS vars)
    |
    +---> Responsive typography with clamp()

Mobile-responsive layout
    |
    +---> Touch-optimized graph (requires responsive layout as foundation)
    |
    +---> Font loading optimization (reduces mobile load time)

OpenGraph meta tags
    |
    +---> Per-route OG tags (enhances base OG implementation)

ARIA labels + keyboard navigation
    (independent -- can be done alongside any other work)

Fix SVG animation CPU spike
    |
    +---> prefers-reduced-motion (covers the accessibility angle)
    |
    +---> Visibility API pause (covers the performance angle)

Code splitting
    (independent but RISKY -- touches deploy pipeline)
    |
    +---> Every other feature becomes easier to implement after splitting
```

### Dependency Notes

- **CSS variables refactor requires before theme toggle:** The current `:root` block defines 20+ custom properties for the dark theme. The light theme needs a parallel set. But SVG graph colors are hardcoded as hex strings in JavaScript template literals (e.g., `fill="#22DD77"`, `stroke="#3399FF"`). These must be converted to use CSS variables or a JS-side color map that respects theme before the toggle works on the graph.
- **Mobile layout before touch graph:** There is no point adding pinch-to-zoom on a graph that has not been reflowed for small screens. The graph container (`.graph-wrap`) needs proper responsive sizing first.
- **Code splitting de-risks everything else:** Every feature is easier to implement and review when the code is in logical modules instead of a 5400-line monolith. But splitting also carries the highest risk (deploy pipeline changes, potential regressions). It should be done early if done at all, or deferred entirely if the team prefers incremental changes to the single file.
- **prefers-reduced-motion is independent and immediate:** No dependencies, no risk, 5-10 lines of CSS. Should be the very first thing shipped.

## MVP Definition

### Launch With (v2.0)

Minimum viable improvements -- what makes the dashboard feel modern and accessible.

- [ ] **prefers-reduced-motion support** -- 5 lines of CSS, eliminates vestibular harm and battery drain for users who opt in. Zero risk.
- [ ] **OpenGraph meta tags** -- 15 lines of HTML. Immediate impact every time someone shares the URL on Slack/Discord/Twitter.
- [ ] **Fix SVG animation CPU spike** -- Replace `stroke-dashoffset` animations with `transform`-based alternatives. Pause all animations when tab is hidden (`visibilitychange` API). Remove or simplify the 3 ant swarm animations.
- [ ] **ARIA labels on interactive elements** -- Systematic pass adding `role`, `aria-label`, `aria-live` to nav, stats, event feed, panels. No visual change, significant accessibility improvement.
- [ ] **Mobile-responsive layout** -- Proper column stacking, graph container sizing, font scaling across all three views. Fix the blank space on graph view left side.
- [ ] **Dark/light theme toggle** -- System preference detection + manual toggle + localStorage persistence. Requires extracting SVG graph colors from hardcoded hex to a themeable system.
- [ ] **View-specific caching headers** -- Add `Cache-Control` to the SPA HTML response and tune data API TTLs.

### Add After Validation (v2.1)

Features to add once the core overhaul is stable.

- [ ] **Keyboard navigation for graph** -- Arrow-key traversal between connected nodes, Enter/Space to select. Requires neighbor map from edge data.
- [ ] **Touch-optimized graph** -- Pan and pinch-to-zoom on mobile. Trigger: mobile users report difficulty navigating the graph.
- [ ] **Font loading optimization** -- Subset JetBrains Mono, self-host via KV, preload critical font file. Trigger: Lighthouse audit shows font as render-blocking.
- [ ] **Per-route OpenGraph tags** -- Different titles/descriptions per view. Trigger: analytics show significant social sharing.
- [ ] **Responsive typography with clamp()** -- Smooth font scaling. Trigger: user feedback on readability at different screen sizes.

### Future Consideration (v2.x)

Features to defer until the overhaul dust settles.

- [ ] **Code splitting via ES modules** -- Highest architectural impact but also highest risk (deploy pipeline changes). Defer until the single-file approach becomes a concrete bottleneck for development velocity. The file is large but coherent; splitting is a developer experience improvement, not a user-facing one.
- [ ] **Smooth theme transition** -- Nice polish, low priority. Add after theme toggle is stable and tested.

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Risk | Priority |
|---------|------------|---------------------|------|----------|
| prefers-reduced-motion | HIGH (accessibility, battery) | LOW (5-10 lines CSS) | NONE | P1 |
| OpenGraph meta tags | MEDIUM (sharing, discoverability) | LOW (15 lines HTML) | NONE | P1 |
| Fix SVG animation CPU spike | HIGH (performance, battery) | MEDIUM (animation refactor) | LOW | P1 |
| ARIA labels | MEDIUM (accessibility) | LOW (systematic pass) | NONE | P1 |
| Mobile-responsive layout | HIGH (half of web users) | MEDIUM (3 views) | LOW | P1 |
| Dark/light theme toggle | MEDIUM (user preference) | MEDIUM (CSS vars + SVG colors) | MEDIUM (graph colors) | P1 |
| Caching headers | MEDIUM (load speed) | LOW (a few lines) | NONE | P1 |
| Keyboard graph navigation | MEDIUM (accessibility) | LOW-MEDIUM | LOW | P2 |
| Touch graph interaction | MEDIUM (mobile UX) | MEDIUM-HIGH | MEDIUM | P2 |
| Font loading optimization | LOW-MEDIUM (load speed) | LOW-MEDIUM | LOW | P2 |
| Per-route OG tags | LOW (marginal over base OG) | LOW | NONE | P2 |
| Responsive typography | LOW (polish) | LOW | NONE | P2 |
| Code splitting | LOW (DX only) | HIGH | HIGH (deploy pipeline) | P3 |
| Smooth theme transition | LOW (polish) | LOW | LOW | P3 |

**Priority key:**
- P1: Ship in this milestone. Direct user impact or accessibility requirement.
- P2: Ship if time permits or in a fast follow-up. Incremental improvement.
- P3: Defer. Developer experience or polish that does not justify the risk/effort ratio now.

## Current State Analysis

### What Already Exists (Dependencies for New Features)

| Existing Feature | Relevance to New Work |
|------------------|----------------------|
| CSS custom properties (`:root` with 20+ vars) | Foundation for theme toggle -- light theme adds a second set of values |
| 9 `@media` queries (600-900px breakpoints) | Starting point for responsive layout -- mostly `display: none` and column collapse, needs real reflow |
| `role="dialog"` + `aria-modal` on 7 modals | Good ARIA foundation for modals; pattern to extend to nav, stats, feed |
| `role="button"` + `tabindex="0"` on SVG nodes | Keyboard-focusable nodes exist; missing Enter/Space handler and focus styles |
| `aria-label` on search input | Single ARIA label; need to extend to all interactive elements |
| SPA client-side router (`navigateTo`, `pushState`, `popstate`) | Solid routing -- no changes needed, just add per-route OG in server response |
| `<meta name="viewport">` tag | Viewport meta exists and is correct (`width=device-width, initial-scale=1`) |
| `<link rel="preconnect">` for Google Fonts | Font preconnect exists; optimization is about reducing the dependency, not adding hints |
| `Cache-Control` on RSS/reports/diagrams | Caching pattern established; extend to SPA HTML and data APIs |

### What Is Missing (Gaps These Features Fill)

| Gap | Impact | Feature That Fills It |
|-----|--------|-----------------------|
| No `prefers-reduced-motion` | Accessibility violation, battery drain | prefers-reduced-motion support |
| No OG meta tags | Bare URLs when shared socially | OpenGraph meta tags |
| No light theme | Unusable in bright environments | Dark/light theme toggle |
| SVG colors hardcoded in JS strings | Cannot theme graph without JS changes | CSS variable extraction for SVG colors |
| No keyboard activation on graph nodes | Tab-reachable but not activatable | Keyboard navigation |
| No touch pan/zoom on graph | Graph unusable on mobile | Touch-optimized graph |
| 14+ infinite CSS animations | CPU spike, battery drain | Animation performance fix |
| No caching on HTML response | Every pageview hits Worker | Caching headers |
| 600KB single file | Hard to review and maintain | Code splitting (deferred) |

## Comparable Dashboard Analysis

| Feature | GitHub Actions Dashboard | Vercel Dashboard | Grafana | Our Approach |
|---------|------------------------|------------------|---------|--------------|
| Responsive layout | Full responsive, hides sidebar on mobile | Responsive with collapsible nav | Responsive panels with drag/resize | Stack columns, scrollable graph with touch support |
| Dark/light theme | System preference + manual toggle | Dark only | Both + custom themes | System preference + toggle + localStorage |
| OG meta tags | Full per-page OG with dynamic images | Full OG | Basic OG | Per-route OG with static image |
| Motion reduction | Respects prefers-reduced-motion | Minimal animations | Respects prefers-reduced-motion | Full reduced-motion support |
| Graph accessibility | N/A (no graph view) | N/A | Keyboard panel navigation | Keyboard + ARIA on SVG nodes |
| Animation approach | Minimal, functional only | Subtle transitions | Minimal | Reduce decorative, keep functional |

## Sources

- [MDN: prefers-reduced-motion](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion) -- W3C spec for motion preferences -- HIGH confidence
- [MDN: prefers-color-scheme](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-color-scheme) -- W3C spec for theme detection -- HIGH confidence
- [web.dev: prefers-reduced-motion](https://web.dev/articles/prefers-reduced-motion) -- Google's guide to motion reduction -- HIGH confidence
- [CSS-Tricks: Dark Mode Guide](https://css-tricks.com/a-complete-guide-to-dark-mode-on-the-web/) -- Comprehensive dark mode implementation patterns -- HIGH confidence
- [whitep4nth3r: Best theme toggle](https://whitep4nth3r.com/blog/best-light-dark-mode-theme-toggle-javascript/) -- localStorage + system preference cascade -- HIGH confidence
- [The Open Graph Protocol](https://ogp.me/) -- Official OG specification -- HIGH confidence
- [Chrome DevBlog: Hardware-Accelerated Animations](https://developer.chrome.com/blog/hardware-accelerated-animations) -- GPU-composited properties (transform, opacity) -- HIGH confidence
- [W3C: SVG Accessibility / ARIA roles for charts](https://www.w3.org/wiki/SVG_Accessibility/ARIA_roles_for_charts) -- ARIA patterns for interactive SVGs -- HIGH confidence
- [A11Y Collective: SVG Accessibility](https://www.a11y-collective.com/blog/svg-accessibility/) -- Practical SVG ARIA implementation -- HIGH confidence
- [Cloudflare Workers Limits](https://developers.cloudflare.com/workers/platform/limits/) -- 3MB compressed (free), 10MB (paid), 64MB uncompressed -- HIGH confidence
- [Cloudflare: JS Modules in Workers](https://blog.cloudflare.com/workers-javascript-modules/) -- ES module support in Workers -- HIGH confidence
- [Cloudflare: Bundling](https://developers.cloudflare.com/workers/wrangler/bundling/) -- Wrangler esbuild bundling, partial bundling, `find_additional_modules` -- HIGH confidence
- [web.dev: Font Best Practices](https://web.dev/font-best-practices/) -- Font loading strategies, `font-display`, preloading -- HIGH confidence
- [DebugBear: Font Performance](https://www.debugbear.com/blog/website-font-performance) -- Subsetting, self-hosting, metric overrides -- HIGH confidence
- PhysProof dashboard source (`dashboard/src/index.js`) -- Direct analysis of current implementation -- PRIMARY SOURCE

---
*Feature research for: PhysProof Dashboard Overhaul v2.0*
*Researched: 2026-03-19*
