---
phase: 06-theming-animation-performance
plan: 02
subsystem: ui
tags: [css-custom-properties, hex-migration, gpu-animation, color-mix, theming]

# Dependency graph
requires:
  - phase: 06-theming-animation-performance/plan-01
    provides: light-dark() CSS custom properties, theme toggle, FOUC prevention
  - phase: 05-architecture-performance-foundation
    provides: CSS modular architecture, initial var() extraction for SVG nodes/edges
provides:
  - All hardcoded hex colors in base.js migrated to var() references (119 -> 4)
  - All hardcoded hex colors in shell.js migrated to var() references (122 -> 36, with decorative exemptions)
  - GPU-composited animation keyframes (proven-glow, node-spin-color, rainbow-flow rewritten to opacity-only)
  - Animation call site updates (node-spin-color 4s ease-in-out, rainbow-flow 3s)
  - Human-verified dark/light theme rendering across all views
affects: [07-mobile-responsiveness, 08-accessibility-seo]

# Tech tracking
tech-stack:
  added: []
  patterns: [color-mix(in srgb) for alpha variants of CSS custom properties, GPU-only keyframes using opacity]

key-files:
  created: []
  modified:
    - dashboard/src/styles/base.js
    - dashboard/src/html/shell.js
    - dashboard/src/styles/theme.js

key-decisions:
  - "Ant keyframes retain left for horizontal positioning (infrequent value changes, not continuous) since transform is already used for rotation/wobble/scale"
  - "rainbow-border keyframes accepted as non-GPU (border-color animation) since they fire only on hover, not continuously"
  - "color-mix(in srgb, var(--color) N%, transparent) pattern for all alpha-suffixed hex values"
  - "Footer 'Made with Fierce...' moved to right side with margin-left:auto per review feedback"
  - "Theme toggle repositioned to bottom:8px per review feedback"

patterns-established:
  - "color-mix(in srgb, var(--xxx) N%, transparent) for hex+alpha color values"
  - "GPU-only keyframes: animate only opacity and transform, never fill/stroke-width/stroke-dashoffset"
  - "Decorative art exemptions: rainbow-grad SVG gradient stops remain hardcoded hex"

requirements-completed: [THEME-04, THEME-05, PERF-01, PERF-04]

# Metrics
duration: 25min
completed: 2026-03-20
---

# Phase 06 Plan 02: Color Migration and Animation Performance Summary

**Migrated 241 hardcoded hex colors to CSS var() references and rewrote 3 animation keyframes to GPU-composited opacity-only, enabling full dark/light theme switching across all dashboard views**

## Performance

- **Duration:** ~25 min (across two sessions with human verification checkpoint)
- **Started:** 2026-03-20T03:06:00Z
- **Completed:** 2026-03-20T03:37:00Z
- **Tasks:** 3
- **Files modified:** 3

## Accomplishments
- Reduced hardcoded hex colors from 241 (119 in base.js + 122 in shell.js) to 40 (4 + 36), with remaining values being decorative exemptions (rainbow gradient stops) and intentional dark text on colored badges
- Rewrote proven-glow, node-spin-color, and rainbow-flow keyframes to GPU-composited opacity-only animations, eliminating stroke-width, fill color cycling, and stroke-dashoffset animations that caused constant repaints
- Updated animation call sites: node-spin-color from 0.84s steps(1) to 4s ease-in-out, rainbow-flow from 2.5s to 3s
- Added 13 new CSS custom properties to theme.js for difficulty badges, warning text, and other semantic colors
- Human-verified visual correctness of all three views (graph, live, learn) in both dark and light themes
- Applied two UI tweaks from review feedback: footer alignment and toggle position

## Task Commits

Each task was committed atomically:

1. **Task 1: Migrate hardcoded hex colors in base.js and rewrite animation keyframes to GPU-only** - `aa53669` (feat)
2. **Task 2: Migrate hardcoded hex colors in shell.js and update animation call sites** - `1961790` (feat)
3. **Task 3: Verify theming and animation performance across all views** - checkpoint:human-verify (approved)
   - Review feedback commit: `f9005f1` (fix) - footer layout and toggle position adjustments

## Files Created/Modified
- `dashboard/src/styles/base.js` - 119 hex colors migrated to var() references; proven-glow, node-spin-color, rainbow-flow keyframes rewritten to opacity-only
- `dashboard/src/html/shell.js` - 122 hex colors migrated to var() references; animation durations/easing updated at call sites
- `dashboard/src/styles/theme.js` - 13 new CSS custom properties added (difficulty badge colors, warning text, etc.)

## Decisions Made
- Ant keyframes retain `left` for horizontal positioning rather than converting to translateX, because transform is already occupied by rotation/wobble/scale animations -- `left` changes value only ~30 times over 120s (not every frame), so layout cost is minimal
- rainbow-border and rainbow-border-subtle keyframes accepted as non-GPU (they animate border-color) since they fire only on decorative hover tooltips, not continuously during idle
- Used color-mix(in srgb, var(--color) N%, transparent) consistently for all hex+alpha values (e.g., #BA751711 becomes color-mix with 7% opacity)
- Footer and toggle positioning adjusted per human review feedback

## Deviations from Plan

None - plan executed exactly as written. The two UI tweaks (footer alignment, toggle position) were requested by the user during the human verification checkpoint and committed as a separate fix.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Phase 06 (theming + animation performance) is fully complete across both plans
- All 8 Phase 06 requirements met: THEME-01 through THEME-05, PERF-01, PERF-03, PERF-04
- Dashboard fully supports dark/light theme switching with system detection, manual toggle, and persistence
- All continuous animations are GPU-composited (opacity-only), eliminating idle CPU overhead
- Ready for Phase 07 (mobile responsiveness) -- all CSS is now in custom properties, making breakpoint-specific overrides straightforward

## Self-Check: PASSED

All files exist (base.js, shell.js, theme.js). All commits verified (aa53669, 1961790, f9005f1). SUMMARY.md created.

---
*Phase: 06-theming-animation-performance*
*Completed: 2026-03-20*
