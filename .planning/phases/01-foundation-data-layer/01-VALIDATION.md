---
phase: 1
slug: foundation-data-layer
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-07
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
| **Full suite command** | `cargo test --features server && trunk build` |
| **Estimated runtime** | ~30 seconds |

---

## Sampling Rate

- **After every task commit:** Run `cargo test --features server`
- **After every plan wave:** Run `cargo test --features server && trunk build`
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| TBD | TBD | TBD | INFRA-01 | — | N/A | integration | `docker compose up -d && curl localhost:3000` | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | INFRA-03 | — | N/A | build | `trunk build` | ❌ W0 | ⬜ pending |
| TBD | TBD | TBD | INFRA-04 | — | N/A | unit | `cargo test --features server` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `Cargo.toml` — workspace with test dependencies
- [ ] `tests/` — integration test stubs for data parsers
- [ ] `docker-compose.yml` — health checks for all 3 services

*If none: "Existing infrastructure covers all phase requirements."*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Dark theme renders correctly | INFRA-03 | Visual verification | Open browser, confirm dark backgrounds and neon accents |
| Panel resize works | INFRA-03 | Interaction | Drag panel dividers, confirm positions persist |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 30s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
