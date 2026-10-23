# Yang-Mills Construction Charter

> **The commitment.** PhysProof builds, in-house, every piece of mathematics
> the constructive 4-D Yang-Mills mass gap requires. Mathlib is a peer
> repository we cooperate with — not an upstream we wait on. Where Mathlib
> has the right theorem, we use it. Where it does not, we build the
> mathematics ourselves, prove it from first principles inside this repo,
> and (when the result is general enough) propose it upstream as a side
> effect.
>
> **Established session 397 (2026-05-03).** This charter supersedes any
> earlier framing in `docs/MATHLIB-BLOCKERS-REPORT.md`,
> `docs/AXIOM-DISCHARGE-PROTOCOL.md`, or memory entries that described the
> Yang-Mills program as gated on upstream Mathlib infrastructure.

## 0. Why this charter exists

Until session 397, the project's stance toward missing mathematics was
"shrink the proof to a named Mathlib gap, file it as a `mathlib-debt`
axiom, retire when Mathlib catches up." That stance is honest about the
*current* state of any one proof, but it makes the headline claim —
"Yang-Mills mass gap, formalized" — a proof of *reachability* rather than
a proof of the theorem itself. The Clay Millennium Prize has no Mathlib
clause.

The charter records a posture change: we will **construct** the missing
mathematics, even where doing so duplicates work the broader Lean
community might one day attempt, and even where the construction is
hundreds-of-thousands of LOC. The unconditional Yang-Mills companion
(`yang_mills_existence_and_mass_gap_unconditional`) closes when our
in-house stack discharges its principal axiom
(`constructive_yang_mills_existence_axiom`) without leaving a single
unaccounted-for premise.

This is not a promise to finish in any particular session count. It is a
commitment to a **direction**: every axiom-retirement plan, every
strategy card, every effort-check verdict, every memory entry now points
toward an in-house module with a path, not toward a Mathlib PR queue.

## 1. The construction stack

The mathematics required to state and prove a 4-D Yang-Mills mass gap
factors into 15 layers. Each layer has a target home directory inside
PhysProof. Each layer is *either* already partially built, *or* on the
build queue with a named entry-point file. Nothing in the stack is
classified "blocked, awaiting upstream."

| # | Layer | Home directory | Status |
|---|-------|----------------|--------|
| 1 | Functional analysis foundations | `Analysis/` | partial — extend |
| 2 | Distribution theory + Fourier | `Analysis/Distribution/` | partial — extend |
| 3 | Measure theory on infinite-dim | `Analysis/Measure/` (new) | new build |
| 4 | Gaussian / cylindrical measures | `Analysis/Gaussian/` (new) | new build |
| 5 | Sobolev + elliptic estimates | `Analysis/Sobolev/` (new) | new build |
| 6 | Lie group / Lie algebra (compact, simple) | `Algebra/Lie/` | partial — extend |
| 7 | Differential geometry / principal bundles | `Geometry/FiberBundle/` | partial — extend |
| 8 | Fock space + second quantization | `Physics/Quantum/FockSpace.lean` | done (s328-329) |
| 9 | Wightman axioms (operator-valued distributions) | `Physics/QFT/Wightman/` | partial — extend |
| 10 | Osterwalder-Schrader axioms (Euclidean) | `Physics/QFT/OS/` | partial — extend |
| 11 | OS reconstruction theorem | `Physics/QFT/OSReconstruction/` | partial — extend |
| 12 | Lattice gauge theory (Wilson) | `Physics/QFT/Lattice/` | partial — extend |
| 13 | Cluster expansion + polymer gas | `Analysis/ClusterExpansion/` (new) | new build |
| 14 | Block-spin / RG / Balaban UV stability | `Analysis/RenormalizationGroup/` (new) | new build |
| 15 | Continuum limit + mass gap | `Targets/YangMillsMassGap.lean` | scaffolded — close |

Layer-by-layer detail follows. Each entry names: **what it provides**,
**what it depends on**, **what already exists** (in PhysProof or
Mathlib), **what we will build**, **the entry-point file**, and a rough
**LOC estimate** for our share. The estimates are deliberately
conservative — they exist to size the work, not to bind any session.

### Layer 1 — Functional analysis foundations

**Provides.** The vocabulary in which every later layer is stated:
Hilbert spaces, bounded and unbounded operators, spectral theorem in
both bounded and unbounded forms, Stone's theorem, projection-valued
measures, trace-class and Hilbert-Schmidt operators.

**Depends on.** Mathlib's `InnerProductSpace`, `MeasureTheory`,
`Topology`, `LinearAlgebra` (these are present and stable).

**What exists.** PhysProof's `Analysis/UnboundedOperator/` and
`Analysis/SpectralTheory/` already carry: unbounded operators with
domain tracking; the projection-valued-measure stack
(`PVMIntegration.lean`); Stone's theorem
(`Analysis/UnboundedOperator/StonesTheorem.lean`); Hilbert-Schmidt
operators (`Analysis/HilbertSchmidt.lean`); trace-class scaffolding;
spectral integral as the canonical bridge to the C* functional
calculus. These are the project's most mature in-house construction —
the original "PhysProof is the only project with unbounded spectral
theory" claim is true and remains an asset.

**What we will build.**

- The unbounded-operator spectral theorem in the form
  `T = ∫ λ dE_T(λ)` for any densely-defined self-adjoint `T`.
  **Built, axiom-free, at `BorelPVM` grade (s913,
  `Analysis/UnboundedOperator/BorelGradeUnbounded.lean`):**
  `spectral_theoremB_operator` (`∃! E, RepresentsBW T hsa E ∧
  T = unbOperatorB E idℂ idℂ_measurable`, `[Nontrivial H]`), the unbounded
  calculus `unbOperatorB E f` for every measurable symbol on
  `{x | ∫ ‖f‖² dμ_x < ∞}`, self-adjointness for real symbols, the bijection
  `spectral_correspondenceB` (a `Function.Bijective` statement for
  `E ↦ ⟨unbOperatorB E idℂ _, _⟩ : BorelPVM H → {T // T.IsSelfAdjoint}`, an
  `Equiv` via `Equiv.ofBijective`), and the
  support lemma `supp E ⊆ σ(∫ λ dE)` on intervals, which retired the axiom
  `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (now a theorem of the
  same statement), and its converse, so that `σ(∫ λ dE) ∩ ℝ = supp E` at
  Borel grade (s913 §12; the support predicates of `ItFromBitBridge.lean` are
  theorems of every spectral measure). The all-sets truncation calculus, the
  clamp calculus, the diagonal models, Mathlib's CFC, the resolvent and the
  bounded transform are identified with it.
- The bounded Borel functional calculus `f ↦ ∫ f dE` for bounded
  measurable `f`. **Built, axiom-free:** `pvmBorelOp` at the all-sets
  grade (s902) and `offDiagOpB` at `BorelPVM` grade (`BorelGradeCalculus.lean`,
  s907–s911), each with multiplicativity (`pvmBorelOp_mul` s902,
  `offDiagOpB_mul` s911) — a unital `*`-homomorphism at both grades. *(Correction, s911: until
  now this bullet named the kernel-refuted axiom
  `weighted_stepFun_L2_convergence` as the thing to build and called its
  proof "short"; `False` is derivable from it (s800), it was deleted in
  s906, and it must not be rebuilt — see `.refuted-axioms.json`
  `retired[]`.)*
- A clean theory of one-parameter unitary groups + their generators
  (the unbounded analogue of the matrix exponential).
  **Stone's theorem built (s913):** `StonesTheorem.lean` section
  `StonePortB` — the Borel-grade group `∫ e^{itλ} dE`, its generator
  identified with `∫ λ dE`, and group-from-generator uniqueness by the
  elementary derivative argument — retired
  `stones_theorem_bijection_nontrivial_axiom` (same name and statement), so
  `stones_theorem_unconditional` is pure kernel.
- Analytic vectors, Nelson's theorem (essential self-adjointness from a
  dense set of analytic vectors). This is the standard route to verify
  Wightman's positivity-of-energy axiom. **Built, axiom-free (s918):**
  `nelson_analytic_vector_ess_self_adjoint_axiom` is a theorem of the same
  name and statement (`AnalyticVector.lean`, section `NelsonRoute`, about 430
  lines). It uses the textbook deficiency route on the closure, not the
  5-step plan below: each analytic vector is continued in fixed steps that
  keep its radius, so a deficiency vector would grow geometrically while
  staying bounded. Step (3) of that plan needed analytic vectors of radius
  above `|t|` to be dense, which plain density does not give. **Scaffold
  landed s423-426 in
  `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`** (~445 LOC,
  1 axiom `nelson_analytic_vector_ess_self_adjoint_axiom`, 1 structure
  `AnalyticOrbit`, 5 defs incl. `AnalyticVector` + `analyticVectorSet`
  + `HasDenseAnalyticVectors` + `analyticSubmodule` + closure operators,
  9 sorry-free lemmas covering the three vector-subspace closure
  properties + Submodule lift). The Nelson axiom retirement plan in
  the file's docstring is a 5-step ~360 LOC arc: (1) power-series
  convergence on the orbit; (2) `e^{itT} x` curve `C^∞`-differentiable;
  (3) closability/boundedness of partial sums on the dense core;
  (4) Stone reconstruction of the self-adjoint generator;
  (5) finite-dim test instance.

**Entry-point file.** `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` (extend).

**LOC estimate.** ~1.5 k additional in this layer; the bulk is reusing
the existing PVM stack.

### Layer 2 — Distribution theory and Fourier transforms

**Provides.** Schwartz space `𝒮(ℝⁿ)` as a topological vector space,
tempered distributions `𝒮'(ℝⁿ)`, the Fourier transform on both, the
convolution theorem, operator-valued distributions (the type that
quantum fields live in).

**Depends on.** Layer 1; Mathlib's `Schwartz` (which exists at the
function level — Doll, arXiv:2510.24060 contributed it during 2025);
Mathlib's `RCLike`.

**What exists.** Mathlib has `SchwartzMap` with seminorms and a
moderate API. PhysProof has not yet wrapped tempered distributions as a
first-class type. `Foundations/QFT/Wightman/` references operator-valued
distributions as a definitional shape but does not yet prove their
properties from first principles.

**What we will build.**

- `TemperedDistribution n` as continuous linear functionals on
  `SchwartzMap`, with a usable API: pointwise pairings, derivatives,
  multiplication by polynomials, support, Fourier transform.
- Fourier transform on `𝒮'(ℝⁿ)` extending the Mathlib transform on
  `𝒮(ℝⁿ)` by duality. Plancherel / Parseval. Inversion.
- Operator-valued distributions: maps from `𝒮(ℝⁿ)` into the unbounded
  operators on a fixed Hilbert space, with composition,
  domain-respecting addition, and the spectrum-condition predicate.
- The Bargmann-Hall-Wightman analyticity theorem: Wightman functions
  extend to holomorphic functions on the forward tube. This is the
  technical key to the Wightman ↔ OS bridge.
- Edge-of-the-wedge theorem.

**Entry-point file.** `PhysProof/Analysis/Distribution/Tempered.lean` (extend
the existing `Distribution/` directory).

**LOC estimate.** ~4 k. Distribution theory is conceptually short,
notationally heavy.

### Layer 3 — Measure theory on infinite-dimensional spaces

**Provides.** The mathematical home for path integrals: probability
measures on Banach spaces, Bochner integration on Hilbert spaces,
cylindrical measures and Minlos's theorem, Wiener measure, generic
prokhorov-tightness arguments.

**Depends on.** Mathlib's `MeasureTheory.MeasurableSpace`,
`MeasureTheory.Integral.Bochner` (which Mathlib has), Layer 1.

**What exists.** Mathlib has Bochner integration, finite-dimensional
Gaussian measures (Real, Multivariate, Fernique, CharFun,
`HasGaussianLaw`, `IsGaussianProcess`), the Brownian motion construction
(Degenne et al., arXiv:2511.20118 — November 2025; landed early 2026).
PhysProof currently has nothing in this layer; it is a new build.

**What we will build.**

- `CylindricalMeasure E` for `E` a separable Banach space: the
  consistent family of finite-dimensional projections.
- Minlos's theorem: cylindrical measures with a continuous
  characteristic functional extend to genuine probability measures on
  the dual `E'`.
- Bochner-mean and covariance operator API for measures on Hilbert
  spaces.
- Cameron-Martin theorem in the Hilbert-space Gaussian case (we use a
  general statement; many physics references state it on path-space
  but the Hilbert version subsumes them). *s919 (2026-10-06):* the
  in-tree axiom `cameron_martin_withDensity_axiom` and its two theorems now
  assume `[SecondCountableTopology H]`, so they cover separable Hilbert spaces
  only. The unrestricted form was shown to rule out real-valued-measurable
  cardinals (`META/s919-scope/repair/cameron-martin/`), so "general" here
  means separable `H`.
- Quasi-invariance of Gaussian measures under Cameron-Martin shifts.
- Reproducing kernel Hilbert spaces (RKHS) and the construction of a
  Gaussian measure from an RKHS.

**Entry-point file.** `PhysProof/Analysis/Measure/Cylindrical.lean` (new).

**LOC estimate.** ~6 k. This is the entry point for *every* path
integral the project will ever write down.

### Layer 4 — Gaussian and Gaussian-free-field measures

**Provides.** The Gaussian path integral: free scalar field, free
electromagnetic field, free Yang-Mills (i.e. the Yang-Mills measure
linearised around the trivial connection).

**Depends on.** Layers 1–3, especially Layer 3.

**What exists.** Mathlib's finite-dim Gaussians (above). PhysProof
references Gaussian path integrals in `Analysis/FunctionalIntegral/` but
the rigorous construction is not yet present.

**What we will build.**

- `GaussianMeasureOnHilbert μ K` with mean `μ` and covariance operator
  `K` (trace-class for genuine Gaussians on `H`, or merely
  symmetric-positive on a larger conuclear space for cylindrical
  Gaussians).
- The free scalar field of mass `m > 0` as a Gaussian measure on
  `𝒮'(ℝ⁴)` with covariance the Euclidean propagator
  `(- Δ + m²)⁻¹`. This is the *first* nontrivial path-integral measure
  the project rigorously constructs.
- The free Yang-Mills measure (linearised around the trivial connection
  with a gauge-fixing condition).
- Wick ordering on Gaussian random fields: `: φⁿ :` and the standard
  computation rules.

**Entry-point file.** `PhysProof/Analysis/Gaussian/HilbertGaussian.lean` (new).

**LOC estimate.** ~5 k.

### Layer 5 — Sobolev spaces and elliptic estimates

**Provides.** `H^k(Ω)`, embedding theorems, trace theorems, elliptic
regularity for `−Δ + m²`, Hardy-Littlewood-Sobolev inequalities,
Calderón-Zygmund. Required to control field configurations and to make
sense of "smooth Yang-Mills connection."

**Depends on.** Mathlib's `Topology`, Layer 2.

**What exists.** Mathlib has fragments — `Mathlib.Analysis.Sobolev` is
incomplete; some embedding theorems exist for specific cases. PhysProof
has nothing organised in this layer.

**What we will build.**

- `SobolevSpace ℝ^n k p` and the basic embedding `H^k ↪ C^(k - n/2 - ε)`
  for `k > n/2`.
- Trace theorem: `H^k(Ω) → H^{k-1/2}(∂Ω)` for `k ≥ 1`.
- Elliptic regularity: `(−Δ + m²) u ∈ H^k ⟹ u ∈ H^{k+2}` on bounded
  domains and on `ℝⁿ`.
- Sobolev's inequality and Gagliardo-Nirenberg.

**Entry-point file.** `PhysProof/Analysis/Sobolev/Basic.lean` (new).

**LOC estimate.** ~4 k. Standard material; the LOC budget is dominated
by API plumbing.

### Layer 6 — Compact simple Lie groups and Lie algebras

**Provides.** The structural theory the gauge group lives in. Compact
simple Lie groups (the YM compatibility class), Killing-Cartan
classification, root systems, Chevalley basis, the Maurer-Cartan form.

**Depends on.** Mathlib's `Mathlib.Algebra.Lie.*`, `Mathlib.LinearAlgebra.Matrix`,
PhysProof's `Algebra/Lie/`.

**What exists.** Mathlib has the abstract Lie-algebra theory and the
root-system machinery. PhysProof has the `CompactSimpleLieGroup`
typeclass with instances for `SU(n)`, partial work on `Spin(n)`, and
the `suEquiv` bridge connecting our `SU(n)` to Mathlib's
`specialUnitaryGroup`. Until s919 this paragraph said the
`compact_simple_classification` axiom (Killing-Cartan) "currently stands as a
Tier-3 principled axiom". *s919 (2026-10-06):* it is still a level-3 axiom, but
it is now registered as a DEGENERATE statement (`degenerateStatementItems`,
`Axioms/DegenerateStatements.lean`). `HasDynkinType G τ` never mentions `G`, so as typed
the axiom is provable (about 80 LOC from a theorem) and carries no Killing–Cartan
content.

**What we will build.**

- Discharge of `compact_simple_classification`. Killing-Cartan in full
  is ~200 pages in Bourbaki; we factor it through the existing root-system
  infrastructure plus a finite list of named-isomorphism instances.
  *s919:* discharging the axiom as now stated would not be this build. The
  prerequisite is restatement item RQ-1
  (`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5): make
  `HasDynkinType` compare `G`'s own root system by Cartan matrix. That needs
  a Lie-algebra datum on `CompactSimpleLieGroup`, which the class lacks today.
  RQ-1 estimates 2–4 k LOC and keeps the classification itself an axiom.
- Instances `Spin(10)`, `E₈`, `G₂` as concrete Lie groups (currently
  `axiom`s). Each is a 1-2 k LOC build with established constructions.
  (s919: the redundant `instT2SpaceG₂` / `instT2SpaceE₈` axioms became
  projections of the sibling `CompactSimpleLieGroup` instance axioms, so they
  are still axiom-backed.)
- Maurer-Cartan form on a Lie group as a Lie-algebra-valued differential
  one-form.
- Adjoint representation and its derivative; the `Ad`-invariance of
  the Killing form.
- Faithful representation theorem for compact Lie groups (Peter-Weyl
  consequence).

**Entry-point file.** `PhysProof/Algebra/Lie/CompactSimple.lean` (extend).

**LOC estimate.** ~8 k.

### Layer 7 — Differential geometry / principal bundles

**Provides.** The geometric setting for gauge theory. Smooth principal
`G`-bundles, connections, curvature, the Yang-Mills functional itself.

**Depends on.** Mathlib's `Geometry.Manifold.*`, Layer 6.

**What exists.** Mathlib has smooth manifolds and is gradually building
fibre bundles. PhysProof has `Geometry/FiberBundle/Connection.lean` and
related files with three placeholder axioms (`horizontalLift_ode_existence`,
`horizontalLift_ode_uniqueness`, `pathVelocity_const_coords`) tagged for
in-house Picard-Lindelöf discharge.
*s840 / s920+ update:* `pathVelocity_const_coords` was proved as a theorem,
while `horizontalLift_ode_existence` and `horizontalLift_ode_uniqueness` were
kernel-refuted as stated and deleted in s840 (their honest restatement is
tracked in `docs/STATEMENT-REPAIR-PROTOTYPES.md` §1.2).
*s919 (2026-10-06):* `PrincipalBundle` gained the field `division_continuous`
(continuous division on the fibres). The private axiom
`gaugeElement_inv_continuous_axiom` had been kernel-refuted over the old field
set and was deleted. Continuity of the inverse gauge transformation is now the
theorem `GaugeTransformation.continuous_gaugeElement_inv_smul`.

**What we will build.**

- Principal `G`-bundle over a smooth manifold; connections via either
  the 1-form or the horizontal-distribution formulation, and the proof
  these are equivalent.
- Curvature 2-form and the Bianchi identity.
- Yang-Mills functional `S[A] = ½ ∫ ⟨F_A, F_A⟩`.
- Yang-Mills equations of motion (`d_A * F_A = 0`).
- Sobolev spaces of connections; gauge transformations as smooth maps
  to `G`; the gauge orbit space.
- Faddeev-Popov gauge fixing (Coulomb gauge as the standard choice;
  `Lorenz` is more familiar, mathematically harder).
- Three Picard-Lindelöf axiom retirements named above *(historical s397 plan:
  `pathVelocity_const_coords` is now a theorem; `horizontalLift_ode_existence`
  and `horizontalLift_ode_uniqueness` were kernel-refuted and deleted in s840,
  so the remaining work is their repaired Picard-Lindelöf formulation)*.

**Entry-point file.** `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean` (extend
existing infrastructure).

**LOC estimate.** ~10 k. Differential geometry is API-heavy; once the
types are right, the proofs are short.

### Layer 8 — Fock space and second quantization

**Provides.** The state space of free quantum field theory: bosonic and
fermionic Fock spaces, creation and annihilation operators, CCR and CAR
algebras, Wick ordering, the number operator.

**Depends on.** Layer 1, Mathlib's `lp` and `UniformSpace.Completion`.

**What exists.** Sessions 328-329 closed the architectural pause that
had blocked FockSpace for 60 sessions. `BosonNParticleSpace` and
`FermionNParticleSpace` are now Hilbert-completion types via
`HilbertSymmetricPower` / `HilbertExteriorPower`. `BoseFockSpace` /
`FermiFockSpace` are `lp` over the completed sectors. `creationH` /
`annihilationH` are continuous linear extensions. The two former Tier-2
build-queue axioms (`fermionicCreationComponent_bounded_axiom`,
`fermionicAnnihilationComponent_bounded_axiom`) were retired in session
333 — proved as the theorems `fermionicCreationComponent_bounded` /
`fermionicAnnihilationComponent_bounded` with the sharp `‖f‖` bound (no
factorial loss); this layer's Tier-2 queue is clear. *s919 (2026-10-06):*
`FockSpace.lean`'s last private axioms were `bosonGramPerm_cons_laplace` and the
`fermionDualMapExt` quartet. Three of them (`bosonGramPerm_cons_laplace`,
`fermionDualMapExt_add`, `fermionDualMapExt_smul`) were ledgered as Mathlib
debt in s711; the data axiom `fermionDualMapExt` and `fermionDualMapExt_ιMulti`
were never ledgered (L4 unclassified). All five were
retired in s919 by proof and construction, with the same names and
statements. The file now declares no axiom.

**What we will build.**

- The two boundedness axioms above as in-house theorems. Both have
  retirement plans of ~1-2 k LOC each, paralleling the existing CCR
  pattern. *(Closed in s333; the remaining five private axioms in
  `FockSpace.lean` were retired in s919.)*
- Wick ordering as an explicit operator-level construction.
- Bogoliubov transformations and the Shale-Stinespring theorem
  (criterion for unitary implementability of a symplectic /
  orthogonal transformation on Fock space).
- Spectral analysis of the free Hamiltonian: gap equal to the lowest
  particle mass.

**Entry-point file.** `PhysProof/Physics/QFT/FreeField/FockSpace.lean` (extend;
originally written `PhysProof/Physics/Quantum/FockSpace.lean` in v1.0).

**LOC estimate.** ~3 k additional on top of the existing module.

### Layer 9 — Wightman axioms

**Provides.** The Lorentzian / relativistic statement of a quantum
field theory: vacuum vector, operator-valued distributions, locality,
Lorentz covariance, spectrum condition, vacuum cyclicity, positivity.

**Depends on.** Layers 1, 2, 8, 6 (the Lorentz group).

**What exists.** PhysProof's `WightmanTheory` structure exists as the
project's first formal statement of the Wightman axioms. Multiple
Wightman-axiom-related axioms are present (e.g. `OSHamiltonian_axiom`).
*s919 (2026-10-06):* `OSHamiltonian_axiom` and
`wightman_forward_tube_analyticity_axiom` are registered as DEGENERATE
statements (`degenerateStatementItems`). Both are provable as typed, so
neither carries Hamiltonian or forward-tube content yet. The restatements are
RQ-6 and RQ-5 in `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5.

**What we will build.**

- `LorentzGroup` and `PoincaréGroup` as concrete Lie groups (they
  exist in PhysLean; we either import or rebuild). Their unitary
  representations.
- Wightman functions `W_n(x_1, …, x_n)` as tempered distributions on
  Minkowski space, with the full axiomatic content (positivity,
  locality, Lorentz covariance, cluster).
- The Wightman reconstruction theorem (given a positive sequence
  `W_n` satisfying the axioms, the QFT exists). This is half of the
  Wightman-OS bridge.

**Entry-point file.** `PhysProof/Physics/QFT/Wightman/Axioms.lean` (extend).

**LOC estimate.** ~5 k.

### Layer 10 — Osterwalder-Schrader axioms (Euclidean)

**Provides.** The Euclidean reformulation of Wightman: Schwinger
functions on Euclidean space, OS axioms (analyticity, Euclidean
covariance, reflection positivity, symmetry, cluster).

**Depends on.** Layer 4 (Gaussian baseline), Layer 2 (distributions).

**What exists.** PhysProof has `ymOSTheory` structure, the five OS
axioms, and substantial scaffolding. Snapshot session 273:
`ymOSTheory` was sorry-free.

**What we will build.**

- A general theorem: every Gaussian measure on `𝒮'(ℝ⁴)` whose
  covariance is a positive elliptic operator-inverse satisfies OS0–OS4.
  This is the verification base case before any *interacting*
  measure construction.
- The reflection-positivity check for the Wilson lattice action (Layer
  12).
- A clean OS-axiom typeclass that any candidate measure can be checked
  against by composition.

**Entry-point file.** `PhysProof/Physics/QFT/OS/Axioms.lean` (extend).

**LOC estimate.** ~3 k beyond existing scaffolding.

### Layer 11 — OS reconstruction theorem

**Provides.** The theorem `OS axioms ⟹ Wightman QFT exists`. This is
half of the Glimm-Jaffe `Quantum Physics: A Functional Integral Point
of View` programme; the other half is constructing a measure that
satisfies OS.

**Depends on.** Layers 9, 10, 1 (Hilbert space construction from a
positive functional).

**What exists.** PhysProof has `Targets/MassGapFromOS.lean` with
scaffolding and the axiom
`os_reconstruction_with_mass_gap_and_nontriviality_axiom` (Tier-3
principled).

**What we will build.**

- The full Glimm-Jaffe reconstruction: from a sequence of Schwinger
  functions on `(ℝ⁴)ⁿ` satisfying OS0–OS4, build a Hilbert space
  (GNS-style positive-definite quotient), unitary representation of
  the Lorentz group, vacuum, operator-valued distributions, and
  verify the Wightman axioms.
- This retires `os_reconstruction_with_mass_gap_and_nontriviality_axiom`.

**Entry-point file.** `PhysProof/Physics/QFT/OSReconstruction/Theorem.lean` (new).

**LOC estimate.** ~8 k. The standard reference proof is ~80 pages of
careful analytic continuation and operator-domain bookkeeping.

### Layer 12 — Lattice gauge theory

**Provides.** The Wilson lattice regularisation of Yang-Mills. A
finite-volume lattice with link variables in `G`, the Wilson action,
the lattice transfer matrix, reflection positivity, and a *lattice*
mass gap (the easy half of the problem — the lattice has a manifest
gap by transfer-matrix spectral theory; the hard part is preserving it
in the continuum limit).

**Depends on.** Layer 6 (Haar measure), Layer 1 (transfer matrix
spectral theory), Layer 10 (OS).

**What exists.** PhysProof has `Targets/MassGapFromLattice.lean` with
substantial scaffolding: transfer matrix definitions, eigenvalue
chain, reflection positivity verification for Wilson action.

**What we will build.**

- The Wilson action as a measurable function on the configuration
  space, with explicit normalisation.
- Transfer matrix `T = e^{−aH}` as a positivity-preserving
  contraction on the time-slice Hilbert space. *s919 (2026-10-06):* the L²
  contraction `‖Tψ‖ ≤ ‖ψ‖` is built. `transferMatrix_contraction_axiom`
  (`Targets/MassGapFromLattice.lean`, an axiom since s239) is now a pure-kernel
  theorem with the same name and statement. First, the owner-approved repair
  normalised the time-slice measures to `haarMeasure ⊤`. With Mathlib's
  `Measure.haar` the statement had been equivalent to `Measure.haar univ = 1`,
  a claim about which compact set `Classical.choice` picks, and so neither
  provable nor refutable. The s919 change covers the contraction
  only. Separately, the positive-square-root axiom
  `transferMatrix_spectral_square_root_exists` is registered DEGENERATE as
  stated; its restatement is RQ-4 in
  `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5.
- The lattice mass gap: `T` has a spectral gap above its top
  eigenvalue, equal to (lattice spacing) × (lattice mass).
- `transferMatrix_eigenvalue_*` (4 sorrys) — the immediate close
  targets named in `docs/STRATEGY.md`. *(s920+ update: the local `sorry` tokens
  on `transferMatrix_eigenvalue_*` and `operatorLogTransferMatrix` are closed,
  while `operatorLogTransferMatrix` in `Targets/MassGapFromLattice.lean`
  remains a stub definition `fun _ => 0` and the spectral-gap theorems retain
  explicit `hspec` / `hgap` hypotheses pending the M1–M4 Wilson–Gibbs measure
  construction.)*
- `operatorLogTransferMatrix` — the bridge from `T` to `H = -log T / a`
  *(see stub/hypothesis note above)*.

**Entry-point file.** `PhysProof/Physics/QFT/Lattice/Wilson.lean` (extend
`MassGapFromLattice.lean`).

**LOC estimate.** ~5 k.

### Layer 13 — Cluster expansion / polymer gas

**Provides.** Convergent series representations for partition functions
and Schwinger functions in regimes where standard perturbation theory
fails. The technical engine of *every* known constructive 4-D field
theory result (`P(φ)₂`, `φ⁴_3`, Yang-Mills in 2-D and 3-D).

**Depends on.** Standard combinatorics, Layer 12.

**What exists.** Nothing in PhysProof. This is one of the largest new
builds.

**What we will build.**

- Polymer model on a lattice: the formal series in polymers
  (connected lattice subgraphs) with weights summing to the partition
  function.
- Convergence criterion: weights below a threshold imply absolute
  convergence and analyticity of the free energy.
- Cluster expansion proper: Mayer expansion + tree-graph identities +
  the Brydges-Federbush-Battle-Kennedy formula.
- Application: strong-coupling expansion of lattice Yang-Mills
  converges and exhibits a mass gap (this is the Osterwalder-Seiler
  theorem, a milestone target along the way).

**Entry-point file.** `PhysProof/Analysis/ClusterExpansion/Polymer.lean` (new).

**LOC estimate.** ~10 k. Cluster expansions are notationally dense;
the LOC reflects API surface, not conceptual size.

### Layer 14 — Renormalisation group / Balaban UV stability

**Provides.** The block-spin RG framework needed to take the continuum
limit of lattice Yang-Mills uniformly in the lattice spacing. Balaban's
1980s programme — block-spin transformations preserving an effective
action of bounded form — is the only proof currently known of UV
stability for non-Abelian gauge theories in 4-D.

**Depends on.** Layer 13, Layer 5, Layer 12.

**What exists.** Nothing in PhysProof.

**What we will build.**

- Block-spin transformation: averaging a lattice gauge field over
  blocks of side 2.
- The space of effective actions and the RG flow on it.
- Bounded effective-action form (small-field part + large-field part)
  preserved by the RG.
- Balaban's stability theorem: the renormalised partition function is
  bounded uniformly in the lattice spacing.
- The continuum measure as the limit (along a subsequence) of
  block-spun lattice measures.

**Entry-point file.** `PhysProof/Analysis/RenormalizationGroup/Balaban.lean` (new).

**LOC estimate.** ~25 k. This is the single largest in-house build the
charter commits to. Balaban's papers run to several hundred pages each;
formalisation will be a multi-year project even with parallelisation.
The estimate is deliberately rough — refining it is itself a session
target.

### Layer 15 — Continuum limit + mass gap

**Provides.** The headline statement
`yang_mills_existence_and_mass_gap_unconditional`, no axioms, no
Mathlib debt, no smuggled hypotheses.

**Depends on.** All of Layers 1-14.

**What exists.** `PhysProof/Targets/YangMillsMassGap.lean` carries the
unconditional theorem axiom-discharged against
`constructive_yang_mills_existence_axiom`.

**What we will build.**

- Continuum Schwinger functions as the limit of block-spun lattice
  Schwinger functions; verification of OS0–OS4 for the limit measure
  (Layer 14 + Layer 10).
- Continuum mass gap: the lattice gap, scaled with the spacing, has a
  positive limit.
- Composition with OS reconstruction (Layer 11) to obtain a Wightman
  theory.
- Discharge of `constructive_yang_mills_existence_axiom` via this
  composition; `yang_mills_existence_and_mass_gap_unconditional`
  becomes a genuine theorem.

**Entry-point file.** `PhysProof/Targets/YangMillsMassGap.lean` (extend
the existing unconditional theorem; replace the axiom-discharge with a
full proof).

**LOC estimate.** ~3 k of glue beyond Layers 1-14.

## 2. Aggregate sizing

| Bucket | LOC estimate |
|--------|--------------|
| New build (Layers 3, 4, 5, 13, 14, 15 plus new files in 11) | ~60 k |
| Extension (Layers 1, 2, 6, 7, 8, 9, 10, 12) | ~40 k |
| **Total** | **~100 k LOC of new in-house Lean** |

For comparison: PhysProof's current Lean code is ~50 k LOC (a number
that has tripled since session 200). A 100 k LOC charter doubles the
project's footprint. At an honest 200-500 LOC of formal mathematics per
session (including the proofs of stated theorems, not bare definitions),
that is 200-500 sessions of focused work — a multi-year programme.

The point of stating the size is *not* discouragement. It is to make
the scope visible and to **stop counting velocity in proved-sorry units
when the relevant unit is built-layer**.

## 3. Build queue (priority order)

Ordered by *unblocking power* — work earlier in the list unblocks more
of the rest of the stack.

> **D1 emphasis (session 888, `prop-2026-08-26-001` approved).** The declared
> next summit theorem is the **Osterwalder–Seiler strong-coupling gap** —
> finite-volume lattice Yang–Mills has a mass gap at strong coupling,
> formulated as decay of correlations of the finite-lattice **Wilson–Gibbs
> measure** (finite product of Haar on SU(N) + Dobrushin/cluster bound),
> **not** as transfer-operator spectrum. That elevates the Layer 12 measure
> construction (M1 — decomposed as road-003, `scripts/road.py`) and the
> Layer 13 strong-coupling expansion (M2) ahead of their default positions
> below. See `docs/STRATEGY.md` § Pillar 1 for the M1–M4 ladder.

1. **Layer 1 closure** — the unbounded-operator spectral theorem landed
   at Borel grade (s913, `BorelGradeUnbounded.lean`) with both halves of
   the support equation, retiring `vanishes_off_spectrum`; the Borel-grade
   Stone port and group-from-generator uniqueness landed in the same
   session, retiring `stones_theorem_bijection_nontrivial_axiom`. Nelson's
   theorem (`nelson_analytic_vector_ess_self_adjoint_axiom`) was proved in
   s918 by the deficiency route on the closure. Remaining in Layer 1:
   `spectralPVM_exists_axiom`, whose all-sets existential is out of reach at
   any grade. Highest leverage; underpins everything else.
2. **Layer 6 extensions** — Killing-Cartan factor + faithful
   representation theorem. Unblocks several Tier-3 axioms.
3. **Layer 2 (Tempered distributions, BHW analyticity)** — entrance to
   Wightman-OS analytic continuation.
4. **Layer 8 axioms** — close the two new fermionic boundedness
   axioms; reuses the CCR pattern. *(Closed: the two fermionic boundedness
   axioms were proved in s333, and the remaining five private axioms in
   `FockSpace.lean` were retired in s919; `FockSpace.lean` declares no axiom.)*
5. **Layer 7 ODE axioms** — Picard-Lindelöf retirements
   (`horizontalLift_ode_*`, `pathVelocity_const_coords`) via Mathlib's
   ODE infrastructure. *(`pathVelocity_const_coords` proved as a theorem;
   `horizontalLift_ode_existence` and `horizontalLift_ode_uniqueness` were
   kernel-refuted as stated and deleted in s840, routed to statement repair in
   `docs/STATEMENT-REPAIR-PROTOTYPES.md` §1.2.)*
6. **Layer 12 transfer-matrix sorrys** — `transferMatrix_eigenvalue_*`,
   `operatorLogTransferMatrix`. Concrete short-horizon work. *(Local `sorry`
   tokens closed; `operatorLogTransferMatrix` in `Targets/MassGapFromLattice.lean`
   remains a `fun _ => 0` stub and the spectral-gap theorems retain `hspec`/`hgap`
   hypotheses, superseded on the summit path by the s888 M1–M4 Wilson–Gibbs
   measure construction.)*
7. **Layer 3 (Cylindrical measures, Minlos)** — opens the door to all
   path integrals.
8. **Layer 4 (Free scalar field)** — first nontrivial measure.
9. **Layer 10 (OS for free scalar)** — verifies the verification
   pattern.
10. **Layer 11 (OS reconstruction)** — discharge the standalone axiom.
11. **Layer 5 (Sobolev / elliptic estimates)** — needed by Layer 14.
12. **Layer 13 (Cluster expansion)** — strong-coupling YM as milestone.
13. **Layer 14 (Block-spin / Balaban)** — the single largest layer.
14. **Layer 15 (Continuum limit + mass gap)** — closure.

The above is *priority*, not *exclusivity*. Layers can run in parallel
where they have no shared file. The autonomous loop's regime detector
should treat a layer's open targets as PROOF-regime work even when the
project's `attackable` count is otherwise zero.

## 4. Honesty rules during construction

The honest-count framework applies to construction targets verbatim.
Specifically:

1. **No `True := trivial` placeholders**, no `∃ x, True` weakenings, no
   hypothesis-smuggling. The `physProofIsAware` pattern is permitted
   (axiom-discharged where the axiom is a Tier-3 principled axiom with
   a documented retirement plan in this charter); the `True`-placeholder
   pattern is not.
2. **Every new file carries an `assert_no_sorry` guard** for its
   headline theorems. Stub files are permitted as scaffolding but must
   be marked `@dashboard placeholder: true` and must not contribute to
   the headline-done count.
3. **Every axiom introduced during construction carries a charter
   citation.** Use the docstring pattern:
   ```
   /-- Charter Layer N — see docs/YANG-MILLS-CONSTRUCTION.md §1. Layer N.
       Retirement target: `<file>:<approximate LOC>`.  -/
   axiom foo : Bar
   ```
4. **No "Mathlib will eventually add this" docstrings.** Every axiom
   docstring states the in-house file that retires it. If a layer's
   axiom is genuinely better solved upstream (because the result is
   more general than YM needs), we still write the in-house proof, then
   propose it upstream as a side effect — but the charter commitment is
   the in-house version.
5. **Conditional-form discipline.** Capstone `_unconditional`
   companions remain `sorry` until the underlying axiom is genuinely
   discharged. The conditional-form variant continues to exist as a
   reduction lemma; closing the unconditional one without first closing
   the corresponding axiom would be a regression.

## 5. Mathlib relationship

- **We use Mathlib eagerly** where it has the right theorem with the
  right type signature.
- **We re-derive in PhysProof** when Mathlib's version requires
  side-conditions our use case does not satisfy, when the type
  signature wraps too much in instance-arguments to be ergonomic, or
  when the result simply is not present.
- **We propose upstream** when an in-house result is clearly more
  general than the YM build needs and clearly fits Mathlib's namespace
  conventions. The proposal is a *side effect*, not a precondition; we
  do not block on Mathlib review.
- **We do not refactor against an unstable Mathlib version.** If a
  Mathlib PR lands that subsumes one of our in-house modules, we
  refactor at the next Mathlib pin bump on a deliberate session, not
  reactively.

## 6. Vocabulary

The terms below are normative. The Effort Protocol vocabulary ban (`docs/EFFORT-PROTOCOL.md` § Vocabulary ban) is extended with these.

| Term | Meaning |
|------|---------|
| **Build queue** | The ordered list in §3 above. The replacement for "Mathlib upstream backlog." |
| **Charter layer** | One of Layers 1–15 in §1. The replacement for "Mathlib gap." |
| **In-house build** | Lean code authored in this repository. The replacement for "PhysProof side." |
| **Retirement plan** | The sequence of in-house lemmas that closes a `mathlib-debt` axiom. Replaces "Mathlib PR roadmap." |
| **Axiom retirement** | Replacing an `axiom` with a `theorem`, where the `theorem` proof is in-house. Mathlib-PR side effects do not count as retirement. |

The phrase **"waiting for Mathlib"** is banned outside historical
context. If a result is genuinely on hold pending Mathlib, the journal
entry should say "scheduled in Layer N at file `X.lean`, ~Y LOC, current
priority Z" — i.e. we know what we will build, when we will start, and
where it will land.

## 7. Cross-references

This charter touches the following existing documents and modules.
Each has been updated in session 397 to point at this file as the
canonical statement of intent.

- `CLAUDE.md` — *Current Project State / Next Priority* now points at
  the build queue.
- `DIRECTIVES.md` — new dated directive committing to in-house
  construction.
- `docs/STRATEGY.md` — Pillar 1 + Five Biggest Blockers reframed.
- `docs/EFFORT-PROTOCOL.md` — vocabulary ban extended.
- `docs/AXIOM-DISCHARGE-PROTOCOL.md` — retirement-path framing changed.
- `docs/MATHLIB-BLOCKERS-REPORT.md` — header reframes the document as
  the historical snapshot of what we *now plan to build*.
- `PhysProof/Axioms/MathLibDebt.lean` — header note reframes the file
  as the in-house build queue, with `mathlib-debt` retained as a
  `#print axioms` convenience name.
- Memory: `feedback_in_house_construction.md` (new),
  `project_mathlib_debt_axioms.md` and
  `project_living_proof_pillars.md` updated.

## 8. What this charter does not do

- It does not claim a timeline for the Clay submission.
- It does not promise that every layer will be completed; it commits
  to direction, not delivery date.
- It does not retire any honest sorry by stipulation. The headline
  theorems remain sorry until proved.
- It does not change the AWARENESS, In-Verse Elephant, or Honest-Count
  policies. Permanent admissions stay permanent. The §8 paper
  admissions, the unconditional companions, and the principled axioms
  in their current honest form remain unchanged.
- It does not lower the per-target effort minimums. RED targets in
  the existing pool stay RED.

What it does is replace a posture — "shrink to Mathlib, wait" — with a
direction — "build everything we need, ourselves." The proofs will
follow; this is the contract under which they will be written.

## 9. Revision log

- **v1.0** (2026-05-03, session 397) — initial charter. 15-layer
  construction stack, ~100 k LOC aggregate sizing, build queue priority
  order, vocabulary update, honesty rules during construction.
- **v1.0.1** (2026-09-25, session 911) — factual correction, no change to
  the commitment, layers, or priority order. Layer 1's "What we will build"
  list named `weighted_stepFun_L2_convergence` as a short proof to write; the
  axiom was kernel-refuted (s800) and deleted (s906), so the bullet now names
  the bounded Borel calculus that replaced it and records the correction.
- **v1.0.2** (2026-09-29, session 913) — factual update, no change to the
  commitment, layers, or priority order. Layer 1's spectral-theorem bullet
  and build-queue item 1 record the s913 landing (the unbounded calculus at
  Borel grade, the support lemma, the retirement of
  `mathlib_debt_spectralMeasure_vanishes_off_spectrum`) and name what remains
  in Layer 1; a `StoneTheorem.lean` typo is corrected to `StonesTheorem.lean`.
  Later the same session: the converse support lemma (both halves of the
  support equation), the Borel-grade Stone port with group-from-generator
  uniqueness, and the retirement of `stones_theorem_bijection_nontrivial_axiom`
  are recorded in Layer 1 and build-queue item 1.
- **v1.0.3** (2026-10-05, session 918) — factual update, no change to the
  commitment, layers, or priority order. Layer 1's Nelson bullet and
  build-queue item 1 record that `nelson_analytic_vector_ess_self_adjoint_axiom`
  is a theorem (deficiency route on the closure); the bullet's s422 5-step plan
  is kept as written, and the update says which of its steps were not needed.
- **v1.0.4** (2026-10-06, session 919) — factual update, no change to the
  commitment, layers, or priority order. Six layers get dated s919 notes:
  - Layer 3: the Cameron–Martin axiom is now stated for separable `H`.
  - Layer 6: `compact_simple_classification` is registered DEGENERATE (provable
    as typed, no Killing–Cartan content), so its discharge bullet now points at
    restatement RQ-1; the `instT2SpaceG₂` / `instT2SpaceE₈` instances became
    projections of the sibling instance axioms.
  - Layer 7: `PrincipalBundle` gained `division_continuous`; the refuted
    `gaugeElement_inv_continuous_axiom` is deleted and inverse continuity is a theorem.
  - Layer 8: `FockSpace.lean` declares no axiom (its last private axioms were
    retired by proof and construction).
  - Layer 9: `OSHamiltonian_axiom` and `wightman_forward_tube_analyticity_axiom`
    are registered DEGENERATE.
  - Layer 12: `transferMatrix_contraction_axiom` is a pure-kernel theorem, after
    the time-slice measures were normalised to `haarMeasure ⊤`.

  The original sentences are kept as quoted history where they were wrong.
- **v1.0.5** (2026-10-22, 3-seat doc audit consensus) — factual status annotations
  on Layers 7, 8, 12 and §3 Build Queue items 4–6 (`horizontalLift_ode_*`
  kernel-refuted and deleted in s840, routed to statement repair;
  `pathVelocity_const_coords` proved; Layer 8 entry-point path updated to
  `PhysProof/Physics/QFT/FreeField/FockSpace.lean` and §3 #4 marked closed;
  Layer 12 and §3 #6 annotated with the closure of local `sorry` tokens on
  `transferMatrix_eigenvalue_*` / `operatorLogTransferMatrix` while noting the
  remaining `fun _ => 0` stub and `hspec`/`hgap` hypotheses in
  `Targets/MassGapFromLattice.lean`).
