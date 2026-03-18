---
phase: 1
slug: full-codebase-audit
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-17
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | lake build (Lean4 compilation) + audit-scan.sh (tag parsing) |
| **Config file** | lakefile.toml |
| **Quick run command** | `lake build PhysProof` |
| **Full suite command** | `lake build && bash scripts/audit-scan.sh` |
| **Estimated runtime** | ~120 seconds (incremental build) |

---

## Sampling Rate

- **After every task commit:** Run `lake build PhysProof`
- **After every plan wave:** Run `lake build && bash scripts/audit-scan.sh`
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 120 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 1-01-01 | 01 | 1 | AUDIT-01 | build+grep | `lake build && grep -r '@audit' PhysProof/` | W0 | pending |
| 1-01-02 | 01 | 1 | AUDIT-03 | build+grep | `lake build && grep -r '@audit.*type:sorry-type' PhysProof/` | W0 | pending |
| 1-02-01 | 02 | 2 | AUDIT-01 | build+grep | `lake build 2>&1 \| tail -5 && grep -c '#print axioms' PhysProof/Targets/YangMillsMassGap.lean PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` | W0 | pending |
| 1-02-02 | 02 | 2 | AUDIT-02 | build+grep | `grep '#print axioms' PhysProof/Targets/*.lean` | W0 | pending |
| 1-03-01 | 03 | 3 | AUDIT-04 | script | `bash scripts/audit-scan.sh --check` | W0 | pending |
| 1-03-02 | 03 | 3 | AUDIT-05 | script | `bash scripts/audit-scan.sh --stats` | W0 | pending |

*Status: pending / green / red / flaky*

---

## Wave 0 Requirements

- [ ] `scripts/audit-scan.sh` — @audit tag parser and aggregator
- [ ] `.audit-db` — JSON database for audit findings (parallel to .sorry-db)

*Existing infrastructure (lake build, sorry-scan.sh) covers build verification.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Severity classification accuracy | AUDIT-04 | Physics judgment required to verify CRITICAL vs HIGH vs MEDIUM | Review 10 sample findings against severity rubric from CONTEXT.md |
| Dashboard rendering | AUDIT-04 | Visual inspection of severity badges and border shapes | Open physproof.thisness.us, click nodes with findings, verify badges/gauge display |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 120s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
