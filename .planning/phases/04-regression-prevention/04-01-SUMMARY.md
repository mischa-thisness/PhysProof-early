---
phase: 04-regression-prevention
plan: 01
subsystem: tooling
tags: [linter, env_linter, assert_no_sorry, regression, lean4, meta-programming]

# Dependency graph
requires:
  - phase: 01-full-codebase-audit
    provides: audit-db with severity-classified findings
  - phase: 03-physics-axiom-strengthening
    provides: clean codebase state to protect
provides:
  - Lean-native env_linter catching vacuous True declarations at build time
  - 145 assert_no_sorry regression guards across 43 .lean files
  - generate-guards.py script for idempotent guard management
  - Makefile targets for lint, guard-check, guard-generate
affects: [04-02-PLAN, make-end-pipeline]

# Tech tracking
tech-stack:
  added: [Batteries.Tactic.Lint env_linter API, Mathlib.Util.AssertNoSorry]
  patterns: [env_linter for custom build-time checks, namespace-aware guard generation]

key-files:
  created:
    - PhysProof/Linter.lean
    - scripts/generate-guards.py
  modified:
    - PhysProof.lean
    - Makefile
    - 43 PhysProof/**/*.lean files (guard insertion)
    - 5 files with @[nolint vacuousDecl] annotations

key-decisions:
  - "Used #lint only vacuousDecl in PhysProof (package scope) instead of in all (global scope) for performance"
  - "Added isNolintedFieldProjection helper to suppress auto-generated field projections when parent structure has nolint"
  - "Placed assert_no_sorry guards at end of file inside namespace blocks for correct name resolution"
  - "Script resolves sub-namespace qualified names (e.g., SpecialUnitaryGroup.instGroup) from .sorry-db short names"
  - "Skip list of 20 transitively-sorry declarations maintained manually (script cannot detect transitive sorry)"
  - "145 guards verified vs 192 done entries = 47 skipped (23 unresolvable names + 24 transitive sorry)"

patterns-established:
  - "env_linter pattern: public meta section + namespace + @[env_linter] for custom Lean linters"
  - "Guard generation pattern: idempotent Python script reading .sorry-db with --check/--dry-run modes"

requirements-completed: [PREV-01, PREV-02]

# Metrics
duration: 27min
completed: 2026-03-18
---

# Phase 04 Plan 01: Vacuous Declaration Linter + Assert No Sorry Guards Summary

**Lean-native env_linter catching vacuous True declarations at build time plus 145 assert_no_sorry regression guards across 43 files**

## Performance

- **Duration:** 27 min
- **Started:** 2026-03-18T20:40:15Z
- **Completed:** 2026-03-18T21:07:00Z
- **Tasks:** 2
- **Files modified:** 48

## Accomplishments
- Created PhysProof/Linter.lean with @[env_linter] vacuousDecl detecting True conclusions, exists-True bodies, and True-typed structure fields
- Linter correctly respects @[nolint vacuousDecl] on both structures and their auto-generated field projections
- Generated 145 assert_no_sorry guards across 43 .lean files with namespace-aware name resolution
- Added Makefile targets: lint, guard-check, guard-generate
- Full `lake build` passes with 0 linter errors and all guards green

## Task Commits

Each task was committed atomically:

1. **Task 1: Create vacuous declaration env_linter and integrate into build** - `6dce512` (feat)
2. **Task 2: Generate assert_no_sorry guards and add Makefile targets** - `6f545e7` (feat)

## Files Created/Modified
- `PhysProof/Linter.lean` - Custom env_linter catching vacuous declarations
- `PhysProof.lean` - Added import PhysProof.Linter + #lint only vacuousDecl in PhysProof
- `scripts/generate-guards.py` - Idempotent guard generation from .sorry-db
- `Makefile` - Added lint, guard-check, guard-generate targets
- 5 files with `@[nolint vacuousDecl]` for known placeholder structures
- 43 .lean files with assert_no_sorry guard sections

## Decisions Made
- Placed `#lint only vacuousDecl in PhysProof` (not `in all`) to avoid scanning 390k Mathlib declarations
- Added `isNolintedFieldProjection` to the linter so @[nolint vacuousDecl] on a structure also suppresses its field projections
- Maintained a manual TRANSITIVE_SORRY_SKIP set of 20 declarations that are marked "done" in .sorry-db but transitively use sorry
- Script uses namespace-tracking to resolve names like `SpecialUnitaryGroup.instGroup` from the short `instGroup` in .sorry-db

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Fixed @[nolint vacuousDecl] on imported declarations**
- **Found during:** Task 1
- **Issue:** Cannot add @[nolint] attribute to declarations in imported modules via `attribute [nolint]`
- **Fix:** Added `import PhysProof.Linter` to each file needing @[nolint vacuousDecl] and placed annotation at definition site
- **Files modified:** 5 files with nolint annotations
- **Committed in:** 6dce512 (Task 1 commit)

**2. [Rule 3 - Blocking] Fixed field projection false positives**
- **Found during:** Task 1
- **Issue:** Auto-generated field projections (e.g., `LieGroupRep.smooth : ... -> True`) triggered the linter independently of their parent structure
- **Fix:** Added `isNolintedFieldProjection` helper that checks if parent structure has @[nolint vacuousDecl]
- **Files modified:** PhysProof/Linter.lean
- **Committed in:** 6dce512 (Task 1 commit)

**3. [Rule 3 - Blocking] Fixed namespace resolution for guards**
- **Found during:** Task 2
- **Issue:** assert_no_sorry guards placed after `end PhysProof` couldn't resolve unqualified names
- **Fix:** Script tracks namespace stack and generates qualified names; guard blocks wrapped in `namespace PhysProof`
- **Files modified:** scripts/generate-guards.py
- **Committed in:** 6f545e7 (Task 2 commit)

**4. [Rule 3 - Blocking] Fixed files without import statements**
- **Found during:** Task 2
- **Issue:** Brainfuck.lean has no `import` lines; script couldn't insert AssertNoSorry import
- **Fix:** Script now handles files without imports by inserting after dashboard header block
- **Files modified:** scripts/generate-guards.py
- **Committed in:** 6f545e7 (Task 2 commit)

**5. [Rule 1 - Bug] Handled transitively-sorry false "done" entries**
- **Found during:** Task 2
- **Issue:** 24 .sorry-db entries marked "done" transitively depend on sorry (via helpers/instances)
- **Fix:** Maintained TRANSITIVE_SORRY_SKIP set in script; 145 guards verified (not 192)
- **Files modified:** scripts/generate-guards.py
- **Committed in:** 6f545e7 (Task 2 commit)

---

**Total deviations:** 5 auto-fixed (2 blocking, 2 blocking, 1 bug)
**Impact on plan:** All auto-fixes necessary for correctness. Guard count is 145 instead of 191 due to stale/transitive-sorry entries in .sorry-db -- this is the correct behavior (guarding transitively-sorry declarations would break the build).

## Issues Encountered
- ExistsUnique constant doesn't exist in current Lean 4 / Mathlib version -- removed that check from the linter
- The .sorry-db has 47 entries marked "done" that can't be guarded: 23 with unresolvable declaration names and 24 with transitive sorry dependencies
- These are genuine data quality issues in .sorry-db that should be addressed separately

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Linter and guards are in place, ready for 04-02 (make end pipeline integration)
- The 47 skipped entries indicate .sorry-db needs cleanup (future work)
- Any new vacuous declaration will fail `lake build` immediately

## Self-Check: PASSED

All files exist, all commits found, all content verification checks pass:
- PhysProof/Linter.lean: FOUND with @[env_linter]
- scripts/generate-guards.py: FOUND with assert_no_sorry
- PhysProof.lean: has import + #lint only
- Makefile: has guard-check + guard-generate
- 43 files contain assert_no_sorry guards (>= 40 threshold met)
- Commits 6dce512 and 6f545e7 verified in git log

---
*Phase: 04-regression-prevention*
*Completed: 2026-03-18*
