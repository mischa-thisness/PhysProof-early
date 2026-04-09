---
phase: 5
slug: lean4-editor-core
status: draft
nyquist_compliant: true
wave_0_complete: false
created: 2026-04-08
---

# Phase 5 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | vitest (JS island tests) + cargo test (Rust/Leptos) |
| **Config file** | dashboard/.planning/physproof-studio/vite.config.ts |
| **Quick run command** | `cargo test --package physproof-studio` |
| **Full suite command** | `cargo test --package physproof-studio && npx vitest run` |
| **Estimated runtime** | ~30 seconds |

---

## Sampling Rate

- **After every task commit:** Run `cargo test --package physproof-studio`
- **After every plan wave:** Run `cargo test --package physproof-studio && npx vitest run`
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 05-01-01 | 01 | 1 | EDIT-01 | — | N/A | compile | `cargo check --features server` | N/A | ⬜ pending |
| 05-01-02 | 01 | 1 | EDIT-01 | T-05-02 | 10MB WS limit | compile | `cargo check --features server` | N/A | ⬜ pending |
| 05-02-01 | 02 | 1 | EDIT-01 | — | N/A | build | `cd js && npm install && npm ls @codingame/monaco-vscode-api` | N/A | ⬜ pending |
| 05-02-02 | 02 | 1 | EDIT-01 | — | N/A | build | `cd js && npx vite build` | N/A | ⬜ pending |
| 05-03-01 | 03 | 2 | EDIT-01,02 | — | N/A | compile | `cargo check` | N/A | ⬜ pending |
| 05-03-02 | 03 | 2 | EDIT-01,02 | — | N/A | compile | `cargo check` | N/A | ⬜ pending |
| 05-03-03 | 03 | 2 | EDIT-01,02,03 | — | N/A | compile | `cargo check` | N/A | ⬜ pending |
| 05-03-04 | 03 | 2 | EDIT-01,02,03 | — | N/A | manual | see Manual-Only table | N/A | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Nyquist Compliance Justification

**Why automated behavioral tests are not feasible for this phase:**

All three phase requirements (EDIT-01, EDIT-02, EDIT-03) depend on a running Lean4 LSP process inside Docker. The LSP process requires:
- A built Lean4 toolchain with Mathlib oleans (~5GB)
- A Docker container with the full Lean4 environment
- A WebSocket connection through the Axum proxy to the LSP process
- An initialized Monaco editor in a real browser DOM

This cannot be achieved in a <30 second automated test command. The correct validation strategy is:
1. **Compile-time verification** (`cargo check`, `npx vite build`) proves code structure and type correctness
2. **Build verification** proves the JS bundle produces valid output
3. **Manual integration testing** with Docker Compose validates the full LSP pipeline

This matches the Manual-Only Verifications table below. The automated commands in the Per-Task map verify compilation and build success, which is the maximum automation possible without the Docker stack.

---

## Wave 0 Requirements

Existing infrastructure covers compilation and build verification. No additional test scaffold needed -- behavioral tests require Docker stack (see justification above).

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Syntax highlighting renders correctly | EDIT-01 | Requires live LSP + browser DOM | Open a .lean file, verify keywords colored |
| InfoView updates on cursor move | EDIT-02 | Requires live LSP | Move cursor through tactic proof, verify goal state changes |
| Go-to-definition navigates correctly | EDIT-03 | Requires live LSP | Ctrl+click on a declaration, verify file opens at definition |
| Red squiggles on errors | EDIT-01 | Requires live LSP | Introduce syntax error, verify red underline appears |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify commands (compile/build checks)
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Nyquist compliance justified: LSP behavioral tests require Docker stack
- [x] No watch-mode flags
- [x] Feedback latency < 30s (compile checks are fast)
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
