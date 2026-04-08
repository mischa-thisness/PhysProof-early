---
phase: 4
slug: advanced-graph-features
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-08
---

# Phase 4 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Rust: `cargo test` (unit + integration), JS: `node esbuild.config.mjs` (bundle check) |
| **Config file** | `Cargo.toml` (existing), `js/package.json` (existing) |
| **Quick run command** | `cargo check --features server && cargo check --features client --target wasm32-unknown-unknown` |
| **Full suite command** | `cargo test && cd js && node esbuild.config.mjs` |
| **Estimated runtime** | ~20 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick check
- **After every plan wave:** Run full suite
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 25 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | Status |
|---------|------|------|-------------|-----------|-------------------|--------|
| 04-01-01 | 01 | 1 | GRAPH-04 | unit | `cargo test mathlib_imports` | ⬜ pending |
| 04-01-02 | 01 | 1 | GRAPH-05 | unit | `cargo test critical_path_bfs` | ⬜ pending |
| 04-02-01 | 02 | 1 | GRAPH-03 | build | `cd js && node esbuild.config.mjs` | ⬜ pending |
| 04-03-01 | 03 | 2 | GRAPH-03 | check | `cargo check --features client --target wasm32-unknown-unknown` | ⬜ pending |
| 04-04-01 | 04 | 2 | GRAPH-06 | manual | Browser: contagion badges visible, click highlights chain | ⬜ pending |
| 04-04-02 | 04 | 3 | GRAPH-07 | manual | Browser: 500+ nodes at 30fps in 3D with clustering | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] Inline `#[cfg(test)]` tests in extended graph_builder.rs for Mathlib import scanning and BFS
- [ ] Existing Phase 3 test infrastructure covers framework setup

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| 3D view renders with orbit + fly-through | GRAPH-03 | WebGL visual + camera interaction | Toggle to 3D, orbit, Shift+WASD fly-through |
| Mathlib nodes appear muted with toggle | GRAPH-04 | Visual style verification | Enable Mathlib toggle, verify 40% opacity circles |
| Critical path highlights to Yang-Mills | GRAPH-05 | Visual overlay check | Enable critical path, verify magenta chain |
| Contagion badges + click highlight | GRAPH-06 | Interactive overlay check | Click a sorry'd def, verify orange infection chain |
| 500+ nodes at 30fps in 3D | GRAPH-07 | Performance measurement | Open 3D view, check browser fps counter |

---

## Validation Sign-Off

- [ ] All tasks have automated verify or Wave 0 dependencies
- [ ] Sampling continuity maintained
- [ ] Wave 0 covers all MISSING references
- [ ] Feedback latency < 25s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
