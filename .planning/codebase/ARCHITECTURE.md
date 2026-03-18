# Architecture

**Analysis Date:** 2026-03-17

## Pattern Overview

**Overall:** Top-down goal-driven formal proof library

**Key Characteristics:**
- A single ultimate theorem (`yang_mills_existence_and_mass_gap`) drives all module existence
- Every module exists because something above it in the dependency chain needs it
- Infrastructure is built bottom-up but designed top-down: the theorem statement is written first, then its dependencies
- `sorry` is used as a typed hole: it signals "this shape of thing is needed here" rather than "this is unfinished"
- Two parallel proof strategies (lattice and Euclidean/OS) both targeting the same theorem statement

## Layers

**Foundations Layer:**
- Purpose: Base types, physical constants, and global conventions used by everything
- Location: `PhysProof/Foundations/`
- Contains: `Dimension`, `Quantity` (units), named physical constants, metric signature, index types, Minkowski metric
- Depends on: Mathlib only
- Used by: All other layers

**Algebra Layer:**
- Purpose: Lie groups and representation theory needed by gauge theory
- Location: `PhysProof/Algebra/LieGroup/`
- Contains: `MatrixLieGroup`, `CompactSimpleLieGroup` typeclass, representation theory
- Depends on: Mathlib (`SpecialLinearGroup`, `LieGroup`)
- Used by: Geometry layer (principal bundles), Physics/Classical (Yang-Mills action), Targets

**Analysis Layer:**
- Purpose: Operator theory and functional analysis not in Mathlib
- Location: `PhysProof/Analysis/`
- Contains: `UnboundedOperator`, adjoints, spectrum, spectral measures, PVMs, spectral theorem, Stone's theorem, C₀-semigroups, Schwartz distributions, operator-valued distributions, Gaussian measures, reflection positivity
- Depends on: Mathlib (`InnerProductSpace`, `MeasureTheory`, `SchwartzMap`)
- Used by: Physics/Quantum, Physics/QFT, Targets

**Geometry Layer:**
- Purpose: Fiber bundles and differential geometry for gauge theory
- Location: `PhysProof/Geometry/`
- Contains: `PrincipalBundle`, `ConnectionForm`, curvature 2-form, gauge transformations, associated bundles, Hodge star
- Depends on: Algebra layer (Lie groups), Mathlib (`FiberBundle`, `SmoothManifold`)
- Used by: Physics/Classical (Yang-Mills classical), Targets (Phase 5)

**Physics Layer:**
- Purpose: Classical and quantum physics theories built on Analysis + Algebra + Geometry
- Location: `PhysProof/Physics/`
- Sub-layers:
  - `Classical/`: Lagrangian, Hamiltonian, Noether's theorem, Maxwell, Yang-Mills classical
  - `Quantum/`: Hilbert space QM, Schrödinger equation, harmonic oscillator/Fock space
  - `CondensedMatter/`: Crystal lattices, Bloch theory, tight-binding, band gaps
  - `QFT/Axioms/`: Poincaré group, Wightman axioms, Osterwalder-Schrader axioms, Haag-Kastler AQFT, OS reconstruction
  - `QFT/FreeField/`: Fock space, free scalar field (first complete Wightman theory target)
  - `QFT/Constructive/`: Lattice gauge theory, transfer matrix, continuum limit
  - `QFT/Renormalization/`: Epstein-Glaser renormalization
- Depends on: All lower layers
- Used by: Targets

**It from Bit Layer (parallel track):**
- Purpose: Formalize Wheeler's "It from Bit" thesis computationally; provide a computable characterization of the mass gap
- Location: `PhysProof/Foundations/ItFromBit/`
- Contains: Brainfuck syntax/semantics, fuel-bounded interpreter, gap detector programs, Turing completeness (RM simulation), gap correctness, It from Bit capstone
- Depends on: Mathlib only (MUST remain computable — no `noncomputable`)
- Used by: `Targets/ItFromBitBridge.lean`, `Targets/YangMillsMassGap.lean`

**Targets Layer:**
- Purpose: Final theorem statements for the Clay Millennium Problem and related results
- Location: `PhysProof/Targets/`
- Contains: `YangMillsMassGap.lean` (THE theorem), `MassGapFromLattice.lean` (lattice strategy), `MassGapFromOS.lean` (Euclidean strategy), `ItFromBitBridge.lean` (computation ↔ spectral gap), `SpectralGapUndecidability.lean`, `SpectralGapHierarchy.lean`
- Depends on: All layers
- Used by: Nothing (leaf nodes)

## Data Flow

**Primary dependency flow (top-down design, bottom-up implementation):**

```
yang_mills_existence_and_mass_gap (YangMillsMassGap.lean)
  ↓ requires
WightmanTheory (WightmanAxioms.lean)
  ↓ requires
  ├── PoincareCover / PoincareGroup (PoincareGroup.lean)
  │     ↓ requires RestrictedLorentzGroup, SL2C, SemidirectProduct
  ├── OperatorValuedDistribution (OperatorValuedDistribution.lean)
  │     ↓ requires UnboundedOperator, TemperedDistribution
  ├── SpectralMeasure / HasMassGap (SpectralMeasure.lean)
  │     ↓ requires ProjectionValuedMeasure, UnboundedOperator.spectrum
  └── UnboundedOperator.IsSelfAdjoint (Adjoint.lean)
        ↓ requires UnboundedOperator (Basic.lean)
```

**It from Bit parallel flow:**

```
yang_mills_it_from_bit (YangMillsMassGap.lean)
  ↓ delegates to
it_from_bit_bridge (ItFromBitBridge.lean)
  ↓ connects
HasMassGap (SpectralMeasure.lean)  ←→  FiniteSpectrumHasGap (GapDetector.lean)
                                         ↑
                               BF gap detector program
                               (proved correct in GapCorrectness.lean)
```

**Lattice strategy flow:**

```
yang_mills_existence_and_mass_gap
  ←  lattice_to_wightman (MassGapFromLattice.lean)
       ←  lattice_massGap_uniform (KEY OPEN: gap survives continuum limit)
            ←  lattice_massGap_pos (transfer matrix on finite lattice)
                 ←  TimesliceHilbert, transferMatrix, wilsonAction
```

## Key Abstractions

**`UnboundedOperator H`:**
- Purpose: An operator with dense domain D ⊆ H and linear map D → H; replaces missing Mathlib type
- Examples: `PhysProof/Analysis/UnboundedOperator/Basic.lean` (core), `Adjoint.lean` (self-adjointness), `Spectrum.lean` (resolvent/spectrum)
- Pattern: `structure` with fields `domain : Submodule ℂ H`, `domain_dense : Dense domain`, `toFun : domain →ₗ[ℂ] H`

**`WightmanTheory FieldIndex H`:**
- Purpose: All 7 Wightman axioms packaged as a structure; the formal definition of a QFT
- Examples: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
- Pattern: large `structure` with axiom fields; `hasMassGap`, `isNontrivial`, `hasClassicalLimit` are derived predicates

**`SpectralMeasure T hsa` / `HasMassGap T hsa E Δ`:**
- Purpose: The projection-valued measure of a self-adjoint operator; the precise definition of the mass gap
- Examples: `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`
- Pattern: `HasMassGap` requires `0 < Δ`, `E.pvm.proj (Set.Ioo 0 Δ) = zero`, `E.pvm.proj (Set.Ici Δ) ≠ zero`

**`CompactSimpleLieGroup G` (typeclass):**
- Purpose: Marks the gauge group G as compact and simple — required by the Millennium theorem statement
- Examples: `PhysProof/Algebra/LieGroup/CompactSimple.lean`
- Pattern: Typeclass extending `LieGroup`, `CompactSpace`, `SimpleGroup`

**`FiniteSpectrum` / `FiniteSpectrumHasGap`:**
- Purpose: Discrete integer approximation of spectra, used by BF gap detector; bridges computation to analysis
- Examples: `PhysProof/Targets/ItFromBitBridge.lean`, `PhysProof/Foundations/ItFromBit/ItFromBit.lean`

## Entry Points

**`PhysProof.lean` (root import file):**
- Location: `PhysProof.lean`
- Triggers: `lake build PhysProof` — imports all 60+ files in dependency order
- Responsibilities: Defines the full import DAG; acts as the library's public API surface

**`PhysProof/Targets/YangMillsMassGap.lean`:**
- Location: `PhysProof/Targets/YangMillsMassGap.lean`
- Triggers: Scientific focus of the project; `#print axioms yang_mills_existence_and_mass_gap`
- Responsibilities: States the Millennium theorem, partial results, It from Bit corollary, and axiom audit trail

**`Makefile` targets:**
- Location: `Makefile`
- Triggers: `make build`, `make check F=...`, `make session`, `make end`, `make parallel`
- Responsibilities: Wraps `lake build`, `scripts/lean-oracle.sh`, session lifecycle, dashboard deployment

## Error Handling

**Strategy:** Type-level correctness via Lean's dependent type system; runtime errors are impossible by construction

**Patterns:**
- `sorry` with mandatory `-- SORRY STATUS:` comment serves as a typed placeholder; the type checker enforces the correct type even for sorry'd terms
- `#print axioms TheoremName` is used at build time (in source files) to audit axiom dependencies — `sorryAx` is expected; anything else is a red flag
- `-- SORRY STATUS: Known theorem, not yet formalized` / `-- DIFFICULTY:` / `-- STRATEGY:` / `-- REFERENCE:` is the mandated sorry documentation format
- Session-end scripts (`make end`, `scripts/end-session.sh`) run `sorry-scan.sh` to recount sorry status and update `.sorry-db`
- `scripts/detect-vacuous.py` detects sorry'd theorems with vacuously true statements (audit finding: `spectral_theorem` had `∃! E, True`)

## Cross-Cutting Concerns

**Namespace:** All definitions live in `namespace PhysProof` ... `end PhysProof`; every file opens and closes this namespace.

**`noncomputable section`:** Analysis files universally use `noncomputable section` at the top because they depend on `Classical.choice`. ItFromBit files must NOT use `noncomputable` — computability is a design invariant.

**Mathlib-first policy:** Before any definition, Mathlib is searched. The project uses `import Mathlib` (nuclear import) in several files; narrower imports are preferred where possible.

**Dashboard metadata:** Every `.lean` file begins with a `@dashboard` block (inside `/- ... -/`) containing `id:`, `label:`, `phase:`, `difficulty:`, `blocks:`, `blockedBy:` fields. This is parsed by `scripts/push-dashboard.sh` to populate the live dashboard graph.

**Sorry database:** `.sorry-db` (JSON) tracks every sorry with status (`open`/`done`/`ready`/`blocked`/`stuck`), difficulty, and phase. Managed by `scripts/sorry-scan.sh` and `scripts/update-sorry.py`.

---

*Architecture analysis: 2026-03-17*
