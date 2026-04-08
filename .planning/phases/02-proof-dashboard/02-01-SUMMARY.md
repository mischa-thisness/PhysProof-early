---
phase: 02-proof-dashboard
plan: 01
subsystem: data-layer
tags: [websocket, leptos, serde, signals, rust, wasm]

# Dependency graph
requires:
  - phase: 01-foundation-data-layer
    provides: "Phase 1 store signals, WebSocket broadcaster, DB parsers, Leptos SPA shell"
provides:
  - "Full DB signals (SorryDb, ContagionDb, AuditDb, ProofMetrics) in Leptos context"
  - "Tagged WsMessage protocol (data_update, build_line, build_status) on server and client"
  - "SelectedItem and BuildStatus types for Phase 2 UI state"
  - "Dashboard component module stub for Phase 2 UI plans"
affects: [02-proof-dashboard, 04-build-terminal, 05-lean-editor]

# Tech tracking
tech-stack:
  added: [ansi-to-html]
  patterns: [tagged-enum-protocol, shared-apply-data-update, ring-buffer-signal]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/client/components/dashboard/mod.rs
  modified:
    - dashboard/.planning/physproof-studio/src/client/store.rs
    - dashboard/.planning/physproof-studio/src/server/ws.rs
    - dashboard/.planning/physproof-studio/src/client/ws_client.rs
    - dashboard/.planning/physproof-studio/src/client/components/mod.rs
    - dashboard/.planning/physproof-studio/Cargo.toml

key-decisions:
  - "Used serde internally tagged enum for WsMessage protocol extensibility"
  - "Kept legacy SorryStats/ContagionStats signals for status bar backward compatibility"
  - "Added ansi-to-html in Plan 01 to avoid Cargo.toml conflicts with parallel Wave 2 plans"
  - "Extracted apply_data_update helper to share between WebSocket and REST paths"

patterns-established:
  - "Tagged enum protocol: server/client WsMessage enums mirror each other with serde(tag = type)"
  - "Ring buffer signal: build_lines_signal capped at 5000 entries with drain-from-front"
  - "Dual signal update: full DB signals for new components, legacy stats signals for backward compat"

requirements-completed: [PROOF-01, PROOF-02, PROOF-03]

# Metrics
duration: 5min
completed: 2026-04-08
---

# Phase 2 Plan 01: Data Pipeline Extension Summary

**Tagged WsMessage protocol with full DB signals (SorryDb, ContagionDb, AuditDb, ProofMetrics) for Leptos dashboard components**

## Performance

- **Duration:** 5 min
- **Started:** 2026-04-08T03:30:24Z
- **Completed:** 2026-04-08T03:35:44Z
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments
- Extended Leptos store with full DB signals alongside legacy stats signals for backward compatibility
- Implemented tagged WsMessage enum (data_update, build_line, build_status) on both server and client
- Build line streaming with 5000-entry ring buffer for DoS protection (T-02-03)
- Dashboard component module stub ready for Phase 2 UI plans

## Task Commits

Each task was committed atomically:

1. **Task 1: Extend store and WebSocket protocol with tagged message envelope** - `13769887` (feat)
2. **Task 2: Update WebSocket client to deserialize tagged messages and populate full DB signals** - `fd6b6a49` (feat)

## Files Created/Modified
- `src/client/store.rs` - Added SelectedItem enum, BuildStatus struct, 7 new signals to provide_app_store
- `src/server/ws.rs` - Added WsMessage tagged enum, updated broadcast_data_update to wrap in DataUpdate, added broadcast_build_line and broadcast_build_status helpers
- `src/client/ws_client.rs` - Replaced minimal message structs with client-side WsMessage enum, updated onmessage to match on variants, extracted apply_data_update helper, updated fetch_initial_data
- `src/client/components/mod.rs` - Added pub mod dashboard declaration
- `src/client/components/dashboard/mod.rs` - Created module stub for Phase 2 UI components
- `Cargo.toml` - Added ansi-to-html optional dependency for client feature

## Decisions Made
- Used serde internally tagged enum (`#[serde(tag = "type")]`) for WsMessage -- extensible, backwards-compatible, matches RESEARCH.md Pattern 1
- Kept legacy `RwSignal<Option<SorryStats>>` and `RwSignal<Option<ContagionStats>>` signals unchanged for status bar backward compat -- new full DB signals added alongside
- Added `ansi-to-html` dependency in this plan (not Plan 05) to avoid Cargo.toml merge conflicts between parallel Wave 2 plans
- Extracted `apply_data_update()` function to avoid duplicating signal-update logic between WebSocket and REST fetch paths

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Removed unused AuditStats import in ws_client.rs**
- **Found during:** Task 2
- **Issue:** After replacing minimal message structs with full DB types, `AuditStats` was no longer directly imported (accessed via `AuditDb`)
- **Fix:** Removed unused import to eliminate compiler warning
- **Files modified:** ws_client.rs
- **Committed in:** fd6b6a49 (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 bug)
**Impact on plan:** Trivial cleanup. No scope creep.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Full DB data now available in Leptos signals for all Phase 2 UI components
- Tagged WsMessage protocol ready for build terminal streaming (Plan 05)
- Dashboard module stub at `components/dashboard/mod.rs` ready for sorry table (Plan 02), charts (Plan 03), attempt history (Plan 04)
- Server-side `broadcast_build_line` and `broadcast_build_status` helpers ready for build runner integration

---
*Phase: 02-proof-dashboard*
*Completed: 2026-04-08*
