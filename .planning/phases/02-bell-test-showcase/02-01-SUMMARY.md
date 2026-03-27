---
phase: 02-bell-test-showcase
plan: 01
subsystem: validation
tags: [lean4, bell-test, measurement, consistency, falsifiability, tsirelson, chsh]

# Dependency graph
requires:
  - phase: 01-lean-core-infrastructure
    provides: Measurement structure, consistentWith predicate, falsifies pattern
provides:
  - Four Bell test experiments as named Measurement definitions with full citations
  - Eight per-experiment theorems (4 LHV violation + 4 QM consistency)
  - Generic reusable lemmas for future Bell/CHSH experiment additions
  - Falsification chain connecting experimental data to theory refutation
  - Squaring trick pattern for rational-irrational comparisons
affects: [03-bekenstein-bound, data-pipeline, dashboard-data-view]

# Tech tracking
tech-stack:
  added: []
  patterns: [squaring-trick-for-sqrt-bounds, simp-def-norm_num-pattern, generic-lemma-plus-named-alias]

key-files:
  created:
    - PhysProof/Validation/BellTest.lean
  modified:
    - PhysProof.lean

key-decisions:
  - "Used tsirelson_bound.1 from BellTheorem.lean instead of re-deriving 2*sqrt(2)=sqrt(8)"
  - "Inlined Set.Icc bounds rather than named abbrevs (simpler proofs, matches Phase 1 pattern)"
  - "Used simp [def_name]; norm_num as standard discharge pattern for all per-experiment proofs"

patterns-established:
  - "Squaring trick: compare rational q against irrational sqrt(n) via q^2 <= n using Real.le_sqrt_of_sq_le"
  - "Generic-plus-alias: write one reusable lemma, then per-data named aliases via simp+norm_num"
  - "Citation-as-code: experiment name, source, DOI, year as structure fields in every Measurement"

requirements-completed: [LEAN-05, LEAN-06, LEAN-07]

# Metrics
duration: 37min
completed: 2026-03-27
---

# Phase 02 Plan 01: Bell Test Showcase Summary

**Four Bell test experiments (1982-2015) formally proved consistent with QM Tsirelson bound and violating classical CHSH bound, with Hensen 2015 falsification chain**

## Performance

- **Duration:** 37 min
- **Started:** 2026-03-27T04:35:06Z
- **Completed:** 2026-03-27T05:12:08Z
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- Four Bell test experiments encoded as Measurement definitions with full citation metadata (DOIs, years, sources)
- Two generic reusable lemmas enabling one-line addition of future experiments
- All eight per-experiment theorems compile with zero sorrys via simp+norm_num pattern
- Falsification chain proves any LHV-predicting theory is refuted by Hensen 2015 data
- Root import registered -- BellTest.lean is part of the full PhysProof build

## Task Commits

Each task was committed atomically:

1. **Task 1: Create BellTest.lean with generic lemmas and four experiment definitions** - `b42f0b4` (feat)
2. **Task 2: Add per-experiment theorems, falsification chains, verification, and root import** - `b203ab7` (feat)

## Files Created/Modified
- `PhysProof/Validation/BellTest.lean` - Four Bell test experiments with QM consistency and LHV violation proofs (232 lines)
- `PhysProof.lean` - Added `import PhysProof.Validation.BellTest` to root imports

## Decisions Made
- Used `tsirelson_bound.1` from BellTheorem.lean directly (avoids re-deriving `2*sqrt(2) = sqrt(8)`, maintains connection to theoretical proof)
- Inlined `Set.Icc 0 2` and `Set.Icc 0 (2 * Real.sqrt 2)` in theorem statements rather than named abbreviations (matches Phase 1 examples, simpler proofs)
- Used `simp [def_name]; norm_num` as the standard discharge pattern for all per-experiment proofs (research-verified, DRY)
- Used rational fractions (`242/100`) instead of decimal notation for all measurement values (required by Lean 4 Q syntax)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Worktree corruption and loss**
- **Found during:** Between Task 1 and Task 2
- **Issue:** The git worktree at `.claude/worktrees/agent-a6229755/` lost its `.lake/` directory (corrupt HEAD reference) and was subsequently cleaned up by another parallel agent. Task 1 commit `6550f49` was lost.
- **Fix:** Recreated BellTest.lean directly in the main project repository. All content identical to the verified worktree version. Split into two commits to preserve per-task commit history.
- **Files modified:** PhysProof/Validation/BellTest.lean
- **Verification:** `lake env lean PhysProof/Validation/BellTest.lean` and `lake build PhysProof.Validation.BellTest` both succeed with zero errors
- **Committed in:** b42f0b4 (Task 1), b203ab7 (Task 2)

---

**Total deviations:** 1 auto-fixed (1 blocking -- infrastructure issue, not code issue)
**Impact on plan:** No impact on deliverables. Same file content, same proofs, same verification. Only the working directory changed from worktree to main repo.

## Issues Encountered
- Worktree `.lake/` directory had a corrupt HEAD reference (`could not resolve 'HEAD' to a commit`). Fixed by symlinking to main project's `.lake/`. This is a known issue with worktrees created from detached HEAD states.
- Background `lake build` processes from other parallel agents occasionally blocked foreground builds. Resolved by building the specific module (`lake build PhysProof.Validation.BellTest`) rather than the full project.

## Known Stubs

None. All definitions are fully implemented with zero sorrys.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- Bell test validation complete -- the pattern of "encode experiment, prove consistency, prove violation" is established
- Bekenstein bound validation (Phase 3) can follow the same architecture but will need pi bounds from Mathlib
- Data pipeline (Phase 5) can use BellTest.lean as the first data source for the `/data` dashboard route
- The squaring trick pattern is reusable for any rational-vs-irrational bound comparison

## Self-Check: PASSED

- PhysProof/Validation/BellTest.lean: FOUND
- .planning/phases/02-bell-test-showcase/02-01-SUMMARY.md: FOUND
- Commit b42f0b4: FOUND (Task 1)
- Commit b203ab7: FOUND (Task 2)
- Sorry count in BellTest.lean: 0
- Compilation: zero errors via lake env lean and lake build

---
*Phase: 02-bell-test-showcase*
*Completed: 2026-03-27*
