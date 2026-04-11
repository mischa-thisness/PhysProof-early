---
phase: 9
slug: deployment-any-repo-support
status: ready
nyquist_compliant: true
wave_0_complete: false
created: 2026-04-11
updated: 2026-04-11
---

# Phase 9 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework (Rust)** | cargo test (built-in) |
| **Framework (JS)** | vitest 4.1.4 |
| **Config file (Rust)** | Cargo.toml `[dev-dependencies]` |
| **Config file (JS)** | `js/vitest.config.mjs` |
| **Quick run command (Rust)** | `cargo test --features server` |
| **Quick run command (JS)** | `cd js && npx vitest run` |
| **Full suite command** | `cargo test --features server && cd js && npx vitest run` |

---

## Sampling Rate

- **After every task commit:** `cargo test --features server`
- **After every plan wave:** `cargo test --features server && cd js && npx vitest run`
- **Before `/gsd-verify-work`:** Full suite green

---

## Per-Task Verification Map

| Req ID | Behavior | Test Type | Automated Command | File Exists | Status |
|--------|----------|-----------|-------------------|-------------|--------|
| INFRA-02a | lakefile.toml parsed correctly | unit | `cargo test --features server lake_project` | No | pending |
| INFRA-02b | lakefile.lean parsed with regex | unit | `cargo test --features server lake_project` | No | pending |
| INFRA-02c | Generic sorry scanner finds sorrys | unit | `cargo test --features server generic_sorry` | No | pending |
| INFRA-02d | Import scanner works for any package | unit | `cargo test --features server graph_builder` | No | pending |
| INFRA-02e | Feature tier detection correct | unit | `cargo test --features server project_manager` | No | pending |
| INFRA-05a | PhysProof clone triggers correctly | integration | `cargo test --features server demo_clone` | No | pending |
| INFRA-05b | Welcome screen renders | manual | Human verification | — | pending |
| D-04a | Docker builds succeed | integration | `docker compose build` | CI only | pending |
| D-04b | Studio starts under 60s | integration | `time docker compose up -d && curl --retry 30 localhost:8080/health` | CI only | pending |

*Status: pending / green / red / flaky*

---

## Wave 0 Requirements

- [ ] `tests/lake_project.rs` — covers INFRA-02a, INFRA-02b (lakefile parsing)
- [ ] `tests/generic_sorry.rs` — covers INFRA-02c (sorry scanning without .sorry-db)
- [ ] Test fixtures: sample lakefile.toml and lakefile.lean files for various project layouts
- [ ] Test fixtures: sample .lean files with sorry tokens in comments, strings, and code

---

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | Single-user self-hosted tool |
| V3 Session Management | No | No sessions (stateless REST + WS) |
| V4 Access Control | Partial | Path traversal prevention on project_dir |
| V5 Input Validation | Yes | Validate project paths, lakefile content |
| V6 Cryptography | No | No secrets handled by application |
