---
phase: 08-data-explorer
plan: 01
subsystem: ui
tags: [dashboard, explorer, cross-reference, mode-toggle, collapsible-sections]

# Dependency graph
requires:
  - phase: 05-data-pipeline
    provides: refreshFromAPI, LIVE_DATA_APIS, POST /api/data/:dataset/refresh
  - phase: 06-narrative-journey
    provides: NARRATIVE_CLAIMS, renderProofProgress, initScrollama
provides:
  - Mode toggle switching between narrative scrollytelling and explorer dataset browser
  - Collapsible dataset sections with per-dataset refresh buttons
  - Enhanced explorer entries with Lean proof module links and status badges
  - Cross-reference panel connecting measurements to narrative claims
  - Hash-based routing (/data#explorer) with browser navigation support
affects: []

# Tech tracking
tech-stack:
  added: []
  patterns: [segmented-control-toggle, collapsible-sections, inline-cross-reference-panel, hash-routing]

key-files:
  created: []
  modified:
    - dashboard/src/html/shell.js
    - dashboard/src/styles/data.js

key-decisions:
  - "Mode toggle uses segmented control style (two joined spans with active highlight)"
  - "Explorer sections: first dataset expanded, rest collapsed by default"
  - "Cross-reference panel renders inline below entry (not modal or sidebar)"
  - "Cross-ref lookup uses both source-matching and domain-based mapping"
  - "Only one cross-reference panel open at a time (others auto-close)"

patterns-established:
  - "Segmented toggle: span.toggle-option with data-mode attribute, delegated click handler"
  - "Collapsible sections: CSS .collapsed class hides .explorer-section-body and rotates chevron"
  - "Cross-reference cache: _xrefCache built once per render, cleared on re-render"

requirements-completed: [EXP-01, EXP-02, EXP-03, EXP-04, EXP-05]

# Metrics
duration: 10min
completed: 2026-03-28
---

# Phase 8 Plan 1: Data Explorer Summary

**Explorer mode toggle with collapsible dataset browser, Lean proof links, status badges, and inline cross-reference panels connecting measurements to narrative claims**

## Performance

- **Duration:** 10 min
- **Started:** 2026-03-28T01:12:39Z
- **Completed:** 2026-03-28T01:22:25Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- Added Narrative/Explorer mode toggle with segmented control UI at top of /data view
- Explorer mode renders all 5 datasets as collapsible sections with measurement counts, source links, and per-dataset refresh buttons
- Each measurement entry shows name, value with uncertainty, formal status badge, and clickable Lean module link
- Cross-reference panel expands inline below any entry, showing which NARRATIVE_CLAIMS the measurement validates
- Hash-based routing: /data#explorer loads explorer directly, browser back/forward works via popstate and hashchange handlers

## Task Commits

Each task was committed atomically:

1. **Task 1: Mode toggle, hash routing, and explorer layout with collapsible datasets + refresh** - `aa656c4a` (feat)
2. **Task 2: Cross-reference panel and enhanced Lean proof links in explorer entries** - `545f165f` (feat)

## Files Created/Modified
- `dashboard/src/html/shell.js` - Added dataViewMode state, toggleDataMode, renderExplorerView, renderExplorerEntry, buildCrossReferences, renderCrossRefPanel, hash routing handlers, event delegation for toggle/collapse/xref
- `dashboard/src/styles/data.js` - Added explorer CSS: toggle button, collapsible sections, explorer entries, Lean links, cross-reference panel, responsive styles

## Decisions Made
- Segmented control toggle style (Narrative | Explorer) centered below hero subtitle
- First dataset expanded by default, rest collapsed -- prevents overwhelming on first load
- Cross-reference panel is inline (expands below entry) rather than modal or sidebar -- simpler and more natural for drill-down
- Domain-based cross-reference mapping (bellTests -> bell-nonlocality, latticeQCD -> mass-gap, etc.) supplements source-matching for broader coverage
- DATASET_API_MAP maps only pdg and spectral to live APIs; other datasets show "No live API" badge

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Known Stubs
None - all functionality is fully wired.

## Next Phase Readiness
- Explorer mode is complete and functional
- Dashboard smoke test passes (pre-existing D3 CDN failure is unrelated)

## Self-Check: PASSED

All files exist. All commits verified.

---
*Phase: 08-data-explorer*
*Completed: 2026-03-28*
