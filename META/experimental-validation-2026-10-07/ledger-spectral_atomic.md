# Ledger — domain `spectral_atomic` (agent E, session 921, 2026-10-07)

Companion to `ledger-spectral_atomic.jsonl` (59 lines: 38 `existing`, 11 `derivable`,
10 `proposed`; evidence 42 `value-verified`, 11 `source-inspected`, 6 `unverified`;
priority 1 × 10, 2 × 11, 3 × 38). Every DOI quoted in a finding was resolved through
Crossref, PubMed, OpenAlex, INSPIRE or the arXiv abstract page during this session,
except the SI-brochure lead (no DOI exists) — see "Unresolved" below.

## 1. What was read

Statements, not docstrings, for every declaration cited. Line numbers are in the ledger.

| Module | Read | Declarations with physical content |
|---|---|---|
| `Validation/ParticlePhysics/SpectralTest.lean` (658 l.) | whole file | 2 Measurements, `rydbergTransition`, `energy_ratio`, `transition_1s_2s_fraction`, `rydbergPrediction_1s_2s`, `reducedMassPrediction_1s_2s`, `reduced_mass_residual_bracket`, `rydbergFrequency_matches_derived`, `rydberg_mInverse_c_exact_gap`, `eOverH_HzPerEV` |
| `Validation/ParticlePhysics/HydrogenSpectrumTest.lean` (664 l.) | whole file | 6 Measurements (3 derived, 3 NIST), `reducedMassFactor`, `bohrTolerance`, 6 band locks, 3 falsifiers, `hydrogen_ionization_dirac_sandwich` |
| `Validation/ParticlePhysics/LambShiftTest.lean` (444 l.) | whole file | 2 Measurements, `lamb_shift_consistent_with_qed`, `lambShiftLeadingOrder_band`, `lamb_shift_window_leading_order_bracket` |
| `Validation/ParticlePhysics/ElectronGMinus2Test.lean` (501 l.) | whole file | 2 Measurements, `schwinger_term_in_band`, `two_loop_qed_residual_derived`, tension locks |
| `Validation/ParticlePhysics/MuonGMinus2Test.lean` (426 l.) | whole file | 2 Measurements, `muon_gminus2_tension`, `muon_gminus2_five_sigma_derived`, `muonGMinus2_band_contains_schwinger_derived` |
| `Validation/FundamentalConstantsTest.lean` (694 l.) | Measurement block, derived sections | 7 Measurements, `rydbergEnergy_derived_eV`, `proton_mass_chain_exact_gap`, `alpha_codata_shift_*` |
| `Validation/ParticleZooTest.lean` (1121 l.) | the 14 Measurement bodies | 14 Measurements (hygiene re-derivation only) |
| `Validation/MutationTest.lean`, `ConstructiveQFTTest.lean` | benchmark rows | mutants by design; 2D-YM exact numbers (uncertainty 0, warranted) |
| `Computable/HydrogenSpectrum.lean` (276 l.) | whole file | `rydbergEnergy_eV`, `hydrogenEnergy`, `hydrogenTransition`, `boxEnergy` |
| `Foundations/Awareness/Empirical.lean` (297 l.) | whole file | `rydberg_relative_agreement(_tight)`, `physproof_A4_empirical` |
| `Foundations/Units.lean`, `PhysicalConstants.lean`, `Convention.lean` | declaration lists + bodies | `Dimension`, `PhysConst.*` (all `= 1`), metric conventions — no numeric content |
| `Physics/Quantum/DirichletBox.lean` (359 l.) | Parts I–II | `dirichlet_mode_quantized`, `DirichletEigenmode.freq_ge` |
| `Analysis/UnboundedOperator/StonesTheorem.lean` (4939 l.) | headline statements | `stones_theorem_unconditional`, `stonesEquivB`, `stones_theorem_reverse`, `StronglyContUnitaryGroup` |
| `Analysis/SpectralGap/CorrelationDecay.lean` (1556 l.) | definitions + both clustering theorems + log-Sobolev | `spectral_gap_implies_exponential_decay`, `exponential_decay_implies_spectral_gap`, `ExcitedDecayBound`, `SpatialSeparation`, `logSobolev_implies_spectral_gap` |
| `Analysis/PerronFrobenius.lean` (548 l.) | headline statements | `perronFrobenius_simpleLargestEigenvalue`, `perronFrobenius_gap`, `IsPositivityImproving`, `transferKernel_pos` |
| `Analysis/HilbertSchmidt.lean` (550 l.) | headline statements | `hilbertSchmidt_isCompact`, `compactSelfAdjoint_spectralDecomp`, `positiveSelfAdjoint_sqrtExists` |
| `Analysis/UnboundedOperator/MassGapToyModel.lean`, `DiagonalMassGap.lean` | headline statements | `gappedOperator_has_gap`, `diagPVM_hasMassGap`, `hasMassGap_exists` |
| `Foundations/ComputableAnalysis/FiniteDimSpectral.lean` (2857 l.), `SturmCount.lean`, `CertifiedApproximation.lean`, `ComputableReal.lean`, `PredictionEquivalence.lean` | module headers + declaration lists | `bisectLimit_is_eigenvalue_of_sturm`, `RatHermitian.computableEigenvalues`, `CertifiedApprox` |
| Remaining `Analysis/**` (Semigroup, HilleYosida, SpectralTheorem, PVM*, Borel*, Diagonal*, Hermitian/*, Measure/*, Distribution/*, FunctionalIntegral/*) | `desc:`/`relevance:` headers and axiom counts only | pure functional analysis; no declaration whose conclusion names a measurable number — not ledgered (plumbing by the brief's rule) |

Also consulted: `data/experiment-benchmark.json` (329 rows; 42 in scope), the PDG 2024
summary-table PDFs and the K±/J/ψ/Υ listings (downloaded, `pdftotext`), the PDG 2024
physical-constants table, the CODATA-2022 adjustment paper (arXiv:2409.03787, PDF,
its hydrogen input-data table A1–A29), and the NIST CUU pages for α⁻¹, R∞, R∞c, m_p/m_e,
m_d/m_e, m_μ/m_e, r_p, m_ec², m_pc², m_nc², m_μc², G, plus the NIST ASD ionization-energy
query for H I.

## 2. Coverage map (declaration → existing experiments → proposed)

| Declaration (file:line) | Kind | Existing coverage | Proposed (verified) | Bound derivable? |
|---|---|---|---|---|
| `hydrogen_1s_2s` (SpectralTest:214) | def | Matveev 2013 ✓ (own record); `rydberg_relative_agreement_tight`; CPTTest antihydrogen sibling | Parthey 2011 second record (…035(10) Hz) | yes: `rydbergPrediction_1s_2s`, `reducedMassPrediction_1s_2s` |
| `rydbergTransition` / `energy_ratio` / `transition_1s_2s_fraction` (SpectralTest:251/264/287) | def / genuine | none beyond 1S–2S | **1S–3S Grinin 2020**, Fleurbaey 2018; **2S–4P Beyer 2017**; **2S–8D Brandt 2022**; **positronium Fee 1993**; muonium Meyer 2000 | **yes, constants-free ratios 32/27, 1/4, 5/16** (reduced mass and R∞ cancel); absolute values via `reducedMassFactor` + `bohrTolerance` |
| `reducedMassPrediction_1s_2s` (SpectralTest:595) | def | 1S–2S residual bracket | **H–D isotope shift Parthey 2010**; **muonium 1S–2S Meyer 2000** | yes (needs one new literal m_d/m_e for deuterium; muonium needs none) |
| `hydrogen_ionization_dirac_sandwich` (HydrogenSpectrumTest:612) | genuine | NIST ionization energy ✓ | **1S Lamb shift Berkeland 1995 / Weitz 1995** | **yes: the sandwich residual (3e-5, 3.5e-5) eV = (7254, 8463) MHz contains 8172.8 MHz** |
| `hydrogen_*_nist` (HydrogenSpectrumTest:312/326/338) | def | NIST ASD ✓ (ionization re-fetched; lines not) | — | yes (existing band locks) |
| `lamb_shift_2s_2p`, `lamb_shift_qed_prediction` (LambShiftTest:166/180) | def | Lundeen–Pipkin 1981 ✓; Eides 2001 (source-inspected) | **Bezginov 2019** 1057.8298(32) MHz (1σ-disjoint from 1981); muonic Lamb (Pohl 2010, Antognini 2013) as lead | coarse only (`lambShiftLeadingOrder_band`, 10 %) |
| `rydberg_constant` (FundamentalConstantsTest:272) | def | CODATA 2022 ✓ | Beyer 2017, Grinin 2020, Weitz 1995 determinations; CODATA-2022 R∞c companion | exact-gap idiom only |
| `rydbergFrequency` (SpectralTest:191) | def | CODATA 2018 (source-inspected) | CODATA-2022 R∞c 3.289 841 960 2500(36)e15 Hz | yes: `rydberg_mInverse_c_exact_gap` (18.44 Hz rounding gap) |
| `alpha_inverse_codata2022/2018` (FCT:208/221) | def | CODATA ✓ | **Parker 2018 (Cs), Morel 2020 (Rb), Fan 2023 (a_e)** — 5.5σ / 3.9σ / 2.2σ triangle | none (free parameter); σ-locks derivable |
| `electron_mass_mev` (ParticleZoo:327) | def | CODATA 2022 ✓ | **CODATA-2018 value 0.510 998 950 00(15)**: 3.1σ shift, predicted to 0.02σ by α shift | **yes: `rydbergEnergy_derived_eV` formula** |
| `proton_mass_chain_exact_gap` (FCT:564) | genuine | 3 CODATA-22 literals | CODATA-2018 m_p 938.272 088 16(29): 3.1σ shift via the chain | yes |
| `proton_charge_radius` (FCT:304) | def | CODATA 2022 ✓ (10× error bar fixed s889) | Antognini 2013, Pohl 2010, Beyer 2017, Bezginov 2019, Grinin 2020 (all ✓); CODATA 2014 (number unverified) | none |
| `electron_ae_measured/qed` (EGM2:155/170) | def | Fan 2023 ✓; Aoyama 2019 (source-inspected) | Fan-derived α⁻¹ (see α triple) | yes (Schwinger, two-loop) |
| `muon_amu_fnal/sm`, `muon_gminus2_tension` (MGM2:148/161/194) | def / genuine | 2023 world average (mislabelled FNAL) ✓; WP2020 ✓ | **FNAL 2025 final** 116 592 070.5(14.8)e-11, WA 116 592 071.5(14.5)e-11, **WP2025** 116 592 033(62)e-11 → 0.6σ | band only (`muonGMinus2_band_contains_schwinger_derived`) |
| `stones_theorem_unconditional` (StonesTheorem:4854) | genuine | — | Wang 2021 coherence (lead, qualitative) | no measurable consequence as typed |
| `spectral_gap_implies_exponential_decay` (CorrelationDecay:920) | **specified** (`_hgap` unused) | — | NENP Regnault 1994 (lead, no σ) | no |
| `exponential_decay_implies_spectral_gap` (:985) | specified (trivial `SpatialSeparation`) | — | — | no |
| `perronFrobenius_gap` (PerronFrobenius:497) | specified (simplicity assumed) | — | — | no |
| `diagPVM_hasMassGap`, `gappedOperator_has_gap` | genuine toy witnesses | ConstructiveQFTTest 2D-YM (exact numbers) | — | n/a |
| `bisectLimit_is_eigenvalue_of_sturm` (FiniteDimSpectral:1492) | genuine | — | Hofstadter Dean 2013 (lead; ℚ-entry obstruction) | n/a |
| `dirichlet_mode_quantized` (DirichletBox:112) | genuine | — | none researched | yes in principle (`boxEnergy`) |
| `PhysConst.hbar/c/G/kB`, `Dimension`, Convention | def | SI-exact strings live in Validation | Δν_Cs exact (lead) | n/a |
| `qhe_alpha_inverse` (CasimirQHETest:212, out of file scope) | def | — | — | hygiene flag only |

## 3. Gap list

1. The Bohr-ladder theorems (`rydbergTransition`, `energy_ratio`) are exercised by exactly one
   transition (1S–2S). Five more precision transitions (1S–3S, 2S–4P, 2S–8D, H–D shift,
   muonium, positronium) with verified values exist and need no new theory.
2. The 1S Lamb shift is named in prose by the Dirac sandwich but not encoded; the sandwich
   already proves its window.
3. The muon g−2 node locks a 5σ tension that the 2025 experiment + theory have reduced to
   0.6σ; the repo's statements are honest about their literals and silent about nature.
4. The 2018→2022 electron- and proton-mass shifts (3.1σ each) are not locked although the
   repo's own Rydberg formula predicts them from the α shift to 0.02σ.
5. The empirical layer mixes CODATA epochs (2018 R∞c against 2022 masses); harmless at 2.5e-13
   but undocumented at the node level.
6. The α-determination tension that drives `electron_ae_qed_tension` is encoded only in a_e
   form; the three primary α values are absent.
7. Nothing in `Analysis/**` has a measurable consequence as typed: Stone's theorem is pure
   mathematics; the gap→decay theorem is conditional-form; Perron–Frobenius assumes simplicity.
   A laboratory number for these would be decoration, and the ledger says so rather than
   inventing a node.
8. No hyperfine theory (Fermi contact), no dα/dt statement, no Δν_Cs record — three leads
   with verified numbers and no in-house cross-reference.

## 4. Citations not resolved / values not verified

- BIPM SI Brochure 9th ed. (Δν_Cs exact) — no DOI exists; not fetched. Lead only.
- CODATA 2014 r_p = 0.8751(61) fm — the RMP 88, 035009 DOI resolved, but the value is from
  memory; marked unverified inside the proton-radius finding.
- Wang 2021 (Nat. Commun. 12, 233) — DOI resolved (published title: "Single ion qubit with
  estimated coherence time exceeding one hour"); the abstract gives no value ± σ. Lead.
- Regnault 1994 (PRB 50, 9174) — DOI resolved; abstract values quoted with "≈", no σ. Lead.
- Dean 2013 (Nature 497, 598) — DOI resolved; qualitative. Lead.
- Eides 2001 Lamb value 1057.833(4) MHz and Aoyama 2019 a_e value — DOIs resolved, numbers
  live in the paper bodies (not re-read): `source-inspected`.
- NIST ASD Lyman-α / Balmer-α line records — not re-fetched (ASD lines form); ionization
  energy was re-fetched and matches.
- APS abstract pages return 403 and ADS returns 405 to WebFetch; OpenAlex's inverted-index
  abstracts and PubMed e-utilities were used instead and are named in each `source_table`.

## 5. Top-10 proposals (ranked by the priority rule)

1. **Constants-free Rydberg-ladder ratio** ν(1S–3S)/ν(1S–2S) = 32/27 (Grinin 2020 ÷ Matveev
   2013): measured 1.185 186 737, deviation 1.3e-6 — a pure rational identity of
   `rydbergTransition`, no literal but a 3e-6 tolerance. Priority 1.
2. **1S Lamb shift** 8172.827(51) MHz (Berkeland 1995; Weitz 8172.874(60)) inside the kernel
   sandwich residual (7254, 8463) MHz from `hydrogen_ionization_dirac_sandwich` × `eOverH_HzPerEV`.
   Priority 1 — first Lamb node whose window is a theorem.
3. **Muonium 1S–2S** 2 455 528 941.0(9.8) MHz vs reduced-mass Bohr 2 455 505 829.5 MHz
   (−9.4e-6) with m_μ/m_e from the repo's own two mass literals; ratio to hydrogen agrees to
   9e-8. Priority 1, no new literal.
4. **Positronium 1³S₁–2³S₁** 1 233 607 216.4(3.2) MHz vs (3/8)R∞c = 1 233 690 735.1 MHz:
   fails the hydrogen tolerance 3e-5 (kernel-checked), passes 1e-4 — the falsifier pair is the
   physics (Ps α² corrections are ~2× hydrogen's). Priority 1.
5. **H–D isotope shift** 670 994 334 606(15) Hz vs (3/4)R∞c·(μ_D − μ_H)/m_e = 671 007 030 507 Hz
   (+1.9e-5); needs m_d/m_e = 3670.482 967 655(63). Priority 1.
6. **2S–4P centroid** 616 520 931 626.8(2.3) kHz (Beyer 2017) and **2S–8D5/2**
   770 649 561 570.9(2.0) kHz (Brandt 2022): reduced-mass Bohr within −1.8e-5 / −1.6e-5;
   ratios to 1S–2S within 9e-6 / 7e-6 of 1/4 and 5/16. Priority 1.
7. **Electron-mass shift lock**: m_e(2022) predicted from m_e(2018)·(α⁻¹₂₀₁₈/α⁻¹₂₀₂₂)⁻² agrees
   to 3.6e-12 MeV (0.02σ); the proton follows through `proton_mass_chain_exact_gap`. Priority 1.
8. **Muon g−2 2025 refresh**: FNAL 116 592 070.5(14.8)e-11, WP25 116 592 033(62)e-11 → 0.6σ
   (not disjoint) while WA2025 vs WP20 stays 5.8σ; band derived via the Schwinger lock. Priority 1
   on the band, but the content is a stale-anomaly correction.
9. **Modern Lamb shift** Bezginov 2019 1057.8298(32) MHz: 1σ-disjoint from Lundeen–Pipkin
   1981, 0.6σ from Eides; derived only at the 10 % bracket. Priority 2.
10. **α-determination triple** Parker 2018 / Morel 2020 / Fan 2023 (5.5σ, 3.9σ, 2.2σ) and the
    **proton-radius family** (CREMA 2010/2013, Beyer, Bezginov, Grinin): asserted bands with
    kernel σ-distance locks; both give existing nodes the discriminating structure they lack.
    Priority 2.

## 6. Hygiene audit of every in-scope Measurement

Value and uncertainty re-derived from the cited source (NIST CUU pages for CODATA 2022; PDG 2024
PDFs for PDG; primary abstracts otherwise).

| lean_def | file | value ± σ in repo | source re-read | verdict |
|---|---|---|---|---|
| hydrogen_1s_2s | SpectralTest | 2466061413187018 ± 11 Hz | Matveev 2013 abstract | ✓ value-verified; **docstrings elsewhere still say Parthey 2011** |
| rydbergFrequency | SpectralTest | 3289841960250800 ± 6400 Hz | CODATA 2018 via PDG-24 table (R∞(2018)) | ✓ consistent; epoch 2018 while all else is 2022 |
| rydberg_constant | FundamentalConstantsTest | 10973731.568157 ± 1.2e-5 m⁻¹ | NIST | ✓; **dimension tag `dimensionless`** |
| alpha_inverse_codata2022 | FCT | 137.035999177 ± 2.1e-8 | NIST | ✓ |
| alpha_inverse_codata2018 | FCT | 137.035999084 ± 2.1e-8 | PDG-24 table | ✓ |
| sin2_theta_w | FCT | 0.23129 ± 4e-5 | PDG-24 constants table | ✓ |
| proton_electron_mass_ratio | FCT | 1836.152673426 ± 3.2e-8 | NIST | ✓ |
| gravitational_constant_scaled | FCT | 6.67430 ± 0.00015 | NIST | ✓; dimension tag `dimensionless` |
| proton_charge_radius | FCT | 0.84075 ± 0.00064 fm | NIST 8.4075(64)e-16 m | ✓ — **the s739 10× error bar was fixed in s889**; dimension tag `dimensionless` |
| electron_mass_mev | ParticleZooTest | 0.51099895069 ± 1.6e-10 MeV | NIST | ✓; **docstring header stale** ("0.51099895 ± 1e-8, CODATA 2018 via PDG 2024"); the s738 "0.07σ" remark used the old error bar — true shift is 3.1σ |
| proton_mass_mev / neutron_mass_mev | ParticleZooTest | 938.27208943 ± 2.9e-7 / 939.56542194 ± 4.8e-7 | NIST | ✓ |
| muon_mass_mev | ParticleZooTest | 105.6583755 ± 2.3e-6 | PDG-24 leptons + NIST | ✓ |
| tau_lepton_mass | ParticleZooTest | 1776.93 ± 0.09 | PDG-24 leptons | ✓ |
| pion_charged / pion_neutral | ParticleZooTest | 139.57039 ± 0.00018 / 134.9768 ± 0.0005 | PDG-24 light mesons | ✓ |
| kaon_charged_mass | ParticleZooTest | 493.677 ± 0.013 | PDG-24 K± listing eq. (1), S = 2.4 | ✓ (I had suspected 0.015; the listing says 0.013) |
| jpsi_mass | ParticleZooTest | 3096.900 ± 0.006 | PDG-24 J/ψ listing | ✓ |
| upsilon_mass | ParticleZooTest | 9460.40 ± 0.10 | PDG-24 Υ listing (±0.09 ± 0.04) | ✓ (quadrature) |
| neutron_lifetime | ParticleZooTest | 878.4 ± 0.5 s | PDG-24 baryons | ✓ |
| muon_lifetime_us | ParticleZooTest | 2.1969811 ± 2.2e-6 μs | PDG-24 leptons | ✓ |
| electron_ae_measured | ElectronGMinus2Test | 0.00115965218059 ± 1.3e-13 | Fan 2023 arXiv abstract | ✓ |
| electron_ae_qed | ElectronGMinus2Test | 0.00115965218161 ± 2.3e-13 | DOI resolved; number in body | source-inspected |
| muon_amu_fnal | MuonGMinus2Test | 0.00116592059 ± 2.2e-10 | FNAL 2023 abstract | **number is the world average, not FNAL-only (116 592 055(24))**; label/docstring wrong; physics superseded 2025 |
| muon_amu_sm | MuonGMinus2Test | 0.0011659181 ± 4.3e-10 | WP2020 abstract | ✓; superseded by WP2025 |
| lamb_shift_2s_2p | LambShiftTest | 1057.845 ± 0.009 MHz | Lundeen–Pipkin abstract + CODATA-22 table A27 | ✓; 1σ-disjoint from Bezginov 2019 |
| lamb_shift_qed_prediction | LambShiftTest | 1057.833 ± 0.004 MHz | DOI resolved; number in body | source-inspected; historical theory |
| hydrogen_ionization_nist | HydrogenSpectrumTest | 13.598434599702 ± 1.2e-11 eV | NIST ASD query | ✓ |
| hydrogen_lyman_alpha_nist / balmer_alpha_nist | HydrogenSpectrumTest | 121.56701 ± 0.00021 / 656.460 ± 0.003 nm | not re-fetched | source-inspected |
| hydrogen_ground_state_energy / lyman_alpha / balmer_alpha | HydrogenSpectrumTest | derived, doi "" | n/a | honest (not data) |
| z_mass_mutant, alpha_inverse_mutant, … | MutationTest | mutants | n/a | by design |
| betaCoefficient_SUN, massGap_2D_SUN | ConstructiveQFTTest | uncertainty 0 | exact-solution numbers | warranted, not experiments |
| qhe_alpha_inverse (out of scope, flagged) | CasimirQHETest | 137.035999084 ± 2.1e-8, DOI Morel 2020 | Morel abstract gives 137.035999206(11) | **value is CODATA 2018, DOI is Morel 2020 (5.4σ apart)** |

The 42 `uncertainty := 0` records found repo-wide are in AwarenessTest, CognitiveArchitectureTest,
ProofEconomyTest, LanguageOfThoughtTest, VericodingTest, DigitalTest, PageWootters and the
ConstructiveQFT exact numbers — self-measurements, counts, definitions or exact solutions, each
carrying an in-file warrant; none is a laboratory datum wearing a zero error bar. In my scope the
only zeros are the ConstructiveQFT exact-solution numbers.

## 7. Things that looked wrong

- `spectral_gap_implies_exponential_decay` is specification: `_hgap` is unused and the
  `ExcitedDecayBound` hypothesis is the conclusion; `exponential_decay_implies_spectral_gap`
  rides on `SpatialSeparation` asserting only `0 < d`. Both are documented in-file; neither
  can be covered by an experiment as typed.
- `muon_amu_fnal` carries the 2023 world average under a "Fermilab" label; the 5σ tension
  theorems are now historical (2025: 0.6σ).
- `lamb_shift_consistent_with_qed` rests on a 1 kHz overlap sliver that the 2019 datum does
  not share.
- Stale attributions: "Parthey 2011" in SpectralTest instance docstrings and throughout
  `Awareness/Empirical.lean`; "PDG 2024" for the electron-mass input of
  `rydbergEnergy_derived_eV`; the `electron_mass_mev` docstring header.
- Three dimension tags are wrong rather than coarse (`rydberg_constant`, `proton_charge_radius`,
  `gravitational_constant_scaled` all `dimensionless`).
- `CasimirQHETest.qhe_alpha_inverse`: CODATA-2018 number, Morel-2020 DOI.
