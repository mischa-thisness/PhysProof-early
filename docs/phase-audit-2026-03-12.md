# PhysProof Phase Effectiveness Audit — 2026-03-12

Deep research audit of the PhysProof phase architecture, covering Mathlib coverage,
mathematical viability, phase ordering, and source code correctness.

---

## Executive Summary

The phase architecture is **fundamentally sound** and well-aligned with standard mathematical
physics textbooks (Reed & Simon, Streater & Wightman). PhysProof is the **first project in
any proof assistant** to formalize the Wightman axioms and the Yang-Mills mass gap statement.

However, there are **4 structural gaps**, **3 source code bugs**, and **significant
parallelization opportunities** that should be addressed.

---

## 1. STRUCTURAL GAPS (Missing Phases)

### Gap A: Bounded Spectral Theorem (insert between 1C and 1D)

The phases assume "apply Mathlib's existing spectral theory for bounded self-adjoint operators."
**Mathlib does NOT have this.** What exists:
- Continuous Functional Calculus (CFC) for C*-algebras
- Finite-dimensional spectral theorem
- PR #36520 (compact self-adjoint spectral theorem) just opened March 2026

What's missing:
- Projection-valued measures (PVMs)
- Bounded self-adjoint spectral theorem on infinite-dim Hilbert spaces
- Borel functional calculus

**Action:** Add Phase 1.5 — build bounded spectral theorem from CFC, or build PVMs directly.
Estimated: 500-1500 lines.

### Gap B: Poincare Group (prerequisite for Phase 3)

`RestrictedLorentzGroup` and `PoincareCover` are sorry'd **types** (not sorry'd proofs).
This means every downstream definition using these types carries no mathematical content.

Needs:
- SL(2,C) as universal cover of SO+(1,3)
- Semidirect product with R^4 (NOT direct product — current code uses product, which is wrong)
- Representation theory on Hilbert spaces

PhysLean has the Lorentz group but NOT the Poincare group or its representations.

**Action:** Add Phase 2.5 — build Poincare group with proper semidirect product structure.

### Gap C: Operator-Valued Distributions (prerequisite for Phase 3)

The Wightman axioms require fields as operator-valued tempered distributions.
Currently `WightmanAxioms.lean` uses `SchwartzSpace4 -> (H ->L[C] H)` (bounded operators),
but physical field operators are unbounded. No phase addresses building the OVD type.

Mathlib has `SchwartzMap` and tempered distributions progressing well.
The step to operator-valued distributions is entirely new work.

**Action:** Add Phase 2.7 — build operator-valued distribution infrastructure.

### Gap D: Quantization Bridge (between Phase 2C and Phase 3)

Phase 2C gives classical Yang-Mills. Phase 3 gives the quantum axiom framework.
The gap IS the Millennium Problem. For a formal statement this is acceptable,
but the plan should explicitly acknowledge this.

The free field (Phase 4) completely bypasses Phase 2 — it uses canonical quantization
via Fock space, no gauge geometry needed.

**Action:** Add a note in CLAUDE.md clarifying that Phase 2 feeds only into Phase 5
(the theorem statement), not Phase 4 (free field verification).

---

## 2. SOURCE CODE BUGS (Fix Before Continuing)

### Bug 1: `adjoint.domain_dense` asserted unconditionally

**File:** `PhysProof/Analysis/UnboundedOperator/Adjoint.lean`

D(T*) is only dense when T is **closable**. The current `adjoint` definition produces an
`UnboundedOperator` (which requires dense domain) for any T, hiding an incorrect assumption
behind sorry.

**Fix:** Either:
- Add `(hclosable : T.IsClosable)` hypothesis to `adjoint`, or
- Use a weaker structure without the density requirement for the general case, and
  only produce `UnboundedOperator` when closability is known

### Bug 2: Sorry'd types in Connection.lean

**File:** `PhysProof/Geometry/FiberBundle/Connection.lean`

`LieAlgebraOf` and `TangentData` are `Type* := sorry`. Everything downstream is vacuously
well-typed but mathematically empty. This is qualitatively worse than sorry'd proofs —
the type signatures don't constrain anything.

**Fix:** Define these as actual types (even if their content is sorry'd):
- `LieAlgebraOf G` should be the tangent space at identity (or use Mathlib's `LieAlgebra`)
- `TangentData` should be a structure with the right fields, sorry'd individually

### Bug 3: Schwartz space type mismatch

**File:** `PhysProof/Physics/QFT/FreeField/ScalarField.lean`

`massShellRestriction` takes `SchwartzMap R (Fin 4 -> R)` (domain R, codomain Fin 4 -> R).
But `WightmanTheory.fieldOps` expects `SchwartzSpace4 = SchwartzMap (EuclideanSpace R (Fin 4)) R`.
These are incompatible types that would cause a type error if sorry's were removed.

**Fix:** Change `massShellRestriction` to accept `SchwartzSpace4` consistently.

---

## 3. PARALLELIZATION

### Current (serial) ordering:
```
Phase 1A -> 1B -> 1C -> 1D -> 1E -> Phase 2A -> 2B -> 2C -> Phase 3 -> Phase 4 -> Phase 5
```

### Recommended (parallel) ordering:
```
Track A (Analysis):     1A -> 1B -> 1C -> [1.5] -> 1D -> 1E ──┐
Track B (Geometry):     2A -> 2B -> 2C ────────────────────────┤
Track C (Prerequisites): [2.5 Poincare] + [2.7 OVD] ──────────┤
                                                               ├─> Phase 3 -> Phase 4 -> Phase 5
```

Phase 4 (free field) does NOT depend on Phase 2 (geometry) at all.
The free field goes: one-particle Hilbert space -> Fock space -> field operators -> Wightman.
No bundles or connections needed. Phase 2 feeds only into Phase 5.

---

## 4. MATHLIB COVERAGE REALITY CHECK

| PhysProof Dependency | Mathlib Status | Severity |
|---|---|---|
| Unbounded operators (basic) | `LinearPMap` + adjoint exist | Medium |
| Unbounded spectral theory | Nothing | **Critical** |
| Projection-valued measures | Nothing | **Critical** |
| Bounded spectral theorem | CFC exists; compact case PR just opened | High |
| Principal bundles | 1 stalled PR (Oct 2025) | High |
| Connections / curvature | WIP PR, 600 commits, blocked | High |
| Schwartz space | Solid | Low |
| Tempered distributions | Active PRs | Medium |
| Operator-valued distributions | Nothing | **Critical** |
| C0-semigroups / Stone's theorem | Nothing | **Critical** |
| Gaussian measures on Hilbert spaces | Nothing | **Critical** |
| Differential forms | Merged late 2025 | Low |
| LieGroup class | Exists | Low |
| Haar measure | Exists | Low |
| Sobolev spaces | WIP PR, stalled | High |

7 items rated **Critical** (absent entirely). The full stack for Yang-Mills is years away —
but PhysProof is contributing key pieces (unbounded operators, Wightman axioms).

### Note on LinearPMap

Mathlib already has `LinearPMap` with:
- Closed operators, closability, closure, cores
- Adjoint domain and adjoint operator (inner product spaces)
- `IsSelfAdjoint` for unbounded operators

PhysProof's `UnboundedOperator` is a parallel structure. Consider evaluating whether to
align with or wrap `LinearPMap` to benefit from existing Mathlib infrastructure.

---

## 5. YANG-MILLS VIABILITY ASSESSMENT

### What the Clay problem actually requires (Jaffe & Witten 2000):

1. **Existence:** Construct a QFT satisfying Wightman OR Osterwalder-Schrader axioms
2. **Mass gap:** Hamiltonian spectrum is {0} union [Delta, infinity) for some Delta > 0
3. **Non-triviality:** Not the free vacuum
4. **Classical limit:** Arises from the YM Lagrangian
5. **Gauge group:** ANY compact simple Lie group G
6. **Weak existence explicitly excluded** (Footnote 2, p.12)

### Current state of the mathematical problem:

- **Balaban (1984-1989):** UV stability for 4D lattice YM — deepest progress but no mass gap
- **Nobody has continued Balaban's program** for 4D YM
- **Cao-Sheffield (2023-2025):** Wilson loop / area law results — lattice only, no continuum limit
- **Chandra-Chevyrev-Hairer-Shen (2022):** Stochastic YM in 2D only
- **Expert consensus:** Steps 4+5 (continuum limit + infinite volume limit with mass gap) remain completely open. "New ideas are needed." (Jaffe-Witten p.12)
- **No claimed proofs have been accepted** (Jacobsen 2025 withdrawn, Lim 2023 and Farinelli 2014 unverified)

### Realistic tiers for PhysProof:

| Tier | Target | Feasibility |
|---|---|---|
| **1** | Clean up theorem statement, fix type issues, build Poincare group | Weeks |
| **2** | Complete unbounded operator spectral theory + Fock space + free field mass gap | Months |
| **3** | Full Wightman axiom verification for free scalar field (FIRST IN ANY PROOF ASSISTANT) | 6-12 months |
| **4** | Yang-Mills mass gap | Beyond current mathematical knowledge |

---

## 6. SOURCE CODE STATUS

Across 10 key files: ~61 definitions, ~31 theorems.
**Only 5 proven** (3 non-trivially, 2 trivially). Everything else sorry'd.

Non-trivially proven:
- `IsClosed.isClosable` (Basic.lean) — cleanest proof in the project
- `IsSelfAdjoint.isSymmetric` (Adjoint.lean) — non-trivial dependent rewrites
- `onShellEnergy_pos` (ScalarField.lean) — via `positivity`

### Additional issues found:

- **SpectralTheorem.lean:** `functionalCalculus_comp` has sorry IN ITS STATEMENT (not just proof).
  Not a well-formed mathematical claim. Same for `functionalCalculus_polynomial` (trivialized to `True`).

- **StonesTheorem.lean:** `stones_theorem_forward` has sorry in conclusion type.
  `generator.toFun` is entirely sorry'd (definition, not just proof) — downstream tainted.
  `UnitaryOp` defined standalone instead of using Mathlib's `unitary (H ->L[C] H)`.

- **WightmanAxioms.lean:** `covariance` and `locality` are `True` placeholders.
  `PoincareGroup` is defined as direct product (should be semidirect).
  Field operators use bounded ops (`H ->L[C] H`) instead of unbounded.

- **YangMillsMassGap.lean:** `hasClassicalLimit` takes `fun _ => sorry` as classical action —
  condition is vacuous. `yangMillsFieldContent` missing Lie algebra index.

- **Connection.lean:** Most sorry-heavy file. ~12 sorry's. Essentially an outline.

---

## 7. RECOMMENDED EXECUTION ORDER

### Batch 1: Fix Source Bugs (do first — prevents wrong assumptions propagating)
1. Fix `adjoint.domain_dense` closability hypothesis
2. Fix `Connection.lean` sorry'd types → real types with sorry'd content
3. Fix `ScalarField.lean` Schwartz space type to match `WightmanAxioms.lean`
4. Fix `PoincareGroup` from direct product to semidirect product (even if sorry'd)
5. Fix theorem statements that have sorry in conclusions (SpectralTheorem, StonesTheorem)

### Batch 2: Add Missing Phases to CLAUDE.md
1. Add Phase 1.5 (bounded spectral theorem / PVM bridge)
2. Add Phase 2.5 (Poincare group)
3. Add Phase 2.7 (operator-valued distributions)
4. Mark Phases 1 and 2 as parallel tracks
5. Note Phase 4 independence from Phase 2
6. Break Phase 4 into sub-milestones:
   - 4A: Fock space + creation/annihilation
   - 4B: Free Hamiltonian self-adjointness
   - 4C: Spectrum of free Hamiltonian (mass gap = m)
   - 4D: Full Wightman axiom verification

### Batch 3: Evaluate LinearPMap Alignment
1. Audit overlap between PhysProof's `UnboundedOperator` and Mathlib's `LinearPMap`
2. Decide: wrap, align, or keep separate
3. If aligning, refactor Phase 1A-1B accordingly

### Batch 4: Continue Proving (current critical path)
Per session-003's recommendation:
1. Prove `spectrum_real` (Phase 1C)
2. Prove `IsSelfAdjoint.isClosed` (Phase 1B)
3. Continue: `resolvent_identity`, then spectral measures

---

## References

- Jaffe & Witten (2000): Official Clay Millennium Problem statement (14 pages)
- Reed & Simon, Methods of Modern Mathematical Physics, Vol. I-IV
- Schmudgen, Unbounded Self-adjoint Operators on Hilbert Space (bounded transform, Thm 5.9)
- Balaban (1984-1989): Lattice gauge theory UV stability series
- Cao-Sheffield (2023-2025): Wilson loop / area law program
- Moritz Doll (arXiv:2510.24060): First tempered distribution formalization in Lean
- Dedecker-Loreaux (arXiv:2501.15639): CFC for C*-algebras in Mathlib
- PhysLean/HepLean: physlean.com — particle physics formalization (no axiomatic QFT)

---

*Produced by 4 parallel research agents: Mathlib coverage, Yang-Mills viability,
phase ordering analysis, and source code audit.*
