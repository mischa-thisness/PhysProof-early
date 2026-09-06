# Papers coverage audit — 2026-09-01

**431 nodes** audited across three surfaces. Source data:
`.sorry-db`, `.papers-db`, `.references-db`, `docs/pillar-criteria.json`,
`Papers/modules/*.html`, `.papers-render-audit.json` (if present).

---

## Surface 1 — literature citations

- **Wide (any literature signal)**: 431 / 431
- **Narrow (`links[type=paper]` only)**: 337 / 431
- has textbook/book link: 60
- has arxiv URL anywhere: 181
- has `ref` string: 431
- has `.references-db` entry: 267
- **missing paper link (narrow)**: 94
- **missing all literature (wide)**: 0

## Surface 2 — modal paper popup

- has `.papers-db` entry: 245 / 431
- has rendered `Papers/modules/*.html`: 245 / 431
- covered by bespoke pillar paper: 125 / 431
- **modal loadable** (papers-db OR bespoke): 284 / 431
- **not loadable**: 147

## Surface 3 — KaTeX render correctness

- static well-formedness: 244 pass · 1 fail · 186 n/a
- dynamic render (Puppeteer): 241 pass · 4 fail · 186 unknown

_Run `make papers-render-check` to populate dynamic render status._

## Missing modal paper (no `.papers-db`, not in pillar scope)

### PhysProof/Analysis/Matrix/ — 3

- **matrix_determinant_derivative** — `PhysProof/Analysis/Matrix/DeterminantDerivative.lean` — Determinant Derivative (Jacobi / Liouville)
- **kronecker_mulvec** — `PhysProof/Analysis/Matrix/KroneckerMulVec.lean` — Kronecker–mulVec bridge
- **unitary_group_compact** — `PhysProof/Analysis/Matrix/UnitaryGroupCompact.lean` — Compactness of U(n) and SU(n)

### PhysProof/Analysis/Measure/ — 2

- **cylindrical_measure** — `PhysProof/Analysis/Measure/Cylindrical.lean` — Cylindrical measures + Minlos (Cylindrical)
- **signed_riesz** — `PhysProof/Analysis/Measure/SignedRiesz.lean` — Signed Riesz-Markov-Kakutani (SignedRiesz)

### PhysProof/Analysis/SpectralTheory/ — 5

- **borel_spectral_measure** — `PhysProof/Analysis/SpectralTheory/BorelSpectralMeasure.lean` — Borel-grade SpectralMeasureB / HasMassGapB
- **bounded_borel_integration** — `PhysProof/Analysis/SpectralTheory/BoundedBorelIntegration.lean` — Bounded-Borel Integration (BorelPVM)
- **bounded_transform_lift** — `PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean` — The bounded-transform lift (Stage 2)
- **rmk_spectral_construction** — `PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean` — Bounded spectral PVM via Riesz–Markov (Stage 1)
- **spectral_measure_uniqueness** — `PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean` — Spectral Measure Uniqueness

### PhysProof/Analysis/UnboundedOperator/ — 31

- **antiunitary_borel_conjugation** — `PhysProof/Analysis/UnboundedOperator/AntiunitaryBorelConjugation.lean` — Antiunitary conjugation at Borel grade (the Stone bridge)
- **antiunitary_conjugation** — `PhysProof/Analysis/UnboundedOperator/AntiunitaryConjugation.lean` — Antiunitary conjugation of PVMs (AntiunitaryConjugation)
- **antiunitary_functional_calculus** — `PhysProof/Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean` — Antiunitary conjugation of the calculus (AntiunitaryFunctionalCalculus)
- **borel_pvm** — `PhysProof/Analysis/UnboundedOperator/BorelPVM.lean` — Borel-grade PVM (BorelPVM)
- **bounded_multiplication** — `PhysProof/Analysis/UnboundedOperator/BoundedMultiplication.lean` — Bounded multiplication on Hilbert sums (BoundedMultiplication)
- **clamped_integral** — `PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean` — Clamp-based unbounded calculus (ClampedIntegral)
- **operator_closure** — `PhysProof/Analysis/UnboundedOperator/Closure.lean` — Closure of a closable operator (Closure)
- **continuous_multiplication_l2** — `PhysProof/Analysis/UnboundedOperator/ContinuousMultiplicationOnL2.lean` — Continuum multiplication spectrum (ContinuousMultiplicationOnL2)
- **diagonal_adjoint_hb** — `PhysProof/Analysis/UnboundedOperator/DiagonalAdjointOnHilbertBasis.lean` — Diagonal adjoint + self-adjointness (DiagonalAdjointOnHilbertBasis)
- **diagonal_cpt_instance** — `PhysProof/Analysis/UnboundedOperator/DiagonalCPTInstance.lean` — CPT Ladder Worked in the Diagonal Model (DiagonalCPTInstance)
- **diagonal_eigenstates_hb** — `PhysProof/Analysis/UnboundedOperator/DiagonalEigenstatesOnHilbertBasis.lean` — Diagonal eigenstates + point spectrum (DiagonalEigenstatesOnHilbertBasis)
- **diagonal_functional_calculus** — `PhysProof/Analysis/UnboundedOperator/DiagonalFunctionalCalculus.lean` — Diagonal functional calculus (DiagonalFunctionalCalculus)
- **diagonal_gap_hb** — `PhysProof/Analysis/UnboundedOperator/DiagonalGapOnHilbertBasis.lean` — Diagonal spectral gap — mass-gap shape (DiagonalGapOnHilbertBasis)
- **diagonal_mass_gap** — `PhysProof/Analysis/UnboundedOperator/DiagonalMassGap.lean` — First HasMassGap Witness (DiagonalMassGap)
- **diagonal_on_hb** — `PhysProof/Analysis/UnboundedOperator/DiagonalOnHilbertBasis.lean` — Abstract diagonal operator (DiagonalOnHilbertBasis)
- **diagonal_operator** — `PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean` — Diagonal Operator on ℓ² (DiagonalOperator)
- **diagonal_operator_maximal** — `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean` — Maximal Multiplication Operator (DiagonalOperatorMaximal)
- **diagonal_operator_spectrum** — `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` — Diagonal Spectrum σ(D_max) = closure{λₖ} (DiagonalOperatorSpectrum)
- **diagonal_pvm_hb** — `PhysProof/Analysis/UnboundedOperator/DiagonalPVMOnHilbertBasis.lean` — Diagonal PVM (DiagonalPVMOnHilbertBasis)
- **diagonal_point_spectrum** — `PhysProof/Analysis/UnboundedOperator/DiagonalPointSpectrum.lean` — Countable Sets as Point Spectra + Zeta-Ordinate Operator (DiagonalPointSpectrum)
- **diagonal_represents** — `PhysProof/Analysis/UnboundedOperator/DiagonalRepresents.lean` — Diagonal PVM Represents bridge (DiagonalRepresents)
- **diagonal_spectrum_hb** — `PhysProof/Analysis/UnboundedOperator/DiagonalSpectrumOnHilbertBasis.lean` — Diagonal operator spectrum (DiagonalSpectrumOnHilbertBasis)
- **mass_gap_toy_model** — `PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean` — Mass-gap toy model (MassGapToyModel)
- **momentum_operator_spectrum** — `PhysProof/Analysis/UnboundedOperator/MomentumOperatorSpectrum.lean` — Momentum operator spectrum (MomentumOperatorSpectrum)
- **pvm_continuous_axiom_audit** — `PhysProof/Analysis/UnboundedOperator/PVMIntegrationAxiomAudit.lean` — Continuous-f route axiom certificate
- **position_operator_spectrum** — `PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean` — Position operator spectrum (PositionOperatorSpectrum)
- **spectral_general_case_audit** — `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — Spectral general-case axiom certificate
- **unbounded_multiplication_l2** — `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` — Maximal multiplication operator: domain + LinearPMap (UnboundedMultiplicationOnL2)
- **unbounded_multiplication_selfadjoint** — `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSelfAdjoint.lean` — Self-adjointness of the maximal multiplication operator (UnboundedMultiplicationSelfAdjoint)
- **unbounded_multiplication_spectrum** — `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean` — Unbounded multiplication spectrum: σ(M_φ) = essRange φ (UnboundedMultiplicationSpectrum)
- **unitary_conjugation** — `PhysProof/Analysis/UnboundedOperator/UnitaryConjugation.lean` — Unitary conjugation and spectral transport (UnitaryConjugation)

### PhysProof/CategoryTheory/CechSetCohomology.lean/ — 1

- **cech_set_cohomology** — `PhysProof/CategoryTheory/CechSetCohomology.lean` — Čech set-cohomology (down-set nerve)

### PhysProof/Combinatorics/MoserSpindle.lean/ — 1

- **moser_spindle** — `PhysProof/Combinatorics/MoserSpindle.lean` — Moser Spindle (chromatic number of the plane, lower bound)

### PhysProof/Foundations/Cognition/ — 8

- **a2_constraint_adl** — `PhysProof/Foundations/Cognition/A2Constraint.lean` — The A2 constraint, in CogArch-ADL's own syntax
- **sigma_appraisal_surprisal** — `PhysProof/Foundations/Cognition/AppraisalSurprisal.lean` — Appraisal as unexpectedness: the Shannon clause and Sigma's own measure
- **cmc_awareness_bridge** — `PhysProof/Foundations/Cognition/AwarenessBridge.lean` — CMC ↔ AWARENESS bridge (A2 is the novel condition)
- **cogarch_bisim_undecidable** — `PhysProof/Foundations/Cognition/BisimUndecidable.lean` — Architectural bisimilarity is undecidable (no general convergence test)
- **cmc_cognitive_cycle** — `PhysProof/Foundations/Cognition/CognitiveCycle.lean` — Cognitive cycle (Newell bands + the 20 Hz ceiling)
- **common_model_graph** — `PhysProof/Foundations/Cognition/CommonModel.lean` — Common Model of Cognition (hub theorems)
- **holographic_memory** — `PhysProof/Foundations/Cognition/HolographicMemory.lean` — Holographic Declarative Memory (convolution algebra + fan law)
- **super_turing_bands** — `PhysProof/Foundations/Cognition/SuperTuring.lean` — Super-Turing ARNNs (the finite-observation theorem)

### PhysProof/Foundations/ComputableAnalysis/ — 2

- **cybenko_lemma1** — `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean` — ReLU discriminatory property (CybenkoLemma1)
- **neural_gap_axiom_audit** — `PhysProof/Foundations/ComputableAnalysis/NeuralGapAxiomAudit.lean` — Spectral-gap n≤4 axiom certificate

### PhysProof/Foundations/InformationTheory/ — 6

- **cross_entropy_kl** — `PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean` — Cross-Entropy & KL Divergence
- **info_joint_distribution** — `PhysProof/Foundations/InformationTheory/JointDistribution.lean` — Joint Distributions & Mutual Information
- **loss_uniqueness** — `PhysProof/Foundations/InformationTheory/LossUniqueness.lean` — Only Logarithms (Forced Loss)
- **shannon_entropy** — `PhysProof/Foundations/InformationTheory/ShannonEntropy.lean` — Shannon Entropy
- **source_coding** — `PhysProof/Foundations/InformationTheory/SourceCoding.lean` — Noiseless Source-Coding Theorem
- **sparse_subframe** — `PhysProof/Foundations/InformationTheory/SparseSubframe.lean` — Sparse Subframe (J-space geometry)

### PhysProof/Foundations/Metatheory/ — 7

- **chiang_test** — `PhysProof/Foundations/Metatheory/ChiangTest.lean` — Chiang Test (AWARENESS adversarial audit)
- **common_model_compiled** — `PhysProof/Foundations/Metatheory/CommonModelCompiled.lean` — The Common Model, Compiled (register sort)
- **compression_intelligence** — `PhysProof/Foundations/Metatheory/CompressionIntelligence.lean` — Compression Is Intelligence (series thesis audit)
- **global_workspace** — `PhysProof/Foundations/Metatheory/GlobalWorkspace.lean` — Global Workspace (J-lens paper, compiled)
- **language_of_thought_compiled** — `PhysProof/Foundations/Metatheory/LanguageOfThought.lean` — Language of Thought (Kean et al. 2026, compiled)
- **live_import_hollow** — `PhysProof/Foundations/Metatheory/LiveImportHollow.lean` — Live Import Hollow (Ĥ¹ motif on real data)
- **tao_icm_compiled** — `PhysProof/Foundations/Metatheory/TaoICM.lean` — Tao ICM 2026 (Proof Indigestion, compiled)

### PhysProof/Foundations/ProofEconomy/ — 4

- **exposition_channel** — `PhysProof/Foundations/ProofEconomy/ExpositionChannel.lean` — Exposition as a Difficulty Channel
- **goodhart_divergence** — `PhysProof/Foundations/ProofEconomy/Goodhart.lean` — Goodhart Divergence (proxies and goals)
- **live_road** — `PhysProof/Foundations/ProofEconomy/LiveRoad.lean` — The Live Road (capacity algebra on our own critical path)
- **proof_pipeline** — `PhysProof/Foundations/ProofEconomy/Pipeline.lean` — Proof Pipeline (capacity algebra)

### PhysProof/Foundations/QuantumDarwinism/ — 8

- **qd_broadcast_circuit** — `PhysProof/Foundations/QuantumDarwinism/BroadcastCircuit.lean` — GHZ Broadcast Circuit
- **qd_causal_records** — `PhysProof/Foundations/QuantumDarwinism/CausalRecords.lean` — QD Causal Records
- **classical_broadcast** — `PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean` — Classical Broadcast (CAS)
- **qd_diagonal_entropy** — `PhysProof/Foundations/QuantumDarwinism/DiagonalEntropy.lean` — Diagonal Entropy (Shannon Bridge)
- **qd_emergence_chain** — `PhysProof/Foundations/QuantumDarwinism/EmergenceChain.lean` — Classicality-to-Gravity Chain
- **qd_objectivity_bound** — `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean` — QD Objectivity Bound
- **qd_objectivity_sharpness** — `PhysProof/Foundations/QuantumDarwinism/ObjectivitySharpness.lean` — QD Sharp Constant
- **qd_synergy_broadcast** — `PhysProof/Foundations/QuantumDarwinism/SynergyBroadcast.lean` — Synergy Broadcast (CAS Counterexample)

### PhysProof/Geometry/FiberBundle/ — 23

- **bracket_extraction** — `PhysProof/Geometry/FiberBundle/BracketExtraction.lean` — The commutator half, extracted at the corner
- **bundle_horizontal_lift** — `PhysProof/Geometry/FiberBundle/BundleHorizontalLift.lean` — Bundle-Level Horizontal Lift
- **connection_kernel_audit** — `PhysProof/Geometry/FiberBundle/ConnectionKernelAudit.lean` — Horizontal-lift pure-kernel certificate
- **cross_chart_lift** — `PhysProof/Geometry/FiberBundle/CrossChartLift.lean` — Cross-Chart Equivariant Patching
- **cubic_rate_refuted** — `PhysProof/Geometry/FiberBundle/CubicRateRefuted.lean` — The cubic rate is refuted, not merely doubted
- **derivative_extraction** — `PhysProof/Geometry/FiberBundle/DerivativeExtraction.lean` — The derivative extraction from the first-order term
- **general_c1_assembly** — `PhysProof/Geometry/FiberBundle/GeneralC1Assembly.lean` — The general C1 identification, proved
- **holonomy_identification** — `PhysProof/Geometry/FiberBundle/HolonomyIdentification.lean` — The −ε²·F identification for the constant connection
- **holonomy_rate_sharp** — `PhysProof/Geometry/FiberBundle/HolonomyRateSharp.lean` — The quaternion plaquette, exactly
- **horizontal_lift_gap** — `PhysProof/Geometry/FiberBundle/HorizontalLiftGap.lean` — Why horizontalLift_unique is underdetermined, as a theorem
- **horizontal_lift_picard** — `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean` — Horizontal Lift (smooth, Picard-Lindelöf)
- **horizontal_velocity** — `PhysProof/Geometry/FiberBundle/HorizontalVelocity.lean` — Horizontal velocity (derivative interface)
- **killing_form** — `PhysProof/Geometry/FiberBundle/KillingForm.lean` — su(3) Killing form (KillingForm)
- **local_triviality** — `PhysProof/Geometry/FiberBundle/LocalTriviality.lean` — Local Triviality (principal bundle charts)
- **matrix_horizontal_lift** — `PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean` — Matrix Horizontal Lift
- **parallel_transport_along** — `PhysProof/Geometry/FiberBundle/ParallelTransportAlong.lean` — Parallel transport along a subdivision
- **planar_connection_c1** — `PhysProof/Geometry/FiberBundle/PlanarConnectionC1.lean` — The C1 planar connection and the field strength F
- **plaquette_model** — `PhysProof/Geometry/FiberBundle/PlaquetteModel.lean` — The four-edge second-order model, assembled
- **second_order_expansion** — `PhysProof/Geometry/FiberBundle/SecondOrderExpansion.lean` — The exact non-commutative second-order product expansion
- **second_order_product** — `PhysProof/Geometry/FiberBundle/SecondOrderProduct.lean` — The prodErr tower, one order deeper
- **second_order_transport** — `PhysProof/Geometry/FiberBundle/SecondOrderTransport.lean` — The transport expanded to second order — the Dyson term
- **unitary_bundle_lift** — `PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean` — Unitary Bundle Lift (non-abelian, U(n))
- **unitarybundlelift_statement_audit_unitarybundlelift** — `PhysProof/Geometry/FiberBundle/UnitaryBundleLiftStatementAudit.lean` — The −ε²·F identification, statement-audited

### PhysProof/Mathlib/MatrixMeasurableSpace.lean/ — 1

- **matrix_measurable_space** — `PhysProof/Mathlib/MatrixMeasurableSpace.lean` — Borel measurable structure on complex matrices

### PhysProof/Physics/CondensedMatter/ — 2

- **bcs_gap_ratio** — `PhysProof/Physics/CondensedMatter/BCSGapRatio.lean` — BCS Universal Gap Ratio (derived)
- **josephson_relation** — `PhysProof/Physics/CondensedMatter/JosephsonRelation.lean` — Flux Quantum Phi_0 = h/(2e) (derived)

### PhysProof/Physics/Quantum/ — 7

- **buzek_hillery_cloner** — `PhysProof/Physics/Quantum/BuzekHillery.lean` — Bužek-Hillery Universal Cloner — 5/6 Achieved
- **cloning_optimality_substrate** — `PhysProof/Physics/Quantum/CloningOptimality.lean` — Cloning Optimality — Symmetric-Subspace Substrate
- **mandelstam_tamm_constant** — `PhysProof/Physics/Quantum/MandelstamTammConstant.lean` — Quantum Speed Limit Coefficients pi/2, 2/pi (derived)
- **mermin_ghz_operator** — `PhysProof/Physics/Quantum/MerminGHZ.lean` — Mermin-GHZ all-versus-nothing identity
- **pauli_algebra** — `PhysProof/Physics/Quantum/Pauli.lean` — Pauli Matrix Algebra
- **pauli_chsh** — `PhysProof/Physics/Quantum/PauliCHSH.lean` — Pauli CHSH operator (Tsirelson substrate)
- **tsirelson_operator_bound** — `PhysProof/Physics/Quantum/TsirelsonBound.lean` — Tsirelson Bound (operator core)

### PhysProof/Targets/CapstoneVacuityAudit.lean/ — 1

- **capstone_vacuity_audit** — `PhysProof/Targets/CapstoneVacuityAudit.lean` — Capstone vacuity certificate

### PhysProof/Targets/HolographicEntropyCone.lean/ — 1

- **holographic_entropy_cone** — `PhysProof/Targets/HolographicEntropyCone.lean` — Holographic Entropy Cone

### PhysProof/Util/AssertNotAxiom.lean/ — 1

- **assert_not_axiom** — `PhysProof/Util/AssertNotAxiom.lean` — assert_not_axiom command

### PhysProof/Util/AssertNotVacuous.lean/ — 1

- **assert_not_vacuous** — `PhysProof/Util/AssertNotVacuous.lean` — assert_not_vacuous command

### PhysProof/Util/AssertPureKernel.lean/ — 1

- **assert_pure_kernel** — `PhysProof/Util/AssertPureKernel.lean` — assert_pure_kernel command

### PhysProof/Util/AxiomCarriers.lean/ — 1

- **axiom_carriers** — `PhysProof/Util/AxiomCarriers.lean` — axiom carrier sweep

### PhysProof/Util/AxiomCooccurrence.lean/ — 1

- **axiom_cooccurrence** — `PhysProof/Util/AxiomCooccurrence.lean` — axiom co-occurrence guard

### PhysProof/Validation/COVibrationTest.lean/ — 1

- **co_vibration_test** — `PhysProof/Validation/COVibrationTest.lean` — CO Vibrational Spacing — the harmonic oscillator's honest miss

### PhysProof/Validation/CognitiveArchitectureTest.lean/ — 1

- **cognitive_architecture_test** — `PhysProof/Validation/CognitiveArchitectureTest.lean` — Cognitive Architecture Validation (HCP fMRI + Landauer)

### PhysProof/Validation/CollectiveComputationTest.lean/ — 1

- **collective_computation_test** — `PhysProof/Validation/CollectiveComputationTest.lean` — Collective Computation Test (CAS)

### PhysProof/Validation/CosmologyGravity/ — 3

- **bbn_deuterium_test** — `PhysProof/Validation/CosmologyGravity/BBNDeuteriumTest.lean` — BBN Primordial Deuterium Validation
- **gw250114_ringdown_test** — `PhysProof/Validation/CosmologyGravity/GW250114RingdownTest.lean` — GW250114 Black-Hole Spectroscopy — Kerr deviations consistent with zero
- **neutron_interferometry_test** — `PhysProof/Validation/CosmologyGravity/NeutronInterferometryTest.lean` — Neutron Interferometry — Gravitational Quantum Phase (COW)

### PhysProof/Validation/EmpiricalDischarge.lean/ — 1

- **empirical_discharge** — `PhysProof/Validation/EmpiricalDischarge.lean` — Empirical Discharge -- the positive direction, honestly

### PhysProof/Validation/ExpositionChannelTest.lean/ — 1

- **exposition_channel_test** — `PhysProof/Validation/ExpositionChannelTest.lean` — Exposition Channel Measured (on this corpus)

### PhysProof/Validation/LanguageOfThoughtTest.lean/ — 1

- **language_of_thought_test** — `PhysProof/Validation/LanguageOfThoughtTest.lean` — Language-of-Thought Validation (Kean et al. 2026)

### PhysProof/Validation/ParticlePhysics/ — 2

- **cpt_test** — `PhysProof/Validation/ParticlePhysics/CPTTest.lean` — CPT Invariance — three null tests across matter and antimatter
- **hydrogen_spectrum_test** — `PhysProof/Validation/ParticlePhysics/HydrogenSpectrumTest.lean` — Hydrogen Spectrum — Computable Bohr Ladder vs NIST Lines

### PhysProof/Validation/ProofEconomyTest.lean/ — 1

- **proof_economy_test** — `PhysProof/Validation/ProofEconomyTest.lean` — Proof Economy Validation (First Proof + self-measurement)

### PhysProof/Validation/QuantumGravity/ — 3

- **grav_entanglement_test** — `PhysProof/Validation/QuantumGravity/GravEntanglementTest.lean` — Gravitationally-Induced Entanglement (BMV) — proposed witness
- **graviton_dispersion_test** — `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean` — Graviton dispersion bound + analog Hawking radiation — QG channels
- **lorentz_violation_grb_test** — `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean` — Lorentz-Invariance Violation bound (GRB 221009A) — QG energy scale

### PhysProof/Validation/QuantumInfo/ — 4

- **aharonov_bohm_test** — `PhysProof/Validation/QuantumInfo/AharonovBohmTest.lean` — Aharonov-Bohm Effect — Physical Reality of the Gauge Potential
- **mermin_ghz_test** — `PhysProof/Validation/QuantumInfo/MerminGHZTest.lean` — Mermin-GHZ Three-Particle Nonlocality
- **qd_darwinism_test** — `PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean` — Quantum Darwinism Photonic Test
- **sorkin_three_slit_test** — `PhysProof/Validation/QuantumInfo/SorkinThreeSlitTest.lean` — Sorkin Three-Slit Parameter — No Third-Order Interference

### PhysProof/Validation/QuantumSpeedLimitDatumTest.lean/ — 1

- **quantum_speed_limit_datum_test** — `PhysProof/Validation/QuantumSpeedLimitDatumTest.lean` — Margolus-Levitin Falsifier Chain — the axiom made refutable in form

### PhysProof/Validation/SolarComputeTest.lean/ — 1

- **solar_compute_test** — `PhysProof/Validation/SolarComputeTest.lean` — Solar Compute Test — the Sun's capacity vs the biosphere (validation)

### PhysProof/Wheeler/Architecture.lean/ — 1

- **wheeler_architecture** — `PhysProof/Wheeler/Architecture.lean` — Wheeler — Architecture of Computation (1–7, 13)

### PhysProof/Wheeler/Basic.lean/ — 1

- **wheeler_basic** — `PhysProof/Wheeler/Basic.lean` — Wheeler — Catalogue Scaffolding

### PhysProof/Wheeler/Catalogue.lean/ — 1

- **wheeler_catalogue** — `PhysProof/Wheeler/Catalogue.lean` — Wheeler — Catalogue & Honest-Count Omnibus (all 48)

### PhysProof/Wheeler/Discreteness.lean/ — 1

- **wheeler_discreteness** — `PhysProof/Wheeler/Discreteness.lean` — Wheeler — Lattice / Cellular Automata / Finitism (14–15, 28, 30, 46)

### PhysProof/Wheeler/InformationReduction.lean/ — 1

- **wheeler_inforeduction** — `PhysProof/Wheeler/InformationReduction.lean` — Wheeler — Reduction to Information / Logic / Math (8–9, 24–25, 34)

### PhysProof/Wheeler/Reversibility.lean/ — 1

- **wheeler_reversibility** — `PhysProof/Wheeler/Reversibility.lean` — Wheeler — Mechanism / Determinism / Reversibility (16, 22, 35, 36)

### PhysProof/Wheeler/Simulation.lean/ — 1

- **wheeler_simulation** — `PhysProof/Wheeler/Simulation.lean` — Wheeler — Programmability / Simulation / Self-Model / Mind (10,12,17–20,26,29,38,39,43)

### PhysProof/Wheeler/Thermodynamics.lean/ — 1

- **wheeler_thermodynamics** — `PhysProof/Wheeler/Thermodynamics.lean` — Wheeler — Thermodynamic & Holographic Limits (7-refutation, 23, 47)

## Static well-formedness failures

- **refl_pos** — `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean` — odd $ count (after $$ strip): 223

## Missing paper-link citation (narrow Surface 1)

94 nodes have no `links[type=paper]`. Many have textbook / wiki / mathlib links instead — the dashboard References card still renders. This list is the remediation target for **primary-literature** anchoring (arXiv / DOI), not the broader 'any reference' question.

### PhysProof/Analysis/Hermitian/ — 1

- **courant_fischer_min_max** — `PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean`

### PhysProof/Analysis/Matrix/ — 2

- **kronecker_mulvec** — `PhysProof/Analysis/Matrix/KroneckerMulVec.lean`
- **unitary_group_compact** — `PhysProof/Analysis/Matrix/UnitaryGroupCompact.lean`

### PhysProof/Analysis/SpectralTheory/ — 5

- **borel_spectral_measure** — `PhysProof/Analysis/SpectralTheory/BorelSpectralMeasure.lean`
- **bounded_borel_integration** — `PhysProof/Analysis/SpectralTheory/BoundedBorelIntegration.lean`
- **bounded_transform_lift** — `PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean`
- **rmk_spectral_construction** — `PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean`
- **spectral_measure_uniqueness** — `PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean`

### PhysProof/Analysis/UnboundedOperator/ — 27

- **antiunitary_borel_conjugation** — `PhysProof/Analysis/UnboundedOperator/AntiunitaryBorelConjugation.lean`
- **antiunitary_conjugation** — `PhysProof/Analysis/UnboundedOperator/AntiunitaryConjugation.lean` (textbook)
- **antiunitary_functional_calculus** — `PhysProof/Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean` (textbook)
- **borel_pvm** — `PhysProof/Analysis/UnboundedOperator/BorelPVM.lean`
- **bounded_multiplication** — `PhysProof/Analysis/UnboundedOperator/BoundedMultiplication.lean`
- **operator_closure** — `PhysProof/Analysis/UnboundedOperator/Closure.lean`
- **continuous_multiplication_l2** — `PhysProof/Analysis/UnboundedOperator/ContinuousMultiplicationOnL2.lean`
- **diagonal_adjoint_hb** — `PhysProof/Analysis/UnboundedOperator/DiagonalAdjointOnHilbertBasis.lean`
- **diagonal_cpt_instance** — `PhysProof/Analysis/UnboundedOperator/DiagonalCPTInstance.lean` (textbook)
- **diagonal_eigenstates_hb** — `PhysProof/Analysis/UnboundedOperator/DiagonalEigenstatesOnHilbertBasis.lean`
- _… and 17 more in this directory_

### PhysProof/Foundations/Convention.lean/ — 1

- **convention** — `PhysProof/Foundations/Convention.lean` (textbook, refs-db)

### PhysProof/Foundations/ItFromBit/ — 8

- **bf_compiler** — `PhysProof/Foundations/ItFromBit/Compiler.lean` (refs-db)
- **bf_gap_correctness** — `PhysProof/Foundations/ItFromBit/GapCorrectness.lean` (refs-db)
- **gap_corr_computation** — `PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean` (refs-db)
- **gap_corr_frames** — `PhysProof/Foundations/ItFromBit/GapCorrectnessFrames.lean` (refs-db)
- **gap_corr_structure** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructure.lean` (refs-db)
- **gap_corr_structure_native** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructureNative.lean` (refs-db)
- **gap_corr_structure_scan_checks** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.lean` (refs-db)
- **hardware_in_the_loop** — `PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean` (refs-db)

### PhysProof/Foundations/QuantumDarwinism/ — 1

- **qd_diagonal_entropy** — `PhysProof/Foundations/QuantumDarwinism/DiagonalEntropy.lean` (textbook)

### PhysProof/Geometry/FiberBundle/ — 22

- **bracket_extraction** — `PhysProof/Geometry/FiberBundle/BracketExtraction.lean`
- **bundle_horizontal_lift** — `PhysProof/Geometry/FiberBundle/BundleHorizontalLift.lean` (textbook)
- **connection_kernel_audit** — `PhysProof/Geometry/FiberBundle/ConnectionKernelAudit.lean`
- **cross_chart_lift** — `PhysProof/Geometry/FiberBundle/CrossChartLift.lean` (textbook)
- **cubic_rate_refuted** — `PhysProof/Geometry/FiberBundle/CubicRateRefuted.lean`
- **derivative_extraction** — `PhysProof/Geometry/FiberBundle/DerivativeExtraction.lean`
- **exterior_derivative** — `PhysProof/Geometry/FiberBundle/ExteriorDerivative.lean`
- **general_c1_assembly** — `PhysProof/Geometry/FiberBundle/GeneralC1Assembly.lean`
- **holonomy_identification** — `PhysProof/Geometry/FiberBundle/HolonomyIdentification.lean`
- **holonomy_rate_sharp** — `PhysProof/Geometry/FiberBundle/HolonomyRateSharp.lean`
- _… and 12 more in this directory_

### PhysProof/Interactive/Explore.lean/ — 1

- **interactive_explore** — `PhysProof/Interactive/Explore.lean` (refs-db)

### PhysProof/Mathlib/MatrixMeasurableSpace.lean/ — 1

- **matrix_measurable_space** — `PhysProof/Mathlib/MatrixMeasurableSpace.lean`

### PhysProof/Mathlib/ULiftInnerProduct.lean/ — 1

- **ulift_inner_product** — `PhysProof/Mathlib/ULiftInnerProduct.lean` (refs-db)

### PhysProof/Physics/CondensedMatter/ — 2

- **bcs_gap_ratio** — `PhysProof/Physics/CondensedMatter/BCSGapRatio.lean`
- **josephson_relation** — `PhysProof/Physics/CondensedMatter/JosephsonRelation.lean`

### PhysProof/Physics/QFT/ — 16

- **minkowski_causal** — `PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean` (textbook, refs-db)
- **short_distance** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **local_op_assign** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **stress_tensor** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **clustering** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **gibbs_density_integral** — `PhysProof/Physics/QFT/Constructive/GibbsDensityIntegral.lean`
- **haar_moment_derivative** — `PhysProof/Physics/QFT/Constructive/HaarMomentDerivative.lean`
- **haar_point_expectation** — `PhysProof/Physics/QFT/Constructive/HaarPointExpectation.lean`
- **lattice_rectangle** — `PhysProof/Physics/QFT/Constructive/LatticeRectangle.lean`
- **loop_observable_nondegenerate** — `PhysProof/Physics/QFT/Constructive/LoopObservableNondegenerate.lean`
- _… and 6 more in this directory_

### PhysProof/Physics/Quantum/ — 6

- **buzek_hillery_cloner** — `PhysProof/Physics/Quantum/BuzekHillery.lean`
- **cloning_optimality_substrate** — `PhysProof/Physics/Quantum/CloningOptimality.lean`
- **mandelstam_tamm_constant** — `PhysProof/Physics/Quantum/MandelstamTammConstant.lean`
- **pauli_algebra** — `PhysProof/Physics/Quantum/Pauli.lean`
- **pauli_chsh** — `PhysProof/Physics/Quantum/PauliCHSH.lean`
- **tsirelson_operator_bound** — `PhysProof/Physics/Quantum/TsirelsonBound.lean`

