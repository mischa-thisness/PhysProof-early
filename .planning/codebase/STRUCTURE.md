# Codebase Structure

**Analysis Date:** 2026-04-03

## Directory Layout

```
PhysProof/                              # Project root (git repo)
├── PhysProof.lean                      # Root import file (imports all 142 modules + runs linter)
├── lakefile.toml                       # Lake build config (Mathlib v4.29.0-rc6, Lean-QuantumInfo)
├── lean-toolchain                      # Lean version pin (v4.29.0-rc6)
├── lake-manifest.json                  # Dependency lockfile (auto-generated)
├── Makefile                            # 50+ targets for session lifecycle, integrity, publishing
├── CLAUDE.md                           # Project instructions (4000+ lines)
├── LICENSE                             # Apache 2.0
├── README.md                           # Project overview
├── wrangler.jsonc                      # Cloudflare Workers config (for Papers hosting)
│
├── PhysProof/                          # Main Lean4 source tree (142 files, 85K lines)
│   ├── Linter.lean                     # Custom @[env_linter] checks (vacuousDecl, sorryInDef, barePropField)
│   ├── Foundations/                     # Layer 1+2: Computation + Information Bridge
│   │   ├── Units.lean                  # Dimensional analysis type system (SI base dimensions)
│   │   ├── PhysicalConstants.lean      # Typed physical constants (hbar, c, G)
│   │   ├── Convention.lean             # Metric signature, index conventions
│   │   ├── CellularAutomata.lean       # Zuse CA substrate, reversibility
│   │   ├── ReversibleComputation.lean  # Fredkin/Toffoli gates, Bennett's theorem
│   │   ├── ItFromBit/                  # BF language + gap detection chain (8 files)
│   │   ├── Metatheory/                 # Lean4Lean verified kernel types (2 files)
│   │   ├── AlgorithmicInfo/            # Kolmogorov complexity, Solomonoff prior (2 files)
│   │   ├── ComputableAnalysis/         # Computable reals, certified approximation (5 files)
│   │   ├── ConstructorTheory/          # Tasks, information media, mass gap as task (3 files)
│   │   ├── Probability/               # ML-randomness, Born rule from bits (2 files)
│   │   ├── QuantumDarwinism/           # Density operators through spectrum broadcast (7 files)
│   │   └── Pregeometry/               # Causal sets, Regge calculus, tensor networks (5 files)
│   │
│   ├── Analysis/                       # Layer 3: Mathematical analysis infrastructure
│   │   ├── UnboundedOperator/          # Core operator theory chain (7 files)
│   │   │   ├── Basic.lean             # UnboundedOperator structure, closed, closable, core
│   │   │   ├── Adjoint.lean           # Adjoint, symmetric, self-adjoint
│   │   │   ├── Spectrum.lean          # Resolvent, spectrum for unbounded ops
│   │   │   ├── SpectralMeasure.lean   # Projection-valued measures (PVMs)
│   │   │   ├── SpectralTheorem.lean   # T = integral lambda dE(lambda)
│   │   │   ├── StonesTheorem.lean     # U(t) = e^{-iHt}
│   │   │   └── Semigroup.lean         # C0-semigroups, Hille-Yosida
│   │   ├── SpectralTheory/
│   │   │   └── PVMBridge.lean         # PVM bridge between unbounded and Mathlib spectral theory
│   │   ├── Distribution/               # Schwartz space, tempered distributions, OVDs (3 files)
│   │   ├── FunctionalIntegral/         # Gaussian measure, reflection positivity (2 files)
│   │   ├── SpectralGap/
│   │   │   └── CorrelationDecay.lean  # Spectral gap implies exponential correlation decay
│   │   ├── HilbertSchmidt.lean        # Hilbert-Schmidt and trace class operators
│   │   └── PerronFrobenius.lean       # Perron-Frobenius for positivity-improving operators
│   │
│   ├── Geometry/                       # Layer 3: Differential geometry
│   │   ├── FiberBundle/                # Principal bundles, connections, curvature, gauge (6 files)
│   │   └── Riemannian/
│   │       └── HodgeStar.lean         # Hodge star and differential forms
│   │
│   ├── Algebra/                        # Layer 3: Algebraic structures
│   │   └── LieGroup/                   # Matrix Lie groups, compact simple, representations (3 files)
│   │
│   ├── Physics/                        # Layer 3: Physics formalizations
│   │   ├── Classical/                  # Lagrangian, Hamiltonian, Noether, YM classical, Maxwell (5 files)
│   │   ├── Quantum/                    # Hilbert space QM, Schrodinger, harmonic osc, Bell, Bekenstein,
│   │   │                               #   Jacobson, Wheeler-DeWitt (7 files)
│   │   ├── CondensedMatter/            # Crystal lattice, tight-binding, Bloch, band gap (4 files)
│   │   ├── GUT/                        # SM group, Georgi-Glashow, Pati-Salam, Spin(10),
│   │   │                               #   anomaly cancel, symmetry breaking, coupling unification (7 files)
│   │   └── QFT/                        # Quantum field theory
│   │       ├── Axioms/                 # Wightman, OS, Haag-Kastler, reconstruction, Poincare,
│   │       │                           #   LCQFT, CPT theorem (7 files)
│   │       ├── FreeField/              # Fock space, scalar field (2 files)
│   │       ├── Constructive/           # Lattice -> continuum pipeline (9 files)
│   │       ├── TwoDimensional/
│   │       │   └── YangMills2D.lean   # 2D YM exact solution
│   │       └── Renormalization/
│   │           └── EpsteinGlaser.lean # Causal perturbation theory
│   │
│   ├── Targets/                        # Convergence: final theorem statements (12 files)
│   │   ├── YangMillsMassGap.lean      # THE Millennium Prize theorem
│   │   ├── MassGapFromLattice.lean    # Lattice strategy
│   │   ├── MassGapFromOS.lean         # Euclidean strategy
│   │   ├── ItFromBitBridge.lean       # BF gap detection <-> HasMassGap
│   │   ├── ConstructiveProofChain.lean # 10-step DAG
│   │   ├── DigitalPhysicsBootstrap.lean # Self-referential bootstrap
│   │   ├── GrandUnification.lean      # GUT capstone
│   │   └── ...                        # 5 more target files
│   │
│   └── Validation/                     # Experimental cross-check (21 files)
│       ├── Measurement.lean           # Core measurement structure
│       ├── Consistency.lean           # consistentWith predicate
│       ├── Falsifiability.lean        # Popper's framework
│       ├── TestablePrediction.lean    # Generic theory-vs-experiment typeclass
│       └── *Test.lean                 # 17 specific experimental tests
│
├── scripts/                            # Session tooling and integrity (78 files)
│   ├── start-session.sh               # Session start: build + scan + 21 integrity + briefing
│   ├── end-session.sh                 # Session end: integrity + artifacts + commit + push + sync
│   ├── superend-session.sh            # Comprehensive close-out (9 phases)
│   ├── start-parallel-session.sh      # Parallel session setup
│   ├── setup-worktree.sh             # Sub-agent worktree setup (btrfs reflink .lake/)
│   ├── sorry-scan.sh                 # Parse @dashboard YAML + sorry tokens -> .sorry-db
│   ├── update-sorry.py               # CLI for sorry-db manipulation
│   ├── next-target.py                # Rank proof targets by dependency-weighted score
│   ├── assign-targets.py             # Partition targets by file for parallel agents
│   ├── emit.sh                       # Send live events to dashboard
│   ├── push-dashboard.sh             # Sync .sorry-db + journals to Cloudflare KV
│   ├── deploy-dashboard.sh           # Deploy dashboard Worker via Cloudflare API
│   ├── lake-build.sh                 # Build wrapper with caching
│   ├── lean-oracle.sh                # Rich build diagnostics for specific modules
│   ├── status.sh                     # Quick project status overview
│   │
│   ├── # Integrity checks (21 dimensions):
│   ├── audit-scan.sh                 # @audit tag parsing
│   ├── detect-vacuous.py             # True conclusions, exists-True, True fields
│   ├── axiom-contagion.py            # Sorry'd definitions + downstream poison graph
│   ├── validate-deps.py              # Dependency graph validation
│   ├── signature-registry.py         # Type signature drift detection
│   ├── sorry-doc-audit.py            # SORRY STATUS documentation coverage
│   ├── csimp-scan.sh                 # @[csimp]/@[implemented_by]/@[extern] audit
│   ├── run-lint.sh                   # Mathlib/Batteries env_linter checks
│   ├── check-imports.sh              # Import hygiene (nuclear imports, duplicates)
│   ├── axiom-audit.sh                # Full Expr.hasSorry check on all declarations
│   ├── envcheck.sh                   # lean4checker environment replay
│   ├── proof-metrics.sh              # Proof term depth/complexity tracking
│   ├── noncomputable-audit.py        # Noncomputable layer classification
│   ├── structure-field-audit.py      # True placeholder fields in structures
│   ├── tautology-audit.py            # Vacuously true proofs that prove nothing
│   ├── instance-sorry-audit.py       # Sorry'd typeclass instances
│   ├── vacuous-axiom-audit.py        # Bare Prop fields in structures
│   ├── citation-lint.sh              # REFERENCE documentation coverage
│   ├── dashboard-yaml-lint.sh        # @dashboard YAML validation
│   ├── proof-chain-lint.py           # ConstructiveProofChain vs .sorry-db consistency
│   │
│   ├── # Continuous learning:
│   ├── calibrate-difficulty.py       # Adjust difficulty ratings from journal evidence
│   ├── attempt-log.py                # Track strategy attempts per sorry
│   ├── generate-guards.py            # assert_no_sorry regression guards
│   ├── backfill-sorry-from-journals.py # Enrich sorry-db from journal history
│   │
│   ├── # Publishing:
│   ├── generate-narratives.py        # AI-generated module narratives
│   ├── generate-blueprints.py        # HTML/LaTeX blueprints
│   ├── generate-papers.py            # Mathematical papers
│   ├── generate-session-svg.py       # Session summary SVG
│   ├── scan-references.py            # Cross-reference graph
│   ├── compute-universe-metrics.py   # Universe-level metrics
│   ├── build-search-index.py         # Dashboard search index
│   └── ...                           # Other utility scripts
│
├── dashboard/                          # Cloudflare Worker dashboard
│   ├── package.json                   # esbuild + wrangler
│   ├── esbuild.config.mjs            # Bundle src/ -> dist/index.js
│   ├── wrangler.toml                  # Worker config (KV namespace: PHYSPROOF)
│   ├── src/
│   │   ├── index.js                   # Worker entry point (fetch handler, routing)
│   │   ├── api/
│   │   │   ├── routes.js             # API routing (/api/sync, /api/events, /api/state, etc.)
│   │   │   ├── data.js               # Data helpers for KV operations
│   │   │   └── cors.js               # CORS headers
│   │   ├── html/
│   │   │   ├── shell.js              # SPA HTML shell (ALL client-side JS is here)
│   │   │   └── privacy.js            # Privacy policy page
│   │   ├── views/
│   │   │   ├── graph.js              # Graph view doc stub (rendering is in shell.js)
│   │   │   ├── live.js               # Live view doc stub
│   │   │   └── learn.js              # Learn view doc stub
│   │   ├── lib/
│   │   │   ├── graph-layout.js       # Graph layout algorithm
│   │   │   ├── state.js              # State management helpers
│   │   │   ├── helpers.js            # Utility functions
│   │   │   ├── markdown.js           # Markdown renderer
│   │   │   ├── search.js             # Search functionality
│   │   │   ├── analytics.js          # Analytics helpers
│   │   │   ├── constants.js          # Shared constants
│   │   │   ├── svg-assets.js         # SVG asset helpers
│   │   │   └── bundled-data.js       # Bundled static data
│   │   ├── styles/                    # CSS-in-JS style modules (9 files)
│   │   ├── fonts/                     # Self-hosted woff2 fonts
│   │   └── assets/
│   │       └── mascot.js             # SVG mascot asset
│   └── dist/                          # Built output (generated, not committed)
│
├── JOURNAL/                            # Session logs (141 sessions + template)
│   ├── TEMPLATE.md                    # 17-section journal template (12 required + 5 optional)
│   ├── session-001.md ... session-141.md  # Per-session narrative logs
│   ├── session-NNN.svg                # Session summary SVG visualizations
│   ├── activity.log                   # Append-only activity log
│   └── activity-archive/              # Archived activity logs
│
├── tests/                              # Test infrastructure
│   ├── dashboard-smoke.js             # Puppeteer smoke test for dashboard
│   ├── data-pipeline-smoke.sh         # Data pipeline validation
│   ├── paper-render-test.js           # Paper rendering test
│   └── package.json                   # Test dependencies (puppeteer)
│
├── docs/                               # Generated documentation
│   ├── blueprints/                    # HTML blueprints (generated by generate-blueprints.py)
│   ├── diagrams/                      # Generated diagrams
│   ├── latex/                         # LaTeX output
│   ├── reports/                       # Research reports
│   └── superpowers/                   # Plans and specs
│
├── Papers/                             # Hosted mathematical papers (served via Cloudflare)
│
├── # Hidden state files (git-tracked):
├── .sorry-db                          # Master sorry database (1.4MB JSON)
├── .contagion-db                      # Axiom contagion graph (10KB JSON)
├── .signature-registry                # Type signature snapshots (972KB)
├── .audit-db                          # Audit findings (43KB JSON)
├── .references-db                     # Cross-reference graph (128KB JSON)
│
├── # Hidden state files (git-ignored):
├── .env                               # Dashboard sync keys, API tokens
├── .session-briefing.md               # Generated briefing (consumed per-session)
├── .build-clean-stamp                 # Build cache marker
├── .lake/                             # Lean build artifacts (oleans, etc.)
└── .claude/                           # Claude Code configuration
```

## Directory Purposes

**`PhysProof/Foundations/`:**
- Purpose: Layer 1 (Computation) and Layer 2 (Information Bridge) -- everything below physics
- Contains: BF interpreter chain, dimensional analysis, physical constants, algorithmic information theory, constructor theory, probability from computation, quantum Darwinism, computable analysis, pregeometry, Lean4Lean metatheory
- Key files: `ItFromBit/Brainfuck.lean` (BF syntax/semantics), `ItFromBit/ItFromBit.lean` (capstone), `QuantumDarwinism/DensityOperator.lean` (density matrices), `Metatheory/VExpr.lean` (Lean4Lean types)

**`PhysProof/Analysis/`:**
- Purpose: Mathematical analysis infrastructure for physics -- unbounded operators, spectral theory, distributions
- Contains: The critical-path operator theory chain (7 files in `UnboundedOperator/`), PVM bridge, distributions pipeline, Gaussian measures, spectral gap analysis, Hilbert-Schmidt operators, Perron-Frobenius
- Key files: `UnboundedOperator/Basic.lean` (sorry-free foundation), `UnboundedOperator/SpectralMeasure.lean` (PVMs), `SpectralTheory/PVMBridge.lean`

**`PhysProof/Geometry/`:**
- Purpose: Differential geometry for gauge theory -- fiber bundles, connections, curvature
- Contains: Principal bundles, Ehresmann connections, curvature 2-forms, gauge transformations, associated bundles, gauge quotient, Hodge star
- Key files: `FiberBundle/PrincipalBundle.lean`, `FiberBundle/Connection.lean`, `Riemannian/HodgeStar.lean`

**`PhysProof/Physics/`:**
- Purpose: Physics formalizations from classical mechanics through QFT to GUT
- Contains: Classical mechanics (Lagrangian, Hamiltonian, Noether), quantum mechanics (Hilbert space QM, Schrodinger, harmonic oscillator), QFT (Wightman axioms, Fock space, constructive pipeline, 2D YM, renormalization), condensed matter (crystal lattice, band theory), GUT (SM group, SU(5), Pati-Salam, Spin(10))
- Key files: `QFT/Axioms/WightmanAxioms.lean` (THE axioms), `QFT/FreeField/FockSpace.lean`, `Classical/Hamiltonian.lean` (SORRY-FREE), `GUT/AnomalyCancellation.lean`

**`PhysProof/Targets/`:**
- Purpose: Final theorem statements that all modules build toward
- Contains: Yang-Mills mass gap (THE theorem), lattice and Euclidean strategy files, It-from-Bit bridge, spectral gap hierarchy/undecidability, digital physics bootstrap, neural verification, holographic entropy, pregeometry target, grand unification, constructive proof chain
- Key files: `YangMillsMassGap.lean` (imports WightmanAxioms + YangMillsClassical + CompactSimple + ScalarField + ItFromBitBridge)

**`PhysProof/Validation/`:**
- Purpose: Experimental physics cross-checks (does theory match experiment?)
- Contains: Measurement structure, consistency predicate, falsifiability framework, testable prediction typeclass, 17 specific experimental tests
- Key files: `Measurement.lean` (foundation), `Consistency.lean`, `BellTest.lean`

**`scripts/`:**
- Purpose: Session tooling, integrity checks, publishing, and continuous learning automation
- Contains: 78 scripts (bash + Python) covering: session lifecycle (start/end/parallel), sorry management (scan/update/targets), 21 integrity checks, dashboard operations, publishing (narratives, blueprints, papers), continuous learning (calibrate, attempt-log, backfill)
- Key files: `start-session.sh`, `end-session.sh`, `sorry-scan.sh`, `push-dashboard.sh`, `emit.sh`

**`dashboard/`:**
- Purpose: Live dashboard as a Cloudflare Worker showing proof progress graph and event feed
- Contains: ES module Worker (bundled by esbuild), 3 views (graph, live, learn), API endpoints, KV-backed state
- Key files: `src/index.js` (entry point), `src/html/shell.js` (all client-side rendering), `src/api/routes.js`

**`JOURNAL/`:**
- Purpose: Session narrative logs (institutional memory for continuous learning)
- Contains: 141 session journals (markdown), session SVGs, activity log, template
- Key files: `TEMPLATE.md` (17 sections), `session-NNN.md`

## Key File Locations

**Entry Points:**
- `PhysProof.lean`: Root import -- the file `lake build` compiles
- `Makefile`: All user-facing commands
- `dashboard/src/index.js`: Dashboard Worker entry point

**Configuration:**
- `lakefile.toml`: Lean build config (Mathlib version, options, dependencies)
- `lean-toolchain`: Lean version pin (`v4.29.0-rc6`)
- `wrangler.jsonc`: Cloudflare Workers config (for Papers hosting)
- `dashboard/package.json`: Dashboard build dependencies (esbuild, wrangler)

**Core Logic (critical-path files for Yang-Mills):**
- `PhysProof/Analysis/UnboundedOperator/Basic.lean`: Foundation (sorry-free)
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`: PVMs
- `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean`: T = integral lambda dE(lambda)
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`: THE 7 axioms
- `PhysProof/Physics/QFT/Axioms/PoincareGroup.lean`: Symmetry group
- `PhysProof/Targets/YangMillsMassGap.lean`: THE theorem statement

**Testing:**
- `tests/dashboard-smoke.js`: Puppeteer dashboard test
- `tests/data-pipeline-smoke.sh`: Data pipeline validation
- No Lean test files -- validation is via `#check`, `example`, and `assert_no_sorry` in source files

**State (hidden data files):**
- `.sorry-db`: Master sorry database (637 entries, 150 nodes)
- `.contagion-db`: Axiom contagion graph
- `.signature-registry`: Type signature snapshots
- `.audit-db`: Audit findings
- `.references-db`: Cross-reference graph

## Naming Conventions

**Files:**
- Lean source: `CamelCase.lean` (e.g., `WightmanAxioms.lean`, `SpectralMeasure.lean`)
- Scripts: `kebab-case.sh` or `kebab-case.py` (e.g., `sorry-scan.sh`, `axiom-contagion.py`)
- Journal: `session-NNN.md` with zero-padded 3-digit number (e.g., `session-042.md`)
- Dashboard JS: `kebab-case.js` (e.g., `graph-layout.js`, `svg-assets.js`)

**Directories:**
- Lean modules: `CamelCase` matching the mathematical domain (e.g., `UnboundedOperator/`, `FiberBundle/`)
- Infrastructure: `lowercase` (e.g., `scripts/`, `dashboard/`, `tests/`)

**Lean Modules:**
- Module path mirrors directory path: `PhysProof.Analysis.UnboundedOperator.Basic` -> `PhysProof/Analysis/UnboundedOperator/Basic.lean`
- Namespace: All definitions in `namespace PhysProof` (opened at top of each file)

**Hidden Files:**
- State databases: `.kebab-case-db` or `.kebab-case` (e.g., `.sorry-db`, `.contagion-db`)
- Stamps: `.kebab-case-stamp` (e.g., `.build-clean-stamp`)

## Where to Add New Code

**New Lean Module (mathematical content):**
- Determine which layer it belongs to (Foundations, Analysis, Geometry, Algebra, Physics)
- Place in the appropriate subdirectory following the existing hierarchy
- Add `import` to `PhysProof.lean` in the correct section
- Add `@dashboard` YAML header with `id`, `label`, `phase`, `difficulty`, `blocks`, `blockedBy`, `desc`
- Add `-- SORRY STATUS:` blocks for any `sorry` declarations
- File MUST compile: `lake build PhysProof.Path.To.Module`

**New Validation Test:**
- Create `PhysProof/Validation/FooTest.lean`
- Import `PhysProof.Validation.Falsifiability` and `PhysProof.Validation.TestablePrediction`
- Import the relevant physics module being tested
- Add `import PhysProof.Validation.FooTest` to `PhysProof.lean` under the Validation section
- Follow the pattern: `instance : TestablePrediction FooTheory FooExperiment`

**New Target:**
- Create `PhysProof/Targets/FooTarget.lean`
- Import the modules it depends on
- Add `import PhysProof.Targets.FooTarget` to `PhysProof.lean` under the Targets section
- Add `@dashboard` YAML header with `milestone: true` if applicable

**New Integrity Check:**
- Create `scripts/foo-audit.py` or `scripts/foo-scan.sh`
- Add a `make foo` target in `Makefile`
- Add to the `integrity:` dependency list in `Makefile`
- Add to `start-session.sh` integrity wave (Wave 1 for fast, Wave 2 for build-dependent)
- Add to `end-session.sh` Phase A if it should gate commits

**New Dashboard Feature:**
- Edit files in `dashboard/src/` (NOT directly in `dist/`)
- Client-side rendering logic goes in `dashboard/src/html/shell.js`
- API endpoints go in `dashboard/src/api/routes.js`
- Run `node tests/dashboard-smoke.js` before and after edits
- Build: `cd dashboard && npm run build`
- Deploy: `make deploy`

**New Script:**
- Place in `scripts/`
- Use `set -euo pipefail` for bash scripts
- Follow existing naming: `action-noun.sh` or `action-noun.py`
- Add to `Makefile` if user-facing

## Special Directories

**`.lake/`:**
- Purpose: Lean build artifacts (oleans, compiled libraries, dependency builds)
- Generated: Yes (by `lake build`)
- Committed: No (in `.gitignore`)
- Note: Contains Mathlib compiled oleans (~2GB). `lake exe cache get` downloads pre-built oleans. Parallel sessions use btrfs reflink to copy this efficiently.

**`dashboard/dist/`:**
- Purpose: Bundled Worker output
- Generated: Yes (by `npm run build` / esbuild)
- Committed: No

**`dashboard/.wrangler/`:**
- Purpose: Wrangler local dev state (KV simulation, cache)
- Generated: Yes
- Committed: No

**`Papers/`:**
- Purpose: Hosted mathematical papers (served via Cloudflare Workers)
- Generated: Yes (by `scripts/export-papers-html.py`)
- Committed: Yes

**`docs/blueprints/`:**
- Purpose: HTML proof blueprints
- Generated: Yes (by `scripts/generate-blueprints.py`)
- Committed: Yes

**`.claude/`:**
- Purpose: Claude Code session configuration, hooks, worktree state
- Generated: Partially (worktrees are session-specific)
- Committed: Partially (settings.json committed, worktrees not)

**`JOURNAL/`:**
- Purpose: Institutional memory -- session narratives, activity logs
- Generated: Written by humans/Claude during sessions
- Committed: Yes (essential for continuous learning)

---

*Structure analysis: 2026-04-03*
