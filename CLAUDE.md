# PhysProof: Building a Physics-First Lean4 Proof System

## Project Identity

You are building **PhysProof**, a Lean4 library that formalizes physics from first principles with the ultimate goal of formally stating (and providing scaffolding to attack) the Yang-Mills existence and mass gap problem. This is a real, long-term open-source research project. Every line of code must typecheck. Every definition must be mathematically correct. Every `sorry` must be intentional and documented.

## Core Principles

1. **Everything must typecheck.** Run `lake build <Target>` or `lean path/to/File.lean` for fast iteration after every meaningful change, followed by a full project `lake build` when done. A file that doesn't compile is worthless. If you can't make something typecheck, leave a `sorry` with a `-- TODO:` comment explaining exactly what's needed.

2. **Mathlib-first.** Before defining anything, search Mathlib for existing definitions. Use `exact?`, `apply?`, and actively use your file search tools (e.g., `grep_search`) in `.lake/packages/mathlib/`, or run `Mathlib/Tactic/Find.lean`. Never redefine something Mathlib already has. When extending Mathlib types, use the same naming conventions and code style.

3. **Physics drives architecture.** We build top-down from the Yang-Mills mass gap statement, filling in dependencies as needed. Every module exists because something above it needs it. Do not introduce new cross-module imports without consulting the **Build Order** section below to avoid cyclical or cross-track pollution.

4. **Typed `sorry` is a feature.** A `sorry` with the correct type signature is scientifically valuable — it tells the type checker (and the world) the exact shape of what's missing. Document every `sorry` using the exact template in the **Sorry Documentation** section.

5. **Test with `#check` and `example`.** After every definition, write `#check` statements and small `example` proofs to verify the types make sense, and **read the compiler output** to confirm Lean's inferred types match your physics expectations. After every theorem, try to instantiate it on a concrete case.

## Environment Setup

### lakefile.toml

Current config: Mathlib v4.29.0-rc6, `autoImplicit = false`, `relaxedAutoImplicit = false`.

```bash
lake update
lake exe cache get   # download Mathlib oleans (critical — compiling from source takes hours)
lake build           # verify everything links
```

### Workflow Commands

```bash
# Build everything
lake build

# Build a single file (fast iteration)
lake build PhysProof.Analysis.UnboundedOperator.Basic

# Check a single file without building dependencies
lake env lean PhysProof/Analysis/UnboundedOperator/Basic.lean

# Search Mathlib for a lemma
lake env lean --run Mathlib/Tactic/Find.lean  # or use LeanSearch web tool

# Run all tests
lake build PhysProof.Test

# Deploy dashboard to physproof.thisness.us (requires 1Password auth)
make deploy

# Start a parallel session (orchestrator + sub-agents)
make parallel              # default: up to 12 agents
make parallel AGENTS=6     # specify agent count
```

### Dashboard

Live at **https://physproof.thisness.us/** — 2 views: graph (`/`), live feed (`/live`).
Graph shows 55 nodes across 5 phases (35 existing files + 14 planned). Clicking a node shows its sorry details inline (no separate table view). Critical path edges render in blue. Nodes with `status:"planned"` render with dashed borders.

- **Code**: `dashboard/src/index.js` (single Cloudflare Worker, all views inline)
- **Deploy**: `make deploy` — uses Cloudflare API via 1Password (NOT `wrangler deploy`)
- **Session end**: ALWAYS run `make end` (or `bash scripts/end-session.sh "msg"`) at end of every session. This is the SINGLE entry point that updates everything: sorry scan (`sorry-scan.sh`, `next-target.py`, `update-sorry.py`) → bridge `.claude/sessions/` (`bridge-journals.py`) → JOURNAL/ → git commit/push → dashboard sync (`push-dashboard.sh`, `deploy-dashboard.sh`) → SourceHut sync. The `/session-end` skill alone only updates `.claude/sessions/` — it does NOT sync the dashboard.
- **Data sync**: `push-dashboard.sh` syncs sorry-db (graph nodes) + session journals (journal list) + build status (status bar). Auto-bridges `.claude/sessions/` → `JOURNAL/` for missing entries using `bridge-journals.py`. Post-commit hook runs this in background. `emit.sh` pushes live events during sessions.
- **Diagnostics tools**: Use `lean-oracle.sh` for rich build feedback on specific modules (e.g. `make check F=Analysis.UnboundedOperator.Basic`).
- **Sorry scanner**: `scripts/sorry-scan.sh` groups sorrys by parent declaration (not raw tokens). `update-sorry.py` allows command-line manipulation (via `make sorry-list`/`sorry-ready`).
- **Session journals**: `push-dashboard.sh` bulk-POSTs all `JOURNAL/session-*.md` with full markdown. Proved count extracted from `## Sorry status changes` section. Sessions in `.claude/sessions/` are auto-bridged to `JOURNAL/` format.
- **Hypothesis annotations**: `make session` fetches annotations tagged `phys` from Hypothesis (hypothes.is) via `scripts/fetch-hypothesis.py` and includes them in the session briefing under `## Hypothesis annotations`. After ingestion, annotations are retagged `phys-ingested`. During the session, emit `insight` events prefixed with `[hypothesis]` when an annotation informs your work. Include a `## Hypothesis annotations` section in the session journal documenting which annotations were used and how. Raw annotation data is saved to `.hypothesis-inbox.json` for programmatic access.

## Directory Structure

```
PhysProof/
├── lakefile.toml
├── lean-toolchain
├── PhysProof.lean                              # Root import file
├── Makefile                                    # make build/session/end/deploy/scan/targets
├── scripts/                                    # Session tooling, sorry scanner, dashboard sync
├── JOURNAL/                                    # Session logs, activity.log
├── dashboard/                                  # Cloudflare Worker dashboard backend
├── dashboard-v2/                               # New front-end dashboard
│
├── PhysProof/
│   ├── Foundations/
│   │   ├── Units.lean                          # Dimensional analysis type system
│   │   ├── PhysicalConstants.lean              # ℏ, c, G as typed quantities
│   │   ├── Convention.lean                     # Metric signature, index conventions
│   │   └── ItFromBit/
│   │       ├── Brainfuck.lean                  # BF syntax, semantics, parser
│   │       ├── Interpreter.lean                # Fuel-bounded BF interpreter
│   │       ├── GapDetector.lean                # BF programs for spectral gap detection
│   │       ├── TuringComplete.lean             # BF Turing completeness (RM simulation)
│   │       ├── GapCorrectness.lean             # BF programs compute hasGap correctly
│   │       └── ItFromBit.lean                  # Wheeler's "It from Bit" capstone
│   │
│   ├── Analysis/
│   │   └── UnboundedOperator/
│   │       ├── Basic.lean                      # Core definitions
│   │       ├── Adjoint.lean                    # Adjoint operator, self-adjointness
│   │       ├── Spectrum.lean                   # Resolvent, spectrum for unbounded ops
│   │       ├── SpectralMeasure.lean            # Projection-valued measures
│   │       ├── SpectralTheorem.lean            # T = ∫ λ dE(λ)
│   │       ├── StonesTheorem.lean              # U(t) = e^{-iHt}
│   │       └── Semigroup.lean                  # C₀-semigroups, Hille-Yosida
│   │   ├── Distribution/
│   │   │   ├── SchwartzSpace.lean              # Schwartz space functions
│   │   │   ├── TemperedDistribution.lean       # Continuous linear functionals on Schwartz space
│   │   │   └── OperatorValuedDistribution.lean # Tempered distributions valued in operators
│   │   ├── FunctionalIntegral/
│   │   │   ├── GaussianMeasure.lean            # Measure theory for infinite-dimensional spaces
│   │   │   └── ReflectionPositivity.lean       # Osterwalder-Schrader reflection positivity
│   │   ├── SpectralGap/
│   │   │   └── CorrelationDecay.lean           # Spectral gap implies exponential decay
│   │   └── SpectralTheory/
│   │       └── PVMBridge.lean                  # Projection-Valued Measures bridge
│   │
│   ├── Geometry/
│   │   └── FiberBundle/
│   │       ├── PrincipalBundle.lean            # Principal G-bundle
│   │       ├── Connection.lean                 # Ehresmann connection
│   │       ├── Curvature.lean                  # Curvature 2-form
│   │       ├── GaugeTransformation.lean        # Gauge group, gauge orbits
│   │       └── AssociatedBundle.lean           # P ×_G F
│   │   └── Riemannian/
│   │       └── HodgeStar.lean                  # Hodge star operator and differential forms
│   │
│   ├── Algebra/
│   │   └── LieGroup/
│   │       ├── MatrixLieGroup.lean             # SU(n), SO(n) as Lie groups
│   │       ├── CompactSimple.lean              # Classification
│   │       └── Representations.lean            # Adjoint rep, fundamental rep
│   │   # PLANNED: HopfAlgebra/ (Connes-Kreimer renormalization)
│   │
│   ├── Physics/
│   │   ├── CondensedMatter/
│   │   │   ├── BandGap.lean                    # Energy bands and gaps in solids
│   │   │   ├── BlochTheory.lean                # Bloch's theorem for periodic potentials
│   │   │   ├── CrystalLattice.lean             # Symmetries of crystal lattices
│   │   │   └── TightBinding.lean               # Tight-binding models
│   │   ├── Classical/
│   │   │   ├── Lagrangian.lean                 # Action, Euler-Lagrange
│   │   │   ├── Hamiltonian.lean                # Legendre transform
│   │   │   ├── Noether.lean                    # Symmetry → conservation
│   │   │   ├── YangMillsClassical.lean         # YM action, field equations
│   │   │   └── Maxwell.lean                    # U(1) gauge theory
│   │   ├── Quantum/
│   │   │   ├── HilbertSpaceQM.lean             # States, observables, Born rule
│   │   │   ├── SchrodingerEquation.lean        # iℏ∂ψ/∂t = Hψ
│   │   │   └── HarmonicOscillator.lean         # Fock space, creation/annihilation
│   │   └── QFT/
│   │       ├── Axioms/
│   │       │   ├── WightmanAxioms.lean         # THE 7 AXIOMS
│   │       │   ├── OsterwalderSchrader.lean    # Euclidean axioms
│   │       │   ├── HaagKastler.lean            # Algebraic QFT
│   │       │   ├── Reconstruction.lean         # OS → Wightman
│   │       │   └── PoincareGroup.lean          # 4D Poincaré group representation
│   │       ├── FreeField/
│   │       │   ├── ScalarField.lean            # Free massive scalar
│   │       │   └── FockSpace.lean              # Bosonic/fermionic Fock space
│   │       ├── Constructive/
│   │       │   ├── ContinuumLimit.lean         # Taking the limit a → 0
│   │       │   ├── LatticeGaugeTheory.lean     # Wilson actions and lattice fields
│   │       │   └── TransferMatrix.lean         # Hamiltonian formulation from lattice
│   │       # PLANNED: Gauge/ (quantized YM, BRST, anomaly cancellation)
│   │       # PLANNED: Renormalization/ (Epstein-Glaser, Connes-Kreimer)
│   │
│   └── Targets/
│       ├── YangMillsMassGap.lean                # THE THEOREM STATEMENT
│       ├── MassGapFromLattice.lean              # Lattice strategy
│       ├── MassGapFromOS.lean                   # Euclidean strategy
│       └── ItFromBitBridge.lean                 # Bridge: BF gap detection ↔ HasMassGap
```

## Build Order (Parallel Tracks)

Phases are organized into three parallel tracks that converge at Phase 3.

```
Track A (Analysis):     1A → 1B → 1C → 1.5 → 1D → 1E ──────────┐
Track B (Geometry):     2A → 2B → 2C ────────────────────────────┤
Track C (Prerequisites): 2.5 (Poincaré) + 2.7 (OVD) ────────────┤
                                                                  ├→ Phase 3 → Phase 4 → Phase 5
```

**Key dependency facts:**
- Phase 4 (free field) does NOT depend on Phase 2 (geometry). The free field uses: one-particle Hilbert space → Fock space → field operators → Wightman. No bundles or connections needed.
- Phase 2 feeds only into Phase 5 (the Yang-Mills theorem statement).
- Tracks A, B, and C can be developed independently and in parallel.

Each phase must `lake build` successfully before starting the next phase in its track.

### Phase 0: Project Skeleton

**Goal:** Every file exists with correct imports, every definition is `sorry`'d, the full project typechecks as a skeleton.

**Instructions:**
1. Create every file in the directory structure above
2. Each file should have its correct `import` statements
3. Every definition should have the correct type signature but `sorry` body
4. Every theorem should have the correct statement but `sorry` proof
5. Run `lake build` — the entire skeleton must compile

This is the most important phase. Getting the type signatures right *is* the scientific contribution. The `sorry`s are precisely typed holes.

**Verification:** `lake build` succeeds with zero errors (warnings about `sorry` are expected and correct).

### Phase 1A: Unbounded Operators (Critical Path)

**Goal:** A working unbounded operator library that Mathlib doesn't have.

**File:** `PhysProof/Analysis/UnboundedOperator/Basic.lean`

```lean
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Projection
import Mathlib.Topology.Algebra.Module.Basic

namespace PhysProof

/-- An unbounded linear operator on a Hilbert space.

An unbounded operator T on a Hilbert space H consists of:
- A dense subspace D(T) ⊆ H (the domain)
- A linear map T : D(T) → H

Unlike bounded (continuous) operators, T is not defined on all of H
and is not required to be continuous. Examples from physics:
- Position operator: (x̂ψ)(x) = xψ(x), domain = {ψ ∈ L² | xψ ∈ L²}
- Momentum operator: (p̂ψ)(x) = -iℏψ'(x), domain = {ψ ∈ L² | ψ' ∈ L²}
- Hamiltonians: H = -Δ + V, domain depends on V -/
structure UnboundedOperator (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  domain : Submodule ℂ H
  domain_dense : Dense (domain : Set H)
  toFun : domain →ₗ[ℂ] H

-- Continue with: graph, closed operators, closable operators, core...
```

**Build out in this order:**
1. `UnboundedOperator` structure with `toFun` as a linear map on the domain
2. Graph of an operator, closed operators, closable operators
3. Core of an operator (a dense subspace of the domain such that the closure of T restricted to the core equals T)
4. Sum and composition rules (domain issues!)
5. `#check` and `example` tests for each definition

**Verification:**
```lean
-- These must typecheck:
#check UnboundedOperator
#check UnboundedOperator.IsClosed
#check UnboundedOperator.graph

-- This must work for a concrete example:
example : UnboundedOperator (EuclideanSpace ℝ (Fin 2)) := sorry -- finite-dim trivial case
```

### Phase 1B: Adjoint and Self-Adjointness

**File:** `PhysProof/Analysis/UnboundedOperator/Adjoint.lean`

**Key definitions to implement (in order):**

1. **Adjoint domain:** `D(T*) = {y ∈ H | x ↦ ⟨y, Tx⟩ extends to a bounded functional on H}`
2. **Adjoint operator:** `T*y = z` where `⟨z, x⟩ = ⟨y, Tx⟩` for all `x ∈ D(T)` (via Riesz representation)
3. **Symmetric:** `T ⊆ T*` (i.e., `D(T) ⊆ D(T*)` and `T*|_{D(T)} = T`)
4. **Self-adjoint:** `T = T*` (including equality of domains — this is the hard one)
5. **Essentially self-adjoint:** the closure of T is self-adjoint

**Critical subtlety:** Symmetric ≠ self-adjoint for unbounded operators! This is the #1 source of errors in physics. The distinction matters for:
- Whether the spectral theorem applies (needs self-adjoint, not just symmetric)
- Whether the operator generates a unitary group (Stone's theorem needs self-adjoint)
- Whether boundary conditions are physical (self-adjoint extensions)

**Theorems to prove:**
```lean
-- Self-adjoint implies symmetric (easy direction)
theorem IsSelfAdjoint.isSymmetric : T.IsSelfAdjoint → T.IsSymmetric

-- Self-adjoint implies closed
theorem IsSelfAdjoint.isClosed : T.IsSelfAdjoint → T.IsClosed

-- Hellinger-Toeplitz: everywhere-defined symmetric operator is bounded
theorem hellinger_toeplitz (T : H →ₗ[ℂ] H) (hsym : ∀ x y, ⟪T x, y⟫ = ⟪x, T y⟫) :
    Continuous T
```

### Phase 1C: Spectrum and Resolvent

**File:** `PhysProof/Analysis/UnboundedOperator/Spectrum.lean`

1. **Resolvent set:** `ρ(T) = {λ ∈ ℂ | (T - λI) : D(T) → H is bijective with bounded inverse}`
2. **Resolvent operator:** `R(λ, T) = (T - λI)⁻¹ : H → D(T)` for `λ ∈ ρ(T)`
3. **Spectrum:** `σ(T) = ℂ \ ρ(T)`
4. Decomposition: point spectrum, continuous spectrum, residual spectrum
5. **For self-adjoint operators:** spectrum is real, residual spectrum is empty

**Key theorems:**
```lean
-- Spectrum of a self-adjoint operator is real
theorem spectrum_real (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    T.spectrum ⊆ {z : ℂ | z.im = 0}

-- Resolvent identity
theorem resolvent_identity (λ μ : ℂ) (hλ : λ ∈ T.resolventSet) (hμ : μ ∈ T.resolventSet) :
    T.resolvent λ - T.resolvent μ = (μ - λ) • (T.resolvent λ).comp (T.resolvent μ)
```

### Phase 1.5: Bounded Spectral Theorem / PVM Bridge

**Goal:** Build the bridge between Mathlib's CFC (Continuous Functional Calculus) for C*-algebras and the projection-valued measures needed for the unbounded spectral theorem.

**Why this phase exists:** The original plan assumed Mathlib had the bounded self-adjoint spectral theorem. It does NOT. What exists:
- Continuous Functional Calculus (CFC) for C*-algebras
- Finite-dimensional spectral theorem
- PR #36520 (compact self-adjoint spectral theorem) — opened March 2026

What we need to build / resolve `sorry`s for:
1. **Projection-valued measures (PVMs)** — σ-additive multiplicative maps from Borel sets to orthogonal projections
2. **Bounded self-adjoint spectral theorem** — from CFC, or build PVMs directly
3. **Borel functional calculus** for bounded operators (extends CFC from continuous to Borel functions)

**Estimated:** 500–1500 lines.

**Strategy:** Build PVMs directly, then show CFC-compatible bounded operators admit a PVM. This becomes the base case for Phase 1D's unbounded spectral theorem via the bounded transform.

### Phase 1D: Spectral Measures and the Spectral Theorem

**Files:** `SpectralMeasure.lean`, `SpectralTheorem.lean`

**Depends on:** Phase 1.5 (PVM infrastructure).

This is the hardest single piece of Phase 1. The spectral theorem for unbounded self-adjoint operators is a ~1000-line proof in textbooks.

**Strategy:** Use the bounded transform. Every self-adjoint operator T has a bounded transform `B = T(I + T²)^{-1/2}` which is a bounded self-adjoint operator with `‖B‖ ≤ 1`. Apply Mathlib's existing spectral theory for bounded self-adjoint operators, then lift back.

**Definitions needed:**
1. `ProjectionValuedMeasure H` — a σ-additive, multiplicative map from Borel sets of ℝ to orthogonal projections on H
2. `SpectralMeasure T` — the PVM associated to a self-adjoint T
3. Integration with respect to a PVM: `∫ f dE` as a (possibly unbounded) operator
4. **The theorem:** For every self-adjoint T, there exists a unique PVM E such that `⟨Tx, y⟩ = ∫ λ d⟨E(λ)x, y⟩` for all x ∈ D(T), y ∈ H

**The mass gap in spectral language:**
```lean
/-- The mass gap of a self-adjoint operator (the Hamiltonian) -/
noncomputable def massGap (H_op : UnboundedOperator H) (hsa : H_op.IsSelfAdjoint)
    (E : SpectralMeasure H_op hsa) : ℝ≥0∞ :=
  ⨅ (λ : ℝ) (_ : 0 < λ) (_ : E.proj (Set.Icc 0 λ) ≠ E.proj {0}), (λ : ℝ≥0∞)

/-- A Hamiltonian has a mass gap Δ > 0 -/
def HasMassGap (H_op : UnboundedOperator H) (hsa : H_op.IsSelfAdjoint)
    (E : SpectralMeasure H_op hsa) (Δ : ℝ) : Prop :=
  0 < Δ ∧ E.proj (Set.Ioo 0 Δ) = 0 ∧ E.proj (Set.Ici Δ) ≠ 0
```

### Phase 1E: Stone's Theorem

**File:** `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean`

**Statement:**
```lean
/-- Stone's theorem (both directions) -/
theorem stones_theorem (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] :
    -- There is a bijection between:
    -- (1) Self-adjoint operators on H (possibly unbounded)
    -- (2) Strongly continuous one-parameter unitary groups on H
    -- given by A ↦ (t ↦ e^{itA}) with inverse U ↦ (its generator)
    sorry
```

**Proof strategy:**
- Forward: use spectral theorem to define `e^{itA} = ∫ e^{itλ} dE(λ)`
- Reverse: define the generator as `Ax = lim_{t→0} (U(t)x - x)/(it)` on the domain where this limit exists
- Prove the generator is self-adjoint (hardest part)

### Phase 2A: Principal Bundles

**File:** `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean`

**Check Mathlib first!** Mathlib has `FiberBundle`, `VectorBundle`, `SmoothFiberBundle`. We need to extend to principal G-bundles with a free transitive G-action on fibers.

```lean
import Mathlib.Geometry.Manifold.Instances.Real
import Mathlib.Topology.FiberBundle.Basic

/-- A principal G-bundle. We define this as a fiber bundle where:
    - The fiber is G itself
    - There is a free right G-action on the total space
    - The action preserves fibers and is transitive on them -/
class PrincipalBundle (G : Type*) [TopologicalGroup G]
    (P : Type*) (M : Type*) [TopologicalSpace P] [TopologicalSpace M]
    extends FiberBundle G P where
  /-- Right G-action on total space -/
  smul_right : P → G → P
  /-- Action is continuous -/
  smul_right_continuous : Continuous (fun pg : P × G => smul_right pg.1 pg.2)
  /-- Action is free -/
  smul_right_free : ∀ p : P, ∀ g : G, smul_right p g = p → g = 1
  /-- Action preserves fibers -/
  smul_right_proj : ∀ p : P, ∀ g : G, proj (smul_right p g) = proj p
  /-- Action is fiber-transitive -/
  smul_right_transitive : ∀ p q : P, proj p = proj q → ∃ g : G, smul_right p g = q
```

### Phase 2B: Connections and Curvature

**Files:** `Connection.lean`, `Curvature.lean`

A connection on a principal bundle P → M with structure group G is a Lie-algebra-valued 1-form ω on P satisfying equivariance and reproduction of fundamental vector fields.

**Lean4 challenge:** We need Lie-algebra-valued differential forms. This requires:
- The Lie algebra 𝔤 of G (Mathlib has `LieAlgebra` abstractly)
- Smooth sections of T*P ⊗ 𝔤
- The adjoint action Ad : G → Aut(𝔤)

```lean
/-- Connection 1-form on a principal bundle -/
structure ConnectionForm (G : Type*) [LieGroup G]
    {P M : Type*} [SmoothManifold P] [SmoothManifold M]
    (PB : PrincipalBundle G P M) where
  /-- The 1-form ω : TP → 𝔤 -/
  form : SmoothSection (cotangentBundle P ⊗ trivialBundle P (LieAlgebra G))
  /-- Reproduces fundamental vector fields: ω(X_ξ) = ξ for ξ ∈ 𝔤 -/
  reproduces : ∀ (ξ : LieAlgebra G) (p : P),
    form.apply p (fundamentalVectorField PB ξ p) = ξ
  /-- G-equivariance: R_g* ω = Ad(g⁻¹) ∘ ω -/
  equivariant : ∀ (g : G) (p : P) (v : TangentSpace P p),
    form.apply (PB.smul_right p g) (dR g v) = Ad g⁻¹ (form.apply p v)
```

### Phase 2C: Yang-Mills Action

**File:** `PhysProof/Physics/Classical/YangMillsClassical.lean`

```lean
/-- The Yang-Mills action for a connection A on a principal G-bundle over M -/
noncomputable def yangMillsAction
    {G : Type*} [CompactLieGroup G] [SimpleGroup G]
    {M : Type*} [RiemannianManifold M] [Oriented M] [CompactSpace M]
    (PB : PrincipalBundle G P M)
    (A : ConnectionForm G PB) : ℝ :=
  -- S[A] = (1/4g²) ∫_M ‖F_A‖² dvol
  -- where F_A = dA + A ∧ A is the curvature
  -- and ‖F_A‖² = -Tr(F_A ∧ ⋆F_A) using the Killing form
  sorry

/-- The Yang-Mills equations: δ_A F_A = 0 (the Euler-Lagrange equations) -/
def isYangMillsConnection
    {G : Type*} [CompactLieGroup G]
    (PB : PrincipalBundle G P M)
    (A : ConnectionForm G PB) : Prop :=
  -- d_A ⋆F_A = 0  (Yang-Mills equation)
  -- d_A F_A = 0    (Bianchi identity — automatic)
  sorry

/-- The Bianchi identity: d_A F_A = 0 (always true, not an equation of motion) -/
theorem bianchi_identity (A : ConnectionForm G PB) :
    covariantExteriorDerivative A (curvature A) = 0 := by
  sorry -- Follows from d² = 0 and Jacobi identity
```

### Phase 2.5: Poincaré Group (Track C)

**Goal:** Build the Poincaré group with proper semidirect product structure.

**Why this phase exists:** `PoincareGroup` was defined as a direct product `RestrictedLorentzGroup × MinkowskiSpace`, but the Poincaré group is a SEMIDIRECT product ℝ⁴ ⋊ SO⁺(1,3). The group law is (a,Λ)·(b,Λ') = (a + Λb, ΛΛ'). PhysLean has the Lorentz group but NOT the Poincaré group or its representations.

**What to build / resolve `sorry`s for:**
1. SL(2,ℂ) as the universal cover of SO⁺(1,3)
2. Semidirect product structure with ℝ⁴ (NOT direct product)
3. Unitary representation theory on Hilbert spaces (for Wightman axiom W2)

**Depends on:** Mathlib's `LieGroup`, `SemidirectProduct` types.

### Phase 2.7: Operator-Valued Distributions (Track C)

**Goal:** Build the type of operator-valued tempered distributions required for Wightman axiom W4.

**Why this phase exists:** The Wightman axioms require fields as operator-valued tempered distributions. Currently `WightmanAxioms.lean` uses `SchwartzSpace4 → (H →L[ℂ] H)` (bounded operators), but physical field operators are UNBOUNDED. No phase previously addressed building the OVD type.

**What to build / resolve `sorry`s for:**
1. `OperatorValuedDistribution H` — a continuous linear map from `SchwartzSpace4` to unbounded operators on H
2. Domain axioms — all field operators share a common dense invariant domain
3. Compatibility with Poincaré covariance

**Depends on:** Phase 1A-1B (unbounded operators), Mathlib's `SchwartzMap` and tempered distributions.

### Phase 3: Wightman Axioms

**File:** `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`

**Depends on:** All three tracks converge here. Track A (spectral theory) for energy-momentum, Track B (geometry) for classical limit, Track C (Poincaré + OVD) for axioms W2, W4.

This is where everything converges. The Wightman axioms are the formal definition of a quantum field theory. Every upstream module exists to make these axioms expressible.

**Implementation order within this file:**
1. Define `MinkowskiSpace` (ℝ⁴ with metric signature (-,+,+,+))
2. Define `LorentzGroup` and `PoincareGroup` (use Phase 2.5's semidirect product)
3. Define `OperatorValuedDistribution` (use Phase 2.7's infrastructure)
4. Define `WightmanTheory` structure with all 7 axioms
5. Define `WightmanTheory.hasMassGap`
6. Define `WightmanTheory.isNontrivial`
7. Write the Yang-Mills mass gap theorem statement

### Phase 4: Free Field Theory (First Nontrivial Verification)

**Goal:** Construct the free massive scalar field and prove it satisfies the Wightman axioms. This is the first complete proof target — a real theorem, not a `sorry`.

**Depends on:** Track A (spectral theory, Stone's theorem) and Phase 3 (Wightman axioms). Does NOT depend on Track B (geometry) at all. The free field goes: one-particle Hilbert space → Fock space → field operators → Wightman verification. No bundles or connections needed.

**Files:** `ScalarField.lean`, `FockSpace.lean`

#### Phase 4A: Fock Space + Creation/Annihilation

Build the symmetric (bosonic) Fock space over a one-particle Hilbert space h:
- `BoseFockSpace h = ⊕_{n=0}^∞ h^{⊗_s n}`
- Creation operator `a†(f)` and annihilation operator `a(f)`
- CCR: `[a(f), a†(g)] = ⟨f, g⟩`
- Vacuum vector and vacuum norm

#### Phase 4B: Free Hamiltonian Self-Adjointness

- Define `H = ∫ ω_p a†(p) a(p) d³p/(2π)³` (second quantization of the one-particle energy)
- Prove H is self-adjoint on a natural domain
- This requires Phase 1B (self-adjointness) and Phase 1E (Stone's theorem for dynamics)

#### Phase 4C: Spectrum of Free Hamiltonian (Mass Gap = m)

- Prove `σ(H) = {0} ∪ [m, ∞)` where m is the particle mass
- Vacuum has eigenvalue 0, single-particle states have energy ≥ m, n-particle states ≥ nm
- The mass gap is exactly m

#### Phase 4D: Full Wightman Axiom Verification

- Construct the free scalar field as a `WightmanTheory`
- Verify all 7 axioms (W0-W7) for the free field
- **This would be the FIRST complete Wightman axiom verification in any proof assistant**

```lean
/-- The free massive scalar field of mass m > 0 on Minkowski space -/
noncomputable def freeScalarField (m : ℝ) (hm : 0 < m) :
    WightmanTheory Unit := where
  H := SymmetricFockSpace (L2 (massShellMeasure m))
  -- ... construct everything ...

/-- The free scalar field satisfies the Wightman axioms -/
theorem freeScalarField_isWightman (m : ℝ) (hm : 0 < m) :
    IsWightmanTheory (freeScalarField m hm) := by
  sorry -- Substantial but known proof

/-- The free scalar field has mass gap equal to m -/
theorem freeScalarField_massGap (m : ℝ) (hm : 0 < m) :
    (freeScalarField m hm).hasMassGap m := by
  sorry -- The spectrum of the free Hamiltonian is {0} ∪ [m, ∞)
```

### Phase 5: The Theorem Statement

**File:** `PhysProof/Targets/YangMillsMassGap.lean`

```lean
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Algebra.LieGroup.CompactSimple

/-- **Yang-Mills Existence and Mass Gap (Clay Millennium Problem)**

For any compact simple gauge group G, there exists a non-trivial
quantum Yang-Mills theory on ℝ⁴ satisfying the Wightman axioms
(or equivalently, the Osterwalder-Schrader axioms) whose classical
limit is the Yang-Mills Lagrangian, and whose Hamiltonian has a
mass gap Δ > 0: the spectrum of H is {0} ∪ [Δ, ∞).

Status: OPEN
Partial results formalized:
  - [TODO] Mass gap on finite lattice
  - [TODO] 2D Yang-Mills (exact solution exists)
  - [TODO] Asymptotic freedom (perturbative)
-/
theorem yang_mills_existence_and_mass_gap
    (G : Type*) [CompactSimpleLieGroup G] :
    ∃ (QFT : WightmanTheory (yangMillsFieldContent G)),
      QFT.isNontrivial ∧
      (∃ Δ : ℝ, QFT.hasMassGap Δ) ∧
      QFT.hasClassicalLimit (yangMillsAction (G := G)) := by
  sorry -- Millennium Prize Problem
```

## Coding Standards

### Naming Conventions (Follow Mathlib)

```
-- Types and structures: CamelCase
structure UnboundedOperator
class CompactSimpleLieGroup

-- Definitions and lemmas: camelCase with dots
def UnboundedOperator.spectrum
theorem UnboundedOperator.spectrum_real

-- Hypotheses: h-prefix
(hsa : T.IsSelfAdjoint)
(hm : 0 < m)
(hclosed : T.IsClosed)

-- Universe-polymorphic where possible
variable {H : Type*}
```

### Documentation Standards

Every public definition needs a docstring:

```lean
/-- The spectral gap (mass gap) of a self-adjoint operator T.

Given a self-adjoint operator T with spectral measure E, the spectral gap
is the infimum of the positive spectrum:
  Δ = inf {λ > 0 : λ ∈ σ(T)}

In quantum field theory, if T is the Hamiltonian, this is the mass gap:
the energy difference between the vacuum and the lowest excited state.

## Physics context
- Δ > 0 means the theory has massive particles (mass ≥ Δ)
- Δ = 0 means the theory has massless excitations (like photons in QED)
- The Yang-Mills mass gap problem asks to prove Δ > 0 for pure gauge theory

## Mathematical properties
- For bounded self-adjoint operators, the gap can be computed from the spectrum
- For unbounded operators, we use the spectral measure to define it
- The gap is always non-negative: Δ ≥ 0 -/
noncomputable def spectralGap ...
```

### Sorry Documentation

Every `sorry` must have a comment:

```lean
theorem stones_theorem ... := by
  sorry
  -- SORRY STATUS: Known theorem, not yet formalized
  -- DIFFICULTY: Hard (estimated 500-800 lines)
  -- STRATEGY: Use spectral theorem + Bochner integral for forward direction,
  --           strong derivative + graph closure for reverse direction
  -- REFERENCE: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I, Thm VIII.7
  -- DEPENDENCIES: SpectralTheorem.lean must be complete first
  -- ESTIMATED EFFORT: 2-4 weeks for experienced Lean4 developer
```

### Testing Pattern

For every file `Foo.lean`, create `Test/FooTest.lean`:

```lean
import PhysProof.Analysis.UnboundedOperator.Basic

-- Type checking tests
#check UnboundedOperator
#check UnboundedOperator.IsClosed
#check @UnboundedOperator.graph

-- Concrete instantiation tests
example : ∃ T : UnboundedOperator (EuclideanSpace ℂ (Fin 2)),
    T.IsSelfAdjoint := by
  sorry -- should be provable: every bounded self-adjoint is unbounded self-adjoint

-- Sanity checks
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    T.IsSymmetric := by
  exact hsa.isSymmetric

-- Physics sanity: the zero operator has no mass gap
example : ¬ HasMassGap (zeroOperator H) (zeroOperator_selfAdjoint) 1 := by
  sorry -- spectrum of 0 is {0}, no positive spectrum
```

## Parallel Sessions

PhysProof supports parallel proof sessions where one **orchestrator** Claude Code instance spawns multiple **sub-agents**, each working on independent proof targets in isolated git worktrees. This multiplies proof throughput without any of the concurrency hazards of running separate sessions.

### Architecture

```
┌─ Orchestrator (Session NNN) ─────────────────────────────────┐
│  1. make parallel                                            │
│  2. Read .session-briefing.md → agent assignments            │
│  3. Spawn N Agent(isolation:"worktree") in parallel          │
│  4. Collect results                                          │
│  5. Merge worktree branches into main                        │
│  6. lake build (verify merged result)                        │
│  7. update-sorry.py for each proved sorry                    │
│  8. Write single JOURNAL/session-NNN.md                      │
│  9. make end                                                 │
└──────┬──────┬──────┬──────┬──────┬───────────────────────────┘
       │      │      │      │      │
       ▼      ▼      ▼      ▼      ▼
     Agent  Agent  Agent  Agent  Agent
     wt/a   wt/b   wt/c   wt/d   wt/e
     File1  File2  File3  File4  File5
```

**Why this is safe:** One session number, one journal, one `make end`, one `.sorry-db` update. Sub-agents are partitioned by file — no two agents touch the same `.lean` file — so merges are always conflict-free.

### How to run a parallel session

1. **Start:** `make parallel` (or `make parallel AGENTS=6`)
   - Requires a clean build (no compilation errors)
   - Scans `.sorry-db`, partitions ready targets by file
   - Generates `.session-briefing.md` with per-agent assignments

2. **Orchestrator reads `.session-briefing.md`** and spawns sub-agents

3. **Each sub-agent** receives a prompt containing:
   - Its assigned file and sorry targets
   - Instructions to run `bash scripts/setup-worktree.sh` first
   - Instructions to build, emit events, and report results

4. **Sub-agent setup** (`scripts/setup-worktree.sh`):
   - Copies `.lake/` via btrfs reflink (near-instant, ~0 disk cost)
   - Copies `.env` so `emit.sh` works from worktrees
   - Copies `.sorry-db` for reference

5. **Sub-agents emit events directly** using `./scripts/emit.sh` — these go to the live dashboard so observers see all agents working in real-time

6. **Orchestrator collects results**, merges worktree branches, runs `lake build` to verify, updates `.sorry-db`, writes one journal, runs `make end`

### Sub-agent prompt template

When spawning sub-agents, use `Agent(isolation: "worktree")` with this prompt structure:

```
You are a PhysProof proof worker in an isolated git worktree.

SETUP (run first):
  bash scripts/setup-worktree.sh

YOUR FILE: PhysProof/Path/To/File.lean
YOUR MODULE: PhysProof.Path.To.File
YOUR TARGETS:
  - target_name (line N, difficulty)

WORKFLOW:
1. Read the file and understand the context around each sorry
2. Read CLAUDE.md for project conventions
3. For each target:
   - Study the type signature
   - Search .lake/packages/mathlib/ for relevant lemmas
   - Write the proof replacing the sorry
   - Build: lake build PhysProof.Path.To.File
   - Iterate until it compiles
4. Emit events: ./scripts/emit.sh <type> <target> <message>
5. Commit your changes in the worktree:
   git add PhysProof/Path/To/File.lean
   git commit -m "agent: Module.Name — summary of what was proved"
6. Report what you proved and what you couldn't
```

### Parallel session journal format

The single journal entry should include:

```markdown
# Session NNN — YYYY-MM-DD (Parallel: M agents)

## Goal
Parallel proof session targeting N sorrys across M files

## What we proved
### Agent 1: File.lean
- `target_a` — N lines, approach summary
- `target_b` — stuck: specific blocker

### Agent 2: OtherFile.lean
...

## What we advanced but didn't complete
...

[rest of standard template sections]

## Sorry status changes
- `target_a`: open → **done** (Agent 1)
- `target_b`: open → stuck (Agent 1)
...
```

### Key files

- `scripts/start-parallel-session.sh` — prepares parallel session briefing
- `scripts/assign-targets.py` — partitions targets by file for agents
- `scripts/setup-worktree.sh` — called by sub-agents to set up their worktree
- `scripts/emit.sh` — works from worktrees (sub-agents emit directly)

### Constraints

- **Clean build required.** Parallel sessions won't start if there are build errors.
- **File-disjoint.** Each agent owns an entire `.lean` file. No two agents share a file.
- **One session, one journal.** The orchestrator writes a single journal compiling all agent results.
- **Orchestrator runs `make end`.** Sub-agents never run `make end` or `git push`. Sub-agents MUST `git add` and `git commit` their changed `.lean` files in the worktree before finishing — this is how the orchestrator merges their work. Commit message: `"agent: <module> — <summary>"`.
- **Emit from everywhere.** Sub-agents emit events via `emit.sh` — the dashboard shows all agents' work interleaved by timestamp.

## Known Gotchas

### Lean4/Mathlib Specific

1. **Universe issues:** Physics uses ℝ and ℂ which live in `Type`. Mathlib's category theory uses universe-polymorphic types. You'll hit `universe mismatch` errors when connecting physics to categorical structures. Solution: use `ULift` or keep physics in `Type` and category theory in `Type u`.

2. **Dependent types and `sorry`:** A `sorry` in a type can cause downstream cascade failures. If `def Foo : Bar := sorry` and something depends on the *value* of `Foo`, not just its type, you'll get mysterious errors. Use `opaque` or `axiom` for definitions whose values matter.

3. **Noncomputable:** Almost everything in analysis is `noncomputable` because it depends on choice (for limits, integrals, etc.). Mark definitions `noncomputable` proactively rather than waiting for errors.

4. **Coercion hell:** Mathlib uses extensive coercions (Submodule → Set, ContinuousLinearMap → LinearMap → Function). When types don't unify, check if a coercion is missing. Use `show` or explicit `↑` to force coercions.

5. **Import order:** Mathlib files have complex import dependencies. If you get "unknown identifier" for something you know exists, you probably need an additional import. Use `import Mathlib` as a nuclear option for debugging, then narrow down.

### Physics-Specific

1. **Physicists' conventions vs. math conventions:** Inner products are linear in the *second* argument in physics (⟨φ|ψ⟩) but linear in the *first* in Mathlib's `inner`. Be consistent — use Mathlib's convention in the code, document the physics convention in comments.

2. **Natural units:** Many physics formulas assume ℏ = c = 1. The codebase should work in general units and specialize to natural units via a typeclass or parameter, not by hardcoding.

3. **Operator domains:** The #1 source of bugs in formal QM. Every time you compose operators, the domain of the composition may be smaller than either domain individually. Track domains explicitly.

4. **Physicist's bra-ket vs. Lean types:** |ψ⟩ is a vector in H. ⟨φ| is a continuous linear functional H → ℂ. ⟨φ|A|ψ⟩ is the inner product ⟨φ, Aψ⟩. Don't try to formalize bra-ket notation directly — work with Mathlib's inner product and dual spaces.


## Session Audit Protocol

Every session MUST begin by reingesting Lean source context and running a mental audit across these six dimensions. This is the **prime directive** — it ensures Continuous Learning and prevents regression.

### Audit Dimensions

**1. Translation Problems** — Does the Lean formalization faithfully capture the physics/math?
- Check type signatures against standard references (Reed & Simon, Streater & Wightman, Kobayashi-Nomizu)
- Verify operator domains are correctly tracked (the #1 source of physics bugs)
- Confirm conditions aren't over-simplified (e.g., symmetric vs self-adjoint, bounded vs unbounded)
- Watch for vacuous theorem statements (e.g., `∃! x, True` has no mathematical content)

**2. Contagious Noncomputables** — Is `noncomputable` spreading where it shouldn't?
- Analysis files: `noncomputable section` is expected (depends on Classical.choice)
- ItFromBit files: MUST remain computable — this is the whole point
- Check if definitions inside `noncomputable section` are accidentally noncomputable when they don't need to be

**3. Axiomatic Traps and Creep** — Are sorry's hiding inconsistencies?
- **Type-level sorry's** (e.g., `def Foo : Type := sorry`) are especially dangerous — they axiomatize existence of types
- **Definition-level sorry's** that are used in other definitions create silent axiom chains
- **Sorry'd MonoidHom/GroupHom** used in group law definitions can make the group law inconsistent
- Always verify: could this sorry'd definition have an inconsistent type signature?
- Append `#print axioms MainTheorem` — `sorryAx` is expected, anything else is a red flag

**4. Simp Attribute Exhaustion** — Is the simplifier healthy?
- Check `@[simp]` lemmas for complex LHS patterns that could cause loops
- Verify no simp lemma has a LHS that matches a subterm of its RHS
- Missing simp lemmas for basic properties (e.g., `graph_zero`, `domain_top`) slow down proofs

**5. Typeclass Resolution Lag** — Are typeclass diamonds causing issues?
- Trace resolution with `set_option trace.Meta.synthInstance true` on slow files
- Watch for `NormedAddCommGroup` + `LieRing` diamond (both provide `AddCommGroup`)
- `import Mathlib` (nuclear import) slows builds — narrow imports where possible
- Explicit instance arguments can bypass slow resolution

**6. Sorry Creep and Leakage** — Are sorry's infecting "proved" results?
- Every sorry'd theorem used as a lemma creates invisible dependency
- `#print axioms` on every milestone theorem — should show only `propext`, `Quot.sound`, `Classical.choice`, `sorryAx`
- Document which sorry's are "legitimate" (open mathematical problems) vs "infrastructure" (should be provable)

### Known Audit Findings (Session 049)

**CRITICAL — Fix priority:**
1. `spectral_theorem` has vacuous uniqueness: `∃! E, True` (SpectralTheorem.lean:88)
2. `stones_theorem` similarly vacuous: `∃ Φ, True` (StonesTheorem.lean:256)
3. `sl2c_to_lorentz` sorry poisons PoincareCover group law (PoincareGroup.lean:185)
4. `YMConfigSpace` is sorry'd TYPE with sorry'd MeasurableSpace instance (MassGapFromOS.lean:91,121)

**HIGH — Track:**
5. `hasClassicalLimit` is too weak — doesn't connect to actual YM equations
6. `yangMillsFieldContent` missing Lie algebra index dimension
7. W6 covariance is `True` placeholder
8. W3 spectral condition only P₀ ≥ 0, not full forward light cone

### Physical Realism Principle

Always keep in mind: **physical realism vs mathematical abstraction**. A definition that typechecks but doesn't match the physics is worse than a sorry with the right type signature. When in doubt:
- Does a physicist reading this definition recognize their theory?
- Would this definition accept non-physical models? (If yes, add conditions.)
- Is the domain handling correct? (Unbounded operator domains are the #1 failure mode.)

### Continuous Learning

The ancillary purpose of PhysProof is to demonstrate **Continuous Learning** — each session should build on prior sessions, avoid repeating mistakes, and expand the frontier of what's been formally verified. The session journal, sorry-db, and this audit protocol are the institutional memory.

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-03-17T15:54:30-06:00 -->

## Current Project State

### Build
warning: PhysProof/Targets/MassGapFromOS.lean:191:18: declaration uses `sorry`
warning: PhysProof/Targets/MassGapFromOS.lean:191:18: declaration uses `sorry`
warning: PhysProof/Targets/MassGapFromOS.lean:202:8: declaration uses `sorry`
✔ [8192/8193] Built PhysProof (3.1s)
Build completed successfully (8193 jobs).

### Sorry Stats
- Open: 139
- Done: 139
- Ready: 139
- Blocked: 0
- Stuck: 0

### Recently Proven
- `plv` — session 038
- `plv_char` — session 038
- `plv_close` — session 038
- `plv_open` — session 038
- `bind_map_cons` — session 038
- `plv_prepend` — session 038
- 9 sorrys in MatrixLieGroup.lean — session 013
- `spectrum_eq_union` — session 012
- `resolvent_identity` — session 012
- `spectrum_real (Spectrum.lean)` — session 009
- `residualSpectrum_empty_of_isSelfAdjoint (Spectrum.lean)` — session 009
- `IsSymmetric.norm_shiftByScalar_le (Spectrum.lean)` — session 006

### Sessions Completed
       49 sessions

### Next Priority
1. `gapDetectorUnary_correct` — needs stable API, extended session
2. CompactSimple SU(n) non_abelian/simple — needs stable API
3. Build concrete BoseFockSpace (symmetric tensor algebra) to unblock Phase 4
4. Prove the 6 PVM infrastructure sorrys in BandGap.lean (finite-dim case)
5. Prove `generator.domain_dense` in StonesTheorem (Gårding vectors)
