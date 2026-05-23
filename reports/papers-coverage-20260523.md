# Papers coverage audit — 2026-05-23

**241 nodes** audited across three surfaces. Source data:
`.sorry-db`, `.papers-db`, `.references-db`, `docs/pillar-criteria.json`,
`Papers/modules/*.html`, `.papers-render-audit.json` (if present).

---

## Surface 1 — literature citations

- **Wide (any literature signal)**: 241 / 241
- **Narrow (`links[type=paper]` only)**: 105 / 241
- has textbook/book link: 39
- has arxiv URL anywhere: 43
- has `ref` string: 235
- has `.references-db` entry: 231
- **missing paper link (narrow)**: 136
- **missing all literature (wide)**: 0

## Surface 2 — modal paper popup

- has `.papers-db` entry: 170 / 241
- has rendered `Papers/modules/*.html`: 170 / 241
- covered by bespoke pillar paper: 86 / 241
- **modal loadable** (papers-db OR bespoke): 183 / 241
- **not loadable**: 58

## Surface 3 — KaTeX render correctness

- static well-formedness: 166 pass · 4 fail · 71 n/a
- dynamic render (Puppeteer): 0 pass · 0 fail · 241 unknown

_Run `make papers-render-check` to populate dynamic render status._

## Orphan papers (no node)

23 `.papers-db` entries for Lean files no longer in `.sorry-db`. Housekeeping candidates — auto-generator never garbage-collected them.

- `PhysProof/Validation/AsymptoticFreedomTest.lean`
- `PhysProof/Validation/BekensteinTest.lean`
- `PhysProof/Validation/BellTest.lean`
- `PhysProof/Validation/BlackHoleTest.lean`
- `PhysProof/Validation/CMBTest.lean`
- `PhysProof/Validation/CPViolationTest.lean`
- `PhysProof/Validation/CasimirQHETest.lean`
- `PhysProof/Validation/ConstructiveQFTTest.lean`
- `PhysProof/Validation/ElectronGMinus2Test.lean`
- `PhysProof/Validation/GUTTest.lean`
- `PhysProof/Validation/GlueballTest.lean`
- `PhysProof/Validation/GravitationalWaveTest.lean`
- `PhysProof/Validation/HiggsTest.lean`
- `PhysProof/Validation/LambShiftTest.lean`
- `PhysProof/Validation/MuonGMinus2Test.lean`
- `PhysProof/Validation/NeutrinoTest.lean`
- `PhysProof/Validation/QCDTest.lean`
- `PhysProof/Validation/QuarkMassTest.lean`
- `PhysProof/Validation/SpectralTest.lean`
- `PhysProof/Validation/SuperconductorTest.lean`
- `PhysProof/Validation/TeleportationTest.lean`
- `PhysProof/Validation/TopQuarkTest.lean`
- `PhysProof/Validation/WBosonTest.lean`

## Missing modal paper (no `.papers-db`, not in pillar scope)

### PhysProof/Analysis/UnboundedOperator/ — 1

- **analytic_vector** — `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` — Analytic Vectors & Nelson's Theorem

### PhysProof/Foundations/Metatheory/ — 5

- **revelephant_bridge** — `PhysProof/Foundations/Metatheory/AwarenessRevElephantBridge.lean` — Awareness ↔ RevElephant Bridge (§4 closures)
- **honest_gaps** — `PhysProof/Foundations/Metatheory/HonestGaps.lean` — Honest Open Gaps (In-Verse Elephant §8)
- **metatheory_lean4lean_adapter** — `PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean` — Lean4Lean Adapter (Local Stub)
- **revelephant_taxonomy** — `PhysProof/Foundations/Metatheory/RevElephantTaxonomy.lean` — RevElephant Taxonomy (§5 correspondence)
- **sheaf_of_sorries** — `PhysProof/Foundations/Metatheory/SheafOfSorries.lean` — Sheaf of Sorries (§5-§6 research direction)

### PhysProof/Mathlib/HilbertTensorProduct.lean/ — 1

- **hilbert_tensor_product** — `PhysProof/Mathlib/HilbertTensorProduct.lean` — Hilbert Tensor Product (n-Particle Sector Completion)

### PhysProof/Mathlib/SymMapDescent.lean/ — 1

- **sym_map_descent** — `PhysProof/Mathlib/SymMapDescent.lean` — SymMap Descent (injective)

### PhysProof/Validation/CondensedMatter/ — 7

- **casimir_qhe_test** — `PhysProof/Validation/CondensedMatter/CasimirQHETest.lean` — Casimir Effect & Quantum Hall Validation
- **condensed_matter_benchmarks_test** — `PhysProof/Validation/CondensedMatter/CondensedMatterBenchmarksTest.lean` — Condensed-Matter Benchmarks — Josephson, von Klitzing, BCS
- **condensed_matter_classics_test** — `PhysProof/Validation/CondensedMatter/CondensedMatterClassicsTest.lean` — Condensed-Matter Classics — Lambda Point, BKT, Debye, Coherence Length
- **fqhe_fractional_charge_test** — `PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean` — Fractional Quantum Hall — Quasiparticle Fractional Charge
- **graphene_qhe_test** — `PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean` — Graphene Half-Integer Quantum Hall Effect
- **josephson_test** — `PhysProof/Validation/CondensedMatter/JosephsonTest.lean` — Josephson Effect Validation
- **superconductor_test** — `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean` — Superconductor BCS Validation

### PhysProof/Validation/CosmologyGravity/ — 6

- **black_hole_shadow_test** — `PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean` — Black Hole Shadows — EHT M87* & Sgr A* vs Kerr Geometry
- **black_hole_test** — `PhysProof/Validation/CosmologyGravity/BlackHoleTest.lean` — Black Hole Shadow Validation
- **cmb_test** — `PhysProof/Validation/CosmologyGravity/CMBTest.lean` — CMB & Cosmological Validation
- **classical_and_pta_test** — `PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean` — Classical GR + Pulsar Timing Array Tests
- **gravitational_wave_test** — `PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean` — Gravitational Wave Validation
- **precision_gr_test** — `PhysProof/Validation/CosmologyGravity/PrecisionGRTest.lean` — Precision Tests of General Relativity

### PhysProof/Validation/HeisenbergMetrologyTest.lean/ — 1

- **heisenberg_metrology_test** — `PhysProof/Validation/HeisenbergMetrologyTest.lean` — Heisenberg-Limit Metrology — NOON-State Phase Estimation

### PhysProof/Validation/InformationEngineTest.lean/ — 1

- **information_engine_test** — `PhysProof/Validation/InformationEngineTest.lean` — Information Engines — Maxwell's Demon & Szilard's Bound

### PhysProof/Validation/InformationTheoryBenchmarksTest.lean/ — 1

- **information_theory_benchmarks_test** — `PhysProof/Validation/InformationTheoryBenchmarksTest.lean` — Information-Theory Benchmarks — Shannon, Holevo, QKD

### PhysProof/Validation/PageWoottersTimeEmergenceTest.lean/ — 1

- **page_wootters_time_emergence_test** — `PhysProof/Validation/PageWoottersTimeEmergenceTest.lean` — Page-Wootters Time Emergence — Moreva 2014

### PhysProof/Validation/ParticlePhysics/ — 17

- **asymptotic_freedom_test** — `PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean` — Asymptotic Freedom Validation
- **bell_test** — `PhysProof/Validation/ParticlePhysics/BellTest.lean` — Bell Test Showcase
- **chsh_loophole_free_test** — `PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean` — Loophole-Free CHSH Benchmarks
- **cp_violation_test** — `PhysProof/Validation/ParticlePhysics/CPViolationTest.lean` — CP Violation & CKM Matrix
- **constructive_qft_test** — `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean` — Constructive QFT Validation
- **electron_gminus2_test** — `PhysProof/Validation/ParticlePhysics/ElectronGMinus2Test.lean` — Electron g-2 Precision Test
- **gut_test** — `PhysProof/Validation/ParticlePhysics/GUTTest.lean` — GUT & Symmetry Breaking Validation
- **glueball_test** — `PhysProof/Validation/ParticlePhysics/GlueballTest.lean` — Glueball Mass Gap Validation
- **higgs_test** — `PhysProof/Validation/ParticlePhysics/HiggsTest.lean` — Higgs Boson Mass Validation
- **lamb_shift_test** — `PhysProof/Validation/ParticlePhysics/LambShiftTest.lean` — Hydrogen Lamb Shift Validation
- **muon_gminus2_test** — `PhysProof/Validation/ParticlePhysics/MuonGMinus2Test.lean` — Muon g-2 Anomaly
- **neutrino_test** — `PhysProof/Validation/ParticlePhysics/NeutrinoTest.lean` — Neutrino Mass & LEP Validation
- **qcd_test** — `PhysProof/Validation/ParticlePhysics/QCDTest.lean` — QCD & Mass Gap Validation
- **quark_mass_test** — `PhysProof/Validation/ParticlePhysics/QuarkMassTest.lean` — Quark Mass Spectrum
- **spectral_test** — `PhysProof/Validation/ParticlePhysics/SpectralTest.lean` — Spectral Test
- **top_quark_test** — `PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean` — Top Quark Mass Validation
- **wboson_test** — `PhysProof/Validation/ParticlePhysics/WBosonTest.lean` — W Boson Mass Validation

### PhysProof/Validation/QuantumCloningTest.lean/ — 1

- **quantum_cloning_test** — `PhysProof/Validation/QuantumCloningTest.lean` — Quantum Cloning Bounds — Bužek-Hillery, Werner, Sciarrino

### PhysProof/Validation/QuantumGravity/ — 8

- **bekenstein_test** — `PhysProof/Validation/QuantumGravity/BekensteinTest.lean` — Bekenstein Test
- **benincasa_dowker_test** — `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean` — Benincasa-Dowker Action — 2-Chain Self-Measurement
- **bousso_bound_test** — `PhysProof/Validation/QuantumGravity/BoussoBoundTest.lean` — Bousso Covariant Entropy Bound — Egan-Lineweaver 2010
- **immirzi_barbero_test** — `PhysProof/Validation/QuantumGravity/ImmirziBarberoTest.lean` — Immirzi-Barbero γ — LQG Derivation-Method Disagreement
- **loop_quantum_cosmology_bounce_test** — `PhysProof/Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean` — Loop Quantum Cosmology — Bounce Critical Density & Area Gap
- **myrheim_meyer_high_dim_test** — `PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean` — Myrheim-Meyer Chain Ratio — High-Dimensional Extension (d=5,6,7)
- **myrheim_meyer_test** — `PhysProof/Validation/QuantumGravity/MyrheimMeyerTest.lean` — Myrheim-Meyer Dimension Estimator — Chain Abundance Ratio
- **spin_network_test** — `PhysProof/Validation/QuantumGravity/SpinNetworkTest.lean` — LQG Spin Network — Area Quantization Self-Measurement

### PhysProof/Validation/QuantumInfo/ — 5

- **hbt_coherence_test** — `PhysProof/Validation/QuantumInfo/HBTCoherenceTest.lean` — Hanbury Brown-Twiss — g²(0) Photon Statistics Benchmarks
- **hom_dip_test** — `PhysProof/Validation/QuantumInfo/HOMDipTest.lean` — Hong-Ou-Mandel Two-Photon Interference
- **quantum_algorithm_benchmarks_test** — `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean` — Quantum-Algorithm Benchmarks — Grover, Heisenberg, Magic-State
- **super_dense_coding_test** — `PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean` — Superdense Coding — Channel Capacity Beyond the Classical Limit
- **teleportation_test** — `PhysProof/Validation/QuantumInfo/TeleportationTest.lean` — Quantum Teleportation Validation

### PhysProof/Validation/QuantumSpeedLimitTest.lean/ — 1

- **quantum_speed_limit_test** — `PhysProof/Validation/QuantumSpeedLimitTest.lean` — Quantum Speed Limits — Mandelstam-Tamm, Margolus-Levitin, Lloyd

### PhysProof/Validation/UltimateLaptopTest.lean/ — 1

- **ultimate_laptop_test** — `PhysProof/Validation/UltimateLaptopTest.lean` — Ultimate Laptop Test — Moore's Law Trajectory vs Lloyd Ceiling

## Static well-formedness failures

- **semigroup** — `PhysProof/Analysis/UnboundedOperator/Semigroup.lean` — odd $ count (after $$ strip): 639
- **metatheory_vexpr** — `PhysProof/Foundations/Metatheory/VExpr.lean` — tag imbalance: 9 unclosed/dangling
- **benincasa_dowker** — `PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean` — \[ ≠ \]: 1 vs 0
- **dimensional_emergence** — `PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean` — \[ ≠ \]: 1 vs 0

## Missing paper-link citation (narrow Surface 1)

136 nodes have no `links[type=paper]`. Many have textbook / wiki / mathlib links instead — the dashboard References card still renders. This list is the remediation target for **primary-literature** anchoring (arXiv / DOI), not the broader 'any reference' question.

### PhysProof/Algebra/LieGroup/ — 5

- **compact_simple** — `PhysProof/Algebra/LieGroup/CompactSimple.lean` (textbook, refs-db)
- **matrix_lie** — `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean` (textbook, refs-db)
- **representations** — `PhysProof/Algebra/LieGroup/Representations.lean` (textbook, refs-db)
- **so_connectivity** — `PhysProof/Algebra/LieGroup/SOConnectivity.lean` (refs-db)
- **special_orthogonal** — `PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean` (textbook, refs-db)

### PhysProof/Analysis/Distribution/ — 3

- **ovd** — `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean` (textbook, refs-db)
- **schwartz** — `PhysProof/Analysis/Distribution/SchwartzSpace.lean` (textbook, refs-db)
- **tempered_dist** — `PhysProof/Analysis/Distribution/TemperedDistribution.lean` (textbook, refs-db)

### PhysProof/Analysis/FunctionalIntegral/ — 1

- **gaussian** — `PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean` (textbook, refs-db)

### PhysProof/Analysis/SpectralTheory/ — 1

- **pvm_bridge** — `PhysProof/Analysis/SpectralTheory/PVMBridge.lean` (textbook, refs-db)

### PhysProof/Analysis/UnboundedOperator/ — 11

- **adjoint** — `PhysProof/Analysis/UnboundedOperator/Adjoint.lean` (refs-db)
- **analytic_vector** — `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` (refs-db)
- **unbounded_basic** — `PhysProof/Analysis/UnboundedOperator/Basic.lean` (refs-db)
- **hille_yosida** — `PhysProof/Analysis/UnboundedOperator/HilleYosida.lean` (refs-db)
- **pvm_integration** — `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` (refs-db)
- **pvm_measure_integration** — `PhysProof/Analysis/UnboundedOperator/PVMMeasureIntegration.lean` (refs-db)
- **semigroup** — `PhysProof/Analysis/UnboundedOperator/Semigroup.lean` (refs-db)
- **spectral_measure** — `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` (refs-db)
- **spectral_thm** — `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` (textbook, refs-db)
- **spectrum** — `PhysProof/Analysis/UnboundedOperator/Spectrum.lean` (refs-db)
- _… and 1 more in this directory_

### PhysProof/Axioms/MathLibDebt.lean/ — 1

- **mathlib_debt** — `PhysProof/Axioms/MathLibDebt.lean` (textbook, refs-db)

### PhysProof/Bridge/QuantumInfoBridge.lean/ — 1

- **pvm_povm_bridge** — `PhysProof/Bridge/QuantumInfoBridge.lean` (textbook, refs-db)

### PhysProof/Computable/HydrogenSpectrum.lean/ — 1

- **computable_hydrogen** — `PhysProof/Computable/HydrogenSpectrum.lean` (refs-db)

### PhysProof/Foundations/CellularAutomata.lean/ — 1

- **cellular_automata** — `PhysProof/Foundations/CellularAutomata.lean` (refs-db)

### PhysProof/Foundations/ComputableAnalysis/ — 6

- **certified_approx** — `PhysProof/Foundations/ComputableAnalysis/CertifiedApproximation.lean` (refs-db)
- **computable_real** — `PhysProof/Foundations/ComputableAnalysis/ComputableReal.lean` (refs-db)
- **finite_dim_spectral** — `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` (refs-db)
- **neural_approx** — `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean` (refs-db)
- **neural_gap_detection** — `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean` (refs-db)
- **prediction_equiv** — `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean` (refs-db)

### PhysProof/Foundations/Convention.lean/ — 1

- **convention** — `PhysProof/Foundations/Convention.lean` (textbook, refs-db)

### PhysProof/Foundations/Holography/ — 3

- **hawking_area_theorem** — `PhysProof/Foundations/Holography/AreaTheorem.lean` (refs-db)
- **hawking_area_theorem_gw250114** — `PhysProof/Foundations/Holography/AreaTheoremGW250114.lean` (refs-db)
- **bekenstein_bousso_triangle** — `PhysProof/Foundations/Holography/BekensteinBousso.lean` (refs-db)

### PhysProof/Foundations/InformationThermodynamics/ — 3

- **margolus_levitin_foundations** — `PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean` (refs-db)
- **information_thermodynamic_triangle** — `PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean` (refs-db)
- **ultimate_laptop** — `PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean` (refs-db)

### PhysProof/Foundations/ItFromBit/ — 11

- **bf_compiler** — `PhysProof/Foundations/ItFromBit/Compiler.lean` (refs-db)
- **bf_gap_correctness** — `PhysProof/Foundations/ItFromBit/GapCorrectness.lean` (refs-db)
- **gap_corr_computation** — `PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean` (refs-db)
- **gap_corr_frames** — `PhysProof/Foundations/ItFromBit/GapCorrectnessFrames.lean` (refs-db)
- **gap_corr_structure** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructure.lean` (refs-db)
- **gap_corr_structure_native** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructureNative.lean` (refs-db)
- **gap_corr_structure_scan_checks** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.lean` (refs-db)
- **hardware_in_the_loop** — `PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean` (refs-db)
- **bf_interpreter** — `PhysProof/Foundations/ItFromBit/Interpreter.lean` (refs-db)
- **register_machine** — `PhysProof/Foundations/ItFromBit/RegisterMachine.lean` (refs-db)
- _… and 1 more in this directory_

### PhysProof/Foundations/PhysicalConstants.lean/ — 1

- **phys_constants** — `PhysProof/Foundations/PhysicalConstants.lean` (refs-db)

### PhysProof/Foundations/Pregeometry/ — 1

- **pregeometry_discrete_minimum_triangle** — `PhysProof/Foundations/Pregeometry/Triangle.lean` (refs-db)

### PhysProof/Foundations/QuantumDarwinism/ — 1

- **qd_quantum_info_bridge** — `PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean` (refs-db)

### PhysProof/Geometry/FiberBundle/ — 5

- **associated_bundle** — `PhysProof/Geometry/FiberBundle/AssociatedBundle.lean` (textbook, refs-db)
- **connection** — `PhysProof/Geometry/FiberBundle/Connection.lean` (textbook, refs-db)
- **curvature** — `PhysProof/Geometry/FiberBundle/Curvature.lean` (textbook, refs-db)
- **gauge_quotient** — `PhysProof/Geometry/FiberBundle/GaugeQuotient.lean` (refs-db)
- **principal_bundle** — `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean` (textbook, refs-db)

### PhysProof/Geometry/Riemannian/ — 1

- **hodge** — `PhysProof/Geometry/Riemannian/HodgeStar.lean` (textbook, refs-db)

### PhysProof/Interactive/Explore.lean/ — 1

- **interactive_explore** — `PhysProof/Interactive/Explore.lean` (refs-db)

### PhysProof/Linter.lean — 1

- **linter** — `PhysProof/Linter.lean` (refs-db)

### PhysProof/Mathlib/HilbertTensorProduct.lean/ — 1

- **hilbert_tensor_product** — `PhysProof/Mathlib/HilbertTensorProduct.lean` (textbook)

### PhysProof/Mathlib/IteratedTensor.lean/ — 1

- **iterated_tensor** — `PhysProof/Mathlib/IteratedTensor.lean` (refs-db)

### PhysProof/Mathlib/PermanentPosSemidef.lean/ — 1

- **permanent_pos_semidef** — `PhysProof/Mathlib/PermanentPosSemidef.lean` (refs-db)

### PhysProof/Mathlib/SchurHadamard.lean/ — 1

- **schur_hadamard** — `PhysProof/Mathlib/SchurHadamard.lean` (refs-db)

### PhysProof/Mathlib/SymMapDescent.lean/ — 1

- **sym_map_descent** — `PhysProof/Mathlib/SymMapDescent.lean` (refs-db)

### PhysProof/Mathlib/ULiftInnerProduct.lean/ — 1

- **ulift_inner_product** — `PhysProof/Mathlib/ULiftInnerProduct.lean` (refs-db)

### PhysProof/Physics/Classical/ — 5

- **hamiltonian** — `PhysProof/Physics/Classical/Hamiltonian.lean` (textbook, refs-db)
- **lagrangian** — `PhysProof/Physics/Classical/Lagrangian.lean` (textbook, refs-db)
- **maxwell** — `PhysProof/Physics/Classical/Maxwell.lean` (textbook, refs-db)
- **noether** — `PhysProof/Physics/Classical/Noether.lean` (textbook, refs-db)
- **ym_equations** — `PhysProof/Physics/Classical/YangMillsClassical.lean` (textbook, refs-db)

### PhysProof/Physics/CondensedMatter/ — 2

- **crystal_lattice** — `PhysProof/Physics/CondensedMatter/CrystalLattice.lean` (refs-db)
- **tight_binding** — `PhysProof/Physics/CondensedMatter/TightBinding.lean` (refs-db)

### PhysProof/Physics/QFT/ — 7

- **ope** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **short_distance** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **local_op_assign** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **stress_tensor** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **clustering** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **lattice_limit** — `PhysProof/Physics/QFT/Constructive/LatticeLimit.lean` (refs-db)
- **fockspace_continuity_harness** — `PhysProof/Physics/QFT/FreeField/FockSpaceContinuityHarness.lean`

### PhysProof/Physics/Quantum/ — 3

- **harmonic_osc** — `PhysProof/Physics/Quantum/HarmonicOscillator.lean` (textbook, refs-db)
- **hilbert_qm** — `PhysProof/Physics/Quantum/HilbertSpaceQM.lean` (textbook, refs-db)
- **schrodinger** — `PhysProof/Physics/Quantum/SchrodingerEquation.lean` (textbook, refs-db)

### PhysProof/Targets/YangMillsMassGap.lean/ — 1

- **finite_mass** — `PhysProof/Targets/YangMillsMassGap.lean` (refs-db)

### PhysProof/Validation/CondensedMatter/ — 7

- **casimir_qhe_test** — `PhysProof/Validation/CondensedMatter/CasimirQHETest.lean` (refs-db)
- **condensed_matter_benchmarks_test** — `PhysProof/Validation/CondensedMatter/CondensedMatterBenchmarksTest.lean` (refs-db)
- **condensed_matter_classics_test** — `PhysProof/Validation/CondensedMatter/CondensedMatterClassicsTest.lean` (refs-db)
- **fqhe_fractional_charge_test** — `PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean` (refs-db)
- **graphene_qhe_test** — `PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean` (refs-db)
- **josephson_test** — `PhysProof/Validation/CondensedMatter/JosephsonTest.lean` (refs-db)
- **superconductor_test** — `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean` (refs-db)

### PhysProof/Validation/CosmologyGravity/ — 6

- **black_hole_shadow_test** — `PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean` (refs-db)
- **black_hole_test** — `PhysProof/Validation/CosmologyGravity/BlackHoleTest.lean` (refs-db)
- **cmb_test** — `PhysProof/Validation/CosmologyGravity/CMBTest.lean` (refs-db)
- **classical_and_pta_test** — `PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean` (refs-db)
- **gravitational_wave_test** — `PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean` (refs-db)
- **precision_gr_test** — `PhysProof/Validation/CosmologyGravity/PrecisionGRTest.lean` (refs-db)

### PhysProof/Validation/DigitalTest.lean/ — 1

- **digital_test** — `PhysProof/Validation/DigitalTest.lean` (refs-db)

### PhysProof/Validation/HeisenbergMetrologyTest.lean/ — 1

- **heisenberg_metrology_test** — `PhysProof/Validation/HeisenbergMetrologyTest.lean` (refs-db)

### PhysProof/Validation/InformationEngineTest.lean/ — 1

- **information_engine_test** — `PhysProof/Validation/InformationEngineTest.lean` (refs-db)

### PhysProof/Validation/InformationTheoryBenchmarksTest.lean/ — 1

- **information_theory_benchmarks_test** — `PhysProof/Validation/InformationTheoryBenchmarksTest.lean` (refs-db)

### PhysProof/Validation/LandauerTest.lean/ — 1

- **landauer_test** — `PhysProof/Validation/LandauerTest.lean` (refs-db)

### PhysProof/Validation/PageWoottersTimeEmergenceTest.lean/ — 1

- **page_wootters_time_emergence_test** — `PhysProof/Validation/PageWoottersTimeEmergenceTest.lean` (refs-db)

### PhysProof/Validation/ParticlePhysics/ — 17

- **asymptotic_freedom_test** — `PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean` (refs-db)
- **bell_test** — `PhysProof/Validation/ParticlePhysics/BellTest.lean` (refs-db)
- **chsh_loophole_free_test** — `PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean` (refs-db)
- **cp_violation_test** — `PhysProof/Validation/ParticlePhysics/CPViolationTest.lean` (refs-db)
- **constructive_qft_test** — `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean` (refs-db)
- **electron_gminus2_test** — `PhysProof/Validation/ParticlePhysics/ElectronGMinus2Test.lean` (refs-db)
- **gut_test** — `PhysProof/Validation/ParticlePhysics/GUTTest.lean` (refs-db)
- **glueball_test** — `PhysProof/Validation/ParticlePhysics/GlueballTest.lean` (refs-db)
- **higgs_test** — `PhysProof/Validation/ParticlePhysics/HiggsTest.lean` (refs-db)
- **lamb_shift_test** — `PhysProof/Validation/ParticlePhysics/LambShiftTest.lean` (refs-db)
- _… and 7 more in this directory_

### PhysProof/Validation/QuantumCloningTest.lean/ — 1

- **quantum_cloning_test** — `PhysProof/Validation/QuantumCloningTest.lean` (refs-db)

### PhysProof/Validation/QuantumGravity/ — 8

- **bekenstein_test** — `PhysProof/Validation/QuantumGravity/BekensteinTest.lean` (refs-db)
- **benincasa_dowker_test** — `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean` (refs-db)
- **bousso_bound_test** — `PhysProof/Validation/QuantumGravity/BoussoBoundTest.lean` (refs-db)
- **immirzi_barbero_test** — `PhysProof/Validation/QuantumGravity/ImmirziBarberoTest.lean` (refs-db)
- **loop_quantum_cosmology_bounce_test** — `PhysProof/Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean` (refs-db)
- **myrheim_meyer_high_dim_test** — `PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean` (refs-db)
- **myrheim_meyer_test** — `PhysProof/Validation/QuantumGravity/MyrheimMeyerTest.lean` (refs-db)
- **spin_network_test** — `PhysProof/Validation/QuantumGravity/SpinNetworkTest.lean` (refs-db)

### PhysProof/Validation/QuantumInfo/ — 5

- **hbt_coherence_test** — `PhysProof/Validation/QuantumInfo/HBTCoherenceTest.lean` (refs-db)
- **hom_dip_test** — `PhysProof/Validation/QuantumInfo/HOMDipTest.lean` (refs-db)
- **quantum_algorithm_benchmarks_test** — `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean` (refs-db)
- **super_dense_coding_test** — `PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean` (refs-db)
- **teleportation_test** — `PhysProof/Validation/QuantumInfo/TeleportationTest.lean` (refs-db)

### PhysProof/Validation/QuantumSpeedLimitTest.lean/ — 1

- **quantum_speed_limit_test** — `PhysProof/Validation/QuantumSpeedLimitTest.lean` (refs-db)

### PhysProof/Validation/UltimateLaptopTest.lean/ — 1

- **ultimate_laptop_test** — `PhysProof/Validation/UltimateLaptopTest.lean` (refs-db)

