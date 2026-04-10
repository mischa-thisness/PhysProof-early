---
phase: 6
slug: editor-advanced-features
status: draft
nyquist_compliant: true
wave_0_complete: false
created: 2026-04-10
---

# Phase 6 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | vitest |
| **Config file** | `dashboard/.planning/physproof-studio/js/vitest.config.mjs` |
| **Quick run command** | `cd dashboard/.planning/physproof-studio/js && npx vitest run --reporter=verbose` |
| **Full suite command** | `cd dashboard/.planning/physproof-studio/js && npx vitest run` |
| **Estimated runtime** | ~10 seconds |

---

## Sampling Rate

- **After every task commit:** Run `npx vitest run --reporter=verbose`
- **After every plan wave:** Run full suite command
- **Before `/gsd-verify-work`:** Full suite must be green
- **Max feedback latency:** 10 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 06-00-01 | 00 | 0 | EDIT-04,05,06 | — | N/A | setup | `npx vitest --version` | N/A | pending |
| 06-00-02 | 00 | 0 | EDIT-04,05,06 | — | N/A | unit | `vitest run` | W0 creates | pending |
| 06-01-01 | 01 | 1 | EDIT-04 | T-06-01,02,03 | Tactic type whitelist | unit | `vitest run tactic-search` | W0 | pending |
| 06-01-02 | 01 | 1 | EDIT-04 | — | N/A | structural | grep checks + vitest | W0 | pending |
| 06-02-01 | 02 | 2 | EDIT-05 | T-06-04,05,06,07 | Check type whitelist, file restore | unit | `vitest run verification` | W0 | pending |
| 06-02-02 | 02 | 2 | EDIT-05 | — | N/A | structural | grep checks | N/A | pending |
| 06-03-01 | 03 | 3 | EDIT-06 | T-06-08 | Path validation | unit | `vitest run vscode-link` | W0 | pending |
| 06-03-02 | 03 | 3 | EDIT-06 | — | N/A | manual | Human verification | N/A | pending |

*Status: pending · green · red · flaky*

---

## Wave 0 Requirements

Plan 06-00-PLAN.md creates all three test stubs:
- [ ] `js/tests/tactic-search.test.ts` — stubs for EDIT-04 tactic discovery
- [ ] `js/tests/verification.test.ts` — stubs for EDIT-05 statement verification protocol
- [ ] `js/tests/vscode-link.test.ts` — stubs for EDIT-06 VS Code deep-linking
- [ ] vitest installed and configured in js/package.json

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Tactic preview shows correct goal state | EDIT-04 | Requires live Lean4 LSP | Insert `exact?` in a sorry, verify InfoView shows matching results |
| VS Code opens at correct line | EDIT-06 | Requires VS Code installed | Click gutter icon, verify VS Code opens correct file:line |
| Statement verification runs all 4 checks | EDIT-05 | Requires live Lean4 LSP | Select a theorem, click Verify, check all 4 results appear |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references (06-00-PLAN.md)
- [x] No watch-mode flags
- [x] Feedback latency < 30s
- [ ] `wave_0_complete: true` set after 06-00 execution
- [ ] `nyquist_compliant: true` confirmed after full test run

**Approval:** nyquist_compliant set to true (Wave 0 plan exists). wave_0_complete remains false until 06-00 executes.
