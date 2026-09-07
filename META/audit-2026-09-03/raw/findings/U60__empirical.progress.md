# U60 empirical progress
DONE: SpectralTest.lean (all 658 lines), TopQuarkTest.lean (417), WBosonTest.lean (521). 12 findings written.
Per-record source status:
- rydbergFrequency: CODATA 2018 3.2898419602508(64)e15 Hz — consistent with file; CODATA 2022 = 3.2898419602500(36)e15 (file retains 2018 deliberately, pass-23 exact gap). OK.
- hydrogen_1s_2s: Matveev 2013 2466061413187018(11) Hz, 4.5e-15 — CONFIRMED (INSPIRE). Stale Parthey prose (finding 009).
- top_mass_cms: DOI 10.1103/PhysRevLett.132.252001 DOES NOT EXIST (Crossref 404, INSPIRE 0). Value = ATLAS+CMS combination PRL 132 261902 (finding 001).
- top_mass_atlas: arXiv:2404.06586 is a math paper; value matches no source (finding 002).
- top_mass_world: PDG 2024 172.57±0.29 plausible (PDG 2025 update shows 172.56±0.31; PDG 2026 172.60±0.27) (finding 012).
- w_boson_mass_cms: 80360.2±9.9 MeV CONFIRMED; now Nature 652, 321 (2026) (finding 007).
- z_boson_mass_pdg: PDG 2024/2025 91.1880±0.0020 CONFIRMED; PDG 2026 91.1879 (finding 012).
- w_boson_mass_cdf: 80.4335±0.0094 as cited; published as PASS of SM bound (finding 005).
NEXT: none — unit complete.
OPEN QUESTIONS: WebSearch budget exhausted (200/200) — used WebFetch (INSPIRE API, Crossref, NIST, PDG PDFs) instead. Could not fetch PDG 2026 top-quark review headline average text (only summary table).
