---
phase: 04-advanced-graph-features
reviewed: 2026-04-08T19:59:26Z
depth: standard
files_reviewed: 10
files_reviewed_list:
  - dashboard/.planning/physproof-studio/src/data/graph_data.rs
  - dashboard/.planning/physproof-studio/src/server/graph_builder.rs
  - dashboard/.planning/physproof-studio/js/graph-3d-island.js
  - dashboard/.planning/physproof-studio/js/graph-island.js
  - dashboard/.planning/physproof-studio/src/client/components/graph/graph_3d_island.rs
  - dashboard/.planning/physproof-studio/src/client/components/graph/graph_toolbar.rs
  - dashboard/.planning/physproof-studio/src/client/components/graph/mod.rs
  - dashboard/.planning/physproof-studio/src/client/components/graph/graph_detail.rs
  - dashboard/.planning/physproof-studio/src/client/components/graph/graph_island.rs
  - dashboard/.planning/physproof-studio/src/client/store.rs
findings:
  critical: 0
  warning: 3
  info: 4
  total: 7
status: issues_found
---

# Phase 04: Code Review Report

**Reviewed:** 2026-04-08T19:59:26Z
**Depth:** standard
**Files Reviewed:** 10
**Status:** issues_found

## Summary

Phase 04 adds the 3D force-directed graph renderer, Mathlib scanner, BFS critical-path computation, transitive contagion resolver, and a toolbar with 2D/3D/Mathlib/critical-path toggles. The architecture is sound: the JS island pattern is consistent, wasm-bindgen extern declarations match the exported JS functions, the Rust server code has good path-traversal protection and test coverage.

Two bugs in the same category (`ymTargets` index logic) appear independently in both JS files. They produce incorrect visual output but do not crash. A third warning covers a class of unchecked `JSON.parse` calls in the 3D engine. The info items are all low-impact code smells.

## Warnings

### WR-01: Wrong index for Yang-Mills target in `addCriticalPathLights` (3D engine)

**File:** `dashboard/.planning/physproof-studio/js/graph-3d-island.js:801`

**Issue:** Critical paths are stored in target-first order: `[target, ..., sorry]` (documented in `graph_data.rs:21` and `graph_builder.rs:79`). The function uses `path[path.length - 1]` to identify the Yang-Mills target, but that index is the *sorry* node — the last element. The actual target is at index 0. As a result, point lights placed on "target" nodes at full intensity (`1.0`) are actually placed on open sorry nodes, and the true Yang-Mills targets get half intensity (`0.5`).

**Fix:**
```js
// graph-3d-island.js, inside addCriticalPathLights
if (path.length > 0) {
  ymTargets.add(path[0]);   // target is first, not last
}
```

---

### WR-02: Same wrong index in `setCriticalPath` (2D engine)

**File:** `dashboard/.planning/physproof-studio/js/graph-island.js:1582`

**Issue:** Identical bug to WR-01. In `setCriticalPath`, the `ymTargets` set is used to decide whether a critical-path ring gets 0.8 opacity (target) or 0.6 opacity (intermediate node). With `path[path.length - 1]`, the sorry node gets the brighter ring and the Yang-Mills target gets the dimmer one.

**Fix:**
```js
// graph-island.js, inside setCriticalPath
if (path.length > 0) {
  ymTargets.add(path[0]);   // target is first, not last
}
```

---

### WR-03: Unchecked `JSON.parse` in `update3DGraphData` and `set3DHighlightedNodes`

**File:** `dashboard/.planning/physproof-studio/js/graph-3d-island.js:883, 932`

**Issue:** `update3DGraphData` calls `JSON.parse(graphDataJson)` at line 883 with no try/catch. If the Rust side passes malformed JSON (e.g., a serialization error falls back to an empty or truncated string), the unhandled exception will crash the Three.js animation loop and leave the 3D graph in a broken state. `set3DHighlightedNodes` at line 932 has the same gap. Compare with `updateGraphData` in `graph-island.js:632` which wraps the parse in try/catch.

**Fix:**
```js
// graph-3d-island.js, update3DGraphData
export function update3DGraphData(graphDataJson) {
  if (!state.graph) return;
  var newData;
  try {
    newData = JSON.parse(graphDataJson);
  } catch (e) {
    return;
  }
  // ...rest of function using newData instead of JSON.parse(graphDataJson)
}

// graph-3d-island.js, set3DHighlightedNodes
export function set3DHighlightedNodes(namesJson) {
  var names;
  try {
    names = JSON.parse(namesJson);
  } catch (e) {
    return;
  }
  // ...
}
```

---

## Info

### IN-01: `contagionSource !== null` check does not catch `undefined`

**File:** `dashboard/.planning/physproof-studio/js/graph-3d-island.js:172`

**Issue:** `getNodeOpacity` and `linkColorFn`/`linkOpacityFn` all gate contagion logic with `state.contagionSource !== null`. The initial state is `null` (correct), and `highlight3DContagion` sets it to `null` on clear, so this works today. However `set3DFlyThrough` and other paths reset `state` fields but do not reset `contagionSource`, creating a latent risk if the state object were ever re-initialized with `undefined`. Not a current bug but worth a defensive `!= null` check.

**Fix:** Change guards from `!== null` to `state.contagionSource != null` (covers both `null` and `undefined`), or add an explicit reset to `null` in any state re-initialization path.

---

### IN-02: `clusterIdx` incremented but never used

**File:** `dashboard/.planning/physproof-studio/js/graph-3d-island.js:679`

**Issue:** `var clusterIdx = 0` is declared before the `clusters.forEach` loop, and `clusterIdx++` is called inside the loop body, but `clusterIdx` is never read anywhere after that. Dead variable.

**Fix:** Remove the `clusterIdx` variable and the `clusterIdx++` statement.

---

### IN-03: Regex compiled on every call to `scan_declarations`, `scan_imports`, `scan_mathlib_imports`

**File:** `dashboard/.planning/physproof-studio/src/server/graph_builder.rs:30, 48, 64`

**Issue:** All three scanner functions call `Regex::new(...)` on every invocation and unwrap the result. For a codebase with hundreds of `.lean` files this compiles the same regex hundreds of times. This is not a correctness bug, but the standard Rust idiom is `once_cell::sync::Lazy` or `std::sync::OnceLock` for statically compiled regexes. Also, `unwrap()` on a known-valid pattern is fine, but a `lazy_static!` / `LazyLock` prevents repeated compilation.

**Fix:**
```rust
use std::sync::OnceLock;
static DECL_RE: OnceLock<Regex> = OnceLock::new();

fn decl_re() -> &'static Regex {
    DECL_RE.get_or_init(|| Regex::new(
        r"(?m)^(theorem|def|lemma|instance|axiom|structure|opaque)\s+([\w.']+)"
    ).unwrap())
}
```
Apply the same pattern to `IMPORT_RE` and `MATHLIB_IMPORT_RE`.

---

### IN-04: Keyboard hint fade-out timer fires after 100ms but hint says 5 seconds

**File:** `dashboard/.planning/physproof-studio/js/graph-island.js:622`

**Issue:** The CSS transition is `transition:opacity 5000ms ease-out` (5 seconds), but the `setTimeout` that triggers `hint.style.opacity = "0"` fires after only 100ms. The comment says "Fade out after 5 seconds" but the actual delay is 100ms. The hint disappears almost immediately, making it effectively invisible to users.

**Fix:**
```js
// Change 100 to 5000 to match the comment and CSS transition duration
state.keyboardHintTimer = setTimeout(function() {
  hint.style.opacity = "0";
}, 5000);
```

---

_Reviewed: 2026-04-08T19:59:26Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
