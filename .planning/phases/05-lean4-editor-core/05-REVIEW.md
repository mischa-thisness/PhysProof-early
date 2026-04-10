---
phase: 05-lean4-editor-core
reviewed: 2026-04-09T14:30:00Z
depth: standard
files_reviewed: 20
files_reviewed_list:
  - dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs
  - dashboard/.planning/physproof-studio/src/client/ws_client.rs
  - dashboard/.planning/physproof-studio/src/server/lean_process.rs
  - dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs
  - dashboard/.planning/physproof-studio/src/server/ws.rs
  - dashboard/.planning/physproof-studio/src/server/mod.rs
  - dashboard/.planning/physproof-studio/src/main.rs
  - dashboard/.planning/physproof-studio/js/editor-island.js
  - dashboard/.planning/physproof-studio/js/vite.config.mjs
  - dashboard/.planning/physproof-studio/js/package.json
  - dashboard/.planning/physproof-studio/src/client/components/editor/infoview_island.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/file_tree.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/file_tabs.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/lsp_banner.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/mod.rs
  - dashboard/.planning/physproof-studio/src/client/store.rs
  - dashboard/.planning/physproof-studio/src/client/components/mod.rs
  - dashboard/.planning/physproof-studio/src/client/components/layout.rs
  - dashboard/.planning/physproof-studio/src/client/components/sidebar.rs
  - dashboard/.planning/physproof-studio/src/client/components/status_bar.rs
findings:
  critical: 3
  warning: 5
  info: 4
  total: 12
status: issues_found
---

# Phase 05: Code Review Report

**Reviewed:** 2026-04-09T14:30:00Z
**Depth:** standard
**Files Reviewed:** 20
**Status:** issues_found

## Summary

Phase 05 implements the Lean4 editor core for PhysProof Studio: a Monaco/lean4monaco JS island with IIFE bridge, wasm-bindgen interop from Leptos, server-side Lean4 process lifecycle management with memory watchdog, a WebSocket-to-stdio LSP proxy, and the supporting UI components (file tree, tab bar, InfoView panel, LSP status banner, layout integration, status bar extensions). The architecture is well-designed with clear module boundaries and good documentation.

Three critical issues were found: a hardcoded `ws://localhost:8080` URL in the WASM binary that breaks any non-localhost deployment, a shared Lean4 process design that takes stdin/stdout exclusively for the first connection and leaves subsequent connections dead, and an unbounded allocation in the LSP message reader that can OOM the server from malformed process output. Five warnings address a race condition in cross-navigation, dead diagnostics plumbing, non-adjacent tab activation on close, a shutdown-window race in the memory watchdog, and unsafe byte-offset string slicing. Four informational items cover an unused variable, signal recreation on re-render, a hardcoded magic number, and a minor redundancy in the InfoView empty state.

## Critical Issues

### CR-01: Hardcoded `ws://localhost:8080` URL compiled into WASM binary

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs:79`
**Issue:** The LSP WebSocket URL is hardcoded as `ws://localhost:8080/ws/lsp`. This string is compiled into the WASM binary. In any non-localhost deployment (Docker, staging, production), the browser will attempt to connect back to `localhost:8080` instead of the actual serving host. Additionally, HTTPS pages block mixed-content `ws://` connections, so the editor LSP bridge is completely dead under TLS. The main WebSocket in `ws_client.rs:122-130` correctly derives the URL from `window.location` -- the same pattern must be used here.
**Fix:**
```rust
// Replace the hardcoded constant with a runtime derivation:
fn build_lsp_ws_url() -> String {
    if let Some(window) = web_sys::window() {
        let location = window.location();
        let host = location.host().unwrap_or_else(|_| "localhost:8080".into());
        let protocol = location.protocol().unwrap_or_else(|_| "http:".into());
        let ws_protocol = if protocol == "https:" { "wss:" } else { "ws:" };
        return format!("{}://{}/ws/lsp", ws_protocol, host);
    }
    "ws://localhost:8080/ws/lsp".to_string()
}
```

---

### CR-02: Shared LeanProcess stdout is taken by first connection and never returned -- second connection always fails

**File:** `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs:69-97`
**Issue:** `handle_lsp_connection` calls `guard.stdin.take()` and `guard.stdout.take()` on the globally shared `LeanProcess`. The first connection takes both handles successfully. In the cleanup block (lines 191-197), `stdin` is returned to the process, but `stdout` cannot be returned because it was moved into a `BufReader` inside the spawned `stdout_handle` task. The comment on line 196 acknowledges this: "stdout is consumed by the BufReader in the spawned task, so we cannot return it." The consequence is that any second WebSocket connection to `/ws/lsp` -- whether from a second browser tab or after the first client reconnects -- hits the `None` branch on line 85-97 and immediately disconnects with "Lean4 process stdout not available". This makes the editor a single-use connection that requires a full server restart to reconnect.

**Fix:** Two viable approaches:
1. **Single-session guard (immediate fix):** Add an `is_connected: bool` field to `LeanProcess`. Reject second connections cleanly with a user-visible error message. On disconnect, kill and respawn the process so stdout is fresh for the next connection.
2. **Multiplexed stdout (proper fix):** Instead of taking stdout, spawn the stdout reader once at process creation time and use a broadcast channel to fan out LSP responses to all connected clients.

```rust
// Approach 1 -- in LeanProcess:
pub is_connected: bool,

// In handle_lsp_connection, before taking stdin/stdout:
{
    let guard = process.lock().await;
    if guard.is_connected {
        log::warn!("LSP already connected; rejecting second client");
        lean_process::decrement_ref_count(&process).await;
        let _ = socket.send(Message::Close(None)).await;
        return;
    }
}

// After cleanup, trigger respawn on next connection:
// Replace OnceCell with Mutex<Option<...>> to allow re-initialization.
```

---

### CR-03: Unbounded allocation in `read_lsp_message` from `Content-Length` header

**File:** `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs:244-246`
**Issue:** The function parses `Content-Length` from Lean4's stdout and allocates `vec![0u8; length]` with no upper bound (line 244). A crashing or misbehaving Lean4 process could produce corrupted output where a garbage byte sequence parses as an enormous `Content-Length`. The server would attempt to allocate gigabytes of memory, causing an OOM that kills the entire server process. The WebSocket side has a 10MB limit (T-05-02, line 28), but the stdout reader has no equivalent guard.

**Fix:**
```rust
const MAX_LSP_MESSAGE_SIZE: usize = 50 * 1024 * 1024; // 50 MB

let length = content_length.ok_or("No Content-Length header in LSP message")?;
if length > MAX_LSP_MESSAGE_SIZE {
    return Err(format!(
        "LSP Content-Length {} exceeds {}MB limit",
        length,
        MAX_LSP_MESSAGE_SIZE / (1024 * 1024),
    ).into());
}
let mut body = vec![0u8; length];
```

---

## Warnings

### WR-01: Navigation target calls `set_cursor_position` before `open_file` resolves -- race condition

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs:149-162`
**Issue:** The navigation Effect spawns `open_file` asynchronously (line 154-157) then immediately calls `set_cursor_position(line, 0)` synchronously (line 158). `open_file` is async: it awaits `leanMonaco.whenReady` then `currentEditor.start(...)` (JS lines 137-142). `set_cursor_position` runs immediately against the old `currentEditor` that is about to be disposed by the async `openFile`. The cursor jump either does nothing (editor disposed) or targets the wrong file.

**Fix:**
```rust
Effect::new(move |_| {
    let target = nav_target.get();
    if let Some((path, line)) = target {
        let path_clone = path.clone();
        wasm_bindgen_futures::spawn_local(async move {
            open_file(&path_clone, "").await;
            set_cursor_position(line, 0); // After file is loaded
        });
        nav_target.set(None);
    }
});
```

---

### WR-02: `onDiagnosticsCb` is registered but never invoked -- dead callback chain

**File:** `dashboard/.planning/physproof-studio/js/editor-island.js:14, 246-251`
**Issue:** The `registerCallbacks` function stores `onDiagnostics` in `onDiagnosticsCb` (line 250). The Rust side registers a callback that logs "Editor diagnostics received" (editor_island.rs:124-127). However, nowhere in `editor-island.js` is `onDiagnosticsCb` ever called. The `openFile` function wires up `onContentChangeCb` (line 160), `onSaveCb` (line 169), and `onCursorChangeCb` (line 186), but diagnostics are not connected to any lean4monaco event. This means the diagnostics callback is dead code on both the Rust and JS sides, and the system cannot relay Lean4 diagnostic information to the UI.

**Fix:** Wire up lean4monaco's diagnostic event in `openFile`:
```javascript
// After registering cursor/content listeners:
if (leanMonaco && leanMonaco.onDiagnosticsChange) {
    leanMonaco.onDiagnosticsChange((diagnostics) => {
        if (onDiagnosticsCb) onDiagnosticsCb(diagnostics);
    });
}
```

---

### WR-03: Tab close selects leftmost tab instead of adjacent tab

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/file_tabs.rs:61-71`
**Issue:** When closing the active tab, the code calls `remaining.first()` (line 63) to pick the next active tab. This always selects the leftmost remaining tab regardless of which tab was closed. Standard IDE behavior is to select the adjacent tab (the one to the right, or if none, the one to the left). If a user has files A, B, C, D open with C active and closes C, they expect D (or B) to activate, not A.

**Fix:**
```rust
// Before the retain, find the position of the closing tab
let files_snapshot = open_files.get_untracked();
let closing_idx = files_snapshot.iter().position(|f| f.path == closing_path);

open_files.update(|files| {
    files.retain(|f| f.path != closing_path);
});

if active_file.get_untracked().as_deref() == Some(closing_path.as_str()) {
    let remaining = open_files.get_untracked();
    let next = closing_idx
        .and_then(|i| remaining.get(i).or_else(|| remaining.last()))
        .map(|f| f.path.clone());
    if let Some(next_path) = next {
        active_file.set(Some(next_path.clone()));
        wasm_bindgen_futures::spawn_local(async move {
            editor_island::open_file(&next_path, "").await;
        });
    } else {
        active_file.set(None);
    }
}
```

---

### WR-04: Memory watchdog shutdown window allows new connections to a dying process

**File:** `dashboard/.planning/physproof-studio/src/server/lean_process.rs:237-280`
**Issue:** When the watchdog detects an RSS breach, it sends the LSP `shutdown` message (lines 238-250), then sleeps for 5 seconds (line 254), then kills the process (lines 257-259). During that 5-second window, the process lock is released, so any new WebSocket connection arriving at `get_or_spawn_lean_process` will see a valid process (the `OnceCell` is initialized), increment `ref_count`, take `stdin`/`stdout`, and attempt to communicate with a process that is mid-shutdown. Messages sent to it will be lost or produce errors.

**Fix:** Add a `shutting_down` flag to `LeanProcess` and check it before taking handles:
```rust
// In LeanProcess struct:
shutting_down: bool,

// In watchdog, before sending shutdown:
{
    let mut guard = process.lock().await;
    guard.shutting_down = true;
    if let Some(ref mut stdin) = guard.stdin {
        // send shutdown ...
    }
}

// In handle_lsp_connection, after acquiring the lock:
if guard.shutting_down {
    log::warn!("Lean4 process is shutting down, cannot connect");
    lean_process::decrement_ref_count(&process).await;
    return;
}
```

---

### WR-05: URI transformation uses byte-offset slicing that panics on non-ASCII project paths

**File:** `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs:305-308`
**Issue:** The URI replacement at line 306 slices with `&s[from_prefix.len()..]`. While the current prefix `"file:///project/"` is pure ASCII (so `from_prefix.len()` is a valid UTF-8 byte offset), the `server_prefix` is derived from the project root path. If the project is located at a path containing non-ASCII characters (e.g., `/home/muller/projet`), the `server_prefix` would contain multi-byte UTF-8 characters. `from_prefix.len()` returns byte count, not character count. If used as a slice offset on a string where that byte position falls within a multi-byte character, Rust panics at runtime.

**Fix:** Use `strip_prefix` which is both safe and more idiomatic:
```rust
if let Some(rest) = s.strip_prefix(from_prefix) {
    *s = format!("{}{}", to_prefix, rest);
}
```

---

## Info

### IN-01: Unused `lsp_status` variable in `EditorIsland`

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs:65`
**Issue:** `lsp_status` is extracted from context on line 65 but is never referenced anywhere in the component. It is not used in any Effect, closure, or view. This is dead code that adds a context dependency for no reason.
**Fix:** Remove the unused binding: `// let lsp_status = expect_context::<EditorLspStatus>().0;`

---

### IN-02: `build_project_tree` recreates `RwSignal`s on every re-render, losing expand/collapse state

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/file_tree.rs:84`
**Issue:** `build_project_tree()` is called in the body of the `FileTree` component (line 84). Each `FileTreeEntry::Directory` creates a fresh `RwSignal::new(true)` for its `expanded` field. When the user switches away from the Editor tab and back, the `Sidebar` component conditionally renders `<FileTree />` (sidebar.rs:38), causing `build_project_tree` to run again and create new signals -- resetting all expand/collapse state to the defaults.

**Fix:** Use `StoredValue` or a stable signal to persist the tree across re-renders:
```rust
#[component]
pub fn FileTree() -> impl IntoView {
    let tree = StoredValue::new(build_project_tree());
    // ...
}
```

---

### IN-03: Magic number "/4 files parsed" in status bar

**File:** `dashboard/.planning/physproof-studio/src/client/components/status_bar.rs:67`
**Issue:** The denominator `4` in `format!("{}/4 files parsed", files_parsed.get())` is a hardcoded magic number. If the number of DB files changes, this value becomes silently incorrect. The actual count should be derived from the server-side data or defined as a named constant.

**Fix:** Extract to a constant or derive from data:
```rust
const EXPECTED_DB_FILES: u32 = 4;
format!("{}/{} files parsed", files_parsed.get(), EXPECTED_DB_FILES)
```

---

### IN-04: InfoView shows identical text for Connected and Disconnected/Failed states

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/infoview_island.rs:33-49`
**Issue:** The `Connected` arm (lines 34-37) and the `Disconnected | Failed` arm (lines 39-42) both render the identical string "Move cursor to a tactic to see goals". The user cannot distinguish between a working LSP connection and a failed one from the InfoView panel alone. While the LSP banner and status bar provide separate indicators, the InfoView itself should show a more informative message when the LSP is down.

**Fix:** Differentiate the Disconnected/Failed message:
```rust
LspStatus::Disconnected | LspStatus::Failed => view! {
    <p class="text-text-muted text-[13px] font-normal leading-normal">
        "LSP not connected -- goals unavailable"
    </p>
}.into_any(),
```

---

_Reviewed: 2026-04-09T14:30:00Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
