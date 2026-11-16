# PhysProof Architecture

Reference document for codebase structure, conceptual architecture, build order, and phase descriptions.
Consult when exploring the codebase or planning cross-module work.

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
│   │   │   ├── ShortGapDetector.lean           # 19-instruction BF gap detector; agrees with the 102-character
│   │   │   │                                   #   one on encodeUnary images only (Phase 10, s917)
│   │   │   └── HardwareInTheLoop.lean         # Bridge: BF computation ↔ physical hardware (Phase 6)
│   │   ├── Metatheory/                          # Local kernel model and assumed upstream bridge (Phase 9)
│   │   │   ├── VExpr.lean                       # Local VLevel, VExpr and VEnv syntax types
│   │   │   ├── Soundness.lean                   # Assumed judgments, soundness interfaces and kernel-BF bridge
│   │   │   ├── PvsNPCompiled.lean               # P vs NP register-sort: 24 claims, 7 verdicts, 3 permanent
│   │   │   │                                    #   sorrys (p_ne_np_open is the conjecture itself) (Phase 10, s904m)
│   │   │   ├── SchmidhuberCompiled.lean         # Schmidhuber 2009 register-sort: 50 claims, 10 verdicts, no
│   │   │   │                                    #   permanent sorry (Phase 10, s917; Papers/learning-curve/)
│   │   │   └── TaoMath2.lean                    # Tao's Math 2.0 lecture + AI-views page register-sort: 28
│   │   │                                        #   claims, 7 verdicts, no new sorry (2026-10-11; Papers/math-2-0/)
│   │   ├── Awareness/AlphabetRelativity.lean    # A1 alphabet-relativity (Phase 10, s763):
│   │   │                                        #   closure_iff_pushforward (relabelling is free,
│   │   │                                        #   both directions) + isAware_not_determined_by_
│   │   │                                        #   expressive_data (same enc/f/classifier/benchmark,
│   │   │                                        #   different interp -> IsAware splits). Execution,
│   │   │                                        #   not expression. See Papers/language-of-thought/
│   │   ├── ProofEconomy/                        # The economics of proof production (Phase 10, s738)
│   │   │   ├── Pipeline.lean                    # Series-parallel capacity algebra; min-cut for a chain,
│   │   │   │                                    #   saturation, Amdahl ceiling, bottleneck migration,
│   │   │   │                                    #   backlog dichotomy ("proof indigestion" as a theorem)
│   │   │   ├── Goodhart.lean                    # Proxy/goal decoupling, order-alignment immunity,
│   │   │   │                                    #   no faithful scalar proxy for divergent goals
│   │   │   ├── ExpositionChannel.lean          # Exposition as a difficulty channel: reading cost as
│   │   │   │                                    #   cross-entropy, friction worth D_KL, flattening
│   │   │   │                                    #   carries no signal, misleading worse than silence
│   │   │   ├── FilterPrecision.lean             # One precision identity read as verification and as
│   │   │   │                                    #   reporting; search success; Tao's Simpson's-paradox
│   │   │   │                                    #   toy numbers (2026-10-11; Papers/math-2-0/)
│   │   │   ├── RedBlueTeam.lean                 # Red/blue teams as set unions; when a new builder is
│   │   │   │                                    #   harmless; triage dilution (Papers/math-2-0/)
│   │   │   ├── Renewal.lean                     # Renewal model of open problems: speed cancels from the
│   │   │   │                                    #   undiscounted total (conservation), helps under a
│   │   │   │                                    #   discount, hurts (undiscounted) with attempt renewal
│   │   │   │                                    #   at a fixed rate (Papers/math-2-0/)
│   │   │   ├── Frontier.lean                    # Unbounded difficulty as a pigeonhole on proof length;
│   │   │   │                                    #   budget schedules (Papers/math-2-0/)
│   │   │   └── LivingNetwork.lean               # Least-fixed-point support: retraction is local, no
│   │   │                                        #   circular support (Papers/math-2-0/)
│   │   ├── Complexity/                          # P versus NP, compiled (Phase 10, s904m)
│   │   │   ├── PolyTimeClosure.lean             # Actual TM2 composition + complement closure
│   │   │   ├── FiniteComposition.lean           # Sum-stack machine and polynomial transfer bound
│   │   │   ├── FiniteMachineTrace.lean          # Exact-length operational traces
│   │   │   ├── QMA.lean                         # Complex witnesses, H/T/CNOT gates, Born acceptance
│   │   │   ├── QMAUnitary.lean                  # Unitary circuits, isometric witnesses, acceptance in [0,1]
│   │   │   ├── QMAClassical.lean                # Permutation circuits: all-witness soundness and basis completeness
│   │   │   ├── QuantumEncoding.lean             # Prefix-free circuit codecs
│   │   │   ├── PolyTime.lean                    # P and NP over Mathlib's TM2 model; P ⊆ NP; PNeNP typed
│   │   │   ├── BoundedVerificationAsymmetry.lean # the 2^k haystack, exhaustive search finite, every
│   │   │   │                                    #   polynomial below 2^n, finite data fixes no growth law
│   │   │   ├── RandomSAT.lean                   # first-moment bound satProb ≤ 2^n (7/8)^m, threshold
│   │   │   │                                    #   constant in (5.19, 5.20), the n = 60 numeric cells
│   │   │   └── PhysicalSearchBudget.lean        # brute force vs Lloyd's 10^120 (n ≥ 399) and a lifetime
│   │   │                                        #   ultimate laptop (n ≥ 228); Grover-speed search n ≥ 798
│   │   ├── AlgorithmicInfo/
│   │   │   ├── KolmogorovComplexity.lean       # K(x) definition, K≤95, incomputability (Phase 6A)
│   │   │   ├── AlgorithmicProbability.lean     # Solomonoff prior, dominance theorem (Phase 6A)
│   │   │   └── KolmogorovUncomputable.lean     # least-index K over Mathlib's Nat.Partrec.Code numbering is
│   │   │                                       #   not Computable (one numbering); fuel-charged cost computable (s917)
│   │   ├── InformationTheory/                   # Schmidhuber 2009 compression progress (Phase 10, s917); only the
│   │   │   │                                    #   five s917 files are listed; the directory's older files are not
│   │   │   ├── CompressionProgress.lean         # reward ledger (telescoping bookkeeping), schedules, discount
│   │   │   │                                    #   reversal, the 2009→2010 sign of beauty
│   │   │   ├── BayesMixture.lean                # mixture, posterior, information gain; Lindley 1956 (textbook)
│   │   │   ├── CuriosityRewards.lean            # past-helps-future in two expectations, known joke, two-channel
│   │   │   │                                    #   ranking on one finite mixture
│   │   │   ├── PrequentialProgress.lean         # per-symbol reward, progress from counts, dark-room table
│   │   │   └── BayesLearnerProgress.lean        # Bayes plug-in learner's summed reward; unbounded off its class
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
│   │   │   └── PhysProof.lean                  # physproofSystem instance + A1-A4 theorems (retired s314/s340) + proved _unconditional (s258; 0 axioms, 0 sorrys) (Phase 10)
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
│   │   ├── ModularTheory/                      # Cyclic/separating Tomita construction + Stone generator bridge
│   │   ├── ComplexAnalysis/                    # Hadamard factorization + rectangular simple-pole residues
│   │   ├── CoulombForm/                        # Nonempty weak-derivative form domain, Hardy and energy bounds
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
│   ├── Topology/
│   │   ├── PresentationVanKampen.lean         # Open-cover simple connectivity
│   │   └── SphereCover.lean                   # Spheres S^k, k ≥ 2; topological SU(2) ≃ₜ S³ in SU2Sphere.lean
│   │
│   ├── Algebra/
│   │   └── LieGroup/
│   │       ├── MatrixLieGroup.lean             # SU(n) as Lie groups + dimension helpers
│   │       ├── SU2Sphere.lean                  # Topological SU(2) ≃ₜ S³ and SimplyConnectedSpace SU(2)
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
│   │   │   ├── HydrogenForm.lean               # Energy ≥ −1/2 and unique self-adjoint Coulomb realization
│   │   │   ├── CoulombDiracQuantization.lean   # Energy derived from coupled radial polynomial equations
│   │   │   ├── CoulombDiracPolynomialWitness.lean # Nonzero polynomial witnesses for the four hydrogen levels
│   │   │   ├── CoulombFiniteMass.lean          # Algebra of specified displayed CODATA mass terms
│   │   │   ├── GridState.lean                  # Local square-grid Hamiltonians and matrix entropy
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
│   ├── Validation/                              # Comparisons, numerical enclosures and registered aggregates
│   │   ├── Measurement.lean                    # Measurement structure (value ± uncertainty)
│   │   ├── Consistency.lean                    # consistentWith predicate (interval ⊆ bound)
│   │   ├── Falsifiability.lean                 # Popper's falsifiability framework
│   │   ├── TestablePrediction.lean             # Generic theory-vs-experiment typeclass
│   │   ├── Omnibus.lean                     # Generated prediction, band and refutation registries
│   │   ├── Unified.lean                     # Aggregate including the finite-mass hydrogen certificate
│   │   ├── CrossValidation.lean                # Cross-experiment consistency proofs
│   │   ├── MutationTest.lean                   # Specification strength via deliberate mutation (session 214)
│   │   ├── ParticleZooTest.lean                # PDG particle masses + Z width + lifetimes (session 214)
│   │   ├── FundamentalConstantsTest.lean       # CODATA constants + σ-shift detection (session 214)
│   │   ├── (loose *Test.lean)                  # DigitalTest, LandauerTest, AwarenessTest, SATHardnessTest (s904m: random-3-SAT
│   │   │                                        #   run as pinned Measurements + a theorem-edged TestablePrediction), + other top-level tests
│   │   ├── ParticlePhysics/                    # QCD, particle masses, precision spectra and related tests
│   │   │   ├── HydrogenDiracEnclosure.lean    # Exact enclosures for the one-body transition ratio
│   │   │   ├── HydrogenRecoilEnclosure.lean   # Displayed finite-mass ratio and sign enclosures
│   │   │   ├── Hydrogen2026Test.lean          # Recorded centroid and three approximation refutations
│   │   │   └── HydrogenRecoilTest.lean        # Radial-model exclusion and omitted-correction budget
│   │   ├── CondensedMatter/                    # Casimir/QHE, superconductor, Josephson, graphene QHE, FQHE, ...
│   │   ├── QuantumInfo/                        # teleportation, super-dense coding, HOM dip, HBT coherence, quantum-algorithm benchmarks
│   │   ├── QuantumGravity/                     # Bekenstein, Bousso bound, Benincasa-Dowker, Immirzi-Barbero, LQC bounce, Myrheim-Meyer, spin network
│   │   └── CosmologyGravity/                   # black-hole shadow, CMB, gravitational wave, precision GR, PTA, ...
│   │
│   ├── Interactive/
│   │   └── Explore.lean                         # Guided physics REPL: computation, validation, proofs (session 214)
│   │
│   ├── Computable/
│   │   ├── HydrogenSpectrum.lean               # Computable hydrogen/HO/box energy levels via #eval (session 214)
│   │   └── HydrogenDiracEnclosure.lean         # Import-only compatibility shim; implementation in Validation/
│   │
│   └── Linter.lean                              # Custom compile-time linters: vacuousDecl + sorryInDef + barePropField (session 144). Build also gates impossibleInstance + synTaut + checkUnivs (session 146)
```

## Knowledge Architecture

Three types of structured metadata live directly in Lean source files:

- **`/- REFERENCES ... -/`** blocks — Academic citations enriched with DOIs, abstracts, citation counts via `scripts/enrich-references.py` (arXiv, Semantic Scholar, Crossref APIs). <!-- AUTO-STATE:reference-files -->322<!-- /AUTO-STATE:reference-files --> files have these.
- **`/- NARRATIVE ... -/`** blocks — AI-generated prose descriptions of each module's mathematical content. <!-- AUTO-STATE:narrative-files -->410<!-- /AUTO-STATE:narrative-files --> files have these.
- **`/- @dashboard ... -/`** blocks — Dashboard node metadata (id, label, phase, difficulty, ref, url). All Targets/ and Validation/ files.

### Derived Databases (Ephemeral)

These are regenerated from source during `make session` — not committed to git:

| File | Generated by | Purpose |
|------|-------------|---------|
| `.narratives-db` | `generate-narratives.py` | AI narrative cache (Claude top tier — Fable 5 since s711) |
| `.session-scan-stamp` | `start-session.sh` | Timestamp for scan deduplication in `make end` |

### Committed Databases

Sizes grow every session; not annotated here.

| File | Generated by | Purpose |
|------|-------------|---------|
| `.sorry-db` | `sorry-scan.sh` | Master sorry registry: status, difficulty, deps, attempts |
| `.audit-db` | `audit-scan.sh` | Integrity findings (22 dimensions) |
| `.contagion-db` | `axiom-contagion.py` | Sorry'd defs that silently poison downstream |
| `.proof-metrics-db` | `proof-metrics.sh` | Proof term size/complexity per session |
| `.papers-db` | `generate-papers.py` | AI-generated HTML mathematical papers (cached) |
| `.references-db` | `scan-references.py` | Parsed REFERENCES + NARRATIVE blocks → JSON for dashboard (committed) |

### Reference Enrichment Pipeline

```
sorry-db references ──┐
@dashboard ref: + url: ┼─► enrich-references.py ─► Lean /- REFERENCES -/ (enriched)
existing REFERENCES ───┘         │                          │
                        Crossref/S2/arXiv APIs       scan-references.py
                                                            │
                                                     .references-db (committed)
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

THE BOOTSTRAP (architectural programme with explicit trust boundaries)
  Computation models -> information constraints -> physics targets
       ^                                              |
       +------ formalized bridges and assumptions ----+
  Each connection has its own specification and proof obligations.
  This diagram does not certify a self-verifying physical implementation.
```

The current project checks run through the pinned Lean kernel. The local
[`VExpr`](../PhysProof/Foundations/Metatheory/VExpr.lean) syntax and
[`Soundness`](../PhysProof/Foundations/Metatheory/Soundness.lean) interfaces do not
establish that the running checker implements this model: the local `IsDefEq`
judgment and its metatheorems remain assumptions. The
[`Lean4LeanAdapter`](../PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean)
also retains opaque agreement conditions and four adapter axioms; an upstream
soundness result is not yet connected by a proved translation here.

A successful full-environment replay with the pinned checker is evidence at
that Lean kernel's trust boundary. It does not discharge the adapter axioms or
provide an independent kernel certification. These distinctions also apply to
the intended computation, energy and physics connections above: a formal bridge,
a physical model and an empirical claim require their own evidence.

## Build Order (Parallel Tracks)

Eight parallel tracks plus Phase 9 (Grand Unification).

```
Track A (Analysis):        1A → 1B → 1C → 1.5 → 1D → 1E ──────────┐
Track B (Geometry):        2A → 2B → 2C ────────────────────────────┤
Track C (Prerequisites):   2.5 (Poincaré) + 2.7 (OVD) ────────────┤
                                                                     ├→ Phase 3 → Phase 4 → Phase 5 ──┐
Track D (Computation):     BF → Turing → Gap Detector → It from Bit ┘       ↓                          │
Track E (Information):     Kolmogorov → Solomonoff → Bekenstein ─────────→ Phase 6 (Bootstrap) ←─────┤  │
                           Bekenstein × QD → ObjectivityBound (s841) ───→   (Phase 6D ↔ Track E edge) │  │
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
All skeleton files exist with correct imports and type signatures. `lake build` succeeds.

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

### Phase 10: AWARENESS — The Participatory Proof (2 core files + companions, session 257)
Meta-reflection pillar. `Foundations/Awareness/Core.lean` defines the four
paper conditions (A1 alphabetization closure, A2 thermodynamic grounding,
A3 honest self-accounting, A4 empirical coupling) and their conjunction
`IsAware`. `Foundations/Awareness/PhysProof.lean` carries `physproofSystem`
(the instance), the four A1–A4 theorems (retired from instance-specific
axioms to stub-witness theorems in sessions 314 and 340, with A4 grounded
over a 9-entry PDG 2024 / CODATA 2022 benchmark in `Empirical.lean`, s612),
the genuine capstone `physproof_isAware` (since s340), and
`physproof_isAware_unconditional` (closed genuine and sorry-free in s258;
the file has 0 axioms and 0 sorrys). Anchors the paper at `Papers/awareness/` (published April 2026,
live at [physproof.thisness.us/awareness](https://physproof.thisness.us/awareness)).
Entails no phenomenal property and claims no rank on a consciousness
scale (paper V4.0 retired the earlier "strictly weaker" wording; only
non-entailment was proved) — four negative propositions in paper §4 make
the non-implications explicit.

## Dashboard Architecture

Dashboard structure (navigation, status bar, node-inspect panel, live feed,
deploy pipeline) is documented in **[docs/DASHBOARD-GUIDE.md](DASHBOARD-GUIDE.md)**
— the authoritative reference. Orienting summary only:

- Two primary header nav views: **Graph** (`/`, dependency graph) and **Live**
  (`/live`, session activity feed), plus secondary/research routes (`/audit`,
  `/heartbeats`, `/art`, `/sessions`, `/blueprint`, `/papers`, `/collaborate`,
  `/axiom-simulator`, `/theophyseval`, and the paper routes). The legacy
  `/paradigm`, `/learn`, and `/api/paradigm` endpoints were completely removed
  (s156+) and return `404`.
- Clicking a graph node opens a detail panel (meta line, integrity/health
  grade, dependencies, open sorrys, references, proof replay, critical path,
  experimental evidence, …). Field-by-field breakdown lives in the guide.

## Frontier Research Areas (Surveyed April 2026)

Six frontier areas were surveyed for potential integration, in priority
order: **Constructive QFT 4D** (highest — PhysProof's unbounded spectral
theory is unique and on the critical path), **Confinement / mass-gap →
area-law** (high — a bounded, publishable conditional theorem),
**General Relativity** and **Quantum Gravity / causal sets** (medium),
**Riemann Hypothesis** (low — number theorists own the pipeline), and
**Hodge Conjecture** (very low — decades of missing prerequisites).

Full per-area analysis and the formalization-ecosystem comparison table
(Douglas et al., PhysLean, Lean-QuantumInfo, Rothgang-Massot, strongpnt)
live in **[docs/FRONTIER-RESEARCH.md](FRONTIER-RESEARCH.md)**.

---

## Historical audits

Point-in-time audit reports that have served their purpose live in
[`docs/audit-archive/`](audit-archive/) alongside the older GEMINI-*
reports. Most recently retired: `STRUCTURAL-AUDIT-2026-04.md` (April
2026 root-directory + `Validation/` reorganization; 5/8 findings
resolved in the session 290–308 cleanup arc).

### Audited modular and counter interfaces (Codex, session 920)

`Analysis/ModularTheory/StoneBridge.lean` connects the canonical cyclic-separating
construction to `Analysis/UnboundedOperator/StonesTheorem.lean`. Its resulting
generator has the existing unbounded domain and is self-adjoint. A scalar instance
checks inhabitation; a QFT wedge representation, relative entropy and a boost
identification remain separate work. No cross-import from Analysis to Targets is
introduced.

`Foundations/Computability/CounterUniversality/PortChecks.lean` supplies a finite
counter machine for every recursively enumerable predicate on a finite tuple of
naturals, through Mathlib's TM2 representation. It does not consume the bounded
byte-cell Brainfuck compiler. That compiler constrains instruction count and
register values along the trace, not the number of registers.

`Foundations/Complexity/FiniteAlphabet.lean` restricts any TM2 polynomial-time
computation with finite output alphabet to finite work alphabets, preserving
input/output encodings and the exact time polynomial. The construction proves
step-by-step simulation and includes a machine with a natural-number work stack.
`CookLevin/FiniteAlphabetBridge.lean` uses it for both the original `InP` and the
source's framed verifier class. Its imports stay within Foundations plus Mathlib;
certificate framing and exact-versus-bounded length remain separate obligations.

`CookLevin/FramingMachine.lean` removes the unary header in at most input length
plus one TM2 steps and composes with the existing polynomial-time verifier.
It gives original NP a finite-alphabet framed verifier with the exact-length
certificate clause preserved. Converting that clause to the source's bounded
length convention is still required before identifying the two NP classes.

### Unary polynomial machines (Codex, session 920)

`Foundations/Complexity/CookLevin/PolynomialMachine.lean` supplies an actual
polynomial-time TM2 computation of each fixed natural polynomial between unary
`natBits` encodings. Eight generic modules isolate copying, transduction, counted
loops, arithmetic and Horner evaluation. They reuse the existing encoding and
trace/monotonicity layer; no game-theory, graph, or paper import is introduced.
The root library imports the evaluator. Clean halting includes reset state and
empty non-output tapes. The next verifier bridge still needs length comparison
or padding, exact-versus-bounded normalization, and both NP-class directions.

`WordLengthMachine.lean` and `UnaryCompare.lean` then provide actual length
measurement, composition computing p(input length), and unary equality/order
comparisons. Length measurement treats every bit as data; unary comparison
uses false delimiters and proves both suffixes retained. The root imports these
components. The comparison result records residual operands rather than claiming
clean output tapes or a completed verifier conversion.

`PairSplitMachine.lean` adds a finite, timed parser on valid framed pairs,
returning both words in order with scratch/counter/register cleared. Its two
outputs are kept explicit. `CertificatePadding.lean` proves recoverable
fixed-length envelopes for bounded certificates at the data level; it does
not claim a runtime for padding, decoding or an arbitrary acceptance predicate.
Both are root-imported. Machine placement, timed normalization and the full
verifier conversion remain distinct follow-on obligations.

`MachineEmbedding.lean` places successful machine phases into larger tape/state
spaces with no extra transitions and with neighboring storage preserved. The
root-imported `EmbeddingChecks.lean` demonstrates a real subsequent continuation
step; reaching its label is distinct from executing it. `UnaryPadding.lean`
adds suffix-preserving saturated subtraction and a clean linear-time zero writer.
These are phase-assembly primitives, not a completed certificate normalizer.

`FrameValidityMachine.lean` supplies a total finite-alphabet Boolean precheck for
`unpairBits` on arbitrary strings in 2X+3 time. It rejects missing delimiters and
short first words and clears its input/scratch storage. It consumes the input;
assembly must retain a copy or combine rejection with the preserving parser.

`FrameDecoderMachine.lean` implements the total Option-valued certificate decoder
in 2X+4 time. An injective Boolean output tag separates failure from a successfully
decoded empty word. The machine consumes its frame and clears non-output storage;
other verifier inputs require preservation through placement or copying. Bounded
padded certificates have an exact 2B+|certificate|+4 decoding trace.

`PaddingMachine.lean` constructs the envelope from an injective unary-bound-plus-
certificate encoding in 3X+2 time, with clean output. Its fixed-length conclusion
retains the certificate bound. `EnvelopeRoundTrip.lean` composes construction
and total decoding using the actual machine-composition layer; the finite-work
restriction exposes a finite-alphabet witness. The p(length) calculator and
verifier still require assembly with preserved input and convention checks.

`VerifierAssembly.lean` now constructs the original-to-framed NP inclusion:
the certificate-length equality machine is conjoined with the original verifier
on actual copies of the framed input. `ContextClosure.lean` supplies product
maps and conjunction through the new context-preserving, swapping and duplicating
machines; `UnaryDecision.lean` supplies clean comparison with mismatch cleanup.
All imports remain within Foundations. Both NP definitions are unchanged.
The reverse plain-concatenation conversion still requires a timed inverse split
and the bounded-to-exact certificate assembly. The forward computation's
correctness domain is encoded pairs, not arbitrary malformed frames.


`ReverseVerifier.lean` closes the other NP-class direction without changing
either definition. `MarkerEnvelope.lean` proves the escaped exact witness
encoding and boundary soundness; `MarkerParserMachine.lean` implements its total
parser in 4X+8 time, with rejection cleanup. `WordSelectors.lean` supplies clean
tag/projection operations. These import only Foundations machine and encoding
components. The root imports the equivalence theorem. This supersedes the
proposed inverse-length-search obligation above; polynomial-time CNF generation
and the counter-to-byte-Brainfuck bridge remain distinct open constructions.


`CNFExpansion.lean` expands rejected local bit patterns into clauses, preserving
satisfaction with m·2^k and m·2^k·k clause/literal bounds.
`CNFSerialization.lean` numbers finite variables and gives an injective Boolean
encoding with round-trip and output-size proofs, preserving empty clauses.
`SerializedTableau.lean` joins these to the NP tableau, exhibits the decoded
formula and an explicit polynomial bound on its bit length. It is root-imported
and stays within Foundations. The actual TM2 generator and runtime theorem
remain open; these data-level theorems do not establish a Cook–Levin reduction.

`StackDSL` and `StackDSLOps` now compile counted stack-language executions to
actual finite TM2 traces. `BoundedExpr`, `ExprCompiler`, `OutputCompiler` and
`BoundedMachine` construct polynomial-time writers from fixed bounded syntax,
including output transfer and scratch cleanup. `ExprDefinability` and
`OutputDefinability` provide closure rules. The root imports `CNFFamilyMachine`,
which uses this compiler for our exact CNF serialization and two concrete input
families. These modules stay within Foundations. Instantiating the full NP
tableau's query and acceptance enumeration is the remaining runtime obligation.

`TimedTableau.lean` now constructs the full polynomial-time reduction from the
original exact-concatenation NP class to encoded CNF satisfiability.
`TableauIndexing`, `ListDefinability`, `StepDefinability`, `TableauQueries` and
`TableauAcceptance` supply the arithmetic/finite-table expression witnesses;
`CSPWriter` compiles rejected patterns and exact clause headers through the
bounded-expression runtime. The root imports the final reduction. This timed
formula retains the source's three padding slots and its own slot enumeration;
its bit string is not identified with `SerializedTableau.bits`. Both have proved
acceptance equivalence. SAT membership, 3-CNF conversion and the byte-BF bridge
remain separate; no existing NP definition or permanent admission changes.
