# Phase 07: Mobile Responsiveness - Research

**Researched:** 2026-03-20
**Domain:** CSS responsive layout, mobile navigation, touch interaction, bottom drawer UI
**Confidence:** HIGH

## Summary

Phase 07 transforms the PhysProof dashboard from a desktop-focused layout to a fully responsive application across three viewport tiers: phone (<600px), tablet (600-1024px), and desktop (1024px+). The dashboard is a Cloudflare Worker serving a single-page application with CSS authored as JS string exports in modular files, bundled by esbuild. All responsive CSS changes follow the established pattern of CSS-in-JS template literals.

The primary technical challenges are: (1) consolidating 6 existing breakpoints (600, 640, 700, 800, 900, 1024) into 2 canonical tiers, (2) implementing a bottom tab bar for phone navigation, (3) replacing the SVG graph with a categorized list view on phones, (4) implementing a bottom drawer for node details, and (5) ensuring all touch targets meet the 44x44px minimum. The existing codebase already has a partial phone responsive block at `@media (max-width: 600px)` in base.js (lines 577-644) and a tablet block at `@media (max-width: 900px)` (lines 647-653) that serve as starting points.

**Primary recommendation:** Work in three waves: (1) consolidate breakpoints and add bottom tab bar, (2) implement list view and bottom drawer for graph view on mobile, (3) polish feed cards, stats collapse, and touch targets across all views.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Graph view on mobile (<600px): Replace SVG graph with categorized list view grouped by phase. Each list item shows node name and status. Tapping opens a bottom drawer with full details. Threshold: list view below 600px, SVG graph at 600px+.
- Graph view on tablet (600-1024px): SVG graph with pan/scroll, detail panel stacks below graph (single column), bottom drawer for node details.
- Navigation on mobile (<600px): Bottom tab bar fixed at bottom, 3 tabs (Graph, Live, Learn) + theme toggle icon as 4th item. Tab bar height 44px+. Theme toggle FAB hidden on mobile. Desktop/tablet: keep current top nav.
- Header on mobile: PhysProof title + search icon visible. Stats bar collapses to 2 key stats (Open, Done) with "tap to expand" for full grid. Full stats on tablet/desktop.
- Live feed on mobile: Full-width event cards with reduced padding and smaller font. System metrics widget hidden. Session journal stays visible, compact. Stickbug and decorative elements hidden.
- Breakpoint strategy: Consolidate ALL existing breakpoints (600/640/700/800/900px) into two canonical breakpoints: `@media (max-width: 599px)` for phone, `@media (max-width: 1023px)` for tablet. Everything 1024px+ is desktop (no media query needed).
- Touch targets: All interactive elements 44x44px minimum. Bottom tab bar items 44px+ height. List view items 44px+ row height.

### Claude's Discretion
- Bottom drawer implementation details (CSS transform, JS, animation timing)
- How to generate the list view from existing graph data (reuse node data structure)
- Exact compact card padding/font sizes
- How to handle the search box on mobile (icon that expands, or always-visible input)
- Stats collapse/expand interaction (accordion, modal, or inline toggle)
- Touch scrolling refinements for SVG graph on tablet

### Deferred Ideas (OUT OF SCOPE)
None
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| MOBILE-01 | All views usable on screens down to 375px width (iPhone SE) | Breakpoint consolidation strategy, phone tier CSS rules, list view fallback for graph |
| MOBILE-02 | Graph view adapts layout for mobile (stacked or drawer-based detail panel) | Bottom drawer component, categorized list view, phase-grouped node data |
| MOBILE-03 | Navigation accessible on mobile (no hidden-by-default critical controls) | Bottom tab bar pattern, tab bar height/touch targets, theme toggle integration |
| MOBILE-04 | Touch targets at least 44x44px on interactive elements | Touch target sizing rules, min-height/min-width enforcement on all interactive elements |
| MOBILE-05 | Layout has no blank space or overflow issues on any viewport width | Breakpoint consolidation, full-width layouts, overflow:hidden/auto management |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| CSS (vanilla) | N/A | All responsive layout | Project uses CSS-as-JS-string exports, no CSS framework |
| Vanilla JS | ES5 (client) | DOM manipulation, view switching, drawer interaction | Client-side code is ES5 for broad compatibility |
| esbuild | (existing) | Bundle Worker modules | Already configured, no changes needed |

### Supporting
No additional libraries needed. This phase is pure CSS + vanilla JS within the existing architecture.

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Custom bottom drawer | pure-web-bottom-sheet Web Component | Adds dependency; project policy is no framework/library additions. Custom CSS transform approach is ~30 lines and matches project style |
| CSS Container Queries | @container for component-level responsiveness | Tempting for the stats bar, but project targets broad browser support and current `@media` approach is sufficient |

## Architecture Patterns

### Recommended File Structure
All changes stay within the existing file structure:
```
dashboard/src/
├── styles/
│   ├── base.js          # Breakpoint consolidation + phone/tablet responsive CSS
│   ├── animations.js    # Theme toggle FAB hide on mobile
│   └── components.js    # Bottom drawer CSS, bottom tab bar CSS, list view CSS
├── html/
│   └── shell.js         # Bottom tab bar HTML, list view renderer, drawer JS logic, stats collapse
└── (no new files needed)
```

### Pattern 1: Breakpoint Consolidation
**What:** Replace 6 scattered breakpoints with 2 canonical tiers
**When to use:** All responsive CSS in this phase
**Implementation:**

The existing breakpoints in base.js are:
- Line 68: `@media (max-width: 640px)` -- stats gap
- Line 123: `@media (max-width: 640px)` -- strachey tooltip
- Line 249: `@media (max-width: 600px)` -- analytics grid
- Line 288: `@media (max-width: 700px)` -- main-3col, stats grid
- Line 447: `@media (max-width: 800px)` -- ant trail hide
- Line 448: `@media (max-width: 800px)` -- live view grid
- Line 509: `@media (max-width: 800px)` -- sysmetrics hide
- Line 577: `@media (max-width: 600px)` -- large phone block (67 lines)
- Line 647: `@media (max-width: 900px) and (min-width: 601px)` -- tablet block

Consolidation mapping:
```
Old breakpoint  →  New canonical tier
640px           →  599px (phone)
600px           →  599px (phone)
700px           →  1023px (tablet) — main-3col single column applies to tablet too
800px           →  599px (phone) for ant-trail hide, 1023px (tablet) for live grid
900px           →  1023px (tablet)
```

**CSS structure:**
```css
/* === TABLET (600-1023px) === */
@media (max-width: 1023px) {
  /* Rules that apply to both phone AND tablet */
  .main-3col { grid-template-columns: 1fr; }
  .main { grid-template-columns: 1fr; }
  #stickbug-canvas, .stickbug-speech { display: none !important; }
  .ant-trail { display: none; }
  .sysmetrics-widget { display: none; }
  /* ... */
}

/* === PHONE (<600px) === */
@media (max-width: 599px) {
  /* Phone-only rules (these stack with tablet rules above) */
  .pp-header { flex-direction: column; }
  /* ... */
}
```

### Pattern 2: Bottom Tab Bar
**What:** Fixed navigation bar at bottom of screen on phones
**When to use:** Phone tier only (<600px)

```css
.bottom-tab-bar {
  display: none; /* Hidden on desktop/tablet */
}
@media (max-width: 599px) {
  .bottom-tab-bar {
    display: flex;
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    height: 52px; /* 44px min + safe padding */
    background: color-mix(in srgb, var(--bg1) 90%, transparent);
    backdrop-filter: blur(12px);
    border-top: 1px solid var(--border);
    z-index: 100;
    justify-content: space-around;
    align-items: center;
    padding-bottom: env(safe-area-inset-bottom, 0px);
  }
  .bottom-tab-item {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    min-width: 44px;
    min-height: 44px;
    font-size: 9px;
    color: var(--text3);
    text-decoration: none;
    gap: 2px;
    padding: 4px 12px;
    border-radius: 6px;
  }
  .bottom-tab-item.active {
    color: var(--amber);
  }
  .bottom-tab-icon {
    font-size: 18px;
    line-height: 1;
  }
  /* Hide top nav on phone, show bottom tab bar */
  .pp-header-nav .nav-link { display: none; }
  /* Offset content for bottom bar */
  #footer { padding-bottom: 56px; }
  body { padding-bottom: 56px; }
  /* Hide FAB theme toggle — it's in tab bar now */
  .theme-toggle { display: none !important; }
}
```

**JS integration:** The bottom tab bar HTML is rendered in `renderHeader()` (appended to `#app-shell` or `#footer`), but only visible on phone via CSS. Each tab item calls the same SPA navigation handler (`data-nav` attribute) already used by the top nav links.

### Pattern 3: Bottom Drawer for Node Details
**What:** Half-screen panel that slides up from bottom to show node details
**When to use:** Phone and tablet when a node is selected (graph list item tap or SVG node tap)

Recommended approach: CSS `transform: translateY()` with transition, toggled by a JS class.

```css
.detail-drawer {
  display: none; /* Desktop: use existing .detail-panel in sidebar */
}
@media (max-width: 1023px) {
  .detail-drawer {
    display: block;
    position: fixed;
    bottom: 0;
    left: 0;
    right: 0;
    max-height: 55vh;
    background: var(--bg1);
    border-top: 1px solid var(--border3);
    border-radius: 12px 12px 0 0;
    z-index: 95;
    transform: translateY(100%);
    transition: transform 300ms ease;
    overflow-y: auto;
    box-shadow: 0 -4px 20px rgba(0,0,0,0.3);
  }
  .detail-drawer.open {
    transform: translateY(0);
  }
  .detail-drawer-handle {
    width: 36px;
    height: 4px;
    background: var(--border3);
    border-radius: 2px;
    margin: 8px auto;
    cursor: grab;
  }
  /* Hide the sidebar detail panel on tablet/phone */
  .right-sidebar .detail-panel { display: none; }
}
@media (max-width: 599px) {
  .detail-drawer {
    max-height: 50vh;
    /* Account for bottom tab bar */
    bottom: 52px;
  }
}
```

**JS behavior:**
- On node select, populate drawer content (reuse existing `renderDetail()` logic) and add `.open` class
- Swipe down to dismiss: listen for `touchstart`/`touchmove`/`touchend` on the drawer handle, dismiss when dragged down past threshold (e.g., 100px)
- Clicking outside drawer or tapping another node closes/updates it
- On drawer close, remove `.open` class (transition handles animation)

### Pattern 4: Categorized List View (Phone Graph Replacement)
**What:** Replace SVG dependency graph with a phase-grouped tappable list on phones
**When to use:** Phone tier only (<600px), replacing `.graph-wrap` content

Data source: reuse the existing `NODES` array, grouped by `node.phase` using `PHASE_NAMES`.

```css
.graph-list-view {
  display: none; /* Hidden on tablet/desktop */
}
@media (max-width: 599px) {
  .graph-list-view { display: block; }
  .graph-wrap { display: none; } /* Hide SVG graph */

  .graph-list-phase {
    padding: 8px 12px;
    font-size: 10px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.05em;
    color: var(--text3);
    background: var(--bg2);
    border-bottom: 1px solid var(--border);
    position: sticky;
    top: 0;
    z-index: 1;
  }
  .graph-list-item {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 10px 12px;
    min-height: 44px;
    border-bottom: 1px solid color-mix(in srgb, var(--heading-color) 3%, transparent);
    cursor: pointer;
  }
  .graph-list-item:active {
    background: var(--bg2);
  }
  .graph-list-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    flex-shrink: 0;
  }
  .graph-list-name {
    font-size: 12px;
    color: var(--text);
    flex: 1;
  }
  .graph-list-status {
    font-size: 10px;
    font-weight: 600;
    flex-shrink: 0;
  }
}
```

**JS implementation:**
```javascript
function renderListView() {
  var phases = {};
  NODES.forEach(function(n) {
    var p = n.phase || 0;
    if (!phases[p]) phases[p] = [];
    phases[p].push(n);
  });
  var html = '<div class="graph-list-view">';
  Object.keys(phases).sort().forEach(function(p) {
    html += '<div class="graph-list-phase">'
      + 'Phase ' + p + ': ' + (PHASE_NAMES[p] || '') + '</div>';
    phases[p].forEach(function(n) {
      var style = getNodeStyle(n);
      var statusText = n.status === 'done' ? 'done'
        : n.sorry > 0 ? n.sorry + ' sorry' : n.status;
      html += '<div class="graph-list-item" data-node="' + n.id + '">'
        + '<span class="graph-list-dot" style="background:' + style.stroke + '"></span>'
        + '<span class="graph-list-name">' + esc(n.label) + '</span>'
        + '<span class="graph-list-status" style="color:' + style.stroke + '">'
        + statusText + '</span></div>';
    });
  });
  html += '</div>';
  return html;
}
```

### Pattern 5: Stats Collapse on Phone
**What:** Show 2 key stats (Proved/Open and Unblocked) with a "more" toggle to expand full stats
**When to use:** Phone tier only (<600px)

Recommended approach: Wrap non-essential stats in a container that is `display:none` on phone until toggled.

```javascript
// In renderStats():
var collapsedClass = ''; // no class on desktop
// On phone, wrap secondary stats:
html += '<div class="pp-stats-extra">' + /* velocity, sessions, activity */ + '</div>';
// Toggle button (phone only):
html += '<button class="pp-stats-toggle">more</button>';
```

```css
@media (max-width: 599px) {
  .pp-stats-extra { display: none; }
  .pp-stats-extra.expanded { display: flex; flex-wrap: wrap; gap: 8px; width: 100%; }
  .pp-stats-toggle {
    display: inline-block;
    font-size: 8px;
    color: var(--text3);
    background: none;
    border: 1px solid var(--border);
    border-radius: 3px;
    padding: 2px 8px;
    cursor: pointer;
    font-family: inherit;
  }
}
/* Hidden on tablet/desktop */
.pp-stats-toggle { display: none; }
```

### Anti-Patterns to Avoid
- **`!important` overuse:** The existing phone block uses `!important` frequently. Consolidation should reduce this by using properly ordered specificity instead of `!important` sledgehammers. Only use `!important` when overriding inline styles set by JS.
- **Hiding content with `display:none` without alternative:** Always ensure hidden content has a mobile-appropriate alternative (e.g., stats collapse has expand button, graph SVG has list view).
- **Fixed positioning without safe-area handling:** On iOS, the bottom is obscured by the home indicator. Use `env(safe-area-inset-bottom)` for bottom-fixed elements.
- **Viewport-height traps:** `100vh` on iOS Safari does not account for the address bar. Use `100dvh` (dynamic viewport height) or fallback to `100vh` with `min-height` adjustments.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Bottom drawer drag-to-dismiss | Full gesture library | Simple touchstart/touchmove/touchend handler | Only need swipe-down-to-close, ~20 lines of JS |
| Viewport detection for list vs graph | `window.matchMedia` polling | CSS `display:none`/`display:block` with media queries | CSS handles the toggle automatically; no JS viewport detection needed |
| Touch target enforcement | Per-element sizing checks | Global CSS rule `min-height: 44px; min-width: 44px` on interactive elements within phone media query | Consistent, one-rule approach |
| Safe area insets | Manual pixel calculations | `env(safe-area-inset-bottom)` CSS function | Browser-native, handles all iOS devices |

**Key insight:** The CSS media query approach is the right tool here -- no JS viewport detection or resize listeners needed. CSS handles showing/hiding components per tier. JS only needed for drawer open/close interaction and stats toggle.

## Common Pitfalls

### Pitfall 1: iOS Safari 100vh Bug
**What goes wrong:** `height: 100vh` on iOS Safari includes the area behind the address bar, causing content to be cut off
**Why it happens:** Safari's viewport height includes the URL bar area
**How to avoid:** Use `height: 100dvh` with `height: 100vh` as fallback. The existing `body { height: 100vh; }` should become `body { height: 100dvh; height: 100vh; }` (fallback first, then override)
**Warning signs:** Content clipped at bottom on iPhone Safari

### Pitfall 2: Bottom Tab Bar Overlapping Content
**What goes wrong:** Fixed bottom bar covers the last items in scrollable content
**Why it happens:** Fixed positioning takes element out of flow
**How to avoid:** Add `padding-bottom` equal to tab bar height on the content container. Also add padding for the drawer when it is open.
**Warning signs:** Last feed event or last graph list item hidden behind tab bar

### Pitfall 3: Breakpoint Overlap/Cascade Issues
**What goes wrong:** Rules from old scattered breakpoints conflict with new consolidated ones during migration
**Why it happens:** Multiple `@media` blocks with overlapping ranges
**How to avoid:** Remove ALL old breakpoint blocks first, then write the two canonical blocks. Tablet block (max-width: 1023px) applies to phone too, so phone block (max-width: 599px) only needs phone-specific additions.
**Warning signs:** Layout looks correct at 375px but breaks at 750px, or vice versa

### Pitfall 4: Touch Event Passthrough on Drawer Overlay
**What goes wrong:** Touches on the drawer background pass through to the graph/list underneath
**Why it happens:** No event stopping on the drawer overlay
**How to avoid:** Add `e.stopPropagation()` on the drawer container touch events. Optionally add a semi-transparent scrim behind the drawer.
**Warning signs:** Scrolling in drawer scrolls the page behind it

### Pitfall 5: CSS-in-JS String Escaping
**What goes wrong:** Backtick template literals in CSS strings break when CSS contains backticks or `${}`
**Why it happens:** JS template literal syntax conflicts with CSS
**How to avoid:** The project uses template literals for CSS. Ensure new CSS doesn't accidentally use `${}` syntax. The existing codebase uses `\u0027` for quotes in inline HTML -- follow the same pattern if needed.
**Warning signs:** esbuild build errors, syntax errors in deployed Worker

### Pitfall 6: Forgetting env(safe-area-inset-bottom) on Notched Phones
**What goes wrong:** Bottom tab bar sits behind the home indicator on iPhone X+ and modern Android
**Why it happens:** Safe area insets not accounted for
**How to avoid:** Add `padding-bottom: env(safe-area-inset-bottom, 0px)` to bottom tab bar and drawer
**Warning signs:** Tab bar text clipped on iPhone with notch

## Code Examples

### Rendering Bottom Tab Bar (in renderHeader, shell.js)
```javascript
// Append after the header HTML, inside #app-shell
var tabBarHtml = '<nav class="bottom-tab-bar" aria-label="Main navigation">'
  + '<a href="/" class="bottom-tab-item' + (currentView === 'graph' ? ' active' : '') + '" data-nav="graph">'
  + '<span class="bottom-tab-icon">&#9638;</span><span>Graph</span></a>'
  + '<a href="/live" class="bottom-tab-item' + (currentView === 'live' ? ' active' : '') + '" data-nav="live">'
  + '<span class="bottom-tab-icon">&#9656;</span><span>Live</span></a>'
  + '<a href="/learn" class="bottom-tab-item' + (currentView === 'learn' ? ' active' : '') + '" data-nav="learn">'
  + '<span class="bottom-tab-icon">&#9733;</span><span>Learn</span></a>'
  + '<button class="bottom-tab-item" id="tab-theme-toggle">'
  + '<span class="bottom-tab-icon" id="tab-theme-icon"></span><span>Theme</span></button>'
  + '</nav>';
```

### Drawer Open/Close with Swipe (shell.js)
```javascript
function initDrawer() {
  var drawer = document.querySelector('.detail-drawer');
  if (!drawer) return;
  var handle = drawer.querySelector('.detail-drawer-handle');
  if (!handle) return;
  var startY = 0;
  var currentY = 0;
  handle.addEventListener('touchstart', function(e) {
    startY = e.touches[0].clientY;
    drawer.style.transition = 'none';
  });
  handle.addEventListener('touchmove', function(e) {
    currentY = e.touches[0].clientY;
    var dy = Math.max(0, currentY - startY);
    drawer.style.transform = 'translateY(' + dy + 'px)';
  });
  handle.addEventListener('touchend', function() {
    drawer.style.transition = 'transform 300ms ease';
    if (currentY - startY > 100) {
      drawer.classList.remove('open');
      drawer.style.transform = '';
    } else {
      drawer.style.transform = '';
    }
  });
}
```

### Stats Toggle (shell.js)
```javascript
// After rendering stats, bind toggle
var toggleBtn = document.querySelector('.pp-stats-toggle');
if (toggleBtn) {
  toggleBtn.addEventListener('click', function() {
    var extra = document.querySelector('.pp-stats-extra');
    if (extra) {
      extra.classList.toggle('expanded');
      toggleBtn.textContent = extra.classList.contains('expanded') ? 'less' : 'more';
    }
  });
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `100vh` for full height | `100dvh` with `100vh` fallback | 2023 (dvh support) | Fixes iOS Safari viewport bug |
| JS-based viewport detection | CSS media queries with `display` toggling | Always was best practice | Eliminates JS viewport listeners |
| Pixel-based touch targets | `min-height: 44px; min-width: 44px` with `env(safe-area-inset-*)` | WCAG 2.2 (2023) | Accessible touch targets |
| `position: fixed; bottom: 0` alone | + `padding-bottom: env(safe-area-inset-bottom)` | iPhone X (2017+) | Notch/home indicator safe |

**Deprecated/outdated:**
- `@media (max-width: 640px)`, `700px`, `800px`, `900px`: These ad-hoc breakpoints will be consolidated into 599px and 1023px.

## Open Questions

1. **Search box on phone**
   - What we know: Current search bar is always visible in header nav, full width on phone
   - What's unclear: Whether to keep it always visible (takes space) or collapse to a search icon that expands
   - Recommendation: Keep the expandable icon approach -- show a magnifying glass icon that expands to a full-width input on tap. This saves vertical space in the header. Collapse back on blur or "X" button.

2. **Drawer backdrop scrim**
   - What we know: Bottom drawer slides up to show node details
   - What's unclear: Whether to add a semi-transparent scrim behind the drawer to focus attention
   - Recommendation: Add a light scrim (10-20% opacity) that appears with the drawer. Tapping the scrim closes the drawer. This prevents confusion about what's interactive.

3. **Touch scrolling for SVG graph on tablet**
   - What we know: SVG graph already has `overflow: auto` and `-webkit-overflow-scrolling: touch`
   - What's unclear: Whether pinch-to-zoom is needed on tablet (MOBILE-06 is deferred to v2.1+)
   - Recommendation: The existing touch scrolling should work. No additional touch gesture handling needed for v2.0. Ensure the graph container has `touch-action: pan-x pan-y` to allow native scroll without interfering with browser gestures.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual browser testing (no automated test framework for the dashboard) |
| Config file | none |
| Quick run command | `cd dashboard && node esbuild.config.mjs && echo "Build OK"` |
| Full suite command | `cd dashboard && node esbuild.config.mjs && make deploy` (deploy to staging) |

### Phase Requirements Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| MOBILE-01 | All views usable at 375px | manual | Chrome DevTools responsive mode, iPhone SE preset | N/A |
| MOBILE-02 | Graph adapts: list view on phone, drawer for details | manual | Test at 375px and 768px viewports | N/A |
| MOBILE-03 | Navigation accessible: bottom tab bar on phone | manual | Verify all 3 views reachable via tab bar at 375px | N/A |
| MOBILE-04 | Touch targets 44x44px minimum | manual | DevTools element inspector, measure computed dimensions | N/A |
| MOBILE-05 | No blank space or overflow at any width | manual | Drag viewport from 375px to 2560px continuously | N/A |

### Sampling Rate
- **Per task commit:** `cd dashboard && node esbuild.config.mjs` (build succeeds)
- **Per wave merge:** Manual viewport testing at 375px, 600px, 768px, 1024px, 1440px, 2560px
- **Phase gate:** Full manual test across all 6 viewports + iPhone Safari (real device or emulator)

### Wave 0 Gaps
None -- no automated test infrastructure to set up. Build verification via esbuild is the automated gate. All MOBILE requirements are verified via manual browser testing.

## Sources

### Primary (HIGH confidence)
- PhysProof dashboard source code: `dashboard/src/styles/base.js`, `dashboard/src/html/shell.js`, `dashboard/src/styles/animations.js`, `dashboard/src/styles/theme.js` -- direct code inspection
- CONTEXT.md decisions from user discussion -- locked implementation choices

### Secondary (MEDIUM confidence)
- [BrowserStack CSS Media Query Guide 2026](https://www.browserstack.com/guide/what-are-css-and-media-query-breakpoints) -- breakpoint best practices
- [Smashing Magazine: Accessible Tap Target Sizes](https://www.smashingmagazine.com/2023/04/accessible-tap-target-sizes-rage-taps-clicks/) -- 44px minimum, safe-area-inset guidance
- [UX Planet: Bottom Tab Bar Best Practices](https://uxplanet.org/bottom-tab-bar-navigation-design-best-practices-48d46a3b0c36) -- max 5 items, 44px+ height
- [Native-like Bottom Sheets on the Web](https://viliket.github.io/posts/native-like-bottom-sheets-on-the-web/) -- CSS scroll-snap approach for drawers

### Tertiary (LOW confidence)
- [InfiniteJS: Fixing Bottom Navigation Issues](https://infinitejs.com/posts/fixing-bottom-navigation-issues/) -- iOS safe area edge cases

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- no new dependencies, all CSS/JS within existing architecture
- Architecture: HIGH -- patterns derived from direct code inspection of the existing codebase
- Pitfalls: HIGH -- well-documented browser issues (iOS 100vh, safe-area-inset, touch events)

**Research date:** 2026-03-20
**Valid until:** 2026-06-20 (CSS responsive patterns are very stable)
