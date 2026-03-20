---
phase: 09-reference-infrastructure
plan: 01
subsystem: infra
tags: [python, scanner, references, lean-comments, json]

# Dependency graph
requires: []
provides:
  - "scripts/scan-references.py -- Python scanner extracting /- REFERENCES ... -/ blocks from Lean files"
  - ".references-db -- JSON output with typed reference entries keyed by file path"
  - "REFERENCES block format established in 10 seed files across 4 entry types"
affects: [09-02-PLAN, dashboard, push-dashboard, end-session]

# Tech tracking
tech-stack:
  added: []
  patterns: ["/- REFERENCES ... -/ block comment format in Lean files", "scan-references.py following sorry-scan.sh pattern"]

key-files:
  created:
    - scripts/scan-references.py
    - .references-db
  modified:
    - PhysProof/Targets/YangMillsMassGap.lean
    - PhysProof/Targets/MassGapFromLattice.lean
    - PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean
    - PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean
    - PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean
    - PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean
    - PhysProof/Physics/Classical/Lagrangian.lean
    - PhysProof/Physics/Classical/Hamiltonian.lean
    - PhysProof/Physics/Classical/Noether.lean
    - PhysProof/Physics/Classical/Maxwell.lean

key-decisions:
  - "Added EXPERIMENT entry (Lamb shift) to WightmanAxioms to ensure all 4 reference types are represented"
  - "REFERENCES blocks placed after @dashboard blocks, before imports -- zero impact on Lean compilation"

patterns-established:
  - "/- REFERENCES ... -/ block format: TYPE: citation, indented url:/description lines, blank-line separated entries"
  - "scan-references.py: glob walk + REF_BLOCK_RE regex + atomic JSON write pattern (matches sorry-scan.sh)"

requirements-completed: [REF-01, REF-02]

# Metrics
duration: 7min
completed: 2026-03-20
---

# Phase 09 Plan 01: Reference Scanner and Seed Data Summary

**Python reference scanner extracting 22 typed references from 10 Lean files into .references-db JSON with all 4 entry types (PAPER, TEXTBOOK, EXPERIMENT, OPEN)**

## Performance

- **Duration:** 7 min
- **Started:** 2026-03-20T21:43:15Z
- **Completed:** 2026-03-20T21:50:25Z
- **Tasks:** 2
- **Files modified:** 12

## Accomplishments
- Created `scripts/scan-references.py` following sorry-scan.sh pattern with regex extraction, auto arXiv URL generation, and atomic JSON write
- Seeded 10 core Lean files with structured REFERENCES blocks containing 22 entries across all 4 types
- Scanner produces valid `.references-db` JSON with stats, file-keyed references, and auto-generated URLs

## Task Commits

Each task was committed atomically:

1. **Task 1: Create scan-references.py scanner** - `956a5b9` (feat)
2. **Task 2: Seed 10 lean files with REFERENCES blocks** - `5da5637` (feat)

## Files Created/Modified
- `scripts/scan-references.py` - Reference scanner (146 lines) walking PhysProof/**/*.lean for /- REFERENCES ... -/ blocks
- `.references-db` - JSON output with 22 entries across 10 files, typed and URL-enriched
- `PhysProof/Targets/YangMillsMassGap.lean` - OPEN (Clay Institute) + PAPER (Jaffe & Witten)
- `PhysProof/Targets/MassGapFromLattice.lean` - PAPER (Wilson 1974) + TEXTBOOK (Montvay & Munster)
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` - TEXTBOOK (Streater & Wightman) + PAPER (Wightman 1956) + TEXTBOOK (Bogolubov et al.) + EXPERIMENT (Lamb & Retherford 1947)
- `PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean` - PAPER (OS I, 1973) + PAPER (OS II, 1975)
- `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` - TEXTBOOK (Reed & Simon) + PAPER (von Neumann 1930)
- `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` - TEXTBOOK (Reed & Simon) + PAPER (Stone 1932)
- `PhysProof/Physics/Classical/Lagrangian.lean` - TEXTBOOK (Arnold) + TEXTBOOK (Goldstein)
- `PhysProof/Physics/Classical/Hamiltonian.lean` - TEXTBOOK (Arnold) + TEXTBOOK (Abraham & Marsden)
- `PhysProof/Physics/Classical/Noether.lean` - PAPER (Noether 1918) + TEXTBOOK (Olver)
- `PhysProof/Physics/Classical/Maxwell.lean` - PAPER (Maxwell 1865) + TEXTBOOK (Jackson)

## Decisions Made
- Added EXPERIMENT entry (Lamb & Retherford 1947) to WightmanAxioms.lean to ensure all 4 reference types (PAPER, TEXTBOOK, EXPERIMENT, OPEN) are represented in the seed data, satisfying the success criterion
- REFERENCES blocks placed after @dashboard blocks and before import statements -- Lean comments have zero compilation impact

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing Critical] Added EXPERIMENT entry for type coverage**
- **Found during:** Task 2 (Seed files with REFERENCES blocks)
- **Issue:** Plan's per-file reference content listed only PAPER, TEXTBOOK, and OPEN types, but success criteria required all 4 types including EXPERIMENT
- **Fix:** Added Lamb & Retherford 1947 EXPERIMENT entry to WightmanAxioms.lean (historically relevant to axiomatic QFT motivation)
- **Files modified:** PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean
- **Verification:** Scanner confirms by_type.EXPERIMENT = 1
- **Committed in:** 5da5637 (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 missing critical functionality for success criteria)
**Impact on plan:** Necessary to meet all-4-types success criterion. No scope creep.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- `.references-db` ready for pipeline integration (end-session.sh step, push-dashboard.sh payload)
- `/api/references` endpoint already exists in Worker -- just needs KV populated via sync
- Plan 09-02 can proceed to integrate scanner into make end pipeline and sync to dashboard

## Self-Check: PASSED

- scripts/scan-references.py: FOUND
- .references-db: FOUND
- Files with REFERENCES blocks: 10 (>= 10)
- Commit 956a5b9 (Task 1): FOUND
- Commit 5da5637 (Task 2): FOUND
- Scanner stats: 10 files, 22 entries, all 4 types present

---
*Phase: 09-reference-infrastructure*
*Completed: 2026-03-20*
