# Ledger narrative — domain `condensed_thermo_compute` (agent D, session 921, 2026-10-07)

Companion to `ledger-condensed_thermo_compute.jsonl` (54 lines: 22 existing-coverage records, 32 proposals;
35 lines name an in-house theorem that supplies the bound; evidence grades: 16 value-verified,
37 source-inspected, 1 unverified). Every DOI below was resolved through Crossref, the
publisher redirect, Europe PMC, or the arXiv abstract page; the resolved title is recorded on each
ledger line. Where a number was read from the primary source the line says `value-verified`
and quotes the sentence/table; where only the title and abstract were reachable it says
`source-inspected` and the value is `null` rather than guessed.

## 1. Modules read (statement, not docstring)

| Module | Declarations with physical content | What is actually claimed |
|---|---|---|
| `Physics/CondensedMatter/BCSGapRatio.lean` | 8 (`bcsGapRatio`, `bcsGapRatio_mem_band`, …) | `2π e^{−γ_E} ∈ [3, 252/65]` — genuine, width set by Mathlib's `γ_E ∈ (1/2, 2/3)` |
| `Physics/CondensedMatter/JosephsonRelation.lean` | 15 | winding `iff` (`condensate_singlevalued_iff`), `flux_quantized`, AC relation `josephson_ac_voltage`, SI-exact `Φ₀`, `K_J`, `R_K` bands and the two exact identities |
| `Physics/CondensedMatter/BlochTheory.lean` | 4 | `BlochWave`, `BandStructure`, direct/indirect gap predicates — definitions only, Berry/Chern explicitly deferred |
| `Physics/CondensedMatter/BandGap.lean` | 4 | `ssh_has_band_gap` (Δ existential), `silicon_has_band_gap` (witness = 2-site chain; no 1.12 eV) |
| `Physics/CondensedMatter/TightBinding.lean`, `CrystalLattice.lean` | 11 + 13 | Hermitian/self-adjoint structure, reciprocal basis duality — no numbers |
| `Physics/Classical/Maxwell.lean` | 20 | `maxwell_3plus1`, Bianchi, gauge invariance — structural; massless by construction |
| `Physics/Classical/Noether.lean`, `Hamiltonian.lean`, `Lagrangian.lean`, `YangMillsClassical.lean` | 4 + 9 + 12 + 19 | conservation laws, EL ⇔ Hamilton, gauge covariance — no measurable number |
| `Foundations/InformationThermodynamics/ThermoTriangle.lean` | 25 | binds `landauer_erasure_jun`, `szilard_theoretical_ceiling`, `mandelstam_tamm_saturation_coefficient`; `triangle_numeric_hierarchy` (Jun < Bérut < MT) |
| `…/MargolusLevitin.lean` | 10 | `⟨E⟩·τ ≥ h/4` (axiom-discharged), constant pinned exactly to `h/4` (s919) |
| `…/UltimateLaptop.lean`, `SolarComputeSubstrate.lean`, `GaiaSimulation.lean` | 15 + 31 + 60 | Lloyd ceilings, solar Landauer/Bekenstein rates, biosphere brackets — rational arithmetic on IAU/SI literals |
| `Foundations/Cognition/A2Constraint.lean` | 7 | `landauerCeiling P T l = P/(k_B T l)`; `a2Landauer_entailed_by_physics` (genuine, Landauer law as premise) |
| `Foundations/Complexity/PhysicalSearchBudget.lean` | 3 | `universeOps_lloyd2002 := 10^120` (def, no error bar — correctly not a Measurement) |
| `Foundations/CellularAutomata.lean`, `ReversibleComputation.lean` | 9 + 9 | injectivity/bijectivity; `bennett_reversibility` is a vacuous existential (docstring admits) |
| ItFromBit / AlgorithmicInfo / ProofEconomy | grep for joule/kT/Landauer/Bekenstein | nothing quantifies a physical cost beyond prose; skipped as computability |

Validation files mapped: `CondensedMatter/{CasimirQHE,CondensedMatterBenchmarks,CondensedMatterClassics,FQHEFractionalCharge,GrapheneQHE,Josephson,Superconductor}Test`, `LandauerTest`, `InformationEngineTest`, `UltimateLaptopTest`, `SolarComputeTest`, `DigitalTest`, `COVibrationTest`, `CognitiveArchitectureTest`, `QuantumSpeedLimitTest`, plus the 28 condensed-matter and in-scope information-theory rows of `data/experiment-benchmark.json`.

## 2. Coverage map (declaration → existing experiments → proposed)

| Declaration | Existing `Measurement`s | Proposed (verified) |
|---|---|---|
| `bcsGapRatio_mem_band` | `bcs_gap_ratio` (WRONG DOI), `bcs_ratio_tin`, `bcs_ratio_aluminum` (cite theory paper) | Townsend & Sutton 1962 (correct DOI), Giaever & Megerle 1961, Carbotte 1990 Table IV, H3S/LaH10 (lead) |
| `josephsonConstantGHzPerVolt_mem_band`, `josephson_ac_voltage` | `josephson_constant_KJ_2019`, `josephson_si_2019`, `josephson_cgpm_1988`, `shapiro_step_10ghz` | Tsai 1983 universality (2×10⁻¹⁶, secondary), Jain 1987 (lead) |
| `fluxQuantumFemtoWeber_mem_band`, `flux_quantized` | `flux_quantum_deaver_fairbank` | Doll & Näbauer 1961 (value null) |
| `vonKlitzingConstantOhm` | `von_klitzing_constant_RK_2019`, `von_klitzing_1980_original`, `qhe_resistance` (definitional) | Ribeiro-Palau 2015 graphene/GaAs agreement, σ = 8.2×10⁻¹¹ (value-verified) |
| `laughlin_pumped_charge` | de Picciotto 1997, Dolev 2008, Laughlin 1983 | Saminadayar 1997 e/3 |
| `graphene_berry_phase_matches_derived` | Berry phase π; ν=2,6,10 plateaus (SI-exact values dressed as data) | — |
| (no Casimir derivation) | Lamoreaux 1997, Decca 2003 | Mohideen & Roy 1998 (1 %), Decca 2007 (0.19 %) |
| `landauer_unit_matches_derived` / `landauerCeiling` | Bérut 2012, Jun 2014 (value NOT reproducible), `landauer_energy_310K_J` | Hong 2016 (1.45 ± 0.35 kT), Gaudenzi 2018 (1.236 ± 0.347 kT ln 2), Jun corrected (1.024 ± 0.043), Dago 2021, Yan 2018, Aimet 2025, Peterson 2016, Green500 ops/J |
| `szilard_ceiling_matches_derived` | Toyabe 2010 (WRONG quantity), Koski 2014 PRL (not the headline), Szilard ceiling | Toyabe corrected (0.062 kT, I = 0.22), Koski PRL headline (~0.7 kT ln 2), Koski PNAS Szilard engine, Paneru 2018 |
| `margolus_levitin_action_lower_bound` (axiom) | MT/ML/Lloyd theoretical coefficients | Gaudenzi W·τ = 2.31×10⁻²³ erg·s vs h/4, Ness 2021 crossover |
| `liter_laptop_lloyd_ceiling` | Lloyd 2000, 2003 laptop, M4 Max (no DOIs) | — (Frontier not fetched) |
| `sunLandauerRate_ops_per_s`, `sun_bekenstein_*` | Landenmark 2015 (uncertainty understated), Bar-On 2018 (biomass, not neurons) | — |
| `co_harmonic_prediction_matches_derived` | CO ratio 0.98760 (fail = correct refutation) | Morse companion ΔG(5/2)/ΔG(3/2) = 0.987445 |
| `maxwell_3plus1` (massless by construction) | — | PDG 2024 photon mass < 1×10⁻¹⁸ eV; Williams 1971 < 1×10⁻¹⁴ eV |
| `silicon_has_band_gap`, `BlochWave` | — | Bludau 1974 Si gap, Ben Dahan 1996 Bloch oscillations (leads) |
| Jarzynski / Crooks (no theorem) | — | Liphardt 2002 (ΔG within kT/2), Collin 2005 (leads) |

## 3. Things in the repo that look wrong (most valuable findings first)

1. **`bcs_gap_ratio` DOI is a different paper.** `10.1098/rspa.1961.0189` resolves to *On the zeros of the derivative of a polynomial* (Proc. R. Soc. A 264(1317):145). The intended Townsend & Sutton paper is Phys. Rev. **128**, 591 (**1962**), DOI `10.1103/PhysRev.128.591`. Journal, year and DOI are all wrong on a `Measurement` that `bcs_gap_ratio_matches_derived` consumes.
2. **`10.1007/b97452` ("Tinkham 2004") resolves to Vretblad, *Fourier Analysis and Its Applications* (GTM, 2003).** Used by `london_penetration_al`, `aluminum_coherence_length` and the SuperconductorTest dashboard ref block.
3. **`holevo_qubit_bound` DOI `10.1103/PhysRevLett.121.020503` does not resolve (Crossref 404)** and the row's year (1973) and lab do not match a 2018 PRL. (In-scope file `InformationTheoryBenchmarksTest`, overlaps the quantum-info agent.)
4. **`toyabe_info_engine_work_ratio = 0.28 ± 0.04` is the wrong quantity.** Toyabe et al. report ⟨ΔF − W⟩ = **0.062 k_BT** per cycle with I = 0.22 nats; 28 % is the *efficiency* ⟨ΔF − W⟩/(k_BT·I). The row's unit string says W_ext/kT, and `toyabe_fraction_of_ceiling_matches_derived` divides an efficiency by ln 2. The ±0.04 is not in the paper text.
5. **`landauer_erasure_jun = 0.99 ± 0.04 kT ln 2` is not reproducible.** Jun et al. Table I: asymptotic full-erasure work **0.71 ± 0.03 kT** = 1.024 ± 0.043 kT ln 2 — above 1, not below. The repo's Bérut row claims a raw "0.71 kT ± 0.05", which is Jun's number; the two rows look cross-attributed. `ThermoTriangle.triangle_numeric_hierarchy` and its "Jun lands below the limit" narrative rest on the 0.99. Bérut's own asymptotic value must be read from Nature 483 Fig. 3 (abstract and the 2015 J. Stat. Mech. companion give no number).
6. **`koski_set_demon_work_ratio = 0.30 ± 0.15 kT`** is not the PRL's headline: the paper says extracted work "tends to approximately 0.7 k_BT ln 2" (≈ 0.485 kT) at low error, outside the row's 1σ band. The cleaner Szilard datum is the sibling PNAS paper (DOI `10.1073/pnas.1406966111`).
7. **`biosphere_info_measurement` uncertainty understated ~7×**: source is 5.3 × 10³¹ (± 3.6 × 10³¹) Mb (± 68 %); repo stores 10³⁸ ± 10³⁷ bits (± 10 %). `biosphere_neuronal_rate_measurement` cites Bar-On 2018 (biomass) for a neuron-rate estimate with an invented ± 10 %.
8. **`bcs_ratio_aluminum` / `bcs_ratio_tin` cite BCS 1957 (theory) as the source of tunneling measurements**; `nb_critical_temp` has no DOI and `dimension := dimensionless` for a temperature; `qhe_resistance` carries year 2019 / lab NIST on the 1980 PRL.
9. **`graphene_rxy_nu10` (2581.280745 ± 0.001 Ω) and `graphene_rxy_nu2`** are the SI-exact R_K/ν to nine digits, not 2005 data (the 2005 papers resolved plateaus at the percent level); the file's hygiene note admits the value is the exact quotient. `shapiro_step_10ghz` is likewise an idealized-drive prediction, not Shapiro's 1963 datum (docstring admits).
10. **No Casimir derivation exists** (`grep casimir` in Physics/ hits only SU(N) Casimir operators); the K5 brick `CasimirModeSum.lean` is unbuilt, so both Casimir rows have asserted bands.
11. **`bennett_reversibility`** is closed by `steps = []`, `init = f` — inhabitation-only; nothing experimental can bear on it.
12. The CO fail row is **correct**: `(ω_e − 4ω_ex_e)/(ω_e − 2ω_ex_e) = 2116.66034/2143.23696 = 0.987600` reproduces the stored rational; the harmonic model is genuinely refuted and the theorem says so. Its only caveat: the two constants are fitted Dunham coefficients, so the "measured" ratio is itself model-mediated.

## 4. Citations I could not resolve or could not read

- `nb_critical_temp`: no DOI in repo (replacement: Finnemore 1966, resolved).
- APS abstracts (Townsend & Sutton 1962, Giaever & Megerle 1961, Finnemore 1966, Tsai 1983, Jain 1987, Doll & Näbauer 1961, Williams 1971, Ben Dahan 1996, Deaver & Fairbank 1961): DOI resolved via Crossref, but `link.aps.org` returns 403 and Semantic Scholar elides APS abstracts — per-material values are `null` and must be transcribed by the author wave.
- Publisher pages for Nature Physics (Gaudenzi, Toyabe, Aimet) cookie-wall; numbers were taken from the arXiv PDFs (Gaudenzi v2, Toyabe v2, Jun v1, Koski v1 read page-by-page).
- Koomey 2011 doubling time (1.57 yr) and Decca 2007 central ratio: title resolved, number not read from the primary.
- Not attempted (would have been unverified): López-Suárez 2016 sub-kT logic gate (Nat. Commun. 7, 12068), Saira 2020 flux-logic erasure, Capitani 2017 H3S gap, Frontier/El Capitan TOP500 entries, Bérut 2012 Fig. 3 asymptote.

## 5. Gap list (declarations with physical content and no experiment that can reach them)

- `silicon_has_band_gap`, `ssh_has_band_gap`: existential Δ; Si/GaAs gaps cannot test them until a diamond-lattice sp³ model with a numeric gap exists.
- `BlochWave` / `BandStructure`: no Bloch-oscillation or effective-mass theorem.
- Noether / Hamilton / Lagrange / Yang–Mills classical: conservation and equivalence theorems, no number; energy-conservation *bounds* would require a specific system model.
- `margolus_levitin_action_lower_bound`: an axiom — experiments cover, never retire; `(E·τ)/ℏ ≥ π/2` dimensionless form is still not a theorem (s889 note).
- Jarzynski / Crooks / canonical ensemble: absent entirely — the F3 keystone; every information-engine node's inequality is a cited premise.
- Casimir π²ħc/240d⁴, Debye T³, London λ_L, McMillan T_c, TKNN quantization: absent; the matching rows are literals.
- `reversible_CA_information_conservation`, `bennett_reversibility`: combinatorial / vacuous; adiabatic-logic demonstrations have no theorem to land on.

## 6. Top-10 proposals, ranked

1. **Jun 2014 data correction** (1.024 ± 0.043 kT ln 2, value-verified, Table I) — floor derivable from `landauer_unit_matches_derived`; fixes a live hierarchy theorem's narrative.
2. **Toyabe 2010 data correction** (0.062 kT with I = 0.22 nats; efficiency 28 %, value-verified) — the ln 2 / kT·I ceiling enclosure is already derived; retires a category error.
3. **Hong 2016 nanomagnet Landauer** (1.45 ± 0.35 kT at 300 K, value-verified) — first storage-technology rung; floor derivable; needs its own band (upper edge 2 is conventional).
4. **Gaudenzi 2018 molecular-nanomagnet Landauer** (1.236 ± 0.347 kT ln 2 at 1 K, value-verified) — cryogenic rung; floor derivable.
5. **`bcs_gap_ratio` DOI fix → Townsend & Sutton 1962** (resolved) — the derived band `bcsGapRatio_mem_band` already exists; per-material values to transcribe.
6. **Koski 2014 PRL headline** (~0.7 kT ln 2 at ε = 0.02, source-inspected) or **Koski PNAS Szilard engine** (resolved) — replaces an unreproducible row under the exact ln 2 band.
7. **Gaudenzi energy–time cost** (W·τ = 2.31×10⁻²³ erg·s vs h/4, value-verified) — first lab datum under the ML constant `piHbarHalfJouleSeconds_eq_planck_div_four`.
8. **Ribeiro-Palau 2015 QHE universality** (σ = 8.2×10⁻¹¹, value-verified) — replaces the definitional `qhe_resistance`; bound is exact 0 but the TKNN layer is absent (asserted).
9. **Green500 JEDI 72.733 GFlops/W vs Landauer ceiling at 300 K** (3.48×10²⁰ ops/J, derivable from `landauerCeiling`) — priority 1 by derivability, held at 2 for lack of a DOI.
10. **PDG 2024 photon-mass limit < 10⁻¹⁸ eV / Williams 1971 Coulomb test** (value-verified from the PDG listing) — covers the massless assumption in `maxwellAction`; definitional bound.

Honourable mentions with derived bounds but `null` values pending transcription: Doll & Näbauer 1961 (`fluxQuantumFemtoWeber_mem_band`), Dago 2021 (1 % Landauer, tightest rung), Saminadayar 1997 (`laughlin_pumped_charge`), Morse companion to the CO row (pure algebra once a Morse level def exists).
