# Phase 10: WASM Compilation Fix - Context

**Gathered:** 2026-04-11
**Status:** Ready for planning

<domain>
## Phase Boundary

Fix 9 compilation errors so the Leptos client compiles for `wasm32-unknown-unknown` and renders in a browser. Add an `observatory` Cargo feature flag for the deployment build. Both full and observatory builds must compile.

</domain>

<decisions>
## Implementation Decisions

### Fix Strategy
- **D-01:** Fix all 9 errors in-place. Do NOT upgrade Leptos version or refactor components. Minimal targeted changes only.
- **D-02:** Send/Sync errors (3): Use `Action::new_unsync()` and `LocalResource::new()` per Leptos maintainer guidance (issue #3664).
- **D-03:** Ownership errors (2): Add `Copy` derives or `.get()` calls for `is_active` and `is_disabled` signals that are moved into multiple closures.
- **D-04:** Recursive opaque type (2): Box the recursive `DecompositionNode` component return type or restructure to break the recursion.
- **D-05:** API mismatch (1): Fix `.style()` call in `chat_input.rs` -- web-sys/tachys changed the signature, pass the required argument.
- **D-06:** Type annotation (1): Add explicit type annotation for the `style` variable in `chat_input.rs`.

### Observatory Feature Flag
- **D-07:** Add a Cargo feature flag `observatory` in THIS phase (Phase 10). When enabled, excludes editor and agent components at compile time.
- **D-08:** Both `--features client` (full) and `--features "client,observatory"` (observatory) must compile after fixes.
- **D-09:** The `observatory` flag uses `#[cfg(not(feature = "observatory"))]` to gate editor/agent module imports and component registrations.

### Verification
- **D-10:** Verify with `trunk serve` -- open browser, confirm routes load, dark theme renders, no console panics.
- **D-11:** Run both `cargo build --target wasm32-unknown-unknown --features client` and `cargo build --target wasm32-unknown-unknown --features "client,observatory"` to confirm both pass.

### Claude's Discretion
- Exact placement of `#[cfg]` gates (module level vs component level)
- Whether to use `Box<dyn IntoView>` or a named wrapper for the recursive component fix
- Warning cleanup (13 warnings) -- fix if trivial, ignore if not

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Leptos WASM Compilation
- `dashboard/.planning/physproof-studio/Cargo.toml` -- Feature flag definitions, client dependencies
- `dashboard/.planning/physproof-studio/src/client/mod.rs` -- Client module tree (where to add cfg gates)
- `dashboard/.planning/physproof-studio/src/lib.rs` -- Crate-level module declarations

### Error Locations
- `dashboard/.planning/physproof-studio/src/client/components/agent/chat_input.rs` -- E0061 (style arg), E0282 (type annotation)
- `dashboard/.planning/physproof-studio/src/client/components/agent/decomposition.rs` -- E0720 (recursive opaque type, 2 occurrences)
- Send/Sync errors -- grep for `Action::new` and `Resource::new` across client/ to find all sites

### Research
- `.planning/research/STACK.md` -- Send/Sync fix strategy, Leptos issue #3664
- `.planning/research/SUMMARY.md` -- Deployment architecture overview

</canonical_refs>

<code_context>
## Existing Code Insights

### Error Inventory (from actual `cargo build`)
- **9 errors, 13 warnings** -- confirmed by running `cargo build --target wasm32-unknown-unknown --features client`
- 3 Send/Sync (E0277, E0599): `dyn Fn()` not Send/Sync, `RwSignal<Option<ScopedClosure>>` can't `.set()`
- 2 ownership (E0382): `is_active` and `is_disabled` moved into multiple closures
- 2 recursive opaque (E0720): `DecompositionNode` component calls itself
- 1 API mismatch (E0061): `.style()` takes 1 argument, called with 0
- 1 type annotation (E0282): `style` variable type unknown

### Established Patterns
- `ws_client.rs` already uses `spawn_local` correctly (not `spawn`)
- Client feature flag `client` already exists in Cargo.toml with all Leptos deps as optional
- Server feature flag `server` already exists -- `observatory` follows same pattern

### Integration Points
- `src/client/mod.rs` -- main client module, add observatory cfg gates here
- `src/client/components/` -- component tree, editor/ and agent/ subdirs to gate
- `src/app.rs` -- route definitions, may need observatory-conditional routes

</code_context>

<specifics>
## Specific Ideas

No specific requirements -- straightforward compilation fix phase with well-cataloged errors.

</specifics>

<deferred>
## Deferred Ideas

None -- discussion stayed within phase scope

</deferred>

---

*Phase: 10-wasm-compilation-fix*
*Context gathered: 2026-04-11*
