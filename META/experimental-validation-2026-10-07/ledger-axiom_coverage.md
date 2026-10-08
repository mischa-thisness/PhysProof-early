# Ledger — `axiom_coverage` (agent F, session 921, 2026-10-07)

Cross-cutting scope: axiom → experiment map (D1), test-strength audit of the existing benchmark (D2), coverage gaps by module (D3). One JSON line per finding in `ledger-axiom_coverage.jsonl` (188 lines: D1 123, D2 48, D3 17). Every DOI below was resolved through Crossref or the arXiv abstract page; `evidence` is `value-verified` only where the number was read from the abstract.

## 0. Headline findings (read these first)

1. **The axiom-dependency matrix coverage (37.6 %, 50 axioms) is 0 % at the kernel level.** For every one of the 50 "covered" axioms I checked whether any Validation module carrying the listed experiments transitively imports the axiom's module (`.module-import-graph.json`). None does. The edges come from the sorry-db dashboard DAG: an experiment node `blocks` a milestone (e.g. `particle_zoo_test` → `ym_mass_gap`, `grand_unification`; `digital_test` → `pregeometry_target`; `landauer_test` → `digital_physics`), and the milestone's `blockedBy` ancestors contain files that textually use the axiom. `ParticleZooTest.lean` imports only `TestablePrediction` and `HiggsTest`; it cannot depend on `compact_simple_classification`. Every matrix edge in the repo today is a phantom in the sense `docs/VALIDATION-AS-PROOF.md` uses the word (co-location by DAG topology instead of semantic use). The `coverage_pct` figure should not be quoted until the matrix uses import reachability or `#print axioms` closures.
2. **Level-3/level-4 axioms are essentially unreached by the benchmark.** Of the 88 L3–L5 axioms, none is NAMED by any Validation theorem, and only 5 (`BDActionContinuumLimitHolds.placeholder`, `VolumeOperatorSelfAdjointHolds.placeholder`, `SpinNetworkFromTriangulationHolds.placeholder`, `SpinNetworkHolonomyHolds.placeholder`, `strong_qd_implies_approx_sbs`) sit in a module some Validation file imports at all; 33 have *consequence-level* coverage (an existing Measurement tests a downstream prediction, listed with a `[NOT import-wired]` flag), 26 have a verified proposal, and 55 have no experiment that could bear on them (mathematical debt, metatheory, opaque thesis-level Props, RH). The 9 s919 DEGENERATE axioms are flagged: as typed they are provable, so no experiment can test them until RQ-1…RQ-7 restate them.
3. **Among the 43 weak benchmark claims, 13 bound tightenings are derivable today** from theorems already in the repo (two-loop g-2 residual, the hydrogen Dirac sandwich, the reduced-mass Rydberg 1S–2S prediction, the PDG-literal mass ratio, the derived Lloyd ceiling); 23 self-banded rows are theory constants masquerading as Measurements and should be retired as Measurements rather than re-banded; the Lloyd/Sun/glueball/proton inequality tests must stay wide because the theory predicts only an inequality.
4. **The five `pass: false` rows all carry kernel-checked negations** (`co_spacing_ratio_not_consistent_with_harmonic`, `bbn_lithium7_not_consistent_with_sbbn_band`, `hogan_prediction_not_consistent_with_null_band`, `z_mass_mutant_rejected`, `alpha_mutant_rejected`); none is a bare YAML flag.
5. Things that look wrong are collected in §6.

## 1. Axiom → experiment map (D1)

Modules read: every axiom STATEMENT in `.axiom-stratification.json` (133; extracted to the scratchpad and read, not the docstrings), the `opaque P : Prop` definitions behind all 61 `.placeholder` axioms, `Axioms/MathLibDebt.lean` (registries), `Axioms/DegenerateStatements.lean`, the s919 FOLLOWUPS §5 (RQ-1…RQ-7), and the matrix script's `build_matrix`/`map_axioms_to_nodes`.

| Level | lines | proposed experiment | consequence-level existing coverage only | no experiment can bear |
|---|---|---|---|---|
| L2 | 35 | 2 | 2 | 31 |
| L3 | 19 | 8 | 0 | 11 |
| L4 | 68 | 15 | 16 | 37 |
| L5 | 1 | 0 | 0 | 1 |

Every `existing_coverage` entry carries `[import-wired]` or `[NOT import-wired]`, computed from the module graph. Only 5 L3/L4 entries are import-wired (`BDActionContinuumLimitHolds.placeholder` via QuantumGravity/BenincasaDowkerTest.lean, `VolumeOperatorSelfAdjointHolds.placeholder` via QuantumGravity/SpinNetworkTest.lean, `SpinNetworkFromTriangulationHolds.placeholder` via QuantumGravity/SpinNetworkTest.lean, `SpinNetworkHolonomyHolds.placeholder` via QuantumGravity/SpinNetworkTest.lean, `strong_qd_implies_approx_sbs` via QuantumInfo/QuantumDarwinismTest.lean); every other existing-coverage entry reaches the axiom's module by no import path, i.e. it covers a consequence stated in a file that never sees the axiom.

### 1a. Full map

| Axiom | Lvl | Degenerate | Existing coverage (consequence level) | Proposed experiment (verified) | Pri |
|---|---|---|---|---|---|
| `LieGroupRepIsSmooth.placeholder` | L2 |  | — (Mathematical infrastructure (charter build-queue item); no measurement bears. Listed only ) | — | 3 |
| `clebschGordan_equivariant_iso_inhabited_axiom` | L2 |  | — (Mathematical infrastructure (charter build-queue item); no measurement bears. Listed only ) | — | 3 |
| `cameron_martin_withDensity_axiom` | L2 |  | — (Mathematical infrastructure (charter build-queue item); no measurement bears. Listed only ) | — | 3 |
| `spectralPVM_exists_axiom` | L2 |  | — (Mathematical infrastructure (charter build-queue item); no measurement bears. Listed only ) | — | 3 |
| `ArisesFromOrthogonalizingEvolution` | L2 |  | QuantumSpeedLimitDatumTest.lean:assert_uses_axiom_matching pin | — | 3 |
| `margolus_levitin_action_lower_bound_axiom` | L2 |  | QuantumSpeedLimitDatumTest.lean:(no @experiment row; positive axiom pins ml_axiom_predicts_a…; QuantumSpeedLimitTest.lean:margolus_levitin_saturation_coefficient (π/2 = 1.5708 ± 0.00…; UltimateLaptopTest.lean:apple_m4_max_2025_ops_per_second, commodity_laptop_2003_ops_… | — | 2 |
| `typeCheck_sound` | L2 | RQ-3 | — (Kernel metatheory; no measurement bears.) | — | 3 |
| `LieAlgValued1FormIsSmooth.placeholder` | L2 |  | — (Mathematical infrastructure (charter build-queue item); no measurement bears. Listed only ) | — | 3 |
| `LieAlgValued2FormIsSmooth.placeholder` | L2 |  | — (Mathematical infrastructure (charter build-queue item); no measurement bears. Listed only ) | — | 3 |
| `baez_huerta_commutative_axiom` | L2 |  | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| `wightman_forward_tube_analyticity_axiom` | L2 | RQ-5 | — (Analytic-continuation theorem whose physical consequence is the CPT theorem — covered by c) | — | 3 |
| `borchers_wightman_hk_net` | L2 |  | — (Mathematical infrastructure (charter build-queue item); no measurement bears. Listed only ) | — | 3 |
| `borchers_wightman_hk_gap_transfer` | L2 |  | — (Mathematical infrastructure (charter build-queue item); no measurement bears. Listed only ) | — | 3 |
| `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | L2 |  | — (Mathematical reconstruction theorem (charter Layer 11); experiments reach it only through ) | — | 3 |
| `transferMatrix_spectral_square_root_exists` | L2 | RQ-4 | — (Osterwalder–Seiler positivity of the transfer matrix is mathematics of the lattice measure) | — | 3 |
| `freeScalarField_separable_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_poincareRep_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_poincareRep_mul_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_poincareRep_one_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_poincareRep_unitary_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_vacuum_invariant_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_vacuum_unique_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_energyMomentumOp_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_momentum_selfAdjoint_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_jointSpectralMeasure_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_spectralCondition_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_poincareRep_domain_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_covariance_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_translations_generated_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `freeScalarField_locality_axiom` | L2 |  | — (Mathematical property of a constructed object (the free field), not a physical hypothesis;) | — | 3 |
| `cubitt_perez_wolf_encoding` | L2 |  | — (Computability theorem about Hamiltonians; no measurement bears. Matrix edges (Holometer, L) | — | 3 |
| `cubitt_perez_wolf_encoding_computable` | L2 |  | — (Computability theorem about Hamiltonians; no measurement bears. Matrix edges (Holometer, L) | — | 3 |
| `cubitt_perez_wolf_encoding_halting` | L2 |  | — (Computability theorem about Hamiltonians; no measurement bears. Matrix edges (Holometer, L) | — | 3 |
| `finite_lattice_gap_decidable_axiom` | L2 |  | — (Computability theorem about Hamiltonians; no measurement bears. Matrix edges (Holometer, L) | — | 3 |
| `constructive_yang_mills_existence_axiom` | L2 |  | ParticlePhysics/GlueballTest.lean:glueball_0pp (1.71 ± 0.094 GeV; Chen 2006 lattice), string_t…; ParticlePhysics/QCDTest.lean:proton_mass_pdg (MassGapScaleTest, Set.Ioi 0) | SU(3) pure-gauge glueball spectrum, anisotropic lattice (Morningstar–Peardon 199 | 2 |
| `compact_simple_classification` | L3 | RQ-1 | — | QCD colour factors C_A, C_F from LEP 4-jet events (OPAL 2001) | 2 |
| `G₂` | L3 |  | — (G₂ is not the gauge group of any observed interaction (E₈ appears only in heterotic string) | — | 3 |
| `instTopologicalSpaceG₂` | L3 |  | — (G₂ is not the gauge group of any observed interaction (E₈ appears only in heterotic string) | — | 3 |
| `instGroupG₂` | L3 |  | — (G₂ is not the gauge group of any observed interaction (E₈ appears only in heterotic string) | — | 3 |
| `instCompactSimpleLieGroupG₂` | L3 |  | — (G₂ is not the gauge group of any observed interaction (E₈ appears only in heterotic string) | — | 3 |
| `E₈` | L3 |  | — (E₈ is not the gauge group of any observed interaction (E₈ appears only in heterotic string) | — | 3 |
| `instTopologicalSpaceE₈` | L3 |  | — (E₈ is not the gauge group of any observed interaction (E₈ appears only in heterotic string) | — | 3 |
| `instGroupE₈` | L3 |  | — (E₈ is not the gauge group of any observed interaction (E₈ appears only in heterotic string) | — | 3 |
| `instCompactSimpleLieGroupE₈` | L3 |  | — (E₈ is not the gauge group of any observed interaction (E₈ appears only in heterotic string) | — | 3 |
| `OSHamiltonian_axiom` | L3 | RQ-6 | — (Mathematical (Hille–Yosida generator of the OS semigroup). Its physical content — a positi) | — | 3 |
| `order_plus_number_eq_geometry` | L3 |  | QuantumGravity/LorentzViolationGRBTest.lean:eqg_lower_bound_linear (12×10¹⁸ GeV, GRB 221009A), grb221009…; QuantumGravity/MyrheimMeyerTest.lean:mm_ratio_dim2, mm_ratio_dim4, mm_dim_inferred_from_ratio | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fermi-LAT GRB 090510 | 2 |
| `Spin10` | L3 |  | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| `Spin10.instGroup` | L3 |  | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| `Spin10.instTopologicalSpace` | L3 |  | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| `Spin10.instCompactSimpleLieGroup` | L3 |  | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| `inclSU5_Spin10` | L3 | RQ-2 | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| `inclPS_Spin10` | L3 | RQ-2 | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| `mathlib_debt_limit_cluster_decomposition` | L3 | RQ-7 | — (Mathematical (Glimm–Jaffe 18.4 / Reed–Simon V.3). No experiment measures a thermodynamic l) | — | 3 |
| `mathlib_debt_limit_temperedness` | L3 | RQ-7 | — (Mathematical (Glimm–Jaffe 18.4 / Reed–Simon V.3). No experiment measures a thermodynamic l) | — | 3 |
| `su_n_simply_connected_axiom` | L4 |  | — (Topological fact about SU(n); no measurement bears (its physical consequences — absence of) | — | 3 |
| `ConstructorRetainsAbility.placeholder` | L4 |  | — (No quantitative constructor-theory experiment exists; the property is structural (a “ready) | — | 3 |
| `closedN'_through_adapter` | L4 |  | — (Metatheory of the Lean kernel; no physical measurement bears on it. Retires when the Lean4) | — | 3 |
| `weakN_through_adapter` | L4 |  | — (Metatheory of the Lean kernel; no physical measurement bears on it. Retires when the Lean4) | — | 3 |
| `isType_through_adapter` | L4 |  | — (Metatheory of the Lean kernel; no physical measurement bears on it. Retires when the Lean4) | — | 3 |
| `correspondence_falsifier_specified_to_H1` | L4 |  | — (Deliberately preserved falsifier of the sheaf-of-sorries correspondence (CLAUDE.md: the co) | — | 3 |
| `correspondence_falsifier_axiom_discharged_to_H2` | L4 |  | — (Deliberately preserved falsifier of the sheaf-of-sorries correspondence (CLAUDE.md: the co) | — | 3 |
| `BDActionContinuumLimitHolds.placeholder` | L4 |  | QuantumGravity/BenincasaDowkerTest.lean:bd_2d_coeff_c0, bd_2d_coeff_c1, bd_2d_coeff_c2, bd_2d_chain_… | — | 3 |
| `CdtPhaseStructureHolds.placeholder` | L4 |  | QuantumGravity/LorentzViolationGRBTest.lean:eqg_lower_bound_linear | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fermi-LAT GRB 090510 | 3 |
| `CdtSpectralDimensionReductionHolds.placeholder` | L4 |  | QuantumGravity/LorentzViolationGRBTest.lean:eqg_lower_bound_linear | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fermi-LAT GRB 090510 | 3 |
| `bekenstein_constrains_causet_size` | L4 |  | QuantumGravity/BekensteinTest.lean:sgrA_mass, m87_mass; QuantumGravity/BoussoBoundTest.lean:universe_entropy_egan_lineweaver_log10, cosmic_horizon_bouss… | — | 2 |
| `RideoutSorkinClassificationHolds.placeholder` | L4 |  | — (Combinatorial classification theorem; no measurement bears.) | — | 3 |
| `SpontaneousDimensionalReductionHolds.placeholder` | L4 |  | QuantumGravity/LorentzViolationGRBTest.lean:eqg_lower_bound_linear | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fermi-LAT GRB 090510 | 3 |
| `LawWithoutLawHolds.placeholder` | L4 |  | — (Philosophical thesis; not a quantitative claim.) | — | 3 |
| `BitCountDeterminesDimensionHolds.placeholder` | L4 |  | QuantumGravity/MyrheimMeyerTest.lean:mm_ratio_dim2 (1/4), mm_ratio_dim4 (1/60), mm_dim_inferred_f…; QuantumGravity/MyrheimMeyerHighDimTest.lean:mm_ratio_dim5, mm_ratio_dim6, mm_ratio_dim7 | — | 3 |
| `HauptvermutungHolds.placeholder` | L4 |  | — (Mathematical theorem/conjecture about posets and Lorentzian manifolds; no measurement bear) | — | 3 |
| `MalamentTheoremHolds.placeholder` | L4 |  | — (Mathematical theorem/conjecture about posets and Lorentzian manifolds; no measurement bear) | — | 3 |
| `KleitmanRothschildHolds.placeholder` | L4 |  | — (Mathematical theorem/conjecture about posets and Lorentzian manifolds; no measurement bear) | — | 3 |
| `CheegerMullerSchraderHolds.placeholder` | L4 |  | — (Numerical-analysis convergence theorem and a structural analogy; no measurement bears.) | — | 3 |
| `ReggeParallelsWilsonHolds.placeholder` | L4 |  | — (Numerical-analysis convergence theorem and a structural analogy; no measurement bears.) | — | 3 |
| `VolumeOperatorSelfAdjointHolds.placeholder` | L4 |  | QuantumGravity/SpinNetworkTest.lean:lqg_min_nonzero_spin_label (1 ± 0), lqg_spin_half_casimir (3…; QuantumGravity/LoopQuantumCosmologyBounceTest.lean:lqc_area_gap_over_planck_squared (5.17 ± 0.02), lqc_critical… | — | 3 |
| `SpinNetworkFromTriangulationHolds.placeholder` | L4 |  | QuantumGravity/SpinNetworkTest.lean:lqg_min_nonzero_spin_label (1 ± 0), lqg_spin_half_casimir (3…; QuantumGravity/LoopQuantumCosmologyBounceTest.lean:lqc_area_gap_over_planck_squared (5.17 ± 0.02), lqc_critical… | — | 3 |
| `SpinNetworkHolonomyHolds.placeholder` | L4 |  | QuantumGravity/SpinNetworkTest.lean:lqg_min_nonzero_spin_label (1 ± 0), lqg_spin_half_casimir (3…; QuantumGravity/LoopQuantumCosmologyBounceTest.lean:lqc_area_gap_over_planck_squared (5.17 ± 0.02), lqc_critical… | — | 3 |
| `SpinfoamBoundaryHolds.placeholder` | L4 |  | — (Definitional or convergence statements of spinfoam quantum gravity; no measurement bears () | — | 3 |
| `BarrettCraneAmplitudeHolds.placeholder` | L4 |  | — (Definitional or convergence statements of spinfoam quantum gravity; no measurement bears () | — | 3 |
| `EPRLAmplitudeHolds.placeholder` | L4 |  | — (Definitional or convergence statements of spinfoam quantum gravity; no measurement bears () | — | 3 |
| `SpinfoamReggeLimitHolds.placeholder` | L4 |  | — (Definitional or convergence statements of spinfoam quantum gravity; no measurement bears () | — | 3 |
| `SpinfoamPartitionFunctionHolds.placeholder` | L4 |  | — (Definitional or convergence statements of spinfoam quantum gravity; no measurement bears () | — | 3 |
| `SpinfoamCosmologicalConstantHolds.placeholder` | L4 |  | — | Planck 2018 scalar spectral index n_s = 0.965 ± 0.004 | 3 |
| `SpinfoamCompositionHolds.placeholder` | L4 |  | — (Definitional or convergence statements of spinfoam quantum gravity; no measurement bears () | — | 3 |
| `SprinklingExpectedCountHolds.placeholder` | L4 |  | QuantumGravity/MyrheimMeyerTest.lean:mm_ratio_dim2 (1/4), mm_ratio_dim4 (1/60), mm_dim_inferred_f…; QuantumGravity/MyrheimMeyerHighDimTest.lean:mm_ratio_dim5, mm_ratio_dim6, mm_ratio_dim7 | — | 3 |
| `MyrheimMeyerDimensionHolds.placeholder` | L4 |  | QuantumGravity/MyrheimMeyerTest.lean:mm_ratio_dim2 (1/4), mm_ratio_dim4 (1/60), mm_dim_inferred_f…; QuantumGravity/MyrheimMeyerHighDimTest.lean:mm_ratio_dim5, mm_ratio_dim6, mm_ratio_dim7 | — | 3 |
| `MyrheimMeyer2dHolds.placeholder` | L4 |  | QuantumGravity/MyrheimMeyerTest.lean:mm_ratio_dim2 (1/4), mm_ratio_dim4 (1/60), mm_dim_inferred_f…; QuantumGravity/MyrheimMeyerHighDimTest.lean:mm_ratio_dim5, mm_ratio_dim6, mm_ratio_dim7 | — | 3 |
| `IsPerfectHaPPY.placeholder` | L4 |  | — (Tensor-network toy-model statements; no measurement bears.) | — | 3 |
| `MeraEntanglementAreaLawHolds.placeholder` | L4 |  | — | Rényi entanglement entropy measured in a Bose–Hubbard chain (many-body twins) | 3 |
| `BondIsBekenstein.placeholder` | L4 |  | — (Tensor-network toy-model statements; no measurement bears.) | — | 3 |
| `strong_qd_implies_approx_sbs` | L4 |  | QuantumInfo/QuantumDarwinismTest.lean:qd_photonic_branching_fidelity_A (0.859 ± 0.002), qd_photoni… | Quantum Darwinism in an NV centre with its nuclear-spin environment | 3 |
| `gribov_no_global_gauge_axiom` | L4 |  | — (Topological statement about the gauge-orbit space; Landau-gauge Gribov copies are lattice ) | — | 3 |
| `Spin10SpinorAnomalyFreeHolds.placeholder` | L4 |  | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Neutrality of matter: |q_p + q_e| ≲ 1×10⁻²¹ e (acoustic resonator, SF₆) | 2 |
| `PatiSalamSpinIsomorphismHolds.placeholder` | L4 |  | FundamentalConstantsTest.lean:sin2_theta_w (0.23129 ± 0.00004; gut_normalization_weinberg_… | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| `ElitzurTheoremHolds.placeholder` | L4 |  | ParticlePhysics/HiggsTest.lean:higgs_mass_combined (125.25 ± 0.17 GeV), higgs_vev (246.22 ±… | — | 3 |
| `FmsMechanismHolds.placeholder` | L4 |  | ParticlePhysics/HiggsTest.lean:higgs_mass_combined (125.25 ± 0.17 GeV), higgs_vev (246.22 ±… | — | 3 |
| `IsGloballyHyperbolicP.placeholder` | L4 |  | — (Geometric predicates on a spacetime skeleton; no measurement bears.) | — | 3 |
| `HasCauchySurfaceP.placeholder` | L4 |  | — (Geometric predicates on a spacetime skeleton; no measurement bears.) | — | 3 |
| `CausallyConvexM.placeholder` | L4 |  | — (Geometric predicates on a spacetime skeleton; no measurement bears.) | — | 3 |
| `PreservesOrientationM.placeholder` | L4 |  | — (Geometric predicates on a spacetime skeleton; no measurement bears.) | — | 3 |
| `WilsonActionClassicalLimitHolds.placeholder` | L4 |  | ParticlePhysics/GlueballTest.lean:glueball_0pp (1.71 ± 0.094 GeV, lattice), string_tension (0.…; ParticleZooTest.lean:proton_mass, neutron_mass | Ab initio light-hadron masses from lattice QCD (BMW 2008) vs PDG | 3 |
| `ContinuumLimitImpliesPoincareHolds.placeholder` | L4 |  | ParticlePhysics/GlueballTest.lean:glueball_0pp (1.71 ± 0.094 GeV, lattice), string_tension (0.…; ParticleZooTest.lean:proton_mass, neutron_mass | Ab initio light-hadron masses from lattice QCD (BMW 2008) vs PDG | 3 |
| `ItFromBitHandlesContinuousSymmetriesHolds.placeholder` | L4 |  | — (Docstring itself says “documentary claim; formal results are in gauge_invariance_is_exact”) | — | 3 |
| `WickTwoPointCompatible.placeholder` | L4 |  | — (Analytic-continuation statement; no measurement bears.) | — | 3 |
| `VerlindeEntropicGravityHolds.placeholder` | L4 |  | — | First weak-lensing test of Verlinde's emergent gravity (KiDS × GAMA, 33 613 gala | 3 |
| `WdwVsStoneHolds.placeholder` | L4 |  | — (Conceptual statement; no measurement bears.) | — | 3 |
| `PageWoottersMechanismHolds.placeholder` | L4 |  | PageWoottersTimeEmergenceTest.lean:moreva_2014_external_visibility (0.85 ± 0.10), moreva_2014_i… | — | 2 |
| `HartleHawkingNoBoundaryHolds.placeholder` | L4 |  | — | Planck 2018 scalar spectral index n_s = 0.965 ± 0.004 | 3 |
| `BekensteinVerificationBoundHolds.placeholder` | L4 |  | QuantumGravity/BekensteinTest.lean:sgrA_mass, m87_mass; UltimateLaptopTest.lean:apple_m4_max_2025_ops_per_second, lloyd_2000_ultimate_ceilin… | Computational capacity of the universe: ≤10¹²⁰ ops on 10⁹⁰ bits | 2 |
| `BoussoBoundHolds.placeholder` | L4 |  | QuantumGravity/BoussoBoundTest.lean:universe_entropy_egan_lineweaver_log10 (104.49 ± 0.3), cosmi… | — | 2 |
| `CasiniBoundHolds.placeholder` | L4 |  | QuantumGravity/BekensteinTest.lean:sgrA_mass, m87_mass | — | 3 |
| `HolographicPrincipleHolds.placeholder` | L4 |  | QuantumGravity/BoussoBoundTest.lean:cosmic_horizon_bousso_bound_log10; DigitalTest.lean:holometer_null_result (0 ± 1), hogan_holographic_noise_predi… | — | 2 |
| `EntanglementIsGeometryHolds.placeholder` | L4 |  | — | Rényi entanglement entropy measured in a Bose–Hubbard chain (many-body twins) | 3 |
| `PregeometryThesisHolds.placeholder` | L4 |  | — (Thesis-level opaque Props; no measurement bears (each unfolds into component theorems that) | — | 3 |
| `BitsToGeometryHolds.placeholder` | L4 |  | — (Thesis-level opaque Props; no measurement bears (each unfolds into component theorems that) | — | 3 |
| `GeometryToGravityHolds.placeholder` | L4 |  | CosmologyGravity/PrecisionGRTest.lean:ppn_gamma (1.000021 ± 0.000023), ppn_beta, hulse_taylor_rati… | — | 2 |
| `GravityToMatterHolds.placeholder` | L4 |  | — (Thesis-level opaque Props; no measurement bears (each unfolds into component theorems that) | — | 3 |
| `BootstrapHolds.placeholder` | L4 |  | — (Thesis-level opaque Props; no measurement bears (each unfolds into component theorems that) | — | 3 |
| `UniverseBitCountBoundHolds.placeholder` | L4 |  | QuantumGravity/BoussoBoundTest.lean:cosmic_horizon_bousso_bound_log10 (122.41 ± 0.1), universe_e… | Computational capacity of the universe: ≤10¹²⁰ ops on 10⁹⁰ bits | 2 |
| `riemann_hypothesis_axiom` | L4 |  | — (Pure number theory; no physical experiment bears on it. (Odlyzko’s numerical zero statisti) | — | 3 |
| `MontgomeryPairCorrelationHolds.placeholder` | L4 |  | — (Pure number theory; no physical experiment bears on it. (Odlyzko’s numerical zero statisti) | — | 3 |
| `ConnesTraceFormulaHolds.placeholder` | L4 |  | — (Pure number theory; no physical experiment bears on it. (Odlyzko’s numerical zero statisti) | — | 3 |
| `KillingFormNegativeDefinite.placeholder` | L5 |  | — (Pure Lie theory on a placeholder LieAlgebraOf (ℕ → ℝ wrapper); no measurement bears. Retir) | — | 3 |

### 1b. The nine degenerate axioms

| Axiom | RQ | Why no experiment can test it as typed |
|---|---|---|
| `compact_simple_classification` | RQ-1 | as typed the axiom is provable (the A₁ root system in ℝ¹ inhabits the exact type; META/s919-scope/axiom-sweep/lie-gut/ClassificationRecheck.lean) |
| `OSHamiltonian_axiom` | RQ-6 | as typed the axiom is provable (inhabited by id; META/s919-scope/axiom-sweep/qft-axioms/OSHamiltonianDegenerate.lean) |
| `mathlib_debt_limit_cluster_decomposition` | RQ-7 | as typed the axiom is provable (hdec’s constant sits outside ∀ f, so the family is constant from L = 1; META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean) |
| `mathlib_debt_limit_temperedness` | RQ-7 | as typed the axiom is provable (hdec’s constant sits outside ∀ f, so the family is constant from L = 1; META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean) |
| `inclSU5_Spin10` | RQ-2 | as typed the axiom is provable (the trivial hom 1 inhabits SU5 →* Spin10; META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean (inclSU5_trivial)) |
| `inclPS_Spin10` | RQ-2 | as typed the axiom is provable (the trivial hom 1 inhabits PatiSalamGroup →* Spin10; (inclPS_trivial)) |
| `transferMatrix_spectral_square_root_exists` | RQ-4 | as typed the axiom is provable (every ℂ-homogeneous self-map has a bare-function square root; META/s919-scope/axiom-sweep/lattice-transfer/TransferSqrtProvable.lean) |
| `typeCheck_sound` | RQ-3 | as typed the axiom is provable (the hypothesis is the constant .outOfFuel stub; META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean) |
| `wightman_forward_tube_analyticity_axiom` | RQ-5 | as typed the axiom is provable (a constant F proves it; META/s919-scope/axiom-sweep/qft-axioms/ForwardTubeDegenerate.lean) |

For each, the ledger records: as typed the statement carries no content an experiment could test; the named RQ restatement would make it testable; and (per AXIOM-LEDGER §4) an experiment would then cover, not retire, it.

### 1c. Axioms on which no experiment bears (recorded with `existing_coverage: []`)

`riemann_hypothesis_axiom`, `MontgomeryPairCorrelationHolds`, `ConnesTraceFormulaHolds` (number theory); the three `*_through_adapter` axioms, `typeCheck_sound`, the two `correspondence_falsifier_*` (metatheory / paper-§6 falsifiers); G₂/E₈/Spin10 type and instance axioms; Killing form; `su_n_simply_connected`; Gribov; the four LCQFT predicates; CPW encodings; the 15 `freeScalarField_*` clauses; and the thesis-level opaque Props (Hauptvermutung, Malament, Kleitman–Rothschild, CMS convergence, Regge–Wilson, the six spinfoam structure Props, HaPPY/Bond, LawWithoutLaw, Pregeometry bridges, WdW-vs-Stone, Wick, ItFromBit-continuous-symmetries). Each line gives the one-sentence reason.

## 2. Test-strength audit (D2)

Source: `.empirical-slack-report.json` classes NON_DISCRIMINATING (18), UNFALSIFIABLE_BY_WIDTH (2), SELF_BANDED_TAUTOLOGY (23). Each Lean site was opened at `file:line`. `scripts/check-bound-widening.py` applies: every proposal below tightens or keeps; none widens.

| Claim | Site | Class | Current band | Proposed tightest honest band | Deriving theorem | Pri |
|---|---|---|---|---|---|---|
| `GWSpeedTest` | CosmologyGravity/PrecisionGRTest.lean:295 | NON_DISCRI | `Set.Icc (999/1000) (1001/1000)` | Set.Icc (1 − 3/10¹⁵) (1 + 7/10¹⁶) — the PUBLISHED asymmetric constraint; requires the Measurement to be re-encoded (today value 1 ± 3×10⁻¹⁵ symmetric, | — | 2 |
| `mass_ratio_consistent` | FundamentalConstantsTest.lean:359 | NON_DISCRI | `Set.Icc 1836 1837` | [1836.152671, 1836.152676] — the ratio of the repo’s own PDG literals proton_mass_mev/electron_mass_mev (938.27208943/0.51099895069 = 1836.152673431)  | ParticleZooTest.proton_mass_mev, ParticleZooTest.electron_mass_mev (norm_num on the quotie | 1 |
| `ElectronGMinus2Test` | ParticlePhysics/ElectronGMinus2Test.lean:281 | NON_DISCRI | `Set.Icc (1159/1000000) (1160/1000000)` | [0.00115961743, 0.00115965743] — the in-house two-loop sum α/(2π) + c₂(α/π)² ± 2×10⁻⁸ (the residual bound already proved) | ElectronGMinus2Test.two_loop_qed_residual_derived (|a_e − two-loop| < 2×10⁻⁸) and two_loop | 1 |
| `electron_ae_long_chain_QED_with_tension_bundle` | ParticlePhysics/ElectronGMinus2Test.lean:329 | NON_DISCRI | `Set.Icc (1159/1000000) (1160/1000000)` | [0.00115961743, 0.00115965743] — the in-house two-loop sum α/(2π) + c₂(α/π)² ± 2×10⁻⁸ (the residual bound already proved) | ElectronGMinus2Test.two_loop_qed_residual_derived (|a_e − two-loop| < 2×10⁻⁸) and two_loop | 1 |
| `GlueballMassGapTest` | ParticlePhysics/GlueballTest.lean:361 | UNFALSIFIA | `Set.Ioi 0` | must stay an inequality: the Yang–Mills mass-gap statement predicts only Δ > 0; any numeric band would come from the same lattice source as the datum  | — | 2 |
| `MassGapScaleTest` | ParticlePhysics/QCDTest.lean:209 | UNFALSIFIA | `Set.Ioi 0` | must stay: the theory predicts only positivity; the proton mass is already window-tested in ParticleZooTest ([900, 980] MeV). Recommend documenting th | — | 2 |
| `HydrogenIonizationReducedMassTest` | ParticlePhysics/HydrogenSpectrumTest.lean:513 | NON_DISCRI | `Set.Icc (13597887/10^6) (13598702/10^6)` | Set.Icc ionization_reducedMass_codata_eV ionization_dirac_codata_eV ≈ [13.5982872643, 13.5984682961] eV — the reduced-mass rung and the Dirac α²/4 run | HydrogenSpectrumTest.hydrogen_ionization_dirac_sandwich (E_red < E_NIST < E_Dirac with bra | 1 |
| `Hydrogen1S2STest` | ParticlePhysics/SpectralTest.lean:463 | NON_DISCRI | `Set.Icc 2465000000000000 2468000000000000` | [2.465964e+15, 2.466112e+15] Hz — reduced-mass Rydberg prediction R∞·c·(3/4)·(1/(1+m_e/m_p)) = 2.466038e+15 Hz × (1 ± 3×10⁻⁵, the file’s bohrTolerance | SpectralTest.rydbergFrequency_matches_derived + HydrogenSpectrumTest.reducedMassFactor + H | 1 |
| `hydrogen_1s_2s_consistent_with_rydberg` | ParticlePhysics/SpectralTest.lean:336 | NON_DISCRI | `Set.Icc (2465000000000000 : ℝ) 2468000000000000` | [2.465964e+15, 2.466112e+15] Hz — reduced-mass Rydberg prediction R∞·c·(3/4)·(1/(1+m_e/m_p)) = 2.466038e+15 Hz × (1 ± 3×10⁻⁵, the file’s bohrTolerance | SpectralTest.rydbergFrequency_matches_derived + HydrogenSpectrumTest.reducedMassFactor + H | 1 |
| `hydrogen_1s_2s_consistent_below_2470THz` | ParticlePhysics/SpectralTest.lean:410 | NON_DISCRI | `Set.Icc (0 : ℝ) 2470000000000000` | [2.465964e+15, 2.466112e+15] Hz — reduced-mass Rydberg prediction R∞·c·(3/4)·(1/(1+m_e/m_p)) = 2.466038e+15 Hz × (1 ± 3×10⁻⁵, the file’s bohrTolerance | SpectralTest.rydbergFrequency_matches_derived + HydrogenSpectrumTest.reducedMassFactor + H | 1 |
| `ElectronMassTest` | ParticleZooTest.lean:731 | NON_DISCRI | `Set.Icc (1/10) 1` | must stay wide (or be retired): no in-house theory predicts lepton or nucleon masses, so the only tightening is a self-band or a cross-epoch band (COD | — | 2 |
| `MuonMassTest` | ParticleZooTest.lean:747 | NON_DISCRI | `Set.Icc 100 120` | must stay wide (or be retired): no in-house theory predicts lepton or nucleon masses, so the only tightening is a self-band or a cross-epoch band (COD | — | 2 |
| `ProtonMassTest` | ParticleZooTest.lean:779 | NON_DISCRI | `Set.Icc 900 980` | must stay wide (or be retired): no in-house theory predicts lepton or nucleon masses, so the only tightening is a self-band or a cross-epoch band (COD | — | 2 |
| `NeutronMassTest` | ParticleZooTest.lean:795 | NON_DISCRI | `Set.Icc 900 980` | must stay wide (or be retired): no in-house theory predicts lepton or nucleon masses, so the only tightening is a self-band or a cross-epoch band (COD | — | 2 |
| `Biosphere_Below_Sun_Compute_Ceiling` | SolarComputeTest.lean:282 | NON_DISCRI | `Set.Icc 0 (69·10⁴⁴)` | must stay: the theory is an INEQUALITY (Landauer ceiling), and the 20-decade margin is the physical content, not slack. The upper edge is already the  | SolarComputeTest.sun_ceiling_reconstructs_luminosity (L☉, T_eff, k_B, ln 2 brackets) | 2 |
| `biosphere_consistent_below_sun_ceiling` | SolarComputeTest.lean:289 | NON_DISCRI | `Set.Icc 0 (69·10⁴⁴)` | must stay: the theory is an INEQUALITY (Landauer ceiling), and the 20-decade margin is the physical content, not slack. The upper edge is already the  | SolarComputeTest.sun_ceiling_reconstructs_luminosity (L☉, T_eff, k_B, ln 2 brackets) | 2 |
| `Apple_M4_Max_BelowLloydCeiling` | UltimateLaptopTest.lean:284 | NON_DISCRI | `Set.Icc 0 (55·10⁴⁹)` | Set.Icc 0 (54259·10⁴⁶) — the derived ceiling 4c²/h = 5.4256e+50 ops/s bracketed by the file’s own [54257, 54259]×10⁴⁶ band; upper edge tightens from 5 | UltimateLaptopTest.lloydCeilingDerived + lloyd_falsifier_outer_bounds_both (derived < 55×1 | 1 |
| `Commodity_2003_BelowLloydCeiling` | UltimateLaptopTest.lean:545 | NON_DISCRI | `Set.Icc 0 (55·10⁴⁹)` | Set.Icc 0 (54259·10⁴⁶) — the derived ceiling 4c²/h = 5.4256e+50 ops/s bracketed by the file’s own [54257, 54259]×10⁴⁶ band; upper edge tightens from 5 | UltimateLaptopTest.lloydCeilingDerived + lloyd_falsifier_outer_bounds_both (derived < 55×1 | 1 |
| `apple_m4_max_consistent_with_lloyd_ceiling` | UltimateLaptopTest.lean:292 | NON_DISCRI | `Set.Icc 0 (55·10⁴⁹)` | Set.Icc 0 (54259·10⁴⁶) — the derived ceiling 4c²/h = 5.4256e+50 ops/s bracketed by the file’s own [54257, 54259]×10⁴⁶ band; upper edge tightens from 5 | UltimateLaptopTest.lloydCeilingDerived + lloyd_falsifier_outer_bounds_both (derived < 55×1 | 1 |
| `commodity_2003_consistent_with_lloyd_ceiling` | UltimateLaptopTest.lean:553 | NON_DISCRI | `Set.Icc 0 (55·10⁴⁹)` | Set.Icc 0 (54259·10⁴⁶) — the derived ceiling 4c²/h = 5.4256e+50 ops/s bracketed by the file’s own [54257, 54259]×10⁴⁶ band; upper edge tightens from 5 | UltimateLaptopTest.lloydCeilingDerived + lloyd_falsifier_outer_bounds_both (derived < 55×1 | 1 |
| `Laughlin1983FQHETest` | CondensedMatter/FQHEFractionalChargeTest.lean:343 | SELF_BANDE | `Set.Icc (332/1000) (334/1000)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | FQHEFractionalChargeTest.laughlin_fraction_matches_derived (value = ⌊1000/3⌋/1000) | 2 |
| `JosephsonCgpmTest` | CondensedMatter/JosephsonTest.lean:570 | SELF_BANDE | `Set.Icc (4835977/10) (4835981/10)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | JosephsonTest.josephson_constant_matches_derived (2e/h ∈ band) | 2 |
| `JosephsonSi2019Test` | CondensedMatter/JosephsonTest.lean:616 | SELF_BANDE | `Set.Icc (483597847/1000) (483597849/1000)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | JosephsonTest.josephson_si_literal_encloses_derived | 2 |
| `FluxQuantumDeaverFairbankTest` | CondensedMatter/JosephsonTest.lean:629 | SELF_BANDE | `Set.Icc (204/100) (210/100)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | JosephsonTest.flux_quantum_matches_derived (h/2e ∈ [2.06, 2.08] ⊂ [2.04, 2.10]) | 2 |
| `ShapiroStep10GHzTest` | CondensedMatter/JosephsonTest.lean:642 | SELF_BANDE | `Set.Icc (202/10) (212/10)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | JosephsonTest.shapiro_step_matches_derived | 2 |
| `HolographicNoiseTest` | DigitalTest.lean:214 | SELF_BANDE | `Set.Icc (-1) 1` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `HeisenbergSQLRatioN4Test` | HeisenbergMetrologyTest.lean:417 | SELF_BANDE | `Set.Icc (4999/10000) (5001/10000)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | HeisenbergMetrologyTest.heisenberg_to_sql_ratio_n4_matches_derived | 2 |
| `HeisenbergSQLRatioN3Test` | HeisenbergMetrologyTest.lean:423 | SELF_BANDE | `Set.Icc (5773/10000) (5775/10000)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | HeisenbergMetrologyTest.heisenberg_to_sql_ratio_n3_matches_derived | 2 |
| `SzilardCeilingTest` | InformationEngineTest.lean:347 | SELF_BANDE | `Set.Icc (692/1000) (694/1000)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | InformationEngineTest.szilard_ceiling_matches_derived (Real.log 2 ∈ band) | 2 |
| `PageWoottersQMCeilingTest` | PageWoottersTimeEmergenceTest.lean:326 | SELF_BANDE | `Set.Icc 1 1` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `«anonymous-instance-5»` | QuantumGravity/BoussoBoundTest.lean:426 | SELF_BANDE | `Set.Icc 1 1` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `LQCBounceIdentityTest` | QuantumGravity/LoopQuantumCosmologyBounceTest.lean:266 | SELF_BANDE | `Set.Icc 1 1` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `MMDimInferredTest` | QuantumGravity/MyrheimMeyerTest.lean:309 | SELF_BANDE | `Set.Icc (7/2) (9/2)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `LQGMinSpinTest` | QuantumGravity/SpinNetworkTest.lean:299 | SELF_BANDE | `Set.Icc 1 1` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `HBTThermalTest` | QuantumInfo/HBTCoherenceTest.lean:323 | SELF_BANDE | `Set.Icc 2 2` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `HBTCoherentTest` | QuantumInfo/HBTCoherenceTest.lean:328 | SELF_BANDE | `Set.Icc 1 1` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `HOMDipTest` | QuantumInfo/HOMDipTest.lean:307 | SELF_BANDE | `Set.Icc (78/100) (88/100)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | HOMDipTest.hom_classical_ceiling_matches_derived (classical ceiling 1/2) + hom_1987_centra | 2 |
| `HOMDipModernTest` | QuantumInfo/HOMDipTest.lean:325 | SELF_BANDE | `Set.Icc (98/100) (100/100)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | HOMDipTest.hom_bosonic_ideal_matches_derived (V = 1 ideal) | 2 |
| `GroverThreeQubitTest` | QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:350 | SELF_BANDE | `Set.Icc 2 2` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | — | 2 |
| `SDCLinearOpticsBoundTest` | QuantumInfo/SuperDenseCodingTest.lean:316 | SELF_BANDE | `Set.Icc (1584/1000) (1586/1000)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | SuperDenseCodingTest.sdc_linear_optics_bound_matches_derived (log₂3 ∈ band) | 2 |
| `SDCQuantumMaxTest` | QuantumInfo/SuperDenseCodingTest.lean:321 | SELF_BANDE | `Set.Icc 2 2` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | SuperDenseCodingTest.sdc_quantum_max_matches_derived | 2 |
| `Lloyd_Ceiling_PrintedBand` | UltimateLaptopTest.lean:572 | SELF_BANDE | `Set.Icc (54257·10⁴⁶) (54259·10⁴⁶)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | UltimateLaptopTest.lloyd_literal_matches_derived_4digit | 2 |
| `lloyd_printed_value_consistent_with_own_band` | UltimateLaptopTest.lean:581 | SELF_BANDE | `Set.Icc (54257·10⁴⁶) (54259·10⁴⁶)` | no tighter honest band exists: the band already equals the datum interval; see caveat for the recommended action | UltimateLaptopTest.lloyd_literal_matches_derived_4digit | 2 |

### 2a. The five `pass: false` rows

| Row | Proved negation | Genuine refutation? |
|---|---|---|
| `co_vibrational_spacing_ratio` (COVibrationTest.lean:191) | `co_spacing_ratio_not_consistent_with_harmonic : ¬ consistentWith (Set.Icc 0.999 1.001)` | yes — plus equal_spacing_theory_falsified (modus tollens, line 245), co_anharmonic_deficit_bracket (1.23 % < deficit < 1.25 %) and co_spacing_ratio_within_anharmonic_ |
| `bbn_lithium7_observed` (CosmologyGravity/BBNDeuteriumTest.lean:433) | `bbn_lithium7_not_consistent_with_sbbn_band : ¬ consistentWith (Set.Icc 5.37 5.87)` | yes — plus bbn_lithium7_disjoint and bbn_lithium7_band_is_predicted_1sigma (band = Pitrou 2018 prediction’s 1σ edges). Genuine refutation of SBBN’s ⁷Li prediction by  |
| `hogan_holographic_noise_prediction` (DigitalTest.lean:337) | `hogan_prediction_not_consistent_with_null_band : ¬ consistentWith (Set.Icc (-1) 1)` | yes — plus hogan_holographic_noise_model_excluded (disjointFrom, line 319) and hogan_exclusion_exceeds_3sigma (line 328). Genuine refutation of Hogan’s model by the H |
| `z_mass_mutant` (MutationTest.lean:171) | `z_mass_mutant_rejected : ¬ consistentWith (Set.Icc 88 95)` | yes — A control: the deliberately wrong Z mass (100 GeV) is kernel-rejected. Genuine negation; the YAML pass:false is backed. |
| `alpha_inverse_mutant` (MutationTest.lean:198) | `alpha_mutant_rejected : ¬ consistentWith (CODATA 2022 1σ band)` | yes — A control: the transposed-digit α⁻¹ is kernel-rejected by the TIGHT band only; alpha_transposed_passes_canonical_band (line 223) honestly records that it PASSES |

### 2b. Derivable tightenings (priority 1), in order of value

1. `ElectronGMinus2Test` / `electron_ae_long_chain_QED_with_tension_bundle` — band from `two_loop_qed_residual_derived` (±2×10⁻⁸ around the two-loop sum): 25× tighter, derived.
2. `Hydrogen1S2STest`, `hydrogen_1s_2s_consistent_with_rydberg`, `hydrogen_1s_2s_consistent_below_2470THz` — reduced-mass Rydberg × (1 ± 3×10⁻⁵) from `rydbergFrequency_matches_derived` + `reducedMassFactor`: 20× tighter.
3. `HydrogenIonizationReducedMassTest` — `[E_red, E_Dirac]` from `hydrogen_ionization_dirac_sandwich`: 4.5× tighter.
4. `mass_ratio_consistent` — ratio of the repo's PDG mass literals ± 3σ: 4 decades tighter (cross-source lock, not a prediction).
5. The four Lloyd-ceiling rows — upper edge from `lloydCeilingDerived`: edge becomes a theorem (margin unchanged; inequality test).

## 3. Coverage gaps by module (D3)

Direct-import set: `grep -rhoE "^import PhysProof\.[A-Za-z.]+" PhysProof/Validation | sort -u` gives 118 imported modules; of the 239 modules under `Physics/`, `Foundations/`, `Targets/` only 35 are imported directly by a Validation file, **204 are not**, and 40 of those 204 are reached transitively. Benchmark domains (`stats.domains`): particle_physics 78, other 74, information_theory 44, cosmology_gravity 40, quantum_gravity 34, quantum_info 31, condensed_matter 28. The "other" bucket (74, the second largest) is where the self-measurement and computation rows live.

### 3a. Highest-fan-in uncovered modules (fan-in from `.module-import-graph.json`)

| # | Module | fan-in | transitively reached | Proposal | Pri |
|---|---|---|---|---|---|
| 1 | `Foundations.Awareness.Core` | 23 | yes | Validation/AwarenessTest.lean: awareness_A1_witness_length … awareness_A4 rows (self-measurements) [import-wir | 2 |
| 2 | `Physics.QFT.Axioms.WightmanAxioms` | 9 | no | Validation/ParticlePhysics/CPTTest.lean: kaon_cpt_mass_deviation_1999 (−3 ± 4 ×10⁻¹⁸), base_qm_ratio_deviation | 1 |
| 3 | `Foundations.ItFromBit.GapDetector` | 8 | yes | (no benchmark row references the BF gap detector; DigitalTest carries Planck length / Holometer only) [transit | 3 |
| 4 | `Foundations.ItFromBit.ItFromBit` | 8 | yes | (as GapDetector) [transitively reached] | 3 |
| 5 | `Physics.QFT.Axioms.OsterwalderSchrader` | 7 | no | Ab initio light-hadron masses from lattice QCD (BMW 2008) vs PDG | 3 |
| 6 | `Physics.QFT.Constructive.LatticeGaugeTheory` | 7 | yes | Validation/ParticlePhysics/GlueballTest.lean: string_tension (0.44 ± 0.01 GeV, Bali 2000 lattice) [NOT import- | 2 |
| 7 | `Foundations.Pregeometry.CausalSet` | 7 | yes | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fermi-LAT GRB 090510 | 2 |
| 8 | `Foundations.InformationTheory.ShannonEntropy` | 7 | no | Validation/InformationTheoryBenchmarksTest.lean: holevo_qubit_bound (1.00 ± 0.02 bit, band [0, 1.02]), shannon | 1 |
| 9 | `Foundations.InformationTheory.CrossEntropyKL` | 7 | no | Crooks fluctuation theorem verified on RNA hairpins (optical tweezers) | 3 |
| 10 | `Physics.GUT.StandardModelGroup` | 6 | yes | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| 11 | `Foundations.ItFromBit.Brainfuck` | 6 | yes | (no benchmark row) [transitively reached] | 3 |
| 12 | `Targets.DigitalPhysicsBootstrap` | 6 | yes | Computational capacity of the universe: ≤10¹²⁰ ops on 10⁹⁰ bits | 2 |
| 13 | `Physics.QFT.Axioms.Reconstruction` | 5 | no | Ab initio light-hadron masses from lattice QCD (BMW 2008) vs PDG | 3 |
| 14 | `Physics.GUT.GeorgiGlashow` | 5 | yes | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | 2 |
| 15 | `Foundations.Convention` | 5 | no | Validation/FundamentalConstantsTest.lean: SI-exact constants (h, e, c, k_B) [NOT import-wired] | 3 |
| 16 | `Foundations.QuantumDarwinism.DensityOperator` | 5 | yes | Rényi entanglement entropy measured in a Bose–Hubbard chain (many-body twins) | 3 |
| 17 | `Targets.YangMillsMassGap` | 5 | no | SU(3) pure-gauge glueball spectrum, anisotropic lattice (Morningstar–Peardon 1999) | 2 |

### 3b. Next 28 uncovered modules by fan-in (no proposal authored; for the Lean wave's triage)

| Module | fan-in | reached |
|---|---|---|
| `Physics.Classical.YangMillsClassical` | 4 | no |
| `Physics.QFT.Constructive.ContinuumLimit` | 4 | yes |
| `Physics.QFT.Constructive.TransferMatrix` | 4 | yes |
| `Physics.QFT.FreeField.ScalarField` | 4 | no |
| `Foundations.ItFromBit.Interpreter` | 4 | yes |
| `Foundations.AlgorithmicInfo.KolmogorovComplexity` | 4 | yes |
| `Foundations.ConstructorTheory.Task` | 4 | no |
| `Foundations.Awareness.RichWitness` | 4 | yes |
| `Foundations.InformationTheory.BayesMixture` | 4 | no |
| `Targets.ItFromBitBridge` | 4 | no |
| `Targets.NeuralVerification` | 4 | no |
| `Physics.QFT.Constructive.WilsonGibbsMeasure` | 3 | no |
| `Foundations.PhysicalConstants` | 3 | yes |
| `Foundations.ItFromBit.TuringComplete` | 3 | yes |
| `Foundations.ItFromBit.GapCorrectnessComputation` | 3 | yes |
| `Foundations.QuantumDarwinism.Redundancy` | 3 | yes |
| `Foundations.QuantumDarwinism.Einselection` | 3 | yes |
| `Foundations.ComputableAnalysis.FiniteDimSpectral` | 3 | no |
| `Foundations.Pregeometry.ReggeCalculus` | 3 | no |
| `Foundations.Awareness.Separation` | 3 | no |
| `Foundations.Interpretability.VerificationAsymmetry` | 3 | no |
| `Physics.Classical.Lagrangian` | 2 | no |
| `Physics.CondensedMatter.CrystalLattice` | 2 | no |
| `Physics.QFT.Axioms.LCQFT` | 2 | no |
| `Physics.QFT.Constructive.PlaquetteExpectation` | 2 | no |
| `Physics.QFT.Constructive.RectangleExpectation` | 2 | no |
| `Physics.QFT.FreeField.FockSpace` | 2 | no |
| `Physics.Quantum.TsirelsonBound` | 2 | yes |

## 4. Citations

### 4a. Resolved (Crossref `api.crossref.org/works/<doi>` or arXiv abstract page), with what could be transcribed

| Key | Reference | DOI | Numbers read from the abstract |
|---|---|---|---|
| QCD colour factors C_A, C_F from LEP 4-jet events (OPAL 2001) | OPAL Collaboration, Eur. Phys. J. C 20, 601 (2001) | `10.1007/s100520100699` | value 3.02 ± 0.55 dimensionless (C_A; C_F = 1.34 ± 0.13 ± 0.22) |
| Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fermi-LAT GR | Vasileiou et al., Phys. Rev. D 87, 122001 (2013) | `10.1103/PhysRevD.87.122001` | value 7.6 E_Planck (95% CL lower limit, linear subluminal dispersion;  |
| Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamiokande I–IV | Takenaka et al. (Super-Kamiokande), Phys. Rev. D 102, 112011 (2020) | `10.1103/PhysRevD.102.112011` | value 2.4e+34 years (90% CL lower limit; p→μ⁺π⁰: > 1.6×10³⁴ yr) |
| Neutrality of matter: |q_p + q_e| ≲ 1×10⁻²¹ e (acoustic resonator, SF₆ | Bressi et al., Phys. Rev. A 83, 052101 (2011) | `10.1103/PhysRevA.83.052101` | value 1e-21 e (upper limit on the electron–proton charge difference; sam |
| Computational capacity of the universe: ≤10¹²⁰ ops on 10⁹⁰ bits | Lloyd, Phys. Rev. Lett. 88, 237901 (2002) | `10.1103/PhysRevLett.88.237901` | value 1e+120 elementary operations (order of magnitude; bits = 10⁹⁰) |
| Planck 2018 scalar spectral index n_s = 0.965 ± 0.004 | Planck Collaboration, A&A 641, A6 (2020) | `10.1051/0004-6361/201833910` | value 0.965 ± 0.004 dimensionless (68% CL; also Ω_m = 0.315 ± 0.007, H₀ = 67.4 ± |
| Rényi entanglement entropy measured in a Bose–Hubbard chain (many-body | Islam et al., Nature 528, 77 (2015) | `10.1038/nature15750` | none in abstract — abstract carries no numbers; value not transcribed |
| Quantum Darwinism in an NV centre with its nuclear-spin environment | Unden et al., Phys. Rev. Lett. 123, 140402 (2019) | `10.1103/PhysRevLett.123.140402` | none in abstract — abstract carries no numbers; value not transcribed |
| Ab initio light-hadron masses from lattice QCD (BMW 2008) vs PDG | Dürr et al., Science 322, 1224 (2008) | `10.1126/science.1163233` | none in abstract — abstract: "results completely agree with experimental observations"; numbers are |
| First weak-lensing test of Verlinde's emergent gravity (KiDS × GAMA, 3 | Brouwer et al., MNRAS 466, 2547 (2017) | `10.1093/mnras/stw3192` | none in abstract — abstract carries no numeric agreement statistic; value not transcribed |
| SU(3) pure-gauge glueball spectrum, anisotropic lattice (Morningstar–P | Morningstar & Peardon, Phys. Rev. D 60, 034509 (1999) | `10.1103/PhysRevD.60.034509` | none in abstract — abstract carries no number; value not transcribed |
| Crooks fluctuation theorem verified on RNA hairpins (optical tweezers) | Collin et al., Nature 437, 231 (2005) | `10.1038/nature04061` | none in abstract — Crossref metadata only; nature.com abstract behind a login redirect; value not t |

### 4b. Could not be fully verified

- Collin et al. 2005 (Crooks, `10.1038/nature04061`): Crossref resolved the title; nature.com abstract is behind a login redirect, so no number was transcribed (lead only).
- PDG 2024 f0(1710) listing (`pdg.lbl.gov/2024/listings/rpp2024-list-f0-1710.pdf`): the PDF could not be read by the fetcher; the glueball-candidate mass is therefore NOT recorded. Chen 2006 (already in the repo) stays the only 0⁺⁺ datum.
- Morningstar–Peardon 1999, Chen 2006, Dürr 2008 (BMW), Unden 2019, Brouwer 2017, Islam 2015: DOIs resolved and titles seen, but the quantitative results are in tables/figures, not in the abstracts; recorded with `value: null`, `evidence: source-inspected`, priority 3 (leads). Abdo 2009 (Nature 462, 331) resolved but its abstract gives no numeric M_QG limit; Vasileiou 2013 (E_QG,1 > 7.6 E_Pl) is used instead.
- The OPAL colour-factor uncertainty is recorded as the quadrature 0.55 of the printed 0.25 (stat.) and 0.49 (syst.); both components are quoted verbatim in `source_table`.

## 5. Top-10 proposals (ranked by the priority rule; one sentence each on derivability)

1. **CPTTest → CPTTheorem wiring** (D3, pri 1): the in-house CPT theorem makes the zero point of every CPT-odd deviation a theorem; the kaon/BASE/ALPHA rows already exist.
2. **HolevoQubitTest → ShannonEntropy wiring** (D3, pri 1): `Hb_le_logb_card` at |α| = 2 derives the 1-bit ceiling; the row exists.
3. **Two-loop g-2 band** (D2, pri 1): `two_loop_qed_residual_derived` already bounds the residual; only the band literal changes.
4. **Reduced-mass 1S–2S band** (D2, pri 1): all three inputs are rational in-repo literals.
5. **Dirac-sandwich ionization band** (D2, pri 1): the sandwich theorem is the band.
6. **PDG-literal mass ratio band** (D2, pri 1): a `norm_num` quotient of two existing literals.
7. **OPAL colour factors C_A = 3.02 ± 0.25 ± 0.49 → `compact_simple_classification` / SU(3)** (D1, pri 2): the first experiment that discriminates the gauge *group* rather than a coupling; the Casimir is not yet an in-house theorem, so the window is asserted.
8. **Super-K proton lifetime > 2.4×10³⁴ yr → the Spin(10)/SU(5) axiom cluster** (D1, pri 2): a one-sided limit that genuinely falsifies the in-repo Georgi–Glashow model (τ ≲ 10³¹ yr) while covering the Spin(10) hypothesis; no in-house lifetime formula, so asserted.
9. **Vasileiou 2013 E_QG,1 > 7.6 E_Pl → causal-set / dimensional-reduction axioms** (D1, pri 2): first linear-LIV limit with a resolved primary DOI; one-sided (`Set.Ici`).
10. **Bressi 2011 |q_p + q_e| ≲ 10⁻²¹ e → Spin10 spinor anomaly freedom** (D1, pri 2): anomaly cancellation ⇒ charge quantization is the physical content; the inference is not formalized in-house.

## 6. Things that look wrong

1. **Matrix coverage is entirely phantom** (§0.1): 50/50 "covered" axioms have no import path from any experiment that lists them. `stats.coverage_pct = 37.6` and the dashboard figure derived from it measure DAG topology, not dependence.
2. **`gw_speed_ratio` symmetrised a published asymmetric bound**: Abbott et al. 2017 state −3×10⁻¹⁵ ≤ Δv/c ≤ +7×10⁻¹⁶; the repo stores 1 ± 3×10⁻¹⁵, so the Measurement's upper edge is 4.3× looser than the paper's. Not a containment failure, but the row misreports the datum.
3. **`awareness_A1_witness_length` = 0 characters against [0, 1000]** with the docstring "any non-negative length suffices": a self-test that cannot fail, classed UNDEFINED_ZERO_WIDTH by the slack detector rather than flagged as vacuous.
4. **Two Myrheim–Meyer estimators share a name family with different d = 4 values** (1/20 ordering fraction in `Sprinkling.lean` vs 1/60 chain abundance in `MyrheimMeyerTest.lean`); the Sprinkling docstring already admits no lock is possible against the opaque Prop. The Validation row is pinned to the chain-abundance one.
5. **`eqg_lower_bound_linear` stores a 95 % CL limit as a value with uncertainty 0** (12 ± 0 ×10¹⁸ GeV, band [1, 1000]); a limit encoded as a datum. Same pattern in the proposals here is avoided by stating `Set.Ici` bands.
6. **The electron g-2 band [0.001159, 0.001160] is tighter than the one-loop theory the file originally derived** (α/2π = 0.0011614 overshoots it; the file's pass-22 lock records this); the band was never derivable from one loop — it becomes derivable only now, from the two-loop lock.
7. **`MassGapScaleTest` (proton mass > 0) and `GlueballMassGapTest` (Set.Ioi 0)** carry no empirical content: no datum could fail them. The glueball row is a lattice computation stored as a Measurement.
8. **23 SELF_BANDED rows are theory constants recorded as Measurements** (ln 2, 1/√3, log₂3, exact 1s and 2s); the honest fix is retirement as Measurements with enclosure certificates (AXIOM-LEDGER §4 shape 1), not a band change.
9. **`JosephsonSi2019Test` duplicates `JosephsonKJTest`** (CondensedMatterBenchmarksTest, 10× tighter, derived); the duplicate inflates the benchmark count by one tautology.
10. **DISCRIMINATING claims I doubt**: the detector's class is per-site margin, so a `HOMDipTest`-style negation site (`¬consistentWith [0, 1/2]`) counts as NEGATED_CLAIM while its positive twin is SELF_BANDED — the physics is in the negation, the tautology is what gets counted as a benchmark. Conversely the Lloyd/Sun ceilings are classed NON_DISCRIMINATING although a 20–40-decade margin *is* the prediction; the margin rule is the wrong instrument for one-sided ceilings.
