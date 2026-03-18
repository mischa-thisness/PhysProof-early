# Requirements: PhysProof Proof Integrity Audit

**Defined:** 2026-03-17
**Core Value:** Every theorem must prove something non-trivial or be honestly marked sorry. No pretending.

## v1 Requirements

Requirements for the proof integrity audit. Each maps to roadmap phases.

### Audit Tooling

- [x] **AUDIT-01**: Every .lean file is analyzed for vacuous theorems (True conclusions, `exists! x, True`, trivially-true existentials)
- [x] **AUDIT-02**: `#print axioms` is run on every milestone theorem and the output documented
- [x] **AUDIT-03**: Every sorry'd type definition (`def Foo : Type := sorry`) and sorry'd instance is identified
- [x] **AUDIT-04**: Every finding is severity-classified (CRITICAL / HIGH / MEDIUM / LOW) with specific justification
- [x] **AUDIT-05**: Sorry chain analysis traces which "proved" theorems transitively depend on sorry'd lemmas

### Fixes — CRITICAL

- [x] **FIX-01**: All sorry'd type definitions are replaced with real types or honest `axiom` declarations
- [x] **FIX-02**: All sorry'd instances (MeasurableSpace, Group, etc.) on sorry'd types are fixed or removed
- [x] **FIX-03**: All poisoned morphisms (`sl2c_to_lorentz`) are either proved or restructured so downstream doesn't depend on sorry'd values

### Fixes — HIGH

- [x] **FIX-04**: All vacuous theorems (`exists! E, True`, `exists Phi, True`) are strengthened to non-trivial statements
- [x] **FIX-05**: Every strengthened statement still typechecks and downstream consumers are updated in the same commit

### Fixes — MEDIUM

- [x] **FIX-06**: W6 covariance placeholder (`True`) is replaced with the actual Poincare covariance condition
- [x] **FIX-07**: W3 spectral condition is strengthened beyond just P_0 >= 0 to full forward light cone
- [x] **FIX-08**: `hasClassicalLimit` is strengthened to connect to actual Yang-Mills equations

### Regression Prevention

- [x] **PREV-01**: Custom `@[env_linter]` integrated with `#lint` catches new vacuous proofs
- [x] **PREV-02**: `assert_no_sorry` guards protect all 145 guardable resolved theorems against sorry regression
- [x] **PREV-03**: CI gate prevents new `True` conclusions or sorry'd type definitions from being committed

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### Dashboard Integration

- **DASH-01**: Per-module health scores displayed on physproof.thisness.us dashboard
- **DASH-02**: Contagion visualization showing sorry dependency chains as graph edges
- **DASH-03**: Audit history tracking integrity improvements over sessions

### Advanced Tooling

- **TOOL-01**: LeanDepViz / LeanParanoia integration for multi-checker verification
- **TOOL-02**: Physics fidelity linter checking definitions against standard references
- **TOOL-03**: Automated fix suggestions for common vacuous patterns

## Out of Scope

| Feature | Reason |
|---------|--------|
| Proving open math problems | Honestly sorry'd statements for genuinely open problems are acceptable |
| New physics modules | This is an audit project, not a feature expansion |
| Performance optimization | Build speed is not the goal |
| Auto-fixing proofs | Too risky -- strengthened statements need human physics judgment |
| Refactoring code style | Only change code to fix integrity issues, not aesthetics |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| AUDIT-01 | Phase 1: Full Codebase Audit | Complete |
| AUDIT-02 | Phase 1: Full Codebase Audit | Complete |
| AUDIT-03 | Phase 1: Full Codebase Audit | Complete |
| AUDIT-04 | Phase 1: Full Codebase Audit | Complete |
| AUDIT-05 | Phase 1: Full Codebase Audit | Complete |
| FIX-01 | Phase 2: Structural Fixes | Complete |
| FIX-02 | Phase 2: Structural Fixes | Complete |
| FIX-03 | Phase 2: Structural Fixes | Complete |
| FIX-04 | Phase 2: Structural Fixes | Complete |
| FIX-05 | Phase 2: Structural Fixes | Complete |
| FIX-06 | Phase 3: Physics Axiom Strengthening | Complete |
| FIX-07 | Phase 3: Physics Axiom Strengthening | Complete |
| FIX-08 | Phase 3: Physics Axiom Strengthening | Complete |
| PREV-01 | Phase 4: Regression Prevention | Complete |
| PREV-02 | Phase 4: Regression Prevention | Complete |
| PREV-03 | Phase 4: Regression Prevention | Complete |

**Coverage:**
- v1 requirements: 16 total
- Mapped to phases: 16
- Unmapped: 0

---
*Requirements defined: 2026-03-17*
*Last updated: 2026-03-17 after roadmap creation*
