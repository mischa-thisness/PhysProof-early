# Codebase Structure

**Analysis Date:** 2026-03-14

## Directory Layout

```
PhysProof/
├── PhysProof.lean                              # Root import file (all 35 modules)
├── lakefile.toml                               # Lake project config (Mathlib v4.29.0-rc6)
├── lean-toolchain                              # Lean version (v4.29.0-rc6)
├── lake-manifest.json                          # Dependency lockfile
├── Makefile                                    # Developer commands (build/scan/end/deploy)
├── CLAUDE.md                                   # Project context + auto-generated state
├── README.md                                   # Public-facing documentation
├── .env                                        # Environment config (exists, not read)
├── .gitignore                                  # Build artifacts, .env, .lake/
├── .sorry-db                                   # JSON sorry database (generated)
├── .session-briefing.md                        # Session context (generated, gitignored)
├── .last-build-output                          # Last lake build output (generated)
│
├── PhysProof/                                  # Lean 4 source library (35 files, ~7100 lines)
│   ├── Foundations/                             # Layer 1: conventions and units
│   │   ├── Units.lean                          # Dimension type, Quantity type (216 lines)
│   │   ├── Convention.lean                     # Minkowski metric, spacetime indices (141 lines)
│   │   └── PhysicalConstants.lean              # ℏ, c, G as typed Quantity values (120 lines)
│   │
│   ├── Analysis/                               # Layer 2A: spectral theory (critical path)
│   │   └── UnboundedOperator/
│   │       ├── Basic.lean                      # UnboundedOperator structure, graph, closed (166 lines)
│   │       ├── Adjoint.lean                    # Adjoint, symmetric, self-adjoint (380 lines)
│   │       ├── Spectrum.lean                   # Resolvent, spectrum, key theorems (646 lines)
│   │       ├── SpectralMeasure.lean            # Projection-valued measures (217 lines)
│   │       ├── SpectralTheorem.lean            # T = ∫ λ dE(λ) (126 lines)
│   │       ├── StonesTheorem.lean              # U(t) = e^{-iHt} (210 lines)
│   │       └── Semigroup.lean                  # C₀-semigroups, Hille-Yosida (192 lines)
│   │
│   ├── Geometry/                               # Layer 2B: gauge geometry
│   │   └── FiberBundle/
│   │       ├── PrincipalBundle.lean            # Principal G-bundle structure (242 lines)
│   │       ├── Connection.lean                 # Ehresmann connection forms (200 lines)
│   │       ├── Curvature.lean                  # Curvature 2-form, Bianchi (301 lines)
│   │       ├── GaugeTransformation.lean        # Gauge group, gauge orbits (148 lines)
│   │       └── AssociatedBundle.lean           # Associated vector bundles P ×_G F (151 lines)
│   │
│   ├── Algebra/                                # Layer 2C: Lie groups
│   │   └── LieGroup/
│   │       ├── MatrixLieGroup.lean             # SU(n), SO(n), U(n) definitions (374 lines)
│   │       ├── CompactSimple.lean              # Classification, CompactSimpleLieGroup class (229 lines)
│   │       └── Representations.lean            # Adjoint, fundamental reps (244 lines)
│   │
│   ├── Physics/
│   │   ├── Classical/                          # Layer 3: classical mechanics & field theory
│   │   │   ├── Lagrangian.lean                 # Action, Euler-Lagrange (124 lines)
│   │   │   ├── Hamiltonian.lean                # Legendre transform (138 lines)
│   │   │   ├── Noether.lean                    # Symmetry → conservation (132 lines)
│   │   │   ├── Maxwell.lean                    # U(1) gauge theory (162 lines)
│   │   │   └── YangMillsClassical.lean         # YM action, field equations (178 lines)
│   │   │
│   │   ├── Quantum/                            # Layer 4: quantum mechanics
│   │   │   ├── HilbertSpaceQM.lean             # States, observables, Born rule (161 lines)
│   │   │   ├── SchrodingerEquation.lean        # iℏ∂ψ/∂t = Hψ (148 lines)
│   │   │   └── HarmonicOscillator.lean         # Fock space, creation/annihilation (170 lines)
│   │   │
│   │   └── QFT/
│   │       ├── Axioms/                         # Layer 5: axiomatic QFT
│   │       │   ├── WightmanAxioms.lean         # The 7 Wightman axioms (183 lines)
│   │       │   ├── OsterwalderSchrader.lean    # Euclidean axioms (161 lines)
│   │       │   ├── HaagKastler.lean            # Algebraic QFT (173 lines)
│   │       │   └── Reconstruction.lean         # OS → Wightman bridge (164 lines)
│   │       │
│   │       └── FreeField/                      # Layer 6: free field theory
│   │           ├── FockSpace.lean              # Bosonic/fermionic Fock space (153 lines)
│   │           └── ScalarField.lean            # Free massive scalar field (222 lines)
│   │
│   └── Targets/                                # Layer 7: theorem statements
│       ├── YangMillsMassGap.lean               # THE Millennium Prize theorem (171 lines)
│       ├── MassGapFromLattice.lean             # Lattice strategy (162 lines)
│       └── MassGapFromOS.lean                  # Euclidean strategy (192 lines)
│
├── scripts/                                    # Session tooling and automation
│   ├── start-session.sh                        # Session initialization (sorry scan + build + briefing)
│   ├── end-session.sh                          # Session wrap-up (scan + commit + push + sync)
│   ├── sorry-scan.sh                           # Parse sorrys → .sorry-db JSON
│   ├── update-claude-context.sh                # Update CLAUDE.md auto-generated section
│   ├── push-dashboard.sh                       # Sync sorry-db + sessions to Cloudflare KV
│   ├── deploy-dashboard.sh                     # Deploy dashboard Worker via Cloudflare API
│   ├── emit.sh                                 # Push live events to dashboard during sessions
│   ├── bridge-journals.py                      # Bridge .claude/sessions/ → JOURNAL/ format
│   ├── sync-sourcehut.sh                       # Mirror to SourceHut (public backup)
│   ├── lean-oracle.sh                          # Build wrapper with error analysis
│   ├── next-target.py                          # Analyze .sorry-db for highest-impact targets
│   ├── update-sorry.py                         # Sorry database management
│   └── generate-blueprints.py                  # Blueprint generation (experimental)
│
├── dashboard/                                  # Cloudflare Worker dashboard
│   ├── src/
│   │   └── index.js                            # Single Worker file (SPA + API)
│   ├── wrangler.toml                           # Cloudflare Worker config
│   ├── package.json                            # Node dependencies (wrangler only)
│   └── README.md                               # Dashboard documentation
│
├── JOURNAL/                                    # Session history
│   ├── session-001.md through session-015.md   # Per-session logs
│   ├── activity.log                            # Append-only activity log
│   └── lessons-learned.md                      # Accumulated debugging wisdom
│
├── .github/workflows/                          # CI/CD
│   ├── lean_action_ci.yml                      # Lean build CI
│   ├── create-release.yml                      # Release automation
│   └── update.yml                              # Update automation
│
├── .lake/                                      # Lake build cache (gitignored)
│   └── packages/mathlib/                       # Mathlib source (fetched by lake)
│
├── alffa.svg                                   # Project branding
├── logo.svg                                    # Project logo
├── logo v2.svg                                 # Updated project logo
├── bootstrap.sh                                # Initial project setup script
├── install-tooling.sh                          # Install dependencies (elan, lake, etc.)
├── lean-oracle.sh                              # Root symlink to scripts/lean-oracle.sh
├── sorry-scan.sh                               # Root symlink to scripts/sorry-scan.sh
├── update-claude-context.sh                    # Root symlink
├── start-session.sh                            # Root symlink
├── end-session.sh                              # Root symlink
├── next-target.py                              # Root symlink
├── update-sorry.py                             # Root symlink
├── SETUP-INSTRUCTIONS.md                       # Setup guide
├── EMIT-PROTOCOL.md                            # Live event protocol documentation
├── lessons-learned.md                          # Root-level lessons (also in JOURNAL/)
├── dashboard-v2.tar.gz                         # Dashboard archive
└── physproof-tooling.tar.gz                    # Tooling archive
```

## Directory Purposes

**`PhysProof/` (Lean source library):**
- Purpose: All formal mathematics lives here
- Contains: 35 `.lean` files organized by mathematical domain
- Key files: `PhysProof/Analysis/UnboundedOperator/Spectrum.lean` (646 lines, most proven theorems), `PhysProof/Targets/YangMillsMassGap.lean` (the main goal)
- Naming: `CamelCase` directories, `CamelCase.lean` files matching Lean namespace convention

**`PhysProof/Analysis/UnboundedOperator/`:**
- Purpose: The novel unbounded operator library (not in Mathlib)
- Contains: 7 files building from basic definitions to spectral theorem and Stone's theorem
- Key files: `Basic.lean` (core `UnboundedOperator` structure), `Spectrum.lean` (most proven theorems, 646 lines)
- **This is the most actively developed directory.**

**`PhysProof/Physics/QFT/Axioms/`:**
- Purpose: The three axiomatic frameworks for rigorous QFT
- Contains: Wightman axioms (primary), Osterwalder-Schrader (Euclidean), Haag-Kastler (algebraic), plus reconstruction
- Key files: `WightmanAxioms.lean` (defines `WightmanTheory`, `hasMassGap`, `isNontrivial`)

**`PhysProof/Targets/`:**
- Purpose: Top-level theorem statements and proof strategies
- Contains: The Millennium Prize statement + two proof strategy files
- Key files: `YangMillsMassGap.lean` (the `yang_mills_existence_and_mass_gap` theorem)

**`scripts/`:**
- Purpose: Session management, sorry tracking, dashboard deployment
- Contains: 13 scripts (bash + Python) for the development workflow
- Key files: `sorry-scan.sh` (parses sorrys into JSON), `push-dashboard.sh` (syncs to Cloudflare), `end-session.sh` (full pipeline)

**`dashboard/`:**
- Purpose: Live progress dashboard at physproof.thisness.us
- Contains: Single Cloudflare Worker (`src/index.js`) with SPA frontend + REST API
- Key files: `src/index.js` (all views and API endpoints inline), `wrangler.toml` (Cloudflare config)

**`JOURNAL/`:**
- Purpose: Session history and accumulated knowledge
- Contains: Per-session markdown logs, activity log, lessons-learned
- Key files: `session-NNN.md` (per-session), `activity.log` (append-only), `lessons-learned.md`

## Key File Locations

**Entry Points:**
- `PhysProof.lean`: Root import file — imports all 35 source modules
- `lakefile.toml`: Lake project configuration (Mathlib dependency, compiler options)
- `lean-toolchain`: Lean version pin (`leanprover/lean4:v4.29.0-rc6`)
- `Makefile`: Developer command interface (`make build`, `make end`, `make deploy`)

**Configuration:**
- `lakefile.toml`: `autoImplicit = false`, `relaxedAutoImplicit = false`, `maxSynthPendingDepth = 3`
- `lean-toolchain`: Version lock for Lean 4 compiler
- `lake-manifest.json`: Mathlib version lock
- `dashboard/wrangler.toml`: Cloudflare Worker config, KV namespace binding
- `.env`: Environment variables (exists, content not read)
- `.gitignore`: Excludes `.lake/`, `build/`, `.env`, `.session-briefing.md`, `.wrangler/`

**Core Logic (by development priority):**
- `PhysProof/Analysis/UnboundedOperator/Spectrum.lean`: Most proven theorems (spectrum_real, resolvent_identity, etc.)
- `PhysProof/Analysis/UnboundedOperator/Adjoint.lean`: Adjoint operator, self-adjointness (extensive proven content)
- `PhysProof/Analysis/UnboundedOperator/Basic.lean`: Foundation — `UnboundedOperator` structure
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`: `WightmanTheory` structure
- `PhysProof/Targets/YangMillsMassGap.lean`: The theorem statement

**Testing:**
- No separate test files. Testing is done inline via `#check` statements and `example` proofs within source files.
- `lake build` serves as the universal test: if it typechecks, it's correct.
- `scripts/sorry-scan.sh` serves as a regression tracker (sorry count should decrease over sessions).

## Naming Conventions

**Files:**
- Lean source: `CamelCase.lean` matching the Lean namespace (e.g., `SpectralMeasure.lean` → `PhysProof.Analysis.UnboundedOperator.SpectralMeasure`)
- Scripts: `kebab-case.sh` / `snake_case.py` (e.g., `sorry-scan.sh`, `next-target.py`)
- Journals: `session-NNN.md` (zero-padded 3-digit)

**Directories:**
- Lean: `CamelCase/` matching Lean namespace hierarchy
- Infrastructure: `lowercase/` (scripts, dashboard, JOURNAL)

**Lean module path convention:**
- File at `PhysProof/Foo/Bar/Baz.lean` → imported as `import PhysProof.Foo.Bar.Baz`
- Root file `PhysProof.lean` imports everything

## Where to Add New Code

**New Lean Module (e.g., Distribution theory):**
1. Create file: `PhysProof/Analysis/Distribution/Schwartz.lean`
2. Add import to `PhysProof.lean`: `import PhysProof.Analysis.Distribution.Schwartz`
3. Namespace: `namespace PhysProof` at top of file
4. Follow the existing file template: copyright header, `/-! ... -/` module docstring, `noncomputable section`, variable declarations
5. Run `lake build` to verify

**New Theorem or Definition in Existing Module:**
1. Add directly to the relevant `.lean` file
2. Follow Mathlib naming: `UnboundedOperator.newThing` for definitions, `UnboundedOperator.newThing_property` for theorems
3. If `sorry`-bodied, add the standard sorry documentation comment block (STATUS, DIFFICULTY, STRATEGY, REFERENCE)
4. Run `lake build PhysProof.Analysis.UnboundedOperator.Basic` for fast single-file check

**New Script:**
1. Place in `scripts/` directory
2. Add a `Makefile` target if it should be user-facing
3. Use `#!/bin/bash` with `set -euo pipefail`
4. Source any needed environment from `.env` if required

**New Phase / Track:**
1. Create new directory under `PhysProof/` (e.g., `PhysProof/Analysis/Distribution/`)
2. Add all files to `PhysProof.lean` root import
3. Document the dependency relationships in `CLAUDE.md` Build Order section
4. Run full `lake build` to verify integration

## Special Directories

**`.lake/`:**
- Purpose: Lake build cache and downloaded dependencies (Mathlib oleans)
- Generated: Yes (by `lake build`, `lake exe cache get`)
- Committed: No (in `.gitignore`)
- Critical: `lake exe cache get` downloads prebuilt Mathlib (~2GB). Without it, building Mathlib from source takes hours.

**`.claude/`:**
- Purpose: Claude Code session data and worktrees
- Generated: Yes (by Claude Code)
- Committed: Partially (sessions bridged to JOURNAL/)
- Contains: Session transcripts, agent worktrees

**`JOURNAL/`:**
- Purpose: Persistent session history
- Generated: By `scripts/end-session.sh` and `scripts/bridge-journals.py`
- Committed: Yes
- Dashboard reads session journals from here for display

**`dashboard/.wrangler/`:**
- Purpose: Wrangler local dev state
- Generated: Yes (by `npx wrangler dev`)
- Committed: No (in `.gitignore`)

**`.planning/`:**
- Purpose: GSD planning documents and codebase analysis
- Generated: By planning tools
- Committed: Varies

---

*Structure analysis: 2026-03-14*
