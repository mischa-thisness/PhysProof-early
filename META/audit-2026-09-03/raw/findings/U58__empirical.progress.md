# U58 empirical progress — COMPLETE
DONE (read in full, every Measurement/TestablePrediction checked): BBNDeuteriumTest, BlackHoleShadowTest, BlackHoleTest, CMBTest, ClassicalAndPTATest, CyclicUniverseTest, GW250114RingdownTest, GravitationalWaveTest, NeutronInterferometryTest, PrecisionGRTest
Findings: 17 (001-017) in U58__empirical.jsonl — 1 major (EMPRESS 2022 Yp outside helium band), 10 minor, 6 enhancement.
Lean probe (agents/U58/probe1.lean) compiled clean: confirms 001 (¬consistentWith SBBN 2σ band), 002 (EMPRESS fails band, disjoint from prediction), 004 (#print instance band), 009 (dimension = energy), 010 (duplicate literals rfl), 011 (slack ratio 3.3e11).
Mechanical-baseline leads (unused-hyp low-conf on gw170817_chirp_mass_envelope_derived / gw170817_total_mass_floor_derived): DISMISSED — hypotheses are consumed inside nlinarith/linarith hint terms; statements true (corner check 1.17..2.16 → Mc^5 ∈ [1.10, 23.5] ⊆ [1,32]).
Census: 0 impure decls in unit; sorry-db: 0 records in unit. "Zero axioms beyond kernel" claims hold.

Per-record source status:
- Cooke 2018 D/H 2.527±0.030: VERIFIED (arXiv 1710.11129 abstract)
- Pitrou 2018 Yp 0.24709±0.00017: VERIFIED (abstract); D/H 2.459±0.036, Li 5.62±0.25: from memory of Table (not in abstract) — high confidence
- Planck 2018 Ωb h² 0.02237±0.00015, H0 67.36±0.54, ΩΛ 0.6847±0.0073: memory (standard) — high confidence; year stamping inconsistent (finding 015)
- Aver 2021 Yp 0.2453±0.0034: VERIFIED (arXiv 2010.04180)
- Sbordone 2010 Li 1.6±0.3: rough transcription of A(Li)=2.199±0.086 — acceptable
- EMPRESS 2022 Yp 0.2370 +0.0034/-0.0033: VERIFIED (arXiv 2203.09617) → finding 002
- Pitrou 2021 LUNA 1.8σ: VERIFIED (arXiv 2011.11320) → finding 003
- EHT M87 42±3, Sgr A* 51.8±2.3, θ_g 3.8±0.4 / 5.125: memory — high confidence; EHT 2018 M87 43.3 +1.5/-3.1: VERIFIED (A&A 681 A79 abstract) → finding 017
- Fixsen 2009 T=2.7255±0.0006: memory — high confidence
- Riess 2022 73.04±1.04: memory — high confidence; CCHP 2024 70.39±1.22±1.33 VERIFIED (arXiv 2408.06153) — inside [60,75], no event
- Park 2017 42.9799±0.0009: VERIFIED (IOP abstract)
- NANOGrav 2.4 +0.7/-0.6 e-15: VERIFIED (arXiv 2306.16213)
- GW170817 chirp 1.188 +0.004/-0.002 (source frame), total 2.74: memory — high confidence
- GW250114 spectroscopy (δf220 0.02±0.02, δτ220 -0.01 +0.10/-0.09, δf221 0.09 +0.29/-0.30, ΔM 0.02 +0.07/-0.06, Δχ -0.01±0.11, f220 251.7 +5.1/-5.0, τ220 4.09 +0.42/-0.38, SNR 76/65/40): ALL VERIFIED (arXiv html 2509.08099)
- GW250114 areas 240000/400000 km²: not fetchable (abstract blocked) — matches LVK press figures from memory
- GW150914 masses: VERIFIED (arXiv 1602.03837): final mass is 62 +4/-4, NOT 62.2±3.7 → finding 012
- Cassini γ-1 = (2.1±2.3)e-5: memory — high confidence
- LLR β-1 = (4.1±7.8)e-5: UNVERIFIED (Williams 2012 abstract lacks β; Hofmann 2010 abstract inaccessible) — not filed
- Weisberg-Huang 2016 ratio 0.9983±0.0016: VERIFIED (arXiv 1606.02744)
- Littrell 1997 ratio 0.992±0.001: UNVERIFIED (APS paywalled) — ~0.8% deficit consistent with literature memory; not filed
- Egan-Lineweaver 3.1 +3.0/-1.7 e104: VERIFIED (arXiv 0909.3983)
- Carroll-Diachenko-Dulani arXiv:2605.30405: VERIFIED exists (May 28 2026)
- Gibbons-Hawking derived bands: recomputed (S_dS 3.26e122, T 1.9e-34 eV) — consistent with file's proved brackets
Negative controls / mutants: none present in unit (MutationTest.lean lives elsewhere).
