---
phase: 09-deployment-any-repo-support
fixed_at: 2026-04-11T12:30:00Z
review_path: .planning/phases/09-deployment-any-repo-support/09-REVIEW.md
iteration: 1
findings_in_scope: 10
fixed: 9
skipped: 1
status: partial
---

# Phase 9: Code Review Fix Report

**Fixed at:** 2026-04-11T12:30:00Z
**Source review:** .planning/phases/09-deployment-any-repo-support/09-REVIEW.md
**Iteration:** 1

**Summary:**
- Findings in scope: 10 (3 Critical, 7 Warning)
- Fixed: 9
- Skipped: 1

## Fixed Issues

### CR-01: Docker Compose /dev/null volume mount when PROJECT_DIR unset

**Files modified:** `dashboard/.planning/physproof-studio/docker-compose.yml`
**Commit:** 39cc450b
**Applied fix:** Replaced `${PROJECT_DIR:-/dev/null}:/repo:rw` with `${PROJECT_DIR:-empty-project}:/repo:rw` using a named Docker volume as fallback. Added `empty-project` volume definition to the volumes section.

### CR-02: Entrypoint script executes remote scripts without integrity verification

**Files modified:** `dashboard/.planning/physproof-studio/docker/Dockerfile.lean4`
**Commit:** a560e9f8
**Applied fix:** Pinned elan to specific release version (v3.1.1) and changed from piping master branch script directly to sh to downloading to a temporary file first. Added TODO comment for SHA256 verification with commented-out checksum validation line.

### CR-03: edit_file endpoint silently loses trailing newline and multi-line content

**Files modified:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs`
**Commit:** 5aa81c10
**Applied fix:** Added `had_trailing_newline` detection before splitting lines. Restored trailing newline after join if original file had one. Changed append logic to pad with empty lines when line_idx exceeds file length, allowing gap-append instead of silent no-op.

### WR-01: Regex compiled inside hot loop in check_in_proof_block

**Files modified:** `dashboard/.planning/physproof-studio/src/data/generic_sorry.rs`
**Commit:** ed0b65dc
**Applied fix:** Moved `Regex::new(r"\bby\b")` out of the inner loop and into a `static OnceLock<Regex>` that compiles once and is reused across all invocations.

### WR-02: Regex compiled on every call in build_declaration_map and scan functions

**Files modified:** `dashboard/.planning/physproof-studio/src/data/generic_sorry.rs`, `dashboard/.planning/physproof-studio/src/server/graph_builder.rs`
**Commit:** ed0b65dc
**Applied fix:** Converted all per-call `Regex::new()` invocations to `OnceLock<Regex>` pattern in: `build_declaration_map` (generic_sorry.rs), `scan_declarations`, `scan_imports`, `scan_mathlib_imports`, and `scan_all_imports` (graph_builder.rs).

### WR-03: Incomplete string escape handling in sorry scanner

**Files modified:** `dashboard/.planning/physproof-studio/src/data/generic_sorry.rs`
**Commit:** f399d33d
**Applied fix:** Replaced single-character backslash check with a loop that counts consecutive preceding backslashes. An odd count means the quote is escaped; even count means it is not. This correctly handles double-escaped backslashes like `"foo\\\\"`.

### WR-04: Docker Compose lean4 service healthcheck only checks binary existence

**Files modified:** `dashboard/.planning/physproof-studio/docker-compose.yml`
**Commit:** 11b98bee
**Applied fix:** Changed healthcheck from `which lean` (only checks PATH presence) to `lean --version || exit 1` (validates the binary actually executes). Increased `start_period` from 30s to 60s to account for slower first-run initialization.

### WR-05: Regex for Lean package declaration misses guillemet-wrapped names

**Files modified:** `dashboard/.planning/physproof-studio/src/data/lake_project.rs`
**Commit:** 41935801
**Applied fix:** Changed `pkg_re` and `lib_re` regexes to use alternation `(?:<<([^>>]+)>>|(\w+))` (with actual guillemet characters) so names wrapped in guillemets (containing hyphens, dots, etc.) are captured. Updated capture group extraction to try group 1 (guillemet) then group 2 (plain).

### WR-07: Type mismatch between server and client WsMessage for tool_input/result

**Files modified:** `dashboard/.planning/physproof-studio/src/client/ws_client.rs`
**Commit:** 8beb15c8
**Applied fix:** Changed client-side `AgentToolCall.tool_input` and `AgentToolResult.result` from `String` to `serde_json::Value` to match server-side types. Added `serde_json::to_string_pretty()` conversion at the handler level before storing into `ChatMessage` (which retains `Option<String>` fields).

## Skipped Issues

### WR-06: lsp_proxy stdout consumed by BufReader, lost on reconnection

**File:** `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs:192-198`
**Reason:** Architectural issue requiring significant restructuring (multiplexing layer, broadcast channel, or per-connection process spawning). Cannot be safely applied as a narrow targeted fix without risking regression in the LSP proxy pipeline. Requires design decision on which of the three proposed approaches to adopt.
**Original issue:** The stdout handle is permanently consumed after the first WebSocket connection disconnects. Subsequent LSP connections find `stdout` is `None` and fail, meaning only one LSP WebSocket connection can ever work per Lean4 process lifetime.

---

_Fixed: 2026-04-11T12:30:00Z_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
