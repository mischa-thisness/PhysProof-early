# Phase 6: Editor Advanced Features - Context

**Gathered:** 2026-04-09
**Status:** Ready for planning

<domain>
## Phase Boundary

Tactic discovery UI (exact?, apply?, rw?), statement verification protocol (4-step guided workflow), and VS Code deep-linking from Studio. Builds on Phase 5's Monaco editor, LSP proxy, and lean4monaco stack. All new features integrate into the existing IDE layout.

</domain>

<decisions>
## Implementation Decisions

### Tactic Discovery (EDIT-04)
- **D-01:** Invocation method is Claude's discretion -- pick the best UX pattern based on lean4monaco capabilities (inline cursor action, InfoView buttons, or sidebar panel).
- **D-02:** Results must show a preview of what the proof state becomes after applying the tactic/lemma. User clicks a confirm button to insert at cursor position, replacing sorry or the current tactic. Preview-then-insert, not one-click.

### Statement Verification Protocol (EDIT-05)
- **D-03:** All-at-once dashboard: run all 4 checks (vacuity, circularity, type constraint, counterexample) in parallel. Display results as a checklist/scorecard with pass/fail icons for each check.
- **D-04:** Trigger via a dedicated verification panel in the left sidebar. User selects a statement in the editor, then clicks 'Verify' in the panel to run the protocol.

### VS Code Deep-linking (EDIT-06)
- **D-05:** Dual approach: primary is vscode://file/path:line URI scheme link. Fallback is a tooltip with copy-to-clipboard `code --goto file:line` shell command for users without the URI handler registered.
- **D-06:** VS Code icon appears in the editor gutter margin on every theorem/def line. Click to open that file at that line in VS Code.

### Panel Placement
- **D-07:** New features live as collapsible sections in the left sidebar, below the file tree: 'Tactic Finder' section and 'Statement Verifier' section. InfoView panel (right panel) remains dedicated to goal state display.

### Claude's Discretion
- Tactic discovery invocation mechanism (inline, InfoView buttons, or command palette -- pick what works best with lean4monaco)
- Tactic result formatting and sorting (by relevance, alphabetical, etc.)
- Verification protocol implementation details (how each check runs against the LSP)
- Gutter icon design and hover behavior
- Sidebar section expand/collapse state persistence
- Loading states for async checks
- Error handling for failed checks

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 5 Assets (extend these)
- `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs` -- wasm-bindgen bridge to lean4monaco (extend with tactic discovery calls)
- `dashboard/.planning/physproof-studio/src/client/components/editor/infoview_island.rs` -- InfoView panel (reference for panel pattern)
- `dashboard/.planning/physproof-studio/src/client/components/sidebar.rs` -- Sidebar component (add new sections here)
- `dashboard/.planning/physproof-studio/src/client/store.rs` -- Reactive signals (extend with verification state)
- `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs` -- LSP proxy (may need to route tactic search requests)
- `dashboard/.planning/physproof-studio/js/editor-island.js` -- JS bridge (extend with gutter decoration API)

### Phase 5 Context
- `.planning/phases/05-lean4-editor-core/05-CONTEXT.md` -- D-01 (VS Code layout), D-02 (cross-navigation), D-06 (lean4monaco stack)

### Design System
- `.planning/phases/01-foundation-data-layer/01-UI-SPEC.md` -- Color tokens, spacing, typography
- `.planning/phases/01-foundation-data-layer/01-CONTEXT.md` -- D-01 (IDE layout), D-04 (tabs), D-08 (palette)

### Project Documentation
- `docs/AUDIT-PROTOCOL.md` -- Statement verification protocol details (vacuity, circularity, type constraint, counterexample)
- `CLAUDE.md` -- Statement Verification Protocol section defines the 4 checks

### External References
- lean4monaco (https://github.com/pMiszkin/lean4monaco) -- Lean4 language support for Monaco
- @leanprover/infoview -- Official Lean4 InfoView component (tactic state rendering)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `sidebar.rs` -- Tab-contextual sidebar with FileTree; add new collapsible sections below
- `editor_island.rs` -- wasm-bindgen bridge with 7 interop functions; extend for tactic search and gutter decorations
- `store.rs` -- Newtype signal wrappers pattern (EditorLspStatus, EditorActiveFile, etc.); follow same pattern for verification state
- `infoview_island.rs` -- JS island pattern for lean4monaco InfoView; reference for creating new JS-backed panels

### Established Patterns
- JS Island pattern: Rust wasm-bindgen extern declares JS functions, JS file exposes them as IIFE globals
- Newtype signal wrappers: `pub struct FooSignal(pub RwSignal<T>)` provided via `provide_context`
- Tab-contextual content: sidebar and right panel switch content based on active tab signal
- Monaco gutter decorations API available via lean4monaco for adding icons to line margins

### Integration Points
- Sidebar: add TacticFinder and StatementVerifier components after FileTree
- Editor gutter: use Monaco deltaDecorations API for VS Code link icons
- LSP: exact?/apply?/rw? run as Lean4 commands via LSP custom requests or by editing the file temporarily
- Store: new signals for tactic search results, verification results, active verification target

</code_context>

<specifics>
## Specific Ideas

- Statement verification protocol is the same 4-step protocol defined in CLAUDE.md (session 148-153 found 12% false/circular statement rate). The UI should make this accessible to users browsing the proof library.
- Tactic preview should show the resulting goal state after applying the tactic, so users can evaluate before committing.
- VS Code deep-link gutter icons should be subtle (small, low-opacity) to avoid cluttering the editor margin.

</specifics>

<deferred>
## Deferred Ideas

None -- discussion stayed within phase scope

</deferred>

---

*Phase: 06-editor-advanced-features*
*Context gathered: 2026-04-09*
