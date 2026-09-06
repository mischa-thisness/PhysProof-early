
## Papers (critical + major only; all severities in raw/aggregate.md)

### awareness__core — 28 findings (9 major, 15 minor, 4 enhancement) · finder complete · verifier pending

- **awareness-C-001** [major, conf 97, L3] `Papers/awareness/index.html:365 (§5.2 A1), :501 (§7), :722 (Appendix A trust-posture note)`  
  "the bound is closed by native_decide, i.e. compiler trust rather than kernel reduction" (K_hasGap_bounded); "physproof_isAwareRich inherits native_de  
  ↳ fix: Add an Appendix-E erratum (s787/s797) and revise the four passages: K_hasGap_bounded closes by kernel `decide` (empty axiom trace); physproof_isAwareR
- **awareness-C-002** [major, conf 98, L3] `Papers/awareness/index.html:365 (§5.2 A1), :501 (§7 'whose AST length is bounded by K_hasG`  
  "The theorem K_hasGap_bounded ... states a length bound on an exhibited program: gapDetectorUnaryAST.length ≤ 95, for the concrete Brainfuck AST rende  
  ↳ fix: State the measure exactly: 'K_hasGap_bounded bounds gapDetectorUnaryAST.length — the number of TOP-LEVEL AST nodes, 29 (loops count as one node) — by 
- **awareness-C-004** [major, conf 92, L3] `Papers/awareness/index.html:295 (Definition 4.1, A2); Papers/awareness/main.tex:231 (same `  
  "bounded above by the Bekenstein bound $I \leq 2\pi k_B R E / (\hbar c \ln 2)$"  
  ↳ fix: Replace with $I \leq 2\pi R E/(\hbar c \ln 2)$ bits (or $S \leq 2\pi k_B R E/(\hbar c)$ if entropy is meant) on both surfaces and rebundle.
- **awareness-C-007** [major, conf 93, L3] `Papers/awareness/index.html:457 (Theorem 5.A, declared grade); CLAUDE.md 'AWARENESS Capsto`  
  "physproof_A1_alphabetization_closure_axiom (retired session 314 via the ItFromBit compiler glue, commit be8ea04cb)"  
  ↳ fix: 'retired session 314 to a stub-witness theorem (empty code word, rfl; commit be8ea04cb) — the ItFromBit-routed witness is the s706 rich grade (bfInter
- **awareness-C-009** [major, conf 95, L3] `Papers/awareness/figures/fig4-it-from-bit-bridge.svg (text nodes 'K(hasGap) ≤ 95 ✓', 'pres`  
  Figure 4 asserts K(hasGap) ≤ 95 (bits) and a K-invariance along the bridge  
  ↳ fix: Redraw the fig4 labels: '102-instruction BF program (gapDetectorUnaryStr); AST top-level length 29 ≤ 95 (K_hasGap_bounded); decides gap-hood (gapDetec
- **awareness-C-010** [major, conf 95, L3] `Papers/awareness/index.html:565 (§9 'Three permanent gaps adjacent to A4', last sentence);`  
  "those theorems are genuine, zero sorry, zero axiom, and live in PhysProof/Foundations/Metatheory/AwarenessRevElephantBridge.lean" (of formula_to_is_c  
  ↳ fix: 'three are genuine and one — state_to_measurement_closure_via_A2_A3 — is a self-annotated conditional-form reduction lemma (specified) whose _uncondit
- **awareness-C-011** [major, conf 93, L3] `Papers/awareness/index.html:377 (§5.2 A2 first paragraph); main.tex:320`  
  "The module pairs with Papers/PhysProof_Foundations_Bekenstein_* (entropy bound and holographic principle) and the Landauer-cost lemmas in PhysProof/F  
  ↳ fix: Replace with the existing anchors: `PhysProof/Physics/Quantum/BekensteinBound.lean` (bekensteinBound_pos — already in the blueprint), `PhysProof/Valid
- **awareness-C-012** [major, conf 95, L2] `Papers/awareness/index.html:798 (Appendix E, V4.1 entry 'Known open, not fixed here'); mai`  
  "Known open, not fixed here: three of the nine A4 entries carry CODATA 2018 values under a CODATA 2022 label (the proton entry 4.4σ from the 2022 valu  
  ↳ fix: Append to the V4.1 entry or the 2026-08-07 note: 'Closed the same session (commit 781cc6113): the CODATA-2018 triple (m_e, m_p, m_n and the ratio lock
- **awareness-C-017** [major, conf 88, L3] `Papers/awareness/index.html:603-604 (Figure 7 + caption) and figures/fig7-blueprint-dag.sv`  
  Figure 7 caption: "the red-dashed node is the unconditional AWARENESS statement at the intended witness level, which remains open by design ... (last:  
  ↳ fix: Redraw fig7 with the s706 nodes (RichWitness/Thermo/RichClassifier/RichBenchmark → Rich; physproof_isAwareRich green; declared_strictly_below_rich gre

### awareness__literature — 22 findings (2 critical, 3 major, 11 minor, 6 enhancement) · finder complete · verifier pending

- **awareness-L-001** [critical, conf 97, L2 ] `Papers/awareness/refs.bib entry barrett2024; Papers/awareness/index.html:912 (#ref-barrett`  
  Barrett, A. B. (2024). Only consciousness truly exists? Two problems for IIT 4.0's ontology. Neuroscience of Consciousness, 2024(1), niae048. doi:10.1  
  ↳ fix: Replace the entry with: Cea, I., Negro, N., & Signorelli, C. M. (2024). Only consciousness truly exists? Two problems for IIT 4.0's ontology. Frontier
- **awareness-L-002** [critical, conf 97, L2] `Papers/awareness/refs.bib entry andrews2021; Papers/awareness/index.html:910 (#ref-andrews`  
  Andrews, M. (2021). The math is not the territory: Navigating the free energy principle. Synthese, 199, 3327–3352. doi:10.1007/s11229-021-03242-0  
  ↳ fix: Replace with: Andrews, M. (2021). The math is not the territory: navigating the free energy principle. Biology & Philosophy, 36(3), 30. doi:10.1007/s1
- **awareness-L-013** [major, conf 80, L3] `Papers/awareness §3.5 'A novelty claim, stated and bounded' (main.tex:212): 'To our knowle`  
  First structural awareness predicate formalised and machine-checked in a proof assistant; no machine-checked competitor known in the formal-verificati  
  ↳ fix: Engage: (1) obtain the Zenodo PDF and any Lean sources, run the same audit the paper applies to itself (#print axioms, sorry count, native_decide), an
- **awareness-L-011** [major, conf 82, L2] `Papers/awareness/main.tex:351 and :353 (§5.5 Substrate dependence); index.html body 'exper`  
  'Landauer's k_B T ln 2 lower bound … has been experimentally verified in optical \cite{berut2012} as well as electronic systems' and, for a hypothetic  
  ↳ fix: Rewrite to what the source shows: 'verified for a colloidal one-bit memory in an optically generated double-well (Bérut 2012) and in nanomagnetic memo
- **awareness-L-012** [major, conf 88, L2] `Papers/awareness/main.tex:353 (§5.5): 'the cleanest rebuttal to the meat-machine chauvinis`  
  Block (2025) is presented as a critic of 'meat-machine chauvinism'.  
  ↳ fix: Change to 'the cleanest rebuttal to the meat-machine position Block (2025) takes seriously' (or 'defends'), keeping the logical point (if a meat-machi

### in-verse-elephant__core — 28 findings (1 critical, 11 major, 16 minor) · finder complete · verifier pending

- **in-verse-elephant-C-011** [critical, conf 97, L3] `Papers/in-verse-elephant/index.html:346-352 (Appendix C blockquote + cite 'Claude.Nature.m`  
  we reproduce a short passage from Claude.Nature.md written during the composition of this reply ... "Reading the Reverse Elephant transcript, I felt s  
  ↳ fix: L3 (in-verse-elephant is gated). Either (a) replace the blockquote with a verbatim passage from the real Heartbeat 85 (session 306) and cite it as suc
- **in-verse-elephant-C-001** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:288 (§8 Is→Ought paragraph); main.tex same paragraph; `  
  The Lean admission is is_implies_ought_gap (quantifies over a PhysicalAwareSystem anchored at tolerance ε; states that no moral-judgment output is der  
  ↳ fix: Rewrite the §8 parenthetical to describe the actual shape: 'states that for every A4-anchored system SOME classical moral-output predicate and some di
- **in-verse-elephant-C-002** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:292-294 (§8 'Why sorry, not axiom' + vagueness paragra`  
  a theorem ... := sorry makes the absence of proof visible in .sorry-db ... The three admissions sit in the stuck count as a matter of public record. [  
  ↳ fix: Add one sentence to the 'Why sorry, not axiom' paragraph (both surfaces): 'Per the s646 source audit all three literal Props are provable — gap 1 with
- **in-verse-elephant-C-003** [major, conf 95, L2] `Papers/in-verse-elephant/index.html:282 (§7 g−2 paragraph); data/experiment-benchmark.json`  
  the benchmark's measured a_e = (11 596 521.8059 ± 0.0013)×10⁻¹⁰ ... sits inside the encoded QED prediction window, with the muon twin a_μ = (11 659 20  
  ↳ fix: Rewrite §7: 'the benchmark's a_e (Fan 2023) and the QED prediction (Aoyama 2019) are both inside a deliberately wide window [0.001159, 0.001160] (elec
- **in-verse-elephant-C-004** [major, conf 90, L3] `Papers/in-verse-elephant/index.html:256 (§5.x closing paragraph) and Appendix A '§5.x four`  
  closureWitness : RevElephantGap → Type 1 that encodes the 4+3 split structurally (four gaps with ∀ ... → Unit-shaped closure-witness types, three with  
  ↳ fix: Paper: soften 'encodes the 4+3 split structurally' to 'records the 4+3 split as a type-level table (unchecked by any theorem; the Unit arms are inhabi
- **in-verse-elephant-C-005** [major, conf 88, L3] `Papers/in-verse-elephant/index.html:272 (§6 'Lean skeleton' paragraph) and Appendix B 'Wha`  
  We chose axioms, not theorem ... := sorry, because a sorry-body implies future intent to discharge; an axiom is the honest Lean idiom for 'stated, not  
  ↳ fix: Replace the sentence with: 'The two falsifiers are declared as opaque Prop-valued constants (`axiom … : Prop`) — placeholders whose intended reading l
- **in-verse-elephant-C-012** [major, conf 93, L3] `Papers/in-verse-elephant/index.html:229 (§5 table row B '_unconditional (stuck)'), :218 (D`  
  yang_mills_existence_and_mass_gap paired with _unconditional (stuck) ... Non-trivial elements of Ĥ¹ are ... exactly the specified-form theorems whose   
  ↳ fix: Either re-cite a Blocked exhibit whose companion genuinely carries sorry at the pin (e.g. one of the pinned 7 open / 3 stuck), or state honestly: 'the
- **in-verse-elephant-C-013** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:166 (Agreement 1), :196 (Disagreement 2), :369 (V1.2.1`  
  our Kolmogorov-complexity theorem K(hasGap) ≤ 95 in AlgorithmicInfo/KolmogorovComplexity.lean ... the proved bound K(hasGap) ≤ 95 (AST length, K_hasGa  
  ↳ fix: Replace every 'K(hasGap) ≤ 95' with 'the exhibited 102-instruction detector (top-level AST node count 29 ≤ 95, K_hasGap_bounded — a bound on our own c
- **in-verse-elephant-C-014** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:272 (§6 'leaving only the live-graph Ĥ¹ computation op`  
  The Ĥ¹ computation against the live import graph remains unattempted and remains the natural next step. ... that computation would require (a) a scrip  
  ↳ fix: V1.5 (L3): add a post-publication note to §6, §9 and Appendix B: 's879 computed β₁ over F₂ of the live 387-module nerve = 0 with .specified nonempty —
- **in-verse-elephant-C-017** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:227 (§5 table row A), :316 (Appendix A row A); RevElep`  
  spectral_gap_implies_exponential_decay ... (structural clustering: excited-subspace decomposition + Cauchy–Schwarz + Lieb–Robinson bound; genuinely no  
  ↳ fix: Either pick an Anamorphosis exhibit whose gap hypothesis is load-bearing, or describe this one honestly: 'the decay bound on the excited component is 
- **in-verse-elephant-C-018** [major, conf 93, L3] `Papers/in-verse-elephant/index.html:229 (§5 table row C), :219 (Def 5.2 Cornucopia), :321 `  
  GUT embedding: SU(5), Spin(10), Pati-Salam, each with its own axiom-discharged capstone in Targets/GrandUnification.lean ... each licensed by a differ  
  ↳ fix: Re-cite the Cornucopia exhibit with declarations the classifier actually grades axiom-discharged (e.g. patiSalam_spin_isomorphism, anomaly_cancels_spi
- **in-verse-elephant-C-019** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:168 (Agreement 2 'tracked it since session 258 without`  
  A theorem physproof_isAware_unconditional can typecheck at a declared witness level ... and simultaneously fail to typecheck at an intended witness le  
  ↳ fix: V1.5: Agreement 2 → 'tracked since s258 and closed for AWARENESS in s706 (physproof_isAwareRich, with declared_strictly_below_rich proving the orderin

### in-verse-elephant__literature — 15 findings (3 major, 7 minor, 5 enhancement) · finder complete · verifier pending

- **in-verse-elephant-L-001** [major, conf 90, L2] `Papers/in-verse-elephant/refs.bib:jaimungal2026reverse; index.html:389 (ref-jaimungal); ma`  
  refs.bib: title = {The Reverse Elephant: {Plenary} at Mind at Large}, url = https://www.youtube.com/watch?v=q2Zgp2EhSk8; §1: 'Curt Jaimungal delivered  
  ↳ fix: In refs.bib, index.html ref-jaimungal and the §1 sentence, give the published video title 'Consciousness, Irreducibility, and the Local to Global' and
- **in-verse-elephant-L-003** [major, conf 97, L3] `Papers/in-verse-elephant/main.tex:331 (§6 'leaving only the live-graph Ĥ¹ computation open`  
  'The Ĥ¹ computation against the live import graph remains unattempted and remains the natural next step.'  
  ↳ fix: V1.5 erratum: replace the three 'unattempted / still undone' sentences with the s879 result stated at both registers — COMPUTED (not kernel-checked): 
- **in-verse-elephant-L-004** [major, conf 85, L3] `Papers/in-verse-elephant/main.tex:327 (§6 'If Ĥ¹ is empty but specified is non-empty, the `  
  'If Ĥ¹ is empty but specified is non-empty, the correspondence fails.' / 'If Ĥ¹ of the sheaf of sorries is trivially empty, we have compiled decoratio  
  ↳ fix: V1.5: add a §6 'Falsifier status (s879)' paragraph: over F₂ swap coefficients the global Ĥ¹ of the module-level import nerve is trivial while specifie

### chiang-reply__core — 17 findings (4 major, 12 minor, 1 enhancement) · finder complete · verifier pending

- **chiang-reply-C-001** [major, conf 95, L2] `Papers/chiang-reply/index.html:282 (§6, para 3); mirrored in main.tex; bundle dashboard/sr`  
  "the project's _unconditional companion convention forces every conditional capstone (e.g. physproof_isAware) to also state the substantive, sorry-car  
  ↳ fix: Rewrite: 'forces every capstone stated at a declared (stub) witness level (e.g. physproof_isAware, genuine since s340) to also carry an _unconditional
- **chiang-reply-C-002** [major, conf 95, L2] `Papers/chiang-reply/index.html:336 (§7, para 2)`  
  "recorded in heartbeat 85 during the writing of the In-Verse Elephant reply: a compiled correspondence \"did not prove the correspondence; it stated i  
  ↳ fix: Either quote heartbeat 85 verbatim ('we stated it, and the statement is a tautology of construction because the correspondence function was defined to
- **chiang-reply-C-003** [major, conf 90, L2] `Papers/chiang-reply/index.html:103 (abstract) and :334 (§7 para 1); Lean docstring ChiangT`  
  Abstract: 'A1 alphabetization-closure is a property a Word document provably lacks'; §7: 'A Word document provably lacks this ... So IsAware separates  
  ↳ fix: Replace 'provably lacks' with 'lacks, on the informal reading (no Lean model of a Word document exists)' and replace 'wordDocumentReductio_verdict rec
- **chiang-reply-C-012** [major, conf 95, L3] `Papers/chiang-reply/index.html:275 (§5: 'It does not follow from A1–A4, and the sorry is t`  
  The typed Props of first_person_voice_tension and structural_weightiness_gap 'do not follow from A1–A4' / are not yielded by structure alone; the modu  
  ↳ fix: §5/§7: replace 'It does not follow from A1–A4' with 'The intended sincerity/weightiness claim does not follow from A1–A4; the typed Prop, by contrast,

### chiang-reply__literature — 14 findings (3 major, 8 minor, 3 enhancement) · finder complete · verifier pending

- **chiang-reply-L-001** [major, conf 88, L2] `Papers/chiang-reply/main.tex:278 (§9.4 'Two bridges, one buildable'); same sentence in ind`  
  "the mortal-computation thesis \cite{kleiner2024mortal} requires computation inseparable from a perishable substrate it must keep alive"; Kleiner is f  
  ↳ fix: Rewrite the §9.4 clause to what the source says: 'the mortal-computation thesis [Kleiner 2024] holds that, on computational functionalism, consciousne
- **chiang-reply-L-002** [major, conf 92, L1] `Papers/chiang-reply/refs.bib entry butlin2023 (howpublished = 'arXiv:2308.08708; Trends in`  
  Butlin et al., 'Consciousness in Artificial Intelligence: Insights from the Science of Consciousness', arXiv:2308.08708; Trends in Cognitive Sciences   
  ↳ fix: Split into two entries: keep butlin2023 as the arXiv report (@misc, eprint 2308.08708), and add butlin2026indicators = @article{Butlin, Long, Bayne, B
- **chiang-reply-L-003** [major, conf 90, L2] `Papers/chiang-reply/index.html §7 (line ~334): 'recorded in heartbeat 85 ... a compiled co`  
  A quotation in quotation marks attributed to heartbeat 85.  
  ↳ fix: Either quote heartbeat 85 verbatim ('we stated it, and the statement is a tautology of construction because the correspondence function was defined to

### compression-intelligence__core — 20 findings (4 major, 13 minor, 3 enhancement) · finder complete · verifier pending

- **compression-intelligence-C-01** [major, conf 97, L2] `Papers/compression-intelligence/index.html:224 (§4 preamble); dashboard/src/assets/compres`  
  §4 preamble: "as theorems in SourceCoding.lean and CrossEntropyKL.lean (session 735) — all genuine, sorry-free, assert_pure_kernel-guarded." V2.1 note  
  ↳ fix: Replace at index.html:224 "all genuine, sorry-free, <code>assert_pure_kernel</code>-guarded" with the wording the V2.1 changelog already promises: "al
- **compression-intelligence-C-03** [major, conf 90, L2] `Papers/compression-intelligence/index.html:275 (§5 Theorem "Your hand is forced"), Papers/`  
  "The characterization is exact — on the differentiable class, chord-minimality at the truth holds iff the loss is c log x + d with c ≤ 0 … (the sign m  
  ↳ fix: State exactly: "chord-minimality ⟹ F = c log x + d for some c (loss_forced_to_log); c ≤ 0 ⟹ chord-minimality (negLog_chordMinAtTruth); with strict dec
- **compression-intelligence-C-04** [major, conf 95, L2] `Papers/compression-intelligence/index.html:438 (§10 Conclusion)`  
  "on the differentiable class, a loss is minimized only at the truth iff it is an affine image of the logarithm"  
  ↳ fix: §10: "…iff it is an affine image of the logarithm with non-positive coefficient" (and see C-03 for what the kernel actually certifies).
- **compression-intelligence-C-05** [major, conf 92, L3] `Papers/compression-intelligence/index.html:105 (abstract), Papers/compression-intelligence`  
  Abstract: "The only non-tautological content remains three permanent sorrys". §7: "each literal Lean statement is a deliberately weak, non-vacuous sha  
  ↳ fix: §7 caveat: add one sentence — "In fact each literal Prop is provable with a degenerate witness (named in the module docstrings: e.g. understands := (·

### compression-intelligence__literature — 14 findings (1 critical, 2 major, 5 minor, 6 enhancement) · finder complete · verifier pending

- **compression-intelligence-L-002** [critical, conf 96, L2] `Papers/compression-intelligence/index.html:424 (§8 'Modern footing', BCL paragraph); same `  
  '... and supports authorship attribution, with "no pre-baked knowledge of linguistics" [Benedetto et al. 2002].' — a quoted phrase attributed to Bened  
  ↳ fix: Re-attribute: 'with, as the video puts it, "no pre-baked knowledge of linguistics" [3Blue1Brown 2026b, 00:20]' — or quote BCL's own words: 'It does no
- **compression-intelligence-L-001** [major, conf 97, L1] `Papers/compression-intelligence/refs.bib:151 (@article{faddeev1956} url field)`  
  url = {https://www.mathnet.ru/eng/rm7903} given as the locator for Faddeev, D. K. (1956), 'On the Concept of Entropy of a Finite Probabilistic Scheme'  
  ↳ fix: Replace the url with the correct Math-Net.Ru record, verified 2026-09-03: https://www.mathnet.ru/eng/rm7756 (canonical: https://www.mathnet.ru/php/arc
- **compression-intelligence-L-005** [major, conf 90, L2] `Papers/compression-intelligence/index.html:271-275 (§5 'Only logarithms'), :438 (§10 'the `  
  'The sequel's mathematical centerpiece is an argument most treatments skip ... what makes logs special among all the functions with this shape? ... Se  
  ↳ fix: In §5 replace 'an argument most treatments skip' with a sentence placing the result: 'This is the classical uniqueness of the logarithmic score as the

### proof-indigestion__core — 17 findings (4 major, 10 minor, 3 enhancement) · finder complete · verifier pending

- **proof-indigestion-C-001** [major, conf 92, L3] `Papers/proof-indigestion/index.html §11.1 (line ~497 'proves the 1961 lower bound χ(ℝ²) ≥ `  
  "PhysProof/Combinatorics/MoserSpindle.lean proves the 1961 lower bound χ(ℝ²) ≥ 4 in two halves" and the theorem is named `chromatic_number_of_plane_ge  
  ↳ fix: Add the ~10-line theorem that actually states the bound, e.g. `theorem no_3_colouring_of_plane : ∀ c : ℝ × ℝ → Fin 3, ∃ p q : ℝ × ℝ, sqDist p q = 1 ∧ 
- **proof-indigestion-C-003** [major, conf 93, L2] `Papers/proof-indigestion/README.md ('The falsifier is stated: one external referee report `  
  "this project's rate of contributing definitive mathematics is exactly zero (`physproof_definitive_rate_eq_zero`). The falsifier is stated: one extern  
  ↳ fix: In README.md, Papers/README.md and the papers-index entry replace 'The falsifier is stated: one external referee report refutes it' with 'The falsifie
- **proof-indigestion-C-004** [major, conf 85, L3] `Papers/proof-indigestion/index.html §9 table row 'publication | 13 papers served publicly'`  
  "PhysProof's measured stage profile is 682 provenance-verified proofs, 13 published papers, 0 external referee reports".  
  ↳ fix: Pick one definition and use it everywhere: either relabel the Measurement/paper row 'papers served (13, incl. 3 predrafts)' or set the value to the le
- **proof-indigestion-C-012** [major, conf 88, L2] `Papers/proof-indigestion/index.html §11.1 second paragraph ('entries whose bounds have not`  
  "That database is candid about its own weak point: entries whose bounds have not been independently checked carry an asterisk and 'require independent  
  ↳ fix: Replace the quotation with the README's actual words ('readers … should not blindly use the results on this site for any research-level publication, w

### proof-indigestion__literature — 17 findings (2 major, 9 minor, 6 enhancement) · finder complete · verifier pending

- **proof-indigestion-L-001** [major, conf 95, L2] `Papers/proof-indigestion/index.html §11.1 (line ~213 of extracted text: 'That database is `  
  entries whose bounds have not been independently checked carry an asterisk and "require independent validation before research use." (presented as a v  
  ↳ fix: Replace the quotation with the README's actual wording, e.g.: the database marks bounds 'for which the level of available verification is currently at
- **proof-indigestion-L-009** [major, conf 95, L3] `Papers/proof-indigestion/index.html §11.1 line 525 ('recorded_bounds_are_not_tight states `  
  recorded_bounds_are_not_tight states the gap as a theorem … states in the kernel that this is NOT the record (5, de Grey 2018)  
  ↳ fix: Either (a) reword the paper/README to say the file RECORDS the gap in a docstring and a trivially-true arithmetic marker, or (b) give the theorem real

### language-of-thought__core — 13 findings (2 major, 9 minor, 2 enhancement) · finder complete · verifier pending

- **language-of-thought-C-001** [major, conf 97, L2] `Papers/language-of-thought/index.html disclaimer block ('What this is'), ~line 101; bundle`  
  "This paper asks what that result does to a formal predicate defined three years earlier for an entirely different purpose."  
  ↳ fix: Replace 'three years earlier' with 'three months earlier' in index.html, then re-run scripts/bundle-language-of-thought-paper.js.
- **language-of-thought-C-002** [major, conf 95, L2] `Papers/language-of-thought/index.html §1, paragraph beginning 'Something specific. In June`  
  "In June 2026 we published a companion module compiling an interpretability paper on global workspaces"  
  ↳ fix: Change 'In June 2026' to 'In July 2026' (or 'A week after Kean et al. appeared, in session 713'). main.tex line 113 avoids the date and needs no chang

### language-of-thought__literature — 13 findings (9 minor, 4 enhancement) · finder complete · verifier pending


### common-model__core — 22 findings (1 critical, 7 major, 11 minor, 3 enhancement) · finder complete · verifier pending

- **common-model-C-001** [critical, conf 97, L3] `PhysProof/Validation/CognitiveArchitectureTest.lean:617-618 (brain_far_below_landauer_ceil`  
  HTML §9: 'The whole cortex — 86.1 billion neurons at ten spikes per second each — produces about 8.6×10^11 state changes per second. Nine to ten order  
  ↳ fix: Restate as `(10:ℝ)^9 * ((861:ℝ)/10 * 10^9 * 10) < 67/10 * 10^21` (or as an explicit ratio bound `67/10*10^21 / (861/10*10^9*10) > 10^9`), keep a docst
- **common-model-C-002** [major, conf 95, L3] `Papers/common-model/index.html abstract line 108 ('we state the four idealisations this re`  
  Abstract: 'retrieval time is F(f−1), linear in fan ... we state the four idealisations this rests on as hypotheses of the theorem.'  
  ↳ fix: Either (a) restate the theorem over the model: `(hq : Orthonormal ℝ q) (k : Fin f) (hf : 1 < f) : retrievalTime F (activationOfCosine (cueCosine (memo
- **common-model-C-003** [major, conf 90, L3] `Papers/common-model/index.html §5 lines 252-254 ('So a role-sensitive vector-symbolic enco`  
  'We prove Arora et al.'s parenthetical qualifier "(non-commutative circular convolution)" is necessary ... So a role-sensitive vector-symbolic encodin  
  ↳ fix: Qualify everywhere: 'necessary for the triple-product encoding x⊛r⊛y that Arora et al. use'; drop or rewrite 'a role-sensitive vector-symbolic encodin
- **common-model-C-004** [major, conf 92, L3] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:452-466 (SemanticConvergence, ProofTh`  
  Lean docstrings: SemanticConvergence is 'Stated over a shared structure type'; ProofTheoreticConvergence is 'each formula entails the next'. Paper: th  
  ↳ fix: Fix the definitions to match the docstrings: ProofTheoretic — add a translation relation between languages (or state Proves across a shared Formula ty
- **common-model-C-005** [major, conf 90, L3] `Papers/common-model/index.html §9 theorem box line 363-364 ('its bit content is a real num`  
  'A compact state space at any strictly positive precision ε admits a finite ε-net, so the number of ε-distinguishable states is finite and its bit con  
  ↳ fix: Replace precisionBits_finite with a genuine statement, e.g. `∃ (net : Finset X), ↑net ⊆ S ∧ S ⊆ ⋃ x ∈ net, ball x ε ∧ precisionBits net = Real.logb 2 
- **common-model-C-006** [major, conf 80, L2] `Papers/common-model/index.html abstract line 108 ('about 4.25 unassigned decades of 17.5')`  
  'as points the bands leave about 4.25 unassigned decades of 17.5'  
  ↳ fix: Correct to '~4.25 unassigned decades of the ~11.5-decade span from 100 µs to a year' (or state the endpoints that give 17.5), add the fourth exhibited
- **common-model-C-013** [major, conf 65, L3] `Papers/common-model/index.html §9 line 354 ('Energy: nothing. A bound derived from physics`  
  'A2 — thermodynamic grounding arrives zero times. Not weakly, not in passing. Across eleven papers ... Energy: nothing. A bound derived from physics:   
  ↳ fix: Replace the absolutes with the precise claim: 'no paper prices cognition against an energy/entropy budget (Landauer or Bekenstein); the one appearance
- **common-model-C-021** [major, conf 85, L2] `Papers/common-model/index.html §3 'The 20 Hz ceiling' line 226 ('Three assumptions sit nex`  
  'Three assumptions sit next to each other in Table 1 without being multiplied together.' / 'This is the consequence the 2017 consensus states the ingr  
  ↳ fix: Reword: 'The consensus statement notes the serial bottleneck in a sentence; it does not quantify it. The three theorems make the ceiling exact: 20 Hz,

### common-model__literature — 28 findings (7 major, 16 minor, 5 enhancement) · finder complete · verifier pending

- **common-model-L-001** [major, conf 98, L1] `Papers/common-model/refs.bib @article{jackson2020} author field; Papers/common-model/main.`  
  author = {Jackson, Charles L.} / 'C.~L.~Jackson, Thoughts on bands of action, CMCB 1(3) 710-716'  
  ↳ fix: refs.bib: author = {Jackson, Philip C.}; main.tex: P.~C.~Jackson. Note Jackson is also the 4th author of kralik2020, so the two entries should agree.
- **common-model-L-002** [major, conf 98, L1] `Papers/common-model/refs.bib @inproceedings{westyoung2017} author field; main.tex \bibitem`  
  author = {West, Robert L. and Young, Rebekah}  
  ↳ fix: refs.bib: Young, Jeremy T.; main.tex: J.~T.~Young.
- **common-model-L-007** [major, conf 97, L2] `index.html abstract ('admit — citing two personal communications — that the test needs inf`  
  Redd & Younger's two supporting citations (Kaplan 1995, Costa 2017) are both personal communications  
  ↳ fix: Abstract: 'citing a textbook caveat and one personal communication'. §8: 'One supporting citation is a textbook (Kaplan & Glass 1995); the other is a 
- **common-model-L-012** [major, conf 90, L2] `index.html abstract ('as points the bands leave about 4.25 unassigned decades of 17.5') an`  
  Newell's verbal band table leaves about 4.25 unassigned decades of a ~17.5-decade span  
  ↳ fix: Either prove the decade count (state the four gaps and the span as a theorem over log10 bounds) and print the proved numbers, or delete the two unprov
- **common-model-L-016** [major, conf 95, L2] `index.html §1 ('in Robert West's words in the Bulletin's introduction — it "led to the sta`  
  The 'startling finding that the wide range of researchers in the room … agreed' passage is Robert West's own editorial prose  
  ↳ fix: 'in the 2017 symposium description by Laird, Lebiere and Rosenbloom, reprinted in West's introduction to Volume 1(2)'. Same fix in main.tex, refs.bib 
- **common-model-L-018** [major, conf 95, L2] `index.html §3 ('Steine-Hanson, Koh and Stocco tested the Common Model against two alternat`  
  The HCP test of the Common Model is the 2018 Procedia pilot (206 participants, two tasks, two alternatives)  
  ↳ fix: Cite Stocco et al. 2021 in §3 and §11; add its seven-task result as Measurements in Validation/CognitiveArchitectureTest.lean (200 participants, seven
- **common-model-L-020** [major, conf 95, L2] `index.html abstract ('twenty-three numbered architectural assumptions') and §1 ('a table o`  
  Laird, Lebiere & Rosenbloom's Table 1 lists twenty-three numbered assumptions  
  ↳ fix: 'sixteen numbered assumptions in four groups (with lettered sub-points)' everywhere; or state the counting rule explicitly if a different one was inte

### aware-sun__core — 26 findings (3 major, 20 minor, 3 enhancement) · finder complete · verifier pending

- **aware-sun-C-001** [major, conf 92, L2] `Papers/aware-sun/index.html §8.1 line 352 ('The typed power-vs-energy budgets that make th`  
  typed PowerBudget/EnergyBudget in SolarComputeSubstrate.lean making the old bare comparison unstateable  
  ↳ fix: Reword both sentences: 'the typed budgets force the M☉c²/L☉ horizon into the open wherever a stock is compared to a flow; the bare ℚ rate comparison r
- **aware-sun-C-002** [major, conf 95, L2] `Papers/aware-sun/figures/fig9-atom-budget-ladder.svg ('Whole Earth (quantum) 1.3×10⁷² ops/`  
  V4.1: 'nine "quantum" labels survived for the cost model V4.0 relabelled ab-initio DFT; all corrected.'  
  ↳ fix: Relabel the five strings to 'ab-initio' / 'ab-initio DFT 10⁷/atom·step' in figs 9, 11, 12, 16; rebundle (node scripts/bundle-aware-sun-paper.js); add 
- **aware-sun-C-003** [major, conf 95, L1] `Papers/aware-sun/README.md (whole file; last commit 33270f785 2026-06-17)`  
  Status: V3.2 · 2026-06-17 · LIVE … Figures (17 hand-authored SVGs) … computronium (< asteroid belt) … N×10²² (quantum) … Publishing (deferred — local   
  ↳ fix: Rewrite README.md to V4.1: 18 figures, five permanent sorrys, V4.0 erratum summary (stock/flow × reversibility), belt claim withdrawn, ab-initio relab

### aware-sun__literature — 14 findings (4 major, 5 minor, 5 enhancement) · finder complete · verifier pending

- **aware-sun-L-001** [major, conf 97, L1] `Papers/aware-sun/index.html §7 'The hardware' paragraph (line 295, cite '[Bradbury 1997; S`  
  Inline citations still read 'Huston & Wright 2023' while the V4.1 changelog states: '"Huston & Wright 2023" credited a co-author who is not on the pap  
  ↳ fix: Replace 'Huston & Wright 2023' with 'Wright 2023' in both inline citations (§7 hardware, §Literature); update refs.bib huston2023 → author={Wright, Ja
- **aware-sun-L-002** [major, conf 92, L2] `Papers/aware-sun/index.html line 295 (§7 'The hardware') and line 422 (§Literature: 'Bradb`  
  'Phases 1–2 are the canonical megastructure: a Dyson swarm grown into a Matrioshka brain [Bradbury 1997; Sandberg 1999; Huston & Wright 2023] — nested  
  ↳ fix: Rewrite the §7 sentence to state Wright's actual result: 'Wright [2023] shows that at the Landauer/Landsberg limit nesting adds no computational rate 
- **aware-sun-L-004** [major, conf 90, L2] `Papers/aware-sun/index.html §3 'Landauer compute ceiling' (line ~226), §8.1 (line ~372), A`  
  'against a cold 2.725 K sink, ∼1.5×10⁴⁹' and §7: 'the outer cold shells approaching the cold-sink ceiling of §3'.  
  ↳ fix: Add one sentence to §3 (and a footnote to §7 'approaching the cold-sink ceiling'): 'The 2.7 K figure is an idealized upper bracket, not an operating p
- **aware-sun-L-008** [major, conf 90, L3] `Papers/aware-sun/index.html §7 'The buildout' (extracted line 85: 'Phase 2 (Matrioshka bra`  
  Phase 2 — a full Dyson swarm/Matrioshka brain built from ~one Mercury mass (3.3×10²³ kg) — delivers ~10⁴⁹ ops/s, i.e. the cold-sink (2.7 K) Landauer c  
  ↳ fix: (1) Restate Phase 2 as '~10⁴⁷ ops/s at 1 AU (T≈390 K); ~3×10⁴⁷ if a Mercury mass of 0.01 kg/m² film is flown out to ~11 AU (T≈120 K); the 2.7 K ceilin

### objectivity-geometry__core — 11 findings (9 minor, 2 enhancement) · finder complete · verifier pending


### objectivity-geometry__literature — 15 findings (2 major, 6 minor, 7 enhancement) · finder complete · verifier pending

- **objectivity-geometry-L-001** [major, conf 97, L2] `Papers/objectivity-geometry/index.html §6 non-claim 5 ('Zwolak & Zurek\'s environment-stru`  
  NJP 14, 083010 (2012) 'The rise and fall of redundancy' is attributed to Zwolak & Zurek.  
  ↳ fix: HTML §6: 'Riedel, Zurek & Zwolak, "The rise and fall of redundancy in decoherence and quantum Darwinism," NJP 14, 083010 (2012) and Zwolak & Zurek, "R
- **objectivity-geometry-L-004** [major, conf 95, L2] `Papers/objectivity-geometry/index.html §8 ('superconducting circuits (Touil et al. 2025, b`  
  Science Advances 11, eadx6857 (2025) is a paper by 'Touil et al.'  
  ↳ fix: Cite as 'Zhu et al. 2025' (Zhu, Salice, Touil, …, Mondaini), Science Advances 11, eadx6857, doi:10.1126/sciadv.adx6857, arXiv:2504.00781, with the ful

### einselection-coarse-grained__core — 17 findings (1 critical, 1 major, 13 minor, 2 enhancement) · finder complete · verifier pending

- **einselection-coarse-grained-C-016** [critical, conf 90, L3] `Papers/einselection-coarse-grained/index.html §5.1 (lines ~404-412), §8 table row 3 (lines`  
  "Daniels, Krakauer & Flack (2012) measured ... that sparse subsets of one to three individuals reconstruct the collective-conflict macro-variable: 72   
  ↳ fix: Paper: rewrite §5.1/§8/§9(4)/plain-terms box to state what was measured — 'the sparse conflict code's basis groups are 72 ± 8% socially meaningful (ki
- **einselection-coarse-grained-C-017** [major, conf 90, L3] `Papers/einselection-coarse-grained/index.html §5.1 (lines ~408-411: 'model KL divergences `  
  KL 0.04 (sparse) vs 0.21 bits ('dense shuffled null') — presented alongside the 72/30 figures as the same sparse-vs-null comparison  
  ↳ fix: §5.1: 'the sparse model fits the fight-size distribution at 0.04 bits KL against 0.21 bits for the pairwise maximum-entropy (spin-glass) model'; same 

### einselection-coarse-grained__literature — 11 findings (3 major, 4 minor, 4 enhancement) · finder complete · verifier pending

- **einselection-coarse-grained-L-001** [major, conf 97, L2] `Papers/einselection-coarse-grained/refs.bib @article{Touil2025}; index.html §8 table row '`  
  refs.bib: author = {Touil, Akram and others}, title = {Observation of quantum Darwinism with superconducting circuits}, journal = Science Advances, ye  
  ↳ fix: refs.bib: author = {Zhu, Zitian and Salice, Kiera and Touil, Akram and Bao, Zehang and Song, Zixuan and Zhang, Pengfei and Li, Hekang and Wang, Zhen a
- **einselection-coarse-grained-L-004** [major, conf 88, L3] `Papers/einselection-coarse-grained/index.html §5.1 ('72 ± 8% predictive accuracy against 3`  
  Paper: Daniels, Krakauer & Flack (2012) measured 'that sparse subsets of one to three individuals reconstruct the collective-conflict macro-variable:   
  ↳ fix: Relabel, do not renumber: the ℚ values 72/100 ± 8/100 and 30/100 ± 13/100 are correct as numbers, and the interval-separation falsifier 0.64 > 0.43 st
- **einselection-coarse-grained-L-005** [major, conf 95, L2] `Papers/einselection-coarse-grained/index.html §1 bullets 'einselection' ('Zurek 2003, Eqs.`  
  'Decoherence kills superpositions of pointer states and preserves the pointer states themselves (Zurek 2003, Eqs. 3.3–3.5)' and 'the predictability si  
  ↳ fix: Paper §1: 'Zurek 2003, §IV.A, Eqs. 4.2–4.5' for the einselection model and 'Zurek 2003, §IV.D (and §V.C in phase space)' for the predictability sieve.

### quantum-cyclic-universe__core — 15 findings (3 major, 9 minor, 3 enhancement) · finder complete · verifier pending

- **quantum-cyclic-universe-C-02** [major, conf 92, L3] `Papers/quantum-cyclic-universe/index.html line 195 (Capstone theorem box) + PhysProof/Phys`  
  Paper: 'from the single premise of a commensurable spectrum, the model is (i) exactly periodic, (ii) ..., (iii) with a positive finite period, and (iv  
  ↳ fix: Paper: reword (iv) as 'the admissible window [10^10, e^{10^66}] is non-empty — a fact about constants, independent of the spectrum'; drop 'Every conju
- **quantum-cyclic-universe-C-03** [major, conf 90, L2] `Papers/quantum-cyclic-universe/index.html line 240 (§4 theorem box 'The cosmological const`  
  'the Hilbert dimension D = e^{3π/(GΛ)} is a determined function of (G, Λ), not a free parameter.' cited to `dimension_determined_by_Lambda` inside a g  
  ↳ fix: In the §4 box, state that `dimension_determined_by_Lambda` is a definitional restatement (rfl) and that the kernel content of the de Sitter module is 
- **quantum-cyclic-universe-C-01** [major, conf 95, L3] `Papers/quantum-cyclic-universe/index.html line 249 (§4 theorem box 'The Past Hypothesis is`  
  'S_QB ≥ 0 for every admissible state, with equality for a state concentrated in a one-dimensional macrostate.' and §2: 'Coarse-graining partitions Hil  
  ↳ fix: Paper (L2): in the §4 box write 'S_QB ≥ 0 whenever every Born weight p_a is nonnegative (which holds for genuine orthogonal projectors; the Lean struc

### quantum-cyclic-universe__literature — 9 findings (2 major, 6 minor, 1 enhancement) · finder complete · verifier pending

- **quantum-cyclic-universe-L-01** [major, conf 90, L2 ] `Papers/quantum-cyclic-universe/index.html line 162 (§2 'The fundamental period is $T_* = 2`  
  "the spectrum is commensurable when there is a scale ω>0 with every E_k an integer multiple of ω. The fundamental period is T_* = 2π/ω."  
  ↳ fix: Paper §2: 'T_* = 2π/ω is a period of the evolution (the fundamental period when the integers p_k over populated modes are coprime, as CDD assume in eq
- **quantum-cyclic-universe-L-02** [major, conf 80, L2] `Papers/quantum-cyclic-universe/index.html Abstract ('Their central observation: if the ene`  
  "Their central observation: if the energy-eigenvalue differences are commensurable ... the evolution becomes exactly periodic with period T_* = 2π/ω"  
  ↳ fix: Add reference: S. M. Carroll, Completely Discretized, Finite Quantum Mechanics, Found. Phys. 53, 90 (2023), doi:10.1007/s10701-023-00726-6, arXiv:2307

### validation-as-proof__core — 23 findings (6 major, 14 minor, 3 enhancement) · finder complete · verifier pending

- **validation-as-proof-C-001** [major, conf 95, L2] `Papers/validation-as-proof/index.html (served; footer says 'rendered from validation-as-pr`  
  Served HTML is the render of the md. The s738 audit report (META/papers-accuracy-audit-2026-07-26.md §3/§7) records that corrections were published vi  
  ↳ fix: Re-render index.html from the md (the Corrections section and the 224->227 fix), then re-run node scripts/bundle-validation-as-proof-paper.js; add the
- **validation-as-proof-C-002** [major, conf 98, L2] `Papers/validation-as-proof/index.html Conclusion, paragraph beginning 'Running alongside t`  
  'Eight node-bounds have been converted so far — the BCS gap ratio, the Josephson flux quantum, the three quantum-speed-limit coefficients, the de Sitt  
  ↳ fix: Change the Conclusion sentence to 'Sixty node-bounds (68 at the September 2026 recount) ... the first eight being the BCS gap ratio, ...' so the enume
- **validation-as-proof-C-003** [major, conf 90, L2] `Papers/validation-as-proof/index.html §2.B final paragraph ('A reasonable estimate is that`  
  '~15–20% of PhysProof's TestablePrediction content is genuine AIAA-validation ... Compounded with the 42.9% coverage figure ... roughly 6–8%'  
  ↳ fix: Recompute the validation-subset fraction from the live chip count plus the named non-derived validation theorems (e.g., derived 68 + shift-detection +
- **validation-as-proof-C-006** [major, conf 92, L2] `Papers/validation-as-proof/index.html §3.B 'Three structural defenses exist for this surfa`  
  'Four mutation classes (value shift on Z mass; digit-transposition on α^{-1}; unit-confusion on proton mass ...; sign-flip on electron mass) each gene  
  ↳ fix: Amend §3.B: 'the α^{-1} digit-transposition mutant is rejected only against the CODATA 1σ band and PASSES the canonical [137.03, 137.04] bound (alpha_
- **validation-as-proof-C-007** [major, conf 93, L2] `Papers/validation-as-proof/index.html §2.C last paragraph ('the consistency proof against `  
  Consistency proofs check central-value containment; measurement uncertainty is not propagated.  
  ↳ fix: Rewrite: 'the consistency proof checks that the whole 1σ interval [0.95, 1.03] lies inside the generous bound [0, 2]; what is not propagated is uncert
- **validation-as-proof-C-008** [major, conf 88, L2] `Papers/validation-as-proof/index.html §5.D ('The literature is decisive. Bell's theorem ..`  
  Bell's theorem rules out literal digital physics; the Wikipedia article (retrieved May 17, 2026) says digital-physics models 'have so far been disqual  
  ↳ fix: Narrow to 'Bell's theorem plus the loophole-free experiments rule out local-hidden-variable digital physics (classical deterministic cellular automata

### validation-as-proof__literature — 32 findings (13 major, 16 minor, 3 enhancement) · finder complete · verifier pending

- **validation-as-proof-L-001** [major, conf 98, L2] `Papers/validation-as-proof/validation-as-proof.md:422 (Conclusion); index.html line ~360 (`  
  "Eight node-bounds have been converted so far — the BCS gap ratio, the Josephson flux quantum, the three quantum-speed-limit coefficients, the de Sitt  
  ↳ fix: Replace 'Eight node-bounds have been converted so far — <seven names>' with 'Sixty-six node-bounds (as of 2026-09) have been converted so far, includi
- **validation-as-proof-L-002** [major, conf 95, L2] `Papers/validation-as-proof/validation-as-proof.md:131 (§2.E recon paragraph); index.html:2`  
  "the optimal-cloning `5/6` ceiling (still an asserted literal — only the structural `no_cloning` falsifier ruling out `F = 1` is derived); and the Hol  
  ↳ fix: Rewrite the recon paragraph in past tense ('At the June 2026 snapshot the recon excluded …; three of those — Rydberg, optimal cloning 5/6, Tsirelson —
- **validation-as-proof-L-004** [major, conf 96, L2] `Papers/validation-as-proof/index.html (served) and dashboard/src/assets/validation-as-proo`  
  md §'Corrections (2026-07-26)' lists ten s738 corrections (Singh conflation, MMLU, Phi-4, Schaeffer satire, NSF FMitF, ARIA, NUREG, Sandia, Mathlib da  
  ↳ fix: Append the Corrections section to index.html (and rebuild the bundle) so the erratum is served, matching the practice in the other amended papers.
- **validation-as-proof-L-005** [major, conf 97, L2] `validation-as-proof.md:338 (§8): "verifying all of Mathlib at 20–50% the speed of the C++ `  
  Lean4Lean verifies Mathlib "at 20–50% the speed of the C++ reference"  
  ↳ fix: "verifying all of Mathlib while running 20–50% slower than the C++ reference".
- **validation-as-proof-L-012** [major, conf 90, L3] `validation-as-proof.md:57 (§1.E churn cost), :153 (§3.B), :239 (§5.C component (b)), :420 `  
  "pre-registered evaluation gates against named future-PDG releases … remain unimplemented"; "measurements are external now"; all Measurements cite PDG  
  ↳ fix: Cite PDG 2026 (IJMPA 41, 2630011) in §1.E/§3.B/Conclusion; state that the third enhancement's first target has arrived; land the first gate: `PhysProo
- **validation-as-proof-L-014** [major, conf 75, L2] `validation-as-proof.md:159 (§3.C Digital twins)`  
  Kemkar et al. (2024) is "the closest cross-domain analog where 'verifiable' is taken seriously as methodology"; "their multi-scale validation protocol  
  ↳ fix: "their tissue-level modeling protocol, which embeds cellular models and proposes validation against tumour imaging, is a cross-domain analog of valida
- **validation-as-proof-L-016** [major, conf 85, L2] `validation-as-proof.md:478 (References, 'Douglas, F. (n.d.)') and :41 (§1.C)`  
  "Douglas, F. (n.d.). Formalization of free quantum field theory. Harvard Mathematics / Lean community in-progress tracking. https://leanprover-communi  
  ↳ fix: Either locate the real artifact (a Michael R. Douglas CMSA talk/preprint on formalizing QFT in Lean, with URL and date) and cite it with the correct n
- **validation-as-proof-L-020** [major, conf 85, L2] `validation-as-proof.md:31 (§1.A seL4 paragraph)`  
  "~340 lines of ARM assembly, ~1,200 lines of boot code, and hardware behavior are all assumptions, with \"small defects… detected in every class of un  
  ↳ fix: Either locate the real source of the 340/1,200-line figures and the 'every class of unverified code' sentence (candidates: seL4 FAQ 'proof' page, Heis
- **validation-as-proof-L-021** [major, conf 85, L2] `validation-as-proof.md:75 (§2.B, AIAA definitions in quotation marks) and :94 ("the AIAA d`  
  Verification = "determining if a computational simulation accurately represents the conceptual model"; validation = "determining if a computational si  
  ↳ fix: Quote the three AIAA definitions verbatim (with the glossary URL) and rewrite line 94 as: 'AIAA's calibration is defined by parameter adjustment; we a
- **validation-as-proof-L-022** [major, conf 88, L1] `validation-as-proof.md:528 (References, Miranda et al.) and :291 (§6.C table 'compilation `  
  "VeriBench: A benchmark for evaluating language-model capabilities in end-to-end code verification. Proceedings of ICML 2025 AI4Math Workshop"; "compi  
  ↳ fix: Correct the title and author list; replace '12.5–60%' with 'Claude 3.7 Sonnet 12.5%, LLaMA-70B 0%, self-optimizing agent ≈90%' (113 tasks).
- **validation-as-proof-L-026** [major, conf 92, L2] `validation-as-proof.md:41 (§1.C 'Douglas et al. effort … no published peer-reviewed paper `  
  "The Douglas et al. effort to formalize free quantum field theory at Harvard remains, at time of writing, an in-progress program … no published … pape  
  ↳ fix: Replace the Douglas (n.d.) entry with arXiv:2607.06379; rewrite §1.C; add a §6.F sibling paragraph: 'Douglas (2026) — explicit named physical postulat
- **validation-as-proof-L-030** [major, conf 85, L1] `validation-as-proof.md:576 (References, Wheeler 1990)`  
  "Wheeler, J. A. (1990). Information, physics, quantum: The search for links. In W. H. Zurek (Ed.), Complexity, entropy, and the physics of information  
  ↳ fix: Either cite the Feynman and Computation reprint (Hey, A. J. G. (Ed.), Feynman and Computation, Perseus 1999 / CRC 2018, ch. 19, pp. 309–336, DOI 10.12
- **validation-as-proof-L-031** [major, conf 88, L2] `validation-as-proof.md:45 (§1.C), :269-273 (§6.A 'Bobbin's named gap'), :316 (§6.F 'no emp`  
  "Bobbin et al. (2024) explicitly named the empirical-anchoring gap and did not fill it"; "Bobbin et al. — closest analog by language and intent; expli  
  ↳ fix: Add LeanBET to §1.C/§6.A/§6.F: 'Josephson's group has since (LeanBET, May 2026) built an executable, verified BET pipeline over experimental isotherms

### yang-mills__core — 49 findings (1 critical, 25 major, 21 minor, 2 enhancement) · finder complete · verifier pending

- **yang-mills-C-001** [critical, conf 97, L2] `Papers/yang-mills/index.html:514 (§3 Step 2 Lean anchor); drafts/03-dag.tex; dashboard/src`  
  "the well-definedness of the Wilson partition function is captured by wilsonAction_continuous composed with Haar-measure integrability inherited from   
  ↳ fix: Replace with a declaration that exists (e.g. wilsonAction_continuum_limit, or the actual partition-function definition in MassGapFromLattice.lean if o
- **yang-mills-C-002** [major, conf 95, L2] `Papers/yang-mills/index.html:426, 415, 418 (§1 'The lone orange is informative', Fig. 1 ca`  
  "The single orange node in Figure 1 is mass_gap_lattice, declared in PhysProof/Targets/MassGapFromLattice.lean. Its status is ready ... mass_gap_latti  
  ↳ fix: Say 'the .sorry-db target node mass_gap_lattice (tracking PhysProof/Targets/MassGapFromLattice.lean)' and name the actual Lean statement it tracks (la
- **yang-mills-C-003** [major, conf 92, L2] `Papers/yang-mills/index.html:458 (C1), 432, 179; Fig. 1 source caption at :413; :1601 (Con`  
  "The graph is a directed acyclic structure whose vertices are Lean 4 modules, whose edges are kernel-checked import statements" / "the kernel-checkabl  
  ↳ fix: Rewrite C1/§1 to say vertices are .sorry-db tracking targets and edges are declared blockedBy dependencies; drop 'kernel-checked import statements' an
- **yang-mills-C-004** [major, conf 96, L2] `Papers/yang-mills/index.html:179, 418, 428, 430, 436 vs :415 and :490`  
  §1: "Yellow nodes (10) are named-open: each carries a tracked sorry with a retirement plan"; "The retirement plans are the yellow ones"; "Where it say  
  ↳ fix: Apply the V0.2 yellow correction to the five §1 paragraphs (and the matching drafts/01-introduction.tex), or remove the false 'corrected §1' claim at 
- **yang-mills-C-005** [major, conf 93, L2] `Papers/yang-mills/index.html:428 (§1), :415 (caption), :536 (Step 4)`  
  "The ten yellow nodes in Figure 1 cluster in the Pregeometry sub-tree ... The quantum-field-theoretic spine of the pillar (§§3, 6) is uniformly green"  
  ↳ fix: State '8 of the 10 yellow nodes are Pregeometry; the other two are margolus_levitin_foundations (info-thermo) and symmetry_recovery (Constructive QFT)
- **yang-mills-C-006** [major, conf 95, L2] `Papers/yang-mills/index.html:128, 415, 420, 474 (C7)`  
  "the command python3 scripts/release-audit.py --pillar yang-mills returns the verdict map underlying Figure 1 in under 50 ms" / "Every claim in this p  
  ↳ fix: Attribute Figure 1 to scripts/render-figure1-yang-mills.py (or a documented .sorry-db query) and restrict the release-audit.py claim to what it prints
- **yang-mills-C-007** [major, conf 95, L2] `Papers/yang-mills/index.html:548 (Step 5), :746 (§6.1 'status=open'), :1018 (§6 closing), `  
  Five places say lattice_to_wightman_unconditional_strong 'remains open' / 'is open' / 'status=open'; §12 :1536 (V0.2 correction) says it closed in ses  
  ↳ fix: Propagate the :1536 correction to :548, :746, :1018, :1282 and the §12 heading (rename to 'The strong form closed at the declared witness level; the i
- **yang-mills-C-010** [major, conf 85, L2] `Papers/yang-mills/index.html:175; drafts/01-introduction.tex:22-23`  
  "Glimm and Jaffe's program [Glimm & Jaffe 1987] closed the 2- and 3-dimensional cases under stringent assumptions; the 4-dimensional case sits beyond   
  ↳ fix: 'Glimm and Jaffe's programme constructed scalar φ⁴ theories in 2 and 3 dimensions; for gauge theories only the 2-D case is under rigorous control (Dri
- **yang-mills-C-012** [major, conf 95, L2] `Papers/yang-mills/index.html:126, 179, 415, 418, 458 ('at HEAD', 'at the present commit', `  
  "The Yang-Mills pillar subgraph at HEAD: 109 nodes ... 97 green, 10 yellow, 1 orange, 1 red"; "Every claim in this paper is reproducible at HEAD"  
  ↳ fix: Replace every 'at HEAD' / 'present commit' with 'at pin 9a75b26f6 (session 447)' and add one sentence giving the HEAD-of-revision recount.
- **yang-mills-C-013** [major, conf 93, L2] `Papers/yang-mills/index.html:464 (C3), :1040 (§7 Spotlight preamble), :436, :1524 (§12 'Th`  
  "Fifty axioms declared in files under yang-mills.scope_paths carry retirement plans naming a target PhysProof file and a rough LOC estimate ... Every   
  ↳ fix: State the split honestly: '11 L2 axioms carry charter retirement plans (file + LOC); 3 L3 are physics-standard references; 36 L4 are frontier-research
- **yang-mills-C-014** [major, conf 92, L2] `Papers/yang-mills/index.html:680 (§5 Rendering)`  
  "Each commit to the main branch triggers a CI step that regenerates .sorry-db, the four detector reports, .proof-kind-summary.json, .axiom-stratificat  
  ↳ fix: Replace with: 'The data files are regenerated by the session close-out (`make end`) and the bundle is deployed by `make deploy`; the live dashboard re
- **yang-mills-C-015** [major, conf 94, L2] `Papers/yang-mills/index.html:598 (Step 10 'Classifier verdict: axiom-discharged') vs :718,`  
  Step 10: yang_mills_existence_and_mass_gap_unconditional "Classifier verdict: axiom-discharged (the unconditional companion is honestly named-axiom-di  
  ↳ fix: Step 10: 'classifier verdict: genuine (a known detector limit — the body destructures constructive_yang_mills_existence_axiom, so substantively it is 
- **yang-mills-C-016** [major, conf 92, L2] `Papers/yang-mills/index.html:134 (abstract), :449 (C2), :460, :1024`  
  "proved nine of its supporting capstones sorry-free" / "≥ 9 sorry-free unconditional companion theorems ... lake build" / "no theorem's body is naked   
  ↳ fix: Abstract/C2: 'nine sorry-free unconditional companions, seven of which close through named project axioms (the axiom carries the content); two are axi
- **yang-mills-C-017** [major, conf 93, L3] `Papers/yang-mills/index.html:893, :899, :903 (§6.6); :1127 (§7 #8 mathlib_debt_limit_kerne`  
  "The latter verification is where weighted_stepFun_L2_convergence becomes the named-referent blocker (Layer 1)" ... "The named *_continuous-form varia  
  ↳ fix: Add a V0.3 note: 'weighted_stepFun_L2_convergence was kernel-refuted in s800 (weighted_stepFun_L2_convergence_refuted); stones_theorem_forward's closu
- **yang-mills-C-018** [major, conf 90, L2] `Papers/yang-mills/index.html:783-807 (§6.3), :718, :1024`  
  yang_mills_continuum_limit_unconditional: "status=done, proof_kind=genuine"; counted among the nine genuine companions  
  ↳ fix: Re-label §6.3 as inhabitation-only (six-bucket classifier, s888) and reduce the 'nine genuine' to eight, or state the count under the five-bucket clas
- **yang-mills-C-019** [major, conf 90, L2] `Papers/yang-mills/index.html:1000, :1006, :1008 (§6.9)`  
  "(2) the mass gap implies colour confinement [Glimm & Jaffe 1987, Ch. 18]"; "The SSH model is a real condensed-matter Hamiltonian [Glimm & Jaffe 1987,  
  ↳ fix: Cite SSH 1979 for the model; drop the GJ Ch. 18 confinement claim or rephrase as 'is expected to accompany' with a lattice-gauge reference (e.g. Wilso
- **yang-mills-C-027** [major, conf 96, L2] `Papers/yang-mills/index.html:1274 (§8 'Relationship to §3 step 10') vs :418 (§1 V0.2 corre`  
  §8: "Steps 1 through 9 are green or yellow ... a ready node awaiting final-assembly proof (step 2 via mass_gap_lattice, the lone orange)". §1 :418 cla  
  ↳ fix: Rewrite :1274 to match :418 ('mass_gap_lattice is a lattice-strand target inside §6.1, not a DAG step; steps 1-3 and 5-9 are green, step 4 yellow') an
- **yang-mills-C-028** [major, conf 93, L2] `Papers/yang-mills/index.html:1036, :1103-1112 (§7 #6), :1187 (table row stones_theorem_bij`  
  "The Yang-Mills pillar declared fifty named-open axioms in its scope_paths at the pin commit ..., ten of which are spotlighted below" — spotlight #6 i  
  ↳ fix: Either replace #6 with an in-scope axiom (e.g. mathlib_debt_limit_temperedness or cubitt_perez_wolf_encoding_computable, both in the fifty) or say 'te
- **yang-mills-C-030** [major, conf 90, L2] `Papers/yang-mills/index.html:1127-1140 (§7 #8), :1191-1192 and :1198 (table rows)`  
  "#8 mathlib_debt_limit_kernel_weak_star — 7 YM-uses ... Retirement plan. New PhysProof/Analysis/Measure/WeightedBanachAlaoglu.lean, ~250 LOC"; table r  
  ↳ fix: Add per-row status notes in a V0.3 pass: '#8 retired <session>'; 'horizontalLift_ode_* withdrawn s840 — the pair was jointly inconsistent'; 'courant_f
- **yang-mills-C-031** [major, conf 95, L1] `Papers/yang-mills/index.html:1282 (§8 forward pointer), :1534-1538 (§12), :1587 (Future wo`  
  "lattice_to_wightman_unconditional_strong (a stricter variant requiring stronger continuity and convergence assumptions)"; §12: "requires stronger con  
  ↳ fix: '(a stricter variant whose conclusion additionally asserts a non-zero two-point function, ruling out the trivial-vacuum witness)'.
- **yang-mills-C-033** [major, conf 92, L1] `Papers/yang-mills/index.html:1340 (§9 'Anchoring as constraint'); revision history :1626`  
  "The 33% axiom-experiment coverage figure — roughly 41 of the 123 project axioms at the pin commit have at least one tightly-coupled experimental benc  
  ↳ fix: '35 of the 123 project axioms at the pin (28.5 %; 50.4 % of the 62 axioms with any downstream use)'. Also the pin README's '~33%' should be reconciled
- **yang-mills-C-034** [major, conf 90, L2] `Papers/yang-mills/index.html:1330 (§9 'The falsifier coupling')`  
  "The session-273-onwards convention is that any theorem at the physics-extended (L4) level of axiom-stratification.py must name at least one Popper fa  
  ↳ fix: Delete the sentence or restate the actual rule (L4 = frontier-research registry membership; experiment coverage is measured separately by axiom-depend
- **yang-mills-C-035** [major, conf 92, L2] `Papers/yang-mills/index.html:1332 (§9 falsifier coupling, 'Outward') vs :1316`  
  "The glueball benchmark constrains M to within roughly ±50 MeV of the lattice estimate; an analytical proof yielding a continuum M outside this range   
  ↳ fix: Replace with: 'The benchmark's Lean bound is (0, ∞); it falsifies only a non-positive gap. The 1.71 GeV value is context, not a constraint on the Clay
- **yang-mills-C-040** [major, conf 92, L2] `Papers/yang-mills/index.html:1448, :1459 (row 6), :1476 (row 21)`  
  "Ten rows are 'addressed' (sorry-free, classifier-genuine Lean theorems matching the Eriksson intent)" — including row 6 "Bakry–Émery curvature Ric(SU  
  ↳ fix: Demote rows 6 and 21 to 'stub (value asserted by definition)' and recount (8/21/8/2), or prove them: card of the hyperoctahedral group as Fintype.card
- **yang-mills-C-041** [major, conf 93, L2] `Papers/yang-mills/index.html:1544, :1548, :1554, :1560 (§12 'Witness depth (declared vs in`  
  §6.1: "The declared witness is the lattice measure on a finite-volume lattice with a compact gauge group, parameterised over a Haar measure ... The ga  
  ↳ fix: Rewrite the four paragraphs from the Lean statements: declared witnesses are (6.1) zero Schwinger functions + OS axiom, (6.3) constant gap 1, (6.6) su
- **yang-mills-C-049** [major, conf 85, L2] `Papers/yang-mills/index.html:1422, :1432 (§11), :1638 (refs); refs.bib:201-213 eriksson_ma`  
  "The Master Map is Lluis Eriksson's A 29-test audit for constructive 4D Yang-Mills mass gap, viXra:2602.0117v2 [Eriksson 2026], dated February 2026 ..  
  ↳ fix: Cite the GitHub repository (with commit hash) as the primary source, quote the repo's own title for the Master Map, drop the viXra identifier unless i

### yang-mills__literature — 21 findings (3 critical, 6 major, 8 minor, 4 enhancement) · finder complete · verifier pending

- **yang-mills-L-001** [critical, conf 97, L1] `Papers/yang-mills/refs.bib entry balaban_1989 (doi field); served index.html References 'B`  
  Balaban, T. (1989). Large field renormalization. II: localization, exponentiation, and bounds for the R operation. Communications in Mathematical Phys  
  ↳ fix: Replace doi with 10.1007/BF01238433 in refs.bib, rebuild index.html and the dashboard bundle; add the DOI to the V0.3 revision-history list.
- **yang-mills-L-002** [critical, conf 95, L1] `Papers/yang-mills/refs.bib entry pdg_2024; served References 'Particle Data Group, Workman`  
  Particle Data Group, Workman, R. L., Burkert, V. D., et al. (2024). Review of particle physics (2024 update). Progress of Theoretical and Experimental  
  ↳ fix: Decide which edition ParticleZooTest.lean actually draws from (check the file's own citations); cite it correctly: either 'Navas, S. et al. (Particle 
- **yang-mills-L-010** [critical, conf 95, L2] `Papers/yang-mills/refs.bib entry eriksson_master_map_2026; served index.html §11 (ymL.txt `  
  Eriksson, Ll. (2026). Master Map: a 29-test audit for constructive 4D Yang-Mills mass gap. viXra preprint 2602.0117v2.  
  ↳ fix: Split into two entries with the real titles, host ai.vixra.org, and version dates: eriksson_master_map_2026 -> ai.viXra:2602.0096v2 (navigation guide,
- **yang-mills-L-003** [major, conf 95, L1] `Papers/yang-mills/refs.bib entry brydges_federbush_1976; served References 'Brydges, D., &`  
  Brydges, D., & Federbush, P. (1976). The cluster expansion in statistical mechanics. Communications in Mathematical Physics, 49, 233–246. doi:10.1007/  
  ↳ fix: Replace doi with 10.1007/BF01608729; rebuild surfaces.
- **yang-mills-L-007** [major, conf 90, L2] `served index.html §7 axiom table, row os_reconstruction_with_mass_gap_and_nontriviality_ax`  
  Bibliographic referent. Osterwalder & Schrader ...; Glimm & Jaffe ...; Nelson, J. Math. Phys. 14 (1973), 1373–1378.  
  ↳ fix: Replace with 'Nelson, E. (1973). Construction of quantum fields from Markoff fields. J. Funct. Anal. 12, 97–112. doi:10.1016/0022-1236(73)90091-8' (ve
- **yang-mills-L-011** [major, conf 88, L2] `served index.html §11 (ymL.txt line 679); drafts/10.5-eriksson.tex`  
  It packages a constructive proof programme for 4D SU(N) Yang-Mills as a sequence of 29 mechanical audit tests grouped into five papers (Papers 86–90 i  
  ↳ fix: Rewrite: '29 deterministic tests in seven categories, of which eight core-chain tests track Papers 86–90 (…)'; move the five-stage description to the 
- **yang-mills-L-012** [major, conf 90, L2] `served index.html §6.6 'What is unique about PhysProof's Stone's theorem' (ymL.txt line 36`  
  Mathlib has Stone's theorem for bounded self-adjoint operators (which is essentially the matrix exponential), and partial scaffolding for the unbounde  
  ↳ fix: Replace with: 'Mathlib (v4.30.0-rc1) has the exponential map selfAdjoint.expUnitary in a C*-algebra but no Stone theorem in either direction and no pr
- **yang-mills-L-013** [major, conf 93, L2] `served index.html §8 charter layers (ymL.txt lines 585-587, 593: Layer 3 'Minlos's theorem`  
  Layer 3 — Measure theory on infinite-dimensional spaces … Minlos's theorem … New build. Layer 4 — … the free scalar field of mass m > 0 as a Gaussian   
  ↳ fix: Cite arXiv:2603.15770 and OSforGFF v3.2 in §8; relabel Layers 3/4 'Port with attribution (OSforGFF; toolchain ≥ 4.33 required)' and Layer 10 'Partial:
- **yang-mills-L-015** [major, conf 88, L2] `served index.html §1 (ymL.txt line 36: 'no human-verified construction of a non-trivial 4-`  
  No human-verified construction satisfying the Wightman or Haag-Kastler axioms exists for any nontrivial gauge theory in four dimensions … no piece of   
  ↳ fix: Add to §8 (and the §11 audit-lenses paragraph) one paragraph: name Faizal–Shabir 2026 as an unverified published claim; state that the paper's DAG giv

### bootstrap__core — 26 findings (1 critical, 14 major, 9 minor, 2 enhancement) · finder complete · verifier pending

- **bootstrap-C-003** [critical, conf 99, L2] `Papers/bootstrap/index.html:691 (§6.3 The Landauer bridge)`  
  "The Bootstrap pillar inherits this validation through the ThermoBitsTest entry in PhysProof/Validation/ThermoBitsTest.lean (the information-thermodyn  
  ↳ fix: Cite the real anchors: `PhysProof/Validation/LandauerTest.lean` (Bérut 2012 Measurement) and `PhysProof/Foundations/InformationThermodynamics/ThermoTr
- **bootstrap-C-001** [major, conf 98, L2] `Papers/bootstrap/index.html:128 (scope statement), :316 (§1), :587-606 (§5.4 s738 correcti`  
  "#print axioms it_from_bit returns Lean 4's standard trio (propext, Quot.sound, Classical.choice) plus 23 per-declaration native_decide axioms from th  
  ↳ fix: Replace every axiom-closure statement with the observed HEAD output: `it_from_bit depends on axioms: [propext, Classical.choice, Quot.sound]` — pure k
- **bootstrap-C-002** [major, conf 97, L2] `Papers/bootstrap/index.html:339 (§2 C1), :381 (§3.0 'Reading the verdicts'), :443 (§3.5), `  
  "§5 ... discloses the single transitive sorryAx that enters via the bitmap native_decide chain" (L339); "the assert_no_sorry regression check at GapCo  
  ↳ fix: Global pass: delete every 'single transitive sorryAx' / 'commented-out guard at GapCorrectness.lean:657' sentence (L339, L381, L443, L451, L502, L566,
- **bootstrap-C-004** [major, conf 95, L3] `Papers/bootstrap/index.html:175 & :313 (fig caption: 'the named boundary is itself a prove`  
  "theorem spectral_gap_undecidable at PhysProof/Targets/SpectralGapUndecidability.lean:560 and its honest companion spectral_gap_halting_reduction_unco  
  ↳ fix: Say exactly: `spectral_gap_undecidable` is a conditional-form theorem (kernel-pure) reducing an ASSUMED CPGW encoding to Mathlib's `halting_problem`; 
- **bootstrap-C-005** [major, conf 97, L2] `Papers/bootstrap/index.html:829 (§8.2), :950 (§10 'The LHV deflection's honest companion i`  
  "The honest companion — an unconditional it_from_bit_not_LHV_unconditional stating the conjunction without taking the two facts as hypotheses — is nam  
  ↳ fix: State that the unconditional companion is PROVED (s450), kernel-pure, with the explicit witnesses (empty spectrum, gapDetectorUnaryAST, fuel 1200) and
- **bootstrap-C-006** [major, conf 95, L2] `Papers/bootstrap/index.html:828 (§8.2)`  
  "theorem it_from_bit_not_LHV at Targets/DigitalPhysicsBootstrap.lean:699 takes two hypotheses — the gap-detector correctness hypothesis h_bf (a coroll  
  ↳ fix: Rewrite: 'h_bell is stated in a universal-over-ℕ-angle-index form that bells_theorem does NOT discharge (the CHSH violation lives at irrational angles
- **bootstrap-C-007** [major, conf 95, L2] `Papers/bootstrap/index.html:415 (§3.4 Turing completeness), :343 (§2 C2 'the Turing-comple`  
  "brainfuck_simulates_register_machine_from_zero at line 4336: for every register machine rm and every fuel budget n, the BF program compile(rm) execut  
  ↳ fix: Describe the theorem as 'halting preservation under compilation: for a well-formed RM (≤256 instructions, well-formed register indices, small-register
- **bootstrap-C-008** [major, conf 96, L2] `Papers/bootstrap/index.html:684-689 (§6.3 The Landauer bridge)`  
  "at line 454 lifts this to the kernel-bridge theorem landauer_bridge: a kernel computation of n steps on a physical substrate at temperature T > 0 req  
  ↳ fix: State it as: 'landauer_bridge shows the Landauer bound n·T·ln2 is strictly positive for any nonempty kernel computation at T>0 — a sanity lemma; the p
- **bootstrap-C-009** [major, conf 95, L2] `Papers/bootstrap/index.html:928 (§10.1), :326 (§1), :481 (§4)`  
  "bit_implies_it_unconditional at Targets/ItFromBitBridge.lean:570 (session 258) is the reverse-direction bridge from BF output to spectral gap; at the  
  ↳ fix: Describe the actual statement: 'given a self-adjoint T with spectral measure E whose support is the spectrum, a uniform rational gap Δ₀ on every embed
- **bootstrap-C-010** [major, conf 93, L2] `Papers/bootstrap/index.html:126 (dateline '1 in-scope L3 axiom'), :128, :134, :313, :328, `  
  "three named L4 physics-extended axioms" (passim); "the axiom-stratification tooling (python3 scripts/axiom-stratification.py) classifies all three at  
  ↳ fix: Replace 'L4 physics-extended' with 'L2 mathlib-debt (in-house build queue)' for the CPGW trio and the private finite-lattice axiom, and 'L3' with 'L2'
- **bootstrap-C-011** [major, conf 92, L2] `Papers/bootstrap/index.html:320 (§1), :345 (C3), :789 (§7.4 Retirement plan), :963 (§11)`  
  "the retirement plan is a paragraph in docs/YANG-MILLS-CONSTRUCTION.md naming a target file and a rough line-of-code estimate" (L320); "co-retire as a  
  ↳ fix: Cite MathLibDebt.lean:385-396 as the retirement-plan location; drop 'Layer 12' (or say the CPGW piece is outside the 15-layer YM stack and sits in the
- **bootstrap-C-012** [major, conf 90, L2] `Papers/bootstrap/index.html:175 (§1 'no yellow tile'), :200 & :304-311 (Figure 1 legend: g`  
  "Of the 31 in-scope nodes, 30 are green ... There is no yellow tile, no orange tile, and no red tile inside the pillar's scope" (L175) vs "The classif  
  ↳ fix: Regenerate Figure 1 from HEAD .sorry-db with the node list printed in the caption (names, not counts), colour the CPGW companion and finite_lattice_ga
- **bootstrap-C-013** [major, conf 99, L1] `Papers/bootstrap/index.html — every `File.lean:NNN` citation (≈60 sites; 11× 'ItFromBit.le`  
  e.g. "it_from_bit at PhysProof/Foundations/ItFromBit/ItFromBit.lean:328" (L128 and 10 more); "gapDetectorUnary_correct at GapCorrectness.lean:325" (×5  
  ↳ fix: Cite declaration names plus a pinned commit SHA; if line numbers are kept, generate them with a pre-publication resolver (extend scripts/lint-name-exi
- **bootstrap-C-014** [major, conf 97, L1] `Papers/bootstrap/index.html:409 (§3.3 Register machine + compiler)`  
  "The syntactic compatibility lemma compile_eq at line 169 establishes that the compiled BF program's instruction list is the concatenation of the per-  
  ↳ fix: Cite `compile_eq` at TuringComplete.lean:214 (and check its actual statement — `compile rm = [.increment, .loop (compileLoopBody rm)]`-shaped per its 
- **bootstrap-C-022** [major, conf 85, L2] `Papers/bootstrap/index.html:123 (subtitle), :134 (abstract), :173 ('the underlying claim h`  
  "Wheeler's 'It from Bit' is now a Lean 4 theorem" / "is no longer philosophy — it is, at the declared depth, a sorry-free Lean 4 theorem"  
  ↳ fix: Abstract/§11: 'a machine-checked correctness theorem for a 102-instruction Brainfuck decision procedure on integer-valued finite spectra, offered as a

### bootstrap__literature — 19 findings (1 critical, 5 major, 8 minor, 5 enhancement) · finder complete · verifier pending

- **bootstrap-L-002** [critical, conf 95, L2] `Papers/bootstrap/refs.bib entry boyer_moore_1994; index.html:938 and :987 ('Boyer & Moore `  
  Boyer, R. S., & Moore, J. S. (1994). ACL2: an industrial strength version of Nqthm. Proceedings of the Eleventh Annual Conference on Computer Assuranc  
  ↳ fix: Replace with @inproceedings{kaufmann_moore_1996, author={Kaufmann, M. and Moore, J S.}, title={{ACL2}: An industrial strength version of {Nqthm}}, boo
- **bootstrap-L-001** [major, conf 92, L2] `Papers/bootstrap/drafts/08-bell.tex (subsection 'The objection'); index.html:819; refs asp`  
  Quantum mechanics predicts and experiment confirms [Aspect, Dalibard & Roger 1982; Hensen et al. 2015] the Tsirelson value S = 2*sqrt(2) ~ 2.83.  
  ↳ fix: Rewrite: 'Quantum mechanics predicts S = 2*sqrt(2) ~ 2.83 (the Tsirelson bound); experiment violates the classical bound |S| <= 2 -- Aspect et al. 198
- **bootstrap-L-003** [major, conf 95, L2] `Papers/bootstrap/drafts/07-boundary.tex; index.html:318, :349, :477 ('146-page Nature pape`  
  This is Cubitt, Perez-Garcia, and Wolf's 2015 result, a 146-page Nature paper that reduces the halting problem to spectral-gap classification ...  
  ↳ fix: Say 'a 2015 Nature letter whose full proof (arXiv:1502.04573, ~150 pp.; published as Forum Math. Pi 10, e14, 2022) reduces...'. Add a @article{cpgw_20
- **bootstrap-L-005** [major, conf 88, L2] `Papers/bootstrap/drafts/06-extensions.tex Section 6.1 and the kernel_simulable_by_bf passa`  
  The Lean 4 kernel [Carneiro 2024] reduces every theorem in the type theory to sequences of five elementary moves: beta, delta, iota, zeta, eta ... The  
  ↳ fix: (1) State: 'PhysProof's KernelReduction inductive abstracts five of the kernel's reduction rules (beta, delta, iota, zeta, eta); the actual kernel's d
- **bootstrap-L-008** [major, conf 88, L2] `Papers/bootstrap/drafts/07-boundary.tex lines 152-156 and 272-276; index.html:747 and :789`  
  CPGW combine the Robinson tile machinery and the QPE circuit into a single frustration-free Hamiltonian and use Knabe-style [Knabe 1988] spectral-gap   
  ↳ fix: Rewrite the third layer: 'CPGW combine the Robinson tiling with a Gottesman-Irani [FOCS 2009, doi:10.1109/FOCS.2009.22] translationally-invariant hist
- **bootstrap-L-009** [major, conf 93, L2] `Papers/bootstrap/refs.bib muller_1993; index.html:385 and reference entry 'Müller, U. (199`  
  Müller, U. (1993). Brainfuck: an eight-instruction Turing-complete programming language. Original language specification, Zürich. The smallest Turing-  
  ↳ fix: Replace with @misc{muller_1993, author={Müller, U.}, title={brainfuck-2.lha: 240 byte compiler}, howpublished={Aminet, dev/lang/brainfuck-2, released 

### gup__core — 35 findings (1 critical, 16 major, 17 minor, 1 enhancement) · finder complete · verifier pending

- **gup-C-09** [critical, conf 92, L2] `Papers/gup/index.html:624 (also 408)`  
  "the 16-dimensional chiral spinor of Spin(10) has A = 0 in any of its triangle diagrams because the cubic Casimir of a real or pseudoreal representati  
  ↳ fix: Replace both explanations with: 'A(16) = 0 because so(10) has no independent cubic symmetric invariant (SO(N) is anomaly-safe for all N ≠ 6; Georgi 19
- **gup-C-01** [major, conf 98, L2] `Papers/gup/index.html:108,195,363,414,441,450,459,498,506,626,665,698,729,759,803,845,854,`  
  Every `file:line` anchor the paper prints, e.g. `anomaly_cancels_su5 at PhysProof/Physics/GUT/AnomalyCancellation.lean:199`, `grand_unified_proof_su5_  
  ↳ fix: Either pin the paper to an explicit commit hash on the title page (the dateline promises one; none is printed) and say every `:NNN` is relative to it,
- **gup-C-02** [major, conf 97, L2] `Papers/gup/index.html:197,371,423,527,964-966,1220,1263,1265`  
  "The Higgs blocker lives in PhysProof/Physics/GUT/SymmetryBreaking.lean: a real file (32 kB) with 8 open sorrys gating stabilizer_is_standard_model";   
  ↳ fix: Rewrite §1/§2/§3.3/§4/§7 Blocker #1/§11/§12 to record that the Higgs orbit analysis LANDED (stabilizer_is_standard_model proved, kernel-pure) and move
- **gup-C-03** [major, conf 96, L2] `Papers/gup/index.html:197,371,432,527,972-974,1220,1263,1265`  
  "The β-function blocker lives in PhysProof/Physics/GUT/CouplingUnification.lean: a real file (12 kB) with zero sorrys at HEAD ... but no unification c  
  ↳ fix: Replace §3.4/§7 Blocker #2 with the landed content: the kernel-checked non-unification theorems (one-loop, PDG inputs) and the MSSM crossing-scale agr
- **gup-C-04** [major, conf 95, L2] `Papers/gup/index.html:197,371,527,663,667,978-982,1220,1252,1263`  
  "The noSmallSubgroups field remains sorry'd there (topology mismatch blocker), so it propagates here as 1 sorry per instance"; "only the SU(n) → Matri  
  ↳ fix: State that the noSmallSubgroups field is kernel-proved for SU(n) at HEAD and that blocker #3 survives only as a ledger status; fix the quoted docstrin
- **gup-C-05** [major, conf 97, L2] `Papers/gup/index.html:120,133,185-187,357,379,568,574,588,958,1137-1150,1169,1261 and Pape`  
  "The pillar verdict at HEAD is BLOCKED (3 blocker(s)), exit 0" (abstract; repeated ~8 times); §5: "the same exit-code convention (0 on SHAPED, 1 on BL  
  ↳ fix: Print the HEAD verdict verbatim (`BLOCKED (1 blocker(s))`, exit 1) or pin a commit; delete the 'exit 0' claims and the self-contradictory sentence at 
- **gup-C-06** [major, conf 96, L2] `Papers/gup/index.html:133,353,369,833-837,952,1222,1196`  
  "eleven named-open axioms in scope (7 at L3 mathlib-debt, 4 at L4 physics-extended)"; §7: "A HEAD enumeration via grep -rnE \"^(private |noncomputable  
  ↳ fix: Recount to 12 = 1 L2 + 6 L3 + 5 L4; add a row for Spin10SpinorAnomalyFreeHolds.placeholder (referent Georgi 1982 Ch. 29 / Bilal §5; retirement: in-hou
- **gup-C-08** [major, conf 97, L2] `Papers/gup/index.html:414,500,519,624,630,717,727,731`  
  "anomaly_cancels_spin10_spinor (line~282, A(16)=0 by definitional unfolding)"; classifier table: `anomaly_cancels_spin10_spinor | done | genuine`; "Bo  
  ↳ fix: Reclassify anomaly_cancels_spin10_spinor as axiom-discharged (L4 placeholder), update the displayed Lean of the Spin(10) companion, add the placeholde
- **gup-C-10** [major, conf 97, L2] `Papers/gup/index.html:453,459,538-560 (headline text),771-801,1254`  
  Bootstrap companion displayed as `(∃ Δ_qcd : ℝ, 0 < Δ_qcd) ∧ ... (∃ (n : ℕ), n = 95) ∧ ...`, with physics meaning "a Brainfuck program of length 95 de  
  ↳ fix: Replace the displayed statements and §3.7/§6.6 prose with the s647 versions; state explicitly that the pre-s647 conjuncts 1 and 3 were inhabitation-on
- **gup-C-11** [major, conf 95, L3] `Papers/gup/index.html:602,673-691,696,1248 ; PhysProof/Targets/GrandUnification.lean:619-6`  
  "each companion states the same conclusion as a conditional-form headline but does not take the conclusion as a hypothesis"; displayed signature `theo  
  ↳ fix: Paper: name conjunct 4 as conditional-form in §4/§6.3/§11.3. Lean (L3, statement change): drop the three binders from grand_unified_proof_su5_uncondit
- **gup-C-12** [major, conf 96, L2] `Papers/gup/index.html:604,628,700,731,761,819`  
  "The full axiom surface visible from #print axioms grand_unified_proof_spin10_unconditional comprises: the kernel classical-logic triple plus Spin10,   
  ↳ fix: Add compact_simple_classification, psu_simple_axiom and Spin10SpinorAnomalyFreeHolds.placeholder to the §6 dependency lists and to §7 (or a 'cross-pil
- **gup-C-13** [major, conf 97, L2] `Papers/gup/index.html:1222,1254 vs 459,523,803-805`  
  §11: "The Bekenstein verification placeholder is load-bearing for §6.6 specifically — it is the axiom against which grand_unified_bootstrap_unconditio  
  ↳ fix: Rewrite lines 1222 and 1254 to say the placeholder is load-bearing for the conditional headline `grand_unified_bootstrap`, and that the companion repl
- **gup-C-14** [major, conf 98, L2] `Papers/gup/index.html:1218,1242-1254 vs 108,363,393,602`  
  §11.1: "The five sorry-free capstones of §6 cover anomaly cancellation, the suEquiv algebraic bridge, mass-gap universality, the SU(5) Georgi-Glashow   
  ↳ fix: Fix line 1218 to the §6 roster; retitle §11.3's suEquiv paragraph as a scaffolding note or drop it so five items are walked.
- **gup-C-15** [major, conf 95, L2] `Papers/gup/index.html:1009,1013 vs 179,338,466`  
  §8: "the GUP subgraph has fourteen open elements distributed across the graph: eleven yellow nodes for the named-open axioms and three orange-or-yello  
  ↳ fix: Rephrase as 'eleven axioms plus three blockers = fourteen named-open items, of which Figure 1 renders nine as non-green tiles', or recount against HEA
- **gup-C-16** [major, conf 96, L2] `Papers/gup/index.html:356,377,1063,1017,1113,1314 ; PhysProof/Validation/ParticlePhysics/G`  
  "the weak mixing angle from PDG 2024 [PDG 2024] (sin²θ_W(M_Z) = 0.23121 ± 0.00004 in MS-bar)"; "PDG 2024 [PDG 2024] reports the world average in the M  
  ↳ fix: Either cite PDG 2020 (Zyla et al., PTEP 2020 083C01, doi 10.1093/ptep/ptaa104) for 0.23121, or (L3) refresh the Lean Measurement to 0.23129 ± 0.00004 
- **gup-C-18** [major, conf 99, L1] `Papers/gup/index.html:1105`  
  "alpha_s_mz_tev_disjoint proves the measurement intervals at M_Z and 1 TeV are strictly disjoint (the M_Z upper edge of 0.1189 sits below the 1 TeV lo  
  ↳ fix: Rewrite: 'the 1 TeV upper edge 0.0923 sits below the M_Z lower edge 0.1171'.
- **gup-C-20** [major, conf 97, L2] `Papers/gup/index.html:399`  
  "For the SU(5) Georgi-Glashow embedding the homomorphism is (U, V, e^{iθ}) ↦ diag(e^{−2iθ/3} U, e^{iθ} V) ∈ SU(5), with kernel the discrete subgroup Z  
  ↳ fix: Write the embedding as (U, V, z) ↦ diag(z⁻² U, z³ V) with z ∈ U(1) (equivalently exponents (−2, 3) of the integer hypercharge character), then the sta

### gup__literature — 28 findings (2 critical, 13 major, 12 minor, 1 enhancement) · finder complete · verifier pending

- **gup-L-001** [critical, conf 95, L2] `Papers/gup/refs.bib @article{pdg_2024} (journal=PTEP 2024(8) 083C01, doi=10.1093/ptep/ptae`  
  Particle Data Group, Workman et al., 'Review of particle physics (2024 update)', PTEP 2024, 083C01, doi 10.1093/ptep/ptae127  
  ↳ fix: Replace the entry with: author={{Particle Data Group} and Navas, S. and others}, title={Review of Particle Physics}, journal={Physical Review D}, volu
- **gup-L-003** [critical, conf 88, L2] `Papers/gup/refs.bib @misc{cms_alphas_2015}; cited as [CMS 2015] at index.html:377 and desc`  
  cms_alphas_2015: 'Measurement and QCD analysis of double-differential inclusive jet cross sections in pp collisions at sqrt(s)=8 TeV and ratios to 2.7  
  ↳ fix: Split into two entries or replace with the real source: @article{cms_alphas_2015, author={{CMS Collaboration}}, title={Measurement of the inclusive 3-
- **gup-L-002** [major, conf 92, L2] `index.html:377 (C6), :1017, :1064 ('PDG 2024 reports the world average in the MS-bar schem`  
  the weak mixing angle from PDG 2024 [PDG 2024] (sin^2 theta_W(M_Z) = 0.23121 +- 0.00004 in MS-bar)  
  ↳ fix: Either (a) relabel to PDG 2020 everywhere in the paper and the quoted code block (matching the Lean anchor as harmonised), or (b) refresh the Lean Mea
- **gup-L-004** [major, conf 90, L2] `Papers/gup/refs.bib @misc{eriksson_master_map_2026} howpublished={viXra preprint 2602.0117`  
  Eriksson, Ll., 'Master Map: a 29-test audit for constructive 4D Yang-Mills mass gap', viXra preprint 2602.0117v2, 2026  
  ↳ fix: howpublished={ai.viXra preprint 2602.0117v3, \url{https://ai.vixra.org/abs/2602.0117}}; use the actual title 'THE MASTER MAP -- Audit Experiments Repo
- **gup-L-005** [major, conf 95, L3] `index.html:854 ('Baez & Huerta ... §5.1 Thm. 1'), :863 ('§5.2'), :883 ('Theorem 3 ... the `  
  Baez & Huerta, op. cit., §5.1 Thm. 1: the embedding SU(5) -> Spin(10) lifts ...; §5.2: the Pati-Salam group ... embeds into Spin(10); Theorem 3 (Levi   
  ↳ fix: Correct every Baez-Huerta locator: inclSU5_Spin10 -> B-H §3.2 Thm 2; inclPS_Spin10 -> §3.4 (Thms 4-6); baez_huerta_commutative_axiom -> §3.5 Thm 7 ('T
- **gup-L-006** [major, conf 85, L3] `index.html:863 ('the Pati-Salam group PS ≅ (Spin(6) x Spin(4))/Z2'), :928 ('The structural`  
  The structural-isomorphism content of the Pati-Salam result: PS ≅ (Spin(6) x Spin(4))/Z2. A theorem in the physics literature  
  ↳ fix: Restate the placeholder's documented content as PS ≅ Spin(4) x Spin(6) (B-H Thm 4) and, separately, that the induced map Spin(4)xSpin(6) -> Spin(10) h
- **gup-L-007** [major, conf 92, L2] `index.html:181 ('PhysLean (Tooby-Smith 2024, [Tooby-Smith 2024]; CPC vol. 308, 2025 ...) a`  
  PhysLean ... already formalises ... the Two-Higgs-Doublet potential stability proof (the first physics-paper-error found via formalisation, in Maniati  
  ↳ fix: Add @misc{tooby_smith_2026_2hdm, author={Tooby-Smith, J.}, title={Formalizing the stability of the two Higgs doublet model potential into Lean: identi
- **gup-L-008** [major, conf 93, L2] `index.html:850 (#1 Spin10 retirement plan: 'the Pin(p,q) group as a subgroup of the Cliffo`  
  The full construction requires real Clifford algebras Cl(p,q), ... the Pin(p,q) group as a subgroup of the Clifford units, and Spin(p,q) as the even-s  
  ↳ fix: Rewrite the #1 retirement plan: 'Mathlib already defines pinGroup/spinGroup as submonoids of the Clifford algebra (Mathlib.LinearAlgebra.CliffordAlgeb
- **gup-L-009** [major, conf 90, L2] `index.html:408 (§3.2: 'A(16)=0 is a consequence of the triality symmetry of Spin(8) and it`  
  the cubic Casimir of a real or pseudoreal representation vanishes identically [Georgi 1982]  
  ↳ fix: Replace both wrong explanations with: 'A(16)=0 because so(10) admits no totally symmetric cubic invariant (d^{abc}=0 for so(N), N != 6), so every repr
- **gup-L-010** [major, conf 90, L3] `index.html:980 (Blocker #3: 'no non-trivial subgroup of G is contained in U. This is the c`  
  This is the conclusion of the Gleason-Yamabe theorem [Gleason 1952, Yamabe 1953] for locally Euclidean topological groups  
  ↳ fix: Rewrite :980: 'NSS is the hypothesis of Gleason's 1952 theorem (NSS locally compact groups are Lie groups); its converse -- every Lie group has NSS --
- **gup-L-011** [major, conf 85, L2] `index.html:797 ('the mass gap bounds the Bekenstein entropy of a verifying region as S <= `  
  the Bekenstein bound in turn limits the computation ... S <= A / 4 G ... named referent Bekenstein 1981  
  ↳ fix: Either cite the holographic bound ('t Hooft 1993 gr-qc/9310026; Susskind 1995 J. Math. Phys. 36 6377; Bousso 1999 JHEP 07 004) for conjunct 4 as state
- **gup-L-019** [major, conf 90, L2] `index.html:620 ('the antisymmetric two-tensor satisfies A(∧²C^N) = N − 4 [Bilal 2008]') an`  
  the three coefficient definitions (anomaly_fundamental, anomaly_antifundamental, anomaly_antisymmetric) ... pin their numerical content against [Bilal  
  ↳ fix: Cite a source that actually tabulates the cubic anomaly coefficients, e.g. Georgi 1982 (Lie Algebras in Particle Physics, ch. on SU(N) anomalies: A(an
- **gup-L-022** [major, conf 92, L2] `index.html:377,1017,1064,1113 ([PDG 2024] anchors: sin²θ_W, M_Z, α_s, proton-decay bound);`  
  the weak mixing angle from PDG 2024 ... sin²θ_W(M_Z) = 0.23121 ± 0.00004 ... M_Z = 91.1876 ± 0.0021 GeV ... PDG 2024 reports  
  ↳ fix: (1) Add @article{pdg_2026, author={{Particle Data Group} and Takahashi, F. and others}, title={Review of Particle Physics}, journal={Int. J. Mod. Phys
- **gup-L-025** [major, conf 95, L2] `index.html:181 ('GitHub HEPLean/PhysLean; previously HepLean'), §11 external-audit note; r`  
  PhysLean ... GitHub HEPLean/PhysLean; previously HepLean ... website physlean.com  
  ↳ fix: Rename throughout to 'Physlib (formerly PhysLean, formerly HepLean; now under leanprover-community, https://github.com/leanprover-community/physlib, h
- **gup-L-026** [major, conf 93, L2] `index.html:181 ('PhysLean ... already formalises the Standard-Model gauge group, the SU(5)`  
  PhysLean ... already formalises ... the SU(5) Georgi-Glashow group, the Pati-Salam SU(4) × SU(2) × SU(2) embedding  
  ↳ fix: Rewrite :181: 'Physlib formalises the Standard-Model gauge group (with its ℤ₆ quotient), local anomaly cancellation as polynomial-equation systems, th

### riemann__core — 33 findings (4 critical, 16 major, 12 minor, 1 enhancement) · finder complete · verifier pending

- **riemann-C-001** [critical, conf 97, L2] `Papers/riemann/index.html:453 (§3 step 3), :661 (§6.3); drafts/03-dag.tex:165; drafts/06-s`  
  "Lean anchor: PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2626 (spectral_theorem), discharged against the private spectral_theorem_axiom  
  ↳ fix: Rewrite §3 step 3 and §6.3: anchor = PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean:1810 spectral_theoremB, statement '∃! E : BorelPVM H, R
- **riemann-C-002** [critical, conf 96, L2] `Papers/riemann/index.html:125 (header), :133 (abstract), :190, :379 (C2 'the substantive p`  
  "1 sorry-free unconditional companion in Riemann scope (berryKeatingConjecture_unconditional ...) is the substantive proof the paper offers"; step 7:   
  ↳ fix: Re-frame the headline: drop '1 sorry-free unconditional companion' from header/abstract as a substance claim; state that ∃ H, Nonempty (BerryKeatingOp
- **riemann-C-009** [critical, conf 96, L2] `Papers/riemann/index.html:687 (§6.4 'Mathlib's PNT'), :695, :697; refs 'Mathlib Community `  
  "Mathlib4 ships the prime number theorem in the Mathlib.NumberTheory.LSeries.PrimeCounting module [Mathlib Community 2024], derived from the Mathlib.N  
  ↳ fix: Delete the 'Mathlib's PNT' paragraph and the two follow-ups that rest on it (:687, :695 'Mathlib's PNT prioritises…', :697 'which is what Mathlib foll
- **riemann-C-010** [critical, conf 96, L2] `Papers/riemann/index.html:640, :648 (§6.2 'Status … 90%-complete … one named Layer 1 retir`  
  "the bounded-measurable extension closes via the principled Layer 1 axiom weighted_stepFun_L2_convergence at line 1858, whose retirement plan (~200 LO  
  ↳ fix: Rewrite §6.2 Status and §6.3 Status-at-HEAD: name the s800/s803 kernel refutations, classify integralBounded (measurable branch) and stones_theorem_fo
- **riemann-C-003** [major, conf 95, L2] `Papers/riemann/index.html:509 (step 10 'classifier-verdict-genuine under the s247 discipli`  
  "The first tactic is obtain, not exact some_axiom; the axiom-discharge detector no longer flags the body as direct axiom dispatch. The classifier verd  
  ↳ fix: Make §3 step 10, §4 and §11 agree with :539 and with the live classifier: berryKeatingConjecture_unconditional is axiom_discharged (transitively, dete
- **riemann-C-004** [major, conf 97, L2] `Papers/riemann/index.html:1321 (References, ref-berry_keating_1999a); PhysProof/Targets/Ri`  
  "Berry, M. V., & Keating, J. P. (1999). H = xp and the Riemann zeros. Nonlinearity, 12(2), 295–301. doi:10.1088/0951-7715/12/2/009"  
  ↳ fix: Regenerate index.html from refs.bib (or hand-edit :1321) to the @incollection form; replace 'Nonlinearity 12 (1999)' with 'in Supersymmetry and Trace 
- **riemann-C-005** [major, conf 99, L1] `Papers/riemann/index.html:174,184,190,379,383,437,439,445,461,472,477,485,487,493,503,509,`  
  e.g. "berry_keating_operator_existence_axiom, declared inline at PhysProof/Targets/RiemannHypothesis.lean:365 and registered ... at PhysProof/Axioms/M  
  ↳ fix: Either print the pinned commit hash (build.sh already records git rev-parse HEAD per :220) next to every line anchor, or drop line numbers in favour o
- **riemann-C-006** [major, conf 98, L1] `Papers/riemann/index.html:472, :477 (§3 step 6), :714, :732 (§6.5); refs.bib:301 (loeffler`  
  "live at Mathlib.NumberTheory.LSeries.{HurwitzZeta,RiemannZeta,ZetaEquiv,Nonvanishing,Convergence}"  
  ↳ fix: Replace ZetaEquiv with the real modules (RiemannZeta for riemannZeta_one_sub; ZetaZeros for isDiscrete_riemannZetaZeros; Nonvanishing for riemannZeta_
- **riemann-C-007** [major, conf 95, L2] `Papers/riemann/index.html:178, :383, :400, :401, :501 ('BLOCKED (3 blockers)', 'gap ... cu`  
  "the audit returns BLOCKED (3 blockers) — the three named blockers being residue_theorem, riemann_zeta_specialization, and berry_keating_spectral_brid  
  ↳ fix: Paper: update to the live verdict and name the resolved blocker as resolved (under-claim). Project (outside paper, L2): update docs/pillar-criteria.js
- **riemann-C-011** [major, conf 93, L2] `Papers/riemann/index.html:640, :644 (§6.2)`  
  "define ∫^(n) f dE as a step function …, verify that the sequence is Cauchy in the operator norm topology …, and take the limit"; "Mathlib's C*-algebr  
  ↳ fix: Replace the two paragraphs with the actual construction (weak/sesquilinear definition via stepApprox_convergence → continuousLinearMapOfBilin; no CFC 
- **riemann-C-012** [major, conf 92, L2] `Papers/riemann/index.html:461 (§3 step 4: 'axiom-discharged (the unconditional companion)'`  
  "Classifier verdict: specified (conditional form) / axiom-discharged (the unconditional companion)" vs "The first tactic is by_cases, so the classifie  
  ↳ fix: Make §3 and §6.3 agree; describe stones_theorem_unconditional as 'classifier genuine (case split), mathematically axiom-discharged on every Nontrivial
- **riemann-C-013** [major, conf 93, L2] `Papers/riemann/index.html:431 ('spectrum_real … the one fact Step 10 cannot proceed withou`  
  "proves the load-bearing fact σ(T) ⊂ ℝ … (the spectrum_real theorem, the one fact Step 10 cannot proceed without)"; "The spectral bridge is the formal  
  ↳ fix: State plainly that spectralBridge/riemannHypothesis_conditional carry no spectral content (hrec ⟺ conclusion; _bk unused) and that spectrum_real is no
- **riemann-C-015** [major, conf 97, L2] `Papers/riemann/index.html:563 (§5 'The static figure is pinned to a single commit'), :585`  
  "The build script for the paper (Papers/riemann/build.sh) records the git rev-parse HEAD at PDF-compile time and embeds it as a metadata stamp in the   
  ↳ fix: Either implement the stamp (build.sh: `git rev-parse HEAD` → SVG <metadata> and a printed hash in the header/§10) or delete the two sentences and prin
- **riemann-C-017** [major, conf 97, L2] `Papers/riemann/index.html:763 (§6.6), echoed :891, :866`  
  "the critical-line decomposition is the conjunct stronger than RH proper …: it asserts not merely Re(z) = 1/2 (which would follow from zerosAreEigenva  
  ↳ fix: Replace with: 'the decomposition clause is equivalent to Re(z)=1/2, i.e. it IS the Riemann Hypothesis; the axiom therefore asserts RH conjoined with b
- **riemann-C-018** [major, conf 95, L2] `Papers/riemann/index.html:835-842 (§6.8 'The headline theorem. The conditional RH capstone`  
  "The conditional RH capstone at RiemannHypothesis.lean:427: theorem berryKeatingConjecture_unconditional : ∃ (H : Type) …, Nonempty (BerryKeatingOpera  
  ↳ fix: Print riemannHypothesis_conditional as the 'conditional RH' theorem (and say its hypothesis hrec is RH restated, per riemann-C-013); describe berryKea
- **riemann-C-021** [major, conf 85, L2] `Papers/riemann/index.html:170, :886, :933, :972, :1374 (ref wightman_1959 'Earliest writte`  
  "Hilbert and Pólya's oral conjecture of 1914 … (reported retrospectively in Wightman 1959 [Wightman 1959] and standardised by Edwards 1974)"; "Wightma  
  ↳ fix: Cite Pólya's 1982 letter to Odlyzko (reproduced on Odlyzko's page) for the origin and Montgomery 1973 as the earliest published mention; drop the Wigh
- **riemann-C-022** [major, conf 97, L1] `Papers/riemann/index.html:1012 (§9 density)`  
  "N(10^13) ≈ 1.97 × 10^13 (Gourdon), in agreement with the von Mangoldt prediction"  
  ↳ fix: Either 'N(2.446 × 10^12) = 10^13' or 'N(10^13) ≈ 4.31 × 10^13'; state which and recompute.
- **riemann-C-023** [major, conf 94, L2] `Papers/riemann/index.html:1006 ('the MontgomeryPairCorrelationHolds.placeholder carrier is`  
  "the MontgomeryPairCorrelationHolds.placeholder carrier is empirically anchored against Odlyzko's numerical work via the Validation/ scaffold describe  
  ↳ fix: Delete the :1006 sentence or rewrite as 'would be anchored once Validation/RiemannNumericalZerosTest.lean lands'; rewrite C5 to say the Riemann pillar
- **riemann-C-025** [major, conf 93, L2] `Papers/riemann/index.html:1314 ('David Loeffler and Greg Stoll, whose 2025 Mathlib contrib`  
  "the analytic foundation laid by David Loeffler and Greg Stoll, whose 2025 Mathlib contribution formalised the Hurwitz zeta function …"  
  ↳ fix: Cite Loeffler (2024, Mathlib #12897/#13273) for Hurwitz/Riemann zeta and Stoll, M. (2024, #19043) for nonvanishing; fix both name forms; verify or dro
- **riemann-C-033** [major, conf 97, L2] `PhysProof/Targets/RiemannHypothesis.lean:20 (dashboard `links:` block: 'Loeffler & Stoll, `  
  "Loeffler & Stoll, Formalizing the Riemann zeta function (2025) | https://arxiv.org/abs/2501.04348"  
  ↳ fix: Remove the arXiv link or replace it with the Mathlib PRs (#12897, #13273, #19043) / mathlib4_docs pages; regenerate the dashboard node links.

### riemann__literature — 29 findings (3 critical, 9 major, 13 minor, 4 enhancement) · finder complete · verifier pending

- **riemann-L-01** [critical, conf 88, L2] `Papers/riemann/refs.bib (wightman_1959 note); drafts/01-introduction.tex:21-23; drafts/07-`  
  refs.bib: 'Earliest written record of the Hilbert--Pólya conjecture; transcribed from oral tradition.' Text: 'Hilbert and Pólya's oral conjecture of 1  
  ↳ fix: Replace every 'reported in Wightman 1959 / standardised by Edwards 1974' with: 'suggested orally by Pólya to Landau c. 1912–14 (Pólya, letter to Odlyz
- **riemann-L-13** [critical, conf 97, L1] `Papers/riemann/refs.bib (newman_1980, doi field); index.html reference list entry ref-newm`  
  newman_1980: 'Simple analytic proof of the prime number theorem', Amer. Math. Monthly 87(9) 693–696, doi 10.1080/00029890.1980.11995128  
  ↳ fix: Set doi = {10.2307/2321853} (JSTOR) for newman_1980; regenerate index.html reference list.
- **riemann-L-14** [critical, conf 97, L1] `Papers/riemann/refs.bib (hellinger_toeplitz_1910, doi field); index.html ref-hellinger_toe`  
  hellinger_toeplitz_1910: Math. Ann. 69, 289–330, doi 10.1007/BF01456825  
  ↳ fix: doi = {10.1007/BF01456325}.
- **riemann-L-02** [major, conf 95, L2] `drafts/09-empirical.tex:228-230; index.html:1012`  
  '$N(10^{13}) \approx 1.97 \times 10^{13}$ (Gourdon 2004), in agreement with the von Mangoldt prediction'  
  ↳ fix: Replace with a statement Gourdon actually supports, e.g. 'the 10^13-th zero lies at height ≈2.4462×10^12, where N(T) agrees with the Riemann–von Mango
- **riemann-L-03** [major, conf 90, L2] `drafts/08-bk-axiom.tex:59-61, 167-169; drafts/06-stack.tex:622-623, 706-707; index.html:73`  
  Sierra and Townsend 2008: 'the Hamiltonian H=(xp+px)/2 with modified boundary conditions'; 'refined the regulator to a smooth quantum-mechanical confi  
  ↳ fix: Describe Sierra–Townsend 2008 as 'a Landau-level realisation of Connes's absorption-spectrum regularisation of xp'. If the 'smooth confining potential
- **riemann-L-04** [major, conf 88, L2] `drafts/08-bk-axiom.tex:61-63; drafts/06-stack.tex:623-626; index.html:738, 937`  
  Bender–Brody–Müller 2017: 'a PT-symmetric variant on a complex contour'; 'pursued a PT-symmetric non-Hermitian variant with similarly suggestive spect  
  ↳ fix: Rewrite: 'Bender, Brody and Müller 2017 proposed a non-Hermitian operator with classical limit 2xp whose formal eigenvalues, under a boundary conditio
- **riemann-L-05** [major, conf 93, L2] `drafts/09-empirical.tex:56-58, 99-102; drafts/02-contributions.tex:143-145; drafts/11-limi`  
  'rigorous interval-arithmetic verification on the first 10^{11} in Platt 2010'; 'The modern numerical horizon, supplemented by rigorous interval arith  
  ↳ fix: Add platt_trudgian_2021 to refs.bib; rewrite the horizon sentence: 'rigorously verified to height 3·10^12 (≈1.2×10^13 zeros) by Platt & Trudgian 2021,
- **riemann-L-09** [major, conf 92, L2] `Papers/riemann/refs.bib (mathlib_cauchy_integral note); drafts/10.5-mathlib-campaign.tex:3`  
  'Cauchy's integral formula ... merged ≈ April 2024 (PR #10000)'; 'Cauchy's integral formula has been present since approximately April 2024'  
  ↳ fix: 'Cauchy's integral formula has been in Mathlib since January 2022 (mathlib3 PR #10000, Y. Kudryashov; ported to Mathlib 4 in 2023)'. Fix bib note and 
- **riemann-L-15** [major, conf 93, L2] `drafts/06-stack.tex:406-416, 426, 456-461, 497-499; index.html:687, 695`  
  'Mathlib4 ships the prime number theorem in the Mathlib.NumberTheory.LSeries.PrimeCounting module, derived from ... Nonvanishing ... upstreamed in 202  
  ↳ fix: Rewrite the paragraph: Mathlib (v4.30) has Chebyshev bounds, ζ(1+it)≠0 (Nonvanishing) and Dirichlet's theorem, but NOT the asymptotic π(x)∼x/log x; th
- **riemann-L-16** [major, conf 92, L2] `drafts/11-limits.tex:90-93; index.html:1205`  
  'Bombieri's 2000 statement of the Clay problem reviews the analytic state of the art and notes the physics-inspired Berry–Keating proposal as one of s  
  ↳ fix: 'Bombieri's 2000 statement reviews the analytic state of the art and records the Hilbert–Pólya view and the Montgomery–Odlyzko–Rudnick–Sarnak random-m
- **riemann-L-24** [major, conf 90, L2] `drafts/11-limits.tex:75-85 ('The fraction of nontrivial zeros known to lie exactly on the `  
  Best unconditional proportion on the critical line is 2/5 (Conrey 1989); Lean's analytic-number-theory frontier is Mathlib + PNT+ + strongpnt.  
  ↳ fix: Revise §11: 'Levinson 1/3 (1974), Conrey 2/5 (1989), 5/12 (Pratt et al. 2020), 2/3 simple-and-on-the-line (Alpöge–Furman 2026, Lean-verified)'; add bo
- **riemann-L-28** [major, conf 95, L2] `index.html:453, 661; drafts/03-dag.tex:165; drafts/06-stack.tex:306`  
  'spectral_theorem at SpectralTheorem.lean:2626, discharged against the private spectral_theorem_axiom at line 2607. Classifier verdict: axiom-discharg  
  ↳ fix: Re-anchor the spectral-theorem node to `spectral_theoremB` (SpectralUniqueness.lean:1810), verdict genuine, standard axioms only; note the grade chang

### signed-riesz__core — 19 findings (8 major, 11 minor) · finder complete · verifier pending

- **signed-riesz-C-001** [major, conf 98, L1] `Papers/theorem-shorts/signed-riesz/index.html lines 100,137,142 (+ draft.tex:52,114; main.`  
  'Lean anchor: PhysProof/Analysis/Measure/SignedRiesz.lean:1207 · closed session 419, iter-24, commit 624d9eac' and §2 'The Lean declaration as it live  
  ↳ fix: Cite by declaration name + pinned commit permalink (e.g. sourcehut blob at 624d9eac6 → line 1177), or drop line numbers entirely and keep only `signed
- **signed-riesz-C-002** [major, conf 97, L1] `index.html lines 164,172,187,197,208,258,354 — SignedRiesz.lean:82-83, :1132, :159, :1007,`  
  Every secondary line reference is presented as 'as it lives ... at the closing commit 624d9eac'  
  ↳ fix: Regenerate every line reference from one declared snapshot (recommend the actual drafting HEAD 7bcd7e581 and say so, or re-pin everything to 624d9eac6
- **signed-riesz-C-003** [major, conf 95, L2] `index.html line 100 (dateline+scope), 142, 354, 391 — 'guarded by an assert_no_sorry linte`  
  The theorem is closed sorry-free ... and guarded by an assert_no_sorry linter (at the closing commit 624d9eac)  
  ↳ fix: (a) Attribute the guard to s421 / 7bcd7e581. (b) Rewrite §6: assert_no_sorry guards sorry-freedom; the trio-only axiom set is verified by #print axiom
- **signed-riesz-C-004** [major, conf 99, L1] `index.html line 111 (abstract) and line 134 (§1): 'MeasureTheory.RealRMK.rieszMeasure'`  
  Mathlib version 4.30 carries the positive case as MeasureTheory.RealRMK.rieszMeasure in Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real  
  ↳ fix: Replace `MeasureTheory.RealRMK.rieszMeasure` with `RealRMK.rieszMeasure` in the abstract and §1 (and draft.tex/main.tex).
- **signed-riesz-C-005** [major, conf 96, L1] `index.html line 411 (References: rudin_1991) and every 'Rudin 1991 §6 / §6.19' cite (lines`  
  Rudin, W. (1991). Functional Analysis (2nd ed.). McGraw-Hill. ISBN 0-07-054236-8. §6 develops signed measures and the Riesz–Markov–Kakutani theorem; §  
  ↳ fix: In index.html + bundle: 'Rudin, W. (1987). Real and Complex Analysis (3rd ed.). McGraw-Hill. ISBN 0-07-054234-1.' and change the cite key/label to Rud
- **signed-riesz-C-006** [major, conf 95, L1] `index.html <title> line 6 ('18-session'); §1 line 145 ('18 iterations across 14 calendar s`  
  eighteen iterations across fourteen calendar sessions (PhysProof sessions 408–419)  
  ↳ fix: Replace all 'fourteen/14' with 'twelve/12' (408–419 inclusive, verified by JOURNAL/session-408..419.md each mentioning SignedRiesz), fix <title> to 'e
- **signed-riesz-C-008** [major, conf 96, L2] `index.html line 282 (§4 iter-10 'ContinuousMap.posPart and ContinuousMap.negPart') and lin`  
  Upstream consumed: Mathlib's ContinuousMap.posPart, ContinuousMap.negPart  
  ↳ fix: §4 iter-10: 'in-house `posPart`/`negPart` on C(K, ℝ) (`SignedRiesz.lean:493,497`), built on Mathlib's `Lattice C(K, ℝ)` from `Topology.ContinuousMap.O
- **signed-riesz-C-009** [major, conf 90, L2] `index.html lines 175 (§2 'Pseudo-metrizability is the standard textbook precondition for t`  
  The hypothesis is the textbook hypothesis ... Folland [§7.3] uses metrizability ... There is no level of abstraction at which the proof typechecks whi  
  ↳ fix: Rewrite §2/§6: 'Textbooks obtain uniqueness by restricting to regular measures on any compact Hausdorff K; we instead assume pseudo-metrizability, und

### signed-riesz__literature — 13 findings (5 major, 6 minor, 2 enhancement) · finder complete · verifier pending

- **signed-riesz-L-001** [major, conf 97, L1] `Papers/theorem-shorts/signed-riesz/refs.bib entry rudin_1991 (edition/year/ISBN fields)`  
  @book{rudin_1991, title={Real and Complex Analysis}, edition={2nd}, publisher={McGraw-Hill}, year={1987}, isbn={0-07-054234-1}}  
  ↳ fix: In refs.bib set rudin_1991 edition={3rd}; keep year 1987 / ISBN 0-07-054234-1; optionally rename key to rudin_1987 (4 cite sites in draft.tex) since t
- **signed-riesz-L-002** [major, conf 98, L1] `Papers/theorem-shorts/signed-riesz/refs.bib entry folland_1999 (edition field)`  
  @book{folland_1999, title={Real Analysis: Modern Techniques and Their Applications}, edition={3rd}, publisher={Wiley-Interscience}, year={1999}, isbn=  
  ↳ fix: refs.bib folland_1999: edition={2nd}.
- **signed-riesz-L-003** [major, conf 96, L2] `Papers/theorem-shorts/signed-riesz/index.html References block (Rudin entry) and dashboard`  
  Rudin, W. (1991). Functional Analysis (2nd ed.). McGraw-Hill. ISBN 0-07-054236-8. §6 develops signed measures and the Riesz–Markov–Kakutani theorem; §  
  ↳ fix: Regenerate index.html's reference list from refs.bib (after L-001/L-002) or hand-edit the Rudin entry to 'Rudin, W. (1987). Real and Complex Analysis 
- **signed-riesz-L-010** [major, conf 95, L2] `Papers/theorem-shorts/signed-riesz/draft.tex §1 ('Cybenko's \S III proof routes through si`  
  Cybenko's §III proof routes through signed Riesz ... using a discriminatory-function lemma [Cybenko 1989] Lemma 1 to force the measure to be zero  
  ↳ fix: Write 'Cybenko's Theorem 1 (§2) routes through signed Riesz ... then Lemma 1 (§2) forces μ = 0' and correct the bib note to 'Theorem 1 (§2) invokes Ha
- **signed-riesz-L-011** [major, conf 88, L2] `Papers/theorem-shorts/signed-riesz/draft.tex §5 'Downstream unblocked' item 2 ('The ReLU d`  
  The ReLU discriminatory property: ∫ relu(w·x+b) dμ = 0 for all w,b implies μ = 0. Cybenko 1989 Lemma 1, direct because ReLU is non-zero on a half-spac  
  ↳ fix: Say 'the ReLU analogue of Cybenko's Lemma 1 (Cybenko proves it for bounded sigmoidals; ReLU is covered by Leshno–Lin–Pinkus–Schocken 1993, Theorem 1)'

### modules-and-ledgers__core — 29 findings (13 major, 16 minor) · finder complete · verifier pending

- **ML-001** [major, conf 90, L1] `.papers-render-audit.json (generated 2026-08-31T02:46:20Z); consumed by scripts/papers-cov`  
  summary: pass 236 / fail 4 / render_fail 4 — files flagged katex_errors: PhysProof/Algebra/LieGroup/CompactSimple.lean (3× \begin{psmallmatrix}), SOCo  
  ↳ fix: Re-run `make papers-render-check` (node tests/papers-render-audit.js) after the s895 pages are deployed to KV, commit the refreshed .papers-render-aud
- **ML-002** [major, conf 97, L1] `.papers-db entries for PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean and `  
  Papers/README.md: module pages 'are auto-generated from the source tree by scripts/export-papers-html.py' and 'regenerated on each session end'. The D  
  ↳ fix: Patch the two .papers-db `paper` strings to the corrected text (or force-regenerate exactly those two nodes) so DB == disk, then add an exporter self-
- **ML-003** [major, conf 95, L2] `Papers/modules/PhysProof_Physics_QFT_Constructive_RenormalizationGroup.html (published mod`  
  "The two registered theorems in the file — asymptotic_freedom_SUN and uv_stability — are both proved without sorry, giving a closed formal foundation   
  ↳ fix: Regenerate the RenormalizationGroup node (`make papers` will do so: input_hash no longer matches) and re-export; until then add a stale banner. Longer
- **ML-004** [major, conf 95, L2] `Papers/modules/PhysProof_Foundations_QuantumDarwinism_SpectrumBroadcast.html`  
  "In PhysProof the theorem strong_qd_implies_approx_sbs proves, sorry-free, the existence of a positive constant C with C ≤ √ε + √δ — establishing that  
  ↳ fix: Regenerate the SpectrumBroadcast node and re-export; and add to export-papers-html.py a cheap cross-check that flags any page sentence pairing 'theore
- **ML-006** [major, conf 97, L2] `README.md:152-163 (root README, '## Published papers')`  
  "Six papers are published and served from the dashboard (… header → "Interesting Papers")" followed by a 6-row table (awareness, in-verse, validation-  
  ↳ fix: Replace the hand-written table with the 13/14-row list (or generate it from scripts/paper-manifests.py's PAPERS registry + the pillar/short routes) an
- **ML-007** [major, conf 95, L3] `README.md:136`  
  "The paper introduces a four-condition property AWARENESS (small caps, technical sense, strictly weaker than phenomenal consciousness)"  
  ↳ fix: Rewrite to the V4.0+ wording used in CLAUDE.md/STRATEGY.md: 'entailing no phenomenal property and claiming no rank on a consciousness scale'.
- **ML-011** [major, conf 98, L2] `Papers/README.md (Standalone list + Status ledger table)`  
  "the table at the bottom of this section is the authoritative ledger" — 16 rows, none for einselection-coarse-grained.  
  ↳ fix: Add the standalone bullet and the ledger row: einselection-coarse-grained | V1.0 | 2026-08-21 | Foundations/QuantumDarwinism/{Einselection,Redundancy,
- **ML-018** [major, conf 97, L2] `dashboard/src/html/client-app.js:6104-6122 (Interesting Papers dropdown data)`  
  date cells: awareness 'April 2026 · V4.0'; in-verse 'April 2026 · V1.3'; chiang-reply 'June 2026 · V1.3'; cyclic-universe 'June 2026 · V2'; compressio  
  ↳ fix: Correct the eight cells (or derive label/date from a single registry — scripts/paper-manifests.py already knows every slug; add version+date there and
- **ML-019** [major, conf 95, L2] `dashboard/src/lib/site-registry.js:57-101`  
  date: 'April 2026 · V4.0' (awareness), 'April 2026 · V1.3' (in-verse), 'June 2026 · V1.3' (chiang-reply), 'June 2026 · V1.0' (compression-intelligence  
  ↳ fix: Fix alongside ML-018 from one source; add a cross-surface lint (`make lint-surfaces` family) that greps each served index.html banner and compares to 
- **ML-023** [major, conf 97, L2] `Papers/modules/PhysProof_Foundations_InformationThermodynamics_ThermoTriangle.html`  
  "…falls strictly below the bound — the \"sub-Landauer\" regime in which the bound is approached but not saturated (landauer_berut_sub_saturation, prov  
  ↳ fix: Regenerate the ThermoTriangle node now (do not wait for a full `make papers`): `python3 scripts/generate-papers.py --only PhysProof/Foundations/Inform
- **ML-024** [major, conf 97, L2] `Papers/modules/PhysProof_Validation_LandauerTest.html`  
  "(landauer_long_chain_jun_brackets_limit_berut_undersaturates) The Jun 1σ band brackets the Landauer limit while the Bérut 1σ band lies entirely below  
  ↳ fix: Regenerate the LandauerTest node and re-export (same mechanism as ML-023).
- **ML-025** [major, conf 97, L2] `Papers/modules/PhysProof_Validation_CrossValidation.html`  
  "The theorem glueball_spectrum_resolved conjoins glueball_0pp_2pp_disjoint and glueball_2pp_0mp_disjoint." … "(iv) the glueball states 0++, 2++, 0−+ a  
  ↳ fix: Regenerate the CrossValidation node and re-export; add the 'page predates source' banner mechanism.
- **ML-029** [major, conf 90, L2] `Papers/modules/*.html (235 pages) vs PhysProof/**/*.lean at HEAD`  
  Papers/README.md: the pages 'provide citation-stable URLs for each formalized object' and are 'auto-generated from the source tree'.  
  ↳ fix: (1) Regenerate the 7+4 named nodes immediately (targeted, not the $150 full run). (2) Make staleness visible: exporter stamps each page with generated


## Source (critical + major only)

### U00__audit — 12 findings (1 major, 6 minor, 5 enhancement) · finder complete · verifier pending

- **U00__audit-001** [major, conf 95, L2] `PhysProof/Linter.lean:263-286 (checkBarePropField) / :308 (barePropField)`  
  The build-gated `barePropField` linter has been unable to fire on ANY structure field since the session-253 'tightening' (commit be37adc58). It whnf's  
  ↳ fix: Replace the raw-type check with: `let some (.inductInfo ind) := env.find? declName | return none` then `forallBoundedTelescope fieldInfo.type (some (i

### U01__audit — 29 findings (3 major, 19 minor, 7 enhancement) · finder complete · verifier pending

- **U01__audit-001** [major, conf 95, L2] `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean:1330 SpecialUnitaryGroup.killingForm_negati`  
  .sorry-db labels the MatrixLieGroup theorem `killingForm_negative_definite` proof_kind=axiom_discharged, but the proof is a genuine pure-kernel argume  
  ↳ fix: Key the classifier's axiom_discharged/specified/vacuous sets by (file, name) or by fully-qualified name (the report already carries `file`); re-run `m
- **U01__audit-005** [major, conf 95, L3] `PhysProof/Algebra/LieGroup/Representations.lean:293 LieGroupRep.IsIrreducible`  
  The nontriviality guard `V ≠ PUnit →` is a type-level inequality that does not exclude zero-dimensional representation spaces: the zero representation  
  ↳ fix: L3 statement change: `def IsIrreducible ρ : Prop := Nontrivial V ∧ ∀ W : Submodule ℂ V, (∀ g, ∀ w ∈ W, ρ.ρ g w ∈ W) → W = ⊥ ∨ W = ⊤`. Adjust `schurs_l
- **U01__audit-006** [major, conf 92, L3] `PhysProof/Algebra/LieGroup/CompactSimple.lean:873 lieDim (and :850 compact_simple_classifi`  
  `lieDim G` is kernel-provably the SAME natural number for every compact simple group: `lieDim SU(2) = lieDim SU(3) = lieDim E₈ = lieDim G₂` all close   
  ↳ fix: L3. Minimal honest step (~150 LOC): add a field `lieDim : ℕ` (or `lieAlgDim`) to `CompactSimpleLieGroup` — or a separate class `HasLieDim G` — with in

### U02__audit — 13 findings (2 major, 5 minor, 6 enhancement) · finder complete · verifier pending

- **U02__audit-001** [major, conf 95, L3] `PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean:2151 SpecialOrthogonalGroup.SU2_dou`  
  Six live, sorry-free, pure-kernel theorems of this file — including the headline SU(2)→SO(3) double cover — are classified proof_kind='stale', provena  
  ↳ fix: Re-point the six records' file/line to SpecialOrthogonalGroup.lean (the guard block at :2255 is 'auto-generated from .sorry-db' and already names them
- **U02__audit-002** [major, conf 90, L3] `PhysProof/Targets/ConstructiveProofChain.lean:443-457 bakryEmeryStep (narrates PhysProof.b`  
  bakryEmeryStep records status := .proved, modulePath 'Algebra.LieGroup.MatrixLieGroup', keyResult 'bakryEmeryCurvature_SUN', output 'Ric(SU(N)) = N/4,  
  ↳ fix: modulePath := "Algebra.LieGroup.SpecialOrthogonalGroup"; status := .partiallyDone (or a new 'definition-only' tag), output/physicsContent reworded to 

### U03__audit — 22 findings (1 critical, 3 major, 14 minor, 4 enhancement) · finder complete · verifier pending

- **U03__audit-005** [critical, conf 99, L3] `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:259 adjointFieldMap_exists`  
  The axiom is FALSE, not merely 'not provable' as its docstring says: it quantifies over EVERY `OperatorValuedDistribution n H`, and the structure admi  
  ↳ fix: L3 (statement change on a published type), the fix the docstring itself names: add a structure field `adjoint_vector_exists : ∀ f y, ∃ z : H, ∀ x : co
- **U03__audit-006** [major, conf 95, L1] `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:236-258 (axiom docstring),`  
  The docstring calls the axiom 'NOT provable from the current structure' and 'the Riesz-representation boundedness debt ... not yet available'; the NAR  
  ↳ fix: L1 docstring: replace 'NOT provable' with 'REFUTED (kernel-checked counter-model, <file>)'; retire the 'upstream boundedness infrastructure' reason (t
- **U03__audit-009** [major, conf 88, L3] `PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:617-620 CameronMartinSpace; :82`  
  `CameronMartinSpace μ := Set.range μ.covariance` is NOT the Cameron-Martin space. The docstring itself says 'H_CM = Range(C^{1/2})' and two lines late  
  ↳ fix: L3 (published name/statement): either (a) rename `CameronMartinSpace` → `covarianceRange` and retitle `cameron_martin` → `cameron_martin_of_mem_range_
- **U03__audit-014** [major, conf 95, L2] `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:386-396 OSHilbertSpace`  
  `OSHilbertSpace rp` is a `def … : Type` and NO instance (InnerProductSpace, CompleteSpace, NormedAddCommGroup, even AddCommGroup) is declared or deriv  
  ↳ fix: L2 (~40 LOC): declare `instance (rp) : NormedAddCommGroup (OSHilbertSpace rp)`, `InnerProductSpace ℝ (OSHilbertSpace rp)`, `CompleteSpace (OSHilbertSp

### U04__audit — 11 findings (1 major, 5 minor, 5 enhancement) · finder complete · verifier pending

- **U04__audit-001** [major, conf 97, L1] `PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean:1490-1522 courant_fischer_min_max; `  
  The file's headline exports only `Module.End.HasEigenvalue T (courantFischerValue T k)` — that the min-max value is SOME eigenvalue — while the actual  
  ↳ fix: Add (L1, no existing statement touched) `courantFischerValue_le_eigenvalue`, `eigenvalue_le_courantFischerValue`, and `courantFischerValue_eq_eigenval

### U05__audit — 15 findings (9 minor, 6 enhancement) · finder complete · verifier pending


### U06__audit — 14 findings (1 major, 9 minor, 4 enhancement) · finder complete · verifier pending

- **U06__audit-001** [major, conf 88, L3] `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:985-1247 exponential_decay_implies_sp`  
  Since s771 (commit 172c7e103: `SpectralMeasure` gained the `represents : PVMRepresentsC T pvm` field, tying `E.pvm` to `Ham` via the clamp calculus) t  
  ↳ fix: (a) L1 now: docstring + header + NARRATIVE disclosure that, since s771, the hypothesis set is inconsistent and the theorem carries no content; retire 

### U07__audit — 11 findings (1 major, 5 minor, 5 enhancement) · finder complete · verifier pending

- **U07__audit-001** [major, conf 95, L1] `PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean:56-86 (NARRATIVE 'State (sessi`  
  The module contradicts itself about whether `constructSpectralPVM_domain_scalarMeasure_axiom` is superseded. Seven narrations (header 'State (s755)',   
  ↳ fix: Docstring-only (L1): add a 'State (s771/s775)' entry to the NARRATIVE (converse landed s765, ↔ landed s766, supersession claimed s771 via prop-2026-07

### U08__audit — 17 findings (1 major, 9 minor, 7 enhancement) · finder complete · verifier pending

- **U08__audit-001** [major, conf 95, L1] `PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean:13 (dashboard `desc:`), Phy`  
  The file header still narrates the s739 state: `desc:` ends 'Remaining: multiplicativity → idempotence, σ-additivity, and the dyadic tie T = ∫ λ dE(λ)  
  ↳ fix: Rewrite `desc:` to the closed state (Stage 1 CLOSED s746: all four BorelPVM fields proved, `spectralBorelPVM` constructed, `boundedBorelPVM_tie` prove

### U09__audit — 14 findings (1 major, 9 minor, 4 enhancement) · finder complete · verifier pending

- **U09__audit-003** [major, conf 82, L3] `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:6750-6786 (HasDenseUniformAnalyti`  
  The Stage-4 capstone `exists_global_isometry_of_dense_uniform_analytic` needs `HasDenseUniformAnalyticVectorsAbove T |s|` (density of vectors with an   
  ↳ fix: L1 docstring correction now: replace 'Establishing the predicate for c > 0 is Nelson's heat-operator theorem … the genuinely open content' with an hon

### U10__audit — 15 findings (2 major, 8 minor, 5 enhancement) · finder complete · verifier pending

- **U10__audit-001** [major, conf 97, L2] `PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean:389 diagOp_isEssSelfAdjoint; :3`  
  Both theorems are proved by discharging nelson_analytic_vector_ess_self_adjoint_axiom and are the ONLY two carriers of that axiom in the whole reposit  
  ↳ fix: L1/L2: add `theorem diagOp_isEssSelfAdjoint_direct (lam) : (diagOp lam).IsEssSelfAdjoint` and `numberOperator_isEssSelfAdjoint_direct` in DiagonalOper
- **U10__audit-003** [major, conf 90, L3] `PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean:810 HasMassGap; PhysProof/Analys`  
  HasMassGap has no vacuum conjunct: nothing requires 0 ∈ σ(T) (e.g. E.pvm.proj {0} ≠ 0). Consequently the headline existence theorem hasMassGap_exists   
  ↳ fix: (a) L1 (no statement change): strengthen the WITNESS — restate hasMassGap_exists's docstring honestly (constant operator, no vacuum) and add `hasMassG

### U11__audit — 14 findings (8 minor, 6 enhancement) · finder complete · verifier pending


### U12__audit — 17 findings (1 critical, 5 major, 8 minor, 3 enhancement) · finder complete · verifier pending

- **U12__audit-004** [critical, conf 100, L4] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:2001 (`axiom weighted_stepFun_L2_`  
  Two KERNEL-REFUTED axioms remain declared; `False` is derivable in the live environment from each, with only the standard three axioms plus the refute  
  ↳ fix: Known and registered, but a declared inconsistent axiom is always a defect: execute prop-2026-08-08-005 — migrate the remaining carriers to `pvmBorelO
- **U12__audit-001** [major, conf 95, L1] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:1-75 (@dashboard header, NARRATIV`  
  The file header narrates a session-157 state that no longer holds: `diffRationale` lists 'Sorrys: stepApprox_convergence (file ordering + inner Cauchy  
  ↳ fix: Rewrite the dashboard `desc`/`diffRationale` and the NARRATIVE/module-doc paragraphs to the s902 state: zero sorrys; two kernel-refuted axioms retaine
- **U12__audit-002** [major, conf 97, L1] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:3012-3045 (docstring of `weighted`  
  Docstring asserts 'This continuous variant is what `cauchySeq_stepApprox_fixed` uses' and that the measurable variant 'remains a Mathlib-debt axiom (L  
  ↳ fix: L1: correct the docstring (the measurable variant is REFUTED; nothing consumes this theorem). Better (see U12__audit-004): make it load-bearing by re-
- **U12__audit-005** [major, conf 95, L3] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:5651 `integralBounded_indicatorBd`  
  A theorem whose whole body is the application of a KERNEL-REFUTED axiom is counted in the headline 'done' 657 as `axiom_discharged`, not held out as `  
  ↳ fix: In `classify-proof-kind.py`, test `warrant_empty` before `specified`/`axiom_discharged` (a kernel refutation outranks a form verdict), or equivalently
- **U12__audit-006** [major, conf 92, L3] `.sorry-db records for PhysProof/Analysis/UnboundedOperator/Semigroup.lean lines 1066-3700 `  
  Eleven PROVED, pure-kernel theorems (the whole Hille–Yosida / Lumer–Phillips arc) are recorded in .sorry-db only as `done / stale` records pointing at  
  ↳ fix: Re-point the eleven records to HilleYosida.lean (file+line) so the classifier can find the declarations and bucket them `genuine` (two of them are `pr
- **U12__audit-007** [major, conf 97, L1] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:6389-6427 (auto-generated sorry r`  
  The guard block narrates a state that no longer exists ('stepApprox_convergence (sorry)', 'skip: transitive sorry via stepApprox_convergence', 'weight  
  ↳ fix: Replace the three vacuous `assert_no_sorry` lines with positive controls `assert_uses_axiom_matching stepApprox_convergence uses "…weighted_stepFun_L2

### U13__audit — 11 findings (1 critical, 2 major, 4 minor, 4 enhancement) · finder complete · verifier pending

- **U13__audit-001** [critical, conf 97, L3] `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:844 constructSpectralPVM_domain_`  
  The live axiom set is INCONSISTENT: `False` is derivable in the current environment from `constructSpectralPVM_domain_scalarMeasure_axiom` plus the in  
  ↳ fix: (1) Register `constructSpectralPVM_domain_scalarMeasure_axiom` in `.refuted-axioms.json` with refutation_decls [pushforward_secondMoment_set_eq_univ, 
- **U13__audit-002** [major, conf 92, L1] `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean:1004-1010 (§14c header)`  
  The section narrates 'PVMRepresentsC DOES pin its PVM' on atomic PVMs and 'non-uniqueness of the representing PVM is EQUIVALENT to the existence of a   
  ↳ fix: Docstring/L1: reword §14 to 'a dyadic twin SUFFICES for non-uniqueness' and §14c/§14e to 'dyadic twins of an atomic PVM coincide, so the twin route to
- **U13__audit-003** [major, conf 95, L1] `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean:88-125 (REFERENCES block) and Ph`  
  Several REFERENCES entries carry DOIs that resolve to unrelated works — a fabrication-axis defect in the module's citation surface. 'Reed & Simon Vol.  
  ↳ fix: L1: delete the mis-resolved DOI lines (keep the Reed & Simon chapter DOI 10.1016/b978-0-12-585001-8.50004-0, which is plausible), or replace with the 

### U14__audit — 12 findings (3 major, 6 minor, 3 enhancement) · finder complete · verifier pending

- **U14__audit-001** [major, conf 97, L3] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2031 spectralGenerator_extends; Ph`  
  The six forward-Stone theorems are classified warrant-empty (.warrant-empty-report.json, .sorry-db proof_kind=warrant_empty) ONLY because of the binde  
  ↳ fix: Delete the `hE : E.Represents A hsa` binder from spectralGenerator_extends, spectralGenerator_restriction, stones_theorem_forward and their three _unc
- **U14__audit-002** [major, conf 92, L3] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:3359 stones_theorem_unconditional `  
  stones_theorem_unconditional is recorded as proof_kind `genuine` although for every non-subsingleton H its entire content is `stones_theorem_bijection  
  ↳ fix: Reclassify to axiom-discharged in .sorry-db (or extend detect-axiom-discharge.py to catch `by_cases ...; exact axiom` where one branch is the whole no
- **U14__audit-003** [major, conf 90, L2] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2966 stones_theorem_bijection_nont`  
  (a) Docstring is stale: it says 'spectralGenerator_extends is a sorry'd dominated-convergence step' and 'stones_theorem_forward takes a hypothesis abo  
  ↳ fix: Rewrite the retirement plan in both places: (1) prove `StronglyContUnitaryGroup.ext_of_generator_eq (h : G₁.generator = G₂.generator) : G₁ = G₂` in St

### U15__audit — 20 findings (7 major, 11 minor, 2 enhancement) · finder complete · verifier pending

- **U15__audit-001** [major, conf 92, L3] `PhysProof/Axioms/MathLibDebt.lean:1744 piHbarHalfJouleSeconds; :1767 margolus_levitin_acti`  
  The Margolus-Levitin LOWER-bound axiom is stated against a constant ROUNDED UP past the true value. pi*hbar/2 = h/4 = 6.62607015e-34/4 = 1.6565175375e  
  ↳ fix: Redefine piHbarHalfJouleSeconds as the exact SI value h/4 = (662607015 : ℝ)/10^8 * 10^-34 / 4 (still norm_num-friendly), or at minimum 16565/10000 * 1
- **U15__audit-002** [major, conf 97, L1] `PhysProof/Axioms/MathLibDebt.lean:462-484 entry "mathlib_debt_limit_kernel_weak_star"`  
  The build-queue registry lists mathlib_debt_limit_kernel_weak_star as an outstanding Layer-3 axiom with a NEW ~250 LOC WeightedBanachAlaoglu.lean reti  
  ↳ fix: Convert the string entry into a RETIRED comment (house convention, cf. the s476 courant_fischer note at :673-681) pointing at limit_kernel_weak_star a
- **U15__audit-003** [major, conf 95, L1] `PhysProof/Axioms/MathLibDebt.lean:179 mathlibDebtItems (missing entries)`  
  Two live axioms carrying the registry's own `mathlib_debt_` prefix -- mathlib_debt_limit_cluster_decomposition and mathlib_debt_limit_temperedness (Th  
  ↳ fix: Add both names to mathlibDebtItems with a charter Layer-11 retirement plan (Glimm-Jaffe Ch. 18.4 uniform cluster estimates; OS temperedness bound) nam
- **U15__audit-004** [major, conf 94, L1] `PhysProof/Axioms/MathLibDebt.lean:474-530 (horizontalLift_ode_* commentary) and :540-552 (`  
  The s787 commentary block says the horizontalLift_ode_existence/uniqueness pair 'are listed here for #print axioms continuity', 'remain undischarged',  
  ↳ fix: Rewrite :474-530 as a RETIRED/REFUTED note recording the s840 deletion for joint inconsistency (the s840 horizontalLift class the audit brief cites), 
- **U15__audit-007** [major, conf 95, L2] `PhysProof/Axioms/MathLibDebt.lean:1044-1055 entry "integralBounded_indicatorBdd_tendsto_ax`  
  The registry lists integralBounded_indicatorBdd_tendsto_axiom as an ordinary 'Charter Layer 1 (functional analysis)' build-queue item with a SUPERSEDE  
  ↳ fix: Move "integralBounded_indicatorBdd_tendsto_axiom" out of mathlibDebtItems into a dedicated REFUTED block (or a third registry list `refutedAxiomItems`
- **U15__audit-008** [major, conf 93, L1] `PhysProof/Axioms/MathLibDebt.lean:181-182 (SymmetricPower_/ExteriorPower_normedAddCommGrou`  
  `mathlibDebtCount` is documented as 'Number of outstanding Mathlib debt items' and evaluates to 62, but at least 6 of the 62 strings name no live axio  
  ↳ fix: Pick one convention (recommend: REMOVE retired names from the live list and keep a `retiredDebtItems : List String` for #print-axioms/tooling continui
- **U15__audit-011** [major, conf 93, L2] `PhysProof/Axioms/MathLibDebt.lean:1104-1131 (frontierResearchItems docstring) and all 58 e`  
  The frontier registry says its items 'encode deliberately deferred research-frontier physics statements' that 'are not removable placeholders' and can  
  ↳ fix: Rewrite the frontier docstring honestly: these are NAMED PLACEHOLDERS whose only content is the citation in the comment; state explicitly that consume

### U22__audit — 21 findings (2 major, 15 minor, 4 enhancement) · finder complete · verifier pending

- **U22__audit-002** [major, conf 92, L1] `PhysProof/Foundations/Awareness/Sun.lean:48-51 (PLAIN block)`  
  The Plain-Language Gloss describes a claim this module does not make and that contradicts its headline theorem. PLAIN: 'how much computing would it ta  
  ↳ fix: Rewrite the PLAIN block to gloss THIS module: the Sun as a candidate on the four-item checklist — it passes the 'fridge is hot' item overwhelmingly (5
- **U22__audit-007** [major, conf 97, L1] `PhysProof/Foundations/Awareness/Empirical.lean:9,12,16,28,183,206 (and neighbour PhysProof`  
  Six sites attribute the hydrogen 1S-2S measurement used by rydberg_relative_agreement to 'Parthey et al., PRL 107, 203001 (2011)' (including a dashboa  
  ↳ fix: Replace 'Parthey 2011 / PRL 107, 203001 / doi 10.1103/PhysRevLett.107.203001' with 'Matveev et al. 2013 / PRL 110, 230801 / doi 10.1103/PhysRevLett.11

### U23__audit — 23 findings (2 major, 14 minor, 7 enhancement) · finder complete · verifier pending

- **U23__audit-009** [major, conf 95, L3] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:334-343 precisionBits_finite`  
  theorem precisionBits_finite (net : Finset X) : ∃ b : ℝ, precisionBits net = b is a tautology — every real-valued term equals some real (⟨_, rfl⟩). Th  
  ↳ fix: L3: replace with a content-bearing statement, e.g. (a) precisionBits_nonneg_of_nonempty : 0 < net.card → 0 ≤ precisionBits net, and (b) the actual con
- **U23__audit-010** [major, conf 90, L2] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:160 (import PhysProof.Foundations.Awa`  
  The module is named AwarenessBridge, its dashboard header lists blockedBy: awareness_core and says 'the one theorem that closes the gap', yet NO decla  
  ↳ fix: Either (L1) state the actual bridge: e.g. theorem a2_entry_point (S : PhysicalAwareSystem) (hT : ThermodynamicGrounding S) (hK : IsCompact stateSpace)

### U27__audit — 13 findings (4 minor, 9 enhancement) · finder complete · verifier pending


### U28__audit — 22 findings (6 major, 12 minor, 4 enhancement) · finder complete · verifier pending

- **U28__audit-01** [major, conf 95, L3] `PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean:363 lloyd_coefficient_`  
  Docstring, dashboard desc and NARRATIVE claim the theorem shows 'the Lloyd 2/π coefficient is exactly the value of one of the canonicalTetrahedron mea  
  ↳ fix: Either (a) rename to `tetrahedron_side_publication_years` and rewrite the three prose sites to say the Lloyd coefficient is the RECIPROCAL of side 3 (
- **U28__audit-02** [major, conf 95, L1] `PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean:9 (dashboard desc) and`  
  Dashboard desc: 'proves the Lloyd ceiling is the product (2/π) × m c² / ℏ'. No theorem in the file performs or states that product; ops_per_second_cei  
  ↳ fix: Correct the dashboard desc to 'stores the Lloyd ceiling as a rational literal; the derivation from 2mc²/(πℏ) is kernel-checked in Validation/UltimateL
- **U28__audit-03** [major, conf 90, L1] `PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean:296 triangle_numeric_h`  
  These theorems order rational literals of physically incommensurable quantities (a heat/kT ln2 ratio tagged Dimension.energy, a fringe visibility, an   
  ↳ fix: Keep the arithmetic (true) but rewrite the five docstrings as 'ordering of rational literals with no physical content; the quantities are incommensura
- **U28__audit-04** [major, conf 85, L3] `PhysProof/Foundations/InformationThermodynamics/GaiaSimulation.lean:798 quantum_exact_cost`  
  Both permanent sorrys sit on Props that are trivially inhabited (docstrings admit it), so the type carries none of the admitted gap: `∃ m : SimCostMod  
  ↳ fix: Do NOT discharge the markers. ADD genuine companions that carry the content: `theorem no_linear_costModel_is_exponential (m : SimCostModel) : ∃ N : ℕ,
- **U28__audit-05** [major, conf 85, L3] `PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean:208 margolus_levitin_`  
  The s801 repair made the premise an opaque axiom-Prop with no introduction rule, so `OrthogonalizingEvolution` is uninhabitable anywhere in-house: eve  
  ↳ fix: Replace the opaque axiom with a definitional predicate that a finite-dimensional witness can inhabit, e.g. `def ArisesFromOrthogonalizingEvolution (E 
- **U28__audit-21** [major, conf 85, L1] `PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean:77-85, :198-201, :9; `  
  The module narrates the quantum-speed-limit gap as requiring 'Stone's theorem + spectral functional calculus for unbounded self-adjoint operators on i  
  ↳ fix: (1) Docstring fix now (L1): in MargolusLevitin.lean state that the MT form is proved (orthogonalization_time_bound) and that the ML axiom's bounded-op

### U29__audit — 19 findings (1 critical, 5 major, 10 minor, 3 enhancement) · finder complete · verifier pending

- **U29__audit-001** [critical, conf 97, L2] `PhysProof/Foundations/ItFromBit/Interpreter.lean:459-460 (attribute [implemented_by bfRunI`  
  The @[implemented_by] swap of bfRun/bfRunOnInput onto a 4096-cell, non-negative-pointer ByteArray interpreter is NOT extensionally equal to the spec (  
  ↳ fix: (1) Restore honesty of the trust narration: state in Interpreter.lean §6 that the implemented_by target is provably inequivalent to bfRun and that nat
- **U29__audit-002** [major, conf 95, L1] `PhysProof/Foundations/ItFromBit/Interpreter.lean:355-364`  
  The s787 trust paragraph says 'It is now true again, for 81 of the 88 sites … Seven sites still use native_decide … bitmap_correct_{zero,nonzero}_tail  
  ↳ fix: Rewrite the paragraph with the measured numbers (41 sites; 23-axiom closure on gapDetectorBitmap_correct and unary_bitmap_agree; only the UNARY chain 
- **U29__audit-003** [major, conf 97, L1] `PhysProof/Foundations/ItFromBit/Brainfuck.lean:317-324 (bfParse) and 278-283 (parseLoop)`  
  Docstrings claim `parseLoop` 'Returns none on error' and `bfParse` 'Returns none if brackets are mismatched'. parseLoop is total-and-accepting (no bra  
  ↳ fix: Either (a) correct the docstrings to say the parser is total and lenient (unmatched '[' is closed at end of input, a single trailing ']' is dropped) a
- **U29__audit-004** [major, conf 92, L2] `PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean:120-134 (HardwareSpec, hardware_pre`  
  `hardware_preserves_gap_detection` is a bare instantiation of its own hypothesis (`hspec prog input fuel [1] hgap`) — conclusion is a special case of   
  ↳ fix: (1) Reclassify the record as `specified` (conditional-form: conclusion is an instance of the hypothesis). (2) Add the missing content: `theorem hardwa
- **U29__audit-009** [major, conf 90, L3] `.sorry-db records for PhysProof/Foundations/ItFromBit/GapCorrectness.lean:489 gapDetectorB`  
  All of these are recorded `done / genuine` although their kernel closure contains 1-23 generated `native_decide` axioms that (finding 001) are dischar  
  ↳ fix: L3 (taxonomy): add a `compiler-trusted` tag (or proof_kind sub-bucket) and apply it to every record whose census closure contains a `_native.native_de
- **U29__audit-011** [major, conf 93, L2] `PhysProof/Foundations/ItFromBit/GapCorrectnessFrames.lean:221-289 (scan_iter_frame_0/255/0`  
  18 of the unit's ~41 live `native_decide` sites — including the five scan_iter_frame_* checks the docstrings call 'the largest compiler-trusted goals   
  ↳ fix: L2: (a) either delete the 18 dead native_decide theorems + their check `def`s (and drop the Frames import from Native), or move them into a non-import

### U30__audit — 15 findings (1 critical, 3 major, 5 minor, 6 enhancement) · finder complete · verifier pending

- **U30__audit-001** [critical, conf 98, L3] `PhysProof/Foundations/ItFromBit/TuringComplete.lean:4284 multiStepSimulation (hWfPC binder`  
  The well-formedness hypothesis `hWfPC : ∀ s : RMState rm.numRegisters, rmStep rm s = none → s.pc < rm.instructions.length` is UNSATISFIABLE for every   
  ↳ fix: Preserve strength by replacing the universally-quantified hWfPC with the hypothesis that is actually consumed: `hpcFinal : sₙ.pc < rm.instructions.len
- **U30__audit-002** [major, conf 95, L3] `PhysProof/Foundations/ItFromBit/TuringComplete.lean:4384 brainfuck_simulates_register_mach`  
  Independently of finding 001, the capstone's conclusion `∃ n bfFinal, BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal)` asserts only that   
  ↳ fix: Strengthen (never weaken) the conclusion: `∃ n bfFinal, BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal) ∧ bfFinal.pointer = 0 ∧ bfFinal.t
- **U30__audit-003** [major, conf 92, L3] `PhysProof/Foundations/ItFromBit/TuringComplete.lean:1-40 dashboard header (label 'Turing C`  
  No theorem in the file establishes Turing completeness. Every simulation theorem requires `rm.instructions.length ≤ 256` and `rmTraceSmall` (all regis  
  ↳ fix: Honest narration now (L1/L3): rename the header claim to 'BF simulates bounded register machines (UInt8 cells, ≤256 instructions)', state in the modul
- **U30__audit-004** [major, conf 97, L1] `PhysProof/Foundations/ItFromBit/TuringComplete.lean:111-138 REFERENCES block`  
  Four of the six REFERENCES entries resolve to publications unrelated to the claim they are attached to (auto-resolved DOI junk): 'Standard compiler co  
  ↳ fix: Delete the four junk entries; keep Böhm (1964) and the esolangs/Mueller (1993) BF reference (already in the header `ref:`), and if a compiler-correctn

### U31__audit — 21 findings (4 major, 15 minor, 2 enhancement) · finder complete · verifier pending

- **U31__audit-001** [major, conf 95, L1] `PhysProof/Foundations/Metatheory/Soundness.lean:333 axiom typeCheck_sound`  
  `typeCheck_sound` is declared as an AXIOM but is a one-line THEOREM at the current statement: its hypothesis `typeCheck env decl fuel = .accepted` is   
  ↳ fix: L1: replace `axiom typeCheck_sound ... ` with `theorem typeCheck_sound ... := fun h => nomatch h` (statement unchanged, strength preserved) and re-doc
- **U31__audit-002** [major, conf 88, L3] `PhysProof/Foundations/Metatheory/Soundness.lean:200 axiom IsDefEq.closedN' (also :247 IsDe`  
  PhysProof's `IsDefEq.closedN'` is STRONGER than the Lean4Lean theorem it claims to cite ('Proved in Lean4Lean as IsDefEq.closedN'') and is FALSE in th  
  ↳ fix: L3 (statement change, strengthens honesty, does not weaken content that was ever provable): add the upstream side conditions as hypotheses — `IsDefEq.
- **U31__audit-003** [major, conf 92, L2] `PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:241 opaque AgreesWithLean4Lean; :64`  
  The adapter's header promises 'Glue axioms linking PhysProof's `IsDefEq env n ctx e e' α` to the to-be-imported `env.IsDefEq`' and 'We axiomatize the   
  ↳ fix: L2: either (a) add the missing bridge as an explicit, named axiom `IsDefEq_agrees : IsDefEq env n ctx e e' α → AgreesWithLean4Lean env n ctx e e' α` (
- **U31__audit-008** [major, conf 88, L3] `PhysProof/Foundations/Metatheory/RevElephantTaxonomy.lean:174 classifyPhenomenon (and :56-`  
  The Lean `ProofKind` (Awareness/Core.lean:115) has FIVE constructors and the §5 bijection `ProofKind ≃ Phenomenon` is built on that, but the honest-co  
  ↳ fix: L3 (taxonomy; paper-touching): decide the Lean-side treatment and record it — either (a) extend `ProofKind` with `warrantEmpty` and `inhabitationOnly`

### U33__audit — 9 findings (1 major, 3 minor, 5 enhancement) · finder complete · verifier pending

- **U33__audit-001** [major, conf 95, L1 ] `PhysProof/Foundations/ProofEconomy/ExpositionChannel.lean:314 misleading_worse_than_flat (`  
  The headline theorem 'misleading/inverted emphasis is strictly worse than silent (flat)' is witnessed at d = uniformDist (Fin 2). At uniform d the fla  
  ↳ fix: Keep misleading_worse_than_flat (true) but re-docstring it as the Gibbs-strictness instance at even difficulty. ADD (L1, ~30 LOC, proofs in probe1.lea

### U34__audit — 25 findings (5 major, 15 minor, 5 enhancement) · finder complete · verifier pending

- **U34__audit-001** [major, conf 95, L3] `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1052-1056 (strongSubadditivity`  
  The axiom docstring says 'downstream QuantumDarwinism, HolographicEntropy, and Redundancy code trusts SSA' and the dashboard/narrative says 'strong su  
  ↳ fix: Rewrite the 'Promoting to an axiom makes the dependency honest: downstream … trusts SSA' paragraph to state the live fact: the axiom currently has no 
- **U34__audit-002** [major, conf 90, L2] `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1090 strongSubadditivity_axiom`  
  The axiom's retirement plan does not name an in-house PhysProof file + LOC as PROTOCOLS.md requires ('the plan must name a PhysProof file and rough LO  
  ↳ fix: Add a '## Retirement plan' block naming PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean as the landing file with the three lemmas as nam
- **U34__audit-006** [major, conf 97, L1] `PhysProof/Foundations/QuantumDarwinism/Redundancy.lean:90-96 (REFERENCES: 'Zurek 2009'), :`  
  The machine-enriched REFERENCES blocks attach wrong DOIs / arXiv ids / abstracts to named citations: e.g. 'Zurek 2009 (Nature Physics 5:181)' carries   
  ↳ fix: Purge the mismatched `doi:/arxiv:/abstract:/open_access:` sub-lines from the affected entries (keep the human-written `url:` and quote line), and add 
- **U34__audit-016** [major, conf 97, L3] `PhysProof/Foundations/QuantumDarwinism/Envariance.lean:993-1041 FineGrainingAxiom / born_r`  
  The headline 'Born rule from envariance' does not use envariance. `henv_axiom : EnvarianceAxiom d prob sd` is never consumed (nor `hd`, `hprob_nonneg`  
  ↳ fix: (1) Reclassify both as `specified` (conditional-form) in .sorry-db and say so in the docstrings; (2) restate `FineGrainingAxiom` as genuine Kolmogorov
- **U34__audit-018** [major, conf 98, L3] `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:302-330 classicalCorrelation`  
  `quantumDiscord ρ` is provably identically zero for every bipartite density operator: `classicalCorrelation ρ` is the sSup of the set {r | ∃ b, r ≤ S(  
  ↳ fix: Land `quantumDiscord_eq_zero` in the file as the honest statement of the current object (it is a 10-line theorem; the probe is the proof), retag `def 

### U46__audit — 26 findings (6 major, 15 minor, 5 enhancement) · finder complete · verifier pending

- **U46__audit-001** [major, conf 95, L3] `PhysProof/Physics/QFT/Axioms/LCQFT.lean:311-333 (LocCovQFTTheory.einsteinCausality)`  
  The `einsteinCausality` field of `LocCovQFTTheory` is the syntactic tautology `push f₁ _a₁ = push f₁ _a₁` (closed by `rfl` for every functor), while t  
  ↳ fix: Statement-strength-preserving options, both L3: (a) replace the rfl field by an opaque placeholder Prop `EinsteinCausalityP A f₁ f₂` with a named, deb
- **U46__audit-009** [major, conf 95, L3] `PhysProof/Physics/QFT/Axioms/LCQFT.lean:304-308 IsCauchyMorphism, :343-346 LocCovQFTTheory`  
  Because `IsCauchyMorphism M N f` unfolds (under the four `.placeholder` axioms) to `(Set.range f.map).Nonempty`, the `timeSlice` field demands `Functi  
  ↳ fix: L3 (statement change, strength-preserving): make the Cauchy predicate carry real content that is statable TODAY over the causal mixin — e.g. `IsCauchy
- **U46__audit-010** [major, conf 95, L3] `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:882-899 wightman_to_haagKastler_unconditiona`  
  The 'UNCONDITIONAL Wightman-to-Haag-Kastler' capstone `∃ hk : HKTheory, ∀ Δ, qft.hasMassGap Δ → hk.hasMassGap Δ` is degenerately TRUE with no axioms:   
  ↳ fix: L3 (statement strengthening, never weakening): restate the unconditional target so the net is BUILT FROM qft — e.g. `∃ hk : HKTheory, hk.net.globalAlg
- **U46__audit-011** [major, conf 92, L3] `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:882-899 wightman_to_haagKastler_unconditiona`  
  `.sorry-db` records `wightman_to_haagKastler_unconditional` as proof_kind=genuine (tags capstone, honest-unconditional) although its entire warrant is  
  ↳ fix: L3 (taxonomy): reclassify to axiom_discharged (transitively), matching the s797 CPT correction; run detect-conclusion-defeq-axiom.py mode obtain_rebui
- **U46__audit-016** [major, conf 88, L3] `PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean:660-672 OSTheory.hasMassGap, :690-69`  
  `OSTheory.hasMassGap Δ` is satisfiable ONLY by theories with `schwingerFn 2 ≡ 0`. Reason: `schwinger_linear` makes S₂ ℝ-linear on ALL functions and `h  
  ↳ fix: L3: (a) prove `OSTheory.hasMassGap_imp_schwinger_two_zero : os.hasMassGap Δ → ∀ f, os.schwingerFn 2 f = 0` in-house as the mechanical tripwire (the s7
- **U46__audit-018** [major, conf 95, L3] `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:781-785 wightman_forward_tube_analyticity_axi`  
  Axiom A asserts `WightmanForwardTubeProperty qft`, a Prop that is kernel-provable for every qft (ζ₀ = (i,0,0,0), F ≡ 1 — the docstring itself names th  
  ↳ fix: L3: give `WightmanForwardTubeProperty` real content — require the extension to match `qft.smearedWightmanFunction` on real boundary points (e.g. `∀ x 

### U47__audit — 19 findings (1 critical, 3 major, 12 minor, 3 enhancement) · finder complete · verifier pending

- **U47__audit-001** [critical, conf 80, L3] `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:847 schwingerDysonCondition; PhysProof/Ph`  
  The 'Schwinger-Dyson' conjunct of hasClassicalLimit demands W2(D f, g) = -i * integral f*g for the WIGHTMAN (non-time-ordered) two-point function <Ome  
  ↳ fix: L3 statement change (do not weaken the Clay target, replace the false conjunct by a true one): (a) restate the quantum/classical tie honestly as the h
- **U47__audit-003** [major, conf 92, L3] `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:651 WightmanTheory.fieldMap (docstring 64`  
  W4 (fields are operator-valued TEMPERED DISTRIBUTIONS) is not encoded: `fieldMap : FieldIndex → SchwartzSpace4 → (commonDomain →ₗ[ℂ] commonDomain)` is  
  ↳ fix: L3: retype `fieldMap : FieldIndex → (SchwartzSpace4 →ₗ[ℝ] (commonDomain →ₗ[ℂ] commonDomain))` (or reuse OperatorValuedDistribution) and add a weak-con
- **U47__audit-008** [major, conf 85, L3] `PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1845 os_reconstruction_with_mass_gap_and_`  
  `OSTheory.hasMassGap` (neighbour OsterwalderSchrader.lean:660-668) demands a representing kernel K with `∀ x y, |K (combinePoints x y)| ≤ C * exp(-Δ*|  
  ↳ fix: L3 statement change in the neighbour def (report also under unit 46 if OsterwalderSchrader.lean is theirs), with the axiom and the open sorry moving w
- **U47__audit-011** [major, conf 90, L3] `PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1433 OS_timeSemigroup_c0; PhysProof/Physi`  
  `OS_timeSemigroup_c0 (_os : OSTheory)` is closed by the constant witness ℂ with the identity semigroup; `_os` is unused and the statement admits no fa  
  ↳ fix: L3 taxonomy: add OS_timeSemigroup_c0 and OS_reconstruction_unconditional to `.inhabitation-only.json` (Bucket C) so they leave the headline count, and

### U48__audit — 25 findings (1 critical, 7 major, 11 minor, 6 enhancement) · finder complete · verifier pending

- **U48__audit-011** [critical, conf 99, L3] `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:139-144 FiniteVolumeSchwingerFa`  
  `structure FiniteVolumeSchwingerFamily (d) where schwingerAtVolume : ℕ → (n : ℕ) → SchwingerFunction n; volume_pos : ∀ L, 0 < L` — the field `volume_p  
  ↳ fix: L3 (structure field change; consumers only inside this module + Targets/ConstructiveProofChain.lean names the theorem as a string): delete `volume_pos
- **U48__audit-001** [major, conf 95, L3] `PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean:407 cluster_expansion_exponential`  
  The conclusion `∃ C, 0 < C ∧ pressure model (X ∪ Y) ≤ C * exp(-m*d)` admits NO failing input: for any finite pressure P ≥ 0 and any real m, d, the wit  
  ↳ fix: L3: either (a) register in `.inhabitation-only.json` (s888 Bucket C class) so the headline count drops by one, or (b) restate with a C independent of 
- **U48__audit-002** [major, conf 92, L1] `PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean:135-155 NARRATIVE block`  
  The NARRATIVE block over-claims: 'weakCoupling_massGap proves that for sufficiently large coupling parameter beta (weak coupling), the lattice theory   
  ↳ fix: L1: rewrite the NARRATIVE paragraph to match the in-file 'What this theorem proves vs. claims' scope: pressure = ∑|z| by definition, the bound follows
- **U48__audit-004** [major, conf 96, L3] `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean:276-296 yang_mills_continuum_limit`  
  The 'Millennium Prize Problem' theorem's conclusion `∃ Δ', ContinuumMassGap Δ'` is equivalent (by the file's own `continuumMassGap_iff_pos`, l.397) to  
  ↳ fix: L3 (statement change, preserves strength): make the conclusion mention the hypothesised gap so the hypotheses become load-bearing, e.g. conclude `0 < 
- **U48__audit-006** [major, conf 95, L3] `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean:229 LatticeSites, :241 LatticeL`  
  `LatticeSites d L : Type := Fin L → Fin d → ℤ` is documented as 'the finite hypercubic lattice Λ = {0,…,L−1}^d'. The type is L independent copies of ℤ  
  ↳ fix: L3 (statement-level type change, consumers: SymmetryRecovery.lean, Targets/MassGapFromLattice.lean): retype sites as `Fin d → ZMod L` (= LatticeRectan
- **U48__audit-012** [major, conf 95, L3] `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:155-225 thermodynamic_limit_exi`  
  The three headline theorems conclude `∃ os_inf : OSTheory, os_inf.hasMassGap Δ₀` from `huniform : ∀ L, 0 < L → ∃ os_L, os_L.hasMassGap Δ₀` by `exact h  
  ↳ fix: L3 for .sorry-db proof_kind: reclassify the trio + `thermodynamic_limit_full` as `specified`; L1: extend `detect-conditional-form.py` to flag bodies o
- **U48__audit-014** [major, conf 97, L3] `PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean:229-296 asymptotic_freedom_SU`  
  `asymptotic_freedom_SUN (N) (hN : 2 ≤ N) : ∃ rg : RGFlow, AsymptoticFreedom rg ∧ rg.betaFunction = fun g => -(betaCoefficient_SUN N) * g^3` is inhabit  
  ↳ fix: L3 (statement strengthening): add to `RGFlow` a field `rg_equation : ∀ a, 0 < a → HasDerivAt (fun t => coupling (Real.exp t)) (betaFunction (coupling 
- **U48__audit-015** [major, conf 92, L3] `PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean:279-285 WilsonActionClassicalLimi`  
  Three declared axioms of the form `opaque X : Prop` + `axiom X.placeholder : X`. An opaque Prop with no definition has NO mathematical content: the ax  
  ↳ fix: L3: replace each opaque Prop with a stated `def : Prop` and a `sorry` theorem, preserving intended strength: (1) `WilsonActionClassicalLimit : Prop :=

### U49__audit — 16 findings (4 major, 8 minor, 4 enhancement) · finder complete · verifier pending

- **U49__audit-001** [major, conf 95, L3] `PhysProof/Physics/QFT/Constructive/WickRotation.lean:315 theorem schwinger_two_point_decay`  
  The conclusion `∃ C, 0 < C ∧ ∀ τ ≥ 1, ∃ S₂_value : ℝ, |S₂_value| ≤ C * exp(-Δ τ)` is inhabited by S₂_value := 0 for EVERY os and EVERY Δ; the mass-gap  
  ↳ fix: L3 statement change preserving intent: tie the value to the theory's own kernel. E.g. `theorem schwinger_two_point_decay (os : OSTheory) (Δ : ℝ) (hgap
- **U49__audit-002** [major, conf 90, L3] `PhysProof/Physics/QFT/Constructive/WickRotation.lean:269 wick_rotation_wightman_to_schwing`  
  .sorry-db records both theorems as status=done, proof_kind=genuine, yet both carry `sorryAx` in their kernel closure (via Reconstruction.lean's honest  
  ↳ fix: L3 taxonomy: reclassify massGap_equivalence as proof_kind=specified (conditional-form) and mark both as transitively-sorry'd (the honest-count framewo
- **U49__audit-006** [major, conf 88, L3] `PhysProof/Physics/QFT/Constructive/WickRotation.lean:214 opaque WickTwoPointCompatible; :2`  
  `WickTwoPointCompatible` is an opaque Prop with zero defining content, `WickTwoPointCompatible.placeholder` is an axiom inhabiting it for EVERY (wight  
  ↳ fix: L3: replace the opaque Prop with a real two-point identification now expressible in-tree, e.g. `def WickTwoPointCompatible (qft) (os) : Prop := ∃ K, (
- **U49__audit-014** [major, conf 82, L3] `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:748 theorem transferMatrix_positive`  
  Tagged `capstone`, `honest-unconditional`, proof_kind=genuine in .sorry-db, yet its entire nontrivial content (`d ≥ 2 ∧ L ≥ 1`) is `exact transferMatr  
  ↳ fix: L3 taxonomy: classify as axiom-discharged (or introduce a 'axiom-carrying capstone' sub-bucket), since a by_cases wrapper around an axiom whose conclu

### U50__audit — 16 findings (1 critical, 4 major, 7 minor, 4 enhancement) · finder complete · verifier pending

- **U50__audit-007** [critical, conf 90, L3] `PhysProof/Physics/QFT/FreeField/ScalarField.lean:898-906 (`private axiom freeScalarField_f`  
  The axiom asserts `segalFieldFn m hm f` is ADDITIVE on ALL of `ScalarFockSpace m hm` (commonDomain := ⊤), for EVERY test function f. It is FALSE, by t  
  ↳ fix: L3 (statement change to a public structure value + axiom set). Honest repair, mirroring s651's `ccr` fix: (1) define `finiteParticleSubmodule h : Subm
- **U50__audit-001** [major, conf 97, L1] `PhysProof/Physics/QFT/FreeField/FockSpace.lean:2340-2356 (`FermionNParticleSpace` docstrin`  
  The docstring of `FermionNParticleSpace` asserts the four analytic instances derive 'No sorrys, no axioms', but the census shows `FermionNParticleSpac  
  ↳ fix: Docstring only (L1): replace 'No sorrys, no axioms.' at line 2352 with 'No sorrys; the transitive closure carries the four private `fermionDualMapExt*
- **U50__audit-002** [major, conf 90, L1] `PhysProof/Physics/QFT/FreeField/FockSpace.lean:784-788 (`private axiom bosonGramPerm_cons_`  
  The permanent Laplace-expansion axiom is TRUE and retirable in roughly 40-80 LOC with material already in the pinned Mathlib: `Equiv.Perm.decomposeFin  
  ↳ fix: L1 (private lemma replacing a private axiom, statement unchanged): prove `bosonGramPerm h (Fin.cons f g) k = ∑ j, ⟪f, k j⟫ * bosonGramPerm h g (fun i 
- **U50__audit-003** [major, conf 92, L2] `PhysProof/Physics/QFT/FreeField/FockSpace.lean:1734-1754 (`private axiom fermionDualMapExt`  
  The four-axiom family is retirable WITHOUT any semilinear exterior-power universal property and without the 700-LOC 'alternation on PiTensorProduct' p  
  ↳ fix: L2 (multi-declaration refactor inside one file, statements of public theorems unchanged): (1) add `fermionConjGramLin`, `fermionGramAlternatingConj : 
- **U50__audit-008** [major, conf 95, L3] `PhysProof/Physics/QFT/FreeField/ScalarField.lean:1217-1249 (`theorem freeScalarField_massG`  
  `freeScalarField_massGap` takes as hypotheses `h_vanish_below_gap` and `h_nonzero_above_gap`, which after `unfold WightmanTheory.hasMassGap HasMassGap  
  ↳ fix: L3 (taxonomy/count + new statement): (1) reclassify `freeScalarField_massGap` as `specified` in `.sorry-db` / the classifier (headline done count unch

### U52__audit — 53 findings (15 major, 31 minor, 7 enhancement) · finder complete · verifier pending

- **U52__audit-001** [major, conf 95, L1] `PhysProof/Targets/ConstructiveProofChain.lean:340 (step 4 keyResult) and :352 (step 5 keyR`  
  Two of the ten ledger steps name keyResult declarations that do not exist anywhere in the library: step 4 `asymptotic_freedom` (real declaration is `a  
  ↳ fix: (a) Fix the two keyResult strings to real declaration names (`asymptotic_freedom_SUN`; `yang_mills_continuum_limit` or `ContinuumMassGap`). (b) Make t
- **U52__audit-006** [major, conf 97, L1] `PhysProof/Targets/DigitalPhysicsBootstrap.lean:415-417 (kernel_simulable_by_bf docstring),`  
  The file narrates, in three places, that `kernel_simulable_by_bf` closes by 'two native_decide closures' and that the live trace of `universe_is_typec  
  ↳ fix: Rewrite the three passages to record the current pure trace (dating the change); ADD `assert_pure_kernel universe_is_typechecker`, `assert_pure_kernel
- **U52__audit-007** [major, conf 92, L1] `PhysProof/Targets/DigitalPhysicsBootstrap.lean:499-514 (landauer_bridge), :109-111, :523-5`  
  `landauer_bridge` is presented (header 'Mathematical Content 2', Part IV 'Claims 1 and 2 ... are now PROVED as theorems: ... landauer_bridge proves cl  
  ↳ fix: Docstring-level (L1): state that `landauer_bridge` is the positivity normalization of the Landauer cost and that the empirical bridge 'computation is 
- **U52__audit-008** [major, conf 90, L3] `PhysProof/Targets/DigitalPhysicsBootstrap.lean:1000-1033 (verified_digital_physics_bootstr`  
  `verified_digital_physics_bootstrap` concludes (A ∧ B) where B is the hypothesis `h_itfrombit` verbatim and A (`∃ detector encoding bfFuel output, bfR  
  ↳ fix: (1) Add `verified_digital_physics_bootstrap_unconditional` with the honest statement the docstring names — detector output tied to `Metatheory.typeChe
- **U52__audit-015** [major, conf 90, L3] `PhysProof/Targets/GrandUnification.lean:352, :560, :626, :804 (conjunct 'Anomaly cancellat`  
  Several capstone conjuncts carry no kernel content beyond numeral arithmetic. (a) `anomaly_antifundamental.value + (anomaly_antisymmetric 5).value = 0  
  ↳ fix: Apply the s647 treatment symmetrically: either (i) replace the SU(5) anomaly conjunct by an opaque `SU5AnomalyFreeHolds` carried by a named build-queu
- **U52__audit-022** [major, conf 93, L3] `PhysProof/Targets/HolographicEntropy.lean:312-319, :344-348, :369-373, :395-398 (the four `  
  All four `_unconditional` companions are self-flagged '⚠ VACUITY (flagged s579)' in their own docstrings — `bousso_..._unconditional` is `S = A/(4G) →  
  ↳ fix: Register the four in `.inhabitation-only.json` (Bucket C) so they leave the headline count (L3 public count), and re-open the expired proposal with co
- **U52__audit-030** [major, conf 95, L3] `PhysProof/Targets/MassGapFromLattice.lean:1351-1369 (lattice_massGap_uniform)`  
  `lattice_massGap_uniform` — documented as 'the KEY UNSOLVED PART of the mass gap problem' — takes `(Δ₀) (hΔ₀ : 0 < Δ₀) (hbound : ∀ a > 0, latticeMassG  
  ↳ fix: (1) Reclassify as `specified` (L3 public count). (2) Add `theorem lattice_massGap_uniform_unconditional … : ∃ Δ₀ > 0, ∀ a > 0, latticeMassGap … ≥ Δ₀ :
- **U52__audit-031** [major, conf 95, L2] `PhysProof/Targets/MassGapFromLattice.lean:787-798 (operatorLogTransferMatrix := fun _ => 0`  
  `operatorLogTransferMatrix` is the constant zero map (`fun _ => 0`) and `latticeHamiltonian` is therefore identically zero, while its docstring says '  
  ↳ fix: Short term (L1): add the stub disclosure to `latticeHamiltonian`'s docstring and reclassify both records (proof_kind `vacuous`/stub, not genuine). Med
- **U52__audit-036** [major, conf 95, L3] `PhysProof/Targets/MassGapFromOS.lean:665-684 (ym_wightman_from_os), :551-573 (os_reconstru`  
  The file's self-declared **Main theorem** `ym_wightman_from_os` is conditional-form and recorded as `genuine` in .sorry-db. It takes `(qft : WightmanT  
  ↳ fix: (a) Reclassify `ym_wightman_from_os` as `specified`/conditional-form in .sorry-db (L3 taxonomy). (b) Extend `detect-conditional-form.py` to follow sin
- **U52__audit-037** [major, conf 92, L3] `PhysProof/Targets/MassGapFromOS.lean:575-655 (os_reconstruction_with_mass_gap_unconditiona`  
  The `_unconditional` companion's `os : OSTheory` and `hgap : os.hasMassGap Δ` binders are decorative: the conclusion `∃ H qft, qft.isNontrivial ∧ ∃ Δ'  
  ↳ fix: L3 statement strengthening (preserves and increases strength): add the third conjunct `∧ OSReconstructionTwoPointTie os qft` to the conclusion of `os_
- **U52__audit-042** [major, conf 95, L1] `PhysProof/Targets/NeuralVerification.lean:1113-1127 (post-neural_extends_bf_gap_detection `  
  The file narrates the multivariate UAT as 'closed via Mathlib-debt axiom `multivariate_UAT_relu_mlp_certified`' in two places, but that declaration is  
  ↳ fix: L1: rewrite both comments to 'multivariate UAT proved in-house (NeuralApproximation.lean, theorem multivariate_UAT_relu_mlp_certified)'; in the `_spli
- **U52__audit-043** [major, conf 93, L3] `PhysProof/Targets/NeuralVerification.lean:1157-1205 (neural_simulation_thesis), :1230-1258`  
  Two headline theorems ('**The Neural Simulation Thesis.**', '**The Neural Yang-Mills Gap Bound.**') are, by their own docstrings, warrant-empty: `neur  
  ↳ fix: L3: (a) `neural_yangmills_gap_bound`: keep the type honest by making the conclusion at least `∃ Δ, HasMassGap Ham hsa E Δ ∧ δ ≤ Δ` (then it is a trans
- **U52__audit-047** [major, conf 90, L2] `PhysProof/Targets/ItFromBitBridge.lean:446-472 (axiom mathlib_debt_spectralMeasure_vanishe`  
  (a) The axiom's retirement plan is 'When Mathlib gains the full spectral theorem for unbounded self-adjoint operators … this axiom becomes a theorem'   
  ↳ fix: L2/L3: add `bit_implies_it_unconditionalB` over `SpectralMeasureB T hsa` whose vanishing-off-spectrum step is a HYPOTHESIS `hvanish : ∀ S, MeasurableS
- **U52__audit-049** [major, conf 88, L2] `PhysProof/Targets/ItFromBitUAT.lean:142-160 (structure DigitalEncoding), :186-206 (it_from`  
  The module's thesis — 'the It is approximated by Bits (finite MLP parameters)', 'every computable continuous observable is digital', 'each such observ  
  ↳ fix: L2 (new decls, no weakening): add `structure DigitalEncodingQ` (weights in ℚ) + `instance : Countable DigitalEncodingQ` + `DigitalEncodingQ.toReal` + 
- **U52__audit-053** [major, conf 82, L3] `PhysProof/Targets/MassGapFromOS.lean:519-540 (ym_os_has_mass_gap), :575-655 (os_reconstruc`  
  `OSTheory.hasMassGap os Δ` requires a kernel `K : ℝ⁸ → ℝ` with `os.schwingerFn 2 f = ∫ p, K p * f p` for ALL `f` and a POINTWISE bound `∀ x y, |K (com  
  ↳ fix: L3 (statement change in OsterwalderSchrader.lean, other unit; consumers here): restate as `hasMassGapSmeared os Δ := 0 < Δ ∧ ∃ C, ∀ s ≥ 1, ∀ f g suppo

### U53__audit — 25 findings (1 critical, 9 major, 12 minor, 3 enhancement) · finder complete · verifier pending

- **U53__audit-017** [critical, conf 85, L3] `PhysProof/Targets/YangMillsMassGap.lean:454-470 constructive_yang_mills_existence_axiom (c`  
  The Clay capstone's classical-limit conjunct is unsatisfiable by every physical Wightman theory, including the free field this file uses as its sanity  
  ↳ fix: L3 (statement change, propose-wait; cross-module with WightmanAxioms.lean). Preserve strength by restating SD as a relation that IS true of physical t
- **U53__audit-001** [major, conf 90, L3] `PhysProof/Targets/PregeometryTarget.lean:455 the_bootstrap_unconditional; :482 universe_bi`  
  Three floor-witness companions are classified proof_kind=genuine in .sorry-db while satisfying the project's own inhabitation-only definition verbatim  
  ↳ fix: Add the three names to .inhabitation-only.json (Bucket C, same reason text as their siblings: 'floor witness 1 / R=E=G=1,S=A=0 / conjunction of floor 
- **U53__audit-004** [major, conf 92, L1] `PhysProof/Targets/RiemannHypothesis.lean:383-450 BerryKeatingOperatorExistenceProperty / b`  
  The axiom's only remaining content is the Riemann Hypothesis itself, and its registered retirement plan cannot retire it. The property is `∃ H … (bk :  
  ↳ fix: L1 docstring/registry correction (no statement change): (a) rewrite the MathLibDebt.lean entry to state that the axiom is RH-equivalent modulo `berryK
- **U53__audit-005** [major, conf 88, L3] `PhysProof/Targets/RiemannHypothesis.lean:524-534 berryKeatingConjecture_unconditional (tag`  
  A capstone-tagged theorem is deliberately kept axiom-dependent although its exact statement has a pure-kernel proof in the same file: `berryKeatingOpe  
  ↳ fix: L1: replace the body with `berryKeatingOperator_exists_diagonal` (or `exact` it), keep the lineage narrative in the docstring; the classifier then rec
- **U53__audit-009** [major, conf 92, L3] `PhysProof/Targets/SpectralGapUndecidability.lean:995-1007 spectral_gap_halting_reduction_u`  
  A capstone-tagged theorem whose entire warrant is three axioms is classified `genuine`. Its body is `obtain ⟨encode, hcomp, hhalt⟩ := cubittPerezWolfE  
  ↳ fix: L3 (taxonomy): reclassify to axiom_discharged (transitive) in .sorry-db, matching the s797 rule; extend detect-conclusion-defeq-axiom.py's obtain_rebu
- **U53__audit-010** [major, conf 90, L3] `PhysProof/Targets/SpectralGapUndecidability.lean:840-843 cubitt_perez_wolf_encoding_haltin`  
  The axiom asserts the mirror image of the theorem it cites: CPW Theorem 1 (arXiv:1502.04573) is halts ⇒ GAPPED (γ ≥ 1) / does-not-halt ⇒ gapless, whil  
  ↳ fix: Execute prop-2026-08-09-001 (L3, statement change, ~12 sites across 3 files): restate the axiom as `(eval c 0).Dom ↔ (encode c).hasSpectralGap`, renam
- **U53__audit-011** [major, conf 95, L1] `PhysProof/Targets/SpectralGapUndecidability.lean:148-178 REFERENCES block (entries 'Standa`  
  Five REFERENCES entries bind generic in-file phrases to unrelated papers, with the wrong papers' own abstracts pasted in: 'Standard computability theo  
  ↳ fix: L1: delete the five mis-resolved entries or replace them with real references (Kronecker/Hermitian: Horn & Johnson, Topics in Matrix Analysis §4.2; co
- **U53__audit-012** [major, conf 95, L1] `PhysProof/Targets/SpectralGapHierarchy.lean:114-127 REFERENCES block (Ashcroft & Mermin; W`  
  'Wilson 1974, Confinement of Quarks, Phys. Rev. D 10: 2445' is bound to doi 10.1007/978-1-349-02417-9, arXiv 1412.1355 and an abstract about 'active r  
  ↳ fix: L1: set Wilson 1974 doi to 10.1103/PhysRevD.10.2445 and delete the arxiv/abstract/open_access lines; drop the Science-review DOI from Ashcroft & Mermi
- **U53__audit-018** [major, conf 92, L3] `PhysProof/Targets/YangMillsMassGap.lean:687-705 yang_mills_3d_mass_gap and :717-756 yang_m`  
  The '3D' theorems are stated over FOUR-dimensional Minkowski space: `WightmanTheory` is built on `MinkowskiSpace := Fin 4 → ℝ` (PoincareGroup.lean:130  
  ↳ fix: L3 (statement change, propose-wait): either (a) rename both to `yang_mills_existence_and_gap_from_OS[_unconditional]` and rewrite the docstrings to sa
- **U53__audit-019** [major, conf 80, L1] `PhysProof/Targets/YangMillsMassGap.lean:100, :163-164 (NARRATIVE), :322-323 (KNOWN PARTIAL`  
  The file repeatedly asserts that the 3D Yang–Mills mass gap is a proved theorem — 'mass gap in 3D (known, not formalized)', 'established by Magnen, Ri  
  ↳ fix: L1: rewrite every '3D mass gap is known/proved' sentence to the honest state ('the 3D mass gap is expected on physical grounds and supported by lattic

### U55__empirical — 13 findings (6 major, 5 minor, 2 enhancement) · finder complete · verifier pending

- **U55__empirical-001** [major, conf 92, L3] `PhysProof/Validation/InformationTheoryBenchmarksTest.lean:262-270 `holevo_qubit_bound``  
  The record's DOI 10.1103/PhysRevLett.121.020503 ('Roccia et al., PRL 121, 020503 (2018)') does not exist, so the datum `1 +- 0.02 bits per qubit` is t  
  ↳ fix: Replace the citation with a real Holevo-saturation experiment (e.g. a superdense-coding or single-qubit classical-capacity measurement with a resolvab
- **U55__empirical-002** [major, conf 90, L3] `PhysProof/Validation/InformationEngineTest.lean:224-233 `toyabe_info_engine_work_ratio`; :`  
  The record encodes Toyabe et al. 2010's '28%' as `W/kT = 0.28` ('extracted work per feedback cycle normalised to kT'), but in the paper 28% is the con  
  ↳ fix: Re-encode: either (a) keep value 0.28 but rename/re-document the record as the efficiency <dF-W>/(kT I) with the paper's I = 0.22 and W = 0.062 kT rec
- **U55__empirical-003** [major, conf 78, L3] `PhysProof/Validation/InformationTheoryBenchmarksTest.lean:272-297 `micius_qkd_rate_ratio``  
  The Micius ratio R_obs/R_max = 0.12 +- 0.03 does not follow from Liao et al. 2017's published numbers when computed consistently. The single-orbit dat  
  ↳ fix: Re-derive the datum from the same-pass totals: value 0.218 (or record final/sifted = 0.180 and the ceiling 0.825 as separate ℚ constants with an exact
- **U55__empirical-005** [major, conf 88, L3] `PhysProof/Validation/CollectiveComputationTest.lean:165-187 `dkfSparseCodeAccuracy`, `dkfD`  
  The file describes 72 +- 8% as 'sparse subsets of 1-3 individuals predict conflict onset at 72+-8% accuracy' and 30 +- 13% as 'the dense shuffled null  
  ↳ fix: Rename and re-document the two Measurements as 'fraction of sparse-basis groups that are socially meaningful combinations' (observed vs frequency-shuf
- **U55__empirical-008** [major, conf 80, L3] `PhysProof/Validation/InformationEngineTest.lean:235-248 `koski_set_demon_work_ratio``  
  The record attributes 'W/kT ~ 0.30 with +-0.15 ... reported in PRL 113, 030601' to Koski, Maisi, Sagawa & Pekola 2014. Neither 0.30 nor 0.15 appears i  
  ↳ fix: Re-encode the datum from the source: value 0.7*ln 2 ~ 0.485 kT (or record 0.7 in units of kT ln 2, matching LandauerTest's convention) with an honest 
- **U55__empirical-013** [major, conf 85, L3] `PhysProof/Validation/LandauerTest.lean:176-189 `landauer_erasure_jun`; :202-208 `jun_close`  
  The Jun 2014 record encodes 'Q = 0.99 +- 0.04 kT ln 2'. The paper's Table I gives the asymptotic full-erasure work as 0.71 +- 0.03 kT, which in the fi  
  ↳ fix: Set `landauer_erasure_jun.value := 102/100` (or the exact 71/100 / ln 2 with a `jun_encoding_matches_derived` lock mirroring `berut_encoding_matches_d

### U56__empirical — 13 findings (3 major, 8 minor, 2 enhancement) · finder complete · verifier pending

- **U56__empirical-001** [major, conf 92, L3] `PhysProof/Validation/QuantumCloningTest.lean:346 sciarrino_1to3_phase_covariant_cloning (M`  
  The record encodes the THEORETICAL optimum F_cov(1->3)=0.833 as the EXPERIMENTAL result of Sciarrino & De Martini PRA 72, 062313 ('Reported F_cov ≈ 0.  
  ↳ fix: Split the record. (a) Rename the existing literal to a Theoretical record (lab 'Theoretical — odd-M phase-covariant law', uncertainty 1/3000 truncatio
- **U56__empirical-002** [major, conf 88, L3] `PhysProof/Validation/UltimateLaptopTest.lean:206 apple_m4_max_2025_ops_per_second (value :`  
  The record's own source formula does not reproduce its value: 16 × 4.5e9 × 2 = 1.44e11 ops/s, two orders of magnitude below the encoded 1.5e13 ± 0.5e1  
  ↳ fix: Make source, value and interval agree on ONE quantity: either (i) CPU ops/s from the stated formula — value := 144 * 10^9 (or 108e9 with 12 P-cores), 
- **U56__empirical-011** [major, conf 85, L3] `PhysProof/Validation/QuantumCloningTest.lean:318 cummins_nmr_cloning_fidelity (value := 83`  
  Cummins et al. (PRL 88, 187901; arXiv quant-ph/0111098) report NO numerical experimental clone fidelity. The only '5/6' in the paper is the theoretica  
  ↳ fix: Re-label the record honestly: either (i) convert it to a Theoretical record of the BH marginal as implemented (lab 'Theoretical — BH network marginal 

### U57__empirical — 17 findings (7 major, 10 minor) · finder complete · verifier pending

- **U57__empirical-001** [major, conf 88, L3] `PhysProof/Validation/CondensedMatter/CasimirQHETest.lean:178-190 (casimir_force_decca), :1`  
  The record `casimir_force_decca` encodes 1.000 ± 0.005 (0.5%) 'at separations 160-750 nm' and cites PRL 91, 050402 (2003), but that paper reports agre  
  ↳ fix: Either (a) re-cite the record to the paper that actually reports ≤0.5% agreement at 160-750 nm (Decca et al., Ann. Phys. 318, 37 (2005), quant-ph/0503
- **U57__empirical-002** [major, conf 85, L3] `PhysProof/Validation/CondensedMatter/CasimirQHETest.lean:194-207 (qhe_resistance), :285-29`  
  `qhe_resistance` is a Measurement with value := 1 and uncertainty := 0, cited to von Klitzing 1980 (DOI) but dated 2019 and labelled 'NIST standard'.   
  ↳ fix: Replace with a real universality datum: e.g. Ribeiro-Palau et al., Nature Nanotech. 10, 965 (2015), graphene-vs-GaAs R_K agreement (1 ± 8.2e-11 relati
- **U57__empirical-006** [major, conf 80, L3] `PhysProof/Validation/CondensedMatter/CondensedMatterClassicsTest.lean:371-386 (bkt_univers`  
  `bkt_universal_jump_temperature = 1.18 ± 0.05 K` is presented as a Measurement 'Bishop & Reppy, PRL 40, 1727 (1978)' with a DOI and `lab:` field, but   
  ↳ fix: Replace the Measurement by the quantity Bishop-Reppy actually measured: the dimensionless ratio [ρ_s(T_c⁻)/T_c] / [8πk_B(m/h)²] = 1.0 ± 0.1 (or their 
- **U57__empirical-007** [major, conf 85, L3] `PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean:247-259 (laughlin_1983_`  
  `laughlin_1983_fqhe_fractional_charge_third` is a Measurement record whose 'value' is the theoretical constant 1/3, truncated to 0.333 with an invente  
  ↳ fix: Demote the row from Measurement to a theory constant: `def laughlinCharge : ℚ := 1/3` (or reuse `laughlin_third_quasiparticle_charge`), and make the d
- **U57__empirical-009** [major, conf 88, L3] `PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean:234-275 (graphene_rxy_nu2, graph`  
  The three graphene plateau 'measurements' (12906.403725 ± 0.001 Ω, 4302.13 ± 0.01 Ω, 2581.280745 ± 0.001 Ω) are attributed to Novoselov et al. 2005 /   
  ↳ fix: Re-source the ν = 2 row to a genuine metrological graphene datum (Ribeiro-Palau et al., Nat. Nanotechnol. 10, 965 (2015): R_H(ν=2) agrees with R_K/2 t
- **U57__empirical-010** [major, conf 85, L3] `PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean:277-288 (graphene_berry_phase), `  
  `graphene_berry_phase = 3.14159 ± 0.001 rad` is presented as a Shubnikov–de Haas phase-shift MEASUREMENT (Zhang 2005 / Novoselov 2005) with '± 0.001 (  
  ↳ fix: Encode the quantity actually measured: the SdH phase offset β = 0.5 ± 0.05 (dimensionless, units of 2π) or Berry phase = π(1 ± 0.1) rad with the fit u
- **U57__empirical-011** [major, conf 95, L3] `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean:190-202 (bcs_gap_ratio), :156`  
  `bcs_gap_ratio = 3.53 ± 0.02` is presented as a MEASURED 'universal' BCS gap ratio 'for conventional superconductors' citing 'Townsend & Sutton, Proc.  
  ↳ fix: Replace the record with a real material datum and its real source (e.g. Townsend & Sutton, Phys. Rev. 128, 591 (1962), DOI 10.1103/PhysRev.128.591: Sn

### U58__empirical — 17 findings (1 major, 9 minor, 7 enhancement) · finder complete · verifier pending

- **U58__empirical-002** [major, conf 75, L3] `PhysProof/Validation/CosmologyGravity/BBNDeuteriumTest.lean:393-404 (instance TestablePred`  
  A published 2022 determination of the SAME observable (primordial Yp) lands OUTSIDE the encoded helium theory band [0.24, 0.26]: EMPRESS VIII (Matsumo  
  ↳ fix: Add `bbn_helium4_observed_empress2022 : Measurement` (0.2370 +- 0.0034, symmetric superset) with an honest-negation theorem `¬ bbn_helium4_observed_em

### U59__empirical — 6 findings (3 major, 3 minor) · finder PARTIAL · verifier pending

- **U59__empirical-001** [major, conf 92, L3] `PhysProof/Validation/ParticlePhysics/BellTest.lean:266 giustina2015 (S = 2.36 ± 0.10), :28`  
  The two records encode CHSH S-values 'S = 2.36 ± 0.10' (Giustina 2015, PRL 115 250401) and 'S = 2.37 ± 0.09' (Shalm 2015, PRL 115 250402) and the docs  
  ↳ fix: Do not keep the numbers. Either (a) retire the four Measurement records and the YAML entries and the dependent theorems (the Hensen 2015 and Storz 202
- **U59__empirical-002** [major, conf 90, L1] `PhysProof/Validation/ParticlePhysics/BellTest.lean:252 aspect1982 (source/doi fields), REF`  
  The value S = 2.70 ± 0.015 (published S_expt = 2.697 ± 0.015) is the two-channel-polarizer result of Aspect, Grangier & Roger, PRL 49, 91 (1982), DOI   
  ↳ fix: L1 metadata fix: set source := 'Aspect, Grangier & Roger, Phys. Rev. Lett. 49, 91 (1982)', doi := '10.1103/PhysRevLett.49.91', fix the REFERENCES auth
- **U59__empirical-003** [major, conf 95, L1] `PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:180 alpha_s_1tev (value 0.`  
  CMS EPJC 75, 186 (2015) (arXiv:1410.6765) Table 5 gives, for the highest bin (pT 905-2116 GeV, Q = 1007 GeV), alpha_s(Q) = 0.0866 +0.0057 −0.0036. The  
  ↳ fix: Keep the kernel interval if desired (it is a superset-preserving symmetrization) but state the provenance honestly: docstring/YAML 'published 0.0866 +

### toolchain-and-deps__audit — 10 findings (1 critical, 3 major, 5 minor, 1 enhancement) · finder complete · verifier pending

- **TC-002** [critical, conf 97, L1] `PhysProof/Linter.lean:257-271 (checkBarePropField), :304-313 (barePropField); PhysProof.le`  
  The build-gated `barePropField` linter cannot fire on ANY structure: since the s253 tightening (be37adc58, 2026-04-21) it tests `(← whnf fieldInfo.typ  
  ↳ fix: In checkBarePropField replace `let ty ← whnf fieldInfo.type; if ty.isProp` with `let ctor := getStructureCtor env declName; let bare ← forallBoundedTe
- **TC-001** [major, conf 95, L3] `lean-toolchain:1; lakefile.toml:14 (rev = "v4.30.0-rc1"); .proposals.json prop-2026-08-02-`  
  The level-3 toolchain upgrade prop-2026-08-02-006 (v4.30.0-rc1 -> v4.32.2 staged via v4.31.0) was APPROVED by Mischa on 2026-08-02 with resolution_not  
  ↳ fix: Either execute the approved upgrade (the proposal's staged plan is itself now stale: v4.32.2 is no longer current stable; re-evaluate the target as v4
- **TC-006** [major, conf 92, L2] `README.md:496-515 ('Reproducing the audit verdicts' / build instructions); lakefile.toml:1`  
  README's reproducibility section tells an outside reader to `git clone https://github.com/Timeroot/Lean-QuantumInfo ../Lean-QuantumInfo` then `lake bu  
  ↳ fix: Either publish the 4.30 fork to a public remote and point lakefile.toml at it (a publication decision — L3/user), or rewrite README.md:508-515 to stat
- **TC-005** [major, conf 88, L2] `Makefile:387 (INTEGRITY_CHECKS), 411-414, 713-745, 1013-1018, 1177, 1239-1245, 1427, 1545`  
  19 of the 47 targets in INTEGRITY_CHECKS cannot fail on findings — `make integrity` reports them under the same 'standalone checks' label as the real   
  ↳ fix: Split the list into INTEGRITY_GATES and INTEGRITY_REPORTS in the Makefile, have `make integrity` print 'N gates passed, M reports (advisory)' instead 

### published-counts__audit — 11 findings (5 major, 5 minor, 1 enhancement) · finder complete · verifier pending

- **PC-1** [major, conf 95, L1] `README.md:176 (AUTO-STATE:sorrys:open-tokens) vs CLAUDE.md 'Current Project State' line 'S`  
  README's always-loaded stats table says the tree carries '8 raw tokens — includes one orphaned DB record with no live declaration'; the live source ca  
  ↳ fix: Make `sorrys:open-tokens` render open_real + permanent (33) — or rename the marker to `sorrys:live-tokens` and drop the misleading '(8 raw tokens — in
- **PC-2** [major, conf 92, L1] `README.md:177,394,527; ROADMAP.md; docs/PITCHES.md; docs/STRATEGY.md (AUTO-STATE:counts:he`  
  Two declarations counted in these numbers no longer exist. Commit 5089961c6 (2026-09-01 01:00 -0600, s902) deleted `tendsto_product_tfc` (.sorry-db: d  
  ↳ fix: Re-run the provenance recount + `make proof-kind` + doc-state so the two records land in `vanished` (stale) and the AUTO-STATE headline reads 656 = 55
- **PC-4** [major, conf 93, L3] `README.md:177,394,527 / ROADMAP.md / CLAUDE.md 'Done: 657 — 557 genuine' (AUTO-STATE:count`  
  Seven declarations counted inside the published 'genuine 557' have a kernel closure that contains sorryAx (they inherit the open sorrys horizontalLift  
  ↳ fix: Execute the approved proposal: add a proof_kind bucket (e.g. 'sorry_poisoned' / 'kernel-unwarranted') fed from the census sorryAx carriers at classify
- **PC-7** [major, conf 97, L3] `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:206,238-239 (gapDetectorLe`  
  Every public surface states 'K(hasGap) ≤ 95 — the BF program IS the witness' / 'the 95-character Brainfuck program'. The theorem actually proved is `g  
  ↳ fix: Execute the approved proposal: restate `K_hasGap_bounded : gapDetectorUnaryStr.length ≤ 102` (or add `K_hasGap_bounded_flat` and retarget `K_hasGap_wi
- **PC-9** [major, conf 94, L1] `dashboard/src/html/glossary.js:1126 (spectral theorem entry): 'the unbounded spectral theo`  
  Two claims in one live glossary sentence are wrong in opposite directions. (a) Under-claim: `spectral_theorem_axiom` was deleted in s797 (commit 26b24  
  ↳ fix: Rewrite the glossary sentence: 'the unbounded spectral theorem is proved in-house at the weak-operator grade (`spectral_theoremB`, exists-unique, s781
