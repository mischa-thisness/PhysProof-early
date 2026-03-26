---
phase: 03
slug: physics-axiom-strengthening
status: draft
nyquist_compliant: true
wave_0_complete: true
created: 2026-03-18
---

# Phase 03 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | `lake build` (Lean 4 type checker) |
| **Config file** | `lakefile.toml` |
| **Quick run command** | `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` |
| **Full suite command** | `lake build` |
| **Estimated runtime** | ~120 seconds (full), ~15 seconds (single file) |

---

## Sampling Rate

- **After every task commit:** Run `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
- **After every plan wave:** Run `lake build`
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 120 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 03-01-01 | 01 | 1 | FIX-07 | compilation | `lake env lean PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` | Existing | ⬜ pending |
| 03-01-02 | 01 | 1 | FIX-06, FIX-07 | compilation | `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` | Existing | ⬜ pending |
| 03-01-03 | 01 | 1 | ALL | compilation | `lake build` | Existing | ⬜ pending |
| 03-02-01 | 02 | 2 | FIX-08 | compilation | `lake env lean PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` | Existing | ⬜ pending |
| 03-02-02 | 02 | 2 | ALL | compilation | `lake env lean PhysProof/Targets/YangMillsMassGap.lean` | Existing | ⬜ pending |
| 03-02-03 | 02 | 2 | ALL | compilation + lint | `lake build && make vacuous` | Existing | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. The Lean 4 type checker is the test framework — code that compiles is correct by construction. `make vacuous` catches True-conclusion regressions.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| W6 encodes correct physics | FIX-06 | Semantic correctness beyond type checking | Read covariance field type signature, verify it matches Streater & Wightman Ch. 3 W6 |
| W3 encodes correct physics | FIX-07 | Semantic correctness beyond type checking | Read spectralCondition field, verify forward light cone matches standard definition |
| hasClassicalLimit has SD connection | FIX-08 | Semantic correctness beyond type checking | Read hasClassicalLimit definition, verify EL operator parameter connects to 2-point function |
| @audit tags removed | ALL | Grep check | `grep -r '@audit.*severity' PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean PhysProof/Targets/YangMillsMassGap.lean` should show fewer findings |

---

## Validation Sign-Off

- [x] All tasks have automated verify (lake build / lake env lean)
- [x] Sampling continuity: every task has a compilation check
- [x] Wave 0 covers all MISSING references (none missing)
- [x] No watch-mode flags
- [x] Feedback latency < 120s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
