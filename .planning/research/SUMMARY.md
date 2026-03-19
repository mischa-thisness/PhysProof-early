# Project Research Summary

**Project:** PhysProof Dashboard Overhaul v2.0
**Domain:** Responsive, themed, performant Cloudflare Worker SPA dashboard
**Researched:** 2026-03-19
**Confidence:** HIGH

## Executive Summary

The PhysProof dashboard is a 5367-line single-file Cloudflare Worker serving an SVG dependency graph, live activity feed, and session journals at physproof.thisness.us. The overhaul targets six areas: responsive mobile layout, dark/light theming, animation performance, accessibility (ARIA + keyboard navigation), SEO (OpenGraph meta tags), and code maintainability (module splitting). The stack recommendation is emphatic: no new dependencies, no frameworks, no build tools beyond what Cloudflare Workers already provide. Every improvement uses native CSS features (`light-dark()`, container queries, `prefers-reduced-motion`) and native browser APIs. The existing vanilla JS architecture is sound; the problem is organizational (one file) and visual (dark-only, not responsive, not accessible), not technological.

The recommended approach is a six-phase build with a critical ordering constraint: the theming infrastructure (extracting 246+ hardcoded hex colors from JS-generated SVG into CSS custom properties) must happen before the theme toggle, and the build pipeline decision (single file vs. esbuild bundling) must happen before any code splitting. The largest single work item is not adding features -- it is the preparatory refactor of moving inline color values to CSS classes so that theming, responsiveness, and accessibility improvements have a clean foundation. Phases 2 through 4 (theming, mobile layout, animation performance) can proceed in parallel after the build pipeline is established, with accessibility and SEO as a final polish pass.

The key risks are: (1) the SVG graph uses a hand-computed coordinate system that cannot reflow with CSS alone -- mobile requires either a JS-driven re-render or an alternative simplified view; (2) the deploy script (`make deploy`) only supports single-file upload via Cloudflare API, so any module splitting must produce a bundled output; (3) 14+ continuous CSS animations cause measurable CPU drain via non-GPU-compositable properties (`stroke-dashoffset`, `fill`), and the codebase has zero `prefers-reduced-motion` handling. All three risks have clear, documented solutions.

## Key Findings

### Recommended Stack

No new runtime dependencies. The entire overhaul uses native browser APIs and CSS features with 96%+ browser support. The only potential tooling addition is `esbuild` as a build-time bundler (already used internally by Wrangler) if module splitting is pursued. Cloudflare Workers limits are not a concern: the current 290 KB gzipped file has ample headroom against the 3 MB free-plan limit.

**Core technologies:**
- CSS `light-dark()` + `color-scheme`: theme toggle without duplicate rulesets -- 96%+ browser support, eliminates the need for `@media (prefers-color-scheme)` blocks for every property
- CSS Container Queries: component-level responsive adaptation (detail panel, live feed) -- 96%+ support, makes components work correctly in both 1-column and 2-column layouts
- `prefers-reduced-motion` media query: accessibility and performance in 5-10 lines of CSS -- covers 14+ continuous animations, WCAG 2.1 SC 2.3.3 compliance
- CSS Grid consolidated breakpoints (3 tiers: mobile <640px, tablet 640-1024px, desktop >1024px): replaces 9 fragmented `@media` queries with a coherent responsive strategy
- Workers Cache API (`caches.default`): edge-level caching for KV reads and SPA HTML response -- the SPA HTML currently has no `Cache-Control` header at all
- esbuild (optional, build-time only): module bundling if code splitting is pursued -- zero-config, sub-millisecond bundling, what Wrangler uses internally

**Anti-stack (explicitly rejected):** React/Svelte/Vue (no framework constraint), Tailwind (requires build step), PostCSS/Sass (native CSS nesting now at 96%+), GSAP/animation libraries (fix is CSS property choice, not a library), polyfills for `light-dark()` or container queries (4% fallback is acceptable).

### Expected Features

**Must have (table stakes):**
- Mobile-responsive layout -- 50%+ of web traffic; current graph view collapses badly below 800px
- `prefers-reduced-motion` support -- zero handling today; WCAG violation; battery drain on mobile
- Dark/light theme toggle -- currently hardcoded dark-only; unusable in bright environments
- OpenGraph meta tags -- links shared on Slack/Discord/Twitter show no preview
- Fix SVG animation CPU spike -- `stroke-dashoffset` and `fill` animations trigger repaint storms
- ARIA labels on interactive elements -- only 3 elements have ARIA attributes; 8 modals lack focus trapping
- View-specific caching headers -- SPA HTML has no `Cache-Control`; every page view hits the Worker cold

**Should have (differentiators):**
- Touch-optimized graph interaction (pan + pinch-to-zoom on mobile SVG)
- Keyboard navigation for graph nodes (arrow-key traversal, Enter/Space activation)
- Font loading optimization (subset JetBrains Mono, defer render-blocking Google Fonts CSS)
- Per-route OpenGraph tags (different metadata for `/`, `/live`, `/learn`)
- Responsive typography with `clamp()` (smooth scaling without breakpoint jumps)
- Smooth theme transition (CSS transitions on background/color during toggle)

**Defer (v2+):**
- Code splitting via ES modules -- highest DX impact but also highest risk (deploy pipeline); defer until single-file becomes a concrete bottleneck
- Service Worker for offline -- live dashboard showing stale data is misleading
- WebSocket for real-time -- current 5-30s polling is adequate for event frequency
- Custom color theme picker -- exponential testing surface; two themes are manageable

### Architecture Approach

The restructuring preserves the existing Cloudflare Worker single-file deployment model. If module splitting is pursued, esbuild bundles multiple source files into a single `dist/index.js` output that the deploy script uploads. CSS remains inline in HTML template literals (correct for this architecture -- zero additional HTTP requests). The SPA client-side router, KV data flow, API endpoint signatures, and sync scripts (`push-dashboard.sh`, `emit.sh`) remain unchanged. The key architectural decision is whether to split the monolith into ~15-20 ES modules with esbuild bundling (Path B) or keep a single file organized with section markers (Path A). Path B is recommended for long-term maintainability but carries deploy-pipeline risk; Path A is safer but does not improve the DX problem.

**Major components (after restructuring):**
1. `src/index.js` (entry point) -- Worker fetch handler, route dispatch, CORS, auth
2. `src/html/shell.js` -- SPA HTML generation, all CSS concatenation from style modules
3. `src/views/graph.js` -- SVG graph rendering, node interaction, detail panel, layout algorithm
4. `src/views/live.js` -- Live feed rendering, event display, sysmetrics widget
5. `src/styles/theme.js` -- CSS custom property definitions for both themes, toggle logic
6. `src/styles/responsive.js` -- Consolidated media queries, container queries
7. `src/api/routes.js` -- All `/api/*` handlers extracted from monolith
8. `src/lib/state.js` -- Centralized mutable state, data fetching

### Critical Pitfalls

1. **Hardcoded colors in JS-generated SVG resist theming** -- 246+ inline `style=` attributes with hex colors, plus `STATUS_COLORS` and `PHASE_COLORS` as JS constants. Extracting these to CSS classes/variables is the prerequisite for theming. Do this BEFORE implementing the toggle.

2. **Deploy script only supports single-file upload** -- `deploy-dashboard.sh` uses raw `curl PUT` with one `-F` flag. Module splitting without updating the deploy script will silently break production. Decide single-file vs. bundled output in Phase 0.

3. **SVG `stroke-dashoffset` animation triggers CPU repaint storm** -- 14+ continuous animations using non-GPU-compositable properties. Combined with zero `prefers-reduced-motion` handling, this causes 30-60% idle CPU on mobile. Fix: replace with `transform`/`opacity` animations; add reduced-motion media query.

4. **Theme toggle without inline style migration creates "Frankenstein" UI** -- Inline styles have highest CSS specificity (1-0-0-0). The theme will change backgrounds but leave panels, modals, and graph elements stuck on dark colors. Must migrate inline color styles to classes first.

5. **SVG graph coordinate system breaks on responsive reflow** -- The graph layout is hand-computed in JS, not CSS-reflowable. Responsive CSS changing the container width requires a full JS re-render, not CSS adaptation. On mobile (<400px), consider replacing the 2D graph with a simplified phase-progress list view.

## Implications for Roadmap

Based on combined research, six phases with a critical dependency chain. The hardest work is Phase 2 (theming infrastructure), not because CSS custom properties are complex, but because extracting 246+ inline colors from a 5400-line file is labor-intensive and error-prone. The highest-impact quickest win is Phase 1's `prefers-reduced-motion` (5 lines of CSS).

### Phase 0: Architecture Decision + Build Pipeline
**Rationale:** The deploy-pipeline constraint shapes every subsequent phase. Decide single-file vs. esbuild bundling before writing any code. If bundling, set up esbuild, update `deploy-dashboard.sh`, verify `make deploy` works with the new path.
**Delivers:** Working build pipeline (esbuild config + updated deploy script) OR confirmed single-file approach with section markers. Size monitoring added to deploy script (`gzip -c | wc -c` with 400KB warning threshold).
**Addresses:** Deploy constraint resolution (FEATURES: code splitting foundation)
**Avoids:** Pitfall 2 (deploy breaks with multi-file); Pitfall 5 (size budget monitoring from day one)

### Phase 1: Theming Infrastructure (Inline Style Migration)
**Rationale:** This is the prerequisite for both theming (Phase 2) and responsive layout (Phase 3). Must happen first because it changes how every color is referenced in the codebase. The dark theme should look identical before and after this refactor -- zero visual change.
**Delivers:** All inline color styles migrated to CSS classes using existing custom properties. `STATUS_COLORS` and `PHASE_COLORS` moved from JS constants to CSS custom properties readable via `getComputedStyle()`. SVG graph colors using `class=` attributes instead of `fill="#hex"`. Target: `grep -c 'style="[^"]*#[0-9a-fA-F]' index.js` returns < 10. `prefers-reduced-motion` media query added (5 lines, zero risk, immediate accessibility win).
**Addresses:** Table stakes: fix SVG animation CPU spike (partial -- reduced-motion), ARIA groundwork
**Avoids:** Pitfall 1 (hardcoded colors); Pitfall 4 (Frankenstein UI)

### Phase 2: Dark/Light Theme Toggle
**Rationale:** Depends on Phase 1 completing the inline-to-class migration. With colors already in CSS custom properties, adding a light theme is defining a second set of variable values and wiring a toggle button.
**Delivers:** `color-scheme` + `light-dark()` CSS for all semantic tokens. System preference detection (`prefers-color-scheme`). Manual toggle button with `localStorage` persistence. FOUC prevention script in `<head>`. SVG graph fully themed in both modes.
**Addresses:** Table stakes: dark/light theme toggle. Differentiator: smooth theme transition (optional polish).
**Avoids:** Pitfall 4 (Frankenstein UI -- Phase 1 already cleaned inline styles)

### Phase 3: Mobile Responsiveness
**Rationale:** Can proceed in parallel with Phase 2 after Phase 1, but benefits from theme variables being established. Consolidates 9 fragmented media queries into 3 clean breakpoints. The SVG graph needs special handling -- it cannot CSS-reflow.
**Delivers:** Consolidated 3-tier breakpoints (mobile/tablet/desktop). Bottom-drawer detail panel on mobile. Graph container responsive sizing. Alternative simplified view for very narrow screens (<400px). Touch-optimized graph (pan/pinch-to-zoom) as stretch goal.
**Addresses:** Table stakes: mobile-responsive layout. Differentiator: touch graph interaction.
**Avoids:** Pitfall 7 (SVG coordinate system breaks on reflow -- use JS re-render, not CSS scaling)

### Phase 4: Animation Performance
**Rationale:** Can proceed in parallel with Phases 2-3 after Phase 1. `prefers-reduced-motion` is already shipped in Phase 1; this phase fixes individual animations for all users.
**Delivers:** `stroke-dashoffset` replaced with GPU-compositable `transform` animations. `node-spin-color` `fill` cycling replaced with `filter: hue-rotate()` or removed. Ant swarm gated behind `IntersectionObserver` + visibility check. `will-change` removed from idle elements. Animation budget: max 5 continuously-running CSS animations.
**Addresses:** Table stakes: fix SVG animation CPU spike. Performance target: <10% idle CPU.
**Avoids:** Pitfall 3 (repaint storm from non-compositable properties)

### Phase 5: Accessibility
**Rationale:** Depends on Phases 2-3 (theme toggle needs ARIA, mobile drawer needs focus management). Additive changes -- no existing behavior modified.
**Delivers:** `trapFocus()` utility for all 8 modals. Focus restoration on modal close. Keyboard navigation on graph nodes (arrow keys + Enter/Space). `aria-live="polite"` on detail panel and live feed. Skip-to-content link. `:focus-visible` styling. `aria-current="page"` on active nav. WCAG AA contrast verification for both themes.
**Addresses:** Table stakes: ARIA labels, keyboard navigation. Differentiator: keyboard graph navigation.
**Avoids:** Pitfall 6 (ARIA without behavioral contracts -- trapFocus utility before ARIA attributes)

### Phase 6: SEO, Caching, and Polish
**Rationale:** Final pass after all structural work is stable. Low risk, high impact for discoverability and performance.
**Delivers:** OpenGraph meta tags (dynamic counts from KV). Per-route OG tags. `Cache-Control` on SPA HTML (`max-age=60, stale-while-revalidate=300`). Edge caching via Workers Cache API for KV reads. Font loading optimization (async Google Fonts, subset to 2 weights). CDN resilience (DOMPurify/KaTeX graceful degradation with `typeof` guards). SRI hashes on CDN `<script>` tags.
**Addresses:** Table stakes: OpenGraph, caching. Differentiator: per-route OG, font optimization.
**Avoids:** Pitfall 8 (CDN render blocking -- async font load, script guards)

### Phase Ordering Rationale

- **Phase 0 before everything:** The deploy pipeline decision is a constraint that shapes whether code lives in one file or many. Building features on the wrong assumption wastes work.
- **Phase 1 before Phases 2-4:** Inline style migration is the prerequisite for theming AND responsive layout AND animation fixes. Without it, each subsequent phase fights CSS specificity instead of building features.
- **Phases 2, 3, 4 in parallel after Phase 1:** Theming, responsive layout, and animation performance have no interdependencies. They touch different CSS concerns (color tokens, layout grid, keyframes). This is the natural parallelization point.
- **Phase 5 after Phases 2-3:** Accessibility requires the theme toggle (ARIA for toggle) and mobile layout (focus management for bottom drawer) to exist.
- **Phase 6 last:** SEO and caching are polish. They benefit from all views being finalized so OG tags and cache strategies are stable.

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 1 (inline style migration):** The 246+ inline color references span JS string concatenation, SVG attribute generation, and embedded essay HTML. A systematic extraction strategy needs to be designed per-category (SVG fills vs. HTML inline styles vs. essay content). Allocate extra iteration for the graph rendering functions.
- **Phase 3 (mobile graph alternative):** The decision between "simplified SVG with JS re-render at small sizes" vs. "replace graph with phase-progress bars on mobile" is a design decision that affects user experience significantly. Needs prototyping.

Phases with standard patterns (skip research-phase):
- **Phase 0:** esbuild setup for Cloudflare Workers is well-documented. Deploy script change is mechanical.
- **Phase 2:** `light-dark()` and `color-scheme` are well-documented with clear examples in MDN and web.dev. Standard theme toggle pattern.
- **Phase 4:** GPU-compositable animation properties are thoroughly documented. `prefers-reduced-motion` is a 5-line pattern.
- **Phase 5:** WAI-ARIA dialog modal pattern and focus trapping are standardized W3C patterns with reference implementations.
- **Phase 6:** OpenGraph tags and Cache-Control headers are boilerplate.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | All technologies verified against caniuse (96%+ support), MDN official docs, and Cloudflare official documentation. No speculative recommendations. Source code analysis confirms current state (14 CSS vars, 9 media queries, 14+ animations). |
| Features | HIGH | Feature priorities grounded in direct source code analysis. Comparable dashboard analysis (GitHub Actions, Vercel, Grafana) validates feature expectations. Every "table stakes" item addresses a measurable gap. |
| Architecture | HIGH | esbuild bundling is what Wrangler uses internally. CSS-as-JS-string-modules pattern is the standard Cloudflare Worker approach. Phase dependency graph derived from actual code dependencies (inline styles block theming, theming blocks accessibility). |
| Pitfalls | HIGH | Each pitfall verified against source code (grep counts for inline styles, animation property analysis, deploy script inspection). Recovery strategies included. Pitfall-to-phase mapping provides clear prevention schedule. |

**Overall confidence:** HIGH

### Gaps to Address

- **Mobile graph visualization design:** Whether to show a simplified SVG, a list view, or phase-progress bars on narrow screens is a UX design decision not resolved by technical research. Needs prototyping in Phase 3.
- **esbuild + deploy script integration testing:** The deploy script change (Path B) should be tested against a trivial multi-module Worker before committing to module splitting. A 30-minute spike at the start of Phase 0 resolves this.
- **Essay content theming:** The Fun-100-Done and Crazy-200-Done essays (360 lines of template literals) contain inline styles in their Markdown-to-HTML content. Whether to strip these during rendering or add them to CSS scope needs a case-by-case decision.
- **Ant swarm preservation:** The ant swarm animation is described as "beloved." The performance fix (throttle + visibility gate) must preserve the animation's character while reducing CPU cost. This is an aesthetic judgment, not a technical one.
- **Hypothes.is panel theming:** The CSS `filter: invert(0.92)` hack for dark mode will double-invert in light mode. Needs theme-aware conditional CSS for the Hypothesis embed.

## Sources

### Primary (HIGH confidence)
- PhysProof `dashboard/src/index.js` -- 5367 lines, direct source analysis (all counts and patterns verified)
- PhysProof `scripts/deploy-dashboard.sh` -- deploy pipeline analysis
- [Cloudflare Workers Limits](https://developers.cloudflare.com/workers/platform/limits/) -- 3MB gzip free, 10MB paid, 1s startup
- [Cloudflare Workers Cache API](https://developers.cloudflare.com/workers/runtime-apis/cache/)
- [Cloudflare Workers Bundling](https://developers.cloudflare.com/workers/wrangler/bundling/) -- esbuild default bundler
- [MDN: light-dark()](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/color_value/light-dark) -- 96%+ support
- [MDN: CSS Container Queries](https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Containment/Container_queries) -- 96%+ support
- [MDN: prefers-reduced-motion](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion)
- [MDN: prefers-color-scheme](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-color-scheme)
- [Chrome: Hardware-Accelerated Animations](https://developer.chrome.com/blog/hardware-accelerated-animations) -- GPU compositing for SVG
- [W3C: WAI-ARIA 1.3](https://w3c.github.io/aria/) -- dialog modal pattern, focus trapping
- [W3C: WCAG 2.1 SC 2.3.3](https://www.w3.org/WAI/WCAG21/Understanding/animation-from-interactions.html) -- motion accessibility
- [The Open Graph Protocol](https://ogp.me/)
- [web.dev: CSS light-dark()](https://web.dev/articles/light-dark)
- [web.dev: Font Best Practices](https://web.dev/font-best-practices/)

### Secondary (MEDIUM confidence)
- [CSS-Tricks: Dark Mode Complete Guide](https://css-tricks.com/a-complete-guide-to-dark-mode-on-the-web/)
- [Smashing Magazine: CSS GPU Animation](https://www.smashingmagazine.com/2016/12/gpu-animation-doing-it-right/)
- [A11Y Collective: SVG Accessibility](https://www.a11y-collective.com/blog/svg-accessibility/)
- [whitep4nth3r: Best theme toggle](https://whitep4nth3r.com/blog/best-light-dark-mode-theme-toggle-javascript/)
- [DebugBear: Font Performance](https://www.debugbear.com/blog/website-font-performance)

### Tertiary (LOW confidence)
- [Chromium Bug 167569: stroke-dashoffset CPU](https://bugs.chromium.org/p/chromium/issues/detail?id=167569) -- confirms paint cost; browser-version-specific
- Comparable dashboard analysis (GitHub Actions, Vercel, Grafana) -- feature expectations, not implementation details

---
*Research completed: 2026-03-19*
*Ready for roadmap: yes*
