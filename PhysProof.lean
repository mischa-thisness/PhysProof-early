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

-- Reviewed concrete constructions, session1020
import PhysProof.Algebra.LieGroup.EuclideanSpinIsometricEmbedding
import PhysProof.Algebra.LieGroup.EuclideanSpinBlockInclusion
import PhysProof.Physics.QFT.FreeField.FreeScalarVacuumCyclicity
import PhysProof.Physics.QFT.FreeField.FreeScalarTranslationSpectrum
import PhysProof.Physics.QFT.FreeField.FreeScalarVacuumSpectralProjection
import PhysProof.Physics.QFT.FreeField.FreeScalarEuclideanDecay
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastDiagonalApproximation
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumRecordDiscrimination
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumPerfectRecords
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumRecordNondisturbance
import PhysProof.Algebra.LieGroup.E8SimpleRootGeometry

-- Reviewed actual algebra, quantum records and analytic clustering, session1023
import PhysProof.Algebra.LieGroup.E8GeckContravariantForm
import PhysProof.Algebra.LieGroup.E8GeckRealStructure
import PhysProof.Algebra.LieGroup.PositiveAdjointMatrixLieAlgebra
import PhysProof.Algebra.LieGroup.SpecialOrthogonalGivensGeneration
import PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareSurjective
import PhysProof.Analysis.ComplexAnalysis.AnalyticCollarDecay
import PhysProof.Analysis.ComplexAnalysis.RealAxisGluing
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumHolevoSaturation
import PhysProof.Physics.QFT.FreeField.FreeScalarAnalyticGluing
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityDecay
import PhysProof.Physics.QFT.FreeField.FreeScalarSpatialExponentialClustering

-- Reviewed actual E8 roots, pointer dephasing and Lorentz covariance
import PhysProof.Algebra.LieGroup.E8GeckKillingForm
import PhysProof.Algebra.LieGroup.E8GeckRootIdentification
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastPointerDephasing
import PhysProof.Physics.QFT.FreeField.FreeScalarLorentzFrameClustering

-- Reviewed compact algebra, split simplicity, information loss and invariant distance
import PhysProof.Algebra.LieGroup.E8GeckCompactDual
import PhysProof.Algebra.LieGroup.E8GeckSimplicity
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastInformationLoss
import PhysProof.Physics.QFT.FreeField.FreeScalarInvariantDistanceClustering

-- Reviewed compact E8 simplicity, quantum optimization and time-width clustering
import PhysProof.Algebra.LieGroup.E8GeckCompactComplexification
import PhysProof.Algebra.LieGroup.E8GeckCompactSimplicity
import PhysProof.Algebra.LieGroup.E8GeckScalarCentroid
import PhysProof.Foundations.QuantumDarwinism.FiniteQuantumProjectiveDiscord
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastConditionalIndependence
import PhysProof.Physics.QFT.FreeField.FreeScalarSubregionClustering
import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

-- Reviewed E8 automorphisms/derivations, common pointers, joint support and GUT Spin diagram
import PhysProof.Algebra.LieGroup.E8GeckCompactAutomorphism
import PhysProof.Algebra.LieGroup.E8GeckCompactDerivation
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastCommonPointer
import PhysProof.Physics.GUT.GUTStandardModelSpinDiagram
import PhysProof.Physics.QFT.FreeField.FreeScalarMassiveJointSupport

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
import PhysProof.Validation.CondensedMatter.CasimirResonanceBridge
import PhysProof.Validation.CondensedMatter.CasimirCalibrationBridge
import PhysProof.Validation.CondensedMatter.CasimirFiniteMotionBridge
import PhysProof.Validation.CondensedMatter.CasimirEnergyBridge
import PhysProof.Validation.CondensedMatter.CasimirPotentialBridge
import PhysProof.Validation.CondensedMatter.CasimirLocalGapBridge
import PhysProof.Validation.CondensedMatter.JosephsonDynamicsBridge
import PhysProof.Validation.CondensedMatter.ThermalPartitionBridge
import PhysProof.Validation.MetrologySensitivityBridge
import PhysProof.Validation.MetrologyOptimalPhaseBridge
import PhysProof.Validation.MetrologyDetectionBridge
import PhysProof.Validation.MetrologyEstimatorBridge
import PhysProof.Validation.MetrologyConfidenceBridge
import PhysProof.Validation.PageWoottersConditioningBridge
import PhysProof.Validation.PageWoottersClockPOVMBridge
import PhysProof.Validation.PageWoottersTwoTimeBridge
import PhysProof.Validation.PageWoottersFiniteWindowBridge
import PhysProof.Validation.QuantumInfo.AharonovBohmInterferenceBridge
import PhysProof.Validation.QuantumInfo.AharonovBohmVisibilityBridge
import PhysProof.Validation.QuantumInfo.AharonovBohmPhaseChannelBridge
import PhysProof.Validation.QuantumInfo.AharonovBohmLocalDetectionBridge
import PhysProof.Validation.QuantumInfo.AntibunchingSourceTest
import PhysProof.Validation.QuantumInfo.AntibunchingBackgroundBridge
import PhysProof.Validation.QuantumInfo.GHZBipartitionBridge
import PhysProof.Validation.QuantumInfo.QDBiseparableBridge
import PhysProof.Validation.QuantumInfo.QDBranchingBBridge
import PhysProof.Validation.QuantumInfo.QDDensityWitnessBridge
import PhysProof.Validation.QuantumInfo.QDRepeatedWitnessBridge
import PhysProof.Validation.QuantumInfo.QDReadoutBridge
import PhysProof.Validation.QuantumInfo.QDAttemptedTrialsBridge
import PhysProof.Validation.QuantumInfo.SorkinEnsembleBridge
import PhysProof.Validation.TheoPhysEvalGeminiTest
import PhysProof.Validation.TheoPhysEvalGPT6Test
import PhysProof.Foundations.InformationThermodynamics.ThermoTriangle
import PhysProof.Foundations.InformationThermodynamics.CanonicalFeedback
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
import PhysProof.Algebra.LieGroup.SU2Sphere
import PhysProof.Algebra.LieGroup.SpecialOrthogonalGroup
import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Algebra.LieGroup.OctonionAutomorphismNorm
import PhysProof.Algebra.LieGroup.OctonionAutomorphismNSS
import PhysProof.Algebra.LieGroup.OctonionQuaternionStabilizer
import PhysProof.Algebra.LieGroup.OctonionAutomorphismConnected
import PhysProof.Algebra.LieGroup.OctonionAutomorphismGeneration
import PhysProof.Algebra.LieGroup.OctonionImaginaryAction
import PhysProof.Algebra.LieGroup.OctonionInvariantQuaternion
import PhysProof.Algebra.LieGroup.OctonionNormalSubgroupElements
import PhysProof.Algebra.LieGroup.OctonionQuaternionCommutator
import PhysProof.Algebra.LieGroup.OctonionQuaternionFixerCenter
import PhysProof.Algebra.LieGroup.OctonionQuaternionConjugacy
import PhysProof.Algebra.LieGroup.OctonionQuaternionNormalSubgroup
import PhysProof.Algebra.LieGroup.OctonionAutomorphismSimple
import PhysProof.Algebra.LieGroup.G2CompactSimpleConstruction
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
import PhysProof.Geometry.FiberBundle.PlanarPathLift
import PhysProof.Geometry.FiberBundle.SmoothPlanarConnection
import PhysProof.Geometry.FiberBundle.PlanarAtlasExamples
import PhysProof.Geometry.FiberBundle.PathReparameterization
import PhysProof.Geometry.FiberBundle.QuaternionSphere
import PhysProof.Geometry.FiberBundle.QuaternionSphereAction
import PhysProof.Geometry.FiberBundle.QuaternionSphereFrame
import PhysProof.Geometry.FiberBundle.QuaternionSphereSmooth
import PhysProof.Geometry.FiberBundle.QuaternionSphereCurve
import PhysProof.Geometry.FiberBundle.QuaternionAtlasLift
import PhysProof.Geometry.FiberBundle.QuaternionBundleGeometry
import PhysProof.Geometry.FiberBundle.NormedBaseTransport
import PhysProof.Geometry.FiberBundle.QuaternionBaseManifold
import PhysProof.Geometry.FiberBundle.NormedBaseFrame
import PhysProof.Geometry.FiberBundle.NormedBaseGeometry
import PhysProof.Geometry.FiberBundle.NormedBasePullback
import PhysProof.Geometry.FiberBundle.NormedBaseAtlas
import PhysProof.Geometry.FiberBundle.NormedBaseBundle
import PhysProof.Geometry.FiberBundle.HolonomyIdentification
import PhysProof.Geometry.FiberBundle.HolonomyRateSharp
import PhysProof.Geometry.FiberBundle.CubicRateRefuted
import PhysProof.Geometry.FiberBundle.PlaquetteModel
import PhysProof.Geometry.FiberBundle.GeneralC1Assembly
import PhysProof.Geometry.FiberBundle.SecondOrderTransport
import PhysProof.Geometry.FiberBundle.HorizontalLiftGap
import PhysProof.Geometry.FiberBundle.HorizontalLiftChoice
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
import PhysProof.Analysis.UnboundedOperator.BorelSpectralSupport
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
import PhysProof.Analysis.Measure.Kolmogorov
import PhysProof.Analysis.Measure.CylindricalExtension

-- Analysis: Hermitian operators in-house build queue (charter Layer 1)
import PhysProof.Analysis.Hermitian.CourantFischerMinMax
import PhysProof.Analysis.Hermitian.CauchyInterlacing

-- Analysis: Functional Integrals & Spectral Gap Structure
import PhysProof.Analysis.FunctionalIntegral.GaussianMeasure
import PhysProof.Analysis.FunctionalIntegral.ReflectionPositivity
import PhysProof.Analysis.SpectralGap.CorrelationDecay
import PhysProof.Analysis.SpectralGap.MeasureLogSobolev
import PhysProof.Validation.CosmologyGravity.HawkingRadiatedEnergy
import PhysProof.Validation.QuantumInfo.DerivedQuantumBenchmarks
import PhysProof.Physics.QFT.Constructive.ActivatedPlaquette
import PhysProof.Topology.SphereCover
import PhysProof.Combinatorics.PlaneColoring.Bounds

-- Physics: Classical Mechanics & Field Theory
import PhysProof.Physics.Classical.Lagrangian
import PhysProof.Physics.Classical.Hamiltonian
import PhysProof.Physics.Classical.Noether
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Physics.Classical.Maxwell

-- Physics: Quantum Mechanics
import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Physics.Quantum.SchrodingerEquation
import PhysProof.Physics.Quantum.HydrogenForm
import PhysProof.Physics.Quantum.CoulombAction
import PhysProof.Physics.Quantum.CoulombDomain
import PhysProof.Physics.Quantum.CoulombSchwartzOperator
import PhysProof.Physics.Quantum.CoulombGreen
import PhysProof.Physics.Quantum.CoulombSymmetry
import PhysProof.Physics.Quantum.CoulombRelativeBound
import PhysProof.Physics.Quantum.FreeKinetic
import PhysProof.Physics.Quantum.KineticResolvent
import PhysProof.Physics.Quantum.KineticMultiplierCore
import PhysProof.Physics.Quantum.FreeKineticCore
import PhysProof.Physics.Quantum.CoulombGraphExtension
import PhysProof.Analysis.UnboundedOperator.ConjugateBoundedRange
import PhysProof.Physics.Quantum.FreeKineticResolvent
import PhysProof.Physics.Quantum.CoulombResolvent
import PhysProof.Physics.Quantum.CoulombRealization
import PhysProof.Physics.Quantum.CoulombCharge
import PhysProof.Analysis.UnboundedOperator.RealResolventCriterion
import PhysProof.Physics.Quantum.GridEntropy
import PhysProof.Physics.Quantum.GridProductGround
import PhysProof.Physics.Quantum.GridLocalOperator
import PhysProof.Physics.Quantum.GridLocalAction
import PhysProof.Physics.Quantum.GridLocalUnitary
import PhysProof.Physics.Quantum.GridUnitaryGround
import PhysProof.Physics.Quantum.GridLocalSupport
import PhysProof.Physics.Quantum.GridEdgeGround
import PhysProof.Physics.Quantum.GridComplementEntropy
import PhysProof.Physics.Quantum.LocalEntropyChange
import PhysProof.Physics.Quantum.GridNestedReduction
import PhysProof.Physics.Quantum.GridCrossingEntropy
import PhysProof.Physics.Quantum.GridRegionState
import PhysProof.Physics.Quantum.GridBellControl
import PhysProof.Physics.Quantum.GridBellGate
import PhysProof.Physics.Quantum.GridCircuitEntropy
import PhysProof.Physics.Quantum.GridEdgeCircuit
import PhysProof.Targets.GridAreaLaw
import PhysProof.Targets.GridCircuitBoundary
import PhysProof.Targets.GridIsoperimetry
import PhysProof.Foundations.Complexity.QMA
import PhysProof.Foundations.Complexity.QMAUnitary
import PhysProof.Foundations.Complexity.QMAClassical
import PhysProof.Foundations.Complexity.QMAReversible
import PhysProof.Foundations.Complexity.QMAGateAction
import PhysProof.Foundations.Complexity.QMAToffoli
import PhysProof.Foundations.Complexity.PolyTimeClosure
import PhysProof.Foundations.Complexity.CookLevin.PortChecks
import PhysProof.Foundations.Complexity.CookLevin.FiniteAlphabetBridge
import PhysProof.Foundations.Complexity.CookLevin.Encoding
import PhysProof.Foundations.Complexity.CookLevin.FramingMachine
import PhysProof.Foundations.Complexity.CookLevin.PolynomialMachine
import PhysProof.Foundations.Complexity.CookLevin.UnaryCompare
import PhysProof.Foundations.Complexity.CookLevin.PairSplitMachine
import PhysProof.Foundations.Complexity.CookLevin.CertificatePadding
import PhysProof.Foundations.Complexity.CookLevin.EmbeddingChecks
import PhysProof.Foundations.Complexity.CookLevin.UnaryPadding
import PhysProof.Foundations.Complexity.CookLevin.FrameValidityMachine
import PhysProof.Foundations.Complexity.CookLevin.FrameDecoderMachine
import PhysProof.Foundations.Complexity.CookLevin.EnvelopeRoundTrip
import PhysProof.Foundations.Complexity.CookLevin.VerifierAssembly
import PhysProof.Foundations.Complexity.CookLevin.ReverseVerifier
import PhysProof.Foundations.Complexity.CookLevin.SerializedTableau
import PhysProof.Foundations.Complexity.CookLevin.CNFFamilyMachine
import PhysProof.Foundations.Complexity.CookLevin.TimedTableau
import PhysProof.Foundations.Computability.CounterUniversality.PortChecks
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
import PhysProof.Physics.Quantum.PostselectedTeleportation
import PhysProof.Physics.Quantum.AharonovBohmInterference
import PhysProof.Physics.Quantum.AharonovBohmVisibility
import PhysProof.Physics.Quantum.AharonovBohmPhaseChannel
import PhysProof.Physics.Quantum.AharonovBohmLocalMeasurement
import PhysProof.Physics.Quantum.GHZFidelityWitness
import PhysProof.Physics.Quantum.GHZBipartitionMap
import PhysProof.Physics.Quantum.BranchingStateFidelity
import PhysProof.Physics.Quantum.BranchingStateCuts
import PhysProof.Physics.Quantum.FiniteEnsembleWitness
import PhysProof.Physics.Quantum.RepeatedMeasurementWitness
import PhysProof.Physics.Quantum.BinaryReadoutChannel
import PhysProof.Physics.Quantum.AttemptedMeasurementTrials
import PhysProof.Physics.Quantum.MetrologySensitivity
import PhysProof.Physics.Quantum.MetrologyOptimalPhase
import PhysProof.Physics.Quantum.MetrologyDetectionChannel
import PhysProof.Physics.Quantum.FiniteMetrologyEstimator
import PhysProof.Physics.Quantum.MetrologyConfidence
import PhysProof.Physics.Quantum.PageWoottersConditioning
import PhysProof.Physics.Quantum.PageWoottersClockPOVM
import PhysProof.Physics.Quantum.PageWoottersTwoTimeInstrument
import PhysProof.Physics.Quantum.PageWoottersFiniteWindow
import PhysProof.Physics.Quantum.NeutronGravityPhase
import PhysProof.Physics.Quantum.SemiclassicalPhotonCounting
import PhysProof.Physics.Quantum.PhotonCountingBackground
import PhysProof.Physics.Quantum.SorkinDetectorResponse
import PhysProof.Physics.Quantum.SorkinEnsembleEstimator
import PhysProof.Physics.Quantum.ClassicalHOM
import PhysProof.Physics.Quantum.HOMDetectionResponse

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
import PhysProof.Physics.CondensedMatter.JosephsonTwoMode
import PhysProof.Physics.CondensedMatter.PartitionNoise
import PhysProof.Physics.CondensedMatter.ThermalPartitionNoise
import PhysProof.Physics.CondensedMatter.TorsionalResonance
import PhysProof.Physics.CondensedMatter.TorsionalCalibration
import PhysProof.Physics.CondensedMatter.TorsionalFiniteMotion
import PhysProof.Physics.CondensedMatter.TorsionalEnergy
import PhysProof.Physics.CondensedMatter.TorsionalPotentialError
import PhysProof.Physics.CondensedMatter.TorsionalLocalPotential

-- Physics: QFT Free Fields & Fock Space
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Physics.QFT.FreeField.PauliJordan
import PhysProof.Physics.QFT.FreeField.PauliJordanWaveEquation
import PhysProof.Physics.QFT.FreeField.PauliJordanInitialData
import PhysProof.Physics.QFT.FreeField.PauliJordanTimeSlicing
import PhysProof.Physics.QFT.FreeField.PauliJordanTimeEvolution
import PhysProof.Physics.QFT.FreeField.PauliJordanClassicalSolution
import PhysProof.Physics.QFT.FreeField.PauliJordanLocalEnergy
import PhysProof.Physics.QFT.FreeField.PauliJordanLocalizedEnergy
import PhysProof.Physics.QFT.FreeField.PauliJordanConeWeight
import PhysProof.Physics.QFT.FreeField.PauliJordanFinitePropagation
import PhysProof.Physics.QFT.FreeField.PauliJordanCausalSupport
import PhysProof.Physics.QFT.FreeField.FreeScalarLocality
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiCovariance
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiLocallyFinite
import PhysProof.Physics.QFT.FreeField.ScalarMassGapConstruction
import PhysProof.Physics.QFT.FreeField.ScalarFieldSignDefect

-- Physics: QFT Axiomatic Frameworks
import PhysProof.Physics.QFT.Axioms.PoincareGroup
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import PhysProof.Physics.QFT.Axioms.OSTheoryCollapse
import PhysProof.Physics.QFT.Axioms.SchwartzTestFunctions
import PhysProof.Physics.QFT.Axioms.SchwartzPositiveControls
import PhysProof.Physics.QFT.Axioms.HaagKastler
import PhysProof.Physics.QFT.Axioms.Reconstruction
-- Physics: QFT Constructive Methods & Renormalization
import PhysProof.Physics.QFT.Renormalization.EpsteinGlaser
import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import PhysProof.Physics.QFT.Constructive.WilsonConfiguration
import PhysProof.Physics.QFT.Constructive.WilsonGibbsMeasure
import PhysProof.Physics.QFT.Constructive.LatticeRectangle
import PhysProof.Physics.QFT.Constructive.WilsonPlaquetteGraph
import PhysProof.Physics.QFT.Constructive.PlaquetteExpectation
import PhysProof.Physics.QFT.Constructive.RectangleExpectation
import PhysProof.Physics.QFT.Constructive.HaarPointExpectation
import PhysProof.Physics.QFT.Constructive.RectangleHaarPoint
import PhysProof.Physics.QFT.Constructive.GibbsDensityIntegral
import PhysProof.Physics.QFT.Constructive.LoopObservableNondegenerate
import PhysProof.Physics.QFT.Constructive.HaarMomentDerivative
import PhysProof.Physics.QFT.Constructive.PlaquettePositivity
import PhysProof.Physics.QFT.Constructive.WilsonPlaquetteBounds
import PhysProof.Physics.QFT.Constructive.WilsonActivatedMeasure
import PhysProof.Physics.QFT.Constructive.WilsonActivatedDomination
import PhysProof.Physics.QFT.Constructive.WilsonPlaquettePaths
import PhysProof.Physics.QFT.Constructive.WilsonActivatedTwoCopy
import PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectivity
import PhysProof.Physics.QFT.Constructive.WilsonActivatedSwap
import PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectionBound
import PhysProof.Physics.QFT.Constructive.WilsonCovarianceComparison
import PhysProof.Physics.QFT.Constructive.WilsonTorusGauge
import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecay
import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecayGeneral
import PhysProof.Physics.QFT.Constructive.WilsonLatticeSeparation
import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecayRate
import PhysProof.Physics.QFT.Constructive.WilsonLoopClustering
import PhysProof.Physics.QFT.Constructive.WilsonAxisTwoPoint
import PhysProof.Physics.QFT.Constructive.WilsonTorusNondegenerate
import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingExample
import PhysProof.Physics.QFT.Constructive.WilsonLoopSelection
import PhysProof.Physics.QFT.Constructive.WilsonTorusGaugeMeasure
import PhysProof.Physics.QFT.Constructive.WilsonOpenPathSelection
import PhysProof.Physics.QFT.Constructive.WilsonGibbsResponse
import PhysProof.Physics.QFT.Constructive.WilsonFullPlaquetteSign
import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import PhysProof.Physics.QFT.Constructive.WilsonFiniteTorusSign
import PhysProof.Physics.QFT.Constructive.WilsonLinkReflectionBounds
import PhysProof.Physics.QFT.Constructive.WilsonEvenTorusReflection
import PhysProof.Physics.QFT.Constructive.WilsonEvenTorusLinkReflection
import PhysProof.Physics.QFT.Constructive.WilsonEvenTorusRectangleTower
import PhysProof.Physics.QFT.Constructive.WilsonBlockResampling
import PhysProof.Physics.QFT.Constructive.WilsonBlockConditionalExpectation
import PhysProof.Physics.QFT.Constructive.WilsonBlockL2
import PhysProof.Physics.QFT.Constructive.WilsonBlockKernel
import PhysProof.Physics.QFT.Constructive.WilsonBlockTower
import PhysProof.Physics.QFT.Constructive.WilsonBlockOperator
import PhysProof.Physics.QFT.Constructive.WilsonBlockDynamics
import PhysProof.Physics.QFT.Constructive.TransferMatrix
import PhysProof.Physics.QFT.Constructive.TransferMatrixKernelAudit
import PhysProof.Physics.QFT.Constructive.WilsonOSTransferKernel
import PhysProof.Physics.QFT.Constructive.WilsonTransferSquareRoot
import PhysProof.Physics.QFT.Constructive.WilsonTransferL2
import PhysProof.Physics.QFT.Constructive.WilsonTransferL2SquareRoot
import PhysProof.Physics.QFT.Constructive.ContinuumLimit
import PhysProof.Physics.QFT.Constructive.ClusterExpansion
import PhysProof.Physics.QFT.Constructive.WickRotation
import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit
import PhysProof.Physics.QFT.Constructive.RenormalizationGroup
import PhysProof.Physics.QFT.Constructive.RenormalizationGroupStatementAudit
import PhysProof.Physics.QFT.Constructive.SymmetryRecovery
import PhysProof.Physics.QFT.Constructive.LatticeLimit
import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
import PhysProof.Physics.QFT.Constructive.SpectralCorrelationDecay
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
import PhysProof.Foundations.Metatheory.Lean4LeanContextErasureBoundary

-- Foundations: Digital Physics Extensions (Phase 6A)
import PhysProof.Foundations.CellularAutomata
import PhysProof.Foundations.ReversibleComputation
import PhysProof.Foundations.TrianglePattern
import PhysProof.Computable.HydrogenSpectrum
-- Keep the published forwarding import in the full-build and replay surface.
import PhysProof.Computable.HydrogenDiracEnclosure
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
-- Foundations: ProofEconomy + Metatheory (Phase 10 — Math 2.0, Compiled,
-- Papers/math-2-0/, V1.0 at /math-2-0; Tao's Caltech 2026 lecture and AI-views page)
import PhysProof.Foundations.ProofEconomy.FilterPrecision
import PhysProof.Foundations.ProofEconomy.RedBlueTeam
import PhysProof.Foundations.ProofEconomy.Renewal
import PhysProof.Foundations.ProofEconomy.Frontier
import PhysProof.Foundations.ProofEconomy.LivingNetwork
import PhysProof.Foundations.Metatheory.TaoMath2
import PhysProof.Validation.Math2Test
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
import PhysProof.Foundations.Pregeometry.PoissonCount
import PhysProof.Foundations.Pregeometry.PoissonSpatial
import PhysProof.Foundations.Pregeometry.PoissonSpatialLaw
import PhysProof.Foundations.Pregeometry.PoissonSpatialIndependence
import PhysProof.Foundations.Pregeometry.PoissonSpatialFiniteIndependence
import PhysProof.Foundations.Pregeometry.PoissonSpatialCountingMeasure
import PhysProof.Foundations.Pregeometry.PoissonSpatialNoncollision
import PhysProof.Foundations.Pregeometry.PoissonSpatialLaplace
import PhysProof.Foundations.Pregeometry.PoissonSpatialRestriction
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
import PhysProof.Physics.GUT.ElectroweakHiggs
import PhysProof.Physics.GUT.YukawaFermionMasses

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
import PhysProof.Mathlib.LpSeparable

-- Axiom Layer (Mathlib debt tracking)
import PhysProof.Axioms.MathLibDebt
import PhysProof.Axioms.DegenerateStatements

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
import PhysProof.Analysis.UnboundedOperator.JointBorelRectangles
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
import PhysProof.Validation.QuantumInfo.IdentityCapacityBenchmark
import PhysProof.Analysis.ComplexAnalysis.PortChecks
import PhysProof.Analysis.ModularTheory.StoneBridge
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
import PhysProof.Validation.QuantumInfo.CHSHCorpusTest
import PhysProof.Validation.CosmologyGravity.GW250114MassesTest
import PhysProof.Validation.ParticlePhysics.ChargeAndUnitarityTest
import PhysProof.Validation.LandauerLadderTest
import PhysProof.Validation.ParticlePhysics.HydrogenLikeLadderTest
import PhysProof.Validation.Omnibus
import PhysProof.Validation.Unified
import PhysProof.Foundations.Metatheory.PvsNPCompiled

-- Foundations: compression progress (Phase 10 — Juergen Schmidhuber, "Simple
-- Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness,
-- Attention, Curiosity, Creativity, Art, Science, Music, Jokes", J. SICE 48(1)
-- 21-32 (2009), doi:10.11499/sicejl.48.21). Uncomputability of least-index
-- Kolmogorov complexity for Mathlib's Code numbering with no computable
-- stopping rule for its fuel-bounded approximation; the first in-tree Bayesian
-- layer (expected surprise = mutual information, Lindley 1956); the accounting
-- identity of compression-progress reward; a shorter It-from-Bit gap detector
-- correct on unary encodings. Scoping evidence: META/schmidhuber-scope-2026-10-04/.
import PhysProof.Foundations.InformationTheory.CompressionProgress
import PhysProof.Foundations.AlgorithmicInfo.KolmogorovUncomputable
import PhysProof.Foundations.InformationTheory.BayesMixture
import PhysProof.Foundations.ItFromBit.ShortGapDetector
import PhysProof.Foundations.ItFromBit.CertifiedSuperoptimization
import PhysProof.Foundations.InformationTheory.CuriosityRewards
import PhysProof.Foundations.InformationTheory.CompassionateDecision
import PhysProof.Foundations.InformationTheory.CompassionateDecisionAudit
import PhysProof.Foundations.InformationTheory.PrequentialProgress
import PhysProof.Foundations.InformationTheory.BayesLearnerProgress
import PhysProof.Foundations.Metatheory.SchmidhuberCompiled
import PhysProof.Foundations.Metatheory.TheoPhysEvalGemini
import PhysProof.Validation.TheoPhysEvalClaudeTest
import PhysProof.Interactive.Explore
import PhysProof.Algebra.LieGroup.EuclideanSpinConjugation
import PhysProof.Algebra.LieGroup.EuclideanSpinReflectionLifts
import PhysProof.Algebra.LieGroup.EuclideanSpinUnitFactorization
import PhysProof.Algebra.LieGroup.EuclideanCliffordContractionKernel
import PhysProof.Algebra.LieGroup.EuclideanSpinActionKernel
import PhysProof.Algebra.LieGroup.EuclideanSpinCompact
import PhysProof.Algebra.LieGroup.EuclideanSpinConnected
import PhysProof.Algebra.LieGroup.EuclideanSpinNSS
import PhysProof.Algebra.LieGroup.EuclideanSpinSimple
import PhysProof.Algebra.LieGroup.EuclideanSpinCovering
import PhysProof.Algebra.LieGroup.SpecialUnitaryRealification
import PhysProof.Physics.QFT.FreeField.MassShellConjugation
import PhysProof.Physics.QFT.FreeField.FockAntiunitary
import PhysProof.Physics.QFT.FreeField.FockAntiunitaryCovariance
import PhysProof.Physics.QFT.FreeField.FockAntiunitaryTranslations
import PhysProof.Physics.QFT.FreeField.FockAntiunitaryPoincare
import PhysProof.Physics.QFT.FreeField.FockPoincareStrongContinuity
import PhysProof.Physics.QFT.FreeField.FreeScalarCPTWitness
import PhysProof.Physics.QFT.FreeField.SegalFieldBounds
import PhysProof.Physics.QFT.FreeField.SegalFieldSelfAdjoint
import PhysProof.Physics.QFT.FreeField.SegalFieldUnitaryGroup
import PhysProof.Physics.QFT.FreeField.SegalFieldLocalSeries
import PhysProof.Physics.QFT.FreeField.SegalFieldStrongCommutation
import PhysProof.Physics.QFT.FreeField.SegalFieldLocalAlgebras
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiBoundedLaw
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiWindowLaw
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiLorentzLaw
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiSimplicity
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiPoincareLaw
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiDistinctCount
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiCausalSet
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiInfiniteTotal
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiEmbeddingBoundary
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiCountConcentration
import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiDensityStrongLaw
import PhysProof.Algebra.LieGroup.SpecialUnitaryLocPathConnected
import PhysProof.Algebra.LieGroup.SpecialUnitarySpinLift
import PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionAction
import PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionSurjective
import PhysProof.Algebra.LieGroup.SpecialUnitaryQuaternionSpinLift
import PhysProof.Physics.QFT.FreeField.SegalFieldAlgebraCovariance
import PhysProof.Physics.GUT.GUTEmbeddingKernelBoundary
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastIndependenceBoundary
import PhysProof.Physics.GUT.PatiSalamHyperchargeCandidate
import PhysProof.Physics.QFT.FreeField.FreeScalarVacuumAlgebraNet
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastDiagonalCriterion
import PhysProof.Algebra.LieGroup.E8CartanGeometry
import PhysProof.Algebra.LieGroup.E8FiniteRoots
import PhysProof.Algebra.LieGroup.E8RootOrbitCertificate
import PhysProof.Algebra.LieGroup.E8RootSystem
import PhysProof.Algebra.LieGroup.E8SimpleBase
import PhysProof.Algebra.LieGroup.E8SimpleBaseCertificate
import PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareAction
import PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareKernel
import PhysProof.Algebra.LieGroup.SpecialUnitaryExteriorSquareSpinLift
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastQuantumCriterion
import PhysProof.Physics.QFT.FreeField.FreeScalarComplexTimeCorrelation
import PhysProof.Physics.QFT.FreeField.FreeScalarSpatialClustering
import PhysProof.Algebra.LieGroup.E8GeckConstruction
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastQuantumApproximation
import PhysProof.Physics.GUT.PatiSalamSpin10Construction
import PhysProof.Physics.QFT.FreeField.FreeScalarCompactLocalMode
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityBoundaryMatching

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
-- This gate was two-sided: it failed if a fourth carrier appeared, and it failed
-- if the pattern stopped matching any axiom (so retiring Nelson would break the
-- build here rather than leave a vacuous line). The point was that the collapse
-- could not silently reverse.
--
-- s918: Nelson's theorem is proved (AnalyticVector.lean, section `NelsonRoute`:
-- the deficiency route on the closure, Reed–Simon II Thm X.39), so the axiom is
-- gone and the confinement gate was removed in the same commit, as its comment
-- above predicted. It is replaced by the s913 retirement pins: the name may not
-- come back as an axiom, the theorem carries no sorry, and it and its two former
-- carriers are pure kernel.
assert_axiom_retired "PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom"
assert_no_sorry PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom
assert_pure_kernel PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom
assert_pure_kernel PhysProof.UnboundedOperator.NelsonRoute.nelson_from_route
assert_pure_kernel PhysProof.UnboundedOperator.diagOp_isEssSelfAdjoint
assert_pure_kernel PhysProof.UnboundedOperator.numberOperator_isEssSelfAdjoint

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
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_strong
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
-- (same statement, same proof term); the Mac name is kept as an alias of it, and both
-- are pinned.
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
assert_pure_kernel PhysProof.diag_representsBW
assert_pure_kernel PhysProof.BorelPVM.local_proj_zero_of_resolvent
assert_pure_kernel PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.generator_injective
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply_generator
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
assert_pure_kernel PhysProof.StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_generator
assert_pure_kernel PhysProof.BorelPVM.mem_unitaryGroup_generator_domain
assert_pure_kernel PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
assert_pure_kernel PhysProof.stones_theorem_forward_nativeBorel
-- The Mac line's operator and group ARE this line's (both `rfl`): one object, two names.
assert_pure_kernel PhysProof.BorelPVM.expOp_eq_stoneOpB
assert_pure_kernel PhysProof.BorelPVM.unitaryGroup_eq_stoneGroupB

-- ============================================================
-- `gaugeElement_inv_continuous_axiom`: kernel-refuted, then RETIRED (session 919)
-- ============================================================
-- The s239 axiom asserted that every gauge transformation of every
-- `PrincipalBundle` has a continuous inverse. Through s918 `PrincipalBundle` did
-- not require the division map to be continuous, and on a bundle over a point with
-- a coset topology on `Perm ℚ` the inverse `p ↦ p σ` of the continuous gauge
-- transformation `p ↦ p σ⁻¹` (`σ x = 2x`) is discontinuous. Owner-approved repair
-- (s919): `PrincipalBundle` gained the field `division_continuous` (Husemoller,
-- Fibre Bundles, Ch. 4 §2: the translation function is continuous), the inverse's
-- continuity is the theorem `GaugeTransformation.continuous_gaugeElement_inv_smul`,
-- and the axiom is DELETED. The refutation stays kernel-checkable as a frozen record
-- over a verbatim copy of the s918 field set
-- (`GaugeInvRefutation.PrincipalBundleWithoutDivision`, related to the current
-- structure by `GaugeInvRefutation.principalBundleEquiv`), and
-- `division_hypothesis_is_necessary` shows the new field cannot be dropped.
-- The retirement gate below must sit HERE (the root), per its docstring.
assert_axiom_retired "PhysProof.gaugeElement_inv_continuous_axiom"
assert_pure_kernel PhysProof.GaugeTransformation.continuous_gaugeElement_inv_smul
assert_pure_kernel PhysProof.GaugeTransformation.inv'
assert_pure_kernel PhysProof.instGroupGaugeTransformation
assert_pure_kernel PhysProof.hasContinuousDivision_of_local_coords
assert_pure_kernel PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false
assert_pure_kernel PhysProof.division_hypothesis_is_necessary
assert_pure_kernel PhysProof.GaugeInvRefutation.principalBundleEquiv
assert_pure_kernel PhysProof.GaugeInvRefutation.cexGauge
assert_pure_kernel PhysProof.GaugeInvRefutation.rmul_doubling_not_continuous
assert_pure_kernel PhysProof.GaugeInvRefutation.cexBundle_not_hasContinuousDivision

-- ============================================================
-- The free-scalar sign repair (session 919)
-- ============================================================
-- With Mathlib's kernel e^{-2πi⟨x,ξ⟩} evaluated on the FORWARD mass shell, the
-- pre-s919 `massShellRestrictionFn` made time translations act on one-particle
-- states as exp(-2πitω_p), and {vacuum_invariant, covariance,
-- translations_generated, jointSpectralMeasure, spectralCondition} derived False
-- jointly. Owner-approved repair: the def evaluates the INVERSE transform 𝓕⁻ on
-- the forward shell (positive energy); no axiom text changed. The pre-s919 family
-- is kept as a frozen, hypothesis-form kernel record in ScalarFieldSignDefect.lean.
-- Under Mathlib's 2π normalisation the sharp one-particle gap is 2πm; `hasMassGap m`
-- stays true, not sharp (a sharp statement is an open owner decision).
assert_pure_kernel PhysProof.massShellRestrictionFn_timeTranslation
assert_pure_kernel PhysProof.massShellRestriction_nonzero
assert_pure_kernel PhysProof.FreeScalarSignDefect.fwdShellFn_timeShift
assert_pure_kernel PhysProof.FreeScalarSignDefect.L2_quot_tendsto
assert_pure_kernel PhysProof.FreeScalarSignDefect.massShellRestrictionFn_not_forwardPhase
assert_pure_kernel PhysProof.FreeScalarSignDefect.fwdShellFn_eq_conj
assert_no_sorry PhysProof.FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent
assert_no_sorry PhysProof.FreeScalarSignDefect.repaired_oneParticle_energy_ge
-- Pure kernel once FockSpace's bosonGramPerm_cons_laplace was proved (same session).
assert_pure_kernel PhysProof.FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent
assert_pure_kernel PhysProof.FreeScalarSignDefect.repaired_oneParticle_energy_ge

-- ============================================================
-- Three more s919 statement repairs (owner-approved)
-- ============================================================
-- Wilson transfer-matrix L² contraction (MassGapFromLattice.lean, private axiom
-- s239–s918): the s919 sweep proved its statement EQUIVALENT to
-- `Measure.haar univ = 1`, a claim about the `Classical.choice`-selected compact
-- that normalises Mathlib's `haar`. The timeslice measures are now products of
-- `normalizedHaar G = haarMeasure ⊤` (total mass 1, kernel-checked) and the axiom is
-- a theorem with the same name and statement text. The string form matches the
-- mangled private name.
assert_axiom_retired "PhysProof.transferMatrix_contraction_axiom"
assert_no_sorry PhysProof.transferMatrix_contraction
assert_pure_kernel PhysProof.transferMatrix_contraction
assert_pure_kernel PhysProof.transferMatrix_bounded
assert_pure_kernel PhysProof.transferMatrix_eigenvalue_le_one
assert_pure_kernel PhysProof.normalizedHaar_univ
-- Margolus–Levitin: the threshold constant 1.6566e-34 J·s exceeded h/4, so the axiom
-- failed at the saturating two-level gate (ML 1998 §2.1). It is now exactly h/4.
assert_no_sorry PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
assert_pure_kernel PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
assert_no_sorry PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
assert_pure_kernel PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
-- Berry–Keating: `berry_keating_operator_existence_axiom` (s250–s918) asserted
-- `BerryKeatingOperatorExistenceProperty`, which is pure-kernel equivalent to
-- Mathlib's `RiemannHypothesis`. It was RESTATED and RENAMED, not retired by proof:
-- the assumption lives on as `riemann_hypothesis_axiom : RiemannHypothesis`, and the
-- old name is a deprecated THEOREM with the old statement, proved from it. The first
-- line asserts only that no AXIOM carries the old name.
assert_axiom_retired "PhysProof.RiemannHypothesis.berry_keating_operator_existence_axiom"
assert_pure_kernel PhysProof.RiemannHypothesis.berryKeatingConjecture_unconditional
assert_pure_kernel PhysProof.RiemannHypothesis.berryKeatingOperatorExistenceProperty_iff_riemannHypothesis
-- Cameron–Martin: restated with `[SecondCountableTopology H]` (the unrestricted form
-- rules out real-valued-measurable cardinals), and retired by proof in s959
-- (`claude-cameron-martin-retire-2026-10-16`). Pure kernel, no sorry.
assert_axiom_retired "PhysProof.cameron_martin_withDensity_axiom"
assert_no_sorry PhysProof.cameron_martin
assert_pure_kernel PhysProof.cameron_martin
assert_pure_kernel PhysProof.cameron_martin_withDensity
-- Free-scalar Fock-space separability: retired by proof in s959
-- (`claude-lp-separable-2026-10-16` + `claude-lp-separable-stage2-2026-10-16`).
assert_axiom_retired "PhysProof.freeScalarField_separable_axiom"
assert_axiom_retired "PhysProof.freeScalarField_jointSpectralMeasure_axiom"
assert_axiom_retired "PhysProof.freeScalarField_spectralCondition_axiom"
assert_pure_kernel PhysProof.OneParticleSpace.separableSpace

-- ============================================================
-- Retirement by proof: nine axioms from the s919 soundness sweep,
-- plus two redundant ones
-- ============================================================
-- The s919 sweep classed each project axiom; these nine were PROVABLE as stated,
-- and each is now a theorem (or, for `fermionDualMapExt`, a def) with the same
-- name and the same statement. `assert_axiom_retired` is only non-vacuous here at
-- the root (s906), so the names are pinned here; the five FockSpace names are
-- private, so their no-sorry / pure-kernel guards live in FockSpace.lean.
--
-- FockSpace: `bosonGramPerm_cons_laplace` (s235, first-row Laplace expansion of
-- the Gram permanent) via the generic `permSum_cons_laplace`; the
-- `fermionDualMapExt` quartet (data + ιMulti + add + smul) through the conjugate
-- module and the linear universal property of `exteriorPower`.
assert_axiom_retired "PhysProof.bosonGramPerm_cons_laplace"
assert_axiom_retired "PhysProof.fermionDualMapExt"
assert_axiom_retired "PhysProof.fermionDualMapExt_ιMulti"
assert_axiom_retired "PhysProof.fermionDualMapExt_add"
assert_axiom_retired "PhysProof.fermionDualMapExt_smul"
assert_no_sorry PhysProof.permSum_cons_laplace
assert_pure_kernel PhysProof.permSum_cons_laplace
assert_pure_kernel PhysProof.BoseFockSpace.ccr
assert_pure_kernel PhysProof.BoseFockSpace.creation_adjoint
assert_pure_kernel PhysProof.FermiFockSpace.car
assert_pure_kernel PhysProof.FermiFockSpace.pauli_exclusion
-- Strong subadditivity (DensityOperator.lean, axiom s204–s918): the matrix of
-- ρ_ABC in a tensor-product orthonormal basis, Lean-QuantumInfo's kernel-pure
-- `Sᵥₙ_strong_subadditivity`, and the bridge `vonNeumannEntropy_eq_Sᵥₙ` plus the
-- three marginal lemmas.
assert_axiom_retired "PhysProof.QuantumDarwinism.strongSubadditivity_axiom"
assert_no_sorry PhysProof.QuantumDarwinism.strongSubadditivity_axiom
assert_pure_kernel PhysProof.QuantumDarwinism.strongSubadditivity_axiom
assert_pure_kernel PhysProof.QuantumDarwinism.strongSubadditivity
assert_pure_kernel PhysProof.QuantumDarwinism.toMState
assert_pure_kernel PhysProof.QuantumDarwinism.vonNeumannEntropy_eq_Sᵥₙ
assert_pure_kernel PhysProof.QuantumDarwinism.toMState_traceRight
assert_pure_kernel PhysProof.QuantumDarwinism.toMState_traceLeft
assert_pure_kernel PhysProof.QuantumDarwinism.toMState_BC
-- Weyl eigenvalue continuity (NeuralGapDetection.lean, axiom s250–s918), for
-- every n and k, by Weyl's perturbation inequality `WeylPerturbation.weyl`
-- (the inertia / dimension-count argument over ℝ).
assert_axiom_retired "PhysProof.hermitian_eigenvalues₀_continuous"
assert_no_sorry PhysProof.hermitian_eigenvalues₀_continuous
assert_pure_kernel PhysProof.hermitian_eigenvalues₀_continuous
assert_pure_kernel PhysProof.WeylPerturbation.weyl
assert_pure_kernel PhysProof.continuous_gapExtendedScalar
assert_pure_kernel PhysProof.continuous_gapExtended
assert_pure_kernel PhysProof.spectralGapMatrix_continuous_unconditional
assert_pure_kernel PhysProof.continuous_gapExtendedScalar_unconditional
assert_pure_kernel PhysProof.continuous_gapExtended_unconditional
-- Shallow-ReLU universal approximation (NeuralApproximation.lean, axiom
-- s346–s918): Stone–Weierstrass in the ridge-cosine subalgebra of C(K, ℝ), each
-- ridge cosine approximated by the s249 scalar UAT, and shallow nets closed under
-- sums, scalar multiples and uniform limits (namespace `ShallowRelu`). With the
-- Weyl retirement above, the neural gap detector's capstone is pure kernel too.
assert_axiom_retired "PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom"
assert_no_sorry PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
assert_pure_kernel PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
assert_pure_kernel PhysProof.ShallowRelu.approx_of_continuous
assert_pure_kernel PhysProof.coordPolynomialFunction_uniform_relu_approximable
assert_pure_kernel PhysProof.multivariate_UAT_relu_mlp_certified
assert_pure_kernel PhysProof.universal_approximation_certified_unconditional
assert_pure_kernel PhysProof.neural_extends_bf_gap_detection_unconditional
-- The ReLU discriminatory property (CybenkoLemma1.lean, axiom s421–s918): steep
-- ramp differences converge to half-space indicators (dominated convergence), so
-- the two Jordan parts agree on every half-space; `Measure.ext_of_charFunDual`
-- makes them equal and mutual singularity makes both zero.
assert_axiom_retired "PhysProof.CybenkoLemma1.relu_discriminatory_axiom"
assert_no_sorry PhysProof.CybenkoLemma1.relu_discriminatory_axiom
assert_pure_kernel PhysProof.CybenkoLemma1.relu_discriminatory_axiom
assert_pure_kernel PhysProof.CybenkoLemma1.jordan_parts_eq_on_halfspace
-- Two REDUNDANT axioms (SOConnectivity.lean): `instT2SpaceG₂` / `instT2SpaceE₈`
-- asserted what the sibling axioms `instCompactSimpleLieGroupG₂` / `…E₈` already
-- carry in their `t2` field. They are now instances projecting that field, same
-- names and types. This is not a proof from the kernel: the Hausdorff property
-- still rests on the (opaque) exceptional-group axioms, just no longer twice.
assert_axiom_retired "PhysProof.instT2SpaceG₂"
assert_axiom_retired "PhysProof.instT2SpaceE₈"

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

-- Session 1013: user-approved final removal of the legacy all-sets spectral chain.
-- This guards deletion, not a proof of its former all-sets assertion.
assert_axiom_retired "PhysProof.spectralPVM_exists_axiom"
