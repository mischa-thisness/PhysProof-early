# Phase 06: Theming + Animation Performance - Context

**Gathered:** 2026-03-19
**Status:** Ready for planning

<domain>
## Phase Boundary

Dark/light theme with system preference detection and manual toggle, fix CPU-heavy SVG animations (rainbow-flow, node-spin-color, ant swarm), and optimize font/script loading. Phase 05 already extracted all colors to CSS custom properties and implemented reduced-motion kill switch.

</domain>

<decisions>
## Implementation Decisions

### Theme toggle UI
- Floating action button in bottom-right corner (not in nav bar)
- Icon button style: sun/moon/auto icons (~36-44px circle, subtle border, semi-transparent bg)
- 3-state cycle: dark -> light -> auto (auto = delete localStorage, follow OS prefers-color-scheme)
- Tooltip on hover showing next state: "Switch to light" / "Switch to dark" / "Switch to auto"
- Smooth 200ms cross-fade transition on theme switch (all CSS vars transition together)
- Disabled when prefers-reduced-motion is active (instant swap instead)

### Default theme behavior
- First load: follow system preference via prefers-color-scheme media query (THEME-01)
- After manual toggle: persist choice in localStorage (THEME-03)
- "Auto" state: clears localStorage, re-reads system preference

### Light theme palette
- Background: cool gray-white tones (#f8f9fa page, #f1f3f5 surface, #e9ecef inset, #ffffff elevated)
- Text: near-black hierarchy (#1a1a1a primary, #495057 secondary, #868e96 muted, #111111 headings)
- Borders: subtle light gray (#dee2e6 primary, #ced4da medium, #adb5bd strong)
- Accent colors: same hues as dark mode, slightly darkened ~10-15% for WCAG AA contrast on light backgrounds
- Code text: #8b3a3a (dark reddish-brown on light background)

### SVG graph in light mode
- Inverted fills, same structure: node fills become white (#ffffff), strokes keep colored identity
- Edges become light gray (#ccc), critical path edges stay blue
- Selected node: slightly darker fill (#f0f0f0) instead of slightly lighter

### Animation fixes (PERF-01, PERF-04)
- **rainbow-flow**: Replace continuous stroke-dashoffset with CSS opacity pulse (0.7-1.0 over ~3s) on critical path edges only. Non-critical edges static.
- **node-spin-color**: Replace fill color cycling with opacity pulse (0.5-1.0) at fixed color. GPU-composited.
- **ant swarm**: Keep all 3 ants, convert movement from left/top to transform:translateX/Y. Fade via opacity. Remove explicit will-change. GPU-composited only.
- **proven-glow**: Convert box-shadow animation to opacity pulse on pseudo-element or glow layer. GPU-composited.
- **node-pulse**: Verify GPU-friendly (likely already transform/opacity), fix if not.
- **Principle**: ALL animations after this phase use only GPU-composited properties (transform, opacity). Zero non-composited animations.

### Font loading (PERF-03)
- Async load JetBrains Mono with font-display:swap — text renders immediately in system monospace fallback, swaps when font arrives
- Brief FOUT (flash of unstyled text) is acceptable tradeoff for faster first paint
- Also defer DOMPurify and KaTeX CDN script loads (add defer attribute) — only needed after initial render

### Claude's Discretion
- Exact light-mode accent color hex values (within the "same hue, ~10-15% darker" constraint)
- Implementation technique for async font loading (media trick vs JS injection)
- How to structure the light theme CSS (separate :root block with class selector, prefers-color-scheme media query, or both)
- Exact opacity pulse timing curves and durations for replaced animations
- How to handle the 200ms theme transition (transition on :root, or per-property)
- Fallback monospace font stack for font-display:swap

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard source (post Phase 05 split)
- `dashboard/src/styles/theme.js` — Current CSS custom properties (78 vars in :root, dark theme only). This is the file to add light theme to.
- `dashboard/src/styles/animations.js` — Current reduced-motion kill switch. Animation keyframe definitions live here.
- `dashboard/src/html/shell.js` — Inline animation usage: rainbow-flow (line 1522, 1621), node-spin-color (line 1628), node-pulse (line 1595). These are the animation call sites to update.
- `dashboard/src/lib/svg-assets.js` — SVG assets with style= attributes (converted from fill/stroke in Phase 05). Theme-aware via CSS vars.

### Phase 05 context (prior decisions)
- `.planning/phases/05-architecture-performance-foundation/05-CONTEXT.md` — Decisions about file structure, color extraction approach, light theme palette direction ("same accents at adjusted brightness"), SVG style= conversion, color-mix usage, and decorative art exemptions.

### Requirements
- `.planning/REQUIREMENTS.md` — THEME-01 through THEME-05, PERF-01, PERF-03, PERF-04 mapped to this phase.

### Research from Phase 05
- `.planning/research/STACK.md` — Technology recommendations: CSS custom properties, GPU compositing
- `.planning/research/ARCHITECTURE.md` — Theming patterns, file split boundaries
- `.planning/research/PITFALLS.md` — 246+ inline colors (now extracted), animation CPU issues

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `styles/theme.js` THEME_CSS: 78 CSS custom properties already defined for dark theme. Light theme = second :root block overriding these vars.
- `styles/animations.js` ANIMATION_CSS: reduced-motion kill switch already works. Animation keyframes to be rewritten here.
- All SVG style= attributes already use CSS var() references (Phase 05 conversion). Theme switch will propagate automatically.

### Established Patterns
- CSS as JS string exports: each style module exports a const string, concatenated at build time. Light theme CSS follows this pattern.
- `color-mix(in srgb)` used for alpha variants of CSS custom properties. Light theme can use the same technique.
- esbuild pipeline: any new JS (theme toggle logic, localStorage handling) goes through the same build.

### Integration Points
- `html/shell.js`: The HTML template where the toggle button DOM element and client-side JS will be added
- `styles/theme.js`: Where the light theme :root block will be added
- `styles/animations.js`: Where GPU-composited keyframes will replace current CPU-heavy ones
- `html/shell.js` lines 1522/1595/1621/1628: Inline animation references that need updating to new keyframe names/properties

</code_context>

<specifics>
## Specific Ideas

No specific requirements — open to standard approaches. User gave discretion on implementation details while locking down the visual/behavioral decisions above.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 06-theming-animation-performance*
*Context gathered: 2026-03-19*
