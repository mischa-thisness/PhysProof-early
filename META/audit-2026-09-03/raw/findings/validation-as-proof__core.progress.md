# validation-as-proof / core — progress (2026-09-05)

## DONE
- Read: CLAUDE.md core principles + SVP; PROTOCOLS.md 1-60; papers-index SKILL.md line 63; Papers/README.md rows (49, 69, 87); META audit 2026-07-26 sections (§3 fabricated source, §3 characterization errors, §5 items 2-3, §7 internals, Papers/README defects); mechanical-baseline lines 331, 379. Paper has NO per-paper README.md.
- Read WHOLE served HTML (454 lines) via tag-stripped body text in 9 sed chunks; TOC anchors all resolve; no SVG/img/figure elements; no KaTeX/raw LaTeX; bundle JS byte-identical to index.html minus the two Google-font <link> lines.
- md ↔ html: sentence-level diff -> html lacks the md "## Corrections (2026-07-26)" section and retains "224 benchmarks" (md: 227). C-001.
- Lean names verified present: alpha_codata_shift_detected, rydbergEnergy_derived_eV, rydberg_consistent, 8 named *_matches_derived, it_from_bit, bells_theorem, TestablePrediction.falsify, Measurement.consistentWith, MutationTest.lean (4 classes + alpha_s), scripts/check-bound-widening.py (Makefile INTEGRITY_CHECKS test-bound-widening + .git/hooks/pre-commit), META roadmap doc, docs/WITNESS-DEPTH.md, session-271 journal quote verbatim.
- Census (.axiom-closure-census.json 2026-09-01): all 68 chip-regex *_matches_derived theorems absent from `impure` (pure kernel) — the "each sorry-free and axiom-clean" claim HOLDS.
- Bounds: 9 of 10 listed intervals match Lean; α^{-1} misprinted (C-005). CODATA 2018/2022 α bands match. consistentWith semantics = 1σ-interval ⊆ bound (C-007).
- Arithmetic recomputed: Ry 13.6057 eV ✓; BCS 3.5278 ✓; 3.13σ ✓; Z 7.7%/0.0022% ✓; J/ψ 6.5% ✓; 70/163=42.94 ✓; 15–20%×42.9%=6.4–8.6 (stale, C-003); roadmap 120/58/46 = 54/26/21 ✓ of 224 (C-020).
- Live counts today: experiments 282 / files 76 (83 .lean) / axioms 158 (strat) 160 (matrix) / coverage 40.0% / derived 68.
- Web: arXiv 2603.08139 = March 2026 (C-010); arXiv 2510.26094 = Oct 2025; Crossref Mugnier OOPSLA2 3642–3668; Hubert Nature 651:607–613; Crossref Wheeler ch.19 pp.309–336 = Feynman and Computation (C-009); Wikipedia Digital physics no longer carries the quoted sentence (C-008).
- Findings written: C-001 … C-023 (23 lines).

## NEXT
- (optional) verify seL4 line counts (340 asm / 1,200 boot), IEEE 1012 "four mentions", ERC Synergy 712/€500M/48, Cluster 4 €678.3M — all unverifiable offline within budget; WebSearch budget exhausted (200/200), WebFetch to dl.acm.org / nature.com / taylorfrancis 403.

## OPEN QUESTIONS (unevidenced, not filed)
- Provenance of "28.9% at session 646" and "42.9% = 70/163 at s676": no journal string match (grep 28.9 / 42.9 / '70 of 163' across JOURNAL/); likely taken from the dashboard matrix at the time. README.md line 544 prints "28.7% of 158 axioms" while .axiom-dependency-matrix.json says 40.0% (64/160) — a README/matrix disagreement outside this unit; flagged for the README auditor.
- Wheeler's Zurek-volume pagination (pp. 3–28 from memory; Wikipedia gives the 1989 Tokyo proceedings pp. 354–368) — could not fetch a primary record; C-009 rests on the Crossref chapter-19 match.
- "(Lean Community, 2025) >283,000 theorems July 2026" — unverifiable (stats page not fetched).
- Paper says AWARENESS "cites Wheeler (1990) as its sole substrate citation" — OSR zero-mention confirmed (no 'Ladyman' under Papers/awareness/), "sole" not checked.
