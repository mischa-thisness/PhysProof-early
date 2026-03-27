---
phase: 03-bekenstein-spectral-validation
plan: 02
subsystem: validation
tags: [lean4, hydrogen, rydberg, spectroscopy, codata, measurement, norm_num]

# Dependency graph
requires:
  - phase: 01-measurement-foundation
    provides: Measurement structure, consistentWith predicate, falsifiability pattern
provides:
  - Hydrogen spectral line validation with Rydberg formula predictions
  - rydbergFrequency and hydrogen_1s_2s Measurement definitions with CODATA/Parthey citations
  - Structural predictions (energy_ratio_1s_2s, transition_1s_2s_fraction) proved exactly
  - Measurement-to-prediction consistency proved via interval containment and ratio bounds
  - Falsification chain for wrong energy ratios
affects: [04-testable-prediction, 05-data-pipeline]

# Tech tracking
tech-stack:
  added: []
  patterns: [15-digit Q arithmetic for spectroscopy data, structural prediction pattern (ratio from formula), measurement-vs-prediction interval containment with known correction factors]

key-files:
  created:
    - PhysProof/Validation/SpectralTest.lean
  modified:
    - PhysProof.lean

key-decisions:
  - "Used Dimension.dimensionless for frequency measurements (Hz as pure number in natural unit system)"
  - "Focused on exact structural predictions (ratio = 1/4, fraction = 3/4) rather than attempting to encode the finite-mass correction factor"
  - "Used interval containment [2465 THz, 2468 THz] to show both prediction and measurement fall in same region, with ~1.3 THz residual documented as finite-mass correction"
  - "Proved measured/predicted ratio is between 0.999 and 1.0, demonstrating Rydberg accuracy to 0.1% without corrections"

patterns-established:
  - "Structural prediction pattern: prove algebraic consequences of a formula (ratios, fractions) via norm_num/ring, independent of the constant's value"
  - "Finite-correction interval: when exact prediction differs from measurement by a known correction, show both fall in a common interval and document the physics of the residual"
  - "15-digit Q literal pattern: Lean natively handles 16-digit rational arithmetic for spectroscopic precision"

requirements-completed: [LEAN-09]

# Metrics
duration: 11min
completed: 2026-03-27
---

# Phase 03 Plan 02: Spectral Validation Summary

**Hydrogen 1S-2S spectral validation: Rydberg formula predicts energy ratio 1/4 and transition frequency 3/4*R_inf via norm_num/ring, with measurement consistency proved against CODATA 2018 and Parthey 2011 data (15-digit Q arithmetic)**

## Performance

- **Duration:** 11 min
- **Started:** 2026-03-27T14:44:20Z
- **Completed:** 2026-03-27T14:55:20Z
- **Tasks:** 1
- **Files modified:** 2

## Accomplishments
- Created SpectralTest.lean (301 lines, 0 sorrys) encoding the Rydberg formula and hydrogen spectral measurements
- Proved E_2/E_1 = 1/4 as a structural prediction via norm_num (no physics constants needed)
- Proved f_{1S->2S} = R_inf_freq * 3/4 as algebraic consequence of Rydberg formula via ring
- Encoded Rydberg frequency (3289841960250800 Hz) and 1S-2S transition (2466061413187018 Hz) as Q literals with full citation metadata
- Proved measurement-to-prediction ratio is between 0.999 and 1.0 (Rydberg accurate to 0.1% without corrections)
- Computed rydbergPrediction_1s_2s = 2467381470188100 Hz via norm_num on 15-digit Q arithmetic
- Proved both measurement and prediction fall within common interval [2465 THz, 2468 THz]

## Task Commits

Each task was committed atomically:

1. **Task 1: Create SpectralTest.lean with Rydberg formula, energy ratio proof, and 1S-2S consistency** - `51864d8` (feat)

## Files Created/Modified
- `PhysProof/Validation/SpectralTest.lean` - Hydrogen spectral line validation: Rydberg formula definitions, structural predictions, measurement consistency, falsification chains (301 lines, 0 sorrys)
- `PhysProof.lean` - Added `import PhysProof.Validation.SpectralTest` after BellTest import

## Decisions Made
- Used `Dimension.dimensionless` for frequency measurements -- Hz is a pure number in the validation module's encoding (no SI dimension tracking needed for comparison)
- Focused on exact structural predictions (E_2/E_1 = 1/4, f = R*3/4) as the mathematically interesting results, rather than attempting to encode the electron-to-proton mass ratio for the finite-mass correction
- Used a prediction interval approach for measurement consistency: both the Rydberg prediction and the Parthey measurement fall in [2465 THz, 2468 THz], with the ~1.3 THz residual documented as the finite nuclear mass correction
- Proved the measured/predicted ratio as a separate theorem to quantify the agreement independently of the interval choice
- Avoided `+/-` in Lean block comments to prevent nested comment delimiter issues (used `+-` instead)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed nested block comment delimiters from +/- notation**
- **Found during:** Task 1 (initial compilation)
- **Issue:** `+/-` in docstrings and block comments creates nested `/-` comment openers, causing "unterminated comment" error
- **Fix:** Replaced all `+/-` with `+-` in comments (the Lean standard pattern used in BellTest.lean avoids this by not having `+/-` in comments)
- **Files modified:** PhysProof/Validation/SpectralTest.lean
- **Verification:** Comment delimiter count balanced (23 openers, 23 closers)
- **Committed in:** 51864d8 (part of task commit)

**2. [Rule 1 - Bug] Removed redundant `ring` after `field_simp` in energy_ratio**
- **Found during:** Task 1 (compilation)
- **Issue:** `field_simp` solved the goal completely, leaving `ring` with "No goals to be solved"
- **Fix:** Removed the redundant `ring` tactic
- **Files modified:** PhysProof/Validation/SpectralTest.lean
- **Verification:** Proof compiles clean
- **Committed in:** 51864d8 (part of task commit)

**3. [Rule 1 - Bug] Removed unused `push_cast` tactics**
- **Found during:** Task 1 (compilation warnings)
- **Issue:** `simp [hydrogen_1s_2s]` already normalized casts, making subsequent `push_cast` no-ops
- **Fix:** Removed `push_cast` where redundant (6 occurrences)
- **Files modified:** PhysProof/Validation/SpectralTest.lean
- **Verification:** Zero warnings on compilation
- **Committed in:** 51864d8 (part of task commit)

---

**Total deviations:** 3 auto-fixed (3 bugs)
**Impact on plan:** All auto-fixes were compilation error/warning corrections. No scope creep.

## Issues Encountered
None beyond the auto-fixed issues above.

## Known Stubs
None -- file is sorry-free with all proofs complete.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Spectral validation complete alongside Bekenstein validation (Plan 01)
- Phase 03 fully delivers both LEAN-08 (Bekenstein) and LEAN-09 (Spectral) requirements
- Ready for Phase 04 (TestablePrediction typeclass) which will abstract the Bell/Bekenstein/Spectral patterns into a reusable framework

---
*Phase: 03-bekenstein-spectral-validation*
*Completed: 2026-03-27*
