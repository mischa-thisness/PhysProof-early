# Architecture

**Analysis Date:** 2026-04-03

## Pattern Overview

**Overall:** Layered formal mathematics library with top-down (physics) and bottom-up (computation) convergence on a single target theorem.

**Key Characteristics:**
- Three conceptual layers (Computation, Information Bridge, Physics) connected by a self-referential bootstrap
- Seven parallel development tracks converging at `Targets/YangMillsMassGap.lean`
- Every `.lean` file carries a `@dashboard` YAML header that feeds a live dashboard, sorry-db, and dependency graph
- Mathlib-first: external definitions reused, never redefined; PhysProof extends Mathlib types
- `sorry` as typed interface: each `sorry` carries the correct type signature, making it a machine-readable research goal
- 21-dimensional automated integrity system prevents regressions across sessions

## Layers

**Layer 1 -- Computation (bottom-up):**
- Purpose: Establish the minimal computational substrate and prove it Turing-complete
- Location: `PhysProof/Foundations/ItFromBit/`, `PhysProof/Foundations/CellularAutomata.lean`, `PhysProof/Foundations/ReversibleComputation.lean`
- Contains: BF syntax/semantics/interpreter, Turing completeness proof (via register machine simulation), gap detector programs, cellular automata, reversible gates (Fredkin, Toffoli, Bennett)
- Depends on: Mathlib computability (TuringMachine, Primrec)
- Used by: Layer 2 (algorithmic info, constructor theory), `Targets/ItFromBitBridge.lean`, `Targets/DigitalPhysicsBootstrap.lean`
- MUST remain computable (no `noncomputable` declarations allowed in this layer)

**Layer 2 -- Information Bridge (connecting both directions):**
- Purpose: Formalize the information-theoretic concepts that link computation to physics
- Location: `PhysProof/Foundations/AlgorithmicInfo/`, `PhysProof/Foundations/ConstructorTheory/`, `PhysProof/Foundations/Probability/`, `PhysProof/Foundations/QuantumDarwinism/`, `PhysProof/Foundations/ComputableAnalysis/`, `PhysProof/Foundations/Pregeometry/`, `PhysProof/Foundations/Metatheory/`
- Contains: Kolmogorov complexity, Solomonoff prior, constructor theory tasks, Martin-Lof randomness, Born rule derivation, quantum Darwinism (density operators, einselection, redundancy, spectrum broadcast, envariance), computable reals, certified approximation, neural approximation, causal sets, tensor networks, Regge calculus, Lean4Lean verified types
- Depends on: Layer 1 (BF, Turing completeness), Mathlib analysis/measure theory, Lean-QuantumInfo library
- Used by: Layer 3 (Bekenstein bound, Bell theorem), `Targets/` capstone files
- SHOULD favor constructive definitions; `noncomputable` acceptable when forced by analysis types

**Layer 3 -- Physics (top-down):**
- Purpose: Formalize mathematical physics from spectral theory through QFT to the Yang-Mills mass gap
- Location: `PhysProof/Analysis/`, `PhysProof/Geometry/`, `PhysProof/Algebra/`, `PhysProof/Physics/`
- Contains: Unbounded operators, spectral measures, PVMs, spectral theorem, Stone's theorem, C0-semigroups, distributions, Schwartz space, fiber bundles, gauge theory, Lie groups, Lagrangian/Hamiltonian mechanics, Wightman axioms, Fock space, constructive QFT pipeline, GUT models
- Depends on: Mathlib (InnerProductSpace, MeasureTheory, Topology, LinearAlgebra), Layer 2 (information bounds)
- Used by: `Targets/YangMillsMassGap.lean` and related target files
- Expected `noncomputable` throughout (analysis on R, C, Hilbert spaces)

**Targets (convergence):**
- Purpose: State the final theorems that all other layers build toward
- Location: `PhysProof/Targets/`
- Contains: Yang-Mills mass gap theorem, lattice and Euclidean strategy files, It-from-Bit bridge, spectral gap hierarchy/undecidability, digital physics bootstrap, neural verification, holographic entropy, pregeometry target, grand unification, constructive proof chain DAG
- Depends on: All three layers
- Used by: Nothing (these are the leaf goals)

**Validation (experimental cross-check):**
- Purpose: Encode experimental physics data and prove formal consistency with theoretical predictions
- Location: `PhysProof/Validation/`
- Contains: `Measurement` structure (rational value + uncertainty + citation), `consistentWith` predicate, `TestablePrediction` typeclass, 17 specific tests (Bell, Bekenstein, Higgs, W boson, glueball, CMB, etc.)
- Depends on: `PhysProof/Physics/Quantum/BellTheorem.lean`, `PhysProof/Validation/Measurement.lean`, Mathlib rationals/intervals
- Used by: Nothing directly (validation is a parallel cross-check, not a dependency of the main proof chain)

**Linter (compile-time integrity):**
- Purpose: Custom Lean4 `@[env_linter]` checks run at build time
- Location: `PhysProof/Linter.lean`
- Contains: `vacuousDecl` (catches `True` conclusions), `sorryInDef` (opt-in: catches sorry in def bodies), `barePropField` (opt-in: catches bare `Prop` structure fields)
- Must be imported FIRST in `PhysProof.lean` so the linter is registered before other modules

## Data Flow

**Sorry Lifecycle (the primary workflow):**

1. A `sorry` is created with correct type signature and `-- SORRY STATUS:` documentation
2. `scripts/sorry-scan.sh` parses all `.lean` files, extracts `@dashboard` YAML headers and sorry tokens, writes `.sorry-db` (JSON with 637 entries, 150 nodes, dependency-weighted scores)
3. `scripts/next-target.py` reads `.sorry-db`, ranks by score (dependencies, difficulty, phase), presents targets
4. A proof session (single or parallel with `make parallel`) works on eliminating sorrys
5. `scripts/update-sorry.py --status done <name>` marks proved entries
6. `scripts/push-dashboard.sh` syncs `.sorry-db` to the Cloudflare Worker KV store
7. The live dashboard at `physproof.thisness.us` renders the dependency graph with node colors reflecting status

**Session Lifecycle:**

1. `make session` (or `make parallel`) runs: build -> sorry scan -> 21 integrity checks -> briefing generation
2. Work happens: proofs written, `emit.sh` sends live events to dashboard
3. `make end MSG="session NNN: ..."` runs: 10 parallel integrity checks -> artifact generation (guards, context update) -> cleanup -> commit -> push -> dashboard sync -> emit session recap
4. Journal written to `JOURNAL/session-NNN.md` (12+ required sections, follows `JOURNAL/TEMPLATE.md`)

**Dashboard Data Flow:**

1. `.sorry-db` (source of truth for sorry status and dependency graph) -> `push-dashboard.sh` -> Cloudflare KV (`current-state` key)
2. `JOURNAL/session-*.md` files -> `push-dashboard.sh` -> Cloudflare KV (bulk session data)
3. `emit.sh <type> <target> "<message>"` -> `/api/events` endpoint -> Cloudflare KV -> `/live` feed
4. Dashboard Worker (`dashboard/src/index.js`) serves graph view (`/`), live feed (`/live`), learn view, API endpoints, RSS feed

**Integrity Data Flow:**

1. 21 automated checks produce hidden data files: `.sorry-db`, `.contagion-db`, `.signature-registry`, `.audit-db`, `.references-db`, `.proof-metrics-db`
2. Each check has a standalone `make` target (e.g., `make contagion`, `make sig-drift`)
3. Results feed into `.session-briefing.md` (generated by `make session`)
4. `make end` gates on integrity: regressions in vacuous declarations, signature drift, contagion, false-done entries, True placeholder fields block the commit

**State Management:**

- `.sorry-db` (1.4MB JSON): Master database -- 637 sorry entries with status, difficulty, dependencies, attempt history; 150 dashboard nodes with phase/label/body; per-phase statistics
- `.contagion-db` (10KB JSON): Axiom contagion graph -- sorry'd definitions and their downstream poison chains
- `.signature-registry` (972KB): Type signature snapshots for drift detection across sessions
- `.audit-db` (43KB JSON): `@audit` tag findings with severity scores
- `.references-db` (128KB JSON): Cross-reference graph between declarations
- `.proof-metrics-db`: Proof term depth/complexity tracking
- `JOURNAL/activity.log`: Append-only activity log
- `JOURNAL/session-NNN.md`: Per-session narrative (141 sessions as of 2026-04-03)

## Key Abstractions

**UnboundedOperator (Phase 1 -- critical path):**
- Purpose: Linear operators on dense subdomains of Hilbert spaces -- the mathematical foundation for quantum observables
- Definition: `PhysProof/Analysis/UnboundedOperator/Basic.lean` -- structure with dense domain submodule + linear map
- Key types: `UnboundedOperator`, `IsClosed`, `IsClosable`, `IsCore`, `IsSymmetric`, `IsSelfAdjoint`
- Pattern: Domain-aware operator algebra; composition requires explicit domain intersection
- Dependency chain: Basic -> Adjoint -> Spectrum -> SpectralMeasure -> SpectralTheorem -> StonesTheorem, Semigroup

**WightmanTheory (Phase 3 -- the axioms):**
- Purpose: Package all 7 Wightman axioms into a single structure defining a rigorous QFT
- Definition: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
- Key types: `WightmanTheory`, `hasMassGap`, `isNontrivial`, `isNonGaussian`, `hasClassicalLimit`
- Pattern: Structure with fields for each axiom (W0-W7) plus derived predicates
- Depends on: `PoincareGroup.lean` (symmetry group), `OperatorValuedDistribution.lean` (field operators), `SpectralMeasure.lean` (spectrum)

**@dashboard YAML Metadata:**
- Purpose: Machine-readable metadata embedded in every `.lean` file, driving the dashboard graph and sorry-db
- Pattern: `/- @dashboard ... ---` block at the top of each file containing `id`, `label`, `phase`, `difficulty`, `blocks`, `blockedBy`, `desc`, `ref`, `links`, optional `milestone`, `relevance`, `diffRationale`, `integrity`, `findings`, `contagion`
- Parsed by: `scripts/sorry-scan.sh` (via embedded Python)
- Consumed by: Dashboard graph (150 nodes), sorry-db dependency resolution, target ranking

**Measurement (Validation layer):**
- Purpose: Encode experimental physics data with uncertainty and citation metadata
- Definition: `PhysProof/Validation/Measurement.lean`
- Key types: `Measurement` (rational value + uncertainty + citation), `consistentWith` predicate
- Pattern: The Lean file IS the database -- every number is traceable to a published paper via fields

**Constructive QFT Pipeline:**
- Purpose: The 10-step chain from lattice gauge theory to Yang-Mills mass gap
- Definition: `PhysProof/Targets/ConstructiveProofChain.lean` (DAG), individual steps in `PhysProof/Physics/QFT/Constructive/*.lean`
- Pattern: Each step is a `ProofStep` with module, status, and dependency links
- Chain: Lattice -> Transfer Matrix -> Cluster Expansion -> Thermodynamic Limit -> RG -> Continuum Limit -> Wick Rotation -> OS Reconstruction -> Non-Triviality -> Mass Gap

## Entry Points

**Root Import:**
- Location: `PhysProof.lean`
- Triggers: `lake build` / `lake build PhysProof`
- Responsibilities: Imports all 142 `.lean` files in dependency order (Linter first, then Foundations, Validation, Algebra, Geometry, Analysis, Physics, Targets); runs `#lint only vacuousDecl in PhysProof` at the end

**Makefile:**
- Location: `Makefile`
- Triggers: User commands (`make session`, `make build`, `make end`, etc.)
- Responsibilities: Orchestrates the full session lifecycle, integrity checks, dashboard operations, and publishing
- Key targets: `session` (start), `end`/`superend` (close), `parallel` (multi-agent), `build`, `scan`, `targets`, `integrity` (20 checks), `deploy`, `regenerate`

**Session Start:**
- Location: `scripts/start-session.sh`
- Triggers: `make session`
- Responsibilities: Build with caching, sorry scan, 21 integrity checks (2 parallel waves + overlap), lean source snapshot, briefing assembly to `.session-briefing.md`

**Session End:**
- Location: `scripts/end-session.sh`
- Triggers: `make end MSG="..."`
- Responsibilities: Phase A (10 parallel integrity jobs) -> Phase B (guards, context update, journal validation) -> Phase C (worktree cleanup) -> Phase D (commit + push) -> Phase E (dashboard sync + emit)

**Dashboard Worker:**
- Location: `dashboard/src/index.js`
- Triggers: HTTP requests to `physproof.thisness.us`
- Responsibilities: Serves graph view (`/`), live feed (`/live`), learn view, API endpoints (`/api/sync`, `/api/events`, `/api/state`, `/api/journals`), RSS feed (`/feed.xml`), OG image, fonts, privacy page

## Error Handling

**Strategy:** Lean's type system IS the error handling -- if it compiles, the math is correct. `sorry` is the explicit marker for unproved claims.

**Patterns:**
- Build errors: `scripts/lake-build.sh` captures all errors, `lean-oracle.sh` provides rich diagnostics for specific modules
- Session integrity gates: `make end` Phase A checks catch regressions BEFORE commit (vacuous regression, signature drift, new contagion, false-done, True placeholder fields)
- Script-level: `set -euo pipefail` in all bash scripts; Python scripts exit nonzero on critical/high findings
- Dashboard: Try/catch in Worker fetch handler, graceful fallbacks for missing KV data
- Retry protocol: Autonomous close-out retries each step up to 2 times; sr.ht sync is non-blocking

## Cross-Cutting Concerns

**Logging:**
- `JOURNAL/activity.log`: Append-only session activity
- `JOURNAL/session-NNN.md`: Structured narrative per session (12+ required sections)
- `scripts/emit.sh`: Real-time events to dashboard live feed (15-25 per session target)

**Validation:**
- Build-time: `#lint only vacuousDecl in PhysProof` in root import
- Session-time: 21-dimensional integrity suite (20 standalone + axiom trace)
- Commit-time: `make end` gates on integrity checks
- Continuous: `scripts/signature-registry.py` tracks type signature drift across sessions

**Authentication:**
- Dashboard sync: `PHYSPROOF_SYNC_KEY` in `.env` (HTTPS-only)
- Deployment: Cloudflare API key via 1Password
- sr.ht mirror: SSH key (non-blocking on failure)

**Dependencies:**
- Lean-level: Mathlib v4.29.0-rc6, Lean-QuantumInfo (local fork), `autoImplicit = false`
- Script-level: Python 3 (json, re, os, sys, glob), bash, git, curl
- Dashboard: esbuild, wrangler (Cloudflare Workers CLI)
- Testing: Puppeteer (dashboard smoke test)

## Module Dependency Topology

**Seven parallel tracks converge at the Targets layer:**

```
Track A (Analysis):     UnboundedOperator.Basic -> Adjoint -> Spectrum ->
                        SpectralMeasure -> SpectralTheorem -> StonesTheorem, Semigroup
                        + PVMBridge, HilbertSchmidt, PerronFrobenius

Track B (Geometry):     PrincipalBundle -> Connection -> Curvature ->
                        GaugeTransformation, AssociatedBundle, GaugeQuotient
                        + HodgeStar

Track C (Prerequisites): PoincareGroup + OperatorValuedDistribution

Track D (Computation):  Brainfuck -> Interpreter -> GapDetector ->
                        TuringComplete -> GapCorrectness -> ItFromBit
                        + CellularAutomata, ReversibleComputation

Track E (Information):  KolmogorovComplexity -> AlgorithmicProbability
                        ConstructorTheory.Task -> InformationMedium -> MassGapAsImpossibility
                        MartinLofRandomness -> BornRuleFromBits
                        BekensteinBound, BellTheorem
                        QuantumDarwinism (7 files)
                        Metatheory (VExpr -> Soundness)

Track F (Computable):   ComputableReal -> CertifiedApproximation -> FiniteDimSpectral,
                        NeuralApproximation, PredictionEquivalence

Track G (Pregeometry):  CausalSet -> FaithfulEmbedding -> ReggeCalculus
                        TensorNetwork -> DimensionalEmergence
                        LCQFT, JacobsonDerivation, WheelerDeWitt

Track H (GUT):          StandardModelGroup -> GeorgiGlashow, PatiSalam, Spin10Model
                        AnomalyCancellation -> SymmetryBreaking -> CouplingUnification
```

**Convergence:**
- Tracks A + C -> WightmanAxioms (Phase 3)
- WightmanAxioms + Track B + Physics/Classical -> YangMillsMassGap (Phase 5)
- Track D + Track E -> ItFromBitBridge, DigitalPhysicsBootstrap
- All tracks -> GrandUnification (Phase 9 capstone)

---

*Architecture analysis: 2026-04-03*
