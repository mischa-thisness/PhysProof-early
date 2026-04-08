---
phase: 02-proof-dashboard
plan: 02
subsystem: ui
tags: [leptos, wasm, sortable-table, filter-chips, dashboard, rust]

# Dependency graph
requires:
  - phase: 02-proof-dashboard/01
    provides: "Full DB signals (SorryDb, ContagionDb, AuditDb, ProofMetrics), tagged WsMessage protocol, SelectedItem enum, Dashboard module stub"
provides:
  - "SorryTable: sortable/filterable table of all sorry entries with status/difficulty badges and row selection"
  - "FilterChips: 4 context-signal filter groups (status, difficulty, module, blocker) with toggle chip UI"
  - "SummaryStrip: 4 stat cards (Proved, Open, Ready, Stuck) from SorryDb"
  - "Dashboard root component replacing DashboardPlaceholder in layout"
affects: [02-proof-dashboard, 04-build-terminal, 05-lean-editor]

# Tech tracking
tech-stack:
  added: []
  patterns: [newtype-filter-signals, memo-filtered-sorted, effective-status-derivation]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/client/components/dashboard/summary_strip.rs
    - dashboard/.planning/physproof-studio/src/client/components/dashboard/filter_chips.rs
    - dashboard/.planning/physproof-studio/src/client/components/dashboard/sorry_table.rs
  modified:
    - dashboard/.planning/physproof-studio/src/client/components/dashboard/mod.rs
    - dashboard/.planning/physproof-studio/src/client/components/layout.rs

key-decisions:
  - "Used newtype wrappers (StatusFilter, DifficultyFilter, etc.) for filter context signals to disambiguate by type in Leptos provide_context/expect_context"
  - "Derived effective status (ready/blocked) from SorryEntry metadata rather than relying solely on DB status field"
  - "Used use_context with fallback for filter signals so SorryTable works even if FilterChips is not a parent"
  - "Built hand-rolled table instead of leptos-struct-table to avoid adding a dependency for a straightforward 6-column layout"

patterns-established:
  - "Newtype filter signals: wrap RwSignal<Option<String>> in newtype for type-safe context disambiguation"
  - "Memo-based filtered/sorted: single Memo::new computes indices into original Vec, avoids cloning entries"
  - "Effective status derivation: open + blocked_by -> blocked, open + no blockers -> ready"
  - "Three-state sort cycle: Default -> Ascending -> Descending -> Default per column header click"

requirements-completed: [PROOF-01, PROOF-04]

# Metrics
duration: 4min
completed: 2026-04-08
---

# Phase 2 Plan 02: Sorry Table & Dashboard UI Summary

**Sortable/filterable sorry table with 4 stat cards, filter chip bar, and Dashboard root component replacing DashboardPlaceholder**

## Performance

- **Duration:** 4 min
- **Started:** 2026-04-08T03:39:36Z
- **Completed:** 2026-04-08T03:44:11Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments
- SummaryStrip renders 4 stat cards (Proved, Open, Ready, Stuck) with Display typography and deep space theme
- FilterChips provides 4 filter signal groups (status, difficulty, module, blocker) with dynamic module/blocker derivation from SorryDb
- SorryTable renders full sorry database with sort-by-any-column, status/difficulty badges, row selection via SelectedItem, and ARIA roles
- Dashboard tab now renders the real dashboard instead of DashboardPlaceholder

## Task Commits

Each task was committed atomically:

1. **Task 1: Create SummaryStrip, FilterChips, and SorryTable components** - `0f651895` (feat)
2. **Task 2: Create Dashboard root component and wire into layout** - `f8896c86` (feat)

## Files Created/Modified
- `src/client/components/dashboard/summary_strip.rs` - 4 stat cards component reading SorryDb, with empty state
- `src/client/components/dashboard/filter_chips.rs` - Filter chip bar with newtype context signals, dynamic module/blocker derivation
- `src/client/components/dashboard/sorry_table.rs` - Sortable table with SortColumn/SortDirection enums, Memo-based filtering, status/difficulty badges, row selection
- `src/client/components/dashboard/mod.rs` - Dashboard root component composing SummaryStrip + FilterChips + SorryTable
- `src/client/components/layout.rs` - TabId::Dashboard now renders Dashboard, added import

## Decisions Made
- Used newtype wrappers for filter context signals -- Leptos provide_context/expect_context uses TypeId, so bare RwSignal<Option<String>> would collide across the 4 filter dimensions
- Derived "ready" and "blocked" statuses from SorryEntry metadata (blocked_by field) rather than relying solely on the DB status field which only has "done", "open", "stuck"
- Used use_context with unwrap_or fallback for filter signals so SorryTable degrades gracefully if rendered outside FilterChips context
- Hand-built table instead of leptos-struct-table dependency -- 6 primary columns with simple sort/filter is straightforward, avoids adding another crate

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Sorry table complete and wired into Dashboard tab
- Filter signals established as context pattern for any future filter extensions
- SelectedItem signal populated on row click, ready for attempt history panel (Plan 04) to consume
- Dashboard layout has room for contagion panel (C-03), audit panel (C-04), and progress sparkline (C-05) in Plans 03-04

---
*Phase: 02-proof-dashboard*
*Completed: 2026-04-08*
