---
phase: 10
slug: wasm-compilation-fix
status: approved
nyquist_compliant: true
wave_0_complete: true
created: 2026-04-11
---

# Phase 10 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Compilation-based (cargo build + trunk build) |
| **Config file** | `dashboard/.planning/physproof-studio/Cargo.toml` |
| **Quick run command** | `cargo build --target wasm32-unknown-unknown --features client 2>&1 | tail -5` |
| **Full suite command** | `cargo build --target wasm32-unknown-unknown --features client && cargo build --target wasm32-unknown-unknown --features "client,observatory"` |
| **Estimated runtime** | ~60 seconds (incremental) |

---

## Sampling Rate

- **After every task commit:** Run `cargo build --target wasm32-unknown-unknown --features client 2>&1 | tail -5`
- **After every plan wave:** Run full suite (both feature flag combinations)
- **Before `/gsd-verify-work`:** Both builds must produce zero errors
- **Max feedback latency:** 60 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | Status |
|---------|------|------|-------------|-----------|-------------------|--------|
| 10-01-01 | 01 | 1 | WASM-01 | compilation | `cargo build --target wasm32-unknown-unknown --features client` | ⬜ pending |
| 10-01-02 | 01 | 1 | WASM-02 | compilation | `trunk build` | ⬜ pending |
| 10-02-01 | 02 | 2 | WASM-01 | compilation | `cargo build --target wasm32-unknown-unknown --features "client,observatory"` | ⬜ pending |
| 10-02-02 | 02 | 2 | WASM-02 | manual | Browser render check via `trunk serve` | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠ flaky*

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. Compilation is the test framework -- no additional test files needed.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| SPA renders in browser | WASM-02 | Visual rendering cannot be verified by compilation alone | Run `trunk serve`, open browser, verify dark theme + tab routing + no console panics |

---

## Validation Sign-Off

- [x] All tasks have automated verify or manual verification plan
- [x] Sampling continuity: compilation check after every task
- [x] No watch-mode flags
- [x] Feedback latency < 60s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-04-11
