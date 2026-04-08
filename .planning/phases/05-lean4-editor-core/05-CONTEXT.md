# Phase 5: Lean4 Editor Core - Context

**Gathered:** 2026-04-08
**Status:** Ready for planning

<domain>
## Phase Boundary

Monaco-based Lean4 editor with full LSP integration: syntax highlighting, live error diagnostics (red squiggles), proof goal state display (InfoView panel), go-to-definition, hover documentation, and autocomplete. WebSocket proxy to Lean4 LSP process in Docker. File tree navigation with editor tabs. Cross-navigation from graph/sorry table to editor.

</domain>

<decisions>
## Implementation Decisions

### Editor Layout
- **D-01:** VS Code-style layout: Monaco editor fills the main panel area, InfoView in the right panel (same slot as graph detail/sorry detail), file tree in the left sidebar, build terminal in bottom panel. Reuses Phase 1's IDE layout completely.
- **D-02:** Cross-navigation: clicking a file:line reference in the graph detail panel or sorry table switches to the Editor tab and opens that file at that line. Deep integration between graph and editor.

### LSP Connection
- **D-03:** WebSocket proxy through Axum: Axum server runs a WebSocket endpoint that proxies LSP JSON-RPC to/from the Lean4 process (stdio). Monaco uses monaco-languageclient for LSP-over-WebSocket transport. Proven architecture from lean4web.
- **D-04:** Single shared Lean4 LSP process serves the entire project. All open files share it via textDocument/didOpen and didClose. One process, one WebSocket connection.
- **D-05:** Memory watchdog: background task monitors Lean4 process memory. If it exceeds 8GB threshold, gracefully restart (shutdown → wait 5s → respawn). User sees brief "LSP restarting..." notification. Prevents Docker OOM kills.

### Libraries
- **D-06:** lean4monaco + monaco-languageclient + @leanprover/infoview + vscode-ws-jsonrpc. All from lean4web's proven stack. Monaco editor via CDN or npm (Claude's discretion).

### File Management
- **D-07:** Sidebar file tree shows the Lean project structure (directory hierarchy from project root). Click a file to open in a new editor tab. Multiple files open as tabs with modified indicator (*).
- **D-08:** Auto-save with 1-second debounce after last keystroke. No manual save needed. LSP gets textDocument/didChange on each edit (immediate), textDocument/didSave on auto-save (1s). Tab modified indicator clears on save.

### InfoView
- **D-09:** Cursor-synced live updates: InfoView updates as cursor moves through a tactic proof. Uses @leanprover/infoview which handles this natively via LSP plainGoal/plainTermGoal requests. Debounced at 200ms.
- **D-10:** Plain text with Unicode — display goal state as plain text with Lean4's native Unicode symbols (∀, ∃, →, ⊢, ℕ, ℤ, ℝ). No LaTeX/KaTeX rendering needed.

### Claude's Discretion
- Monaco editor theme configuration (dark theme matching deep space palette)
- Monaco CDN vs npm bundling strategy
- File tree component implementation (existing Leptos tree component or custom)
- WebSocket reconnection logic
- Editor tab close/reorder behavior
- InfoView panel collapse/resize behavior
- Watchdog memory check interval
- LSP initialization sequence details

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 1 Assets (reuse these)
- `dashboard/.planning/physproof-studio/src/client/components/layout.rs` — IDE panel layout (main area = editor, right panel = InfoView, bottom = terminal)
- `dashboard/.planning/physproof-studio/src/client/components/placeholder.rs` — EditorPlaceholder to replace
- `dashboard/.planning/physproof-studio/src/client/store.rs` — Reactive signals (extend with editor state)
- `dashboard/.planning/physproof-studio/src/server/ws.rs` — Existing WebSocket handler (extend with LSP proxy)

### Design System
- `.planning/phases/01-foundation-data-layer/01-UI-SPEC.md` — Color tokens, spacing, typography
- `.planning/phases/01-foundation-data-layer/01-CONTEXT.md` — D-01 (IDE layout), D-04 (tabs), D-08 (palette)

### Research
- `.planning/research/STACK.md` — Monaco, lean4monaco, @leanprover/infoview details
- `.planning/research/ARCHITECTURE.md` — JS Island pattern, component boundaries
- `.planning/research/PITFALLS.md` — Pitfall 3 (Monaco bundle size 5MB+), Pitfall 4 (Lean4 LSP memory leaks)

### External References
- lean4web (https://github.com/leanprover-community/lean4web) — Reference implementation for Monaco + Lean4 LSP over WebSocket
- lean4monaco (https://github.com/pMiszkin/lean4monaco) — Lean4 language configuration for Monaco
- @leanprover/infoview — Official Lean4 InfoView component

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `EditorPlaceholder` in `placeholder.rs` — direct replacement target, already wired into tab system
- `layout.rs` panel system — right panel slot reusable for InfoView (same pattern as graph detail, sorry detail)
- `ws.rs` WebSocket handler — extend with LSP proxy endpoint
- JS Island pattern (proven in Phases 3-4) — Monaco follows the same wasm-bindgen bridge pattern

### Established Patterns
- JS Island: Leptos NodeRef → JS library via wasm-bindgen (graph-island.js, graph-3d-island.js are precedent)
- Right panel content switching: `SelectedItem` enum in store.rs — add Editor variant
- Tab system: existing `TabId::Editor` variant in layout.rs

### Integration Points
- Editor replaces `EditorPlaceholder` in tab content area
- InfoView renders in right panel when Editor tab is active
- File tree renders in left sidebar
- Cross-nav: graph detail panel file:line links → editor open-file signal
- LSP proxy: new WebSocket endpoint in ws.rs (/ws/lsp)

</code_context>

<specifics>
## Specific Ideas

- The editor should feel like a lightweight VS Code — familiar to anyone who uses VS Code for Lean4 development
- InfoView is the killer feature for proof development — seeing goals update live as you type tactics is the core workflow
- Cross-navigation from graph to editor bridges the "observatory" view with the "workbench" view — click a sorry node, see its code
- Memory watchdog is critical for long proof sessions — Lean4 LSP can leak over hours of continuous use

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 05-lean4-editor-core*
*Context gathered: 2026-04-08*
