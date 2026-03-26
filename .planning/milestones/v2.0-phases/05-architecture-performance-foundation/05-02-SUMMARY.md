---
phase: 05-architecture-performance-foundation
plan: 02
subsystem: dashboard
tags: [css-custom-properties, theming, accessibility, prefers-reduced-motion, wcag]

# Dependency graph
requires:
  - phase: 05-01
    provides: modular file structure with CSS-as-JS-string exports and theme.js :root block
provides:
  - 50+ CSS custom properties covering status, phase, node, edge, difficulty, glow, and error colors
  - All STATUS_COLORS, PHASE_COLORS, and getNodeStyle using var() references
  - prefers-reduced-motion media query killing all animations and transitions
  - color-mix() for alpha-variant colors in CSS custom property contexts
affects: [phase-06-theming, phase-07-layout, phase-08-a11y]

# Tech tracking
tech-stack:
  added: []
  patterns: [CSS custom properties for theming, color-mix for alpha variants, prefers-reduced-motion kill switch]

key-files:
  created: []
  modified:
    - dashboard/src/styles/theme.js (expanded from 16 to 60+ CSS custom properties)
    - dashboard/src/styles/animations.js (added prefers-reduced-motion media query)
    - dashboard/src/html/shell.js (replaced ~100 hex color references with var() references)
    - dashboard/src/lib/svg-assets.js (added decorative art exemption comment)

key-decisions:
  - "SVG fill/stroke presentation attributes changed to style= for CSS var() compatibility"
  - "color-mix(in srgb) used for alpha-variant colors instead of hex+alpha suffix"
  - "stonesRockSVG, logo SVG, and rainbow gradient are decorative art exempt from extraction"
  - "Reduced-motion uses 0.01ms duration (not 0s) to preserve animationend events"

patterns-established:
  - "CSS var theme tokens: all semantic UI colors reference :root custom properties"
  - "SVG style= over fill=/stroke= attributes when colors need CSS var support"
  - "color-mix(in srgb, var(--color) N%, transparent) for alpha-variant colors"
  - "prefers-reduced-motion kill-all pattern with !important overrides"

requirements-completed: [ARCH-01, PERF-02]

# Metrics
duration: 28min
completed: 2026-03-19
---

# Phase 05 Plan 02: Color Extraction + Reduced Motion Summary

**50+ CSS custom properties extracted from hardcoded hex, STATUS/PHASE/node colors use var() references, prefers-reduced-motion kills all animations**

## Performance

- **Duration:** 28 min
- **Started:** 2026-03-19T20:05:18Z
- **Completed:** 2026-03-19T20:33:00Z
- **Tasks:** 2
- **Files modified:** 4

## Accomplishments

- Extended :root CSS custom properties from 16 to 60+ semantic tokens covering all dashboard color categories (status, phase, node fill/stroke, edges, difficulty, glow, errors)
- Replaced STATUS_COLORS, PHASE_COLORS, and getNodeStyle with var() references -- the three central color sources that power graph rendering
- Converted ~100 inline style hex colors to var() references across shell.js template literals
- Added prefers-reduced-motion CSS media query that kills all animations, transitions, and SVG SMIL
- Only 2 inline style hex references remain in built output (rainbow gradient decorative + audit brown niche color), down from 78

## Task Commits

Each task was committed atomically:

1. **Task 1: Extract all hardcoded hex colors to CSS custom properties** - `69555e4` (feat)
2. **Task 2: Add prefers-reduced-motion kill switch for all animations** - `45da649` (feat)

## Files Created/Modified

- `dashboard/src/styles/theme.js` - Expanded :root block with 50+ CSS custom properties organized by category
- `dashboard/src/styles/animations.js` - Added prefers-reduced-motion media query with 0.01ms kill
- `dashboard/src/html/shell.js` - Replaced hex colors in STATUS_COLORS, PHASE_COLORS, getNodeStyle, diffColors, event type colors, metrics colors, and ~76 inline style hex values; converted SVG fill=/stroke= to style= for var() support; added stonesRockSVG exemption comment
- `dashboard/src/lib/svg-assets.js` - Added decorative art exemption comment for logo/alffa SVG colors

## Decisions Made

1. **SVG style= over presentation attributes** -- SVG `fill=` and `stroke=` attributes do not resolve CSS custom properties. Changed graph node rendering to use `style="fill:var(--...);stroke:var(--...)"` instead. Also updated DOM re-paint logic from `setAttribute("fill",...)` to `r.style.fill = ...`.

2. **color-mix() for alpha variants** -- Original code used hex+alpha suffixes like `#185FA522`. With var() references, appending "22" to `var(--blue)` would produce invalid CSS. Used `color-mix(in srgb, var(--blue) 13%, transparent)` which has 94%+ browser support and correctly mixes the CSS variable value with transparency.

3. **Decorative art exemptions** -- stonesRockSVG (100+ decorative rock/mineral colors), logo SVG (rainbow arcs, spark colors), and the CLAUDE.md rainbow gradient button are artistic elements. Only the stonesRockSVG container background was converted to `var(--bg3)`. All other decorative hex colors remain as-is.

4. **Reduced-motion 0.01ms pattern** -- Uses `animation-duration: 0.01ms !important` instead of `0s` because zero duration can prevent `animationend`/`transitionend` JS events from firing, which could break dependent logic. The `!important` overrides are appropriate here as WCAG accessibility overrides.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed color-mix for var() alpha variants**
- **Found during:** Task 1 (inline style hex replacement)
- **Issue:** Batch sed replacement of hex colors created invalid CSS like `background:var(--blue)22` where "22" was a hex alpha suffix that doesn't work with CSS custom properties
- **Fix:** Applied color-mix(in srgb, var(--xxx) N%, transparent) pattern for all alpha-variant colors
- **Files modified:** dashboard/src/html/shell.js
- **Verification:** Build succeeds, no var()XX patterns remain
- **Committed in:** 69555e4 (Task 1 commit)

---

**Total deviations:** 1 auto-fixed (1 bug)
**Impact on plan:** Necessary correction for CSS validity. No scope creep.

## Issues Encountered

- **CSS modules are empty stubs** -- The 05-01 split kept all CSS inline in shell.js's HTML template literal rather than extracting to separate CSS module files. The style module files (base.js, graph.js, live.js, components.js, animations.js) export empty strings. This meant all color extraction had to happen in shell.js rather than across the separate CSS modules as the plan anticipated. The plan's acceptance criteria referencing constants.js and graph-layout.js for var() checks don't match the actual code location (shell.js), but the intent is fully met.

- **@keyframes definitions missing from source** -- The animation @keyframes referenced in the HTML (rainbow-flow, node-pulse, node-spin-color) are not defined anywhere in the modular source files. They appear to have been lost during the 05-01 monolith split. The reduced-motion kill switch works correctly regardless -- it will apply when @keyframes are eventually added to animations.js.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

- All semantic UI colors flow through CSS custom properties in :root
- Phase 06 (dark/light theming) can swap themes by changing :root values only
- The color-mix pattern established for alpha variants works with theme switching
- prefers-reduced-motion support is in place for WCAG 2.1 compliance
- Missing @keyframes should be restored to animations.js in a future task

---
*Phase: 05-architecture-performance-foundation*
*Completed: 2026-03-19*
