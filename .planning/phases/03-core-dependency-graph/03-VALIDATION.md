---
phase: 3
slug: core-dependency-graph
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-07
---

# Phase 3 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Rust: `cargo test` (unit + integration), JS: manual browser verification |
| **Config file** | `Cargo.toml` (existing), `tests/` directory for integration tests |
| **Quick run command** | `cargo test --features client graph` |
| **Full suite command** | `cargo test && node tests/dashboard-smoke.js` |
| **Estimated runtime** | ~15 seconds (Rust tests) + ~10 seconds (browser smoke) |

---

## Sampling Rate

- **After every task commit:** Run `cargo test --features client graph`
- **After every plan wave:** Run `cargo test && node tests/graph-smoke.js`
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 25 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 03-01-01 | 01 | 1 | GRAPH-01 | — | N/A | unit | `cargo test scan_declarations` | ❌ W0 | ⬜ pending |
| 03-01-02 | 01 | 1 | GRAPH-01 | — | N/A | unit | `cargo test build_dependency_graph` | ❌ W0 | ⬜ pending |
| 03-01-03 | 01 | 1 | GRAPH-02 | — | N/A | unit | `cargo test derive_proof_status` | ❌ W0 | ⬜ pending |
| 03-02-01 | 02 | 1 | GRAPH-01 | — | N/A | integration | `cargo test graph_api_endpoint` | ❌ W0 | ⬜ pending |
| 03-03-01 | 03 | 2 | GRAPH-01 | — | N/A | manual | Browser: graph renders with nodes | ❌ W0 | ⬜ pending |
| 03-03-02 | 03 | 2 | GRAPH-02 | — | N/A | manual | Browser: click node shows detail panel | ❌ W0 | ⬜ pending |
| 03-04-01 | 04 | 2 | GRAPH-01 | — | N/A | manual | Browser: search finds nodes, filters work | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] Inline `#[cfg(test)]` in `graph_builder.rs` — unit tests for scan_declarations, scan_imports, derive_proof_status, dependent_count (created by Plan 01 Task 1)
- [ ] `tests/dashboard-smoke.js` — existing Puppeteer smoke test covers graph tab rendering

*Existing Rust test infrastructure from Phase 1 covers the framework setup. Inline tests replace external test file per CLAUDE.md convention.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Graph renders 650+ nodes with readable layout | GRAPH-01 | Visual rendering quality requires human judgment | Load graph, verify no overlapping nodes, labels readable at mid-zoom |
| Click node shows correct detail panel | GRAPH-02 | Interactive behavior across d3-dag ↔ Leptos boundary | Click 3 different node types, verify type signature and deps shown correctly |
| Minimap shows full graph with viewport | GRAPH-01 | Visual fidelity check | Zoom to a region, verify minimap shows viewport rectangle |
| Accessibility: dual encoding visible | GRAPH-01 | Pattern/border visual check | Verify each of 5 proof states has distinct pattern, test in grayscale |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 25s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
