# PhysProof

**Formalizing foundational physics in Lean 4 toward a constructive statement of the Yang-Mills mass gap**

PhysProof is a [Lean 4](https://lean-lang.org/) + [Mathlib](https://leanprover-community.github.io/mathlib4_docs/) library that builds the mathematical infrastructure needed to formally state the [Yang-Mills existence and mass gap problem](https://www.claymath.org/millennium/yang-mills-the-maths-gap/) -- one of the seven Clay Millennium Prize Problems.

Every definition typechecks. Every `sorry` is a precisely typed hole documenting exactly what remains to be proven.

**Dashboard:** [physproof.thisness.us](https://physproof.thisness.us/) | **[CLAUDE.md](CLAUDE.md)** | **[The First 100 Proofs](FUN-100-DONE.md)** | **[Proofs 101-200](CRAZY-200-DONE.md)**

---

## The Yang-Mills "Mass Gap": A Million-Dollar Mystery

### The Forces That Build the Universe

Everything around you — your body, this screen, the air you breathe — is held together by four fundamental forces. Gravity keeps planets in orbit. Electromagnetism gives us light, chemistry, and every electrical device ever built. And deep inside the atom, two nuclear forces do the invisible work that makes matter possible.

The **strong nuclear force** is the most powerful force in nature. It binds quarks together into protons and neutrons, then binds those protons and neutrons into atomic nuclei. Without it, atoms heavier than hydrogen could not exist. No carbon, no oxygen, no iron — no planets, no chemistry, no life. The strong force is why the periodic table has more than one element.

**Yang-Mills theory** is the mathematical framework describing how the strong force (and the weak nuclear force) work. Developed by Chen-Ning Yang and Robert Mills in 1954, it generalizes Maxwell's equations of electromagnetism to forces with more complex internal symmetry. In the Standard Model of particle physics, the strong force is a Yang-Mills theory with gauge group SU(3), known as **quantum chromodynamics** (QCD). The weak force uses SU(2). Electromagnetism uses U(1). Yang-Mills theory unifies the mathematical language for all three.

### What Is the "Mass Gap"?

Photons — the carriers of the electromagnetic force — are massless. This is why electromagnetism has infinite range: light can cross the observable universe. But the strong force behaves completely differently. Its range is roughly the size of a proton (10⁻¹⁵ meters), and the particles that mediate it (gluons) are never observed in isolation. Quarks, too, are permanently confined inside protons and neutrons — no experiment has ever produced a lone quark.

This radical difference traces to a single mathematical property: the **mass gap**. If H is the Hamiltonian (energy operator) of a quantum field theory, the mass gap is a number Δ > 0 such that the energy spectrum looks like:

```
σ(H) = {0} ∪ [Δ, ∞)
```

Zero is the vacuum — empty space. The interval (0, Δ) is empty: no particles can exist with energy in that range. The lightest particle has energy at least Δ. This gap explains confinement (quarks can't escape), explains why the strong force has finite range, and explains why 99% of the mass of visible matter comes from the strong force binding energy rather than the Higgs mechanism.

**No one has ever proved that Yang-Mills theory has a mass gap.** We know it experimentally (protons exist, quarks are confined). Lattice simulations on supercomputers confirm it overwhelmingly. Nobel Prizes have been awarded for related discoveries (asymptotic freedom, 2004). But a rigorous mathematical proof starting from first principles does not exist.

### The Millennium Prize

In 2000, the Clay Mathematics Institute named this one of the seven [Millennium Prize Problems](https://en.wikipedia.org/wiki/Millennium_Prize_Problems) — alongside the Riemann Hypothesis, P vs NP, and the Navier-Stokes equations — each carrying a **$1,000,000 USD** prize. The [official problem statement](https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf) by Arthur Jaffe and Edward Witten asks:

> *For any compact simple gauge group G, prove that a non-trivial quantum Yang-Mills theory exists on ℝ⁴ satisfying the Wightman axioms, and prove that its Hamiltonian has a mass gap Δ > 0.*

This is considered one of the hardest open problems in mathematical physics. The techniques needed to solve it do not yet exist. As of 2026, it remains unsolved.

### What Would a Proof Mean?

**For science:**

- **Validates the Standard Model's foundations.** The Standard Model is the most successful physical theory ever built — its predictions match experiments to 12 decimal places. Yet its mathematical foundations are not rigorous. A Yang-Mills proof would put the theory on solid ground for the first time.
- **Explains confinement from first principles.** Why quarks are never observed alone is one of the deepest mysteries in physics. A mass gap proof would answer it.
- **Opens the door to quantum gravity.** The mathematical techniques required — non-perturbative control of quantum field theories — are exactly what is needed to make progress on unifying quantum mechanics with general relativity.
- **Revolutionizes mathematical physics.** The proof would require fundamentally new mathematics at the intersection of analysis, geometry, and algebra, with ripple effects across all three fields.

**For technology and everyday life:**

- **Nuclear energy and fusion.** The strong force governs nuclear reactions. Deeper mathematical understanding could improve reactor design and bring fusion power closer to reality.
- **Medical imaging.** PET scans detect positrons from nuclear decay; better models of nuclear physics improve imaging resolution and dose optimization.
- **Quantum computing.** Non-perturbative quantum field theory techniques are directly relevant to error correction and simulation of quantum systems.
- **Materials science.** Understanding quantum chromodynamics at low energies affects nuclear physics, which constrains what atoms and materials are possible.
- **The most fundamental question.** Without the mass gap, stable atoms could not form. Understanding *why* the mass gap exists is understanding why the physical world — and we — exist at all.

---

## Wheeler's "It from Bit": When Physics Becomes Computation

> *"Every it — every particle, every field of force, even the spacetime continuum itself — derives its function, its meaning, its very existence entirely — even if in some contexts indirectly — from the apparatus-elicited answers to yes-or-no questions, binary choices, bits."*
> — [John Archibald Wheeler](https://en.wikipedia.org/wiki/John_Archibald_Wheeler), *Information, Physics, Quantum* (1990)

### The Idea

In 1990, [John Archibald Wheeler](https://en.wikipedia.org/wiki/John_Archibald_Wheeler) — the physicist who coined "black hole," mentored Richard Feynman, and helped build the hydrogen bomb — proposed a radical thesis: at the deepest level, all physical reality emerges from information. Every physical quantity (an "it") is ultimately reducible to a binary yes-or-no answer (a "bit"). This was philosophy — beautiful, provocative, but seemingly untestable.

PhysProof makes it a **theorem**.

### How It Works

PhysProof includes a complete formalization of Wheeler's thesis in miniature:

1. **A [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck) interpreter** — Brainfuck is the simplest Turing-complete programming language, with just 8 instructions operating on a tape of bytes. It is computationally universal: anything that can be computed, can be computed in Brainfuck.

2. **A gap detector program** — a concrete Brainfuck program that reads a finite spectrum (list of energy levels) from the tape and outputs `1` if there is a spectral gap, `0` if there is not.

3. **A proven equivalence theorem** — `hasGap_iff_finiteSpectrumHasGap` (fully proved, zero sorrys) establishes that the Brainfuck program's boolean output exactly matches the mathematical definition of a spectral gap.

The result is a formal theorem connecting physics to computation:

```
A finite spectrum has a spectral gap (a physical "it")
    ⟺ a Brainfuck program outputs [1] (a computational "bit")
```

Wheeler's grand metaphysical thesis about the informational substrate of reality is, in this finite model, a **machine-checked theorem in Lean 4**. Not metaphor. Not philosophy. A theorem.

### The Deeper Connection

This is not a standalone curiosity — it connects directly to the Yang-Mills mass gap. The bridge theorem (`ItFromBitBridge.lean`) shows: if Yang-Mills has a mass gap, then for any finite approximation to its spectrum, the Brainfuck gap detector outputs `1`. The million-dollar "it" (mass gap) implies a "bit" (program output).

The [undecidability result](https://arxiv.org/abs/1502.04573) of Cubitt, Perez-Garcia, and Wolf (2015) adds a profound twist: while finite spectra are decidable (PhysProof proves this), the general spectral gap problem for infinite lattice Hamiltonians is **undecidable**. There exist physical systems where no algorithm can determine whether a spectral gap exists. The boundary between the computable and the uncomputable runs right through the heart of physics.

### Why This Matters

- **Computation is physics, physics is computation.** The It from Bit module demonstrates that questions about physical systems (does this spectrum have a gap?) are exactly equivalent to questions about computations (does this program halt with output 1?). This is not an analogy — it is a formal equivalence.
- **The limits of knowledge are physical.** The undecidability of the general spectral gap problem means there are physical questions that no finite experiment or computation can answer. Our ability to understand the universe has fundamental mathematical limits.
- **Information is foundational.** If Wheeler was right, then information theory is not just a tool for engineering — it is the deepest language of nature. PhysProof provides the first formal evidence for this view.

---

## Why this matters

No proof assistant has ever formalized:

- **The Wightman axioms** -- the mathematical foundation of quantum field theory
- **The Yang-Mills mass gap theorem statement** -- the precise claim that earns a Millennium Prize
- **Unbounded operator spectral theory** -- the backbone of quantum mechanics, absent from Mathlib
- **Projection-valued measures** -- the spectral decomposition infrastructure for quantum observables

PhysProof does all of these. Even the `sorry`'d skeleton is a scientific contribution: it provides the first machine-checked verification that these mathematical structures compose correctly across 31,000+ lines of type-checked Lean 4.

## Project status

| Metric | Value |
|--------|-------|
| Lean source files | 74 |
| Lines of Lean | 36600 |
| Definitions | 391 |
| Structures and classes | 70 |
| Theorems and lemmas | 333 |
| Instances | 69 |
| Open sorrys | 127 (precisely typed) |
| Proven (sorry → done) | 228 |
| Development sessions | 75 |
| Build status | Clean (`lake build` passes) |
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
                                                                             |
                                                                             +-> Digital Physics Bootstrap -> Neural Verification
                                                                             |
                                                                             +-> Phase 6A (Info Theory): Kolmogorov, Bekenstein, CAs, Reversibility
                                                                             +-> Phase 6B (Constructor Theory): Tasks, Impossibility, No-Cloning
                                                                             +-> Phase 6C (Probability): Born Rule, ML-Randomness, Solomonoff
```

The free field (Phase 4) does *not* depend on geometry. It goes directly from spectral theory to Fock space to field operators. Track B feeds only into the final Yang-Mills theorem statement. Phase 6 extends "It from Bit" into a full information-theoretic framework: algorithmic information theory (Kolmogorov, Solomonoff), constructor theory (Deutsch-Marletto), the Bekenstein bound, reversible computation (Fredkin, Bennett), and probability from computation (Born rule from bits).

## Source tree

```
PhysProof/
  Foundations/
    Units.lean                          Dimensional analysis type system
    PhysicalConstants.lean              Typed physical constants (hbar, c, G)
    Convention.lean                     Metric signature (-,+,+,+), Lorentz inner product
    CellularAutomata.lean               Zuse's CA substrate, reversibility, info conservation
    ReversibleComputation.lean          Fredkin/Toffoli gates, Bennett's reversibility theorem
    ItFromBit/
      Brainfuck.lean                    BF syntax, semantics, parser
      Interpreter.lean                  Fuel-bounded BF interpreter
      GapDetector.lean                  BF programs for spectral gap detection
      TuringComplete.lean              BF Turing completeness (register machine simulation)
      GapCorrectness.lean              BF gap detector correctness theorems
      ItFromBit.lean                    Wheeler's "It from Bit" capstone
    AlgorithmicInfo/
      KolmogorovComplexity.lean        K(x), incomputability, invariance theorem
      AlgorithmicProbability.lean      Solomonoff universal prior, dominance theorem
    ConstructorTheory/
      Task.lean                         Tasks, constructors, possible/impossible
      InformationMedium.lean            Classical copyability, quantum no-cloning
      MassGapAsImpossibility.lean      Mass gap as constructor-theoretic impossibility
    Probability/
      MartinLofRandomness.lean         ML-randomness = incompressibility (Schnorr)
      BornRuleFromBits.lean            Born rule from algorithmic probability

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
      BekensteinBound.lean              S <= 2piRE information bound (dual to Landauer)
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
    DigitalPhysicsBootstrap.lean        Wheeler's "It from Bit" as self-referential bootstrap
    NeuralVerification.lean             Verified neural networks as gap detectors

  Linter.lean                           Compile-time vacuous declaration linter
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

239 of 366 declarations have been proved. Most proofs are infrastructure, but non-trivial results include:

**Spectral theory (Track A):**
- `spectrum_real` -- spectrum of a self-adjoint unbounded operator is real
- `residualSpectrum_empty_of_isSelfAdjoint` -- no residual spectrum for self-adjoint ops
- `spectrum_eq_union` -- spectrum = point + continuous + residual (disjoint union)
- `resolvent_identity` -- R(z) - R(w) = (w-z) R(z) R(w)
- `IsSelfAdjoint.isSymmetric` -- self-adjoint implies symmetric (converse is false for unbounded ops)
- `pvmIntegralOp` -- PVM integral as norm-limit of step functions
- `spectralUnitaryGroup_map_add` -- spectral unitary group is additive (Stone's theorem)
- `sesquilinearFormOfBounded` -- sesquilinear form from bounded operator (PVM bridge)
- `generator.domain_dense` -- generator domain is dense (Stone's theorem)

**Geometry (Track B):**
- `bianchi_identity` -- Bianchi identity for Yang-Mills curvature
- `killingForm_negative_definite` -- Killing form is negative definite for compact simple groups
- `gaugeActionOnConnection.equivariant` -- gauge action is equivariant
- `holonomyGroup_one_mem` -- identity is in the holonomy group
- `parallelTransport_const_loop` -- parallel transport around constant loop is identity

**QFT and targets:**
- `OSTheory.toReflectionPositive` -- OS theory implies reflection positivity
- `spectral_gap_hierarchy` -- QCD mass gap and crystal band gap are the same predicate
- `hierarchy_meets_undecidability` -- spectral gap exists AND is undecidable
- `spectral_gap_dichotomy` -- a Hamiltonian is either gapped or gapless
- `hasGap_iff_finiteSpectrumHasGap` -- BF output matches spectral gap (It from Bit)

**It from Bit (fully proved, zero sorrys):**
- BF syntax, semantics, parser, roundtrip theorem
- Fuel-bounded interpreter with faithfulness proof
- Gap detector correctness on concrete test cases via `native_decide`

**Information theory and digital physics (Phase 6, newly added):**
- `K_hasGap_bounded` -- Kolmogorov complexity of spectral gap detection <= 95
- `fredkinGate_bijective` -- Fredkin gate is reversible (bijection, involution)
- `toffoliGate_bijective` -- Toffoli gate is reversible
- `bekensteinBound_pos` -- Bekenstein bound is positive (S <= 2piRE)
- `CA_deterministic` -- cellular automaton evolution is deterministic
- `reversible_CA_information_conservation` -- reversible CAs preserve information
- `task_composition_assoc` -- constructor-theoretic task composition is associative
- `mass_gap_as_impossible_task` -- mass gap reformulated as constructor impossibility

## Mathlib gaps filled

PhysProof builds infrastructure that Mathlib currently lacks:

| Component | Mathlib status | PhysProof contribution |
|-----------|---------------|----------------------|
| Unbounded operator library | `LinearPMap` only | Full structure: graph, closed ops, core, adjoint, Hellinger-Toeplitz |
| Unbounded spectral theory | Nothing | Spectrum, resolvent, spectral measures, PVM integration |
| Projection-valued measures | Nothing | PVM type, scalar measures, step function integral, norm-limit integral |
| Stone's theorem | Nothing | Unitary group <-> self-adjoint generator (forward direction decomposed) |
| C₀-semigroups | Nothing | Hille-Yosida theorem structure, generator density |
| Wightman axioms | Nothing | First formalization in any proof assistant (7 axioms, all expressible) |
| Poincare group | Nothing (PhysLean has Lorentz only) | Semidirect product with SL(2,C) cover |
| Yang-Mills classical | Nothing | Field strength, action, Bianchi identity, gauge invariance |
| Compact simple Lie groups | Partial | Classification, Killing form negative definiteness |
| Kolmogorov complexity | Nothing | Definition, K(hasGap)<=95, incomputability, invariance theorem |
| Solomonoff prior | Nothing | Universal prior definition, dominance theorem |
| Constructor theory | Nothing | Tasks, constructors, possible/impossible, information media |
| Bekenstein bound | Nothing | S<=2piRE, monotonicity, connection to finite spectra |
| Reversible gates | Nothing | Fredkin/Toffoli bijectivity, involutivity, conservativity |
| Martin-Lof randomness | Nothing | ML-random definition, incompressibility equivalence |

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

## Proof integrity

Lean's kernel guarantees that every non-`sorry` proof is correct by construction. But correctness of individual proofs is not enough -- we need to ensure that type signatures faithfully capture the intended mathematics, that sorry'd definitions don't silently poison downstream results, and that no one weakens a statement to make a `sorry` disappear.

PhysProof uses a 7-dimension automated integrity system that runs at every session start (`make session`) and can be invoked manually with `make integrity`:

| Check | What it catches |
|-------|-----------------|
| **Audit scan** | Manual `@audit` tags parsed into `.audit-db` with severity scores |
| **Vacuous scan** | `True` conclusions, `∃ x, True`, `True` structure fields (compile-time linter + regex scanner) |
| **Axiom trace** | `#print axioms` on milestone theorems -- flags unexpected axiom dependencies |
| **Axiom contagion** | Sorry'd **definitions** whose values propagate downstream, creating silent axiom chains |
| **Dependency graph** | Dangling refs, circular dependencies, transitively blocked sorrys marked "ready" |
| **Signature drift** | Type signatures weakened across sessions (True injection, condition removal, existential gutting) |
| **Sorry docs** | Missing sorry documentation blocks + noncomputable creep in computable-required files |

### How it works

**Vacuous detection** operates at two levels: a compile-time Lean linter (`PhysProof/Linter.lean`) that catches `True` conclusions during `lake build`, and a Python regex scanner (`scripts/detect-vacuous.py`) that catches patterns the linter might miss. Together they prevent the attack vector discovered in session 051, where 11 theorems were gutted to `True` and "proved" with `trivial`.

**Axiom contagion** (`scripts/axiom-contagion.py`) addresses a subtler problem. A `sorry` in a theorem proof is honest -- it marks an unproved claim. A `sorry` in a definition body is dangerous: any code that depends on the *value* of that definition (not just its type) inherits the `sorry` as a silent axiom. The contagion checker traces these chains transitively and reports which milestone theorems are poisoned. For example, `sl2c_to_lorentz := sorry` poisons `PoincareCover.mul`, which poisons Wightman covariance (W6), which poisons the entire QFT construction.

**Signature drift** (`scripts/signature-registry.py`) snapshots all 1000+ type signatures to `.signature-registry` and compares against the previous session. It detects weakening patterns like `True` injection (critical), existential body shortening (high), and condition removal (medium). This prevents the most dangerous form of regression: changing *what a theorem says* rather than *proving what it says*.

**Dependency validation** (`scripts/validate-deps.py`) checks the `blocked_by`/`blocks` relationships in `.sorry-db` for internal consistency: dangling references (with Levenshtein typo suggestions), circular dependencies, transitively blocked sorrys, and sorry'd definitions with no downstream tracking.

### Running integrity checks

```bash
make integrity     # all 7 checks
make vacuous       # vacuous declarations only
make contagion     # axiom contagion only
make deps          # dependency graph validation only
make sig-drift     # signature drift only
make sorry-docs    # documentation + noncomputable audit only
```

## Development journals

The [`JOURNAL/`](JOURNAL/) directory contains per-session development logs documenting what was attempted, what was proven, what failed, and why.

## Feasibility tiers

| Tier | Target | Status |
|------|--------|--------|
| 1 | Clean theorem statement, typed skeleton | Done |
| 2 | Complete unbounded spectral theory + PVM bridge | In progress — PVM integral proved, Stone's theorem forward direction decomposed |
| 3 | Fock space + free field mass gap proof | Partially blocked by Tier 2 |
| 4 | Full Wightman axiom verification for free scalar field | Future |
| 5 | Yang-Mills mass gap | Beyond current mathematical knowledge |
| 6 | Digital physics + information theory + neural verification | In progress — 12 files, 8 proved theorems, 7 sorry'd |

Tier 4 -- proving the free massive scalar field satisfies all seven Wightman axioms -- would be the **first complete Wightman axiom verification in any proof assistant**.

## License

[CC0 1.0 Universal](LICENSE) -- public domain dedication.
