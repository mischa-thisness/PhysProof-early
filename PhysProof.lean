-- PhysProof: Formalizing physics from first principles in Lean 4
-- Root import file

-- Linter (must come before other imports so env_linter is registered early)
import PhysProof.Linter

-- Meta utilities (build-gated axiom-retirement + vacuity certificates)
import PhysProof.Util.AssertNotAxiom
import PhysProof.Util.AssertNotVacuous
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AxiomCooccurrence
import PhysProof.Util.AxiomCarriers

-- Foundations
import PhysProof.Foundations.Units
import PhysProof.Foundations.PhysicalConstants
import PhysProof.Foundations.Convention

-- Validation: Experimental Physics Verification
import PhysProof.Validation.Measurement
import PhysProof.Validation.Consistency
import PhysProof.Validation.Falsifiability
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.EmpiricalDischarge
import PhysProof.Validation.ParticlePhysics.BellTest
import PhysProof.Validation.QuantumGravity.BekensteinTest
import PhysProof.Validation.QuantumGravity.BoussoBoundTest
import PhysProof.Validation.ParticlePhysics.SpectralTest
import PhysProof.Validation.ParticlePhysics.HydrogenSpectrumTest
import PhysProof.Validation.ParticlePhysics.QCDTest
import PhysProof.Validation.ParticlePhysics.GUTTest
import PhysProof.Validation.DigitalTest
import PhysProof.Validation.ParticlePhysics.HiggsTest
import PhysProof.Validation.ParticlePhysics.WBosonTest
import PhysProof.Validation.ParticlePhysics.GlueballTest
import PhysProof.Validation.ParticlePhysics.AsymptoticFreedomTest
import PhysProof.Validation.CosmologyGravity.CMBTest
import PhysProof.Validation.CosmologyGravity.BBNDeuteriumTest
import PhysProof.Validation.CosmologyGravity.GravitationalWaveTest
import PhysProof.Validation.CosmologyGravity.GW250114RingdownTest
import PhysProof.Validation.ParticlePhysics.NeutrinoTest
import PhysProof.Validation.LandauerTest
import PhysProof.Validation.QuantumInfo.TeleportationTest
import PhysProof.Validation.CondensedMatter.CasimirQHETest
import PhysProof.Validation.ParticlePhysics.ConstructiveQFTTest
import PhysProof.Validation.ParticlePhysics.QuarkMassTest
import PhysProof.Validation.ParticlePhysics.CPViolationTest
import PhysProof.Validation.ParticlePhysics.CPTTest
import PhysProof.Validation.ParticlePhysics.ElectronGMinus2Test
import PhysProof.Validation.ParticlePhysics.LambShiftTest
import PhysProof.Validation.ParticlePhysics.MuonGMinus2Test
import PhysProof.Validation.ParticlePhysics.TopQuarkTest
import PhysProof.Validation.CosmologyGravity.BlackHoleTest
import PhysProof.Validation.CondensedMatter.SuperconductorTest
import PhysProof.Validation.CondensedMatter.JosephsonTest
import PhysProof.Validation.QuantumInfo.HOMDipTest
import PhysProof.Validation.AwarenessTest
import PhysProof.Validation.QuantumGravity.BenincasaDowkerTest
import PhysProof.Validation.QuantumGravity.SpinNetworkTest
import PhysProof.Validation.QuantumGravity.ImmirziBarberoTest
import PhysProof.Validation.QuantumGravity.MyrheimMeyerTest
import PhysProof.Validation.QuantumGravity.MyrheimMeyerHighDimTest
import PhysProof.Validation.QuantumGravity.GravEntanglementTest
import PhysProof.Validation.QuantumGravity.LorentzViolationGRBTest
import PhysProof.Validation.QuantumGravity.GravitonDispersionTest
import PhysProof.Validation.ParticlePhysics.CHSHLoopholeFreeTest
import PhysProof.Validation.CosmologyGravity.PrecisionGRTest
import PhysProof.Validation.CosmologyGravity.ClassicalAndPTATest
import PhysProof.Validation.CosmologyGravity.NeutronInterferometryTest
import PhysProof.Validation.CondensedMatter.CondensedMatterBenchmarksTest
import PhysProof.Validation.CondensedMatter.GrapheneQHETest
import PhysProof.Validation.InformationTheoryBenchmarksTest
import PhysProof.Validation.QuantumInfo.QuantumAlgorithmBenchmarksTest
import PhysProof.Validation.QuantumGravity.LoopQuantumCosmologyBounceTest
import PhysProof.Validation.InformationEngineTest
import PhysProof.Validation.QuantumSpeedLimitTest
import PhysProof.Validation.QuantumSpeedLimitDatumTest
import PhysProof.Validation.COVibrationTest
import PhysProof.Validation.QuantumCloningTest
import PhysProof.Validation.HeisenbergMetrologyTest
import PhysProof.Validation.QuantumInfo.SuperDenseCodingTest
import PhysProof.Validation.CosmologyGravity.BlackHoleShadowTest
import PhysProof.Validation.CosmologyGravity.CyclicUniverseTest
import PhysProof.Validation.CondensedMatter.FQHEFractionalChargeTest
import PhysProof.Validation.CondensedMatter.CondensedMatterClassicsTest
import PhysProof.Validation.QuantumInfo.HBTCoherenceTest
import PhysProof.Validation.QuantumInfo.AharonovBohmTest
import PhysProof.Validation.QuantumInfo.MerminGHZTest
import PhysProof.Validation.QuantumInfo.QuantumDarwinismTest
import PhysProof.Validation.QuantumInfo.SorkinThreeSlitTest
import PhysProof.Validation.PageWoottersTimeEmergenceTest
import PhysProof.Validation.UltimateLaptopTest
import PhysProof.Validation.SolarComputeTest
import PhysProof.Validation.CrossValidation
import PhysProof.Foundations.InformationThermodynamics.ThermoTriangle
import PhysProof.Foundations.InformationThermodynamics.UltimateLaptop
import PhysProof.Foundations.InformationThermodynamics.SolarComputeSubstrate
import PhysProof.Foundations.InformationThermodynamics.GaiaSimulation
import PhysProof.Foundations.InformationThermodynamics.MargolusLevitin
import PhysProof.Foundations.Holography.BekensteinBousso
import PhysProof.Foundations.Holography.AreaTheorem
import PhysProof.Foundations.Holography.AreaTheoremGW250114
import PhysProof.Foundations.Pregeometry.Triangle

-- Algebra: Lie Groups & Representation Theory
import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Algebra.LieGroup.SpecialOrthogonalGroup
import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Algebra.LieGroup.SOConnectivity
import PhysProof.Algebra.LieGroup.Representations
import PhysProof.Algebra.LieGroup.SU2Irreps

-- Geometry: Manifolds & Fiber Bundles
import PhysProof.Geometry.Riemannian.HodgeStar
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Geometry.FiberBundle.LocalTriviality
import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Geometry.FiberBundle.HorizontalLiftPicard
import PhysProof.Geometry.FiberBundle.MatrixHorizontalLift
import PhysProof.Geometry.FiberBundle.UnitaryBundleLift
import PhysProof.Geometry.FiberBundle.UnitaryBundleLiftStatementAudit
import PhysProof.Geometry.FiberBundle.SecondOrderExpansion
import PhysProof.Geometry.FiberBundle.DerivativeExtraction
import PhysProof.Geometry.FiberBundle.PlanarConnectionC1
import PhysProof.Geometry.FiberBundle.HolonomyIdentification
import PhysProof.Geometry.FiberBundle.HolonomyRateSharp
import PhysProof.Geometry.FiberBundle.CubicRateRefuted
import PhysProof.Geometry.FiberBundle.PlaquetteModel
import PhysProof.Geometry.FiberBundle.GeneralC1Assembly
import PhysProof.Geometry.FiberBundle.SecondOrderTransport
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import PhysProof.Geometry.FiberBundle.SecondOrderProduct
import PhysProof.Geometry.FiberBundle.BracketExtraction
import PhysProof.Geometry.FiberBundle.CrossChartLift
import PhysProof.Geometry.FiberBundle.BundleHorizontalLift
import PhysProof.Geometry.FiberBundle.HorizontalVelocity
import PhysProof.Geometry.FiberBundle.ParallelTransportAlong
import PhysProof.Geometry.FiberBundle.ConnectionKernelAudit
import PhysProof.Geometry.FiberBundle.Curvature
import PhysProof.Geometry.FiberBundle.KillingForm
import PhysProof.Geometry.FiberBundle.ExteriorDerivative
import PhysProof.Geometry.FiberBundle.GaugeTransformation
import PhysProof.Geometry.FiberBundle.AssociatedBundle
import PhysProof.Geometry.FiberBundle.GaugeQuotient

-- Analysis: Unbounded Operators & Spectral Theory
import PhysProof.Analysis.UnboundedOperator.Basic
import PhysProof.Analysis.UnboundedOperator.Adjoint
import PhysProof.Analysis.UnboundedOperator.Spectrum
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Analysis.UnboundedOperator.BorelPVM
import PhysProof.Analysis.UnboundedOperator.PVMMeasureIntegration
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Analysis.UnboundedOperator.DyadicFiltration
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling
import PhysProof.Analysis.UnboundedOperator.OffDiagOperator
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.UnboundedOperator.PVMIntegrationAxiomAudit
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.SpectralGeneralCaseAudit
import PhysProof.Analysis.UnboundedOperator.Semigroup
import PhysProof.Analysis.UnboundedOperator.HilleYosida
import PhysProof.Analysis.SpectralTheory.PVMBridge
import PhysProof.Analysis.SpectralTheory.RMKSpectralConstruction
import PhysProof.Analysis.SpectralTheory.BoundedTransformLift
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure

-- Analysis: Distribution Pipeline (for Wightman Axioms)
import PhysProof.Analysis.Distribution.SchwartzSpace
import PhysProof.Analysis.Distribution.TemperedDistribution
import PhysProof.Analysis.Distribution.OperatorValuedDistribution
import PhysProof.Analysis.Distribution.OVDAdjointCounterexample

-- Analysis: Hilbert-Schmidt & Perron-Frobenius (Constructive QFT infrastructure)
import PhysProof.Analysis.HilbertSchmidt
import PhysProof.Analysis.Matrix.DeterminantDerivative
import PhysProof.Analysis.Matrix.KroneckerMulVec
import PhysProof.Analysis.Matrix.UnitaryGroupCompact
import PhysProof.Mathlib.MatrixMeasurableSpace
import PhysProof.Analysis.PerronFrobenius

-- Analysis: Measure theory in-house build queue (charter Layer 3)
import PhysProof.Analysis.Measure.SignedRiesz
import PhysProof.Analysis.Measure.Cylindrical

-- Analysis: Hermitian operators in-house build queue (charter Layer 1)
import PhysProof.Analysis.Hermitian.CourantFischerMinMax

-- Analysis: Functional Integrals & Spectral Gap Structure
import PhysProof.Analysis.FunctionalIntegral.GaussianMeasure
import PhysProof.Analysis.FunctionalIntegral.ReflectionPositivity
import PhysProof.Analysis.SpectralGap.CorrelationDecay

-- Physics: Classical Mechanics & Field Theory
import PhysProof.Physics.Classical.Lagrangian
import PhysProof.Physics.Classical.Hamiltonian
import PhysProof.Physics.Classical.Noether
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Physics.Classical.Maxwell

-- Physics: Quantum Mechanics
import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Physics.Quantum.SchrodingerEquation
import PhysProof.Physics.Quantum.HarmonicOscillator
import PhysProof.Physics.Quantum.BellTheorem
import PhysProof.Physics.Quantum.Pauli
import PhysProof.Physics.Quantum.TsirelsonBound
import PhysProof.Physics.Quantum.PauliCHSH
import PhysProof.Physics.Quantum.MerminGHZ
import PhysProof.Physics.Quantum.BuzekHillery
import PhysProof.Physics.Quantum.CloningOptimality
import PhysProof.Physics.Quantum.MandelstamTammConstant

-- Physics: Cosmology — Quantum Cyclic Universe (Carroll-Diachenko-Dulani 2026, arXiv:2605.30405)
import PhysProof.Physics.Cosmology.CyclicUniverse.Spectrum
import PhysProof.Physics.Cosmology.CyclicUniverse.Periodicity
import PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannEntropy
import PhysProof.Physics.Cosmology.CyclicUniverse.TimeSymmetry
import PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannBrainBound
import PhysProof.Physics.Cosmology.CyclicUniverse.CommensurabilityOrigin
import PhysProof.Physics.Cosmology.CyclicUniverse.DeSitterConstraints
import PhysProof.Physics.Cosmology.CyclicUniverse.FineTuning

-- Physics: Condensed Matter (Applications of QM)
import PhysProof.Physics.CondensedMatter.CrystalLattice
import PhysProof.Physics.CondensedMatter.TightBinding
import PhysProof.Physics.CondensedMatter.BlochTheory
import PhysProof.Physics.CondensedMatter.BandGap
import PhysProof.Physics.CondensedMatter.BCSGapRatio
import PhysProof.Physics.CondensedMatter.JosephsonRelation

-- Physics: QFT Free Fields & Fock Space
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Physics.QFT.FreeField.ScalarField

-- Physics: QFT Axiomatic Frameworks
import PhysProof.Physics.QFT.Axioms.PoincareGroup
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import PhysProof.Physics.QFT.Axioms.HaagKastler
import PhysProof.Physics.QFT.Axioms.Reconstruction
-- Physics: QFT Constructive Methods & Renormalization
import PhysProof.Physics.QFT.Renormalization.EpsteinGlaser
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import PhysProof.Physics.QFT.Constructive.WilsonConfiguration
import PhysProof.Physics.QFT.Constructive.WilsonGibbsMeasure
import PhysProof.Physics.QFT.Constructive.LatticeRectangle
import PhysProof.Physics.QFT.Constructive.PlaquetteExpectation
import PhysProof.Physics.QFT.Constructive.RectangleExpectation
import PhysProof.Physics.QFT.Constructive.HaarPointExpectation
import PhysProof.Physics.QFT.Constructive.RectangleHaarPoint
import PhysProof.Physics.QFT.Constructive.GibbsDensityIntegral
import PhysProof.Physics.QFT.Constructive.LoopObservableNondegenerate
import PhysProof.Physics.QFT.Constructive.HaarMomentDerivative
import PhysProof.Physics.QFT.Constructive.PlaquettePositivity
import PhysProof.Physics.QFT.Constructive.TransferMatrix
import PhysProof.Physics.QFT.Constructive.TransferMatrixKernelAudit
import PhysProof.Physics.QFT.Constructive.ContinuumLimit
import PhysProof.Physics.QFT.Constructive.ClusterExpansion
import PhysProof.Physics.QFT.Constructive.WickRotation
import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit
import PhysProof.Physics.QFT.Constructive.RenormalizationGroup
import PhysProof.Physics.QFT.Constructive.RenormalizationGroupStatementAudit
import PhysProof.Physics.QFT.Constructive.SymmetryRecovery
import PhysProof.Physics.QFT.Constructive.LatticeLimit
import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
-- Physics: QFT 2D Exact Solutions
import PhysProof.Physics.QFT.TwoDimensional.YangMills2D
-- Foundations: It from Bit / Computation
import PhysProof.Foundations.ItFromBit.Brainfuck
import PhysProof.Foundations.ItFromBit.Interpreter
import PhysProof.Foundations.ItFromBit.GapDetector
import PhysProof.Foundations.ItFromBit.RegisterMachine
import PhysProof.Foundations.ItFromBit.Compiler
import PhysProof.Foundations.ItFromBit.TuringComplete
import PhysProof.Foundations.ItFromBit.GapCorrectnessComputation
import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureNative
import PhysProof.Foundations.ItFromBit.GapCorrectnessStructureScanChecks
import PhysProof.Foundations.ItFromBit.GapCorrectness
import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Foundations.ItFromBit.HardwareInTheLoop
-- Foundations: Metatheory (Lean4Lean — verified kernel types)
import PhysProof.Foundations.Metatheory.VExpr
import PhysProof.Foundations.Metatheory.Soundness

-- Foundations: Digital Physics Extensions (Phase 6A)
import PhysProof.Foundations.CellularAutomata
import PhysProof.Foundations.ReversibleComputation
import PhysProof.Foundations.TrianglePattern
import PhysProof.Computable.HydrogenSpectrum
import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity
import PhysProof.Foundations.AlgorithmicInfo.AlgorithmicProbability
import PhysProof.Foundations.InformationTheory.ShannonEntropy
import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import PhysProof.Foundations.InformationTheory.JointDistribution
import PhysProof.Foundations.InformationTheory.SourceCoding
import PhysProof.Foundations.InformationTheory.LossUniqueness
import PhysProof.Foundations.InformationTheory.SparseSubframe

-- Foundations: Computable Analysis (Phase 6 — Computable Physics)
import PhysProof.Foundations.ComputableAnalysis.ComputableReal
import PhysProof.Foundations.ComputableAnalysis.CertifiedApproximation
import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral
import PhysProof.Foundations.ComputableAnalysis.NeuralApproximation
import PhysProof.Foundations.ComputableAnalysis.NeuralGapDetection
import PhysProof.Foundations.ComputableAnalysis.NeuralGapAxiomAudit
import PhysProof.Foundations.ComputableAnalysis.PredictionEquivalence

-- Foundations: Constructor Theory (Phase 6B)
import PhysProof.Foundations.ConstructorTheory.Task
import PhysProof.Foundations.ConstructorTheory.InformationMedium
import PhysProof.Foundations.ConstructorTheory.MassGapAsImpossibility
import PhysProof.Foundations.ConstructorTheory.ImpossibilityTriangle

-- Foundations: Probability from Computation (Phase 6C)
import PhysProof.Foundations.Probability.MartinLofRandomness
import PhysProof.Foundations.Probability.BornRuleFromBits

-- Foundations: Quantum Darwinism (Phase 6D — classicality from quantum)
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import PhysProof.Foundations.QuantumDarwinism.QuantumInfoBridge
import PhysProof.Foundations.QuantumDarwinism.Einselection
import PhysProof.Foundations.QuantumDarwinism.Redundancy
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcast
import PhysProof.Foundations.QuantumDarwinism.Envariance
import PhysProof.Foundations.QuantumDarwinism.NonlocalRealism
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ObjectivitySharpness
import PhysProof.Foundations.QuantumDarwinism.BroadcastCircuit
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy
import PhysProof.Foundations.QuantumDarwinism.SynergyBroadcast
import PhysProof.Foundations.QuantumDarwinism.CausalRecords
import PhysProof.Foundations.QuantumDarwinism.EmergenceChain

-- Foundations: Awareness (Phase 10 — The Participatory Proof, Papers/awareness/)
import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import PhysProof.Foundations.Awareness.FixedPoint
import PhysProof.Foundations.Awareness.A4Invariance
import PhysProof.Foundations.Awareness.Independence
import PhysProof.Foundations.Awareness.Separation
import PhysProof.Foundations.Awareness.Empirical
import PhysProof.Foundations.Awareness.Sun
-- Rich-witness layer (session 706 — the stub/rich witness grades in the type)
import PhysProof.Foundations.Awareness.Markers
import PhysProof.Foundations.Awareness.RichWitness
import PhysProof.Foundations.Awareness.Thermo
import PhysProof.Foundations.Awareness.RichClassifier
import PhysProof.Foundations.Awareness.RichBenchmark
import PhysProof.Foundations.Awareness.Rich

-- Foundations: Metatheory (Phase 10 — The In-Verse Elephant, Papers/in-verse-elephant/)
import PhysProof.Foundations.Metatheory.HonestGaps
import PhysProof.Foundations.Metatheory.RevElephantTaxonomy
import PhysProof.Foundations.Metatheory.AwarenessRevElephantBridge
import PhysProof.Foundations.Metatheory.SheafOfSorries
import PhysProof.CategoryTheory.CechSetCohomology
-- s879: the live-import hollow-triangle motif (SheafOfSorries' open
-- live-graph question, resolved at motif level on measured data)
import PhysProof.Foundations.Metatheory.LiveImportHollow

-- Interpretability (recovered 2026-09-07 from the live dashboard, which was
-- being published from a clone absent from this repo and from origin; the
-- modules existed nowhere in git. Provenance and the recovery method are in
-- META/orphaned-dashboard-tree-2026-09-07/README.md.)
import PhysProof.Foundations.Interpretability.ClockRepresentation
import PhysProof.Foundations.Interpretability.HiddenSymmetry
import PhysProof.Foundations.Interpretability.ModularitySignature
import PhysProof.Foundations.Interpretability.ParetoMDL
import PhysProof.Foundations.Interpretability.StarvationBound
import PhysProof.Foundations.Interpretability.VerificationAsymmetry
import PhysProof.Foundations.Metatheory.TegmarkIPAM
import PhysProof.Validation.VericodingTest
import PhysProof.Foundations.Metatheory.ChiangTest
import PhysProof.Foundations.Metatheory.CompressionIntelligence
-- Foundations: Metatheory (Phase 10 — Global Workspace / J-lens paper, s713)
import PhysProof.Foundations.Metatheory.GlobalWorkspace
-- Foundations: ProofEconomy + Metatheory (Phase 10 — Proof Indigestion,
-- Papers/proof-indigestion/, Tao ICM 2026)
import PhysProof.Foundations.ProofEconomy.Pipeline
import PhysProof.Foundations.ProofEconomy.LiveRoad
import PhysProof.Foundations.ProofEconomy.Goodhart
import PhysProof.Foundations.ProofEconomy.ExpositionChannel
import PhysProof.Foundations.Metatheory.TaoICM
import PhysProof.Validation.ProofEconomyTest
import PhysProof.Validation.ExpositionChannelTest
-- Combinatorics: machine-checked entries for the optimization-constants database
-- (Tao ICM 2026 slide 52) — see Papers/proof-indigestion
import PhysProof.Combinatorics.MoserSpindle
-- Foundations: Awareness + Metatheory (Phase 10 — The Executable Alphabet,
-- Papers/language-of-thought/, Kean et al. PNAS 2026 language-of-thought
-- dissociation). A1 alphabet-relativity: execution, not expression.
import PhysProof.Foundations.Awareness.AlphabetRelativity
import PhysProof.Validation.LanguageOfThoughtTest
import PhysProof.Foundations.Metatheory.LanguageOfThought

-- Foundations: Wheeler — "The Universe as a Computer" (Phase 10 — 48 metaphors)
import PhysProof.Wheeler.Basic
import PhysProof.Wheeler.Architecture
import PhysProof.Wheeler.InformationReduction
import PhysProof.Wheeler.Discreteness
import PhysProof.Wheeler.Reversibility
import PhysProof.Wheeler.Thermodynamics
import PhysProof.Wheeler.Simulation
import PhysProof.Wheeler.Catalogue

-- Physics: Quantum — Information Bounds
import PhysProof.Physics.Quantum.BekensteinBound
import PhysProof.Physics.Quantum.JacobsonDerivation
import PhysProof.Physics.Quantum.WheelerDeWitt

-- Physics: QFT — Locally Covariant QFT (background-independent)
import PhysProof.Physics.QFT.Axioms.LCQFT
import PhysProof.Physics.QFT.Axioms.CausalStructure
import PhysProof.Physics.QFT.Axioms.MinkowskiCausal
import PhysProof.Physics.QFT.Axioms.CausalMixin

-- Foundations: Pregeometry (Phase 6F-6K — spacetime from information)
import PhysProof.Foundations.Pregeometry.CausalSet
import PhysProof.Foundations.Pregeometry.FaithfulEmbedding
import PhysProof.Foundations.Pregeometry.ReggeCalculus
import PhysProof.Foundations.Pregeometry.TensorNetwork
import PhysProof.Foundations.Pregeometry.DimensionalEmergence
import PhysProof.Foundations.Pregeometry.BenincasaDowkerAction
import PhysProof.Foundations.Pregeometry.ClassicalSequentialGrowth
import PhysProof.Foundations.Pregeometry.Sprinkling
import PhysProof.Foundations.Pregeometry.SpinNetwork
import PhysProof.Foundations.Pregeometry.CausalDynamicalTriangulations
import PhysProof.Foundations.Pregeometry.SpinfoamModel

-- Physics: Grand Unified Theory (Phase 9)
import PhysProof.Physics.GUT.StandardModelGroup
import PhysProof.Physics.GUT.GeorgiGlashow
import PhysProof.Physics.GUT.PatiSalam
import PhysProof.Physics.GUT.Spin10Model
import PhysProof.Physics.GUT.AnomalyCancellation
import PhysProof.Physics.GUT.SymmetryBreaking
import PhysProof.Physics.GUT.CouplingUnification

-- Targets: Millennium Problem & Ultimate Theorems
import PhysProof.Targets.YangMillsMassGap
import PhysProof.Targets.MassGapFromLattice
import PhysProof.Targets.MassGapFromOS
import PhysProof.Targets.ItFromBitBridge
import PhysProof.Targets.SpectralGapUndecidability
import PhysProof.Targets.SpectralGapHierarchy
import PhysProof.Targets.DigitalPhysicsBootstrap
import PhysProof.Targets.NeuralVerification
import PhysProof.Targets.ItFromBitUAT
import PhysProof.Targets.HolographicEntropy
import PhysProof.Targets.HolographicEntropyCone
import PhysProof.Targets.PregeometryTarget
import PhysProof.Targets.RiemannHypothesis
import PhysProof.Targets.GrandUnification
import PhysProof.Targets.ConstructiveProofChain
import PhysProof.Targets.CapstoneVacuityAudit

-- Mathlib backports (PRs not yet in PhysProof's Mathlib pin)
import PhysProof.Mathlib.SchurHadamard
import PhysProof.Mathlib.PermanentPosSemidef
import PhysProof.Mathlib.IteratedTensor
import PhysProof.Mathlib.HilbertTensorProduct

-- Axiom Layer (Mathlib debt tracking)
import PhysProof.Axioms.MathLibDebt

-- Cross-Project Bridge
import PhysProof.Bridge.QuantumInfoBridge

-- Orphan-integrity wiring (2026-05-29 orphan audit, follow-up to s573 META/orphaned-modules-audit).
-- These modules existed in PhysProof/ but were imported by nothing, so `lake build`/CI never
-- compiled them: their assert_no_sorry / #print axioms footers never ran and regressions were
-- invisible. All 8 audited orphans are now wired (0 real sorry terms each); their axioms and
-- conditional-form theorems were already counted by the file-based scanners, so this changed
-- BUILD coverage, not headline counts. Two needed a fix before they could compile in-tree
-- (also 2026-05-29):
--   • FundamentalConstantsTest duplicated `def alpha_s_mz`; deduped against the canonical def in
--     ParticlePhysics.AsymptoticFreedomTest (identical value — the correct PDG-2024 citation was
--     promoted into the canonical def). MutationTest imports it, so both are now wireable.
--   • Interactive.Explore referenced identifiers it never imported (z_boson_mass et al.); fixed
--     by importing ParticleZooTest.
-- `make orphan-check` now fails if any module becomes unreachable from this root again.
import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.FundamentalConstantsTest
import PhysProof.Validation.MutationTest
import PhysProof.Physics.QFT.FreeField.FockSpaceContinuityHarness
import PhysProof.Foundations.ComputableAnalysis.CybenkoLemma1
import PhysProof.Physics.QFT.Axioms.CPTTheorem
import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import PhysProof.Analysis.UnboundedOperator.DiagonalOperator
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum
import PhysProof.Analysis.UnboundedOperator.DiagonalPointSpectrum
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorMaximal
import PhysProof.Analysis.UnboundedOperator.BoundedMultiplication
import PhysProof.Analysis.UnboundedOperator.DiagonalOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.DiagonalSpectrumOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.DiagonalAdjointOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.DiagonalEigenstatesOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.DiagonalGapOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.ContinuousMultiplicationOnL2
import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationOnL2
import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationSelfAdjoint
import PhysProof.Analysis.UnboundedOperator.UnboundedMultiplicationSpectrum
import PhysProof.Analysis.UnboundedOperator.PositionOperatorSpectrum
import PhysProof.Analysis.UnboundedOperator.MassGapToyModel
import PhysProof.Analysis.UnboundedOperator.UnitaryConjugation
import PhysProof.Analysis.UnboundedOperator.AntiunitaryConjugation
import PhysProof.Analysis.UnboundedOperator.AntiunitaryFunctionalCalculus
import PhysProof.Analysis.UnboundedOperator.AntiunitaryBorelConjugation
import PhysProof.Analysis.UnboundedOperator.DiagonalPVMOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.DiagonalFunctionalCalculus
import PhysProof.Analysis.UnboundedOperator.DiagonalMassGap
import PhysProof.Analysis.UnboundedOperator.DiagonalRepresents
import PhysProof.Analysis.UnboundedOperator.DiagonalCPTInstance
import PhysProof.Analysis.UnboundedOperator.MomentumOperatorSpectrum
-- Foundations: Cognition + Metatheory (Phase 10 — The Common Model, Compiled,
-- Papers/common-model/; the Common Model of Cognition Bulletin corpus, Carleton
-- OJS, three issues reprinting the 2013/2017/2018 AAAI-BICA symposia)
import PhysProof.Foundations.Cognition.CommonModel
import PhysProof.Foundations.Cognition.CognitiveCycle
import PhysProof.Foundations.Cognition.HolographicMemory
import PhysProof.Foundations.Cognition.SuperTuring
import PhysProof.Foundations.Cognition.AwarenessBridge
import PhysProof.Foundations.Cognition.A2Constraint
import PhysProof.Foundations.Cognition.BisimUndecidable
import PhysProof.Foundations.Cognition.AppraisalSurprisal
import PhysProof.Validation.CognitiveArchitectureTest
import PhysProof.Validation.CollectiveComputationTest
import PhysProof.Foundations.Metatheory.CommonModelCompiled

-- Foundations: Interpretability + Metatheory (Phase 10 — The Extractable
-- Fraction, Compiled, Papers/extractable-fraction/; Max Tegmark's IPAM 2026
-- lecture "Neural network interpretability: symmetry, geometry and formal
-- verification" compiled into six theorem modules, a 25-claim register-sort
-- and the self-measurement of PhysProof's own extractable fraction. s902.)
import PhysProof.Foundations.Interpretability.ClockRepresentation
import PhysProof.Foundations.Interpretability.StarvationBound
import PhysProof.Foundations.Interpretability.ModularitySignature
import PhysProof.Foundations.Interpretability.ParetoMDL
import PhysProof.Foundations.Interpretability.HiddenSymmetry
import PhysProof.Foundations.Interpretability.VerificationAsymmetry
import PhysProof.Foundations.Interpretability.FuelBoundedAgreeBF
import PhysProof.Validation.VericodingTest
import PhysProof.Foundations.Metatheory.TegmarkIPAM

-- Foundations: Complexity + Metatheory (Phase 10 — The Polynomial Haystack,
-- Compiled, Papers/p-vs-np/; P versus NP as the polynomial-budget form of the
-- session-902 verification asymmetry: P and NP over Mathlib's TM2 model with
-- P ⊆ NP, the 2^k haystack, finite data cannot fix growth, the random-3-SAT
-- first-moment bound and its threshold constant, the Lloyd operation budgets,
-- a 24-claim register-sort with P ≠ NP as a permanent-by-design sorry, and the
-- seeded DPLL experiment's Validation module. s904.)
import PhysProof.Foundations.Complexity.PolyTime
import PhysProof.Foundations.Complexity.BoundedVerificationAsymmetry
import PhysProof.Foundations.Complexity.RandomSAT
import PhysProof.Foundations.Complexity.PhysicalSearchBudget
import PhysProof.Validation.SATHardnessTest
import PhysProof.Foundations.Metatheory.PvsNPCompiled
import PhysProof.Interactive.Explore

-- ============================================================
-- WHOLE-PROJECT SOUNDNESS GUARD (session 788)
--
-- `horizontalLift_ode_existence` and `horizontalLift_ode_uniqueness` were found
-- JOINTLY INCONSISTENT in session 787 (see BundleHorizontalLift.lean § S5e).
-- The [Nontrivial G] containment attempted there FAILED under adversarial
-- re-attack, and the general obstruction is landed as two pure-kernel theorems:
-- horizontality is bundle-blind, so no bundle-side hypothesis can work.
-- prop-2026-08-04-007 was approved 2026-08-06: the containment was REVERTED
-- (s797) and the mfderivWithin restatement is chartered — first brick in
-- Geometry/FiberBundle/HorizontalVelocity.lean; consumers migrate later.
--
-- s838: "consumers migrate later" is now priced, and it is not a migration of
-- the same theorem. The landed replacement surface (horizontalLift_deriv_*,
-- s799) is stated only at G = Multiplicative E for E a normed real vector
-- space, and CommGroup (Multiplicative E) is found by inferInstance — so it is
-- an ABELIAN-gauge-group result, while the two axioms above quantify over an
-- arbitrary topological group. The two carriers below therefore CANNOT be
-- re-founded on it; they would have to be restated at the narrower grade.
-- Geometry/FiberBundle/ParallelTransportAlong.lean builds the transport API
-- where it IS provable (and proves the constant-transport theorem genuinely,
-- against the vacuous parallelTransport_const_loop) without touching this pin.
--
-- Until it lands, `False` is derivable from the pair, so any declaration whose
-- axiom closure reaches BOTH proves nothing. Exactly two do. Session 787's own
-- record asserted that none did; this line is what turned that assertion into a
-- measurement, and the measurement refuted it.
--
-- The assertion below is two-sided: a NEW carrier breaks the build, and so does
-- a listed name that stops carrying both (so the list cannot rot into a silent
-- suppression list). When the axioms are repaired, this line fails and must be
-- deleted — that failure is the intended notification.
-- ============================================================
-- RETIRED s840: `assert_axiom_cooccurrence_confined` is GONE because the pair it
-- pinned is gone. This is its designed end state, announced in its own comment
-- above ("When the axioms are repaired, this line fails and must be deleted —
-- that failure is the intended notification"). The two former carriers,
-- parallelTransport_const_loop and holonomyGroup_one_mem, are no longer vacuous:
-- they now rest on an honest open sorry instead of a derivation from False.

-- ============================================================
-- Carrier confinement for a REFUTED axiom (session 801)
-- ============================================================
-- `weighted_stepFun_L2_convergence` (PVMIntegration.lean) asserts that
-- left-endpoint dyadic Riemann sampling of a bounded MEASURABLE symbol
-- converges in the weighted L²(μ_y) sense. Session 800 refuted it at H = ℂ
-- (`weighted_stepFun_L2_convergence_refuted`); session 801 closed the gap to the
-- general form (`weighted_stepFun_L2_convergence_general_yields_false`), so the
-- axiom as retained entails `False`.
--
-- Unlike the ODE pair above, no co-occurrence is needed: this ONE axiom is
-- enough, so every declaration reaching it is derivable from `False` and
-- establishes nothing. The axiom's own docstring recorded the blast radius as
-- four consumers, measured in session 573. The sweep below measured 54 — and
-- then 82 in s803, once `isGeneratedName` stopped treating Lean's `_private.`
-- mangling as compiler-generated boilerplate. All 28 added names are private,
-- every one of the original 54 is still a carrier, and the list below is the
-- corrected superset: a blind filter had been under-reporting the reach of a
-- kernel-refuted axiom by a third.
--
-- Two-sided, per the s788 rule: a NEW carrier fails the build, so the reach of
-- a known-false premise cannot grow silently; and a LISTED carrier that stops
-- reaching the axiom also fails, so the migration cannot be absorbed in silence
-- and this cannot rot into a suppression roster. Each name is a live, checked
-- claim that the declaration currently rests on a false premise.
--
-- This is containment, not repair. The repair is prop-2026-08-08-005 (route the
-- measurable-grade calculus off the axiom, path (b): resolvent-first through the
-- axiom-free continuous calculus). When it lands, this line fails and the list
-- shrinks with it — that failure is the intended notification.
-- s804: two of the names below are carriers ON PURPOSE, and the gate was right
-- to demand they be declared. `IndicatorBddRefutation.integralBounded_bad_eq_zero`
-- and `integralBounded_indicatorBdd_tendsto_axiom_yields_false` are the landed
-- refutation of the SECOND false axiom on this definition, and a refutation has
-- to speak about the object the axiom is about — so they name `integralBounded`,
-- whose definition carries this axiom. That is unavoidable and it is why the
-- refutation also ships an `integralBounded`-free core
-- (`IndicatorBddRefutation.dyadic_reading_refuted`, pinned pure by three
-- `assert_not_axiom` guards in PVMIntegration.lean): without that core, a proof
-- of `False` in this neighbourhood would be worthless, since `False` is already
-- derivable here.
-- s902: a THIRD name joins for the same reason and under the same discipline.
-- `integralBounded_not_indicatorCalculus` proves that `integralBounded` fails
-- the indicator law `∫ 1_S dE = E S` at the Dirac PVM on 1/3 — so it is not a
-- functional calculus, which is the statement road-001 U3a's reconstruction
-- exists to establish. A theorem about `integralBounded` must name
-- `integralBounded`, hence the carrier. Its axiom-free core is
-- `stepApprox_limit_ne_pvm_on_atom` (pure kernel, verified): the step
-- approximations of `1_{1/3}` are identically zero — no dyadic grid point is
-- ever 1/3 — so they converge, to 0, while `E {1/3}` is the identity. The
-- companion `stepApprox_tendsto_atom_of_continuous` (also pure kernel) shows
-- the same sampler gets the same atom RIGHT on continuous symbols, which is
-- what makes path (b) above the surviving route rather than a preference.
assert_axiom_carriers_confined
  PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence to
  -- s905 (road-001 step A, road-2026-08-26-001): the seven `Represents`-quantified
  -- terminal sites (StonesTheorem ×6, functionalCalculus_polynomial),
  -- `PVMRepresents`, `SpectralMeasure.Represents` and `borelFunctionalCalculus`
  -- DELETED; their s904 `_borel` / `pvmUnb*` twins are pure kernel and the
  -- deletions broke nothing outside the contaminated bloc (census u3b, s905).
  PhysProof.ProjectionValuedMeasure.IndicatorBddRefutation.integralBounded_bad_eq_zero
  -- s905 (road-001 step C): cauchySeq_stepApprox_measurable,
  -- integralBoundedContinuous_eq_integralBounded, integralBounded_one and
  -- integralBounded_tendsto_stepApprox DELETED (successors
  -- cauchySeq_pvmBorelOp_symTrunc, pvmBorelOp_eq_integralBoundedContinuous,
  -- pvmBorelOp_one, integralBoundedContinuous_tendsto_stepApprox).
  -- s905 (road-001 step D): the integralUnbounded bloc (integralUnbounded,
  -- integralDomain, integralDomain_dense, integralLinearMap,
  -- cauchySeq_truncIntegrals, norm_sq_truncIntegral_diff, inner_truncIntegrals_eq,
  -- integralBounded_indicatorBdd_in_domain, integralBounded_indicatorBdd_tendsto)
  -- DELETED — successor pvmUnbOperator + its lemmas (SpectralMeasure.lean, s902) —
  -- and the SECOND refuted axiom, integralBounded_indicatorBdd_tendsto_axiom,
  -- DELETED with it (its last consumer was that wrapper); .refuted-axioms.json
  -- moved it to `retired`.
  PhysProof.ProjectionValuedMeasure.cauchySeq_stepApprox_measurable_fixed
  PhysProof.ProjectionValuedMeasure.integralBounded
  PhysProof.ProjectionValuedMeasure.integralBounded_adjoint
  PhysProof.ProjectionValuedMeasure.integralBounded_comp
  PhysProof.ProjectionValuedMeasure.integralBounded_eq_pvmIntegralOp
  PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom_yields_false
  PhysProof.ProjectionValuedMeasure.integralBounded_not_indicatorCalculus
  PhysProof.ProjectionValuedMeasure.stepApprox_convergence
  PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence
  -- s902, second sweep: three MORE, after the sweep's instrument was fixed for
  -- the third time. The zero-consumer question was asked with four successive
  -- scanners in one session; three of them over-reported deletability, which is
  -- the flattering direction, and the Lean build caught the last one by
  -- rejecting a deletion of a lemma that WAS used (through dot notation the
  -- scanner was excluding). The instrument now lives in
  -- scripts/zero-consumer-scan.py with a nine-case self-test, one case per shape
  -- a previous version got wrong. Deleted here: integralBounded_tendsto_stepApprox_meas,
  -- integralUnbounded_apply_eq_of_tendsto, mem_integralUnbounded_domain_iff --
  -- internal, non-headline, zero code uses, successors landed s902
  -- (tendsto_pvmUnbOp, mem_pvmUnbDomain, and a construction with no step
  -- approximations). See META/zero-consumer-carrier-census-s902.md.
  -- s902: the list SHRANK by six more, and by DELETION rather than migration.
  -- A consumer census over the 49 actionable carriers found seven with no code
  -- consumers at all (the eighth, `match_2`, is compiler-generated). Six were
  -- real declarations -- five private, one public and referenced only from
  -- comments -- and every one had a landed axiom-free successor by the time of
  -- the sweep: integralBounded_add -> pvmBorelOp_add, integralBounded_proof_irrel
  -- -> pvmBorelOp_congr', integralBounded_inner_diag_eq_integral ->
  -- inner_pvmBorelOp_self, and the three step-approximation lemmas superseded by
  -- a construction that has no step approximations in it. Deleted; the build is
  -- the check, and it stayed green at 11642 declarations. The gate then fired
  -- STALE on exactly these six, which is the notification working in the
  -- direction it exists for.
  -- NOTED s902, acted on s905 (road-001 step B): `tendsto_product_tfc_axiom` (a
  -- Mathlib-debt axiom registered in PhysProof/Axioms/MathLibDebt.lean) had
  -- exactly one consumer, the s902-deleted `tendsto_product_tfc`, and was
  -- orphaned; DELETED together with its registry string.
  -- s888 (prop-2026-08-12-009, road-001 U2): the list SHRANK by eight — the
  -- DiagonalRepresents measurable bloc (diagPVM_represents_diagOpMax,
  -- diagGapOperator_represents, the truncation-evaluation lemmas, the domain
  -- equality, tendsto_truncIntegrals_diagOpMax), the pointwise tie
  -- integralBounded_diagPVM_of_pointwise, and the Riemann measurable twin
  -- diagonalBKSpectralMeasure_represents were DELETED: their clamp-grade
  -- successors had superseded every consumer, and the measurable statements
  -- carried this refuted axiom in their types. This is the intended
  -- notification firing in the intended direction.
  -- s905 (road-001 step B): the SpectralTheorem tfc chain (tendsto_tfc,
  -- cauchySeq_tfc, inner_tfc_eq, ib_fun_indep, ib_indep,
  -- integralUnbounded_eq_limUnder, norm_integralBounded_le) DELETED —
  -- successors tendsto_pvmUnbOp / cauchySeq_pvmBorelOp_symTrunc /
  -- pvmBorelOp_congr(') / norm_pvmBorelOp_apply_le_sharp (SpectralMeasure.lean,
  -- s902) — and the orphaned private tendsto_product_tfc_axiom DELETED with
  -- its MathLibDebt registry string.

-- ============================================================
-- Carrier confinement: the Clay-road axiom (session 801)
-- ============================================================
-- REPAIRED s856 (prop-2026-08-08-006, approved and executed under user
-- direction). From s250 to s856 `constructive_yang_mills_existence_axiom`
-- universally quantified `classicalAction` with no admissibility hypothesis
-- while its conclusion demanded the action be bounded below; at
-- `classicalAction := fun φ => -(φ 0)` it entailed `False` (kernel-checked
-- s801, recorded in hypothesis form as
-- `constructive_yang_mills_existence_unbounded_action_yields_false`, which
-- now refutes the PRE-s856 form and stands as the record). The three
-- admissibility conditions are hypotheses since s856, and the Euler-Lagrange
-- operator moved from a universally quantified binder to an existential in
-- the conclusion (the s799-noted second channel: a junk operator made the
-- strengthened Schwinger-Dyson conjunct unsatisfiable).
--
-- This gate remains: the repair changes what the axiom SAYS, not who may
-- carry it. Confinement keeps the reach from growing silently.
assert_axiom_carriers_confined
  PhysProof.constructive_yang_mills_existence_axiom to
  PhysProof.constructive_yang_mills_existence_axiom
  PhysProof.yang_mills_existence_and_mass_gap_unconditional
  PhysProof.mass_gap_universality_unconditional
  PhysProof.grand_unified_bootstrap_unconditional
  PhysProof.grand_unified_proof_spin10_unconditional
  PhysProof.grand_unified_proof_su5_unconditional

-- ============================================================
-- Carrier confinement: the two bisection axioms — RETIRED (session 903)
-- ============================================================
-- s803 pinned `bisectLimit_is_eigenvalue_axiom` and
-- `bisectNth_converges_to_ith_axiom` at two carriers each (the axiom and its
-- own wrapper) and wrote "Neither is known false ... the truth question stays
-- open". It is no longer open. Each is KERNEL-REFUTED on its own — `False`
-- from each axiom alone, with no other project axiom in either closure — at
-- the file's own s802 countermodel `!![-1,0,-2; 0,-2,0; -2,0,1]`, where the
-- bisection at index 1 converges to `-1` and `-1` is not an eigenvalue.
-- Found by the 2026-09-05 papers+source audit (unit S3), reproduced twice.
--
-- Both axioms were DELETED. The refutations survive the deletion because they
-- are stated in hypothesis form —
-- `bisectLimit_is_eigenvalue_hypothesis_yields_false` and
-- `bisectNth_converges_to_ith_hypothesis_yields_false`
-- (FiniteDimSpectral.lean, both `assert_pure_kernel`). The two public wrappers
-- kept their names and their conclusions and gained the classical Sturm
-- hypothesis `IsUnreducedTridiagonal`, which the countermodel provably fails
-- and a witness provably satisfies; both now carry honest sorrys.
--
-- The two `assert_axiom_carriers_confined_matching` blocks that stood here are
-- REMOVED rather than edited. With the axioms gone their patterns match no
-- axiom, and the matching form throws STALE PATTERN on that rather than going
-- silently vacuous — which is exactly what the s803 comment predicted would
-- happen if either target were retired. It did. Registry:
-- `.refuted-axioms.json` -> `retired`.

-- ============================================================
-- Carrier confinement: the Nelson analytic-vector axiom (session 808)
-- ============================================================
-- Nelson's reach used to be broad: `diagOpMax_isSelfAdjoint` was proved through
-- the closure identity `D_max = D̄` and `diagOp_isEssSelfAdjoint`, so every
-- consumer of self-adjointness for the maximal diagonal operator inherited the
-- axiom — the zeta-ordinate operator, the diagonal Berry-Keating witness and
-- its existence theorem, the `RepresentsC` endgame, and the s807 spectral
-- inconsistency among them.
--
-- s808 proved `diagOpMax_isSelfAdjoint` directly instead
-- (`diagOpMax_isSelfAdjoint_direct`: symmetry plus `D(D_max*) ⊆ D(D_max)`, the
-- latter read off one coordinate at a time against the basis vectors), and the
-- reach collapsed to the three declarations below — measured over 774,550
-- declarations, not counted by eye. Both survivors are essential-self-adjointness
-- statements about the finite-support CORE, which is where an analytic-vector
-- theorem genuinely belongs; nothing else in the project carries it.
--
-- This gate is two-sided: it fails if a fourth carrier appears, and it fails if
-- the pattern stops matching any axiom (so retiring Nelson breaks the build here
-- rather than leaving a vacuous line). The point is that the collapse cannot
-- silently reverse — a future proof that routes self-adjointness back through
-- essential self-adjointness will be caught here, not in a docstring.
assert_axiom_carriers_confined_matching
  "PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom" to
  PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom
  PhysProof.UnboundedOperator.diagOp_isEssSelfAdjoint
  PhysProof.UnboundedOperator.numberOperator_isEssSelfAdjoint

-- ============================================================
-- The Clay-road spine is clean of both REFUTED axioms (session 836)
-- ============================================================
-- The sentence four sessions of measurement kept circling and never stated
-- as a build invariant.
--
-- Established across s832–s835: `weighted_stepFun_L2_convergence` (REFUTED
-- s800/s801) has 70 carriers and `integralBounded_indicatorBdd_tendsto_axiom`
-- (REFUTED s803) has 34, the 34 strictly inside the 70; every one of the 70
-- lives under `Analysis/`; the six code uses of the measurable-grade integral
-- API above that layer all name the Borel-grade successor `integralBoundedB`;
-- and the single contaminated hypothesis-predicate, `PVMRepresents` (deleted
-- s905), was not in the spine (`SpectralGeneralCaseAudit.lean` §14e–§14h).
--
-- What none of that says out loud is the claim a reader actually wants: that
-- the declarations the Clay statement is *made of* carry neither refuted
-- axiom. Measured s836 with `Lean.collectAxioms` — all clean, and most of
-- them at exactly the kernel three. These pins make it a build invariant
-- instead of a paragraph.
--
-- Hazard, disclosed (per `AssertNotAxiom.lean`): a *_matching negative pin
-- goes silently vacuous if the axiom is renamed, since no resolution error
-- fires. The positive controls that prevent that: the ident-form
-- `assert_axiom_carriers_confined` block above resolves
-- `weighted_stepFun_L2_convergence` as a constant and fails if it stops
-- existing; for the first string the `assert_uses_axiom_matching integralBounded
-- uses …` lines in `SpectralGeneralCaseAudit.lean` / `PVMIntegrationAxiomAudit.lean`
-- are the live positive controls (the `PVMRepresents` and `integralUnbounded`
-- controls that preceded them were deleted with their subjects at s905, road-001
-- steps A and D). The second string,
-- `integralBounded_indicatorBdd_tendsto_axiom`, names an axiom DELETED at s905
-- (road-001 step D): the `_matching` pins on it below are vacuously green BY
-- DESIGN — deletion, not rename — exactly as the s797 `spectral_theorem_axiom`
-- pins in `SpectralGeneralCaseAudit.lean`.
assert_not_axiom_matching PhysProof.WightmanTheory uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_not_axiom_matching PhysProof.WightmanTheory uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.HasMassGapB uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_not_axiom_matching PhysProof.HasMassGapB uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.SpectralMeasureB uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_not_axiom_matching PhysProof.SpectralMeasureB uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_theoremB uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_not_axiom_matching PhysProof.BoundedTransformLift.spectral_theoremB uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.schwingerTwoPointB_decay uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_not_axiom_matching PhysProof.schwingerTwoPointB_decay uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.yang_mills_existence_and_mass_gap uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_not_axiom_matching PhysProof.yang_mills_existence_and_mass_gap uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom_matching PhysProof.yang_mills_existence_and_mass_gap_unconditional uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_not_axiom_matching PhysProof.yang_mills_existence_and_mass_gap_unconditional uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- Run PhysProof linters across all imported modules.
-- Three linters active (session 144):
--   vacuousDecl: catches True conclusions, exists-True bodies, True structure fields
--   sorryInDef: catches sorry in def bodies (silent axiom contagion) — 13 known cases suppressed
--   barePropField: catches bare Prop fields in structures — 12 known cases suppressed
--   impossibleInstance: instances with uninferrable arguments — 3 known cases suppressed
--   synTaut: syntactic tautologies (a = a) — 3 known cases suppressed
--   checkUnivs: bad universe levels in types — 3 known cases suppressed
-- Known exceptions are suppressed with @[nolint linterName] at their definition site.
-- Files using @[nolint sorryInDef/barePropField] must import PhysProof.Linter.
#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs in PhysProof
