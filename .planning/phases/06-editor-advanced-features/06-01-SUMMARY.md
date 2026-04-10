---
phase: 06-editor-advanced-features
plan: 01
subsystem: ui
tags: [lean4, monaco, tactic-search, leptos, wasm-bindgen, lsp]

# Dependency graph
requires:
  - phase: 05-lean4-editor-core
    provides: Monaco editor island, wasm-bindgen bridge, editor signal store, sidebar FileTree
provides:
  - JS bridge functions for tactic discovery (runTacticSearch, cancelTacticSearch, previewTacticSuggestion, applyTacticSuggestion)
  - TacticSuggestion type and 5 tactic signal wrappers in store.rs
  - TacticFinder Leptos sidebar component with preview-then-insert UX
  - Auto-save pause during tactic search
affects: [06-02, 06-03]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Tactic discovery via file-edit mechanism: insert tactic text, listen for Try This markers, parse suggestions"
    - "Preview via temporary-apply-capture-undo: apply suggestion, capture diagnostics, restore original content"
    - "Auto-save pause flag to prevent saving temporary tactic text"

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/client/components/editor/tactic_finder.rs
  modified:
    - dashboard/.planning/physproof-studio/js/editor-island.js
    - dashboard/.planning/physproof-studio/src/client/store.rs
    - dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs
    - dashboard/.planning/physproof-studio/src/client/components/editor/mod.rs
    - dashboard/.planning/physproof-studio/src/client/components/sidebar.rs

key-decisions:
  - "Manual JSON parsing in tactic_finder.rs to avoid serde dependency in WASM client"
  - "30-second timeout for tactic search with 5-second error-only bail-out"
  - "Preview captures diagnostics at suggestion line rather than full goal state text (InfoView shows full state during 300ms preview window)"

patterns-established:
  - "Collapsible sidebar section pattern: button header with aria-expanded, Show for content, local RwSignal<bool> for collapse state"
  - "Tactic search button state machine: default, hover, active (search running), disabled (different search running)"
  - "JS bridge async pattern: insert text, listen for markers, resolve Promise with JSON results"

requirements-completed: [EDIT-04]

# Metrics
duration: 10min
completed: 2026-04-10
---

# Phase 6 Plan 01: Tactic Discovery Summary

**Tactic discovery (exact?, apply?, rw?) with JS bridge, Leptos TacticFinder sidebar component, and goal-state preview via temporary-apply-capture-undo**

## Performance

- **Duration:** 10 min
- **Started:** 2026-04-10T19:57:37Z
- **Completed:** 2026-04-10T20:07:37Z
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments
- JS bridge with 4 tactic search functions: runTacticSearch (with 30s timeout, tactic whitelist, Try This marker parsing), cancelTacticSearch (full cleanup), previewTacticSuggestion (temporary-apply-capture-undo per D-02), applyTacticSuggestion (replace tactic with suggestion)
- Auto-save paused during tactic search to prevent saving temporary tactic text (RESEARCH Pitfall 1)
- TacticSuggestion type and 5 newtype signal wrappers (TacticSearchResults, TacticSearchLoading, TacticSearchActive, TacticPreviewIndex, TacticPreviewGoalState) provided in app store
- TacticFinder Leptos component with collapsible section, three tactic buttons with active/disabled states, results listbox, goal-state preview with success/error/loading styling, Apply/Discard Tactic actions, Stop Search, empty state, LSP disconnected state

## Task Commits

Each task was committed atomically:

1. **Task 1: Add tactic search JS bridge functions and Rust store types** - `0755900c` (feat)
2. **Task 2: Create TacticFinder sidebar component with goal-state preview and wire into sidebar** - `6660db3a` (feat)

## Files Created/Modified
- `dashboard/.planning/physproof-studio/js/editor-island.js` - Added 4 tactic search exports, auto-save pause flag, module-level tactic state
- `dashboard/.planning/physproof-studio/src/client/store.rs` - Added TacticSuggestion type and 5 signal wrappers with provide_context
- `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs` - Added 4 wasm-bindgen extern declarations for tactic search
- `dashboard/.planning/physproof-studio/src/client/components/editor/tactic_finder.rs` - New TacticFinder component (289 lines)
- `dashboard/.planning/physproof-studio/src/client/components/editor/mod.rs` - Registered tactic_finder module and re-export
- `dashboard/.planning/physproof-studio/src/client/components/sidebar.rs` - Wired TacticFinder below FileTree, changed overflow-hidden to overflow-y-auto

## Decisions Made
- Manual JSON parsing in tactic_finder.rs instead of adding serde_json dependency -- keeps WASM binary small, JSON format is simple and stable
- 5-second secondary timeout for error-only diagnostics (no suggestions) to bail early when tactic produces only errors
- Preview function uses model.setValue for content restore rather than undo stack -- more reliable for transient preview cycle

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Worktree directory not properly set up -- git operating on main repo**
- **Found during:** Task 1 (after initial commit attempt)
- **Issue:** The worktree directory had no .git file and git commands operated on the main repository. Files referenced in the plan existed only in the main repo path, not the worktree path.
- **Fix:** Created a proper feature branch from the correct base commit (33f0bd9a) and worked with files at their actual paths in the main repo.
- **Files modified:** None (infrastructure fix)
- **Verification:** All subsequent commits landed on the correct branch
- **Committed in:** Branch creation, no separate commit

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Infrastructure fix only. All planned functionality delivered as specified.

## Issues Encountered
- Worktree directory was not a proper git worktree (no .git file). Resolved by creating a dedicated branch from the correct base commit and working in the main repo directory.

## User Setup Required
None - no external service configuration required.

## Known Stubs
None - all components are fully wired. Tactic search requires a live Lean4 LSP connection to produce real results, but all UI states (loading, results, empty, error, preview) are fully implemented.

## Next Phase Readiness
- TacticFinder component and JS bridge ready for integration testing with live Lean4 LSP
- Signal store extended with tactic types -- 06-02 (Statement Verifier) can follow same pattern
- Sidebar section pattern established for 06-02 to reuse

## Self-Check: PASSED

All 7 created/modified files verified present on disk. Both task commits (0755900c, 6660db3a) verified in git history.

---
*Phase: 06-editor-advanced-features*
*Completed: 2026-04-10*
