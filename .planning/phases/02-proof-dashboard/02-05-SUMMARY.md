---
phase: 02-proof-dashboard
plan: 05
subsystem: ui
tags: [leptos, ansi-to-html, websocket, terminal, build-streaming, tokio-process]

# Dependency graph
requires:
  - phase: 02-01
    provides: WebSocket protocol with tagged WsMessage enum, build_lines and build_status signals in store
provides:
  - "Server-side lake build execution and streaming via WebSocket BuildLine messages"
  - "BuildTerminal component with ANSI color rendering in bottom panel"
  - "Build error location parsing for Phase 5 editor navigation (D-12)"
  - "Build status badge with error/warning counts (D-13)"
  - "POST /api/build endpoint to trigger builds"
affects: [05-lean-editor, 06-agent-integration]

# Tech tracking
tech-stack:
  added: [ansi-to-html, tokio::process]
  patterns: [shared-data-types-across-features, background-task-spawn-for-long-running-ops, trusted-innerHTML-for-local-process-output]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/server/build.rs
    - dashboard/.planning/physproof-studio/src/client/components/dashboard/terminal.rs
  modified:
    - dashboard/.planning/physproof-studio/src/server/mod.rs
    - dashboard/.planning/physproof-studio/src/server/ws.rs
    - dashboard/.planning/physproof-studio/src/server/api.rs
    - dashboard/.planning/physproof-studio/src/main.rs
    - dashboard/.planning/physproof-studio/src/client/components/dashboard/mod.rs
    - dashboard/.planning/physproof-studio/src/client/components/layout.rs
    - dashboard/.planning/physproof-studio/src/data/mod.rs

key-decisions:
  - "Moved BuildErrorLocation to shared data module for server+client access"
  - "Used existing broadcast helper functions in ws.rs instead of direct broadcaster.broadcast() calls"

patterns-established:
  - "Shared data types in data/mod.rs when both server and client need the same struct"
  - "Background task spawn for long-running operations (tokio::spawn for lake build)"
  - "Trusted innerHTML pattern for local process output with ansi-to-html conversion"

requirements-completed: [PROOF-02]

# Metrics
duration: 5min
completed: 2026-04-08
---

# Phase 02 Plan 05: Build Terminal & Streaming Summary

**Server-side lake build execution streaming via WebSocket with ANSI terminal rendering in the bottom panel, clickable error locations, and build status badge**

## Performance

- **Duration:** 5 min
- **Started:** 2026-04-08T04:00:34Z
- **Completed:** 2026-04-08T04:05:57Z
- **Tasks:** 2
- **Files modified:** 9

## Accomplishments
- Server-side build pipeline: `run_lake_build` spawns lake build, streams stderr/stdout lines via WsMessage::BuildLine, parses error locations with regex, reports final status
- BuildTerminal component: ANSI-to-HTML rendering, auto-scroll via sentinel div + Effect, clickable error/warning lines storing BuildErrorLocation, build status badge (D-13)
- POST /api/build endpoint triggers builds as background tasks with immediate HTTP response
- Shared BuildErrorLocation type in data module enables both server parsing and client click handling

## Task Commits

Each task was committed atomically:

1. **Task 1: Create server-side build execution and streaming pipeline** - `d08b8324` (feat)
2. **Task 2: Create BuildTerminal component and wire into bottom panel** - `02cb6ad7` (feat)

## Files Created/Modified
- `src/server/build.rs` - Lake build execution, stderr/stdout streaming, error location parsing
- `src/client/components/dashboard/terminal.rs` - BuildTerminal component with ANSI rendering, auto-scroll, clickable errors, status badge
- `src/server/mod.rs` - Added `pub mod build` declaration
- `src/server/ws.rs` - Made `broadcast` method pub for build.rs access
- `src/server/api.rs` - Added `project_dir` to AppState, POST /api/build endpoint
- `src/main.rs` - Passes project_dir to AppState constructor
- `src/client/components/dashboard/mod.rs` - Added `pub mod terminal` declaration
- `src/client/components/layout.rs` - Replaced BottomPanelContent placeholder with BuildTerminal
- `src/data/mod.rs` - Added shared BuildErrorLocation struct

## Decisions Made
- **Shared BuildErrorLocation in data module:** The plan placed BuildErrorLocation in server/build.rs, but since the client terminal.rs also needs it and the server module is behind `#[cfg(feature = "server")]`, moved the struct to the shared `data` module. This follows the established pattern of shared data types accessible to both features.
- **Used existing ws.rs broadcast helpers:** Instead of calling `broadcaster.broadcast()` directly with manual JSON serialization, used the existing `broadcast_build_line` and `broadcast_build_status` helper functions from ws.rs. Cleaner and follows existing patterns.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Moved BuildErrorLocation to shared data module**
- **Found during:** Task 2 (BuildTerminal component)
- **Issue:** Plan placed BuildErrorLocation in server/build.rs, but client terminal.rs needs it too. Server module is gated by `#[cfg(feature = "server")]` and unavailable to the WASM client build.
- **Fix:** Moved the struct definition to `src/data/mod.rs` (shared, ungated module). Updated both server/build.rs and client terminal.rs to import from there.
- **Files modified:** src/data/mod.rs, src/server/build.rs, src/client/components/dashboard/terminal.rs
- **Verification:** Both `cargo check --features server` and `cargo check --features client --target wasm32-unknown-unknown` pass
- **Committed in:** 02cb6ad7 (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Essential fix -- without it, WASM client would not compile. No scope creep.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Build terminal is fully wired: server streams, client renders
- BuildErrorLocation navigation targets stored on click -- ready for Phase 5 editor integration
- Phase 06 (integration testing) can verify the full build streaming pipeline

## Self-Check: PASSED

- [x] server/build.rs exists
- [x] terminal.rs exists
- [x] 02-05-SUMMARY.md exists
- [x] Commit d08b8324 exists
- [x] Commit 02cb6ad7 exists

---
*Phase: 02-proof-dashboard*
*Completed: 2026-04-08*
