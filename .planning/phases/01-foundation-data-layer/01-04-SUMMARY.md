---
phase: 01-foundation-data-layer
plan: 04
subsystem: infra
tags: [axum, websocket, notify, file-watcher, rest-api, leptos, wasm, reactive-signals]

# Dependency graph
requires:
  - "01-01: Axum server entry point with health check and static file serving"
  - "01-02: Data types (SorryDb, ContagionDb, AuditDb, ProofMetrics) and parsers"
  - "01-03: Reactive store signals (RwSignal<Option<SorryStats>>, ConnectionStatus, etc.)"
provides:
  - "REST API: GET /api/data returns all parsed DB data, GET /api/health with uptime"
  - "File watcher: detects changes to .sorry-db, .contagion-db, .audit-db, .proof-metrics-db within 200ms debounce"
  - "File watcher: detects .lean file changes (create/modify/delete) for future DB regeneration"
  - "WebSocket broadcaster: pushes data updates to all connected browser clients"
  - "Update loop: re-parses changed DB files and broadcasts via WebSocket with rate limiting"
  - "Browser WebSocket client: receives updates, parses JSON, updates Leptos RwSignals"
  - "Auto-reconnect with exponential backoff (1s to 30s max)"
  - "Initial data fetch via REST /api/data on app startup"
affects: [02-server-integration, 03-dependency-graph, 05-editor, 07-agent]

# Tech tracking
tech-stack:
  added: [notify-8.2, notify-debouncer-full-0.7, env_logger-0.11, wasm-bindgen-futures-0.4, js-sys-0.3, axum-ws]
  patterns: [file-watcher-to-mpsc-channel, ws-broadcaster-with-onceLock, debounced-event-classification, exponential-backoff-reconnect, rest-fetch-then-websocket]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/server/api.rs
    - dashboard/.planning/physproof-studio/src/server/watcher.rs
    - dashboard/.planning/physproof-studio/src/server/ws.rs
    - dashboard/.planning/physproof-studio/src/client/ws_client.rs
    - dashboard/.planning/physproof-studio/tests/watcher_test.rs
  modified:
    - dashboard/.planning/physproof-studio/src/server/mod.rs
    - dashboard/.planning/physproof-studio/src/main.rs
    - dashboard/.planning/physproof-studio/src/client/mod.rs
    - dashboard/.planning/physproof-studio/src/app.rs
    - dashboard/.planning/physproof-studio/Cargo.toml
    - dashboard/.planning/physproof-studio/src/data/sorry_db.rs
    - dashboard/.planning/physproof-studio/src/data/contagion_db.rs
    - dashboard/.planning/physproof-studio/src/data/audit_db.rs
    - dashboard/.planning/physproof-studio/src/data/proof_metrics_db.rs

key-decisions:
  - "Used notify 8.2 (not 9.0.0-rc.2) to match notify-debouncer-full 0.7 dependency -- avoids duplicate crate version conflict"
  - "Global WsBroadcaster via OnceLock instead of passing through Axum state -- needed because ws_handler and update loop are separate async tasks"
  - "Manual WebSocket client via web-sys (not leptos_server_signal) -- safer for CSR-only per RESEARCH.md Open Question 1"
  - "Parse functions gated with #[cfg(not(target_arch = wasm32))] instead of #[cfg(feature = server)] -- data types need Serialize for both targets"
  - "ProjectDataMessage on client uses minimal structs (SorryDbMessage with just stats) -- avoids deserializing full entry arrays for signal updates"

patterns-established:
  - "File watcher -> mpsc channel -> update loop -> broadcast: decoupled event processing"
  - "Arc<RwLock<ProjectData>> shared between API handlers, update loop, and WebSocket"
  - "DebouncedEvent.event.paths/kind pattern for notify-debouncer-full 0.7 event inspection"
  - "Closure::forget() for web-sys callback registration -- prevents premature drop of JS closures"
  - "REST fetch then WebSocket: initial /api/data fetch populates signals before WS connects for live updates"

requirements-completed: [INFRA-01, INFRA-04]

# Metrics
duration: 11min
completed: 2026-04-08
---

# Phase 1 Plan 04: Reactive Data Pipeline Summary

**Axum REST API with file watcher (notify 8.2, 200ms debounce), WebSocket broadcast, and browser client with auto-reconnect updating Leptos signals -- complete filesystem-to-UI reactive pipeline**

## Performance

- **Duration:** 11 min
- **Started:** 2026-04-08T01:47:32Z
- **Completed:** 2026-04-08T01:58:38Z
- **Tasks:** 2
- **Files modified:** 14

## Accomplishments
- Complete reactive pipeline: file change on disk -> debounce (200ms) -> re-parse DB -> WebSocket broadcast -> Leptos signal update -> UI re-render
- REST API: GET /api/data returns all 4 parsed DB files as JSON, GET /api/health with uptime
- File watcher classifies events into DbFileChanged, LeanFileChanged/Created/Deleted with path validation (T-04-01)
- Browser WebSocket client with exponential backoff reconnection (1s base, 30s max) and initial REST data fetch
- Data types gain Serialize derive across all 4 parsers; parse functions gated for WASM compatibility
- 6 watcher unit/integration tests all pass; both server and WASM targets compile cleanly

## Task Commits

Each task was committed atomically:

1. **Task 1: Implement Axum REST API, file watcher, and WebSocket broadcaster** - `65cdac27` (feat)
2. **Task 2: Implement browser WebSocket client updating Leptos reactive signals** - `b3c6a793` (feat)

## Files Created/Modified
- `src/server/api.rs` - REST endpoints (GET /api/data, GET /api/health), ProjectData struct, load_project_data(), reparse_db_file()
- `src/server/watcher.rs` - File watcher with notify-debouncer-full, FileChangeEvent enum, classify_change(), 7 unit tests
- `src/server/ws.rs` - WsBroadcaster with OnceLock, ws_handler for Axum, run_update_loop with rate limiting
- `src/server/mod.rs` - Declares api, watcher, ws, sqlite modules
- `src/main.rs` - Wires PHYSPROOF_PROJECT_DIR env, initial data load, watcher spawn, update loop spawn, full Axum router
- `src/client/ws_client.rs` - WebSocket connection, JSON message parsing, signal updates, reconnect backoff, initial REST fetch
- `src/client/mod.rs` - Added ws_client module declaration
- `src/app.rs` - Added connect_websocket() and fetch_initial_data() calls after provide_app_store()
- `src/data/sorry_db.rs` - Added Serialize derives, gated parse_sorry_db with cfg(not(target_arch = "wasm32"))
- `src/data/contagion_db.rs` - Added Serialize derives, gated parse_contagion_db
- `src/data/audit_db.rs` - Added Serialize derives, gated parse_audit_db
- `src/data/proof_metrics_db.rs` - Added Serialize derives, gated parse_proof_metrics
- `Cargo.toml` - notify 8.2, env_logger, axum ws feature, web-sys WebSocket features, wasm-bindgen-futures, js-sys
- `tests/watcher_test.rs` - 6 integration tests: classify DB/lean/txt/outside-project events, live watcher test

## Decisions Made
- **notify 8.2 over 9.0.0-rc.2:** The 9.0 RC caused a duplicate crate conflict with notify-debouncer-full 0.7 which depends on notify 8.2. Using 8.2 aligns both crates on the same version.
- **Global WsBroadcaster via OnceLock:** The broadcaster needs to be accessed from both the WebSocket handler (Axum request context) and the update loop (background task). A static OnceLock provides safe global access without passing it through every layer.
- **Manual WebSocket over leptos_server_signal:** Per RESEARCH.md Open Question 1, leptos_server_signal 0.8 may not work with CSR-only apps. The manual web-sys WebSocket approach is proven and gives full control over reconnection logic.
- **cfg(not(target_arch = "wasm32")) for parse functions:** Using target arch instead of feature flag because the data types need `Serialize` for both server (API responses) and client (deserialization target). Only the `std::fs` parse functions are platform-specific.
- **Minimal ProjectDataMessage on client:** Rather than deserializing the full SorryDb (with 650+ SorryEntry items), the client's message type only captures the `stats` field. Full entry data would waste bandwidth and memory on every update.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Fixed notify version conflict (9.0.0-rc.2 vs 8.2)**
- **Found during:** Task 1 (server build)
- **Issue:** notify 9.0.0-rc.2 and notify-debouncer-full 0.7 use different major versions of the notify crate, causing type mismatch errors (two different INotifyWatcher types)
- **Fix:** Downgraded notify from 9.0.0-rc.2 to 8.2 to match notify-debouncer-full's dependency
- **Files modified:** Cargo.toml
- **Verification:** cargo check --features server passes, all tests pass
- **Committed in:** 65cdac27 (Task 1 commit)

**2. [Rule 2 - Missing Critical] Added Serialize derives and WASM gating to data types**
- **Found during:** Task 1 (API needs to serialize data as JSON)
- **Issue:** All 4 data type files only had Deserialize, not Serialize. Parse functions used std::fs which fails on wasm32 target.
- **Fix:** Added Serialize to all structs, gated parse functions with #[cfg(not(target_arch = "wasm32"))]
- **Files modified:** sorry_db.rs, contagion_db.rs, audit_db.rs, proof_metrics_db.rs
- **Verification:** cargo check --features server AND cargo check --features client --target wasm32-unknown-unknown both pass
- **Committed in:** 65cdac27 (Task 1 commit)

**3. [Rule 3 - Blocking] Fixed DebouncedEvent struct fields for notify-debouncer-full 0.7**
- **Found during:** Task 1 (test compilation)
- **Issue:** notify-debouncer-full 0.7 DebouncedEvent wraps notify::Event in an `event` field (not `paths`/`kind` directly). Test helpers and classify_change used wrong field names.
- **Fix:** Updated classify_change to access `debounced.event.kind` and `debounced.event.paths`, and test helpers to construct correct struct
- **Files modified:** watcher.rs, watcher_test.rs
- **Verification:** All 6 watcher tests pass
- **Committed in:** 65cdac27 (Task 1 commit)

---

**Total deviations:** 3 auto-fixed (1 blocking dependency conflict, 1 missing critical Serialize, 1 blocking API mismatch)
**Impact on plan:** All fixes required for correct compilation and functionality. No scope creep.

## Issues Encountered
None beyond the auto-fixed deviations above.

## Known Stubs
- D-07 Lean file regeneration is log-only: `log::info!("Lean file changed -- DB regeneration will be triggered")` in ws.rs run_update_loop. Full implementation deferred to D-16 Rust rewrite per plan scope_notes.

All stubs are intentional Phase 1 partial deliveries documented in the plan. The core goal (reactive filesystem-to-UI pipeline for DB files) is fully achieved.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Complete reactive data pipeline operational: file watcher -> re-parse -> WebSocket -> UI signals
- REST API available at /api/data for any component needing initial data
- WebSocket endpoint at /ws for live updates
- All data types now have Serialize + Deserialize, ready for any serialization context
- Store signals wired end-to-end: Plan 03's placeholder "No data" text will display real values when server runs against real DB files
- Server and WASM targets both compile cleanly

## Self-Check: PASSED

All 9 key files verified present on disk. Both commits (65cdac27, b3c6a793) verified in git log. cargo check passes for both server and wasm32-unknown-unknown targets.

---
*Phase: 01-foundation-data-layer*
*Completed: 2026-04-08*
