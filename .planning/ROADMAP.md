# Roadmap: PhysProof Proof Integrity Audit

## Overview

This audit transforms PhysProof from a codebase where "proved" can mean anything from genuinely verified to secretly vacuous, into one where every theorem either proves something non-trivial or is honestly marked sorry. The work flows in a strict pipeline: first discover everything that's broken (full scan + custom linters + chain analysis), then fix the structural problems bottom-up through the import DAG (sorry'd types before vacuous proofs), then fix the physics-content problems (placeholder axioms), then prevent regression with automated linting and CI guards.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

- [x] **Phase 1: Full Codebase Audit** - Scan every file, build custom linters, classify all findings by severity, trace sorry chains
- [x] **Phase 2: Structural Fixes** - Fix sorry'd types, sorry'd instances, poisoned morphisms, and vacuous theorems
- [x] **Phase 3: Physics Axiom Strengthening** - Replace placeholder axioms (W6, W3, hasClassicalLimit) with real physics content
- [ ] **Phase 4: Regression Prevention** - Custom env_linters, assert_no_sorry guards, and CI gates to prevent new dishonesty

## Phase Details

### Phase 1: Full Codebase Audit
**Goal**: The complete integrity state of every .lean file is known, classified, and prioritized
**Depends on**: Nothing (first phase)
**Requirements**: AUDIT-01, AUDIT-02, AUDIT-03, AUDIT-04, AUDIT-05
**Success Criteria** (what must be TRUE):
  1. Running `make audit` produces a .audit-db with severity-classified findings covering every file, with CRITICAL/HIGH/MEDIUM/WEAK/LOW ratings and specific justifications
  2. `#print axioms` output is documented inline for every milestone theorem (yang_mills_existence_and_mass_gap, spectral_theorem, stones_theorem, freeScalarField_isWightman, etc.)
  3. A sorry contagion map shows, for each CRITICAL/HIGH finding, how many downstream declarations it affects -- enabling priority-ordered fixing in Phase 2
  4. The dashboard renders severity badges on graph nodes and integrity gauges in detail panels
**Plans:** 3 plans

Plans:
- [x] 01-01-PLAN.md -- Build audit tooling (audit-scan.sh, make audit target)
- [x] 01-02-PLAN.md -- Audit 20 critical/milestone files with @audit tags and #print axioms traces
- [x] 01-03-PLAN.md -- Audit remaining 41 files, compute contagion, extend dashboard visualization

### Phase 2: Structural Fixes
**Goal**: All structurally dishonest proofs are either fixed or honestly restructured
**Depends on**: Phase 1 (need the classified issue list and priority ordering)
**Requirements**: FIX-01, FIX-02, FIX-03, FIX-04, FIX-05
**Success Criteria** (what must be TRUE):
  1. No .lean file contains a sorry'd type definition (`def Foo : Type := sorry`) -- all are replaced with real types or explicit `axiom` declarations
  2. No sorry'd typeclass instance exists on a sorry'd type -- all are either proved on real types or removed
  3. `sl2c_to_lorentz` and any other poisoned morphisms are either proved or restructured so downstream definitions do not silently depend on sorry'd values
  4. Every theorem formerly containing a vacuous conclusion (`exists! E, True`, `exists Phi, True`) now states a non-trivial mathematical claim, and all downstream consumers still typecheck
  5. `lake build` succeeds with no new errors after each batch of fixes
**Plans:** 4 plans

Plans:
- [x] 02-01-PLAN.md -- Fix leaf + mid-level modules (CompactSimple, Curvature, GaugeTransformation, TransferMatrix, PoincareGroup, EpsteinGlaser, StonesTheorem)
- [x] 02-02-PLAN.md -- Fix sorry'd Props (SpectralGapUndecidability) + W6 covariance (WightmanAxioms) + downstream updates
- [x] 02-03-PLAN.md -- Fix target modules (MassGapFromLattice, SpectralGapHierarchy, YangMillsMassGap) + final audit
- [x] 02-04-PLAN.md -- Gap closure: Fix false Gribov statement (add continuity condition) + refresh stale audit-db

### Phase 3: Physics Axiom Strengthening
**Goal**: Placeholder physics axioms encode real physical content instead of `True`
**Depends on**: Phase 2 (structural integrity must be sound before strengthening physics content)
**Requirements**: FIX-06, FIX-07, FIX-08
**Success Criteria** (what must be TRUE):
  1. W6 covariance in WightmanAxioms.lean encodes actual Poincare covariance (U(a,L) phi(f) U(a,L)^-1 = S(L) phi(f_{a,L})) instead of `True`
  2. W3 spectral condition checks that the joint spectrum of the energy-momentum operators lies in the closed forward light cone (not just P_0 >= 0)
  3. `hasClassicalLimit` connects to the actual Yang-Mills equations (the classical limit of the quantum theory reproduces the YM field equations) rather than being a meaningless predicate
  4. All strengthened axioms typecheck and downstream theorem statements (YangMillsMassGap, MassGapFromOS, MassGapFromLattice) still compile
**Plans:** 2 plans

Plans:
- [x] 03-01-PLAN.md -- Strengthen Wightman axioms W3 (full forward light cone) and W6 (full Poincare covariance with spin rep)
- [x] 03-02-PLAN.md -- Strengthen hasClassicalLimit (add Euler-Lagrange operator / Schwinger-Dyson) + fix yangMillsFieldContent (add Lie algebra indices)

### Phase 4: Regression Prevention
**Goal**: Automated tooling prevents new dishonest proofs from entering the codebase
**Depends on**: Phase 1 (linter infrastructure), Phase 3 (all fixes complete -- guards protect the clean state)
**Requirements**: PREV-01, PREV-02, PREV-03
**Success Criteria** (what must be TRUE):
  1. Running `#lint` on any PhysProof module automatically flags new vacuous proofs (True conclusions, trivially-true existentials) and sorry'd type definitions
  2. All 191 resolved theorems have `assert_no_sorry` guards that fail `lake build` if a sorry reappears
  3. `make end` warns when a session introduces new `True` conclusions or sorry'd type definitions
**Plans:** 2 plans

Plans:
- [ ] 04-01-PLAN.md -- Create vacuous env_linter + generate 191 assert_no_sorry guards across 51 files + Makefile targets
- [ ] 04-02-PLAN.md -- Add vacuous diff check and auto-guard generation to make end pipeline

## Progress

**Execution Order:**
Phases execute in numeric order: 1 -> 2 -> 3 -> 4

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Full Codebase Audit | 3/3 | Complete | 2026-03-18 |
| 2. Structural Fixes | 4/4 | Complete | 2026-03-18 |
| 3. Physics Axiom Strengthening | 2/2 | Complete | 2026-03-18 |
| 4. Regression Prevention | 0/2 | In progress | - |
