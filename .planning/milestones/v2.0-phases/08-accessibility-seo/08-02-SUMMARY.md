---
phase: 08-accessibility-seo
plan: 02
subsystem: ui
tags: [aria, listbox, keyboard-navigation, opengraph, og-image, cache-control, seo, roving-tabindex]

# Dependency graph
requires:
  - phase: 08-accessibility-seo
    plan: 01
    provides: ARIA labels, focus trapping, semantic landmarks, dialog roles
provides:
  - WAI-ARIA listbox pattern with roving tabindex for graph and list views
  - Keyboard navigation (arrow keys, Enter/Space, Escape, Home/End)
  - OpenGraph meta tags with dynamic proof stats from KV
  - Twitter Card meta tags for rich social previews
  - /og-image.png route serving PhysProof logo SVG
  - Cache-Control headers on all HTML and API responses
affects: []

# Tech tracking
tech-stack:
  added: []
  patterns: [WAI-ARIA listbox composite widget, roving tabindex, OG meta tag injection, apiHeaders pattern for DRY cache headers]

key-files:
  modified:
    - dashboard/src/html/shell.js
    - dashboard/src/index.js
    - dashboard/src/api/routes.js

key-decisions:
  - "SVG gets role=listbox via JS (setAttribute) since SVG elements in template literals cannot use role directly on the svg root"
  - "Roving tabindex pattern: container is single tab stop, arrow keys move tabindex=0 between role=option items"
  - "apiHeaders object extends corsHeaders with Cache-Control: no-cache, no-store -- DRY pattern applied to 39 API responses"
  - "OG image served as SVG (not PNG) since Workers cannot render raster images; Slack/Discord support SVG in og:image"

patterns-established:
  - "Listbox composite widget: container role=listbox tabindex=0, items role=option tabindex=-1, one active item tabindex=0"
  - "apiHeaders: shared header object for all API JSON/text responses with CORS + Cache-Control"

requirements-completed: [A11Y-03, SEO-01, SEO-02]

# Metrics
duration: 6min
completed: 2026-03-20
---

# Phase 08 Plan 02: Keyboard Navigation + SEO Summary

**WAI-ARIA listbox pattern with roving tabindex for graph/list keyboard navigation, OpenGraph meta tags with live proof stats, OG image route, and Cache-Control on all responses**

## Performance

- **Duration:** 6 min
- **Started:** 2026-03-20T17:31:41Z
- **Completed:** 2026-03-20T17:38:23Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- Graph SVG and list view both use WAI-ARIA listbox composite widget pattern with roving tabindex
- Arrow keys (Up/Down/Left/Right), Home, End navigate between nodes; Enter/Space activates; Escape deselects
- Screen readers announce "Graph, N nodes. Use arrow keys to navigate." and "Node list, N items. Use arrow keys to navigate."
- HTML responses include OpenGraph and Twitter Card meta tags with dynamic proof stats from KV store
- /og-image.png serves a branded SVG with the PhysProof U-loop logo, project name, and tagline
- All HTML pages have Cache-Control: no-cache; all API responses have Cache-Control: no-cache, no-store
- RSS feed, individual reports, and diagram SVGs retain their existing public caching policies

## Task Commits

Each task was committed atomically:

1. **Task 1: Listbox composite widget pattern for graph and list keyboard navigation** - `bae79fc` (feat)
2. **Task 2: OpenGraph meta tags, OG image route, and Cache-Control headers** - `04d8aa0` (feat)

## Files Created/Modified
- `dashboard/src/html/shell.js` - Listbox roles, roving tabindex, keyboard handlers for graph SVG and list view; buildSpaHtml() accepts OG description options and emits OG + Twitter Card meta tags
- `dashboard/src/index.js` - Fetches proof stats from KV for OG description, passes to buildSpaHtml(); /og-image.png route; Cache-Control: no-cache on HTML responses
- `dashboard/src/api/routes.js` - apiHeaders with Cache-Control: no-cache, no-store applied to all 39 API response paths; RSS/report/diagram Cache-Control preserved

## Decisions Made
- SVG element gets role=listbox via JS setAttribute after rendering (not in template literal) since the SVG is built as a string and the root `<svg>` element needs dynamic attributes
- Used roving tabindex instead of aria-activedescendant -- simpler implementation, native focus movement, and better screen reader support
- Created apiHeaders object that extends corsHeaders with Cache-Control -- applied to all 39 API responses via single constant, avoids N duplicate header strings
- OG image served as SVG since Cloudflare Workers cannot render raster PNG; Slack, Discord, and most crawlers support SVG in og:image references

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Phase 08 (Accessibility + SEO) is now complete -- all 6 requirements (A11Y-01 through A11Y-04, SEO-01, SEO-02) delivered across 2 plans
- v2.0 Dashboard Overhaul milestone is complete (phases 05-08 all done)

---
*Phase: 08-accessibility-seo*
*Completed: 2026-03-20*
