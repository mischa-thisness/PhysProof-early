---
phase: 07-ai-agent-integration
plan: 02
subsystem: api
tags: [axum, reqwest, sse, websocket, agent-proxy, file-lock, dossier]

# Dependency graph
requires:
  - phase: 07-ai-agent-integration/01
    provides: "Agent types (ProveRequest, SorryDossier, ChatMessage), sidecar Dockerfile, docker-compose"
provides:
  - "Axum agent proxy with 8 REST endpoints for browser-to-sidecar communication"
  - "SSE-to-WebSocket bridge with 50ms text batching"
  - "Sorry dossier assembly from SorryDb + ContagionDb"
  - "File-level lock mutex for concurrent edit prevention"
  - "MCP tool backend routes (tactic, edit, diagnostics, record-attempt)"
  - "6 new WsMessage variants for agent streaming"
affects: [07-03, 07-04, 07-05]

# Tech tracking
tech-stack:
  added: [reqwest 0.12, uuid 1, urlencoding 2, tokio-stream 0.1]
  patterns: ["SSE-to-WS bridge with batched text chunks", "OnceLock file lock mutex", "sidecar proxy with error sanitization", "Command::new args array for shell injection prevention"]

key-files:
  created:
    - "dashboard/.planning/physproof-studio/src/server/agent_proxy.rs"
  modified:
    - "dashboard/.planning/physproof-studio/src/server/ws.rs"
    - "dashboard/.planning/physproof-studio/src/server/mod.rs"
    - "dashboard/.planning/physproof-studio/src/main.rs"
    - "dashboard/.planning/physproof-studio/Cargo.toml"

key-decisions:
  - "Used tokio::sync::Notify for cancellation tokens instead of AtomicBool for cleaner async cancellation"
  - "Extracted blocker_classification from sorry entry tags rather than a dedicated field since sorry-db stores blockers as tags"
  - "File lock uses session_id as value (not just boolean) to allow same-session re-entry and cleanup on cancel"

patterns-established:
  - "SSE bridge pattern: spawn_sse_bridge() reads sidecar SSE, batches text at 50ms, broadcasts WsMessage variants"
  - "Agent endpoint pattern: validate input -> assemble dossier -> proxy to sidecar -> spawn bridge -> return 202"
  - "File lock pattern: OnceLock<Arc<Mutex<HashMap>>> with acquire/release/release_all_for_session"
  - "Error sanitization: regex strip API keys and internal paths before forwarding to browser"

requirements-completed: [AGENT-02, AGENT-03, AGENT-06]

# Metrics
duration: 4min
completed: 2026-04-10
---

# Phase 7 Plan 02: Agent Proxy Summary

**Axum agent proxy with 8 REST endpoints, SSE-to-WS bridge with 50ms batching, sorry dossier assembly, and file-level lock mutex**

## Performance

- **Duration:** 4 min
- **Started:** 2026-04-10T23:45:50Z
- **Completed:** 2026-04-10T23:49:54Z
- **Tasks:** 1
- **Files modified:** 5

## Accomplishments
- Complete agent proxy layer with 8 endpoints: prove, explain, decompose, tactic, edit, diagnostics, record-attempt, cancel
- SSE-to-WebSocket bridge that reads sidecar SSE events and broadcasts as typed WsMessage variants with 50ms text batching to prevent backpressure
- Sorry dossier assembly merging SorryDb entries with ContagionDb contagion data, extracting dead ends from attempt history
- File-level lock preventing concurrent agent/user edits with session-scoped cleanup on cancel/complete
- Full threat model mitigations: sorry name regex (T-07-02), path traversal prevention (T-07-03), SSE timeout (T-07-06), command injection prevention (T-07-07), error sanitization (T-07-08)
- Early rejection of mathlib-blocked sorrys before wasting API calls on the sidecar

## Task Commits

Each task was committed atomically:

1. **Task 1: Create agent proxy routes with dossier assembly and SSE-to-WS bridge** - `1c6ce0aa` (feat)

## Files Created/Modified
- `src/server/agent_proxy.rs` - Agent proxy routes, dossier assembly, SSE-to-WS bridge, file locks, all 8 endpoints
- `src/server/ws.rs` - Extended WsMessage enum with 6 agent variants (AgentText, AgentToolCall, AgentToolResult, AgentComplete, AgentError, AgentFileLock)
- `src/server/mod.rs` - Added `pub mod agent_proxy` declaration
- `src/main.rs` - Merged agent_router() into the Axum router chain
- `Cargo.toml` - Added reqwest, uuid, urlencoding, tokio-stream to server feature dependencies

## Decisions Made
- Used `tokio::sync::Notify` for cancellation instead of `AtomicBool` -- cleaner async integration, no polling needed
- Blocker classification extracted from sorry entry tags (e.g., "mathlib-blocker" tag -> "mathlib-blocked" classification) since the sorry-db schema stores blockers as tags rather than a dedicated field
- File lock stores session_id as the value rather than a boolean flag, enabling same-session re-entry and bulk cleanup via `release_all_locks_for_session()`
- Error sanitization uses regex to strip `sk-ant-*` patterns and Docker-internal paths, with a 500-char cap on forwarded errors

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

None - no external service configuration required.

## Threat Flags

None - all security surfaces are covered by the plan's threat model (T-07-02 through T-07-08).

## Next Phase Readiness
- Agent proxy layer complete, ready for Plan 03 (chat UI) to consume WebSocket agent messages
- All WsMessage variants are defined for the Leptos client to handle
- Sidecar URL configurable via AGENT_SIDECAR_URL env var (defaults to http://agent:8082)

---
## Self-Check: PASSED

- FOUND: dashboard/.planning/physproof-studio/src/server/agent_proxy.rs
- FOUND: .planning/phases/07-ai-agent-integration/07-02-SUMMARY.md
- FOUND: commit 1c6ce0aa

---
*Phase: 07-ai-agent-integration*
*Completed: 2026-04-10*
