# Phase 06: Theming + Animation Performance - Research

**Researched:** 2026-03-19
**Domain:** CSS theming (dark/light mode), SVG animation GPU optimization, font loading
**Confidence:** HIGH

## Summary

Phase 06 adds light/dark theme support and fixes CPU-heavy animations. The codebase is well-prepared: Phase 05 extracted 78 CSS custom properties to `styles/theme.js` and converted SVG fill/stroke to `style=` attributes referencing `var()`. The primary challenge is that `base.js` still has 119 hardcoded hex color values that must reference CSS custom properties for theming to work. Animation fixes are straightforward -- four keyframes (`rainbow-flow`, `node-spin-color`, `proven-glow`, ant movement) need rewriting to use only `transform` and `opacity`.

The recommended theming approach is `light-dark()` CSS function combined with `color-scheme` property and `data-theme` attribute override. This eliminates duplicate rulesets -- each CSS custom property is declared once with both light and dark values. A blocking inline `<script>` in `<head>` reads `localStorage` before first paint to prevent flash of wrong theme. The 3-state toggle (dark/light/auto) cycles via a floating action button in the bottom-right corner.

**Primary recommendation:** Use `light-dark()` + `color-scheme` for theming (single declaration per variable, no duplicate blocks), rewrite four animation keyframes to GPU-only properties, defer font/script loading, and migrate remaining 119 hardcoded colors in `base.js` to CSS custom property references.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Theme toggle: Floating action button in bottom-right corner (not nav bar)
- Icon button: sun/moon/auto icons, ~36-44px circle, subtle border, semi-transparent bg
- 3-state cycle: dark -> light -> auto (auto = delete localStorage, follow OS)
- Tooltip on hover: "Switch to light" / "Switch to dark" / "Switch to auto"
- 200ms cross-fade transition on theme switch (all CSS vars transition together)
- Disabled smooth transition when prefers-reduced-motion active (instant swap)
- First load: follow system preference via prefers-color-scheme
- After toggle: persist in localStorage
- "Auto" state: clears localStorage, re-reads system preference
- Light theme palette: bg #f8f9fa/#f1f3f5/#e9ecef/#ffffff, text #1a1a1a/#495057/#868e96/#111111, borders #dee2e6/#ced4da/#adb5bd, code text #8b3a3a
- Accent colors: same hues as dark mode, darkened ~10-15% for WCAG AA on light bg
- SVG graph light mode: node fills white (#ffffff), strokes keep colored identity, edges light gray (#ccc), critical path stays blue, selected node fill #f0f0f0
- rainbow-flow: Replace with CSS opacity pulse (0.7-1.0 over ~3s) on critical path edges only, non-critical static
- node-spin-color: Replace with opacity pulse (0.5-1.0) at fixed color, GPU-composited
- ant swarm: Keep all 3 ants, convert left/top to transform:translateX/Y, fade via opacity, remove will-change, GPU-composited only
- proven-glow: Convert box-shadow to opacity pulse on pseudo-element or glow layer, GPU-composited
- node-pulse: Verify GPU-friendly, fix if not
- ALL animations after phase use only GPU-composited properties (transform, opacity)
- Font: Async load JetBrains Mono with font-display:swap, FOUT acceptable
- Defer DOMPurify and KaTeX CDN scripts

### Claude's Discretion
- Exact light-mode accent color hex values (within "same hue, ~10-15% darker" constraint)
- Implementation technique for async font loading (media trick vs JS injection)
- How to structure the light theme CSS (separate :root block with class selector, prefers-color-scheme media query, or both)
- Exact opacity pulse timing curves and durations for replaced animations
- How to handle the 200ms theme transition (transition on :root, or per-property)
- Fallback monospace font stack for font-display:swap

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| THEME-01 | Dashboard detects system color scheme preference on load | `light-dark()` + `color-scheme: light dark` auto-detects; inline head script prevents FOUC |
| THEME-02 | User can toggle between dark and light mode via visible UI control | 3-state FAB (dark/light/auto) with `data-theme` attribute on `<html>` |
| THEME-03 | Theme preference persists across sessions via localStorage | Inline head script reads localStorage synchronously before paint |
| THEME-04 | All views render correctly in both themes | All 119 hardcoded hex colors in base.js + inline shell.js colors must reference CSS vars |
| THEME-05 | SVG graph uses theme-aware colors (not hardcoded hex) | Phase 05 converted SVG to var() refs; remaining hardcoded SVG colors in shell.js need migration |
| PERF-01 | SVG animations do not cause >5% idle CPU | Rewrite rainbow-flow (stroke-dashoffset) and node-spin-color (fill cycling) to opacity-only |
| PERF-03 | Font loading does not block first paint | Move Google Fonts link to async load with font-display:swap; defer DOMPurify/KaTeX scripts |
| PERF-04 | Ant swarm uses GPU-composited properties only | Convert `left` keyframes to `transform: translateX()`, remove `will-change: left` |
</phase_requirements>

## Standard Stack

### Core
| Technology | Version | Purpose | Why Standard |
|------------|---------|---------|--------------|
| CSS `light-dark()` | Baseline 2024 (96%+) | Single-declaration light/dark color values | Eliminates duplicate rulesets. One `--bg: light-dark(#f8f9fa, #0d0d0d)` replaces two separate `:root` blocks. |
| CSS `color-scheme` property | Baseline 2020 (96%+) | Declare supported color schemes, control `light-dark()` behavior | Native browser support for scrollbars, form controls, default colors. Setting `color-scheme: dark` or `light` on `<html>` flips all `light-dark()` values. |
| `data-theme` attribute on `<html>` | N/A (custom attribute) | Manual theme override | Selector `html[data-theme="dark"] { color-scheme: dark; }` overrides auto-detection. Clean separation of concern. |
| `localStorage` | Universal | Persist theme preference | Synchronous read in `<head>` inline script prevents FOUC. ~10 bytes storage. |
| CSS custom properties | Baseline 2017 (97%+) | Theme token layer (78 vars in theme.js) | Already in production. Extend coverage to remaining 119 hardcoded colors. |

### Supporting
| Technology | Version | Purpose | When to Use |
|------------|---------|---------|-------------|
| `prefers-color-scheme` media query | 97%+ | System preference detection fallback | Default path when no localStorage override exists. `light-dark()` responds to this automatically. |
| `prefers-reduced-motion` media query | 97%+ | Disable smooth theme transition | Already has kill switch in animations.js. Theme transition uses instant swap when active. |
| Inline `<script>` in `<head>` | Universal | Prevent FOUC | Must run synchronously before CSS parses. Sets `data-theme` and `color-scheme` based on localStorage or system preference. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `light-dark()` | Duplicate `:root` blocks with class selector | More code, more maintenance. Must keep two complete variable sets in sync. `light-dark()` is a single source of truth. |
| `light-dark()` | `@media (prefers-color-scheme)` blocks | Cannot support manual toggle without JS override. `light-dark()` + `color-scheme` supports both auto and manual. |
| `data-theme` attribute | CSS class (`.dark-mode`, `.light-mode`) | Functionally equivalent. `data-theme` is more semantic, avoids class collision, and is the pattern used by Bootstrap 5.3+ and Tailwind. |

**Recommendation: Use `light-dark()`** -- it is the most ergonomic approach for this codebase. The 78 existing CSS vars in `theme.js` each become a single `light-dark()` declaration. No second `:root` block needed.

## Architecture Patterns

### Recommended File Changes
```
dashboard/src/
  styles/
    theme.js          # Rewrite: 78 vars from dark-only to light-dark() dual values + light accent overrides
    animations.js     # Expand: GPU-only keyframe rewrites (currently only has reduced-motion kill switch)
    base.js           # Migrate: 119 hardcoded hex colors to var() references
  html/
    shell.js          # Add: inline head script for FOUC prevention, toggle button DOM, defer scripts
                      # Update: 4 animation call sites (lines 1522, 1595, 1621, 1628)
```

### Pattern 1: Theme Infrastructure with light-dark()

**What:** Single `:root` block where every color variable uses `light-dark(lightVal, darkVal)`, controlled by `color-scheme` property.

**When to use:** All color-related CSS custom properties.

**Example:**
```css
/* In theme.js */
:root {
  color-scheme: light dark; /* Enable light-dark() and auto-detect OS preference */

  /* Background tones */
  --bg: light-dark(#f8f9fa, #0d0d0d);
  --bg1: light-dark(#f1f3f5, #111);
  --bg2: light-dark(#e9ecef, #1a1a1a);
  --bg3: light-dark(#ffffff, #0c0c0c);

  /* Borders */
  --border: light-dark(#dee2e6, #222);
  --border2: light-dark(#ced4da, #2a2a2a);
  --border3: light-dark(#adb5bd, #333);

  /* Text hierarchy */
  --text: light-dark(#495057, #ccc);
  --text2: light-dark(#6c757d, #888);
  --heading-color: light-dark(#111111, #eee);
  --text-code: light-dark(#8b3a3a, #daa);

  /* Graph node fills -- inverted for light mode */
  --node-fill: light-dark(#ffffff, #191919);
  --node-fill-selected: light-dark(#f0f0f0, #222);
  --node-fill-proven: light-dark(#e8f5e9, #0f1f18);

  /* Edges */
  --edge-default: light-dark(#ccc, #333);

  /* Accent colors: same hue, darkened for light bg WCAG AA */
  --green: light-dark(#177a5b, #1D9E75);
  --amber: light-dark(#9a6213, #BA7517);
  /* ... etc ... */
}

/* Manual override selectors */
html[data-theme="dark"]  { color-scheme: dark; }
html[data-theme="light"] { color-scheme: light; }
```

**Source:** [MDN light-dark()](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/color_value/light-dark)

### Pattern 2: FOUC Prevention Script

**What:** Inline synchronous script in `<head>` that sets `data-theme` before CSS parses.

**When to use:** Must be the first `<script>` in `<head>`, before any `<link>` or `<style>` tags that reference theme colors.

**Example:**
```html
<script>
(function() {
  var t = localStorage.getItem('theme');
  if (t === 'dark' || t === 'light') {
    document.documentElement.setAttribute('data-theme', t);
  }
  // If no localStorage, color-scheme: light dark auto-detects OS preference
})();
</script>
```

**Why inline:** External scripts are async by default. An inline script in `<head>` executes synchronously before the browser constructs the render tree. This guarantees the correct `color-scheme` is applied before any CSS paints.

**Source:** [web.dev prefers-color-scheme](https://web.dev/articles/prefers-color-scheme), [Smashing Magazine theme persistence](https://www.smashingmagazine.com/2024/03/setting-persisting-color-scheme-preferences-css-javascript/)

### Pattern 3: GPU-Composited Animation Rewrite

**What:** Replace CPU-heavy properties (stroke-dashoffset, fill, left, stroke-width) with only transform and opacity.

**When to use:** Every CSS animation in the dashboard.

**Current vs. Fixed:**
```css
/* BEFORE (CPU - triggers repaint every frame) */
@keyframes rainbow-flow { 0% { stroke-dashoffset: 0; } 100% { stroke-dashoffset: -200; } }
@keyframes node-spin-color { 0% { fill:#FF4444; } 17% { fill:#FF8822; } ... }
@keyframes proven-glow { 0%,100% { opacity: 0.35; stroke-width: 1.5; } 50% { opacity: 1; stroke-width: 2.5; } }

/* AFTER (GPU - composited on separate layer) */
@keyframes edge-pulse { 0%,100% { opacity: 0.7; } 50% { opacity: 1.0; } }
@keyframes spinner-pulse { 0%,100% { opacity: 0.5; } 50% { opacity: 1.0; } }
@keyframes glow-pulse { 0%,100% { opacity: 0.35; } 50% { opacity: 1; } }
```

**Source:** [Chrome hardware-accelerated animations](https://developer.chrome.com/blog/hardware-accelerated-animations), [Smashing Magazine GPU Animation](https://www.smashingmagazine.com/2016/12/gpu-animation-doing-it-right/)

### Pattern 4: Theme Toggle FAB

**What:** Floating action button in bottom-right corner that cycles dark -> light -> auto.

**Example:**
```css
.theme-toggle {
  position: fixed;
  bottom: 20px;
  right: 20px;
  z-index: 90; /* Below modals (100) but above content */
  width: 40px;
  height: 40px;
  border-radius: 50%;
  border: 1px solid var(--border2);
  background: color-mix(in srgb, var(--bg1) 80%, transparent);
  backdrop-filter: blur(8px);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 18px;
  transition: transform 0.15s, border-color 0.15s;
}
.theme-toggle:hover {
  transform: scale(1.1);
  border-color: var(--border3);
}
```

**Toggle JS logic:**
```javascript
function cycleTheme() {
  var html = document.documentElement;
  var current = html.getAttribute('data-theme');
  if (current === 'dark') {
    html.setAttribute('data-theme', 'light');
    localStorage.setItem('theme', 'light');
  } else if (current === 'light') {
    html.removeAttribute('data-theme');
    localStorage.removeItem('theme');
    // Auto mode: color-scheme: light dark on :root takes over
  } else {
    html.setAttribute('data-theme', 'dark');
    localStorage.setItem('theme', 'dark');
  }
  updateToggleIcon();
}
```

### Pattern 5: Theme Transition

**What:** 200ms cross-fade on all CSS variables when theme switches.

**Example:**
```css
:root {
  transition: color 200ms ease, background-color 200ms ease, border-color 200ms ease;
}
/* Disable for reduced motion */
@media (prefers-reduced-motion: reduce) {
  :root { transition: none !important; }
}
```

**Important caveat:** CSS custom properties themselves cannot be transitioned (they have no interpolation type). The transition must be on the computed properties that consume them (`color`, `background-color`, `border-color`, `fill`, `stroke`). Apply the transition to a broad selector like `*, *::before, *::after` with `transition: color 200ms, background-color 200ms, border-color 200ms, fill 200ms, stroke 200ms`. This is acceptable for a 200ms one-shot toggle event.

### Anti-Patterns to Avoid
- **Duplicate `:root` blocks for light and dark:** Creates two sources of truth that drift apart. Use `light-dark()` instead.
- **`!important` to override inline styles for theming:** Phase 05 converted inline color attributes to `style="fill:var(--x)"`. Do NOT re-introduce `!important` -- fix the remaining hardcoded values at the source.
- **Animating `stroke-dashoffset`, `fill`, `stroke-width`, or `left`:** These trigger layout/repaint. Use only `transform` and `opacity`.
- **`will-change` on long-lived elements:** Each `will-change` creates a GPU compositor layer consuming memory. Only use on actively-animating elements, remove after animation completes.
- **External script for FOUC prevention:** Must be inline in `<head>`. External scripts are parsed asynchronously and will miss the first paint.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Theme auto-detection | Custom OS detection logic | `color-scheme: light dark` + `light-dark()` | Browser handles all detection natively. Zero JS needed for auto mode. |
| Theme persistence | Cookie-based or server-side theme | `localStorage.getItem('theme')` in inline `<head>` script | Synchronous, no network request, works offline. |
| GPU animation detection | Runtime check for compositor support | Stick to `transform` + `opacity` only | These properties are guaranteed GPU-composited in all modern browsers since 2020. |
| Font loading state management | JS-based font load tracking | `font-display: swap` on the Google Fonts link | Browser handles FOUT/FOIT natively. No custom JS needed. |
| Color scheme media query polyfill | JS polyfill for `prefers-color-scheme` | Native CSS | 97%+ browser support. <3% gracefully degrades to dark theme (current default). |

**Key insight:** The entire theming system requires approximately 15 lines of JS (FOUC script + toggle handler). Everything else is CSS. Do not over-engineer with theme providers, context objects, or event bus patterns.

## Common Pitfalls

### Pitfall 1: Hardcoded Colors in base.js Surviving Theme Switch
**What goes wrong:** Theme toggle changes CSS variables but 119 hardcoded hex values in `base.js` ignore the switch. Modal backgrounds stay `#111`, text stays `#eee`, code blocks stay `#1a1a1a`. Result: "Frankenstein UI" with mixed themes.
**Why it happens:** Phase 05 extracted the 78 CSS vars to `theme.js` but did not migrate all consuming references in `base.js`. The hex values there are the legacy direct references.
**How to avoid:** Systematic audit of `base.js` -- every `#xxx` hex color must become a `var(--xxx)` reference. Map each hardcoded color to its nearest existing CSS variable. Add new variables for colors not yet covered (e.g., event type badge backgrounds like `#185FA520`).
**Warning signs:** Any `grep '#[0-9a-fA-F]' base.js` hit that is not inside a `var()` or `light-dark()` declaration.

### Pitfall 2: Hardcoded Colors in shell.js SVG/HTML Generation
**What goes wrong:** The shell.js file has 122 hardcoded hex colors in string-concatenated HTML/SVG. These include SVG gradient stops (rainbow-grad), inline styles on modals and detail panels, and dynamically computed colors in `getNodeStyle()`.
**Why it happens:** JS-generated SVG and HTML use string templates with baked-in color values.
**How to avoid:** For static references, replace hex with `var(--xxx)`. For dynamic references in JS, use `var()` in the `style=` attribute string (these work because the SVG is inline HTML, not external). Phase 05 already converted many SVG attributes to `style=` with `var()` -- extend this pattern to remaining holdouts.
**Warning signs:** Theme switch changes page background but graph nodes, edges, modals, or detail panels retain dark-mode colors.

### Pitfall 3: light-dark() Only Works for Color Values
**What goes wrong:** Developer tries `border: light-dark(1px, 2px) solid black` or `opacity: light-dark(0.5, 0.8)`. `light-dark()` only accepts `<color>` values -- not numbers, lengths, or other types.
**Why it happens:** Misunderstanding the function scope. `light-dark()` is a color function, not a general theming function.
**How to avoid:** For non-color theme-dependent values (like box-shadow spread, opacity, border-width), use the `data-theme` selector approach:
```css
:root { --modal-shadow: 0 8px 32px rgba(0,0,0,0.6); }
html[data-theme="light"] { --modal-shadow: 0 4px 16px rgba(0,0,0,0.15); }
```
These cases should be rare -- most theme differences are color differences.

### Pitfall 4: Ant Animation left-to-translateX Conversion Breaks Positions
**What goes wrong:** Ant keyframes use `left: X%` (percentage of containing block) for horizontal position. Simply replacing `left: 65%` with `transform: translateX(65%)` changes the reference frame -- `translateX(%)` is relative to the element's own width, not the container.
**Why it happens:** CSS `left` percentage resolves against the containing block width. CSS `translateX` percentage resolves against the element's own width.
**How to avoid:** Convert `left: X%` to `transform: translateX(Xvw)` using viewport width units, or use `calc()` to convert percentages. Since ants are `position: absolute` in a `position: fixed` container that spans the full viewport width, `left: X%` is equivalent to `left: Xvw`. So use `transform: translateX(Xvw)` and set `left: 0`. Alternatively, keep `left` as the positioning property but use `transform: translate(0, Ypx)` for the vertical wobble only -- the horizontal movement via `left` happens once per ~120s (not continuous) so layout cost is minimal.
**Warning signs:** Ants appear bunched at left edge or move only a few pixels instead of across the viewport.

### Pitfall 5: Theme Transition Causes 200ms Layout Thrash
**What goes wrong:** Adding `transition: all 200ms` to `*` causes every property change during theme switch to be animated, including `width`, `height`, `padding`, and `margin`. This triggers hundreds of layout recalculations during the 200ms transition.
**Why it happens:** The `all` keyword in transition includes layout-triggering properties.
**How to avoid:** Explicitly list only color-related properties:
```css
* { transition: color 200ms, background-color 200ms, border-color 200ms, fill 200ms, stroke 200ms, box-shadow 200ms; }
```
This transitions visual appearance only, without triggering layout. Better yet, apply this transition class only during the toggle event and remove it after 300ms.

### Pitfall 6: DOMPurify Defer Breaks Markdown Rendering
**What goes wrong:** Deferring DOMPurify means `window.DOMPurify` is undefined when the initial state fetch completes and tries to render markdown. Graph node detail, journal entries, and session content all call `DOMPurify.sanitize()`.
**Why it happens:** The current code loads DOMPurify synchronously in `<head>` and relies on it being available immediately.
**How to avoid:** Check for `window.DOMPurify` before using it. If unavailable, either skip sanitization temporarily (acceptable for server-generated content from trusted KV) or queue the render and retry when the script loads. The simplest approach: use `<script defer>` instead of full async -- `defer` guarantees execution before `DOMContentLoaded`, which is before the API state fetch returns.

## Code Examples

### Complete Theme Variable Conversion (theme.js)
```javascript
// Source: Phase 06 CONTEXT.md locked palette + light-dark() pattern
export const THEME_CSS = `
:root {
  color-scheme: light dark;

  /* Background tones */
  --bg: light-dark(#f8f9fa, #0d0d0d);
  --bg1: light-dark(#f1f3f5, #111);
  --bg2: light-dark(#e9ecef, #1a1a1a);
  --bg3: light-dark(#ffffff, #0c0c0c);

  /* Borders */
  --border: light-dark(#dee2e6, #222);
  --border2: light-dark(#ced4da, #2a2a2a);
  --border3: light-dark(#adb5bd, #333);

  /* Text hierarchy */
  --text: light-dark(#495057, #ccc);
  --text2: light-dark(#6c757d, #888);
  --text3: light-dark(#868e96, #666);
  --text4: light-dark(#6c757d, #999);
  --heading-color: light-dark(#111111, #eee);
  --text-bright: light-dark(#212529, #ddd);
  --text-dim: light-dark(#495057, #bbb);
  --text-muted: light-dark(#adb5bd, #555);
  --text-code: light-dark(#8b3a3a, #daa);

  /* Brand accent colors (darkened ~12% for WCAG AA on light bg) */
  --green: light-dark(#177a5b, #1D9E75);
  --amber: light-dark(#9a6213, #BA7517);
  --red: light-dark(#c43c3b, #E24B4A);
  --blue: light-dark(#144f8a, #185FA5);
  --purple: light-dark(#453e9d, #534AB7);
  --coral: light-dark(#b94c28, #D85A30);
  --pink: light-dark(#802d48, #993556);
  --gray: light-dark(#4e4d4a, #5F5E5A);
  --cyan: light-dark(#0891b2, #06b6d4);

  /* Graph node fills */
  --node-fill: light-dark(#ffffff, #191919);
  --node-fill-selected: light-dark(#f0f0f0, #222);
  --node-fill-proven: light-dark(#e8f5e9, #0f1f18);
  --node-fill-axiom: light-dark(#fef3c7, #1f1a0f);
  --node-fill-audit: light-dark(#fef9ee, #15120d);
  --node-fill-planned: light-dark(#f0f0f8, #131318);
  --node-fill-simulation: light-dark(#f8f9fa, #000000);

  /* Graph edges */
  --edge-default: light-dark(#ccc, #333);
  --edge-critical: light-dark(#2563eb, #3B82F6);

  /* ... status, phase, difficulty, glow, severity vars follow same pattern ... */
}

/* Manual override */
html[data-theme="dark"]  { color-scheme: dark; }
html[data-theme="light"] { color-scheme: light; }

/* Non-color theme-dependent values (light-dark() only supports colors) */
html[data-theme="light"] {
  --modal-shadow: 0 4px 16px rgba(0,0,0,0.12);
  --overlay-bg: rgba(0,0,0,0.4);
}
`;
```

### FOUC Prevention Inline Script (shell.js <head>)
```javascript
// Source: web.dev prefers-color-scheme article + MDN color-scheme docs
// Must be FIRST script in <head>, before any <style> or <link>
`<script>
(function(){
  var t=localStorage.getItem('theme');
  if(t==='dark'||t==='light')document.documentElement.setAttribute('data-theme',t);
})();
</script>`
```

### GPU-Only Ant Keyframes (base.js)
```css
/* Source: Chrome hardware-accelerated animations docs */
/* Convert left: X% to transform: translateX(Xvw) for GPU compositing */
.ant { position: absolute; top: -10px; left: 0; /* fixed at 0, movement via transform */ }

@keyframes ant1 {
  0%    { transform: translateX(var(--ant-start,71vw)) rotate(0deg) scaleX(1) translateY(0); opacity:0; }
  0.8%  { transform: translateX(var(--ant-start,71vw)) rotate(0deg) scaleX(1) translateY(0); opacity:1; }
  2%    { transform: translateX(65vw) rotate(-6deg) scaleX(1) translateY(3px); opacity:1; }
  /* ... rest of keyframes with translateX(Xvw) instead of left:X% ... */
}
```

### Async Font Loading (shell.js <head>)
```html
<!-- Source: web.dev font best practices -->
<!-- Move from blocking to non-blocking: media trick loads async, onload swaps -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet"
  href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;500;600;700&display=swap"
  media="print" onload="this.media='all'">
<noscript>
  <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;500;600;700&display=swap">
</noscript>
```

### Deferred CDN Scripts
```html
<!-- Source: MDN script loading -->
<!-- DOMPurify: defer ensures it loads before DOMContentLoaded but doesn't block paint -->
<script defer src="https://cdn.jsdelivr.net/npm/dompurify@3.2.4/dist/purify.min.js"></script>
<!-- KaTeX CSS: still render-blocking but only CSS (no JS) -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css">
<!-- KaTeX JS: already lazy-loaded (line 2283 of shell.js checks window.katex) -->
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Duplicate `:root` blocks for light/dark | `light-dark()` function | Baseline May 2024 | Single declaration per variable. No duplicate maintenance. |
| `@media (prefers-color-scheme)` for all colors | `color-scheme: light dark` + `light-dark()` | 2024 | Auto-detection without media queries. Manual override via `color-scheme` property. |
| `will-change: left, opacity, transform` | `transform`-only positioning | Ongoing best practice | Animating `left` triggers layout. `translateX()` is GPU-composited. |
| Sync script loading for all CDN deps | `defer` attribute | Long-standing | Unblocks first paint while ensuring execution before DOMContentLoaded. |
| Google Fonts `<link>` in `<head>` (render-blocking) | `media="print" onload="this.media='all'"` trick | 2020+ (web.dev recommended) | Font CSS loads async, text renders in fallback immediately. |

**Deprecated/outdated:**
- `light-dark()` was Baseline Newly Available May 2024. It becomes Widely Available November 2026. At 96%+ support today, it is safe for production.
- SMIL animations (`<animate>`) are deprecated in Chrome -- use CSS animations instead.

## Open Questions

1. **Ant keyframe conversion complexity**
   - What we know: The 3 ant keyframes total ~300 lines of CSS with detailed position percentages using `left: X%`. Converting to `translateX()` requires changing every keyframe stop.
   - What's unclear: Whether `translateX(Xvw)` perfectly matches `left: X%` in the fixed-position container. The ant trail is `position: fixed; left: 0; right: 0;` so its width equals viewport width, making `vw` equivalent to `%`.
   - Recommendation: Convert and test. If `vw` doesn't match perfectly, use `calc(X * 1vw)` or keep `left` for horizontal movement (infrequent, non-infinite, low CPU cost) and only use `transform` for the continuous rotation/wobble.

2. **Remaining hardcoded colors in shell.js (122 occurrences)**
   - What we know: Most are in SVG gradient definitions (rainbow-grad), inline styles on modals, and computed node style values. Phase 05 converted many but not all.
   - What's unclear: How many of these 122 are in code paths that actually need theme awareness (e.g., rainbow gradient stops are decorative and theme-exempt per Phase 05 decisions).
   - Recommendation: Audit each occurrence. Exempt decorative art (logo, rainbow gradient, alffa mark) per Phase 05 CONTEXT.md. Convert the rest to `var()` references.

3. **200ms theme transition performance on low-end devices**
   - What we know: Transitioning `color`, `background-color`, `border-color`, `fill`, `stroke` on `*` selector applies to every element on the page. On a page with ~500 DOM elements, this is ~2500 transition instances.
   - What's unclear: Whether this causes jank on mobile devices.
   - Recommendation: Apply the transition class dynamically only during toggle, remove after 300ms. If jank is observed, limit transition to key containers (body, .main, .detail-panel) instead of `*`.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual browser testing + Chrome DevTools Performance |
| Config file | None (dashboard is a Cloudflare Worker, not a test-framework project) |
| Quick run command | `cd dashboard && npm run build && npx wrangler dev` |
| Full suite command | Manual: open in Chrome, toggle theme, check all 3 views, measure CPU |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| THEME-01 | System color scheme detection | manual | Open in browser with OS dark/light mode | N/A |
| THEME-02 | Toggle button visible and functional | manual | Click FAB, verify 3-state cycle | N/A |
| THEME-03 | Preference persists | manual | Set theme, reload page, verify same theme | N/A |
| THEME-04 | All views correct in both themes | manual | Navigate graph/live/learn in light mode, check for dark-on-dark or light-on-light issues | N/A |
| THEME-05 | SVG graph theme-aware | manual | Toggle theme, verify graph nodes/edges change | N/A |
| PERF-01 | SVG idle CPU <5% | manual | Chrome DevTools Performance tab, record 10s idle on graph view | N/A |
| PERF-03 | Font non-blocking | manual | Chrome DevTools Network tab, verify font loads after first paint | N/A |
| PERF-04 | Ant GPU-composited | manual | Chrome DevTools Layers panel, verify ant elements use compositor | N/A |

### Sampling Rate
- **Per task commit:** `cd dashboard && npm run build` (verify esbuild succeeds)
- **Per wave merge:** Manual browser verification of all 3 views in both themes
- **Phase gate:** All 8 requirements manually verified before `/gsd:verify-work`

### Wave 0 Gaps
None -- existing build infrastructure (`esbuild.config.mjs`, `npm run build`, `wrangler dev`) covers all phase requirements. No new test framework needed for a UI/CSS phase.

## Sources

### Primary (HIGH confidence)
- [MDN: light-dark()](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Values/color_value/light-dark) - Function syntax, behavior, color-scheme interaction
- [MDN: color-scheme](https://developer.mozilla.org/en-US/docs/Web/CSS/color-scheme) - Property behavior, data-theme override pattern
- [MDN: prefers-color-scheme](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-color-scheme) - System preference detection
- [Chrome: Hardware-accelerated animation capabilities](https://developer.chrome.com/blog/hardware-accelerated-animations) - GPU compositing rules, SVG support since Chromium 89
- [caniuse: light-dark()](https://caniuse.com/mdn-css_types_color_light-dark) - 96%+ global support, Baseline May 2024

### Secondary (MEDIUM confidence)
- [web.dev: prefers-color-scheme](https://web.dev/articles/prefers-color-scheme) - FOUC prevention patterns, inline script approach
- [Smashing Magazine: Setting and Persisting Color Scheme Preferences](https://www.smashingmagazine.com/2024/03/setting-persisting-color-scheme-preferences-css-javascript/) - localStorage + CSS approach
- [Smashing Magazine: CSS GPU Animation](https://www.smashingmagazine.com/2016/12/gpu-animation-doing-it-right/) - transform/opacity-only rule
- [web.dev: Optimize web fonts](https://web.dev/learn/performance/optimize-web-fonts) - font-display:swap, preconnect, async loading
- [CSS-Tricks: light-dark()](https://css-tricks.com/almanac/functions/l/light-dark/) - Usage patterns with manual toggle

### Tertiary (LOW confidence)
- None -- all findings verified against primary or secondary sources

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - `light-dark()` verified at 96%+ support, `color-scheme` at 96%+, both in Baseline status
- Architecture: HIGH - Patterns verified against MDN and official docs. Codebase analysis confirms 78 vars in theme.js ready for conversion, 119 hardcoded colors in base.js mapped
- Pitfalls: HIGH - Each pitfall identified from direct source code analysis (exact hex counts, line numbers, animation properties verified)
- Animation fixes: HIGH - GPU compositing rules well-documented by Chrome team. Current problematic animations identified by property name.

**Research date:** 2026-03-19
**Valid until:** 2026-04-19 (stable technologies, 30-day window)
