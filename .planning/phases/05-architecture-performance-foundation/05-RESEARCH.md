# Phase 05: Architecture + Performance Foundation - Research

**Researched:** 2026-03-19
**Domain:** Cloudflare Worker monolith decomposition, esbuild bundling, CSS custom property extraction, reduced-motion accessibility
**Confidence:** HIGH

## Summary

Phase 05 transforms the 5367-line monolithic `dashboard/src/index.js` into a multi-file module structure bundled by esbuild, extracts all hardcoded hex colors to CSS custom properties (preparing for Phase 06 theming), and adds `prefers-reduced-motion` support. The deployed dashboard must be visually identical after this phase -- zero behavior change, zero visual change.

The core challenge is mechanical but error-prone: 377 hex color references (78 in inline `style=` attributes) must be audited and migrated to CSS custom properties or CSS classes. The `getNodeStyle()` function alone contains 8 hardcoded hex fills/strokes that power every graph node. The build pipeline change is straightforward: esbuild v0.27.4 bundles ES modules into a single Worker output, the deploy script gets a one-line path change, and `wrangler.toml` points to the new output. The reduced-motion support is a small CSS addition (kill all animations) but requires touching zero JS -- pure CSS `@media` query.

**Primary recommendation:** Split files first (build pipeline + extraction), then extract colors, then add reduced-motion. This ordering means color extraction happens across the new file structure (smaller files = easier grep/audit), and reduced-motion is the final polish that cannot break anything.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Milestone essays (Fun-100-Done, Crazy-200-Done) move to KV storage, fetched on demand -- shrinks bundle
- Light theme palette: same accent colors (green, amber, red, etc.) at adjusted brightness for light backgrounds -- consistent identity across themes
- All CSS colors converted to var() references
- All JS-generated SVG hex colors extracted to a theme-aware source (CSS or JS map)
- Kill ALL animations when prefers-reduced-motion: reduce is set -- everything static, no exceptions
- This includes decorative (rainbow, ants, sparks), functional (proven-glow, node-pulse), and transitions
- Deploy script needs only WORKER_FILE path change to point at build output

### Claude's Discretion
- Exact module boundaries and file naming
- HTML template assembly approach
- SVG color extraction technique (JS map vs getComputedStyle)
- Build output directory and dev workflow setup
- esbuild configuration details
- Whether to split CSS into a separate file or keep as JS string

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| ARCH-01 | Inline hardcoded colors (246+) extracted to CSS custom properties | Color audit (377 hex refs, 78 inline styles); extraction strategy via CSS classes + JS theme map for SVG attributes; existing `:root` vars as foundation |
| ARCH-02 | Monolithic file split into logical modules (API, views, data, CSS) | File boundary analysis from section headers; recommended ~15-20 module structure; dependency graph between modules |
| ARCH-03 | Build pipeline produces single deployable Worker from modules (esbuild) | esbuild v0.27.4 configuration; ESM bundle format; deploy script integration |
| ARCH-04 | `make deploy` continues to work with new file structure | Deploy script single-line change (`WORKER_FILE` path); Makefile `build-dashboard` target; wrangler.toml update |
| PERF-02 | Dashboard respects prefers-reduced-motion (disables non-essential animations) | 16 `@keyframes` declarations identified; zero existing reduced-motion handling; CSS-only kill pattern |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| esbuild | 0.27.4 | ES module bundler (dev dependency) | What Wrangler uses internally; sub-millisecond builds; zero config for ESM bundling; verified current via `npm view` |
| CSS Custom Properties | native | Theme token system | Already 16 vars defined in `:root`; extend to cover all 377 hex references; 97%+ browser support |
| `prefers-reduced-motion` | native | Motion accessibility | 97%+ browser support; WCAG 2.1 SC 2.3.3 compliance; zero JS needed |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| wrangler | 4.73.0 (existing) | Local dev server (`wrangler dev`) | Already installed; reads `wrangler.toml` for local development; does NOT deploy (deploy uses Cloudflare API) |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| esbuild | Wrangler's built-in bundling | Wrangler uses esbuild internally, but its bundling is tied to `wrangler deploy` which this project does not use for production. Explicit esbuild gives us control over the output path for the custom deploy script. |
| esbuild | Rollup/Vite | Heavier, slower, more config. esbuild is sufficient for simple ESM concatenation. |
| CSS custom properties for SVG | `getComputedStyle()` at render time | Adds runtime cost; CSS classes on SVG elements are simpler and faster. Use JS theme map only for computed SVG attributes that genuinely cannot use CSS. |

**Installation:**
```bash
cd dashboard && npm install --save-dev esbuild@0.27.4
```

**Version verification:** esbuild 0.27.4 confirmed via `npm view esbuild version` on 2026-03-19.

## Architecture Patterns

### Recommended Project Structure
```
dashboard/
  src/
    index.js              # Entry point: Worker fetch handler, route dispatch
    api/
      routes.js           # All /api/* handlers extracted from fetch()
      cors.js             # CORS headers, auth helper
    html/
      shell.js            # SPA_HTML skeleton (head, body, modal containers)
      privacy.js          # PRIVACY_HTML page
    styles/
      theme.js            # CSS custom property definitions (all color tokens)
      base.js             # Reset, typography, layout, nav, search
      graph.js            # Graph view specific styles
      live.js             # Live view specific styles
      learn.js            # Learn view specific styles
      components.js       # Modals, tooltips, detail panel, journal panel
      animations.js       # All @keyframes + reduced-motion media query
    views/
      graph.js            # renderGraphView, renderGraph, renderDetail, renderLegend
      live.js             # renderLiveView, event rendering, sysmetrics
      learn.js            # renderLearnView, document loading
    lib/
      state.js            # Global state (appData, NODES, selectedNode, etc.)
      helpers.js          # relTime, esc, escHtml, trunc, fmtDuration
      markdown.js         # renderMd, inlineMd, renderMarkdownToHtml
      search.js           # performSearch, showSearchResults, clearSearch
      analytics.js        # showAnalytics, loadAnalytics, renderAnalytics
      graph-layout.js     # buildNodes, mergeApiData, getNodeStyle, layout
      constants.js        # STATUS_COLORS, PHASE_COLORS, PHASE_NAMES (as theme-aware source)
      svg-assets.js       # LOGO_SVG, ALFFA_SVG, stonesRockSVG
  dist/
    index.js              # esbuild output (deployed file)
  esbuild.config.mjs      # Build configuration
  package.json            # Updated with esbuild devDep + build script
  wrangler.toml           # Updated main to dist/index.js
```

**Key design decisions:**

1. **~20 files, not 50.** Each file is 150-400 lines. Graph view is one file. Live view is one file. Helpers are one file.

2. **CSS as JS template literal exports.** Since the Worker must serve CSS inline in HTML, CSS lives in JS modules that export strings. esbuild concatenates them at build time. Example: `export const THEME_CSS = \`...\`;`

3. **Essays removed from bundle.** `FUN100_MD` and `CRAZY200_MD` (lines 19-361, ~340 lines) are already fetched via `/api/fun100` and `/api/crazy200` endpoints, with KV as primary storage and the constants as fallback. Move the fallback strings to KV (upload once via deploy script), remove the 340-line constants from the source. The API handler becomes a pure KV read.

4. **`constants.js` for theme-aware colors.** `STATUS_COLORS` and `PHASE_COLORS` move from plain hex objects to a module that either: (a) exports CSS class names for use in SVG `class=` attributes, or (b) reads current theme colors from CSS custom properties via `getComputedStyle()`. Recommendation: use a JS map that references CSS custom property names, so graph rendering code does `fill: var(--status-done)` in SVG attributes.

### Pattern 1: esbuild ESM Bundle for Workers
**What:** esbuild takes the entry point `src/index.js`, resolves all `import` statements, and produces a single `dist/index.js` ES module.
**When to use:** Every build before deploy and for local dev.
**Example:**
```javascript
// esbuild.config.mjs
import { build } from 'esbuild';

await build({
  entryPoints: ['src/index.js'],
  bundle: true,
  format: 'esm',
  outfile: 'dist/index.js',
  minifySyntax: true,  // Safe syntax minification (no identifier mangling)
  target: 'es2022',    // Workers runtime supports modern JS
});
```
**Source:** Cloudflare Workers Bundling docs confirm esbuild is the standard bundler. Wrangler 4.x uses esbuild internally.

### Pattern 2: CSS Custom Properties for SVG Graph Colors
**What:** Replace hardcoded hex colors in JS-generated SVG with CSS custom properties.
**When to use:** Every SVG fill, stroke, and color reference in graph rendering.
**Example:**
```javascript
// Before (current):
fill: isSelected ? '#222' : isProven ? '#0f1f18' : '#191919',
stroke: isSelected ? sc : isProven ? '#1D9E75' : '#4a4a4a',

// After (Phase 05):
// In styles/theme.js:
// --node-fill: #191919; --node-fill-selected: #222; --node-fill-proven: #0f1f18;
// --node-stroke-proven: #1D9E75; --node-stroke-default: #4a4a4a;

// In views/graph.js:
fill: isSelected ? 'var(--node-fill-selected)' : isProven ? 'var(--node-fill-proven)' : 'var(--node-fill)',

// For SVG attributes that don't support var() in older browsers,
// use CSS classes instead:
class="${isProven ? 'node-proven' : isSelected ? 'node-selected' : 'node-default'}"
// With CSS: .node-proven { fill: var(--node-fill-proven); stroke: var(--node-stroke-proven); }
```
**Key fact:** SVG `fill` and `stroke` CSS properties work on inline SVG elements. CSS classes on SVG `<rect>`, `<circle>`, `<path>` elements apply correctly. The `style=` attribute also supports `var()`. Both approaches work; CSS classes are cleaner for static states, `var()` in attributes for computed states.

### Pattern 3: Reduced-Motion Kill Switch
**What:** A single CSS `@media` query that kills ALL animations and transitions when the user has `prefers-reduced-motion: reduce` set.
**When to use:** Added to `styles/animations.js`, applies globally.
**Example:**
```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
}
```
**Why 0.01ms not 0s:** Setting duration to 0s can prevent `animationend`/`transitionend` events from firing, which can break JS logic that depends on those events. 0.01ms fires the event nearly instantly.

### Pattern 4: Essay KV Migration
**What:** Remove the ~340-line `FUN100_MD` and `CRAZY200_MD` constants from the Worker source. Upload them to KV as a one-time operation in the deploy script. The API handlers become pure KV reads with a graceful fallback.
**When to use:** During file split (removes 340 lines from bundle).
**Example:**
```javascript
// Before (current, line 598-605):
if (path === "/api/fun100") {
  const fun100 = await env.PHYSPROOF.get("fun100-done") || FUN100_MD;  // fallback to 160-line constant
  return new Response(fun100, { ... });
}

// After:
if (path === "/api/fun100") {
  const fun100 = await env.PHYSPROOF.get("fun100-done");
  if (!fun100) return new Response("Essay not found", { status: 404, headers: corsHeaders });
  return new Response(fun100, { ... });
}
```
**Deploy script addition:** Upload essays to KV during deploy (one-time, they rarely change):
```bash
# In deploy-dashboard.sh, after Worker deploy:
curl -s -X PUT ... --data-binary "@$PROJECT_DIR/content/fun100.md" \
  ".../values/fun100-done"
```

### Anti-Patterns to Avoid
- **Runtime `import()` in Workers:** Cloudflare Workers have no filesystem. All imports must be resolved at build time by esbuild. Never use dynamic `import()`.
- **Separate CSS files:** The Worker serves HTML as a single response. CSS must remain inline in the HTML template. Extracting CSS to a separate route adds an HTTP round-trip and a route handler.
- **`!important` for color overrides:** If a color needs `!important` to override an inline style, the inline style should be removed instead. This phase's purpose is to eliminate that specificity problem.
- **Too-granular file split:** Do not create 50 files of 20 lines each. Target 15-20 files of 150-400 lines.
- **Changing graph coordinate system:** This phase does NOT change the graph layout algorithm, responsive behavior, or visual appearance. Those are for later phases.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| ES module bundling | Shell script concatenation | esbuild | Handles import resolution, tree-shaking, circular dependency detection; what Wrangler uses internally |
| CSS minification | Regex-based minification | esbuild `minifySyntax: true` | esbuild handles CSS-in-JS template literal strings safely |
| Color token system | Custom token parser | CSS custom properties (native) | Browser-native, zero runtime cost, cascade automatically, devtools inspect |
| Reduced motion detection | JS `matchMedia` listener | CSS `@media (prefers-reduced-motion)` | Pure CSS, no JS needed, applies before any script runs, WCAG compliant |

**Key insight:** This phase adds exactly one new tool (esbuild as a dev dependency). Everything else uses native browser features that already exist.

## Common Pitfalls

### Pitfall 1: getNodeStyle() Hardcoded Colors Survive Extraction
**What goes wrong:** Color extraction focuses on CSS and inline `style=` attributes but misses the `getNodeStyle()` function (line 2691-2706) which returns hardcoded hex strings used as SVG `fill` and `stroke` attribute values. These 8+ hex colors power every graph node but are in JS logic, not CSS.
**Why it happens:** Grep for `#[0-9a-fA-F]` in CSS catches stylesheet colors but developers forget that JS string concatenation also produces SVG attributes.
**How to avoid:** The color extraction must cover THREE categories: (1) CSS hex colors in style blocks, (2) inline `style=` hex colors in HTML template literals, (3) JS constants/returns that produce SVG attributes (`getNodeStyle`, `STATUS_COLORS`, `PHASE_COLORS`). All three must be converted.
**Warning signs:** After extraction, `grep -cE '#[0-9a-fA-F]{3,8}' dist/index.js` should be < 10 (allowing for things like URL fragments, non-color hex).

### Pitfall 2: Deploy Script Path Not Updated
**What goes wrong:** esbuild outputs to `dist/index.js` but `deploy-dashboard.sh` line 14 still reads `WORKER_FILE="$PROJECT_DIR/dashboard/src/index.js"`. Deploy uploads the old monolith (or a now-broken entry point that has `import` statements). Production silently serves stale or broken code.
**Why it happens:** The deploy script is outside the `dashboard/` directory and easy to forget.
**How to avoid:** Update `WORKER_FILE` to `"$PROJECT_DIR/dashboard/dist/index.js"` and add `npm run build` before the curl upload. Also update `wrangler.toml` `main` to `dist/index.js` for local dev. Both changes in the same commit.
**Warning signs:** `make deploy` succeeds (HTTP 200) but site shows old content or crashes.

### Pitfall 3: esbuild Bundles Wrangler Runtime APIs
**What goes wrong:** esbuild tries to resolve `env.PHYSPROOF` or the Worker `fetch` handler and fails because these are runtime-provided by Cloudflare, not importable modules.
**Why it happens:** esbuild by default treats unresolvable imports as errors.
**How to avoid:** The Worker entry point uses `export default { async fetch(request, env) {} }` -- this is a module export, not an import. esbuild handles this correctly as ESM. The risk is if someone adds `import { env } from 'cloudflare:workers'` or similar platform imports. Use `external: ['cloudflare:*']` in esbuild config if needed.
**Warning signs:** esbuild build errors referencing Cloudflare-specific APIs.

### Pitfall 4: Circular Imports Between Views and State
**What goes wrong:** `views/graph.js` imports from `lib/state.js` for `appData`, and `lib/state.js` imports from `views/graph.js` for `renderGraph` (called after data fetch). Circular import causes one module to see `undefined` for the other's exports.
**Why it happens:** The monolith uses global scope where everything is mutually visible. Splitting into modules introduces import ordering.
**How to avoid:** State module (`lib/state.js`) should never import from view modules. Views import state. If state needs to trigger re-renders, use a callback pattern: `state.onUpdate = () => { renderGraph(); }` set by the initialization code in `index.js`. The initialization code (entry point) imports both and wires them together.
**Warning signs:** `undefined is not a function` errors at runtime; esbuild warning about circular dependencies.

### Pitfall 5: stonesRockSVG() Contains Hundreds of Hardcoded Colors
**What goes wrong:** The `stonesRockSVG()` function (lines 1785-1788) is a single return statement containing an enormous inline SVG with 100+ hardcoded fill/stroke/stop-color values. These are artistic colors for the rock illustration, not semantic UI colors. Trying to extract all of them to CSS custom properties creates 100+ meaningless tokens.
**Why it happens:** The stones rock is a hand-drawn SVG illustration, not a UI component. Its colors are artistic, not thematic.
**How to avoid:** Leave `stonesRockSVG()` colors as-is. They are decorative art, not theme tokens. The background color (`#0c0c0c`) should become `var(--bg)`, but the rock face gradients, mineral colors, and glow effects should stay hardcoded. Document this exception. The `< 10 inline hex` success criterion (from CONTEXT.md) should exclude this decorative SVG.
**Warning signs:** Creating 100+ CSS custom properties named `--sr-rock-face-gradient-stop-2`.

### Pitfall 6: Ant Animations Use `left` Property (Not Compositable)
**What goes wrong:** The 3 ant keyframe animations (lines 1224-1340) animate the `left` CSS property. `left` triggers **layout recalculation** on every frame -- the most expensive animation operation. This is a performance problem but is NOT in scope for Phase 05 (the phase adds `prefers-reduced-motion` which kills all animations). However, the planner should know this exists for the reduced-motion implementation.
**Why it happens:** The ants need absolute positioning for their trail animation. `left` was the simple approach.
**How to avoid:** Phase 05 does not fix this -- the `prefers-reduced-motion` kill switch handles it. Phase 06 (PERF-01) should replace `left` with `transform: translateX()`. For now, just document it.

## Code Examples

Verified patterns from official sources:

### esbuild Worker Bundle Config
```javascript
// dashboard/esbuild.config.mjs
import { build } from 'esbuild';

await build({
  entryPoints: ['src/index.js'],
  bundle: true,
  format: 'esm',
  outfile: 'dist/index.js',
  minifySyntax: true,
  target: 'es2022',
  // No need for external: Workers runtime (env, ctx) are function parameters, not imports
});
```
Source: Cloudflare Workers Bundling docs (https://developers.cloudflare.com/workers/wrangler/bundling/)

### Deploy Script Update
```bash
# Line 14 of deploy-dashboard.sh changes from:
WORKER_FILE="$PROJECT_DIR/dashboard/src/index.js"
# To:
WORKER_FILE="$PROJECT_DIR/dashboard/dist/index.js"

# Add build step before deploy (insert after line 25):
echo "-> Building dashboard..."
cd "$PROJECT_DIR/dashboard" && npm run build
```

### CSS Custom Property Expansion
```css
/* styles/theme.js -- extend existing :root vars */
:root {
  /* Existing semantic tokens (keep) */
  --bg: #0d0d0d; --bg1: #111; --bg2: #1a1a1a;
  --border: #222; --text: #ccc; --text2: #888; --text3: #666;
  --green: #1D9E75; --amber: #BA7517; --red: #E24B4A;
  --blue: #185FA5; --purple: #534AB7; --coral: #D85A30;
  --pink: #993556; --gray: #5F5E5A; --cyan: #06b6d4;

  /* NEW: Status colors (from JS STATUS_COLORS) */
  --status-done: #1D9E75;
  --status-ready: #BA7517;
  --status-open: #888780;
  --status-blocked: #5F5E5A;
  --status-stuck: #E24B4A;
  --status-in-progress: #185FA5;
  --status-planned: #4A4A6A;

  /* NEW: Phase colors (from JS PHASE_COLORS) */
  --phase-0: #C0C0C0;
  --phase-1: #FF4444;
  --phase-2: #FF8822;
  --phase-3: #FFCC00;
  --phase-4: #22DD77;
  --phase-5: #AA55FF;
  --phase-6: #FFFFFF;

  /* NEW: Graph node tokens */
  --node-fill: #191919;
  --node-fill-selected: #222;
  --node-fill-proven: #0f1f18;
  --node-fill-axiom: #1f1a0f;
  --node-fill-audit: #15120d;
  --node-fill-planned: #131318;
  --node-fill-simulation: #000000;
  --node-stroke-default: #4a4a4a;
  --node-stroke-proven: #1D9E75;
  --node-stroke-axiom: #D4A017;
  --node-stroke-audit: #D97706;
  --node-stroke-planned: #3a3a50;
  --node-stroke-critical: #3B82F6;
  --node-stroke-simulation: #000000;

  /* NEW: Edge/decoration tokens */
  --edge-default: #333;
  --edge-critical: #3B82F6;
  --heading-color: #eee;
  --link-hover: var(--amber);
  --modal-bg: var(--bg1);
  --code-bg: var(--bg2);
}
```

### Reduced-Motion Kill Switch
```css
/* styles/animations.js -- at the END of the animation CSS */
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
  /* Also kill SVG SMIL animations */
  svg animate, svg animateTransform {
    dur: 0.01ms;
  }
}
```
Source: MDN prefers-reduced-motion (https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion)

### Module Entry Point Pattern
```javascript
// src/index.js -- entry point
import { handleApiRequest } from './api/routes.js';
import { buildSpaHtml } from './html/shell.js';

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const path = url.pathname;

    // API routes
    if (path.startsWith('/api/') || path === '/feed.xml') {
      return handleApiRequest(request, env, path);
    }

    // SPA HTML for all other routes
    return new Response(buildSpaHtml(), {
      headers: { 'Content-Type': 'text/html;charset=UTF-8' },
    });
  }
};
```

### CSS-as-JS-String Module Pattern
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

// src/html/shell.js
import { THEME_CSS } from '../styles/theme.js';
import { BASE_CSS } from '../styles/base.js';
import { GRAPH_CSS } from '../styles/graph.js';
// ...

export function buildSpaHtml() {
  return `<!DOCTYPE html>
<html lang="en">
<head>
<style>${THEME_CSS}${BASE_CSS}${GRAPH_CSS}${LIVE_CSS}${COMPONENT_CSS}${ANIMATION_CSS}</style>
...`;
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Single-file Worker with section comments | esbuild-bundled multi-module Worker | Standard since Wrangler 3+ (2023) | Better DX, same deploy output |
| Hardcoded color values in JS strings | CSS custom properties in `:root` | CSS Variables baseline 2017 | Theme-switchable without JS changes |
| No motion preference handling | `prefers-reduced-motion` media query | Baseline 2020 | WCAG 2.1 compliance, battery savings |

**Deprecated/outdated:**
- Wrangler 2 webpack bundling: replaced by esbuild in Wrangler 3+
- `@media (prefers-color-scheme)` as primary theme mechanism: `light-dark()` is preferred (Phase 06 concern, not Phase 05)

## Open Questions

1. **stonesRockSVG color exemption boundary**
   - What we know: The SVG contains 100+ decorative hex colors that are artistic, not thematic
   - What's unclear: Exactly where to draw the line between "decorative" (exempt) and "UI" (must extract) for elements like the `background: #0c0c0c` on the SVG container
   - Recommendation: Extract only the SVG container background (`#0c0c0c` to `var(--bg)`). Leave all internal gradient stops, fill colors, and stroke colors as-is. Document this exemption.

2. **SVG `fill` via CSS class vs `var()` in attribute**
   - What we know: Both work for inline SVG. CSS classes are cleaner. `var()` in `fill="var(--x)"` works in modern browsers.
   - What's unclear: Whether `fill="var(--x)"` works when the SVG is constructed via string concatenation and injected via `innerHTML`
   - Recommendation: Use CSS classes for static states (proven, planned, etc.) and `var()` in `style=` for computed states. Test early.

3. **Essay KV upload mechanism**
   - What we know: Essays are already in KV (`fun100-done`, `crazy200-done` keys). The constants are fallbacks.
   - What's unclear: Whether to keep the fallback constants in a separate file (smaller but still in bundle) or remove entirely (relies on KV being populated)
   - Recommendation: Remove constants entirely. Add essay upload to deploy script. KV is reliable; if it fails, a 404 is better than bundling 340 lines of prose.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual verification + shell scripts |
| Config file | None (dashboard has no automated test suite) |
| Quick run command | `cd dashboard && npm run build && wrangler dev` |
| Full suite command | `cd dashboard && npm run build && make deploy` + visual verification |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| ARCH-01 | Inline hex colors < 10 in built output | smoke | `grep -cE 'style="[^"]*#[0-9a-fA-F]' dashboard/dist/index.js` should be < 10 | Wave 0 |
| ARCH-02 | Source split into multiple files | smoke | `ls dashboard/src/**/*.js \| wc -l` should be > 10 | Wave 0 |
| ARCH-03 | esbuild produces valid bundle | smoke | `cd dashboard && npm run build && test -f dist/index.js` | Wave 0 |
| ARCH-04 | make deploy works | smoke | `make deploy` exits 0, curl site returns 200 with correct title | Wave 0 |
| PERF-02 | Reduced-motion kills animations | manual | Open dashboard, enable `prefers-reduced-motion` in DevTools, verify no animations | manual-only: requires visual verification in browser |

### Sampling Rate
- **Per task commit:** `cd dashboard && npm run build` (verify esbuild succeeds)
- **Per wave merge:** `cd dashboard && npm run build && npx wrangler dev` + visual check
- **Phase gate:** Full `make deploy` + production verification

### Wave 0 Gaps
- [ ] `dashboard/esbuild.config.mjs` -- build configuration file
- [ ] `dashboard/package.json` build script -- `"build": "node esbuild.config.mjs"`
- [ ] `dashboard/dist/` directory -- build output location
- [ ] Verification script: inline hex color count check (can be a Makefile target)

## Sources

### Primary (HIGH confidence)
- `dashboard/src/index.js` -- 5367 lines, direct source analysis; all counts verified (377 hex refs, 78 inline style hex, 16 keyframes, 0 reduced-motion queries)
- `scripts/deploy-dashboard.sh` -- deploy script analysis; line 14 `WORKER_FILE`, line 45 single `-F` upload
- `dashboard/wrangler.toml` -- `main = "src/index.js"`, KV binding
- `dashboard/package.json` -- wrangler 4.72+ only devDep
- [Cloudflare Workers Bundling](https://developers.cloudflare.com/workers/wrangler/bundling/) -- esbuild is the default bundler
- [MDN: prefers-reduced-motion](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion) -- 97%+ browser support
- [MDN: CSS Custom Properties](https://developer.mozilla.org/en-US/docs/Web/CSS/Using_CSS_custom_properties) -- 97%+ browser support
- npm registry: esbuild v0.27.4 (verified 2026-03-19)

### Secondary (MEDIUM confidence)
- [Chrome: Hardware-Accelerated Animations](https://developer.chrome.com/blog/hardware-accelerated-animations) -- GPU compositing for SVG (supports claim that `left` animation is expensive)
- [W3C: WCAG 2.1 SC 2.3.3](https://www.w3.org/WAI/WCAG21/Understanding/animation-from-interactions.html) -- motion accessibility requirement

### Tertiary (LOW confidence)
- SVG `fill="var(--x)"` via innerHTML injection: works in all modern browsers per MDN, but no explicit Cloudflare Workers / Worker-served HTML testing found. Needs validation in Wave 1.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- esbuild is what Wrangler uses; CSS custom properties already in use
- Architecture: HIGH -- file split boundaries derived from actual section headers in source code
- Pitfalls: HIGH -- every pitfall verified against actual source lines with grep counts
- Color extraction: MEDIUM -- exact count of colors that need extraction vs exemption (stonesRockSVG) needs per-line audit

**Research date:** 2026-03-19
**Valid until:** 2026-04-19 (stable domain; esbuild and CSS specs are mature)
