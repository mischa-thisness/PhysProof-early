# SYNTHESIS — experiments ↔ proofs (session 921, Claude Fable)

Merged from the per-domain ledgers in this directory; regenerate with `python3 META/experimental-validation-2026-10-07/synthesize.py`. Every row below is an agent's claim with its own evidence grade; the coordinator did not re-verify citations beyond the agents' recorded resolutions.

## Totals

- findings: 472 (existing: 323, proposed: 135, derivable: 14)
- evidence: source-inspected: 254, value-verified: 147, unverified: 71
- priority: P1: 64, P2: 140, P3: 268
- domains: axiom_coverage: 188, condensed_thermo_compute: 54, gravity_cosmology: 80, particle_qft: 37, quantum_info: 54, spectral_atomic: 59

## Priority-1 queue (new nodes with a derivable bound; citations resolved)

| # | domain | experiment | value ± σ | unit | DOI | bound from | repo decl |
|---|---|---|---|---|---|---|---|
| 1 | condensed_thermo_compute | Landauer erasure in nanomagnetic memory bits (Hong, Lambson, Dhuey, Bo | 1.45 ± 0.35 | k_B T at T = 300 K (five-trial average; = (6.09 ± 1.43) zJ) | 10.1126/sciadv.1501492 | PhysProof.landauer_unit_matches_derived; PhysProof.landauerC | PhysProof.landauer_unit_matches_derived |
| 2 | condensed_thermo_compute | Landauer erasure, feedback trap — CORRECTED value (Jun, Gavrilov, Bech | 1.024 ± 0.043 | kT ln 2 (= 0.71 ± 0.03 kT, Table I asymptotic full-erasure work) | 10.1103/PhysRevLett.113.190601 | PhysProof.landauer_unit_matches_derived | PhysProof.landauer_unit_matches_derived |
| 3 | condensed_thermo_compute | Quantum Landauer erasure with Fe8 molecular nanomagnets (Gaudenzi, Bur | 1.236 ± 0.347 | kT ln 2 at T = 1 K (W = (1.1828 ± 0.3322)·10⁻¹⁶ erg/molecule vs k_B T ln 2 = 0.9570·10⁻¹⁶ erg/bit) | 10.1038/s41567-018-0070-7 | PhysProof.landauer_unit_matches_derived | PhysProof.landauer_unit_matches_derived |
| 4 | condensed_thermo_compute | Information heat engine — CORRECTED quantity (Toyabe et al. 2010) | 0.062 ± None | k_B T per cycle (⟨ΔF − W⟩ at feedback delay ε = 1.1 ms); mutual information I = 0.22 nats; efficiency 28 % | 10.1038/nphys1821 | Real.log two-bounds only (ln 2 enclosure); the inequality is | PhysProof.szilard_ceiling_matches_derived |
| 5 | condensed_thermo_compute | Single-electron Maxwell demon with mutual information — headline value | 0.7 ± None | kT ln 2 (−⟨W⟩/k_BT ln 2 at the lowest measurement error ε = 0.02; ≈ 0.485 kT) | 10.1103/PhysRevLett.113.030601 | Real.log_two bounds (ln 2 enclosure) | PhysProof.szilard_ceiling_matches_derived |
| 6 | condensed_thermo_compute | Tunneling gaps of Nb, Ta, Sn, Pb — the correct citation for bcs_gap_ra | None ± None | 2Δ/k_B T_c per material | 10.1103/PhysRev.128.591 | PhysProof.bcsGapRatio_mem_band | PhysProof.bcsGapRatio_mem_band |
| 7 | gravity_cosmology | LHAASO GRB 221009A Lorentz-invariance-violation limits (2024) | 10 ± None | E_Pl (95% CL lower limit on E_QG,1; quadratic: E_QG,2 > 6e-8 E_Pl) | 10.1103/PhysRevLett.133.071501 | PhysProof.livDispersion_deviation (1 - v/c = E/E_QG exactly) | PhysProof.liv_deviation_at_grb_bound_exact |
| 8 | gravity_cosmology | EHT M87* 2018 campaign ring diameter (EHT 2024) | 43.3 ± 3.1 | uas (published asymmetric 43.3 +1.5/-3.1; symmetric superset 3.1) | 10.1051/0004-6361/202347932 | PhysProof.kerr_shadow_coefficient_in_sqrt27_band (sqrt 27 br | PhysProof.m87_ring_bands_backed_by_kerr_thetag |
| 9 | gravity_cosmology | Graviton mass 90% bound, GWTC-3 tests of GR (current arXiv abstract /  | 2.42 ± None | 1e-23 eV/c^2 (90% credibility upper bound) | 2112.06861 | PhysProof.gravitonDispersion_massless (GR point only); the u | PhysProof.graviton_massless_consistent_with_bound |
| 10 | gravity_cosmology | GW250114 component masses (LVK 2025, abstract) | 33.6 ± 1.2 | M_sun (m1, +1.2/-0.8); m2 = 32.2 +0.8/-1.3 M_sun; chi_{1,2} <= 0.26 (90%) | 10.1103/kw5g-d732 | PhysProof.schwarzschildHorizonArea (A = 4 pi (2M)^2) applied | PhysProof.gw250114InitialAreaTest_consistent |
| 11 | particle_qft | CKM first-row unitarity from DIRECT determinations (PDG 2024): \|V_ud\ | 0.9984 ± 0.0007 | dimensionless | 10.1103/PhysRevD.110.030001 | PhysProof.unitary_row1_normsq_sum (genuine) | PhysProof.unitary_row1_normsq_sum |
| 12 | particle_qft | Free-neutron charge (PDG 2024 average): q_n = (-0.2 +- 0.8) x 10^-21 e | -2e-22 ± 8e-22 | e | 10.1103/PhysRevD.37.3107 | PhysProof.electricCharge/hypercharge (exact rational 0 by no | PhysProof.electricCharge / PhysProof.hypercharge / gravitati |
| 13 | particle_qft | Neutrality of matter (SF6 acoustic resonator, Bressi et al. 2011): ele | -1e-22 ± 1.1e-21 | e | 10.1103/PhysRevA.83.052101 | PhysProof.electricCharge/hypercharge (norm_num: 2*electricCh | PhysProof.electricCharge / PhysProof.hypercharge |
| 14 | particle_qft | N_nu with corrected LEP luminosity: 2.9963 +- 0.0074 (Janot & Jadach 2 | 2.9963 ± 0.0074 | dimensionless | 10.1016/j.physletb.2020.135319 | lepNeutrinoCountDischarge / uniquelyThreeLightSpecies (exist | PhysProof.uniquelyThreeLightSpecies / lepNeutrinoCountDischa |
| 15 | quantum_info | Event-ready loophole-free Bell test, entangled atoms 398 m (Rosenfeld  | 2.221 ± 0.033 | dimensionless (CHSH S) | 10.1103/PhysRevLett.119.010402 | PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirels | PhysProof.chsh_inequality |
| 16 | quantum_info | Three-photon GHZ Mermin violation under strict locality (Erven 2014) | 2.77 ± 0.08 | dimensionless (Mermin parameter M) | 10.1038/nphoton.2014.50 | PhysProof.Quantum.MerminGHZ.mermin_lhv_le_two (lower edge) + | PhysProof.Quantum.MerminGHZ.mermin_lhv_le_two |
| 17 | quantum_info | Superdense coding over optical fiber with complete Bell-state measurem | 1.665 ± 0.018 | bits per transmitted qubit (channel capacity) | 10.1103/PhysRevLett.118.050501 | upper edge: PhysProof.Validation.log2_four_eq_two + PhysProo | PhysProof.Validation.sdc_quantum_max_matches_derived |
| 18 | quantum_info | CHSH under strict Einstein locality, 400 m, fast random switching (Wei | 2.73 ± 0.02 | dimensionless (CHSH S) | 10.1103/PhysRevLett.81.5039 | PhysProof.chsh_inequality + PhysProof.Tsirelson.chsh_tsirels | PhysProof.chsh_inequality |
| 19 | quantum_info | Device-independent QKD link characterisation, two trapped-ion nodes (N | 2.677 ± 0.006 | dimensionless (CHSH S) | 10.1038/s41586-022-04941-5 | PhysProof.chsh_inequality + PhysProof.Tsirelson.chsh_tsirels | PhysProof.chsh_inequality |
| 20 | quantum_info | Loophole-free CHSH, NV spins, second run (Hensen 2016) | 2.35 ± 0.18 | dimensionless (CHSH S) | 10.1038/srep30289 | PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirels | PhysProof.chsh_inequality |
| 21 | quantum_info | DIQKD CHSH, heralded Rb-atom entanglement over 400 m (Zhang 2022) | 2.578 ± 0.075 | dimensionless (CHSH S) | 10.1038/s41586-022-04891-y | PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirels | PhysProof.chsh_inequality |
| 22 | quantum_info | BIG Bell Test, human-chosen settings, superconducting qubits at ETH (B | 2.3066 ± 0.0012 | dimensionless (CHSH S) | 10.1038/s41586-018-0085-3 | PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirels | PhysProof.chsh_inequality |
| 23 | quantum_info | CHSH between two remote Yb ions, detection loophole closed (Matsukevic | 2.22 ± 0.07 | dimensionless (CHSH S) | 10.1103/PhysRevLett.100.150404 | PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirels | PhysProof.chsh_inequality |
| 24 | quantum_info | CHSH with Josephson phase qubits, detection loophole closed (Ansmann 2 | 2.0732 ± 0.0003 | dimensionless (CHSH S) | 10.1038/nature08363 | PhysProof.chsh_inequality (lower edge 2) + PhysProof.Tsirels | PhysProof.chsh_inequality |
| 25 | quantum_info | Quantum-dot single-photon purity g²(0) (Somaschi 2016) | 0.0028 ± 0.0012 | dimensionless (normalized second-order correlation at zero delay) | 10.1038/nphoton.2016.23 | Validation.g2_fock_one_eq_zero (ideal 0) + fock_one_at_antib | PhysProof.Validation.g2_fock_one_eq_zero |
| 26 | spectral_atomic | Hydrogen 1S Lamb shift, optical (Berkeland, Hinds & Boshier 1995) | 8172.827 ± 0.051 | MHz | 10.1103/PhysRevLett.75.2470 | PhysProof.hydrogen_ionization_dirac_sandwich conjuncts 5–6 × | PhysProof.hydrogen_ionization_dirac_sandwich |
| 27 | spectral_atomic | Hydrogen 1S–3S frequency-comb two-photon spectroscopy (Grinin 2020) | 2922743278665.79 ± 0.72 | kHz | 10.1126/science.abc7776 | PhysProof.energy_ratio / PhysProof.transition_1s_2s_fraction | PhysProof.rydbergTransition |
| 28 | spectral_atomic | Hydrogen 2S–4P centroid (Beyer 2017) | 616520931626.8 ± 2.3 | kHz | 10.1126/science.aah6677 | PhysProof.rydbergTransition + PhysProof.rydbergFrequency + P | PhysProof.rydbergTransition |
| 29 | spectral_atomic | Hydrogen 2S½–8D5/2 (Brandt 2022) | 770649561570.9 ± 2.0 | kHz | 10.1103/PhysRevLett.128.023001 | PhysProof.rydbergTransition + reducedMassFactor + bohrTolera | PhysProof.rydbergTransition |
| 30 | spectral_atomic | H–D 1S–2S isotope shift (Parthey 2010) | 670994334606 ± 15 | Hz | 10.1103/PhysRevLett.104.233001 | PhysProof.rydbergPrediction_1s_2s × (μ_D/m_e − μ_H/m_e) with | PhysProof.reducedMassPrediction_1s_2s |
| 31 | spectral_atomic | Positronium 1³S₁–2³S₁ interval, cw two-photon (Fee 1993) | 1233607216.4 ± 3.2 | MHz | 10.1103/PhysRevLett.70.1397 | PhysProof.transition_1s_2s_fraction with R = rydbergFrequenc | PhysProof.transition_1s_2s_fraction |
| 32 | spectral_atomic | Muonium 1S–2S interval, Doppler-free two-photon (Meyer 2000) | 2455528941.0 ± 9.8 | MHz | 10.1103/PhysRevLett.84.1136 | PhysProof.rydbergPrediction_1s_2s × muon_mass_mev.value/(muo | PhysProof.reducedMassPrediction_1s_2s |
| 33 | spectral_atomic | Muon g−2 final result, Runs 1–6 (Fermilab 2025) | 0.001165920705 ± 1.48e-10 | dimensionless | 10.1103/7clf-sm2v | PhysProof.muonGMinus2_band_contains_schwinger_derived (MuonG | PhysProof.muon_gminus2_tension |
| 34 | spectral_atomic | m_ec², CODATA 2018 (the pre-shift value) | 0.51099895 ± 1.5e-10 | MeV | 10.1103/RevModPhys.93.025010 | PhysProof.rydbergEnergy_derived_eV formula + alpha_inverse_c | PhysProof.rydbergEnergy_derived_eV |
| 35 | spectral_atomic | m_pc², CODATA 2018 (pre-shift value) | 938.27208816 ± 2.9e-07 | MeV | 10.1103/RevModPhys.93.025010 | PhysProof.proton_mass_chain_exact_gap idiom with the 2018 li | PhysProof.proton_mass_chain_exact_gap |

## Coverage map by domain (declaration → existing → proposed)

### axiom_coverage (188 findings)

| kind | repo decl | theorem kind | physical claim | existing coverage | proposed experiment | evidence | P |
|---|---|---|---|---|---|---|---|
| proposed | compact_simple_classification | axiom | Every compact simple Lie group has a Dynkin type (Killing–Cartan); as  |  | QCD colour factors C_A, C_F from LEP 4-jet events (OPAL 2001 | value-verified | 2 |
| existing | G₂ | axiom | Type/instance axiom postulating the exceptional compact simple group G |  |  | source-inspected | 3 |
| existing | instTopologicalSpaceG₂ | axiom | Type/instance axiom postulating the exceptional compact simple group G |  |  | source-inspected | 3 |
| existing | instGroupG₂ | axiom | Type/instance axiom postulating the exceptional compact simple group G |  |  | source-inspected | 3 |
| existing | instCompactSimpleLieGroupG₂ | axiom | Type/instance axiom postulating the exceptional compact simple group G |  |  | source-inspected | 3 |
| existing | E₈ | axiom | Type/instance axiom postulating the exceptional compact simple group E |  |  | source-inspected | 3 |
| existing | instTopologicalSpaceE₈ | axiom | Type/instance axiom postulating the exceptional compact simple group E |  |  | source-inspected | 3 |
| existing | instGroupE₈ | axiom | Type/instance axiom postulating the exceptional compact simple group E |  |  | source-inspected | 3 |
| existing | instCompactSimpleLieGroupE₈ | axiom | Type/instance axiom postulating the exceptional compact simple group E |  |  | source-inspected | 3 |
| existing | KillingFormNegativeDefinite.placeholder | placeholder-axiom | Killing form of a compact simple Lie group is negative definite (Knapp |  |  | source-inspected | 3 |
| existing | su_n_simply_connected_axiom | axiom | SU(n) is simply connected for n ≥ 2. |  |  | source-inspected | 3 |
| existing | OSHamiltonian_axiom | axiom | Existence of the OS Hamiltonian on the reflection-positive Hilbert spa |  |  | source-inspected | 3 |
| existing | mathlib_debt_limit_cluster_decomposition | axiom | Infinite-volume limit of finite-volume Schwinger functions satisfies c |  |  | source-inspected | 3 |
| existing | mathlib_debt_limit_temperedness | axiom | Infinite-volume limit of finite-volume Schwinger functions satisfies c |  |  | source-inspected | 3 |
| proposed | order_plus_number_eq_geometry | axiom | Order + number = geometry: a faithfully embedded causal set determines | Validation/QuantumGravity/LorentzViolationGRBTest.lean: eqg_lower_boun | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fe | value-verified | 2 |
| existing | bekenstein_constrains_causet_size | axiom | A causal set faithfully embedded in a region of radius R and energy E  | Validation/QuantumGravity/BekensteinTest.lean: sgrA_mass, m87_mass [NO |  | source-inspected | 2 |
| proposed | Spin10 | axiom | Type axiom: the group Spin(10) exists. | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 ± 0.00 | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| proposed | Spin10.instGroup | axiom | Instance axiom: Spin(10) is a group. | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 ± 0.00 | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| proposed | Spin10.instTopologicalSpace | axiom | Instance axiom: Spin(10) carries a topology. | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 ± 0.00 | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| proposed | Spin10.instCompactSimpleLieGroup | axiom | Instance axiom: Spin(10) is a compact simple Lie group. | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 ± 0.00 | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| proposed | inclSU5_Spin10 | axiom | SU(5) embeds in Spin(10); as typed a bare hom SU5 →* Spin10 (no inject | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 ± 0.00 | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| proposed | inclPS_Spin10 | axiom | Pati–Salam SU(4)×SU(2)×SU(2) maps into Spin(10); as typed a bare hom ( | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 ± 0.00 | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| proposed | PatiSalamSpinIsomorphismHolds.placeholder | placeholder-axiom | Pati–Salam group ≅ Spin(6)×Spin(4) (opaque Prop). | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 ± 0.00 | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| proposed | Spin10SpinorAnomalyFreeHolds.placeholder | placeholder-axiom | The 16-dimensional Spin(10) spinor representation is anomaly-free (opa | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 ± 0.00 | Neutrality of matter: \|q_p + q_e\| ≲ 1×10⁻²¹ e (acoustic re | value-verified | 2 |
| existing | ElitzurTheoremHolds.placeholder | placeholder-axiom | Elitzur’s theorem: local gauge symmetry cannot break spontaneously (op | Validation/ParticlePhysics/HiggsTest.lean: higgs_mass_combined (125.25 |  | source-inspected | 3 |
| existing | FmsMechanismHolds.placeholder | placeholder-axiom | Fröhlich–Morchio–Strocchi mechanism: the physical Higgs is a gauge-inv | Validation/ParticlePhysics/HiggsTest.lean: higgs_mass_combined (125.25 |  | source-inspected | 3 |
| proposed | BekensteinVerificationBoundHolds.placeholder | placeholder-axiom | Grand-unified bootstrap conjunct: the Lean kernel verifying PhysProof  | Validation/QuantumGravity/BekensteinTest.lean: sgrA_mass, m87_mass [NO | Computational capacity of the universe: ≤10¹²⁰ ops on 10⁹⁰ b | value-verified | 2 |
| existing | closedN'_through_adapter | axiom | Lean4Lean metatheory lemma (closedness / weakening / sort of a type) t |  |  | source-inspected | 3 |
| existing | weakN_through_adapter | axiom | Lean4Lean metatheory lemma (closedness / weakening / sort of a type) t |  |  | source-inspected | 3 |
| existing | isType_through_adapter | axiom | Lean4Lean metatheory lemma (closedness / weakening / sort of a type) t |  |  | source-inspected | 3 |
| existing | correspondence_falsifier_specified_to_H1 | axiom | Paper-§6 (In-Verse Elephant) falsifier: a Prop-valued axiom asserting  |  |  | source-inspected | 3 |
| existing | correspondence_falsifier_axiom_discharged_to_H2 | axiom | Paper-§6 (In-Verse Elephant) falsifier: a Prop-valued axiom asserting  |  |  | source-inspected | 3 |
| existing | ConstructorRetainsAbility.placeholder | placeholder-axiom | Deutsch constructor-theory repeatability: after performing its task a  |  |  | source-inspected | 3 |
| existing | BDActionContinuumLimitHolds.placeholder | placeholder-axiom | E[S_BD] → α_d ρ^{1−2/d} ∫ R √−g (Benincasa–Dowker 2010 Thm 1). Opaque  | Validation/QuantumGravity/BenincasaDowkerTest.lean: bd_2d_coeff_c0, bd |  | source-inspected | 3 |
| proposed | CdtPhaseStructureHolds.placeholder | placeholder-axiom | CDT / quantum-spacetime phase structure or spectral-dimension running  | Validation/QuantumGravity/LorentzViolationGRBTest.lean: eqg_lower_boun | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fe | value-verified | 3 |
| proposed | CdtSpectralDimensionReductionHolds.placeholder | placeholder-axiom | CDT / quantum-spacetime phase structure or spectral-dimension running  | Validation/QuantumGravity/LorentzViolationGRBTest.lean: eqg_lower_boun | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fe | value-verified | 3 |
| proposed | SpontaneousDimensionalReductionHolds.placeholder | placeholder-axiom | CDT / quantum-spacetime phase structure or spectral-dimension running  | Validation/QuantumGravity/LorentzViolationGRBTest.lean: eqg_lower_boun | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fe | value-verified | 3 |
| existing | RideoutSorkinClassificationHolds.placeholder | placeholder-axiom | All CSG dynamics satisfying Bell causality + general covariance are pa |  |  | source-inspected | 3 |
| existing | LawWithoutLawHolds.placeholder | placeholder-axiom | Wheeler’s “law without law” thesis (opaque Prop). |  |  | source-inspected | 3 |
| existing | BitCountDeterminesDimensionHolds.placeholder | placeholder-axiom | Number of causal relations scales as n^{1+1/d} in a d-dimensional caus | Validation/QuantumGravity/MyrheimMeyerTest.lean: mm_ratio_dim2 (1/4),  |  | source-inspected | 3 |
| existing | HauptvermutungHolds.placeholder | placeholder-axiom | Causal-set Hauptvermutung: two faithful embeddings of one causet are a |  |  | source-inspected | 3 |
| existing | MalamentTheoremHolds.placeholder | placeholder-axiom | Malament 1977: a causal isomorphism of distinguishing spacetimes is a  |  |  | source-inspected | 3 |
| existing | KleitmanRothschildHolds.placeholder | placeholder-axiom | Kleitman–Rothschild: almost all finite posets have height ≤ 3 (opaque  |  |  | source-inspected | 3 |
| existing | CheegerMullerSchraderHolds.placeholder | placeholder-axiom | Regge calculus: curvature convergence under mesh refinement (CMS 1984) |  |  | source-inspected | 3 |
| existing | ReggeParallelsWilsonHolds.placeholder | placeholder-axiom | Regge calculus: curvature convergence under mesh refinement (CMS 1984) |  |  | source-inspected | 3 |
| existing | VolumeOperatorSelfAdjointHolds.placeholder | placeholder-axiom | LQG kinematics: volume operator self-adjoint / spin networks from tria | Validation/QuantumGravity/SpinNetworkTest.lean: lqg_min_nonzero_spin_l |  | source-inspected | 3 |
| existing | SpinNetworkFromTriangulationHolds.placeholder | placeholder-axiom | LQG kinematics: volume operator self-adjoint / spin networks from tria | Validation/QuantumGravity/SpinNetworkTest.lean: lqg_min_nonzero_spin_l |  | source-inspected | 3 |
| existing | SpinNetworkHolonomyHolds.placeholder | placeholder-axiom | LQG kinematics: volume operator self-adjoint / spin networks from tria | Validation/QuantumGravity/SpinNetworkTest.lean: lqg_min_nonzero_spin_l |  | source-inspected | 3 |
| existing | SpinfoamBoundaryHolds.placeholder | placeholder-axiom | Spinfoam model structure: boundary = spin network / BC and EPRL vertex |  |  | source-inspected | 3 |
| existing | BarrettCraneAmplitudeHolds.placeholder | placeholder-axiom | Spinfoam model structure: boundary = spin network / BC and EPRL vertex |  |  | source-inspected | 3 |
| existing | EPRLAmplitudeHolds.placeholder | placeholder-axiom | Spinfoam model structure: boundary = spin network / BC and EPRL vertex |  |  | source-inspected | 3 |
| existing | SpinfoamReggeLimitHolds.placeholder | placeholder-axiom | Spinfoam model structure: boundary = spin network / BC and EPRL vertex |  |  | source-inspected | 3 |
| existing | SpinfoamPartitionFunctionHolds.placeholder | placeholder-axiom | Spinfoam model structure: boundary = spin network / BC and EPRL vertex |  |  | source-inspected | 3 |
| existing | SpinfoamCompositionHolds.placeholder | placeholder-axiom | Spinfoam model structure: boundary = spin network / BC and EPRL vertex |  |  | source-inspected | 3 |
| proposed | SpinfoamCosmologicalConstantHolds.placeholder | placeholder-axiom | A cosmological constant regularizes the spinfoam partition function vi |  | Planck 2018 scalar spectral index n_s = 0.965 ± 0.004 | value-verified | 3 |
| existing | SprinklingExpectedCountHolds.placeholder | placeholder-axiom | Poisson sprinkling expected count = ρ·V / Myrheim–Meyer dimension esti | Validation/QuantumGravity/MyrheimMeyerTest.lean: mm_ratio_dim2 (1/4),  |  | source-inspected | 3 |
| existing | MyrheimMeyerDimensionHolds.placeholder | placeholder-axiom | Poisson sprinkling expected count = ρ·V / Myrheim–Meyer dimension esti | Validation/QuantumGravity/MyrheimMeyerTest.lean: mm_ratio_dim2 (1/4),  |  | source-inspected | 3 |
| existing | MyrheimMeyer2dHolds.placeholder | placeholder-axiom | Poisson sprinkling expected count = ρ·V / Myrheim–Meyer dimension esti | Validation/QuantumGravity/MyrheimMeyerTest.lean: mm_ratio_dim2 (1/4),  |  | source-inspected | 3 |
| existing | IsPerfectHaPPY.placeholder | placeholder-axiom | HaPPY code perfect-tensor property / bond dimension realises the Beken |  |  | source-inspected | 3 |
| existing | BondIsBekenstein.placeholder | placeholder-axiom | HaPPY code perfect-tensor property / bond dimension realises the Beken |  |  | source-inspected | 3 |
| proposed | MeraEntanglementAreaLawHolds.placeholder | placeholder-axiom | MERA states obey an entanglement area law (opaque Prop). |  | Rényi entanglement entropy measured in a Bose–Hubbard chain  | source-inspected | 3 |
| proposed | strong_qd_implies_approx_sbs | axiom | Strong quantum Darwinism implies approximate spectrum-broadcast struct | Validation/QuantumInfo/QuantumDarwinismTest.lean: qd_photonic_branchin | Quantum Darwinism in an NV centre with its nuclear-spin envi | source-inspected | 3 |
| existing | gribov_no_global_gauge_axiom | axiom | Gribov: for a non-abelian G and a Gribov-admissible topology there is  |  |  | source-inspected | 3 |
| existing | IsGloballyHyperbolicP.placeholder | placeholder-axiom | LCQFT spacetime-category predicate (global hyperbolicity / Cauchy surf |  |  | source-inspected | 3 |
| existing | HasCauchySurfaceP.placeholder | placeholder-axiom | LCQFT spacetime-category predicate (global hyperbolicity / Cauchy surf |  |  | source-inspected | 3 |
| existing | CausallyConvexM.placeholder | placeholder-axiom | LCQFT spacetime-category predicate (global hyperbolicity / Cauchy surf |  |  | source-inspected | 3 |
| existing | PreservesOrientationM.placeholder | placeholder-axiom | LCQFT spacetime-category predicate (global hyperbolicity / Cauchy surf |  |  | source-inspected | 3 |
| proposed | WilsonActionClassicalLimitHolds.placeholder | placeholder-axiom | Lattice → continuum: Wilson action → Yang–Mills action as a → 0 / cont | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp (1.71 ± 0.0 | Ab initio light-hadron masses from lattice QCD (BMW 2008) vs | source-inspected | 3 |
| proposed | ContinuumLimitImpliesPoincareHolds.placeholder | placeholder-axiom | Lattice → continuum: Wilson action → Yang–Mills action as a → 0 / cont | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp (1.71 ± 0.0 | Ab initio light-hadron masses from lattice QCD (BMW 2008) vs | source-inspected | 3 |
| existing | ItFromBitHandlesContinuousSymmetriesHolds.placeholder | placeholder-axiom | Documentary claim that discrete models recover continuous symmetries i |  |  | source-inspected | 3 |
| existing | WickTwoPointCompatible.placeholder | placeholder-axiom | OS two-point compatibility S₂(τ,x) = W₂(−iτ,x) (opaque Prop). |  |  | source-inspected | 3 |
| proposed | VerlindeEntropicGravityHolds.placeholder | placeholder-axiom | Verlinde entropic gravity: Newton’s law from an entropic force on a ho |  | First weak-lensing test of Verlinde's emergent gravity (KiDS | source-inspected | 3 |
| existing | WdwVsStoneHolds.placeholder | placeholder-axiom | Conceptual bridge: the Wheeler–DeWitt constraint H\|Ψ⟩ = 0 vs Stone’s  |  |  | source-inspected | 3 |
| existing | PageWoottersMechanismHolds.placeholder | placeholder-axiom | Page–Wootters: time emerges from clock–system entanglement under HΨ =  | Validation/PageWoottersTimeEmergenceTest.lean: moreva_2014_external_vi |  | source-inspected | 2 |
| proposed | HartleHawkingNoBoundaryHolds.placeholder | placeholder-axiom | Hartle–Hawking no-boundary wave function of the universe (opaque Prop) |  | Planck 2018 scalar spectral index n_s = 0.965 ± 0.004 | value-verified | 3 |
| existing | BoussoBoundHolds.placeholder | placeholder-axiom | Bousso covariant entropy bound S(L) ≤ A(B)/4G on light-sheets (opaque  | Validation/QuantumGravity/BoussoBoundTest.lean: universe_entropy_egan_ |  | source-inspected | 2 |
| existing | CasiniBoundHolds.placeholder | placeholder-axiom | Casini 2008: relative-entropy positivity ⇒ ΔS ≤ 2πRE (opaque Prop). | Validation/QuantumGravity/BekensteinTest.lean: sgrA_mass, m87_mass [NO |  | source-inspected | 3 |
| existing | HolographicPrincipleHolds.placeholder | placeholder-axiom | Holographic principle: degrees of freedom scale with boundary area/l_P | Validation/QuantumGravity/BoussoBoundTest.lean: cosmic_horizon_bousso_ |  | source-inspected | 2 |
| proposed | EntanglementIsGeometryHolds.placeholder | placeholder-axiom | ER=EPR / Van Raamsdonk: removing entanglement disconnects spacetime (o |  | Rényi entanglement entropy measured in a Bose–Hubbard chain  | source-inspected | 3 |
| existing | PregeometryThesisHolds.placeholder | placeholder-axiom | Pregeometry-thesis bridge (bits → geometry / geometry → matter / parti |  |  | source-inspected | 3 |
| existing | BitsToGeometryHolds.placeholder | placeholder-axiom | Pregeometry-thesis bridge (bits → geometry / geometry → matter / parti |  |  | source-inspected | 3 |
| existing | GravityToMatterHolds.placeholder | placeholder-axiom | Pregeometry-thesis bridge (bits → geometry / geometry → matter / parti |  |  | source-inspected | 3 |
| existing | BootstrapHolds.placeholder | placeholder-axiom | Pregeometry-thesis bridge (bits → geometry / geometry → matter / parti |  |  | source-inspected | 3 |
| existing | GeometryToGravityHolds.placeholder | placeholder-axiom | Jacobson: Einstein equations from the Clausius relation δQ = T dS on l | Validation/CosmologyGravity/PrecisionGRTest.lean: ppn_gamma (1.000021  |  | source-inspected | 2 |
| proposed | UniverseBitCountBoundHolds.placeholder | placeholder-axiom | S_universe ≤ A/(4 l_P²) (opaque Prop). | Validation/QuantumGravity/BoussoBoundTest.lean: cosmic_horizon_bousso_ | Computational capacity of the universe: ≤10¹²⁰ ops on 10⁹⁰ b | value-verified | 2 |
| existing | riemann_hypothesis_axiom | axiom | The Riemann Hypothesis (Mathlib’s RiemannHypothesis), stated as an axi |  |  | source-inspected | 3 |
| existing | MontgomeryPairCorrelationHolds.placeholder | axiom | Montgomery pair-correlation conjecture: zeta zeros have GUE statistics |  |  | source-inspected | 3 |
| existing | ConnesTraceFormulaHolds.placeholder | axiom | Connes trace-formula / adelic spectral realisation of the zeros (opaqu |  |  | source-inspected | 3 |
| existing | margolus_levitin_action_lower_bound_axiom | axiom | E·τ ≥ πℏ/2 for any orthogonalizing evolution (Margolus–Levitin 1998). | Validation/QuantumSpeedLimitDatumTest.lean: (no @experiment row; posit |  | source-inspected | 2 |
| existing | ArisesFromOrthogonalizingEvolution | axiom | Opaque predicate ℝ → ℝ → Prop: (E, τ) arises from an orthogonalizing e | Validation/QuantumSpeedLimitDatumTest.lean: assert_uses_axiom_matching |  | source-inspected | 3 |
| proposed | constructive_yang_mills_existence_axiom | axiom | For every compact simple G and admissible classical action there is a  | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp (1.71 ± 0.0 | SU(3) pure-gauge glueball spectrum, anisotropic lattice (Mor | source-inspected | 2 |
| proposed | baez_huerta_commutative_axiom | axiom | inclSU5_Spin10 ∘ inclSM = inclPS_Spin10 ∘ inclSM_PS (the Baez–Huerta c | Validation/FundamentalConstantsTest.lean: sin2_theta_w [NOT import-wir | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| existing | os_reconstruction_with_mass_gap_and_nontriviality_axiom | axiom | OS reconstruction with mass gap and nontriviality (Glimm–Jaffe), as an |  |  | source-inspected | 3 |
| existing | cubitt_perez_wolf_encoding | axiom | Cubitt–Perez-Garcia–Wolf: a computable encoding of Turing machines int |  |  | source-inspected | 3 |
| existing | cubitt_perez_wolf_encoding_computable | axiom | Cubitt–Perez-Garcia–Wolf: a computable encoding of Turing machines int |  |  | source-inspected | 3 |
| existing | cubitt_perez_wolf_encoding_halting | axiom | Cubitt–Perez-Garcia–Wolf: a computable encoding of Turing machines int |  |  | source-inspected | 3 |
| existing | finite_lattice_gap_decidable_axiom | axiom | Cubitt–Perez-Garcia–Wolf: a computable encoding of Turing machines int |  |  | source-inspected | 3 |
| existing | freeScalarField_covariance_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_energyMomentumOp_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_jointSpectralMeasure_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_locality_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_momentum_selfAdjoint_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_poincareRep_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_poincareRep_domain_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_poincareRep_mul_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_poincareRep_one_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_poincareRep_unitary_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_separable_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_spectralCondition_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_translations_generated_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_vacuum_invariant_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | freeScalarField_vacuum_unique_axiom | axiom | Free massive scalar field on Fock space satisfies the Wightman axioms  |  |  | source-inspected | 3 |
| existing | GWSpeedTest | genuine | GR: v_gw = c exactly; GW170817 bound −3×10⁻¹⁵ ≤ Δv/c ≤ +7×10⁻¹⁶ | Validation/CosmologyGravity/PrecisionGRTest.lean: gw_speed_ratio |  | source-inspected | 2 |
| existing | mass_ratio_consistent | genuine | m_p/m_e = 1836.152673426 ± 0.000000032 (CODATA 2022) | Validation/FundamentalConstantsTest.lean: proton_electron_mass_ratio |  | source-inspected | 1 |
| existing | ElectronGMinus2Test | genuine | a_e = 0.00115965218059(13) (Fan 2023) vs QED | Validation/ParticlePhysics/ElectronGMinus2Test.lean: electron_ae_measu |  | source-inspected | 1 |
| existing | electron_ae_long_chain_QED_with_tension_bundle | genuine | a_e = 0.00115965218059(13) (Fan 2023) vs QED | Validation/ParticlePhysics/ElectronGMinus2Test.lean: electron_ae_measu |  | source-inspected | 1 |
| existing | GlueballMassGapTest | genuine | lightest glueball mass > 0 (mass gap) | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp |  | source-inspected | 2 |
| existing | MassGapScaleTest | genuine | proton mass > 0 (supports a positive QCD gap) | Validation/ParticlePhysics/QCDTest.lean: proton_mass_pdg |  | source-inspected | 2 |
| existing | HydrogenIonizationReducedMassTest | genuine | H ionization energy 13.598434599702 eV (NIST) vs reduced-mass Bohr | Validation/ParticlePhysics/HydrogenSpectrumTest.lean: hydrogen_ionizat |  | source-inspected | 1 |
| existing | Hydrogen1S2STest | genuine | H 1S–2S frequency 2466061413187018 ± 11 Hz (Parthey 2011) vs Rydberg | Validation/ParticlePhysics/SpectralTest.lean: hydrogen_1s_2s |  | source-inspected | 1 |
| existing | hydrogen_1s_2s_consistent_with_rydberg | genuine | H 1S–2S frequency 2466061413187018 ± 11 Hz (Parthey 2011) vs Rydberg | Validation/ParticlePhysics/SpectralTest.lean: hydrogen_1s_2s |  | source-inspected | 1 |
| existing | hydrogen_1s_2s_consistent_below_2470THz | genuine | H 1S–2S frequency 2466061413187018 ± 11 Hz (Parthey 2011) vs Rydberg | Validation/ParticlePhysics/SpectralTest.lean: hydrogen_1s_2s |  | source-inspected | 1 |
| existing | ElectronMassTest | genuine | electron mass 0.51099895 MeV inside a hand-typed range window | Validation/ParticleZooTest.lean: electron_mass_mev |  | source-inspected | 2 |
| existing | MuonMassTest | genuine | muon mass 105.658 MeV inside a hand-typed range window | Validation/ParticleZooTest.lean: muon_mass_mev |  | source-inspected | 2 |
| existing | ProtonMassTest | genuine | proton mass 938.272 MeV inside a hand-typed range window | Validation/ParticleZooTest.lean: proton_mass_mev |  | source-inspected | 2 |
| existing | NeutronMassTest | genuine | neutron mass 939.565 MeV inside a hand-typed range window | Validation/ParticleZooTest.lean: neutron_mass_mev |  | source-inspected | 2 |
| existing | Biosphere_Below_Sun_Compute_Ceiling | genuine | biosphere neuronal rate 10²⁶ ± 10²⁵ ops/s below the Sun’s Landauer cei | Validation/SolarComputeTest.lean: biosphere_neuronal_rate_measurement |  | source-inspected | 2 |
| existing | biosphere_consistent_below_sun_ceiling | genuine | biosphere neuronal rate 10²⁶ ± 10²⁵ ops/s below the Sun’s Landauer cei | Validation/SolarComputeTest.lean: biosphere_neuronal_rate_measurement |  | source-inspected | 2 |
| existing | Apple_M4_Max_BelowLloydCeiling | genuine | device ops/s below Lloyd’s ultimate-laptop ceiling 4c²/h per kg | Validation/UltimateLaptopTest.lean: apple_m4_max_2025_ops_per_second |  | source-inspected | 1 |
| existing | Commodity_2003_BelowLloydCeiling | genuine | device ops/s below Lloyd’s ultimate-laptop ceiling 4c²/h per kg | Validation/UltimateLaptopTest.lean: commodity_laptop_2003_ops_per_seco |  | source-inspected | 1 |
| existing | apple_m4_max_consistent_with_lloyd_ceiling | genuine | device ops/s below Lloyd’s ultimate-laptop ceiling 4c²/h per kg | Validation/UltimateLaptopTest.lean: apple_m4_max_2025_ops_per_second |  | source-inspected | 1 |
| existing | commodity_2003_consistent_with_lloyd_ceiling | genuine | device ops/s below Lloyd’s ultimate-laptop ceiling 4c²/h per kg | Validation/UltimateLaptopTest.lean: commodity_laptop_2003_ops_per_seco |  | source-inspected | 1 |
| existing | Laughlin1983FQHETest | genuine | Laughlin quasiparticle charge e/3 (theory constant 0.333 ± 0.001) | Validation/CondensedMatter/FQHEFractionalChargeTest.lean: laughlin_198 |  | source-inspected | 2 |
| existing | JosephsonCgpmTest | genuine | K_J-90 = 483597.9 GHz/V (CGPM 1988 conventional value) | Validation/CondensedMatter/JosephsonTest.lean: josephson_cgpm_1988 |  | source-inspected | 2 |
| existing | JosephsonSi2019Test | genuine | K_J = 2e/h = 483597.848 GHz/V (SI 2019) | Validation/CondensedMatter/JosephsonTest.lean: josephson_si_2019 |  | source-inspected | 2 |
| existing | FluxQuantumDeaverFairbankTest | genuine | Φ₀ = h/2e = 2.07 ± 0.03 fWb (Deaver–Fairbank 1961) | Validation/CondensedMatter/JosephsonTest.lean: flux_quantum_deaver_fai |  | source-inspected | 2 |
| existing | ShapiroStep10GHzTest | genuine | Shapiro step f·Φ₀ at 10 GHz = 20.7 ± 0.5 µV (idealized drive) | Validation/CondensedMatter/JosephsonTest.lean: shapiro_step_10ghz |  | source-inspected | 2 |
| existing | HolographicNoiseTest | genuine | Holometer null result 0 ± 1 (normalized) | Validation/DigitalTest.lean: holometer_null_result |  | source-inspected | 2 |
| existing | HeisenbergSQLRatioN4Test | genuine | HL/SQL ratio at N = 4 is 1/2 (theory constant) | Validation/HeisenbergMetrologyTest.lean: heisenberg_to_sql_ratio_n4 |  | source-inspected | 2 |
| existing | HeisenbergSQLRatioN3Test | genuine | HL/SQL ratio at N = 3 is 1/√3 (theory constant) | Validation/HeisenbergMetrologyTest.lean: heisenberg_to_sql_ratio_n3 |  | source-inspected | 2 |
| existing | SzilardCeilingTest | genuine | Szilard ceiling ln 2 = 0.693 (theory constant) | Validation/InformationEngineTest.lean: szilard_theoretical_ceiling |  | source-inspected | 2 |
| existing | PageWoottersQMCeilingTest | genuine | QM visibility ceiling 1 (exact) | Validation/PageWoottersTimeEmergenceTest.lean: page_wootters_qm_ceilin |  | source-inspected | 2 |
| existing | «anonymous-instance-5» | genuine | Schwarzschild light-sheet Bousso saturation ratio 1 (exact) | Validation/QuantumGravity/BoussoBoundTest.lean: schwarzschild_bousso_s |  | source-inspected | 2 |
| existing | LQCBounceIdentityTest | genuine | LQC bounce identity ρ/ρ_c = 1 (exact) | Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean: lqc_bou |  | source-inspected | 2 |
| existing | MMDimInferredTest | genuine | Myrheim–Meyer inferred dimension 4 ± 1/2 (self-measurement) | Validation/QuantumGravity/MyrheimMeyerTest.lean: mm_dim_inferred_from_ |  | source-inspected | 2 |
| existing | LQGMinSpinTest | genuine | minimum nonzero spin label 1 (half-integer units; exact) | Validation/QuantumGravity/SpinNetworkTest.lean: lqg_min_nonzero_spin_l |  | source-inspected | 2 |
| existing | HBTThermalTest | genuine | thermal g²(0) = 2 (exact) | Validation/QuantumInfo/HBTCoherenceTest.lean: hbt_thermal_g2_zero |  | source-inspected | 2 |
| existing | HBTCoherentTest | genuine | coherent g²(0) = 1 (exact) | Validation/QuantumInfo/HBTCoherenceTest.lean: hbt_coherent_g2_zero |  | source-inspected | 2 |
| existing | HOMDipTest | genuine | HOM visibility 0.83 ± 0.05 (1987) | Validation/QuantumInfo/HOMDipTest.lean: hom_dip_hom_1987 |  | source-inspected | 2 |
| existing | HOMDipModernTest | genuine | on-chip HOM visibility 0.99 ± 0.01 (Lang 2022) | Validation/QuantumInfo/HOMDipTest.lean: hom_dip_on_chip_modern |  | source-inspected | 2 |
| existing | GroverThreeQubitTest | genuine | Grover 3-qubit optimal iterations 2 (exact) | Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean: grover_3qu |  | source-inspected | 2 |
| existing | SDCLinearOpticsBoundTest | genuine | linear-optics SDC bound log₂3 = 1.585 (theory constant) | Validation/QuantumInfo/SuperDenseCodingTest.lean: sdc_linear_optics_cl |  | source-inspected | 2 |
| existing | SDCQuantumMaxTest | genuine | SDC quantum maximum 2 bits (exact) | Validation/QuantumInfo/SuperDenseCodingTest.lean: sdc_quantum_theoreti |  | source-inspected | 2 |
| existing | Lloyd_Ceiling_PrintedBand | genuine | Lloyd’s printed ceiling 5.4258×10⁵⁰ ± 10⁴⁶ (source-fidelity band) | Validation/UltimateLaptopTest.lean: lloyd_2000_ultimate_ceiling_ops_pe |  | source-inspected | 2 |
| existing | lloyd_printed_value_consistent_with_own_band | genuine | same as Lloyd_Ceiling_PrintedBand (consistency theorem) | Validation/UltimateLaptopTest.lean: lloyd_2000_ultimate_ceiling_ops_pe |  | source-inspected | 2 |
| existing | co_vibrational_spacing_ratio | genuine | benchmark row co_vibrational_spacing_ratio is pass:false | Validation/COVibrationTest.lean: co_vibrational_spacing_ratio |  | source-inspected | 2 |
| existing | bbn_lithium7_observed | genuine | benchmark row bbn_lithium7_observed is pass:false | Validation/CosmologyGravity/BBNDeuteriumTest.lean: bbn_lithium7_observ |  | source-inspected | 2 |
| existing | hogan_holographic_noise_prediction | genuine | benchmark row hogan_holographic_noise_prediction is pass:false | Validation/DigitalTest.lean: hogan_holographic_noise_prediction |  | source-inspected | 2 |
| existing | z_mass_mutant | genuine | benchmark row z_mass_mutant is pass:false | Validation/MutationTest.lean: z_mass_mutant |  | source-inspected | 2 |
| existing | alpha_inverse_mutant | genuine | benchmark row alpha_inverse_mutant is pass:false | Validation/MutationTest.lean: alpha_inverse_mutant |  | source-inspected | 2 |
| existing | PhysProof.Foundations.Awareness.Core | module | IsAware ε = A1 ∧ A2 ∧ A3 ∧ A4 — structural predicate; the only data ar | Validation/AwarenessTest.lean: awareness_A1_witness_length … awareness |  | source-inspected | 2 |
| existing | PhysProof.Physics.QFT.Axioms.WightmanAxioms | module | CPT theorem (a Wightman consequence): m_K0 = m_K0bar, (q/m)_p̄ = (q/m) | Validation/ParticlePhysics/CPTTest.lean: kaon_cpt_mass_deviation_1999  |  | source-inspected | 1 |
| existing | PhysProof.Foundations.ItFromBit.GapDetector | module | the 102-character Brainfuck gap detector decides the spectral-gap pred | (no benchmark row references the BF gap detector; DigitalTest carries  |  | source-inspected | 3 |
| existing | PhysProof.Foundations.ItFromBit.ItFromBit | module | It-from-Bit capstone: BF → register machine → gap decision (zero sorry | (as GapDetector) [transitively reached] |  | source-inspected | 3 |
| proposed | PhysProof.Physics.QFT.Axioms.OsterwalderSchrader | module | OS axioms → Wightman theory; the reconstructed spectrum is the hadron  | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp, string_ten | Ab initio light-hadron masses from lattice QCD (BMW 2008) vs | source-inspected | 3 |
| existing | PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory | module | Wilson loops / plaquette action; string tension σ sets the confinement | Validation/ParticlePhysics/GlueballTest.lean: string_tension (0.44 ± 0 |  | source-inspected | 2 |
| proposed | PhysProof.Foundations.Pregeometry.CausalSet | module | Lorentz-invariant discreteness (Poisson sprinkling) predicts no linear | Validation/QuantumGravity/LorentzViolationGRBTest.lean: eqg_lower_boun | Lorentz-invariance-violation limit E_QG,1 > 7.6 E_Pl from Fe | value-verified | 2 |
| existing | PhysProof.Foundations.InformationTheory.ShannonEntropy | module | H ≤ log\|α\| (H_le_log_card / Hb_le_logb_card): a qubit carries ≤ 1 cl | Validation/InformationTheoryBenchmarksTest.lean: holevo_qubit_bound (1 |  | source-inspected | 1 |
| proposed | PhysProof.Foundations.InformationTheory.CrossEntropyKL | module | Gibbs inequality / KL ≥ 0 (klDivD_nonneg, gibbs_inequality): dissipate | Validation/InformationEngineTest.lean: toyabe_info_engine_work_ratio,  | Crooks fluctuation theorem verified on RNA hairpins (optical | source-inspected | 3 |
| proposed | PhysProof.Physics.GUT.StandardModelGroup | module | SM gauge group SU(3)×SU(2)×U(1) embeds in SU(5) ⊂ Spin(10); X,Y bosons | Validation/FundamentalConstantsTest.lean: sin2_theta_w (gut_normalizat | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| existing | PhysProof.Foundations.ItFromBit.Brainfuck | module | Brainfuck interpreter semantics | (no benchmark row) [transitively reached] |  | source-inspected | 3 |
| proposed | PhysProof.Targets.DigitalPhysicsBootstrap | module | the Lean kernel is a Bekenstein/Margolus–Levitin-bounded physical comp | Validation/UltimateLaptopTest.lean: lloyd_2000_ultimate_ceiling_ops_pe | Computational capacity of the universe: ≤10¹²⁰ ops on 10⁹⁰ b | value-verified | 2 |
| proposed | PhysProof.Physics.QFT.Axioms.Reconstruction | module | OS reconstruction with mass gap | (as OsterwalderSchrader) | Ab initio light-hadron masses from lattice QCD (BMW 2008) vs | source-inspected | 3 |
| proposed | PhysProof.Physics.GUT.GeorgiGlashow | module | SU(5): 5̄ ⊕ 10 embedding, 24 gauge bosons = 12 SM + 12 X,Y | Validation/FundamentalConstantsTest.lean: sin2_theta_w [NOT import-wir | Proton lifetime limit τ/B(p→e⁺π⁰) > 2.4×10³⁴ yr, Super-Kamio | value-verified | 2 |
| existing | PhysProof.Foundations.Convention | module | unit and sign conventions | Validation/FundamentalConstantsTest.lean: SI-exact constants (h, e, c, |  | source-inspected | 3 |
| proposed | PhysProof.Foundations.QuantumDarwinism.DensityOperator | module | density operators, purity, fidelity, (strong subadditivity now a theor | Validation/QuantumInfo/QuantumDarwinismTest.lean: qd_photonic_branchin | Rényi entanglement entropy measured in a Bose–Hubbard chain  | source-inspected | 3 |
| proposed | PhysProof.Targets.YangMillsMassGap | module | Yang–Mills mass gap target (constructive_yang_mills_existence_axiom) | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp [NOT import | SU(3) pure-gauge glueball spectrum, anisotropic lattice (Mor | source-inspected | 2 |
| existing | transferMatrix_spectral_square_root_exists | axiom | Transfer matrix has a square root; as typed only a bare-function squar |  |  | source-inspected | 3 |
| existing | typeCheck_sound | axiom | Soundness of a fuel-bounded type checker; as typed the hypothesis is t |  |  | source-inspected | 3 |
| existing | wightman_forward_tube_analyticity_axiom | axiom | Wightman functions extend analytically to the forward tube (Bargmann–H |  |  | source-inspected | 3 |
| existing | LieGroupRepIsSmooth.placeholder | placeholder-axiom | Smoothness of a Lie-group representation (opaque Prop on a placeholder |  |  | source-inspected | 3 |
| existing | LieAlgValued1FormIsSmooth.placeholder | placeholder-axiom | Smoothness of a Lie-algebra-valued 1-form (opaque Prop). |  |  | source-inspected | 3 |
| existing | LieAlgValued2FormIsSmooth.placeholder | placeholder-axiom | Smoothness of a Lie-algebra-valued 2-form (opaque Prop). |  |  | source-inspected | 3 |
| existing | clebschGordan_equivariant_iso_inhabited_axiom | axiom | Clebsch–Gordan equivariant isomorphism exists for SU(2) irreps j₁ ⊗ j₂ |  |  | source-inspected | 3 |
| existing | cameron_martin_withDensity_axiom | axiom | Cameron–Martin: the shifted Gaussian measure is absolutely continuous  |  |  | source-inspected | 3 |
| existing | spectralPVM_exists_axiom | axiom | Spectral theorem for bounded self-adjoint operators (PVM existence) in |  |  | source-inspected | 3 |
| existing | borchers_wightman_hk_net | axiom | Borchers: a Wightman theory yields a Haag–Kastler net. |  |  | source-inspected | 3 |
| existing | borchers_wightman_hk_gap_transfer | axiom | The mass gap transfers from the Wightman theory to its Haag–Kastler ne |  |  | source-inspected | 3 |

### condensed_thermo_compute (54 findings)

| kind | repo decl | theorem kind | physical claim | existing coverage | proposed experiment | evidence | P |
|---|---|---|---|---|---|---|---|
| existing | PhysProof.bcsGapRatio_mem_band | genuine | Weak-coupling BCS universal ratio 2Δ(0)/(k_B T_c) = 2π·e^{-γ_E} ≈ 3.52 | Validation/CondensedMatter/SuperconductorTest.lean: bcs_gap_ratio (bcs |  | source-inspected | 1 |
| existing | PhysProof.bcsGapRatio_mem_band | genuine | Weak-coupling BCS ratio for Al and Sn lies in [3, 4] | Validation/CondensedMatter/CondensedMatterBenchmarksTest.lean: bcs_rat |  | source-inspected | 2 |
| existing | PhysProof.josephsonConstantGHzPerVolt_mem_band | genuine | K_J = 2e/h = 483597.84842 GHz/V on SI-2019 exact e, h; exact triangle  | Validation/CondensedMatter/CondensedMatterBenchmarksTest.lean: josephs |  | value-verified | 1 |
| existing | PhysProof.fluxQuantumFemtoWeber_mem_band | genuine | Φ₀ = h/(2e) ∈ [2.06, 2.08] fWb; winding structure Φ = n·h/(2e) from co | Validation/CondensedMatter/JosephsonTest.lean: flux_quantum_deaver_fai |  | source-inspected | 1 |
| existing | PhysProof.shapiroStepMicroVolt_mem_band | genuine | Shapiro step V₁ = f·h/(2e) = 20.678 µV at an idealized 10 GHz drive; A | Validation/CondensedMatter/JosephsonTest.lean: shapiro_step_10ghz (sha |  | source-inspected | 2 |
| existing | PhysProof.vonKlitzingConstantOhm | def | R_K = h/e² = 25812.8074593 Ω on SI-exact constants; pinned by K_J via  | Validation/CondensedMatter/CondensedMatterBenchmarksTest.lean: von_kli |  | value-verified | 2 |
| existing | PhysProof.laughlin_fraction_matches_derived | genuine | Laughlin ν=1/3 quasiparticle charge e* = e/3; measured e*/e = 0.33 ± 0 | Validation/CondensedMatter/FQHEFractionalChargeTest.lean: depicciotto_ |  | source-inspected | 2 |
| existing | PhysProof.graphene_berry_phase_matches_derived | genuine | Berry phase π at the graphene Dirac point; π ∈ [3.14, 3.145] (Mathlib  | Validation/CondensedMatter/GrapheneQHETest.lean: graphene_berry_phase, |  | source-inspected | 2 |
| existing | PhysProof.casimirEffectTest_consistent | genuine | Casimir force ratio measured/theory ≈ 1 (Lamoreaux 1.01 ± 0.05; Decca  | Validation/CondensedMatter/CasimirQHETest.lean: casimir_force_lamoreau |  | source-inspected | 2 |
| existing | PhysProof.london_penetration_al_consistent | genuine | Al London penetration depth 50 ± 5 nm ∈ [30, 70] nm; Al coherence leng | Validation/CondensedMatter/SuperconductorTest.lean: london_penetration |  | source-inspected | 3 |
| existing | nb_critical_temp | def | Nb T_c = 9.25 ± 0.02 K in [9, 10] | Validation/CondensedMatter/SuperconductorTest.lean: nb_critical_temp |  | unverified | 2 |
| existing | debye_temperature_copper | def | Debye temperature of Cu 343 ± 5 K in [330, 360] | Validation/CondensedMatter/CondensedMatterClassicsTest.lean: debye_tem |  | source-inspected | 3 |
| existing | PhysProof.silicon_has_band_gap | genuine | ∃ a tight-binding Hamiltonian with a spectral gap (witness: sshModel 1 |  |  | source-inspected | 3 |
| existing | PhysProof.co_harmonic_prediction_matches_derived | genuine | Harmonic oscillator predicts ΔG(3/2)/ΔG(1/2) = 1 exactly; CO's catalog | Validation/COVibrationTest.lean: co_vibrational_spacing_ratio (pass=fa |  | value-verified | 1 |
| existing | PhysProof.InformationThermodynamics.canonicalTriangle | def | Jun 2014 Landauer erasure work = 0.99 ± 0.04 kT ln 2 (canonical Landau | Validation/LandauerTest.lean: landauer_erasure_jun (0.99 ± 0.04 kT ln  |  | value-verified | 1 |
| existing | PhysProof.szilard_ceiling_matches_derived | genuine | Szilard/Sagawa-Ueda ceiling W_ext ≤ kT ln 2 per bit; Toyabe 2010 W_ext | Validation/InformationEngineTest.lean: toyabe_info_engine_work_ratio ( |  | value-verified | 1 |
| existing | PhysProof.InformationThermodynamics.margolus_levitin_ac | axiom | ⟨E⟩·τ ≥ πℏ/2 = h/4 for any orthogonalizing evolution (discharged again | Validation/QuantumSpeedLimitTest.lean: mandelstam_tamm_saturation_coef |  | value-verified | 2 |
| existing | PhysProof.InformationThermodynamics.liter_laptop_lloyd_ | genuine | 1 kg ultimate laptop ops/s ceiling 5.4258e50 (Lloyd's printed value);  | Validation/UltimateLaptopTest.lean: lloyd_2000_ultimate_ceiling_ops_pe |  | source-inspected | 3 |
| existing | PhysProof.InformationThermodynamics.sunLandauerRate_ops | def | Sun's photospheric Landauer rate L☉/(k_B T_eff ln 2) ≈ 6.9e45 bit-ops/ | Validation/SolarComputeTest.lean: biosphere_info_measurement (1e38 ± 1 |  | value-verified | 2 |
| existing | PhysProof.a2Landauer_entailed_by_physics | genuine | At the brain operating point (20 W, 310 K) any Landauer-respecting age | Validation/CognitiveArchitectureTest.lean: brain_power_W, brain_neuron |  | value-verified | 1 |
| existing | PhysProof.planck_length_band_matches_derived | genuine | Planck length 1.616255e-35 m (CODATA) in band; Holometer null result 0 | Validation/DigitalTest.lean: holometer_null_result, hogan_holographic_ |  | source-inspected | 3 |
| proposed | PhysProof.landauer_unit_matches_derived | genuine | Erasing one bit at temperature T dissipates at least k_B T ln 2 (landa |  | Landauer erasure in nanomagnetic memory bits (Hong, Lambson, | value-verified | 1 |
| proposed | PhysProof.landauer_unit_matches_derived | genuine | Erasing one bit at temperature T dissipates at least k_B T ln 2 (landa | Validation/LandauerTest.lean: landauer_erasure_jun (0.99 ± 0.04 — NOT  | Landauer erasure, feedback trap — CORRECTED value (Jun, Gavr | value-verified | 1 |
| proposed | PhysProof.landauer_unit_matches_derived | genuine | Erasing one bit at temperature T dissipates at least k_B T ln 2 (landa |  | Quantum Landauer erasure with Fe8 molecular nanomagnets (Gau | value-verified | 1 |
| proposed | PhysProof.InformationThermodynamics.piHbarHalfJouleSeco | genuine | Margolus-Levitin energy-time floor π ℏ/2 = h/4 = 1.6565175375e-34 J·s; | Validation/QuantumSpeedLimitTest.lean (theoretical coefficients only) | Energy-time cost of a molecular-nanomagnet bit, W·τ_rel (Gau | value-verified | 2 |
| proposed | PhysProof.landauer_unit_matches_derived | genuine | Erasing one bit at temperature T dissipates at least k_B T ln 2 (landa |  | Landauer bound in an underdamped micromechanical oscillator  | source-inspected | 2 |
| proposed | PhysProof.landauer_unit_matches_derived | genuine | Erasing one bit at temperature T dissipates at least k_B T ln 2 (landa |  | Single-atom quantum Landauer principle (Yan et al. 2018, tra | source-inspected | 3 |
| proposed | PhysProof.landauer_unit_matches_derived | genuine | Erasing one bit at temperature T dissipates at least k_B T ln 2 (landa |  | Landauer's principle in a quantum many-body Bose gas (Aimet  | source-inspected | 3 |
| proposed | PhysProof.landauer_unit_matches_derived | genuine | Erasing one bit at temperature T dissipates at least k_B T ln 2 (landa |  | NMR demonstration of information-to-energy conversion at the | source-inspected | 3 |
| proposed | PhysProof.szilard_ceiling_matches_derived | genuine | Szilard / Sagawa-Ueda ceiling: extractable work per cycle ≤ k_B T·I ≤  | Validation/InformationEngineTest.lean: toyabe_info_engine_work_ratio ( | Information heat engine — CORRECTED quantity (Toyabe et al.  | value-verified | 1 |
| proposed | PhysProof.szilard_ceiling_matches_derived | genuine | Szilard / Sagawa-Ueda ceiling: extractable work per cycle ≤ k_B T·I ≤  | Validation/InformationEngineTest.lean: koski_set_demon_work_ratio (0.3 | Single-electron Maxwell demon with mutual information — head | source-inspected | 1 |
| proposed | PhysProof.szilard_ceiling_matches_derived | genuine | Szilard / Sagawa-Ueda ceiling: extractable work per cycle ≤ k_B T·I ≤  |  | Szilard engine with a single electron (Koski, Maisi, Pekola, | source-inspected | 2 |
| proposed | PhysProof.szilard_ceiling_matches_derived | genuine | Szilard / Sagawa-Ueda ceiling: extractable work per cycle ≤ k_B T·I ≤  |  | Lossless Brownian information engine (Paneru, Lee, Tlusty, P | source-inspected | 3 |
| proposed | PhysProof.InformationThermodynamics.canonicalTriangle | def | (no repo theorem) Jarzynski equality ⟨e^{−W/kT}⟩ = e^{−ΔG/kT}; the sta |  | Jarzynski equality test on an RNA hairpin (Liphardt, Dumont, | source-inspected | 3 |
| proposed | PhysProof.InformationThermodynamics.canonicalTriangle | def | (no repo theorem) Crooks fluctuation theorem P_F(W)/P_R(−W) = e^{(W−ΔG |  | Crooks fluctuation theorem verification, RNA hairpin / three | source-inspected | 3 |
| proposed | PhysProof.InformationThermodynamics.margolus_levitin_ac | axiom | ⟨E⟩·τ ≥ πℏ/2 (ML) and ΔE·τ ≥ πℏ/2 (MT) for orthogonalization | Validation/QuantumSpeedLimitTest.lean (theoretical π/2 coefficients on | Crossover between Mandelstam-Tamm and Margolus-Levitin speed | source-inspected | 3 |
| proposed | PhysProof.josephson_ac_voltage | genuine | V = (ℏ/2e)·dφ/dt with a single universal coupling 2e/ℏ — material-inde | Validation/CondensedMatter/JosephsonTest.lean (K_J value rows only) | Universality of the Josephson voltage-frequency relation (Ts | source-inspected | 2 |
| proposed | PhysProof.josephson_ac_voltage | genuine | Josephson relation universality at the 10⁻¹⁹ level (gravitational-reds |  | Josephson junctions in series opposition over 7.2 cm height  | source-inspected | 3 |
| proposed | PhysProof.vonKlitzingConstantOhm | def | R_K = h/e² is material-independent (TKNN integer quantization) — NOT p | Validation/CondensedMatter/GrapheneQHETest.lean (SI-exact plateau valu | Graphene vs GaAs/AlGaAs quantized Hall resistance agreement  | value-verified | 2 |
| proposed | PhysProof.laughlin_pumped_charge | genuine | Laughlin ν = 1/3 quasiparticle charge e/3 (pumping identity) | Validation/CondensedMatter/FQHEFractionalChargeTest.lean: depicciotto_ | Shot-noise observation of e/3 quasiparticles (Saminadayar, G | source-inspected | 2 |
| proposed | PhysProof.fluxQuantumFemtoWeber_mem_band | genuine | Φ₀ = h/2e | Validation/CondensedMatter/JosephsonTest.lean: flux_quantum_deaver_fai | Flux quantization in a superconducting ring (Doll & Näbauer  | source-inspected | 3 |
| proposed | PhysProof.bcsGapRatio_mem_band | genuine | 2Δ(0)/k_B T_c = 2π e^{−γ_E} for weak coupling | Validation/CondensedMatter/SuperconductorTest.lean: bcs_gap_ratio (wro | Tunneling gaps of Nb, Ta, Sn, Pb — the correct citation for  | source-inspected | 1 |
| proposed | PhysProof.bcsGapRatio_mem_band | genuine | weak- vs strong-coupling gap ratios | CondensedMatterBenchmarksTest: cuprate_bcs_band_disjoint ([5.8, 6.2] v | Gap ratios of 32 electron-phonon superconductors, Table IV ( | source-inspected | 2 |
| proposed | PhysProof.bcsGapRatio_mem_band | genuine | Al / Sn / Pb / In gaps by tunneling | CondensedMatterBenchmarksTest: bcs_ratio_aluminum, bcs_ratio_tin (mis- | Energy gaps by electron tunneling, Al/Pb/Sn/In (Giaever & Me | source-inspected | 2 |
| proposed | nb_critical_temp | def | Nb T_c = 9.25 K (no repo theorem bounds T_c) | SuperconductorTest: nb_critical_temp (DOI-less) | Superconducting properties of high-purity Nb (Finnemore, Str | source-inspected | 2 |
| proposed | PhysProof.bcsGapRatio_mem_band | genuine | BCS theory places no upper bound on T_c (abstract of Drozdov 2015) — a | SuperconductorTest: ybco_critical_temp (92 K, Wu 1987 resolved) | Conventional superconductivity at 203 K in H3S under pressur | value-verified | 3 |
| proposed | PhysProof.casimirEffectTest_consistent | genuine | Casimir force F/A = π²ħc/(240 d⁴) (not derived in repo) | CasimirQHETest: casimir_force_lamoreaux (1.01 ± 0.05), casimir_force_d | AFM Casimir force 0.1-0.9 μm (Mohideen & Roy 1998) | source-inspected | 2 |
| proposed | PhysProof.casimirEffectTest_consistent | genuine | Casimir pressure between Au surfaces | CasimirQHETest: casimir_force_decca (2003) | Casimir pressure via micromachined oscillator, 160-750 nm (D | source-inspected | 3 |
| proposed | PhysProof.maxwell_3plus1 | genuine | isMaxwellSolution ↔ Gauss + Ampère-Maxwell; the action maxwellAction c |  | Photon mass upper limit (PDG 2024 headline: Ryutov 2007 MHD  | value-verified | 2 |
| proposed | PhysProof.silicon_has_band_gap | genuine | (bare existential; no 1.12 eV content) |  | Temperature dependence of the Si band gap (Bludau, Onton, He | source-inspected | 3 |
| proposed | PhysProof.BlochWave | def | Bloch waves ψ_k = e^{ik·r}u_k (structure only; no Bloch-oscillation th |  | Bloch oscillations of atoms in an optical potential (Ben Dah | source-inspected | 3 |
| proposed | PhysProof.landauerCeiling | genuine | erasures per second ≤ P/(k_B T ln 2); at 1 W and 300 K: 3.48e20 bit-er | UltimateLaptopTest (ops/s only, no energy); CognitiveArchitectureTest: | Green500 #1 energy efficiency, JEDI (EuroHPC/FZJ), November  | source-inspected | 2 |
| proposed | PhysProof.co_harmonic_prediction_matches_derived | genuine | Anharmonic (Morse/Dunham) prediction: ΔG(5/2)/ΔG(3/2) = (ω_e − 6ω_e x_ | COVibrationTest: co_vibrational_spacing_ratio (harmonic refutation) | CO X¹Σ⁺ band origins v = 2→3 vs 1→2 (Huber & Herzberg 1979 v | source-inspected | 2 |
| existing | PhysProof.bennett_reversibility | genuine | ∀ f : ℕ → ℕ, ∃ reversible step sequence computing f — closed by the de |  |  | source-inspected | 3 |

### gravity_cosmology (80 findings)

| kind | repo decl | theorem kind | physical claim | existing coverage | proposed experiment | evidence | P |
|---|---|---|---|---|---|---|---|
| existing | PhysProof.Holography.gw150914_final_area_exceeds_initia | genuine | Hawking area theorem on GW150914 central values: M_f^2 > M_1^2 + M_2^2 | Validation/CosmologyGravity/GravitationalWaveTest.lean: gw150914_final |  | unverified | 3 |
| existing | PhysProof.Holography.gw250114_final_area_exceeds_initia | genuine | GW250114 remnant horizon area 400000 km^2 > pre-merger total 240000 km | Validation/CosmologyGravity/GravitationalWaveTest.lean: gw250114_initi |  | source-inspected | 1 |
| existing | PhysProof.bekenstein_saturation | genuine | bekensteinBound (2M) M = 4 pi M^2 = S_BH: a Schwarzschild black hole s | Validation/QuantumGravity/BekensteinTest.lean: sgrA_mass; Validation/Q |  | unverified | 3 |
| existing | PhysProof.CyclicUniverse.DeSitterPatch.entropy_eq_via_L | genuine | Gibbons-Hawking entropy S = 3 pi / (G Lambda) for a de Sitter patch (a | Validation/CosmologyGravity/CyclicUniverseTest.lean: de_sitter_entropy |  | value-verified | 3 |
| existing | PhysProof.CyclicUniverse.DeSitterPatch.temperature_eq | genuine | Gibbons-Hawking temperature T = H/(2 pi); at the measured Lambda, deri | Validation/CosmologyGravity/CyclicUniverseTest.lean: de_sitter_tempera |  | source-inspected | 3 |
| existing | PhysProof.measuredLambdaPlanck_flat_LCDM_corner_bracket | genuine | The Planck-unit cosmological constant literal 2.888e-122 lies inside t | Validation/CosmologyGravity/CMBTest.lean: hubble_planck; Validation/Co |  | source-inspected | 3 |
| existing | PhysProof.deSitter_turning_point | genuine | The closed de Sitter minisuperspace potential U(a) = a^2 - (Lambda/3)  | Validation/CosmologyGravity/CyclicUniverseTest.lean: measuredLambdaPla |  | source-inspected | 3 |
| existing | PhysProof.gravity_is_equation_of_state | genuine | For every JacobsonData on which the Clausius relation holds on all loc | Validation/CosmologyGravity/PrecisionGRTest.lean: ppn_gamma, ppn_beta, |  | source-inspected | 2 |
| existing | PhysProof.Pregeometry.area_gap_pos | genuine | area_gap(gamma l_P^2) = 8 pi gamma l_P^2 sqrt(3/4) > 0 for gamma l_P^2 | Validation/QuantumGravity/SpinNetworkTest.lean: lqg_min_nonzero_spin_l |  | unverified | 3 |
| existing | PhysProof.livDispersion_deviation | genuine | 1 - v(E)/c = E/E_QG for the linear subluminal modified dispersion; liv | Validation/QuantumGravity/LorentzViolationGRBTest.lean: grb221009a_pho |  | value-verified | 1 |
| existing | PhysProof.gravitonDispersion_massless | genuine | gravitonDispersion E 0 = 1: a massless graviton propagates at c for ev | Validation/QuantumGravity/GravitonDispersionTest.lean: graviton_mass_u |  | value-verified | 1 |
| existing | PhysProof.bmvNewtonianPhase_derived_eq | genuine | Newtonian entangling phase G m^2 t/(hbar d) at the BMV design point =  | Validation/QuantumGravity/GravEntanglementTest.lean: bmv_test_mass, bm |  | unverified | 3 |
| existing | PhysProof.analogHawkingTest_consistent | genuine | bec_analog_hawking_agreement_ratio (line 289) = 1.0 +/- 0.4 (measured/ | Validation/QuantumGravity/GravitonDispersionTest.lean: bec_analog_hawk |  | value-verified | 2 |
| existing | PhysProof.hubble_tension_disjoint | genuine | Planck [66.82, 67.90] and SH0ES [72.00, 74.08] 1-sigma intervals are d | Validation/CosmologyGravity/CMBTest.lean: hubble_planck; Validation/Co |  | source-inspected | 3 |
| existing | PhysProof.bbn_lithium7_not_consistent_with_sbbn_band | genuine | Spite-plateau 7Li/H = 1.6 +/- 0.3 x 1e-10 is NOT consistent with the S | Validation/CosmologyGravity/BBNDeuteriumTest.lean: bbn_lithium7_observ |  | unverified | 3 |
| existing | PhysProof.hogan_holographic_noise_model_excluded | genuine | holometer_null_result ([-1,1] in normalized sigma units) is disjoint f | Validation/DigitalTest.lean: hogan_holographic_noise_prediction (pass: |  | value-verified | 3 |
| existing | PhysProof.mercuryGRPrecession_matches_measured | genuine | \|1PN formula on in-file elements (42.98069) - Park 2017 Table 3 gravi | Validation/CosmologyGravity/ClassicalAndPTATest.lean: mercury_periheli |  | unverified | 3 |
| existing | PhysProof.gr_prediction_mem_ppn_beta_interval | genuine | beta = 1 lies in the ppn_beta 1-sigma interval [0.999963, 1.000119] (e | Validation/CosmologyGravity/PrecisionGRTest.lean: ppn_beta |  | source-inspected | 2 |
| existing | PhysProof.hulse_taylor_gr_deviation_eq | genuine | 1 - 0.9983 = (17/16) x 0.0016: GR sits exactly 1.0625 sigma above the  | Validation/CosmologyGravity/PrecisionGRTest.lean: hulse_taylor_ratio |  | value-verified | 3 |
| existing | PhysProof.nanoGravGWBTest_consistent | genuine | nanograv_15yr_amplitude 2.4 +/- 0.7 x 1e-15 lies in the SMBHB envelope | Validation/CosmologyGravity/ClassicalAndPTATest.lean: nanograv_15yr_am |  | value-verified | 3 |
| existing | PhysProof.gw250114_kerr_deviations_all_include_gr_null | genuine | All five GW250114 Kerr-deviation intervals (delta f_220, delta tau_220 | Validation/CosmologyGravity/GW250114RingdownTest.lean: gw250114_delta_ |  | source-inspected | 3 |
| existing | PhysProof.kerr_shadow_coefficient_in_sqrt27_band | genuine | sqrt 27 in [5.18, 5.21] (Schwarzschild photon-ring coefficient b_crit  | Validation/CosmologyGravity/BlackHoleShadowTest.lean: eht_m87_2019_rin |  | unverified | 3 |
| existing | PhysProof.cow_deficit_eq_eight_sigma | genuine | 1 - 0.992 = 8 x 0.001: the COW neutron phase ratio excludes the EP val | Validation/CosmologyGravity/NeutronInterferometryTest.lean: cow_neutro |  | unverified | 3 |
| derivable | PhysProof.liv_deviation_at_grb_bound_exact | genuine | Exact fractional light-speed deviation E/E_QG at the GRB 221009A photo | Validation/QuantumGravity/LorentzViolationGRBTest.lean: eqg_lower_boun | LHAASO GRB 221009A Lorentz-invariance-violation limits (2024 | value-verified | 1 |
| proposed | PhysProof.livDispersion_deviation_antitone | genuine | The deviation E/E_QG is antitone in E_QG: a larger limit means v close |  | Fermi-LAT GRB vacuum-dispersion limits (Vasileiou et al. 201 | value-verified | 2 |
| proposed | PhysProof.ClausiusOnAllHorizons | def | Jacobson's premise: the Clausius relation on every LOCAL RINDLER horiz | Validation/CosmologyGravity/NeutronInterferometryTest.lean: cow_neutro | MICROSCOPE final WEP test, Eotvos parameter eta(Ti,Pt) | value-verified | 2 |
| proposed | PhysProof.gr_prediction_mem_ppn_gamma_interval | genuine | gamma = 1 lies in the Cassini 1-sigma interval; the geodetic (de Sitte | Validation/CosmologyGravity/PrecisionGRTest.lean: ppn_gamma (Cassini,  | Gravity Probe B geodetic precession (Everitt et al. 2011) | value-verified | 2 |
| proposed | PhysProof.gravity_is_equation_of_state | genuine | Einstein equations (the conclusion) include gravitomagnetism: a rotati |  | Gravity Probe B frame-dragging precession (Everitt et al. 20 | value-verified | 2 |
| proposed | PhysProof.gr_prediction_mem_hulse_taylor_2sigma | genuine | GR's quadrupole-formula prediction ratio = 1 for binary-pulsar orbital | Validation/CosmologyGravity/PrecisionGRTest.lean: hulse_taylor_ratio ( | Double pulsar PSR J0737-3039A/B orbital decay vs GR quadrupo | source-inspected | 2 |
| proposed | PhysProof.cow_neutron_phase_ep_deficit_falsified | genuine | Einstein equivalence principle family: gravitational redshift (local p |  | Gravitational redshift with eccentric Galileo satellites (De | value-verified | 2 |
| proposed | PhysProof.cow_neutron_phase_ep_deficit_falsified | genuine | same as the Delva line: redshift violation parameter alpha_rs = 0 in G |  | Gravitational redshift with Galileo satellites in eccentric  | value-verified | 2 |
| derivable | PhysProof.m87_ring_bands_backed_by_kerr_thetag | genuine | Both M87* theory bands bracket the Kerr-law prediction 2 sqrt(27) thet | Validation/CosmologyGravity/BlackHoleShadowTest.lean: eht_m87_2019_rin | EHT M87* 2018 campaign ring diameter (EHT 2024) | value-verified | 1 |
| proposed | PhysProof.graviton_massless_consistent_with_bound | genuine | m_g = 0 lies in the allowed region of the graviton-mass bound; the nod | Validation/QuantumGravity/GravitonDispersionTest.lean: graviton_mass_u | Graviton mass 90% bound, GWTC-3 tests of GR (current arXiv a | value-verified | 1 |
| proposed | PhysProof.Pregeometry.spectralDimension | def | Spectral dimension d_s(t) = -2 t (P(t+1)-P(t))/P(t) of a random walk r |  | CDT Monte Carlo spectral dimension (Ambjorn, Jurkiewicz, Lol | value-verified | 2 |
| derivable | PhysProof.gw250114InitialAreaTest_consistent | genuine | gw250114_initial_total_area 240000 +/- 24000 km^2 lies in [100000, 500 | Validation/CosmologyGravity/GravitationalWaveTest.lean: gw250114_initi | GW250114 component masses (LVK 2025, abstract) | value-verified | 1 |
| proposed | PhysProof.analog_hawking_requires_bridge_to_spacetime | genuine | Analogue Hawking thermality does not imply spacetime Hawking radiation | Validation/QuantumGravity/GravitonDispersionTest.lean: bec_analog_hawk | Thermal Hawking radiation at the Hawking temperature in a BE | source-inspected | 3 |
| existing | PhysProof.Pregeometry.order_plus_number_eq_geometry | placeholder-axiom | Order + Number = Geometry: causal order (Malament) + counting volume d | Validation/QuantumGravity/MyrheimMeyerTest.lean: mm_dim_inferred_from_ |  | unverified | 3 |
| existing | PhysProof.Pregeometry.bekenstein_constrains_causet_size | placeholder-axiom | A causal set in a region of radius R and energy E has at most exp(2 pi | Validation/QuantumGravity/BekensteinTest.lean: sgrA_mass, m87_mass; Va |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SprinklingExpectedCountHolds.plac | placeholder-axiom | Poisson sprinkling: E[\|S cap region\|] = density x volume(region) |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.MyrheimMeyerDimensionHolds.placeh | placeholder-axiom | Myrheim-Meyer: the causal-pair fraction f(d) = Gamma(d+1)Gamma(d/2)/(4 | Validation/QuantumGravity/MyrheimMeyerTest.lean: mm_ratio_dim2, mm_rat |  | unverified | 3 |
| existing | PhysProof.Pregeometry.MyrheimMeyer2dHolds.placeholder | placeholder-axiom | In 2D Minkowski sprinklings exactly half of all pairs are causally rel | Validation/QuantumGravity/MyrheimMeyerTest.lean: mm_ratio_dim2 |  | unverified | 3 |
| existing | PhysProof.Pregeometry.VolumeOperatorSelfAdjointHolds.pl | placeholder-axiom | the LQG volume operator is self-adjoint on L^2(A/G, mu_AL) | Validation/QuantumGravity/SpinNetworkTest.lean: lqg_min_nonzero_spin_l |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SpinNetworkFromTriangulationHolds | placeholder-axiom | the dual 1-skeleton of a simplicial triangulation is a spin network | Validation/QuantumGravity/SpinNetworkTest.lean: lqg_min_nonzero_spin_l |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SpinNetworkHolonomyHolds.placehol | placeholder-axiom | spin-network states are products of Wigner D-matrices of SU(2) holonom | Validation/QuantumGravity/SpinNetworkTest.lean: lqg_min_nonzero_spin_l |  | unverified | 3 |
| existing | PhysProof.Pregeometry.IsPerfectHaPPY.placeholder | placeholder-axiom | every tensor of a HaPPY hyperbolic code is perfect (maximally entangle |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.MeraEntanglementAreaLawHolds.plac | placeholder-axiom | MERA entanglement entropy scales with boundary size \|dA\| (area law) |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.BondIsBekenstein.placeholder | placeholder-axiom | bond dimension chi = exp(Area/4G): the Bekenstein bound in tensor-netw | Validation/QuantumGravity/BoussoBoundTest.lean: schwarzschild_bousso_s |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SpontaneousDimensionalReductionHo | placeholder-axiom | spectral dimension runs from ~4 at large scales to ~2 at short scales  |  |  | source-inspected | 2 |
| existing | PhysProof.Pregeometry.LawWithoutLawHolds.placeholder | placeholder-axiom | Wheeler's 'law without law': physical law is an emergent statistical r |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.BitCountDeterminesDimensionHolds. | placeholder-axiom | the number of causal relations in a d-dimensional causet scales as n^( |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SpinfoamBoundaryHolds.placeholder | placeholder-axiom | the boundary of a spinfoam is a spin network |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.BarrettCraneAmplitudeHolds.placeh | placeholder-axiom | the Barrett-Crane 15j vertex amplitude is well defined |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.EPRLAmplitudeHolds.placeholder | placeholder-axiom | the EPRL vertex amplitude is well defined and gives the correct gravit |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SpinfoamReggeLimitHolds.placehold | placeholder-axiom | large-spin limit of the vertex amplitude reproduces exp(+/- i S_Regge) |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SpinfoamPartitionFunctionHolds.pl | placeholder-axiom | the spinfoam state sum Z = sum_j prod (2j+1) prod A_e prod A_v exists  |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SpinfoamCosmologicalConstantHolds | placeholder-axiom | a cosmological constant regularises the state sum via SU_q(2), q = exp | Validation/CosmologyGravity/CyclicUniverseTest.lean: measuredLambdaPla |  | unverified | 3 |
| existing | PhysProof.Pregeometry.SpinfoamCompositionHolds.placehol | placeholder-axiom | gluing spinfoams along a boundary spin network composes amplitudes (TQ |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.CdtPhaseStructureHolds.placeholde | placeholder-axiom | CDT has phases A, B, C with phase C a 4D de Sitter-like universe (Mont |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.CdtSpectralDimensionReductionHold | placeholder-axiom | in phase C the CDT spectral dimension runs from ~4 (large) to ~2 (shor |  |  | source-inspected | 2 |
| existing | PhysProof.Pregeometry.CheegerMullerSchraderHolds.placeh | placeholder-axiom | Regge curvature converges to the smooth Riemann curvature under mesh r |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.ReggeParallelsWilsonHolds.placeho | placeholder-axiom | structural parallel Regge action <-> Wilson action (deficit angle <->  |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.RideoutSorkinClassificationHolds. | placeholder-axiom | Bell causality + general covariance force the transition probabilities |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.HauptvermutungHolds.placeholder | placeholder-axiom | if a causal set faithfully embeds in M1 and M2 then M1 and M2 are appr |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.MalamentTheoremHolds.placeholder | placeholder-axiom | a causal isomorphism between distinguishing spacetimes is a conformal  |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.KleitmanRothschildHolds.placehold | placeholder-axiom | almost all finite posets have height <= 3 (Kleitman-Rothschild) |  |  | unverified | 3 |
| existing | PhysProof.Pregeometry.BDActionContinuumLimitHolds.place | placeholder-axiom | E[S_BD] -> alpha_d rho^(1-2/d) int R sqrt(-g) in the continuum limit o | Validation/QuantumGravity/BenincasaDowkerTest.lean: bd_2d_coeff_c0, bd |  | unverified | 3 |
| existing | PhysProof.BoussoBoundHolds.placeholder | placeholder-axiom | covariant entropy bound S(L) <= A(B)/(4G) on any light-sheet | Validation/QuantumGravity/BoussoBoundTest.lean: universe_entropy_egan_ |  | source-inspected | 3 |
| existing | PhysProof.CasiniBoundHolds.placeholder | placeholder-axiom | positivity of relative entropy implies the Bekenstein bound Delta S <= | Validation/QuantumGravity/BekensteinTest.lean: sgrA_mass, m87_mass |  | unverified | 3 |
| existing | PhysProof.HolographicPrincipleHolds.placeholder | placeholder-axiom | degrees of freedom of a region scale with boundary area / l_P^2 | Validation/QuantumGravity/BekensteinTest.lean: sgrA_mass, m87_mass; Va |  | unverified | 3 |
| existing | PhysProof.EntanglementIsGeometryHolds.placeholder | placeholder-axiom | ER = EPR / Van Raamsdonk: spacetime connectivity is entanglement |  |  | unverified | 3 |
| existing | PhysProof.PregeometryTarget.PregeometryThesisHolds.plac | placeholder-axiom | Wheeler's pregeometry thesis: geometry emerges from informational prim |  |  | unverified | 3 |
| existing | PhysProof.PregeometryTarget.BitsToGeometryHolds.placeho | placeholder-axiom | causal set + counting volume -> Lorentzian manifold (Malament + volume |  |  | unverified | 3 |
| existing | PhysProof.PregeometryTarget.GeometryToGravityHolds.plac | placeholder-axiom | Jacobson bridge: thermodynamic axioms -> Einstein tensor | Validation/CosmologyGravity/PrecisionGRTest.lean: ppn_gamma, ppn_beta, |  | unverified | 3 |
| existing | PhysProof.PregeometryTarget.GravityToMatterHolds.placeh | placeholder-axiom | LCQFT functor on the emergent spacetime supplies matter content |  |  | unverified | 3 |
| existing | PhysProof.PregeometryTarget.BootstrapHolds.placeholder | placeholder-axiom | the Lean kernel checking the proof is a physical process in the spacet |  |  | unverified | 3 |
| existing | PhysProof.PregeometryTarget.UniverseBitCountBoundHolds. | placeholder-axiom | S_universe <= A/(4 l_P^2) (Bekenstein + holographic bound for the obse | Validation/QuantumGravity/BoussoBoundTest.lean: universe_entropy_egan_ |  | source-inspected | 3 |
| existing | PhysProof.WdwVsStoneHolds.placeholder | placeholder-axiom | H Psi = 0 for the universe is a constraint, not a generator (no extern | Validation/PageWoottersTimeEmergenceTest.lean: moreva_2014_external_vi |  | unverified | 3 |
| existing | PhysProof.PageWoottersMechanismHolds.placeholder | placeholder-axiom | time emerges as correlation between a clock subsystem and the system u | Validation/PageWoottersTimeEmergenceTest.lean: moreva_2014_external_vi |  | unverified | 3 |
| existing | PhysProof.HartleHawkingNoBoundaryHolds.placeholder | placeholder-axiom | the wavefunction of the universe is a Euclidean path integral over com |  |  | source-inspected | 3 |
| existing | PhysProof.VerlindeEntropicGravityHolds.placeholder | placeholder-axiom | Newton's F = ma follows from an entropic force on a holographic screen |  |  | unverified | 3 |

### particle_qft (37 findings)

| kind | repo decl | theorem kind | physical claim | existing coverage | proposed experiment | evidence | P |
|---|---|---|---|---|---|---|---|
| existing | PhysProof.Constructive.betaCoefficient_SUN / betaCoeffi | genuine | One-loop pure-gauge SU(N) beta coefficient beta0 = 11N/(48 pi^2) > 0 ( | Validation/ParticlePhysics/AsymptoticFreedomTest.lean: alpha_s_tau, al |  | value-verified | 2 |
| existing | PhysProof.betaCoeff_SM / su3_asymptotically_free / sm_c | genuine | With one-loop SM beta coefficients (b1,b2,b3)=(-41/10,19/6,7) and inve | Validation/ParticlePhysics/AsymptoticFreedomTest.lean: alpha1_inv_mz,  |  | value-verified | 2 |
| existing | PhysProof.weinbergAngle_running / weinbergAngle_at_GUT  | genuine | sin^2 theta_W = 3 alpha2^-1/(5 alpha1^-1 + 3 alpha2^-1); equals 3/8 at | Validation/FundamentalConstantsTest.lean: sin2_theta_w (0.23129 +- 0.0 |  | value-verified | 2 |
| existing | PhysProof.protonLifetime_from_gut / GeorgiGlashow.proto | def | tau_p ~ M_X^4 / (alpha_GUT^2 m_p^5); minimal SU(5) with M_X ~ 1e15 GeV | Validation/ParticlePhysics/GUTTest.lean: proton_lifetime_limit, proton |  | source-inspected | 2 |
| existing | PhysProof.massGap_2D_SUN / massGap_2D_SUN_pos / transfe | genuine | 2D SU(N) Yang-Mills mass gap Delta = g^2 N/2 (Casimir-gap convention); | Validation/ParticlePhysics/ConstructiveQFTTest.lean: massGap_2D_SUN ro |  | unverified | 3 |
| existing | PhysProof.WightmanTheory.hasMassGap / yang_mills_existe | specified | Existence of a nontrivial 4D Wightman Yang-Mills theory whose Hamilton | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp, glueball_2 |  | value-verified | 2 |
| existing | PhysProof.Constructive.stringTension / creutzRatio_area | genuine | If W(I,J) = exp(-sigma I J) with sigma > 0 then the Creutz ratio equal | Validation/ParticlePhysics/GlueballTest.lean: string_tension, glueball |  | value-verified | 2 |
| existing | PhysProof.cpt_implies_equal_masses / cpt_implies_equal_ | specified | A CPT operator Theta intertwines translations Theta U(a,1) = U(-a,1) T | Validation/ParticlePhysics/CPTTest.lean: base_qm_ratio_deviation_2022, |  | value-verified | 2 |
| existing | PhysProof.unitary_row1_normsq_sum / ckm_unitarity_row1_ | genuine | For every U in U(3), sum_j \|U_0j\|^2 = 1 (first-row unitarity); the m | Validation/ParticlePhysics/CPViolationTest.lean: ckm_vud, ckm_vus, ckm |  | value-verified | 1 |
| existing | PhysProof.two_generation_jarlskog_vanishes / three_gene | genuine | For every U in U(2), Im(U00 U11 conj U01 conj U10) = 0; the measured J | Validation/ParticlePhysics/CPViolationTest.lean: jarlskog_invariant, j |  | value-verified | 3 |
| existing | PhysProof.uniquelyThreeLightSpecies / lepNeutrinoCountD | genuine | The LEP invisible-width band pins N_nu to the unique natural number 3  | Validation/ParticlePhysics/NeutrinoTest.lean: neutrino_generations_lep |  | source-inspected | 1 |
| existing | PhysProof.higgsVev_derived / higgs_vev_matches_derived  | genuine | v = (sqrt2 G_F)^(-1/2) in [246, 247] GeV from G_F = 1.1663785e-5 GeV^- | Validation/ParticlePhysics/HiggsTest.lean: higgs_mass_combined, higgs_ |  | value-verified | 2 |
| existing | PhysProof.top_yukawa_matches_derived_via_fermi / topYuk | genuine | y_t = m_t / v in [0.69, 0.72] with v from G_F; y_t^2 (sqrt2-normalised | Validation/ParticlePhysics/TopQuarkTest.lean: top_mass_cms, top_mass_a |  | value-verified | 2 |
| existing | PhysProof.sin_sq_thetaW_onshell / sin_sq_thetaW_onshell | genuine | On-shell sin^2 theta_W := 1 - (m_W/m_Z)^2 evaluated at CMS 2024 m_W an | Validation/ParticlePhysics/WBosonTest.lean: w_boson_mass_cms, z_boson_ |  | value-verified | 2 |
| existing | PhysProof.gluonRep_dim / su3_gauge_dimension / Represen | genuine | dim su(3) = 8 (number of gluons); dim SU(5) adjoint = 24; dim so(10) = | Validation/ParticlePhysics/QCDTest.lean: su3_gauge_dimension (+ su3_di |  | source-inspected | 3 |
| existing | PhysProof.confinement_implies_stable_hadrons / spectral | specified | HasMassGap Ham hsa E Delta_qcd -> 0 < Delta_qcd (projection); the chai | Validation/ParticlePhysics/QCDTest.lean: proton_mass_pdg, proton_mass_ |  | value-verified | 3 |
| existing | PhysProof.lattice_massGap_pos / latticeMassGap / transf | genuine | On a finite 4D lattice with compact simple G, the transfer-matrix mass | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp etc. (the l |  | value-verified | 3 |
| existing | PhysProof.freeScalarField_massGap / free_scalar_has_mas | specified | The free scalar field of mass m has hasMassGap m, given the two spectr | Validation/ParticlePhysics/GlueballTest.lean: pion_mass_pdg; Validatio |  | source-inspected | 3 |
| existing | PhysProof.HKTheory.hasMassGap / massGap_information_bri | genuine | hasMassGap Delta (exponential clustering of truncated vacuum correlati |  |  | unverified | 3 |
| existing | PhysProof.spectral_gap_undecidable / cubitt_perez_wolf_ | axiom | Deciding hasSpectralGap for 2D translation-invariant nearest-neighbour |  |  | unverified | 3 |
| existing | PhysProof.anomaly_cancels_su5 / gravitational_anomaly_c | genuine | A(5bar)+A(10) = -1 + (5-4) = 0; sum over one generation of colorDim x  |  |  | value-verified | 1 |
| proposed | PhysProof.unitary_row1_normsq_sum | genuine | sum_j \|U_0j\|^2 = 1 for every U in U(3) | Validation/ParticlePhysics/CPViolationTest.lean: ckm_row1_sum_sq (buil | CKM first-row unitarity from DIRECT determinations (PDG 2024 | value-verified | 1 |
| proposed | PhysProof.electricCharge / PhysProof.hypercharge / grav | def | Q(neutron) = Q(u) + 2 Q(d) = 2/3 - 2/3 = 0 exactly |  | Free-neutron charge (PDG 2024 average): q_n = (-0.2 +- 0.8)  | value-verified | 1 |
| proposed | PhysProof.electricCharge / PhysProof.hypercharge | def | Q(proton) + Q(electron) = (2/3 + 2/3 - 1/3) + (-1) = 0 exactly (neutra |  | Neutrality of matter (SF6 acoustic resonator, Bressi et al.  | value-verified | 1 |
| proposed | PhysProof.uniquelyThreeLightSpecies / lepNeutrinoCountD | genuine | The invisible-width band pins N_nu to the unique natural number 3 | Validation/ParticlePhysics/NeutrinoTest.lean: neutrino_generations_lep | N_nu with corrected LEP luminosity: 2.9963 +- 0.0074 (Janot  | value-verified | 1 |
| proposed | PhysProof.sin_sq_thetaW_onshell_in_band | genuine | 1 - (m_W/m_Z)^2 at CMS-2024 m_W and PDG-2024 m_Z lies in [0.22337, 0.2 | Validation/ParticlePhysics/WBosonTest.lean: sin_sq_thetaW_onshell (kin | PDG 2024 on-shell weak mixing angle (global fit): s_W^2 = 0. | value-verified | 2 |
| proposed | PhysProof.sin_sq_thetaW_onshell (assumes rho = 1) | def | Tree-level rho = m_W^2/(m_Z^2 cos^2 theta_W) = 1 for Higgs doublets (c |  | rho_0 parameter (PDG 2024 global fit): 1.00031 +- 0.00019 (1 | value-verified | 2 |
| proposed | PhysProof.weinbergAngle_running (scale dependence of si | def | sin^2 theta_W runs with scale (the repo's formula gives the GUT-direct | Validation/FundamentalConstantsTest.lean: sin2_theta_w (M_Z only) | Qweak: proton weak charge Q_W^p = 0.0719 +- 0.0045 (Nature 5 | value-verified | 2 |
| proposed | PhysProof.Constructive.betaCoefficient_SUN_pos (lattice | genuine | alpha_s is a single scale-dependent coupling; independent determinatio | Validation/ParticlePhysics/AsymptoticFreedomTest.lean: alpha_s_mz (wor | Lattice-only alpha_s(M_Z) = 0.1184 +- 0.0008 (FLAG 2021 esti | value-verified | 2 |
| proposed | PhysProof.three_generations / NeutrinoTest (three-flavo | genuine | Three-flavour mixing with theta_13 != 0 (needed for leptonic CP violat | Validation/ParticlePhysics/NeutrinoTest.lean: delta_m21_squared only ( | Daya Bay final: sin^2 2theta_13 = 0.0851 +- 0.0024; Delta m^ | value-verified | 2 |
| proposed | PhysProof.WightmanTheory.hasMassGap (lattice side: area | genuine | Glueball masses in units of the string tension are finite, positive, d | Validation/ParticlePhysics/GlueballTest.lean: glueball_0pp (Chen 2006) | Athenodorou-Teper 2020 continuum SU(3): m(0++)/sqrt(sigma) = | value-verified | 2 |
| proposed | PhysProof.confinement_implies_stable_hadrons / proton_m | specified | QCD with a mass gap produces the observed nucleon mass | Validation/ParticleZooTest.lean: proton_mass_mev, neutron_mass_mev (ex | BMW 2008 ab-initio light-hadron spectrum: M_N = 0.936(25)(22 | value-verified | 2 |
| proposed | PhysProof.higgs_quartic_lambda_derived / higgsVev_deriv | genuine | lambda = m_H^2/(2 v^2) from the measured mass and the G_F-derived vev | Validation/ParticlePhysics/HiggsTest.lean: higgs_mass_combined (PDG 20 | Higgs mass refresh: PDG 2024 m_H = 125.20 +- 0.11 GeV (S = 1 | value-verified | 2 |
| proposed | PhysProof.higgsVev_derived (SM Higgs couplings g_hVV =  | genuine | SM: all Higgs coupling modifiers kappa = 1 |  | ATLAS Higgs coupling modifiers (Run 2, 139 fb^-1): kappa_V = | value-verified | 2 |
| proposed | PhysProof.cpt_implies_equal_masses (magnetic-moment ana | specified | CPT: particle and antiparticle magnetic moments are equal and opposite | Validation/ParticlePhysics/CPTTest.lean (mass/charge-to-mass only) | BASE antiproton magnetic moment mu_pbar = -2.7928473441(42)  | value-verified | 3 |
| proposed | PhysProof.w_lighter_than_z / z_boson_width (electroweak | genuine | Electroweak boson and top widths are positive and set by G_F m^3 (not  | Validation/ParticleZooTest.lean: z_boson_width | PDG 2024: Gamma_W = 2.085 +- 0.042 GeV; Gamma_Z = 2.4955 +-  | value-verified | 3 |
| proposed | PhysProof.Constructive.stringTension (Regge slope relat | genuine | The string tension of the confining flux tube equals the inverse Regge | Validation/ParticlePhysics/GlueballTest.lean: string_tension (0.440 +- | Regge-trajectory estimate of the string tension quoted by Ba | source-inspected | 3 |

### quantum_info (54 findings)

| kind | repo decl | theorem kind | physical claim | existing coverage | proposed experiment | evidence | P |
|---|---|---|---|---|---|---|---|
| proposed | PhysProof.chsh_inequality | genuine | For any LocalHiddenVariableModel (measurable, dichotomic \|A\|,\|B\| ≤ | none for this experiment; same bound tested by Validation/ParticlePhys | Event-ready loophole-free Bell test, entangled atoms 398 m ( | value-verified | 1 |
| proposed | PhysProof.Quantum.MerminGHZ.mermin_lhv_le_two | genuine | Deterministic ±1 local assignments give Mermin combination ≤ 2 (and ≥  | Validation/QuantumInfo/MerminGHZTest.lean: mermin_ghz_pan_2000 (2.83 ± | Three-photon GHZ Mermin violation under strict locality (Erv | value-verified | 1 |
| proposed | PhysProof.Validation.sdc_quantum_max_matches_derived | genuine | Superdense-coding capacity ceiling 2 bits/qubit = log2 4 from the four | Validation/QuantumInfo/SuperDenseCodingTest.lean: barreiro_2008_sdc_ca | Superdense coding over optical fiber with complete Bell-stat | value-verified | 1 |
| existing | PhysProof.Validation.holevo_qubit_bound | def | Measurement record: 1 ± 0.02 bits per qubit preparation, cited as Hole | Validation/InformationTheoryBenchmarksTest.lean: holevo_qubit_bound (h |  | unverified | 3 |
| existing | PhysProof.Validation.teleportation_fidelity | def | Micius ground-to-satellite teleportation average fidelity 0.80 ± 0.01  | Validation/QuantumInfo/TeleportationTest.lean: teleportation_fidelity  |  | value-verified | 2 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling S ≤ 2; quantum ceiling 2√2 (chsh_tsirelson_ceiling) | none; same window as BellTest/CHSHLoopholeFreeTest nodes | CHSH under strict Einstein locality, 400 m, fast random swit | value-verified | 1 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling S ≤ 2; quantum ceiling 2√2 | none | Device-independent QKD link characterisation, two trapped-io | value-verified | 1 |
| proposed | PhysProof.Quantum.MerminGHZ.mermin_all_versus_nothing | genuine | Kochen–Specker (Peres–Mermin square) contextuality: a product identity | none; no contextuality node exists in Validation/ | State-independent Kochen–Specker contextuality test, two tra | value-verified | 2 |
| existing | PhysProof.chsh_inequality | genuine | \|E00+E01+E10−E11\| ≤ 2 for every LocalHiddenVariableModel (measure-th | Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean: storz_chsh, hens |  | source-inspected | 1 |
| existing | PhysProof.Tsirelson.chsh_tsirelson_ceiling | genuine | In a nontrivial C*-algebra, four self-adjoint involutions on commuting | Validation/ParticlePhysics/BellTest.lean: chsh_tsirelson_matches_deriv |  | source-inspected | 1 |
| existing | PhysProof.Quantum.MerminGHZ.norm_merminOp_eq_four | genuine | ‖XYY+YXY+YYX−XXX‖ = 4 on (C²)⊗³ and merminOp ghz = 4·ghz; LHV ceiling  | Validation/QuantumInfo/MerminGHZTest.lean: mermin_ghz_pan_2000, mermin |  | source-inspected | 2 |
| existing | PhysProof.Quantum.BuzekHillery.cloneA_fidelity | genuine | The explicit Bužek–Hillery three-qubit cloner gives fidelity exactly 5 | Validation/QuantumCloningTest.lean: lamas_linares_photon_cloning_fidel |  | source-inspected | 2 |
| existing | PhysProof.orthogonalization_time_bound | genuine | Mandelstam–Tamm: if the survival probability vanishes at τ ≥ 0 then π/ | Validation/QuantumSpeedLimitTest.lean: mandelstam_tamm_saturation_coef |  | source-inspected | 3 |
| existing | PhysProof.Axioms.margolus_levitin_action_lower_bound_ax | axiom | ⟨E⟩·τ ≥ πℏ/2 = h/4 for every OrthogonalizingEvolution (mean-energy QSL | Validation/QuantumSpeedLimitTest.lean: margolus_levitin_saturation_coe |  | source-inspected | 3 |
| existing | PhysProof.sorkin_third_order_vanishes | genuine | Born-rule quadratic form ⇒ third-order (Sorkin) interference term is i | Validation/QuantumInfo/SorkinThreeSlitTest.lean: sorkin_kappa_sinha201 |  | source-inspected | 1 |
| existing | PhysProof.QuantumDarwinism.vonNeumannEntropy_le_log_fin | genuine | S(ρ) ≤ log(dim H) for every density operator on a finite-dimensional s | Validation/QuantumInfo/SuperDenseCodingTest.lean: barreiro_2008_sdc_ca |  | source-inspected | 2 |
| existing | PhysProof.bekensteinBound | def | S_max = 2πRE (natural units); positivity and monotonicity proved; beke | Foundations/Awareness/Thermo.lean: bfThermo_bekenstein (WithinBekenste |  | source-inspected | 3 |
| existing | PhysProof.Awareness.LandauerAccounted | def | k_B·T·ln2 (ℚ-bracketed) ≤ declared energy per erasure; bfThermo at 295 | Validation/LandauerTest.lean: landauer_erasure_berut, landauer_erasure |  | source-inspected | 3 |
| existing | PhysProof.QuantumDarwinism.born_rule_from_envariance | genuine | Given EnvarianceAxiom and FineGrainingAxiom as hypotheses (plus normal | indirect: Validation/QuantumInfo/SorkinThreeSlitTest.lean tests the qu |  | source-inspected | 3 |
| existing | PhysProof.QuantumDarwinism.einselection | genuine | Under HasDecoherence, off-diagonal coherences cᵢc̄ⱼ⟨Eⱼ(t)\|Eᵢ(t)⟩ → 0  | none |  | source-inspected | 3 |
| existing | PhysProof.QuantumDarwinism.objectivity_geometrically_bo | genuine | R_δ·(1−δ)·S(ρ_S) ≤ 2·bekensteinBound R E given Araki–Lieb, per-fragmen | Validation/QuantumInfo/QuantumDarwinismTest.lean: qdPhotonicBranchingF |  | source-inspected | 3 |
| existing | PhysProof.HO_energy_eigenstate | genuine | H φₙ = ω(n + 1/2) φₙ pointwise for every n (equal spacing ω) | Validation/COVibrationTest.lean: co_harmonic_prediction_matches_derive |  | source-inspected | 3 |
| existing | PhysProof.uncertainty_principle | genuine | Robertson: ΔA·ΔB ≥ ½\|⟨ψ,[A,B]ψ⟩\| for bounded observables | Validation/HeisenbergMetrologyTest.lean: heisenberg_to_sql_ratio_n4/n3 |  | source-inspected | 3 |
| existing | PhysProof.ConstructorTheory.quantum_no_cloning_from_con | genuine | ∃ a nontrivial complex inner-product space (ℂ) with permutability and  | Validation/QuantumCloningTest.lean: perfect_cloning_impossible_structu |  | source-inspected | 2 |
| existing | PhysProof.DirichletEigenmode.freq_ge | genuine | Every nontrivial C² Dirichlet mode on [0,L] has π/L ≤ \|k\| (quantisat | none directly; consumed by Foundations/QuantumDarwinism/RegionCapacity |  | source-inspected | 3 |
| existing | PhysProof.Validation.hom_bosonic_ideal_matches_derived | genuine | HOM coincidence probability vanishes for a balanced beam splitter (t²  | Validation/QuantumInfo/HOMDipTest.lean: hom_dip_hom_1987 (0.83 ± 0.05, |  | unverified | 3 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling 2; Tsirelson 2√2 | same setup as Validation/ParticlePhysics/BellTest.lean: hensen2015 (2. | Loophole-free CHSH, NV spins, second run (Hensen 2016) | value-verified | 1 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling 2; Tsirelson 2√2 | none | DIQKD CHSH, heralded Rb-atom entanglement over 400 m (Zhang  | value-verified | 1 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling 2; Tsirelson 2√2 | none | BIG Bell Test, human-chosen settings, superconducting qubits | value-verified | 1 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling 2; Tsirelson 2√2 | none | CHSH between two remote Yb ions, detection loophole closed ( | value-verified | 1 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling 2; Tsirelson 2√2 | none | Cosmic Bell test with quasar settings (Rauch 2018) | unverified | 3 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling 2 (the Li 2018 experiment uses the CH/Eberhard J form | none | Test of local realism into the past with stellar settings, J | unverified | 3 |
| proposed | PhysProof.Quantum.MerminGHZ.norm_merminOp_eq_four | genuine | Mermin ceiling 4; LHV 2 | none | GHZ state in a superconducting circuit (DiCarlo 2010) | unverified | 3 |
| proposed | PhysProof.Quantum.MerminGHZ.norm_merminOp_eq_four | genuine | Mermin–Klyshko ceilings | none | Multipartite Bell inequalities with 3–14 trapped ions (Lanyo | value-verified | 3 |
| proposed | PhysProof.Validation.teleportation_fidelity | def | teleportation fidelity > 2/3 classical ceiling (asserted) | Validation/QuantumInfo/TeleportationTest.lean: teleportation_fidelity  | Unconditional teleportation between diamond spin qubits, 3 m | value-verified | 2 |
| proposed | PhysProof.Validation.teleportation_fidelity | def | teleportation fidelity > 2/3 | Validation/QuantumInfo/TeleportationTest.lean | Teleportation between non-neighbouring network nodes (Herman | value-verified | 2 |
| proposed | PhysProof.Validation.teleportation_fidelity | def | teleportation fidelity | none | First experimental teleportation (Bouwmeester 1997) | unverified | 3 |
| proposed | PhysProof.orthogonalization_time_bound | genuine | MT speed limit π/2 ≤ ΔE·τ | Validation/QuantumSpeedLimitTest.lean (theoretical constants only) | High-fidelity quantum driving at the quantum speed limit, BE | unverified | 3 |
| proposed | PhysProof.Awareness.LandauerAccounted | def | Q ≥ kT ln2 | Validation/LandauerTest.lean | Single-atom quantum Landauer principle (Yan 2018) | unverified | 3 |
| proposed | PhysProof.QuantumDarwinism.casBroadcast_plateau | genuine | ideal classical broadcast: I(S:F) = S(ρ_S) for every nonempty fragment | Validation/QuantumInfo/QuantumDarwinismTest.lean (fidelity, not platea | Quantum Darwinism with NV centre + nuclear spins (Unden 2019 | unverified | 3 |
| proposed | PhysProof.QuantumDarwinism.einselection | genuine | coherences → 0 under decoherence (no rate) | none | Collisional decoherence of C70 fullerenes (Hornberger 2003) | unverified | 3 |
| proposed | PhysProof.uncertainty_principle | genuine | Robertson ΔAΔB ≥ ½\|⟨[A,B]⟩\| | Validation/HeisenbergMetrologyTest.lean (GLM ratios) | Frequency-dependent squeezing in LIGO O4 (Ganapathy / LIGO O | unverified | 3 |
| proposed | PhysProof.sorkin_third_order_vanishes | genuine | third-order interference term = 0 | Validation/QuantumInfo/SorkinThreeSlitTest.lean | Multipath interference search with large molecules (Cotter 2 | unverified | 3 |
| proposed | PhysProof.Validation.heisenberg_phase_scaling | def | repo record: scaling exponent η = 0.85 ± 0.04 attributed to Higgins 20 | Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean: heisenberg | Entanglement-free Heisenberg-limited phase estimation (Higgi | unverified | 3 |
| proposed | PhysProof.Bridge.InformationMassGap.correlationBound_de | genuine | C·exp(−Δr) is non-increasing in r for any InformationMassGap inhabitan | none | none | source-inspected | 3 |
| proposed | PhysProof.QuantumDarwinism.strong_qd_implies_approx_sbs | placeholder-axiom | opaque Prop StrongQDImpliesApproxSBS (Le & Olaya-Castro 2019 Thm 1), n | none | none | source-inspected | 3 |
| proposed | PhysProof.physproof_A4_empirical | genuine | nine PDG 2024 / CODATA 2022 entries (Rydberg 1S–2S, Z mass, α⁻¹, m_p/m | Validation/FundamentalConstantsTest.lean, Validation/ParticlePhysics/* | existing — particle_physics / fundamental constants domain | source-inspected | 3 |
| proposed | PhysProof.chsh_inequality | genuine | LHV CHSH ceiling 2; Tsirelson 2√2 | none; Storz 2023 is the loophole-free superconducting successor | CHSH with Josephson phase qubits, detection loophole closed  | value-verified | 1 |
| proposed | PhysProof.Validation.hom_bosonic_ideal_matches_derived | genuine | HOM: ideal visibility 1 (derived), classical ceiling 1/2 (derived) | Validation/QuantumInfo/HOMDipTest.lean: hom_dip_hom_1987 (0.83 ± 0.05) | Quantum-dot single-photon source indistinguishability (Somas | value-verified | 2 |
| proposed | PhysProof.Validation.g2_fock_one_eq_zero | genuine | HBT: single-photon Fock state has g²(0) = 0 (derived); thermal 2 and c | Validation/QuantumInfo/HBTCoherenceTest.lean: beveratos_2002_nv_g2_zer | Quantum-dot single-photon purity g²(0) (Somaschi 2016) | value-verified | 1 |
| proposed | PhysProof.Quantum.MerminGHZ.norm_merminOp_eq_four | genuine | Mermin ceiling 4 / LHV 2 (the DiCarlo witness is a different functiona | none | Three-qubit GHZ in a superconducting circuit, Mermin-product | value-verified | 3 |
| existing | PhysProof.sorkin_third_order_vanishes | genuine | third-order term of the Born quadratic form vanishes for amplitudes th | Validation/QuantumInfo/SorkinThreeSlitTest.lean: third_order_interfere |  | unverified | 3 |
| proposed | PhysProof.Quantum.MerminGHZ.mermin_all_versus_nothing | genuine | Peres–Mermin square witness χ_KS = 6 (QM, all states) vs non-contextua | none (no contextuality node in Validation/) | State-independent contextuality with single photons, 20 stat | value-verified | 2 |
| proposed | PhysProof.Quantum.MerminGHZ.mermin_lhv_le_two | genuine | deterministic ±1 enumeration bounds (the Leggett–Garg K ≤ 1 bound is t | none (no Leggett–Garg node in Validation/) | Leggett–Garg violation with single atoms in a quantum walk,  | value-verified | 2 |

### spectral_atomic (59 findings)

| kind | repo decl | theorem kind | physical claim | existing coverage | proposed experiment | evidence | P |
|---|---|---|---|---|---|---|---|
| existing | PhysProof.hydrogen_1s_2s | def | Hydrogen 1S–2S two-photon hyperfine-centroid frequency = 2 466 061 413 | Validation/ParticlePhysics/SpectralTest.lean: hydrogen_1s_2s; Foundati |  | value-verified | 3 |
| existing | PhysProof.rydbergFrequency | def | R∞c = 3 289 841 960 250 800 ± 6400 Hz (CODATA 2018 concise form 3.289  | Validation/ParticlePhysics/SpectralTest.lean: rydbergFrequency; Spectr |  | source-inspected | 3 |
| existing | PhysProof.rydberg_constant | def | R∞ = 10 973 731.568 157(12) m⁻¹ (CODATA 2022) | Validation/FundamentalConstantsTest.lean: rydberg_constant (rydberg_co |  | value-verified | 3 |
| existing | PhysProof.alpha_inverse_codata2022 | def | α⁻¹ = 137.035 999 177(21) (CODATA 2022); 3.1σ above CODATA 2018 (alpha | Validation/FundamentalConstantsTest.lean: alpha_inverse_codata2022, al |  | value-verified | 3 |
| existing | PhysProof.proton_electron_mass_ratio | def | m_p/m_e = 1836.152 673 426(32) (CODATA 2022); drives reducedMassPredic | FundamentalConstantsTest: proton_electron_mass_ratio, mass_ratio_consi |  | value-verified | 3 |
| existing | PhysProof.proton_charge_radius | def | r_p = 0.84075(64) fm (CODATA 2022) | FundamentalConstantsTest: proton_charge_radius, proton_charge_radius_c |  | value-verified | 2 |
| existing | PhysProof.gravitational_constant_scaled | def | G = 6.674 30(15)e-11 m³ kg⁻¹ s⁻² (CODATA 2022), encoded as 6.67430 ± 0 | FundamentalConstantsTest: gravitational_constant_scaled, gravitational |  | value-verified | 3 |
| existing | PhysProof.sin2_theta_w | def | sin²θ̂_W(M_Z) (MS-bar) = 0.23129(4) (PDG 2024) | FundamentalConstantsTest: sin2_theta_w, sin2_theta_w_consistent, sin2_ |  | value-verified | 3 |
| existing | PhysProof.electron_mass_mev | def | m_e c² = 0.510 998 950 69(16) MeV (CODATA 2022) | ParticleZooTest: electron_mass_mev, electron_mass_consistent; Fundamen |  | value-verified | 2 |
| existing | PhysProof.proton_mass_mev | def | m_p c² = 938.272 089 43(29) MeV (CODATA 2022) | ParticleZooTest: proton_mass_mev, proton_mass_consistent; FundamentalC |  | value-verified | 3 |
| existing | PhysProof.neutron_mass_mev | def | m_n c² = 939.565 421 94(48) MeV (CODATA 2022) | ParticleZooTest: neutron_mass_mev |  | value-verified | 3 |
| existing | PhysProof.muon_mass_mev | def | m_μ c² = 105.658 3755(23) MeV (PDG 2024 = CODATA 2022) | ParticleZooTest: muon_mass_mev, muon_mass_consistent |  | value-verified | 3 |
| existing | PhysProof.tau_lepton_mass | def | m_τ = 1776.93(9) MeV | ParticleZooTest: tau_lepton_mass |  | value-verified | 3 |
| existing | PhysProof.pion_charged_mass | def | m_π± = 139.57039(18) MeV (S=1.8) | ParticleZooTest: pion_charged_mass |  | value-verified | 3 |
| existing | PhysProof.pion_neutral_mass | def | m_π⁰ = 134.9768(5) MeV (S=1.1) | ParticleZooTest: pion_neutral_mass |  | value-verified | 3 |
| existing | PhysProof.kaon_charged_mass | def | m_K± = 493.677(13) MeV (S=2.4) | ParticleZooTest: kaon_charged_mass |  | value-verified | 3 |
| existing | PhysProof.jpsi_mass | def | m_J/ψ = 3096.900(6) MeV | ParticleZooTest: jpsi_mass |  | value-verified | 3 |
| existing | PhysProof.upsilon_mass | def | m_Υ(1S) = 9460.40(10) MeV | ParticleZooTest: upsilon_mass |  | value-verified | 3 |
| existing | PhysProof.neutron_lifetime | def | τ_n = 878.4(5) s (S=1.8) | ParticleZooTest: neutron_lifetime |  | value-verified | 3 |
| existing | PhysProof.muon_lifetime_us | def | τ_μ = 2.196 9811(22) μs | ParticleZooTest: muon_lifetime_us |  | value-verified | 3 |
| existing | PhysProof.electron_ae_measured | def | a_e = 0.001 159 652 180 59(13) (Fan 2023); one-loop α/(2π) at CODATA-2 | ElectronGMinus2Test: electron_ae_measured, electron_ae_qed_tension (>3 |  | value-verified | 3 |
| existing | PhysProof.electron_ae_qed | def | a_e(QED, 10th order, Cs-α input) = 0.001 159 652 181 61(23) (Aoyama–Ki | ElectronGMinus2Test: electron_ae_qed, electron_ae_qed_tension, electro |  | source-inspected | 3 |
| existing | PhysProof.muon_amu_fnal | def | a_μ = 116 592 059(22)e-11, labelled 'Fermilab 2023' | MuonGMinus2Test: muon_amu_fnal, muon_gminus2_tension, muon_gminus2_fiv |  | value-verified | 2 |
| existing | PhysProof.muon_amu_sm | def | a_μ^SM = 116 591 810(43)e-11 (2020 Theory Initiative White Paper, data | MuonGMinus2Test: muon_amu_sm, muon_amu_sm_consistent_with_qed_band |  | value-verified | 2 |
| existing | PhysProof.lamb_shift_2s_2p | def | Hydrogen n=2 Lamb shift S(2S½−2P½) = 1057.845(9) MHz (Lundeen & Pipkin | LambShiftTest: lamb_shift_2s_2p, lamb_shift_positive, lamb_shift_consi |  | value-verified | 2 |
| existing | PhysProof.lamb_shift_qed_prediction | def | QED 2S–2P Lamb shift = 1057.833(4) MHz (Eides, Grotch & Shelyuto 2001) | LambShiftTest: lamb_shift_qed_prediction, lambShiftQedPredictionTest_c |  | source-inspected | 3 |
| existing | PhysProof.hydrogen_ionization_nist | def | H I ionization energy 13.598 434 599 702(12) eV; sandwiched between th | HydrogenSpectrumTest: hydrogen_ionization_nist, hydrogenIonizationRedu |  | value-verified | 3 |
| existing | PhysProof.hydrogen_ground_state_energy | def | Bohr-model derived records (ground state −13.6057 eV, Lyman-α 10.20427 | HydrogenSpectrumTest: hydrogen_ground_state_matches_derived, hydrogen_ |  | source-inspected | 3 |
| existing | PhysProof.rydbergEnergy_derived_eV | genuine | Ry = α²·m_ec²/2 computed from alpha_inverse_codata2022 and electron_ma | FundamentalConstantsTest: rydbergEnergy_derived_consistent; SpectralTe |  | source-inspected | 3 |
| existing | PhysProof.stones_theorem_unconditional | genuine | Self-adjoint operators on a complex Hilbert space ↔ strongly continuou |  |  | unverified | 3 |
| existing | PhysProof.spectral_gap_implies_exponential_decay | specified | ‖⟨AB⟩_c‖ ≤ ‖A‖‖B‖·exp(−Δ·d) for spatially separated observables in a g |  |  | unverified | 3 |
| existing | PhysProof.exponential_decay_implies_spectral_gap | specified | If all spatially separated connected correlations decay as exp(−d/ξ) a |  |  | source-inspected | 3 |
| existing | PhysProof.perronFrobenius_gap | specified | Compact positive self-adjoint T: every eigenvalue of an eigenvector or |  |  | source-inspected | 3 |
| existing | PhysProof.diagPVM_hasMassGap | genuine | A bounded diagonal operator whose real symbol avoids (0,Δ) and has mas | ConstructiveQFTTest: massGap_2D_SUN (Migdal 1975 2D YM, uncertainty 0  |  | source-inspected | 3 |
| existing | PhysProof.bisectLimit_is_eigenvalue_of_sturm | genuine | For a rational Hermitian matrix with a Sturm-valid minor sequence, the |  |  | unverified | 3 |
| existing | PhysProof.dirichlet_mode_quantized | genuine | Every nontrivial C² solution of f'' = −k²f with f(0)=f(L)=0 has k·L =  |  |  | source-inspected | 3 |
| existing | PhysProof.PhysConst.hbar | def | ℏ, c, G, e, k_B are Quantity.ofReal _ 1 (natural units); only positivi | SpectralTest: eOverH_HzPerEV, eOverH_josephson_exact_wire; HydrogenSpe |  | source-inspected | 3 |
| existing | PhysProof.qhe_alpha_inverse | def | α⁻¹ = 137.035 999 084(21) labelled 'CODATA 2018, Morel et al., Nature  | CasimirQHETest: qhe_alpha_inverse |  | value-verified | 2 |
| derivable | PhysProof.hydrogen_ionization_dirac_sandwich | genuine | E_NIST(ionization) lies strictly between the reduced-mass Bohr rung an | HydrogenSpectrumTest: hydrogen_ionization_dirac_sandwich names '≈ 8.17 | Hydrogen 1S Lamb shift, optical (Berkeland, Hinds & Boshier  | value-verified | 1 |
| derivable | PhysProof.rydbergTransition | def | Rydberg n⁻² law: ν(n₁→n₂) = R·(1/n₁² − 1/n₂²); hence ν(1S–3S)/ν(1S–2S) |  | Hydrogen 1S–3S frequency-comb two-photon spectroscopy (Grini | value-verified | 1 |
| derivable | PhysProof.rydbergTransition | def | ν(2S–4P centroid) = R·(1/4 − 1/16) = (3/16)R; ratio to 1S–2S = 1/4 exa |  | Hydrogen 2S–4P centroid (Beyer 2017) | value-verified | 1 |
| derivable | PhysProof.rydbergTransition | def | ν(2S–8D) = R·(1/4 − 1/64) = (15/64)R; ratio to 1S–2S = 5/16 |  | Hydrogen 2S½–8D5/2 (Brandt 2022) | source-inspected | 1 |
| derivable | PhysProof.reducedMassPrediction_1s_2s | def | Reduced-mass Bohr 1S–2S: (3/4)R∞c·m_N/(m_N+m_e); the H–D isotope shift |  | H–D 1S–2S isotope shift (Parthey 2010) | value-verified | 1 |
| derivable | PhysProof.transition_1s_2s_fraction | genuine | ν(1S–2S) = (3/4)·R for any n⁻² ladder (docstring names positronium); w |  | Positronium 1³S₁–2³S₁ interval, cw two-photon (Fee 1993) | value-verified | 1 |
| derivable | PhysProof.reducedMassPrediction_1s_2s | def | Reduced-mass Bohr 1S–2S with the muon as nucleus: (3/4)R∞c·m_μ/(m_μ+m_ |  | Muonium 1S–2S interval, Doppler-free two-photon (Meyer 2000) | value-verified | 1 |
| proposed | PhysProof.lamb_shift_2s_2p | def | Hydrogen n=2 Lamb shift (modern): refresh of the 1981 record; the file | LambShiftTest: lamb_shift_2s_2p (1981) | H 2S½–2P½ Lamb shift via frequency-offset separated oscillat | value-verified | 2 |
| proposed | PhysProof.proton_charge_radius | def | r_p = 0.84075(64) fm (CODATA 2022) — the node's band [0.82,0.88] canno | FundamentalConstantsTest: proton_charge_radius | Muonic-hydrogen 2S–2P Lamb shift → r_p (CREMA, Antognini 201 | value-verified | 2 |
| proposed | PhysProof.rydberg_constant | def | R∞ (CODATA 2022) = 10 973 731.568 157(12) m⁻¹; independent single-expe | FundamentalConstantsTest: rydberg_constant; SpectralTest: rydberg_mInv | R∞ from H 2S–4P (Beyer 2017) | value-verified | 2 |
| proposed | PhysProof.alpha_inverse_codata2022 | def | α⁻¹ (CODATA 2022) = 137.035 999 177(21); its three direct inputs disag | FundamentalConstantsTest: alpha_inverse_codata2022/2018, alpha_codata_ | α⁻¹ from electron g−2 + 10th-order QED (Fan 2023) | value-verified | 2 |
| derivable | PhysProof.muon_gminus2_tension | genuine | SM (WP2020) and 'FNAL 2023' 1σ intervals are disjoint; muon_gminus2_fi | MuonGMinus2Test: muon_amu_fnal (2023 WA), muon_amu_sm (WP2020) | Muon g−2 final result, Runs 1–6 (Fermilab 2025) | value-verified | 1 |
| derivable | PhysProof.rydberg_mInverse_c_exact_gap | genuine | rydbergFrequency (2018) − rydberg_constant(2022)·c = 818.440094 Hz exa | SpectralTest: rydbergFrequency (2018), rydberg_mInverse_c_exact_gap | R∞c, CODATA 2022 (companion to the 2018 record) | value-verified | 2 |
| derivable | PhysProof.rydbergEnergy_derived_eV | genuine | Ry = α²·m_ec²/2 ⇒ at fixed R∞ (shift 0.3 ppt between adjustments) the  | FundamentalConstantsTest: alpha_codata_shift_detected, alpha_codata_sh | m_ec², CODATA 2018 (the pre-shift value) | value-verified | 1 |
| derivable | PhysProof.proton_mass_chain_exact_gap | genuine | (m_p/m_e)·m_e − m_p = −2.7e-9 MeV exactly across three CODATA-2022 lit | FundamentalConstantsTest: proton_mass_chain_exact_gap, proton_mass_cha | m_pc², CODATA 2018 (pre-shift value) | value-verified | 1 |
| proposed | PhysProof.alpha_codata_shift_detected | genuine | (lead) constancy of α in time — the repo has NO statement about dα/dt; |  | Al⁺/Hg⁺ optical-clock ratio and α-drift bound (Rosenband 200 | value-verified | 3 |
| proposed | PhysProof.StronglyContUnitaryGroup | def | (lead) unitary one-parameter group — the closed-system idealisation wh |  | Single ¹⁷¹Yb⁺ qubit, coherence time > 1 h (Wang 2021) | unverified | 3 |
| proposed | PhysProof.spectral_gap_implies_exponential_decay | specified | (lead) Haldane gap ↔ finite T=0 correlation length in a spin-1 chain |  | NENP triplet gaps and correlation lengths, INS (Regnault 199 | unverified | 3 |
| proposed | PhysProof.rydbergTransition | def | (lead) muonium ground-state hyperfine interval — Fermi contact formula |  | Muonium 1S hyperfine interval (Liu 1999, LAMPF) | value-verified | 3 |
| proposed | PhysProof.lamb_shift_2s_2p | def | (lead) muonic-hydrogen 2S–2P Lamb shift — the 'other side' of the prot |  | μp 2S½(F=1)–2P3/2(F=2) transition (Pohl 2010) | value-verified | 3 |
| proposed | PhysProof.Dimension.frequency | def | (lead) the SI second: Δν_Cs = 9 192 631 770 Hz exactly — every frequen | SpectralTest: Dimension.frequency tags on rydbergFrequency / hydrogen_ | Caesium-133 ground-state hyperfine transition (SI definition | unverified | 3 |

## Unresolved citations (leads, never data)

- condensed_thermo_compute: Nb critical temperature — PDG/CRC Handbook (no DOI) (ledger-condensed_thermo_compute.jsonl)
- gravity_cosmology: GW150914 component and remnant masses (LIGO 2016) — 10.1103/PhysRevLett.116.061102 (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: EHT black-hole masses used as Bekenstein-side witnesses (Sgr A* 2022, M87* 2019) — 10.3847/2041-8213/ac6674 (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: Barbero-Immirzi calibration (Meissner 2004 puncture counting) and the implied area gap 4 sqrt(3) pi gamma — 10.1088/0264-9381/21/22/015 (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: Bose et al. 2017 BMV proposal design parameters (not performed) — 10.1103/PhysRevLett.119.240401 (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: SH0ES 2022 vs Planck 2018 H_0 — 10.3847/2041-8213/ac5c5b (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: Primordial lithium-7 (Spite plateau) vs SBBN prediction — 10.1051/0004-6361/200913282 (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: Mercury gravitoelectric perihelion term, MESSENGER-fitted PPN ephemeris (Park et al. 2017, Table 3) — 10.3847/1538-3881/aa5be2 (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: EHT ring diameters: M87* 2017 (42 +/- 3 uas), Sgr A* 2022 (51.8 +/- 2.3 uas) — 10.3847/2041-8213/ac6674 (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: COW neutron gravitational phase, measured/EP-predicted — 10.1103/PhysRevA.56.1767 (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- gravity_cosmology: None — None (ledger-gravity_cosmology.jsonl)
- particle_qft: No experiment: 2D Yang-Mills is a toy model; the two YAML rows are self-checks (SU(2),g=1 -> 1; SU(3),g=1 -> 3/2) with uncertainty 0 — 10.1016/0370-2693(75)90587-6 (ledger-particle_qft.jsonl)
- particle_qft: No quantitative experiment: Unruh temperature T = a hbar/(2 pi c k_B) and Reeh-Schlieder/entanglement-of-vacuum effects have no published value-with-uncertainty measurement at the required level; analogue-Unruh claims are qualitative — none proposed (ledger-particle_qft.jsonl)
- particle_qft: Not experimentally testable (a theorem about the decision problem, not about any physical system) — 10.1038/nature16059 (ledger-particle_qft.jsonl)
- quantum_info: Classical information per qubit preparation (Holevo bound) — repo record — 10.1103/PhysRevLett.121.020503 (ledger-quantum_info.jsonl)
- quantum_info: none — no numeric Born-rule exponent test is in the repo — None (ledger-quantum_info.jsonl)
- quantum_info: none — asymptotic statement with no rate — None (ledger-quantum_info.jsonl)
- quantum_info: none directly; HeisenbergMetrologyTest tests GLM SQL/HL ratios, not Robertson — None (ledger-quantum_info.jsonl)
- quantum_info: none — None (ledger-quantum_info.jsonl)
- quantum_info: On-chip HOM visibility (Lang 2022, Optics Express) — 10.1364/OE.462442 (ledger-quantum_info.jsonl)
- quantum_info: none — None (ledger-quantum_info.jsonl)
- quantum_info: none — None (ledger-quantum_info.jsonl)
- spectral_atomic: (none) —  (ledger-spectral_atomic.jsonl)
- spectral_atomic: (none) —  (ledger-spectral_atomic.jsonl)
- spectral_atomic: (none — toy models by design) —  (ledger-spectral_atomic.jsonl)
- spectral_atomic: (none researched) —  (ledger-spectral_atomic.jsonl)
- spectral_atomic: (none — the SI-exact digit strings live in Validation: eOverH_HzPerEV, hcOverE_eVnm, josephsonConstantGHzPerVolt) —  (ledger-spectral_atomic.jsonl)
- spectral_atomic: Caesium-133 ground-state hyperfine transition (SI definition, exact) — BIPM, The International System of Units (SI), 9th edition (2019) (ledger-spectral_atomic.jsonl)

## Findings that flag something in the repo as wrong or suspicious

- **SprinklingExpectedCountHolds.placeholder** (axiom_coverage): The Sprinkling.lean docstring itself records that “No lock is possible against this theorem — its statement is an opaque placeholder Prop” and that MyrheimMeyerTest uses a DIFFERENT (chain-abundance) estimator (1/4 at d=2, 1/60 at d=4) from the ordering-fraction f(d) (1/4, 1/20) described here. The 
- **MyrheimMeyerDimensionHolds.placeholder** (axiom_coverage): The Sprinkling.lean docstring itself records that “No lock is possible against this theorem — its statement is an opaque placeholder Prop” and that MyrheimMeyerTest uses a DIFFERENT (chain-abundance) estimator (1/4 at d=2, 1/60 at d=4) from the ordering-fraction f(d) (1/4, 1/20) described here. The 
- **MyrheimMeyer2dHolds.placeholder** (axiom_coverage): The Sprinkling.lean docstring itself records that “No lock is possible against this theorem — its statement is an opaque placeholder Prop” and that MyrheimMeyerTest uses a DIFFERENT (chain-abundance) estimator (1/4 at d=2, 1/60 at d=4) from the ordering-fraction f(d) (1/4, 1/20) described here. The 
- **GWSpeedTest** (axiom_coverage): No in-house theorem derives v_gw = c (grep: nothing in Physics/ or Foundations/ states a GW speed), so any tighter band is asserted. Honest alternative: keep the band and add the exact-point theorem `(1:ℝ) ∈ gw_speed_ratio.interval` plus a `theory_point_is_one` lock; the content is GR’s point predic
- **Biosphere_Below_Sun_Compute_Ceiling** (axiom_coverage): Classify as an inequality test; the detector’s margin rule is the wrong instrument for one-sided ceilings. 
- **biosphere_consistent_below_sun_ceiling** (axiom_coverage): Classify as an inequality test; the detector’s margin rule is the wrong instrument for one-sided ceilings. 
- **z_mass_mutant** (axiom_coverage): None of the five is a bare YAML flag: each carries a kernel-checked ¬consistentWith theorem at the cited line. A control: the deliberately wrong Z mass (100 GeV) is kernel-rejected. Genuine negation; the YAML pass:false is backed.
- **PhysProof.Foundations.Awareness.Core** (axiom_coverage):  LOOKS WRONG (vacuity smell): awareness_A1_witness_length records the EMPTY code word (0 characters, uncertainty 0) against band [0, 1000]; the docstring says “any non-negative length suffices”, so this row can never fail — a NON-DISCRIMINATING self-test that the slack detector classes UNDEFINED_ZER
- **PhysProof.bcsGapRatio_mem_band** (condensed_thermo_compute): DEFECT: the DOI on bcs_gap_ratio resolves to a 1961 polynomial-zeros paper, not Townsend & Sutton. The real Townsend & Sutton paper is Phys. Rev. 128, 591 (1962), DOI 10.1103/PhysRev.128.591 (Crossref-resolved title: 'Investigation by Electron Tunneling of the Superconducting Energy Gaps in Nb, Ta, 
- **PhysProof.szilard_ceiling_matches_derived** (condensed_thermo_compute): DEFECT (wrong quantity): Toyabe's 0.28 is the information-to-energy CONVERSION EFFICIENCY ⟨ΔF − W⟩/(kT·I) = 28%, a dimensionless ratio of gain to the information bound — NOT W_ext/kT as the row's unit string says. The extracted free energy per cycle is 0.062 kT (I = 0.22 nats, p = 0.059). Comparing 
- **PhysProof.szilard_ceiling_matches_derived** (condensed_thermo_compute): NB the coordinator brief's guess 'PRL 121, 020601' is wrong — it is PRL 120, 020601. Value null (figure-only). Lead. 
- **PhysProof.bennett_reversibility** (condensed_thermo_compute): LOOKS WRONG by the honest-count framework: a vacuous existential presented as 'Bennett's reversibility theorem'; no experiment can bear on it. Reversible-logic demonstrations (adiabatic/reversible CMOS, sub-kT gates) would need a theorem with computational content (Bennett's forward-copy-reverse on 
- **PhysProof.gravitonDispersion_massless** (gravity_cosmology): DEFECT: the encoded 1.3e-23 is NOT the cited paper's number. The GWTC-2 paper's current abstract reads 3.09e-23 (after the 2025 erratum); the GWTC-3 tests-of-GR paper (arXiv 2112.06861, PRD 112, 084080 (2025)) currently reads 2.42e-23. A faithful encoding of either allowed region ([0, 3.09] or [0, 2
- **PhysProof.Pregeometry.MyrheimMeyerDimensionHolds.placeholder** (gravity_cosmology): placeholder axiom (opaque Prop + named .placeholder axiom, level 4 in .axiom-stratification.json unless noted): an experiment COVERS it, it never retires it (docs/AXIOM-LEDGER.md section 4); retirement needs the in-house construction named in the module docstring. Covering observation: EXISTING but 
- **PhysProof.higgsVev_derived / higgs_vev_matches_derived / higgs_quartic_lambda_derived** (particle_qft): DEFECT (citation mismatch): higgs_mass_combined carries value 125.25 +- 0.17 GeV with source 'ATLAS & CMS Collaborations, Nature 607, 52-59 (2022)' and DOI 10.1038/s41586-022-04893-w. That DOI resolves to the ATLAS-only paper 'A detailed map of Higgs boson interactions by the ATLAS experiment ten ye
- **PhysProof.top_yukawa_matches_derived_via_fermi / topYukawaSq_derived** (particle_qft): TWO CITATION DEFECTS. (1) top_mass_cms: labelled 'CMS Collaboration, Phys. Rev. Lett. 132, 252001 (2024)', DOI 10.1103/PhysRevLett.132.252001 -- that DOI does NOT resolve (Crossref 404 twice; DOI handle API responseCode 100). The value 172.52 +- 0.33 GeV is the joint ATLAS+CMS combination, Phys. Rev
- **PhysProof.QuantumDarwinism.objectivity_geometrically_bounded** (quantum_info): MISMATCH of what is tested vs what is proved: the Chen 2019 node validates entanglement class of the branching state, while ObjectivityBound/Redundancy prove statements about I(S:F), minSufficientFraction and R_δ. The repo's BroadcastCircuit (ghz_system_entropy_from_circuit) and ghz_model_plateau_ra
- **PhysProof.chsh_inequality** (quantum_info): no uncertainty on J in the text; wrong inequality form for the repo theorem Lead.
- **PhysProof.rydberg_constant** (spectral_atomic): HYGIENE: dimension := Dimension.dimensionless with comment 'encoded as pure number in m^{-1}'. The Units.lean algebra supports -Dimension.length_ (inverse length) — the tag is wrong, not merely coarse. Same defect on proton_charge_radius ('in fm') and gravitational_constant_scaled. Value and uncerta
- **PhysProof.qhe_alpha_inverse** (spectral_atomic): HYGIENE (outside my file scope but inside the α story): the value/uncertainty pair is the CODATA-2018 adjustment (137.035 999 084(21)) while the DOI and source string are Morel 2020, whose own value is 137.035 999 206(11) — 5.4σ away from the number the record carries. The s903 'DOI wearing the wron
- **PhysProof.rydbergEnergy_derived_eV** (spectral_atomic): A derived consistency lock across two adjustments, not a laboratory measurement of m_e; its content is that the s738 '0.07σ agreement' remark was measured against a wrong error bar and the real 3.1σ move is fully explained by α. Same construction gives m_p(2022) from the mass ratio (938.272 089 427 

