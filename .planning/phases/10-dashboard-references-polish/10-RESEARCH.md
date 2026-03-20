# Phase 10: Dashboard References + Polish - Research

**Researched:** 2026-03-20
**Domain:** Dashboard frontend rendering (Cloudflare Worker + vanilla JS client), font self-hosting, SVG touch interaction
**Confidence:** HIGH

## Summary

Phase 10 addresses five requirements: enhanced reference display (REF-05), graph blank space fix (FIX-01), dynamic OG image (OG-01), font self-hosting (FONT-01), and touch pan/zoom (TOUCH-01). All five are purely frontend/Worker modifications with no new dependencies.

The reference data pipeline is already complete from Phase 09: `scan-references.py` produces `.references-db`, `push-dashboard.sh` syncs it to KV `references` key, the Worker `/api/references` endpoint serves it, and the client fetches it into `refData`. The critical finding is a **data shape mismatch**: the client currently expects `refData.sources` (line 2578 of shell.js) but the scanner produces `refData.files`. Phase 10 must update `renderDetail()` to read from `refData.files[path].references` instead.

The four polish items are independent of each other and of REF-05. Each is a contained change in one or two files. Font self-hosting requires downloading JetBrains Mono WOFF2 files and serving them from the Worker since Cloudflare Fonts does not apply to Workers that generate their own HTML.

**Primary recommendation:** Implement all five items as independent tasks. REF-05 modifies `renderDetail()` in shell.js. The four polish items each touch different parts of the codebase with zero overlap.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Colored pill badges per type: PAPER (--blue), TEXTBOOK (--purple), EXPERIMENT (--green), OPEN (--amber)
- Each reference entry shows: [TYPE] citation + description/relevance text below
- Citations with URLs are clickable links (opens in new tab) -- citation text itself is the link, no separate URL display
- References without URLs show as plain text (not linked)
- References section appears in detail panel below existing node info (sorry status, dependencies)
- Data comes from `refData` already fetched from `/api/references`
- OG image: U-loop logo on left, "PhysProof" + "Formal Physics in Lean4" centered, stats bar at bottom showing proved/open counts
- Dark background (matches dashboard dark theme), 1200x630px SVG
- Stats are dynamic -- read from KV at request time (already implemented in index.js)
- Touch pan/zoom: ~80 lines vanilla JS for pinch-to-zoom and drag-to-pan on SVG graph
- Only applies to SVG graph view (tablet/desktop), not phone list view
- Font: try Cloudflare Fonts first, fallback download JetBrains Mono WOFF2

### Claude's Discretion
- Exact pill badge CSS (padding, border-radius, font-size)
- Graph blank space root cause investigation and fix
- Font self-hosting technique (Cloudflare Fonts vs. inline WOFF2)
- Touch event handler implementation details
- OG image SVG layout specifics (exact positioning, font sizes)

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| REF-05 | Node detail panel displays typed reference badges with clickable links and relevance text | Data pipeline complete from Phase 09. `refData.files[path].references` contains typed entries with `citation`, `description`, `urls` fields. Existing badge CSS pattern (`.detail-link-badge`) reusable. Theme vars `--blue`, `--purple`, `--green`, `--amber` already defined. |
| FIX-01 | Graph view has no blank space gap on the left side | Graph layout uses `offX` (30px) left padding with `gx(n) = offX + lx * colW + colW/2`. The SVG viewBox starts at `0,0` but content starts at pixel 100. Likely fix: reduce offX or shift viewBox. Investigation needed during execution. |
| OG-01 | OG preview image shows current proof stats | `/og-image.png` route exists in `index.js` with static SVG. KV state already read for `ogDesc` in HTML route (line 55-61). Same pattern applies to OG image route -- read KV, inject stats into SVG template. |
| FONT-01 | Critical fonts self-hosted (no Google Fonts CDN dependency) | Cloudflare Fonts does NOT work for Workers generating their own HTML (it rewrites origin responses only). Must download JetBrains Mono WOFF2 (400, 600, 700 weights, OFL-1.1 license) and serve from Worker or embed as base64 in CSS. |
| TOUCH-01 | SVG graph supports touch pan/zoom on mobile and tablet | SVG is rendered into `#graph-svg` div with `overflow: auto` on `.graph-wrap`. Touch events: use `touchstart`/`touchmove`/`touchend` with two-finger distance tracking for pinch-zoom and single-finger for pan. Apply transform via SVG `viewBox` manipulation or CSS transform. |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Cloudflare Worker | ES2022 | Server-side HTML/SVG generation, KV reads | Existing infrastructure |
| Vanilla JS (ES5 browser) | N/A | Client-side rendering in shell.js | Existing pattern, no framework |
| CSS custom properties | N/A | Theming via `light-dark()` | Existing design system |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| JetBrains Mono | 2.304 (WOFF2) | Self-hosted monospace font | Replace Google Fonts CDN links |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Self-hosted WOFF2 | Cloudflare Fonts toggle | CF Fonts only works on proxied origins, not Worker-generated HTML |
| Self-hosted WOFF2 | jsDelivr CDN for @fontsource/jetbrains-mono | Still a third-party CDN -- defeats the purpose of FONT-01 |
| Vanilla touch handlers | svg-pan-zoom library | Adds a dependency for ~80 lines of code |
| SVG viewBox manipulation | CSS transform for zoom | ViewBox is more natural for SVG; CSS transform can cause blurriness |

**Installation:**
```bash
# No npm installs needed. Download font files directly:
# JetBrains Mono WOFF2 from GitHub releases or google-webfonts-helper
# Place in dashboard/src/fonts/ or inline in CSS
```

## Architecture Patterns

### Recommended Project Structure
```
dashboard/src/
  fonts/                    # NEW: WOFF2 font files (or inline in CSS)
    jetbrains-mono-400.woff2
    jetbrains-mono-600.woff2
    jetbrains-mono-700.woff2
  html/
    shell.js                # MODIFY: renderDetail() reference badges, touch handlers
  styles/
    base.js                 # MODIFY: reference badge CSS, @font-face rules
    theme.js                # MODIFY: add badge color vars for PAPER/TEXTBOOK/EXPERIMENT/OPEN
  index.js                  # MODIFY: OG image SVG with dynamic stats
```

### Pattern 1: Reference Badge Rendering
**What:** Render typed reference entries from `.references-db` as pill-badged items in the detail panel
**When to use:** In `renderDetail()` when a node has matching file references in `refData`
**Example:**
```javascript
// Source: Existing pattern from shell.js lines 2601-2607 (link badges)
// Data shape from .references-db:
// refData.files["PhysProof/Path/To/File.lean"].references = [
//   { type: "PAPER", citation: "...", description: "...", url: null, urls: ["https://..."] }
// ]

var fileRefs = [];
if (refData && refData.files && n.file) {
  var fullPath = 'PhysProof/' + n.file;
  var fileData = refData.files[fullPath];
  if (fileData && fileData.references) {
    fileRefs = fileData.references;
  }
}

fileRefs.forEach(function(ref) {
  var typeLower = ref.type.toLowerCase();  // "paper", "textbook", "experiment", "open"
  html += '<div class="ref-entry">';
  html += '<span class="detail-link-badge ' + typeLower + '">' + esc(ref.type) + '</span>';
  // Citation: linked if URL available, plain text otherwise
  var linkUrl = (ref.urls && ref.urls.length > 0) ? ref.urls[0] : ref.url;
  if (linkUrl) {
    html += '<a href="' + esc(linkUrl) + '" target="_blank" rel="noopener">' + esc(ref.citation) + '</a>';
  } else {
    html += '<span style="color:var(--text-dim)">' + esc(ref.citation) + '</span>';
  }
  // Description/relevance below
  if (ref.description) {
    html += '<div class="ref-relevance">' + esc(ref.description) + '</div>';
  }
  html += '</div>';
});
```

### Pattern 2: Touch Pan/Zoom on SVG
**What:** Two-finger pinch-to-zoom and one-finger drag-to-pan on the SVG graph container
**When to use:** On `#graph-svg` container for tablet/desktop (graph-wrap is hidden on phone via CSS)
**Example:**
```javascript
// Source: Standard touch event pattern (DOM Touch Events spec)
// Applied to .graph-wrap which has overflow: auto

function initTouchPanZoom() {
  var wrap = document.querySelector('.graph-wrap');
  var svg = wrap ? wrap.querySelector('svg') : null;
  if (!wrap || !svg) return;

  var initialDist = 0;
  var initialViewBox = null;
  var lastMid = null;

  function dist(t) {
    var dx = t[1].clientX - t[0].clientX;
    var dy = t[1].clientY - t[0].clientY;
    return Math.hypot(dx, dy);
  }

  function mid(t) {
    return {
      x: (t[0].clientX + t[1].clientX) / 2,
      y: (t[0].clientY + t[1].clientY) / 2
    };
  }

  wrap.addEventListener('touchstart', function(e) {
    if (e.touches.length === 2) {
      e.preventDefault();
      initialDist = dist(e.touches);
      lastMid = mid(e.touches);
      // Parse current viewBox
      var vb = svg.getAttribute('viewBox').split(/\s+/).map(Number);
      initialViewBox = { x: vb[0], y: vb[1], w: vb[2], h: vb[3] };
    }
  }, { passive: false });

  wrap.addEventListener('touchmove', function(e) {
    if (e.touches.length === 2 && initialViewBox) {
      e.preventDefault();
      var scale = initialDist / dist(e.touches);  // inverse: spread = zoom in
      var curMid = mid(e.touches);
      // Compute new viewBox dimensions
      var newW = initialViewBox.w * scale;
      var newH = initialViewBox.h * scale;
      // Pan offset (convert screen px to SVG units)
      var ratio = initialViewBox.w / wrap.clientWidth;
      var dx = (lastMid.x - curMid.x) * ratio;
      var dy = (lastMid.y - curMid.y) * ratio;
      svg.setAttribute('viewBox',
        (initialViewBox.x + dx) + ' ' + (initialViewBox.y + dy) + ' ' + newW + ' ' + newH);
    }
  }, { passive: false });

  wrap.addEventListener('touchend', function(e) {
    if (e.touches.length < 2) {
      initialViewBox = null;
    }
  });
}
```

### Pattern 3: Dynamic OG Image
**What:** Read stats from KV and inject into SVG template string
**When to use:** In `/og-image.png` route handler in index.js
**Example:**
```javascript
// Source: Existing pattern from index.js lines 54-61 (KV read for ogDesc)
if (path === "/og-image.png") {
  var done = 0, open = 0;
  try {
    var state = await env.PHYSPROOF.get("current-state", "json");
    var stats = state && state.sorry_db && state.sorry_db.stats ? state.sorry_db.stats : {};
    done = typeof stats.done === 'number' ? stats.done : 0;
    open = typeof stats.total === 'number' ? stats.total : 0;
  } catch (e) { /* defaults */ }

  var ogSvg = '<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630" ...>'
    // ... logo, title, subtitle ...
    + '<text ...>' + done + ' proved</text>'
    + '<text ...>' + open + ' open</text>'
    + '</svg>';
  // ...
}
```

### Anti-Patterns to Avoid
- **Modifying refData shape at the API level:** The `/api/references` endpoint returns `.references-db` as-is. Do NOT restructure on the server; match client code to the actual data shape.
- **Adding WOFF2 as base64 inline in CSS:** The user's CONTEXT.md says to try Cloudflare Fonts first, fallback to download. Base64 inline is explicitly out of scope in REQUIREMENTS.md.
- **Using CSS transform for SVG zoom:** SVG viewBox manipulation is the canonical approach; CSS transforms can cause bitmap scaling artifacts.
- **Touch handlers on the wrong element:** Attach to `.graph-wrap`, not to the `svg` element itself, since `.graph-wrap` is the scrollable container.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Font subsetting | Custom WOFF2 subsetter | Pre-built WOFF2 from JetBrains releases or google-webfonts-helper | Font subsetting is complex; prebuilt files cover latin subset |
| SVG rendering for OG images | Canvas/PNG generation | SVG served as image/svg+xml | SVG is already the pattern (Phase 08), works on most platforms |
| Touch gesture library | Full gesture recognizer | ~50 lines: touchstart/move/end with distance calculation | Only need pinch-zoom + pan, no rotation/swipe/long-press |

**Key insight:** All five requirements are modifications to existing code patterns. No new abstractions or libraries needed. The main risk is correctly wiring the reference data shape mismatch.

## Common Pitfalls

### Pitfall 1: refData Shape Mismatch
**What goes wrong:** Client reads `refData.sources` but scanner produces `refData.files`. References never display.
**Why it happens:** Phase 09 introduced the scanner with a different data shape than the pre-existing (unpopulated) endpoint default.
**How to avoid:** Update `renderDetail()` to check `refData.files[path]` instead of `refData.sources`. Keep the old `matchedSources` logic as a fallback for backward compatibility.
**Warning signs:** References section shows nothing despite `.references-db` having data.

### Pitfall 2: File Path Mismatch Between Node and refData
**What goes wrong:** `n.file` is `"Analysis/UnboundedOperator/Basic.lean"` but refData keys are `"PhysProof/Analysis/UnboundedOperator/Basic.lean"`.
**Why it happens:** Node `.file` field omits the `PhysProof/` prefix; scanner uses full path from project root.
**How to avoid:** Prepend `"PhysProof/"` to `n.file` before looking up in `refData.files`. See code example in Pattern 1 above.
**Warning signs:** Console shows refData loaded but no matches found for any node.

### Pitfall 3: Font Flash of Unstyled Text (FOUT)
**What goes wrong:** Page renders with system monospace font, then jumps to JetBrains Mono when WOFF2 loads.
**Why it happens:** @font-face with WOFF2 served from Worker may have latency on first load.
**How to avoid:** Use `font-display: swap` in @font-face declaration (already used by the Google Fonts approach). Preload the 400-weight WOFF2 with `<link rel="preload" as="font" type="font/woff2" crossorigin>`.
**Warning signs:** Layout shift on initial page load.

### Pitfall 4: Touch Pan Conflicts with Scroll
**What goes wrong:** Two-finger pinch-zoom on SVG also triggers browser page zoom or scroll.
**Why it happens:** Default touch behavior includes browser zoom and scroll.
**How to avoid:** Call `e.preventDefault()` on `touchstart` and `touchmove` when `touches.length === 2`. Use `{ passive: false }` on the event listener to allow `preventDefault()`. Note: the existing `touch-action: manipulation` CSS on `.graph-wrap` may help but is not sufficient for pinch gestures.
**Warning signs:** Page zooms in/out when trying to zoom the SVG graph.

### Pitfall 5: OG Image Cache Staleness
**What goes wrong:** Social media platforms show outdated stats in OG preview.
**Why it happens:** OG images are heavily cached by Twitter/Facebook/LinkedIn crawlers.
**How to avoid:** Use `Cache-Control: public, max-age=3600` (1 hour, not 1 day) for the OG image. Accept that crawlers may cache for 24-48h regardless.
**Warning signs:** Stats shown on social media don't match current dashboard.

### Pitfall 6: SVG OG Image Compatibility
**What goes wrong:** Some platforms (notably iMessage, some Android apps) don't render SVG OG images.
**Why it happens:** SVG support in OG image rendering varies by platform.
**How to avoid:** This is a known limitation accepted in REQUIREMENTS.md (out of scope: workers-og/satori for PNG). The SVG approach works on Twitter, Facebook, LinkedIn, and most major platforms. Document the limitation.
**Warning signs:** Blank preview on certain messaging apps.

## Code Examples

### Reference Badge CSS (New Theme Variables)
```css
/* Source: Extend existing pattern from theme.js lines 111-119 */
/* Add to theme.js :root block */
--badge-paper-ref-bg: light-dark(#d6e4f1, #1a2a3a);
--badge-paper-ref-text: light-dark(#2e6094, #5b9bd5);
--badge-textbook-bg: light-dark(#ead6f0, #2a1a2a);
--badge-textbook-text: light-dark(#8944a8, #bb7bdb);
--badge-experiment-bg: light-dark(#d6efd6, #1a2a1a);
--badge-experiment-text: light-dark(#3a8a3a, #6bbd6b);
--badge-open-bg: light-dark(#f0ead6, #2a2a1a);
--badge-open-text: light-dark(#9a8832, #dbbb5b);

/* Add to base.js after existing .detail-link-badge rules (line 197) */
.detail-link-badge.paper { background: color-mix(in srgb, var(--blue) 13%, transparent); color: var(--blue); }
.detail-link-badge.textbook { background: color-mix(in srgb, var(--purple) 13%, transparent); color: var(--purple); }
.detail-link-badge.experiment { background: color-mix(in srgb, var(--green) 13%, transparent); color: var(--green); }
.detail-link-badge.open { background: color-mix(in srgb, var(--amber) 13%, transparent); color: var(--amber); }
.ref-entry { margin-bottom: 6px; }
.ref-relevance { font-size: 9px; color: var(--text3); margin-top: 2px; line-height: 1.4; padding-left: 0; }
```

Note: The CONTEXT.md specifies PAPER=--blue, TEXTBOOK=--purple, EXPERIMENT=--green, OPEN=--amber. The existing theme already has `--badge-paper-bg/text` (blue tones) which aligns. The `color-mix(in srgb, var(...) 13%, transparent)` pattern is already used throughout the codebase for semi-transparent badge backgrounds.

### Font Self-Hosting (@font-face)
```css
/* Replace Google Fonts link tags with @font-face in CSS */
@font-face {
  font-family: 'JetBrains Mono';
  font-style: normal;
  font-weight: 400;
  font-display: swap;
  src: url('/fonts/jetbrains-mono-v21-latin-regular.woff2') format('woff2');
}
@font-face {
  font-family: 'JetBrains Mono';
  font-style: normal;
  font-weight: 600;
  font-display: swap;
  src: url('/fonts/jetbrains-mono-v21-latin-600.woff2') format('woff2');
}
@font-face {
  font-family: 'JetBrains Mono';
  font-style: normal;
  font-weight: 700;
  font-display: swap;
  src: url('/fonts/jetbrains-mono-v21-latin-700.woff2') format('woff2');
}
```

The Worker needs a route to serve these files:
```javascript
// In index.js, add before SPA route:
if (path.startsWith("/fonts/") && path.endsWith(".woff2")) {
  // Font files can be: (a) imported as binary at build time, or
  // (b) stored in KV/R2, or (c) inlined as base64 in JS module.
  // Approach (a) is simplest with esbuild's binary loader.
  return new Response(fontData, {
    headers: {
      "Content-Type": "font/woff2",
      "Cache-Control": "public, max-age=31536000, immutable",
      "Access-Control-Allow-Origin": "*"
    }
  });
}
```

**Approach recommendation:** Import WOFF2 files as binary ArrayBuffers via esbuild's `loader: { '.woff2': 'binary' }` option. This bundles fonts directly into the Worker script (each weight is ~40KB WOFF2, total ~120KB for 3 weights). This avoids needing KV/R2 for font storage.

### Serving Fonts via esbuild Binary Import
```javascript
// In a new file: dashboard/src/fonts/fonts.js
import regular from './jetbrains-mono-v21-latin-regular.woff2';
import semibold from './jetbrains-mono-v21-latin-600.woff2';
import bold from './jetbrains-mono-v21-latin-700.woff2';

export const FONTS = {
  'jetbrains-mono-v21-latin-regular.woff2': regular,
  'jetbrains-mono-v21-latin-600.woff2': semibold,
  'jetbrains-mono-v21-latin-700.woff2': bold
};
```

```javascript
// In esbuild.config.mjs, add to build options:
loader: { '.woff2': 'binary' }
```

### OG Image with Dynamic Stats
```javascript
// Source: Extend existing /og-image.png route in index.js (lines 24-43)
if (path === "/og-image.png") {
  var done = 0, open = 0;
  try {
    var state = await env.PHYSPROOF.get("current-state", "json");
    var stats = state && state.sorry_db && state.sorry_db.stats ? state.sorry_db.stats : {};
    done = typeof stats.done === 'number' ? stats.done : 0;
    open = typeof stats.total === 'number' ? stats.total : 0;
  } catch (e) { /* defaults remain 0 */ }

  var ogSvg = '<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630" viewBox="0 0 1200 630">'
    + '<rect width="1200" height="630" fill="#0a0a0f"/>'
    // U-loop logo (left side)
    + '<g transform="translate(200, 160) scale(2.4)">'
    + '<path d="M 20 18 V 60 A 30 30 0 0 0 80 60 V 22" fill="none" stroke="white" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>'
    + '<line x1="20" y1="40" x2="40" y2="40" stroke="white" stroke-width="5" stroke-linecap="round"/>'
    + '<line x1="60" y1="40" x2="80" y2="40" stroke="white" stroke-width="5" stroke-linecap="round"/>'
    + '<circle cx="20" cy="11" r="9" fill="white"/>'
    + '<circle cx="80" cy="11" r="9" fill="none" stroke="white" stroke-width="4"/>'
    + '</g>'
    // Title text (centered)
    + '<text x="700" y="260" text-anchor="middle" fill="white" font-family="monospace" font-size="56" font-weight="bold">PhysProof</text>'
    + '<text x="700" y="320" text-anchor="middle" fill="#a0a0a0" font-family="monospace" font-size="26">Formal Physics in Lean4</text>'
    // Stats bar (bottom)
    + '<rect x="200" y="480" width="800" height="60" rx="8" fill="#1a1a1a"/>'
    + '<text x="400" y="518" text-anchor="middle" fill="#1D9E75" font-family="monospace" font-size="28" font-weight="bold">' + done + ' proved</text>'
    + '<text x="600" y="518" text-anchor="middle" fill="#555" font-family="monospace" font-size="28">|</text>'
    + '<text x="800" y="518" text-anchor="middle" fill="#BA7517" font-family="monospace" font-size="28" font-weight="bold">' + open + ' open</text>'
    + '</svg>';

  return new Response(ogSvg, {
    headers: {
      "Content-Type": "image/svg+xml; charset=utf-8",
      "Cache-Control": "public, max-age=3600"
    }
  });
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Google Fonts CDN `<link>` | Self-hosted WOFF2 via @font-face | Industry shift ~2022-2024 | Eliminates third-party DNS/TLS, GDPR-compliant |
| External font CDN | Bundle fonts in Worker script | esbuild binary loader support (stable since 2022) | Zero external requests for fonts |
| refData.sources (empty) | refData.files (Phase 09 scanner) | Phase 09, 2026-03-20 | Actual structured reference data now available |

**Deprecated/outdated:**
- Google Fonts `<link>` approach: Still works but creates unnecessary third-party dependency. FONT-01 requires removal.
- `refData.sources` structure: Was the assumed shape before Phase 09. The scanner produces `refData.files` instead.

## Open Questions

1. **Graph blank space root cause**
   - What we know: `offX = 30` creates left padding; nodes at x=0 are centered at pixel 100 in a ~1740px wide SVG. Phase labels draw a background rect starting at x=0. The visual gap depends on which phases are expanded and how the SVG scales to container width.
   - What's unclear: Whether the gap is from `offX`, from the SVG `viewBox` not being tight to content, or from CSS scaling. Requires visual inspection.
   - Recommendation: The implementor should inspect the live dashboard, try reducing `offX` to 10, or shifting the viewBox to `-10 0 W svgH` to pull content left. This is an investigation-during-execution item per CONTEXT.md.

2. **WOFF2 bundle size impact**
   - What we know: JetBrains Mono WOFF2 latin subset is ~40KB per weight, ~120KB for 3 weights. The current Worker bundle is unknown size.
   - What's unclear: Whether 120KB additional bundle size hits any Worker limits.
   - Recommendation: Cloudflare Worker script size limit is 10MB (paid) / 1MB (free). At 120KB for fonts, this is well within limits. Verify the current bundle size before and after.

3. **esbuild binary loader for WOFF2**
   - What we know: esbuild supports `loader: { '.woff2': 'binary' }` which imports files as Uint8Array.
   - What's unclear: Whether the current esbuild.config.mjs needs modification and how to convert the imported binary to a Response body.
   - Recommendation: Read esbuild.config.mjs during implementation. The pattern is: `import fontData from './font.woff2'` then `new Response(fontData, { headers: ... })`.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual browser testing (no automated test framework exists for dashboard) |
| Config file | none |
| Quick run command | `cd dashboard && npm run build && npx wrangler dev` (local preview) |
| Full suite command | Manual: open http://localhost:8787 and verify each requirement |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| REF-05 | Clicking a node with references shows typed badges with clickable links and relevance text | manual | Open dashboard, click a node (e.g. SpectralTheorem), verify colored badges appear | N/A |
| FIX-01 | Graph view renders without blank space gap on the left side | manual | Open dashboard graph view, visually verify no left gap | N/A |
| OG-01 | OG preview image shows current proof stats | manual | `curl -s http://localhost:8787/og-image.png` and verify SVG contains stats | N/A |
| FONT-01 | Dashboard loads fonts without any request to fonts.googleapis.com | manual | Open DevTools Network tab, reload, verify no googleapis.com requests | N/A |
| TOUCH-01 | Users can pan and zoom SVG graph using touch gestures | manual | Open on tablet/touch device, two-finger pinch on graph | N/A |

### Sampling Rate
- **Per task commit:** `cd dashboard && npm run build` (esbuild succeeds)
- **Per wave merge:** `npx wrangler dev` + manual browser check
- **Phase gate:** All 5 requirements verified visually before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] Download JetBrains Mono WOFF2 files (3 weights, latin subset) to `dashboard/src/fonts/`
- [ ] Verify esbuild binary loader configuration works for WOFF2 imports
- [ ] Verify `wrangler dev` runs successfully with current codebase before any changes

## Sources

### Primary (HIGH confidence)
- `dashboard/src/html/shell.js` lines 2574-2638 -- existing renderDetail() reference rendering code
- `dashboard/src/html/shell.js` lines 1691-1801 -- renderGraph() layout and coordinate system
- `dashboard/src/html/shell.js` lines 3948-3954 -- refData fetch and assignment
- `dashboard/src/html/shell.js` lines 27-32 -- Google Fonts link tags (to be replaced)
- `dashboard/src/index.js` lines 24-43 -- existing /og-image.png route
- `dashboard/src/index.js` lines 54-61 -- KV state read for OG description
- `dashboard/src/api/routes.js` lines 132-135 -- /api/references endpoint
- `dashboard/src/api/routes.js` line 164 -- /api/sync stores references in KV
- `dashboard/src/styles/theme.js` -- all color variables including badge colors
- `dashboard/src/styles/base.js` lines 190-197 -- existing .detail-link-badge CSS
- `.references-db` -- actual data shape: `{ files: { path: { references: [...] } }, stats: {...} }`
- `scripts/scan-references.py` -- scanner producing `.references-db`
- `scripts/push-dashboard.sh` lines 97-111 -- references included in sync payload

### Secondary (MEDIUM confidence)
- [Cloudflare Fonts docs](https://developers.cloudflare.com/speed/optimization/content/fonts/) -- confirmed it rewrites origin responses only, not applicable to Workers generating HTML
- [JetBrains Mono GitHub](https://github.com/JetBrains/JetBrainsMono) -- OFL-1.1 license, WOFF2 files available
- [DOM Gestures article](https://danburzo.ro/dom-gestures/) -- touch pan/zoom implementation patterns

### Tertiary (LOW confidence)
- esbuild binary loader for WOFF2 files -- based on esbuild documentation, not tested in this specific project

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- no new dependencies, all modifications to existing code
- Architecture: HIGH -- all patterns verified against actual source code
- Pitfalls: HIGH -- data shape mismatch verified by reading both producer and consumer code
- Reference display: HIGH -- existing badge pattern documented with exact line numbers
- Font self-hosting: MEDIUM -- Cloudflare Fonts inapplicability is confident but esbuild binary loader approach needs runtime verification
- Touch pan/zoom: MEDIUM -- standard DOM API pattern but interaction with existing scroll behavior needs testing
- Graph blank space fix: LOW -- root cause hypothesized but not confirmed; requires visual investigation

**Research date:** 2026-03-20
**Valid until:** 2026-04-20 (stable codebase, no external API dependencies)
