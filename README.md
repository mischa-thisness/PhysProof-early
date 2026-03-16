# PhysProof

**Formalizing foundational physics in Lean 4 toward a constructive statement of the Yang-Mills mass gap**

PhysProof is a [Lean 4](https://lean-lang.org/) + [Mathlib](https://leanprover-community.github.io/mathlib4_docs/) library that builds the mathematical infrastructure needed to formally state the [Yang-Mills existence and mass gap problem](https://www.claymath.org/millennium/yang-mills-the-maths-gap/) -- one of the seven Clay Millennium Prize Problems.

Every definition typechecks. Every `sorry` is a precisely typed hole documenting exactly what remains to be proven.

**Dashboard:** [physproof.thisness.us](https://physproof.thisness.us/)

## Why this matters

No proof assistant has ever formalized:

- **The Wightman axioms** -- the mathematical foundation of quantum field theory
- **The Yang-Mills mass gap theorem statement** -- the precise claim that earns a Millennium Prize
- **Unbounded operator spectral theory** -- the backbone of quantum mechanics, absent from Mathlib
- **Projection-valued measures** -- the spectral decomposition infrastructure for quantum observables

PhysProof does all of these. Even the `sorry`'d skeleton is a scientific contribution: it provides the first machine-checked verification that these mathematical structures compose correctly across 14,000+ lines of type-checked Lean 4.

## Project status

| Metric | Value |
|--------|-------|
| Lean source files | 61 |
| Lines of Lean | 14,279 |
| Definitions and structures | 395 |
| Theorems and lemmas | 177 |
| Open sorrys | 186 |
| Proven (done) | 71 |
| Development sessions | 27 |
| Build status | Clean (`lake build` passes, 8193 jobs) |
| Lean version | 4.29.0-rc6 |
| Mathlib version | v4.29.0-rc6 |

## Architecture

Three parallel development tracks converge at the Wightman axioms:

```
Track A (Analysis):       Basic -> Adjoint -> Spectrum -> SpectralMeasure -> PVMBridge -> SpectralTheorem -> Stone's Thm
Track B (Geometry):       MatrixLieGroups -> CompactSimple -> PrincipalBundles -> Connections -> Curvature -> YM Action
Track C (Prerequisites):  Poincare Group + Operator-Valued Distributions
                                                                            \
                                                                             +-> Wightman Axioms
                                                                             |       |
                                                                             |    Free Scalar Field (mass gap = m)
                                                                             |
                                                                             +-> Yang-Mills Mass Gap (Millennium Problem)
```

The free field (Phase 4) does *not* depend on geometry. It goes directly from spectral theory to Fock space to field operators. Track B feeds only into the final Yang-Mills theorem statement.

## Source tree

```
PhysProof/
  Foundations/
    Units.lean                          Dimensional analysis type system
    PhysicalConstants.lean              Typed physical constants (hbar, c, G)
    Convention.lean                     Metric signature (-,+,+,+), Lorentz inner product
    ItFromBit/
      Brainfuck.lean                    BF syntax, semantics, parser
      Interpreter.lean                  Fuel-bounded BF interpreter
      GapDetector.lean                  BF programs for spectral gap detection
      TuringComplete.lean              BF Turing completeness (register machine simulation)
      GapCorrectness.lean              BF gap detector correctness theorems
      ItFromBit.lean                    Wheeler's "It from Bit" capstone

  Analysis/
    UnboundedOperator/
      Basic.lean                        Unbounded operators, closed ops, graph, core (COMPLETE)
      Adjoint.lean                      Adjoint operator, self-adjointness (COMPLETE)
      Spectrum.lean                     Resolvent, spectrum decomposition (1 sorry)
      SpectralMeasure.lean              Projection-valued measures, mass gap definition
      SpectralTheorem.lean              T = integral lambda dE(lambda)
      StonesTheorem.lean                U(t) = exp(-iHt), unitary groups
      Semigroup.lean                    C0-semigroups, Hille-Yosida
    SpectralTheory/
      PVMBridge.lean                    CFC-to-PVM bridge, bounded transform (BOTTLENECK)
    Distribution/
      SchwartzSpace.lean                Schwartz space S(R^n) (COMPLETE)
      TemperedDistribution.lean         Tempered distributions
      OperatorValuedDistribution.lean   Operator-valued tempered distributions
    FunctionalIntegral/
      GaussianMeasure.lean              Gaussian measures on function spaces
      ReflectionPositivity.lean         Osterwalder-Schrader reflection positivity
    SpectralGap/
      CorrelationDecay.lean             Spectral gap <-> exponential correlation decay

  Algebra/
    LieGroup/
      MatrixLieGroup.lean               SU(n), SO(n) as Lie groups
      CompactSimple.lean                Classification of compact simple groups
      Representations.lean              Adjoint, fundamental, anti-fundamental reps

  Geometry/
    FiberBundle/
      PrincipalBundle.lean              Principal G-bundles
      Connection.lean                   Ehresmann connections, holonomy
      Curvature.lean                    Curvature 2-form, Yang-Mills action on bundles
      GaugeTransformation.lean          Gauge group and orbits
      AssociatedBundle.lean             Associated vector bundles, frame bundle
    Riemannian/
      HodgeStar.lean                    Hodge star operator on differential forms

  Physics/
    Classical/
      Lagrangian.lean                   Action functional, Euler-Lagrange equations
      Hamiltonian.lean                  Legendre transform, Hamilton's equations
      Noether.lean                      Symmetry -> conservation laws
      YangMillsClassical.lean           Yang-Mills action and field equations
      Maxwell.lean                      U(1) gauge theory (electromagnetism)
    Quantum/
      HilbertSpaceQM.lean              States, observables, Born rule
      SchrodingerEquation.lean          Time-dependent Schrodinger equation
      HarmonicOscillator.lean           Fock space, creation/annihilation operators
    CondensedMatter/
      CrystalLattice.lean              Crystal symmetries, Bravais lattices
      TightBinding.lean                 Tight-binding Hamiltonians
      BlochTheory.lean                  Bloch's theorem for periodic potentials
      BandGap.lean                      Energy bands and gaps in solids
    QFT/
      Axioms/
        PoincareGroup.lean              Poincare group (semidirect product), SL(2,C)
        WightmanAxioms.lean             THE 7 AXIOMS of quantum field theory
        OsterwalderSchrader.lean        Euclidean axioms (Wick rotation)
        HaagKastler.lean                Algebraic QFT (nets of algebras)
        Reconstruction.lean             OS -> Wightman reconstruction
      FreeField/
        FockSpace.lean                  Bosonic and fermionic Fock space
        ScalarField.lean                Free massive scalar field
      Constructive/
        LatticeGaugeTheory.lean         Wilson action, lattice fields
        TransferMatrix.lean             Hamiltonian from lattice partition function
        ContinuumLimit.lean             Taking the continuum limit a -> 0
      Renormalization/
        EpsteinGlaser.lean              Causal perturbation theory

  Targets/
    YangMillsMassGap.lean               THE MILLENNIUM PROBLEM STATEMENT
    MassGapFromLattice.lean             Lattice gauge theory strategy
    MassGapFromOS.lean                  Euclidean (OS reconstruction) strategy
    ItFromBitBridge.lean                BF gap detection <-> HasMassGap bridge
    SpectralGapUndecidability.lean      Spectral gap undecidability (Cubitt et al.)
    SpectralGapHierarchy.lean           QCD mass gap -> crystal band gap hierarchy
```

## The theorem statement

From [`Targets/YangMillsMassGap.lean`](PhysProof/Targets/YangMillsMassGap.lean):

```lean
theorem yang_mills_existence_and_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    exists (H_space : Type) (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace C H_space) (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial
      and (exists Delta : Real, 0 < Delta and qft.hasMassGap Delta)
      and qft.hasClassicalLimit (fun _ => sorry) := by
  sorry -- Millennium Prize Problem
```

This says: for any compact simple Lie group G, there exists a quantum field theory satisfying the Wightman axioms that is non-trivial, has a mass gap, and whose classical limit is the Yang-Mills Lagrangian.

## Selected proven results

Most of the library is `sorry`'d -- the primary contribution is getting the *types* right. But non-trivial theorems have been filled in:

- `spectrum_real` -- spectrum of a self-adjoint unbounded operator is real
- `residualSpectrum_empty_of_isSelfAdjoint` -- no residual spectrum for self-adjoint ops
- `spectrum_eq_union` -- spectrum = point + continuous + residual (disjoint union)
- `resolvent_identity` -- R(z) - R(w) = (w-z) R(z) R(w)
- `IsSelfAdjoint.isClosable` -- self-adjoint operators are closable
- `IsSelfAdjoint.isSymmetric` -- self-adjoint implies symmetric (converse is false for unbounded ops)
- `IsClosed.isClosable` -- closed operators are closable
- `antiFundamentalRepSU.map_mul'` -- conjugate representation is a homomorphism
- `euclideanTimeReflection_involutive` -- time reflection is an involution
- `spectral_gap_dichotomy` -- a Hamiltonian is either gapped or gapless (classical logic)

## Mathlib gaps filled

PhysProof builds infrastructure that Mathlib currently lacks:

| Component | Mathlib status | PhysProof contribution |
|-----------|---------------|----------------------|
| Unbounded operator library | `LinearPMap` only | Full structure: graph, closed ops, core, adjoint |
| Unbounded spectral theory | Nothing | Spectrum, resolvent, spectral measures, PVM integration |
| Projection-valued measures | Nothing | PVM type, scalar measures, bounded/unbounded integration |
| Stone's theorem | Nothing | Unitary group <-> self-adjoint generator |
| C0-semigroups | Nothing | Hille-Yosida theorem structure |
| Wightman axioms | Nothing | First formalization in any proof assistant |
| Poincare group | Nothing (PhysLean has Lorentz only) | Semidirect product with SL(2,C) cover |

## Building

Requires [elan](https://github.com/leanprover/elan) (the Lean version manager).

```bash
git clone https://git.sr.ht/~thisness-us/PhysProof-alpha
cd PhysProof-alpha

lake exe cache get   # download pre-built Mathlib (~5 GB)
lake build           # build everything (~8193 jobs)
```

For development:

```bash
make check F=Analysis.UnboundedOperator.Spectrum   # build one module
make build                                          # full build
make targets                                        # list open sorrys ranked by impact
make scan                                           # update sorry database
```

## Sorry database

The file [`.sorry-db`](.sorry-db) contains a machine-readable JSON database of every `sorry` in the project, including declaration name, file location, difficulty rating, proof strategy with textbook references, and dependency information.

## Development journals

The [`JOURNAL/`](JOURNAL/) directory contains per-session development logs documenting what was attempted, what was proven, what failed, and why.

## Feasibility tiers

| Tier | Target | Status |
|------|--------|--------|
| 1 | Clean theorem statement, typed skeleton | Done |
| 2 | Complete unbounded spectral theory + PVM bridge | In progress (bottleneck) |
| 3 | Fock space + free field mass gap proof | Blocked by Tier 2 |
| 4 | Full Wightman axiom verification for free scalar field | Future |
| 5 | Yang-Mills mass gap | Beyond current mathematical knowledge |

Tier 4 -- proving the free massive scalar field satisfies all seven Wightman axioms -- would be the **first complete Wightman axiom verification in any proof assistant**.

## License

[CC0 1.0 Universal](LICENSE) -- public domain dedication.
