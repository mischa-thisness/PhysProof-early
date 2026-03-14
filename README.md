# PhysProof

**Formalizing foundational physics in computational type theory toward a tractable, constructive "it from bit"**

PhysProof is a [Lean 4](https://lean-lang.org/) + [Mathlib](https://leanprover-community.github.io/mathlib4_docs/) library that builds the mathematical infrastructure needed to formally state the [Yang-Mills existence and mass gap problem](https://www.claymath.org/millennium/yang-mills-the-maths-gap/) — one of the seven Clay Millennium Prize Problems.

Every definition typechecks. Every `sorry` is a precisely typed hole documenting exactly what remains to be proven. The typed `sorry` is a feature, not a bug: it tells the type checker (and the world) the exact shape of what's missing.

## Why this matters

No proof assistant has ever formalized:

- **The Wightman axioms** — the mathematical foundation of quantum field theory
- **The Yang-Mills mass gap theorem statement** — the precise claim that earns a Millennium Prize
- **Unbounded operator spectral theory** — the backbone of quantum mechanics, absent from Mathlib

PhysProof does all three. Even the `sorry`'d skeleton is a scientific contribution: it provides the first machine-checked verification that these mathematical structures compose correctly across 7,000 lines of type-checked Lean 4.

## Project status

| Metric | Value |
|--------|-------|
| Lean source files | 35 |
| Lines of Lean | 6,980 |
| Definitions & structures | 256 |
| Theorems & lemmas | 131 |
| Open sorrys | 183 (precisely typed) |
| Development sessions | 10 |
| Build status | Clean (`lake build` succeeds) |
| Lean version | 4.29.0-rc6 |
| Mathlib | v4.29.0-rc6 |

## Architecture

PhysProof is organized into three parallel development tracks that converge at the Wightman axioms:

```
Track A — Analysis (spectral theory for quantum mechanics)
  Unbounded Operators --> Adjoint --> Spectrum --> PVM Bridge --> Spectral Theorem --> Stone's Theorem

Track B — Geometry (gauge theory for Yang-Mills)
  Matrix Lie Groups --> Compact Simple --> Principal Bundles --> Connections --> Curvature --> YM Action

Track C — Prerequisites (quantum field theory foundations)
  Poincare Group + Operator-Valued Distributions
                                                    \
                                                     +--> Wightman Axioms
                                                     |       |
                                                     |    Free Scalar Field (mass gap = m)
                                                     |
                                                     +--> Yang-Mills Mass Gap (Millennium Problem)
```

**Key dependency fact:** The free field (Phase 4) does *not* depend on geometry. It goes directly from spectral theory to Fock space to field operators. Track B feeds only into the final Yang-Mills theorem statement.

## Source tree

```
PhysProof/
  Foundations/
    Units.lean                    Dimensional analysis type system
    PhysicalConstants.lean        Typed physical constants (hbar, c, G)
    Convention.lean               Metric signature, index conventions

  Analysis/
    UnboundedOperator/
      Basic.lean                  Unbounded operators, closed ops, graph, core
      Adjoint.lean                Adjoint operator, self-adjointness
      Spectrum.lean               Resolvent, spectrum (real for self-adjoint -- PROVEN)
      SpectralMeasure.lean        Projection-valued measures
      SpectralTheorem.lean        T = integral of lambda dE(lambda)
      StonesTheorem.lean          U(t) = exp(-iHt)
      Semigroup.lean              C0-semigroups, Hille-Yosida

  Algebra/
    LieGroup/
      MatrixLieGroup.lean         SU(n), SO(n) as Lie groups
      CompactSimple.lean          Classification of compact simple groups
      Representations.lean        Adjoint and fundamental representations

  Geometry/
    FiberBundle/
      PrincipalBundle.lean        Principal G-bundles
      Connection.lean             Ehresmann connections
      Curvature.lean              Curvature 2-form, field strength
      GaugeTransformation.lean    Gauge group and orbits
      AssociatedBundle.lean       Associated vector bundles

  Physics/
    Classical/
      Lagrangian.lean             Action functional, Euler-Lagrange equations
      Hamiltonian.lean            Legendre transform, Hamilton's equations
      Noether.lean                Symmetry --> conservation laws
      YangMillsClassical.lean     Yang-Mills action and field equations
      Maxwell.lean                U(1) gauge theory (electromagnetism)

    Quantum/
      HilbertSpaceQM.lean         States, observables, Born rule
      SchrodingerEquation.lean     i*hbar*d_psi/dt = H*psi
      HarmonicOscillator.lean     Fock space, creation/annihilation operators

    QFT/
      Axioms/
        WightmanAxioms.lean       THE 7 AXIOMS of quantum field theory
        OsterwalderSchrader.lean   Euclidean axioms (Wick rotation)
        HaagKastler.lean          Algebraic QFT (nets of algebras)
        Reconstruction.lean       Osterwalder-Schrader --> Wightman

      FreeField/
        ScalarField.lean          Free massive scalar field
        FockSpace.lean            Bosonic/fermionic Fock space

  Targets/
    YangMillsMassGap.lean         THE MILLENNIUM PROBLEM STATEMENT
    MassGapFromLattice.lean       Lattice gauge theory strategy
    MassGapFromOS.lean            Euclidean (OS reconstruction) strategy
```

## The theorem statement

The heart of the project, from [`Targets/YangMillsMassGap.lean`](PhysProof/Targets/YangMillsMassGap.lean):

```lean
theorem yang_mills_existence_and_mass_gap
    (G : Type*) [CompactSimpleLieGroup G] :
    exists (QFT : WightmanTheory (yangMillsFieldContent G)),
      QFT.isNontrivial
      and (exists Delta : Real, QFT.hasMassGap Delta)
      and QFT.hasClassicalLimit (yangMillsAction (G := G)) := by
  sorry -- Millennium Prize Problem
```

This says: for any compact simple Lie group G, there exists a quantum field theory satisfying the Wightman axioms that is non-trivial, has a mass gap, and whose classical limit is the Yang-Mills Lagrangian.

## What's been proven

Most of the library is `sorry`'d — the primary contribution at this stage is getting the *types* right. But several non-trivial theorems have been filled in:

- **`spectrum_real`** — The spectrum of a self-adjoint unbounded operator is contained in the real line
- **`residualSpectrum_empty_of_isSelfAdjoint`** — Self-adjoint operators have no residual spectrum
- **`IsSymmetric.shiftByScalar_injective`** — Resolvent injectivity estimates
- **`IsSelfAdjoint.isClosable`** — Self-adjoint operators are closable
- **`IsSelfAdjoint.isSymmetric`** — Self-adjoint implies symmetric (the converse is famously false for unbounded operators)
- **`IsClosed.isClosable`** — Closed operators are closable

## Mathlib gaps this project fills

PhysProof builds infrastructure that Mathlib currently lacks:

| Component | Mathlib status | PhysProof contribution |
|-----------|---------------|----------------------|
| Unbounded operator library | `LinearPMap` only | Full structure with graph, closed ops, core |
| Unbounded spectral theory | Nothing | Spectrum, resolvent, spectral measures |
| Projection-valued measures | Nothing | PVM type and integration |
| Stone's theorem | Nothing | Unitary group <--> self-adjoint generator |
| C0-semigroups | Nothing | Hille-Yosida theorem structure |
| Wightman axioms | Nothing | First formalization in any proof assistant |
| Principal G-bundles | 1 stalled PR | Standalone structure with gauge group |

## Building

Requires [elan](https://github.com/leanprover/elan) (the Lean version manager).

```bash
# Clone
git clone https://git.sr.ht/~thisness-us/PhysProof-alpha
cd PhysProof-alpha

# Download pre-built Mathlib (compiling from source takes hours)
lake update
lake exe cache get

# Build everything
lake build
```

For single-file iteration during development:

```bash
# Build one module
make check F=Analysis.UnboundedOperator.Spectrum

# Full build with error analysis
make build

# List all open sorrys ranked by impact
make targets
```

## Sorry database

The file [`.sorry-db`](.sorry-db) contains a machine-readable JSON database of every `sorry` in the project, including:

- **Declaration name** and parent theorem
- **File location** and line number
- **Difficulty rating** (easy / medium / hard / very-hard / millennium)
- **Proof strategy** — textbook references and known approaches
- **Dependencies** — which sorrys block which

This serves as a structured "help wanted" board for contributors.

## Development journals

The [`JOURNAL/`](JOURNAL/) directory contains per-session development logs documenting what was attempted, what was proven, what failed, and why. [`JOURNAL/lessons-learned.md`](JOURNAL/lessons-learned.md) accumulates cross-session insights about Lean 4, Mathlib patterns, and physics formalization gotchas.

## Feasibility tiers

| Tier | Target | Feasibility |
|------|--------|------------|
| 1 | Clean theorem statement, fix type issues, build Poincare group | Weeks |
| 2 | Complete unbounded spectral theory + Fock space + free field mass gap | Months |
| 3 | Full Wightman axiom verification for free scalar field | 6-12 months |
| 4 | Yang-Mills mass gap | Beyond current mathematical knowledge |

Tier 3 — proving the free massive scalar field satisfies all seven Wightman axioms — would be the **first complete Wightman axiom verification in any proof assistant**. This is the near-term research target.

## References

- **Reed & Simon**, *Methods of Modern Mathematical Physics*, Vol. I-IV — unbounded operators, spectral theory
- **Glimm & Jaffe**, *Quantum Physics: A Functional Integral Point of View* — constructive QFT
- **Streater & Wightman**, *PCT, Spin and Statistics, and All That* — the original Wightman axioms
- **Haag**, *Local Quantum Physics* — algebraic QFT, Haag-Kastler axioms
- **Nakahara**, *Geometry, Topology and Physics* — fiber bundles, gauge theory
- **Jaffe & Witten** (2000), *Quantum Yang-Mills Theory* — official Clay problem statement
- **Balaban** (1984-1989), lattice gauge theory UV stability — deepest progress toward the mass gap
- **Tooby-Smith** (2024), *PhysLean* — Lean 4 formalization of physics (index notation, no axiomatic QFT)

## Related projects

- [Mathlib](https://leanprover-community.github.io/mathlib4_docs/) — Lean 4 mathematics library
- [PhysLean](https://physlean.com/) — Physics formalization in Lean 4 (particle physics, index notation)
- [Lean Zulip](https://leanprover.zulipchat.com/) — Lean community chat

## License

Apache 2.0. Contributions welcome.
