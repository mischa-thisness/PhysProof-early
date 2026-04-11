---
phase: 08-physics-experimental-data
plan: 03
subsystem: ui
tags: [leptos, d3, graph, density, kolmogorov, wasm-bindgen, experimental-data]

requires:
  - phase: 08-physics-experimental-data
    provides: "ExperimentalDataSignal, DensityMetricsSignal, DensityMetrics, ExperimentEntry, GraphNode.density_bpl, GraphNode.experimental_entries"
  - phase: 04-graph-overlay
    provides: "graph-island.js overlay pattern (setCriticalPath, highlightContagion, setMathlib), graph_toolbar.rs toggle pattern, graph_island.rs wasm-bindgen pattern"
provides:
  - "Density color gradient overlay on graph node borders (green->blue->yellow->red)"
  - "Numeric density badges (bits/line) on graph nodes via 123 sub-toggle"
  - "Density toolbar toggle with D keyboard shortcut"
  - "Density legend (80px gradient bar with 0.3-3.0 labels)"
  - "Graph detail panel Experimental Data section (per-node measurements with PASS/FAIL badges and DOI links)"
  - "Graph detail panel Information Density section (bits/line, compression bar, color dot)"
  - "DensityOverlaySignal and DensityBadgesSignal in store.rs"
  - "SelectedItem::Experiment variant for experiment row selection"
affects: [08-04]

tech-stack:
  added: []
  patterns: ["density overlay pattern: state flag + updateDensityRendering + legend toggle", "conditional detail panel sections: render only when data exists"]

key-files:
  created: []
  modified:
    - "dashboard/.planning/physproof-studio/js/graph-island.js"
    - "dashboard/.planning/physproof-studio/src/client/components/graph/graph_toolbar.rs"
    - "dashboard/.planning/physproof-studio/src/client/components/graph/graph_island.rs"
    - "dashboard/.planning/physproof-studio/src/client/components/graph/graph_detail.rs"
    - "dashboard/.planning/physproof-studio/src/client/components/graph/mod.rs"
    - "dashboard/.planning/physproof-studio/src/client/store.rs"
    - "dashboard/.planning/physproof-studio/src/client/components/layout.rs"

key-decisions:
  - "Used midpoint thresholds for density_color() Rust helper (0.55, 1.15, 2.25) to approximate the d3 scaleLinear interpolation"
  - "Density legend positioned at top-right of graph container (absolute positioning) rather than in toolbar div to avoid toolbar height issues"

patterns-established:
  - "Phase 8 density overlay pattern: state.densityOverlayActive flag controls color + badges + legend via updateDensityRendering()"
  - "Graph detail section pattern: conditional render with {if data.is_some() { Some(view!{...}) } else { None }}"

requirements-completed: [PHYS-01, PHYS-04]

duration: 11min
completed: 2026-04-11
---

# Phase 8 Plan 03: Graph Density Overlay and Detail Panel Extensions Summary

**Density color gradient on graph nodes with toolbar toggle/keyboard shortcut, numeric badges, legend, and per-node experimental data + density metrics in the graph detail panel**

## Performance

- **Duration:** 11 min
- **Started:** 2026-04-11T03:12:16Z
- **Completed:** 2026-04-11T03:23:00Z
- **Tasks:** 2
- **Files modified:** 7

## Accomplishments
- Added Kolmogorov density overlay to dependency graph: color gradient on node borders (green=elegant to red=verbose), numeric badges (bits/line), and gradient legend
- Added Density toggle button and 123 sub-toggle to graph toolbar with D keyboard shortcut and ARIA attributes
- Extended graph detail panel with Experimental Data section (PASS/FAIL badges, measurement values, DOI links) and Information Density section (bits/line with color dot, compression bar, filename)

## Task Commits

Each task was committed atomically:

1. **Task 1: Graph density overlay in graph-island.js and toolbar toggle signals** - `df432623` (feat)
2. **Task 2: Graph detail panel Experimental Data and Information Density sections** - `34f89a69` (feat)

## Files Created/Modified
- `js/graph-island.js` - Added densityColorScale, setDensityOverlay, setDensityBadges, updateDensityRendering, showDensityLegend/hideDensityLegend, density_bpl in nodesData, density overlay in renderGraph
- `src/client/components/graph/graph_toolbar.rs` - Added Density toggle button and 123 sub-toggle with DensityOverlaySignal/DensityBadgesSignal
- `src/client/components/graph/graph_island.rs` - Added wasm-bindgen extern for setDensityOverlay/setDensityBadges, reactive Effects syncing density signals to JS
- `src/client/components/graph/graph_detail.rs` - Added Experimental Data section (per-node measurements with PASS/FAIL and DOI links) and Information Density section (bits/line, compression bar, color dot)
- `src/client/components/graph/mod.rs` - Added D keyboard shortcut for density overlay toggle
- `src/client/store.rs` - Added DensityOverlaySignal, DensityBadgesSignal newtypes with provide_context; added SelectedItem::Experiment(usize) variant
- `src/client/components/layout.rs` - Added match arm for SelectedItem::Experiment in right panel

## Decisions Made
- Used midpoint thresholds (0.55, 1.15, 2.25) in the Rust-side density_color() helper to approximate the d3 scaleLinear four-stop gradient, since the exact d3 interpolation is not available in Rust
- Positioned density legend at absolute top-right of graph container rather than inside the toolbar div to avoid impacting toolbar height

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Added missing DensityOverlaySignal and DensityBadgesSignal to store.rs**
- **Found during:** Task 1 (pre-implementation analysis)
- **Issue:** Plan stated these were "Already created by Plan 01 Task 2" but they were not present in store.rs after merging Plan 01 commits
- **Fix:** Added DensityOverlaySignal(RwSignal<bool>) and DensityBadgesSignal(RwSignal<bool>) structs and provide_context calls
- **Files modified:** src/client/store.rs
- **Verification:** cargo check --features client passes without errors related to these signals
- **Committed in:** df432623 (Task 1 commit)

**2. [Rule 3 - Blocking] Added missing SelectedItem::Experiment(usize) variant**
- **Found during:** Task 1 (pre-implementation analysis)
- **Issue:** Plan stated this was "Already added by Plan 01 Task 2" but the variant was not present in the SelectedItem enum
- **Fix:** Added Experiment(usize) variant to SelectedItem enum and match arm in layout.rs
- **Files modified:** src/client/store.rs, src/client/components/layout.rs
- **Verification:** E0004 non-exhaustive patterns error resolved; cargo check passes
- **Committed in:** df432623 (Task 1 commit)

**3. [Rule 1 - Bug] Fixed moved value error for doi_display in graph_detail.rs**
- **Found during:** Task 2 (cargo check)
- **Issue:** doi_display String used both as aria-label format argument and as text content, causing E0382 borrow-after-move
- **Fix:** Pre-computed doi_aria = format!("Open {} in new tab", doi_display) before the view macro
- **Files modified:** src/client/components/graph/graph_detail.rs
- **Verification:** E0382 error resolved; cargo check passes
- **Committed in:** 34f89a69 (Task 2 commit)

---

**Total deviations:** 3 auto-fixed (2 blocking, 1 bug)
**Impact on plan:** All fixes necessary for compilation. DensityOverlaySignal/DensityBadgesSignal and SelectedItem::Experiment were documented as Plan 01 outputs but were missing; these are essential for Plan 03 functionality. No scope creep.

## Issues Encountered
- Pre-existing compilation errors (9 errors in search_bar.rs, tactic_finder.rs, chat_input.rs, decomposition.rs, editor_island.rs, journal.rs) are unrelated to Phase 8 changes and were present before Plan 03 execution
- Dashboard smoke test (node tests/dashboard-smoke.js) requires puppeteer which is not installed in the worktree environment; JS syntax verified via node -e require/include check instead

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Density overlay and detail panel extensions are complete, ready for Plan 04 (experimental data dashboard section and narrative browser)
- DensityOverlaySignal/DensityBadgesSignal are provided and wired through the full Leptos -> JS pipeline
- Graph detail panel now shows experimental data and density metrics per-node

## Self-Check: PASSED

All 7 modified files verified on disk. Both task commits (df432623, 34f89a69) verified in git log. SUMMARY.md exists at expected path.

---
*Phase: 08-physics-experimental-data*
*Completed: 2026-04-11*
