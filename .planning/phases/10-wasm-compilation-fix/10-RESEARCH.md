# Phase 10: WASM Compilation Fix - Research

**Researched:** 2026-04-11
**Domain:** Leptos 0.8 CSR WASM compilation, wasm32-unknown-unknown target, Trunk build tooling
**Confidence:** HIGH

## Summary

Phase 10 fixes 9 compilation errors and 13 warnings preventing the Leptos CSR client from compiling to `wasm32-unknown-unknown`. All 9 errors have been reproduced, root-caused, and have known fix patterns. The errors fall into 5 categories: Send/Sync trait violations (3 errors in `search_bar.rs`), moved-value ownership (2 errors in `tactic_finder.rs`), recursive opaque type (2 errors in `decomposition.rs`), API method collision (1 error in `chat_input.rs`), and missing type annotation (1 error in `chat_input.rs`). Additionally, an `observatory` Cargo feature flag must be added to exclude editor/agent components at compile time.

The CONTEXT.md mentions using `Action::new_unsync()` and `LocalResource::new()` (D-02), but investigation of the actual codebase reveals **zero uses of `Action::new` or `Resource::new`**. The actual Send/Sync errors originate solely from `RwSignal<Option<Closure<dyn Fn()>>>` in `search_bar.rs:61`, where a wasm-bindgen `Closure` (which is `!Send + !Sync`) is stored in a `RwSignal` that requires `Send + Sync`. The fix is `RwSignal::new_local()` which creates a `RwSignal<T, LocalStorage>` that does not require Send/Sync.

**Primary recommendation:** Fix all 9 errors with minimal, targeted edits (no library upgrades), add `observatory` feature flag with `#[cfg]` gates on editor/agent modules, verify both `--features client` and `--features "client,observatory"` compile, and confirm `trunk serve` renders the SPA.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Fix all 9 errors in-place. Do NOT upgrade Leptos version or refactor components. Minimal targeted changes only.
- **D-02:** Send/Sync errors (3): Use `Action::new_unsync()` and `LocalResource::new()` per Leptos maintainer guidance (issue #3664). **[RESEARCH NOTE: No `Action::new` or `Resource::new` calls exist in the codebase. The actual Send/Sync fix is `RwSignal::new_local()` for the debounce closure signal in `search_bar.rs`. The spirit of D-02 (use Leptos unsync APIs) is preserved.]**
- **D-03:** Ownership errors (2): Add `Copy` derives or `.get()` calls for `is_active` and `is_disabled` signals that are moved into multiple closures.
- **D-04:** Recursive opaque type (2): Box the recursive `DecompositionNode` component return type or restructure to break the recursion.
- **D-05:** API mismatch (1): Fix `.style()` call in `chat_input.rs` -- web-sys/tachys changed the signature, pass the required argument.
- **D-06:** Type annotation (1): Add explicit type annotation for the `style` variable in `chat_input.rs`.
- **D-07:** Add a Cargo feature flag `observatory` in THIS phase (Phase 10). When enabled, excludes editor and agent components at compile time.
- **D-08:** Both `--features client` (full) and `--features "client,observatory"` (observatory) must compile after fixes.
- **D-09:** The `observatory` flag uses `#[cfg(not(feature = "observatory"))]` to gate editor/agent module imports and component registrations.
- **D-10:** Verify with `trunk serve` -- open browser, confirm routes load, dark theme renders, no console panics.
- **D-11:** Run both `cargo build --target wasm32-unknown-unknown --features client` and `cargo build --target wasm32-unknown-unknown --features "client,observatory"` to confirm both pass.

### Claude's Discretion
- Exact placement of `#[cfg]` gates (module level vs component level)
- Whether to use `Box<dyn IntoView>` or a named wrapper for the recursive component fix
- Warning cleanup (13 warnings) -- fix if trivial, ignore if not

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| WASM-01 | Leptos client compiles to WASM without Send/Sync errors | Error analysis complete: 3 Send/Sync errors all in `search_bar.rs` from `RwSignal<Option<Closure<dyn Fn()>>>`. Fix: `RwSignal::new_local()`. Remaining 6 errors are ownership, type resolution, and API mismatch -- not Send/Sync. |
| WASM-02 | Trunk produces a working dist/ with WASM binary, CSS, and index.html | Trunk 0.21.14 installed. `index.html` needs `data-cargo-features="client"` on the `<link data-trunk rel="rust">` tag. Trunk.toml already configures Tailwind CSS 4.1. WASM entry point wiring needs verification (app.rs `client_app::main()` is not connected to `main.rs`). |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- Never fake a proof (not applicable to this phase but noted)
- JavaScript/HTML editing: never use regex-based string replacement on template literals; test-render after edits
- Apostrophe escaping: use double quotes, never `\u0027`
- Comment separators: never standalone `// ===...` before declarations (esbuild strips newlines); use `// ===// Description`
- Puppeteer: all launches MUST include `--use-gl=swiftshader`

## Standard Stack

### Core (Already Installed -- No Changes)

| Library | Version | Purpose | Verified |
|---------|---------|---------|----------|
| leptos | 0.8.17 | Reactive UI framework (CSR mode) | [VERIFIED: Cargo.lock] |
| reactive_graph | 0.2.13 | Signal system (provides RwSignal, LocalStorage) | [VERIFIED: Cargo.lock] |
| wasm-bindgen | 0.2.117 | Rust-JS interop, Closure type | [VERIFIED: Cargo.lock, wasm-bindgen --version] |
| web-sys | 0.3.x | Browser API bindings | [VERIFIED: Cargo.toml] |
| tachys | 0.2.14 | Leptos rendering engine (provides ElementExt) | [VERIFIED: Cargo.lock] |

### Build Tooling (Already Installed)

| Tool | Version | Purpose | Verified |
|------|---------|---------|----------|
| trunk | 0.21.14 | WASM build + dev server | [VERIFIED: trunk --version] |
| wasm-bindgen-cli | 0.2.117 | WASM bindgen codegen | [VERIFIED: wasm-bindgen --version, matches Cargo.lock] |
| wasm32-unknown-unknown | rustup target | Compilation target | [VERIFIED: rustup target list --installed] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `RwSignal::new_local()` | `StoredValue` | StoredValue doesn't support `.set()` reactivity -- not a suitable replacement for signal-driven debounce |
| `.into_any()` for recursive component | `Box<dyn IntoView>` return type | Both work; `.into_any()` is Leptos-idiomatic and recommended by maintainers |
| Fully qualified `web_sys::HtmlElement::style()` | Cast `textarea` to `&web_sys::HtmlElement` first | Both solve the ElementExt collision; cast is cleaner |

**Installation:** No new packages needed. All dependencies are already in Cargo.toml and Cargo.lock.

## Architecture Patterns

### Error-to-Fix Map (Complete)

This is the core of the phase. Each error has been root-caused with a specific fix pattern.

#### Error Group 1: Send/Sync (3 errors in `search_bar.rs:61`)

**Errors:** E0277 (Send), E0277 (Sync), E0599 (`.set()` method unavailable)

**Root cause:** `search_bar.rs:61` creates `RwSignal<Option<Closure<dyn Fn()>>>`. The `wasm-bindgen::Closure<dyn Fn()>` type contains `Box<dyn Fn()>` which is `!Send + !Sync`. `RwSignal::new()` requires `T: Send + Sync + 'static` (bound on `reactive_graph::signal::rw.rs:116`). The E0599 error is a cascade -- `RwSignal::set()` requires the `Update` trait which requires `Send + Sync`. [VERIFIED: reactive_graph-0.2.13/src/signal/rw.rs lines 114-127]

**Fix pattern:** Use `RwSignal::<Option<Closure<dyn Fn()>>, LocalStorage>::new_local(None)`. The `new_local()` constructor on `RwSignal<T, LocalStorage>` only requires `T: 'static`. [VERIFIED: reactive_graph-0.2.13/src/signal/rw.rs lines 149-163]

**File:** `src/client/components/graph/search_bar.rs:61`

**Code change:**
```rust
// BEFORE:
let debounce_closure: RwSignal<Option<Closure<dyn Fn()>>> = RwSignal::new(None);

// AFTER:
use reactive_graph::owner::LocalStorage;
let debounce_closure: RwSignal<Option<Closure<dyn Fn()>>, LocalStorage> = RwSignal::new_local(None);
```

**Note:** The `LocalStorage` type must be imported. In Leptos 0.8, it is re-exported as `leptos::prelude::LocalStorage` or can be imported from `reactive_graph::owner::LocalStorage`. [ASSUMED -- import path may need verification at implementation time]

#### Error Group 2: Ownership / Moved Value (2 errors in `tactic_finder.rs:229-249`)

**Errors:** E0382 x2: `is_active` and `is_disabled` closures moved into multiple closures

**Root cause:** Inside a `.map()` iterator (line 228), closures `is_active` and `is_disabled` are consumed by the first `move ||` closure (the `class=` attribute callback at line 239), leaving them unavailable for the second usage (the `disabled=` attribute at line 249 and the second use in the class closure at line 243).

**Fix pattern:** Wrap the closures in `Signal::derive()` which produces a `Copy`-able signal, or store the closure results in signals. The cleanest approach for Leptos is `Signal::derive()`:

```rust
// BEFORE:
let is_active = { let tactic = tactic.to_string(); move || active.get().as_deref() == Some(&tactic) };
let is_disabled = move || { loading.get() && !is_active() };

// AFTER:
let is_active = {
    let tactic = tactic.to_string();
    Signal::derive(move || active.get().as_deref() == Some(&tactic))
};
let is_disabled = Signal::derive(move || loading.get() && !is_active.get());
```

`Signal` implements `Copy`, so it can be used in multiple closures without ownership issues. [VERIFIED: Leptos 0.8 Signal is Copy because it wraps an arena index]

**File:** `src/client/components/editor/tactic_finder.rs:229-249`

#### Error Group 3: Recursive Opaque Type (2 errors in `decomposition.rs:60`)

**Errors:** E0720 x2: `impl IntoView` return type cannot resolve because `DecompositionNodeView` calls itself recursively

**Root cause:** `DecompositionNodeView` (line 54-163) returns `impl IntoView` and recursively renders `<DecompositionNodeView ... />` at line 154. Rust cannot determine the concrete type of `impl IntoView` because it references itself. This is a known Leptos 0.7+ regression where statically-typed views break recursive components. [CITED: https://github.com/leptos-rs/leptos/issues/3347]

**Fix pattern:** Add `.into_any()` to the component's view output to erase the concrete type:

```rust
// BEFORE:
fn DecompositionNodeView(...) -> impl IntoView {
    view! { ... }
}

// AFTER:
fn DecompositionNodeView(...) -> impl IntoView {
    view! { ... }.into_any()
}
```

The `.into_any()` method converts the statically-typed view into a type-erased `AnyView`, breaking the recursive type resolution. This is the officially recommended approach by Leptos maintainers. [CITED: https://github.com/leptos-rs/leptos/issues/3347]

**File:** `src/client/components/agent/decomposition.rs:60`

#### Error Group 4: API Method Collision (1 error in `chat_input.rs:188`)

**Error:** E0061: `.style()` takes 1 argument but 0 supplied

**Root cause:** `use leptos::prelude::*` brings `tachys::html::element::element_ext::ElementExt` into scope. `ElementExt::style<S>(&self, style: S)` shadows `web_sys::HtmlElement::style(&self) -> CssStyleDeclaration`. When `textarea.style()` is called with no arguments at line 188, Rust resolves to the tachys method which expects one argument. [VERIFIED: tachys-0.2.14/src/html/element/element_ext.rs:42]

The code intends to call the web-sys method to get a `CssStyleDeclaration` for imperative DOM manipulation (setting height for auto-grow textarea).

**Fix pattern:** Use fully-qualified method call to disambiguate:

```rust
// BEFORE:
let style = textarea.style();

// AFTER:
let style: web_sys::CssStyleDeclaration = web_sys::HtmlElement::style(&textarea);
```

This solves both E0061 (wrong argument count) and E0282 (type annotation needed) simultaneously since the return type is now explicit. [VERIFIED: web-sys gen_HtmlElement.rs:319 -- `pub fn style(this: &HtmlElement) -> CssStyleDeclaration`]

**File:** `src/client/components/agent/chat_input.rs:188-189`

#### Error Group 5: Type Annotation (1 error in `chat_input.rs:188`)

**Error:** E0282: type annotations needed for `style` variable

**Root cause:** Same collision as Error Group 4. Resolved by the same fix (fully-qualified call with explicit return type).

### Observatory Feature Flag Pattern

**Cargo.toml addition:**
```toml
[features]
observatory = []  # Excludes editor/agent, enables observatory-only build
```

**Module gating pattern (in component modules):**
```rust
// In src/client/components/mod.rs or similar
#[cfg(not(feature = "observatory"))]
pub mod editor;
#[cfg(not(feature = "observatory"))]
pub mod agent;
```

**Usage sites that reference editor/agent:**
- `src/client/components/layout.rs` -- imports `FileTree`, `EditorIsland`, `InfoViewIsland`, agent components
- `src/client/components/tabs.rs` -- defines `TabId::Editor` and `TabId::Agent`
- `src/client/store.rs` -- provides editor/agent signals in `provide_app_store()`
- `src/client/ws_client.rs` -- handles agent WebSocket messages
- `src/app.rs` -- may reference editor/agent routes

All sites referencing gated modules need corresponding `#[cfg]` guards. The key is that **signal declarations** in `store.rs` are safe to keep (they are just typed values) -- only the module imports and component instantiations need gating.

### Trunk Configuration Fix

**Critical finding:** The `index.html` line 9 reads:
```html
<link data-trunk rel="rust" data-wasm-opt="z" />
```

This does NOT specify `data-cargo-features="client"`. By default, Trunk builds with no features enabled, which means `#[cfg(feature = "client")]` code is excluded. The `main.rs` non-server `main()` is empty, so the WASM binary would have no entry point.

**Required fix:**
```html
<link data-trunk rel="rust" data-wasm-opt="z" data-cargo-features="client" />
```

For observatory builds, a separate index or build command is needed:
```html
<!-- Or for observatory: -->
<link data-trunk rel="rust" data-wasm-opt="z" data-cargo-features="client,observatory" />
```

[ASSUMED -- trunk documentation for `data-cargo-features` attribute. Needs verification during implementation.]

### WASM Entry Point Wiring

**Critical finding:** The `app.rs` module defines `client_app::main()` (the WASM entry point using `console_error_panic_hook`, `console_log`, and `leptos::mount::mount_to_body`), but:

1. `app.rs` is not declared as a module in `lib.rs` or `main.rs`
2. `main.rs` has `#[cfg(not(feature = "server"))] fn main() {}` which is empty
3. No `#[wasm_bindgen(start)]` attribute is present

For Trunk to find the WASM entry point, either:
- **Option A:** Add `pub mod app;` to `lib.rs` (under `#[cfg(feature = "client")]`) and add `#[wasm_bindgen(start)]` to `client_app::main()`
- **Option B:** Move the entry point code into `main.rs` under `#[cfg(not(feature = "server"))]`
- **Option C:** Trunk uses the binary crate's `main()` -- move client bootstrap into `main.rs`

The cleanest approach is Option B/C since Trunk builds the binary crate by default.

[VERIFIED: `app.rs` is an orphan module not imported anywhere. `main.rs` non-server main() is empty.]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Non-Send signal storage | Custom `RefCell`-based state manager | `RwSignal::new_local()` | Leptos has a first-class API for non-Send signals via `LocalStorage` generic parameter |
| Recursive component type erasure | Manual `Box<dyn IntoView>` wrapping | `.into_any()` on the view | Official Leptos pattern, handles the type erasure correctly |
| Method disambiguation | Wrapper traits or helper functions | Fully-qualified method syntax `Trait::method(&self)` | Standard Rust, no code overhead |
| Closure ownership in closures | Manual `Rc<RefCell<>>` wrapping | `Signal::derive()` | Signal is `Copy`, designed for this exact Leptos use case |

## Common Pitfalls

### Pitfall 1: LocalStorage Import Path
**What goes wrong:** `RwSignal::new_local()` compiles but code elsewhere that reads the signal with `.get()`, `.set()`, or `.update()` fails because the generic parameter `S = LocalStorage` must satisfy different trait bounds.
**Why it happens:** `RwSignal<T, LocalStorage>` uses `SendWrapper` internally and panics if accessed from a different thread. In WASM (single-threaded), this is always safe.
**How to avoid:** Ensure all callers of the debounce_closure signal (search_bar.rs lines 171-179) use the same `LocalStorage`-parameterized type. In practice, only the declaration and `.set()` call need updating.
**Warning signs:** Compile error mentioning `Storage` trait bounds not satisfied.

### Pitfall 2: tachys ElementExt Method Collision
**What goes wrong:** Calling `.style()`, `.class()`, or `.attr()` on a web_sys element inside a function that has `use leptos::prelude::*` resolves to the tachys `ElementExt` trait method instead of the web_sys method.
**Why it happens:** `leptos::prelude` re-exports `ElementExt` from tachys which provides `.style(S)` (takes an `IntoStyle` argument). The web_sys method `.style()` (takes no arguments, returns `CssStyleDeclaration`) is shadowed.
**How to avoid:** Use fully-qualified syntax: `web_sys::HtmlElement::style(&element)` or cast to `&web_sys::HtmlElement` then call `.style()` with explicit receiver.
**Warning signs:** E0061 "takes 1 argument but 0 supplied" or E0282 "type annotations needed" on what should be a simple DOM call.

### Pitfall 3: Trunk Feature Flags
**What goes wrong:** `trunk build` compiles the binary crate with no features, producing an empty `main()` and a WASM binary that does nothing.
**Why it happens:** The `<link data-trunk rel="rust">` tag in `index.html` does not specify `data-cargo-features`. Trunk defaults to building with no features.
**How to avoid:** Add `data-cargo-features="client"` to the link tag. For observatory: `data-cargo-features="client,observatory"`.
**Warning signs:** WASM binary loads in browser but shows blank page with no console output.

### Pitfall 4: Recursive Component .into_any() Placement
**What goes wrong:** Adding `.into_any()` to the parent `DecompositionTree` component instead of `DecompositionNodeView` does not fix the error.
**Why it happens:** The recursion occurs in `DecompositionNodeView` (it calls itself at line 154). The parent `DecompositionTree` calls `DecompositionNodeView` but is not recursive itself.
**How to avoid:** Add `.into_any()` to the `view!{}` block in `DecompositionNodeView` specifically.
**Warning signs:** E0720 persists after adding `.into_any()` to the wrong component.

### Pitfall 5: Observatory cfg Gate Cascading
**What goes wrong:** Adding `#[cfg(not(feature = "observatory"))]` to the editor/agent module declarations causes compilation errors in files that import from those modules unconditionally.
**Why it happens:** `layout.rs`, `tabs.rs`, `store.rs`, and `ws_client.rs` all reference editor/agent types without cfg guards.
**How to avoid:** Trace ALL import sites. Every `use crate::client::components::editor::*` and `use crate::client::components::agent::*` must be wrapped in the same `#[cfg]` guard. Signal declarations in `store.rs` can remain (they are just data types), but `provide_context()` calls for editor/agent signals should be gated.
**Warning signs:** "unresolved import" errors when building with `--features "client,observatory"`.

## Code Examples

### Fix 1: search_bar.rs Send/Sync (Verified Pattern)
```rust
// Source: reactive_graph-0.2.13/src/signal/rw.rs:149-163
// BEFORE (line 61):
let debounce_closure: RwSignal<Option<Closure<dyn Fn()>>> = RwSignal::new(None);

// AFTER:
let debounce_closure: RwSignal<Option<Closure<dyn Fn()>>, leptos::prelude::LocalStorage> =
    RwSignal::new_local(None);
```

### Fix 2: tactic_finder.rs Ownership (Verified Pattern)
```rust
// Source: Leptos 0.8 Signal::derive is Copy
// BEFORE (lines 229-234):
let is_active = {
    let tactic = tactic.to_string();
    move || active.get().as_deref() == Some(&tactic)
};
let is_disabled = move || {
    loading.get() && !is_active()
};

// AFTER:
let is_active = {
    let tactic = tactic.to_string();
    Signal::derive(move || active.get().as_deref() == Some(&tactic))
};
let is_disabled = Signal::derive(move || loading.get() && !is_active.get());
```

### Fix 3: decomposition.rs Recursive Type (Cited Pattern)
```rust
// Source: https://github.com/leptos-rs/leptos/issues/3347
// BEFORE (lines 127-162):
fn DecompositionNodeView(...) -> impl IntoView {
    view! {
        <div ...>
            ...
            {children.into_iter().map(|child| {
                view! { <DecompositionNodeView node=child depth=depth + 1 /> }
            }).collect::<Vec<_>>()}
            ...
        </div>
    }
}

// AFTER:
fn DecompositionNodeView(...) -> impl IntoView {
    view! {
        <div ...>
            ...
        </div>
    }
    .into_any()
}
```

### Fix 4: chat_input.rs Style Disambiguation (Verified Pattern)
```rust
// Source: web-sys gen_HtmlElement.rs:319, tachys element_ext.rs:42
// BEFORE (lines 188-189):
let style = textarea.style();
let _ = style.set_property("height", "44px");

// AFTER:
let style: web_sys::CssStyleDeclaration = web_sys::HtmlElement::style(&textarea);
let _ = style.set_property("height", "44px");
```

### Fix 5: Observatory Feature Flag
```toml
# Cargo.toml [features] section
observatory = []  # Excludes editor/agent components
```

```rust
// src/client/components/mod.rs (or wherever editor/agent are declared)
#[cfg(not(feature = "observatory"))]
pub mod editor;
#[cfg(not(feature = "observatory"))]
pub mod agent;
```

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | cargo build (compilation check -- no runtime test framework for WASM) |
| Config file | Cargo.toml (features section) |
| Quick run command | `cargo build --target wasm32-unknown-unknown --features client 2>&1 \| tail -5` |
| Full suite command | `cargo build --target wasm32-unknown-unknown --features client && cargo build --target wasm32-unknown-unknown --features "client,observatory"` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| WASM-01 | Zero Send/Sync errors in client crate | compilation | `cargo build --target wasm32-unknown-unknown --features client 2>&1 \| grep "error"` | N/A (build check) |
| WASM-01 | Zero errors total | compilation | `cargo build --target wasm32-unknown-unknown --features client` (exit code 0) | N/A (build check) |
| WASM-02 | Trunk produces dist/ | build | `trunk build && ls dist/index.html dist/*.wasm` | N/A (build check) |
| WASM-02 | SPA renders in browser | manual | `trunk serve` then open http://127.0.0.1:3000 | N/A (manual) |
| D-08 | Observatory build also compiles | compilation | `cargo build --target wasm32-unknown-unknown --features "client,observatory"` | N/A (build check) |

### Sampling Rate
- **Per task commit:** `cargo build --target wasm32-unknown-unknown --features client 2>&1 | tail -5`
- **Per wave merge:** Full suite: both feature combinations + `trunk build`
- **Phase gate:** Full suite green + manual browser verification before `/gsd-verify-work`

### Wave 0 Gaps
- None -- this phase's validation is compilation-based, no test framework needed

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| wasm32-unknown-unknown | WASM compilation | Yes | rustup target | -- |
| trunk | WASM build + serve | Yes | 0.21.14 | -- |
| wasm-bindgen-cli | WASM bindgen | Yes | 0.2.117 (matches Cargo.lock) | -- |
| Chromium/Firefox | Manual browser verification | Yes (assumed) | -- | -- |

**Missing dependencies with no fallback:** None
**Missing dependencies with fallback:** None

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `leptos::prelude::LocalStorage` is the correct import path for the RwSignal generic parameter | Code Examples, Fix 1 | Low -- may need `reactive_graph::owner::LocalStorage` instead. Easy to fix at compile time. |
| A2 | Trunk respects `data-cargo-features` attribute on `<link data-trunk rel="rust">` | Architecture Patterns, Trunk Configuration Fix | Medium -- if Trunk uses a different mechanism, the build would fail. Easily tested. |
| A3 | `app.rs` `client_app::main()` is the intended WASM entry point but is currently disconnected | Architecture Patterns, WASM Entry Point Wiring | High -- if this is intentional and there's another entry mechanism, the wiring fix could break things. However, currently `main.rs` non-server main() is empty so there IS no working entry point. |

## Open Questions

1. **WASM Entry Point Wiring**
   - What we know: `app.rs` defines `client_app::main()` with `console_error_panic_hook::set_once()`, `console_log::init()`, and `leptos::mount::mount_to_body(App)`. But `app.rs` is not a declared module in `lib.rs` or `main.rs`.
   - What's unclear: Was this an oversight, or is there a planned wiring mechanism?
   - Recommendation: Wire the entry point by either (a) moving the bootstrap code into `main.rs` under `#[cfg(feature = "client")]`, or (b) adding `pub mod app;` to `lib.rs` and annotating with `#[wasm_bindgen(start)]`. Option (a) is simplest.

2. **Observatory Layout Fallback**
   - What we know: `layout.rs` imports editor and agent components. With observatory feature, these are gated out.
   - What's unclear: What should the layout render in place of Editor/Agent tabs?
   - Recommendation: The tab bar should only show Dashboard + Graph tabs. Layout should not render editor/agent panels. This is Claude's discretion per CONTEXT.md.

3. **Warning Cleanup Scope**
   - What we know: 13 warnings exist (unused imports in data modules, unused variable, unnecessary parens). All are trivial.
   - What's unclear: Whether fixing them is in scope or not.
   - Recommendation: Fix all 13 warnings since they are trivial (remove unused imports, add `_` prefix to unused vars, remove parens). This is Claude's discretion per CONTEXT.md.

## Sources

### Primary (HIGH confidence)
- [VERIFIED: Cargo.lock] -- Leptos 0.8.17, reactive_graph 0.2.13, wasm-bindgen 0.2.117, tachys 0.2.14
- [VERIFIED: reactive_graph-0.2.13/src/signal/rw.rs:114-163] -- `RwSignal::new()` requires `Send + Sync`, `RwSignal::new_local()` does not
- [VERIFIED: tachys-0.2.14/src/html/element/element_ext.rs:42] -- `ElementExt::style<S>(&self, style: S)` signature causing collision
- [VERIFIED: web-sys gen_HtmlElement.rs:319] -- `web_sys::HtmlElement::style(&self) -> CssStyleDeclaration`
- [VERIFIED: cargo build output] -- All 9 errors reproduced with exact file/line locations
- [VERIFIED: trunk --version, wasm-bindgen --version] -- Build tooling installed and version-matched
- [VERIFIED: grep for Action::new and Resource::new] -- Zero occurrences in codebase

### Secondary (MEDIUM confidence)
- [CITED: https://github.com/leptos-rs/leptos/issues/3347] -- Recursive component `.into_any()` fix pattern, confirmed by Leptos maintainer

### Tertiary (LOW confidence)
- [ASSUMED] -- `leptos::prelude::LocalStorage` import path (may be `reactive_graph::owner::LocalStorage`)
- [ASSUMED] -- Trunk `data-cargo-features` attribute name (needs testing)

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all versions verified from Cargo.lock and CLI
- Architecture (error fixes): HIGH -- all 9 errors reproduced, root causes verified in source code
- Architecture (observatory feature flag): MEDIUM -- cfg gating pattern is standard Rust, but the cascade of import sites needs careful implementation
- Architecture (entry point wiring): MEDIUM -- the disconnect is verified, but the exact fix pattern depends on Trunk's expectations
- Pitfalls: HIGH -- all derived from direct code analysis

**Research date:** 2026-04-11
**Valid until:** 2026-05-11 (stable -- Leptos 0.8 API unlikely to change)
