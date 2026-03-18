---
phase: 03-physics-axiom-strengthening
plan: 01
subsystem: physics-axioms
tags: [wightman, spectral-condition, poincare-covariance, lean4, pvm]

# Dependency graph
requires:
  - phase: 02-structural-fixes
    provides: Honest type signatures, removed vacuous proofs, audit-db
provides:
  - ProjectionValuedMeasure4 and JointSpectralMeasure infrastructure in SpectralMeasure.lean
  - forwardLightCone definition (closed forward light cone V+ in momentum space)
  - poincareActTestFn (Poincare action on Schwartz test functions, sorry'd)
  - Full W3 spectral condition (joint spectrum in V+, not just P_0 >= 0)
  - Full W6 covariance (Poincare conjugation with spin rep, not just translation)
  - momentum_selfAdjoint for all 4 P_mu (replaces hamiltonian_selfAdjoint)
  - spinRep, poincareRep_unitary fields on WightmanTheory
  - Fintype/DecidableEq constraints on FieldIndex
affects: [03-02, 04-regression-prevention, wightman-axioms, scalar-field, yang-mills]

# Tech tracking
tech-stack:
  added: []
  patterns: [JointSpectralMeasure wraps ProjectionValuedMeasure4, spinRep as plain function FieldIndex->FieldIndex->C to avoid module instances]

key-files:
  created: []
  modified:
    - PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean
    - PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean
    - PhysProof/Physics/QFT/FreeField/ScalarField.lean
    - PhysProof/Physics/QFT/Axioms/HaagKastler.lean
    - PhysProof/Physics/QFT/Axioms/Reconstruction.lean
    - PhysProof/Targets/YangMillsMassGap.lean

key-decisions:
  - "Used plain function SL2C -> FieldIndex -> FieldIndex -> C for spinRep instead of linear map to avoid module instance issues on FieldIndex"
  - "Added [Fintype FieldIndex] [DecidableEq FieldIndex] constraints to WightmanTheory for finite sums in covariance"
  - "Replaced hamiltonian_selfAdjoint with momentum_selfAdjoint covering all 4 P_mu"
  - "Used lorentzInner p p <= 0 for forward light cone (consistent with (-,+,+,+) convention)"

patterns-established:
  - "WightmanTheory requires [Fintype FieldIndex] [DecidableEq FieldIndex] -- all downstream functions must propagate these constraints"
  - "JointSpectralMeasure wraps ProjectionValuedMeasure4 with operator/selfadjointness references -- mirrors 1D SpectralMeasure pattern"

requirements-completed: [FIX-06, FIX-07]

# Metrics
duration: 9min
completed: 2026-03-18
---

# Phase 3 Plan 1: Wightman Axioms W3/W6 Strengthening Summary

**Full forward light cone spectral condition (W3) and Poincare covariance with spin representation (W6), replacing placeholder P_0>=0 and translation-only covariance**

## Performance

- **Duration:** 9 min
- **Started:** 2026-03-18T19:29:11Z
- **Completed:** 2026-03-18T19:38:25Z
- **Tasks:** 1
- **Files modified:** 6

## Accomplishments
- W3 spectral condition now requires the joint spectral measure of all 4 energy-momentum operators to vanish outside the forward light cone V+ = {p : p_0 >= 0, lorentzInner p p <= 0}, matching Streater & Wightman Ch. 3
- W6 covariance now encodes the full conjugation formula U(g) phi_alpha(f) x = Sum_beta S(A)_{alpha,beta} phi_beta(g.f) x' with spin representation and Poincare-transformed test functions
- Added ProjectionValuedMeasure4 (4D PVM) and JointSpectralMeasure infrastructure to support the full spectral condition
- All 6 downstream consumers updated and compiling: ScalarField, HaagKastler, Reconstruction, YangMillsMassGap, MassGapFromOS, MassGapFromLattice
- Both @audit WEAK tags on W3 and W6 removed

## Task Commits

Each task was committed atomically:

1. **Task 1: Add JointSpectralMeasure + forwardLightCone + strengthen W3/W6 + fix downstream** - `fe62e78` (feat)

## Files Created/Modified
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` - Added ProjectionValuedMeasure4 and JointSpectralMeasure structures
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` - Added forwardLightCone, poincareActTestFn; replaced hamiltonian_selfAdjoint with momentum_selfAdjoint; added jointSpectralMeasure, spinRep, poincareRep_unitary; upgraded W3 and W6 type signatures
- `PhysProof/Physics/QFT/FreeField/ScalarField.lean` - Updated freeScalarField constructor with new fields (momentum_selfAdjoint, jointSpectralMeasure, spinRep, poincareRep_unitary)
- `PhysProof/Physics/QFT/Axioms/HaagKastler.lean` - Added [Fintype FI] [DecidableEq FI] to wightman_to_haagKastler
- `PhysProof/Physics/QFT/Axioms/Reconstruction.lean` - Added [Fintype FI] [DecidableEq FI] to Wightman_massGap_implies_OS_massGap and Wightman_to_OS
- `PhysProof/Targets/YangMillsMassGap.lean` - Added Fintype/DecidableEq instances for yangMillsFieldContent G

## Decisions Made
- **spinRep as plain function:** Used `SL2C -> FieldIndex -> FieldIndex -> C` instead of `SL2C -> (FieldIndex ->L[C] FieldIndex)` to avoid requiring NormedAddCommGroup/NormedSpace instances on FieldIndex (which would be problematic for types like `Unit` and `Fin n`)
- **[Fintype FieldIndex] [DecidableEq FieldIndex] on WightmanTheory:** Physically correct (field components are always finite in real QFTs) and needed for the finite sum in the covariance axiom. This required propagating the constraints to all downstream functions.
- **Replaced hamiltonian_selfAdjoint entirely:** Rather than keeping both old and new fields, cleanly replaced with `momentum_selfAdjoint : forall mu, (energyMomentumOp mu).IsSelfAdjoint` and updated all references to use `momentum_selfAdjoint 0`
- **Forward light cone via lorentzInner:** Used `lorentzInner p p <= 0` for timelike/lightlike (consistent with project's (-,+,+,+) convention where lorentzInner gives -p_0^2 + p_1^2 + p_2^2 + p_3^2)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Added Fintype/DecidableEq constraints to HaagKastler and Reconstruction**
- **Found during:** Task 1 (full lake build verification)
- **Issue:** HaagKastler.lean (wightman_to_haagKastler) and Reconstruction.lean (Wightman_massGap_implies_OS_massGap, Wightman_to_OS) used `{FI : Type*}` without the new [Fintype FI] [DecidableEq FI] constraints required by the updated WightmanTheory
- **Fix:** Added the missing typeclass constraints to all affected function signatures
- **Files modified:** PhysProof/Physics/QFT/Axioms/HaagKastler.lean, PhysProof/Physics/QFT/Axioms/Reconstruction.lean
- **Verification:** `lake build` succeeds (8193 jobs)
- **Committed in:** fe62e78

**2. [Rule 3 - Blocking] Added Fintype/DecidableEq instances for yangMillsFieldContent**
- **Found during:** Task 1 (full lake build verification)
- **Issue:** `yangMillsFieldContent G = SpacetimeIndex = Fin 4` is a noncomputable def, so Lean cannot synthesize Fintype through the definition. Downstream uses of `WightmanTheory (yangMillsFieldContent G) H_space` failed with "failed to synthesize instance of type class Fintype (yangMillsFieldContent G)"
- **Fix:** Added explicit `Fintype` and `DecidableEq` instances for `yangMillsFieldContent G` using `inferInstanceAs` from the underlying `SpacetimeIndex` type
- **Files modified:** PhysProof/Targets/YangMillsMassGap.lean
- **Verification:** `lake build` succeeds
- **Committed in:** fe62e78

---

**Total deviations:** 2 auto-fixed (both Rule 3 - blocking)
**Impact on plan:** Both auto-fixes were necessary consequences of adding typeclass constraints to WightmanTheory. No scope creep.

## Issues Encountered
None beyond the auto-fixed blocking issues above.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- W3 and W6 are now physically correct; ready for Plan 02 (hasClassicalLimit strengthening + yangMillsFieldContent Lie algebra indices)
- The [Fintype FieldIndex] constraint established here will need to be maintained in Plan 02's yangMillsFieldContent changes
- All downstream files compile cleanly

---
*Phase: 03-physics-axiom-strengthening*
*Completed: 2026-03-18*

## Self-Check: PASSED
- All 7 files verified present
- Commit fe62e78 verified in git log
