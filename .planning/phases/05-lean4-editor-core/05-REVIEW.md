---
phase: 05-lean4-editor-core
reviewed: 2026-04-08T00:00:00Z
depth: standard
files_reviewed: 20
files_reviewed_list:
  - dashboard/.planning/physproof-studio/index.html
  - dashboard/.planning/physproof-studio/js/editor-island.js
  - dashboard/.planning/physproof-studio/js/package.json
  - dashboard/.planning/physproof-studio/js/vite.config.mjs
  - dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/file_tabs.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/file_tree.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/infoview_island.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/lsp_banner.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/mod.rs
  - dashboard/.planning/physproof-studio/src/client/components/layout.rs
  - dashboard/.planning/physproof-studio/src/client/components/mod.rs
  - dashboard/.planning/physproof-studio/src/client/components/sidebar.rs
  - dashboard/.planning/physproof-studio/src/client/components/status_bar.rs
  - dashboard/.planning/physproof-studio/src/client/store.rs
  - dashboard/.planning/physproof-studio/src/main.rs
  - dashboard/.planning/physproof-studio/src/server/lean_process.rs
  - dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs
  - dashboard/.planning/physproof-studio/src/server/mod.rs
  - dashboard/.planning/physproof-studio/src/server/ws.rs
findings:
  critical: 3
  warning: 5
  info: 4
  total: 12
status: issues_found
---

# Phase 05: Code Review Report

**Reviewed:** 2026-04-08T00:00:00Z
**Depth:** standard
**Files Reviewed:** 20
**Status:** issues_found

## Summary

This phase implements the Lean4 editor core: a Monaco/lean4monaco JS island, wasm-bindgen bridge, Leptos UI components (editor, file tree, tabs, InfoView, LSP banner, layout), server-side Lean4 process management, an LSP WebSocket proxy, and the update loop. The overall architecture is sound and well-structured. Three critical issues were found: a hardcoded `ws://` URL that breaks TLS deployments and exposes path info to clients, an unguarded stdout takeover that breaks the shared-process design under concurrent connections, and a Content-Length-based DoS vector in the LSP message reader. Five warnings address logic bugs and correctness issues. Four informational items note code smells and improvement opportunities.

## Critical Issues

### CR-01: Hardcoded plain-text `ws://` URL in Rust — breaks TLS and leaks origin

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs:79`

**Issue:** The LSP WebSocket URL is hardcoded to `ws://localhost:8080/ws/lsp`. This causes two problems:
1. Any deployment behind HTTPS silently fails — browsers block mixed-content (ws:// from https:// pages).
2. The string is compiled into the WASM binary, so every user's browser connects back to `localhost:8080` rather than the actual serving host, meaning the editor is dead in any non-localhost deployment.

**Fix:** Derive the URL from `window.location` at runtime so it works on any host and respects the current scheme:
```rust
// In editor_island.rs — replace the hardcoded constant:
fn build_lsp_ws_url() -> String {
    if let Some(window) = web_sys::window() {
        if let Ok(location) = window.location().href() {
            // Replace http(s):// scheme with ws(s)://
            let ws_scheme = if location.starts_with("https://") { "wss" } else { "ws" };
            if let Ok(host) = window.location().host() {
                return format!("{}://{}/ws/lsp", ws_scheme, host);
            }
        }
    }
    // Fallback for dev only
    "ws://localhost:8080/ws/lsp".to_string()
}

// Then in the Effect:
let ws_url = build_lsp_ws_url();
```

---

### CR-02: Stdout is taken from the shared `LeanProcess` and never returned — second connection gets `None` stdin/stdout

**File:** `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs:69-97`

**Issue:** `handle_lsp_connection` calls `guard.stdin.take()` and `guard.stdout.take()` on the globally shared `LeanProcess`. The design comment says "the process is shared across all WebSocket connections" (D-04), but the code removes stdin/stdout from the process struct for the duration of the connection. The cleanup block at line 191-196 returns `stdin` but explicitly *cannot* return `stdout` because it was moved into a `BufReader` in the spawned task. The consequence:

- The **first** client successfully takes stdout and holds it for the entire session.
- Any **second** client (or a reconnect after the first disconnects) hits the `None` stdout branch (line 85-97) and immediately disconnects, logging "Lean4 process stdout not available".

This completely breaks the shared-process guarantee: only one editor session can ever use the LSP at a time.

**Fix:** The canonical fix for a truly shared LSP is to use a multiplexer (fanout) pattern. Since this is clearly intended as single-session for now, the simpler safe fix is to document the single-client constraint, add a guard that rejects a second connection cleanly, and respawn stdout on reconnect by killing and re-spawning the process:

```rust
// In LeanProcess, add a flag:
is_connected: bool,

// In handle_lsp_connection, before taking stdin/stdout:
{
    let mut guard = process.lock().await;
    if guard.is_connected {
        log::warn!("Second LSP client attempted to connect; rejecting (single-session limit)");
        return;
    }
    guard.is_connected = true;
}

// In cleanup, reset the flag and respawn if stdout is gone:
{
    let mut guard = process.lock().await;
    guard.stdin = Some(stdin);
    guard.is_connected = false;
    // stdout is consumed; respawn on next connect via get_or_spawn
}
// Reset the OnceCell isn't possible with OnceCell; use a Mutex<Option<LeanProcess>> instead.
```

A longer-term fix replaces `OnceCell<Arc<Mutex<LeanProcess>>>` with `Arc<Mutex<Option<LeanProcess>>>` so the process can be torn down and re-created on reconnect.

---

### CR-03: `read_lsp_message` allocates a `vec![0u8; length]` without an upper bound — OOM / DoS

**File:** `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs:241-245`

**Issue:** The LSP message reader parses `Content-Length` from Lean4's stdout and allocates a buffer of exactly that size with no maximum. A malformed or compromised Lean4 process could emit a header like `Content-Length: 10737418240` (10 GB), causing the server to attempt a 10 GB allocation before any data is read. While the threat surface is limited (this reads from a trusted child process's stdout), it can still cause server OOM from a misbehaving or crashing Lean4 process producing garbage output.

**Fix:** Add a sanity cap before allocating:
```rust
const MAX_LSP_MESSAGE_SIZE: usize = 50 * 1024 * 1024; // 50 MB

let length = content_length.ok_or("No Content-Length header in LSP message")?;
if length > MAX_LSP_MESSAGE_SIZE {
    return Err(format!(
        "LSP Content-Length {} exceeds 50MB limit; possible corrupted output",
        length
    ).into());
}
let mut body = vec![0u8; length];
```

---

## Warnings

### WR-01: `setCursorPosition` called before `openFile` resolves — race condition causes cursor jump to wrong position

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs:154-161`

**Issue:** The navigation target effect (line 149-162) spawns `open_file` asynchronously but calls `set_cursor_position` synchronously immediately after spawning. `open_file` is an `async fn` that awaits `leanMonaco.whenReady` and `currentEditor.start(...)`. `set_cursor_position` runs on the JS side synchronously against `currentEditor`, which has not yet been replaced. The cursor jump either silently does nothing (old editor has wrong content) or jumps to the correct line in the old file before the new one loads.

**Fix:** Move `set_cursor_position` into the async block after `open_file` resolves:
```rust
wasm_bindgen_futures::spawn_local(async move {
    open_file(&path_clone, "").await;
    set_cursor_position(line, 0); // Now runs after file is loaded
});
// Remove the synchronous set_cursor_position call outside the async block
```

---

### WR-02: `onDiagnosticsCb` is registered but never called — diagnostics feature is silently dead

**File:** `dashboard/.planning/physproof-studio/js/editor-island.js:13, 246-251`

**Issue:** `onDiagnosticsCb` is stored in module state (line 13), registered via `registerCallbacks` (line 250), and cleared on `dispose` (line 240). However, nothing in the `openFile` function — or anywhere else in the file — ever calls `onDiagnosticsCb(...)`. The lean4monaco library exposes diagnostic events but the hook is never wired up. The Rust side registers a callback (editor_island.rs:124-127) that logs "Editor diagnostics received" — but this log will never appear.

This is a dead code path that silently misrepresents the system's capabilities (the LSP banner only reflects manual LSP status, not actual diagnostics from Lean4).

**Fix:** Wire up the lean4monaco diagnostics event. Add to `openFile` after editor options are set:
```javascript
// Register diagnostics listener (lean4monaco API -- check actual event name)
if (leanMonaco && leanMonaco.onDiagnostics) {
    leanMonaco.onDiagnostics((diags) => {
        if (onDiagnosticsCb) onDiagnosticsCb(diags);
    });
}
```

---

### WR-03: Closing the active tab reads stale `open_files` after mutation

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/file_tabs.rs:54-73`

**Issue:** In `on_close_click`, the code:
1. Calls `open_files.update(|files| files.retain(...))` — removes the closed file (line 57-59)
2. Then reads `open_files.get_untracked()` to find the next tab to activate (line 63)

In Leptos reactive semantics, `update` is synchronous, so `get_untracked()` on line 63 correctly reads the post-mutation state. However, the subsequent `active_file.set(Some(next_path.clone()))` on line 65 triggers a reactive update, and `editor_island::open_file` is spawned for `next_path`. If `next_path` is not in `open_files` at that moment (impossible given the logic) or if the user rapidly closes multiple tabs during the async `openFile` call, the async `openFile` for the activated tab may race against further close events. The deeper issue is that `open_files.get_untracked()` on line 63 is called outside the `update` closure (line 57), meaning two separate reactive writes occur — `.update(retain)` then `.set(Some(...))` — which could cause a double render.

More critically, the `remaining.first()` on line 63 picks the *new* first file, which may not be the visually adjacent tab the user expects (e.g., if the active tab was in the middle).

**Fix:** Pick the tab adjacent to the one being closed, not the first remaining:
```rust
// Before the update, find the index of the closing path
let files_before = open_files.get_untracked();
let closing_idx = files_before.iter().position(|f| f.path == closing_path);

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

### WR-04: LSP proxy drops the write-lock on `project_data` during a `5s` blocking sleep — starves all other readers

**File:** `dashboard/.planning/physproof-studio/src/server/lean_process.rs:251-259`

**Issue:** In `memory_watchdog`, the code at lines 238-250 acquires `process.lock().await` to send the shutdown message (releasing it at end of block), then calls `tokio::time::sleep(Duration::from_secs(5)).await` (line 254), then re-acquires the lock to kill the process (line 257-259). This is actually correctly implemented — the lock is released before the sleep. However, during those 5 seconds the Lean4 process is shutting down while the `stdin`/`stdout` are still in `guard.stdin`/`guard.stdout`, and any LSP WebSocket connection that calls `get_or_spawn_lean_process` during that window will successfully increment `ref_count` and immediately try to take `stdin`/`stdout`, getting valid handles to a process that is mid-shutdown.

**Fix:** Set a `shutting_down: bool` flag in `LeanProcess` before the sleep and check it in `get_or_spawn_lean_process`:
```rust
// In LeanProcess:
shutting_down: bool,

// In watchdog, before the sleep:
{
    let mut guard = process.lock().await;
    guard.shutting_down = true;
    // send shutdown msg ...
}

// In handle_lsp_connection:
{
    let guard = process.lock().await;
    if guard.shutting_down {
        log::warn!("LSP process is shutting down, rejecting connection");
        lean_process::decrement_ref_count(&process).await;
        return;
    }
}
```

---

### WR-05: `transform_uris_to_server` uses byte-offset slicing on a `&str` that may contain multi-byte UTF-8

**File:** `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs:305-308`

**Issue:** The URI replacement at line 306-308 slices the string with `&s[from_prefix.len()..]`. `from_prefix` is always ASCII (`"file:///project/"` etc.), so `from_prefix.len()` is a valid byte offset. However, if `from_prefix` ever contained non-ASCII characters (e.g., a project path with Unicode), this would panic with a byte-boundary error. While the current prefixes are ASCII-safe, this is a latent correctness issue that will cause a panic if the project is ever located in a path with non-ASCII characters (e.g., `/home/müller/project`).

**Fix:** Use `strip_prefix` directly on the String to avoid manual offset arithmetic:
```rust
if let Some(rest) = s.strip_prefix(from_prefix) {
    *s = format!("{}{}", to_prefix, rest);
}
```
This is both safer (no byte-offset slicing) and more readable. The `starts_with` check on line 305 is then redundant and can be removed.

---

## Info

### IN-01: `_lsp_status` signal is read but unused in `EditorIsland` — LspStatus is never updated from the server

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs:65`

**Issue:** `_lsp_status` is extracted from context with a leading underscore (indicating intentionally unused), but no code anywhere in the editor components updates `EditorLspStatus` based on `WsMessage::LspRestarting` or `WsMessage::LspConnected` from the server's WebSocket. The LSP banner and status bar both read `EditorLspStatus`, but it is initialized to `LspStatus::Connecting` (store.rs:242) and never changes, so the banner will never show and the status bar will always read "Connecting to Lean4 LSP...".

**Fix:** In the WebSocket message handler (wherever `WsMessage` is deserialized on the client side), add arms for `lsp_restarting` and `lsp_connected` that update `EditorLspStatus`. Also wire up lean4monaco's connection lifecycle callbacks in `initEditor` to update the signal.

---

### IN-02: `build_project_tree` creates `RwSignal`s during a non-reactive context — potential Leptos signal leak

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/file_tree.rs:36, 43`

**Issue:** `build_project_tree()` is called from `FileTree`'s body (line 84), which is a reactive component. The function creates `RwSignal::new(true)` for each directory's `expanded` state (lines 36, 43). Leptos signals created inside a `view!` body rather than via a stable `create_rw_signal` / `RwSignal::new` at the component root are recreated on every render. Because `FileTree` can re-render when `active_tab` changes (sidebar.rs:35), `build_project_tree()` will be called again each time the Editor tab is activated, creating fresh signals with `expanded: true`, discarding the user's expand/collapse state.

**Fix:** Move `build_project_tree()` call to before the `view!` macro at the component root level and store the tree in a signal or `StoredValue` so it survives re-renders:
```rust
#[component]
pub fn FileTree() -> impl IntoView {
    // Build tree once per component lifetime (not per render)
    let tree = store_value(build_project_tree());

    view! {
        <div ...>
            {tree.get_value().into_iter().map(|entry| ...)}
        </div>
    }
}
```

---

### IN-03: `status_bar.rs` hardcodes "/4 files parsed" — stale magic number

**File:** `dashboard/.planning/physproof-studio/src/client/components/status_bar.rs:67`

**Issue:** The status bar renders `format!("{}/4 files parsed", files_parsed.get())`. The `4` is a hardcoded magic number that will silently become incorrect as the project adds or removes Lean files. If the DB file count changes, the denominator will be wrong.

**Fix:** Either derive the total from the DB, or at minimum extract it as a named constant:
```rust
// In store.rs or a constants module:
pub const PROJECT_FILE_COUNT: u32 = 4;

// In status_bar.rs:
format!("{}/{} files parsed", files_parsed.get(), crate::client::store::PROJECT_FILE_COUNT)
```

---

### IN-04: `graph-island.bundle.js` loaded without `defer` — blocks HTML parsing

**File:** `dashboard/.planning/physproof-studio/index.html:10`

**Issue:** The first script tag `<script src="/js/dist/graph-island.bundle.js">` has no `defer` or `async` attribute, while the other two bundles use `defer`. A large JS bundle loaded without `defer` blocks HTML parsing until the script is downloaded and executed. The WASM Trunk build already handles load ordering, but the non-deferred script will delay the time-to-first-paint.

**Fix:** Add `defer` to match the other script tags:
```html
<script defer src="/js/dist/graph-island.bundle.js"></script>
```

---

_Reviewed: 2026-04-08T00:00:00Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
