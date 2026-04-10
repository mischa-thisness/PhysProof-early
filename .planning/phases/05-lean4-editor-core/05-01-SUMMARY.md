---
phase: 05-lean4-editor-core
plan: 01
subsystem: server
tags: [axum, websocket, lsp, lean4, tokio, process-management]

# Dependency graph
requires:
  - phase: 01-foundation-data-layer
    provides: Axum server, AppState, WsBroadcaster, WebSocket handler pattern
provides:
  - Lean4 LSP process lifecycle management (spawn, shutdown, restart, memory watchdog)
  - WebSocket-to-stdio LSP proxy endpoint at /ws/lsp
  - URI transformation between client virtual paths and server filesystem paths
  - LspRestarting and LspConnected WebSocket message variants
affects: [05-lean4-editor-core, editor-client, monaco-integration]

# Tech tracking
tech-stack:
  added: []
  patterns: [channel-based WebSocket forwarding, LSP Content-Length framing, /proc RSS monitoring]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/server/lean_process.rs
    - dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs
  modified:
    - dashboard/.planning/physproof-studio/src/server/ws.rs
    - dashboard/.planning/physproof-studio/src/server/mod.rs
    - dashboard/.planning/physproof-studio/src/main.rs

key-decisions:
  - "Channel-based WebSocket forwarding instead of futures::SplitStream to avoid adding futures crate dependency"
  - "Keep Lean4 process alive when ref_count reaches 0 (respawn cost >> idle memory cost)"

patterns-established:
  - "LSP proxy pattern: channel + tokio::select! for bidirectional WebSocket-to-stdio bridge"
  - "URI transformation: recursive JSON walk replacing prefixes on uri/rootUri/rootPath/documentUri fields"

requirements-completed: [EDIT-01, EDIT-02, EDIT-03]

# Metrics
duration: 6min
completed: 2026-04-10
---

# Phase 05 Plan 01: LSP Proxy Infrastructure Summary

**Axum WebSocket-to-stdio LSP proxy with Lean4 process lifecycle management, 8GB memory watchdog, and bidirectional URI transformation**

## Performance

- **Duration:** 6 min
- **Started:** 2026-04-10T00:00:29Z
- **Completed:** 2026-04-10T00:06:42Z
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments
- Lean4 process lifecycle manager with spawn, shutdown, restart, and /proc-based RSS memory watchdog (8GB threshold, 30s interval)
- WebSocket LSP proxy endpoint (/ws/lsp) bridging browser Monaco editor to Lean4 LSP stdin/stdout with Content-Length framing
- Bidirectional URI transformation stripping server filesystem paths from client-bound messages (T-05-03 information disclosure mitigation)
- JSON-RPC validation before forwarding to Lean4 stdin (T-05-01 tampering mitigation)
- 10MB WebSocket message size limit (T-05-02 DoS protection)

## Task Commits

Each task was committed atomically:

1. **Task 1: Create Lean4 process lifecycle manager with memory watchdog** - `5f7f78ca` (feat)
2. **Task 2: Create WebSocket LSP proxy endpoint with URI transformation and JSON-RPC framing** - `49e19f67` (feat)

## Files Created/Modified
- `dashboard/.planning/physproof-studio/src/server/lean_process.rs` - Lean4 process lifecycle: LeanProcess struct, get_or_spawn_lean_process, memory_watchdog, get_process_rss, shutdown_process
- `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs` - WebSocket LSP proxy: lsp_ws_handler, handle_lsp_connection, read_lsp_message, transform_uris_to_server/to_client, 5 unit tests
- `dashboard/.planning/physproof-studio/src/server/ws.rs` - Added LspRestarting and LspConnected variants to WsMessage enum
- `dashboard/.planning/physproof-studio/src/server/mod.rs` - Registered lean_process and lsp_proxy modules
- `dashboard/.planning/physproof-studio/src/main.rs` - Added /ws/lsp route to Axum router

## Decisions Made
- Used channel-based forwarding (tokio::sync::mpsc) instead of futures::SplitStream to avoid adding a `futures` crate dependency -- matches the existing ws.rs pattern
- Keep Lean4 process alive when ref_count reaches 0 since respawning is expensive (lakefile.toml evaluation, .olean loading)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Avoided futures crate dependency for WebSocket splitting**
- **Found during:** Task 2 (LSP proxy implementation)
- **Issue:** Plan specified `socket.split()` which requires `futures::StreamExt` and `futures::SinkExt`, but the project does not have `futures` or `futures-util` as a server dependency
- **Fix:** Restructured to use channel-based forwarding with `tokio::sync::mpsc` and `tokio::select!`, matching the existing `ws.rs` pattern
- **Files modified:** dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs
- **Verification:** `cargo check --features server` passes with zero warnings
- **Committed in:** 49e19f67

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Architecture is equivalent -- bidirectional forwarding works the same way. No scope creep.

## Issues Encountered
None beyond the deviation documented above.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- LSP proxy infrastructure complete and compilable
- Ready for Plan 02 (Monaco editor client integration) and Plan 03 (InfoView + file tree)
- Client-side Monaco needs to connect to /ws/lsp and use the virtual URI scheme (file:///project/...)

## Self-Check: PASSED

All files exist, all commits verified.

---
*Phase: 05-lean4-editor-core*
*Completed: 2026-04-10*
