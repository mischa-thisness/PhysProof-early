# Ledger narrative — quantum_info (agent B, session 921, 2026-10-07)

Companion to `ledger-quantum_info.jsonl` (54 lines). Counts: kinds {'proposed': 33, 'existing': 21}; evidence {'value-verified': 20, 'unverified': 14, 'source-inspected': 20}; priority {1: 14, 3: 29, 2: 11}; DOI resolution {'resolved': 46, 'unresolved': 8}; lines whose window is (at least partly) a repo theorem: 39.
Three rows (`correlationBound_decreasing`, `strong_qd_implies_approx_sbs`, `physproof_A4_empirical`) were appended with `kind: proposed` but carry no experiment — read them as scope records (kind should be `existing`); the file is append-only by the brief so they are not rewritten.

## 1. Modules read (statements, not docstrings)

| Module | Declarations indexed | Physical-content declarations recorded |
|---|---|---|
| `Physics/Quantum/BellTheorem.lean` | 12 | `chsh_inequality` (genuine, measure-theoretic), `bells_theorem`, `tsirelson_bound` (arithmetic only) |
| `Physics/Quantum/TsirelsonBound.lean` | 6 | `chsh_tsirelson_ceiling` (genuine C*-algebra), `chsh_operator_sq` |
| `Physics/Quantum/PauliCHSH.lean` | 30 | `chsh_pauli_norm` = 2√2 (genuine) |
| `Physics/Quantum/MerminGHZ.lean` | 45 | `mermin_all_versus_nothing`, `norm_merminOp_eq_four`, `mermin_ghz_value`, `mermin_lhv_le_two/neg_two_le/attains_two`, `bell_basis_pairwise_orthogonal`, `sdc_correction_*` |
| `Physics/Quantum/BuzekHillery.lean`, `CloningOptimality.lean` | 15 + 25 | `cloneA_fidelity`/`cloneB_fidelity` = 5/6 (achievability); Sym² substrate only, optimality open |
| `Physics/Quantum/MandelstamTammConstant.lean` | 7 | `mtSaturationCoefficient_mem_band`, `lloydCeilingCoefficient_mem_band`, `mt_lloyd_product_eq_one` |
| `Physics/Quantum/HilbertSpaceQM.lean` | 60 | `uncertainty_principle` (Robertson), `orthogonalization_time_bound` (MT), `arccos_survivalProbability_le` |
| `Physics/Quantum/BekensteinBound.lean` | 9 | `bekensteinBound` (def), two definitional-unfolding "bridges" (docstrings admit it) |
| `Physics/Quantum/DirichletBox.lean`, `HarmonicOscillator.lean`, `SchrodingerEquation.lean`, `Pauli.lean` | 12 + 25 + 9 + 30 | `DirichletEigenmode.freq_ge`, `HO_energy_eigenstate`, `ccr`, `schrodinger_unitarity`, `casimir_spin_half` — no numeric experiment beyond COVibrationTest |
| `Foundations/QuantumDarwinism/*` (16 files) | ~190 | `vonNeumannEntropy_le_log_finrank`, `strongSubadditivity` (theorem since s919), `einselection`, `no_broadcast_superposition`, `born_rule_from_envariance`, `redundancy_le_of_capacity`, `objectivity_geometrically_bounded`, `casBroadcast_plateau`, `strong_qd_implies_approx_sbs` (placeholder axiom) |
| `Foundations/Probability/*` | 50 | `sorkin_third_order_vanishes`, `bornProbability`, `born_rule_from_algorithmic_probability`; MartinLöf has no physical claim |
| `Foundations/ConstructorTheory/*` | 35 | `quantum_no_cloning_from_constructors` (direct-sum form; permutability conjunct uses `ConstructorRetainsAbility.placeholder`) |
| `Foundations/Awareness/{Thermo,Empirical,RichBenchmark}.lean` | 30 | `LandauerAccounted`, `WithinBekenstein`, `bfThermo`, `physproof_A4_empirical` (nine PDG/CODATA literals) |
| `Bridge/QuantumInfoBridge.lean` | 6 | `InformationMassGap.correlationBound_*` — exponential envelope, names no theory (s905 docstring) |

Existing coverage mapped against: `Validation/QuantumInfo/*` (9 files), `QuantumCloningTest`, `QuantumSpeedLimitTest`, `QuantumSpeedLimitDatumTest`, `HeisenbergMetrologyTest`, `PageWoottersTimeEmergenceTest`, `InformationTheoryBenchmarksTest`, `ParticlePhysics/BellTest`, `ParticlePhysics/CHSHLoopholeFreeTest`, and the 69 benchmark rows those files own in `data/experiment-benchmark.json`.

## 2. Coverage map (declaration → existing → proposed)

| Declaration (statement) | Existing Validation coverage | Proposed (verified value ± σ) | Window derivable? |
|---|---|---|---|
| `chsh_inequality` (S ≤ 2, LHV) + `chsh_tsirelson_ceiling` (2√2) | Hensen/Aspect/Giustina/Shalm (BellTest), Hensen/Shalm/Giustina/Storz (CHSHLoopholeFree); `chsh_tsirelson_matches_derived` | Rosenfeld 2017 2.221±0.033; Weihs 1998 2.73±0.02; Nadlinger 2022 2.677±0.006; Hensen 2016 2.35±0.18; Zhang 2022 2.578±0.075; BIG Bell Test ETH 2.3066±0.0012 (LMU 2.427±0.0223, ICFO 2.25±0.08); Matsukevich 2008 2.22±0.07; Ansmann 2009 2.0732±0.0003 | YES, both edges (existing pattern) |
| `mermin_lhv_le_two` + `norm_merminOp_eq_four` | Pan 2000 2.83±0.09 (provenance open), ideal 4, LHV 2 — all `_matches_derived` | Erven 2014 2.77±0.08 | YES, both edges |
| Peres–Mermin / KS (not in tree; sibling of `mermin_all_versus_nothing`) | none | Kirchmair 2009 5.46±0.04; Amselem 2009 5.4550±0.0006 (per-state 5.4366±0.0012) | after a ~120-line Pauli module: YES |
| Leggett–Garg (not in tree) | none | Robens 2015 K = 1.435±0.074 | classical edge trivially; quantum 3/2 not |
| `sdc_quantum_max_matches_derived` (log2 4 = 2) + `sdc_log2_three_bracket` | Barreiro 2008 1.63±0.02; LCS 1999; Bennett–Wiesner | Williams 2017 1.665±0.018 | YES (both edges) |
| `cloneA_fidelity` (5/6 achieved); optimality open | Lamas-Linares 0.81±0.01, Cummins 0.8333±0.01, Sciarrino, BH ceiling | none new (no verified datum beyond the existing four) | achievability YES, ceiling NO |
| `teleportation_fidelity` (2/3 asserted) | Ren 2017 0.80±0.01 (re-verified) | Pfaff 2014 0.77±0.03; Hermans 2022 0.702±0.011 | NO (2/3 Massar–Popescu not in tree) |
| `sorkin_third_order_vanishes` | Sinha 2010, Kauten 2017 (derived zero) | Cotter 2017 (κ not readable), Söllner 2012 (κ not readable); Rengaraj 2018 κ ≠ 0 is a caution, not a datum | YES (zero) |
| `hom_bosonic_ideal_matches_derived` / `hom_classical_ceiling_matches_derived` | HOM 1987 0.83±0.05; Lang 2022 0.99±0.01 (DOI dead) | Somaschi 2016 0.9956±0.0045 (1σ box exceeds 1 — containment issue) | YES |
| `g2_fock_one_eq_zero` / `classical_quantum_g2_zero_boundary` | Beveratos 2002 0.07±0.02; thermal 2; coherent 1 | Somaschi 2016 g²(0) = 0.0028±0.0012 | YES |
| `vonNeumannEntropy_le_log_finrank` (S ≤ log d) | holevo_qubit_bound 1±0.02 (DOI dead, year wrong) | covered numerically by Williams 2017 | general Holevo χ ≤ log d NOT in tree (S-tier to add) |
| `orthogonalization_time_bound` (MT), ML axiom, Lloyd 2/π | three theoretical constants; `ml_axiom_predicts_action_datum_in_Ici` | Bason 2012 (no numeric ratio) — lead | coefficient bands YES; ML inequality is an axiom |
| `uncertainty_principle` (Robertson) | HeisenbergMetrologyTest (GLM, Nagata) | LIGO O4 2023 4.0/5.8 dB, Vahlbruch 2016 15 dB — leads (no ± in reachable text; quadrature CCR absent) | NO as stated |
| `einselection`, `no_broadcast_superposition` | none | Hornberger 2003 (~15 %/5 % aggregate), Brune 1996 — leads | NO (no rate model) |
| `objectivity_geometrically_bounded`, `redundancy_le_of_capacity`, `casBroadcast_plateau` | Chen 2019 fidelities 0.859±0.002 / 0.703±0.004 (tests biseparability, not redundancy) | Unden 2019 (plateau/redundancy in figures only) — lead | plateau ideal YES; biseparable 1/2 NO |
| `bekensteinBound`, `LandauerAccounted` | bfThermo self-measurement; BekensteinTest (QG agent); LandauerTest Bérut/Jun (info-theory agent) | Yan 2018 (equality curves), Islam 2015 (S₂ ≈ 0.5, no σ) — leads | NO |
| `born_rule_from_envariance`, `HO_energy_eigenstate`, `DirichletEigenmode.freq_ge`, `quantum_no_cloning_from_constructors`, `physproof_A4_empirical`, Bridge `InformationMassGap` | Sorkin (indirect); COVibration (proved miss); none; cloning nodes; nine PDG rows; none | leads only | — |

## 3. Gap list

1. **Holevo bound proper is absent.** The repo has `S ≤ log d` and two instance-level `*_holevo` facts; `χ(ensemble) ≤ log d` is a few lines from `vonNeumannEntropy_le_log_finrank` + `vonNeumannEntropy_nonneg` once an ensemble average is defined. Until then every "Holevo" node is a dimension-count node.
2. **Optimal-cloning ceiling (≤ 5/6)** is cited, not proved; only achievability is derived. The Sym² substrate in `CloningOptimality.lean` is the right starting point.
3. **Teleportation classical ceiling 2/3** (Massar–Popescu) is a literal; three verified data (Ren, Pfaff, Hermans) now wait on it.
4. **Contextuality and Leggett–Garg** have no definitions at all, although the Pauli/±1-enumeration idiom used for GHZ delivers the Peres–Mermin window in ~120 lines and the LG classical edge in ~10.
5. **Decoherence rates**: `einselection` is a `Tendsto` statement; nothing predicts a rate, so Brune/Hornberger cannot be nodes.
6. **Quadrature CCR as bounded operators** is absent, so squeezing data cannot test `uncertainty_principle`.
7. **Quantum-Darwinism experiments test the wrong quantity in the repo**: the Chen 2019 node is a fidelity/biseparability test; the redundancy and plateau theorems have no datum.

## 4. Citations I could not resolve or reproduce

- `10.1103/PhysRevLett.121.020503` (`holevo_qubit_bound`, InformationTheoryBenchmarksTest.lean:264): 404 at Crossref and doi.org; record also says `year := 1973` for a 2018 PRL; value 1 ± 0.02 has no identified table. **Defect.**
- `10.1364/OE.462442` (`hom_dip_on_chip_modern`, HOMDipTest.lean:193): 404 at Crossref and doi.org; a Crossref bibliographic search for an on-chip HOM paper by "Lang" in Optics Express 2022 finds nothing. **Defect; Somaschi 2016 is a verified replacement.**
- `heisenberg_phase_scaling` (QuantumAlgorithmBenchmarksTest.lean:281): the value 0.85 ± 0.04 "exponent" is attributed to Higgins 2007; the full text reports Δφ ≈ 1.56π/N and N = 378, never a fitted exponent. **Cannot be reproduced.**
- `mermin_ghz_pan_2000` 2.83 ± 0.09: Nature page not accessible; a secondary source quotes 71 % visibility ⇒ 2.84. Needs a human read of the primary.
- `aspect1982` 2.70 ± 0.015: the commonly printed value is 2.697 ± 0.015 — a rounding to confirm against the primary.
- Rauch 2018 (S = 2.6457 / 2.6281) and Li 2018 (J_CH = −1.405e-4): resolved DOIs, but no ± printed in accessible text; Knee 2012 (f = −0.296) likewise. Bouwmeester 1997, Cotter 2017, Söllner 2012, Bason 2012, Yan 2018, Unden 2019, Islam 2015, Hornberger 2003, LIGO 2023, Vahlbruch 2016: resolved, numbers only in figures or absent.

## 5. Top-10 proposals (ranked by the priority rule; one line on derivability)

1. **BIG Bell Test ETH 2018** — S = 2.3066 ± 0.0012, DOI 10.1038/s41586-018-0085-3. Window (2, 2√2] from `chsh_inequality` + `chsh_tsirelson_ceiling`, exactly as `chsh_tsirelson_matches_derived` already wires it.
2. **Nadlinger 2022** — S = 2.677 ± 0.006, 10.1038/s41586-022-04941-5. Same derived window.
3. **Ansmann 2009** — S = 2.0732 ± 0.0003, 10.1038/nature08363 (read from the primary PDF). Same derived window; first solid-state CHSH.
4. **Rosenfeld 2017** — S = 2.221 ± 0.033, 10.1103/PhysRevLett.119.010402. Same derived window; atom-atom loophole-free.
5. **Erven 2014** — M = 2.77 ± 0.08, 10.1038/nphoton.2014.50. Window (2, 4] from `mermin_lhv_le_two` + `norm_merminOp_eq_four` (both already wired in MerminGHZTest).
6. **Williams 2017** — 1.665 ± 0.018 bits/qubit, 10.1103/PhysRevLett.118.050501. Window (log2 3, 2] from `sdc_log2_three_bracket` + `log2_four_eq_two`/`bell_basis_pairwise_orthogonal`.
7. **Somaschi 2016 g²(0)** — 0.0028 ± 0.0012, 10.1038/nphoton.2016.23. Window [0, 1/2) from `g2_fock_one_eq_zero` + `classical_quantum_g2_zero_boundary`.
8. **Weihs 1998** — S = 2.73 ± 0.02, 10.1103/PhysRevLett.81.5039; **Zhang 2022** — 2.578 ± 0.075; **Hensen 2016** — 2.35 ± 0.18; **Matsukevich 2008** — 2.22 ± 0.07: all the same derived CHSH window.
9. **Kirchmair 2009 / Amselem 2009** (KS, 5.46 ± 0.04 and 5.4550 ± 0.0006) — priority 2 now; priority 1 once the Peres–Mermin Pauli module (row/column products = ±1 by `simp`, 9-variable ±1 enumeration for the bound 4) lands.
10. **Pfaff 2014 / Hermans 2022** (teleportation 0.77 ± 0.03, 0.702 ± 0.011) — priority 2; the 2/3 edge is a literal until the one-qubit measure-and-prepare bound is derived; **Somaschi 2016 HOM** 0.9956 ± 0.0045 — priority 2 only because its 1σ box exceeds the hard ceiling 1 by 1e-4 and the repo's box-containment convention would reject it; **Robens 2015 LG** K = 1.435 ± 0.074 — priority 2 (classical edge derivable in one line).

## 6. Things that looked wrong in the repo

- Three provenance defects: the dead Holevo DOI (+ wrong year), the dead Lang 2022 HOM DOI (no such paper found), and the unreproducible Higgins 0.85 ± 0.04 exponent.
- `BellTheorem.tsirelson_bound` is only `2√2 = √8 ∧ 2 < 2√2`; the quantum ceiling is `TsirelsonBound.chsh_tsirelson_ceiling`. Any prose citing the former as "Tsirelson's bound" overstates it.
- `QuantumDarwinismTest` validates GHZ-class fidelity, while every objectivity theorem in `ObjectivityBound.lean`/`Redundancy.lean` is about mutual information and redundancy: the experiment and the theorems do not meet.
- The Sorkin node's falsifier `third_order_interference_theory_falsified` reads any κ ≠ 0 as a refutation; Rengaraj 2018 (NJP 20, 063049) measures κ up to 6 % from non-classical paths with the Born rule intact. The theorem's additive-amplitude hypothesis is what the node's docstring must name.
- `holevo_qubit_bound` and the benchmark label it as a "Steklov / Rome experimental validation" — there is no experiment behind the 1 ± 0.02.
- The benchmark row for `lamas_linares_photon_cloning_fidelity` reads "Bužek-Hillery: F ≤ 5/6" as if derived; only achievability is a theorem.
- A 1σ box that straddles a hard physical edge (Somaschi HOM 0.9956 ± 0.0045 vs ceiling 1) is rejected by `consistentWith (Set.Icc lo hi)`; the scaffold has no convention for edge-saturating data.
