# Architecture

**Analysis Date:** 2026-04-04

## Pattern Overview

**Overall:** Three-Layer Formal Library with Self-Referential Bootstrap

PhysProof is a Lean 4 library formalizing the relationship between physics, computation, and information. The architecture is organized as three conceptual layers connected by a self-referential loop, materialized as ~142 Lean source files (~88,000 lines) under a single `PhysProof` namespace.

**Key Characteristics:**
- Mathlib-first dependency: all definitions build on `leanprover-community/mathlib` v4.29.0-rc6, with additional dependency on `Lean-QuantumInfo`
- Sorry-tracked development: 114 open sorrys tracked in `.sorry-db`, 531 genuinely proved, with automated integrity enforcement
- Single namespace `PhysProof` across all files, with sub-namespaces for specific structures (e.g., `PhysProof.OrthogonalProjection`)
- Every file carries `@dashboard` YAML metadata blocks for the live dashboard at `physproof.thisness.us`
- Custom compile-time linters (`vacuousDecl`, `sorryInDef`, `barePropField`, `impossibleInstance`, `synTaut`, `checkUnivs`) enforce integrity at build time via `PhysProof/Linter.lean`

## Layers

**Layer 1 -- Computation (Bottom-Up):**
- Purpose: Establish that physical computations are grounded in minimal Turing-complete systems
- Location: `PhysProof/Foundations/ItFromBit/`, `PhysProof/Foundations/AlgorithmicInfo/`, `PhysProof/Foundations/CellularAutomata.lean`, `PhysProof/Foundations/ReversibleComputation.lean`
- Contains: BF interpreter and syntax, Turing completeness proof (RM simulation), gap detector BF programs, Kolmogorov complexity, Solomonoff prior, cellular automata, reversible gates
- Depends on: Mathlib computability infrastructure
- Used by: Layer 2 (information bridge), `Targets/ItFromBitBridge.lean`, `Targets/DigitalPhysicsBootstrap.lean`

**Layer 2 -- Information Bridge (Connecting Both Directions):**
- Purpose: Connect computation to physics through information-theoretic bounds and principles
- Location: `PhysProof/Foundations/ConstructorTheory/`, `PhysProof/Foundations/Probability/`, `PhysProof/Foundations/QuantumDarwinism/`, `PhysProof/Foundations/ComputableAnalysis/`, `PhysProof/Foundations/Pregeometry/`, `PhysProof/Foundations/Metatheory/`, `PhysProof/Physics/Quantum/BekensteinBound.lean`
- Contains: Constructor theory (tasks, information media, mass gap as impossible task), Born rule from algorithmic probability, quantum Darwinism (einselection, redundancy, envariance), computable analysis, causal sets, tensor networks, Lean4Lean metatheory
- Depends on: Layer 1 (ItFromBit), Layer 3 (HilbertSpaceQM, SpectralMeasure), external `QuantumInfo` package
- Used by: `Targets/` capstone files, Layer 3 (via BekensteinBound, BornRule)

**Layer 3 -- Physics (Top-Down):**
- Purpose: Formalize the mathematical physics from spectral theory through QFT to the Yang-Mills mass gap
- Location: `PhysProof/Analysis/`, `PhysProof/Geometry/`, `PhysProof/Algebra/`, `PhysProof/Physics/`
- Contains: Unbounded operator theory, spectral measures/theorems, Stone's theorem, fiber bundles, connections, curvature, Lie groups, Wightman axioms, constructive QFT pipeline, free fields, Fock space, GUT models
- Depends on: Mathlib (heavily), Layer 2 (for BekensteinBound, information bounds)
- Used by: `Targets/YangMillsMassGap.lean`, `Targets/GrandUnification.lean`

**The Bootstrap (Self-Referential Closure):**
- Purpose: Close the loop -- the Lean kernel checking Layer 3 IS a Layer 1 computation, bounded by Layer 2 principles
- Location: `PhysProof/Foundations/Metatheory/VExpr.lean`, `PhysProof/Foundations/Metatheory/Soundness.lean`, `PhysProof/Targets/DigitalPhysicsBootstrap.lean`
- Contains: Verified kernel types (VLevel, VExpr, VEnv from Lean4Lean), soundness theorems, self-referential bootstrap statement
- Depends on: Layers 1, 2, and 3

**Validation Layer (Orthogonal):**
- Purpose: Compare formal predictions against experimental measurements with uncertainty
- Location: `PhysProof/Validation/`
- Contains: `Measurement` structure (value +/- uncertainty with citations), `Consistency` predicate, `Falsifiability` framework, `TestablePrediction` typeclass, 20+ experimental test files
- Depends on: `PhysProof/Foundations/Units.lean` (for dimensional analysis), specific Physics modules (e.g., `BellTheorem`, `BekensteinBound`)
- Used by: Dashboard data pipeline

**Targets Layer (Convergence):**
- Purpose: State and connect the capstone theorems that all other modules feed into
- Location: `PhysProof/Targets/`
- Contains: `YangMillsMassGap.lean` (THE Millennium Prize statement), `GrandUnification.lean` (capstone), `MassGapFromLattice.lean`, `MassGapFromOS.lean`, `ItFromBitBridge.lean`, `DigitalPhysicsBootstrap.lean`, `ConstructiveProofChain.lean` (DAG of proof dependencies), plus spectral gap hierarchy, holographic entropy, pregeometry target, neural verification
- Depends on: Layers 1, 2, and 3 (heaviest import fans in the codebase)
- Used by: Nothing (these are terminal nodes)

## Data Flow

**Constructive QFT Pipeline (Lattice to Mass Gap):**

1. `Physics/QFT/Constructive/LatticeGaugeTheory.lean` -- Wilson action on finite lattice
2. `Physics/QFT/Constructive/TransferMatrix.lean` -- Hamiltonian from lattice
3. `Physics/QFT/Constructive/ClusterExpansion.lean` -- polymer models, Mayer expansion
4. `Physics/QFT/Constructive/ThermodynamicLimit.lean` -- infinite volume limit
5. `Physics/QFT/Constructive/RenormalizationGroup.lean` -- block-spin RG, asymptotic freedom
6. `Physics/QFT/Constructive/ContinuumLimit.lean` -- a -> 0 limit
7. `Physics/QFT/Constructive/WickRotation.lean` -- Minkowski <-> Euclidean bridge
8. `Physics/QFT/Axioms/OsterwalderSchrader.lean` -- Euclidean axioms
9. `Physics/QFT/Axioms/Reconstruction.lean` -- OS -> Wightman reconstruction
10. `Targets/YangMillsMassGap.lean` -- final theorem statement

**It from Bit Pipeline (BF to Physics):**

1. `Foundations/ItFromBit/Brainfuck.lean` -- instruction set, state, operational semantics
2. `Foundations/ItFromBit/Interpreter.lean` -- fuel-bounded interpreter
3. `Foundations/ItFromBit/TuringComplete.lean` -- BF simulates register machines (SORRY-FREE)
4. `Foundations/ItFromBit/GapDetector.lean` -- concrete BF programs for spectral gap detection
5. `Foundations/ItFromBit/GapCorrectness.lean` -- BF programs compute hasGap correctly
6. `Foundations/ItFromBit/ItFromBit.lean` -- Wheeler's capstone: FiniteSpectrumHasGap <-> hasGap
7. `Targets/ItFromBitBridge.lean` -- bridge: BF gap detection <-> HasMassGap
8. `Targets/DigitalPhysicsBootstrap.lean` -- self-referential bootstrap closure

**Spectral Theory Pipeline (Operators to Mass Gap):**

1. `Analysis/UnboundedOperator/Basic.lean` -- core unbounded operator definitions (SORRY-FREE)
2. `Analysis/UnboundedOperator/Adjoint.lean` -- adjoint, self-adjointness
3. `Analysis/UnboundedOperator/Spectrum.lean` -- resolvent, spectrum
4. `Analysis/UnboundedOperator/SpectralMeasure.lean` -- PVMs, spectral integration (CRITICAL PATH: `stepApprox_convergence` is THE bottleneck)
5. `Analysis/UnboundedOperator/SpectralTheorem.lean` -- T = integral lambda dE(lambda)
6. `Analysis/UnboundedOperator/StonesTheorem.lean` -- U(t) = exp(-iHt)
7. `Physics/QFT/Axioms/WightmanAxioms.lean` -- 7 axioms including mass gap definition

**Validation Pipeline (Theory to Experiment):**

1. `Validation/Measurement.lean` -- Measurement structure (Q-valued, with uncertainty, citations)
2. `Validation/Consistency.lean` -- interval containment predicate
3. `Validation/Falsifiability.lean` -- Popper's criterion
4. `Validation/TestablePrediction.lean` -- generic typeclass
5. `Validation/*Test.lean` (20 files) -- specific experimental tests (Bell, Bekenstein, Higgs, etc.)

**State Management:**
- No mutable state at runtime (pure Lean 4)
- Project state tracked in JSON databases: `.sorry-db` (sorry tracking), `.contagion-db` (axiom contagion graph), `.audit-db` (integrity findings), `.proof-metrics-db` (proof metrics)
- Session state managed by `scripts/start-session.sh` and `scripts/end-session.sh`
- Dashboard state maintained by Cloudflare Worker in `dashboard/`

## Key Abstractions

**UnboundedOperator (via LinearPMap):**
- Purpose: Model quantum observables (position, momentum, Hamiltonian) as partially-defined linear maps on Hilbert space
- Examples: `PhysProof/Analysis/UnboundedOperator/Basic.lean`, `PhysProof/Analysis/UnboundedOperator/Adjoint.lean`
- Pattern: Wrap Mathlib's `LinearPMap` with domain management; symmetric != self-adjoint distinction is critical

**ProjectionValuedMeasure (PVM):**
- Purpose: Foundation for quantum measurement and spectral integration
- Examples: `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`
- Pattern: Custom `OrthogonalProjection` structure wrapping `ContinuousLinearMap`, then `PVM` as sigma-additive family of projections

**WightmanTheory:**
- Purpose: Encode the 7 Wightman axioms (W0-W7) as a Lean structure, with `hasMassGap` and `isNontrivial` predicates
- Examples: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
- Pattern: Structure with fields for vacuum, fields, Poincare covariance, spectral condition, etc.

**CompactSimpleLieGroup:**
- Purpose: Classify compact simple gauge groups (the "G" in Yang-Mills)
- Examples: `PhysProof/Algebra/LieGroup/CompactSimple.lean`
- Pattern: Typeclass with `lieDim`, classification of SU(n), SO(n), Sp(n), exceptional groups

**TestablePrediction:**
- Purpose: Generic typeclass pairing theoretical bounds with experimental measurements
- Examples: `PhysProof/Validation/TestablePrediction.lean`, instances in `*Test.lean` files
- Pattern: Typeclass with `theoreticalBound : Set R` and `measurement : Measurement`, derived `isConsistent` and `falsify`

**BFInstruction / BFState / BFStep:**
- Purpose: Minimal Turing-complete language as computational substrate for "It from Bit"
- Examples: `PhysProof/Foundations/ItFromBit/Brainfuck.lean`
- Pattern: Inductive type for instructions, structure for machine state, inductive relation for small-step operational semantics

## Entry Points

**Root Import File:**
- Location: `PhysProof.lean`
- Triggers: `lake build` (or `lake build PhysProof`)
- Responsibilities: Imports all 142 modules in dependency order, runs `#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs` across all imported modules

**Makefile:**
- Location: `Makefile`
- Triggers: All developer commands (`make build`, `make session`, `make end`, `make integrity`, `make deploy`)
- Responsibilities: Orchestrates build, session lifecycle, 21 integrity checks, sorry scanning, dashboard deployment, and continuous learning

**Dashboard Worker:**
- Location: `dashboard/src/index.js`
- Triggers: HTTP requests to `physproof.thisness.us`
- Responsibilities: Serves the project dashboard (graph view, live feed, learn pages) via Cloudflare Worker

**Lake Build:**
- Location: `lakefile.toml`
- Triggers: `lake build`
- Responsibilities: Compiles all Lean 4 source files against Mathlib v4.29.0-rc6 and QuantumInfo, with `autoImplicit = false`, `maxHeartbeats = 500000`

## Error Handling

**Strategy:** Sorry-as-feature with multi-layered integrity enforcement

**Patterns:**
- **Typed sorry:** A sorry with a correct type signature is a documented open problem. Every sorry gets a `-- NOTE:` comment and is tracked in `.sorry-db` with difficulty, strategy, dependencies, and attempt history.
- **assert_no_sorry guards:** Proved theorems use `Mathlib.Util.AssertNoSorry` to prevent regression. Generated by `scripts/generate-guards.py` and placed at the end of each file.
- **Custom linters:** `vacuousDecl` catches `True` conclusions, `sorryInDef` catches sorry in definition bodies (silent axiom contagion), `barePropField` catches bare `Prop` fields.
- **Contagion tracking:** `.contagion-db` tracks which downstream declarations are poisoned by a sorry in a definition body. The `adjoint` definition sorry currently poisons 34 downstream declarations.
- **Statement validation:** `scripts/validate-statements.py` checks for vacuous, circular, or false theorem statements before investing proof effort.

## Cross-Cutting Concerns

**Build System:** Lake (Lean 4 package manager) with `lakefile.toml`. `Makefile` wraps `lake build` with `scripts/lean-oracle.sh` for error analysis. Individual module builds via `make check F=Module.Name`.

**Namespace:** All definitions live under `namespace PhysProof`. Files open a `namespace PhysProof` block early and close with `end PhysProof`. Sub-namespaces (e.g., `OrthogonalProjection`, `SpecialUnitaryGroup`) are used for structure methods.

**Documentation:** Every file begins with a `@dashboard` YAML metadata block (for the live dashboard), followed by a module-level doc comment (`/-! ... -/` or `# ... markdown`), followed by a `REFERENCES` block. Every public definition has a docstring with physics context and references.

**Validation:** Experimental measurements are encoded as `Measurement` structures with rational values, uncertainty, and citation metadata. Consistency checked against theoretical bounds via `Set.Icc` interval containment.

**Session Management:** Development proceeds in numbered sessions (153 completed). Each session has a journal (`JOURNAL/session-NNN.md`), SVG visualization (`JOURNAL/session-NNN.svg`), and updates to `.sorry-db`, `.contagion-db`, `.audit-db`. The `Makefile` provides `make session` (start), `make end` (wrap up), `make supersession` / `make superend` (comprehensive).

**Integrity:** 21 standalone checks + 6 build-gated linters. Run via `make integrity`. Includes: audit scan, vacuous detection, contagion tracking, dependency validation, signature drift, sorry documentation, csimp, imports, axiom tracing, environment check, proof metrics, noncomputable audit, structure fields, tautologies, instance sorrys, vacuous axioms, citation lint, dashboard YAML lint, proof chain lint, nolint audit.

---

*Architecture analysis: 2026-04-04*
