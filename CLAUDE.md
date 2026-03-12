# PhysProof: Building a Physics-First Lean4 Proof System

## Project Identity

You are building **PhysProof**, a Lean4 library that formalizes physics from first principles with the ultimate goal of formally stating (and providing scaffolding to attack) the Yang-Mills existence and mass gap problem. This is a real, long-term open-source research project. Every line of code must typecheck. Every definition must be mathematically correct. Every `sorry` must be intentional and documented.

## Core Principles

1. **Everything must typecheck.** Run `lake build` after every meaningful change. A file that doesn't compile is worthless. If you can't make something typecheck, leave a `sorry` with a `-- TODO:` comment explaining exactly what's needed.

2. **Mathlib-first.** Before defining anything, search Mathlib for existing definitions. Use `exact?`, `apply?`, `search_proof`, and grep the Mathlib source. Never redefine something Mathlib already has. When extending Mathlib types, use the same naming conventions and code style.

3. **Physics drives architecture.** We build top-down from the Yang-Mills mass gap statement, filling in dependencies as needed. Every module exists because something above it needs it.

4. **Typed `sorry` is a feature.** A `sorry` with the correct type signature is scientifically valuable — it tells the type checker (and the world) the exact shape of what's missing. Document every `sorry` with its mathematical name, difficulty estimate, and known proof strategy.

5. **Test with `#check` and `example`.** After every definition, write `#check` statements and small `example` proofs to verify the types make sense. After every theorem, try to instantiate it on a concrete case (e.g., prove something about ℝ² before proving it for general manifolds).

## Environment Setup

### Initial Setup (run once)

```bash
# Install Lean4 via elan
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh
source ~/.profile

# Create the project
lake new PhysProof math
cd PhysProof

# The lakefile.toml should depend on Mathlib and PhysLean
```

### lakefile.toml

```toml
[package]
name = "PhysProof"
version = "0.1.0"
leanOptions = [
  { name = "autoImplicit", value = "false" }
]

[[require]]
name = "mathlib"
git = "https://github.com/leanprover-community/mathlib4"
rev = "main"

[[require]]
name = "PhysLean"
git = "https://github.com/HEPLean/PhysLean"
rev = "main"
```

After creating `lakefile.toml`:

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
```

### Dashboard

Live at **https://physproof.thisness.us/** — 3 views: graph (`/`), table (`/table`), live feed (`/live`).

- **Code**: `dashboard/src/index.js` (single Cloudflare Worker, all views inline)
- **Deploy**: `make deploy` — uses Cloudflare API via 1Password (NOT `wrangler deploy`)
- **Data sync**: `make end` auto-pushes sorry-db + session data; `scripts/emit.sh` pushes live events
- **Account**: Zone account `0e9177e2217d7e43ef702b28ef906314` (thisness.us), NOT the wrangler OAuth account
- **KV**: `PHYSPROOF` namespace `3997ceb3dec04d4b87bfbaaa20262a23`
- **Do NOT use `npx wrangler deploy`** — it targets the wrong Cloudflare account

## Directory Structure

```
PhysProof/
├── lakefile.toml
├── lean-toolchain
├── PhysProof.lean                              # Root import file
│
├── PhysProof/
│   ├── Foundations/
│   │   ├── Units.lean                          # Dimensional analysis type system
│   │   ├── PhysicalConstants.lean              # ℏ, c, G as typed quantities
│   │   └── Convention.lean                     # Metric signature, index conventions
│   │
│   ├── Analysis/
│   │   ├── UnboundedOperator/
│   │   │   ├── Basic.lean                      # Core definitions
│   │   │   ├── Adjoint.lean                    # Adjoint operator, self-adjointness
│   │   │   ├── Spectrum.lean                   # Resolvent, spectrum for unbounded ops
│   │   │   ├── SpectralMeasure.lean            # Projection-valued measures
│   │   │   ├── SpectralTheorem.lean            # T = ∫ λ dE(λ)
│   │   │   ├── StonesTheorem.lean              # U(t) = e^{-iHt}
│   │   │   └── Semigroup.lean                  # C₀-semigroups, Hille-Yosida
│   │   ├── Distribution/
│   │   │   ├── SchwartzSpace.lean              # Extend Mathlib's Schwartz stub
│   │   │   ├── TemperedDistribution.lean       # S'(ℝⁿ)
│   │   │   └── OperatorValuedDistribution.lean # Maps test functions to operators
│   │   └── FunctionalIntegral/
│   │       ├── GaussianMeasure.lean            # Gaussian measures on Hilbert spaces
│   │       └── ReflectionPositivity.lean       # OS reflection positivity
│   │
│   ├── Geometry/
│   │   ├── FiberBundle/
│   │   │   ├── PrincipalBundle.lean            # Principal G-bundle
│   │   │   ├── Connection.lean                 # Ehresmann connection
│   │   │   ├── Curvature.lean                  # Curvature 2-form
│   │   │   ├── GaugeTransformation.lean        # Gauge group, gauge orbits
│   │   │   └── AssociatedBundle.lean           # P ×_G F
│   │   └── Riemannian/
│   │       ├── Connection.lean                 # Levi-Civita
│   │       ├── Curvature.lean                  # Riemann tensor
│   │       └── HodgeStar.lean                  # Hodge dual
│   │
│   ├── Algebra/
│   │   ├── LieGroup/
│   │   │   ├── MatrixLieGroup.lean             # SU(n), SO(n) as Lie groups
│   │   │   ├── CompactSimple.lean              # Classification
│   │   │   └── Representations.lean            # Adjoint rep, fundamental rep
│   │   └── HopfAlgebra/
│   │       └── ConnesKreimer.lean              # Rooted trees, renormalization
│   │
│   ├── Physics/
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
│   │       │   └── Reconstruction.lean         # OS → Wightman
│   │       ├── FreeField/
│   │       │   ├── ScalarField.lean            # Free massive scalar
│   │       │   └── FockSpace.lean              # Bosonic/fermionic Fock space
│   │       ├── Gauge/
│   │       │   ├── QuantizedYangMills.lean      # Gauge-fixed quantization
│   │       │   ├── BRST.lean                    # BRST cohomology
│   │       │   └── AnomalyCancellation.lean     # Builds on PhysLean
│   │       ├── Renormalization/
│   │       │   ├── EpsteinGlaser.lean           # Causal perturbation theory
│   │       │   └── HopfAlgebraRenorm.lean       # Connes-Kreimer
│   │       └── Constructive/
│   │           ├── LatticeGaugeTheory.lean      # Wilson lattice formulation
│   │           ├── TransferMatrix.lean          # Lattice Hamiltonian
│   │           └── ContinuumLimit.lean          # a → 0 limit
│   │
│   └── Targets/
│       ├── YangMillsMassGap.lean                # THE THEOREM STATEMENT
│       ├── MassGapFromLattice.lean              # Lattice strategy
│       └── MassGapFromOS.lean                   # Euclidean strategy
│
└── Test/
    ├── UnboundedOperatorTest.lean
    ├── SpectrumTest.lean
    ├── PrincipalBundleTest.lean
    └── WightmanTest.lean
```

## Build Order (Dependency-Critical Path)

Build files in this exact order. Each phase must `lake build` successfully before starting the next.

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

### Phase 1D: Spectral Measures and the Spectral Theorem

**Files:** `SpectralMeasure.lean`, `SpectralTheorem.lean`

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

### Phase 3: Wightman Axioms

**File:** `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`

This is where everything converges. The Wightman axioms are the formal definition of a quantum field theory. Every upstream module exists to make these axioms expressible.

**Implementation order within this file:**
1. Define `MinkowskiSpace` (ℝ⁴ with metric signature (-,+,+,+))
2. Define `LorentzGroup` and `PoincareGroup` (use PhysLean's existing defs if possible)
3. Define `OperatorValuedDistribution` (requires Phase 1 + distribution theory)
4. Define `WightmanTheory` structure with all 7 axioms
5. Define `WightmanTheory.hasMassGap`
6. Define `WightmanTheory.isNontrivial`
7. Write the Yang-Mills mass gap theorem statement

### Phase 4: Free Field Theory (First Nontrivial Verification)

**Goal:** Construct the free massive scalar field and prove it satisfies the Wightman axioms. This is the first complete proof target — a real theorem, not a `sorry`.

**File:** `PhysProof/Physics/QFT/FreeField/ScalarField.lean`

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

## How to Work With Claude Code

### Session Pattern

Each Claude Code session should:

1. **State the target file and goal** at the top
2. **Run `lake build` first** to verify the project compiles
3. **Implement one definition or theorem at a time**
4. **Run `lake build PhysProof.Module.File` after each change**
5. **Fix type errors immediately** — don't accumulate them
6. **Commit working states** with descriptive messages

### Typical Prompt

```
Working on PhysProof/Analysis/UnboundedOperator/Adjoint.lean

Current state: Basic.lean compiles with UnboundedOperator defined.
Goal: Define the adjoint of an unbounded operator.

Steps:
1. Define the adjoint domain D(T*)
2. Prove D(T*) is a submodule (needs Riesz representation for existence)
3. Define T* : D(T*) → H using Riesz
4. Prove T* is an UnboundedOperator (need to show D(T*) is dense when T is closable)

Start with step 1. Make it typecheck. Then move to step 2.
```

### When You Get Stuck

If a definition or proof won't typecheck after 3 attempts:

1. **Leave a `sorry`** with a detailed comment
2. **Move to the next definition** that doesn't depend on it
3. **Open an issue** in the repo describing the problem
4. **Check Zulip** (leanprover.zulipchat.com) — someone may have solved this

### Mathlib Search Techniques

```bash
# Search for a keyword in Mathlib
grep -r "IsSelfAdjoint" ~/.elan/toolchains/leanprover-lean4-v4.*/lib/lean4/library/ \
  $(lake env printPaths | grep mathlib | head -1)

# Use LeanSearch (if available)
# In Lean file:
#check @IsSelfAdjoint  -- see if Mathlib has it

# Search Mathlib docs online:
# https://leanprover-community.github.io/mathlib4_docs/
```

## Milestone Checklist

### Milestone 0: Skeleton (Week 1-2)
- [ ] All files created with correct imports
- [ ] All type signatures written
- [ ] `lake build` succeeds
- [ ] README.md with project description
- [ ] Git repo initialized, pushed to GitHub

### Milestone 1: Unbounded Operators (Month 1-3)
- [ ] `UnboundedOperator` definition compiles
- [ ] Adjoint operator defined
- [ ] Self-adjointness defined and basic lemmas proven
- [ ] Spectrum defined for unbounded operators
- [ ] At least one concrete example (multiplication operator on L²)
- [ ] `lake build PhysProof.Analysis.UnboundedOperator` succeeds clean

### Milestone 2: Spectral Theory (Month 3-6)
- [ ] Projection-valued measures defined
- [ ] Spectral theorem stated (may be `sorry` proof)
- [ ] Mass gap defined in spectral language
- [ ] Stone's theorem stated
- [ ] Bounded operator spectral theorem connected to Mathlib's

### Milestone 3: Gauge Theory (Month 4-8)
- [ ] Principal bundles defined (building on Mathlib fiber bundles)
- [ ] Connection 1-form defined
- [ ] Curvature 2-form defined
- [ ] Yang-Mills action functional defined
- [ ] Yang-Mills equations stated
- [ ] Bianchi identity stated

### Milestone 4: Wightman Axioms (Month 6-10)
- [ ] All 7 Wightman axioms formalized
- [ ] Mass gap defined as property of a Wightman theory
- [ ] Yang-Mills mass gap theorem *stated* (with `sorry` proof)
- [ ] Free scalar field constructed (at least partially)
- [ ] OS axioms stated
- [ ] OS reconstruction theorem stated

### Milestone 5: Lattice Gauge Theory (Month 8-14)
- [ ] Lattice gauge theory setup
- [ ] Wilson action defined
- [ ] Transfer matrix constructed
- [ ] Mass gap on finite lattice stated
- [ ] Continuum limit framework stated

### Milestone 6: First Real Proofs (Month 10-18)
- [ ] At least one Wightman axiom proven for the free field
- [ ] Bianchi identity proven
- [ ] Hellinger-Toeplitz theorem proven
- [ ] Spectrum of self-adjoint operator is real — proven
- [ ] Some connection between lattice and continuum formulated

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

## References

### Essential Textbooks (for the math behind the code)

- **Reed & Simon, Methods of Modern Mathematical Physics, Vol. I-IV** — the bible for unbounded operators, spectral theory, scattering theory
- **Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View** — constructive QFT, OS axioms, lattice methods
- **Haag, Local Quantum Physics** — algebraic QFT, Haag-Kastler axioms
- **Nakahara, Geometry, Topology and Physics** — fiber bundles, connections, gauge theory from the differential geometry side
- **Zinn-Justin, Quantum Field Theory and Critical Phenomena** — path integrals, renormalization, lattice methods
- **Streater & Wightman, PCT, Spin and Statistics, and All That** — the original Wightman axioms book

### Key Papers

- Osterwalder & Schrader (1973, 1975) — Euclidean axioms and reconstruction
- Jaffe & Witten (2000) — official Clay Millennium Problem statement
- Tooby-Smith (2024) — PhysLean/HepLean: formalization of physics index notation in Lean4
- Balaban (1984-1989) — series of papers on the continuum limit of lattice gauge theory (closest to a proof of the mass gap)

### Lean4 Resources

- **Mathlib docs:** https://leanprover-community.github.io/mathlib4_docs/
- **Lean4 manual:** https://lean-lang.org/lean4/doc/
- **Lean Zulip:** https://leanprover.zulipchat.com/
- **PhysLean:** https://physlean.com/
- **Theorem Proving in Lean4:** https://lean-lang.org/theorem_proving_in_lean4/




<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-03-12T16:27:53-06:00 -->

## Current Project State

### Build
warning: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:155:8: declaration uses `sorry`
warning: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:176:8: declaration uses `sorry`
warning: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:195:8: declaration uses `sorry`
✔ [8166/8167] Built PhysProof (18s)
Build completed successfully (8167 jobs).

### Sorry Stats
- Open: 322
- Done: 1
- Ready: 322
- Blocked: 0
- Stuck: 0

### Recently Proven
3baaa57 session 001: bootstrap skeleton (35 files, 322 sorry), prove IsClosed.isClosable + minkowski metric lemmas

### Sessions Completed
       3 sessions

### Accumulated Lessons
Append generalizable insights here after each session.
Claude Code reads this at the start of every session via the session briefing.
- Mathlib v4.29.0-rc6: `SmoothManifoldWithCorners` → `IsManifold`, `TopologicalGroup` → `IsTopologicalGroup`, `mul_left_inv` → `inv_mul_cancel`
- `Matrix.diagonal` unfolds to `Matrix.of` — use `Matrix.diagonal_apply` lemma before `split`/`simp`
- Transpose `ᵀ` and conjugate transpose `ᴴ` notation doesn't work inside subtype definitions — use `Matrix.transpose A.val` / `Matrix.conjTranspose A.val`
- `import Mathlib` is a safe catch-all for skeleton files but slow (~60s). Narrow imports for files you iterate on.
- `autoImplicit = false` catches bugs early but means every variable needs explicit declaration
- `fin_cases` for finite matrix/index computations (Fin 4, etc.) — brute-force but reliable
- `closure_eq` for closed-set arguments — if you know a set is closed, `hT.closure_eq` rewrites `closure S = S`
- For `Submodule` proofs: prove `add_mem'`, `zero_mem'`, `smul_mem'` individually using `obtain` to destructure existentials
- `split` directly on `Matrix.of` goals — need `diagonal_apply` first to expose the `if`
- Proving theorems that depend on sorry'd definitions (e.g., `adjoint.toFun` is sorry → can't prove `IsSelfAdjoint.isSymmetric`). Must prove bottom-up.
- `▸` rewrite with `congr_arg Prod.fst` on subtype membership — the types don't match up cleanly
- No unbounded operator library — our `UnboundedOperator` structure fills this gap
- `FiberBundle` API is designed for type families `E : B → Type*`, not simple `P → M` projections — principal bundles need a standalone structure
- No `LieGroup` with the old simple `[LieGroup G]` syntax — current API requires model-with-corners parameters
- `Dense.eq_of_inner_left` in `Analysis.InnerProductSpace.Continuous` — key for adjoint linearity proofs
- `exact` handles defeq where `rw` fails: `↑(a+b)` vs `↑a+↑b`, `T.adjoint.toFun z` vs `z.property.choose`
- Dependent rewrite on `Exists.choose`: use `conv at spec => lhs; rw [...]` to target only the non-dependent side
- Dashboard deploy: `make deploy` (Cloudflare Global API Key, thisness.us zone). NOT `npx wrangler deploy` (wrong account)
<!-- Example:
- Inner product convention: Mathlib is linear in first argument, physics convention 
  is linear in second. We use Mathlib's convention in code, physics in comments.
- Every operator composition requires explicit domain management — the domain of AB 
  is NOT just the intersection of domains.
-->

