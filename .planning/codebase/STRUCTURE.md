# Codebase Structure

**Analysis Date:** 2026-04-04

## Directory Layout

```
PhysProof/
├── PhysProof.lean                              # Root import file (imports all 142 modules, runs linters)
├── lakefile.toml                               # Lake build config (Mathlib v4.29.0-rc6, QuantumInfo)
├── lean-toolchain                              # Lean version: leanprover/lean4:v4.29.0-rc6
├── Makefile                                    # Developer commands (build, session, integrity, deploy)
├── CLAUDE.md                                   # AI assistant instructions
├── README.md                                   # Project README
├── LICENSE                                     # Apache 2.0
│
├── PhysProof/                                  # All Lean 4 source (142 files, ~88K lines)
│   ├── Linter.lean                             # Custom compile-time linters (6 linters)
│   ├── Foundations/                             # Layer 1+2: computation + information bridge
│   │   ├── Units.lean                          # Dimensional analysis type system
│   │   ├── PhysicalConstants.lean              # Typed physical constants (h-bar, c, G)
│   │   ├── Convention.lean                     # Metric signature, index conventions
│   │   ├── CellularAutomata.lean               # Zuse's CA substrate
│   │   ├── ReversibleComputation.lean          # Fredkin/Toffoli gates, Bennett's theorem
│   │   ├── ItFromBit/                          # Wheeler's "It from Bit" (8 files)
│   │   ├── Metatheory/                         # Lean4Lean verified kernel (2 files)
│   │   ├── AlgorithmicInfo/                    # Kolmogorov complexity, Solomonoff prior (2 files)
│   │   ├── ConstructorTheory/                  # Tasks, information media (3 files)
│   │   ├── Probability/                        # Born rule from bits, ML-randomness (2 files)
│   │   ├── QuantumDarwinism/                   # Decoherence, einselection, redundancy (7 files)
│   │   ├── ComputableAnalysis/                 # Computable reals, neural approx (5 files)
│   │   └── Pregeometry/                        # Causal sets, tensor networks (5 files)
│   │
│   ├── Analysis/                               # Layer 3: mathematical analysis infrastructure
│   │   ├── UnboundedOperator/                  # Core operator theory (7 files)
│   │   │   ├── Basic.lean                      # UnboundedOperator via LinearPMap (SORRY-FREE)
│   │   │   ├── Adjoint.lean                    # Adjoint, self-adjointness
│   │   │   ├── Spectrum.lean                   # Resolvent, spectrum
│   │   │   ├── SpectralMeasure.lean            # PVMs, spectral integration (CRITICAL PATH)
│   │   │   ├── SpectralTheorem.lean            # T = integral lambda dE(lambda)
│   │   │   ├── StonesTheorem.lean              # U(t) = exp(-iHt)
│   │   │   └── Semigroup.lean                  # C0-semigroups, Hille-Yosida
│   │   ├── Distribution/                       # Schwartz space, tempered distributions (3 files)
│   │   ├── FunctionalIntegral/                 # Gaussian measure, reflection positivity (2 files)
│   │   ├── SpectralGap/                        # Correlation decay (1 file)
│   │   ├── SpectralTheory/                     # PVM bridge (1 file)
│   │   ├── HilbertSchmidt.lean                 # Trace class operators
│   │   └── PerronFrobenius.lean                # Positivity-improving operators
│   │
│   ├── Geometry/                               # Layer 3: differential geometry
│   │   ├── FiberBundle/                        # Principal bundles, connections (6 files)
│   │   │   ├── PrincipalBundle.lean            # Principal G-bundle
│   │   │   ├── Connection.lean                 # Ehresmann connection
│   │   │   ├── Curvature.lean                  # Curvature 2-form
│   │   │   ├── GaugeTransformation.lean        # Gauge group, orbits
│   │   │   ├── GaugeQuotient.lean              # Configuration space A/G
│   │   │   └── AssociatedBundle.lean           # P x_G F
│   │   └── Riemannian/
│   │       └── HodgeStar.lean                  # Hodge star, differential forms
│   │
│   ├── Algebra/                                # Layer 3: Lie groups and representations
│   │   └── LieGroup/
│   │       ├── MatrixLieGroup.lean             # SU(n), SO(n) (3571 lines)
│   │       ├── CompactSimple.lean              # Classification (3772 lines)
│   │       └── Representations.lean            # Adjoint/fundamental reps (1466 lines)
│   │
│   ├── Physics/                                # Layer 3: physics formalizations
│   │   ├── Classical/                          # Lagrangian, Hamiltonian, Noether, YM, Maxwell (5 files)
│   │   ├── Quantum/                            # Hilbert space QM, Schrodinger, Bell, etc. (7 files)
│   │   ├── CondensedMatter/                    # Crystal lattice, Bloch, band gap (4 files)
│   │   ├── GUT/                                # Grand Unified Theory models (7+ files)
│   │   │   ├── StandardModelGroup.lean         # SM gauge group
│   │   │   ├── GeorgiGlashow.lean              # SU(5) GUT
│   │   │   ├── PatiSalam.lean                  # SU(4) x SU(2) x SU(2)
│   │   │   ├── Spin10Model.lean                # Spin(10)
│   │   │   ├── AnomalyCancellation.lean        # Gauge anomaly cancellation
│   │   │   ├── SymmetryBreaking.lean           # Higgs mechanism, FMS
│   │   │   └── CouplingUnification.lean        # Running couplings, beta-functions
│   │   └── QFT/                                # Quantum field theory
│   │       ├── Axioms/                          # Wightman, OS, Haag-Kastler, etc. (7+ files)
│   │       ├── Constructive/                   # Lattice -> continuum pipeline (9+ files)
│   │       ├── FreeField/                      # Fock space, scalar field (2 files)
│   │       ├── TwoDimensional/                 # 2D YM exact solution (1 file)
│   │       └── Renormalization/                # Epstein-Glaser (1 file)
│   │
│   ├── Targets/                                # Capstone theorems (12 files)
│   │   ├── YangMillsMassGap.lean               # THE Millennium Prize theorem statement
│   │   ├── GrandUnification.lean               # Grand Unified Proof capstone
│   │   ├── MassGapFromLattice.lean             # Lattice strategy
│   │   ├── MassGapFromOS.lean                  # Euclidean strategy
│   │   ├── ItFromBitBridge.lean                # BF <-> HasMassGap bridge
│   │   ├── DigitalPhysicsBootstrap.lean        # Self-referential bootstrap
│   │   ├── ConstructiveProofChain.lean         # 10-step proof DAG
│   │   ├── SpectralGapHierarchy.lean           # Spectral gap hierarchy
│   │   ├── SpectralGapUndecidability.lean      # Undecidability
│   │   ├── HolographicEntropy.lean             # Ryu-Takayanagi, Bousso bound
│   │   ├── PregeometryTarget.lean              # Spacetime from information
│   │   └── NeuralVerification.lean             # Neural network gap detectors
│   │
│   └── Validation/                             # Experimental physics tests (22 files)
│       ├── Measurement.lean                    # Core: value +/- uncertainty + citations
│       ├── Consistency.lean                    # Interval containment predicate
│       ├── Falsifiability.lean                 # Popper's criterion
│       ├── TestablePrediction.lean             # Generic typeclass
│       └── *Test.lean                          # 18 specific tests (Bell, Higgs, QCD, etc.)
│
├── scripts/                                    # ~85 Python/Bash scripts for tooling
│   ├── start-session.sh                        # Session lifecycle: start
│   ├── end-session.sh                          # Session lifecycle: end
│   ├── superend-session.sh                     # Session lifecycle: comprehensive end
│   ├── lean-oracle.sh                          # Build wrapper with error analysis
│   ├── sorry-scan.sh                           # Update .sorry-db from source
│   ├── audit-scan.sh                           # 21-dimension integrity audit
│   ├── axiom-contagion.py                      # Contagion graph analysis
│   ├── detect-vacuous.py                       # Vacuous declaration detection
│   ├── generate-guards.py                      # assert_no_sorry guard generation
│   ├── calibrate-difficulty.py                 # Sorry difficulty calibration
│   ├── validate-statements.py                  # Theorem statement plausibility checks
│   ├── generate-narratives.py                  # AI narrative generation for dashboard
│   ├── generate-papers.py                      # Mathematical paper generation
│   ├── scan-references.py                      # Reference extraction
│   ├── deploy-dashboard.sh                     # Dashboard deployment
│   └── ... (70+ more scripts)
│
├── dashboard/                                  # Cloudflare Worker dashboard
│   ├── src/
│   │   ├── index.js                            # Worker entry point
│   │   ├── api/                                # API routes (cors, data, routes)
│   │   ├── views/                              # Page renderers (graph, learn, live)
│   │   ├── lib/                                # Utilities (analytics, search, state, etc.)
│   │   ├── styles/                             # CSS
│   │   ├── html/                               # HTML templates
│   │   ├── assets/                             # Static assets
│   │   └── fonts/                              # Web fonts
│   ├── esbuild.config.mjs                      # Build config
│   ├── wrangler.toml                           # Cloudflare Worker config
│   └── package.json                            # Node dependencies
│
├── JOURNAL/                                    # Session journals (153 sessions)
│   ├── session-NNN.md                          # Per-session journal (3 acts + reference)
│   ├── session-NNN.svg                         # Per-session visualization
│   ├── activity.log                            # Activity log
│   └── activity-archive/                       # Archived activity logs
│
├── Papers/                                     # Generated mathematical papers (HTML)
│
├── docs/                                       # Reference documentation
│   ├── ARCHITECTURE.md                         # Detailed architecture reference
│   ├── SESSION-PROTOCOL.md                     # Session lifecycle protocol
│   ├── PARALLEL-SESSIONS.md                    # Multi-agent parallel session guide
│   ├── AUDIT-PROTOCOL.md                       # 21-dimension integrity system
│   ├── DASHBOARD-GUIDE.md                      # Dashboard operations
│   ├── GOTCHAS.md                              # Known pitfalls
│   ├── diagrams/                               # Architecture diagrams
│   └── reports/                                # Generated reports
│
├── tests/                                      # Dashboard/pipeline tests
│   ├── dashboard-smoke.js                      # Dashboard smoke test (Puppeteer)
│   ├── data-pipeline-smoke.sh                  # Data pipeline smoke test
│   ├── paper-render-test.js                    # Paper rendering test
│   └── test_paradigm_data.py                   # Paradigm data extraction test
│
├── .sorry-db                                   # Sorry tracking database (JSON, ~1.4MB)
├── .contagion-db                               # Axiom contagion graph (JSON)
├── .audit-db                                   # Integrity audit findings
├── .proof-metrics-db                           # Proof metrics
├── .signature-registry                         # Type signature registry (drift detection)
├── .nolint-registry                            # @nolint annotation registry
├── .session-briefing.md                        # Auto-generated session briefing (~5.5MB)
├── .narratives-db                              # AI narratives for dashboard
├── .references-db                              # Extracted references
├── .papers-db                                  # Generated papers
├── .paradigm-data.json                         # Paradigm page data
├── .statement-validation.json                  # Statement validation results
├── .mathlib-gaps.json                          # Mathlib feature gaps
└── .env                                        # Environment config (exists, not read)
```

## Directory Purposes

**`PhysProof/Foundations/`:**
- Purpose: Computation (Layer 1) and information bridge (Layer 2) formalizations
- Contains: Everything below the physics layer -- BF interpreter, algorithmic information theory, constructor theory, quantum Darwinism, computable analysis, pregeometry, metatheory, physical constants, units, conventions
- Key files: `ItFromBit/Brainfuck.lean` (BF syntax/semantics), `ItFromBit/TuringComplete.lean` (4872 lines, SORRY-FREE), `Units.lean` (dimensional analysis), `Convention.lean` (metric signature)

**`PhysProof/Analysis/`:**
- Purpose: Core mathematical analysis infrastructure for quantum mechanics
- Contains: Unbounded operator theory, spectral measures, spectral theorem, Stone's theorem, semigroups, distributions, functional integrals, spectral gap theory
- Key files: `UnboundedOperator/SpectralMeasure.lean` (3564 lines, critical path), `UnboundedOperator/Basic.lean` (SORRY-FREE), `SpectralTheory/PVMBridge.lean` (1771 lines)

**`PhysProof/Geometry/`:**
- Purpose: Differential geometry for gauge theory
- Contains: Fiber bundles (principal, associated), connections, curvature, gauge transformations, gauge quotients, Hodge star
- Key files: `FiberBundle/PrincipalBundle.lean`, `FiberBundle/Connection.lean` (imported by CompactSimple)

**`PhysProof/Algebra/`:**
- Purpose: Lie groups and representation theory for gauge groups
- Contains: Matrix Lie groups (SU(n), SO(n)), compact simple classification, representations
- Key files: `LieGroup/CompactSimple.lean` (3772 lines, classifies gauge groups), `LieGroup/MatrixLieGroup.lean` (3571 lines, concrete matrix groups)

**`PhysProof/Physics/`:**
- Purpose: Physics formalizations across classical, quantum, condensed matter, QFT, and GUT
- Contains: Lagrangian/Hamiltonian mechanics, Noether's theorem, Yang-Mills classical action, Hilbert space QM, Schrodinger equation, Bell theorem, Wightman axioms, constructive QFT pipeline, free fields, Fock space, GUT models
- Key files: `QFT/Axioms/WightmanAxioms.lean` (1048 lines, THE 7 axioms), `Classical/YangMillsClassical.lean` (YM action), `QFT/Constructive/LatticeGaugeTheory.lean` (Wilson action)

**`PhysProof/Targets/`:**
- Purpose: Capstone theorem statements that all other modules converge toward
- Contains: Millennium Prize statement, Grand Unification capstone, attack strategies, bridge theorems, spectral gap hierarchy, constructive proof chain DAG
- Key files: `YangMillsMassGap.lean` (THE theorem), `GrandUnification.lean` (capstone, heaviest import fan), `ConstructiveProofChain.lean` (machine-readable proof DAG)

**`PhysProof/Validation/`:**
- Purpose: Compare formal predictions against experimental measurements
- Contains: Measurement framework, consistency predicates, 20+ experimental tests with real PDG/LIGO/etc. data
- Key files: `Measurement.lean` (core structure), `TestablePrediction.lean` (generic typeclass), individual `*Test.lean` files

**`scripts/`:**
- Purpose: Session lifecycle, integrity enforcement, sorry tracking, dashboard deployment, continuous learning
- Contains: ~85 Python and Bash scripts
- Key files: `sorry-scan.sh` (update sorry DB), `audit-scan.sh` (21 checks), `lean-oracle.sh` (build wrapper), `axiom-contagion.py` (contagion graph), `generate-guards.py` (assert_no_sorry)

**`dashboard/`:**
- Purpose: Cloudflare Worker serving the live project dashboard
- Contains: JavaScript (esbuild-bundled), HTML templates, CSS, API routes
- Key files: `src/index.js` (entry), `src/views/graph.js` (dependency graph), `src/views/live.js` (live feed)

**`JOURNAL/`:**
- Purpose: Session journals documenting what was attempted, proved, and learned
- Contains: 153 session journals (markdown + SVG), activity logs
- Key files: `session-NNN.md` (per-session, 3 acts + reference appendix), `activity.log`

## Key File Locations

**Entry Points:**
- `PhysProof.lean`: Root import file -- imports all modules, runs custom linters
- `lakefile.toml`: Lake build configuration
- `Makefile`: Developer command interface
- `dashboard/src/index.js`: Dashboard worker entry

**Configuration:**
- `lakefile.toml`: Build config (Lean options, dependencies)
- `lean-toolchain`: Lean version (v4.29.0-rc6)
- `dashboard/wrangler.toml`: Cloudflare Worker config
- `wrangler.jsonc`: Root-level wrangler config

**Core Logic (by dependency depth):**
- `PhysProof/Foundations/Units.lean`: Base of the dependency tree (no PhysProof imports)
- `PhysProof/Foundations/Convention.lean`: Metric signature (no PhysProof imports)
- `PhysProof/Analysis/UnboundedOperator/Basic.lean`: Operator foundations (no PhysProof imports)
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`: Critical path bottleneck
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`: Heaviest import fan in Physics
- `PhysProof/Targets/YangMillsMassGap.lean`: THE theorem statement
- `PhysProof/Targets/GrandUnification.lean`: Ultimate capstone (heaviest import fan overall)

**Testing:**
- `tests/dashboard-smoke.js`: Puppeteer smoke test for dashboard
- `tests/data-pipeline-smoke.sh`: Data pipeline validation
- `tests/test_paradigm_data.py`: Paradigm data extraction test
- Lean files use inline `#check` and `example` statements (not separate test files)
- `assert_no_sorry` guards at end of files for proved theorems

**Databases (JSON, tracked in git):**
- `.sorry-db`: Sorry tracking (~1.4MB, 114 open / 531 done)
- `.contagion-db`: Axiom contagion graph (~11KB)
- `.audit-db`: Integrity findings (~43KB)
- `.signature-registry`: Type signature drift detection (~994KB)
- `.proof-metrics-db`: Proof metrics (~10KB)

## Naming Conventions

**Files:**
- `CamelCase.lean`: All Lean source files use CamelCase matching their module name
- `lowercase-with-dashes.sh/.py`: Scripts use lowercase with dashes
- `UPPERCASE.md`: Top-level documentation and milestone files (e.g., `CLAUDE.md`, `HONEST-500-DONE.md`)
- `session-NNN.md`: Journal files with zero-padded session number

**Directories:**
- `CamelCase/`: Lean source directories match Lean namespace hierarchy
- `lowercase/`: Non-Lean directories (scripts, dashboard, docs, tests)

**Lean Namespaces:**
- All definitions under `namespace PhysProof`
- Sub-namespaces for structures: `PhysProof.OrthogonalProjection`, `PhysProof.SpecialUnitaryGroup`
- Lean naming: Types in `CamelCase`, definitions/lemmas in `camelCase` with dots
- Hypotheses: `h`-prefix (`hsa`, `hm`, `hclosed`)

**Dashboard Metadata:**
- Every Lean file starts with `/- @dashboard ... ---` YAML block
- Fields: `id`, `label`, `phase`, `difficulty`, `blocks`, `blockedBy`, `desc`, `relevance`, `ref`, `url`, `links`, `integrity`, `findings`, `contagion`, `auditDate`

## Where to Add New Code

**New Physics Formalization:**
- Primary code: `PhysProof/Physics/{subdomain}/NewFile.lean`
- Follow existing subdomain structure: `Classical/`, `Quantum/`, `QFT/`, `GUT/`, `CondensedMatter/`
- Add import to `PhysProof.lean` in the appropriate section
- Include `@dashboard` YAML metadata block at top
- Include `namespace PhysProof` / `end PhysProof`
- Add `set_option autoImplicit false` and `set_option relaxedAutoImplicit false`

**New Analysis/Math Infrastructure:**
- Primary code: `PhysProof/Analysis/{subdomain}/NewFile.lean`
- Follow dependency chain: Basic -> Adjoint -> Spectrum -> SpectralMeasure -> SpectralTheorem -> StonesTheorem
- Add import to `PhysProof.lean`

**New Foundation/Information Module:**
- Primary code: `PhysProof/Foundations/{subdomain}/NewFile.lean`
- Organize by theme: `ItFromBit/`, `AlgorithmicInfo/`, `ConstructorTheory/`, `Probability/`, `QuantumDarwinism/`, `ComputableAnalysis/`, `Pregeometry/`, `Metatheory/`
- Add import to `PhysProof.lean`

**New Target/Capstone Theorem:**
- Primary code: `PhysProof/Targets/NewTarget.lean`
- Import from multiple layers as needed
- Add import to `PhysProof.lean` in the Targets section
- Targets are terminal nodes -- nothing should import from Targets except other Targets

**New Validation Test:**
- Primary code: `PhysProof/Validation/NewTest.lean`
- Import `PhysProof.Validation.TestablePrediction` and relevant physics module
- Provide a `TestablePrediction` instance with `theoreticalBound` and `measurement`
- Add import to `PhysProof.lean` in the Validation section

**New Script:**
- Location: `scripts/new-script.sh` or `scripts/new-script.py`
- Add corresponding Makefile target if needed
- Follow existing patterns: bash scripts for build/session, python for data processing

**New Dashboard Feature:**
- Location: `dashboard/src/views/` (new pages), `dashboard/src/lib/` (utilities), `dashboard/src/api/` (API routes)
- Run `node tests/dashboard-smoke.js` before and after

## Special Directories

**`.lake/`:**
- Purpose: Lake build artifacts, cached oleans, Mathlib dependency
- Generated: Yes
- Committed: No (in `.gitignore`)

**`JOURNAL/`:**
- Purpose: Session journals and activity logs (institutional memory)
- Generated: Partially (SVGs auto-generated, journals human-written)
- Committed: Yes

**`Papers/`:**
- Purpose: Generated mathematical papers in HTML format
- Generated: Yes (by `scripts/generate-papers.py` + `scripts/export-papers-html.py`)
- Committed: Yes

**`dashboard/dist/`:**
- Purpose: Built dashboard bundle (esbuild output)
- Generated: Yes
- Committed: No (in `.gitignore`)

**`dashboard/node_modules/`:**
- Purpose: NPM dependencies for dashboard
- Generated: Yes
- Committed: No

**`.planning/`:**
- Purpose: GSD planning documents (codebase analysis, phase plans)
- Generated: Yes (by GSD tools)
- Committed: Yes

**`.devlog/`:**
- Purpose: Historical development logs
- Generated: No
- Committed: Yes

**`.scratch/`:**
- Purpose: Temporary scratch files
- Generated: No
- Committed: Varies

## Import Dependency Graph (Key Chains)

Files with no PhysProof imports (leaf nodes):
- `PhysProof/Linter.lean` -- only Mathlib
- `PhysProof/Foundations/Units.lean` -- only Mathlib
- `PhysProof/Foundations/Convention.lean` -- only Mathlib
- `PhysProof/Foundations/PhysicalConstants.lean` -- only Mathlib
- `PhysProof/Analysis/UnboundedOperator/Basic.lean` -- only Mathlib
- `PhysProof/Analysis/HilbertSchmidt.lean` -- only Mathlib
- `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean` -- only Mathlib
- `PhysProof/Geometry/Riemannian/HodgeStar.lean` -- only Mathlib
- Most `Physics/Classical/`, `Physics/Quantum/`, `Physics/CondensedMatter/` files import only Mathlib + Convention

Files with heaviest import fans (convergence points):
- `PhysProof/Targets/GrandUnification.lean` -- imports 11 PhysProof modules across GUT, Targets, Algebra
- `PhysProof/Targets/PregeometryTarget.lean` -- imports 10 PhysProof modules across Pregeometry, Physics, Targets
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` -- imports 6 PhysProof modules (Convention, HilbertSpaceQM, PoincareGroup, OVD, SpectralMeasure, Linter)
- `PhysProof/Targets/YangMillsMassGap.lean` -- imports 5 PhysProof modules (WightmanAxioms, YMClassical, CompactSimple, ScalarField, ItFromBitBridge)

---

*Structure analysis: 2026-04-04*
