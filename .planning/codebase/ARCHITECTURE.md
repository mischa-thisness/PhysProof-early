# Architecture

**Analysis Date:** 2026-03-14

## Pattern Overview

**Overall:** Top-down formal mathematics library with supporting tooling

PhysProof is a Lean 4 proof library (built on Mathlib) that formalizes mathematical physics from first principles, culminating in a formal statement of the Yang-Mills Existence and Mass Gap Millennium Prize Problem. It follows a "typed sorry" methodology where correct type signatures are the primary scientific contribution, with proofs filled in incrementally over sessions.

**Key Characteristics:**
- Top-down architecture: the final theorem statement (`yang_mills_existence_and_mass_gap`) drives every module's existence
- Three parallel development tracks (Analysis, Geometry, Algebra) converging at the QFT axiom layer
- Lean 4 library with Mathlib as sole external dependency for mathematics
- Supporting tooling layer (shell scripts, Python utilities, Cloudflare Worker dashboard) for session management, sorry tracking, and progress visualization
- 169 open `sorry` placeholders, 4 proven, across 35 Lean source files (~7100 lines)

## Layers

**Layer 1 — Foundations:**
- Purpose: Establish conventions, dimensional analysis, and physical constants used throughout
- Location: `PhysProof/Foundations/`
- Contains: `Units.lean` (dimension type system), `Convention.lean` (metric signature, spacetime indices, Minkowski metric), `PhysicalConstants.lean` (typed physical constants)
- Depends on: Mathlib only
- Used by: All Physics modules

**Layer 2A — Analysis (Track A, Critical Path):**
- Purpose: Unbounded operator theory and spectral theory — fills a gap in Mathlib
- Location: `PhysProof/Analysis/UnboundedOperator/`
- Contains: `Basic.lean` → `Adjoint.lean` → `Spectrum.lean` → `SpectralMeasure.lean` → `SpectralTheorem.lean` → `StonesTheorem.lean` + `Semigroup.lean`
- Depends on: Mathlib inner product spaces, topology, measure theory
- Used by: Quantum mechanics, QFT axioms, free field theory
- **This is the most active development area.** The `UnboundedOperator` structure is novel (not in Mathlib).

**Layer 2B — Geometry (Track B):**
- Purpose: Fiber bundle geometry for gauge theories
- Location: `PhysProof/Geometry/FiberBundle/`
- Contains: `PrincipalBundle.lean` → `Connection.lean` → `Curvature.lean` → `GaugeTransformation.lean` → `AssociatedBundle.lean`
- Depends on: Mathlib topology, group actions
- Used by: Classical Yang-Mills, final theorem statement (Phase 5 only)
- **Not needed for free field theory (Phase 4).**

**Layer 2C — Algebra (Track C):**
- Purpose: Lie group theory — SU(n), SO(n), compact simple classification
- Location: `PhysProof/Algebra/LieGroup/`
- Contains: `MatrixLieGroup.lean` → `CompactSimple.lean` → `Representations.lean`
- Depends on: Mathlib matrix algebra, group theory
- Used by: Yang-Mills classical theory, final theorem statement

**Layer 3 — Classical Physics:**
- Purpose: Lagrangian/Hamiltonian mechanics, Noether's theorem, classical field theories
- Location: `PhysProof/Physics/Classical/`
- Contains: `Lagrangian.lean`, `Hamiltonian.lean`, `Noether.lean`, `Maxwell.lean`, `YangMillsClassical.lean`
- Depends on: Foundations (conventions, units), Geometry (for YM), Algebra (for gauge group)
- Used by: Final theorem statement (classical limit)

**Layer 4 — Quantum Mechanics:**
- Purpose: Hilbert space QM framework — states, observables, dynamics
- Location: `PhysProof/Physics/Quantum/`
- Contains: `HilbertSpaceQM.lean`, `SchrodingerEquation.lean`, `HarmonicOscillator.lean`
- Depends on: Analysis (unbounded operators), Foundations
- Used by: QFT axioms, Fock space construction

**Layer 5 — QFT Axioms:**
- Purpose: The three axiom systems for rigorous QFT + reconstruction theorems
- Location: `PhysProof/Physics/QFT/Axioms/`
- Contains: `WightmanAxioms.lean` (the 7 Wightman axioms), `OsterwalderSchrader.lean` (Euclidean axioms), `HaagKastler.lean` (algebraic QFT), `Reconstruction.lean` (OS → Wightman bridge)
- Depends on: All three tracks converge here (Analysis for spectral theory, Geometry via classical limit, Algebra for gauge group)
- Used by: Target theorem statements, free field verification

**Layer 6 — Free Field Theory:**
- Purpose: Construct the free massive scalar field and verify Wightman axioms
- Location: `PhysProof/Physics/QFT/FreeField/`
- Contains: `FockSpace.lean` (bosonic/fermionic Fock spaces, CCR/CAR), `ScalarField.lean` (free scalar field construction)
- Depends on: Analysis (Track A), QFT Axioms. Does NOT depend on Geometry (Track B).
- Used by: First complete verification target

**Layer 7 — Target Theorems:**
- Purpose: The Millennium Prize Problem statement and proof strategies
- Location: `PhysProof/Targets/`
- Contains: `YangMillsMassGap.lean` (main theorem), `MassGapFromLattice.lean` (lattice strategy), `MassGapFromOS.lean` (Euclidean strategy)
- Depends on: Everything above
- Used by: Nothing (these are the end goals)

**Tooling Layer — Session Infrastructure:**
- Purpose: Manage development sessions, track sorry progress, deploy dashboard
- Location: `scripts/`, `Makefile`, `dashboard/`
- Contains: Shell scripts for session management, sorry scanning, dashboard deployment; Python for analysis; Cloudflare Worker for visualization
- Depends on: Lean build system, Cloudflare API, 1Password CLI
- Used by: Developer (Claude Code sessions)

## Data Flow

**Proof Development Flow:**

1. `make session` (or `bash scripts/start-session.sh`) scans sorrys, builds project, generates `.session-briefing.md`
2. Developer modifies `.lean` files — fills in `sorry` placeholders with proofs
3. `lake build` validates all changes typecheck (8167+ jobs)
4. `make end` (or `bash scripts/end-session.sh`) runs the full pipeline:
   - Sorry scan → `.sorry-db` (JSON database of all sorrys with metadata)
   - Update `CLAUDE.md` auto-generated section (build status, sorry stats)
   - Bridge `.claude/sessions/` → `JOURNAL/session-NNN.md`
   - Git commit and push
   - Dashboard sync (sorry-db + sessions + build status) → Cloudflare KV

**Dashboard Data Flow:**

1. `scripts/sorry-scan.sh` → `.sorry-db` (JSON: sorry entries grouped by parent declaration)
2. `scripts/push-dashboard.sh` → POST to `physproof.thisness.us/api/sync` (sorry-db) + `/api/session` (journals)
3. `scripts/emit.sh` → POST to `/api/event` (live activity events during sessions)
4. Dashboard Worker (`dashboard/src/index.js`) reads from Cloudflare KV `PHYSPROOF` namespace
5. Client renders dependency graph view (`/`) or live feed (`/live`)

**Import Dependency Chain (Lean modules):**

```
Mathlib
  ↓
Foundations/{Units, Convention, PhysicalConstants}
  ↓                    ↓                       ↓
Analysis/UO/*    Geometry/FiberBundle/*   Algebra/LieGroup/*
  ↓                    ↓                       ↓
Physics/Quantum/*   Physics/Classical/*    Physics/Classical/YM
  ↓                    ↓                       ↓
Physics/QFT/Axioms/{Wightman, OS, HK, Reconstruction}
  ↓                    ↓
Physics/QFT/FreeField/*
  ↓
Targets/{YangMillsMassGap, MassGapFromLattice, MassGapFromOS}
```

**State Management:**
- `.sorry-db`: JSON file tracking all sorry entries with status, description, strategy, kind
- `.session-briefing.md`: Generated per-session context (build status, priority targets)
- `CLAUDE.md`: Auto-updated tail section with current build state, sorry stats, recent proofs
- `JOURNAL/session-NNN.md`: Per-session markdown logs
- `JOURNAL/activity.log`: Append-only activity log
- Cloudflare KV (`PHYSPROOF` namespace): Remote state for dashboard (sorry-db, sessions, events)

## Key Abstractions

**UnboundedOperator (Novel):**
- Purpose: Represents operators on Hilbert spaces that are not defined on the full space (position, momentum, Hamiltonians)
- Examples: `PhysProof/Analysis/UnboundedOperator/Basic.lean`
- Pattern: Structure with `domain : Submodule ℂ H`, `domain_dense : Dense`, `toFun : domain →ₗ[ℂ] H`
- Critical: Fills a gap in Mathlib — no unbounded operator library exists there

**WightmanTheory:**
- Purpose: Packages all 7 Wightman axioms into a single structure
- Examples: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
- Pattern: Structure parameterized by `FieldIndex` and Hilbert space `H` with typeclass instances

**PrincipalBundle:**
- Purpose: Models gauge field geometry (standalone, not using Mathlib's `FiberBundle` type family API)
- Examples: `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean`
- Pattern: Structure with explicit projection `proj : P → M` and Mathlib's `MulAction G P`

**CompactSimpleLieGroup:**
- Purpose: Typeclass for gauge groups in Yang-Mills theory
- Examples: `PhysProof/Algebra/LieGroup/CompactSimple.lean`
- Pattern: `class CompactSimpleLieGroup ... : Prop` extending `TopologicalSpace`, `Group`

**Dimension / Quantity:**
- Purpose: Type-safe dimensional analysis
- Examples: `PhysProof/Foundations/Units.lean`
- Pattern: `Dimension` is an `AddCommGroup` (7 SI base exponents), `Quantity d` is `ℝ` tagged by dimension

## Entry Points

**Lean Build:**
- Location: `PhysProof.lean` (root import file)
- Triggers: `lake build` or `make build`
- Responsibilities: Imports all 35 modules, ensures everything typechecks

**Session Start:**
- Location: `scripts/start-session.sh` (also `make session`)
- Triggers: Beginning of a Claude Code session
- Responsibilities: Scan sorrys, build project, generate briefing, create session journal

**Session End:**
- Location: `scripts/end-session.sh` (also `make end`)
- Triggers: End of a Claude Code session
- Responsibilities: Full pipeline — scan, update context, bridge journals, git commit, dashboard sync, SourceHut sync

**Dashboard:**
- Location: `dashboard/src/index.js` (Cloudflare Worker)
- Triggers: HTTP requests to `physproof.thisness.us`
- Responsibilities: Serve SPA (graph view + live feed), API endpoints for sync/state/events

**Sorry Scanner:**
- Location: `scripts/sorry-scan.sh`
- Triggers: `make scan`, session start/end
- Responsibilities: Parse all `.lean` files, group sorrys by parent declaration, write `.sorry-db`

## Error Handling

**Strategy:** Lean's type system IS the error handling — if it doesn't typecheck, it's wrong.

**Patterns:**
- `sorry` with documented TODO comments for known gaps: every sorry has STATUS, DIFFICULTY, STRATEGY, REFERENCE
- `lake build` returns nonzero on errors (warnings for `sorry` usage are expected and correct)
- Build scripts capture output to `.last-build-output` for analysis
- Dashboard shows build status (success/failure) via synced state

## Cross-Cutting Concerns

**Logging:** Session journals (`JOURNAL/session-NNN.md`) and activity log (`JOURNAL/activity.log`). Live events via `scripts/emit.sh` to dashboard.

**Validation:** `lake build` (8167+ jobs) validates all Lean code typechecks. `autoImplicit = false` and `relaxedAutoImplicit = false` catch implicit variable bugs early.

**Authentication:** Dashboard sync uses `X-Sync-Key` header (secret stored in Cloudflare Workers). Dashboard deployment uses Cloudflare Global API Key via 1Password.

**Convention Enforcement:** `Convention.lean` fixes global conventions (metric signature, inner product linearity, index naming). `CLAUDE.md` Coding Standards section prescribes naming patterns matching Mathlib.

---

*Architecture analysis: 2026-03-14*
