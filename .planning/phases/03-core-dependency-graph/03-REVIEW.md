---
phase: 03-core-dependency-graph
reviewed: 2026-04-07T00:00:00Z
depth: standard
files_reviewed: 11
files_reviewed_list:
  - dashboard/.planning/physproof-studio/src/data/graph_data.rs
  - dashboard/.planning/physproof-studio/src/server/graph_builder.rs
  - dashboard/.planning/physproof-studio/src/server/api.rs
  - dashboard/.planning/physproof-studio/js/graph-island.js
  - dashboard/.planning/physproof-studio/src/client/components/graph/mod.rs
  - dashboard/.planning/physproof-studio/src/client/components/graph/graph_island.rs
  - dashboard/.planning/physproof-studio/src/client/components/graph/search_bar.rs
  - dashboard/.planning/physproof-studio/src/client/components/graph/graph_detail.rs
  - dashboard/.planning/physproof-studio/src/client/store.rs
  - dashboard/.planning/physproof-studio/src/client/components/layout.rs
  - dashboard/.planning/physproof-studio/src/server/ws.rs
  - dashboard/.planning/physproof-studio/src/client/ws_client.rs
findings:
  critical: 0
  warning: 6
  info: 5
  total: 11
status: issues_found
---

# Phase 03: Code Review Report

**Reviewed:** 2026-04-07
**Depth:** standard
**Files Reviewed:** 11
**Status:** issues_found

## Summary

This phase adds the core dependency graph: a server-side Lean file scanner
(`graph_builder.rs`), a REST endpoint (`GET /api/graph`), a WebSocket
`graph_update` message, and a d3-dag rendering engine (`graph-island.js`) with
a Leptos/wasm-bindgen island bridge, search bar, and detail panel. The
architecture is sound and the security-critical paths (path traversal
protection, node-count cap, text escaping) are correctly implemented.

No critical issues were found. Six warnings cover correctness risks: an edge
explosion that will make large graphs unusable, a Closure memory leak in the
search bar debounce, incorrect glob construction for path traversal checking,
a subtle logical mismatch in the `sorry_by_name` lookup key, a JS tooltip
position that may be off-screen, and a stale `last_broadcast` clock during
rate limiting. Five info items cover dead code and minor style issues.

## Warnings

### WR-01: Edge explosion makes large projects unusable

**File:** `dashboard/.planning/physproof-studio/src/server/graph_builder.rs:234-246`

**Issue:** The edge-building logic creates a cross-product of all declarations
in the importing module with all declarations in the imported module. For a
file with 50 declarations importing a file with 50 declarations, that is 2500
edges per import pair. The PhysProof project has ~120 open sorrys across dozens
of files; for modules with hundreds of declarations each, this produces
millions of edges. These edges are then pushed over the network (plus through
`serde_json::to_string`) and rendered in the browser. The 5000-node cap
(T-03-02) does not cap edges, so even after node truncation the edge set can
remain enormous. The bug is that file-level "A imports B" is being mistakenly
materialized as a declaration-level all-pairs edge set.

**Fix:** For Phase 3 (file-level granularity), represent each import as a
single file-level edge, not a declaration cross-product:

```rust
// Instead of the cross-product loop, emit one edge per import:
for (importing_module, imports) in &module_imports {
    for imported_module in imports {
        // Only emit the edge if both modules have declarations
        if module_declarations.contains_key(importing_module)
            && module_declarations.contains_key(imported_module)
        {
            edges.push(GraphEdge {
                source: imported_module.clone(),
                target: importing_module.clone(),
            });
        }
    }
}
```

Also add an edge cap alongside the existing node cap in `api.rs` and `ws.rs`:

```rust
const MAX_GRAPH_EDGES: usize = 20_000;
if graph.edges.len() > MAX_GRAPH_EDGES {
    graph.edges.truncate(MAX_GRAPH_EDGES);
}
```

---

### WR-02: `sorry_by_name` keyed on `decl_name` but lookup uses bare `name`

**File:** `dashboard/.planning/physproof-studio/src/server/graph_builder.rs:100-103, 185`

**Issue:** The lookup map is built from `e.decl_name.as_str()`:

```rust
let sorry_by_name: HashMap<&str, &SorryEntry> = sorry_db
    .sorrys
    .iter()
    .map(|e| (e.decl_name.as_str(), e))  // keyed on decl_name
    .collect();
```

But the lookup at line 185 uses `decl.name`, which is the bare name extracted
by the regex from the Lean source (e.g., `"massGap_equivalence"`). The
sorry-db's `decl_name` field is typically the fully qualified name (e.g.,
`"PhysProof.YangMills.massGap_equivalence"`). In `graph_detail.rs` the same
mismatch is worked around with `s.name == sorry_name || s.decl_name ==
sorry_name`, but `graph_builder.rs` only tries one key. The result is that
most sorry-db entries will never match, so almost all declarations will
incorrectly receive `"proved"` status.

**Fix:** Confirm which field the sorry-db uses for lookup. If `decl_name` is
fully qualified and `decl.name` from the regex is bare, build the map from
both keys, or normalize before lookup:

```rust
// Build map keyed on both decl_name and name for robustness
let mut sorry_by_name: HashMap<&str, &SorryEntry> = HashMap::new();
for e in &sorry_db.sorrys {
    sorry_by_name.insert(e.decl_name.as_str(), e);
    if !e.name.is_empty() {
        sorry_by_name.entry(e.name.as_str()).or_insert(e);
    }
}
```

---

### WR-03: Path traversal check uses `project_dir` (pre-canonicalized) for `strip_prefix`

**File:** `dashboard/.planning/physproof-studio/src/server/graph_builder.rs:131, 155-158`

**Issue:** The glob pattern is built from `project_dir.display()` (the original,
non-canonicalized path), while the traversal check compares against
`canonical_project_dir` (the canonicalized path). The `strip_prefix` on
line 155-158 then uses the original `project_dir`:

```rust
let relative_path = lean_file
    .strip_prefix(project_dir)   // original, may contain symlinks/..
    .unwrap_or(lean_file)
    .to_string_lossy()
    .to_string();
```

If `project_dir` contains a relative component or symlink, `strip_prefix` can
silently fail and fall back to the absolute `lean_file` path, which then
becomes the `file` field stored in graph nodes and served to the browser. A
file outside the project could surface with its full absolute path as its
`file` attribute.

**Fix:** Build the glob pattern and `strip_prefix` from `canonical_project_dir`:

```rust
let pattern = format!("{}/**/*.lean", canonical_project_dir.display());
// ...
let relative_path = canonical_path  // use the already-canonicalized path
    .strip_prefix(&canonical_project_dir)
    .unwrap_or(&canonical_path)
    .to_string_lossy()
    .to_string();
```

---

### WR-04: Debounce `Closure` in `search_bar.rs` is immediately leaked on every keystroke

**File:** `dashboard/.planning/physproof-studio/src/client/components/graph/search_bar.rs:166-174`

**Issue:** Every keypress in the search box creates a new `Closure`, calls
`.forget()` on it (permanently leaking it), and schedules a 150ms timer. The
previous timer is cleared by handle, but the Closure it was created from has
already been leaked. For a typical search query of 10 characters, 10 Closures
are permanently leaked per search. In a session with hundreds of searches this
accumulates. More importantly, `.forget()` transfers ownership to JS; if the
timer fires after the component is destroyed, the closure will reference freed
Rust memory.

**Fix:** Use a `use_interval` or store the closure in a signal/ref so it can
be dropped. A simpler fix is to not use `Closure` for the debounce at all:
use Leptos's `set_timeout` helper which manages lifetime automatically, or
pass a static function pointer:

```rust
// Leptos provides spawn_local + sleep alternative:
let cb = Closure::once(move || {
    search_query.0.set(value.clone());
});
let handle = window.set_timeout_with_callback_and_timeout_and_arguments_0(
    cb.as_ref().unchecked_ref(),
    150,
).unwrap_or(0);
// Store cb in a signal so it lives until the timer fires, then drops:
debounce_closure.set(Some(cb));  // replaces previous, which drops it
debounce_handle.set(Some(handle));
```

---

### WR-05: Tooltip position ignores vertical overflow (can appear off-screen)

**File:** `dashboard/.planning/physproof-studio/js/graph-island.js:256-267`

**Issue:** `showTooltip` checks for horizontal overflow and adjusts `left`, but
never checks if the tooltip overflows the top or bottom of the container. On
the first node in the graph (near the top), positioning 8px *above* the cursor
(`y = clientY - rect.top - 8`) will place the tooltip above the container
with negative CSS `top`, hiding it behind the tab bar. The `setTimeout`
overflow check only corrects horizontal overflow.

**Fix:** Add vertical clamp after measuring the tooltip height:

```js
setTimeout(function() {
  if (tooltipNode) {
    var tw = tooltipNode.offsetWidth;
    var th = tooltipNode.offsetHeight;
    if (x + tw > rect.width) {
      tooltip.style("left", (x - tw - 16) + "px");
    }
    if (y - th < 0) {
      // Flip below cursor instead
      tooltip.style("top", (event.clientY - rect.top + 8) + "px");
    }
  }
}, 0);
```

---

### WR-06: Rate limiter clock not updated on skipped events, causing permanent suppression

**File:** `dashboard/.planning/physproof-studio/src/server/ws.rs:392-409`

**Issue:** The `LeanFileChanged`, `LeanFileCreated`, and `LeanFileDeleted`
event handlers read `Instant::now()` into `now` and check the interval, but
only update `last_broadcast = now` when the interval passes. If events arrive
faster than 200ms continuously (e.g., `git checkout` touching many files),
`last_broadcast` stays at the first event's time and subsequent events are
skipped. Once the burst stops, the first post-burst event will always fire.
This is actually the intended behavior for a debounce, but the implementation
also means: if a structural change arrives while the rate limit window is
active, it is silently dropped with no retry. The client ends up with a stale
graph until the next change event.

For `DbFileChanged` events (line 370-384) this is less critical because the
sorry-db is updated via WebSocket's `data_update` which will carry the new
status data. For `.lean` file changes there is no secondary path: if the
graph rebuild is skipped, the client never learns about the structural change.

**Fix:** Collect and coalesce pending structural changes during the rate-limit
window, or schedule a deferred rebuild:

```rust
// At minimum: after a skipped LeanFile* event, schedule a retry
// by sending a synthetic event back onto the channel or using a oneshot timer.
// Simpler: use tokio::time::sleep to debounce rather than ignore:
tokio::time::sleep(min_broadcast_interval).await;
let data = project_data.read().await;
let graph = rebuild_graph(&project_dir, &data);
broadcast_graph_update(&broadcaster, &graph).await;
```

---

## Info

### IN-01: `capitalize_first` duplicated in two files

**File:** `dashboard/.planning/physproof-studio/src/client/components/graph/search_bar.rs:19-25`
and `dashboard/.planning/physproof-studio/src/client/components/graph/graph_detail.rs:23-29`

**Issue:** Identical function defined in both files. Could be moved to a shared
`utils` module or `graph/mod.rs`.

**Fix:** Define once in the parent module and `use` it in both submodules.

---

### IN-02: `status_bg_style` and `kind_bg_style` return inline style strings, bypassing Tailwind

**File:** `dashboard/.planning/physproof-studio/src/client/components/graph/graph_detail.rs:44-73`

**Issue:** The functions return inline `style=` strings with raw RGBA values.
The rest of the dashboard uses Tailwind utility classes. This is a minor
inconsistency, not a bug. Noted here because mixing inline styles and Tailwind
classes can surprise future editors.

**Fix:** Either add named CSS custom properties to `tailwind.config.js` (e.g.,
`bg-status-proved/10`) or document that graph status backgrounds are
intentionally inline.

---

### IN-03: `ws_client.rs` leaks the `onopen` / `onerror` closures unconditionally

**File:** `dashboard/.planning/physproof-studio/src/client/ws_client.rs:141-231`

**Issue:** All four WebSocket callbacks (`onopen`, `onmessage`, `onclose`,
`onerror`) call `.forget()`. The `onmessage` and `onclose` closures capture
many signals and must survive indefinitely, so `.forget()` is correct.
However, `onopen` and `onerror` are simple one-shot closures that could
instead use `Closure::once` and be dropped after first invocation. This is a
minor memory hygiene issue, not a crash.

**Fix:** Use `Closure::once` for `onopen` and `onerror`:

```rust
let onopen = Closure::<dyn FnOnce()>::once(move || {
    connection.set(ConnectionStatus::Connected);
});
```

---

### IN-04: `showKeyboardHint` fades out in 100ms, not the described 5 seconds

**File:** `dashboard/.planning/physproof-studio/js/graph-island.js:604-607`

**Issue:** The comment says "Fade out after 5 seconds" but the timer delay is
100ms. The CSS transition duration is 5000ms, so the fade-out animation takes
5 seconds to complete, but it starts after only 100ms. The hint appears and
immediately begins disappearing. This is almost certainly an off-by-one
between the timer delay and the transition duration.

**Fix:** Set the timer to 2000ms (or another deliberate value) so the hint
is readable before it starts fading:

```js
state.keyboardHintTimer = setTimeout(function() {
  hint.style.opacity = "0";
}, 2000);  // 2s visible, then 5s fade = 7s total
```

---

### IN-05: `done_topics` is keyed on `entry.name` (sorry-db name) not `entry.decl_name`

**File:** `dashboard/.planning/physproof-studio/src/server/graph_builder.rs:107-112`

**Issue:** Related to WR-02: `done_topics` collects `e.name.clone()` for done
entries, while `blocked_by` entries in sorry-db likely reference `decl_name`
or a canonical identifier. If `name` and the `blocked_by` strings use
different namespacing conventions, the blocker resolution
(`blocked_by.iter().any(|b| !done_topics.contains(b))`) will always return
`true` for any non-empty `blocked_by`, marking the node as `"blocked"`
instead of `"ready"`. This won't crash but will produce incorrect status
colors for resolved blockers.

**Fix:** Audit what format `blocked_by` strings use in the live `.sorry-db`,
then ensure `done_topics` is keyed on the same format. If `blocked_by` uses
bare names, key on `e.name`. If it uses `decl_name`, change line 112 to
`e.decl_name.clone()`.

---

_Reviewed: 2026-04-07_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
