---
phase: 01-foundation-data-layer
plan: 03
subsystem: ui
tags: [leptos, rust, wasm, tailwind, spa, reactive, panels, tabs]

# Dependency graph
requires:
  - "01-01: Cargo.toml with client feature, tailwind.css theme, index.html"
  - "01-02: SorryStats, ContagionStats data types for reactive display"
provides:
  - "IDE-style resizable panel layout with drag dividers"
  - "Tabbed workspace switcher (Dashboard/Graph/Editor/Agent) with keyboard nav"
  - "Reactive store with fine-grained signals for UI state and parsed data"
  - "Placeholder pages displaying live sorry/contagion stats"
  - "Status bar with connection indicator and parse progress"
  - "Sidebar with title, project path, and file tree placeholder"
  - "Theme constants for panel dimensions and responsive breakpoints"
affects: [01-04, 02-server-integration, 03-dependency-graph, 05-editor]

# Tech tracking
tech-stack:
  added: [web-sys-mouse-events, leptos-signals-context]
  patterns: [signal-per-concern-context, signal-driven-tab-nav, drag-divider-resize, panel-focus-tracking]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/client/store.rs
    - dashboard/.planning/physproof-studio/src/client/theme.rs
    - dashboard/.planning/physproof-studio/src/client/components/layout.rs
    - dashboard/.planning/physproof-studio/src/client/components/tabs.rs
    - dashboard/.planning/physproof-studio/src/client/components/sidebar.rs
    - dashboard/.planning/physproof-studio/src/client/components/status_bar.rs
    - dashboard/.planning/physproof-studio/src/client/components/placeholder.rs
    - dashboard/.planning/physproof-studio/src/client/components/mod.rs
  modified:
    - dashboard/.planning/physproof-studio/src/client/mod.rs
    - dashboard/.planning/physproof-studio/src/app.rs

key-decisions:
  - "Individual RwSignals via provide_context instead of monolithic store struct (per RESEARCH.md anti-pattern guidance)"
  - "Signal-driven tab switching instead of leptos_router (per D-05: no URL routing)"
  - "FocusedPanel enum for panel focus tracking with bright/dim border distinction"
  - "Collapsed panels show 24px restore handles instead of being completely invisible"

patterns-established:
  - "Signal-per-concern: each piece of state (TabId, PanelState, ConnectionStatus, etc.) is a separate RwSignal provided via context"
  - "Component reads context signals with expect_context -- no prop drilling for global state"
  - "Drag divider pattern: mousedown on divider -> mousemove on parent -> mouseup on parent with min/max clamping"
  - "IntoAny for conditional rendering: match arms return .into_any() for type unification"

requirements-completed: [INFRA-03]

# Metrics
duration: 5min
completed: 2026-04-08
---

# Phase 1 Plan 03: Leptos SPA Shell Summary

**IDE-style resizable panel layout with tabbed workspace, drag dividers, reactive store, dark observatory theme, and placeholder pages displaying live sorry/contagion stats**

## Performance

- **Duration:** 5 min
- **Started:** 2026-04-08T01:36:20Z
- **Completed:** 2026-04-08T01:41:57Z
- **Tasks:** 2
- **Files modified:** 10

## Accomplishments
- Full IDE-style panel layout: sidebar (220px), main (flex:1), right (280px), bottom (180px) with tab bar (36px) and status bar (24px)
- Drag dividers between all panel pairs with min/max clamping, hover accent-cyan transition, and user-select prevention during drag
- Tabbed workspace switching between Dashboard/Graph/Editor/Agent via signals (no URL routing per D-05) with full keyboard navigation (ArrowLeft/Right, Enter/Space)
- Dashboard split view (60/40) with live sorry stats and contagion stats from parsed DB signals, plus empty state when no data available
- Status bar with 3-state connection indicator (green connected, pulsing reconnecting, red disconnected), files parsed count, and timestamp
- Sidebar with "PhysProof Studio" display title, project path, and file tree placeholder
- Reactive store using individual RwSignals for fine-grained reactivity (per RESEARCH.md anti-pattern: no monolithic RwSignal)

## Task Commits

Each task was committed atomically:

1. **Task 1: Create reactive store and tabbed workspace with panel layout skeleton** - `568c195b` (feat)
2. **Task 2: Create placeholder pages with live data display, sidebar, status bar, and bottom panel** - `4880f350` (feat)

## Files Created/Modified
- `src/client/mod.rs` - Module declarations for store, theme, components
- `src/client/store.rs` - Reactive store: TabId enum, PanelState struct, ConnectionStatus, FocusedPanel, provide_app_store()
- `src/client/theme.rs` - Constants for panel dimensions (defaults, min/max) and responsive breakpoints
- `src/client/components/mod.rs` - Component module declarations
- `src/client/components/layout.rs` - IDE-style panel layout with drag dividers, focus tracking, preset support
- `src/client/components/tabs.rs` - Tab bar with 4 tabs, keyboard navigation, ARIA roles
- `src/client/components/placeholder.rs` - 4 placeholder pages: Dashboard (split with live stats), Graph, Editor, Agent
- `src/client/components/sidebar.rs` - Title, project path, divider, file tree placeholder
- `src/client/components/status_bar.rs` - Connection dot, label, files parsed count, timestamp
- `src/app.rs` - Rewritten to provide store and mount Layout as root

## Decisions Made
- Used individual `RwSignal`s via `provide_context` instead of a monolithic store struct, per RESEARCH.md anti-pattern guidance. Each signal (TabId, PanelState, ConnectionStatus, etc.) updates independently for fine-grained reactivity.
- Tab switching is purely signal-driven (no `leptos_router` routes) per D-05. The `leptos_router` dependency exists in Cargo.toml for future use but is not imported.
- Added `FocusedPanel` enum (not in plan) to implement UI-SPEC's panel focus tracking (bright border on focused panel, dim on others). Required for acceptance criteria.
- Collapsed panels render a 24px restore handle (click to expand) instead of vanishing completely, improving discoverability.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing Critical] Added FocusedPanel tracking for panel focus border distinction**
- **Found during:** Task 1 (layout implementation)
- **Issue:** UI-SPEC requires focused panel to have `border-bright` border and unfocused panels to have `border-dim`. Plan did not include a FocusedPanel signal.
- **Fix:** Added `FocusedPanel` enum to store.rs, provided as context signal, used in layout.rs for dynamic border classes.
- **Files modified:** src/client/store.rs, src/client/components/layout.rs
- **Verification:** cargo check passes, border classes change based on focus state
- **Committed in:** 568c195b (Task 1 commit)

---

**Total deviations:** 1 auto-fixed (1 missing critical functionality)
**Impact on plan:** Auto-fix adds UI-SPEC-required functionality. No scope creep.

## Issues Encountered
None.

## Known Stubs
- Sidebar project path is hardcoded as "/repo" (per plan: "hardcoded as '/repo' for Phase 1")
- File tree placeholder text "File tree will appear here" -- populated in Phase 2+
- Right panel "Select an item to view details" -- populated when graph/editor selection is wired
- Bottom panel empty terminal area -- populated when terminal integration is added
- Data signals initialized as None/0/empty -- populated by Plan 04 (WebSocket wiring)

All stubs are intentional Phase 1 placeholders documented in UI-SPEC. None prevent this plan's goal (navigable SPA shell with working panels) from being achieved.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- SPA shell is complete and compiles for wasm32-unknown-unknown target
- All reactive signals are in place for Plan 04 to wire WebSocket data updates
- Panel layout accepts any content components -- Graph (Phase 3), Editor (Phase 5), Agent (Phase 7) can replace placeholders
- Store pattern (provide_context + expect_context) established for all future state additions

## Self-Check: PASSED

All 11 created/modified files verified present on disk. Both commits (568c195b, 4880f350) verified in git log. `cargo check --features client --target wasm32-unknown-unknown` exits 0.

---
*Phase: 01-foundation-data-layer*
*Completed: 2026-04-08*
