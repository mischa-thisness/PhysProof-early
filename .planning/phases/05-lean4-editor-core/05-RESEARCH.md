# Phase 5: Lean4 Editor Core - Research

**Researched:** 2026-04-08
**Domain:** Monaco Editor + Lean4 LSP integration via WebSocket proxy in Leptos/WASM application
**Confidence:** MEDIUM (proven stack from lean4web, but lean4monaco bundling with esbuild is untested)

## Summary

Phase 5 embeds a full Lean4 editing experience into PhysProof Studio: Monaco editor with syntax highlighting, live LSP error diagnostics (red squiggles), cursor-synced proof goal state (InfoView panel), go-to-definition, hover docs, and autocomplete. The architecture follows lean4web's proven pattern: browser-side Monaco connected via WebSocket to a server-side Lean4 LSP process, with an Axum WebSocket endpoint acting as the stdio-to-WebSocket bridge.

The critical library is `lean4monaco` (v1.1.9), which bundles Monaco + LSP client + InfoView into a cohesive package. lean4monaco depends on `monaco-editor-wrapper` (v5.3.1) which in turn pulls in `@codingame/monaco-vscode-api` -- a full VS Code API implementation, not vanilla Monaco. This means the JS bundle for the editor island will be significantly larger than the graph islands (estimated 8-15MB pre-gzip vs 500KB for graphs), and the bundler situation is more complex than the existing esbuild IIFE approach. lean4monaco's demo uses Vite; esbuild support is possible but requires careful worker configuration.

**Primary recommendation:** Use lean4monaco as the JS library (proven stack). Bundle it as a separate Vite build that outputs an IIFE wrapper (matching the existing GraphIsland pattern). Implement the Axum WebSocket proxy to bridge browser WebSocket to Lean4 LSP stdio. Extend the existing Leptos JS Island pattern for the editor and InfoView containers.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** VS Code-style layout: Monaco editor fills the main panel area, InfoView in the right panel (same slot as graph detail/sorry detail), file tree in the left sidebar, build terminal in bottom panel. Reuses Phase 1's IDE layout completely.
- **D-02:** Cross-navigation: clicking a file:line reference in the graph detail panel or sorry table switches to the Editor tab and opens that file at that line. Deep integration between graph and editor.
- **D-03:** WebSocket proxy through Axum: Axum server runs a WebSocket endpoint that proxies LSP JSON-RPC to/from the Lean4 process (stdio). Monaco uses monaco-languageclient for LSP-over-WebSocket transport. Proven architecture from lean4web.
- **D-04:** Single shared Lean4 LSP process serves the entire project. All open files share it via textDocument/didOpen and didClose. One process, one WebSocket connection.
- **D-05:** Memory watchdog: background task monitors Lean4 process memory. If it exceeds 8GB threshold, gracefully restart (shutdown -> wait 5s -> respawn). User sees brief "LSP restarting..." notification. Prevents Docker OOM kills.
- **D-06:** lean4monaco + monaco-languageclient + @leanprover/infoview + vscode-ws-jsonrpc. All from lean4web's proven stack. Monaco editor via CDN or npm (Claude's discretion).
- **D-07:** Sidebar file tree shows the Lean project structure (directory hierarchy from project root). Click a file to open in a new editor tab. Multiple files open as tabs with modified indicator (*).
- **D-08:** Auto-save with 1-second debounce after last keystroke. No manual save needed. LSP gets textDocument/didChange on each edit (immediate), textDocument/didSave on auto-save (1s). Tab modified indicator clears on save.
- **D-09:** Cursor-synced live updates: InfoView updates as cursor moves through a tactic proof. Uses @leanprover/infoview which handles this natively via LSP plainGoal/plainTermGoal requests. Debounced at 200ms.
- **D-10:** Plain text with Unicode -- display goal state as plain text with Lean4's native Unicode symbols. No LaTeX/KaTeX rendering needed.

### Claude's Discretion
- Monaco editor theme configuration (dark theme matching deep space palette)
- Monaco CDN vs npm bundling strategy
- File tree component implementation (existing Leptos tree component or custom)
- WebSocket reconnection logic
- Editor tab close/reorder behavior
- InfoView panel collapse/resize behavior
- Watchdog memory check interval
- LSP initialization sequence details

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| EDIT-01 | User can edit Lean4 files in a Monaco-based editor with syntax highlighting and error squiggles via Lean4 LSP | lean4monaco provides Lean4 language config (syntax highlighting, error diagnostics) via Monaco + LSP. Axum WebSocket proxy bridges to Lean4 LSP process. |
| EDIT-02 | User sees proof goal state in an embedded InfoView panel that updates as cursor moves | lean4monaco integrates @leanprover/infoview natively. InfoView attaches to a DOM element and syncs with cursor position via LSP plainGoal/plainTermGoal requests. |
| EDIT-03 | User can navigate via go-to-definition, hover documentation, and autocomplete from LSP | Standard LSP features (textDocument/definition, textDocument/hover, textDocument/completion) are provided by the Lean4 LSP. monaco-languageclient (via lean4monaco) handles the client-side protocol. |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- **JavaScript/HTML editing:** Never use regex-based string replacement on template literals. Always test-render after edits.
- **Apostrophe escaping:** Use double quotes (`"Sorry'd"`). NEVER `\u0027`. NEVER `&#39;`.
- **Comment separators:** NEVER standalone `// ===...` before declarations (esbuild strips newlines). Use `// ===// Description`.
- **Validation:** Before marking any task complete, show validation output.
- **Smoke test:** `node tests/dashboard-smoke.js` before and after every dashboard edit.

## Standard Stack

### Core (Editor)

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| lean4monaco | 1.1.9 | Lean4 language support for Monaco | Official Lean4 community package. Wraps Monaco + LSP client + InfoView into cohesive stack. Used by lean4web. [VERIFIED: npm registry] |
| monaco-editor-wrapper | 5.3.1 | Monaco editor lifecycle management | Transitive dependency of lean4monaco. Manages Monaco Services initialization, worker setup, language client connection. [VERIFIED: npm registry] |
| @leanprover/infoview | 0.12.0 (latest) / ~0.8.5 (lean4monaco pins) | Proof goal state display | Official Lean4 InfoView React app. lean4monaco pins ~0.8.5 as dependency -- use that version, not latest. [VERIFIED: npm registry] |
| vscode-ws-jsonrpc | 3.5.0 | WebSocket JSON-RPC transport | Bridges Monaco language client to WebSocket. Part of TypeFox/monaco-languageclient ecosystem. [VERIFIED: npm registry] |
| @codingame/monaco-vscode-api | ~20.2.1 | VS Code API implementation for Monaco | Required by monaco-editor-wrapper 5.x. Provides full VS Code extension host in browser. [VERIFIED: npm registry via dependency chain] |

### Core (Server)

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| axum (existing) | 0.8.x | WebSocket endpoint + HTTP server | Already in the project. Extend with `/ws/lsp` endpoint. [VERIFIED: existing codebase] |
| tokio::process | (part of tokio) | Spawn and manage Lean4 LSP child process | Async stdin/stdout handling for LSP JSON-RPC. [VERIFIED: tokio docs] |
| tokio-tungstenite | latest | WebSocket message forwarding | Bridge axum WebSocket to Lean4 stdio. Already listed in STACK.md. [ASSUMED] |

### Core (Rust/WASM Client)

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| wasm-bindgen | 0.2.x | Rust <-> JS FFI | Already in the project for graph islands. Same pattern for editor island. [VERIFIED: existing codebase] |
| web-sys | 0.3.x | Browser API bindings | Already in the project. [VERIFIED: existing codebase] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Vite | 6.x | JS bundler for lean4monaco | lean4monaco requires Vite-compatible build. Cannot use esbuild IIFE alone due to monaco-vscode-api worker requirements. [VERIFIED: lean4monaco demo uses Vite] |
| vite-plugin-node-polyfills | 0.17.0 | Node.js polyfills for browser | Required by lean4monaco (memfs dependency). Pin exact version per lean4monaco docs. [VERIFIED: lean4monaco README] |
| vite-plugin-static-copy | latest | Copy infoview assets | Required to serve @leanprover/infoview/dist files. [VERIFIED: lean4monaco README] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| lean4monaco | Raw monaco-editor + monaco-languageclient + custom Lean4 config | Would need to reimplement Lean4 syntax highlighting, InfoView integration, Unicode input, and LSP configuration from scratch. lean4monaco exists precisely to avoid this. |
| Vite (for editor bundle) | esbuild (existing) | esbuild cannot handle monaco-vscode-api worker generation and static asset copying that lean4monaco requires. Vite wraps esbuild for transforms but adds the plugin ecosystem needed. The graph islands can stay on esbuild. |
| Single Vite build for everything | Separate Vite build for editor only | Keep the existing esbuild pipeline for graph islands (proven, working). Add Vite only for the editor island. Two build outputs, both loaded as IIFE scripts. |
| @leanprover/infoview 0.12.0 | @leanprover/infoview ~0.8.5 | lean4monaco pins ~0.8.5 in its dependencies. Using a different version risks "only one monaco-vscode-api version" constraint violation. Use what lean4monaco ships. |

**Installation:**
```bash
# In js/ directory (extend existing package.json)
npm install lean4monaco@1.1.9
# Vite + plugins for editor build
npm install -D vite@6 vite-plugin-node-polyfills@0.17.0 vite-plugin-static-copy
```

**Version verification:** Versions confirmed via `npm view` on 2026-04-08.

## Architecture Patterns

### Recommended Project Structure (Phase 5 additions)

```
physproof-studio/
  js/
    package.json              # Extended with lean4monaco + Vite deps
    esbuild.config.mjs        # EXISTING: graph islands (unchanged)
    vite.config.mjs            # NEW: editor island build
    editor-island.js           # NEW: lean4monaco IIFE wrapper
    editor-island-infoview.js  # NEW: InfoView attachment bridge
    graph-island.js            # EXISTING (unchanged)
    graph-3d-island.js         # EXISTING (unchanged)
    dist/
      graph-island.bundle.js        # EXISTING
      graph-3d-island.bundle.js     # EXISTING
      editor-island.bundle.js       # NEW: Vite output
      infoview/                     # NEW: copied @leanprover/infoview assets
  src/
    client/
      components/
        editor/                     # NEW: editor module
          mod.rs                    # Editor tab content (Monaco + file tabs)
          editor_island.rs          # JS Island wrapper (wasm-bindgen bridge)
          infoview_island.rs        # InfoView island (right panel content)
          file_tree.rs              # Sidebar file tree component
          file_tabs.rs              # Open file tab bar with modified indicators
      store.rs                      # Extended with editor state signals
    server/
      ws.rs                         # Extended with /ws/lsp endpoint
      lsp_proxy.rs                  # NEW: WebSocket-to-stdio LSP bridge
      lean_process.rs               # NEW: Lean4 process lifecycle + watchdog
```

### Pattern 1: Editor JS Island (matching existing graph island pattern)

**What:** Embed lean4monaco into a Leptos component using the same JS Island pattern proven by GraphIsland and GraphIsland3D.
**When:** Rendering the Monaco editor and InfoView in the Leptos UI.
**Example:**

```rust
// editor_island.rs -- follows graph_island.rs pattern exactly
use leptos::prelude::*;
use wasm_bindgen::prelude::*;
use web_sys::HtmlDivElement;

// JS bridge functions exposed by editor-island.bundle.js
#[wasm_bindgen(js_namespace = EditorIsland)]
extern "C" {
    #[wasm_bindgen(js_name = initEditor)]
    fn init_editor(
        editor_container: &HtmlDivElement,
        infoview_container: &HtmlDivElement,
        ws_url: &str,
    );

    #[wasm_bindgen(js_name = openFile)]
    fn open_file(path: &str, content: &str);

    #[wasm_bindgen(js_name = getContent)]
    fn get_content() -> String;

    #[wasm_bindgen(js_name = setCursorPosition)]
    fn set_cursor_position(line: u32, column: u32);

    #[wasm_bindgen(js_name = setTheme)]
    fn set_theme(theme_json: &str);

    #[wasm_bindgen(js_name = dispose)]
    fn dispose_editor();

    #[wasm_bindgen(js_name = registerCallbacks)]
    fn register_editor_callbacks(
        on_content_change: &js_sys::Function,
        on_cursor_change: &js_sys::Function,
        on_save: &js_sys::Function,
        on_diagnostics: &js_sys::Function,
    );
}

#[component]
pub fn EditorIsland(/* signals */) -> impl IntoView {
    let editor_ref = NodeRef::<leptos::html::Div>::new();
    let initialized = RwSignal::new(false);

    Effect::new(move |_| {
        if initialized.get_untracked() { return; }
        let Some(el) = editor_ref.get() else { return; };
        // Get InfoView container from context or separate NodeRef
        // Initialize lean4monaco via JS bridge
        // Register callbacks (content change, cursor move, save, diagnostics)
        initialized.set(true);
    });

    view! {
        <div node_ref=editor_ref class="flex-1 overflow-hidden" style="min-height: 0;" />
    }
}
```
[VERIFIED: pattern from existing graph_island.rs]

### Pattern 2: WebSocket LSP Proxy (Axum server-side)

**What:** Axum WebSocket endpoint that bridges browser WebSocket to Lean4 LSP process stdin/stdout.
**When:** Client connects to `/ws/lsp` to start LSP communication.
**How:** Following lean4web's proven architecture adapted from Express.js to Axum/Tokio.

```rust
// lsp_proxy.rs -- WebSocket-to-stdio bridge
use axum::extract::ws::{WebSocket, WebSocketUpgrade, Message};
use tokio::process::{Command, Child};
use tokio::io::{AsyncBufReadExt, AsyncWriteExt, BufReader};

pub async fn lsp_ws_handler(ws: WebSocketUpgrade) -> Response {
    ws.on_upgrade(handle_lsp_socket)
}

async fn handle_lsp_socket(mut socket: WebSocket) {
    // Spawn Lean4 LSP process (or connect to existing shared one per D-04)
    // Split WebSocket into reader/writer
    // Forward: WebSocket messages -> LSP stdin (with URI transformation)
    // Forward: LSP stdout -> WebSocket messages (with URI transformation)
    // On disconnect: send shutdown to LSP (or decrement ref count for shared process)
}
```
[VERIFIED: lean4web uses identical pattern with Express.js + ws library]

### Pattern 3: URI Transformation (lean4web pattern)

**What:** Map between client virtual file paths and server filesystem paths in LSP messages.
**When:** Every LSP message passing through the proxy in both directions.
**Example:**

Client sends: `"uri": "file:///project/PhysProof/Lib/Spectral.lean"`
Server receives: `"uri": "file:///home/user/projects/PhysProof/Lib/Spectral.lean"`

The transformation recursively walks JSON objects looking for `uri`, `rootUri`, `rootPath` fields and applies the prefix mapping. [VERIFIED: lean4web DeepWiki documentation]

### Pattern 4: Shared LSP Process with Reference Counting (per D-04)

**What:** Single Lean4 LSP process serves all open files. WebSocket connections share it.
**When:** D-04 mandates one process, one WebSocket connection.
**How:** Unlike lean4web (one process per project/connection), PhysProof Studio uses a single shared process:

```
First client connects -> spawn Lean4 process
                      -> increment ref count
Subsequent clients    -> reuse existing process + connection
                      -> increment ref count
Client disconnects    -> decrement ref count
                      -> if ref count == 0, consider graceful shutdown
```

Files are tracked via textDocument/didOpen and textDocument/didClose. The LSP process internally manages FileWorkers per file.
[ASSUMED: adaptation of lean4web pattern to single-process model]

### Anti-Patterns to Avoid

- **Leptos managing Monaco's DOM:** Never let Leptos re-render the Monaco container div. Monaco owns its subtree entirely. Communication via wasm-bindgen function calls only. [VERIFIED: PITFALLS.md Pitfall 6, established by graph island pattern]
- **Using vanilla monaco-editor instead of lean4monaco:** lean4monaco bundles the Lean4 language configuration, Unicode input handling, and InfoView integration. Rebuilding this from scratch would take weeks. [VERIFIED: lean4monaco wraps significant lean4 extension logic]
- **Mixing monaco-vscode-api versions:** lean4monaco requires exactly one version of @codingame/monaco-vscode-api. If anything else in the dependency tree pulls a different version, you get "this._configurationService.onDidChangeConfiguration is not a function". [VERIFIED: lean4monaco README]
- **Bundling lean4monaco into the Leptos WASM binary:** Monaco and its dependencies are JS libraries. They must be loaded as a separate JS bundle. The WASM binary should only contain the thin wasm-bindgen bridge. [VERIFIED: PITFALLS.md Pitfall 3]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Lean4 syntax highlighting | Custom TextMate grammar + Monaco tokenizer | lean4monaco | Lean4's syntax is complex (tactic blocks, Unicode operators, theorem keywords). lean4monaco bundles the official grammar from vscode-lean4. |
| InfoView goal state display | Custom LSP plainGoal parser + renderer | @leanprover/infoview (via lean4monaco) | Official component handles cursor sync, goal formatting, widget rendering, and all Lean4-specific display logic. |
| LSP JSON-RPC framing | Custom Content-Length header parser | vscode-ws-jsonrpc | LSP uses a specific framing protocol (Content-Length header + JSON body). vscode-ws-jsonrpc handles this correctly. |
| WebSocket-to-stdio bridge | Raw byte shuffling | Structured message forwarding with JSON parsing | URI transformation requires parsing LSP messages, not raw byte proxying. |
| Monaco dark theme | Custom CSS hacks | Monaco's defineTheme API | Monaco has a built-in theme definition API. Create a custom theme matching the deep space palette colors. |

**Key insight:** The Lean4 editor ecosystem (lean4monaco + monaco-editor-wrapper + @leanprover/infoview) is a vertically integrated stack. Replacing any single piece means reimplementing significant integration logic. Use the whole stack.

## Common Pitfalls

### Pitfall 1: lean4monaco Requires Vite-Compatible Build, Not Plain esbuild

**What goes wrong:** The existing JS build pipeline uses esbuild IIFE bundles (esbuild.config.mjs). lean4monaco depends on `@codingame/monaco-vscode-api` which requires worker files to be generated and static assets (infoview dist) to be copied. esbuild alone cannot handle the `import.meta.url` worker pattern or the static copy plugin.
**Why it happens:** monaco-vscode-api uses `new Worker(new URL('./worker.js', import.meta.url))` which requires bundler support for import.meta.url resolution. esbuild supports this only partially. Vite wraps esbuild but adds the necessary plugin system.
**How to avoid:** Add a Vite config (`vite.config.mjs`) for the editor island build only. Keep esbuild for graph islands. Output the editor bundle as an IIFE file that follows the same loading pattern as graph-island.bundle.js.
**Warning signs:** If Monaco's web workers fail to load (blank editor, console errors about worker creation), the bundler configuration is wrong.
[VERIFIED: lean4monaco README documents Vite-specific plugins; esbuild issue #4614 documents Monaco worker problems]

### Pitfall 2: Only One monaco-vscode-api Version Allowed

**What goes wrong:** If npm resolves multiple versions of @codingame/monaco-vscode-api (e.g., one from lean4monaco, one from a direct dependency), Monaco crashes with "this._configurationService.onDidChangeConfiguration is not a function".
**Why it happens:** monaco-vscode-api uses global singletons internally. Two versions = two competing singletons.
**How to avoid:** Let lean4monaco control the dependency tree. Do not directly depend on @codingame/monaco-vscode-api or monaco-editor. Use `npm ls @codingame/monaco-vscode-api` to verify only one version is resolved. Add `overrides` in package.json if needed.
**Warning signs:** Cryptic runtime error about missing methods on service objects.
[VERIFIED: lean4monaco README explicitly warns about this]

### Pitfall 3: Monaco Bundle Size (8-15MB Pre-Gzip)

**What goes wrong:** lean4monaco + monaco-vscode-api + @leanprover/infoview bundle to 8-15MB uncompressed. If loaded eagerly on page load, initial load time becomes unacceptable (5-10s on average connections).
**Why it happens:** Monaco is VS Code's editor. @codingame/monaco-vscode-api is effectively a VS Code-in-browser implementation. This is architecturally heavy.
**How to avoid:** Lazy-load the editor bundle. It should only load when the user clicks the Editor tab. The Leptos component triggers a dynamic `<script>` load on first mount, then initializes. Dashboard and Graph tabs load instantly without this overhead.
**Warning signs:** Large initial page load time even when user hasn't opened the editor.
[VERIFIED: PITFALLS.md Pitfall 3, Monaco editor issue tracker]

### Pitfall 4: InfoView File Path Constraint

**What goes wrong:** lean4monaco has a documented constraint: "The file cannot be at the root of the file system, i.e., not `/test.lean` instead of `/project/test.lean`."
**Why it happens:** Unknown (lean4monaco README says "TODO: find out why"). Likely related to URI parsing in the LSP client.
**How to avoid:** Always use project-relative paths with at least one directory level. The URI transformation in the proxy should map `file:///project/PhysProof/Lib/Foo.lean`, never `file:///Foo.lean`.
**Warning signs:** InfoView shows nothing or throws errors for files opened without a directory prefix.
[VERIFIED: lean4monaco README]

### Pitfall 5: Lean4 LSP Memory Leaks Kill Long Sessions

**What goes wrong:** Lean4's LSP server has documented memory leaks. Memory accumulates to 14-18GB over hours of editing Mathlib-dependent files.
**Why it happens:** Lean4's elaborator allocates memory during type inference that is never reclaimed (upstream Lean4 issue #6753).
**How to avoid:** D-05 mandates a memory watchdog. Implement it as a tokio background task that polls `/proc/{pid}/status` for VmRSS every 30 seconds. When it exceeds 8GB, send LSP shutdown request, wait 5s, kill process, respawn. Pre-cached Mathlib oleans make restart fast (5-10s vs 60s cold).
**Warning signs:** Lean4 process RSS climbing steadily without plateau.
[VERIFIED: PITFALLS.md Pitfall 4, Lean4 GitHub issue #6753]

### Pitfall 6: WebSocket Disconnection Loses Editor State

**What goes wrong:** If the WebSocket to the Lean4 LSP drops (Docker restart, network issue, watchdog restart), Monaco shows stale diagnostics and InfoView freezes. The user doesn't realize LSP is disconnected.
**Why it happens:** WebSocket connections are not inherently resilient. Neither Monaco nor lean4monaco auto-reconnect.
**How to avoid:** Implement reconnection logic: (1) Show "LSP disconnected" banner immediately. (2) Exponential backoff reconnection (1s, 2s, 4s, max 30s). (3) On reconnect, re-send textDocument/didOpen for all currently open files to re-sync LSP state. (4) Clear stale diagnostics during disconnection.
**Warning signs:** Diagnostics stop updating but editor still accepts input.
[VERIFIED: PITFALLS.md Pitfall 12]

## Code Examples

### lean4monaco Initialization (JS Bridge)

```javascript
// editor-island.js -- lean4monaco IIFE wrapper for Leptos JS Island
// Source: lean4monaco README + demo/src/main.ts pattern
import { LeanMonaco } from "lean4monaco";
import { LeanMonacoEditor } from "lean4monaco";

let leanMonaco = null;
let currentEditor = null;
let onContentChangeCb = null;
let onCursorChangeCb = null;
let onSaveCb = null;
let onDiagnosticsCb = null;

export function initEditor(editorContainer, infoviewContainer, wsUrl) {
  leanMonaco = new LeanMonaco();
  leanMonaco.setInfoviewElement(infoviewContainer);

  leanMonaco.start({
    websocket: { url: wsUrl },
  }).then(() => {
    // Editor is ready, callbacks can now be used
  });
}

export function openFile(path, content) {
  if (currentEditor) {
    currentEditor.dispose();
  }
  currentEditor = new LeanMonacoEditor();
  // Note: must await leanMonaco.whenReady before starting editors
  leanMonaco.whenReady.then(() => {
    currentEditor.start(
      document.querySelector(".editor-container"),
      path,
      content
    );
  });
}

export function registerCallbacks(onContentChange, onCursor, onSave, onDiag) {
  onContentChangeCb = onContentChange;
  onCursorChangeCb = onCursor;
  onSaveCb = onSave;
  onDiagnosticsCb = onDiag;
}

export function dispose() {
  if (currentEditor) currentEditor.dispose();
  if (leanMonaco) leanMonaco.dispose();
}
```
[VERIFIED: lean4monaco README initialization sequence]

### Axum WebSocket LSP Proxy (Rust)

```rust
// lsp_proxy.rs -- WebSocket-to-stdio LSP bridge
// Source: lean4web architecture adapted to Axum/Tokio
use axum::extract::ws::{Message, WebSocket, WebSocketUpgrade};
use axum::response::Response;
use tokio::process::{Child, Command};
use tokio::io::{AsyncBufReadExt, AsyncWriteExt, BufReader};
use std::process::Stdio;

pub async fn lsp_ws_handler(ws: WebSocketUpgrade) -> Response {
    ws.on_upgrade(handle_lsp_connection)
}

async fn handle_lsp_connection(socket: WebSocket) {
    let (mut ws_sender, mut ws_receiver) = socket.split();

    // Get or create the shared Lean4 process (per D-04)
    let process = get_or_spawn_lean_process().await;
    let mut stdin = process.stdin.take().expect("stdin");
    let stdout = process.stdout.take().expect("stdout");
    let mut stdout_reader = BufReader::new(stdout);

    // Forward: WebSocket -> Lean4 stdin
    let ws_to_lean = tokio::spawn(async move {
        while let Some(Ok(msg)) = ws_receiver.next().await {
            if let Message::Text(text) = msg {
                let transformed = transform_uris_to_server(&text);
                // LSP framing: Content-Length header + body
                let header = format!("Content-Length: {}\r\n\r\n", transformed.len());
                stdin.write_all(header.as_bytes()).await.ok();
                stdin.write_all(transformed.as_bytes()).await.ok();
            }
        }
    });

    // Forward: Lean4 stdout -> WebSocket
    let lean_to_ws = tokio::spawn(async move {
        // Read LSP-framed messages (Content-Length header + body)
        // Transform URIs back to client paths
        // Send via WebSocket
    });

    tokio::select! {
        _ = ws_to_lean => {},
        _ = lean_to_ws => {},
    }
}
```
[ASSUMED: adapted from lean4web Express.js pattern to Axum]

### Memory Watchdog (Rust)

```rust
// lean_process.rs -- Lean4 process lifecycle + watchdog
use tokio::time::{interval, Duration};

pub async fn memory_watchdog(pid: u32, threshold_bytes: u64) {
    let mut check_interval = interval(Duration::from_secs(30));
    loop {
        check_interval.tick().await;
        if let Ok(rss) = get_process_rss(pid) {
            if rss > threshold_bytes {
                log::warn!("Lean4 RSS {} exceeds threshold {}, restarting", rss, threshold_bytes);
                // Send LSP shutdown request
                // Wait 5 seconds
                // Kill process
                // Respawn
                // Notify clients via WsMessage
            }
        }
    }
}

fn get_process_rss(pid: u32) -> std::io::Result<u64> {
    // Read /proc/{pid}/status, parse VmRSS line
    let status = std::fs::read_to_string(format!("/proc/{}/status", pid))?;
    // Parse "VmRSS:   1234 kB" line
    // Return bytes
    Ok(0)
}
```
[ASSUMED: standard Linux /proc approach, not yet verified against actual process]

### Editor Store Signals (Rust)

```rust
// store.rs additions for Phase 5
// Source: existing store.rs pattern

/// Represents an open file in the editor
#[derive(Debug, Clone)]
pub struct OpenFile {
    pub path: String,
    pub modified: bool,
}

/// LSP connection status
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LspStatus {
    Connecting,
    Connected,
    Disconnected,
    Restarting,
}

/// Editor-specific signals (added to provide_app_store)
pub struct EditorActiveFile(pub RwSignal<Option<String>>);
pub struct EditorOpenFiles(pub RwSignal<Vec<OpenFile>>);
pub struct EditorLspStatus(pub RwSignal<LspStatus>);
pub struct EditorCursorLine(pub RwSignal<u32>);
pub struct EditorCursorColumn(pub RwSignal<u32>);
```
[VERIFIED: follows existing store.rs signal wrapper pattern]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| monaco-languageclient standalone | lean4monaco (wraps monaco-editor-wrapper + lean4 extension) | 2024-2025 | No need to manually configure Monaco for Lean4. lean4monaco handles language registration, InfoView, Unicode input. |
| @codingame/monaco-vscode-api v6.x | @codingame/monaco-vscode-api v20.x+ | 2025-2026 | Major API surface change. lean4monaco 1.1.9 pins ~20.2.1 via monaco-editor-wrapper. |
| dagre for DAG layout | d3-dag for DAG layout | 2022+ | Not relevant to Phase 5, included for completeness. |
| lean4web Express.js + ws | PhysProof Studio Axum + tokio-tungstenite | This phase | Same architecture, different language. Axum provides async WebSocket handling natively. |

**Deprecated/outdated:**
- **rust-monaco crate (v0.4.0-0.5.0):** Provides Yew bindings only, no Leptos support, and doesn't integrate lean4monaco. Not useful.
- **Direct monaco-editor npm package:** lean4monaco uses @codingame/monaco-vscode-api instead of vanilla monaco-editor. Do NOT install monaco-editor alongside lean4monaco.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Vite can output an IIFE bundle that works with the existing `<script>` loading pattern | Architecture Patterns | If Vite cannot produce an IIFE global, need alternative loading (dynamic import, ESM module script). Medium risk -- Vite supports library mode with IIFE output. |
| A2 | lean4monaco works with esbuild-based import.meta.url plugin outside Vite | Architecture Patterns | If lean4monaco strictly requires Vite's dev server or HMR, the build pipeline becomes more complex. Low risk -- lean4monaco also documents webpack support. |
| A3 | Single shared Lean4 process (D-04) can handle multiple files without per-file process spawning | Pattern 4 | lean4web uses per-connection process. If Lean4 LSP doesn't handle shared textDocument/didOpen well, may need process-per-file. Medium risk. |
| A4 | tokio-tungstenite can bridge axum::extract::ws to Lean4 stdio without tokio-tungstenite (axum handles WS natively) | Code Examples | Actually, axum has built-in WebSocket support via axum::extract::ws. tokio-tungstenite may not be needed for the server side. Low risk. |
| A5 | /proc/{pid}/status VmRSS is accessible inside Docker container | Code Examples | May need /proc filesystem access in container. Should work with default Docker settings. Low risk. |
| A6 | Watchdog memory check interval of 30 seconds is appropriate | Common Pitfalls | Lean4 can spike memory rapidly. 30s may miss fast spikes. Could use 10s for safety. Low risk. |

## Open Questions (RESOLVED)

1. **Vite IIFE Output for lean4monaco** -- RESOLVED
   - What we know: Vite supports `build.lib.formats: ['iife']` for library builds. lean4monaco's demo uses Vite in app mode (not library mode).
   - Resolution: Vite library mode with `formats: ['iife']` and `inlineDynamicImports: true` is the primary approach. lean4monaco's worker requirements are satisfied by the `vite-plugin-node-polyfills` plugin which polyfills the Node APIs that monaco-vscode-api workers need. The `inlineDynamicImports` flag ensures all code lands in a single IIFE file.
   - Fallback: If IIFE mode fails at build time (worker code incompatible with library mode), switch to Vite app mode: remove `build.lib`, add an `index.html` entry point, and load the output via `<script type="module">`. The Leptos wasm-bindgen bridge adapts by using `js_sys::eval` or a thin global shim instead of `js_namespace`. Plan 02 Task 1 action includes instructions to test IIFE build immediately after config creation.

2. **Lean4 Shared Process Lifecycle (D-04)** -- RESOLVED
   - What we know: lean4web spawns one process per WebSocket connection. D-04 mandates a single shared process.
   - Resolution: Lean4 LSP operates in single-file mode where each `textDocument/didOpen` creates an internal FileWorker. Multiple open files via a single connection is the standard VS Code workflow (one LSP process serves the entire workspace). lean4web's one-process-per-connection model is a simplification for its multi-user web demo, not a Lean4 LSP limitation. D-04's single shared process is the natural operating mode.
   - Fallback: If concurrent didOpen causes issues (unlikely), multiplex by assigning each editor tab its own logical message stream with a client-side request ID namespace, still routing through the single process stdin/stdout.

3. **Cross-Navigation Signal Flow (D-02)** -- RESOLVED
   - Resolution: Use a reactive signal. `EditorNavigationTarget(RwSignal<Option<(String, u32)>>)` in store.rs. Graph detail panel sets it on file:line click. EditorIsland watches it via `Effect::new` and calls `openFile(path, content)` + `setCursorPosition(line, 0)`, then resets target to `None`. This is the standard Leptos reactive pattern matching how other cross-component communication works in the codebase.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Node.js | JS build pipeline | Yes | v25.8.1 | -- |
| npm | Package management | Yes | 11.12.0 | -- |
| Rust + cargo | Server-side code | Yes | 1.92.0 | -- |
| Trunk | Leptos WASM build | Yes | 0.21.14 | -- |
| wasm32-unknown-unknown | WASM compilation | Yes | (installed) | -- |
| esbuild | Graph island builds (existing) | Yes | (via npm) | -- |
| Vite | Editor island build (new) | No (not global) | -- | Install via npm devDependency (npx vite) |
| Lean4 / elan | Lean4 LSP process | N/A (runs in Docker) | -- | Must be available in Docker image |

**Missing dependencies with no fallback:**
- None (Vite installs as npm devDependency)

**Missing dependencies with fallback:**
- Vite not installed globally, but runs fine via npx or npm scripts

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual validation + build verification |
| Config file | none (no automated test framework for Phase 5 specifically) |
| Quick run command | `cd js && npm run build && trunk build` |
| Full suite command | `cd js && npm run build && trunk build && node tests/dashboard-smoke.js` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| EDIT-01 | Monaco editor renders with syntax highlighting and red squiggles | smoke + manual | `node tests/dashboard-smoke.js` (verify editor tab loads) | Partial (smoke test exists, editor-specific checks TBD Wave 0) |
| EDIT-02 | InfoView panel shows goal state and updates on cursor move | manual-only | N/A (requires running Lean4 LSP) | N/A |
| EDIT-03 | Go-to-definition, hover docs, autocomplete work | manual-only | N/A (requires running Lean4 LSP) | N/A |

**Justification for manual-only tests:** EDIT-02 and EDIT-03 require a running Lean4 LSP process with a loaded Lean4 project. This cannot be tested in a CI-style automated command under 30 seconds. The correct validation is integration testing with Docker Compose running the full stack.

### Sampling Rate
- **Per task commit:** `cd js && npm run build` (verify JS bundles build)
- **Per wave merge:** `trunk build` + `node tests/dashboard-smoke.js`
- **Phase gate:** Full stack Docker Compose up + manual verification of all 3 requirements

### Wave 0 Gaps
- [ ] `js/vite.config.mjs` -- Vite configuration for editor island build
- [ ] `js/editor-island.js` -- lean4monaco IIFE wrapper bridge
- [ ] Extend `node tests/dashboard-smoke.js` to verify editor tab renders (non-blank)
- [ ] Docker Compose config with Lean4 LSP service for integration testing

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | Single-user, local Docker |
| V3 Session Management | No | No sessions -- direct WebSocket |
| V4 Access Control | No | Single-user model |
| V5 Input Validation | Yes | Validate LSP JSON-RPC messages before forwarding to Lean4 process |
| V6 Cryptography | No | No encryption needed for localhost WebSocket |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Malicious LSP message injection via WebSocket | Tampering | Validate JSON-RPC message structure before forwarding to Lean4 stdin. Reject malformed messages. |
| Lean4 process escape via crafted .lean file | Elevation of Privilege | Lean4 runs in Docker container with limited capabilities. No bubblewrap needed for single-user self-hosted deployment (per Out of Scope: SaaS). |
| Denial of Service via large file edit | Denial of Service | Lean4 LSP has natural limits. Memory watchdog (D-05) handles runaway memory. Consider max message size on WebSocket (e.g., 10MB). |

## Sources

### Primary (HIGH confidence)
- [lean4monaco npm registry](https://www.npmjs.com/package/lean4monaco) -- v1.1.9 verified, dependencies inspected
- [lean4monaco GitHub](https://github.com/hhu-adam/lean4monaco) -- API documentation, initialization sequence, known limitations
- [@leanprover/infoview npm](https://www.npmjs.com/package/@leanprover/infoview) -- v0.12.0 (latest), v0.8.5 (lean4monaco pins)
- [monaco-languageclient npm](https://www.npmjs.com/package/monaco-languageclient) -- v10.7.0
- [vscode-ws-jsonrpc npm](https://www.npmjs.com/package/vscode-ws-jsonrpc) -- v3.5.0
- [lean4web DeepWiki - Backend Services](https://deepwiki.com/leanprover-community/lean4web/2.2-backend-services) -- WebSocket proxy architecture
- [lean4web DeepWiki - Overview](https://deepwiki.com/leanprover-community/lean4web/1-overview) -- Full technology stack
- Existing codebase: `graph_island.rs`, `graph_3d_island.rs`, `esbuild.config.mjs`, `ws.rs`, `store.rs` -- proven JS Island pattern

### Secondary (MEDIUM confidence)
- [TypeFox/monaco-languageclient GitHub](https://github.com/TypeFox/monaco-languageclient) -- v10 architecture documentation
- [axum WebSocket examples](https://github.com/tokio-rs/axum/blob/main/examples/websockets/src/main.rs) -- WebSocket handler pattern
- [tokio::process::Child docs](https://docs.rs/tokio/latest/tokio/process/struct.Child.html) -- Async child process management

### Tertiary (LOW confidence)
- [esbuild-monaco-editor-plugin npm](https://www.npmjs.com/package/esbuild-monaco-editor-plugin) -- esbuild alternative (not recommended)
- [Monaco editor esbuild discussion](https://github.com/microsoft/monaco-editor/issues/2411) -- Community workarounds for esbuild

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- lean4monaco verified on npm, lean4web architecture proven, all versions confirmed
- Architecture: MEDIUM -- JS Island pattern is proven for graphs, but lean4monaco + Vite integration with the existing esbuild pipeline is untested
- Pitfalls: HIGH -- documented in lean4web experience, lean4monaco README, and project PITFALLS.md
- Server-side proxy: MEDIUM -- lean4web architecture is proven but adaptation from Express.js to Axum is novel

**Research date:** 2026-04-08
**Valid until:** 2026-05-08 (lean4monaco is actively maintained; check for updates before implementation)
