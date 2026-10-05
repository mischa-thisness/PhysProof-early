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
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.UnboundedOperator.PVMMeasureIntegration
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Analysis.UnboundedOperator.DyadicFiltration
import PhysProof.Analysis.UnboundedOperator.DyadicAveragedSampling
import PhysProof.Analysis.UnboundedOperator.OffDiagOperator
import PhysProof.Analysis.UnboundedOperator.CalculusIdentification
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
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import Mathlib.MeasureTheory.Measure.Support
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
import PhysProof.Analysis.Hermitian.CauchyInterlacing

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
import PhysProof.Physics.Quantum.DirichletBox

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
import PhysProof.Foundations.ComputableAnalysis.SturmCount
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
import PhysProof.Foundations.QuantumDarwinism.DiagonalEnergy
import PhysProof.Foundations.QuantumDarwinism.RegionCapacity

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

-- ===== L3a probe L: BorelSpectralSupport.resolved.lean body inlined here (its olean does not exist on OURS) =====

/-!
# Spectral support from the resolvent bound

A bounded inverse for `T - r` bounds a state's norm by its shifted output norm.
On a sufficiently small spectral band about `r`, the Borel calculus supplies
an incompatible upper bound unless that state's projection is zero. Scalar
measure support then extends local vanishing to any spectrum-free interval.

The legacy all-sets corollary uses the given `SpectralMeasure` representation
tie and projection monotonicity. It constructs no all-sets spectral measure,
requires no `Nontrivial H`, and imposes no measurability on its final subset.

## Provenance: the Mac line's proof, kept beside `BorelGradeUnbounded.lean` §10

Two lines of the repository proved `supp E ⊆ σ(∫ λ dE)` independently after
session 912: this module (Mac seat, commit 32aa06acd, 2026-09-27) and
`BorelGradeUnbounded.lean` §10 (commit 460a785f1, 2026-09-29). The merge keeps
both. `mathlib_debt_spectralMeasure_vanishes_off_spectrum` in
`ItFromBitBridge.lean` is proved from §10 and does not import this module; the
names here are distinct from §10's, statement for statement:

* `local_band_shift_bound` is `norm_unbOpB_idℂ_sub_smul_le_of_band` (same
  statement; here via the sharp operator bound, there via an L² integral);
* `proj_eq_zero_of_local_bands` is `proj_Ioo_eq_zero_of_forall_band` (same
  statement; here via `MeasureTheory.Measure.support`, there via a countable
  subcover);
* `local_proj_zero_of_resolvent`, `proj_Ioo_eq_zero_of_off_spectrum` and
  `proj_mem_unbDomainB_of_boundedOn` restate
  `exists_band_proj_zero_of_mem_resolventSet`,
  `proj_Ioo_eq_zero_of_forall_mem_resolventSet` and
  `proj_mem_unbDomainB_of_subset` (equivalent, differently spelled);
* `unbOpB_proj_of_boundedOn` has no twin: it generalises `unbOpB_proj_symBddSet`
  to any measurable set on which the symbol is bounded, and is the indicator
  case of the product rule `unbOpB_offDiagOpB`;
* `SpectralMeasure.proj_eq_zero_of_off_spectrum` is the retired theorem without
  its redundant `a < b`.
-/

open MeasureTheory Filter Set
namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le)

/-- A projection onto a band where the symbol is bounded belongs to its true domain. -/
theorem proj_mem_unbDomainB_of_boundedOn (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {S : Set ℝ} (hS : MeasurableSet S) {C : ℝ}
    (hb : ∀ t ∈ S, ‖f t‖ ≤ C) (x : H) :
    (E.proj S hS).toClm x ∈ unbDomainB E f := by
  show Integrable _ (scalarPVMMeasureB E ((E.proj S hS).toClm x))
  rw [scalarPVMMeasureB_proj E x hS]
  refine (integrable_const (C ^ 2)).mono'
    (hf.norm.pow_const 2).aestronglyMeasurable ?_
  refine (ae_restrict_iff' hS).mpr (Eventually.of_forall (fun t ht => ?_))
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) (hb t ht) 2

/-- On a bounded band, unbounded integration agrees with bounded integration of the restricted symbol. -/
theorem unbOpB_proj_of_boundedOn (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {S : Set ℝ} (hS : MeasurableSet S) {C : ℝ}
    (hb : ∀ t ∈ S, ‖f t‖ ≤ C)
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * f t‖ ≤ C) (x : H) :
    unbOpB E f hf ((E.proj S hS).toClm x) =
      offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t)
        ((measurable_const.indicator hS).mul hf) hbs x := by
  obtain ⟨n, hn⟩ := exists_nat_ge C
  refine tendsto_nhds_unique
    (tendsto_unbOpB E f hf (proj_mem_unbDomainB_of_boundedOn E f hf hS hb x)) ?_
  refine tendsto_atTop_of_eventually_const (i₀ := n) (fun m hm => ?_)
  have hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * symTrunc f m t) :=
    (measurable_const.indicator hS).mul (symTrunc_measurable hf m)
  have hbm : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * symTrunc f m t‖ ≤ (m : ℝ) := by
    intro t
    by_cases ht : t ∈ S
    · rw [Set.indicator_of_mem ht, one_mul]; exact symTrunc_norm_le f m t
    · rw [Set.indicator_of_notMem ht, zero_mul, norm_zero]; positivity
  have hcomp := congrArg (fun L : H →L[ℂ] H => L x)
    (offDiagOpB_proj_right_of E (symTrunc f m) (symTrunc_measurable hf m)
      (symTrunc_norm_le f m) hS hms hbm)
  simp only [ContinuousLinearMap.comp_apply] at hcomp
  rw [hcomp]
  have heq : (fun t => S.indicator (fun _ => (1 : ℂ)) t * symTrunc f m t) =
      (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t) := by
    funext t
    by_cases ht : t ∈ S
    · rw [Set.indicator_of_mem ht, one_mul, one_mul,
        symTrunc_eq_of_le ((hb t ht).trans (hn.trans (Nat.cast_le.mpr hm)))]
    · simp [Set.indicator_of_notMem ht]
  rw [offDiagOpB_congr E heq hms hbm ((measurable_const.indicator hS).mul hf) hbs]

/-- The shifted operator has norm at most the band radius on states projected into that band. -/
theorem local_band_shift_bound (E : BorelPVM H) (r ε : ℝ) (hε : 0 < ε) (x : H) :
    let S := Set.Ioo (r - ε) (r + ε)
    let y := (E.proj S measurableSet_Ioo).toClm x
    ‖unbOpB E idℂ idℂ_measurable y - (r : ℂ) • y‖ ≤ ε * ‖y‖ := by
  dsimp only
  let S := Set.Ioo (r - ε) (r + ε)
  let y := (E.proj S measurableSet_Ioo).toClm x
  let i : ℝ → ℂ := fun t => S.indicator (fun _ => (1 : ℂ)) t
  let f : ℝ → ℂ := fun t => i t * idℂ t
  let g : ℝ → ℂ := fun t => (r : ℂ) • i t
  have hi : Measurable i := measurable_const.indicator measurableSet_Ioo
  have hf : Measurable f := hi.mul idℂ_measurable
  have hg : Measurable g := measurable_const.smul hi
  have hib : ∀ t, ‖i t‖ ≤ 1 := by
    intro t
    by_cases ht : t ∈ S <;> simp [i, ht]
  have hfbOn : ∀ t ∈ S, ‖idℂ t‖ ≤ |r| + ε := by
    intro t ht
    simp only [idℂ, Complex.norm_real, Real.norm_eq_abs]
    apply abs_le.mpr
    constructor <;> have hr := le_abs_self r <;> have hr' := neg_abs_le r <;> dsimp [S] at ht <;> linarith [ht.1, ht.2]
  have hfb : ∀ t, ‖f t‖ ≤ |r| + ε := by
    intro t
    by_cases ht : t ∈ S
    · simpa [f, i, Set.indicator_of_mem ht] using hfbOn t ht
    · simp [f, i, Set.indicator_of_notMem ht]; positivity
  have hgb : ∀ t, ‖g t‖ ≤ |r| := by
    intro t
    calc ‖g t‖ = |r| * ‖i t‖ := by simp [g, Complex.norm_real, Real.norm_eq_abs]
      _ ≤ |r| * 1 := mul_le_mul_of_nonneg_left (hib t) (abs_nonneg r)
      _ = |r| := mul_one _
  have hdiff : ∀ t, ‖f t - g t‖ ≤ ε := by
    intro t
    by_cases ht : t ∈ S
    · have ht' : r - ε < t ∧ t < r + ε := ht
      simp only [f, g, i, Set.indicator_of_mem ht, one_mul, smul_eq_mul, mul_one, idℂ]
      rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
      exact abs_le.mpr ⟨by linarith [ht'.1], by linarith [ht'.2]⟩
    · simp [f, g, i, Set.indicator_of_notMem ht, le_of_lt hε]
  have hpy : (E.proj S measurableSet_Ioo).toClm y = y := proj_idemB E measurableSet_Ioo x
  have hval : unbOpB E idℂ idℂ_measurable y = offDiagOpB E f hf hfb y := by
    have h := unbOpB_proj_of_boundedOn E idℂ idℂ_measurable measurableSet_Ioo
      hfbOn hfb y
    rw [hpy] at h
    exact h
  have hgval : offDiagOpB E g hg hgb y = (r : ℂ) • y := by
    rw [offDiagOpB_const_smul E (r : ℂ) i hi hib hg hgb,
      ContinuousLinearMap.smul_apply, offDiagOpB_indicator E measurableSet_Ioo hi hib, hpy]
  have hsub := congrArg (fun L : H →L[ℂ] H => L y)
    (offDiagOpB_sub E f g hf hfb hg hgb (hf.sub hg) hdiff)
  simp only [ContinuousLinearMap.sub_apply] at hsub
  change ‖unbOpB E idℂ idℂ_measurable y - (r : ℂ) • y‖ ≤ ε * ‖y‖
  rw [hval, ← hgval, ← hsub]
  exact norm_offDiagOpB_apply_le_sharp E _ (hf.sub hg) hdiff y

/-- A bounded inverse forces every state projection onto a sufficiently small band to vanish. -/
theorem local_proj_zero_of_resolvent (E : BorelPVM H) (r : ℝ)
    (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    ∃ ε : ℝ, 0 < ε ∧
      (E.proj (Set.Ioo (r - ε) (r + ε)) measurableSet_Ioo).toClm = 0 := by
  rcases hr with ⟨hbij, R, hR⟩
  let ε : ℝ := 1 / (2 * (‖R‖ + 1))
  have hε : 0 < ε := by dsimp [ε]; positivity
  refine ⟨ε, hε, ?_⟩
  ext x
  let S := Set.Ioo (r - ε) (r + ε)
  let y := (E.proj S measurableSet_Ioo).toClm x
  have hb : ∀ t ∈ S, ‖idℂ t‖ ≤ |r| + ε := by
    intro t ht
    simp only [idℂ, Complex.norm_real, Real.norm_eq_abs]
    apply abs_le.mpr
    constructor <;> have hr := le_abs_self r <;> have hr' := neg_abs_le r <;> dsimp [S] at ht <;> linarith [ht.1, ht.2]
  have hy := proj_mem_unbDomainB_of_boundedOn E idℂ idℂ_measurable measurableSet_Ioo hb x
  let v : (unbOperatorB E idℂ idℂ_measurable).domain := ⟨y, hy⟩
  let z := (unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) v
  obtain ⟨w, hw, hRw⟩ := hR z
  have hwv : w = v := hbij.1 hw
  have hRy : R z = y := by simpa [hwv, v] using hRw
  have hlow : ‖y‖ ≤ ‖R‖ * ‖z‖ := by rw [← hRy]; exact R.le_opNorm z
  have hu : ‖z‖ ≤ ε * ‖y‖ := local_band_shift_bound E r ε hε x
  have hc : ‖R‖ * ε < 1 := by
    dsimp [ε]
    rw [mul_one_div, div_lt_one (by positivity)]
    linarith [norm_nonneg R]
  have hn : ‖y‖ = 0 := by
    have := mul_le_mul_of_nonneg_left hu (norm_nonneg R)
    nlinarith [norm_nonneg y]
  exact norm_eq_zero.mp hn
/-- Scalar measure support extends local zero bands to the entire open interval. -/
theorem proj_eq_zero_of_local_bands (E : BorelPVM H) (a b : ℝ)
    (hlocal : ∀ r ∈ Ioo a b, ∃ ε : ℝ, 0 < ε ∧
      E.proj (Ioo (r - ε) (r + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    E.proj (Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  have hm : ∀ x : H, scalarPVMMeasureB E x (Ioo a b) = 0 := by
    intro x
    apply measure_mono_null (t := (scalarPVMMeasureB E x).supportᶜ)
    · intro r hr
      obtain ⟨ε, hε, hzero⟩ := hlocal r hr
      apply Measure.notMem_support_iff_exists.mpr
      refine ⟨Ioo (r - ε) (r + ε), isOpen_Ioo.mem_nhds ?_, ?_⟩
      · constructor <;> linarith
      · rw [scalarPVMMeasureB_apply E x _ measurableSet_Ioo, hzero]
        simp [OrthogonalProjection.zero]
    · exact Measure.measure_compl_support
  have hop : (E.proj (Ioo a b) measurableSet_Ioo).toClm = 0 := by
    ext x
    have hx := hm x
    rw [scalarPVMMeasureB_apply E x _ measurableSet_Ioo] at hx
    have hn := ENNReal.ofReal_eq_zero.mp hx
    have hz : ‖(E.proj (Ioo a b) measurableSet_Ioo).toClm x‖ = 0 := by
      nlinarith [norm_nonneg ((E.proj (Ioo a b) measurableSet_Ioo).toClm x)]
    exact norm_eq_zero.mp hz
  cases heq : E.proj (Ioo a b) measurableSet_Ioo
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [heq] at hop
  exact hop


end PhysProof.BorelPVM

namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The Borel spectral projection vanishes on every open interval disjoint from the operator spectrum. -/
theorem proj_Ioo_eq_zero_of_off_spectrum (E : BorelPVM H) (a b : ℝ)
    (hspec : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∉ (unbOperatorB E idℂ idℂ_measurable).spectrum) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  apply proj_eq_zero_of_local_bands E a b
  intro r hr
  have hres : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
    simpa only [UnboundedOperator.spectrum, Set.mem_compl_iff, not_not] using hspec r hr
  obtain ⟨ε, hε, hp⟩ := local_proj_zero_of_resolvent E r hres
  refine ⟨ε, hε, ?_⟩
  cases heq : E.proj (Set.Ioo (r - ε) (r + ε)) measurableSet_Ioo
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [heq] at hp
  exact hp

end PhysProof.BorelPVM

namespace PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The existing all-sets representation has zero projection on arbitrary subsets of a spectrum-free interval. -/
theorem SpectralMeasure.proj_eq_zero_of_off_spectrum (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (a b : ℝ)
    (hspec : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∉ T.spectrum)
    (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) :
    E.pvm.proj S = OrthogonalProjection.zero := by
  apply E.pvm.proj_subset_zero S (Set.Ioo a b) hS
  have hT := BorelPVM.eq_unbOperatorB_of_representsBW T hsa E.pvm.toBorelPVM
    (E.representsBW_toBorelPVM T hsa)
  have hz := BorelPVM.proj_Ioo_eq_zero_of_off_spectrum E.pvm.toBorelPVM a b (by
    intro r hr
    rw [← hT]
    exact hspec r hr)
  exact hz

end PhysProof

assert_pure_kernel PhysProof.BorelPVM.local_proj_zero_of_resolvent
assert_pure_kernel PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum

assert_pure_kernel PhysProof.BorelPVM.proj_mem_unbDomainB_of_boundedOn
assert_pure_kernel PhysProof.BorelPVM.unbOpB_proj_of_boundedOn
assert_pure_kernel PhysProof.BorelPVM.local_band_shift_bound
assert_pure_kernel PhysProof.BorelPVM.proj_eq_zero_of_local_bands
assert_pure_kernel PhysProof.BorelPVM.proj_Ioo_eq_zero_of_off_spectrum

#check @PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum

-- Concrete boundary controls: an open gap excludes the mass at its endpoint.
example : (PhysProof.BorelPVM.dirac 1 : PhysProof.BorelPVM ℂ).proj
    (Set.Ioo (0 : ℝ) 1) measurableSet_Ioo = PhysProof.OrthogonalProjection.zero := by
  simp [PhysProof.BorelPVM.dirac]

example : ((PhysProof.BorelPVM.dirac 1 : PhysProof.BorelPVM ℂ).proj
    ({1} : Set ℝ) (measurableSet_singleton 1)).toClm (1 : ℂ) = 1 := by
  simp [PhysProof.BorelPVM.dirac, PhysProof.OrthogonalProjection.id]

/- @dashboard
id: borel_spectral_support
label: Spectral support from resolvents
phase: 1
difficulty: hard
blocks:
blockedBy: borel_grade_unbounded, spectrum
desc: Proves that spectral projection vanishes on intervals outside an operator's spectrum, using the bounded resolvent and the genuine Borel integration domain.
relevance: An independent second proof (Mac line, 2026-09-27) of the spectral-support fact that retired the reverse It-from-Bit bridge's axiom at its original signature. In the merged tree that theorem is proved in ItFromBitBridge.lean from BorelGradeUnbounded.lean §10 and does not import this module; the corollary here is the same statement without its redundant a < b. The legacy corollary assumes an existing all-sets spectral measure; it does not construct one or prove the Stone correspondence.
-/

/- PLAIN
A spectral filter cannot find weight in a band outside the operator's spectrum.
The proof compares two estimates for a state selected by a narrow band: the
bounded inverse demands more shifted output than that band permits. The only
possibility is zero selected state. Measure support joins these local facts
across the interval; existing projection laws handle all its subsets.
confidence: 97
-/

-- ===== end inlined body; the rest is resolved/PhysProof.resolved.min.lean verbatim =====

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
-- RETIRED s906 (road-001 U6): the confinement gate for
-- `weighted_stepFun_L2_convergence` is gone because the axiom is gone
-- ============================================================
-- From s801 to s906 an `assert_axiom_carriers_confined` block stood here,
-- pinning two-sided the reach of a KERNEL-REFUTED axiom: a NEW carrier failed
-- the build, and a LISTED carrier that stopped carrying failed it too, so the
-- roster could not rot into a suppression list. Its own comment said what
-- would end it — "when it lands, this line fails and the list shrinks with
-- it — that failure is the intended notification." The list shrank from 82
-- carriers (s803 measurement) to 11 across s828–s905, and to zero here.
--
-- `weighted_stepFun_L2_convergence` asserted that left-endpoint dyadic
-- sampling of a bounded MEASURABLE symbol converges in the weighted L²(μ_y)
-- sense. It is false: `weighted_stepFun_L2_convergence_refuted` (s800) is the
-- countermodel at the Dirac PVM on 1/3, and
-- `weighted_stepFun_L2_convergence_general_yields_false` (s801) derives False
-- from the general form. Both are hypothesis-form and both are
-- `assert_pure_kernel`, so both outlive the axiom they refute.
--
-- Deleted with the axiom (s906): `integralBounded` (the construction that
-- bound the false convergence) with its `_eq_pvmIntegralOp` / `_comp` /
-- `_adjoint`, the private `stepApprox_convergence` and
-- `cauchySeq_stepApprox_measurable_fixed`, and the two `integralBounded`-shaped
-- refutation records. The axiom-free cores stayed:
-- `IndicatorBddRefutation.dyadic_reading_refuted` and the strengthened
-- `stepApproxLimit_not_indicatorCalculus`, which now refutes the indicator law
-- for EVERY step-approximation limit rather than for one deleted construction.
-- The successor calculus is `pvmBorelOp` / `pvmBorelOpB` (s902), which SATISFIES
-- that law (`pvmBorelOpB_isIndicatorCalculus`).
--
-- What replaces the gate is the absence check below. A confinement gate needs
-- the axiom to exist (the ident form stops resolving; the string form reports
-- STALE PATTERN), so the instrument that watched this axiom had to be swapped
-- for one that watches that it is not here — otherwise the retirement would be
-- recorded only in prose and a re-declaration would pass silently. This is also
-- the observable form of road-001 U6's own verify clause, which asked for
-- `#axiom_carriers` to read zero: that is unmeasurable for a deleted constant.
--
-- WHY THESE TWO LINES LIVE IN THIS FILE AND NOWHERE ELSE. `assert_axiom_retired`
-- reads the environment of the file it sits in, so it is exactly as strong as
-- that file's imports: in a leaf module it passes VACUOUSLY for any axiom the
-- module does not transitively import, and a vacuous pass is indistinguishable
-- from a real one. This file is the root — it imports the whole library — so it
-- is the only position from which "absent" means absent across the tree. The
-- s906 negated control demonstrates the failure mode rather than assuming it:
-- run on a live axiom from a file that does not import its module, the command
-- passed; run with the module imported, it failed correctly and resolved the
-- mangled `_private.…` name (META/sturm-interlace-s906/probe_retired_negcontrol*.lean).
assert_axiom_retired
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"
assert_axiom_retired
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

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
-- The Clay-road spine is clean of both REFUTED axioms (s836) — now by
-- absence, not by fourteen pins (s906)
-- ============================================================
-- From s836 to s906 fourteen `assert_not_axiom_matching` lines stood here, one
-- per (spine declaration × refuted axiom): WightmanTheory, HasMassGapB,
-- SpectralMeasureB, spectral_theoremB, schwingerTwoPointB_decay and the two
-- Yang-Mills headlines, each pinned clean of `weighted_stepFun_L2_convergence`
-- and `integralBounded_indicatorBdd_tendsto_axiom`. They were the
-- build-invariant form of a sentence four sessions of measurement kept
-- circling: the declarations the Clay statement is MADE OF carry neither
-- refuted axiom.
--
-- Both axioms are now deleted — the second at s905 (road-001 step D), the first
-- at s906 (U6) — so every one of those fourteen lines had become a check that
-- cannot fail. A pin whose subject cannot exist measures nothing; the s852
-- "gates that cannot fail" finding is what this project calls that, and leaving
-- fourteen of them green would be exactly the kind of decorative assurance the
-- honest-count framework exists to refuse.
--
-- The claim they carried is not dropped. It is strengthened and moved up: the
-- two `assert_axiom_retired` lines above assert that NO axiom by either name is
-- declared anywhere in the environment. That covers every declaration in the
-- project rather than seven, and it fails loudly if either name is ever
-- re-declared — which is the only way the old pins could have fired again. The
-- spine's own purity is pinned where it belongs, by `assert_pure_kernel` on the
-- Borel-grade layer (StonesTheorem.lean, SpectralTheorem.lean,
-- SpectralGeneralCaseAudit.lean), and the two Yang-Mills headlines keep their
-- honest, named axiom dependencies (`compact_simple_classification`, the Clay
-- axiom), which the confinement gate above still pins two-sided.

-- ============================================================
-- The region-capacity witness is pure kernel (s912)
-- ============================================================
-- `objectivity_geometrically_bounded` (ObjectivityBound.lean) had ZERO
-- instantiations until s912; RegionCapacity.lean is its first use, with the
-- confinement premise hBek DERIVED from a resonator model (Wronskian frequency
-- floor + computed excitation energy) rather than assumed. The whole chain —
-- the floor lemma, the energy expectation, both hBek derivations, the
-- headlines, the Gibbs-corrected form, the three can-fail controls and the
-- two regime disclosures — rests on propext, Classical.choice and Quot.sound
-- alone.
--
-- WHY HERE AND NOT ONLY IN THE LEAF MODULES. A guard reads the environment of
-- the file it sits in (the s906 gate-blind-spot finding). The leaf modules
-- carry their own guards, which pin the declarations as compiled there; this
-- block pins the same names from the root, which imports the whole library, so
-- the invariant is checked in the one environment every consumer shares.
assert_no_sorry PhysProof.dirichlet_mode_quantized
assert_no_sorry PhysProof.dirichlet_mode_wavenumber_ge
assert_no_sorry PhysProof.QuantumDarwinism.energy_floor_diag
assert_no_sorry PhysProof.QuantumDarwinism.energyExp_diagonal
assert_no_sorry PhysProof.QuantumDarwinism.hBek_dualRail
assert_no_sorry PhysProof.QuantumDarwinism.hBek_dualRail_casimir
assert_no_sorry PhysProof.QuantumDarwinism.hBek_singleRail_uniform_casimir
assert_no_sorry PhysProof.QuantumDarwinism.hBek_singleRail
assert_no_sorry PhysProof.QuantumDarwinism.hBek_singleRail_gibbs
assert_no_sorry PhysProof.QuantumDarwinism.dualRail_objectivity
assert_no_sorry PhysProof.QuantumDarwinism.dualRail_objectivity_record
assert_no_sorry PhysProof.QuantumDarwinism.singleRail_objectivity
assert_no_sorry PhysProof.QuantumDarwinism.singleRail_objectivity_uniform
assert_no_sorry PhysProof.QuantumDarwinism.singleRail_objectivity_corrected
assert_no_sorry PhysProof.QuantumDarwinism.singleRail_dilute_breaks
assert_no_sorry PhysProof.QuantumDarwinism.dualRail_dilute_holds
assert_no_sorry PhysProof.QuantumDarwinism.dualRail_leak_breaks
assert_no_sorry PhysProof.QuantumDarwinism.singleRail_leak_breaks
assert_no_sorry PhysProof.QuantumDarwinism.dualRail_geometry_not_binding
assert_no_sorry PhysProof.QuantumDarwinism.singleRail_uniform_geometry_not_binding
assert_no_sorry PhysProof.QuantumDarwinism.singleRail_hBek_all_iff_regime
assert_pure_kernel PhysProof.dirichlet_mode_quantized
assert_pure_kernel PhysProof.dirichlet_mode_wavenumber_ge
assert_pure_kernel PhysProof.QuantumDarwinism.energy_floor_diag
assert_pure_kernel PhysProof.QuantumDarwinism.energyExp_diagonal
assert_pure_kernel PhysProof.QuantumDarwinism.hBek_dualRail
assert_pure_kernel PhysProof.QuantumDarwinism.hBek_dualRail_casimir
assert_pure_kernel PhysProof.QuantumDarwinism.hBek_singleRail_uniform_casimir
assert_pure_kernel PhysProof.QuantumDarwinism.hBek_singleRail
assert_pure_kernel PhysProof.QuantumDarwinism.hBek_singleRail_gibbs
assert_pure_kernel PhysProof.QuantumDarwinism.dualRail_objectivity
assert_pure_kernel PhysProof.QuantumDarwinism.dualRail_objectivity_record
assert_pure_kernel PhysProof.QuantumDarwinism.singleRail_objectivity
assert_pure_kernel PhysProof.QuantumDarwinism.singleRail_objectivity_uniform
assert_pure_kernel PhysProof.QuantumDarwinism.singleRail_objectivity_corrected
assert_pure_kernel PhysProof.QuantumDarwinism.singleRail_dilute_breaks
assert_pure_kernel PhysProof.QuantumDarwinism.dualRail_dilute_holds
assert_pure_kernel PhysProof.QuantumDarwinism.dualRail_leak_breaks
assert_pure_kernel PhysProof.QuantumDarwinism.singleRail_leak_breaks
assert_pure_kernel PhysProof.QuantumDarwinism.dualRail_geometry_not_binding
assert_pure_kernel PhysProof.QuantumDarwinism.singleRail_uniform_geometry_not_binding
assert_pure_kernel PhysProof.QuantumDarwinism.singleRail_hBek_all_iff_regime

-- ============================================================
-- The unbounded Borel spectral calculus is pure kernel, born identified (s913)
-- ============================================================
-- BorelGradeUnbounded.lean lands `∫ f dE` for unbounded measurable f at BorelPVM
-- grade, and in the same module proves it equal to the three other spellings of
-- `∫ λ dE` in the tree (the all-sets truncation calculus pvmUnbOperator, the clamp
-- calculus clampedIntegralUnbounded, the diagonal model diagOpMax). The bounded
-- pair integralBoundedB / offDiagOpB is identified in BorelGradeCalculus.lean.
-- Pinned here as well as in the leaves for the reason given above the s912 block:
-- only the root sees the whole library.
assert_no_sorry PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB
assert_no_sorry PhysProof.BorelPVM.unbOperatorB
assert_no_sorry PhysProof.BorelPVM.inner_unbOpB
assert_no_sorry PhysProof.BorelPVM.spectral_theoremB_operator
assert_no_sorry PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
assert_no_sorry PhysProof.BorelPVM.spectral_correspondenceB
assert_no_sorry PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB
assert_no_sorry PhysProof.ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
assert_no_sorry PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator
assert_no_sorry PhysProof.pvmRepresentsC_iff_pvmRepresentsBorel
assert_no_sorry PhysProof.SpectralMeasure.toBorelPVM_eq_lift
assert_no_sorry PhysProof.SpectralMeasure.ofBorelCalculus
assert_no_sorry PhysProof.pvmUnbFunctionalCalculus_eq_lift
assert_no_sorry PhysProof.diagOpMax_eq_unbOperatorB

assert_pure_kernel PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB
assert_pure_kernel PhysProof.BorelPVM.inner_unbOpB
assert_pure_kernel PhysProof.BorelPVM.spectral_theoremB_operator
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
assert_pure_kernel PhysProof.BorelPVM.spectral_correspondenceB
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
assert_pure_kernel PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator
assert_pure_kernel PhysProof.pvmRepresentsC_iff_pvmRepresentsBorel
assert_pure_kernel PhysProof.SpectralMeasure.toBorelPVM_eq_lift
assert_pure_kernel PhysProof.SpectralMeasure.ofBorelCalculus
assert_pure_kernel PhysProof.pvmUnbFunctionalCalculus_eq_lift
assert_pure_kernel PhysProof.diagOpMax_eq_unbOperatorB

-- ============================================================
-- supp(E) ⊆ σ(T): the Mathlib-debt axiom of s258 is a theorem (s913)
-- ============================================================
-- `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (ItFromBitBridge.lean) was
-- an axiom from session 258 to session 913. It is now a THEOREM with the same name
-- and the same statement, proved from the Borel-grade support lemma
-- (BorelGradeUnbounded.lean §10) — a name-preserving retirement. Two pins, both of
-- which only this root can make non-vacuously (an environment scan reads only the
-- asserting file's imports — the s906 gate-blind-spot finding):
--   * `assert_axiom_retired` fails if ANY axiom by that name is declared again;
--   * `assert_pure_kernel` fails unless the theorem's closure is exactly the kernel
--     three — so neither a reintroduced axiom nor a `sorry` can pass silently.
-- The s913 identification sweep's additions (diagGapOperator, the operator-level
-- lift at a bounded symbol, the Borel-grade sampling operators, the Mathlib CFC,
-- spectralUnitaryOp) and its two negative controls are pinned here too.
assert_axiom_retired "PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum"
assert_no_sorry PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
assert_pure_kernel PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
assert_pure_kernel PhysProof.BorelPVM.exists_band_proj_zero_of_mem_resolventSet
assert_pure_kernel PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet
assert_pure_kernel PhysProof.UnboundedOperator.norm_le_of_mem_resolventSet
assert_pure_kernel PhysProof.bit_implies_it_unconditional
assert_pure_kernel PhysProof.eq_unbOperatorB_of_spectralMeasure
assert_pure_kernel PhysProof.diagGapOperator_eq_unbOperatorB
assert_pure_kernel PhysProof.diagOnBasis_eq_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB_eq_ofContinuousLinearMap
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_ofContinuousLinearMap
assert_pure_kernel PhysProof.BorelPVM.stepApprox_eq_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM
assert_pure_kernel PhysProof.spectralUnitaryOp_eq_pvmBorelOp
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB_dirac_iIdℂ_not_selfAdjoint
assert_pure_kernel PhysProof.BorelPVM.inner_unbOpB_y_arbitrary_false
assert_pure_kernel PhysProof.BorelPVM.representsBW_iff_dom_tie
assert_pure_kernel PhysProof.tfc_eq_symTrunc
assert_pure_kernel PhysProof.truncFun_eq_symTrunc
assert_pure_kernel PhysProof.BoundedTransformLift.resolvent_eq_offDiagOpB_of_representsBW
assert_pure_kernel PhysProof.BoundedTransformLift.boundedTransformClm_eq_offDiagOpB

-- ============================================================
-- σ(T) ⊆ supp(E): the support hypothesis is a theorem (s913)
-- ============================================================
-- The converse of the vanishing theorem above: a band of spectral projection zero puts
-- its centre in the resolvent set (BorelGradeUnbounded.lean §12), so the two support
-- predicates of ItFromBitBridge.lean are theorems of every spectral measure, and the
-- bridge theorems have companions with `hE_support` discharged.
assert_pure_kernel PhysProof.BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero
assert_pure_kernel PhysProof.BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_unbOpB
assert_pure_kernel PhysProof.BorelPVM.unbOpB_offDiagOpB
assert_pure_kernel PhysProof.spectralMeasure_supportsSpectrum
assert_pure_kernel PhysProof.spectralMeasureB_supportsSpectrumB
assert_pure_kernel PhysProof.bit_implies_it_of_uniform_gap
assert_pure_kernel PhysProof.it_from_bit_bridge_unconditional
assert_pure_kernel PhysProof.it_from_bit_bridgeB_unconditional
assert_pure_kernel PhysProof.spectralMeasureB_vanishes_off_spectrum
assert_pure_kernel PhysProof.numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one

-- ============================================================
-- Stone's theorem: the Mathlib-debt axiom of s250 is a theorem (s913)
-- ============================================================
-- `stones_theorem_bijection_nontrivial_axiom` (StonesTheorem.lean) was an axiom from
-- session 250 to session 913. It is now a THEOREM with the same name and statement:
-- the Borel-grade Stone group ∫ e^{itλ} dE, its generator identified with ∫ λ dE, and
-- group-from-generator uniqueness (section StonePortB). Same two pins as above, for the
-- same reason; `stones_theorem_unconditional`, the full bijection, is pure kernel.
assert_axiom_retired "PhysProof.stones_theorem_bijection_nontrivial_axiom"
assert_no_sorry PhysProof.stones_theorem_bijection_nontrivial_axiom
assert_pure_kernel PhysProof.stones_theorem_bijection_nontrivial_axiom
assert_pure_kernel PhysProof.stones_theorem_unconditional
assert_pure_kernel PhysProof.stonesEquivB
assert_pure_kernel PhysProof.BorelPVM.stoneGroupB
assert_pure_kernel PhysProof.BorelPVM.generator_stoneGroupB
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.eq_of_generator_eq
assert_pure_kernel PhysProof.spectralUnitaryGroup_eq_stoneUnitaryB

-- ============================================================
-- Mac line (sourcehut/main, 2026-09-27 .. 2026-10-04): the pins its root made
-- ============================================================
-- The Mac seat built the same targets on its own line and pinned its own headline
-- set from this root. Its pins that repeat a line above were dropped at the merge
-- (20 exact duplicates, including both `assert_axiom_retired` lines); the lines
-- below are the ones this file did not already carry.
-- `BorelSpectralSupport.lean` is the Mac line's independent proof of supp(E) ⊆ σ(T):
-- the statements of BorelGradeUnbounded.lean §10 under distinct names, plus the
-- retired theorem without its redundant `a < b`. The retired theorem above is
-- proved from §10; both proofs are pinned.
-- `diagOpMax_representsBW` is this line's name for the Mac line's `diag_representsBW`
-- (same statement, same proof term); one declaration is kept, under this name.
-- Not carried: `assert_not_axiom PhysProof.stones_theorem_unconditional uses
-- PhysProof.stones_theorem_bijection_nontrivial_axiom`. Its second argument is a
-- theorem on both lines, and `assert_not_axiom` reads axiom closures only, so it
-- passes whatever the first argument rests on; `assert_axiom_retired` and
-- `assert_pure_kernel PhysProof.stones_theorem_unconditional` above carry its intent.
assert_pure_kernel PhysProof.BorelPVM.eq_unbOperatorB_of_representsBW
assert_pure_kernel PhysProof.BorelPVM.norm_unbOpB_sq
assert_pure_kernel PhysProof.BorelPVM.idOp_eq_unbOperatorB_dirac_one
assert_pure_kernel PhysProof.BorelPVM.idOp_ne_unbOperatorB_dirac_neg
assert_pure_kernel PhysProof.integrable_sq_of_bddAbove_clampIntegrals
assert_pure_kernel PhysProof.SpectralMeasure.representsBW_toBorelPVM
assert_pure_kernel PhysProof.SpectralMeasure.representsBorel_of_structure
assert_pure_kernel PhysProof.diagOpMax_representsBW
assert_pure_kernel PhysProof.BorelPVM.local_proj_zero_of_resolvent
assert_pure_kernel PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.generator_injective
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq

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
