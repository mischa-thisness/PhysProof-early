# Ledger narrative — gravity_cosmology (research agent C, session 921, 2026-10-07)

Companion to `ledger-gravity_cosmology.jsonl` (80 lines: 67 existing-coverage, 10 proposed, 3 derivable; evidence grades: 18 value-verified, 15 source-inspected, 47 unverified — the last are mostly existing benchmark rows whose citations I did not re-resolve this session, graded honestly as such, plus the 44 placeholder-axiom lines that carry no experiment). Schema and vocabulary per `AGENT-BRIEF.md`. No Lean file was edited, no `lake`/`make` run, no event emitted.

## 1. Modules read (statements, not docstrings)

| Module | theorems | defs | axioms | Measurements | measurable content |
|---|---|---|---|---|---|
| `Foundations/Holography/AreaTheorem.lean` | 11 | 1 | 0 | 0 | GW150914 area theorem (covered, derived at Schwarzschild order) |
| `Foundations/Holography/AreaTheoremGW250114.lean` | 7 | 1 | 0 | 0 | GW250114 area theorem (covered; DOI defect) |
| `Foundations/Holography/BekensteinBousso.lean` | 15 | 6 | 0 | 0 | Triangle/Tetrahedron over existing Measurements (covered) |
| `Foundations/Pregeometry/BenincasaDowkerAction.lean` | 3 | 9 | 1 | 0 | placeholder axioms / structure only |
| `Foundations/Pregeometry/CausalDynamicalTriangulations.lean` | 5 | 4 | 2 | 0 | 2 placeholder axioms (CDT numbers proposed) |
| `Foundations/Pregeometry/CausalSet.lean` | 15 | 7 | 2 | 0 | 2 axioms (Bekenstein on causets covered indirectly) |
| `Foundations/Pregeometry/ClassicalSequentialGrowth.lean` | 4 | 2 | 1 | 0 | placeholder axioms / structure only |
| `Foundations/Pregeometry/DimensionalEmergence.lean` | 7 | 3 | 3 | 0 | spectralDimension def; 3 placeholder axioms (CDT numbers proposed) |
| `Foundations/Pregeometry/FaithfulEmbedding.lean` | 12 | 6 | 3 | 0 | placeholder axioms / structure only |
| `Foundations/Pregeometry/ReggeCalculus.lean` | 12 | 8 | 2 | 0 | placeholder axioms / structure only |
| `Foundations/Pregeometry/SpinNetwork.lean` | 9 | 5 | 3 | 0 | area gap 8 pi gamma l_P^2 sqrt(3/4) (covered by LQG self-measurements); 3 placeholder axioms |
| `Foundations/Pregeometry/SpinfoamModel.lean` | 9 | 5 | 7 | 0 | placeholder axioms / structure only |
| `Foundations/Pregeometry/Sprinkling.lean` | 9 | 2 | 3 | 0 | 3 placeholder axioms (Myrheim-Meyer estimator mismatch noted) |
| `Foundations/Pregeometry/TensorNetwork.lean` | 7 | 5 | 3 | 0 | placeholder axioms / structure only |
| `Foundations/Pregeometry/Triangle.lean` | 14 | 2 | 0 | 0 | minimum-quantum >= 1 over existing Measurements |
| `Physics/Cosmology/CyclicUniverse/BoltzmannBrainBound.lean` | 2 | 0 | 0 | 0 | 10^10 < e^(10^66) window; capstone conjunction |
| `Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean` | 12 | 5 | 0 | 0 | none (coarse-graining algebra) |
| `Physics/Cosmology/CyclicUniverse/CommensurabilityOrigin.lean` | 5 | 1 | 0 | 0 | none (rational-ratio spectra) |
| `Physics/Cosmology/CyclicUniverse/DeSitterConstraints.lean` | 11 | 8 | 0 | 0 | S = 3pi/(G Lambda), T = H/2pi (covered, derived) |
| `Physics/Cosmology/CyclicUniverse/FineTuning.lean` | 4 | 1 | 0 | 0 | Boltzmann-brain count N = Gamma T V (parametric, no datum) |
| `Physics/Cosmology/CyclicUniverse/Periodicity.lean` | 7 | 0 | 0 | 0 | none |
| `Physics/Cosmology/CyclicUniverse/Spectrum.lean` | 2 | 3 | 0 | 0 | none |
| `Physics/Cosmology/CyclicUniverse/TimeSymmetry.lean` | 4 | 0 | 0 | 0 | none |
| `Physics/Quantum/JacobsonDerivation.lean` | 23 | 12 | 2 | 0 | Einstein eqs from Clausius (conclusion covered by PPN/GW rows; premise uncovered); 1 placeholder axiom |
| `Physics/Quantum/WheelerDeWitt.lean` | 7 | 3 | 3 | 0 | a_turn^2 = 3/Lambda; 3 placeholder axioms |
| `Targets/HolographicEntropy.lean` | 11 | 2 | 4 | 0 | RT entropy A/4G; 4 placeholder axioms (Bousso / bit-count covered by Egan-Lineweaver) |
| `Targets/PregeometryTarget.lean` | 19 | 0 | 6 | 0 | 6 placeholder axioms (GeometryToGravity covered by GR tests) |
| `Validation/CosmologyGravity/BBNDeuteriumTest.lean` | 15 | 7 | 0 | 7 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/BlackHoleShadowTest.lean` | 19 | 4 | 0 | 3 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/BlackHoleTest.lean` | 13 | 4 | 0 | 3 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/CMBTest.lean` | 15 | 4 | 0 | 4 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/ClassicalAndPTATest.lean` | 14 | 10 | 0 | 3 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/CyclicUniverseTest.lean` | 23 | 9 | 0 | 3 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/GW250114RingdownTest.lean` | 10 | 7 | 0 | 7 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/GravitationalWaveTest.lean` | 15 | 8 | 0 | 8 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/HawkingRadiatedEnergy.lean` | 4 | 1 | 0 | 0 | placeholder axioms / structure only |
| `Validation/CosmologyGravity/NeutronInterferometryTest.lean` | 5 | 1 | 0 | 1 | Validation file — Measurements listed in section 2 |
| `Validation/CosmologyGravity/PrecisionGRTest.lean` | 18 | 4 | 0 | 4 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/BekensteinTest.lean` | 17 | 5 | 0 | 2 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/BenincasaDowkerTest.lean` | 14 | 4 | 0 | 4 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/BoussoBoundTest.lean` | 23 | 4 | 0 | 4 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/GravEntanglementTest.lean` | 15 | 6 | 0 | 4 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/GravitonDispersionTest.lean` | 12 | 3 | 0 | 2 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/ImmirziBarberoTest.lean` | 11 | 2 | 0 | 2 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean` | 14 | 3 | 0 | 3 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/LorentzViolationGRBTest.lean` | 13 | 5 | 0 | 4 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean` | 37 | 3 | 0 | 3 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/MyrheimMeyerTest.lean` | 22 | 4 | 0 | 3 | Validation file — Measurements listed in section 2 |
| `Validation/QuantumGravity/SpinNetworkTest.lean` | 14 | 3 | 0 | 3 | Validation file — Measurements listed in section 2 |

Not ledgered: `Geometry/FiberBundle/**` (32 files, gauge-connection mathematics — no gravitational observable) and `Geometry/Riemannian/HodgeStar.lean` (no measurable content). The brief's '68 level-4 placeholder axioms' is the repo-wide level-4 count in `.axiom-stratification.json`; in scope there are 43 level-4 + 1 level-3 (`order_plus_number_eq_geometry`) = 44, each with its own ledger line.

## 2. Coverage map (declaration -> existing -> proposed)

| Declaration (file:line) | Existing Validation coverage | Proposed (verified) | Bound derivable from |
|---|---|---|---|
| `Holography.gw150914_final_area_exceeds_initial_sum` (AreaTheorem.lean:177) | GravitationalWaveTest: gw150914_* masses; gw150914_area_increase_1sigma | lead: Isi 2021 PRL 127 011103 (97% prob., no sigma) | already derived (`gw150914_horizon_area_theorem_matches_derived` on `schwarzschildHorizonArea`) |
| `Holography.gw250114_final_area_exceeds_initial` (AreaTheoremGW250114.lean:157) | GravitationalWaveTest: gw250114_initial_total_area, gw250114_final_area (DOI 404 — repair) | **P1 derivable**: initial area from abstract masses 33.6/32.2 M_sun -> 237 372 km^2 (Kerr floor 233 290) | `schwarzschildHorizonArea` + GM_sun/c^2 = 1.476625 km |
| `bekenstein_saturation`, `bekensteinHawking_eq_area_div_four` (BekensteinTest.lean:224/210) | BekensteinTest: sgrA_mass, m87_mass; BoussoBoundTest: saturation ratio (derived) | — | already derived (algebra) |
| `DeSitterPatch.entropy_eq_via_Lambda` (DeSitterConstraints.lean:128) | CyclicUniverseTest: de_sitter_entropy_log10 (derived); BoussoBoundTest: cosmic_horizon_bousso_bound_log10 (derived), universe_entropy_egan_lineweaver_log10 (value-verified) | — | already derived (`dS_entropy_measured_bracket_tight`) |
| `DeSitterPatch.temperature_eq` (DeSitterConstraints.lean:136) | CyclicUniverseTest: de_sitter_temperature_log10_eV (derived); CMBTest: hubble_planck | — | already derived |
| `measuredLambdaPlanck_flat_LCDM_corner_bracket` (CyclicUniverseTest.lean:619) | CMBTest: hubble_planck, dark_energy_density | lead: Planck Omega_K (not read) | closure identity (not a derivation of the literal) |
| `deSitter_turning_point` (WheelerDeWitt.lean:295) | CyclicUniverseTest: measuredH_bracket | — | `measuredH_bracket` |
| `gravity_is_equation_of_state` / `jacobson_einstein_from_thermodynamics` (JacobsonDerivation.lean:721/619) | PrecisionGRTest: ppn_gamma, ppn_beta, hulse_taylor_ratio, gw_speed_ratio; FundamentalConstantsTest: G | **P2** MICROSCOPE eta(Ti,Pt) = [-1.5 +/- 2.3 +/- 1.5] e-15 (EP premise); **P2** GP-B frame dragging -37.2 +/- 7.2 mas/yr | none (bilinear-form abstraction, fixed Minkowski eta) |
| `Pregeometry.area_gap_pos`, `areaSpectrum_discrete` (SpinNetwork.lean:236/274) | SpinNetworkTest, ImmirziBarberoTest (derived), LoopQuantumCosmologyBounceTest (derived) | — (Planck-scale; no observation) | already derived from Meissner gamma literal |
| `livDispersion_deviation` (LorentzViolationGRBTest.lean:213) | LorentzViolationGRBTest: 4 GRB 221009A nodes (3 mis-sourced) | **P1 derivable**: LHAASO PRL 133 071501: E_QG,1 > 10 E_Pl (95%); **P2** Fermi GRB 090510: E_QG,1 > 7.6 E_Pl | `livDispersion_deviation` (exact E/E_QG lock, mirrors `liv_deviation_at_grb_bound_exact`) |
| `gravitonDispersion_massless` (GravitonDispersionTest.lean:179) | graviton_mass_upper_limit (1.3e-23 — matches no cited abstract) | **P1** GWTC-3 2.42e-23 (PRD 112 084080) / GWTC-2 erratum 3.09e-23 — band [0,2] conflict | GR point only |
| `bmvNewtonianPhase_derived_eq` (GravEntanglementTest.lean:428) | 4 BMV design rows | — (not performed) | already derived |
| `analogHawkingTest_consistent` (GravitonDispersionTest.lean:310) | bec_analog_hawking_agreement_ratio (1.0 +/- 0.4 — not in the paper) | **P2** re-encode as 0.36 m c_out^2 vs predicted 0.25–0.32; **P3** Munoz de Nova 2019 (value in body) | none |
| `hubble_tension_disjoint` (CMBTest.lean:236) | hubble_planck, hubble_shoes | — (correctly a refutation) | n/a |
| `bbn_lithium7_not_consistent_with_sbbn_band` (BBNDeuteriumTest.lean:433) | 7 BBN rows | — (correctly a refutation) | none (F12) |
| `hogan_holographic_noise_model_excluded` (DigitalTest.lean:319) | hogan_holographic_noise_prediction, holometer_null_result | — (4.6 sigma verified; see verdict) | n/a |
| `mercuryGRPrecession_matches_measured` (ClassicalAndPTATest.lean:530) | mercury_perihelion_residual | — (open decision s917, not re-litigated) | cited 1PN formula, rational evaluation |
| `gr_prediction_mem_ppn_beta_interval` (PrecisionGRTest.lean:390) | ppn_beta (value not in cited 2012 paper) | **P2** re-source beta (Hofmann 2010 or Park 2017 fitted beta) | none |
| `hulse_taylor_gr_deviation_eq` (PrecisionGRTest.lean:436) | hulse_taylor_ratio (value-verified) | **P2** double pulsar Kramer 2021: GR validated at 1.3e-4 (95%) | none (F9) |
| `gr_prediction_mem_ppn_gamma_interval` (PrecisionGRTest.lean:384) | ppn_gamma (Cassini) | **P2** GP-B geodetic -6601.8 +/- 18.3 mas/yr (implied gamma 0.9990 +/- 0.0042) | none (K3) |
| `cow_neutron_phase_ep_deficit_falsified` (NeutronInterferometryTest.lean:161) | cow_neutron_phase_ratio | **P2** Galileo redshift: Delva (+0.19 +/- 2.48)e-5, Herrmann (4.5 +/- 3.1)e-5 — needs a one-line redshift def first | none yet |
| `nanoGravGWBTest_consistent` (ClassicalAndPTATest.lean:333) | nanograv_15yr_amplitude (value-verified; 90% CI) | — | none |
| `gw250114_kerr_deviations_all_include_gr_null` (GW250114RingdownTest.lean:408) | 7 ringdown rows (abstract-consistent) | — | none (no Kerr QNM layer) |
| `kerr_shadow_coefficient_in_sqrt27_band`, `m87_ring_bands_backed_by_kerr_thetag` (BlackHoleShadowTest.lean:368/686) | EHT M87* 2017, Sgr A* 2022 rows (Sgr A* derived) | **P1 derivable**: EHT M87* 2018 ring 43.3 +1.5/-3.1 uas (A&A 681 A79) + two-epoch persistence | `kerr_shadow_coefficient_in_sqrt27_band` x `m87_theta_g` |
| `Pregeometry.spectralDimension` + CDT axioms (DimensionalEmergence.lean:149; CDT.lean:298/321) | none | **P2** AJL 2005 D_S(inf) = 4.02 +/- 0.1, D_S(0) = 1.80 +/- 0.25 (computational) | none |
| 44 placeholder axioms (see jsonl) | per line | per line (covers, never retires) | none |

## 3. Gap list

- **Statement-vs-source defects found (most valuable):** (a) `gw250114_*` DOI `10.1103/PhysRevLett.kw5g-d732` returns 404; registered DOI is `10.1103/kw5g-d732`. (b) `graviton_mass_upper_limit` = 1.3e-23 eV/c^2 cites PRD 103 122002 whose current abstract (with the 2025 erratum) reads 3.09e-23; GWTC-3 reads 2.42e-23; a faithful allowed region [0, 3.09] or [0, 2.42] does NOT fit the pre-registered band [0, 2] — the ratchet (`check-bound-widening.py`) will block the honest fix unless SKIP_BOUND_CHECK is used with a journal note. (c) `eqg_lower_bound_linear` (1.2e19 GeV), `grb221009a_time_lag_bound` and `grb221009a_photon_energy_high` (251 TeV) all cite Science adg9328, which contains none of those claims; LHAASO's LIV paper gives E_QG,1 > 10 E_Pl (ten times the encoded value). (d) `bec_analog_hawking_agreement_ratio` 1.0 +/- 0.4 is not in Steinhauer 2016; the paper prints k_B T_H = 0.36 m c_out^2 'slightly above' the predicted 0.25–0.32. (e) `ppn_beta` (4.1 +/- 7.8)e-5 is not printed in the cited Williams-Turyshev-Boggs 2012 paper (abstract and text read); sign unverified.
- **Estimator mismatch:** `MyrheimMeyerDimensionHolds` (pair fraction, 1/20 at d=4) vs the `mm_ratio_dim4 = 1/60` chain-abundance rows — two estimators, one name; Sprinkling.lean already notes no lock is possible.
- **Uncovered physics with clean data available:** no equivalence-principle datum beyond COW's 1% envelope (MICROSCOPE 1e-15 ready); no gravitational-redshift theorem or datum (Galileo alpha ~ 2.5e-5 ready); no frame-dragging datum (GP-B ready); no second binary-pulsar datum (double pulsar ready).
- **Uncovered by construction:** Jacobson's thermodynamic premise, every spinfoam/Regge/Hauptvermutung axiom, LawWithoutLaw, Bootstrap, GravityToMatter, EntanglementIsGeometry — nothing observational exists; these are AXIOM-LEDGER 2a/2c items.
- **Weakly covered:** Bousso bound and universe bit-count (18-dex margin cannot discriminate the 1/4); the LQG area gap (Planck scale; self-measurement only).
- **Degenerate-model trap avoided:** Planck Omega_m + Omega_Lambda = 1 is a tautology of the flat-LambdaCDM fit (Table 2 lists them as exact complements), so it is NOT proposed as a flatness test; the genuine curvature datum (Omega_K) was not read.

## 4. Citations I could not resolve or read

All DOIs/arXiv ids in the jsonl with `resolution: resolved` were resolved (Crossref API or arXiv). Values were transcribed only where marked `value-verified`. The following could not be read (publisher 403/405 on APS, Science, Nature, ADS) and are therefore LEADS only — numbers below are recalled, not transcribed, and must not be encoded without a primary read:

- Pound & Snider, PRL 13, 539 (1964) — title resolved via Crossref; recalled ratio 0.9990 +/- 0.0076 (not read).
- Vessot et al., PRL 45, 2081 (1980) GP-A — title resolved; Herrmann 2018's text restates it as 'within 7 x 10^-5' and alpha_rs < 1.4 x 10^-4 (secondary).
- Pound & Rebka, PRL 4, 337 (1960) — title resolved; ~10% agreement (not read).
- Chou et al., Science 329, 1630 (2010) optical clocks — title resolved (Crossref abstract fragment: 'one meter height difference'); the 33 cm shift (recalled (4.1 +/- 1.6) x 10^-17) not read.
- Takamoto et al., Nature Photonics 14, 411 (2020) Skytree clocks — title resolved; alpha (recalled (1.4 +/- 9.1) x 10^-5) not read.
- Ciufolini & Pavlis, Nature 431, 958 (2004) LAGEOS Lense-Thirring — title resolved; recalled 0.99 +/- 0.05 (+/-10% total) not read; LARES 2019 EPJC blocked by Springer IdP.
- Planck 2018 age of the universe 13.797 +/- 0.023 Gyr (Table 2, not read) — would anchor the 10^10 yr lower edge of `bb_window_nonempty`.
- Kramer 2021: the 1-sigma Pdot ratio literal is in the body; only the abstract's 1.3e-4 (95%) was read.
- Vasileiou 2013: GRB 090510 photon energy (recalled 31 GeV) not read; the E_QG limits were.
- Isi et al. 2021 (GW150914 area law, 97%/95% probability) — resolved and read, but a probability is not a value +/- sigma.
- Reid 2003, Benincasa-Dowker 2010, AJL 2005 'Reconstructing the Universe' — resolved; simulation numbers only in figures (except the AJL spectral-dimension PRL, which was read from the PDF).
- Hyperbolic-lattice AdS/CFT (arXiv 2404.03062) and Verlinde weak-lensing test (Brouwer 2017) — not fetched; qualitative leads for EntanglementIsGeometry / Verlinde axioms.

## 5. Top-10 proposals, ranked by the priority rule

1. P1 — GW250114 DOI repair (`gw250114_initial_total_area`, `gw250114_final_area`) — one-token fix; `10.1103/kw5g-d732` resolves to PRL 135 (2025) with the recorded title; no band change.
2. P1 — GW250114 initial area derived from the abstract masses — `schwarzschildHorizonArea` at m1 = 33.6, m2 = 32.2 M_sun gives 237 372 km^2 (Kerr floor 233 290 at chi = 0.26), inside 240 000 +/- 24 000 — the first derived lock on the GW250114 rows, mirroring `gw150914_horizon_area_theorem_matches_derived`.
3. P1 — LHAASO LIV re-sourcing (`eqg_lower_bound_linear` -> PRL 133 071501, E_QG,1 > 10 E_Pl) — `livDispersion_deviation` makes the deviation at 13 TeV an exact rational (1.3e4/1.22089e20 = 1.065e-16), closing by norm_num like the existing lock; band [1,1000] still contains 122.
4. P1 — EHT M87* 2018 ring 43.3 +1.5/-3.1 uas (A&A 681 A79) — `kerr_shadow_coefficient_in_sqrt27_band` x `m87_theta_g` (3.8) gives 39.5 uas inside both [30,55] and the 2018 1-sigma interval — the M87* mirror of `sgra_kerr_diameter_matches_derived`, plus a two-epoch persistence theorem.
5. P1 — graviton-mass data-integrity decision (GWTC-2 erratum 3.09e-23 / GWTC-3 2.42e-23) — not derivable (observational edge); priority 1 because the encoded 1.3e-23 is unsourced and the honest value breaks the pre-registered band — an owner decision the ratchet is designed to force.
6. P2 — MICROSCOPE eta(Ti,Pt) = [-1.5 +/- 2.3 (stat) +/- 1.5 (syst)] x 10^-15 — covers the EP premise of `ClausiusOnAllHorizons`; eta = 0 is a postulate, not derivable — asserted window [-1e-14, 1e-14].
7. P2 — CDT spectral dimension D_S(inf) = 4.02 +/- 0.1, D_S(0) = 1.80 +/- 0.25 (AJL 2005) — computational measurement covering two placeholder axioms; bound [3.5,4.5] is the FoliatedMesh input dimension (consistency, not derivation).
8. P2 — Gravity Probe B geodetic (-6601.8 +/- 18.3 mas/yr; implied gamma 0.9990 +/- 0.0042) and frame-dragging (-37.2 +/- 7.2) — GR literals cited; the PPN factor (1+2 gamma)/3 is not in-house — asserted ratio windows.
9. P2 — Double pulsar GR quadrupole validation at 1.3e-4 (95%) (Kramer 2021) — same ratio-equals-one claim as `hulse_taylor_ratio`, 12x tighter; the 1-sigma ratio must be transcribed from the body.
10. P2 — Galileo gravitational redshift: Delva (+0.19 +/- 2.48)e-5, Herrmann (4.5 +/- 3.1)e-5 — needs a one-line in-house `gravitationalRedshift` def before it meets the cross-reference bar; then alpha = 0 is a theorem of the weak-field metric.

## 6. Verdicts the brief asked for

- **Holometer `hogan_holographic_noise_prediction` fail row:** correctly a refutation of the Hogan model (PRL abstract 'excluded to 4.6 sigma' verified via OSTI). But the row inverts the scaffold (Measurement = model prediction, theory band = data), re-labels a significance as an amplitude with uncertainty 0, and sits in `information_theory`; label it as a refutation-type row so it is not counted as an anomaly beside the two MutationTest mutants.
- **Hubble tension:** correctly a disjointness refutation (1-sigma bands, 4.8–4.9 sigma in quadrature); it refutes a joint 1-sigma common H_0, not LambdaCDM.
- **Mercury:** open decision `s917-mercury-gr-term-offset` noted, not re-litigated; if option (b) lands, the `ppn_beta` provenance defect can be fixed at the same time (Park 2017's fitted beta).
- **Lithium-7:** correctly a refutation of (SBBN + Planck Omega_b + plateau-is-primordial).
