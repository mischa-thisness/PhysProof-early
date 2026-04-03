---
phase: 1
slug: data-extraction-pipeline
status: approved
nyquist_compliant: true
wave_0_complete: true
created: 2026-04-03
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Python unittest + JSON schema validation |
| **Config file** | none — Wave 0 creates test files |
| **Quick run command** | `python3 scripts/extract-paradigm-data.py && python3 -c "import json; d=json.load(open('.paradigm-data.json')); print('OK:', len(d.get('trust_hierarchy',{}).get('levels',[])), 'levels')"` |
| **Full suite command** | `python3 scripts/extract-paradigm-data.py && python3 tests/test_paradigm_data.py` |
| **Estimated runtime** | ~10 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick run command
- **After every plan wave:** Run full suite command
- **Before `/gsd:verify-work`:** Full suite must be green
- **Max feedback latency:** 10 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 01-01-01 | 01 | 1 | DATA-01, DATA-02, DATA-05 | integration | `python3 scripts/extract-paradigm-data.py` | Wave 0 (Task 1 creates it) | ⬜ pending |
| 01-01-02 | 01 | 1 | DATA-01, DATA-02, DATA-05 | unit | `python3 tests/test_paradigm_data.py` | Wave 0 (Task 2 creates it) | ⬜ pending |
| 01-02-01 | 02 | 2 | DATA-04, DATA-03, DATA-06 | integration | `python3 scripts/extract-paradigm-data.py` | Exists from Plan 01 | ⬜ pending |
| 01-02-02 | 02 | 2 | DATA-04, DATA-03, DATA-06 | unit | `python3 tests/test_paradigm_data.py` | Exists from Plan 01 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `scripts/extract-paradigm-data.py` — Plan 01-01 Task 1 creates the main extraction script skeleton
- [x] `tests/test_paradigm_data.py` — Plan 01-01 Task 2 creates the schema validation test suite

Both Wave 0 artifacts are created by Plan 01-01 (Wave 1), which is the first plan to execute. Every subsequent task has automated verification commands that reference these files.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| L0 count accuracy | DATA-02 | Dynamic Lean output may vary by version | Run script, check L0 count >= 3 and axiom names are plausible kernel axioms |
| @experiment YAML correctness | DATA-04 | New convention, requires human review of first file | Review BellTest.lean @experiment blocks against paper values |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references (Plan 01-01 creates both test files)
- [x] No watch-mode flags
- [x] Feedback latency < 10s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved
