---
phase: 06-editor-advanced-features
plan: 02
subsystem: ui
tags: [lean4, monaco, statement-verification, leptos, wasm-bindgen, lsp]

# Dependency graph
requires:
  - phase: 06-editor-advanced-features
    provides: TacticFinder sidebar component, tactic signal wrappers, collapsible section pattern, JS bridge pattern
provides:
  - JS bridge functions for statement verification (runVerificationCheck, getStatementAtCursor)
  - CheckResult enum, VerificationScorecard struct, 3 verification signal wrappers in store.rs
  - StatementVerifier Leptos sidebar component with parallel 4-check scorecard
  - Sidebar wiring with FileTree > TacticFinder > StatementVerifier order
affects: [06-03]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Verification check via temporary file insertion: insert #check at file end, capture diagnostics, restore original content in finally block"
    - "Parallel check execution: spawn 4 independent async tasks, track completion with counter signal"
    - "Client-side-only checks: circularity and counterexample return inconclusive without LSP interaction"

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/client/components/editor/statement_verifier.rs
  modified:
    - dashboard/.planning/physproof-studio/js/editor-island.js
    - dashboard/.planning/physproof-studio/src/client/store.rs
    - dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs
    - dashboard/.planning/physproof-studio/src/client/components/editor/mod.rs
    - dashboard/.planning/physproof-studio/src/client/components/sidebar.rs
    - dashboard/.planning/physproof-studio/js/tests/verification.test.ts

key-decisions:
  - "Manual JSON parsing in statement_verifier.rs to avoid serde dependency in WASM client (same pattern as TacticFinder)"
  - "Circularity check always returns inconclusive per RESEARCH Pitfall 3 -- sorry-db dependency analysis is unreliable for deep circularity"
  - "Counterexample check returns inconclusive -- automated negation construction is complex, guidance text points to norm_num/decide"
  - "15-second timeout per LSP-based check with model.setValue restore in finally block"

patterns-established:
  - "Verification scorecard pattern: 4-field struct with CheckResult enum (Pass/Fail/Inconclusive/Running/NotStarted) rendered as icon+text rows with aria-live"
  - "LSP-aware button pattern: disabled with tooltip when LSP disconnected, loading state with text change"
  - "Target selection from cursor: parse declaration regex on current line, set signal if match found"

requirements-completed: [EDIT-05]

# Metrics
duration: 9min
completed: 2026-04-10
---

# Phase 6 Plan 02: Statement Verification Protocol Summary

**Statement verification protocol as guided sidebar workflow: 4-check parallel scorecard (vacuity, circularity, type constraint, counterexample) with LSP-based checks, cursor-based target selection, and file content restoration**

## Performance

- **Duration:** 9 min
- **Started:** 2026-04-10T20:14:56Z
- **Completed:** 2026-04-10T20:24:02Z
- **Tasks:** 2
- **Files modified:** 7

## Accomplishments
- JS bridge with 2 verification functions: runVerificationCheck (whitelist validation, circularity caveat, counterexample guidance, LSP-based vacuity/type_constraint with 15s timeout and file restoration) and getStatementAtCursor (declaration regex extraction)
- CheckResult enum with 5 variants, VerificationScorecard struct with 4 fields, 3 newtype signal wrappers (VerificationResults, VerificationLoading, VerificationTarget) provided in app store
- StatementVerifier Leptos component (293 lines) with collapsible section, target display/selection, LSP-aware Verify button, parallel 4-check execution, pass/fail/inconclusive scorecard with Unicode icons and color coding
- Enhanced verification test suite from 9 stub tests to 21 substantive tests

## Task Commits

Each task was committed atomically:

1. **Task 1: Add verification check JS bridge functions and Rust store types** - `5505d85b` (feat)
2. **Task 2: Create StatementVerifier sidebar component and wire into sidebar** - `9807d59b` (feat)

## Files Created/Modified
- `dashboard/.planning/physproof-studio/js/editor-island.js` - Added runVerificationCheck and getStatementAtCursor exports with input validation, circularity caveat, file restoration
- `dashboard/.planning/physproof-studio/src/client/store.rs` - Added CheckResult enum, VerificationScorecard struct, 3 signal wrappers with provide_context
- `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs` - Added 2 wasm-bindgen extern declarations for verification bridge
- `dashboard/.planning/physproof-studio/src/client/components/editor/statement_verifier.rs` - New StatementVerifier component (293 lines) with parallel 4-check scorecard
- `dashboard/.planning/physproof-studio/src/client/components/editor/mod.rs` - Registered statement_verifier module and re-export
- `dashboard/.planning/physproof-studio/src/client/components/sidebar.rs` - Wired StatementVerifier below TacticFinder
- `dashboard/.planning/physproof-studio/js/tests/verification.test.ts` - Enhanced from 9 stubs to 21 substantive tests

## Decisions Made
- Manual JSON parsing in statement_verifier.rs to avoid serde_json dependency -- keeps WASM binary small, consistent with TacticFinder pattern
- Circularity check is always inconclusive with caveat text (never returns pass) -- per RESEARCH Pitfall 3, sorry-db dependency analysis is unreliable for detecting deep circularity
- Counterexample check returns inconclusive with guidance text -- automated construction of negation is complex, users guided to use norm_num or decide manually
- 15-second timeout per LSP-based check prevents indefinite hanging

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Worktree directory cleaned up during execution**
- **Found during:** Between Task 1 and Task 2
- **Issue:** The worktree directory was removed while the executor was running, losing the Task 1 commit
- **Fix:** Recreated worktree from base commit, re-applied all changes for both tasks
- **Files modified:** None (infrastructure fix)
- **Verification:** All commits landed on the correct branch, all verifications pass

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Infrastructure fix only. All planned functionality delivered as specified.

## Issues Encountered
- Worktree was cleaned up mid-execution. Recreated from base commit and re-applied all changes. Both task commits verified on the correct branch.

## User Setup Required
None - no external service configuration required.

## Known Stubs
None - all components are fully wired. Verification checks require a live Lean4 LSP connection to produce real vacuity/type_constraint results, but all UI states (loading, pass, fail, inconclusive, pending) are fully implemented. Circularity and counterexample intentionally return inconclusive per design (not stubs).

## Next Phase Readiness
- StatementVerifier component and JS bridge ready for integration testing with live Lean4 LSP
- Signal store extended with verification types -- 06-03 (VS Code deep-linking) can follow same patterns
- Sidebar now has three collapsible sections: FileTree, TacticFinder, StatementVerifier

## Self-Check: PASSED

All 8 created/modified files verified present on disk. Both task commits (5505d85b, 9807d59b) verified in git history.

---
*Phase: 06-editor-advanced-features*
*Completed: 2026-04-10*
