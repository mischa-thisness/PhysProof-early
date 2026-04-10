---
phase: 03-core-dependency-graph
fixed_at: 2026-04-08T15:50:30Z
review_path: .planning/phases/03-core-dependency-graph/03-REVIEW.md
iteration: 1
findings_in_scope: 6
fixed: 6
skipped: 0
status: all_fixed
---

# Phase 03: Code Review Fix Report

**Fixed at:** 2026-04-08T15:50:30Z
**Source review:** .planning/phases/03-core-dependency-graph/03-REVIEW.md
**Iteration:** 1

**Summary:**
- Findings in scope: 6
- Fixed: 6
- Skipped: 0

## Fixed Issues

### WR-01: Edge explosion makes large projects unusable

**Files modified:** `src/server/graph_builder.rs`, `src/server/api.rs`, `src/server/ws.rs`
**Commit:** 8e8fb4bc
**Applied fix:** Replaced the cross-product edge loop (all decls in A x all decls in B) with a single edge per import pair (module-level granularity). Added a MAX_GRAPH_EDGES = 20,000 cap in both `api.rs` (GET /api/graph) and `ws.rs` (rebuild_graph) alongside the existing 5,000-node cap.

### WR-02: `sorry_by_name` keyed on `decl_name` but lookup uses bare `name`

**Files modified:** `src/server/graph_builder.rs`
**Commit:** 22669a30
**Applied fix:** Changed sorry_by_name construction from a single `.map().collect()` keyed on `decl_name` to a loop that inserts both `decl_name` (fully qualified) and `name` (bare) keys. Uses `entry().or_insert()` for the bare name so the fully qualified key takes priority when both exist.

### WR-03: Path traversal check uses `project_dir` (pre-canonicalized) for `strip_prefix`

**Files modified:** `src/server/graph_builder.rs`
**Commit:** b9e3f9d7
**Applied fix:** Changed glob pattern construction to use `canonical_project_dir.display()` instead of `project_dir.display()`. Changed `strip_prefix` to use `canonical_path.strip_prefix(&canonical_project_dir)` instead of `lean_file.strip_prefix(project_dir)`. Both the glob and the prefix stripping now operate on canonicalized paths, preventing symlink/relative-path mismatches.

### WR-04: Debounce `Closure` in `search_bar.rs` is immediately leaked on every keystroke

**Files modified:** `src/client/components/graph/search_bar.rs`
**Commit:** 3a340867
**Applied fix:** Added a `debounce_closure: RwSignal<Option<Closure<dyn Fn()>>>` signal. Replaced `cb.forget()` with `debounce_closure.set(Some(cb))`. Each keystroke now stores the new Closure in the signal, which drops the previous one automatically. The Closure lives until the timer fires or the next keystroke replaces it.

### WR-05: Tooltip position ignores vertical overflow (can appear off-screen)

**Files modified:** `js/graph-island.js`
**Commit:** c1deff8f
**Applied fix:** Added vertical overflow check in the existing `setTimeout` callback: reads `tooltipNode.offsetHeight`, and if `y - th < 0` (tooltip would overflow top), flips it below the cursor (`event.clientY - rect.top + 8`). Mirrors the existing horizontal overflow logic.

### WR-06: Rate limiter clock not updated on skipped events, causing permanent suppression

**Files modified:** `src/server/ws.rs`
**Commit:** 93a1e1e7 (fixed: requires human verification)
**Applied fix:** Converted the event loop from a simple `while let recv` to a `loop` with `tokio::select!` that races between the next event and a rate-limit timer. Added `pending_graph_rebuild` and `pending_data_broadcast` flags. When a LeanFile* or DbFileChanged event is rate-limited, the flag is set instead of silently dropping the event. The select timer branch flushes pending work after the rate-limit window expires, ensuring structural changes are never permanently lost.

---

_Fixed: 2026-04-08T15:50:30Z_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
