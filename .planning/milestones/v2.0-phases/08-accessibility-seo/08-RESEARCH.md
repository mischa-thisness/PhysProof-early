# Phase 08: Accessibility + SEO - Research

**Researched:** 2026-03-20
**Domain:** Web accessibility (WCAG 2.1 AA), ARIA composite widgets, OpenGraph protocol, HTTP caching
**Confidence:** HIGH

## Summary

Phase 08 adds accessibility (ARIA labels, focus management, keyboard navigation) and SEO (OpenGraph meta tags, Cache-Control headers) to the PhysProof dashboard. This is the final phase of v2.0 and operates on a stable DOM produced by Phases 05-07.

The codebase already has partial accessibility support: modals have `role="dialog"` and `aria-modal="true"` (except `lean-file-modal` and `journal-modal` which are missing them), graph SVG nodes have `role="button"`, `tabindex="0"`, and `aria-label`, the tab bar has `aria-label="Main navigation"`, and graph nodes already respond to Enter/Space keypresses. What's missing is: focus trapping in modals/drawer, a composite widget pattern for graph/list keyboard navigation (arrow keys between nodes), skip-navigation link, ARIA labels on close buttons and other interactive elements, landmark roles, OG meta tags, and Cache-Control headers.

The dashboard is a Cloudflare Worker serving server-side HTML (all DOM is in template literals in `shell.js`), with client-side vanilla JS for interactivity. OG meta tags can be injected dynamically by reading stats from KV in the Worker's `fetch` handler before constructing the HTML response. All accessibility changes go into `shell.js` (HTML attributes + JS handlers) and `base.js`/`components.js` (CSS for skip-nav, focus styles).

**Primary recommendation:** Use the `listbox` ARIA pattern with roving tabindex for both graph and list views (container is the single tab stop, arrow keys move between nodes, Enter/Space activates). For focus trapping, use a keydown listener approach (query focusable elements, wrap Tab at boundaries). For OG tags, modify `buildSpaHtml()` to accept `env` and inject meta tags with live stats from KV.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Composite widget pattern: Tab into graph/list region, arrow keys to move between nodes/items, Enter/Space to activate (open detail/drawer), Escape to close, Tab to exit region
- Same pattern for both SVG graph (desktop/tablet) and list view (phone) -- consistent regardless of viewport
- Graph region announced as "Graph, N nodes. Use arrow keys to navigate."
- List region announced as "Node list, N items. Use arrow keys to navigate."
- Individual nodes/items are NOT tab stops -- only the container is
- Every interactive element gets an accessible name via `aria-label` or visible text
- Modals: focus trap inside modal when open, restore focus to trigger on close
- Bottom drawer: focus trap inside drawer when open, restore focus on close
- Skip-navigation link: first focusable element, jumps to `#content`
- OG title: "PhysProof -- Formal Physics in Lean4"
- OG description: dynamic with live stats -- "{done} proofs done, {open} open -- Formalizing Yang-Mills from first principles."
- OG image: static PNG of U-loop logo on dark background, 1200x630px, served at `/og-image.png`
- Stats in OG description update on each server-side request (Worker has access to KV state)
- HTML pages: `no-cache` (always fresh for dynamic OG tags and stats)
- API responses (`/api/*`): `no-cache, no-store` (real-time data)
- Static assets (OG image): `public, max-age=86400` (cache 24h)

### Claude's Discretion
- Exact ARIA role attributes for graph nodes (e.g., `role="treeitem"` vs `role="option"`)
- Focus trap implementation technique (sentinel elements vs. JS keydown handler)
- Skip-nav link visibility (visible on focus, or always hidden)
- OG image generation approach (inline SVG converted to PNG, or pre-baked base64 PNG)
- Which elements get `tabindex` attributes and what values
- Cache-Control header values for non-API, non-HTML responses

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| A11Y-01 | All interactive elements have ARIA labels or accessible names | Inventory of elements needing labels documented below; existing labels on theme toggle, tab bar, graph nodes confirmed |
| A11Y-02 | Modals trap focus and restore focus on close | Focus trap pattern researched (keydown handler approach); 9 modals + 1 drawer identified |
| A11Y-03 | User can navigate graph nodes via keyboard (arrow keys or tab) | Listbox composite widget pattern with roving tabindex researched via WAI-ARIA APG |
| A11Y-04 | Skip-navigation link allows jumping past header to main content | Standard skip-nav pattern; `#content` div exists as target |
| SEO-01 | OpenGraph meta tags (og:title, og:description, og:image) present on all pages | Worker can read KV stats and inject meta tags server-side in buildSpaHtml() |
| SEO-02 | Caching headers set appropriately (Cache-Control for static assets, no-cache for API) | Current state: only RSS/report/badge have Cache-Control; HTML and API responses have none |
</phase_requirements>

## Standard Stack

No new libraries needed. All work is vanilla JS, HTML attributes, and Cloudflare Worker response headers.

### Core
| Technology | Purpose | Why Standard |
|------------|---------|--------------|
| WAI-ARIA 1.2 attributes | Accessible names, roles, states | W3C standard, supported by all screen readers |
| Roving tabindex pattern | Composite widget keyboard nav | WAI-ARIA APG recommended pattern for listbox/grid widgets |
| OpenGraph Protocol | Social media link previews | Facebook/Twitter/Slack/Discord all read og: meta tags |
| Cache-Control HTTP header | Browser/CDN caching behavior | Standard HTTP caching mechanism |

### Supporting
| Technology | Purpose | When to Use |
|------------|---------|-------------|
| `aria-activedescendant` | Alternative to roving tabindex | NOT recommended here -- roving tabindex auto-scrolls focused element into view, which matters for large graph |
| `inert` HTML attribute | Disable background when modal open | Modern alternative to manual focus trap; all major browsers support since 2023. However, our modals use `display:none`/`display:flex` toggle pattern, not `<dialog>`. Adding `inert` to `#app-shell` when modal opens is simpler than traversing focusable elements. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Roving tabindex | `aria-activedescendant` | activedescendant doesn't auto-scroll into view, roving tabindex handles this natively |
| JS keydown focus trap | `inert` on background | `inert` is cleaner but requires adding/removing attribute on `#app-shell`; both approaches viable |
| Pre-baked base64 PNG for OG image | Dynamic SVG-to-PNG via resvg-wasm | Dynamic generation is SEO-03 (v2.1+); static PNG is simpler and decided |

**Installation:** No packages to install.

## Architecture Patterns

### Recommended Changes by File

```
dashboard/src/
  html/shell.js          # ARIA attributes, keyboard handlers, focus trap, skip-nav link, landmark roles
  styles/base.js         # Skip-nav CSS, focus-visible styles
  styles/components.js   # Focus ring styles for list items, drawer focus styles
  index.js               # OG meta tags injection, Cache-Control headers, /og-image.png route
  api/routes.js          # Cache-Control headers on API responses
```

### Pattern 1: Composite Widget (Listbox) for Graph/List Navigation

**What:** The SVG graph view and the list view each become a single-tab-stop composite widget using the listbox pattern. The container gets `role="listbox"` + `tabindex="0"` + `aria-label`. Each node/item gets `role="option"` + `tabindex="-1"` + `aria-selected`. Arrow keys move focus between items using roving tabindex.

**When to use:** Any collection of selectable items where the user picks one at a time.

**Why `listbox` over `grid` or `tree`:**
- The graph and list are single-select collections of nodes (pick one to view details)
- `grid` is for 2D tabular data with rows/columns -- overkill here
- `tree` is for hierarchical expand/collapse -- nodes don't expand
- `listbox` is the simplest pattern that matches the semantics: a flat list of selectable options
- Source: [WAI-ARIA Listbox Pattern](https://www.w3.org/WAI/ARIA/apg/patterns/listbox/)

**Implementation sketch:**
```javascript
// On the SVG container (graph view):
// <svg role="listbox" tabindex="0" aria-label="Graph, 55 nodes. Use arrow keys to navigate.">
//   <g role="option" aria-selected="false" tabindex="-1" aria-label="Basic.lean" data-id="basic">...</g>
//   <g role="option" aria-selected="true" tabindex="0" aria-label="Adjoint.lean" data-id="adjoint">...</g>
// </svg>

// On the list view container:
// <div role="listbox" tabindex="0" aria-label="Node list, 55 items. Use arrow keys to navigate.">
//   <div role="option" aria-selected="false" tabindex="-1">Basic.lean</div>
//   ...
// </div>

// Keyboard handler (attached to container):
container.addEventListener('keydown', function(e) {
  var items = container.querySelectorAll('[role="option"]');
  var currentIndex = Array.from(items).indexOf(document.activeElement);
  // Or if using roving tabindex, find the one with tabindex="0"

  if (e.key === 'ArrowDown' || e.key === 'ArrowRight') {
    e.preventDefault();
    var next = Math.min(currentIndex + 1, items.length - 1);
    items[currentIndex].setAttribute('tabindex', '-1');
    items[next].setAttribute('tabindex', '0');
    items[next].focus();
  }
  if (e.key === 'ArrowUp' || e.key === 'ArrowLeft') {
    e.preventDefault();
    var prev = Math.max(currentIndex - 1, 0);
    items[currentIndex].setAttribute('tabindex', '-1');
    items[prev].setAttribute('tabindex', '0');
    items[prev].focus();
  }
  if (e.key === 'Home') { e.preventDefault(); moveFocusTo(items, 0); }
  if (e.key === 'End') { e.preventDefault(); moveFocusTo(items, items.length - 1); }
  if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); activateNode(); }
  if (e.key === 'Escape') { closeDrawer(); }
});
```

**Note on SVG:** SVG `<g>` elements with `role="option"` and `tabindex` work in all modern browsers. The existing code already uses `role="button"` and `tabindex="0"` on graph node `<g>` elements (line 1888 of shell.js) -- this changes to `role="option"` and `tabindex="-1"` (except the active one).

### Pattern 2: Focus Trap for Modals and Drawer

**What:** When a modal or drawer opens, keyboard focus is trapped inside it. Tab/Shift+Tab cycle through focusable elements within the modal. Escape closes it. Focus returns to the trigger element on close.

**Implementation approach:** JS keydown handler (recommended over sentinel elements).

**Why keydown handler over `inert`:** Both work. The `inert` approach (add `inert` to `#app-shell` when modal opens) is elegant but may interact unexpectedly with the modals being siblings of `#app-shell` in the DOM. The keydown handler approach is explicit and battle-tested.

```javascript
function trapFocus(modalEl, triggerEl) {
  var focusable = modalEl.querySelectorAll(
    'a[href], button:not([disabled]), textarea, input, select, [tabindex]:not([tabindex="-1"])'
  );
  var first = focusable[0];
  var last = focusable[focusable.length - 1];

  first && first.focus();

  function handleKeydown(e) {
    if (e.key === 'Escape') {
      closeModal(modalEl);
      triggerEl && triggerEl.focus();
      return;
    }
    if (e.key !== 'Tab') return;
    if (e.shiftKey) {
      if (document.activeElement === first) { e.preventDefault(); last.focus(); }
    } else {
      if (document.activeElement === last) { e.preventDefault(); first.focus(); }
    }
  }

  modalEl.addEventListener('keydown', handleKeydown);
  // Return cleanup function
  return function() { modalEl.removeEventListener('keydown', handleKeydown); };
}
```

**Modals to trap (9 total):**
1. `claude-md-modal` -- has `role="dialog"` + `aria-modal="true"`
2. `fun100-modal` -- has `role="dialog"` + `aria-modal="true"`
3. `crazy200-modal` -- has `role="dialog"` + `aria-modal="true"`
4. `lean-file-modal` -- MISSING `role="dialog"` + `aria-modal="true"`
5. `blueprint-modal` -- has `role="dialog"` + `aria-modal="true"`
6. `wheeler-essay-modal` -- has `role="dialog"` + `aria-modal="true"`
7. `journal-modal` -- MISSING `role="dialog"` + `aria-modal="true"`
8. `privacy-modal` -- has `role="dialog"` + `aria-modal="true"`
9. `analytics-modal` -- has `role="dialog"` + `aria-modal="true"`

**Drawer (1):**
- `detail-drawer` -- needs `role="dialog"` + `aria-modal="true"` + `aria-label="Node details"`

### Pattern 3: Skip Navigation Link

**What:** A visually hidden link that becomes visible on focus, positioned as the first focusable element in the page. Jumps focus to `#content`.

```html
<a href="#content" class="skip-nav">Skip to main content</a>
```

```css
.skip-nav {
  position: absolute;
  top: -100%;
  left: 16px;
  z-index: 200;
  padding: 8px 16px;
  background: var(--bg1);
  color: var(--text);
  border: 2px solid var(--amber);
  border-radius: 4px;
  font-size: 12px;
  font-weight: 600;
  text-decoration: none;
}
.skip-nav:focus {
  top: 8px;
}
```

**Placement:** Immediately after `<body>`, before `<div id="app-shell">`.

### Pattern 4: Dynamic OG Meta Tags

**What:** Inject OpenGraph meta tags into the HTML `<head>` at request time, with live stats from KV.

**Implementation:** Modify `buildSpaHtml()` to accept stats parameters, and modify `index.js` to fetch stats from KV before rendering.

```javascript
// index.js - modified SPA route handler:
if (path === "/" || path === "/index.html" || path === "/live" || path === "/learn") {
  // Fetch sorry stats from KV for OG description
  const state = await env.PHYSPROOF.get("current-state", "json");
  const stats = state?.sorry_db?.stats || {};
  const done = stats.done || 0;
  const open = stats.total || 0;
  const ogDesc = `${done} proofs done, ${open} open — Formalizing Yang-Mills from first principles.`;

  return new Response(buildSpaHtml({ ogDescription: ogDesc }), {
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      "Cache-Control": "no-cache"
    }
  });
}

// shell.js - modified buildSpaHtml():
export function buildSpaHtml(opts = {}) {
  const ogDesc = opts.ogDescription || 'Formalizing Yang-Mills from first principles in Lean4.';
  const ogTags = `
<meta property="og:title" content="PhysProof — Formal Physics in Lean4">
<meta property="og:description" content="${ogDesc}">
<meta property="og:image" content="https://physproof.thisness.us/og-image.png">
<meta property="og:type" content="website">
<meta property="og:url" content="https://physproof.thisness.us/">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="PhysProof — Formal Physics in Lean4">
<meta name="twitter:description" content="${ogDesc}">
<meta name="twitter:image" content="https://physproof.thisness.us/og-image.png">
`;
  return HTML_HEAD
    + ogTags
    + '<style>\n'
    + /* ... CSS ... */
    + '</style>\n</head>\n'
    + HTML_BODY;
}
```

### Pattern 5: OG Image as Base64 PNG

**What:** Serve a static 1200x630 PNG at `/og-image.png`. The simplest approach is to embed a base64-encoded PNG as a constant in a JS module, decoded at request time.

**Why base64 over file:** Cloudflare Workers don't have filesystem access. Options are: (a) base64 constant in code, (b) store in KV, (c) external URL. Base64 in code is simplest and eliminates a KV read. At 1200x630 with a simple logo on dark background, the PNG should be 10-30KB, which is ~15-40KB base64 -- acceptable for a Worker bundle.

**Alternative:** Store in KV and serve from there. Slightly cleaner for large images but adds a KV read per request.

**Recommendation:** Pre-bake the PNG (render the U-loop SVG logo on a dark background at 1200x630, export as PNG), base64-encode it, and embed as a constant. Serve at `/og-image.png` with `Content-Type: image/png` and `Cache-Control: public, max-age=86400`.

### Anti-Patterns to Avoid
- **Adding `tabindex="0"` to every graph node individually:** This makes all nodes tab stops, which is terrible UX for 55+ nodes. Only the container should be a tab stop.
- **Using `aria-hidden="true"` on modal backgrounds instead of focus trapping:** `aria-hidden` hides from screen readers but doesn't prevent keyboard focus from escaping.
- **Omitting `aria-modal="true"` on dialogs:** Screen readers may not announce the modal properly.
- **Client-side JS for OG tags:** Social media crawlers don't execute JavaScript. OG tags must be in the initial HTML response.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Keyboard nav for collections | Custom key handler from scratch | WAI-ARIA listbox pattern | Screen readers expect specific roles/key bindings; non-standard patterns confuse users |
| Focus visible styling | Custom `:focus` outlines | `:focus-visible` pseudo-class | Browser-native; only shows focus ring for keyboard users, not mouse clicks |
| Social preview images | Dynamic SVG-to-PNG at request time | Pre-baked static PNG | Dynamic generation is v2.1+ (SEO-03); static is simpler and correct for this phase |

**Key insight:** Accessibility patterns are standardized for a reason -- assistive technologies have specific expectations about how roles, states, and keyboard interactions work. Deviating from WAI-ARIA APG patterns makes the widget LESS accessible, not more.

## Common Pitfalls

### Pitfall 1: SVG Focus and tabindex Behavior
**What goes wrong:** SVG `<g>` elements with `tabindex` may not receive focus consistently across browsers. Firefox historically had issues with `tabindex` on SVG elements inside `<foreignObject>`.
**Why it happens:** SVG focus management is not as well-standardized as HTML.
**How to avoid:** Test in Chrome, Firefox, and Safari. The existing code already uses `tabindex="0"` on `<g>` elements and it works (line 1888), so the pattern is proven in this codebase. When switching to roving tabindex, keep the same element structure.
**Warning signs:** Focus not moving visually in the SVG, or screen reader not announcing the focused node.

### Pitfall 2: Focus Restoration After Modal Close
**What goes wrong:** After closing a modal, focus goes to `<body>` instead of the element that opened the modal.
**Why it happens:** The trigger element reference is lost, or the trigger was inside dynamically rendered content that got re-rendered.
**How to avoid:** Store the trigger element reference when opening the modal. On close, call `triggerEl.focus()`. If trigger might be removed from DOM (re-renders), store a selector instead and re-query.
**Warning signs:** After closing a modal, pressing Tab focuses the first element in the page instead of near where the user was.

### Pitfall 3: Modals as Siblings of App Shell
**What goes wrong:** The 9 modals are siblings of `#app-shell` in the DOM (they're inside `<body>` but outside `#app-shell`). This means `inert` on `#app-shell` alone won't prevent focus from reaching other open modals.
**Why it happens:** The DOM structure puts modals at the top level.
**How to avoid:** If using `inert`, set it on ALL siblings of the open modal, not just `#app-shell`. Or use the keydown handler approach which doesn't care about DOM position.
**Warning signs:** Focus escaping from one modal to another modal's close button.

### Pitfall 4: Dynamic Content Breaks Focus Trap
**What goes wrong:** `renderStats()`, `renderDetail()`, and similar functions re-render HTML inside open modals, which can destroy the list of focusable elements cached by the focus trap.
**Why it happens:** Focus trap queries focusable elements once at open time; dynamic re-renders add/remove elements.
**How to avoid:** Re-query focusable elements on each Tab keypress (cheap operation), don't cache the node list.
**Warning signs:** Tab key stops cycling after content inside a modal/drawer updates.

### Pitfall 5: OG Description XSS via Stats
**What goes wrong:** If sorry stats contain unexpected characters (quotes, angle brackets), the OG description meta tag could break or be exploited.
**Why it happens:** Stats are numbers from KV, but KV data could theoretically be corrupted.
**How to avoid:** Sanitize the OG description string -- escape `"`, `<`, `>`, `&`. Stats should always be integers; validate before interpolation.
**Warning signs:** Social previews showing broken text or no preview at all.

### Pitfall 6: Listbox Inside SVG
**What goes wrong:** Putting `role="listbox"` on an `<svg>` element may not be recognized by all screen readers, since SVG has its own accessibility semantics.
**Why it happens:** SVG and ARIA role mappings are not as well-tested as HTML.
**How to avoid:** Wrap the SVG in a `<div role="listbox">` and let the SVG be `role="presentation"`. Or add the listbox role directly to the SVG and test with NVDA/VoiceOver. The safer approach is the wrapper div.
**Warning signs:** Screen reader announces "graphic" instead of "listbox" when entering the graph region.

## Code Examples

### Example 1: ARIA Labels for Modal Close Buttons

Currently, close buttons use `&times;` (x character) with no accessible name:
```html
<button class="modal-close" onclick="...">&times;</button>
```

Fix:
```html
<button class="modal-close" aria-label="Close" onclick="...">&times;</button>
```

Apply to all 9 modals (lines 50, 57, 64, 71, 82, 93, 155, 162, 190 of shell.js).

### Example 2: Landmark Roles for App Shell

Current DOM structure has no landmarks:
```html
<div id="app-shell">
  <div id="header"></div>
  <div id="content"></div>
  <div id="footer"></div>
</div>
```

Fix:
```html
<div id="app-shell">
  <header id="header" role="banner"></header>
  <main id="content" role="main"></main>
  <footer id="footer" role="contentinfo"></footer>
</div>
```

Note: Using semantic HTML elements (`<header>`, `<main>`, `<footer>`) is preferred over `<div>` with roles. Explicit `role` attributes are added for older AT compatibility.

### Example 3: Cache-Control Headers on API Responses

Current API responses (routes.js) return with `corsHeaders` only:
```javascript
return Response.json({ ... }, { headers: corsHeaders });
```

Fix -- add Cache-Control to all API responses:
```javascript
return Response.json({ ... }, {
  headers: { ...corsHeaders, "Cache-Control": "no-cache, no-store" }
});
```

Existing headers already set on some routes:
- RSS feed: `Cache-Control: public, max-age=300` (keep as-is, appropriate)
- Report: `Cache-Control: public, max-age=300` (keep as-is)
- Badge SVG: `Cache-Control: public, max-age=3600` (keep as-is)

### Example 4: Full Interactive Element Inventory Needing ARIA Labels

| Element | Location | Current State | Action |
|---------|----------|---------------|--------|
| Modal close buttons (x9) | shell.js lines 50,57,64,71,82,93,155,162,190 | No accessible name | Add `aria-label="Close"` |
| Drawer handle area | shell.js ~line 1498 | No role or label | Add `role="button"` + `aria-label="Close drawer"` |
| Theme toggle button (FAB) | shell.js line 4169 | Has `aria-label="Toggle color theme"` | Already done |
| Tab bar theme button | shell.js line 731 | No aria-label | Add `aria-label="Toggle color theme"` |
| CLAUDE.md link | shell.js ~line 810 | No aria-label, has visible text via span | Add `aria-label="View CLAUDE.md"` |
| sr.ht link | shell.js ~line 811 | Has visible text "sr.ht" | OK (visible text is accessible name) |
| Fun-100-Done link | shell.js ~line 814 | Has visible text | OK |
| Crazy-200-Done link | shell.js ~line 814 | Has visible text | OK |
| Search input | shell.js line 822 | Has `aria-label="Search Lean definitions"` | Already done |
| Search button | shell.js line 822 | Uses unicode char, no label | Add `aria-label="Search"` |
| Stats collapse toggle | shell.js (rendered in renderStats) | Needs investigation | Add `aria-label="Toggle stats"` + `aria-expanded` |
| Journal expand/collapse | shell.js (rendered in live view) | Needs investigation | Add `aria-expanded` state |
| Lean copy button | shell.js line 74 | Has visible text "Copy" | OK |
| Logo tooltip close | shell.js ~line 801 | `&times;` no label | Add `aria-label="Close"` |
| Strachey tooltip close | shell.js ~line 815 (embedded) | `&times;` no label | Add `aria-label="Close"` |
| Graph node `<g>` elements | shell.js line 1888 | `role="button"` + `aria-label` | Change to `role="option"` for listbox pattern |
| List view items | shell.js line 1368 | No role, no tabindex | Add `role="option"` + `tabindex="-1"` |
| Search phone toggle | shell.js line 822 | No aria-label | Shares function with tab-search-toggle which has label |
| Bottom tab bar nav links | shell.js lines 723-728 | Visible text ("Graph", "Live", "Journals") | OK (visible text) |

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Manual focus trap with sentinel divs | `inert` attribute on background | 2023 (all browsers) | Simpler, more reliable focus containment |
| Custom `:focus` outlines | `:focus-visible` | 2022+ (all browsers) | Focus rings only for keyboard users |
| `role="button"` on selectable items | `role="option"` in `role="listbox"` | WAI-ARIA APG standard | Proper composite widget semantics |
| Client-side OG tag injection | Server-side injection | Always been this way | Crawlers don't run JS |

**Deprecated/outdated:**
- Using `tabindex` on every item in a collection: Use composite widget pattern (single container tab stop) instead
- `aria-hidden="true"` as a focus trap substitute: Does not prevent keyboard focus, only hides from AT

## Open Questions

1. **SVG listbox role compatibility**
   - What we know: SVG `<g>` elements accept ARIA roles and screen readers generally handle them. The existing `role="button"` + `tabindex="0"` pattern works.
   - What's unclear: Whether `role="listbox"` on an `<svg>` element works consistently across NVDA, JAWS, and VoiceOver.
   - Recommendation: Wrap the SVG in a `<div role="listbox">` rather than putting the role directly on `<svg>`. The SVG itself gets `role="presentation"` or `role="none"`.

2. **OG image creation workflow**
   - What we know: Need a 1200x630 PNG with U-loop logo on dark background.
   - What's unclear: Exact workflow to create and embed the image.
   - Recommendation: Create an SVG at 1200x630, render to PNG using a local tool (e.g., `inkscape --export-type=png`), base64-encode, embed as a JS constant. Alternatively, a simple canvas-based script could generate it. The image is static and doesn't change, so manual creation once is fine.

3. **Drawer vs. modal focus trap semantics**
   - What we know: The drawer is a sliding panel from the bottom, which on phone/tablet shows node details. It has a scrim overlay.
   - What's unclear: Should it be `role="dialog"` (like a modal) or `role="complementary"` (like a sidebar)?
   - Recommendation: Use `role="dialog"` + `aria-modal="true"` since the drawer has a scrim and blocks background interaction -- it behaves as a modal from an interaction perspective.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual browser testing + esbuild build check |
| Config file | `dashboard/esbuild.config.mjs` |
| Quick run command | `cd dashboard && node esbuild.config.mjs` |
| Full suite command | `cd dashboard && node esbuild.config.mjs && wrangler dev` (then manual testing) |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| A11Y-01 | All interactive elements have ARIA labels | manual + grep | `grep -c 'aria-label' dashboard/src/html/shell.js` | N/A |
| A11Y-02 | Modals trap focus and restore on close | manual | Keyboard test in browser (Tab cycles within modal) | N/A |
| A11Y-03 | Graph keyboard nav (arrow keys) | manual | Keyboard test in browser (Arrow keys move between nodes) | N/A |
| A11Y-04 | Skip-nav link | manual | Tab once from page load, verify skip link appears | N/A |
| SEO-01 | OG meta tags present | smoke | `curl -s https://physproof.thisness.us/ \| grep 'og:title'` | N/A |
| SEO-02 | Cache-Control headers set | smoke | `curl -sI https://physproof.thisness.us/ \| grep Cache-Control` | N/A |

### Sampling Rate
- **Per task commit:** `cd dashboard && node esbuild.config.mjs` (build succeeds)
- **Per wave merge:** Build + manual keyboard/screen reader spot check
- **Phase gate:** Full manual walkthrough of all interactive elements with keyboard + screen reader

### Wave 0 Gaps
- No automated a11y test infrastructure exists (no axe-core, no jest, no test framework)
- This is acceptable for Phase 08 scope: the tests are inherently manual (keyboard navigation, screen reader behavior)
- Build verification (`node esbuild.config.mjs`) confirms no syntax errors

## Sources

### Primary (HIGH confidence)
- WAI-ARIA APG Listbox Pattern: https://www.w3.org/WAI/ARIA/apg/patterns/listbox/ -- keyboard interaction, role requirements
- WAI-ARIA APG Keyboard Interface: https://www.w3.org/WAI/ARIA/apg/practices/keyboard-interface/ -- roving tabindex, composites
- MDN aria-modal: https://developer.mozilla.org/en-US/docs/Web/Accessibility/ARIA/Reference/Attributes/aria-modal -- dialog focus requirements
- MDN inert: https://developer.mozilla.org/en-US/docs/Web/API/HTMLElement/inert -- browser support confirmation
- OpenGraph Protocol: https://ogp.me/ -- required meta tag format
- Codebase inspection: `dashboard/src/html/shell.js`, `dashboard/src/index.js`, `dashboard/src/api/routes.js` -- current ARIA state, DOM structure, response headers

### Secondary (MEDIUM confidence)
- SVG accessibility: https://www.a11y-collective.com/blog/svg-accessibility/ -- SVG ARIA role support
- Focus trap patterns: https://hidde.blog/using-javascript-to-trap-focus-in-an-element/ -- vanilla JS approach
- Cloudflare Worker OG tags: https://ilayk.com/2022/02/17/dynamic-social-previews-for-your-spa-and-htmlrewriter -- server-side injection pattern

### Tertiary (LOW confidence)
- None -- all findings verified against primary sources or codebase

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- no libraries needed, all browser-native APIs
- Architecture: HIGH -- based on direct codebase inspection and WAI-ARIA APG standards
- Pitfalls: HIGH -- based on codebase-specific DOM structure analysis and known SVG accessibility issues
- OG tags: HIGH -- Cloudflare Worker already renders HTML server-side, straightforward injection

**Research date:** 2026-03-20
**Valid until:** Indefinitely (WCAG/ARIA standards are stable; codebase changes tracked by phase gates)
