---
phase: 05-lean4-editor-core
plan: 04
subsystem: ui
tags: [leptos, wasm-bindgen, websocket, lsp, rust, signals]

requires:
  - phase: 05-03
    provides: "EditorIsland component with wasm-bindgen extern declarations, WebSocket client with signal wiring"
provides:
  - "Public open_file extern resolving E0603 compile errors in file_tree.rs and file_tabs.rs"
  - "Client-side LspRestarting and LspConnected WsMessage variants matching server ws.rs"
  - "EditorLspStatus signal updates on WebSocket lsp_restarting and lsp_connected messages"
affects: [editor-components, lsp-status-banner, status-bar]

tech-stack:
  added: []
  patterns:
    - "Signal capture in nested closures (onopen + onmessage both capture lsp_status_signal)"
    - "Unit enum variants for payload-less WebSocket messages (LspRestarting, LspConnected)"

key-files:
  created: []
  modified:
    - "dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs"
    - "dashboard/.planning/physproof-studio/src/client/ws_client.rs"

key-decisions:
  - "Set LspStatus::Connected on WebSocket open -- server only accepts WS after Lean4 is ready"
  - "Removed _lsp_status underscore prefix as intentional extraction documentation, not unused variable"

patterns-established:
  - "LSP status signal pipeline: server ws.rs broadcasts -> client ws_client.rs deserializes -> EditorLspStatus signal.set -> LspStatusBanner/status_bar react"

requirements-completed: [EDIT-01, EDIT-02]

duration: 2min
completed: 2026-04-10
---

# Phase 05 Plan 04: Fix open_file Visibility and Wire EditorLspStatus Summary

**Public open_file wasm-bindgen extern fixing 3 E0603 errors, plus LspRestarting/LspConnected WebSocket signal pipeline connecting server LSP watchdog events to client UI**

## Performance

- **Duration:** 2 min
- **Started:** 2026-04-10T03:12:31Z
- **Completed:** 2026-04-10T03:14:05Z
- **Tasks:** 1
- **Files modified:** 2

## Accomplishments
- Fixed private `open_file` wasm-bindgen extern that blocked client WASM compilation (E0603 in file_tree.rs:143, file_tabs.rs:50, file_tabs.rs:67)
- Added `LspRestarting` and `LspConnected` variants to client-side `WsMessage` enum, matching server ws.rs definitions
- Wired `EditorLspStatus` signal updates through WebSocket onopen and onmessage handlers so LspStatusBanner and status bar reflect actual LSP state

## Task Commits

Each task was committed atomically:

1. **Task 1: Fix open_file visibility and wire EditorLspStatus to WebSocket messages** - `fe61524a` (feat)

## Files Created/Modified
- `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs` - Added `pub` to open_file extern, removed underscore from lsp_status variable
- `dashboard/.planning/physproof-studio/src/client/ws_client.rs` - Added EditorLspStatus/LspStatus imports, LspRestarting/LspConnected enum variants, lsp_status_signal extraction and updates in onopen and onmessage handlers

## Decisions Made
- Set `LspStatus::Connected` on WebSocket open since the server only accepts WebSocket connections after the Lean4 process is ready -- this gives immediate correct status on connection
- Removed `_lsp_status` underscore prefix in EditorIsland to document intentional signal extraction; if rustc warns about unused variable, the underscore should be restored (noted in plan as cosmetic change, critical fix is the `pub` on `open_file`)

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Phase 5 gap closure complete: both verified gaps from 05-VERIFICATION.md are resolved
- Client WASM crate should compile without E0603 errors on open_file references
- EditorLspStatus signal now transitions through Connecting -> Connected -> Restarting -> Connected lifecycle
- LspStatusBanner and status bar components will reactively display correct LSP state

## Self-Check: PASSED

All files exist, commit fe61524a verified, all content checks passed.

---
*Phase: 05-lean4-editor-core*
*Completed: 2026-04-10*
