# Phase 10: WASM Compilation Fix - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md -- this log preserves the alternatives considered.

**Date:** 2026-04-11
**Phase:** 10-wasm-compilation-fix
**Areas discussed:** Fix strategy, Observatory feature flag, Verification approach

---

## Fix Strategy

| Option | Description | Selected |
|--------|-------------|----------|
| Fix in-place (Recommended) | Fix each error directly: new_unsync for Send/Sync, Copy derives for moves, Box for recursion, style() arg fix. Minimal changes, keeps current Leptos version. | ✓ |
| Feature-gate broken code | Put editor/agent components behind #[cfg(feature = "full")] so they don't compile for observatory. Fixes by exclusion. | |
| Upgrade Leptos first | Check if a newer Leptos release fixes Send/Sync. More risk but might solve root cause upstream. | |

**User's choice:** Fix in-place
**Notes:** Minimal targeted changes, keep current Leptos version.

---

## Observatory Feature Flag

| Option | Description | Selected |
|--------|-------------|----------|
| Phase 10 (now) | Add observatory feature flag now, but still fix ALL 9 errors so the full client compiles too. Both full and observatory builds work. | ✓ |
| Phase 11 (later) | Just fix compilation in Phase 10. Add observatory feature flag in Phase 11 when stripping editor/agent tabs. | |
| You decide | Claude picks whichever makes the phases cleaner | |

**User's choice:** Phase 10 (now)
**Notes:** Both full and observatory builds must compile after fixes.

---

## Verification Approach

| Option | Description | Selected |
|--------|-------------|----------|
| Trunk serve + browser (Recommended) | Run trunk serve, open browser, verify routes load, dark theme renders, no console panics. Full confidence. | ✓ |
| Cargo build only | Just cargo build --target wasm32 passing. Fast but no rendering verification. | |
| trunk build + static server | Build with trunk, serve dist/ via python3 -m http.server, check in browser. | |

**User's choice:** Trunk serve + browser
**Notes:** Full rendering verification in browser.

---

## Claude's Discretion

- Exact placement of #[cfg] gates (module level vs component level)
- Whether to use Box<dyn IntoView> or named wrapper for recursive component fix
- Warning cleanup (13 warnings) -- fix if trivial, ignore if not

## Deferred Ideas

None -- discussion stayed within phase scope.
