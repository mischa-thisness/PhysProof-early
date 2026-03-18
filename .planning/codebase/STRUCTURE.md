# Codebase Structure

**Analysis Date:** 2026-03-17

## Directory Layout

```
PhysProof/                              # Project root
├── PhysProof.lean                      # Root import file (imports all 60+ modules)
├── lakefile.toml                       # Lake build config (Mathlib v4.29.0-rc6)
├── lean-toolchain                      # Pinned Lean version
├── Makefile                            # Dev workflow commands
├── CLAUDE.md                           # Project instructions for Claude agents
├── README.md                           # Public README
├── .sorry-db                           # JSON database of all sorry entries
├── .session-briefing.md                # Auto-generated for parallel sessions
├── references.json                     # Bibliography for all modules
│
├── PhysProof/                          # All Lean source files
│   ├── Foundations/                    # Base layer: units, constants, conventions
│   │   ├── Units.lean                  # Dimension + Quantity type system
│   │   ├── PhysicalConstants.lean      # ℏ, c, G as typed Quantity values
│   │   ├── Convention.lean             # Metric signature, index types, Minkowski metric
│   │   └── ItFromBit/                  # Computable BF track (no noncomputable)
│   │       ├── Brainfuck.lean          # BF syntax, semantics, parser
│   │       ├── Interpreter.lean        # Fuel-bounded BF interpreter
│   │       ├── GapDetector.lean        # BF programs detecting spectral gaps
│   │       ├── TuringComplete.lean     # BF Turing completeness via RM simulation
│   │       ├── GapCorrectness.lean     # BF gap programs compute correctly
│   │       └── ItFromBit.lean          # Wheeler's "It from Bit" capstone
│   │
│   ├── Algebra/                        # Lie groups and representation theory
│   │   └── LieGroup/
│   │       ├── MatrixLieGroup.lean     # SU(n), SO(n) as concrete matrix groups
│   │       ├── CompactSimple.lean      # CompactSimpleLieGroup typeclass + instances
│   │       └── Representations.lean    # Adjoint rep, fundamental rep
│   │
│   ├── Analysis/                       # Operator theory (critical path)
│   │   ├── UnboundedOperator/          # Phase 1A-1E: the core analysis track
│   │   │   ├── Basic.lean              # UnboundedOperator structure, graph, closedness
│   │   │   ├── Adjoint.lean            # Adjoint domain, IsSymmetric, IsSelfAdjoint
│   │   │   ├── Spectrum.lean           # Resolvent set, spectrum, decomposition
│   │   │   ├── SpectralMeasure.lean    # PVMs, SpectralMeasure, HasMassGap (KEY)
│   │   │   ├── SpectralTheorem.lean    # T = ∫ λ dE(λ), Borel functional calculus
│   │   │   ├── StonesTheorem.lean      # Stone's theorem: U(t) = e^{-iHt}
│   │   │   └── Semigroup.lean          # C₀-semigroups, Hille-Yosida
│   │   ├── SpectralTheory/
│   │   │   └── PVMBridge.lean          # Bridge: Mathlib CFC ↔ PVMs for bounded ops
│   │   ├── Distribution/
│   │   │   ├── SchwartzSpace.lean      # Schwartz space S(ℝⁿ) wrapper
│   │   │   ├── TemperedDistribution.lean  # Continuous functionals on S(ℝⁿ)
│   │   │   └── OperatorValuedDistribution.lean  # S(ℝⁿ) → unbounded operators
│   │   ├── FunctionalIntegral/
│   │   │   ├── GaussianMeasure.lean    # Infinite-dimensional Gaussian measures
│   │   │   └── ReflectionPositivity.lean  # OS reflection positivity
│   │   └── SpectralGap/
│   │       └── CorrelationDecay.lean   # Spectral gap ↔ exponential correlation decay
│   │
│   ├── Geometry/                       # Fiber bundles and differential geometry
│   │   ├── FiberBundle/
│   │   │   ├── PrincipalBundle.lean    # Principal G-bundle (extends Mathlib FiberBundle)
│   │   │   ├── Connection.lean         # Ehresmann connection, connection 1-form
│   │   │   ├── Curvature.lean          # Curvature 2-form F_A = dA + A∧A
│   │   │   ├── GaugeTransformation.lean  # Gauge group action, gauge orbits
│   │   │   └── AssociatedBundle.lean   # Associated bundle P ×_G F
│   │   └── Riemannian/
│   │       └── HodgeStar.lean          # Hodge star operator for Yang-Mills action
│   │
│   ├── Physics/
│   │   ├── Classical/
│   │   │   ├── Lagrangian.lean         # Action functional, Euler-Lagrange equations
│   │   │   ├── Hamiltonian.lean        # Legendre transform, Hamilton's equations
│   │   │   ├── Noether.lean            # Noether's theorem: symmetry → conservation
│   │   │   ├── YangMillsClassical.lean # YM action S[A], YM equations, Bianchi identity
│   │   │   └── Maxwell.lean            # U(1) gauge theory (simplest YM)
│   │   ├── Quantum/
│   │   │   ├── HilbertSpaceQM.lean     # States, observables, Born rule
│   │   │   ├── SchrodingerEquation.lean  # iℏ ∂ψ/∂t = Hψ
│   │   │   └── HarmonicOscillator.lean # Fock space, creation/annihilation operators
│   │   ├── CondensedMatter/
│   │   │   ├── CrystalLattice.lean     # Symmetries of crystal lattices
│   │   │   ├── TightBinding.lean       # Tight-binding models
│   │   │   ├── BlochTheory.lean        # Bloch's theorem for periodic potentials
│   │   │   └── BandGap.lean            # Energy bands and spectral gaps in solids
│   │   └── QFT/
│   │       ├── Axioms/
│   │       │   ├── PoincareGroup.lean  # MinkowskiSpace, PoincareGroup, PoincareCover
│   │       │   ├── WightmanAxioms.lean # WightmanTheory structure (7 axioms)
│   │       │   ├── OsterwalderSchrader.lean  # OS axioms, Schwinger functions
│   │       │   ├── HaagKastler.lean    # AQFT: local net of C*-algebras
│   │       │   └── Reconstruction.lean # OS → Wightman reconstruction theorem
│   │       ├── FreeField/
│   │       │   ├── FockSpace.lean      # Bosonic Fock space, creation/annihilation
│   │       │   └── ScalarField.lean    # Free scalar field as WightmanTheory (first target)
│   │       ├── Constructive/
│   │       │   ├── LatticeGaugeTheory.lean  # Wilson action, lattice gauge fields
│   │       │   ├── TransferMatrix.lean # Transfer matrix Hamiltonian formulation
│   │       │   └── ContinuumLimit.lean # Taking lattice spacing a → 0
│   │       └── Renormalization/
│   │           └── EpsteinGlaser.lean  # Epstein-Glaser renormalization
│   │
│   └── Targets/                        # Final theorem statements (leaf nodes)
│       ├── YangMillsMassGap.lean       # THE MILLENNIUM THEOREM STATEMENT
│       ├── MassGapFromLattice.lean     # Lattice attack strategy
│       ├── MassGapFromOS.lean          # Euclidean/OS attack strategy
│       ├── ItFromBitBridge.lean        # Discrete ↔ continuous mass gap bridge
│       ├── SpectralGapUndecidability.lean  # Undecidability of spectral gap
│       └── SpectralGapHierarchy.lean   # Hierarchy of spectral gap conditions
│
├── dashboard/                          # Cloudflare Worker dashboard backend
│   ├── src/index.js                    # Single Worker file (graph + live feed views)
│   └── wrangler.toml                   # Cloudflare config
│
├── JOURNAL/                            # Session journals (one per session)
│   ├── activity.log
│   └── session-NNN.md                  # Per-session proof logs
│
├── scripts/                            # Dev tooling
│   ├── sorry-scan.sh                   # Scan .lean files → update .sorry-db
│   ├── update-sorry.py                 # CLI for .sorry-db manipulation
│   ├── next-target.py                  # Suggest highest-impact next proof targets
│   ├── emit.sh                         # Emit live events to dashboard
│   ├── start-session.sh                # Prepare session briefing
│   ├── end-session.sh                  # Commit + dashboard sync + SourceHut push
│   ├── start-parallel-session.sh       # Prepare parallel session with sub-agents
│   ├── setup-worktree.sh               # Sub-agent worktree setup
│   ├── assign-targets.py               # Partition proof targets for parallel agents
│   ├── lean-oracle.sh                  # Rich build feedback via lake build
│   ├── push-dashboard.sh               # Sync sorry-db + journals to dashboard KV
│   ├── deploy-dashboard.sh             # Deploy Cloudflare Worker via 1Password API
│   ├── bridge-journals.py              # Bridge .claude/sessions/ → JOURNAL/ format
│   ├── generate-blueprints.py          # Generate static HTML / LaTeX blueprints
│   ├── detect-vacuous.py               # Detect theorems with vacuous statements
│   ├── fetch-hypothesis.py             # Fetch Hypothesis annotations tagged 'phys'
│   └── sync-sourcehut.sh               # Mirror Lean source + journals to SourceHut
│
├── docs/                               # Generated documentation
│   └── latex/                          # LaTeX blueprint output (generated)
│
└── .claude/                            # Claude agent tooling
    ├── sessions/                       # Per-session raw logs (auto-bridged to JOURNAL/)
    ├── commands/gsd/                   # GSD slash commands
    └── worktrees/                      # Git worktrees for parallel sub-agents
```

## Directory Purposes

**`PhysProof/Foundations/`:**
- Purpose: Zero-dependency base layer providing the mathematical language for physics
- Contains: Type-safe dimensional analysis (`Dimension`, `Quantity`), physical constants with units, metric signature choice, index type aliases
- Key files: `Convention.lean` (most-imported outside foundations), `Units.lean`

**`PhysProof/Foundations/ItFromBit/`:**
- Purpose: Computable track — MUST NOT use `noncomputable`; provides a BF-program characterization of the mass gap
- Contains: Full Brainfuck formalization from syntax through Turing completeness and gap detection correctness
- Key files: `Brainfuck.lean`, `GapDetector.lean`, `GapCorrectness.lean`

**`PhysProof/Analysis/UnboundedOperator/`:**
- Purpose: The critical analysis infrastructure path; Mathlib has no unbounded operator library
- Contains: Everything from the basic `UnboundedOperator` structure through the spectral theorem and Stone's theorem
- Key files: `Basic.lean` (foundation), `SpectralMeasure.lean` (contains `HasMassGap` — the core definition)

**`PhysProof/Physics/QFT/Axioms/`:**
- Purpose: The convergence point of all three parallel tracks; formalizes what a QFT is
- Contains: Poincaré group (Track C), Wightman axioms (convergence milestone), OS axioms, Haag-Kastler AQFT
- Key files: `WightmanAxioms.lean` (most-imported file in the project)

**`PhysProof/Targets/`:**
- Purpose: Final theorem statements; leaf nodes in the import graph — nothing imports them
- Contains: The Millennium theorem statement and all proof strategy scaffolds
- Key files: `YangMillsMassGap.lean` (the reason the whole project exists)

**`scripts/`:**
- Purpose: Session lifecycle management, sorry tracking, dashboard sync
- Contains: Shell scripts and Python tools; no Lean code
- Generated artifacts: `.sorry-db`, `.session-briefing.md`, `docs/latex/`, `docs/blueprints/`

**`dashboard/`:**
- Purpose: Live web dashboard showing proof graph, sorry counts, and session feed
- Contains: Single Cloudflare Worker (`src/index.js`) serving two views: `/` (graph), `/live` (event feed)
- Deployed to: `https://physproof.thisness.us/`

**`JOURNAL/`:**
- Purpose: Institutional memory — one Markdown file per proof session
- Contains: Session goals, what was proved, sorry status changes, approach notes
- Format: `session-NNN.md` where NNN is zero-padded session number

## Key File Locations

**Entry Points:**
- `PhysProof.lean`: Root import — includes every module; `lake build` compiles this
- `PhysProof/Targets/YangMillsMassGap.lean`: The theorem; start here to understand the project
- `Makefile`: All dev commands

**Configuration:**
- `lakefile.toml`: Lake config, Mathlib version pin (`v4.29.0-rc6`), leanOptions
- `lean-toolchain`: Lean version pin
- `.sorry-db`: JSON database of all sorry entries with status and metadata

**Core Logic (most critical files):**
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`: Defines `HasMassGap` — the mathematical heart of the project
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`: Defines `WightmanTheory` — the axiomatic target
- `PhysProof/Analysis/UnboundedOperator/Basic.lean`: Foundation for all spectral theory

**Testing:**
- `#check` and `example` statements at end of each `.lean` file (inline, not separate test files)
- `#print axioms TheoremName` in `Targets/YangMillsMassGap.lean` for axiom audits

## Naming Conventions

**Files:**
- CamelCase for the primary type defined: `UnboundedOperator.lean` defines `UnboundedOperator`
- Multi-word concepts without separator: `SpectralMeasure.lean`, `HaagKastler.lean`
- File name matches the primary definition or concept

**Directories:**
- Singular noun: `Algebra/`, `Analysis/`, `Geometry/`, `Physics/`
- Subdirectory mirrors Lean module path: `Analysis/UnboundedOperator/` → `PhysProof.Analysis.UnboundedOperator.*`

**Lean identifiers (follow Mathlib conventions):**
- Types, structures, typeclasses: `CamelCase` (e.g., `UnboundedOperator`, `WightmanTheory`, `CompactSimpleLieGroup`)
- Definitions and lemmas: `camelCase` with dot notation (e.g., `UnboundedOperator.graph`, `WightmanTheory.hasMassGap`)
- Hypotheses: `h`-prefix (e.g., `hsa : T.IsSelfAdjoint`, `hm : 0 < m`, `hclosed : T.IsClosed`)
- Predicate types on structures: `Is` prefix (e.g., `IsClosed`, `IsSelfAdjoint`, `IsSymmetric`, `IsCore`)

## Where to Add New Code

**New operator theory result:**
- Implementation: `PhysProof/Analysis/UnboundedOperator/` (add to relevant file or create new one in the directory)
- Import in: `PhysProof.lean` (add import line in the Analysis section)

**New physics module:**
- Implementation: `PhysProof/Physics/{Classical|Quantum|QFT|CondensedMatter}/NewFile.lean`
- Import in: `PhysProof.lean` (add import line in the corresponding Physics section)

**New attack strategy for the mass gap:**
- Implementation: `PhysProof/Targets/NewStrategy.lean`
- Import in: `PhysProof.lean` (add import line in the Targets section)
- Wire up: Add a theorem in `YangMillsMassGap.lean` showing the strategy implies the main theorem

**New Lie group or algebraic structure:**
- Implementation: `PhysProof/Algebra/LieGroup/NewFile.lean`
- Import in: `PhysProof.lean` (add in the Algebra section)

**New geometry concept:**
- Implementation: `PhysProof/Geometry/FiberBundle/` or `PhysProof/Geometry/Riemannian/`
- Import in: `PhysProof.lean` (add in the Geometry section)

**New BF/computation result (must be computable):**
- Implementation: `PhysProof/Foundations/ItFromBit/NewFile.lean`
- Do NOT add `noncomputable section` — this track must stay computable

## Special Directories

**`.lake/`:**
- Purpose: Lake build cache; compiled `.olean` files and Mathlib package
- Generated: Yes (by `lake build` / `lake exe cache get`)
- Committed: No (in `.gitignore`)

**`.claude/sessions/`:**
- Purpose: Raw per-session Claude interaction logs; auto-bridged to `JOURNAL/` by `bridge-journals.py`
- Generated: Yes (by Claude sessions)
- Committed: Yes (session logs are project memory)

**`.claude/worktrees/`:**
- Purpose: Temporary git worktrees created for parallel proof sub-agents
- Generated: Yes (by `scripts/setup-worktree.sh`)
- Committed: No

**`docs/latex/`:**
- Purpose: LaTeX blueprint output from `make latex` (`scripts/generate-blueprints.py`)
- Generated: Yes
- Committed: Optional (currently present per git status)

**`.planning/codebase/`:**
- Purpose: GSD codebase analysis documents consumed by `/gsd:plan-phase` and `/gsd:execute-phase`
- Generated: Yes (by `/gsd:map-codebase`)
- Committed: Yes

---

*Structure analysis: 2026-03-17*
