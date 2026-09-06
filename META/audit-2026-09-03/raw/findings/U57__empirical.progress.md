# U57 empirical progress — COMPLETE
DONE: all 7 files read in full: CasimirQHETest, CondensedMatterBenchmarksTest, CondensedMatterClassicsTest, FQHEFractionalChargeTest, GrapheneQHETest, JosephsonTest, SuperconductorTest. 17 findings in U57__empirical.jsonl. Probe: scratchpad/agents/U57/probe.lean (compiled clean; confirms 004, 008, 011, 014).
NEXT: none.
OPEN QUESTIONS: WebSearch budget exhausted fleet-wide; APS abstract pages 403; Semantic Scholar elides APS abstracts. Unverified: Lamoreaux 1.01 centre (5% agreement confirmed via Wikipedia), Deaver-Fairbank precision (finding 015 at confidence 60), Bishop-Reppy coverage range (finding 006 at 80), de Picciotto/Dolev ±0.02 (abstracts give e/3, e/4 with no uncertainty — not flagged).
Per-record status:
- casimir_force_lamoreaux 1.01±0.05 — 5% agreement matches source; centre unverified. OK-ish
- casimir_force_decca 1.000±0.005 — MISMATCH vs cited PRL 91 050402 (<1%, 0.2-0.5 um) → 001
- qhe_resistance 1±0 — tautological/degenerate → 002
- qhe_alpha_inverse — CODATA 2018 value correct; 'QHE' attribution false; stale vs CODATA 2022 (in-file acknowledged) → 003
- josephson_constant_KJ_2019 / von_klitzing_constant_RK_2019 — truncated literal with uncertainty 0 → 004 (values otherwise correct SI)
- bcs_ratio_tin 3.46±0.1 / bcs_ratio_aluminum 3.4±0.1 — doi/year point to BCS 1957 theory paper; Kittel gives Sn 3.5 → 005
- helium4_lambda_temperature 2.1768±0.0001 — OK (ITS-90 / Donnelly-Barenghi)
- von_klitzing_1980_original 25812.8±0.2 — plausible; abstract not retrievable; not flagged
- debye_temperature_copper 343±5 — Martin 1960 DOI verified via Crossref; value matches Kittel; uncertainty unsourced (not flagged)
- bkt_universal_jump_temperature 1.18±0.05 — synthetic representative value → 006
- aluminum_coherence_length 1600±100 — value OK (Tinkham/Kittel); DOI wrong → 012
- depicciotto 0.33±0.02, dolev 0.25±0.02 — abstracts confirm e/3, e/4; uncertainties unverified; bands too wide → 008
- laughlin_1983 0.333±0.001 — theory constant as Measurement → 007
- graphene_rxy_nu2/6/10 — R_K/nu by construction with fabricated 2005 precision → 009
- graphene_berry_phase 3.14159±0.001 — pi truncated, fabricated precision → 010
- josephson_cgpm_1988 483597.9±0.2 — OK (Taylor & Witt DOI verified via Crossref; K_J-90 0.4 ppm)
- josephson_si_2019 — duplicate of KJ_2019, tautological bound → 014
- flux_quantum_deaver_fairbank 2.07±0.03 — precision unsupported → 015 (conf 60)
- shapiro_step_10ghz 20.7±0.5 — honestly labelled idealized, but pass:true & tautological bound → 014
- bcs_gap_ratio 3.53±0.02 — DOI resolves to a Mahler polynomial paper; theory value as measurement; disjoint from aluminum record → 011
- london_penetration_al 50±5 — mislabelled as lambda_L (16 nm) → 013
- nb_critical_temp 9.25±0.02 — 'PDG/CRC Handbook', doi "" (already detected: uncited-measurement)
- ybco_critical_temp 92±1 — OK (Wu 1987: 93 K onset, inside interval)
Dimension mistags: 13 records → 017 (already in .dimensional-consistency-report.json)
New-data check (6): none found landing outside an encoded interval; CODATA 2022 alpha shift already proved in-file; graphene metrology (Ribeiro-Palau 2015) would REPLACE fabricated 2005 precision (009).
