---
phase: 09-deployment-any-repo-support
reviewed: 2026-04-11T12:00:00Z
depth: standard
files_reviewed: 24
files_reviewed_list:
  - dashboard/.planning/physproof-studio/Cargo.toml
  - dashboard/.planning/physproof-studio/docker-compose.yml
  - dashboard/.planning/physproof-studio/docker/Dockerfile.agent
  - dashboard/.planning/physproof-studio/docker/Dockerfile.lean4
  - dashboard/.planning/physproof-studio/docker/Dockerfile.studio
  - dashboard/.planning/physproof-studio/docker/entrypoint-lean4.sh
  - dashboard/.planning/physproof-studio/src/client/components/mod.rs
  - dashboard/.planning/physproof-studio/src/client/components/welcome/mod.rs
  - dashboard/.planning/physproof-studio/src/client/components/welcome/recent_repos.rs
  - dashboard/.planning/physproof-studio/src/client/components/welcome/welcome_screen.rs
  - dashboard/.planning/physproof-studio/src/client/store.rs
  - dashboard/.planning/physproof-studio/src/client/ws_client.rs
  - dashboard/.planning/physproof-studio/src/data/generic_sorry.rs
  - dashboard/.planning/physproof-studio/src/data/lake_project.rs
  - dashboard/.planning/physproof-studio/src/data/mod.rs
  - dashboard/.planning/physproof-studio/src/main.rs
  - dashboard/.planning/physproof-studio/src/server/agent_proxy.rs
  - dashboard/.planning/physproof-studio/src/server/api.rs
  - dashboard/.planning/physproof-studio/src/server/graph_builder.rs
  - dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs
  - dashboard/.planning/physproof-studio/src/server/mod.rs
  - dashboard/.planning/physproof-studio/src/server/project_manager.rs
  - dashboard/.planning/physproof-studio/src/server/ws.rs
  - dashboard/.planning/physproof-studio/src/app.rs
findings:
  critical: 3
  warning: 7
  info: 5
  total: 15
status: issues_found
---

# Phase 9: Code Review Report

**Reviewed:** 2026-04-11T12:00:00Z
**Depth:** standard
**Files Reviewed:** 24
**Status:** issues_found

## Summary

This review covers the Phase 9 "any repo support" codebase for PhysProof Studio -- a Rust/Leptos/Axum application with Docker-based deployment. The code is generally well-structured with strong security annotations (T-09-xx threat model references throughout), good separation of server/client via Cargo features, and thorough test coverage.

Key concerns:
1. **Security (Critical):** The Docker Compose file mounts `/dev/null` as a read-write volume fallback, and the `entrypoint-lean4.sh` script fetches and executes scripts from the internet without integrity verification. The `edit_file` endpoint has a logic bug that silently truncates file content.
2. **Bugs (Warning):** The sorry scanner has a Regex compilation inside a hot loop, string escape handling is incomplete, and the generic sorry scanner may produce incorrect `in_proof_block` results for certain Lean constructs.
3. **Code quality (Info):** Repeated Regex compilations, some dead code, and duplicated empty-DB construction patterns across multiple files.

## Critical Issues

### CR-01: Docker Compose /dev/null volume mount when PROJECT_DIR unset

**File:** `dashboard/.planning/physproof-studio/docker-compose.yml:15`
**Issue:** When `PROJECT_DIR` is not set, the studio service mounts `${PROJECT_DIR:-/dev/null}:/repo:rw`. Mounting `/dev/null` as a directory volume with `:rw` permissions is undefined behavior in Docker. On some Docker versions this creates a directory named `/dev/null` inside the container or silently fails. On others, it may mount the device node itself as a bind-mount, which could cause unexpected I/O behavior for any code that tries to write to `/repo`. The lean4 service similarly uses `${PROJECT_DIR:-.}:/repo:rw`, which falls back to the current directory -- a different fallback behavior from the studio service.
**Fix:** Use a consistent strategy. Either use a named Docker volume as fallback (empty volume), or use `/dev/null` only when the mount should be a no-op (read-only, non-directory). A cleaner approach:
```yaml
# Use an empty temporary volume when no project is configured
volumes:
  - ${PROJECT_DIR:-empty-project}:/repo:rw
```
Or use a conditional approach with a Docker Compose profile for the volume mount, only binding when `PROJECT_DIR` is set.

### CR-02: Entrypoint script executes remote scripts without integrity verification

**File:** `dashboard/.planning/physproof-studio/docker/entrypoint-lean4.sh:20-21` (in Dockerfile.lean4)
**Issue:** The Dockerfile.lean4 at line 20-21 runs `curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh -s -- ...`. This pipes a remote script directly into `sh` without any checksum or signature verification. If the upstream repository is compromised or if a MITM attack succeeds (despite HTTPS), arbitrary code executes during Docker image build. While this is a common pattern for elan installation, in a security-conscious application with threat model annotations (T-xx-xx), this is inconsistent with the stated security posture.
**Fix:** Pin to a specific elan release and verify the download checksum:
```dockerfile
ARG ELAN_VERSION=v3.1.1
ARG ELAN_SHA256=<known hash>
RUN curl -sSfL "https://github.com/leanprover/elan/releases/download/${ELAN_VERSION}/elan-init.sh" -o /tmp/elan-init.sh && \
    echo "${ELAN_SHA256}  /tmp/elan-init.sh" | sha256sum -c - && \
    sh /tmp/elan-init.sh -y --default-toolchain none && \
    rm /tmp/elan-init.sh
```

### CR-03: edit_file endpoint silently loses trailing newline and multi-line content

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:1080-1092`
**Issue:** The `edit_file` handler splits file content with `.lines()` (which strips trailing newlines), replaces a single line with `request.content`, then joins with `\n`. This has two bugs:
1. If the original file had a trailing newline (standard for Lean files), it is silently stripped because `.lines()` does not include a trailing empty element.
2. The `request.content` field replaces exactly one line. If the content contains newlines, the replacement produces a file where a multi-line edit is crammed into a single line slot, and the original line count changes unpredictably.
3. The `line_idx <= lines.len()` check at line 1083 allows appending past the end of the file, but only by one line -- any larger gap silently does nothing.

This is a data loss bug in a file editing endpoint -- the agent could silently corrupt Lean source files.
**Fix:** Handle trailing newlines explicitly and support multi-line edits:
```rust
let existing = tokio::fs::read_to_string(&validated_path)
    .await
    .unwrap_or_default();
let had_trailing_newline = existing.ends_with('\n');
let mut lines: Vec<&str> = existing.lines().collect();
let line_idx = request.line.saturating_sub(1) as usize;

// Replace the line (or append)
if line_idx < lines.len() {
    lines[line_idx] = &request.content;
} else {
    // Pad with empty lines if needed, then append
    while lines.len() < line_idx {
        lines.push("");
    }
    lines.push(&request.content);
}

let mut new_content = lines.join("\n");
if had_trailing_newline {
    new_content.push('\n');
}
```

## Warnings

### WR-01: Regex compiled inside hot loop in check_in_proof_block

**File:** `dashboard/.planning/physproof-studio/src/data/generic_sorry.rs:239`
**Issue:** `Regex::new(r"\bby\b")` is compiled on every iteration of the inner loop in `check_in_proof_block`. This function is called once per sorry found, and the loop iterates over all lines between the declaration and the sorry. For projects with many sorrys, this compiles the same regex hundreds of times.
**Fix:** Use a `static` or `OnceLock` pattern, or compile it once at the function scope:
```rust
fn check_in_proof_block(content: &str, decls: &[DeclInfo], sorry_line: u32) -> bool {
    use std::sync::OnceLock;
    static BY_RE: OnceLock<Regex> = OnceLock::new();
    let by_re = BY_RE.get_or_init(|| Regex::new(r"\bby\b").unwrap());
    // ... use by_re in the loop
}
```

### WR-02: Regex compiled on every call in build_declaration_map and scan functions

**File:** `dashboard/.planning/physproof-studio/src/data/generic_sorry.rs:73-75`
**File:** `dashboard/.planning/physproof-studio/src/server/graph_builder.rs:32-34`
**Issue:** `build_declaration_map` and all `scan_*` functions in `graph_builder.rs` compile their regexes on every invocation. These are called per-file during project scanning, meaning the same regex is compiled thousands of times for a large project. While not a correctness bug, it creates unnecessary overhead during the already-slow project discovery phase.
**Fix:** Use `OnceLock<Regex>` or the `lazy_static!`/`LazyLock` pattern for all frequently-used regexes.

### WR-03: Incomplete string escape handling in sorry scanner

**File:** `dashboard/.planning/physproof-studio/src/data/generic_sorry.rs:152-154`
**Issue:** The string escape detection checks `chars[i - 1] == '\\'` to determine if a quote is escaped, but this fails for double-escaped quotes. For example, in `"foo\\\\"`, the final `"` is NOT escaped (the `\\` is an escaped backslash, not an escape of the quote), but the scanner would incorrectly see `\` before `"` and treat it as escaped, leaving `in_string = true` for the rest of the file. This would cause all subsequent sorrys to be missed.
**Fix:** Count consecutive preceding backslashes. An odd count means the quote is escaped; even count means it is not:
```rust
if ch == '"' && in_string {
    let mut backslash_count = 0;
    let mut j = i;
    while j > 0 && chars[j - 1] == '\\' {
        backslash_count += 1;
        j -= 1;
    }
    if backslash_count % 2 == 0 {
        in_string = false;
    }
    i += 1;
    continue;
}
```

### WR-04: Docker Compose lean4 service healthcheck only checks binary existence

**File:** `dashboard/.planning/physproof-studio/docker-compose.yml:55`
**Issue:** The lean4 service healthcheck runs `which lean`, which only verifies the binary exists on PATH. It does not verify the LSP server is actually running and accepting connections on port 8081. If the entrypoint script fails after `lean` is installed but before the server starts, Docker will report the container as healthy.
**Fix:** Use a TCP connection check or HTTP health endpoint:
```yaml
healthcheck:
  test: ["CMD-SHELL", "curl -sf http://localhost:8081/health || lean --version"]
  interval: 30s
  timeout: 10s
  retries: 5
  start_period: 60s
```

### WR-05: Regex for Lean package declaration misses guillemet-wrapped names

**File:** `dashboard/.planning/physproof-studio/src/data/lake_project.rs:177`
**Issue:** The regex `r#"(?m)^package\s+[<<]?(\w+)[>>]?"#` uses `\w+` to capture the package name, but Lean4 identifiers can also use Unicode characters and guillemets (double angle brackets) around names containing special characters. The regex captures only ASCII word characters, so a package named with Unicode characters (e.g., `package <<My-Package>>`) would fail to parse. Additionally the character class `[<<]?` should be `<<)?` for proper optional guillemet matching (currently it matches a single `<<` character optionally, not the guillemet pair).
**Fix:** While rare in practice, the regex could be tightened:
```rust
let pkg_re = Regex::new(r#"(?m)^package\s+(?:\u{00ab}([^\\u{00bb}]+)\u{00bb}|(\w+))"#).unwrap();
```
Or keep it simple and just broaden the character class for the name capture.

### WR-06: lsp_proxy stdout consumed by BufReader, lost on reconnection

**File:** `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs:192-198`
**Issue:** The comment at line 195-198 acknowledges that stdout is consumed by the `BufReader` in the spawned task and cannot be returned to the process. The comment states "this is acceptable because the process is shared and stdout will be available on next spawn." However, if the process is long-lived and shared across multiple WebSocket connections, the stdout handle is permanently consumed after the first connection disconnects. Subsequent LSP connections would find `stdout` is `None` and fail at line 86-89. This means only one LSP WebSocket connection can ever work per Lean4 process lifetime.
**Fix:** This is an architectural issue. Either:
1. Use a multiplexing layer that owns stdout and broadcasts to multiple WS connections, or
2. Spawn a fresh Lean4 process per WebSocket connection (resource-heavy but correct), or
3. Use a background task that permanently reads stdout and fans out via a broadcast channel.

### WR-07: Type mismatch between server and client WsMessage for tool_input/result

**File:** `dashboard/.planning/physproof-studio/src/server/ws.rs:86-87` vs `dashboard/.planning/physproof-studio/src/client/ws_client.rs:83-84`
**Issue:** The server-side `WsMessage::AgentToolCall` uses `tool_input: serde_json::Value` (a JSON value), while the client-side `WsMessage::AgentToolCall` uses `tool_input: String`. Similarly, `AgentToolResult` uses `result: serde_json::Value` on the server and `result: String` on the client. When the server serializes a JSON `Value` and the client deserializes it as a `String`, serde will fail because a JSON object/array is not a string. This will cause all agent tool call/result messages to be silently dropped (logged as "Failed to parse WebSocket message").
**Fix:** Make the client types match the server. Either use `serde_json::Value` on both sides, or serialize the value to a string on the server before embedding it in the message:
```rust
// Client side (ws_client.rs) -- match server types:
AgentToolCall {
    session_id: String,
    tool_name: String,
    tool_input: serde_json::Value,  // was: String
}
```

## Info

### IN-01: Duplicated empty-DB construction across api.rs and ws.rs

**File:** `dashboard/.planning/physproof-studio/src/server/api.rs:154-181`
**File:** `dashboard/.planning/physproof-studio/src/server/ws.rs:439-466`
**Issue:** Both `get_graph` in api.rs and `rebuild_graph` in ws.rs construct identical `empty_sorry` and `empty_contagion` objects as fallbacks. This code is duplicated verbatim.
**Fix:** Add `Default` implementations to `SorryDb` and `ContagionDb`, or create a shared helper function like `SorryDb::empty()` / `ContagionDb::empty()`.

### IN-02: Hardcoded "PhysProof" default LakeProject in ws.rs

**File:** `dashboard/.planning/physproof-studio/src/server/ws.rs:472-484`
**Issue:** The `rebuild_graph` function in ws.rs creates a hardcoded default `LakeProject` with name "PhysProof" for backward compatibility. In Phase 9 (any-repo support), this default should ideally come from the actual loaded project or be a neutral default. If a non-PhysProof repo is loaded and the watcher triggers a graph rebuild, the graph builder will use "PhysProof" as the internal import prefix, causing all internal imports to be misclassified as external.
**Fix:** Pass the `LakeProject` from `AppState` into the update loop, or read it from the shared state when rebuilding the graph.

### IN-03: scan_imports only captures PhysProof-prefixed imports

**File:** `dashboard/.planning/physproof-studio/src/server/graph_builder.rs:49-54`
**Issue:** The `scan_imports` function is hardcoded to only capture `import PhysProof.*` lines. While `scan_all_imports` and `classify_import` (added in Phase 9) provide the generic alternative, `scan_imports` is still a public function and could be accidentally used by downstream code expecting generic behavior.
**Fix:** Consider deprecating `scan_imports` or marking it `pub(crate)` with a doc comment directing callers to `scan_all_imports` + `classify_import`.

### IN-04: Dead code: MAX_FILES constant in generic_sorry.rs

**File:** `dashboard/.planning/physproof-studio/src/data/generic_sorry.rs:32`
**Issue:** `MAX_FILES` is annotated with `#[allow(dead_code)]`. It is only used in the `scan_project_sorrys` function which is gated behind `#[cfg(feature = "server")]`. When compiled without the server feature, the constant is dead code. The `allow` annotation suppresses the warning but the constant should be inside the `cfg` gate.
**Fix:** Move `MAX_FILES` inside the `#[cfg(feature = "server")]` block, or co-locate it with `scan_project_sorrys`.

### IN-05: Closure::forget() pattern leaks memory in ws_client.rs

**File:** `dashboard/.planning/physproof-studio/src/client/ws_client.rs:253,503,519,530,599`
**Issue:** Multiple `Closure::forget()` calls throughout ws_client.rs intentionally leak closures to prevent them from being dropped. While this is the standard pattern for WASM callbacks that must outlive their creating scope, each reconnection attempt leaks the previous closures. Over many reconnect cycles (e.g., flaky network), this accumulates leaked memory. The code has comments acknowledging this ("prevent closure from being dropped").
**Fix:** This is a known limitation of the `wasm-bindgen` closure model. For long-running applications, consider storing closures in a static or component-scoped container and dropping them explicitly on disconnect, or using the `Closure::wrap` + manual lifecycle management pattern.

---

_Reviewed: 2026-04-11T12:00:00Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
