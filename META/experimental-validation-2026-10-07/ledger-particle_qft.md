# Ledger narrative — domain `particle_qft` (research agent A, session 921, 2026-10-07)

Companion to `ledger-particle_qft.jsonl` (37 lines: 21 existing-coverage, 16 proposed;
evidence 29 value-verified / 5 source-inspected / 3 unverified; priority 7 × P1, 19 × P2,
11 × P3; 25 lines name an in-house derivation for at least part of the bound).

Method. Every Lean statement cited below was opened at the line given (not its docstring).
Every DOI was resolved through the Crossref API (`api.crossref.org/works/<doi>`), DataCite
for `10.48550/arXiv.*`, or the DOI handle API; APS/Nature/Science landing pages block the
fetcher, so measured numbers were read from (a) PDG 2024 review/listing/summary-table PDFs
converted with `pdftotext` (CKM, Electroweak, QCD, Neutrino-mixing reviews; n, p, K⁰
listings; gauge/Higgs and quark summary tables), (b) arXiv abstracts, or (c) arXiv PDFs
converted with `pdftotext` (Chen 2006, Athenodorou–Teper 2020, BMW 2008, Bali 2000, ATLAS
Higgs Nature 2022). "value-verified" means the number was read from one of those; nothing
was transcribed from memory.

## 1. Modules read (declaration counts: theorem/lemma · axiom · def/structure)

| File | thm | ax | def | Physics-bearing declarations read |
|---|---|---|---|---|
| Physics/GUT/CouplingUnification.lean | 12 | 0 | 10 | betaCoeff_SM, betaCoeff_MSSM, runningCouplingInverse, measuredCouplings, unification_condition, weinbergAngle_running, weinbergAngle_at_GUT, weinbergAngle_running_MZ_band, protonLifetime_from_gut, sm_couplings_do_not_unify, mssm_couplings_do_not_unify_exactly, mssm_crossing_scales_agree, sm_crossing_scales_disagree |
| Physics/GUT/AnomalyCancellation.lean | 6 | 1 | 5 | anomaly_* coefficients, anomaly_cancels_su5('), gravitational_anomaly_cancels('), three_gen_fermion_count; axiom Spin10SpinorAnomalyFreeHolds.placeholder |
| Physics/GUT/StandardModelGroup.lean | 2 | 0 | 9 | hypercharge, colorDim, weakIsospinDim, electricCharge, weinbergAngle_GUT |
| Physics/GUT/GeorgiGlashow.lean · Spin10Model.lean · PatiSalam.lean · SymmetryBreaking.lean | 8·3·3·6 | 0·7·1·2 | | dimension counts (24, 45, 16, 21, 12 massive bosons), protonLifetime_scaling; Spin10 is an axiomatised type |
| Targets/GrandUnification.lean | 11 | 1 | 2 | grand_unified_proof_su5/spin10 (+_unconditional), mass_gap_universality |
| Physics/QFT/Constructive/RenormalizationGroup.lean | 12 | 0 | 8 | betaCoefficient_SUN, betaCoefficient_SUN_pos, asymptotic_freedom_SUN (no sorry in body), uv_stability, coupling_control |
| Physics/QFT/TwoDimensional/YangMills2D.lean | 28 | 0 | 8 | quadraticCasimir_SU2, transferMatrixEigenvalue_SU2, massGap_2D_SU2/SUN(+_pos), transferMatrix_gap_eq_massGap |
| Physics/QFT/Constructive/LatticeGaugeTheory.lean | 19 | 0 | 15 | wilsonAction, wilsonLoop, stringTension, WilsonLoopExpectation, creutzRatio_areaLaw, areaLaw_implies_confinement, perimeterLaw_creutzRatio_zero |
| Targets/YangMillsMassGap.lean | 10 | 1 | 1 | yang_mills_existence_and_mass_gap (specified), _unconditional (axiom-discharged), yang_mills_lattice_mass_gap (interface stub, self-declared), yang_mills_3d_mass_gap (specified), free_scalar_has_mass_gap |
| Targets/MassGapFromLattice.lean · MassGapFromOS.lean · ConstructiveProofChain.lean | 25·10·12 | 0·1·0 | | lattice_massGap_pos (genuine, hypotheses hspec2/hgap undischarged), os_reconstruction_with_mass_gap (specified) |
| Physics/QFT/Axioms/WightmanAxioms.lean · OsterwalderSchrader.lean · HaagKastler.lean | 11·7·19 | 0·0·2 | | WightmanTheory.hasMassGap (HasMassGapB on P⁰), OSTheory.hasMassGap(+WithConstant), HKTheory.hasMassGap, ExponentialClustering, massGap_information_bridge |
| Physics/QFT/Axioms/CPTTheorem.lean | 38 | 7 | 11 | cpt_theorem (conditional-form), jost_cpt_theorem (axiom-rebuilt), cpt_implies_equal_masses (specified) / _unconditional (axiom-discharged), cplear_mass_test_bound |
| Physics/QFT/FreeField/ScalarField.lean | 31 | 0 | 13 | freeScalarField_massGap (conditional; s919 2πm normalisation note) |
| Targets/SpectralGapHierarchy.lean · SpectralGapUndecidability.lean | 6·18 | 0·4 | | confinement_implies_stable_hadrons (projection), spectral_gap_hierarchy (specified), spectral_gap_undecidable (axiom-discharged) |
| Algebra/LieGroup/{CompactSimple,Representations,SU2Irreps,...}.lean | 19·12·13 | 3·1·3 | | DynkinType.dim/rank, gluonRep_dim (vacuous-tagged), casimirEigenvalue, clebschGordanDecomp |
| Validation/ParticlePhysics/* (14 files in scope) + ParticleZooTest + FundamentalConstantsTest | | | | every Measurement and every `_matches_derived` / `_in_band` / discharge theorem in scope read |

The four candidate files named in `docs/RESEARCH-EXPERIMENTAL-BENCHMARKS.md` §1
(`GlueballSpectrumTest`, `StrongCouplingTest`, `WilsonLoopAreaLawTest`, `TensorGlueballTest`)
do not exist by name; their content was landed earlier under `GlueballTest.lean`
(0⁺⁺, 2⁺⁺, 0⁻⁺, √σ), `AsymptoticFreedomTest.lean` / `QCDTest.lean` (α_s at three scales).
Do not re-propose them.

## 2. Coverage map (declaration → existing experiments → proposed)

| Declaration (statement read) | Existing `Validation/` coverage | Proposed (P = priority) |
|---|---|---|
| `betaCoefficient_SUN_pos`, `asymptotic_freedom_SUN` | α_s(m_τ)=0.314(14), α_s(M_Z)=0.1180(9), α_s(1 TeV)=0.0876(47); `asymptotic_freedom_matches_derived` (sign), `alpha_s_one_loop_slope_lock` (magnitude; b₀(n_f=5) cited) | FLAG-2021 lattice α_s 0.1184(8) vs non-lattice 0.1175(10) (P2); ATLAS Z-recoil 0.1183(9) (P2) |
| `betaCoeff_SM`, `sm_couplings_do_not_unify`, `mssm_crossing_scales_agree` | α₁⁻¹ 59.00(2), α₂⁻¹ 29.57(2), α₃⁻¹ 8.475(65); `measuredCouplings_inside_pdg_bands` | none (no direct M_GUT observable; proton decay is the handle) |
| `weinbergAngle_running(_MZ_band)`, `weinbergAngle_at_GUT` | sin²θ_W MS-bar 0.23129(4) [FundamentalConstants] and 0.23121(4) PDG-2020 [GUTTest]; on-shell kinematic band [0.22337,0.22339] [WBosonTest] | PDG on-shell fit s²_W = 0.22348(10) vs kinematic band (P2); Qweak low-energy ŝ²(157 MeV)=0.2382(11), Q_W^p=0.0719(45) (P2) |
| `protonLifetime_from_gut` | Super-K p→e⁺π⁰ > 2.4e34 yr, p→ν̄K⁺ > 5.9e33 yr; minimal SU(5) exclusion derived | none new |
| `anomaly_cancels_su5`, `gravitational_anomaly_cancels'`, `hypercharge`, `electricCharge` | **none** | neutron charge q_n = (−0.2±0.8)e-21 e (P1); matter neutrality (q_p+q_e) = (−0.1±1.1)e-21 e (P1) |
| `massGap_2D_SUN` | two self-check rows (SU(2),SU(3) at g=1), uncertainty 0 | none possible (toy model); DOI defect |
| `WightmanTheory.hasMassGap`, `yang_mills_existence_and_mass_gap` | glueballs 1710(94)/2390(124)/2560(125) MeV (Chen 2006, reproduced); proton mass | Athenodorou–Teper continuum ratios 3.405(21)/4.894(22)/5.276(45) (P2); BMW 2008 M_N = 0.936(25)(22) GeV (P2) |
| `stringTension`, `areaLaw_implies_confinement` | √σ = 0.440(10) GeV cited to Bali 2000 — **not in that paper** | re-source to A–T 2020 r₀√σ = 1.160(6) or Regge 429(2) MeV (P3) |
| `cpt_implies_equal_masses(_unconditional)` | BASE q/m (3±16)e-12, CPLEAR (−3±4)e-18, ALPHA 1S–2S — all DOIs resolve, values reproduced | antiproton magnetic moment CPT (2±4)e-9 (P3; no moment theorem) |
| `unitary_row1_normsq_sum` | `ckm_row1_sum_sq` from global-FIT |V_ud|,|V_us| — circular | **direct-determination row-1 sum 0.9984(7), 2.3σ from the derived 1 (P1)** |
| `two_generation_jarlskog_vanishes` | J = 3.08(15)e-5 (PDG 2022); PDG 2024: 3.12(+13−12)e-5 | refresh only (P3) |
| `uniquelyThreeLightSpecies` discharge | N_ν = 2.9840(82) (LEP 2006) + 2σ-tension locks | **N_ν = 2.9963(74) Janot–Jadach 2020 / PDG fit 3.0025(61) (P1)** |
| `higgsVev_derived`, `higgs_quartic_lambda_derived` | m_H 125.25(17) (PDG-2022 value, mis-cited DOI), v 246.22(1) | m_H 125.20(11) PDG 2024 refresh (P2); ATLAS κ_V 1.035(31), κ_F 0.95(5), μ 1.05(6) (P2) |
| `top_yukawa_matches_derived_via_fermi` | 172.57(29) PDG ✓; 172.52(33) mis-labelled/non-resolving DOI; 172.52(42) arXiv id is a math.DG paper | fix citations (see §4) |
| `sin_sq_thetaW_onshell_in_band` (ρ=1 assumed) | W/Z masses (CMS, CDF, PDG) | ρ₀ = 1.00031(19) (P2); S,T,U (P3); Γ_W, Γ_t, Γ_H (P3) |
| `three_generations`, `delta_m21_squared` | Δm²₂₁ 7.53(18)e-5, KATRIN 0.45 eV | Daya Bay sin²2θ₁₃ = 0.0851(24), Δm²₃₂ = 2.466(60)e-3 eV² (P2); NuFIT 5.2 table (P2) |
| `gluonRep_dim` | su(3) dim 8 (uncertainty 0) | colour-factor fits (lead, unresolved) |
| `lattice_massGap_pos`, `freeScalarField_massGap`, `HKTheory.hasMassGap`, `spectral_gap_undecidable` | none | none proposable at the qualifying bar (infrastructure / toy / untestable) |

## 3. Gap list (claims with physical content and no node)

1. Charge quantisation from the hypercharge assignment (`electricCharge`): no node. Two 1e-21-level data exist. **P1.**
2. CKM unitarity tested with direct (not fit) determinations: current node is circular. **P1.**
3. N_ν with the corrected LEP luminosity: repo pins the superseded 2006 value and its 2σ tension. **P1.**
4. Weak mixing angle at a second scale (Qweak) and the on-shell/MS-bar scheme relation against PDG's own on-shell fit value. P2.
5. ρ parameter / custodial symmetry: nothing in the repo states ρ = 1, though `sin_sq_thetaW_onshell` presupposes it. P2.
6. θ₁₃ and Δm²₃₂: NeutrinoTest has one splitting only. P2.
7. Lattice-side mass-gap data in a single scale convention (Athenodorou–Teper) and an ab-initio nucleon mass (BMW). P2.
8. Higgs couplings: the repo's Higgs content is purely kinematic (v, λ, y_t). P2.
9. Decay widths, oblique parameters, magnetic-moment CPT, Regge slope, colour factors: no theorem to cross-reference. P3 leads.
10. Algebraic QFT layer (Haag–Kastler, Reeh–Schlieder/Unruh), 2D YM, spectral-gap undecidability, free scalar normalisation: not experimentally anchorable at the qualifying bar; recorded so the omnibus can name them as open.

## 4. Things that looked wrong in the repo (most valuable findings)

1. **`TopQuarkTest.top_mass_atlas`**: "ATLAS Collaboration, arXiv:2404.06586", DOI `10.48550/arXiv.2404.06586`. DataCite and the arXiv listing both return *"Sub-Riemannian LR geodesic flows on Heisenberg groups"* (Pavlović & Šukilović, math.DG). The 172.52 ± 0.42 GeV datum has no identified source.
2. **`TopQuarkTest.top_mass_cms`**: "CMS Collaboration, Phys. Rev. Lett. 132, 252001 (2024)", DOI `10.1103/PhysRevLett.132.252001` — **does not resolve** (Crossref 404 ×2, handle API code 100). The value 172.52 ± 0.33 GeV is the joint **ATLAS+CMS** 7+8 TeV combination, PRL 132, 261902 (2024), DOI `10.1103/PhysRevLett.132.261902` (resolved), arXiv:2402.08713 (172.52 ± 0.14 ± 0.30). Label and DOI both wrong.
3. **`HiggsTest.higgs_mass_combined`**: 125.25 ± 0.17 GeV attributed to "ATLAS & CMS, Nature 607, 52 (2022)", DOI `10.1038/s41586-022-04893-w`. That DOI is the ATLAS-only *coupling map* paper, whose text uses m_H = 125.09 GeV as an input; 125.25 ± 0.17 is the PDG 2022 world average. PDG 2024 now gives 125.20 ± 0.11 (S = 1.4).
4. **`GlueballTest.string_tension`** 0.440 ± 0.010 GeV, cited to Bali et al. PRD 62, 054503 (2000): the paper never states 440 ± 10 MeV. It gives √σ ≈ 445 MeV (n_f = 2, from √σ r₀ = 1.133 with r₀ ≈ 0.5 fm, no error), ≈ 460 MeV quenched, and quotes a Regge estimate (429 ± 2) MeV. The repo value looks like the conventional scale-setting number, not a measurement from this source. Consequently **`glueball_string_ratio_consistent`'s band [3.5, 4.3]** for m(0⁺⁺)/√σ mixes a Chen-2006 (r₀-scale) mass with an unsourced √σ; the modern continuum ratio 3.405(21) (Athenodorou–Teper 2020, Table 17) lies *outside* that band.
5. **`CPViolationTest.ckm_row1_sum_sq`** is built from the PDG global-fit |V_ud| = 0.97435, |V_us| = 0.22500, which PDG obtains "imposing … three generation unitarity" (Sec. 12.4). As a unitarity test it is circular. The direct determinations (0.97367(32), 0.22431(85), |V_ub| = 3.82(20)e-3) sum to 0.9984 ± 0.0007 — 2.3σ below the derived fixed point 1.
6. **`NeutrinoTest.neutrino_generations_lep`** (2.9840 ± 0.0082) and its locks `three_outside_lep_one_sigma`, `lep_nnu_two_sigma_tension_lock` enshrine a deficit that PDG 2024 §10.5 says was a luminosity error; corrected N_ν = 2.9963 ± 0.0074 (Janot–Jadach 2020, DOI resolved), PDG fit 3.0025 ± 0.0061. The docstrings already know this; the data row does not.
7. **`ConstructiveQFTTest` 2D-YM rows**: DOI `10.1016/0370-2693(75)90587-6` ("Migdal, Phys. Lett. B 69 (1975)") does not resolve at the handle level; Migdal 1975 is Sov. Phys. JETP 42, 413. These two rows (uncertainty 0, lab "Migdal") and the `betaCoefficient_SUN` row (uncertainty 0, lab Gross–Wilczek) are theory self-checks counted among the 78 particle_physics "experiments".
8. Minor: `GUTTest.weak_mixing_angle_pdg` carries PDG-2020 0.23121 while `FundamentalConstantsTest.sin2_theta_w` carries PDG-2024 0.23129 — two editions of one observable, both consistent, but the GUT node's derived band [0.231, 0.2315] was tuned against the older one.
9. Suspiciously wide bounds (not wrong, but content-free): `glueball_*` (0, ∞), `string_tension` (0, 1), `strong_coupling_mz` (0, 0.5), `proton_mass_pdg` (0, ∞), `higgs_mass_combined` [100, 200], `top_mass_world` [150, 200] — positivity/sanity windows; the campaign's derived locks sit beside them rather than replacing them.

Everything verified from the existing coverage: the three Chen-2006 glueball masses, BASE 2022 q/m, CPLEAR (−3 ± 4)e-18 and PDG's < 6e-19 evaluation, PDG 2024 α_s world average 0.1180(9), m_t 172.57(29), M_Z 91.1880(20), sin²θ_W 0.23129(4), Super-K limits (DOIs), KATRIN (DOI), CMS W mass (DataCite DOI), CDF (DOI).

## 5. Citations I could not resolve (never promote)

- `10.1016/0370-2693(75)90587-6` (Migdal 1975) — handle not found (×2, URL-encoded). The ConstructiveQFTTest rows are therefore `unverified`.
- `10.1103/PhysRevLett.132.252001` (repo's top_mass_cms) — not found; correct DOI is `…132.261902`.
- `10.48550/arXiv.2404.06586` — resolves, but to an unrelated mathematics paper.
- `10.1038/s41567-024-02571-9` — my guess for the ATLAS α_s Nature Physics DOI; not found; use arXiv:2309.12986 only.
- `10.1038/nature16059` (Cubitt–Perez-Garcia–Wolf) — not checked (no node proposed).
- NuFIT 6.0 numbers — DOI `10.1007/JHEP12(2024)216` resolves, but the values are not in the abstract; PDG 2024 Table 14.7 (NuFIT 5.2 column) was used instead and is value-verified.
- Regge-slope primary behind Bali's "(429 ± 2) MeV", and the LEP colour-factor fits — leads only.
- FLAG 2024 (arXiv:2411.04268) — abstract fetched, α_s value not in it; FLAG 2021 (EPJC 82, 869, resolved) used via PDG 2024 eq. 9.23.

## 6. Top-10 proposals, ranked

1. **CKM first-row unitarity, direct determinations** — 0.9984 ± 0.0007 vs derived 1 (`unitary_row1_normsq_sum`); 2.3σ tension kernel-checkable as a proved miss. PDG 2024 §12.4 (DOI resolved; value-verified).
2. **Neutron charge** q_n = (−0.2 ± 0.8)×10⁻²¹ e — derived point 0 from `electricCharge`/`hypercharge` (udd). PDG 2024 n listing; Baumann 1988 PRD 37, 3107 (resolved).
3. **Neutrality of matter** (q_p + q_e) = (−0.1 ± 1.1)×10⁻²¹ e — derived 0 from `electricCharge` (uud + e). Bressi 2011 PRA 83, 052101 (resolved; abstract limit ≲ 1e-21).
4. **N_ν with corrected LEP luminosity** 2.9963 ± 0.0074 — derived discrete-spectrum certificate already exists (`lepNeutrinoCountDischarge`); add as a new row beside the pinned 2006 one. PLB 803, 135319 (resolved).
5. **Athenodorou–Teper 2020 glueball/σ ratios** 3.405(21), 4.894(22), 5.276(45) — bound (0,∞) + hierarchy; single-source replacement for the mixed-scale Chen/Bali ratio. JHEP 11 (2020) 172 (resolved).
6. **PDG on-shell s²_W = 0.22348 ± 0.00010** vs the derived kinematic band `sin_sq_thetaW_onshell_in_band` [0.22337, 0.22339] (1σ apart; CDF value would miss).
7. **BMW 2008 nucleon mass** 0.936(25)(22) GeV — lattice-side cover of the mass-gap axiom; Science 322, 1224 (resolved; Table 1 read).
8. **Daya Bay** sin²2θ₁₃ = 0.0851 ± 0.0024, Δm²₃₂ = (2.466 ± 0.060)×10⁻³ eV² — PRL 130, 161802 (resolved; abstract values).
9. **Lattice vs non-lattice α_s** 0.1184(8) vs 0.1175(10) (+ ATLAS Z-recoil 0.1183(9)) — universality of the coupling; cross-ref `betaCoefficient_SUN_pos`.
10. **ρ₀ = 1.00031 ± 0.00019** and Qweak ŝ²(157 MeV) = 0.2382 ± 0.0011 — asserted SM windows; expose that nothing in the repo states ρ = 1 or the low-Q² running.

Why the bound is derivable (one sentence each, items 1–6): (1) the row-norm of a unitary matrix is a Mathlib-level theorem already in the file; (2,3) the four SM charges are `norm_num` facts on the `hypercharge` definition and the examples at `StandardModelGroup.lean:463-470` already evaluate them; (4) the discrete-spectrum discharge re-instantiates on the new rational; (5) only positivity is derivable (the 4D gap is open) — the node's value is the ordering; (6) the band is the kinematic identity on two measured literals, derived in the campaign's sense but not from theory.

Items 7–10 land with asserted bounds (priority 2). Nothing in this domain can retire the Yang–Mills existence axiom, the Jost CPT axiom, or the Spin(10) axioms; every proposed node *covers* them (AXIOM-LEDGER §4).
