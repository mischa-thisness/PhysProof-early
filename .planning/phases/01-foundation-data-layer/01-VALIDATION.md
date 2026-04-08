---
phase: 1
slug: foundation-data-layer
status: ready
nyquist_compliant: true
wave_0_complete: false
created: 2026-04-07
updated: 2026-04-07
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | cargo test (Rust) + Trunk build verification (WASM) |
| **Config file** | Cargo.toml (test profile) |
| **Quick run command** | `cargo test --features server` |
| **Full suite command** | `cargo test --features server && cargo check --features client --target wasm32-unknown-unknown` |
| **Estimated runtime** | ~30 seconds |

---

## Sampling Rate

- **After every task commit:** Run `cargo test --features server`
- **After every plan wave:** Run `cargo test --features server && cargo check --features client --target wasm32-unknown-unknown`
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 01-01-T1 | 01 | 1 | INFRA-01, INFRA-03 | T-01-01 | N/A | build | `cd dashboard/.planning/physproof-studio && cargo check --features server 2>&1 \| tail -5` | W0 | pending |
| 01-01-T2 | 01 | 1 | INFRA-01 | T-01-03 | `:ro` volume mounts for lean4/agent | build | `cd dashboard/.planning/physproof-studio && python3 -c "import yaml; yaml.safe_load(open('docker-compose.yml'))" && echo "YAML valid"` | W0 | pending |
| 01-02-T1 | 02 | 1 | INFRA-04 | T-02-01, T-02-03 | parsers return Result, never unwrap | unit | `cd dashboard/.planning/physproof-studio && PHYSPROOF_ROOT=../../.. cargo test --features server -- data 2>&1 \| tail -20` | W0 | pending |
| 01-02-T2 | 02 | 1 | INFRA-04 | T-02-02 | N/A | unit | `cd dashboard/.planning/physproof-studio && cargo test --features server -- sqlite 2>&1 \| tail -10` | W0 | pending |
| 01-02-T3 | 02 | 1 | D-15 | — | N/A | unit | `cd dashboard/.planning/physproof-studio && PHYSPROOF_ROOT=../../.. cargo test --features server -- journal 2>&1 \| tail -15` | W0 | pending |
| 01-03-T1 | 03 | 2 | INFRA-03 | T-03-01 | clamp drag values to min/max | build | `cd dashboard/.planning/physproof-studio && cargo check --features client --target wasm32-unknown-unknown 2>&1 \| tail -5` | W0 | pending |
| 01-03-T2 | 03 | 2 | INFRA-03 | — | N/A | build | `cd dashboard/.planning/physproof-studio && cargo check --features client --target wasm32-unknown-unknown 2>&1 \| tail -5` | W0 | pending |
| 01-04-T1 | 04 | 2 | INFRA-01, INFRA-04 | T-04-01, T-04-02, T-04-05 | path validation, rate-limit broadcast | integration | `cd dashboard/.planning/physproof-studio && cargo test --features server -- watcher 2>&1 \| tail -10` | W0 | pending |
| 01-04-T2 | 04 | 2 | INFRA-01 | T-04-04 | N/A | build | `cd dashboard/.planning/physproof-studio && cargo check --features client --target wasm32-unknown-unknown 2>&1 \| tail -5` | W0 | pending |

*Status: pending / green / red / flaky*

---

## Wave 0 Requirements

- [ ] `Cargo.toml` -- workspace with test dependencies and feature flags
- [ ] `tests/data_parsers.rs` -- integration test stubs for data parsers
- [ ] `docker-compose.yml` -- health checks for all 3 services
- [ ] `wasm32-unknown-unknown` target installed (`rustup target add wasm32-unknown-unknown`)
- [ ] Trunk installed (`cargo install trunk`)

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Dark theme renders correctly | INFRA-03 | Visual verification | Open browser at localhost:3000, confirm dark backgrounds (#0a0a0f) and neon accents |
| Panel resize works | INFRA-03 | Interaction | Drag panel dividers, confirm sidebar/right/bottom panels resize smoothly |
| Tab switching works | INFRA-03 | Interaction | Click Dashboard/Graph/Editor/Agent tabs, confirm content switches without page reload |
| WebSocket connection indicator | INFRA-01 | Visual | Status bar shows green dot when server is running, red when stopped |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify commands
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all prerequisite dependencies
- [x] No watch-mode flags
- [x] Feedback latency < 30s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** ready
