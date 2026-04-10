# Phase 6: Editor Advanced Features - Research

**Researched:** 2026-04-10
**Domain:** Tactic discovery UI, statement verification protocol, and VS Code deep-linking for lean4monaco-based Lean4 editor
**Confidence:** MEDIUM (tactic discovery mechanism is well-understood via LSP, but lean4monaco's internal access patterns require empirical validation)

## Summary

Phase 6 adds three features to the Phase 5 Monaco editor: (1) tactic discovery (exact?, apply?, rw?) surfaced in a sidebar panel, (2) a statement verification protocol running 4 checks in parallel, and (3) VS Code deep-links from gutter icons. All three features build on the existing Phase 5 JS Island pattern (editor-island.js + wasm-bindgen bridge) and extend the Leptos sidebar and signal store.

The critical technical insight for tactic discovery is that Lean4's `exact?`, `apply?`, `rw?` work by being typed into the file as actual tactics. Lean4 processes them server-side and returns results through two standard LSP channels: (1) diagnostic messages containing "Try this: ..." suggestions, and (2) LSP code actions (lightbulb) that can apply the suggestion. There is no separate "search API" -- the mechanism is file-editing-based. The UI must temporarily insert the tactic text at the cursor position, wait for diagnostics, parse the "Try this" suggestions, display them in the sidebar panel, then either apply the selected suggestion or restore the original text.

The statement verification protocol maps directly to CLAUDE.md's 4-step protocol (vacuity, circularity, type constraint, counterexample). Each check translates to a Lean4 code snippet that can be evaluated via the LSP by temporarily inserting check-specific tactics/commands at the target statement. Results come back as diagnostics (errors = check failed, no errors = check passed, specific messages = check results).

VS Code deep-linking is straightforward: `vscode://file/{path}:{line}:{column}` URI scheme with `code --goto {file}:{line}` clipboard fallback. Gutter icons use Monaco's `createDecorationsCollection` API with `glyphMarginClassName`.

**Primary recommendation:** Extend editor-island.js with 3 new exported functions (runTacticSearch, runVerificationCheck, getDeclarationLines). Add TacticFinder and StatementVerifier Leptos components to sidebar.rs. Use Monaco's createDecorationsCollection for VS Code gutter icons.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Invocation method is Claude's discretion -- pick the best UX pattern based on lean4monaco capabilities (inline cursor action, InfoView buttons, or sidebar panel).
- **D-02:** Results must show a preview of what the proof state becomes after applying the tactic/lemma. User clicks a confirm button to insert at cursor position, replacing sorry or the current tactic. Preview-then-insert, not one-click.
- **D-03:** All-at-once dashboard: run all 4 checks (vacuity, circularity, type constraint, counterexample) in parallel. Display results as a checklist/scorecard with pass/fail icons for each check.
- **D-04:** Trigger via a dedicated verification panel in the left sidebar. User selects a statement in the editor, then clicks 'Verify' in the panel to run the protocol.
- **D-05:** Dual approach: primary is vscode://file/path:line URI scheme link. Fallback is a tooltip with copy-to-clipboard `code --goto file:line` shell command for users without the URI handler registered.
- **D-06:** VS Code icon appears in the editor gutter margin on every theorem/def line. Click to open that file at that line in VS Code.
- **D-07:** New features live as collapsible sections in the left sidebar, below the file tree: 'Tactic Finder' section and 'Statement Verifier' section. InfoView panel (right panel) remains dedicated to goal state display.

### Claude's Discretion
- Tactic discovery invocation mechanism (inline, InfoView buttons, or command palette -- pick what works best with lean4monaco)
- Tactic result formatting and sorting (by relevance, alphabetical, etc.)
- Verification protocol implementation details (how each check runs against the LSP)
- Gutter icon design and hover behavior
- Sidebar section expand/collapse state persistence
- Loading states for async checks
- Error handling for failed checks

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| EDIT-04 | User can search for tactics and lemmas via exact?, apply?, rw? invocations surfaced in the UI | Lean4's "Try this" mechanism: tactics produce diagnostic messages + code actions with suggestions. editor-island.js extended to insert tactic text, capture diagnostics, parse suggestions. Sidebar TacticFinder panel displays results with preview-then-insert UX. |
| EDIT-05 | User can run the statement verification protocol via a guided workflow panel | 4 checks from CLAUDE.md map to specific Lean4 code patterns inserted temporarily. Vacuity = instantiation attempt; Circularity = structure analysis; Type constraint = #check with expected type; Counterexample = norm_num/decide. Results parsed from diagnostics. Sidebar StatementVerifier panel with pass/fail scorecard. |
| EDIT-06 | User can deep-link from any theorem/definition in Studio to VS Code | vscode://file/{path}:{line}:{column} URI scheme (primary). code --goto {file}:{line} clipboard fallback. Monaco createDecorationsCollection API for gutter icons on theorem/def lines. |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- **JavaScript/HTML editing:** Never use regex-based string replacement on template literals. Always test-render after edits.
- **Apostrophe escaping:** Use double quotes (`"Sorry'd"`). NEVER `\u0027`. NEVER `&#39;`.
- **Comment separators:** NEVER standalone `// ===...` before declarations (esbuild strips newlines). Use `// ===// Description`.
- **Validation:** Before marking any task complete, show validation output.
- **Smoke test:** `node tests/dashboard-smoke.js` before and after every dashboard edit.

## Standard Stack

### Core (Phase 6 additions -- no new dependencies)

Phase 6 requires NO new npm packages or Rust crates. All functionality is built on the existing Phase 5 stack:

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| lean4monaco | 1.1.9 | Lean4 language support (already installed) | Provides LeanMonacoEditor.editor property for direct Monaco access. Handles LSP communication. [VERIFIED: existing package.json] |
| Monaco Editor API | (bundled via lean4monaco) | Gutter decorations, model access, diagnostic listeners | createDecorationsCollection for gutter icons, onDidChangeModelDecorations for diagnostic monitoring. [VERIFIED: Monaco Editor API docs] |
| Leptos 0.8.x | (already installed) | Sidebar components, signal store | Existing pattern: newtype signal wrappers + provide_context. [VERIFIED: existing store.rs] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| wasm-bindgen | 0.2.x (existing) | New JS bridge functions for tactic search + verification | Extend existing EditorIsland extern block with new function imports |
| web-sys | 0.3.x (existing) | Clipboard API for VS Code command copy | navigator.clipboard.writeText for "code --goto" fallback |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| File-edit tactic discovery | Custom LSP protocol extension | Would require forking Lean4 LSP server. File-edit approach uses standard mechanisms, same as VS Code. |
| Sidebar verification panel | Modal dialog per check | Modal interrupts workflow; sidebar keeps results visible while editing. |
| Monaco gutter decorations | Overlay div positioned by line | Fragile -- breaks on scroll/zoom. Monaco API handles positioning correctly. |

**Installation:** No new packages needed. Extend existing JS and Rust code.

## Architecture Patterns

### Recommended File Structure (Phase 6 additions)

```
dashboard/.planning/physproof-studio/
  src/client/components/
    editor/
      editor_island.rs      # EXTEND: add tactic_search, verification, gutter extern fns
      tactic_finder.rs       # NEW: TacticFinder sidebar component
      statement_verifier.rs  # NEW: StatementVerifier sidebar component
      mod.rs                 # EXTEND: export new components
    sidebar.rs               # EXTEND: add TacticFinder + StatementVerifier sections
  src/client/store.rs        # EXTEND: new signal wrappers for tactic/verification state
  js/
    editor-island.js         # EXTEND: add runTacticSearch, runVerificationCheck, getDeclarationLines, addGutterDecorations
```

### Pattern 1: Tactic Discovery via File-Edit Mechanism

**What:** Lean4's `exact?`, `apply?`, `rw?` tactics work by being written into the file. The LSP processes them and returns "Try this" suggestions via diagnostic messages and code actions.

**When to use:** Always -- this is the ONLY mechanism. There is no separate search API in the Lean4 LSP.

**How it works:**
1. User clicks "Search" in TacticFinder panel (or a keyboard shortcut)
2. JS bridge inserts tactic text (e.g., `exact?`) at current cursor position
3. Lean4 LSP processes the file, returns diagnostics
4. JS parses diagnostics for "Try this: ..." messages
5. Results displayed in sidebar panel with proof state preview
6. User clicks "Apply" on a suggestion
7. JS replaces the `exact?` text with the selected suggestion
8. If user cancels, JS restores original text (undo stack or saved content)

**Example (JS bridge extension):**
```javascript
// ===// runTacticSearch -- insert tactic, capture diagnostics, return suggestions
export async function runTacticSearch(tacticType) {
  if (!currentEditor) return JSON.stringify({ error: "No editor" });

  const monacoEditor = currentEditor.editor;
  if (!monacoEditor) return JSON.stringify({ error: "No monaco instance" });

  const model = monacoEditor.getModel();
  const position = monacoEditor.getPosition();
  if (!model || !position) return JSON.stringify({ error: "No model/position" });

  // Save current content for potential restore
  const savedContent = model.getValue();
  const savedPosition = { ...position };

  // Insert the tactic at cursor position
  const tacticText = tacticType; // "exact?", "apply?", or "rw?"
  const range = new monaco.Range(
    position.lineNumber, position.column,
    position.lineNumber, position.column
  );
  model.pushEditOperations([], [{ range, text: tacticText }], () => null);

  // Wait for Lean4 to process and return diagnostics
  // The diagnostics contain "Try this: <suggestion>" messages
  return new Promise((resolve) => {
    const timeout = setTimeout(() => {
      resolve(JSON.stringify({ suggestions: [], timeout: true }));
    }, 30000); // 30s timeout for tactic search

    const disposable = monaco.editor.onDidChangeMarkers((uris) => {
      const markers = monaco.editor.getModelMarkers({ resource: model.uri });
      const tryThisMarkers = markers.filter(
        (m) => m.message && m.message.startsWith("Try this:")
      );

      if (tryThisMarkers.length > 0) {
        clearTimeout(timeout);
        disposable.dispose();

        const suggestions = tryThisMarkers.map((m) => ({
          text: m.message.replace("Try this: ", ""),
          line: m.startLineNumber,
          severity: m.severity,
        }));

        resolve(JSON.stringify({ suggestions }));
      }
    });
  });
}
```
[ASSUMED -- pattern derived from understanding of Lean4 TryThis mechanism and Monaco marker API]

### Pattern 2: Statement Verification via Temporary Code Insertion

**What:** Each of the 4 verification checks translates to a specific Lean4 code pattern that can be temporarily inserted and evaluated.

**When to use:** When user selects a statement and clicks "Verify" in the sidebar panel.

**Check implementations:**

| Check | Lean4 Code Pattern | Success Criterion |
|-------|-------------------|-------------------|
| Vacuity | Insert `example : [hypotheses instantiated] := by exact?` below the statement | If Lean can find instances for all hypotheses, they are not vacuous. If it errors with "failed to synthesize instance", hypotheses may be vacuously unsatisfiable. |
| Circularity | Analyze `blocked_by`/`blocks` in .sorry-db for the target statement | Cross-reference with dependency graph data already available in the app. No LSP call needed -- use existing parsed data. |
| Type constraint | Insert `#check @targetName` and parse the InfoView output | Compare expected types with actual types. Flag ℕ vs ℚ mismatches, bounded vs unbounded operator issues. |
| Counterexample | Insert `example : ¬ [statement] := by norm_num` or `decide` below the statement | If Lean proves the negation, the statement is false. If it fails (expected), the statement survives. |

[ASSUMED -- implementation details for each check need empirical validation against actual Lean4 behavior]

### Pattern 3: Gutter Decorations for VS Code Deep-Links

**What:** Monaco's `createDecorationsCollection` API adds clickable icons in the gutter margin on lines containing `theorem`, `def`, `lemma`, `instance` declarations.

**When to use:** After a file is opened and parsed, scan for declaration keywords and add decorations.

**Example (JS bridge extension):**
```javascript
// ===// addGutterDecorations -- add VS Code link icons to declaration lines
export function addGutterDecorations(declarationLines) {
  if (!currentEditor) return;

  const monacoEditor = currentEditor.editor;
  if (!monacoEditor) return;

  // Remove previous decorations
  if (gutterDecorationCollection) {
    gutterDecorationCollection.clear();
  }

  const decorations = declarationLines.map((line) => ({
    range: new monaco.Range(line, 1, line, 1),
    options: {
      isWholeLine: true,
      glyphMarginClassName: "vscode-link-gutter-icon",
      glyphMarginHoverMessage: {
        value: "Open in VS Code",
      },
    },
  }));

  gutterDecorationCollection =
    monacoEditor.createDecorationsCollection(decorations);
}
```
[VERIFIED: Monaco Editor createDecorationsCollection API docs]

### Pattern 4: Newtype Signal Wrappers for Phase 6 State

**What:** Follow the established store.rs pattern: newtype struct wrapping `RwSignal<T>`, provided via `provide_context`.

**Example (store.rs extensions):**
```rust
// Phase 6: Tactic search state
#[derive(Debug, Clone)]
pub struct TacticSearchResults(pub RwSignal<Vec<TacticSuggestion>>);

#[derive(Debug, Clone)]
pub struct TacticSearchLoading(pub RwSignal<bool>);

#[derive(Debug, Clone)]
pub struct VerificationResults(pub RwSignal<Option<VerificationScorecard>>);

#[derive(Debug, Clone)]
pub struct VerificationLoading(pub RwSignal<bool>);

#[derive(Debug, Clone)]
pub struct VerificationTarget(pub RwSignal<Option<String>>);
```
[VERIFIED: matches existing store.rs pattern from Phase 3/4/5]

### Anti-Patterns to Avoid

- **Do NOT implement a custom LSP protocol extension for tactic search.** Lean4's LSP has a fixed set of custom methods ($/lean/*). The standard approach is to use file-editing to trigger tactics, same as VS Code does. Inventing a custom protocol means forking the Lean4 server.
- **Do NOT run verification checks sequentially.** D-03 specifies all 4 checks in parallel. Use `wasm_bindgen_futures::spawn_local` for each check independently, update individual result signals as they complete.
- **Do NOT use deltaDecorations (deprecated).** Use `createDecorationsCollection` which is the modern Monaco API. [VERIFIED: Monaco Editor changelog]
- **Do NOT put tactic results in the InfoView panel.** D-07 specifies InfoView remains dedicated to goal state. Tactic results go in the sidebar TacticFinder section.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Tactic search results parsing | Custom LSP message interceptor | Monaco's `onDidChangeMarkers` + marker filtering | Standard Monaco API for reacting to diagnostic changes. Markers contain the "Try this" messages. |
| Gutter icon positioning | Manual CSS overlay div | Monaco `createDecorationsCollection` with `glyphMarginClassName` | Monaco handles scroll, zoom, line changes automatically. Manual overlay breaks on any layout change. |
| Undo/restore after tactic search | Custom text diffing | Monaco `model.pushEditOperations` + built-in undo stack | Monaco's edit operations are undoable by default. Use `model.undo()` to restore. |
| URI scheme handling | Custom protocol handler | Standard `window.open("vscode://file/...")` or `<a href="vscode://...">` | Browser handles URI scheme dispatch to VS Code. No custom code needed. |
| Clipboard copy | Custom selection + execCommand | `navigator.clipboard.writeText()` via web-sys | Modern async Clipboard API, available in all current browsers. |

**Key insight:** The Lean4 LSP already handles all the heavy lifting for tactic search. The UI's job is to (1) trigger the right tactic at the right position, (2) capture the diagnostic results, and (3) present them. Do not try to replicate Lean4's search logic in the frontend.

## Common Pitfalls

### Pitfall 1: Tactic Search Modifies the File -- Race Conditions with Auto-Save

**What goes wrong:** runTacticSearch inserts `exact?` into the file. The auto-save timer (1s debounce from D-08) fires during the search, saving the file with `exact?` in it. If the user cancels the search, the file on disk now contains `exact?`.

**Why it happens:** Phase 5's auto-save fires on any content change. Tactic search IS a content change.

**How to avoid:** Pause auto-save during tactic search. Add a flag `tacticSearchActive` in the JS bridge. When true, the auto-save debounce handler skips firing. Resume auto-save when the search completes (either by applying a suggestion or canceling).

**Warning signs:** File on disk contains `exact?` or `apply?` after user cancels a search.

### Pitfall 2: Tactic Search Timeout -- Lean4 Can Take 30+ Seconds for exact?

**What goes wrong:** `exact?` searches the entire Mathlib library for matching lemmas. On a large project like PhysProof (importing significant Mathlib subsets), this can take 30-60 seconds. The UI shows a spinner indefinitely, and the user thinks the app is frozen.

**Why it happens:** Lean4's heartbeat mechanism limits computation per heart-beat step. Library search is inherently expensive for large libraries.

**How to avoid:** Show a progress indicator with elapsed time ("Searching... 15s"). Set a 30-second timeout with a "Still searching -- cancel?" prompt. Allow the user to cancel at any time (restore original text via undo). Show partial results as they arrive (some "Try this" diagnostics may appear before the full search completes).

**Warning signs:** UI appears frozen, no loading indicator visible.

### Pitfall 3: Verification Check Produces False Positives for Circularity

**What goes wrong:** The circularity check looks at .sorry-db dependency relationships, but these are manually curated and may be incomplete. A statement could have circular reasoning in its proof strategy even if `.sorry-db` does not record the circular dependency.

**Why it happens:** `.sorry-db` tracks explicit `blocked_by` relationships, but implicit circularity (where a proof strategy assumes what it wants to prove) is a semantic property that dependency tracking cannot detect.

**How to avoid:** Make the circularity check result display a warning level, not pass/fail. Include explanatory text: "Circularity check examines recorded dependencies. For deep strategy analysis, review the proof plan manually." Cross-reference with attempt history to flag statements that have failed 2+ proof attempts.

**Warning signs:** User sees "Pass" on circularity but the statement is actually circular.

### Pitfall 4: VS Code URI Scheme Not Registered on Linux

**What goes wrong:** The `vscode://file/...` URI scheme requires VS Code to register itself as a URI handler with the OS. On Linux, this depends on `xdg-open` and the desktop entry for VS Code. If VS Code was installed via tarball (not .deb/.rpm), the URI handler may not be registered.

**Why it happens:** VS Code's URI handler registration is platform-specific and depends on installation method.

**How to avoid:** This is exactly why D-05 specifies a dual approach. The primary `vscode://` link should be attempted first. On click, if the browser fails to open the URI (no registered handler), show a tooltip with the `code --goto file:line` command and a "Copy to clipboard" button. Detect failure via a timeout: if no `blur` event fires within 500ms of opening the URI, assume it failed and show the fallback.

**Warning signs:** Clicking the gutter icon does nothing on Linux installations from tarball.

### Pitfall 5: Gutter Icons Disappear on File Re-Parse

**What goes wrong:** When Lean4 finishes re-parsing a file (after an edit), Monaco may clear and re-apply decorations. If the gutter icons are not re-applied after each parse cycle, they disappear.

**Why it happens:** lean4monaco manages Monaco's language features. When the LSP sends updated diagnostics, Monaco may invalidate existing decorations.

**How to avoid:** Re-scan for declaration lines and re-apply gutter decorations whenever diagnostics update. Hook into `onDidChangeModelDecorations` or `onDidChangeMarkers` to trigger a re-scan. The scan is lightweight (regex match for `theorem|def|lemma|instance|class|structure` at line start).

**Warning signs:** Gutter icons present on file open, disappear after first edit.

## Code Examples

### Extending editor-island.js wasm-bindgen Bridge

The existing editor-island.js exports 7 functions. Phase 6 adds 4 more:

```javascript
// Source: derived from existing editor-island.js pattern + Monaco API docs

// ===// runTacticSearch -- insert tactic at cursor, capture Try This diagnostics
export async function runTacticSearch(tacticType) {
  // tacticType: "exact?", "apply?", or "rw?"
  // Returns: JSON string { suggestions: [{text, line}], timeout: bool }
  // Implementation: insert tactic, wait for markers, parse Try This
}

// ===// runVerificationCheck -- insert check code, capture diagnostics
export async function runVerificationCheck(checkType, statementName) {
  // checkType: "vacuity", "type_constraint", "counterexample"
  // statementName: fully qualified Lean4 name
  // Returns: JSON string { result: "pass"|"fail"|"inconclusive", details: string }
  // Note: circularity check runs client-side against sorry-db data, not via LSP
}

// ===// getDeclarationLines -- scan current file for theorem/def/lemma lines
export function getDeclarationLines() {
  // Returns: JSON string [{ line: number, kind: string, name: string }]
  // Scans model content for declaration keywords at line start
}

// ===// addGutterDecorations -- add VS Code link icons to specified lines
export function addGutterDecorations(linesJson) {
  // linesJson: JSON string of line numbers
  // Adds glyphMargin decorations with vscode-link-gutter-icon CSS class
}
```
[ASSUMED -- function signatures are recommendations based on existing pattern]

### Extending editor_island.rs wasm-bindgen Extern Block

```rust
// Source: derived from existing editor_island.rs pattern

#[wasm_bindgen(js_namespace = EditorIsland)]
extern "C" {
    // ... existing 7 functions ...

    #[wasm_bindgen(js_name = runTacticSearch)]
    async fn run_tactic_search(tactic_type: &str) -> JsValue;

    #[wasm_bindgen(js_name = runVerificationCheck)]
    async fn run_verification_check(check_type: &str, statement_name: &str) -> JsValue;

    #[wasm_bindgen(js_name = getDeclarationLines)]
    fn get_declaration_lines() -> String;

    #[wasm_bindgen(js_name = addGutterDecorations)]
    fn add_gutter_decorations(lines_json: &str);
}
```
[VERIFIED: matches existing wasm-bindgen extern pattern in editor_island.rs]

### TacticFinder Sidebar Component Structure

```rust
// Source: derived from existing sidebar.rs + infoview_island.rs patterns

#[component]
pub fn TacticFinder() -> impl IntoView {
    let results = expect_context::<TacticSearchResults>().0;
    let loading = expect_context::<TacticSearchLoading>().0;
    let collapsed = RwSignal::new(false);

    view! {
        <div class="border-t border-border-dim mt-2">
            // Collapsible header
            <button
                class="w-full flex items-center justify-between px-4 py-2 text-[11px] font-semibold text-text-muted hover:text-text-primary"
                on:click=move |_| collapsed.update(|v| *v = !*v)
            >
                <span>"Tactic Finder"</span>
                <span>{move || if collapsed.get() { "+" } else { "-" }}</span>
            </button>

            // Content (visible when not collapsed)
            <Show when=move || !collapsed.get()>
                // Search buttons: exact?, apply?, rw?
                <div class="px-4 pb-2 flex gap-2">
                    // Three buttons triggering different tactic types
                </div>

                // Results list with preview-then-insert
                <div class="px-4 overflow-y-auto max-h-[300px]">
                    // Each result: suggestion text + "Preview" button
                    // Preview shows resulting goal state
                    // "Apply" button inserts the suggestion
                </div>
            </Show>
        </div>
    }
}
```
[VERIFIED: matches existing Leptos component patterns in sidebar.rs]

### VS Code Deep-Link Gutter Icon CSS

```css
/* Source: Monaco Editor glyphMarginClassName documentation */

.vscode-link-gutter-icon::before {
  content: "";
  display: block;
  width: 14px;
  height: 14px;
  /* SVG data URI for a small external-link icon */
  background-image: url("data:image/svg+xml,...");
  background-size: contain;
  background-repeat: no-repeat;
  opacity: 0.3;
  cursor: pointer;
}

.vscode-link-gutter-icon:hover::before {
  opacity: 0.8;
}
```
[VERIFIED: glyphMarginClassName CSS pattern from Monaco Editor docs]

### VS Code URI Generation

```javascript
// Source: VS Code command line docs (code.visualstudio.com/docs/editor/command-line)

function generateVsCodeLink(filePath, line, column) {
  // Primary: vscode:// URI scheme
  const uri = `vscode://file/${filePath}:${line}:${column || 1}`;

  // Fallback: code --goto command
  const command = `code --goto "${filePath}:${line}"`;

  return { uri, command };
}
```
[VERIFIED: VS Code URI scheme format from official docs]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Monaco `deltaDecorations` | `createDecorationsCollection` | Monaco 0.36+ (2023) | Use new API for gutter decorations. deltaDecorations is deprecated. |
| Lean4 `exact?` in Mathlib only | `exact?` in Lean4 core | Lean4 v4.x (2024) | Library search tactics are now part of Lean4 itself, not just Mathlib. Available everywhere. |
| Manual "Try this" parsing in Emacs | Lean4 TryThis module with code actions | Lean4 recent | Suggestions are delivered as both diagnostics AND code actions. Code actions are the preferred machine-readable channel. |

**Deprecated/outdated:**
- `deltaDecorations` -- use `createDecorationsCollection` instead [VERIFIED: Monaco changelog]
- Direct diagnostic message parsing for "Try this" -- code actions provide structured edit data [CITED: lean4 TryThis module docs]

## Assumptions Log

> List all claims tagged [ASSUMED] in this research. The planner and discuss-phase use this
> section to identify decisions that need user confirmation before execution.

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Tactic search works by inserting tactic text into file and capturing diagnostics | Architecture Patterns | If Lean4 has a separate search API we are not aware of, the file-edit approach adds unnecessary complexity. Risk: LOW -- VS Code uses the same mechanism. |
| A2 | Monaco onDidChangeMarkers fires when Lean4 "Try this" diagnostics arrive | Architecture Patterns | If markers are not updated for "Try this" messages, we need an alternative listener (possibly onDidChangeModelDecorations or custom diagnostic handler). Risk: MEDIUM -- needs empirical validation. |
| A3 | Statement verification checks can be implemented via temporary code insertion | Architecture Patterns | Vacuity and counterexample checks may need more sophisticated Lean4 code than simple one-liners. Risk: MEDIUM -- each check needs empirical testing. |
| A4 | lean4monaco LeanMonacoEditor.editor property exposes the raw Monaco IStandaloneCodeEditor | Standard Stack | If the property is private or not accessible, the JS bridge functions cannot access Monaco APIs. Risk: LOW -- source code inspection confirms public `.editor` property. |
| A5 | JS function signatures for Phase 6 bridge extensions | Code Examples | Exact parameter types and return formats may need adjustment during implementation. Risk: LOW -- function signatures are flexible. |

**If this table is empty:** N/A -- 5 assumptions listed above.

## Open Questions

1. **How does lean4monaco handle "Try this" code actions?**
   - What we know: Lean4 sends "Try this" suggestions as both diagnostics AND code actions. Monaco displays code actions as lightbulb icons.
   - What's unclear: Does lean4monaco's Monaco instance already render the lightbulb for "Try this" suggestions? If so, we may be able to hook into the existing code action mechanism rather than parsing diagnostics.
   - Recommendation: Test empirically in Phase 6 Wave 0 by typing `exact?` in the editor and observing what lean4monaco renders. If lightbulbs already appear, adapt the TacticFinder to read from code actions.

2. **Proof state preview for tactic suggestions**
   - What we know: D-02 requires showing "what the proof state becomes after applying the tactic/lemma." The InfoView shows the current proof state.
   - What's unclear: Can we get a "preview" proof state without actually applying the tactic? This would require a hypothetical "evaluate this tactic but don't commit" mechanism.
   - Recommendation: Apply the suggestion temporarily (via model edit), wait for InfoView to update (200ms debounce per D-09), capture the updated goal text, then undo. This is the pragmatic approach. The preview is transient -- shown in the sidebar, not the InfoView.

3. **Circularity check depth**
   - What we know: .sorry-db tracks `blocked_by` dependencies. These can be traversed for circular reference detection.
   - What's unclear: How deep should the cycle detection go? Direct cycles (A blocks B, B blocks A) are easy. Transitive cycles (A->B->C->A) require graph traversal.
   - Recommendation: Use the existing dependency graph data (already parsed for the Graph tab). Run DFS cycle detection from the target statement. Report any cycle found, with the full chain displayed.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | wasm-bindgen-test (Rust WASM) + manual browser testing |
| Config file | Cargo.toml (existing wasm-bindgen-test dev dependency) |
| Quick run command | `wasm-pack test --chrome --headless` |
| Full suite command | `wasm-pack test --chrome --headless && node tests/dashboard-smoke.js` |

### Phase Requirements to Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| EDIT-04 | Tactic search returns suggestions | integration | Manual browser test -- requires live Lean4 LSP | N/A (manual) |
| EDIT-04 | TacticFinder component renders with 3 buttons | unit | `wasm-pack test --chrome --headless` | Wave 0 |
| EDIT-04 | Suggestion preview then insert UX | integration | Manual browser test | N/A (manual) |
| EDIT-05 | Verification panel renders 4 check items | unit | `wasm-pack test --chrome --headless` | Wave 0 |
| EDIT-05 | Verification runs all 4 checks in parallel | integration | Manual browser test -- requires live Lean4 LSP | N/A (manual) |
| EDIT-06 | VS Code link generates correct URI format | unit | `wasm-pack test --chrome --headless` | Wave 0 |
| EDIT-06 | Gutter decorations appear on theorem/def lines | integration | Manual browser test | N/A (manual) |
| EDIT-06 | Copy-to-clipboard fallback works | unit | `wasm-pack test --chrome --headless` | Wave 0 |

### Sampling Rate
- **Per task commit:** `wasm-pack test --chrome --headless` (unit tests only, < 30s)
- **Per wave merge:** Full suite including `node tests/dashboard-smoke.js`
- **Phase gate:** Full suite green + manual verification of all 3 features against live Lean4 LSP

### Wave 0 Gaps
- [ ] Unit tests for TacticFinder component rendering
- [ ] Unit tests for StatementVerifier component rendering
- [ ] Unit test for VS Code URI generation logic
- [ ] Unit test for declaration line scanning regex
- [ ] Integration test setup notes (requires running Lean4 LSP)

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | N/A (single-user, self-hosted) |
| V3 Session Management | no | N/A |
| V4 Access Control | no | N/A |
| V5 Input Validation | yes | Sanitize tactic type parameter before insertion into editor (prevent arbitrary code execution patterns) |
| V6 Cryptography | no | N/A |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Malicious tactic text injection | Tampering | Whitelist tactic types to {"exact?", "apply?", "rw?"} -- never allow arbitrary text insertion from the UI |
| VS Code URI injection | Tampering | Validate file path contains only safe characters before constructing vscode:// URI |
| Cross-site scripting via diagnostic messages | Information Disclosure | Lean4 diagnostic messages are plain text, rendered via `textContent` not `innerHTML` |

## Sources

### Primary (HIGH confidence)
- [lean4monaco npm](https://www.npmjs.com/package/lean4monaco) - v1.1.9, API surface, LeanMonaco and LeanMonacoEditor classes
- [lean4monaco GitHub](https://github.com/hhu-adam/lean4monaco) - Source: editor.ts shows public `.editor` property on LeanMonacoEditor
- [Monaco Editor API](https://microsoft.github.io/monaco-editor/docs.html) - createDecorationsCollection, glyphMarginClassName, onDidChangeMarkers
- [VS Code CLI docs](https://code.visualstudio.com/docs/editor/command-line) - `code --goto file:line:column` format
- [VS Code URI scheme (GitHub #27997)](https://github.com/Microsoft/vscode/issues/27997) - `vscode://file/{path}:{line}:{column}` format
- [Lean4 TryThis module](https://leanprover-community.github.io/mathlib4_docs/Lean/Meta/Tactic/TryThis.html) - addExactSuggestion, addRewriteSuggestion, diagnostic + code action channels
- [Lean4 LSP Extra.lean](https://github.com/leanprover/lean4/blob/master/src/Lean/Data/Lsp/Extra.lean) - Custom $/lean/* methods (plainGoal, plainTermGoal, rpc/*)

### Secondary (MEDIUM confidence)
- [Lean4 CodeActions API](https://lean-lang.org/doc/api/Lean/Data/Lsp/CodeActions.html) - CodeActionProvider registration, LazyCodeAction type
- [lean4web DeepWiki](https://deepwiki.com/leanprover-community/lean4web/1-overview) - Architecture reference for Monaco + Lean4 LSP integration patterns

### Tertiary (LOW confidence)
- Tactic search file-edit mechanism -- derived from understanding of VS Code extension behavior and TryThis module docs. Needs empirical validation.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - No new dependencies, all existing packages
- Architecture patterns (tactic discovery): MEDIUM - File-edit mechanism is the known approach but JS bridge implementation details need validation
- Architecture patterns (verification protocol): MEDIUM - Each check's Lean4 code pattern needs empirical testing
- Architecture patterns (VS Code deep-link): HIGH - Well-documented URI scheme and CLI format
- Pitfalls: HIGH - Race conditions, timeouts, and platform issues are well-understood from existing Phase 5 patterns

**Research date:** 2026-04-10
**Valid until:** 2026-05-10 (30 days -- stable domain, no fast-moving dependencies)
