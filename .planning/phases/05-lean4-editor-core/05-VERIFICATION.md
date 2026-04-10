---
phase: 05-lean4-editor-core
verified: 2026-04-08T00:00:00Z
status: gaps_found
score: 2/3 roadmap success criteria verified (SC3 needs human; SC1+SC2 blocked by client compile error)
gaps:
  - truth: "User can open and edit Lean4 files in a Monaco-based editor with syntax highlighting and red squiggles on errors from the Lean4 LSP"
    status: partial
    reason: "Client WASM crate does not compile: `open_file` wasm-bindgen extern is private, preventing file_tree.rs and file_tabs.rs from calling it. Editor cannot open files at all until this is fixed."
    artifacts:
      - path: "dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs"
        issue: "wasm_bindgen extern `async fn open_file` declared without `pub`, making it private. file_tree.rs:143 and file_tabs.rs:50,67 call `editor_island::open_file(...)` and fail to compile."
      - path: "dashboard/.planning/physproof-studio/js/dist/editor-island.bundle.js"
        issue: "Editor JS bundle is not built in this environment. Gitignored as build artifact; requires `npm install` + `npx vite build` to produce. lean4monaco is not installed in node_modules (gitignored). package-lock.json proves the dependency is pinned at 1.1.9 but node_modules must be populated by `npm install` at deploy time."
    missing:
      - "Fix `open_file` visibility: add `pub` to the extern fn declaration, OR wrap it in a pub function `pub async fn open_file_js(...)` that calls the private extern."
  - truth: "User sees proof goal state in an InfoView panel that updates as the cursor moves through a tactic proof"
    status: partial
    reason: "EditorLspStatus signal is initialized to LspStatus::Connecting and never updated from server WebSocket messages. Per REVIEW.md IN-01: no code in the editor components handles WsMessage::LspRestarting or WsMessage::LspConnected to update the signal. InfoView panel exists with id=infoview-container but the LSP status never transitions to Connected, so the status bar always reads 'Connecting to Lean4 LSP...' and the banner state is stuck. Additionally, onDiagnosticsCb is registered but never wired to lean4monaco diagnostic events (REVIEW.md WR-02)."
    artifacts:
      - path: "dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs"
        issue: "EditorLspStatus context extracted but variable prefixed with `_`, indicating unused. LSP status transitions (Connected, Restarting) from server never drive this signal."
    missing:
      - "Wire WsMessage::LspRestarting and WsMessage::LspConnected from the WebSocket handler to update EditorLspStatus signal."
      - "Wire lean4monaco connection lifecycle callbacks in initEditor() to update LSP status."
deferred: []
human_verification:
  - test: "With Docker Compose running, open a .lean file in the editor. Verify Monaco displays the file with syntax highlighting (keywords in purple, types in cyan, etc.) and red squiggles appear on introduced syntax errors."
    expected: "Lean4 file opens in Monaco editor; keywords colored per physproof-deep-space theme; introducing `theorem foo : 1 = 2 := sorry` shows no errors; introducing `#check (1 : Nat).foo` shows a red squiggle."
    why_human: "Requires live Lean4 LSP process, built Mathlib oleans, Monaco editor in real browser DOM, and WebSocket connection through the Axum proxy."
  - test: "With Docker Compose running, move cursor through a tactic proof block. Verify InfoView panel updates to show current proof goals."
    expected: "In a tactic proof, placing cursor on each tactic line updates the Goals panel in the right panel with the current goal state."
    why_human: "Requires live LSP with TextDocumentPositionParams notification and lean4monaco InfoView rendering."
  - test: "With Docker Compose running, Ctrl+Click on a declaration name to trigger go-to-definition. Verify file opens at the definition line."
    expected: "Ctrl+click on an imported name navigates to the definition site; autocomplete dropdown appears after typing partial names; hover shows documentation."
    why_human: "Requires live LSP responding to textDocument/definition and textDocument/hover requests."
---

# Phase 05: Lean4 Editor Core Verification Report

**Phase Goal:** Users can edit Lean4 files in an embedded editor with full LSP support -- syntax highlighting, live error diagnostics, and proof goal state display
**Verified:** 2026-04-08T00:00:00Z
**Status:** gaps_found
**Re-verification:** No -- initial verification

## Goal Achievement

### Observable Truths (Roadmap Success Criteria)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| SC1 | User can open and edit Lean4 files in a Monaco-based editor with syntax highlighting and red squiggles on errors from the Lean4 LSP | PARTIAL | All components exist and are wired structurally. Client WASM does not compile: `open_file` extern is private (3 E0603 errors in file_tree.rs and file_tabs.rs). Server compiles cleanly. JS bundle source is complete but bundle is not built in this env (gitignored build artifact, requires `npm install && npx vite build`). |
| SC2 | User sees proof goal state in an InfoView panel that updates as the cursor moves through a tactic proof | PARTIAL | InfoViewIsland exists with correct `id="infoview-container"` div for lean4monaco discovery. Wasm-bindgen bridge sets up cursor callbacks. However, EditorLspStatus is never updated from server WsMessage variants -- the status is permanently stuck at Connecting. |
| SC3 | User can navigate via go-to-definition (click to jump), hover documentation, and autocomplete suggestions from the LSP | ? HUMAN | EDIT-03 is entirely LSP-dependent. The wasm-bindgen bridge is wired; lean4monaco provides go-to-def/hover/autocomplete via LSP. Behavioral verification requires a live Docker environment. |

**Score: 0/3 roadmap SC verified automatically** (SC1+SC2 have blocking gaps; SC3 requires human)

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `dashboard/.planning/physproof-studio/src/server/lean_process.rs` | Lean4 process lifecycle: spawn, shutdown, restart, memory watchdog | VERIFIED | 362 lines. Contains `LeanProcess` struct, `get_or_spawn_lean_process`, `memory_watchdog`, `get_process_rss`, `shutdown_process`. |
| `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs` | WebSocket-to-stdio LSP bridge | VERIFIED | Contains `lsp_ws_handler`, `handle_lsp_connection`, `read_lsp_message`, `transform_uris_to_server`, `transform_uris_to_client`. 10MB max_message_size set. |
| `dashboard/.planning/physproof-studio/src/server/ws.rs` | Extended WsMessage with LspRestarting and LspConnected | VERIFIED | Both variants present at lines 64 and 68. |
| `dashboard/.planning/physproof-studio/js/vite.config.mjs` | Vite IIFE build config for EditorIsland | VERIFIED | Contains `name: "EditorIsland"`, `formats: ["iife"]`, `nodePolyfills`, `viteStaticCopy`, `emptyOutDir: false`. |
| `dashboard/.planning/physproof-studio/js/editor-island.js` | lean4monaco bridge with 7 interop functions | VERIFIED | All 7 functions present (`initEditor`, `openFile`, `getContent`, `setCursorPosition`, `dispose`, `registerCallbacks`, `getEditorInstance`). PhysProof deep-space theme, 1s auto-save debounce, 200ms cursor debounce. |
| `dashboard/.planning/physproof-studio/js/package.json` | npm deps including lean4monaco and Vite | VERIFIED | lean4monaco@1.1.9 in dependencies; vite@^6.0.0 in devDependencies; `build:editor` and `build:all` scripts present. |
| `dashboard/.planning/physproof-studio/js/dist/editor-island.bundle.js` | Built editor IIFE bundle | NOT BUILT | Directory is gitignored; package-lock.json confirms lean4monaco@1.1.9 is pinned. Bundle must be built with `npm install && npm run build:editor`. Not a gap -- intentional build artifact, but deployment must build it. |
| `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs` | wasm-bindgen bridge to lean4monaco | STUB | File exists, wasm-bindgen externs defined. `open_file` extern is private (`async fn open_file`, no `pub`). file_tree.rs and file_tabs.rs call `editor_island::open_file` causing 3 compile errors. |
| `dashboard/.planning/physproof-studio/src/client/components/editor/infoview_island.rs` | InfoView panel component | VERIFIED | Contains `InfoViewIsland` with `id="infoview-container"` div. LSP-aware empty state. |
| `dashboard/.planning/physproof-studio/src/client/components/editor/file_tree.rs` | Recursive directory tree for sidebar | VERIFIED (structurally) | Contains `FileTree` with `FileTreeEntry` enum, chevron toggles, hardcoded PhysProof project tree. Noted: build_project_tree() called inside view body (REVIEW IN-02). |
| `dashboard/.planning/physproof-studio/src/client/components/editor/file_tabs.rs` | Horizontal tab bar with modified indicators | VERIFIED (structurally) | Contains `EditorFileTabs` with active border, modified (*) indicator, close button. |
| `dashboard/.planning/physproof-studio/src/client/components/editor/lsp_banner.rs` | Conditional LSP disconnect/restart banner | VERIFIED | Contains `LspStatusBanner` with pulse animation for Disconnected and Restarting states, role=alert. |
| `dashboard/.planning/physproof-studio/src/client/store.rs` | 6 editor state signals | VERIFIED | `EditorActiveFile`, `EditorOpenFiles`, `EditorLspStatus`, `EditorCursorLine`, `EditorCursorColumn`, `EditorNavigationTarget` all defined and provided via `provide_context`. |
| `dashboard/.planning/physproof-studio/src/client/components/layout.rs` | Layout routing Editor tab to editor components | VERIFIED | Imports `EditorIsland` from `components::editor`; replaces placeholder with full editor layout; `InfoViewIsland` wired to right panel at line 358. |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `lsp_proxy.rs` | `lean_process.rs` | `get_or_spawn_lean_process()` | WIRED | Line 57 in lsp_proxy.rs calls `lean_process::get_or_spawn_lean_process`. |
| `main.rs` | `lsp_proxy.rs` | Axum Router `/ws/lsp` route | WIRED | Line 82: `.route("/ws/lsp", get(lsp_proxy::lsp_ws_handler))`. |
| `editor_island.rs` | `js/editor-island.js` | `wasm_bindgen(js_namespace = EditorIsland)` | WIRED | Line 26: `#[wasm_bindgen(js_namespace = EditorIsland)]`. |
| `editor-island.js` | `infoview-container DOM element` | `document.getElementById("infoview-container")` inside `initEditor` | WIRED | Line 107 in editor-island.js. |
| `layout.rs` | `components::editor` | `use crate::client::components::editor` | WIRED | Line 29 imports `EditorIsland`, `EditorFileTabs`, `EditorEmptyState`, `LspStatusBanner`. |
| `store.rs` | `editor_island.rs` | `EditorNavigationTarget` signal consumed | WIRED | `EditorNavigationTarget` consumed at editor_island.rs:68; navigation Effect at lines 149-162. |
| `sidebar.rs` | `FileTree` | `use crate::client::components::editor::FileTree` | WIRED | Line 9 import; FileTree rendered at line 39. |
| `file_tree.rs` | `editor_island::open_file` | direct call | BROKEN | `editor_island::open_file` is private; causes E0603 compile error at file_tree.rs:143. |
| `file_tabs.rs` | `editor_island::open_file` | direct calls | BROKEN | Same private function; E0603 at file_tabs.rs:50 and file_tabs.rs:67. |
| `EditorLspStatus` signal | WsMessage::LspRestarting / LspConnected | WebSocket message handler | NOT WIRED | Server emits LspRestarting and LspConnected variants (ws.rs:64,68) but no client code updates the EditorLspStatus signal from these messages. Signal stays permanently at Connecting. |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `editor_island.rs` (EditorIsland) | `nav_target` / `EditorNavigationTarget` | Set by graph/sorry table interactions via store | Signal exists; no test of actual cross-nav data | WIRED (structurally) |
| `infoview_island.rs` (InfoViewIsland) | `lsp_status` / `EditorLspStatus` | Expected from server WsMessage | Server emits but client never reads → stuck at Connecting | DISCONNECTED |
| `status_bar.rs` | `cursor_line`, `cursor_col` | Monaco `onDidChangeCursorPosition` via JS callback | Callback registered; requires live editor | WIRED (structurally) |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Server feature compiles | `cargo check --features server` | `Finished dev profile` | PASS |
| Client feature compiles | `cargo check --features client` | 6 errors: 3x E0603 (open_file private), 3x pre-existing E0277/E0599 in search_bar.rs (Phase 3 regression) | FAIL (Phase 5 introduced 3 new errors) |
| editor-island.js has all 7 functions | `grep "export function" editor-island.js` | 7 exports found | PASS |
| lean4monaco in package-lock | python3 parse | lean4monaco@1.1.9 present | PASS |
| /ws/lsp route in main.rs | grep | Found at line 82 | PASS |
| Editor bundle built | `ls js/dist/editor-island.bundle.js` | NOT FOUND (gitignored build artifact) | SKIP (intentional; requires `npm run build:editor`) |

Note: 3 pre-existing E0277/E0599 errors in `search_bar.rs` (Phase 3 commit 3a340867) are NOT Phase 5 regressions. Phase 5 introduced exactly 3 new E0603 errors.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| EDIT-01 | 05-01, 05-02, 05-03 | User can edit Lean4 files in Monaco with syntax highlighting and error squiggles via Lean4 LSP | PARTIAL | Server infrastructure complete and compiles. JS editor-island.js source complete. Leptos client does not compile (open_file private). EditorLspStatus disconnected from server events. |
| EDIT-02 | 05-01, 05-02, 05-03 | User sees proof goal state in embedded InfoView panel | PARTIAL | InfoViewIsland exists with id=infoview-container. Cursor callback wired. EditorLspStatus never updated from server -- stuck at Connecting. |
| EDIT-03 | 05-01, 05-02, 05-03 | User can navigate via go-to-definition, hover documentation, and autocomplete | HUMAN NEEDED | Architecture complete (wasm-bindgen bridge + lean4monaco + /ws/lsp). Requires live LSP + Docker for behavioral verification. |

No orphaned requirements: EDIT-01, EDIT-02, EDIT-03 are the only Phase 5 requirements per REQUIREMENTS.md Traceability table.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `src/client/components/editor/editor_island.rs` | 32 | `async fn open_file` without `pub` -- private wasm_bindgen extern called cross-module | BLOCKER | Client crate fails to compile; file open from tree and tabs is impossible |
| `src/client/components/editor/editor_island.rs` | 65 | `let _lsp_status = ...` -- underscore prefix indicates unused; EditorLspStatus never updated | WARNING | LSP status signal stuck at Connecting; banner never shows; status bar always "Connecting" |
| `js/editor-island.js` | 13,246 | `onDiagnosticsCb` registered but never invoked -- dead callback path | WARNING | Diagnostics feature silently non-functional |
| `src/client/components/editor/editor_island.rs` | 154-161 | `set_cursor_position` called synchronously after async `open_file` spawn -- race condition | WARNING | Cursor jump may target wrong file position during cross-navigation |
| `src/server/lsp_proxy.rs` | 241-245 | `vec![0u8; length]` in read_lsp_message without upper bound | WARNING | Potential OOM if Lean4 process emits garbage Content-Length (REVIEW CR-03) |
| `src/server/lsp_proxy.rs` | 69-97 | stdout.take() from shared process -- second connection gets None stdout | WARNING | Only one concurrent editor session possible (REVIEW CR-02) |
| `src/client/components/editor/editor_island.rs` | 79 | Hardcoded `ws://localhost:8080/ws/lsp` -- breaks TLS and non-localhost deployments | WARNING | Editor LSP dead behind HTTPS or on non-localhost (REVIEW CR-01) |

Note: CR-01 through CR-03 and WR-01 through WR-05 are documented in detail in 05-REVIEW.md.

### Human Verification Required

#### 1. Syntax Highlighting and Error Diagnostics (EDIT-01)

**Test:** With `docker compose up` running and the Vite bundle built (`npm run build:editor` in `dashboard/.planning/physproof-studio/js/`), open a `.lean` file in the Editor tab. Check that Lean4 keywords (`theorem`, `def`, `by`, `sorry`) appear in the physproof-deep-space theme colors (purple for keywords, cyan for types). Introduce a syntax error and confirm a red squiggle appears.
**Expected:** Monaco editor with Lean4 syntax highlighting; LSP-driven red squiggles on errors within 1-2 seconds of typing.
**Why human:** Requires live Lean4 LSP process (lean --server) with Mathlib .olean files loaded, Monaco editor in a real browser DOM, and WebSocket connection through the Axum proxy.
**Prerequisites:** Must fix E0603 compile error first (open_file private).

#### 2. InfoView Proof Goals (EDIT-02)

**Test:** With Docker Compose running, open a .lean file containing a tactic proof. Move cursor to different tactic lines (`intro h`, `apply`, `exact`). Confirm the Goals panel in the right panel updates to show current goal state after each cursor move.
**Expected:** Goals panel changes content as cursor moves through the tactic proof block; empty state message replaced by actual Lean4 goal output from lean4monaco InfoView.
**Why human:** Requires live LSP responding to TextDocumentPositionParams and lean4monaco InfoView rendering.
**Prerequisites:** Must fix EditorLspStatus disconnection from WsMessage variants.

#### 3. Go-to-Definition, Hover, Autocomplete (EDIT-03)

**Test:** With Docker Compose running, Ctrl+Click on a declaration name in a .lean file. Verify the editor navigates to the definition site. Hover over a declaration and verify documentation tooltip appears. Begin typing a declaration name and verify autocomplete dropdown appears.
**Expected:** Go-to-def jumps to the correct file and line; hover shows type signature and docstring; autocomplete shows matching declarations from the current namespace.
**Why human:** Requires live LSP responding to textDocument/definition, textDocument/hover, textDocument/completion.

### Gaps Summary

**Root cause:** Two gaps block Phase 5 goal achievement:

**Gap 1 (Blocker):** The wasm-bindgen extern `open_file` in `editor_island.rs` is private (`async fn open_file`, no `pub` modifier). The `file_tree.rs` and `file_tabs.rs` components call `editor_island::open_file(...)` directly, producing 3 compile errors that prevent the client WASM from building at all. The entire user-visible editor UI is blocked by this single-character fix. Fix: add `pub` to the extern declaration, or wrap it in a `pub async fn open_file_js(path: &str, content: &str)` function in editor_island.rs.

**Gap 2 (Signal Disconnection):** `EditorLspStatus` is initialized to `LspStatus::Connecting` in `store.rs` and never updated. The server emits `WsMessage::LspRestarting` and `WsMessage::LspConnected` variants (ws.rs:64,68), but no client-side WebSocket handler updates the signal from these messages. The InfoView panel, LSP status banner, and status bar all depend on this signal but will never leave the "Connecting" state. Fix: add arms for `lsp_restarting` and `lsp_connected` in the client WebSocket message handler; also wire lean4monaco connection lifecycle callbacks in `initEditor()` to update the signal.

Both gaps are small fixable code issues (one missing `pub`, one missing WebSocket message arm), not architectural failures. The full structural foundation -- server LSP proxy, JS editor bundle, Leptos components, store signals, layout wiring -- is in place and correct.

---

_Verified: 2026-04-08T00:00:00Z_
_Verifier: Claude (gsd-verifier)_
