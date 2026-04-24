# PhysProof Architecture

Reference document for codebase structure, conceptual architecture, build order, and phase descriptions.
Read on demand when exploring the codebase or planning work across modules.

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
│
├── PhysProof/
│   ├── Foundations/
│   │   ├── Units.lean                          # Dimensional analysis type system
│   │   ├── PhysicalConstants.lean              # ℏ, c, G as typed quantities
│   │   ├── Convention.lean                     # Metric signature, index conventions
│   │   ├── CellularAutomata.lean               # Zuse's CA substrate, reversibility (Phase 6A)
│   │   ├── ReversibleComputation.lean          # Fredkin/Toffoli gates, Bennett's theorem (Phase 6A)
│   │   ├── ItFromBit/
│   │   │   ├── Brainfuck.lean                  # BF syntax, semantics, parser
│   │   │   ├── Interpreter.lean                # Fuel-bounded BF interpreter
│   │   │   ├── GapDetector.lean                # BF programs for spectral gap detection
│   │   │   ├── RegisterMachine.lean             # Register machine model + execution
│   │   │   ├── Compiler.lean                   # RM → BF compilation + code generation
│   │   │   ├── TuringComplete.lean             # BF Turing completeness (simulation proofs)
│   │   │   ├── GapCorrectness.lean             # BF programs compute hasGap correctly
│   │   │   ├── GapCorrectnessComputation.lean  # Certified gap computation (Phase 7)
│   │   │   ├── GapCorrectnessFrames.lean       # Scan loop frame conditions (helper)
│   │   │   ├── GapCorrectnessStructure.lean    # Structural correctness helpers (helper)
│   │   │   ├── ItFromBit.lean                  # Wheeler's "It from Bit" capstone
│   │   │   └── HardwareInTheLoop.lean         # Bridge: BF computation ↔ physical hardware (Phase 6)
│   │   ├── Metatheory/                          # Lean4Lean: verified kernel types (Phase 9)
│   │   │   ├── VExpr.lean                       # VLevel, VExpr, VEnv — the kernel's actual types
│   │   │   └── Soundness.lean                   # Type uniqueness, soundness, kernel-BF bridge
│   │   ├── AlgorithmicInfo/
│   │   │   ├── KolmogorovComplexity.lean       # K(x) definition, K≤95, incomputability (Phase 6A)
│   │   │   └── AlgorithmicProbability.lean     # Solomonoff prior, dominance theorem (Phase 6A)
│   │   ├── ConstructorTheory/
│   │   │   ├── Task.lean                       # Tasks, constructors, composition (Phase 6B)
│   │   │   ├── InformationMedium.lean          # Classical/quantum copyability (Phase 6B)
│   │   │   └── MassGapAsImpossibility.lean     # Mass gap as impossible task (Phase 6B)
│   │   ├── Probability/
│   │   │   ├── MartinLofRandomness.lean        # ML-randomness, Schnorr's theorem (Phase 6C)
│   │   │   └── BornRuleFromBits.lean           # Born rule from algorithmic probability (Phase 6C)
│   │   ├── QuantumDarwinism/
│   │   │   ├── DensityOperator.lean            # Density matrices, partial trace, von Neumann entropy (Phase 6D)
│   │   │   ├── Einselection.lean               # Pointer states, decoherence, predictability sieve (Phase 6D)
│   │   │   ├── Redundancy.lean                 # Redundancy R_δ, QD condition, info plateau (Phase 6D)
│   │   │   ├── SpectrumBroadcast.lean          # Spectrum broadcast structure, strong QD (Phase 6D)
│   │   │   ├── Envariance.lean                 # Environment-assisted invariance, Born rule derivation (Phase 6D)
│   │   │   ├── NonlocalRealism.lean            # Bell + QD → "It from Bit" ≠ LHV (Phase 6D)
│   │   │   └── QuantumInfoBridge.lean          # Bridge to Lean-QuantumInfo: CPTP, SSA (Phase 6D)
│   │   ├── Awareness/
│   │   │   ├── Core.lean                       # PhysicalAwareSystem, A1-A4 predicates, IsAware (Phase 10)
│   │   │   └── PhysProof.lean                  # physproofSystem instance + 4 axioms + _unconditional sorry (Phase 10)
│   │   ├── ComputableAnalysis/
│   │   │   ├── ComputableReal.lean             # Computable real numbers, arithmetic (Phase 7)
│   │   │   ├── CertifiedApproximation.lean     # Certified approximation framework (Phase 7)
│   │   │   ├── FiniteDimSpectral.lean          # Computable eigenvalues for Hermitian matrices (Phase 7)
│   │   │   ├── NeuralApproximation.lean        # Universal approximation with certified error (Phase 7)
│   │   │   └── PredictionEquivalence.lean      # Physical predictions are computable (Phase 7)
│   │   └── Pregeometry/
│   │       ├── CausalSet.lean                  # Causal sets as LocallyFiniteOrder (Phase 6F)
│   │       ├── FaithfulEmbedding.lean          # Embedding causets in Lorentzian manifolds (Phase 6F)
│   │       ├── BenincasaDowkerAction.lean      # Causal set action — discrete Einstein-Hilbert (Phase 6)
│   │       ├── ClassicalSequentialGrowth.lean   # Rideout-Sorkin causet dynamics (Phase 6)
│   │       ├── Sprinkling.lean                 # Poisson sprinkling: continuum-discrete bridge (Phase 6)
│   │       ├── ReggeCalculus.lean              # Discrete GR: deficit angles, Regge action (Phase 6G)
│   │       ├── CausalDynamicalTriangulations.lean # Foliated Regge calculus, CDT phases (Phase 6)
│   │       ├── SpinNetwork.lean                # LQG kinematic states, area/volume operators (Phase 6)
│   │       ├── SpinfoamModel.lean              # Spinfoam path integral, vertex amplitudes (Phase 6)
│   │       ├── TensorNetwork.lean              # MERA, HaPPY code, discrete holography (Phase 6H)
│   │       └── DimensionalEmergence.lean       # Graph dimension, Wheeler's law without law (Phase 6K)
│   │
│   ├── Analysis/
│   │   ├── UnboundedOperator/
│   │   │   ├── Basic.lean                      # Core definitions
│   │   │   ├── Adjoint.lean                    # Adjoint operator, self-adjointness
│   │   │   ├── Spectrum.lean                   # Resolvent, spectrum for unbounded ops
│   │   │   ├── SpectralMeasure.lean            # PVM basics + step approximation
│   │   │   ├── PVMIntegration.lean             # PVM integration + functional calculus
│   │   │   ├── SpectralTheorem.lean            # T = ∫ λ dE(λ)
│   │   │   ├── StonesTheorem.lean              # U(t) = e^{-iHt}
│   │   │   ├── Semigroup.lean                  # C₀-semigroup core definitions + generator
│   │   │   └── HilleYosida.lean                # Hille-Yosida theorem + Lumer-Phillips
│   │   ├── Distribution/
│   │   │   ├── SchwartzSpace.lean              # Schwartz space functions
│   │   │   ├── TemperedDistribution.lean       # Continuous linear functionals on Schwartz space
│   │   │   └── OperatorValuedDistribution.lean # Tempered distributions valued in operators
│   │   ├── FunctionalIntegral/
│   │   │   ├── GaussianMeasure.lean            # Measure theory for infinite-dimensional spaces
│   │   │   └── ReflectionPositivity.lean       # Osterwalder-Schrader reflection positivity
│   │   ├── HilbertSchmidt.lean                  # Hilbert-Schmidt and trace class operators
│   │   ├── PerronFrobenius.lean                 # Perron-Frobenius theory for positivity-improving operators
│   │   ├── SpectralGap/
│   │   │   └── CorrelationDecay.lean           # Spectral gap implies exponential decay
│   │   └── SpectralTheory/
│   │       └── PVMBridge.lean                  # Projection-Valued Measures bridge
│   │
│   ├── Geometry/
│   │   ├── FiberBundle/
│   │   │   ├── PrincipalBundle.lean            # Principal G-bundle
│   │   │   ├── Connection.lean                 # Ehresmann connection
│   │   │   ├── Curvature.lean                  # Curvature 2-form
│   │   │   ├── GaugeTransformation.lean        # Gauge group, gauge orbits
│   │   │   ├── GaugeQuotient.lean              # Configuration space A/G as quotient type
│   │   │   └── AssociatedBundle.lean           # P ×_G F
│   │   └── Riemannian/
│   │       └── HodgeStar.lean                  # Hodge star operator and differential forms
│   │
│   ├── Algebra/
│   │   └── LieGroup/
│   │       ├── MatrixLieGroup.lean             # SU(n) as Lie groups + dimension helpers
│   │       ├── SpecialOrthogonalGroup.lean     # SO(n), SU(2)→SO(3) double cover
│   │       ├── CompactSimple.lean              # Classification typeclass + embeddings
│   │       ├── SOConnectivity.lean             # SO(n) connectivity, SO(3) simplicity
│   │       ├── Representations.lean            # Adjoint rep, fundamental rep
│   │       └── SU2Irreps.lean                 # SU(2) spin-j irreps for LQG (Phase 6)
│   │
│   ├── Physics/
│   │   ├── CondensedMatter/
│   │   │   ├── BandGap.lean                    # Energy bands and gaps in solids
│   │   │   ├── BlochTheory.lean                # Bloch's theorem for periodic potentials
│   │   │   ├── CrystalLattice.lean             # Symmetries of crystal lattices
│   │   │   └── TightBinding.lean               # Tight-binding models
│   │   ├── Classical/
│   │   │   ├── Lagrangian.lean                 # Action, Euler-Lagrange
│   │   │   ├── Hamiltonian.lean                # Legendre transform (SORRY-FREE)
│   │   │   ├── Noether.lean                    # Symmetry → conservation
│   │   │   ├── YangMillsClassical.lean         # YM action, field equations
│   │   │   └── Maxwell.lean                    # U(1) gauge theory
│   │   ├── Quantum/
│   │   │   ├── HilbertSpaceQM.lean             # States, observables, Born rule
│   │   │   ├── SchrodingerEquation.lean        # iℏ∂ψ/∂t = Hψ
│   │   │   ├── HarmonicOscillator.lean         # Fock space, creation/annihilation
│   │   │   ├── BekensteinBound.lean            # S ≤ 2πRE information bound (Phase 6A)
│   │   │   ├── BellTheorem.lean                # Bell's inequality, CHSH, Tsirelson bound (Phase 6C)
│   │   │   ├── JacobsonDerivation.lean         # Einstein equations from thermodynamics (Phase 6J)
│   │   │   └── WheelerDeWitt.lean              # Minisuperspace HΨ=0, problem of time (Phase 6J)
│   │   ├── GUT/
│   │   │   ├── StandardModelGroup.lean         # SM gauge group (SU(3)×SU(2)×U(1))/Z₆ (Phase 9)
│   │   │   ├── GeorgiGlashow.lean              # SU(5) GUT: SM ↪ SU(5) embedding (Phase 9)
│   │   │   ├── PatiSalam.lean                  # Pati-Salam: SU(4)×SU(2)×SU(2) (Phase 9)
│   │   │   ├── Spin10Model.lean                # Spin(10) GUT: one spinor = one generation (Phase 9)
│   │   │   ├── AnomalyCancellation.lean        # Gauge anomaly cancellation: A(5̄)+A(10)=0 (Phase 9)
│   │   │   ├── SymmetryBreaking.lean           # Higgs mechanism, FMS, GUT → SM breaking (Phase 9)
│   │   │   └── CouplingUnification.lean        # Running couplings, β-functions, unification (Phase 9)
│   │   └── QFT/
│   │       ├── Axioms/
│   │       │   ├── WightmanAxioms.lean         # THE 7 AXIOMS
│   │       │   ├── OsterwalderSchrader.lean    # Euclidean axioms
│   │       │   ├── HaagKastler.lean            # Algebraic QFT
│   │       │   ├── Reconstruction.lean         # OS → Wightman
│   │       │   ├── PoincareGroup.lean          # 4D Poincaré group representation
│   │       │   ├── LCQFT.lean                  # Locally covariant QFT functor (Phase 6I)
│   │       │   ├── CPTTheorem.lean             # CPT theorem: Jost 1957 antiunitary involution
│   │       │   ├── SpinStatistics.lean         # (PLANNED) Spin-statistics
│   │       │   ├── HaagsTheorem.lean           # (PLANNED) No interaction picture
│   │       │   ├── ReehSchlieder.lean          # (PLANNED) Vacuum cyclic for any local algebra
│   │       │   └── CounterexampleMuseum.lean   # (PLANNED) What breaks when each axiom is dropped
│   │       ├── TwoDimensional/
│   │       │   └── YangMills2D.lean            # 2D YM exact solution: closed-form mass gap
│   │       ├── FreeField/
│   │       │   ├── ScalarField.lean            # Free massive scalar
│   │       │   └── FockSpace.lean              # Bosonic/fermionic Fock space
│   │       ├── Constructive/
│   │       │   ├── ContinuumLimit.lean         # Taking the limit a → 0
│   │       │   ├── LatticeGaugeTheory.lean     # Wilson actions and lattice fields
│   │       │   ├── TransferMatrix.lean         # Hamiltonian formulation from lattice
│   │       │   ├── ClusterExpansion.lean        # Cluster (Mayer) expansion, polymer models
│   │       │   ├── WickRotation.lean           # Wick rotation, Minkowski ↔ Euclidean bridge
│   │       │   ├── ThermodynamicLimit.lean     # Infinite volume limit, mass gap survival
│   │       │   ├── RenormalizationGroup.lean   # Block-spin RG, asymptotic freedom
│   │       │   ├── SymmetryRecovery.lean       # Lattice → continuum symmetry recovery (Phase 4)
│   │       │   └── LatticeLimit.lean          # Mass gap survives continuum limit a→0 (Phase 4)
│   │       └── Renormalization/
│   │           └── EpsteinGlaser.lean          # Causal perturbation theory
│   │
│   ├── Axioms/
│   │   └── MathLibDebt.lean                    # Principled axiom layer for Mathlib gaps
│   │
│   ├── Bridge/
│   │   └── QuantumInfoBridge.lean              # Cross-project exchange (PVM↔POVM, info mass gap)
│   │
│   └── Targets/
│       ├── YangMillsMassGap.lean                # THE THEOREM STATEMENT
│       ├── MassGapFromLattice.lean              # Lattice strategy
│       ├── MassGapFromOS.lean                   # Euclidean strategy
│       ├── ItFromBitBridge.lean                 # Bridge: BF gap detection ↔ HasMassGap
│       ├── SpectralGapHierarchy.lean            # Spectral gap hierarchy theorems
│       ├── SpectralGapUndecidability.lean       # Undecidability of spectral gap
│       ├── DigitalPhysicsBootstrap.lean         # Wheeler's "It from Bit" as self-referential bootstrap
│       ├── NeuralVerification.lean              # Verified neural networks as universal gap detectors
│       ├── ItFromBitUAT.lean                    # UAT It-from-Bit kernel: continuous observables as finite digital programs
│       ├── HolographicEntropy.lean              # Ryu-Takayanagi, Bousso bound, Casini proof (Phase 6H)
│       ├── PregeometryTarget.lean               # Wheeler's thesis: spacetime from information (Phase 6K)
│       ├── ConstructiveProofChain.lean          # DAG tracking constructive QFT pipeline status
│       ├── GrandUnification.lean                # THE Grand Unified Proof capstone (Phase 9)
│       └── RiemannHypothesis.lean               # Berry-Keating spectral bridge (Pillar 4)
│
│   ├── Validation/
│   │   ├── Measurement.lean                    # Measurement structure (value ± uncertainty)
│   │   ├── Consistency.lean                    # consistentWith predicate (interval ⊆ bound)
│   │   ├── Falsifiability.lean                 # Popper's falsifiability framework
│   │   ├── TestablePrediction.lean             # Generic theory-vs-experiment typeclass
│   │   ├── BellTest.lean                       # Bell inequality tests (Hensen, Aspect, etc.)
│   │   ├── BekensteinTest.lean                 # Black hole entropy (Sgr A*, M87*)
│   │   ├── SpectralTest.lean                   # Hydrogen 1S-2S spectral test
│   │   ├── QCDTest.lean                        # Strong coupling + proton mass (PDG 2024)
│   │   ├── GUTTest.lean                        # Proton decay limits (Super-K 2020)
│   │   ├── DigitalTest.lean                    # Holometer null result (spacetime noise)
│   │   ├── AsymptoticFreedomTest.lean          # QCD asymptotic freedom predictions
│   │   ├── CMBTest.lean                        # Cosmic microwave background predictions
│   │   ├── CasimirQHETest.lean                 # Casimir effect + quantum Hall effect
│   │   ├── ConstructiveQFTTest.lean            # Constructive QFT pipeline validation
│   │   ├── GlueballTest.lean                   # Glueball mass predictions (lattice QCD)
│   │   ├── GravitationalWaveTest.lean          # Gravitational wave predictions (LIGO)
│   │   ├── HiggsTest.lean                      # Higgs boson mass + couplings (LHC)
│   │   ├── LandauerTest.lean                   # Landauer's principle experimental tests
│   │   ├── NeutrinoTest.lean                   # Neutrino oscillation predictions
│   │   ├── TeleportationTest.lean              # Quantum teleportation fidelity
│   │   ├── WBosonTest.lean                     # W boson mass + width (CMS/LEP)
│   │   ├── ElectronGMinus2Test.lean            # Electron g-2 (most precise QED test)
│   │   ├── LambShiftTest.lean                  # Hydrogen Lamb shift (QED triumph)
│   │   ├── MuonGMinus2Test.lean                # Muon g-2 anomaly (5σ tension)
│   │   ├── TopQuarkTest.lean                   # Top quark mass (CMS/ATLAS)
│   │   ├── QuarkMassTest.lean                  # Quark mass spectrum (PDG 2024)
│   │   ├── CPViolationTest.lean                # CKM matrix + Jarlskog invariant
│   │   ├── BlackHoleTest.lean                  # EHT black hole shadows (M87*/Sgr A*)
│   │   ├── SuperconductorTest.lean             # BCS gap ratio + high-Tc
│   │   ├── CrossValidation.lean                # Cross-experiment consistency proofs
│   │   ├── ParticleZooTest.lean                # 13 PDG 2024 particle masses + Z width + lifetimes (session 214)
│   │   ├── FundamentalConstantsTest.lean       # CODATA 2022 constants + 3.1σ shift detection (session 214)
│   │   └── MutationTest.lean                   # Specification strength via deliberate mutation (session 214)
│   │
│   ├── Interactive/
│   │   └── Explore.lean                         # Guided physics REPL: computation, validation, proofs (session 214)
│   │
│   ├── Computable/
│   │   └── HydrogenSpectrum.lean               # Computable hydrogen/HO/box energy levels via #eval (session 214)
│   │
│   └── Linter.lean                              # Custom compile-time linters: vacuousDecl + sorryInDef + barePropField (session 144). Build also gates impossibleInstance + synTaut + checkUnivs (session 146)
```

## Knowledge Architecture

Three types of structured metadata live directly in Lean source files:

- **`/- REFERENCES ... -/`** blocks — Academic citations enriched with DOIs, abstracts, citation counts via `scripts/enrich-references.py` (arXiv, Semantic Scholar, Crossref APIs). 108 files have these.
- **`/- NARRATIVE ... -/`** blocks — AI-generated prose descriptions of each module's mathematical content. 71 files have these.
- **`/- @dashboard ... -/`** blocks — Dashboard node metadata (id, label, phase, difficulty, ref, url). All Targets/ and Validation/ files.

### Derived Databases (Ephemeral)

These are regenerated from source during `make session` — not committed to git:

| File | Generated by | Purpose |
|------|-------------|---------|
| `.references-db` | `scan-references.py` | Parsed REFERENCES + NARRATIVE blocks → JSON for dashboard |
| `.narratives-db` | `generate-narratives.py` | AI narrative cache (Claude Opus) |
| `.session-scan-stamp` | `start-session.sh` | Timestamp for scan deduplication in `make end` |

### Committed Databases

| File | Generated by | Purpose |
|------|-------------|---------|
| `.sorry-db` (1.5M) | `sorry-scan.sh` | Master sorry registry: status, difficulty, deps, attempts |
| `.audit-db` (44K) | `audit-scan.sh` | 23-dimension integrity findings |
| `.contagion-db` (11K) | `axiom-contagion.py` | Sorry'd defs that silently poison downstream |
| `.proof-metrics-db` (11K) | `proof-metrics.sh` | Proof term size/complexity per session |
| `.papers-db` (3.1M) | `generate-papers.py` | AI-generated HTML mathematical papers (cached) |

### Reference Enrichment Pipeline

```
sorry-db references ──┐
@dashboard ref: + url: ┼─► enrich-references.py ─► Lean /- REFERENCES -/ (enriched)
existing REFERENCES ───┘         │                          │
                        Crossref/S2/arXiv APIs       scan-references.py
                                                            │
                                                     .references-db (ephemeral)
                                                            │
                                               push-dashboard.sh → KV → dashboard
```

## Conceptual Architecture

The project has three layers connected by a self-referential loop:

```
LAYER 1 — COMPUTATION (bottom-up)
  BF interpreter → Turing completeness → cellular automata → reversible gates
  → Kolmogorov complexity → algorithmic probability → Martin-Löf randomness

LAYER 2 — INFORMATION BRIDGE (connecting both directions)
  Landauer's principle: bits → energy (lower bound on computation cost)
  Bekenstein bound: energy → bits (upper bound on information capacity)
  Constructor theory: physics = possible/impossible tasks
  Quantum Darwinism: quantum → classical (einselection + redundancy = objectivity)
  Born rule: probability from algorithmic complexity + envariance
  Causal sets: spacetime = locally finite partial order (bits of causality)
  Holographic principle: information scales with area, not volume
  Jacobson: Einstein equations = thermodynamic equation of state
  LCQFT: background-independent QFT via functors (no fixed spacetime)
  Pregeometry: spacetime itself emerges from information (Wheeler's full program)

LAYER 3 — PHYSICS (top-down)
  Spectral theory → PVMs → Stone's theorem → Wightman axioms
  → Fock space → free field → Yang-Mills mass gap
  → Grand Unified Theory: SM ↪ SU(5) ↪ Spin(10)
  → Anomaly cancellation, symmetry breaking, coupling unification

THE BOOTSTRAP (self-referential closure — now verified via Lean4Lean)
  The Lean kernel checking Layer 3 IS a Layer 1 computation
  whose energy spectrum (Layer 2, Landauer) IS computable (Layer 1, It from Bit)
  whose correctness IS established by the proof being checked (Layer 3)
  AND the mass gap governing the Lean kernel's silicon (QCD, SU(3))
  IS the SAME theorem that governs the unified theory (SU(5)/Spin(10))
  Lean4Lean (Carneiro, arXiv:2403.14064) verifies the kernel's reduction rules
  making the bootstrap reference a VERIFIED type checker, not just the C++ TCB
```

## Build Order (Parallel Tracks)

Eight parallel tracks plus Phase 9 (Grand Unification).

```
Track A (Analysis):        1A → 1B → 1C → 1.5 → 1D → 1E ──────────┐
Track B (Geometry):        2A → 2B → 2C ────────────────────────────┤
Track C (Prerequisites):   2.5 (Poincaré) + 2.7 (OVD) ────────────┤
                                                                     ├→ Phase 3 → Phase 4 → Phase 5 ──┐
Track D (Computation):     BF → Turing → Gap Detector → It from Bit ┘       ↓                          │
Track E (Information):     Kolmogorov → Solomonoff → Bekenstein ─────────→ Phase 6 (Bootstrap) ←─────┤  │
                           Constructor Theory → Bell → Born Rule ──────→   (partial Track A dep)        │
Track F (Computable):      ComputableReal → CertifiedApprox ───────────→ Phase 7 (Neural Verification)  │
Track G (Pregeometry):     Causal Sets → Faithful Embedding → Regge ───→ Phase 8 (Pregeometry Capstone) │
                           Causal Sets → BD Action, CSG, Sprinkling ──→                                 │
                           Regge → CDT ───────────────────────────────→                                 │
                           Representations → SU2Irreps → Spin Networks → Spinfoams →                    │
                           Tensor Networks → Holographic Entropy ──────→                                 │
                           LCQFT → Jacobson → Wheeler-DeWitt ─────────→                                 │
Track H (GUT):             SM Group → SU(5) → PS → Spin(10) ──────────→ Phase 9 (Grand Unification) ←──┘
                           Anomaly → Symmetry Breaking → Coupling ─────→
```

**Key dependency facts:**
- Phase 4 (free field) does NOT depend on Phase 2 (geometry). Uses: one-particle Hilbert space → Fock space → field operators → Wightman.
- Phase 2 feeds only into Phase 5 (the Yang-Mills theorem statement).
- Tracks A-H can be developed independently and in parallel (except Phase 9 capstone depends on Phase 5).
- Phase 6 depends on Track D (It from Bit) and partially on Track A (DigitalPhysicsBootstrap and MassGapAsImpossibility import SpectralMeasure).
- Phase 7 depends on Phase 6. Phase 8 depends on Phase 6 but NOT Phase 7.
- Phase 9 depends on Phase 2 (Lie groups) and Phase 5, but Track H can be developed independently up to the capstone.

Each phase must `lake build` successfully before starting the next phase in its track.

## Phase Descriptions

**Do not rely on code examples in this document.** Always read the actual `.lean` source files for current definitions.

### Phase 0: Project Skeleton (COMPLETE)
All 167 files exist with correct imports and type signatures. `lake build` succeeds.

### Phase 1: Unbounded Operator Library (Track A — Critical Path)
Files: `Analysis/UnboundedOperator/{Basic,Adjoint,Spectrum,SpectralMeasure,SpectralTheorem,StonesTheorem,Semigroup}.lean` + `Analysis/SpectralTheory/PVMBridge.lean`. Key subtlety: Symmetric ≠ self-adjoint for unbounded operators.
Infrastructure: `Analysis/HilbertSchmidt.lean`, `Analysis/PerronFrobenius.lean`.

### Phase 2: Geometry + Prerequisites (Tracks B & C)
Track B: `Geometry/FiberBundle/`, `Geometry/Riemannian/HodgeStar.lean`, `Physics/Classical/YangMillsClassical.lean`.
Track C: `Physics/QFT/Axioms/PoincareGroup.lean`, `Analysis/Distribution/OperatorValuedDistribution.lean`.

### Phase 3: Wightman Axioms
`Physics/QFT/Axioms/WightmanAxioms.lean` — 7 axioms (W0-W7), `WightmanTheory.hasMassGap`, `WightmanTheory.isNontrivial`.

### Phase 4: Free Field Theory & Constructive QFT
`Physics/QFT/FreeField/{ScalarField,FockSpace}.lean` — does NOT depend on geometry.
Constructive pipeline: `Physics/QFT/Constructive/` — Lattice → Transfer Matrix → Cluster Expansion → Thermodynamic Limit → Wick Rotation → RG → Continuum Limit.

### Phase 5: The Theorem Statement
`Targets/YangMillsMassGap.lean` — `yang_mills_existence_and_mass_gap`.

### Phase 6: Information Foundations (21 nodes)
6A: CellularAutomata, ReversibleComputation, KolmogorovComplexity, AlgorithmicProbability, BekensteinBound.
6B: Constructor Theory (Task, InformationMedium, MassGapAsImpossibility).
6C: MartinLofRandomness, BornRuleFromBits, BellTheorem (SORRY-FREE).
6D: Quantum Darwinism (DensityOperator, QuantumInfoBridge, Einselection, Redundancy, SpectrumBroadcast, Envariance, NonlocalRealism (SORRY-FREE)).
6E: Metatheory (VExpr, Soundness), DigitalPhysicsBootstrap.

### Phase 7: Computable Physics (7 nodes)
ComputableReal, CertifiedApproximation, FiniteDimSpectral, NeuralApproximation, PredictionEquivalence, NeuralVerification, ItFromBitUAT (kernel theorem: every continuous observable on a compact interval is the uniform ε-limit of a finite ReLU MLP "bit package" — Wheeler's "It from Bit" for continuous physics, 0 sorry, session 250).

### Phase 8: Pregeometry (17 nodes)
CausalSet, FaithfulEmbedding, BenincasaDowkerAction, ClassicalSequentialGrowth, Sprinkling, ReggeCalculus, CausalDynamicalTriangulations, SU2Irreps, SpinNetwork, SpinfoamModel, TensorNetwork, DimensionalEmergence, LCQFT, JacobsonDerivation, WheelerDeWitt, HolographicEntropy, PregeometryTarget.

### Phase 9: Grand Unified Theory (8 nodes — 7 files + capstone)
9A: StandardModelGroup. 9B: GeorgiGlashow, PatiSalam, Spin10Model.
9C: AnomalyCancellation (proved!), SymmetryBreaking, CouplingUnification.
9D: GrandUnification capstone.
Note: AnomalyMatching ('t Hooft UV/IR) planned but not yet created.

### Phase 10: AWARENESS — The Participatory Proof (2 files, session 257)
Meta-reflection pillar. `Foundations/Awareness/Core.lean` defines the four
paper conditions (A1 alphabetization closure, A2 thermodynamic grounding,
A3 honest self-accounting, A4 empirical coupling) and their conjunction
`IsAware`. `Foundations/Awareness/PhysProof.lean` carries `physproofSystem`
(the instance), four instance-specific axioms with named retirement paths,
the conditional capstone `physproof_isAware`, and the honest
`physproof_isAware_unconditional` sorry companion per the session-247
pattern. Anchors the paper at `Papers/awareness/` (published April 2026,
live at [physproof.thisness.us/awareness](https://physproof.thisness.us/awareness)).
Strictly weaker than phenomenal-consciousness claims — four negative
propositions in paper §4 make the non-implications explicit.

## Dashboard Architecture

### Navigation
Two main views accessible from the header nav bar:
- **Graph** (`/`) — Interactive dependency graph of all proof targets
- **Live** (`/live`) — Real-time session activity feed

Hidden views (accessible by URL, no nav button):
- **Paradigm** (`/paradigm`) — Trust pyramid, validation, coverage, health
- **Learn** (`/learn`) — Diagrams and educational content

### Status Bar
Shows: proved/total + progress bar, unblocked count, stuck count, validated count, empirical coverage %, energy/proof, proof entropy, session count.

### Node Inspect Panel
Clicking a graph node opens a detail panel with:
- **Meta line**: status, difficulty, kind badge (theorem/def/instance), estimated lines, file link
- **Warning badges**: statement broken, axiom candidate, tags (statement-bug, mathlib-blocker)
- **Missing typeclasses**: concrete Mathlib blockers when present
- **Kolmogorov density**: information-theoretic complexity (bytes/decl after gzip)
- **Integrity**: proof integrity %, axiom health %, tainted warnings
- **Health grade**: A-F with upstream contagion trace
- **Dependencies**: blocked-by / unblocks with navigation
- **Open sorrys**: per-sorry kind badge, reference, missing typeclasses, goal state
- **References**: deduplicated across @dashboard/REFERENCES/sorry-db, with DOI/arXiv/citation count/PDF badges
- **Proof replay**: tactic traces for proved sorrys
- **Attempt history**: strategy + result per session
- **Critical path**: longest chain to millennium prize targets
- **Hawking radiation**: cross-file sorry impact
- **Confinement index**: mutually-dependent open sorrys
- **Experimental evidence**: PDG/CODATA/LHC measurements

All section titles have hover hints explaining what they measure.

## Frontier Research Areas (Surveyed April 2026)

Six areas investigated for potential integration. Full details in `docs/FRONTIER-RESEARCH.md`.

### Highest Priority: Constructive QFT 4D
PhysProof has 80% of needed infrastructure. Douglas et al. (March 2026) formalized free bosonic QFT in 4D Euclidean Lean 4 — validates the approach. PhysProof's unbounded spectral theory is unique and on the critical path. `stepApprox_convergence` is the field-wide bottleneck.

### High Priority: Confinement (Mass Gap → Area Law)
Chatterjee (2021) proved on paper: strong mass gap ⟹ Wilson area law. Not machine-checked. PhysProof already has Wilson loops, lattice gauge theory, Lie groups. Formalizing this conditional theorem is a bounded, publishable goal.

### Medium Priority: General Relativity
Schwarzschild coordinate pipeline exists (Lean 4, 2026). Rothgang-Massot adding connections to Mathlib. PhysProof has fiber bundles + Jacobson derivation. Can axiomatize Einstein equations as a structure before Mathlib has the full differential geometry chain. Lorentzian geometry exists in NO proof assistant.

### Medium Priority: Quantum Gravity (Causal Sets)
PhysProof already has causal set foundations, LCQFT, tensor networks. The Hauptvermutung (causality determines conformal geometry) is the natural next target. LQG requires SU(2) representation theory not yet available.

### Low Priority: Riemann Hypothesis
Statement in Mathlib, PNT proved. Number theorists own this pipeline. PhysProof connection only via Berry-Keating spectral interpretation (speculative).

### Very Low Priority: Hodge Conjecture
20-40 person-years of missing prerequisite infrastructure. 8 dependency layers, almost all missing. Not tractable for any project in the foreseeable future.

### The Formalization Ecosystem (April 2026)

| Project | Focus | Relationship to PhysProof |
|---------|-------|--------------------------|
| Douglas et al. | Free QFT (Euclidean) | Complementary — we have Wightman/unbounded |
| PhysLean | Particle physics/HEP | Complementary — they have Lorentz algebra |
| Lean-QuantumInfo | Quantum information | Complementary — we have QD bridge |
| Rothgang-Massot | Differential geometry | Upstream — their connections benefit us |
| strongpnt | PNT, zeta function | Orthogonal — number theory |

---

## Historical audits

Point-in-time audit reports that have served their purpose live in
[`docs/audit-archive/`](audit-archive/) alongside the older GEMINI-*
reports. Most recently retired: `STRUCTURAL-AUDIT-2026-04.md` (April
2026 root-directory + `Validation/` reorganization; 5/8 findings
resolved in the session 290–308 cleanup arc).
