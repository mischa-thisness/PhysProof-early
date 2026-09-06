# gup / literature — progress
## DONE (2026-09-05)
- Findings 001-027 filed and JSONL-validated.
- Crossref batch over all 22 DOI entries (scratch gup_crossref.txt): all resolve to named works except pdg_2024 (001); minor: elitzur title (012), superk title 'in' vs 'of' (not filed, trivial), georgi_1975 vol absent in Crossref (vol 23 correct).
- Non-DOI entries: bilal_2008 fetched (019: Table 1 is the SM table, no N-4); tao_2014 (GSM 153 correct; misuse 027); montgomery_zippin_1955 OK; glimm_jaffe_1987 OK; georgi_1982 OK (Frontiers in Physics 54); wheeler_1990 publisher (023); jaffe_witten_2006 date (018); eriksson (004); cms_alphas_2015 (003; PDG 2024 QCD ref [716] confirms EPJC 75 186 is cited by PDG -- open question resolved); tooby_smith_2024 metadata OK, rename/merge to Physlib 2026-04-06 (025), coverage overclaim (026), 2HDM attribution (007).
- New literature: PDG 2026 edition IJMPA 41 2630011 (022); Physlib = PhysLean+Lean-QuantumInfo merge (025/026); Super-K bound unchanged in PDG 2026, Hyper-K 1e35 projection; Tooby-Smith 2603.08139 v2 (007); arXiv sweeps since 2026-05 for Spin(10)/SO(10) unification, Lie-group+Lean, Elitzur, Gleason found nothing bearing on the paper's claims (Baek 2607.18188/2607.23729 on Chow images of Spin(10) are pure-math, not relevant).
- name-exists-lint lines 879/938: 'New file ... estimated ~N LOC' -- future-work phrasing, honest; 928/948 checked below.
## NEXT
- Write .done, return structured output.
## OPEN QUESTIONS
- WebSearch budget was exhausted before this unit ran; sweeps used arXiv API, Crossref, GitHub API, OpenLibrary, pdg.lbl.gov, WebFetch only. No Isabelle/Mathlib Spin(10)-topology or Gleason-Yamabe formalisation was found, but the search was not exhaustive.
