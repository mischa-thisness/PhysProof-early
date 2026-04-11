---
phase: 2
slug: proof-dashboard
status: complete
nyquist_compliant: true
wave_0_complete: false
created: 2026-04-11
updated: 2026-04-11
---

# Phase 2 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | cargo test (native Rust test framework) |
| **Config file** | Cargo.toml `[dev-dependencies]` (tempfile = "3") |
| **Quick run command** | `cargo test --features server` |
| **Full suite command** | `cargo test --features server && cargo check --features client --target wasm32-unknown-unknown` |

---

## Sampling Rate

- **After every task commit:** `cargo test --features server`
- **After every plan wave:** Full test suite
- **Before `/gsd-verify-work`:** All tests green + visual smoke test of dashboard in browser

---

## Per-Task Verification Map

| Req ID | Behavior | Test Type | Automated Command | File Exists | Status |
|--------|----------|-----------|-------------------|-------------|--------|
| PROOF-01 | Sorry table renders 662 entries with correct status breakdown | integration | `cargo test --features server sorry_table_data` | No | pending |
| PROOF-02 | Build output parsing extracts error/warning counts | unit | `cargo test --features server build_parser` | No | pending |
| PROOF-03 | Attempt history correctly ordered by session (most recent first) | unit | `cargo test attempt_history_ordering` | No | pending |
| PROOF-04 | Filter chips correctly filter sorry entries by status/blocker | unit | `cargo test --features client filter_logic` | No | pending |
| PROOF-05 | Burndown chart data correctly computed from metrics snapshots | unit | `cargo test burndown_data` | No | pending |
| PROOF-06 | Health grading produces correct A-F grades for known module data | unit | `cargo test health_grading` | No | pending |
| PROOF-07 | Difficulty calibration tracks changes across attempt_history | unit | `cargo test calibration_data` | No | pending |

*Status: pending / green / red / flaky*

---

## Wave 0 Requirements

- [ ] `tests/dashboard_data.rs` — covers PROOF-01, PROOF-05, PROOF-06, PROOF-07 (data computation tests)
- [ ] `tests/build_parser.rs` — covers PROOF-02 (build output parsing)
- [ ] `tests/health_grading.rs` — covers PROOF-06 (health algorithm with known inputs)
- [ ] WASM compile check for new client components

---

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | Local-only application, no auth |
| V3 Session Management | No | No user sessions |
| V4 Access Control | No | Single-user local application |
| V5 Input Validation | Yes | serde deserialization validates JSON structure; filter inputs are enum-constrained |
| V6 Cryptography | No | No secrets or encryption |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| innerHTML injection via build output | Tampering | `ansi-to-html` strips non-SGR codes; build output is locally generated (trusted source); innerHTML only used in terminal component |
