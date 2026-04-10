---
phase: 06-editor-advanced-features
reviewed: 2026-04-10T00:00:00Z
depth: standard
files_reviewed: 8
files_reviewed_list:
  - dashboard/.planning/physproof-studio/js/editor-island.js
  - dashboard/.planning/physproof-studio/src/client/store.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/tactic_finder.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/statement_verifier.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/mod.rs
  - dashboard/.planning/physproof-studio/src/client/components/editor/sidebar.rs
  - dashboard/.planning/physproof-studio/index.html
findings:
  critical: 2
  warning: 6
  info: 4
  total: 12
status: issues_found
---

# Phase 06: Code Review Report

**Reviewed:** 2026-04-10
**Depth:** standard
**Files Reviewed:** 8
**Status:** issues_found

## Summary

This phase adds tactic discovery (exact?/apply?/rw? search), statement verification (4-check scorecard), and VS Code deep-link gutter decorations to the PhysProof Studio editor. The architecture is sound: JS bridge functions are whitelisted, tactic insertion is guarded by an allowlist, and save state is paused during tactic operations. The Leptos signal structure in `store.rs` follows established project patterns.

Two critical issues require attention before shipping: a timer leak in `runTacticSearch` when the error-bail path fires, and hardcoded `ws://` (non-TLS) used in production code. Six warnings cover logic bugs and incomplete cleanup paths. Four info items address code quality.

---

## Critical Issues

### CR-01: `errorCheckTimeout` timer leaked when it fires early in `runTacticSearch`

**File:** `dashboard/.planning/physproof-studio/js/editor-island.js:354-373`

**Issue:** `errorCheckTimeout` is a `const` local variable. When the 5-second bail path fires (line 368: `resolve(...)`) it clears `tacticSearchTimeout` and disposes `tacticMarkerDisposable`, but it never cancels itself. This means: if `tacticMarkerDisposable`'s `onDidChangeMarkers` callback fires _after_ the bail (but before the 30-second outer timeout was already cancelled), the listener callback at line 375 can still fire and call `resolve` a second time on an already-resolved Promise. More concretely, `errorCheckTimeout` itself is not stored anywhere that `cancelTacticSearch` can reach, so if the user cancels before 5 seconds, the timer is orphaned and fires after cancellation restoring content, causing a second resolve on a dead Promise plus potential re-mutation of restored editor state.

**Fix:**
```js
// Store errorCheckTimeout in module scope alongside tacticSearchTimeout
let errorCheckTimeout = null;

// In runTacticSearch, replace `const errorCheckTimeout = setTimeout(...)`:
errorCheckTimeout = setTimeout(() => { ... }, 5000);

// In cancelTacticSearch, add:
if (errorCheckTimeout) {
  clearTimeout(errorCheckTimeout);
  errorCheckTimeout = null;
}

// In the tacticMarkerDisposable callback's success path, add:
clearTimeout(errorCheckTimeout);
errorCheckTimeout = null;
```

---

### CR-02: Hardcoded `ws://` (plain-text WebSocket) for LSP connection

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs:112`

**Issue:** `let ws_url = "ws://localhost:8080/ws/lsp";` uses an unencrypted WebSocket. When the studio runs behind a TLS reverse proxy (as physproof.thisness.us does per project memory), the browser will block a `ws://` connection from an `https://` origin with a mixed-content error. The LSP connection will silently fail, and `EditorLspStatus` will stay in `Connecting` forever, disabling all tactic and verification features.

**Fix:**
```rust
// Derive protocol from current page origin:
let ws_url = {
    let location = web_sys::window()
        .and_then(|w| w.location().protocol().ok())
        .unwrap_or_default();
    if location == "https:" {
        "wss://localhost:8080/ws/lsp".to_string()
    } else {
        "ws://localhost:8080/ws/lsp".to_string()
    }
};
```

Or read from a `<meta name="lsp-ws-url">` tag injected at build time.

---

## Warnings

### WR-01: `runVerificationCheck` Promise never resolves if no markers arrive on inserted lines

**File:** `dashboard/.planning/physproof-studio/js/editor-island.js:622-676`

**Issue:** The `onDidChangeMarkers` callback only calls `resolve` when `relevantMarkers.length > 0` (line 631). If `#check @name` produces no markers at all (e.g., it succeeds silently or Lean does not emit a marker at the appended line), the Promise hangs until the 15-second timeout. This is likely for valid `#check` statements. The 15-second timeout fires a `resolve`, but by then `markerDisposable` has not been disposed -- the timeout callback disposes it only if it still exists (line 616-618), but `markerDisposable` is a `const` declared _after_ the timeout closure is created. Due to JavaScript's closure-over-let/const scoping, the `markerDisposable` reference inside the timeout callback at line 616 accesses the variable correctly (temporal dead zone is not an issue here since the timeout fires after assignment), so the dispose is safe. However the "no markers at all" path means any correct statement with no diagnostic output gets a 15-second delay and returns `inconclusive` rather than `pass`.

**Fix:** Add a short secondary timeout (e.g., 2-3 seconds) that checks: "did we insert the code AND no markers appeared?" and resolve with a context-appropriate `pass` result, since `#check` succeeding silently means the type is valid.

---

### WR-02: `runTacticSearch` does not reset `tacticSearchActive` on error-early-exit paths

**File:** `dashboard/.planning/physproof-studio/js/editor-island.js:301-317`

**Issue:** Early return paths at lines 302, 307, and 311 (no editor, no monaco instance, no model/position) return error JSON _after_ `tacticSearchActive` has already been set to `true` at line 324. Wait -- actually the whitelist check at line 315 fires before `tacticSearchActive = true`, so the whitelist early return is safe. But the returns at lines 302, 307, and 311 happen _before_ the `tacticSearchActive = true` assignment too. The real problem is a race condition: if `runTacticSearch` is called while already active (line 324 is set), there is no guard that prevents calling it again. A second call while `tacticSearchActive` is true will overwrite `savedContentBeforeTacticSearch` with the modified content (including the first tactic's insertion), making restore on cancel produce corrupted content.

**Fix:** Add an early return guard at the top:
```js
if (tacticSearchActive) {
  return JSON.stringify({ error: "Tactic search already in progress" });
}
```

---

### WR-03: `extract_json_string` in `tactic_finder.rs` does not handle escaped characters in value

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/tactic_finder.rs:61-75`

**Issue:** The `extract_json_string` helper (lines 61-75) finds the closing `"` by calling `.find('"')` on the substring after the opening quote (line 69). This does not skip over escaped quotes (`\"`). A tactic suggestion text containing a backslash-escaped quote -- such as `exact \"some term\"` -- will be truncated at the first `\"`, producing an incorrect/partial suggestion text. The `statement_verifier.rs` version at lines 42-50 is correct (it walks bytes and checks `bytes[i-1] != b'\\'`).

**Fix:** Replace `tactic_finder.rs:61-75` with the same escaped-quote-aware implementation already in `statement_verifier.rs:34-52`:
```rust
fn extract_json_string(obj: &str, key: &str) -> Option<String> {
    let search = format!("\"{}\"", key);
    if let Some(key_pos) = obj.find(&search) {
        let after_key = &obj[key_pos + search.len()..];
        let trimmed = after_key.trim_start().trim_start_matches(':').trim_start();
        if trimmed.starts_with('"') {
            let value_start = 1;
            let bytes = trimmed.as_bytes();
            let mut i = value_start;
            while i < bytes.len() {
                if bytes[i] == b'"' && (i == 0 || bytes[i - 1] != b'\\') {
                    return Some(trimmed[value_start..i].to_string());
                }
                i += 1;
            }
        }
    }
    None
}
```

---

### WR-04: Cursor position set before file is open in navigation effect

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs:185-198`

**Issue:** The navigation effect (lines 185-198) calls `open_file(&path_clone, "").await` inside `spawn_local`, but then calls `set_cursor_position(line, 0)` _outside_ the async block, at line 194, which executes synchronously before `open_file` completes. The Monaco editor will not yet have loaded the file model when `setPosition` is called, so the cursor jump will silently fail (Monaco ignores `setPosition` when there is no open model). The column is also hardcoded to `0`, but Monaco uses 1-based column indexing; column 0 may produce unexpected behavior.

**Fix:**
```rust
Effect::new(move |_| {
    let target = nav_target.get();
    if let Some((path, line)) = target {
        let path_clone = path.clone();
        wasm_bindgen_futures::spawn_local(async move {
            open_file(&path_clone, "").await;
            set_cursor_position(line, 1); // column 1 = start of line
        });
        nav_target.set(None);
    }
});
```

---

### WR-05: `completed_count` signal used across async tasks is not atomic

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/statement_verifier.rs:153-181`

**Issue:** Four `spawn_local` tasks each read, increment, and compare `completed_count` (lines 179-181). `completed_count.get_untracked()` returns the current signal value at read time, but between the `update` call (line 179) and the subsequent `get_untracked()` call (line 180), another task could also have updated the signal. Because WASM is single-threaded, these tasks yield only at `.await` points, and all writes happen in between awaits, so in practice no two tasks run concurrently. This is safe in current WASM. However if this is ever ported to a multi-threaded runtime (Tokio, etc.) it would be a race condition. The larger real issue is: if any of the 4 `run_verification_check` calls panics or the `result_js.as_string()` returns a very large string that causes OOM, the `completed_count` increment never runs and `verification_loading` is never cleared, leaving the UI stuck in "Running..." forever.

**Fix:** Wrap the check body in a try-catch equivalent or use `join!` macro pattern, or add a global timeout that clears loading state:
```rust
// After spawning all 4 tasks, also spawn a cleanup timeout:
wasm_bindgen_futures::spawn_local(async move {
    gloo_timers::future::TimeoutFuture::new(20_000).await;
    if verification_loading.get_untracked() {
        verification_loading.set(false);
    }
});
```

---

### WR-06: `parse_tactic_results` can loop forever on malformed JSON with nested braces

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/tactic_finder.rs:27-57`

**Issue:** The JSON object parser (lines 33-53) finds each `{` then finds the next `}` in `arr_content[obj_begin..]` (line 35). This finds only the first `}` after the opening `{`, which is correct for flat objects. However, the `pos` advance on a parse failure (inner `} not found`) never increments past the current `obj_start` position, causing an infinite loop: `arr_content[pos..].find('{')` would find the same `{` at index 0 again because `pos` was not advanced when the inner `}` search fails.

The `else { break; }` at line 52 does break out on `}` not found, so the infinite loop does not occur for the specific case of "no `}`". But if `obj_end` is found at position 0 (i.e., `{}` empty object), then `pos = obj_begin + 0 + 1 = obj_begin + 1`. Then `arr_content[pos..].find('{')` finds the same `{` again if there is another `{` immediately after. This results in re-parsing the same object. The real danger: if the LSP returns malformed JSON with pathological nesting, the parser can produce duplicate suggestions in the results list.

**Fix:** Advance `pos` past the entire found object, including the closing brace, regardless of whether a text field was found:
```rust
pos = obj_begin + obj_end + 1;
// (this is already done in the success path at line 49 -- ensure the
// else-break is replaced with a pos-advance to skip the malformed object)
```
Replace the `else { break; }` with `else { pos = obj_begin + 1; }` so malformed objects are skipped rather than causing a parse halt.

---

## Info

### IN-01: `getStatementAtCursor` only checks the line the cursor is on

**File:** `dashboard/.planning/physproof-studio/js/editor-island.js:534`

**Issue:** The regex `/^(theorem|def|lemma|instance|class|structure)\s+(\S+)/` matches only if the declaration keyword begins at column 0 of the cursor's current line. If the cursor is anywhere inside a multi-line theorem body (e.g., line 42 of a proof that began on line 10), the function returns `{ name: null }`. This is a known limitation but worth noting since the `StatementVerifier` UI has no affordance explaining this -- users will see the "Select from cursor" button silently do nothing unless their cursor is on the declaration line itself.

**Fix:** Either walk backwards from the cursor line to find the enclosing declaration, or add a UI note: `"Place cursor on declaration line"`.

---

### IN-02: `applyTacticSuggestion` does not reset `tacticSearchActive` if no tactic text found at saved position

**File:** `dashboard/.planning/physproof-studio/js/editor-island.js:687-734`

**Issue:** If `tacticLen == 0` (the tactic text is not found at the saved position -- e.g., the user edited the line manually before clicking Apply), the function returns without performing the replacement. Line 731 resets `tacticSearchActive = false` and clears saved state unconditionally, so the state is cleaned up. However, the replacement silently does nothing with no feedback. The user may expect their selected suggestion to be applied, but nothing happens.

**Fix:** Return a boolean from `applyTacticSuggestion` and have the Rust caller display a status message if false. Or check before allowing Apply: if saved position content no longer matches the inserted tactic, disable the Apply button.

---

### IN-03: `check_result_view` is a plain function (not a component) but constructs reactive views

**File:** `dashboard/.planning/physproof-studio/src/client/components/editor/statement_verifier.rs:65-100`

**Issue:** `check_result_view` is defined as a plain `fn` that returns `impl IntoView`. This is fine in Leptos 0.8 for static data. However, the function takes `CheckResult` by value, which means it cannot reactively update -- the view is constructed once with the value at call time. The scorecard rows will only update when the parent reactive block (the `.map(|scorecard| { ... })` at line 274) re-runs, which happens when `verification_results` signal changes. This is correct since the signal provides the full scorecard snapshot each time. No bug currently, but the pattern is fragile: if a future refactor tries to split the check results into individual signals, this will not update reactively.

**Fix:** No immediate action required. Add a comment noting the static rendering assumption.

---

### IN-04: `index.html` loads `graph-island.bundle.js` without `defer`, blocking parser

**File:** `dashboard/.planning/physproof-studio/index.html:36`

**Issue:** `<script src="/js/dist/graph-island.bundle.js">` has no `defer` or `async` attribute, while `graph-3d-island.bundle.js` and `editor-island.bundle.js` both have `defer`. The graph island bundle will block HTML parsing until it is fetched and executed, delaying initial render. This is an inconsistency that will cause slower Time-to-First-Contentful-Paint.

**Fix:**
```html
<script defer src="/js/dist/graph-island.bundle.js"></script>
```

---

_Reviewed: 2026-04-10_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
