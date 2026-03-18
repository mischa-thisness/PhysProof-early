---
phase: 2
slug: structural-fixes
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-17
---

# Phase 2 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | lake build (Lean4 compilation) + make audit (audit tag validation) |
| **Config file** | lakefile.toml |
| **Quick run command** | `lake build PhysProof` |
| **Full suite command** | `lake build && make audit` |
| **Estimated runtime** | ~120 seconds |

---

## Sampling Rate

- **After every task commit:** Run `lake build PhysProof`
- **After every plan wave:** Run `lake build && make audit`
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 120 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 2-01-01 | 01 | 1 | FIX-01, FIX-04 | build+grep | `lake build && grep -c 'True' PhysProof/Algebra/LieGroup/CompactSimple.lean` | yes | pending |
| 2-01-02 | 01 | 1 | FIX-03, FIX-04 | build+grep | `lake build && grep -c '@audit' PhysProof/Physics/QFT/Axioms/PoincareGroup.lean` | yes | pending |
| 2-02-01 | 02 | 2 | FIX-01, FIX-04 | build+audit | `lake build && make audit` | yes | pending |
| 2-02-02 | 02 | 2 | FIX-04, FIX-05 | build+grep | `lake build && grep -c 'vacuous' PhysProof/Targets/YangMillsMassGap.lean` | yes | pending |

*Status: pending / green / red / flaky*

---

## Wave 0 Requirements

*Existing infrastructure covers all phase requirements.* (`lake build`, `make audit`, `audit-scan.sh` all from Phase 1)

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Physics correctness of strengthened type signatures | FIX-04 | Mathematical content requires physics judgment | Review each strengthened statement against cited reference |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 120s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
