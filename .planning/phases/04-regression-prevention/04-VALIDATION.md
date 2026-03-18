---
phase: 04
slug: regression-prevention
status: draft
nyquist_compliant: true
wave_0_complete: true
created: 2026-03-18
---

# Phase 04 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | `lake build` (Lean 4 type checker + env_linter) + `make vacuous` + `make guard-check` |
| **Config file** | `lakefile.toml` |
| **Quick run command** | `lake env lean PhysProof/Linter.lean` |
| **Full suite command** | `lake build && make vacuous && make guard-check` |
| **Estimated runtime** | ~150 seconds |

---

## Sampling Rate

- **After every task commit:** Run `lake env lean` on modified files
- **After every plan wave:** Run `lake build`
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 150 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 04-01-01 | 01 | 1 | PREV-01 | compilation | `lake env lean PhysProof/Linter.lean && lake build` | New file | ⬜ pending |
| 04-01-02 | 01 | 1 | PREV-02 | compilation | `lake build` | Existing files | ⬜ pending |
| 04-02-01 | 02 | 2 | PREV-03 | script | `bash scripts/end-session.sh --dry-run` | Existing file | ⬜ pending |
| 04-02-02 | 02 | 2 | PREV-02 | script | `make guard-check` | New target | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. `lake build` is the primary test. New scripts and Makefile targets are created as part of the phase tasks themselves.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Linter error messages are clear | PREV-01 | Message quality is subjective | Read #lint output, verify messages explain what's wrong and how to fix |
| make end warning is visible | PREV-03 | Output formatting | Run make end (or --dry-run), verify warning stands out in terminal output |

---

## Validation Sign-Off

- [x] All tasks have automated verify
- [x] Sampling continuity: every task has a compilation/script check
- [x] Wave 0 covers all MISSING references (none missing)
- [x] No watch-mode flags
- [x] Feedback latency < 150s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
