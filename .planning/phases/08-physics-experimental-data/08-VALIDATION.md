---
phase: 8
slug: physics-experimental-data
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-04-10
---

# Phase 8 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | vitest (JS) + cargo test (Rust) |
| **Config file** | `dashboard/.planning/physproof-studio/js/vitest.config.mjs` |
| **Quick run command** | `cd dashboard/.planning/physproof-studio/js && npx vitest run --reporter=verbose` |
| **Full suite command** | `cd dashboard/.planning/physproof-studio/js && npx vitest run` |
| **Estimated runtime** | ~15 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick command
- **After every plan wave:** Run full suite
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 15 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 08-01-01 | 01 | 1 | PHYS-01,02 | unit | `vitest run experiment` | W0 | pending |
| 08-02-01 | 02 | 2 | PHYS-03 | unit | `vitest run narrative` | W0 | pending |
| 08-03-01 | 03 | 2 | PHYS-04 | unit | `vitest run density` | W0 | pending |

---

## Wave 0 Requirements

- [ ] vitest test stubs for experimental data, narrative, density parsers
- [ ] flate2 added to Cargo.toml for compression

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Experimental data panel renders correctly | PHYS-01 | Visual layout verification | Open Dashboard, check Experimental Data section |
| KaTeX renders in NARRATIVE blocks | PHYS-03 | Browser DOM rendering | Browse a narrative document with math |
| Density color gradient on graph nodes | PHYS-04 | Visual verification | Toggle density overlay, check color spectrum |

---

## Validation Sign-Off

- [ ] All tasks have automated verify or Wave 0 dependencies
- [ ] Sampling continuity
- [ ] Wave 0 covers all MISSING references
- [ ] Feedback latency < 15s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
